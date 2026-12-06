import GoldbergRevisited.PentaControls

open GoldbergRevisited

/-! Negative control, expected to FAIL: the clipping lemma applied with `K = {0}`, which contains `S = {0}` but not
the crossing point `(1, 0, 0)` of the segment from `0` to `(2, 0, 0)` with the plane `x = 1`. -/
example : convexHull ℝ ({0} ∪ {!₂[2, 0, 0]}) ∩ {z : Space | inner ℝ !₂[1, 0, 0] z ≤ 1} ⊆ {0} :=
  clip_subset (isLinearMap_inner _) (convex_singleton 0)
    (by intro s hs; simp at hs; subst hs; simp)
    (by intro t ht; simp at ht; subst ht; simp [inner3])
    (by intro s hs t ht; simp at hs ht; subst hs; subst ht; simp [cross, inner3])
