import Mathlib
import DodAngles.Lemma7iii
import DodAngles.Lemma7iiB

/-!
# Lemma 7(iii) for the map `B`

As `Lemma7iii` for `A`: `EB(S, T, g)` (window triples, primitive or not, with partner sum `5a + 6b + 5c = T`,
`g18(Bt) = g`, neither 2 nor 3 dividing all entries) has `CB(S, T, g)` elements, a count of `c` on `[1, mB]` under
the condition `QB` of period 18, so `CB = mB·δ ± 36` with no hypothesis (`CB_approx`); and
`N_B(S, T, g) = Σ_{d ∣ gcd(S, T), gcd(d, 6) = 1} μ(d) · CB(S/d, T/d, g)` (`NBg_moebius`).

With Claude (Anthropic).
-/

open Finset ArithmeticFunction
open scoped ArithmeticFunction.Moebius

namespace DodAngles.Lemma7iiiB

open DodAngles.Lemma7 DodAngles.PerCount DodAngles.Lemma7ii DodAngles.Lemma7iiB DodAngles.Lemma7iii

/-- The set `EB(S, T, g)`. -/
def EB (S T g : ℕ) : Finset (ℕ × ℕ × ℕ) :=
  (winN S).filter (fun t => levB t = T ∧ g18 (eBZ (cz t)) = g ∧ ¬ all3 2 (cz t) ∧ ¬ all3 3 (cz t))

/-- The count without primitivity. -/
def CB (S T g : ℕ) : ℕ := ((Icc 1 (mB S (T - 5 * S))).filter (QB S (T - 5 * S) g)).card

/-- `N_A` as the primitive part of `E`. -/
lemma NBg_EB (S T g : ℕ) : NBg S T g = ((EB S T g).filter (fun t => gt t = 1)).card := by
  unfold NBg EB
  rw [filter_filter]
  congr 1
  ext t
  simp only [mem_filter]
  constructor
  · rintro ⟨hw, hl, hg⟩
    obtain ⟨hs, h1, h3, hcb, hp⟩ := mem_win.1 hw
    have hp' : gt t = 1 := hp
    refine ⟨mem_winN.2 ⟨hs, h1, h3, hcb⟩, ⟨hl, ?_, prim_not t hp'⟩, hp'⟩
    rw [← hg, cont_eq_g18 _ (contB_dvd hw)]; rfl
  · rintro ⟨hw, ⟨hl, hg, -⟩, hp⟩
    obtain ⟨hs, h1, h3, hcb⟩ := mem_winN.1 hw
    have hw' : t ∈ win S := mem_win.2 ⟨hs, h1, h3, hcb, hp⟩
    refine ⟨hw', hl, ?_⟩
    rw [cont_eq_g18 _ (contB_dvd hw'), ← hg]; rfl

/-- `E` is the count of `c` on the interval. -/
theorem EB_card (S T g : ℕ) : (EB S T g).card = CB S T g := by
  unfold EB CB
  set R := T - 5 * S with hR
  refine card_nbij' (fun t => t.2.2) (fun c => (S - R - c, R, c)) ?_ ?_ ?_ ?_
  · intro t ht
    simp only [coe_filter, Set.mem_setOf_eq] at ht ⊢
    obtain ⟨hw, hl, hg, h2, h3⟩ := ht
    obtain ⟨hs, h1, hc1, hcb⟩ := mem_winN.1 hw
    obtain ⟨a, b, c⟩ := t
    simp only [cz] at hs h1 hc1 hcb hl hg h2 h3 ⊢
    unfold levB at hl; simp only at hl
    have hR' : b = R := by omega
    refine ⟨?_, ?_⟩
    · simp only [mem_Icc, mB]; omega
    · refine ⟨?_, ?_, ?_⟩ <;> rw [tB_eq S R a b c hs hR'] <;> assumption
  · intro c hc
    simp only [coe_filter, Set.mem_setOf_eq, mem_Icc, mB] at hc ⊢
    obtain ⟨⟨hc1, hcm⟩, hqg, hq2, hq3⟩ := hc
    set a := S - R - c with ha
    have hs : a + R + c = S := by omega
    have hT : 5 * a + 6 * R + 5 * c = T := by omega
    rw [tB_eq S R a R c hs rfl] at hqg hq2 hq3
    exact ⟨mem_winN.2 ⟨hs, by dsimp only; omega, hc1, by dsimp only; omega⟩, hT, hqg, hq2, hq3⟩
  · intro t ht
    simp only [coe_filter, Set.mem_setOf_eq] at ht
    obtain ⟨hw, hl, -⟩ := ht
    obtain ⟨hs, -, -, -⟩ := mem_winN.1 hw
    obtain ⟨a, b, c⟩ := t
    simp only at hs hl ⊢
    unfold levB at hl; simp only at hl
    simp only [Prod.mk.injEq]
    refine ⟨?_, ?_, trivial⟩ <;> omega
  · intro c _
    rfl

/-- **`CA = mA · δ ± 108`, with no hypothesis on `S, T`.** -/
theorem CB_approx (S T g : ℕ) :
    |(CB S T g : ℝ) - (mB S (T - 5 * S) : ℝ) *
      (cnt (fun c => QB (S % 18) ((T - 5 * S) % 18) g (c + 1)) 18 : ℝ) / 18| ≤ 36 := by
  unfold CB
  rw [card_Icc_filter]
  have hfun : (fun c => QB S (T - 5 * S) g (c + 1)) = (fun c => QB (S % 18) ((T - 5 * S) % 18) g (c + 1)) :=
    funext fun c => propext (QB_mod _ _ _ _)
  simp only [hfun]
  have := cnt_approx (fun c => QB (S % 18) ((T - 5 * S) % 18) g (c + 1)) 18 (by norm_num)
    (fun i => by simp only [show i + 18 + 1 = (i + 1) + 18 by ring]; exact QB_per _ _ _ _) (mB S (T - 5 * S))
  push_cast at this ⊢
  linarith

/-! ### Scaling by `d` prime to 6 -/

lemma eBZ_sm (d : ℕ) (t : ℕ × ℕ × ℕ) :
    eBZ (cz (sm d t)) = ((d : ℤ) * (eBZ (cz t)).1, (d : ℤ) * (eBZ (cz t)).2.1, (d : ℤ) * (eBZ (cz t)).2.2) := by
  simp only [eBZ, cz, sm, Prod.mk.injEq]; push_cast
  refine ⟨by ring, by ring, by ring⟩

lemma g18_sm (d : ℕ) (hd : Nat.Coprime d 6) (t : ℕ × ℕ × ℕ) : g18 (eBZ (cz (sm d t))) = g18 (eBZ (cz t)) := by
  obtain ⟨h2, h3, h9⟩ := cop_of d hd
  have h6 : Nat.Coprime 6 d := hd.symm
  have h18 : Nat.Coprime 18 d := by
    rw [show (18 : ℕ) = 2 * 9 by rfl]; exact Nat.coprime_mul_iff_left.2 ⟨h2, h9⟩
  unfold g18
  rw [eBZ_sm]
  have e18 := all3_sm 18 d h18 (eBZ (cz t)); have e9 := all3_sm 9 d h9 (eBZ (cz t))
  have e6 := all3_sm 6 d h6 (eBZ (cz t)); have e3 := all3_sm 3 d h3 (eBZ (cz t))
  have e2 := all3_sm 2 d h2 (eBZ (cz t))
  push_cast at e18 e9 e6 e3 e2
  rw [if_congr e18 rfl (if_congr e9 rfl (if_congr e6 rfl (if_congr e3 rfl (if_congr e2 rfl rfl))))]

/-- **Scaling**: for `d ∣ gcd(S, T)` prime to 6, the triples of `E(S, T, g)` divisible by `d` are `d · E(S/d, T/d, g)`. -/
theorem scale_cardB (S T g d : ℕ) (hd : Nat.Coprime d 6) (hdS : d ∣ S) (hdT : d ∣ T) (hd0 : 0 < d) :
    ((EB S T g).filter (fun t => d ∣ gt t)).card = (EB (S / d) (T / d) g).card := by
  obtain ⟨S', rfl⟩ := hdS; obtain ⟨T', rfl⟩ := hdT
  rw [Nat.mul_div_cancel_left _ hd0, Nat.mul_div_cancel_left _ hd0]
  refine card_nbij' (fun t => (t.1 / d, t.2.1 / d, t.2.2 / d)) (sm d) ?_ ?_ ?_ ?_
  · intro t ht
    simp only [EB, coe_filter, mem_filter, Set.mem_setOf_eq] at ht ⊢
    obtain ⟨⟨hw, hl, hg, h2, h3⟩, hdg⟩ := ht
    obtain ⟨hs, h1, hc1, hcb⟩ := mem_winN.1 hw
    obtain ⟨a, b, c⟩ := t
    simp only [gt] at hdg hs h1 hc1 hcb
    have da : d ∣ a := dvd_trans hdg (Nat.gcd_dvd_left _ _)
    have db : d ∣ b := dvd_trans hdg (dvd_trans (Nat.gcd_dvd_right _ _) (Nat.gcd_dvd_left _ _))
    have dc : d ∣ c := dvd_trans hdg (dvd_trans (Nat.gcd_dvd_right _ _) (Nat.gcd_dvd_right _ _))
    obtain ⟨a', rfl⟩ := da; obtain ⟨b', rfl⟩ := db; obtain ⟨c', rfl⟩ := dc
    simp only [Nat.mul_div_cancel_left _ hd0]
    have hsm : ((d * a', d * b', d * c') : ℕ × ℕ × ℕ) = sm d (a', b', c') := rfl
    rw [hsm] at hg h2 h3
    rw [g18_sm d hd] at hg
    rw [(cond_sm d hd _).1] at h2; rw [(cond_sm d hd _).2] at h3
    unfold levB at hl; simp only at hl
    refine ⟨mem_winN.2 ⟨?_, ?_, ?_, ?_⟩, ?_, hg, h2, h3⟩
    · apply Nat.eq_of_mul_eq_mul_left hd0; simp only; rw [← hs]; ring
    · simp only; by_contra h0; push_neg at h0; interval_cases a'; simp at h1
    · simp only; by_contra h0; push_neg at h0; interval_cases c'; simp at hc1
    · simp only; exact Nat.lt_of_mul_lt_mul_left hcb
    · unfold levB; simp only; apply Nat.eq_of_mul_eq_mul_left hd0; rw [← hl]; ring
  · intro t ht
    simp only [EB, coe_filter, mem_filter, Set.mem_setOf_eq] at ht ⊢
    obtain ⟨hw, hl, hg, h2, h3⟩ := ht
    obtain ⟨hs, h1, hc1, hcb⟩ := mem_winN.1 hw
    refine ⟨⟨mem_winN.2 ⟨?_, ?_, ?_, ?_⟩, ?_, ?_, ?_, ?_⟩, ?_⟩
    · simp only [sm]; rw [← hs]; ring
    · simp only [sm]; exact Nat.one_le_iff_ne_zero.2 (mul_ne_zero hd0.ne' (by omega))
    · simp only [sm]; exact Nat.one_le_iff_ne_zero.2 (mul_ne_zero hd0.ne' (by omega))
    · simp only [sm]; exact Nat.mul_lt_mul_of_pos_left hcb hd0
    · unfold levB at hl ⊢; simp only [sm]; rw [← hl]; ring
    · rw [g18_sm d hd]; exact hg
    · rw [(cond_sm d hd _).1]; exact h2
    · rw [(cond_sm d hd _).2]; exact h3
    · simp only [gt, sm]
      exact Nat.dvd_gcd (dvd_mul_right _ _) (Nat.dvd_gcd (dvd_mul_right _ _) (dvd_mul_right _ _))
  · intro t ht
    simp only [coe_filter, Set.mem_setOf_eq] at ht
    obtain ⟨-, hdg⟩ := ht
    obtain ⟨a, b, c⟩ := t
    simp only [gt] at hdg
    have da : d ∣ a := dvd_trans hdg (Nat.gcd_dvd_left _ _)
    have db : d ∣ b := dvd_trans hdg (dvd_trans (Nat.gcd_dvd_right _ _) (Nat.gcd_dvd_left _ _))
    have dc : d ∣ c := dvd_trans hdg (dvd_trans (Nat.gcd_dvd_right _ _) (Nat.gcd_dvd_right _ _))
    simp only [sm, Nat.mul_div_cancel' da, Nat.mul_div_cancel' db, Nat.mul_div_cancel' dc]
  · intro t _
    simp only [sm, Nat.mul_div_cancel_left _ hd0]

/-- The terms with `2 ∣ d` or `3 ∣ d` vanish. -/
lemma vanishB (S T g d : ℕ) (hd : ¬ Nat.Coprime d 6) : ((EB S T g).filter (fun t => d ∣ gt t)).card = 0 := by
  rw [card_eq_zero, filter_eq_empty_iff]
  intro t ht hdg
  simp only [EB, mem_filter] at ht
  obtain ⟨-, -, -, h2, h3⟩ := ht
  have hp : 2 ∣ d ∨ 3 ∣ d := by
    by_contra hn; push_neg at hn
    apply hd
    rw [show (6 : ℕ) = 2 * 3 by rfl]
    exact Nat.Coprime.mul_right ((Nat.Prime.coprime_iff_not_dvd Nat.prime_two).2 hn.1).symm
      ((Nat.Prime.coprime_iff_not_dvd Nat.prime_three).2 hn.2).symm
  obtain ⟨a, b, c⟩ := t
  simp only [gt] at hdg
  have da : d ∣ a := dvd_trans hdg (Nat.gcd_dvd_left _ _)
  have db : d ∣ b := dvd_trans hdg (dvd_trans (Nat.gcd_dvd_right _ _) (Nat.gcd_dvd_left _ _))
  have dc : d ∣ c := dvd_trans hdg (dvd_trans (Nat.gcd_dvd_right _ _) (Nat.gcd_dvd_right _ _))
  simp only [all3, cz] at h2 h3
  rcases hp with hp | hp
  · exact h2 ⟨by exact_mod_cast dvd_trans hp da, by exact_mod_cast dvd_trans hp db, by exact_mod_cast dvd_trans hp dc⟩
  · exact h3 ⟨by exact_mod_cast dvd_trans hp da, by exact_mod_cast dvd_trans hp db, by exact_mod_cast dvd_trans hp dc⟩

/-- **Lemma 7(iii) for `B`.** -/
theorem NBg_moebius (S T g : ℕ) (hS : 0 < S) :
    (NBg S T g : ℤ) = ∑ d ∈ (Nat.gcd S T).divisors,
      if Nat.Coprime d 6 then (μ d : ℤ) * (CB (S / d) (T / d) g : ℤ) else 0 := by
  have hG : 0 < Nat.gcd S T := Nat.gcd_pos_of_pos_left _ hS
  rw [NBg_EB, moebius_count (EB S T g) gt (Nat.gcd S T) hG]
  · refine sum_congr rfl (fun d hd => ?_)
    have hdG := Nat.dvd_of_mem_divisors hd
    split_ifs with hc
    · rw [scale_cardB S T g d hc (dvd_trans hdG (Nat.gcd_dvd_left _ _)) (dvd_trans hdG (Nat.gcd_dvd_right _ _))
        (Nat.pos_of_mem_divisors hd), EB_card]
    · rw [vanishB S T g d hc]; simp
  · intro t ht
    simp only [EB, mem_filter] at ht
    obtain ⟨hw, hl, -⟩ := ht
    obtain ⟨hs, h1, -, -⟩ := mem_winN.1 hw
    obtain ⟨a, b, c⟩ := t
    simp only at hs h1
    unfold levB at hl; simp only at hl
    simp only [gt]
    have ga := Nat.gcd_dvd_left a (Nat.gcd b c)
    have gb := dvd_trans (Nat.gcd_dvd_right a (Nat.gcd b c)) (Nat.gcd_dvd_left b c)
    have gc := dvd_trans (Nat.gcd_dvd_right a (Nat.gcd b c)) (Nat.gcd_dvd_right b c)
    refine ⟨Nat.dvd_gcd ?_ ?_, Nat.gcd_pos_of_pos_left _ (by omega)⟩
    · rw [← hs]; exact dvd_add (dvd_add ga gb) gc
    · rw [← hl]
      exact dvd_add (dvd_add (dvd_mul_of_dvd_right ga 5) (dvd_mul_of_dvd_right gb 6)) (dvd_mul_of_dvd_right gc 5)

end DodAngles.Lemma7iiiB
