"""Inclined 7-II off the glide axes, stage 2 (PLAN-inclined-7II-off-axis.md; DICTO 16 Dec 2026 "2 yes"): target type 2, all four
parameters symbolic. For one labelling of the type-2 normal form lean2(a2, b1, b2, l): the two type-2 conditions of SP (incl_exact.polys)
-> R(r) = Res_q(F1, F2) over Z[a2, b1, b2, l, r], factored; the q = 0 line (squeezes along the axes) is split off by the factor structure
(reported). For each factor with r: its degree in r, and (degree 2) the discriminant D, factored. Then an exact sweep of N random convex
rational members: real admissible (q, r), r > q^2, q != 0 of the two conditions (Groebner, exact real roots), each checked against the
TRUE type-2 conditions at 60 digits. A hit is a real admissible point with q != 0, or CURVE (positive-dimensional). Control: planted
P = S1 P' (P' a type-2 normal form, S1 ~ S0^-1, S0 = [[1, 3/10], [3/10, 17/10]]) must be a hit with S0 solving its conditions exactly.
With Claude (Anthropic). Usage: incl_7II_stage2.py LAB(m,k|all) N [workers]"""
import sys, os, time, random, sympy as sp
from multiprocessing import Pool
import incl_exact as X
q, r, s = X.q, X.r, X.s; t = sp.Symbol('t')
a2, b1, b2, l = sp.symbols('a2 b1 b2 l', real=True)
R_ = sp.Rational
def convex(P):
    cr = [sp.im(sp.conjugate(P[(i+1) % 5]-P[i]) * (P[(i+2) % 5]-P[(i+1) % 5])) for i in range(5)]
    return all(c > 0 for c in cr) or all(c < 0 for c in cr)
def raw2(A2, B1, B2, L):   # lean2 without the orientation test (symbolic parameters); members are kept only where it is ccw
    pts = [(0, A2), (B1, B2), (B1 - L*(2 + B1), B2 + L*(A2 - B2)), (-1, -A2), (B1 - L*(2 + B1) + 1, -(B2 + L*(A2 - B2)))]
    return [sp.sympify(x) + sp.I*sp.sympify(y) for x, y in pts]
def area2(P): return sum(sp.im(sp.conjugate(P[i]) * P[(i + 1) % 5]) for i in range(5))
def labq(P, lab):
    return dict(X.labellings(P))[lab]
def symbolic(lab):
    t0 = time.time(); Q = labq(raw2(a2, b1, b2, l), lab)
    F = [sp.expand(f) for f in X.polys(2, X.squeezeS(Q)) if sp.expand(f) != 0]
    out = [f'lab {lab}: {len(F)} conditions, degrees in (q, r): {[sp.Poly(f, q, r).total_degree() for f in F]}']
    if len(F) < 2: return out + ['fewer than two conditions']
    Rq = sp.resultant(F[0], F[1], q); fl = sp.factor_list(sp.expand(Rq))[1]
    for h, e in fl:
        dr = sp.degree(h, r)
        txt = f'  factor^{e}: degree {dr} in r, total {sp.Poly(h, r, a2, b1, b2, l).total_degree()}'
        if dr == 2:
            D = sp.discriminant(h, r); txt += f'; discriminant factors: {[(sp.Poly(g, a2, b1, b2, l).total_degree(), k) for g, k in sp.factor_list(D)[1]]}'
        out.append(txt)
    out.append(f'  ({time.time()-t0:.0f} s)')
    return out
def member(arg):
    lab, m = arg; P = raw2(*m) if len(m) == 4 else list(m); Q = labq(P, lab)
    F = [sp.expand(f) for f in X.polys(2, X.squeezeS(Q)) if sp.expand(f) != 0]
    G = sp.groebner(F + [s*(r - q**2) - 1, t*q - 1], t, s, q, r, order='lex')
    if list(G.exprs) == [1]: return (m, [])
    Pp = [g for g in G.exprs if not g.has(s) and not g.has(t)]; ur = [g for g in Pp if not g.has(q)]
    if not ur: return (m, ['CURVE'])
    if not [g for g in Pp if g.has(q)]:   # q free: lines r = x; admissible (some q != 0 with r > q^2) only if x > 0
        xs = [x for x in sp.Poly(ur[0], r).real_roots() if x > 0]
        return (m, [('LINE r =', x) for x in xs])
    sols = []
    for x in sp.Poly(ur[0], r).real_roots():
        gq = sp.Poly(sp.expand([g for g in Pp if g.has(q)][0].subs(r, x)), q)
        if gq.degree() < 1: continue
        for y in gq.real_roots():
            if y != 0 and x - y**2 > 0 and all(sp.simplify(h.subs({r: x, q: y})) == 0 for h in Pp):
                sols.append((y, x, X.true_check(2, [sp.expand(z.subs({q: y, r: x})) for z in X.squeezeS(Q)]) if hasattr(X, 'true_check') else None))
    return (m, sols)
if __name__ == '__main__':
    labs = [lb for lb, _ in X.labellings(X.lean2(1, R_(-1, 2), 3, R_(1, 2)))] if sys.argv[1] == 'all' else [tuple(int(x) for x in sys.argv[1].split(','))]
    N = int(sys.argv[2]); W = int(sys.argv[3]) if len(sys.argv) > 3 else 4
    rnd = random.Random(20261216); mem = []
    while len(mem) < N:
        m = (R_(rnd.randint(1, 60), 20), R_(rnd.randint(-40, 40), 20), R_(rnd.randint(1, 100), 20), R_(rnd.randint(1, 19), 20))
        P = raw2(*m)
        if convex(P):
            if area2(P) > 0: mem.append(m)
            else: ncw = globals().setdefault('NCW', [0]); ncw[0] += 1
    print(f'members: {N} convex ccw; convex but clockwise (skipped, report): {globals().get("NCW", [0])[0]}', flush=True)
    with Pool(W) as pool:
        if not os.environ.get('SKIPSYM'):
            for lines in pool.imap(symbolic, labs): print('\n'.join(lines), flush=True)
        tot = 0; ctrl = True
        for lab in labs:
            hits = [x for x in pool.map(member, [(lab, m) for m in mem]) if x[1]]
            tot += len(hits); print(f'lab {lab}: {N} convex members, {len(hits)} with real admissible q != 0 points' + (f': {hits[:3]}' if hits else ''), flush=True)
        # planted control: P = S1 P', P' a type-2 normal form, S1 ~ S0^-1 with S0 = [[1, 3/10], [3/10, 17/10]]: S = S0 must be found
        q0, r0 = R_(3, 10), R_(17, 10); Pp = raw2(1, R_(-1, 2), 3, R_(1, 2))
        S1 = lambda z: (sp.re(z) - q0/r0*sp.im(z)) + sp.I*(-q0/r0*sp.re(z) + sp.im(z)/r0)
        Pc = tuple(sp.expand(S1(z)) for z in Pp)
        # the planted S lies on a curve of solutions (S S1 = similarity x diag(1, k) keeps type 2): the sweep must report that labelling
        # as a hit (CURVE), and (q0, r0) must satisfy its conditions exactly
        found = []
        for lab in [lb for lb, _ in X.labellings(Pp)]:
            res = member((lab, Pc))[1]
            F0 = [sp.expand(f.subs({q: q0, r: r0})) for f in X.polys(2, X.squeezeS(labq(list(Pc), lab)))]
            if res and all(f == 0 for f in F0): found.append(lab)
        print(f'planted control (q, r) = (3/10, 17/10): {"found" if found else "NOT FOUND"}', flush=True)
    print('FINAL ok (sweep complete, planted control found)' if found else 'FINAL FAIL (planted control)')
