import sympy as sp, incl_exact as X, incl_grid as Gd
q, r = X.q, X.r
for b2 in [sp.Rational(-1, 4), sp.Rational(-1, 8)]:
    P = Gd.convex_ccw(Gd.fam4(sp.Rational(1, 2), b2))
    for lb in [(0, 4), (1, 1)]:
        Q = dict(X.labellings(P))[lb]; SQ = X.squeezeS(Q)
        F = [sp.expand(f) for f in X.polys(2, SQ) if sp.expand(f) != 0]
        g = sp.gcd(F[0], F[1]); g = sp.factor(g)
        print(f'b2={b2} {lb}: shared factor {g}; passes untilted (0,1): {sp.simplify(g.subs({q: 0, r: 1})) == 0}')
        best = None
        for qq in [sp.Rational(k, 10) for k in range(-30, 31)]:
            for rr in sp.Poly(sp.expand(g.subs(q, qq)), r).nroots(n=50) if sp.Poly(sp.expand(g.subs(q, qq)), r).degree() > 0 else []:
                if abs(sp.im(rr)) < 1e-40 and sp.re(rr) > qq**2 + sp.Rational(1, 10) and not (qq == 0 and abs(sp.re(rr) - 1) < 1e-30):
                    best = (qq, sp.re(rr)); break
            if best: break
        if best:
            Zt = [sp.N(z.subs({q: best[0], r: best[1]}), 60) for z in SQ]
            if sum(sp.im(sp.conjugate(Zt[i]) * Zt[(i+1) % 5]) for i in range(5)) < 0: Zt = [sp.conjugate(z) for z in Zt]
            print(f'   point q={best[0]} r={sp.N(best[1], 10)}: true type-2 residual {X.mp_fmt(X.true_check(2, Zt))}')
