import Mathlib
import DodAngles.TotClass

/-!
# The formula side of Theorem 1, part 1: `o(J²)` for the two classes, and bookkeeping

* `tot_diff_littleO`: the difference of the totient sums on two classes modulo a prime (`TotClass.tot_diff_bound`) is
  `o(J²)`, taking `D = ⌊√J⌋` in the explicit bound.
* `sum_progression`: a sum over `n < N`, `n ≥ u`, `n ≡ u (mod L)` as a sum over `j` of `n = u + L j`.
* `mod_iff_of_coprime`: for `p` prime not dividing `L`, the residue of `u + L j` modulo `p` is a fixed residue exactly when
  `j` lies in one residue class modulo `p`.

With Claude (Anthropic).
-/

open Finset Filter Topology

namespace DodAngles.FormulaSide

open DodAngles.TotClass

/-- `(1 + log x) / √x → 0`. -/
lemma tendsto_log_div_sqrt : Tendsto (fun x : ℝ => (1 + Real.log x) / Real.sqrt x) atTop (𝓝 0) := by
  have h1 : Tendsto (fun x : ℝ => Real.log x / x ^ (1 / 2 : ℝ)) atTop (𝓝 0) :=
    (isLittleO_log_rpow_atTop (by norm_num : (0 : ℝ) < 1 / 2)).tendsto_div_nhds_zero
  have h2 : Tendsto (fun x : ℝ => 1 / x ^ (1 / 2 : ℝ)) atTop (𝓝 0) := by
    have := tendsto_rpow_neg_atTop (by norm_num : (0 : ℝ) < 1 / 2)
    refine this.congr' (eventually_atTop.2 ⟨1, fun x hx => ?_⟩)
    show _ = 1 / _
    rw [Real.rpow_neg (by linarith)]; exact (one_div _).symm
  have h3 := h2.add h1
  rw [add_zero] at h3
  refine h3.congr' (eventually_atTop.2 ⟨1, fun x hx => ?_⟩)
  show _ = (1 + Real.log x) / Real.sqrt x
  rw [Real.sqrt_eq_rpow, add_div]

theorem tot_diff_littleO (A B M p : ℕ) (hA : 1 ≤ A) (hM : 1 ≤ M) (hp : p.Prime) (hpM : ¬ p ∣ M)
    (s r1 r2 : ℕ) (hr1 : r1 < p) (hr2 : r2 < p)
    (h1 : ∀ j, j % p = r1 → ¬ p ∣ A * j + B) (h2 : ∀ j, j % p = r2 → ¬ p ∣ A * j + B) :
    Tendsto (fun J : ℕ => (clsSum A B M p s r1 J - clsSum A B M p s r2 J) / (J : ℝ) ^ 2) atTop (𝓝 0) := by
  set c : ℝ := A + B with hc
  have hc1 : (1 : ℝ) ≤ c := by rw [hc]; exact_mod_cast (by omega : 1 ≤ A + B)
  -- the explicit majorant
  set C1 : ℝ := (A * p * M) + 2 * (p * M) * c
  set C2 : ℝ := 4 * c ^ 2 * (1 + Real.log c)
  have hlogc : 0 ≤ Real.log c := Real.log_nonneg hc1
  have key : ∀ J : ℕ, 1 ≤ J → |(clsSum A B M p s r1 J - clsSum A B M p s r2 J) / (J : ℝ) ^ 2| ≤
      C1 / Real.sqrt J + C2 * ((1 + Real.log J) / Real.sqrt J) := by
    intro J hJ
    set D := Nat.sqrt J
    have hD1 : 1 ≤ D := Nat.le_sqrt.2 (by simpa using hJ)
    have hb := tot_diff_bound A B M p hA hM hp hpM s r1 r2 hr1 hr2 h1 h2 J D hD1
    have hJR : (1 : ℝ) ≤ J := by exact_mod_cast hJ
    have hJ0 : (0 : ℝ) < J := by linarith
    have hDR : (1 : ℝ) ≤ D := by exact_mod_cast hD1
    have hsq : (D : ℝ) ≤ Real.sqrt J := by
      rw [Real.le_sqrt (by positivity) (by positivity)]
      exact_mod_cast Nat.sqrt_le' J
    have hsq2 : Real.sqrt J ≤ 2 * D := by
      rw [Real.sqrt_le_left (by positivity)]
      have := Nat.lt_succ_sqrt' J
      have h' : (J : ℝ) < ((D : ℝ) + 1) ^ 2 := by exact_mod_cast this
      nlinarith
    have hs0 : 0 < Real.sqrt J := Real.sqrt_pos.2 hJ0
    have hN : ((A * J + B : ℕ) : ℝ) ≤ c * J := by
      push_cast; rw [hc]; nlinarith
    have hN1 : (1 : ℝ) ≤ ((A * J + B : ℕ) : ℝ) := by
      exact_mod_cast (by nlinarith : 1 ≤ A * J + B)
    have hlogN : Real.log ((A * J + B : ℕ) : ℝ) ≤ Real.log c + Real.log J := by
      rw [← Real.log_mul (by positivity) (by positivity)]
      exact Real.log_le_log (by positivity) hN
    have hlogJ : 0 ≤ Real.log J := Real.log_nonneg hJR
    set N : ℝ := ((A * J + B : ℕ) : ℝ)
    -- bound the first part
    have e1 : (D : ℝ) * (J * (A * p * M) + 2 * (p * M) * N) ≤ Real.sqrt J * (J * C1) := by
      have : J * (A * p * M) + 2 * (p * M) * N ≤ (J : ℝ) * C1 := by
        simp only [C1]
        have : 2 * (p * M : ℝ) * N ≤ 2 * (p * M) * (c * J) :=
          mul_le_mul_of_nonneg_left hN (by positivity)
        nlinarith
      exact mul_le_mul hsq this (by positivity) (by positivity)
    -- bound the second part
    have e2 : 2 * (N / D * (N * (1 + Real.log N))) ≤ (J : ℝ) ^ 2 * (C2 * ((1 + Real.log J) / Real.sqrt J)) := by
      have hinvD : 1 / (D : ℝ) ≤ 2 / Real.sqrt J := by
        rw [div_le_div_iff₀ (by positivity) hs0]; linarith
      have hlog1 : 1 + Real.log N ≤ (1 + Real.log c) * (1 + Real.log J) := by nlinarith
      have hNN : N * N ≤ c ^ 2 * (J : ℝ) ^ 2 := by
        have h0 : 0 ≤ N := by linarith
        calc N * N ≤ (c * J) * (c * J) := mul_le_mul hN hN h0 (by positivity)
          _ = c ^ 2 * (J : ℝ) ^ 2 := by ring
      have e : 2 * (N / D * (N * (1 + Real.log N))) = 2 * (N * N) * (1 + Real.log N) * (1 / D) := by
        field_simp
      rw [e]
      calc 2 * (N * N) * (1 + Real.log N) * (1 / D)
          ≤ 2 * (c ^ 2 * (J : ℝ) ^ 2) * ((1 + Real.log c) * (1 + Real.log J)) * (2 / Real.sqrt J) := by
            gcongr
        _ = (J : ℝ) ^ 2 * (C2 * ((1 + Real.log J) / Real.sqrt J)) := by
            simp only [C2]; field_simp; ring
    rw [abs_div, abs_of_pos (by positivity : (0 : ℝ) < (J : ℝ) ^ 2), div_le_iff₀ (by positivity)]
    have hA1 : C1 / Real.sqrt J * (J : ℝ) ^ 2 = Real.sqrt J * (J * C1) := by
      have : C1 / Real.sqrt J * (J : ℝ) ^ 2 = J * C1 * (J / Real.sqrt J) := by ring
      rw [this, Real.div_sqrt]; ring
    rw [add_mul, hA1]
    linarith
  -- the majorant tends to 0
  have hlim : Tendsto (fun J : ℕ => C1 / Real.sqrt J + C2 * ((1 + Real.log J) / Real.sqrt J)) atTop (𝓝 0) := by
    have hnat := tendsto_natCast_atTop_atTop (R := ℝ)
    have a1 : Tendsto (fun J : ℕ => C1 / Real.sqrt J) atTop (𝓝 0) := by
      have := (tendsto_const_nhds (x := C1)).div_atTop (Real.tendsto_sqrt_atTop.comp hnat)
      simpa using this
    have a2 := (tendsto_log_div_sqrt.comp hnat).const_mul C2
    simpa using a1.add a2
  refine squeeze_zero_norm' (eventually_atTop.2 ⟨1, fun J hJ => ?_⟩) hlim
  rw [Real.norm_eq_abs]; exact key J hJ

/-! ### Bookkeeping -/

/-- Residues of `u + L j` modulo a prime not dividing `L`. -/
theorem mod_iff_of_coprime {p L : ℕ} (hp : p.Prime) (hL : ¬ p ∣ L) (u r : ℕ) (hr : r < p) :
    ∃ ρ < p, ∀ j, (u + L * j) % p = r ↔ j % p = ρ := by
  have := Fact.mk hp
  have hL0 : (L : ZMod p) ≠ 0 := by
    rw [Ne, ZMod.natCast_eq_zero_iff]; exact hL
  refine ⟨(((r : ZMod p) - (u : ZMod p)) * (L : ZMod p)⁻¹).val, ZMod.val_lt _, fun j => ?_⟩
  have e1 : (u + L * j) % p = r ↔ ((u + L * j : ℕ) : ZMod p) = (r : ZMod p) := by
    rw [ZMod.natCast_eq_natCast_iff', Nat.mod_eq_of_lt hr]
  rw [e1]
  constructor
  · intro h
    push_cast at h
    have : (j : ZMod p) = ((r : ZMod p) - (u : ZMod p)) * (L : ZMod p)⁻¹ := by
      field_simp; linear_combination h
    rw [← this, ZMod.val_natCast]
  · intro h
    have : (j : ZMod p) = ((r : ZMod p) - (u : ZMod p)) * (L : ZMod p)⁻¹ := by
      rw [← ZMod.natCast_zmod_val (((r : ZMod p) - (u : ZMod p)) * (L : ZMod p)⁻¹), ← h, ZMod.natCast_mod]
    push_cast
    rw [this]; field_simp; ring

/-- A sum over the progression `n ≡ u (mod L)`, `u ≤ n < N`, as a sum over `n = u + L j`. -/
theorem sum_progression (g : ℕ → ℝ) (L u N : ℕ) (hL : 1 ≤ L) :
    ∑ n ∈ range N, (if u ≤ n ∧ n % L = u % L then g n else 0) =
      ∑ j ∈ range N, (if u + L * j < N then g (u + L * j) else 0) := by
  rw [← sum_filter, ← sum_filter]
  refine sum_nbij' (fun n => (n - u) / L) (fun j => u + L * j) ?_ ?_ ?_ ?_ ?_
  · intro n hn
    simp only [mem_filter, mem_range] at hn ⊢
    obtain ⟨hnN, hun, hmod⟩ := hn
    have hdvd : L ∣ n - u := (Nat.modEq_iff_dvd' hun).1 hmod.symm
    obtain ⟨q, hq⟩ := hdvd
    rw [hq, Nat.mul_div_cancel_left _ (by omega)]
    have : q ≤ L * q := Nat.le_mul_of_pos_left q (by omega)
    constructor <;> omega
  · intro j hj
    simp only [mem_filter, mem_range] at hj ⊢
    refine ⟨hj.2, by omega, ?_⟩
    rw [Nat.add_mul_mod_self_left]
  · intro n hn
    simp only [mem_filter, mem_range] at hn
    obtain ⟨-, hun, hmod⟩ := hn
    obtain ⟨q, hq⟩ := (Nat.modEq_iff_dvd' hun).1 hmod.symm
    rw [hq, Nat.mul_div_cancel_left _ (by omega)]; omega
  · intro j _
    rw [Nat.add_sub_cancel_left, Nat.mul_div_cancel_left _ (by omega)]
  · intro n hn
    simp only [mem_filter, mem_range] at hn
    obtain ⟨-, hun, hmod⟩ := hn
    obtain ⟨q, hq⟩ := (Nat.modEq_iff_dvd' hun).1 hmod.symm
    congr 1
    rw [hq, Nat.mul_div_cancel_left _ (by omega)]; omega

/-! ### Partial totients on two classes -/

/-- The sum of `φ_ρ(A j + B)` over `j < J` in the class. -/
noncomputable def clsSumR (ρ : ℝ) (A B M p s r J : ℕ) : ℝ :=
  ∑ j ∈ range J, (if cls M p s r j then ((phiRho ρ (A * j + B) : ℕ) : ℝ) else 0)

lemma clsSumR_sub (ρ : ℝ) (hρ : 0 ≤ ρ) (A B M p s r J : ℕ) (hA : 1 ≤ A) :
    |clsSumR ρ A B M p s r J - ρ * clsSum A B M p s r J| ≤
      ((A * J + B : ℕ) : ℝ) * (1 + Real.log ((A * J + B : ℕ) : ℝ)) := by
  unfold clsSumR clsSum
  rw [mul_sum, ← sum_sub_distrib]
  calc _ ≤ ∑ j ∈ range J, |(if cls M p s r j then ((phiRho ρ (A * j + B) : ℕ) : ℝ) else 0) -
        ρ * (if cls M p s r j then ((A * j + B).totient : ℝ) else 0)| := abs_sum_le_sum_abs _ _
    _ ≤ ∑ j ∈ range J, ((A * j + B).divisors.card : ℝ) := sum_le_sum (fun j _ => by
        split_ifs
        · rcases Nat.eq_zero_or_pos (A * j + B) with h0 | h0
          · rw [h0]; simp [phiRho, coprimeUpTo]
          · refine le_trans (phiRho_sub hρ h0) ?_
            have := card_sqf_le (A * j + B)
            rw [ArithmeticFunction.sigma_zero_apply] at this
            exact_mod_cast le_trans (card_filter_le _ _) le_rfl
        · simp)
    _ ≤ _ := sum_card_divisors_le A B J hA

lemma tendsto_NlogN_div (A B : ℕ) (hA : 1 ≤ A) :
    Tendsto (fun J : ℕ => ((A * J + B : ℕ) : ℝ) * (1 + Real.log ((A * J + B : ℕ) : ℝ)) / (J : ℝ) ^ 2)
      atTop (𝓝 0) := by
  set c : ℝ := A + B
  have hc1 : (1 : ℝ) ≤ c := by simp only [c]; exact_mod_cast (by omega : 1 ≤ A + B)
  have hnat := tendsto_natCast_atTop_atTop (R := ℝ)
  have hs : Tendsto (fun J : ℕ => 1 / Real.sqrt J) atTop (𝓝 0) := by
    simpa using (tendsto_const_nhds (x := (1 : ℝ))).div_atTop (Real.tendsto_sqrt_atTop.comp hnat)
  have hl := tendsto_log_div_sqrt.comp hnat
  have hlim : Tendsto (fun J : ℕ => c * (1 + Real.log c) * (1 / Real.sqrt J * (1 / Real.sqrt J)) +
      c * ((1 + Real.log (J : ℝ)) / Real.sqrt J * (1 / Real.sqrt J))) atTop (𝓝 0) := by
    have := ((hs.mul hs).const_mul (c * (1 + Real.log c))).add ((hl.mul hs).const_mul c)
    simpa using this
  refine squeeze_zero' (eventually_atTop.2 ⟨0, fun J _ => by positivity⟩)
    (eventually_atTop.2 ⟨1, fun J hJ => ?_⟩) hlim
  have hJR : (1 : ℝ) ≤ J := by exact_mod_cast hJ
  have hJ0 : (0 : ℝ) < J := by linarith
  have hs0 : 0 < Real.sqrt J := Real.sqrt_pos.2 hJ0
  have hss : Real.sqrt J * Real.sqrt J = J := Real.mul_self_sqrt hJ0.le
  set N : ℝ := ((A * J + B : ℕ) : ℝ)
  have hN : N ≤ c * J := by simp only [N, c]; push_cast; nlinarith
  have hN1 : (1 : ℝ) ≤ N := by simp only [N]; exact_mod_cast (by nlinarith : 1 ≤ A * J + B)
  have hlogN : Real.log N ≤ Real.log c + Real.log J := by
    rw [← Real.log_mul (by positivity) (by positivity)]
    exact Real.log_le_log (by positivity) hN
  have hlogc : 0 ≤ Real.log c := Real.log_nonneg hc1
  have hlogJ : 0 ≤ Real.log J := Real.log_nonneg hJR
  have hR : c * (1 + Real.log c) * (1 / Real.sqrt J * (1 / Real.sqrt J)) +
      c * ((1 + Real.log (J : ℝ)) / Real.sqrt J * (1 / Real.sqrt J)) = c * (2 + Real.log c + Real.log J) / J := by
    field_simp; rw [Real.sq_sqrt hJ0.le]; ring
  rw [hR, div_le_div_iff₀ (by positivity) hJ0]
  have h1 : N * (1 + Real.log N) ≤ c * J * (2 + Real.log c + Real.log J) := by
    apply mul_le_mul hN (by linarith) (by linarith [Real.log_nonneg hN1]) (by positivity)
  nlinarith

/-- **Partial totients on two classes modulo a prime: the difference is `o(J²)`.** -/
theorem phiRho_diff_littleO (ρ : ℝ) (hρ : 0 ≤ ρ) (A B M p : ℕ) (hA : 1 ≤ A) (hM : 1 ≤ M) (hp : p.Prime)
    (hpM : ¬ p ∣ M) (s r1 r2 : ℕ) (hr1 : r1 < p) (hr2 : r2 < p)
    (h1 : ∀ j, j % p = r1 → ¬ p ∣ A * j + B) (h2 : ∀ j, j % p = r2 → ¬ p ∣ A * j + B) :
    Tendsto (fun J : ℕ => (clsSumR ρ A B M p s r1 J - clsSumR ρ A B M p s r2 J) / (J : ℝ) ^ 2) atTop (𝓝 0) := by
  have hT := (tot_diff_littleO A B M p hA hM hp hpM s r1 r2 hr1 hr2 h1 h2).const_mul ρ
  have hE := tendsto_NlogN_div A B hA
  have hlim' : Tendsto (fun J : ℕ => |ρ * ((clsSum A B M p s r1 J - clsSum A B M p s r2 J) / (J : ℝ) ^ 2)| +
      2 * (((A * J + B : ℕ) : ℝ) * (1 + Real.log ((A * J + B : ℕ) : ℝ)) / (J : ℝ) ^ 2)) atTop (𝓝 0) := by
    have := (hT.abs).add (hE.const_mul 2)
    simpa using this
  refine squeeze_zero_norm' (eventually_atTop.2 ⟨1, fun J hJ => ?_⟩) hlim'
  have hJ0 : (0 : ℝ) < (J : ℝ) ^ 2 := by positivity
  have e1 := clsSumR_sub ρ hρ A B M p s r1 J hA
  have e2 := clsSumR_sub ρ hρ A B M p s r2 J hA
  rw [Real.norm_eq_abs, abs_div, abs_of_pos hJ0, div_le_iff₀ hJ0, add_mul, abs_mul, abs_div, abs_of_pos hJ0,
    mul_div_assoc', div_mul_cancel₀ _ hJ0.ne', mul_div_assoc', div_mul_cancel₀ _ hJ0.ne']
  rw [← abs_mul ρ] at *
  have : clsSumR ρ A B M p s r1 J - clsSumR ρ A B M p s r2 J =
      ρ * (clsSum A B M p s r1 J - clsSum A B M p s r2 J) +
      ((clsSumR ρ A B M p s r1 J - ρ * clsSum A B M p s r1 J) -
        (clsSumR ρ A B M p s r2 J - ρ * clsSum A B M p s r2 J)) := by ring
  rw [this]
  calc _ ≤ |ρ * (clsSum A B M p s r1 J - clsSum A B M p s r2 J)| +
        (|clsSumR ρ A B M p s r1 J - ρ * clsSum A B M p s r1 J| +
          |clsSumR ρ A B M p s r2 J - ρ * clsSum A B M p s r2 J|) :=
        (abs_add_le _ _).trans (add_le_add le_rfl (abs_sub _ _))
    _ ≤ _ := by linarith

end DodAngles.FormulaSide
