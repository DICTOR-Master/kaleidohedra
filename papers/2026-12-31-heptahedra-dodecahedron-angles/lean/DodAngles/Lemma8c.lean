import Mathlib
import DodAngles.Lemma8b
import DodAngles.Lemma8cDecomp

/-!
# Lemma 8(b) for one form: both rays through the same form

With the hypotheses `PSide` of `Lemma8b`, `Δ_{Z_{ii}}(N) = o(N²)` for each form `ℓᵢ` (`lemma8c`).

Proof: `Z_decomp_same`; a small level contributes `≤ 4p′ · 2 · N_{ii}(S, S′)` (period `lcm(S, S′)`, at most two
residues, `support_same`); a tuple `(e, e′, g, d, c)` contributes `≤ 4p′ · 108` (period `54 lcm(de, de′)`); the
tuples number `≤ 135 · B · E · H(B)`, `H` the harmonic number, `H(B) ≤ 1 + log B` (Mathlib); and
`(1 + log(2N+3)) / √(⌊√N⌋+1)` tends to 0 (`small_of_sqrt_log`).

With Claude (Anthropic).
-/

open Finset Filter Topology
open scoped ArithmeticFunction.Moebius

namespace DodAngles.Lemma8c

open DodAngles.Lemma7 DodAngles.Lemma7ii DodAngles.Lemma7X DodAngles.AnDef DodAngles.ZDiv DodAngles.NijEq
  DodAngles.Lemma8Tools DodAngles.Lemma8bDecomp DodAngles.Lemma8b DodAngles.Lemma8cDecomp DodAngles.FormulaMixed
  DodAngles.PerSum

/-- **Support for one form.** -/
theorem support_same (i : Fin 5) (L k : ℕ) (hL : 0 < L) :
    ((range (k * L)).filter (fun z => L ∣ lf i z)).card ≤ 2 * k := by
  set T := (range (k * L)).filter (fun z => L ∣ lf i z)
  have hcong : ∀ z1 ∈ T, ∀ z2 ∈ T, (L : ℤ) ∣ 2 * ((z1 : ℤ) - z2) := by
    intro z1 h1 z2 h2
    simp only [T, mem_filter] at h1 h2
    exact diff_dvd i L z1 z2 h1.2 h2.2
  have hmaps : ∀ z ∈ T, 2 * z / L ∈ range (2 * k) := by
    intro z hz
    simp only [T, mem_filter, mem_range] at hz
    rw [mem_range, Nat.div_lt_iff_lt_mul hL]
    nlinarith [hz.1]
  have hinj : Set.InjOn (fun z => 2 * z / L) T := by
    intro z1 h1 z2 h2 heq
    simp only at heq
    have hc := hcong z1 h1 z2 h2
    have hm : 2 * z2 ≡ 2 * z1 [MOD L] := by
      rw [Nat.modEq_iff_dvd]; push_cast
      rw [show (2 : ℤ) * z1 - 2 * z2 = 2 * ((z1 : ℤ) - z2) by ring]; exact hc
    unfold Nat.ModEq at hm
    have a1 := Nat.div_add_mod (2 * z1) L
    have a2 := Nat.div_add_mod (2 * z2) L
    rw [heq, ← hm] at a1
    omega
  have := card_le_card_of_injOn (fun z => 2 * z / L) (s := T) (t := range (2 * k)) hmaps hinj
  simpa using this

lemma cop_or_zero_lcm (p p' r1 r2 : ℕ) (hP : PSide p p' r1 r2) (i : Fin 5) (a b k : ℕ) (hk : Nat.Coprime p k)
    (Γ : ℕ → Prop) [DecidablePred Γ] (hΓ : ∀ n, Γ n → a ∣ lf i n ∧ b ∣ lf i n) :
    Nat.Coprime p (k * Nat.lcm a b) ∨ ∀ n, wt p r1 r2 n * (if Γ n then (1 : ℝ) else 0) = 0 := by
  by_cases hd : p ∣ a ∨ p ∣ b
  · right
    intro n
    by_cases hg : Γ n
    · rcases hd with hd | hd
      · rw [wt_zero p p' r1 r2 hP i n a hd (hΓ n hg).1, zero_mul]
      · rw [wt_zero p p' r1 r2 hP i n b hd (hΓ n hg).2, zero_mul]
    · simp [hg]
  · left
    push_neg at hd
    have h1 := (Nat.Prime.coprime_iff_not_dvd hP.prime).2 hd.1
    have h2 := (Nat.Prime.coprime_iff_not_dvd hP.prime).2 hd.2
    exact Nat.Coprime.mul_right hk (Nat.Coprime.coprime_dvd_right (Nat.lcm_dvd_mul a b) (Nat.Coprime.mul_right h1 h2))

/-- **A small-level term, one form.** -/
theorem part1_same (p p' r1 r2 s1 s2 : ℕ) (hP : PSide p p' r1 r2) (i : Fin 5) (S S' : ℕ)
    (hS : 1 ≤ S) (hS' : 1 ≤ S') (N : ℕ) :
    |∑ n ∈ range N, G1 p p' r1 r2 s1 s2 i i S S' n| ≤ 4 * p' * 2 := by
  unfold G1
  have hL : 0 < 1 * Nat.lcm S S' := by rw [one_mul]; exact Nat.lcm_pos hS hS'
  have hper : ∀ n, (if S ∣ lf i (n + 1 * Nat.lcm S S') ∧ S' ∣ lf i (n + 1 * Nat.lcm S S') then (1 : ℝ) else 0) =
      (if S ∣ lf i n ∧ S' ∣ lf i n then (1 : ℝ) else 0) := by
    intro n
    exact if_congr (and_congr (dvd_shift i S n _ (by rw [one_mul]; exact Nat.dvd_lcm_left S S'))
      (dvd_shift i S' n _ (by rw [one_mul]; exact Nat.dvd_lcm_right S S'))) rfl rfl
  have hcz := cop_or_zero_lcm p p' r1 r2 hP i S S' 1 (Nat.coprime_one_right p)
    (fun n => S ∣ lf i n ∧ S' ∣ lf i n) (fun n h => h)
  have := term_bound p p' r1 r2 s1 s2 hP _ (1 * Nat.lcm S S') hL hper (fun n => 1 ≤ n)
    (fun x y z h1 h2 h3 h4 => by omega) hcz N
  refine le_trans this ?_
  rw [abs_boole_sum]
  have hsub : ((range (1 * Nat.lcm S S')).filter (fun z => S ∣ lf i z ∧ S' ∣ lf i z)).card ≤
      ((range (1 * Nat.lcm S S')).filter (fun z => Nat.lcm S S' ∣ lf i z)).card :=
    card_le_card (fun z hz => by
      simp only [mem_filter] at hz ⊢; exact ⟨hz.1, Nat.lcm_dvd hz.2.1 hz.2.2⟩)
  have hc := support_same i (Nat.lcm S S') 1 (Nat.lcm_pos hS hS')
  have : (((range (1 * Nat.lcm S S')).filter (fun z => S ∣ lf i z ∧ S' ∣ lf i z)).card : ℝ) ≤ 2 := by
    exact_mod_cast (show _ ≤ 2 by omega)
  have hp' : (0 : ℝ) ≤ 4 * p' := by positivity
  nlinarith

lemma Gam_per_gen (i j : Fin 5) (e e' g c n M : ℕ) (he : 1 ≤ e) (he' : 1 ≤ e') (hM : e ∣ M) (hM' : e' ∣ M) :
    Gam i j e e' g c (n + 54 * M) ↔ Gam i j e e' g c n := by
  unfold Gam
  obtain ⟨a, -, ha⟩ := lf_add i n (54 * M)
  obtain ⟨b, -, hb⟩ := lf_add j n (54 * M)
  obtain ⟨u, hu⟩ := hM
  obtain ⟨v, hv⟩ := hM'
  have q1 : lf i (n + 54 * M) / e = lf i n / e + 54 * (a * u) := by
    rw [ha, show a * (54 * M) = e * (54 * (a * u)) by rw [hu]; ring, Nat.add_mul_div_left _ _ (by omega)]
  have q2 : lf j (n + 54 * M) / e' = lf j n / e' + 54 * (b * v) := by
    rw [hb, show b * (54 * M) = e' * (54 * (b * v)) by rw [hv]; ring, Nat.add_mul_div_left _ _ (by omega)]
  rw [dvd_shift i e n _ ⟨54 * u, by rw [hu]; ring⟩, dvd_shift j e' n _ ⟨54 * v, by rw [hv]; ring⟩, q1, q2,
    Nat.add_mul_mod_self_left, Nat.add_mul_mod_self_left]

/-- The interval part, one form. -/
def Pin2 (i : Fin 5) (K e e' g d c n : ℕ) : Prop := K < lf i n / e ∧ Pin i i 0 (d * e) (d * e') g c n

noncomputable instance (i : Fin 5) (K e e' g d c n : ℕ) : Decidable (Pin2 i K e e' g d c n) := by
  unfold Pin2; exact Classical.dec _

lemma Pin2_convex (i : Fin 5) (K e e' g d c : ℕ) :
    ∀ x y z, x ≤ y → y ≤ z → Pin2 i K e e' g d c x → Pin2 i K e e' g d c z → Pin2 i K e e' g d c y := by
  intro x y z hxy hyz hx hz
  exact ⟨lt_of_lt_of_le hx.1 (Nat.div_le_div_right (lf_mono i hxy)),
    Pin_convex i i 0 (d * e) (d * e') g c x y z hxy hyz hx.2 hz.2⟩

lemma psi_iff (i : Fin 5) (K e e' g d c n : ℕ) (he : 1 ≤ e) (he' : 1 ≤ e') (hd : 1 ≤ d) (hc : 1 ≤ c) :
    (1 ≤ n ∧ Psi i K e e' g d c n) ↔ (Pin2 i K e e' g d c n ∧ Gam i i (d * e) (d * e') g c n) := by
  have h := phi_iff i i 0 (d * e) (d * e') g c n (Nat.one_le_iff_ne_zero.2 (by positivity))
    (Nat.one_le_iff_ne_zero.2 (by positivity)) hc
  unfold Psi Pin2
  constructor
  · rintro ⟨hn, hK, hph⟩
    obtain ⟨h1, h2⟩ := h.1 ⟨hn, hph⟩
    exact ⟨⟨hK, h1⟩, h2⟩
  · rintro ⟨⟨hK, h1⟩, h2⟩
    obtain ⟨hn, hph⟩ := h.2 ⟨h1, h2⟩
    exact ⟨hn, hK, hph⟩

/-- The tuple summand, one form. -/
noncomputable def G3 (p p' r1 r2 s1 s2 : ℕ) (i : Fin 5) (K e e' g d c n : ℕ) : ℝ :=
  if Pin2 i K e e' g d c n then wt p r1 r2 n * (wt p' s1 s2 n *
    (if Gam i i (d * e) (d * e') g c n then (1 : ℝ) else 0)) else 0

/-- **A tuple term, one form.** -/
theorem part2_same (p p' r1 r2 s1 s2 : ℕ) (hP : PSide p p' r1 r2) (i : Fin 5) (K e e' g d c : ℕ)
    (he : 1 ≤ e) (he' : 1 ≤ e') (hd : 1 ≤ d) (N : ℕ) :
    |∑ n ∈ range N, G3 p p' r1 r2 s1 s2 i K e e' g d c n| ≤ 4 * p' * 108 := by
  unfold G3
  have hde : 1 ≤ d * e := Nat.one_le_iff_ne_zero.2 (by positivity)
  have hde' : 1 ≤ d * e' := Nat.one_le_iff_ne_zero.2 (by positivity)
  set L := Nat.lcm (d * e) (d * e') with hLdef
  have hL : 0 < L := Nat.lcm_pos (by omega) (by omega)
  have hM : 0 < 54 * L := by positivity
  have hper : ∀ n, (if Gam i i (d * e) (d * e') g c (n + 54 * L) then (1 : ℝ) else 0) =
      (if Gam i i (d * e) (d * e') g c n then (1 : ℝ) else 0) := by
    intro n
    rw [if_congr (Gam_per_gen i i (d * e) (d * e') g c n L hde hde' (Nat.dvd_lcm_left _ _)
      (Nat.dvd_lcm_right _ _)) rfl rfl]
  have h54 : Nat.Coprime p 54 := by
    have h2 : Nat.Coprime p 2 := (Nat.coprime_primes hP.prime Nat.prime_two).2 (by have := hP.big; omega)
    have h3 : Nat.Coprime p 3 := (Nat.coprime_primes hP.prime Nat.prime_three).2 (by have := hP.big; omega)
    have : (54 : ℕ) = 2 * (3 * (3 * 3)) := by norm_num
    rw [this]
    exact Nat.Coprime.mul_right h2 (Nat.Coprime.mul_right h3 (Nat.Coprime.mul_right h3 h3))
  have hcz := cop_or_zero_lcm p p' r1 r2 hP i (d * e) (d * e') 54 h54 (fun n => Gam i i (d * e) (d * e') g c n)
    (fun n h => ⟨h.1, h.2.1⟩)
  have := term_bound p p' r1 r2 s1 s2 hP _ (54 * L) hM hper (Pin2 i K e e' g d c) (Pin2_convex i K e e' g d c) hcz N
  refine le_trans this ?_
  rw [abs_boole_sum]
  have hsub : ((range (54 * L)).filter (fun z => Gam i i (d * e) (d * e') g c z)).card ≤
      ((range (54 * L)).filter (fun z => L ∣ lf i z)).card :=
    card_le_card (fun z hz => by
      simp only [mem_filter] at hz ⊢; exact ⟨hz.1, Nat.lcm_dvd hz.2.1 hz.2.2.1⟩)
  have hc := support_same i L 54 hL
  have : (((range (54 * L)).filter (fun z => Gam i i (d * e) (d * e') g c z)).card : ℝ) ≤ 108 := by
    exact_mod_cast (show _ ≤ 108 by omega)
  have hp' : (0 : ℝ) ≤ 4 * p' := by positivity
  nlinarith

/-! ### Growth with a logarithm -/

lemma log_le_four_sqrt_sqrt (x : ℝ) (hx : 0 < x) : Real.log x ≤ 4 * √(√x) := by
  have h1 : Real.log (√x) = Real.log x / 2 := Real.log_sqrt hx.le
  have h2 : Real.log (√(√x)) = Real.log (√x) / 2 := Real.log_sqrt (Real.sqrt_nonneg _)
  have h3 : Real.log (√(√x)) ≤ √(√x) - 1 :=
    Real.log_le_sub_one_of_pos (Real.sqrt_pos.2 (Real.sqrt_pos.2 hx))
  linarith

theorem small_of_sqrt_log (u : ℕ → ℝ) (A : ℝ) (hA : 0 ≤ A)
    (h : ∀ᶠ N : ℕ in atTop, |u N| ≤ A * ((N : ℝ) + 1) ^ 2 * (1 + Real.log (2 * N + 3)) / (Nat.sqrt N + 1)) :
    FormulaMixed.Small u := by
  unfold FormulaMixed.Small
  have hs : Tendsto (fun N : ℕ => ((Nat.sqrt N : ℝ) + 1)) atTop atTop := by
    have : Tendsto Nat.sqrt atTop atTop :=
      tendsto_atTop_atTop.2 fun b => ⟨b * b, fun N hN => Nat.le_sqrt.2 hN⟩
    exact tendsto_atTop_add_const_right _ 1 (tendsto_natCast_atTop_atTop.comp this)
  have hlim : Tendsto (fun N : ℕ => 36 * A / √((Nat.sqrt N : ℝ) + 1)) atTop (𝓝 0) :=
    tendsto_const_nhds.div_atTop (Real.tendsto_sqrt_atTop.comp hs)
  refine squeeze_zero_norm' ?_ hlim
  filter_upwards [h, eventually_ge_atTop 1] with N hN hN1
  set s : ℝ := ((Nat.sqrt N : ℕ) : ℝ) with hsdef
  have hs0 : 0 ≤ s := Nat.cast_nonneg _
  have hN' : (1 : ℝ) ≤ N := by exact_mod_cast hN1
  have hlt : (N : ℝ) < (s + 1) ^ 2 := by
    have := Nat.lt_succ_sqrt N
    have : (N : ℝ) < ((Nat.sqrt N + 1 : ℕ) : ℝ) * ((Nat.sqrt N + 1 : ℕ) : ℝ) := by exact_mod_cast this
    push_cast at this; rw [hsdef]; nlinarith
  have hq0 : 0 < √(s + 1) := Real.sqrt_pos.2 (by linarith)
  have hq1 : 1 ≤ √(s + 1) := by rw [Real.one_le_sqrt]; linarith
  have hqq : √(s + 1) ^ 2 = s + 1 := Real.sq_sqrt (by linarith)
  have hx : (0 : ℝ) < 2 * N + 3 := by positivity
  have hsx : √(2 * (N : ℝ) + 3) ≤ 4 * (s + 1) := by
    rw [Real.sqrt_le_left (by positivity)]; nlinarith
  have hssx : √(√(2 * (N : ℝ) + 3)) ≤ 2 * √(s + 1) := by
    calc √(√(2 * (N : ℝ) + 3)) ≤ √(4 * (s + 1)) := Real.sqrt_le_sqrt hsx
      _ = 2 * √(s + 1) := by
        rw [Real.sqrt_mul (by norm_num), show (4 : ℝ) = 2 ^ 2 by norm_num, Real.sqrt_sq (by norm_num)]
  have hlog := log_le_four_sqrt_sqrt _ hx
  have hL : 1 + Real.log (2 * N + 3) ≤ 9 * √(s + 1) := by linarith
  have hL0 : 0 ≤ 1 + Real.log (2 * N + 3) := by
    have := Real.log_nonneg (show (1 : ℝ) ≤ 2 * N + 3 by linarith); linarith
  rw [Real.norm_eq_abs, abs_div, abs_of_pos (by positivity : (0 : ℝ) < (N : ℝ) ^ 2), div_le_iff₀ (by positivity)]
  have hN2 : ((N : ℝ) + 1) ^ 2 ≤ 4 * (N : ℝ) ^ 2 := by nlinarith
  calc |u N| ≤ A * ((N : ℝ) + 1) ^ 2 * (1 + Real.log (2 * N + 3)) / (s + 1) := hN
    _ ≤ A * (4 * (N : ℝ) ^ 2) * (9 * √(s + 1)) / (√(s + 1) ^ 2) := by
        rw [hqq]
        gcongr
    _ = 36 * A / √(s + 1) * (N : ℝ) ^ 2 := by
        field_simp; ring

/-! ### Assembly -/

lemma harm_le (D B : ℕ) (hDB : D ≤ B) : ∑ d ∈ Icc 1 D, (1 : ℝ) / d ≤ 1 + Real.log B := by
  have h1 : ∑ d ∈ Icc 1 D, (1 : ℝ) / d ≤ ∑ d ∈ Icc 1 B, (1 : ℝ) / d :=
    sum_le_sum_of_subset_of_nonneg (Icc_subset_Icc le_rfl hDB) (fun _ _ _ => by positivity)
  have h2 : ∑ d ∈ Icc 1 B, (1 : ℝ) / d = (harmonic B : ℝ) := by
    rw [harmonic_eq_sum_Icc]; push_cast; simp [one_div]
  rw [h2] at h1
  exact le_trans h1 (harmonic_le_one_add_log B)

/-- One cofactor `e`, from any bound `C3` on the tuple terms. -/
lemma tuple_bound_gen (p p' r1 r2 s1 s2 : ℕ) (C3 : ℝ) (hC3p : 0 ≤ C3) (i : Fin 5) (K B N e : ℕ) (he1 : 1 ≤ e)
    (hB1 : 1 ≤ B) (h3 : ∀ e' g d c, 1 ≤ e' → 1 ≤ d → |∑ n ∈ range N, G3 p p' r1 r2 s1 s2 i K e e' g d c n| ≤ C3) :
    |∑ e' ∈ Icc 1 (15 * e), ∑ g ∈ Nat.divisors 9, ∑ d ∈ Icc 1 (B / e),
      mu' d * ∑ c ∈ Icc 1 (3 * B / (d * e)), ∑ n ∈ range N, G3 p p' r1 r2 s1 s2 i K e e' g d c n| ≤
      135 * C3 * (B : ℝ) * (1 + Real.log B) := by
  have he : 1 ≤ e ∧ True := ⟨he1, trivial⟩
  have he0 : (0 : ℝ) < e := by exact_mod_cast he.1
  -- one `d`
  have hd1 : ∀ e' ∈ Icc 1 (15 * e), ∀ g ∈ Nat.divisors 9, ∀ d ∈ Icc 1 (B / e),
      |mu' d * ∑ c ∈ Icc 1 (3 * B / (d * e)), ∑ n ∈ range N, G3 p p' r1 r2 s1 s2 i K e e' g d c n| ≤
      C3 * (3 * (B : ℝ) / (d * e)) := by
    intro e' he' g _ d hd
    rw [mem_Icc] at he' hd
    have hmu : |mu' d| ≤ 1 := by
      unfold mu'; split_ifs
      · have := ArithmeticFunction.abs_moebius_le_one (n := d)
        exact_mod_cast this
      · simp
    rw [abs_mul]
    have hsum : |∑ c ∈ Icc 1 (3 * B / (d * e)), ∑ n ∈ range N, G3 p p' r1 r2 s1 s2 i K e e' g d c n| ≤
        (3 * B / (d * e) : ℕ) * C3 := by
      refine le_trans (abs_sum_le_sum_abs _ _) ?_
      refine le_trans (sum_le_sum (fun c _ => h3 e' g d c he'.1 hd.1)) ?_
      rw [sum_const, Nat.card_Icc, nsmul_eq_mul, add_tsub_cancel_right]
    have hdiv : ((3 * B / (d * e) : ℕ) : ℝ) ≤ 3 * (B : ℝ) / (d * e) := by
      have := Nat.cast_div_le (m := 3 * B) (n := d * e) (α := ℝ); push_cast at this; exact this
    calc |mu' d| * |∑ c ∈ Icc 1 (3 * B / (d * e)), ∑ n ∈ range N, G3 p p' r1 r2 s1 s2 i K e e' g d c n|
        ≤ 1 * ((3 * B / (d * e) : ℕ) * C3) := mul_le_mul hmu hsum (abs_nonneg _) zero_le_one
      _ ≤ C3 * (3 * (B : ℝ) / (d * e)) := by nlinarith
  calc _ ≤ ∑ e' ∈ Icc 1 (15 * e), ∑ g ∈ Nat.divisors 9, ∑ d ∈ Icc 1 (B / e),
        C3 * (3 * (B : ℝ) / (d * e)) := by
        refine le_trans (abs_sum_le_sum_abs _ _) (sum_le_sum (fun e' he' => ?_))
        refine le_trans (abs_sum_le_sum_abs _ _) (sum_le_sum (fun g hg => ?_))
        refine le_trans (abs_sum_le_sum_abs _ _) (sum_le_sum (fun d hd => hd1 e' he' g hg d hd))
    _ = ∑ e' ∈ Icc 1 (15 * e), ∑ g ∈ Nat.divisors 9,
        C3 * (3 * (B : ℝ) / e) * ∑ d ∈ Icc 1 (B / e), (1 : ℝ) / d := by
        refine sum_congr rfl (fun _ _ => sum_congr rfl (fun _ _ => ?_))
        rw [mul_sum]
        refine sum_congr rfl (fun d hd => ?_)
        rw [mem_Icc] at hd
        have : (0 : ℝ) < d := by exact_mod_cast hd.1
        field_simp
    _ = (15 * e : ℕ) * (3 * (C3 * (3 * (B : ℝ) / e) * ∑ d ∈ Icc 1 (B / e), (1 : ℝ) / d)) := by
        simp only [sum_const, Nat.card_Icc, add_tsub_cancel_right, nsmul_eq_mul,
          show (Nat.divisors 9).card = 3 by decide]
        push_cast; ring
    _ ≤ 135 * C3 * (B : ℝ) * (1 + Real.log (B)) := by
        have hh := harm_le (B / e) (B) (Nat.div_le_self _ _)
        have hsum0 : 0 ≤ ∑ d ∈ Icc 1 (B / e), (1 : ℝ) / d := sum_nonneg (fun _ _ => by positivity)
        push_cast
        have hBp : (0 : ℝ) ≤ B := Nat.cast_nonneg _
        have : (15 * (e : ℝ)) * (3 * (C3 * (3 * (B : ℝ) / e) * ∑ d ∈ Icc 1 (B / e), (1 : ℝ) / d)) =
            135 * C3 * (B : ℝ) * ∑ d ∈ Icc 1 (B / e), (1 : ℝ) / d := by
          field_simp; ring
        rw [this]
        exact mul_le_mul_of_nonneg_left hh (mul_nonneg (mul_nonneg (by norm_num) hC3p) hBp)

/-- **One cofactor `e`.** -/
lemma tuple_bound (p p' r1 r2 s1 s2 : ℕ) (hP : PSide p p' r1 r2) (i : Fin 5) (K B N e : ℕ) (he1 : 1 ≤ e)
    (hB1 : 1 ≤ B) :
    |∑ e' ∈ Icc 1 (15 * e), ∑ g ∈ Nat.divisors 9, ∑ d ∈ Icc 1 (B / e),
      mu' d * ∑ c ∈ Icc 1 (3 * B / (d * e)), ∑ n ∈ range N, G3 p p' r1 r2 s1 s2 i K e e' g d c n| ≤
      135 * (4 * p' * 108) * (B : ℝ) * (1 + Real.log B) :=
  tuple_bound_gen p p' r1 r2 s1 s2 _ (by positivity) i K B N e he1 hB1
    (fun e' g d c he' hd => part2_same p p' r1 r2 s1 s2 hP i K e e' g d c he1 he' hd N)

set_option maxHeartbeats 1000000 in
/-- Lemma 8(b) for one form, from any bounds `C1`, `C3` on the terms (`|wt| ≤ 1` for both weights). -/
theorem lemma8c_core (i : Fin 5) (p p' r1 r2 s1 s2 : ℕ) (C1 C3 : ℝ) (hC1p : 0 ≤ C1) (hC3p : 0 ≤ C3)
    (h1 : ∀ N S S', 1 ≤ S → 1 ≤ S' → |∑ n ∈ range N, G1 p p' r1 r2 s1 s2 i i S S' n| ≤ C1)
    (h3 : ∀ N K e e' g d c, 1 ≤ e → 1 ≤ e' → 1 ≤ d →
      |∑ n ∈ range N, G3 p p' r1 r2 s1 s2 i K e e' g d c n| ≤ C3) :
    FormulaMixed.Small (mixD (fun n => (Z i i n : ℝ)) p p' r1 r2 s1 s2) := by
  have hZ0 : (0 : ℝ) ≤ (Z i i 0 : ℝ) := Nat.cast_nonneg _
  refine small_of_sqrt_log _ ((Z i i 0 : ℝ) + 240 * C1 + 1215 * C3) (by linarith) ?_
  filter_upwards [eventually_ge_atTop 1] with N hN
  set F : ℕ → ℝ := fun n => wt p r1 r2 n * (wt p' s1 s2 n * (Z i i n : ℝ)) with hF
  rw [mixD_weight]
  have hsplit : ∑ n ∈ range N, F n = ∑ n ∈ range N, (if 1 ≤ n then F n else 0) + F 0 := by
    rw [← sum_filter_add_sum_filter_not (range N) (fun n => 1 ≤ n), sum_filter]
    congr 1
    have : (range N).filter (fun n => ¬ 1 ≤ n) = {0} := by
      ext n; simp only [mem_filter, mem_range, mem_singleton]; omega
    rw [this, sum_singleton]
  have hpt : ∀ n ∈ range N, (if 1 ≤ n then F n else 0) =
      (∑ S ∈ Icc 1 (Kd N), ∑ S' ∈ Icc 1 (Bd N), (Nij i i S S' : ℝ) * G1 p p' r1 r2 s1 s2 i i S S' n) +
      ∑ e ∈ Icc 1 (Ed N), ∑ e' ∈ Icc 1 (15 * e), ∑ g ∈ Nat.divisors 9, ∑ d ∈ Icc 1 (Bd N / e),
        mu' d * ∑ c ∈ Icc 1 (3 * Bd N / (d * e)), G3 p p' r1 r2 s1 s2 i (Kd N) e e' g d c n := by
    intro n hnN
    rw [mem_range] at hnN
    by_cases hn : 1 ≤ n
    · rw [if_pos hn, hF]
      simp only
      rw [Z_decomp_same i N n hn hnN, mul_add, mul_add]
      congr 1
      · simp only [mul_sum]
        refine sum_congr rfl (fun S _ => sum_congr rfl (fun S' _ => ?_))
        unfold G1; simp only [if_pos hn]
        split_ifs <;> ring
      · simp only [mul_sum]
        refine sum_congr rfl (fun e he => sum_congr rfl (fun e' he' => sum_congr rfl (fun g _ =>
          sum_congr rfl (fun d hd => ?_))))
        rw [mem_Icc] at he he' hd
        refine sum_congr rfl (fun c hc => ?_)
        rw [mem_Icc] at hc
        unfold G3
        have hiff := psi_iff i (Kd N) e e' g d c n he.1 he'.1 hd.1 hc.1
        by_cases hph : Psi i (Kd N) e e' g d c n
        · obtain ⟨h1, h2⟩ := hiff.1 ⟨hn, hph⟩
          rw [if_pos hph, if_pos h1, if_pos h2]; ring
        · rw [if_neg hph]
          by_cases h1 : Pin2 i (Kd N) e e' g d c n
          · have h2 : ¬ Gam i i (d * e) (d * e') g c n := fun h2 => hph (hiff.2 ⟨h1, h2⟩).2
            simp only [if_pos h1, if_neg h2, mul_zero]
          · rw [if_neg h1]; ring
    · rw [if_neg hn]
      have z1 : ∀ S S', G1 p p' r1 r2 s1 s2 i i S S' n = 0 := fun S S' => by unfold G1; simp only [if_neg hn]
      have z3 : ∀ e e' g d c, G3 p p' r1 r2 s1 s2 i (Kd N) e e' g d c n = 0 := fun e e' g d c => by
        unfold G3; rw [if_neg (fun h => hn h.2.1)]
      simp only [z1, z3, mul_zero, sum_const_zero, add_zero]
  rw [hsplit, sum_congr rfl hpt, sum_add_distrib]
  have hs1 : ∑ n ∈ range N, ∑ S ∈ Icc 1 (Kd N), ∑ S' ∈ Icc 1 (Bd N),
      (Nij i i S S' : ℝ) * G1 p p' r1 r2 s1 s2 i i S S' n =
      ∑ S ∈ Icc 1 (Kd N), ∑ S' ∈ Icc 1 (Bd N), (Nij i i S S' : ℝ) *
        ∑ n ∈ range N, G1 p p' r1 r2 s1 s2 i i S S' n := by
    rw [sum_comm]; refine sum_congr rfl (fun S _ => ?_)
    rw [sum_comm]; refine sum_congr rfl (fun S' _ => ?_)
    rw [mul_sum]
  have hs2 : ∑ n ∈ range N, ∑ e ∈ Icc 1 (Ed N), ∑ e' ∈ Icc 1 (15 * e), ∑ g ∈ Nat.divisors 9,
      ∑ d ∈ Icc 1 (Bd N / e), mu' d * ∑ c ∈ Icc 1 (3 * Bd N / (d * e)),
        G3 p p' r1 r2 s1 s2 i (Kd N) e e' g d c n =
      ∑ e ∈ Icc 1 (Ed N), ∑ e' ∈ Icc 1 (15 * e), ∑ g ∈ Nat.divisors 9, ∑ d ∈ Icc 1 (Bd N / e),
        mu' d * ∑ c ∈ Icc 1 (3 * Bd N / (d * e)), ∑ n ∈ range N, G3 p p' r1 r2 s1 s2 i (Kd N) e e' g d c n := by
    rw [sum_comm]; refine sum_congr rfl (fun e _ => ?_)
    rw [sum_comm]; refine sum_congr rfl (fun e' _ => ?_)
    rw [sum_comm]; refine sum_congr rfl (fun g _ => ?_)
    rw [sum_comm]; refine sum_congr rfl (fun d _ => ?_)
    rw [← mul_sum, sum_comm]
  rw [hs1, hs2]
  have b0 : |F 0| ≤ (Z i i 0 : ℝ) := by
    show |wt p r1 r2 0 * (wt p' s1 s2 0 * (Z i i 0 : ℝ))| ≤ _
    have h1 := wt_abs_le p r1 r2 0
    have h2 := wt_abs_le p' s1 s2 0
    generalize (Z i i 0 : ℝ) = z at hZ0 ⊢
    rw [abs_mul, abs_mul, abs_of_nonneg hZ0]
    calc |wt p r1 r2 0| * (|wt p' s1 s2 0| * z) ≤ 1 * (1 * z) :=
          mul_le_mul h1 (mul_le_mul_of_nonneg_right h2 hZ0) (mul_nonneg (abs_nonneg _) hZ0) zero_le_one
      _ = z := by ring
  have b1 : |∑ S ∈ Icc 1 (Kd N), ∑ S' ∈ Icc 1 (Bd N), (Nij i i S S' : ℝ) *
      ∑ n ∈ range N, G1 p p' r1 r2 s1 s2 i i S S' n| ≤ 60 * C1 * (Kd N : ℝ) ^ 3 := by
    refine le_trans (abs_sum_le_sum_abs _ _) ?_
    have : ∀ S ∈ Icc 1 (Kd N), |∑ S' ∈ Icc 1 (Bd N), (Nij i i S S' : ℝ) *
        ∑ n ∈ range N, G1 p p' r1 r2 s1 s2 i i S S' n| ≤ C1 * (60 * (Kd N : ℝ) ^ 2) := by
      intro S hS
      rw [mem_Icc] at hS
      refine le_trans (abs_sum_le_sum_abs _ _) ?_
      have h1 : ∀ S' ∈ Icc 1 (Bd N), |(Nij i i S S' : ℝ) * ∑ n ∈ range N, G1 p p' r1 r2 s1 s2 i i S S' n| ≤
          C1 * (Nij i i S S' : ℝ) := by
        intro S' hS'
        rw [mem_Icc] at hS'
        rw [abs_mul, abs_of_nonneg (Nat.cast_nonneg _ : (0 : ℝ) ≤ Nij i i S S'), mul_comm]
        exact mul_le_mul_of_nonneg_right (h1 N S S' hS.1 hS'.1) (Nat.cast_nonneg _)
      refine le_trans (sum_le_sum h1) ?_
      rw [← mul_sum]
      have h2 := sumNij_le i i S (Bd N)
      have h3 : (S : ℝ) ≤ Kd N := by exact_mod_cast hS.2
      have h4 : (0 : ℝ) ≤ S := Nat.cast_nonneg _
      have h5 : 60 * (S : ℝ) ^ 2 ≤ 60 * (Kd N : ℝ) ^ 2 := by nlinarith
      exact mul_le_mul_of_nonneg_left (le_trans h2 h5) hC1p
    refine le_trans (sum_le_sum this) ?_
    rw [sum_const, Nat.card_Icc, nsmul_eq_mul]
    simp only [add_tsub_cancel_right]
    nlinarith
  have hLB : (0 : ℝ) ≤ 1 + Real.log (Bd N) := by
    have : (1 : ℝ) ≤ Bd N := by unfold Bd; push_cast; linarith
    have := Real.log_nonneg this; linarith
  have b2 : |∑ e ∈ Icc 1 (Ed N), ∑ e' ∈ Icc 1 (15 * e), ∑ g ∈ Nat.divisors 9, ∑ d ∈ Icc 1 (Bd N / e),
      mu' d * ∑ c ∈ Icc 1 (3 * Bd N / (d * e)), ∑ n ∈ range N, G3 p p' r1 r2 s1 s2 i (Kd N) e e' g d c n| ≤
      135 * C3 * (Bd N : ℝ) * (1 + Real.log (Bd N)) * (Ed N : ℝ) := by
    refine le_trans (abs_sum_le_sum_abs _ _) ?_
    have : ∀ e ∈ Icc 1 (Ed N), |∑ e' ∈ Icc 1 (15 * e), ∑ g ∈ Nat.divisors 9, ∑ d ∈ Icc 1 (Bd N / e),
        mu' d * ∑ c ∈ Icc 1 (3 * Bd N / (d * e)), ∑ n ∈ range N, G3 p p' r1 r2 s1 s2 i (Kd N) e e' g d c n| ≤
        135 * C3 * (Bd N : ℝ) * (1 + Real.log (Bd N)) := by
      intro e he
      rw [mem_Icc] at he
      exact tuple_bound_gen p p' r1 r2 s1 s2 C3 hC3p i (Kd N) (Bd N) N e he.1 (by unfold Bd; omega)
        (fun e' g d c he' hd => h3 N (Kd N) e e' g d c he.1 he' hd)
    refine le_trans (sum_le_sum this) ?_
    rw [sum_const, Nat.card_Icc, nsmul_eq_mul]
    simp only [add_tsub_cancel_right]
    nlinarith
  -- the final inequality
  have hK0 : (0 : ℝ) < Kd N := by unfold Kd; positivity
  have hKc : (Kd N : ℝ) = (Nat.sqrt N : ℝ) + 1 := by unfold Kd; push_cast; ring
  have hs := Nat.sqrt_le N
  have hsR : (Nat.sqrt N : ℝ) * Nat.sqrt N ≤ N := by exact_mod_cast hs
  have hN1 : (1 : ℝ) ≤ N := by exact_mod_cast hN
  have hK2 : (Kd N : ℝ) ^ 2 ≤ 2 * ((N : ℝ) + 1) := by
    rw [hKc]; nlinarith [sq_nonneg ((Nat.sqrt N : ℝ) - 1)]
  have hB : (Bd N : ℝ) = 2 * N + 3 := by unfold Bd; push_cast; ring
  have hE : (Ed N : ℝ) * Kd N ≤ Bd N := by
    unfold Ed; exact_mod_cast Nat.div_mul_le_self (Bd N) (Kd N)
  rw [← hB, ← hKc, le_div_iff₀ hK0]
  have hBp : (0 : ℝ) ≤ Bd N := Nat.cast_nonneg _
  have k4 : (Kd N : ℝ) ^ 4 ≤ 4 * ((N : ℝ) + 1) ^ 2 := by
    have := pow_le_pow_left₀ (sq_nonneg _) hK2 2
    nlinarith
  have bb : (Bd N : ℝ) * ((Ed N : ℝ) * Kd N) ≤ 9 * ((N : ℝ) + 1) ^ 2 := by
    have := mul_le_mul_of_nonneg_left hE hBp
    nlinarith
  have kk : (Kd N : ℝ) ≤ ((N : ℝ) + 1) ^ 2 := by nlinarith
  set LB := 1 + Real.log (Bd N) with hLBdef
  have hLB1 : 1 ≤ LB := by
    have : (1 : ℝ) ≤ Bd N := by rw [hB]; linarith
    have := Real.log_nonneg this; rw [hLBdef]; linarith
  have hN0 : (0 : ℝ) ≤ ((N : ℝ) + 1) ^ 2 := by positivity
  calc _ ≤ (60 * C1 * (Kd N : ℝ) ^ 3 + 135 * C3 * (Bd N : ℝ) * LB * (Ed N : ℝ) + (Z i i 0 : ℝ)) * Kd N :=
        mul_le_mul_of_nonneg_right (abs3 _ _ _ _ _ _ b1 b2 b0) hK0.le
    _ = 60 * C1 * (Kd N : ℝ) ^ 4 + 135 * C3 * LB * ((Bd N : ℝ) * ((Ed N : ℝ) * Kd N)) +
          (Z i i 0 : ℝ) * Kd N := by ring
    _ ≤ 60 * C1 * (4 * ((N : ℝ) + 1) ^ 2 * LB) + 135 * C3 * LB * (9 * ((N : ℝ) + 1) ^ 2) +
          (Z i i 0 : ℝ) * (((N : ℝ) + 1) ^ 2 * LB) := by
        refine add_le_add (add_le_add ?_ ?_) ?_
        · exact mul_le_mul_of_nonneg_left (by nlinarith) (mul_nonneg (by norm_num) hC1p)
        · exact mul_le_mul_of_nonneg_left bb (mul_nonneg (mul_nonneg (by norm_num) hC3p) (by linarith))
        · exact mul_le_mul_of_nonneg_left (by nlinarith) hZ0
    _ = ((Z i i 0 : ℝ) + 240 * C1 + 1215 * C3) * ((N : ℝ) + 1) ^ 2 * LB := by ring

/-- **Lemma 8(b)**, both rays through one form. -/
theorem lemma8c (i : Fin 5) (p p' r1 r2 s1 s2 : ℕ) (hP : PSide p p' r1 r2) :
    FormulaMixed.Small (mixD (fun n => (Z i i n : ℝ)) p p' r1 r2 s1 s2) :=
  lemma8c_core i p p' r1 r2 s1 s2 (4 * p' * 2) (4 * p' * 108) (by positivity) (by positivity)
    (fun N S S' hS hS' => part1_same p p' r1 r2 s1 s2 hP i S S' hS hS' N)
    (fun N K e e' g d c he he' hd => part2_same p p' r1 r2 s1 s2 hP i K e e' g d c he he' hd N)

end DodAngles.Lemma8c
