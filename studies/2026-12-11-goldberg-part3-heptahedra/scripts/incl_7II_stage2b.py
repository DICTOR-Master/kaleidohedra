"""Inclined 7-II off the glide axes, stage 2b (PLAN-inclined-7II-off-axis.md): target type 2 with the four parameters (a2, b1, b2, l)
symbolic, exact over Z with python-flint. For one labelling: the two type-2 conditions F1, F2 of SP (incl_exact.polys, sympy, then
converted), R = Res_q(F1, F2) in Z[a2, b1, b2, l, r], factored; each factor's degree in r; for degree <= 2 in r, the discriminant (or root)
factored, with the total degrees. This tells whether the real points with q != 0 seen nowhere in the sweep are excluded by a sign
(discriminant negative on the convex region) - stage 2b's proof is then a sign certificate for those factors.
With Claude (Anthropic). Usage: incl_7II_stage2b.py LAB(m,k)"""
import sys, time, sympy as sp, flint
import incl_exact as X
from incl_7II_stage2 import raw2, labq, a2, b1, b2, l
q, r = X.q, X.r
lab = tuple(int(x) for x in sys.argv[1].split(',')); t0 = time.time()
Q = labq(raw2(a2, b1, b2, l), lab)
F = [sp.expand(f) for f in X.polys(2, X.squeezeS(Q)) if sp.expand(f) != 0]
V = ('q', 'r', 'a2', 'b1', 'b2', 'l'); ctx = flint.fmpz_mpoly_ctx.get(V, 'lex'); SY = [q, r, a2, b1, b2, l]
def conv(f):
    P = sp.Poly(f, *SY); den = sp.ilcm(*[sp.fraction(c)[1] for c in P.coeffs()]) if P.coeffs() else 1
    P = sp.Poly(sp.expand(f * den), *SY)
    return ctx.from_dict({tuple(int(e) for e in m): int(c) for m, c in zip(P.monoms(), P.coeffs())})
G = [conv(f) for f in F]
print(f'lab {lab}: {len(G)} conditions, degrees {[g.degrees() for g in G]} ({time.time()-t0:.0f} s)', flush=True)
Rq = G[0].resultant(G[1], 'q'); print(f'  Res_q: {len(Rq)} terms, degrees {Rq.degrees()} ({time.time()-t0:.0f} s)', flush=True)
c, fac = Rq.factor()
for h, e in fac:
    dg = h.degrees(); dr = dg[1]
    line = f'  factor^{e}: {len(h)} terms, degrees (q,r,a2,b1,b2,l) {dg}'
    if dr == 2:
        D = h.discriminant('r'); cD, fD = D.factor()
        line += f'; discriminant: sign {cD}, factors {[(len(g), g.degrees(), k) for g, k in fD]}'
        if len(D) < 60: line += f' = {D}'
    elif dr <= 1 and len(h) < 40: line += f' = {h}'
    print(line, flush=True)
print(f'FINAL ok (lab {lab}, {time.time()-t0:.0f} s)')
