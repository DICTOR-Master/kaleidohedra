# T3 tie (30 Dec 2026; with Claude (Anthropic)): corner-cut family, T and I. CASE B: members whose cut-edge length ratio r = m/e is
# RATIONAL. Then D = e (x) (psi + 6 r beta), zero iff psi + 6 r beta is in Q pi, i.e. iff z = e^{i(v psi + u beta)} (6r = u/v) is a root
# of unity. Every r = a/b in the family's range with b <= BMAX is decided here.
# Rigour: z lies in K(i), K generated over Q by at most 10 square roots (sqrt2 or sqrt5, sqrt3, the root giving t, |n_cut|, sin alpha,
# cos and sin of delta/2, sin beta; i), so [Q(z):Q] <= 1024. A root of unity of order n has degree phi(n), so n is in the finite set
# {n : phi(n) <= 1024}, all n <= 2 * 1024^2 (phi(n) >= sqrt(n/2)). If w = (v psi + u beta)/(2 pi) were a/n with such n, then
# |w - a/n| = 0 < 1/(2 n^2), so a/n is a convergent of w; we compute w to 60 digits and all convergents up to denominator 2.1e6 and
# require |w - a/n| > 10^-40 for each (numerical error < 10^-55). The family's t for a given r is the root of a quadratic
# (m^2 = A (t - t_sq)^2 + m_sq^2, vertex exactly at the square end, checked).
# Output: results/t3_caseB_TI.out.  Run: python t3_caseB_TI.py [BMAX]
import sys, time, math
import mpmath as mp
import sympy as sp
mp.mp.dps = 60
T0 = time.time(); FAILS = []
BMAX = int(sys.argv[1]) if len(sys.argv) > 1 else 300
NMAX = 2 * 1024 ** 2
def chk(name, ok, extra=""):
    print(("PASS " if ok else "FAIL ") + name + (("  " + str(extra)) if extra else "")); sys.stdout.flush()
    if not ok: FAILS.append(name)
t = sp.Symbol('t', positive=True); s5 = sp.sqrt(5); s2 = sp.sqrt(2)
# formulas printed by t3_cornercut_TI.py (copied verbatim)
F = {
 'T': dict(e2=8, cos_alpha=s2 * (1 - 2 * t) / sp.sqrt(9 * t**2 - 10 * t + 3),
           cos_beta=sp.sqrt(3) * (9 * t - 5) / (6 * sp.sqrt(9 * t**2 - 10 * t + 3)), m2=(27 * t**2 - 30 * t + 11) / 9,
           cosdelta=sp.Rational(1, 3), tsq=sp.Rational(5, 9)),
 'I': dict(e2=4, cos_alpha=s2 * (1 - 2 * t) / sp.sqrt(3 * s5 * t**2 + 15 * t**2 - 22 * t - 6 * s5 * t + 3 * s5 + 9),
           cos_beta=(3 * sp.sqrt(30) * t - 2 * sp.sqrt(30) - sp.sqrt(6)) / (6 * sp.sqrt(3 * s5 * t**2 + 15 * t**2 - 22 * t - 6 * s5 * t + 3 * s5 + 9)),
           m2=(9 * s5 * t**2 + 45 * t**2 - 66 * t - 18 * s5 * t + 9 * s5 + 29) / 18, cosdelta=-s5 / 3, tsq=(2 + 1 / s5) / 3),
}
def convergent_hit(w, nmax=NMAX, tol=mp.mpf(10) ** -40):
    """is w within tol of a rational a/n with n <= nmax? (checks every convergent; returns (a, n) or None)"""
    x = w; h0, h1, k0, k1 = 0, 1, 1, 0
    for _ in range(200):
        a = int(mp.floor(x)); h0, h1 = h1, a * h1 + h0; k0, k1 = k1, a * k1 + k0
        if k1 > nmax: return None
        if abs(w - mp.mpf(h1) / k1) < tol: return (h1, k1)
        fr = x - a
        if fr < mp.mpf(10) ** -50: return (h1, k1)
        x = 1 / fr
    return None
chk("CONTROL: w = 3/7 is reported rational", convergent_hit(mp.mpf(3) / 7) == (3, 7))
chk("CONTROL: w = sqrt(2) - 1 is not reported rational (no convergent with n <= 2.1e6 within 1e-40)", convergent_hit(mp.sqrt(2) - 1) is None)
chk("CONTROL: w = arccos(1/3)/(2 pi) is not reported rational", convergent_hit(mp.acos(mp.mpf(1) / 3) / (2 * mp.pi)) is None)
total = 0
for key, f in F.items():
    print(f"=== {key} (denominators b <= {BMAX}) ===")
    m2 = sp.expand(f['m2']); Acoef = sp.Poly(m2, t).LC()
    msq2 = sp.radsimp(sp.expand(m2.subs(t, f['tsq'])))
    chk(f"{key}: m^2 = A (t - t_sq)^2 + m_sq^2 exactly (vertex at the square end), A = {sp.nsimplify(Acoef)}",
        sp.simplify(sp.expand(m2 - Acoef * (t - f['tsq'])**2 - msq2)) == 0)
    for nm, val in [("square end", msq2 / f["e2"]), ("DICTO end", sp.radsimp(sp.expand(m2.subs(t, sp.Rational(2, 3)))) / f["e2"])]:
        val = sp.nsimplify(sp.radsimp(val)); irr = (not val.is_rational) or sp.sqrt(val).is_rational is False
        chk(f"{key}: r^2 at the {nm} = {val}: r is irrational (exact)", irr)
    lam = {k: sp.lambdify(t, f[k], 'mpmath') for k in ('cos_alpha', 'cos_beta')}
    e = mp.sqrt(f['e2']); A_ = mp.mpf(sp.N(Acoef, 70)); tsq = mp.mpf(sp.N(f['tsq'], 70)); msq = mp.sqrt(mp.mpf(sp.N(msq2, 70)))
    cd = mp.mpf(sp.N(f['cosdelta'], 70)); d = mp.acos(cd) / 2
    r_sq, r_dicto = msq / e, mp.sqrt(mp.mpf(sp.N(m2.subs(t, sp.Rational(2, 3)), 70))) / e
    lo, hi = min(r_sq, r_dicto), max(r_sq, r_dicto)
    sign = 1 if key == 'T' else -1       # T: t in [t_sq, 2/3] above the vertex; I: t in [2/3, t_sq] below it
    print(f"  r = m/e runs over [{mp.nstr(lo, 15)}, {mp.nstr(hi, 15)}] (square end {mp.nstr(r_sq, 15)}, DICTO end {mp.nstr(r_dicto, 15)}; both irrational)")
    # control: at the DICTO end psi = pi exactly (formula), so psi/(2 pi) = 1/2 must be reported rational
    tt = mp.mpf(2) / 3; psiD = mp.acos(lam['cos_alpha'](tt)) + d
    chk(f"{key}: CONTROL psi(DICTO end)/(2 pi) is reported rational (= 1/2)", convergent_hit(psiD / (2 * mp.pi)) == (1, 2))
    rs = sorted({sp.Rational(a, b) for b in range(1, BMAX + 1) for a in range(int(lo * b), int(hi * b) + 2) if lo < mp.mpf(a) / b < hi})
    zeros = []
    for r in rs:
        rr = mp.mpf(r.p) / r.q
        tt = tsq + sign * mp.sqrt((rr**2 * e**2 - msq**2) / A_)
        assert min(tsq, mp.mpf(2) / 3) - mp.mpf(10)**-50 <= tt <= max(tsq, mp.mpf(2) / 3) + mp.mpf(10)**-50
        psi = mp.acos(lam['cos_alpha'](tt)) + d; beta = mp.acos(lam['cos_beta'](tt))
        u6 = 6 * r; u, v = u6.p, u6.q
        w = (v * psi + u * beta) / (2 * mp.pi); w = w - mp.floor(w)
        hit = convergent_hit(w)
        if hit is not None: zeros.append((r, mp.nstr(tt, 20), hit))
    total += len(rs)
    print(f"  rationals r = a/b in the open range with b <= {BMAX}: {len(rs)} (smallest denominator {min(x.q for x in rs)}: r = {min(rs, key=lambda x: x.q)})")
    chk(f"{key}: CASE B: D != 0 for every one of these {len(rs)} members (psi + 6 r beta not in Q pi)", not zeros, zeros[:5])
print(f"\n{total} Case B members decided in all")
print(f"\nFINAL {'ok' if not FAILS else 'FAIL ' + str(FAILS)}  ({time.time() - T0:.0f} s)")
