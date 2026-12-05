# Render of the mismatch layer between two cube faces (DICTO 5 Dec 2026: "can I see render"). With Claude (Anthropic).
# Hexagonal pattern of n x m cells on a periodic square face; the bottom face carries the pattern sheared by one column (the top row
# slides one column against the bottom row). Each cell is drawn as its column through the layer: the periodic Voronoi cell of the
# interpolated seed (1 - t) a_i + t b_i at depths t = 0 ... 1 (Voronoi tube model, Gomez-Galvez et al. 2018), lofted between slices.
# Cells whose neighbour set changes through the layer (Scutoid-Frusta) in tan; plain frusta (no swap) in slate.
# Usage: render_mismatch.py OUT.png LOGO.png RENDER_CLEO.py
import sys, os, numpy as np
OUT, LOGO, RC = sys.argv[1:4]
src = open(RC).read(); src = src[:src.index('fcc = ')]
sys.argv = [sys.argv[0], OUT, LOGO]; exec(src)
from PIL import Image, ImageDraw, ImageFont
from scipy.spatial import Voronoi
n, m = 6, 6; W = 1.0; dx = W / n; dy = dx * 3 ** 0.5 / 2; Hc = dy * m; DEPTH = 0.9
A = np.array([[(i + 0.5 * (j % 2)) * dx, j * dy] for j in range(m) for i in range(n)])
g = dx / Hc; B = np.c_[A[:, 0] + g * A[:, 1], A[:, 1]]
def cells(P):
    imgs, idx = [], []
    for ox in (-1, 0, 1):
        for oy in (-1, 0, 1): imgs.append(P + [ox * W, oy * Hc]); idx += list(range(len(P)))
    Q = np.vstack(imgs); vor = Voronoi(Q); N = len(P); out, nb = {}, {}
    for k in range(4 * N, 5 * N):
        reg = vor.regions[vor.point_region[k]]
        if -1 in reg or not reg: continue
        out[k - 4 * N] = vor.vertices[reg]
    for (a, b) in vor.ridge_points:
        for x, y in ((a, b), (b, a)):
            if 4 * N <= x < 5 * N: nb.setdefault(x - 4 * N, set()).add((int(idx[y]), tuple(np.round(Q[y] - P[idx[y]], 6))))
    return out, nb
TS = np.linspace(0, 1, 13)
slices = [cells((1 - t) * A + t * B) for t in TS]
swap = {i for i in range(len(A)) if len({frozenset(s[1][i]) for s in slices}) > 1}
TONE = {True: np.array([201, 180, 138]) / 255, False: np.array([120, 132, 150]) / 255}
pieces = []
for i in range(len(A)):
    for k in range(len(TS) - 1):
        a = slices[k][0][i]; b = slices[k + 1][0][i]
        Pa = np.c_[a, np.full(len(a), -TS[k] * DEPTH)]; Pb = np.c_[b, np.full(len(b), -TS[k + 1] * DEPTH)]
        pieces.append((np.vstack([Pa, Pb]), TONE[i in swap]))
allv = np.vstack([p for p, _ in pieces]); c = allv.mean(0)
im1 = render(pieces, view(np.array([0.45, -0.75, 0.55])), np.linalg.norm(allv - c, axis=1).max() * 0.85, c)
# pulled apart: each cell's column moved outward from the block's centre line
cen = {i: np.r_[slices[0][0][i].mean(0), 0] for i in range(len(A))}; mid = np.r_[W / 2, Hc / 2, 0]
apart = [(P + 0.35 * np.r_[(cen[i] - mid)[:2], 0], col) for (P, col), i in zip(pieces, [i for i in range(len(A)) for _ in range(len(TS) - 1)])]
av = np.vstack([p for p, _ in apart]); ca = av.mean(0)
im2 = render(apart, view(np.array([0.45, -0.75, 0.55])), np.linalg.norm(av - ca, axis=1).max() * 0.85, ca)
s = W1 // 2
cv = Image.new('RGB', (2 * s + 40, s + 110), 'white'); d = ImageDraw.Draw(cv)
fb = ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf', 18); fr = ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf', 15)
d.text((20, 8), f'The layer between two cube faces whose patterns differ by a one-column shear ({n} x {m} cells, one repeat)', fill=(30, 30, 30), font=fb)
cv.paste(im1.resize((s, s), Image.LANCZOS), (20, 40)); cv.paste(im2.resize((s, s), Image.LANCZOS), (20 + s, 40))
d.text((26, 46 + s), f'(a) the layer: {len(swap)} of {len(A)} cells change neighbours (Scutoid-Frusta, tan); the rest are plain frusta (slate)', fill=(30, 30, 30), font=fr)
d.text((26 + s, 66 + s), '(b) the same cells pulled apart', fill=(30, 30, 30), font=fr)
lg = Image.open(LOGO).convert('RGBA'); lg.thumbnail((50, 50)); cv.paste(lg, (cv.width - lg.width - 8, 4), lg)
cv.save(OUT); print('scutoid cells', len(swap), 'of', len(A)); print('FINAL ok' if os.path.getsize(OUT) > 10000 else 'FINAL FAIL')
