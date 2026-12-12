"""Generator of lean/Hepta7IX.lean (13-14 Dec 2026; with Claude (Anthropic)): Goldberg's 7-IX, the right prism over every
James pentagon (type 9 in Goldberg's numbering), from James's tiling made exact (scripts/t9_exact.py, t9_cell.py).
Coordinates: the exact cell scaled by L = (w^2 + 1)^4 (1 + 2w - w^2) (polynomials in w = tan(D/4)).
Six pieces (the cell tiles; two mirrored), each moved only by the lattice. Charts at the 30 corners of the cell tiles and
at the junctions inside their sides (corners of neighbours); sides by strip_chart / side_split (PentaStrip.lean).
Every identity written is checked here first (sympy); Lean checks it again. Writes Hepta7IX.lean. FINAL ok when all hold."""
import math, itertools, pickle
import numpy as np, sympy as sp
exec(open('t9_cell.py').read().split("# a basis")[0])        # S, Cc, PEX, EX, cand, groups, w, I, z (exact)
def indep(u, v): return abs((u.conjugate() * v).imag) > 1e-6
e1 = cand[0]; e2 = next(x for x in cand if indep(e1[0], x[0]))
Bm = np.array([[e1[0].real, e2[0].real], [e1[0].imag, e2[0].imag]])
cell = []; seen = set()
for k, (a, b, t, c) in sorted(EX.items()):
    tn = complex(sp.N(t.subs(w, w0))); co = np.linalg.solve(Bm, [tn.real, tn.imag]); fr = tuple(np.round(co - np.floor(co + 1e-9), 6) % 1)
    if (a, b, c, fr) not in seen: seen.add((a, b, c, fr)); cell.append(k)
assert cell[0] == 0 and EX[0][:2] == (0, 0)
ok = True
def cj(e): return sp.conjugate(e).subs(sp.conjugate(w), w)
LSC = (w ** 2 + 1) ** 4 * (1 + 2 * w - w ** 2)
def poly(e):
    e = sp.cancel(sp.expand(e)); n, d = sp.fraction(e)
    assert sp.simplify(d - 1) == 0 or d.is_number, ('not polynomial', d)
    return sp.expand(e)
def RI(e): return poly(sp.re(sp.expand(e))), poly(sp.im(sp.expand(e)))
LET = 'ABCDE'
TILE = {}      # k -> {L: (x, y)} scaled, exact polynomials
MOT = {}       # k -> (m00, m01, m10, m11, tx, ty)
for k in range(6):
    a, b, t, c = EX[cell[k]]; R = sp.expand(I ** a * z ** b)
    TILE[k] = {L: RI(LSC * (R * (PEX[L] if c > 0 else cj(PEX[L])) + t)) for L in LET}
    Rr, Ri = sp.cancel(sp.re(R)), sp.cancel(sp.im(R))
    if c > 0: M = (Rr, -Ri, Ri, Rr)
    else: M = (Rr, Ri, Ri, -Rr)
    tx, ty = RI(LSC * t)
    MOT[k] = M + (tx, ty)
    for L in LET:     # motion maps the base corner to the tile corner
        X0, Y0 = TILE[0][L]
        ok &= sp.simplify(M[0] * X0 + M[1] * Y0 + tx - TILE[k][L][0]) == 0 and sp.simplify(M[2] * X0 + M[3] * Y0 + ty - TILE[k][L][1]) == 0
print('motions map the base pentagon to the six cell tiles:', ok, flush=True)
E1 = RI(LSC * e1[1]); E2 = RI(LSC * e2[1])
HAND = {k: EX[cell[k]][3] for k in range(6)}
ORDER = {k: ('ABCDE' if HAND[k] > 0 else 'AEDCB') for k in range(6)}
def cr(u, v): return sp.expand(u[0] * v[1] - u[1] * v[0])
def sub(p, q): return (sp.expand(p[0] - q[0]), sp.expand(p[1] - q[1]))
def shift(p, m, n): return (sp.expand(p[0] + m * E1[0] + n * E2[0]), sp.expand(p[1] + m * E1[1] + n * E2[1]))
COPY = {(k, m, n): {L: shift(TILE[k][L], m, n) for L in LET} for k in range(6) for m in range(-2, 3) for n in range(-2, 3)}
WV = 1 / 3
def nm(p): return (float(p[0].subs(w, WV)), float(p[1].subs(w, WV)))
NUMC = {key: {L: nm(p) for L, p in X.items()} for key, X in COPY.items()}
def close(u, v): return abs(u[0] - v[0]) + abs(u[1] - v[1]) < 1e-7
def eqp(p, q): return sp.expand(p[0] - q[0]) == 0 and sp.expand(p[1] - q[1]) == 0
# ConvexPos5 terms of the base, in its order
COND = [(i, (i + j) % 5) for i in range(5) for j in (2, 3, 4)]
def terms(k, key=None):
    X = COPY[key] if key else COPY[(k, 0, 0)]; o = ORDER[key[0] if key else k]
    return [cr(sub(X[o[(i + 1) % 5]], X[o[i]]), sub(X[o[mm]], X[o[i]])) for i, mm in COND]
BASE_T = terms(0)
# tile convexity from the base: each term of tile k equals a base term
CONV = {}
for k in range(6):
    tk = terms(k); idx = []
    for v in tk:
        j = next((j for j in range(15) if sp.expand(v - BASE_T[j]) == 0), None); assert j is not None, ('conv', k); idx.append(j + 1)
    CONV[k] = idx
print('convexity of the six tiles from the base terms: ok', flush=True)
# ratios: candidates s^i (1 - s)^j, s = AB / EA
s = sp.symbols('s')
SEXPR = sp.cancel(S)       # s(w) as a rational function
CANDS = []
for i in range(-2, 3):
    for j in range(-2, 3):
        CANDS.append(((i, j), sp.cancel(SEXPR ** i * (1 - SEXPR) ** j)))
def ratio_form(kappa):
    kappa = sp.cancel(kappa)
    for (i, j), e in CANDS:
        if sp.cancel(kappa - e) == 0: return (i, j)
    return None
def kstr(ij):
    i, j = ij; parts = []
    for base, e in (('t9s w', i), ('(1 - t9s w)', j)):
        if e == 0: continue
        parts.append(base if e == 1 else (f'{base} ^ {e}' if e > 0 else (f'({base})⁻¹' if e == -1 else f'({base} ^ {-e})⁻¹')))
    return ' * '.join(parts) if parts else '1'
def kproof(ij):
    i, j = ij; pr = []
    for h, e in (('hs0', i), ('hs1', j)):
        if e == 0: continue
        pr.append(h if e == 1 else (f'(pow_pos {h} {e})' if e > 0 else (f'(inv_pos.2 {h})' if e == -1 else f'(inv_pos.2 (pow_pos {h} {-e}))')))
    if not pr: return None
    out = pr[0]
    for p in pr[1:]: out = f'(mul_pos {out} {p})'
    return out
def lean_pt(key, L): k, m, n = key; return f'(gm ({m}) ({n}) (t9P{k}{L} w))'
def lean_base(k, L): return f'(t9P{k}{L} w)'
def termlean(j):
    i, mm = COND[j - 1]
    return f'cr2 (t9P0{LET[(i + 1) % 5]} w - t9P0{LET[i]} w) (t9P0{LET[mm]} w - t9P0{LET[i]} w)'
def pos_fact(val, sign=1):
    """val = sign * kappa * T_j with kappa a positive ratio form; returns (j, ij)"""
    for j in range(1, 16):
        T = BASE_T[j - 1]
        kap = sp.cancel(sign * val / T)
        ij = ratio_form(kap)
        if ij is not None: return j, ij
    return None
ATOMS = [(w ** 2 + 4 * w - 1, 'w ^ 2 + 4 * w - 1', 'hw1'), (1 - w - w ** 2, '1 - w - w ^ 2', 'hw2'),
         (1 + 2 * w - w ** 2, '1 + 2 * w - w ^ 2', 'p3'), (w ** 2 + 1, 'w ^ 2 + 1', 'p4'), (w, 'w', 'p5')]
def mono_raw(e):
    """e = c * prod atoms^k (c rational, any sign): (c, factor texts, factor proofs) or None"""
    c, fl = sp.factor_list(sp.factor(e)); txt = []; prf = []
    for f, k in fl:
        hit = None
        for A, At, Ah in ATOMS:
            if sp.expand(f - A) == 0: hit = (At, Ah, 1)
            elif sp.expand(f + A) == 0: hit = (At, Ah, -1)
        if hit is None: return None
        At, Ah, sg = hit; c = c * sg ** k
        txt.append(f'({At})' if k == 1 else f'({At}) ^ {k}'); prf.append(Ah if k == 1 else f'(pow_pos {Ah} {k})')
    return c, txt, prf
def mono_fin(c, txt, prf):
    ct = sp.sstr(c); txt = [f'({ct} : ℝ)'] + txt; prf = [f'(by norm_num : (0 : ℝ) < {ct})'] + prf
    out = prf[0]
    for p in prf[1:]: out = f'(mul_pos {out} {p})'
    return ' * '.join(txt), out
def mono_pair(nm_, dn_):
    a_, b_ = mono_raw(nm_), mono_raw(dn_)
    if a_ is None or b_ is None: return None
    cn, cd = a_[0], b_[0]
    if cn * cd <= 0: return None
    if cn < 0: cn, cd = -cn, -cd
    return mono_fin(cn, a_[1], a_[2]), mono_fin(cd, b_[1], b_[2])
def pos_lines(name, lhs, val, sign=1):
    """Lean lines proving 0 < lhs (sign 1) or lhs < 0 (sign -1), as lhs * den = sign * num * T_j"""
    for j in range(1, 16):
        kap = sp.cancel(sign * val / BASE_T[j - 1])
        nm_, dn_ = sp.fraction(kap)
        mp = mono_pair(nm_, dn_)
        if mp is None: continue
        mn, md = mp
        rhs = f'({mn[0]}) * ({termlean(j)})'
        if sign < 0: rhs = f'-({rhs})'
        lem = 't9_pos_of' if sign > 0 else 't9_neg_of'
        rel = f'0 < {lhs}' if sign > 0 else f'{lhs} < 0'
        return [f'  have {name} : {rel} := {lem} (show {lhs} * ({md[0]}) = {rhs} by t9crp) {md[1]} {mn[1]} t{j}']
    for j in range(1, 16):
        kap = sp.cancel(sign * val / BASE_T[j - 1]); print('  j', j, sp.factor(kap))
    raise AssertionError(('no positivity form', name))
# membership proofs of an exact point p in copy key
def mem_lines(name, key, p, pexpr):
    """returns Lean lines proving pexpr ∈ PC key; p exact; uses corners or a side with a ratio"""
    X = COPY[key]
    for L in LET:
        if eqp(p, X[L]): return [f'  have {name} : {pexpr} ∈ t9PC w {key[0]} ({key[1]}) ({key[2]}) := t9mem t9S{key[0]}{L} (by t9eq)']
    o = ORDER[key[0]]
    for i in range(5):
        A_, B_ = X[o[i]], X[o[(i + 1) % 5]]
        d = sub(B_, A_); q = sub(p, A_)
        if sp.cancel(cr(d, q)) != 0: continue
        lam = sp.cancel((q[0] * d[0] + q[1] * d[1]) / (d[0] ** 2 + d[1] ** 2))
        lv = float(lam.subs(w, WV))
        if not (1e-9 < lv < 1 - 1e-9): continue
        ij = ratio_form(lam); ij1 = ratio_form(1 - lam)
        assert ij and ij1, ('ratio', key, lam)
        return [f'  have {name} : {pexpr} ∈ t9PC w {key[0]} ({key[1]}) ({key[2]}) :=',
                f'    seg_mem (convex_t9PC {key[0]} ({key[1]}) ({key[2]})) (t9mem t9S{key[0]}{o[i]} (by t9eq)) (t9mem t9S{key[0]}{o[(i + 1) % 5]} (by t9eq))',
                f'      ({kproof(ij)}).le (by have := {kproof(ij1)}; have e : {kstr(ij1)} = 1 - {kstr(ij)} := (by t9cr); linarith)',
                f'      (show {pexpr} = {lean_pt(key, o[i])} + ({kstr(ij)}) • ({lean_pt(key, o[(i + 1) % 5])} - {lean_pt(key, o[i])}) by t9eqf)']
    raise AssertionError(('not in copy', key))
# ----- charts round a point
def on_side(p, key):
    X = COPY[key]; o = ORDER[key[0]]; Xn = NUMC[key]; pn = nm(p)
    for i in range(5):
        A_, B_ = Xn[o[i]], Xn[o[(i + 1) % 5]]
        d = (B_[0] - A_[0], B_[1] - A_[1]); q = (pn[0] - A_[0], pn[1] - A_[1])
        tt = (q[0] * d[0] + q[1] * d[1]) / (d[0] ** 2 + d[1] ** 2)
        if 1e-6 < tt < 1 - 1e-6 and abs(d[0] * q[1] - d[1] * q[0]) / math.hypot(*d) < 1e-7: return i
    return None
charts = {}
def chart(name, p, pexpr):
    global ok
    pn = nm(p); cones = []      # (start angle, key, start point label/point, end point)
    for key, Xn in NUMC.items():
        o = ORDER[key[0]]; X = COPY[key]
        hit = [i for i in range(5) if close(Xn[o[i]], pn)]
        if hit:
            i = hit[0]; ok &= eqp(X[o[i]], p)
            cones.append((key, X[o[(i + 1) % 5]], X[o[i - 1]], o[(i + 1) % 5], o[i - 1]))
        else:
            i = on_side(p, key)
            if i is not None:
                cones.append((key, X[o[(i + 1) % 5]], X[o[(i + 3) % 5]], o[(i + 1) % 5], o[(i + 3) % 5]))
                cones.append((key, X[o[(i + 3) % 5]], X[o[i]], o[(i + 3) % 5], o[i]))
    def ang(q): return math.atan2(nm(q)[1] - pn[1], nm(q)[0] - pn[0]) % (2 * math.pi)
    cones.sort(key=lambda c: ang(c[1]))
    n = len(cones); assert n in (3, 4), (name, n)
    tot = sum(((ang(c[2]) - ang(c[1])) % (2 * math.pi)) for c in cones)
    assert abs(tot - 2 * math.pi) < 1e-7, (name, tot)
    # ray j: start direction of cone j; vector: the shortest among cones having that direction (start of j or end of j-1)
    rays = []
    for j in range(n):
        c, cprev = cones[j], cones[j - 1]
        cand_pts = [(c[1], c[0], c[3]), (cprev[2], cprev[0], cprev[4])]
        assert abs((ang(cand_pts[0][0]) - ang(cand_pts[1][0]) + math.pi) % (2 * math.pi) - math.pi) < 1e-7, (name, 'chain')
        ok &= sp.cancel(cr(sub(cand_pts[0][0], p), sub(cand_pts[1][0], p))) == 0
        best = min(cand_pts, key=lambda q: math.hypot(nm(q[0])[0] - pn[0], nm(q[0])[1] - pn[1]))
        rays.append(best)
    D = [f'({lean_pt(r[1], r[2])} - {pexpr})' for r in rays]
    lines = ['set_option maxHeartbeats 4000000 in', f'theorem t9_c{name} : BallIn (t9W w H) {pexpr} := by', '  t9hyps']
    for j in range(n):
        val = cr(sub(rays[j][0], p), sub(rays[(j + 1) % n][0], p))
        lines += pos_lines(f'c{j}', f'cr2 {D[j]} {D[(j + 1) % n]}', val)
    for j in range(n):
        key = cones[j][0]
        lines += mem_lines(f'm{j}', key, p, pexpr)
        lines += mem_lines(f'a{j}', key, rays[j][0], f'({pexpr} + (1 : ℝ) • {D[j]})')
        lines += mem_lines(f'b{j}', key, rays[(j + 1) % n][0], f'({pexpr} + (1 : ℝ) • {D[(j + 1) % n]})')
    lines.append(f'  refine chart_cover (n := {n - 1}) ![{", ".join(D)}] ?_ (fun d => dir{n} {" ".join(f"c{j}" for j in range(n))} d) ?_')
    lines.append('  · intro j; fin_cases j')
    lines.append(f'    exacts [{", ".join(f"c{j}" for j in range(n))}]')
    lines.append('  · intro j; fin_cases j')
    ex = [f'⟨_, t9PC_sub_W hH {cones[j][0][0]} ({cones[j][0][1]}) ({cones[j][0][2]}), convex_t9PC {cones[j][0][0]} ({cones[j][0][1]}) ({cones[j][0][2]}), m{j}, ⟨1, one_pos, a{j}⟩, ⟨1, one_pos, b{j}⟩⟩' for j in range(n)]
    lines.append('    exacts [' + ',\n      '.join(ex) + ']')
    charts[name] = '\n'.join(lines)
    return n
corner_names = {}
for k in range(6):
    for L in LET:
        chart(f'{k}{L}', TILE[k][L], lean_base(k, L))
print('corner charts:', len(charts), flush=True)
# ----- sides
sides = []
def neighbour(a, b, kself):
    """a copy, not the tile itself, containing the segment a b (corners or side points) and a corner strictly right"""
    an, bn = nm(a), nm(b); mid = ((an[0] + bn[0]) / 2, (an[1] + bn[1]) / 2)
    for key, Xn in NUMC.items():
        if key == (kself, 0, 0): continue
        o = ORDER[key[0]]
        def inq(q): return any(close(Xn[L], q) for L in LET) or on_side_num(q, key)
        if inq(mid) and inq(an) and inq(bn):
            for L in LET:
                zz = COPY[key][L]
                if float(cr(sub(b, a), sub(zz, a)).subs(w, WV)) < -1e-9: return key, L
    return None
def on_side_num(q, key):
    Xn = NUMC[key]; o = ORDER[key[0]]
    for i in range(5):
        A_, B_ = Xn[o[i]], Xn[o[(i + 1) % 5]]
        d = (B_[0] - A_[0], B_[1] - A_[1]); r = (q[0] - A_[0], q[1] - A_[1])
        tt = (r[0] * d[0] + r[1] * d[1]) / (d[0] ** 2 + d[1] ** 2)
        if -1e-9 < tt < 1 + 1e-9 and abs(d[0] * r[1] - d[1] * r[0]) / math.hypot(*d) < 1e-7: return True
    return False
def strip_lines(name, k, a, aexpr, b, bexpr, Wl):
    nb = neighbour(a, b, k); assert nb, (name, 'no neighbour')
    key, Zl = nb; Z = COPY[key][Zl]; Wp = TILE[k][Wl]
    L_ = [f'  -- {name}: across is copy {key}']
    L_ += mem_lines(f'{name}aP', (k, 0, 0), a, aexpr) + mem_lines(f'{name}bP', (k, 0, 0), b, bexpr)
    L_ += mem_lines(f'{name}aN', key, a, aexpr) + mem_lines(f'{name}bN', key, b, bexpr)
    L_ += pos_lines(f'{name}hW', f'cr2 ({bexpr} - {aexpr}) ({lean_base(k, Wl)} - {aexpr})', cr(sub(b, a), sub(Wp, a)))
    L_ += pos_lines(f'{name}hZ', f'cr2 ({bexpr} - {aexpr}) ({lean_pt(key, Zl)} - {aexpr})', cr(sub(b, a), sub(Z, a)), -1)
    call = (f'strip_chart (t9PC_sub_W hH {k} 0 0) (convex_t9PC {k} 0 0) {name}aP {name}bP (t9mem t9S{k}{Wl} (by t9eq)) '
            f'(t9PC_sub_W hH {key[0]} ({key[1]}) ({key[2]})) (convex_t9PC {key[0]} ({key[1]}) ({key[2]})) {name}aN {name}bN '
            f'(t9mem t9S{key[0]}{Zl} (by t9eq)) {name}hW {name}hZ')
    return L_, call
side_lemmas = []
njun = 0
for k in range(6):
    o = ORDER[k]
    for i in range(5):
        La, Lb, Lw = o[i], o[(i + 1) % 5], o[(i + 2) % 5]
        a, b = TILE[k][La], TILE[k][Lb]; an, bn = nm(a), nm(b)
        jun = []
        for key, X in COPY.items():
            for L in LET:
                q = X[L]; qn = NUMC[key][L]
                d = (bn[0] - an[0], bn[1] - an[1]); r = (qn[0] - an[0], qn[1] - an[1])
                tt = (r[0] * d[0] + r[1] * d[1]) / (d[0] ** 2 + d[1] ** 2)
                if 1e-6 < tt < 1 - 1e-6 and abs(d[0] * r[1] - d[1] * r[0]) / math.hypot(*d) < 1e-7 and not any(close(qn, nm(x[0])) for x in jun):
                    jun.append((q, key, L, tt))
        assert len(jun) <= 1, ('two junctions', k, i)
        aexpr, bexpr = lean_base(k, La), lean_base(k, Lb)
        nmn = f'{k}{La}{Lb}'
        lines = ['set_option maxHeartbeats 4000000 in', f'theorem t9_d{nmn} : ∀ t : ℝ, 0 < t → t < 1 → BallIn (t9W w H) ({aexpr} + t • ({bexpr} - {aexpr})) := by', '  t9hyps']
        if not jun:
            L_, call = strip_lines('s', k, a, aexpr, b, bexpr, Lw)
            lines += L_ + [f'  exact fun t h0 h1 => {call} h0 h1']
        else:
            njun += 1
            q, key, L, tt = jun[0]; qexpr = lean_pt(key, L)
            chart(f'J{nmn}', q, qexpr)
            tau = sp.cancel((sub(q, a)[0] * sub(b, a)[0] + sub(q, a)[1] * sub(b, a)[1]) / (sub(b, a)[0] ** 2 + sub(b, a)[1] ** 2))
            ok &= sp.cancel(cr(sub(b, a), sub(q, a))) == 0
            ij = ratio_form(tau); ij1 = ratio_form(1 - tau); assert ij and ij1, ('tau', tau)
            L1, call1 = strip_lines('p', k, a, aexpr, q, qexpr, Lw)
            L2, call2 = strip_lines('q', k, q, qexpr, b, bexpr, Lw)
            lines += L1 + L2
            lines += [f'  have hτ1 : {kstr(ij)} < 1 := by',
                      f'    have := {kproof(ij1)}; have e : {kstr(ij1)} = 1 - {kstr(ij)} := (by t9cr); linarith',
                      f'  exact side_split {kproof(ij)} hτ1 (show {qexpr} = {aexpr} + ({kstr(ij)}) • ({bexpr} - {aexpr}) by t9eqf)',
                      f'    (fun t h0 h1 => {call1} h0 h1) (t9_cJ{nmn} hH hw1 hw2 hc) (fun t h0 h1 => {call2} h0 h1)']
        side_lemmas.append('\n'.join(lines))
print('side lemmas:', len(side_lemmas), 'junctions:', njun, 'charts in all:', len(charts), flush=True)
# ----- volume
FAN = sp.expand(cr(sub(TILE[0]['B'], TILE[0]['A']), sub(TILE[0]['C'], TILE[0]['A'])) + cr(sub(TILE[0]['C'], TILE[0]['A']), sub(TILE[0]['D'], TILE[0]['A'])) + cr(sub(TILE[0]['D'], TILE[0]['A']), sub(TILE[0]['E'], TILE[0]['A'])))
DETE = sp.expand(E1[0] * E2[1] - E1[1] * E2[0])
sig = 1 if sp.expand(DETE - 3 * FAN) == 0 else (-1 if sp.expand(DETE + 3 * FAN) == 0 else 0)
print('lattice determinant = ±3 fan exactly:', sig != 0, 'sign', sig, flush=True); ok &= sig != 0
# ----- write
def Ls(e): return sp.sstr(sp.expand(e)).replace('**', '^')
def LR(e):
    e = sp.cancel(e); nmr, dnm = sp.fraction(e)
    return f'({Ls(nmr)})' if dnm == 1 else f'(({Ls(nmr)}) / ({Ls(dnm)}))'
defs = []
for k in range(6):
    for L in LET: defs.append(f'def t9P{k}{L} (w : ℝ) : ℝ × ℝ := ({Ls(TILE[k][L][0])}, {Ls(TILE[k][L][1])})')
sdefs = []
for k in range(6):
    sdefs.append('{' + ', '.join(f't9P{k}{L} w' for L in ORDER[k]) + '}')
mems = []
for k in range(6):
    for L in LET: mems.append(f'theorem t9S{k}{L} : t9P{k}{L} w ∈ t9S w {k} := by simp [t9S]')
mats = []; lifts = []; imgs = []
for k in range(6):
    m00, m01, m10, m11, tx, ty = MOT[k]
    mats.append(f'noncomputable def t9M{k} (w : ℝ) : Fin 3 → Fin 3 → ℝ := ![![{LR(m00)}, {LR(m01)}, 0], ![{LR(m10)}, {LR(m11)}, 0], ![0, 0, 1]]\n\n'
                f'theorem t9M{k}_ortho (w : ℝ) : OrthoR (t9M{k} w) := by\n  have h : (w ^ 2 + 1) ≠ 0 := (by positivity)\n'
                f'  unfold OrthoR; refine ⟨?_, ?_, ?_, ?_, ?_, ?_⟩ <;> simp [t9M{k}] <;> field_simp <;> ring')
    lifts.append(f'theorem t9g{k}_lift (c : ℝ) (p : ℝ × ℝ) : t9g w {k} (liftP c p) = liftP c\n'
                 f'    ({LR(m00)} * p.1 + {LR(m01)} * p.2 + ({Ls(tx)}), {LR(m10)} * p.1 + {LR(m11)} * p.2 + ({Ls(ty)})) := by\n'
                 f'  ext i; fin_cases i <;> simp [t9g, isoR_coord, t9M{k}, liftP] <;> ring')
    hs = '\n'.join(f'  have h{L} : t9g w {k} (liftP c (t9P0{L} w)) = liftP c (t9P{k}{L} w) := by\n'
                   f'    rw [t9g{k}_lift]; congr 1; have h : (w ^ 2 + 1) ≠ 0 := (by positivity)\n'
                   f'    ext <;> simp [t9P0{L}, t9P{k}{L}] <;> field_simp <;> ring' for L in LET)
    imgs.append(f'theorem t9img{k} (c : ℝ) : t9g w {k} \'\' (liftP c \'\' t9S w 0) = liftP c \'\' t9S w {k} := by\n'
                f'  rw [image_image]\n  simp only [t9S, Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.cons_val, Fin.isValue, image_insert_eq, image_singleton]\n{hs}\n'
                f'  rw [hA, hB, hC, hD, hE]' + ('' if HAND[k] > 0 else '\n  ext x; simp only [mem_insert_iff, mem_singleton_iff]; tauto'))
gdef = '![' + ', '.join(f'isoR (t9M{k} w) (t9M{k}_ortho w) !₂[{Ls(MOT[k][4])}, {Ls(MOT[k][5])}, 0]' for k in range(6)) + ']'
conv = []
for k in range(1, 6):
    o = ORDER[k]; parts = []
    for t_i, (i, mm) in enumerate(COND):
        j = CONV[k][t_i]
        lhs = f'cr2 (t9P{k}{o[(i + 1) % 5]} w - t9P{k}{o[i]} w) (t9P{k}{o[mm]} w - t9P{k}{o[i]} w)'
        parts.append(f'    (by rw [show {lhs} = {termlean(j)} by t9crp]; exact t{j})')
    conv.append(f'theorem t9_conv{k} (hc : ConvexPos5 (t9P0A w) (t9P0B w) (t9P0C w) (t9P0D w) (t9P0E w)) :\n'
                f'    ConvexPos5 {" ".join(f"(t9P{k}{L} w)" for L in o)} := by\n'
                f'  obtain ⟨t1, t2, t3, t4, t5, t6, t7, t8, t9, t10, t11, t12, t13, t14, t15⟩ := hc\n  exact ⟨\n' + ',\n'.join(parts) + '⟩')
pch = []
for k in range(6):
    o = ORDER[k]
    hcv = 'hc' if k == 0 else f'(t9_conv{k} hc)'
    ms = ' '.join(f'(t9mem t9S{k}{L} (by t9eq))' for L in o)
    cs_ = ' '.join(f'(t9_c{k}{L} hH hw1 hw2 hc)' for L in o)
    ds_ = ' '.join(f'(t9_d{k}{o[i]}{o[(i + 1) % 5]} hH hw1 hw2 hc)' for i in range(5))
    pch.append(f'  · exact penta_chart {hcv} (t9PC_sub_W hH {k} 0 0) (convex_t9PC {k} 0 0)\n      {ms}\n      {cs_}\n      {ds_}\n'
               f'      (by simpa [t9S, t9map] using hy)')
src = open('Hepta7IX.template').read()
rep = {'%DEFS%': '\n'.join(defs), '%SDEFS%': ', '.join(sdefs), '%E1X%': Ls(E1[0]), '%E1Y%': Ls(E1[1]), '%E2X%': Ls(E2[0]),
       '%E2Y%': Ls(E2[1]), '%MATS%': '\n\n'.join(mats), '%GDEF%': gdef, '%LIFTS%': '\n\n'.join(lifts), '%IMGS%': '\n\n'.join(imgs),
       '%MEMS%': '\n'.join(mems), '%CONV%': '\n\n'.join(conv), '%CHARTS%': '\n\n'.join(charts.values()),
       '%SIDES%': '\n\n'.join(side_lemmas), '%PCH%': '\n'.join(pch), '%FAN%': Ls(FAN), '%SIG%': '' if sig > 0 else '-', '%ABSNEG%': '' if sig > 0 else ', abs_neg',
       '%IMGLIST%': ', '.join(f't9img{k}' for k in range(6)), '%PNAMES%': ', '.join(f't9P{k}{L}' for k in range(6) for L in LET)}
for kk, v in rep.items(): src = src.replace(kk, v)
assert '%' not in src.replace('%[', ''), [l for l in src.splitlines() if '%' in l][:3]
open('Hepta7IX.lean', 'w').write(src)
print('written Hepta7IX.lean', len(src.splitlines()), 'lines')
print('FINAL ' + ('ok' if ok else 'FAIL'))
