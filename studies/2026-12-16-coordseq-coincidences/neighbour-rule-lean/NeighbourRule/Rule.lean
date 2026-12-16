module

public import Mathlib
public import HaggCount
public import CellContact
public import CellContactLaw
public import StackingGeometry
public import CellTouch
public import NeighbourRule.Basic
public import NeighbourRule.Window
public import NeighbourRule.Local

@[expose] public section

/-!
# The neighbour rule (Theorem 3 of the rule paper)

`neighbour_rule`: in every c/h stacking, from every atom, the cells of two atoms touch exactly along the steps of the network
of `CellContact`. The proof: every point of space is within squared distance `41/4` of an atom (`cover`), so touching is a
statement about the atoms at squared distance at most `41` (`touch_iff`); these are fixed by three Hägg signs (`near_lower`,
`near_upper`); and each of the sixteen local cases is settled by explicit points and explicit linear inequalities
(`local_L`, `local_U`).

`touch_count_all`: with it, the count of `CellTouch.touch_count` holds for every stacking, with no hypothesis.

With Claude (Anthropic).
-/

namespace StackingGeometry

open HaggCount CellContact

/-- **The neighbour rule**, for every stacking: from every atom, the cells touch exactly along the steps of the network. -/
theorem neighbour_rule (e : ℤ → Bool) : NeighbourRule e :=
  rule_of_local local_L local_U e

/-- **The number of atoms within `n` steps from cell to touching cell** of an atom `a0`, in every stacking: the sum, over the
layers reached, of the hexagon counts. -/
theorem touch_count_all (e : ℤ → Bool) {a0 : ℤ × ℤ × ℤ} (ha0 : IsAtom e a0) (n : ℕ) :
    (TouchBall e a0 n).ncard = ∑ t ∈ Lay e a0.1 n,
      ((hexP e a0.1 n t + hexQ e a0.1 n t + 1) * (hexP e a0.1 n t + hexQ e a0.1 n t + 2) / 2 +
        hexP e a0.1 n t * hexQ e a0.1 n t) :=
  touch_count e (neighbour_rule e) ha0 n

end StackingGeometry
