import DehnTable.Kit47Units
/-! Controls that MUST FAIL to compile (each `example` is a wrong statement; the log must show one error each). -/
open DehnCanon.Library DehnTable DehnTable.Kit47 DictoNesting.Mix057

-- 1. Euclid's roof with the wrong coefficient (−4 instead of −5)
example : dehnSet roof = (-4 : ℝ) ⊗ₜ[ℚ] (Submodule.Quotient.mk wordAlpha : Angle) := by rw [dehn_roof]

-- 2. the Admiral Cap without its tetrahedral part
example : dehnSet (capHalf 0) + dehnSet (capHalf 1) =
    (5 : ℝ) ⊗ₜ[ℚ] (Submodule.Quotient.mk wordAlpha : Angle) +
      (10 : ℝ) ⊗ₜ[ℚ] (Submodule.Quotient.mk wordBeta : Angle) := by rw [dehn_admiralCap]

-- 3. the octet slab with three half octahedra instead of four
example : (4 : ℝ) • dehnSet tetraSet + (3 : ℝ) • dehnSet halfOct = 0 := by
  rw [dehnSet_tetra_tet, dehn_halfOct, eT, eT]; module

-- 4. the icosahedron slab with six Q′ instead of eight
example : dehnSet icosa + (6 : ℝ) • (dehnSet (capHalf 0) + dehnSet (capHalf 1)) + (6 : ℝ) • dehnSet pyrQp = 0 := by
  rw [dehn_icosa, dehn_admiralCap, dehn_Qp, eT]; simp only [tT, tA, tB]; module

-- 5. the dodecahedron itself balanced (no bridges needed)
example : dehnSet dodeca = 0 := by rw [dehn_dodeca]
