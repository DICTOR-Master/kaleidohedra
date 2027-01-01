import Mathlib

/-!
# The mean value of Euler's totient, by Möbius inversion

`Σ_{m ≤ N} φ(m) / N² → 3 / π²`, from a general lemma: for `|a| ≤ 1` and `B(y) = Σ_{e ≤ y} e b(e)` with
`|B(y) − c y² / 2| ≤ C y`, the sums `Σ_{m ≤ N} Σ_{d ∣ m} a(d) (m/d) b(m/d)` divided by `N²` tend to
`(c / 2) Σ_d a(d) / d²`; and `Σ_d μ(d) / d² = 1 / ζ(2) = 6 / π²` (Mathlib: `LSeries_one_mul_Lseries_moebius`,
`riemannZeta_two`).

This module is the file `HeptaCounts/MeanTotient.lean` of the heptahedra-counts entry, word for word, with the
namespace renamed to `DodAngles.Mean` so that it can be reused here. With Claude (Anthropic).
-/

open Finset Filter Topology ArithmeticFunction
open scoped ArithmeticFunction.Moebius

namespace DodAngles.Mean

/-! ### Euler's totient by Möbius inversion (from `HeptaCounts/QuarterIdentity.lean`, word for word) -/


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


/-- Swapping the sum over `m ≤ N` and its divisors `d`. -/
theorem sum_divisors_swap (F : ℕ → ℕ → ℝ) (N : ℕ) :
    ∑ m ∈ Ioc 0 N, ∑ d ∈ m.divisors, F d (m / d) = ∑ d ∈ Ioc 0 N, ∑ e ∈ Ioc 0 (N / d), F d e := by
  rw [Finset.sum_comm' (t' := Ioc 0 N) (s' := fun d => (Ioc 0 N).filter (d ∣ ·))]
  · refine Finset.sum_congr rfl fun d hd => ?_
    have hd0 : 0 < d := (Finset.mem_Ioc.mp hd).1
    refine Finset.sum_nbij' (fun m => m / d) (fun e => d * e) ?_ ?_ ?_ ?_ ?_
    · intro m hm
      simp only [Finset.mem_filter, Finset.mem_Ioc] at hm ⊢
      obtain ⟨⟨h0, hN⟩, k, rfl⟩ := hm
      rw [Nat.mul_div_cancel_left k hd0]
      refine ⟨Nat.pos_of_ne_zero (by rintro rfl; simp at h0), ?_⟩
      rw [Nat.le_div_iff_mul_le hd0]; linarith
    · intro e he
      simp only [Finset.mem_filter, Finset.mem_Ioc] at he ⊢
      obtain ⟨h0, hN⟩ := he
      have := (Nat.le_div_iff_mul_le hd0).mp hN
      exact ⟨⟨Nat.mul_pos hd0 h0, by linarith⟩, dvd_mul_right d e⟩
    · intro m hm
      simp only [Finset.mem_filter] at hm
      exact Nat.mul_div_cancel' hm.2
    · intro e _
      exact Nat.mul_div_cancel_left e hd0
    · intro m _
      rfl
  · intro m d
    simp only [Finset.mem_Ioc, Nat.mem_divisors, Finset.mem_filter]
    constructor
    · rintro ⟨⟨h0, hN⟩, hdm, -⟩
      have hd0 : 0 < d := Nat.pos_of_dvd_of_pos hdm h0
      exact ⟨⟨⟨h0, hN⟩, hdm⟩, hd0, (Nat.le_of_dvd h0 hdm).trans hN⟩
    · rintro ⟨⟨⟨h0, hN⟩, hdm⟩, -, -⟩
      exact ⟨⟨h0, hN⟩, hdm, h0.ne'⟩

lemma Icc_one_eq_Ioc (N : ℕ) : Icc 1 N = Ioc 0 N := by
  ext x; simp only [Finset.mem_Icc, Finset.mem_Ioc]; omega

lemma sum_inv_le_log (N : ℕ) : ∑ d ∈ Ioc 0 N, (1 : ℝ) / d ≤ 1 + Real.log N := by
  have h := harmonic_le_one_add_log N
  rw [harmonic_eq_sum_Icc, Icc_one_eq_Ioc] at h
  push_cast at h
  simpa [one_div] using h

lemma tendsto_log_div : Tendsto (fun N : ℕ => (1 + Real.log N) / N) atTop (𝓝 0) := by
  have h1 := (Real.tendsto_pow_log_div_mul_add_atTop 1 0 1 one_ne_zero).comp
    tendsto_natCast_atTop_atTop
  have h2 : Tendsto (fun N : ℕ => (1 : ℝ) / N) atTop (𝓝 0) := tendsto_one_div_atTop_nhds_zero_nat
  have := h2.add h1
  simp only [zero_add] at this
  refine this.congr fun N => ?_
  simp only [Function.comp, pow_one, one_mul, add_zero]
  ring

/-- Partial sums over `Ioc 0 N` of a summable sequence with `f 0 = 0`. -/
lemma tendsto_sum_Ioc (f : ℕ → ℝ) (hf : Summable f) (h0 : f 0 = 0) :
    Tendsto (fun N : ℕ => ∑ d ∈ Ioc 0 N, f d) atTop (𝓝 (∑' d, f d)) := by
  have h := hf.hasSum.tendsto_sum_nat.comp (tendsto_add_atTop_nat 1)
  refine h.congr fun N => ?_
  simp only [Function.comp]
  symm
  apply Finset.sum_subset
  · intro x hx; simp only [Finset.mem_Ioc] at hx; simp only [Finset.mem_range]; omega
  · intro x hx hx'
    simp only [Finset.mem_range, Finset.mem_Ioc, not_and, not_le] at hx hx'
    have : x = 0 := by
      by_contra hne
      have := hx' (Nat.pos_of_ne_zero hne); omega
    rw [this, h0]

/-- **The Möbius mean-value lemma.** -/
theorem moebius_asymptotic (a b : ℕ → ℝ) (c C : ℝ) (hC : 0 ≤ C) (ha : ∀ d, |a d| ≤ 1)
    (hB : ∀ y : ℕ, |(∑ e ∈ Ioc 0 y, (e : ℝ) * b e) - c * (y : ℝ) ^ 2 / 2| ≤ C * y) :
    Tendsto (fun N : ℕ => (∑ m ∈ Ioc 0 N, ∑ d ∈ m.divisors, a d * ((m / d : ℕ) : ℝ) * b (m / d))
      / (N : ℝ) ^ 2) atTop (𝓝 (c / 2 * ∑' d : ℕ, a d / (d : ℝ) ^ 2)) := by
  set B : ℕ → ℝ := fun y => ∑ e ∈ Ioc 0 y, (e : ℝ) * b e with hBdef
  have hS : ∀ N, (∑ m ∈ Ioc 0 N, ∑ d ∈ m.divisors, a d * ((m / d : ℕ) : ℝ) * b (m / d))
      = ∑ d ∈ Ioc 0 N, a d * B (N / d) := by
    intro N
    rw [sum_divisors_swap (fun d e => a d * (e : ℝ) * b e) N]
    refine Finset.sum_congr rfl fun d _ => ?_
    simp only [hBdef, Finset.mul_sum, mul_assoc]
  have hsum : Summable (fun d : ℕ => a d / (d : ℝ) ^ 2) := by
    refine Summable.of_norm_bounded (g := fun d : ℕ => 1 / (d : ℝ) ^ 2)
      (Real.summable_one_div_nat_pow.mpr one_lt_two) fun d => ?_
    rw [Real.norm_eq_abs, abs_div, abs_of_nonneg (by positivity : (0 : ℝ) ≤ (d : ℝ) ^ 2)]
    exact div_le_div_of_nonneg_right (ha d) (by positivity)
  have hP := tendsto_sum_Ioc _ hsum (by simp)
  -- the error term
  have herr : ∀ N : ℕ, 0 < N → |(∑ d ∈ Ioc 0 N, a d * B (N / d)) / (N : ℝ) ^ 2
      - c / 2 * ∑ d ∈ Ioc 0 N, a d / (d : ℝ) ^ 2| ≤ (C + |c|) * ((1 + Real.log N) / N) := by
    intro N hN
    have hNr : (0 : ℝ) < N := by exact_mod_cast hN
    have hrw : (∑ d ∈ Ioc 0 N, a d * B (N / d)) / (N : ℝ) ^ 2
        - c / 2 * ∑ d ∈ Ioc 0 N, a d / (d : ℝ) ^ 2
        = ∑ d ∈ Ioc 0 N, a d * (B (N / d) - c / 2 * ((N : ℝ) / d) ^ 2) / (N : ℝ) ^ 2 := by
      rw [Finset.sum_div, Finset.mul_sum, ← Finset.sum_sub_distrib]
      refine Finset.sum_congr rfl fun d hd => ?_
      have hd : (0 : ℝ) < d := by exact_mod_cast (Finset.mem_Ioc.mp hd).1
      field_simp
    rw [hrw]
    have hterm : ∀ d ∈ Ioc 0 N, |a d * (B (N / d) - c / 2 * ((N : ℝ) / d) ^ 2) / (N : ℝ) ^ 2|
        ≤ (C + |c|) / N * (1 / d) := by
      intro d hd
      have hd0 : 0 < d := (Finset.mem_Ioc.mp hd).1
      have hd : (0 : ℝ) < d := by exact_mod_cast hd0
      set y : ℝ := ((N / d : ℕ) : ℝ) with hy
      set r : ℝ := (N : ℝ) / d with hr
      have hy0 : 0 ≤ y := by positivity
      have hyr : y ≤ r := Nat.cast_div_le
      have hry : r < y + 1 := by
        have h1 : N < N / d * d + d := Nat.lt_div_mul_add hd0
        have h2 : (N : ℝ) < y * d + d := by rw [hy]; exact_mod_cast h1
        rw [hr, div_lt_iff₀ hd]; linarith
      have hB1 := hB (N / d)
      rw [← hy] at hB1
      have hsq : |y ^ 2 - r ^ 2| ≤ 2 * r := by
        rw [abs_le]; constructor <;> nlinarith
      have hmain : |B (N / d) - c / 2 * r ^ 2| ≤ (C + |c|) * r := by
        have : B (N / d) - c / 2 * r ^ 2 = (B (N / d) - c * y ^ 2 / 2) + c / 2 * (y ^ 2 - r ^ 2) := by ring
        rw [this]
        refine (abs_add_le _ _).trans ?_
        rw [abs_mul, abs_div, abs_two]
        have hc := abs_nonneg c
        nlinarith [hB1]
      rw [abs_div, abs_mul, abs_of_pos (by positivity : (0 : ℝ) < (N : ℝ) ^ 2)]
      have hr' : r = N * (1 / d) := by rw [hr]; ring
      calc |a d| * |B (N / d) - c / 2 * r ^ 2| / (N : ℝ) ^ 2
          ≤ 1 * ((C + |c|) * r) / (N : ℝ) ^ 2 := by
            apply div_le_div_of_nonneg_right _ (by positivity)
            exact mul_le_mul (ha d) hmain (abs_nonneg _) zero_le_one
        _ = (C + |c|) / N * (1 / d) := by rw [hr']; field_simp
    refine (Finset.abs_sum_le_sum_abs _ _).trans ((Finset.sum_le_sum hterm).trans ?_)
    rw [← Finset.mul_sum]
    have hCc : 0 ≤ C + |c| := by positivity
    calc (C + |c|) / N * ∑ d ∈ Ioc 0 N, (1 : ℝ) / d ≤ (C + |c|) / N * (1 + Real.log N) :=
          mul_le_mul_of_nonneg_left (sum_inv_le_log N) (by positivity)
      _ = (C + |c|) * ((1 + Real.log N) / N) := by ring
  have hE : Tendsto (fun N : ℕ => (∑ d ∈ Ioc 0 N, a d * B (N / d)) / (N : ℝ) ^ 2
      - c / 2 * ∑ d ∈ Ioc 0 N, a d / (d : ℝ) ^ 2) atTop (𝓝 0) := by
    have hlim : Tendsto (fun N : ℕ => (C + |c|) * ((1 + Real.log N) / N)) atTop (𝓝 0) := by
      simpa using tendsto_log_div.const_mul (C + |c|)
    refine squeeze_zero_norm' ?_ hlim
    filter_upwards [eventually_gt_atTop 0] with N hN
    rw [Real.norm_eq_abs]; exact herr N hN
  have := hE.add (hP.const_mul (c / 2))
  simp only [zero_add, sub_add_cancel] at this
  refine this.congr fun N => ?_
  rw [hS]

/-- `Σ_d μ(d) / d² = 6 / π²`. -/
theorem tsum_moebius_div_sq : ∑' d : ℕ, (μ d : ℝ) / (d : ℝ) ^ 2 = 6 / Real.pi ^ 2 := by
  have h2 : (1 : ℝ) < (2 : ℂ).re := by norm_num
  have hL := LSeries_one_mul_Lseries_moebius h2
  rw [LSeries_one_eq_riemannZeta h2, riemannZeta_two] at hL
  have hpi : (Real.pi : ℂ) ≠ 0 := Complex.ofReal_ne_zero.mpr Real.pi_ne_zero
  have hLμ : LSeries (fun n => ((μ n : ℤ) : ℂ)) 2 = 6 / (Real.pi : ℂ) ^ 2 := by
    field_simp at hL ⊢
    linear_combination hL
  apply Complex.ofReal_injective
  push_cast
  rw [← hLμ]
  unfold LSeries
  refine tsum_congr fun n => ?_
  rcases Nat.eq_zero_or_pos n with rfl | hn
  · simp [LSeries.term]
  · simp [LSeries.term, hn.ne', Complex.cpow_ofNat]

lemma sum_id_bound (y : ℕ) : |(∑ e ∈ Ioc 0 y, (e : ℝ) * 1) - 1 * (y : ℝ) ^ 2 / 2| ≤ (1 : ℝ) * (y : ℝ) := by
  have h : ∀ y : ℕ, ∑ e ∈ Ioc 0 y, (e : ℝ) * 1 = (y : ℝ) * (y + 1) / 2 := by
    intro y
    induction y with
    | zero => simp
    | succ k ih =>
      rw [Finset.sum_Ioc_succ_top (Nat.zero_le k), ih]; push_cast; ring
  rw [h]
  have : (y : ℝ) * (y + 1) / 2 - 1 * (y : ℝ) ^ 2 / 2 = y / 2 := by ring
  rw [this, abs_of_nonneg (by positivity)]
  have : (0 : ℝ) ≤ y := by positivity
  linarith

/-- `Σ_{m ≤ N} φ(m)`. -/
def totSum (N : ℕ) : ℕ := ∑ m ∈ Ioc 0 N, m.totient

lemma totient_real (m : ℕ) : (m.totient : ℝ) = ∑ d ∈ m.divisors, (μ d : ℝ) * ((m / d : ℕ) : ℝ) * 1 := by
  rcases Nat.eq_zero_or_pos m with rfl | hm
  · simp
  · have h := totient_eq_sum_moebius m hm
    have := congrArg (fun z : ℤ => (z : ℝ)) h
    simp only [Int.cast_sum, Int.cast_mul, Int.cast_natCast] at this
    simpa using this

/-- **The mean value of φ**: `Σ_{m ≤ N} φ(m) / N² → 3 / π²`. -/
theorem totSum_tendsto : Tendsto (fun N : ℕ => (totSum N : ℝ) / (N : ℝ) ^ 2) atTop (𝓝 (3 / Real.pi ^ 2)) := by
  have h := moebius_asymptotic (fun d => (μ d : ℝ)) (fun _ => 1) 1 1 zero_le_one
    (fun d => by exact_mod_cast abs_moebius_le_one) sum_id_bound
  rw [tsum_moebius_div_sq] at h
  have h3 : (1 : ℝ) / 2 * (6 / Real.pi ^ 2) = 3 / Real.pi ^ 2 := by ring
  rw [h3] at h
  refine h.congr fun N => ?_
  unfold totSum
  push_cast
  rw [Finset.sum_congr rfl fun m _ => totient_real m]

end DodAngles.Mean
