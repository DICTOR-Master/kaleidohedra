# Figure for #127 (DICTO 3 Dec 2026, with Claude (Anthropic)): the three-heptahedra solid from its exact coordinates (kinds3.py),
# house renderer of studies/2026-11-30-heptahedron-spacefiller/scripts/render_cleo.py (solid faces, crisp edges, no haze).
# (a) the solid; (b) its three heptahedra pulled apart from the 3-fold axis; (c) copies of the verified tiling (tiling_patch.json),
# the two orientations in two neutral tones (the triangular bipyramid is not one of D, I, C, T, O).
# Usage: render_fig.py OUT.png LOGO.png RENDER_CLEO.py TILING_PATCH.json
import sys, os, json, numpy as np
OUT, LOGO, RC, TP = sys.argv[1:5]
src = open(RC).read(); src = src[:src.index('fcc = ')]
sys.argv = [sys.argv[0], OUT, LOGO]; exec(src)
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__))); import kinds3
from PIL import Image, ImageDraw, ImageFont
P = [np.array(p, float) / (18 * 2 ** 0.5) for p in kinds3.PIECES]                     # edge 1
c = np.vstack(P).mean(0); P = [p - c for p in P]
TONES = [np.array(t) / 255 for t in ((120, 132, 150), (176, 186, 200), (88, 98, 116))]
cen = [p.mean(0) for p in P]; ax = np.cross(cen[1] - cen[0], cen[2] - cen[0]); ax /= np.linalg.norm(ax)
def outward(q): r = q - (q @ ax) * ax; return r / np.linalg.norm(r)
side = np.cross(ax, [0.3, 0.2, 0.93]); side /= np.linalg.norm(side)
lim = max(np.linalg.norm(np.vstack(P), axis=1)) * 1.15
pa = render(list(zip(P, TONES)), view(ax * 0.9 + side * 0.6), lim, np.zeros(3))
pb = render([(p + 0.45 * lim * outward(q), t) for p, q, t in zip(P, cen, TONES)], view(ax * 0.9 + side * 0.6), lim * 1.5, np.zeros(3))
TT = [np.array(t) / 255 for t in ((201, 180, 138), (111, 134, 168))]
r = json.load(open(TP)); E, Tm = kinds3.geom.kind_data('THREE')                   # TP: the verified model (pilot_three_6.json)
B = np.array([[int(E[i, c_, 0]) for c_ in range(3)] for i in range(3)]); L = np.array(r['lattice']) @ B
base = [np.array(Tm[q['template']]) @ B + np.array([int(round(x)) for x in q['apex_xyz']]) for q in r['tiling']]
c0 = (base[0].mean(0) + base[1].mean(0)) / 2; cps = []
import itertools
for k in itertools.product(range(-2, 3), repeat=3):
    for o in range(2):
        V = (base[o] + np.array(k) @ L).astype(float); cps.append((np.linalg.norm(V.mean(0) - c0), o, V / (18 * 2 ** 0.5)))
cps.sort(key=lambda t: t[0]); cl = [(V, TT[o]) for _, o, V in cps[:14]]
allv = np.vstack([v for v, _ in cl]); cc = allv.mean(0); limc = np.linalg.norm(allv - cc, axis=1).max() * 1.02
pc = render(cl, view(np.array([0.55, 0.35, 0.76])), limc, cc)
w = pa.width // 2
cv = Image.new('RGB', (3 * w + 40, w + 90), 'white'); d = ImageDraw.Draw(cv)
fb = ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf', 22)
for k, (im, t) in enumerate(zip((pa, pb, pc), ('(a) the solid', '(b) its three heptahedra', '(c) copies filling space'))):
    cv.paste(im.resize((w, w), Image.LANCZOS), (20 + k * w, 40)); d.text((30 + k * w, 48 + w), t, fill=(30, 30, 30), font=fb)
lg = Image.open(LOGO).convert('RGBA'); lg.thumbnail((70, 70)); cv.paste(lg, (cv.width - lg.width - 12, 8), lg)
cv.save(OUT); print('FINAL ok')
