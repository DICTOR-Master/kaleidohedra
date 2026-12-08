import KeyedStackings.IceTheorem
open KeyedStackings
-- expected to FAIL: the key alone admits 6 placements of cc on cc across bond faces that are excluded only geometrically
example : ((iceCC.faces.flatMap fun f => if isBond f then iceCC.faces.flatMap fun g => admitted f g else []).filter
    (excluded iceCC iceCC)).length = 0 := by decide +kernel
