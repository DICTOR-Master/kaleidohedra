import YantraCert.V4.Main
open YantraCert YantraCert.Y YantraCert.V4
-- control: the figure of dicto_exists claimed to meet Kulaichev's (a) as well (it must fail: same proof)
theorem c4 : ∃ y : Yantra, y.Huet ∧ y.Kulaichev ∧ y.CleoAntonius ∧ y.Admissible := by
  obtain ⟨x, -, h⟩ := existsD
  exact ⟨mk x, h⟩
