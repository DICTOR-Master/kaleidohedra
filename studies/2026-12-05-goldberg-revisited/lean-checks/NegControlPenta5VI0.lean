import GoldbergRevisited.Penta5VI0

/-! Negative control, expected to FAIL: claim that the perturbed 5-VI-0 certificate checks. -/
example : GoldbergRevisited.g5vi0Perturbed.check = true := by decide +kernel
