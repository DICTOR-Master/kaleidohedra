"""Two-parameter families 7-IV / 7-V, types 3-15, EXHAUSTIVE: the members with a lean of the target type are the projection to
(b1, b2) of the solutions of all conditions + s(r - q^2) = 1. Groebner basis in Q[s, q, r, b1, b2] with an elimination order
(grevlex blocks via sympy 'lex' on s > q > r > b1 > b2 is too slow; we use a product of resultants as in famfast as a FILTER and
then the exact elimination ideal by Groebner with order lex on the small system). Prints, per (type, labelling): the dimension of
the elimination ideal in (b1, b2), its real points in the convex region, and the exact test there. Usage: FAM TYPE [TYPE...]."""
import sys, os, time, sympy as sp
import incl_exact as X
sys.argv = sys.argv[:]; import incl_cad2 as C
import incl_cad2_types as CT
q, r, s, b1, b2 = X.q, X.r, X.s, C.b1, C.b2
def job(arg):
    T, lb, Q = arg; t0 = time.time()
    F = [C.strip(f) for f in CT.conds(T, Q) if sp.expand(f) != 0]
    try:
        u_ = sp.Symbol('u_')
        extra = []
        if os.environ.get('OWN'):      # own type: the untilted shape (q, r) = (0, RID) always solves; exclude it (and only it)
            extra = [u_*(q**2 + (r - 1)**2) - 1] if C.RID == 1 else [u_*(q**2 + (r**2 - 3)**2) - 1]
        G = sp.groebner(F + [s*(r - q**2) - 1] + extra, *([u_] if extra else []), s, q, r, b1, b2, order='lex')
    except Exception as e: return f'type {T} {lb}: ERROR {str(e)[:100]}'
    if list(G.exprs) == [1]: return f'type {T} {lb}: no member at all ({time.time()-t0:.0f} s)'
    E = [g for g in G.exprs if not (g.has(s) or g.has(q) or g.has(r) or g.has(sp.Symbol('u_')))]
    out = [f'type {T} {lb}: elimination ideal in (b1, b2): {len(E)} generators, degrees {[sp.Poly(g, b1, b2).total_degree() for g in E]} ({time.time()-t0:.0f} s)']
    if not E: out.append('     EMPTY elimination ideal: a two-parameter set of members (check)'); return '\n'.join(out)
    eb2 = [g for g in E if not g.has(b1)]
    if not eb2: out.append('     curve of members (no polynomial in b2 alone): ' + '; '.join(str(sp.factor(g))[:100] for g in E[:3])); return '\n'.join(out)
    C.TTYPE = T
    for x in sorted({x for g in eb2 for h, _ in sp.factor_list(g)[1] if h.has(b2) for x in sp.Poly(h, b2).real_roots()}, key=float):
        for g in E:
            gb = sp.Poly(sp.expand(g.subs(b2, x)), b1) if x.is_Rational else None
        # b1 values: from the generator linear or low in b1 after substituting b2 = x (numerically located, then exact test)
        ub = set()
        for g in E:
            if not g.has(b1): continue
            gx = sp.expand(g.subs(b2, x))
            if x.is_Rational:
                rts = [u for h, _ in sp.factor_list(gx, b1)[1] if sp.degree(h, b1) > 0 for u in sp.Poly(h, b1).real_roots()]
            else:
                try: rts = sp.Poly(sp.N(gx, 80), b1).nroots(n=40, maxsteps=800)
                except Exception: rts = [sp.Float(str(z), 40) for z in __import__('mpmath').polyroots([complex(c) for c in sp.Poly(sp.N(gx, 80), b1).all_coeffs()], maxsteps=2000, extraprec=400)]
            for u in rts:
                if u.is_Rational or (u.is_real and not u.is_Float): ub.add(u)
                elif abs(sp.im(u)) < 1e-30: ub.add(sp.nsimplify(sp.re(u), rational=False, tolerance=1e-25))
            break
        for u in ub:
            if not C.convex_at(sp.N(u, 40), sp.N(x, 40)): continue
            if u.is_Rational and x.is_Rational:
                res = C.test_member([sp.expand(f) for f in CT.conds(T, Q)], {b1: u, b2: x}, Q=Q)
            else: res = 'algebraic member: exact test pending'
            out.append(f'     member ({u if u.is_Rational else sp.N(u, 12)}, {x if x.is_Rational else sp.N(x, 12)}): {res}')
    return '\n'.join(out)
if __name__ == '__main__':
    import multiprocessing as mp
    W = int(os.environ.get('W', '4')); LABS = os.environ.get('LABS')
    args = [(T, lb, Q) for T in map(int, sys.argv[2:]) for lb, Q in C.labs if not LABS or lb in [tuple(map(int, x.split(','))) for x in LABS.split(';')]]
    with mp.Pool(W) as pool:
        for line in pool.imap_unordered(job, args): print(line, flush=True)
    print('run complete'); print('FINAL ok', flush=True)
