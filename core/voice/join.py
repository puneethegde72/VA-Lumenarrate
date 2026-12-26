"""join.py OUT.wav frames:mix.wav ... : one soundtrack from the parts, loudness evened out, each part cut to its exact frame count"""
import sys, soundfile as sf, numpy as np
from scipy.signal import lfilter
SR = 48000
def lufs(x):
    a = lfilter([1.53512485958697,-2.69169618940638,1.19839281085285], [1,-1.69065929318241,.73248077421585], x, axis=0)
    a = lfilter([1,-2,1], [1,-1.99004745483398,.99007225036621], a, axis=0); n = int(.4*SR)
    c = np.vstack([np.zeros((1,2)), np.cumsum(a**2, 0)]); s = np.arange(0, len(x)-n, n//4); p = ((c[s+n]-c[s])/n).sum(1); L = -.691+10*np.log10(p+1e-12)
    t = -.691+10*np.log10(p[L > -70].mean())-10; return -.691+10*np.log10(p[(L > -70) & (L > t)].mean())
P = []
for a in sys.argv[2:]:
    f, w = a.split(':', 1); x, _ = sf.read(w, always_2d=True); y = np.zeros((int(f)*SR//30, 2)); m = min(len(x), len(y)); y[:m] = x[:m]; P.append(y)
L = [lufs(y) for y in P]; t = float(np.median(L)); G = [min(10**((t-l)/20), .97/abs(y).max()) for l, y in zip(L, P)]
z = np.vstack([y*g for y, g in zip(P, G)]); sf.write(sys.argv[1], z, SR, subtype='PCM_24')
print('part loudness', [round(l, 1) for l in L], 'LUFS; film %.1f LUFS, peak %.2f, %.2f seconds' % (lufs(z), abs(z).max(), len(z)/SR))
