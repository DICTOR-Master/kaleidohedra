module

public import GoldbergRevisited.P6C13b

@[expose] public section

/-!
# Goldberg's 10-X and 10-XI: every half of 13-I by a plane through its 2-fold axis

The planes containing the 2-fold axis `x + y = 1/2, z = 0` of 13-I (module `P6C13Cut`) are the planes
`a (x + y) + b z = a / 2` with `(a, b) ≠ (0, 0)`: the pencil `x + y + s z = 1/2` of `p6c13_halfAxis` (`a = 1`, `b = s`)
together with the horizontal mirror `z = 0` (`a = 0`). The half-turn `p6c13Ht` about the axis maps 13-I onto itself and
exchanges the two sides of each of these planes, so every such half fills space, since 13-I does (`goldberg13I_fillsSpace`,
module `P6C13b`).

DICTO, with Claude (Anthropic).
-/

namespace GoldbergRevisited

open Set

section P6C13Axis

/-- **every half of 13-I by a plane through its 2-fold axis fills space** (all planes `a (x + y) + b z = a / 2`,
`(a, b) ≠ (0, 0)`) -/
theorem p6c13_halfAxisAll {a b : ℝ} (hn : ¬ (a = 0 ∧ b = 0)) :
    FillsSpace (goldberg13I ∩ {z | inner ℝ (!₂[a, a, b] : Space) z ≤ a / 2}) := by
  have hN : (!₂[a, a, b] : Space) ≠ 0 := by
    by_cases ha : a = 0
    · exact ne_zero_of_coord 2 (by simp; exact fun hb => hn ⟨ha, hb⟩)
    · exact ne_zero_of_coord 0 (by simp; exact ha)
  exact fillsSpace_half goldberg13I_fillsSpace isCompact_goldberg13I convex_goldberg13I p6c13Ht p6c13Ht_image
    p6c13Ht_invol hN (a / 2) (fun z => by rw [p6c13Ht_apply]; simp [inner3]; ring)

end P6C13Axis

end GoldbergRevisited
