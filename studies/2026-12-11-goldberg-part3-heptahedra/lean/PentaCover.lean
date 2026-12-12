module

public import GoldbergRevisited.PentaChart

@[expose] public section

/-!
# Balls round every point of a convex pentagon from corner and side charts

`penta_chart`: for a convex pentagon (`ConvexPos5`) whose hull lies in `U`, if `U` holds a ball round each corner and
round each inner point of each side, it holds a ball round every point of the pentagon (inside, `int_chart`). This is
the chart step of an edge-to-edge tiling by convex pentagons: corners and sides are supplied by the tiling, the rest is
general. With Claude (Anthropic).
-/

namespace GoldbergRevisited

open Set

/-- the ball property of `U` at `y` -/
def BallIn (U : Set (ℝ × ℝ)) (y : ℝ × ℝ) : Prop := ∃ ε > 0, ∀ y' : ℝ × ℝ, ‖y' - y‖ < ε → y' ∈ U

theorem BallIn.of_eq {U : Set (ℝ × ℝ)} {y z : ℝ × ℝ} (h : z = y) (hz : BallIn U z) : BallIn U y := h ▸ hz

/-- a point of a closed segment from the charts at its ends and inside it -/
theorem seg_ball {U : Set (ℝ × ℝ)} {V W : ℝ × ℝ} (cV : BallIn U V) (cW : BallIn U W)
    (d : ∀ t : ℝ, 0 < t → t < 1 → BallIn U (V + t • (W - V))) {u v : ℝ} (hu : 0 ≤ u) (hv : 0 ≤ v) (huv : u + v = 1) :
    BallIn U (u • V + v • W) := by
  rcases hv.lt_or_eq with hv' | hv'
  · rcases hu.lt_or_eq with hu' | hu'
    · refine (d v hv' (by linarith)).of_eq ?_
      have : u = 1 - v := by linarith
      subst this; module
    · subst hu'
      have : v = 1 := by linarith
      subst this; exact cW.of_eq (by module)
  · subst hv'
    have : u = 1 := by linarith
    subst this; exact cV.of_eq (by module)

/-- **charts at the corners and sides give charts at every point** of a convex pentagon -/
theorem penta_chart {U P : Set (ℝ × ℝ)} {V0 V1 V2 V3 V4 : ℝ × ℝ} (hc : ConvexPos5 V0 V1 V2 V3 V4) (hPU : P ⊆ U)
    (cP : Convex ℝ P) (p0 : V0 ∈ P) (p1 : V1 ∈ P) (p2 : V2 ∈ P) (p3 : V3 ∈ P) (p4 : V4 ∈ P)
    (c0 : BallIn U V0) (c1 : BallIn U V1) (c2 : BallIn U V2) (c3 : BallIn U V3) (c4 : BallIn U V4)
    (d0 : ∀ t : ℝ, 0 < t → t < 1 → BallIn U (V0 + t • (V1 - V0)))
    (d1 : ∀ t : ℝ, 0 < t → t < 1 → BallIn U (V1 + t • (V2 - V1)))
    (d2 : ∀ t : ℝ, 0 < t → t < 1 → BallIn U (V2 + t • (V3 - V2)))
    (d3 : ∀ t : ℝ, 0 < t → t < 1 → BallIn U (V3 + t • (V4 - V3)))
    (d4 : ∀ t : ℝ, 0 < t → t < 1 → BallIn U (V4 + t • (V0 - V4)))
    {y : ℝ × ℝ} (hy : y ∈ convexHull ℝ ({V0, V1, V2, V3, V4} : Set (ℝ × ℝ))) : BallIn U y := by
  obtain ⟨w0, w1, w2, w3, w4, h0, h1, h2, h3, h4, hs, rfl⟩ := hull5_weights hy
  have hyP : w0 • V0 + w1 • V1 + w2 • V2 + w3 • V3 + w4 • V4 ∈ P := by
    have hsub : convexHull ℝ ({V0, V1, V2, V3, V4} : Set (ℝ × ℝ)) ⊆ P := by
      apply convexHull_min _ cP
      intro v hv
      simp only [mem_insert_iff, mem_singleton_iff] at hv
      rcases hv with rfl | rfl | rfl | rfl | rfl <;> assumption
    exact hsub hy
  by_cases k0 : w2 = 0 ∧ w3 = 0 ∧ w4 = 0
  · obtain ⟨rfl, rfl, rfl⟩ := k0
    exact (seg_ball c0 c1 d0 h0 h1 (by linarith)).of_eq (by module)
  by_cases k1 : w3 = 0 ∧ w4 = 0 ∧ w0 = 0
  · obtain ⟨rfl, rfl, rfl⟩ := k1
    exact (seg_ball c1 c2 d1 h1 h2 (by linarith)).of_eq (by module)
  by_cases k2 : w4 = 0 ∧ w0 = 0 ∧ w1 = 0
  · obtain ⟨rfl, rfl, rfl⟩ := k2
    exact (seg_ball c2 c3 d2 h2 h3 (by linarith)).of_eq (by module)
  by_cases k3 : w0 = 0 ∧ w1 = 0 ∧ w2 = 0
  · obtain ⟨rfl, rfl, rfl⟩ := k3
    exact (seg_ball c3 c4 d3 h3 h4 (by linarith)).of_eq (by module)
  by_cases k4 : w1 = 0 ∧ w2 = 0 ∧ w3 = 0
  · obtain ⟨rfl, rfl, rfl⟩ := k4
    exact (seg_ball c4 c0 d4 h4 h0 (by linarith)).of_eq (by module)
  have pos3 : ∀ a b c : ℝ, 0 ≤ a → 0 ≤ b → 0 ≤ c → ¬ (a = 0 ∧ b = 0 ∧ c = 0) → 0 < a ∨ 0 < b ∨ 0 < c := by
    intro a b c ha hb hc' h
    by_contra hn
    push Not at hn
    exact h ⟨le_antisymm hn.1 ha, le_antisymm hn.2.1 hb, le_antisymm hn.2.2 hc'⟩
  exact int_chart hc hPU cP p0 p1 p2 p3 p4 h0 h1 h2 h3 h4 hs hyP (pos3 _ _ _ h2 h3 h4 k0) (pos3 _ _ _ h3 h4 h0 k1)
    (pos3 _ _ _ h4 h0 h1 k2) (pos3 _ _ _ h0 h1 h2 k3) (pos3 _ _ _ h1 h2 h3 k4)

/-- four cones turning positively cover every direction (`cones4_cover`, indexed) -/
theorem dir4 {D0 D1 D2 D3 : ℝ × ℝ} (h01 : 0 < cr2 D0 D1) (h12 : 0 < cr2 D1 D2) (h23 : 0 < cr2 D2 D3)
    (h30 : 0 < cr2 D3 D0) (d : ℝ × ℝ) :
    ∃ j : Fin 4, 0 ≤ cr2 (![D0, D1, D2, D3] j) d ∧ 0 ≤ cr2 d (![D0, D1, D2, D3] (j + 1)) := by
  rcases cones4_cover h01 h12 h23 h30 d with h | h | h | h
  exacts [⟨0, h⟩, ⟨1, h⟩, ⟨2, h⟩, ⟨3, h⟩]

end GoldbergRevisited
