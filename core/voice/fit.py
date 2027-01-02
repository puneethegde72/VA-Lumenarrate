"""fit.py JOBS.json TAKEDIR LEAD TAIL [SPEED PAUSE BREAK TOP] : even out pace and loudness, lay the sentences out -> voice.wav, sent.txt (in the current folder)"""
import sys, json, subprocess, os, numpy as np, soundfile as sf
from concurrent.futures import ThreadPoolExecutor
from scipy.signal import butter, sosfilt, sosfiltfilt
E = os.environ['LUMEN_ENGINE']; J = json.load(open(sys.argv[1])); D = sys.argv[2]; lead, tail = map(float, sys.argv[3:5]); SR = 48000; os.makedirs('st', exist_ok=True)
# words a second while speaking, pause between sentences, pause between paragraphs, and the most the recording's own speed may be kept (1 = untouched)
SPEED, GAP, PGAP, TOP = map(float, sys.argv[5:9]) if len(sys.argv) > 8 else (2.95, .62, 1.55, .95)
def shelf(x, f, g): return x+sosfilt(butter(1, f, 'low', fs=SR, output='sos'), x)*(10**(g/20)-1)
def one(j):
    i, o = f"{D}/{j['id']}.wav", f"st/{j['id']}.wav"; w = len(j['text'].split())/sf.info(i).duration
    subprocess.run([f'{E}/bin/stretch', i, o, str(round(min(TOP, max(.80, SPEED/w)), 3))], check=True); x, _ = sf.read(o, dtype='float64')
    e = np.sqrt(np.convolve(x**2, np.ones(960)/960, 'same')); on = np.where(e > max(e.max()*.02, 1e-4))[0]; a = max(0, on[0]-1400); b = min(len(x), on[-1]+4800); x = x[a:b].copy()
    x = shelf(sosfiltfilt(butter(2, 65, 'high', fs=SR, output='sos'), x), 190, 1.5)
    act = e[a:b] > e.max()*.08; x *= 10**(-19/20)/np.sqrt((x[act[:len(x)]]**2).mean())
    n = int(.012*SR); x[:n] *= np.linspace(0, 1, n); m = int(.06*SR); x[-m:] *= np.linspace(1, 0, m)**2; return x
with ThreadPoolExecutor(6) as ex: X = list(ex.map(one, J))
t = lead; out = []; pos = []; lp = None
for j, x in zip(J, X):
    p, k = map(int, j['id'].split('_'))
    if lp is not None: t += PGAP if p != lp else GAP
    pos.append((t, x)); out.append((p, k, t, t+len(x)/SR)); t += len(x)/SR; lp = p
tot = round((t+tail)*30)/30; v = np.zeros(int(tot*SR)+SR)
for s, x in pos: i = int(s*SR); v[i:i+len(x)] += x
en = np.sqrt(sosfilt(butter(1, 6, 'low', fs=SR, output='sos'), v**2).clip(1e-9)); th = .1; v = np.tanh(v*np.where(en > th, (en/th)**(-.35), 1)*1.9)/1.9
v *= .89/abs(v).max(); sf.write('voice.wav', v[:int(tot*SR)], SR, subtype='FLOAT')
open('sent.txt', 'w').write('\n'.join('%d %d %.3f %.3f' % o for o in out)+'\nend 0 %.3f 0\n' % tot)
print('narration ends %.1f, part lasts %.1f seconds, %.0f words a minute' % (t, tot, sum(len(j['text'].split()) for j in J)*60/max(1, t-lead)))
