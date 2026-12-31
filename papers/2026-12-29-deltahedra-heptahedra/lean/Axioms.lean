import DeltahedraHeptahedra.Assembly
import DeltahedraHeptahedra.PieceDehn
import DeltahedraHeptahedra.Bipyramid
import DeltahedraHeptahedra.J51
import DeltahedraHeptahedra.J51Hull
import DeltahedraHeptahedra.Plain
import DeltahedraHeptahedra.J13
import DeltahedraHeptahedra.Marks
import DehnTable.Heptahedra
-- (a) counts
#print axioms DeltaHepta.shell_pieces_count
#print axioms DeltaHepta.filled_pieces_count
#print axioms DeltaHepta.filled_corners_count
#print axioms DeltaHepta.shell_corners_count
#print axioms DeltaHepta.shell0_corners_count
#print axioms HeptaPyr.corners_formula
#print axioms DeltaHepta.card_wall1
#print axioms DeltaHepta.card_wall2
#print axioms DeltaHepta.card_wall3
#print axioms DeltaHepta.card_ray1
#print axioms DeltaHepta.card_ray2
#print axioms DeltaHepta.card_ray3
#print axioms DeltaHepta.card_shellCorners
#print axioms DeltaHepta.card_wallS1
#print axioms DeltaHepta.card_wallS2
#print axioms DeltaHepta.card_wallS3
#print axioms DeltaHepta.card_rayS1
#print axioms DeltaHepta.card_rayS2
#print axioms DeltaHepta.card_rayS3
-- (b) inclusion-exclusion
#print axioms DeltaHepta.sum_card_eq_sum_mult
#print axioms DeltaHepta.incl_excl
#print axioms DeltaHepta.corners_of_counts
#print axioms DeltaHepta.filled_corners_assembly
#print axioms DeltaHepta.shell_corners_assembly
#print axioms DeltaHepta.shell0_corners_assembly
-- (c) the piece
#print axioms DeltaHepta.piece_dehn_zero
#print axioms DeltaHepta.equal_cut_dehn
#print axioms DeltaHepta.equal_cut_zero_iff
#print axioms DehnTable.dehnSet_dicto_heptahedron
-- (d) the solids
#print axioms DeltaHepta.Bipyramid.bip_eq_union
#print axioms DeltaHepta.Bipyramid.dehnSet_bip
#print axioms DeltaHepta.Bipyramid.dehnSet_bip_ne_zero
#print axioms DeltaHepta.Bipyramid.bip_copy_ne_zero
#print axioms DeltaHepta.Bipyramid.tetra_ne_zero
#print axioms DeltaHepta.Bipyramid.oct_ne_zero
#print axioms DeltaHepta.Bipyramid.ico_ne_zero
-- (d) the triaugmented triangular prism J51
#print axioms DeltaHepta.TriPrism.dehnSet_prism
#print axioms DeltaHepta.TriPrism.dehnSet_H
#print axioms DeltaHepta.TriPrism.pyrA_corners
#print axioms DeltaHepta.TriPrism.pyrB_corners
#print axioms DeltaHepta.TriPrism.pyrC_corners
#print axioms DeltaHepta.TriPrism.piece_disj
#print axioms DeltaHepta.TriPrism.dehnLocal_J51
#print axioms DeltaHepta.TriPrism.dehnSet_oct_tetra
#print axioms DeltaHepta.TriPrism.dehnLocal_J51_tetra
#print axioms DeltaHepta.TriPrism.dehnLocal_J51_ne_zero
#print axioms DeltaHepta.TriPrism.dehnLocal_J51_copy
#print axioms DeltaHepta.TriPrism.J51_copy_ne_zero
-- (e) J51 as the convex solid bounded by its 14 face planes
#print axioms DeltaHepta.TriPrism.Qc_other
#print axioms DeltaHepta.TriPrism.mem_J51H
#print axioms DeltaHepta.TriPrism.J51H_sub
#print axioms DeltaHepta.TriPrism.J51_eq_faces
#print axioms DeltaHepta.TriPrism.isPoly_J51
#print axioms DeltaHepta.TriPrism.convex_J51
#print axioms DeltaHepta.TriPrism.dehnSet_J51
#print axioms DeltaHepta.TriPrism.dehnSet_J51_tetra
#print axioms DeltaHepta.TriPrism.dehnSet_J51_ne_zero
#print axioms DeltaHepta.TriPrism.dehnSet_J51_copy_ne_zero
-- (f) the plain forms used by the Palomar entry (Challenge.lean, Solution.lean)
#print axioms DeltaHepta.Plain.J51Set_eq
#print axioms DeltaHepta.Plain.isPoly_J51Set
#print axioms DeltaHepta.Plain.dehnSet_J51Set
#print axioms DeltaHepta.Plain.dehnSet_J51Set_tetra
#print axioms DeltaHepta.Plain.dehnSet_J51Set_ne_zero
#print axioms DeltaHepta.Plain.J51Set_copy_ne_zero
#print axioms DeltaHepta.Plain.bip_eq_union_plain
-- (g) the pentagonal bipyramid J13 (1 Jan 2027)
#print axioms DeltaHepta.J13.j13_isEdgeData
#print axioms DeltaHepta.J13.isPoly_j13
#print axioms DeltaHepta.J13.arccos_girdle
#print axioms DeltaHepta.J13.dehnSet_J13
#print axioms DeltaHepta.J13.dehnSet_J13_table
#print axioms DeltaHepta.J13.wordEps_sub_wordGamma_not_ratPi
#print axioms DeltaHepta.J13.dehnSet_J13_ne_zero
#print axioms DeltaHepta.J13.J13_copy_ne_zero
-- (h) Proposition 4, the markings (ii) and (iii) on the face lists of J84, J51, J17 (1 Jan 2027)
#print axioms DeltaHepta.Marks.j84_no_odd_marking
#print axioms DeltaHepta.Marks.j51_no_odd_marking
#print axioms DeltaHepta.Marks.j17_no_odd_marking
#print axioms DeltaHepta.Marks.j84_no_three_marking
#print axioms DeltaHepta.Marks.j51_no_three_marking
#print axioms DeltaHepta.Marks.j17_no_three_marking
