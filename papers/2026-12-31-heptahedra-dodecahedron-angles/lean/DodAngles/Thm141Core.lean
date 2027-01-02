import DodAngles.CuspZero

/-! Theorem 14.1, steps 1 and 3 of `THM141-SPEC.md`, generic part: the content of a partner triple and the sizes
that an open cone gives. -/

namespace DodAngles.Cusp

open ZPhi QuadraticAlgebra

/-- Divisibility of an element of `ℤ[φ]` by a rational integer, coordinatewise. -/
lemma intCast_dvd_iff (g : ℤ) (z : ZPhi) : ((g : ℤ) : ZPhi) ∣ z ↔ g ∣ z.re ∧ g ∣ z.im := by
  constructor
  · rintro ⟨w, rfl⟩; exact ⟨⟨w.re, by simp⟩, ⟨w.im, by simp⟩⟩
  · rintro ⟨h1, h2⟩; obtain ⟨a, b⟩ := z; exact dvd_mk g a b h1 h2

/-- The rational content. -/
def rcont (z : ZPhi) : ℕ := Int.gcd z.re z.im

lemma rcont_dvd (z : ZPhi) : ∃ B : ZPhi, z = ((rcont z : ℤ) : ZPhi) * B := by
  obtain ⟨p, hp⟩ := Int.gcd_dvd_left (a := z.re) (b := z.im)
  obtain ⟨q, hq⟩ := Int.gcd_dvd_right (a := z.re) (b := z.im)
  exact ⟨⟨p, q⟩, by ext <;> simp [rcont] <;> assumption⟩

/-- **Step 1, the content.** If `g` divides the three entries, and (L) writes `K₀N(A)`, `K₀Tr(ĀA′)`, `K₀Tr(φĀA′)`
as integer combinations of them, then `g ∣ 5K₀·cont(A)`. -/
theorem content_pair (A A' : ZPhi) (hcop : IsCoprime A A') (g K0 : ℤ)
    (hN : g ∣ K0 * QuadraticAlgebra.norm A) (hT1 : g ∣ K0 * trace (star A * A'))
    (hT2 : g ∣ K0 * trace ((ω : ZPhi) * (star A * A'))) : g ∣ 5 * K0 * (rcont A : ℤ) := by
  have d1 := dvd_of_traces g K0 _ hT1 hT2
  have d2 : ((g : ℤ) : ZPhi) ∣ ((5 * K0 : ℤ) : ZPhi) * (star A * A) := by
    rw [norm_cast_eq]
    have : ((g : ℤ) : ZPhi) ∣ ((K0 * QuadraticAlgebra.norm A : ℤ) : ZPhi) := Int.cast_dvd_cast _ _ hN
    obtain ⟨w, hw⟩ := this
    exact ⟨5 * w, by push_cast at hw ⊢; rw [← mul_assoc, mul_comm _ (5 : ZPhi), mul_assoc, hw]; ring⟩
  obtain ⟨x, y, hxy⟩ := hcop
  have key : ((g : ℤ) : ZPhi) ∣ ((5 * K0 : ℤ) : ZPhi) * star A := by
    have : ((5 * K0 : ℤ) : ZPhi) * star A =
        x * (((5 * K0 : ℤ) : ZPhi) * (star A * A)) + y * (((5 * K0 : ℤ) : ZPhi) * (star A * A')) := by
      linear_combination (-(((5 * K0 : ℤ) : ZPhi)) * star A) * hxy
    rw [this]; exact dvd_add (dvd_mul_of_dvd_right d2 _) (dvd_mul_of_dvd_right d1 _)
  rw [intCast_dvd_iff] at key
  obtain ⟨a, b⟩ := A
  simp only [re_mul, im_mul, re_star, im_star, re_intCast, im_intCast, zero_mul, add_zero, mul_zero,
    sub_zero] at key
  obtain ⟨k1, k2⟩ := key
  have hb : g ∣ 5 * K0 * b := by have := k2; simpa [mul_neg, dvd_neg] using this
  have ha : g ∣ 5 * K0 * a := by
    have : 5 * K0 * a = 5 * K0 * (a + b) - 5 * K0 * b := by ring
    rw [this]; exact dvd_sub (by simpa using k1) hb
  have h := Int.dvd_coe_gcd ha hb
  rw [Int.gcd_mul_left, Nat.cast_mul, Int.natCast_natAbs] at h
  exact h.trans (mul_dvd_mul_right (abs_dvd_self _) _)

/-- `cont(A)` divides every entry `e N(A) + Tr(μ Ā A′)`. -/
lemma rcont_dvd_entry (A A' μ : ZPhi) (e : ℤ) :
    (rcont A : ℤ) ∣ e * QuadraticAlgebra.norm A + trace (μ * star A * A') := by
  obtain ⟨B, hB⟩ := rcont_dvd A
  set c : ℤ := (rcont A : ℤ)
  have e1 : QuadraticAlgebra.norm A = c * (c * QuadraticAlgebra.norm B) := by
    rw [hB, map_mul, QuadraticAlgebra.norm_intCast]; push_cast; ring
  have e2 : trace (μ * star A * A') = c * trace (μ * star B * A') := by
    rw [hB, star_mul', show star ((c : ℤ) : ZPhi) = ((c : ℤ) : ZPhi) by ext <;> simp,
      show μ * (((c : ℤ) : ZPhi) * star B) * A' = ((c : ℤ) : ZPhi) * (μ * star B * A') by ring,
      trace_intCast_mul]
  rw [e1, e2]
  exact ⟨e * (c * QuadraticAlgebra.norm B) + trace (μ * star B * A'), by ring⟩

/-- **Step 3, sizes**: in an open cone every entry is at most the sum in absolute value. -/
lemma open3_abs_le {x y z : ℤ} (h : Open3 x y z) : |x| ≤ |x + y + z| ∧ |y| ≤ |x + y + z| ∧ |z| ≤ |x + y + z| := by
  unfold Open3 at h
  rcases h with ⟨h1, h2, h3⟩ | ⟨h1, h2, h3⟩
  · rw [abs_of_pos h1, abs_of_pos h2, abs_of_pos h3, abs_of_pos (by omega)]; omega
  · rw [abs_of_neg h1, abs_of_neg h2, abs_of_neg h3, abs_of_neg (by omega)]; omega

lemma lin_bound (a b c x y z S : ℤ) (hx : |x| ≤ S) (hy : |y| ≤ S) (hz : |z| ≤ S) :
    |a * x + b * y + c * z| ≤ (|a| + |b| + |c|) * S := by
  calc |a * x + b * y + c * z| ≤ |a * x| + |b * y| + |c * z| := abs_add_three _ _ _
    _ = |a| * |x| + |b| * |y| + |c| * |z| := by rw [abs_mul, abs_mul, abs_mul]
    _ ≤ |a| * S + |b| * S + |c| * S := by gcongr
    _ = _ := by ring

end DodAngles.Cusp
