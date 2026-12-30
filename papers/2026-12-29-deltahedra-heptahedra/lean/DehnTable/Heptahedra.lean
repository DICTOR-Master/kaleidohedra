/-
The Dehn table (DICTO, 22 Dec 2026): **the DICTO Heptahedra (#126) have Dehn invariant zero.**

A DICTO heptahedron is a tetrahedron with corner `O` and edges `X i - O`, its three far corners cut off a third of
the way along the edges. In the frame of the parallelepiped with corner `O` and edges `v i = (2/3)(X i - O)` it is
`0 ≤ ⟪n i, x⟫ ≤ 1, Σ ⟪n i, x⟫ ≤ 3/2` (`Frame.heptahedron_eq`): the half of the cell cut by the plane through the
centre (#126 Proposition 3; Goldberg 1978, class 7-XVI).

* `Frame.dehnSet_centralHalf`: every half of a parallelepiped cut by any plane through its centre has Dehn invariant
  zero (the point reflection in the centre exchanges the halves; `0 = D(cell) = 2 D(half)`).
* `Frame.dehnSet_heptahedron`, `dehnSet_dicto_heptahedron`: every DICTO heptahedron, of any tetrahedron, in any
  position, has Dehn invariant zero.
* `exists_frame`: every three independent vectors are the edges of a frame.
* Negative control `uncut_tetra_control`: the uncut tetrahedron is not covered (the Hilbert corner tetrahedron of the
  canon, a tetrahedron of this kind before the cuts, has nonzero invariant: `dehnSet_cornerTet_ne_zero`).

Credits: DICTO's #126 (the pieces, Proposition 3); M. Goldberg (1978) for the halves of parallelepipeds; the Dehn
Canon (PALOMAR-2026-11-20-000003): `dehnSet_cut`, `dehnSet_image`, `dehnSet_cornerTet_ne_zero`. With Claude
(Anthropic). No `sorry`.
-/
module

public import DehnTable.Periodic
public import DehnCanon.Dehn10Hilbert

@[expose] public section

open scoped RealInnerProductSpace
open Set Module

namespace DehnTable

open DehnCanon.Library

namespace Frame

variable (F : Frame)

/-- The centre of the cell. -/
noncomputable def ctr : R3 := F.vec fun _ => 1 / 2

lemma inner_ctr (i : Fin 3) : ⟪F.n i, F.ctr⟫ = 1 / 2 := F.inner_vec _ _

/-- **Every half of a parallelepiped cut by a plane through its centre has Dehn invariant zero.** -/
theorem dehnSet_centralHalf (c : R3) (hc : c ≠ 0) : dehnSet (F.cell ∩ hsLe c ⟪c, F.ctr⟫) = 0 := by
  set ρ := AffineIsometryEquiv.pointReflection ℝ F.ctr with hρ
  have hρx : ∀ x, ρ x = F.ctr + F.ctr - x := by
    intro x; rw [hρ, AffineIsometryEquiv.pointReflection_apply, vsub_eq_sub, vadd_eq_add]; abel
  have himg : ρ '' (F.cell ∩ hsLe c ⟪c, F.ctr⟫) = F.cell ∩ hsGe c ⟪c, F.ctr⟫ := by
    ext y
    simp only [Set.mem_image, mem_inter_iff, F.mem_cell0, mem_hsGe, mem_hsLe, hρx]
    constructor
    · rintro ⟨x, ⟨hx, hxl⟩, rfl⟩
      refine ⟨fun i => ?_, ?_⟩
      · rw [inner_sub_right, inner_add_right, F.inner_ctr]
        constructor <;> linarith [(hx i).1, (hx i).2]
      · rw [inner_sub_right, inner_add_right]; linarith
    · rintro ⟨hy, hyg⟩
      refine ⟨F.ctr + F.ctr - y, ⟨fun i => ?_, ?_⟩, by abel⟩
      · rw [inner_sub_right, inner_add_right, F.inner_ctr]
        constructor <;> linarith [(hy i).1, (hy i).2]
      · rw [inner_sub_right, inner_add_right]; linarith
  have hcut := dehnSet_cut F.isPoly_cell c ⟪c, F.ctr⟫ hc
  rw [F.dehnSet_cell, ← himg, dehnSet_image] at hcut
  have h2 : (2 : ℝ) • dehnSet (F.cell ∩ hsLe c ⟪c, F.ctr⟫) = 0 := by rw [two_smul]; exact hcut.symm
  calc dehnSet (F.cell ∩ hsLe c ⟪c, F.ctr⟫)
      = (1 / 2 : ℝ) • ((2 : ℝ) • dehnSet (F.cell ∩ hsLe c ⟪c, F.ctr⟫)) := by rw [smul_smul]; norm_num
    _ = 0 := by rw [h2, smul_zero]

/-- The DICTO heptahedron of the frame. -/
def heptahedron : Set R3 := F.cell ∩ hsLe (F.n 0 + F.n 1 + F.n 2) (3 / 2)

/-- It is the tetrahedron `⟪n i, x⟫ ≥ 0, Σ ⟪n i, x⟫ ≤ 3/2` (corner `0`, far corners `(3/2) v i`) with its three far
corners cut by the planes `⟪n i, x⟫ = 1`, a third of the way along its edges. -/
lemma heptahedron_eq : F.heptahedron = {x | (∀ i, 0 ≤ ⟪F.n i, x⟫) ∧
    ⟪F.n 0, x⟫ + ⟪F.n 1, x⟫ + ⟪F.n 2, x⟫ ≤ 3 / 2 ∧ ∀ i, ⟪F.n i, x⟫ ≤ 1} := by
  ext x
  simp only [heptahedron, mem_inter_iff, F.mem_cell0, mem_hsLe, inner_add_left, mem_ofPred_eq]
  constructor
  · rintro ⟨h, hs⟩; exact ⟨fun i => (h i).1, hs, fun i => (h i).2⟩
  · rintro ⟨h0, hs, h1⟩; exact ⟨fun i => ⟨h0 i, h1 i⟩, hs⟩

/-- **The DICTO heptahedron has Dehn invariant zero.** -/
theorem dehnSet_heptahedron : dehnSet F.heptahedron = 0 := by
  have hc : F.n 0 + F.n 1 + F.n 2 ≠ 0 := by
    intro h
    have := congrArg (fun y => ⟪y, F.v 0⟫) h
    simp [inner_add_left, F.bi] at this
  have e : ⟪F.n 0 + F.n 1 + F.n 2, F.ctr⟫ = 3 / 2 := by
    rw [inner_add_left, inner_add_left, F.inner_ctr, F.inner_ctr, F.inner_ctr]; norm_num
  have := F.dehnSet_centralHalf _ hc
  rwa [e] at this

end Frame

/-- Every three independent vectors are the edges of a frame. -/
theorem exists_frame (v : Fin 3 → R3) (hv : LinearIndependent ℝ v) : ∃ F : Frame, F.v = v := by
  classical
  let b := basisOfLinearIndependentOfCardEqFinrank hv (by simp)
  refine ⟨⟨fun i => (InnerProductSpace.toDual ℝ R3).symm (LinearMap.toContinuousLinearMap (b.coord i)), v, fun i j => ?_⟩, rfl⟩
  rw [InnerProductSpace.toDual_symm_apply, LinearMap.coe_toContinuousLinearMap']
  have hb : b j = v j := by simp [b]
  rw [← hb, Basis.coord_apply, Basis.repr_self, Finsupp.single_apply]
  by_cases h : i = j
  · subst h; simp
  · simp [h, Ne.symm h]

/-- **Every DICTO heptahedron has Dehn invariant zero**: for any corner `O` and independent edge vectors `v i`
(the tetrahedron has far corners `O + (3/2) v i`), the heptahedron in that position has Dehn invariant zero. -/
theorem dehnSet_dicto_heptahedron (v : Fin 3 → R3) (hv : LinearIndependent ℝ v) (O : R3) :
    ∃ F : Frame, F.v = v ∧ dehnSet (shift O F.heptahedron) = 0 := by
  obtain ⟨F, hF⟩ := exists_frame v hv
  exact ⟨F, hF, by rw [dehnSet_shift, F.dehnSet_heptahedron]⟩

/-- Negative control: before the cuts the statement fails; the corner tetrahedron of the canon has nonzero Dehn
invariant. -/
theorem uncut_tetra_control : dehnSet cornerTet ≠ 0 := dehnSet_cornerTet_ne_zero

end DehnTable
