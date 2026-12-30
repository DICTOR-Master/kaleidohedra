import DeltahedraHeptahedra.Assembly
import DeltahedraHeptahedra.PieceDehn
import DeltahedraHeptahedra.Bipyramid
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
