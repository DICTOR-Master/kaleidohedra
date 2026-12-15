"""Whole-family test for target types with >= 3 conditions (3..15): eliminate q and r by resultants. For each labelling:
H = gcd over pairs of Res_r(Res_q(f_i, f_j), Res_q(f_i, f_k)) (polynomials in T alone); only the real roots of H in (0, 1) can admit
a squeeze of the target type. Each such T0 is then tested exactly over Q(T0) (Groebner in s, q, r with s*(r - q^2) = 1).
Usage: incl_famfast.py TARGET [TARGET...]"""
import sys, time, itertools
import sympy as sp
import incl_exact as X, incl_family as Fm
q, r, s, T = X.q, X.r, X.s, Fm.T
FAMNO = int(sys.argv[sys.argv.index('--fam') + 1]) if '--fam' in sys.argv else 8
fam = Fm.FAM[FAMNO][0]; P = fam(T)
INTS = [(sp.Integer(0), sp.Integer(1))] if FAMNO == 8 else Fm.convex_intervals(fam)
print('family 7-', FAMNO, 'convex T-intervals:', [(None if a is None else round(float(a), 6), None if b is None else round(float(b), 6)) for a, b in INTS], flush=True)
def strip(f):
    f = sp.expand(f)
    while f != 0 and sp.expand(f.subs(r, q**2)) == 0: f = sp.quo(f, r - q**2, r)
    return f
def roots01(H):
    out = set()
    for g, _ in sp.factor_list(H)[1]:
        if g.has(T):
            for x in sp.Poly(g, T).real_roots():
                if any((a is None or x > a) and (b is None or x < b) for a, b in INTS): out.add(x)
    return sorted(out, key=float)
t0 = time.time()
for wt in [int(a) for i, a in enumerate(sys.argv[1:]) if a.isdigit() and sys.argv[i] != '--fam']:
    for lb, Q in X.labellings(P):
        if wt == 15:                                      # necessary conditions only: a = c, a = e, b = 2a, E = 90 deg (Re w_E = 0)
            Ap = [Q[4]-Q[0], Q[0]-Q[1], Q[1]-Q[2], Q[2]-Q[3], Q[3]-Q[4]]
            QQ = X.squeezeS(Q); sd = [QQ[4]-QQ[0], QQ[0]-QQ[1], QQ[1]-QQ[2], QQ[2]-QQ[3], QQ[3]-QQ[4]]
            L2 = [sp.expand(sp.re(v)**2 + sp.im(v)**2) for v in sd]
            wE = sp.expand((QQ[3]-QQ[4]) * sp.conjugate(QQ[0]-QQ[4]))
            F = [g for g in (strip(f) for f in [L2[0]-L2[2], L2[0]-L2[4], L2[1]-4*L2[0], sp.re(wE)]) if g != 0]
        else:
          F = sorted([g for g in (strip(f) for f in X.polys(wt, X.squeezeS(Q))) if g != 0], key=lambda g: sp.Poly(g, q, r, T).total_degree())
        H = None; shared = set()
        pairs = list(itertools.combinations(range(len(F)), 2))
        R1 = {}
        for i, j in pairs:
            R1[(i, j)] = sp.resultant(F[i], F[j], q)
            if sum(1 for k in R1 if R1[k] != 0) >= 3: break
        if '-v' in sys.argv: print('   ', lb, 'zero q-resultants:', [k for k in R1 if R1[k] == 0], 'gcds:', [(i, j, str(sp.factor(sp.gcd(F[i], F[j])))[:80]) for i, j in pairs if R1[(i, j)] == 0], flush=True)
        keys = [k for k in R1 if R1[k] != 0]
        for a, b in itertools.combinations(keys, 2):
            g = sp.gcd(R1[a], R1[b])
            if sp.Poly(g, r, T).degree(r) > 0:
                for ph, _ in sp.factor_list(g)[1]:
                    if ph.has(r) and sp.expand(ph - (r + 1)) != 0 and sp.expand(ph + (r + 1)) != 0: shared.add(sp.expand(ph))
            A_, B_ = (sp.quo(R1[a], g, r, T), sp.quo(R1[b], g, r, T)) if sp.Poly(g, r, T).degree(r) > 0 else (R1[a], R1[b])
            h = sp.resultant(A_, B_, r)
            if h != 0:
                h = sp.Poly(h, T).as_expr()
                H = h if H is None else sp.gcd(H, h)
            if H is not None and not sp.Poly(H, T).free_symbols - {T} and sp.Poly(H, T).degree() <= 0: break
        for ph in shared:                                 # a factor shared by two resultants: a possible family; test it exactly
            # eliminate r with phi, then q, by resultants: a polynomial in T alone, or zero (a family for every T)
            E2 = [x for x in (sp.resultant(f, ph, r) for f in F) if x != 0]
            el = []
            for u, v in itertools.combinations(E2, 2):
                gg = sp.gcd(u, v)
                u2, v2 = (sp.quo(u, gg, q, T), sp.quo(v, gg, q, T)) if sp.Poly(gg, q, T).degree(q) > 0 else (u, v)
                h = sp.resultant(u2, v2, q)
                if h != 0: el = [h]; break
            if False: tag = 'none'
            elif el:
                cs = roots01(el[0]); tag = f'finite T {[round(float(x), 6) for x in cs]}'
                for x in cs:
                    m = sp.minimal_polynomial(x, T); k0 = [i for i, z in enumerate(sp.Poly(m, T).real_roots()) if z == x][0]
                    al = sp.CRootOf(m, k0) if sp.degree(m, T) > 1 else x
                    dom = dict(domain=sp.QQ.algebraic_field(al)) if sp.degree(m, T) > 1 else {}
                    G2 = sp.groebner([sp.expand(f.subs(T, al)) for f in F] + [s*(r - q**2) - 1], s, q, r, order='lex', **dom)
                    tag += f' [{round(float(x), 6)}: ' + ('none' if G2.exprs == [1] else ('finite' if G2.is_zero_dimensional else 'curve')) + ']'
            else:
                ident = all(sp.expand(f.subs({q: 0, r: 1})) == 0 for f in F) and sp.expand(ph.subs(r, 1)) == 0
                tag = 'FOR EVERY T' + (' (the untilted member: q = 0, r = 1)' if ident else '')
            print(f'  type {wt} {lb}: shared factor {str(sp.factor(ph))[:80]}: {tag}', flush=True)
        if H is None: print(f'  type {wt} {lb}: no nonzero eliminant: OPEN', flush=True); continue
        cand = roots01(H)
        verdict = []
        for x in cand:
            m = sp.minimal_polynomial(x, T); k0 = [i for i, z in enumerate(sp.Poly(m, T).real_roots()) if z == x][0]
            al = sp.CRootOf(m, k0) if sp.degree(m, T) > 1 else x
            dom = dict(domain=sp.QQ.algebraic_field(al)) if sp.degree(m, T) > 1 else {}
            G = sp.groebner([sp.expand(f.subs(T, al)) for f in F] + [s*(r - q**2) - 1], s, q, r, order='lex', **dom)
            verdict.append((round(float(x), 6), 'none' if G.exprs == [1] else ('finite' if G.is_zero_dimensional else 'curve')))
        if cand: print(f'  type {wt} {lb}: candidate T {verdict}', flush=True)
    print(f'target type {wt} done ({time.time()-t0:.0f} s)', flush=True)
