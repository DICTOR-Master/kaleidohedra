# Exact tools for the quarterings of the regular hexagonal prism (29 Dec 2026).
# Numbers: Q(sqrt3) as Ext over Fraction; Q(sqrt2, sqrt3) as Ext over Q(sqrt3). No floats anywhere.
# Prism: hexagon side 1, corners (+-1, 0), (+-1/2, +-sqrt3/2); the x axis runs through corners, the y axis through
# edge midpoints; the prism axis is z, -H <= z <= H (height h = 2H).
from fractions import Fraction as Fr
from functools import cmp_to_key
from itertools import combinations


def sgn_base(x):
    if isinstance(x, Ext):
        return x.sign()
    return (x > 0) - (x < 0)


class Ext:
    """a + b*sqrt(r), a, b, r in the base field (Fraction or Ext); r > 0 and not a square in the base."""
    __slots__ = ('a', 'b', 'r')

    def __init__(self, a, b, r):
        self.a = a; self.b = b; self.r = r

    def _c(self, o):
        if isinstance(o, Ext) and o.r == self.r and type(o.a) is type(self.a):
            return o
        return Ext(self.a * 0 + o, self.a * 0, self.r)

    def __add__(self, o):
        o = self._c(o); return Ext(self.a + o.a, self.b + o.b, self.r)
    __radd__ = __add__

    def __neg__(self):
        return Ext(-self.a, -self.b, self.r)

    def __sub__(self, o):
        o = self._c(o); return Ext(self.a - o.a, self.b - o.b, self.r)

    def __rsub__(self, o):
        return (-self) + o

    def __mul__(self, o):
        o = self._c(o)
        return Ext(self.a * o.a + self.b * o.b * self.r, self.a * o.b + self.b * o.a, self.r)
    __rmul__ = __mul__

    def inv(self):
        n = self.a * self.a - self.b * self.b * self.r
        if isinstance(n, Ext):
            ni = n.inv()
        else:
            ni = 1 / n
        return Ext(self.a * ni, -self.b * ni, self.r)

    def __truediv__(self, o):
        o = self._c(o); return self * o.inv()

    def __rtruediv__(self, o):
        return self._c(o) * self.inv()

    def sign(self):
        sa = sgn_base(self.a); sb = sgn_base(self.b)
        if sb == 0: return sa
        if sa == 0: return sb
        if sa == sb: return sa
        return sa * sgn_base(self.a * self.a - self.b * self.b * self.r)

    def key(self):
        ka = self.a.key() if isinstance(self.a, Ext) else (self.a,)
        kb = self.b.key() if isinstance(self.b, Ext) else (self.b,)
        return ka + kb

    def __eq__(self, o):
        o = self._c(o); return self.a == o.a and self.b == o.b

    def __hash__(self):
        return hash(self.key())

    def __lt__(self, o): return (self - o).sign() < 0
    def __le__(self, o): return (self - o).sign() <= 0
    def __gt__(self, o): return (self - o).sign() > 0
    def __ge__(self, o): return (self - o).sign() >= 0

    def __repr__(self):
        return '(%s + %s*sqrt(%s))' % (self.a, self.b, self.r)

    def __float__(self):   # printing only
        return float(self.a) + float(self.b) * float(self.r) ** 0.5


def q3(a, b=0):
    return Ext(Fr(a), Fr(b), Fr(3))


ZERO = q3(0); ONE = q3(1); S = q3(0, Fr(1, 2)); R3 = q3(0, 1)     # S = sqrt3/2


def sgn(x):
    return x.sign() if isinstance(x, Ext) else ((x > 0) - (x < 0))


def dot(u, v): return u[0] * v[0] + u[1] * v[1] + u[2] * v[2]
def sub(u, v): return (u[0] - v[0], u[1] - v[1], u[2] - v[2])
def cross(u, v): return (u[1] * v[2] - u[2] * v[1], u[2] * v[0] - u[0] * v[2], u[0] * v[1] - u[1] * v[0])
def det3(a, b, c): return dot(a, cross(b, c))


def prism_hs(H, one=ONE, s=S):
    """Half-spaces n.x <= d of the prism of half-height H."""
    z = one * 0; half = one / 2
    lat = [(s, half), (z, one), (-s, half), (-s, -half), (z, -one), (s, -half)]
    hs = [((a, b, z), s) for a, b in lat]
    hs += [((z, z, one), H), ((z, z, -one), H)]
    return hs


def cut(n):
    """Half-space n.x >= 0 as (-n).x <= 0."""
    return ((-n[0], -n[1], -n[2]), n[0] * 0)


class Poly:
    def __init__(self, hs):
        self.hs = hs
        V = {}
        for i, j, k in combinations(range(len(hs)), 3):
            n1, d1 = hs[i]; n2, d2 = hs[j]; n3, d3 = hs[k]
            D = det3(n1, n2, n3)
            if sgn(D) == 0: continue
            c23 = cross(n2, n3); c31 = cross(n3, n1); c12 = cross(n1, n2)
            p = tuple((d1 * c23[t] + d2 * c31[t] + d3 * c12[t]) / D for t in range(3))
            if all(sgn(dot(n, p) - d) <= 0 for n, d in hs):
                V[tuple(c.key() for c in p)] = p
        self.V = list(V.values())
        faces = {}
        for n, d in hs:
            on = frozenset(i for i, p in enumerate(self.V) if sgn(dot(n, p) - d) == 0)
            if len(on) >= 3: faces[on] = n
        self.F = list(faces.items())
        self.ok = len(self.V) >= 4 and len(self.F) >= 4
        if self.ok:
            sides = sum(len(f) for f, _ in self.F)
            assert sides % 2 == 0
            self.E = sides // 2
            assert len(self.V) - self.E + len(self.F) == 2, 'Euler fails'
            self.deg = [sum(1 for f, _ in self.F if i in f) for i in range(len(self.V))]
            assert sum(self.deg) == 2 * self.E

    def code(self):
        """Goldberg's formula: face counts from the largest polygon down to triangles, then corner counts from the
        highest degree down to degree 3 (two-digit counts in brackets)."""
        def fmt(cnt, top):
            out = ''
            for k in range(top, 2, -1):
                c = cnt.get(k, 0)
                out += ('(%d)' % c) if c > 9 else str(c)
            return out
        fc = {}; vc = {}
        for f, _ in self.F: fc[len(f)] = fc.get(len(f), 0) + 1
        for d in self.deg: vc[d] = vc.get(d, 0) + 1
        return '%s-%s' % (fmt(fc, max(fc)), fmt(vc, max(vc)))

    def summary(self):
        return 'F%d E%d V%d %s' % (len(self.F), self.E, len(self.V), self.code())

    def volume(self):
        n = len(self.V)
        c = tuple(sum((p[t] for p in self.V[1:]), self.V[0][t]) / n for t in range(3))
        tot = None
        for f, nrm in self.F:
            idx = sorted(f); m = len(idx)
            g = tuple(sum((self.V[i][t] for i in idx[1:]), self.V[idx[0]][t]) / m for t in range(3))
            w = {i: sub(self.V[i], g) for i in idx}
            w0 = w[idx[0]]

            def half(a):
                s1 = sgn(dot(nrm, cross(w0, a)))
                if s1 > 0: return 0
                if s1 == 0 and sgn(dot(w0, a)) > 0: return 0
                return 1

            def cmp(i, j):
                hi, hj = half(w[i]), half(w[j])
                if hi != hj: return hi - hj
                return -sgn(dot(nrm, cross(w[i], w[j])))
            order = sorted(idx, key=cmp_to_key(cmp))
            a0 = sub(self.V[order[0]], c)
            for t in range(1, m - 1):
                d = det3(a0, sub(self.V[order[t]], c), sub(self.V[order[t + 1]], c))
                if sgn(d) < 0: d = -d
                tot = d if tot is None else tot + d
        return tot / 6

    def d2(self):
        n = len(self.V)
        return [[dot(sub(self.V[i], self.V[j]), sub(self.V[i], self.V[j])) for j in range(n)] for i in range(n)]


def congruent(P, Q):
    """True iff a bijection of the corners keeps every squared distance (so P, Q are congruent, mirror image allowed)."""
    if len(P.V) != len(Q.V) or len(P.F) != len(Q.F) or P.code() != Q.code(): return False
    A = P.d2(); B = Q.d2(); n = len(P.V)
    ka = [tuple(sorted(x.key() for x in row)) for row in A]
    kb = [tuple(sorted(x.key() for x in row)) for row in B]
    if sorted(ka) != sorted(kb): return False
    m = [None] * n; used = [False] * n

    def rec(i):
        if i == n: return True
        for j in range(n):
            if used[j] or ka[i] != kb[j]: continue
            if all(A[i][t] == B[j][m[t]] for t in range(i)):
                used[j] = True; m[i] = j
                if rec(i + 1): return True
                used[j] = False
        return False
    return rec(0)


def d6h(one=ONE, s=S):
    """The 24 symmetries of the prism as 3x3 matrices."""
    z = one * 0; half = one / 2
    cs = [(one, z), (half, s), (-half, s), (-one, z), (-half, -s), (half, -s)]
    G = []
    for c, sn in cs:
        for my in (1, -1):
            for mz in (1, -1):
                G.append(((c, -sn * my, z), (sn, c * my, z), (z, z, one * mz)))
    return G


def apply(M, p):
    return tuple(M[i][0] * p[0] + M[i][1] * p[1] + M[i][2] * p[2] for i in range(3))


def vkeyset(points):
    return frozenset(tuple(c.key() for c in p) for p in points)
