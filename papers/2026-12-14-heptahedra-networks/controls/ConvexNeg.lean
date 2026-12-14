import DictoHeptahedra.Walls
open DictoHeptahedra.Walls DictoHeptahedra.Tied
set_option maxHeartbeats 4000000 in
/-- control: at s = 3 the parent is not convex; the same proof must fail -/
example : ∀ t ∈ cubeTris, ∀ q : Fin 14,
    det3 (cubeS 3 t.2.1 - cubeS 3 t.1) (cubeS 3 t.2.2 - cubeS 3 t.1) (cubeS 3 q - cubeS 3 t.1) ≤ 0 := by
  intro t ht q
  simp only [cubeTris, List.mem_cons, List.not_mem_nil, or_false] at ht
  rcases ht with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;>
    fin_cases q <;> simp [cubeS, det3] <;> nlinarith
