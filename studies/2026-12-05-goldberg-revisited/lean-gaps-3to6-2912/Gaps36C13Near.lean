import Gaps36HullLocal
/-!
# Lean gaps Parts III-VI (29 Dec 2026): the 13-I family, the 26 near orbit points and the mirror

For `0 < a ≤ 1/4` and `h > 0` the Dirichlet region `cell13 a h` of Part V, Section 4.11 is cut out by the bisector
planes of 26 orbit points (`near13`): the six translation neighbours `(±1, 0, 0)`, `(0, ±1, 0)`, `(0, 0, ±2h)` put
the region in a box, and in the box every other orbit point is farther from every point of the region than one of
twenty listed points, coordinate by coordinate (`clamp1`, `clamp01`, `clampm10`, `clampZe`, `clampZo`).

`cell13_swap`: the mirror `x ↔ y` takes `cell13 a h` to `cell13 (1/2 - a) h`; `faceData_swap`: face data are kept.
So every statement for `0 < a ≤ 1/4` gives the same statement for `1/4 ≤ a < 1/2`.

`slack_eval`, `pos_of_ends`, `pos_of_tail`: the two arithmetic steps of the generated region files.

With Claude (Anthropic).
-/
set_option linter.unusedTactic false
set_option linter.unreachableTactic false
set_option linter.unnecessarySeqFocus false
set_option linter.unusedSimpArgs false

namespace GoldbergRevisited
open Set

/-- squared distance from `x` to `(X, Y, W)` -/
noncomputable def E13 (x : Space) (X Y W : ℝ) : ℝ := (x 0 - X) ^ 2 + (x 1 - Y) ^ 2 + (x 2 - W) ^ 2

theorem distSq13 (x : Space) (X Y W : ℝ) : dist x !₂[X, Y, W] ^ 2 = E13 x X Y W := by
  rw [EuclideanSpace.dist_eq, Real.sq_sqrt (by positivity)]
  simp [Fin.sum_univ_three, Real.dist_eq, sq_abs, E13]

theorem dist_le_iffE (x : Space) (X Y W X' Y' W' : ℝ) :
    dist x !₂[X, Y, W] ≤ dist x !₂[X', Y', W'] ↔ E13 x X Y W ≤ E13 x X' Y' W' := by
  rw [← distSq13, ← distSq13]
  exact (pow_le_pow_iff_left₀ dist_nonneg dist_nonneg (by norm_num)).symm

/-- membership in the region by squared distances to all orbit points -/
theorem cell13_iffE (a h : ℝ) (x : Space) : x ∈ cell13 a h ↔ ∀ (k : Fin 4) (l m n : ℤ),
    E13 x a (1 / 2 - a) 0 ≤ E13 x ((l : ℝ) + cx4 k a) ((m : ℝ) + cy4 k a) (h * ((par4 k + 2 * n : ℤ) : ℝ)) := by
  simp only [cell13, dirichletCell, mem_ofPred_eq]
  constructor
  · intro H k l m n
    have := H (k, l, m, n)
    rw [g13_p, p13, dist_le_iffE] at this
    exact this
  · rintro H ⟨k, l, m, n⟩
    rw [g13_p, p13, dist_le_iffE]
    exact H k l m n

theorem inner_lit (p q r : ℝ) (x : Space) : inner ℝ (!₂[p, q, r] : Space) x = p * x 0 + q * x 1 + r * x 2 := by
  rw [inner3]; rfl

/-- the bisector plane of `p13 a` and the point `(X, Y, h Z)` (with `D = h²`): normal and offset -/
noncomputable def pl13 (a D h X Y Z : ℝ) : Space × ℝ :=
  (!₂[X - a, Y - (1 / 2 - a), h * Z], (X ^ 2 + Y ^ 2 + D * Z ^ 2 - a ^ 2 - (1 / 2 - a) ^ 2) / 2)

theorem pl13_E (a D h X Y Z : ℝ) (hD : h ^ 2 = D) (x : Space) :
    inner ℝ (pl13 a D h X Y Z).1 x ≤ (pl13 a D h X Y Z).2 ↔ E13 x a (1 / 2 - a) 0 ≤ E13 x X Y (h * Z) := by
  subst hD
  simp only [pl13, inner_lit, E13]
  constructor <;> intro H <;> linarith [H]

/-- the slack of a corner `(px/q, py/q, h pz/q)` against a bisector plane, as one fraction -/
theorem slack_eval (a D h X Y Z px py pz q : ℝ) (hD : h ^ 2 = D) (hq : q ≠ 0) :
    (pl13 a D h X Y Z).2 - inner ℝ (pl13 a D h X Y Z).1 (!₂[px / q, py / q, h * (pz / q)]) =
      ((X ^ 2 + Y ^ 2 + D * Z ^ 2 - a ^ 2 - (1 / 2 - a) ^ 2) / 2 * q -
        ((X - a) * px + (Y - (1 / 2 - a)) * py + D * Z * pz)) / q := by
  subst hD
  simp only [pl13, inner3v]
  field_simp
  try ring

/-- the 26 near orbit points: `(k, l, m, n)` -/
def nidx : Fin 26 → I13 := ![(0, 1, 0, 0), (0, -1, 0, 0), (0, 0, 1, 0), (0, 0, -1, 0), (0, 0, 0, 1), (0, 0, 0, -1),
  (2, 0, 0, 0), (2, 0, 1, 0), (2, 1, 0, 0), (2, 1, 1, 0),
  (1, 0, 0, 0), (1, 0, 0, -1), (1, 0, 1, 0), (1, 0, 1, -1), (1, 1, 0, 0), (1, 1, 0, -1), (1, 1, 1, 0), (1, 1, 1, -1),
  (3, -1, 0, 0), (3, -1, 0, -1), (3, -1, 1, 0), (3, -1, 1, -1), (3, 0, 0, 0), (3, 0, 0, -1), (3, 0, 1, 0), (3, 0, 1, -1)]

/-- their coordinates `x`, `y` and `z / h` -/
noncomputable def nnX (a : ℝ) : Fin 26 → ℝ := ![1 + a, a - 1, a, a, a, a, -a, -a, 1 - a, 1 - a,
  a - 1 / 2, a - 1 / 2, a - 1 / 2, a - 1 / 2, a + 1 / 2, a + 1 / 2, a + 1 / 2, a + 1 / 2,
  -1 / 2 - a, -1 / 2 - a, -1 / 2 - a, -1 / 2 - a, 1 / 2 - a, 1 / 2 - a, 1 / 2 - a, 1 / 2 - a]
noncomputable def nnY (a : ℝ) : Fin 26 → ℝ := ![1 / 2 - a, 1 / 2 - a, 3 / 2 - a, -1 / 2 - a, 1 / 2 - a, 1 / 2 - a,
  a - 1 / 2, a + 1 / 2, a - 1 / 2, a + 1 / 2, a, a, 1 + a, 1 + a, a, a, 1 + a, 1 + a,
  -a, -a, 1 - a, 1 - a, -a, -a, 1 - a, 1 - a]
noncomputable def nnZ : Fin 26 → ℝ := ![0, 0, 0, 0, 2, -2, 0, 0, 0, 0, 1, -1, 1, -1, 1, -1, 1, -1, 1, -1, 1, -1, 1, -1, 1, -1]

/-- the bisector planes of the 26 near points -/
noncomputable def nn13 (a D h : ℝ) (j : Fin 26) : Space × ℝ := pl13 a D h (nnX a j) (nnY a j) (nnZ j)

theorem nn_pt (a h : ℝ) (x : Space) (j : Fin 26) : E13 x (nnX a j) (nnY a j) (h * nnZ j) =
    E13 x (((nidx j).2.1 : ℤ) + cx4 (nidx j).1 a) (((nidx j).2.2.1 : ℤ) + cy4 (nidx j).1 a)
      (h * ((par4 (nidx j).1 + 2 * (nidx j).2.2.2 : ℤ) : ℝ)) := by
  fin_cases j <;> simp [nidx, nnX, nnY, nnZ, cx4, cy4, par4, E13] <;> ring

theorem clamp1 (w : ℝ) (l : ℤ) (h1 : -1 / 2 ≤ w) (h2 : w ≤ 1 / 2) : w ^ 2 ≤ (w - l) ^ 2 := by
  rcases le_or_gt l 0 with hl | hl
  · rcases eq_or_lt_of_le hl with hl | hl
    · subst hl; simp
    · have : (l : ℝ) ≤ -1 := by exact_mod_cast (show l ≤ -1 by omega)
      nlinarith [mul_nonneg (by linarith : (0 : ℝ) ≤ -l) (by linarith : (0 : ℝ) ≤ 2 * w - l)]
  · have : (1 : ℝ) ≤ l := by exact_mod_cast (show 1 ≤ l by omega)
    nlinarith [mul_nonneg (by linarith : (0 : ℝ) ≤ l) (by linarith : (0 : ℝ) ≤ l - 2 * w)]

theorem clamp01 (w : ℝ) (l : ℤ) (h1 : -1 / 2 ≤ w) (h2 : w ≤ 3 / 2) :
    (w - 0) ^ 2 ≤ (w - l) ^ 2 ∨ (w - 1) ^ 2 ≤ (w - l) ^ 2 := by
  rcases le_or_gt l 0 with hl | hl
  · left
    rcases eq_or_lt_of_le hl with hl | hl
    · subst hl; simp
    · have : (l : ℝ) ≤ -1 := by exact_mod_cast (show l ≤ -1 by omega)
      nlinarith [mul_nonneg (by linarith : (0 : ℝ) ≤ -l) (by linarith : (0 : ℝ) ≤ 2 * w - l)]
  · right
    rcases eq_or_lt_of_le (show 1 ≤ l by omega) with hl | hl
    · subst hl; simp
    · have : (2 : ℝ) ≤ l := by exact_mod_cast (show 2 ≤ l by omega)
      nlinarith [mul_nonneg (by linarith : (0 : ℝ) ≤ l - 1) (by linarith : (0 : ℝ) ≤ l + 1 - 2 * w)]

theorem clampm10 (w : ℝ) (l : ℤ) (h1 : -3 / 2 ≤ w) (h2 : w ≤ 1 / 2) :
    (w - (-1)) ^ 2 ≤ (w - l) ^ 2 ∨ (w - 0) ^ 2 ≤ (w - l) ^ 2 := by
  have := clamp01 (w + 1) (l + 1) (by linarith) (by linarith)
  push_cast at this
  rcases this with h | h
  · left; nlinarith [h]
  · right; nlinarith [h]

theorem clampZe (x h : ℝ) (n : ℤ) (hh : 0 < h) (h1 : -h ≤ x) (h2 : x ≤ h) :
    x ^ 2 ≤ (x - h * ((0 + 2 * n : ℤ) : ℝ)) ^ 2 := by
  push_cast
  rcases le_or_gt n 0 with hn | hn
  · rcases eq_or_lt_of_le hn with hn | hn
    · subst hn; simp
    · have : (n : ℝ) ≤ -1 := by exact_mod_cast (show n ≤ -1 by omega)
      nlinarith [mul_nonneg (mul_nonneg hh.le (by linarith : (0 : ℝ) ≤ -n)) (by nlinarith : (0 : ℝ) ≤ x - n * h)]
  · have : (1 : ℝ) ≤ n := by exact_mod_cast (show 1 ≤ n by omega)
    nlinarith [mul_nonneg (mul_nonneg hh.le (by linarith : (0 : ℝ) ≤ n)) (by nlinarith : (0 : ℝ) ≤ n * h - x)]

theorem clampZo (x h : ℝ) (n : ℤ) (hh : 0 < h) (h1 : -h ≤ x) (h2 : x ≤ h) :
    (x - h * 1) ^ 2 ≤ (x - h * ((1 + 2 * n : ℤ) : ℝ)) ^ 2 ∨ (x - h * (-1)) ^ 2 ≤ (x - h * ((1 + 2 * n : ℤ) : ℝ)) ^ 2 := by
  push_cast
  rcases le_or_gt 0 n with hn | hn
  · left
    have : (0 : ℝ) ≤ n := by exact_mod_cast hn
    nlinarith [mul_nonneg (mul_nonneg hh.le this) (by nlinarith : (0 : ℝ) ≤ h * (1 + n) - x)]
  · right
    have : (n : ℝ) ≤ -1 := by exact_mod_cast (show n ≤ -1 by omega)
    nlinarith [mul_nonneg (mul_nonneg hh.le (by linarith : (0 : ℝ) ≤ -1 - n)) (by nlinarith : (0 : ℝ) ≤ x + h * (-n))]

set_option maxHeartbeats 1000000 in
/-- **in the box, the 26 near points decide**: an orbit point is never nearer than all of them -/
theorem near_core {a h : ℝ} (x : Space) (ha0 : 0 < a) (ha1 : a ≤ 1 / 4) (hh : 0 < h)
    (H : ∀ j : Fin 26, E13 x a (1 / 2 - a) 0 ≤ E13 x (nnX a j) (nnY a j) (h * nnZ j)) (k : Fin 4) (l m n : ℤ) :
    E13 x a (1 / 2 - a) 0 ≤ E13 x ((l : ℝ) + cx4 k a) ((m : ℝ) + cy4 k a) (h * ((par4 k + 2 * n : ℤ) : ℝ)) := by
  have t0 := H 0; have t1 := H 1; have t2 := H 2; have t3 := H 3; have t4 := H 4; have t5 := H 5
  have t6 := H 6; have t7 := H 7; have t8 := H 8; have t9 := H 9; have t10 := H 10; have t11 := H 11
  have t12 := H 12; have t13 := H 13; have t14 := H 14; have t15 := H 15; have t16 := H 16; have t17 := H 17
  have t18 := H 18; have t19 := H 19; have t20 := H 20; have t21 := H 21; have t22 := H 22; have t23 := H 23
  have t24 := H 24; have t25 := H 25
  simp [nnX, nnY, nnZ, E13] at t0 t1 t2 t3 t4 t5 t6 t7 t8 t9 t10 t11 t12 t13 t14 t15 t16 t17 t18 t19 t20 t21 t22 t23 t24 t25
  have bx1 : x 0 - a ≤ 1 / 2 := by linarith [t0]
  have bx2 : a - x 0 ≤ 1 / 2 := by linarith [t1]
  have by1 : x 1 - (1 / 2 - a) ≤ 1 / 2 := by linarith [t2]
  have by2 : (1 / 2 - a) - x 1 ≤ 1 / 2 := by linarith [t3]
  have bz1 : x 2 ≤ h := by
    by_contra hc; push_neg at hc; linarith [t4, mul_pos hh (sub_pos.2 hc)]
  have bz2 : -h ≤ x 2 := by
    by_contra hc; push_neg at hc; linarith [t5, mul_pos hh (show 0 < -h - x 2 by linarith)]
  simp only [E13]
  fin_cases k
  · simp [cx4, cy4, par4]
    have cx := clamp1 (x 0 - a) l (by linarith) (by linarith)
    have cy := clamp1 (x 1 - (1 / 2 - a)) m (by linarith) (by linarith)
    have cz := clampZe (x 2) h n hh bz2 bz1
    push_cast at cz
    clear t6 t7 t8 t9 t10 t11 t12 t13 t14 t15 t16 t17 t18 t19 t20 t21 t22 t23 t24 t25 H
    linarith [cx, cy, cz]
  · simp [cx4, cy4, par4]
    have cx := clamp01 (x 0 - (a - 1 / 2)) l (by linarith) (by linarith)
    have cy := clamp01 (x 1 - a) m (by linarith) (by linarith)
    have cz := clampZo (x 2) h n hh bz2 bz1
    push_cast at cz
    clear t6 t7 t8 t9 t18 t19 t20 t21 t22 t23 t24 t25 H
    rcases cx with cx | cx <;> rcases cy with cy | cy <;> rcases cz with cz | cz <;> linarith
  · simp [cx4, cy4, par4]
    have cx := clamp01 (x 0 - (-a)) l (by linarith) (by linarith)
    have cy := clamp01 (x 1 - (a - 1 / 2)) m (by linarith) (by linarith)
    have cz := clampZe (x 2) h n hh bz2 bz1
    push_cast at cz
    clear t10 t11 t12 t13 t14 t15 t16 t17 t18 t19 t20 t21 t22 t23 t24 t25 H
    rcases cx with cx | cx <;> rcases cy with cy | cy <;> linarith
  · simp [cx4, cy4, par4]
    have cx := clampm10 (x 0 - (1 / 2 - a)) l (by linarith) (by linarith)
    have cy := clamp01 (x 1 - (-a)) m (by linarith) (by linarith)
    have cz := clampZo (x 2) h n hh bz2 bz1
    push_cast at cz
    clear t6 t7 t8 t9 t10 t11 t12 t13 t14 t15 t16 t17 H
    rcases cx with cx | cx <;> rcases cy with cy | cy <;> rcases cz with cz | cz <;> linarith

/-- **the region is cut out by the 26 near planes** (`0 < a ≤ 1/4`, `h > 0`, `D = h²`) -/
theorem near13 {a D h : ℝ} (ha0 : 0 < a) (ha1 : a ≤ 1 / 4) (hh : 0 < h) (hD : h ^ 2 = D) (x : Space) :
    x ∈ cell13 a h ↔ ∀ j : Fin 26, inner ℝ (nn13 a D h j).1 x ≤ (nn13 a D h j).2 := by
  simp only [nn13, pl13_E a D h _ _ _ hD]
  rw [cell13_iffE]
  constructor
  · intro H j
    rw [nn_pt]
    exact H _ _ _ _
  · intro H
    exact near_core x ha0 ha1 hh H

/-- the corners of the region lie in it, and the region lies in the polytope of any subset of the near planes -/
theorem cell13_eq_hull {a D h : ℝ} (ha0 : 0 < a) (ha1 : a ≤ 1 / 4) (hh : 0 < h) (hD : h ^ 2 = D)
    {nv nf : ℕ} (V : Fin nv → Space) (fR : Fin nf → Fin 26)
    (hV : ∀ i j, inner ℝ (nn13 a D h j).1 (V i) ≤ (nn13 a D h j).2)
    (hH : {x | ∀ j, inner ℝ (nn13 a D h (fR j)).1 x ≤ (nn13 a D h (fR j)).2} = convexHull ℝ (Set.range V)) :
    cell13 a h = convexHull ℝ (Set.range V) := by
  apply Set.Subset.antisymm
  · intro x hx
    rw [← hH]
    exact fun j => (near13 ha0 ha1 hh hD x).1 hx (fR j)
  · refine convexHull_min ?_ (dirichletCell_convex _ _)
    rintro _ ⟨i, rfl⟩
    exact (near13 ha0 ha1 hh hD (V i)).2 (hV i)


/-- the slack of `v` against near plane `j` -/
noncomputable def sl13 (a D h : ℝ) (v : Space) (j : Fin 26) : ℝ := (nn13 a D h j).2 - inner ℝ (nn13 a D h j).1 v

/-- **one region, from its tables**: slacks of the corners against the 26 near planes (zero on the incidences, positive
otherwise), and the decidable facts of `hull_of_slack` and `faceData_of_slack` on the facets `fR` -/
theorem region_main {a D h : ℝ} (ha0 : 0 < a) (ha1 : a ≤ 1 / 4) (hh : 0 < h) (hD : h ^ 2 = D)
    {nv nf ne : ℕ} {fs vs : List (ℕ × ℕ)} (V : Fin nv → Space) (I : Fin nv → Fin 26 → Bool) (fR : Fin nf → Fin 26)
    (hnv : 0 < nv) (hall : ∀ i j, if I i j = true then sl13 a D h (V i) j = 0 else 0 < sl13 a D h (V i) j)
    (I' : Fin nv → Fin nf → Bool) (hI : ∀ i j, I' i j = I i (fR j))
    (quad : Fin nv → Bool) (J : Fin nv → Fin 4 → Fin nf) (W : Fin nv → Fin 4 → Fin nv)
    (hL : ∀ i, (∀ a, I' i (J i a) = true) ∧
      (if quad i = true then
        I' (W i 0) (J i 3) = true ∧ I' (W i 0) (J i 0) = true ∧ I' (W i 0) (J i 1) = false ∧ I' (W i 0) (J i 2) = false ∧
        I' (W i 1) (J i 0) = true ∧ I' (W i 1) (J i 1) = true ∧ I' (W i 1) (J i 2) = false ∧ I' (W i 1) (J i 3) = false ∧
        I' (W i 2) (J i 1) = true ∧ I' (W i 2) (J i 2) = true ∧ I' (W i 2) (J i 3) = false ∧ I' (W i 2) (J i 0) = false ∧
        I' (W i 3) (J i 2) = true ∧ I' (W i 3) (J i 3) = true ∧ I' (W i 3) (J i 0) = false ∧ I' (W i 3) (J i 1) = false
      else
        I' (W i 0) (J i 0) = false ∧ I' (W i 0) (J i 1) = true ∧ I' (W i 0) (J i 2) = true ∧
        I' (W i 1) (J i 0) = true ∧ I' (W i 1) (J i 1) = false ∧ I' (W i 1) (J i 2) = true ∧
        I' (W i 2) (J i 0) = true ∧ I' (W i 2) (J i 1) = true ∧ I' (W i 2) (J i 2) = false))
    (Wf : Fin nf → Fin nv × Fin nv × Fin nv × Fin nf × Fin nf)
    (hrow : ∀ i i', i ≠ i' → ∃ j, I' i j ≠ I' i' j)
    (hoff : ∀ j, ∃ i, I' i j = false)
    (hW : ∀ j, I' (Wf j).1 j = true ∧ I' (Wf j).2.1 j = true ∧ I' (Wf j).2.2.1 j = true ∧ I' (Wf j).1 (Wf j).2.2.2.1 = true ∧
      I' (Wf j).2.1 (Wf j).2.2.2.1 = true ∧ I' (Wf j).2.2.1 (Wf j).2.2.2.1 = false ∧ I' (Wf j).1 (Wf j).2.2.2.2 = true ∧
      I' (Wf j).2.1 (Wf j).2.2.2.2 = false)
    (hcomb : (∀ i, 3 ≤ (Finset.univ.filter fun j => I' i j = true).card) ∧
      (∀ j k, j ≠ k → ∃ i, I' i j ≠ I' i k) ∧
      (Finset.univ.filter fun p : Fin nf × Fin nf =>
        p.1 < p.2 ∧ 2 ≤ (Finset.univ.filter fun i => I' i p.1 = true ∧ I' i p.2 = true).card).card = ne ∧
      nv + nf = ne + 2 ∧
      (∀ q ∈ fs, (Finset.univ.filter fun j => (Finset.univ.filter fun i => I' i j = true).card = q.1).card = q.2) ∧
      (∀ q ∈ vs, (Finset.univ.filter fun i => (Finset.univ.filter fun j => I' i j = true).card = q.1).card = q.2) ∧
      (fs.map Prod.snd).sum = nf ∧ (vs.map Prod.snd).sum = nv) :
    cell13 a h = convexHull ℝ (Set.range V) ∧ Octahedra.FaceData (cell13 a h) nv nf ne fs vs := by
  have hS : ∀ i j, inner ℝ (nn13 a D h (fR j)).1 (V i) + sl13 a D h (V i) (fR j) = (nn13 a D h (fR j)).2 ∧
      (if I' i j = true then sl13 a D h (V i) (fR j) = 0 else 0 < sl13 a D h (V i) (fR j)) :=
    fun i j => ⟨by simp only [sl13]; ring, by rw [hI]; exact hall i (fR j)⟩
  have hH := hull_of_slack V (fun j => nn13 a D h (fR j)) I' (fun i j => sl13 a D h (V i) (fR j)) hnv hS quad J W hL
  have hc := cell13_eq_hull ha0 ha1 hh hD V fR (fun i j => by
    have := hall i j; simp only [sl13] at this; split_ifs at this <;> linarith) hH
  exact ⟨hc, faceData_of_slack V (fun j => nn13 a D h (fR j)) I' (fun i j => sl13 a D h (V i) (fR j)) Wf hc hS hrow hoff hW hcomb⟩

/-! ### the mirror `x ↔ y` -/

/-- the mirror `x ↔ y` -/
noncomputable def mir13 : Space → Space := fun z => !₂[z 1, z 0, z 2]

theorem mir13_swap (z : Space) : mir13 (mir13 z) = z := by
  ext i; fin_cases i <;> simp [mir13]

theorem mir13_inner (u v : Space) : inner ℝ (mir13 u) (mir13 v) = inner ℝ u v := by
  rw [inner3, inner3]; simp [mir13]; ring

/-- the mirror as a linear map -/
noncomputable def swapL : Space →ₗ[ℝ] Space where
  toFun := mir13
  map_add' u v := by ext i; fin_cases i <;> simp [mir13]
  map_smul' r u := by ext i; fin_cases i <;> simp [mir13]

theorem swapL_apply (z : Space) : swapL z = mir13 z := rfl

theorem swapL_coe : ⇑swapL = mir13 := rfl

theorem mir13_injective : Function.Injective mir13 := fun u v h => by
  rw [← mir13_swap u, h, mir13_swap]

/-- face data are kept by the mirror -/
theorem faceData_swap {P : Set Space} {nv nf ne : ℕ} {fs vs : List (ℕ × ℕ)}
    (hF : Octahedra.FaceData P nv nf ne fs vs) : Octahedra.FaceData (mir13 '' P) nv nf ne fs vs := by
  obtain ⟨V, N, I, hP, hinj, hle, hiff, hN, hli, hrest⟩ := hF
  refine ⟨mir13 ∘ V, fun j => (mir13 (N j).1, (N j).2), I, ?_, mir13_injective.comp hinj, ?_, ?_, ?_, ?_, hrest⟩
  · rw [hP, Set.range_comp]
    have := LinearMap.image_convexHull swapL (Set.range V)
    simpa only [swapL_coe] using this
  · intro i j; simp only [Function.comp, mir13_inner]; exact hle i j
  · intro i j; simp only [Function.comp, mir13_inner]; exact hiff i j
  · intro j h0
    apply hN j
    have := congrArg mir13 h0
    rw [mir13_swap] at this
    rw [this]; ext i; fin_cases i <;> simp [mir13]
  · intro j
    obtain ⟨a, b, c, h1, h2, h3, hl⟩ := hli j
    refine ⟨a, b, c, h1, h2, h3, ?_⟩
    have hk : LinearMap.ker swapL = ⊥ := LinearMap.ker_eq_bot.2 mir13_injective
    have := hl.map' swapL hk
    convert this using 1
    funext i; fin_cases i <;> simp [swapL_apply, Function.comp, map_sub] <;>
      (ext c; fin_cases c <;> simp [mir13])

theorem swap_mem (a h : ℝ) (x : Space) : mir13 x ∈ cell13 a h ↔ x ∈ cell13 (1 / 2 - a) h := by
  rw [cell13_iffE, cell13_iffE]
  constructor
  · intro H k l m n
    fin_cases k
    · have := H 0 m l n; simp [E13, mir13, cx4, cy4, par4] at this ⊢; linarith
    · have := H 3 m l n; simp [E13, mir13, cx4, cy4, par4] at this ⊢; linarith
    · have := H 2 m l n; simp [E13, mir13, cx4, cy4, par4] at this ⊢; linarith
    · have := H 1 m l n; simp [E13, mir13, cx4, cy4, par4] at this ⊢; linarith
  · intro H k l m n
    fin_cases k
    · have := H 0 m l n; simp [E13, mir13, cx4, cy4, par4] at this ⊢; linarith
    · have := H 3 m l n; simp [E13, mir13, cx4, cy4, par4] at this ⊢; linarith
    · have := H 2 m l n; simp [E13, mir13, cx4, cy4, par4] at this ⊢; linarith
    · have := H 1 m l n; simp [E13, mir13, cx4, cy4, par4] at this ⊢; linarith

/-- **the mirror `x ↔ y` takes the member `a` to the member `1/2 - a`** -/
theorem cell13_swap (a h : ℝ) : cell13 (1 / 2 - a) h = mir13 '' cell13 a h := by
  ext x
  constructor
  · intro hx
    refine ⟨mir13 x, ?_, mir13_swap x⟩
    rw [swap_mem]; exact hx
  · rintro ⟨y, hy, rfl⟩
    rw [← swap_mem, mir13_swap]; exact hy

/-! ### positivity of a factor linear in `D` -/

theorem pos_of_ends {f A B L U D : ℝ} (hA : 0 ≤ A) (hB : 0 ≤ B) (hAB : 0 < A + B) (hL : L < D) (hU : D < U)
    (he : (U - L) * f = A * (U - D) + B * (D - L)) : 0 < f := by
  have hUL : 0 < U - L := by linarith
  have key : 0 < A * (U - D) + B * (D - L) := by
    rcases eq_or_lt_of_le hA with h0 | h0
    · have : 0 < B := by linarith
      rw [← h0]; nlinarith [mul_pos this (sub_pos.2 hL)]
    · nlinarith [mul_pos h0 (sub_pos.2 hU), mul_nonneg hB (sub_pos.2 hL).le]
  rw [← he] at key
  by_contra hf; push_neg at hf
  nlinarith [mul_nonpos_of_nonneg_of_nonpos hUL.le hf]

theorem pos_of_tail {f B f1 U D : ℝ} (hB : 0 ≤ B) (hf1 : 0 ≤ f1) (hs : 0 < B + f1) (hU : U < D)
    (he : f = B + f1 * (D - U)) : 0 < f := by
  rw [he]
  rcases eq_or_lt_of_le hB with h0 | h0
  · have : 0 < f1 := by linarith
    rw [← h0]; nlinarith [mul_pos this (sub_pos.2 hU)]
  · nlinarith [mul_nonneg hf1 (sub_pos.2 hU).le]

end GoldbergRevisited
