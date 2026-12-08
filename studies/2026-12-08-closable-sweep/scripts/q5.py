"""Exact arithmetic in Q(sqrt5): a + b*sqrt5 with a, b Fractions. Small, fast, no floats in any decision."""
from fractions import Fraction as Fr


class Q5:
    __slots__ = ('a', 'b')

    def __init__(self, a=0, b=0):
        self.a = a if isinstance(a, Fr) else Fr(a)
        self.b = b if isinstance(b, Fr) else Fr(b)

    @staticmethod
    def c(x):
        return x if isinstance(x, Q5) else Q5(x)

    def __add__(s, o): o = Q5.c(o); return Q5(s.a + o.a, s.b + o.b)
    __radd__ = __add__
    def __sub__(s, o): o = Q5.c(o); return Q5(s.a - o.a, s.b - o.b)
    def __rsub__(s, o): return Q5.c(o) - s
    def __neg__(s): return Q5(-s.a, -s.b)
    def __mul__(s, o): o = Q5.c(o); return Q5(s.a * o.a + 5 * s.b * o.b, s.a * o.b + s.b * o.a)
    __rmul__ = __mul__
    def conj(s): return Q5(s.a, -s.b)
    def norm(s): return s.a * s.a - 5 * s.b * s.b
    def inv(s):
        n = s.norm()
        if n == 0: raise ZeroDivisionError('Q5 zero')
        return Q5(s.a / n, -s.b / n)
    def __truediv__(s, o): return s * Q5.c(o).inv()
    def __rtruediv__(s, o): return Q5.c(o) * s.inv()
    def __eq__(s, o): o = Q5.c(o); return s.a == o.a and s.b == o.b
    def __hash__(s): return hash((s.a, s.b))
    def iszero(s): return s.a == 0 and s.b == 0
    def sign(s):
        """exact sign of a + b sqrt5"""
        a, b = s.a, s.b
        if b == 0: return (a > 0) - (a < 0)
        if a == 0: return (b > 0) - (b < 0)
        if a > 0 and b > 0: return 1
        if a < 0 and b < 0: return -1
        # opposite signs: compare a^2 with 5 b^2
        d = a * a - 5 * b * b
        if a > 0: return 1 if d > 0 else -1
        return -1 if d > 0 else 1
    def __lt__(s, o): return (s - o).sign() < 0
    def __le__(s, o): return (s - o).sign() <= 0
    def __gt__(s, o): return (s - o).sign() > 0
    def __ge__(s, o): return (s - o).sign() >= 0
    def __float__(s): return float(s.a) + float(s.b) * 5 ** .5
    def __repr__(s):
        if s.b == 0: return str(s.a)
        return f'({s.a} + {s.b}*sqrt5)'


PHI = Q5(Fr(1, 2), Fr(1, 2))
S5 = Q5(0, 1)
ZERO, ONE = Q5(0), Q5(1)


def vec(*xs): return tuple(Q5.c(x) for x in xs)
def add(u, v): return tuple(a + b for a, b in zip(u, v))
def sub(u, v): return tuple(a - b for a, b in zip(u, v))
def scl(k, u): k = Q5.c(k); return tuple(k * a for a in u)
def dot(u, v):
    s = ZERO
    for a, b in zip(u, v): s = s + a * b
    return s
def cross(u, v):
    return (u[1] * v[2] - u[2] * v[1], u[2] * v[0] - u[0] * v[2], u[0] * v[1] - u[1] * v[0])
def iszero(u): return all(x.iszero() for x in u)
def det3(a, b, c): return dot(a, cross(b, c))


def hull3(P):
    """exact 3D convex hull facets of point list P (Q5 3-vectors), brute force: returns list of (normal, offset, idx-set)
    with normal.x <= offset for all points and >= 3 points on the plane."""
    n = len(P); facets = {}
    for i in range(n):
        for j in range(i + 1, n):
            for k in range(j + 1, n):
                nm = cross(sub(P[j], P[i]), sub(P[k], P[i]))
                if iszero(nm): continue
                d = dot(nm, P[i]); sg = set()
                on = []
                for m in range(n):
                    s = (dot(nm, P[m]) - d).sign()
                    if s == 0: on.append(m)
                    else: sg.add(s)
                    if len(sg) > 1: break
                if len(sg) > 1: continue
                if sg == {1}: nm = scl(-1, nm); d = -d
                key = frozenset(on)
                if key not in facets: facets[key] = (nm, d)
    return [(nm, d, set(k)) for k, (nm, d) in facets.items()]


def tet_vol6(a, b, c, d): return det3(sub(b, a), sub(c, a), sub(d, a))


def hull_volume(P):
    """6 x volume of the convex hull (exact), by coning facets (polygon fans) from the centroid of P"""
    F = hull3(P); n = len(P)
    cx = tuple(sum((p[i] for p in P), ZERO) / n for i in range(3))
    tot = ZERO
    for nm, d, idx in F:
        pts = [P[i] for i in idx]
        # order the facet polygon around its centroid
        fc = tuple(sum((p[i] for p in pts), ZERO) / len(pts) for i in range(3))
        u = sub(pts[0], fc); w = cross(nm, u)
        def key(p):
            v = sub(p, fc); x, y = float(dot(v, u)), float(dot(v, w))
            import math
            return math.atan2(y, x)
        pts.sort(key=key)   # ordering only (no decision depends on it beyond fan validity of a convex polygon)
        for t in range(1, len(pts) - 1):
            tot = tot + abs_q(tet_vol6(cx, pts[0], pts[t], pts[t + 1]))
    return tot, F


def abs_q(x): return x if x.sign() >= 0 else -x
