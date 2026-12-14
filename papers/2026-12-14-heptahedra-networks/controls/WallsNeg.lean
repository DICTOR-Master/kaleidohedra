import DictoHeptahedra.Walls
open DictoHeptahedra.Walls
/-- control 1: claim the lattice continues across every wall of the cube (its 12 edges are seams): must fail -/
example : ∀ w ∈ walls cubeTris, Tie (cubeS 1) w := fun w hw =>
  (check_all cubeTris cube5 1 one_ne_zero (cubeS 1)
    (by intro i; fin_cases i <;> funext k <;> fin_cases k <;> simp [cubeS, cube5, ev3, evv, ev])
    (fun _ => true) (by decide +kernel) w hw).1 rfl
/-- control 2: claim every wall of the rhombic dodecahedron is a seam (all continue): must fail -/
example : ∀ w ∈ walls cubeTris, Break (cubeS 2) w := fun w hw =>
  (check_all cubeTris rd5 1 one_ne_zero (cubeS 2)
    (by intro i; fin_cases i <;> funext k <;> fin_cases k <;> simp [cubeS, rd5, ev3, evv, ev])
    (fun _ => false) (by decide +kernel) w hw).2 rfl
