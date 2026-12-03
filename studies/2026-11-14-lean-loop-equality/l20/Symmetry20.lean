module

public import Mathlib
public import LoopEquality.Network

@[expose] public section

/-!
# The symmetries of the column of an atom (length 20, milestone 1)

The rotation `rotP (x, y) = (-x - y, x)` (a third of a turn in the basis `a₁, a₂` at 60°) and the mirror
`mirP (x, y) = (y, x)` fix the column of the origin, keep every position class and the triangle `triD` of bond
directions, so they carry the network of a stacking `σ` onto itself; the half-turn `p ↦ -p` carries it onto the network
of the negated stacking `negS σ`. Each lifts to atoms (`liftA`) and commutes with the neighbour function:
`nbr_rot`, `nbr_mir`, `nbr_neg`. Together they give the 12 maps that cut the length-20 data twelvefold.

With Claude (Anthropic).
-/

namespace LoopEqualityProof.Sym20

/-- A third of a turn about the origin. -/
def rotP (p : ℤ × ℤ) : ℤ × ℤ := (-p.1 - p.2, p.1)
/-- The mirror exchanging the two coordinates. -/
def mirP (p : ℤ × ℤ) : ℤ × ℤ := (p.2, p.1)
/-- The half-turn about the origin. -/
def negP (p : ℤ × ℤ) : ℤ × ℤ := -p
/-- A planar map applied to an atom (bilayer and level kept). -/
def liftA (f : ℤ × ℤ → ℤ × ℤ) (v : Atom) : Atom := (v.1, f v.2.1, v.2.2)
/-- The negated stacking: every position `s` replaced by `-s`. -/
def negS (σ : ℤ → ZMod 3) : ℤ → ZMod 3 := fun j => -σ j

lemma rotP_sub (p q : ℤ × ℤ) : rotP (p - q) = rotP p - rotP q := by
  simp only [rotP, Prod.fst_sub, Prod.snd_sub, Prod.mk_sub_mk]; congr 1; ring
lemma rotP_add (p q : ℤ × ℤ) : rotP (p + q) = rotP p + rotP q := by
  simp only [rotP, Prod.fst_add, Prod.snd_add, Prod.mk_add_mk]; congr 1; ring
lemma rotP_neg (p : ℤ × ℤ) : rotP (-p) = -rotP p := by
  simp only [rotP, Prod.fst_neg, Prod.snd_neg, Prod.neg_mk]; congr 1; ring
lemma mirP_sub (p q : ℤ × ℤ) : mirP (p - q) = mirP p - mirP q := rfl
lemma mirP_add (p q : ℤ × ℤ) : mirP (p + q) = mirP p + mirP q := rfl
lemma mirP_neg (p : ℤ × ℤ) : mirP (-p) = -mirP p := rfl

lemma triD_image_rotP : triD.image rotP = triD := by decide
lemma triD_image_mirP : triD.image mirP = triD := by decide
lemma shortVecs_image_rotP : shortVecs.image rotP = shortVecs := by decide
lemma shortVecs_image_mirP : shortVecs.image mirP = shortVecs := by decide

lemma sd_rotP (σ : ℤ → ZMod 3) (k : ℤ) (d : ℤ × ℤ) : sd σ k (rotP d) = rotP (sd σ k d) := by
  unfold sd; split_ifs <;> simp [rotP_neg]
lemma sd_mirP (σ : ℤ → ZMod 3) (k : ℤ) (d : ℤ × ℤ) : sd σ k (mirP d) = mirP (sd σ k d) := by
  unfold sd; split_ifs <;> simp [mirP_neg]
lemma sd_negS {σ : ℤ → ZMod 3} (hσ : IsStacking σ) (k : ℤ) (d : ℤ × ℤ) : sd (negS σ) k d = -sd σ k d := by
  have key : ∀ a b : ZMod 3, a ≠ b → (-a - -b = 1 ↔ ¬ a - b = 1) := by decide
  have h := key _ _ (hσ k)
  unfold sd negS; split_ifs with h1 h2 h2 <;> simp_all

lemma isSite_rot (σ : ℤ → ZMod 3) (v : Atom) : IsSite σ (liftA rotP v) ↔ IsSite σ v := by
  obtain ⟨k, ⟨x, y⟩, u⟩ := v
  have key : ∀ a b s : ZMod 3, (-a - b = s ∧ a = s) ↔ (a = s ∧ b = s) := by decide
  simp only [IsSite, liftA, rotP]; push_cast; exact key _ _ _
lemma isSite_mir (σ : ℤ → ZMod 3) (v : Atom) : IsSite σ (liftA mirP v) ↔ IsSite σ v := by
  obtain ⟨k, ⟨x, y⟩, u⟩ := v
  simp only [IsSite, liftA, mirP]; exact and_comm
lemma isSite_neg (σ : ℤ → ZMod 3) (v : Atom) : IsSite (negS σ) (liftA negP v) ↔ IsSite σ v := by
  obtain ⟨k, ⟨x, y⟩, u⟩ := v
  simp only [IsSite, liftA, negP, negS, Prod.fst_neg, Prod.snd_neg, Int.cast_neg]
  exact and_congr neg_inj neg_inj

/-- **The rotation commutes with the neighbour function.** -/
theorem nbr_rot (σ : ℤ → ZMod 3) (v : Atom) : nbr σ (liftA rotP v) = (nbr σ v).image (liftA rotP) := by
  obtain ⟨k, p, u⟩ := v
  rcases fin2_cases u with rfl | rfl
  · simp only [liftA, nbr_lower, Finset.image_insert, Finset.image_image]
    congr 1
    conv_lhs => rw [← triD_image_rotP, Finset.image_image]
    congr 1; funext d; simp [Function.comp, liftA, sd_rotP, rotP_sub]
  · simp only [liftA, nbr_upper, Finset.image_insert, Finset.image_image]
    congr 1
    conv_lhs => rw [← triD_image_rotP, Finset.image_image]
    congr 1; funext d; simp [Function.comp, liftA, sd_rotP, rotP_add]

/-- **The mirror commutes with the neighbour function.** -/
theorem nbr_mir (σ : ℤ → ZMod 3) (v : Atom) : nbr σ (liftA mirP v) = (nbr σ v).image (liftA mirP) := by
  obtain ⟨k, p, u⟩ := v
  rcases fin2_cases u with rfl | rfl
  · simp only [liftA, nbr_lower, Finset.image_insert, Finset.image_image]
    congr 1
    conv_lhs => rw [← triD_image_mirP, Finset.image_image]
    congr 1; funext d; simp [Function.comp, liftA, sd_mirP, mirP_sub]
  · simp only [liftA, nbr_upper, Finset.image_insert, Finset.image_image]
    congr 1
    conv_lhs => rw [← triD_image_mirP, Finset.image_image]
    congr 1; funext d; simp [Function.comp, liftA, sd_mirP, mirP_add]

/-- **The half-turn carries the neighbours in `σ` to the neighbours in the negated stacking.** -/
theorem nbr_neg {σ : ℤ → ZMod 3} (hσ : IsStacking σ) (v : Atom) :
    nbr (negS σ) (liftA negP v) = (nbr σ v).image (liftA negP) := by
  obtain ⟨k, p, u⟩ := v
  rcases fin2_cases u with rfl | rfl
  · simp only [liftA, nbr_lower, Finset.image_insert, Finset.image_image]
    congr 1; congr 1; funext d; simp [Function.comp, liftA, negP, sd_negS hσ]; abel
  · simp only [liftA, nbr_upper, Finset.image_insert, Finset.image_image]
    congr 1; congr 1; funext d; simp [Function.comp, liftA, negP, sd_negS hσ]; abel

lemma rotP_rotP_rotP (p : ℤ × ℤ) : rotP (rotP (rotP p)) = p := by
  simp only [rotP]; ext <;> simp; ring
lemma liftA_injective {f : ℤ × ℤ → ℤ × ℤ} (hf : Function.Injective f) : Function.Injective (liftA f) := by
  rintro ⟨k, p, u⟩ ⟨k', p', u'⟩ h
  simp only [liftA, Prod.mk.injEq] at h
  obtain ⟨h1, h2, h3⟩ := h; rw [h1, hf h2, h3]
lemma rotP_injective : Function.Injective rotP := fun p q h => by
  have := congrArg (fun z => rotP (rotP z)) h; simpa [rotP_rotP_rotP] using this
lemma mirP_injective : Function.Injective mirP := fun p q h => by
  have := congrArg mirP h; simpa [mirP] using this
lemma negP_injective : Function.Injective negP := neg_injective

lemma mem_shortVecs_rot (d : ℤ × ℤ) : rotP d ∈ shortVecs ↔ d ∈ shortVecs := by
  conv_lhs => rw [← shortVecs_image_rotP]
  exact rotP_injective.mem_finset_image
lemma mem_shortVecs_mir (d : ℤ × ℤ) : mirP d ∈ shortVecs ↔ d ∈ shortVecs := by
  conv_lhs => rw [← shortVecs_image_mirP]
  exact mirP_injective.mem_finset_image
lemma shortVecs_image_negP : shortVecs.image negP = shortVecs := by decide
lemma mem_shortVecs_neg (d : ℤ × ℤ) : negP d ∈ shortVecs ↔ d ∈ shortVecs := by
  conv_lhs => rw [← shortVecs_image_negP]
  exact negP_injective.mem_finset_image
lemma negP_sub (p q : ℤ × ℤ) : negP p - negP q = negP (p - q) := by simp only [negP]; abel

/-- **Bonds go to bonds** under the rotation (any letters). -/
theorem bond_rot (σ : ℤ → ZMod 3) {v w : Atom} : Bond σ (liftA rotP v) (liftA rotP w) ↔ Bond σ v w := by
  unfold Bond; rw [isSite_rot, isSite_rot]
  obtain ⟨k, p, u⟩ := v; obtain ⟨k', q, u'⟩ := w
  simp only [liftA, rotP_injective.eq_iff, ← rotP_sub, mem_shortVecs_rot]

/-- **Bonds go to bonds** under the mirror (any letters). -/
theorem bond_mir (σ : ℤ → ZMod 3) {v w : Atom} : Bond σ (liftA mirP v) (liftA mirP w) ↔ Bond σ v w := by
  unfold Bond; rw [isSite_mir, isSite_mir]
  obtain ⟨k, p, u⟩ := v; obtain ⟨k', q, u'⟩ := w
  simp only [liftA, mirP_injective.eq_iff, ← mirP_sub, mem_shortVecs_mir]

/-- **Bonds of `σ` go to bonds of the negated letters** under the half-turn (any letters). -/
theorem bond_neg (σ : ℤ → ZMod 3) {v w : Atom} : Bond (negS σ) (liftA negP v) (liftA negP w) ↔ Bond σ v w := by
  unfold Bond; rw [isSite_neg, isSite_neg]
  obtain ⟨k, p, u⟩ := v; obtain ⟨k', q, u'⟩ := w
  simp only [liftA, negP_injective.eq_iff, negP_sub, mem_shortVecs_neg]

end LoopEqualityProof.Sym20
