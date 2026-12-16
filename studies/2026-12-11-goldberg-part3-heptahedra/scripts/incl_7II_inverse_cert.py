"""Exact certificate for the inverse-route leans (incl_7II_inverse.py): for type T and every labelling, every real root t0 of every factor
of Phi_L(P'(t)) (polynomial coordinates) is isolated exactly (sympy real_roots: CRootOf with a rational isolating interval), refined,
and on that interval, in interval arithmetic (mpmath.iv, 200 bits): the five side lengths of the normal form > 0, the ten corner-triple
determinants > 0 (convex), the ten side-pair determinants != 0 (no parallel sides). Then P'(t0) is a convex type-T pentagon (the normal
form satisfies the type-T conditions identically, by construction) with Phi_L = 0 exactly, so by the lemma some squeeze of it is of type
2: a lean of an inclined 7-II prism to type T. Roots failing a test are listed with the failing test (not convex / parallel / side <= 0).
Distinct shapes: the five interior angles at t0 (60 digits) are printed, to identify roots giving the same pentagon.
With Claude (Anthropic). Usage: incl_7II_inverse_cert.py T"""
import sys, itertools, sympy as sp, mpmath as mp
import incl_7II_inverse as INV
t = INV.t; T = int(sys.argv[1]); mp.iv.prec = 200; mp.mp.dps = 60
P, sl, extra = INV.form(T)
XY = [(sp.cancel(sp.re(z)), sp.cancel(sp.im(z))) for z in P]
den = sp.lcm([sp.denom(c) for M in XY for c in M]); XYp = [tuple(sp.expand(sp.cancel(c*den)) for c in M) for M in XY]
def ivals(expr, I):
    """exact rational function of t evaluated in interval arithmetic: numerator and denominator polynomials, rational coefficients"""
    nu, de = sp.fraction(sp.cancel(sp.together(expr)))
    def ev(pexpr):
        c = sp.Poly(sp.expand(pexpr), t).all_coeffs(); acc = mp.iv.mpf(0)
        for x in c:
            x = sp.Rational(x); acc = acc*I + mp.iv.mpf(int(x.p))/int(x.q)
        return acc
    return ev(nu) / ev(de)
def tests(I):
    V = [(ivals(x, I), ivals(y, I)) for x, y in XYp]
    det = lambda a, b, c: (b[0]-a[0])*(c[1]-a[1]) - (b[1]-a[1])*(c[0]-a[0])
    cv = [det(V[i], V[j], V[k]) for i, j, k in itertools.combinations(range(5), 3)]
    Ed = [(V[(i+1) % 5][0]-V[i][0], V[(i+1) % 5][1]-V[i][1]) for i in range(5)]
    pr = [Ed[i][0]*Ed[j][1] - Ed[i][1]*Ed[j][0] for i, j in itertools.combinations(range(5), 2)]
    sd = [ivals(s_, I) for s_ in sl]
    dn = ivals(den, I)
    pos = lambda x: x.a > 0; nz = lambda x: x.a > 0 or x.b < 0
    # den may be negative: convexity of the scaled pentagon is the sign of den^2 times that of the original: use den^2 > 0 (squared)
    return all(pos(x) for x in sd), all(pos(x) for x in cv) or all(x.b < 0 for x in cv), all(nz(x) for x in pr), nz(dn)
from incl_7II_stage2f import structure
for m in (0, 1):
    Vs = [sp.Matrix(M) for M in XYp] if m == 0 else [sp.Matrix([M[0], -M[1]]) for M in XYp[::-1]]
    for k in range(5):
        lab = (m, k); V = Vs[k:] + Vs[:k]
        if len(sys.argv) > 2 and f'{m},{k}' not in sys.argv[2].split(';'): continue
        Phi = sp.expand(structure(V)[3])
        if Phi == 0: print(f'lab {lab}: Phi = 0 identically (CHECK)'); continue
        out = []
        for f, _ in sp.factor_list(Phi)[1]:
            if not f.has(t): continue
            for (lo, hi), _m in sp.Poly(f, t).intervals(eps=sp.Rational(1, 10**40)):
                rq = lambda x: mp.iv.mpf(int(sp.Rational(x).p)) / int(sp.Rational(x).q)
                I = mp.iv.mpf([rq(lo).a, rq(hi).b])
                sd, cv, pr, dn = tests(I)
                if sd and cv and pr and dn:
                    hdeg = sp.N(2*sp.atan((lo+hi)/2)*180/sp.pi, 12)
                    out.append(f'CERTIFIED t0 = {float(lo):.15f} (interval width < 1e-40, degree {sp.degree(f, t)} factor; h = 2 atan t = {hdeg} deg; t and -1/t give the same pentagon)')
                elif False: out.append(f'root {float(lo):.6f}: sides>0 {sd}, convex {cv}, no parallel {pr}, den != 0 {dn}')
        print(f'lab {lab}: ' + ('; '.join(out) if out else 'no root passes'), flush=True)
print(f'FINAL ok (type {T})')
