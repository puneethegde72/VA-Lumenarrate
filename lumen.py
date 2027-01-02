#!/usr/bin/env python3
"""lumen.py - make narrated, animated videos part by part. Run it inside a project folder.

  new DIR [documentary|short]  start a project from the template, the dark documentary example, or a tall 1080x1920 Short
  cutout IN OUT [X0 Y0 X1 Y1]  cut an object out of a white background, for relic(). The four numbers crop the picture first
  list                    parts, sentences and their p/k numbers
  timing PART             estimated timing, so scenes can be built before the voice exists
  voice PART              narrate and check every sentence (slow: run it in the background)
  retake PART p/k [TEXT]  3 fresh versions of one sentence, with what the transcriber heard
  use PART p/k N          put version N into the part
  fit PART                lay out the real narration, set the final timing, check the words
  frames PART [SPEC...]   test frames -> partN/frames.png. SPEC is seconds or p/k/fraction
  render PART             music, picture and voice -> out/Part NN - Title.mp4, then check it. A tall project makes out/Short N - Title.mp4
  subtitles PART          the words with their times -> out/....srt, to upload beside the video. render does this for Shorts
  join NAME               all rendered parts -> out/NAME.mp4, with chapter times
"""
import sys, os, re, json, glob, shutil, hashlib, subprocess as sp
from concurrent.futures import ThreadPoolExecutor
K = os.path.dirname(os.path.realpath(__file__)); sys.path.insert(0, f'{K}/core/voice'); sys.dont_write_bytecode = True
import say as T
ENGINE = os.environ.get('LUMEN_ENGINE') or os.path.expanduser('~/Library/Application Support/Lumenarrate/engine')
os.environ.update(LUMEN_ENGINE=ENGINE, PYTHONDONTWRITEBYTECODE='1'); PY = f'{ENGINE}/venv/bin/python'; BIN = f'{ENGINE}/bin'
LEAD, TAIL = 5.5, 4.5
CREDIT = 'Made with Lumenarrate by puneethegde72, github.com/puneethegde72/VA-Lumenarrate'
FORMAT = {'shape': 'wide', 'speed': 2.95, 'pause': .62, 'break': 1.55, 'lead': LEAD, 'tail': TAIL}
def die(s): sys.exit(s)
def form():
    """format.txt, if the project has one: shape (wide or tall), speed (words a second while speaking), pause, break, lead and tail in seconds."""
    F = dict(FORMAT); seen = os.path.exists('format.txt')
    for l in open('format.txt', encoding='utf-8') if seen else []:
        l = l.split('#')[0].strip()
        if not l: continue
        k, _, v = (x.strip() for x in l.partition('='))
        if k == 'shape' and v in ('wide', 'tall'): F[k] = v; continue
        if k not in F or k == 'shape' or not re.fullmatch(r'\d+(\.\d+)?', v): die(f'format.txt: cannot read "{l}". Use: shape = wide or tall, and speed, pause, break, lead, tail = a number')
        F[k] = float(v)
    if not 2 <= F['speed'] <= 4.5: die('format.txt: speed is words a second while speaking. Use 2 to 4.5')
    F['tall'] = F['shape'] == 'tall'; F['top'] = 1.0 if seen else .95; return F
def lead(n):
    """Seconds before part n's first word: a 'part = seconds' line in lead.txt, else LEAD. Projects without lead.txt keep LEAD."""
    if os.path.exists('lead.txt'):
        for l in open('lead.txt', encoding='utf-8'):
            m = re.match(r'\s*(\d+)\s*=\s*(\d+(?:\.\d+)?)\s*$', l.split('#')[0])
            if m and int(m[1]) == n:
                if float(m[2]) < .5 and not form()['tall']: die('lead.txt: use 0.5 seconds or more, because the picture and sound need time to fade in')
                return float(m[2])
            if not m and l.split('#')[0].strip(): die(f'lead.txt: cannot read "{l.strip()}". Write lines such as: 1 = 1.0')
    return form()['lead']
def read(p): return open(p, encoding='utf-8').read()
def write(p, s): os.makedirs(os.path.dirname(p) or '.', exist_ok=True); open(p, 'w', encoding='utf-8').write(s)
def run(a, cwd=None, quiet=False):
    r = sp.run(a, cwd=cwd, capture_output=True, text=True)
    if r.returncode: die(f"failed: {os.path.basename(a[0])} {' '.join(a[1:3])}\n{(r.stdout+r.stderr)[-3000:]}")
    if not quiet and r.stdout.strip(): print(r.stdout.strip(), flush=True)
    return r.stdout
def voice(script, *a, cwd=None):
    p = sp.Popen([PY, '-W', 'ignore', f'{K}/core/voice/{script}', *a], cwd=cwd, stdout=sp.PIPE, stderr=sp.PIPE if script != 'speak.py' else sp.STDOUT, text=True)
    for l in p.stdout:
        if script != 'speak.py' or re.match(r'\d\d_|DONE|Another|Traceback|\w*Error', l): print(l.rstrip(), flush=True)
    if p.wait(): die(p.stderr.read()[-2000:] if p.stderr else 'voice step failed')
class Part:
    def __init__(s, n):
        if not os.path.exists('narration.txt'): die('No narration.txt here. Run this inside a project folder, or start one with: lumen.py new DIR')
        s.n = int(n); s.form = form(); s.tall = s.form['tall']; s.lead = lead(s.n); P = T.parts('narration.txt')
        if s.n not in P: die(f'narration.txt has no "# Part {s.n}." heading. It has: {sorted(P)}')
        s.title = P[s.n][0]; s.dir = f'part{s.n}'; s.b = f'{s.dir}/build'; os.makedirs(s.b, exist_ok=True); s.say = T.load('say.txt'); s.sents = T.sentences('narration.txt', s.n)
        s.jobs = [dict(id=f'{p:02d}_{k}', text=T.spoken(t, s.say), seed=300+i) for i, (p, k, t) in enumerate(s.sents)]
        s.mp4 = f"out/{f'Short {s.n}' if s.tall else f'Part {s.n:02d}'} - {re.sub(r'[/:]', '-', s.title)}.mp4"
    def heard(s, wav): return run([f'{BIN}/transcribe', os.path.abspath(wav)], quiet=True).split('\n')[0].split('\t')[-1]
    def compare(s, wav):
        bad, soft = T.compare(' '.join(j['text'] for j in s.jobs), s.heard(wav), s.say)
        print('words: all match the script' if not bad else f'words to check (script, heard): {bad}', f'| names, listen to these: {soft}' if soft else '', flush=True)
def section(src, name):
    m = re.search(rf'^//== {name}\b[^\n]*\n(.*?)(?=^//== |\Z)', src, re.S | re.M); body = m.group(1) if m else ''
    if name != 'TOP' and not body.strip(): die(f'scenes.swift needs code under a line starting "//== {name}"')
    return body
def swift(p, name, src):
    f = f'{p.b}/{name}'; h = hashlib.sha1(src.encode()).hexdigest()
    if os.path.exists(f) and os.path.exists(f+'.sha') and read(f+'.sha') == h: return
    write(f+'.swift', src); r = sp.run(['swiftc', '-O', '-suppress-warnings', f+'.swift', '-o', f], capture_output=True, text=True)
    if r.returncode: die('Swift errors (line numbers are for '+f+'.swift):\n'+'\n'.join(l[:300] for l in r.stderr.split('\n') if 'error:' in l)[:3000])
    write(f+'.sha', h)
TALL = '#define HALFW 540.\n#define HALFH 960.\n#define SIDEX 1.\n#define SIDEY 1.77778\n#define SPREAD(a,b) float2(b,a)\n'
def phrases(p, n):
    """The written words in short pieces of up to n letters, each with its time. Inside a sentence the time follows the length of the words."""
    at = {(r[0], r[1]): (float(r[2]), float(r[3])) for r in rows(p)[:-1]}; out = []
    for a, k, s in p.sents:
        if (str(a), str(k)) not in at: continue
        W = s.replace('~', ' ').split(); L = [[]]
        for w in W:
            if L[-1] and (len(' '.join(L[-1]+[w])) > n or (L[-1][-1][-1] in ',;:' and len(' '.join(L[-1])) > n*.45)): L.append([])
            L[-1].append(w)
        if len(L) > 1 and len(' '.join(L[-1])) < n*.3 and len(' '.join(L[-2]+L[-1])) <= n*1.35: q = L.pop(); L[-1] += q
        t, e = at[str(a), str(k)]; tot = sum(len(w)+1.5 for w in W)
        for q in L: d = (e-t)*sum(len(w)+1.5 for w in q)/tot; out.append((t, t+d, ' '.join(q))); t += d; tot -= sum(len(w)+1.5 for w in q)
    return out
def words(p): write(f'{p.b}/words.txt', '\n'.join(f'{a:.3f}\t{b:.3f}\t{w}' for a, b, w in phrases(p, 20))+'\n')
def subtitles(p):
    def f(t): m = round(t*1000); return '%02d:%02d:%02d,%03d' % (m//3600000, m//60000 % 60, m//1000 % 60, m % 1000)
    out = p.mp4[:-4]+'.srt'
    write(out, '\n'.join(f'{i}\n{f(a)} --> {f(b)}\n{w}\n' for i, (a, b, w) in enumerate(phrases(p, 42), 1))); print('made', out)
def picture(p):
    c = lambda n: read(f'{K}/core/{n}.swift'); s = read(f'{p.dir}/scenes.swift'); top = section(s, 'TOP')
    if 'func pageFor' not in top: top += 'func pageFor(_ t:Double)->Int{0}\nfunc drawPage(_ c:CGContext,_ k:Int,_ t:Double){}\n'
    for f in glob.glob('assets/*'):
        g = f'{p.b}/{os.path.basename(f)}'
        if os.path.isfile(f) and not (os.path.exists(g) and os.path.getsize(f) == os.path.getsize(g) and os.path.getmtime(f) == os.path.getmtime(g)): shutil.copy2(f, g)
    kits = re.findall(r'^//== KIT +(\w+)', s, re.M); base = '' if re.search(r'^func smooth\(', top, re.M) else c('kits/basics')
    for k in kits:
        if not os.path.exists(f'{K}/core/kits/{k}.swift'): die(f'There is no kit "{k}". Kits: '+', '.join(sorted(os.path.basename(f)[:-6] for f in glob.glob(f'{K}/core/kits/*.swift') if 'basics' not in f)))
    if kits: top = base+''.join(c(f'kits/{k}') for k in dict.fromkeys(kits))+top
    own = f'{p.dir}/shaders.metal'; write(f'{p.b}/shaders.metal', (TALL if p.tall else '')+read(own if os.path.exists(own) else f'{K}/core/shaders.metal')); words(p)
    swift(p, 'picture', (c('render_head').replace('let W=1920,H=1080', 'let W=1080,H=1920') if p.tall else c('render_head'))+c('draw_top')+top+c('frame_head')+section(s, 'FRAME')+' u.flash=Float(fl);return(u,x,y)}\n'+c('overlay_head')+section(s, 'OVERLAY')+'}\n'+c('render_tail'))
def sound(p):
    c = lambda n: read(f'{K}/core/{n}.swift'); swift(p, 'music', c('audio_head')+read(f'{p.dir}/music.swift')+c('audio_synth')+c('audio_tail'))
def timing(p):
    t = p.lead; o = []; lp = None; tail = p.form['tail']
    for a, k, s in p.sents:
        if lp is not None: t += p.form['break'] if a != lp else p.form['pause']
        d = max(.8, len(s.split())/p.form['speed']); o.append(f'{a} {k} {t:.3f} {t+d:.3f}'); t += d; lp = a
    write(f'{p.b}/sent.txt', '\n'.join(o)+f'\nend 0 {round((t+tail)*30)/30:.3f} 0\n')
def rows(p): return [l.split() for l in read(f'{p.b}/sent.txt').strip().split('\n')]
def need_sent(p):
    if not os.path.exists(f'{p.b}/sent.txt'): timing(p); print('using estimated timing')
def frames(p, spec):
    need_sent(p); picture(p); spec = spec or ['0' if p.tall else '2.5']+[f'{r[0]}/{r[1]}/{f}' for r in rows(p)[:-1] for f in ('.35', '.85')]
    run(['./picture', 'sheet', '../frames.png', *spec], cwd=p.b); print(f'look at {p.dir}/frames.png, left to right:', ' '.join(spec))
def render(p):
    if not os.path.exists(f'{p.b}/voice.wav'): die(f'No narration laid out yet. Run: lumen.py voice {p.n}, then lumen.py fit {p.n}')
    with ThreadPoolExecutor(2) as ex: list(ex.map(lambda f: f(p), (picture, sound)))
    def mix():
        run(['./music', 'mixv.wav', 'voice.wav', '0'], cwd=p.b); run(['afconvert', '-f', 'm4af', '-d', 'aac', '-b', '256000', 'mixv.wav', 'mixv.m4a'], cwd=p.b, quiet=True)
    with ThreadPoolExecutor(5) as ex:
        J = [ex.submit(mix)]+[ex.submit(run, ['./picture', 'video', f'w{i}.mp4', str(i), '4'], p.b, True) for i in range(4)]
        for j in J: j.result()
    voice('levels.py', cwd=p.b); os.makedirs('out', exist_ok=True); out = os.path.abspath(p.mp4)
    run([f'{BIN}/mux', out, 'mixv.m4a', *[f'w{i}.mp4' for i in range(4)]], cwd=p.b)
    R = rows(p); ts = ['0' if p.tall else '2.5']+[f'{float(r[2])+(float(r[3])-float(r[2]))*.75:.2f}' for r in R[:-1]]+[f'{float(R[-1][2])-(.1 if p.tall else 2):.2f}']
    def words(): run(['afconvert', '-f', 'WAVE', '-d', 'LEI16@48000', '-c', '1', out, 'fin.wav'], cwd=p.b, quiet=True); p.compare(f'{p.b}/fin.wav')
    if p.tall: swift(p, 'check', read(f'{K}/core/tools/check.swift')); subtitles(p)
    def look(): print('\n'.join(run([os.path.abspath(f'{p.b}/check') if p.tall else f'{BIN}/check', out, *ts], cwd=p.b, quiet=True).split('\n')[:4])); shutil.move(f'{p.b}/sheet.png', f'{p.dir}/final.png')
    with ThreadPoolExecutor(3) as ex:
        for j in [ex.submit(words), ex.submit(look), ex.submit(run, [f'{BIN}/pts', out])]: j.result()
    print(f'made {p.mp4}\nlook at {p.dir}/final.png before sharing it')
    if p.tall: print(f'credit to show in the video or its description: {CREDIT}')
def join(name):
    P = [Part(n) for n in sorted(T.parts('narration.txt'))]; miss = [p.n for p in P if not os.path.exists(p.mp4)]
    if miss: die(f'Render these parts first: {miss}')
    if P[0].tall: die('Each part of a tall project is its own Short, so there is nothing to join. They are in out/')
    N = [round(float(rows(p)[-1][2])*30) for p in P]; os.makedirs('out/build', exist_ok=True); out = os.path.abspath(f'out/{name}.mp4')
    voice('join.py', 'out/build/film.wav', *[f'{n}:{p.b}/mixv.wav' for n, p in zip(N, P)])
    run(['afconvert', '-f', 'm4af', '-d', 'aac', '-b', '256000', 'out/build/film.wav', 'out/build/film.m4a'], quiet=True)
    run([f'{BIN}/mux', out, 'out/build/film.m4a', *[os.path.abspath(p.mp4) for p in P]]); run([f'{BIN}/pts', out]); t = 0; print('chapters:')
    for n, p in zip(N, P): s = -(-t//30); print(f'{s//60}:{s%60:02d} {p.title}'); t += n
    print(f'made out/{name}.mp4\ncredit to show in the video or its description: {CREDIT}')
def main(a):
    if not a or a[0] in ('-h', '--help', 'help'): print(__doc__); return
    c, a = a[0], a[1:]
    if c == 'new':
        if not a: die('lumen.py new DIR')
        if os.path.exists(a[0]) and os.listdir(a[0]): die(f'{a[0]} is not empty')
        kind = a[1] if len(a) > 1 else ''; src = f'{K}/template-{kind}' if kind else f'{K}/template'
        if not os.path.isdir(src): die(f'There is no "{kind}" template. Leave it out, or use: documentary, short')
        shutil.copytree(src, a[0], dirs_exist_ok=True); os.makedirs(f'{a[0]}/assets', exist_ok=True); print('started', a[0]); return
    if not os.path.exists(f'{BIN}/transcribe'): die(f'The voice engine is not set up. See Setup in {K}/SKILL.md')
    if c == 'cutout':
        if len(a) not in (2, 6): die('lumen.py cutout IN OUT.png [X0 Y0 X1 Y1]')
        if not os.path.exists(a[0]): die(f'There is no picture {a[0]}')
        return run([PY, '-I', f'{K}/core/tools/cutout.py', *a])
    if not os.path.exists('narration.txt'): die('No narration.txt here. Run this inside a project folder, or start one with: lumen.py new DIR')
    if c == 'list':
        for n, (t, _) in sorted(T.parts('narration.txt').items()):
            print(f'Part {n}. {t}'); [print(f'  {i}/{k}  {s}') for i, k, s in T.sentences('narration.txt', n)]
        return
    if c == 'join': return join(a[0] if a else 'Film')
    if not a: die(f'lumen.py {c} PART')
    p = Part(a[0]); a = a[1:]; key = lambda s: '%02d_%d' % tuple(map(int, s.split('/')))
    if c == 'timing': timing(p); print(read(f'{p.b}/sent.txt'))
    elif c == 'voice': write(f'{p.b}/jobs.json', json.dumps(p.jobs)); voice('speak.py', f'{p.b}/jobs.json', f'{p.dir}/takes', 'say.txt')
    elif c == 'retake':
        j = dict(next(j for j in p.jobs if j['id'] == key(a[0]))); j['text'] = a[1] if len(a) > 1 else j['text']; write(f'{p.b}/retake.json', json.dumps([j])); voice('speak.py', f'{p.b}/retake.json', f'{p.dir}/takes/alt', 'say.txt', '3')
    elif c == 'use': shutil.copy(f'{p.dir}/takes/alt/{key(a[0])}_v{a[1]}.wav', f'{p.dir}/takes/{key(a[0])}.wav'); print('now run: lumen.py fit', p.n)
    elif c == 'fit':
        miss = [j['id'] for j in p.jobs if not os.path.exists(f"{p.dir}/takes/{j['id']}.wav")]
        if miss: die(f'Not narrated yet: {miss}. Run: lumen.py voice {p.n}')
        write(f'{p.b}/jobs.json', json.dumps(p.jobs)); voice('fit.py', 'jobs.json', '../takes', str(p.lead), *[str(p.form[k]) for k in ('tail', 'speed', 'pause', 'break', 'top')], cwd=p.b); p.compare(f'{p.b}/voice.wav')
    elif c == 'frames': frames(p, a)
    elif c == 'render': render(p)
    elif c == 'subtitles': need_sent(p); subtitles(p)
    else: die(__doc__)
main(sys.argv[1:])
