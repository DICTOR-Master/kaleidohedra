"""Inclined 7-II off the glide axes, stage 2f survey (floating point, not a proof): for each labelling with an OTHER factor f of Phi
(incl_7II_stage2f.py), 3 000 000 random (b1, b2, l), f solved for a2: how many real roots, how many convex, how many convex with Sg < 0.
Shows that each zero set crosses the convex region in a set of full dimension three and that Sg < 0 there (the corollary; the few
"sign +" cases are rounding at |Sg| ~ 1e-17). Exact members: incl_7II_stage2f_members.py. With Claude (Anthropic)."""
import sys, itertools, numpy as np, sympy as sp
import incl_exact as X
from incl_7II_stage2 import raw2, labq, a2, b1, b2, l
from incl_7II_stage2f import structure, region, key, PAR
P = raw2(a2, b1, b2, l); tri, par = region(P)
TRI = {key(f) for d in tri.values() for f, _ in sp.factor_list(d)[1]}; PARF = {key(f) for d in par.values() for f, _ in sp.factor_list(d)[1]}
triL = [sp.lambdify(PAR, d, 'numpy') for d in tri.values()]; parL = [sp.lambdify(PAR, d, 'numpy') for d in par.values()]
rng = np.random.default_rng(1); n = 3_000_000
for lab in [(0,0),(0,2),(0,3),(0,4),(1,0),(1,1),(1,2)]:
    Q = labq(P, lab); u, v, W, Phi, Sg, duv = structure(Q)
    f = [g for g, _ in sp.factor_list(Phi)[1] if key(g) not in TRI and key(g) not in PARF][0]
    c = sp.Poly(f, a2).all_coeffs(); cl = [sp.lambdify([b1, b2, l], x, 'numpy') for x in c]; SgL = sp.lambdify(PAR, Sg, 'numpy')
    B1 = np.tan(rng.uniform(-1.5, 1.5, n)); B2 = np.tan(rng.uniform(-1.5, 1.5, n)); L = rng.uniform(0, 1, n)
    cs = [np.broadcast_to(g(B1, B2, L), (n,)).astype(float) for g in cl]
    roots = []
    if len(cs) == 2: roots = [-cs[1]/cs[0]]
    else:
        D = cs[1]**2 - 4*cs[0]*cs[2]; ok = D >= 0; sq = np.sqrt(np.where(ok, D, np.nan))
        roots = [(-cs[1] + sq)/(2*cs[0]), (-cs[1] - sq)/(2*cs[0])]
    tot = conv = good = 0; ex = None
    for A2 in roots:
        fin = np.isfinite(A2); tot += fin.sum()
        with np.errstate(all='ignore'):
            cv = fin & np.all([g(A2, B1, B2, L) > 0 for g in triL], axis=0)
            sg = SgL(A2, B1, B2, L)
        conv += cv.sum(); gd = cv & (sg < 0); good += gd.sum()
        if gd.any() and ex is None: i = np.argmax(gd); ex = (A2[i], B1[i], B2[i], L[i])
        if cv.any() and not gd.any(): j = np.argmax(cv); print('   convex but sign + e.g.', (A2[j], B1[j], B2[j], L[j]), sg[j])
    print(lab, 'real roots', tot, 'convex', conv, 'convex & Sg<0', good, ex, flush=True)
