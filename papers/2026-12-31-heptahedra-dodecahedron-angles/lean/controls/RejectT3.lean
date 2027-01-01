import DodAngles.Theorem3

/-! Negative control: every `example` below must be REJECTED (the file must fail to compile).
(1) the growth constant is `216 + 108/π²`, not `216 + 107/π²`;
(2) the `limsup` bound is not `216` (the `108/π²` is really there);
(3) `XSmall` is not proved here, and is not a triviality. -/

open Filter Topology DodAngles

example : Tendsto (fun n : ℕ => ((HeptaShells.dodecahedronBound n : ℤ) : ℝ) / (n : ℝ) ^ 2) atTop
    (𝓝 (216 + 107 / Real.pi ^ 2)) := dodecahedronBound_growth

example : limsup (fun n : ℕ => ((HeptaShells.angleCount HeptaShells.dodecahedron n : ℕ) : ℝ) / (n : ℝ) ^ 2)
    atTop ≤ 216 := dodecahedron_limsup_le

example : XSmall := trivial
