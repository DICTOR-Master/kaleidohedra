import Mathlib
import DodAngles.Lemma7X

/-!
# `N_{ij}(S, S′)` as an exact count of `c`

* `Nij_split`: `N_{ij}(S, S′) = Σ_{g ∣ 9} N_{ij}^g(S, gS′)`, where `N_{ij}^g(S, T)` counts the window triples of level
  `S` with `levA t = T`, content `g` and both side conditions.
* `NijG_eq`: when every common prime of `S` and `T` is 2 or 3, `N_{ij}^g(S, T)` is the number of
  `1 ≤ c ≤ mA(S, T − 3S)` with `QX i j S (T − 3S) g c`, a condition of period 54 in `c` that depends on `S`, `T`
  modulo 54 only (`Lemma7X`).

With Claude (Anthropic).
-/

open Finset

namespace DodAngles.NijEq

open DodAngles.Lemma7 DodAngles.Lemma7ii DodAngles.Lemma7X DodAngles.AnDef DodAngles.ZDiv HeptaFormula

/-- The count with content `g`. -/
def NijG (i j : Fin 5) (S T g : ℕ) : ℕ :=
  ((win S).filter (fun t => levA t = T ∧ cont (entA t) = g ∧ cond i t ∧ cond j (pA t))).card

lemma pA_facts (t : ℕ × ℕ × ℕ) (hw : W t) :
    0 < cont (entA t) ∧ cont (entA t) ∣ 3 * t.1 + 10 * t.2.2 ∧ cont (entA t) ∣ 3 * t.2.1 - 3 * t.2.2 ∧
      cont (entA t) ∣ 3 * t.2.1 - 2 * t.2.2 := by
  obtain ⟨h1, h3, hcb, -⟩ := hw
  have hd := cont_dvd (entA t)
  generalize cont (entA t) = g at hd ⊢
  obtain ⟨d1, d2, d3⟩ := hd
  simp only [entA] at d1 d2 d3
  have e2 : ((3 * t.2.1 - 3 * t.2.2 : ℕ) : ℤ) = 3 * (t.2.1 : ℤ) - 3 * t.2.2 := by
    rw [Nat.cast_sub (by omega)]; push_cast; ring
  have e3 : ((3 * t.2.1 - 2 * t.2.2 : ℕ) : ℤ) = 3 * (t.2.1 : ℤ) - 2 * t.2.2 := by
    rw [Nat.cast_sub (by omega)]; push_cast; ring
  have n1 : g ∣ 3 * t.1 + 10 * t.2.2 := by exact_mod_cast d1
  have n2 : g ∣ 3 * t.2.1 - 3 * t.2.2 := by rw [← Int.natCast_dvd_natCast, e2]; exact d2
  have n3 : g ∣ 3 * t.2.1 - 2 * t.2.2 := by rw [← Int.natCast_dvd_natCast, e3]; exact d3
  refine ⟨?_, n1, n2, n3⟩
  rcases Nat.eq_zero_or_pos g with rfl | h
  · rw [Nat.zero_dvd] at n1; omega
  · exact h

lemma pA_pos (t : ℕ × ℕ × ℕ) (hw : W t) : 1 ≤ (pA t).1 ∧ 1 ≤ (pA t).2.1 ∧ 1 ≤ (pA t).2.2 := by
  obtain ⟨hg, n1, n2, n3⟩ := pA_facts t hw
  obtain ⟨h1, h3, hcb, -⟩ := hw
  unfold pA
  exact ⟨Nat.div_pos (Nat.le_of_dvd (by omega) n1) hg, Nat.div_pos (Nat.le_of_dvd (by omega) n2) hg,
    Nat.div_pos (Nat.le_of_dvd (by omega) n3) hg⟩

lemma lev_pA_iff (t : ℕ × ℕ × ℕ) (hw : W t) (S' : ℕ) :
    lev (pA t) = S' ↔ levA t = cont (entA t) * S' := by
  obtain ⟨hg, n1, n2, n3⟩ := pA_facts t hw
  have hdv : cont (entA t) ∣ levA t := by
    obtain ⟨-, -, hcb, -⟩ := hw
    have := dvd_add (dvd_add n1 n2) n3
    rwa [show 3 * t.1 + 10 * t.2.2 + (3 * t.2.1 - 3 * t.2.2) + (3 * t.2.1 - 2 * t.2.2) = levA t by
      unfold levA; omega] at this
  unfold lev
  rw [pA_level t hw, Nat.div_eq_iff_eq_mul_left hg hdv, mul_comm]

lemma cond_iff (j : Fin 5) (x : ℕ × ℕ × ℕ) (h1 : 1 ≤ x.1) (h2 : 1 ≤ x.2.1) (h3 : 1 ≤ x.2.2) :
    ZDiv.cond j x ↔ sideZ j ((x.1 : ℤ), (x.2.1 : ℤ), (x.2.2 : ℤ)) := by
  obtain ⟨a, b, c⟩ := x
  unfold ZDiv.cond sideZ oneOdd odd1
  simp only at *
  constructor
  · rintro ⟨-, h⟩ hj; have := h hj; omega
  · intro h; exact ⟨fun _ => ⟨h1, h2, h3⟩, fun hj => by have := h hj; omega⟩

lemma pA_cast (a b c : ℕ) (hcb : c < b) :
    (((pA (a, b, c)).1 : ℤ), ((pA (a, b, c)).2.1 : ℤ), ((pA (a, b, c)).2.2 : ℤ)) =
      divg (cont (entA (a, b, c))) (eAZ ((a : ℤ), (b : ℤ), (c : ℤ))) := by
  simp only [pA, divg, eAZ, Prod.mk.injEq, Int.natCast_div]
  refine ⟨?_, ?_, ?_⟩ <;> congr 1 <;> omega

/-- **Split by the content.** -/
theorem Nij_split (i j : Fin 5) (S S' : ℕ) : Nij i j S S' = ∑ g ∈ Nat.divisors 9, NijG i j S (g * S') g := by
  unfold Nij NijG
  rw [card_eq_sum_card_fiberwise (f := fun t => cont (entA t)) (t := Nat.divisors 9)]
  · refine sum_congr rfl (fun g _ => ?_)
    rw [filter_filter]
    congr 1
    refine filter_congr (fun t ht => ?_)
    obtain ⟨-, h1, h3, hcb, hp⟩ := mem_win.1 ht
    have hw : W t := ⟨h1, h3, hcb, hp⟩
    rw [lev_pA_iff t hw]
    constructor
    · rintro ⟨⟨hc, hl, hc'⟩, rfl⟩; exact ⟨hl, rfl, hc, hc'⟩
    · rintro ⟨hl, rfl, hc, hc'⟩; exact ⟨⟨hc, hl, hc'⟩, rfl⟩
  · intro t ht
    simp only [coe_filter, Set.mem_setOf_eq, mem_coe] at ht ⊢
    exact Nat.mem_divisors.2 ⟨contA_dvd ht.1, by norm_num⟩

/-- **The exact count of `c`.** -/
theorem NijG_eq (i j : Fin 5) (S T g : ℕ) (hST : ∀ p, p.Prime → p ∣ S → p ∣ T → p = 2 ∨ p = 3) :
    NijG i j S T g = ((Icc 1 (mA S (T - 3 * S))).filter (QX i j S (T - 3 * S) g)).card := by
  unfold NijG
  set R := T - 3 * S with hR
  refine card_nbij' (fun t => t.2.2) (fun c => (S - (R - 2 * c) / 3 - c, (R - 2 * c) / 3, c)) ?_ ?_ ?_ ?_
  · intro t ht
    simp only [coe_filter, Set.mem_setOf_eq] at ht ⊢
    obtain ⟨hw, hl, hg, hci, hcj⟩ := ht
    have hwin := hw
    obtain ⟨hs, h1, h3, hcb, hp⟩ := mem_win.1 hw
    have hW : W t := ⟨h1, h3, hcb, hp⟩
    have hpos := pA_pos t hW
    obtain ⟨a, b, c⟩ := t
    simp only at hs h1 h3 hcb hp hl hg hpos ⊢
    unfold levA at hl; simp only at hl
    have hR' : 3 * b + 2 * c = R := by omega
    refine ⟨?_, ?_⟩
    · simp only [mem_Icc, mA]; omega
    · unfold QX Q
      rw [tZ_eq S R a b c hs hR']
      refine ⟨⟨by omega, ?_, (prim_iff S T hST a b c hs hl).1 hp⟩, ?_, ?_⟩
      · rw [← hg]
        exact (cont_eq_g9 _ (contA_dvd hwin)).symm
      · exact (cond_iff i (a, b, c) h1 (by dsimp only; omega) h3).1 hci
      · rw [← hg, ← pA_cast a b c hcb]
        exact (cond_iff j _ hpos.1 hpos.2.1 hpos.2.2).1 hcj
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
    have hp := (prim_iff S T hST a b c hs hT).2 ⟨hq2, hq3'⟩
    have hw : (a, b, c) ∈ win S := mem_win.2 ⟨hs, by dsimp only; omega, hc1, by dsimp only; omega, hp⟩
    have hW : W (a, b, c) := ⟨by dsimp only; omega, hc1, by dsimp only; omega, hp⟩
    have hgc : cont (entA (a, b, c)) = g := by rw [cont_eq_g9 _ (contA_dvd hw)]; exact hqg
    have hpos := pA_pos _ hW
    refine ⟨hw, hT, hgc, (cond_iff i (a, b, c) (by dsimp only; omega) (by dsimp only; omega) hc1).2 hsi, ?_⟩
    refine (cond_iff j _ hpos.1 hpos.2.1 hpos.2.2).2 ?_
    rw [pA_cast a b c (by omega), hgc]
    exact hsj
  · intro t ht
    simp only [coe_filter, Set.mem_setOf_eq] at ht
    obtain ⟨hw, hl, -⟩ := ht
    obtain ⟨hs, -, -, -, -⟩ := mem_win.1 hw
    obtain ⟨a, b, c⟩ := t
    simp only at hs hl ⊢
    unfold levA at hl; simp only at hl
    simp only [Prod.mk.injEq]
    refine ⟨?_, ?_, trivial⟩ <;> omega
  · intro c _
    rfl

end DodAngles.NijEq
