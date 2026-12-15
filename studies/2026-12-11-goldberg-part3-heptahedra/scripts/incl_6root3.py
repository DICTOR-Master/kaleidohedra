"""7-VI member T = 1/sqrt3, flagged by incl_famfast --fam 6 (type 5 curve; types 7, 8, 10 finite): exact test per labelling
over Q(sqrt3), then the true conditions at 60 digits for every admissible real tilt and at the untilted member."""
import sympy as sp
import incl_exact as X, incl_family as Fm
q, r, T = X.q, X.r, Fm.T
X.DOM.update(extension=True)
fam = Fm.FAM[6][0]; P = fam(T)
INTS = Fm.convex_intervals(fam)
tmid = sp.nsimplify(float((INTS[1][0] + INTS[1][1]) / 2), rational=True, tolerance=1e-3)
if not (sp.factor(sum(sp.im(sp.conjugate(P[i]) * P[(i+1) % 5]) for i in range(5))).subs(T, tmid) > 0): P = P[::-1]
T0 = sp.sqrt(3)/3
P0 = [sp.nsimplify(sp.expand(z.subs(T, T0))) for z in P]
print('member corners:', P0, 'parallel sides:', X.parallel_sides(P0), flush=True)
for wt, lbs in [(5, [(0,2),(0,4),(1,2),(1,4)]), (7, [(0,0),(1,0)]), (8, [(0,0),(1,0)]), (10, [(0,2),(1,2)])]:
    for lb in lbs:
        Q0 = dict(X.labellings(P0))[lb]
        try: ident = X.true_check(wt, [sp.N(z, 60) for z in Q0])
        except Exception as e: ident = repr(e)
        F = X.polys(wt, X.squeezeS(Q0))
        v, d = X.classifyS(F)
        print(f'type {wt} {lb}: untilted true residual {ident if isinstance(ident,str) else X.mp_fmt(ident)}; exact: {v}', flush=True)
        if v == 'CANDIDATE':
            for qv, rv in d:
                Zt = [sp.N(z.subs({q: qv, r: rv}), 60) for z in X.squeezeS(Q0)]
                if sum(sp.im(sp.conjugate(Zt[i]) * Zt[(i+1) % 5]) for i in range(5)) < 0: Zt = [sp.conjugate(z) for z in Zt]
                print(f'    q = {sp.N(qv, 12)}, r = {sp.N(rv, 12)}: true residual {X.mp_fmt(X.true_check(wt, Zt))}', flush=True)
        if v == 'curve':
            print('    basis:', [str(g)[:150] for g in d.exprs][:4], flush=True)
