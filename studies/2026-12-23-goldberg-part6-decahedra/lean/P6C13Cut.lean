module

public import GoldbergRevisited.P6Halves

@[expose] public section

/-!
# Goldberg's 10-X and 10-XI: halves of 13-I by planes through its 2-fold axis (the cut)

M. Goldberg, "On the space-filling decahedra", Structural Topology 7 (1982) 39-44, p. 40: "If a space-filler has an axis of
symmetry, then a plane cut containing this axis will divide the polyhedron into two congruent parts. Sometimes this can be
done in several ways ... Examples of such divisions are exhibited in 10-X, 10-XI, ..."; table: 10-X "1/2 of 13-I",
10-XI "1/2 of 13-I". 13-I: M. Goldberg, "Convex polyhedral space-fillers of more than twelve faces", Geom. Dedicata 8 (1979).

**The parent** `goldberg13I`: Goldberg's 13-I as rebuilt in Part V (25 Dec 2026, after DICTO's reading of Goldberg's top views
that each drawn layer holds one orientation of the pentagons): the Dirichlet region of `(1/6, 1/3, 0)` in the p4g orbit of
`(a, 1/2 - a)`, `a = 1/6`, with a 4_2 screw stacking of layer height `h`, `h^2 = 1/20`, in the coordinates `(x, y, z/h)`
(the same corners as `goldberg13I` of the Part V entry, module `P5C13b`). Its symmetries: the vertical mirror
`x + y = 1/2`, the horizontal mirror `z = 0`, and their product, the half-turn `p6c13Ht` about the line `x + y = 1/2, z = 0`.

**The cut**: for every real `s`, the plane `x + y + s z = 1/2` contains that axis, and the half-turn exchanges its two sides,
so each half fills space whenever 13-I does (`p6c13_halfAxis_of`). The tiling of 13-I itself is the certificate of Part V,
checked in the modules `P6C13a`, `P6C13b`. Which slopes give Goldberg's rows is checked exactly by `halves13_ten.py` of the
Part VI study (28 Dec 2026): `s` strictly between `-1` and `-41/100` gives 640-1(14), 23 edges (10-XI); `s = -1`, the plane
through two opposite corners of the rhombs, gives 541-2(12), 22 edges (our reading of the printed row of 10-X).

All motions used (the half-turn here, the quarter turns about the `z` axis and the lattice of the certificate) act on `z` alone
by `z ↦ ±z + c` and on `(x, y)` by plane isometries, so they stay isometries after the scaling `(x, y, z) ↦ (x, y, h z)`.

DICTO, with Claude (Anthropic).
-/

namespace GoldbergRevisited

open Set

section P6C13Cut

/-- **Goldberg's 13-I** (rebuilt in Part V; coordinates `(x, y, z/h)`, `h^2 = 1/20`; 1(10)20-1(20), 32 edges) -/
def goldberg13I : Set Space := convexHull ℝ {!₂[(-13/80), (27/80), 0], !₂[(-7/80), (33/80), (-1)], !₂[(-7/80), (33/80), 1], !₂[(-3/50), (3/100), 0], !₂[0, 0, (-1/2)], !₂[0, 0, (1/2)], !₂[(3/100), (3/50), (-1)], !₂[(3/100), (3/50), 1], !₂[(3/50), (-3/100), 0], !₂[(7/80), (47/80), (-1)], !₂[(7/80), (47/80), 1], !₂[(13/80), (53/80), 0], !₂[(27/80), (13/80), (-1)], !₂[(27/80), (13/80), 1], !₂[(33/80), (7/80), 0], !₂[(11/25), (47/100), (-1)], !₂[(11/25), (47/100), 1], !₂[(47/100), (14/25), 0], !₂[(1/2), (1/2), (-1/2)], !₂[(1/2), (1/2), (1/2)], !₂[(53/100), (11/25), 0]}

theorem isCompact_goldberg13I : IsCompact goldberg13I := by
  rw [goldberg13I]; exact (Set.toFinite _).isCompact_convexHull (𝕜 := ℝ)

theorem convex_goldberg13I : Convex ℝ goldberg13I := by
  rw [goldberg13I]; exact convex_convexHull ℝ _

/-- the half-turn about the 2-fold axis `x + y = 1/2, z = 0` of the cell -/
noncomputable def p6c13M : Fin 3 → Fin 3 → ℝ := ![![0, (-1), 0], ![(-1), 0, 0], ![0, 0, (-1)]]
theorem p6c13M_ortho : OrthoR p6c13M := by simp only [OrthoR, p6c13M]; norm_num
noncomputable def p6c13Ht : Space ≃ᵃⁱ[ℝ] Space := isoR p6c13M p6c13M_ortho !₂[(1/2), (1/2), 0]
theorem p6c13Ht_apply (z : Space) : p6c13Ht z = !₂[(1/2) + ((-1) * z 1), (1/2) + ((-1) * z 0), 0 + ((-1) * z 2)] := by
  ext i; fin_cases i <;> simp [p6c13Ht, isoR_coord, p6c13M]
theorem p6c13Ht_invol (z : Space) : p6c13Ht (p6c13Ht z) = z := by
  rw [p6c13Ht_apply, p6c13Ht_apply]; ext i; fin_cases i <;> simp <;> ring

set_option maxHeartbeats 4000000 in
theorem p6c13Ht_sub : p6c13Ht '' goldberg13I ⊆ goldberg13I := by
  rw [goldberg13I, image_hull]
  apply convexHull_min _ (convex_convexHull ℝ _)
  rintro _ ⟨v, hv, rfl⟩
  apply subset_convexHull
  simp only [mem_insert_iff, mem_singleton_iff] at hv
  rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> simp [p6c13Ht_apply] <;> norm_num

/-- the half-turn maps 13-I onto itself -/
theorem p6c13Ht_image : p6c13Ht '' goldberg13I = goldberg13I := image_eq_of_invol p6c13Ht_invol p6c13Ht_sub

/-- the half of 13-I on one side of the plane `x + y + s z = 1/2` through the 2-fold axis -/
def p6c13Half (s : ℝ) : Set Space := goldberg13I ∩ {z | inner ℝ (!₂[1, 1, s] : Space) z ≤ (1/2)}

/-- **every half of 13-I by a plane through its 2-fold axis fills space, if 13-I does**: the half-turn about the axis maps
13-I onto itself and exchanges the two sides of the plane -/
theorem p6c13_halfAxis_of (h13 : FillsSpace goldberg13I) (s : ℝ) : FillsSpace (p6c13Half s) :=
  fillsSpace_half h13 isCompact_goldberg13I convex_goldberg13I p6c13Ht p6c13Ht_image p6c13Ht_invol
    (ne_zero_of_coord 0 (by simp)) (1/2) (fun z => by rw [p6c13Ht_apply]; simp [inner3]; ring)

/-- **Goldberg's 10-XI** (640-1(14), 23 edges): the half of 13-I by the plane `x + y - (73/100) z = 1/2` through the 2-fold
axis; every slope strictly between `-1` and `-41/100` gives the same formula (`halves13_ten.py`) -/
def goldberg10XI : Set Space := p6c13Half (-73/100)

/-- **10-X, as we read it** (541-2(12), 22 edges; printed 541-3(10), 21 edges, which no polyhedron has): the half of 13-I by
the plane `x + y - z = 1/2` through the 2-fold axis and two opposite corners of the rhombs, as in Goldberg's drawing -/
def goldberg10XRead : Set Space := p6c13Half (-1)

end P6C13Cut

end GoldbergRevisited
