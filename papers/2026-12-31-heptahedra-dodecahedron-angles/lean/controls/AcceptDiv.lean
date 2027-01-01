import DodAngles.StrictBound

/-! Accept: the statements of `Symmetry` and `StrictBound` as the paper needs them, their axioms, and the two facts that
show they are sharp: 12 does not divide `a(0) = 162`, and 24 does not divide `a(2) = 1596`. -/

open HeptaShells DodAngles

example (n : ℕ) : 6 ∣ angleCount dodecahedron n := six_dvd_angleCount n
example (n : ℕ) (hn : 1 ≤ n) : 12 ∣ angleCount dodecahedron n := twelve_dvd_angleCount n hn
example (n : ℕ) (hn : 1 ≤ n) : 12 ∣ X n := twelve_dvd_X n hn
example (n : ℕ) (hn : 1 ≤ n) : (angleCount dodecahedron n : ℤ) < dodecahedronBound n := dodecahedron_lt_bound n hn
example (n : ℕ) (hn : 1 ≤ n) : (angleCount dodecahedron n : ℤ) + 12 ≤ dodecahedronBound n :=
  dodecahedron_add_twelve_le_bound n hn

theorem terms_0_2 : angleCount dodecahedron 0 = 162 ∧ angleCount dodecahedron 2 = 1596 := by
  have h := dodecahedron_terms
  constructor
  · exact Option.some.inj (congrArg (fun l : List ℕ => l[0]?) h)
  · exact Option.some.inj (congrArg (fun l : List ℕ => l[2]?) h)

theorem not_twelve_dvd_zero : ¬ 12 ∣ angleCount dodecahedron 0 := by rw [terms_0_2.1]; decide
theorem not_twentyfour_dvd : ¬ ∀ n, 1 ≤ n → 24 ∣ angleCount dodecahedron n := fun h => by
  have := h 2 (by norm_num)
  rw [terms_0_2.2] at this
  exact absurd this (by decide)

#print axioms six_dvd_angleCount
#print axioms twelve_dvd_angleCount
#print axioms twelve_dvd_X
#print axioms dodecahedron_lt_bound
#print axioms dodecahedron_add_twelve_le_bound
#print axioms not_twelve_dvd_zero
#print axioms not_twentyfour_dvd
