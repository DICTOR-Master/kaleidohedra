import Area3Controls
/-!
# Area 3 (29 Dec 2026): controls that Lean must REJECT (this file must not compile; three errors expected)
1. 13-V with the wrong normal `(1, 1, -2)`: `area3_cell16_axisHalf` needs `n 0 = 0`.
2. the central-half lemma on 16-I, which is not centrally symmetric (the symmetry proof of the truncated octahedron is offered).
3. the orbit-cone lemma for 10-XVIII with a point moved off its axis (`a3u4bad`): the table `a3pi4` is no longer right.
-/
namespace GoldbergRevisited
open Set

theorem bad_13V : FillsSpace (cell16 ∩ {z | inner ℝ (!₂[1, 1, -2] : Space) z ≤ 0}) :=
  area3_cell16_axisHalf (ne_zero_of_coord 1 (by simp)) (by simp)

theorem bad_cell16_centralHalf {n : Space} (hn : n ≠ 0) : FillsSpace (cell16 ∩ {z | inner ℝ n z ≤ 0}) :=
  fillsSpace_centralHalf0 cell16_fillsSpace isCompact_cell16 convex_cell16 truncOct_neg hn

theorem bad_perm (j k : Fin 4) : a3tau4 j (a3u4bad k) = a3u4bad (a3pi4 j k) := by
  fin_cases j <;> fin_cases k <;> simp [a3tau4, a3u4bad, a3pi4, w22m0_pt, w22m7_pt, w22m5_pt, w22m2_pt]

end GoldbergRevisited
