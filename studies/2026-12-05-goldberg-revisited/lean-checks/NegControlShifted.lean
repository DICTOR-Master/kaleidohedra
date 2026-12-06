import GoldbergRevisited.CubePyramid

/-! Negative control, expected to FAIL: claim that the shifted certificate checks. -/
example : GoldbergRevisited.shiftedCert.check = true := by decide +kernel
