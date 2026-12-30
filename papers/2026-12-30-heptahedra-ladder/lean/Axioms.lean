import HeptahedraLadder

/-! Axiom report for every finished theorem of `HeptahedraLadder` (expected: propext, Classical.choice, Quot.sound). -/

open HeptahedraLadder

-- Theorem 2 and Proposition 4(a): the lattice ladder
#print axioms mem_B_iff_even_or_odd
#print axioms mem_B_iff_span
#print axioms F_le_B
#print axioms cosets_B
#print axioms cosets_F
#print axioms index_B
#print axioms index_F
#print axioms relIndex_F_B
#print axioms mem_B_iff_dual
#print axioms mem_F_iff_dual
#print axioms B_eq_four_dual_F
#print axioms F_eq_four_dual_B
#print axioms quotB
#print axioms quotF
#print axioms quotients_not_iso
#print axioms no_ladder_map
#print axioms no_ladder_map_int
#print axioms bain_B_onto_F
#print axioms bain_Z3_not_B
-- Proposition 1
#print axioms TO_eq_iUnion
#print axioms sQ_inter_subset
#print axioms sQ_interior_disjoint
#print axioms sMap_isometry
#print axioms Q_eq_half1
#print axioms cube_eq_Q_union_refl
#print axioms perm_Q
#print axioms TO_eq_voronoi
-- The Dehn invariant of the C60 Heptahedron
#print axioms C60.theta1_eq
#print axioms C60.theta2_eq
#print axioms C60.theta1_from_normals
#print axioms C60.theta2_from_normals
#print axioms C60.dehn_c60Heptahedron
#print axioms C60.dehn_c60Heptahedron_ne_zero
#print axioms C60.dehn_truncatedIcosahedron
-- Theorem 4
#print axioms C60Cover.cone_eq_M
#print axioms C60Cover.TI_eq_iUnion
#print axioms C60Cover.interior_disjoint
#print axioms C60Cover.directly_congruent
-- Theorem 6, flat T and C pieces
#print axioms Flat.rhoT_eq
#print axioms Flat.rhoC_two
#print axioms Flat.dehn_flatT
#print axioms Flat.dehn_flatT_ne_zero
#print axioms Flat.dehn_flatC
#print axioms Flat.dehn_flatC_ne_zero
-- Theorem 1: exactly four free-diagonal tilings are face-to-face
#print axioms F2F.endUp_mem
#print axioms F2F.eq_endUp
#print axioms F2F.endUp_eq_endLow_iff
#print axioms F2F.combF2F_iff
#print axioms F2F.combF2F_ncard
#print axioms F2F.pat_eq_shift
#print axioms F2F.ends_subset_B_iff
#print axioms F2F.ends_subset_shift_B_iff
#print axioms F2F.piece_zero_eq_Q
#print axioms F2F.endpoint_of_faces
#print axioms F2F.neighbour_iff
#print axioms F2F.pat_isFaceToFace
#print axioms F2F.isFaceToFace_iff_combF2F
#print axioms F2F.isFaceToFace_iff
#print axioms F2F.theorem1_ncard
#print axioms F2F.theorem1_eq
-- Proposition 1 (c): the tiling by halves of cubes; (d): chirality (Regroup)
#print axioms cube_corners
#print axioms cubeZ_eq_halves
#print axioms half_eq_image
#print axioms halves_interior_disjoint
#print axioms TOat_eq_iUnion
#print axioms TOat_cover
#print axioms TOat_interior_disjoint
#print axioms Q_achiral
#print axioms congruent_iff_directly
#print axioms half_directly_congruent
#print axioms Q_eq_halfZ
-- Corollary 1: the grand cube (Regroup)
#print axioms vS_mem_B
#print axioms grandCube_eq_iUnion
#print axioms grand_interior_disjoint
#print axioms inner_eq_sQ
#print axioms TO_eq_iUnion_inner
#print axioms outer_eq
#print axioms outer_subset_TOat
-- Theorem 6, flat D piece and the deep flat C and D pieces
#print axioms Flat.rhoD_eq
#print axioms Flat.dodDihedral_eq
#print axioms Flat.dehn_flatD
#print axioms Flat.dehn_flatD_ne_zero
#print axioms Flat.theta2_not_ratPi
#print axioms Flat.dehn_flatCDeep
#print axioms Flat.dehn_flatCDeep_ne_zero
#print axioms Flat.dehn_flatDDeep
#print axioms Flat.dehn_flatDDeep_ne_zero
-- Edge lists read from the solids (Dehn Canon `IsEdgeData.dehnSet_eq`)
#print axioms EdgeTools.theta_eq_zero_of_gram
#print axioms FlatEdges.fT_bounded
#print axioms FlatEdges.isPoly_fT
#print axioms FlatEdges.fT_isEdgeData
#print axioms FlatEdges.dehnSet_fT_list
#print axioms FlatEdges.fC_bounded
#print axioms FlatEdges.isPoly_fC
#print axioms FlatEdges.fC_isEdgeData
#print axioms FlatEdges.dehnSet_fC_list
#print axioms FlatEdges.dehnSet_fT
#print axioms FlatEdges.dehnSet_fC
#print axioms FlatEdges.dehnSet_fT_ne_zero
#print axioms FlatEdges.dehnSet_fC_ne_zero
#print axioms FlatEdges.fD_bounded
#print axioms FlatEdges.isPoly_fD
#print axioms FlatEdges.fD_isEdgeData
#print axioms FlatEdges.dehnSet_fD_list
#print axioms FlatEdges.dehnSet_fD
#print axioms FlatEdges.dehnSet_fD_ne_zero
#print axioms FlatEdges.fC2_bounded
#print axioms FlatEdges.isPoly_fC2
#print axioms FlatEdges.fC2_isEdgeData
#print axioms FlatEdges.dehnSet_fC2_list
#print axioms FlatEdges.fD2_bounded
#print axioms FlatEdges.isPoly_fD2
#print axioms FlatEdges.fD2_isEdgeData
#print axioms FlatEdges.dehnSet_fD2_list
#print axioms FlatEdges.dehnSet_fC2
#print axioms FlatEdges.dehnSet_fD2
#print axioms FlatEdges.dehnSet_fC2_ne_zero
#print axioms FlatEdges.dehnSet_fD2_ne_zero
#print axioms FlatEdges.c60_bounded
#print axioms FlatEdges.isPoly_c60
#print axioms FlatEdges.c60_isEdgeData
#print axioms FlatEdges.dehnSet_c60_list
#print axioms FlatEdges.dehnSet_c60
#print axioms FlatEdges.dehnSet_c60_eq
#print axioms FlatEdges.dehnSet_c60_ne_zero
#print axioms FlatEdges.c60Set_eq_c60Heptahedron
-- No lattice-periodic tiling (Theorems 5 and 6, periodic case)
#print axioms NoTiling.no_periodicTiling_copy
#print axioms NoTiling.c60Heptahedron_no_periodicTiling
#print axioms NoTiling.flatT_no_periodicTiling
#print axioms NoTiling.flatC_no_periodicTiling
#print axioms NoTiling.flatD_no_periodicTiling
#print axioms NoTiling.flatCDeep_no_periodicTiling
#print axioms NoTiling.flatDDeep_no_periodicTiling
-- Vendored from Goldberg Revisited II (DehnPeriodic, unchanged)
#print axioms GoldbergRevisited.volume_plane
#print axioms GoldbergRevisited.interior_eq_empty_of_null
#print axioms GoldbergRevisited.dehn_nsmul_eq_zero
#print axioms GoldbergRevisited.Frame.dehnSet_cell
#print axioms GoldbergRevisited.dehnSet_parts
#print axioms GoldbergRevisited.dehnSet_eq_zero_of_periodic
#print axioms GoldbergRevisited.dehnSet_eq_zero_of_isTiling
#print axioms GoldbergRevisited.dehnSet_eq_zero_of_parts
#print axioms GoldbergRevisited.periodicTiling_dehnSet
#print axioms GoldbergRevisited.no_periodicTiling
