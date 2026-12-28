"""Exact arithmetic in a number field Q(g) = Q[x]/(m(x)), m monic and irreducible over Q.

Purpose: every incidence and sign used by the stretch study is decided here, never by floats.
 - zero test: exact (an element is zero iff all its rational coordinates in the basis 1, g, ..., g^(d-1) are zero;
   valid because m is irreducible, checked by sympy when the field is made);
 - sign of a NONZERO element: evaluated at the chosen real root with mpmath at 90 digits, with an explicit error
   bound (sum |c_k| |g|^k * 10^-85); the sign is accepted only if |value| exceeds 10^6 times the bound (certified).
Fields used: Q (degree 1), Q(sqrt2), Q(phi), Q(t) (tribonacci, snub cube), Q(xi) with xi^3 - 2 xi = phi (degree 6,
snub dodecahedron; phi = xi^3 - 2 xi lies in it).
"""
from fractions import Fraction as Fr
import mpmath as mp
import sympy as sp

mp.mp.dps = 90


class Field:
    def __init__(self, name, minpoly, root):
        """minpoly: rational coefficients low -> high, monic (last = 1). root: mpmath real root chosen."""
        self.name = name
        self.m = [Fr(c) for c in minpoly]
        assert self.m[-1] == 1
        self.d = len(self.m) - 1
        x = sp.Symbol('x')
        if self.d > 1:
            P = sum(sp.Rational(c.numerator, c.denominator) * x ** k for k, c in enumerate(self.m))
            fl = sp.factor_list(P)[1]
            assert len(fl) == 1 and fl[0][1] == 1, f'{name}: minimal polynomial not irreducible'
        self.root = mp.mpf(root)
        assert abs(sum(mp.mpf(c.numerator) / c.denominator * self.root ** k for k, c in enumerate(self.m))) < mp.mpf(10) ** -80
        self.pw = [self.root ** k for k in range(self.d)]
        self.zero = El(self, (Fr(0),) * self.d)
        self.one = self.c(1)
        self.g = El(self, tuple(Fr(1 if k == 1 else 0) for k in range(self.d))) if self.d > 1 else None

    def c(self, q):
        q = Fr(q)
        return El(self, (q,) + (Fr(0),) * (self.d - 1))

    def from_poly(self, coeffs):
        """element sum coeffs[k] g^k (any length), reduced."""
        return El(self, self._reduce([Fr(c) for c in coeffs]))

    def _reduce(self, cs):
        cs = list(cs)
        d, m = self.d, self.m
        for k in range(len(cs) - 1, d - 1, -1):
            c = cs[k]
            if c:
                # g^k = g^(k-d) * g^d, g^d = -sum_{j<d} m_j g^j
                for j in range(d):
                    if m[j]:
                        cs[k - d + j] -= c * m[j]
            cs[k] = Fr(0)
        cs = cs[:d] + [Fr(0)] * (d - len(cs))
        return tuple(cs[:d])


class El:
    __slots__ = ('F', 'c')

    def __init__(self, F, c):
        self.F, self.c = F, c

    def _co(self, o):
        if isinstance(o, El):
            return o
        return self.F.c(o)

    def __add__(self, o):
        o = self._co(o)
        return El(self.F, tuple(a + b for a, b in zip(self.c, o.c)))

    __radd__ = __add__

    def __sub__(self, o):
        o = self._co(o)
        return El(self.F, tuple(a - b for a, b in zip(self.c, o.c)))

    def __rsub__(self, o):
        return self._co(o) - self

    def __neg__(self):
        return El(self.F, tuple(-a for a in self.c))

    def __mul__(self, o):
        if not isinstance(o, El):
            q = Fr(o)
            return El(self.F, tuple(a * q for a in self.c))
        d = self.F.d
        if d == 1:
            return El(self.F, (self.c[0] * o.c[0],))
        prod = [Fr(0)] * (2 * d - 1)
        for i, a in enumerate(self.c):
            if a:
                for j, b in enumerate(o.c):
                    if b:
                        prod[i + j] += a * b
        return El(self.F, self.F._reduce(prod))

    __rmul__ = __mul__

    def __truediv__(self, o):
        if not isinstance(o, El):
            q = Fr(o)
            return El(self.F, tuple(a / q for a in self.c))
        return self * o.inv()

    def inv(self):
        """inverse by solving (multiplication matrix) y = 1 exactly."""
        d = self.F.d
        cols = []
        e = self.F.one
        basis = [El(self.F, tuple(Fr(1 if k == j else 0) for k in range(d))) for j in range(d)]
        M = [[(self * b).c[i] for b in basis] for i in range(d)]
        rhs = [Fr(1 if i == 0 else 0) for i in range(d)]
        A = [row[:] + [r] for row, r in zip(M, rhs)]
        for col in range(d):
            piv = next(r for r in range(col, d) if A[r][col] != 0)
            A[col], A[piv] = A[piv], A[col]
            pv = A[col][col]
            A[col] = [x / pv for x in A[col]]
            for r in range(d):
                if r != col and A[r][col] != 0:
                    f = A[r][col]
                    A[r] = [x - f * y for x, y in zip(A[r], A[col])]
        return El(self.F, tuple(A[i][d] for i in range(d)))

    def is_zero(self):
        return not any(self.c)

    def __eq__(self, o):
        return (self - self._co(o)).is_zero()

    def __hash__(self):
        return hash(self.c)

    def val(self):
        return sum((mp.mpf(a.numerator) / a.denominator) * p for a, p in zip(self.c, self.F.pw))

    def sign(self):
        """exact 0, else the certified sign of a nonzero element."""
        if self.is_zero():
            return 0
        v = self.val()
        bound = sum(abs(mp.mpf(a.numerator) / a.denominator) * abs(p) for a, p in zip(self.c, self.F.pw)) * mp.mpf(10) ** -85
        assert abs(v) > bound * 10 ** 6, ('sign not certified', self.c)
        return 1 if v > 0 else -1

    def __float__(self):
        return float(self.val())

    def __repr__(self):
        if self.F.d == 1:
            return str(self.c[0])
        g = {'Q(sqrt2)': 's', 'Q(phi)': 'p', 'Q(t)': 't', 'Q(xi)': 'x'}.get(self.F.name, 'g')
        parts = []
        for k, a in enumerate(self.c):
            if a:
                parts.append(f'{a}' if k == 0 else (f'{a}*{g}' if k == 1 else f'{a}*{g}^{k}'))
        return ' + '.join(parts) if parts else '0'

    def key(self):
        return self.c


def make_fields():
    s2 = mp.sqrt(2)
    phi = (1 + mp.sqrt(5)) / 2
    trib = mp.findroot(lambda x: x ** 3 - x ** 2 - x - 1, 1.839)
    xi = mp.findroot(lambda x: x ** 3 - 2 * x - phi, 1.7155)
    F = {
        'Q': Field('Q', [0, 1], 0),
        'Q(sqrt2)': Field('Q(sqrt2)', [-2, 0, 1], s2),
        'Q(phi)': Field('Q(phi)', [-1, -1, 1], phi),
        'Q(t)': Field('Q(t)', [-1, -1, -1, 1], trib),
        # (x^3 - 2x)^2 - (x^3 - 2x) - 1 = x^6 - 4x^4 - x^3 + 4x^2 + 2x - 1
        'Q(xi)': Field('Q(xi)', [-1, 2, 4, -1, -4, 0, 1], xi),
    }
    return F


# ---- vectors ---------------------------------------------------------------------------------------------------
def vadd(a, b):
    return tuple(x + y for x, y in zip(a, b))


def vsub(a, b):
    return tuple(x - y for x, y in zip(a, b))


def vneg(a):
    return tuple(-x for x in a)


def dot(a, b):
    return a[0] * b[0] + a[1] * b[1] + a[2] * b[2]


def cross(a, b):
    return (a[1] * b[2] - a[2] * b[1], a[2] * b[0] - a[0] * b[2], a[0] * b[1] - a[1] * b[0])


def vzero(a):
    return all(x.is_zero() for x in a)


def vkey(a):
    return tuple(x.key() for x in a)


def vfloat(a):
    return [float(x) for x in a]


def matvec(M, v):
    return tuple(M[i][0] * v[0] + M[i][1] * v[1] + M[i][2] * v[2] for i in range(3))


def matmul(A, B):
    return tuple(tuple(A[i][0] * B[0][j] + A[i][1] * B[1][j] + A[i][2] * B[2][j] for j in range(3)) for i in range(3))


def mkey(M):
    return tuple(tuple(x.key() for x in row) for row in M)


def det3(M):
    return dot(M[0], cross(M[1], M[2]))
