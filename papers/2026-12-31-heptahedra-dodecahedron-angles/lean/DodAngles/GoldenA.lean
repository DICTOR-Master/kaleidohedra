import Mathlib
import HeptaFormula.DodBound
import HeptaAngles.Key
import HeptaAngles.Whole
import DodAngles.Construction

/-!
# The golden map `A` (Table 1) as an exact identity of rays

For the cones `PB[4]` and `PB[31]` of the dodecahedron build (projected along the axis), and every `t = (a, b, c)` with
`b ≥ c`, the ray of the partner `A t = (3a + 10c, 3b − 3c, 3b − 2c)` in cone 31 is `3φ` times the ray of `t` in cone 4
(`golden_A`). So the two rays have one direction and one class key (`golden_key`) whenever `t ≠ 0`: this is the golden
coincidence of Figure 7 (`t = (1, 2, 1)`, `A t = (13, 3, 4)`), for all `t` at once. The pair was found by an exact
search over the 60 × 60 ordered pairs of cones for `V_j · A = λ V_i` with `λ ∈ ℚ(φ)`: the solutions are `(4, 31)` and
`(49, 16)` with `λ = 3φ` (and the opposite pairs with `λ = −3φ`).

With Claude (Anthropic).
-/

namespace DodAngles.GoldenA

open HeptaAngles HeptaFormula HeptaFormula.Dod DodAngles.Construction

/-- Cone 4 of `PB`. -/
def T4 : Tet := (((2, -4), (0, 0), (2, 6)), ((0, -5), (-15, 15), (5, 10)), ((0, -5), (15, -15), (5, 10)))

/-- Cone 31 of `PB`. -/
def T31 : Tet := (((-4, -2), (0, 0), (6, 8)), ((-15, 5), (15, 0), (10, 5)), ((10, -10), (0, 0), (0, 10)))

lemma PB4 : PB.getD 4 zT = T4 := by decide +kernel

lemma PB31 : PB.getD 31 zT = T31 := by decide +kernel

/-- Multiplication of a vector by `λ ∈ ℤ[φ]`. -/
def zvMulZP (l : ZP) (v : ZV) : ZV := (zpMul l v.1, zpMul l v.2.1, zpMul l v.2.2)

/-- **The golden identity.** -/
theorem golden_A (a b c : ℕ) (hcb : c ≤ b) :
    lin3n T31 (mapA (a, b, c)) = zvMulZP (0, 3) (lin3n T4 (a, b, c)) := by
  have e1 : ((3 * b - 3 * c : ℕ) : ℤ) = 3 * b - 3 * c := by push_cast [Nat.cast_sub (by omega : 3 * c ≤ 3 * b)]; ring
  have e2 : ((3 * b - 2 * c : ℕ) : ℤ) = 3 * b - 2 * c := by push_cast [Nat.cast_sub (by omega : 2 * c ≤ 3 * b)]; ring
  simp only [lin3n, lin, mapA, T4, T31, zvMulZP, zvAdd, zvZsmul, zpAdd, zpZsmul, zpMul, e1, e2]
  push_cast
  refine Prod.ext (Prod.ext ?_ ?_) (Prod.ext (Prod.ext ?_ ?_) (Prod.ext ?_ ?_)) <;> simp only <;> ring

lemma lin3n_T4_ne (a b c : ℕ) (h : 0 < a + b + c) : lin3n T4 (a, b, c) ≠ zvZero := by
  intro h0
  have h1 := congrArg (fun v : ZV => v.1) h0
  simp only [lin3n, lin, T4, zvAdd, zvZsmul, zpAdd, zpZsmul, zvZero, Prod.mk.injEq] at h1
  omega

/-- **The golden coincidence:** `t` in cone 4 and `A t` in cone 31 have one class key. -/
theorem golden_key (a b c : ℕ) (hcb : c ≤ b) (h : 0 < a + b + c) :
    dirKey (lin3n T4 (a, b, c)) = dirKey (lin3n T31 (mapA (a, b, c))) := by
  have hp := lin3n_T4_ne a b c h
  have hpar : Par (lin3n T4 (a, b, c)) (lin3n T31 (mapA (a, b, c))) := by
    refine ⟨3 * Real.goldenRatio, by positivity, ?_, ?_, ?_⟩ <;>
      rw [golden_A a b c hcb] <;> simp only [zvMulZP, ev_mul] <;> simp [ev]
  have hq : lin3n T31 (mapA (a, b, c)) ≠ zvZero := by
    intro hq0
    obtain ⟨t, ht, h1, h2, h3⟩ := hpar
    rw [hq0] at h1 h2 h3
    simp only [zvZero, ev_zero] at h1 h2 h3
    exact hp ((zv_eq_zero_iff _).2 ⟨by nlinarith [mul_eq_zero.1 h1.symm], by nlinarith [mul_eq_zero.1 h2.symm],
      by nlinarith [mul_eq_zero.1 h3.symm]⟩)
  exact (dirKey_eq_iff hp hq).2 ((sameDir_iff_par hp).2 hpar)

end DodAngles.GoldenA
