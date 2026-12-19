import HeptaFormula.Formulas
import HeptaFormula.Cube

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
-- the theorems for every shell: each used on a changed formula must fail
-- octahedron, every n (R1, R2): odd sum to 2n+1 in place of 2n+3
theorem c_oct_all : a1 octahedron 3 = 4 * (1 + phiSum 2 (3 + 1) isEven + phiSum 3 (2 * 3 + 1) isOdd) := by rw [octahedron_formula_all]; decide +kernel
theorem c_oct_all2 : a2 octahedron 3 = 4 * (1 + phiSum 2 (3 + 1) isEven + phiSum 3 (2 * 3 + 1) isOdd) := by rw [octahedron_formula_all_R2]; decide +kernel
-- tetrahedron, every n (R1, R2): without the bottom-face sum
theorem c_tet_all : a1 tetrahedron 4 = 3 * (1 + psi 4) := by rw [tetrahedron_formula_all]; decide +kernel
theorem c_tet_all2 : a2 tetrahedron 4 = 3 * (1 + psi 4) := by rw [tetrahedron_formula_all_R2]; decide +kernel
-- cube, every n (R1, R2): φ(m)/4 in place of the quarter count
theorem c_cube_all : a1 cube 3 = 6 * (1 + phiSum 2 (2 * 3 + 3) anyM) + 3 * phiSum (2 * 3 + 5) (4 * 3 + 5) isOdd := by rw [cube_formula_all]; decide +kernel
theorem c_cube_all2 : a2 cube 3 = 6 * (1 + phiSum 2 (2 * 3 + 3) anyM) + 3 * phiSum (2 * 3 + 5) (4 * 3 + 5) isOdd := by rw [cube_formula_all_R2]; decide +kernel
-- presence rules: a sum outside the rule (octahedron: 6 even > n + 1 = 4; tetrahedron: 6 is not 2n mod 6 at n = 4;
-- cube: (2, 5) at n = 1 has its even entry not divisible by 4)
theorem c_presO : presO 3 6 := by decide +kernel
theorem c_presT : presT 4 6 := by decide +kernel
theorem c_presC : presC 1 2 5 := by decide +kernel
-- card_sector: the reduced pairs with p + q ≤ 5 number φ(2) + … + φ(5) = 9, not 8
theorem c_sector : (sector 5 (fun m => m ≤ 5)).card = 8 := by decide +kernel
-- key2_eq_iff, secKey_eq_iff: different directions have different keys
theorem c_key2 : key2 1 2 = key2 2 1 := by decide +kernel
theorem c_secKey : secKey Ms3 (1, 0) = secKey Ms3 (0, 1) := by decide +kernel
-- quarter count (card_S2a_fiber): quarter 9 = 2 (r = 1, 2), not φ(9)/4
theorem c_quarter : quarter 9 = 1 := by decide +kernel

end HeptaFormula
