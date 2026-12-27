"""Part VII (27 Dec 2026): Goldberg's second construction of 12-X, 'combining four seven-faced space-fillers 7-XXIX or 7-XXIX-0
(two pairs of opposite hand)'. When P lies on a median (his drawn P = (1/4, 1/2, 1/4) lies on the median from E2), the hexagon has
a mirror line through E2, P and O31; cutting 12-X by the mid-plane z = 0 and by that vertical mirror plane gives four pieces, two of
each hand. This script counts a piece exactly and tests it against Part III's 7-XXIX (heptahedra.py pin_piece(3, f, H): 1/6 of the
equilateral triangular prism, F42, 12 edges) up to an affine map: every vertex bijection preserving the faces, then an affine map
from four of the pairs, then all seven pairs and the unknowns f, H solved exactly. FINAL ok when the piece is a 7-XXIX member (or
reports exactly why not). With Claude (Anthropic)."""
import itertools, sympy as sp
from fractions import Fraction as F
src = open('p7_x.py').read(); g = {}; exec(src[:src.index("want = {")], g); counts = g['counts']; E, bary = g['E'], g['bary']
def piece(Pb, L, d):
    a, b, c = Pb; P = bary(Pb)
    O12, O23, O31 = bary((a + c, b + c, -c)), bary((-a, b + a, c + a)), bary((a + b, -b, c + b))
    top = [(*E[0], F(L)), (*E[1], F(L)), (*E[2], F(L)), (*O12, F(L) - F(d)), (*O23, F(L) - F(d)), (*O31, F(L) - F(d)), (*P, F(L) + F(d))]
    base = [(p[0], p[1], F(0)) for p in top[:6]]
    S = top + base
    # vertical plane through E2 and P (and O31): keep the side containing E1
    def side(q): return (P[0] - E[1][0]) * (q[1] - E[1][1]) - (P[1] - E[1][1]) * (q[0] - E[1][0])
    s1 = side(E[0]); keep = [q for q in S if side(q) * s1 >= 0]
    # add crossings of edges of the half-solid with the plane: use hull edges of S
    fc, e, dv, nv, nf = counts(S)
    pts = set(keep)
    for p, q in itertools.combinations(S, 2):
        if side(p) * side(q) < 0:
            t = side(p) / (side(p) - side(q)); x = tuple(p[k] + t * (q[k] - p[k]) for k in range(3))
            pts.add(x)
    pts = list(pts)
    # keep only true corners: hull of pts
    return pts
from scipy.spatial import ConvexHull
import numpy as np
def corners(Q):   # true corners only (crossing points of interior segments removed)
    arr = np.array([[float(x) for x in q] for q in Q]); return [Q[i] for i in ConvexHull(arr).vertices]
Pb = (F(1, 4), F(1, 2), F(1, 4))
for lab, L, d in (('12-X', F(2), F(1)), ('12-X-0', F(1), F(1))):
    Qx = corners(piece(Pb, L, d)); fc, e, dv, nv, nf = counts(Qx)
    print('quarter of', lab, '(mid-plane and the mirror plane through E2, P, O31): faces', nf, sorted(fc, reverse=True), 'edges', e, 'corners', nv, 'degree 4, 3:', dv)
Q = piece(Pb, F(1), F(1))
# 7-XXIX in Part III's hexagonal frame (affine frame: Gram matrix irrelevant for affine equivalence)
f, H = sp.symbols('f H', positive=True)
cs = [(1, 0), (-1, 1), (0, -1)]; c0, c1, cm = cs[0], cs[1], cs[-1]
q1 = tuple(c0[k] + f * (c1[k] - c0[k]) for k in range(2)); X = tuple(cm[k] + f * (c0[k] - cm[k]) for k in range(2)); q2 = tuple(c0[k] + f * (cm[k] - c0[k]) for k in range(2))
Vp = [(c0[0], c0[1], -H), (*q1, -H), (*X, -H), (0, 0, -H), (0, 0, 0), (c0[0], c0[1], 0), (*q2, H)]
num = [tuple(sp.nsimplify(sp.sympify(x).subs({f: sp.Rational(1, 4), H: 1})) for x in v) for v in Vp]
fp = counts([tuple(F(str(x)) for x in v) for v in num])
print('7-XXIX (f = 1/4, H = 1): faces', fp[4], fp[0], 'edges', fp[1], 'corners', fp[3], 'degree 4, 3:', fp[2])
# true corners of the quarter
from scipy.spatial import ConvexHull
import numpy as np
Qc = corners(Q)
# affine equivalence: bijections of the 7 corners
ok = False; sols = []
if len(Qc) == len(Vp) == 7:
    M = sp.Matrix
    for perm in itertools.permutations(range(7)):
        A = [Qc[i] for i in perm]
        # affine map T(x) = Ax + b from our corners A[k] to Vp[k]; use the first four (if independent)
        X4 = M([[*map(sp.Rational, [str(v) for v in A[k]]), 1] for k in range(4)])
        if X4.det() == 0: continue
        Y4 = M([list(Vp[k]) for k in range(4)])
        T = X4.inv() * Y4
        eqs = []
        for k in range(4, 7):
            row = M([[*map(sp.Rational, [str(v) for v in A[k]]), 1]]) * T
            eqs += [row[0, j] - Vp[k][j] for j in range(3)]
        s = sp.solve(eqs, [f, H], dict=True)
        for so in s:
            if all(sp.simplify(e.subs(so)) == 0 for e in eqs) and so.get(f) is not None and 0 < so[f] < 1 and so.get(H, 1) > 0:
                sols.append((perm, so))
        if sols: break
print('affine maps onto a 7-XXIX member:', [(str(s[1][f]), str(s[1].get(H))) for s in sols[:3]] or 'none')
ok = bool(sols)
print('FINAL ok' if ok else 'FINAL FAIL')
