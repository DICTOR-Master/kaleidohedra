import GoldbergRevisited.CubePyramid

/-! Negative control, expected to FAIL: claim that the certificate with the lattice 2ℤ³ checks. -/
example : GoldbergRevisited.wideCert.check = true := by decide +kernel
