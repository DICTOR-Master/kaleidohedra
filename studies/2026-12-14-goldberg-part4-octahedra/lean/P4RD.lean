module

public import GoldbergRevisited.P4Cell12

@[expose] public section

/-!
# Goldberg's 8-XIII (a quarter of the rhombic dodecahedron) fills space

M. Goldberg, "On the space-filling octahedra", Geom. Dedicata 10 (1981) 323-335: 8-XIII is "1/4 of the rhombic dodecahedron"
(table: F233, 15 edges, 143-36).

**The rhombic dodecahedron as a member of 12-II.** With `a = b = √2`, `u = w = 1`, `L = 0` the eighteen corners of `cell12`
are `(±√2, ±√2, 0)`, `(±√2, 0, ±1)`, `(0, ±√2, ±1)`, `(0, 0, ±2)` (the four midpoints at height `0` repeat the corners);
turned by 45° about the `z`-axis they are the fourteen corners `(±2, 0, 0)`, `(0, ±2, 0)`, `(0, 0, ±2)`, `(±1, ±1, ±1)` of
the rhombic dodecahedron `|x| + |y| ≤ 2`, `|y| + |z| ≤ 2`, `|z| + |x| ≤ 2`, its four-fold axis along `z`.

* `cell12Quarter_fillsSpace`: for every member of 12-II, the half `z ≥ 0` fills space (the point reflection keeps the cell and
  exchanges the halves), and every plane through the `z`-axis halves it again into space-fillers (the half-turn about the
  axis keeps the upper half). So every such quarter fills space.
* `goldberg8XIII_fillsSpace`: the quarter of the rhombic dodecahedron by `z = 0` and the plane `2x - y = 0` (the plane
  `3x + y = 0` of the standard position, turned with the cell). Checked exactly in the Part IV study
  (`exact_xiii_lean.py`: corners, the cover by four congruent parts and Goldberg's formula 143-36).
-/

namespace GoldbergRevisited

open Set MeasureTheory
open scoped Pointwise

section Quarter12

variable {a b u w L : ℝ}

theorem rho0_rho0 (z : Space) : rho0 (rho0 z) = z := by rw [rho0_apply, rho0_apply, neg_neg]

set_option maxHeartbeats 4000000 in
theorem rho0_cell12 : rho0 '' cell12 a b u w L ⊆ cell12 a b u w L := by
  rw [cell12, image_hull]
  apply convexHull_min _ (convex_convexHull ℝ _)
  rintro _ ⟨v, hv, rfl⟩
  apply subset_convexHull
  simp only [c12Pts, mem_insert_iff, mem_singleton_iff] at hv
  rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;>
    simp [rho0_apply, neg3, c12Pts]

/-- the upper half `z ≥ 0` of 12-II -/
def cell12Up (a b u w L : ℝ) : Set Space := cell12 a b u w L ∩ {z | inner ℝ (!₂[0, 0, -1] : Space) z ≤ 0}

theorem isClosed_halfSpace (n : Space) (d : ℝ) : IsClosed {z : Space | inner ℝ n z ≤ d} :=
  isClosed_le (by fun_prop) continuous_const

theorem convex_halfSpace (n : Space) (d : ℝ) : Convex ℝ {z : Space | inner ℝ n z ≤ d} :=
  convex_halfSpace_le (f := fun z => inner ℝ n z) ⟨fun _ _ => inner_add_right _ _ _, fun _ _ => real_inner_smul_right _ _ _⟩ _

/-- **the upper half of every member of 12-II fills space** -/
theorem cell12Up_fillsSpace (ha : 0 < a) (hb : 0 < b) (hu : 0 < u) (hw : 0 < w) (hL : 0 ≤ L) :
    FillsSpace (cell12Up a b u w L) := by
  refine fillsSpace_half (cell12_fillsSpace ha hb hu hw hL) (isCompact_cell12 a b u w L) (convex_cell12 a b u w L) rho0
    (image_eq_of_invol rho0_rho0 rho0_cell12) rho0_rho0 ?_ 0 ?_
  · intro h0; have := congrArg (fun z : Space => z 2) h0; simp at this
  · intro z; rw [rho0_apply]; simp [inner3]

theorem sigZ_cell12Up : sigZ '' cell12Up a b u w L = cell12Up a b u w L := by
  refine image_eq_of_invol sigZ_sigZ ?_
  rintro _ ⟨z, ⟨hz, hz2⟩, rfl⟩
  refine ⟨sigZ_cell12 ⟨z, hz, rfl⟩, ?_⟩
  simp only [mem_ofPred_eq, inner3, sigZ_apply] at hz2 ⊢
  simpa using hz2

/-- **every quarter of 12-II by `z = 0` and a plane through the `z`-axis fills space** -/
theorem cell12Quarter_fillsSpace (ha : 0 < a) (hb : 0 < b) (hu : 0 < u) (hw : 0 < w) (hL : 0 ≤ L) {n₀ n₁ : ℝ}
    (hn : ¬ (n₀ = 0 ∧ n₁ = 0)) :
    FillsSpace (cell12Up a b u w L ∩ {z | inner ℝ (!₂[n₀, n₁, 0] : Space) z ≤ 0}) := by
  refine fillsSpace_half (cell12Up_fillsSpace ha hb hu hw hL)
    ((isCompact_cell12 a b u w L).inter_right (isClosed_halfSpace _ _))
    ((convex_cell12 a b u w L).inter (convex_halfSpace _ _)) sigZ sigZ_cell12Up sigZ_sigZ ?_ 0 ?_
  · intro h0; apply hn
    exact ⟨by simpa using congrArg (fun z : Space => z 0) h0, by simpa using congrArg (fun z : Space => z 1) h0⟩
  · intro z; rw [sigZ_apply]; simp [inner3]; ring

end Quarter12

/-- **Goldberg's 8-XIII**: the quarter of the rhombic dodecahedron (12-II with `a = b = √2`, `u = w = 1`, `L = 0`) by
`z = 0` and the plane `2x - y = 0` through its four-fold axis -/
def goldberg8XIII : Set Space :=
  cell12Up (Real.sqrt 2) (Real.sqrt 2) 1 1 0 ∩ {z | inner ℝ (!₂[2, -1, 0] : Space) z ≤ 0}

theorem goldberg8XIII_fillsSpace : FillsSpace goldberg8XIII := by
  have h2 : 0 < Real.sqrt 2 := Real.sqrt_pos.mpr two_pos
  exact cell12Quarter_fillsSpace h2 h2 one_pos one_pos le_rfl (fun h => two_ne_zero h.1)

end GoldbergRevisited
