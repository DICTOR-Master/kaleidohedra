import Mathlib
import DodAngles.NijEq
import DodAngles.Lemma7iii

/-!
# Lemma 7(iii) with the side conditions of the forms

For any `S > 0`, `T`:
`N^g_{ij}(S, T) = Σ_{d ∣ gcd(S,T), gcd(d,6)=1} μ(d) C_{ij}(S/d, T/d, g)` (`NijG_moebius`), where `C_{ij}(S, T, g)` is the
number of `1 ≤ c ≤ mA(S, T − 3S)` with `QX i j S (T − 3S) g c` (no primitivity beyond the primes 2, 3). An odd factor
`d` changes no parity, so the side conditions scale (`side_sm`, `sideP_sm`).

With Claude (Anthropic).
-/

open Finset
open scoped ArithmeticFunction.Moebius

namespace DodAngles.Lemma7iiiX

open DodAngles.Lemma7 DodAngles.Lemma7ii DodAngles.Lemma7iii DodAngles.Lemma7X DodAngles.AnDef DodAngles.ZDiv
  DodAngles.NijEq

/-- The triples without primitivity, with the side conditions. -/
def EX (i j : Fin 5) (S T g : ℕ) : Finset (ℕ × ℕ × ℕ) :=
  (winN S).filter (fun t => levA t = T ∧ g9 (eAZ (cz t)) = g ∧ ¬ all3 2 (cz t) ∧ ¬ all3 3 (cz t) ∧
    sideZ i (cz t) ∧ sideZ j (divg g (eAZ (cz t))))

/-- The count of `c`. -/
def CX (i j : Fin 5) (S T g : ℕ) : ℕ := ((Icc 1 (mA S (T - 3 * S))).filter (QX i j S (T - 3 * S) g)).card

lemma NijG_EX (i j : Fin 5) (S T g : ℕ) : NijG i j S T g = ((EX i j S T g).filter (fun t => gt t = 1)).card := by
  unfold NijG EX
  rw [filter_filter]
  congr 1
  ext t
  simp only [mem_filter]
  constructor
  · rintro ⟨hw, hl, hg, hci, hcj⟩
    obtain ⟨hs, h1, h3, hcb, hp⟩ := mem_win.1 hw
    have hW : W t := ⟨h1, h3, hcb, hp⟩
    have hpos := pA_pos t hW
    have hp' : gt t = 1 := hp
    have hg9 : g9 (eAZ (cz t)) = g := by rw [← hg, cont_eq_g9 _ (contA_dvd hw)]; rfl
    refine ⟨mem_winN.2 ⟨hs, h1, h3, hcb⟩, ⟨hl, hg9, (prim_not t hp').1, (prim_not t hp').2, ?_, ?_⟩, hp'⟩
    · exact (cond_iff i t h1 (by omega) h3).1 hci
    · obtain ⟨a, b, c⟩ := t
      have := (cond_iff j _ hpos.1 hpos.2.1 hpos.2.2).1 hcj
      rw [pA_cast a b c hcb, hg] at this
      exact this
  · rintro ⟨hw, ⟨hl, hg, -, -, hsi, hsj⟩, hp⟩
    obtain ⟨hs, h1, h3, hcb⟩ := mem_winN.1 hw
    have hw' : t ∈ win S := mem_win.2 ⟨hs, h1, h3, hcb, hp⟩
    have hW : W t := ⟨h1, h3, hcb, hp⟩
    have hpos := pA_pos t hW
    have hgc : cont (entA t) = g := by rw [cont_eq_g9 _ (contA_dvd hw'), ← hg]; rfl
    refine ⟨hw', hl, hgc, (cond_iff i t h1 (by omega) h3).2 hsi, ?_⟩
    refine (cond_iff j _ hpos.1 hpos.2.1 hpos.2.2).2 ?_
    obtain ⟨a, b, c⟩ := t
    rw [pA_cast a b c hcb, hgc]
    exact hsj

theorem EX_card (i j : Fin 5) (S T g : ℕ) : (EX i j S T g).card = CX i j S T g := by
  unfold EX CX
  set R := T - 3 * S with hR
  refine card_nbij' (fun t => t.2.2) (fun c => (S - (R - 2 * c) / 3 - c, (R - 2 * c) / 3, c)) ?_ ?_ ?_ ?_
  · intro t ht
    simp only [coe_filter, Set.mem_setOf_eq] at ht ⊢
    obtain ⟨hw, hl, hg, h2, h3, hsi, hsj⟩ := ht
    obtain ⟨hs, h1, hc1, hcb⟩ := mem_winN.1 hw
    obtain ⟨a, b, c⟩ := t
    simp only [cz] at hs h1 hc1 hcb hl hg h2 h3 hsi hsj ⊢
    unfold levA at hl; simp only at hl
    have hR' : 3 * b + 2 * c = R := by omega
    refine ⟨?_, ?_⟩
    · simp only [mem_Icc, mA]; omega
    · unfold QX Q
      rw [tZ_eq S R a b c hs hR']
      exact ⟨⟨by omega, hg, h2, h3⟩, hsi, hsj⟩
  · intro c hc
    simp only [coe_filter, Set.mem_setOf_eq, mem_Icc, mA] at hc ⊢
    obtain ⟨⟨hc1, hcm⟩, ⟨hq3, hqg, hq2, hq3'⟩, hsi, hsj⟩ := hc
    have h3 : 3 ∣ R - 2 * c := by omega
    set b := (R - 2 * c) / 3 with hb
    set a := S - b - c with ha
    have hs : a + b + c = S := by omega
    have hR' : 3 * b + 2 * c = R := by omega
    have hT : 3 * a + 6 * b + 5 * c = T := by omega
    rw [tZ_eq S R a b c hs hR'] at hqg hq2 hq3' hsi hsj
    exact ⟨mem_winN.2 ⟨hs, by dsimp only; omega, hc1, by dsimp only; omega⟩, hT, hqg, hq2, hq3', hsi, hsj⟩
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

lemma par (d : ℕ) (hd : Nat.Coprime d 6) (x : ℤ) : ((d : ℤ) * x) % 2 = x % 2 := by
  have h2 : Nat.Coprime d 2 := Nat.Coprime.coprime_dvd_right (by norm_num) hd
  have hd2 : d % 2 = 1 := by
    rcases Nat.mod_two_eq_zero_or_one d with h | h
    · exfalso; have := Nat.Coprime.coprime_dvd_left (Nat.dvd_of_mod_eq_zero h) h2; norm_num at this
    · exact h
  have : (d : ℤ) % 2 = 1 := by omega
  rw [Int.mul_emod, this, one_mul, Int.emod_emod_of_dvd _ (dvd_refl _)]

lemma side_scale (i : Fin 5) (d : ℕ) (hd : Nat.Coprime d 6) (x : ℤ × ℤ × ℤ) :
    sideZ i ((d : ℤ) * x.1, (d : ℤ) * x.2.1, (d : ℤ) * x.2.2) ↔ sideZ i x := by
  unfold sideZ oneOdd
  simp only [par d hd]

lemma side_sm (i : Fin 5) (d : ℕ) (hd : Nat.Coprime d 6) (t : ℕ × ℕ × ℕ) :
    sideZ i (cz (sm d t)) ↔ sideZ i (cz t) := by
  rw [cz_sm]; exact side_scale i d hd _

lemma g9_dvd (e : ℤ × ℤ × ℤ) : ((g9 e : ℕ) : ℤ) ∣ e.1 ∧ ((g9 e : ℕ) : ℤ) ∣ e.2.1 ∧ ((g9 e : ℕ) : ℤ) ∣ e.2.2 := by
  unfold g9
  split_ifs with h9 h3
  · exact_mod_cast h9
  · exact_mod_cast h3
  · simp

lemma sideP_sm (j : Fin 5) (d : ℕ) (hd : Nat.Coprime d 6) (t : ℕ × ℕ × ℕ) (g : ℕ) (hg : g9 (eAZ (cz t)) = g) :
    sideZ j (divg g (eAZ (cz (sm d t)))) ↔ sideZ j (divg g (eAZ (cz t))) := by
  obtain ⟨d1, d2, d3⟩ := g9_dvd (eAZ (cz t))
  rw [hg] at d1 d2 d3
  rw [eAZ_sm]
  unfold divg
  simp only
  rw [Int.mul_ediv_assoc _ d1, Int.mul_ediv_assoc _ d2, Int.mul_ediv_assoc _ d3]
  exact side_scale j d hd ((eAZ (cz t)).1 / g, (eAZ (cz t)).2.1 / g, (eAZ (cz t)).2.2 / g)

theorem scale_cardX (i j : Fin 5) (S T g d : ℕ) (hd : Nat.Coprime d 6) (hdS : d ∣ S) (hdT : d ∣ T) (hd0 : 0 < d) :
    ((EX i j S T g).filter (fun t => d ∣ gt t)).card = (EX i j (S / d) (T / d) g).card := by
  obtain ⟨S', rfl⟩ := hdS; obtain ⟨T', rfl⟩ := hdT
  rw [Nat.mul_div_cancel_left _ hd0, Nat.mul_div_cancel_left _ hd0]
  refine card_nbij' (fun t => (t.1 / d, t.2.1 / d, t.2.2 / d)) (sm d) ?_ ?_ ?_ ?_
  · intro t ht
    simp only [EX, coe_filter, mem_filter, Set.mem_setOf_eq] at ht ⊢
    obtain ⟨⟨hw, hl, hg, h2, h3, hsi, hsj⟩, hdg⟩ := ht
    obtain ⟨hs, h1, hc1, hcb⟩ := mem_winN.1 hw
    obtain ⟨a, b, c⟩ := t
    simp only [gt] at hdg hs h1 hc1 hcb
    have da : d ∣ a := dvd_trans hdg (Nat.gcd_dvd_left _ _)
    have db : d ∣ b := dvd_trans hdg (dvd_trans (Nat.gcd_dvd_right _ _) (Nat.gcd_dvd_left _ _))
    have dc : d ∣ c := dvd_trans hdg (dvd_trans (Nat.gcd_dvd_right _ _) (Nat.gcd_dvd_right _ _))
    obtain ⟨a', rfl⟩ := da; obtain ⟨b', rfl⟩ := db; obtain ⟨c', rfl⟩ := dc
    simp only [Nat.mul_div_cancel_left _ hd0]
    have hsm : ((d * a', d * b', d * c') : ℕ × ℕ × ℕ) = sm d (a', b', c') := rfl
    rw [hsm] at hg h2 h3 hsi hsj
    rw [g9_sm d hd] at hg
    rw [(cond_sm d hd _).1] at h2; rw [(cond_sm d hd _).2] at h3
    rw [side_sm i d hd] at hsi
    rw [sideP_sm j d hd _ g hg] at hsj
    unfold levA at hl; simp only at hl
    refine ⟨mem_winN.2 ⟨?_, ?_, ?_, ?_⟩, ?_, hg, h2, h3, hsi, hsj⟩
    · apply Nat.eq_of_mul_eq_mul_left hd0; simp only; rw [← hs]; ring
    · simp only; by_contra h0; push_neg at h0; interval_cases a'; simp at h1
    · simp only; by_contra h0; push_neg at h0; interval_cases c'; simp at hc1
    · simp only; exact Nat.lt_of_mul_lt_mul_left hcb
    · unfold levA; simp only; apply Nat.eq_of_mul_eq_mul_left hd0; rw [← hl]; ring
  · intro t ht
    simp only [EX, coe_filter, mem_filter, Set.mem_setOf_eq] at ht ⊢
    obtain ⟨hw, hl, hg, h2, h3, hsi, hsj⟩ := ht
    obtain ⟨hs, h1, hc1, hcb⟩ := mem_winN.1 hw
    refine ⟨⟨mem_winN.2 ⟨?_, ?_, ?_, ?_⟩, ?_, ?_, ?_, ?_, ?_, ?_⟩, ?_⟩
    · simp only [sm]; rw [← hs]; ring
    · simp only [sm]; exact Nat.one_le_iff_ne_zero.2 (mul_ne_zero hd0.ne' (by omega))
    · simp only [sm]; exact Nat.one_le_iff_ne_zero.2 (mul_ne_zero hd0.ne' (by omega))
    · simp only [sm]; exact Nat.mul_lt_mul_of_pos_left hcb hd0
    · unfold levA at hl ⊢; simp only [sm]; rw [← hl]; ring
    · rw [g9_sm d hd]; exact hg
    · rw [(cond_sm d hd _).1]; exact h2
    · rw [(cond_sm d hd _).2]; exact h3
    · rw [side_sm i d hd]; exact hsi
    · rw [sideP_sm j d hd _ g hg]; exact hsj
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

lemma vanishX (i j : Fin 5) (S T g d : ℕ) (hd : ¬ Nat.Coprime d 6) :
    ((EX i j S T g).filter (fun t => d ∣ gt t)).card = 0 := by
  rw [card_eq_zero, filter_eq_empty_iff]
  intro t ht hdg
  simp only [EX, mem_filter] at ht
  obtain ⟨-, -, -, h2, h3, -⟩ := ht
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

/-- **Lemma 7(iii) with the side conditions.** -/
theorem NijG_moebius (i j : Fin 5) (S T g : ℕ) (hS : 0 < S) :
    (NijG i j S T g : ℤ) = ∑ d ∈ (Nat.gcd S T).divisors,
      if Nat.Coprime d 6 then (μ d : ℤ) * (CX i j (S / d) (T / d) g : ℤ) else 0 := by
  have hG : 0 < Nat.gcd S T := Nat.gcd_pos_of_pos_left _ hS
  rw [NijG_EX, moebius_count (EX i j S T g) gt (Nat.gcd S T) hG]
  · refine sum_congr rfl (fun d hd => ?_)
    have hdG := Nat.dvd_of_mem_divisors hd
    split_ifs with hc
    · rw [scale_cardX i j S T g d hc (dvd_trans hdG (Nat.gcd_dvd_left _ _))
        (dvd_trans hdG (Nat.gcd_dvd_right _ _)) (Nat.pos_of_mem_divisors hd), EX_card]
    · rw [vanishX i j S T g d hc]; simp
  · intro t ht
    simp only [EX, mem_filter] at ht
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

end DodAngles.Lemma7iiiX
