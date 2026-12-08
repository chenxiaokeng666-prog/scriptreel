#!/usr/bin/env python3
"""Preview GIF for READMEs (GitHub autoplays GIFs): every 4th frame (7.5 fps), 480 px wide, shared 96-colour palette (~3-5 MB)."""
import glob, os, sys
from PIL import Image
src, out = sys.argv[1], sys.argv[2]
fs = sorted(glob.glob(os.path.join(src, 'f_*.jpg')))[::4]
frames = [Image.open(f).convert('RGB').resize((480, 270), Image.LANCZOS) for f in fs]
pal = frames[len(frames) // 2].quantize(colors=96, method=Image.MEDIANCUT)
q = [f.quantize(palette=pal, dither=Image.FLOYDSTEINBERG) for f in frames]
q[0].save(out, save_all=True, append_images=q[1:], duration=133, loop=0, optimize=True)
print('gif', out, f'{os.path.getsize(out) / 1e6:.1f} MB', len(q), 'frames')
