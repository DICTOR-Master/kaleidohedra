"""Real admissible solutions (r > q^2) of a zero-dimensional lex basis (s > q > r) over Q(T0), at 60 digits, with the TRUE
conditions of the target type; the untilted solid (q, r) = (0, 1) labelled. Numeric evaluation of CRootOf coefficients only."""
import sympy as sp
import incl_exact as X
q, r, s = X.q, X.r, X.s
def resolve_zero_dim(G, al, Q, wt, T, rid=1):
    num = lambda e: sp.N(e, 70)
    gr = [g for g in G.exprs if g != 1 and not g.has(s) and not g.has(q)]
    if not gr: return 'unresolved'
    out = []
    for r0 in sp.Poly(num(gr[0]), r).nroots(n=60, maxsteps=500):
        if abs(sp.im(r0)) > 1e-40 or sp.re(r0) <= 0: continue
        r0 = sp.re(r0)
        gq = [sp.expand(num(g).subs(r, r0)) for g in G.exprs if g != 1 and g.has(q) and not g.has(s)]
        gq = [g for g in gq if sp.Poly(g, q).degree() > 0]
        if not gq: continue
        g0 = min(gq, key=lambda g: sp.Poly(g, q).degree())
        for q0 in sp.Poly(g0, q).nroots(n=60, maxsteps=500):
            if abs(sp.im(q0)) > 1e-40: continue
            q0 = sp.re(q0)
            if any(abs(sp.N(g.subs(q, q0), 60)) > 1e-30 * (1 + max(abs(c) for c in sp.Poly(g, q).coeffs())) for g in gq): continue
            if r0 - q0**2 <= 0: continue
            if abs(q0) < 1e-40 and abs(r0 - sp.N(rid, 60)) < 1e-40: out.append('untilted'); continue
            Zt = [sp.N(sp.N(z.subs(T, al), 70).subs({q: q0, r: r0}), 60) for z in X.squeezeS(Q)]
            if sum(sp.im(sp.conjugate(Zt[i]) * Zt[(i+1) % 5]) for i in range(5)) < 0: Zt = [sp.conjugate(z) for z in Zt]
            out.append(f'q={sp.N(q0, 8)} r={sp.N(r0, 8)} true residual {X.mp_fmt(X.true_check(wt, Zt))}')
    return out if out else 'no admissible real solution'
