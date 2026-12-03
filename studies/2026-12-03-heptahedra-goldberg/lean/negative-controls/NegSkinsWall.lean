-- NEGATIVE CONTROL (must FAIL to compile): the wall lemma with the neighbour's third step allowed in the wall plane
-- (0 ≤ γ instead of 0 < γ). Then a point of the neighbouring cone off the wall can coincide with a wall point of this cone,
-- and the coordinates need not agree. Expected: error at the step y₂ = 0.
import DictoHeptahedra.Skins

open DictoHeptahedraProof

variable {V : Type*} [AddCommGroup V] [Module ℝ V]

lemma neg_wall_meet (o a b c : V) (hind : ∀ s t r : ℝ, s • a + t • b + r • c = 0 → s = 0 ∧ t = 0 ∧ r = 0)
    {α β γ : ℝ} (hγ : 0 ≤ γ) {x y : Pt3} (hx : 0 ≤ x 2) (hy : 0 ≤ y 2)
    (h : coordMap o a b c x = coordMap o a b (α • a + β • b - γ • c) y) : x = y ∧ x 2 = 0 := by
  have h0 : (x 0 - y 0 - α * y 2) • a + (x 1 - y 1 - β * y 2) • b + (x 2 + γ * y 2) • c = 0 := by
    have := sub_eq_zero.mpr h
    rw [← this]; simp only [coordMap]; module
  obtain ⟨e0, e1, e2⟩ := hind _ _ _ h0
  have hgy : 0 ≤ γ * y 2 := mul_nonneg hγ hy
  have hx2 : x 2 = 0 := by linarith
  have hy2 : y 2 = 0 := by nlinarith
  rw [hy2, mul_zero, sub_zero] at e0 e1
  refine ⟨funext fun l => ?_, hx2⟩
  rcases fin3_cases l with rfl | rfl | rfl
  · linarith
  · linarith
  · rw [hx2, hy2]
