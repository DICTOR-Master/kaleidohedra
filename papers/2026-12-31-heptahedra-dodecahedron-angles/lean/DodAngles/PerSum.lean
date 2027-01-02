import Mathlib

/-!
# Lemma 8, step 2: the cancellation lemmas

* (L1) `interval_sum_le`: if `h` has period `M ≥ 1` and `Σ_{n<M} h(n) = 0`, then every sum of `h` over an interval
  `[a, b)` is at most `2 Σ_{n<M} |h(n)|` in absolute value.
* (L2) `sum_mul_zero`: if `α` has period `p` and `Σ_{x<p} α(x) = 0`, and `γ` has period `M` with `gcd(p, M) = 1`, then
  `Σ_{n<pM} α(n) γ(n) = 0` (by the Chinese remainder theorem).
* `interval_sum_mul_le`: together, `|Σ_{n∈[a,b)} α(n) γ(n)| ≤ 2 Σ_{n<pM} |α(n) γ(n)|`.

In Lemma 8(b), `α(n) = [n ≡ r₁] − [n ≡ r₂] (mod p)` and `γ` carries the residue condition modulo `p′`, the
divisibility conditions of the cofactors and the periodic condition of Lemma 7(ii); the sum over `n` for one
value of `c` runs over an interval.

With Claude (Anthropic).
-/

open Finset

namespace DodAngles.PerSum

lemma per_mul (h : ℕ → ℝ) (M : ℕ) (hM : ∀ n, h (n + M) = h n) (k n : ℕ) : h (k * M + n) = h n := by
  induction k with
  | zero => simp
  | succ k ih => rw [show (k + 1) * M + n = (k * M + n) + M by ring, hM, ih]

lemma per_mod (h : ℕ → ℝ) (M : ℕ) (hM : ∀ n, h (n + M) = h n) (n : ℕ) : h n = h (n % M) := by
  conv_lhs => rw [← Nat.div_add_mod n M, mul_comm]
  exact per_mul h M hM _ _

lemma sum_range_per (h : ℕ → ℝ) (M : ℕ) (hM : ∀ n, h (n + M) = h n) (h0 : ∑ n ∈ range M, h n = 0) (x : ℕ) :
    ∑ n ∈ range x, h n = ∑ n ∈ range (x % M), h n := by
  have hq : ∀ q r, ∑ n ∈ range (q * M + r), h n = ∑ n ∈ range r, h n := by
    intro q r
    induction q with
    | zero => simp
    | succ q ih =>
      rw [show (q + 1) * M + r = M + (q * M + r) by ring, sum_range_add, h0, zero_add]
      rw [← ih]
      refine sum_congr rfl (fun n _ => ?_)
      rw [add_comm M n, hM]
  conv_lhs => rw [← Nat.div_add_mod x M, mul_comm]
  exact hq _ _

/-- **(L1)** -/
theorem interval_sum_le (h : ℕ → ℝ) (M : ℕ) (hM1 : 1 ≤ M) (hM : ∀ n, h (n + M) = h n)
    (h0 : ∑ n ∈ range M, h n = 0) (a b : ℕ) (hab : a ≤ b) :
    |∑ n ∈ Ico a b, h n| ≤ 2 * ∑ n ∈ range M, |h n| := by
  rw [sum_Ico_eq_sub _ hab, sum_range_per h M hM h0 b, sum_range_per h M hM h0 a]
  have hb : |∑ n ∈ range (b % M), h n| ≤ ∑ n ∈ range M, |h n| :=
    le_trans (abs_sum_le_sum_abs _ _) (sum_le_sum_of_subset_of_nonneg
      (range_subset_range.2 (Nat.mod_lt _ (by omega)).le) (fun _ _ _ => abs_nonneg _))
  have ha : |∑ n ∈ range (a % M), h n| ≤ ∑ n ∈ range M, |h n| :=
    le_trans (abs_sum_le_sum_abs _ _) (sum_le_sum_of_subset_of_nonneg
      (range_subset_range.2 (Nat.mod_lt _ (by omega)).le) (fun _ _ _ => abs_nonneg _))
  calc |∑ n ∈ range (b % M), h n - ∑ n ∈ range (a % M), h n|
      ≤ |∑ n ∈ range (b % M), h n| + |∑ n ∈ range (a % M), h n| := abs_sub _ _
    _ ≤ _ := by linarith

/-- **(L2)** -/
theorem sum_mul_zero (α γ : ℕ → ℝ) (p M : ℕ) (hp : 0 < p) (hM0 : 0 < M) (co : Nat.Coprime p M)
    (hα : ∀ n, α (n + p) = α n) (hγ : ∀ n, γ (n + M) = γ n) (h0 : ∑ x ∈ range p, α x = 0) :
    ∑ n ∈ range (p * M), α n * γ n = 0 := by
  have key : ∑ n ∈ range (p * M), α n * γ n = ∑ xy ∈ range p ×ˢ range M, α xy.1 * γ xy.2 := by
    refine sum_nbij' (fun n => (n % p, n % M)) (fun xy => (Nat.chineseRemainder co xy.1 xy.2 : ℕ))
      ?_ ?_ ?_ ?_ ?_
    · intro n _
      simp only [mem_product, mem_range]
      exact ⟨Nat.mod_lt _ hp, Nat.mod_lt _ hM0⟩
    · intro xy _
      simp only [mem_range]
      exact Nat.chineseRemainder_lt_mul co _ _ hp.ne' hM0.ne'
    · intro n hn
      simp only [mem_range] at hn
      have h1 := (Nat.chineseRemainder co (n % p) (n % M)).2
      have e1 : (Nat.chineseRemainder co (n % p) (n % M) : ℕ) ≡ n [MOD p] :=
        h1.1.trans (Nat.mod_modEq n p)
      have e2 : (Nat.chineseRemainder co (n % p) (n % M) : ℕ) ≡ n [MOD M] :=
        h1.2.trans (Nat.mod_modEq n M)
      have e := (Nat.modEq_and_modEq_iff_modEq_mul co).1 ⟨e1, e2⟩
      have hlt := Nat.chineseRemainder_lt_mul co (n % p) (n % M) hp.ne' hM0.ne'
      unfold Nat.ModEq at e
      rwa [Nat.mod_eq_of_lt hlt, Nat.mod_eq_of_lt hn] at e
    · intro xy hxy
      simp only [mem_product, mem_range] at hxy
      have h1 := (Nat.chineseRemainder co xy.1 xy.2).2
      unfold Nat.ModEq at h1
      simp only [Prod.ext_iff]
      rw [h1.1, h1.2, Nat.mod_eq_of_lt hxy.1, Nat.mod_eq_of_lt hxy.2]
      exact ⟨rfl, rfl⟩
    · intro n _
      rw [← per_mod α p hα, ← per_mod γ M hγ]
  rw [key, sum_product]
  simp only [← mul_sum, ← sum_mul, h0, zero_mul]

/-- **(L1) and (L2) together.** -/
theorem interval_sum_mul_le (α γ : ℕ → ℝ) (p M : ℕ) (hp : 0 < p) (hM0 : 0 < M) (co : Nat.Coprime p M)
    (hα : ∀ n, α (n + p) = α n) (hγ : ∀ n, γ (n + M) = γ n) (h0 : ∑ x ∈ range p, α x = 0) (a b : ℕ)
    (hab : a ≤ b) :
    |∑ n ∈ Ico a b, α n * γ n| ≤ 2 * ∑ n ∈ range (p * M), |α n * γ n| := by
  refine interval_sum_le (fun n => α n * γ n) (p * M) (Nat.mul_pos hp hM0) (fun n => ?_)
    (sum_mul_zero α γ p M hp hM0 co hα hγ h0) a b hab
  have h1 : α (n + p * M) = α n := by
    rw [show n + p * M = M * p + n by ring]; exact per_mul α p hα M n
  have h2 : γ (n + p * M) = γ n := by
    rw [show n + p * M = p * M + n by ring]; exact per_mul γ M hγ p n
  simp only [h1, h2]

end DodAngles.PerSum
