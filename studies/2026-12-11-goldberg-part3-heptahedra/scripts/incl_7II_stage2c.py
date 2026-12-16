"""Inclined 7-II off the glide axes, stage 2c: for one labelling, every factor of R = Res_q(F1, F2) (stage 2b) that is linear in r:
r = r0(a2, b1, b2, l); then the common roots q of F1, F2 at r = r0 over the function field Q(a2, b1, b2, l) (gcd in q), and for each
linear q = q0: q0 and r0 - q0^2, factored. If F1 and F2 share a factor (Res = 0), it is split off first and reported. Quadratic factors:
their discriminant (stage 2b) is -(positive constant) x (square), so real r only where a square factor vanishes: reported for stage 2d.
With Claude (Anthropic). Usage: incl_7II_stage2c.py LAB(m,k)"""
import sys, time, sympy as sp
import incl_exact as X
from incl_7II_stage2 import raw2, labq, a2, b1, b2, l
q, r = X.q, X.r
lab = tuple(int(x) for x in sys.argv[1].split(',')); t0 = time.time()
Q = labq(raw2(a2, b1, b2, l), lab)
F = [sp.expand(f) for f in X.polys(2, X.squeezeS(Q)) if sp.expand(f) != 0]
g = sp.gcd(F[0], F[1])
if g.has(q) or g.has(r): print(f'lab {lab}: shared factor {sp.factor(g)}', flush=True); F = [sp.cancel(f / g) for f in F]
import flint
V = ('q', 'r', 'a2', 'b1', 'b2', 'l'); ctx = flint.fmpz_mpoly_ctx.get(V, 'lex'); SY = [q, r, a2, b1, b2, l]
def conv(f):
    f = sp.together(f).as_numer_denom()[0]; P = sp.Poly(sp.expand(f), *SY)
    return ctx.from_dict({tuple(int(e) for e in m): int(c) for m, c in zip(P.monoms(), P.coeffs())})
loc = dict(zip(V, SY))
Rf = conv(F[0]).resultant(conv(F[1]), 'q'); fac = Rf.factor()[1]
print(f'lab {lab}: Res_q has {len(Rf)} terms, {len(fac)} factors', flush=True)
FL = [(sp.sympify(str(h).replace('^', '**'), locals=loc), e) for h, e in fac]
for h, e in FL:
    if not h.has(r): continue
    dr = sp.degree(h, r)
    if dr == 1:
        r0 = sp.factor(sp.solve(h, r)[0])
        G = sp.gcd(sp.together(F[0].subs(r, r0)).as_numer_denom()[0], sp.together(F[1].subs(r, r0)).as_numer_denom()[0])
        out = f'  r = {r0}\n    common in q: {sp.factor(G)} (degree {sp.degree(G, q)})'
        if sp.degree(G, q) == 1:
            q0 = sp.factor(sp.solve(G, q)[0]); out += f'\n    q = {q0}\n    r - q^2 = {sp.factor(sp.together(r0 - q0**2))}'
        print(out, flush=True)
    else:
        print(f'  factor of degree {dr} in r (see stage 2b discriminant)', flush=True)
print(f'FINAL ok (lab {lab}, {time.time()-t0:.0f} s)')
