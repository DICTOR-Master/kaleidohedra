# Frustruus (D0, Sunstar), exact in Q(sqrt5) (DICTO 7 Dec 2026). With Claude (Anthropic).
# Exact Sunstar points (as gap_d_seed.py / stellation-cycle gaps.py); hull facets found in floats, then each facet plane recomputed
# exactly through three exact corners and checked exactly against every point (all on one side, >= 3 on the plane).
# Outputs: exact volumes (hull, D0, Frustruus, one Frustruus-Room = 1/8) and the exact radius at which the hull crosses each cycle
# axis, as a multiple of the ladder base (to test the float recognitions 6 - 2√5, 5/3, 4/√5, 3/φ, 1.8885...).
import itertools, numpy as np, sympy as sp
from scipy.spatial import ConvexHull
r5 = sp.sqrt(5); ph = (1 + r5) / 2
def roll(v, k): return tuple(v[(i - k) % 3] for i in range(3))
D0 = [tuple(sp.Integer(c) for c in s) for s in itertools.product((1, -1), repeat=3)] + [roll((0, a / ph, b * ph), k) for a in (1, -1) for b in (1, -1) for k in range(3)]
I0 = [roll((0, a * ph, b), k) for a in (1, -1) for b in (1, -1) for k in range(3)]
pts = list(D0)
for i in range(3):
    for sg in (1, -1):
        c = [0, 0, 0]; c[i] = 2 * sg
        pts += [tuple(c[j] + p[j] / ph ** 2 for j in range(3)) for p in I0]
        pts += [tuple(c[j] + s[j] for j in range(3)) for s in itertools.product((1, -1), repeat=3)]
P = [sp.Matrix(p).applyfunc(sp.nsimplify) for p in pts]
F = np.array([[float(x) for x in p] for p in P])
def exact_hull(Pe, Fl):
    H = ConvexHull(Fl); planes = []
    for s in H.simplices:
        a, b, c = Pe[s[0]], Pe[s[1]], Pe[s[2]]; n = (b - a).cross(c - a).applyfunc(sp.radsimp); h = sp.radsimp(n.dot(a))
        if sp.simplify(h) < 0: n, h = -n, -h
        key = tuple(np.round(np.array([float(x) for x in n]) / float(h), 9))
        if key in [k for k, _, _ in planes]: continue
        vals = [sp.simplify(n.dot(p) - h) for p in Pe]
        assert all(v <= 0 for v in vals), 'facet not supporting'
        assert sum(1 for v in vals if v == 0) >= 3
        planes.append((key, n, h))
    vol = sp.nsimplify(0)
    for s in H.simplices:
        a, b, c = Pe[s[0]], Pe[s[1]], Pe[s[2]]; vol += abs(sp.Matrix.hstack(a, b, c).det()) / 6
    return planes, sp.radsimp(sp.expand(vol))
Hp, VH = exact_hull(P, F)
De = [sp.Matrix(p).applyfunc(sp.nsimplify) for p in D0]
Dp, VD = exact_hull(De, np.array([[float(x) for x in p] for p in De]))
print('hull facets', len(Hp), '| hull volume', sp.nsimplify(VH), '=', float(VH))
print('D0 volume', sp.radsimp(VD), '=', float(VD))
VF = sp.radsimp(VH - VD); print('Frustruus volume', VF, '=', float(VF), '| one Frustruus-Room', sp.radsimp(VF / 8), '=', float(VF / 8))
# axes (one per orbit) and their ladder bases
RI = sp.sqrt(ph ** 2 + 1); RD = sp.sqrt(3)
axes = {'five-fold': (sp.Matrix([0, ph, 1]) / RI, RI), 'three-fold (8)': (sp.Matrix([1, 1, 1]) / sp.sqrt(3), RD),
        'three-fold (12)': (sp.Matrix([0, 1 / ph, ph]) / RD, RD), 'two-fold (6)': (sp.Matrix([1, 0, 0]), ph),
        'two-fold (24)': ((sp.Matrix([0, ph, 1]) + sp.Matrix([1, 0, ph])) / sp.sqrt(((sp.Matrix([0, ph, 1]) + sp.Matrix([1, 0, ph])).dot(sp.Matrix([0, ph, 1]) + sp.Matrix([1, 0, ph])))), ph)}
ok = True
for name, (u, base) in axes.items():
    cand = [sp.radsimp(h / n.dot(u)) for _, n, h in Hp if float(n.dot(u)) > 1e-12]
    r = min(cand, key=lambda x: float(x)); f = sp.radsimp(sp.nsimplify(r / base))
    print(f'{name}: hull crossed at r = {sp.radsimp(r)} = {float(r):.9f}; r / base = {f} = {float(f):.9f}')
    ok = ok and abs(float(r)) > 0
print('FINAL ok' if ok and abs(float(VF) - 100.194531) < 1e-5 else 'FINAL FAIL')
