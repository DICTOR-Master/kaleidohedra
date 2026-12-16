"""DICTO 16 Dec 2026: "building from the basis of Cleo-Icos inside the icosahedron ... projecting lines outwards and cutting inwards,
also bearing in mind higher dimensional shadows". Check: the vertex layers of the 600-cell seen from a vertex (the slices w = const),
and which of its five inscribed 24-cells' vertices lie in each layer. Classical facts (Coxeter, Regular Polytopes, ch. 8; the 120
vertices of the 600-cell are the union of five disjoint 24-cells); we only recompute them. Exact coordinates in Q(sqrt5) (sympy).
With Claude (Anthropic)."""
import itertools, sympy as sp
from collections import defaultdict
phi = (1 + sp.sqrt(5)) / 2; h = sp.Rational(1, 2)
V = set()
for i in range(4):
    for s in (1, -1):
        v = [sp.Integer(0)] * 4; v[i] = sp.Integer(s); V.add(tuple(v))
for sg in itertools.product((h, -h), repeat=4): V.add(tuple(sg))
base = (phi / 2, h, 1 / (2 * phi), 0)
even = [p for p in itertools.permutations(range(4)) if sp.combinatorics.Permutation(list(p)).is_even]
for p in even:
    for sg in itertools.product((1, -1), repeat=3):
        v = [0] * 4; vals = [base[0] * sg[0], base[1] * sg[1], base[2] * sg[2], 0]
        for k in range(4): v[p[k]] = sp.nsimplify(vals[k])
        V.add(tuple(sp.nsimplify(x) for x in v))
V = list({tuple(sp.radsimp(sp.sympify(x)) for x in v) for v in V})
assert len(V) == 120, len(V)
C24 = set(v for v in V if all(x in (0, 1, -1, h, -h) for x in v))      # the 24-cell of the 8 + 16 simple vertices
assert len(C24) == 24
L = defaultdict(list)
for v in V: L[sp.nsimplify(v[3])].append(v)
def shape(P):
    n = len(P); P = [sp.Matrix(p[:3]) for p in P]
    if n <= 1: return 'point'
    d2 = sorted({sp.nsimplify(sp.radsimp((a - b).dot(a - b))) for a, b in itertools.combinations(P, 2)}, key=float)
    m = d2[0]; deg = [sum(1 for q in P if q is not p and sp.simplify((p - q).dot(p - q) - m) == 0) for p in P]
    return {(4, 4): 'tetrahedron', (6, 4): 'octahedron', (8, 3): 'cube', (12, 5): 'icosahedron', (20, 3): 'dodecahedron', (30, 4): 'icosidodecahedron'}.get((n, deg[0]), f'{n} points, degree {deg[0]}') + ('' if len(set(deg)) == 1 else ' (irregular)')
ok = True
print('slices w = const of the 600-cell (vertex at w = 1), shadow = (x, y, z):')
for w in sorted(L, key=float, reverse=True):
    P = L[w]; Q = [v for v in P if v in C24]
    ev = [v for v in Q if sum(1 for x in v if x == -h) % 2 == 0 and all(abs(x) == h for x in v)]
    s1, s2 = shape(P), (shape(Q) if Q else '-')
    print(f'  w = {str(w):14s} {len(P):3d} vertices: {s1:18s} | of these in one 24-cell: {len(Q):2d}: {s2:12s}' + (f' | one 16-cell half: {shape(ev)}' if ev else ''))
print("FINAL ok" if len(V) == 120 and len(C24) == 24 else "FINAL FAIL")
