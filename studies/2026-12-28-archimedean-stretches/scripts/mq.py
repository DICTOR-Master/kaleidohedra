"""Exact multi-quadratic numbers (30 Dec 2026; with Claude (Anthropic)): elements of Q(sqrt a, sqrt b, ...) as
{squarefree k: Fraction}, meaning sum c_k sqrt(k). Exact sign by splitting off the largest prime p: z = X + sqrt(p) Y, then
sign(z) from sign(X), sign(Y) and sign(X^2 - p Y^2) (recursion on fewer primes). Floats are never used to decide.
"""
from fractions import Fraction as Fr
import math


def _factor(n):
    f, p = {}, 2
    while p * p <= n:
        while n % p == 0:
            f[p] = f.get(p, 0) + 1
            n //= p
        p += 1
    if n > 1:
        f[n] = f.get(n, 0) + 1
    return f


def sqfree(n):
    """n = s^2 r with r squarefree; returns (s, r)"""
    s = r = 1
    for p, e in _factor(n).items():
        s *= p ** (e // 2)
        r *= p ** (e % 2)
    return s, r


def _primes(k):
    return list(_factor(k)) if k > 1 else []


class N:
    __slots__ = ('c',)

    def __init__(self, c=None):
        if c is None:
            c = {}
        elif not isinstance(c, dict):
            c = {1: Fr(c)}
        self.c = {k: Fr(v) for k, v in c.items() if v != 0}

    @staticmethod
    def sqrt_rational(q):
        q = Fr(q)
        assert q >= 0
        if q == 0:
            return N(0)
        s, r = sqfree(q.numerator * q.denominator)
        return N({r: Fr(s, q.denominator)})

    def _co(self, o):
        return o if isinstance(o, N) else N(o)

    def __add__(self, o):
        o = self._co(o)
        c = dict(self.c)
        for k, v in o.c.items():
            c[k] = c.get(k, 0) + v
        return N(c)
    __radd__ = __add__

    def __neg__(self):
        return N({k: -v for k, v in self.c.items()})

    def __sub__(self, o):
        return self + (-self._co(o))

    def __rsub__(self, o):
        return self._co(o) - self

    def __mul__(self, o):
        o = self._co(o)
        c = {}
        for k1, v1 in self.c.items():
            for k2, v2 in o.c.items():
                s, r = sqfree(k1 * k2)
                c[r] = c.get(r, 0) + v1 * v2 * s
        return N(c)
    __rmul__ = __mul__

    def rational(self):
        return set(self.c) <= {1}

    def q(self):
        assert self.rational()
        return self.c.get(1, Fr(0))

    def _split(self):
        p = max(pr for k in self.c for pr in _primes(k))
        X = N({k: v for k, v in self.c.items() if k % p})
        Y = N({k // p: v for k, v in self.c.items() if k % p == 0})
        return p, X, Y

    def sign(self):
        if not self.c:
            return 0
        if self.rational():
            v = self.q()
            return (v > 0) - (v < 0)
        p, X, Y = self._split()
        sx, sy = X.sign(), Y.sign()
        if sy == 0:
            return sx
        if sx == 0 or sx == sy:
            return sy if sx == 0 else sx
        t = (X * X - p * (Y * Y)).sign()
        assert t != 0
        return sx if t > 0 else sy

    def inv(self):
        assert self.c, 'division by zero'
        if self.rational():
            return N(1 / self.q())
        p, X, Y = self._split()
        conj = X - N({p: 1}) * Y
        return conj * (self * conj).inv()

    def __truediv__(self, o):
        return self * self._co(o).inv()

    def __rtruediv__(self, o):
        return self._co(o) * self.inv()

    def __eq__(self, o):
        return (self - self._co(o)).c == {}

    def __lt__(self, o):
        return (self - self._co(o)).sign() < 0

    def __le__(self, o):
        return (self - self._co(o)).sign() <= 0

    def __gt__(self, o):
        return (self - self._co(o)).sign() > 0

    def __ge__(self, o):
        return (self - self._co(o)).sign() >= 0

    def __hash__(self):
        return hash(frozenset(self.c.items()))

    def __float__(self):
        return float(sum(float(v) * math.sqrt(k) for k, v in self.c.items()))

    def __repr__(self):
        if not self.c:
            return '0'
        return ' + '.join((str(v) if k == 1 else f'{v}*sqrt{k}') for k, v in sorted(self.c.items()))

    def sympy(self):
        import sympy as sp
        return sum((sp.Rational(v.numerator, v.denominator) * sp.sqrt(k) for k, v in self.c.items()), sp.Integer(0))


def _selftest():
    s2, s3 = N({2: 1}), N({3: 1})
    assert (s2 * s2) == 2 and (s2 * s3) == N({6: 1})
    z = 1 + s2 - s3                       # 1 + 1.414 - 1.732 = 0.682 > 0
    assert z.sign() == 1 and (z * z.inv()) == 1
    w = s2 + s3 - N({6: 1}) * Fr(1, 1)    # 1.414 + 1.732 - 2.449 = 0.697 > 0
    assert w.sign() == 1 and (N(7) - N({6: 3})).sign() == -1 and (N(Fr(15, 2)) - N({6: 3})).sign() == 1  # 3 sqrt6 = 7.348
    assert N.sqrt_rational(Fr(2, 9)) == N({2: Fr(1, 3)})
    return True


assert _selftest()
