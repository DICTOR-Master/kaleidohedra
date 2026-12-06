import GoldbergRevisited.PentaControls

open GoldbergRevisited

/-! Negative control, expected to FAIL: the 5-IX proof used outside Goldberg's range (`a = 3`: the cut misses the
base, the heights `(2 - a, a, 0)` are not between `0` and `(2, 2, 0)`). -/
example : FillsSpace (goldberg5IX 3) := g5IX_fillsSpace 3 (by norm_num) (by norm_num)
