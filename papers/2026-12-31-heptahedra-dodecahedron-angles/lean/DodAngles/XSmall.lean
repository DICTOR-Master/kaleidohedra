import DodAngles.XBound
import DodAngles.Theorem3

/-!
# Theorem 3 of the paper, with no hypothesis

* `X_pow`: for every `ε > 0` there is a `C` with `X(n) ≤ C n^(3/2 + ε)` for all `n ≥ 1`;
* `xSmall`: `X(n)/n² → 0`, the statement `XSmall` of `DodAngles.Theorem3`;
* `dodecahedron_limit`: `a(n)/n² → 216 + 108/π²`.

The proof uses no theorem on integer points of surfaces: only the divisibility `level_dvd`, the count `X_le` and the
divisor bound `τ(m)^k ≤ C m`.

With Claude (Anthropic).
-/

open Filter Topology

namespace DodAngles

open HeptaShells

lemma tauMax_pow {k C : ℕ} (hk : 1 ≤ k) (h : ∀ m : ℕ, 0 < m → m.divisors.card ^ k ≤ C * m) (L : ℕ) :
    tauMax L ^ k ≤ C * L := by
  obtain ⟨m, hm, he⟩ := Finset.exists_mem_eq_sup (Finset.range (L + 1)) ⟨0, by simp⟩ (fun m : ℕ => m.divisors.card)
  have hm' : m ≤ L := by have := Finset.mem_range.mp hm; omega
  unfold tauMax
  rw [he]
  rcases Nat.eq_zero_or_pos m with rfl | h0
  · simp [Nat.zero_pow (by omega : 0 < k)]
  · exact (h m h0).trans (Nat.mul_le_mul_left _ hm')

/-- `τ³ ≤ C' n^ε` for the largest number `τ` of divisors of a number `≤ 2n + 4`. -/
lemma tau_cube {ε : ℝ} (hε : 0 < ε) : ∃ C : ℝ, 0 ≤ C ∧ ∀ n : ℕ, 1 ≤ n →
    (tauMax (2 * n + 4) : ℝ) ^ 3 ≤ C * (n : ℝ) ^ ε := by
  obtain ⟨k, hk⟩ := exists_nat_gt (3 / ε)
  have hk0 : (0 : ℝ) < k := lt_trans (by positivity) hk
  have hk1 : 1 ≤ k := by exact_mod_cast hk0
  obtain ⟨C, hC1, hC⟩ := Cnt.divisor_bound k
  refine ⟨(C * 6 : ℝ) ^ ε, by positivity, fun n hn => ?_⟩
  have hn' : (1 : ℝ) ≤ n := by exact_mod_cast hn
  have hC' : (1 : ℝ) ≤ C := by exact_mod_cast hC1
  have h1 : (tauMax (2 * n + 4) : ℝ) ^ k ≤ C * 6 * n := by
    have h := tauMax_pow hk1 hC (2 * n + 4)
    have h2 : C * (2 * n + 4) ≤ C * 6 * n := by
      rw [mul_assoc]; exact Nat.mul_le_mul_left _ (by omega)
    exact_mod_cast h.trans h2
  have hT : (0 : ℝ) ≤ tauMax (2 * n + 4) := Nat.cast_nonneg _
  have hB : (1 : ℝ) ≤ C * 6 * n := by nlinarith [mul_le_mul hC' hn' zero_le_one (by linarith)]
  have h3 : (tauMax (2 * n + 4) : ℝ) ^ 3 = ((tauMax (2 * n + 4) : ℝ) ^ k) ^ (3 / (k : ℝ)) := by
    rw [← Real.rpow_natCast _ k, ← Real.rpow_mul hT, mul_div_cancel₀ _ hk0.ne']
    exact (Real.rpow_ofNat _ 3).symm
  have h4 : 3 / (k : ℝ) ≤ ε := by
    rw [div_le_iff₀ hk0]
    rw [div_lt_iff₀ hε] at hk
    linarith
  rw [h3, ← Real.mul_rpow (by positivity) (by positivity)]
  exact (Real.rpow_le_rpow (by positivity) h1 (by positivity)).trans (Real.rpow_le_rpow_of_exponent_le hB h4)

/-- **The power bound of Theorem 3**: for every `ε > 0` there is a constant `C` with `X(n) ≤ C n^(3/2 + ε)` for all
`n ≥ 1`. -/
theorem X_pow {ε : ℝ} (hε : 0 < ε) :
    ∃ C : ℝ, ∀ n : ℕ, 1 ≤ n → (X n : ℝ) ≤ C * (n : ℝ) ^ (3 / 2 + ε) := by
  obtain ⟨C, hC0, hC⟩ := tau_cube hε
  refine ⟨44118 + 576000 * 7 * (9 * AQ + 1) * C, fun n hn => ?_⟩
  have hn' : (1 : ℝ) ≤ n := by exact_mod_cast hn
  have hn0 : (0 : ℝ) < n := by linarith
  have hX : (X n : ℝ) ≤ 18 + 60 * (6 * n + 1) + 48 * (13 * (5 * ((2 * n + 4 + 1) * 2)) + 96 *
      (5 * (5 * tauMax (2 * n + 4) * (5 * tauMax (2 * n + 4))) *
        ((2 * n + 4 + 1) * (tauMax (2 * n + 4) * (3 * AQ * (Nat.sqrt (2 * n + 4) : ℝ) + 1))))) := by
    have h := X_le hn
    unfold RB NB at h
    exact_mod_cast h
  have hcub := hC n hn
  set t : ℝ := (tauMax (2 * n + 4) : ℝ) with ht
  have ht0 : 0 ≤ t := Nat.cast_nonneg _
  set r : ℝ := Real.sqrt n with hr
  have hr1 : 1 ≤ r := Real.one_le_sqrt.mpr hn'
  have hsq : (Nat.sqrt (2 * n + 4) : ℝ) ≤ 3 * r := by
    refine Real.nat_sqrt_le_real_sqrt.trans ?_
    rw [Real.sqrt_le_left (by positivity)]
    rw [mul_pow, hr, Real.sq_sqrt hn0.le]
    push_cast; linarith
  have hA : (0 : ℝ) ≤ AQ := Nat.cast_nonneg _
  have hfac : 3 * (AQ : ℝ) * (Nat.sqrt (2 * n + 4) : ℝ) + 1 ≤ (9 * AQ + 1) * r := by
    have := mul_le_mul_of_nonneg_left hsq (by positivity : (0 : ℝ) ≤ 3 * AQ)
    linarith
  have hmain : (2 * (n : ℝ) + 4 + 1) * (t ^ 3 * (3 * AQ * (Nat.sqrt (2 * n + 4) : ℝ) + 1)) ≤
      7 * n * (C * (n : ℝ) ^ ε * ((9 * AQ + 1) * r)) := by
    refine mul_le_mul (by linarith) (mul_le_mul hcub hfac (by positivity) (by positivity)) (by positivity)
      (by positivity)
  have hpow : (n : ℝ) * ((n : ℝ) ^ ε * r) = (n : ℝ) ^ (3 / 2 + ε) := by
    rw [hr, Real.sqrt_eq_rpow, ← Real.rpow_add hn0]
    nth_rewrite 1 [← Real.rpow_one (n : ℝ)]
    rw [← Real.rpow_add hn0]
    congr 1; ring
  have hlin : (n : ℝ) ≤ (n : ℝ) ^ (3 / 2 + ε) := by
    nth_rewrite 1 [← Real.rpow_one (n : ℝ)]
    exact Real.rpow_le_rpow_of_exponent_le hn' (by linarith)
  calc (X n : ℝ) ≤ _ := hX
    _ = 18 + 60 * (6 * n + 1) + 6240 * (2 * n + 4 + 1) + 576000 * ((2 * (n : ℝ) + 4 + 1) *
        (t ^ 3 * (3 * AQ * (Nat.sqrt (2 * n + 4) : ℝ) + 1))) := by ring
    _ ≤ 44118 * n + 576000 * (7 * n * (C * (n : ℝ) ^ ε * ((9 * AQ + 1) * r))) := by linarith
    _ = 44118 * n + 576000 * 7 * (9 * AQ + 1) * C * (n * ((n : ℝ) ^ ε * r)) := by ring
    _ ≤ (44118 + 576000 * 7 * (9 * AQ + 1) * C) * (n : ℝ) ^ (3 / 2 + ε) := by
      rw [hpow]; linarith

/-- **`X(n) = o(n²)`**: the statement left open in `DodAngles.Theorem3`. -/
theorem xSmall : XSmall := by
  obtain ⟨C, hC⟩ := X_pow (ε := 1 / 4) (by norm_num)
  have hlim : Tendsto (fun n : ℕ => C * (n : ℝ) ^ (-(1 / 4 : ℝ))) atTop (𝓝 0) := by
    have h := ((tendsto_rpow_neg_atTop (by norm_num : (0 : ℝ) < 1 / 4)).comp
      tendsto_natCast_atTop_atTop).const_mul C
    simpa using h
  refine squeeze_zero' (Eventually.of_forall fun n => by positivity) ?_ hlim
  filter_upwards [eventually_ge_atTop 1] with n hn
  have hn0 : (0 : ℝ) < n := by exact_mod_cast hn
  rw [div_le_iff₀ (by positivity), mul_assoc, ← Real.rpow_natCast (n : ℝ) 2, ← Real.rpow_add hn0]
  convert hC n hn using 3
  norm_num

/-- **Theorem 3 of the paper, the limit, with no hypothesis**: `a(n)/n² → 216 + 108/π²`. -/
theorem dodecahedron_limit :
    Tendsto (fun n : ℕ => ((angleCount dodecahedron n : ℕ) : ℝ) / (n : ℝ) ^ 2) atTop
      (𝓝 (216 + 108 / Real.pi ^ 2)) :=
  dodecahedron_growth xSmall

end DodAngles

#print axioms DodAngles.X_pow
#print axioms DodAngles.xSmall
#print axioms DodAngles.dodecahedron_limit
