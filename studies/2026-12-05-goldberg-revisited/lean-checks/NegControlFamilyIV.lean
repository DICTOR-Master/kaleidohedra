import GoldbergRevisited.FamilyIV

/-! Negative control, expected to FAIL: claim that the perturbed 5-IV certificate (apex moved) checks. -/
example : GoldbergRevisited.ivPerturbed.check = true := by decide +kernel
