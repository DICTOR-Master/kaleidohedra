import DodAngles.Real
import DodAngles.AxisCones
import DodAngles.Presence
import DodAngles.PartialTotient
/-! Negative controls: every `example` below must be REJECTED (an error each). -/
open HeptaAngles HeptaFormula HeptaFormula.Dod DodAngles

-- C1. Theorem 2 without X: a(1) = F(1) (X(1) = 36, not 0).
example : DodAngles.X 1 = 0 := by rw [dodecahedron_X_one]
-- C2. The bound is not the count at shell 1: a(1) = F(1) claimed through the identity.
example : (HeptaShells.angleCount HeptaShells.dodecahedron 1 : ℤ) = HeptaShells.dodecahedronBound 1 := by
  rw [dodecahedron_identity (by norm_num), dodecahedron_X_one]; norm_num
-- C3. Lemma 3 with the irrationality certificate left out: separation alone does not settle the 6 same-sector pairs.
example : axisG.all (fun g => axisG.all (fun g2 => decide (g2 = g) || sepP g g2 || sepP g2 g)) = true := by
  decide +kernel
-- C4. Lemma 3 with one class too few.
example : (axKeys 1 ∪ bdKeys).card = 12 * psi 1 + 5 := by rw [axis_classes_distinct]
-- C5. Lemma 4 claimed for the 12 axis cones (false there: their rays differ only by the axis corner).
example : axT.all cert4 = true := by decide +kernel
-- C6. Lemma 4's finite fact with the mirror condition dropped from the segment case
--     (claims the twelve cones of types 2, 5, 6, 9 have no special-plane triple at all).
example : midT.all (fun T => (decide (0 < (eVec T).1) && decide (0 < (eVec T).2.1) && decide (0 < (eVec T).2.2)) ||
    (decide ((eVec T).1 < 0) && decide ((eVec T).2.1 < 0) && decide ((eVec T).2.2 < 0)) ||
    (decide ((eVec T).1 = 0) && decide ((eVec T).2.1 = 0)) || (decide ((eVec T).1 = 0) && decide ((eVec T).2.2 = 0)))
    = true := by decide +kernel
-- C7. Proposition 2 without the clause `s ∣ n + 2` (all entries positive): (2, 2, 2) is present at shell 1.
example : (2, 2, 2) ∉ HeptaAngles.wcoef 1 := by decide
-- C8. Proposition 2 without the clause `s ∣ 2n + 3`: the wall ray (1, 4, 0), level 5, at whole shell 1
--     (5 divides 2·1 + 3 = 5 and none of 1, 2, 3) is a corner of whole shell 1 (one odd entry, sum 5).
example : (1, 4, 0) ∉ HeptaAngles.wcoef 1 := by decide
-- C9. Lemma 6: a wrong value of the partial count (r = 1, 5, 7 are prime to 12 below 10).
example : coprimeUpTo 10 12 = 4 := by decide
-- C10. Theorem 2: the list of covering rays one entry shorter than F(n).
example : (covL 1).length = fDb 1 - 1 := by rw [covL_length (by norm_num)]; decide
