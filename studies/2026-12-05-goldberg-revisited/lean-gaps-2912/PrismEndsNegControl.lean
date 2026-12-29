import GoldbergRevisited.ChiralPrismControls
/-! Negative controls: every example below must FAIL. -/
open GoldbergRevisited Multi
-- a right prism is not covered by the chirality theorem
example : ¬ Achiral (goldberg5I 4 1 3 0 0 3) :=
  goldberg5I_chiral _ _ _ _ _ _ (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num)
    (by norm_num)
-- an isosceles oblique prism with the lateral edge in the mirror plane is not covered
example : ¬ Achiral (goldberg5I 5 3 4 1 (1 / 2) 1) :=
  goldberg5I_chiral _ _ _ _ _ _ (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num)
    (by norm_num)
-- the representative is not achiral
example : Achiral (goldberg5I 4 1 3 1 1 3) :=
  (goldberg5I_achiral_iff _ _ _ _ _ _ (by norm_num) (by norm_num) (by norm_num)).mpr (by norm_num)
-- the twelve maps without injectivity, claimed
example : ∀ p0 p1 p3 p4 : Fin 6, (∀ k, uz p4 k + uz p0 k = uz p1 k + uz p3 k) → p0 ≠ p1 := by decide +kernel
-- the achiral member of 5-XIII-0 as the end k = 0 of 5-XIII-1
example : ¬ Achiral (goldberg5XIII1 (√2 / 4) (3 * √2 / 4) 0) :=
  goldberg5XIII1_chiral_closed _ _ _ (by positivity) (by positivity) le_rfl (by positivity) (by simp) (by simp)
-- the achiral member of 5-XIV-0 as the end f = 0 of 5-XIV-1
example : ¬ Achiral (goldberg5XIV1 (√2 / 4) (√2 / 4) 0) :=
  goldberg5XIV1_chiral_closed _ _ _ (by positivity) (by positivity) (by positivity) le_rfl (by simp)
-- the end k = 0 on the whole line h = 3a, claimed to pass
example : chkT5 gL cpM5XIII0L wM5XIII0L bxM5XIII1khL (.leaf []) = true := by decide +kernel
