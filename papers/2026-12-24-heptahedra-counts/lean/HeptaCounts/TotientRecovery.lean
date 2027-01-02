import HeptaCounts.Growth

/-!
# The octahedron counts determine Euler's totient

With `a(n) = 4(1 + Σ_{2 ≤ m ≤ n+1, m even} φ(m) + Σ_{3 ≤ m ≤ 2n+3, m odd} φ(m))`, the octahedron formula of
Theorem 1(a) (`octahedronFormula`, equal to the count by the Lean entry):

* `a(n+1) = a(n) + 4(φ(2n+5) + [n even] φ(n+2))` (`oct_step`);
* every `φ(m)` is an explicit function of the terms: `phiRec a m = φ(m)` (`phiRec_oct`), where `phiRec` reads
  `φ(2n+5)` from `a(n+1) − a(n)` and `φ(2k)` from `φ(k)`.

So any statement about the values of `φ` is a statement about the octahedron counts; for instance Nicolas's
criterion for the Riemann hypothesis (J.-L. Nicolas, 1983) — cited, not formalised here.

With Claude (Anthropic).
-/

open Finset

namespace HeptaCounts.TotientRecovery

open HeptaCounts.Growth

lemma sum_even_step (n : ℕ) :
    (∑ m ∈ (Icc 2 (n + 2)).filter Even, m.totient) =
      (∑ m ∈ (Icc 2 (n + 1)).filter Even, m.totient) + (if Even (n + 2) then (n + 2).totient else 0) := by
  rw [sum_filter, sum_filter, Finset.sum_Icc_succ_top (by omega)]

lemma sum_odd_step (n : ℕ) :
    (∑ m ∈ (Icc 3 (2 * (n + 1) + 3)).filter Odd, m.totient) =
      (∑ m ∈ (Icc 3 (2 * n + 3)).filter Odd, m.totient) + (2 * n + 5).totient := by
  rw [sum_filter, sum_filter, show 2 * (n + 1) + 3 = (2 * n + 4) + 1 by ring, Finset.sum_Icc_succ_top (by omega),
    Finset.sum_Icc_succ_top (by omega)]
  have h4 : ¬ Odd (2 * n + 4) := by rw [Nat.not_odd_iff_even]; exact ⟨n + 2, by ring⟩
  have h5 : Odd (2 * n + 4 + 1) := ⟨n + 2, by ring⟩
  simp only [h4, h5, if_false, if_true, add_zero]

/-- **One step of the octahedron counts.** -/
theorem oct_step (n : ℕ) : octahedronFormula (n + 1) =
    octahedronFormula n + 4 * ((2 * n + 5).totient + (if Even (n + 2) then (n + 2).totient else 0)) := by
  unfold octahedronFormula
  rw [show n + 1 + 1 = n + 2 by ring, sum_even_step, sum_odd_step]
  ring

/-- **Reading `φ` off a sequence.** -/
def phiRec (a : ℕ → ℕ) (m : ℕ) : ℕ :=
  if h : m ≤ 4 then (if m = 0 then 0 else if m ≤ 2 then 1 else 2)
  else if h2 : m % 2 = 1 then
    (a ((m - 5) / 2 + 1) - a ((m - 5) / 2)) / 4 -
      (if (m - 5) / 2 % 2 = 0 then phiRec a ((m - 5) / 2 + 2) else 0)
  else if (m / 2) % 2 = 1 then phiRec a (m / 2) else 2 * phiRec a (m / 2)
termination_by m
decreasing_by all_goals omega

lemma totient_two_mul_odd (k : ℕ) (hk : k % 2 = 1) : (2 * k).totient = k.totient := by
  rw [Nat.totient_mul (Nat.coprime_two_left.2 (Nat.odd_iff.2 hk)), Nat.totient_two, one_mul]

lemma totient_two_mul_even (k : ℕ) (hk : k % 2 = 0) : (2 * k).totient = 2 * k.totient :=
  Nat.totient_mul_of_prime_of_dvd Nat.prime_two (Nat.dvd_of_mod_eq_zero hk)

/-- **The octahedron counts determine every value of `φ`.** -/
theorem phiRec_oct (m : ℕ) : phiRec octahedronFormula m = m.totient := by
  induction m using Nat.strong_induction_on with
  | _ m ih =>
    rw [phiRec]
    by_cases h : m ≤ 4
    · rw [dif_pos h]
      interval_cases m <;> decide
    · rw [dif_neg h]
      by_cases h2 : m % 2 = 1
      · rw [dif_pos h2]
        set n := (m - 5) / 2 with hn
        have hm : m = 2 * n + 5 := by omega
        rw [oct_step n, Nat.add_sub_cancel_left, Nat.mul_div_cancel_left _ (by norm_num), ← hm]
        by_cases he : n % 2 = 0
        · have hE : Even (n + 2) := by rw [Nat.even_iff]; omega
          rw [if_pos hE, if_pos he, ih (n + 2) (by omega)]
          omega
        · have hE : ¬ Even (n + 2) := by rw [Nat.not_even_iff_odd, Nat.odd_iff]; omega
          rw [if_neg hE, if_neg he]
          omega
      · rw [dif_neg h2]
        have hm : m = 2 * (m / 2) := by omega
        rw [ih (m / 2) (by omega)]
        split_ifs with hk
        · rw [hm, Nat.mul_div_cancel_left _ (by norm_num), totient_two_mul_odd _ (by omega)]
        · conv_rhs => rw [hm]
          rw [totient_two_mul_even _ (by omega)]

end HeptaCounts.TotientRecovery
