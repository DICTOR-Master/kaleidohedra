"""7-IV / 7-V, pentagon types 3-15 (three or more conditions in the two lean unknowns q, r): eliminate q, r to get the member
curve(s) E(b1, b2) = 0 on which a tilt can exist (Res_q of pairs, then Res_r, gcd over pairs). Pilot: prints the curve factors
that meet the convex region, with timing. Usage: incl_cad2_types.py FAM TYPE [TYPE...]. With Claude (Anthropic)."""
import sys, time, itertools, sympy as sp
import incl_exact as X
sys.argv = [sys.argv[0], sys.argv[1]] + sys.argv[2:]; import incl_cad2 as C
q, r, b1, b2 = X.q, X.r, C.b1, C.b2
def elim(F):
    """returns (shared, E): shared = common factor of ALL conditions in q, r (a curve of leans for every member, or 1);
    E = eliminant in (b1, b2) of the conditions with the shared factor removed"""
    F = [C.strip(f) for f in F if sp.expand(f) != 0]
    if len(F) < 2: return None, None
    g = F[0]
    for f in F[1:]: g = sp.gcd(g, f)
    shared = g if (g.has(q) or g.has(r)) else 1
    if shared != 1: F = [sp.quo(f, shared) for f in F]
    F = sorted(F, key=lambda f: sp.Poly(f, q, r).total_degree())
    R1 = []
    for a, b in itertools.combinations(F, 2):
        if sp.gcd(a, b).has(q): continue
        x = sp.resultant(a, b, q)
        if x != 0: R1.append(x)
        if len(R1) >= 3: break
    E = None; common = []
    for a, b in itertools.combinations(R1, 2):
        g = sp.gcd(a, b)
        if g.has(r):                       # factor shared by both resultants: record it, eliminate with the cofactors
            common.append(g); a, b = sp.quo(a, g), sp.quo(b, g)
            if not (a.has(r) and b.has(r)): continue
        e = sp.resultant(a, b, r)
        if e == 0: continue
        E = e if E is None else sp.gcd(E, e)
        break
    for g in common:                       # members where the shared factor meets the remaining conditions
        e = sp.resultant(g, sp.resultant(F[0], F[-1], q), r) if len(F) > 2 else 0
        if e != 0: E = e if E is None else sp.expand(E * e)
    return shared, E
def conds(T, Q):
    """the conditions; type 15: necessary conditions only (a = c, a = e, b = 2a, E = 90 deg), as in incl_famfast"""
    if T != 15: return X.polys(T, X.squeezeS(Q))
    QQ = X.squeezeS(Q); sd = [QQ[4]-QQ[0], QQ[0]-QQ[1], QQ[1]-QQ[2], QQ[2]-QQ[3], QQ[3]-QQ[4]]
    L2 = [sp.expand(sp.re(v)**2 + sp.im(v)**2) for v in sd]
    wE = sp.expand((QQ[3]-QQ[4]) * sp.conjugate(QQ[0]-QQ[4]))
    return [L2[0]-L2[2], L2[0]-L2[4], L2[1]-4*L2[0], sp.re(wE)]
def job(arg):
    T, lb, Q = arg; t0 = time.time(); out = []
    try: shared, E = elim(conds(T, Q))
    except Exception as e: return f'type {T} {lb}: ERROR {e}'
    if shared is not None and shared != 1:
        out.append(f'type {T} {lb}: ALL conditions share {sp.factor(shared)} (a lean curve for every member where it is admissible)')
    # generic member, exact: does any lean give this type? (a positive answer would be a two-parameter set)
    smp = {b1: C.smp[0], b2: C.smp[1]} if C.convex_at(*C.smp) else None
    if smp:
        Fs = [sp.expand(f.subs(smp)) for f in conds(T, Q) if sp.expand(f.subs(smp)) != 0]
        G = sp.groebner(Fs + [X.s*(r - q**2) - 1], X.s, q, r, order='grevlex') if Fs else None
        out.append(f'type {T} {lb}: generic member {C.smp}: ' + ('none' if G is not None and list(G.exprs) == [1] else 'SOLUTIONS (check)'))
    if E is None: out.append(f'type {T} {lb}: no eliminant (fewer than two independent conditions after the shared factor)'); return '\n'.join(out)
    fs = [h for h, _ in sp.factor_list(sp.expand(E))[1] if h.has(b1) or h.has(b2)]
    meet = []
    for h in fs:
        for u in [sp.Rational(k, 16) for k in range(1, 16 * 6)]:
            hb = sp.Poly(h.subs(b1, u), b2)
            if hb.degree() < 1: continue
            if any(C.convex_at(u, x) for x in hb.real_roots()): meet.append(h); break
    out.append(f'type {T} {lb}: {len(fs)} member-curve factors, {len(meet)} meet the convex region, degrees {[sp.Poly(h, b1, b2).total_degree() for h in meet]} ({time.time()-t0:.0f} s)')
    C.TTYPE = T
    F = [sp.expand(f) for f in conds(T, Q) if sp.expand(f) != 0]
    for h in meet:                          # test the member curve exactly at up to 3 points (rational b1, algebraic b2)
        res_h = []
        for u in [sp.Rational(k, 16) for k in range(1, 16 * 6)]:
            if len(res_h) >= 3: break
            hb = sp.Poly(h.subs(b1, u), b2)
            if hb.degree() < 1: continue
            for x in hb.real_roots():
                if not C.convex_at(u, x) or len(res_h) >= 3: continue
                if x.is_Rational: res = C.test_member(F, {b1: u, b2: x}, Q=Q)
                else:
                    m = sp.minimal_polynomial(x, b2); k0 = [i for i, z in enumerate(sp.Poly(m, b2).real_roots()) if z == x][0]
                    K = sp.QQ.algebraic_field(sp.CRootOf(m, k0))
                    try: res = C.test_member([sp.expand(f.subs(b1, u)) for f in F], {}, K=K, m=m, var=b2, Q=[sp.expand(z.subs(b1, u)) for z in Q])
                    except Exception as e: res = f'ERROR {str(e)[:80]}'
                res_h.append(f'({u}, {float(x):.6f}): {res}')
        out.append(f'     deg {sp.Poly(h, b1, b2).total_degree()}: {str(h)[:90]}...' if len(str(h)) > 90 else f'     {h}')
        out += [f'        {t}' for t in res_h]
    return '\n'.join(out)
if __name__ == '__main__':
    import multiprocessing as mp
    import os; W = int(os.environ.get('W', '20'))
    LABS = os.environ.get('LABS')   # e.g. '0,3;1,1'
    args = [(T, lb, Q) for T in map(int, sys.argv[2:]) for lb, Q in C.labs if not LABS or lb in [tuple(map(int, x.split(','))) for x in LABS.split(';')]]
    with mp.Pool(W) as pool:
        for line in pool.imap_unordered(job, args): print(line, flush=True)
    print('run complete; results above are the outcome, read and recorded by hand', flush=True); print('FINAL ok', flush=True)
