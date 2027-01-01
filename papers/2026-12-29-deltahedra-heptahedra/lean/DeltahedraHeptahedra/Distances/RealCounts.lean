/-
The J13 and J84 results of J13.lean and J84Growth.lean as counts of real squared distances (Field.lean).
Study 2027-01-01-heptahedra-distance-formulas (DICTO's heptahedra; with Claude, Anthropic).
-/
import DeltahedraHeptahedra.Distances.Field
import DeltahedraHeptahedra.Distances.J84Growth
open Finset HeptaPyr DeltaHepta

namespace DeltaDist

/-- **J13: dist(n) + δ(n) = M(n) = (9n² + 38n + 24 + [n odd])/4, for the real squared distances.** -/
theorem real_J13 {c : ℝ} (hc : c ≠ 0) (n : ℕ) :
    4 * (rdistJ13 c n + deltaJ13 n) = 9 * n ^ 2 + 38 * n + 24 + n % 2 := by
  rw [rdistJ13_eq hc, four_distJ13_add_delta]

/-- **J84: the number of real squared distances is not a quasi-polynomial.** -/
theorem real_J84_not_quasiPoly {c q : ℝ} (hc : c ≠ 0) (hq : 2 * q ^ 3 + 11 * q ^ 2 + 4 * q - 1 = 0) :
    ¬ IsQuasiPoly (fun n => (rdistJ84 c q n : ℚ)) := by
  simp only [rdistJ84_eq hc hq]; exact distJ84_not_quasiPoly

end DeltaDist
