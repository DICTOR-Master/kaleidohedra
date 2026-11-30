module

public import Mathlib
public import LoopEquality.ShapeVal18
public import LoopEquality.Equivariance20

@[expose] public section

/-!
# Shape values are invariant under the column's rotation and mirror (length 20, milestone 3a)

`shapeValRS σ k (0, 0) v r s` is unchanged when the four points of a shape are rotated by `rotP` or mirrored by `mirP`,
provided the planar point of `v` has equal coordinates mod 3 (true at every site). So the sum over the shape classes can be
taken over orbit representatives, each with its orbit size.

With Claude (Anthropic).
-/

namespace LoopEqualityProof

open Sym20

lemma wRootL_typB_congr (τ : ℤ → ZMod 3) (k : ℤ) (a b c d : ℤ × ℤ) (s : ℕ) {w w' : Atom}
    (h : ∀ y, typB w' y = typB w y) : wRootL τ k a b c d s w' = wRootL τ k a b c d s w := by
  unfold wRootL; simp only [show typB w' = typB w from funext h]

lemma typB_rot_self {w : Atom} (hw : (w.2.1.1 - w.2.1.2) % 3 = 0) (y : Atom) : typB (liftA rotP w) y = typB w y := by
  obtain ⟨k, ⟨x1, x2⟩, u⟩ := w; obtain ⟨k', ⟨y1, y2⟩, u'⟩ := y
  simp only at hw
  simp only [typB, liftA, rotP]
  rw [Bool.eq_iff_iff]; simp only [Bool.and_eq_true, beq_iff_eq]
  constructor <;> rintro ⟨⟨⟨h1, h2⟩, h3⟩, h4⟩ <;> exact ⟨⟨⟨h1, h2⟩, by omega⟩, by omega⟩

lemma typB_mir_self {w : Atom} (hw : (w.2.1.1 - w.2.1.2) % 3 = 0) (y : Atom) : typB (liftA mirP w) y = typB w y := by
  obtain ⟨k, ⟨x1, x2⟩, u⟩ := w; obtain ⟨k', ⟨y1, y2⟩, u'⟩ := y
  simp only at hw
  simp only [typB, liftA, mirP]
  rw [Bool.eq_iff_iff]; simp only [Bool.and_eq_true, beq_iff_eq]
  constructor <;> rintro ⟨⟨⟨h1, h2⟩, h3⟩, h4⟩ <;> exact ⟨⟨⟨h1, h2⟩, by omega⟩, by omega⟩

/-- A planar symmetry of the column for the stacking `σ` at bilayer `k` and for `mirS σ` at `-k`, fixing the origin. -/
structure ColSym (σ : ℤ → ZMod 3) (k : ℤ) (f : ℤ × ℤ → ℤ × ℤ) : Prop where
  far : IsSym σ σ k f (liftA f)
  root : IsSym (mirS σ) (mirS σ) (-k) f (liftA f)
  keeps : KeepsType (liftA f)
  self : ∀ w : Atom, (w.2.1.1 - w.2.1.2) % 3 = 0 → ∀ y, typB (liftA f w) y = typB w y
  neg : ∀ p, f (-p) = -f p

theorem colSym_rot {σ : ℤ → ZMod 3} (hσ : IsStacking σ) (k : ℤ) : ColSym σ k rotP :=
  ⟨isSym_rot hσ k, isSym_rot (mirS_isStacking hσ) (-k), keepsType_rot, fun _ hw => typB_rot_self hw, rotP_neg⟩
theorem colSym_mir {σ : ℤ → ZMod 3} (hσ : IsStacking σ) (k : ℤ) : ColSym σ k mirP :=
  ⟨isSym_mir hσ k, isSym_mir (mirS_isStacking hσ) (-k), keepsType_mir, fun _ hw => typB_mir_self hw, mirP_neg⟩

lemma wRL_sym {σ : ℤ → ZMod 3} {k : ℤ} {f : ℤ × ℤ → ℤ × ℤ} (h : ColSym σ k f) {v : Atom}
    (hv : (v.2.1.1 - v.2.1.2) % 3 = 0) (m : (ℤ × ℤ) × (ℤ × ℤ) × (ℤ × ℤ) × (ℤ × ℤ)) (n : ℕ) :
    wRL σ k v (f m.1, f m.2.1, f m.2.2.1, f m.2.2.2) n = wRL σ k v m n := by
  unfold wRL
  have hm : ((mirA v).2.1.1 - (mirA v).2.1.2) % 3 = 0 := hv
  rw [← wRootL_typB_congr _ _ _ _ _ _ _ (h.self _ hm)]
  exact wRootL_sym h.root h.keeps _ _ _ _ _ _

lemma aFL_sym {σ : ℤ → ZMod 3} {k : ℤ} {f : ℤ × ℤ → ℤ × ℤ} (h : ColSym σ k f)
    (m : (ℤ × ℤ) × (ℤ × ℤ) × (ℤ × ℤ) × (ℤ × ℤ)) (n : ℕ) :
    aFL σ k (0, 0) (f m.1, f m.2.1, f m.2.2.1, f m.2.2.2) n = aFL σ k (0, 0) m n := by
  unfold aFL
  have z : ∀ p : ℤ × ℤ, (0, 0) - f p = f ((0, 0) - p) := fun p => by
    rw [show ((0, 0) : ℤ × ℤ) = 0 from rfl, zero_sub, zero_sub, h.neg]
  simp only [z, meetCountL_sym h.far]

/-- **Shape values are invariant** under a symmetry of the column. -/
theorem shapeValRS_sym {σ : ℤ → ZMod 3} {k : ℤ} {f : ℤ × ℤ → ℤ × ℤ} (h : ColSym σ k f) {v : Atom}
    (hv : (v.2.1.1 - v.2.1.2) % 3 = 0) (r s : ℕ) (p₁ p₂ p₃ p₄ : ℤ × ℤ) :
    shapeValRS σ k (0, 0) v r s (f p₁) (f p₂) (f p₃) (f p₄) = shapeValRS σ k (0, 0) v r s p₁ p₂ p₃ p₄ := by
  unfold shapeValRS
  simp only []
  rw [wRL_sym h hv (p₁, p₂, p₃, p₄), wRL_sym h hv (p₁, p₃, p₂, p₄), wRL_sym h hv (p₁, p₄, p₂, p₃),
    aFL_sym h (p₁, p₂, p₃, p₄), aFL_sym h (p₁, p₃, p₂, p₄), aFL_sym h (p₁, p₄, p₂, p₃)]

end LoopEqualityProof
