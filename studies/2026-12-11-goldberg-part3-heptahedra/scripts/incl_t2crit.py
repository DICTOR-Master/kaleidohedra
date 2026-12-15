"""Type-2 target over the whole type-8 family: the two conditions (c = e, B + D = pi) are exact for a convex pentagon, so a real
solution with r > q^2, q != 0 is a genuine tilted type-2 image. Per labelling: R(r, T) = Res_q(f1, f2); critical T = roots of
disc_r(R) * lc_r(R), of the boundary resultants (r = q^2 and q = 0), in (0, 1). Prints the factored critical polynomials' degrees
and their real roots in (0, 1)."""
import sys, time
import sympy as sp
import incl_exact as X, incl_family as Fm
from incl_toK import toK, GB
q, r, T, s = X.q, X.r, Fm.T, X.s
FAMNO = int(sys.argv[sys.argv.index('--fam') + 1]) if '--fam' in sys.argv else 8
fam = Fm.FAM[FAMNO][0]; P = fam(T)
INTS = [(sp.Integer(0), sp.Integer(1))] if FAMNO == 8 else Fm.convex_intervals(fam)
print('family 7-', FAMNO, 'convex T-intervals:', [(None if a is None else round(float(a), 6), None if b is None else round(float(b), 6)) for a, b in INTS], flush=True)
tmid = INTS[0][0] + 1 if INTS[0][1] is None else (INTS[0][1] - 1 if INTS[0][0] is None else (INTS[0][0] + INTS[0][1]) / 2)
tmid = sp.nsimplify(float(tmid), rational=True, tolerance=1e-3)
if not (sp.factor(sum(sp.im(sp.conjugate(P[i]) * P[(i+1) % 5]) for i in range(5))).subs(T, tmid) > 0): P = P[::-1]
t0 = time.time(); labs = X.labellings(P)
pick = [tuple(map(int, a.split(','))) for a in sys.argv[1:] if ',' in a and not a.startswith('-')] or [lb for lb, _ in labs]
for lb, Q in labs:
    if lb not in pick: continue
    def strip(f):                                         # remove (r - q^2)^k: the degenerate squeeze (det S = 0), never a tilt
        f = sp.expand(f); k = 0
        while sp.expand(f.subs(r, q**2)) == 0:
            f = sp.quo(f, r - q**2, r); k += 1
        return f, k
    (g1, k1), (g2, k2) = [strip(f) for f in X.polys(2, X.squeezeS(Q))]
    f1, f2 = sp.Poly(g1, q, r, T), sp.Poly(g2, q, r, T)
    if k1 or k2: print('   removed (r - q^2)^', (k1, k2), flush=True)
    print(lb, 'degrees', f1.total_degree(), f2.total_degree(), flush=True)
    R = sp.resultant(f1.as_expr(), f2.as_expr(), q)
    FL = sp.factor_list(R)[1]
    Tonly = [sp.Poly(g, T) for g, _ in FL if not g.has(r) and g.has(T)]   # T values where the resultant vanishes for every r
    R = sp.Poly(sp.Mul(*[g for g, _ in FL if g.has(r)]), r)
    crit = [sp.Poly(R.LC(), T), sp.Poly(sp.discriminant(R.as_expr(), r), T),
            sp.Poly(sp.resultant(f1.as_expr().subs(r, q**2), f2.as_expr().subs(r, q**2), q), T),
            ] + Tonly       # q = 0 is inside the admissible region (classifyS keeps q = 0), so it is no boundary
    roots = set()
    for ci, c in enumerate(crit):
        if c.is_zero:
            if ci == 3:                                   # q = 0 line: f1, f2 share a factor there; take it out and use the rest
                g0 = sp.gcd(f1.as_expr().subs(q, 0), f2.as_expr().subs(q, 0))
                print('   q = 0: common factor', sp.factor(g0), flush=True)
                a1 = sp.quo(f1.as_expr().subs(q, 0), g0, r, T); a2 = sp.quo(f2.as_expr().subs(q, 0), g0, r, T)
                c = sp.Poly(sp.resultant(a1, a2, r), T)
                crit.append(sp.Poly(sp.resultant(sp.Poly(g0, r, T).as_expr(), sp.diff(g0, r), r), T) if sp.Poly(g0, r).degree() > 1 else sp.Poly(1, T))
                if c.is_zero: print('   q = 0: still zero', flush=True); continue
            elif ci == 2:                                 # r = q^2: f1, f2 share a factor in q there; use the rest, and the factor's own roots
                h1 = sp.expand(f1.as_expr().subs(r, q**2)); h2 = sp.expand(f2.as_expr().subs(r, q**2)); g0 = sp.gcd(h1, h2)
                print('   r = q^2: common factor', sp.factor(g0), flush=True)
                c = sp.Poly(sp.resultant(sp.quo(h1, g0, q, T), sp.quo(h2, g0, q, T), q), T)
                if sp.Poly(g0, q).degree() > 0 and g0.has(T):
                    crit.append(sp.Poly(sp.discriminant(g0, q), T)); crit.append(sp.Poly(sp.Poly(g0, q).LC(), T))
                if c.is_zero: print('   r = q^2: still zero', flush=True); continue
            else:
                print('   ZERO critical polynomial', ci, flush=True); continue
        for g, _ in sp.factor_list(c.as_expr())[1]:
            for x in sp.Poly(g, T).real_roots():
                if any((a is None or x > a) and (b is None or x < b) for a, b in INTS): roots.add(x)
    rs = sorted(roots, key=lambda x: float(x))
    print(f'   deg_r R = {R.degree()}, critical T in (0,1): {[round(float(x), 6) for x in rs]}  ({time.time()-t0:.0f} s)', flush=True)
    # exact test AT each critical value: add its minimal polynomial; all arithmetic stays over Q
    if '--minpoly' in sys.argv:
        for x in rs: print('   critical', float(x), sp.minimal_polynomial(x, T), sp.solve(sp.minimal_polynomial(x, T), T) if sp.degree(sp.minimal_polynomial(x, T), T) <= 4 else '', flush=True)
        continue
    for x in rs:
        if '--atK' in sys.argv:                           # single-member test over K = Q(T0): Groebner in s, q, r only
            m = sp.minimal_polynomial(x, T); k0 = [i for i, z in enumerate(sp.Poly(m, T).real_roots()) if z == x][0]
            al = sp.CRootOf(m, k0); K = sp.QQ.algebraic_field(al); tt = time.time()
            F0 = [toK(f.as_expr(), T, m, K, (s, q, r)) for f in (f1, f2)] + [sp.Poly(s*(r - q**2) - 1, s, q, r, domain=K)]
            G = GB(F0, (s, q, r), K)
            if G.exprs == [1]: print(f'   at T = {float(x):.6f}: none ({time.time()-tt:.0f} s)', flush=True); continue
            print(f'   at T = {float(x):.6f}: basis not [1], zero-dim {G.is_zero_dimensional} ({time.time()-tt:.0f} s)', flush=True)
            if G.is_zero_dimensional:                     # finitely many: numeric roots of the r-eliminant at 60 digits, then q, then the true conditions
                ur = [g for g in G.exprs if g.free_symbols <= {r}][0]
                print('      basis sizes', [sp.Poly(g, s, q, r).degree_list() for g in G.exprs], '| r-eliminant degree', sp.Poly(ur, r).degree(), flush=True)
                PT = [sp.expand(z.subs(T, al)) for z in X.squeezeS(Q)]
                if True:
                    import incl_famfast_resolve as RS
                    print('      real tilts:', RS.resolve_zero_dim(G, al, Q, 2, T), flush=True)
                if False: print('      r0 =', sp.N(sp.solve(ur, r)[0], 20), '; q-equation at r0:', sp.N(sp.expand([g for g in G.exprs if sp.Poly(g, s, q, r).degree_list() == (0, 2, 0)][0].subs(r, sp.solve(ur, r)[0])), 15) if any(sp.Poly(g, s, q, r).degree_list() == (0, 2, 0) for g in G.exprs) else '', flush=True)
                for rr in []:
                    if abs(sp.im(rr)) > 1e-40: print(f'      r = {sp.N(rr, 8)} not real (|Im| {float(abs(sp.im(rr))):.2e})', flush=True); continue
                    rr = sp.re(rr)
                    if not rr > 0: print(f'      r = {sp.N(rr, 8)} <= 0: no squeeze', flush=True); continue
                    uq = [g for g in G.exprs if g.free_symbols <= {q, r} and g.has(q)]
                    for qq in sp.Poly(sp.N(uq[-1].subs(r, rr), 60), q).nroots(n=50):
                        if abs(sp.im(qq)) > 1e-35: continue
                        qq = sp.re(qq)
                        ok = rr - qq**2 > 0
                        res = X.true_check(2, [sp.N(z.subs({q: qq, r: rr}), 50) for z in PT]) if ok else None
                        print(f'      r = {sp.N(rr, 10)}, q = {sp.N(qq, 10)}: r > q^2 {ok}, true residual {X.mp_fmt(res) if res is not None else "-"}', flush=True)
            if not G.is_zero_dimensional:                 # f1, f2 share a factor at T0: print it and its real points with r > q^2
                from sympy.polys.rings import ring as _ring
                Rq, *_ = _ring('q,r', K)
                gq = [Rq.from_dict({k[1:]: v for k, v in P_.as_dict(native=True).items()}) for P_ in F0[:2]]   # F0[0], F0[1] have no s
                g = sp.Poly.from_dict(dict(gq[0].gcd(gq[1]).items()), q, r, domain=K)
                print('      common factor degree', g.total_degree(), ':', str(g.as_expr())[:300], flush=True)
                import mpmath as mp; mp.mp.dps = 40
                gn = sp.lambdify((q, r), sp.N(g.as_expr(), 40), 'mpmath')
                # real points with r > q^2: scan q, solve in r
                hits = []
                for qq in [sp.Rational(k, 20) for k in range(-60, 61)]:
                    pr = sp.Poly(sp.N(g.as_expr().subs(q, qq), 40), r)
                    try: zs = pr.nroots(n=30, maxsteps=400)
                    except Exception: zs = []
                    for z in zs:
                        if abs(sp.im(z)) < 1e-25 and sp.re(z) > qq**2: hits.append((float(qq), float(sp.re(z))))
                print('      sampled real points with r > q^2:', hits[:6], len(hits), flush=True)
            continue
        m = sp.Poly(sp.minimal_polynomial(x, T), T)
        G = sp.groebner([f1.as_expr(), f2.as_expr(), m.as_expr(), s*(r - q**2) - 1], s, q, r, T, order='lex')
        if G.exprs == [1]: print(f'   at T = {float(x):.6f} (root of {m.as_expr()}): none', flush=True); continue
        sols = sp.solve_poly_system(G.exprs, s, q, r, T)
        adm = [so for so in sols if all(sp.im(sp.N(v, 50)) == 0 or abs(sp.im(sp.N(v, 50))) < 1e-45 for v in so) and abs(sp.N(so[3] - x, 40)) < 1e-30 and sp.N(so[2] - so[1]**2, 40) > 0]
        print(f'   at T = {float(x):.6f} (root of {m.as_expr()}): {len(sols)} complex solutions, real admissible {[(sp.N(so[1], 8), sp.N(so[2], 8)) for so in adm]}', flush=True)
    segs = []
    for A_, B_ in INTS:
        inner = [x for x in rs if (A_ is None or x > A_) and (B_ is None or x < B_)]
        lo_ = A_ if A_ is not None else (inner[0] if inner else (B_ if B_ is not None else sp.Integer(0))) - 2
        hi_ = B_ if B_ is not None else (inner[-1] if inner else (A_ if A_ is not None else sp.Integer(0))) + 2
        cs = [lo_] + inner + [hi_]
        segs += list(zip(cs, cs[1:]))
    for lo, hi in segs:
        T0 = sp.nsimplify((sp.N(lo, 30) + sp.N(hi, 30)) / 2, rational=True, tolerance=(float(hi) - float(lo)) / 10)
        assert lo < T0 < hi
        F0 = [sp.expand(f.as_expr().subs(T, T0)) for f in (f1, f2)]
        k, G = X.classifyS(F0 + [sp.Integer(0)]) if False else X.classifyS(F0)
        hit = []
        if k == 'CANDIDATE':
            PT = [sp.expand(z.subs(T, T0)) for z in X.squeezeS(Q)]
            hit = [(qv, rv) for qv, rv in G if X.true_check(2, [sp.expand(z.subs({q: qv, r: rv})) for z in PT]) < 1e-40]
        print(f'   sample T = {T0}: {k}' + (f', genuine {hit}' if k == "CANDIDATE" else ''), flush=True)


print('run complete; results above are the outcome, read and recorded by hand', flush=True); print('FINAL ok', flush=True)
