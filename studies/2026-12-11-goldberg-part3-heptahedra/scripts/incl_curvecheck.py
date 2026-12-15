"""True-condition check of a type-2 tilt curve at an isolated family member: family F, labelling (m, k), T0 = the real root of
minpoly nearest to the given value. The shared factor g of the two type-2 polynomials over Q(T0) is found exactly; a real point with
r > q^2 on g is located at 60 digits; the TRUE type-2 conditions (lengths, angles) are evaluated there. Usage:
incl_curvecheck.py FAM m,k T0approx 'minpoly in T'"""
import sys
import sympy as sp
import incl_exact as X, incl_family as Fm
q, r, T = X.q, X.r, Fm.T
fam = Fm.FAM[int(sys.argv[1])][0]; lb = tuple(map(int, sys.argv[2].split(','))); tap = float(sys.argv[3]); m = sp.sympify(sys.argv[4], locals={'T': T})
k0 = min(range(sp.degree(m, T)), key=lambda i: abs(float(sp.CRootOf(m, i)) - tap) if sp.CRootOf(m, i).is_real else 9e9)
al = sp.CRootOf(m, k0); K = sp.QQ.algebraic_field(al)
P = fam(T)                                            # orientation exactly as incl_t2crit.py, so labellings match its log
FAMNO = int(sys.argv[1])
INTS = [(sp.Integer(0), sp.Integer(1))] if FAMNO == 8 else Fm.convex_intervals(fam)
tmid = INTS[0][0] + 1 if INTS[0][1] is None else (INTS[0][1] - 1 if INTS[0][0] is None else (INTS[0][0] + INTS[0][1]) / 2)
tmid = sp.nsimplify(float(tmid), rational=True, tolerance=1e-3)
if not (sp.factor(sum(sp.im(sp.conjugate(P[i]) * P[(i+1) % 5]) for i in range(5))).subs(T, tmid) > 0): P = P[::-1]
Q = dict(X.labellings(P))[lb]
Q0 = [sp.N(sp.expand(z).subs(T, sp.N(al, 80)), 75) for z in Q]      # the member at 75 digits (exact work below is over K)
WT = int(sys.argv[5]) if len(sys.argv) > 5 else 2
from incl_toK import toK
from sympy.polys.rings import ring as _ring
Rq, *_ = _ring('q,r', K)
Fk = [toK(f, T, m, K, (q, r)) for f in X.polys(WT, X.squeezeS(Q))]
Fk = [Rq.from_dict(dict(f.as_dict(native=True))) for f in Fk if not f.is_zero]
gk = Fk[0]
for f in Fk[1:]: gk = gk.gcd(f)
g = sp.Poly.from_dict(dict(gk.items()), q, r, domain=K)
par = any(abs(sp.im(sp.conjugate(Q0[(i+1) % 5] - Q0[i]) * (Q0[(j+1) % 5] - Q0[j]))) < 1e-50 for i in range(5) for j in range(i+1, 5))
print(f'7-{sys.argv[1]} {lb} T0 = {sp.N(al, 15)}: shared factor total degree {g.total_degree()}; f1 divisible: {(Fk[0].rem(gk) == 0)}; member parallel sides: {par}')
Zc = [complex(sp.N(z, 30)) for z in Q0]
sides = [abs(Zc[4]-Zc[0]), abs(Zc[0]-Zc[1]), abs(Zc[1]-Zc[2]), abs(Zc[2]-Zc[3]), abs(Zc[3]-Zc[4])]
print('   shared factor:', str(g.as_expr())[:200])
if sp.Poly(g.as_expr(), r).degree() == 0 and g.total_degree() == 1:   # a line q = q0: take r well above q0^2
    q0 = sp.solve(g.as_expr(), q)[0]; print('   line q =', sp.N(q0, 15))
print('   untilted sides a..e:', [round(x, 6) for x in sides])
best = None
for qq in [sp.Rational(j, 20) for j in range(-80, 81)]:
    try: zs = sp.Poly(sp.N(g.as_expr().subs(q, qq), 70), r).nroots(n=60, maxsteps=400)
    except Exception: continue
    for z in zs:
        if abs(sp.im(z)) < 1e-45 and sp.re(z) - qq**2 > 0:
            gap = sp.re(z) - qq**2
            if best is None or gap > best[2]: best = (qq, sp.re(z), gap)
if best is None and sp.Poly(g.as_expr(), r).degree() == 0 and g.total_degree() == 1:
    q0 = sp.solve(g.as_expr(), q)[0]
    if sp.im(sp.N(q0, 30)) == 0: best = (sp.re(sp.N(q0, 60)), sp.re(sp.N(q0, 60))**2 + sp.Rational(1, 2), sp.Rational(1, 2))
if best is None: print('   no real point with r > q^2 found on the shared factor'); sys.exit()
qq, rr, gap = best
Zt = [sp.N(z.subs({q: qq, r: rr}), 60) for z in X.squeezeS(Q0)]
ar = sum(sp.im(sp.conjugate(Zt[i]) * Zt[(i+1) % 5]) for i in range(5))
if ar < 0: Zt = [sp.conjugate(z) for z in Zt]          # clockwise: reflect (lengths, angles and labels kept) so angles are interior
print('   orientation of the tilted pentagon:', 'counterclockwise' if ar > 0 else 'clockwise, reflected for the check')
res = X.true_check(WT, Zt)
print(f'   point q = {qq}, r = {sp.N(rr, 15)} (r - q^2 = {sp.N(gap, 6)}): true type-{WT} residual {X.mp_fmt(res)}')
