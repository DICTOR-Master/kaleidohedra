# Cost of a mismatch between two cube faces in scutoids (DICTO 5 Dec 2026: "the scutoids as the pieces, but they can always grow
# chaotically if two cubes don't line up precisely"; "1 ok"). With Claude (Anthropic). Exact combinatorics on double-precision positions.
# Model: a periodic rectangle (the shared face, repeated), a hexagonal pattern of n x m seeds on the top face; the bottom face carries the
# same pattern moved by (i) a rigid shift, or (ii) a shear x' = x + g y that keeps the rectangle's repeat (the top row slides by j columns
# relative to the bottom row). Each top seed a_i is joined to its image b_i; at depth t the cell pattern is the periodic Voronoi diagram of
# (1 - t) a_i + t b_i (the Voronoi tube model of Gomez-Galvez et al. 2018, here between two flat faces). A neighbour swap (a scutoid
# event) is a Delaunay edge that appears or disappears as t runs from 0 to 1.
# Usage: cube_mismatch.py OUT_PREFIX LOGO.png
import sys, os, json, numpy as np
from scipy.spatial import Delaunay
from PIL import Image, ImageDraw, ImageFont
PRE, LOGO = sys.argv[1:3]
n, m = int(os.environ.get('NCOL', 8)), int(os.environ.get('NROW', 8)); W = 1.0; dx = W / n; dy = dx * 3 ** 0.5 / 2; Hc = dy * m
A = np.array([[(i + 0.5 * (j % 2)) * dx, j * dy] for j in range(m) for i in range(n)])
JIT = float(os.environ.get('JITTER', 0))   # 5 Dec: a tiny generic nudge of every seed, so no two events happen at the same depth
if JIT: A = A + JIT * dx * np.random.default_rng(7).standard_normal(A.shape)
def wrap(P): return np.c_[P[:, 0] % W, P[:, 1] % Hc]
def edges(P):
    imgs = []; idx = []          # unwrapped positions (5 Dec fix: wrapping relabelled edges as cells crossed the boundary)
    for ox in (-1, 0, 1):
        for oy in (-1, 0, 1): imgs.append(P + [ox * W, oy * Hc]); idx += list(range(len(P)))
    Q = np.vstack(imgs); idx = np.array(idx); tri = Delaunay(Q); E = set(); N = len(P)
    for s in tri.simplices:
        for a, b in ((s[0], s[1]), (s[1], s[2]), (s[0], s[2])):
            if (4 * N <= a < 5 * N) or (4 * N <= b < 5 * N):           # an edge touching the central copy
                ia, ib = idx[a], idx[b]; off = tuple(np.round((Q[b] - P[ib]) - (Q[a] - P[ia]), 6))
                key = (min(ia, ib), max(ia, ib), off if ia <= ib else tuple(-x for x in off))
                E.add(key)
    return E
def swaps(B, steps=int(os.environ.get('STEPS', 400))):
    prev = edges(A); total = 0
    for t in np.linspace(0, 1, steps + 1)[1:]:
        cur = edges((1 - t) * A + t * B); total += len(prev ^ cur) // 2; prev = cur
    return total
rows = []
for sx, sy in ((0.13, 0.0), (0.31, 0.07), (0.5, 0.0)):
    rows.append({'mismatch': f'rigid shift ({sx}, {sy})', 'swaps': swaps(A + [sx, sy])})
for j in range(1, n // 2 + 1):
    g = j * dx / Hc; B = np.c_[A[:, 0] + g * A[:, 1], A[:, 1]]
    rows.append({'mismatch': f'shear: top row slides {j} column(s)', 'shear_g': g, 'swaps': swaps(B)})
for r in rows: print(r)
# picture: cell patterns at t = 0, 1/2, 1 for the 1-column shear (Delaunay edges drawn as the neighbour web)
g = dx / Hc; B = np.c_[A[:, 0] + g * A[:, 1], A[:, 1]]
S = 360; cv = Image.new('RGB', (3 * S + 60, S + 110), 'white'); d = ImageDraw.Draw(cv)
fb = ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf', 18); fr = ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf', 15)
d.text((20, 8), 'Neighbour web of the cells through the layer between two faces whose patterns differ by a 1-column shear', fill=(30, 30, 30), font=fb)
for k, t in enumerate((0, 0.5, 1)):
    Pu = (1 - t) * A + t * B; E = edges(Pu); P = Pu; x0 = 20 + k * (S + 10); y0 = 40; sc = S / max(W, Hc)
    d.rectangle([x0, y0, x0 + W * sc, y0 + Hc * sc], outline=(160, 160, 160))
    for ia, ib, off in E:
        p, q = P[ia], P[ib] + np.array(off)
        d.line([x0 + p[0] * sc, y0 + p[1] * sc, x0 + q[0] * sc, y0 + q[1] * sc], fill=(120, 132, 150), width=1)
    for p in P: d.ellipse([x0 + p[0] * sc - 2, y0 + p[1] * sc - 2, x0 + p[0] * sc + 2, y0 + p[1] * sc + 2], fill=(170, 150, 112))
    d.text((x0, y0 + Hc * sc + 6), f'depth t = {t}', fill=(30, 30, 30), font=fr)
lg = Image.open(LOGO).convert('RGBA'); lg.thumbnail((50, 50)); cv.paste(lg, (cv.width - lg.width - 8, 4), lg)
cv.save(PRE + '.png'); json.dump(rows, open(PRE + '.json', 'w'), indent=1)
ok = all(r['swaps'] == 0 for r in rows if r['mismatch'].startswith('rigid'))
print('FINAL ok' if ok else 'FINAL FAIL (a rigid shift should cost no swaps)')
