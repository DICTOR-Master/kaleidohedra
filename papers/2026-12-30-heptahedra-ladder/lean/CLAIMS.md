# From Cube to C60: paper claims and Lean names

Lean 4 v4.35.0-rc2 with Mathlib. Library `HeptahedraLadder` (with the Dehn Canon in `DehnCanon/`), statements in
`Challenge.lean`, proofs in `Solution.lean` (namespace `DictoCubeC60`; the 55 theorem names are in
`comparator.json`). `Axioms.lean` prints the axioms of 143 library theorems (133 of this entry, 10 vendored),
`SolutionAxioms.lean` those of the 55 statements: all depend only on propext, Classical.choice and Quot.sound.
No `sorry`.

F = formalised, H = by hand (or by the exact scripts named in the paper), not formalised.

| Paper claim | Lean (library name; `DictoCubeC60` statement) | |
|---|---|---|
| Prop. 1(a): TO is the union of the eight `s·Q`, disjoint interiors | `TO_eq_iUnion`, `sQ_interior_disjoint` | F |
| Prop. 1(a): corner, face and edge counts of TO | | H |
| Prop. 1(b): TO is the Voronoi cell of B | `TO_eq_voronoi` | F |
| Prop. 1(c): one corner in 2ℤ³, one in 2ℤ³ + (1,1,1), opposite | `cube_corners` | F |
| Prop. 1(c): the cut cube is its two halves, disjoint interiors | `cubeZ_eq_halves`, `halves_interior_disjoint` | F |
| Prop. 1(c): `TO_p` is the union of the eight halves holding `p`; the `TO_p`, `p ∈ B`, tile | `TOat_eq_iUnion`, `TOat_cover`, `TOat_interior_disjoint` | F |
| Prop. 1(d): the six permutations are symmetries of Q; Q is achiral; all eight halves of a cube are directly congruent to Q | `perm_Q`, `Q_achiral`, `half_directly_congruent` | F |
| Prop. 1(d): the six permutations are all the symmetries of Q (C3v) | | H |
| Prop. 2: the free-diagonal tilings are by directly congruent copies of Q | `half_directly_congruent` | F |
| Prop. 2: uncountably many, also up to congruence | | H |
| Theorem 1: exactly four free-diagonal tilings are face-to-face | `F2F.theorem1_ncard`, `F2F.theorem1_eq` | F |
| Prop. 3: the box grouping | | H |
| Corollary 1: `[−1,1]³` is the union of the sixteen halves, disjoint interiors | `grandCube_eq_iUnion`, `grand_interior_disjoint` | F |
| Corollary 1: inner halves `s·Q`, outer halves `s − s·Q`, each in `s + TO`, `s ∈ B` | `inner_eq_sQ`, `TO_eq_iUnion_inner`, `outer_eq`, `vS_mem_B`, `outer_subset_TOat` | F |
| Corollary 1: volumes (4, 8, "one eighth"), the two boxes of Prop. 3 | | H |
| Theorem 2: ℤ³ ⊃ B ⊃ F, each of index 4; ℤ³/B ≅ (ℤ/2)², B/F ≅ ℤ/4; B = 4F*, F = 4B* | `index_B`, `index_F`, `relIndex_F_B`, `quotB`, `quotF` (`quotB_nonempty`, `quotF_nonempty`), `quotients_not_iso`, `B_eq_four_dual_F`, `F_eq_four_dual_B` | F |
| Theorem 2: the O part (cube, TO) | Prop. 1 above | F |
| Theorem 2: the T part (R4, the rhombic dodecahedron as Voronoi cell of F) | | H |
| Prop. 4(a): no affine map takes the O grouping to the T grouping; the Bain map | `no_ladder_map`, `bain_B_onto_F`, `bain_Z3_not_B` | F |
| Prop. 4(b), (c); Prop. 5; Theorem 3 | | H |
| Theorem 4: twenty directly congruent C60 Heptahedra fill the truncated icosahedron | `C60Cover.TI_eq_iUnion`, `C60Cover.interior_disjoint`, `C60Cover.directly_congruent` | F |
| Theorem 5: θ₁ = α + β, θ₂ = 2π − α − 2β; Dehn invariant of the edge list `(3/2) a ⊗ α`, not zero | `C60.theta1_eq`, `C60.theta2_eq`, `C60.dehn_c60Heptahedron`, `C60.dehn_c60Heptahedron_ne_zero` (`Dehn.…`) | F |
| Theorem 5: the edge list is that of the solid; the solid is the piece of Theorem 4 | `FlatEdges.dehnSet_c60`, `FlatEdges.c60Set_eq_c60Heptahedron` | F |
| Theorem 5: no lattice-periodic tiling by congruent copies (any size, mirror images allowed) | `NoTiling.c60Heptahedron_no_periodicTiling` (`Tiling.…`) | F |
| Theorem 5: no tiling of any kind | Debrunner [De80] | H |
| Theorem 6: Dehn invariants of the flat T, C (1/3 and 1 − √2/2) and D (1/3 and (5 − √5)/10) pieces, not zero | `Flat.dehn_flatT`, `Flat.dehn_flatC`, `Flat.dehn_flatCDeep`, `Flat.dehn_flatD`, `Flat.dehn_flatDDeep`, `Flat.theta2_not_ratPi` and the `_ne_zero` forms | F |
| Theorem 6: the flat I piece is the C60 Heptahedron | Theorem 5 above | F |
| Theorem 6: the edge lists are those of the solids | `FlatEdges.dehnSet_fT`, `dehnSet_fC`, `dehnSet_fC2`, `dehnSet_fD`, `dehnSet_fD2` | F |
| Theorem 6: no lattice-periodic tiling (T, C, D at both depths) | `NoTiling.flatT_…`, `flatC_…`, `flatCDeep_…`, `flatD_…`, `flatDDeep_no_periodicTiling` | F |
| Theorem 6: no tiling of any kind; the flat O piece fills space and is the O piece | Debrunner [De80]; Prop. 1 | H |
| Every n-piece flat dissection of the truncated solid | | H |

The step from "Dehn invariant not zero" to "no lattice-periodic tiling" is the theorem `periodicTiling_dehnSet` of
the Goldberg Revisited II entry (DICTO), copied unchanged into `HeptahedraLadder/DehnPeriodic.lean`. The edge
certificates of the six solids were generated in exact arithmetic over ℚ(√5) and ℚ(√2) by `gen/gen_flat.py` and
are all checked by Lean (Dehn Canon, `IsEdgeData.dehnSet_eq`).
