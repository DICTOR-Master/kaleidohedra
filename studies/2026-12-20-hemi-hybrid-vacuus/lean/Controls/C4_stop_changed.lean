import HybridHemi

/-! CONTROL (must NOT compile). The pentagon stop changed to (√5 - 1)/3, with the true proof. -/
open HybridHemi Real

theorem stop_icosiPent_ctrl (t : ℝ) (h0 : 0 ≤ t) (h1 : t ≤ 1) :
    t ^ 2 * ((400 + 160 * √5) / 5 ^ 2) - 2 * t * ((80 + 32 * √5) / 5) + (24 + 8 * √5) = 16 ↔
      t = (√5 - 1) / 3 := by
  have hs : √5 ^ 2 = 5 := Real.sq_sqrt (by norm_num)
  have h5 : √5 < 3 := (Real.sqrt_lt' (by norm_num)).2 (by norm_num)
  have hid : ∀ t : ℝ,
      t ^ 2 * ((400 + 160 * √5) / 5 ^ 2) - 2 * t * ((80 + 32 * √5) / 5) + (24 + 8 * √5) - 16 =
        ((400 + 160 * √5) / 5 ^ 2) * ((t - (√5 - 1) / 2) * (t - (5 - √5) / 2)) := by
    intro t; linear_combination (4 * (2 * √5 - 7) / 5) * hs
  have hα : 0 < (400 + 160 * √5) / 5 ^ 2 := by positivity
  constructor
  · intro h
    have h' := hid t
    rw [h, sub_self] at h'
    rcases mul_eq_zero.1 ((mul_eq_zero.1 h'.symm).resolve_left hα.ne') with h'' | h''
    · linarith
    · linarith
  · intro ht
    subst ht
    have := hid ((√5 - 1) / 2)
    rw [sub_self, zero_mul, mul_zero] at this
    linarith

