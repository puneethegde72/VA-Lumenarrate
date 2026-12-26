"""levels.py : how far the music sits under the voice (voice.wav against mixv.wav, in the current folder)"""
import soundfile as sf, numpy as np
v, _ = sf.read('voice.wav'); m, _ = sf.read('mixv.wav'); m = m.mean(1); n = min(len(v), len(m)); v, m = v[:n], m[:n]; S = 48000
a = np.dot(m, v)/np.dot(v, v); bed = m-a*v; r = lambda x: 20*np.log10(np.sqrt((x**2).mean())+1e-9)
act = [i for i in range(0, n-S, S) if r(v[i:i+S]) > -28]
print('voice %.1f dB, music under voice %.1f dB, peak %.2f' % (np.mean([r(a*v[i:i+S]) for i in act]), np.mean([r(bed[i:i+S]) for i in act]), abs(m).max()))
