# 7-V (right prisms on Reinhardt's type-5 pentagon): generator of lean/Hepta7V.lean. With Claude (Anthropic).
# Type 5: A = 60 deg, C = 120 deg, EA = AB, BC = CD. Normal form (rotation-dilation about A): A = 0, E = (1, 0), B = R(-60) E,
# C = (c1, c2) free (convex exactly when sq3 c1 + c2 > 0, sq3 c1 + 3 c2 < 0, sq3 (c1^2 - c1 + c2^2) + c2 > 0), D = C + R(-120)(B - C).
# Tiling: the six rotations by 60 degrees about A, lattice t = (I - R120) C, R60 t (the rotations about C); pilot t5_explore.py:
# the cluster of six lies within lattice coordinates 0.91, so far translates are cut off at |x_i| >= 2.
import sys, itertools
import numpy as np
from scipy.spatial import ConvexHull
import sympy as sp

c1, c2 = sp.symbols('c1 c2', real=True); h = sp.symbols('h', positive=True)
S3 = sp.sqrt(3)
def eu(p):
    p = [sp.sympify(x) for x in p]
    return sp.Matrix([sp.expand(p[0] + p[1] / 2), sp.expand(S3 * p[1] / 2)])
def Rm(t): return sp.Matrix([[sp.cos(t), -sp.sin(t)], [sp.sin(t), sp.cos(t)]])
A2 = sp.Matrix([0, 0]); E2 = sp.Matrix([1, 0]); B2 = sp.simplify(Rm(-sp.pi / 3) * E2); C2 = sp.Matrix([c1, c2])
D2 = sp.expand(C2 + sp.simplify(Rm(-2 * sp.pi / 3)) * (B2 - C2))
PENT = [sp.Matrix([sp.expand(x) for x in P]) for P in (A2, B2, C2, D2, E2)]
PS = [sp.Matrix([P[0], P[1], 0]) for P in PENT] + [sp.Matrix([P[0], P[1], h]) for P in PENT]
R6 = sp.Matrix([[sp.Rational(1, 2), -S3 / 2, 0], [S3 / 2, sp.Rational(1, 2), 0], [0, 0, 1]])
MOTS = [sp.simplify(R6 ** k) for k in range(6)]
NP = 6
R = sp.simplify(R6 * R6)
I2 = sp.eye(3)
L0 = sp.expand((I2 - R) * PS[2]); L1 = sp.expand(R6 * L0)
LAT = [L0, L1, sp.Matrix([0, 0, h])]
Lm = sp.Matrix.hstack(LAT[0][:2, 0], LAT[1][:2, 0])
DET = sp.expand(Lm.det()); assert sp.simplify(DET - 3 * S3 / 2 * (c1 ** 2 + c2 ** 2)) == 0, DET
ADJ = Lm.adjugate()                       # rows n_i with n_i . L_j = det * delta_ij
DUAL = [sp.Matrix([sp.expand(ADJ[i, 0]), sp.expand(ADJ[i, 1]), 0]) for i in range(2)]
import numpy as _np
def _conv(a, b): r3 = 3 ** .5; return r3 * a + b > 1e-3 and r3 * a + 3 * b < -1e-3 and r3 * (a * a - a + b * b) + b > 1e-3
# the convex region: C at angle th in (-60, -30) degrees from A, beyond the circle sq3 (c1^2 - c1 + c2^2) + c2 = 0, which meets
# the ray at r0(th) = 2 (cos th / 2 - sin th / (2 sq3)); sample directions densely, including near both boundary rays, and
# distances from just beyond the circle to far out
SAMPLES = []
for th in _np.radians(_np.r_[-59.9, -59, -57, -54, -50, -45, -40, -36, -33, -31, -30.1]):
    r0 = 2 * (_np.cos(th) / 2 - _np.sin(th) / (2 * 3 ** .5))
    for f in (1.003, 1.03, 1.15, 1.5, 2.5, 6.0):
        a, b = r0 * f * _np.cos(th), r0 * f * _np.sin(th)
        if _conv(a, b):
            for hv in (0.5, 3.0): SAMPLES.append((a, b, hv))
def ev(x, p): return float(sp.sympify(x).subs({c1: p[0], c2: p[1], h: p[2]}))
def valid_le(xs): return all(ev(x, p) <= 1e-12 for x in xs for p in SAMPLES)
def nonzero_everywhere(n): return all(any(abs(ev(x, p)) > 1e-9 for x in n) for p in SAMPLES)
def lean(x):
    x = sp.expand(sp.sympify(x))
    return '(' + sp.sstr(x).replace('**', '^').replace('sqrt(3)', 'sq3') + ')'
def vec(p): return '!₂[' + ', '.join(lean(x)[1:-1] for x in p) + ']'
HINTS = ('hB.le, hE.le, hD.le, hh.le, mul_pos hB hE, mul_pos hB hD, mul_pos hE hD, mul_pos hB hh, mul_pos hE hh, sq_nonneg c1, sq_nonneg c2, '
         'sq_nonneg (c1 - 1), sq3_mul, sq3_pos, sq3_lo, sq3_hi, mul_pos hB sq3_pos, mul_pos hE sq3_pos, mul_pos hh sq3_pos, '
         'congrArg (· * c1) sq3_mul, congrArg (· * c2) sq3_mul, congrArg (· * h) sq3_mul, congrArg (· * (c1 * c1)) sq3_mul, congrArg (· * (c2 * c2)) sq3_mul, congrArg (· * (c1 * c2)) sq3_mul')
NLH = f'first | linarith [sq3_pos, hB, hE, hD, hh] | nlinarith [{HINTS}]'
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
    HY = '(hB : 0 < sq3 * c1 + c2) (hE : 0 < -(sq3 * c1 + 3 * c2)) (hD : 0 < sq3 * (c1 ^ 2 - c1 + c2 ^ 2) + c2) (hh : 0 < h)'; HA = 'hB hE hD hh'
    L = []; w = L.append
    w('''module

public import GoldbergRevisited.Hepta7XXVIII

@[expose] public section

/-!
# Goldberg's 7-V (right prisms on Reinhardt's type-5 pentagon): every member fills space

M. Goldberg, "On the space-filling heptahedra", Geom. Dedicata 7 (1978), table, 7-V ("pentagonal prism (right or
inclined), type 5; A = pi/3, C = 2 pi/3, a = b, c = d"). Type 5 after Reinhardt (1918).

**Normal form.** A rotation-dilation about `A` commutes with the rotations about `A`, so a type-5 pentagon may be taken
with `A = 0`, `E = (1, 0)`, `B = R(-60) E`, `C = (c1, c2)` and `D = C + R(-120)(B - C)`; it is convex exactly when
`sq3 c1 + c2 > 0`, `sq3 c1 + 3 c2 < 0` and `sq3 (c1^2 - c1 + c2^2) + c2 > 0` (the hypotheses below).

* `t5_isTiling`: the right prism of height `h`, its six rotations by 60 degrees about the `z`-axis (through `A`) and the
  lattice `t = (I - R120) C`, `R60 t`, `(0, 0, h)` (the rotations about `C`). Translates with a lattice coordinate of size at
  least 2 are separated by the dual slabs (the cluster of six lies within lattice coordinates 1); the near pairs by
  lateral face planes (generated by `scripts/gen_t5.py`); the volume (cones from `A`) is a sixth of the covolume.
* Inclined prisms are not covered (the 60-degree rotations do not lift to an inclined column; README point 4).
-/

namespace GoldbergRevisited

open Set MeasureTheory
open scoped Pointwise

section TypeFive

variable (c1 c2 h : ℝ)

/-- the ten corners of the right prism on the type-5 pentagon -/
def t5Pts : Set Space :=
  {''' + ', '.join(PT[:5]) + ',\n    ' + ', '.join(PT[5:]) + '''}

/-- **the right prism on the type-5 pentagon** -/
def t5 : Set Space := convexHull ℝ (t5Pts c1 c2 h)

theorem isCompact_t5 : IsCompact (t5 c1 c2 h) := by
  have hf : (t5Pts c1 c2 h).Finite := by unfold t5Pts; exact Set.toFinite _
  exact hf.isCompact_convexHull (𝕜 := ℝ)
theorem convex_t5 : Convex ℝ (t5 c1 c2 h) := convex_convexHull ℝ _

/-- the lattice -/
noncomputable def t5B : Fin 3 → Space := ![''' + ', '.join(vec(v) for v in LAT) + ''']

/-- the box of the cluster of six: lattice coordinates within 2/3, height within the prism -/
def InT5 (z : Space) : Prop :=
  ''' + ' ∧ '.join([f'{lean(DUAL[i][0])} * z 0 + {lean(DUAL[i][1])} * z 1 ≤ {lean(DET)} ∧ -({lean(DET)}) ≤ {lean(DUAL[i][0])} * z 0 + {lean(DUAL[i][1])} * z 1' for i in range(2)]) + ''' ∧ 0 ≤ z 2 ∧ z 2 ≤ h

variable {c1 c2 h}
''')
    for k, M in enumerate(MOTS):
        rows = ', '.join('![' + ', '.join(lean(x)[1:-1] for x in M.row(r)) + ']' for r in range(3))
        w(f'noncomputable def t5M{k} : Fin 3 → Fin 3 → ℝ := ![{rows}]')
        w(f'theorem t5M{k}_ortho : OrthoR t5M{k} := by')
        w(f'  unfold OrthoR; refine ⟨?_, ?_, ?_, ?_, ?_, ?_⟩ <;> simp [t5M{k}] <;> ring_nf <;> nlinarith [sq3_mul]')
        w(f'noncomputable def tf{k} : Space ≃ᵃⁱ[ℝ] Space := isoR t5M{k} t5M{k}_ortho 0')
        zs = sp.Matrix(sp.symbols('z0 z1 z2')); img = M * zs
        rs = ', '.join(lean(img[r])[1:-1].replace('z0', 'z 0').replace('z1', 'z 1').replace('z2', 'z 2') for r in range(3))
        w(f'theorem tf{k}_apply (z : Space) : tf{k} z = !₂[{rs}] := by')
        w(f'  ext i; fin_cases i <;> simp [tf{k}, isoR_coord, t5M{k}] <;> ring')
        w('')
    w('noncomputable def t5Fam : Fin 6 → Space ≃ᵃⁱ[ℝ] Space := ![tf0, tf1, tf2, tf3, tf4, tf5]')
    lx = latv(sp.symbols('X0 X1 X2'))
    rs = ', '.join(lean(lx[r])[1:-1].replace('X0', '(x 0 : ℝ)').replace('X1', '(x 1 : ℝ)').replace('X2', '(x 2 : ℝ)') for r in range(3))
    w(f'''
theorem latR_t5B (x : Fin 3 → ℤ) : latR (t5B c1 c2 h) x = !₂[{rs}] := by
  ext i; fin_cases i <;> simp [latR, t5B, Fin.sum_univ_three] <;> ring
''')
    # box per copy, from the corners
    for k in range(NP):
        w('set_option maxHeartbeats 4000000 in')
        w(f'theorem tf{k}_box {HY} : ∀ z ∈ tf{k} \'\' t5 c1 c2 h, InT5 c1 c2 h z := by')
        w(f'''  have key : ∀ (N : Space) (c : ℝ), (∀ v ∈ tf{k} '' t5Pts c1 c2 h, inner ℝ N v ≤ c) → ∀ z ∈ tf{k} '' t5 c1 c2 h, inner ℝ N z ≤ c := by
    intro N c hN z hz
    rw [t5, image_hull] at hz
    exact hull_inner_le hN z hz
  have pts : ∀ (n₀ n₁ n₂ c : ℝ), (∀ v ∈ tf{k} '' t5Pts c1 c2 h, n₀ * v 0 + n₁ * v 1 + n₂ * v 2 ≤ c) →
      ∀ z ∈ tf{k} '' t5 c1 c2 h, n₀ * z 0 + n₁ * z 1 + n₂ * z 2 ≤ c := by
    intro n₀ n₁ n₂ c hc z hz
    have := key !₂[n₀, n₁, n₂] c (fun v hv => by simpa [inner3] using hc v hv) z hz
    simpa [inner3] using this
  have corners : ∀ v ∈ tf{k} '' t5Pts c1 c2 h, InT5 c1 c2 h v := by
    rintro _ ⟨v, hv, rfl⟩
    simp only [t5Pts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with {rc} <;>
      simp only [InT5, tf{k}_apply] <;> refine ⟨?_, ?_, ?_, ?_, ?_, ?_⟩ <;> (try simp) <;> {NLH}
  intro z hz''')
        for i in range(2):
            a0, a1 = lean(DUAL[i][0]), lean(DUAL[i][1])
            w(f'  have b{2 * i + 1} := pts {a0} {a1} 0 ({lean(DET)}) (fun v hv => by obtain ⟨{", ".join("h" if j == 2 * i else "_" for j in range(6))}⟩ := corners v hv; linarith) z hz')
            w(f'  have b{2 * i + 2} := pts (-{a0}) (-{a1}) 0 ({lean(DET)}) (fun v hv => by obtain ⟨{", ".join("h" if j == 2 * i + 1 else "_" for j in range(6))}⟩ := corners v hv; linarith) z hz')
        w(f'  have b5 := pts 0 0 (-1) 0 (fun v hv => by obtain ⟨_, _, _, _, h, _⟩ := corners v hv; linarith) z hz')
        w(f'  have b6 := pts 0 0 1 h (fun v hv => by obtain ⟨_, _, _, _, _, h⟩ := corners v hv; linarith) z hz')
        w('  refine ⟨by linarith, by linarith, by linarith, by linarith, by linarith, by linarith⟩')
        w('')
    w(f'''theorem t5Fam_box {HY} (k : Fin 6) : ∀ z ∈ t5Fam k '' t5 c1 c2 h, InT5 c1 c2 h z := by
  fin_cases k
''' + '\n'.join(f'  · exact tf{k}_box {HA}' for k in range(NP)) + '\n')
    # far: |x0| >= 2 or |x1| >= 2 (dual slabs), x2 != 0 (layers)
    FARD = '2 ≤ x 0 ∨ x 0 ≤ -2 ∨ 2 ≤ x 1 ∨ x 1 ≤ -2 ∨ 1 ≤ x 2 ∨ x 2 ≤ -1'
    w(f'set_option maxHeartbeats 4000000 in')
    w(f'''/-- **far translates of the cluster's box are separated** -/
theorem t5_far {HY} {{A B : Set Space}} (hA : ∀ z ∈ A, InT5 c1 c2 h z) (hBx : ∀ z ∈ B, InT5 c1 c2 h z)
    {{x : Fin 3 → ℤ}} (hfar : {FARD}) : volume (A ∩ (latR (t5B c1 c2 h) x +ᵥ B)) = 0 := by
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
            w(f'    refine null_of_sides (N := {N}) (c := {D}) {nzterm([DUAL[i][0] * sgn, DUAL[i][1] * sgn, 0])} ?_ ?_')
            w(f'    · intro z hz; obtain ⟨{", ".join(hA_)}⟩ := hA z hz; simp [inner3]; linarith')
            w(f'    · rintro _ ⟨w, hw, rfl⟩; obtain ⟨{", ".join(hB_)}⟩ := hBx w hw')
            w(f'      simp [inner3, latR_t5B, vadd_eq_add]; nlinarith [mul_le_mul_of_nonneg_left hr (show (0 : ℝ) ≤ {D} by nlinarith [sq3_pos]), {HINTS}]')
    for sgn, cond in ((1, '(1 : ℝ) ≤ (x 2 : ℝ)'), (-1, '(x 2 : ℝ) ≤ -1')):
        w(f'  · have hr : {cond} := by exact_mod_cast hc')
        if sgn == 1:
            w('    refine null_of_sides (N := !₂[0, 0, 1]) (c := h) (ne_zero_of_coord 2 (by simp)) ?_ ?_')
            w('    · intro z hz; obtain ⟨_, _, _, _, _, h1⟩ := hA z hz; simp [inner3]; linarith')
            w('    · rintro _ ⟨w, hw, rfl⟩; obtain ⟨_, _, _, _, h2, _⟩ := hBx w hw')
        else:
            w('    refine null_of_sides (N := !₂[0, 0, -1]) (c := 0) (ne_zero_of_coord 2 (by simp)) ?_ ?_')
            w('    · intro z hz; obtain ⟨_, _, _, _, h1, _⟩ := hA z hz; simp [inner3]; linarith')
            w('    · rintro _ ⟨w, hw, rfl⟩; obtain ⟨_, _, _, _, _, h2⟩ := hBx w hw')
        w('      simp [inner3, latR_t5B, vadd_eq_add]; nlinarith [mul_le_mul_of_nonneg_left hr hh.le]')
    w('')
    for (k, kk), nr in cases.items():
        same = k == kk
        for q, ((X, Y), (N, c)) in enumerate(nr):
            w('set_option maxHeartbeats 4000000 in')
            w(f'theorem t5_near_{k}_{kk}_{q} {HY} (x : Fin 3 → ℤ) (h0 : x 0 = {X}) (h1 : x 1 = {Y}) (h2 : x 2 = 0) :')
            w(f'    volume (tf{k} \'\' t5 c1 c2 h ∩ (latR (t5B c1 c2 h) x +ᵥ tf{kk} \'\' t5 c1 c2 h)) = 0 := by')
            w('  have r0 : (x 0 : ℝ) = ' + f'({X} : ℝ) := by exact_mod_cast h0')
            w('  have r1 : (x 1 : ℝ) = ' + f'({Y} : ℝ) := by exact_mod_cast h1')
            w('  have r2 : (x 2 : ℝ) = 0 := by exact_mod_cast h2')
            w('  simp only [t5, image_hull, ← convexHull_vadd]')
            w(f'  refine sep_null !₂[{", ".join(lean(x)[1:-1] for x in N)}] {nzterm(N)} {lean(c)} ?_ ?_')
            w('  · rintro _ ⟨v, hv, rfl⟩')
            w('    simp only [t5Pts, mem_insert_iff, mem_singleton_iff] at hv')
            w(f'    rcases hv with {rc} <;> rw [inner3] <;> simp [tf{k}_apply] <;> {NLH}')
            w('  · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩')
            w('    simp only [t5Pts, mem_insert_iff, mem_singleton_iff] at hv')
            w(f'    rcases hv with {rc} <;> rw [inner3] <;> simp [tf{kk}_apply, latR_t5B, vadd_eq_add, r0, r1, r2] <;> {NLH}')
            w('')
        w('set_option maxHeartbeats 4000000 in')
        w(f'theorem t5_null_{k}_{kk} {HY} (x : Fin 3 → ℤ)' + (' (hx : x ≠ 0)' if same else '') + ' :')
        w(f'    volume (tf{k} \'\' t5 c1 c2 h ∩ (latR (t5B c1 c2 h) x +ᵥ tf{kk} \'\' t5 c1 c2 h)) = 0 := by')
        if same:
            w('  have hx\' : ¬ (x 0 = 0 ∧ x 1 = 0 ∧ x 2 = 0) := fun ⟨a, b, c⟩ => hx (funext fun r => by fin_cases r <;> simp [a, b, c])')
        w(f'  by_cases hfar : {FARD}')
        w(f'  · exact t5_far {HA} (tf{k}_box {HA}) (tf{kk}_box {HA}) hfar')
        w('  obtain ⟨a, ha⟩ : ∃ a, x 0 = a := ⟨_, rfl⟩')
        w('  obtain ⟨b, hb⟩ : ∃ b, x 1 = b := ⟨_, rfl⟩')
        w('  have hc : x 2 = 0 := by omega')
        w('  rw [ha, hb] at hfar' + (' hx\'' if same else ''))
        w('  have ba0 : -1 ≤ a := by omega')
        w('  have ba1 : a ≤ 1 := by omega')
        w('  have bb0 : -1 ≤ b := by omega')
        w('  have bb1 : b ≤ 1 := by omega')
        tries = ' | '.join(f'exact t5_near_{k}_{kk}_{q} {HA} x ha hb hc' for q in range(len(nr)))
        w(f'  interval_cases a <;> interval_cases b <;> first | omega | {tries}')
        w('')
    # volume: cones from corner 0 (A at z = 0). SUPERSEDED 12 Dec: this dissection needs c1 > 1/2 (true on the region,
    # beyond nlinarith); lean/Hepta7VT.lean's t5T0..t5T8 and t5_volume come from gen_t5_vol.py (fan from A, all linear).
    P1 = np.array([[ev(x, (1.0, -1.2, 1.0)) for x in p] for p in PS]); hull = ConvexHull(P1)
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
    target = sp.expand(DET / 6 * h)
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
        w(f'def t5T{i} (c1 c2 h : ℝ) : Set Space := convexHull ℝ {{{", ".join(PT[q] for q in tq)}}}')
    w('')
    VOL = lean(target)
    TV = f'(by intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp <;> {NLH})'
    w('set_option maxHeartbeats 8000000 in')
    w(f'theorem t5_volume {HY} : ENNReal.ofReal {VOL} ≤ volume (t5 c1 c2 h) := by')
    for i in range(len(tets)):
        w(f'  have tsub{i} : t5T{i} c1 c2 h ⊆ t5 c1 c2 h := by')
        w(f'    unfold t5T{i}; apply convexHull_min _ (convex_t5 c1 c2 h)')
        w(f'    intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv')
        w(f'    rcases hv with rfl | rfl | rfl | rfl <;> exact subset_convexHull ℝ _ (by simp [t5Pts])')
    expr = 'tsub0'
    for i in range(1, len(tets)): expr = f'union_subset ({expr}) tsub{i}'
    w('  have hsub : ' + ' ∪ '.join(f't5T{i} c1 c2 h' for i in range(len(tets))) + ' ⊆ t5 c1 c2 h :=')
    w('    ' + expr)
    for i, (tq, Dt, sg) in enumerate(tets):
        absl = 'abs_of_nonneg' if sg == 1 else 'abs_of_nonpos'
        w(f'  have v{i} : ENNReal.ofReal {lean(sg * Dt / 6)} ≤ volume (t5T{i} c1 c2 h) := tet_vol (by')
        w(f'    rw [sub6_mk3, sub6_mk3, sub6_mk3, rdet6_mk3, {absl} (by nlinarith [{HINTS}])]; nlinarith [{HINTS}])')
    for j in range(1, len(tets)):
        parts = []
        for i in range(j):
            N, c0 = tsep[(i, j)]
            parts.append(f'(sep_null !₂[{", ".join(lean(x)[1:-1] for x in N)}] {nzterm(N)} {lean(c0)} {TV} {TV})')
        ex = parts[0]
        for q in parts[1:]: ex = f'(null_union {ex} {q})'
        w(f'  have n{j} : volume ((' + ' ∪ '.join(f't5T{i} c1 c2 h' for i in range(j)) + f') ∩ t5T{j} c1 c2 h) = 0 := {ex}')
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
    w(f'''/-- **the tiling of the right prism on the type-5 pentagon** -/
theorem t5_isTiling {HY} :
    IsTiling (t5 c1 c2 h) (fun p : Fin 6 × (Fin 3 → ℤ) =>
      (t5Fam p.1).trans (AffineIsometryEquiv.constVAdd ℝ Space (latR (t5B c1 c2 h) p.2))) := by
  have hdet : rdet (t5B c1 c2 h 0) (t5B c1 c2 h 1) (t5B c1 c2 h 2) = 6 * {VOL} := by
    simp [t5B, rdet]; ring_nf; try nlinarith [sq3_mul, congrArg (· * h) sq3_mul, congrArg (· * (c1 * c1 * h)) sq3_mul, congrArg (· * (c2 * c2 * h)) sq3_mul, congrArg (· * (c1 * c2 * h)) sq3_mul]
  have hpos : 0 < 6 * {VOL} := by nlinarith [sq3_pos, mul_pos hh sq3_pos, sq_nonneg c1, sq_nonneg c2, mul_pos hB hB, congrArg (· * h) sq3_mul]
  refine tiling_of_cells (b := t5B c1 c2 h) (by rw [hdet]; exact hpos.ne') (isCompact_t5 c1 c2 h) (convex_t5 c1 c2 h) t5Fam ?_ ?_
  · intro k k' x hkx
    fin_cases k <;> fin_cases k\'''')
    for k in range(NP):
        for kk in range(NP):
            if k == kk: w(f'    · exact t5_null_{k}_{kk} {HA} x (fun h => hkx ⟨rfl, h⟩)')
            else: w(f'    · exact t5_null_{k}_{kk} {HA} x')
    w(f'''  · rw [hdet, abs_of_pos hpos]
    simp only [Fin.sum_univ_succ, Fin.sum_univ_zero, volume_isometry_image]
    have hv := t5_volume {HA}
    have hs : ∀ (x y : ℝ) (z w : ENNReal), ENNReal.ofReal x ≤ z → ENNReal.ofReal y ≤ w →
        ENNReal.ofReal (x + y) ≤ z + w := fun x y z w h1 h2 => ENNReal.ofReal_add_le.trans (add_le_add h1 h2)
    have hv0 : ENNReal.ofReal 0 ≤ (0 : ENNReal) := by simp
    rw [show 6 * {VOL} = {VOL} + ({VOL} + ({VOL} + ({VOL} + ({VOL} + ({VOL} + 0))))) by ring]
    exact hs _ _ _ _ hv (hs _ _ _ _ hv (hs _ _ _ _ hv (hs _ _ _ _ hv (hs _ _ _ _ hv (hs _ _ _ _ hv hv0)))))

variable (c1 c2 h) in
/-- **Goldberg's 7-V** (right prisms): the right prism of height `h` on the type-5 pentagon in normal form -/
def goldberg7V : Set Space := t5 c1 c2 h

theorem goldberg7V_fillsSpace {HY} : FillsSpace (goldberg7V c1 c2 h) := ⟨_, _, t5_isTiling {HA}⟩

end TypeFive

end GoldbergRevisited''')
    open(sys.argv[2], 'w').write('\n'.join(L) + '\n')
    print('lines', len(L), 'tets', len(tets), file=sys.stderr)
