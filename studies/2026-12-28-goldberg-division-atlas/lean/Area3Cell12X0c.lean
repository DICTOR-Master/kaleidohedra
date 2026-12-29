import Area3Cell12X0b
/-! `Area3Cell12X0`, part c (see part a). -/
namespace GoldbergRevisited
open Set

theorem c12x0Cert_row3 : c12x0Cert.sepRow ⟨3, by decide⟩ = true := by decide +kernel

theorem c12x0Cert_row4 : c12x0Cert.sepRow ⟨4, by decide⟩ = true := by decide +kernel

theorem c12x0Cert_row5 : c12x0Cert.sepRow ⟨5, by decide⟩ = true := by decide +kernel

/-- **the certificate checks** (assembled from its parts, `Cert.check_of_rows`, so that each kernel evaluation stays small) -/
theorem c12x0Cert_check : c12x0Cert.check = true :=
  Cert.check_of_rows c12x0Cert_rest (fun ⟨i, hi⟩ => by
    have hi' : i < 6 := hi
    interval_cases i
    exacts [c12x0Cert_row0, c12x0Cert_row1, c12x0Cert_row2, c12x0Cert_row3, c12x0Cert_row4, c12x0Cert_row5])

/-- **a member of Goldberg's 12-X-0**: P = (1/5, 1/3, 7/15) off the medians, d = L = 3/2; triangle `E₁ = 0`, `E₂ = (1, -1, 0)`, `E₃ = (1, 0, -1)`, heights along
`(1, 1, 1)` -/
def cell12X0 : Set Space := c12x0Cert.piece

/-- **this member of 12-X-0 fills space** -/
theorem area3_12X0 : FillsSpace cell12X0 := Cert.fillsSpace c12x0Cert_check

#print axioms area3_12X0

end GoldbergRevisited
