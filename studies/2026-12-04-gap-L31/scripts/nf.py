"""Exact arithmetic in a real number field K = Q[x]/(m) with a certified real embedding.

Elements are flint fmpq_poly reduced mod m; equality is exact (polynomial identity in K).
A sign is decided by Arb ball arithmetic at the real root theta0 of m chosen by its isolating
ball (flint complex_roots, certified real); precision is raised until the ball excludes 0,
so every sign is rigorous. A nonzero element always gets decided (theta0 is a simple root)."""
import flint
from flint import fmpq_poly, fmpz_poly, fmpq, arb

class NF:
    def __init__(self, m_coeffs, approx):
        """m_coeffs: integer coefficients low->high of an irreducible m; approx: an mpmath/float value of theta0."""
        self.m = fmpq_poly(m_coeffs)
        assert len(fmpz_poly(m_coeffs).factor()[1]) == 1 and fmpz_poly(m_coeffs).factor()[1][0][1] == 1, "m not irreducible"
        self.deg = self.m.degree()
        self.approx = approx
        self._roots = {}
        self.zero = fmpq_poly([0]); self.one = fmpq_poly([1])
        self.theta = fmpq_poly([0, 1]) % self.m
        self.root_ball(256)

    def root_ball(self, prec):
        if prec not in self._roots:
            old = flint.ctx.prec; flint.ctx.prec = prec
            rs = [r for r, mult in fmpz_poly([int(c) for c in (self.m * self.m.denom()).numer().coeffs()]).complex_roots()]
            flint.ctx.prec = old
            near = [r for r in rs if abs(float(r.real.mid()) - float(self.approx)) + abs(float(r.imag.mid())) < 1e-9]
            assert len(near) == 1, "root choice ambiguous"
            best = near[0]
            assert best.imag.is_exact() and best.imag.mid() == 0, "chosen root not certified real"
            self._roots[prec] = best.real
        return self._roots[prec]

    def c(self, q):
        return fmpq_poly([q])

    def red(self, a):
        return a % self.m

    def mul(self, a, b):
        return (a * b) % self.m

    def inv(self, a):
        assert not a.is_zero(), "division by zero"
        g, s, t = a.xgcd(self.m)
        assert g == 1
        return s % self.m

    def div(self, a, b):
        return self.mul(a, self.inv(b))

    def ball(self, a, prec):
        th = self.root_ball(prec)
        old = flint.ctx.prec; flint.ctx.prec = prec
        cs = a.coeffs(); v = arb(0)
        for co in reversed(cs):
            v = v * th + arb(co.p) / arb(co.q)
        flint.ctx.prec = old
        return v

    def sign(self, a):
        if a.is_zero(): return 0
        prec = 256
        while True:
            v = self.ball(a, prec)
            if v > 0: return 1
            if v < 0: return -1
            prec *= 2
            assert prec < 1 << 20, "sign not decided"

    def val(self, a, prec=128):
        return float(self.ball(a, prec).mid())

    def key(self, a):
        return str(a)
