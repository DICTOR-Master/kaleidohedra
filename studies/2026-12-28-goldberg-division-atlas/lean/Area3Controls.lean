import Area3Instances
/-!
# Area 3 (29 Dec 2026): negative controls

The hypotheses of the lemmas are needed where they are used, and they fail where they should:

* `cell16_not_central`: 16-I is not symmetric in its centre (`(2, 2, 2)` is a corner, `(-2, -2, -2)` is outside), so the
  central-half lemma does not apply to 16-I: its halves need a 2-fold axis in the plane (`area3_cell16_axisHalf`).
* `wrongNormal_13V`: for the normal `(1, 1, -2)`, which is not perpendicular to the `x`-axis, the half-turn about the `x`-axis
  does not exchange the two sides of the plane: the swap hypothesis of `fillsSpace_half` fails.
* `wrongPoint_10XVIII`: with the axis `(-1, -1, 1)` replaced by `(-1, -1, 2)` the half-turns no longer permute the four
  points: the hypothesis `hperm` of the orbit-cone lemma fails.

`Area3ControlFail.lean` applies the lemmas in these three cases and must be rejected by Lean. With Claude (Anthropic).
-/
namespace GoldbergRevisited
open Set

set_option maxHeartbeats 1000000 in
/-- **control**: 16-I is not centrally symmetric -/
theorem cell16_not_central : ¬ ∀ z ∈ cell16, -z ∈ cell16 := by
  intro h
  have hin : (!₂[2, 2, 2] : Space) ∈ cell16 := subset_convexHull ℝ _ (by simp [cell16Pts])
  have hsub : cell16 ⊆ {z | -3 ≤ inner ℝ (!₂[1, 1, 1] : Space) z} := by
    refine convexHull_min ?_ (convex_halfSpace_ge (isLinearMap_inner _) (-3))
    intro v hv
    simp only [cell16Pts, mem_insert_iff, mem_singleton_iff] at hv
    rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;>
      simp [inner3] <;> norm_num
  have h2 := hsub (h _ hin)
  simp [inner3] at h2
  norm_num at h2

/-- **control**: the swap hypothesis of `fillsSpace_half` fails for a normal that is not perpendicular to the axis -/
theorem wrongNormal_13V :
    ¬ ∀ z, inner ℝ (!₂[1, 1, -2] : Space) (c16HX z) - 0 = -(inner ℝ (!₂[1, 1, -2] : Space) z - 0) := by
  intro h
  have h1 := h !₂[1, 0, 0]
  rw [c16HX_apply] at h1
  simp [inner3] at h1
  norm_num at h1

/-- the four points of 10-XVIII with the first one moved off the 3-fold axis -/
noncomputable def a3u4bad : Fin 4 → Space := ![!₂[-1, -1, 2], !₂[-1, 1, -1], !₂[1, -1, -1], !₂[1, 1, 1]]

/-- **control**: the half-turn about the `x`-axis does not map the moved point to one of the four -/
theorem wrongPoint_10XVIII : ¬ ∃ m, a3tau4 1 (a3u4bad 0) = a3u4bad m := by
  rintro ⟨m, hm⟩
  have h2 := congrArg (fun z : Space => z 2) hm
  fin_cases m <;> simp [a3tau4, a3u4bad, w22m7_pt] at h2 <;> norm_num at h2

#print axioms cell16_not_central
#print axioms wrongNormal_13V
#print axioms wrongPoint_10XVIII
end GoldbergRevisited
