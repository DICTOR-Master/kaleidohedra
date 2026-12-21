# Euler bridge for #126's Platonic types (22 Dec 2026)

**Purpose.** #126's `PlatonicTypes` proves the five Platonic types from numbers assumed to
satisfy V − E + F = 2. This study replaces that assumption by an existing, fully credited Lean
proof of Euler's formula for actual convex polyhedra, so the classification is about real
geometric faces, not about numbers.

**Credit.**
- Michal Wallace (tangentproofs/eulers-gem, Apache-2.0): the main Euler–Poincaré proof; face
  finiteness; "every edge of a polytope has exactly two vertices" (`ncard_vertices_of_edge`);
  the `Set.ncard` double-counting lemma. Wallace's own `schlafli_pair_mem_of_regular_polytope`
  already proves this classification, with the same diamond hypothesis and an extra
  halfspace-presentation hypothesis.
- Kim Morrison (kim-em/euler-polyhedron, Apache-2.0): the final layers removing the halfspace
  hypothesis, `EulerPolyhedron.euler_polyhedron` (hypotheses: `IsPolytope p`, `affDim p = 3`).
- Ours: the counting step `key` / `platonic_types` / `no_four_four`, copied verbatim from
  `PlatonicTypes` (#126), and the short bridge joining the two.
Build of the Euler proof: `../2026-12-21-euler-build/README.md`. Toolchain v4.35.0-rc1, same
mathlib pin; the project depends on the built euler-polyhedron as a Lake path dependency.

**Result** (`lean/EulerBridge.lean`). For `p : Set (EuclideanSpace ℝ (Fin 3))` with
`IsPolytope p` (convex hull of finitely many points) and `affDim p = 3`, with V, E, F the
numbers of its geometric faces (`IsFaceOf`) of dimension 0, 1, 2:
if every 2-face contains exactly `a` edges, every edge lies in exactly two 2-faces, every
vertex lies in exactly `b` edges, and `3 ≤ a`, `3 ≤ b`, then

- `platonic_types_of_polytope`: (a, b, V, E, F) ∈ {(3,3,4,6,4), (3,4,6,12,8), (4,3,8,12,6),
  (3,5,12,30,20), (5,3,20,30,12)};
- `schlafli_pair_of_polytope`: (a, b) ∈ {(3,3), (4,3), (3,4), (5,3), (3,5)}.

Euler is no longer an assumption. "Every edge has exactly two vertices" and finiteness are proved.

**Update (22 Dec 2026): the remaining hypotheses are now proved** (`lean/EdgeTwoFaces.lean`,
new theorem `platonic_types_of_polytope'` in `lean/EulerBridge.lean`; the old theorem is kept).

`platonic_types_of_polytope'`: for `p` with `IsPolytope p` and `affDim p = 3`, if every 2-face
contains exactly `a` edges and every vertex lies in exactly `b` edges, then (a, b, V, E, F) is
one of the five Platonic types. No other hypothesis: the diamond property and `3 ≤ a`, `3 ≤ b`
are no longer assumed.

1. `ncard_faces_of_edge`: every edge of a 3-dimensional convex polytope lies in exactly two
   2-faces. Proof: take the midpoint `x` of the edge and the tangent cone `K` at `x` (the
   inequalities of a finite halfspace presentation that are tight at `x`). The maps
   `G ↦ {y ∈ p | y − x ∈ G}` and `g ↦ conicHull (g − x)` match the faces of `K` with the faces
   of `p` through the edge, keeping dimension. Every nonempty face of `K` contains the line of
   the edge, so `K` has no 0-face, one 1-face and one 3-face; the Euler relation for polyhedral
   cones (Σ (−1)^dim = 0) leaves exactly two 2-faces.
2. `3 ≤ a`, `3 ≤ b` are derived from double counting, Euler and two geometric facts:
   `four_le_vertices` (a 3-polytope has at least four vertices: it is the hull of its extreme
   points, Krein–Milman, and three points span at most a plane) and `no_two_faces_regular` (if
   every vertex lies in an edge, there are not exactly two 2-faces: both would contain every
   edge, hence every vertex, hence the whole polytope). The cases a ≤ 2 or b ≤ 2 then
   contradict V − E + F = 2, aF = 2E, bV = 2E. (These are not proved as standalone statements
   "every 2-face has at least three edges" / "every vertex at least three edges"; under the
   regularity hypotheses they follow.)

Further credit for the update: Wallace's `faceEulerSum_polyhedral_cone_diff_zero` (the Euler
relation for polyhedral cones, after Paulson's `Euler_polyhedral_cone`), `conicHull`,
`faces_dim_eq_finrank_eq_singleton`, `affDim_image_affine`, `isConic_of_isFaceOf`,
`eq_singleton_of_affDim_eq_zero`, `interior_closedHalfspace`, face finiteness; Morrison's
`IsPolytope.isPolyhedron` (finite halfspace presentation of a finite convex hull); Mathlib's
Krein–Milman theorem. Ours: the tangent-cone face correspondence and the counting.

**Axioms of the update** (`results/edge-build.log`): `ncard_faces_of_edge`, `four_le_vertices`,
`no_two_faces_regular`, `platonic_types_of_polytope'` depend on `[propext, Classical.choice,
Quot.sound]` only; `results/edge-scan.log`: 0 matches for `sorry`, `native_decide`, `admit`,
`axiom`. No control was run for the update.

**Earlier remaining hypotheses** (of `platonic_types_of_polytope`, now discharged above):
1. `hedge_faces`: every edge lies in exactly two 2-faces (the diamond property).
2. `3 ≤ a`, `3 ≤ b`: the counting alone admits degenerate solutions (e.g. a = 2, V = 2, F = E).

**Axioms** (`results/build.log`): all four theorems depend on `[propext, Classical.choice,
Quot.sound]` only. No `sorry`, `native_decide`, `admit` or `axiom` (`results/scan.log`: 0 matches).

**Controls.**
- Refuted in Lean: `no_four_four_polytope` proves no convex polyhedron has square faces with
  four at every vertex (the square-tiling type (4,4)).
- Fails as expected: `lean/Control.lean` states the counting step with the dodecahedron type
  (5,3,20,30,12) left out of the conclusion; the same proof that closes the true statement fails
  (`results/control.log`, exit 1).
