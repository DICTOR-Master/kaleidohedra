import Mathlib
import DodAngles.PerSum
import DodAngles.AnDef
import DodAngles.FormulaMixed

/-!
# Lemma 8: tools for the bound on `𝒬₁`

* `crt_prod`: for coprime periods, `Σ_{n<pM} α(n) γ(n) = (Σ_{x<p} α x)(Σ_{y<M} γ y)`.
* `key_bound`: `α` of period `p`, zero mean, `Σ|α| ≤ 2` over a period; `|β| ≤ 1` of period `p′`; `γ` of period `M`,
  `p` prime to `p′M`: on every interval, `|Σ α β γ| ≤ 4 p′ Σ_{z<M} |γ z|`.
* `convex_filter_Ico`: a convex condition cuts an interval of `ℕ` in an interval.
* `support_count`: for two different forms, `#{z < k e e′ : e ∣ ℓᵢ(z), e′ ∣ ℓⱼ(z)} ≤ 24 k` (two different forms
  have a common divisor dividing 12).
* `small_of_sqrt`: a bound `A (N+1)² / (⌊√N⌋ + 1)` is `o(N²)`.

With Claude (Anthropic).
-/

open Finset Filter Topology

namespace DodAngles.Lemma8Tools

open DodAngles.PerSum DodAngles.AnDef

/-! ### Periodic sums -/

lemma sum_range_mul_per (h : ℕ → ℝ) (M : ℕ) (hM : ∀ n, h (n + M) = h n) (k : ℕ) :
    ∑ n ∈ range (k * M), h n = k * ∑ n ∈ range M, h n := by
  induction k with
  | zero => simp
  | succ k ih =>
    rw [show (k + 1) * M = k * M + M by ring, sum_range_add, ih]
    have : ∑ x ∈ range M, h (k * M + x) = ∑ n ∈ range M, h n :=
      sum_congr rfl (fun x _ => per_mul h M hM k x)
    rw [this]; push_cast; ring

/-- **Product over coprime periods.** -/
theorem crt_prod (α γ : ℕ → ℝ) (p M : ℕ) (hp : 0 < p) (hM0 : 0 < M) (co : Nat.Coprime p M)
    (hα : ∀ n, α (n + p) = α n) (hγ : ∀ n, γ (n + M) = γ n) :
    ∑ n ∈ range (p * M), α n * γ n = (∑ x ∈ range p, α x) * ∑ y ∈ range M, γ y := by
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
      have e1 : (Nat.chineseRemainder co (n % p) (n % M) : ℕ) ≡ n [MOD p] := h1.1.trans (Nat.mod_modEq n p)
      have e2 : (Nat.chineseRemainder co (n % p) (n % M) : ℕ) ≡ n [MOD M] := h1.2.trans (Nat.mod_modEq n M)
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
  rw [key, sum_product, sum_mul]
  simp only [mul_sum]

/-- **The key bound.** -/
theorem key_bound (α β γ : ℕ → ℝ) (p p' M : ℕ) (hp : 0 < p) (hp' : 0 < p') (hM : 0 < M)
    (co : Nat.Coprime p (p' * M)) (hα : ∀ n, α (n + p) = α n) (hβ : ∀ n, β (n + p') = β n)
    (hγ : ∀ n, γ (n + M) = γ n) (h0 : ∑ x ∈ range p, α x = 0) (hα1 : ∑ x ∈ range p, |α x| ≤ 2)
    (hβ1 : ∀ n, |β n| ≤ 1) (a b : ℕ) (hab : a ≤ b) :
    |∑ n ∈ Ico a b, α n * (β n * γ n)| ≤ 4 * p' * ∑ z ∈ range M, |γ z| := by
  have hβγ : ∀ n, β (n + p' * M) * γ (n + p' * M) = β n * γ n := by
    intro n
    rw [show n + p' * M = M * p' + n by ring, per_mul β p' hβ, show M * p' + n = p' * M + n by ring,
      per_mul γ M hγ]
  have h1 := interval_sum_mul_le α (fun n => β n * γ n) p (p' * M) hp (Nat.mul_pos hp' hM) co hα hβγ h0 a b hab
  have h2 : ∑ n ∈ range (p * (p' * M)), |α n * (β n * γ n)| =
      (∑ x ∈ range p, |α x|) * ∑ y ∈ range (p' * M), |β y * γ y| := by
    simp only [abs_mul]
    rw [← crt_prod (fun n => |α n|) (fun n => |β n| * |γ n|) p (p' * M) hp (Nat.mul_pos hp' hM) co
      (fun n => by simp only [hα]) (fun n => by simp only [← abs_mul]; rw [hβγ])]
  have h3 : ∑ y ∈ range (p' * M), |β y * γ y| ≤ p' * ∑ z ∈ range M, |γ z| := by
    calc ∑ y ∈ range (p' * M), |β y * γ y| ≤ ∑ y ∈ range (p' * M), |γ y| := by
          refine sum_le_sum (fun y _ => ?_)
          rw [abs_mul]
          exact mul_le_of_le_one_left (abs_nonneg _) (hβ1 y)
      _ = p' * ∑ z ∈ range M, |γ z| := sum_range_mul_per (fun n => |γ n|) M (fun n => by rw [hγ]) p'
  have h4 : 0 ≤ ∑ y ∈ range (p' * M), |β y * γ y| := sum_nonneg (fun _ _ => abs_nonneg _)
  have h5 : 0 ≤ ∑ x ∈ range p, |α x| := sum_nonneg (fun _ _ => abs_nonneg _)
  calc |∑ n ∈ Ico a b, α n * (β n * γ n)| ≤ 2 * ((∑ x ∈ range p, |α x|) * ∑ y ∈ range (p' * M), |β y * γ y|) := by
        rw [← h2]; exact h1
    _ ≤ 2 * (2 * (p' * ∑ z ∈ range M, |γ z|)) := by
        have := mul_le_mul_of_nonneg_right hα1 h4
        nlinarith
    _ = 4 * p' * ∑ z ∈ range M, |γ z| := by ring

/-! ### Convex conditions -/

theorem convex_filter_Ico (P : ℕ → Prop) [DecidablePred P] (hP : ∀ x y z, x ≤ y → y ≤ z → P x → P z → P y)
    (s t : ℕ) : ∃ a b, a ≤ b ∧ (Ico s t).filter P = Ico a b := by
  by_cases h : ((Ico s t).filter P).Nonempty
  · refine ⟨((Ico s t).filter P).min' h, ((Ico s t).filter P).max' h + 1, ?_, ?_⟩
    · have := min'_le _ _ (max'_mem _ h); omega
    · ext n
      simp only [mem_Ico]
      constructor
      · intro hn
        exact ⟨min'_le _ _ hn, Nat.lt_succ_of_le (le_max' _ _ hn)⟩
      · rintro ⟨h1, h2⟩
        have hmin := min'_mem _ h
        have hmax := max'_mem _ h
        simp only [mem_filter, mem_Ico] at hmin hmax ⊢
        exact ⟨⟨by omega, by omega⟩, hP _ n _ h1 (by omega) hmin.2 hmax.2⟩
  · rw [not_nonempty_iff_eq_empty] at h
    exact ⟨0, 0, le_rfl, by rw [h]; simp⟩

/-! ### Two different forms -/

/-- Slopes and constants of the forms. -/
def Aco : Fin 5 → ℤ := ![1, 1, 1, 2, 2]
def Kco : Fin 5 → ℤ := ![0, 1, 2, 1, 3]

lemma lf_rep (i : Fin 5) (z : ℕ) : (lf i z : ℤ) = Aco i * z + Kco i := by
  fin_cases i <;> simp [lf, Aco, Kco]

lemma Aco_dvd (i : Fin 5) : Aco i ∣ 2 := by fin_cases i <;> decide

lemma res_dvd (i j : Fin 5) (hij : i ≠ j) : Aco j * Kco i - Aco i * Kco j ∣ 12 := by
  fin_cases i <;> fin_cases j <;> first | exact absurd rfl hij | decide

lemma common_dvd (i j : Fin 5) (hij : i ≠ j) (d : ℤ) (z : ℕ) (hx : d ∣ (lf i z : ℤ)) (hy : d ∣ (lf j z : ℤ)) :
    d ∣ 12 := by
  rw [lf_rep] at hx hy
  have := dvd_sub (dvd_mul_of_dvd_right hx (Aco j)) (dvd_mul_of_dvd_right hy (Aco i))
  have e : Aco j * (Aco i * z + Kco i) - Aco i * (Aco j * z + Kco j) = Aco j * Kco i - Aco i * Kco j := by ring
  rw [e] at this
  exact dvd_trans this (res_dvd i j hij)

lemma diff_dvd (i : Fin 5) (e : ℕ) (z1 z2 : ℕ) (h1 : e ∣ lf i z1) (h2 : e ∣ lf i z2) :
    (e : ℤ) ∣ 2 * ((z1 : ℤ) - z2) := by
  have h1' : (e : ℤ) ∣ (lf i z1 : ℤ) := Int.natCast_dvd_natCast.2 h1
  have h2' : (e : ℤ) ∣ (lf i z2 : ℤ) := Int.natCast_dvd_natCast.2 h2
  have := dvd_sub h1' h2'
  rw [lf_rep, lf_rep, show Aco i * z1 + Kco i - (Aco i * z2 + Kco i) = Aco i * ((z1 : ℤ) - z2) by ring] at this
  exact dvd_trans this (mul_dvd_mul_right (Aco_dvd i) _)

/-- **Support count.** -/
theorem support_count (i j : Fin 5) (hij : i ≠ j) (e e' k : ℕ) (he : 0 < e) (he' : 0 < e') :
    ((range (k * (e * e'))).filter (fun z => e ∣ lf i z ∧ e' ∣ lf j z)).card ≤ 24 * k := by
  set T := (range (k * (e * e'))).filter (fun z => e ∣ lf i z ∧ e' ∣ lf j z)
  have hee : 0 < e * e' := Nat.mul_pos he he'
  have hcong : ∀ z1 ∈ T, ∀ z2 ∈ T, ((e * e' : ℕ) : ℤ) ∣ 24 * ((z1 : ℤ) - z2) := by
    intro z1 h1 z2 h2
    simp only [T, mem_filter] at h1 h2
    have hg : ((Nat.gcd e e' : ℕ) : ℤ) ∣ 12 :=
      common_dvd i j hij _ z1 (Int.natCast_dvd_natCast.2 (dvd_trans (Nat.gcd_dvd_left e e') h1.2.1))
        (Int.natCast_dvd_natCast.2 (dvd_trans (Nat.gcd_dvd_right e e') h1.2.2))
    have d1 := diff_dvd i e z1 z2 h1.2.1 h2.2.1
    have d2 := diff_dvd j e' z1 z2 h1.2.2 h2.2.2
    have hl : ((Nat.lcm e e' : ℕ) : ℤ) ∣ 2 * ((z1 : ℤ) - z2) := by
      rw [Int.natCast_dvd] at d1 d2 ⊢
      exact Nat.lcm_dvd d1 d2
    have := mul_dvd_mul hg hl
    rw [← Nat.cast_mul, Nat.gcd_mul_lcm] at this
    rw [show (24 : ℤ) * ((z1 : ℤ) - z2) = 12 * (2 * ((z1 : ℤ) - z2)) by ring]
    exact this
  have hmaps : ∀ z ∈ T, 24 * z / (e * e') ∈ range (24 * k) := by
    intro z hz
    simp only [T, mem_filter, mem_range] at hz
    rw [mem_range, Nat.div_lt_iff_lt_mul hee]
    nlinarith [hz.1]
  have hinj : Set.InjOn (fun z => 24 * z / (e * e')) T := by
    intro z1 h1 z2 h2 heq
    simp only at heq
    have hc := hcong z1 h1 z2 h2
    have hm : 24 * z2 ≡ 24 * z1 [MOD e * e'] := by
      rw [Nat.modEq_iff_dvd]; push_cast
      rw [show (24 : ℤ) * z1 - 24 * z2 = 24 * ((z1 : ℤ) - z2) by ring]; exact_mod_cast hc
    unfold Nat.ModEq at hm
    have a1 := Nat.div_add_mod (24 * z1) (e * e')
    have a2 := Nat.div_add_mod (24 * z2) (e * e')
    rw [heq, ← hm] at a1
    omega
  have := card_le_card_of_injOn (fun z => 24 * z / (e * e')) (s := T) (t := range (24 * k)) hmaps hinj
  simpa using this

/-! ### The growth bound -/

theorem small_of_sqrt (u : ℕ → ℝ) (A : ℝ) (h : ∀ᶠ N : ℕ in atTop, |u N| ≤ A * ((N : ℝ) + 1) ^ 2 / (Nat.sqrt N + 1)) :
    FormulaMixed.Small u := by
  unfold FormulaMixed.Small
  have hs : Tendsto (fun N : ℕ => ((Nat.sqrt N : ℝ) + 1)) atTop atTop := by
    have : Tendsto Nat.sqrt atTop atTop :=
      tendsto_atTop_atTop.2 fun b => ⟨b * b, fun N hN => Nat.le_sqrt.2 hN⟩
    exact tendsto_atTop_add_const_right _ 1 (tendsto_natCast_atTop_atTop.comp this)
  have hlim : Tendsto (fun N : ℕ => 4 * |A| / ((Nat.sqrt N : ℝ) + 1)) atTop (𝓝 0) :=
    tendsto_const_nhds.div_atTop hs
  refine squeeze_zero_norm' ?_ hlim
  filter_upwards [h, eventually_ge_atTop 1] with N hN hN1
  have hN' : (1 : ℝ) ≤ N := by exact_mod_cast hN1
  have hsq : (0 : ℝ) < (Nat.sqrt N : ℝ) + 1 := by positivity
  rw [Real.norm_eq_abs, abs_div, abs_of_pos (by positivity : (0 : ℝ) < (N : ℝ) ^ 2), div_le_iff₀ (by positivity)]
  calc |u N| ≤ A * ((N : ℝ) + 1) ^ 2 / (Nat.sqrt N + 1) := hN
    _ ≤ |A| * (4 * (N : ℝ) ^ 2) / (Nat.sqrt N + 1) := by
        gcongr
        · exact le_abs_self A
        · nlinarith
    _ = 4 * |A| / ((Nat.sqrt N : ℝ) + 1) * (N : ℝ) ^ 2 := by ring

end DodAngles.Lemma8Tools
