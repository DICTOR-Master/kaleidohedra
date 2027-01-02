import Mathlib
import DodAngles.ZPhi

/-!
# The units of `ℤ[φ]`

* `phiU`: `φ = ⟨0, 1⟩` as a unit, with inverse `φ − 1 = ⟨-1, 1⟩`;
* `units_eq`: every unit of `ℤ[φ]` is `φ^k` or `−φ^k` for an integer `k`;
* `isUnit_eq`: the same for an element `u` with `IsUnit u`.

The proof is a descent: a unit `x + yφ` with `x, y ≠ 0` of equal signs becomes smaller (in `|x| + |y|`) on
multiplication by `φ⁻¹ = φ − 1`, and one of opposite signs on multiplication by `φ`; otherwise `|N| ≥ 5`.

With Claude (Anthropic).
-/

open QuadraticAlgebra

namespace DodAngles.ZPhi

/-- `φ` as a unit; its inverse is `φ − 1`. -/
def phiU : ZPhiˣ where
  val := ⟨0, 1⟩
  inv := ⟨-1, 1⟩
  val_inv := by ext <;> simp
  inv_val := by ext <;> simp

lemma phiU_val : ((phiU : ZPhiˣ) : ZPhi) = ⟨0, 1⟩ := rfl

lemma phiU_inv_val : ((phiU⁻¹ : ZPhiˣ) : ZPhi) = ⟨-1, 1⟩ := rfl

/-- A unit has norm `±1`. -/
lemma norm_unit (u : ZPhiˣ) : QuadraticAlgebra.norm (u : ZPhi) = 1 ∨ QuadraticAlgebra.norm (u : ZPhi) = -1 :=
  Int.isUnit_iff.mp (u.isUnit.map QuadraticAlgebra.norm)

/-- The conclusion for one unit. -/
def PU (u : ZPhiˣ) : Prop := ∃ k : ℤ, u = phiU ^ k ∨ u = -phiU ^ k

lemma PU_of_mul (u : ZPhiˣ) (h : PU (u * phiU)) : PU u := by
  obtain ⟨j, hj | hj⟩ := h
  · refine ⟨j - 1, Or.inl ?_⟩
    rw [zpow_sub_one, ← hj]; group
  · refine ⟨j - 1, Or.inr ?_⟩
    rw [zpow_sub_one, ← neg_mul, ← hj]; group

lemma PU_of_mul_inv (u : ZPhiˣ) (h : PU (u * phiU⁻¹)) : PU u := by
  obtain ⟨j, hj | hj⟩ := h
  · refine ⟨j + 1, Or.inl ?_⟩
    rw [zpow_add_one, ← hj]; group
  · refine ⟨j + 1, Or.inr ?_⟩
    rw [zpow_add_one, ← neg_mul, ← hj]; group

lemma re_mul_phi (u : ZPhiˣ) : ((u * phiU : ZPhiˣ) : ZPhi).re = (u : ZPhi).im := by
  rw [Units.val_mul, phiU_val]; simp

lemma im_mul_phi (u : ZPhiˣ) : ((u * phiU : ZPhiˣ) : ZPhi).im = (u : ZPhi).re + (u : ZPhi).im := by
  rw [Units.val_mul, phiU_val]; simp

lemma re_mul_phi_inv (u : ZPhiˣ) : ((u * phiU⁻¹ : ZPhiˣ) : ZPhi).re = (u : ZPhi).im - (u : ZPhi).re := by
  rw [Units.val_mul, phiU_inv_val]; simp; ring

lemma im_mul_phi_inv (u : ZPhiˣ) : ((u * phiU⁻¹ : ZPhiˣ) : ZPhi).im = (u : ZPhi).re := by
  rw [Units.val_mul, phiU_inv_val]; simp

lemma PU_main (n : ℕ) : ∀ u : ZPhiˣ, ((u : ZPhi).re.natAbs + (u : ZPhi).im.natAbs = n) → PU u := by
  induction n using Nat.strong_induction_on with
  | _ n ih =>
  intro u hn
  set x := (u : ZPhi).re with hx
  set y := (u : ZPhi).im with hy
  have hN : x * x + x * y - y * y = 1 ∨ x * x + x * y - y * y = -1 := by
    have h : QuadraticAlgebra.norm (u : ZPhi) = x * x + x * y - y * y := by rw [norm_def]; ring
    rw [← h]; exact norm_unit u
  have hN1 : x * x + x * y - y * y ≤ 1 := by rcases hN with h | h <;> omega
  have hN2 : -1 ≤ x * x + x * y - y * y := by rcases hN with h | h <;> omega
  by_cases hy0 : y = 0
  · rw [hy0] at hN
    have : x = 1 ∨ x = -1 := by
      rcases hN with h | h
      · have : x * x = 1 := by linarith
        rcases Int.eq_one_or_neg_one_of_mul_eq_one this with h' | h' <;> simp [h']
      · nlinarith
    refine ⟨0, ?_⟩
    rcases this with h | h
    · left; ext <;> simp [← hx, ← hy, h, hy0]
    · right; ext <;> simp [← hx, ← hy, h, hy0]
  by_cases hx0 : x = 0
  · rw [hx0] at hN
    have : y = 1 ∨ y = -1 := by
      rcases hN with h | h
      · nlinarith
      · have : y * y = 1 := by linarith
        rcases Int.eq_one_or_neg_one_of_mul_eq_one this with h' | h' <;> simp [h']
    refine ⟨1, ?_⟩
    rcases this with h | h
    · left; ext <;> simp [phiU_val, ← hx, ← hy, h, hx0]
    · right; ext <;> simp [phiU_val, ← hx, ← hy, h, hx0]
  -- both nonzero
  rcases lt_or_gt_of_ne hx0 with hxn | hxp <;> rcases lt_or_gt_of_ne hy0 with hyn | hyp
  · -- x < 0, y < 0: multiply by φ⁻¹
    apply PU_of_mul_inv
    refine ih _ ?_ _ rfl
    rw [re_mul_phi_inv, im_mul_phi_inv, ← hn, ← hx, ← hy]
    have : (y - x).natAbs < y.natAbs := by
      rw [Int.natAbs_lt_iff_sq_lt]
      by_contra hc
      have h2 : x ≤ 2 * y := by nlinarith
      nlinarith [mul_nonneg_of_nonpos_of_nonpos (by linarith : x - 2 * y ≤ 0) (by linarith : x + 3 * y ≤ 0)]
    omega
  · -- x < 0, y > 0: multiply by φ
    apply PU_of_mul
    refine ih _ ?_ _ rfl
    rw [re_mul_phi, im_mul_phi, ← hn, ← hx, ← hy]
    have : (x + y).natAbs < x.natAbs := by
      rw [Int.natAbs_lt_iff_sq_lt]
      by_contra hc
      have h2 : 0 ≤ 2 * x + y := by nlinarith
      nlinarith [mul_nonneg (by linarith : 0 ≤ y - 3 * x) h2]
    omega
  · -- x > 0, y < 0: multiply by φ
    apply PU_of_mul
    refine ih _ ?_ _ rfl
    rw [re_mul_phi, im_mul_phi, ← hn, ← hx, ← hy]
    have : (x + y).natAbs < x.natAbs := by
      rw [Int.natAbs_lt_iff_sq_lt]
      by_contra hc
      have h2 : 2 * x + y ≤ 0 := by nlinarith
      nlinarith [mul_nonneg_of_nonpos_of_nonpos (by linarith : y + 2 * x ≤ 0) (by linarith : y - 3 * x ≤ 0)]
    omega
  · -- x > 0, y > 0: multiply by φ⁻¹
    apply PU_of_mul_inv
    refine ih _ ?_ _ rfl
    rw [re_mul_phi_inv, im_mul_phi_inv, ← hn, ← hx, ← hy]
    have : (y - x).natAbs < y.natAbs := by
      rw [Int.natAbs_lt_iff_sq_lt]
      by_contra hc
      have h2 : 2 * y ≤ x := by nlinarith
      nlinarith [mul_nonneg (by linarith : 0 ≤ x - 2 * y) (by linarith : 0 ≤ x + 3 * y)]
    omega

/-- **The units of `ℤ[φ]`**: every unit is `φ^k` or `−φ^k`, `k ∈ ℤ`. -/
theorem units_eq (u : ZPhiˣ) : ∃ k : ℤ, u = phiU ^ k ∨ u = -phiU ^ k := PU_main _ u rfl

/-- **The units of `ℤ[φ]`**, for elements: `IsUnit u → u = ±φ^k`, `k ∈ ℤ` (power in the unit group). -/
theorem isUnit_eq (u : ZPhi) (hu : IsUnit u) :
    ∃ k : ℤ, u = ((phiU ^ k : ZPhiˣ) : ZPhi) ∨ u = -((phiU ^ k : ZPhiˣ) : ZPhi) := by
  obtain ⟨w, rfl⟩ := hu
  obtain ⟨k, hk | hk⟩ := units_eq w
  · exact ⟨k, Or.inl (by rw [hk])⟩
  · exact ⟨k, Or.inr (by rw [hk, Units.val_neg])⟩

end DodAngles.ZPhi
