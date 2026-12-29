import Area3XFam
/-! # Area 3 (29 Dec 2026): 12-X for every inner point, the volume of the cell from below (18 tetrahedra) (written by `scripts/area3_gen_12xfam.py`; see `Area3XFam.lean`).
With Claude (Anthropic). -/
set_option linter.unusedVariables false
set_option linter.unusedTactic false
set_option linter.unreachableTactic false
namespace GoldbergRevisited
open Set MeasureTheory
open scoped Pointwise

section XFam

variable (a b L d : ℝ)

def xTet0 : Set Space := convexHull ℝ {!₂[-L, -L, -L], !₂[-L + 1, -L - 1, -L], !₂[a + b - L - d, -a - L - d, -b - L - d], !₂[L, L, L]}
def xTet1 : Set Space := convexHull ℝ {!₂[-L + 1, -L - 1, -L], !₂[a + b - L - d, -a - L - d, -b - L - d], !₂[L, L, L], !₂[L + 1, L - 1, L]}
def xTet2 : Set Space := convexHull ℝ {!₂[a + b - L - d, -a - L - d, -b - L - d], !₂[L, L, L], !₂[L + 1, L - 1, L], !₂[a + b + L + d, -a + L + d, -b + L + d]}
def xTet3 : Set Space := convexHull ℝ {!₂[-L + 1, -L - 1, -L], !₂[-L + 1, -L, -L - 1], !₂[a + b - L - d, -a - L - d, -b - L - d], !₂[L + 1, L - 1, L]}
def xTet4 : Set Space := convexHull ℝ {!₂[-L + 1, -L, -L - 1], !₂[a + b - L - d, -a - L - d, -b - L - d], !₂[L + 1, L - 1, L], !₂[L + 1, L, L - 1]}
def xTet5 : Set Space := convexHull ℝ {!₂[a + b - L - d, -a - L - d, -b - L - d], !₂[L + 1, L - 1, L], !₂[L + 1, L, L - 1], !₂[a + b + L + d, -a + L + d, -b + L + d]}
def xTet6 : Set Space := convexHull ℝ {!₂[-L + 1, -L, -L - 1], !₂[-L, -L, -L], !₂[a + b - L - d, -a - L - d, -b - L - d], !₂[L + 1, L, L - 1]}
def xTet7 : Set Space := convexHull ℝ {!₂[-L, -L, -L], !₂[a + b - L - d, -a - L - d, -b - L - d], !₂[L + 1, L, L - 1], !₂[L, L, L]}
def xTet8 : Set Space := convexHull ℝ {!₂[a + b - L - d, -a - L - d, -b - L - d], !₂[L + 1, L, L - 1], !₂[L, L, L], !₂[a + b + L + d, -a + L + d, -b + L + d]}
def xTet9 : Set Space := convexHull ℝ {!₂[-L, -L, -L], !₂[-L + 1, -L - 1, -L], !₂[a - L + d, -a - b - L + d, b - L + d], !₂[L, L, L]}
def xTet10 : Set Space := convexHull ℝ {!₂[-L + 1, -L - 1, -L], !₂[a - L + d, -a - b - L + d, b - L + d], !₂[L, L, L], !₂[L + 1, L - 1, L]}
def xTet11 : Set Space := convexHull ℝ {!₂[a - L + d, -a - b - L + d, b - L + d], !₂[L, L, L], !₂[L + 1, L - 1, L], !₂[a + L - d, -a - b + L - d, b + L - d]}
def xTet12 : Set Space := convexHull ℝ {!₂[-L + 1, -L - 1, -L], !₂[-L + 1, -L, -L - 1], !₂[-a - b - L + d + 2, b - L + d - 1, a - L + d - 1], !₂[L + 1, L - 1, L]}
def xTet13 : Set Space := convexHull ℝ {!₂[-L + 1, -L, -L - 1], !₂[-a - b - L + d + 2, b - L + d - 1, a - L + d - 1], !₂[L + 1, L - 1, L], !₂[L + 1, L, L - 1]}
def xTet14 : Set Space := convexHull ℝ {!₂[-a - b - L + d + 2, b - L + d - 1, a - L + d - 1], !₂[L + 1, L - 1, L], !₂[L + 1, L, L - 1], !₂[-a - b + L - d + 2, b + L - d - 1, a + L - d - 1]}
def xTet15 : Set Space := convexHull ℝ {!₂[-L + 1, -L, -L - 1], !₂[-L, -L, -L], !₂[b - L + d, a - L + d, -a - b - L + d], !₂[L + 1, L, L - 1]}
def xTet16 : Set Space := convexHull ℝ {!₂[-L, -L, -L], !₂[b - L + d, a - L + d, -a - b - L + d], !₂[L + 1, L, L - 1], !₂[L, L, L]}
def xTet17 : Set Space := convexHull ℝ {!₂[b - L + d, a - L + d, -a - b - L + d], !₂[L + 1, L, L - 1], !₂[L, L, L], !₂[b + L - d, a + L - d, -a - b + L - d]}

variable {a b L d}

theorem xTet0_vol (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) : ENNReal.ofReal (b * L) ≤ volume (xTet0 a b L d) := tet_vol (by
  rw [sub6_mk3, sub6_mk3, sub6_mk3, rdet6_mk3, abs_of_nonneg (by linarith [mul_pos hb hL])]; ring)
theorem xTet0_sub : xTet0 a b L d ⊆ cellX a b L d := by
  unfold xTet0 cellX; apply convexHull_min _ (convex_convexHull ℝ _)
  intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv
  rcases hv with rfl | rfl | rfl | rfl <;> exact subset_convexHull ℝ _ (by simp [xPts])

theorem xTet1_vol (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) : ENNReal.ofReal (b * L) ≤ volume (xTet1 a b L d) := tet_vol (by
  rw [sub6_mk3, sub6_mk3, sub6_mk3, rdet6_mk3, abs_of_nonneg (by linarith [mul_pos hb hL])]; ring)
theorem xTet1_sub : xTet1 a b L d ⊆ cellX a b L d := by
  unfold xTet1 cellX; apply convexHull_min _ (convex_convexHull ℝ _)
  intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv
  rcases hv with rfl | rfl | rfl | rfl <;> exact subset_convexHull ℝ _ (by simp [xPts])

theorem xTet2_vol (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) : ENNReal.ofReal (b * L + b * d) ≤ volume (xTet2 a b L d) := tet_vol (by
  rw [sub6_mk3, sub6_mk3, sub6_mk3, rdet6_mk3, abs_of_nonneg (by linarith [mul_nonneg hb.le hd, mul_pos hb hL])]; ring)
theorem xTet2_sub : xTet2 a b L d ⊆ cellX a b L d := by
  unfold xTet2 cellX; apply convexHull_min _ (convex_convexHull ℝ _)
  intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv
  rcases hv with rfl | rfl | rfl | rfl <;> exact subset_convexHull ℝ _ (by simp [xPts])

theorem xTet3_vol (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) : ENNReal.ofReal (-a * L - b * L + L) ≤ volume (xTet3 a b L d) := tet_vol (by
  rw [sub6_mk3, sub6_mk3, sub6_mk3, rdet6_mk3, abs_of_nonneg (by linarith [mul_pos hc hL])]; ring)
theorem xTet3_sub : xTet3 a b L d ⊆ cellX a b L d := by
  unfold xTet3 cellX; apply convexHull_min _ (convex_convexHull ℝ _)
  intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv
  rcases hv with rfl | rfl | rfl | rfl <;> exact subset_convexHull ℝ _ (by simp [xPts])

theorem xTet4_vol (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) : ENNReal.ofReal (-a * L - b * L + L) ≤ volume (xTet4 a b L d) := tet_vol (by
  rw [sub6_mk3, sub6_mk3, sub6_mk3, rdet6_mk3, abs_of_nonneg (by linarith [mul_pos hc hL])]; ring)
theorem xTet4_sub : xTet4 a b L d ⊆ cellX a b L d := by
  unfold xTet4 cellX; apply convexHull_min _ (convex_convexHull ℝ _)
  intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv
  rcases hv with rfl | rfl | rfl | rfl <;> exact subset_convexHull ℝ _ (by simp [xPts])

theorem xTet5_vol (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) : ENNReal.ofReal (-a * L - a * d - b * L - b * d + L + d) ≤ volume (xTet5 a b L d) := tet_vol (by
  rw [sub6_mk3, sub6_mk3, sub6_mk3, rdet6_mk3, abs_of_nonneg (by linarith [mul_nonneg hc.le hd, mul_pos hc hL])]; ring)
theorem xTet5_sub : xTet5 a b L d ⊆ cellX a b L d := by
  unfold xTet5 cellX; apply convexHull_min _ (convex_convexHull ℝ _)
  intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv
  rcases hv with rfl | rfl | rfl | rfl <;> exact subset_convexHull ℝ _ (by simp [xPts])

theorem xTet6_vol (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) : ENNReal.ofReal (a * L) ≤ volume (xTet6 a b L d) := tet_vol (by
  rw [sub6_mk3, sub6_mk3, sub6_mk3, rdet6_mk3, abs_of_nonneg (by linarith [mul_pos ha hL])]; ring)
theorem xTet6_sub : xTet6 a b L d ⊆ cellX a b L d := by
  unfold xTet6 cellX; apply convexHull_min _ (convex_convexHull ℝ _)
  intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv
  rcases hv with rfl | rfl | rfl | rfl <;> exact subset_convexHull ℝ _ (by simp [xPts])

theorem xTet7_vol (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) : ENNReal.ofReal (a * L) ≤ volume (xTet7 a b L d) := tet_vol (by
  rw [sub6_mk3, sub6_mk3, sub6_mk3, rdet6_mk3, abs_of_nonneg (by linarith [mul_pos ha hL])]; ring)
theorem xTet7_sub : xTet7 a b L d ⊆ cellX a b L d := by
  unfold xTet7 cellX; apply convexHull_min _ (convex_convexHull ℝ _)
  intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv
  rcases hv with rfl | rfl | rfl | rfl <;> exact subset_convexHull ℝ _ (by simp [xPts])

theorem xTet8_vol (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) : ENNReal.ofReal (a * L + a * d) ≤ volume (xTet8 a b L d) := tet_vol (by
  rw [sub6_mk3, sub6_mk3, sub6_mk3, rdet6_mk3, abs_of_nonneg (by linarith [mul_nonneg ha.le hd, mul_pos ha hL])]; ring)
theorem xTet8_sub : xTet8 a b L d ⊆ cellX a b L d := by
  unfold xTet8 cellX; apply convexHull_min _ (convex_convexHull ℝ _)
  intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv
  rcases hv with rfl | rfl | rfl | rfl <;> exact subset_convexHull ℝ _ (by simp [xPts])

theorem xTet9_vol (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) : ENNReal.ofReal (b * L) ≤ volume (xTet9 a b L d) := tet_vol (by
  rw [sub6_mk3, sub6_mk3, sub6_mk3, rdet6_mk3, abs_of_nonpos (by linarith [mul_pos hb hL])]; ring)
theorem xTet9_sub : xTet9 a b L d ⊆ cellX a b L d := by
  unfold xTet9 cellX; apply convexHull_min _ (convex_convexHull ℝ _)
  intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv
  rcases hv with rfl | rfl | rfl | rfl <;> exact subset_convexHull ℝ _ (by simp [xPts])

theorem xTet10_vol (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) : ENNReal.ofReal (b * L) ≤ volume (xTet10 a b L d) := tet_vol (by
  rw [sub6_mk3, sub6_mk3, sub6_mk3, rdet6_mk3, abs_of_nonpos (by linarith [mul_pos hb hL])]; ring)
theorem xTet10_sub : xTet10 a b L d ⊆ cellX a b L d := by
  unfold xTet10 cellX; apply convexHull_min _ (convex_convexHull ℝ _)
  intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv
  rcases hv with rfl | rfl | rfl | rfl <;> exact subset_convexHull ℝ _ (by simp [xPts])

theorem xTet11_vol (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) : ENNReal.ofReal (b * L - b * d) ≤ volume (xTet11 a b L d) := tet_vol (by
  rw [sub6_mk3, sub6_mk3, sub6_mk3, rdet6_mk3, abs_of_nonpos (by linarith [mul_nonneg hb.le he])]; ring)
theorem xTet11_sub : xTet11 a b L d ⊆ cellX a b L d := by
  unfold xTet11 cellX; apply convexHull_min _ (convex_convexHull ℝ _)
  intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv
  rcases hv with rfl | rfl | rfl | rfl <;> exact subset_convexHull ℝ _ (by simp [xPts])

theorem xTet12_vol (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) : ENNReal.ofReal (-a * L - b * L + L) ≤ volume (xTet12 a b L d) := tet_vol (by
  rw [sub6_mk3, sub6_mk3, sub6_mk3, rdet6_mk3, abs_of_nonpos (by linarith [mul_pos hc hL])]; ring)
theorem xTet12_sub : xTet12 a b L d ⊆ cellX a b L d := by
  unfold xTet12 cellX; apply convexHull_min _ (convex_convexHull ℝ _)
  intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv
  rcases hv with rfl | rfl | rfl | rfl <;> exact subset_convexHull ℝ _ (by simp [xPts])

theorem xTet13_vol (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) : ENNReal.ofReal (-a * L - b * L + L) ≤ volume (xTet13 a b L d) := tet_vol (by
  rw [sub6_mk3, sub6_mk3, sub6_mk3, rdet6_mk3, abs_of_nonpos (by linarith [mul_pos hc hL])]; ring)
theorem xTet13_sub : xTet13 a b L d ⊆ cellX a b L d := by
  unfold xTet13 cellX; apply convexHull_min _ (convex_convexHull ℝ _)
  intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv
  rcases hv with rfl | rfl | rfl | rfl <;> exact subset_convexHull ℝ _ (by simp [xPts])

theorem xTet14_vol (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) : ENNReal.ofReal (-a * L + a * d - b * L + b * d + L - d) ≤ volume (xTet14 a b L d) := tet_vol (by
  rw [sub6_mk3, sub6_mk3, sub6_mk3, rdet6_mk3, abs_of_nonpos (by linarith [mul_nonneg hc.le he])]; ring)
theorem xTet14_sub : xTet14 a b L d ⊆ cellX a b L d := by
  unfold xTet14 cellX; apply convexHull_min _ (convex_convexHull ℝ _)
  intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv
  rcases hv with rfl | rfl | rfl | rfl <;> exact subset_convexHull ℝ _ (by simp [xPts])

theorem xTet15_vol (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) : ENNReal.ofReal (a * L) ≤ volume (xTet15 a b L d) := tet_vol (by
  rw [sub6_mk3, sub6_mk3, sub6_mk3, rdet6_mk3, abs_of_nonpos (by linarith [mul_pos ha hL])]; ring)
theorem xTet15_sub : xTet15 a b L d ⊆ cellX a b L d := by
  unfold xTet15 cellX; apply convexHull_min _ (convex_convexHull ℝ _)
  intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv
  rcases hv with rfl | rfl | rfl | rfl <;> exact subset_convexHull ℝ _ (by simp [xPts])

theorem xTet16_vol (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) : ENNReal.ofReal (a * L) ≤ volume (xTet16 a b L d) := tet_vol (by
  rw [sub6_mk3, sub6_mk3, sub6_mk3, rdet6_mk3, abs_of_nonpos (by linarith [mul_pos ha hL])]; ring)
theorem xTet16_sub : xTet16 a b L d ⊆ cellX a b L d := by
  unfold xTet16 cellX; apply convexHull_min _ (convex_convexHull ℝ _)
  intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv
  rcases hv with rfl | rfl | rfl | rfl <;> exact subset_convexHull ℝ _ (by simp [xPts])

theorem xTet17_vol (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) : ENNReal.ofReal (a * L - a * d) ≤ volume (xTet17 a b L d) := tet_vol (by
  rw [sub6_mk3, sub6_mk3, sub6_mk3, rdet6_mk3, abs_of_nonpos (by linarith [mul_nonneg ha.le he])]; ring)
theorem xTet17_sub : xTet17 a b L d ⊆ cellX a b L d := by
  unfold xTet17 cellX; apply convexHull_min _ (convex_convexHull ℝ _)
  intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv
  rcases hv with rfl | rfl | rfl | rfl <;> exact subset_convexHull ℝ _ (by simp [xPts])

theorem xts_0_1 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) : volume (xTet0 a b L d ∩ xTet1 a b L d) = 0 := by
  unfold xTet0 xTet1
  refine sep_null !₂[-2 * a * L + 2 * b * L + b + 2 * L + d, -2 * a * L - 4 * b * L + b + 2 * L + d, 4 * a * L + 2 * b * L + b - 4 * L - 2 * d] (ne_zero_of_coord 0 (ne_of_gt (by simp <;> linarith [mul_pos hb hL, mul_pos hc hL]))) (3 * b * L) ?_ ?_ <;>
    (intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [x_inner])
  · linarith [mul_pos hb hL]
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith [mul_pos hb hL]

theorem xts_0_2 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) : volume (xTet0 a b L d ∩ xTet2 a b L d) = 0 := by
  unfold xTet0 xTet2
  refine sep_null !₂[b + 2 * L + d, b + 2 * L + d, b - 4 * L - 2 * d] (ne_zero_of_coord 0 (ne_of_gt (by simp <;> linarith))) (3 * b * L) ?_ ?_ <;>
    (intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [x_inner])
  · linarith [mul_pos hb hL]
  · linarith [mul_pos hb hL]
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith [mul_nonneg hb.le hd, mul_pos hb hL]

theorem xts_1_2 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) : volume (xTet1 a b L d ∩ xTet2 a b L d) = 0 := by
  unfold xTet1 xTet2
  refine sep_null !₂[b + 2 * L + d, b + 2 * L + d, b - 4 * L - 2 * d] (ne_zero_of_coord 0 (ne_of_gt (by simp <;> linarith))) (3 * b * L) ?_ ?_ <;>
    (intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [x_inner])
  · linarith [mul_pos hb hL]
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith [mul_nonneg hb.le hd, mul_pos hb hL]

theorem xts_0_3 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) : volume (xTet0 a b L d ∩ xTet3 a b L d) = 0 := by
  unfold xTet0 xTet3
  refine sep_null !₂[-a + b + 1, -a - 2 * b + 1, 2 * a + b - 2] (ne_zero_of_coord 0 (ne_of_gt (by simp <;> linarith))) (3 * b) ?_ ?_ <;>
    (intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [x_inner])
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith

theorem xts_1_3 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) : volume (xTet1 a b L d ∩ xTet3 a b L d) = 0 := by
  unfold xTet1 xTet3
  refine sep_null !₂[-a + b + 1, -a - 2 * b + 1, 2 * a + b - 2] (ne_zero_of_coord 0 (ne_of_gt (by simp <;> linarith))) (3 * b) ?_ ?_ <;>
    (intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [x_inner])
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith

theorem xts_2_3 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) : volume (xTet2 a b L d ∩ xTet3 a b L d) = 0 := by
  unfold xTet2 xTet3
  refine sep_null !₂[-a + b + 1, -a - 2 * b + 1, 2 * a + b - 2] (ne_zero_of_coord 0 (ne_of_gt (by simp <;> linarith))) (3 * b) ?_ ?_ <;>
    (intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [x_inner])
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith

theorem xts_0_4 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) : volume (xTet0 a b L d ∩ xTet4 a b L d) = 0 := by
  unfold xTet0 xTet4
  refine sep_null !₂[-a + b + 1, -a - 2 * b + 1, 2 * a + b - 2] (ne_zero_of_coord 0 (ne_of_gt (by simp <;> linarith))) (3 * b) ?_ ?_ <;>
    (intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [x_inner])
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith

theorem xts_1_4 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) : volume (xTet1 a b L d ∩ xTet4 a b L d) = 0 := by
  unfold xTet1 xTet4
  refine sep_null !₂[-a + b + 1, -a - 2 * b + 1, 2 * a + b - 2] (ne_zero_of_coord 0 (ne_of_gt (by simp <;> linarith))) (3 * b) ?_ ?_ <;>
    (intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [x_inner])
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith

theorem xts_2_4 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) : volume (xTet2 a b L d ∩ xTet4 a b L d) = 0 := by
  unfold xTet2 xTet4
  refine sep_null !₂[-a + b + 1, -a - 2 * b + 1, 2 * a + b - 2] (ne_zero_of_coord 0 (ne_of_gt (by simp <;> linarith))) (3 * b) ?_ ?_ <;>
    (intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [x_inner])
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith

theorem xts_3_4 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) : volume (xTet3 a b L d ∩ xTet4 a b L d) = 0 := by
  unfold xTet3 xTet4
  refine sep_null !₂[-2 * a * L - a + 2 * b * L - b - 2 * L - 2 * d + 1, -2 * a * L - a - 4 * b * L - b + 4 * L + d + 1, 4 * a * L - a + 2 * b * L - b - 2 * L + d + 1] (ne_zero_of_coord 1 (ne_of_gt (by simp <;> linarith [mul_pos ha hL, mul_pos hc hL]))) (-3 * a * L + 3 * b * L - 3 * L - 3 * d) ?_ ?_ <;>
    (intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [x_inner])
  · linarith [mul_pos hc hL]
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith [mul_pos hc hL]

theorem xts_0_5 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) : volume (xTet0 a b L d ∩ xTet5 a b L d) = 0 := by
  unfold xTet0 xTet5
  refine sep_null !₂[-a + b + 1, -a - 2 * b + 1, 2 * a + b - 2] (ne_zero_of_coord 0 (ne_of_gt (by simp <;> linarith))) (3 * b) ?_ ?_ <;>
    (intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [x_inner])
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith

theorem xts_1_5 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) : volume (xTet1 a b L d ∩ xTet5 a b L d) = 0 := by
  unfold xTet1 xTet5
  refine sep_null !₂[-a + b + 1, -a - 2 * b + 1, 2 * a + b - 2] (ne_zero_of_coord 0 (ne_of_gt (by simp <;> linarith))) (3 * b) ?_ ?_ <;>
    (intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [x_inner])
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith

theorem xts_2_5 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) : volume (xTet2 a b L d ∩ xTet5 a b L d) = 0 := by
  unfold xTet2 xTet5
  refine sep_null !₂[-a + b + 1, -a - 2 * b + 1, 2 * a + b - 2] (ne_zero_of_coord 0 (ne_of_gt (by simp <;> linarith))) (3 * b) ?_ ?_ <;>
    (intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [x_inner])
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith

theorem xts_3_5 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) : volume (xTet3 a b L d ∩ xTet5 a b L d) = 0 := by
  unfold xTet3 xTet5
  refine sep_null !₂[-a - b - 4 * L - 2 * d + 1, -a - b + 2 * L + d + 1, -a - b + 2 * L + d + 1] (ne_zero_of_coord 1 (ne_of_gt (by simp <;> linarith))) (-3 * a * L - 3 * b * L - 3 * L - 3 * d) ?_ ?_ <;>
    (intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [x_inner])
  · linarith [mul_pos hc hL]
  · linarith [mul_pos hc hL]
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith [mul_nonneg hc.le hd, mul_pos hc hL]

theorem xts_4_5 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) : volume (xTet4 a b L d ∩ xTet5 a b L d) = 0 := by
  unfold xTet4 xTet5
  refine sep_null !₂[-a - b - 4 * L - 2 * d + 1, -a - b + 2 * L + d + 1, -a - b + 2 * L + d + 1] (ne_zero_of_coord 1 (ne_of_gt (by simp <;> linarith))) (-3 * a * L - 3 * b * L - 3 * L - 3 * d) ?_ ?_ <;>
    (intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [x_inner])
  · linarith [mul_pos hc hL]
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith [mul_nonneg hc.le hd, mul_pos hc hL]

theorem xts_0_6 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) : volume (xTet0 a b L d ∩ xTet6 a b L d) = 0 := by
  unfold xTet0 xTet6
  refine sep_null !₂[a - b, a + 2 * b, -2 * a - b] (ne_zero_of_coord 1 (ne_of_gt (by simp <;> linarith))) (0) ?_ ?_ <;>
    (intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [x_inner])
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith

theorem xts_1_6 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) : volume (xTet1 a b L d ∩ xTet6 a b L d) = 0 := by
  unfold xTet1 xTet6
  refine sep_null !₂[a - b, a + 2 * b, -2 * a - b] (ne_zero_of_coord 1 (ne_of_gt (by simp <;> linarith))) (0) ?_ ?_ <;>
    (intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [x_inner])
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith

theorem xts_2_6 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) : volume (xTet2 a b L d ∩ xTet6 a b L d) = 0 := by
  unfold xTet2 xTet6
  refine sep_null !₂[a - b, a + 2 * b, -2 * a - b] (ne_zero_of_coord 1 (ne_of_gt (by simp <;> linarith))) (0) ?_ ?_ <;>
    (intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [x_inner])
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith

theorem xts_3_6 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) : volume (xTet3 a b L d ∩ xTet6 a b L d) = 0 := by
  unfold xTet3 xTet6
  refine sep_null !₂[-a + b - 1, -a - 2 * b + 2, 2 * a + b - 1] (ne_zero_of_coord 0 (ne_of_lt (by simp <;> linarith))) (-3 * a) ?_ ?_ <;>
    (intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [x_inner])
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith

theorem xts_4_6 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) : volume (xTet4 a b L d ∩ xTet6 a b L d) = 0 := by
  unfold xTet4 xTet6
  refine sep_null !₂[-a + b - 1, -a - 2 * b + 2, 2 * a + b - 1] (ne_zero_of_coord 0 (ne_of_lt (by simp <;> linarith))) (-3 * a) ?_ ?_ <;>
    (intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [x_inner])
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith

theorem xts_5_6 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) : volume (xTet5 a b L d ∩ xTet6 a b L d) = 0 := by
  unfold xTet5 xTet6
  refine sep_null !₂[-a + b - 1, -a - 2 * b + 2, 2 * a + b - 1] (ne_zero_of_coord 0 (ne_of_lt (by simp <;> linarith))) (-3 * a) ?_ ?_ <;>
    (intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [x_inner])
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith

theorem xts_0_7 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) : volume (xTet0 a b L d ∩ xTet7 a b L d) = 0 := by
  unfold xTet0 xTet7
  refine sep_null !₂[a - b, a + 2 * b, -2 * a - b] (ne_zero_of_coord 1 (ne_of_gt (by simp <;> linarith))) (0) ?_ ?_ <;>
    (intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [x_inner])
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith

theorem xts_1_7 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) : volume (xTet1 a b L d ∩ xTet7 a b L d) = 0 := by
  unfold xTet1 xTet7
  refine sep_null !₂[a - b, a + 2 * b, -2 * a - b] (ne_zero_of_coord 1 (ne_of_gt (by simp <;> linarith))) (0) ?_ ?_ <;>
    (intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [x_inner])
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith

theorem xts_2_7 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) : volume (xTet2 a b L d ∩ xTet7 a b L d) = 0 := by
  unfold xTet2 xTet7
  refine sep_null !₂[a - b, a + 2 * b, -2 * a - b] (ne_zero_of_coord 1 (ne_of_gt (by simp <;> linarith))) (0) ?_ ?_ <;>
    (intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [x_inner])
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith

theorem xts_3_7 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) : volume (xTet3 a b L d ∩ xTet7 a b L d) = 0 := by
  unfold xTet3 xTet7
  refine sep_null !₂[-a + b - 1, -a - 2 * b + 2, 2 * a + b - 1] (ne_zero_of_coord 0 (ne_of_lt (by simp <;> linarith))) (-3 * a) ?_ ?_ <;>
    (intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [x_inner])
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith

theorem xts_4_7 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) : volume (xTet4 a b L d ∩ xTet7 a b L d) = 0 := by
  unfold xTet4 xTet7
  refine sep_null !₂[-a + b - 1, -a - 2 * b + 2, 2 * a + b - 1] (ne_zero_of_coord 0 (ne_of_lt (by simp <;> linarith))) (-3 * a) ?_ ?_ <;>
    (intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [x_inner])
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith

theorem xts_5_7 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) : volume (xTet5 a b L d ∩ xTet7 a b L d) = 0 := by
  unfold xTet5 xTet7
  refine sep_null !₂[-a + b - 1, -a - 2 * b + 2, 2 * a + b - 1] (ne_zero_of_coord 0 (ne_of_lt (by simp <;> linarith))) (-3 * a) ?_ ?_ <;>
    (intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [x_inner])
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith

theorem xts_6_7 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) : volume (xTet6 a b L d ∩ xTet7 a b L d) = 0 := by
  unfold xTet6 xTet7
  refine sep_null !₂[-2 * a * L + a + 2 * b * L + d, -2 * a * L + a - 4 * b * L - 2 * d, 4 * a * L + a + 2 * b * L + d] (ne_zero_of_coord 2 (ne_of_gt (by simp <;> linarith [mul_pos ha hL, mul_pos hb hL]))) (-3 * a * L) ?_ ?_ <;>
    (intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [x_inner])
  · linarith [mul_pos ha hL]
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith [mul_pos ha hL]

theorem xts_0_8 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) : volume (xTet0 a b L d ∩ xTet8 a b L d) = 0 := by
  unfold xTet0 xTet8
  refine sep_null !₂[a - b, a + 2 * b, -2 * a - b] (ne_zero_of_coord 1 (ne_of_gt (by simp <;> linarith))) (0) ?_ ?_ <;>
    (intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [x_inner])
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith

theorem xts_1_8 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) : volume (xTet1 a b L d ∩ xTet8 a b L d) = 0 := by
  unfold xTet1 xTet8
  refine sep_null !₂[a - b, a + 2 * b, -2 * a - b] (ne_zero_of_coord 1 (ne_of_gt (by simp <;> linarith))) (0) ?_ ?_ <;>
    (intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [x_inner])
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith

theorem xts_2_8 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) : volume (xTet2 a b L d ∩ xTet8 a b L d) = 0 := by
  unfold xTet2 xTet8
  refine sep_null !₂[a - b, a + 2 * b, -2 * a - b] (ne_zero_of_coord 1 (ne_of_gt (by simp <;> linarith))) (0) ?_ ?_ <;>
    (intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [x_inner])
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith

theorem xts_3_8 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) : volume (xTet3 a b L d ∩ xTet8 a b L d) = 0 := by
  unfold xTet3 xTet8
  refine sep_null !₂[-a + b - 1, -a - 2 * b + 2, 2 * a + b - 1] (ne_zero_of_coord 0 (ne_of_lt (by simp <;> linarith))) (-3 * a) ?_ ?_ <;>
    (intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [x_inner])
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith

theorem xts_4_8 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) : volume (xTet4 a b L d ∩ xTet8 a b L d) = 0 := by
  unfold xTet4 xTet8
  refine sep_null !₂[-a + b - 1, -a - 2 * b + 2, 2 * a + b - 1] (ne_zero_of_coord 0 (ne_of_lt (by simp <;> linarith))) (-3 * a) ?_ ?_ <;>
    (intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [x_inner])
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith

theorem xts_5_8 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) : volume (xTet5 a b L d ∩ xTet8 a b L d) = 0 := by
  unfold xTet5 xTet8
  refine sep_null !₂[-a + b - 1, -a - 2 * b + 2, 2 * a + b - 1] (ne_zero_of_coord 0 (ne_of_lt (by simp <;> linarith))) (-3 * a) ?_ ?_ <;>
    (intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [x_inner])
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith

theorem xts_6_8 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) : volume (xTet6 a b L d ∩ xTet8 a b L d) = 0 := by
  unfold xTet6 xTet8
  refine sep_null !₂[a + 2 * L + d, a - 4 * L - 2 * d, a + 2 * L + d] (ne_zero_of_coord 0 (ne_of_gt (by simp <;> linarith))) (3 * a * L) ?_ ?_ <;>
    (intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [x_inner])
  · linarith [mul_pos ha hL]
  · linarith [mul_pos ha hL]
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith [mul_nonneg ha.le hd, mul_pos ha hL]

theorem xts_7_8 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) : volume (xTet7 a b L d ∩ xTet8 a b L d) = 0 := by
  unfold xTet7 xTet8
  refine sep_null !₂[a + 2 * L + d, a - 4 * L - 2 * d, a + 2 * L + d] (ne_zero_of_coord 0 (ne_of_gt (by simp <;> linarith))) (3 * a * L) ?_ ?_ <;>
    (intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [x_inner])
  · linarith [mul_pos ha hL]
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith [mul_nonneg ha.le hd, mul_pos ha hL]

theorem xts_0_9 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) : volume (xTet0 a b L d ∩ xTet9 a b L d) = 0 := by
  unfold xTet0 xTet9
  refine sep_null !₂[-1, -1, 2] (ne_zero_of_coord 0 (by simp <;> norm_num)) (0) ?_ ?_ <;>
    (intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [x_inner])
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith

theorem xts_1_9 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) : volume (xTet1 a b L d ∩ xTet9 a b L d) = 0 := by
  unfold xTet1 xTet9
  refine sep_null !₂[-1, -1, 2] (ne_zero_of_coord 0 (by simp <;> norm_num)) (0) ?_ ?_ <;>
    (intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [x_inner])
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith

theorem xts_2_9 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) : volume (xTet2 a b L d ∩ xTet9 a b L d) = 0 := by
  unfold xTet2 xTet9
  refine sep_null !₂[-1, -1, 2] (ne_zero_of_coord 0 (by simp <;> norm_num)) (0) ?_ ?_ <;>
    (intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [x_inner])
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith

theorem xts_3_9 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) : volume (xTet3 a b L d ∩ xTet9 a b L d) = 0 := by
  unfold xTet3 xTet9
  refine sep_null !₂[-1, -1, 2] (ne_zero_of_coord 0 (by simp <;> norm_num)) (0) ?_ ?_ <;>
    (intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [x_inner])
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith

theorem xts_4_9 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) : volume (xTet4 a b L d ∩ xTet9 a b L d) = 0 := by
  unfold xTet4 xTet9
  refine sep_null !₂[-1, -1, 2] (ne_zero_of_coord 0 (by simp <;> norm_num)) (0) ?_ ?_ <;>
    (intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [x_inner])
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith

theorem xts_5_9 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) : volume (xTet5 a b L d ∩ xTet9 a b L d) = 0 := by
  unfold xTet5 xTet9
  refine sep_null !₂[-1, -1, 2] (ne_zero_of_coord 0 (by simp <;> norm_num)) (0) ?_ ?_ <;>
    (intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [x_inner])
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith

theorem xts_6_9 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) : volume (xTet6 a b L d ∩ xTet9 a b L d) = 0 := by
  unfold xTet6 xTet9
  refine sep_null !₂[-1, -1, 2] (ne_zero_of_coord 0 (by simp <;> norm_num)) (0) ?_ ?_ <;>
    (intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [x_inner])
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith

theorem xts_7_9 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) : volume (xTet7 a b L d ∩ xTet9 a b L d) = 0 := by
  unfold xTet7 xTet9
  refine sep_null !₂[-1, -1, 2] (ne_zero_of_coord 0 (by simp <;> norm_num)) (0) ?_ ?_ <;>
    (intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [x_inner])
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith

theorem xts_8_9 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) : volume (xTet8 a b L d ∩ xTet9 a b L d) = 0 := by
  unfold xTet8 xTet9
  refine sep_null !₂[-1, -1, 2] (ne_zero_of_coord 0 (by simp <;> norm_num)) (0) ?_ ?_ <;>
    (intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [x_inner])
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith

theorem xts_0_10 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) : volume (xTet0 a b L d ∩ xTet10 a b L d) = 0 := by
  unfold xTet0 xTet10
  refine sep_null !₂[-1, -1, 2] (ne_zero_of_coord 0 (by simp <;> norm_num)) (0) ?_ ?_ <;>
    (intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [x_inner])
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith

theorem xts_1_10 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) : volume (xTet1 a b L d ∩ xTet10 a b L d) = 0 := by
  unfold xTet1 xTet10
  refine sep_null !₂[-1, -1, 2] (ne_zero_of_coord 0 (by simp <;> norm_num)) (0) ?_ ?_ <;>
    (intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [x_inner])
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith

theorem xts_2_10 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) : volume (xTet2 a b L d ∩ xTet10 a b L d) = 0 := by
  unfold xTet2 xTet10
  refine sep_null !₂[-1, -1, 2] (ne_zero_of_coord 0 (by simp <;> norm_num)) (0) ?_ ?_ <;>
    (intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [x_inner])
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith

theorem xts_3_10 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) : volume (xTet3 a b L d ∩ xTet10 a b L d) = 0 := by
  unfold xTet3 xTet10
  refine sep_null !₂[-1, -1, 2] (ne_zero_of_coord 0 (by simp <;> norm_num)) (0) ?_ ?_ <;>
    (intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [x_inner])
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith

theorem xts_4_10 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) : volume (xTet4 a b L d ∩ xTet10 a b L d) = 0 := by
  unfold xTet4 xTet10
  refine sep_null !₂[-1, -1, 2] (ne_zero_of_coord 0 (by simp <;> norm_num)) (0) ?_ ?_ <;>
    (intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [x_inner])
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith

theorem xts_5_10 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) : volume (xTet5 a b L d ∩ xTet10 a b L d) = 0 := by
  unfold xTet5 xTet10
  refine sep_null !₂[-1, -1, 2] (ne_zero_of_coord 0 (by simp <;> norm_num)) (0) ?_ ?_ <;>
    (intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [x_inner])
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith

theorem xts_6_10 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) : volume (xTet6 a b L d ∩ xTet10 a b L d) = 0 := by
  unfold xTet6 xTet10
  refine sep_null !₂[-1, -1, 2] (ne_zero_of_coord 0 (by simp <;> norm_num)) (0) ?_ ?_ <;>
    (intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [x_inner])
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith

theorem xts_7_10 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) : volume (xTet7 a b L d ∩ xTet10 a b L d) = 0 := by
  unfold xTet7 xTet10
  refine sep_null !₂[-1, -1, 2] (ne_zero_of_coord 0 (by simp <;> norm_num)) (0) ?_ ?_ <;>
    (intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [x_inner])
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith

theorem xts_8_10 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) : volume (xTet8 a b L d ∩ xTet10 a b L d) = 0 := by
  unfold xTet8 xTet10
  refine sep_null !₂[-1, -1, 2] (ne_zero_of_coord 0 (by simp <;> norm_num)) (0) ?_ ?_ <;>
    (intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [x_inner])
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith

theorem xts_9_10 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) : volume (xTet9 a b L d ∩ xTet10 a b L d) = 0 := by
  unfold xTet9 xTet10
  refine sep_null !₂[2 * a * L + 4 * b * L + b - 2 * L + d, 2 * a * L - 2 * b * L + b - 2 * L + d, -4 * a * L - 2 * b * L + b + 4 * L - 2 * d] (ne_zero_of_sum (ne_of_gt (by simp <;> linarith))) (3 * b * L) ?_ ?_ <;>
    (intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [x_inner])
  · linarith [mul_pos hb hL]
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith [mul_pos hb hL]

theorem xts_0_11 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) : volume (xTet0 a b L d ∩ xTet11 a b L d) = 0 := by
  unfold xTet0 xTet11
  refine sep_null !₂[-1, -1, 2] (ne_zero_of_coord 0 (by simp <;> norm_num)) (0) ?_ ?_ <;>
    (intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [x_inner])
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith

theorem xts_1_11 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) : volume (xTet1 a b L d ∩ xTet11 a b L d) = 0 := by
  unfold xTet1 xTet11
  refine sep_null !₂[-1, -1, 2] (ne_zero_of_coord 0 (by simp <;> norm_num)) (0) ?_ ?_ <;>
    (intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [x_inner])
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith

theorem xts_2_11 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) : volume (xTet2 a b L d ∩ xTet11 a b L d) = 0 := by
  unfold xTet2 xTet11
  refine sep_null !₂[-1, -1, 2] (ne_zero_of_coord 0 (by simp <;> norm_num)) (0) ?_ ?_ <;>
    (intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [x_inner])
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith

theorem xts_3_11 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) : volume (xTet3 a b L d ∩ xTet11 a b L d) = 0 := by
  unfold xTet3 xTet11
  refine sep_null !₂[-1, -1, 2] (ne_zero_of_coord 0 (by simp <;> norm_num)) (0) ?_ ?_ <;>
    (intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [x_inner])
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith

theorem xts_4_11 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) : volume (xTet4 a b L d ∩ xTet11 a b L d) = 0 := by
  unfold xTet4 xTet11
  refine sep_null !₂[-1, -1, 2] (ne_zero_of_coord 0 (by simp <;> norm_num)) (0) ?_ ?_ <;>
    (intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [x_inner])
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith

theorem xts_5_11 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) : volume (xTet5 a b L d ∩ xTet11 a b L d) = 0 := by
  unfold xTet5 xTet11
  refine sep_null !₂[-1, -1, 2] (ne_zero_of_coord 0 (by simp <;> norm_num)) (0) ?_ ?_ <;>
    (intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [x_inner])
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith

theorem xts_6_11 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) : volume (xTet6 a b L d ∩ xTet11 a b L d) = 0 := by
  unfold xTet6 xTet11
  refine sep_null !₂[-1, -1, 2] (ne_zero_of_coord 0 (by simp <;> norm_num)) (0) ?_ ?_ <;>
    (intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [x_inner])
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith

theorem xts_7_11 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) : volume (xTet7 a b L d ∩ xTet11 a b L d) = 0 := by
  unfold xTet7 xTet11
  refine sep_null !₂[-1, -1, 2] (ne_zero_of_coord 0 (by simp <;> norm_num)) (0) ?_ ?_ <;>
    (intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [x_inner])
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith

theorem xts_8_11 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) : volume (xTet8 a b L d ∩ xTet11 a b L d) = 0 := by
  unfold xTet8 xTet11
  refine sep_null !₂[-1, -1, 2] (ne_zero_of_coord 0 (by simp <;> norm_num)) (0) ?_ ?_ <;>
    (intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [x_inner])
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith

theorem xts_9_11 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) : volume (xTet9 a b L d ∩ xTet11 a b L d) = 0 := by
  unfold xTet9 xTet11
  refine sep_null !₂[b - 2 * L + d, b - 2 * L + d, b + 4 * L - 2 * d] (ne_zero_of_coord 2 (ne_of_gt (by simp <;> linarith))) (3 * b * L) ?_ ?_ <;>
    (intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [x_inner])
  · linarith [mul_pos hb hL]
  · linarith [mul_pos hb hL]
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith [mul_nonneg hb.le he]

theorem xts_10_11 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) : volume (xTet10 a b L d ∩ xTet11 a b L d) = 0 := by
  unfold xTet10 xTet11
  refine sep_null !₂[b - 2 * L + d, b - 2 * L + d, b + 4 * L - 2 * d] (ne_zero_of_coord 2 (ne_of_gt (by simp <;> linarith))) (3 * b * L) ?_ ?_ <;>
    (intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [x_inner])
  · linarith [mul_pos hb hL]
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith [mul_nonneg hb.le he]

theorem xts_0_12 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) : volume (xTet0 a b L d ∩ xTet12 a b L d) = 0 := by
  unfold xTet0 xTet12
  refine sep_null !₂[2, -1, -1] (ne_zero_of_coord 0 (by simp <;> norm_num)) (3) ?_ ?_ <;>
    (intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [x_inner])
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith

theorem xts_1_12 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) : volume (xTet1 a b L d ∩ xTet12 a b L d) = 0 := by
  unfold xTet1 xTet12
  refine sep_null !₂[2, -1, -1] (ne_zero_of_coord 0 (by simp <;> norm_num)) (3) ?_ ?_ <;>
    (intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [x_inner])
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith

theorem xts_2_12 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) : volume (xTet2 a b L d ∩ xTet12 a b L d) = 0 := by
  unfold xTet2 xTet12
  refine sep_null !₂[2, -1, -1] (ne_zero_of_coord 0 (by simp <;> norm_num)) (3) ?_ ?_ <;>
    (intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [x_inner])
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith

theorem xts_3_12 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) : volume (xTet3 a b L d ∩ xTet12 a b L d) = 0 := by
  unfold xTet3 xTet12
  refine sep_null !₂[2, -1, -1] (ne_zero_of_coord 0 (by simp <;> norm_num)) (3) ?_ ?_ <;>
    (intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [x_inner])
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith

theorem xts_4_12 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) : volume (xTet4 a b L d ∩ xTet12 a b L d) = 0 := by
  unfold xTet4 xTet12
  refine sep_null !₂[2, -1, -1] (ne_zero_of_coord 0 (by simp <;> norm_num)) (3) ?_ ?_ <;>
    (intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [x_inner])
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith

theorem xts_5_12 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) : volume (xTet5 a b L d ∩ xTet12 a b L d) = 0 := by
  unfold xTet5 xTet12
  refine sep_null !₂[2, -1, -1] (ne_zero_of_coord 0 (by simp <;> norm_num)) (3) ?_ ?_ <;>
    (intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [x_inner])
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith

theorem xts_6_12 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) : volume (xTet6 a b L d ∩ xTet12 a b L d) = 0 := by
  unfold xTet6 xTet12
  refine sep_null !₂[2, -1, -1] (ne_zero_of_coord 0 (by simp <;> norm_num)) (3) ?_ ?_ <;>
    (intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [x_inner])
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith

theorem xts_7_12 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) : volume (xTet7 a b L d ∩ xTet12 a b L d) = 0 := by
  unfold xTet7 xTet12
  refine sep_null !₂[2, -1, -1] (ne_zero_of_coord 0 (by simp <;> norm_num)) (3) ?_ ?_ <;>
    (intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [x_inner])
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith

theorem xts_8_12 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) : volume (xTet8 a b L d ∩ xTet12 a b L d) = 0 := by
  unfold xTet8 xTet12
  refine sep_null !₂[2, -1, -1] (ne_zero_of_coord 0 (by simp <;> norm_num)) (3) ?_ ?_ <;>
    (intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [x_inner])
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith

theorem xts_9_12 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) : volume (xTet9 a b L d ∩ xTet12 a b L d) = 0 := by
  unfold xTet9 xTet12
  refine sep_null !₂[1, 1, -2] (ne_zero_of_coord 0 (by simp <;> norm_num)) (0) ?_ ?_ <;>
    (intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [x_inner])
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith

theorem xts_10_12 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) : volume (xTet10 a b L d ∩ xTet12 a b L d) = 0 := by
  unfold xTet10 xTet12
  refine sep_null !₂[1, 1, -2] (ne_zero_of_coord 0 (by simp <;> norm_num)) (0) ?_ ?_ <;>
    (intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [x_inner])
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith

theorem xts_11_12 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) : volume (xTet11 a b L d ∩ xTet12 a b L d) = 0 := by
  unfold xTet11 xTet12
  refine sep_null !₂[1, 1, -2] (ne_zero_of_coord 0 (by simp <;> norm_num)) (0) ?_ ?_ <;>
    (intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [x_inner])
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith

theorem xts_0_13 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) : volume (xTet0 a b L d ∩ xTet13 a b L d) = 0 := by
  unfold xTet0 xTet13
  refine sep_null !₂[2, -1, -1] (ne_zero_of_coord 0 (by simp <;> norm_num)) (3) ?_ ?_ <;>
    (intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [x_inner])
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith

theorem xts_1_13 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) : volume (xTet1 a b L d ∩ xTet13 a b L d) = 0 := by
  unfold xTet1 xTet13
  refine sep_null !₂[2, -1, -1] (ne_zero_of_coord 0 (by simp <;> norm_num)) (3) ?_ ?_ <;>
    (intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [x_inner])
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith

theorem xts_2_13 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) : volume (xTet2 a b L d ∩ xTet13 a b L d) = 0 := by
  unfold xTet2 xTet13
  refine sep_null !₂[2, -1, -1] (ne_zero_of_coord 0 (by simp <;> norm_num)) (3) ?_ ?_ <;>
    (intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [x_inner])
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith

theorem xts_3_13 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) : volume (xTet3 a b L d ∩ xTet13 a b L d) = 0 := by
  unfold xTet3 xTet13
  refine sep_null !₂[2, -1, -1] (ne_zero_of_coord 0 (by simp <;> norm_num)) (3) ?_ ?_ <;>
    (intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [x_inner])
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith

theorem xts_4_13 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) : volume (xTet4 a b L d ∩ xTet13 a b L d) = 0 := by
  unfold xTet4 xTet13
  refine sep_null !₂[2, -1, -1] (ne_zero_of_coord 0 (by simp <;> norm_num)) (3) ?_ ?_ <;>
    (intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [x_inner])
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith

theorem xts_5_13 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) : volume (xTet5 a b L d ∩ xTet13 a b L d) = 0 := by
  unfold xTet5 xTet13
  refine sep_null !₂[2, -1, -1] (ne_zero_of_coord 0 (by simp <;> norm_num)) (3) ?_ ?_ <;>
    (intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [x_inner])
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith

theorem xts_6_13 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) : volume (xTet6 a b L d ∩ xTet13 a b L d) = 0 := by
  unfold xTet6 xTet13
  refine sep_null !₂[2, -1, -1] (ne_zero_of_coord 0 (by simp <;> norm_num)) (3) ?_ ?_ <;>
    (intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [x_inner])
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith

theorem xts_7_13 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) : volume (xTet7 a b L d ∩ xTet13 a b L d) = 0 := by
  unfold xTet7 xTet13
  refine sep_null !₂[2, -1, -1] (ne_zero_of_coord 0 (by simp <;> norm_num)) (3) ?_ ?_ <;>
    (intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [x_inner])
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith

theorem xts_8_13 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) : volume (xTet8 a b L d ∩ xTet13 a b L d) = 0 := by
  unfold xTet8 xTet13
  refine sep_null !₂[2, -1, -1] (ne_zero_of_coord 0 (by simp <;> norm_num)) (3) ?_ ?_ <;>
    (intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [x_inner])
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith

theorem xts_9_13 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) : volume (xTet9 a b L d ∩ xTet13 a b L d) = 0 := by
  unfold xTet9 xTet13
  refine sep_null !₂[1, 1, -2] (ne_zero_of_coord 0 (by simp <;> norm_num)) (0) ?_ ?_ <;>
    (intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [x_inner])
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith

theorem xts_10_13 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) : volume (xTet10 a b L d ∩ xTet13 a b L d) = 0 := by
  unfold xTet10 xTet13
  refine sep_null !₂[1, 1, -2] (ne_zero_of_coord 0 (by simp <;> norm_num)) (0) ?_ ?_ <;>
    (intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [x_inner])
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith

theorem xts_11_13 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) : volume (xTet11 a b L d ∩ xTet13 a b L d) = 0 := by
  unfold xTet11 xTet13
  refine sep_null !₂[1, 1, -2] (ne_zero_of_coord 0 (by simp <;> norm_num)) (0) ?_ ?_ <;>
    (intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [x_inner])
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith

theorem xts_12_13 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) : volume (xTet12 a b L d ∩ xTet13 a b L d) = 0 := by
  unfold xTet12 xTet13
  refine sep_null !₂[2 * a * L - a - 2 * b * L - b + 2 * L - 2 * d + 1, -4 * a * L - a - 2 * b * L - b + 2 * L + d + 1, 2 * a * L - a + 4 * b * L - b - 4 * L + d + 1] (ne_zero_of_sum (ne_of_gt (by simp <;> linarith))) (3 * a * L - 3 * b * L + 3 * L - 3 * d) ?_ ?_ <;>
    (intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [x_inner])
  · linarith [mul_pos hc hL]
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith [mul_pos hc hL]

theorem xts_0_14 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) : volume (xTet0 a b L d ∩ xTet14 a b L d) = 0 := by
  unfold xTet0 xTet14
  refine sep_null !₂[2, -1, -1] (ne_zero_of_coord 0 (by simp <;> norm_num)) (3) ?_ ?_ <;>
    (intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [x_inner])
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith

theorem xts_1_14 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) : volume (xTet1 a b L d ∩ xTet14 a b L d) = 0 := by
  unfold xTet1 xTet14
  refine sep_null !₂[2, -1, -1] (ne_zero_of_coord 0 (by simp <;> norm_num)) (3) ?_ ?_ <;>
    (intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [x_inner])
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith

theorem xts_2_14 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) : volume (xTet2 a b L d ∩ xTet14 a b L d) = 0 := by
  unfold xTet2 xTet14
  refine sep_null !₂[2, -1, -1] (ne_zero_of_coord 0 (by simp <;> norm_num)) (3) ?_ ?_ <;>
    (intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [x_inner])
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith

theorem xts_3_14 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) : volume (xTet3 a b L d ∩ xTet14 a b L d) = 0 := by
  unfold xTet3 xTet14
  refine sep_null !₂[2, -1, -1] (ne_zero_of_coord 0 (by simp <;> norm_num)) (3) ?_ ?_ <;>
    (intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [x_inner])
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith

theorem xts_4_14 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) : volume (xTet4 a b L d ∩ xTet14 a b L d) = 0 := by
  unfold xTet4 xTet14
  refine sep_null !₂[2, -1, -1] (ne_zero_of_coord 0 (by simp <;> norm_num)) (3) ?_ ?_ <;>
    (intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [x_inner])
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith

theorem xts_5_14 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) : volume (xTet5 a b L d ∩ xTet14 a b L d) = 0 := by
  unfold xTet5 xTet14
  refine sep_null !₂[2, -1, -1] (ne_zero_of_coord 0 (by simp <;> norm_num)) (3) ?_ ?_ <;>
    (intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [x_inner])
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith

theorem xts_6_14 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) : volume (xTet6 a b L d ∩ xTet14 a b L d) = 0 := by
  unfold xTet6 xTet14
  refine sep_null !₂[2, -1, -1] (ne_zero_of_coord 0 (by simp <;> norm_num)) (3) ?_ ?_ <;>
    (intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [x_inner])
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith

theorem xts_7_14 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) : volume (xTet7 a b L d ∩ xTet14 a b L d) = 0 := by
  unfold xTet7 xTet14
  refine sep_null !₂[2, -1, -1] (ne_zero_of_coord 0 (by simp <;> norm_num)) (3) ?_ ?_ <;>
    (intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [x_inner])
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith

theorem xts_8_14 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) : volume (xTet8 a b L d ∩ xTet14 a b L d) = 0 := by
  unfold xTet8 xTet14
  refine sep_null !₂[2, -1, -1] (ne_zero_of_coord 0 (by simp <;> norm_num)) (3) ?_ ?_ <;>
    (intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [x_inner])
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith

theorem xts_9_14 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) : volume (xTet9 a b L d ∩ xTet14 a b L d) = 0 := by
  unfold xTet9 xTet14
  refine sep_null !₂[1, 1, -2] (ne_zero_of_coord 0 (by simp <;> norm_num)) (0) ?_ ?_ <;>
    (intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [x_inner])
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith

theorem xts_10_14 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) : volume (xTet10 a b L d ∩ xTet14 a b L d) = 0 := by
  unfold xTet10 xTet14
  refine sep_null !₂[1, 1, -2] (ne_zero_of_coord 0 (by simp <;> norm_num)) (0) ?_ ?_ <;>
    (intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [x_inner])
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith

theorem xts_11_14 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) : volume (xTet11 a b L d ∩ xTet14 a b L d) = 0 := by
  unfold xTet11 xTet14
  refine sep_null !₂[1, 1, -2] (ne_zero_of_coord 0 (by simp <;> norm_num)) (0) ?_ ?_ <;>
    (intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [x_inner])
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith

theorem xts_12_14 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) : volume (xTet12 a b L d ∩ xTet14 a b L d) = 0 := by
  unfold xTet12 xTet14
  refine sep_null !₂[-a - b + 4 * L - 2 * d + 1, -a - b - 2 * L + d + 1, -a - b - 2 * L + d + 1] (ne_zero_of_coord 0 (ne_of_gt (by simp <;> linarith))) (-3 * a * L - 3 * b * L + 9 * L - 3 * d) ?_ ?_ <;>
    (intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [x_inner])
  · linarith [mul_pos hc hL]
  · linarith [mul_pos hc hL]
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith [mul_nonneg hc.le he]

theorem xts_13_14 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) : volume (xTet13 a b L d ∩ xTet14 a b L d) = 0 := by
  unfold xTet13 xTet14
  refine sep_null !₂[-a - b + 4 * L - 2 * d + 1, -a - b - 2 * L + d + 1, -a - b - 2 * L + d + 1] (ne_zero_of_coord 0 (ne_of_gt (by simp <;> linarith))) (-3 * a * L - 3 * b * L + 9 * L - 3 * d) ?_ ?_ <;>
    (intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [x_inner])
  · linarith [mul_pos hc hL]
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith [mul_nonneg hc.le he]

theorem xts_0_15 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) : volume (xTet0 a b L d ∩ xTet15 a b L d) = 0 := by
  unfold xTet0 xTet15
  refine sep_null !₂[-1, 2, -1] (ne_zero_of_coord 0 (by simp <;> norm_num)) (0) ?_ ?_ <;>
    (intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [x_inner])
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith

theorem xts_1_15 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) : volume (xTet1 a b L d ∩ xTet15 a b L d) = 0 := by
  unfold xTet1 xTet15
  refine sep_null !₂[-1, 2, -1] (ne_zero_of_coord 0 (by simp <;> norm_num)) (0) ?_ ?_ <;>
    (intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [x_inner])
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith

theorem xts_2_15 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) : volume (xTet2 a b L d ∩ xTet15 a b L d) = 0 := by
  unfold xTet2 xTet15
  refine sep_null !₂[-1, 2, -1] (ne_zero_of_coord 0 (by simp <;> norm_num)) (0) ?_ ?_ <;>
    (intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [x_inner])
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith

theorem xts_3_15 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) : volume (xTet3 a b L d ∩ xTet15 a b L d) = 0 := by
  unfold xTet3 xTet15
  refine sep_null !₂[-1, 2, -1] (ne_zero_of_coord 0 (by simp <;> norm_num)) (0) ?_ ?_ <;>
    (intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [x_inner])
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith

theorem xts_4_15 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) : volume (xTet4 a b L d ∩ xTet15 a b L d) = 0 := by
  unfold xTet4 xTet15
  refine sep_null !₂[-1, 2, -1] (ne_zero_of_coord 0 (by simp <;> norm_num)) (0) ?_ ?_ <;>
    (intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [x_inner])
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith

theorem xts_5_15 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) : volume (xTet5 a b L d ∩ xTet15 a b L d) = 0 := by
  unfold xTet5 xTet15
  refine sep_null !₂[-1, 2, -1] (ne_zero_of_coord 0 (by simp <;> norm_num)) (0) ?_ ?_ <;>
    (intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [x_inner])
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith

theorem xts_6_15 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) : volume (xTet6 a b L d ∩ xTet15 a b L d) = 0 := by
  unfold xTet6 xTet15
  refine sep_null !₂[-1, 2, -1] (ne_zero_of_coord 0 (by simp <;> norm_num)) (0) ?_ ?_ <;>
    (intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [x_inner])
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith

theorem xts_7_15 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) : volume (xTet7 a b L d ∩ xTet15 a b L d) = 0 := by
  unfold xTet7 xTet15
  refine sep_null !₂[-1, 2, -1] (ne_zero_of_coord 0 (by simp <;> norm_num)) (0) ?_ ?_ <;>
    (intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [x_inner])
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith

theorem xts_8_15 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) : volume (xTet8 a b L d ∩ xTet15 a b L d) = 0 := by
  unfold xTet8 xTet15
  refine sep_null !₂[-1, 2, -1] (ne_zero_of_coord 0 (by simp <;> norm_num)) (0) ?_ ?_ <;>
    (intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [x_inner])
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith

theorem xts_9_15 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) : volume (xTet9 a b L d ∩ xTet15 a b L d) = 0 := by
  unfold xTet9 xTet15
  refine sep_null !₂[1, 1, -2] (ne_zero_of_coord 0 (by simp <;> norm_num)) (0) ?_ ?_ <;>
    (intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [x_inner])
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith

theorem xts_10_15 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) : volume (xTet10 a b L d ∩ xTet15 a b L d) = 0 := by
  unfold xTet10 xTet15
  refine sep_null !₂[1, 1, -2] (ne_zero_of_coord 0 (by simp <;> norm_num)) (0) ?_ ?_ <;>
    (intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [x_inner])
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith

theorem xts_11_15 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) : volume (xTet11 a b L d ∩ xTet15 a b L d) = 0 := by
  unfold xTet11 xTet15
  refine sep_null !₂[1, 1, -2] (ne_zero_of_coord 0 (by simp <;> norm_num)) (0) ?_ ?_ <;>
    (intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [x_inner])
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith

theorem xts_12_15 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) : volume (xTet12 a b L d ∩ xTet15 a b L d) = 0 := by
  unfold xTet12 xTet15
  refine sep_null !₂[-2, 1, 1] (ne_zero_of_coord 0 (by simp <;> norm_num)) (-3) ?_ ?_ <;>
    (intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [x_inner])
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith

theorem xts_13_15 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) : volume (xTet13 a b L d ∩ xTet15 a b L d) = 0 := by
  unfold xTet13 xTet15
  refine sep_null !₂[-2, 1, 1] (ne_zero_of_coord 0 (by simp <;> norm_num)) (-3) ?_ ?_ <;>
    (intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [x_inner])
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith

theorem xts_14_15 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) : volume (xTet14 a b L d ∩ xTet15 a b L d) = 0 := by
  unfold xTet14 xTet15
  refine sep_null !₂[-2, 1, 1] (ne_zero_of_coord 0 (by simp <;> norm_num)) (-3) ?_ ?_ <;>
    (intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [x_inner])
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith

theorem xts_0_16 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) : volume (xTet0 a b L d ∩ xTet16 a b L d) = 0 := by
  unfold xTet0 xTet16
  refine sep_null !₂[-1, 2, -1] (ne_zero_of_coord 0 (by simp <;> norm_num)) (0) ?_ ?_ <;>
    (intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [x_inner])
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith

theorem xts_1_16 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) : volume (xTet1 a b L d ∩ xTet16 a b L d) = 0 := by
  unfold xTet1 xTet16
  refine sep_null !₂[-1, 2, -1] (ne_zero_of_coord 0 (by simp <;> norm_num)) (0) ?_ ?_ <;>
    (intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [x_inner])
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith

theorem xts_2_16 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) : volume (xTet2 a b L d ∩ xTet16 a b L d) = 0 := by
  unfold xTet2 xTet16
  refine sep_null !₂[-1, 2, -1] (ne_zero_of_coord 0 (by simp <;> norm_num)) (0) ?_ ?_ <;>
    (intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [x_inner])
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith

theorem xts_3_16 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) : volume (xTet3 a b L d ∩ xTet16 a b L d) = 0 := by
  unfold xTet3 xTet16
  refine sep_null !₂[-1, 2, -1] (ne_zero_of_coord 0 (by simp <;> norm_num)) (0) ?_ ?_ <;>
    (intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [x_inner])
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith

theorem xts_4_16 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) : volume (xTet4 a b L d ∩ xTet16 a b L d) = 0 := by
  unfold xTet4 xTet16
  refine sep_null !₂[-1, 2, -1] (ne_zero_of_coord 0 (by simp <;> norm_num)) (0) ?_ ?_ <;>
    (intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [x_inner])
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith

theorem xts_5_16 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) : volume (xTet5 a b L d ∩ xTet16 a b L d) = 0 := by
  unfold xTet5 xTet16
  refine sep_null !₂[-1, 2, -1] (ne_zero_of_coord 0 (by simp <;> norm_num)) (0) ?_ ?_ <;>
    (intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [x_inner])
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith

theorem xts_6_16 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) : volume (xTet6 a b L d ∩ xTet16 a b L d) = 0 := by
  unfold xTet6 xTet16
  refine sep_null !₂[-1, 2, -1] (ne_zero_of_coord 0 (by simp <;> norm_num)) (0) ?_ ?_ <;>
    (intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [x_inner])
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith

theorem xts_7_16 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) : volume (xTet7 a b L d ∩ xTet16 a b L d) = 0 := by
  unfold xTet7 xTet16
  refine sep_null !₂[-1, 2, -1] (ne_zero_of_coord 0 (by simp <;> norm_num)) (0) ?_ ?_ <;>
    (intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [x_inner])
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith

theorem xts_8_16 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) : volume (xTet8 a b L d ∩ xTet16 a b L d) = 0 := by
  unfold xTet8 xTet16
  refine sep_null !₂[-1, 2, -1] (ne_zero_of_coord 0 (by simp <;> norm_num)) (0) ?_ ?_ <;>
    (intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [x_inner])
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith

theorem xts_9_16 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) : volume (xTet9 a b L d ∩ xTet16 a b L d) = 0 := by
  unfold xTet9 xTet16
  refine sep_null !₂[1, 1, -2] (ne_zero_of_coord 0 (by simp <;> norm_num)) (0) ?_ ?_ <;>
    (intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [x_inner])
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith

theorem xts_10_16 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) : volume (xTet10 a b L d ∩ xTet16 a b L d) = 0 := by
  unfold xTet10 xTet16
  refine sep_null !₂[1, 1, -2] (ne_zero_of_coord 0 (by simp <;> norm_num)) (0) ?_ ?_ <;>
    (intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [x_inner])
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith

theorem xts_11_16 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) : volume (xTet11 a b L d ∩ xTet16 a b L d) = 0 := by
  unfold xTet11 xTet16
  refine sep_null !₂[1, 1, -2] (ne_zero_of_coord 0 (by simp <;> norm_num)) (0) ?_ ?_ <;>
    (intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [x_inner])
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith

theorem xts_12_16 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) : volume (xTet12 a b L d ∩ xTet16 a b L d) = 0 := by
  unfold xTet12 xTet16
  refine sep_null !₂[-2, 1, 1] (ne_zero_of_coord 0 (by simp <;> norm_num)) (-3) ?_ ?_ <;>
    (intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [x_inner])
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith

theorem xts_13_16 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) : volume (xTet13 a b L d ∩ xTet16 a b L d) = 0 := by
  unfold xTet13 xTet16
  refine sep_null !₂[-2, 1, 1] (ne_zero_of_coord 0 (by simp <;> norm_num)) (-3) ?_ ?_ <;>
    (intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [x_inner])
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith

theorem xts_14_16 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) : volume (xTet14 a b L d ∩ xTet16 a b L d) = 0 := by
  unfold xTet14 xTet16
  refine sep_null !₂[-2, 1, 1] (ne_zero_of_coord 0 (by simp <;> norm_num)) (-3) ?_ ?_ <;>
    (intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [x_inner])
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith

theorem xts_15_16 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) : volume (xTet15 a b L d ∩ xTet16 a b L d) = 0 := by
  unfold xTet15 xTet16
  refine sep_null !₂[-4 * a * L + a - 2 * b * L + d, 2 * a * L + a + 4 * b * L - 2 * d, 2 * a * L + a - 2 * b * L + d] (ne_zero_of_sum (ne_of_gt (by simp <;> linarith))) (-3 * a * L) ?_ ?_ <;>
    (intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [x_inner])
  · linarith [mul_pos ha hL]
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith [mul_pos ha hL]

theorem xts_0_17 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) : volume (xTet0 a b L d ∩ xTet17 a b L d) = 0 := by
  unfold xTet0 xTet17
  refine sep_null !₂[-1, 2, -1] (ne_zero_of_coord 0 (by simp <;> norm_num)) (0) ?_ ?_ <;>
    (intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [x_inner])
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith

theorem xts_1_17 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) : volume (xTet1 a b L d ∩ xTet17 a b L d) = 0 := by
  unfold xTet1 xTet17
  refine sep_null !₂[-1, 2, -1] (ne_zero_of_coord 0 (by simp <;> norm_num)) (0) ?_ ?_ <;>
    (intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [x_inner])
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith

theorem xts_2_17 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) : volume (xTet2 a b L d ∩ xTet17 a b L d) = 0 := by
  unfold xTet2 xTet17
  refine sep_null !₂[-1, 2, -1] (ne_zero_of_coord 0 (by simp <;> norm_num)) (0) ?_ ?_ <;>
    (intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [x_inner])
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith

theorem xts_3_17 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) : volume (xTet3 a b L d ∩ xTet17 a b L d) = 0 := by
  unfold xTet3 xTet17
  refine sep_null !₂[-1, 2, -1] (ne_zero_of_coord 0 (by simp <;> norm_num)) (0) ?_ ?_ <;>
    (intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [x_inner])
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith

theorem xts_4_17 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) : volume (xTet4 a b L d ∩ xTet17 a b L d) = 0 := by
  unfold xTet4 xTet17
  refine sep_null !₂[-1, 2, -1] (ne_zero_of_coord 0 (by simp <;> norm_num)) (0) ?_ ?_ <;>
    (intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [x_inner])
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith

theorem xts_5_17 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) : volume (xTet5 a b L d ∩ xTet17 a b L d) = 0 := by
  unfold xTet5 xTet17
  refine sep_null !₂[-1, 2, -1] (ne_zero_of_coord 0 (by simp <;> norm_num)) (0) ?_ ?_ <;>
    (intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [x_inner])
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith

theorem xts_6_17 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) : volume (xTet6 a b L d ∩ xTet17 a b L d) = 0 := by
  unfold xTet6 xTet17
  refine sep_null !₂[-1, 2, -1] (ne_zero_of_coord 0 (by simp <;> norm_num)) (0) ?_ ?_ <;>
    (intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [x_inner])
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith

theorem xts_7_17 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) : volume (xTet7 a b L d ∩ xTet17 a b L d) = 0 := by
  unfold xTet7 xTet17
  refine sep_null !₂[-1, 2, -1] (ne_zero_of_coord 0 (by simp <;> norm_num)) (0) ?_ ?_ <;>
    (intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [x_inner])
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith

theorem xts_8_17 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) : volume (xTet8 a b L d ∩ xTet17 a b L d) = 0 := by
  unfold xTet8 xTet17
  refine sep_null !₂[-1, 2, -1] (ne_zero_of_coord 0 (by simp <;> norm_num)) (0) ?_ ?_ <;>
    (intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [x_inner])
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith

theorem xts_9_17 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) : volume (xTet9 a b L d ∩ xTet17 a b L d) = 0 := by
  unfold xTet9 xTet17
  refine sep_null !₂[1, 1, -2] (ne_zero_of_coord 0 (by simp <;> norm_num)) (0) ?_ ?_ <;>
    (intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [x_inner])
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith

theorem xts_10_17 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) : volume (xTet10 a b L d ∩ xTet17 a b L d) = 0 := by
  unfold xTet10 xTet17
  refine sep_null !₂[1, 1, -2] (ne_zero_of_coord 0 (by simp <;> norm_num)) (0) ?_ ?_ <;>
    (intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [x_inner])
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith

theorem xts_11_17 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) : volume (xTet11 a b L d ∩ xTet17 a b L d) = 0 := by
  unfold xTet11 xTet17
  refine sep_null !₂[1, 1, -2] (ne_zero_of_coord 0 (by simp <;> norm_num)) (0) ?_ ?_ <;>
    (intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [x_inner])
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith

theorem xts_12_17 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) : volume (xTet12 a b L d ∩ xTet17 a b L d) = 0 := by
  unfold xTet12 xTet17
  refine sep_null !₂[-2, 1, 1] (ne_zero_of_coord 0 (by simp <;> norm_num)) (-3) ?_ ?_ <;>
    (intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [x_inner])
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith

theorem xts_13_17 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) : volume (xTet13 a b L d ∩ xTet17 a b L d) = 0 := by
  unfold xTet13 xTet17
  refine sep_null !₂[-2, 1, 1] (ne_zero_of_coord 0 (by simp <;> norm_num)) (-3) ?_ ?_ <;>
    (intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [x_inner])
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith

theorem xts_14_17 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) : volume (xTet14 a b L d ∩ xTet17 a b L d) = 0 := by
  unfold xTet14 xTet17
  refine sep_null !₂[-2, 1, 1] (ne_zero_of_coord 0 (by simp <;> norm_num)) (-3) ?_ ?_ <;>
    (intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [x_inner])
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith

theorem xts_15_17 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) : volume (xTet15 a b L d ∩ xTet17 a b L d) = 0 := by
  unfold xTet15 xTet17
  refine sep_null !₂[a - 2 * L + d, a + 4 * L - 2 * d, a - 2 * L + d] (ne_zero_of_coord 1 (ne_of_gt (by simp <;> linarith))) (3 * a * L) ?_ ?_ <;>
    (intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [x_inner])
  · linarith [mul_pos ha hL]
  · linarith [mul_pos ha hL]
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith [mul_nonneg ha.le he]

theorem xts_16_17 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) : volume (xTet16 a b L d ∩ xTet17 a b L d) = 0 := by
  unfold xTet16 xTet17
  refine sep_null !₂[a - 2 * L + d, a + 4 * L - 2 * d, a - 2 * L + d] (ne_zero_of_coord 1 (ne_of_gt (by simp <;> linarith))) (3 * a * L) ?_ ?_ <;>
    (intro v hv; simp only [mem_insert_iff, mem_singleton_iff] at hv; rcases hv with rfl | rfl | rfl | rfl <;> rw [x_inner])
  · linarith [mul_pos ha hL]
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith
  · linarith [mul_nonneg ha.le he]

set_option maxHeartbeats 4000000 in
/-- **the volume of the cell is at least `6 L`** (a sixth of the lattice cell) -/
theorem cellX_volume (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) : ENNReal.ofReal (6 * L) ≤ volume (cellX a b L d) := by
  have n1 : volume ((xTet0 a b L d) ∩ xTet1 a b L d) = 0 := xts_0_1 ha hb hc hd he hL
  have n2 : volume ((xTet0 a b L d ∪ xTet1 a b L d) ∩ xTet2 a b L d) = 0 := null_union (xts_0_2 ha hb hc hd he hL) (xts_1_2 ha hb hc hd he hL)
  have n3 : volume ((xTet0 a b L d ∪ xTet1 a b L d ∪ xTet2 a b L d) ∩ xTet3 a b L d) = 0 := null_union (null_union (xts_0_3 ha hb hc hd he hL) (xts_1_3 ha hb hc hd he hL)) (xts_2_3 ha hb hc hd he hL)
  have n4 : volume ((xTet0 a b L d ∪ xTet1 a b L d ∪ xTet2 a b L d ∪ xTet3 a b L d) ∩ xTet4 a b L d) = 0 := null_union (null_union (null_union (xts_0_4 ha hb hc hd he hL) (xts_1_4 ha hb hc hd he hL)) (xts_2_4 ha hb hc hd he hL)) (xts_3_4 ha hb hc hd he hL)
  have n5 : volume ((xTet0 a b L d ∪ xTet1 a b L d ∪ xTet2 a b L d ∪ xTet3 a b L d ∪ xTet4 a b L d) ∩ xTet5 a b L d) = 0 := null_union (null_union (null_union (null_union (xts_0_5 ha hb hc hd he hL) (xts_1_5 ha hb hc hd he hL)) (xts_2_5 ha hb hc hd he hL)) (xts_3_5 ha hb hc hd he hL)) (xts_4_5 ha hb hc hd he hL)
  have n6 : volume ((xTet0 a b L d ∪ xTet1 a b L d ∪ xTet2 a b L d ∪ xTet3 a b L d ∪ xTet4 a b L d ∪ xTet5 a b L d) ∩ xTet6 a b L d) = 0 := null_union (null_union (null_union (null_union (null_union (xts_0_6 ha hb hc hd he hL) (xts_1_6 ha hb hc hd he hL)) (xts_2_6 ha hb hc hd he hL)) (xts_3_6 ha hb hc hd he hL)) (xts_4_6 ha hb hc hd he hL)) (xts_5_6 ha hb hc hd he hL)
  have n7 : volume ((xTet0 a b L d ∪ xTet1 a b L d ∪ xTet2 a b L d ∪ xTet3 a b L d ∪ xTet4 a b L d ∪ xTet5 a b L d ∪ xTet6 a b L d) ∩ xTet7 a b L d) = 0 := null_union (null_union (null_union (null_union (null_union (null_union (xts_0_7 ha hb hc hd he hL) (xts_1_7 ha hb hc hd he hL)) (xts_2_7 ha hb hc hd he hL)) (xts_3_7 ha hb hc hd he hL)) (xts_4_7 ha hb hc hd he hL)) (xts_5_7 ha hb hc hd he hL)) (xts_6_7 ha hb hc hd he hL)
  have n8 : volume ((xTet0 a b L d ∪ xTet1 a b L d ∪ xTet2 a b L d ∪ xTet3 a b L d ∪ xTet4 a b L d ∪ xTet5 a b L d ∪ xTet6 a b L d ∪ xTet7 a b L d) ∩ xTet8 a b L d) = 0 := null_union (null_union (null_union (null_union (null_union (null_union (null_union (xts_0_8 ha hb hc hd he hL) (xts_1_8 ha hb hc hd he hL)) (xts_2_8 ha hb hc hd he hL)) (xts_3_8 ha hb hc hd he hL)) (xts_4_8 ha hb hc hd he hL)) (xts_5_8 ha hb hc hd he hL)) (xts_6_8 ha hb hc hd he hL)) (xts_7_8 ha hb hc hd he hL)
  have n9 : volume ((xTet0 a b L d ∪ xTet1 a b L d ∪ xTet2 a b L d ∪ xTet3 a b L d ∪ xTet4 a b L d ∪ xTet5 a b L d ∪ xTet6 a b L d ∪ xTet7 a b L d ∪ xTet8 a b L d) ∩ xTet9 a b L d) = 0 := null_union (null_union (null_union (null_union (null_union (null_union (null_union (null_union (xts_0_9 ha hb hc hd he hL) (xts_1_9 ha hb hc hd he hL)) (xts_2_9 ha hb hc hd he hL)) (xts_3_9 ha hb hc hd he hL)) (xts_4_9 ha hb hc hd he hL)) (xts_5_9 ha hb hc hd he hL)) (xts_6_9 ha hb hc hd he hL)) (xts_7_9 ha hb hc hd he hL)) (xts_8_9 ha hb hc hd he hL)
  have n10 : volume ((xTet0 a b L d ∪ xTet1 a b L d ∪ xTet2 a b L d ∪ xTet3 a b L d ∪ xTet4 a b L d ∪ xTet5 a b L d ∪ xTet6 a b L d ∪ xTet7 a b L d ∪ xTet8 a b L d ∪ xTet9 a b L d) ∩ xTet10 a b L d) = 0 := null_union (null_union (null_union (null_union (null_union (null_union (null_union (null_union (null_union (xts_0_10 ha hb hc hd he hL) (xts_1_10 ha hb hc hd he hL)) (xts_2_10 ha hb hc hd he hL)) (xts_3_10 ha hb hc hd he hL)) (xts_4_10 ha hb hc hd he hL)) (xts_5_10 ha hb hc hd he hL)) (xts_6_10 ha hb hc hd he hL)) (xts_7_10 ha hb hc hd he hL)) (xts_8_10 ha hb hc hd he hL)) (xts_9_10 ha hb hc hd he hL)
  have n11 : volume ((xTet0 a b L d ∪ xTet1 a b L d ∪ xTet2 a b L d ∪ xTet3 a b L d ∪ xTet4 a b L d ∪ xTet5 a b L d ∪ xTet6 a b L d ∪ xTet7 a b L d ∪ xTet8 a b L d ∪ xTet9 a b L d ∪ xTet10 a b L d) ∩ xTet11 a b L d) = 0 := null_union (null_union (null_union (null_union (null_union (null_union (null_union (null_union (null_union (null_union (xts_0_11 ha hb hc hd he hL) (xts_1_11 ha hb hc hd he hL)) (xts_2_11 ha hb hc hd he hL)) (xts_3_11 ha hb hc hd he hL)) (xts_4_11 ha hb hc hd he hL)) (xts_5_11 ha hb hc hd he hL)) (xts_6_11 ha hb hc hd he hL)) (xts_7_11 ha hb hc hd he hL)) (xts_8_11 ha hb hc hd he hL)) (xts_9_11 ha hb hc hd he hL)) (xts_10_11 ha hb hc hd he hL)
  have n12 : volume ((xTet0 a b L d ∪ xTet1 a b L d ∪ xTet2 a b L d ∪ xTet3 a b L d ∪ xTet4 a b L d ∪ xTet5 a b L d ∪ xTet6 a b L d ∪ xTet7 a b L d ∪ xTet8 a b L d ∪ xTet9 a b L d ∪ xTet10 a b L d ∪ xTet11 a b L d) ∩ xTet12 a b L d) = 0 := null_union (null_union (null_union (null_union (null_union (null_union (null_union (null_union (null_union (null_union (null_union (xts_0_12 ha hb hc hd he hL) (xts_1_12 ha hb hc hd he hL)) (xts_2_12 ha hb hc hd he hL)) (xts_3_12 ha hb hc hd he hL)) (xts_4_12 ha hb hc hd he hL)) (xts_5_12 ha hb hc hd he hL)) (xts_6_12 ha hb hc hd he hL)) (xts_7_12 ha hb hc hd he hL)) (xts_8_12 ha hb hc hd he hL)) (xts_9_12 ha hb hc hd he hL)) (xts_10_12 ha hb hc hd he hL)) (xts_11_12 ha hb hc hd he hL)
  have n13 : volume ((xTet0 a b L d ∪ xTet1 a b L d ∪ xTet2 a b L d ∪ xTet3 a b L d ∪ xTet4 a b L d ∪ xTet5 a b L d ∪ xTet6 a b L d ∪ xTet7 a b L d ∪ xTet8 a b L d ∪ xTet9 a b L d ∪ xTet10 a b L d ∪ xTet11 a b L d ∪ xTet12 a b L d) ∩ xTet13 a b L d) = 0 := null_union (null_union (null_union (null_union (null_union (null_union (null_union (null_union (null_union (null_union (null_union (null_union (xts_0_13 ha hb hc hd he hL) (xts_1_13 ha hb hc hd he hL)) (xts_2_13 ha hb hc hd he hL)) (xts_3_13 ha hb hc hd he hL)) (xts_4_13 ha hb hc hd he hL)) (xts_5_13 ha hb hc hd he hL)) (xts_6_13 ha hb hc hd he hL)) (xts_7_13 ha hb hc hd he hL)) (xts_8_13 ha hb hc hd he hL)) (xts_9_13 ha hb hc hd he hL)) (xts_10_13 ha hb hc hd he hL)) (xts_11_13 ha hb hc hd he hL)) (xts_12_13 ha hb hc hd he hL)
  have n14 : volume ((xTet0 a b L d ∪ xTet1 a b L d ∪ xTet2 a b L d ∪ xTet3 a b L d ∪ xTet4 a b L d ∪ xTet5 a b L d ∪ xTet6 a b L d ∪ xTet7 a b L d ∪ xTet8 a b L d ∪ xTet9 a b L d ∪ xTet10 a b L d ∪ xTet11 a b L d ∪ xTet12 a b L d ∪ xTet13 a b L d) ∩ xTet14 a b L d) = 0 := null_union (null_union (null_union (null_union (null_union (null_union (null_union (null_union (null_union (null_union (null_union (null_union (null_union (xts_0_14 ha hb hc hd he hL) (xts_1_14 ha hb hc hd he hL)) (xts_2_14 ha hb hc hd he hL)) (xts_3_14 ha hb hc hd he hL)) (xts_4_14 ha hb hc hd he hL)) (xts_5_14 ha hb hc hd he hL)) (xts_6_14 ha hb hc hd he hL)) (xts_7_14 ha hb hc hd he hL)) (xts_8_14 ha hb hc hd he hL)) (xts_9_14 ha hb hc hd he hL)) (xts_10_14 ha hb hc hd he hL)) (xts_11_14 ha hb hc hd he hL)) (xts_12_14 ha hb hc hd he hL)) (xts_13_14 ha hb hc hd he hL)
  have n15 : volume ((xTet0 a b L d ∪ xTet1 a b L d ∪ xTet2 a b L d ∪ xTet3 a b L d ∪ xTet4 a b L d ∪ xTet5 a b L d ∪ xTet6 a b L d ∪ xTet7 a b L d ∪ xTet8 a b L d ∪ xTet9 a b L d ∪ xTet10 a b L d ∪ xTet11 a b L d ∪ xTet12 a b L d ∪ xTet13 a b L d ∪ xTet14 a b L d) ∩ xTet15 a b L d) = 0 := null_union (null_union (null_union (null_union (null_union (null_union (null_union (null_union (null_union (null_union (null_union (null_union (null_union (null_union (xts_0_15 ha hb hc hd he hL) (xts_1_15 ha hb hc hd he hL)) (xts_2_15 ha hb hc hd he hL)) (xts_3_15 ha hb hc hd he hL)) (xts_4_15 ha hb hc hd he hL)) (xts_5_15 ha hb hc hd he hL)) (xts_6_15 ha hb hc hd he hL)) (xts_7_15 ha hb hc hd he hL)) (xts_8_15 ha hb hc hd he hL)) (xts_9_15 ha hb hc hd he hL)) (xts_10_15 ha hb hc hd he hL)) (xts_11_15 ha hb hc hd he hL)) (xts_12_15 ha hb hc hd he hL)) (xts_13_15 ha hb hc hd he hL)) (xts_14_15 ha hb hc hd he hL)
  have n16 : volume ((xTet0 a b L d ∪ xTet1 a b L d ∪ xTet2 a b L d ∪ xTet3 a b L d ∪ xTet4 a b L d ∪ xTet5 a b L d ∪ xTet6 a b L d ∪ xTet7 a b L d ∪ xTet8 a b L d ∪ xTet9 a b L d ∪ xTet10 a b L d ∪ xTet11 a b L d ∪ xTet12 a b L d ∪ xTet13 a b L d ∪ xTet14 a b L d ∪ xTet15 a b L d) ∩ xTet16 a b L d) = 0 := null_union (null_union (null_union (null_union (null_union (null_union (null_union (null_union (null_union (null_union (null_union (null_union (null_union (null_union (null_union (xts_0_16 ha hb hc hd he hL) (xts_1_16 ha hb hc hd he hL)) (xts_2_16 ha hb hc hd he hL)) (xts_3_16 ha hb hc hd he hL)) (xts_4_16 ha hb hc hd he hL)) (xts_5_16 ha hb hc hd he hL)) (xts_6_16 ha hb hc hd he hL)) (xts_7_16 ha hb hc hd he hL)) (xts_8_16 ha hb hc hd he hL)) (xts_9_16 ha hb hc hd he hL)) (xts_10_16 ha hb hc hd he hL)) (xts_11_16 ha hb hc hd he hL)) (xts_12_16 ha hb hc hd he hL)) (xts_13_16 ha hb hc hd he hL)) (xts_14_16 ha hb hc hd he hL)) (xts_15_16 ha hb hc hd he hL)
  have n17 : volume ((xTet0 a b L d ∪ xTet1 a b L d ∪ xTet2 a b L d ∪ xTet3 a b L d ∪ xTet4 a b L d ∪ xTet5 a b L d ∪ xTet6 a b L d ∪ xTet7 a b L d ∪ xTet8 a b L d ∪ xTet9 a b L d ∪ xTet10 a b L d ∪ xTet11 a b L d ∪ xTet12 a b L d ∪ xTet13 a b L d ∪ xTet14 a b L d ∪ xTet15 a b L d ∪ xTet16 a b L d) ∩ xTet17 a b L d) = 0 := null_union (null_union (null_union (null_union (null_union (null_union (null_union (null_union (null_union (null_union (null_union (null_union (null_union (null_union (null_union (null_union (xts_0_17 ha hb hc hd he hL) (xts_1_17 ha hb hc hd he hL)) (xts_2_17 ha hb hc hd he hL)) (xts_3_17 ha hb hc hd he hL)) (xts_4_17 ha hb hc hd he hL)) (xts_5_17 ha hb hc hd he hL)) (xts_6_17 ha hb hc hd he hL)) (xts_7_17 ha hb hc hd he hL)) (xts_8_17 ha hb hc hd he hL)) (xts_9_17 ha hb hc hd he hL)) (xts_10_17 ha hb hc hd he hL)) (xts_11_17 ha hb hc hd he hL)) (xts_12_17 ha hb hc hd he hL)) (xts_13_17 ha hb hc hd he hL)) (xts_14_17 ha hb hc hd he hL)) (xts_15_17 ha hb hc hd he hL)) (xts_16_17 ha hb hc hd he hL)
  have hsub : xTet0 a b L d ∪ xTet1 a b L d ∪ xTet2 a b L d ∪ xTet3 a b L d ∪ xTet4 a b L d ∪ xTet5 a b L d ∪ xTet6 a b L d ∪ xTet7 a b L d ∪ xTet8 a b L d ∪ xTet9 a b L d ∪ xTet10 a b L d ∪ xTet11 a b L d ∪ xTet12 a b L d ∪ xTet13 a b L d ∪ xTet14 a b L d ∪ xTet15 a b L d ∪ xTet16 a b L d ∪ xTet17 a b L d ⊆ cellX a b L d := union_subset (union_subset (union_subset (union_subset (union_subset (union_subset (union_subset (union_subset (union_subset (union_subset (union_subset (union_subset (union_subset (union_subset (union_subset (union_subset (union_subset (xTet0_sub) xTet1_sub) xTet2_sub) xTet3_sub) xTet4_sub) xTet5_sub) xTet6_sub) xTet7_sub) xTet8_sub) xTet9_sub) xTet10_sub) xTet11_sub) xTet12_sub) xTet13_sub) xTet14_sub) xTet15_sub) xTet16_sub) xTet17_sub
  have hs : ∀ (x y : ℝ) (z : ENNReal), ENNReal.ofReal x ≤ z → ENNReal.ofReal (x + y) ≤ z + ENNReal.ofReal y :=
    fun x y z hxz => ENNReal.ofReal_add_le.trans (by gcongr)
  have hsum : ENNReal.ofReal (6 * L) ≤ ENNReal.ofReal (b * L) + ENNReal.ofReal (b * L) + ENNReal.ofReal (b * L + b * d) + ENNReal.ofReal (-a * L - b * L + L) + ENNReal.ofReal (-a * L - b * L + L) + ENNReal.ofReal (-a * L - a * d - b * L - b * d + L + d) + ENNReal.ofReal (a * L) + ENNReal.ofReal (a * L) + ENNReal.ofReal (a * L + a * d) + ENNReal.ofReal (b * L) + ENNReal.ofReal (b * L) + ENNReal.ofReal (b * L - b * d) + ENNReal.ofReal (-a * L - b * L + L) + ENNReal.ofReal (-a * L - b * L + L) + ENNReal.ofReal (-a * L + a * d - b * L + b * d + L - d) + ENNReal.ofReal (a * L) + ENNReal.ofReal (a * L) + ENNReal.ofReal (a * L - a * d) := by
    rw [show (6 * L) = (b * L) + (b * L) + (b * L + b * d) + (-a * L - b * L + L) + (-a * L - b * L + L) + (-a * L - a * d - b * L - b * d + L + d) + (a * L) + (a * L) + (a * L + a * d) + (b * L) + (b * L) + (b * L - b * d) + (-a * L - b * L + L) + (-a * L - b * L + L) + (-a * L + a * d - b * L + b * d + L - d) + (a * L) + (a * L) + (a * L - a * d) by ring]
    exact hs _ _ _ (hs _ _ _ (hs _ _ _ (hs _ _ _ (hs _ _ _ (hs _ _ _ (hs _ _ _ (hs _ _ _ (hs _ _ _ (hs _ _ _ (hs _ _ _ (hs _ _ _ (hs _ _ _ (hs _ _ _ (hs _ _ _ (hs _ _ _ (hs _ _ _ (le_rfl)))))))))))))))))
  refine hsum.trans (le_trans ?_ (measure_mono hsub))
  exact union_ge (tet_meas _ _ _ _) n17 (union_ge (tet_meas _ _ _ _) n16 (union_ge (tet_meas _ _ _ _) n15 (union_ge (tet_meas _ _ _ _) n14 (union_ge (tet_meas _ _ _ _) n13 (union_ge (tet_meas _ _ _ _) n12 (union_ge (tet_meas _ _ _ _) n11 (union_ge (tet_meas _ _ _ _) n10 (union_ge (tet_meas _ _ _ _) n9 (union_ge (tet_meas _ _ _ _) n8 (union_ge (tet_meas _ _ _ _) n7 (union_ge (tet_meas _ _ _ _) n6 (union_ge (tet_meas _ _ _ _) n5 (union_ge (tet_meas _ _ _ _) n4 (union_ge (tet_meas _ _ _ _) n3 (union_ge (tet_meas _ _ _ _) n2 (union_ge (tet_meas _ _ _ _) n1 (xTet0_vol ha hb hc hd he hL) (xTet1_vol ha hb hc hd he hL)) (xTet2_vol ha hb hc hd he hL)) (xTet3_vol ha hb hc hd he hL)) (xTet4_vol ha hb hc hd he hL)) (xTet5_vol ha hb hc hd he hL)) (xTet6_vol ha hb hc hd he hL)) (xTet7_vol ha hb hc hd he hL)) (xTet8_vol ha hb hc hd he hL)) (xTet9_vol ha hb hc hd he hL)) (xTet10_vol ha hb hc hd he hL)) (xTet11_vol ha hb hc hd he hL)) (xTet12_vol ha hb hc hd he hL)) (xTet13_vol ha hb hc hd he hL)) (xTet14_vol ha hb hc hd he hL)) (xTet15_vol ha hb hc hd he hL)) (xTet16_vol ha hb hc hd he hL)) (xTet17_vol ha hb hc hd he hL)

end XFam

end GoldbergRevisited
