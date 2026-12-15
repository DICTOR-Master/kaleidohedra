import sys; sys.path.insert(0, '/tmp/hnet')
import sympy as sp, mpmath as mp
import incl_exact as X, incl_family as Fm
q, r, T = X.q, X.r, Fm.T
mp.mp.dps = 50
m = T**6 + 11*T**4 + 35*T**2 - 39
T0 = [z for z in sp.Poly(m, T).real_roots() if z > 0][0]
P = Fm.fam8(T)
if not (sp.factor(sum(sp.im(sp.conjugate(P[i]) * P[(i+1) % 5]) for i in range(5))).subs(T, sp.Rational(1, 2)) > 0): P = P[::-1]
Q = dict(X.labellings(P))[(0, 2)]
Q0 = [sp.expand(z.subs(T, T0)) for z in Q]
print('T0 =', sp.N(T0, 20), ' member has parallel sides:', X.parallel_sides(Q0))
Z = [complex(sp.N(z, 30)) for z in Q0]
import cmath
ang = [cmath.phase((Z[i-1]-Z[i])/(Z[(i+1)%5]-Z[i])) % (2*cmath.pi) for i in range(5)]
print('angles deg A..E:', [round(a*180/cmath.pi, 6) for a in ang], ' B+D =', round((ang[1]+ang[3])*180/cmath.pi, 9))
sides = [abs(Z[4]-Z[0]), abs(Z[0]-Z[1]), abs(Z[1]-Z[2]), abs(Z[2]-Z[3]), abs(Z[3]-Z[4])]
print('sides a..e:', [round(x, 9) for x in sides])
# a point of the curve: q = -3, solve the two conditions for r at high precision
F = [sp.expand(f.subs(T, T0)) for f in X.polys(2, X.squeezeS(Q))]
G0 = sp.gcd(sp.Poly(F[0], q, r, domain=sp.QQ.algebraic_field(T0)), sp.Poly(F[1], q, r, domain=sp.QQ.algebraic_field(T0)))
print('common factor equals f1 up to a constant:', sp.simplify(sp.Poly(F[0], q, r, domain=sp.QQ.algebraic_field(T0)).rem(G0).as_expr()) == 0 if hasattr(sp.Poly,'rem') else '?', ' deg f1', sp.Poly(F[0], q, r).total_degree())
for qq in (sp.Integer(-3), sp.Rational(1, 2), sp.Integer(2)):
    pr = sp.Poly(sp.N(G0.as_expr().subs(q, qq), 60), r)
    for rr in pr.nroots(n=50):
        if abs(sp.im(rr)) > 1e-40 or not (sp.re(rr) > qq**2): continue
        rr = sp.re(rr)
        Qc = [sp.N(z.subs({q: qq, r: rr}), 50) for z in X.squeezeS(Q0)]
        print(f'q = {qq}: r = {sp.N(rr, 15)}, r - q^2 = {sp.N(rr - qq**2, 6)}, true type-2 residual {X.mp_fmt(X.true_check(2, Qc))}')
