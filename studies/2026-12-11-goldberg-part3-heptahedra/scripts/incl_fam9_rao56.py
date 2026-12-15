import sympy as sp, mpmath as mp
import incl_exact as X, incl_family as Fm
mp.mp.dps = 50
q, r, T = X.q, X.r, Fm.T
fam = Fm.FAM[9][0]; P = fam(T)
INTS = Fm.convex_intervals(fam)
tmid = sp.nsimplify(float((INTS[0][0] + INTS[0][1]) / 2), rational=True, tolerance=1e-3)
if not (sp.factor(sum(sp.im(sp.conjugate(P[i]) * P[(i+1) % 5]) for i in range(5))).subs(T, tmid) > 0): P = P[::-1]
w0 = sp.sqrt(2) - 1
P0 = [sp.expand(z.subs(T, w0)) for z in P]
qv, rv = 2 - sp.sqrt(3), sp.Integer(1)
for wt, lb in [(5, (0, 4)), (6, (0, 3))]:
    Q0 = dict(X.labellings(P0))[lb]
    Zs = [sp.expand(z.subs({q: qv, r: rv})) for z in X.squeezeS(Q0)]
    Z = [mp.mpc(sp.N(sp.re(z), 50), sp.N(sp.im(z), 50)) for z in Zs]
    if sum(mp.im(mp.conj(Z[i]) * Z[(i+1) % 5]) for i in range(5)) < 0: Z = [mp.conj(z) for z in Z]
    ang = [360 - (lambda a: a if a > 0 else a + 360)(mp.degrees(mp.arg((Z[(i+1)%5]-Z[i]) / (Z[(i-1)%5]-Z[i])))) for i in range(5)]
    side = [abs(Z[(i+1)%5]-Z[i]) for i in range(5)]
    print(f'type {wt} labelling {lb}: exact q = 2 - sqrt3, r = 1; true residual {X.mp_fmt(X.true_check(wt, Zs))}')
    print('   interior angles:', [mp.nstr(a, 12) for a in ang], 'sum', mp.nstr(sum(ang), 8), '| sides:', [mp.nstr(s_, 12) for s_ in side])
    par = [(i, j) for i in range(5) for j in range(i+1, 5) if abs(mp.im(mp.conj(Z[(i+1)%5]-Z[i]) * (Z[(j+1)%5]-Z[j]))) < 1e-40]
    print('   parallel side pairs:', par)
    best = None
    for st in range(5):
        for dr in (1, -1):
            ix = [(st + dr*k) % 5 for k in range(5)]
            A, B, C, D, E = [ang[i] for i in ix]; L = lambda i, j: abs(Z[i]-Z[j])
            a, b, c, d, e = L(ix[4], ix[0]), L(ix[0], ix[1]), L(ix[1], ix[2]), L(ix[2], ix[3]), L(ix[3], ix[4])
            res = max(abs(a-b), abs(d-e), abs(A-60), abs(D-120)) if wt == 5 else max(abs(a-d), abs(a-e), abs(b-c), abs(B+D-180), abs(2*B-E))
            if best is None or res < best[0]: best = (res, [mp.nstr(t, 10) for t in (A, B, C, D, E)], [mp.nstr(t, 10) for t in (a, b, c, d, e)])
    print(f'   Rao type {wt} from the definition: residual {mp.nstr(best[0], 5)}  A..E {best[1]}  a..e {best[2]}')
