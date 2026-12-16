"""7-V own type 5 (0,1): member test of the convex candidates of incl_sown5_cand.py (c01.out). Each candidate (b1, b2) is polished by
Newton on (h1, h2) at 80 digits; at it the type-5 conditions F_i(q, r) are solved by Newton from a grid of starts (r > q^2); every
tilted solution (S != I) is checked on ALL conditions and by the TRUE type-5 conditions (incl_exact.true_check). Survey: a candidate
with a tilted solution of true residual < 1e-20 is a member to be confirmed exactly; none means the candidate is spurious for the
squeeze. With Claude (Anthropic). Solver (16 Dec rev.): the conditions have degree <= 4 in q and r, so all common solutions come from Res_q of each pair; control: a planted solution. Usage: incl_sown5_member.py c01.out h1 h2"""
import sys, os, re, ast, time, itertools
import mpmath as mp, sympy as sp
mp.mp.dps = 80
OUT, HF = sys.argv[1], sys.argv[2:4]
sys.argv = [sys.argv[0], '5']
import incl_exact as X, incl_cad2 as C, incl_cad2_types as CT
q, r, b1, b2 = X.q, X.r, C.b1, C.b2
t0 = time.time(); pr = lambda *a: print(f'[{time.time()-t0:7.1f} s]', *a, flush=True)
txt = open(OUT).read(); cands = ast.literal_eval(txt[txt.index('CONVEX CANDIDATES:') + len('CONVEX CANDIDATES:'):].split('\n')[0].strip())
pr(f'{len(cands)} convex candidates')
B1, B2 = sp.symbols('b1 b2')
h = [sp.sympify(open(f).read().strip()) for f in HF]
hf = [sp.lambdify((B1, B2), e, 'mpmath') for e in h]
J = [[sp.lambdify((B1, B2), sp.diff(e, v), 'mpmath') for v in (B1, B2)] for e in h]
LAB = tuple(map(int, os.environ.get("LAB", "0,1").split(",")))   # labelling (env LAB, default (0,1))
Q = dict(C.labs)[LAB]
def allroots(c):
    n = len(c) - 1; M = mp.zeros(n)
    for j in range(n): M[0, j] = -c[j + 1] / c[0]
    for i in range(1, n): M[i, i - 1] = 1
    rts = mp.eig(M, left=False, right=False)
    out = []
    for z in rts:                                   # Newton polish
        z = mp.mpc(z)
        for _ in range(100):
            f, df = mp.polyval(c, z, derivative=True)
            if df == 0: break
            dz = f / df; z -= dz
            if abs(dz) < mp.mpf(10) ** -70: break
        out.append(z)
    return out
F = [C.strip(f) for f in CT.conds(5, Q) if sp.expand(f) != 0]
F = [sp.expand(sp.numer(sp.together(f))) for f in F]
Ff = [sp.lambdify((q, r, b1, b2), f, 'mpmath') for f in F]
FJ = [[sp.lambdify((q, r, b1, b2), sp.diff(f, v), 'mpmath') for v in (q, r)] for f in F]
QS = X.squeezeS(Q)
RES = {}
for i, j in itertools.combinations(range(len(F)), 2):
    RES[(i, j)] = sp.expand(sp.resultant(F[i], F[j], q)); pr(f'  Res_q(F{i}, F{j}) exact: degree r {sp.degree(RES[(i, j)], r)}')
members = 0; seen = set()
for (u0, v0) in cands:
    u, v = mp.mpf(u0), mp.mpf(v0)
    for _ in range(100):
        f1, f2 = hf[0](u, v), hf[1](u, v); M = mp.matrix([[J[0][0](u, v), J[0][1](u, v)], [J[1][0](u, v), J[1][1](u, v)]])
        try: d = mp.lu_solve(M, mp.matrix([f1, f2]))
        except ZeroDivisionError: break
        u -= d[0]; v -= d[1]
        if mp.norm(d) < mp.mpf(10) ** -70: break
    key = (mp.nstr(u, 18), mp.nstr(v, 18))
    if key in seen: continue
    seen.add(key)
    sub0 = {b1: sp.Float(mp.nstr(u, 75), 75), b2: sp.Float(mp.nstr(v, 75), 75)}
    Fn = [sp.Poly(sp.expand(f.subs(sub0)), q, r) for f in F]
    def solve_all(Fn, shift=None):
        """every common real solution (q, r) of the conditions: Res_q of each pair (degree <= 8 in r), its roots r, then q from the pair"""
        out = []
        for i, j in itertools.combinations(range(len(Fn)), 2):
            if shift is None: R = sp.Poly(sp.expand(RES[(i, j)].subs(sub0)), r)
            else: R = sp.Poly(sp.resultant(sp.Poly(Fn[i].as_expr(), q).as_expr(), sp.Poly(Fn[j].as_expr(), q).as_expr(), q, method='bezout'), r)
            cs = [mp.mpf(str(c)) for c in R.all_coeffs()]
            if len(cs) < 2 or max(abs(c) for c in cs) < mp.mpf(10) ** -50: continue
            while abs(cs[0]) < mp.mpf(10) ** -50 * max(abs(c) for c in cs): cs = cs[1:]
            for rr in allroots(cs):
                if abs(rr.imag) > mp.mpf(10) ** -20: continue
                rr = rr.real
                pq = [mp.mpf(str(c)) for c in sp.Poly(Fn[i].as_expr().subs(r, sp.Float(mp.nstr(rr, 75), 75)), q).all_coeffs()]
                while len(pq) > 1 and abs(pq[0]) < mp.mpf(10) ** -50: pq = pq[1:]
                for qq in (allroots(pq) if len(pq) > 1 else []):
                    if abs(qq.imag) > mp.mpf(10) ** -20: continue
                    qq = qq.real
                    res = max(abs(mp.mpf(str(f.as_expr().subs({q: sp.Float(mp.nstr(qq, 75), 75), r: sp.Float(mp.nstr(rr, 75), 75)})))) for f in Fn)
                    if res < mp.mpf(10) ** -25 and not any(abs(o[0] - qq) < 1e-20 and abs(o[1] - rr) < 1e-20 for o in out): out.append((qq, rr))
        return out
    # control: shift the conditions so that a chosen (q0, r0) = (3/10, 17/10) solves them all; the solver must find it
    q0, r0 = sp.Rational(3, 10), sp.Rational(17, 10)
    Fs = [sp.Poly(f - f.subs({q: q0, r: r0}), q, r) for f in F]      # exact planted system, resultants exact then evaluated
    RES_s = {k: sp.expand(sp.resultant(Fs[k[0]].as_expr(), Fs[k[1]].as_expr(), q)) for k in [(0, 1)]}
    Rc = sp.Poly(sp.expand(RES_s[(0, 1)].subs(sub0)), r)
    csc = [mp.mpf(str(c)) for c in Rc.all_coeffs()]
    ctl = [z.real for z in allroots(csc) if abs(z.imag) < 1e-20]
    hitI = any(abs(b_ - mp.mpf(17) / 10) < mp.mpf(10) ** -20 for b_ in ctl)
    sols = [(a_, b_) for a_, b_ in solve_all(Fn) if b_ > a_ ** 2 + mp.mpf(10) ** -8 and not (abs(a_) < 1e-20 and abs(b_ - 1) < 1e-20)]
    line = f'candidate b1={mp.nstr(u, 22)} b2={mp.nstr(v, 22)} (|h| {mp.nstr(max(abs(hf[0](u, v)), abs(hf[1](u, v))), 3)}): {len(sols)} tilted solutions of all conditions; control (planted solution found): {hitI}'
    for (Q0, R0) in sols:
        sub = {b1: sp.Float(mp.nstr(u, 70), 70), b2: sp.Float(mp.nstr(v, 70), 70), q: sp.Float(mp.nstr(Q0, 70), 70), r: sp.Float(mp.nstr(R0, 70), 70)}
        Zt = [sp.N(z.subs(sub), 60) for z in QS]
        if sum(sp.im(sp.conjugate(Zt[k]) * Zt[(k + 1) % 5]) for k in range(5)) < 0: Zt = [sp.conjugate(z) for z in Zt]
        tr = X.true_check(5, Zt); mp.mp.dps = 80
        ok = tr < mp.mpf(10) ** -20; members += ok
        line += f'\n    q={mp.nstr(Q0, 15)} r={mp.nstr(R0, 15)} true residual {mp.nstr(tr, 4)}' + ('  MEMBER (to confirm exactly)' if ok else '')
    pr(line)
pr(f'{len(seen)} distinct candidates after polishing; tilted type-5 members by the true check: {members}')
print('FINAL ok (survey; read by hand)')
