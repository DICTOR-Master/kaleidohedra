"""Exact arithmetic in an absolute number field L = Q(gamma), gamma a chosen REAL root of a monic integer polynomial P.

An element is an fmpq_poly reduced modulo P (canonical form, so equality and zero tests are exact).  The real embedding
is fixed by an isolating rational interval [lo, hi] of gamma (exactly one real root of P inside, checked by Sturm
counts in PARI when the interval is made; P(lo), P(hi) of opposite signs).  Signs of nonzero elements: arb ball
evaluation at a ball enclosing gamma (the interval refined by exact rational bisection), precision doubled until the
ball excludes 0; this terminates since a nonzero element has a nonzero real image.  No float decides anything."""
from fractions import Fraction
from flint import fmpq_poly, fmpz_poly, fmpq, arb, ctx


def fq(x):
    if isinstance(x, fmpq): return x
    x = Fraction(x)
    return fmpq(x.numerator, x.denominator)


class Root:
    def __init__(s, coeffs, lo, hi):
        s.p = fmpz_poly([int(c) for c in coeffs]); s.lo, s.hi = fq(lo), fq(hi)
        a, b = s.p(s.lo), s.p(s.hi)
        s.exact = None
        if a == 0: s.exact = s.lo
        elif b == 0: s.exact = s.hi
        else:
            assert (a > 0) != (b > 0), 'no sign change on the isolating interval'
            s.slo = 1 if a > 0 else -1
        s.cache = {}

    def refine(s, bits):
        if s.exact is not None: return
        eps = fmpq(1, 2 ** bits)
        while s.hi - s.lo > eps:
            m = (s.lo + s.hi) / 2; v = s.p(m)
            if v == 0: s.exact = m; return          # keep [lo, hi] as the isolating interval
            if (1 if v > 0 else -1) == s.slo: s.lo = m
            else: s.hi = m

    def ball(s, prec):
        if prec not in s.cache:
            s.refine(prec + 8)
            old = ctx.prec; ctx.prec = prec
            if s.exact is not None: b = arb(s.exact)
            else: b = arb(s.lo).union(arb(s.hi))
            ctx.prec = old
            s.cache[prec] = b
        return s.cache[prec]


class Fld: pass
FLD = Fld()          # FLD.P (fmpq_poly), FLD.root (Root)
ZP = fmpq_poly([])


def set_field(coeffs, lo, hi):
    FLD.P = fmpq_poly([int(c) for c in coeffs]); FLD.root = Root(coeffs, lo, hi); FLD.deg = FLD.P.degree()


def pev(p, t):
    return p.numer()(t) / arb(int(p.denom()))


BASEPREC = 128
class NF:
    __slots__ = ('x', 'b')
    def __init__(s, x=None): s.x = ZP if x is None else x; s.b = None
    def qb(s):
        """cached rigorous ball at BASEPREC bits (used only to decide signs early; exact fallback when it meets 0)"""
        if s.b is None: s.b = s.ball(BASEPREC)
        return s.b
    @staticmethod
    def rat(q): return NF(fmpq_poly([fq(q)]))
    @staticmethod
    def from_list(cs): return NF(fmpq_poly([fq(Fraction(c)) for c in cs]) % FLD.P)
    def __add__(s, o):
        if not isinstance(o, NF): o = NF.rat(o)
        return NF(s.x + o.x)
    __radd__ = __add__
    def __neg__(s): return NF(-s.x)
    def __sub__(s, o):
        if not isinstance(o, NF): o = NF.rat(o)
        return NF(s.x - o.x)
    def __rsub__(s, o): return NF.rat(o) - s
    def __mul__(s, o):
        if not isinstance(o, NF): o = NF.rat(o)
        return NF((s.x * o.x) % FLD.P)
    __rmul__ = __mul__
    def inv(s):
        g, a, b = s.x.xgcd(FLD.P); assert g.degree() == 0 and not g.is_zero()
        return NF((a * (1 / g.coeffs()[0])) % FLD.P)
    def __truediv__(s, o):
        if not isinstance(o, NF): o = NF.rat(o)
        return s * o.inv()
    def iszero(s): return s.x.is_zero()
    def isrational(s): return s.x.degree() <= 0
    def key(s): return tuple(s.x.coeffs())
    def ball(s, prec):
        t = FLD.root.ball(prec)
        old = ctx.prec; ctx.prec = prec
        b = pev(s.x, t)
        ctx.prec = old
        return b
    def f(s): return float(s.ball(128).mid())
    def __repr__(s): return '(%s)' % s.x


def nsign(e):
    if e.iszero(): return 0
    prec = 128
    while True:
        b = e.ball(prec)
        if b > 0: return 1
        if b < 0: return -1
        prec *= 2
