"""Generator of lean/Hepta7VI.lean (13 Dec 2026; with Claude (Anthropic); adapted from gen_t8.py): Goldberg's 7-VI,
the right prism over every convex type-6 pentagon, from the block-2 tiling in the frame of its group (scripts/t6_frame.py,
data/t6_frame.txt; coordinates divided by (t^2 + 1)(5 t^2 + 1)(t^4 + 18 t^2 + 1)).
Exact in t (sympy): the vertex stars and the copies across every side are found at t = 1/4 and every point and cone
identity used is checked as a polynomial identity in t before it is written; Lean checks them again (ring).
Writes Hepta7VI.lean in the current folder. Prints FINAL ok when every identity holds."""
import sympy as sp
t = sp.symbols('t')
X0 = -2*t*(t**4 - 14*t**2 + 1)
PL = [(-X0, t**6 - 15*t**4 - 49*t**2 - 1), (X0, -(3*t**2 + 1)*(t**4 + 18*t**2 + 1)), (X0, -(t**2 - 1)*(t**4 + 18*t**2 + 1)),
      (-2*t*(3*t**4 + 22*t**2 + 3), (t**2 - 1)*(t**4 + 18*t**2 + 1)), (-2*t*(9*t**4 + 26*t**2 + 1), -(3*t**6 + 7*t**4 + 37*t**2 + 1))]
QL = [PL[4], PL[3], (-2*t*(5*t**4 + 58*t**2 + 5), -(t**2 - 1)*(t**4 + 18*t**2 + 1)),
      (-2*t*(5*t**4 + 58*t**2 + 5), -(3*t**2 + 1)*(t**4 + 18*t**2 + 1)), (2*t*(5*t**4 - 46*t**2 - 3), t**6 - 63*t**4 - 33*t**2 - 1)]
a = 4 * t * (t**4 + 18*t**2 + 1); q = -(t**2 + 1) * (t**4 + 34*t**2 + 1)
# the rotation rho with Q_i = rho(P_i): matrix [[cs, -sn], [sn, cs]], offset tau
u0 = (PL[1][0] - PL[0][0], PL[1][1] - PL[0][1]); v0 = (QL[1][0] - QL[0][0], QL[1][1] - QL[0][1])
cs_, sn_ = sp.symbols('cs sn')
solc = sp.solve([cs_ * u0[0] - sn_ * u0[1] - v0[0], sn_ * u0[0] + cs_ * u0[1] - v0[1]], [cs_, sn_], dict=True)[0]
cs, sn = sp.factor(solc[cs_]), sp.factor(solc[sn_])
tau = (sp.together(QL[0][0] - (cs * PL[0][0] - sn * PL[0][1])), sp.together(QL[0][1] - (sn * PL[0][0] + cs * PL[0][1])))
print('rho: cs =', cs, ' sn =', sn, ' tau =', tau)
BASE = [PL, QL]
E1 = [1, 1, -1, -1]; E2 = [1, -1, -1, 1]; C1 = [0, a, 0, -a]; C2 = [0, 0, 2 * q, 2 * q]; DET = [1, -1, 1, -1]
def cell(k, x0, x1, p): return (E1[k] * p[0] + C1[k] + 2 * a * x0, E2[k] * p[1] + C2[k] + 4 * q * x1)
def zero(e): return sp.expand(e) == 0
def eqp(p, r): return zero(p[0] - r[0]) and zero(p[1] - r[1])
def cr(u, v): return u[0] * v[1] - u[1] * v[0]
def sub(p, r): return (p[0] - r[0], p[1] - r[1])
ok = True
# rotation check: Q_i = R P_i + tau
ok &= zero(sp.together(cs ** 2 + sn ** 2 - 1))
for i in range(5):
    r = (cs * PL[i][0] - sn * PL[i][1] + tau[0], sn * PL[i][0] + cs * PL[i][1] + tau[1])
    ok &= zero(sp.together(r[0] - QL[i][0])) and zero(sp.together(r[1] - QL[i][1]))
print('the rotation rho maps P to Q, cs^2 + sn^2 = 1:', ok)
if not ok: print('  FAIL rho')
copies = {}
for k in range(4):
    for b in range(2):
        for x0 in range(-2, 3):
            for x1 in range(-2, 3):
                copies[(k, b, x0, x1)] = [cell(k, x0, x1, p) for p in BASE[b]]
t0 = sp.Rational(1, 4)
def num(p): return (float(p[0].subs(t, t0)), float(p[1].subs(t, t0)))
NUM = {key: [num(p) for p in X] for key, X in copies.items()}
import math
def close(u, v): return abs(u[0] - v[0]) + abs(u[1] - v[1]) < 1e-9
LET = 'ABCDE'
# ConvexPos5 conditions: index 1..15 for (k, m) with m in k+2, k+3, k+4
COND = [(k, (k + j) % 5) for k in range(5) for j in (2, 3, 4)]
def condval(S, idx):
    k, m = COND[idx - 1]; return cr(sub(S[(k + 1) % 5], S[k]), sub(S[m], S[k]))
def find_cond(val, sign):
    # find (b, idx) with val = sign * cond(b, idx), exactly
    for b in range(2):
        for idx in range(1, 16):
            if zero(val - sign * condval(BASE[b], idx)): return b, idx
    return None
HYP = ['t', 'u']   # names of the hypotheses of P (t1..t15) and Q (u1..u15)
def pt(key, m):
    k, b, x0, x1 = key
    return f'gm {k} ({x0}) ({x1}) ({"pq"[b]}{LET[m]})'
def smem(b, m): return f't6S{"PQ"[b]}{LET[m]}'
def mem(key, m):
    k, b, x0, x1 = key
    return f't6mem (k := {k}) (b := {b}) (x0 := {x0}) (x1 := {x1}) {smem(b, m)} (by t6eq)'
def PC(key):
    k, b, x0, x1 = key
    return f'(t6PC t {k} {b} ({x0}) ({x1}))'
def subW(key):
    k, b, x0, x1 = key
    return f'(t6PC_sub_W hH {k} {b} ({x0}) ({x1}))'
def cvx(key):
    k, b, x0, x1 = key
    return f'(convex_t6PC {k} {b} ({x0}) ({x1}))'
lean_corner = []; lean_edge = []
for b in range(2):
    S = BASE[b]
    for m in range(5):
        v = S[m]; vn = num(v)
        cones = []
        for key, X in NUM.items():
            for j, z in enumerate(X):
                if close(z, vn):
                    Xs = copies[key]
                    if DET[key[0]] == 1: st, en = (j + 1) % 5, (j - 1) % 5
                    else: st, en = (j - 1) % 5, (j + 1) % 5
                    ang = math.atan2(X[st][1] - vn[1], X[st][0] - vn[0]) % (2 * math.pi)
                    cones.append((ang, key, j, st, en))
        cones.sort()
        n = len(cones)
        # exact: corner coincides, chain closes
        for (_, key, j, st, en) in cones:
            if not eqp(copies[key][j], v): print('  FAIL corner coincidence', b, m, key, j); ok = False
        for i in range(n):
            _, key, j, st, en = cones[i]; _, key2, j2, st2, en2 = cones[(i + 1) % n]
            if not eqp(copies[key][en], copies[key2][st2]): print('  FAIL chain', b, m, key, key2); ok = False
        D = [f'({pt(key, st)} - {"pq"[b]}{LET[m]})' for (_, key, j, st, en) in cones]
        lines = [f'theorem t6_c{"PQ"[b]}{LET[m]} : BallIn (t6W t H) {"pq"[b]}{LET[m]} := by',
                 '  have hc\' := hc', '  obtain ⟨t1, t2, t3, t4, t5, t6, t7, t8, t9, t10, t11, t12, t13, t14, t15⟩ := hc\'',
                 '  obtain ⟨u1, u2, u3, u4, u5, u6, u7, u8, u9, u10, u11, u12, u13, u14, u15⟩ := t6_convQ hc']
        for i in range(n):
            _, key, j, st, en = cones[i]
            val = cr(sub(copies[key][st], v), sub(copies[key][en], v))
            fb, fi = find_cond(val, 1)
            kk, mm = COND[fi - 1]; Sn = 'pq'[fb]
            qexpr = f'cr2 ({Sn}{LET[(kk + 1) % 5]} - {Sn}{LET[kk]}) ({Sn}{LET[mm]} - {Sn}{LET[kk]})'
            lines.append(f'  have c{i} : 0 < cr2 {D[i]} {D[(i + 1) % n]} := by')
            lines.append(f'    have e : cr2 {D[i]} {D[(i + 1) % n]} = {qexpr} := by t6cr')
            lines.append(f'    rw [e]; exact {HYP[fb]}{fi}')
        cl = ', '.join(f'c{i}' for i in range(n))
        lines.append(f'  refine chart_cover (n := {n - 1}) ![{", ".join(D)}] ?_ (fun d => dir{n} {" ".join(f"c{i}" for i in range(n))} d) ?_')
        lines.append(f'  · intro j; fin_cases j')
        lines.append(f'    exacts [{cl}]')
        lines.append(f'  · intro j; fin_cases j')
        ex = []
        for (_, key, j, st, en) in cones:
            ex.append(f'⟨{PC(key)}, {subW(key)}, {cvx(key)}, {mem(key, j)},\n        ⟨1, one_pos, {mem(key, st)}⟩, ⟨1, one_pos, {mem(key, en)}⟩⟩')
        lines.append('    exacts [' + ',\n      '.join(ex) + ']')
        lean_corner.append('\n'.join(lines))
        print(f'corner {"PQ"[b]}{LET[m]}: {n} cones', [(c[1], LET[c[2]]) for c in cones])
    # sides
    for i in range(5):
        V0, V1 = S[i], S[(i + 1) % 5]
        nb = None
        for key, X in copies.items():
            if key == (0, b, 0, 0): continue
            j0 = [j for j in range(5) if eqp(X[j], V0)]; j1 = [j for j in range(5) if eqp(X[j], V1)]
            if j0 and j1 and abs(j0[0] - j1[0]) in (1, 4): nb = (key, j0[0], j1[0]); break
        assert nb is not None, ('side', b, i)
        key, j0, j1 = nb
        jz = [j for j in range(5) if j not in (j0, j1)][0]
        val = cr(sub(V1, V0), sub(copies[key][jz], V0))
        fb, fi = find_cond(val, -1)
        kk, mm = COND[fi - 1]; Sn = 'pq'[fb]
        qexpr = f'cr2 ({Sn}{LET[(kk + 1) % 5]} - {Sn}{LET[kk]}) ({Sn}{LET[mm]} - {Sn}{LET[kk]})'
        rot = '.rot' * i
        hcb = 'hc' if b == 0 else '(t6_convQ hc)'
        ms = ' '.join('(' + mem((0, b, 0, 0), (i + r) % 5) + ')' for r in range(5))
        vi = f'{"pq"[b]}{LET[i]}'; vj = f'{"pq"[b]}{LET[(i + 1) % 5]}'
        lines = [f'theorem t6_d{"PQ"[b]}{LET[i]} : ∀ s : ℝ, 0 < s → s < 1 → BallIn (t6W t H) ({vi} + s • ({vj} - {vi})) := by',
                 '  intro s hs0 hs1',
                 '  have hc\' := hc', '  obtain ⟨t1, t2, t3, t4, t5, t6, t7, t8, t9, t10, t11, t12, t13, t14, t15⟩ := hc\'',
                 '  obtain ⟨u1, u2, u3, u4, u5, u6, u7, u8, u9, u10, u11, u12, u13, u14, u15⟩ := t6_convQ hc',
                 f'  refine edge_chart (P := {PC((0, b, 0, 0))}) (N := {PC(key)}) (Z := {pt(key, jz)}) {hcb}{rot}',
                 f'    {subW((0, b, 0, 0))} {cvx((0, b, 0, 0))}',
                 '    ' + ms,
                 f'    {subW(key)} {cvx(key)} ({mem(key, j0)}) ({mem(key, j1)}) ({mem(key, jz)}) ?_ hs0 hs1',
                 f'  have e : cr2 ({vj} - {vi}) ({pt(key, jz)} - {vi}) = -{qexpr} := by t6cr',
                 f'  rw [e]; linarith [{HYP[fb]}{fi}]']
        lean_edge.append('\n'.join(lines))
        print(f'side {"PQ"[b]}{LET[i]}{LET[(i + 1) % 5]}: across', key)
def L(e): return sp.sstr(sp.expand(e)).replace('**', '^')
def LR(e):
    nmr, dnm = sp.fraction(sp.together(e)); return f'({L(nmr)}) / ({L(dnm)})'
defs = []
for nm, B in (('', PL), ('q', QL)):
    for i in range(5):
        defs.append(f'def t6{nm}{LET[i]} (t : ℝ) : ℝ × ℝ := ({L(B[i][0])}, {L(B[i][1])})')
template = open('Hepta7VI.template').read()
fan = sp.factor(sp.expand(sum(cr(sub(PL[i], PL[0]), sub(PL[i + 1], PL[0])) for i in (1, 2, 3))))
dens = set()
for x in (cs, sn, tau[0], tau[1]):
    for f, _ in sp.factor_list(sp.fraction(sp.together(x))[1])[1]: dens.add(f)
nz = '; '.join(f'have h{i} : ({L(f)}) ≠ 0 := (by positivity)' for i, f in enumerate(sorted(dens, key=str)))
print('fan =', fan, ' denominators:', dens)
out = template.replace('%FAN%', '(' + L(fan) + ')').replace('%NZ%', nz).replace('%CS%', LR(cs)).replace('%SN%', LR(sn)).replace('%DEFS%', '\n'.join(defs)).replace('%TAU0%', LR(tau[0])).replace('%TAU1%', LR(tau[1]))
out = out.replace('%CORNERS%', '\n\n'.join(lean_corner)).replace('%EDGES%', '\n\n'.join(lean_edge))
convq = []
for idx in range(1, 16):
    kk, mm = COND[idx - 1]
    js = [j for j in range(1, 16) if zero(condval(QL, idx) - condval(PL, j))]
    if not js: print('  FAIL convQ', idx); ok = False; js = [idx]
    j = js[0]; k2, m2 = COND[j - 1]
    convq.append(f'    (by rw [show cr2 (qq{LET[(kk + 1) % 5]} - qq{LET[kk]}) (qq{LET[mm]} - qq{LET[kk]}) = '
                 f'cr2 (pp{LET[(k2 + 1) % 5]} - pp{LET[k2]}) (pp{LET[m2]} - pp{LET[k2]}) by t6cr]; exact t{j})')
out = out.replace('%CONVQ%', ',\n'.join(convq).replace('qq', 'q').replace('pp', 'p'))
open('Hepta7VI.lean', 'w').write(out)
print('FINAL ok' if ok else 'FINAL fail')
