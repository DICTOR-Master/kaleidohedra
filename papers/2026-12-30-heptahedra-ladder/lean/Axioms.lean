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
