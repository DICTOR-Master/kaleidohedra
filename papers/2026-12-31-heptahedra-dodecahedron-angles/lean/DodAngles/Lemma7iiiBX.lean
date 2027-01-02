import Mathlib
import DodAngles.NijEqB
import DodAngles.Lemma7iiiX
import DodAngles.Lemma7iiiB

/-!
# Lemma 7(iii) for `B` with the side conditions of the forms

As `Lemma7iiiX` for the map `B`: for any `S > 0`, `T`,
`N^{B,g}_{ij}(S, T) = Σ_{d ∣ gcd(S,T), gcd(d,6)=1} μ(d) C^B_{ij}(S/d, T/d, g)` (`NijGB_moebius`), where
`C^B_{ij}(S, T, g)` is the number of `1 ≤ c ≤ mB(S, T − 5S)` with `QBX i j S (T − 5S) g c`.

With Claude (Anthropic).
-/

open Finset
open scoped ArithmeticFunction.Moebius

namespace DodAngles.Lemma7iiiBX

open DodAngles.Lemma7 DodAngles.Lemma7ii DodAngles.Lemma7iii DodAngles.Lemma7iiB DodAngles.Lemma7iiiB DodAngles.Lemma7X
  DodAngles.Lemma7BX DodAngles.AnDef DodAngles.ZDiv DodAngles.NijEq DodAngles.BnDef DodAngles.NijEqB

/-- The triples without primitivity, with the side conditions. -/
def EBX (i j : Fin 5) (S T g : ℕ) : Finset (ℕ × ℕ × ℕ) :=
  (winN S).filter (fun t => levB t = T ∧ g18 (eBZ (cz t)) = g ∧ ¬ all3 2 (cz t) ∧ ¬ all3 3 (cz t) ∧
    sideZ i (cz t) ∧ sideZ j (divg g (eBZ (cz t))))

/-- The count of `c`. -/
def CBX (i j : Fin 5) (S T g : ℕ) : ℕ := ((Icc 1 (mB S (T - 5 * S))).filter (QBX i j S (T - 5 * S) g)).card

lemma NijGB_EBX (i j : Fin 5) (S T g : ℕ) : NijGB i j S T g = ((EBX i j S T g).filter (fun t => gt t = 1)).card := by
  unfold NijGB EBX
  rw [filter_filter]
  congr 1
  ext t
  simp only [mem_filter]
  constructor
  · rintro ⟨hw, hl, hg, hci, hcj⟩
    obtain ⟨hs, h1, h3, hcb, hp⟩ := mem_win.1 hw
    have hW : W t := ⟨h1, h3, hcb, hp⟩
    have hpos := pB_pos t hW
    have hp' : gt t = 1 := hp
    have hg18 : g18 (eBZ (cz t)) = g := by rw [← hg, cont_eq_g18 _ (contB_dvd hw)]; rfl
    refine ⟨mem_winN.2 ⟨hs, h1, h3, hcb⟩, ⟨hl, hg18, (prim_not t hp').1, (prim_not t hp').2, ?_, ?_⟩, hp'⟩
    · exact (cond_iff i t h1 (by omega) h3).1 hci
    · obtain ⟨a, b, c⟩ := t
      have := (cond_iff j _ hpos.1 hpos.2.1 hpos.2.2).1 hcj
      rw [pB_cast a b c hcb, hg] at this
      exact this
  · rintro ⟨hw, ⟨hl, hg, -, -, hsi, hsj⟩, hp⟩
    obtain ⟨hs, h1, h3, hcb⟩ := mem_winN.1 hw
    have hw' : t ∈ win S := mem_win.2 ⟨hs, h1, h3, hcb, hp⟩
    have hW : W t := ⟨h1, h3, hcb, hp⟩
    have hpos := pB_pos t hW
    have hgc : cont (entB t) = g := by rw [cont_eq_g18 _ (contB_dvd hw'), ← hg]; rfl
    refine ⟨hw', hl, hgc, (cond_iff i t h1 (by omega) h3).2 hsi, ?_⟩
    refine (cond_iff j _ hpos.1 hpos.2.1 hpos.2.2).2 ?_
    obtain ⟨a, b, c⟩ := t
    rw [pB_cast a b c hcb, hgc]
    exact hsj

theorem EBX_card (i j : Fin 5) (S T g : ℕ) : (EBX i j S T g).card = CBX i j S T g := by
  unfold EBX CBX
  set R := T - 5 * S with hR
  refine card_nbij' (fun t => t.2.2) (fun c => (S - R - c, R, c)) ?_ ?_ ?_ ?_
  · intro t ht
    simp only [coe_filter, Set.mem_setOf_eq] at ht ⊢
    obtain ⟨hw, hl, hg, h2, h3, hsi, hsj⟩ := ht
    obtain ⟨hs, h1, hc1, hcb⟩ := mem_winN.1 hw
    obtain ⟨a, b, c⟩ := t
    simp only [cz] at hs h1 hc1 hcb hl hg h2 h3 hsi hsj ⊢
    unfold levB at hl; simp only at hl
    have hR' : b = R := by omega
    refine ⟨?_, ?_⟩
    · simp only [mem_Icc, mB]; omega
    · unfold QBX QB
      rw [tB_eq S R a b c hs hR']
      exact ⟨⟨hg, h2, h3⟩, hsi, hsj⟩
  · intro c hc
    simp only [coe_filter, Set.mem_setOf_eq, mem_Icc, mB] at hc ⊢
    obtain ⟨⟨hc1, hcm⟩, ⟨hqg, hq2, hq3⟩, hsi, hsj⟩ := hc
    set a := S - R - c with ha
    have hs : a + R + c = S := by omega
    have hT : 5 * a + 6 * R + 5 * c = T := by omega
    rw [tB_eq S R a R c hs rfl] at hqg hq2 hq3 hsi hsj
    exact ⟨mem_winN.2 ⟨hs, by dsimp only; omega, hc1, by dsimp only; omega⟩, hT, hqg, hq2, hq3, hsi, hsj⟩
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

lemma g18_dvd (e : ℤ × ℤ × ℤ) :
    ((g18 e : ℕ) : ℤ) ∣ e.1 ∧ ((g18 e : ℕ) : ℤ) ∣ e.2.1 ∧ ((g18 e : ℕ) : ℤ) ∣ e.2.2 := by
  unfold g18
  split_ifs with h18 h9 h6 h3 h2
  · exact_mod_cast h18
  · exact_mod_cast h9
  · exact_mod_cast h6
  · exact_mod_cast h3
  · exact_mod_cast h2
  · simp

lemma sideP_smB (j : Fin 5) (d : ℕ) (hd : Nat.Coprime d 6) (t : ℕ × ℕ × ℕ) (g : ℕ) (hg : g18 (eBZ (cz t)) = g) :
    sideZ j (divg g (eBZ (cz (sm d t)))) ↔ sideZ j (divg g (eBZ (cz t))) := by
  obtain ⟨d1, d2, d3⟩ := g18_dvd (eBZ (cz t))
  rw [hg] at d1 d2 d3
  rw [eBZ_sm]
  unfold divg
  simp only
  rw [Int.mul_ediv_assoc _ d1, Int.mul_ediv_assoc _ d2, Int.mul_ediv_assoc _ d3]
  exact Lemma7iiiX.side_scale j d hd ((eBZ (cz t)).1 / g, (eBZ (cz t)).2.1 / g, (eBZ (cz t)).2.2 / g)

theorem scale_cardBX (i j : Fin 5) (S T g d : ℕ) (hd : Nat.Coprime d 6) (hdS : d ∣ S) (hdT : d ∣ T) (hd0 : 0 < d) :
    ((EBX i j S T g).filter (fun t => d ∣ gt t)).card = (EBX i j (S / d) (T / d) g).card := by
  obtain ⟨S', rfl⟩ := hdS; obtain ⟨T', rfl⟩ := hdT
  rw [Nat.mul_div_cancel_left _ hd0, Nat.mul_div_cancel_left _ hd0]
  refine card_nbij' (fun t => (t.1 / d, t.2.1 / d, t.2.2 / d)) (sm d) ?_ ?_ ?_ ?_
  · intro t ht
    simp only [EBX, coe_filter, mem_filter, Set.mem_setOf_eq] at ht ⊢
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
    rw [g18_sm d hd] at hg
    rw [(cond_sm d hd _).1] at h2; rw [(cond_sm d hd _).2] at h3
    rw [Lemma7iiiX.side_sm i d hd] at hsi
    rw [sideP_smB j d hd _ g hg] at hsj
    unfold levB at hl; simp only at hl
    refine ⟨mem_winN.2 ⟨?_, ?_, ?_, ?_⟩, ?_, hg, h2, h3, hsi, hsj⟩
    · apply Nat.eq_of_mul_eq_mul_left hd0; simp only; rw [← hs]; ring
    · simp only; by_contra h0; push_neg at h0; interval_cases a'; simp at h1
    · simp only; by_contra h0; push_neg at h0; interval_cases c'; simp at hc1
    · simp only; exact Nat.lt_of_mul_lt_mul_left hcb
    · unfold levB; simp only; apply Nat.eq_of_mul_eq_mul_left hd0; rw [← hl]; ring
  · intro t ht
    simp only [EBX, coe_filter, mem_filter, Set.mem_setOf_eq] at ht ⊢
    obtain ⟨hw, hl, hg, h2, h3, hsi, hsj⟩ := ht
    obtain ⟨hs, h1, hc1, hcb⟩ := mem_winN.1 hw
    refine ⟨⟨mem_winN.2 ⟨?_, ?_, ?_, ?_⟩, ?_, ?_, ?_, ?_, ?_, ?_⟩, ?_⟩
    · simp only [sm]; rw [← hs]; ring
    · simp only [sm]; exact Nat.one_le_iff_ne_zero.2 (mul_ne_zero hd0.ne' (by omega))
    · simp only [sm]; exact Nat.one_le_iff_ne_zero.2 (mul_ne_zero hd0.ne' (by omega))
    · simp only [sm]; exact Nat.mul_lt_mul_of_pos_left hcb hd0
    · unfold levB at hl ⊢; simp only [sm]; rw [← hl]; ring
    · rw [g18_sm d hd]; exact hg
    · rw [(cond_sm d hd _).1]; exact h2
    · rw [(cond_sm d hd _).2]; exact h3
    · rw [Lemma7iiiX.side_sm i d hd]; exact hsi
    · rw [sideP_smB j d hd _ g hg]; exact hsj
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

lemma vanishBX (i j : Fin 5) (S T g d : ℕ) (hd : ¬ Nat.Coprime d 6) :
    ((EBX i j S T g).filter (fun t => d ∣ gt t)).card = 0 := by
  rw [card_eq_zero, filter_eq_empty_iff]
  intro t ht hdg
  simp only [EBX, mem_filter] at ht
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
theorem NijGB_moebius (i j : Fin 5) (S T g : ℕ) (hS : 0 < S) :
    (NijGB i j S T g : ℤ) = ∑ d ∈ (Nat.gcd S T).divisors,
      if Nat.Coprime d 6 then (μ d : ℤ) * (CBX i j (S / d) (T / d) g : ℤ) else 0 := by
  have hG : 0 < Nat.gcd S T := Nat.gcd_pos_of_pos_left _ hS
  rw [NijGB_EBX, moebius_count (EBX i j S T g) gt (Nat.gcd S T) hG]
  · refine sum_congr rfl (fun d hd => ?_)
    have hdG := Nat.dvd_of_mem_divisors hd
    split_ifs with hc
    · rw [scale_cardBX i j S T g d hc (dvd_trans hdG (Nat.gcd_dvd_left _ _))
        (dvd_trans hdG (Nat.gcd_dvd_right _ _)) (Nat.pos_of_mem_divisors hd), EBX_card]
    · rw [vanishBX i j S T g d hc]; simp
  · intro t ht
    simp only [EBX, mem_filter] at ht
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

end DodAngles.Lemma7iiiBX
