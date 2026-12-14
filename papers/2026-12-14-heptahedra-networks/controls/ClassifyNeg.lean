import DictoHeptahedra.Classify
open DictoHeptahedra.Families
/-- negative control: both pieces of the three cubes 0, e0, e1 (an L, not a box): claiming its union convex through
    the box clause must fail (the box 0..(1,1,0) would need the cube (1,1,0), which the set lacks) -/
def SL : Finset (Bool × (Fin 3 → ℤ)) :=
  {(true, ![0,0,0]), (false, ![0,0,0]), (true, ![1,0,0]), (false, ![1,0,0]), (true, ![0,1,0]), (false, ![0,1,0])}
example : Convex ℝ (K SL) := by
  rw [convex_iff ⟨(true, ![0,0,0]), by decide⟩]
  right
  refine ⟨![0,0,0], ![1,1,0], by decide, fun p => ?_⟩
  obtain ⟨b, n⟩ := p
  simp only [SL, Finset.mem_insert, Finset.mem_singleton]
  constructor
  · rintro (h | h | h | h | h | h) <;> simp_all <;> decide
  · intro h; fin_cases b <;> simp_all <;> omega
