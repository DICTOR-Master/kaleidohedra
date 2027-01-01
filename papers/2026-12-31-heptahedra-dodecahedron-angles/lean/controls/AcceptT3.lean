import DodAngles.Theorem3

/-! Positive twin of the negative control `RejectT3.lean`: every `example` below must be ACCEPTED. -/

open Filter Topology DodAngles

example : Tendsto (fun n : ℕ => ((HeptaShells.dodecahedronBound n : ℤ) : ℝ) / (n : ℝ) ^ 2) atTop
    (𝓝 (216 + 108 / Real.pi ^ 2)) := dodecahedronBound_growth

example : limsup (fun n : ℕ => ((HeptaShells.angleCount HeptaShells.dodecahedron n : ℕ) : ℝ) / (n : ℝ) ^ 2)
    atTop ≤ 216 + 108 / Real.pi ^ 2 := dodecahedron_limsup_le

example (h : XSmall) :
    Tendsto (fun n : ℕ => ((HeptaShells.angleCount HeptaShells.dodecahedron n : ℕ) : ℝ) / (n : ℝ) ^ 2)
      atTop (𝓝 (216 + 108 / Real.pi ^ 2)) := dodecahedron_growth h
