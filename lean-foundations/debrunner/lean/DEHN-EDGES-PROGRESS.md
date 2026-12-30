# Debrunner's theorem in Lean: step 1, the general edge reading (progress, 31 December 2026)

Project `debrunner`, module `Debrunner.DehnEdges` (with `Debrunner.Controls`). Built against Mathlib
`v4.35.0-rc2` and the vendored Dehn Canon (`DehnCanon/`, DICTO's public dehn-canon-lean, unchanged).
No `sorry`, no new axioms, no `native_decide`; every declaration below depends only on
`propext, Classical.choice, Quot.sound` (`axioms.log`, from `Axioms.lean`).

## What the canon already gave

The canon's `dehnSet P` is **defined from the set alone**, not through triangulations: at each point `x` of `P`
the tangent cone `tcone P x`; at points whose cone has a line as lineality space, the angle of the cone round
that line; `dehnSet P` = Σ over angle classes of (1-dim Hausdorff length of the points with that class) ⊗ class.
So no simplex-by-simplex agreement and no union theorem (`dehnLocal_iUnion`, in the Dehn Canon's `Dehn11Union.lean`, for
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

# Step 2: Hadwiger functionals and the angle sum round a line (31 December 2026)

Two new modules, `Debrunner.Hadwiger` (route step 1) and `Debrunner.AngleSum` (route step 2, the local fact),
with controls added to `Debrunner.Controls`. Same Mathlib and canon; no `sorry`, no new axioms, no
`native_decide`; all 91 declarations in `axioms.log` depend only on `propext, Classical.choice, Quot.sound`.

## A. Hadwiger functionals (`Debrunner/Hadwiger.lean`)

Target: the canon's `DehnSpace = ℝ ⊗[ℚ] Angle`, `Angle = ℝ ⧸ ratPi`, `ratPi = ℚ·π`.

| Name | Meaning |
|---|---|
| `angleFun f hf` | `f : ℝ →ₗ[ℚ] ℚ` with `hf : f π = 0`, read on `Angle` (`ratPi.liftQ`) |
| `hadwigerPair g`, `hadwigerGen g` | the ℚ-bilinear map `(ℓ, θ) ↦ ℓ · g θ` and its lift `DehnSpace →ₗ[ℚ] ℝ` |
| `hadwiger f hf` | **Φ_f**: `ℓ ⊗ θ ↦ ℓ · f θ`, a ℚ-linear map `DehnSpace → ℝ` |

Proved: `pi_mem_ratPi`, `ratPi_le_ker`, `apply_eq_zero_of_mem_ratPi`, `apply_rat_mul_pi`, `apply_two_pi`
(`f(2π) = 0`), `angleFun_mk`, `hadwigerGen_tmul`, **`hadwiger_tmul`** (well defined: value `ℓ · f θ` on
`ℓ ⊗ [θ]`), `hadwiger_edgeTerm`, `hadwiger_add`, `hadwiger_sum` (additive), `comp_mkQ_pi`,
`angleFun_comp_mkQ`, `hadwiger_comp_mkQ`, `hadwigerGen_coord` (the `i`-th coordinate in a ℚ-basis of `Angle`
is a Hadwiger functional), **`dehnSpace_eq_zero_iff`** (separation: `x = 0 ↔ ∀ f, f π = 0 → Φ_f x = 0`),
`dehnSpace_eq_iff`, **`dehnSet_eq_zero_iff_hadwiger`** (corollary for `dehnSet P`), `hadwiger_dehnSet`
(for a polytope, `Φ_f(P) = Σ_edges length · f(dihedral)`).

The separation needs no finite-dimensional span: a ℚ-basis of the whole quotient `Angle`
(`Basis.ofVectorSpace`) and `TensorProduct.equivFinsuppOfBasisRight` identify `DehnSpace` with finitely
supported families of reals; each coordinate is `Φ_f` for `f = b.coord i ∘ (quotient map)`, which vanishes on π
because π maps to 0 in `Angle`.

## B. Angle sum round a line (`Debrunner/AngleSum.lean`)

General form (any finite-dimensional inner product space; the canon's `wedgeAngle`, area of the slice in the
unit disc of `Kᗮ`): finitely many convex sets `T i`, each invariant under translation along `K`, with pairwise
disjoint interiors:
* **`wedgeAngle_sum_le_two_pi`**: `Σ wedgeAngle (T i) K ≤ 2π`;
* **`wedgeAngle_sum_eq_two_pi`**: `= 2π` when they cover space.

Supporting lemmas: `slice`, `convex_slice`, `wedgeSet_eq_slice_inter`, `convex_wedgeSet`,
`mem_of_proj_mem_slice`, `interior_slice_subset` (interior of the slice lies in the interior of the set),
`wedgeSet_inter_null` (slices meet only on null frontiers, `Convex.addHaar_frontier`),
`volume_ball_toReal_pos`, `sum_volume_wedgeSet` (measure additivity on the disc).

Special members: `wedgeAngle_univ` (2π), **`wedgeAngle_halfSpace`** (a half-space whose boundary contains the
line: π; from the canon's `wedgeAngle_split` and the symmetry `w ↦ −w`), `convex_halfSpace'`,
`halfSpace_add_mem`. The half-space members are covered by the general theorem directly.

Canon forms: `convex_cone`, `cone_add_mem`, `cone_wedgeAngle_sum_eq_two_pi` (wedges `cone a univ`, normals in
`Kᗮ`); `convex_of_cone`, `add_mem_of_mem_linSpace` (a cone containing 0, closed under addition and positive
scaling, is invariant along its `linSpace`), `cone_sum_eq_two_pi`, `cone_sum_le_two_pi` (cones with
`K ≤ linSpace`), **`dihedral_sum_eq_two_pi`** (cones with lineality space exactly `K`: the canon's `dihedral`
angles add to 2π); **`tcone_sum_eq_two_pi`**, `tcone_sum_le_two_pi` (tangent cones of convex sets at a common
point, with `K` in each lineality space: = 2π if the cones cover space, ≤ 2π otherwise).

## Controls (added to `Debrunner/Controls.lean`)

* Hadwiger, must fail: `control_hadwiger_needs_pi` (for some `f` with `f π ≠ 0` no linear map
  `ℓ ⊗ θ ↦ ℓ · f θ` exists). Positive twins: `control_hadwiger_tetra` (some Φ_f of the regular tetrahedron is
  non-zero), `control_hadwiger_cube` (all vanish on the cube).
* Angle sum, must fail: `control_cover_needed` (without the cover the sum is not 2π: one half-space, π) and
  `control_disjoint_needed` (without disjoint interiors: space twice, 4π). Positive twins:
  `control_halfSpace_angle` (π), `control_two_halfSpaces` (two opposite half-spaces round the `x₂`-axis: 2π, by
  the theorem). Helpers `axisK`, `nrm`, `nrm_ne_zero`, `nrm_mem_orth`, `disjoint_interior_halfSpaces`,
  `halfSpaces_cover`.

Size this pass: 41 lemmas and theorems in the two modules, 13 control declarations, 7 definitions.

## Next (not started), with the route revised

The canon's intrinsic `dehnSet` suggests reading Φ_f as an integral, which avoids cutting edge lines into
segments: `Φ_f(dehnSet P) = ∫ g(edgeAngle P x) dH¹(x)` with `g = angleFun f hf` (finite sum over angle classes).
Then for a finite set of tiles the sum of their Φ_f is `∫ Σ_tiles g(edgeAngle B x) dH¹`, and the integrand
vanishes wherever the tiles at `x` cover a neighbourhood and share the line (by `tcone_sum_eq_two_pi`,
`wedgeAngle_halfSpace`, `f(2π) = 0`).

1. **Integral form of Φ_f** (`Φ_f(dehnSet P)` as an `H¹` integral; sums over tiles). 5–8.
2. **Tilings and tangent cones** (definition: congruent copies, locally finite, disjoint interiors, cover;
   finitely many tiles at a point; their tangent cones cover space; disjoint interiors of the cones, from the
   active-constraint form of `tcone` for polytopes). 12–20.
3. **Faces at a point** (a polytope cone with a plane as lineality space is a half-space; at all but finitely
   many points of an edge line in a bounded region, every tile through the point has that line in its
   lineality space; the exceptional points, vertices and transversal crossings, are finite hence `H¹`-null).
   15–25.
4. **Cancellation** (the integrand vanishes off a neighbourhood of `∂C_n`). 8–12.
5. **Counting** (`vol P > 0`; `N_n ≥ (2n)³ / vol P`; tiles meeting the boundary shell `O(n²)`; congruent tiles
   have equal Φ_f by the canon's `dehnSet_image`). 12–20.
6. **Growth bound and limit** (at most `K` tiles at a point, boundary term `O(n²)`, so `N_n · Φ_f(P) = O(n²)`,
   hence `Φ_f(P) = 0`; then `dehnSet_eq_zero_iff_hadwiger`). 6–10.

**Revised estimate of what remains for the theorem: about 60–95 lemmas** (before this pass: 65–105 for the
remaining rows, plus 15–23 optional edge-reading items, which stay optional).

# Step 3: the integral form, tilings, faces, and the cancellation (31 December 2026)

Four new modules, `Debrunner.Integral`, `Debrunner.Tiling`, `Debrunner.Faces`, `Debrunner.Cancel`, with
controls added to `Debrunner.Controls`. Same Mathlib and canon; no `sorry`, no new axioms, no `native_decide`;
all 163 declarations in `axioms.log` depend only on `propext, Classical.choice, Quot.sound`.
This pass: 63 lemmas and theorems, 9 control declarations, 8 definitions (and one `Fact` instance,
`finrank Space = 3`). Items 1–3 of the Step 2 list are done, item 4 is done, and the limit of item 6 is done
conditionally on the counting statement of item 5.

## Definitions

| Name | Meaning |
|---|---|
| `hDensity f hf P x` | the Hadwiger density: `f` of the canon's angle class `edgeAngle P x` (via `angleFun`); `f(dihedral (tcone P x))` at edge points, `0` elsewhere |
| `Space`, `IsConvexBody`, `IsTiling` | **DICTO's**, word for word from the Lean entry of *Goldberg Revisited, Part II* (`Statement.lean`, as vendored in the heptahedra-ladder entry): copies `g i '' P` by isometries (mirror images allowed) of a convex body, countably many, covering, pairwise disjoint interiors, every bounded set meets finitely many. The definition has no periodicity in it (periodicity is a separate hypothesis of the periodic theorem there), so it is used unchanged |
| `tilesAt T x` | the tiles containing `x` |
| `LocFin T` | the local finiteness clause of `IsTiling`, for any family |
| `LocallyConic C x` | near `x`, `C` coincides with `x + tcone C x` |
| `boundaryTiles T F` | the tiles of the finite patch `F` that meet a tile outside `F` |

## Item 1: integral form of Φ_f (`Integral.lean`)

`edgeAngle_of_isEdgePoint`, `edgeAngle_of_not_isEdgePoint`, `hDensity_of_isEdgePoint`,
`hDensity_of_not_isEdgePoint`, `hDensity_eq_indicator`, `isEdgePoint_iff_exists`, `measurableSet_isEdgePoint`,
`hDensity_eq_sum` (on a polytope: a finite sum of constants on the edges), `edgeSet_measure_ne_top`,
`integrable_edgeTerm`, `integrable_hDensity`, `hadwiger_dehnSet_eq_sum_cones`,
**`hadwiger_dehnSet_eq_integral`** (`Φ_f(dehnSet P) = ∫ hDensity f hf P dH¹`),
**`hadwiger_dehnSet_eq_setIntegral`** (`Φ_f(dehnSet P) = ∫ over the edge points x of P of f(dihedral (tcone P x)) dH¹`),
`sum_hadwiger_eq_integral` (sum over finitely many polytopes). Congruent copies: `hDensity_image`,
`hadwiger_dehnSet_image`, `integral_hDensity_image`, `sum_hadwiger_copies` (from the canon's `dehnSet_image`).

## Item 2: tilings and tangent cones (`Tiling.lean`)

`tilesAt_finite` (**finitely many tiles at a point**), `eventually_mem_imp` (near `x` every tile met contains `x`),
`exists_mem_tcone`, **`iUnion_tcone_tilesAt`** (the tangent cones at `x` of the tiles containing `x` cover space),
`locallyConic_sol`, `locallyConic_of_isPoly` (a polytope is locally conic at every point),
`smul_mem_interior_tcone`, **`disjoint_interior_tcone`** (cones at a common point of locally conic sets with
disjoint interiors have disjoint interiors), **`tiles_wedgeAngle_sum`** (angles round `K` add to 2π where every
tile's cone contains `K` in its lineality space), **`tiles_dihedral_sum`** (dihedral angles add to 2π where every
tile's cone has lineality space exactly `K`), `tiles_sum_hDensity_eq_zero`. For `IsTiling`: `IsTiling.locFin`,
`IsTiling.cover`, `IsTiling.disj`, `IsTiling.tilesAt_finite`, `IsTiling.iUnion_tcone`,
`IsTiling.disjoint_interior_tcone`, `IsTiling.dihedral_sum`, `IsTiling.wedgeAngle_sum`.

## Item 3: faces at a point (`Faces.lean`)

`interior_tcone_nonempty`, `interior_hyperplane`, **`cone_eq_halfSpace`** (a polyhedral cone with non-empty
interior whose lineality space is a hyperplane is a half-space `{⟪c, v⟫ ≤ 0}`, `c ≠ 0` perpendicular to it),
**`tcone_eq_halfSpace`** (the same for a tangent cone of a solid polytope), `wedgeAngle_tcone_face` (angle π round
any line in it), `tcone_eq_univ_of_linSpace_eq_top`, `hDensity_eq_f_wedgeAngle` (3-space: where the cone contains
the line `K`, the density is `f` of the angle round `K`; edge: dihedral angle, face: π, interior: 2π),
**`tiles_sum_hDensity_eq_zero_of_le`** (where every tile's cone contains `K`, faces included, the densities add to
zero), **`exc_line_null`** (on a line, the points where a polytope's cone does not contain the line in its
lineality space have length zero: one crossing per facet plane not parallel to the line), `finrank_linSpace_edgeCone`,
`edge_exc_null`, `edge_exc_tiles_null`, **`edge_sum_hDensity_null`** (on every edge of every tile of a tiling by
solid polytopes, the points where the densities of the tiles do not add to zero have length zero),
`interior_image_nonempty`, `IsTiling.edge_sum_hDensity_null`.

The task statement asked for "a different lineality space"; the form proved is "does not contain the edge line".
Points where another tile's cone contains the line but is a half-space (a face through the edge, angle π) or all
of space are not exceptional: `tiles_sum_hDensity_eq_zero_of_le` handles them, since `f(π) = f(2π) = 0`.

## Item 4: cancellation in a patch (`Cancel.lean`)

`mem_boundaryTiles`, `boundaryTiles_subset`, `hDensity_of_notMem`, `sum_eq_sum_tilesAt`,
`ae_sum_hDensity_eq_zero` (at points all of whose tiles lie in `F` the densities of `F` cancel almost everywhere),
`abs_sum_le_boundary`, **`abs_sum_hadwiger_le`** (`|Σ_{i ∈ F} Φ_f(T i)| ≤ Σ over boundary tiles of ∫ |hDensity|`),
`integral_abs_hDensity_image`, **`IsTiling.card_mul_abs_hadwiger_le`**
(`#F · |Φ_f(P)| ≤ #∂F · ∫ |hDensity P| dH¹`), **`IsTiling.dehnSet_eq_zero_of_folner`**: if for every `ε > 0` some
non-empty finite patch has `#∂F ≤ ε · #F`, then `dehnSet P = 0` (this is the limit of item 6, done here).

## Controls (added to `Controls.lean`)

* Integral form, positive: `control_integral_tetra` (some Φ_f integral of the regular tetrahedron is not zero),
  `control_integral_cube` (zero for the cube).
* Cones covering space, must fail: `control_tcone_cover_needs_cover` (without the cover, the single closed tile
  `{0}` has cones not covering space). Positive twin: `control_tcone_cover_halfSpaces` (the two closed
  half-spaces, by the theorem). Helper `isClosed_halfSpace'`.
* Face cones, must fail: `control_face_needs_interior` (without non-empty interior, the cone of normals `n`, `−n`,
  lineality space a plane, is the plane `n⊥`, not a half-space). Positive twin: `control_face_halfSpace` (the cone
  of the single normal `n`, by the theorem). Helpers `interior_halfSpace_nonempty`, `finrank_orth_nrm`.

## Next: item 5, counting (not started)

One statement remains for **Debrunner's theorem** (`IsTiling P g → IsPoly P → dehnSet P = 0`): the hypothesis of
`IsTiling.dehnSet_eq_zero_of_folner`. Take `F_R` = the tiles meeting the ball `B(0, R)` (finite by local
finiteness), `D` = diameter of `P`:
1. `vol P > 0` (non-empty interior), `vol (g '' P) = vol P` (isometries preserve volume);
2. tiles meet in null sets (disjoint interiors, frontiers of convex sets null), so the volumes of finitely many
   tiles add up to the volume of their union;
3. cover: `vol B(0, R) ≤ #F_R · vol P`;
4. a boundary tile of `F_R` meets a tile not meeting `B(0, R)`, so it lies in the shell `R − D ≤ |x| ≤ R + D`:
   `#∂F_R · vol P ≤ vol(shell) = c((R + D)³ − (R − D)³)`;
5. `vol B(0, r) = r³ · vol B(0, 1)` (`Measure.addHaar_ball`), so `#∂F_R / #F_R ≤ ((R+D)³ − (R−D)³) / R³ → 0`;
6. assembly: `debrunner_dehnSet_eq_zero`.

## Revised estimate

Step 3 planned 32–53 for items 1–3; this pass proved 63 lemmas and theorems (items 1–4 and the limit of item 6).
**Remaining for the theorem: about 14–22 lemmas** (item 5, counting, 12–18; final assembly, 2–4). The edge-reading
items 1–2 of step 1 stay optional.

# Step 4: counting, and Debrunner's theorem assembled (31 December 2026)

Two new modules, `Debrunner.Counting` (route item 5) and `Debrunner.Main` (assembly), with controls in the new
`Debrunner.CountingControls`. Same Mathlib and canon; no `sorry`, no new axioms, no `native_decide`; all 185
declarations in `axioms.log` depend only on `propext, Classical.choice, Quot.sound` (the 22 new ones also in
`lean/counting-axioms.log`).

**`debrunner`** (`Main.lean`): `IsTiling P g → IsPoly P → dehnSet P = 0`. No further hypotheses: DICTO's
`IsTiling` already makes `P` a convex body (compact, convex, non-empty interior). Proof:
`h.dehnSet_eq_zero_of_folner hP (h.folner)`.

## Definition

| Name | Meaning |
|---|---|
| `IsTiling.ballPatch h R` | the tiles meeting the closed ball `B(0, R)`; a `Finset` by local finiteness |

## Item 5: counting (`Counting.lean`), `D = diam P`

* Volumes: `isometryEquiv_measurePreserving` (every isometry of `Space` preserves volume, by Mazur–Ulam:
  a linear isometry followed by a translation), `volume_isometry_image`, **`IsTiling.volume_tile`**
  (`vol(g i '' P) = vol P`), `IsTiling.isCompact_tile`, `IsTiling.convex_tile`, **`IsTiling.volume_inter`**
  (two tiles meet in a null set: the intersection lies in the two frontiers, `Convex.addHaar_frontier`),
  **`IsTiling.card_mul_le_volume`** (`k` tiles inside `B`: `k · vol P ≤ vol B`), `IsTiling.volume_le_card_mul`
  (a set covered by `k` tiles: `vol ≤ k · vol P`), `IsTiling.volume_pos` (`0 < vol P < ∞`).
* The patch: `IsTiling.mem_ballPatch`, `IsTiling.closedBall_subset_patch`, `IsTiling.ballPatch_nonempty`,
  `IsTiling.volume_ball_le_card` (`vol B(0, R) ≤ #F_R · vol P`), `IsTiling.card_ball_mul_ge`
  (reals: `R³ · vol B(0, 1) ≤ #F_R · vol P`).
* The boundary: `IsTiling.dist_le_diam`, **`IsTiling.boundaryTiles_subset_shell`** (every boundary tile of `F_R`
  lies in `R − D < |x| ≤ R + D`), `volume_shell_add` (shell volume from `Measure.addHaar_ball`,
  `addHaar_closedBall`), **`IsTiling.card_boundary_mul_le`** (`#∂F_R · vol P ≤ ((R+D)³ − (R−D)³) · vol B(0, 1)`
  for `R ≥ D`).
* **`IsTiling.folner`**: for every `ε > 0` there is a non-empty patch with `#∂F ≤ ε · #F` (take
  `R = max(1, D, 8D/ε)`, using `(R+D)³ − (R−D)³ ≤ 8DR²`); this is exactly the hypothesis of
  `IsTiling.dehnSet_eq_zero_of_folner`.

## Controls (`CountingControls.lean`)

* Must fail: `control_overlap_fails` (without disjointness, two copies of the unit ball inside the unit ball break
  `2 · v ≤ vol B`). Positive twin: `control_disjoint_holds` (two disjoint unit balls, centres 3 apart, give
  `2 · v ≤ vol(union)`).

Size this pass: 19 lemmas and theorems in `Counting`, 1 in `Main`, 1 definition, 2 controls.

## Status

**Debrunner's theorem is proved in Lean, sorry-free, from DICTO's `IsTiling` and the canon's `IsPoly` and
`dehnSet`.** Remaining items are optional: the edge-reading items 1–2 of step 1 (relating `dehnSet` to an explicit
edge list), and any restatement for a submission entry.

## Local comparator, 31 December 2026
Entry at k-research 4a72b0786, built with real package folders: "Your solution is okay"; Lean kernel, NanoDa and con-ron accept.
