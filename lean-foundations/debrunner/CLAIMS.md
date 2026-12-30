# Debrunner's theorem: claims and Lean names

Lean 4 v4.35.0-rc2 with Mathlib. Library `Debrunner` (with the Dehn Canon in `DehnCanon/`: seventeen modules of
DICTO's dehn-canon-lean, PALOMAR-2026-11-20-000003, unchanged), statements in `Challenge.lean`, proofs in
`Solution.lean` (namespace `DictoDebrunner`; the 6 compared theorem names are in `comparator.json`).
`SolutionAxioms.lean` prints the axioms of the 6 statements, `Axioms.lean` those of the library theorems: all depend
only on propext, Classical.choice and Quot.sound. No `sorry` outside `Challenge.lean`.

One line per claim of the README and of the Challenge header: claim :: kind :: compared theorems :: why it is more
than an example.

- Debrunner's theorem: every convex polytope whose isometric copies tile space (IsTiling: convex body, countably many copies, mirror images allowed, cover, pairwise disjoint interiors, locally finite; no periodicity) has Dehn invariant zero :: impossibility :: debrunner :: for every index type, every family of isometries and every convex polytope
- The hypotheses can hold: the cube [-1/2,1/2]^3 and its translates by all integer vectors tile space, and the cube is a convex polytope :: construction :: cube_isTiling, cube_isPoly :: a full tiling in the sense of IsTiling, not a finite patch
- The conclusion for the cube: its Dehn invariant is zero :: structure :: cube_dehnSet :: the canon's dehnSet_cube, for the tiling cube of the statements
- The conclusion is not automatic: the regular tetrahedron has Dehn invariant not zero (Dehn 1901) :: structure :: tetra_dehnSet_ne_zero :: dehnSet is not identically zero
- The regular tetrahedron fills space in no way: no family of its isometric copies is a tiling :: impossibility :: tetra_not_isTiling :: for every index type and every family of isometries, periodic or not

Not formalised (README, formalization.yaml): scissors congruence of a tiling polyhedron to a cube (Sydler's theorem
is not formalised); tilings by solids that are not convex or by several different solids; dimensions other than 3;
the edge form of the conclusion (library lemmas `dehnSet_eq_sum_edges`, `hadwiger_dehnSet`, not compared).
