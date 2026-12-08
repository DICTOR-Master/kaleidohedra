import KeyedStackings.IceCounts1
open KeyedStackings
-- expected to FAIL: the count is 480
example : (allPlacements iceCC iceCC).length = 479 := by decide +kernel
