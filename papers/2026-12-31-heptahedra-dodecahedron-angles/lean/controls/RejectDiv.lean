import DodAngles.StrictBound

/-! Reject: each of these must fail to compile. -/

open HeptaShells DodAngles

-- the hypothesis `1 ≤ n` cannot be dropped (false: `a(0) = 162`)
example : 12 ∣ angleCount dodecahedron 0 := twelve_dvd_angleCount 0 (by norm_num)
-- 24 is too much (false: `a(2) = 1596`)
example (n : ℕ) (hn : 1 ≤ n) : 24 ∣ angleCount dodecahedron n := by
  have := twelve_dvd_angleCount n hn
  omega
-- the bound is reached at `n = 0`
example : (angleCount dodecahedron 0 : ℤ) < dodecahedronBound 0 := dodecahedron_lt_bound 0 (by norm_num)
-- the margin 13 does not follow
example (n : ℕ) (hn : 1 ≤ n) : (angleCount dodecahedron n : ℤ) + 13 ≤ dodecahedronBound n := by
  have := dodecahedron_add_twelve_le_bound n hn
  omega
