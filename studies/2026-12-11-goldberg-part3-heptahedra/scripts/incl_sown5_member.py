"""7-V own type 5 (0,1): member test of the convex candidates of incl_sown5_cand.py (c01.out). Each candidate (b1, b2) is polished by
Newton on (h1, h2) at 80 digits; at it the type-5 conditions F_i(q, r) are solved by Newton from a grid of starts (r > q^2); every
tilted solution (S != I) is checked on ALL conditions and by the TRUE type-5 conditions (incl_exact.true_check). Survey: a candidate
with a tilted solution of true residual < 1e-20 is a member to be confirmed exactly; none means the candidate is spurious for the
squeeze. With Claude (Anthropic). Usage: incl_sown5_member.py c01.out h1 h2"""
import sys, re, ast, time, itertools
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
Q = dict(C.labs)[(0, 1)]
F = [C.strip(f) for f in CT.conds(5, Q) if sp.expand(f) != 0]
F = [sp.expand(sp.numer(sp.together(f))) for f in F]
Ff = [sp.lambdify((q, r, b1, b2), f, 'mpmath') for f in F]
FJ = [[sp.lambdify((q, r, b1, b2), sp.diff(f, v), 'mpmath') for v in (q, r)] for f in F]
QS = X.squeezeS(Q)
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
    sols = []; hitI = False
    for i, j in itertools.combinations(range(len(F)), 2):
        for qs in [mp.mpf(k) / 4 for k in range(-12, 13)]:
            for rs in [qs ** 2 + mp.mpf(k) / 4 for k in (1, 2, 4, 8, 16, 32)]:
                Q0, R0 = qs, rs
                try:
                    for _ in range(80):
                        a, b = Ff[i](Q0, R0, u, v), Ff[j](Q0, R0, u, v)
                        M = mp.matrix([[FJ[i][0](Q0, R0, u, v), FJ[i][1](Q0, R0, u, v)], [FJ[j][0](Q0, R0, u, v), FJ[j][1](Q0, R0, u, v)]])
                        d = mp.lu_solve(M, mp.matrix([a, b])); Q0 -= d[0]; R0 -= d[1]
                        if mp.norm(d) < mp.mpf(10) ** -60 or abs(Q0) > 1e6: break
                except (ZeroDivisionError, ValueError): continue
                if abs(Q0) < 1e-20 and abs(R0 - 1) < 1e-20: hitI = True; continue      # control: the untilted S = I must be found
                if not (R0 > Q0 ** 2 + mp.mpf(10) ** -8): continue
                if any(abs(s_[0] - Q0) < 1e-20 and abs(s_[1] - R0) < 1e-20 for s_ in sols): continue
                res = max(abs(f(Q0, R0, u, v)) for f in Ff)
                if res > mp.mpf(10) ** -30: continue
                sols.append((Q0, R0))
        if len(sols) > 20: break
    line = f'candidate b1={mp.nstr(u, 22)} b2={mp.nstr(v, 22)} (|h| {mp.nstr(max(abs(hf[0](u, v)), abs(hf[1](u, v))), 3)}): {len(sols)} tilted solutions of all conditions; control S = I found: {hitI}'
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
