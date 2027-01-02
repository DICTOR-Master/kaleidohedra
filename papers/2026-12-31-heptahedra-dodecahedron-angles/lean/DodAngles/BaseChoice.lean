import Mathlib
import DodAngles.BaseCons

/-!
# The cofactors `e₀, e₀′` of the base quadruple

For different primes `p, p′ ≥ 5` there are `e₀ = p a`, `e₀′ = p′ q` (`q` a prime `> 5p`, `a ≡ 1 mod 3` prime to
`p′ q`) with `gcd(e₀, 3e₀′) = 1` and `3.4 < e₀/e₀′ < 5.6` (`exists_e0`). For `n ≡ 0 (mod e₀)`,
`n ≡ e₀′ − 1 (mod 3e₀′)`, `n ≥ 5e₀`, the levels `S = n/e₀`, `S′ = (n+1)/e₀′` satisfy `3 ∤ S′` and
`17 S ≤ 5 S′ ≤ 28 S` (`good_levels`), which are the hypotheses of the construction (`card_cset`, `good_count`).

With Claude (Anthropic).
-/

open Finset

namespace DodAngles.BaseChoice

lemma two_mult (r x i j : ℕ) (hr : r.Prime) (h5 : 5 ≤ r) (hij : i < j) (hj : j ≤ 2)
    (h1 : r ∣ x + 3 * i) (h2 : r ∣ x + 3 * j) : False := by
  have e : x + 3 * j = (x + 3 * i) + 3 * (j - i) := by omega
  rw [e] at h2
  have h3 : r ∣ 3 * (j - i) := (Nat.dvd_add_right h1).mp h2
  have := Nat.le_of_dvd (by omega) h3
  have hle : r ≤ 6 := by omega
  interval_cases r <;> first | omega | (norm_num at hr)

/-- **The choice of `e₀, e₀′`.** -/
theorem exists_e0 (p p' : ℕ) (hp : p.Prime) (hp' : p'.Prime) (h5 : 5 ≤ p) (h5' : 5 ≤ p') (hne : p ≠ p') :
    ∃ e0 e0', p ∣ e0 ∧ p' ∣ e0' ∧ Nat.Coprime e0 (3 * e0') ∧ 17 * e0' < 5 * e0 ∧ 5 * e0 < 28 * e0' ∧
      1 ≤ e0' := by
  obtain ⟨q, hqge, hq⟩ := Nat.exists_infinite_primes (5 * p + 1)
  have hq5 : 5 ≤ q := by omega
  set m := 17 * p' * q with hm
  set x0 := m / (5 * p) + 1 with hx0
  set x := x0 + (4 - x0 % 3) % 3 with hx
  have hx3 : x % 3 = 1 := by omega
  have hxlo : x0 ≤ x := by omega
  have hxhi : x ≤ x0 + 2 := by omega
  have hgood : ∃ a, (a = x ∨ a = x + 3 ∨ a = x + 6) ∧ ¬ p' ∣ a ∧ ¬ q ∣ a := by
    by_contra hno
    push_neg at hno
    have q0 : ¬ p' ∣ x → q ∣ x := hno x (Or.inl rfl)
    have q1 : ¬ p' ∣ x + 3 → q ∣ x + 3 := hno (x + 3) (Or.inr (Or.inl rfl))
    have q2 : ¬ p' ∣ x + 6 → q ∣ x + 6 := hno (x + 6) (Or.inr (Or.inr rfl))
    rcases em (p' ∣ x) with a0 | a0 <;> rcases em (p' ∣ x + 3) with a1 | a1 <;>
      rcases em (p' ∣ x + 6) with a2 | a2
    all_goals first
      | exact two_mult p' x 0 1 hp' h5' (by norm_num) (by norm_num) (by simpa using a0) (by simpa using a1)
      | exact two_mult p' x 0 2 hp' h5' (by norm_num) (by norm_num) (by simpa using a0) (by simpa using a2)
      | exact two_mult p' x 1 2 hp' h5' (by norm_num) (by norm_num) (by simpa using a1) (by simpa using a2)
      | exact two_mult q x 0 1 hq hq5 (by norm_num) (by norm_num) (by simpa using q0 a0) (by simpa using q1 a1)
      | exact two_mult q x 0 2 hq hq5 (by norm_num) (by norm_num) (by simpa using q0 a0) (by simpa using q2 a2)
      | exact two_mult q x 1 2 hq hq5 (by norm_num) (by norm_num) (by simpa using q1 a1) (by simpa using q2 a2)
  obtain ⟨a, ha, hpa, hqa⟩ := hgood
  have ha3 : a % 3 = 1 := by omega
  have hale : x0 ≤ a ∧ a ≤ x0 + 8 := by omega
  refine ⟨p * a, p' * q, dvd_mul_right p a, dvd_mul_right p' q, ?_, ?_, ?_, ?_⟩
  · have c3 : Nat.Coprime p 3 := (Nat.coprime_primes hp Nat.prime_three).2 (by omega)
    have cpp : Nat.Coprime p p' := (Nat.coprime_primes hp hp').2 hne
    have cpq : Nat.Coprime p q := (Nat.coprime_primes hp hq).2 (by omega)
    have ca3 : Nat.Coprime a 3 := Nat.Coprime.symm ((Nat.Prime.coprime_iff_not_dvd Nat.prime_three).2 (by omega))
    have cap : Nat.Coprime a p' := Nat.Coprime.symm ((Nat.Prime.coprime_iff_not_dvd hp').2 hpa)
    have caq : Nat.Coprime a q := Nat.Coprime.symm ((Nat.Prime.coprime_iff_not_dvd hq).2 hqa)
    exact Nat.coprime_mul_iff_left.2 ⟨Nat.Coprime.mul_right c3 (Nat.Coprime.mul_right cpp cpq),
      Nat.Coprime.mul_right ca3 (Nat.Coprime.mul_right cap caq)⟩
  · have h1 : m < 5 * p * x0 := by
      rw [hx0]; exact Nat.lt_mul_div_succ m (by omega)
    have h2 : 5 * p * x0 ≤ 5 * p * a := Nat.mul_le_mul_left _ hale.1
    have : 17 * (p' * q) = m := by rw [hm]; ring
    calc 17 * (p' * q) = m := this
      _ < 5 * p * x0 := h1
      _ ≤ 5 * p * a := h2
      _ = 5 * (p * a) := by ring
  · have h1 : 5 * p * (m / (5 * p)) ≤ m := Nat.mul_div_le m (5 * p)
    have h2 : 5 * p * a ≤ 5 * p * (x0 + 8) := Nat.mul_le_mul_left _ hale.2
    have h3 : 45 * p < 11 * p' * q := by nlinarith
    have : 5 * (p * a) = 5 * p * a := by ring
    rw [this]
    calc 5 * p * a ≤ 5 * p * (x0 + 8) := h2
      _ = 5 * p * (m / (5 * p)) + 45 * p := by rw [hx0]; ring
      _ ≤ m + 45 * p := by omega
      _ < 28 * (p' * q) := by rw [hm]; nlinarith
  · exact Nat.one_le_iff_ne_zero.2 (Nat.mul_ne_zero (by omega) (by omega))

/-- **The levels at a good `n`.** -/
theorem good_levels (e0 e0' n S S' : ℕ) (h17 : 17 * e0' < 5 * e0) (h28 : 5 * e0 < 28 * e0') (he0' : 1 ≤ e0')
    (hS : e0 * S = n) (hS' : e0' * S' = n + 1) (hn : 5 * e0 ≤ n) :
    17 * S ≤ 5 * S' ∧ 5 * S' ≤ 28 * S := by
  have he0 : 1 ≤ e0 := by omega
  have hpos : 0 < e0 * e0' := Nat.mul_pos (by omega) (by omega)
  constructor
  · by_contra h
    push_neg at h
    have h1 := Nat.mul_lt_mul_of_pos_left h hpos
    have eq1 : e0 * e0' * (5 * S') = 5 * e0 * (n + 1) := by rw [← hS']; ring
    have eq2 : e0 * e0' * (17 * S) = 17 * e0' * n := by rw [← hS]; ring
    rw [eq1, eq2] at h1
    have a1 : 17 * e0' * n ≤ 5 * e0 * n := Nat.mul_le_mul_right n (le_of_lt h17)
    nlinarith
  · by_contra h
    push_neg at h
    have h1 := Nat.mul_lt_mul_of_pos_left h hpos
    have eq1 : e0 * e0' * (5 * S') = 5 * e0 * (n + 1) := by rw [← hS']; ring
    have eq2 : e0 * e0' * (28 * S) = 28 * e0' * n := by rw [← hS]; ring
    rw [eq1, eq2] at h1
    have a2 : (5 * e0 + 1) * n ≤ 28 * e0' * n := Nat.mul_le_mul_right n h28
    nlinarith

/-- **`n` in the progression.** -/
theorem prog_facts (e0 e0' n : ℕ) (he0' : 1 ≤ e0') (h0 : n % e0 = 0) (h1 : n % (3 * e0') = e0' - 1) :
    e0 * (n / e0) = n ∧ e0' * (3 * (n / (3 * e0')) + 1) = n + 1 ∧ (n + 1) / e0' = 3 * (n / (3 * e0')) + 1 := by
  have a := Nat.div_add_mod n e0
  have b := Nat.div_add_mod n (3 * e0')
  have e1 : e0' * (3 * (n / (3 * e0')) + 1) = n + 1 := by
    rw [h1] at b
    have : e0' * (3 * (n / (3 * e0')) + 1) = 3 * e0' * (n / (3 * e0')) + (e0' - 1) + 1 := by
      rw [add_assoc, Nat.sub_add_cancel he0']; ring
    omega
  refine ⟨by omega, e1, ?_⟩
  rw [← e1, Nat.mul_div_cancel_left _ (by omega)]

end DodAngles.BaseChoice
