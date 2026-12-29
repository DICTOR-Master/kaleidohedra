import Gaps36Cell13Id
import Gaps36Cell13Id0
open GoldbergRevisited
#print axioms ratHull_cut
#print axioms goldberg13I_eq_C13
#print axioms goldberg13I_dirichlet
#print axioms M130.goldberg13I0_eq_C13
#print axioms M130.goldberg13I0_dirichlet
/-- the entry's 13-I, in true coordinates, is a member of the family that `cell13_fillsSpace` covers -/
example {h : ℝ} (hh : h ^ 2 = 1/20) (v : Space) : v ∈ goldberg13I ↔ (!₂[v 0, v 1, h * v 2] : Space) ∈ cell13 (1/6) h :=
  goldberg13I_dirichlet hh v
