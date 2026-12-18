"""Part IV figure (18 Dec 2026; with Claude (Anthropic)): route (c) of Theorem 1, slices and joins of Part III's pinwheel 7-XXVII
(f = 1/4; exact_slice24.py, exact_join21.py). (a) the square prism |x| + |y| <= 1, |z| <= 1 filled by eight 7-XXVII (quarter
turns about z and the half-turn about the x-axis); (b) the prism sliced to |z| <= 1/2, eight 8-XXIV; (c) one 8-XXIV pulled out of
its slice; (d) the join: a 7-XXVII with its quadrilateral on top (height 2 H1, H1 = 1/2) and a mirrored one above it (height
2 H2, H2 = 1), fused across the common quadrilateral; (e) 8-XXI, the fused piece; (f) 8-XXI-1, with a prism of height 1/3 over
the quadrilateral inserted. Checks (exact): the eight pieces lie in the prism, have disjoint interiors and fill it by volume, and
the same for the slices; each slice is F8 E17 2204-1(10); the quadrilaterals coincide, the fused pieces are convex (hull volume =
sum), F8 E14 125-44 and F8 E16 1052-28. Writes FIG-p4-slices.png; FINAL ok only if every check passes. Usage: fig_p4_slices.py OUT"""
import sys, io, contextlib, itertools, numpy as np
OUT = sys.argv[1]; sys.argv = sys.argv[:1]
from figs_part2_common import *
with contextlib.redirect_stdout(io.StringIO()):
    import exact_parts as XP
from fractions import Fraction as Fr
from PIL import Image, ImageDraw
def hull_H(P):
    out = set()
    for a, b, c in itertools.combinations(P, 3):
        n = XP_cross(tuple(x - y for x, y in zip(b, a)), tuple(x - y for x, y in zip(c, a)))
        if not any(n): continue
        d = XP.dot(n, a); s = {(XP.dot(n, p) > d) - (XP.dot(n, p) < d) for p in P} - {0}
        if s == {1}: n, d = tuple(-x for x in n), -d
        if len(s) <= 1: out.add((n, d))
    return list(out)
def XP_cross(a, b): return (a[1]*b[2]-a[2]*b[1], a[2]*b[0]-a[0]*b[2], a[0]*b[1]-a[1]*b[0])
def poly(H): V = XP.polytope(H); F = XP.faces(V, H); return V, F, XP.volume(V, F)
f = Fr(1, 4)
P = [(1 - f, f, Fr(-1)), (f, f - 1, Fr(-1)), (Fr(0), Fr(0), Fr(0)), (Fr(1), Fr(0), Fr(0)), (1 - f, -f, Fr(1)), (Fr(1), Fr(0), Fr(-1)), (Fr(0), Fr(0), Fr(-1))]
rotz = lambda p: (-p[1], p[0], p[2]); hx = lambda p: (p[0], -p[1], -p[2])
copies = []
for k in range(4):
    Q = P
    for _ in range(k): Q = [rotz(p) for p in Q]
    copies += [Q, [hx(p) for p in Q]]
prism = [(sx, sy, sz) for (sx, sy) in ((1, 0), (0, 1), (-1, 0), (0, -1)) for sz in (1, -1)]
prism = [tuple(Fr(x) for x in p) for p in prism]
pc = Piece(prism); pcs = [hullP(Q) for Q in copies]
ok1 = fills(pc, pcs)
h = Fr(1, 2); slab = [((Fr(0), Fr(0), Fr(1)), h), ((Fr(0), Fr(0), Fr(-1)), h)]
sl = [poly(hull_H(Q) + slab) for Q in copies]
pcs2 = [hullP(V) for V, F, v in sl]
prism2 = [(x, y, z * h) for x, y, z in prism]
ok2 = fills(Piece(prism2), pcs2) and all(XP.signature(V, F) == 'F8 E17 2204-1(10)' for V, F, v in sl)
H1, H2, t = Fr(1, 2), Fr(1), Fr(1, 3)
L = [(x, -y, -z * H1 - H1) for x, y, z in P]; U = [(x, -y, z * H2 + H2) for x, y, z in P]
qL = sorted((x, y) for x, y, z in L if z == 0); qU = sorted((x, y) for x, y, z in U if z == 0)
vL, vU = poly(hull_H(L))[2], poly(hull_H(U))[2]
VJ, FJ, vJ = poly(hull_H(L + U))
U1 = [(x, y, z + t) for x, y, z in U]; QP = [(x, y, z) for x, y in qL for z in (Fr(0), t)]
VJ1, FJ1, vJ1 = poly(hull_H(L + U1)); vQ = poly(hull_H(QP))[2]
ok3 = qL == qU and vJ == vL + vU and XP.signature(VJ, FJ) == 'F8 E14 125-44' and vJ1 == vL + vU + vQ and XP.signature(VJ1, FJ1) == 'F8 E16 1052-28'
print(f'eight 7-XXVII fill the prism: {ok1}; eight 8-XXIV fill the slice, 2204-1(10): {ok2}; joins 8-XXI 125-44 and 8-XXI-1 1052-28 convex: {ok3}', flush=True)
fl = lambda V: np.array([[float(x) for x in p] for p in V])
cols8 = [PAL[0]] + PAL[1:8]
Rv = view(np.array([0.62, -0.55, 0.56]) / np.linalg.norm([0.62, -0.55, 0.56]))
def pan(items, center=None, lim=None, size=520):
    allv = np.vstack([V for V, _ in items]); c = allv.mean(0) if center is None else center
    if lim is None: lim = np.abs(((allv - c) @ Rv.T)[:, :2]).max() * 1.1
    return render(items, Rv, lim, c, size=size)
A8 = [fl(Q) for Q in copies]; S8 = [fl(V) for V, F, v in sl]
lim0 = np.abs(((np.vstack(A8)) @ Rv.T)[:, :2]).max() * 1.25
pa = pan(list(zip(A8, cols8)), np.zeros(3), lim0); pb = pan(list(zip(S8, cols8)), np.zeros(3), lim0)
out1 = [S8[0] + np.array([0.9, -0.9, 0.0])] + S8[1:]
pc_ = pan(list(zip(out1, cols8)), np.zeros(3), lim0 * 1.25)
Lf, Uf = fl(L), fl(U)
Rv = best_view(fl(VJ))   # the joins from their own most informative side
pd = pan([(Lf - np.array([0, 0, 0.35]), PAL[0]), (Uf + np.array([0, 0, 0.35]), PAL[1])])
pe = pan([(fl(VJ), PAL[0])]); pf = pan([(fl(L), PAL[0]), (fl(QP), GREY), (fl(U1), PAL[1])])
labs = ['(a) eight 7-XXVII in the prism', '(b) sliced: eight 8-XXIV', '(c) one 8-XXIV pulled out', '(d) two 7-XXVII to be joined',
        '(e) the join 8-XXI', '(f) 8-XXI-1: a prism inserted']
Tt = 380; cv = Image.new('RGB', (3 * Tt + 40, 2 * (Tt + 40) + 110), 'white'); dr = ImageDraw.Draw(cv)
dr.text((20, 14), "Slices and joins of Part III's pinwheel 7-XXVII", fill=(30, 30, 30), font=font(28, True))
for i, (im, lb) in enumerate(zip([pa, pb, pc_, pd, pe, pf], labs)):
    r, cc = divmod(i, 3); x = 20 + cc * Tt; y = 60 + r * (Tt + 40)
    cv.paste(im.resize((Tt, Tt), Image.LANCZOS), (x, y)); dr.text((x + 6, y + Tt + 4), lb, fill=(40, 40, 40), font=font(18, True))
lg = Image.open(LOGO).convert('RGBA'); lg.thumbnail((60, 60)); cv.paste(lg, (cv.width - lg.width - 14, cv.height - lg.height - 8), lg)
cv.save(OUT); print('FINAL ok' if ok1 and ok2 and ok3 else 'FINAL FAIL')
