import Area3Cell12Xb
/-! `Area3Cell12X`, part c (see part a). -/
namespace GoldbergRevisited
open Set

theorem c12xCert_row3 : c12xCert.sepRow ⟨3, by decide⟩ = true := by decide +kernel

theorem c12xCert_row4 : c12xCert.sepRow ⟨4, by decide⟩ = true := by decide +kernel

theorem c12xCert_row5 : c12xCert.sepRow ⟨5, by decide⟩ = true := by decide +kernel

/-- **the certificate checks** (assembled from its parts, `Cert.check_of_rows`, so that each kernel evaluation stays small) -/
theorem c12xCert_check : c12xCert.check = true :=
  Cert.check_of_rows c12xCert_rest (fun ⟨i, hi⟩ => by
    have hi' : i < 6 := hi
    interval_cases i
    exacts [c12xCert_row0, c12xCert_row1, c12xCert_row2, c12xCert_row3, c12xCert_row4, c12xCert_row5])

/-- **a member of Goldberg's 12-X**: P = (1/5, 1/3, 7/15) off the medians, L = 3, d = 1/2; triangle `E₁ = 0`, `E₂ = (1, -1, 0)`, `E₃ = (1, 0, -1)`, heights along
`(1, 1, 1)` -/
def cell12X : Set Space := c12xCert.piece

/-- **this member of 12-X fills space** -/
theorem area3_12X : FillsSpace cell12X := Cert.fillsSpace c12xCert_check

#print axioms area3_12X

end GoldbergRevisited
