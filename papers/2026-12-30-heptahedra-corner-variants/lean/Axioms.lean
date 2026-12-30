import CornerVariants.Coning
import CornerVariants.Fan
import CornerVariants.Growth
import CornerVariants.Corollary2
import CornerVariants.Counts
import CornerVariants.Shared
import CornerVariants.TetraCorner

-- #print axioms for every theorem and lemma of the new modules, and for #126's lemmas used (vendored).
#print axioms CornerVariants.map_cpt
#print axioms CornerVariants.sum_smul_sub
#print axioms CornerVariants.tet_subset_poly
#print axioms CornerVariants.coning_cover
#print axioms CornerVariants.coning_eq_union
#print axioms CornerVariants.cone_face_eq
#print axioms CornerVariants.cone_face_lt
#print axioms CornerVariants.coning_disjoint
#print axioms CornerVariants.cone_indep
#print axioms CornerVariants.mem_face_poly
#print axioms CornerVariants.tet2_simplex3
#print axioms CornerVariants.relint3_scone
#print axioms CornerVariants.fan_cover
#print axioms CornerVariants.fan_disjoint
#print axioms CornerVariants.pt_latv_cpt
#print axioms CornerVariants.piece_open_scone
#print axioms CornerVariants.growth_disjoint
#print axioms CornerVariants.pieceOpen_nonempty
#print axioms CornerVariants.corner_case
#print axioms CornerVariants.window_cover_closed
#print axioms CornerVariants.growth_cover
#print axioms CornerVariants.not_on_two_faces
#print axioms CornerVariants.corollary2
#print axioms CornerVariants.mem_layer
#print axioms CornerVariants.sum_antidiag
#print axioms CornerVariants.card_layer2
#print axioms CornerVariants.card_layer
#print axioms CornerVariants.card_layer_add
#print axioms CornerVariants.card_tlayer
#print axioms CornerVariants.mem_tlayer
#print axioms CornerVariants.mem_shellSet
#print axioms CornerVariants.card_shellSet
#print axioms CornerVariants.mem_buildSet
#print axioms CornerVariants.sum_squares
#print axioms CornerVariants.card_buildSet
#print axioms CornerVariants.card_build3
#print axioms CornerVariants.card_build1
#print axioms CornerVariants.card_body
#print axioms CornerVariants.cone_table
#print axioms CornerVariants.shell_table
#print axioms CornerVariants.build3_table
#print axioms CornerVariants.cutTet_map
#print axioms CornerVariants.cutTet_swap12
#print axioms CornerVariants.cutTet_swap23
#print axioms CornerVariants.g_isometry
#print axioms CornerVariants.g_apex
#print axioms CornerVariants.g_corner1
#print axioms CornerVariants.g_corner2
#print axioms CornerVariants.g_corner3
#print axioms CornerVariants.octa_cone_regular
#print axioms CornerVariants.octa_face_centre
#print axioms CornerVariants.tetra_regular
#print axioms CornerVariants.prop6
#print axioms CornerVariants.tL_apply
#print axioms CornerVariants.mem_tpoly
#print axioms CornerVariants.tetra_corner
#print axioms DictoHeptahedra.par_eq_union
#print axioms DictoHeptahedra.half2_eq_refl
#print axioms DictoHeptahedra.halves_disjoint
#print axioms DictoHeptahedra.disjoint11
#print axioms DictoHeptahedra.disjoint12
#print axioms DictoHeptahedra.disjoint22
#print axioms DictoHeptahedra.half1_shift_cone
#print axioms DictoHeptahedra.half2_shift_cone
#print axioms DictoHeptahedra.window_cover
