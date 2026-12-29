# geom.py -- exact geometry shared by the scripts of study 2026-12-29-keyed-heptahedron (tie 8). Fractions only.
# The piece: the regular heptahedron of #127 (Conway-Torquato piece): H = tetrahedron (0,0,0),(0,3,3),(3,0,3),(3,3,0)
# with its three outer corners cut at 1/3. H = CORE (truncated tetrahedron) + TET (small tetrahedron at the kept corner).
from fractions import Fraction as Fr
import itertools
def V(*a): return tuple(Fr(x) for x in a)
def add(a, b): return tuple(x + y for x, y in zip(a, b))
def sub(a, b): return tuple(x - y for x, y in zip(a, b))
def scal(k, a): return tuple(Fr(k) * x for x in a)
def dot(a, b): return sum(x * y for x, y in zip(a, b))
def cross(a, b): return (a[1]*b[2]-a[2]*b[1], a[2]*b[0]-a[0]*b[2], a[0]*b[1]-a[1]*b[0])
I3 = tuple(tuple(Fr(int(i == j)) for j in range(3)) for i in range(3))
def mm(A, B): return tuple(tuple(sum(A[i][k]*B[k][j] for k in range(3)) for j in range(3)) for i in range(3))
def mv(A, x): return tuple(sum(A[i][j]*x[j] for j in range(3)) for i in range(3))
def tr(A): return tuple(tuple(A[j][i] for j in range(3)) for i in range(3))
def det3(A): return dot(A[0], cross(A[1], A[2]))
def app(g, x): return add(mv(g[0], x), g[1])
def comp(g, h): return (mm(g[0], h[0]), add(mv(g[0], h[1]), g[1]))          # g after h
def inv(g): Mt = tr(g[0]); return (Mt, scal(-1, mv(Mt, g[1])))
def trans(t): return (I3, tuple(Fr(x) for x in t))
ID = trans((0, 0, 0))
def is_orth(M): return mm(M, tr(M)) == I3
def minv(A):
    d = det3(A); c = [cross(A[1], A[2]), cross(A[2], A[0]), cross(A[0], A[1])]
    return tuple(tuple(c[j][i] / d for j in range(3)) for i in range(3))
def cols(a, b, c): return tuple((a[i], b[i], c[i]) for i in range(3))
V0 = V(0, 0, 0); A = {1: V(0, 3, 3), 2: V(3, 0, 3), 3: V(3, 3, 0)}
N2 = V(1, -1, -1)                       # normal of the stacking planes s = x - y - z = 4m (#127)
def s(x): return dot(N2, x)
def third(P, Q): return scal(Fr(1, 3), add(scal(2, P), Q))                  # (2P+Q)/3
SUB = {}                                # the 10 sub-faces of H (vertex sets): 4 hexagons, 6 triangles
SUB['X'] = frozenset(third(A[i], A[j]) for i in A for j in A if i != j)
for i in A:
    j, k = [m for m in A if m != i]
    tri = (V0, A[j], A[k])
    SUB[f'hexQ{i}'] = frozenset(third(P, Q) for P in tri for Q in tri if P != Q)
    SUB[f'triQ{i}'] = frozenset((V0, scal(Fr(1, 3), A[j]), scal(Fr(1, 3), A[k])))
    SUB[f'T{i}'] = frozenset((third(A[i], V0), third(A[i], A[j]), third(A[i], A[k])))
HVERT = frozenset().union(*[SUB['X']] + [SUB[f'T{i}'] for i in A] + [frozenset((V0,))])
LB = [V(2, 2, 0), V(2, 0, 2), V(0, 2, 2)]                                   # fcc lattice L of the regular tiling
IOTA_I = (tuple(tuple(-x for x in r) for r in I3), V(4, 4, 4))              # inversion in the hexagon centre (2,2,2): H -> 4 - H
IOTA_C2 = ((V(-1, 0, 0), V(0, 0, -1), V(0, -1, 0)), V(4, 4, 4))             # half-turn about the line (2,2,2) + t(0,1,-1): also H -> 4 - H
PERMS = [tuple(tuple(Fr(int(p[i] == j)) for j in range(3)) for i in range(3)) for p in itertools.permutations(range(3))]
SYMH = [(P, V0) for P in PERMS]                                             # C3v: the 6 coordinate permutations
def img(g, f): return frozenset(app(g, v) for v in f)
def side(a, b, p, n=N2): return dot(cross(sub(b, a), sub(p, a)), n)
def in_poly(p, verts, n):
    """p strictly inside the convex polygon with vertex set verts, lying in a plane with normal n"""
    vs = list(verts)
    if dot(n, sub(p, vs[0])) != 0: return False
    for a in vs:
        for b in vs:
            if a == b: continue
            sd = [side(a, b, c, n) for c in vs if c != a and c != b]
            if all(x >= 0 for x in sd) and any(x > 0 for x in sd):
                if side(a, b, p, n) <= 0: return False
    return True
def normal(f):
    vs = sorted(f); return cross(sub(vs[1], vs[0]), sub(vs[2], vs[0]))
def centroid(f): return scal(Fr(1, len(f)), tuple(sum(v[i] for v in f) for i in range(3)))
OFFS = [(Fr(1, 50), Fr(1, 70)), (Fr(-1, 90), Fr(1, 40)), (Fr(1, 60), Fr(-1, 35))]   # a scalene triple of small offsets
def seed_triple(name):
    """three points inside sub-face name, in general position (off every symmetry line): a mark with its own frame"""
    f = SUB[name]; vs = sorted(f); c = centroid(f); e1 = sub(vs[1], vs[0]); e2 = sub(vs[2], vs[0])
    k = Fr(-3, 5) if name.startswith('triQ') else 1          # triQ seeds must not land on the mates of the T seeds
    pts = tuple(add(c, add(scal(k * a, e1), scal(k * b, e2))) for a, b in OFFS)
    assert all(in_poly(p, f, normal(f)) for p in pts)
    return pts
