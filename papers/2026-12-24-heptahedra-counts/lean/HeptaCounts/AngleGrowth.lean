import Solution
import HeptaCounts.Growth

/-!
# Corollary 2 for the direction counts themselves

The entry proves `angleCount s n = ...Formula n` (`octahedron_formula`, `cube_formula`, `tetrahedron_formula`,
`icosahedron_formula`); the formulas there and in `HeptaCounts.Growth` are the same definitions word for word.
So the growth constants hold for `angleCount`, the number of directions round the axis of whole shell `n`.
With Claude (Anthropic).
-/

open Filter Topology

namespace HeptaCounts.AngleGrowth
open HeptaShells

theorem octahedron_angle_growth : Tendsto (fun n : ℕ => (angleCount octahedron n : ℝ) / (n : ℝ) ^ 2)
    atTop (𝓝 (36 / Real.pi ^ 2)) := by
  have h : ∀ n, angleCount octahedron n = HeptaCounts.Growth.octahedronFormula n := fun n => by
    rw [octahedron_formula]; rfl
  simpa only [h] using HeptaCounts.Growth.octahedron_growth

theorem cube_angle_growth : Tendsto (fun n : ℕ => (angleCount cube n : ℝ) / (n : ℝ) ^ 2)
    atTop (𝓝 (144 / Real.pi ^ 2)) := by
  have h : ∀ n, angleCount cube n = HeptaCounts.Growth.cubeFormula n := fun n => by
    rw [cube_formula]; rfl
  simpa only [h] using HeptaCounts.Growth.cube_growth

theorem icosahedron_angle_growth : Tendsto (fun n : ℕ => (angleCount icosahedron n : ℝ) / (n : ℝ) ^ 2)
    atTop (𝓝 (45 + 90 / Real.pi ^ 2)) := by
  have h : ∀ n, angleCount icosahedron n = HeptaCounts.Growth.icosahedronFormula n := fun n => by
    rw [icosahedron_formula]; rfl
  simpa only [h] using HeptaCounts.Growth.icosahedron_growth

lemma tet (n : ℕ) : angleCount tetrahedron n = HeptaCounts.Growth.tetrahedronFormula n := by
  rw [tetrahedron_formula]; rfl

theorem tetrahedron_angle_growth :
    Tendsto (fun t : ℕ => (angleCount tetrahedron (3 * t + 0) : ℝ) / ((3 * t + 0 : ℕ) : ℝ) ^ 2) atTop
      (𝓝 (261 / (8 * Real.pi ^ 2))) ∧
    Tendsto (fun t : ℕ => (angleCount tetrahedron (3 * t + 1) : ℝ) / ((3 * t + 1 : ℕ) : ℝ) ^ 2) atTop
      (𝓝 (261 / (8 * Real.pi ^ 2))) ∧
    Tendsto (fun t : ℕ => (angleCount tetrahedron (3 * t + 2) : ℝ) / ((3 * t + 2 : ℕ) : ℝ) ^ 2) atTop
      (𝓝 (135 / (4 * Real.pi ^ 2))) ∧
    ¬ ∃ L : ℝ, Tendsto (fun n : ℕ => (angleCount tetrahedron n : ℝ) / (n : ℝ) ^ 2) atTop (𝓝 L) := by
  simp only [tet]
  exact ⟨HeptaCounts.Growth.tetrahedron_growth_mod0, HeptaCounts.Growth.tetrahedron_growth_mod1,
    HeptaCounts.Growth.tetrahedron_growth_mod2, HeptaCounts.Growth.tetrahedron_no_limit⟩

end HeptaCounts.AngleGrowth

#print axioms HeptaCounts.AngleGrowth.octahedron_angle_growth
#print axioms HeptaCounts.AngleGrowth.cube_angle_growth
#print axioms HeptaCounts.AngleGrowth.icosahedron_angle_growth
#print axioms HeptaCounts.AngleGrowth.tetrahedron_angle_growth
