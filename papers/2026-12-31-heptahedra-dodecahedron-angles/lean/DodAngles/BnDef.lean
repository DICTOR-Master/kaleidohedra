import Mathlib
import DodAngles.ZDiv

/-!
# The golden count `B(n)`, its split by pairs of forms, and `Z^B_{ij}(n)` as a divisor sum

As `AnDef` and `ZDiv` for the map `B t = (4a + 10c, a + 3b − 2c, 3b − 3c)`, partner `pB t = Bt / cont(Bt)` of level
`levB t / cont(Bt)`, `levB = 5a + 6b + 5c`, content dividing 18. `B(n)` counts the window triples present with their
partners (`Bcnt`); `Z^B_{ij}(n)` those present through `ℓᵢ` and `ℓⱼ`. A partner of level at most 3 has
`5a + 6b + 5c < 72`, at most `15³` triples, so `B(n) ≤ Σ_{i,j} Z^B_{ij}(n) ≤ B(n) + 13500` (`B_split`); and
`Z^B_{ij}(n) = Σ_{S ∣ ℓᵢ(n)} Σ_{S′ ∣ ℓⱼ(n)} N^B_{ij}(S, S′)` (`ZB_eq`).

With Claude (Anthropic).
-/

open Finset

namespace DodAngles.BnDef

open DodAngles.Lemma7 DodAngles.AnDef DodAngles.ZDiv HeptaFormula

/-- The partner under `B`. -/
def pB (t : ℕ × ℕ × ℕ) : ℕ × ℕ × ℕ :=
  ((4 * t.1 + 10 * t.2.2) / cont (entB t), (t.1 + 3 * t.2.1 - 2 * t.2.2) / cont (entB t),
    (3 * t.2.1 - 3 * t.2.2) / cont (entB t))

/-- **`B(n)`.** -/
def Bcnt (n : ℕ) : ℕ := ∑ t ∈ AnDef.box n, if W t ∧ pres n t ∧ pres n (pB t) then 1 else 0

/-- **`Z^B_{ij}(n)`.** -/
def ZB (i j : Fin 5) (n : ℕ) : ℕ := ∑ t ∈ AnDef.box n, if W t ∧ P i n t ∧ P j n (pB t) then 1 else 0

/-- The level of the partner is the partner sum divided by the content. -/
lemma pB_level (t : ℕ × ℕ × ℕ) (hw : W t) :
    (pB t).1 + (pB t).2.1 + (pB t).2.2 = levB t / cont (entB t) := by
  obtain ⟨h1, h3, hcb, -⟩ := hw
  have hd := cont_dvd (entB t)
  unfold pB levB
  generalize cont (entB t) = g at hd ⊢
  obtain ⟨d1, d2, d3⟩ := hd
  simp only [entB] at d1 d2 d3
  have e2 : ((t.1 + 3 * t.2.1 - 2 * t.2.2 : ℕ) : ℤ) = (t.1 : ℤ) + 3 * t.2.1 - 2 * t.2.2 := by
    rw [Nat.cast_sub (by omega)]; push_cast; ring
  have n1 : g ∣ 4 * t.1 + 10 * t.2.2 := by exact_mod_cast d1
  have n2 : g ∣ t.1 + 3 * t.2.1 - 2 * t.2.2 := by rw [← Int.natCast_dvd_natCast, e2]; exact d2
  dsimp only
  rw [← Nat.add_div_of_dvd_right n1, ← Nat.add_div_of_dvd_right (dvd_add n1 n2)]
  congr 1; omega

/-- **`B(n) ≤ Σ Z ≤ B(n) + 13500`.** -/
theorem B_split (n : ℕ) : Bcnt n ≤ ∑ i : Fin 5, ∑ j : Fin 5, ZB i j n ∧
    ∑ i : Fin 5, ∑ j : Fin 5, ZB i j n ≤ Bcnt n + 13500 := by
  have hsum : ∑ i : Fin 5, ∑ j : Fin 5, ZB i j n =
      ∑ t ∈ AnDef.box n, if W t then cntP n t * cntP n (pB t) else 0 := by
    have hc : ∑ i : Fin 5, ∑ j : Fin 5, ZB i j n = ∑ i : Fin 5, ∑ t ∈ AnDef.box n, ∑ j : Fin 5,
        (if W t ∧ P i n t ∧ P j n (pB t) then 1 else 0) := by
      unfold ZB; exact sum_congr rfl (fun i _ => sum_comm)
    rw [hc, sum_comm]
    refine sum_congr rfl (fun t _ => ?_)
    rw [← sum_ite_P, ← sum_ite_P, sum_mul_sum]
    split_ifs with hw
    · refine sum_congr rfl (fun i _ => sum_congr rfl (fun j _ => ?_))
      by_cases hi : P i n t <;> by_cases hj : P j n (pB t) <;> simp [hw, hi, hj]
    · simp [hw]
  -- pointwise bounds
  have hpt : ∀ t ∈ AnDef.box n, (if W t ∧ pres n t ∧ pres n (pB t) then 1 else 0) ≤
      (if W t then cntP n t * cntP n (pB t) else 0) ∧
      (if W t then cntP n t * cntP n (pB t) else 0) ≤ (if W t ∧ pres n t ∧ pres n (pB t) then 1 else 0) +
        (if t ∈ range 15 ×ˢ range 15 ×ˢ range 15 then 4 else 0) := by
    intro t _
    by_cases hw : W t
    · have hS : 4 ≤ t.1 + t.2.1 + t.2.2 := by obtain ⟨h1, h3, hcb, -⟩ := hw; omega
      have c1 := cntP_le_one n t hS
      have c5 := cntP_le_five n (pB t)
      have p1 := cntP_pos n t
      have p2 := cntP_pos n (pB t)
      simp only [hw, true_and, if_true]
      by_cases ht : pres n t <;> by_cases ht' : pres n (pB t)
      · have e1 : cntP n t = 1 := by have := p1.2 ht; omega
        rw [e1, one_mul, if_pos ⟨ht, ht'⟩]
        refine ⟨by have := p2.2 ht'; omega, ?_⟩
        by_cases hsmall : 4 ≤ (pB t).1 + (pB t).2.1 + (pB t).2.2
        · have := cntP_le_one n (pB t) hsmall; split_ifs <;> omega
        · -- a partner of level ≤ 3: `t` lies in the small box
          have hl := pB_level t hw
          have hg := Nat.le_of_dvd (by norm_num) (contB_dvd (S := t.1 + t.2.1 + t.2.2) (mem_win.2 ⟨rfl, hw⟩))
          have hg0 : 0 < cont (entB t) := contB_pos (S := t.1 + t.2.1 + t.2.2) (mem_win.2 ⟨rfl, hw⟩)
          have hlev : levB t < 4 * cont (entB t) := by
            have := (Nat.div_lt_iff_lt_mul hg0).1 (show levB t / cont (entB t) < 4 by omega)
            linarith [this]
          unfold levB at hlev
          have hin : t ∈ range 15 ×ˢ range 15 ×ˢ range 15 := by
            simp only [mem_product, mem_range]; omega
          rw [if_pos hin]; omega
      · rw [if_neg (fun h => ht' h.2)]
        have : cntP n (pB t) = 0 := by by_contra h; exact ht' (p2.1 (by omega))
        rw [this]; simp
      · rw [if_neg (fun h => ht h.1)]
        have : cntP n t = 0 := by by_contra h; exact ht (p1.1 (by omega))
        rw [this]; simp
      · rw [if_neg (fun h => ht h.1)]
        have : cntP n t = 0 := by by_contra h; exact ht (p1.1 (by omega))
        rw [this]; simp
    · simp [hw]
  rw [hsum]
  unfold Bcnt
  constructor
  · exact sum_le_sum fun t ht => (hpt t ht).1
  · calc ∑ t ∈ AnDef.box n, (if W t then cntP n t * cntP n (pB t) else 0)
        ≤ ∑ t ∈ AnDef.box n, ((if W t ∧ pres n t ∧ pres n (pB t) then 1 else 0) +
            (if t ∈ range 15 ×ˢ range 15 ×ˢ range 15 then 4 else 0)) := sum_le_sum fun t ht => (hpt t ht).2
      _ = (∑ t ∈ AnDef.box n, if W t ∧ pres n t ∧ pres n (pB t) then 1 else 0) +
            ∑ t ∈ AnDef.box n, (if t ∈ range 15 ×ˢ range 15 ×ˢ range 15 then 4 else 0) := sum_add_distrib
      _ ≤ _ := by
        gcongr
        rw [← sum_filter]
        calc ∑ _t ∈ (AnDef.box n).filter (fun t => t ∈ range 15 ×ˢ range 15 ×ˢ range 15), 4
            = 4 * ((AnDef.box n).filter (fun t => t ∈ range 15 ×ˢ range 15 ×ˢ range 15)).card := by
              rw [sum_const, smul_eq_mul, mul_comm]
          _ ≤ 4 * (range 15 ×ˢ range 15 ×ˢ range 15).card := by
              gcongr; intro t ht; exact (mem_filter.1 ht).2
          _ = 13500 := by simp

/-- **`N^B_{ij}(S, S′)`.** -/
def NijB (i j : Fin 5) (S S' : ℕ) : ℕ :=
  ((win S).filter (fun t => cond i t ∧ lev (pB t) = S' ∧ cond j (pB t))).card

/-- **`Z^B_{ij}(n)` as a divisor sum.** -/
theorem ZB_eq (i j : Fin 5) (n : ℕ) (hn : 1 ≤ n) :
    ZB i j n = ∑ S ∈ (lf i n).divisors, ∑ S' ∈ (lf j n).divisors, NijB i j S S' := by
  unfold ZB
  rw [← card_filter]
  rw [card_eq_sum_card_fiberwise (f := fun t => (lev t, lev (pB t)))
    (t := (lf i n).divisors ×ˢ (lf j n).divisors)]
  · rw [sum_product]
    refine sum_congr rfl (fun S hS => sum_congr rfl (fun S' hS' => ?_))
    have hSd := Nat.dvd_of_mem_divisors hS
    have hSle := le_trans (Nat.le_of_dvd (lf_pos i n hn) hSd) (lf_le i n)
    unfold NijB
    congr 1
    ext t
    simp only [mem_filter, Prod.mk.injEq, AnDef.box, mem_product, mem_range]
    constructor
    · rintro ⟨⟨-, hw, hP, hP'⟩, hl, hl'⟩
      refine ⟨hl ▸ (W_iff_win t).1 hw, hP.2, hl', hP'.2⟩
    · rintro ⟨hw, hc, hl', hc'⟩
      obtain ⟨hs, -⟩ := mem_win.1 hw
      have hl : lev t = S := hs
      refine ⟨⟨⟨by unfold lev at hl; omega, by unfold lev at hl; omega, by unfold lev at hl; omega⟩,
        (W_iff_win t).2 (hl ▸ hw), ⟨(show lev t ∣ lf i n from hl ▸ hSd), hc⟩, ⟨(show lev (pB t) ∣ lf j n from hl' ▸ Nat.dvd_of_mem_divisors hS'), hc'⟩⟩, hl, hl'⟩
  · intro t ht
    simp only [coe_filter, Set.mem_setOf_eq, mem_coe, mem_product, Nat.mem_divisors] at ht ⊢
    obtain ⟨-, -, hP, hP'⟩ := ht
    exact ⟨⟨hP.1, (lf_pos i n hn).ne'⟩, ⟨hP'.1, (lf_pos j n hn).ne'⟩⟩

end DodAngles.BnDef
