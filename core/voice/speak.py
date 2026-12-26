"""speak.py JOBS.json OUTDIR SAY.txt [variants] : narrate sentences offline, transcribe each one, retry unclear takes.
With [variants], makes that many versions of every job and prints what was heard, without choosing."""
import os, sys, json, subprocess, warnings, fcntl; warnings.filterwarnings('ignore')
os.environ.update(HF_HUB_OFFLINE='1', TRANSFORMERS_OFFLINE='1', HF_HUB_DISABLE_TELEMETRY='1', TQDM_DISABLE='1')
import say as T
E = os.environ['LUMEN_ENGINE']; jobs = json.load(open(sys.argv[1])); out = sys.argv[2]; S = T.load(sys.argv[3]); V = int(sys.argv[4]) if len(sys.argv) > 4 else 0
os.makedirs(out, exist_ok=True)
lock = open(f'{E}/voice.lock', 'w')
try: fcntl.flock(lock, fcntl.LOCK_EX | fcntl.LOCK_NB)
except OSError: sys.exit('Another narration job is running. Two at once swap memory and are slower than one: wait for it.')
import torch, soundfile as sf
_l = torch.load; torch.load = lambda *a, **k: _l(*a, **{**k, 'map_location': k.get('map_location') or 'cpu'})
from chatterbox.tts import ChatterboxTTS
m = ChatterboxTTS.from_local(f'{E}/model', 'cpu')
def make(text, seed, ex, cfg, f):
    torch.manual_seed(seed)
    with torch.inference_mode(): w = m.generate(text, exaggeration=ex, cfg_weight=cfg, temperature=.7).squeeze().cpu().numpy()
    sf.write(f, w, m.sr); o = subprocess.run([f'{E}/bin/transcribe', f], capture_output=True, text=True).stdout.split('\n')[0].split('\t')
    return len(w)/m.sr, (o[2] if len(o) > 2 else '')
left = 0
for j in jobs:
    n = len(j['text'].split())
    if V:
        for v in range(V):
            d, h = make(j['text'], 9000+137*v+j['seed'], .45, (.35, .45, .25)[v % 3], f"{out}/{j['id']}_v{v}.wav"); bad, soft = T.compare(j['text'], h, S)
            print(f"{j['id']} v{v} {n/d:.1f}w/s", 'OK' if not bad else f'CHECK {bad}', soft or '', '|', h.strip(), flush=True)
        continue
    f, note = f"{out}/{j['id']}.wav", f"{out}/{j['id']}.txt"
    if os.path.exists(f) and os.path.exists(note) and open(note).read() == j['text']: continue
    best = None
    for k in range(5):
        t = f'{out}/tmp.wav'; d, h = make(j['text'], j['seed']+1000*k, .5-.04*k, .25, t); bad, soft = T.compare(j['text'], h, S)
        r = n/d; score = len(bad)*10+max(0, r-(4.4 if n < 6 else 4.0))*4+max(0, 1.6-r)*6
        if best is None or score < best[0]: best = (score, bad, soft, r, k); os.replace(t, f)
        if score == 0: break
    open(note, 'w').write(j['text']); _, bad, soft, r, k = best; left += bool(bad)
    print(j['id'], f'take {k+1} {r:.1f}w/s', 'OK' if not bad else f'CHECK {bad}', soft or '', flush=True)
if os.path.exists(f'{out}/tmp.wav'): os.remove(f'{out}/tmp.wav')
if not V: print('DONE', len(jobs), 'sentences,', left, 'new ones to check')
