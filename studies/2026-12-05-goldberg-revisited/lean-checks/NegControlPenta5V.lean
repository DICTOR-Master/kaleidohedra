import GoldbergRevisited.Penta5V

/-! Negative control, expected to FAIL: claim that the perturbed 5-V certificate checks. -/
example : GoldbergRevisited.g5vPerturbed.check = true := by decide +kernel
