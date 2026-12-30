# Debrunner's theorem in Lean: step 1, the general edge reading (progress, 31 December 2026)

Project `debrunner`, module `Debrunner.DehnEdges` (with `Debrunner.Controls`). Built against Mathlib
`v4.35.0-rc2` and the vendored Dehn Canon (`DehnCanon/`, DICTO's public dehn-canon-lean, unchanged).
No `sorry`, no new axioms, no `native_decide`; every declaration below depends only on
`propext, Classical.choice, Quot.sound` (`axioms.log`, from `Axioms.lean`).

## What the canon already gave

The canon's `dehnSet P` is **defined from the set alone**, not through triangulations: at each point `x` of `P`
the tangent cone `tcone P x`; at points whose cone has a line as lineality space, the angle of the cone round
that line; `dehnSet P` = Σ over angle classes of (1-dim Hausdorff length of the points with that class) ⊗ class.
So no simplex-by-simplex agreement and no union theorem (`dehnLocal_iUnion`, in the deltahedra project, for
non-convex unions) were needed: the edge reading is a regrouping of that sum by tangent cone, plus the proof
that the groups are segments. The canon's `dehnSet_eq_dehn_edgeList` reads the same sum by *constraint sets*
of a given half-space description; the new reading is by geometric edges and does not depend on the
description.

## Definitions (all intrinsic: from `P` alone)

| Name | Meaning |
|---|---|
| `IsEdgePoint P x` | `x ∈ P` and the lineality space of `tcone P x` is a line |
| `edgeSet P T` | the points of `P` whose tangent cone is exactly `T` |
| `edgeCones P` | the tangent cones met at edge points (the wedges of the edges) |
| `edges P` | the sets `edgeSet P T`, `T ∈ edgeCones P` |
| `edgeLength e` | 1-dimensional Hausdorff measure of `e` |
| `dihedral T` | angle of the wedge `T` round its lineality line (`wedgeAngle`, area of a disc sector) |
| `edgeDihedral P e` | `dihedral` of the tangent cone at any point of `e` |

## Proved (names)

Tangent cones of convex sets: `mem_tcone`, `zero_mem_tcone`, `sub_mem_tcone`, `smul_mem_tcone`,
`add_smul_mem_of_le`, `add_mem_tcone`, `mem_linSpace_tcone` (lineality space = `{v | v, -v in the cone}`),
`tcone_subset_of_mem_openSegment`, `tcone_eq_of_mem_openSegment` (the cone is constant on an open segment
between two points with the same cone), `tcone_eq_univ_of_mem_interior`, `not_isEdgePoint_of_mem_interior`.

Edges of convex sets are maximal segments: `mem_edgeSet`, `convex_edgeSet`, `sub_mem_linSpace_of_mem_edgeSet`,
`edgeSet_subset_line` (each edge lies on the lineality line of its cone), `disjoint_edgeSet`,
`edgeSet_nonempty`, `edgeSet_injOn` (an edge determines its cone), `mem_edgeSet_of_tcone_eq` (maximality),
`isEdgePoint_of_mem_edgeSet`.

Polytopes (`IsPoly`): `tcone_sol_mem_range`, `edgeCones_finite`, `edges_finite`, `measurableSet_act_eq`,
`measurableSet_edgeSet`, and the edge reading in three forms:

* `dehnSet_eq_sum_edgeCones`: `dehnSet P = Σ_{T ∈ edgeCones P} length(edgeSet P T) ⊗ θ(T)`;
* `dehnSet_eq_sum_edgeTerm`: the same with `edgeTerm length (dihedral T)`; `theta_of_mem_edgeCones`;
* **`dehnSet_eq_sum_edges`**: `dehnSet P = Σ_{e ∈ edges P} edgeTerm (edgeLength e) (edgeDihedral P e)`;
  `edgeDihedral_edgeSet`.

Outward normals: `dihedral_two_planes` (a wedge `{⟪n₁,v⟫ ≤ 0, ⟪n₂,v⟫ ≤ 0}`, `n₁, n₂` independent, in 3-space,
has dihedral angle `π − ∠(n₁, n₂)`, from the canon's `wedgeAngle_two_planes`), and `dehnSet_eq_sum_normals`
(the edge reading with the angles from normals, given that each edge wedge is such a two-plane wedge).

No non-emptiness of the interior is needed for any of these.

Controls (`Debrunner.Controls`): `control_tetra_has_edge`, `control_tetra_edges_nonempty` (the reading is not
vacuous), `control_angles_matter`, `control_lengths_matter` (setting all dihedral angles, or all lengths, to 0
contradicts the tetrahedron's non-zero invariant), `control_cube_edge_sum` (positive control: the cube's edge
sum is 0).

## Next (not started)

1. **Two facets at an edge.** For `IsPoly P` in 3-space with non-empty interior, at an edge point the tangent
   cone is exactly a two-plane wedge with independent outward normals (a pointed polyhedral cone with non-empty
   interior in the plane perpendicular to the edge is cut out by its two extreme half-planes). This discharges
   the hypothesis of `dehnSet_eq_sum_normals` and gives "exactly two facets meet". Rough size 10–15 lemmas
   (2-dimensional cone geometry, not in Mathlib).
2. **Edges are open segments of positive length**, `edgeLength = distance of the end points` (for a polytope
   the set is relatively open in its line; the canon's `hausdorff_openSegment` then gives the length).
   Rough size 5–8.
3. The rest of the Debrunner route as in `DEBRUNNER-SCOPE.md` (tangent cones of tiles covering space; angle
   additivity round a line; segments of the arrangement; Hadwiger functionals; counting; assembly). The
   intrinsic, tangent-cone form of `dehnSet` suits step 2 of that route directly: the cancellation of interior
   edges is a statement about the cones of the tiles at a point, so items 1–2 here may not all be needed for
   the theorem itself (they are needed to read the result against the papers' edge tables).

## Revised estimate

Row 1 of the scope ("general edge reading", 25–40) is done: 37 declarations this pass (32 lemmas and
theorems, 5 controls), 7 definitions. Items 1–2 above: 15–23. Remaining rows of the scope: 65–105.
**Total remaining: about 80–130 lemmas** (of which 15–23 optional for the theorem itself).
