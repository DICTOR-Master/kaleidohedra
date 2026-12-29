import Area3XFamVol
/-! # Area 3 (29 Dec 2026): 12-X for every inner point, the tiling (written by `scripts/area3_gen_12xfam.py`; see `Area3XFam.lean`).
With Claude (Anthropic). -/
set_option linter.unusedVariables false
set_option linter.unusedTactic false
set_option linter.unreachableTactic false
namespace GoldbergRevisited
open Set MeasureTheory
open scoped Pointwise

section XFam

variable {a b L d : ℝ}

/-- a pair of copies is the image of the pair (cell, one copy) under a motion -/
theorem xreduce (k k' k'' : Fin 6) (x : Fin 3 → ℤ) (y0 y1 y2 : ℝ)
    (h : ∀ z, xFam L k (xT L y0 y1 y2 + xFam L k'' z) = latR (xB L) x + xFam L k' z)
    (hb : volume (cellX a b L d ∩ xCopy a b L d k'' y0 y1 y2) = 0) :
    volume (xFam L k '' cellX a b L d ∩ (latR (xB L) x +ᵥ xFam L k' '' cellX a b L d)) = 0 := by
  have e1 : xCopy a b L d k'' y0 y1 y2 = (fun z => xT L y0 y1 y2 + xFam L k'' z) '' cellX a b L d := by
    unfold xCopy cellX
    have : (fun z => xT L y0 y1 y2 + xFam L k'' z)
        = ((xFam L k'').trans (AffineIsometryEquiv.constVAdd ℝ Space (xT L y0 y1 y2))) := by
      funext z; rfl
    rw [this, image_hull]
  have e2 : latR (xB L) x +ᵥ xFam L k' '' cellX a b L d = xFam L k '' xCopy a b L d k'' y0 y1 y2 := by
    rw [e1, image_image]
    simp only [h]
    ext w; constructor
    · rintro ⟨_, ⟨z, hz, rfl⟩, rfl⟩; exact ⟨z, hz, rfl⟩
    · rintro ⟨z, hz, rfl⟩; exact ⟨_, ⟨z, hz, rfl⟩, rfl⟩
  rw [e2, ← image_inter (xFam L k).injective, volume_isometry_image]; exact hb


theorem xred_0_0 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) (x : Fin 3 → ℤ) (hx : ¬ ((0 : Fin 6) = 0 ∧ x = 0)) :
    volume (xFam L 0 '' cellX a b L d ∩ (latR (xB L) x +ᵥ xFam L 0 '' cellX a b L d)) = 0 := by
  refine xreduce 0 0 0 x _ _ _ ?_ (xbase ha hb hc hd he hL 0 ![x 0, x 1, x 2] (by
    rintro ⟨-, h⟩
    have h0 := congrFun h 0; have h1 := congrFun h 1; have h2 := congrFun h 2
    simp at h0 h1 h2
    exact hx ⟨rfl, by funext i; fin_cases i <;> simp <;> omega⟩))
  intro z; rw [xlat]; simp only [xap0, xap1, xap2, xap3, xap4, xap5]
  ext i; fin_cases i <;> simp [xT] <;> ring

theorem xred_0_1 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) (x : Fin 3 → ℤ) (hx : ¬ ((0 : Fin 6) = 1 ∧ x = 0)) :
    volume (xFam L 0 '' cellX a b L d ∩ (latR (xB L) x +ᵥ xFam L 1 '' cellX a b L d)) = 0 := by
  refine xreduce 0 1 1 x _ _ _ ?_ (xbase ha hb hc hd he hL 1 ![x 0, x 1, x 2] (fun h => absurd h.1 (by decide)))
  intro z; rw [xlat]; simp only [xap0, xap1, xap2, xap3, xap4, xap5]
  ext i; fin_cases i <;> simp [xT] <;> ring

theorem xred_0_2 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) (x : Fin 3 → ℤ) (hx : ¬ ((0 : Fin 6) = 2 ∧ x = 0)) :
    volume (xFam L 0 '' cellX a b L d ∩ (latR (xB L) x +ᵥ xFam L 2 '' cellX a b L d)) = 0 := by
  refine xreduce 0 2 2 x _ _ _ ?_ (xbase ha hb hc hd he hL 2 ![x 0, x 1, x 2] (fun h => absurd h.1 (by decide)))
  intro z; rw [xlat]; simp only [xap0, xap1, xap2, xap3, xap4, xap5]
  ext i; fin_cases i <;> simp [xT] <;> ring

theorem xred_0_3 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) (x : Fin 3 → ℤ) (hx : ¬ ((0 : Fin 6) = 3 ∧ x = 0)) :
    volume (xFam L 0 '' cellX a b L d ∩ (latR (xB L) x +ᵥ xFam L 3 '' cellX a b L d)) = 0 := by
  refine xreduce 0 3 3 x _ _ _ ?_ (xbase ha hb hc hd he hL 3 ![x 0, x 1, x 2] (fun h => absurd h.1 (by decide)))
  intro z; rw [xlat]; simp only [xap0, xap1, xap2, xap3, xap4, xap5]
  ext i; fin_cases i <;> simp [xT] <;> ring

theorem xred_0_4 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) (x : Fin 3 → ℤ) (hx : ¬ ((0 : Fin 6) = 4 ∧ x = 0)) :
    volume (xFam L 0 '' cellX a b L d ∩ (latR (xB L) x +ᵥ xFam L 4 '' cellX a b L d)) = 0 := by
  refine xreduce 0 4 4 x _ _ _ ?_ (xbase ha hb hc hd he hL 4 ![x 0, x 1, x 2] (fun h => absurd h.1 (by decide)))
  intro z; rw [xlat]; simp only [xap0, xap1, xap2, xap3, xap4, xap5]
  ext i; fin_cases i <;> simp [xT] <;> ring

theorem xred_0_5 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) (x : Fin 3 → ℤ) (hx : ¬ ((0 : Fin 6) = 5 ∧ x = 0)) :
    volume (xFam L 0 '' cellX a b L d ∩ (latR (xB L) x +ᵥ xFam L 5 '' cellX a b L d)) = 0 := by
  refine xreduce 0 5 5 x _ _ _ ?_ (xbase ha hb hc hd he hL 5 ![x 0, x 1, x 2] (fun h => absurd h.1 (by decide)))
  intro z; rw [xlat]; simp only [xap0, xap1, xap2, xap3, xap4, xap5]
  ext i; fin_cases i <;> simp [xT] <;> ring

theorem xred_1_0 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) (x : Fin 3 → ℤ) (hx : ¬ ((1 : Fin 6) = 0 ∧ x = 0)) :
    volume (xFam L 1 '' cellX a b L d ∩ (latR (xB L) x +ᵥ xFam L 0 '' cellX a b L d)) = 0 := by
  refine xreduce 1 0 2 x _ _ _ ?_ (xbase ha hb hc hd he hL 2 ![x 1, -x 0 - x 1, x 2] (fun h => absurd h.1 (by decide)))
  intro z; rw [xlat]; simp only [xap0, xap1, xap2, xap3, xap4, xap5]
  ext i; fin_cases i <;> simp [xT] <;> ring

theorem xred_1_1 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) (x : Fin 3 → ℤ) (hx : ¬ ((1 : Fin 6) = 1 ∧ x = 0)) :
    volume (xFam L 1 '' cellX a b L d ∩ (latR (xB L) x +ᵥ xFam L 1 '' cellX a b L d)) = 0 := by
  refine xreduce 1 1 0 x _ _ _ ?_ (xbase ha hb hc hd he hL 0 ![x 1, -x 0 - x 1, x 2] (by
    rintro ⟨-, h⟩
    have h0 := congrFun h 0; have h1 := congrFun h 1; have h2 := congrFun h 2
    simp at h0 h1 h2
    exact hx ⟨rfl, by funext i; fin_cases i <;> simp <;> omega⟩))
  intro z; rw [xlat]; simp only [xap0, xap1, xap2, xap3, xap4, xap5]
  ext i; fin_cases i <;> simp [xT] <;> ring

theorem xred_1_2 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) (x : Fin 3 → ℤ) (hx : ¬ ((1 : Fin 6) = 2 ∧ x = 0)) :
    volume (xFam L 1 '' cellX a b L d ∩ (latR (xB L) x +ᵥ xFam L 2 '' cellX a b L d)) = 0 := by
  refine xreduce 1 2 1 x _ _ _ ?_ (xbase ha hb hc hd he hL 1 ![x 1, -x 0 - x 1, x 2] (fun h => absurd h.1 (by decide)))
  intro z; rw [xlat]; simp only [xap0, xap1, xap2, xap3, xap4, xap5]
  ext i; fin_cases i <;> simp [xT] <;> ring

theorem xred_1_3 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) (x : Fin 3 → ℤ) (hx : ¬ ((1 : Fin 6) = 3 ∧ x = 0)) :
    volume (xFam L 1 '' cellX a b L d ∩ (latR (xB L) x +ᵥ xFam L 3 '' cellX a b L d)) = 0 := by
  refine xreduce 1 3 4 x _ _ _ ?_ (xbase ha hb hc hd he hL 4 ![x 1, -x 0 - x 1, x 2] (fun h => absurd h.1 (by decide)))
  intro z; rw [xlat]; simp only [xap0, xap1, xap2, xap3, xap4, xap5]
  ext i; fin_cases i <;> simp [xT] <;> ring

theorem xred_1_4 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) (x : Fin 3 → ℤ) (hx : ¬ ((1 : Fin 6) = 4 ∧ x = 0)) :
    volume (xFam L 1 '' cellX a b L d ∩ (latR (xB L) x +ᵥ xFam L 4 '' cellX a b L d)) = 0 := by
  refine xreduce 1 4 5 x _ _ _ ?_ (xbase ha hb hc hd he hL 5 ![x 1, -x 0 - x 1, x 2] (fun h => absurd h.1 (by decide)))
  intro z; rw [xlat]; simp only [xap0, xap1, xap2, xap3, xap4, xap5]
  ext i; fin_cases i <;> simp [xT] <;> ring

theorem xred_1_5 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) (x : Fin 3 → ℤ) (hx : ¬ ((1 : Fin 6) = 5 ∧ x = 0)) :
    volume (xFam L 1 '' cellX a b L d ∩ (latR (xB L) x +ᵥ xFam L 5 '' cellX a b L d)) = 0 := by
  refine xreduce 1 5 3 x _ _ _ ?_ (xbase ha hb hc hd he hL 3 ![x 1, -x 0 - x 1, x 2] (fun h => absurd h.1 (by decide)))
  intro z; rw [xlat]; simp only [xap0, xap1, xap2, xap3, xap4, xap5]
  ext i; fin_cases i <;> simp [xT] <;> ring

theorem xred_2_0 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) (x : Fin 3 → ℤ) (hx : ¬ ((2 : Fin 6) = 0 ∧ x = 0)) :
    volume (xFam L 2 '' cellX a b L d ∩ (latR (xB L) x +ᵥ xFam L 0 '' cellX a b L d)) = 0 := by
  refine xreduce 2 0 1 x _ _ _ ?_ (xbase ha hb hc hd he hL 1 ![-x 0 - x 1, x 0, x 2] (fun h => absurd h.1 (by decide)))
  intro z; rw [xlat]; simp only [xap0, xap1, xap2, xap3, xap4, xap5]
  ext i; fin_cases i <;> simp [xT] <;> ring

theorem xred_2_1 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) (x : Fin 3 → ℤ) (hx : ¬ ((2 : Fin 6) = 1 ∧ x = 0)) :
    volume (xFam L 2 '' cellX a b L d ∩ (latR (xB L) x +ᵥ xFam L 1 '' cellX a b L d)) = 0 := by
  refine xreduce 2 1 2 x _ _ _ ?_ (xbase ha hb hc hd he hL 2 ![-x 0 - x 1, x 0, x 2] (fun h => absurd h.1 (by decide)))
  intro z; rw [xlat]; simp only [xap0, xap1, xap2, xap3, xap4, xap5]
  ext i; fin_cases i <;> simp [xT] <;> ring

theorem xred_2_2 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) (x : Fin 3 → ℤ) (hx : ¬ ((2 : Fin 6) = 2 ∧ x = 0)) :
    volume (xFam L 2 '' cellX a b L d ∩ (latR (xB L) x +ᵥ xFam L 2 '' cellX a b L d)) = 0 := by
  refine xreduce 2 2 0 x _ _ _ ?_ (xbase ha hb hc hd he hL 0 ![-x 0 - x 1, x 0, x 2] (by
    rintro ⟨-, h⟩
    have h0 := congrFun h 0; have h1 := congrFun h 1; have h2 := congrFun h 2
    simp at h0 h1 h2
    exact hx ⟨rfl, by funext i; fin_cases i <;> simp <;> omega⟩))
  intro z; rw [xlat]; simp only [xap0, xap1, xap2, xap3, xap4, xap5]
  ext i; fin_cases i <;> simp [xT] <;> ring

theorem xred_2_3 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) (x : Fin 3 → ℤ) (hx : ¬ ((2 : Fin 6) = 3 ∧ x = 0)) :
    volume (xFam L 2 '' cellX a b L d ∩ (latR (xB L) x +ᵥ xFam L 3 '' cellX a b L d)) = 0 := by
  refine xreduce 2 3 5 x _ _ _ ?_ (xbase ha hb hc hd he hL 5 ![-x 0 - x 1, x 0, x 2] (fun h => absurd h.1 (by decide)))
  intro z; rw [xlat]; simp only [xap0, xap1, xap2, xap3, xap4, xap5]
  ext i; fin_cases i <;> simp [xT] <;> ring

theorem xred_2_4 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) (x : Fin 3 → ℤ) (hx : ¬ ((2 : Fin 6) = 4 ∧ x = 0)) :
    volume (xFam L 2 '' cellX a b L d ∩ (latR (xB L) x +ᵥ xFam L 4 '' cellX a b L d)) = 0 := by
  refine xreduce 2 4 3 x _ _ _ ?_ (xbase ha hb hc hd he hL 3 ![-x 0 - x 1, x 0, x 2] (fun h => absurd h.1 (by decide)))
  intro z; rw [xlat]; simp only [xap0, xap1, xap2, xap3, xap4, xap5]
  ext i; fin_cases i <;> simp [xT] <;> ring

theorem xred_2_5 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) (x : Fin 3 → ℤ) (hx : ¬ ((2 : Fin 6) = 5 ∧ x = 0)) :
    volume (xFam L 2 '' cellX a b L d ∩ (latR (xB L) x +ᵥ xFam L 5 '' cellX a b L d)) = 0 := by
  refine xreduce 2 5 4 x _ _ _ ?_ (xbase ha hb hc hd he hL 4 ![-x 0 - x 1, x 0, x 2] (fun h => absurd h.1 (by decide)))
  intro z; rw [xlat]; simp only [xap0, xap1, xap2, xap3, xap4, xap5]
  ext i; fin_cases i <;> simp [xT] <;> ring

theorem xred_3_0 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) (x : Fin 3 → ℤ) (hx : ¬ ((3 : Fin 6) = 0 ∧ x = 0)) :
    volume (xFam L 3 '' cellX a b L d ∩ (latR (xB L) x +ᵥ xFam L 0 '' cellX a b L d)) = 0 := by
  refine xreduce 3 0 3 x _ _ _ ?_ (xbase ha hb hc hd he hL 3 ![x 1, x 0, -x 2] (fun h => absurd h.1 (by decide)))
  intro z; rw [xlat]; simp only [xap0, xap1, xap2, xap3, xap4, xap5]
  ext i; fin_cases i <;> simp [xT] <;> ring

theorem xred_3_1 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) (x : Fin 3 → ℤ) (hx : ¬ ((3 : Fin 6) = 1 ∧ x = 0)) :
    volume (xFam L 3 '' cellX a b L d ∩ (latR (xB L) x +ᵥ xFam L 1 '' cellX a b L d)) = 0 := by
  refine xreduce 3 1 4 x _ _ _ ?_ (xbase ha hb hc hd he hL 4 ![x 1, x 0, -x 2] (fun h => absurd h.1 (by decide)))
  intro z; rw [xlat]; simp only [xap0, xap1, xap2, xap3, xap4, xap5]
  ext i; fin_cases i <;> simp [xT] <;> ring

theorem xred_3_2 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) (x : Fin 3 → ℤ) (hx : ¬ ((3 : Fin 6) = 2 ∧ x = 0)) :
    volume (xFam L 3 '' cellX a b L d ∩ (latR (xB L) x +ᵥ xFam L 2 '' cellX a b L d)) = 0 := by
  refine xreduce 3 2 5 x _ _ _ ?_ (xbase ha hb hc hd he hL 5 ![x 1, x 0, -x 2] (fun h => absurd h.1 (by decide)))
  intro z; rw [xlat]; simp only [xap0, xap1, xap2, xap3, xap4, xap5]
  ext i; fin_cases i <;> simp [xT] <;> ring

theorem xred_3_3 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) (x : Fin 3 → ℤ) (hx : ¬ ((3 : Fin 6) = 3 ∧ x = 0)) :
    volume (xFam L 3 '' cellX a b L d ∩ (latR (xB L) x +ᵥ xFam L 3 '' cellX a b L d)) = 0 := by
  refine xreduce 3 3 0 x _ _ _ ?_ (xbase ha hb hc hd he hL 0 ![x 1, x 0, -x 2] (by
    rintro ⟨-, h⟩
    have h0 := congrFun h 0; have h1 := congrFun h 1; have h2 := congrFun h 2
    simp at h0 h1 h2
    exact hx ⟨rfl, by funext i; fin_cases i <;> simp <;> omega⟩))
  intro z; rw [xlat]; simp only [xap0, xap1, xap2, xap3, xap4, xap5]
  ext i; fin_cases i <;> simp [xT] <;> ring

theorem xred_3_4 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) (x : Fin 3 → ℤ) (hx : ¬ ((3 : Fin 6) = 4 ∧ x = 0)) :
    volume (xFam L 3 '' cellX a b L d ∩ (latR (xB L) x +ᵥ xFam L 4 '' cellX a b L d)) = 0 := by
  refine xreduce 3 4 1 x _ _ _ ?_ (xbase ha hb hc hd he hL 1 ![x 1, x 0, -x 2] (fun h => absurd h.1 (by decide)))
  intro z; rw [xlat]; simp only [xap0, xap1, xap2, xap3, xap4, xap5]
  ext i; fin_cases i <;> simp [xT] <;> ring

theorem xred_3_5 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) (x : Fin 3 → ℤ) (hx : ¬ ((3 : Fin 6) = 5 ∧ x = 0)) :
    volume (xFam L 3 '' cellX a b L d ∩ (latR (xB L) x +ᵥ xFam L 5 '' cellX a b L d)) = 0 := by
  refine xreduce 3 5 2 x _ _ _ ?_ (xbase ha hb hc hd he hL 2 ![x 1, x 0, -x 2] (fun h => absurd h.1 (by decide)))
  intro z; rw [xlat]; simp only [xap0, xap1, xap2, xap3, xap4, xap5]
  ext i; fin_cases i <;> simp [xT] <;> ring

theorem xred_4_0 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) (x : Fin 3 → ℤ) (hx : ¬ ((4 : Fin 6) = 0 ∧ x = 0)) :
    volume (xFam L 4 '' cellX a b L d ∩ (latR (xB L) x +ᵥ xFam L 0 '' cellX a b L d)) = 0 := by
  refine xreduce 4 0 4 x _ _ _ ?_ (xbase ha hb hc hd he hL 4 ![x 0, -x 0 - x 1, -x 2] (fun h => absurd h.1 (by decide)))
  intro z; rw [xlat]; simp only [xap0, xap1, xap2, xap3, xap4, xap5]
  ext i; fin_cases i <;> simp [xT] <;> ring

theorem xred_4_1 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) (x : Fin 3 → ℤ) (hx : ¬ ((4 : Fin 6) = 1 ∧ x = 0)) :
    volume (xFam L 4 '' cellX a b L d ∩ (latR (xB L) x +ᵥ xFam L 1 '' cellX a b L d)) = 0 := by
  refine xreduce 4 1 5 x _ _ _ ?_ (xbase ha hb hc hd he hL 5 ![x 0, -x 0 - x 1, -x 2] (fun h => absurd h.1 (by decide)))
  intro z; rw [xlat]; simp only [xap0, xap1, xap2, xap3, xap4, xap5]
  ext i; fin_cases i <;> simp [xT] <;> ring

theorem xred_4_2 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) (x : Fin 3 → ℤ) (hx : ¬ ((4 : Fin 6) = 2 ∧ x = 0)) :
    volume (xFam L 4 '' cellX a b L d ∩ (latR (xB L) x +ᵥ xFam L 2 '' cellX a b L d)) = 0 := by
  refine xreduce 4 2 3 x _ _ _ ?_ (xbase ha hb hc hd he hL 3 ![x 0, -x 0 - x 1, -x 2] (fun h => absurd h.1 (by decide)))
  intro z; rw [xlat]; simp only [xap0, xap1, xap2, xap3, xap4, xap5]
  ext i; fin_cases i <;> simp [xT] <;> ring

theorem xred_4_3 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) (x : Fin 3 → ℤ) (hx : ¬ ((4 : Fin 6) = 3 ∧ x = 0)) :
    volume (xFam L 4 '' cellX a b L d ∩ (latR (xB L) x +ᵥ xFam L 3 '' cellX a b L d)) = 0 := by
  refine xreduce 4 3 2 x _ _ _ ?_ (xbase ha hb hc hd he hL 2 ![x 0, -x 0 - x 1, -x 2] (fun h => absurd h.1 (by decide)))
  intro z; rw [xlat]; simp only [xap0, xap1, xap2, xap3, xap4, xap5]
  ext i; fin_cases i <;> simp [xT] <;> ring

theorem xred_4_4 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) (x : Fin 3 → ℤ) (hx : ¬ ((4 : Fin 6) = 4 ∧ x = 0)) :
    volume (xFam L 4 '' cellX a b L d ∩ (latR (xB L) x +ᵥ xFam L 4 '' cellX a b L d)) = 0 := by
  refine xreduce 4 4 0 x _ _ _ ?_ (xbase ha hb hc hd he hL 0 ![x 0, -x 0 - x 1, -x 2] (by
    rintro ⟨-, h⟩
    have h0 := congrFun h 0; have h1 := congrFun h 1; have h2 := congrFun h 2
    simp at h0 h1 h2
    exact hx ⟨rfl, by funext i; fin_cases i <;> simp <;> omega⟩))
  intro z; rw [xlat]; simp only [xap0, xap1, xap2, xap3, xap4, xap5]
  ext i; fin_cases i <;> simp [xT] <;> ring

theorem xred_4_5 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) (x : Fin 3 → ℤ) (hx : ¬ ((4 : Fin 6) = 5 ∧ x = 0)) :
    volume (xFam L 4 '' cellX a b L d ∩ (latR (xB L) x +ᵥ xFam L 5 '' cellX a b L d)) = 0 := by
  refine xreduce 4 5 1 x _ _ _ ?_ (xbase ha hb hc hd he hL 1 ![x 0, -x 0 - x 1, -x 2] (fun h => absurd h.1 (by decide)))
  intro z; rw [xlat]; simp only [xap0, xap1, xap2, xap3, xap4, xap5]
  ext i; fin_cases i <;> simp [xT] <;> ring

theorem xred_5_0 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) (x : Fin 3 → ℤ) (hx : ¬ ((5 : Fin 6) = 0 ∧ x = 0)) :
    volume (xFam L 5 '' cellX a b L d ∩ (latR (xB L) x +ᵥ xFam L 0 '' cellX a b L d)) = 0 := by
  refine xreduce 5 0 5 x _ _ _ ?_ (xbase ha hb hc hd he hL 5 ![-x 0 - x 1, x 1, -x 2] (fun h => absurd h.1 (by decide)))
  intro z; rw [xlat]; simp only [xap0, xap1, xap2, xap3, xap4, xap5]
  ext i; fin_cases i <;> simp [xT] <;> ring

theorem xred_5_1 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) (x : Fin 3 → ℤ) (hx : ¬ ((5 : Fin 6) = 1 ∧ x = 0)) :
    volume (xFam L 5 '' cellX a b L d ∩ (latR (xB L) x +ᵥ xFam L 1 '' cellX a b L d)) = 0 := by
  refine xreduce 5 1 3 x _ _ _ ?_ (xbase ha hb hc hd he hL 3 ![-x 0 - x 1, x 1, -x 2] (fun h => absurd h.1 (by decide)))
  intro z; rw [xlat]; simp only [xap0, xap1, xap2, xap3, xap4, xap5]
  ext i; fin_cases i <;> simp [xT] <;> ring

theorem xred_5_2 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) (x : Fin 3 → ℤ) (hx : ¬ ((5 : Fin 6) = 2 ∧ x = 0)) :
    volume (xFam L 5 '' cellX a b L d ∩ (latR (xB L) x +ᵥ xFam L 2 '' cellX a b L d)) = 0 := by
  refine xreduce 5 2 4 x _ _ _ ?_ (xbase ha hb hc hd he hL 4 ![-x 0 - x 1, x 1, -x 2] (fun h => absurd h.1 (by decide)))
  intro z; rw [xlat]; simp only [xap0, xap1, xap2, xap3, xap4, xap5]
  ext i; fin_cases i <;> simp [xT] <;> ring

theorem xred_5_3 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) (x : Fin 3 → ℤ) (hx : ¬ ((5 : Fin 6) = 3 ∧ x = 0)) :
    volume (xFam L 5 '' cellX a b L d ∩ (latR (xB L) x +ᵥ xFam L 3 '' cellX a b L d)) = 0 := by
  refine xreduce 5 3 1 x _ _ _ ?_ (xbase ha hb hc hd he hL 1 ![-x 0 - x 1, x 1, -x 2] (fun h => absurd h.1 (by decide)))
  intro z; rw [xlat]; simp only [xap0, xap1, xap2, xap3, xap4, xap5]
  ext i; fin_cases i <;> simp [xT] <;> ring

theorem xred_5_4 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) (x : Fin 3 → ℤ) (hx : ¬ ((5 : Fin 6) = 4 ∧ x = 0)) :
    volume (xFam L 5 '' cellX a b L d ∩ (latR (xB L) x +ᵥ xFam L 4 '' cellX a b L d)) = 0 := by
  refine xreduce 5 4 2 x _ _ _ ?_ (xbase ha hb hc hd he hL 2 ![-x 0 - x 1, x 1, -x 2] (fun h => absurd h.1 (by decide)))
  intro z; rw [xlat]; simp only [xap0, xap1, xap2, xap3, xap4, xap5]
  ext i; fin_cases i <;> simp [xT] <;> ring

theorem xred_5_5 (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) (x : Fin 3 → ℤ) (hx : ¬ ((5 : Fin 6) = 5 ∧ x = 0)) :
    volume (xFam L 5 '' cellX a b L d ∩ (latR (xB L) x +ᵥ xFam L 5 '' cellX a b L d)) = 0 := by
  refine xreduce 5 5 0 x _ _ _ ?_ (xbase ha hb hc hd he hL 0 ![-x 0 - x 1, x 1, -x 2] (by
    rintro ⟨-, h⟩
    have h0 := congrFun h 0; have h1 := congrFun h 1; have h2 := congrFun h 2
    simp at h0 h1 h2
    exact hx ⟨rfl, by funext i; fin_cases i <;> simp <;> omega⟩))
  intro z; rw [xlat]; simp only [xap0, xap1, xap2, xap3, xap4, xap5]
  ext i; fin_cases i <;> simp [xT] <;> ring

theorem xPts_finite (a b L d : ℝ) : (xPts a b L d).Finite := by unfold xPts; exact Set.toFinite _

/-- **the tiling by Goldberg's 12-X**, for every inner point and every `0 ≤ d ≤ L`: six copies and the lattice -/
theorem cellX_isTiling (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 ≤ d) (he : 0 ≤ L - d) (hL : 0 < L) :
    IsTiling (cellX a b L d) (fun p : Fin 6 × (Fin 3 → ℤ) =>
      (xFam L p.1).trans (AffineIsometryEquiv.constVAdd ℝ Space (latR (xB L) p.2))) := by
  have hdet : rdet (xB L 0) (xB L 1) (xB L 2) = 36 * L := by simp [xB, rdet]; ring
  have hpos : 0 < 36 * L := by linarith
  refine tiling_of_cells (b := xB L) (by rw [hdet]; exact hpos.ne') ((xPts_finite a b L d).isCompact_convexHull (𝕜 := ℝ))
    (convex_convexHull ℝ _) (xFam L) ?_ ?_
  · intro k k' x hkx
    fin_cases k <;> fin_cases k'
    · exact xred_0_0 ha hb hc hd he hL x hkx
    · exact xred_0_1 ha hb hc hd he hL x hkx
    · exact xred_0_2 ha hb hc hd he hL x hkx
    · exact xred_0_3 ha hb hc hd he hL x hkx
    · exact xred_0_4 ha hb hc hd he hL x hkx
    · exact xred_0_5 ha hb hc hd he hL x hkx
    · exact xred_1_0 ha hb hc hd he hL x hkx
    · exact xred_1_1 ha hb hc hd he hL x hkx
    · exact xred_1_2 ha hb hc hd he hL x hkx
    · exact xred_1_3 ha hb hc hd he hL x hkx
    · exact xred_1_4 ha hb hc hd he hL x hkx
    · exact xred_1_5 ha hb hc hd he hL x hkx
    · exact xred_2_0 ha hb hc hd he hL x hkx
    · exact xred_2_1 ha hb hc hd he hL x hkx
    · exact xred_2_2 ha hb hc hd he hL x hkx
    · exact xred_2_3 ha hb hc hd he hL x hkx
    · exact xred_2_4 ha hb hc hd he hL x hkx
    · exact xred_2_5 ha hb hc hd he hL x hkx
    · exact xred_3_0 ha hb hc hd he hL x hkx
    · exact xred_3_1 ha hb hc hd he hL x hkx
    · exact xred_3_2 ha hb hc hd he hL x hkx
    · exact xred_3_3 ha hb hc hd he hL x hkx
    · exact xred_3_4 ha hb hc hd he hL x hkx
    · exact xred_3_5 ha hb hc hd he hL x hkx
    · exact xred_4_0 ha hb hc hd he hL x hkx
    · exact xred_4_1 ha hb hc hd he hL x hkx
    · exact xred_4_2 ha hb hc hd he hL x hkx
    · exact xred_4_3 ha hb hc hd he hL x hkx
    · exact xred_4_4 ha hb hc hd he hL x hkx
    · exact xred_4_5 ha hb hc hd he hL x hkx
    · exact xred_5_0 ha hb hc hd he hL x hkx
    · exact xred_5_1 ha hb hc hd he hL x hkx
    · exact xred_5_2 ha hb hc hd he hL x hkx
    · exact xred_5_3 ha hb hc hd he hL x hkx
    · exact xred_5_4 ha hb hc hd he hL x hkx
    · exact xred_5_5 ha hb hc hd he hL x hkx
  · rw [hdet, abs_of_pos hpos]
    simp only [Fin.sum_univ_succ, Fin.sum_univ_zero, volume_isometry_image]
    have hv := cellX_volume ha hb hc hd he hL
    have hs : ∀ (x y : ℝ) (z w : ENNReal), ENNReal.ofReal x ≤ z → ENNReal.ofReal y ≤ w →
        ENNReal.ofReal (x + y) ≤ z + w := fun x y z w h1 h2 => ENNReal.ofReal_add_le.trans (add_le_add h1 h2)
    have hv0 : ENNReal.ofReal 0 ≤ (0 : ENNReal) := by simp
    rw [show 36 * L = 6 * L + (6 * L + (6 * L + (6 * L + (6 * L + (6 * L + 0))))) by ring]
    exact hs _ _ _ _ hv (hs _ _ _ _ hv (hs _ _ _ _ hv (hs _ _ _ _ hv (hs _ _ _ _ hv (hs _ _ _ _ hv hv0)))))

/-- **Goldberg's 12-X fills space, for every inner point `P = a E₂ + b E₃` of the triangle and every `0 ≤ d ≤ L`** -/
theorem area3_12X_family (ha : 0 < a) (hb : 0 < b) (hab : a + b < 1) (hd : 0 ≤ d) (hdL : d ≤ L) (hL : 0 < L) :
    FillsSpace (cellX a b L d) := ⟨_, _, cellX_isTiling ha hb (by linarith) hd (by linarith) hL⟩

/-- **Goldberg's 12-X-0 (`d = L`) fills space, for every inner point of the triangle** -/
theorem area3_12X0_family (ha : 0 < a) (hb : 0 < b) (hab : a + b < 1) (hL : 0 < L) :
    FillsSpace (cellX a b L L) := area3_12X_family ha hb hab hL.le le_rfl hL

#print axioms area3_12X_family
#print axioms area3_12X0_family

end XFam

end GoldbergRevisited
