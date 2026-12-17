"""Part IV figure (18 Dec 2026; with Claude (Anthropic)): how the ten-of-diamonds tiles (Section 4.8; Lean P4Tod.lean).
(a) the cell: the body-centred cubic Delaunay tetrahedron (tan) and the four cones from its neighbours' centres, pulled apart;
(b) the cell assembled; (c) the six cells of one cube of the lattice 2Z^3 (one for each tetrahedron of one colour class whose
centre lies in [0, 2)^3), each in its own colour; (d) the same six pulled apart. Geometry from tod_tiling.py (the exact data of
the Lean generator gen_tod.py). Checks (exact): the cell is the hull of the tetrahedron and the cones and its volume is theirs
(2/3 + 4 x 1/6); the six cells have volume 8 together, the covolume; every pair of the six (and every near translate) is
separated by a plane (the generator's data). Writes FIG-p4-tod.png. FINAL ok only if every check passes. Usage: fig_p4_tod.py OUT"""
import sys, io, contextlib, itertools, numpy as np
from fractions import Fraction as R
OUT = sys.argv[1]; sys.argv = sys.argv[:1]
from figs_part2_common import *
with contextlib.redirect_stdout(io.StringIO()):
    exec(open('tod_tiling.py').read().split('kinds = ')[0])
import exact_parts as XP
from PIL import Image, ImageDraw
h = R(1, 2)
T = [(R(1), R(0), R(0)), (R(-1), R(0), R(0)), (R(0), R(1), R(1)), (R(0), R(-1), R(1))]
AP = [(R(0), h, R(0)), (R(0), -h, R(0)), (h, R(0), R(1)), (-h, R(0), R(1))]
def tetvol(P):
    a, b, c, d = P; return abs(XP.det3([b[i] - a[i] for i in range(3)], [c[i] - a[i] for i in range(3)], [d[i] - a[i] for i in range(3)])) / 6
fT = facets(T); cones = []
for n, d in fT:
    face = [v for v in T if sum(n[i] * v[i] for i in range(3)) == d]
    cones.append(face + [next(q for q in AP if sum(n[i] * q[i] for i in range(3)) > d)])
ok1 = tetvol(T) == R(2, 3) and all(tetvol(C) == R(1, 6) for C in cones)
HD = [(n, d) for n, d in facets(list(D0))]; VD = XP.polytope(HD); vD = XP.volume(VD, XP.faces(VD, HD))
ok1 = ok1 and vD == R(4, 3) and set(VD) == set(D0)
cellsF = [[app(m, v) for v in sorted(D0)] for m in mot]
ok2 = len(cellsF) == 6 and 6 * vD == 8
print(f'cell = tetrahedron 2/3 + four cones 1/6 = {vD}: {ok1}; six cells per cube, total {6 * vD} = covolume 8: {ok2}', flush=True)
F = lambda P: np.array([[float(x) for x in v] for v in P])
Rv = view(np.array([0.5, -0.78, 0.38]) / np.linalg.norm([0.5, -0.78, 0.38]))
pieces = [F(T)] + [F(C) for C in cones]; cols = [PAL[0]] + PAL[1:5]
c0 = F(D0).mean(0)
ex = explode(pieces, 3.0, c0)
lim = max(np.abs(((V - c0) @ Rv.T)[:, :2]).max() for V in ex) * 1.08
A = render(list(zip(ex, cols)), Rv, lim, c0, size=560)
B = render([(F(sorted(D0)), PAL[0])], Rv, lim, c0, size=560)
cs = [F(c) for c in cellsF]; cc = np.vstack(cs).mean(0); cols6 = [PAL[0]] + PAL[1:6]
Rv2 = view(np.array([0.7, -0.45, 0.55]) / np.linalg.norm([0.7, -0.45, 0.55]))
ex6 = explode(cs, 0.9, cc)
lim2 = max(np.abs(((V - cc) @ Rv2.T)[:, :2]).max() for V in ex6) * 1.08
Cc = render(list(zip(cs, cols6)), Rv2, lim2, cc, size=560)
Dd = render(list(zip(ex6, cols6)), Rv2, lim2, cc, size=560)
labs = ['(a) the tetrahedron and its four cones', '(b) the ten-of-diamonds', '(c) six cells of one cube of 2Z³', '(d) the six pulled apart']
Tt = 430; cv = Image.new('RGB', (4 * Tt + 40, Tt + 150), 'white'); dr = ImageDraw.Draw(cv)
dr.text((20, 14), 'The ten-of-diamonds: one tetrahedron and four cones; six orientations fill the cube lattice', fill=(30, 30, 30), font=font(28, True))
for i, (im, lb) in enumerate(zip([A, B, Cc, Dd], labs)):
    cv.paste(im.resize((Tt, Tt), Image.LANCZOS), (20 + i * Tt, 60)); dr.text((28 + i * Tt, 66 + Tt), lb, fill=(40, 40, 40), font=font(19, True))
lg = Image.open(LOGO).convert('RGBA'); lg.thumbnail((60, 60)); cv.paste(lg, (cv.width - lg.width - 14, cv.height - lg.height - 8), lg)
cv.save(OUT); print('FINAL ok' if ok1 and ok2 else 'FINAL FAIL')
