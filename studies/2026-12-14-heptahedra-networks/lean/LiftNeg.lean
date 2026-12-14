import DictoHeptahedra.Lift
open DictoHeptahedra.Seams
-- negative control: at t = 1 (cuboctahedron) the six vectors are dependent (v0 + v1 - v4 + v5 = 0); the same proof must fail
def w : Fin 6 → Fin 3 → ℝ := ![![0, 1, 1], ![0, -1, 1], ![1, 1, 0], ![-1, 1, 0], ![1, 0, 1], ![1, 0, -1]]
theorem wrong (n : Fin 6 → ℤ) (h : ∑ k, (n k : ℝ) • w k = 0) : n = 0 := by
  have h0 := congrFun h 0; have h1 := congrFun h 1; have h2 := congrFun h 2
  simp [Fin.sum_univ_six, w] at h0 h1 h2
  funext k; fin_cases k <;> simp <;> (have : (n 0 : ℝ) = n 0 := rfl) <;> omega
