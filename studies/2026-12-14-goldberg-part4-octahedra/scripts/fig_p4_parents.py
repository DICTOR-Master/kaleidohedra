"""Part IV figure (18 Dec 2026; with Claude (Anthropic)): octahedra put back into the solids they are cut from (route (b) of
Theorem 1: parts by symmetry). Six cases, each piece with its images under symmetries of the parent, built exactly (Fractions)
as intersections of half-spaces: 8-XIII, a quarter of the rhombic dodecahedron (planes z = 0 and 3x + y = 0); 8-XVIII, a sixth
of the truncated octahedron (three planes through the 3-fold axis); 8-XV, a quarter of the square honeycomb cell (H = t = 1/2);
8-IX, a half of the twelve-faced rectangular cell 12-II (a, b, u, w, L = 1, 2, 1/2, 1/2, 1; plane x = 0); 8-XII, a quarter of
the pencil cube (x = 0, y = 0); 8-X, a quarter of the ten-of-diamonds (the octagon-ten z <= 1/2 halved by x + y/2 = 0; the
upper octagon-ten by the image plane under (y, x, 1 - z)). Checks (exact): every copy has 8 faces and Goldberg's formula, the
copies are congruent (one carried onto the others by a symmetry of the parent, found), and their volumes add up to the parent's
(they fill it, the parent being convex and the copies interior-disjoint as sign regions of the cutting planes). Left: assembled,
copies in neutral colours, the first tan; right: pulled apart. Writes FIG-p4-parents.png. FINAL ok only if every check passes.
Usage: fig_p4_parents.py OUT.png"""
import sys, itertools, io, contextlib, numpy as np
from fractions import Fraction as R
OUT = sys.argv[1]; sys.argv = sys.argv[:1]
from figs_part2_common import *
with contextlib.redirect_stdout(io.StringIO()):
    import exact_parts as XP
from PIL import Image, ImageDraw
h = R(1, 2)
def Hs(L): return [(tuple(R(x) for x in n), R(d)) for n, d in L]
def hullH(pts):
    H = []
    for a, b, c in itertools.combinations(pts, 3):
        u = [b[i] - a[i] for i in range(3)]; v = [c[i] - a[i] for i in range(3)]
        n = (u[1]*v[2]-u[2]*v[1], u[2]*v[0]-u[0]*v[2], u[0]*v[1]-u[1]*v[0])
        if not any(n): continue
        d = XP.dot(n, a); s = [XP.dot(n, p) - d for p in pts]
        if all(x <= 0 for x in s): H.append((n, d))
        elif all(x >= 0 for x in s): H.append((tuple(-x for x in n), -d))
    return H
def cut(H, planes):
    """sign regions of planes through the origin (n.x <= d form given as (n, d)); returns the non-empty parts"""
    out = []
    for sg in itertools.product((1, -1), repeat=len(planes)):
        Hp = H + [(tuple(s * x for x in n), s * d) for s, (n, d) in zip(sg, planes)]
        V = XP.polytope(Hp)
        if len(V) >= 4:
            F = XP.faces(V, Hp)
            if XP.volume(V, F) > 0: out.append((V, F))
    return out
RD = Hs(XP.RD); TO = Hs(XP.TO); SQ = Hs(XP.SQ)
z0 = lambda n: (tuple(R(x) for x in n), R(0))
CASES = []
CASES.append(('8-XIII: a quarter of the rhombic dodecahedron', '143-36', RD, cut(RD, [z0((0, 0, 1)), z0((3, 1, 0))])))
CASES.append(('8-XVIII: a sixth of the truncated octahedron', '1214-28', TO, cut(TO, [z0((1, 2, -1)), z0((-1, 1, -2)), z0((-2, -1, -1))])))
CASES.append(('8-XV: a quarter of the square honeycomb cell', '1232-1(10)', SQ, cut(SQ, [z0((1, -1, 0)), z0((-1, -1, 2))])))
a, b, u, w, L = R(1), R(2), h, h, R(1)
C12 = [(sa * a, sb * b, sz * L) for sa in (1, -1) for sb in (1, -1) for sz in (1, -1)] + \
      [(sa * a, R(0), sz * (L + w)) for sa in (1, -1) for sz in (1, -1)] + [(R(0), sb * b, sz * (L + u)) for sb in (1, -1) for sz in (1, -1)] + \
      [(R(0), R(0), sz * (L + u + w)) for sz in (1, -1)]
H12 = hullH(C12)
CASES.append(('8-IX: a half of the rectangular cell 12-II', '2060-(12)', H12, cut(H12, [z0((1, 0, 0))])))
PC = [(R(sx), R(sy), R(sz)) for sx in (1, -1) for sy in (1, -1) for sz in (1, -1)] + [(R(0), R(0), R(2)), (R(0), R(0), R(-2))]
HPC = hullH(PC)
CASES.append(('8-XII: a quarter of the pencil cube', '44-44', HPC, cut(HPC, [z0((1, 0, 0)), z0((0, 1, 0))])))
DP = [(R(1), R(0), R(0)), (R(-1), R(0), R(0)), (R(0), h, R(0)), (R(0), -h, R(0)),
      (R(0), R(1), R(1)), (R(0), R(-1), R(1)), (h, R(0), R(1)), (-h, R(0), R(1))]
HD = hullH(DP)
low = cut(HD + [((R(0), R(0), R(1)), h)], [z0((1, h, 0))])
up = cut(HD + [((R(0), R(0), R(-1)), -h)], [z0((h, 1, 0))])
CASES.append(('8-X: a quarter of the ten-of-diamonds', '1052-109', HD, low + up))
SYM = [(p, s) for p in itertools.permutations(range(3)) for s in itertools.product((1, -1), repeat=3)]
def motions(V0, V1, c0, c1):
    """a signed permutation about the parent's centre carrying V0 onto V1, with z -> 1 - z allowed (ten-of-diamonds)"""
    for p, s in SYM:
        f = lambda v: tuple(s[i] * (v[p[i]] - c0[p[i]]) + c1[i] for i in range(3))
        if {f(v) for v in V0} == set(V1): return (p, s)
    return None
ok = True; rows = []
for name, gold, PH, parts in CASES:
    PV = XP.polytope(PH); PF = XP.faces(PV, PH); pvol = XP.volume(PV, PF)
    c = tuple(sum(v[i] for v in PV) / len(PV) for i in range(3))
    sigs = [XP.signature(V, F) for V, F in parts]
    vols = sum(XP.volume(V, F) for V, F in parts)
    cong = all(motions(parts[0][0], V, c, c) is not None for V, F in parts)
    good = all(sg.startswith('F8') and sg.endswith(gold) for sg in sigs) and vols == pvol and cong
    print(f'{name}: {len(parts)} copies, {sigs[0]} (Goldberg {gold}); volumes {vols} of {pvol}; congruent by a symmetry: {cong}  {"ok" if good else "FAIL"}', flush=True)
    ok &= good
    rows.append((name, np.array([[float(x) for x in v] for v in PV]), [np.array([[float(x) for x in v] for v in V]) for V, F in parts]))
T = 420; HD_ = 50; W = 40 + 2 * T
cv = Image.new('RGB', (2 * W, (len(rows) + 1) // 2 * (HD_ + T) + 120), 'white'); dr = ImageDraw.Draw(cv)
dr.text((20, 16), 'Pieces in their parents: assembled and pulled apart', fill=(30, 30, 30), font=font(32, True))
for i, (name, parent, copies) in enumerate(rows):
    x0 = 20 + (i % 2) * W; y0 = 80 + (i // 2) * (HD_ + T)
    dr.text((x0 + 4, y0 + 4), name, fill=(30, 30, 30), font=font(24, True))
    off = copies[0].mean(0) - parent.mean(0); off = off / (np.linalg.norm(off) or 1)
    cands = [np.array(d, float) / np.linalg.norm(d) for d in [(0.72, 0.48, 0.5), (0.5, -0.7, 0.5), (-0.6, 0.6, 0.5), (0.3, 0.8, -0.5),
             (0.9, 0.1, 0.4), (-0.2, -0.6, 0.77), (0.6, 0.6, -0.5), (-0.8, -0.3, 0.5), (0.55, -0.55, 0.62), (-0.55, -0.55, 0.62),
             (-0.55, 0.55, 0.62), (0.55, 0.55, 0.62), (0.55, -0.55, -0.62), (-0.55, -0.55, -0.62), (-0.55, 0.55, -0.62), (0.55, 0.55, -0.62)]]
    def seen(d):   # number of the parent's faces turned to the viewer, as best_view counts them
        return sum(1 for n, idx in faces(parent) if n @ d > 0.12)
    m = max(seen(d) for d in cands)
    d = max([d for d in cands if seen(d) >= m - 1], key=lambda d: d @ off)   # an informative view with the tan copy in front
    Rv = view(d); cols = [PAL[0]] + [PAL[1 + (j % (len(PAL) - 1))] for j in range(len(copies) - 1)]
    ex = explode(copies, 1.1, parent.mean(0))
    lim = max(np.abs(((V - parent.mean(0)) @ Rv.T)[:, :2]).max() for V in ex) * 1.08
    A = render([(V, col) for V, col in zip(copies, cols)], Rv, lim, parent.mean(0), size=520)
    B = render([(V, col) for V, col in zip(ex, cols)], Rv, lim, parent.mean(0), size=520)
    cv.paste(A.resize((T, T), Image.LANCZOS), (x0, y0 + HD_)); cv.paste(B.resize((T, T), Image.LANCZOS), (x0 + T, y0 + HD_))
lg = Image.open(LOGO).convert('RGBA'); lg.thumbnail((70, 70)); cv.paste(lg, (cv.width - lg.width - 16, cv.height - lg.height - 10), lg)
cv.save(OUT); print('FINAL ok' if ok else 'FINAL FAIL')
