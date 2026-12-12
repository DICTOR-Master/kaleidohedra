# Exact arithmetic in Q(sqrt2, sqrt3, sqrt5) (12 Dec 2026), with python-flint: an element is 8 rationals (fmpq) on the basis
# sqrt(m) for m = products of {2, 3, 5} (bitmask: bit0 = sqrt2, bit1 = sqrt3, bit2 = sqrt5). Product exact; inverse by the
# product of the seven Galois conjugates (sign flips) over the rational norm; sign decided by Arb balls (rigorous error
# bounds), raising the precision until the ball excludes 0 (an element with all coefficients 0 is exactly 0). With Claude (Anthropic).
from flint import fmpq, arb, ctx
import sympy as sp
PR = (2, 3, 5)
def _mul_masks(a, b):
    c = fmpq(1)
    for i in range(3):
        if (a >> i) & 1 and (b >> i) & 1: c *= PR[i]
    return a ^ b, c
class Q235:
    __slots__ = ('c',)
    def __init__(s, c=None):
        if c is None: s.c = [fmpq(0)] * 8
        elif isinstance(c, Q235): s.c = list(c.c)
        elif isinstance(c, list): s.c = c
        else:
            s.c = [fmpq(0)] * 8
            if hasattr(c, 'a') and hasattr(c, 'b'):   # a Q5 (a + b sqrt5)
                s.c[0] = fmpq(c.a.numerator, c.a.denominator); s.c[4] = fmpq(c.b.numerator, c.b.denominator)
            else:
                from fractions import Fraction
                f = Fraction(c); s.c[0] = fmpq(f.numerator, f.denominator)
    @staticmethod
    def of(o): return o if isinstance(o, Q235) else Q235(o)
    def __add__(s, o): o = Q235.of(o); return Q235([x + y for x, y in zip(s.c, o.c)])
    __radd__ = __add__
    def __sub__(s, o): o = Q235.of(o); return Q235([x - y for x, y in zip(s.c, o.c)])
    def __rsub__(s, o): return Q235.of(o) - s
    def __neg__(s): return Q235([-x for x in s.c])
    def __mul__(s, o):
        o = Q235.of(o); r = [fmpq(0)] * 8
        for a in range(8):
            if s.c[a] == 0: continue
            for b in range(8):
                if o.c[b] == 0: continue
                m, k = _mul_masks(a, b); r[m] += s.c[a] * o.c[b] * k
        return Q235(r)
    __rmul__ = __mul__
    def conj(s, flip):
        return Q235([(-x if bin(m & flip).count('1') % 2 else x) for m, x in enumerate(s.c)])
    def inv(s):
        p = Q235([fmpq(1)] + [fmpq(0)] * 7)
        for f in range(1, 8): p = p * s.conj(f)
        n = (s * p).c[0]; assert n != 0, 'inverse of 0'
        return Q235([x / n for x in p.c])
    def __truediv__(s, o): return s * Q235.of(o).inv()
    def __rtruediv__(s, o): return Q235.of(o) * s.inv()
    def is_zero(s): return all(x == 0 for x in s.c)
    def ball(s, prec=128):
        ctx.prec = prec
        sq = [arb(1)] * 8
        for m in range(8):
            v = arb(1)
            for i in range(3):
                if (m >> i) & 1: v *= arb(PR[i]).sqrt()
            sq[m] = v
        return sum((arb(x) * sq[m] for m, x in enumerate(s.c)), arb(0))
    def sign(s):
        if s.is_zero(): return 0
        prec = 128
        while True:
            b = s.ball(prec)
            if b > 0: return 1
            if b < 0: return -1
            prec *= 2
            assert prec < 1 << 16, 'sign undecided'
    def __lt__(s, o): return (s - o).sign() < 0
    def __le__(s, o): return (s - o).sign() <= 0
    def __gt__(s, o): return (s - o).sign() > 0
    def __ge__(s, o): return (s - o).sign() >= 0
    def __eq__(s, o): return (s - Q235.of(o)).is_zero()
    def __hash__(s): return hash(tuple(str(x) for x in s.c))
    def __float__(s): return float(s.ball(64).mid())
    def __repr__(s):
        names = ['', '√2', '√3', '√6', '√5', '√10', '√15', '√30']
        t = [f'{x}{names[m]}' for m, x in enumerate(s.c) if x != 0]
        return ' + '.join(t) if t else '0'
def from_sympy(x):
    """an expression in sqrt2, sqrt3, sqrt5 with rational coefficients -> Q235 (exact)"""
    x = sp.nsimplify(sp.expand(x)) if False else sp.expand(sp.radsimp(sp.expand(x)))
    r = [fmpq(0)] * 8
    for term, coef in x.as_coefficients_dict().items():
        q = sp.Rational(coef); rad = 1
        for f in (sp.Mul.make_args(term)):
            if f == 1: continue
            b, e = f.as_base_exp()
            assert e == sp.Rational(1, 2) and b.is_Integer, ('not a square root', f, x)
            rad *= int(b)
        m = 0; k = 1
        for i, pr in enumerate(PR):
            while rad % (pr * pr) == 0: rad //= pr * pr; k *= pr
            if rad % pr == 0: m |= 1 << i; rad //= pr
        assert rad == 1, ('radical outside Q(sqrt2, sqrt3, sqrt5)', term)
        r[m] += fmpq(int((q * k).p), int((q * k).q))
    return Q235(r)
if __name__ == '__main__':
    a = from_sympy(1 + sp.sqrt(2) + sp.sqrt(15) / 3)
    ok = (a * a.inv() == Q235(1)) and (from_sympy(sp.sqrt(6)) * from_sympy(sp.sqrt(10)) == from_sympy(2 * sp.sqrt(15)))
    ok &= from_sympy(sp.sqrt(5)) > from_sympy(sp.Rational(2236, 1000)) and from_sympy(sp.sqrt(5)) < from_sympy(sp.Rational(2237, 1000))
    print('self-test', a, '| inverse, products, comparisons:', ok)
    print('FINAL ok' if ok else 'FINAL FAIL')
