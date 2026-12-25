"""Exact data for ToPyrochlore/Cells.lean (25 Dec 2026): the truncated octahedron TO (corners: permutations of
(0, ±1/4, ±1/2); cube side 1, volume 1/2) and the rhombic dodecahedron RD (corners (±1/4, ±1/4, ±1/4) and (±1/2, 0, 0)
with permutations; volume 1/4). The 14 faces of TO in a fixed order, RD's corners in the same order (face centres);
fan triangulations of both, with a separating normal for every pair of tetrahedra (exact, Fractions); tiling
certificates on the bcc and fcc lattices. Prints Lean source. With Claude (Anthropic)."""
from fractions import Fraction as F
from itertools import permutations, product, combinations
from math import gcd, atan2
import sys
h, q = F(1, 2), F(1, 4)
TO = sorted({p for a in (q, -q) for b in (h, -h) for p in permutations((F(0), a, b))})
SQ = [tuple(s if i == j else 0 for i in range(3)) for j in range(3) for s in (1, -1)]
HX = [s for s in product((1, -1), repeat=3)]
NORMALS = SQ + HX
LEVEL = {n: max(sum(a * b for a, b in zip(n, v)) for v in TO) for n in NORMALS}
dot = lambda a, b: sum(x * y for x, y in zip(a, b))
sub = lambda a, b: tuple(x - y for x, y in zip(a, b))
cross = lambda u, v: (u[1]*v[2]-u[2]*v[1], u[2]*v[0]-u[0]*v[2], u[0]*v[1]-u[1]*v[0])
FACES = [[v for v in TO if dot(n, v) == LEVEL[n]] for n in NORMALS]
CENT = [tuple(sum(v[i] for v in f) / len(f) for i in range(3)) for f in FACES]
RD = CENT[:]   # RD corners in face order
assert sorted(RD) == sorted([p for p in product((q, -q), repeat=3)] + [tuple(s if i == j else F(0) for i in range(3)) for j in range(3) for s in (h, -h)])
def faces_of(P):
    """facets of the convex hull of the corner list P (exact): planes through 3 corners with all corners on one side"""
    out = {}
    for a, b, c in combinations(P, 3):
        n = cross(sub(b, a), sub(c, a))
        if n == (0, 0, 0): continue
        d = dot(n, a); s = [dot(n, v) - d for v in P]
        if all(x <= 0 for x in s) or all(x >= 0 for x in s):
            if all(x >= 0 for x in s): n = tuple(-x for x in n); d = -d
            g = 0
            for x in n: g = gcd(g, int(x * 10**6)) if True else g
            key = frozenset(v for v in P if dot(n, v) == d)
            out[key] = n
    return out
def cyc(face, n):
    c = tuple(sum(v[i] for v in face) / len(face) for i in range(3)); u = sub(face[0], c); w = cross(n, u)
    return sorted(face, key=lambda v: atan2(float(dot(sub(v, c), w)), float(dot(sub(v, c), u))))
def prim(n):
    den = 1
    for x in n: den = den * x.denominator // gcd(den, x.denominator)
    m = [int(x * den) for x in n]; g = 0
    for x in m: g = gcd(g, abs(x))
    return tuple(x // g for x in m)
def tets_of(P):
    fs = faces_of(P); a0 = P[0]; T = []
    for f, n in fs.items():
        if a0 in f: continue
        cyc_f = cyc(list(f), n)
        for i in range(1, len(cyc_f) - 1):
            T.append((P.index(a0), P.index(cyc_f[0]), P.index(cyc_f[i]), P.index(cyc_f[i + 1])))
    return T, fs
def tvol(P, t):
    a, b, c, d = (P[i] for i in t); return abs(dot(sub(b, a), cross(sub(c, b), sub(d, c)))) / 6
def sepn(A, B):
    cands = []
    for X in (A, B):
        for a, b, c in combinations(X, 3): cands.append(cross(sub(b, a), sub(c, a)))
    EA = [sub(y, x) for x, y in combinations(A, 2)]; EB = [sub(y, x) for x, y in combinations(B, 2)]
    cands += [cross(e, f) for e in EA for f in EB]
    for n in cands:
        if n == (0, 0, 0): continue
        for s in (1, -1):
            m = tuple(s * x for x in n)
            if max(dot(m, a) for a in A) <= min(dot(m, b) for b in B): return prim(m)
    raise Exception('no separating plane')
def cert(P, nm):
    T, fs = tets_of(P); vol = sum(tvol(P, t) for t in T)
    N = set(prim(n) for n in fs.values()) | set(prim(n) for n in NORMALS)   # its own face normals (and TO's)
    for i, j in permutations(range(len(T)), 2):
        N.add(sepn([P[k] for k in T[i]], [P[k] for k in T[j]]))
    return T, vol, sorted(N), len(fs)
def lq(v): return '![' + ', '.join(f'({x.numerator} : ℚ) / {x.denominator}' if x.denominator != 1 else f'{x.numerator}' for x in v) + ']'
def ll(L): return '[' + ',\n    '.join(lq(v) for v in L) + ']'
for nm, P in (('TO', TO), ('RD', RD)):
    T, vol, N, nf = cert(P, nm)
    print(f'-- {nm}: {len(P)} corners, {nf} faces, {len(T)} tetrahedra, volume {vol}, {len(N)} normals', file=sys.stderr)
    globals()[nm + '_cert'] = (T, vol, N)
print('/-- the corners of the truncated octahedron `TO`: the permutations of `(0, ±1/4, ±1/2)` -/')
print('def toCorners : List Q3 :=\n  ' + ll(TO))
print('\n/-- the outward normals of the 14 faces of `TO`: six squares, then eight hexagons -/')
print('def toNormals : List Q3 :=\n  ' + ll([tuple(F(x) for x in n) for n in NORMALS]))
print('\n/-- the levels of the 14 face planes (`n · v ≤ level` on `TO`) -/')
print('def toLevels : List ℚ := [' + ', '.join(f'{LEVEL[n].numerator} / {LEVEL[n].denominator}' for n in NORMALS) + ']')
print('\n/-- the corners of the rhombic dodecahedron `RD`, in the order of the faces of `TO` (they are its face centres) -/')
print('def rdCorners : List Q3 :=\n  ' + ll(RD))
for nm in ('TO', 'RD'):
    T, vol, N = globals()[nm + '_cert']
    print(f'\n/-- a fan triangulation of `{nm}` (volume {vol}) -/')
    print(f'def {nm.lower()}Tets : List (ℕ × ℕ × ℕ × ℕ) := [' + ', '.join(f'({a}, {b}, {c}, {d})' for a, b, c, d in T) + ']')
    print(f'\n/-- separating normals for `{nm}`: its face normals and one for every pair of its tetrahedra -/')
    print(f'def {nm.lower()}SepNormals : List Q3 :=\n  [' + ', '.join('![' + ', '.join(str(x) for x in n) + ']' for n in N) + ']')
