module

public import GoldbergRevisited.P4RD

@[expose] public section

/-!
# Goldberg's 8-XV, 8-XVI and 8-XVII (quarters of the square honeycomb cell) fill space

M. Goldberg, "On the space-filling octahedra", Geom. Dedicata 10 (1981) 323-335: 8-XV, 8-XVI, 8-XVII are quarters of the
"square honeycomb" (table: 8-XV F80, 17 edges, 1232-1(10); 8-XVI F117, 16 edges, 1214-28; 8-XVII F55, 18 edges, 1412-(12)).
The square honeycomb cell is Goldberg's 12-II with a square base ("The dodecahedral space-fillers", 1981): here
`sqCell = cell12 1 1 (1/2) (1/2) (1/2)`, the hull of `(±1, ±1, ±1/2)`, `(±1, 0, ±1)`, `(0, ±1, ±1)`, `(0, 0, ±3/2)`.

Each quarter is cut by two perpendicular planes through the centre: a mirror plane `P₁` of the cell and a plane `P₂` whose
normal lies in `P₁` (found in the Part IV study, `square_honeycomb.py`, job p4-sqhc-xxx):
* 8-XV: `P₁ : x = y`, `P₂` normal `(-1, -1, 2)`;  8-XVI: `P₁ : x = y`, `P₂` normal `(1, 1, 1)`;
* 8-XVII: `P₁ : y = 0`, `P₂` normal `(3, 0, -4)`.

The proof halves twice (`fillsSpace_half`): the point reflection keeps the cell and exchanges the sides of `P₂`; the mirror in
`P₁` keeps that half (it fixes the normal of `P₂`) and exchanges the sides of `P₁`. The cell fills space by
`cell12_fillsSpace` (Part IV, lattice `(2, 0, 0)`, `(0, 2, 0)`, `(1, 1, 2)`). Checked exactly against Goldberg's formulas in
the Part IV study (`exact_sq_lean.py`). With Claude (Anthropic).
-/

namespace GoldbergRevisited

open Set MeasureTheory
open scoped Pointwise

section SqHoneycomb

/-- the reflection in the plane `x = y` -/
def swapXY : Fin 3 → Fin 3 → ℝ := ![![0, 1, 0], ![1, 0, 0], ![0, 0, 1]]

theorem swapXY_ortho : OrthoR swapXY := by
  simp only [OrthoR, swapXY]; norm_num

noncomputable def sigXY : Space ≃ᵃⁱ[ℝ] Space := isoR swapXY swapXY_ortho 0

theorem sigXY_apply (z : Space) : sigXY z = !₂[z 1, z 0, z 2] := by
  ext i; fin_cases i <;> simp [sigXY, isoR_coord, swapXY]

theorem sigXY_sigXY (z : Space) : sigXY (sigXY z) = z := by
  rw [sigXY_apply, sigXY_apply]; ext i; fin_cases i <;> simp

/-- the reflection in the plane `y = 0` -/
def reflY : Fin 3 → Fin 3 → ℝ := ![![1, 0, 0], ![0, -1, 0], ![0, 0, 1]]

theorem reflY_ortho : OrthoR reflY := by
  simp only [OrthoR, reflY]; norm_num

noncomputable def sigY : Space ≃ᵃⁱ[ℝ] Space := isoR reflY reflY_ortho 0

theorem sigY_apply (z : Space) : sigY z = !₂[z 0, -z 1, z 2] := by
  ext i; fin_cases i <;> simp [sigY, isoR_coord, reflY]

theorem sigY_sigY (z : Space) : sigY (sigY z) = z := by
  rw [sigY_apply, sigY_apply]; ext i; fin_cases i <;> simp

variable {a b u w L : ℝ}

set_option maxHeartbeats 4000000 in
/-- the mirror `x = y` keeps the cell when the base is square and the caps are equal -/
theorem sigXY_cell12 : sigXY '' cell12 a a u u L ⊆ cell12 a a u u L := by
  rw [cell12, image_hull]
  apply convexHull_min _ (convex_convexHull ℝ _)
  rintro _ ⟨v, hv, rfl⟩
  apply subset_convexHull
  simp only [c12Pts, mem_insert_iff, mem_singleton_iff] at hv
  rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;>
    simp [sigXY_apply, c12Pts]

set_option maxHeartbeats 4000000 in
/-- the mirror `y = 0` keeps the cell -/
theorem sigY_cell12 : sigY '' cell12 a b u w L ⊆ cell12 a b u w L := by
  rw [cell12, image_hull]
  apply convexHull_min _ (convex_convexHull ℝ _)
  rintro _ ⟨v, hv, rfl⟩
  apply subset_convexHull
  simp only [c12Pts, mem_insert_iff, mem_singleton_iff] at hv
  rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;>
    simp [sigY_apply, c12Pts]

/-- the half of 12-II on one side of any plane through its centre fills space (the point reflection exchanges the sides) -/
theorem cell12Central_fillsSpace (ha : 0 < a) (hb : 0 < b) (hu : 0 < u) (hw : 0 < w) (hL : 0 ≤ L) {n : Space}
    (hn : n ≠ 0) : FillsSpace (cell12 a b u w L ∩ {z | inner ℝ n z ≤ 0}) := by
  refine fillsSpace_half (cell12_fillsSpace ha hb hu hw hL) (isCompact_cell12 a b u w L) (convex_cell12 a b u w L) rho0
    (image_eq_of_invol rho0_rho0 rho0_cell12) rho0_rho0 hn 0 ?_
  intro z; rw [rho0_apply]; simp [inner_neg_right]

end SqHoneycomb

/-- the square honeycomb cell (12-II with a square base) -/
abbrev sqCell : Set Space := cell12 1 1 (1 / 2) (1 / 2) (1 / 2)

theorem sqCell_fillsSpace : FillsSpace sqCell := by
  unfold sqCell; exact cell12_fillsSpace one_pos one_pos (by norm_num) (by norm_num) (by norm_num)

/-- **Goldberg's 8-XV**: the quarter of the square honeycomb cell by `x = y` and the plane with normal `(-1, -1, 2)` -/
def goldberg8XV : Set Space :=
  (sqCell ∩ {z | inner ℝ (!₂[-1, -1, 2] : Space) z ≤ 0}) ∩ {z | inner ℝ (!₂[1, -1, 0] : Space) z ≤ 0}

/-- **Goldberg's 8-XVI**: the quarter of the square honeycomb cell by `x = y` and the plane with normal `(1, 1, 1)` -/
def goldberg8XVI : Set Space :=
  (sqCell ∩ {z | inner ℝ (!₂[1, 1, 1] : Space) z ≤ 0}) ∩ {z | inner ℝ (!₂[1, -1, 0] : Space) z ≤ 0}

/-- **Goldberg's 8-XVII**: the quarter of the square honeycomb cell by `y = 0` and the plane with normal `(3, 0, -4)` -/
def goldberg8XVII : Set Space :=
  (sqCell ∩ {z | inner ℝ (!₂[3, 0, -4] : Space) z ≤ 0}) ∩ {z | inner ℝ (!₂[0, 1, 0] : Space) z ≤ 0}

theorem goldberg8XV_fillsSpace : FillsSpace goldberg8XV := by
  have hH : FillsSpace (sqCell ∩ {z | inner ℝ (!₂[-1, -1, 2] : Space) z ≤ 0}) :=
    cell12Central_fillsSpace one_pos one_pos (by norm_num) (by norm_num) (by norm_num)
      (by intro h; have := congrArg (fun z : Space => z 2) h; simp at this)
  refine fillsSpace_half hH ((isCompact_cell12 _ _ _ _ _).inter_right (isClosed_halfSpace _ _))
    ((convex_cell12 _ _ _ _ _).inter (convex_halfSpace _ _)) sigXY ?_ sigXY_sigXY ?_ 0 ?_
  · refine image_eq_of_invol sigXY_sigXY ?_
    rintro _ ⟨z, ⟨hz, hz2⟩, rfl⟩
    refine ⟨sigXY_cell12 ⟨z, hz, rfl⟩, ?_⟩
    simp only [mem_ofPred_eq, inner3, sigXY_apply] at hz2 ⊢
    simp at hz2 ⊢; linarith
  · intro h; have := congrArg (fun z : Space => z 0) h; simp at this
  · intro z; rw [sigXY_apply]; simp [inner3]

theorem goldberg8XVI_fillsSpace : FillsSpace goldberg8XVI := by
  have hH : FillsSpace (sqCell ∩ {z | inner ℝ (!₂[1, 1, 1] : Space) z ≤ 0}) :=
    cell12Central_fillsSpace one_pos one_pos (by norm_num) (by norm_num) (by norm_num)
      (by intro h; have := congrArg (fun z : Space => z 2) h; simp at this)
  refine fillsSpace_half hH ((isCompact_cell12 _ _ _ _ _).inter_right (isClosed_halfSpace _ _))
    ((convex_cell12 _ _ _ _ _).inter (convex_halfSpace _ _)) sigXY ?_ sigXY_sigXY ?_ 0 ?_
  · refine image_eq_of_invol sigXY_sigXY ?_
    rintro _ ⟨z, ⟨hz, hz2⟩, rfl⟩
    refine ⟨sigXY_cell12 ⟨z, hz, rfl⟩, ?_⟩
    simp only [mem_ofPred_eq, inner3, sigXY_apply] at hz2 ⊢
    simp at hz2 ⊢; linarith
  · intro h; have := congrArg (fun z : Space => z 0) h; simp at this
  · intro z; rw [sigXY_apply]; simp [inner3]

theorem goldberg8XVII_fillsSpace : FillsSpace goldberg8XVII := by
  have hH : FillsSpace (sqCell ∩ {z | inner ℝ (!₂[3, 0, -4] : Space) z ≤ 0}) :=
    cell12Central_fillsSpace one_pos one_pos (by norm_num) (by norm_num) (by norm_num)
      (by intro h; have := congrArg (fun z : Space => z 0) h; simp at this)
  refine fillsSpace_half hH ((isCompact_cell12 _ _ _ _ _).inter_right (isClosed_halfSpace _ _))
    ((convex_cell12 _ _ _ _ _).inter (convex_halfSpace _ _)) sigY ?_ sigY_sigY ?_ 0 ?_
  · refine image_eq_of_invol sigY_sigY ?_
    rintro _ ⟨z, ⟨hz, hz2⟩, rfl⟩
    refine ⟨sigY_cell12 ⟨z, hz, rfl⟩, ?_⟩
    simp only [mem_ofPred_eq, inner3, sigY_apply] at hz2 ⊢
    simp at hz2 ⊢; linarith
  · intro h; have := congrArg (fun z : Space => z 1) h; simp at this
  · intro z; rw [sigY_apply]; simp [inner3]

end GoldbergRevisited
