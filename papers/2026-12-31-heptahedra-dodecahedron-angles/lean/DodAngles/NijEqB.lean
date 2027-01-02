import Mathlib
import DodAngles.Lemma7BX
import DodAngles.NijEq

/-!
# `N^B_{ij}(S, S′)` as an exact count of `c`

* `NijB_split`: `N^B_{ij}(S, S′) = Σ_{g ∣ 18} N^{B,g}_{ij}(S, gS′)`, where `N^{B,g}_{ij}(S, T)` counts the window
  triples of level `S` with `levB t = T`, content `g` and both side conditions.
* `NijGB_eq`: when every common prime of `S` and `T` is 2 or 3, `N^{B,g}_{ij}(S, T)` is the number of
  `1 ≤ c ≤ mB(S, T − 5S)` with `QBX i j S (T − 5S) g c`.

With Claude (Anthropic).
-/

open Finset

namespace DodAngles.NijEqB

open DodAngles.Lemma7 DodAngles.Lemma7ii DodAngles.Lemma7iiB DodAngles.Lemma7X DodAngles.Lemma7BX DodAngles.AnDef
  DodAngles.ZDiv DodAngles.NijEq DodAngles.BnDef HeptaFormula

/-- The count with content `g`, map `B`. -/
def NijGB (i j : Fin 5) (S T g : ℕ) : ℕ :=
  ((win S).filter (fun t => levB t = T ∧ cont (entB t) = g ∧ ZDiv.cond i t ∧ ZDiv.cond j (pB t))).card

lemma pB_facts (t : ℕ × ℕ × ℕ) (hw : W t) :
    0 < cont (entB t) ∧ cont (entB t) ∣ 4 * t.1 + 10 * t.2.2 ∧ cont (entB t) ∣ t.1 + 3 * t.2.1 - 2 * t.2.2 ∧
      cont (entB t) ∣ 3 * t.2.1 - 3 * t.2.2 := by
  obtain ⟨h1, h3, hcb, -⟩ := hw
  have hd := cont_dvd (entB t)
  generalize cont (entB t) = g at hd ⊢
  obtain ⟨d1, d2, d3⟩ := hd
  simp only [entB] at d1 d2 d3
  have e2 : ((t.1 + 3 * t.2.1 - 2 * t.2.2 : ℕ) : ℤ) = (t.1 : ℤ) + 3 * t.2.1 - 2 * t.2.2 := by
    rw [Nat.cast_sub (by omega)]; push_cast; ring
  have e3 : ((3 * t.2.1 - 3 * t.2.2 : ℕ) : ℤ) = 3 * (t.2.1 : ℤ) - 3 * t.2.2 := by
    rw [Nat.cast_sub (by omega)]; push_cast; ring
  have n1 : g ∣ 4 * t.1 + 10 * t.2.2 := by exact_mod_cast d1
  have n2 : g ∣ t.1 + 3 * t.2.1 - 2 * t.2.2 := by rw [← Int.natCast_dvd_natCast, e2]; exact d2
  have n3 : g ∣ 3 * t.2.1 - 3 * t.2.2 := by rw [← Int.natCast_dvd_natCast, e3]; exact d3
  refine ⟨?_, n1, n2, n3⟩
  rcases Nat.eq_zero_or_pos g with rfl | h
  · rw [Nat.zero_dvd] at n1; omega
  · exact h

lemma pB_pos (t : ℕ × ℕ × ℕ) (hw : W t) : 1 ≤ (pB t).1 ∧ 1 ≤ (pB t).2.1 ∧ 1 ≤ (pB t).2.2 := by
  obtain ⟨hg, n1, n2, n3⟩ := pB_facts t hw
  obtain ⟨h1, h3, hcb, -⟩ := hw
  unfold pB
  exact ⟨Nat.div_pos (Nat.le_of_dvd (by omega) n1) hg, Nat.div_pos (Nat.le_of_dvd (by omega) n2) hg,
    Nat.div_pos (Nat.le_of_dvd (by omega) n3) hg⟩

lemma lev_pB_iff (t : ℕ × ℕ × ℕ) (hw : W t) (S' : ℕ) :
    lev (pB t) = S' ↔ levB t = cont (entB t) * S' := by
  obtain ⟨hg, n1, n2, n3⟩ := pB_facts t hw
  have hdv : cont (entB t) ∣ levB t := by
    obtain ⟨-, -, hcb, -⟩ := hw
    have := dvd_add (dvd_add n1 n2) n3
    rwa [show 4 * t.1 + 10 * t.2.2 + (t.1 + 3 * t.2.1 - 2 * t.2.2) + (3 * t.2.1 - 3 * t.2.2) = levB t by
      unfold levB; omega] at this
  unfold lev
  rw [pB_level t hw, Nat.div_eq_iff_eq_mul_left hg hdv, mul_comm]

lemma pB_cast (a b c : ℕ) (hcb : c < b) :
    (((pB (a, b, c)).1 : ℤ), ((pB (a, b, c)).2.1 : ℤ), ((pB (a, b, c)).2.2 : ℤ)) =
      divg (cont (entB (a, b, c))) (eBZ ((a : ℤ), (b : ℤ), (c : ℤ))) := by
  simp only [pB, divg, eBZ, Prod.mk.injEq, Int.natCast_div]
  refine ⟨?_, ?_, ?_⟩ <;> congr 1 <;> omega

/-- **Split by the content.** -/
theorem NijB_split (i j : Fin 5) (S S' : ℕ) :
    NijB i j S S' = ∑ g ∈ Nat.divisors 18, NijGB i j S (g * S') g := by
  unfold NijB NijGB
  rw [card_eq_sum_card_fiberwise (f := fun t => cont (entB t)) (t := Nat.divisors 18)]
  · refine sum_congr rfl (fun g _ => ?_)
    rw [filter_filter]
    congr 1
    refine filter_congr (fun t ht => ?_)
    obtain ⟨-, h1, h3, hcb, hp⟩ := mem_win.1 ht
    have hw : W t := ⟨h1, h3, hcb, hp⟩
    rw [lev_pB_iff t hw]
    constructor
    · rintro ⟨⟨hc, hl, hc'⟩, rfl⟩; exact ⟨hl, rfl, hc, hc'⟩
    · rintro ⟨hl, rfl, hc, hc'⟩; exact ⟨⟨hc, hl, hc'⟩, rfl⟩
  · intro t ht
    simp only [coe_filter, Set.mem_setOf_eq, mem_coe] at ht ⊢
    exact Nat.mem_divisors.2 ⟨contB_dvd ht.1, by norm_num⟩

/-- **The exact count of `c`, map `B`.** -/
theorem NijGB_eq (i j : Fin 5) (S T g : ℕ) (hST : ∀ p, p.Prime → p ∣ S → p ∣ T → p = 2 ∨ p = 3) :
    NijGB i j S T g = ((Icc 1 (mB S (T - 5 * S))).filter (QBX i j S (T - 5 * S) g)).card := by
  unfold NijGB
  set R := T - 5 * S with hR
  refine card_nbij' (fun t => t.2.2) (fun c => (S - R - c, R, c)) ?_ ?_ ?_ ?_
  · intro t ht
    simp only [coe_filter, Set.mem_setOf_eq] at ht ⊢
    obtain ⟨hw, hl, hg, hci, hcj⟩ := ht
    have hwin := hw
    obtain ⟨hs, h1, h3, hcb, hp⟩ := mem_win.1 hw
    have hW : W t := ⟨h1, h3, hcb, hp⟩
    have hpos := pB_pos t hW
    obtain ⟨a, b, c⟩ := t
    simp only at hs h1 h3 hcb hp hl hg hpos ⊢
    unfold levB at hl; simp only at hl
    have hR' : b = R := by omega
    refine ⟨?_, ?_⟩
    · simp only [mem_Icc, mB]; omega
    · unfold QBX QB
      rw [tB_eq S R a b c hs hR']
      refine ⟨⟨?_, (prim_iffB S T hST a b c hs hl).1 hp⟩, ?_, ?_⟩
      · rw [← hg]
        exact (cont_eq_g18 _ (contB_dvd hwin)).symm
      · exact (cond_iff i (a, b, c) h1 (by dsimp only; omega) h3).1 hci
      · rw [← hg, ← pB_cast a b c hcb]
        exact (cond_iff j _ hpos.1 hpos.2.1 hpos.2.2).1 hcj
  · intro c hc
    simp only [coe_filter, Set.mem_setOf_eq, mem_Icc, mB] at hc ⊢
    obtain ⟨⟨hc1, hcm⟩, ⟨hqg, hq2, hq3⟩, hsi, hsj⟩ := hc
    set a := S - R - c with ha
    have hs : a + R + c = S := by omega
    have hT : 5 * a + 6 * R + 5 * c = T := by omega
    rw [tB_eq S R a R c hs rfl] at hqg hq2 hq3 hsi hsj
    have hp := (prim_iffB S T hST a R c hs hT).2 ⟨hq2, hq3⟩
    have hw : (a, R, c) ∈ win S := mem_win.2 ⟨hs, by dsimp only; omega, hc1, by dsimp only; omega, hp⟩
    have hW : W (a, R, c) := ⟨by dsimp only; omega, hc1, by dsimp only; omega, hp⟩
    have hgc : cont (entB (a, R, c)) = g := by rw [cont_eq_g18 _ (contB_dvd hw)]; exact hqg
    have hpos := pB_pos _ hW
    refine ⟨hw, hT, hgc, (cond_iff i (a, R, c) (by dsimp only; omega) (by dsimp only; omega) hc1).2 hsi, ?_⟩
    refine (cond_iff j _ hpos.1 hpos.2.1 hpos.2.2).2 ?_
    rw [pB_cast a R c (by omega), hgc]
    exact hsj
  · intro t ht
    simp only [coe_filter, Set.mem_setOf_eq] at ht
    obtain ⟨hw, hl, -⟩ := ht
    obtain ⟨hs, -, -, -, -⟩ := mem_win.1 hw
    obtain ⟨a, b, c⟩ := t
    simp only at hs hl ⊢
    unfold levB at hl; simp only at hl
    simp only [Prod.mk.injEq]
    refine ⟨?_, ?_, trivial⟩ <;> omega
  · intro c _
    rfl

end DodAngles.NijEqB
