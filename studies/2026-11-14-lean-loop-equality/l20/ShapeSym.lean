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

/-! ## Translations by multiples of 3 -/

/-- Translation by `(3 i, 3 j)`. -/
def tr3 (i j : ℤ) (p : ℤ × ℤ) : ℤ × ℤ := p + (3 * i, 3 * j)

lemma isSite_tr3 (σ : ℤ → ZMod 3) (i j : ℤ) (v : Atom) : IsSite σ (liftA (tr3 i j) v) ↔ IsSite σ v := by
  obtain ⟨k, ⟨x, y⟩, u⟩ := v
  have h3 : ((3 : ℤ) : ZMod 3) = 0 := by decide
  simp only [IsSite, liftA, tr3, Prod.mk_add_mk]; push_cast
  simp only [show (3 : ZMod 3) = 0 from by decide, zero_mul, add_zero]

theorem nbr_tr3 (σ : ℤ → ZMod 3) (i j : ℤ) (v : Atom) :
    nbr σ (liftA (tr3 i j) v) = (nbr σ v).image (liftA (tr3 i j)) := by
  obtain ⟨k, p, u⟩ := v
  rcases fin2_cases u with rfl | rfl
  · simp only [liftA, tr3, nbr_lower, Finset.image_insert, Finset.image_image]
    congr 1; congr 1; funext d; simp only [Function.comp]; congr 1; congr 1; simp only [tr3]; ext <;> simp <;> ring
  · simp only [liftA, tr3, nbr_upper, Finset.image_insert, Finset.image_image]
    congr 1; congr 1; funext d; simp only [Function.comp]; congr 1; congr 1; simp only [tr3]; ext <;> simp <;> ring

lemma tr3_injective (i j : ℤ) : Function.Injective (tr3 i j) := fun p q h => by simpa [tr3] using h

theorem bond_tr3 {σ : ℤ → ZMod 3} (hσ : IsStacking σ) (i j : ℤ) {v w : Atom} :
    Bond σ (liftA (tr3 i j) v) (liftA (tr3 i j) w) ↔ Bond σ v w := by
  by_cases hv : IsSite σ v
  · rw [bond_iff hσ ((isSite_tr3 σ i j v).mpr hv), bond_iff hσ hv, nbr_tr3,
      (liftA_injective (tr3_injective i j)).mem_finset_image]
  · constructor
    · intro h; exact absurd ((isSite_tr3 σ i j v).mp h.1) hv
    · intro h; exact absurd h.1 hv

theorem isSym_tr3 {σ : ℤ → ZMod 3} (hσ : IsStacking σ) (k i j : ℤ) : IsSym σ σ k (tr3 i j) (liftA (tr3 i j)) :=
  ⟨liftA_injective (tr3_injective i j),
    liftA_surjective (fun p => ⟨p + (-(3 * i), -(3 * j)), by simp only [tr3]; ext <;> simp⟩), fun _ => rfl, fun _ => Iff.rfl,
    fun _ _ => bond_tr3 hσ i j⟩

lemma typB_tr3 (i j : ℤ) (w y : Atom) : typB (liftA (tr3 i j) w) y = typB w y := by
  obtain ⟨k, ⟨x1, x2⟩, u⟩ := w; obtain ⟨k', ⟨y1, y2⟩, u'⟩ := y
  simp only [typB, liftA, tr3, Prod.mk_add_mk]
  rw [Bool.eq_iff_iff]; simp only [Bool.and_eq_true, beq_iff_eq]
  constructor <;> rintro ⟨⟨⟨h1, h2⟩, h3⟩, h4⟩ <;> exact ⟨⟨⟨h1, h2⟩, by omega⟩, by omega⟩

lemma keepsType_tr3 (i j : ℤ) : KeepsType (liftA (tr3 i j)) := by
  rintro ⟨k, ⟨w1, w2⟩, u⟩ ⟨k', ⟨y1, y2⟩, u'⟩
  simp only [typB, liftA, tr3, Prod.mk_add_mk]
  rw [Bool.eq_iff_iff]; simp only [Bool.and_eq_true, beq_iff_eq]
  constructor <;> rintro ⟨⟨⟨h1, h2⟩, h3⟩, h4⟩ <;> exact ⟨⟨⟨h1, h2⟩, by omega⟩, by omega⟩

/-- **Shape values are invariant under translation by multiples of 3.** -/
theorem shapeValRS_tr3 {σ : ℤ → ZMod 3} (hσ : IsStacking σ) (k : ℤ) (v : Atom) (r s : ℕ) (i j : ℤ)
    (p₁ p₂ p₃ p₄ : ℤ × ℤ) :
    shapeValRS σ k (0, 0) v r s (tr3 i j p₁) (tr3 i j p₂) (tr3 i j p₃) (tr3 i j p₄) =
      shapeValRS σ k (0, 0) v r s p₁ p₂ p₃ p₄ := by
  have hw : ∀ (a b c d : ℤ × ℤ) (n : ℕ), wRootL (mirS σ) (-k) (tr3 i j a) (tr3 i j b) (tr3 i j c) (tr3 i j d) n (mirA v) =
      wRootL (mirS σ) (-k) a b c d n (mirA v) := by
    intro a b c d n
    have e : mirA v = liftA (tr3 i j) (liftA (tr3 (-i) (-j)) (mirA v)) := by
      obtain ⟨k0, p0, u0⟩ := mirA v; simp only [liftA, tr3]; congr 2; ext <;> simp
    conv_lhs => rw [e]
    rw [wRootL_sym (isSym_tr3 (mirS_isStacking hσ) (-k) i j) (keepsType_tr3 i j)]
    exact wRootL_typB_congr _ _ _ _ _ _ _ (typB_tr3 (-i) (-j) (mirA v))
  have hm : ∀ (a b c d : ℤ × ℤ) (n : ℕ), meetCountL σ k (tr3 i j a) (tr3 i j b) (tr3 i j c) (tr3 i j d) n =
      meetCountL σ k a b c d n := fun a b c d n => meetCountL_sym (isSym_tr3 hσ k i j) a b c d n
  have hz : ∀ p : ℤ × ℤ, (0, 0) - tr3 i j p = tr3 (-i) (-j) ((0, 0) - p) := fun p => by
    simp only [tr3]; ext <;> simp <;> ring
  have hm' : ∀ (a b c d : ℤ × ℤ) (n : ℕ), meetCountL σ k (tr3 (-i) (-j) a) (tr3 (-i) (-j) b) (tr3 (-i) (-j) c)
      (tr3 (-i) (-j) d) n = meetCountL σ k a b c d n := fun a b c d n => meetCountL_sym (isSym_tr3 hσ k (-i) (-j)) a b c d n
  unfold shapeValRS wRL aFL
  simp only [hw, hz, hm, hm']

end LoopEqualityProof
