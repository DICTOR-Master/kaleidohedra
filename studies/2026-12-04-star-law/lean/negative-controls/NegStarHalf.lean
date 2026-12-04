-- NEGATIVE CONTROL (must FAIL to compile): the corner cut at a half (a + b + c ≤ 1/2) is not the one-third homothety.
import DictoHeptahedra

open DictoHeptahedraProof

def cornerHalf {V : Type*} [AddCommGroup V] [Module ℝ V] (v P₁ P₂ P₃ : V) : Set V :=
  {x | ∃ a b c : ℝ, 0 ≤ a ∧ 0 ≤ b ∧ 0 ≤ c ∧ a + b + c ≤ 1 / 2 ∧ x = v + a • (P₁ - v) + b • (P₂ - v) + c • (P₃ - v)}

theorem neg_half {V : Type*} [AddCommGroup V] [Module ℝ V] (v P₁ P₂ P₃ : V) :
    cornerHalf v P₁ P₂ P₃ = third v '' tetra v P₁ P₂ P₃ := by
  ext x; constructor
  · rintro ⟨a, b, c, ha, hb, hc, hs, rfl⟩
    refine ⟨v + (3 * a) • (P₁ - v) + (3 * b) • (P₂ - v) + (3 * c) • (P₃ - v),
      ⟨3 * a, 3 * b, 3 * c, by linarith, by linarith, by linarith, by linarith, rfl⟩, ?_⟩
    simp only [third]; module
  · rintro ⟨y, ⟨a, b, c, ha, hb, hc, hs, rfl⟩, rfl⟩
    refine ⟨a / 3, b / 3, c / 3, by positivity, by positivity, by positivity, by linarith, ?_⟩
    simp only [third]; module
