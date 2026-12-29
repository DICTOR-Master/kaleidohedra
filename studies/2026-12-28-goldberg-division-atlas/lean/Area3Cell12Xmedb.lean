import Area3Cell12Xmeda
/-! `Area3Cell12Xmed`, part b (see part a). -/
namespace GoldbergRevisited
open Set

theorem c12xmCert_row0 : c12xmCert.sepRow ⟨0, by decide⟩ = true := by decide +kernel

theorem c12xmCert_row1 : c12xmCert.sepRow ⟨1, by decide⟩ = true := by decide +kernel

theorem c12xmCert_row2 : c12xmCert.sepRow ⟨2, by decide⟩ = true := by decide +kernel

end GoldbergRevisited
