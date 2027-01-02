import Mathlib
import DodAngles.Presence
import DodAngles.Lemma7

/-!
# The golden count `A(n)` and its split by pairs of forms

A primitive ray `t` is present at whole shell `n` exactly when `P i n t` holds for one of the five forms
`ℓ₀ = n, ℓ₁ = n + 1, ℓ₂ = n + 2, ℓ₃ = 2n + 1, ℓ₄ = 2n + 3` (`pres_iff`, the right side of Proposition 2, proved in
Lean as `DodAngles.presence`). `A(n)` (Table 1) counts the window triples `t` (primitive, `a, c ≥ 1`, `b > c`) with `t`
and its partner `pA t = At / cont(At)` both present (`Acnt`); `Z i j n` counts those present through `ℓᵢ` and `ℓⱼ`.
A window triple has level at least 4, so it is present through at most one form (`cntP_le_one`); its partner
through more than one only if its level is at most 3, which happens for at most 1728 triples. Hence
`A(n) ≤ Σ_{i,j} Z i j n ≤ A(n) + 6912` (`A_split`).

With Claude (Anthropic).
-/

open Finset

namespace DodAngles.AnDef

open DodAngles.Lemma7 HeptaFormula

/-- The five forms. -/
def lf (i : Fin 5) (n : ℕ) : ℕ :=
  match i with
  | 0 => n
  | 1 => n + 1
  | 2 => n + 2
  | 3 => 2 * n + 1
  | 4 => 2 * n + 3

/-- Presence through the form `ℓᵢ`. -/
def P (i : Fin 5) (n : ℕ) (t : ℕ × ℕ × ℕ) : Prop :=
  t.1 + t.2.1 + t.2.2 ∣ lf i n ∧ (i = 2 → 1 ≤ t.1 ∧ 1 ≤ t.2.1 ∧ 1 ≤ t.2.2) ∧ (3 ≤ i.val → odd1 t.1 t.2.1 t.2.2)

instance (i : Fin 5) (n : ℕ) (t : ℕ × ℕ × ℕ) : Decidable (P i n t) := by unfold P odd1; infer_instance

/-- Presence. -/
def pres (n : ℕ) (t : ℕ × ℕ × ℕ) : Prop := ∃ i, P i n t

instance (n : ℕ) (t : ℕ × ℕ × ℕ) : Decidable (pres n t) := by unfold pres; infer_instance

/-- `pres` is the right side of Proposition 2. -/
theorem pres_iff (n a b c : ℕ) : pres n (a, b, c) ↔
    (a + b + c ∣ n ∨ a + b + c ∣ n + 1 ∨ (1 ≤ a ∧ 1 ≤ b ∧ 1 ≤ c ∧ a + b + c ∣ n + 2) ∨
      (odd1 a b c ∧ (a + b + c ∣ 2 * n + 1 ∨ a + b + c ∣ 2 * n + 3))) := by
  unfold pres P
  constructor
  · rintro ⟨i, h1, h2, h3⟩
    fin_cases i <;> simp only [lf] at h1 <;> simp_all
  · rintro (h | h | ⟨ha, hb, hc, h⟩ | ⟨ho, h | h⟩)
    · exact ⟨0, h, fun h' => absurd h' (by decide), fun h' => absurd h' (by decide)⟩
    · exact ⟨1, h, fun h' => absurd h' (by decide), fun h' => absurd h' (by decide)⟩
    · exact ⟨2, h, fun _ => ⟨ha, hb, hc⟩, fun h' => absurd h' (by decide)⟩
    · exact ⟨3, h, fun h' => absurd h' (by decide), fun _ => ho⟩
    · exact ⟨4, h, fun h' => absurd h' (by decide), fun _ => ho⟩

/-- The window condition. -/
def W (t : ℕ × ℕ × ℕ) : Prop := 1 ≤ t.1 ∧ 1 ≤ t.2.2 ∧ t.2.2 < t.2.1 ∧ Nat.gcd t.1 (Nat.gcd t.2.1 t.2.2) = 1

instance (t : ℕ × ℕ × ℕ) : Decidable (W t) := by unfold W; infer_instance

/-- The partner under `A`. -/
def pA (t : ℕ × ℕ × ℕ) : ℕ × ℕ × ℕ :=
  ((3 * t.1 + 10 * t.2.2) / cont (entA t), (3 * t.2.1 - 3 * t.2.2) / cont (entA t),
    (3 * t.2.1 - 2 * t.2.2) / cont (entA t))

/-- The triples that can be present at shell `n`. -/
def box (n : ℕ) : Finset (ℕ × ℕ × ℕ) := range (2 * n + 4) ×ˢ range (2 * n + 4) ×ˢ range (2 * n + 4)

/-- **`A(n)`.** -/
def Acnt (n : ℕ) : ℕ := ∑ t ∈ box n, if W t ∧ pres n t ∧ pres n (pA t) then 1 else 0

/-- **`Z_{ij}(n)`.** -/
def Z (i j : Fin 5) (n : ℕ) : ℕ := ∑ t ∈ box n, if W t ∧ P i n t ∧ P j n (pA t) then 1 else 0

/-- The number of forms through which `t` is present. -/
def cntP (n : ℕ) (t : ℕ × ℕ × ℕ) : ℕ := (univ.filter (fun i => P i n t)).card

lemma dvd_le3 {S d : ℕ} (hS : 4 ≤ S) (hd : S ∣ d) (hd3 : d ≤ 3) (hd0 : 0 < d) : False := by
  have := Nat.le_of_dvd hd0 hd; omega

lemma bad {S x y : ℕ} (hS : 4 ≤ S) (hx : S ∣ x) (hy : S ∣ y) (k d : ℕ)
    (h : k * x = y + d ∨ y = k * x + d ∨ k * y = x + d ∨ x = k * y + d) (hd3 : d ≤ 3) (hd0 : 0 < d) : False := by
  have hSd : S ∣ d := by
    rcases h with h | h | h | h
    · exact (Nat.dvd_add_right hy).mp (h ▸ dvd_mul_of_dvd_right hx k)
    · exact (Nat.dvd_add_right (dvd_mul_of_dvd_right hx k)).mp (h ▸ hy)
    · exact (Nat.dvd_add_right hx).mp (h ▸ dvd_mul_of_dvd_right hy k)
    · exact (Nat.dvd_add_right (dvd_mul_of_dvd_right hy k)).mp (h ▸ hx)
  exact dvd_le3 hS hSd hd3 hd0

/-- Two forms cannot both be divisible by a level `≥ 4`. -/
lemma excl (n S : ℕ) (hS : 4 ≤ S) (i i' : Fin 5) (hi : S ∣ lf i n) (hi' : S ∣ lf i' n) : i = i' := by
  fin_cases i <;> fin_cases i' <;> simp only [lf] at hi hi' <;> first
    | rfl
    | exact (bad hS hi hi' 1 1 (by omega) (by norm_num) (by norm_num)).elim
    | exact (bad hS hi hi' 1 2 (by omega) (by norm_num) (by norm_num)).elim
    | exact (bad hS hi hi' 1 3 (by omega) (by norm_num) (by norm_num)).elim
    | exact (bad hS hi hi' 2 1 (by omega) (by norm_num) (by norm_num)).elim
    | exact (bad hS hi hi' 2 2 (by omega) (by norm_num) (by norm_num)).elim
    | exact (bad hS hi hi' 2 3 (by omega) (by norm_num) (by norm_num)).elim

lemma cntP_le_one (n : ℕ) (t : ℕ × ℕ × ℕ) (hS : 4 ≤ t.1 + t.2.1 + t.2.2) : cntP n t ≤ 1 := by
  unfold cntP
  rw [card_le_one]
  intro i hi i' hi'
  simp only [mem_filter, mem_univ, true_and] at hi hi'
  exact excl n _ hS i i' hi.1 hi'.1

lemma cntP_pos (n : ℕ) (t : ℕ × ℕ × ℕ) : 0 < cntP n t ↔ pres n t := by
  unfold cntP pres
  rw [card_pos]
  constructor
  · rintro ⟨i, hi⟩; simp only [mem_filter, mem_univ, true_and] at hi; exact ⟨i, hi⟩
  · rintro ⟨i, hi⟩; exact ⟨i, by simp [hi]⟩

lemma cntP_le_five (n : ℕ) (t : ℕ × ℕ × ℕ) : cntP n t ≤ 5 := by
  unfold cntP
  exact le_trans (card_le_univ _) (by simp)

lemma sum_ite_P (n : ℕ) (t : ℕ × ℕ × ℕ) : (∑ i : Fin 5, if P i n t then 1 else 0) = cntP n t := by
  unfold cntP; rw [card_filter]

/-- The level of the partner is the partner sum divided by the content. -/
lemma pA_level (t : ℕ × ℕ × ℕ) (hw : W t) :
    (pA t).1 + (pA t).2.1 + (pA t).2.2 = levA t / cont (entA t) := by
  obtain ⟨h1, h3, hcb, -⟩ := hw
  have hd := cont_dvd (entA t)
  unfold pA levA
  generalize cont (entA t) = g at hd ⊢
  obtain ⟨d1, d2, d3⟩ := hd
  simp only [entA] at d1 d2 d3
  have e2 : ((3 * t.2.1 - 3 * t.2.2 : ℕ) : ℤ) = 3 * (t.2.1 : ℤ) - 3 * t.2.2 := by
    rw [Nat.cast_sub (by omega)]; push_cast; ring
  have e3 : ((3 * t.2.1 - 2 * t.2.2 : ℕ) : ℤ) = 3 * (t.2.1 : ℤ) - 2 * t.2.2 := by
    rw [Nat.cast_sub (by omega)]; push_cast; ring
  have n1 : g ∣ 3 * t.1 + 10 * t.2.2 := by exact_mod_cast d1
  have n2 : g ∣ 3 * t.2.1 - 3 * t.2.2 := by rw [← Int.natCast_dvd_natCast, e2]; exact d2
  dsimp only
  rw [← Nat.add_div_of_dvd_right n1, ← Nat.add_div_of_dvd_right (dvd_add n1 n2)]
  congr 1; omega

/-- **`A(n) ≤ Σ Z ≤ A(n) + 6912`.** -/
theorem A_split (n : ℕ) : Acnt n ≤ ∑ i : Fin 5, ∑ j : Fin 5, Z i j n ∧
    ∑ i : Fin 5, ∑ j : Fin 5, Z i j n ≤ Acnt n + 6912 := by
  have hsum : ∑ i : Fin 5, ∑ j : Fin 5, Z i j n =
      ∑ t ∈ box n, if W t then cntP n t * cntP n (pA t) else 0 := by
    have hc : ∑ i : Fin 5, ∑ j : Fin 5, Z i j n = ∑ i : Fin 5, ∑ t ∈ box n, ∑ j : Fin 5,
        (if W t ∧ P i n t ∧ P j n (pA t) then 1 else 0) := by
      unfold Z; exact sum_congr rfl (fun i _ => sum_comm)
    rw [hc, sum_comm]
    refine sum_congr rfl (fun t _ => ?_)
    rw [← sum_ite_P, ← sum_ite_P, sum_mul_sum]
    split_ifs with hw
    · refine sum_congr rfl (fun i _ => sum_congr rfl (fun j _ => ?_))
      by_cases hi : P i n t <;> by_cases hj : P j n (pA t) <;> simp [hw, hi, hj]
    · simp [hw]
  -- pointwise bounds
  have hpt : ∀ t ∈ box n, (if W t ∧ pres n t ∧ pres n (pA t) then 1 else 0) ≤
      (if W t then cntP n t * cntP n (pA t) else 0) ∧
      (if W t then cntP n t * cntP n (pA t) else 0) ≤ (if W t ∧ pres n t ∧ pres n (pA t) then 1 else 0) +
        (if t ∈ range 12 ×ˢ range 12 ×ˢ range 12 then 4 else 0) := by
    intro t _
    by_cases hw : W t
    · have hS : 4 ≤ t.1 + t.2.1 + t.2.2 := by obtain ⟨h1, h3, hcb, -⟩ := hw; omega
      have c1 := cntP_le_one n t hS
      have c5 := cntP_le_five n (pA t)
      have p1 := cntP_pos n t
      have p2 := cntP_pos n (pA t)
      simp only [hw, true_and, if_true]
      by_cases ht : pres n t <;> by_cases ht' : pres n (pA t)
      · have e1 : cntP n t = 1 := by have := p1.2 ht; omega
        rw [e1, one_mul, if_pos ⟨ht, ht'⟩]
        refine ⟨by have := p2.2 ht'; omega, ?_⟩
        by_cases hsmall : 4 ≤ (pA t).1 + (pA t).2.1 + (pA t).2.2
        · have := cntP_le_one n (pA t) hsmall; split_ifs <;> omega
        · -- a partner of level ≤ 3: `t` lies in the small box
          have hl := pA_level t hw
          have hg := Nat.le_of_dvd (by norm_num) (contA_dvd (S := t.1 + t.2.1 + t.2.2) (mem_win.2 ⟨rfl, hw⟩))
          have hg0 : 0 < cont (entA t) := contA_pos (S := t.1 + t.2.1 + t.2.2) (mem_win.2 ⟨rfl, hw⟩)
          have hlev : levA t < 4 * cont (entA t) := by
            have := (Nat.div_lt_iff_lt_mul hg0).1 (show levA t / cont (entA t) < 4 by omega)
            linarith [this]
          unfold levA at hlev
          have hin : t ∈ range 12 ×ˢ range 12 ×ˢ range 12 := by
            simp only [mem_product, mem_range]; omega
          rw [if_pos hin]; omega
      · rw [if_neg (fun h => ht' h.2)]
        have : cntP n (pA t) = 0 := by by_contra h; exact ht' (p2.1 (by omega))
        rw [this]; simp
      · rw [if_neg (fun h => ht h.1)]
        have : cntP n t = 0 := by by_contra h; exact ht (p1.1 (by omega))
        rw [this]; simp
      · rw [if_neg (fun h => ht h.1)]
        have : cntP n t = 0 := by by_contra h; exact ht (p1.1 (by omega))
        rw [this]; simp
    · simp [hw]
  rw [hsum]
  unfold Acnt
  constructor
  · exact sum_le_sum fun t ht => (hpt t ht).1
  · calc ∑ t ∈ box n, (if W t then cntP n t * cntP n (pA t) else 0)
        ≤ ∑ t ∈ box n, ((if W t ∧ pres n t ∧ pres n (pA t) then 1 else 0) +
            (if t ∈ range 12 ×ˢ range 12 ×ˢ range 12 then 4 else 0)) := sum_le_sum fun t ht => (hpt t ht).2
      _ = (∑ t ∈ box n, if W t ∧ pres n t ∧ pres n (pA t) then 1 else 0) +
            ∑ t ∈ box n, (if t ∈ range 12 ×ˢ range 12 ×ˢ range 12 then 4 else 0) := sum_add_distrib
      _ ≤ _ := by
        gcongr
        rw [← sum_filter]
        calc ∑ _t ∈ (box n).filter (fun t => t ∈ range 12 ×ˢ range 12 ×ˢ range 12), 4
            = 4 * ((box n).filter (fun t => t ∈ range 12 ×ˢ range 12 ×ˢ range 12)).card := by
              rw [sum_const, smul_eq_mul, mul_comm]
          _ ≤ 4 * (range 12 ×ˢ range 12 ×ˢ range 12).card := by
              gcongr; intro t ht; exact (mem_filter.1 ht).2
          _ = 6912 := by simp

end DodAngles.AnDef
