/-
# Control: a statement that must NOT compile

The bound `|det| < 1` in `Pila.det_eq_zero_of_abs_lt_one` cannot be relaxed to
`|det| < 2`: the 1x1 matrix `(1)` has determinant 1. This file states the false
variant with the same proof script; compiling it must fail. If it ever compiles,
the proof of the real lemma is suspect.

Expected: an error at `linarith` (the script cannot close the weakened goal).
-/
import Mathlib.LinearAlgebra.Matrix.Determinant.Basic
import Mathlib.Basic.Real.Basic

namespace PilaControl

open Matrix

theorem det_eq_zero_of_abs_lt_two {N : ℕ} (M : Matrix (Fin N) (Fin N) ℤ)
    (h : |(M.det : ℝ)| < 2) : M.det = 0 := by
  by_contra hne
  have h1 : (1 : ℤ) ≤ |M.det| := Int.one_le_abs (by omega)
  have : (1 : ℝ) ≤ |(M.det : ℝ)| := by
    rw [← Int.cast_abs]
    exact_mod_cast h1
  linarith

end PilaControl
