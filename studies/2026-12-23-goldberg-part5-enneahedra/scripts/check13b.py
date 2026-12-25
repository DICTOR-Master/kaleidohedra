"""13-I from interlocking layers (25 Dec 2026): exact checks on the cell at a = 1/6, h^2 = 1/20, t = 0 (attempt13b.py).
(1) the cells of the four rotation classes are images of one another under the screw (quarter turn about the 4-fold axis
through the origin, rise h), so all cells are congruent; (2) volume = h/2 (4 cells per unit square and period 2h);
(3) faces: Goldberg's 2 rhombs, 2 isosceles pentagons, 8 skew pentagons, 1 hexagon (real metric: z scaled by h).
Coordinates (x, y, z/h). With Claude (Anthropic)."""
import os, sys, itertools
from fractions import Fraction as Fr
HERE = os.path.dirname(os.path.abspath(__file__)); __file__ = os.path.join(HERE, 'attempt13b.py')
src = open(os.path.join(HERE, 'attempt13b.py')).read(); exec(src[:src.index('seen = {}')])
A, H2 = Fr(int(sys.argv[1]), int(sys.argv[2])) if len(sys.argv) > 2 else Fr(1, 6), Fr(int(sys.argv[3]), int(sys.argv[4])) if len(sys.argv) > 4 else Fr(1, 20)
def cellVH(p, a, h2, t=Fr(0)):
    P = points(a, h2, t); H = []
    for q in P:
        if q == p: continue
        dx, dy, k = q[0] - p[0], q[1] - p[1], q[2] - p[2]
        if dx * dx + dy * dy + k * k * h2 > Fr(9, 4) + 4 * h2: continue
        H.append(((2 * dx, 2 * dy, 2 * k * h2), q[0]**2 + q[1]**2 + q[2]**2 * h2 - p[0]**2 - p[1]**2 - p[2]**2 * h2))
    box = [((Fr(s if i == 0 else 0), Fr(s if i == 1 else 0), Fr(s if i == 2 else 0)), Fr(50 if i < 2 else 500)) for i in range(3) for s in (1, -1)]
    act = H[:]; V = polyF(act + box)
    act = [nd for nd in act if sum(1 for v in V if dot(nd[0], v) == nd[1]) >= 3]
    V = polyF(act); return V, act
ok = True
def check(nm, c):
    global ok; print(('ok   ' if c else 'FAIL ') + nm, flush=True); ok &= bool(c)
b = Fr(1, 2) - A; base = [(A, b), (-b, A), (-A, -b), (b, -A)]
cells = [cellVH((x, y, c % 2), A, H2) for c, (x, y) in enumerate(base)]
s0 = sig(*cells[0]); print('signature', s0)
check("Goldberg's 13-I row F13 E32 1(10)20-1(20)", s0 == 'F13 E32 1(10)20-1(20)')
rot = lambda v, n: [(v[0], v[1], v[2]), (-v[1], v[0], v[2] + 1), (-v[0], -v[1], v[2] + 2), (v[1], -v[0], v[2] + 3)][n]
for c in (1, 2, 3):
    img = sorted(rot(v, c) for v in cells[0][0])
    tgt = sorted((v[0], v[1], v[2] + (c - c % 2)) for v in cells[c][0])   # class c cell sits at height c%2; screw^c raises by c
    check(f'class {c} cell = screw^{c} image of class 0 cell (corners, exact)', img == tgt)
V, Hh = cells[0]; vv = vol(V, Hh)
check(f'volume in (x, y, z/h) = {vv} = 1/2 (real volume h/2)', vv == Fr(1, 2))
F = faces(V, Hh)
def rd2(p, q): return (p[0] - q[0])**2 + (p[1] - q[1])**2 + (p[2] - q[2])**2 * H2
kinds = {}
for f in F:
    Q = [tuple(v) for v in (f[1] if isinstance(f, tuple) and len(f) == 2 and isinstance(f[1], (list, tuple)) and len(f[1]) >= 3 and isinstance(f[1][0], tuple) else f)]
    import numpy as np, math
    X = np.array([[float(c) for c in v] for v in Q]); X[:, 2] *= math.sqrt(float(H2)); c0 = X.mean(0)
    nrm = np.cross(X[1] - X[0], X[2] - X[0]); nrm /= np.linalg.norm(nrm); u = X[0] - c0; u /= np.linalg.norm(u); w = np.cross(nrm, u)
    order = sorted(range(len(Q)), key=lambda i: math.atan2((X[i] - c0) @ w, (X[i] - c0) @ u)); Q = [Q[i] for i in order]
    n = len(Q); sides = [rd2(Q[i], Q[(i + 1) % n]) for i in range(n)]
    desc = f'{n}-gon'
    if n == 4: desc += ' rhomb' if len(set(sides)) == 1 else (' kite' if sides[0] == sides[1] and sides[2] == sides[3] or sides[1] == sides[2] and sides[3] == sides[0] else ' quadrilateral')
    if n == 5:
        sym = any(all(rd2(Q[i % 5], Q[j % 5]) == rd2(Q[(2 * k - i) % 5], Q[(2 * k - j) % 5]) for i in range(5) for j in range(5)) for k in range(5))   # mirror through corner k
        desc += ' isosceles (mirror-symmetric)' if sym else ' skew'
    nz = Hh[[i for i, (nn, d) in enumerate(Hh)][F.index(f)]][0][2] if False else None
    kinds[desc] = kinds.get(desc, 0) + 1
print('faces:', kinds)
check('2 rhombs, 2 isosceles pentagons, 8 skew pentagons, 1 hexagon',
      kinds == {'4-gon rhomb': 2, '5-gon isosceles (mirror-symmetric)': 2, '5-gon skew': 8, '6-gon': 1})
print('corners (x, y, z/h):'); [print('  ', tuple(str(c) for c in v)) for v in V]
print('FINAL ok' if ok else 'FINAL FAIL')
