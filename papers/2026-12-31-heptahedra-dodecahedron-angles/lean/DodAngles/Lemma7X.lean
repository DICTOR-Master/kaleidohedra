import Mathlib
import DodAngles.ZDiv
import DodAngles.Lemma7ii

/-!
# Lemma 7(ii) with the side conditions of the forms

For the forms `ℓ₃ = 2n + 1`, `ℓ₄ = 2n + 3` a ray must have exactly one odd entry (`odd1`); for a window triple
(all entries positive) this is a condition modulo 2 on `t`, and on the partner `At/g` a condition on `At`
modulo `2g`. Adding both to the condition `Q` of `Lemma7ii` keeps the period 54 in `c` (`QX_per`) and the
dependence on `S`, `R` modulo 54 only (`QX_mod`), since every shift moves `t` by multiples of 18. Then, when every
common prime of `S` and `S′` is 2 or 3,

`N_{ij}(S, S′) = Σ_{g ∣ 9} #{1 ≤ c ≤ mA(S, gS′ − 3S) : QX i j S (gS′ − 3S) g c}` (`Nij_eq`).

With Claude (Anthropic).
-/

open Finset

namespace DodAngles.Lemma7X

open DodAngles.Lemma7 DodAngles.Lemma7ii DodAngles.AnDef DodAngles.ZDiv HeptaFormula

/-- Exactly one odd entry. -/
def oneOdd (x : ℤ × ℤ × ℤ) : Prop :=
  (x.1 % 2 = 1 ∧ x.2.1 % 2 = 0 ∧ x.2.2 % 2 = 0) ∨ (x.1 % 2 = 0 ∧ x.2.1 % 2 = 1 ∧ x.2.2 % 2 = 0) ∨
    (x.1 % 2 = 0 ∧ x.2.1 % 2 = 0 ∧ x.2.2 % 2 = 1)

instance (x : ℤ × ℤ × ℤ) : Decidable (oneOdd x) := by unfold oneOdd; infer_instance

/-- The side condition of `ℓᵢ` on an integer triple. -/
def sideZ (i : Fin 5) (x : ℤ × ℤ × ℤ) : Prop := 3 ≤ i.val → oneOdd x

instance (i : Fin 5) (x : ℤ × ℤ × ℤ) : Decidable (sideZ i x) := by unfold sideZ; infer_instance

/-- Division of the entries by `g`. -/
def divg (g : ℕ) (e : ℤ × ℤ × ℤ) : ℤ × ℤ × ℤ := (e.1 / g, e.2.1 / g, e.2.2 / g)

/-- **The condition on `c` with the side conditions.** -/
def QX (i j : Fin 5) (S R g c : ℕ) : Prop :=
  Q S R g c ∧ sideZ i (tZ S R c) ∧ sideZ j (divg g (eAZ (tZ S R c)))

instance (i j : Fin 5) (S R g c : ℕ) : Decidable (QX i j S R g c) := by unfold QX; infer_instance

lemma g9_mem (e : ℤ × ℤ × ℤ) : g9 e = 1 ∨ g9 e = 3 ∨ g9 e = 9 := by
  unfold g9; split_ifs <;> simp

lemma side_shift (i : Fin 5) (x y : ℤ × ℤ × ℤ) (d1 : 18 ∣ y.1 - x.1) (d2 : 18 ∣ y.2.1 - x.2.1)
    (d3 : 18 ∣ y.2.2 - x.2.2) : sideZ i y ↔ sideZ i x := by
  unfold sideZ oneOdd
  obtain ⟨x1, x2, x3⟩ := x; obtain ⟨y1, y2, y3⟩ := y
  simp only at *
  constructor <;> intro h hi <;> have := h hi <;> omega

lemma eAZ_shift (x y : ℤ × ℤ × ℤ) (d1 : 18 ∣ y.1 - x.1) (d2 : 18 ∣ y.2.1 - x.2.1) (d3 : 18 ∣ y.2.2 - x.2.2) :
    162 ∣ (eAZ y).1 - (eAZ x).1 ∧ 18 ∣ (eAZ y).2.1 - (eAZ x).2.1 ∧ 18 ∣ (eAZ y).2.2 - (eAZ x).2.2 ∨
      (18 ∣ (eAZ y).1 - (eAZ x).1 ∧ 18 ∣ (eAZ y).2.1 - (eAZ x).2.1 ∧ 18 ∣ (eAZ y).2.2 - (eAZ x).2.2) := by
  right
  obtain ⟨x1, x2, x3⟩ := x; obtain ⟨y1, y2, y3⟩ := y
  simp only [eAZ] at *
  refine ⟨?_, ?_, ?_⟩ <;> omega

lemma divg_side (j : Fin 5) (g : ℕ) (hg : g = 1 ∨ g = 3 ∨ g = 9) (e f : ℤ × ℤ × ℤ) (d1 : 18 ∣ f.1 - e.1)
    (d2 : 18 ∣ f.2.1 - e.2.1) (d3 : 18 ∣ f.2.2 - e.2.2) : sideZ j (divg g f) ↔ sideZ j (divg g e) := by
  unfold sideZ oneOdd divg
  obtain ⟨e1, e2, e3⟩ := e; obtain ⟨f1, f2, f3⟩ := f
  simp only at *
  rcases hg with rfl | rfl | rfl <;> push_cast <;>
    (constructor <;> intro h hj <;> have := h hj <;> omega)

lemma QX_congr (i j : Fin 5) (g S R c S' R' c' : ℕ) (h3 : (3 : ℤ) ∣ (R : ℤ) - 2 * c ↔ (3 : ℤ) ∣ (R' : ℤ) - 2 * c')
    (hsh : (3 : ℤ) ∣ (R : ℤ) - 2 * c → 18 ∣ (tZ S' R' c').1 - (tZ S R c).1 ∧
      18 ∣ (tZ S' R' c').2.1 - (tZ S R c).2.1 ∧ 18 ∣ (tZ S' R' c').2.2 - (tZ S R c).2.2) :
    QX i j S R g c ↔ QX i j S' R' g c' := by
  have hQ := Q_congr g S R c S' R' c' h3 hsh
  unfold QX
  by_cases hq : Q S R g c
  · have h3' : (3 : ℤ) ∣ (R : ℤ) - 2 * c := hq.1
    obtain ⟨d1, d2, d3⟩ := hsh h3'
    have hg : g = 1 ∨ g = 3 ∨ g = 9 := hq.2.1 ▸ g9_mem _
    have hs := side_shift i _ _ d1 d2 d3
    have he : 18 ∣ (eAZ (tZ S' R' c')).1 - (eAZ (tZ S R c)).1 ∧ 18 ∣ (eAZ (tZ S' R' c')).2.1 - (eAZ (tZ S R c)).2.1 ∧
        18 ∣ (eAZ (tZ S' R' c')).2.2 - (eAZ (tZ S R c)).2.2 := by
      rcases eAZ_shift _ _ d1 d2 d3 with h | h
      · exact ⟨dvd_trans (by norm_num) h.1, h.2⟩
      · exact h
    have hd := divg_side j g hg _ _ he.1 he.2.1 he.2.2
    rw [hs, hd]
    exact and_congr_left' hQ
  · have hq' : ¬ Q S' R' g c' := fun h => hq (hQ.2 h)
    simp only [hq, hq', false_and]

lemma QX_per (i j : Fin 5) (S R g c : ℕ) : QX i j S R g (c + 54) ↔ QX i j S R g c := by
  refine (QX_congr i j g S R c S R (c + 54) (by push_cast; omega) ?_).symm
  intro h
  simp only [tZ]; push_cast
  refine ⟨?_, ?_, ?_⟩ <;> omega

lemma QX_addS (i j : Fin 5) (S R g c k : ℕ) : QX i j (S + 54 * k) R g c ↔ QX i j S R g c := by
  induction k with
  | zero => simp
  | succ k ih =>
    rw [← ih]
    refine (QX_congr i j g (S + 54 * k) R c (S + 54 * (k + 1)) R c Iff.rfl ?_).symm
    intro h
    simp only [tZ]; push_cast
    refine ⟨?_, ?_, ?_⟩ <;> omega

lemma QX_addR (i j : Fin 5) (S R g c k : ℕ) : QX i j S (R + 54 * k) g c ↔ QX i j S R g c := by
  induction k with
  | zero => simp
  | succ k ih =>
    rw [← ih]
    refine (QX_congr i j g S (R + 54 * k) c S (R + 54 * (k + 1)) c (by push_cast; omega) ?_).symm
    intro h
    simp only [tZ]; push_cast
    refine ⟨?_, ?_, ?_⟩ <;> omega

/-- **`QX` depends on `S`, `R` only modulo 54.** -/
theorem QX_mod (i j : Fin 5) (S R g c : ℕ) : QX i j S R g c ↔ QX i j (S % 54) (R % 54) g c := by
  conv_lhs => rw [← Nat.mod_add_div S 54, ← Nat.mod_add_div R 54]
  rw [QX_addS, QX_addR]

end DodAngles.Lemma7X
