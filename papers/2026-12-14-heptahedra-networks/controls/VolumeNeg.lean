import DictoHeptahedra.Volume
namespace DictoHeptahedra.Shadow
open Real Lift Props Tied Walls MeasureTheory
theorem half_cells_ne_neg (k p q : ℕ) :
    (k : ℝ) * ((8 / 27) * (3 + √5) / 2) ≠ p * ((8 / 27) * (3 + √5)) + q * ((8 / 27) * (1 + √5)) := by
  intro h
  obtain ⟨e1, e2⟩ := Seams.int_sqrt5 (a := 3 * (k : ℤ) - 6 * p - 2 * q) (b := (k : ℤ) - 2 * p - 2 * q)
    (by push_cast; linarith)
  omega

end DictoHeptahedra.Shadow
