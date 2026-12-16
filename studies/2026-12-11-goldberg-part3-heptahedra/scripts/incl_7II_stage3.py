"""Inclined 7-II off the glide axes, stage 3 (PLAN-inclined-7II-off-axis.md): targets 10-15 with the four parameters (a2, b1, b2, l) of
the type-2 normal form symbolic. For one target T and labelling: the conditions F_i of SP (incl_exact.polys; type 15 necessary
conditions as incl_cad2_types), exact over Z with python-flint; R_0j = Res_q(F_0, F_j) made squarefree with factors in r alone dropped
only if they have no root r > 0 (reported); E = Res_r(R_01, R_02) in Z[a2, b1, b2, l], factored. A member with an admissible lean lies on
the zero set of E (or of a shared factor, reported). Output: the factors of E with degrees, for the convex-region test (stage 3b).
With Claude (Anthropic). Usage: incl_7II_stage3.py T LAB(m,k)"""
import sys, time, sympy as sp, flint
import incl_exact as X
from incl_7II_stage2 import raw2, labq, a2, b1, b2, l
q, r = X.q, X.r
T = int(sys.argv[1]); lab = tuple(int(x) for x in sys.argv[2].split(',')); t0 = time.time()
Q = labq(raw2(a2, b1, b2, l), lab); QQ = X.squeezeS(Q)
if T != 15: F = X.polys(T, QQ)
else:
    sd = [QQ[4]-QQ[0], QQ[0]-QQ[1], QQ[1]-QQ[2], QQ[2]-QQ[3], QQ[3]-QQ[4]]
    L2 = [sp.expand(sp.re(v)**2 + sp.im(v)**2) for v in sd]
    F = [L2[0]-L2[2], L2[0]-L2[4], L2[1]-4*L2[0], sp.re(sp.expand((QQ[3]-QQ[4]) * sp.conjugate(QQ[0]-QQ[4])))]
F = [sp.expand(f) for f in F if sp.expand(f) != 0]
V = ('q', 'r', 'a2', 'b1', 'b2', 'l'); ctx = flint.fmpz_mpoly_ctx.get(V, 'lex'); SY = [q, r, a2, b1, b2, l]
def conv(f):
    f = sp.together(f).as_numer_denom()[0]; P = sp.Poly(sp.expand(f), *SY)
    return ctx.from_dict({tuple(int(e) for e in m): int(c) for m, c in zip(P.monoms(), P.coeffs())})
G = [conv(f) for f in F]
print(f'type {T} lab {lab}: {len(G)} conditions, degrees {[g.degrees() for g in G]}', flush=True)
def clean(R, nm):
    keep = ctx.from_dict({(0,)*6: 1}); drop = []
    for h, e in R.factor()[1]:
        dg = h.degrees()
        if dg[1] > 0 and sum(dg[2:]) == 0:      # in r alone: drop if no root r > 0 (checked exactly)
            hs = sp.Poly(sp.sympify(str(h).replace('^', '**'), locals={'r': r}), r)
            if not [x for x in hs.real_roots() if x > 0]: drop.append(str(h)); continue
        keep *= h
    print(f'  {nm}: {len(R)} terms -> squarefree kept degrees {keep.degrees()}; dropped (no root r > 0): {drop}', flush=True)
    return keep
if len(G) < 3: print('  fewer than three conditions'); sys.exit()
g01 = G[0].gcd(G[1])
if g01.degrees()[0] > 0 or g01.degrees()[1] > 0: print(f'  F0, F1 share {g01}', flush=True)
A = [clean(G[0].resultant(G[j], 'q'), f'R_0{j}') for j in (1, 2)]
if A[0] == 0 or A[1] == 0: print('  a resultant vanishes (CHECK)'); sys.exit()
E = A[0].resultant(A[1], 'r'); print(f'  E: {len(E)} terms, degrees {E.degrees()} ({time.time()-t0:.0f} s)', flush=True)
if E == 0: print('  E = 0: R_01, R_02 share a factor (CHECK)', flush=True); print(f'  shared: {A[0].gcd(A[1])}'); sys.exit()
c, fl = E.factor()
for h, e in fl: print(f'  E factor^{e}: {len(h)} terms, degrees {h.degrees()}' + (f' = {h}' if len(h) < 30 else ''), flush=True)
with open(f's3_{T}_{lab[0]},{lab[1]}.factors', 'w') as fo:
    for h, e in fl: fo.write(f'{e} {h}\n')
print(f'FINAL ok (type {T} lab {lab}, {time.time()-t0:.0f} s)')
