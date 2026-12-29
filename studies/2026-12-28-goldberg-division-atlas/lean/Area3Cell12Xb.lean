import Area3Cell12Xa
/-! `Area3Cell12X`, part b (see part a). -/
namespace GoldbergRevisited
open Set

theorem c12xCert_row0 : c12xCert.sepRow ⟨0, by decide⟩ = true := by decide +kernel

theorem c12xCert_row1 : c12xCert.sepRow ⟨1, by decide⟩ = true := by decide +kernel

theorem c12xCert_row2 : c12xCert.sepRow ⟨2, by decide⟩ = true := by decide +kernel

end GoldbergRevisited
