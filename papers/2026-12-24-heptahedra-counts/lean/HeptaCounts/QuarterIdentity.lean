import Mathlib

/-!
# The cube's quarter count and Möbius inversion

`quarter m` is the number of `1 ≤ r ≤ m / 4` prime to `m` (the `q(m)` of Theorem 1(c) of the counts paper; the
definition is word for word that of the Lean entry's `quarter`). For odd `m`:

  `4 q(m) = φ(m) − 2 [m = 1] + Σ_{d ∣ m} μ(d) χ₄(m / d)`.

Proof: Möbius inversion of the count of `r ≤ y` prime to `m`, and `4 ⌊k / 4⌋ = k − 2 + χ₄(k)` for odd `k`.
With Claude (Anthropic).
-/

open ArithmeticFunction Finset
open scoped ArithmeticFunction.Moebius

namespace HeptaCounts

/-- The number of `1 ≤ r ≤ m / 4` prime to `m`. -/
def quarter (m : ℕ) : ℕ := ((Finset.Icc 1 (m / 4)).filter (fun r => Nat.Coprime r m)).card

lemma sum_divisors_moebius (n : ℕ) : ∑ d ∈ n.divisors, (μ d : ℤ) = if n = 1 then 1 else 0 := by
  have h := congrArg (fun f : ArithmeticFunction ℤ => f n) moebius_mul_coe_zeta
  simp only [coe_mul_zeta_apply, one_apply] at h
  exact h

/-- The `r ≤ y` prime to `m`, by Möbius inversion. -/
theorem card_coprime_Icc (m y : ℕ) (hm : 0 < m) :
    ((((Icc 1 y).filter (fun r => Nat.Coprime r m)).card : ℕ) : ℤ)
      = ∑ d ∈ m.divisors, (μ d : ℤ) * ((y / d : ℕ) : ℤ) := by
  have h1 : ((((Icc 1 y).filter (fun r => Nat.Coprime r m)).card : ℕ) : ℤ)
      = ∑ r ∈ Icc 1 y, ∑ d ∈ (Nat.gcd r m).divisors, (μ d : ℤ) := by
    rw [Finset.card_filter]
    push_cast
    refine Finset.sum_congr rfl fun r _ => ?_
    rw [sum_divisors_moebius]
  have h2 : ∀ r, ∑ d ∈ (Nat.gcd r m).divisors, (μ d : ℤ)
      = ∑ d ∈ m.divisors, if d ∣ r then (μ d : ℤ) else 0 := by
    intro r
    rw [← Finset.sum_filter]
    congr 1
    ext d
    have hg : Nat.gcd r m ≠ 0 := (Nat.gcd_pos_of_pos_right r hm).ne'
    simp only [Finset.mem_filter, Nat.mem_divisors, Nat.dvd_gcd_iff]
    constructor
    · rintro ⟨⟨h1, h2⟩, -⟩; exact ⟨⟨h2, hm.ne'⟩, h1⟩
    · rintro ⟨⟨h2, -⟩, h1⟩; exact ⟨⟨h1, h2⟩, hg⟩
  rw [h1]
  simp_rw [h2]
  rw [Finset.sum_comm]
  refine Finset.sum_congr rfl fun d _ => ?_
  rw [← Finset.sum_filter, Finset.sum_const, nsmul_eq_mul, mul_comm]
  congr 2
  have hI : Icc 1 y = Ioc 0 y := by ext x; simp only [Finset.mem_Icc, Finset.mem_Ioc]; omega
  rw [hI, ← Nat.Ioc_filter_dvd_card_eq_div y d]

lemma totient_eq_card_Icc (m : ℕ) : ((Icc 1 m).filter (fun r => Nat.Coprime r m)).card = m.totient := by
  rw [← Nat.filter_coprime_Ico_eq_totient m 1]
  congr 1
  ext x
  simp only [Finset.mem_filter, Finset.mem_Icc, Finset.mem_Ico]
  constructor
  · rintro ⟨⟨h1, h2⟩, h3⟩; exact ⟨⟨h1, by omega⟩, h3.symm⟩
  · rintro ⟨⟨h1, h2⟩, h3⟩; exact ⟨⟨h1, by omega⟩, h3.symm⟩

/-- Euler's totient by Möbius inversion. -/
theorem totient_eq_sum_moebius (m : ℕ) (hm : 0 < m) :
    (m.totient : ℤ) = ∑ d ∈ m.divisors, (μ d : ℤ) * ((m / d : ℕ) : ℤ) := by
  rw [← card_coprime_Icc m m hm, totient_eq_card_Icc]

lemma four_mul_div_four (k : ℕ) (hk : Odd k) :
    4 * ((k / 4 : ℕ) : ℤ) = (k : ℤ) - 2 + ZMod.χ₄ (k : ZMod 4) := by
  have h2 := Nat.odd_iff.mp hk
  have : k % 4 = 1 ∨ k % 4 = 3 := by omega
  rcases this with h | h
  · rw [ZMod.χ₄_nat_one_mod_four h]; omega
  · rw [ZMod.χ₄_nat_three_mod_four h]; omega

/-- **The quarter identity** (build zeta study): for odd `m`,
`4 q(m) = φ(m) − 2 [m = 1] + Σ_{d ∣ m} μ(d) χ₄(m / d)`. -/
theorem quarter_identity (m : ℕ) (hm : Odd m) :
    4 * (quarter m : ℤ) = (m.totient : ℤ) - 2 * (if m = 1 then 1 else 0)
      + ∑ d ∈ m.divisors, (μ d : ℤ) * ZMod.χ₄ ((m / d : ℕ) : ZMod 4) := by
  have hm0 : 0 < m := hm.pos
  have hq : (quarter m : ℤ) = ∑ d ∈ m.divisors, (μ d : ℤ) * ((m / 4 / d : ℕ) : ℤ) := by
    unfold quarter; exact card_coprime_Icc m (m / 4) hm0
  rw [hq, totient_eq_sum_moebius m hm0, ← sum_divisors_moebius m, Finset.mul_sum, Finset.mul_sum,
    ← Finset.sum_sub_distrib, ← Finset.sum_add_distrib]
  refine Finset.sum_congr rfl fun d hd => ?_
  have hdm : d ∣ m := Nat.dvd_of_mem_divisors hd
  have hk : Odd (m / d) := Odd.of_dvd_nat hm (Nat.div_dvd_of_dvd hdm)
  have hdiv : m / 4 / d = m / d / 4 := by
    rw [Nat.div_div_eq_div_mul, Nat.div_div_eq_div_mul, mul_comm]
  rw [hdiv, show (4 : ℤ) * ((μ d : ℤ) * ((m / d / 4 : ℕ) : ℤ))
      = (μ d : ℤ) * (4 * ((m / d / 4 : ℕ) : ℤ)) by ring, four_mul_div_four (m / d) hk]
  ring

/-- Controls: the identity at the first odd `m`, and `q(m)` itself. -/
example : quarter 1 = 0 ∧ quarter 5 = 1 ∧ quarter 9 = 2 ∧ quarter 15 = 2 := by decide

end HeptaCounts
