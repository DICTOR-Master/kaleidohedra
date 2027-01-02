import Mathlib

/-!
# The ring `ℤ[φ]` is Euclidean

`ZPhi = ℤ[φ]`, `φ² = φ + 1`, as `QuadraticAlgebra ℤ 1 1`, with the norm `N(x + yφ) = x² + xy − y²`.
* `norm_eq_zero_iff`: `N(z) = 0 ↔ z = 0` (5 is not a square);
* `euclid`: for `b ≠ 0` there is `q` with `|N(a − bq)| < |N(b)|` (rounding `a·b̄ / N(b)`; `|N| ≤ 5/16` on the unit square);
* the instance `EuclideanDomain ZPhi`; hence `ℤ[φ]` is a principal ideal domain with unique factorisation
  (class number one), by the instances of Mathlib.

With Claude (Anthropic).
-/

open QuadraticAlgebra

namespace DodAngles.ZPhi

/-- `ℤ[φ]`. -/
abbrev ZPhi := QuadraticAlgebra ℤ 1 1

lemma norm_mk (x y : ℤ) : QuadraticAlgebra.norm (⟨x, y⟩ : ZPhi) = x * x + x * y - y * y := by
  rw [norm_def]; ring

lemma sq_ne_five_mul_sq {a b : ℤ} (hb : b ≠ 0) : a ^ 2 ≠ 5 * b ^ 2 := by
  intro h
  have hirr : Irrational (Real.sqrt 5) := by
    have := Nat.Prime.irrational_sqrt (p := 5) (by norm_num); simpa using this
  apply hirr
  refine ⟨|(a : ℚ)| / |(b : ℚ)|, ?_⟩
  have hb' : (0 : ℝ) < |(b : ℝ)| := abs_pos.mpr (by exact_mod_cast hb)
  have hsq : (|(a : ℝ)| / |(b : ℝ)|) ^ 2 = 5 := by
    rw [div_pow, sq_abs, sq_abs, div_eq_iff (by positivity)]; exact_mod_cast h
  push_cast
  rw [← hsq, Real.sqrt_sq (by positivity)]

theorem norm_eq_zero_iff {z : ZPhi} : QuadraticAlgebra.norm z = 0 ↔ z = 0 := by
  constructor
  · intro h
    obtain ⟨x, y⟩ := z
    rw [norm_mk] at h
    have hy : y = 0 := by
      by_contra hy
      exact sq_ne_five_mul_sq hy (a := 2 * x + y) (by linear_combination 4 * h)
    subst hy
    have hx : x = 0 := by nlinarith
    subst hx; rfl
  · rintro rfl; simp

instance : NoZeroDivisors ZPhi where
  eq_zero_or_eq_zero_of_mul_eq_zero {a b} h := by
    have := congrArg QuadraticAlgebra.norm h
    rw [map_mul, QuadraticAlgebra.norm_zero] at this
    rcases mul_eq_zero.mp this with h1 | h1
    · exact Or.inl (norm_eq_zero_iff.mp h1)
    · exact Or.inr (norm_eq_zero_iff.mp h1)

instance : IsDomain ZPhi := NoZeroDivisors.to_isDomain _

/-- Rounding: `u / n` to a nearest integer. -/
def rnd (u n : ℤ) : ℤ := Int.sign n * ((2 * u + |n|) / (2 * |n|))

lemma rnd_spec (u n : ℤ) (hn : n ≠ 0) : 4 * (u - n * rnd u n) ^ 2 ≤ n ^ 2 := by
  have hm : 0 < |n| := abs_pos.mpr hn
  have hnq : n * rnd u n = |n| * ((2 * u + |n|) / (2 * |n|)) := by
    unfold rnd
    rw [← mul_assoc, mul_comm n, Int.sign_mul_self_eq_natAbs, Int.natCast_natAbs]
  rw [hnq]
  set q := (2 * u + |n|) / (2 * |n|)
  have h1 := Int.mul_ediv_add_emod (2 * u + |n|) (2 * |n|)
  have h2 := Int.emod_nonneg (2 * u + |n|) (by omega : (2 * |n|) ≠ 0)
  have h3 := Int.emod_lt_of_pos (2 * u + |n|) (by omega : (0 : ℤ) < 2 * |n|)
  have hsq : n ^ 2 = |n| ^ 2 := (sq_abs n).symm
  rw [hsq]
  have hr : 2 * (u - |n| * q) = (2 * u + |n|) % (2 * |n|) - |n| := by linarith
  have hlo : -|n| ≤ 2 * (u - |n| * q) := by omega
  have hhi : 2 * (u - |n| * q) ≤ |n| := by omega
  nlinarith

lemma norm_small (r1 r2 n : ℤ) (h1 : 4 * r1 ^ 2 ≤ n ^ 2) (h2 : 4 * r2 ^ 2 ≤ n ^ 2) :
    16 * |r1 * r1 + r1 * r2 - r2 * r2| ≤ 5 * n ^ 2 := by
  rw [← abs_of_pos (by norm_num : (0 : ℤ) < 16), ← abs_mul, abs_le]
  constructor
  · nlinarith [sq_nonneg (4 * r1 + 2 * r2)]
  · nlinarith [sq_nonneg (2 * r1 - 4 * r2)]

/-- The Euclidean quotient. -/
def quo (a b : ZPhi) : ZPhi := ⟨rnd (a * star b).re (QuadraticAlgebra.norm b), rnd (a * star b).im (QuadraticAlgebra.norm b)⟩

lemma mul_star_eq (b : ZPhi) : b * star b = ((QuadraticAlgebra.norm b : ℤ) : ZPhi) := by
  rw [← algebraMap_norm_eq_mul_star]; rfl

theorem euclid (a b : ZPhi) (hb : b ≠ 0) : |QuadraticAlgebra.norm (a - b * quo a b)| < |QuadraticAlgebra.norm b| := by
  have hn : QuadraticAlgebra.norm b ≠ 0 := fun h => hb (norm_eq_zero_iff.mp h)
  set n := QuadraticAlgebra.norm b
  set u := (a * star b).re
  set v := (a * star b).im
  have hkey : (a - b * quo a b) * star b = ⟨u - n * rnd u n, v - n * rnd v n⟩ := by
    have : (a - b * quo a b) * star b = a * star b - (b * star b) * quo a b := by ring
    rw [this, mul_star_eq]
    ext <;> simp [quo, u, v, n]
  have hN := congrArg QuadraticAlgebra.norm hkey
  rw [map_mul, QuadraticAlgebra.norm_star, norm_mk (u - n * rnd u n) (v - n * rnd v n)] at hN
  have hs := norm_small _ _ _ (rnd_spec u n hn) (rnd_spec v n hn)
  rw [← hN, abs_mul] at hs
  have hnp : 0 < |n| := abs_pos.mpr hn
  have : |QuadraticAlgebra.norm (a - b * quo a b)| * |n| < |n| * |n| := by
    have : n ^ 2 = |n| * |n| := by rw [← sq, sq_abs]
    nlinarith [abs_nonneg (QuadraticAlgebra.norm (a - b * quo a b))]
  exact lt_of_mul_lt_mul_right this hnp.le

instance : EuclideanDomain ZPhi where
  quotient a b := if b = 0 then 0 else quo a b
  quotient_zero a := by simp
  remainder a b := a - b * (if b = 0 then 0 else quo a b)
  quotient_mul_add_remainder_eq a b := by ring
  r := InvImage (· < ·) (fun z : ZPhi => (QuadraticAlgebra.norm z).natAbs)
  r_wellFounded := (measure fun z : ZPhi => (QuadraticAlgebra.norm z).natAbs).wf
  remainder_lt a b hb := by
    simp only [InvImage, if_neg hb]
    have := euclid a b hb
    rw [Int.abs_eq_natAbs, Int.abs_eq_natAbs] at this
    exact_mod_cast this
  mul_left_not_lt a b hb := by
    simp only [InvImage, not_lt, map_mul, Int.natAbs_mul]
    have : 1 ≤ (QuadraticAlgebra.norm b).natAbs := by
      have : QuadraticAlgebra.norm b ≠ 0 := fun h => hb (norm_eq_zero_iff.mp h)
      omega
    exact Nat.le_mul_of_pos_right _ this

example : UniqueFactorizationMonoid ZPhi := inferInstance

end DodAngles.ZPhi
