import HybridHemi

/-! CONTROL (must NOT compile). The antiprism neighbour lemma for n ≥ 3 (includes the octahedron), with the true proof. -/
namespace HybridHemi
open Real

lemma nbr_in_plane_ctrl {n : ℕ} (hn : 3 ≤ n) {h : ℝ} (hh : 0 < h) {x : ℝ × ℝ × ℝ}
    (hx : AEdgeU n h (top n h 0) x) (hp : det3R (top n h 0) (top n h 1) x = 0) :
    x = top n h 1 := by
  have hn' : (3 : ℝ) ≤ n := by exact_mod_cast hn
  have hθ : 0 < π / n := div_pos pi_pos (by linarith)
  have hθ4 : π / n ≤ π / 4 := by
    rw [div_le_div_iff₀ (by linarith) (by norm_num)]; nlinarith [pi_pos]
  have hsin : 0 < sin (π / n) := sin_pos_of_pos_of_lt_pi hθ (by linarith [pi_pos])
  have hcos : 0 < cos (π / n) := cos_pos_of_mem_Ioo ⟨by linarith, by linarith [pi_pos]⟩
  have hcos2 : 0 ≤ cos (2 * (π / n)) := cos_nonneg_of_mem_Icc ⟨by linarith, by linarith [pi_pos]⟩
  have hcos3 : cos (3 * (π / n)) < cos (π / n) :=
    cos_lt_cos_of_nonneg_of_le_pi hθ.le (by linarith [pi_pos]) (by linarith)
  have hT : det3R (top n h 0) (top n h 1) (top n h (-1)) ≠ 0 := by
    rw [det_t0t1, top_neg_one_eq]
    dsimp only
    have : 0 < h * (cos (π / n) - cos (3 * (π / n))) := mul_pos hh (by linarith)
    nlinarith [mul_pos hsin this]
  have hB0 : det3R (top n h 0) (top n h 1) (bot n h 0) ≠ 0 := by
    rw [det_t0t1, bot_zero_eq]
    dsimp only
    have : 0 < h * (cos (π / n) + 1) := mul_pos hh (by linarith)
    nlinarith [mul_pos hsin this]
  have hB1 : det3R (top n h 0) (top n h 1) (bot n h (-1)) ≠ 0 := by
    rw [det_t0t1, bot_neg_one_eq]
    dsimp only
    have : 0 < h * (cos (π / n) + cos (2 * (π / n))) := mul_pos hh (by linarith)
    nlinarith [mul_pos hsin this]
  have zt : ∀ k, top n h 0 ≠ bot n h k := by
    intro k e
    have := congrArg (fun p => p.2.2) e
    simp only [top, bot] at this
    linarith
  rcases hx with ⟨k, hk⟩ | ⟨k, hk⟩
  · rcases hk with ⟨e1, e2⟩ | ⟨e1, e2⟩ | ⟨e1, e2⟩ | ⟨e1, e2⟩
    · exact e2.trans (top_shift e1.symm).1
    · exact absurd e1 (zt k)
    · rw [e2, (top_shift e1.symm).2.2.1] at hp; exact absurd hp hB0
    · rw [e2, (top_shift e1.symm).2.2.2] at hp; exact absurd hp hB1
  · rcases hk with ⟨e1, e2⟩ | ⟨e1, e2⟩ | ⟨e1, e2⟩ | ⟨e1, e2⟩
    · have := (top_shift (k := k + 1) e2.symm).2.1
      rw [add_sub_cancel_right] at this
      rw [e1, this] at hp; exact absurd hp hT
    · exact absurd e2 (zt (k + 1))
    · exact absurd e2 (zt k)
    · exact absurd e2 (zt (k - 1))

end HybridHemi
