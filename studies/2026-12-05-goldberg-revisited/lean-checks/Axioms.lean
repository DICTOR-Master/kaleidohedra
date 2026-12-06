import Solution
import GoldbergRevisited.CubePyramid
import GoldbergRevisited.PentaControls

-- the statements (Challenge/Solution)
#print axioms GoldbergRevisited.cubePyramid_fillsSpace
#print axioms GoldbergRevisited.cubePyramid_tiles_Z3
#print axioms GoldbergRevisited.goldberg5II0_fillsSpace
#print axioms GoldbergRevisited.goldberg5II0_tiles_lattice
#print axioms GoldbergRevisited.goldberg5II0_rhombus120_fillsSpace
#print axioms GoldbergRevisited.trdTrapezoidPyramid_congruent
#print axioms GoldbergRevisited.trdTrapezoidPyramid_fillsSpace
#print axioms GoldbergRevisited.goldberg5III_fillsSpace
#print axioms GoldbergRevisited.goldberg5III_tiles_lattice
#print axioms GoldbergRevisited.goldberg5III_one_zero
#print axioms GoldbergRevisited.goldberg5IV_fillsSpace
#print axioms GoldbergRevisited.goldberg5IV_tiles_lattice
#print axioms GoldbergRevisited.goldberg5V_fillsSpace
#print axioms GoldbergRevisited.goldberg5VI0_fillsSpace
#print axioms GoldbergRevisited.goldberg5VII_fillsSpace
#print axioms GoldbergRevisited.goldberg5I_fillsSpace
#print axioms GoldbergRevisited.goldberg5II1_fillsSpace
#print axioms GoldbergRevisited.goldberg5VI1_fillsSpace
#print axioms GoldbergRevisited.goldberg5VIII1_fillsSpace
#print axioms GoldbergRevisited.goldberg5VIII0_fillsSpace
#print axioms GoldbergRevisited.goldberg5IX_fillsSpace
#print axioms GoldbergRevisited.goldberg5X_fillsSpace
#print axioms GoldbergRevisited.goldberg5XI_fillsSpace
#print axioms GoldbergRevisited.goldberg5XII_fillsSpace
#print axioms GoldbergRevisited.goldberg5XIII1_fillsSpace
#print axioms GoldbergRevisited.goldberg5XIII0_fillsSpace
#print axioms GoldbergRevisited.goldberg5XIV1_fillsSpace
#print axioms GoldbergRevisited.goldberg5XIV0_fillsSpace
-- the framework
#print axioms GoldbergRevisited.Cert.tiles
#print axioms GoldbergRevisited.Cert.fillsSpace
#print axioms GoldbergRevisited.Cert.locFinite
#print axioms GoldbergRevisited.Cert.isConvexBody_piece
#print axioms GoldbergRevisited.Cert.tiles_conj
#print axioms GoldbergRevisited.Cert.tiles_conj_lattice
#print axioms GoldbergRevisited.tiles_map
#print axioms GoldbergRevisited.fillsSpace_image
#print axioms GoldbergRevisited.volume_tet_ge
#print axioms GoldbergRevisited.fillsSpace_of_split
#print axioms GoldbergRevisited.fillsSpace_of_split2
#print axioms GoldbergRevisited.disjoint_interior_of_sides
#print axioms GoldbergRevisited.clip_subset
#print axioms GoldbergRevisited.cross_eq_of
#print axioms GoldbergRevisited.fr_mem_tp
#print axioms GoldbergRevisited.tp_sub
#print axioms GoldbergRevisited.tp_slice
#print axioms GoldbergRevisited.tp_disjoint
#print axioms GoldbergRevisited.image_tp
#print axioms GoldbergRevisited.tp_prism_fillsSpace
#print axioms GoldbergRevisited.tp_split_fillsSpace
#print axioms GoldbergRevisited.tp_stack3_fillsSpace
-- the certificates
#print axioms GoldbergRevisited.pyrCert_check
#print axioms GoldbergRevisited.iiCert_check
#print axioms GoldbergRevisited.iiiCert_check
#print axioms GoldbergRevisited.ivCert_check
#print axioms GoldbergRevisited.g5vCert_check
#print axioms GoldbergRevisited.g5vi0Cert_check
#print axioms GoldbergRevisited.g5viiCert_check
#print axioms GoldbergRevisited.prismCert_check
-- the negative controls
#print axioms GoldbergRevisited.shifted_sep_fails
#print axioms GoldbergRevisited.shifted_check_fails
#print axioms GoldbergRevisited.wide_check_fails
#print axioms GoldbergRevisited.iiPerturbed_fails
#print axioms GoldbergRevisited.iiPerturbed_check_fails
#print axioms GoldbergRevisited.pyrMots_circ_fails
#print axioms GoldbergRevisited.quarterTurn_conj_not_isometry
#print axioms GoldbergRevisited.ivPerturbed_fails
#print axioms GoldbergRevisited.ivPerturbed_check_fails
#print axioms GoldbergRevisited.g5vPerturbed_sep_fails
#print axioms GoldbergRevisited.g5vPerturbed_check_fails
#print axioms GoldbergRevisited.g5vi0Perturbed_sep_fails
#print axioms GoldbergRevisited.g5vi0Perturbed_check_fails
#print axioms GoldbergRevisited.g5viiPerturbed_sep_fails
#print axioms GoldbergRevisited.g5viiPerturbed_check_fails
#print axioms GoldbergRevisited.not_isTiling_of_interior_empty
#print axioms GoldbergRevisited.flatSquare_not_fillsSpace
#print axioms GoldbergRevisited.prismPerturbed_sep_fails
#print axioms GoldbergRevisited.prismPerturbed_check_fails
#print axioms GoldbergRevisited.split_dup_not_tiling
#print axioms GoldbergRevisited.clip_needs_crossings
#print axioms GoldbergRevisited.tp_slice_needs_order
#check @GoldbergRevisited.IsTiling
#check @GoldbergRevisited.Cert.tiles
#check @GoldbergRevisited.goldberg5IV_tiles_lattice
#check @GoldbergRevisited.fillsSpace_of_split
#check @GoldbergRevisited.clip_subset
#check @GoldbergRevisited.tp_slice
