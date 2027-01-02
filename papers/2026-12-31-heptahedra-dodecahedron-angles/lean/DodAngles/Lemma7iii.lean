import Mathlib
import DodAngles.Lemma7ii

/-!
# Lemma 7(iii) for the map `A`: general levels by a Möbius sum

No condition on `gcd(S, T)`. Let `E(S, T, g)` be the window triples of level `S` and partner sum `T`, primitive or
not, with `g9(At) = g` and neither 2 nor 3 dividing all entries of `t`; its size is `CA(S, T, g)`, a count of `c`
on the interval `[1, mA]` under the periodic condition `Q` (`E_card`), so `CA = mA·δ ± 108` with no hypothesis
(`CA_approx`). Primitivity is removed by Möbius inversion over the divisors `d` of `gcd(S, T)` (`moebius_count`);
the `d` with `2 ∣ d` or `3 ∣ d` give nothing, and for `d` prime to 6, `t = d t′` is a bijection onto
`E(S/d, T/d, g)` (`scale_card`). Result (`NAg_moebius`):

`N_A(S, T, g) = Σ_{d ∣ gcd(S, T), gcd(d, 6) = 1} μ(d) · CA(S/d, T/d, g)`.

With Claude (Anthropic).
-/

open Finset ArithmeticFunction
open scoped ArithmeticFunction.Moebius

namespace DodAngles.Lemma7iii

open DodAngles.Lemma7 DodAngles.PerCount DodAngles.Lemma7ii

/-- `Σ_{d ∣ n} μ(d) = [n = 1]`. -/
lemma sum_moebius (n : ℕ) : ∑ d ∈ n.divisors, (μ d : ℤ) = if n = 1 then 1 else 0 := by
  have h := congrArg (fun f : ArithmeticFunction ℤ => f n) (coe_moebius_mul_coe_zeta (R := ℤ))
  simp only [coe_mul_zeta_apply, one_apply, intCoe_apply] at h
  exact h

/-- **Möbius inversion of a count.** -/
theorem moebius_count {α : Type*} [DecidableEq α] (E : Finset α) (f : α → ℕ) (G : ℕ) (hG : 0 < G)
    (hf : ∀ x ∈ E, f x ∣ G ∧ 0 < f x) :
    ((E.filter (fun x => f x = 1)).card : ℤ) = ∑ d ∈ G.divisors, (μ d : ℤ) * ((E.filter (fun x => d ∣ f x)).card : ℤ) := by
  rw [card_filter]; push_cast
  have h1 : ∀ x ∈ E, (if f x = 1 then (1 : ℤ) else 0) =
      ∑ d ∈ G.divisors, (if d ∣ f x then (μ d : ℤ) else 0) := by
    intro x hx
    rw [← sum_filter]
    have hset : G.divisors.filter (fun d => d ∣ f x) = (f x).divisors := by
      ext d
      simp only [mem_filter, Nat.mem_divisors]
      constructor
      · rintro ⟨⟨-, -⟩, h⟩; exact ⟨h, (hf x hx).2.ne'⟩
      · rintro ⟨h, -⟩; exact ⟨⟨dvd_trans h (hf x hx).1, hG.ne'⟩, h⟩
    rw [hset, sum_moebius]
  rw [sum_congr rfl h1, sum_comm]
  refine sum_congr rfl (fun d _ => ?_)
  rw [← sum_filter, sum_const, nsmul_eq_mul, mul_comm]

/-! ### The sets -/

/-- The window at level `S`, primitive or not. -/
def winN (S : ℕ) : Finset (ℕ × ℕ × ℕ) :=
  (range (S + 1) ×ˢ range (S + 1) ×ˢ range (S + 1)).filter (fun t =>
    t.1 + t.2.1 + t.2.2 = S ∧ 1 ≤ t.1 ∧ 1 ≤ t.2.2 ∧ t.2.2 < t.2.1)

lemma mem_winN {S : ℕ} {t : ℕ × ℕ × ℕ} : t ∈ winN S ↔ t.1 + t.2.1 + t.2.2 = S ∧ 1 ≤ t.1 ∧ 1 ≤ t.2.2 ∧ t.2.2 < t.2.1 := by
  unfold winN
  simp only [mem_filter, mem_product, mem_range]
  constructor
  · exact fun h => h.2
  · intro h; exact ⟨⟨by omega, by omega, by omega⟩, h⟩

/-- The triple over the integers. -/
def cz (t : ℕ × ℕ × ℕ) : ℤ × ℤ × ℤ := ((t.1 : ℤ), (t.2.1 : ℤ), (t.2.2 : ℤ))

/-- The gcd of a triple. -/
def gt (t : ℕ × ℕ × ℕ) : ℕ := Nat.gcd t.1 (Nat.gcd t.2.1 t.2.2)

/-- The set `E(S, T, g)`. -/
def E (S T g : ℕ) : Finset (ℕ × ℕ × ℕ) :=
  (winN S).filter (fun t => levA t = T ∧ g9 (eAZ (cz t)) = g ∧ ¬ all3 2 (cz t) ∧ ¬ all3 3 (cz t))

/-- The count without primitivity. -/
def CA (S T g : ℕ) : ℕ := ((Icc 1 (mA S (T - 3 * S))).filter (Q S (T - 3 * S) g)).card

lemma prim_not (t : ℕ × ℕ × ℕ) (h : gt t = 1) : ¬ all3 2 (cz t) ∧ ¬ all3 3 (cz t) := by
  obtain ⟨a, b, c⟩ := t
  simp only [gt, all3, cz] at h ⊢
  constructor
  · rintro ⟨h1, h2, h3⟩
    have : 2 ∣ Nat.gcd a (Nat.gcd b c) := Nat.dvd_gcd (by omega) (Nat.dvd_gcd (by omega) (by omega))
    rw [h] at this; omega
  · rintro ⟨h1, h2, h3⟩
    have : 3 ∣ Nat.gcd a (Nat.gcd b c) := Nat.dvd_gcd (by omega) (Nat.dvd_gcd (by omega) (by omega))
    rw [h] at this; omega

/-- `N_A` as the primitive part of `E`. -/
lemma NAg_E (S T g : ℕ) : NAg S T g = ((E S T g).filter (fun t => gt t = 1)).card := by
  unfold NAg E
  rw [filter_filter]
  congr 1
  ext t
  simp only [mem_filter]
  constructor
  · rintro ⟨hw, hl, hg⟩
    obtain ⟨hs, h1, h3, hcb, hp⟩ := mem_win.1 hw
    have hp' : gt t = 1 := hp
    refine ⟨mem_winN.2 ⟨hs, h1, h3, hcb⟩, ⟨hl, ?_, prim_not t hp'⟩, hp'⟩
    rw [← hg, cont_eq_g9 _ (contA_dvd hw)]; rfl
  · rintro ⟨hw, ⟨hl, hg, -⟩, hp⟩
    obtain ⟨hs, h1, h3, hcb⟩ := mem_winN.1 hw
    have hw' : t ∈ win S := mem_win.2 ⟨hs, h1, h3, hcb, hp⟩
    refine ⟨hw', hl, ?_⟩
    rw [cont_eq_g9 _ (contA_dvd hw'), ← hg]; rfl

/-- `E` is the count of `c` on the interval. -/
theorem E_card (S T g : ℕ) : (E S T g).card = CA S T g := by
  unfold E CA
  set R := T - 3 * S with hR
  refine card_nbij' (fun t => t.2.2) (fun c => (S - (R - 2 * c) / 3 - c, (R - 2 * c) / 3, c)) ?_ ?_ ?_ ?_
  · intro t ht
    simp only [coe_filter, Set.mem_setOf_eq] at ht ⊢
    obtain ⟨hw, hl, hg, h2, h3⟩ := ht
    obtain ⟨hs, h1, hc1, hcb⟩ := mem_winN.1 hw
    obtain ⟨a, b, c⟩ := t
    simp only [cz] at hs h1 hc1 hcb hl hg h2 h3 ⊢
    unfold levA at hl; simp only at hl
    have hR' : 3 * b + 2 * c = R := by omega
    refine ⟨?_, ?_⟩
    · simp only [mem_Icc, mA]; omega
    · refine ⟨by push_cast; omega, ?_, ?_, ?_⟩ <;> rw [tZ_eq S R a b c hs hR'] <;> assumption
  · intro c hc
    simp only [coe_filter, Set.mem_setOf_eq, mem_Icc, mA] at hc ⊢
    obtain ⟨⟨hc1, hcm⟩, hq3, hqg, hq2, hq3'⟩ := hc
    have h3 : 3 ∣ R - 2 * c := by omega
    set b := (R - 2 * c) / 3 with hb
    set a := S - b - c with ha
    have hs : a + b + c = S := by omega
    have hR' : 3 * b + 2 * c = R := by omega
    have hT : 3 * a + 6 * b + 5 * c = T := by omega
    rw [tZ_eq S R a b c hs hR'] at hqg hq2 hq3'
    exact ⟨mem_winN.2 ⟨hs, by dsimp only; omega, hc1, by dsimp only; omega⟩, hT, hqg, hq2, hq3'⟩
  · intro t ht
    simp only [coe_filter, Set.mem_setOf_eq] at ht
    obtain ⟨hw, hl, -⟩ := ht
    obtain ⟨hs, -, -, -⟩ := mem_winN.1 hw
    obtain ⟨a, b, c⟩ := t
    simp only at hs hl ⊢
    unfold levA at hl; simp only at hl
    simp only [Prod.mk.injEq]
    refine ⟨?_, ?_, trivial⟩ <;> omega
  · intro c _
    rfl

/-- **`CA = mA · δ ± 108`, with no hypothesis on `S, T`.** -/
theorem CA_approx (S T g : ℕ) :
    |(CA S T g : ℝ) - (mA S (T - 3 * S) : ℝ) *
      (cnt (fun c => Q (S % 54) ((T - 3 * S) % 54) g (c + 1)) 54 : ℝ) / 54| ≤ 108 := by
  unfold CA
  rw [card_Icc_filter]
  have hfun : (fun c => Q S (T - 3 * S) g (c + 1)) = (fun c => Q (S % 54) ((T - 3 * S) % 54) g (c + 1)) :=
    funext fun c => propext (Q_mod _ _ _ _)
  simp only [hfun]
  have := cnt_approx (fun c => Q (S % 54) ((T - 3 * S) % 54) g (c + 1)) 54 (by norm_num)
    (fun i => by simp only [show i + 54 + 1 = (i + 1) + 54 by ring]; exact Q_per _ _ _ _) (mA S (T - 3 * S))
  push_cast at this ⊢
  linarith

/-! ### Scaling by `d` prime to 6 -/

lemma dvd_mul_iff (k d : ℕ) (h : Nat.Coprime k d) (y : ℤ) : (k : ℤ) ∣ (d : ℤ) * y ↔ (k : ℤ) ∣ y := by
  constructor
  · intro h'
    have hc : IsCoprime (k : ℤ) (d : ℤ) := by
      rw [Int.isCoprime_iff_gcd_eq_one, Int.gcd_natCast_natCast]; exact h
    exact hc.dvd_of_dvd_mul_left h'
  · intro h'; exact dvd_mul_of_dvd_right h' _

/-- `d` times a triple. -/
def sm (d : ℕ) (t : ℕ × ℕ × ℕ) : ℕ × ℕ × ℕ := (d * t.1, d * t.2.1, d * t.2.2)

lemma all3_sm (k d : ℕ) (h : Nat.Coprime k d) (e : ℤ × ℤ × ℤ) :
    all3 (k : ℤ) ((d : ℤ) * e.1, (d : ℤ) * e.2.1, (d : ℤ) * e.2.2) ↔ all3 (k : ℤ) e := by
  unfold all3
  simp only [dvd_mul_iff k d h]

lemma eAZ_sm (d : ℕ) (t : ℕ × ℕ × ℕ) :
    eAZ (cz (sm d t)) = ((d : ℤ) * (eAZ (cz t)).1, (d : ℤ) * (eAZ (cz t)).2.1, (d : ℤ) * (eAZ (cz t)).2.2) := by
  simp only [eAZ, cz, sm, Prod.mk.injEq]; push_cast
  refine ⟨by ring, by ring, by ring⟩

lemma cz_sm (d : ℕ) (t : ℕ × ℕ × ℕ) :
    cz (sm d t) = ((d : ℤ) * (cz t).1, (d : ℤ) * (cz t).2.1, (d : ℤ) * (cz t).2.2) := by
  simp only [cz, sm]; push_cast; rfl

lemma cop_of (d : ℕ) (hd : Nat.Coprime d 6) : Nat.Coprime 2 d ∧ Nat.Coprime 3 d ∧ Nat.Coprime 9 d := by
  have h2 : Nat.Coprime d 2 := Nat.Coprime.coprime_dvd_right (by norm_num) hd
  have h3 : Nat.Coprime d 3 := Nat.Coprime.coprime_dvd_right (by norm_num) hd
  exact ⟨h2.symm, h3.symm, (Nat.Coprime.pow_right 2 h3).symm⟩

lemma g9_sm (d : ℕ) (hd : Nat.Coprime d 6) (t : ℕ × ℕ × ℕ) : g9 (eAZ (cz (sm d t))) = g9 (eAZ (cz t)) := by
  obtain ⟨-, h3, h9⟩ := cop_of d hd
  unfold g9
  rw [eAZ_sm]
  have e9 := all3_sm 9 d h9 (eAZ (cz t)); have e3 := all3_sm 3 d h3 (eAZ (cz t))
  push_cast at e9 e3
  rw [if_congr e9 rfl (if_congr e3 rfl rfl)]

lemma cond_sm (d : ℕ) (hd : Nat.Coprime d 6) (t : ℕ × ℕ × ℕ) :
    (¬ all3 2 (cz (sm d t)) ↔ ¬ all3 2 (cz t)) ∧ (¬ all3 3 (cz (sm d t)) ↔ ¬ all3 3 (cz t)) := by
  obtain ⟨h2, h3, -⟩ := cop_of d hd
  have e2 := all3_sm 2 d h2 (cz t); have e3 := all3_sm 3 d h3 (cz t)
  push_cast at e2 e3
  rw [cz_sm]
  exact ⟨not_congr e2, not_congr e3⟩

/-- **Scaling**: for `d ∣ gcd(S, T)` prime to 6, the triples of `E(S, T, g)` divisible by `d` are `d · E(S/d, T/d, g)`. -/
theorem scale_card (S T g d : ℕ) (hd : Nat.Coprime d 6) (hdS : d ∣ S) (hdT : d ∣ T) (hd0 : 0 < d) :
    ((E S T g).filter (fun t => d ∣ gt t)).card = (E (S / d) (T / d) g).card := by
  obtain ⟨S', rfl⟩ := hdS; obtain ⟨T', rfl⟩ := hdT
  rw [Nat.mul_div_cancel_left _ hd0, Nat.mul_div_cancel_left _ hd0]
  refine card_nbij' (fun t => (t.1 / d, t.2.1 / d, t.2.2 / d)) (sm d) ?_ ?_ ?_ ?_
  · intro t ht
    simp only [E, coe_filter, mem_filter, Set.mem_setOf_eq] at ht ⊢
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
    rw [g9_sm d hd] at hg
    rw [(cond_sm d hd _).1] at h2; rw [(cond_sm d hd _).2] at h3
    unfold levA at hl; simp only at hl
    refine ⟨mem_winN.2 ⟨?_, ?_, ?_, ?_⟩, ?_, hg, h2, h3⟩
    · apply Nat.eq_of_mul_eq_mul_left hd0; simp only; rw [← hs]; ring
    · simp only; by_contra h0; push_neg at h0; interval_cases a'; simp at h1
    · simp only; by_contra h0; push_neg at h0; interval_cases c'; simp at hc1
    · simp only; exact Nat.lt_of_mul_lt_mul_left hcb
    · unfold levA; simp only; apply Nat.eq_of_mul_eq_mul_left hd0; rw [← hl]; ring
  · intro t ht
    simp only [E, coe_filter, mem_filter, Set.mem_setOf_eq] at ht ⊢
    obtain ⟨hw, hl, hg, h2, h3⟩ := ht
    obtain ⟨hs, h1, hc1, hcb⟩ := mem_winN.1 hw
    refine ⟨⟨mem_winN.2 ⟨?_, ?_, ?_, ?_⟩, ?_, ?_, ?_, ?_⟩, ?_⟩
    · simp only [sm]; rw [← hs]; ring
    · simp only [sm]; exact Nat.one_le_iff_ne_zero.2 (mul_ne_zero hd0.ne' (by omega))
    · simp only [sm]; exact Nat.one_le_iff_ne_zero.2 (mul_ne_zero hd0.ne' (by omega))
    · simp only [sm]; exact Nat.mul_lt_mul_of_pos_left hcb hd0
    · unfold levA at hl ⊢; simp only [sm]; rw [← hl]; ring
    · rw [g9_sm d hd]; exact hg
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
lemma vanish (S T g d : ℕ) (hd : ¬ Nat.Coprime d 6) : ((E S T g).filter (fun t => d ∣ gt t)).card = 0 := by
  rw [card_eq_zero, filter_eq_empty_iff]
  intro t ht hdg
  simp only [E, mem_filter] at ht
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

/-- **Lemma 7(iii) for `A`.** -/
theorem NAg_moebius (S T g : ℕ) (hS : 0 < S) :
    (NAg S T g : ℤ) = ∑ d ∈ (Nat.gcd S T).divisors,
      if Nat.Coprime d 6 then (μ d : ℤ) * (CA (S / d) (T / d) g : ℤ) else 0 := by
  have hG : 0 < Nat.gcd S T := Nat.gcd_pos_of_pos_left _ hS
  rw [NAg_E, moebius_count (E S T g) gt (Nat.gcd S T) hG]
  · refine sum_congr rfl (fun d hd => ?_)
    have hdG := Nat.dvd_of_mem_divisors hd
    split_ifs with hc
    · rw [scale_card S T g d hc (dvd_trans hdG (Nat.gcd_dvd_left _ _)) (dvd_trans hdG (Nat.gcd_dvd_right _ _))
        (Nat.pos_of_mem_divisors hd), E_card]
    · rw [vanish S T g d hc]; simp
  · intro t ht
    simp only [E, mem_filter] at ht
    obtain ⟨hw, hl, -⟩ := ht
    obtain ⟨hs, h1, -, -⟩ := mem_winN.1 hw
    obtain ⟨a, b, c⟩ := t
    simp only at hs h1
    unfold levA at hl; simp only at hl
    simp only [gt]
    have ga := Nat.gcd_dvd_left a (Nat.gcd b c)
    have gb := dvd_trans (Nat.gcd_dvd_right a (Nat.gcd b c)) (Nat.gcd_dvd_left b c)
    have gc := dvd_trans (Nat.gcd_dvd_right a (Nat.gcd b c)) (Nat.gcd_dvd_right b c)
    refine ⟨Nat.dvd_gcd ?_ ?_, Nat.gcd_pos_of_pos_left _ (by omega)⟩
    · rw [← hs]; exact dvd_add (dvd_add ga gb) gc
    · rw [← hl]
      exact dvd_add (dvd_add (dvd_mul_of_dvd_right ga 3) (dvd_mul_of_dvd_right gb 6)) (dvd_mul_of_dvd_right gc 5)

end DodAngles.Lemma7iii
