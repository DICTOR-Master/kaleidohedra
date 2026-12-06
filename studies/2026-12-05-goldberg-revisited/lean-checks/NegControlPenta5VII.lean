import GoldbergRevisited.Penta5VII

/-! Negative control, expected to FAIL: claim that the perturbed 5-VII certificate checks. -/
example : GoldbergRevisited.g5viiPerturbed.check = true := by decide +kernel
