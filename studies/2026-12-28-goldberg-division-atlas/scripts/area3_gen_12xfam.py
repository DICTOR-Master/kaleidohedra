"""Area 3 Lean (29 Dec 2026): writes lean/Area3XFam.lean (and later parts): Goldberg's 12-X and 12-X-0 for EVERY inner point P
of the triangle and every 0 <= d <= L, as one tiling with symbolic parameters (a, b, L, d). Method of Part III's 7-XXIX
(tiling_of_cells): six placed copies and a lattice; every pair of copies is separated by a plane (found here on exact samples,
proved in Lean for all parameters; the products of the constraints that linarith needs are found by a linear programme);
the volume from below by 18 tetrahedra. Run on the compute host. With Claude (Anthropic)."""
import os, sys, itertools, math, random
from fractions import Fraction as Fr
import sympy as sp
from scipy.optimize import linprog
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, HERE)
from area3_12xfam_lib import *
a, b, L, d = sp.symbols('a b L d'); VARS = (a, b, L, d)
GEN = [a, b, 1 - a - b, d, L - d, L]; GH = ['ha', 'hb', 'hc', 'hd', 'he', 'hL']; GSTRICT = [True, True, True, False, False, True]
HYP = '(ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L)'; HARGS = 'ha hb hc hd he hL'
def lean(e):
    """a polynomial with rational coefficients as Lean text"""
    P = sp.Poly(sp.expand(e), *VARS); out = []
    for mon, c in sorted(P.terms(), reverse=True):
        c = sp.Rational(c); f = [f'{v}' if k == 1 else f'{v} ^ {k}' for v, k in zip(VARS, mon) if k]
        cs = str(abs(c.p)) if c.q == 1 else f'({abs(c.p)} / {c.q})'
        t = ' * '.join(([cs] if (abs(c) != 1 or not f) else []) + f); out.append(('- ' if c < 0 else '+ ') + t)
    if not out: return '0'
    s = ' '.join(out); return s[2:] if s.startswith('+ ') else '-' + s[2:]
def vec(v): return '!₂[' + ', '.join(lean(x) for x in v) + ']'
MONS = {}
def mons(D):
    if D not in MONS:
        M = []
        for k in range(D + 1):
            for cb in itertools.combinations_with_replacement(ALLOW, k): M.append(cb)
        MONS[D] = [(cb, sp.Poly(sp.expand(sp.prod([GEN[i] for i in cb])), *VARS).as_dict()) for cb in M]
    return MONS[D]
def cert(p, strict=False):
    """monomials (tuples of generator indices) whose nonnegative combination is p; None if not found"""
    P = sp.Poly(sp.expand(p), *VARS)
    if P.is_zero: return None if strict else []
    for D in range(max(P.total_degree(), 1), 5):
        M = mons(D); keys = sorted(set(P.as_dict()) | {k for _, dd in M for k in dd}); idx = {k: i for i, k in enumerate(keys)}
        A = [[0.0] * len(M) for _ in keys]; rhs = [0.0] * len(keys)
        for j, (_, dd) in enumerate(M):
            for k, c in dd.items(): A[idx[k]][j] = float(c)
        for k, c in P.as_dict().items(): rhs[idx[k]] = float(c)
        st = [1.0 if all(GSTRICT[i] for i in cb) else 0.0 for cb, _ in M]
        kw = dict(A_ub=[[-s for s in st]], b_ub=[-1e-3]) if strict else {}
        r = linprog([1.0] * len(M), A_eq=A, b_eq=rhs, bounds=(0, None), method='highs', **kw)
        if r.status == 0: return [M[j][0] for j in range(len(M)) if r.x[j] > 1e-9]
    return None
def term(cb):
    if len(cb) < 2: return None
    strict = all(GSTRICT[i] for i in cb); f = 'mul_pos' if strict else 'mul_nonneg'
    h = [GH[i] if (strict or not GSTRICT[i]) else GH[i] + '.le' for i in cb]; t = h[0]
    for x in h[1:]: t = f'{f} ({t}) {x}' if ' ' in t else f'{f} {t} {x}'
    return t
def hints(sup): 
    ts = [t for t in (term(cb) for cb in sup) if t]; return 'linarith' + (' [' + ', '.join(ts) + ']' if ts else '')
FAIL = []
def prove(p, what, strict=False):
    s = cert(p, strict)
    if s is None: FAIL.append(what); return 'nlinarith [mul_pos ha hb, mul_pos ha hc, mul_pos hb hc, mul_nonneg hd he, mul_pos ha hL, mul_pos hb hL, mul_pos hc hL]'
    return hints(s)
C = corners(a, b, L, d)
def movedS(k, x):  # x numeric or symbols
    t = add((x[0] + 2*x[1] + 4*L*x[2], -2*x[0] - x[1] + 4*L*x[2], x[0] - x[1] + 4*L*x[2]), trans(k, L)); return [add(t, mv(LIN[k], v)) for v in C]
RC = 'rcases hv with ' + ' | '.join(['rfl'] * 14)
def nz(n):
    """a proof that the vector n (polynomial entries) is not zero"""
    for i, comp in list(enumerate(n)) + [(3, sum(n))]:
        comp = sp.expand(comp); lem = f'ne_zero_of_coord {i}' if i < 3 else 'ne_zero_of_sum'
        if comp.is_number and comp != 0: return f'({lem} (by simp <;> norm_num))'
        for sg, nm in ((1, 'ne_of_gt'), (-1, 'ne_of_lt')):
            s = cert(sg * comp, True)
            if s is not None: return f'({lem} ({nm} (by simp <;> {hints(s)})))'
    FAIL.append(('nz', n)); return 'sorry'
def sep_proof(n, c, D, what, k):
    """lines of the proof of volume (cellX ∩ xCopy k ..) = 0 from the plane n . z = c (C below, the copy D above)"""
    out = ['  unfold cellX xCopy', f'  refine sep_null {vec(n)} {nz(n)} ({lean(c)}) ?_ ?_', '  · intro v hv', '    simp only [xPts, mem_insert_iff, mem_singleton_iff] at hv', '    ' + RC + ' <;> rw [x_inner]']
    for i, v in enumerate(C): out.append('    · ' + prove(c - dot(n, v), (what, 'C', i)))
    out += ['  · rintro _ ⟨v, hv, rfl⟩', '    simp only [xPts, mem_insert_iff, mem_singleton_iff] at hv', '    ' + RC + f' <;> simp only [xT] <;> rw [xmv{k}, x_inner]']
    for i, v in enumerate(D): out.append('    · ' + prove(dot(n, v) - c, (what, 'D', i)))
    return out
# ---- near pairs: window and recipes (exact samples), as in the feasibility run
random.seed(1); S = []
for _ in range(40):
    aa = Fr(random.randint(1, 97), 100); bb = Fr(random.randint(1, 99 - int(aa*100)), 100); LL = Fr(random.randint(1, 30), 10); S.append((aa, bb, LL, LL * Fr(random.randint(0, 20), 20)))
S += [(Fr(1,100), Fr(1,100), 1, 1), (Fr(98,100), Fr(1,100), 1, 1), (Fr(1,100), Fr(98,100), 1, Fr(1,2)), (Fr(1,3), Fr(1,3), 1, 1), (Fr(1,3), Fr(1,3), 1, 0)]
PH = [(0, -1, 1), (1, 0, -1)]
def rng(k, r):
    vals = []
    for (aa, bb) in [(Fr(0), Fr(0)), (Fr(1), Fr(0)), (Fr(0), Fr(1))]: vals += [dot(PH[r], v) for v in moved(k, (0, 0, 0), corners(aa, bb, 1, 0), 1)]
    return min(vals), max(vals)
WIN = {k: [(math.floor(Fr(rng(0, r)[0] - rng(k, r)[1], 3)), math.ceil(Fr(rng(0, r)[1] - rng(k, r)[0], 3))) for r in range(2)] for k in range(6)}
EE = [(0,0,0),(1,-1,0),(1,0,-1)]; FIXN = [cross(N, sub(EE[j], EE[i])) for i, j in ((0,1),(1,2),(2,0))]
SC = [(s, corners(*s)) for s in S]
def sepd(n, c, Cn, Dn):
    if max(dot(n, v) for v in Cn) <= c <= min(dot(n, v) for v in Dn): return 1
    if max(dot(n, v) for v in Dn) <= c <= min(dot(n, v) for v in Cn): return -1
    return 0
def find(k, x):
    Ds = [moved(k, x, Cn, s[2]) for s, Cn in SC]
    for n in FIXN:
        for c in range(-15, 16):
            sg = {sepd(n, c, Cn, Dn) for (s, Cn), Dn in zip(SC, Ds)}
            if len(sg) == 1 and 0 not in sg: s = sg.pop(); return (sc(s, n), s * c)
    for tri in SIDE + TOP + BOT:
        sg = set()
        for (s, Cn), Dn in zip(SC, Ds):
            n = cross(sub(Cn[tri[1]], Cn[tri[0]]), sub(Cn[tri[2]], Cn[tri[0]])); sg.add(sepd(n, dot(n, Cn[tri[0]]), Cn, Dn))
        if len(sg) == 1 and 0 not in sg:
            s = sg.pop(); n = tuple(sp.expand(s * x) for x in cross(sub(C[tri[1]], C[tri[0]]), sub(C[tri[2]], C[tri[0]]))); return (n, sp.expand(dot(n, C[tri[0]])))
    raise SystemExit(f'no plane for {k} {x}')
PRE = open(os.path.join(HERE, 'area3_12xfam_prelude.lean')).read()
def part1():
    T = [PRE]; pts = ',\n    '.join(vec(v) for v in C)
    T.append(f'''/-- the 14 corners of the cell: `E_i ± L N`, `O_ij ± (L - d) N`, `P ± (L + d) N` (`N = (1, 1, 1)`) -/
def xPts : Set Space :=
  {{{pts}}}

/-- **the cell of Goldberg's 12-X** (`d = L`: 12-X-0) with inner point `P = a E₂ + b E₃` -/
def cellX : Set Space := convexHull ℝ (xPts a b L d)

/-- the copy `k`, moved by the lattice vector with coordinates `x0, x1, x2` -/
def xCopy (k : Fin 6) (x0 x1 x2 : ℝ) : Set Space := convexHull ℝ ((fun z => xT L x0 x1 x2 + xFam L k z) '' xPts a b L d)

variable {{a b L d}}
''')
    x0, x1, x2 = sp.symbols('x0 x1 x2'); glue = []
    def lemma(name, k, xs, extra, n, c, D, pre=''):
        T.append(f'theorem {name} {HYP} {extra}:\n    volume (cellX a b L d ∩ xCopy a b L d {k} {xs}) = 0 := by\n' + pre + '\n'.join(sep_proof(n, c, D, name)) + '\n')
    for k in range(6):
        up = k >= 3; g = [f'  · -- copy {k}']
        # layers
        D = movedS(k, (0, 0, 0)); X2 = 12 * L   # N . xT = 12 L x2: proved with the product L * (x2 - bound)
        def lay(name, hyp, hintexpr, n, bound):
            # corners of D: N.v = 12 L x2 + base; write x2 = bound + s, s >= 0, with the product L * s as a hint
            out = [f'theorem {name} {HYP} (x0 x1 x2 : ℝ) (h : {hyp}) :\n    volume (cellX a b L d ∩ xCopy a b L d {k} x0 x1 x2) = 0 := by',
                   f'  have hp : 0 ≤ L * ({hintexpr}) := mul_nonneg hL.le (by linarith)',
                   '  unfold cellX xCopy', f'  refine sep_null {vec(n)} (ne_zero_of_coord 0 (by simp)) (3 * L + 3 * d) ?_ ?_', '  · intro v hv', '    simp only [xPts, mem_insert_iff, mem_singleton_iff] at hv',
                   '    ' + RC + ' <;> rw [x_inner] <;> linarith', '  · rintro _ ⟨v, hv, rfl⟩', '    simp only [xPts, mem_insert_iff, mem_singleton_iff] at hv',
                   '    ' + RC + f' <;> simp only [xT] <;> rw [xmv{k}, x_inner] <;> linarith', '']
            T.append('\n'.join(out))
        lay(f'xlayU_{k}', '1 ≤ x2', 'x2 - 1', (1, 1, 1), 1)
        lo = -2 if up else -1
        lay(f'xlayD_{k}', f'x2 ≤ {lo}', f'{lo} - x2', (-1, -1, -1), lo)
        # far
        for r in range(2):
            loC, hiC = rng(0, r); lo_k, hi_k = rng(k, r); wm, wp = WIN[k][r]; xr = ['x0', 'x1'][r]
            for nm, hyp, n, c in ((f'xfar{r}p_{k}', f'{wp} ≤ {xr}', PH[r], hiC), (f'xfar{r}m_{k}', f'{xr} ≤ {wm}', sc(-1, PH[r]), -loC)):
                T.append('\n'.join([f'theorem {nm} {HYP} (x0 x1 x2 : ℝ) (h : {hyp}) :\n    volume (cellX a b L d ∩ xCopy a b L d {k} x0 x1 x2) = 0 := by',
                   '  unfold cellX xCopy', f'  refine sep_null {vec(n)} (ne_zero_of_coord {r + 1 if r == 0 else 0} (by simp)) ({c}) ?_ ?_', '  · intro v hv', '    simp only [xPts, mem_insert_iff, mem_singleton_iff] at hv',
                   '    ' + RC + ' <;> rw [x_inner] <;> linarith', '  · rintro _ ⟨v, hv, rfl⟩', '    simp only [xPts, mem_insert_iff, mem_singleton_iff] at hv',
                   '    ' + RC + f' <;> simp only [xT] <;> rw [xmv{k}, x_inner] <;> linarith', '']))
        # near
        (l0, h0), (l1, h1) = WIN[k]
        z2 = [0, -1] if up else [0]
        cs2 = ['1 ≤ x 2', f'x 2 ≤ {lo}'] + [f'x 2 = {v}' for v in z2]
        g.append(f'    rcases (by omega : {" ∨ ".join(cs2)}) with h2 | h2 | ' + ' | '.join(['h2'] * len(z2)))
        g.append(f'    · exact xlayU_{k} {HARGS} _ _ _ (by exact_mod_cast h2)'); g.append(f'    · exact xlayD_{k} {HARGS} _ _ _ (by exact_mod_cast h2)')
        for v2 in z2:
            r0 = list(range(l0 + 1, h0)); r1 = list(range(l1 + 1, h1))
            g.append(f'    · rcases (by omega : {h0} ≤ x 0 ∨ x 0 ≤ {l0} ∨ ' + ' ∨ '.join(f'x 0 = {v}' for v in r0) + ') with h0 | h0 | ' + ' | '.join(['h0'] * len(r0)))
            g.append(f'      · exact xfar0p_{k} {HARGS} _ _ _ (by exact_mod_cast h0)'); g.append(f'      · exact xfar0m_{k} {HARGS} _ _ _ (by exact_mod_cast h0)')
            for v0 in r0:
                g.append(f'      · rcases (by omega : {h1} ≤ x 1 ∨ x 1 ≤ {l1} ∨ ' + ' ∨ '.join(f'x 1 = {v}' for v in r1) + ') with h1 | h1 | ' + ' | '.join(['h1'] * len(r1)))
                g.append(f'        · exact xfar1p_{k} {HARGS} _ _ _ (by exact_mod_cast h1)'); g.append(f'        · exact xfar1m_{k} {HARGS} _ _ _ (by exact_mod_cast h1)')
                for v1 in r1:
                    if k == 0 and (v0, v1, v2) == (0, 0, 0):
                        g.append('        · exact absurd ⟨rfl, by funext i; fin_cases i <;> first | exact h0 | exact h1 | exact h2⟩ hx'); continue
                    nm = f'xnear_{k}_{v0 + 5}{v1 + 5}{v2 + 5}'; n, c = find(k, (v0, v1, v2)); D = movedS(k, (v0, v1, v2))
                    T.append(f'theorem {nm} {HYP} (x0 x1 x2 : ℝ) (e0 : x0 = {v0}) (e1 : x1 = {v1}) (e2 : x2 = {v2}) :\n    volume (cellX a b L d ∩ xCopy a b L d {k} x0 x1 x2) = 0 := by\n  subst e0 e1 e2\n' + '\n'.join(sep_proof(n, c, D, nm, k)) + '\n')
                    g.append(f'        · exact {nm} {HARGS} _ _ _ (by rw [h0]; norm_num) (by rw [h1]; norm_num) (by rw [h2]; norm_num)')
        glue += g
    T.append(f'''/-- **the cell meets no other copy in more than a null set** (layers, far translates, 48 near copies) -/
theorem xbase {HYP} (k : Fin 6) (x : Fin 3 → ℤ) (hx : ¬ (k = 0 ∧ x = 0)) :
    volume (cellX a b L d ∩ xCopy a b L d k (x 0) (x 1) (x 2)) = 0 := by
  fin_cases k
''' + '\n'.join(glue) + '\n\nend XFam\n\nend GoldbergRevisited\n')
    return '\n'.join(T)
HEAD2 = """import {imp}
/-! # Area 3 (29 Dec 2026): 12-X for every inner point, {what} (written by `scripts/area3_gen_12xfam.py`; see `Area3XFam.lean`).
With Claude (Anthropic). -/
set_option linter.unusedVariables false
set_option linter.unusedTactic false
set_option linter.unreachableTactic false
namespace GoldbergRevisited
open Set MeasureTheory
open scoped Pointwise

section XFam
"""
def part2():
    """the volume from below: 18 tetrahedra (three in each of the six prisms over E_i E_j P and E_i E_j O_ij)"""
    tris = [(0, 1, 6), (1, 2, 6), (2, 0, 6), (0, 1, 3), (1, 2, 4), (2, 0, 5)]; tets = []; own = []
    for ti, (A, B, Cc) in enumerate(tris):
        tets += [(A + 7, B + 7, Cc + 7, A), (B + 7, Cc + 7, A, B), (Cc + 7, A, B, Cc)]; own += [ti] * 3
    T = [HEAD2.format(imp='Area3XFam', what='the volume of the cell from below (18 tetrahedra)'), 'variable (a b L d : ℝ)\n']
    det3 = lambda u, v, w: sp.expand(u[0]*(v[1]*w[2]-v[2]*w[1]) - u[1]*(v[0]*w[2]-v[2]*w[0]) + u[2]*(v[0]*w[1]-v[1]*w[0]))
    s0 = S[0]; num = lambda e: sp.sympify(e).subs(dict(zip(VARS, s0))); V = []
    for i, t in enumerate(tets):
        T.append(f'def xTet{i} : Set Space := convexHull ℝ {{' + ', '.join(vec(C[j]) for j in t) + '}')
    T.append('\nvariable {a b L d}\n')
    for i, t in enumerate(tets):
        p_, q_, r_, s_ = [C[j] for j in t]; dt = det3(sub(q_, p_), sub(r_, q_), sub(s_, r_)); sg = 1 if num(dt) >= 0 else -1; V.append(sp.expand(sg * dt / 6))
        ab = "abs_of_nonneg" if sg > 0 else "abs_of_nonpos"; pr = prove(sg * dt, ("vol", i))
        T.append(f'theorem xTet{i}_vol {HYP} : ENNReal.ofReal ({lean(V[-1])}) ≤ volume (xTet{i} a b L d) := tet_vol (by\n  rw [sub6_mk3, sub6_mk3, sub6_mk3, rdet6_mk3, {ab} (by {pr})]; ring)')
        T.append(f'theorem xTet{i}_sub : xTet{i} a b L d ⊆ cellX a b L d := by\n  unfold xTet{i} cellX; apply convexHull_min _ (convex_convexHull ℝ _)\n  intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv\n  rcases hv with rfl | rfl | rfl | rfl <;> exact subset_convexHull ℝ _ (by simp [xPts])\n')
    assert sp.expand(sum(V) - 6 * L) == 0
    vert = [(0, 1), (1, 2), (2, 0), (0, 6), (1, 6), (2, 6)]
    def cands(i, j):
        out = [('v', u, v) for u, v in vert]
        if own[i] == own[j]:
            six = sorted({x for k in range(18) if own[k] == own[i] for x in tets[k]}); out += [('p',) + tr for tr in itertools.combinations(six, 3)]
        return out
    def plane(cd, Cn):
        if cd[0] == 'v': n = cross(N, sub(Cn[cd[2]], Cn[cd[1]])); return n, dot(n, Cn[cd[1]])
        n = cross(sub(Cn[cd[2]], Cn[cd[1]]), sub(Cn[cd[3]], Cn[cd[1]])); return n, dot(n, Cn[cd[1]])
    for j in range(18):
        for i in range(j):
            got = None
            for cd in cands(i, j):
                sg = set()
                for s_, Cn in SC:
                    n, c = plane(cd, Cn); sg.add(sepd(n, c, [Cn[x] for x in tets[i]], [Cn[x] for x in tets[j]]))
                if len(sg) == 1 and 0 not in sg: got = (cd, sg.pop()); break
            if got is None: raise SystemExit(f'no plane for tets {i} {j}')
            n, c = plane(got[0], C); n = tuple(sp.expand(got[1] * x) for x in n); c = sp.expand(got[1] * c)
            lines = [f'theorem xts_{i}_{j} {HYP} : volume (xTet{i} a b L d ∩ xTet{j} a b L d) = 0 := by', f'  unfold xTet{i} xTet{j}',
                     f'  refine sep_null {vec(n)} {nz(n)} ({lean(c)}) ?_ ?_ <;>', '    (intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [x_inner])']
            lines += ['  · ' + prove(c - dot(n, C[x]), ('ts', i, j)) for x in tets[i]] + ['  · ' + prove(dot(n, C[x]) - c, ('ts', i, j)) for x in tets[j]]
            T.append('\n'.join(lines) + '\n')
    def nul(j):
        t = f'xts_0_{j} {HARGS}'
        for i in range(1, j): t = f'null_union ({t}) (xts_{i}_{j} {HARGS})'
        return t
    un = 'xTet0 a b L d'
    L_ = ['set_option maxHeartbeats 4000000 in', '/-- **the volume of the cell is at least `6 L`** (a sixth of the lattice cell) -/', f'theorem cellX_volume {HYP} : ENNReal.ofReal (6 * L) ≤ volume (cellX a b L d) := by']
    for j in range(1, 18): L_.append(f'  have n{j} : volume (({un}) ∩ xTet{j} a b L d) = 0 := {nul(j)}'); un += f' ∪ xTet{j} a b L d'
    hsb = 'xTet0_sub'
    for i in range(1, 18): hsb = f'union_subset ({hsb}) xTet{i}_sub'
    L_.append(f'  have hsub : {un} ⊆ cellX a b L d := {hsb}')
    L_.append('  have hs : ∀ (x y : ℝ) (z : ENNReal), ENNReal.ofReal x ≤ z → ENNReal.ofReal (x + y) ≤ z + ENNReal.ofReal y :=\n    fun x y z hxz => ENNReal.ofReal_add_le.trans (by gcongr)')
    sm = ' + '.join(f'({lean(v)})' for v in V); se = ' + '.join(f'ENNReal.ofReal ({lean(v)})' for v in V)
    L_.append(f'  have hsum : ENNReal.ofReal (6 * L) ≤ {se} := by\n    rw [show (6 * L) = {sm} by ring]\n    exact ' + 'hs _ _ _ (' * 17 + 'le_rfl' + ')' * 17)
    L_.append('  refine hsum.trans (le_trans ?_ (measure_mono hsub))')
    e = f'xTet0_vol {HARGS}'
    for j in range(1, 18): e = f'union_ge (tet_meas _ _ _ _) n{j} ({e}) (xTet{j}_vol {HARGS})'
    L_.append('  exact ' + e)
    T.append('\n'.join(L_) + '\n\nend XFam\n\nend GoldbergRevisited\n'); return '\n'.join(T)
def part3():
    """the 36 reductions g_k C ∩ (t + g_k' C) = g_k (C ∩ (t'' + g_k'' C)) and the tiling"""
    M3 = lambda A: sp.Matrix(A); B = sp.Matrix([[1, 2, 4], [-2, -1, 4], [1, -1, 4]])   # columns: the basis at L = 1
    T = [HEAD2.format(imp='Area3XFamVol', what='the tiling'), 'variable {a b L d : ℝ}\n', open(os.path.join(HERE, 'area3_12xfam_reduce.lean')).read()]
    glue = []; tk = lambda i: sp.Matrix([0, 0, 0]) if i < 3 else sp.Matrix([2, 2, 2])
    for k in range(6):
        for k2 in range(6):
            Ai = M3(LIN[k]).inv(); A3 = Ai * M3(LIN[k2]); k3 = [i for i in range(6) if M3(LIN[i]) == A3][0]
            Mx = B.inv() * Ai * B; m = B.inv() * (Ai * (tk(k2) - tk(k)) - tk(k3))
            assert all(x.is_integer for x in list(Mx) + list(m))
            xs = sp.symbols('X0 X1 X2'); ent = []
            for r in range(3):
                e = sum(Mx[r, c] * xs[c] for c in range(3)) + m[r]; ent.append(str(e).replace('X0', 'x 0').replace('X1', 'x 1').replace('X2', 'x 2').replace('*', ' * '))
            y = '![' + ', '.join(ent) + ']'
            if k == k2: nt = 'by\n    rintro ⟨-, h⟩\n    have h0 := congrFun h 0; have h1 := congrFun h 1; have h2 := congrFun h 2\n    simp at h0 h1 h2\n    exact hx ⟨rfl, by funext i; fin_cases i <;> simp <;> omega⟩'
            else: nt = 'fun h => absurd h.1 (by decide)'
            T.append(f"theorem xred_{k}_{k2} {HYP} (x : Fin 3 → ℤ) (hx : ¬ (({k} : Fin 6) = {k2} ∧ x = 0)) :\n    volume (xFam L {k} '' cellX a b L d ∩ (latR (xB L) x +ᵥ xFam L {k2} '' cellX a b L d)) = 0 := by\n"
                     f"  refine xreduce {k} {k2} {k3} x _ _ _ ?_ (xbase {HARGS} {k3} {y} ({nt}))\n  intro z; rw [xlat]; simp only [xap0, xap1, xap2, xap3, xap4, xap5]\n  ext i; fin_cases i <;> simp [xT] <;> ring\n")
            glue.append(f'    · exact xred_{k}_{k2} {HARGS} x hkx')
    T.append(open(os.path.join(HERE, 'area3_12xfam_tiling.lean')).read().replace('@GLUE@', '\n'.join(glue)).replace('@HYP@', HYP).replace('@HARGS@', HARGS)); return '\n'.join(T)
ALLOW = list(range(6))
def part4():
    """Goldberg's rows in Lean (FaceData of Part IV): 12-X (0 < d < L) and 12-X-0 (d = L), every inner point"""
    global GSTRICT, ALLOW
    T = [HEAD2.format(imp='Area3XFam\nimport GoldbergRevisited.P4FamCert', what="Goldberg's rows (faces, edges, corners) by the face data of Part IV"), 'variable {a b L d : ℝ}\n']
    for nm, sub_, strict, allow, hyp, row in (
            ('cellX_faceData', {}, [True] * 6, list(range(6)), '(ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 < d) (he : 0 < L - d) (hL : 0 < L)', '14 12 24 [(4, 12), (3, 0)] [(4, 6), (3, 8)]'),
            ('cellX0_faceData', {d: L}, [True, True, True, False, False, True], [0, 1, 2, 5], '(ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hL : 0 < L)', '11 12 21 [(4, 6), (3, 6)] [(4, 9), (3, 2)]')):
        GSTRICT = strict; ALLOW = allow; MONS.clear()
        sb = lambda e: sp.expand(sp.sympify(e).subs(sub_))
        Vs = []
        for v in C:
            v = tuple(sb(x) for x in v)
            if v not in Vs: Vs.append(v)
        Ns = []
        for tri in PLANES:
            p0, p1, p2 = [tuple(sb(x) for x in C[i]) for i in tri]
            if p1 == p0 or p2 == p0 or p1 == p2:   # a side face of 12-X-0: the two O corners coincide; take the other E corner
                alt = [tuple(sb(x) for x in C[i]) for i in (tri[0], tri[1], tri[2], tri[0] + 7 if tri[0] < 7 else tri[0] - 7, tri[1] + 7 if tri[1] < 7 else tri[1] - 7)]
                pts = []
                for q in alt:
                    if q not in pts: pts.append(q)
                p0, p1, p2 = pts[:3]
            n = cross(sub(p1, p0), sub(p2, p0)); n = tuple(sp.expand(x) for x in n); c = sp.expand(dot(n, p0))
            s0 = {a: Fr(1, 5), b: Fr(1, 3), L: 3, d: 1}; s0.update({k: v.subs(s0) if hasattr(v, 'subs') else v for k, v in sub_.items()})
            if max(sp.expand(dot(n, v) - c).subs(s0) for v in Vs) > 0: n = tuple(-x for x in n); c = -c
            Ns.append((n, c))
        Sl = [[sp.expand(c - dot(n, v)) for (n, c) in Ns] for v in Vs]; I = [[s == 0 for s in r] for r in Sl]
        nv, nf = len(Vs), len(Ns); pos = {}; haves = []
        for r in Sl:
            for s in r:
                if s != 0 and s not in pos:
                    pos[s] = f's{len(pos)}'; haves.append(f'  have {pos[s]} : (0:ℝ) < {lean(s)} := by {prove(s, (nm, "slack"), True)}')
        W = []
        for j in range(nf):
            on = [i for i in range(nv) if I[i][j]]; got = None
            for a_, b_, c_ in itertools.permutations(on, 3):
                j1 = [k for k in range(nf) if I[a_][k] and I[b_][k] and not I[c_][k]]; j2 = [k for k in range(nf) if I[a_][k] and not I[b_][k]]
                if j1 and j2: got = (a_, b_, c_, j1[0], j2[0]); break
            assert got, j; W.append(got)
        bl = lambda x: 'true' if x else 'false'
        out = ['set_option maxHeartbeats 4000000 in', f'/-- **Goldberg\'s row of {"12-X" if not sub_ else "12-X-0"}**, for every inner point: corners, faces, edges, faces by number of corners, corners by number of faces -/',
               f'theorem {nm} {hyp} :\n    Octahedra.FaceData (cellX a b L {"d" if not sub_ else "L"}) {row} := by'] + haves
        out.append('  refine faceData_of_slack ![' + ', '.join(vec(v) for v in Vs) + ']\n    ![' + ', '.join(f'({vec(n)}, {lean(c)})' for n, c in Ns) + ']\n    ![' +
                   ', '.join('![' + ', '.join(bl(x) for x in r) + ']' for r in I) + ']\n    ![' + ', '.join('![' + ', '.join(lean(s) for s in r) + ']' for r in Sl) + ']\n    ![' +
                   ', '.join('(' + ', '.join(map(str, w)) + ')' for w in W) + '] ?_ ?_ (by decide) (by decide) (by decide) (by decide)')
        if not sub_:
            out.append('  · unfold cellX xPts; congr 1\n    simp only [Matrix.range_cons, Matrix.range_empty, Set.union_empty, Set.singleton_union]')
        else:
            import re
            pe = []
            for v in C:
                lhs = '!₂[' + ', '.join(re.sub(r'\bd\b', 'L', lean(x)) for x in v) + ']'; rhs = vec(tuple(sb(x) for x in v))
                if lhs != rhs: pe.append(f'(show ({lhs} : Space) = {rhs} by ext i; fin_cases i <;> simp <;> ring)')
            out.append('  · unfold cellX xPts; congr 1\n    simp only [' + ',\n      '.join(pe) + ']\n    ext z\n    simp only [mem_insert_iff, mem_singleton_iff, Matrix.range_cons, Matrix.range_empty, Set.union_empty, Set.singleton_union]\n    tauto')
        out.append('  · intro i j\n    fin_cases i <;> fin_cases j')
        for i in range(nv):
            for j in range(nf):
                s = Sl[i][j]; n, c = Ns[j]
                out.append(f'    · show inner ℝ ({vec(n)} : Space) ({vec(Vs[i])} : Space) + ({lean(s)}) = {lean(c)} ∧ (0:ℝ) ' + ('= 0' if s == 0 else f'< {lean(s)}'))
                out.append('      exact ⟨by rw [x_inner]; ring, ' + ('rfl' if s == 0 else pos[s]) + '⟩')
        T.append('\n'.join(out) + f'\n\n#print axioms {nm}\n')
    GSTRICT = [True, True, True, False, False, True]; ALLOW = list(range(6)); MONS.clear()
    T.append('end XFam\n\nend GoldbergRevisited\n'); return '\n'.join(T)
if __name__ == '__main__':
    out = os.path.join(HERE, '..', 'lean'); os.makedirs(out, exist_ok=True)
    open(os.path.join(out, 'Area3XFam.lean'), 'w').write(part1())
    open(os.path.join(out, 'Area3XFamVol.lean'), 'w').write(part2())
    open(os.path.join(out, 'Area3XFamTiling.lean'), 'w').write(part3())
    open(os.path.join(out, 'Area3XFamRow.lean'), 'w').write(part4())
    print('window', WIN); print('certificates not found:', len(FAIL), FAIL[:6]); print('FINAL ok' if not FAIL else 'FINAL FAIL: certificates missing')
