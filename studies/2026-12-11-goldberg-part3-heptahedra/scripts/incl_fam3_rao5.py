import sympy as sp, mpmath as mp
import incl_exact as X, incl_family as Fm
mp.mp.dps = 50
q, r, T = X.q, X.r, Fm.T
fam = Fm.FAM[3][0]; P = fam(T)
INTS = Fm.convex_intervals(fam)
tmid = sp.Rational(1, 2)
if not (sp.factor(sum(sp.im(sp.conjugate(P[i]) * P[(i+1) % 5]) for i in range(5))).subs(T, tmid) > 0): P = P[::-1]
e0 = (3 - sp.sqrt(5))/2
P0 = [sp.expand(z.subs(T, e0)) for z in P]
Q0 = dict(X.labellings(P0))[(0, 0)]
X.DOM.update(extension=True)
v, d = X.classifyS(X.polys(5, X.squeezeS(Q0)))
print('exact classify:', v)
x = sp.Symbol('x')
for qv, rv in (d if v == 'CANDIDATE' else []):
    print('q minpoly', sp.minimal_polynomial(qv, x), '~', sp.N(qv, 12), '| r minpoly', sp.minimal_polynomial(rv, x), '~', sp.N(rv, 12))
    Z = [mp.mpc(sp.N(sp.re(z.subs({q: qv, r: rv})), 50), sp.N(sp.im(z.subs({q: qv, r: rv})), 50)) for z in X.squeezeS(Q0)]
    if sum(mp.im(mp.conj(Z[i]) * Z[(i+1) % 5]) for i in range(5)) < 0: Z = [mp.conj(z) for z in Z]
    ang = [360 - (lambda a: a if a > 0 else a + 360)(mp.degrees(mp.arg((Z[(i+1)%5]-Z[i]) / (Z[(i-1)%5]-Z[i])))) for i in range(5)]
    print('interior angles 0..4:', [mp.nstr(a, 12) for a in ang], 'sum', mp.nstr(sum(ang), 10))
    print('sides 01..40:', [mp.nstr(abs(Z[(i+1)%5]-Z[i]), 12) for i in range(5)])
    best = None
    for st in range(5):
        for dr in (1, -1):
            ix = [(st + dr*k) % 5 for k in range(5)]
            A, B, C, D, E = [ang[i] for i in ix]; L = lambda i, j: abs(Z[i]-Z[j])
            a, b, c, dd, e = L(ix[4], ix[0]), L(ix[0], ix[1]), L(ix[1], ix[2]), L(ix[2], ix[3]), L(ix[3], ix[4])
            res = max(abs(a-b), abs(dd-e), abs(A-60), abs(D-120))
            if best is None or res < best[0]: best = (res, [mp.nstr(t, 10) for t in (A, B, C, D, E)], [mp.nstr(t, 10) for t in (a, b, c, dd, e)])
    print('Rao type 5 (a = b, d = e, A = 60, D = 120): residual', mp.nstr(best[0], 5), 'A..E', best[1], 'a..e', best[2])
