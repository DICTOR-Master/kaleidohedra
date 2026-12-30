# From Cube to C60: paper claims and Lean names

Lean 4 v4.35.0-rc2 with Mathlib. Library `HeptahedraLadder` (with the Dehn Canon in `DehnCanon/`), statements in
`Challenge.lean`, proofs in `Solution.lean` (namespace `DictoCubeC60`; the 95 theorem names are in
`comparator.json`). `Axioms.lean` prints the axioms of 229 library theorems (219 of this entry, 10 vendored),
`SolutionAxioms.lean` those of the 95 statements: all depend only on propext, Classical.choice and Quot.sound.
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
| Prop. 1(d): the six permutations are all the symmetries of Q (C3v): every isometry `x ↦ A x + t` mapping Q onto Q is a coordinate permutation | `symm_Q_eq_perm`, `card_symm_Q` | F |
| Prop. 2: the free-diagonal tilings are by directly congruent copies of Q | `half_directly_congruent` | F |
| Prop. 2: 4 choices per cube, uncountably many, also up to congruence (no countable set of tilings holds a congruent copy of every tiling; congruence = an isometry carrying the tiles onto the tiles) | `F2F.four_choices`, `F2F.tilings_uncountable`, `F2F.uncountable_up_to_congruence` | F |
| Theorem 1: exactly four free-diagonal tilings are face-to-face | `F2F.theorem1_ncard`, `F2F.theorem1_eq` | F |
| Prop. 3: the boxes are unions of eight halves of the TO tiling, images of the box at 0 under translations by 2ℤ³ and (1,1,1), cover space with disjoint interiors, and are no TO (proved for all boxes, not only the 45 checked by the script); a TO cluster forces the eight cubes round its centre to be cut through it | `box_eq_iUnion`, `box_halves_TO`, `box_eq_image`, `boxShift_eq`, `box_cover`, `box_interior_disjoint`, `box_ne_TOat`, `F2F.TO_cluster_forces` | F |
| Corollary 1: `[−1,1]³` is the union of the sixteen halves, disjoint interiors | `grandCube_eq_iUnion`, `grand_interior_disjoint` | F |
| Corollary 1: inner halves `s·Q`, outer halves `s − s·Q`, each in `s + TO`, `s ∈ B` | `inner_eq_sQ`, `TO_eq_iUnion_inner`, `outer_eq`, `vS_mem_B`, `outer_subset_TOat` | F |
| Corollary 1: volumes: half 1/2, TO 4, box 4, `[−1,1]³` 8 = 16 × 1/2, each outer half one eighth of its TO | `volume_Q`, `volume_halfZ`, `volume_TO`, `volume_TOat`, `volume_box`, `volume_grandCube`, `volume_grand_sum`, `outer_one_eighth` | F |
| Corollary 1: `[−1,1]² × [−1,0]` is a box of Prop. 3 | `box_lower` | F |
| Corollary 1: `[−1,1]² × [0,1]` is a box of Prop. 3 | not as worded: it is none of the boxes `[2i+k, 2i+k+2] × [2j+k, 2j+k+2] × [k, k+1]` (`box_ne_upper`, library only); it is their congruent image under the tiling symmetry `x ↦ (x₀−1, x₁−1, 1−x₂)` (by hand), in another grouping; wording reported to DICTO | — |
| Theorem 2: ℤ³ ⊃ B ⊃ F, each of index 4; ℤ³/B ≅ (ℤ/2)², B/F ≅ ℤ/4; B = 4F*, F = 4B* | `index_B`, `index_F`, `relIndex_F_B`, `quotB`, `quotF` (`quotB_nonempty`, `quotF_nonempty`), `quotients_not_iso`, `B_eq_four_dual_F`, `F_eq_four_dual_B` | F |
| Theorem 2: the O part (cube, TO) | Prop. 1 above | F |
| Theorem 2: the T part: two pieces make R4 (the second the point reflection of the first), its edges a basis of B, its B-translates tile; the eight halves make RD with disjoint interiors; RD is the Voronoi cell of F | `R4_eq_union`, `R4_half2_eq_refl`, `d_basis_B`, `R4_cover`, `R4_interior_disjoint`, `RD_eq_iUnion`, `tHalf_interior_disjoint`, `RD_eq_voronoi` | F |
| Theorem 2 (proof): T piece volume 2, vol R4 = 4 = [ℤ³ : B], vol RD = 16 = 8 × 2 | `volume_tHalf`, `volume_R4`, `volume_RD` | F |
| Prop. 4(a): no affine map takes the O grouping to the T grouping; the Bain map | `no_ladder_map`, `bain_B_onto_F`, `bain_Z3_not_B` | F |
| Prop. 4(b): the RD tiling by T pieces is not a regrouping of the pair-hull tiling: wherever it is placed, some of its pieces are not pieces of the pair-hull tiling | `rd_not_regrouping` | F |
| Prop. 4(c): B* = F/4, and ℤ³ is no multiple of B* | `Bstar_eq`, `Z3_ne_smul_Bstar` | F |
| Prop. 5, zonotope route: no fourth vector for C, I, D (a triple congruent to the parallelepiped = an orthogonal map carries it, edge for edge, to ± its edges in some order); control: T has one | `no_fourth_C`, `no_fourth_I`, `no_fourth_D`, `fourth_T` | F |
| Prop. 5, corner route: the C, I, D bodies are pitted, not convex, no Voronoi cell | | H |
| Theorem 3 | | H |
| Theorem 4: twenty directly congruent C60 Heptahedra fill the truncated icosahedron | `C60Cover.TI_eq_iUnion`, `C60Cover.interior_disjoint`, `C60Cover.directly_congruent` | F |
| Theorem 5: θ₁ = α + β, θ₂ = 2π − α − 2β; Dehn invariant of the edge list `(3/2) a ⊗ α`, not zero | `C60.theta1_eq`, `C60.theta2_eq`, `C60.dehn_c60Heptahedron`, `C60.dehn_c60Heptahedron_ne_zero` (`Dehn.…`) | F |
| Theorem 5: the edge list is that of the solid; the solid is the piece of Theorem 4 | `FlatEdges.dehnSet_c60`, `FlatEdges.c60Set_eq_c60Heptahedron` | F |
| Theorem 5: no lattice-periodic tiling by congruent copies (any size, mirror images allowed) | `NoTiling.c60Heptahedron_no_periodicTiling` (`Tiling.…`) | F |
| Theorem 5: no tiling of any kind | Debrunner [De80] (scope of a formalisation: `DEBRUNNER-SCOPE.md`) | H |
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

Negative controls (`HeptahedraLadder/Controls.lean`, built with the library; each must fail and does):
`control_reflection_not_symm_Q` (the point reflection of the unit cube is no symmetry of Q),
`control_volume_Q_ne_one`, `control_not_one_quarter` (an outer half is not a quarter of its TO),
`control_T_norms_equal` and `control_T_not_excluded` (the norm test of Prop. 5 cannot exclude T, which has a fourth
vector), `control_box_shift_not_box` (the box at 0 moved by (1,1,0) ∉ B is no box), `control_R4_halves_in_hull`
(R4's own halves pass the regrouping test of Prop. 4(b)); and two `fail_if_success` blocks: the norm test fails to
separate the edges of T and of I.
