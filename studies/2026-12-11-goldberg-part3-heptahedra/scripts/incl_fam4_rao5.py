import sys; sys.argv = ['x', '4']
import sympy as sp, mpmath as mp, incl_exact as X, incl_cad2 as C
mp.mp.dps = 50
q, r, s = X.q, X.r, X.s
mem = {C.b1: sp.Rational(6, 13), C.b2: sp.Rational(-4, 13)}
Q = [sp.expand(z.subs(mem)) for z in dict(C.labs)[(0, 0)]]
F = [f for f in (sp.expand(g) for g in X.polys(5, X.squeezeS(Q))) if f != 0]
G = sp.groebner(F + [s*(r - q**2) - 1], s, q, r, order='lex')
print([sp.factor(g) for g in G.exprs if not g.has(s)])
rr = [x for x in sp.Poly([g for g in G.exprs if g.free_symbols == {r}][0], r).real_roots() if abs(float(x) - 0.603415) < 1e-4][0]
qg = [g for g in G.exprs if g.has(q) and not g.has(s)][0]
qq = [x for x in sp.Poly(qg.subs(r, rr), q).nroots(n=50) if abs(complex(x) - 0.0826219) < 1e-4][0]
print('r minpoly', sp.minimal_polynomial(rr, sp.Symbol('x')), sp.N(rr, 30), 'q', sp.N(qq, 30))
P = [complex(sp.N(z, 50)) for z in [0, sp.Rational(6, 13) - sp.Rational(4, 13)*sp.I, 1, sp.Rational(9, 13) + sp.Rational(7, 13)*sp.I, sp.Rational(4, 13) + sp.Rational(6, 13)*sp.I]]
qv, rv = mp.mpf(str(sp.N(qq, 50))), mp.mpf(str(sp.N(rr, 50)))
Z = [mp.mpc(mp.mpf(z.real) + qv*mp.mpf(z.imag), qv*mp.mpf(z.real) + rv*mp.mpf(z.imag)) for z in P]
if sum(mp.im(mp.conj(Z[i]) * Z[(i+1) % 5]) for i in range(5)) < 0: Z = [mp.conj(z) for z in Z]
ang = [mp.degrees(mp.pi - mp.arg((Z[(i+1) % 5] - Z[i]) / (Z[i] - Z[i-1]))) for i in range(5)]
side = [abs(Z[(i+1) % 5] - Z[i]) for i in range(5)]
print('corners', [mp.nstr(a, 12) for a in ang]); print('sides', [mp.nstr(x, 12) for x in side]); print('adjacent sums', [mp.nstr(ang[i] + ang[(i+1) % 5], 8) for i in range(5)])
