import Mathlib
import DodAngles.BnDef
import DodAngles.Lemma7X
import DodAngles.Lemma7iiB

/-!
# Lemma 7(ii) for `B` with the side conditions of the forms

As `Lemma7X` for the map `B`: to the condition `QB` of `Lemma7iiB` add the side conditions, on `t` modulo 2 and on
`Bt/g` modulo 2 (`g ∣ 18`). Shifts of `t` by multiples of 36 move `Bt` by multiples of 36, enough for division by
`g` and parity, so `QBX` has period 36 in `c` (`QBX_per`) and depends on `S`, `R` modulo 36 only (`QBX_mod`).

With Claude (Anthropic).
-/

open Finset

namespace DodAngles.Lemma7BX

open DodAngles.Lemma7 DodAngles.Lemma7ii DodAngles.Lemma7iiB DodAngles.Lemma7X DodAngles.AnDef DodAngles.ZDiv
  HeptaFormula

/-- **The condition on `c` with the side conditions, map `B`.** -/
def QBX (i j : Fin 5) (S R g c : ℕ) : Prop :=
  QB S R g c ∧ sideZ i (tB S R c) ∧ sideZ j (divg g (eBZ (tB S R c)))

instance (i j : Fin 5) (S R g c : ℕ) : Decidable (QBX i j S R g c) := by unfold QBX; infer_instance

lemma g18_mem (e : ℤ × ℤ × ℤ) : g18 e = 1 ∨ g18 e = 2 ∨ g18 e = 3 ∨ g18 e = 6 ∨ g18 e = 9 ∨ g18 e = 18 := by
  unfold g18; split_ifs <;> simp

lemma eBZ_shift (x y : ℤ × ℤ × ℤ) (d1 : 36 ∣ y.1 - x.1) (d2 : 36 ∣ y.2.1 - x.2.1) (d3 : 36 ∣ y.2.2 - x.2.2) :
    36 ∣ (eBZ y).1 - (eBZ x).1 ∧ 36 ∣ (eBZ y).2.1 - (eBZ x).2.1 ∧ 36 ∣ (eBZ y).2.2 - (eBZ x).2.2 := by
  obtain ⟨x1, x2, x3⟩ := x; obtain ⟨y1, y2, y3⟩ := y
  simp only [eBZ] at *
  refine ⟨?_, ?_, ?_⟩ <;> omega

lemma divg_side36 (j : Fin 5) (g : ℕ) (hg : g = 1 ∨ g = 2 ∨ g = 3 ∨ g = 6 ∨ g = 9 ∨ g = 18) (e f : ℤ × ℤ × ℤ)
    (d1 : 36 ∣ f.1 - e.1) (d2 : 36 ∣ f.2.1 - e.2.1) (d3 : 36 ∣ f.2.2 - e.2.2) :
    sideZ j (divg g f) ↔ sideZ j (divg g e) := by
  unfold sideZ oneOdd divg
  obtain ⟨e1, e2, e3⟩ := e; obtain ⟨f1, f2, f3⟩ := f
  simp only at *
  rcases hg with rfl | rfl | rfl | rfl | rfl | rfl <;> push_cast <;>
    (constructor <;> intro h hj <;> have := h hj <;> omega)

lemma QBX_congr (i j : Fin 5) (g S R c S' R' c' : ℕ) (d1 : 36 ∣ (tB S' R' c').1 - (tB S R c).1)
    (d2 : 36 ∣ (tB S' R' c').2.1 - (tB S R c).2.1) (d3 : 36 ∣ (tB S' R' c').2.2 - (tB S R c).2.2) :
    QBX i j S R g c ↔ QBX i j S' R' g c' := by
  have e1 : (18 : ℤ) ∣ (tB S' R' c').1 - (tB S R c).1 := dvd_trans (by norm_num) d1
  have e2 : (18 : ℤ) ∣ (tB S' R' c').2.1 - (tB S R c).2.1 := dvd_trans (by norm_num) d2
  have e3 : (18 : ℤ) ∣ (tB S' R' c').2.2 - (tB S R c).2.2 := dvd_trans (by norm_num) d3
  have hQ := QB_congr g S R c S' R' c' e1 e2 e3
  unfold QBX
  by_cases hq : QB S R g c
  · have hg : g = 1 ∨ g = 2 ∨ g = 3 ∨ g = 6 ∨ g = 9 ∨ g = 18 := hq.1 ▸ g18_mem _
    have hs := side_shift i _ _ e1 e2 e3
    have he := eBZ_shift _ _ d1 d2 d3
    have hd := divg_side36 j g hg _ _ he.1 he.2.1 he.2.2
    rw [hs, hd]
    exact and_congr_left' hQ
  · have hq' : ¬ QB S' R' g c' := fun h => hq (hQ.2 h)
    simp only [hq, hq', false_and]

lemma QBX_per (i j : Fin 5) (S R g c : ℕ) : QBX i j S R g (c + 36) ↔ QBX i j S R g c :=
  (QBX_congr i j g S R c S R (c + 36) (by simp only [tB]; push_cast; omega) (by simp only [tB]; omega)
    (by simp only [tB]; push_cast; omega)).symm

lemma QBX_addS (i j : Fin 5) (S R g c k : ℕ) : QBX i j (S + 36 * k) R g c ↔ QBX i j S R g c :=
  (QBX_congr i j g S R c (S + 36 * k) R c (by simp only [tB]; push_cast; omega) (by simp only [tB]; omega)
    (by simp only [tB]; omega)).symm

lemma QBX_addR (i j : Fin 5) (S R g c k : ℕ) : QBX i j S (R + 36 * k) g c ↔ QBX i j S R g c :=
  (QBX_congr i j g S R c S (R + 36 * k) c (by simp only [tB]; push_cast; omega)
    (by simp only [tB]; push_cast; omega) (by simp only [tB]; omega)).symm

/-- **`QBX` depends on `S`, `R` only modulo 36.** -/
theorem QBX_mod (i j : Fin 5) (S R g c : ℕ) : QBX i j S R g c ↔ QBX i j (S % 36) (R % 36) g c := by
  conv_lhs => rw [← Nat.mod_add_div S 36, ← Nat.mod_add_div R 36]
  rw [QBX_addS, QBX_addR]

end DodAngles.Lemma7BX
