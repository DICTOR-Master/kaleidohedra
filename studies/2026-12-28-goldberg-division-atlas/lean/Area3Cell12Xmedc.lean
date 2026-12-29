import Area3Cell12Xmedb
/-! `Area3Cell12Xmed`, part c (see part a). -/
namespace GoldbergRevisited
open Set

theorem c12xmCert_row3 : c12xmCert.sepRow ⟨3, by decide⟩ = true := by decide +kernel

theorem c12xmCert_row4 : c12xmCert.sepRow ⟨4, by decide⟩ = true := by decide +kernel

theorem c12xmCert_row5 : c12xmCert.sepRow ⟨5, by decide⟩ = true := by decide +kernel

/-- **the certificate checks** (assembled from its parts, `Cert.check_of_rows`, so that each kernel evaluation stays small) -/
theorem c12xmCert_check : c12xmCert.check = true :=
  Cert.check_of_rows c12xmCert_rest (fun ⟨i, hi⟩ => by
    have hi' : i < 6 := hi
    interval_cases i
    exacts [c12xmCert_row0, c12xmCert_row1, c12xmCert_row2, c12xmCert_row3, c12xmCert_row4, c12xmCert_row5])

/-- **a member of Goldberg's 12-X**: P = (1/4, 1/2, 1/4) on a median (the union of four 7-XXIX-1), L = 2, d = 1; triangle `E₁ = 0`, `E₂ = (1, -1, 0)`, `E₃ = (1, 0, -1)`, heights along
`(1, 1, 1)` -/
def cell12Xmed : Set Space := c12xmCert.piece

/-- **this member of 12-X fills space** -/
theorem area3_12Xmed : FillsSpace cell12Xmed := Cert.fillsSpace c12xmCert_check

#print axioms area3_12Xmed

end GoldbergRevisited
