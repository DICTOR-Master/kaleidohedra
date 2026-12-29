"""Exact arithmetic in a real number field given as a tower Q(g1)(g2)...; each generator g_i satisfies
g_i^deg_i = (polynomial in earlier generators).  Elements are dicts {exponent tuple: Fraction} in the monomial basis, so
equality is exact; signs of non-zero elements come from a 60-digit evaluation in the chosen real embedding (asserted far from 0).
Study 2026-12-29-deltahedra-heptahedra (DICTO; with Claude, Anthropic)."""
from fractions import Fraction as Fr
import itertools
import mpmath as mp
mp.mp.dps = 60


class Field:
    def __init__(self, gens):
        # gens: list of (name, degree, relation {exps: coeff} for g^degree, numeric value)
        self.names = [g[0] for g in gens]
        self.degs = [g[1] for g in gens]
        self.k = len(gens)
        self.vals = [mp.mpf(g[3]) for g in gens]
        self.basis = list(itertools.product(*[range(d) for d in self.degs])) if self.k else [()]
        self.dim = len(self.basis)
        self.rels = []
        for g in gens:
            self.rels.append({tuple(e): Fr(c) for e, c in g[2].items()})
        # numeric sanity of the relations
        for i in range(self.k):
            lhs = self.vals[i] ** self.degs[i]
            rhs = sum(mp.mpf(c.numerator) / c.denominator * self._mono(e) for e, c in self.rels[i].items())
            assert abs(lhs - rhs) < mp.mpf(10) ** -45, (self.names[i], lhs, rhs)

    def _mono(self, e):
        r = mp.mpf(1)
        for v, x in zip(self.vals, e):
            r *= v ** x
        return r

    def reduce(self, d):
        for i in reversed(range(self.k)):
            deg = self.degs[i]
            while True:
                high = [e for e in d if e[i] >= deg]
                if not high:
                    break
                for e in high:
                    c = d.pop(e)
                    if c == 0:
                        continue
                    base = list(e)
                    base[i] -= deg
                    for e2, c2 in self.rels[i].items():
                        t = tuple(a + b for a, b in zip(base, e2))
                        d[t] = d.get(t, 0) + c * c2
        return {e: c for e, c in d.items() if c != 0}

    def const(self, c):
        c = Fr(c)
        return El(self, {(0,) * self.k: c} if c != 0 else {})

    def gen(self, i):
        e = [0] * self.k
        e[i] = 1
        return El(self, self.reduce({tuple(e): Fr(1)}))

    def is_field(self):
        """True if the algebra is a field: some element has an irreducible characteristic polynomial of full degree."""
        import sympy as sp
        if self.dim == 1:
            return True
        th = self.const(0)
        for i in range(self.k):
            th = th + self.gen(i) * (i + 1)
        M = sp.Matrix(th.matrix())
        x = sp.Symbol('x')
        cp = sp.Poly(M.charpoly(x).as_expr(), x, domain='QQ')
        fl = cp.factor_list()[1]
        return len(fl) == 1 and fl[0][1] == 1 and fl[0][0].degree() == self.dim


class El:
    __slots__ = ('F', 'd', '_h')

    def __init__(self, F, d):
        self.F = F
        self.d = d
        self._h = None

    def _co(self, o):
        if isinstance(o, El):
            return o
        return self.F.const(o)

    def __add__(self, o):
        o = self._co(o)
        d = dict(self.d)
        for e, c in o.d.items():
            v = d.get(e, 0) + c
            if v == 0:
                d.pop(e, None)
            else:
                d[e] = v
        return El(self.F, d)
    __radd__ = __add__

    def __neg__(self):
        return El(self.F, {e: -c for e, c in self.d.items()})

    def __sub__(self, o):
        return self + (-self._co(o))

    def __rsub__(self, o):
        return self._co(o) - self

    def __mul__(self, o):
        if not isinstance(o, El):
            o = Fr(o)
            if o == 0:
                return El(self.F, {})
            return El(self.F, {e: c * o for e, c in self.d.items()})
        d = {}
        for e1, c1 in self.d.items():
            for e2, c2 in o.d.items():
                t = tuple(a + b for a, b in zip(e1, e2))
                d[t] = d.get(t, 0) + c1 * c2
        return El(self.F, self.F.reduce(d))
    __rmul__ = __mul__

    def __eq__(self, o):
        o = self._co(o)
        return self.d == o.d

    def __hash__(self):
        if self._h is None:
            self._h = hash(frozenset(self.d.items()))
        return self._h

    def is_zero(self):
        return not self.d

    def is_rational(self):
        return all(not any(e) for e in self.d)

    def rational(self):
        assert self.is_rational()
        return self.d.get((0,) * self.F.k, Fr(0))

    def num(self):
        return sum((mp.mpf(c.numerator) / c.denominator * self.F._mono(e) for e, c in self.d.items()), mp.mpf(0))

    def sign(self):
        if not self.d:
            return 0
        v = self.num()
        assert abs(v) > mp.mpf(10) ** -30, 'sign too close to zero for a non-zero element'
        return 1 if v > 0 else -1

    def vec(self):
        return [self.d.get(b, Fr(0)) for b in self.F.basis]

    def matrix(self):
        """Matrix of multiplication by self in the monomial basis (columns = images of basis elements)."""
        cols = []
        for b in self.F.basis:
            cols.append((self * El(self.F, {b: Fr(1)})).vec())
        n = self.F.dim
        return [[cols[j][i] for j in range(n)] for i in range(n)]

    def inv(self):
        assert self.d, 'division by zero'
        n = self.F.dim
        M = self.matrix()
        A = [row[:] + [Fr(1) if i == 0 else Fr(0)] for i, row in enumerate(M)]
        for c in range(n):
            p = next(r for r in range(c, n) if A[r][c] != 0)
            A[c], A[p] = A[p], A[c]
            pv = A[c][c]
            A[c] = [x / pv for x in A[c]]
            for r in range(n):
                if r != c and A[r][c] != 0:
                    f = A[r][c]
                    A[r] = [x - f * y for x, y in zip(A[r], A[c])]
        return El(self.F, {b: A[i][n] for i, b in enumerate(self.F.basis) if A[i][n] != 0})

    def __truediv__(self, o):
        if not isinstance(o, El):
            return self * (Fr(1) / Fr(o))
        return self * o.inv()

    def minpoly(self):
        """Primitive integer minimal polynomial (sympy Poly in x)."""
        import sympy as sp
        x = sp.Symbol('x')
        M = sp.Matrix(self.matrix())
        cp = sp.Poly(M.charpoly(x).as_expr(), x, domain='QQ')
        for f, _ in cp.factor_list()[1]:
            acc = self.F.const(0)
            for c in f.all_coeffs():
                c = sp.Rational(c)
                acc = acc * self + Fr(int(c.p), int(c.q))
            if acc.is_zero():
                return sp.Poly(sp.primitive(f.as_expr())[1], x, domain='ZZ')
        raise AssertionError('no factor vanishes')

    def __repr__(self):
        if not self.d:
            return '0'
        out = []
        for e in sorted(self.d):
            c = self.d[e]
            mono = '*'.join(n if x == 1 else '%s^%d' % (n, x) for n, x in zip(self.F.names, e) if x)
            out.append(('%s' % c) if not mono else ('%s*%s' % (c, mono) if c != 1 else mono))
        return ' + '.join(out).replace('+ -', '- ')


class Cx:
    """a + b i over a real field."""
    __slots__ = ('re', 'im')

    def __init__(self, re, im):
        self.re = re
        self.im = im

    def __mul__(self, o):
        return Cx(self.re * o.re - self.im * o.im, self.re * o.im + self.im * o.re)

    def conj(self):
        return Cx(self.re, -self.im)

    def scale(self, s):
        return Cx(self.re * s, self.im * s)

    def is_one(self):
        return self.im.is_zero() and (self.re - 1).is_zero()


def sub(a, b):
    return tuple(x - y for x, y in zip(a, b))


def add(a, b):
    return tuple(x + y for x, y in zip(a, b))


def dot(a, b):
    return a[0] * b[0] + a[1] * b[1] + a[2] * b[2]


def cross(a, b):
    return (a[1] * b[2] - a[2] * b[1], a[2] * b[0] - a[0] * b[2], a[0] * b[1] - a[1] * b[0])


def smul(s, a):
    return tuple(x * s for x in a)


def phi(n):
    r, m, p = n, n, 2
    while p * p <= m:
        if m % p == 0:
            while m % p == 0:
                m //= p
            r -= r // p
        p += 1
    if m > 1:
        r -= r // m
    return r


def unity_bound(deg):
    """Largest k with phi(k) <= deg (k <= 2 deg^2 is enough since phi(k) >= sqrt(k/2))."""
    return max(k for k in range(1, 2 * deg * deg + 8) if phi(k) <= deg)


def is_root_of_unity(z, F):
    """z = Cx over F with |z| = 1.  Exact: z is a root of unity iff z^k = 1 for some k with phi(k) <= 2 dim F."""
    B = unity_bound(2 * F.dim)
    p = z
    for k in range(1, B + 1):
        if p.is_one():
            return k
        p = p * z
    return 0
