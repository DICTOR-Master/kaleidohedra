"""Drawing sweep (29 Dec 2026): crop boxes for Goldberg's table pages whose drawings stand one per row in a column (1977
hexahedra pp. 100-103, 1978 heptahedra pp. 176-180, 1981 octahedra pp. 329-335). Ink right of XMIN (fraction of the page width)
and below YMIN (fraction of the page height, to leave out the running head) is dilated by DIL px and split into connected blobs; blobs smaller than MINPX ink pixels are dropped; the rest, top to bottom,
are given the symbols in the order the table prints them (SYMS). The assignment is checked by eye on the montage (each crop with
its symbol written under it) before any fit uses the boxes: a blob count different from the symbol count stops the page.
Usage (compute host): dsweep_crops.py PAGE.png XMIN YMIN SYM,SYM,... OUT_PREFIX [DIL] [MINPX] -> prints 'page-file rows' lines in
dsweep_fit.py's box form and writes OUT_PREFIX-montage.png. FINAL ok = blob count equals symbol count. With Claude (Anthropic)."""
import sys
import numpy as np
from PIL import Image, ImageDraw
from scipy.ndimage import binary_dilation, label, find_objects
PAGE, XMIN, YMIN, SYMS, OUTP = sys.argv[1], float(sys.argv[2]), float(sys.argv[3]), sys.argv[4].split(','), sys.argv[5]
DIL = int(sys.argv[6]) if len(sys.argv) > 6 else 14; MINPX = int(sys.argv[7]) if len(sys.argv) > 7 else 400
im = np.array(Image.open(PAGE).convert('L')); ink = im < 128
x0 = int(XMIN * ink.shape[1]); sub = ink.copy(); sub[:, :x0] = False; sub[:int(YMIN * ink.shape[0])] = False
lab, n = label(binary_dilation(sub, iterations=DIL)); boxes = []
for k, sl in enumerate(find_objects(lab), 1):
    m = (lab[sl] == k) & sub[sl]
    if m.sum() >= MINPX: boxes.append((sl[0].start, sl[1].start, sl[0].stop, sl[1].stop))
boxes.sort()
print(f'{len(boxes)} blobs for {len(SYMS)} symbols')
tiles = []
for s, (ya, xa, yb, xb) in zip(SYMS, boxes):
    print(f'BOX {s}:{xa}:{ya}:{xb}:{yb}')
    t = Image.fromarray(im[ya:yb, xa:xb]).convert('RGB'); c = Image.new('RGB', (t.width, t.height + 24), 'white'); c.paste(t, (0, 0))
    ImageDraw.Draw(c).text((4, t.height + 4), s, fill=(200, 0, 0)); tiles.append(c)
if tiles:
    W = sum(t.width for t in tiles) + 10 * len(tiles); H = max(t.height for t in tiles)
    mon = Image.new('RGB', (W, H), 'white'); x = 0
    for t in tiles: mon.paste(t, (x, 0)); x += t.width + 10
    mon.save(OUTP + '-montage.png')
print('FINAL ok' if len(boxes) == len(SYMS) else 'FINAL FAIL (blob count differs: read the page, adjust DIL/MINPX or the symbol list)')
