import HybridHemi

/-! CONTROL (must NOT compile). A failure witness for (b) on the octahedron (which satisfies (b)). -/
open HybridHemi

example : octa.Witness 0 2 := by decide +kernel
