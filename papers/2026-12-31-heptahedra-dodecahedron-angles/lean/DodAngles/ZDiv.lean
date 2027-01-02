import Mathlib
import DodAngles.AnDef

/-!
# Lemma 8, step 1: `Z_{ij}(n)` as a divisor sum

`N_{ij}(S, S′)` counts the window triples of level `S` that satisfy the side condition of the form `ℓᵢ` (all entries
positive for `ℓ₂`, exactly one odd entry for `ℓ₃, ℓ₄`) and whose partner has level `S′` and satisfies the side
condition of `ℓⱼ`. For `n ≥ 1`, `Z_{ij}(n) = Σ_{S ∣ ℓᵢ(n)} Σ_{S′ ∣ ℓⱼ(n)} N_{ij}(S, S′)` (`Z_eq`), and, by the
cofactors `e = ℓᵢ(n)/S`, `e′ = ℓⱼ(n)/S′`, `Z_{ij}(n) = Σ_{e ∣ ℓᵢ(n)} Σ_{e′ ∣ ℓⱼ(n)} N_{ij}(ℓᵢ(n)/e, ℓⱼ(n)/e′)`
(`Z_eq_cof`).

With Claude (Anthropic).
-/

open Finset

namespace DodAngles.ZDiv

open DodAngles.Lemma7 DodAngles.AnDef HeptaFormula

/-- The side condition of the form `ℓᵢ`. -/
def cond (i : Fin 5) (t : ℕ × ℕ × ℕ) : Prop :=
  (i = 2 → 1 ≤ t.1 ∧ 1 ≤ t.2.1 ∧ 1 ≤ t.2.2) ∧ (3 ≤ i.val → odd1 t.1 t.2.1 t.2.2)

instance (i : Fin 5) (t : ℕ × ℕ × ℕ) : Decidable (cond i t) := by unfold cond odd1; infer_instance

/-- The level. -/
def lev (t : ℕ × ℕ × ℕ) : ℕ := t.1 + t.2.1 + t.2.2

/-- **`N_{ij}(S, S′)`.** -/
def Nij (i j : Fin 5) (S S' : ℕ) : ℕ :=
  ((win S).filter (fun t => cond i t ∧ lev (pA t) = S' ∧ cond j (pA t))).card

lemma P_iff (i : Fin 5) (n : ℕ) (t : ℕ × ℕ × ℕ) : P i n t ↔ lev t ∣ lf i n ∧ cond i t := Iff.rfl

lemma lf_pos (i : Fin 5) (n : ℕ) (hn : 1 ≤ n) : 0 < lf i n := by fin_cases i <;> simp [lf] <;> omega

lemma lf_le (i : Fin 5) (n : ℕ) : lf i n ≤ 2 * n + 3 := by fin_cases i <;> simp [lf] <;> omega

lemma W_iff_win (t : ℕ × ℕ × ℕ) : W t ↔ t ∈ win (lev t) := by
  rw [mem_win]; unfold W lev
  constructor
  · rintro ⟨h1, h2, h3, h4⟩; exact ⟨rfl, h1, h2, h3, h4⟩
  · rintro ⟨-, h1, h2, h3, h4⟩; exact ⟨h1, h2, h3, h4⟩

/-- **`Z_{ij}(n)` as a divisor sum.** -/
theorem Z_eq (i j : Fin 5) (n : ℕ) (hn : 1 ≤ n) :
    Z i j n = ∑ S ∈ (lf i n).divisors, ∑ S' ∈ (lf j n).divisors, Nij i j S S' := by
  unfold Z
  rw [← card_filter]
  rw [card_eq_sum_card_fiberwise (f := fun t => (lev t, lev (pA t)))
    (t := (lf i n).divisors ×ˢ (lf j n).divisors)]
  · rw [sum_product]
    refine sum_congr rfl (fun S hS => sum_congr rfl (fun S' hS' => ?_))
    have hSd := Nat.dvd_of_mem_divisors hS
    have hSle := le_trans (Nat.le_of_dvd (lf_pos i n hn) hSd) (lf_le i n)
    unfold Nij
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
        (W_iff_win t).2 (hl ▸ hw), ⟨(show lev t ∣ lf i n from hl ▸ hSd), hc⟩, ⟨(show lev (pA t) ∣ lf j n from hl' ▸ Nat.dvd_of_mem_divisors hS'), hc'⟩⟩, hl, hl'⟩
  · intro t ht
    simp only [coe_filter, Set.mem_setOf_eq, mem_coe, mem_product, Nat.mem_divisors] at ht ⊢
    obtain ⟨-, -, hP, hP'⟩ := ht
    exact ⟨⟨hP.1, (lf_pos i n hn).ne'⟩, ⟨hP'.1, (lf_pos j n hn).ne'⟩⟩

/-- **`Z_{ij}(n)` by cofactors.** -/
theorem Z_eq_cof (i j : Fin 5) (n : ℕ) (hn : 1 ≤ n) :
    Z i j n = ∑ e ∈ (lf i n).divisors, ∑ e' ∈ (lf j n).divisors, Nij i j (lf i n / e) (lf j n / e') := by
  rw [Z_eq i j n hn, ← Nat.sum_div_divisors]
  refine sum_congr rfl (fun e _ => ?_)
  rw [← Nat.sum_div_divisors]

end DodAngles.ZDiv
