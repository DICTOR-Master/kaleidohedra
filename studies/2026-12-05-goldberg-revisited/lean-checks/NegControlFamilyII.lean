import GoldbergRevisited.FamilyControls

/-! Negative control, expected to FAIL: claim that the perturbed 5-II-0 certificate checks. -/
example : GoldbergRevisited.iiPerturbed.check = true := by decide +kernel
