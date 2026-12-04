-- NEGATIVE CONTROL (must FAIL to compile): the cover claimed for |x₀| + |x₁| + |x₂| ≤ 3 instead of 2. The corners reach
-- only to 2 along the axes (the point (3, 0, 0) is outside the star), so the statement is false; the proof fails at the
-- bound a + b + c ≤ 1/3.
import DictoHeptahedra

open DictoHeptahedraProof

theorem neg_cover (x : Fin 3 → ℝ) (hx : |x 0| + |x 1| + |x 2| ≤ 3) : ∃ i : SIdx, x ∈ starCorner i := by
  set s : Fin 3 → Bool := fun t => decide (0 ≤ x t) with hs
  have key : ∀ t, x t = (sgz (s t) : ℝ) * |x t| := by
    intro t; by_cases h : 0 ≤ x t
    · simp [hs, h, sgz, abs_of_nonneg h]
    · simp [hs, h, sgz, abs_of_neg (not_le.mp h)]
  have k0 := key 0; have k1 := key 1; have k2 := key 2
  have a0 := abs_nonneg (x 0); have a1 := abs_nonneg (x 1); have a2 := abs_nonneg (x 2)
  -- the coordinate reaching furthest
  rcases le_total (|x 1|) (|x 0|) with h10 | h01 <;> rcases le_total (|x 2|) (|x 0|) with h20 | h02 <;>
    rcases le_total (|x 2|) (|x 1|) with h21 | h12
  all_goals first
    | (by_cases ho : |x 1| + |x 2| ≤ |x 0|
       · refine ⟨(0, s, true), (|x 0| - |x 1| - |x 2|) / 6, |x 1| / 6, |x 2| / 6, by linarith, by positivity,
           by positivity, by linarith, ?_⟩
         funext t; fin_cases t <;> simp [ZcZ, BcZ, CcZ, toR] <;> linarith
       · refine ⟨(0, s, false), (|x 1| + |x 2| - |x 0|) / 3, (|x 0| - |x 2|) / 6, (|x 0| - |x 1|) / 6, by linarith,
           by linarith, by linarith, by linarith, ?_⟩
         funext t; fin_cases t <;> simp [ZcZ, BcZ, CcZ, toR] <;> linarith)
    | (by_cases ho : |x 2| + |x 0| ≤ |x 1|
       · refine ⟨(1, s, true), (|x 1| - |x 2| - |x 0|) / 6, |x 2| / 6, |x 0| / 6, by linarith, by positivity,
           by positivity, by linarith, ?_⟩
         funext t; fin_cases t <;> simp [ZcZ, BcZ, CcZ, toR] <;> linarith
       · refine ⟨(1, s, false), (|x 2| + |x 0| - |x 1|) / 3, (|x 1| - |x 0|) / 6, (|x 1| - |x 2|) / 6, by linarith,
           by linarith, by linarith, by linarith, ?_⟩
         funext t; fin_cases t <;> simp [ZcZ, BcZ, CcZ, toR] <;> linarith)
    | (by_cases ho : |x 0| + |x 1| ≤ |x 2|
       · refine ⟨(2, s, true), (|x 2| - |x 0| - |x 1|) / 6, |x 0| / 6, |x 1| / 6, by linarith, by positivity,
           by positivity, by linarith, ?_⟩
         funext t; fin_cases t <;> simp [ZcZ, BcZ, CcZ, toR] <;> linarith
       · refine ⟨(2, s, false), (|x 0| + |x 1| - |x 2|) / 3, (|x 2| - |x 1|) / 6, (|x 2| - |x 0|) / 6, by linarith,
           by linarith, by linarith, by linarith, ?_⟩
         funext t; fin_cases t <;> simp [ZcZ, BcZ, CcZ, toR] <;> linarith)

