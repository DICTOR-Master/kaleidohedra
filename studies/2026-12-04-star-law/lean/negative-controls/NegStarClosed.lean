-- NEGATIVE CONTROL (must FAIL to compile): disjointness claimed for the closed cones (coefficients ≥ 0) instead of the
-- open ones. Neighbouring corners share their walls, so the statement is false; the proof of `starCone_facts` fails.
import DictoHeptahedra

open DictoHeptahedraProof

def closedCone (i : SIdx) : Set (Fin 3 → ℝ) :=
  {x | ∃ a b c : ℝ, 0 ≤ a ∧ 0 ≤ b ∧ 0 ≤ c ∧ x = a • toR (ZcZ i) + b • toR (BcZ i) + c • toR (CcZ i)}

theorem neg_facts (i : SIdx) (x : Fin 3 → ℝ) (h : x ∈ closedCone i) :
    (∀ t, 0 < (sgz (i.2.1 t) : ℝ) * x t) := by
  obtain ⟨m, s, o⟩ := i
  obtain ⟨a, b, c, ha, hb, hc, rfl⟩ := h
  intro t
  fin_cases t <;> fin_cases m <;> cases o <;> simp [ZcZ, BcZ, CcZ, toR] at * <;> (try ring_nf) <;>
    (try simp only [sgz_sq, one_mul, mul_one]) <;> linarith
