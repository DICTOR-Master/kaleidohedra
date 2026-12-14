import DictoHeptahedra.Lattice
namespace DictoHeptahedra.Shadow
open Real Lift Props Tied Walls
set_option maxHeartbeats 4000000 in
/-- **the three edges of the projected unit cube of every cone**: the signed corners of the face have equal length
(`|e|² = 2 + φ`) and meet pairwise at `cos = 1/√5` (`√5 (e · e') = 2 + φ`), so every face of the parallelepiped is a
golden rhombus and the parallelepiped is the prolate golden rhombohedron -/
theorem golden_rhombohedron_neg : ∀ f ∈ faces, ∀ i j : Fin 3, i ≠ j →
    sc (f.getD i (true, 0)) ⬝ᵥ sc (f.getD i (true, 0)) = 2 + φ ∧
      2 * (sc (f.getD i (true, 0)) ⬝ᵥ sc (f.getD j (true, 0))) = 2 + φ := by
  intro f hf i j hij
  simp only [faces, List.mem_cons, List.not_mem_nil, or_false] at hf
  have hs5 : √5 ^ 2 = 5 := Real.sq_sqrt (by norm_num)
  have h5 := s5
  rcases hf with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> fin_cases i <;> fin_cases j <;> simp at hij <;>
    simp [sc, Lift.v, dotProduct, Fin.sum_univ_three, φ] <;> constructor <;> nlinarith

end DictoHeptahedra.Shadow
