"""Inclined 7-II off the glide axes, stage 2f members: for each labelling, the members of the type-2 normal form on the zero set of
each OTHER factor f of Phi (incl_7II_stage2f.py: neither three corners in line nor two parallel sides) that are convex (all ten
corner-triple determinants > 0), have no two parallel sides (all ten side-pair determinants != 0) and satisfy the sign condition
Sg < 0 of the lemma. By the lemma these are exactly the members that lean to type 2 in that labelling, and the leans are the points of
the conic F1(q, r) = G(u,u) - G(v,v) = 0, G = S^2, with r > q^2.
Search: random rationals for all parameters but one, f solved for that one (rational roots only, so every member is exact rational).
For the first members found: the conic F1; whether it is the line q = 0 (a lean along the axes) ; whether (q, r) = (0, 1) lies on it (P
itself of type 2 in that labelling); one lean with rational q != 0 and r an exact root, r > q^2; the polynomial conditions F1, F2 at it
(exact zero test) and the TRUE type-2 conditions (incl_exact.true_check, 60 digits) for S applied to the labelled pentagon; for mirror
labellings (1, k) also directly: the lean [[1, -q], [-q, r]] of P itself, relabelled, true conditions.
If the conic is the line q = 0 the member leans to type 2 only along its axes (Proposition 4), nothing new. Controls: (a) labelling (0,1) (Phi = 0 identically): F1 = const q (r + 1), the known leans; (b) each found member through the
independent Groebner member test of incl_7II_stage2.py: must report CURVE; (c) the same member with one parameter moved off the
zero set: the Groebner test must report no real admissible point with q != 0.
With Claude (Anthropic). Usage: incl_7II_stage2f_members.py LAB(m,k) [N]"""
import sys, time, random, itertools, sympy as sp
import incl_exact as X
import incl_7II_stage2 as S2
from incl_7II_stage2 import raw2, labq, a2, b1, b2, l
from incl_7II_stage2f import structure, region, key, PAR, vec, det, dot
q, r = X.q, X.r; R_ = sp.Rational
lab = tuple(int(x) for x in sys.argv[1].split(',')); N = int(sys.argv[2]) if len(sys.argv) > 2 else 400; t0 = time.time()
P = raw2(a2, b1, b2, l); tri, par = region(P); TRI = {key(f) for d in tri.values() for f, _ in sp.factor_list(d)[1]}
PARF = {key(f) for d in par.values() for f, _ in sp.factor_list(d)[1]}
Q = labq(P, lab); u, v, W, Phi, Sg, duv = structure(Q)
F = [sp.expand(f) for f in X.polys(2, X.squeezeS(Q))]
triL = [sp.lambdify(PAR, d) for d in tri.values()]; parL = [sp.lambdify(PAR, d) for d in par.values()]; SgL = sp.lambdify(PAR, Sg)
def status(m):
    if not all(f(*m) > 0 for f in triL): return 'not convex'
    if any(f(*m) == 0 for f in parL): return 'parallel'
    s = SgL(*m)
    return 'ok' if s < 0 else ('sign +' if s > 0 else 'sign 0')
def lean_report(m):
    sub = dict(zip(PAR, m)); F1 = sp.expand(F[0].subs(sub)); F2 = sp.expand(F[1].subs(sub))
    out = [f'  member (a2, b1, b2, l) = {m}', f'    conic F1 = {sp.factor(F1)}']
    out.append(f'    q = 0 line in the conic: {sp.expand(F1.subs(q, 0)) == 0}; (0, 1) on the conic (P itself type 2 in this labelling): {F1.subs({q: 0, r: 1}) == 0}')
    if sp.expand(F1.subs(q, 0)) == 0 and sp.expand(F2.subs(q, 0)) == 0:   # F1 = const q (r + 1): r = -1 is not admissible, so q = 0 only
        return out + ['    leans: q = 0 only (along the axes, Proposition 4); nothing new'], sp.factor(F1/(q*(r + 1))).is_number
    Qm = [sp.expand(z.subs(sub)) for z in Q]; done = False
    for q0 in [R_(1, 5), R_(-1, 5), R_(1, 2), R_(-1, 2), R_(1, 10), R_(-1, 10), 1, -1, 2, -2]:
        pr = sp.Poly(F1.subs(q, q0), r)
        if pr.degree() < 1: continue
        for r0 in pr.real_roots():
            if not (r0 - q0**2 > 0): continue
            r0 = sp.radsimp(r0); z1 = sp.simplify(F1.subs({q: q0, r: r0})); z2 = sp.simplify(F2.subs({q: q0, r: r0}))
            SQ = [sp.expand(z.subs({q: q0, r: r0})) for z in X.squeezeS(Qm)]
            res = X.true_check(2, SQ)
            out.append(f'    lean q = {q0}, r = {r0} (= {sp.N(r0, 12)}), r - q^2 = {sp.N(r0 - q0**2, 8)}: F1 = {z1}, F2 = {z2}; TRUE type-2 residual {X.mp_fmt(res)}')
            Pm = [sp.sympify(z).subs(sub) for z in P]
            qd = q0 if lab[0] == 0 else -q0
            SP = [sp.expand(sp.re(z) + qd*sp.im(z)) + sp.I*sp.expand(qd*sp.re(z) + r0*sp.im(z)) for z in Pm]
            res2 = X.true_check(2, dict(X.labellings(SP))[lab])
            out.append(f'      direct: S = [[1, {qd}], [{qd}, r]] applied to P, then labelling {lab}: TRUE residual {X.mp_fmt(res2)}; parallel sides {X.parallel_sides(Pm)}')
            done = res < 1e-50 and res2 < 1e-50 and z1 == 0 and z2 == 0; break
        if done: break
    return out, done
if lab == (0, 1):
    print(f'lab {lab}: Phi = {Phi}; F1 = {sp.factor(F[0])}; F2 = {sp.factor(F[1])}')
    print('FINAL ok (control a)' if Phi == 0 and sp.expand(F[0].subs(q, 0)) == 0 and sp.expand(F[1].subs(q, 0)) == 0 else 'FINAL FAIL'); sys.exit(0)
others = [f for f, _ in sp.factor_list(Phi)[1] if key(f) not in TRI and key(f) not in PARF]
rnd = random.Random(20261216 + 10*lab[0] + lab[1]); good = True
if not others: print(f'lab {lab}: no OTHER factor: every zero of Phi has three corners in line or two parallel sides: no lean')
for f in others:
    degs = {x: sp.Poly(f, x).degree() for x in PAR}; xv = min([x for x in PAR if degs[x] >= 1], key=lambda x: (degs[x], PAR.index(x)))
    print(f'lab {lab}: factor of degree {sp.Poly(f, *PAR).total_degree()}, degrees {degs}; solved for {xv} (degree {degs[xv]})', flush=True)
    cnt = {}; found = []; fp = sp.Poly(f, xv)
    if degs[xv] == 1 and sp.Poly(f, xv).LC().is_number:   # the whole zero set at once: F1 on it, symbolic
        F1z = sp.factor(F[0].subs(xv, sp.solve(f, xv)[0]))
        print(f'  on the zero set {xv} = {sp.solve(f, xv)[0]}: F1 = {F1z}' + ('  -> only q = 0 (leans along the axes), for every member of the set' if sp.expand(F1z.subs(q, 0)) == 0 else ''), flush=True)
    if degs[xv] == 2:   # rational roots need a square discriminant: exhaustive grid with b2 = 1 (f is homogeneous in (a2, b2): the lean across the axis)
        from math import isqrt
        cl = [sp.lambdify([b1, l], c) for c in sp.Poly(f.subs(b2, 1), a2).all_coeffs()]
        from fractions import Fraction as Fr
        grid = [(Fr(i, 60), Fr(j, 60)) for i in range(-180, 181) for j in range(1, 60)]
        def sqr(x):
            if x < 0: return None
            n, d = x.numerator, x.denominator; rn, rd = isqrt(n), isqrt(d)
            return Fr(rn, rd) if rn*rn == n and rd*rd == d else None
        for B1, L in grid:
            A_, B_, C_ = [Fr(c(B1, L)) for c in cl]
            if A_ == 0: continue
            sq = sqr(B_*B_ - 4*A_*C_)
            if sq is None: continue
            for x in {(-B_ + sq)/(2*A_), (-B_ - sq)/(2*A_)}:
                m = (R_(x.numerator, x.denominator), R_(B1.numerator, B1.denominator), sp.Integer(1), R_(L.numerator, L.denominator)); st = status(m); cnt[st] = cnt.get(st, 0) + 1
                if st == 'ok': found.append(m)
        print(f'  grid b1 = i/60 (|b1| <= 3), l = j/60, b2 = 1, rational roots a2: {cnt}', flush=True); cnt = {}
        found.sort(key=lambda m: sum(len(str(x)) for x in m))
    for _ in range(N if not found else 0):
        m0 = {a2: R_(rnd.randint(1, 60), 20), b1: R_(rnd.randint(-40, 40), 20), b2: R_(rnd.randint(1, 100), 20), l: R_(rnd.randint(1, 19), 20)}
        del m0[xv]
        pl = sp.Poly(fp.as_expr().subs(m0), xv)
        if pl.degree() < 1: cnt['degenerate'] = cnt.get('degenerate', 0) + 1; continue
        rts = [x for x in sp.roots(pl, filter='Q')]
        if not rts: cnt['no rational root'] = cnt.get('no rational root', 0) + 1; continue
        for x in rts:
            m = tuple(x if p == xv else m0[p] for p in PAR); st = status(m); cnt[st] = cnt.get(st, 0) + 1
            if st == 'ok': found.append(m)
    print(f'  {N} trials: {cnt}', flush=True)
    if not found: print('  NO member found: needs a proof that the zero set misses the region (see incl_7II_stage2f_empty.py)'); continue
    for m in found[:2]:
        out, done = lean_report(m); print('\n'.join(out), flush=True); good = good and done
    m = found[0]
    cb = S2.member((lab, m))[1]
    i = PAR.index(xv); m2 = tuple(x + (R_(1, 7) if j == i else 0) for j, x in enumerate(m)); st2 = status(m2)
    cc = S2.member((lab, m2))[1]
    print(f'  control (b) Groebner member test at the member: {cb}; control (c) moved off ({xv} + 1/7, status {st2}, Phi = {Phi.subs(dict(zip(PAR, m2)))}): {cc}', flush=True)
    qline = sp.expand(F[0].subs(dict(zip(PAR, m))).subs(q, 0)) == 0   # conic = the line q = 0: the Groebner test (q != 0) must then find nothing
    good = good and cb == ([] if qline else ['CURVE']) and cc == []
print(f'FINAL {"ok" if good else "CHECK"} (lab {lab}, {time.time()-t0:.0f} s)')
