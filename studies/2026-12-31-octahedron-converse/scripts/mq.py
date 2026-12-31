"""Exact arithmetic in multiquadratic fields Q(sqrt m1, sqrt m2, ...): a number is a dict {squarefree m >= 1: Fraction};
square roots of distinct squarefree positive integers are linearly independent over Q (Besicovitch 1940), so a number
is zero iff every coefficient is zero.  Complex numbers are pairs (re, im) of such numbers."""
from fractions import Fraction as F
from sympy import factorint
from math import gcd

def sqfree(n):
    a, m = 1, 1
    for p, e in factorint(int(n)).items():
        p, e = int(p), int(e)
        a *= p ** (e // 2)
        if e % 2: m *= p
    return a, m

class MQ:
    __slots__ = ('d',)
    def __init__(s, d=None):
        s.d = {k: v for k, v in (d or {}).items() if v != 0}
    @staticmethod
    def rat(q): return MQ({1: F(q)})
    @staticmethod
    def sqrt(q):
        """sqrt of a nonnegative rational q"""
        q = F(q); assert q >= 0
        if q == 0: return MQ()
        a, m = sqfree(q.numerator * q.denominator)
        return MQ({m: F(a, q.denominator)})
    def __add__(s, o):
        d = dict(s.d)
        for k, v in o.d.items(): d[k] = d.get(k, 0) + v
        return MQ(d)
    def __neg__(s): return MQ({k: -v for k, v in s.d.items()})
    def __sub__(s, o): return s + (-o)
    def __mul__(s, o):
        if not isinstance(o, MQ): o = MQ.rat(o)
        d = {}
        for a, x in s.d.items():
            for b, y in o.d.items():
                g = gcd(a, b); m = (a // g) * (b // g)
                d[m] = d.get(m, 0) + x * y * g
        return MQ(d)
    __rmul__ = __mul__
    def iszero(s): return not s.d
    def isrational(s): return all(k == 1 for k in s.d)
    def f(s): return sum(float(v) * k ** .5 for k, v in s.d.items())
    def __repr__(s): return ' + '.join('%s*sqrt(%d)' % (v, k) for k, v in sorted(s.d.items())) or '0'

def cmul(z, w): return (z[0] * w[0] - z[1] * w[1], z[0] * w[1] + z[1] * w[0])
def cpow(z, k):
    r = (MQ.rat(1), MQ())
    for _ in range(k): r = cmul(r, z)
    return r
