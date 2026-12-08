import KeyedStackings.MetalTheorem
open KeyedStackings
-- expected to FAIL: without the key, placements tilting the layers exist (432 for RD on RD)
example : ((allPlacements rd rd).filter tilted).length = 0 := by decide +kernel
