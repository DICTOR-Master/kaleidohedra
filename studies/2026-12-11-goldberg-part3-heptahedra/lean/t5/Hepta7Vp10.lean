module

public import GoldbergRevisited.Hepta7V

@[expose] public section

/-! Hepta7V: piece 1 against the near translates of piece 0 (generated) -/

namespace GoldbergRevisited

open Set MeasureTheory
open scoped Pointwise

section TypeFive

variable {c1 c2 h : ℝ}

set_option maxHeartbeats 24000000 in
theorem t5_near_1_0_0 (hB : 0 < sq3 * c1 + c2) (hE : 0 < -(sq3 * c1 + 3 * c2)) (hD : 0 < sq3 * (c1 ^ 2 - c1 + c2 ^ 2) + c2) (hh : 0 < h) (x : Fin 3 → ℤ) (h0 : x 0 = -1) (h1 : x 1 = -1) (h2 : x 2 = 0) :
    volume (tf1 '' t5 c1 c2 h ∩ (latR (t5B c1 c2 h) x +ᵥ tf0 '' t5 c1 c2 h)) = 0 := by
  have r0 : (x 0 : ℝ) = (-1 : ℝ) := by exact_mod_cast h0
  have r1 : (x 1 : ℝ) = (-1 : ℝ) := by exact_mod_cast h1
  have r2 : (x 2 : ℝ) = 0 := by exact_mod_cast h2
  simp only [t5, image_hull, ← convexHull_vadd]
  refine sep_null !₂[-sq3*c1/2 - c2/2, c1/2 - sq3*c2/2 - 1, 0] (ne_zero_of_coord 0 (ne_of_lt (by simp; nlinarith [hB.le, hE.le, hD.le, hh.le, mul_pos hB hE, mul_pos hB hD, mul_pos hE hD, mul_pos hB hh, mul_pos hE hh, sq_nonneg c1, sq_nonneg c2, sq_nonneg (c1 - 1), sq3_mul, sq3_pos, sq3_lo, sq3_hi, mul_pos hB sq3_pos, mul_pos hE sq3_pos, mul_pos hh sq3_pos, congrArg (· * c1) sq3_mul, congrArg (· * c2) sq3_mul, congrArg (· * h) sq3_mul, congrArg (· * (c1 * c1)) sq3_mul, congrArg (· * (c2 * c2)) sq3_mul, congrArg (· * (c1 * c2)) sq3_mul]))) (sq3*c1^2 + sq3*c2^2 + 2*c2) ?_ ?_
  · rintro _ ⟨v, hv, rfl⟩
    simp only [t5Pts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tf1_apply] <;> first | linarith [sq3_pos, hB, hE, hD, hh] | nlinarith [hB.le, hE.le, hD.le, hh.le, mul_pos hB hE, mul_pos hB hD, mul_pos hE hD, mul_pos hB hh, mul_pos hE hh, sq_nonneg c1, sq_nonneg c2, sq_nonneg (c1 - 1), sq3_mul, sq3_pos, sq3_lo, sq3_hi, mul_pos hB sq3_pos, mul_pos hE sq3_pos, mul_pos hh sq3_pos, congrArg (· * c1) sq3_mul, congrArg (· * c2) sq3_mul, congrArg (· * h) sq3_mul, congrArg (· * (c1 * c1)) sq3_mul, congrArg (· * (c2 * c2)) sq3_mul, congrArg (· * (c1 * c2)) sq3_mul]
  · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
    simp only [t5Pts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tf0_apply, latR_t5B, vadd_eq_add, r0, r1, r2] <;> first | linarith [sq3_pos, hB, hE, hD, hh] | nlinarith [hB.le, hE.le, hD.le, hh.le, mul_pos hB hE, mul_pos hB hD, mul_pos hE hD, mul_pos hB hh, mul_pos hE hh, sq_nonneg c1, sq_nonneg c2, sq_nonneg (c1 - 1), sq3_mul, sq3_pos, sq3_lo, sq3_hi, mul_pos hB sq3_pos, mul_pos hE sq3_pos, mul_pos hh sq3_pos, congrArg (· * c1) sq3_mul, congrArg (· * c2) sq3_mul, congrArg (· * h) sq3_mul, congrArg (· * (c1 * c1)) sq3_mul, congrArg (· * (c2 * c2)) sq3_mul, congrArg (· * (c1 * c2)) sq3_mul]

set_option maxHeartbeats 24000000 in
theorem t5_near_1_0_1 (hB : 0 < sq3 * c1 + c2) (hE : 0 < -(sq3 * c1 + 3 * c2)) (hD : 0 < sq3 * (c1 ^ 2 - c1 + c2 ^ 2) + c2) (hh : 0 < h) (x : Fin 3 → ℤ) (h0 : x 0 = -1) (h1 : x 1 = 0) (h2 : x 2 = 0) :
    volume (tf1 '' t5 c1 c2 h ∩ (latR (t5B c1 c2 h) x +ᵥ tf0 '' t5 c1 c2 h)) = 0 := by
  have r0 : (x 0 : ℝ) = (-1 : ℝ) := by exact_mod_cast h0
  have r1 : (x 1 : ℝ) = (0 : ℝ) := by exact_mod_cast h1
  have r2 : (x 2 : ℝ) = 0 := by exact_mod_cast h2
  simp only [t5, image_hull, ← convexHull_vadd]
  refine sep_null !₂[-sq3*c1/2 - c2/2, c1/2 - sq3*c2/2 - 1, 0] (ne_zero_of_coord 0 (ne_of_lt (by simp; nlinarith [hB.le, hE.le, hD.le, hh.le, mul_pos hB hE, mul_pos hB hD, mul_pos hE hD, mul_pos hB hh, mul_pos hE hh, sq_nonneg c1, sq_nonneg c2, sq_nonneg (c1 - 1), sq3_mul, sq3_pos, sq3_lo, sq3_hi, mul_pos hB sq3_pos, mul_pos hE sq3_pos, mul_pos hh sq3_pos, congrArg (· * c1) sq3_mul, congrArg (· * c2) sq3_mul, congrArg (· * h) sq3_mul, congrArg (· * (c1 * c1)) sq3_mul, congrArg (· * (c2 * c2)) sq3_mul, congrArg (· * (c1 * c2)) sq3_mul]))) (sq3*c1^2/2 - sq3*c1/2 + sq3*c2^2/2 + c2/2) ?_ ?_
  · rintro _ ⟨v, hv, rfl⟩
    simp only [t5Pts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tf1_apply] <;> first | linarith [sq3_pos, hB, hE, hD, hh] | nlinarith [hB.le, hE.le, hD.le, hh.le, mul_pos hB hE, mul_pos hB hD, mul_pos hE hD, mul_pos hB hh, mul_pos hE hh, sq_nonneg c1, sq_nonneg c2, sq_nonneg (c1 - 1), sq3_mul, sq3_pos, sq3_lo, sq3_hi, mul_pos hB sq3_pos, mul_pos hE sq3_pos, mul_pos hh sq3_pos, congrArg (· * c1) sq3_mul, congrArg (· * c2) sq3_mul, congrArg (· * h) sq3_mul, congrArg (· * (c1 * c1)) sq3_mul, congrArg (· * (c2 * c2)) sq3_mul, congrArg (· * (c1 * c2)) sq3_mul]
  · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
    simp only [t5Pts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tf0_apply, latR_t5B, vadd_eq_add, r0, r1, r2] <;> first | linarith [sq3_pos, hB, hE, hD, hh] | nlinarith [hB.le, hE.le, hD.le, hh.le, mul_pos hB hE, mul_pos hB hD, mul_pos hE hD, mul_pos hB hh, mul_pos hE hh, sq_nonneg c1, sq_nonneg c2, sq_nonneg (c1 - 1), sq3_mul, sq3_pos, sq3_lo, sq3_hi, mul_pos hB sq3_pos, mul_pos hE sq3_pos, mul_pos hh sq3_pos, congrArg (· * c1) sq3_mul, congrArg (· * c2) sq3_mul, congrArg (· * h) sq3_mul, congrArg (· * (c1 * c1)) sq3_mul, congrArg (· * (c2 * c2)) sq3_mul, congrArg (· * (c1 * c2)) sq3_mul]

set_option maxHeartbeats 24000000 in
theorem t5_near_1_0_2 (hB : 0 < sq3 * c1 + c2) (hE : 0 < -(sq3 * c1 + 3 * c2)) (hD : 0 < sq3 * (c1 ^ 2 - c1 + c2 ^ 2) + c2) (hh : 0 < h) (x : Fin 3 → ℤ) (h0 : x 0 = -1) (h1 : x 1 = 1) (h2 : x 2 = 0) :
    volume (tf1 '' t5 c1 c2 h ∩ (latR (t5B c1 c2 h) x +ᵥ tf0 '' t5 c1 c2 h)) = 0 := by
  have r0 : (x 0 : ℝ) = (-1 : ℝ) := by exact_mod_cast h0
  have r1 : (x 1 : ℝ) = (1 : ℝ) := by exact_mod_cast h1
  have r2 : (x 2 : ℝ) = 0 := by exact_mod_cast h2
  simp only [t5, image_hull, ← convexHull_vadd]
  refine sep_null !₂[sq3/2, 1/2, 0] (ne_zero_of_coord 1 (by simp)) (sq3*c1/2 - 3*c2/2) ?_ ?_
  · rintro _ ⟨v, hv, rfl⟩
    simp only [t5Pts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tf1_apply] <;> first | linarith [sq3_pos, hB, hE, hD, hh] | nlinarith [hB.le, hE.le, hD.le, hh.le, mul_pos hB hE, mul_pos hB hD, mul_pos hE hD, mul_pos hB hh, mul_pos hE hh, sq_nonneg c1, sq_nonneg c2, sq_nonneg (c1 - 1), sq3_mul, sq3_pos, sq3_lo, sq3_hi, mul_pos hB sq3_pos, mul_pos hE sq3_pos, mul_pos hh sq3_pos, congrArg (· * c1) sq3_mul, congrArg (· * c2) sq3_mul, congrArg (· * h) sq3_mul, congrArg (· * (c1 * c1)) sq3_mul, congrArg (· * (c2 * c2)) sq3_mul, congrArg (· * (c1 * c2)) sq3_mul]
  · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
    simp only [t5Pts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tf0_apply, latR_t5B, vadd_eq_add, r0, r1, r2] <;> first | linarith [sq3_pos, hB, hE, hD, hh] | nlinarith [hB.le, hE.le, hD.le, hh.le, mul_pos hB hE, mul_pos hB hD, mul_pos hE hD, mul_pos hB hh, mul_pos hE hh, sq_nonneg c1, sq_nonneg c2, sq_nonneg (c1 - 1), sq3_mul, sq3_pos, sq3_lo, sq3_hi, mul_pos hB sq3_pos, mul_pos hE sq3_pos, mul_pos hh sq3_pos, congrArg (· * c1) sq3_mul, congrArg (· * c2) sq3_mul, congrArg (· * h) sq3_mul, congrArg (· * (c1 * c1)) sq3_mul, congrArg (· * (c2 * c2)) sq3_mul, congrArg (· * (c1 * c2)) sq3_mul]

set_option maxHeartbeats 24000000 in
theorem t5_near_1_0_3 (hB : 0 < sq3 * c1 + c2) (hE : 0 < -(sq3 * c1 + 3 * c2)) (hD : 0 < sq3 * (c1 ^ 2 - c1 + c2 ^ 2) + c2) (hh : 0 < h) (x : Fin 3 → ℤ) (h0 : x 0 = 0) (h1 : x 1 = -1) (h2 : x 2 = 0) :
    volume (tf1 '' t5 c1 c2 h ∩ (latR (t5B c1 c2 h) x +ᵥ tf0 '' t5 c1 c2 h)) = 0 := by
  have r0 : (x 0 : ℝ) = (0 : ℝ) := by exact_mod_cast h0
  have r1 : (x 1 : ℝ) = (-1 : ℝ) := by exact_mod_cast h1
  have r2 : (x 2 : ℝ) = 0 := by exact_mod_cast h2
  simp only [t5, image_hull, ← convexHull_vadd]
  refine sep_null !₂[-sq3/2, -1/2, 0] (ne_zero_of_coord 1 (by simp)) (0) ?_ ?_
  · rintro _ ⟨v, hv, rfl⟩
    simp only [t5Pts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tf1_apply] <;> first | linarith [sq3_pos, hB, hE, hD, hh] | nlinarith [hB.le, hE.le, hD.le, hh.le, mul_pos hB hE, mul_pos hB hD, mul_pos hE hD, mul_pos hB hh, mul_pos hE hh, sq_nonneg c1, sq_nonneg c2, sq_nonneg (c1 - 1), sq3_mul, sq3_pos, sq3_lo, sq3_hi, mul_pos hB sq3_pos, mul_pos hE sq3_pos, mul_pos hh sq3_pos, congrArg (· * c1) sq3_mul, congrArg (· * c2) sq3_mul, congrArg (· * h) sq3_mul, congrArg (· * (c1 * c1)) sq3_mul, congrArg (· * (c2 * c2)) sq3_mul, congrArg (· * (c1 * c2)) sq3_mul]
  · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
    simp only [t5Pts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tf0_apply, latR_t5B, vadd_eq_add, r0, r1, r2] <;> first | linarith [sq3_pos, hB, hE, hD, hh] | nlinarith [hB.le, hE.le, hD.le, hh.le, mul_pos hB hE, mul_pos hB hD, mul_pos hE hD, mul_pos hB hh, mul_pos hE hh, sq_nonneg c1, sq_nonneg c2, sq_nonneg (c1 - 1), sq3_mul, sq3_pos, sq3_lo, sq3_hi, mul_pos hB sq3_pos, mul_pos hE sq3_pos, mul_pos hh sq3_pos, congrArg (· * c1) sq3_mul, congrArg (· * c2) sq3_mul, congrArg (· * h) sq3_mul, congrArg (· * (c1 * c1)) sq3_mul, congrArg (· * (c2 * c2)) sq3_mul, congrArg (· * (c1 * c2)) sq3_mul]

set_option maxHeartbeats 24000000 in
theorem t5_near_1_0_4 (hB : 0 < sq3 * c1 + c2) (hE : 0 < -(sq3 * c1 + 3 * c2)) (hD : 0 < sq3 * (c1 ^ 2 - c1 + c2 ^ 2) + c2) (hh : 0 < h) (x : Fin 3 → ℤ) (h0 : x 0 = 0) (h1 : x 1 = 0) (h2 : x 2 = 0) :
    volume (tf1 '' t5 c1 c2 h ∩ (latR (t5B c1 c2 h) x +ᵥ tf0 '' t5 c1 c2 h)) = 0 := by
  have r0 : (x 0 : ℝ) = (0 : ℝ) := by exact_mod_cast h0
  have r1 : (x 1 : ℝ) = (0 : ℝ) := by exact_mod_cast h1
  have r2 : (x 2 : ℝ) = 0 := by exact_mod_cast h2
  simp only [t5, image_hull, ← convexHull_vadd]
  refine sep_null !₂[0, -1, 0] (ne_zero_of_coord 1 (by simp)) (0) ?_ ?_
  · rintro _ ⟨v, hv, rfl⟩
    simp only [t5Pts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tf1_apply] <;> first | linarith [sq3_pos, hB, hE, hD, hh] | nlinarith [hB.le, hE.le, hD.le, hh.le, mul_pos hB hE, mul_pos hB hD, mul_pos hE hD, mul_pos hB hh, mul_pos hE hh, sq_nonneg c1, sq_nonneg c2, sq_nonneg (c1 - 1), sq3_mul, sq3_pos, sq3_lo, sq3_hi, mul_pos hB sq3_pos, mul_pos hE sq3_pos, mul_pos hh sq3_pos, congrArg (· * c1) sq3_mul, congrArg (· * c2) sq3_mul, congrArg (· * h) sq3_mul, congrArg (· * (c1 * c1)) sq3_mul, congrArg (· * (c2 * c2)) sq3_mul, congrArg (· * (c1 * c2)) sq3_mul]
  · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
    simp only [t5Pts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tf0_apply, latR_t5B, vadd_eq_add, r0, r1, r2] <;> first | linarith [sq3_pos, hB, hE, hD, hh] | nlinarith [hB.le, hE.le, hD.le, hh.le, mul_pos hB hE, mul_pos hB hD, mul_pos hE hD, mul_pos hB hh, mul_pos hE hh, sq_nonneg c1, sq_nonneg c2, sq_nonneg (c1 - 1), sq3_mul, sq3_pos, sq3_lo, sq3_hi, mul_pos hB sq3_pos, mul_pos hE sq3_pos, mul_pos hh sq3_pos, congrArg (· * c1) sq3_mul, congrArg (· * c2) sq3_mul, congrArg (· * h) sq3_mul, congrArg (· * (c1 * c1)) sq3_mul, congrArg (· * (c2 * c2)) sq3_mul, congrArg (· * (c1 * c2)) sq3_mul]

set_option maxHeartbeats 24000000 in
theorem t5_near_1_0_5 (hB : 0 < sq3 * c1 + c2) (hE : 0 < -(sq3 * c1 + 3 * c2)) (hD : 0 < sq3 * (c1 ^ 2 - c1 + c2 ^ 2) + c2) (hh : 0 < h) (x : Fin 3 → ℤ) (h0 : x 0 = 0) (h1 : x 1 = 1) (h2 : x 2 = 0) :
    volume (tf1 '' t5 c1 c2 h ∩ (latR (t5B c1 c2 h) x +ᵥ tf0 '' t5 c1 c2 h)) = 0 := by
  have r0 : (x 0 : ℝ) = (0 : ℝ) := by exact_mod_cast h0
  have r1 : (x 1 : ℝ) = (1 : ℝ) := by exact_mod_cast h1
  have r2 : (x 2 : ℝ) = 0 := by exact_mod_cast h2
  simp only [t5, image_hull, ← convexHull_vadd]
  refine sep_null !₂[sq3*c1/2 + c2/2, -c1/2 + sq3*c2/2 + 1, 0] (ne_zero_of_coord 0 (ne_of_gt (by simp; nlinarith [hB.le, hE.le, hD.le, hh.le, mul_pos hB hE, mul_pos hB hD, mul_pos hE hD, mul_pos hB hh, mul_pos hE hh, sq_nonneg c1, sq_nonneg c2, sq_nonneg (c1 - 1), sq3_mul, sq3_pos, sq3_lo, sq3_hi, mul_pos hB sq3_pos, mul_pos hE sq3_pos, mul_pos hh sq3_pos, congrArg (· * c1) sq3_mul, congrArg (· * c2) sq3_mul, congrArg (· * h) sq3_mul, congrArg (· * (c1 * c1)) sq3_mul, congrArg (· * (c2 * c2)) sq3_mul, congrArg (· * (c1 * c2)) sq3_mul]))) (sq3*c1^2/2 + sq3*c1/2 + sq3*c2^2/2 + 3*c2/2) ?_ ?_
  · rintro _ ⟨v, hv, rfl⟩
    simp only [t5Pts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tf1_apply] <;> first | linarith [sq3_pos, hB, hE, hD, hh] | nlinarith [hB.le, hE.le, hD.le, hh.le, mul_pos hB hE, mul_pos hB hD, mul_pos hE hD, mul_pos hB hh, mul_pos hE hh, sq_nonneg c1, sq_nonneg c2, sq_nonneg (c1 - 1), sq3_mul, sq3_pos, sq3_lo, sq3_hi, mul_pos hB sq3_pos, mul_pos hE sq3_pos, mul_pos hh sq3_pos, congrArg (· * c1) sq3_mul, congrArg (· * c2) sq3_mul, congrArg (· * h) sq3_mul, congrArg (· * (c1 * c1)) sq3_mul, congrArg (· * (c2 * c2)) sq3_mul, congrArg (· * (c1 * c2)) sq3_mul]
  · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
    simp only [t5Pts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tf0_apply, latR_t5B, vadd_eq_add, r0, r1, r2] <;> first | linarith [sq3_pos, hB, hE, hD, hh] | nlinarith [hB.le, hE.le, hD.le, hh.le, mul_pos hB hE, mul_pos hB hD, mul_pos hE hD, mul_pos hB hh, mul_pos hE hh, sq_nonneg c1, sq_nonneg c2, sq_nonneg (c1 - 1), sq3_mul, sq3_pos, sq3_lo, sq3_hi, mul_pos hB sq3_pos, mul_pos hE sq3_pos, mul_pos hh sq3_pos, congrArg (· * c1) sq3_mul, congrArg (· * c2) sq3_mul, congrArg (· * h) sq3_mul, congrArg (· * (c1 * c1)) sq3_mul, congrArg (· * (c2 * c2)) sq3_mul, congrArg (· * (c1 * c2)) sq3_mul]

set_option maxHeartbeats 24000000 in
theorem t5_near_1_0_6 (hB : 0 < sq3 * c1 + c2) (hE : 0 < -(sq3 * c1 + 3 * c2)) (hD : 0 < sq3 * (c1 ^ 2 - c1 + c2 ^ 2) + c2) (hh : 0 < h) (x : Fin 3 → ℤ) (h0 : x 0 = 1) (h1 : x 1 = -1) (h2 : x 2 = 0) :
    volume (tf1 '' t5 c1 c2 h ∩ (latR (t5B c1 c2 h) x +ᵥ tf0 '' t5 c1 c2 h)) = 0 := by
  have r0 : (x 0 : ℝ) = (1 : ℝ) := by exact_mod_cast h0
  have r1 : (x 1 : ℝ) = (-1 : ℝ) := by exact_mod_cast h1
  have r2 : (x 2 : ℝ) = 0 := by exact_mod_cast h2
  simp only [t5, image_hull, ← convexHull_vadd]
  refine sep_null !₂[-sq3/2, -1/2, 0] (ne_zero_of_coord 1 (by simp)) (0) ?_ ?_
  · rintro _ ⟨v, hv, rfl⟩
    simp only [t5Pts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tf1_apply] <;> first | linarith [sq3_pos, hB, hE, hD, hh] | nlinarith [hB.le, hE.le, hD.le, hh.le, mul_pos hB hE, mul_pos hB hD, mul_pos hE hD, mul_pos hB hh, mul_pos hE hh, sq_nonneg c1, sq_nonneg c2, sq_nonneg (c1 - 1), sq3_mul, sq3_pos, sq3_lo, sq3_hi, mul_pos hB sq3_pos, mul_pos hE sq3_pos, mul_pos hh sq3_pos, congrArg (· * c1) sq3_mul, congrArg (· * c2) sq3_mul, congrArg (· * h) sq3_mul, congrArg (· * (c1 * c1)) sq3_mul, congrArg (· * (c2 * c2)) sq3_mul, congrArg (· * (c1 * c2)) sq3_mul]
  · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
    simp only [t5Pts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tf0_apply, latR_t5B, vadd_eq_add, r0, r1, r2] <;> first | linarith [sq3_pos, hB, hE, hD, hh] | nlinarith [hB.le, hE.le, hD.le, hh.le, mul_pos hB hE, mul_pos hB hD, mul_pos hE hD, mul_pos hB hh, mul_pos hE hh, sq_nonneg c1, sq_nonneg c2, sq_nonneg (c1 - 1), sq3_mul, sq3_pos, sq3_lo, sq3_hi, mul_pos hB sq3_pos, mul_pos hE sq3_pos, mul_pos hh sq3_pos, congrArg (· * c1) sq3_mul, congrArg (· * c2) sq3_mul, congrArg (· * h) sq3_mul, congrArg (· * (c1 * c1)) sq3_mul, congrArg (· * (c2 * c2)) sq3_mul, congrArg (· * (c1 * c2)) sq3_mul]

set_option maxHeartbeats 24000000 in
theorem t5_near_1_0_7 (hB : 0 < sq3 * c1 + c2) (hE : 0 < -(sq3 * c1 + 3 * c2)) (hD : 0 < sq3 * (c1 ^ 2 - c1 + c2 ^ 2) + c2) (hh : 0 < h) (x : Fin 3 → ℤ) (h0 : x 0 = 1) (h1 : x 1 = 0) (h2 : x 2 = 0) :
    volume (tf1 '' t5 c1 c2 h ∩ (latR (t5B c1 c2 h) x +ᵥ tf0 '' t5 c1 c2 h)) = 0 := by
  have r0 : (x 0 : ℝ) = (1 : ℝ) := by exact_mod_cast h0
  have r1 : (x 1 : ℝ) = (0 : ℝ) := by exact_mod_cast h1
  have r2 : (x 2 : ℝ) = 0 := by exact_mod_cast h2
  simp only [t5, image_hull, ← convexHull_vadd]
  refine sep_null !₂[sq3*c1/2 + c2/2, -c1/2 + sq3*c2/2 + 1, 0] (ne_zero_of_coord 0 (ne_of_gt (by simp; nlinarith [hB.le, hE.le, hD.le, hh.le, mul_pos hB hE, mul_pos hB hD, mul_pos hE hD, mul_pos hB hh, mul_pos hE hh, sq_nonneg c1, sq_nonneg c2, sq_nonneg (c1 - 1), sq3_mul, sq3_pos, sq3_lo, sq3_hi, mul_pos hB sq3_pos, mul_pos hE sq3_pos, mul_pos hh sq3_pos, congrArg (· * c1) sq3_mul, congrArg (· * c2) sq3_mul, congrArg (· * h) sq3_mul, congrArg (· * (c1 * c1)) sq3_mul, congrArg (· * (c2 * c2)) sq3_mul, congrArg (· * (c1 * c2)) sq3_mul]))) (sq3*c1^2 - sq3*c1/2 + sq3*c2^2 + 3*c2/2) ?_ ?_
  · rintro _ ⟨v, hv, rfl⟩
    simp only [t5Pts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tf1_apply] <;> first | linarith [sq3_pos, hB, hE, hD, hh] | nlinarith [hB.le, hE.le, hD.le, hh.le, mul_pos hB hE, mul_pos hB hD, mul_pos hE hD, mul_pos hB hh, mul_pos hE hh, sq_nonneg c1, sq_nonneg c2, sq_nonneg (c1 - 1), sq3_mul, sq3_pos, sq3_lo, sq3_hi, mul_pos hB sq3_pos, mul_pos hE sq3_pos, mul_pos hh sq3_pos, congrArg (· * c1) sq3_mul, congrArg (· * c2) sq3_mul, congrArg (· * h) sq3_mul, congrArg (· * (c1 * c1)) sq3_mul, congrArg (· * (c2 * c2)) sq3_mul, congrArg (· * (c1 * c2)) sq3_mul]
  · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
    simp only [t5Pts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tf0_apply, latR_t5B, vadd_eq_add, r0, r1, r2] <;> first | linarith [sq3_pos, hB, hE, hD, hh] | nlinarith [hB.le, hE.le, hD.le, hh.le, mul_pos hB hE, mul_pos hB hD, mul_pos hE hD, mul_pos hB hh, mul_pos hE hh, sq_nonneg c1, sq_nonneg c2, sq_nonneg (c1 - 1), sq3_mul, sq3_pos, sq3_lo, sq3_hi, mul_pos hB sq3_pos, mul_pos hE sq3_pos, mul_pos hh sq3_pos, congrArg (· * c1) sq3_mul, congrArg (· * c2) sq3_mul, congrArg (· * h) sq3_mul, congrArg (· * (c1 * c1)) sq3_mul, congrArg (· * (c2 * c2)) sq3_mul, congrArg (· * (c1 * c2)) sq3_mul]

set_option maxHeartbeats 24000000 in
theorem t5_near_1_0_8 (hB : 0 < sq3 * c1 + c2) (hE : 0 < -(sq3 * c1 + 3 * c2)) (hD : 0 < sq3 * (c1 ^ 2 - c1 + c2 ^ 2) + c2) (hh : 0 < h) (x : Fin 3 → ℤ) (h0 : x 0 = 1) (h1 : x 1 = 1) (h2 : x 2 = 0) :
    volume (tf1 '' t5 c1 c2 h ∩ (latR (t5B c1 c2 h) x +ᵥ tf0 '' t5 c1 c2 h)) = 0 := by
  have r0 : (x 0 : ℝ) = (1 : ℝ) := by exact_mod_cast h0
  have r1 : (x 1 : ℝ) = (1 : ℝ) := by exact_mod_cast h1
  have r2 : (x 2 : ℝ) = 0 := by exact_mod_cast h2
  simp only [t5, image_hull, ← convexHull_vadd]
  refine sep_null !₂[sq3*c1/2 + c2/2, -c1/2 + sq3*c2/2 + 1, 0] (ne_zero_of_coord 0 (ne_of_gt (by simp; nlinarith [hB.le, hE.le, hD.le, hh.le, mul_pos hB hE, mul_pos hB hD, mul_pos hE hD, mul_pos hB hh, mul_pos hE hh, sq_nonneg c1, sq_nonneg c2, sq_nonneg (c1 - 1), sq3_mul, sq3_pos, sq3_lo, sq3_hi, mul_pos hB sq3_pos, mul_pos hE sq3_pos, mul_pos hh sq3_pos, congrArg (· * c1) sq3_mul, congrArg (· * c2) sq3_mul, congrArg (· * h) sq3_mul, congrArg (· * (c1 * c1)) sq3_mul, congrArg (· * (c2 * c2)) sq3_mul, congrArg (· * (c1 * c2)) sq3_mul]))) (3*sq3*c1^2/2 + 3*sq3*c2^2/2 + 3*c2) ?_ ?_
  · rintro _ ⟨v, hv, rfl⟩
    simp only [t5Pts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tf1_apply] <;> first | linarith [sq3_pos, hB, hE, hD, hh] | nlinarith [hB.le, hE.le, hD.le, hh.le, mul_pos hB hE, mul_pos hB hD, mul_pos hE hD, mul_pos hB hh, mul_pos hE hh, sq_nonneg c1, sq_nonneg c2, sq_nonneg (c1 - 1), sq3_mul, sq3_pos, sq3_lo, sq3_hi, mul_pos hB sq3_pos, mul_pos hE sq3_pos, mul_pos hh sq3_pos, congrArg (· * c1) sq3_mul, congrArg (· * c2) sq3_mul, congrArg (· * h) sq3_mul, congrArg (· * (c1 * c1)) sq3_mul, congrArg (· * (c2 * c2)) sq3_mul, congrArg (· * (c1 * c2)) sq3_mul]
  · rintro _ ⟨_, ⟨v, hv, rfl⟩, rfl⟩
    simp only [t5Pts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [inner3] <;> simp [tf0_apply, latR_t5B, vadd_eq_add, r0, r1, r2] <;> first | linarith [sq3_pos, hB, hE, hD, hh] | nlinarith [hB.le, hE.le, hD.le, hh.le, mul_pos hB hE, mul_pos hB hD, mul_pos hE hD, mul_pos hB hh, mul_pos hE hh, sq_nonneg c1, sq_nonneg c2, sq_nonneg (c1 - 1), sq3_mul, sq3_pos, sq3_lo, sq3_hi, mul_pos hB sq3_pos, mul_pos hE sq3_pos, mul_pos hh sq3_pos, congrArg (· * c1) sq3_mul, congrArg (· * c2) sq3_mul, congrArg (· * h) sq3_mul, congrArg (· * (c1 * c1)) sq3_mul, congrArg (· * (c2 * c2)) sq3_mul, congrArg (· * (c1 * c2)) sq3_mul]

set_option maxHeartbeats 24000000 in
theorem t5_null_1_0 (hB : 0 < sq3 * c1 + c2) (hE : 0 < -(sq3 * c1 + 3 * c2)) (hD : 0 < sq3 * (c1 ^ 2 - c1 + c2 ^ 2) + c2) (hh : 0 < h) (x : Fin 3 → ℤ) :
    volume (tf1 '' t5 c1 c2 h ∩ (latR (t5B c1 c2 h) x +ᵥ tf0 '' t5 c1 c2 h)) = 0 := by
  by_cases hfar : 2 ≤ x 0 ∨ x 0 ≤ -2 ∨ 2 ≤ x 1 ∨ x 1 ≤ -2 ∨ 1 ≤ x 2 ∨ x 2 ≤ -1
  · exact t5_far hB hE hD hh (tf1_box hB hE hD hh) (tf0_box hB hE hD hh) hfar
  obtain ⟨a, ha⟩ : ∃ a, x 0 = a := ⟨_, rfl⟩
  obtain ⟨b, hb⟩ : ∃ b, x 1 = b := ⟨_, rfl⟩
  have hc : x 2 = 0 := by omega
  rw [ha, hb] at hfar
  have ba0 : -1 ≤ a := by omega
  have ba1 : a ≤ 1 := by omega
  have bb0 : -1 ≤ b := by omega
  have bb1 : b ≤ 1 := by omega
  interval_cases a <;> interval_cases b <;> first | omega | exact t5_near_1_0_0 hB hE hD hh x ha hb hc | exact t5_near_1_0_1 hB hE hD hh x ha hb hc | exact t5_near_1_0_2 hB hE hD hh x ha hb hc | exact t5_near_1_0_3 hB hE hD hh x ha hb hc | exact t5_near_1_0_4 hB hE hD hh x ha hb hc | exact t5_near_1_0_5 hB hE hD hh x ha hb hc | exact t5_near_1_0_6 hB hE hD hh x ha hb hc | exact t5_near_1_0_7 hB hE hD hh x ha hb hc | exact t5_near_1_0_8 hB hE hD hh x ha hb hc

end TypeFive

end GoldbergRevisited
