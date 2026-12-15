"""Two-parameter Goldberg family (7-IV: t4Pts(b1, b2); 7-V: rational image of t5Pts(c1, c2)), target pentagon type 2, whole family:
cylindrical decomposition of the convex (b1, b2) region by the critical curves of R = Res_q(f1, f2) (lc_r, disc_r, R(r = 0), the
boundary r = q^2) and the convexity boundaries. Cells: 2D (rational member, exact test over Q), 1D over a sample b1 (b2 algebraic:
exact test over Q(b2)), 1D on a critical line b1 = c (rational b2: exact over Q(c)). 0D cells (crossings): listed, tested in a
second pass. Every admissible real tilt found is checked by the TRUE conditions. Usage: incl_cad2.py FAM [labellings]"""
import sys, time, itertools, sympy as sp
import incl_exact as X
from incl_toK import toK, GB
import incl_famfast_resolve as RS
q, r, s, I = X.q, X.r, X.s, sp.I
b1, b2 = sp.symbols('b1 b2', real=True)
R_ = sp.Rational
FAMS = {4: (lambda u, v: [(0, 0), (u, v), (1, 0), (v + 1, 1 - u), (-v, u)], (R_(2, 3), R_(-1, 4)), (0, 1), 1),
        5: (lambda u, v: [(0, 0), (R_(1, 2), -R_(1, 2)), (u, v), (3*u/2 - 3*v/2 - 1, u/2 + 3*v/2), (1, 0)], (R_(9, 10), R_(-3, 4) / 1), (0, None), sp.sqrt(3))}
TTYPE = 2   # target type for the true-condition check (incl_cad2_types sets it)
FNO = int(sys.argv[1]); mk, smp, (A0, A1), RID = FAMS[FNO]
P = [x + I*y for x, y in mk(b1, b2)]
cross = [sp.expand(sp.im(sp.conjugate(P[(i+1) % 5] - P[i]) * (P[(i+2) % 5] - P[(i+1) % 5]))) for i in range(5)]
sgn = 1 if all(c.subs({b1: smp[0], b2: smp[1] if FNO == 4 else sp.Rational(-1, 2)}) > 0 for c in cross) else -1
if sgn < 0: P = P[::-1]; cross = [sp.expand(sp.im(sp.conjugate(P[(i+1) % 5] - P[i]) * (P[(i+2) % 5] - P[(i+1) % 5]))) for i in range(5)]
def convex_at(u, v): return all(sp.sign(c.subs({b1: u, b2: v})) > 0 for c in cross)
def strip(f):
    f = sp.Poly(sp.expand(f), q, r, b1, b2); rq = sp.Poly(r - q**2, q, r, b1, b2)
    while f.rem(rq).is_zero: f = f.quo(rq)
    return f.as_expr()
def realroots(poly, var, lo=None, hi=None):
    out = set()
    if poly == 0 or not poly.has(var): return out
    for h, _ in sp.factor_list(sp.expand(poly), var)[1]:
        if sp.Poly(h, var).degree() == 0: continue
        for x in sp.Poly(h, var).real_roots():
            if (lo is None or x > lo) and (hi is None or x < hi): out.add(x)
    return out
def mid(a, b):
    return sp.nsimplify((sp.N(a, 30) + sp.N(b, 30)) / 2, rational=True, tolerance=sp.N(abs(b - a), 30) / 10) if b is not None and a is not None else None
def describe_curve(Fs, K, m, var, Q, subs):
    """shared factor of the two conditions over K; passes the untilted point?; a real point r > q^2 and its TRUE residual"""
    from sympy.polys.rings import ring as _ring
    Rq, *_ = _ring('q,r', K)
    gk = None
    for f in Fs:
        if f == 0: continue
        e = Rq.from_dict(dict(toK(f, var, m, K, (q, r)).as_dict(native=True)))
        gk = e if gk is None else gk.gcd(e)
    g = sp.Poly.from_dict(dict(gk.items()), q, r, domain=K).as_expr()
    al = sp.N(K.ext.as_expr() if hasattr(K.ext, 'as_expr') else K.ext, 60)
    gn = sp.N(g.subs(var, al), 60) if g.has(var) else sp.N(g, 60)
    return curve_point(gn, [sp.N(sp.expand(z).subs(var, al), 70) for z in Q], sp.Poly(g, q, r).total_degree())
def curve_point(gn, Qn, deg):
    through = abs(sp.N(gn.subs({q: 0, r: RID}), 40)) < 1e-30
    for qq in [sp.Rational(k, 20) for k in range(-60, 61)]:
        pr = sp.Poly(sp.expand(gn.subs(q, qq)), r)
        if pr.degree() < 1: continue
        for rr in pr.nroots(n=50, maxsteps=400):
            if abs(sp.im(rr)) < 1e-35 and sp.re(rr) > qq**2 + sp.Rational(1, 20):
                rr = sp.re(rr)
                if through and abs(qq) < 1e-30: continue
                Zt = [sp.N(z.subs({q: qq, r: rr}), 60) for z in X.squeezeS(Qn)]
                if sum(sp.im(sp.conjugate(Zt[i]) * Zt[(i+1) % 5]) for i in range(5)) < 0: Zt = [sp.conjugate(z) for z in Zt]
                return f"curve {'THROUGH the untilted shape (member is type 2: glide line)' if through else 'NOT through the untilted shape (new kind)'}; factor degree {deg}; point q={qq} r={sp.N(rr, 8)} true residual {X.mp_fmt(X.true_check(TTYPE, Zt))}"
    return f"curve {'through' if through else 'not through'} the untilted shape; no real point r > q^2 found"
def test_member(F, subs, K=None, m=None, var=None, Q=None):
    """F polys in q, r, b1, b2; subs dict to rationals; if K: var is the algebraic parameter with minimal polynomial m"""
    Fs = [sp.expand(f.subs(subs)) for f in F]
    if K is None:
        G = sp.groebner([f for f in Fs if f != 0] + [s*(r - q**2) - 1], s, q, r, order='lex')
        if G.exprs == [1]: return 'none'
        if not G.is_zero_dimensional:
            Fq = [f for f in Fs if f != 0]; g = Fq[0]
            for f in Fq[1:]: g = sp.gcd(g, f)
            return curve_point(g, [sp.expand(z.subs(subs)) for z in Q], sp.Poly(g, q, r).total_degree())
        return f'finite {RS.resolve_zero_dim(G, 0, [sp.expand(z.subs(subs)) for z in Q], TTYPE, var or b1, RID)}'
    G = GB([toK(f, var, m, K, (s, q, r)) for f in Fs if f != 0] + [sp.Poly(s*(r - q**2) - 1, s, q, r, domain=K)], (s, q, r), K)
    if G.exprs == [1]: return 'none'
    if not G.is_zero_dimensional: return describe_curve(Fs, K, m, var, Q, subs)
    al = K.ext.as_expr() if hasattr(K.ext, 'as_expr') else K.ext
    return f'finite {RS.resolve_zero_dim(G, al, [sp.expand(z.subs(subs)) for z in Q], TTYPE, var, RID)}'
labs = X.labellings(P)
def main():
    want = [tuple(map(int, a.split(','))) for a in sys.argv[2:]] or [lb for lb, _ in labs]
    for lb, Q in labs:
        if lb not in want: continue
        t0 = time.time()
        f1, f2 = [strip(f) for f in X.polys(2, X.squeezeS(Q))[:2]]
        g = sp.gcd(f1, f2)
        if sp.Poly(g, q, r).total_degree() > 0:
            print(f'{lb}: the two conditions share {sp.factor(g)} for EVERY member', flush=True); f1, f2 = sp.quo(f1, g), sp.quo(f2, g)
        F = [f1, f2]
        R = sp.Poly(sp.resultant(f1, f2, q), r)
        crit = [R.LC(), sp.discriminant(R.as_expr(), r), R.as_expr().subs(r, 0), sp.resultant(sp.expand(f1.subs(r, q**2)), sp.expand(f2.subs(r, q**2)), q)] + cross
        fac = sorted({h for c in crit if c != 0 for h, _ in sp.factor_list(sp.expand(c))[1] if h.has(b1) or h.has(b2)}, key=str)
        # critical b1
        cb = set()
        for h in fac:
            if h.has(b2):
                cb |= realroots(sp.discriminant(h, b2), b1, A0, A1) if sp.degree(h, b2) > 1 else set()
                cb |= realroots(sp.Poly(h, b2).LC(), b1, A0, A1)
            else: cb |= realroots(h, b1, A0, A1)
        for h, k in itertools.combinations([h for h in fac if h.has(b2)], 2):
            cb |= realroots(sp.resultant(h, k, b2), b1, A0, A1)
        cb = sorted(cb, key=lambda x: float(x)); edges = [sp.Integer(A0)] + cb + [sp.Integer(A1) if A1 is not None else sp.ceiling(max([A0] + [float(c) for c in cb])) + 2]   # unbounded: one member beyond the last critical value
        print(f'{lb}: {len(fac)} critical curves, {len(cb)} critical b1 values ({time.time()-t0:.0f} s)', flush=True)
        found = []
        def b2roots(u, K=None):
            rts = set()
            for h in fac:
                if h.has(b2): rts |= realroots(h.subs(b1, u), b2)
            return sorted(rts, key=lambda x: float(x))
        for a, b in zip(edges[:-1], edges[1:]):
            u = mid(a, b)
            rts = b2roots(u)
            if not rts: continue
            pts = [mid(x, y) for x, y in zip(rts[:-1], rts[1:])]
            for v in pts:                                              # 2D cells
                if not convex_at(u, v): continue
                res = test_member(F, {b1: u, b2: v}, Q=Q)
                if res != 'none': found.append(('2D', u, v, res)); print(f'   2D cell ({u}, {v}): {res}', flush=True)
            for x in rts:                                              # 1D cells over b1 = u: b2 algebraic
                if not convex_at(u, sp.N(x, 40)): continue
                if x.is_Rational: res = test_member(F, {b1: u, b2: x}, Q=Q)
                else:
                    m = sp.minimal_polynomial(x, b2); k0 = [i for i, z in enumerate(sp.Poly(m, b2).real_roots()) if z == x][0]
                    al = sp.CRootOf(m, k0); K = sp.QQ.algebraic_field(al)
                    res = test_member([sp.expand(f.subs(b1, u)) for f in F], {}, K=K, m=m, var=b2, Q=[sp.expand(z.subs(b1, u)) for z in Q])
                if res != 'none':
                    on = [h for h in fac if h.has(b2) and abs(sp.N(h.subs({b1: u, b2: x}), 40)) < 1e-25]
                    found.append(('1D-curve', u, float(x), res)); print(f'   curve cell b1 = {u}, b2 = {float(x):.6f}: {res}\n      on the member curve {[sp.factor(h) for h in on]}', flush=True)
        for c in cb:                                                   # 1D cells on the critical lines b1 = c
            if c.is_Rational: K = None
            else:
                m = sp.minimal_polynomial(c, b1); k0 = [i for i, z in enumerate(sp.Poly(m, b1).real_roots()) if z == c][0]
                al = sp.CRootOf(m, k0); K = sp.QQ.algebraic_field(al)
            rts = sorted({x for h in fac if h.has(b2) for x in realroots(sp.N(h.subs(b1, sp.N(c, 50)), 50), b2)}, key=float) if K else b2roots(c)
            rts = [sp.nsimplify(x, rational=True, tolerance=1e-12) for x in rts]
            for v in [mid(x, y) for x, y in zip(rts[:-1], rts[1:])]:
                if not convex_at(sp.N(c, 40), v): continue
                res = test_member(F, {b1: c, b2: v}, Q=Q) if K is None else test_member([sp.expand(f.subs(b2, v)) for f in F], {}, K=K, m=m, var=b1, Q=[sp.expand(z.subs(b2, v)) for z in Q])
                if res != 'none': found.append(('1D-line', float(c), v, res)); print(f'   line cell b1 = {float(c):.6f}, b2 = {v}: {res}', flush=True)
        print(f'{lb}: done, non-empty cells {len(found)} ({time.time()-t0:.0f} s); 0D cells (crossings) not yet tested', flush=True)

if __name__ == '__main__':
    main()
    print('run complete; results above are the outcome, read and recorded by hand', flush=True); print('FINAL ok', flush=True)
