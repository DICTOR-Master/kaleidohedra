import Mathlib
import DodAngles.AShift

/-!
# Lemma 8 on the base quadruple `𝒬₀`

On `𝒬₀` the weights are `[n ≡ 0] − [n ≡ u]` modulo `p` and `[n ≡ −1] − [n ≡ u′]` modulo `p′`, where no form
vanishes at `u` modulo `p` or at `u′` modulo `p′` (`QSide`). A term with a periodic factor of period `M`:

* cancels, up to `4(p + p′) Σ|γ|`, when `M` is prime to `p` or to `p′` (`ico_bound`);
* otherwise, if `p` and `p′` each divide a form that is divisible by the cofactors, has all weights `≥ 0`
  (`weight_nonneg`), and vanishes when both divide the same form (`weight_zero_same`).

So on `𝒬₀` the same-form counts `Z_{ii}` have small mixed differences (`lemma8c0`).

With Claude (Anthropic).
-/

open Finset Filter

namespace DodAngles.Lemma8Base

open DodAngles.Lemma7 DodAngles.Lemma7ii DodAngles.Lemma7X DodAngles.AnDef DodAngles.ZDiv DodAngles.NijEq
  DodAngles.Lemma8Tools DodAngles.Lemma8bDecomp DodAngles.Lemma8b DodAngles.Lemma8cDecomp DodAngles.Lemma8c
  DodAngles.FormulaMixed DodAngles.PerSum DodAngles.AShift

/-- The hypotheses on `𝒬₀`. -/
structure QSide (p p' u u' : ℕ) : Prop where
  prime : p.Prime
  prime' : p'.Prime
  ne : p ≠ p'
  big : 3 < p
  big' : 3 < p'
  hu : u < p
  hu' : u' < p'
  av : ∀ k, ¬ p ∣ lf k u
  av' : ∀ k, ¬ p' ∣ lf k u'

lemma form_at_zero (q : ℕ) (i : Fin 5) (hq : 3 < q) (h : q ∣ lf i 0) : i = 0 := by
  fin_cases i
  · rfl
  all_goals (exfalso; simp only [lf] at h; have := Nat.le_of_dvd (by norm_num) h; omega)

lemma form_at_pm1 (q : ℕ) (i : Fin 5) (hq : 3 < q) (h : q ∣ lf i (q - 1)) : i = 1 := by
  have hz : (q : ℤ) ∣ Kco i - Aco i := by
    have h1 : (q : ℤ) ∣ (lf i (q - 1) : ℤ) := by exact_mod_cast h
    rw [lf_rep, Nat.cast_sub (by omega)] at h1
    have : Aco i * ((q : ℤ) - ((1 : ℕ) : ℤ)) + Kco i = Aco i * q + (Kco i - Aco i) := by push_cast; ring
    rw [this] at h1
    exact (dvd_add_right (dvd_mul_left _ _)).mp h1
  obtain ⟨k, hk⟩ := hz
  have hq' : (3 : ℤ) < q := by exact_mod_cast hq
  have key : (q : ℤ) * k = 0 ∨ 4 ≤ |(q : ℤ) * k| := by
    rcases eq_or_ne k 0 with h0 | h0
    · left; simp [h0]
    · right
      rw [abs_mul, abs_of_pos (by omega)]
      have : 1 ≤ |k| := Int.one_le_abs h0
      nlinarith
  rw [← hk] at key
  fin_cases i <;> simp [Aco, Kco] at key ⊢

lemma wt_nonneg (q r s : ℕ) (k : Fin 5) (n : ℕ) (hd : q ∣ lf k n) (hav : ¬ q ∣ lf k s) : 0 ≤ wt q r s n := by
  unfold wt
  have : ¬ n % q = s := fun h => hav (by rw [← h, ← dvd_lf_mod]; exact hd)
  rw [if_neg this]; split_ifs <;> norm_num

lemma wt_eq_zero (q r s : ℕ) (k : Fin 5) (n : ℕ) (hav : ¬ q ∣ lf k s) (hd : q ∣ lf k n) (hr : ¬ n % q = r) :
    wt q r s n = 0 := by
  unfold wt
  rw [if_neg hr, if_neg (fun h => hav (by rw [← h, ← dvd_lf_mod]; exact hd))]; ring

/-- **Survivors have weights `≥ 0`.** -/
lemma weight_nonneg (p p' u u' : ℕ) (hQ : QSide p p' u u') (i j : Fin 5) (e e' n : ℕ)
    (hp : p ∣ e ∨ p ∣ e') (hp' : p' ∣ e ∨ p' ∣ e') (he : e ∣ lf i n) (he' : e' ∣ lf j n) :
    0 ≤ wt p 0 u n * wt p' (p' - 1) u' n := by
  refine mul_nonneg ?_ ?_
  · rcases hp with h | h
    · exact wt_nonneg p 0 u i n (dvd_trans h he) (hQ.av i)
    · exact wt_nonneg p 0 u j n (dvd_trans h he') (hQ.av j)
  · rcases hp' with h | h
    · exact wt_nonneg p' _ u' i n (dvd_trans h he) (hQ.av' i)
    · exact wt_nonneg p' _ u' j n (dvd_trans h he') (hQ.av' j)

/-- **No survivors for one form.** -/
lemma weight_zero_same (p p' u u' : ℕ) (hQ : QSide p p' u u') (i : Fin 5) (n : ℕ)
    (hp : p ∣ lf i n) (hp' : p' ∣ lf i n) : wt p 0 u n * wt p' (p' - 1) u' n = 0 := by
  by_cases h0 : n % p = 0
  · by_cases h1 : n % p' = p' - 1
    · exfalso
      have a := form_at_zero p i hQ.big (by rw [← h0, ← dvd_lf_mod]; exact hp)
      have b := form_at_pm1 p' i hQ.big' (by rw [← h1, ← dvd_lf_mod]; exact hp')
      rw [a] at b; exact absurd b (by decide)
    · rw [wt_eq_zero p' _ u' i n (hQ.av' i) hp' h1, mul_zero]
  · rw [wt_eq_zero p 0 u i n (hQ.av i) hp h0, zero_mul]

/-- **Cancellation** when the period is prime to `p` or to `p′`. -/
lemma ico_bound (p p' u u' : ℕ) (hQ : QSide p p' u u') (γ : ℕ → ℝ) (M : ℕ) (hM : 0 < M)
    (hγ : ∀ n, γ (n + M) = γ n) (hco : Nat.Coprime p M ∨ Nat.Coprime p' M) (a b : ℕ) (hab : a ≤ b) :
    |∑ n ∈ Ico a b, wt p 0 u n * (wt p' (p' - 1) u' n * γ n)| ≤ 4 * (p + p') * ∑ z ∈ range M, |γ z| := by
  have hpp : Nat.Coprime p p' := (Nat.coprime_primes hQ.prime hQ.prime').2 hQ.ne
  have hS : 0 ≤ ∑ z ∈ range M, |γ z| := sum_nonneg (fun _ _ => abs_nonneg _)
  have hu1 : p' - 1 < p' := by have := hQ.big'; omega
  rcases hco with hc | hc
  · have := key_bound (wt p 0 u) (wt p' (p' - 1) u') γ p p' M hQ.prime.pos hQ.prime'.pos hM
      (Nat.Coprime.mul_right hpp hc) (wt_per p 0 u) (wt_per p' _ u') hγ (wt_sum p 0 u hQ.prime.pos hQ.hu)
      (wt_abs_sum p 0 u hQ.prime.pos hQ.hu) (wt_abs_le p' _ u') a b hab
    refine le_trans this ?_
    have : (4 * p' : ℝ) ≤ 4 * (p + p') := by have : (0 : ℝ) ≤ p := Nat.cast_nonneg _; linarith
    exact mul_le_mul_of_nonneg_right this hS
  · have hsw : ∑ n ∈ Ico a b, wt p 0 u n * (wt p' (p' - 1) u' n * γ n) =
        ∑ n ∈ Ico a b, wt p' (p' - 1) u' n * (wt p 0 u n * γ n) := sum_congr rfl (fun _ _ => by ring)
    rw [hsw]
    have := key_bound (wt p' (p' - 1) u') (wt p 0 u) γ p' p M hQ.prime'.pos hQ.prime.pos hM
      (Nat.Coprime.mul_right (Nat.Coprime.symm hpp) hc) (wt_per p' _ u') (wt_per p 0 u) hγ
      (wt_sum p' _ u' hu1 hQ.hu') (wt_abs_sum p' _ u' hu1 hQ.hu') (wt_abs_le p 0 u) a b hab
    refine le_trans this ?_
    have : (4 * p : ℝ) ≤ 4 * (p + p') := by have : (0 : ℝ) ≤ p' := Nat.cast_nonneg _; linarith
    exact mul_le_mul_of_nonneg_right this hS

/-- A term on `𝒬₀`, two-sided. -/
theorem term_abs0 (p p' u u' : ℕ) (hQ : QSide p p' u u') (γ : ℕ → ℝ) (M : ℕ) (hM : 0 < M)
    (hγ : ∀ n, γ (n + M) = γ n) (P : ℕ → Prop) [DecidablePred P]
    (hPc : ∀ x y z, x ≤ y → y ≤ z → P x → P z → P y)
    (hcz : Nat.Coprime p M ∨ Nat.Coprime p' M ∨ ∀ n, wt p 0 u n * (wt p' (p' - 1) u' n * γ n) = 0) (N : ℕ) :
    |∑ n ∈ range N, (if P n then wt p 0 u n * (wt p' (p' - 1) u' n * γ n) else 0)| ≤
      4 * (p + p') * ∑ z ∈ range M, |γ z| := by
  rw [← sum_filter, range_eq_Ico]
  obtain ⟨a, b, hab, he⟩ := convex_filter_Ico P hPc 0 N
  rw [he]
  rcases hcz with hc | hc | hz
  · exact ico_bound p p' u u' hQ γ M hM hγ (Or.inl hc) a b hab
  · exact ico_bound p p' u u' hQ γ M hM hγ (Or.inr hc) a b hab
  · rw [sum_eq_zero (fun n _ => hz n), abs_zero]
    exact mul_nonneg (by positivity) (sum_nonneg (fun _ _ => abs_nonneg _))

/-- A term on `𝒬₀`, from below. -/
theorem term_lower0 (p p' u u' : ℕ) (hQ : QSide p p' u u') (γ : ℕ → ℝ) (M : ℕ) (hM : 0 < M)
    (hγ : ∀ n, γ (n + M) = γ n) (hγ0 : ∀ n, 0 ≤ γ n) (P : ℕ → Prop) [DecidablePred P]
    (hPc : ∀ x y z, x ≤ y → y ≤ z → P x → P z → P y)
    (hcz : Nat.Coprime p M ∨ Nat.Coprime p' M ∨ ∀ n, γ n ≠ 0 → 0 ≤ wt p 0 u n * wt p' (p' - 1) u' n) (N : ℕ) :
    -(4 * (p + p') * ∑ z ∈ range M, |γ z|) ≤
      ∑ n ∈ range N, (if P n then wt p 0 u n * (wt p' (p' - 1) u' n * γ n) else 0) := by
  rcases hcz with hc | hc | hz
  · exact neg_le_of_abs_le (term_abs0 p p' u u' hQ γ M hM hγ P hPc (Or.inl hc) N)
  · exact neg_le_of_abs_le (term_abs0 p p' u u' hQ γ M hM hγ P hPc (Or.inr (Or.inl hc)) N)
  · have h0 : 0 ≤ ∑ n ∈ range N, (if P n then wt p 0 u n * (wt p' (p' - 1) u' n * γ n) else 0) := by
      refine sum_nonneg (fun n _ => ?_)
      split_ifs
      · by_cases hg : γ n = 0
        · rw [hg]; simp
        · rw [← mul_assoc]; exact mul_nonneg (hz n hg) (hγ0 n)
      · exact le_refl _
    have : 0 ≤ 4 * (p + p') * ∑ z ∈ range M, |γ z| :=
      mul_nonneg (by positivity) (sum_nonneg (fun _ _ => abs_nonneg _))
    linarith

lemma cop54 (p : ℕ) (hp : p.Prime) (hb : 3 < p) : Nat.Coprime p 54 := by
  have h2 : Nat.Coprime p 2 := (Nat.coprime_primes hp Nat.prime_two).2 (by omega)
  have h3 : Nat.Coprime p 3 := (Nat.coprime_primes hp Nat.prime_three).2 (by omega)
  have : (54 : ℕ) = 2 * (3 * (3 * 3)) := by norm_num
  rw [this]
  exact Nat.Coprime.mul_right h2 (Nat.Coprime.mul_right h3 (Nat.Coprime.mul_right h3 h3))

/-- Either the period `k · lcm(a, b)` is prime to `q`, or `q` divides `a` or `b`. -/
lemma cop_or_dvd (q k a b : ℕ) (hq : q.Prime) (hk : Nat.Coprime q k) :
    Nat.Coprime q (k * Nat.lcm a b) ∨ q ∣ a ∨ q ∣ b := by
  by_cases hd : q ∣ a ∨ q ∣ b
  · right; exact hd
  · left
    push_neg at hd
    have h1 := (Nat.Prime.coprime_iff_not_dvd hq).2 hd.1
    have h2 := (Nat.Prime.coprime_iff_not_dvd hq).2 hd.2
    exact Nat.Coprime.mul_right hk (Nat.Coprime.coprime_dvd_right (Nat.lcm_dvd_mul a b) (Nat.Coprime.mul_right h1 h2))

/-! ### One form on `𝒬₀` -/

theorem part1_same0 (p p' u u' : ℕ) (hQ : QSide p p' u u') (i : Fin 5) (S S' : ℕ) (hS : 1 ≤ S) (hS' : 1 ≤ S')
    (N : ℕ) : |∑ n ∈ range N, G1 p p' 0 u (p' - 1) u' i i S S' n| ≤ 4 * (p + p') * 2 := by
  unfold G1
  have hL : 0 < 1 * Nat.lcm S S' := by rw [one_mul]; exact Nat.lcm_pos hS hS'
  have hper : ∀ n, (if S ∣ lf i (n + 1 * Nat.lcm S S') ∧ S' ∣ lf i (n + 1 * Nat.lcm S S') then (1 : ℝ) else 0) =
      (if S ∣ lf i n ∧ S' ∣ lf i n then (1 : ℝ) else 0) := by
    intro n
    exact if_congr (and_congr (dvd_shift i S n _ (by rw [one_mul]; exact Nat.dvd_lcm_left S S'))
      (dvd_shift i S' n _ (by rw [one_mul]; exact Nat.dvd_lcm_right S S'))) rfl rfl
  have hcz : Nat.Coprime p (1 * Nat.lcm S S') ∨ Nat.Coprime p' (1 * Nat.lcm S S') ∨
      ∀ n, wt p 0 u n * (wt p' (p' - 1) u' n * (if S ∣ lf i n ∧ S' ∣ lf i n then (1 : ℝ) else 0)) = 0 := by
    rcases cop_or_dvd p 1 S S' hQ.prime (Nat.coprime_one_right p) with h | hp
    · exact Or.inl h
    rcases cop_or_dvd p' 1 S S' hQ.prime' (Nat.coprime_one_right p') with h | hp'
    · exact Or.inr (Or.inl h)
    right; right
    intro n
    by_cases hg : S ∣ lf i n ∧ S' ∣ lf i n
    · rw [← mul_assoc, weight_zero_same p p' u u' hQ i n
        (by rcases hp with h | h; exact dvd_trans h hg.1; exact dvd_trans h hg.2)
        (by rcases hp' with h | h; exact dvd_trans h hg.1; exact dvd_trans h hg.2), zero_mul]
    · simp [hg]
  have := term_abs0 p p' u u' hQ _ (1 * Nat.lcm S S') hL hper (fun n => 1 ≤ n)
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
  have hp' : (0 : ℝ) ≤ 4 * (p + p') := by positivity
  nlinarith

theorem part2_same0 (p p' u u' : ℕ) (hQ : QSide p p' u u') (i : Fin 5) (K e e' g d c : ℕ)
    (he : 1 ≤ e) (he' : 1 ≤ e') (hd : 1 ≤ d) (N : ℕ) :
    |∑ n ∈ range N, G3 p p' 0 u (p' - 1) u' i K e e' g d c n| ≤ 4 * (p + p') * 108 := by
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
  have hcz : Nat.Coprime p (54 * L) ∨ Nat.Coprime p' (54 * L) ∨
      ∀ n, wt p 0 u n * (wt p' (p' - 1) u' n * (if Gam i i (d * e) (d * e') g c n then (1 : ℝ) else 0)) = 0 := by
    rcases cop_or_dvd p 54 (d * e) (d * e') hQ.prime (cop54 p hQ.prime hQ.big) with h | hp
    · exact Or.inl h
    rcases cop_or_dvd p' 54 (d * e) (d * e') hQ.prime' (cop54 p' hQ.prime' hQ.big') with h | hp'
    · exact Or.inr (Or.inl h)
    right; right
    intro n
    by_cases hg : Gam i i (d * e) (d * e') g c n
    · rw [← mul_assoc, weight_zero_same p p' u u' hQ i n
        (by rcases hp with h | h; exact dvd_trans h hg.1; exact dvd_trans h hg.2.1)
        (by rcases hp' with h | h; exact dvd_trans h hg.1; exact dvd_trans h hg.2.1), zero_mul]
    · simp [hg]
  have := term_abs0 p p' u u' hQ _ (54 * L) hM hper (Pin2 i K e e' g d c) (Pin2_convex i K e e' g d c) hcz N
  refine le_trans this ?_
  rw [abs_boole_sum]
  have hsub : ((range (54 * L)).filter (fun z => Gam i i (d * e) (d * e') g c z)).card ≤
      ((range (54 * L)).filter (fun z => L ∣ lf i z)).card :=
    card_le_card (fun z hz => by
      simp only [mem_filter] at hz ⊢; exact ⟨hz.1, Nat.lcm_dvd hz.2.1 hz.2.2.1⟩)
  have hc := support_same i L 54 hL
  have : (((range (54 * L)).filter (fun z => Gam i i (d * e) (d * e') g c z)).card : ℝ) ≤ 108 := by
    exact_mod_cast (show _ ≤ 108 by omega)
  have hp' : (0 : ℝ) ≤ 4 * (p + p') := by positivity
  nlinarith

/-- **Lemma 8(c) on `𝒬₀`**: one form. -/
theorem lemma8c0 (i : Fin 5) (p p' u u' : ℕ) (hQ : QSide p p' u u') :
    FormulaMixed.Small (mixD (fun n => (Z i i n : ℝ)) p p' 0 u (p' - 1) u') :=
  lemma8c_core i p p' 0 u (p' - 1) u' (4 * (p + p') * 2) (4 * (p + p') * 108) (by positivity) (by positivity)
    (fun N S S' hS hS' => part1_same0 p p' u u' hQ i S S' hS hS' N)
    (fun N K e e' g d c he he' hd => part2_same0 p p' u u' hQ i K e e' g d c he he' hd N)

end DodAngles.Lemma8Base
