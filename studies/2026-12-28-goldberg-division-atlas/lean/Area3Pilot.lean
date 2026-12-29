import GoldbergRevisited.P4Cell16
/-!
# Area 3 pilot (29 Dec 2026): one connection of the concordance as an instance of `fillsSpace_half`
13-V of Goldberg 1979 = the half of 16-I by the plane through the x-axis with normal (0, 1, -2) (build13v.py: this half has
Goldberg's row). Parent theorem `cell16_fillsSpace`, symmetry the half-turn `c16HX` about the x-axis. With Claude (Anthropic).
-/
namespace GoldbergRevisited
open Set

/-- the half of 16-I that build13v.py identifies with Goldberg's 13-V -/
def pilot13V : Set Space := cell16 ∩ {z | inner ℝ (!₂[0, 1, -2] : Space) z ≤ 0}

theorem pilot13V_fillsSpace : FillsSpace pilot13V := by
  refine fillsSpace_half cell16_fillsSpace isCompact_cell16 convex_cell16 c16HX
    (image_eq_of_invol c16HX_c16HX c16HX_cell16) c16HX_c16HX (ne_zero_of_coord 1 (by simp)) 0 ?_
  intro z; rw [c16HX_apply]; simp [inner3]; ring

#print axioms pilot13V_fillsSpace
end GoldbergRevisited
