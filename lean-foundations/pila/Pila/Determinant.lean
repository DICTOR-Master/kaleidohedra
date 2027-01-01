/-
# The core of the determinant method (Bombieri-Pila)

Foundation step for Pila's theorem on integral points of varieties.

Credit. The determinant method used here is that of
E. Bombieri and J. Pila, *The number of integral points on arcs and ovals*,
Duke Math. J. 59 (1989) 337-357, and of
J. Pila, *Density of integral and rational points on varieties*,
Asterisque 228 (1995) 183-187.
The two steps formalised here are the elementary algebraic half of their method:
an integer determinant of absolute value below 1 vanishes, and a vanishing
determinant of monomial values puts all the points on one algebraic curve.
The analytic half (the mean value estimate for the determinant, which is where
the arc's smoothness and shortness enter) is not formalised here.

No `sorry`, no new axioms, no `native_decide`.
-/
import Mathlib.LinearAlgebra.Matrix.ToLinearEquiv
import Mathlib.LinearAlgebra.Vandermonde
import Mathlib.Algebra.MvPolynomial.Degrees
import Mathlib.Basic.Real.Basic

namespace Pila

open Matrix Finset

/-- An integer determinant of absolute value below 1 is zero.
This is the step of the determinant method that turns an analytic estimate
into an exact algebraic statement. -/
theorem det_eq_zero_of_abs_lt_one {N : ℕ} (M : Matrix (Fin N) (Fin N) ℤ)
    (h : |(M.det : ℝ)| < 1) : M.det = 0 := by
  by_contra hne
  have h1 : (1 : ℤ) ≤ |M.det| := Int.one_le_abs (by omega)
  have : (1 : ℝ) ≤ |(M.det : ℝ)| := by
    rw [← Int.cast_abs]
    exact_mod_cast h1
  linarith

/-- A square matrix of integers whose determinant is below 1 in absolute value
annihilates a nonzero rational vector: the columns satisfy one nontrivial
rational linear relation, the same relation at every row. -/
theorem exists_nonzero_comb_of_abs_det_lt_one {N : ℕ} (M : Matrix (Fin N) (Fin N) ℤ)
    (h : |(M.det : ℝ)| < 1) :
    ∃ c : Fin N → ℚ, c ≠ 0 ∧ ∀ j, ∑ k, c k * (M j k : ℚ) = 0 := by
  have hdet : M.det = 0 := det_eq_zero_of_abs_lt_one M h
  have hQ : (M.map (Int.cast : ℤ → ℚ)).det = 0 := by
    rw [← Int.cast_det (R := ℚ) M, hdet, Int.cast_zero]
  obtain ⟨c, hc, hc0⟩ := (Matrix.exists_mulVec_eq_zero_iff).2 hQ
  refine ⟨c, hc, fun j => ?_⟩
  have hj := congrFun hc0 j
  simp only [Matrix.mulVec, dotProduct, Matrix.map_apply, Pi.zero_apply] at hj
  rw [← hj]
  exact Finset.sum_congr rfl fun k _ => mul_comm _ _

/-- The exponent pair of a monomial in two variables, as a `Finsupp`. -/
noncomputable def expo (a b : ℕ) : Fin 2 →₀ ℕ := Finsupp.single (0 : Fin 2) a + Finsupp.single (1 : Fin 2) b

lemma expo_apply_zero (a b : ℕ) : expo a b 0 = a := by
  simp [expo]

lemma expo_apply_one (a b : ℕ) : expo a b 1 = b := by
  simp [expo]

/-- **The determinant method for plane curves.**
If `N` integer points in the plane and `N` distinct monomials of total degree at
most `d` give a determinant of absolute value below 1, then all `N` points lie on
one plane algebraic curve over `ℚ` of total degree at most `d`, given by a nonzero
polynomial built from those monomials. This is the algebraic step of
Bombieri-Pila (1989) and Pila (1995). -/
theorem exists_curve_of_abs_det_lt_one {N d : ℕ} (e : Fin N → ℕ × ℕ)
    (he : Function.Injective e) (hdeg : ∀ k, (e k).1 + (e k).2 ≤ d)
    (P : Fin N → ℤ × ℤ)
    (h : |((Matrix.of fun j k => (P j).1 ^ (e k).1 * (P j).2 ^ (e k).2 :
        Matrix (Fin N) (Fin N) ℤ).det : ℝ)| < 1) :
    ∃ p : MvPolynomial (Fin 2) ℚ, p ≠ 0 ∧ p.totalDegree ≤ d ∧
      ∀ j, MvPolynomial.eval ![((P j).1 : ℚ), ((P j).2 : ℚ)] p = 0 := by
  classical
  obtain ⟨c, hc, hrel⟩ := exists_nonzero_comb_of_abs_det_lt_one _ h
  -- the exponents, as `Finsupp`s, are distinct
  have hE : Function.Injective fun k => expo (e k).1 (e k).2 := by
    intro k k' hk
    apply he
    have h0 := congrArg (fun f => f (0 : Fin 2)) hk
    have h1 := congrArg (fun f => f (1 : Fin 2)) hk
    simp only [expo_apply_zero, expo_apply_one] at h0 h1
    exact Prod.ext h0 h1
  refine ⟨∑ k, MvPolynomial.monomial (expo (e k).1 (e k).2) (c k), ?_, ?_, ?_⟩
  · obtain ⟨k₀, hk₀⟩ := Function.ne_iff.1 hc
    have hcoeff : (∑ k, MvPolynomial.monomial (expo (e k).1 (e k).2) (c k)).coeff
        (expo (e k₀).1 (e k₀).2) = c k₀ := by
      rw [MvPolynomial.coeff_sum, Finset.sum_eq_single k₀]
      · simp
      · intro k _ hkne
        have hne : expo (e k).1 (e k).2 ≠ expo (e k₀).1 (e k₀).2 := fun hEq => hkne (hE hEq)
        simp [MvPolynomial.coeff_monomial, hne]
      · intro hk₀mem
        exact absurd (Finset.mem_univ k₀) hk₀mem
    intro hp
    rw [hp] at hcoeff
    simp only [AddMonoidAlgebra.coeff_zero] at hcoeff
    apply hk₀
    simpa using hcoeff.symm
  · refine le_trans (MvPolynomial.totalDegree_finsetSum _ _) ?_
    refine Finset.sup_le fun k _ => ?_
    refine le_trans (MvPolynomial.totalDegree_monomial_le _ _) ?_
    simpa [expo, Finsupp.sum_add_index'] using hdeg k
  · intro j
    rw [map_sum]
    have := hrel j
    simp only [Matrix.of_apply, Int.cast_mul, Int.cast_pow] at this
    rw [← this]
    refine Finset.sum_congr rfl fun k _ => ?_
    rw [MvPolynomial.eval_monomial, Finsupp.prod_fintype _ _ (fun i => by simp),
      Fin.prod_univ_two]
    simp [expo_apply_zero, expo_apply_one]

/-! ## Axioms of the three theorems -/

#print axioms det_eq_zero_of_abs_lt_one
#print axioms exists_nonzero_comb_of_abs_det_lt_one
#print axioms exists_curve_of_abs_det_lt_one

end Pila
