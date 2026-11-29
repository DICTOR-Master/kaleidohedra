# The dodecahedron cut into 60 tetrahedra (centre O, face centre C, edge v v'), each with its three outer corners (C, v, v') cut
# at one third parallel to the opposite faces (30 Nov 2026, DICTO "try it now with the tetrahedra"; with Claude (Anthropic)).
# Each piece fills space: Dehn invariant (1 - 3/3) D(T) = 0, and the affine image of the exactly checked regular tiling
# (tiling_exact.py) tiles space with the piece and its point reflection, congruent to it by its mirror (through O, C, the edge midpoint).
import sys, itertools, numpy as np
OUT, LOGO = sys.argv[1], sys.argv[2]
src = open(__file__.replace('render_dodeca_sunk.py', 'render_cleo.py')).read(); src = src[:src.index('fcc = ')]
sys.argv = [sys.argv[0], OUT, LOGO]; exec(src)
P = (1 + 5 ** 0.5) / 2
V = [s for s in itertools.product((1, -1), repeat=3)]
for a, b in itertools.product((1, -1), repeat=2): V += [(0, a / P, b * P), (a / P, b * P, 0), (b * P, 0, a / P)]
V = np.array(V, float) * 1.5
e = min(np.linalg.norm(V[i] - V[j]) for i in range(20) for j in range(i + 1, 20))
edges = [(i, j) for i in range(20) for j in range(i + 1, 20) if abs(np.linalg.norm(V[i] - V[j]) - e) < 1e-9]
FCS = []
# FCS: for each icosahedron-direction, the 5 nearest vertices
dirs = []
for s1 in (1, -1):
    for s2 in (1, -1): dirs += [(0, s1, s2 * P), (s1, s2 * P, 0), (s2 * P, 0, s1)]
for dvec in dirs:
    dv = np.array(dvec) / np.linalg.norm(dvec); dd = V @ dv; idx = np.argsort(-dd)[:5]
    if abs(dd[idx[0]] - dd[idx[4]]) < 1e-9 and dd[idx[4]] - np.sort(dd)[-6] > 0.1: FCS.append(list(idx))
if len(FCS) != 12:          # the other orientation
    FCS = []
    for dvec in dirs:
        dv = np.array([dvec[1], dvec[0], dvec[2]]) / np.linalg.norm(dvec); dd = V @ dv; idx = np.argsort(-dd)[:5]
        if abs(dd[idx[0]] - dd[idx[4]]) < 1e-9: FCS.append(list(idx))
assert len(FCS) == 12, len(FCS)
O = np.zeros(3); pieces = []
for f in FCS:
    C = V[f].mean(0)
    for i, j in edges:
        if i in f and j in f:
            T = [O, C, V[i], V[j]]
            pieces.append(np.array([O] + [2 / 3 * T[x] + 1 / 3 * T[y] for x in (1, 2, 3) for y in range(4) if y != x]))
assert len(pieces) == 60
Rv = view(np.array([0.30, -1.0, 0.55]))
Rd = np.linalg.norm(V[0])
tets = []
for f in FCS:
    C = V[f].mean(0)
    for i, j in edges:
        if i in f and j in f: tets.append([O, C, V[i], V[j]])
LIGHTG = np.array([0.70, 0.73, 0.78])
corners = [(V[f].mean(0), SLATE) for f in FCS] + [(v, LIGHTG) for v in V]
groups = [(pieces[k] + 2 / 3 * X, colr) for X, colr in corners for k, T in enumerate(tets) if any(np.linalg.norm(T[m] - X) < 1e-9 for m in (1, 2, 3))]
assert len(groups) == 180
pa = render([(Hx, RED) for Hx in pieces] + groups[:5], Rv, Rd * 1.9, O)
pb = render([(Hx, RED) for Hx in pieces] + groups, Rv, Rd * 1.9, O)
W, Hh2 = 2 * W1, H1 + 210
canvas = Image.new('RGB', (W, Hh2), 'white'); d = ImageDraw.Draw(canvas)
try:
    fb = ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf', 34); fr = ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf', 26)
except OSError:
    fb = fr = ImageFont.load_default()
for k, (im, t1, t2) in enumerate(((pa, '(a) five in one face-centre pit', 'their uncut tips fill the pit exactly'),
                                   (pb, '(b) all 32 pits filled', '60 + 60 (face centres) + 120 (vertices), no overlaps'))):
    canvas.paste(im, (k * W1, 60)); d.text((k * W1 + 40, 1070), t1, fill=(30, 30, 30), font=fb); d.text((k * W1 + 40, 1115), t2, fill=(90, 90, 90), font=fr)
d.text((40, 12), 'The dodecahedron version: filling the pits', fill=(30, 30, 30), font=fb)
try:
    lg = Image.open(LOGO).convert('RGBA'); lg.thumbnail((150, 60)); canvas.paste(lg, (W - lg.width - 30, Hh2 - lg.height - 20), lg)
except Exception: pass
canvas.save(OUT)
print('240 pieces; FINAL ok' if len(pieces) + len(groups) == 240 else 'FINAL FAIL')
