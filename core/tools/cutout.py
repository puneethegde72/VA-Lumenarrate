"""cutout.py IN OUT.png [X0 Y0 X1 Y1] : cuts the largest object out of a white or very pale background and enlarges it, for relic()"""
import sys, numpy as np
from PIL import Image, ImageFilter
from scipy import ndimage as nd
a = sys.argv[1:]; i = Image.open(a[0]).convert('RGB')
if len(a) == 6: i = i.crop(tuple(int(float(v)) for v in a[2:]))
if not a[1].lower().endswith('.png'): sys.exit('The second name must end in .png, because the background becomes transparent')
L, n = nd.label(np.asarray(i).max(2) < 232)
if not n: sys.exit('Nothing stands out from the background. This works on white or very pale backgrounds')
m = nd.binary_erosion(nd.binary_fill_holes(L == 1 + int(np.argmax(nd.sum(np.ones(L.shape), L, range(1, n + 1))))))
if m.mean() > .97: sys.exit('The background is not pale enough to cut out')
s = max(1, 1000 / i.height); b = i.resize((round(i.width * s), round(i.height * s)), Image.LANCZOS)
if s > 1.2: b = b.filter(ImageFilter.UnsharpMask(3, 70, 2))
k = Image.fromarray((m * 255).astype('uint8')).resize(b.size, Image.BICUBIC).filter(ImageFilter.GaussianBlur(2.2))
b.putalpha(Image.fromarray(np.clip((np.asarray(k).astype(float) - 90) * 1.9, 0, 255).astype('uint8'))); b = b.crop(b.getchannel('A').getbbox()); b.save(a[1]); print(f'cut out {a[1]}, {b.width} x {b.height}')
