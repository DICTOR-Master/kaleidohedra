# DICTO · dictospheres.com — exact arithmetic for the Pacioli-hexagon study (9 Dec 2026). With Claude (Anthropic).
# K0 = Q(√2, √5): an element is four rationals (a, b, c, d) = a + b√2 + c√5 + d√10. Exact equality; signs by interval arithmetic
# (mpmath.iv), so every strict inequality used below is certified, not rounded. Ext: K0(τ) for τ a root of an irreducible polynomial
# over K0 (elements are polynomials in τ reduced by it); used when a special angle is not in K0.
from fractions import Fraction as Fr
import mpmath
from mpmath import iv
iv.dps = 60; mpmath.mp.dps = 60
R2, R5, R10 = iv.sqrt(2), iv.sqrt(5), iv.sqrt(10)


class K:
    __slots__ = ('v',)
    def __init__(self, a=0, b=0, c=0, d=0):
        self.v = (Fr(a), Fr(b), Fr(c), Fr(d))
    @staticmethod
    def of(x): return x if isinstance(x, K) else K(x)
    def __add__(s, o): o = K.of(o); return K(*(x + y for x, y in zip(s.v, o.v)))
    __radd__ = __add__
    def __neg__(s): return K(*(-x for x in s.v))
    def __sub__(s, o): return s + (-K.of(o))
    def __rsub__(s, o): return K.of(o) - s
    def __mul__(s, o):
        if not isinstance(o, K): o = K(o)
        a, b, c, d = s.v; e, f, g, h = o.v
        return K(a*e + 2*b*f + 5*c*g + 10*d*h, a*f + b*e + 5*(c*h + d*g), a*g + c*e + 2*(b*h + d*f), a*h + d*e + b*g + c*f)
    __rmul__ = __mul__
    def conj2(s): a, b, c, d = s.v; return K(a, -b, c, -d)
    def conj5(s): a, b, c, d = s.v; return K(a, b, -c, -d)
    def inv(s):
        t = s * s.conj2()            # in Q(√5)
        u = t * t.conj5()            # rational
        assert u.v[1:] == (0, 0, 0) and u.v[0] != 0
        return s.conj2() * t.conj5() * K(1 / u.v[0])
    def __truediv__(s, o): return s * K.of(o).inv()
    def __rtruediv__(s, o): return K.of(o) * s.inv()
    def __eq__(s, o): return s.v == K.of(o).v
    def __hash__(s): return hash(s.v)
    def iszero(s): return s.v == (0, 0, 0, 0)
    def iv(s):
        a, b, c, d = s.v
        return iv.mpf(a.numerator) / a.denominator + iv.mpf(b.numerator) / b.denominator * R2 + iv.mpf(c.numerator) / c.denominator * R5 + iv.mpf(d.numerator) / d.denominator * R10
    def __float__(s):
        a, b, c, d = s.v; return float(a + b * mpmath.sqrt(2) + c * mpmath.sqrt(5) + d * mpmath.sqrt(10))
    def sign(s):
        if s.iszero(): return 0
        x = s.iv()
        if x.a > 0: return 1
        if x.b < 0: return -1
        raise ArithmeticError('sign not certified')
    def __repr__(s):
        a, b, c, d = s.v; t = []
        for co, nm in ((a, ''), (b, '√2'), (c, '√5'), (d, '√10')):
            if co: t.append(f'{co}{nm}' if nm == '' else (f'{co}·{nm}' if co not in (1, -1) else ('-' if co == -1 else '') + nm))
        return ' + '.join(t).replace('+ -', '− ') if t else '0'


def sq5(x):  # pretty Q(√5) / Q(√2,√5) string
    return repr(x)


PHI = K(Fr(1, 2), 0, Fr(1, 2), 0); IPHI = PHI - 1          # φ, 1/φ
SQ2 = K(0, 1); SQ5 = K(0, 0, 1)

def vec(*x): return [K.of(t) for t in x]
def add(p, q): return [a + b for a, b in zip(p, q)]
def sub(p, q): return [a - b for a, b in zip(p, q)]
def scl(k, p): return [k * a for a in p]
def dot(p, q): return p[0]*q[0] + p[1]*q[1] + p[2]*q[2]
def cross(p, q): return [p[1]*q[2] - p[2]*q[1], p[2]*q[0] - p[0]*q[2], p[0]*q[1] - p[1]*q[0]]
def matvec(M, p): return [dot(r, p) for r in M]
def matmul(A, B): return [[sum((A[i][k] * B[k][j] for k in range(3)), K(0)) for j in range(3)] for i in range(3)]
def det3(a, b, c): return dot(a, cross(b, c))
def fl(p): return [float(x) for x in p]
