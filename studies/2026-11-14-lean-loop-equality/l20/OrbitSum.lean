module

public import Mathlib
public import LoopEquality.ShapeSym

@[expose] public section

/-!
# The value of a shape class depends only on its orbit (length 20, milestone 3b part ii)

`valS σ k c v S` is the value of a four-point set `S`: the sum over its translates of `G18`, as in `shape_sum18`, which equals
`shapeValRS (6, 8) + (8, 6)` for any ordering of `S`. So it does not depend on the order of the points, and by
`shapeValRS_sym` and `shapeValRS_tr3` it is unchanged under the column's rotation and mirror and under translations by
multiples of 3 (`valS_colSym`, `valS_tr3`). `sum_orbits`: a sum over a disjoint union of orbits is the sum over representatives
times the orbit sizes.

With Claude (Anthropic).
-/

namespace LoopEqualityProof

open Sym20

/-- The value of a four-point set. -/
noncomputable def valS (σ : ℤ → ZMod 3) (k : ℤ) (c : ℤ × ℤ) (v : Atom) (S : Finset (ℤ × ℤ)) : ℤ :=
  ∑ f ∈ T18 v S, G18 σ k c (posA (sc f) v) S

/-- Points of the position of bilayer `k`. -/
def ClassK (σ : ℤ → ZMod 3) (k : ℤ) (p : ℤ × ℤ) : Prop := (p.1 : ZMod 3) = σ k ∧ (p.2 : ZMod 3) = σ k

lemma valS_eq (σ : ℤ → ZMod 3) (k : ℤ) (hc : GoodCentre σ k (0, 0)) (v : Atom) {p₁ p₂ p₃ p₄ : ℤ × ℤ}
    (hD : Dist4 p₁ p₂ p₃ p₄) (hV : ∀ p ∈ ({p₁, p₂, p₃, p₄} : Finset (ℤ × ℤ)), ClassK σ k p) :
    valS σ k (0, 0) v {p₁, p₂, p₃, p₄} =
      shapeValRS σ k (0, 0) v 6 8 p₁ p₂ p₃ p₄ + shapeValRS σ k (0, 0) v 8 6 p₁ p₂ p₃ p₄ :=
  shape_sum18 hc v hD hV

lemma dist4_map {f : ℤ × ℤ → ℤ × ℤ} (hf : Function.Injective f) {p₁ p₂ p₃ p₄ : ℤ × ℤ} (hD : Dist4 p₁ p₂ p₃ p₄) :
    Dist4 (f p₁) (f p₂) (f p₃) (f p₄) := by
  obtain ⟨h1, h2, h3, h4, h5, h6⟩ := hD
  exact ⟨hf.ne h1, hf.ne h2, hf.ne h3, hf.ne h4, hf.ne h5, hf.ne h6⟩

lemma image_four (f : ℤ × ℤ → ℤ × ℤ) (p₁ p₂ p₃ p₄ : ℤ × ℤ) :
    ({p₁, p₂, p₃, p₄} : Finset (ℤ × ℤ)).image f = {f p₁, f p₂, f p₃, f p₄} := by
  simp [Finset.image_insert, Finset.image_singleton]

/-- **Invariance under a column symmetry** that keeps the position classes. -/
theorem valS_colSym {σ : ℤ → ZMod 3} {k : ℤ} {f : ℤ × ℤ → ℤ × ℤ} (h : ColSym σ k f) (hf : Function.Injective f)
    (hcl : ∀ p, ClassK σ k p → ClassK σ k (f p)) (hc : GoodCentre σ k (0, 0)) {v : Atom}
    (hv : (v.2.1.1 - v.2.1.2) % 3 = 0) {p₁ p₂ p₃ p₄ : ℤ × ℤ} (hD : Dist4 p₁ p₂ p₃ p₄)
    (hV : ∀ p ∈ ({p₁, p₂, p₃, p₄} : Finset (ℤ × ℤ)), ClassK σ k p) :
    valS σ k (0, 0) v (({p₁, p₂, p₃, p₄} : Finset (ℤ × ℤ)).image f) = valS σ k (0, 0) v {p₁, p₂, p₃, p₄} := by
  have hV' : ∀ p ∈ ({f p₁, f p₂, f p₃, f p₄} : Finset (ℤ × ℤ)), ClassK σ k p := by
    intro p hp; simp only [Finset.mem_insert, Finset.mem_singleton] at hp
    rcases hp with rfl | rfl | rfl | rfl <;> exact hcl _ (hV _ (by simp))
  rw [image_four, valS_eq σ k hc v (dist4_map hf hD) hV', valS_eq σ k hc v hD hV,
    shapeValRS_sym h hv, shapeValRS_sym h hv]

/-- **Invariance under translation by multiples of 3.** -/
theorem valS_tr3 {σ : ℤ → ZMod 3} (hσ : IsStacking σ) {k : ℤ} (hc : GoodCentre σ k (0, 0)) (v : Atom) (i j : ℤ)
    {p₁ p₂ p₃ p₄ : ℤ × ℤ} (hD : Dist4 p₁ p₂ p₃ p₄) (hV : ∀ p ∈ ({p₁, p₂, p₃, p₄} : Finset (ℤ × ℤ)), ClassK σ k p) :
    valS σ k (0, 0) v (({p₁, p₂, p₃, p₄} : Finset (ℤ × ℤ)).image (tr3 i j)) = valS σ k (0, 0) v {p₁, p₂, p₃, p₄} := by
  have hcl : ∀ p, ClassK σ k p → ClassK σ k (tr3 i j p) := by
    rintro ⟨x, y⟩ ⟨h1, h2⟩
    simp only [ClassK, tr3, Prod.mk_add_mk] at h1 h2 ⊢; push_cast
    simp only [show (3 : ZMod 3) = 0 from by decide, zero_mul, add_zero]; exact ⟨h1, h2⟩
  have hV' : ∀ p ∈ ({tr3 i j p₁, tr3 i j p₂, tr3 i j p₃, tr3 i j p₄} : Finset (ℤ × ℤ)), ClassK σ k p := by
    intro p hp; simp only [Finset.mem_insert, Finset.mem_singleton] at hp
    rcases hp with rfl | rfl | rfl | rfl <;> exact hcl _ (hV _ (by simp))
  rw [image_four, valS_eq σ k hc v (dist4_map (tr3_injective i j) hD) hV', valS_eq σ k hc v hD hV,
    shapeValRS_tr3 hσ, shapeValRS_tr3 hσ]

/-- The rotation keeps the position classes. -/
lemma classK_rot (σ : ℤ → ZMod 3) (k : ℤ) (p : ℤ × ℤ) (h : ClassK σ k p) : ClassK σ k (rotP p) := by
  obtain ⟨x, y⟩ := p; obtain ⟨h1, h2⟩ := h
  have key : ∀ a b s : ZMod 3, a = s → b = s → -a - b = s := by decide
  simp only [ClassK, rotP] at h1 h2 ⊢; push_cast; exact ⟨key _ _ _ h1 h2, h1⟩
lemma classK_mir (σ : ℤ → ZMod 3) (k : ℤ) (p : ℤ × ℤ) (h : ClassK σ k p) : ClassK σ k (mirP p) :=
  ⟨h.2, h.1⟩

/-- **Orbit sums.** If `Z` is the disjoint union of the orbits `O r` (`r ∈ R`) and `V` is constant on each orbit, the sum over
`Z` is the sum over the representatives times the orbit sizes. -/
theorem sum_orbits {α : Type*} [DecidableEq α] (R : Finset α) (O : α → Finset α) (V : α → ℤ)
    (hdisj : (R : Set α).PairwiseDisjoint O) (hconst : ∀ r ∈ R, ∀ s ∈ O r, V s = V r) :
    ∑ s ∈ R.biUnion O, V s = ∑ r ∈ R, ((O r).card : ℤ) * V r := by
  rw [Finset.sum_biUnion hdisj]
  refine Finset.sum_congr rfl fun r hr => ?_
  rw [Finset.sum_congr rfl (hconst r hr), Finset.sum_const, nsmul_eq_mul]

end LoopEqualityProof
