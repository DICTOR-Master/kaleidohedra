import GoldbergRevisited.Hepta7XXIX
/-!
# Area 3 (29 Dec 2026): Goldberg's 12-X and 12-X-0 for every inner point P and every 0 ≤ d ≤ L

Written by `scripts/area3_gen_12xfam.py` of the atlas study (this file: the cell, the six motions, and every pair of copies
separated by a plane). Goldberg, Part VII: 12-X is the cell over the hexagon `E₁ O₁₂ E₂ O₂₃ E₃ O₃₁` (`O_ij` the mirror image of
the inner point `P` of the equilateral triangle in the side `E_i E_j`) between the heights `±(L + d w_k / p_k)` over the kite
`E_i P E_j O_ij` (`w` the barycentric coordinates, `p` those of `P`): 12 quadrilateral faces; `d = L` is the reduced 12-X-0.
Coordinates: layer normal `N = (1, 1, 1)`, `E₁ = 0`, `E₂ = (1, -1, 0)`, `E₃ = (1, 0, -1)`, `P = a E₂ + b E₃`; a point at
height `h` is moved by `h N`. Motions: the turns by 120 degrees about the axis through `E₁` (cyclic changes of the
coordinates) and the half-turn about the line `E₁E₂` at height `L`; lattice `(1, -2, 1)`, `(2, -1, -1)`, `4L (1, 1, 1)`.
With Claude (Anthropic).
-/
set_option linter.unusedVariables false
set_option linter.unusedTactic false
set_option linter.unreachableTactic false
namespace GoldbergRevisited
open Set MeasureTheory
open scoped Pointwise

theorem x_inner (n0 n1 n2 p q r : ℝ) :
    inner ℝ (!₂[n0, n1, n2] : Space) (!₂[p, q, r] : Space) = n0 * p + n1 * q + n2 * r := by
  rw [inner3]; simp

theorem ne_zero_of_sum {N : Space} (h : N 0 + N 1 + N 2 ≠ 0) : N ≠ 0 := by
  rintro rfl; simp at h

noncomputable def xM0 : Fin 3 → Fin 3 → ℝ := ![![1, 0, 0], ![0, 1, 0], ![0, 0, 1]]
noncomputable def xM1 : Fin 3 → Fin 3 → ℝ := ![![0, 0, 1], ![1, 0, 0], ![0, 1, 0]]
noncomputable def xM2 : Fin 3 → Fin 3 → ℝ := ![![0, 1, 0], ![0, 0, 1], ![1, 0, 0]]
noncomputable def xM3 : Fin 3 → Fin 3 → ℝ := ![![0, -1, 0], ![-1, 0, 0], ![0, 0, -1]]
noncomputable def xM4 : Fin 3 → Fin 3 → ℝ := ![![-1, 0, 0], ![0, 0, -1], ![0, -1, 0]]
noncomputable def xM5 : Fin 3 → Fin 3 → ℝ := ![![0, 0, -1], ![0, -1, 0], ![-1, 0, 0]]
theorem xM0_ortho : OrthoR xM0 := by unfold OrthoR; refine ⟨?_, ?_, ?_, ?_, ?_, ?_⟩ <;> simp [xM0]
theorem xM1_ortho : OrthoR xM1 := by unfold OrthoR; refine ⟨?_, ?_, ?_, ?_, ?_, ?_⟩ <;> simp [xM1]
theorem xM2_ortho : OrthoR xM2 := by unfold OrthoR; refine ⟨?_, ?_, ?_, ?_, ?_, ?_⟩ <;> simp [xM2]
theorem xM3_ortho : OrthoR xM3 := by unfold OrthoR; refine ⟨?_, ?_, ?_, ?_, ?_, ?_⟩ <;> simp [xM3]
theorem xM4_ortho : OrthoR xM4 := by unfold OrthoR; refine ⟨?_, ?_, ?_, ?_, ?_, ?_⟩ <;> simp [xM4]
theorem xM5_ortho : OrthoR xM5 := by unfold OrthoR; refine ⟨?_, ?_, ?_, ?_, ?_, ?_⟩ <;> simp [xM5]

section XFam
variable (a b L d : ℝ)

/-- the six motions: identity, the two turns about the axis through `E₁`, and the three followed by the half-turn about
the line `E₁E₂` at height `L` -/
noncomputable def xFam : Fin 6 → Space ≃ᵃⁱ[ℝ] Space :=
  ![isoR xM0 xM0_ortho !₂[0, 0, 0], isoR xM1 xM1_ortho !₂[0, 0, 0], isoR xM2 xM2_ortho !₂[0, 0, 0],
    isoR xM3 xM3_ortho !₂[2 * L, 2 * L, 2 * L], isoR xM4 xM4_ortho !₂[2 * L, 2 * L, 2 * L],
    isoR xM5 xM5_ortho !₂[2 * L, 2 * L, 2 * L]]

/-- the lattice -/
noncomputable def xB : Fin 3 → Space := ![!₂[1, -2, 1], !₂[2, -1, -1], !₂[4 * L, 4 * L, 4 * L]]

/-- the lattice vector with coordinates `x0, x1, x2` -/
noncomputable def xT (x0 x1 x2 : ℝ) : Space := !₂[x0 + 2 * x1 + 4 * L * x2, -2 * x0 - x1 + 4 * L * x2, x0 - x1 + 4 * L * x2]

theorem xlat (x : Fin 3 → ℤ) : latR (xB L) x = xT L (x 0) (x 1) (x 2) := by
  ext i; fin_cases i <;> simp [latR, xB, xT, Fin.sum_univ_three] <;> ring

/-- a moved corner, for each of the six motions -/
theorem xmv0 (t0 t1 t2 p q r : ℝ) :
    (!₂[t0, t1, t2] : Space) + xFam L 0 !₂[p, q, r] = !₂[t0 + p, t1 + q, t2 + r] := by
  ext i; fin_cases i <;> simp [xFam, isoR_coord, xM0] <;> ring
theorem xmv1 (t0 t1 t2 p q r : ℝ) :
    (!₂[t0, t1, t2] : Space) + xFam L 1 !₂[p, q, r] = !₂[t0 + r, t1 + p, t2 + q] := by
  ext i; fin_cases i <;> simp [xFam, isoR_coord, xM1] <;> ring
theorem xmv2 (t0 t1 t2 p q r : ℝ) :
    (!₂[t0, t1, t2] : Space) + xFam L 2 !₂[p, q, r] = !₂[t0 + q, t1 + r, t2 + p] := by
  ext i; fin_cases i <;> simp [xFam, isoR_coord, xM2] <;> ring
theorem xmv3 (t0 t1 t2 p q r : ℝ) :
    (!₂[t0, t1, t2] : Space) + xFam L 3 !₂[p, q, r] = !₂[t0 + 2 * L - q, t1 + 2 * L - p, t2 + 2 * L - r] := by
  ext i; fin_cases i <;> simp [xFam, isoR_coord, xM3] <;> ring
theorem xmv4 (t0 t1 t2 p q r : ℝ) :
    (!₂[t0, t1, t2] : Space) + xFam L 4 !₂[p, q, r] = !₂[t0 + 2 * L - p, t1 + 2 * L - r, t2 + 2 * L - q] := by
  ext i; fin_cases i <;> simp [xFam, isoR_coord, xM4] <;> ring
theorem xmv5 (t0 t1 t2 p q r : ℝ) :
    (!₂[t0, t1, t2] : Space) + xFam L 5 !₂[p, q, r] = !₂[t0 + 2 * L - r, t1 + 2 * L - q, t2 + 2 * L - p] := by
  ext i; fin_cases i <;> simp [xFam, isoR_coord, xM5] <;> ring

/-- the six motions in coordinates -/
theorem xap0 (w : Space) : xFam L 0 w = !₂[w 0, w 1, w 2] := by
  ext i; fin_cases i <;> simp [xFam, isoR_coord, xM0] <;> ring
theorem xap1 (w : Space) : xFam L 1 w = !₂[w 2, w 0, w 1] := by
  ext i; fin_cases i <;> simp [xFam, isoR_coord, xM1] <;> ring
theorem xap2 (w : Space) : xFam L 2 w = !₂[w 1, w 2, w 0] := by
  ext i; fin_cases i <;> simp [xFam, isoR_coord, xM2] <;> ring
theorem xap3 (w : Space) : xFam L 3 w = !₂[2 * L - w 1, 2 * L - w 0, 2 * L - w 2] := by
  ext i; fin_cases i <;> simp [xFam, isoR_coord, xM3] <;> ring
theorem xap4 (w : Space) : xFam L 4 w = !₂[2 * L - w 0, 2 * L - w 2, 2 * L - w 1] := by
  ext i; fin_cases i <;> simp [xFam, isoR_coord, xM4] <;> ring
theorem xap5 (w : Space) : xFam L 5 w = !₂[2 * L - w 2, 2 * L - w 1, 2 * L - w 0] := by
  ext i; fin_cases i <;> simp [xFam, isoR_coord, xM5] <;> ring


/-- the 14 corners of the cell: `E_i ± L N`, `O_ij ± (L - d) N`, `P ± (L + d) N` (`N = (1, 1, 1)`) -/
def xPts : Set Space :=
  {!₂[L, L, L],
    !₂[L + 1, L - 1, L],
    !₂[L + 1, L, L - 1],
    !₂[a + L - d, -a - b + L - d, b + L - d],
    !₂[-a - b + L - d + 2, b + L - d - 1, a + L - d - 1],
    !₂[b + L - d, a + L - d, -a - b + L - d],
    !₂[a + b + L + d, -a + L + d, -b + L + d],
    !₂[-L, -L, -L],
    !₂[-L + 1, -L - 1, -L],
    !₂[-L + 1, -L, -L - 1],
    !₂[a - L + d, -a - b - L + d, b - L + d],
    !₂[-a - b - L + d + 2, b - L + d - 1, a - L + d - 1],
    !₂[b - L + d, a - L + d, -a - b - L + d],
    !₂[a + b - L - d, -a - L - d, -b - L - d]}

/-- **the cell of Goldberg's 12-X** (`d = L`: 12-X-0) with inner point `P = a E₂ + b E₃` -/
def cellX : Set Space := convexHull ℝ (xPts a b L d)

/-- the copy `k`, moved by the lattice vector with coordinates `x0, x1, x2` -/
def xCopy (k : Fin 6) (x0 x1 x2 : ℝ) : Set Space := convexHull ℝ ((fun z => xT L x0 x1 x2 + xFam L k z) '' xPts a b L d)

variable {a b L d}

theorem xlayU_0 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) (x0 x1 x2 : ℝ) (h : 1 ≤ x2) :
    volume (cellX a b L d ∩ xCopy a b L d 0 x0 x1 x2) = 0 := by
  have hp : 0 ≤ L * (x2 - 1) := mul_nonneg hL.le (by linarith)
  unfold cellX xCopy
  refine sep_null !₂[1, 1, 1] (ne_zero_of_coord 0 (by simp)) (3 * L + 3 * d) ?_ ?_
  · intro v hv
    simp only [xPts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [x_inner] <;> linarith
  · rintro _ ⟨v, hv, rfl⟩
    simp only [xPts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> simp only [xT] <;> rw [xmv0, x_inner] <;> linarith

theorem xlayD_0 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) (x0 x1 x2 : ℝ) (h : x2 ≤ -1) :
    volume (cellX a b L d ∩ xCopy a b L d 0 x0 x1 x2) = 0 := by
  have hp : 0 ≤ L * (-1 - x2) := mul_nonneg hL.le (by linarith)
  unfold cellX xCopy
  refine sep_null !₂[-1, -1, -1] (ne_zero_of_coord 0 (by simp)) (3 * L + 3 * d) ?_ ?_
  · intro v hv
    simp only [xPts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [x_inner] <;> linarith
  · rintro _ ⟨v, hv, rfl⟩
    simp only [xPts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> simp only [xT] <;> rw [xmv0, x_inner] <;> linarith

theorem xfar0p_0 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) (x0 x1 x2 : ℝ) (h : 2 ≤ x0) :
    volume (cellX a b L d ∩ xCopy a b L d 0 x0 x1 x2) = 0 := by
  unfold cellX xCopy
  refine sep_null !₂[0, -1, 1] (ne_zero_of_coord 1 (by simp)) (2) ?_ ?_
  · intro v hv
    simp only [xPts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [x_inner] <;> linarith
  · rintro _ ⟨v, hv, rfl⟩
    simp only [xPts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> simp only [xT] <;> rw [xmv0, x_inner] <;> linarith

theorem xfar0m_0 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) (x0 x1 x2 : ℝ) (h : x0 ≤ -2) :
    volume (cellX a b L d ∩ xCopy a b L d 0 x0 x1 x2) = 0 := by
  unfold cellX xCopy
  refine sep_null !₂[0, 1, -1] (ne_zero_of_coord 1 (by simp)) (2) ?_ ?_
  · intro v hv
    simp only [xPts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [x_inner] <;> linarith
  · rintro _ ⟨v, hv, rfl⟩
    simp only [xPts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> simp only [xT] <;> rw [xmv0, x_inner] <;> linarith

theorem xfar1p_0 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) (x0 x1 x2 : ℝ) (h : 2 ≤ x1) :
    volume (cellX a b L d ∩ xCopy a b L d 0 x0 x1 x2) = 0 := by
  unfold cellX xCopy
  refine sep_null !₂[1, 0, -1] (ne_zero_of_coord 0 (by simp)) (3) ?_ ?_
  · intro v hv
    simp only [xPts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [x_inner] <;> linarith
  · rintro _ ⟨v, hv, rfl⟩
    simp only [xPts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> simp only [xT] <;> rw [xmv0, x_inner] <;> linarith

theorem xfar1m_0 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) (x0 x1 x2 : ℝ) (h : x1 ≤ -2) :
    volume (cellX a b L d ∩ xCopy a b L d 0 x0 x1 x2) = 0 := by
  unfold cellX xCopy
  refine sep_null !₂[-1, 0, 1] (ne_zero_of_coord 0 (by simp)) (1) ?_ ?_
  · intro v hv
    simp only [xPts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [x_inner] <;> linarith
  · rintro _ ⟨v, hv, rfl⟩
    simp only [xPts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> simp only [xT] <;> rw [xmv0, x_inner] <;> linarith

theorem xnear_0_445 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) (x0 x1 x2 : ℝ) (e0 : x0 = -1) (e1 : x1 = -1) (e2 : x2 = 0) :
    volume (cellX a b L d ∩ xCopy a b L d 0 x0 x1 x2) = 0 := by
  subst e0 e1 e2
  unfold cellX xCopy
  refine sep_null !₂[-2, 1, 1] (ne_zero_of_coord 0 (by simp <;> norm_num)) (0) ?_ ?_
  · intro v hv
    simp only [xPts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [x_inner]
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
  · rintro _ ⟨v, hv, rfl⟩
    simp only [xPts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> simp only [xT] <;> rw [xmv0, x_inner]
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith

theorem xnear_0_455 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) (x0 x1 x2 : ℝ) (e0 : x0 = -1) (e1 : x1 = 0) (e2 : x2 = 0) :
    volume (cellX a b L d ∩ xCopy a b L d 0 x0 x1 x2) = 0 := by
  subst e0 e1 e2
  unfold cellX xCopy
  refine sep_null !₂[-1, 2, -1] (ne_zero_of_coord 0 (by simp <;> norm_num)) (3) ?_ ?_
  · intro v hv
    simp only [xPts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [x_inner]
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
  · rintro _ ⟨v, hv, rfl⟩
    simp only [xPts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> simp only [xT] <;> rw [xmv0, x_inner]
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith

theorem xnear_0_465 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) (x0 x1 x2 : ℝ) (e0 : x0 = -1) (e1 : x1 = 1) (e2 : x2 = 0) :
    volume (cellX a b L d ∩ xCopy a b L d 0 x0 x1 x2) = 0 := by
  subst e0 e1 e2
  unfold cellX xCopy
  refine sep_null !₂[1, 1, -2] (ne_zero_of_coord 0 (by simp <;> norm_num)) (3) ?_ ?_
  · intro v hv
    simp only [xPts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [x_inner]
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
  · rintro _ ⟨v, hv, rfl⟩
    simp only [xPts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> simp only [xT] <;> rw [xmv0, x_inner]
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith

theorem xnear_0_545 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) (x0 x1 x2 : ℝ) (e0 : x0 = 0) (e1 : x1 = -1) (e2 : x2 = 0) :
    volume (cellX a b L d ∩ xCopy a b L d 0 x0 x1 x2) = 0 := by
  subst e0 e1 e2
  unfold cellX xCopy
  refine sep_null !₂[-2, 1, 1] (ne_zero_of_coord 0 (by simp <;> norm_num)) (0) ?_ ?_
  · intro v hv
    simp only [xPts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [x_inner]
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
  · rintro _ ⟨v, hv, rfl⟩
    simp only [xPts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> simp only [xT] <;> rw [xmv0, x_inner]
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith

theorem xnear_0_565 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) (x0 x1 x2 : ℝ) (e0 : x0 = 0) (e1 : x1 = 1) (e2 : x2 = 0) :
    volume (cellX a b L d ∩ xCopy a b L d 0 x0 x1 x2) = 0 := by
  subst e0 e1 e2
  unfold cellX xCopy
  refine sep_null !₂[2, -1, -1] (ne_zero_of_coord 0 (by simp <;> norm_num)) (6) ?_ ?_
  · intro v hv
    simp only [xPts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [x_inner]
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
  · rintro _ ⟨v, hv, rfl⟩
    simp only [xPts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> simp only [xT] <;> rw [xmv0, x_inner]
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith

theorem xnear_0_645 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) (x0 x1 x2 : ℝ) (e0 : x0 = 1) (e1 : x1 = -1) (e2 : x2 = 0) :
    volume (cellX a b L d ∩ xCopy a b L d 0 x0 x1 x2) = 0 := by
  subst e0 e1 e2
  unfold cellX xCopy
  refine sep_null !₂[-1, -1, 2] (ne_zero_of_coord 0 (by simp <;> norm_num)) (3) ?_ ?_
  · intro v hv
    simp only [xPts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [x_inner]
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
  · rintro _ ⟨v, hv, rfl⟩
    simp only [xPts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> simp only [xT] <;> rw [xmv0, x_inner]
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith

theorem xnear_0_655 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) (x0 x1 x2 : ℝ) (e0 : x0 = 1) (e1 : x1 = 0) (e2 : x2 = 0) :
    volume (cellX a b L d ∩ xCopy a b L d 0 x0 x1 x2) = 0 := by
  subst e0 e1 e2
  unfold cellX xCopy
  refine sep_null !₂[1, -2, 1] (ne_zero_of_coord 0 (by simp <;> norm_num)) (3) ?_ ?_
  · intro v hv
    simp only [xPts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [x_inner]
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
  · rintro _ ⟨v, hv, rfl⟩
    simp only [xPts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> simp only [xT] <;> rw [xmv0, x_inner]
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith

theorem xnear_0_665 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) (x0 x1 x2 : ℝ) (e0 : x0 = 1) (e1 : x1 = 1) (e2 : x2 = 0) :
    volume (cellX a b L d ∩ xCopy a b L d 0 x0 x1 x2) = 0 := by
  subst e0 e1 e2
  unfold cellX xCopy
  refine sep_null !₂[2, -1, -1] (ne_zero_of_coord 0 (by simp <;> norm_num)) (9) ?_ ?_
  · intro v hv
    simp only [xPts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [x_inner]
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
  · rintro _ ⟨v, hv, rfl⟩
    simp only [xPts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> simp only [xT] <;> rw [xmv0, x_inner]
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith

theorem xlayU_1 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) (x0 x1 x2 : ℝ) (h : 1 ≤ x2) :
    volume (cellX a b L d ∩ xCopy a b L d 1 x0 x1 x2) = 0 := by
  have hp : 0 ≤ L * (x2 - 1) := mul_nonneg hL.le (by linarith)
  unfold cellX xCopy
  refine sep_null !₂[1, 1, 1] (ne_zero_of_coord 0 (by simp)) (3 * L + 3 * d) ?_ ?_
  · intro v hv
    simp only [xPts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [x_inner] <;> linarith
  · rintro _ ⟨v, hv, rfl⟩
    simp only [xPts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> simp only [xT] <;> rw [xmv1, x_inner] <;> linarith

theorem xlayD_1 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) (x0 x1 x2 : ℝ) (h : x2 ≤ -1) :
    volume (cellX a b L d ∩ xCopy a b L d 1 x0 x1 x2) = 0 := by
  have hp : 0 ≤ L * (-1 - x2) := mul_nonneg hL.le (by linarith)
  unfold cellX xCopy
  refine sep_null !₂[-1, -1, -1] (ne_zero_of_coord 0 (by simp)) (3 * L + 3 * d) ?_ ?_
  · intro v hv
    simp only [xPts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [x_inner] <;> linarith
  · rintro _ ⟨v, hv, rfl⟩
    simp only [xPts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> simp only [xT] <;> rw [xmv1, x_inner] <;> linarith

theorem xfar0p_1 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) (x0 x1 x2 : ℝ) (h : 2 ≤ x0) :
    volume (cellX a b L d ∩ xCopy a b L d 1 x0 x1 x2) = 0 := by
  unfold cellX xCopy
  refine sep_null !₂[0, -1, 1] (ne_zero_of_coord 1 (by simp)) (2) ?_ ?_
  · intro v hv
    simp only [xPts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [x_inner] <;> linarith
  · rintro _ ⟨v, hv, rfl⟩
    simp only [xPts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> simp only [xT] <;> rw [xmv1, x_inner] <;> linarith

theorem xfar0m_1 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) (x0 x1 x2 : ℝ) (h : x0 ≤ -1) :
    volume (cellX a b L d ∩ xCopy a b L d 1 x0 x1 x2) = 0 := by
  unfold cellX xCopy
  refine sep_null !₂[0, 1, -1] (ne_zero_of_coord 1 (by simp)) (2) ?_ ?_
  · intro v hv
    simp only [xPts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [x_inner] <;> linarith
  · rintro _ ⟨v, hv, rfl⟩
    simp only [xPts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> simp only [xT] <;> rw [xmv1, x_inner] <;> linarith

theorem xfar1p_1 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) (x0 x1 x2 : ℝ) (h : 2 ≤ x1) :
    volume (cellX a b L d ∩ xCopy a b L d 1 x0 x1 x2) = 0 := by
  unfold cellX xCopy
  refine sep_null !₂[1, 0, -1] (ne_zero_of_coord 0 (by simp)) (3) ?_ ?_
  · intro v hv
    simp only [xPts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [x_inner] <;> linarith
  · rintro _ ⟨v, hv, rfl⟩
    simp only [xPts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> simp only [xT] <;> rw [xmv1, x_inner] <;> linarith

theorem xfar1m_1 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) (x0 x1 x2 : ℝ) (h : x1 ≤ -1) :
    volume (cellX a b L d ∩ xCopy a b L d 1 x0 x1 x2) = 0 := by
  unfold cellX xCopy
  refine sep_null !₂[-1, 0, 1] (ne_zero_of_coord 0 (by simp)) (1) ?_ ?_
  · intro v hv
    simp only [xPts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [x_inner] <;> linarith
  · rintro _ ⟨v, hv, rfl⟩
    simp only [xPts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> simp only [xT] <;> rw [xmv1, x_inner] <;> linarith

theorem xnear_1_555 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) (x0 x1 x2 : ℝ) (e0 : x0 = 0) (e1 : x1 = 0) (e2 : x2 = 0) :
    volume (cellX a b L d ∩ xCopy a b L d 1 x0 x1 x2) = 0 := by
  subst e0 e1 e2
  unfold cellX xCopy
  refine sep_null !₂[-4 * a * L - 2 * b * L, 2 * a * L + 4 * b * L, 2 * a * L - 2 * b * L] (ne_zero_of_coord 0 (ne_of_lt (by simp <;> linarith [mul_pos ha hL, mul_pos hb hL]))) (0) ?_ ?_
  · intro v hv
    simp only [xPts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [x_inner]
    · linarith
    · linarith [mul_pos ha hL, mul_pos hb hL]
    · linarith [mul_pos ha hL]
    · linarith [mul_pos (mul_pos ha ha) hL, mul_pos (mul_pos ha hb) hL, mul_pos (mul_pos hb hb) hL]
    · linarith [mul_pos ha hL, mul_pos (mul_pos ha hb) hL, mul_pos (mul_pos ha hc) hL, mul_pos (mul_pos hb hc) hL]
    · linarith
    · linarith [mul_pos (mul_pos ha ha) hL, mul_pos (mul_pos ha hb) hL]
    · linarith
    · linarith [mul_pos ha hL, mul_pos hb hL]
    · linarith [mul_pos ha hL]
    · linarith [mul_pos (mul_pos ha ha) hL, mul_pos (mul_pos ha hb) hL, mul_pos (mul_pos hb hb) hL]
    · linarith [mul_pos ha hL, mul_pos (mul_pos ha hb) hL, mul_pos (mul_pos ha hc) hL, mul_pos (mul_pos hb hc) hL]
    · linarith
    · linarith [mul_pos (mul_pos ha ha) hL, mul_pos (mul_pos ha hb) hL]
  · rintro _ ⟨v, hv, rfl⟩
    simp only [xPts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> simp only [xT] <;> rw [xmv1, x_inner]
    · linarith
    · linarith [mul_pos hb hL]
    · linarith [mul_pos ha hL, mul_pos hb hL]
    · linarith
    · linarith [mul_pos hb hL, mul_pos (mul_pos ha hb) hL, mul_pos (mul_pos ha hc) hL, mul_pos (mul_pos hb hc) hL]
    · linarith [mul_pos (mul_pos ha ha) hL, mul_pos (mul_pos ha hb) hL, mul_pos (mul_pos hb hb) hL]
    · linarith [mul_pos (mul_pos ha hb) hL, mul_pos (mul_pos hb hb) hL]
    · linarith
    · linarith [mul_pos hb hL]
    · linarith [mul_pos ha hL, mul_pos hb hL]
    · linarith
    · linarith [mul_pos hb hL, mul_pos (mul_pos ha hb) hL, mul_pos (mul_pos ha hc) hL, mul_pos (mul_pos hb hc) hL]
    · linarith [mul_pos (mul_pos ha ha) hL, mul_pos (mul_pos ha hb) hL, mul_pos (mul_pos hb hb) hL]
    · linarith [mul_pos (mul_pos ha hb) hL, mul_pos (mul_pos hb hb) hL]

theorem xnear_1_565 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) (x0 x1 x2 : ℝ) (e0 : x0 = 0) (e1 : x1 = 1) (e2 : x2 = 0) :
    volume (cellX a b L d ∩ xCopy a b L d 1 x0 x1 x2) = 0 := by
  subst e0 e1 e2
  unfold cellX xCopy
  refine sep_null !₂[2 * a * L - 2 * b * L + 2 * L, -4 * a * L - 2 * b * L + 2 * L, 2 * a * L + 4 * b * L - 4 * L] (ne_zero_of_coord 0 (ne_of_gt (by simp <;> linarith [mul_pos ha hL, mul_pos hc hL]))) (-6 * b * L + 6 * L) ?_ ?_
  · intro v hv
    simp only [xPts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [x_inner]
    · linarith [mul_pos ha hL, mul_pos hc hL]
    · linarith [mul_pos hc hL]
    · linarith
    · linarith [mul_pos hc hL, mul_pos (mul_pos ha hb) hL, mul_pos (mul_pos ha hc) hL, mul_pos (mul_pos hb hc) hL]
    · linarith
    · linarith [mul_pos (mul_pos ha ha) hL, mul_pos (mul_pos ha hc) hL, mul_pos (mul_pos hc hc) hL]
    · linarith [mul_pos (mul_pos ha hc) hL, mul_pos (mul_pos hc hc) hL]
    · linarith [mul_pos ha hL, mul_pos hc hL]
    · linarith [mul_pos hc hL]
    · linarith
    · linarith [mul_pos hc hL, mul_pos (mul_pos ha hb) hL, mul_pos (mul_pos ha hc) hL, mul_pos (mul_pos hb hc) hL]
    · linarith
    · linarith [mul_pos (mul_pos ha ha) hL, mul_pos (mul_pos ha hc) hL, mul_pos (mul_pos hc hc) hL]
    · linarith [mul_pos (mul_pos ha hc) hL, mul_pos (mul_pos hc hc) hL]
  · rintro _ ⟨v, hv, rfl⟩
    simp only [xPts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> simp only [xT] <;> rw [xmv1, x_inner]
    · linarith [mul_pos ha hL]
    · linarith [mul_pos ha hL, mul_pos hc hL]
    · linarith
    · linarith [mul_pos ha hL, mul_pos (mul_pos ha hb) hL, mul_pos (mul_pos ha hc) hL, mul_pos (mul_pos hb hc) hL]
    · linarith [mul_pos (mul_pos ha ha) hL, mul_pos (mul_pos ha hc) hL, mul_pos (mul_pos hc hc) hL]
    · linarith
    · linarith [mul_pos (mul_pos ha ha) hL, mul_pos (mul_pos ha hc) hL]
    · linarith [mul_pos ha hL]
    · linarith [mul_pos ha hL, mul_pos hc hL]
    · linarith
    · linarith [mul_pos ha hL, mul_pos (mul_pos ha hb) hL, mul_pos (mul_pos ha hc) hL, mul_pos (mul_pos hb hc) hL]
    · linarith [mul_pos (mul_pos ha ha) hL, mul_pos (mul_pos ha hc) hL, mul_pos (mul_pos hc hc) hL]
    · linarith
    · linarith [mul_pos (mul_pos ha ha) hL, mul_pos (mul_pos ha hc) hL]

theorem xnear_1_655 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) (x0 x1 x2 : ℝ) (e0 : x0 = 1) (e1 : x1 = 0) (e2 : x2 = 0) :
    volume (cellX a b L d ∩ xCopy a b L d 1 x0 x1 x2) = 0 := by
  subst e0 e1 e2
  unfold cellX xCopy
  refine sep_null !₂[2 * a * L + 4 * b * L - 2 * L, 2 * a * L - 2 * b * L - 2 * L, -4 * a * L - 2 * b * L + 4 * L] (ne_zero_of_coord 1 (ne_of_lt (by simp <;> linarith [mul_pos hb hL, mul_pos hc hL]))) (6 * b * L) ?_ ?_
  · intro v hv
    simp only [xPts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [x_inner]
    · linarith [mul_pos hb hL]
    · linarith
    · linarith [mul_pos hb hL, mul_pos hc hL]
    · linarith
    · linarith [mul_pos (mul_pos hb hb) hL, mul_pos (mul_pos hb hc) hL, mul_pos (mul_pos hc hc) hL]
    · linarith [mul_pos hb hL, mul_pos (mul_pos ha hb) hL, mul_pos (mul_pos ha hc) hL, mul_pos (mul_pos hb hc) hL]
    · linarith [mul_pos (mul_pos hb hb) hL, mul_pos (mul_pos hb hc) hL]
    · linarith [mul_pos hb hL]
    · linarith
    · linarith [mul_pos hb hL, mul_pos hc hL]
    · linarith
    · linarith [mul_pos (mul_pos hb hb) hL, mul_pos (mul_pos hb hc) hL, mul_pos (mul_pos hc hc) hL]
    · linarith [mul_pos hb hL, mul_pos (mul_pos ha hb) hL, mul_pos (mul_pos ha hc) hL, mul_pos (mul_pos hb hc) hL]
    · linarith [mul_pos (mul_pos hb hb) hL, mul_pos (mul_pos hb hc) hL]
  · rintro _ ⟨v, hv, rfl⟩
    simp only [xPts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> simp only [xT] <;> rw [xmv1, x_inner]
    · linarith [mul_pos hb hL, mul_pos hc hL]
    · linarith
    · linarith [mul_pos hc hL]
    · linarith [mul_pos (mul_pos hb hb) hL, mul_pos (mul_pos hb hc) hL, mul_pos (mul_pos hc hc) hL]
    · linarith
    · linarith [mul_pos hc hL, mul_pos (mul_pos ha hb) hL, mul_pos (mul_pos ha hc) hL, mul_pos (mul_pos hb hc) hL]
    · linarith [mul_pos (mul_pos hb hc) hL, mul_pos (mul_pos hc hc) hL]
    · linarith [mul_pos hb hL, mul_pos hc hL]
    · linarith
    · linarith [mul_pos hc hL]
    · linarith [mul_pos (mul_pos hb hb) hL, mul_pos (mul_pos hb hc) hL, mul_pos (mul_pos hc hc) hL]
    · linarith
    · linarith [mul_pos hc hL, mul_pos (mul_pos ha hb) hL, mul_pos (mul_pos ha hc) hL, mul_pos (mul_pos hb hc) hL]
    · linarith [mul_pos (mul_pos hb hc) hL, mul_pos (mul_pos hc hc) hL]

theorem xnear_1_665 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) (x0 x1 x2 : ℝ) (e0 : x0 = 1) (e1 : x1 = 1) (e2 : x2 = 0) :
    volume (cellX a b L d ∩ xCopy a b L d 1 x0 x1 x2) = 0 := by
  subst e0 e1 e2
  unfold cellX xCopy
  refine sep_null !₂[2, -1, -1] (ne_zero_of_coord 0 (by simp <;> norm_num)) (6) ?_ ?_
  · intro v hv
    simp only [xPts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [x_inner]
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
  · rintro _ ⟨v, hv, rfl⟩
    simp only [xPts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> simp only [xT] <;> rw [xmv1, x_inner]
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith

theorem xlayU_2 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) (x0 x1 x2 : ℝ) (h : 1 ≤ x2) :
    volume (cellX a b L d ∩ xCopy a b L d 2 x0 x1 x2) = 0 := by
  have hp : 0 ≤ L * (x2 - 1) := mul_nonneg hL.le (by linarith)
  unfold cellX xCopy
  refine sep_null !₂[1, 1, 1] (ne_zero_of_coord 0 (by simp)) (3 * L + 3 * d) ?_ ?_
  · intro v hv
    simp only [xPts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [x_inner] <;> linarith
  · rintro _ ⟨v, hv, rfl⟩
    simp only [xPts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> simp only [xT] <;> rw [xmv2, x_inner] <;> linarith

theorem xlayD_2 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) (x0 x1 x2 : ℝ) (h : x2 ≤ -1) :
    volume (cellX a b L d ∩ xCopy a b L d 2 x0 x1 x2) = 0 := by
  have hp : 0 ≤ L * (-1 - x2) := mul_nonneg hL.le (by linarith)
  unfold cellX xCopy
  refine sep_null !₂[-1, -1, -1] (ne_zero_of_coord 0 (by simp)) (3 * L + 3 * d) ?_ ?_
  · intro v hv
    simp only [xPts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [x_inner] <;> linarith
  · rintro _ ⟨v, hv, rfl⟩
    simp only [xPts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> simp only [xT] <;> rw [xmv2, x_inner] <;> linarith

theorem xfar0p_2 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) (x0 x1 x2 : ℝ) (h : 1 ≤ x0) :
    volume (cellX a b L d ∩ xCopy a b L d 2 x0 x1 x2) = 0 := by
  unfold cellX xCopy
  refine sep_null !₂[0, -1, 1] (ne_zero_of_coord 1 (by simp)) (2) ?_ ?_
  · intro v hv
    simp only [xPts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [x_inner] <;> linarith
  · rintro _ ⟨v, hv, rfl⟩
    simp only [xPts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> simp only [xT] <;> rw [xmv2, x_inner] <;> linarith

theorem xfar0m_2 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) (x0 x1 x2 : ℝ) (h : x0 ≤ -2) :
    volume (cellX a b L d ∩ xCopy a b L d 2 x0 x1 x2) = 0 := by
  unfold cellX xCopy
  refine sep_null !₂[0, 1, -1] (ne_zero_of_coord 1 (by simp)) (2) ?_ ?_
  · intro v hv
    simp only [xPts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [x_inner] <;> linarith
  · rintro _ ⟨v, hv, rfl⟩
    simp only [xPts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> simp only [xT] <;> rw [xmv2, x_inner] <;> linarith

theorem xfar1p_2 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) (x0 x1 x2 : ℝ) (h : 2 ≤ x1) :
    volume (cellX a b L d ∩ xCopy a b L d 2 x0 x1 x2) = 0 := by
  unfold cellX xCopy
  refine sep_null !₂[1, 0, -1] (ne_zero_of_coord 0 (by simp)) (3) ?_ ?_
  · intro v hv
    simp only [xPts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [x_inner] <;> linarith
  · rintro _ ⟨v, hv, rfl⟩
    simp only [xPts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> simp only [xT] <;> rw [xmv2, x_inner] <;> linarith

theorem xfar1m_2 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) (x0 x1 x2 : ℝ) (h : x1 ≤ -1) :
    volume (cellX a b L d ∩ xCopy a b L d 2 x0 x1 x2) = 0 := by
  unfold cellX xCopy
  refine sep_null !₂[-1, 0, 1] (ne_zero_of_coord 0 (by simp)) (1) ?_ ?_
  · intro v hv
    simp only [xPts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [x_inner] <;> linarith
  · rintro _ ⟨v, hv, rfl⟩
    simp only [xPts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> simp only [xT] <;> rw [xmv2, x_inner] <;> linarith

theorem xnear_2_455 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) (x0 x1 x2 : ℝ) (e0 : x0 = -1) (e1 : x1 = 0) (e2 : x2 = 0) :
    volume (cellX a b L d ∩ xCopy a b L d 2 x0 x1 x2) = 0 := by
  subst e0 e1 e2
  unfold cellX xCopy
  refine sep_null !₂[-2, 1, 1] (ne_zero_of_coord 0 (by simp <;> norm_num)) (0) ?_ ?_
  · intro v hv
    simp only [xPts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [x_inner]
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
  · rintro _ ⟨v, hv, rfl⟩
    simp only [xPts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> simp only [xT] <;> rw [xmv2, x_inner]
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith

theorem xnear_2_465 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) (x0 x1 x2 : ℝ) (e0 : x0 = -1) (e1 : x1 = 1) (e2 : x2 = 0) :
    volume (cellX a b L d ∩ xCopy a b L d 2 x0 x1 x2) = 0 := by
  subst e0 e1 e2
  unfold cellX xCopy
  refine sep_null !₂[4 * a * L + 2 * b * L - 2 * L, -2 * a * L - 4 * b * L + 4 * L, -2 * a * L + 2 * b * L - 2 * L] (ne_zero_of_coord 1 (ne_of_gt (by simp <;> linarith [mul_pos ha hL, mul_pos hc hL]))) (6 * a * L) ?_ ?_
  · intro v hv
    simp only [xPts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [x_inner]
    · linarith [mul_pos ha hL]
    · linarith [mul_pos ha hL, mul_pos hc hL]
    · linarith
    · linarith [mul_pos ha hL, mul_pos (mul_pos ha hb) hL, mul_pos (mul_pos ha hc) hL, mul_pos (mul_pos hb hc) hL]
    · linarith [mul_pos (mul_pos ha ha) hL, mul_pos (mul_pos ha hc) hL, mul_pos (mul_pos hc hc) hL]
    · linarith
    · linarith [mul_pos (mul_pos ha ha) hL, mul_pos (mul_pos ha hc) hL]
    · linarith [mul_pos ha hL]
    · linarith [mul_pos ha hL, mul_pos hc hL]
    · linarith
    · linarith [mul_pos ha hL, mul_pos (mul_pos ha hb) hL, mul_pos (mul_pos ha hc) hL, mul_pos (mul_pos hb hc) hL]
    · linarith [mul_pos (mul_pos ha ha) hL, mul_pos (mul_pos ha hc) hL, mul_pos (mul_pos hc hc) hL]
    · linarith
    · linarith [mul_pos (mul_pos ha ha) hL, mul_pos (mul_pos ha hc) hL]
  · rintro _ ⟨v, hv, rfl⟩
    simp only [xPts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> simp only [xT] <;> rw [xmv2, x_inner]
    · linarith [mul_pos ha hL, mul_pos hc hL]
    · linarith [mul_pos hc hL]
    · linarith
    · linarith [mul_pos hc hL, mul_pos (mul_pos ha hb) hL, mul_pos (mul_pos ha hc) hL, mul_pos (mul_pos hb hc) hL]
    · linarith
    · linarith [mul_pos (mul_pos ha ha) hL, mul_pos (mul_pos ha hc) hL, mul_pos (mul_pos hc hc) hL]
    · linarith [mul_pos (mul_pos ha hc) hL, mul_pos (mul_pos hc hc) hL]
    · linarith [mul_pos ha hL, mul_pos hc hL]
    · linarith [mul_pos hc hL]
    · linarith
    · linarith [mul_pos hc hL, mul_pos (mul_pos ha hb) hL, mul_pos (mul_pos ha hc) hL, mul_pos (mul_pos hb hc) hL]
    · linarith
    · linarith [mul_pos (mul_pos ha ha) hL, mul_pos (mul_pos ha hc) hL, mul_pos (mul_pos hc hc) hL]
    · linarith [mul_pos (mul_pos ha hc) hL, mul_pos (mul_pos hc hc) hL]

theorem xnear_2_555 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) (x0 x1 x2 : ℝ) (e0 : x0 = 0) (e1 : x1 = 0) (e2 : x2 = 0) :
    volume (cellX a b L d ∩ xCopy a b L d 2 x0 x1 x2) = 0 := by
  subst e0 e1 e2
  unfold cellX xCopy
  refine sep_null !₂[-2 * a * L - 4 * b * L, -2 * a * L + 2 * b * L, 4 * a * L + 2 * b * L] (ne_zero_of_coord 0 (ne_of_lt (by simp <;> linarith [mul_pos ha hL, mul_pos hb hL]))) (0) ?_ ?_
  · intro v hv
    simp only [xPts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [x_inner]
    · linarith
    · linarith [mul_pos hb hL]
    · linarith [mul_pos ha hL, mul_pos hb hL]
    · linarith
    · linarith [mul_pos hb hL, mul_pos (mul_pos ha hb) hL, mul_pos (mul_pos ha hc) hL, mul_pos (mul_pos hb hc) hL]
    · linarith [mul_pos (mul_pos ha ha) hL, mul_pos (mul_pos ha hb) hL, mul_pos (mul_pos hb hb) hL]
    · linarith [mul_pos (mul_pos ha hb) hL, mul_pos (mul_pos hb hb) hL]
    · linarith
    · linarith [mul_pos hb hL]
    · linarith [mul_pos ha hL, mul_pos hb hL]
    · linarith
    · linarith [mul_pos hb hL, mul_pos (mul_pos ha hb) hL, mul_pos (mul_pos ha hc) hL, mul_pos (mul_pos hb hc) hL]
    · linarith [mul_pos (mul_pos ha ha) hL, mul_pos (mul_pos ha hb) hL, mul_pos (mul_pos hb hb) hL]
    · linarith [mul_pos (mul_pos ha hb) hL, mul_pos (mul_pos hb hb) hL]
  · rintro _ ⟨v, hv, rfl⟩
    simp only [xPts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> simp only [xT] <;> rw [xmv2, x_inner]
    · linarith
    · linarith [mul_pos ha hL, mul_pos hb hL]
    · linarith [mul_pos ha hL]
    · linarith [mul_pos (mul_pos ha ha) hL, mul_pos (mul_pos ha hb) hL, mul_pos (mul_pos hb hb) hL]
    · linarith [mul_pos ha hL, mul_pos (mul_pos ha hb) hL, mul_pos (mul_pos ha hc) hL, mul_pos (mul_pos hb hc) hL]
    · linarith
    · linarith [mul_pos (mul_pos ha ha) hL, mul_pos (mul_pos ha hb) hL]
    · linarith
    · linarith [mul_pos ha hL, mul_pos hb hL]
    · linarith [mul_pos ha hL]
    · linarith [mul_pos (mul_pos ha ha) hL, mul_pos (mul_pos ha hb) hL, mul_pos (mul_pos hb hb) hL]
    · linarith [mul_pos ha hL, mul_pos (mul_pos ha hb) hL, mul_pos (mul_pos ha hc) hL, mul_pos (mul_pos hb hc) hL]
    · linarith
    · linarith [mul_pos (mul_pos ha ha) hL, mul_pos (mul_pos ha hb) hL]

theorem xnear_2_565 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) (x0 x1 x2 : ℝ) (e0 : x0 = 0) (e1 : x1 = 1) (e2 : x2 = 0) :
    volume (cellX a b L d ∩ xCopy a b L d 2 x0 x1 x2) = 0 := by
  subst e0 e1 e2
  unfold cellX xCopy
  refine sep_null !₂[-2 * a * L + 2 * b * L + 2 * L, 4 * a * L + 2 * b * L - 4 * L, -2 * a * L - 4 * b * L + 2 * L] (ne_zero_of_coord 0 (ne_of_gt (by simp <;> linarith [mul_pos hb hL, mul_pos hc hL]))) (-6 * a * L + 6 * L) ?_ ?_
  · intro v hv
    simp only [xPts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [x_inner]
    · linarith [mul_pos hb hL, mul_pos hc hL]
    · linarith
    · linarith [mul_pos hc hL]
    · linarith [mul_pos (mul_pos hb hb) hL, mul_pos (mul_pos hb hc) hL, mul_pos (mul_pos hc hc) hL]
    · linarith
    · linarith [mul_pos hc hL, mul_pos (mul_pos ha hb) hL, mul_pos (mul_pos ha hc) hL, mul_pos (mul_pos hb hc) hL]
    · linarith [mul_pos (mul_pos hb hc) hL, mul_pos (mul_pos hc hc) hL]
    · linarith [mul_pos hb hL, mul_pos hc hL]
    · linarith
    · linarith [mul_pos hc hL]
    · linarith [mul_pos (mul_pos hb hb) hL, mul_pos (mul_pos hb hc) hL, mul_pos (mul_pos hc hc) hL]
    · linarith
    · linarith [mul_pos hc hL, mul_pos (mul_pos ha hb) hL, mul_pos (mul_pos ha hc) hL, mul_pos (mul_pos hb hc) hL]
    · linarith [mul_pos (mul_pos hb hc) hL, mul_pos (mul_pos hc hc) hL]
  · rintro _ ⟨v, hv, rfl⟩
    simp only [xPts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> simp only [xT] <;> rw [xmv2, x_inner]
    · linarith [mul_pos hb hL]
    · linarith
    · linarith [mul_pos hb hL, mul_pos hc hL]
    · linarith
    · linarith [mul_pos (mul_pos hb hb) hL, mul_pos (mul_pos hb hc) hL, mul_pos (mul_pos hc hc) hL]
    · linarith [mul_pos hb hL, mul_pos (mul_pos ha hb) hL, mul_pos (mul_pos ha hc) hL, mul_pos (mul_pos hb hc) hL]
    · linarith [mul_pos (mul_pos hb hb) hL, mul_pos (mul_pos hb hc) hL]
    · linarith [mul_pos hb hL]
    · linarith
    · linarith [mul_pos hb hL, mul_pos hc hL]
    · linarith
    · linarith [mul_pos (mul_pos hb hb) hL, mul_pos (mul_pos hb hc) hL, mul_pos (mul_pos hc hc) hL]
    · linarith [mul_pos hb hL, mul_pos (mul_pos ha hb) hL, mul_pos (mul_pos ha hc) hL, mul_pos (mul_pos hb hc) hL]
    · linarith [mul_pos (mul_pos hb hb) hL, mul_pos (mul_pos hb hc) hL]

theorem xlayU_3 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) (x0 x1 x2 : ℝ) (h : 1 ≤ x2) :
    volume (cellX a b L d ∩ xCopy a b L d 3 x0 x1 x2) = 0 := by
  have hp : 0 ≤ L * (x2 - 1) := mul_nonneg hL.le (by linarith)
  unfold cellX xCopy
  refine sep_null !₂[1, 1, 1] (ne_zero_of_coord 0 (by simp)) (3 * L + 3 * d) ?_ ?_
  · intro v hv
    simp only [xPts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [x_inner] <;> linarith
  · rintro _ ⟨v, hv, rfl⟩
    simp only [xPts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> simp only [xT] <;> rw [xmv3, x_inner] <;> linarith

theorem xlayD_3 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) (x0 x1 x2 : ℝ) (h : x2 ≤ -2) :
    volume (cellX a b L d ∩ xCopy a b L d 3 x0 x1 x2) = 0 := by
  have hp : 0 ≤ L * (-2 - x2) := mul_nonneg hL.le (by linarith)
  unfold cellX xCopy
  refine sep_null !₂[-1, -1, -1] (ne_zero_of_coord 0 (by simp)) (3 * L + 3 * d) ?_ ?_
  · intro v hv
    simp only [xPts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [x_inner] <;> linarith
  · rintro _ ⟨v, hv, rfl⟩
    simp only [xPts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> simp only [xT] <;> rw [xmv3, x_inner] <;> linarith

theorem xfar0p_3 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) (x0 x1 x2 : ℝ) (h : 1 ≤ x0) :
    volume (cellX a b L d ∩ xCopy a b L d 3 x0 x1 x2) = 0 := by
  unfold cellX xCopy
  refine sep_null !₂[0, -1, 1] (ne_zero_of_coord 1 (by simp)) (2) ?_ ?_
  · intro v hv
    simp only [xPts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [x_inner] <;> linarith
  · rintro _ ⟨v, hv, rfl⟩
    simp only [xPts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> simp only [xT] <;> rw [xmv3, x_inner] <;> linarith

theorem xfar0m_3 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) (x0 x1 x2 : ℝ) (h : x0 ≤ -2) :
    volume (cellX a b L d ∩ xCopy a b L d 3 x0 x1 x2) = 0 := by
  unfold cellX xCopy
  refine sep_null !₂[0, 1, -1] (ne_zero_of_coord 1 (by simp)) (2) ?_ ?_
  · intro v hv
    simp only [xPts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [x_inner] <;> linarith
  · rintro _ ⟨v, hv, rfl⟩
    simp only [xPts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> simp only [xT] <;> rw [xmv3, x_inner] <;> linarith

theorem xfar1p_3 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) (x0 x1 x2 : ℝ) (h : 2 ≤ x1) :
    volume (cellX a b L d ∩ xCopy a b L d 3 x0 x1 x2) = 0 := by
  unfold cellX xCopy
  refine sep_null !₂[1, 0, -1] (ne_zero_of_coord 0 (by simp)) (3) ?_ ?_
  · intro v hv
    simp only [xPts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [x_inner] <;> linarith
  · rintro _ ⟨v, hv, rfl⟩
    simp only [xPts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> simp only [xT] <;> rw [xmv3, x_inner] <;> linarith

theorem xfar1m_3 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) (x0 x1 x2 : ℝ) (h : x1 ≤ -1) :
    volume (cellX a b L d ∩ xCopy a b L d 3 x0 x1 x2) = 0 := by
  unfold cellX xCopy
  refine sep_null !₂[-1, 0, 1] (ne_zero_of_coord 0 (by simp)) (1) ?_ ?_
  · intro v hv
    simp only [xPts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [x_inner] <;> linarith
  · rintro _ ⟨v, hv, rfl⟩
    simp only [xPts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> simp only [xT] <;> rw [xmv3, x_inner] <;> linarith

theorem xnear_3_455 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) (x0 x1 x2 : ℝ) (e0 : x0 = -1) (e1 : x1 = 0) (e2 : x2 = 0) :
    volume (cellX a b L d ∩ xCopy a b L d 3 x0 x1 x2) = 0 := by
  subst e0 e1 e2
  unfold cellX xCopy
  refine sep_null !₂[-2, 1, 1] (ne_zero_of_coord 0 (by simp <;> norm_num)) (0) ?_ ?_
  · intro v hv
    simp only [xPts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [x_inner]
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
  · rintro _ ⟨v, hv, rfl⟩
    simp only [xPts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> simp only [xT] <;> rw [xmv3, x_inner]
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith

theorem xnear_3_465 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) (x0 x1 x2 : ℝ) (e0 : x0 = -1) (e1 : x1 = 1) (e2 : x2 = 0) :
    volume (cellX a b L d ∩ xCopy a b L d 3 x0 x1 x2) = 0 := by
  subst e0 e1 e2
  unfold cellX xCopy
  refine sep_null !₂[1, 1, -2] (ne_zero_of_coord 0 (by simp <;> norm_num)) (3) ?_ ?_
  · intro v hv
    simp only [xPts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [x_inner]
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
  · rintro _ ⟨v, hv, rfl⟩
    simp only [xPts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> simp only [xT] <;> rw [xmv3, x_inner]
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith

theorem xnear_3_555 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) (x0 x1 x2 : ℝ) (e0 : x0 = 0) (e1 : x1 = 0) (e2 : x2 = 0) :
    volume (cellX a b L d ∩ xCopy a b L d 3 x0 x1 x2) = 0 := by
  subst e0 e1 e2
  unfold cellX xCopy
  refine sep_null !₂[b - d, b - d, b + 2 * d] (ne_zero_of_coord 2 (ne_of_gt (by simp <;> linarith))) (3 * b * L) ?_ ?_
  · intro v hv
    simp only [xPts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [x_inner]
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith [mul_nonneg hb.le hd, mul_nonneg hc.le hd]
    · linarith [mul_nonneg ha.le hd, mul_nonneg hb.le hd]
    · linarith
    · linarith [mul_pos hb hL]
    · linarith [mul_pos hb hL]
    · linarith [mul_pos hb hL]
    · linarith [mul_nonneg hb.le he]
    · linarith [mul_pos hb hL, mul_nonneg hc.le hd]
    · linarith [mul_nonneg ha.le hd, mul_pos hb hL]
    · linarith [mul_nonneg hb.le hd, mul_pos hb hL]
  · rintro _ ⟨v, hv, rfl⟩
    simp only [xPts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> simp only [xT] <;> rw [xmv3, x_inner]
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith [mul_nonneg hb.le hd, mul_nonneg hc.le hd]
    · linarith [mul_nonneg ha.le hd, mul_nonneg hb.le hd]
    · linarith
    · linarith [mul_pos hb hL]
    · linarith [mul_pos hb hL]
    · linarith [mul_pos hb hL]
    · linarith [mul_nonneg hb.le he]
    · linarith [mul_pos hb hL, mul_nonneg hc.le hd]
    · linarith [mul_nonneg ha.le hd, mul_pos hb hL]
    · linarith [mul_nonneg hb.le hd, mul_pos hb hL]

theorem xnear_3_565 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) (x0 x1 x2 : ℝ) (e0 : x0 = 0) (e1 : x1 = 1) (e2 : x2 = 0) :
    volume (cellX a b L d ∩ xCopy a b L d 3 x0 x1 x2) = 0 := by
  subst e0 e1 e2
  unfold cellX xCopy
  refine sep_null !₂[1, -2, 1] (ne_zero_of_coord 0 (by simp <;> norm_num)) (3) ?_ ?_
  · intro v hv
    simp only [xPts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [x_inner]
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
  · rintro _ ⟨v, hv, rfl⟩
    simp only [xPts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> simp only [xT] <;> rw [xmv3, x_inner]
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith

theorem xnear_3_454 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) (x0 x1 x2 : ℝ) (e0 : x0 = -1) (e1 : x1 = 0) (e2 : x2 = -1) :
    volume (cellX a b L d ∩ xCopy a b L d 3 x0 x1 x2) = 0 := by
  subst e0 e1 e2
  unfold cellX xCopy
  refine sep_null !₂[-2, 1, 1] (ne_zero_of_coord 0 (by simp <;> norm_num)) (0) ?_ ?_
  · intro v hv
    simp only [xPts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [x_inner]
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
  · rintro _ ⟨v, hv, rfl⟩
    simp only [xPts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> simp only [xT] <;> rw [xmv3, x_inner]
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith

theorem xnear_3_464 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) (x0 x1 x2 : ℝ) (e0 : x0 = -1) (e1 : x1 = 1) (e2 : x2 = -1) :
    volume (cellX a b L d ∩ xCopy a b L d 3 x0 x1 x2) = 0 := by
  subst e0 e1 e2
  unfold cellX xCopy
  refine sep_null !₂[1, 1, -2] (ne_zero_of_coord 0 (by simp <;> norm_num)) (3) ?_ ?_
  · intro v hv
    simp only [xPts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [x_inner]
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
  · rintro _ ⟨v, hv, rfl⟩
    simp only [xPts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> simp only [xT] <;> rw [xmv3, x_inner]
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith

theorem xnear_3_554 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) (x0 x1 x2 : ℝ) (e0 : x0 = 0) (e1 : x1 = 0) (e2 : x2 = -1) :
    volume (cellX a b L d ∩ xCopy a b L d 3 x0 x1 x2) = 0 := by
  subst e0 e1 e2
  unfold cellX xCopy
  refine sep_null !₂[-b - d, -b - d, -b + 2 * d] (ne_zero_of_coord 0 (ne_of_lt (by simp <;> linarith))) (3 * b * L) ?_ ?_
  · intro v hv
    simp only [xPts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [x_inner]
    · linarith [mul_pos hb hL]
    · linarith [mul_pos hb hL]
    · linarith [mul_pos hb hL]
    · linarith [mul_nonneg hb.le he]
    · linarith [mul_pos hb hL, mul_nonneg hc.le hd]
    · linarith [mul_nonneg ha.le hd, mul_pos hb hL]
    · linarith [mul_nonneg hb.le hd, mul_pos hb hL]
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith [mul_nonneg hb.le hd, mul_nonneg hc.le hd]
    · linarith [mul_nonneg ha.le hd, mul_nonneg hb.le hd]
    · linarith
  · rintro _ ⟨v, hv, rfl⟩
    simp only [xPts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> simp only [xT] <;> rw [xmv3, x_inner]
    · linarith [mul_pos hb hL]
    · linarith [mul_pos hb hL]
    · linarith [mul_pos hb hL]
    · linarith [mul_nonneg hb.le he]
    · linarith [mul_pos hb hL, mul_nonneg hc.le hd]
    · linarith [mul_nonneg ha.le hd, mul_pos hb hL]
    · linarith [mul_nonneg hb.le hd, mul_pos hb hL]
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith [mul_nonneg hb.le hd, mul_nonneg hc.le hd]
    · linarith [mul_nonneg ha.le hd, mul_nonneg hb.le hd]
    · linarith

theorem xnear_3_564 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) (x0 x1 x2 : ℝ) (e0 : x0 = 0) (e1 : x1 = 1) (e2 : x2 = -1) :
    volume (cellX a b L d ∩ xCopy a b L d 3 x0 x1 x2) = 0 := by
  subst e0 e1 e2
  unfold cellX xCopy
  refine sep_null !₂[1, -2, 1] (ne_zero_of_coord 0 (by simp <;> norm_num)) (3) ?_ ?_
  · intro v hv
    simp only [xPts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [x_inner]
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
  · rintro _ ⟨v, hv, rfl⟩
    simp only [xPts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> simp only [xT] <;> rw [xmv3, x_inner]
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith

theorem xlayU_4 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) (x0 x1 x2 : ℝ) (h : 1 ≤ x2) :
    volume (cellX a b L d ∩ xCopy a b L d 4 x0 x1 x2) = 0 := by
  have hp : 0 ≤ L * (x2 - 1) := mul_nonneg hL.le (by linarith)
  unfold cellX xCopy
  refine sep_null !₂[1, 1, 1] (ne_zero_of_coord 0 (by simp)) (3 * L + 3 * d) ?_ ?_
  · intro v hv
    simp only [xPts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [x_inner] <;> linarith
  · rintro _ ⟨v, hv, rfl⟩
    simp only [xPts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> simp only [xT] <;> rw [xmv4, x_inner] <;> linarith

theorem xlayD_4 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) (x0 x1 x2 : ℝ) (h : x2 ≤ -2) :
    volume (cellX a b L d ∩ xCopy a b L d 4 x0 x1 x2) = 0 := by
  have hp : 0 ≤ L * (-2 - x2) := mul_nonneg hL.le (by linarith)
  unfold cellX xCopy
  refine sep_null !₂[-1, -1, -1] (ne_zero_of_coord 0 (by simp)) (3 * L + 3 * d) ?_ ?_
  · intro v hv
    simp only [xPts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [x_inner] <;> linarith
  · rintro _ ⟨v, hv, rfl⟩
    simp only [xPts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> simp only [xT] <;> rw [xmv4, x_inner] <;> linarith

theorem xfar0p_4 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) (x0 x1 x2 : ℝ) (h : 2 ≤ x0) :
    volume (cellX a b L d ∩ xCopy a b L d 4 x0 x1 x2) = 0 := by
  unfold cellX xCopy
  refine sep_null !₂[0, -1, 1] (ne_zero_of_coord 1 (by simp)) (2) ?_ ?_
  · intro v hv
    simp only [xPts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [x_inner] <;> linarith
  · rintro _ ⟨v, hv, rfl⟩
    simp only [xPts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> simp only [xT] <;> rw [xmv4, x_inner] <;> linarith

theorem xfar0m_4 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) (x0 x1 x2 : ℝ) (h : x0 ≤ -2) :
    volume (cellX a b L d ∩ xCopy a b L d 4 x0 x1 x2) = 0 := by
  unfold cellX xCopy
  refine sep_null !₂[0, 1, -1] (ne_zero_of_coord 1 (by simp)) (2) ?_ ?_
  · intro v hv
    simp only [xPts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [x_inner] <;> linarith
  · rintro _ ⟨v, hv, rfl⟩
    simp only [xPts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> simp only [xT] <;> rw [xmv4, x_inner] <;> linarith

theorem xfar1p_4 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) (x0 x1 x2 : ℝ) (h : 2 ≤ x1) :
    volume (cellX a b L d ∩ xCopy a b L d 4 x0 x1 x2) = 0 := by
  unfold cellX xCopy
  refine sep_null !₂[1, 0, -1] (ne_zero_of_coord 0 (by simp)) (3) ?_ ?_
  · intro v hv
    simp only [xPts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [x_inner] <;> linarith
  · rintro _ ⟨v, hv, rfl⟩
    simp only [xPts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> simp only [xT] <;> rw [xmv4, x_inner] <;> linarith

theorem xfar1m_4 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) (x0 x1 x2 : ℝ) (h : x1 ≤ -1) :
    volume (cellX a b L d ∩ xCopy a b L d 4 x0 x1 x2) = 0 := by
  unfold cellX xCopy
  refine sep_null !₂[-1, 0, 1] (ne_zero_of_coord 0 (by simp)) (1) ?_ ?_
  · intro v hv
    simp only [xPts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [x_inner] <;> linarith
  · rintro _ ⟨v, hv, rfl⟩
    simp only [xPts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> simp only [xT] <;> rw [xmv4, x_inner] <;> linarith

theorem xnear_4_455 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) (x0 x1 x2 : ℝ) (e0 : x0 = -1) (e1 : x1 = 0) (e2 : x2 = 0) :
    volume (cellX a b L d ∩ xCopy a b L d 4 x0 x1 x2) = 0 := by
  subst e0 e1 e2
  unfold cellX xCopy
  refine sep_null !₂[-2, 1, 1] (ne_zero_of_coord 0 (by simp <;> norm_num)) (0) ?_ ?_
  · intro v hv
    simp only [xPts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [x_inner]
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
  · rintro _ ⟨v, hv, rfl⟩
    simp only [xPts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> simp only [xT] <;> rw [xmv4, x_inner]
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith

theorem xnear_4_465 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) (x0 x1 x2 : ℝ) (e0 : x0 = -1) (e1 : x1 = 1) (e2 : x2 = 0) :
    volume (cellX a b L d ∩ xCopy a b L d 4 x0 x1 x2) = 0 := by
  subst e0 e1 e2
  unfold cellX xCopy
  refine sep_null !₂[1, 1, -2] (ne_zero_of_coord 0 (by simp <;> norm_num)) (3) ?_ ?_
  · intro v hv
    simp only [xPts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [x_inner]
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
  · rintro _ ⟨v, hv, rfl⟩
    simp only [xPts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> simp only [xT] <;> rw [xmv4, x_inner]
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith

theorem xnear_4_555 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) (x0 x1 x2 : ℝ) (e0 : x0 = 0) (e1 : x1 = 0) (e2 : x2 = 0) :
    volume (cellX a b L d ∩ xCopy a b L d 4 x0 x1 x2) = 0 := by
  subst e0 e1 e2
  unfold cellX xCopy
  refine sep_null !₂[-2, 1, 1] (ne_zero_of_coord 0 (by simp <;> norm_num)) (0) ?_ ?_
  · intro v hv
    simp only [xPts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [x_inner]
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
  · rintro _ ⟨v, hv, rfl⟩
    simp only [xPts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> simp only [xT] <;> rw [xmv4, x_inner]
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith

theorem xnear_4_565 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) (x0 x1 x2 : ℝ) (e0 : x0 = 0) (e1 : x1 = 1) (e2 : x2 = 0) :
    volume (cellX a b L d ∩ xCopy a b L d 4 x0 x1 x2) = 0 := by
  subst e0 e1 e2
  unfold cellX xCopy
  refine sep_null !₂[-a - b + 2 * d + 1, -a - b - d + 1, -a - b - d + 1] (ne_zero_of_coord 0 (ne_of_gt (by simp <;> linarith))) (-3 * a * L - 3 * b * L + 3 * L + 3 * d) ?_ ?_
  · intro v hv
    simp only [xPts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [x_inner]
    · linarith
    · linarith
    · linarith
    · linarith [mul_nonneg hb.le hd, mul_nonneg hc.le hd]
    · linarith
    · linarith [mul_nonneg ha.le hd, mul_nonneg hc.le hd]
    · linarith
    · linarith [mul_pos hc hL]
    · linarith [mul_pos hc hL]
    · linarith [mul_pos hc hL]
    · linarith [mul_nonneg hb.le hd, mul_pos hc hL]
    · linarith [mul_nonneg hc.le he]
    · linarith [mul_nonneg ha.le hd, mul_pos hc hL]
    · linarith [mul_nonneg hc.le hd, mul_pos hc hL]
  · rintro _ ⟨v, hv, rfl⟩
    simp only [xPts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> simp only [xT] <;> rw [xmv4, x_inner]
    · linarith
    · linarith
    · linarith
    · linarith [mul_nonneg hb.le hd, mul_nonneg hc.le hd]
    · linarith
    · linarith [mul_nonneg ha.le hd, mul_nonneg hc.le hd]
    · linarith
    · linarith [mul_pos hc hL]
    · linarith [mul_pos hc hL]
    · linarith [mul_pos hc hL]
    · linarith [mul_nonneg hb.le hd, mul_pos hc hL]
    · linarith [mul_nonneg hc.le he]
    · linarith [mul_nonneg ha.le hd, mul_pos hc hL]
    · linarith [mul_nonneg hc.le hd, mul_pos hc hL]

theorem xnear_4_655 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) (x0 x1 x2 : ℝ) (e0 : x0 = 1) (e1 : x1 = 0) (e2 : x2 = 0) :
    volume (cellX a b L d ∩ xCopy a b L d 4 x0 x1 x2) = 0 := by
  subst e0 e1 e2
  unfold cellX xCopy
  refine sep_null !₂[1, -2, 1] (ne_zero_of_coord 0 (by simp <;> norm_num)) (3) ?_ ?_
  · intro v hv
    simp only [xPts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [x_inner]
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
  · rintro _ ⟨v, hv, rfl⟩
    simp only [xPts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> simp only [xT] <;> rw [xmv4, x_inner]
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith

theorem xnear_4_665 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) (x0 x1 x2 : ℝ) (e0 : x0 = 1) (e1 : x1 = 1) (e2 : x2 = 0) :
    volume (cellX a b L d ∩ xCopy a b L d 4 x0 x1 x2) = 0 := by
  subst e0 e1 e2
  unfold cellX xCopy
  refine sep_null !₂[1, -2, 1] (ne_zero_of_coord 0 (by simp <;> norm_num)) (3) ?_ ?_
  · intro v hv
    simp only [xPts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [x_inner]
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
  · rintro _ ⟨v, hv, rfl⟩
    simp only [xPts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> simp only [xT] <;> rw [xmv4, x_inner]
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith

theorem xnear_4_454 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) (x0 x1 x2 : ℝ) (e0 : x0 = -1) (e1 : x1 = 0) (e2 : x2 = -1) :
    volume (cellX a b L d ∩ xCopy a b L d 4 x0 x1 x2) = 0 := by
  subst e0 e1 e2
  unfold cellX xCopy
  refine sep_null !₂[-2, 1, 1] (ne_zero_of_coord 0 (by simp <;> norm_num)) (0) ?_ ?_
  · intro v hv
    simp only [xPts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [x_inner]
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
  · rintro _ ⟨v, hv, rfl⟩
    simp only [xPts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> simp only [xT] <;> rw [xmv4, x_inner]
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith

theorem xnear_4_464 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) (x0 x1 x2 : ℝ) (e0 : x0 = -1) (e1 : x1 = 1) (e2 : x2 = -1) :
    volume (cellX a b L d ∩ xCopy a b L d 4 x0 x1 x2) = 0 := by
  subst e0 e1 e2
  unfold cellX xCopy
  refine sep_null !₂[1, 1, -2] (ne_zero_of_coord 0 (by simp <;> norm_num)) (3) ?_ ?_
  · intro v hv
    simp only [xPts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [x_inner]
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
  · rintro _ ⟨v, hv, rfl⟩
    simp only [xPts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> simp only [xT] <;> rw [xmv4, x_inner]
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith

theorem xnear_4_554 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) (x0 x1 x2 : ℝ) (e0 : x0 = 0) (e1 : x1 = 0) (e2 : x2 = -1) :
    volume (cellX a b L d ∩ xCopy a b L d 4 x0 x1 x2) = 0 := by
  subst e0 e1 e2
  unfold cellX xCopy
  refine sep_null !₂[-2, 1, 1] (ne_zero_of_coord 0 (by simp <;> norm_num)) (0) ?_ ?_
  · intro v hv
    simp only [xPts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [x_inner]
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
  · rintro _ ⟨v, hv, rfl⟩
    simp only [xPts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> simp only [xT] <;> rw [xmv4, x_inner]
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith

theorem xnear_4_564 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) (x0 x1 x2 : ℝ) (e0 : x0 = 0) (e1 : x1 = 1) (e2 : x2 = -1) :
    volume (cellX a b L d ∩ xCopy a b L d 4 x0 x1 x2) = 0 := by
  subst e0 e1 e2
  unfold cellX xCopy
  refine sep_null !₂[a + b + 2 * d - 1, a + b - d - 1, a + b - d - 1] (ne_zero_of_coord 1 (ne_of_lt (by simp <;> linarith))) (-3 * a * L - 3 * b * L + 3 * L + 3 * d) ?_ ?_
  · intro v hv
    simp only [xPts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [x_inner]
    · linarith [mul_pos hc hL]
    · linarith [mul_pos hc hL]
    · linarith [mul_pos hc hL]
    · linarith [mul_nonneg hb.le hd, mul_pos hc hL]
    · linarith [mul_nonneg hc.le he]
    · linarith [mul_nonneg ha.le hd, mul_pos hc hL]
    · linarith [mul_nonneg hc.le hd, mul_pos hc hL]
    · linarith
    · linarith
    · linarith
    · linarith [mul_nonneg hb.le hd, mul_nonneg hc.le hd]
    · linarith
    · linarith [mul_nonneg ha.le hd, mul_nonneg hc.le hd]
    · linarith
  · rintro _ ⟨v, hv, rfl⟩
    simp only [xPts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> simp only [xT] <;> rw [xmv4, x_inner]
    · linarith [mul_pos hc hL]
    · linarith [mul_pos hc hL]
    · linarith [mul_pos hc hL]
    · linarith [mul_nonneg hb.le hd, mul_pos hc hL]
    · linarith [mul_nonneg hc.le he]
    · linarith [mul_nonneg ha.le hd, mul_pos hc hL]
    · linarith [mul_nonneg hc.le hd, mul_pos hc hL]
    · linarith
    · linarith
    · linarith
    · linarith [mul_nonneg hb.le hd, mul_nonneg hc.le hd]
    · linarith
    · linarith [mul_nonneg ha.le hd, mul_nonneg hc.le hd]
    · linarith

theorem xnear_4_654 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) (x0 x1 x2 : ℝ) (e0 : x0 = 1) (e1 : x1 = 0) (e2 : x2 = -1) :
    volume (cellX a b L d ∩ xCopy a b L d 4 x0 x1 x2) = 0 := by
  subst e0 e1 e2
  unfold cellX xCopy
  refine sep_null !₂[1, -2, 1] (ne_zero_of_coord 0 (by simp <;> norm_num)) (3) ?_ ?_
  · intro v hv
    simp only [xPts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [x_inner]
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
  · rintro _ ⟨v, hv, rfl⟩
    simp only [xPts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> simp only [xT] <;> rw [xmv4, x_inner]
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith

theorem xnear_4_664 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) (x0 x1 x2 : ℝ) (e0 : x0 = 1) (e1 : x1 = 1) (e2 : x2 = -1) :
    volume (cellX a b L d ∩ xCopy a b L d 4 x0 x1 x2) = 0 := by
  subst e0 e1 e2
  unfold cellX xCopy
  refine sep_null !₂[1, -2, 1] (ne_zero_of_coord 0 (by simp <;> norm_num)) (3) ?_ ?_
  · intro v hv
    simp only [xPts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [x_inner]
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
  · rintro _ ⟨v, hv, rfl⟩
    simp only [xPts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> simp only [xT] <;> rw [xmv4, x_inner]
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith

theorem xlayU_5 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) (x0 x1 x2 : ℝ) (h : 1 ≤ x2) :
    volume (cellX a b L d ∩ xCopy a b L d 5 x0 x1 x2) = 0 := by
  have hp : 0 ≤ L * (x2 - 1) := mul_nonneg hL.le (by linarith)
  unfold cellX xCopy
  refine sep_null !₂[1, 1, 1] (ne_zero_of_coord 0 (by simp)) (3 * L + 3 * d) ?_ ?_
  · intro v hv
    simp only [xPts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [x_inner] <;> linarith
  · rintro _ ⟨v, hv, rfl⟩
    simp only [xPts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> simp only [xT] <;> rw [xmv5, x_inner] <;> linarith

theorem xlayD_5 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) (x0 x1 x2 : ℝ) (h : x2 ≤ -2) :
    volume (cellX a b L d ∩ xCopy a b L d 5 x0 x1 x2) = 0 := by
  have hp : 0 ≤ L * (-2 - x2) := mul_nonneg hL.le (by linarith)
  unfold cellX xCopy
  refine sep_null !₂[-1, -1, -1] (ne_zero_of_coord 0 (by simp)) (3 * L + 3 * d) ?_ ?_
  · intro v hv
    simp only [xPts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [x_inner] <;> linarith
  · rintro _ ⟨v, hv, rfl⟩
    simp only [xPts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> simp only [xT] <;> rw [xmv5, x_inner] <;> linarith

theorem xfar0p_5 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) (x0 x1 x2 : ℝ) (h : 2 ≤ x0) :
    volume (cellX a b L d ∩ xCopy a b L d 5 x0 x1 x2) = 0 := by
  unfold cellX xCopy
  refine sep_null !₂[0, -1, 1] (ne_zero_of_coord 1 (by simp)) (2) ?_ ?_
  · intro v hv
    simp only [xPts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [x_inner] <;> linarith
  · rintro _ ⟨v, hv, rfl⟩
    simp only [xPts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> simp only [xT] <;> rw [xmv5, x_inner] <;> linarith

theorem xfar0m_5 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) (x0 x1 x2 : ℝ) (h : x0 ≤ -1) :
    volume (cellX a b L d ∩ xCopy a b L d 5 x0 x1 x2) = 0 := by
  unfold cellX xCopy
  refine sep_null !₂[0, 1, -1] (ne_zero_of_coord 1 (by simp)) (2) ?_ ?_
  · intro v hv
    simp only [xPts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [x_inner] <;> linarith
  · rintro _ ⟨v, hv, rfl⟩
    simp only [xPts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> simp only [xT] <;> rw [xmv5, x_inner] <;> linarith

theorem xfar1p_5 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) (x0 x1 x2 : ℝ) (h : 2 ≤ x1) :
    volume (cellX a b L d ∩ xCopy a b L d 5 x0 x1 x2) = 0 := by
  unfold cellX xCopy
  refine sep_null !₂[1, 0, -1] (ne_zero_of_coord 0 (by simp)) (3) ?_ ?_
  · intro v hv
    simp only [xPts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [x_inner] <;> linarith
  · rintro _ ⟨v, hv, rfl⟩
    simp only [xPts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> simp only [xT] <;> rw [xmv5, x_inner] <;> linarith

theorem xfar1m_5 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) (x0 x1 x2 : ℝ) (h : x1 ≤ -2) :
    volume (cellX a b L d ∩ xCopy a b L d 5 x0 x1 x2) = 0 := by
  unfold cellX xCopy
  refine sep_null !₂[-1, 0, 1] (ne_zero_of_coord 0 (by simp)) (1) ?_ ?_
  · intro v hv
    simp only [xPts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [x_inner] <;> linarith
  · rintro _ ⟨v, hv, rfl⟩
    simp only [xPts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> simp only [xT] <;> rw [xmv5, x_inner] <;> linarith

theorem xnear_5_545 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) (x0 x1 x2 : ℝ) (e0 : x0 = 0) (e1 : x1 = -1) (e2 : x2 = 0) :
    volume (cellX a b L d ∩ xCopy a b L d 5 x0 x1 x2) = 0 := by
  subst e0 e1 e2
  unfold cellX xCopy
  refine sep_null !₂[-2, 1, 1] (ne_zero_of_coord 0 (by simp <;> norm_num)) (0) ?_ ?_
  · intro v hv
    simp only [xPts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [x_inner]
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
  · rintro _ ⟨v, hv, rfl⟩
    simp only [xPts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> simp only [xT] <;> rw [xmv5, x_inner]
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith

theorem xnear_5_555 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) (x0 x1 x2 : ℝ) (e0 : x0 = 0) (e1 : x1 = 0) (e2 : x2 = 0) :
    volume (cellX a b L d ∩ xCopy a b L d 5 x0 x1 x2) = 0 := by
  subst e0 e1 e2
  unfold cellX xCopy
  refine sep_null !₂[a - d, a + 2 * d, a - d] (ne_zero_of_coord 1 (ne_of_gt (by simp <;> linarith))) (3 * a * L) ?_ ?_
  · intro v hv
    simp only [xPts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [x_inner]
    · linarith
    · linarith
    · linarith
    · linarith [mul_nonneg ha.le hd, mul_nonneg hb.le hd]
    · linarith [mul_nonneg ha.le hd, mul_nonneg hc.le hd]
    · linarith
    · linarith
    · linarith [mul_pos ha hL]
    · linarith [mul_pos ha hL]
    · linarith [mul_pos ha hL]
    · linarith [mul_pos ha hL, mul_nonneg hb.le hd]
    · linarith [mul_pos ha hL, mul_nonneg hc.le hd]
    · linarith [mul_nonneg ha.le he]
    · linarith [mul_nonneg ha.le hd, mul_pos ha hL]
  · rintro _ ⟨v, hv, rfl⟩
    simp only [xPts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> simp only [xT] <;> rw [xmv5, x_inner]
    · linarith
    · linarith
    · linarith
    · linarith [mul_nonneg ha.le hd, mul_nonneg hb.le hd]
    · linarith [mul_nonneg ha.le hd, mul_nonneg hc.le hd]
    · linarith
    · linarith
    · linarith [mul_pos ha hL]
    · linarith [mul_pos ha hL]
    · linarith [mul_pos ha hL]
    · linarith [mul_pos ha hL, mul_nonneg hb.le hd]
    · linarith [mul_pos ha hL, mul_nonneg hc.le hd]
    · linarith [mul_nonneg ha.le he]
    · linarith [mul_nonneg ha.le hd, mul_pos ha hL]

theorem xnear_5_565 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) (x0 x1 x2 : ℝ) (e0 : x0 = 0) (e1 : x1 = 1) (e2 : x2 = 0) :
    volume (cellX a b L d ∩ xCopy a b L d 5 x0 x1 x2) = 0 := by
  subst e0 e1 e2
  unfold cellX xCopy
  refine sep_null !₂[1, 1, -2] (ne_zero_of_coord 0 (by simp <;> norm_num)) (3) ?_ ?_
  · intro v hv
    simp only [xPts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [x_inner]
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
  · rintro _ ⟨v, hv, rfl⟩
    simp only [xPts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> simp only [xT] <;> rw [xmv5, x_inner]
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith

theorem xnear_5_645 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) (x0 x1 x2 : ℝ) (e0 : x0 = 1) (e1 : x1 = -1) (e2 : x2 = 0) :
    volume (cellX a b L d ∩ xCopy a b L d 5 x0 x1 x2) = 0 := by
  subst e0 e1 e2
  unfold cellX xCopy
  refine sep_null !₂[-2, 1, 1] (ne_zero_of_coord 0 (by simp <;> norm_num)) (0) ?_ ?_
  · intro v hv
    simp only [xPts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [x_inner]
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
  · rintro _ ⟨v, hv, rfl⟩
    simp only [xPts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> simp only [xT] <;> rw [xmv5, x_inner]
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith

theorem xnear_5_655 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) (x0 x1 x2 : ℝ) (e0 : x0 = 1) (e1 : x1 = 0) (e2 : x2 = 0) :
    volume (cellX a b L d ∩ xCopy a b L d 5 x0 x1 x2) = 0 := by
  subst e0 e1 e2
  unfold cellX xCopy
  refine sep_null !₂[1, -2, 1] (ne_zero_of_coord 0 (by simp <;> norm_num)) (3) ?_ ?_
  · intro v hv
    simp only [xPts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [x_inner]
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
  · rintro _ ⟨v, hv, rfl⟩
    simp only [xPts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> simp only [xT] <;> rw [xmv5, x_inner]
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith

theorem xnear_5_665 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) (x0 x1 x2 : ℝ) (e0 : x0 = 1) (e1 : x1 = 1) (e2 : x2 = 0) :
    volume (cellX a b L d ∩ xCopy a b L d 5 x0 x1 x2) = 0 := by
  subst e0 e1 e2
  unfold cellX xCopy
  refine sep_null !₂[2, -1, -1] (ne_zero_of_coord 0 (by simp <;> norm_num)) (6) ?_ ?_
  · intro v hv
    simp only [xPts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [x_inner]
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
  · rintro _ ⟨v, hv, rfl⟩
    simp only [xPts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> simp only [xT] <;> rw [xmv5, x_inner]
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith

theorem xnear_5_544 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) (x0 x1 x2 : ℝ) (e0 : x0 = 0) (e1 : x1 = -1) (e2 : x2 = -1) :
    volume (cellX a b L d ∩ xCopy a b L d 5 x0 x1 x2) = 0 := by
  subst e0 e1 e2
  unfold cellX xCopy
  refine sep_null !₂[-2, 1, 1] (ne_zero_of_coord 0 (by simp <;> norm_num)) (0) ?_ ?_
  · intro v hv
    simp only [xPts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [x_inner]
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
  · rintro _ ⟨v, hv, rfl⟩
    simp only [xPts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> simp only [xT] <;> rw [xmv5, x_inner]
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith

theorem xnear_5_554 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) (x0 x1 x2 : ℝ) (e0 : x0 = 0) (e1 : x1 = 0) (e2 : x2 = -1) :
    volume (cellX a b L d ∩ xCopy a b L d 5 x0 x1 x2) = 0 := by
  subst e0 e1 e2
  unfold cellX xCopy
  refine sep_null !₂[-a - d, -a + 2 * d, -a - d] (ne_zero_of_coord 0 (ne_of_lt (by simp <;> linarith))) (3 * a * L) ?_ ?_
  · intro v hv
    simp only [xPts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [x_inner]
    · linarith [mul_pos ha hL]
    · linarith [mul_pos ha hL]
    · linarith [mul_pos ha hL]
    · linarith [mul_pos ha hL, mul_nonneg hb.le hd]
    · linarith [mul_pos ha hL, mul_nonneg hc.le hd]
    · linarith [mul_nonneg ha.le he]
    · linarith [mul_nonneg ha.le hd, mul_pos ha hL]
    · linarith
    · linarith
    · linarith
    · linarith [mul_nonneg ha.le hd, mul_nonneg hb.le hd]
    · linarith [mul_nonneg ha.le hd, mul_nonneg hc.le hd]
    · linarith
    · linarith
  · rintro _ ⟨v, hv, rfl⟩
    simp only [xPts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> simp only [xT] <;> rw [xmv5, x_inner]
    · linarith [mul_pos ha hL]
    · linarith [mul_pos ha hL]
    · linarith [mul_pos ha hL]
    · linarith [mul_pos ha hL, mul_nonneg hb.le hd]
    · linarith [mul_pos ha hL, mul_nonneg hc.le hd]
    · linarith [mul_nonneg ha.le he]
    · linarith [mul_nonneg ha.le hd, mul_pos ha hL]
    · linarith
    · linarith
    · linarith
    · linarith [mul_nonneg ha.le hd, mul_nonneg hb.le hd]
    · linarith [mul_nonneg ha.le hd, mul_nonneg hc.le hd]
    · linarith
    · linarith

theorem xnear_5_564 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) (x0 x1 x2 : ℝ) (e0 : x0 = 0) (e1 : x1 = 1) (e2 : x2 = -1) :
    volume (cellX a b L d ∩ xCopy a b L d 5 x0 x1 x2) = 0 := by
  subst e0 e1 e2
  unfold cellX xCopy
  refine sep_null !₂[1, 1, -2] (ne_zero_of_coord 0 (by simp <;> norm_num)) (3) ?_ ?_
  · intro v hv
    simp only [xPts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [x_inner]
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
  · rintro _ ⟨v, hv, rfl⟩
    simp only [xPts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> simp only [xT] <;> rw [xmv5, x_inner]
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith

theorem xnear_5_644 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) (x0 x1 x2 : ℝ) (e0 : x0 = 1) (e1 : x1 = -1) (e2 : x2 = -1) :
    volume (cellX a b L d ∩ xCopy a b L d 5 x0 x1 x2) = 0 := by
  subst e0 e1 e2
  unfold cellX xCopy
  refine sep_null !₂[-2, 1, 1] (ne_zero_of_coord 0 (by simp <;> norm_num)) (0) ?_ ?_
  · intro v hv
    simp only [xPts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [x_inner]
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
  · rintro _ ⟨v, hv, rfl⟩
    simp only [xPts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> simp only [xT] <;> rw [xmv5, x_inner]
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith

theorem xnear_5_654 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) (x0 x1 x2 : ℝ) (e0 : x0 = 1) (e1 : x1 = 0) (e2 : x2 = -1) :
    volume (cellX a b L d ∩ xCopy a b L d 5 x0 x1 x2) = 0 := by
  subst e0 e1 e2
  unfold cellX xCopy
  refine sep_null !₂[1, -2, 1] (ne_zero_of_coord 0 (by simp <;> norm_num)) (3) ?_ ?_
  · intro v hv
    simp only [xPts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [x_inner]
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
  · rintro _ ⟨v, hv, rfl⟩
    simp only [xPts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> simp only [xT] <;> rw [xmv5, x_inner]
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith

theorem xnear_5_664 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) (x0 x1 x2 : ℝ) (e0 : x0 = 1) (e1 : x1 = 1) (e2 : x2 = -1) :
    volume (cellX a b L d ∩ xCopy a b L d 5 x0 x1 x2) = 0 := by
  subst e0 e1 e2
  unfold cellX xCopy
  refine sep_null !₂[2, -1, -1] (ne_zero_of_coord 0 (by simp <;> norm_num)) (6) ?_ ?_
  · intro v hv
    simp only [xPts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [x_inner]
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
  · rintro _ ⟨v, hv, rfl⟩
    simp only [xPts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> simp only [xT] <;> rw [xmv5, x_inner]
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith
    · linarith

/-- **the cell meets no other copy in more than a null set** (layers, far translates, 48 near copies) -/
theorem xbase (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) (k : Fin 6) (x : Fin 3 → ℤ) (hx : ¬ (k = 0 ∧ x = 0)) :
    volume (cellX a b L d ∩ xCopy a b L d k (x 0) (x 1) (x 2)) = 0 := by
  fin_cases k
  · -- copy 0
    rcases (by omega : 1 ≤ x 2 ∨ x 2 ≤ -1 ∨ x 2 = 0) with h2 | h2 | h2
    · exact xlayU_0 ha hb hc hd he hL _ _ _ (by exact_mod_cast h2)
    · exact xlayD_0 ha hb hc hd he hL _ _ _ (by exact_mod_cast h2)
    · rcases (by omega : 2 ≤ x 0 ∨ x 0 ≤ -2 ∨ x 0 = -1 ∨ x 0 = 0 ∨ x 0 = 1) with h0 | h0 | h0 | h0 | h0
      · exact xfar0p_0 ha hb hc hd he hL _ _ _ (by exact_mod_cast h0)
      · exact xfar0m_0 ha hb hc hd he hL _ _ _ (by exact_mod_cast h0)
      · rcases (by omega : 2 ≤ x 1 ∨ x 1 ≤ -2 ∨ x 1 = -1 ∨ x 1 = 0 ∨ x 1 = 1) with h1 | h1 | h1 | h1 | h1
        · exact xfar1p_0 ha hb hc hd he hL _ _ _ (by exact_mod_cast h1)
        · exact xfar1m_0 ha hb hc hd he hL _ _ _ (by exact_mod_cast h1)
        · exact xnear_0_445 ha hb hc hd he hL _ _ _ (by rw [h0]; norm_num) (by rw [h1]; norm_num) (by rw [h2]; norm_num)
        · exact xnear_0_455 ha hb hc hd he hL _ _ _ (by rw [h0]; norm_num) (by rw [h1]; norm_num) (by rw [h2]; norm_num)
        · exact xnear_0_465 ha hb hc hd he hL _ _ _ (by rw [h0]; norm_num) (by rw [h1]; norm_num) (by rw [h2]; norm_num)
      · rcases (by omega : 2 ≤ x 1 ∨ x 1 ≤ -2 ∨ x 1 = -1 ∨ x 1 = 0 ∨ x 1 = 1) with h1 | h1 | h1 | h1 | h1
        · exact xfar1p_0 ha hb hc hd he hL _ _ _ (by exact_mod_cast h1)
        · exact xfar1m_0 ha hb hc hd he hL _ _ _ (by exact_mod_cast h1)
        · exact xnear_0_545 ha hb hc hd he hL _ _ _ (by rw [h0]; norm_num) (by rw [h1]; norm_num) (by rw [h2]; norm_num)
        · exact absurd ⟨rfl, by funext i; fin_cases i <;> first | exact h0 | exact h1 | exact h2⟩ hx
        · exact xnear_0_565 ha hb hc hd he hL _ _ _ (by rw [h0]; norm_num) (by rw [h1]; norm_num) (by rw [h2]; norm_num)
      · rcases (by omega : 2 ≤ x 1 ∨ x 1 ≤ -2 ∨ x 1 = -1 ∨ x 1 = 0 ∨ x 1 = 1) with h1 | h1 | h1 | h1 | h1
        · exact xfar1p_0 ha hb hc hd he hL _ _ _ (by exact_mod_cast h1)
        · exact xfar1m_0 ha hb hc hd he hL _ _ _ (by exact_mod_cast h1)
        · exact xnear_0_645 ha hb hc hd he hL _ _ _ (by rw [h0]; norm_num) (by rw [h1]; norm_num) (by rw [h2]; norm_num)
        · exact xnear_0_655 ha hb hc hd he hL _ _ _ (by rw [h0]; norm_num) (by rw [h1]; norm_num) (by rw [h2]; norm_num)
        · exact xnear_0_665 ha hb hc hd he hL _ _ _ (by rw [h0]; norm_num) (by rw [h1]; norm_num) (by rw [h2]; norm_num)
  · -- copy 1
    rcases (by omega : 1 ≤ x 2 ∨ x 2 ≤ -1 ∨ x 2 = 0) with h2 | h2 | h2
    · exact xlayU_1 ha hb hc hd he hL _ _ _ (by exact_mod_cast h2)
    · exact xlayD_1 ha hb hc hd he hL _ _ _ (by exact_mod_cast h2)
    · rcases (by omega : 2 ≤ x 0 ∨ x 0 ≤ -1 ∨ x 0 = 0 ∨ x 0 = 1) with h0 | h0 | h0 | h0
      · exact xfar0p_1 ha hb hc hd he hL _ _ _ (by exact_mod_cast h0)
      · exact xfar0m_1 ha hb hc hd he hL _ _ _ (by exact_mod_cast h0)
      · rcases (by omega : 2 ≤ x 1 ∨ x 1 ≤ -1 ∨ x 1 = 0 ∨ x 1 = 1) with h1 | h1 | h1 | h1
        · exact xfar1p_1 ha hb hc hd he hL _ _ _ (by exact_mod_cast h1)
        · exact xfar1m_1 ha hb hc hd he hL _ _ _ (by exact_mod_cast h1)
        · exact xnear_1_555 ha hb hc hd he hL _ _ _ (by rw [h0]; norm_num) (by rw [h1]; norm_num) (by rw [h2]; norm_num)
        · exact xnear_1_565 ha hb hc hd he hL _ _ _ (by rw [h0]; norm_num) (by rw [h1]; norm_num) (by rw [h2]; norm_num)
      · rcases (by omega : 2 ≤ x 1 ∨ x 1 ≤ -1 ∨ x 1 = 0 ∨ x 1 = 1) with h1 | h1 | h1 | h1
        · exact xfar1p_1 ha hb hc hd he hL _ _ _ (by exact_mod_cast h1)
        · exact xfar1m_1 ha hb hc hd he hL _ _ _ (by exact_mod_cast h1)
        · exact xnear_1_655 ha hb hc hd he hL _ _ _ (by rw [h0]; norm_num) (by rw [h1]; norm_num) (by rw [h2]; norm_num)
        · exact xnear_1_665 ha hb hc hd he hL _ _ _ (by rw [h0]; norm_num) (by rw [h1]; norm_num) (by rw [h2]; norm_num)
  · -- copy 2
    rcases (by omega : 1 ≤ x 2 ∨ x 2 ≤ -1 ∨ x 2 = 0) with h2 | h2 | h2
    · exact xlayU_2 ha hb hc hd he hL _ _ _ (by exact_mod_cast h2)
    · exact xlayD_2 ha hb hc hd he hL _ _ _ (by exact_mod_cast h2)
    · rcases (by omega : 1 ≤ x 0 ∨ x 0 ≤ -2 ∨ x 0 = -1 ∨ x 0 = 0) with h0 | h0 | h0 | h0
      · exact xfar0p_2 ha hb hc hd he hL _ _ _ (by exact_mod_cast h0)
      · exact xfar0m_2 ha hb hc hd he hL _ _ _ (by exact_mod_cast h0)
      · rcases (by omega : 2 ≤ x 1 ∨ x 1 ≤ -1 ∨ x 1 = 0 ∨ x 1 = 1) with h1 | h1 | h1 | h1
        · exact xfar1p_2 ha hb hc hd he hL _ _ _ (by exact_mod_cast h1)
        · exact xfar1m_2 ha hb hc hd he hL _ _ _ (by exact_mod_cast h1)
        · exact xnear_2_455 ha hb hc hd he hL _ _ _ (by rw [h0]; norm_num) (by rw [h1]; norm_num) (by rw [h2]; norm_num)
        · exact xnear_2_465 ha hb hc hd he hL _ _ _ (by rw [h0]; norm_num) (by rw [h1]; norm_num) (by rw [h2]; norm_num)
      · rcases (by omega : 2 ≤ x 1 ∨ x 1 ≤ -1 ∨ x 1 = 0 ∨ x 1 = 1) with h1 | h1 | h1 | h1
        · exact xfar1p_2 ha hb hc hd he hL _ _ _ (by exact_mod_cast h1)
        · exact xfar1m_2 ha hb hc hd he hL _ _ _ (by exact_mod_cast h1)
        · exact xnear_2_555 ha hb hc hd he hL _ _ _ (by rw [h0]; norm_num) (by rw [h1]; norm_num) (by rw [h2]; norm_num)
        · exact xnear_2_565 ha hb hc hd he hL _ _ _ (by rw [h0]; norm_num) (by rw [h1]; norm_num) (by rw [h2]; norm_num)
  · -- copy 3
    rcases (by omega : 1 ≤ x 2 ∨ x 2 ≤ -2 ∨ x 2 = 0 ∨ x 2 = -1) with h2 | h2 | h2 | h2
    · exact xlayU_3 ha hb hc hd he hL _ _ _ (by exact_mod_cast h2)
    · exact xlayD_3 ha hb hc hd he hL _ _ _ (by exact_mod_cast h2)
    · rcases (by omega : 1 ≤ x 0 ∨ x 0 ≤ -2 ∨ x 0 = -1 ∨ x 0 = 0) with h0 | h0 | h0 | h0
      · exact xfar0p_3 ha hb hc hd he hL _ _ _ (by exact_mod_cast h0)
      · exact xfar0m_3 ha hb hc hd he hL _ _ _ (by exact_mod_cast h0)
      · rcases (by omega : 2 ≤ x 1 ∨ x 1 ≤ -1 ∨ x 1 = 0 ∨ x 1 = 1) with h1 | h1 | h1 | h1
        · exact xfar1p_3 ha hb hc hd he hL _ _ _ (by exact_mod_cast h1)
        · exact xfar1m_3 ha hb hc hd he hL _ _ _ (by exact_mod_cast h1)
        · exact xnear_3_455 ha hb hc hd he hL _ _ _ (by rw [h0]; norm_num) (by rw [h1]; norm_num) (by rw [h2]; norm_num)
        · exact xnear_3_465 ha hb hc hd he hL _ _ _ (by rw [h0]; norm_num) (by rw [h1]; norm_num) (by rw [h2]; norm_num)
      · rcases (by omega : 2 ≤ x 1 ∨ x 1 ≤ -1 ∨ x 1 = 0 ∨ x 1 = 1) with h1 | h1 | h1 | h1
        · exact xfar1p_3 ha hb hc hd he hL _ _ _ (by exact_mod_cast h1)
        · exact xfar1m_3 ha hb hc hd he hL _ _ _ (by exact_mod_cast h1)
        · exact xnear_3_555 ha hb hc hd he hL _ _ _ (by rw [h0]; norm_num) (by rw [h1]; norm_num) (by rw [h2]; norm_num)
        · exact xnear_3_565 ha hb hc hd he hL _ _ _ (by rw [h0]; norm_num) (by rw [h1]; norm_num) (by rw [h2]; norm_num)
    · rcases (by omega : 1 ≤ x 0 ∨ x 0 ≤ -2 ∨ x 0 = -1 ∨ x 0 = 0) with h0 | h0 | h0 | h0
      · exact xfar0p_3 ha hb hc hd he hL _ _ _ (by exact_mod_cast h0)
      · exact xfar0m_3 ha hb hc hd he hL _ _ _ (by exact_mod_cast h0)
      · rcases (by omega : 2 ≤ x 1 ∨ x 1 ≤ -1 ∨ x 1 = 0 ∨ x 1 = 1) with h1 | h1 | h1 | h1
        · exact xfar1p_3 ha hb hc hd he hL _ _ _ (by exact_mod_cast h1)
        · exact xfar1m_3 ha hb hc hd he hL _ _ _ (by exact_mod_cast h1)
        · exact xnear_3_454 ha hb hc hd he hL _ _ _ (by rw [h0]; norm_num) (by rw [h1]; norm_num) (by rw [h2]; norm_num)
        · exact xnear_3_464 ha hb hc hd he hL _ _ _ (by rw [h0]; norm_num) (by rw [h1]; norm_num) (by rw [h2]; norm_num)
      · rcases (by omega : 2 ≤ x 1 ∨ x 1 ≤ -1 ∨ x 1 = 0 ∨ x 1 = 1) with h1 | h1 | h1 | h1
        · exact xfar1p_3 ha hb hc hd he hL _ _ _ (by exact_mod_cast h1)
        · exact xfar1m_3 ha hb hc hd he hL _ _ _ (by exact_mod_cast h1)
        · exact xnear_3_554 ha hb hc hd he hL _ _ _ (by rw [h0]; norm_num) (by rw [h1]; norm_num) (by rw [h2]; norm_num)
        · exact xnear_3_564 ha hb hc hd he hL _ _ _ (by rw [h0]; norm_num) (by rw [h1]; norm_num) (by rw [h2]; norm_num)
  · -- copy 4
    rcases (by omega : 1 ≤ x 2 ∨ x 2 ≤ -2 ∨ x 2 = 0 ∨ x 2 = -1) with h2 | h2 | h2 | h2
    · exact xlayU_4 ha hb hc hd he hL _ _ _ (by exact_mod_cast h2)
    · exact xlayD_4 ha hb hc hd he hL _ _ _ (by exact_mod_cast h2)
    · rcases (by omega : 2 ≤ x 0 ∨ x 0 ≤ -2 ∨ x 0 = -1 ∨ x 0 = 0 ∨ x 0 = 1) with h0 | h0 | h0 | h0 | h0
      · exact xfar0p_4 ha hb hc hd he hL _ _ _ (by exact_mod_cast h0)
      · exact xfar0m_4 ha hb hc hd he hL _ _ _ (by exact_mod_cast h0)
      · rcases (by omega : 2 ≤ x 1 ∨ x 1 ≤ -1 ∨ x 1 = 0 ∨ x 1 = 1) with h1 | h1 | h1 | h1
        · exact xfar1p_4 ha hb hc hd he hL _ _ _ (by exact_mod_cast h1)
        · exact xfar1m_4 ha hb hc hd he hL _ _ _ (by exact_mod_cast h1)
        · exact xnear_4_455 ha hb hc hd he hL _ _ _ (by rw [h0]; norm_num) (by rw [h1]; norm_num) (by rw [h2]; norm_num)
        · exact xnear_4_465 ha hb hc hd he hL _ _ _ (by rw [h0]; norm_num) (by rw [h1]; norm_num) (by rw [h2]; norm_num)
      · rcases (by omega : 2 ≤ x 1 ∨ x 1 ≤ -1 ∨ x 1 = 0 ∨ x 1 = 1) with h1 | h1 | h1 | h1
        · exact xfar1p_4 ha hb hc hd he hL _ _ _ (by exact_mod_cast h1)
        · exact xfar1m_4 ha hb hc hd he hL _ _ _ (by exact_mod_cast h1)
        · exact xnear_4_555 ha hb hc hd he hL _ _ _ (by rw [h0]; norm_num) (by rw [h1]; norm_num) (by rw [h2]; norm_num)
        · exact xnear_4_565 ha hb hc hd he hL _ _ _ (by rw [h0]; norm_num) (by rw [h1]; norm_num) (by rw [h2]; norm_num)
      · rcases (by omega : 2 ≤ x 1 ∨ x 1 ≤ -1 ∨ x 1 = 0 ∨ x 1 = 1) with h1 | h1 | h1 | h1
        · exact xfar1p_4 ha hb hc hd he hL _ _ _ (by exact_mod_cast h1)
        · exact xfar1m_4 ha hb hc hd he hL _ _ _ (by exact_mod_cast h1)
        · exact xnear_4_655 ha hb hc hd he hL _ _ _ (by rw [h0]; norm_num) (by rw [h1]; norm_num) (by rw [h2]; norm_num)
        · exact xnear_4_665 ha hb hc hd he hL _ _ _ (by rw [h0]; norm_num) (by rw [h1]; norm_num) (by rw [h2]; norm_num)
    · rcases (by omega : 2 ≤ x 0 ∨ x 0 ≤ -2 ∨ x 0 = -1 ∨ x 0 = 0 ∨ x 0 = 1) with h0 | h0 | h0 | h0 | h0
      · exact xfar0p_4 ha hb hc hd he hL _ _ _ (by exact_mod_cast h0)
      · exact xfar0m_4 ha hb hc hd he hL _ _ _ (by exact_mod_cast h0)
      · rcases (by omega : 2 ≤ x 1 ∨ x 1 ≤ -1 ∨ x 1 = 0 ∨ x 1 = 1) with h1 | h1 | h1 | h1
        · exact xfar1p_4 ha hb hc hd he hL _ _ _ (by exact_mod_cast h1)
        · exact xfar1m_4 ha hb hc hd he hL _ _ _ (by exact_mod_cast h1)
        · exact xnear_4_454 ha hb hc hd he hL _ _ _ (by rw [h0]; norm_num) (by rw [h1]; norm_num) (by rw [h2]; norm_num)
        · exact xnear_4_464 ha hb hc hd he hL _ _ _ (by rw [h0]; norm_num) (by rw [h1]; norm_num) (by rw [h2]; norm_num)
      · rcases (by omega : 2 ≤ x 1 ∨ x 1 ≤ -1 ∨ x 1 = 0 ∨ x 1 = 1) with h1 | h1 | h1 | h1
        · exact xfar1p_4 ha hb hc hd he hL _ _ _ (by exact_mod_cast h1)
        · exact xfar1m_4 ha hb hc hd he hL _ _ _ (by exact_mod_cast h1)
        · exact xnear_4_554 ha hb hc hd he hL _ _ _ (by rw [h0]; norm_num) (by rw [h1]; norm_num) (by rw [h2]; norm_num)
        · exact xnear_4_564 ha hb hc hd he hL _ _ _ (by rw [h0]; norm_num) (by rw [h1]; norm_num) (by rw [h2]; norm_num)
      · rcases (by omega : 2 ≤ x 1 ∨ x 1 ≤ -1 ∨ x 1 = 0 ∨ x 1 = 1) with h1 | h1 | h1 | h1
        · exact xfar1p_4 ha hb hc hd he hL _ _ _ (by exact_mod_cast h1)
        · exact xfar1m_4 ha hb hc hd he hL _ _ _ (by exact_mod_cast h1)
        · exact xnear_4_654 ha hb hc hd he hL _ _ _ (by rw [h0]; norm_num) (by rw [h1]; norm_num) (by rw [h2]; norm_num)
        · exact xnear_4_664 ha hb hc hd he hL _ _ _ (by rw [h0]; norm_num) (by rw [h1]; norm_num) (by rw [h2]; norm_num)
  · -- copy 5
    rcases (by omega : 1 ≤ x 2 ∨ x 2 ≤ -2 ∨ x 2 = 0 ∨ x 2 = -1) with h2 | h2 | h2 | h2
    · exact xlayU_5 ha hb hc hd he hL _ _ _ (by exact_mod_cast h2)
    · exact xlayD_5 ha hb hc hd he hL _ _ _ (by exact_mod_cast h2)
    · rcases (by omega : 2 ≤ x 0 ∨ x 0 ≤ -1 ∨ x 0 = 0 ∨ x 0 = 1) with h0 | h0 | h0 | h0
      · exact xfar0p_5 ha hb hc hd he hL _ _ _ (by exact_mod_cast h0)
      · exact xfar0m_5 ha hb hc hd he hL _ _ _ (by exact_mod_cast h0)
      · rcases (by omega : 2 ≤ x 1 ∨ x 1 ≤ -2 ∨ x 1 = -1 ∨ x 1 = 0 ∨ x 1 = 1) with h1 | h1 | h1 | h1 | h1
        · exact xfar1p_5 ha hb hc hd he hL _ _ _ (by exact_mod_cast h1)
        · exact xfar1m_5 ha hb hc hd he hL _ _ _ (by exact_mod_cast h1)
        · exact xnear_5_545 ha hb hc hd he hL _ _ _ (by rw [h0]; norm_num) (by rw [h1]; norm_num) (by rw [h2]; norm_num)
        · exact xnear_5_555 ha hb hc hd he hL _ _ _ (by rw [h0]; norm_num) (by rw [h1]; norm_num) (by rw [h2]; norm_num)
        · exact xnear_5_565 ha hb hc hd he hL _ _ _ (by rw [h0]; norm_num) (by rw [h1]; norm_num) (by rw [h2]; norm_num)
      · rcases (by omega : 2 ≤ x 1 ∨ x 1 ≤ -2 ∨ x 1 = -1 ∨ x 1 = 0 ∨ x 1 = 1) with h1 | h1 | h1 | h1 | h1
        · exact xfar1p_5 ha hb hc hd he hL _ _ _ (by exact_mod_cast h1)
        · exact xfar1m_5 ha hb hc hd he hL _ _ _ (by exact_mod_cast h1)
        · exact xnear_5_645 ha hb hc hd he hL _ _ _ (by rw [h0]; norm_num) (by rw [h1]; norm_num) (by rw [h2]; norm_num)
        · exact xnear_5_655 ha hb hc hd he hL _ _ _ (by rw [h0]; norm_num) (by rw [h1]; norm_num) (by rw [h2]; norm_num)
        · exact xnear_5_665 ha hb hc hd he hL _ _ _ (by rw [h0]; norm_num) (by rw [h1]; norm_num) (by rw [h2]; norm_num)
    · rcases (by omega : 2 ≤ x 0 ∨ x 0 ≤ -1 ∨ x 0 = 0 ∨ x 0 = 1) with h0 | h0 | h0 | h0
      · exact xfar0p_5 ha hb hc hd he hL _ _ _ (by exact_mod_cast h0)
      · exact xfar0m_5 ha hb hc hd he hL _ _ _ (by exact_mod_cast h0)
      · rcases (by omega : 2 ≤ x 1 ∨ x 1 ≤ -2 ∨ x 1 = -1 ∨ x 1 = 0 ∨ x 1 = 1) with h1 | h1 | h1 | h1 | h1
        · exact xfar1p_5 ha hb hc hd he hL _ _ _ (by exact_mod_cast h1)
        · exact xfar1m_5 ha hb hc hd he hL _ _ _ (by exact_mod_cast h1)
        · exact xnear_5_544 ha hb hc hd he hL _ _ _ (by rw [h0]; norm_num) (by rw [h1]; norm_num) (by rw [h2]; norm_num)
        · exact xnear_5_554 ha hb hc hd he hL _ _ _ (by rw [h0]; norm_num) (by rw [h1]; norm_num) (by rw [h2]; norm_num)
        · exact xnear_5_564 ha hb hc hd he hL _ _ _ (by rw [h0]; norm_num) (by rw [h1]; norm_num) (by rw [h2]; norm_num)
      · rcases (by omega : 2 ≤ x 1 ∨ x 1 ≤ -2 ∨ x 1 = -1 ∨ x 1 = 0 ∨ x 1 = 1) with h1 | h1 | h1 | h1 | h1
        · exact xfar1p_5 ha hb hc hd he hL _ _ _ (by exact_mod_cast h1)
        · exact xfar1m_5 ha hb hc hd he hL _ _ _ (by exact_mod_cast h1)
        · exact xnear_5_644 ha hb hc hd he hL _ _ _ (by rw [h0]; norm_num) (by rw [h1]; norm_num) (by rw [h2]; norm_num)
        · exact xnear_5_654 ha hb hc hd he hL _ _ _ (by rw [h0]; norm_num) (by rw [h1]; norm_num) (by rw [h2]; norm_num)
        · exact xnear_5_664 ha hb hc hd he hL _ _ _ (by rw [h0]; norm_num) (by rw [h1]; norm_num) (by rw [h2]; norm_num)

end XFam

end GoldbergRevisited
