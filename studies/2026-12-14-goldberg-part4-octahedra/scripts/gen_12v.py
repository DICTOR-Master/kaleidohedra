"""Part IV (18 Dec 2026): generate GoldbergRevisited/P4Trap12V.lean: Goldberg's trapezoidal honeycomb cell 12-V (one member:
c = 3/2, g = 1/2, T = B = 2, k = 1/3; c + g = 2, exact_xx.py / exact_12v_tiling.py) fills space, and 8-XX = its half by the mirror
plane x = 0. Purpose: Lean proof of 8-XX. The tiling: layer 1 = the cell and its mirror in y = 1 (hexagons) on the lattice
(2, 2, 0), (2, -2, 0); the next layer = the whole layer turned 90 degrees about z so that its circumcentres sit over layer 1's
corners, raised by T + B + k R^2 (exact_12v_tiling.py); found here exactly: the layer map L, the period m (L^m = layer 1 moved by
a lattice vector), the 2m motions; far translates separated by the dual functionals of the lattice, near pairs by face planes,
volume by a fan of tetrahedra from one corner; all asserted exactly before any Lean is written. With Claude (Anthropic)."""
import itertools, math, sys
from fractions import Fraction as R
import exact_xx
from exact_parts import polytope, faces, signature, volume
dot = lambda a, b: sum(x * y for x, y in zip(a, b))
c, g, T, Bc_, k = R(3, 2), R(1, 2), R(2), R(2), R(1, 3)
H, A, K = exact_xx.cell(c, g, T, Bc_, k, k)
V = sorted(polytope(H)); F0 = faces(V, H); VOL = volume(V, F0)
print('cell', signature(V, F0), 'volume', VOL, 'corners', len(V)); assert signature(V, F0) == 'F12 E28 4080-2(16)'
R2 = (A[0] - K[0][0]) ** 2 + (A[1] - K[0][1]) ** 2
def mul(M1, M2): return [[sum(M1[i][l] * M2[l][j] for l in range(3)) for j in range(3)] for i in range(3)]
def comp(f, h):   # f after h
    (M1, t1), (M2, t2) = f, h
    return (mul(M1, M2), [sum(M1[i][l] * t2[l] for l in range(3)) + t1[i] for i in range(3)])
def act(f, v): M, t = f; return tuple(sum(M[i][l] * v[l] for l in range(3)) + t[i] for i in range(3))
I3 = [[1, 0, 0], [0, 1, 0], [0, 0, 1]]
ID = (I3, [R(0)] * 3)
SIG = ([[1, 0, 0], [0, -1, 0], [0, 0, 1]], [R(0), R(2), R(0)])
img = lambda f: frozenset(act(f, v) for v in V)
P0 = img(ID); assert img(([[-1, 0, 0], [0, 1, 0], [0, 0, 1]], [R(0)] * 3)) == P0, 'cell not symmetric in x = 0'
B12 = [(R(2), R(2), R(0)), (R(2), R(-2), R(0))]
def in_T1(w): a, b = w[0], w[1]; return w[2] == 0 and ((a + b) / 4).denominator == 1 and ((a - b) / 4).denominator == 1
def trans_of(X, Y):   # w with X = Y + w, or None
    xs, ys = sorted(X), sorted(Y); w = tuple(xs[0][i] - ys[0][i] for i in range(3))
    return w if frozenset(tuple(y[i] + w[i] for i in range(3)) for y in Y) == X else None
best = None
for s in (-1, 1):   # s = +1 gives overlapping layers (diag12v.py: 24 of 80 near pairs inseparable); s = -1 is the tiling
    rot = [[0, -s, 0], [s, 0, 0], [0, 0, 1]]
    Ar = act((rot, [0, 0, 0]), (A[0], A[1], 0))
    L = (rot, [c - Ar[0], 1 - Ar[1], T + Bc_ + k * R2])
    Lm = ID
    for m in range(1, 9):
        Lm = comp(L, Lm)
        S0 = [img(ID), img(SIG)]; Sm = [img(Lm), img(comp(Lm, SIG))]
        found = None
        for perm in itertools.permutations(range(2)):
            ws = [trans_of(Sm[i], S0[perm[i]]) for i in range(2)]
            if None in ws: continue
            if in_T1(tuple(ws[0][i] - ws[1][i] for i in range(3))): found = ws[0]; break
        if found: break
    if not found: print('s', s, 'no period'); continue
    mots = []
    Lj = ID
    for j in range(m): mots += [Lj, comp(Lj, SIG)]; Lj = comp(L, Lj)
    B = B12 + [found]
    if (B[0][0] * (B[1][1] * B[2][2] - B[1][2] * B[2][1]) - B[0][1] * (B[1][0] * B[2][2] - B[1][2] * B[2][0]) + B[0][2] * (B[1][0] * B[2][1] - B[1][1] * B[2][0])) < 0: B = [B[1], B[0], B[2]]   # positive orientation
    detB = (B[0][0] * (B[1][1] * B[2][2] - B[1][2] * B[2][1]) - B[0][1] * (B[1][0] * B[2][2] - B[1][2] * B[2][0])
            + B[0][2] * (B[1][0] * B[2][1] - B[1][1] * B[2][0]))
    print('s', s, 'period', m, 'third lattice vector', found, 'det', detB, 'motions', len(mots), 'x vol', len(mots) * VOL)
    if abs(detB) == len(mots) * VOL: best = (s, m, mots, B, detB); break
assert best, 'no consistent layer map'
s, m, mots, B, detB = best
cells = [[act(f, v) for v in V] for f in mots]
# dual functionals: n_j . b_i = delta_ij, scaled to integers
def inv3(Mx):
    a = Mx; D = (a[0][0]*(a[1][1]*a[2][2]-a[1][2]*a[2][1]) - a[0][1]*(a[1][0]*a[2][2]-a[1][2]*a[2][0]) + a[0][2]*(a[1][0]*a[2][1]-a[1][1]*a[2][0]))
    cof = [[(a[(i+1)%3][(j+1)%3]*a[(i+2)%3][(j+2)%3] - a[(i+1)%3][(j+2)%3]*a[(i+2)%3][(j+1)%3]) for j in range(3)] for i in range(3)]
    return [[cof[j][i] / D for j in range(3)] for i in range(3)]
Bcol = [[B[r][i] for r in range(3)] for i in range(3)]          # columns b_r
Binv = inv3(Bcol)                                                 # rows n_j
MF, CF = [], []
for j in range(3):
    n = Binv[j]; Lc = math.lcm(*[R(x).denominator for x in n]); n = [R(x) * Lc for x in n]
    gd = math.gcd(*[int(x) for x in n]); n = tuple(int(x / gd) for x in n); MF.append(n); CF.append(dot(n, B[j]))
    for i in range(3): assert dot(n, B[i]) == (CF[j] if i == j else 0) and CF[j] > 0
print('dual functionals', MF, CF)
def facets(P):
    out = {}
    for a, b, cc in itertools.combinations(P, 3):
        u = [b[i] - a[i] for i in range(3)]; w = [cc[i] - a[i] for i in range(3)]
        n = (u[1]*w[2]-u[2]*w[1], u[2]*w[0]-u[0]*w[2], u[0]*w[1]-u[1]*w[0])
        if not any(n): continue
        Lc = math.lcm(*[R(x).denominator for x in n]); n = tuple(R(x) * Lc for x in n); gd = math.gcd(*[int(x) for x in n]); n = tuple(x / gd for x in n)
        d = dot(n, a); sd = [dot(n, v) - d for v in P]
        if all(x <= 0 for x in sd): out[n] = d
        elif all(x >= 0 for x in sd): out[tuple(-x for x in n)] = -d
    return list(out.items())
FAC = [facets(cl) for cl in cells]
lat = lambda x: tuple(sum(x[r] * B[r][i] for r in range(3)) for i in range(3))
def fr(q):
    q = R(q)
    if q.denominator == 1: return f'{q.numerator}' if q >= 0 else f'({q.numerator})'
    return f'({q.numerator}/{q.denominator})' if q >= 0 else f'(-{-q.numerator}/{q.denominator})'
def vec(v): return '!₂[' + ', '.join(fr(x) for x in v) + ']'
NM = len(mots); NV = len(V)
out = []; W = out.append
W(f'''module

public import GoldbergRevisited.P4SqHoneycomb

@[expose] public section

/-!
# Goldberg's trapezoidal honeycomb cell 12-V fills space; 8-XX

M. Goldberg, "Convex polyhedral space-fillers of more than twelve faces" and the dodecahedral paper (1981, Fig. 4): the trapezoidal
honeycomb cell 12-V (F12, 28 edges, 4080-2(16)); "On the space-filling octahedra" (1981): 8-XX, one-half of 12-V (2060-(12)).

**The cell** `trap12V` (one member): plan the isosceles trapezoid `(±3/2, 1), (±1/2, -1)`, circumcentre `A = (0, 1/2)`; the top is four
planes of equal slope through the corners, `z = 2 + (X - K)·(A - K)/3` at the corner `K`, the bottom the same turned over (exact check
`exact_xx.py`: 4080-2(16)). Height of the trapezoid = its median (`c + g = 2`), the condition for the layers to meet face to face
(`exact_12v_tiling.py`).

* `trap12V_isTiling`: {NM} motions (layer 1 = the cell and its mirror in `y = 1`; each next layer = the previous one turned
  90 degrees about the vertical, its circumcentres over the corners below, raised by `29/6`; period {m} layers) and the lattice
  {', '.join('(' + ', '.join(str(x) for x in b) + ')' for b in B)} (covolume {detB}). Far translates are separated by the planes
  {', '.join(str(n) for n in MF)} (dual to the lattice), near pairs by face planes (generated by `scripts/gen_12v.py` of the Part IV
  study). The volume is at least {VOL} (a fan of tetrahedra from one corner).
* `goldberg8XX_fillsSpace`: the half `x ≤ 0`; the mirror `x ↦ -x` keeps the cell and exchanges the halves.
-/

namespace GoldbergRevisited

open Set MeasureTheory
open scoped Pointwise

section TrapezoidalCell

/-- the eighteen corners of the trapezoidal honeycomb cell -/
def trapPts : Set Space := {{{', '.join(vec(v) for v in V)}}}

/-- **Goldberg's trapezoidal honeycomb cell 12-V** (one member) -/
def trap12V : Set Space := convexHull ℝ trapPts

theorem isCompact_trap12V : IsCompact trap12V := by
  unfold trap12V trapPts; exact (Set.toFinite _).isCompact_convexHull (𝕜 := ℝ)

theorem convex_trap12V : Convex ℝ trap12V := convex_convexHull ℝ _

/-- the lattice -/
noncomputable def trapB : Fin 3 → Space := ![{', '.join(vec(b) for b in B)}]
''')
def lin(coefs, var):
    terms = []
    for co, vv in zip(coefs, var):
        co = R(co)
        if co == 0: continue
        terms.append((co, vv))
    if not terms: return '0'
    s_ = ''
    for idx, (co, vv) in enumerate(terms):
        a = abs(co); body = vv if a == 1 else f'{fr(a)} * {vv}'
        s_ += (('-' if co < 0 else '') + body) if idx == 0 else ((' - ' if co < 0 else ' + ') + body)
    return s_
xv = [f'(x {r} : ℝ)' for r in range(3)]
W(f'''theorem latR_trapB (x : Fin 3 → ℤ) : latR trapB x =
    !₂[{', '.join(lin([B[r][i] for r in range(3)], xv) for i in range(3))}] := by
  ext i; fin_cases i <;> simp [latR, trapB, Fin.sum_univ_three] <;> ring
''')
zv = [f'z {j}' for j in range(3)]
for q, (Mq, tq) in enumerate(mots):
    rows = ', '.join('![' + ', '.join(str(x) for x in r) + ']' for r in Mq)
    terms = []
    for i in range(3):
        e = lin(Mq[i], zv)
        if tq[i] != 0: e += (' + ' if tq[i] > 0 else ' - ') + fr(abs(tq[i]))
        terms.append(e)
    W(f'''def trapM{q} : Fin 3 → Fin 3 → ℝ := ![{rows}]

theorem trapM{q}_ortho : OrthoR trapM{q} := by simp only [OrthoR, trapM{q}]; norm_num

noncomputable def trapG{q} : Space ≃ᵃⁱ[ℝ] Space := isoR trapM{q} trapM{q}_ortho {vec(tq)}

theorem trapG{q}_apply (z : Space) : trapG{q} z = !₂[{', '.join(terms)}] := by
  ext i; fin_cases i <;> simp [trapG{q}, isoR_coord, trapM{q}] <;> ring
''')
W(f'noncomputable def trapFam : Fin {NM} → Space ≃ᵃⁱ[ℝ] Space := ![' + ', '.join(f'trapG{q}' for q in range(NM)) + ']\n')
RC = 'rcases hv with ' + ' | '.join(['rfl'] * NV)
nnz = '(by intro h; have := congrArg (fun z : Space => (z 0, z 1, z 2)) h; norm_num at this)'
lo = lambda P, mm: min(dot(mm, v) for v in P); hi = lambda P, mm: max(dot(mm, v) for v in P)
nnear = 0
for q, q2 in itertools.product(range(NM), repeat=2):
    Ac, Bx0 = cells[q], cells[q2]
    Pc = [math.ceil((hi(Ac, MF[j]) - lo(Bx0, MF[j])) / CF[j]) for j in range(3)]
    Qc = [math.floor((lo(Ac, MF[j]) - hi(Bx0, MF[j])) / CF[j]) for j in range(3)]
    near = []
    for x in itertools.product(*[range(Qc[j] + 1, Pc[j]) for j in range(3)]):
        if q == q2 and x == (0, 0, 0): continue
        Bx = [tuple(v[i] + lat(x)[i] for i in range(3)) for v in Bx0]
        pl = next(((n, d) for n, d in FAC[q] if all(dot(n, v) >= d for v in Bx)), None)
        if pl is None:
            for n, d in FAC[q2]:
                d2 = d + dot(n, lat(x))
                if all(dot(n, v) >= d2 for v in Ac): pl = (tuple(-cc for cc in n), -d2); break
        assert pl is not None, ('no face plane', q, q2, x)
        near.append((x, pl))
    nnear += len(near)
    for jn, (x, (n, d)) in enumerate(near):
        W(f'''set_option maxHeartbeats 4000000 in
theorem trapNear_{q}_{q2}_{jn} (x : Fin 3 → ℤ) (h0 : x 0 = {x[0]}) (h1 : x 1 = {x[1]}) (h2 : x 2 = {x[2]}) :
    volume (trapG{q} '' trap12V ∩ (latR trapB x +ᵥ trapG{q2} '' trap12V)) = 0 := by
  have r0 : (x 0 : ℝ) = {fr(x[0])} := by exact_mod_cast h0
  have r1 : (x 1 : ℝ) = {fr(x[1])} := by exact_mod_cast h1
  have r2 : (x 2 : ℝ) = {fr(x[2])} := by exact_mod_cast h2
  simp only [trap12V, image_hull, ← convexHull_vadd]
  refine sep_null {vec(n)} {nnz} {fr(d)} ?_ ?_
  · rintro _ ⟨v, hv, rfl⟩
    simp only [trapPts, mem_insert_iff, mem_singleton_iff] at hv
    {RC} <;> rw [inner3] <;> simp [trapG{q}_apply] <;> norm_num
  · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
    simp only [trapPts, mem_insert_iff, mem_singleton_iff] at hv
    {RC} <;> rw [inner3] <;> simp [trapG{q2}_apply, latR_trapB, vadd_eq_add, r0, r1, r2] <;> norm_num
''')
    conds = []
    for j in range(3):
        conds.append((j, '+', f'{Pc[j]} ≤ x {j}')); conds.append((j, '-', f'x {j} ≤ {Qc[j]}'))
    hyp = ' (hx : ¬ (x 0 = 0 ∧ x 1 = 0 ∧ x 2 = 0))' if q == q2 else ''
    W(f'''set_option maxHeartbeats 4000000 in
theorem trapNull_{q}_{q2} (x : Fin 3 → ℤ){hyp} :
    volume (trapG{q} '' trap12V ∩ (latR trapB x +ᵥ trapG{q2} '' trap12V)) = 0 := by
  by_cases hs : {' ∨ '.join(cd for _, _, cd in conds)}
  · simp only [trap12V, image_hull, ← convexHull_vadd]
    rcases hs with {' | '.join(['hc'] * 6)}''')
    for j, sg, cnd in conds:
        mm = MF[j]
        if sg == '+':
            nv, cv = mm, hi(Ac, mm); hr = f'have hr : ({Pc[j]} : ℝ) ≤ (x {j} : ℝ) := by exact_mod_cast hc'
            assert cv <= lo(Bx0, mm) + CF[j] * Pc[j]
        else:
            nv, cv = tuple(-cc for cc in mm), -lo(Ac, mm); hr = f'have hr : (x {j} : ℝ) ≤ ({Qc[j]} : ℝ) := by exact_mod_cast hc'
            assert hi(Bx0, mm) + CF[j] * Qc[j] <= lo(Ac, mm)
        W(f'''    · {hr}
      refine sep_null {vec(nv)} {nnz} {fr(cv)} ?_ ?_
      · rintro _ ⟨v, hv, rfl⟩
        simp only [trapPts, mem_insert_iff, mem_singleton_iff] at hv
        {RC} <;> rw [inner3] <;> simp [trapG{q}_apply] <;> norm_num
      · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
        simp only [trapPts, mem_insert_iff, mem_singleton_iff] at hv
        {RC} <;> rw [inner3] <;> simp [trapG{q2}_apply, latR_trapB, vadd_eq_add] <;> linarith''')
    W('  · push Not at hs')
    W('    obtain ⟨s0, s1, s2, s3, s4, s5⟩ := hs')
    W('    obtain ⟨p, hp⟩ : ∃ p, x 0 = p := ⟨_, rfl⟩\n    obtain ⟨q, hq⟩ : ∃ q, x 1 = q := ⟨_, rfl⟩\n    obtain ⟨r, hr⟩ : ∃ r, x 2 = r := ⟨_, rfl⟩')
    W('    rw [hp] at s0 s1\n    rw [hq] at s2 s3\n    rw [hr] at s4 s5' + ('\n    rw [hp, hq, hr] at hx' if q == q2 else ''))
    alts = ' | '.join([f'exact trapNear_{q}_{q2}_{jn} x hp hq hr' for jn in range(len(near))] + ['omega'])
    W(f'    interval_cases p <;> interval_cases q <;> interval_cases r <;> first | {alts}\n')
print('near pairs', nnear, '(face planes)')
deg = {v: sum(1 for f in F0 if v in f) for v in V}; v0 = max(V, key=lambda v: (deg[v], v))
import functools
def cr(a, b): return (a[1]*b[2]-a[2]*b[1], a[2]*b[0]-a[0]*b[2], a[0]*b[1]-a[1]*b[0])
def order(face):
    face = list(face); ce = tuple(sum(p[i] for p in face) / len(face) for i in range(3))
    n = cr(tuple(face[1][i] - face[0][i] for i in range(3)), tuple(face[2][i] - face[0][i] for i in range(3)))
    if not any(n):
        n = next(cr(tuple(b[i] - a[i] for i in range(3)), tuple(cc[i] - a[i] for i in range(3))) for a, b, cc in itertools.combinations(face, 3)
                 if any(cr(tuple(b[i] - a[i] for i in range(3)), tuple(cc[i] - a[i] for i in range(3)))))
    a0 = tuple(face[0][i] - ce[i] for i in range(3))
    def half(a): sv = dot(cr(a0, a), n); return 0 if (sv > 0 or (sv == 0 and dot(a0, a) > 0)) else 1
    def cmp(p, q_):
        a = tuple(p[i] - ce[i] for i in range(3)); b = tuple(q_[i] - ce[i] for i in range(3))
        if half(a) != half(b): return half(a) - half(b)
        sv = dot(cr(a, b), n); return -1 if sv > 0 else (1 if sv < 0 else 0)
    return sorted(face, key=functools.cmp_to_key(cmp))
pieces = []
for f in F0:
    if v0 in f: continue
    poly = order(f)
    for i in range(1, len(poly) - 1): pieces.append([v0, poly[0], poly[i], poly[i + 1]])
def det4(p, q_, r, s_):
    a_ = [q_[i] - p[i] for i in range(3)]; b_ = [r[i] - q_[i] for i in range(3)]; c_ = [s_[i] - r[i] for i in range(3)]
    return a_[0]*(b_[1]*c_[2]-b_[2]*c_[1]) - a_[1]*(b_[0]*c_[2]-b_[2]*c_[0]) + a_[2]*(b_[0]*c_[1]-b_[1]*c_[0])
vols = [abs(det4(*P_)) / 6 for P_ in pieces]; assert all(v > 0 for v in vols) and sum(vols) == VOL, (vols, sum(vols), VOL)
print('fan from', v0, ':', len(pieces), 'tetrahedra, volumes sum', sum(vols))
cand = set()
for a_, b_, c_ in itertools.combinations(V, 3):
    u = [b_[i] - a_[i] for i in range(3)]; w = [c_[i] - a_[i] for i in range(3)]
    n = (u[1]*w[2]-u[2]*w[1], u[2]*w[0]-u[0]*w[2], u[0]*w[1]-u[1]*w[0])
    if any(n): cand.add((n, dot(n, a_)))
def sep(P1, P2):
    for n, d in sorted(cand):
        for sg_ in (1, -1):
            nn = tuple(sg_ * x for x in n); dd = sg_ * d
            if all(dot(nn, v) <= dd for v in P1) and all(dot(nn, v) >= dd for v in P2): return nn, dd
    raise Exception('no plane')
names = [f'trapT{i}' for i in range(len(pieces))]
W('/-- a fan of tetrahedra from one corner -/')
for nm, P_ in zip(names, pieces): W(f'def {nm} : Set Space := convexHull ℝ {{{", ".join(vec(v) for v in P_)}}}')
W('')
for j in range(1, len(pieces)):
    terms = []
    for P_ in pieces[:j]:
        n, d = sep(P_, pieces[j]); terms.append(f'(sep_null {vec(n)} {nnz} {fr(d)} (by corners) (by corners))')
    expr = terms[0]
    for tt in terms[1:]: expr = f'null_union ({expr})\n    {tt}'
    W(f'theorem trapN{j} : volume (({" ∪ ".join(names[:j])}) ∩ {names[j]}) = 0 :=\n  {expr}\n')
for nm, v in zip(names, vols): W(f'theorem {nm}_vol : ENNReal.ofReal {fr(v)} ≤ volume {nm} := tet_vol (by simp [rdet]; norm_num)\n')
n_ = len(names); U = ' ∪ '.join(names)
US = '?_'
for _ in range(n_ - 1): US = f'union_subset ({US}) ?_'
chain = f'{names[0]}_vol'
for j in range(1, n_): chain = f'union_ge (tet_meas _ _ _ _) trapN{j} ({chain}) {names[j]}_vol'
S_ = lambda j: ' + '.join(fr(v) for v in vols[:j]); O_ = lambda j: ' + '.join(f'ENNReal.ofReal {fr(v)}' for v in vols[:j])
steps = [f'    have g1 : ENNReal.ofReal ({S_(1)}) ≤ {O_(1)} := le_rfl']
for j in range(2, n_ + 1):
    steps.append(f'    have g{j} : ENNReal.ofReal ({S_(j)}) ≤ {O_(j)} := hs ({S_(j-1)}) {fr(vols[j-1])} ({O_(j-1)}) g{j-1}')
W(f'''set_option maxHeartbeats 8000000 in
theorem trap12V_volume : ENNReal.ofReal {fr(VOL)} ≤ volume trap12V := by
  have hsub : {U} ⊆ trap12V := by
    refine {US} <;>
    · apply convexHull_mono
      intro v hv
      simp only [mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with hv | hv | hv | hv <;> subst hv <;> simp [trapPts]
  have hs : ∀ (x y : ℝ) (z : ENNReal), ENNReal.ofReal x ≤ z → ENNReal.ofReal (x + y) ≤ z + ENNReal.ofReal y :=
    fun x y z hxz => ENNReal.ofReal_add_le.trans (by gcongr)
  have hsum : ENNReal.ofReal {fr(VOL)} ≤ {O_(n_)} := by
    have e : ({fr(VOL)} : ℝ) = {S_(n_)} := by norm_num
''' + '\n'.join(steps) + f'''
    exact (congrArg ENNReal.ofReal e).trans_le g{n_}
  refine hsum.trans (le_trans ?_ (measure_mono hsub))
  exact {chain}
''')
nested = '0'
for _ in range(NM): nested = f'ENNReal.ofReal {fr(VOL)} + ({nested})' if nested != '0' else f'ENNReal.ofReal {fr(VOL)} + 0'
nested = '0'
for _ in range(NM): nested = f'(ENNReal.ofReal {fr(VOL)} + {nested})'
rws = ', '.join(['← ENNReal.ofReal_add (by norm_num) (by norm_num)'] * (NM - 1))
cases = []
for q, q2 in itertools.product(range(NM), repeat=2):
    if q == q2: cases.append(f'    · exact trapNull_{q}_{q2} x (fun ⟨a, b, c⟩ => hkx ⟨rfl, funext fun r => by fin_cases r <;> simp [a, b, c]⟩)')
    else: cases.append(f'    · exact trapNull_{q}_{q2} x')
D = abs(detB)
W(f'''/-- **the tiling by the trapezoidal honeycomb cell: {NM} motions (layers at right angles) and a lattice** -/
theorem trap12V_isTiling : IsTiling trap12V (fun p : Fin {NM} × (Fin 3 → ℤ) =>
    (trapFam p.1).trans (AffineIsometryEquiv.constVAdd ℝ Space (latR trapB p.2))) := by
  have hdet : rdet (trapB 0) (trapB 1) (trapB 2) = {fr(detB)} := by simp [trapB, rdet]; norm_num
  refine tiling_of_cells (b := trapB) (by rw [hdet]; norm_num) isCompact_trap12V convex_trap12V trapFam ?_ ?_
  · intro k k' x hkx
    fin_cases k <;> fin_cases k'
''' + '\n'.join(cases) + f'''
  · rw [hdet, abs_of_{'pos' if detB > 0 else 'neg'} (by norm_num : ({fr(detB)} : ℝ) {'>' if detB > 0 else '<'} 0)]
    simp only [Fin.sum_univ_succ, Fin.sum_univ_zero, volume_isometry_image]
    have hv := trap12V_volume
    calc ENNReal.ofReal {fr(D)} ≤ {nested[1:-1]} := by
          simp only [add_zero]
          rw [{rws}]
          norm_num
      _ ≤ _ := by gcongr

/-- **Goldberg's trapezoidal honeycomb cell 12-V fills space** -/
theorem trap12V_fillsSpace : FillsSpace trap12V := ⟨_, _, trap12V_isTiling⟩

def trapReflX : Fin 3 → Fin 3 → ℝ := ![![-1, 0, 0], ![0, 1, 0], ![0, 0, 1]]

theorem trapReflX_ortho : OrthoR trapReflX := by simp only [OrthoR, trapReflX]; norm_num

/-- the mirror `x ↦ -x` -/
noncomputable def trapSigX : Space ≃ᵃⁱ[ℝ] Space := isoR trapReflX trapReflX_ortho 0

theorem trapSigX_apply (z : Space) : trapSigX z = !₂[-z 0, z 1, z 2] := by
  ext i; fin_cases i <;> simp [trapSigX, isoR_coord, trapReflX]

theorem trapSigX_trapSigX (z : Space) : trapSigX (trapSigX z) = z := by
  rw [trapSigX_apply, trapSigX_apply]; ext i; fin_cases i <;> simp

set_option maxHeartbeats 4000000 in
theorem trapSigX_trap12V : trapSigX '' trap12V ⊆ trap12V := by
  rw [trap12V, image_hull]
  apply convexHull_min _ (convex_convexHull ℝ _)
  rintro _ ⟨v, hv, rfl⟩
  apply subset_convexHull
  simp only [trapPts, mem_insert_iff, mem_singleton_iff] at hv
  {RC} <;> simp [trapSigX_apply, trapPts] <;> norm_num

/-- **Goldberg's 8-XX**: the half of the trapezoidal honeycomb cell 12-V by its mirror plane `x = 0` -/
def goldberg8XX : Set Space := trap12V ∩ {{z | inner ℝ (!₂[1, 0, 0] : Space) z ≤ 0}}

/-- **8-XX fills space** -/
theorem goldberg8XX_fillsSpace : FillsSpace goldberg8XX := by
  refine fillsSpace_half trap12V_fillsSpace isCompact_trap12V convex_trap12V trapSigX
    (image_eq_of_invol trapSigX_trapSigX trapSigX_trap12V) trapSigX_trapSigX (ne_zero_of_coord 0 (by simp)) 0 ?_
  intro z; rw [trapSigX_apply]; simp [inner3]

end TrapezoidalCell

end GoldbergRevisited
''')
H8 = H + [((R(1), R(0), R(0)), R(0))]; V8 = polytope(H8); F8 = faces(V8, H8)
Hc = H + [((R(0), R(0), R(1)), R(0))]; Vc = polytope(Hc); Fc = faces(Vc, Hc)
ok = signature(V8, F8) == 'F8 E18 2060-(12)' and volume(V8, F8) * 2 == VOL and signature(Vc, Fc) != 'F8 E18 2060-(12)' and sum(vols) == VOL
print('Lean 8-XX half', signature(V8, F8), 'volume', volume(V8, F8), 'of', VOL, '(Goldberg 2060-(12)); control z = 0:', signature(Vc, Fc))
open('P4Trap12V.lean', 'w').write('\n'.join(out))
print('written P4Trap12V.lean,', sum(o.count('\n') + 1 for o in out), 'lines')
print('FINAL ok' if ok else 'FINAL FAIL (8-XX half, control or fan volume)')
