"""Two-parameter families 7-IV / 7-V, target type 2: the 0D CELLS of the decomposition of incl_cad2.py (left untested there).
The 0D cells lie in the finite set Z of points where two critical curves meet, or where one critical curve has a vertical tangent or a
singular point (h = dh/db2 = 0), or a curve meets a critical line b1 = c (a factor without b2). For each system S: its finite point
set exactly (lex basis in b2 > b1; exact real roots of the b1 eliminant; b2 rational or a polynomial in b1 by the shape lemma); the
points in the convex region are then tested exactly as members (incl_cad2.test_member: over Q, Q(b2) or Q(b1)), every real tilt by
the TRUE type-2 check. (The Singular helpers above are kept but unused.) Usage: incl_cad2_0d.py FAM [labellings]. With Claude (Anthropic)."""
import sys, os, re, time, itertools, subprocess, glob, sympy as sp
import incl_exact as X
sys.argv = sys.argv[:]
import incl_cad2 as C
q, r, s, b1, b2 = X.q, X.r, X.s, C.b1, C.b2
SING = (glob.glob(os.path.join(sys.prefix, 'lib/python3*/site-packages/sage_wheels/bin/Singular')) or ['Singular'])[0]
TMO = int(os.environ.get('TMO', '1800'))
def sg(e): return str(sp.expand(e)).replace('**', '^')
def singular(G, what):
    head = 'option(redSB); ring R = 0, (s,q,r,b1,b2), dp;\nideal I = ' + ', '.join(sg(g) for g in G) + ';\nideal J = std(I);\n'
    if what == 'dim': body = 'print("BEGIN"); dim(J); print("END"); quit;\n'
    else: body = ('ring L = 0, (s,q,r,b1,b2), lp; ideal K = fglm(R, J); print("BEGIN"); K; print("END"); quit;\n')
    try: out = subprocess.run([SING, '-q', '--no-tty'], input=head + body, capture_output=True, text=True, timeout=TMO).stdout
    except subprocess.TimeoutExpired: return None
    m = re.search(r'BEGIN\s*(.*?)\s*END', out, re.S)
    return m.group(1) if m else 'ERROR ' + out[-300:]
def solve_triangular(txt):
    polys = [sp.sympify(re.sub(r'^K\[\d+\]=', '', ln.strip()).replace('^', '**'), locals={'s': s, 'q': q, 'r': r, 'b1': b1, 'b2': b2})
             for ln in txt.splitlines() if ln.strip().startswith('K[')]
    order = [b2, b1, r, q, s]; sols = [{}]
    for v in order:
        new = []
        for sol in sols:
            cand = None
            for p in polys:
                fs = p.free_symbols
                if v in fs and fs <= set(order[:order.index(v) + 1]):
                    e = sp.expand(p.subs(sol)) if sol else p
                    pe = sp.Poly(sp.N(e, 80), v)
                    if pe.degree() >= 1: cand = pe; break
            if cand is None: continue
            for z in cand.nroots(n=60, maxsteps=800):
                if abs(sp.im(z)) < 1e-40:
                    d = dict(sol); d[v] = sp.re(z); new.append(d)
        sols = new
    return sols
def main():
    want = [tuple(map(int, a.split(','))) for a in sys.argv[2:]] or [lb for lb, _ in C.labs]
    for lb, Q in C.labs:
        if lb not in want: continue
        t0 = time.time()
        f1, f2 = [C.strip(f) for f in X.polys(2, X.squeezeS(Q))[:2]]
        g = sp.gcd(f1, f2)
        if sp.Poly(g, q, r).total_degree() > 0: f1, f2 = sp.quo(f1, g), sp.quo(f2, g)
        f1, f2 = [sp.numer(sp.together(f)) for f in (f1, f2)]
        R = sp.Poly(sp.resultant(f1, f2, q), r)
        crit = [R.LC(), sp.discriminant(R.as_expr(), r), R.as_expr().subs(r, 0), sp.resultant(sp.expand(f1.subs(r, q**2)), sp.expand(f2.subs(r, q**2)), q)] + C.cross
        fac = sorted({h for c in crit if c != 0 for h, _ in sp.factor_list(sp.expand(c))[1] if h.has(b1) or h.has(b2)}, key=str)
        systems = []
        for h in fac:
            if h.has(b2) and sp.degree(h, b2) >= 1: systems.append(('vertical/singular', [h, sp.diff(h, b2)]))
        for h, k in itertools.combinations(fac, 2): systems.append(('crossing', [h, k]))
        print(f'{lb}: {len(fac)} critical curves, {len(systems)} 0D systems ({time.time()-t0:.0f} s)', flush=True)
        F = [f1, f2]; seen = set(); npts = 0
        for kind, S in systems:
            Sd = [sp.numer(sp.together(e)) for e in S]
            if any(sp.expand(e) == 0 for e in Sd): continue
            G = sp.groebner(Sd, b2, b1, order='lex')                       # the finite point set of S (shape lemma when possible)
            if G.exprs == [1] or not G.is_zero_dimensional: continue
            mb1 = [g for g in G.exprs if not g.has(b2)][0]
            for fct, _ in sp.factor_list(mb1)[1]:
                for c in sp.Poly(fct, b1).real_roots():
                    lin = [g for g in G.exprs if g.has(b2)]
                    if c.is_Rational:
                        b2s = set()
                        for g in lin:
                            gg = sp.Poly(sp.expand(g.subs(b1, c)), b2)
                            if gg.degree() >= 1: b2s |= set(x for x in gg.real_roots()); break
                        pts = [(c, x) for x in b2s]
                    else:
                        m = sp.Poly(fct, b1).monic().as_expr(); K = sp.QQ.algebraic_field(c)
                        ex = None
                        for g in lin:                                       # b2 = expression in b1 (degree 1 in b2 after reducing mod m)
                            if sp.degree(g, b2) == 1:
                                a1, a0 = sp.Poly(g, b2).all_coeffs(); ex = sp.rem(sp.expand(-a0 * sp.invert(a1, m)), m, b1); break
                        if ex is None: print(f'   {kind} at b1 = {sp.N(c, 12)}: b2 not linear in the basis: OPEN', flush=True); continue
                        pts = [(c, ex)]
                    for c_, x in pts:
                        xv = sp.N(x.subs(b1, sp.N(c_, 60)) if not c_.is_Rational and hasattr(x, 'subs') else x, 50)
                        if not C.convex_at(sp.N(c_, 50), xv): continue
                        key = (round(float(c_), 10), round(float(xv), 10))
                        if key in seen: continue
                        seen.add(key); npts += 1
                        if c_.is_Rational and x.is_Rational: res = C.test_member(F, {b1: c_, b2: x}, Q=Q)
                        elif c_.is_Rational:
                            mm = sp.minimal_polynomial(x, b2); K2 = sp.QQ.algebraic_field(x)
                            res = C.test_member([sp.expand(f.subs(b1, c_)) for f in F], {}, K=K2, m=mm, var=b2, Q=[sp.expand(z.subs(b1, c_)) for z in Q])
                        else:
                            res = C.test_member([sp.expand(f.subs(b2, x)) for f in F], {}, K=K, m=m, var=b1, Q=[sp.expand(z.subs(b2, x)) for z in Q])
                        print(f'   {kind} point ({sp.N(c_, 12)}, {sp.N(xv, 12)}): {res}', flush=True)
        print(f'   {npts} convex 0D points tested', flush=True)
        print(f'{lb}: 0D done ({time.time()-t0:.0f} s)', flush=True)
if __name__ == '__main__':
    main()
    print('FINAL ok', flush=True)
