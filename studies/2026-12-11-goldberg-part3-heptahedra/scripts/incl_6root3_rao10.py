import sympy as sp, mpmath as mp, itertools
import incl_exact as X, incl_family as Fm
mp.mp.dps = 50
q, r, T = X.q, X.r, Fm.T
X.DOM.update(extension=True)
fam = Fm.FAM[6][0]; P = fam(T)
INTS = Fm.convex_intervals(fam)
tmid = sp.nsimplify(float((INTS[1][0] + INTS[1][1]) / 2), rational=True, tolerance=1e-3)
if not (sp.factor(sum(sp.im(sp.conjugate(P[i]) * P[(i+1) % 5]) for i in range(5))).subs(T, tmid) > 0): P = P[::-1]
P0 = [sp.nsimplify(sp.expand(z.subs(T, sp.sqrt(3)/3))) for z in P]
Q0 = dict(X.labellings(P0))[(0, 2)]
v, d = X.classifyS(X.polys(10, X.squeezeS(Q0)))
qv, rv = d[0]
print('q exact:', sp.nsimplify(qv), ' minpoly', sp.minimal_polynomial(qv, sp.Symbol('x')))
print('r exact:', sp.nsimplify(rv), ' minpoly', sp.minimal_polynomial(rv, sp.Symbol('x')))
Z = [complex(sp.N(z.subs({q: qv, r: rv}), 40)) for z in X.squeezeS(Q0)]
Z = [mp.mpc(sp.N(sp.re(z.subs({q: qv, r: rv})), 50), sp.N(sp.im(z.subs({q: qv, r: rv})), 50)) for z in X.squeezeS(Q0)]
if sum(mp.im(mp.conj(Z[i]) * Z[(i+1) % 5]) for i in range(5)) < 0: Z = [mp.conj(z) for z in Z]
n = 5
ang = [mp.degrees(mp.arg((Z[(i+1)%n]-Z[i]) / (Z[(i-1)%n]-Z[i]))) for i in range(n)]
ang = [a if a > 0 else a + 360 for a in ang]
side = [abs(Z[(i+1)%n]-Z[i]) for i in range(n)]   # side i joins corner i and i+1
print('angles at corners 0..4:', [mp.nstr(a, 12) for a in ang], 'sum', mp.nstr(sum(ang), 12), 'convex', all(a < 180 for a in ang))
print('sides 01,12,23,34,40:', [mp.nstr(s, 12) for s in side])
# Rao type 10: a = b = c + e, A = 90, B + E = 180, 2D + E = 360, 2C + B = 360 ; corners A..E, a = EA, b = AB, c = BC, d = CD, e = DE
best = None
for st in range(5):
    for dirn in (1, -1):
        idx = [(st + dirn*k) % 5 for k in range(5)]
        A, B, C, D, E = [ang[i] for i in idx]
        L = lambda i, j: abs(Z[i] - Z[j])
        a, b, c, dd, e = L(idx[4], idx[0]), L(idx[0], idx[1]), L(idx[1], idx[2]), L(idx[2], idx[3]), L(idx[3], idx[4])
        res = max(abs(a-b), abs(a-c-e), abs(A-90), abs(B+E-180), abs(2*D+E-360), abs(2*C+B-360))
        if best is None or res < best[0]: best = (res, st, dirn, [mp.nstr(x, 10) for x in (A, B, C, D, E)], [mp.nstr(x, 10) for x in (a, b, c, dd, e)])
print('best Rao type-10 assignment: residual', mp.nstr(best[0], 5), 'A..E', best[3], 'a..e', best[4])
