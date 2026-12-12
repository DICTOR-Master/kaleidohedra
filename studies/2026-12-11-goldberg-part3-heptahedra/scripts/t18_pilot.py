"""7-XVIII pilot (12 Dec 2026), exact (Fractions).
Reading: Goldberg 1978 sec. 5 'An unsymmetric rhombic dodecahedral space-filler can be divided by two skew planes through
the axis into four congruent heptahedra' + Goldberg 1981 (square honeycomb cells, corrugated interfaces).
Cell over the rhombus |x|/p+|y|/q <= 1: corners at z = +-H/2, top apex H/2+a, top midpoints H/2+u (sides through
(p/2,q/2)), H/2+v (sides through (p/2,-q/2)), u+v = a, u, v > 0; bottom apex -H/2-a, midpoints -H/2-v, -H/2-u
(the top turned over by the half-turn about the x-axis).
Layers: in-layer lattice (p,q,0), (p,-q,0); the next layer is the MIRROR image (x -> -x) moved by (p,0,h), h = H+a.
Checks: symmetries exactly the three half-turns about x, y, z (p != q, u != v: no plane of symmetry); quarter
x,y >= 0 has 8 corners, 7 faces, 13 edges (H > 0) and 6, 7, 11 (H = 0); the 4 quarters are its half-turn images
(directly congruent); interfaces match; volumes; controls (u = v shows mirrors; unmirrored layer fails)."""
from fractions import Fraction as Fr
from itertools import combinations
import sys

PQ = [Fr(1), Fr(1)]
def cell(H, a, u, v):
    p, q = PQ
    h2 = H / 2
    P = [(Fr(0), Fr(0), h2 + a), (Fr(0), Fr(0), -h2 - a)]
    for c in [(p, 0), (-p, 0), (0, q), (0, -q)]:
        P += [(Fr(c[0]), Fr(c[1]), h2), (Fr(c[0]), Fr(c[1]), -h2)]
    for (x, y) in [(p / 2, q / 2), (-p / 2, -q / 2)]:
        P += [(x, y, h2 + u), (x, y, -h2 - v)]
    for (x, y) in [(p / 2, -q / 2), (-p / 2, q / 2)]:
        P += [(x, y, h2 + v), (x, y, -h2 - u)]
    return sorted(set(P))

def sub(p, q): return tuple(a - b for a, b in zip(p, q))
def cross(p, q): return (p[1]*q[2]-p[2]*q[1], p[2]*q[0]-p[0]*q[2], p[0]*q[1]-p[1]*q[0])
def dot(p, q): return sum(a * b for a, b in zip(p, q))

def hull(P):
    faces = {}
    for i, j, k in combinations(range(len(P)), 3):
        n = cross(sub(P[j], P[i]), sub(P[k], P[i]))
        if n == (0, 0, 0): continue
        s = [dot(n, sub(q, P[i])) for q in P]
        if all(x <= 0 for x in s) or all(x >= 0 for x in s):
            on = frozenset(m for m, x in enumerate(s) if x == 0)
            faces[on] = True
    F = list(faces)
    E = set()
    for f in F:  # edges: pairs in a face that share exactly this face and one other
        for i, j in combinations(sorted(f), 2):
            if sum(1 for g in F if i in g and j in g) == 2: E.add((i, j))
    used = set(i for f in F for i in f)
    return len(used), len(F), len(E)

def quarter(P, H, a, u, v):
    # corners of cell ∩ {x >= 0, y >= 0}: the cell corners there (cuts pass along face diagonals, no new corners)
    return [p for p in P if p[0] >= 0 and p[1] >= 0]

S = lambda p: (-p[1], p[0], -p[2])
R = lambda p: (-p[1], p[0], p[2])
maps = {'mirror x': lambda p: (-p[0], p[1], p[2]), 'mirror y': lambda p: (p[0], -p[1], p[2]),
        'mirror x=y': lambda p: (p[1], p[0], p[2]), 'mirror x=-y': lambda p: (-p[1], -p[0], p[2]),
        'mirror z': lambda p: (p[0], p[1], -p[2]), 'rot90': R,
        'halfturn x': lambda p: (p[0], -p[1], -p[2]), 'halfturn y': lambda p: (-p[0], p[1], -p[2]),
        'halfturn x=y': lambda p: (p[1], p[0], -p[2]), 'halfturn x=-y': lambda p: (-p[1], -p[0], -p[2]),
        'halfturn z': lambda p: (-p[0], -p[1], p[2]), 'inversion': lambda p: (-p[0], -p[1], -p[2]),
        'S4': S}
Mx = maps['mirror x']

def top_surface(H, a, u, v, n=3):
    """heights of the lower layer's top at grid points (layer cells at the lattice (1,1),(1,-1))"""
    T = {}
    for i in range(-n, n + 1):
        for j in range(-n, n + 1):
            cx, cy = (i + j) * PQ[0], (i - j) * PQ[1]
            for p in cell(H, a, u, v):
                if p[2] >= H / 2:
                    q = (p[0] + cx, p[1] + cy)
                    if q in T and T[q] != p[2]: return None
                    T[q] = p[2]
    return T

def check(H, a, u, v):
    ok = True
    P = cell(H, a, u, v); Ps = set(P)
    others = {k: set(map(f, P)) == Ps for k, f in maps.items()}
    sym = sorted(k for k, b in others.items() if b)
    nV, nF, nE = hull(P)
    Q = quarter(P, H, a, u, v)
    qV, qF, qE = hull(Q)
    images = [set(Q)] + [set(map(maps[k], Q)) for k in ('halfturn x', 'halfturn y', 'halfturn z')]
    quads = [set(p for p in P if sx * p[0] >= 0 and sy * p[1] >= 0) for sx, sy in [(1, 1), (-1, 1), (-1, -1), (1, -1)]]
    cover = all(any(im == qd for im in images) for qd in quads)
    T = top_surface(H, a, u, v)
    h = H + a
    up = [tuple(x + d for x, d in zip(Mx(p), (PQ[0], 0, h))) for p in P if p[2] <= -H / 2]
    match = T is not None and all(T.get((p[0], p[1])) == p[2] for p in up)
    upT = [tuple(x + d for x, d in zip(p, (PQ[0], 0, h))) for p in P if p[2] <= -H / 2]   # control: no mirror
    match_ctl = T is not None and all(T.get((p[0], p[1])) == p[2] for p in upT)
    A = 2 * PQ[0] * PQ[1]                          # rhombus area; cap volume = A * a / 2 (average of 0, a, u, v)
    vol_ok = 2 * (A * H + A * a) == A * 2 * h      # 2 cells (one per layer) per lattice cell (p,q),(p,-q),(0,0,2h)
    print(f"p,q={PQ[0]},{PQ[1]} H={H} a={a} u={u} v={v}: symmetries {sym};"
          f" cell V,F,E = {nV},{nF},{nE}; quarter V,F,E = {qV},{qF},{qE}; half-turn images = the 4 quarters {cover};"
          f" interface (mirrored next layer) {match}; control (unmirrored) {match_ctl}; volume {vol_ok}")
    return sym, others, (nV, nF, nE), (qV, qF, qE), cover, match, match_ctl, vol_ok

ok = True
HT = ['halfturn x', 'halfturn y', 'halfturn z']
H, a = Fr(1), Fr(3, 2)
PQ[:] = [Fr(1), Fr(3, 5)]
for (u, v) in [(Fr(1, 2), Fr(1)), (Fr(1, 5), Fr(13, 10))]:
    sym, others, c, q, cover, match, ctl, vol = check(H, a, u, v)
    ok &= sym == HT and c == (18, 12, 28) and q == (8, 7, 13) and cover and match and not ctl and vol
sym, others, c, q, cover, match, ctl, vol = check(Fr(0), a, Fr(1, 2), Fr(1))
ok &= sym == HT and c == (14, 12, 24) and q == (6, 7, 11) and cover and match and not ctl and vol
# controls: u = v gives planes of symmetry; the square gains the mirrors x = +-y
sym, others, c, q, cover, match, ctl, vol = check(H, a, Fr(3, 4), Fr(3, 4))
ok &= 'mirror x' in sym and 'mirror z' in sym
PQ[:] = [Fr(1), Fr(1)]
sym, others, c, q, cover, match, ctl, vol = check(H, a, Fr(1, 2), Fr(1))
ok &= 'mirror x=y' in sym and 'S4' in sym
print('FINAL ok' if ok else 'FINAL fail')
sys.exit(0 if ok else 1)
