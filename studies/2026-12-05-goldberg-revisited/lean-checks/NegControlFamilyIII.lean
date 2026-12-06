import GoldbergRevisited.FamilyControls

/-! Negative control, expected to FAIL: claim that the quarter-turns of `pyrCert` commute with the circulant maps. -/
example : ∀ k, (GoldbergRevisited.pyrMots k).circOK = true := by decide +kernel
