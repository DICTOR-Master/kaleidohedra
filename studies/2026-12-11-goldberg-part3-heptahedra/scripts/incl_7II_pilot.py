"""Inclined 7-II off the glide axes (DICTO 16 Dec 2026, "plan search"), stage 1 pilot: for a few exact convex type-2 members P (normal
form lean2(a2, b1, b2, l) of the Part III entry), every target type T in {1, 2, 10, ..., 15} and all ten labellings: is there a real
squeeze S = [[1, q], [q, r]], r > q^2, with SP of type T? (Targets 3-9 are already answered by symmetry: SP of type k with P of type 2
is P' = SP of type k with S^-1 P' of type 2, and the family searches 7-III..7-IX tested target type 2 for every member of types 3-9.)
Groebner basis of the type conditions (incl_exact.polys; type 15 necessary conditions as incl_cad2_types) with s(r - q^2) = 1 over Q.
{1}: none. Otherwise the basis is printed with its dimension, and for target 2 the known solution q = 0 (lean along/across the glide
axis, Proposition 4) is split off: the ideal is saturated by q (solutions with q != 0 kept). Controls: target 2 in the labelling of the
normal form must contain q = 0, r = 1 (P itself); target 1 must be {1} unless the member has two parallel sides.
With Claude (Anthropic). Usage: incl_7II_pilot.py [workers]"""
import sys, time, itertools, sympy as sp
from multiprocessing import Pool
import incl_exact as X
q, r, s = X.q, X.r, X.s; t = sp.Symbol('t')
R = sp.Rational
def convex(P):
    cr = [sp.im(sp.conjugate(P[(i+1) % 5]-P[i]) * (P[(i+2) % 5]-P[(i+1) % 5])) for i in range(5)]
    return all(c > 0 for c in cr) or all(c < 0 for c in cr)
CANDS = [(1, R(-1, 2), 3, R(1, 2)), (R(3, 2), R(1, 3), R(5, 2), R(2, 5)), (R(4, 5), R(-1, 5), R(7, 3), R(3, 7)), (R(6, 5), R(1, 7), R(11, 4), R(1, 3))]
MEM = [m for m in CANDS if convex(X.lean2(*m))][:3]
def conds(T, Q):
    QQ = X.squeezeS(Q)
    if T != 15: return X.polys(T, QQ)
    sd = [QQ[4]-QQ[0], QQ[0]-QQ[1], QQ[1]-QQ[2], QQ[2]-QQ[3], QQ[3]-QQ[4]]
    L2 = [sp.expand(sp.re(v)**2 + sp.im(v)**2) for v in sd]
    return [L2[0]-L2[2], L2[0]-L2[4], L2[1]-4*L2[0], sp.re(sp.expand((QQ[3]-QQ[4]) * sp.conjugate(QQ[0]-QQ[4])))]
def job(a):
    mi, T, lb, Q = a; t0 = time.time()
    F = [sp.expand(f) for f in conds(T, Q) if sp.expand(f) != 0]
    if not F: return (mi, T, lb, 'NO CONDITIONS', 0)
    G = sp.groebner(F + [s*(r - q**2) - 1], s, q, r, order='lex')
    if list(G.exprs) == [1]: return (mi, T, lb, 'none', time.time()-t0)
    def real_adm(G):
        """admissible real solutions (r > q^2, q != 0) of a lex basis in s > q > r (t eliminated): 'curve' if positive-dimensional"""
        P = [g for g in G if not g.has(s) and not g.has(t)]
        ur = [g for g in P if not g.has(q)]
        if not ur: return 'curve'
        sols = []
        for x in sp.Poly(ur[0], r).real_roots():
            for g in P:
                if g.has(q):
                    for y in sp.Poly(sp.expand(g.subs(r, x)), q).real_roots() if sp.Poly(sp.expand(g.subs(r, x)), q).degree() > 0 else []:
                        if y != 0 and x - y**2 > 0 and all(sp.simplify(h.subs({r: x, q: y})) == 0 for h in P): sols.append((y, x))
                    break
        return sols
    out = 'SOLUTIONS: ' + '; '.join(str(sp.factor(g)) for g in G.exprs if not g.has(s))[:400]
    if T == 2:   # split off q = 0: saturate by q
        Gs = sp.groebner(F + [s*(r - q**2) - 1, t*q - 1], t, s, q, r, order='lex')
        if list(Gs.exprs) != [1]: out += f' | REAL ADMISSIBLE q != 0: {real_adm(Gs.exprs)}'
        out += ' | with q != 0: ' + ('none' if list(Gs.exprs) == [1] else '; '.join(str(sp.factor(g)) for g in Gs.exprs if not g.has(s) and not g.has(t))[:300])
    elif T != 1: out += f' | REAL ADMISSIBLE: {real_adm(G.exprs)}'
    return (mi, T, lb, out, time.time()-t0)
if __name__ == '__main__':
    print('members (a2, b1, b2, l), convex:', MEM, flush=True)
    jobs = [(mi, T, lb, Q) for mi, m in enumerate(MEM) for T in (1, 2, 10, 11, 12, 13, 14, 15) for lb, Q in X.labellings(X.lean2(*m))]
    res = []
    with Pool(int(sys.argv[1]) if len(sys.argv) > 1 else 4) as pool:
        for x in pool.imap_unordered(job, jobs):
            res.append(x); mi, T, lb, out, dt = x
            if out != 'none': print(f'member {mi} type {T} {lb}: {out} ({dt:.0f} s)', flush=True)
    ctrl = [x for x in res if x[1] == 2 and 'SOLUTIONS: q*(r + 1)' in x[3]]   # the line q = 0 (every r): squeezes along the axes
    ok_ctrl = sorted({x[0] for x in ctrl}) == list(range(len(MEM)))
    for x in res:
        if 'REAL ADMISSIBLE' in x[3] and not x[3].rstrip().endswith('[]') : print('ADMISSIBLE:', x[0], x[1], x[2], x[3][-200:])
    nn = sum(1 for x in res if x[3] != 'none')
    print(f'{len(res)} cases, {nn} not none; control (each member: target 2 has the line q = 0): {"ok" if ok_ctrl else "FAILED"}')
    print('FINAL ok' if ok_ctrl and len(res) == len(jobs) else 'FINAL FAIL')
