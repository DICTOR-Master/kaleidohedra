import Area3Cell12X0a
/-! `Area3Cell12X0`, part b (see part a). -/
namespace GoldbergRevisited
open Set

theorem c12x0Cert_row0 : c12x0Cert.sepRow ⟨0, by decide⟩ = true := by decide +kernel

theorem c12x0Cert_row1 : c12x0Cert.sepRow ⟨1, by decide⟩ = true := by decide +kernel

theorem c12x0Cert_row2 : c12x0Cert.sepRow ⟨2, by decide⟩ = true := by decide +kernel

end GoldbergRevisited
