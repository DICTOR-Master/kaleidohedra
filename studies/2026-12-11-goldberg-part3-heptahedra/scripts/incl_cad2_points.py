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
    import subprocess
    lab = f'{lb[0]},{lb[1]}'
    cmd = [sys.executable, '-u', os.path.join(os.path.dirname(os.path.abspath(__file__)), 'incl_sing_elim.py'), str(C.FNO), str(T), lab] + (['own'] if os.environ.get('OWN') else [])
    pr = subprocess.Popen(cmd, stdout=subprocess.PIPE, stderr=subprocess.PIPE, text=True, start_new_session=True)   # own process group
    try:
        out_ = pr.communicate(timeout=int(os.environ.get('TMO', '3600')))[0]
    except subprocess.TimeoutExpired:
        import signal; os.killpg(pr.pid, signal.SIGKILL); pr.communicate()     # 16 Dec fix: kill Singular too (it was left orphaned)
        return f'type {T} {lb}: TIMEOUT in the Singular elimination ({os.environ.get("TMO", "3600")} s): OPEN'
    gens = [sp.sympify(l[4:], locals={'b1': b1, 'b2': b2}) for l in out_.splitlines() if l.startswith('GEN ')]
    if not out_.strip() or not any(l.startswith('FAM') for l in out_.splitlines()): return f'type {T} {lb}: ERROR Singular gave no output: OPEN'
    if gens == [1] or any(g.is_number and g != 0 for g in gens): return f'type {T} {lb}: no member at all ({time.time()-t0:.0f} s)'
    gens = [g for g in gens if g != 0]
    if not gens: E = []
    else: E = list(sp.groebner(gens, b1, b2, order='lex').exprs)   # lex basis in two variables (shape lemma)
    out = [f'type {T} {lb}: elimination ideal in (b1, b2): {len(E)} generators, degrees {[sp.Poly(g, b1, b2).total_degree() for g in E]} ({time.time()-t0:.0f} s)']
    if not E: out.append('     EMPTY elimination ideal: a two-parameter set of members (check)'); return '\n'.join(out)
    eb2 = [g for g in E if not g.has(b1)]
    if not eb2:
        out.append('     curve of members (no polynomial in b2 alone): ' + '; '.join(str(sp.factor(g))[:100] for g in E[:3]))
        g0 = E[0]
        for g in E[1:]: g0 = sp.gcd(g0, g)
        C.TTYPE = T; Fc = [sp.expand(f) for f in CT.conds(T, Q)]
        for h, _ in sp.factor_list(g0)[1]:
            if not h.has(b2): continue
            done = 0
            for uu in [sp.Rational(k, 16) for k in range(-160, 192)]:
                if done >= 2: break
                for x in sp.Poly(h.subs(b1, uu), b2).real_roots() if sp.degree(h.subs(b1, uu), b2) > 0 else []:
                    if done >= 2 or not C.convex_at(uu, sp.N(x, 40)): continue
                    if x.is_Rational: res = C.test_member(Fc, {b1: uu, b2: x}, Q=Q)
                    else:
                        m = sp.minimal_polynomial(x, b2); k0 = [i for i, z in enumerate(sp.Poly(m, b2).real_roots()) if z == x][0]
                        K = sp.QQ.algebraic_field(sp.CRootOf(m, k0))
                        res = C.test_member([sp.expand(f.subs(b1, uu)) for f in Fc], {}, K=K, m=m, var=b2, Q=[sp.expand(z.subs(b1, uu)) for z in Q])
                    out.append(f'       on {h}: member ({uu}, {sp.N(x, 10)}): {res}'); done += 1
            if done == 0: out.append(f'       on {h}: no convex member found (b1 in [-10, 12), step 1/16)')
        return '\n'.join(out)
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
        lin = [g for g in E if sp.degree(g, b1) == 1]          # shape lemma: b1 = -c0(b2)/c1(b2), exact in Q(b2)
        if lin and not x.is_Rational:
            c1_, c0_ = sp.Poly(lin[0], b1).all_coeffs()
            if sp.N(c1_.subs(b2, x), 40) != 0: ub = {sp.nsimplify(-c0_ / c1_)}
        for u in ub:
            if x.is_Rational and not u.is_Rational and not u.has(b2):
                ux = [w for w in ub]; 
            un = sp.N(u.subs(b2, x), 40) if u.has(b2) else sp.N(u, 40)
            if not C.convex_at(un, sp.N(x, 40)): continue
            Fc = [sp.expand(f) for f in CT.conds(T, Q)]
            if x.is_Rational and u.is_Rational:
                res = C.test_member(Fc, {b1: u, b2: x}, Q=Q)
            elif u.has(b2) or (u.is_Rational and not x.is_Rational):
                m = sp.minimal_polynomial(x, b2); k0 = [i for i, z in enumerate(sp.Poly(m, b2).real_roots()) if z == x][0]
                K = sp.QQ.algebraic_field(sp.CRootOf(m, k0))
                ue = sp.together(u) if u.has(b2) else u
                try: res = C.test_member([sp.numer(sp.together(f.subs(b1, ue))) for f in Fc], {}, K=K, m=m, var=b2, Q=[sp.together(z.subs(b1, ue)) for z in Q])
                except Exception as e: res = f'ERROR in exact test {str(e)[:80]}'
            elif x.is_Rational and isinstance(u, sp.CRootOf) or (x.is_Rational and u.is_algebraic and not u.is_Rational):
                m = sp.minimal_polynomial(u, b1); k0 = [i for i, z in enumerate(sp.Poly(m, b1).real_roots()) if z == u][0]
                K = sp.QQ.algebraic_field(sp.CRootOf(m, k0))
                try: res = C.test_member([sp.expand(f.subs(b2, x)) for f in Fc], {}, K=K, m=m, var=b1, Q=[sp.expand(z.subs(b2, x)) for z in Q])
                except Exception as e: res = f'ERROR in exact test {str(e)[:80]}'
            else: res = f'b1 not exact (no linear generator): numeric member, exact test pending'
            u = un
            out.append(f'     member ({u if u.is_Rational else sp.N(u, 12)}, {x if x.is_Rational else sp.N(x, 12)}): {res}')
    return '\n'.join(out)
if __name__ == '__main__':
    import multiprocessing as mp
    W = int(os.environ.get('W', '4')); LABS = os.environ.get('LABS')
    args = [(T, lb, Q) for T in map(int, sys.argv[2:]) for lb, Q in C.labs if not LABS or lb in [tuple(map(int, x.split(','))) for x in LABS.split(';')]]
    with mp.Pool(W) as pool:
        for line in pool.imap_unordered(job, args): print(line, flush=True)
    print('run complete'); print('FINAL ok', flush=True)
