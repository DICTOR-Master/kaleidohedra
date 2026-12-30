/-
The heptahedra of the deltahedra: the Dehn invariants of the solids that the Dehn Canon reaches (30 Dec 2026).

* `bipSet`: the triangular bipyramid J12 with corners (−1,−1,−1), (1,1,−1), (1,−1,1), (−1,1,1), (5/3,5/3,5/3) (edge
  2√2), as the intersection of its six face half-spaces. `bip_eq_union`: it is the regular tetrahedron `tetraSet` of
  the Dehn Canon together with its mirror image `mir '' tetraSet` in the face x + y + z = 1 (two regular tetrahedra on
  a common face). `dehnSet_bip`: its Dehn invariant is twice that of the regular tetrahedron (cut along the common
  face, `dehnSet_cut`; the mirror image has the same invariant, `dehnSet_image`). `dehnSet_bip_ne_zero`: not zero, and
  `bip_copy_ne_zero`: not zero for every similar copy (any size, any position).
* `tetra_ne_zero`, `oct_ne_zero`, `ico_ne_zero`: the three Platonic deltahedra, from the Dehn Canon
  (`dehnSet_tetra_ne_zero`, `dehnSet_oct_ne_zero`, `dehnSet_ico_ne_zero`), restated for every similar copy.

Not here: the pentagonal bipyramid J13, the snub disphenoid J84, the triaugmented triangular prism J51 and the
gyroelongated square bipyramid J17 (see the Lean note of the paper for the obstacle of each).
Uses DICTO's Dehn Canon (DICTOR-Master/dehn-canon-lean, PALOMAR-2026-11-20-000003), vendored in `DehnCanon/`.
With Claude (Anthropic).
-/
import DehnCanon.Dehn7Icosa

open scoped RealInnerProductSpace
open Set Module DehnCanon.Library

namespace DeltaHepta.Bipyramid

/-- The vector (1, 1, 1), the outward normal of the common face. -/
def u : R3 := !₂[1, 1, 1]

lemma u_eq : tetN 0 = u := rfl

lemma inner_u_u : ⟪u, u⟫ = 3 := by rw [u, inner3]; simp; try norm_num

lemma tetN_u1 : ⟪tetN 1, u⟫ = -1 := by
  show ⟪(!₂[-1, -1, 1] : R3), u⟫ = -1; rw [inner3]; simp [u]
lemma tetN_u2 : ⟪tetN 2, u⟫ = -1 := by
  show ⟪(!₂[-1, 1, -1] : R3), u⟫ = -1; rw [inner3]; simp [u]
lemma tetN_u3 : ⟪tetN 3, u⟫ = -1 := by
  show ⟪(!₂[1, -1, -1] : R3), u⟫ = -1; rw [inner3]; simp [u]

/-! ### The mirror in the plane x + y + z = 1 -/

/-- The linear part: the reflection in the plane x + y + z = 0. -/
noncomputable def lin (x : R3) : R3 := x - ((2 / 3 : ℝ) * ⟪u, x⟫) • u

lemma inner_lin (a x : R3) : ⟪a, lin x⟫ = ⟪a, x⟫ - 2 / 3 * ⟪u, x⟫ * ⟪a, u⟫ := by
  simp only [lin, inner_sub_right, real_inner_smul_right]; try ring

lemma lin_lin (x : R3) : lin (lin x) = x := by
  have h : ⟪u, lin x⟫ = -⟪u, x⟫ := by rw [inner_lin, inner_u_u]; try ring
  show lin x - ((2 / 3 : ℝ) * ⟪u, lin x⟫) • u = x
  rw [h]; simp only [lin]; module

/-- The linear part as a linear equivalence (it is its own inverse). -/
noncomputable def linE : R3 ≃ₗ[ℝ] R3 where
  toFun := lin
  invFun := lin
  map_add' x y := by simp only [lin, inner_add_right]; module
  map_smul' c x := by simp only [lin, real_inner_smul_right, RingHom.id_apply]; module
  left_inv := lin_lin
  right_inv := lin_lin

lemma lin_inner (x y : R3) : ⟪linE x, linE y⟫ = ⟪x, y⟫ := by
  show ⟪lin x, lin y⟫ = ⟪x, y⟫
  have e1 : ⟪lin x, lin y⟫ = ⟪lin x, y⟫ - 2 / 3 * ⟪u, y⟫ * ⟪lin x, u⟫ := inner_lin _ _
  have e2 : ⟪lin x, y⟫ = ⟪y, x⟫ - 2 / 3 * ⟪u, x⟫ * ⟪y, u⟫ := (real_inner_comm (lin x) y).symm.trans (inner_lin y x)
  have e3 : ⟪lin x, u⟫ = -⟪u, x⟫ := by
    rw [← real_inner_comm (lin x) u, inner_lin, inner_u_u]; ring
  have e4 : ⟪y, u⟫ = ⟪u, y⟫ := (real_inner_comm y u).symm
  have e5 : ⟪y, x⟫ = ⟪x, y⟫ := real_inner_comm x y
  rw [e1, e2, e3, e4, e5]; ring

/-- **The mirror in the plane x + y + z = 1**, an isometry of space. -/
noncomputable def mir : R3 ≃ᵃⁱ[ℝ] R3 :=
  (linE.isometryOfInner lin_inner).toAffineIsometryEquiv.trans (AffineIsometryEquiv.constVAdd ℝ R3 ((2 / 3 : ℝ) • u))

lemma mir_apply (x : R3) : mir x = (2 / 3 : ℝ) • u + lin x := rfl

lemma inner_mir (a x : R3) : ⟪a, mir x⟫ = ⟪a, x⟫ - 2 / 3 * (⟪u, x⟫ - 1) * ⟪a, u⟫ := by
  rw [mir_apply, inner_add_right, real_inner_smul_right, inner_lin]; ring

lemma mir_mir (x : R3) : mir (mir x) = x := by
  have hl : lin ((2 / 3 : ℝ) • u + lin x) = lin ((2 / 3 : ℝ) • u) + lin (lin x) := linE.map_add _ _
  have hu : lin ((2 / 3 : ℝ) • u) = -((2 / 3 : ℝ) • u) := by
    simp only [lin, real_inner_smul_right, inner_u_u]; module
  rw [mir_apply, mir_apply, hl, hu, lin_lin]; abel

/-! ### The triangular bipyramid -/

/-- The six outward normals: three faces of the regular tetrahedron and three of its mirror image. -/
noncomputable def bipN : Fin 6 → R3 :=
  ![tetN 1, tetN 2, tetN 3, tetN 1 + (2 / 3 : ℝ) • u, tetN 2 + (2 / 3 : ℝ) • u, tetN 3 + (2 / 3 : ℝ) • u]

/-- The six right-hand sides. -/
noncomputable def bipB : Fin 6 → ℝ := ![1, 1, 1, 5 / 3, 5 / 3, 5 / 3]

/-- **The triangular bipyramid J12** with corners (−1,−1,−1), (1,1,−1), (1,−1,1), (−1,1,1), (5/3,5/3,5/3). -/
noncomputable def bipSet : Set R3 := sol bipN bipB

lemma mem_bip (x : R3) : x ∈ bipSet ↔ ⟪tetN 1, x⟫ ≤ 1 ∧ ⟪tetN 2, x⟫ ≤ 1 ∧ ⟪tetN 3, x⟫ ≤ 1 ∧
    ⟪tetN 1, x⟫ + 2 / 3 * ⟪u, x⟫ ≤ 5 / 3 ∧ ⟪tetN 2, x⟫ + 2 / 3 * ⟪u, x⟫ ≤ 5 / 3 ∧
    ⟪tetN 3, x⟫ + 2 / 3 * ⟪u, x⟫ ≤ 5 / 3 := by
  have e : ∀ a : R3, ⟪a + (2 / 3 : ℝ) • u, x⟫ = ⟪a, x⟫ + 2 / 3 * ⟪u, x⟫ := fun a => by
    rw [inner_add_left, real_inner_smul_left]
  constructor
  · intro h
    have h3 : ⟪tetN 1 + (2 / 3 : ℝ) • u, x⟫ ≤ 5 / 3 := h 3
    have h4 : ⟪tetN 2 + (2 / 3 : ℝ) • u, x⟫ ≤ 5 / 3 := h 4
    have h5 : ⟪tetN 3 + (2 / 3 : ℝ) • u, x⟫ ≤ 5 / 3 := h 5
    rw [e] at h3 h4 h5
    exact ⟨h 0, h 1, h 2, h3, h4, h5⟩
  · rintro ⟨h0, h1, h2, h3, h4, h5⟩ i
    fin_cases i
    · exact h0
    · exact h1
    · exact h2
    · show ⟪tetN 1 + (2 / 3 : ℝ) • u, x⟫ ≤ 5 / 3
      rw [e]; exact h3
    · show ⟪tetN 2 + (2 / 3 : ℝ) • u, x⟫ ≤ 5 / 3
      rw [e]; exact h4
    · show ⟪tetN 3 + (2 / 3 : ℝ) • u, x⟫ ≤ 5 / 3
      rw [e]; exact h5


lemma mem_tetra (x : R3) : x ∈ tetraSet ↔ ⟪tetN 0, x⟫ ≤ 1 ∧ ⟪tetN 1, x⟫ ≤ 1 ∧ ⟪tetN 2, x⟫ ≤ 1 ∧
    ⟪tetN 3, x⟫ ≤ 1 := by
  constructor
  · intro h; exact ⟨h 0, h 1, h 2, h 3⟩
  · rintro ⟨h0, h1, h2, h3⟩ i; fin_cases i <;> assumption

/-- Below the common face: the regular tetrahedron. -/
lemma bip_le : bipSet ∩ hsLe u 1 = tetraSet := by
  ext x
  simp only [mem_inter_iff, mem_bip, mem_tetra, hsLe, mem_setOf_eq, u_eq]
  constructor
  · rintro ⟨⟨h1, h2, h3, -, -, -⟩, h0⟩; exact ⟨h0, h1, h2, h3⟩
  · rintro ⟨h0, h1, h2, h3⟩
    exact ⟨⟨h1, h2, h3, by linarith, by linarith, by linarith⟩, h0⟩

/-- Above the common face: the mirror image of the regular tetrahedron. -/
lemma bip_ge : bipSet ∩ hsGe u 1 = mir '' tetraSet := by
  ext x
  simp only [mem_inter_iff, mem_bip, hsGe, hsLe, mem_setOf_eq, inner_neg_left]
  constructor
  · rintro ⟨⟨h1, h2, h3, h4, h5, h6⟩, h0⟩
    refine ⟨mir x, ?_, mir_mir x⟩
    rw [mem_tetra, inner_mir, inner_mir, inner_mir, inner_mir, u_eq, inner_u_u, tetN_u1, tetN_u2, tetN_u3]
    refine ⟨by linarith, by linarith, by linarith, by linarith⟩
  · rintro ⟨y, hy, rfl⟩
    rw [mem_tetra, u_eq] at hy
    obtain ⟨h0, h1, h2, h3⟩ := hy
    rw [inner_mir, inner_mir, inner_mir, inner_mir, inner_u_u, tetN_u1, tetN_u2, tetN_u3]
    refine ⟨⟨by linarith, by linarith, by linarith, by linarith, by linarith, by linarith⟩, by linarith⟩

/-- **Two regular tetrahedra on a common face.** -/
theorem bip_eq_union : bipSet = tetraSet ∪ mir '' tetraSet := by
  rw [← bip_ge, ← bip_le, ← inter_union_distrib_left]
  symm; apply inter_eq_left.2
  intro x _
  simp only [mem_union, hsGe, hsLe, mem_setOf_eq, inner_neg_left]
  rcases le_total ⟪u, x⟫ 1 with h | h
  · left; exact h
  · right; linarith

theorem isPoly_bip : IsPoly bipSet := by
  refine ⟨?_, Fin 6, inferInstance, bipN, bipB, rfl⟩
  rw [bip_eq_union]
  exact isPoly_tetra.1.union (isPoly_tetra.image mir).1

lemma u_ne_zero : u ≠ 0 := by
  intro h; have := inner_u_u; rw [h, inner_zero_left] at this; norm_num at this

/-- **The Dehn invariant of the triangular bipyramid is twice that of the regular tetrahedron.** -/
theorem dehnSet_bip : dehnSet bipSet = (2 : ℝ) • dehnSet tetraSet := by
  rw [dehnSet_cut isPoly_bip u 1 u_ne_zero, bip_le, bip_ge, dehnSet_image, two_smul]

/-- **The Dehn invariant of the triangular bipyramid is not zero.** -/
theorem dehnSet_bip_ne_zero : dehnSet bipSet ≠ 0 := by
  rw [dehnSet_bip]; exact smul_ne_zero two_ne_zero dehnSet_tetra_ne_zero

/-- Any size, any position: no similar copy of the triangular bipyramid has Dehn invariant zero. -/
theorem bip_copy_ne_zero {Q : Set R3} (h : IsSimilarCopy bipSet Q) : dehnSet Q ≠ 0 :=
  (dehnSet_similarCopy_eq_zero_iff h).not.2 dehnSet_bip_ne_zero

/-- The regular tetrahedron, any size and position (Dehn Canon). -/
theorem tetra_ne_zero {Q : Set R3} (h : IsSimilarCopy tetraSet Q) : dehnSet Q ≠ 0 :=
  (dehnSet_similarCopy_eq_zero_iff h).not.2 dehnSet_tetra_ne_zero

/-- The regular octahedron, any size and position (Dehn Canon). -/
theorem oct_ne_zero {Q : Set R3} (h : IsSimilarCopy octSet Q) : dehnSet Q ≠ 0 :=
  (dehnSet_similarCopy_eq_zero_iff h).not.2 dehnSet_oct_ne_zero

/-- The regular icosahedron, any size and position (Dehn Canon). -/
theorem ico_ne_zero {Q : Set R3} (h : IsSimilarCopy icoSet Q) : dehnSet Q ≠ 0 :=
  (dehnSet_similarCopy_eq_zero_iff h).not.2 dehnSet_ico_ne_zero

end DeltaHepta.Bipyramid
