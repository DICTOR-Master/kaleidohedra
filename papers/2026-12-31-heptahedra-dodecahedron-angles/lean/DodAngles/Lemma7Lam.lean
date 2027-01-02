import Mathlib
import DodAngles.Lemma7iiB

/-!
# Lemma 7(ii) assembled: `N(S, S′) = Σ_g S·Λ(gS′/S)·δ_g + O(1)` for the maps `A`, `B`

`ΛA(x) = min(max(0, (x − 3)/5), max(0, 6 − x))`, `ΛB(x) = min(max(0, x − 5), max(0, 6 − x))`: the section functions
of the window polygons, 1-Lipschitz (`LamA_lip`, `LamB_lip`). The window length on a golden line is `S·Λ(T/S)` up
to 3 (`mA_approx`, `mB_approx`), and `N(S, S′)` splits by the content `g ∣ det M` (`NA_split`, `NB_split`).
With `Lemma7ii.NAg_approx`, `Lemma7iiB.NBg_approx`:

* `NA_approx`: `|N_A(S, S′) − Σ_{g ∈ {1,3,9}} S·ΛA(gS′/S)·δ_A(S, gS′, g)| ≤ 333`,
* `NB_approx`: `|N_B(S, S′) − Σ_{g ∣ 18} S·ΛB(gS′/S)·δ_B(S, gS′, g)| ≤ 234`,

when every prime dividing both `S` and `S′` is 2 or 3; `δ` depends on `S, gS′` only through residues (mod 54 for
`A`, mod 18 for `B`). This is the paper's Lemma 7(ii) for the two golden maps, with explicit constants.

With Claude (Anthropic).
-/

open Finset

namespace DodAngles.Lemma7Lam

open DodAngles.Lemma7 DodAngles.PerCount DodAngles.Lemma7ii DodAngles.Lemma7iiB

/-- The section function of the window of `A`. -/
noncomputable def LamA (x : ℝ) : ℝ := min (max 0 ((x - 3) / 5)) (max 0 (6 - x))
/-- The section function of the window of `B`. -/
noncomputable def LamB (x : ℝ) : ℝ := min (max 0 (x - 5)) (max 0 (6 - x))

lemma max0_lip (a b : ℝ) : |max 0 a - max 0 b| ≤ |a - b| := by
  have := abs_max_sub_max_le_abs a b 0
  rwa [max_comm a 0, max_comm b 0] at this

theorem LamA_lip (x y : ℝ) : |LamA x - LamA y| ≤ |x - y| := by
  unfold LamA
  refine le_trans (abs_min_sub_min_le_max _ _ _ _) (max_le ?_ ?_)
  · refine le_trans (max0_lip _ _) ?_
    rw [show (x - 3) / 5 - (y - 3) / 5 = (x - y) / 5 by ring, abs_div]
    have := abs_nonneg (x - y); norm_num; linarith
  · refine le_trans (max0_lip _ _) ?_
    rw [show 6 - x - (6 - y) = -(x - y) by ring, abs_neg]

theorem LamB_lip (x y : ℝ) : |LamB x - LamB y| ≤ |x - y| := by
  unfold LamB
  refine le_trans (abs_min_sub_min_le_max _ _ _ _) (max_le ?_ ?_)
  · refine le_trans (max0_lip _ _) ?_
    rw [show x - 5 - (y - 5) = x - y by ring]
  · refine le_trans (max0_lip _ _) ?_
    rw [show 6 - x - (6 - y) = -(x - y) by ring, abs_neg]

lemma S_LamA (S T : ℕ) (hS : 0 < S) :
    (S : ℝ) * LamA ((T : ℝ) / S) = min (max 0 (((T : ℝ) - 3 * S) / 5)) (max 0 (6 * S - T)) := by
  have hS' : (0 : ℝ) < S := by exact_mod_cast hS
  unfold LamA
  rw [mul_min_of_nonneg _ _ hS'.le, mul_max_of_nonneg _ _ hS'.le, mul_max_of_nonneg _ _ hS'.le, mul_zero]
  congr 2
  · field_simp
  · field_simp

lemma S_LamB (S T : ℕ) (hS : 0 < S) :
    (S : ℝ) * LamB ((T : ℝ) / S) = min (max 0 ((T : ℝ) - 5 * S)) (max 0 (6 * S - T)) := by
  have hS' : (0 : ℝ) < S := by exact_mod_cast hS
  unfold LamB
  rw [mul_min_of_nonneg _ _ hS'.le, mul_max_of_nonneg _ _ hS'.le, mul_max_of_nonneg _ _ hS'.le, mul_zero]
  congr 2
  · field_simp
  · field_simp

/-- **The window of `A` on a golden line has length `S·ΛA(T/S)` up to 3.** -/
theorem mA_approx (S T : ℕ) :
    |(mA S (T - 3 * S) : ℝ) - min (max 0 (((T : ℝ) - 3 * S) / 5)) (max 0 (6 * S - T))| ≤ 3 := by
  unfold mA
  rcases lt_or_ge T (3 * S) with h | h
  · have h0 : min ((T - 3 * S - 1) / 5) (3 * S - 3 - (T - 3 * S)) = 0 := by omega
    have hT : (T : ℝ) < 3 * S := by exact_mod_cast h
    rw [h0, max_eq_left (by linarith : ((T : ℝ) - 3 * S) / 5 ≤ 0), min_eq_left (le_max_left _ _)]
    simp
  · rw [Nat.cast_min]
    refine le_trans (abs_min_sub_min_le_max _ _ _ _) (max_le ?_ ?_)
    · set q := (T - 3 * S - 1) / 5
      have hq1 : 5 * q + 3 * S ≤ T := by omega
      have hq2 : T ≤ 5 * q + 5 + 3 * S := by omega
      have hq1' : (5 * q + 3 * S : ℝ) ≤ T := by exact_mod_cast hq1
      have hq2' : (T : ℝ) ≤ 5 * q + 5 + 3 * S := by exact_mod_cast hq2
      rw [max_eq_right (by linarith : (0 : ℝ) ≤ ((T : ℝ) - 3 * S) / 5), abs_le]
      constructor <;> linarith
    · rcases le_or_gt (T + 3) (6 * S) with h2 | h2
      · have e : (3 * S - 3 - (T - 3 * S)) + 3 + T = 6 * S := by omega
        have e' : ((3 * S - 3 - (T - 3 * S) : ℕ) : ℝ) + 3 + T = 6 * S := by exact_mod_cast e
        have h2' : (T : ℝ) + 3 ≤ 6 * S := by exact_mod_cast h2
        rw [max_eq_right (by linarith : (0 : ℝ) ≤ 6 * S - T), abs_le]
        constructor <;> linarith
      · have e : 3 * S - 3 - (T - 3 * S) = 0 := by omega
        have h2' : (6 * S : ℝ) < T + 3 := by exact_mod_cast h2
        rw [e, Nat.cast_zero, zero_sub, abs_neg, abs_of_nonneg (le_max_left _ _)]
        exact max_le (by norm_num) (by linarith)

/-- **The window of `B` on a golden line has length `S·ΛB(T/S)` up to 1.** -/
theorem mB_approx (S T : ℕ) :
    |(mB S (T - 5 * S) : ℝ) - min (max 0 ((T : ℝ) - 5 * S)) (max 0 (6 * S - T))| ≤ 1 := by
  unfold mB
  rcases lt_or_ge T (5 * S) with h | h
  · have h0 : min (T - 5 * S - 1) (S - (T - 5 * S) - 1) = 0 := by omega
    have hT : (T : ℝ) < 5 * S := by exact_mod_cast h
    rw [h0, max_eq_left (by linarith : (T : ℝ) - 5 * S ≤ 0), min_eq_left (le_max_left _ _)]
    simp
  · rw [Nat.cast_min]
    refine le_trans (abs_min_sub_min_le_max _ _ _ _) (max_le ?_ ?_)
    · rcases Nat.eq_zero_or_pos (T - 5 * S) with h1 | h1
      · have e : T = 5 * S := by omega
        have e' : (T : ℝ) = 5 * S := by exact_mod_cast e
        rw [h1]; simp [e']
      · have e : (T - 5 * S - 1) + 1 + 5 * S = T := by omega
        have e' : ((T - 5 * S - 1 : ℕ) : ℝ) + 1 + 5 * S = T := by exact_mod_cast e
        rw [max_eq_right (by linarith : (0 : ℝ) ≤ T - 5 * S), abs_le]
        constructor <;> linarith
    · rcases le_or_gt (T + 1) (6 * S) with h2 | h2
      · have e : (S - (T - 5 * S) - 1) + 1 + T = 6 * S := by omega
        have e' : ((S - (T - 5 * S) - 1 : ℕ) : ℝ) + 1 + T = 6 * S := by exact_mod_cast e
        have h2' : (T : ℝ) + 1 ≤ 6 * S := by exact_mod_cast h2
        rw [max_eq_right (by linarith : (0 : ℝ) ≤ 6 * S - T), abs_le]
        constructor <;> linarith
      · have e : S - (T - 5 * S) - 1 = 0 := by omega
        have h2' : (6 * S : ℝ) < T + 1 := by exact_mod_cast h2
        rw [e, Nat.cast_zero, zero_sub, abs_neg, abs_of_nonneg (le_max_left _ _)]
        exact max_le (by norm_num) (by linarith)

/-! ### Splitting by the content -/

theorem NA_split (S S' : ℕ) : NA S S' = ∑ g ∈ Nat.divisors 9, NAg S (g * S') g := by
  unfold NA NAg
  rw [card_eq_sum_card_fiberwise (f := fun t => cont (entA t)) (t := Nat.divisors 9)]
  · refine sum_congr rfl (fun g _ => ?_)
    rw [filter_filter]
    congr 1
    refine filter_congr (fun t _ => ?_)
    constructor
    · rintro ⟨h1, h2⟩; exact ⟨h2 ▸ h1, h2⟩
    · rintro ⟨h1, h2⟩; exact ⟨h2 ▸ h1, h2⟩
  · intro t ht
    simp only [coe_filter, Set.mem_setOf_eq, mem_coe] at ht ⊢
    exact Nat.mem_divisors.2 ⟨contA_dvd ht.1, by norm_num⟩

theorem NB_split (S S' : ℕ) : NB S S' = ∑ g ∈ Nat.divisors 18, NBg S (g * S') g := by
  unfold NB NBg
  rw [card_eq_sum_card_fiberwise (f := fun t => cont (entB t)) (t := Nat.divisors 18)]
  · refine sum_congr rfl (fun g _ => ?_)
    rw [filter_filter]
    congr 1
    refine filter_congr (fun t _ => ?_)
    constructor
    · rintro ⟨h1, h2⟩; exact ⟨h2 ▸ h1, h2⟩
    · rintro ⟨h1, h2⟩; exact ⟨h2 ▸ h1, h2⟩
  · intro t ht
    simp only [coe_filter, Set.mem_setOf_eq, mem_coe] at ht ⊢
    exact Nat.mem_divisors.2 ⟨contB_dvd ht.1, by norm_num⟩

/-! ### Lemma 7(ii) -/

/-- The density for `A`. -/
noncomputable def dA (S T g : ℕ) : ℝ := (cnt (fun c => Q (S % 54) ((T - 3 * S) % 54) g (c + 1)) 54 : ℝ) / 54
/-- The density for `B`. -/
noncomputable def dB (S T g : ℕ) : ℝ := (cnt (fun c => QB (S % 18) ((T - 5 * S) % 18) g (c + 1)) 18 : ℝ) / 18

lemma dA_mem (S T g : ℕ) : 0 ≤ dA S T g ∧ dA S T g ≤ 1 := by
  unfold dA
  have := cnt_le (fun c => Q (S % 54) ((T - 3 * S) % 54) g (c + 1)) 54
  generalize cnt (fun c => Q (S % 54) ((T - 3 * S) % 54) g (c + 1)) 54 = k at this ⊢
  have h : (k : ℝ) ≤ 54 := by exact_mod_cast this
  constructor
  · positivity
  · rw [div_le_one (by norm_num)]; exact h

lemma dB_mem (S T g : ℕ) : 0 ≤ dB S T g ∧ dB S T g ≤ 1 := by
  unfold dB
  have := cnt_le (fun c => QB (S % 18) ((T - 5 * S) % 18) g (c + 1)) 18
  generalize cnt (fun c => QB (S % 18) ((T - 5 * S) % 18) g (c + 1)) 18 = k at this ⊢
  have h : (k : ℝ) ≤ 18 := by exact_mod_cast this
  constructor
  · positivity
  · rw [div_le_one (by norm_num)]; exact h

lemma common_primes (S S' g : ℕ) (hg : g ∣ 18) (hST : ∀ p, p.Prime → p ∣ S → p ∣ S' → p = 2 ∨ p = 3) :
    ∀ p, p.Prime → p ∣ S → p ∣ g * S' → p = 2 ∨ p = 3 := by
  intro p hp h1 h2
  rcases (Nat.Prime.dvd_mul hp).1 h2 with h | h
  · have h18 := dvd_trans h hg
    have : p ∣ 2 * 3 ^ 2 := by norm_num; exact h18
    rcases (Nat.Prime.dvd_mul hp).1 this with h' | h'
    · left; exact (Nat.prime_dvd_prime_iff_eq hp Nat.prime_two).1 h'
    · right; exact (Nat.prime_dvd_prime_iff_eq hp Nat.prime_three).1 (hp.dvd_of_dvd_pow h')
  · exact hST p hp h1 h

lemma term_approx (N m d L : ℝ) (E F : ℝ) (hN : |N - m * d| ≤ E) (hm : |m - L| ≤ F) (hd : 0 ≤ d ∧ d ≤ 1) :
    |N - L * d| ≤ E + F := by
  have : |m * d - L * d| ≤ F := by
    rw [← sub_mul, abs_mul, abs_of_nonneg hd.1]
    calc |m - L| * d ≤ F * 1 := mul_le_mul hm hd.2 hd.1 (le_trans (abs_nonneg _) hm)
      _ = F := mul_one F
  calc |N - L * d| = |(N - m * d) + (m * d - L * d)| := by ring_nf
    _ ≤ |N - m * d| + |m * d - L * d| := abs_add_le _ _
    _ ≤ E + F := add_le_add hN this

/-- **Lemma 7(ii) for `A`.** -/
theorem NA_approx (S S' : ℕ) (hS : 0 < S) (hST : ∀ p, p.Prime → p ∣ S → p ∣ S' → p = 2 ∨ p = 3) :
    |(NA S S' : ℝ) - ∑ g ∈ Nat.divisors 9, (S : ℝ) * LamA ((g * S' : ℕ) / S) * dA S (g * S') g| ≤ 333 := by
  rw [NA_split]; push_cast
  rw [← sum_sub_distrib]
  refine le_trans (abs_sum_le_sum_abs _ _) ?_
  have hb : ∀ g ∈ Nat.divisors 9, |(NAg S (g * S') g : ℝ) - (S : ℝ) * LamA (((g : ℝ) * S') / S) *
      dA S (g * S') g| ≤ 111 := by
    intro g hg
    have hg18 : g ∣ 18 := dvd_trans (Nat.dvd_of_mem_divisors hg) (by norm_num)
    have h1 := NAg_approx S (g * S') g (common_primes S S' g hg18 hST)
    have h2 := mA_approx S (g * S')
    rw [← S_LamA S (g * S') hS] at h2
    push_cast at h1 h2
    have := term_approx _ _ (dA S (g * S') g) _ 108 3 (by unfold dA; push_cast; rw [mul_div_assoc] at h1; exact h1)
      h2 (dA_mem S (g * S') g)
    norm_num at this ⊢; linarith
  calc ∑ g ∈ Nat.divisors 9, |(NAg S (g * S') g : ℝ) - (S : ℝ) * LamA (((g : ℝ) * S') / S) * dA S (g * S') g|
      ≤ ∑ _g ∈ Nat.divisors 9, (111 : ℝ) := sum_le_sum hb
    _ = 333 := by rw [sum_const, show (Nat.divisors 9).card = 3 by decide]; norm_num

/-- **Lemma 7(ii) for `B`.** -/
theorem NB_approx (S S' : ℕ) (hS : 0 < S) (hST : ∀ p, p.Prime → p ∣ S → p ∣ S' → p = 2 ∨ p = 3) :
    |(NB S S' : ℝ) - ∑ g ∈ Nat.divisors 18, (S : ℝ) * LamB ((g * S' : ℕ) / S) * dB S (g * S') g| ≤ 234 := by
  rw [NB_split]; push_cast
  rw [← sum_sub_distrib]
  refine le_trans (abs_sum_le_sum_abs _ _) ?_
  have hb : ∀ g ∈ Nat.divisors 18, |(NBg S (g * S') g : ℝ) - (S : ℝ) * LamB (((g : ℝ) * S') / S) *
      dB S (g * S') g| ≤ 39 := by
    intro g hg
    have h1 := NBg_approx S (g * S') g (common_primes S S' g (Nat.dvd_of_mem_divisors hg) hST)
    have h2 := mB_approx S (g * S')
    rw [← S_LamB S (g * S') hS] at h2
    push_cast at h1 h2
    have := term_approx _ _ (dB S (g * S') g) _ 36 1 (by unfold dB; push_cast; rw [mul_div_assoc] at h1; exact h1)
      h2 (dB_mem S (g * S') g)
    norm_num at this ⊢; linarith
  calc ∑ g ∈ Nat.divisors 18, |(NBg S (g * S') g : ℝ) - (S : ℝ) * LamB (((g : ℝ) * S') / S) * dB S (g * S') g|
      ≤ ∑ _g ∈ Nat.divisors 18, (39 : ℝ) := sum_le_sum hb
    _ = 234 := by rw [sum_const, show (Nat.divisors 18).card = 6 by decide]; norm_num

end DodAngles.Lemma7Lam
