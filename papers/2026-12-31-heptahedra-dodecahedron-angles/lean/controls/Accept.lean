import DodAngles.Real
import DodAngles.AxisCones
import DodAngles.Presence
import DodAngles.PartialTotient
/-! Positive twins of the negative controls: every `example` below must be ACCEPTED. -/
open HeptaAngles HeptaFormula HeptaFormula.Dod DodAngles

example : DodAngles.X 1 = 36 := dodecahedron_X_one
example : axisG.all (fun g => axisG.all (fun g2 => decide (g2 = g) || sepP g g2 || sepP g2 g || irr g g2)) = true :=
  cert_pairs
example : (axKeys 1 ∪ bdKeys).card = 12 * psi 1 + 6 := axis_classes_distinct
example : midT.all cert4 = true := cert4_all
example : (2, 2, 2) ∈ HeptaAngles.wcoef 1 := by decide
example : (1, 4, 0) ∈ HeptaAngles.wcoef 1 := by decide
example : coprimeUpTo 10 12 = 3 := by decide
example : (covL 1).length = fDb 1 := covL_length (by norm_num)
