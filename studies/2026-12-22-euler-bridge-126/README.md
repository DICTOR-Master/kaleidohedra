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

**Remaining hypotheses** (purely combinatorial, true for every convex polyhedron, not proved
here):
1. `hedge_faces`: every edge lies in exactly two 2-faces (the diamond property). Not in
   eulers-gem or euler-polyhedron (Wallace's file lists it as assumed); proving it needs face-lattice
   theory (faces of faces, the quotient at an edge) that these libraries do not yet have.
2. `3 ≤ a`, `3 ≤ b`: every 2-face has at least three edges, every vertex at least three edges.
   Needed: the counting alone admits degenerate solutions (e.g. a = 2, V = 2, F = E).

**Axioms** (`results/build.log`): all four theorems depend on `[propext, Classical.choice,
Quot.sound]` only. No `sorry`, `native_decide`, `admit` or `axiom` (`results/scan.log`: 0 matches).

**Controls.**
- Refuted in Lean: `no_four_four_polytope` proves no convex polyhedron has square faces with
  four at every vertex (the square-tiling type (4,4)).
- Fails as expected: `lean/Control.lean` states the counting step with the dodecahedron type
  (5,3,20,30,12) left out of the conclusion; the same proof that closes the true statement fails
  (`results/control.log`, exit 1).
