# 7-III (right prisms on Reinhardt's type-3 pentagon): generator of lean/Hepta7III.lean. With Claude (Anthropic).
# Type 3: A = C = D = 120 deg, EA = AB, CD = BC + DE. Normal form (a rotation-dilation about A commutes with the rotations
# about A): in the hexagonal frame of the 5 Dec study C = 0, D = (1, 0), B = (-(1 - e), 1 - e), E = (1, e) (BC = 1 - e,
# CD = 1, DE = e, 0 < e < 1), A the apex of the 120-degree isosceles triangle over B E; carried to Euclidean coordinates
# (frame (x, y) -> (x + y/2, sq3 y/2)) and moved so that A = 0. Tiling of the plane: the three rotations by 120 degrees
# about A, lattice (I - R)(C - A), (I - R)(D - A) (the rotations about C and D); the cluster of three lies within lattice
# coordinates |l_i| <= 2/3 for every e (pilot t3_explore.py), so translates with |x_i| >= 2 are separated by the dual slabs
# and the near ones are |x_i| <= 1. Space: the right prism of height h, columns.
import sys, itertools
import numpy as np
from scipy.spatial import ConvexHull
import sympy as sp

e, h = sp.symbols('e h', positive=True)
S3 = sp.sqrt(3)
def eu(p):
    p = [sp.sympify(x) for x in p]
    return sp.Matrix([sp.expand(p[0] + p[1] / 2), sp.expand(S3 * p[1] / 2)])
B2, C2, D2, E2 = eu((-(1 - e), 1 - e)), eu((0, 0)), eu((1, 0)), eu((1, e))
m = (B2 + E2) / 2; w = (E2 - B2) / 2
A2 = sp.expand(m + sp.Matrix([-w[1], w[0]]) / S3)
PENT = [sp.expand(P - A2) for P in (A2, B2, C2, D2, E2)]
PENT = [sp.Matrix([sp.radsimp(x) for x in P]) for P in PENT]
PS = [sp.Matrix([P[0], P[1], 0]) for P in PENT] + [sp.Matrix([P[0], P[1], h]) for P in PENT]
R = sp.Matrix([[-sp.Rational(1, 2), -S3 / 2, 0], [S3 / 2, -sp.Rational(1, 2), 0], [0, 0, 1]])
MOTS = [sp.eye(3), R, sp.simplify(R * R)]
NP = 3
I2 = sp.eye(3)
L0 = sp.expand((I2 - R) * PS[2]); L1 = sp.expand((I2 - R) * PS[3])
LAT = [L0, L1, sp.Matrix([0, 0, h])]
Lm = sp.Matrix.hstack(LAT[0][:2, 0], LAT[1][:2, 0])
DET = sp.simplify(Lm.det()); assert sp.simplify(DET - 3 * S3 / 2) == 0, DET
ADJ = Lm.adjugate()                       # rows n_i with n_i . L_j = det * delta_ij
DUAL = [sp.Matrix([sp.expand(ADJ[i, 0]), sp.expand(ADJ[i, 1]), 0]) for i in range(2)]
SAMPLES = [(ev_, hv) for ev_ in (0.02, 0.1, 0.3, 0.5, 0.7, 0.9, 0.98) for hv in (0.3, 1.0, 4.0)]
def ev(x, p): return float(sp.sympify(x).subs({e: p[0], h: p[1]}))
def valid_le(xs): return all(ev(x, p) <= 1e-12 for x in xs for p in SAMPLES)
def nonzero_everywhere(n): return all(any(abs(ev(x, p)) > 1e-9 for x in n) for p in SAMPLES)
def lean(x):
    x = sp.expand(sp.sympify(x))
    return '(' + sp.sstr(x).replace('**', '^').replace('sqrt(3)', 'sq3') + ')'
def vec(p): return '!₂[' + ', '.join(lean(x)[1:-1] for x in p) + ']'
HINTS = ('he0.le, he1.le, hh.le, mul_pos he0 he1, mul_pos he0 hh, mul_pos he1 hh, sq_nonneg e, sq3_mul, sq3_pos, sq3_lo, sq3_hi, '
         'mul_pos he0 sq3_pos, mul_pos he1 sq3_pos, mul_pos hh sq3_pos, congrArg (· * e) sq3_mul, congrArg (· * (e * e)) sq3_mul, '
         'congrArg (· * h) sq3_mul')
NLH = f'first | linarith [sq3_pos, he0, he1, hh] | nlinarith [{HINTS}]'
def sepcheck(N, c, A, B):
    return (nonzero_everywhere(N) and valid_le([sp.expand(sum(N[r] * p[r] for r in range(3)) - c) for p in A])
            and valid_le([sp.expand(c - sum(N[r] * p[r] for r in range(3))) for p in B]))
def nzterm(N):
    N = [sp.sympify(x) for x in N]
    for r in range(3):
        if N[r].is_number and N[r] != 0 and N[r].is_rational: return f'(ne_zero_of_coord {r} (by simp))'
    for r in range(3):
        vals = [ev(N[r], p) for p in SAMPLES]
        if all(v > 1e-9 for v in vals): return f'(ne_zero_of_coord {r} (ne_of_gt (by simp; nlinarith [{HINTS}])))'
        if all(v < -1e-9 for v in vals): return f'(ne_zero_of_coord {r} (ne_of_lt (by simp; nlinarith [{HINTS}])))'
    raise AssertionError(('no coordinate of fixed sign', N))
def find_sep(cands, A, B):
    for n in cands:
        for sgn in (1, -1):
            N = [sp.expand(sgn * x) for x in n]
            if not nonzero_everywhere(N): continue
            va = [sp.expand(sum(N[r] * p[r] for r in range(3))) for p in A]
            vb = [sp.expand(sum(N[r] * p[r] for r in range(3))) for p in B]
            for cc in sorted(set(va) | set(vb), key=str):
                if sepcheck(N, cc, A, B): return N, cc
    return None
pieces = [[sp.expand(M * p) for p in PS] for M in MOTS]
# lateral facet normals of the pentagon (counter-clockwise check at a sample) and their rotations
LATN = []
for i in range(5):
    p, q = PENT[i], PENT[(i + 1) % 5]
    LATN.append([sp.expand(q[1] - p[1]), sp.expand(-(q[0] - p[0])), 0])
CANDS = [[sp.expand(x) for x in M * sp.Matrix(n)] for M in MOTS for n in LATN]
def latv(x): return sp.expand(x[0] * LAT[0] + x[1] * LAT[1] + x[2] * LAT[2])
NEAR = [x for x in itertools.product((-1, 0, 1), repeat=2)]
cases, FAIL = {}, []
for k in range(NP):
    for kk in range(NP):
        out = []
        for X, Y in NEAR:
            if k == kk and (X, Y) == (0, 0): continue
            Bp = [sp.expand(p + latv((X, Y, 0))) for p in pieces[kk]]
            f = find_sep(CANDS, pieces[k], Bp)
            if f is None: FAIL.append((k, kk, X, Y)); continue
            out.append(((X, Y), f))
        cases[(k, kk)] = out
print('near cases', sum(len(v) for v in cases.values()), 'failed', FAIL, file=sys.stderr)

if sys.argv[1:2] == ['lean']:
    assert not FAIL, FAIL
    PT = [vec(p) for p in PS]; NC = len(PS); rc = ' | '.join(['rfl'] * NC)
    HY = '(he0 : 0 < e) (he1 : 0 < 1 - e) (hh : 0 < h)'; HA = 'he0 he1 hh'
    L = []; w = L.append
    w('''module

public import GoldbergRevisited.Hepta7XXVIII

@[expose] public section

/-!
# Goldberg's 7-III (right prisms on Reinhardt's type-3 pentagon): every member fills space

M. Goldberg, "On the space-filling heptahedra", Geom. Dedicata 7 (1978), table, 7-III ("pentagonal prism (right or
inclined), type 3; A = C = D = 2 pi/3, a = b, d = c + e"). Type 3 after Reinhardt (1918).

**Normal form.** A rotation-dilation about `A` commutes with the rotations about `A`, so a type-3 pentagon may be taken
with `CD = 1`, `BC = 1 - e`, `DE = e` (`0 < e < 1`) and `A = 0`; in Euclidean coordinates with `sq3 = Real.sqrt 3`.

* `t3_isTiling`: the right prism of height `h`, its rotations by 120 degrees about the `z`-axis (through `A`) and the
  lattice `(I - R)(C - A)`, `(I - R)(D - A)`, `(0, 0, h)` (the rotations about `C` and `D`). Translates with a lattice
  coordinate of size at least 2 are separated by the dual slabs (the cluster of three lies within lattice coordinates 2/3);
  the 26 near pairs by lateral face planes (generated by `scripts/gen_t3.py`); the volume `h sq3/2` (cones from `A`) is a
  third of the covolume.
* Inclined prisms are not covered (the 120-degree rotations do not lift to an inclined column; README point 4).
-/

namespace GoldbergRevisited

open Set MeasureTheory
open scoped Pointwise

section TypeThree

variable (e h : ℝ)

/-- the ten corners of the right prism on the type-3 pentagon -/
def t3Pts : Set Space :=
  {''' + ', '.join(PT[:5]) + ',\n    ' + ', '.join(PT[5:]) + '''}

/-- **the right prism on the type-3 pentagon** -/
def t3 : Set Space := convexHull ℝ (t3Pts e h)

theorem isCompact_t3 : IsCompact (t3 e h) := by
  have hf : (t3Pts e h).Finite := by unfold t3Pts; exact Set.toFinite _
  exact hf.isCompact_convexHull (𝕜 := ℝ)
theorem convex_t3 : Convex ℝ (t3 e h) := convex_convexHull ℝ _

/-- the lattice -/
noncomputable def t3B : Fin 3 → Space := ![''' + ', '.join(vec(v) for v in LAT) + ''']

/-- the box of the cluster of three: lattice coordinates within 2/3, height within the prism -/
def InT3 (z : Space) : Prop :=
  ''' + ' ∧ '.join([f'{lean(DUAL[i][0])} * z 0 + {lean(DUAL[i][1])} * z 1 ≤ 2 / 3 * {lean(DET)} ∧ -(2 / 3 * {lean(DET)}) ≤ {lean(DUAL[i][0])} * z 0 + {lean(DUAL[i][1])} * z 1' for i in range(2)]) + ''' ∧ 0 ≤ z 2 ∧ z 2 ≤ h

variable {e h}
''')
    for k, M in enumerate(MOTS):
        rows = ', '.join('![' + ', '.join(lean(x)[1:-1] for x in M.row(r)) + ']' for r in range(3))
        w(f'noncomputable def t3M{k} : Fin 3 → Fin 3 → ℝ := ![{rows}]')
        w(f'theorem t3M{k}_ortho : OrthoR t3M{k} := by')
        w(f'  unfold OrthoR; refine ⟨?_, ?_, ?_, ?_, ?_, ?_⟩ <;> simp [t3M{k}] <;> ring_nf <;> nlinarith [sq3_mul]')
        w(f'noncomputable def tt{k} : Space ≃ᵃⁱ[ℝ] Space := isoR t3M{k} t3M{k}_ortho 0')
        zs = sp.Matrix(sp.symbols('z0 z1 z2')); img = M * zs
        rs = ', '.join(lean(img[r])[1:-1].replace('z0', 'z 0').replace('z1', 'z 1').replace('z2', 'z 2') for r in range(3))
        w(f'theorem tt{k}_apply (z : Space) : tt{k} z = !₂[{rs}] := by')
        w(f'  ext i; fin_cases i <;> simp [tt{k}, isoR_coord, t3M{k}] <;> ring')
        w('')
    w('noncomputable def t3Fam : Fin 3 → Space ≃ᵃⁱ[ℝ] Space := ![tt0, tt1, tt2]')
    lx = latv(sp.symbols('X0 X1 X2'))
    rs = ', '.join(lean(lx[r])[1:-1].replace('X0', '(x 0 : ℝ)').replace('X1', '(x 1 : ℝ)').replace('X2', '(x 2 : ℝ)') for r in range(3))
    w(f'''
theorem latR_t3B (x : Fin 3 → ℤ) : latR (t3B h) x = !₂[{rs}] := by
  ext i; fin_cases i <;> simp [latR, t3B, Fin.sum_univ_three] <;> ring
''')
    # box per copy, from the corners
    for k in range(NP):
        w('set_option maxHeartbeats 4000000 in')
        w(f'theorem tt{k}_box {HY} : ∀ z ∈ tt{k} \'\' t3 e h, InT3 h z := by')
        w(f'''  have key : ∀ (N : Space) (c : ℝ), (∀ v ∈ tt{k} '' t3Pts e h, inner ℝ N v ≤ c) → ∀ z ∈ tt{k} '' t3 e h, inner ℝ N z ≤ c := by
    intro N c hN z hz
    rw [t3, image_hull] at hz
    exact hull_inner_le hN z hz
  have pts : ∀ (n₀ n₁ n₂ c : ℝ), (∀ v ∈ tt{k} '' t3Pts e h, n₀ * v 0 + n₁ * v 1 + n₂ * v 2 ≤ c) →
      ∀ z ∈ tt{k} '' t3 e h, n₀ * z 0 + n₁ * z 1 + n₂ * z 2 ≤ c := by
    intro n₀ n₁ n₂ c hc z hz
    have := key !₂[n₀, n₁, n₂] c (fun v hv => by simpa [inner3] using hc v hv) z hz
    simpa [inner3] using this
  have corners : ∀ v ∈ tt{k} '' t3Pts e h, InT3 h v := by
    rintro _ ⟨v, hv, rfl⟩
    simp only [t3Pts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with {rc} <;>
      simp only [InT3, tt{k}_apply] <;> refine ⟨?_, ?_, ?_, ?_, ?_, ?_⟩ <;> (try simp) <;> {NLH}
  intro z hz''')
        for i in range(2):
            a0, a1 = lean(DUAL[i][0]), lean(DUAL[i][1])
            w(f'  have b{2 * i + 1} := pts {a0} {a1} 0 (2 / 3 * {lean(DET)}) (fun v hv => by obtain ⟨{", ".join("h" if j == 2 * i else "_" for j in range(6))}⟩ := corners v hv; linarith) z hz')
            w(f'  have b{2 * i + 2} := pts (-{a0}) (-{a1}) 0 (2 / 3 * {lean(DET)}) (fun v hv => by obtain ⟨{", ".join("h" if j == 2 * i + 1 else "_" for j in range(6))}⟩ := corners v hv; linarith) z hz')
        w(f'  have b5 := pts 0 0 (-1) 0 (fun v hv => by obtain ⟨_, _, _, _, h, _⟩ := corners v hv; linarith) z hz')
        w(f'  have b6 := pts 0 0 1 h (fun v hv => by obtain ⟨_, _, _, _, _, h⟩ := corners v hv; linarith) z hz')
        w('  refine ⟨by linarith, by linarith, by linarith, by linarith, by linarith, by linarith⟩')
        w('')
    w(f'''theorem t3Fam_box {HY} (k : Fin 3) : ∀ z ∈ t3Fam k '' t3 e h, InT3 h z := by
  fin_cases k
''' + '\n'.join(f'  · exact tt{k}_box {HA}' for k in range(NP)) + '\n')
    # far: |x0| >= 2 or |x1| >= 2 (dual slabs), x2 != 0 (layers)
    FARD = '2 ≤ x 0 ∨ x 0 ≤ -2 ∨ 2 ≤ x 1 ∨ x 1 ≤ -2 ∨ 1 ≤ x 2 ∨ x 2 ≤ -1'
    w(f'set_option maxHeartbeats 4000000 in')
    w(f'''/-- **far translates of the cluster's box are separated** -/
theorem t3_far {HY} {{A B : Set Space}} (hA : ∀ z ∈ A, InT3 h z) (hB : ∀ z ∈ B, InT3 h z)
    {{x : Fin 3 → ℤ}} (hfar : {FARD}) : volume (A ∩ (latR (t3B h) x +ᵥ B)) = 0 := by
  rcases hfar with hc | hc | hc | hc | hc | hc''')
    D = lean(DET)
    for i in range(2):
        a0, a1 = lean(DUAL[i][0]), lean(DUAL[i][1])
        idx = ['_'] * 6
        for sgn, cond in ((1, f'(2 : ℝ) ≤ (x {i} : ℝ)'), (-1, f'(x {i} : ℝ) ≤ -2')):
            hA_ = ['_'] * 6; hB_ = ['_'] * 6
            if sgn == 1: hA_[2 * i] = 'h1'; hB_[2 * i + 1] = 'h2'; N = f'!₂[{a0[1:-1]}, {a1[1:-1]}, 0]'
            else: hA_[2 * i + 1] = 'h1'; hB_[2 * i] = 'h2'; N = f'!₂[-{a0}, -{a1}, 0]'
            w(f'  · have hr : {cond} := by exact_mod_cast hc')
            w(f'    refine null_of_sides (N := {N}) (c := 2 / 3 * {D}) {nzterm([DUAL[i][0] * sgn, DUAL[i][1] * sgn, 0])} ?_ ?_')
            w(f'    · intro z hz; obtain ⟨{", ".join(hA_)}⟩ := hA z hz; simp [inner3]; linarith')
            w(f'    · rintro _ ⟨w, hw, rfl⟩; obtain ⟨{", ".join(hB_)}⟩ := hB w hw')
            w(f'      simp [inner3, latR_t3B, vadd_eq_add]; nlinarith [mul_le_mul_of_nonneg_left hr (show (0 : ℝ) ≤ {D} by nlinarith [sq3_pos]), {HINTS}]')
    for sgn, cond in ((1, '(1 : ℝ) ≤ (x 2 : ℝ)'), (-1, '(x 2 : ℝ) ≤ -1')):
        w(f'  · have hr : {cond} := by exact_mod_cast hc')
        if sgn == 1:
            w('    refine null_of_sides (N := !₂[0, 0, 1]) (c := h) (ne_zero_of_coord 2 (by simp)) ?_ ?_')
            w('    · intro z hz; obtain ⟨_, _, _, _, _, h1⟩ := hA z hz; simp [inner3]; linarith')
            w('    · rintro _ ⟨w, hw, rfl⟩; obtain ⟨_, _, _, _, h2, _⟩ := hB w hw')
        else:
            w('    refine null_of_sides (N := !₂[0, 0, -1]) (c := 0) (ne_zero_of_coord 2 (by simp)) ?_ ?_')
            w('    · intro z hz; obtain ⟨_, _, _, _, h1, _⟩ := hA z hz; simp [inner3]; linarith')
            w('    · rintro _ ⟨w, hw, rfl⟩; obtain ⟨_, _, _, _, _, h2⟩ := hB w hw')
        w('      simp [inner3, latR_t3B, vadd_eq_add]; nlinarith [mul_le_mul_of_nonneg_left hr hh.le]')
    w('')
    for (k, kk), nr in cases.items():
        same = k == kk
        for q, ((X, Y), (N, c)) in enumerate(nr):
            w('set_option maxHeartbeats 4000000 in')
            w(f'theorem t3_near_{k}_{kk}_{q} {HY} (x : Fin 3 → ℤ) (h0 : x 0 = {X}) (h1 : x 1 = {Y}) (h2 : x 2 = 0) :')
            w(f'    volume (tt{k} \'\' t3 e h ∩ (latR (t3B h) x +ᵥ tt{kk} \'\' t3 e h)) = 0 := by')
            w('  have r0 : (x 0 : ℝ) = ' + f'({X} : ℝ) := by exact_mod_cast h0')
            w('  have r1 : (x 1 : ℝ) = ' + f'({Y} : ℝ) := by exact_mod_cast h1')
            w('  have r2 : (x 2 : ℝ) = 0 := by exact_mod_cast h2')
            w('  simp only [t3, image_hull, ← convexHull_vadd]')
            w(f'  refine sep_null !₂[{", ".join(lean(x)[1:-1] for x in N)}] {nzterm(N)} {lean(c)} ?_ ?_')
            w('  · rintro _ ⟨v, hv, rfl⟩')
            w('    simp only [t3Pts, mem_insert_iff, mem_singleton_iff] at hv')
            w(f'    rcases hv with {rc} <;> rw [inner3] <;> simp [tt{k}_apply] <;> {NLH}')
            w('  · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩')
            w('    simp only [t3Pts, mem_insert_iff, mem_singleton_iff] at hv')
            w(f'    rcases hv with {rc} <;> rw [inner3] <;> simp [tt{kk}_apply, latR_t3B, vadd_eq_add, r0, r1, r2] <;> {NLH}')
            w('')
        w('set_option maxHeartbeats 4000000 in')
        w(f'theorem t3_null_{k}_{kk} {HY} (x : Fin 3 → ℤ)' + (' (hx : x ≠ 0)' if same else '') + ' :')
        w(f'    volume (tt{k} \'\' t3 e h ∩ (latR (t3B h) x +ᵥ tt{kk} \'\' t3 e h)) = 0 := by')
        if same:
            w('  have hx\' : ¬ (x 0 = 0 ∧ x 1 = 0 ∧ x 2 = 0) := fun ⟨a, b, c⟩ => hx (funext fun r => by fin_cases r <;> simp [a, b, c])')
        w(f'  by_cases hfar : {FARD}')
        w(f'  · exact t3_far {HA} (tt{k}_box {HA}) (tt{kk}_box {HA}) hfar')
        w('  obtain ⟨a, ha⟩ : ∃ a, x 0 = a := ⟨_, rfl⟩')
        w('  obtain ⟨b, hb⟩ : ∃ b, x 1 = b := ⟨_, rfl⟩')
        w('  have hc : x 2 = 0 := by omega')
        w('  rw [ha, hb] at hfar' + (' hx\'' if same else ''))
        w('  have ba0 : -1 ≤ a := by omega')
        w('  have ba1 : a ≤ 1 := by omega')
        w('  have bb0 : -1 ≤ b := by omega')
        w('  have bb1 : b ≤ 1 := by omega')
        tries = ' | '.join(f'exact t3_near_{k}_{kk}_{q} {HA} x ha hb hc' for q in range(len(nr)))
        w(f'  interval_cases a <;> interval_cases b <;> first | omega | {tries}')
        w('')
    # volume: cones from corner 0 (A at z = 0)
    P1 = np.array([[ev(x, (0.3, 1.0)) for x in p] for p in PS]); hull = ConvexHull(P1)
    tets = []
    for tri in hull.simplices:
        if 0 in tri: continue
        i, j, k = [int(x) for x in tri]
        Dt = sp.expand((PS[i] - PS[0]).dot((PS[j] - PS[i]).cross(PS[k] - PS[j])))
        if Dt == 0: continue
        vals = [ev(Dt, p) for p in SAMPLES]
        if all(v <= 1e-12 for v in vals): sg = -1
        elif all(v >= -1e-12 for v in vals): sg = 1
        else: raise AssertionError(('sign', tri, Dt))
        tets.append(([0, i, j, k], Dt, sg))
    total = sp.expand(sum(sg * Dt for _, Dt, sg in tets) / 6)
    target = sp.expand(S3 / 2 * h)
    assert sp.simplify(total - target) == 0, (total, target)
    cpl = []
    for i, j in itertools.combinations(range(1, NC), 2):
        n = [sp.expand(x) for x in (PS[i] - PS[0]).cross(PS[j] - PS[0])]
        if all(x == 0 for x in n): continue
        cpl.append(n)
    tsep = {}
    for i, j in itertools.combinations(range(len(tets)), 2):
        A_ = [PS[q] for q in tets[i][0]]; B_ = [PS[q] for q in tets[j][0]]
        f = find_sep(cpl, A_, B_); assert f, ('tet', i, j)
        tsep[(i, j)] = f
    for i, (tq, Dt, sg) in enumerate(tets):
        w(f'def t3T{i} (e h : ℝ) : Set Space := convexHull ℝ {{{", ".join(PT[q] for q in tq)}}}')
    w('')
    VOL = lean(target)
    TV = f'(by intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp <;> {NLH})'
    w('set_option maxHeartbeats 8000000 in')
    w(f'theorem t3_volume {HY} : ENNReal.ofReal {VOL} ≤ volume (t3 e h) := by')
    for i in range(len(tets)):
        w(f'  have tsub{i} : t3T{i} e h ⊆ t3 e h := by')
        w(f'    unfold t3T{i}; apply convexHull_min _ (convex_t3 e h)')
        w(f'    intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv')
        w(f'    rcases hv with rfl | rfl | rfl | rfl <;> exact subset_convexHull ℝ _ (by simp [t3Pts])')
    expr = 'tsub0'
    for i in range(1, len(tets)): expr = f'union_subset ({expr}) tsub{i}'
    w('  have hsub : ' + ' ∪ '.join(f't3T{i} e h' for i in range(len(tets))) + ' ⊆ t3 e h :=')
    w('    ' + expr)
    for i, (tq, Dt, sg) in enumerate(tets):
        absl = 'abs_of_nonneg' if sg == 1 else 'abs_of_nonpos'
        w(f'  have v{i} : ENNReal.ofReal {lean(sg * Dt / 6)} ≤ volume (t3T{i} e h) := tet_vol (by')
        w(f'    rw [sub6_mk3, sub6_mk3, sub6_mk3, rdet6_mk3, {absl} (by nlinarith [{HINTS}])]; nlinarith [{HINTS}])')
    for j in range(1, len(tets)):
        parts = []
        for i in range(j):
            N, c0 = tsep[(i, j)]
            parts.append(f'(sep_null !₂[{", ".join(lean(x)[1:-1] for x in N)}] {nzterm(N)} {lean(c0)} {TV} {TV})')
        ex = parts[0]
        for q in parts[1:]: ex = f'(null_union {ex} {q})'
        w(f'  have n{j} : volume ((' + ' ∪ '.join(f't3T{i} e h' for i in range(j)) + f') ∩ t3T{j} e h) = 0 := {ex}')
    w('  have hs : ∀ (x y : ℝ) (z : ENNReal), ENNReal.ofReal x ≤ z → ENNReal.ofReal (x + y) ≤ z + ENNReal.ofReal y :=')
    w('    fun x y z hxz => ENNReal.ofReal_add_le.trans (by gcongr)')
    Vs = [lean(sg * Dt / 6) for _, Dt, sg in tets]
    w(f'  have hsum : ENNReal.ofReal {VOL} ≤ ' + ' + '.join(f'ENNReal.ofReal {v}' for v in Vs) + ' := by')
    w(f'    rw [show {VOL} = ' + ' + '.join(Vs) + ' by ring]')
    ex = 'le_rfl'
    for _ in range(len(tets) - 1): ex = f'hs _ _ _ ({ex})'
    w(f'    exact {ex}')
    w('  refine hsum.trans (le_trans ?_ (measure_mono hsub))')
    ex = 'v0'
    for j in range(1, len(tets)): ex = f'(union_ge (tet_meas _ _ _ _) n{j} {ex} v{j})'
    w(f'  exact {ex}')
    w('')
    w(f'''/-- **the tiling of the right prism on the type-3 pentagon** -/
theorem t3_isTiling {HY} :
    IsTiling (t3 e h) (fun p : Fin 3 × (Fin 3 → ℤ) =>
      (t3Fam p.1).trans (AffineIsometryEquiv.constVAdd ℝ Space (latR (t3B h) p.2))) := by
  have hdet : rdet (t3B h 0) (t3B h 1) (t3B h 2) = 3 * {VOL} := by
    simp [t3B, rdet]; ring_nf; try nlinarith [sq3_mul, congrArg (· * h) sq3_mul, congrArg (· * (e * h)) sq3_mul, congrArg (· * (e * e * h)) sq3_mul]
  have hpos : 0 < 3 * {VOL} := by nlinarith [sq3_pos, mul_pos hh sq3_pos]
  refine tiling_of_cells (b := t3B h) (by rw [hdet]; exact hpos.ne') (isCompact_t3 e h) (convex_t3 e h) t3Fam ?_ ?_
  · intro k k' x hkx
    fin_cases k <;> fin_cases k\'''')
    for k in range(NP):
        for kk in range(NP):
            if k == kk: w(f'    · exact t3_null_{k}_{kk} {HA} x (fun h => hkx ⟨rfl, h⟩)')
            else: w(f'    · exact t3_null_{k}_{kk} {HA} x')
    w(f'''  · rw [hdet, abs_of_pos hpos]
    simp only [Fin.sum_univ_succ, Fin.sum_univ_zero, volume_isometry_image]
    have hv := t3_volume {HA}
    have hs : ∀ (x y : ℝ) (z w : ENNReal), ENNReal.ofReal x ≤ z → ENNReal.ofReal y ≤ w →
        ENNReal.ofReal (x + y) ≤ z + w := fun x y z w h1 h2 => ENNReal.ofReal_add_le.trans (add_le_add h1 h2)
    have hv0 : ENNReal.ofReal 0 ≤ (0 : ENNReal) := by simp
    rw [show 3 * {VOL} = {VOL} + ({VOL} + ({VOL} + 0)) by ring]
    exact hs _ _ _ _ hv (hs _ _ _ _ hv (hs _ _ _ _ hv hv0))

variable (e h) in
/-- **Goldberg's 7-III** (right prisms): the right prism of height `h` on the type-3 pentagon in normal form -/
def goldberg7III : Set Space := t3 e h

theorem goldberg7III_fillsSpace {HY} : FillsSpace (goldberg7III e h) := ⟨_, _, t3_isTiling {HA}⟩

end TypeThree

end GoldbergRevisited''')
    open(sys.argv[2], 'w').write('\n'.join(L) + '\n')
    print('lines', len(L), 'tets', len(tets), file=sys.stderr)
