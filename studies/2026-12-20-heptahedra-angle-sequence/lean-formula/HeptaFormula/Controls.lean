import HeptaFormula.Formulas

/-!
# Controls: every theorem `c_…` below must fail

One wrong variant per theorem group; the build of this file must report an error at each. With Claude (Anthropic).
-/

open HeptaAngles

namespace HeptaFormula

-- red_eq_iff: without reducing, proportional pairs are different pairs
theorem c_red : ((2, 4) : ℕ × ℕ) = (1, 2) := by decide +kernel
-- card_coprime_pairs needs m ≥ 2: at m = 1 the count is 0, φ(1) = 1
theorem c_pairs : ((Finset.range 1).filter (fun p => 1 ≤ p ∧ Nat.Coprime p (1 - p))).card = Nat.totient 1 := by decide +kernel
-- octahedron: odd sum to 2n+1 in place of 2n+3
theorem c_oct : 4 * (1 + phiSum 2 (3 + 1) isEven + phiSum 3 (2 * 3 + 1) isOdd) = 88 := by decide +kernel
-- tetrahedron: without the bottom-face sum
theorem c_tet : 3 * (1 + psi 4) = 108 := by decide +kernel
-- cube: φ(m)/4 in place of the quarter count
theorem c_cube : 6 * (1 + phiSum 2 (2 * 3 + 3) anyM) + 3 * phiSum (2 * 3 + 5) (4 * 3 + 5) isOdd = 300 := by decide +kernel
-- icosahedron R1: without the 3 | n term
theorem c_ico : fI2 3 + 10 * (2 * (3 * 3 / 4) + 1 - 3) = 500 := by decide +kernel
-- icosahedron R2: the R1 formula
theorem c_ico2 : fI 2 = 290 := by decide +kernel
-- dodecahedron: the structural count is NOT the term from shell 2 on
theorem c_dod : fD 2 = 1140 := by decide +kernel
theorem c_dod2 : fD2 3 = 1860 := by decide +kernel

end HeptaFormula
