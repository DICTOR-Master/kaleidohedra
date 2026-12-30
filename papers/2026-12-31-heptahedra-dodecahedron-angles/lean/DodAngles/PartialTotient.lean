module

public import Mathlib

@[expose] public section

/-!
# Lemma 6 of the paper: the partial totient

For real `ρ ≥ 0` and `m ≥ 1`, `φ_ρ(m)` is the number of `1 ≤ r ≤ ρ m` prime to `m` (`phiRho`; `φ_1 = φ`,
`phiRho_one`). We prove:

* `coprimeUpTo_eq`: `#{1 ≤ r ≤ L : gcd(r, m) = 1} = Σ_{d ∣ m} μ(d) ⌊L / d⌋` (Möbius);
* `phiRho_sub`: `|φ_ρ(m) − ρ φ(m)| ≤` the number of squarefree divisors of `m` (that is `2^ω(m)`);
* `sum_phiRho_sub`: for any set `S` of integers in `[1, N]` (for instance a residue class),
  `|Σ_{m ∈ S} φ_ρ(m) − ρ Σ_{m ∈ S} φ(m)| ≤ N (1 + log N)`, which is the `O(x log x)` of Lemma 6.

With Claude (Anthropic).
-/

open Finset ArithmeticFunction

namespace DodAngles

/-- `#{1 ≤ r ≤ L : gcd(r, m) = 1}`. -/
def coprimeUpTo (L m : ℕ) : ℕ := #{r ∈ Icc 1 L | Nat.Coprime r m}

/-- The partial totient `φ_ρ(m) = #{1 ≤ r ≤ ρ m : gcd(r, m) = 1}`. -/
noncomputable def phiRho (ρ : ℝ) (m : ℕ) : ℕ := coprimeUpTo ⌊ρ * m⌋₊ m

lemma moebius_sum_divisors (k : ℕ) : ∑ d ∈ k.divisors, (moebius d : ℤ) = if k = 1 then 1 else 0 := by
  have h := congrArg (fun f : ArithmeticFunction ℤ => f k) moebius_mul_coe_zeta
  simp only [coe_mul_zeta_apply, one_apply] at h
  exact h

lemma divisors_gcd {r m : ℕ} (hm : m ≠ 0) : (Nat.gcd r m).divisors = m.divisors.filter (· ∣ r) := by
  ext d
  simp only [Nat.mem_divisors, mem_filter, Nat.dvd_gcd_iff]
  have : Nat.gcd r m ≠ 0 := fun h => hm (Nat.eq_zero_of_gcd_eq_zero_right h)
  constructor
  · rintro ⟨⟨h1, h2⟩, -⟩; exact ⟨⟨h2, hm⟩, h1⟩
  · rintro ⟨⟨h2, -⟩, h1⟩; exact ⟨⟨h1, h2⟩, this⟩

lemma card_mult (L d : ℕ) : #{r ∈ Icc 1 L | d ∣ r} = L / d := by
  rw [← Nat.card_multiples' L d]
  congr 1
  ext r
  simp only [mem_filter, mem_Icc, mem_range]
  omega

/-- **Möbius form**: `#{1 ≤ r ≤ L : gcd(r, m) = 1} = Σ_{d ∣ m} μ(d) ⌊L / d⌋`. -/
theorem coprimeUpTo_eq (L : ℕ) {m : ℕ} (hm : 0 < m) :
    (coprimeUpTo L m : ℤ) = ∑ d ∈ m.divisors, (moebius d : ℤ) * ((L / d : ℕ) : ℤ) := by
  unfold coprimeUpTo
  rw [card_filter, Nat.cast_sum]
  have step : ∀ r ∈ Icc 1 L, ((if Nat.Coprime r m then 1 else 0 : ℕ) : ℤ) =
      ∑ d ∈ m.divisors, if d ∣ r then (moebius d : ℤ) else 0 := by
    intro r _
    rw [← sum_filter, ← divisors_gcd hm.ne', moebius_sum_divisors]
    by_cases h : Nat.gcd r m = 1
    · have hc : Nat.Coprime r m := h
      simp [hc]
    · have hc : ¬ Nat.Coprime r m := h
      simp [hc, h]
  rw [sum_congr rfl step, sum_comm]
  refine sum_congr rfl (fun d _ => ?_)
  rw [← sum_filter, sum_const, card_mult, nsmul_eq_mul, mul_comm]

lemma totient_eq_coprimeUpTo (m : ℕ) : coprimeUpTo m m = Nat.totient m := by
  rw [← Nat.filter_coprime_Ico_eq_totient m 1, coprimeUpTo]
  congr 1
  ext r
  simp only [mem_filter, mem_Icc, mem_Ico]
  constructor
  · rintro ⟨⟨h1, h2⟩, h3⟩; exact ⟨⟨h1, by omega⟩, h3.symm⟩
  · rintro ⟨⟨h1, h2⟩, h3⟩; exact ⟨⟨h1, by omega⟩, h3.symm⟩

lemma phiRho_one (m : ℕ) : phiRho 1 m = Nat.totient m := by
  rw [phiRho, one_mul, Nat.floor_natCast, totient_eq_coprimeUpTo]

lemma abs_moebius_eq (d : ℕ) : |(moebius d : ℝ)| = if Squarefree d then 1 else 0 := by
  split_ifs with h
  · rw [moebius_apply_of_squarefree h]; push_cast; simp
  · rw [moebius_eq_zero_of_not_squarefree h]; simp

/-- **Lemma 6, pointwise**: `|φ_ρ(m) − ρ φ(m)|` is at most the number of squarefree divisors of `m`. -/
theorem phiRho_sub {ρ : ℝ} (hρ : 0 ≤ ρ) {m : ℕ} (hm : 0 < m) :
    |(phiRho ρ m : ℝ) - ρ * Nat.totient m| ≤ #{d ∈ m.divisors | Squarefree d} := by
  have h1 : (phiRho ρ m : ℝ) = ∑ d ∈ m.divisors, (moebius d : ℝ) * ((⌊ρ * m⌋₊ / d : ℕ) : ℝ) := by
    have := congrArg (fun z : ℤ => (z : ℝ)) (coprimeUpTo_eq ⌊ρ * m⌋₊ hm)
    unfold phiRho
    push_cast at this
    exact this
  have h2 : (Nat.totient m : ℝ) = ∑ d ∈ m.divisors, (moebius d : ℝ) * ((m : ℝ) / d) := by
    have := coprimeUpTo_eq m hm
    rw [totient_eq_coprimeUpTo] at this
    have e : (Nat.totient m : ℝ) = ∑ d ∈ m.divisors, (moebius d : ℝ) * ((m / d : ℕ) : ℝ) := by
      have := congrArg (fun z : ℤ => (z : ℝ)) this
      push_cast at this
      exact this
    rw [e]
    refine sum_congr rfl (fun d hd => ?_)
    rw [Nat.cast_div (Nat.dvd_of_mem_divisors hd)]
    exact_mod_cast (Nat.pos_of_mem_divisors hd).ne'
  rw [h1, h2, mul_sum, ← sum_sub_distrib]
  refine (abs_sum_le_sum_abs _ _).trans ?_
  rw [card_filter]
  push_cast
  refine sum_le_sum (fun d hd => ?_)
  have hd0 : (0 : ℝ) < d := by exact_mod_cast Nat.pos_of_mem_divisors hd
  have hx : (0 : ℝ) ≤ ρ * m / d := by positivity
  have hfl : ((⌊ρ * m⌋₊ / d : ℕ) : ℝ) = (⌊ρ * m / d⌋₊ : ℝ) := by rw [Nat.floor_div_natCast]
  have e : (moebius d : ℝ) * ((⌊ρ * m⌋₊ / d : ℕ) : ℝ) - ρ * ((moebius d : ℝ) * ((m : ℝ) / d)) =
      (moebius d : ℝ) * ((⌊ρ * m / d⌋₊ : ℝ) - ρ * m / d) := by rw [hfl]; ring
  rw [e, abs_mul, abs_moebius_eq]
  have f1 := Nat.floor_le hx
  have f2 := Nat.lt_floor_add_one (ρ * m / d)
  have hb : |(⌊ρ * m / d⌋₊ : ℝ) - ρ * m / d| ≤ 1 := by
    rw [abs_le]; constructor <;> linarith
  split_ifs
  · simpa using hb
  · simp

lemma card_sqf_le (m : ℕ) : #{d ∈ m.divisors | Squarefree d} ≤ sigma 0 m := by
  rw [sigma_zero_apply]; exact card_filter_le _ _

lemma sum_sigma0_le (N : ℕ) : (∑ n ∈ Ioc 0 N, (sigma 0 n : ℝ)) ≤ N * (1 + Real.log N) := by
  have e := sum_Ioc_sigma0_eq_sum_div N
  have e' : (∑ n ∈ Ioc 0 N, (sigma 0 n : ℝ)) = ∑ n ∈ Ioc 0 N, ((N / n : ℕ) : ℝ) := by exact_mod_cast e
  rw [e']
  have hH : ((harmonic N : ℚ) : ℝ) = ∑ n ∈ Ioc 0 N, (1 : ℝ) / n := by
    rw [harmonic_eq_sum_Icc]
    push_cast
    have : Icc 1 N = Ioc 0 N := by ext x; simp only [mem_Icc, mem_Ioc]; omega
    rw [this]; simp [one_div]
  calc ∑ n ∈ Ioc 0 N, ((N / n : ℕ) : ℝ) ≤ ∑ n ∈ Ioc 0 N, (N : ℝ) * (1 / n) := by
        refine sum_le_sum (fun n _ => ?_)
        rw [mul_one_div]; exact Nat.cast_div_le
    _ = N * ((harmonic N : ℚ) : ℝ) := by rw [← mul_sum, hH]
    _ ≤ N * (1 + Real.log N) := by
        have := harmonic_le_one_add_log N
        exact mul_le_mul_of_nonneg_left this (by positivity)

/-- **Lemma 6, summed**: for any set `S` of integers in `[1, N]` (a residue class, for instance),
`|Σ_{m ∈ S} φ_ρ(m) − ρ Σ_{m ∈ S} φ(m)| ≤ N (1 + log N)`. -/
theorem sum_phiRho_sub {ρ : ℝ} (hρ : 0 ≤ ρ) {N : ℕ} {S : Finset ℕ} (hS : ∀ m ∈ S, 1 ≤ m ∧ m ≤ N) :
    |(∑ m ∈ S, (phiRho ρ m : ℝ)) - ρ * ∑ m ∈ S, (Nat.totient m : ℝ)| ≤ N * (1 + Real.log N) := by
  rw [mul_sum, ← sum_sub_distrib]
  refine (abs_sum_le_sum_abs _ _).trans ?_
  have hsub : S ⊆ Ioc 0 N := fun m hm => by
    obtain ⟨h1, h2⟩ := hS m hm; simp only [mem_Ioc]; omega
  calc ∑ m ∈ S, |(phiRho ρ m : ℝ) - ρ * Nat.totient m| ≤ ∑ m ∈ S, (sigma 0 m : ℝ) := by
        refine sum_le_sum (fun m hm => ?_)
        refine (phiRho_sub hρ (hS m hm).1).trans ?_
        exact_mod_cast card_sqf_le m
    _ ≤ ∑ n ∈ Ioc 0 N, (sigma 0 n : ℝ) := sum_le_sum_of_subset_of_nonneg hsub (fun _ _ _ => by positivity)
    _ ≤ N * (1 + Real.log N) := sum_sigma0_le N

end DodAngles
