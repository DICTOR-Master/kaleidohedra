"""Whole-family test for target types with >= 3 conditions (3..15): eliminate q and r by resultants. For each labelling:
H = gcd over pairs of Res_r(Res_q(f_i, f_j), Res_q(f_i, f_k)) (polynomials in T alone); only the real roots of H in (0, 1) can admit
a squeeze of the target type. Each such T0 is then tested exactly over Q(T0) (Groebner in s, q, r with s*(r - q^2) = 1).
Usage: incl_famfast.py TARGET [TARGET...]"""
import sys, os, time, itertools
import sympy as sp
import incl_exact as X, incl_family as Fm
from incl_toK import toK, GB
q, r, s, T = X.q, X.r, X.s, Fm.T
FAMNO = int(sys.argv[sys.argv.index('--fam') + 1]) if '--fam' in sys.argv else 8
fam = Fm.FAM[FAMNO][0]; P = fam(T)
INTS = [(sp.Integer(0), sp.Integer(1))] if FAMNO == 8 else Fm.convex_intervals(fam)
print('family 7-', FAMNO, 'convex T-intervals:', [(None if a is None else round(float(a), 6), None if b is None else round(float(b), 6)) for a, b in INTS], flush=True)
def strip(f):
    f = sp.expand(f)
    while f != 0 and sp.expand(f.subs(r, q**2)) == 0: f = sp.quo(f, r - q**2, r)
    return f
ID_R = {3: sp.sqrt(3), 51: sp.sqrt(3)}                                   # the untilted solid's (q, r): (0, 1), or (0, sqrt3) for the rational 7-III image
def resolve(G, al, Q, wt):
    """zero-dimensional lex basis G (s > q > r) at member al: every real solution with r > q^2, at 60 digits, with the TRUE conditions"""
    import mpmath as mpm
    rid = ID_R.get(FAMNO, 1)
    sub = lambda e: sp.N(sp.expand(e).subs(T, al), 70) if hasattr(al, 'is_number') else e
    gr = [g for g in G.exprs if not g.has(s) and not g.has(q)]
    if not gr: return 'unresolved'
    out = []
    for r0 in sp.Poly(sub(gr[0].as_expr()), r).nroots(n=60, maxsteps=500):
        if abs(sp.im(r0)) > 1e-40 or sp.re(r0) <= 0: continue
        r0 = sp.re(r0)
        gq = [sp.expand(sub(g.as_expr()).subs(r, r0)) for g in G.exprs if g.has(q) and not g.has(s)]
        gq = [g for g in gq if sp.Poly(g, q).degree() > 0]
        if not gq: continue
        g0 = min(gq, key=lambda g: sp.Poly(g, q).degree())
        for q0 in sp.Poly(g0, q).nroots(n=60, maxsteps=500):
            if abs(sp.im(q0)) > 1e-40: continue
            q0 = sp.re(q0)
            if any(abs(sp.N(g.subs(q, q0), 60)) > 1e-30 * (1 + max(abs(c) for c in sp.Poly(g, q).coeffs())) for g in gq): continue
            if r0 - q0**2 <= 0: continue
            if abs(q0) < 1e-40 and abs(r0 - sp.N(rid, 60)) < 1e-40: out.append('untilted'); continue
            Zt = [sp.N(sp.N(z.subs(T, al), 70).subs({q: q0, r: r0}), 60) for z in X.squeezeS(Q)]
            if sum(sp.im(sp.conjugate(Zt[i]) * Zt[(i+1) % 5]) for i in range(5)) < 0: Zt = [sp.conjugate(z) for z in Zt]
            res = X.true_check(wt, Zt)
            out.append(f'q={sp.N(q0, 8)} r={sp.N(r0, 8)} true residual {X.mp_fmt(res)}')
    return out if out else 'no admissible real solution'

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
        if os.environ.get('LABS') and lb not in [tuple(map(int, x.split(','))) for x in os.environ['LABS'].split(';')]: continue
        print(f'  type {wt} {lb}: start ({time.time()-t0:.0f} s)', flush=True)
        if wt == 15:                                      # necessary conditions only: a = c, a = e, b = 2a, E = 90 deg (Re w_E = 0)
            Ap = [Q[4]-Q[0], Q[0]-Q[1], Q[1]-Q[2], Q[2]-Q[3], Q[3]-Q[4]]
            QQ = X.squeezeS(Q); sd = [QQ[4]-QQ[0], QQ[0]-QQ[1], QQ[1]-QQ[2], QQ[2]-QQ[3], QQ[3]-QQ[4]]
            L2 = [sp.expand(sp.re(v)**2 + sp.im(v)**2) for v in sd]
            wE = sp.expand((QQ[3]-QQ[4]) * sp.conjugate(QQ[0]-QQ[4]))
            F = [g for g in (strip(f) for f in [L2[0]-L2[2], L2[0]-L2[4], L2[1]-4*L2[0], sp.re(wE)]) if g != 0]
        else:
          F = sorted([g for g in (strip(f) for f in X.polys(wt, X.squeezeS(Q))) if g != 0], key=lambda g: sp.Poly(g, q, r, T).total_degree())
        H = None; shared = set(); extraT = []
        pairs = list(itertools.combinations(range(len(F)), 2))
        R1 = {}
        for i, j in pairs:
            R1[(i, j)] = sp.resultant(F[i], F[j], q)
            if sum(1 for k in R1 if R1[k] != 0) >= 3: break
        if '-v' in sys.argv: print('   ', lb, 'zero q-resultants:', [k for k in R1 if R1[k] == 0], 'gcds:', [(i, j, str(sp.factor(sp.gcd(F[i], F[j])))[:80]) for i, j in pairs if R1[(i, j)] == 0], flush=True)
        keys = [k for k in R1 if R1[k] != 0]
        for a, b in itertools.combinations(keys, 2):
            g = sp.gcd(R1[a], R1[b])
            for ph, _ in sp.factor_list(g)[1]:            # 16 Dec GAP FIX: a factor in T alone vanishes both resultants: candidate members
                if ph.has(T) and not ph.has(r): extraT.append(sp.expand(ph))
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
                # 16 Dec GAP FIX: solutions inside the common factor gg were dropped; each factor of gg in q is tested against
                # the eliminated conditions it does not divide (a polynomial in T), and T-only factors are candidates themselves
                for fi, _ in sp.factor_list(gg)[1]:
                    if fi.has(q):
                        oth = [e for e in E2 if not sp.rem(e, fi, q).is_zero]
                        if not oth: print(f'  type {wt} {lb}: shared factor {str(sp.factor(ph))[:60]} and q-factor {str(fi)[:60]}: ALL conditions, FOR EVERY T (check)', flush=True); continue
                        hh = sp.resultant(fi, oth[0], q)
                        if hh != 0: h = sp.expand(h * hh) if h != 0 else hh
                    elif fi.has(T): h = sp.expand(h * fi) if h != 0 else fi
                if h != 0: el = [h]; break
            if False: tag = 'none'
            elif el:
                cs = roots01(el[0]); tag = f'finite T {[round(float(x), 6) for x in cs]}'
                for x in cs:
                    m = sp.minimal_polynomial(x, T); k0 = [i for i, z in enumerate(sp.Poly(m, T).real_roots()) if z == x][0]
                    al = sp.CRootOf(m, k0) if sp.degree(m, T) > 1 else x
                    dom = dict(domain=sp.QQ.algebraic_field(al)) if sp.degree(m, T) > 1 else {}
                    G2 = GB([toK(f, T, m, dom['domain'], (s, q, r)) for f in F] + [sp.Poly(s*(r - q**2) - 1, s, q, r, domain=dom['domain'])], (s, q, r), dom['domain']) if dom else sp.groebner([sp.expand(f.subs(T, al)) for f in F] + [s*(r - q**2) - 1], s, q, r, order='lex')
                    tag += f' [{round(float(x), 6)}: ' + ('none' if G2.exprs == [1] else (f'finite {resolve(G2, al, Q, wt)}' if G2.is_zero_dimensional else 'curve')) + ']'
            else:
                ident = all(sp.expand(f.subs({q: 0, r: 1})) == 0 for f in F) and sp.expand(ph.subs(r, 1)) == 0
                tag = 'FOR EVERY T' + (' (the untilted member: q = 0, r = 1)' if ident else '')
            print(f'  type {wt} {lb}: shared factor {str(sp.factor(ph))[:80]}: {tag}', flush=True)
        if H is None: print(f'  type {wt} {lb}: no nonzero eliminant: OPEN', flush=True); continue
        cand = sorted(set(roots01(H)) | set(x for ph in extraT for x in roots01(ph)), key=float)
        verdict = []
        for x in cand:
            m = sp.minimal_polynomial(x, T); k0 = [i for i, z in enumerate(sp.Poly(m, T).real_roots()) if z == x][0]
            al = sp.CRootOf(m, k0) if sp.degree(m, T) > 1 else x
            dom = dict(domain=sp.QQ.algebraic_field(al)) if sp.degree(m, T) > 1 else {}
            G = GB([toK(f, T, m, dom['domain'], (s, q, r)) for f in F] + [sp.Poly(s*(r - q**2) - 1, s, q, r, domain=dom['domain'])], (s, q, r), dom['domain']) if dom else sp.groebner([sp.expand(f.subs(T, al)) for f in F] + [s*(r - q**2) - 1], s, q, r, order='lex')
            verdict.append((round(float(x), 6), 'none' if G.exprs == [1] else (f'finite {resolve(G, al, Q, wt)}' if G.is_zero_dimensional else 'curve')))
        if cand: print(f'  type {wt} {lb}: candidate T {verdict}', flush=True)
    print(f'target type {wt} done ({time.time()-t0:.0f} s)', flush=True)

print('run complete; results above are the outcome, read and recorded by hand', flush=True); print('FINAL ok', flush=True)
