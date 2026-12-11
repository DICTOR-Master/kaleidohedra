module

public import GoldbergRevisited.HeptaCell

@[expose] public section

/-!
# Goldberg's 7-XV and 7-XV-0 (halves of the rhombic honeycomb cell): every member fills space

M. Goldberg, "On the space-filling heptahedra", Geom. Dedicata 7 (1978), table, 7-XV and 7-XV-0: "1/2 of rhombic
honeycomb" (drawing only; the construction is our reconstruction, as in the 5 Dec study).

**The rhombic cell** `rhCell A B h L` (`A, B, h > 0`, `L ≥ 0`): the prism of length `L` over the rhombus `(±A, 0)`,
`(0, ±B)`, capped by the four rhombi through the midpoints `(±A/2, ±B/2, L + h)` of the base edges and the apex
`(0, 0, L + 2h)`.

* `rh_fillsSpace`: it is the image of the rectangular honeycomb cell `cell 1 1 h L` (`HeptaCell.lean`) under the linear
  map `(x, y, z) ↦ (A (x + y)/2, B (y - x)/2, z)`. The tiling of `cell` uses only the identity and the point reflection
  `-I` (followed by lattice translations, `cell_isTiling`), and `-I` commutes with every linear map, so the tiling is
  carried over (`tiles_map`).
* `goldberg7XV_fillsSpace`: the reflection in the plane `x = 0` (through the axis and two opposite base corners) maps
  the cell to itself and exchanges the two sides of that plane, so the half `x ≤ 0` fills space (`fillsSpace_half`).
  `L > 0` is 7-XV (9 corners, 14 edges, F22), `L = 0` is 7-XV-0 (6 corners, 11 edges, F44).
-/

namespace GoldbergRevisited

open Set MeasureTheory
open scoped Pointwise

section Rhombic

/-- the linear map from the square cell to the rhombic cell -/
noncomputable def rhF (A B : ℝ) : Space →ₗ[ℝ] Space :=
  colMap !₂[A / 2, -(B / 2), 0] !₂[A / 2, B / 2, 0] !₂[0, 0, 1]

theorem rhF_det {A B : ℝ} (hA : 0 < A) (hB : 0 < B) : LinearMap.det (rhF A B) ≠ 0 := by
  rw [rhF, det_colMap]
  have e : rdet !₂[A / 2, -(B / 2), 0] !₂[A / 2, B / 2, 0] !₂[0, 0, 1] = A * B / 2 := by simp [rdet]; ring
  rw [e]; positivity

noncomputable def rhE {A B : ℝ} (hA : 0 < A) (hB : 0 < B) : Space ≃L[ℝ] Space :=
  (LinearMap.equivOfDetNeZero (rhF A B) (rhF_det hA hB)).toContinuousLinearEquiv

theorem rhE_apply {A B : ℝ} (hA : 0 < A) (hB : 0 < B) (z : Space) :
    rhE hA hB z = !₂[A / 2 * z 0 + A / 2 * z 1, -(B / 2) * z 0 + B / 2 * z 1, z 2] := by
  show rhF A B z = _
  ext i; fin_cases i <;> simp [rhF, colMap] <;> ring

theorem rhE_hull {A B : ℝ} (hA : 0 < A) (hB : 0 < B) (S : Set Space) :
    rhE hA hB '' convexHull ℝ S = convexHull ℝ (rhE hA hB '' S) := by
  rw [← ContinuousLinearEquiv.coe_toLinearEquiv, ← LinearEquiv.coe_toLinearMap, LinearMap.image_convexHull]

variable (A B h L : ℝ)

/-- the corners of the rhombic honeycomb cell -/
def rhPts : Set Space :=
  {!₂[A, 0, 0], !₂[0, -B, 0], !₂[0, B, 0], !₂[-A, 0, 0], !₂[A, 0, L], !₂[0, -B, L], !₂[0, B, L], !₂[-A, 0, L],
    !₂[A / 2, -(B / 2), L + h], !₂[-(A / 2), B / 2, L + h], !₂[A / 2, B / 2, L + h], !₂[-(A / 2), -(B / 2), L + h],
    !₂[0, 0, L + 2 * h]}

/-- **the rhombic honeycomb cell** -/
def rhCell : Set Space := convexHull ℝ (rhPts A B h L)

theorem rhPts_finite : (rhPts A B h L).Finite := by unfold rhPts; exact Set.toFinite _

variable {A B h L}

theorem rhCell_eq (hA : 0 < A) (hB : 0 < B) : rhE hA hB '' cell 1 1 h L = rhCell A B h L := by
  rw [cell, rhE_hull, rhCell]
  congr 1
  simp only [cellPts, rhPts, image_insert_eq, image_singleton]
  repeat' first | apply insert_eq_of | apply singleton_eq_of
  all_goals (rw [rhE_apply]; ext i; fin_cases i <;> simp <;> ring1)

/-- **the rhombic honeycomb cell fills space** for all parameters -/
theorem rh_fillsSpace (hA : 0 < A) (hB : 0 < B) (hh : 0 < h) (hL : 0 ≤ L) : FillsSpace (rhCell A B h L) := by
  rw [← rhCell_eq hA hB]
  refine ⟨_, fun p : Fin 2 × (Fin 3 → ℤ) => (![AffineIsometryEquiv.refl ℝ Space, rho0] p.1).trans
      (AffineIsometryEquiv.constVAdd ℝ Space (rhE hA hB (latR (cellB 1 1 h L) p.2))),
    tiles_map (rhE hA hB) ?_ (cell_isTiling one_pos one_pos hh hL)⟩
  rintro ⟨k, x⟩ z
  fin_cases k <;>
    simp [AffineIsometryEquiv.coe_trans, AffineIsometryEquiv.coe_constVAdd, vadd_eq_add, map_add, map_neg,
      rho0_apply]

/-- the reflection in the plane `x = 0` -/
def reflX : Fin 3 → Fin 3 → ℝ := ![![-1, 0, 0], ![0, 1, 0], ![0, 0, 1]]

theorem reflX_ortho : OrthoR reflX := by
  simp only [OrthoR, reflX]; norm_num

noncomputable def sigX : Space ≃ᵃⁱ[ℝ] Space := isoR reflX reflX_ortho 0

theorem sigX_apply (z : Space) : sigX z = !₂[-z 0, z 1, z 2] := by
  ext i; fin_cases i <;> simp [sigX, isoR_coord, reflX]

theorem sigX_sigX (z : Space) : sigX (sigX z) = z := by
  rw [sigX_apply, sigX_apply]; ext i; fin_cases i <;> simp

macro "pick_rh" : tactic => `(tactic| (
  simp only [rhPts, mem_insert_iff, mem_singleton_iff, true_or, or_true]
  all_goals repeat (first
    | (left; ext i; fin_cases i <;> simp [sigX_apply] <;> ring1)
    | right)
  all_goals (ext i; fin_cases i <;> simp [sigX_apply] <;> ring1)))

theorem sigX_rh_sub : sigX '' rhCell A B h L ⊆ rhCell A B h L := by
  rw [rhCell, image_hull]
  apply convexHull_min _ (convex_convexHull ℝ _)
  rintro _ ⟨v, hv, rfl⟩
  simp only [rhPts, mem_insert_iff, mem_singleton_iff] at hv
  apply subset_convexHull
  rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> pick_rh

variable (A B h L)

/-- **Goldberg's 7-XV** (`L > 0`) **and 7-XV-0** (`L = 0`): the half `x ≤ 0` of the rhombic honeycomb cell -/
def goldberg7XV : Set Space := rhCell A B h L ∩ {z | inner ℝ (!₂[1, 0, 0] : Space) z ≤ 0}

variable {A B h L}

theorem goldberg7XV_fillsSpace (hA : 0 < A) (hB : 0 < B) (hh : 0 < h) (hL : 0 ≤ L) :
    FillsSpace (goldberg7XV A B h L) := by
  refine fillsSpace_half (rh_fillsSpace hA hB hh hL) ((rhPts_finite A B h L).isCompact_convexHull (𝕜 := ℝ))
    (convex_convexHull ℝ _) sigX (image_eq_of_invol sigX_sigX sigX_rh_sub) sigX_sigX
    (ne_zero_of_coord 0 (by simp)) 0 ?_
  intro z; simp [inner3, sigX_apply]

end Rhombic

end GoldbergRevisited
