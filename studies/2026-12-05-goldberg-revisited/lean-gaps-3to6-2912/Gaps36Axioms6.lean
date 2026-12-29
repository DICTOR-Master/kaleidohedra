import Gaps36Cell14a
import Gaps36Cell14b
import Gaps36Cell12a
import Gaps36Cell12b
open GoldbergRevisited
#print axioms M14a.cell_eq_C13
#print axioms M14a.cell_dirichlet
#print axioms M14a.cell_faces
#print axioms M14b.cell_eq_C13
#print axioms M14b.cell_dirichlet
#print axioms M14b.cell_faces
#print axioms M12a.cell_eq_C13
#print axioms M12a.cell_dirichlet
#print axioms M12a.cell_faces
#print axioms M12b.cell_eq_C13
#print axioms M12b.cell_dirichlet
#print axioms M12b.cell_faces
/-- the candidate for 14-VIII at `a = 1/4`, `h² = 1/20`: its true-coordinate region fills space -/
example {h : ℝ} (h0 : 0 < h) : FillsSpace (cell13 (1/4) h) := cell13_fillsSpace (by norm_num) (by norm_num) h0
