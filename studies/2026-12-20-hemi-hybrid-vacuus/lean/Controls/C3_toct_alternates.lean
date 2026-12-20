import HybridHemi

/-! CONTROL (must NOT compile). Alternation on the truncated octahedron (odd degree). -/
open HybridHemi

example : toct.Alternates := by decide +kernel
