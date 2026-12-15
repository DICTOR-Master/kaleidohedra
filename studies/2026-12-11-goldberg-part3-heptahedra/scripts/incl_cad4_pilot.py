"""7-IV whole family (two parameters), pentagon type 2: size of the critical locus per labelling. R = Res_q(f1, f2) in r over
Z[b1, b2] (common factors and (r - q^2)^k stripped first); critical curves: lc_r R, disc_r R, R(r = 0), the boundary r = q^2
(Res_q of f1, f2 at r = q^2), factors in (b1, b2) only. Prints degrees and times. With Claude (Anthropic)."""
import sys, time, sympy as sp
import incl_exact as X
q, r, I = X.q, X.r, sp.I
b1, b2 = sp.symbols('b1 b2', real=True)
P = [x + I*y for x, y in [(0, 0), (b1, b2), (1, 0), (b2 + 1, 1 - b1), (-b2, b1)]]
# orientation at the sample member (2/3, -1/4)
if sum(sp.im(sp.conjugate(P[i]) * P[(i+1) % 5]) for i in range(5)).subs({b1: sp.Rational(2, 3), b2: sp.Rational(-1, 4)}) < 0: P = P[::-1]
def strip(f):
    f = sp.Poly(sp.expand(f), q, r, b1, b2)
    while f.rem(sp.Poly(r - q**2, q, r, b1, b2)).is_zero: f = f.quo(sp.Poly(r - q**2, q, r, b1, b2))
    return f.as_expr()
for lb, Q in X.labellings(P):
    t0 = time.time()
    f1, f2 = [strip(f) for f in X.polys(2, X.squeezeS(Q))[:2]]
    g = sp.gcd(f1, f2)
    if sp.Poly(g, q, r).total_degree() > 0: print(f'{lb}: common factor of the two conditions FOR EVERY MEMBER: {sp.factor(g)}', flush=True); f1, f2 = sp.quo(f1, g), sp.quo(f2, g)
    R = sp.Poly(sp.resultant(f1, f2, q), r)
    crit = [R.LC(), sp.discriminant(R.as_expr(), r), R.as_expr().subs(r, 0)]
    B = sp.resultant(sp.expand(f1.subs(r, q**2)), sp.expand(f2.subs(r, q**2)), q)
    crit.append(B)
    fac = set()
    for c in crit:
        if c == 0: continue
        for h, _ in sp.factor_list(sp.expand(c))[1]:
            if h.has(b1) or h.has(b2): fac.add(h)
    print(f'{lb}: deg_r R = {R.degree()}, critical curves {len(fac)}, total degrees {sorted(sp.Poly(h, b1, b2).total_degree() for h in fac)} ({time.time()-t0:.0f} s)', flush=True)
