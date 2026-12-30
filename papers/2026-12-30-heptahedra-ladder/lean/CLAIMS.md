# From Cube to C60: paper claims and Lean names

Lean 4 v4.35.0-rc2 with Mathlib. Library `HeptahedraLadder` (with the Dehn Canon in `DehnCanon/`: seventeen modules
of DICTO's dehn-canon-lean, unchanged), statements in `Challenge.lean`, proofs in `Solution.lean` (namespace
`DictoCubeC60`; the 109 compared theorem names are in `comparator.json`). `Axioms.lean` prints the axioms of 280
library theorems (270 of this entry, 10 copied unchanged from Goldberg Revisited II in `DehnPeriodic.lean`),
`SolutionAxioms.lean` those of the 109 statements: all depend only on propext, Classical.choice and Quot.sound.
No `sorry` outside `Challenge.lean`. `HeptahedraLadder/Halves.lean` carries over the module of the same name from DICTO's #126 entry (same definitions and proofs; namespace `DictoHeptahedra`).

F = formalised by compared statements (`DictoCubeC60`, among the 109); L = proved in the library `HeptahedraLadder`
in the build, not among the compared statements; H = by hand (or by the exact scripts named in the paper), not
formalised. Library names written beside compared statements are steps of their proofs. The paper numbers the
diagonals d₁, …, d₄; Lean writes `d 0`, …, `d 3`.

| Paper claim | Lean (library name; `DictoCubeC60` statement) | |
|---|---|---|
| Prop. 1(a): TO is the union of the eight `s·Q`, disjoint interiors | `TO_eq_iUnion`, `sQ_interior_disjoint` | F |
| Prop. 1(a): corner, face and edge counts of TO | | H |
| Prop. 1(b): TO is the Voronoi cell of B | `TO_eq_voronoi` | F |
| Prop. 1(c): one corner in 2ℤ³, one in 2ℤ³ + (1,1,1), opposite | `cube_corners` | F |
| Prop. 1(c): the cut cube is its two halves, disjoint interiors | `cubeZ_eq_halves`, `halves_interior_disjoint` | F |
| Prop. 1(c): `TO_p` is the union of the eight halves holding `p`; the `TO_p`, `p ∈ B`, cover space with disjoint interiors | `TOat_eq_iUnion`, `TOat_cover`, `TOat_interior_disjoint` | F |
| Prop. 1(d): the six permutations are symmetries of Q; Q is achiral; all eight halves of a cube are directly congruent to Q | `perm_Q`, `Q_achiral`, `half_directly_congruent` | F |
| Prop. 1(d): the six permutations are all the symmetries of Q (C3v): every isometry `x ↦ A x + t` mapping Q onto Q is a coordinate permutation | `symm_Q_eq_perm`, `card_symm_Q` | F |
| Prop. 2: the free-diagonal tilings are by directly congruent copies of Q | `half_directly_congruent` (every half `halfZ m p`), `cubeZ_eq_halves`, `halves_interior_disjoint`; that the tile `F2F.piece k d b` of a free-diagonal tiling is the half `halfZ k p` at an end `p` of its diagonal: `F2F.piece_true_eq_halfZ`, `F2F.piece_false_eq_halfZ` | F, L |
| Prop. 2: 4 choices per cube, uncountably many, also up to congruence (no countable set of tilings holds a congruent copy of every tiling; congruence = an isometry carrying the tiles onto the tiles) | `F2F.four_choices`, `F2F.tilings_uncountable`, `F2F.uncountable_up_to_congruence` | F |
| Theorem 1: exactly four free-diagonal tilings are face-to-face (a face = an exposed face, possibly empty) | `F2F.theorem1_ncard`, `F2F.theorem1_eq` | F |
| Prop. 3: the boxes are unions of eight halves of the TO tiling, images of the box at 0 under translations by 2ℤ³ and (1,1,1), cover space with disjoint interiors (for all boxes, not only the 45 checked by the script); a TO cluster forces the eight cubes round its centre to be cut through it | `box_eq_iUnion`, `box_halves_TO`, `box_eq_image`, `boxShift_eq`, `box_cover`, `box_interior_disjoint`, `F2F.TO_cluster_forces` | F |
| Prop. 3: the boxes are no TO | the box at 0 is no `p + TO`: `box_ne_TOat`; every box is its translate by a point of ℤ³ (`box_eq_image`), so none is: by hand | F, H |
| Corollary 1: `[−1,1]³` is the union of the sixteen halves, disjoint interiors | `grandCube_eq_iUnion`, `grand_interior_disjoint` | F |
| Corollary 1: inner halves `s·Q`, outer halves `s − s·Q`, each in `s + TO`, `s ∈ B` | `inner_eq_sQ`, `TO_eq_iUnion_inner`, `outer_eq`, `vS_mem_B`, `outer_subset_TOat` | F |
| Corollary 1: volumes: half 1/2, TO 4, box 4, `[−1,1]³` 8 = 16 × 1/2, each outer half one eighth of its TO | `volume_Q`, `volume_halfZ`, `volume_TO`, `volume_TOat`, `volume_box`, `volume_grandCube`, `volume_grand_sum`, `outer_one_eighth` | F |
| Corollary 1: `[−1,1]² × [−1,0]` is a box of Prop. 3 | `box_lower` | F |
| Corollary 1: `[−1,1]² × [0,1]` is the image of a box of Prop. 3 under the tiling symmetry `x ↦ (x₀ − 1, x₁ − 1, 1 − x₂)`, a box of another grouping | it is none of the boxes of Prop. 3 (`box_ne_upper`); it is the image of the box `[0,2]² × [0,1]` (`box 0 0 0`) under that symmetry: by hand | L, H |
| Theorem 2: ℤ³ ⊃ B ⊃ F, each of index 4; ℤ³/B ≅ (ℤ/2)², B/F ≅ ℤ/4; B = 4F*, F = 4B* | `index_B`, `index_F`, `relIndex_F_B`, `quotB_nonempty`, `quotF_nonempty` (from the library maps `quotB`, `quotF`), `quotients_not_iso`, `B_eq_four_dual_F`, `F_eq_four_dual_B` | F |
| Theorem 2: the O part (cube, TO) | Prop. 1 above | F |
| Theorem 2: the T part: two pieces make R4 (the second the point reflection of the first), its edges a basis of B, its B-translates cover space with disjoint interiors; the eight halves make RD with disjoint interiors; RD is the Voronoi cell of F | `R4_eq_union`, `R4_half2_eq_refl`, `d_basis_B`, `R4_cover`, `R4_interior_disjoint`, `RD_eq_iUnion`, `tHalf_interior_disjoint`, `RD_eq_voronoi` | F |
| Theorem 2: face counts of TO and RD | | H |
| Theorem 2 (proof): T piece volume 2, vol R4 = 4 = [ℤ³ : B], vol RD = 16 = 8 × 2 | `volume_tHalf`, `volume_R4`, `volume_RD` | F |
| Prop. 4(a): no affine map takes the O grouping to the T grouping; the Bain map | no additive map `L` with `L(y) = d 0` for some integer `y` and `L(B) ⊆ F`: `no_ladder_map`; `bain_B_onto_F`, `bain_Z3_not_B`. An affine map `x ↦ L x + t` carrying ℤ³ onto B and B onto F has `t ∈ F` and so meets both hypotheses: by hand | F, H |
| Prop. 4(b): the RD tiling by T pieces is not a regrouping of the pair-hull tiling: wherever it is placed, some of its pieces are not pieces of the pair-hull tiling | `rd_not_regrouping`; that the pieces `c + f + tHalf i b`, `f ∈ F`, tile space is not stated | F, H |
| Prop. 4(c): B* = F/4, and ℤ³ is no multiple of B* | `Bstar_eq`, `Z3_ne_smul_Bstar` | F |
| Prop. 5, zonotope route: no fourth vector for C, I, D (a triple congruent to the parallelepiped = an orthogonal map carries it, edge for edge, to ± its edges in some order); control: T has one | `no_fourth_C`, `no_fourth_I`, `no_fourth_D`, `fourth_T` | F |
| Prop. 5, corner route: the C, I, D bodies (24, 20, 60 pieces round the kept corner, built in the paper's coordinates) are pitted (a point of the convex hull, the midpoint of two points of the body, is in no piece), hence not convex and no Voronoi cell (for every set of sites) | `bodyD_pitted`, `bodyD_not_convex`, `bodyD_ne_voronoi`, and the same for `bodyI_…`, `bodyC_…`; certificates `BodyDataC/I/D.mid_ok` | F |
| Prop. 5: other groupings of eight for C, I, D | not searched (open in the paper) | — |
| Prop. 6: the D parallelepiped from golden edges | | H |
| Prop. 7: the hulls of the D, I, C bodies, their faces, corners, pits and volumes; D and I hulls not polar duals | | H |
| Prop. 8: no golden half builds the D body | | H |
| Theorem 3 (tiles closed; a D piece = a placed copy of a body piece, mirror images allowed; the conclusion holds as soon as one tile is a copy) | `theorem3_D`, `theorem3_I`, `theorem3_C`; generic `no_twoGroupings` (L) | F |
| Theorem 3, proof (i): the partner is the point reflection (for every affine image of Q; each corner-route piece is one) | `half_lemma_affine`; `Q5.piece_eq_image`, `half_lemma_Q`, `Q_eq_facets`, `facet_grad` (L) | F, L |
| Theorem 3, proof (ii): cluster corners closed under adding each t, one orientation (an isometry between pieces fixes the kept corner and permutes the body) | `shift`, `Kind.iso_piece`; certificates `BodyDataC/I/D.K_ok` (L; steps of `theorem3_*`) | L |
| Theorem 3, proof (iii): rank 6 for D and I; a subgroup of ℝ³ (any, spanning or not) with four ℤ-independent elements is not discrete; for C two translations differ by (0, 1/2, 1/2) in the frame of a piece, so two corner tiles overlap (in place of the density count) | `card_le_three_of_discrete`; `rank6_D`, `rank6_I`, `exists_small_of_four`, `small_D`, `small_I`, `dC_val` (L; steps of `theorem3_*`) | F, L |
| Theorem 4: twenty directly congruent C60 Heptahedra fill the truncated icosahedron (the solid cut out by its 32 face planes) | `C60Cover.TI_eq_iUnion`, `C60Cover.interior_disjoint`, `C60Cover.directly_congruent` | F |
| Theorem 4: the piece has 7 faces and 10 corners; its volume; its three mirrors; the description from the Cleo-Icos | | H |
| Theorem 5: θ₁ = α + β, θ₂ = 2π − α − 2β; Dehn invariant of the edge list `(3/2) a ⊗ α`, not zero | `Dehn.theta1_eq`, `Dehn.theta2_eq`, `Dehn.dehn_c60Heptahedron`, `Dehn.dehn_c60Heptahedron_ne_zero` (the list is given as data) | F |
| Theorem 5: the edge list is that of the solid; the solid is the piece of Theorem 4 | `FlatEdges.dehnSet_c60`, `FlatEdges.c60Set_eq_c60Heptahedron` (used in the proof of the compared theorem below, which is stated for the piece itself) | L |
| Theorem 5: no lattice-periodic tiling by congruent copies (any size, mirror images allowed) | `Tiling.c60Heptahedron_no_periodicTiling` | F |
| Theorem 5: no tiling of any kind | Debrunner [De80] (scope of a formalisation: `DEBRUNNER-SCOPE.md`) | H |
| Theorem 6: Dehn invariants of the flat T, C (1/3 and 1 − √2/2) and D (1/3 and (5 − √5)/10) pieces, not zero | `Dehn.dehn_flatT`, `Dehn.dehn_flatC`, `Dehn.dehn_flatCDeep`, `Dehn.dehn_flatD`, `Dehn.dehn_flatDDeep`, `Dehn.theta2_not_ratPi` and the `_ne_zero` forms (the lists are given as data) | F |
| Theorem 6: the flat I piece is the C60 Heptahedron | Theorem 5 above | F, L |
| Theorem 6: the edge lists are those of the solids | `FlatEdges.dehnSet_fT`, `dehnSet_fC`, `dehnSet_fC2`, `dehnSet_fD`, `dehnSet_fD2` (used in the proofs of the compared theorems below, which are stated for the solids) | L |
| Theorem 6: no lattice-periodic tiling (T, C, D at both depths) | `Tiling.flatT_…`, `flatC_…`, `flatCDeep_…`, `flatD_…`, `flatDDeep_no_periodicTiling` | F |
| Theorem 6: no tiling of any kind; the flat O piece fills space and is the O piece | Debrunner [De80]; Prop. 1 | H |
| Every n-piece flat dissection of the truncated solid | | H |

The step from "Dehn invariant not zero" to "no lattice-periodic tiling" is the theorem `periodicTiling_dehnSet` of
the Goldberg Revisited II entry (DICTO), copied unchanged into `HeptahedraLadder/DehnPeriodic.lean`. The edge
certificates of the six solids were generated in exact arithmetic over ℚ(√5) and ℚ(√2) by `gen/gen_flat.py` and
are all checked by Lean (Dehn Canon, `IsEdgeData.dehnSet_eq`). The certificates of Prop. 5 (corner route) and Theorem 3 (the
three bodies over ℚ(√5): corners, faces, centre tetrahedra, a non-membership witness per piece, the chamber
reflections with words reaching every piece, the frame symmetries, the partner translations and the rank-6 inverse
matrices) were generated by `gen/gen_t3.py` and are all checked by Lean (`decide +kernel`, kernel reduction, no
new axioms; modules `BodyDataC`, `BodyDataI`, `BodyDataD`).

Negative controls (`HeptahedraLadder/Controls.lean`, built with the library; each must fail and does):
`control_reflection_not_symm_Q` (the point reflection of the unit cube is no symmetry of Q),
`control_volume_Q_ne_one`, `control_not_one_quarter` (an outer half is not a quarter of its TO),
`control_T_norms_equal` and `control_T_not_excluded` (the norm test of Prop. 5 cannot exclude T, which has a fourth
vector), `control_box_shift_not_box` (the box at 0 moved by (1,1,0) ∉ B is no box), `control_R4_halves_in_hull`
(R4's own halves pass the regrouping test of Prop. 4(b)); and two `fail_if_success` blocks: the norm test fails to
separate the edges of T and of I. Third pass: `control_chk7_rejects_body_point_D`, `control_chk7_rejects_body_point_C`
(the non-membership check rejects a point of the body, so it is not vacuous; also a `fail_if_success` block for C),
`control_TO_convex` (the O body is convex: pitting separates C, I, D from O), `control_half_lemma_hypotheses`
(the hypotheses of Lemma (i) are met by Q and its point reflection, so the lemma is not vacuous).
