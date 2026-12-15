"""Whole-family test for target types with >= 3 conditions (3..15): eliminate q and r by resultants. For each labelling:
H = gcd over pairs of Res_r(Res_q(f_i, f_j), Res_q(f_i, f_k)) (polynomials in T alone); only the real roots of H in (0, 1) can admit
a squeeze of the target type. Each such T0 is then tested exactly over Q(T0) (Groebner in s, q, r with s*(r - q^2) = 1).
Usage: incl_famfast.py TARGET [TARGET...]"""
import sys, time, itertools
import sympy as sp
import incl_exact as X, incl_family as Fm
q, r, s, T = X.q, X.r, X.s, Fm.T
P = Fm.fam8(T)
if not (sp.factor(sum(sp.im(sp.conjugate(P[i]) * P[(i+1) % 5]) for i in range(5))).subs(T, sp.Rational(1, 2)) > 0): P = P[::-1]
def strip(f):
    f = sp.expand(f)
    while f != 0 and sp.expand(f.subs(r, q**2)) == 0: f = sp.quo(f, r - q**2, r)
    return f
def roots01(H):
    out = set()
    for g, _ in sp.factor_list(H)[1]:
        if g.has(T):
            for x in sp.Poly(g, T).real_roots():
                if 0 < x < 1: out.add(x)
    return sorted(out, key=float)
t0 = time.time()
for wt in [int(a) for a in sys.argv[1:] if a.isdigit()]:
    for lb, Q in X.labellings(P):
        F = [g for g in (strip(f) for f in X.polys(wt, X.squeezeS(Q))) if g != 0]
        H = None
        pairs = list(itertools.combinations(range(len(F)), 2))
        R1 = {}
        for i, j in pairs:
            R1[(i, j)] = sp.resultant(F[i], F[j], q)
        if '-v' in sys.argv: print('   ', lb, 'zero q-resultants:', [k for k in R1 if R1[k] == 0], 'gcds:', [(i, j, str(sp.factor(sp.gcd(F[i], F[j])))[:80]) for i, j in pairs if R1[(i, j)] == 0], flush=True)
        keys = [k for k in R1 if R1[k] != 0]
        for a, b in itertools.combinations(keys, 2):
            g = sp.gcd(R1[a], R1[b])
            if '-v' in sys.argv and sp.Poly(g, r, T).degree(r) > 0: print('      gcd of', a, b, 'in r:', str(sp.factor(g))[:200], flush=True)
            A_, B_ = (sp.quo(R1[a], g, r, T), sp.quo(R1[b], g, r, T)) if sp.Poly(g, r, T).degree(r) > 0 else (R1[a], R1[b])
            h = sp.resultant(A_, B_, r)
            if h != 0:
                h = sp.Poly(h, T).as_expr()
                H = h if H is None else sp.gcd(H, h)
            if H is not None and not sp.Poly(H, T).free_symbols - {T} and sp.Poly(H, T).degree() <= 0: break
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
