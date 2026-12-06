import GoldbergRevisited.PentaControls

/-! Negative control, expected to FAIL: claim that the perturbed prism certificate checks. -/
example : GoldbergRevisited.prismPerturbed.check = true := by decide +kernel
