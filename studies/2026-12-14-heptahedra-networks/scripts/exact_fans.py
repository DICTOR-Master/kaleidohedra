"""Exact arithmetic for the DICTO-Heptahedra network checks (14 Dec 2026; with Claude (Anthropic)). Numbers a + b*sqrt5 with
rational a, b (class Q5, exact sign); the five Platonic parents with exact corners (scale is irrelevant: every check is linear
in the frame); their faces found exactly (a plane through three corners with every corner on one side, exact sign); the fan of
cones: triangles as they are, squares and pentagons split from the face centre into one triangle per edge (as in #126 and
layer2.py). Corners of the fan get global indices; the cone frame a_k = (2/3)(X_k - O) gives every point of a cone exact frame
coordinates (u, v, w), and the point's KEY is the set of (corner index, coefficient) with nonzero coefficient. Two cone points
are the same point of space iff their keys agree: the cones over the triangles of a convex parent meet only in common faces,
and each cone's three corners are independent (checked exactly, det != 0)."""
from fractions import Fraction as Fr
import itertools
class Q5:
    __slots__ = ('a', 'b')
    def __init__(s, a, b=0): s.a, s.b = Fr(a), Fr(b)
    def __add__(s, o): o = q(o); return Q5(s.a + o.a, s.b + o.b)
    __radd__ = __add__
    def __neg__(s): return Q5(-s.a, -s.b)
    def __sub__(s, o): return s + (-q(o))
    def __rsub__(s, o): return q(o) - s
    def __mul__(s, o): o = q(o); return Q5(s.a * o.a + 5 * s.b * o.b, s.a * o.b + s.b * o.a)
    __rmul__ = __mul__
    def __truediv__(s, o):
        o = q(o); n = o.a * o.a - 5 * o.b * o.b
        if n == 0: raise ZeroDivisionError
        return s * Q5(o.a / n, -o.b / n)
    def sign(s):
        a, b = s.a, s.b
        if a >= 0 and b >= 0: return 0 if a == 0 and b == 0 else 1
        if a <= 0 and b <= 0: return -1
        d = a * a - 5 * b * b
        return (1 if d > 0 else -1) if a > 0 else (1 if d < 0 else -1)
    def __eq__(s, o): o = q(o); return s.a == o.a and s.b == o.b
    def __hash__(s): return hash((s.a, s.b))
    def __repr__(s): return f'{s.a}+{s.b}r5'
def q(x): return x if isinstance(x, Q5) else Q5(x)
PHI = Q5(Fr(1, 2), Fr(1, 2)); IPHI = PHI - 1
def V(*c): return tuple(q(x) for x in c)
def sub(x, y): return tuple(a - b for a, b in zip(x, y))
def dot(x, y): return sum((a * b for a, b in zip(x, y)), Q5(0))
def cross(x, y): return (x[1] * y[2] - x[2] * y[1], x[2] * y[0] - x[0] * y[2], x[0] * y[1] - x[1] * y[0])
def det(x, y, z): return dot(x, cross(y, z))
def parents():
    P = {}
    P['tetrahedron'] = [V(1, 1, 1), V(1, -1, -1), V(-1, 1, -1), V(-1, -1, 1)]
    P['octahedron'] = [V(*[s if k == i else 0 for k in range(3)]) for i in range(3) for s in (1, -1)]
    P['cube'] = [V(*c) for c in itertools.product((1, -1), repeat=3)]
    I = []
    for s1, s2 in itertools.product((1, -1), repeat=2): I += [V(0, s1, s2 * PHI), V(s1, s2 * PHI, 0), V(s2 * PHI, 0, s1)]
    P['icosahedron'] = I
    D = [V(*c) for c in itertools.product((1, -1), repeat=3)]
    for x, y in itertools.product((1, -1), repeat=2): D += [V(0, x * IPHI, y * PHI), V(x * IPHI, y * PHI, 0), V(y * PHI, 0, x * IPHI)]
    P['dodecahedron'] = D
    return P
def faces(C):
    """faces of the convex hull of C (origin inside): (corner index set, normal n, h) with n.x = h > 0 on the face, n.x < h else"""
    F = {}
    for i, j, k in itertools.combinations(range(len(C)), 3):
        n = cross(sub(C[j], C[i]), sub(C[k], C[i]))
        if all(x == 0 for x in n): continue
        h = dot(n, C[i])
        if h.sign() < 0: n, h = tuple(-x for x in n), -h
        sg = [(dot(n, c) - h).sign() for c in C]
        if all(g <= 0 for g in sg):
            F[frozenset(m for m, g in enumerate(sg) if g == 0)] = (n, h)
    return F
def fan(name):
    """global corner list G and the cones as triples of indices into G; also the parent's face functionals"""
    C = parents()[name]; F = faces(C); G = list(C); cones = []
    edges = {e for f in F for e in itertools.combinations(sorted(f), 2) if sum(1 for g in F if set(e) <= g) == 2}
    for f in F:
        if len(f) == 3: cones.append(tuple(sorted(f)))
        else:
            ctr = tuple(sum((C[m][k] for m in f), Q5(0)) / len(f) for k in range(3)); G.append(ctr); c = len(G) - 1
            cones += [(c, a, b) for a, b in edges if a in f and b in f]
    for t in cones: assert det(*(G[m] for m in t)).sign() != 0
    return G, cones, list(F.values()), C
def key(cone, uvw):
    return frozenset((g, Fr(c)) for g, c in zip(cone, uvw) if c != 0)
def point(G, cone, uvw):
    return tuple(sum((Fr(2, 3) * Fr(c) * G[g][k] for g, c in zip(cone, uvw)), Q5(0)) for k in range(3))
def gauge(F, x):
    """the parent's gauge at x, exactly: max over faces of n.x / h"""
    vals = [dot(n, x) / h for n, h in F]; best = vals[0]
    for v in vals[1:]:
        if (v - best).sign() > 0: best = v
    return best
