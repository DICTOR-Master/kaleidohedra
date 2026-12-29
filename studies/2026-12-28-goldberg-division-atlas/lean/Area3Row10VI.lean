import Area3Instances
import GoldbergRevisited.P4FamCert
/-!
# Area 3 (29 Dec 2026): Goldberg's row of 10-VI in Lean

Written by `scripts/area3_gen_rows.py` of the atlas study. The sixth of 16-I of `area3_10VI`.
The piece is proved equal to the convex hull of its listed corners (`area3_10VI_hull`: the parent cut by one plane at a time,
`hull_cut` of the Part IV library), and the row (corners, faces, edges, faces by number of corners, corners by number of
faces) is `Octahedra.FaceData` by `faceData_of_slack` (`area3_10VI_row`). With Claude (Anthropic).
-/
namespace GoldbergRevisited
open Set

noncomputable def rv10VI_0 : Fin 16 → Space := ![!₂[(-3), (-1), 1], !₂[(-3), 1, (-1)], !₂[(-2), (-2), 2], !₂[(-2), 2, (-2)], !₂[(-1), (-3), 1], !₂[(-1), (-1), 3], !₂[(-1), 1, (-3)], !₂[(-1), 3, (-1)], !₂[1, (-3), (-1)], !₂[1, (-1), (-3)], !₂[1, 1, 3], !₂[1, 3, 1], !₂[2, (-2), (-2)], !₂[2, 2, 2], !₂[3, (-1), (-1)], !₂[3, 1, 1]]

theorem rp10VI : cell16 = convexHull ℝ (Set.range rv10VI_0) := by
  simp only [cell16, cell16Pts, rv10VI_0, Matrix.range_cons, Matrix.range_empty, Set.union_empty, Set.singleton_union]

noncomputable def rv10VI_1 : Fin 13 → Space := ![!₂[(-3), (-1), 1], !₂[(-3), 1, (-1)], !₂[(-2), (-2), 2], !₂[(-2), 2, (-2)], !₂[(-1), (-1), 3], !₂[(-1), 1, (-3)], !₂[(-1), 3, (-1)], !₂[1, 1, 3], !₂[1, 3, 1], !₂[2, 2, 2], !₂[(-2), (-2), 1], !₂[0, 0, (-3)], !₂[2, 2, 1]]

set_option maxHeartbeats 8000000 in
/-- 16 corners cut by `!₂[1, -1, 0] · z ≤ 0`: 13 corners (60 crossing segments) -/
theorem rs10VI_1 : convexHull ℝ (Set.range rv10VI_0) ∩ {z | inner ℝ (!₂[1, -1, 0] : Space) z ≤ 0} = convexHull ℝ (Set.range rv10VI_1) := by
  refine hull_cut_le rv10VI_0 rv10VI_1 _ _ (hull_cut rv10VI_0 rv10VI_1 (!₂[1, -1, 0] : Space) 0 ![true, true, true, true, false, true, true, true, false, false, true, true, false, true, false, false] ?_ ?_ ?_ ?_ ?_)
  · intro i; fin_cases i <;> norm_num [rv10VI_0, rv10VI_1, lin3_apply, lin3_neg]
  · intro i; fin_cases i <;> norm_num [rv10VI_0, rv10VI_1, lin3_apply, lin3_neg]
  · intro k; fin_cases k
    · exact ⟨mem_hull_two rv10VI_0 0 0 0 (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10VI_0, rv10VI_1]), by norm_num [rv10VI_0, rv10VI_1, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv10VI_0 1 1 0 (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10VI_0, rv10VI_1]), by norm_num [rv10VI_0, rv10VI_1, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv10VI_0 2 2 0 (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10VI_0, rv10VI_1]), by norm_num [rv10VI_0, rv10VI_1, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv10VI_0 3 3 0 (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10VI_0, rv10VI_1]), by norm_num [rv10VI_0, rv10VI_1, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv10VI_0 5 5 0 (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10VI_0, rv10VI_1]), by norm_num [rv10VI_0, rv10VI_1, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv10VI_0 6 6 0 (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10VI_0, rv10VI_1]), by norm_num [rv10VI_0, rv10VI_1, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv10VI_0 7 7 0 (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10VI_0, rv10VI_1]), by norm_num [rv10VI_0, rv10VI_1, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv10VI_0 10 10 0 (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10VI_0, rv10VI_1]), by norm_num [rv10VI_0, rv10VI_1, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv10VI_0 11 11 0 (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10VI_0, rv10VI_1]), by norm_num [rv10VI_0, rv10VI_1, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv10VI_0 13 13 0 (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10VI_0, rv10VI_1]), by norm_num [rv10VI_0, rv10VI_1, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv10VI_0 0 4 (1/2) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10VI_0, rv10VI_1]), by norm_num [rv10VI_0, rv10VI_1, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv10VI_0 6 9 (1/2) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10VI_0, rv10VI_1]), by norm_num [rv10VI_0, rv10VI_1, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv10VI_0 11 15 (1/2) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10VI_0, rv10VI_1]), by norm_num [rv10VI_0, rv10VI_1, lin3_apply, lin3_neg]⟩
  · intro i; fin_cases i
    · intro _; exact mem_hull_three rv10VI_1 0 0 0 1 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10VI_0, rv10VI_1])
    · intro _; exact mem_hull_three rv10VI_1 1 1 1 1 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10VI_0, rv10VI_1])
    · intro _; exact mem_hull_three rv10VI_1 2 2 2 1 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10VI_0, rv10VI_1])
    · intro _; exact mem_hull_three rv10VI_1 3 3 3 1 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10VI_0, rv10VI_1])
    · intro h; exact absurd h (by decide)
    · intro _; exact mem_hull_three rv10VI_1 4 4 4 1 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10VI_0, rv10VI_1])
    · intro _; exact mem_hull_three rv10VI_1 5 5 5 1 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10VI_0, rv10VI_1])
    · intro _; exact mem_hull_three rv10VI_1 6 6 6 1 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10VI_0, rv10VI_1])
    · intro h; exact absurd h (by decide)
    · intro h; exact absurd h (by decide)
    · intro _; exact mem_hull_three rv10VI_1 7 7 7 1 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10VI_0, rv10VI_1])
    · intro _; exact mem_hull_three rv10VI_1 8 8 8 1 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10VI_0, rv10VI_1])
    · intro h; exact absurd h (by decide)
    · intro _; exact mem_hull_three rv10VI_1 9 9 9 1 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10VI_0, rv10VI_1])
    · intro h; exact absurd h (by decide)
    · intro h; exact absurd h (by decide)
  · intro i j
    fin_cases i <;> fin_cases j <;> first | (intro hi _; exact absurd hi (by decide)) | (intro _ hj; exact absurd hj (by decide)) | (intro _ _)
    · exact cross_mem rv10VI_0 rv10VI_1 (!₂[1, -1, 0] : Space) 0 0 4 10 10 10 1 0 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10VI_0, rv10VI_1, lin3_apply, lin3_neg]) (by norm_num [rv10VI_0, rv10VI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10VI_0, rv10VI_1])
    · exact cross_mem rv10VI_0 rv10VI_1 (!₂[1, -1, 0] : Space) 0 0 8 10 11 11 (5/6) (1/6) 0 (1/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10VI_0, rv10VI_1, lin3_apply, lin3_neg]) (by norm_num [rv10VI_0, rv10VI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10VI_0, rv10VI_1])
    · exact cross_mem rv10VI_0 rv10VI_1 (!₂[1, -1, 0] : Space) 0 0 9 10 11 11 (1/2) (1/2) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10VI_0, rv10VI_1, lin3_apply, lin3_neg]) (by norm_num [rv10VI_0, rv10VI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10VI_0, rv10VI_1])
    · exact cross_mem rv10VI_0 rv10VI_1 (!₂[1, -1, 0] : Space) 0 0 12 2 10 11 (1/3) (1/3) (1/3) (1/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10VI_0, rv10VI_1, lin3_apply, lin3_neg]) (by norm_num [rv10VI_0, rv10VI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10VI_0, rv10VI_1])
    · exact cross_mem rv10VI_0 rv10VI_1 (!₂[1, -1, 0] : Space) 0 0 14 2 4 11 (8/21) (5/21) (8/21) (1/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10VI_0, rv10VI_1, lin3_apply, lin3_neg]) (by norm_num [rv10VI_0, rv10VI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10VI_0, rv10VI_1])
    · exact cross_mem rv10VI_0 rv10VI_1 (!₂[1, -1, 0] : Space) 0 0 15 10 12 12 (1/2) (1/2) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10VI_0, rv10VI_1, lin3_apply, lin3_neg]) (by norm_num [rv10VI_0, rv10VI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10VI_0, rv10VI_1])
    · exact cross_mem rv10VI_0 rv10VI_1 (!₂[1, -1, 0] : Space) 0 1 4 10 11 11 (5/6) (1/6) 0 (2/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10VI_0, rv10VI_1, lin3_apply, lin3_neg]) (by norm_num [rv10VI_0, rv10VI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10VI_0, rv10VI_1])
    · exact cross_mem rv10VI_0 rv10VI_1 (!₂[1, -1, 0] : Space) 0 1 8 10 11 11 (1/2) (1/2) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10VI_0, rv10VI_1, lin3_apply, lin3_neg]) (by norm_num [rv10VI_0, rv10VI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10VI_0, rv10VI_1])
    · exact cross_mem rv10VI_0 rv10VI_1 (!₂[1, -1, 0] : Space) 0 1 9 10 11 11 (1/6) (5/6) 0 (2/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10VI_0, rv10VI_1, lin3_apply, lin3_neg]) (by norm_num [rv10VI_0, rv10VI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10VI_0, rv10VI_1])
    · exact cross_mem rv10VI_0 rv10VI_1 (!₂[1, -1, 0] : Space) 0 1 12 2 4 11 (3/14) (1/14) (5/7) (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10VI_0, rv10VI_1, lin3_apply, lin3_neg]) (by norm_num [rv10VI_0, rv10VI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10VI_0, rv10VI_1])
    · exact cross_mem rv10VI_0 rv10VI_1 (!₂[1, -1, 0] : Space) 0 1 14 2 7 11 (2/17) (4/17) (11/17) (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10VI_0, rv10VI_1, lin3_apply, lin3_neg]) (by norm_num [rv10VI_0, rv10VI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10VI_0, rv10VI_1])
    · exact cross_mem rv10VI_0 rv10VI_1 (!₂[1, -1, 0] : Space) 0 1 15 2 9 11 (1/12) (7/12) (1/3) (2/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10VI_0, rv10VI_1, lin3_apply, lin3_neg]) (by norm_num [rv10VI_0, rv10VI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10VI_0, rv10VI_1])
    · exact cross_mem rv10VI_0 rv10VI_1 (!₂[1, -1, 0] : Space) 0 2 4 2 2 2 1 0 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10VI_0, rv10VI_1, lin3_apply, lin3_neg]) (by norm_num [rv10VI_0, rv10VI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10VI_0, rv10VI_1])
    · exact cross_mem rv10VI_0 rv10VI_1 (!₂[1, -1, 0] : Space) 0 2 8 2 2 2 1 0 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10VI_0, rv10VI_1, lin3_apply, lin3_neg]) (by norm_num [rv10VI_0, rv10VI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10VI_0, rv10VI_1])
    · exact cross_mem rv10VI_0 rv10VI_1 (!₂[1, -1, 0] : Space) 0 2 9 2 2 2 1 0 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10VI_0, rv10VI_1, lin3_apply, lin3_neg]) (by norm_num [rv10VI_0, rv10VI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10VI_0, rv10VI_1])
    · exact cross_mem rv10VI_0 rv10VI_1 (!₂[1, -1, 0] : Space) 0 2 12 2 2 2 1 0 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10VI_0, rv10VI_1, lin3_apply, lin3_neg]) (by norm_num [rv10VI_0, rv10VI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10VI_0, rv10VI_1])
    · exact cross_mem rv10VI_0 rv10VI_1 (!₂[1, -1, 0] : Space) 0 2 14 2 2 2 1 0 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10VI_0, rv10VI_1, lin3_apply, lin3_neg]) (by norm_num [rv10VI_0, rv10VI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10VI_0, rv10VI_1])
    · exact cross_mem rv10VI_0 rv10VI_1 (!₂[1, -1, 0] : Space) 0 2 15 2 2 2 1 0 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10VI_0, rv10VI_1, lin3_apply, lin3_neg]) (by norm_num [rv10VI_0, rv10VI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10VI_0, rv10VI_1])
    · exact cross_mem rv10VI_0 rv10VI_1 (!₂[1, -1, 0] : Space) 0 3 4 2 10 11 (1/3) (1/3) (1/3) (2/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10VI_0, rv10VI_1, lin3_apply, lin3_neg]) (by norm_num [rv10VI_0, rv10VI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10VI_0, rv10VI_1])
    · exact cross_mem rv10VI_0 rv10VI_1 (!₂[1, -1, 0] : Space) 0 3 8 2 4 11 (3/14) (1/14) (5/7) (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10VI_0, rv10VI_1, lin3_apply, lin3_neg]) (by norm_num [rv10VI_0, rv10VI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10VI_0, rv10VI_1])
    · exact cross_mem rv10VI_0 rv10VI_1 (!₂[1, -1, 0] : Space) 0 3 9 2 7 11 (1/51) (2/51) (16/17) (2/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10VI_0, rv10VI_1, lin3_apply, lin3_neg]) (by norm_num [rv10VI_0, rv10VI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10VI_0, rv10VI_1])
    · exact cross_mem rv10VI_0 rv10VI_1 (!₂[1, -1, 0] : Space) 0 3 12 2 7 11 (1/17) (2/17) (14/17) (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10VI_0, rv10VI_1, lin3_apply, lin3_neg]) (by norm_num [rv10VI_0, rv10VI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10VI_0, rv10VI_1])
    · exact cross_mem rv10VI_0 rv10VI_1 (!₂[1, -1, 0] : Space) 0 3 14 2 9 11 (1/40) (11/40) (7/10) (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10VI_0, rv10VI_1, lin3_apply, lin3_neg]) (by norm_num [rv10VI_0, rv10VI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10VI_0, rv10VI_1])
    · exact cross_mem rv10VI_0 rv10VI_1 (!₂[1, -1, 0] : Space) 0 3 15 2 11 12 (1/27) (7/27) (19/27) (2/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10VI_0, rv10VI_1, lin3_apply, lin3_neg]) (by norm_num [rv10VI_0, rv10VI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10VI_0, rv10VI_1])
    · exact cross_mem rv10VI_0 rv10VI_1 (!₂[1, -1, 0] : Space) 0 5 4 4 4 4 1 0 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10VI_0, rv10VI_1, lin3_apply, lin3_neg]) (by norm_num [rv10VI_0, rv10VI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10VI_0, rv10VI_1])
    · exact cross_mem rv10VI_0 rv10VI_1 (!₂[1, -1, 0] : Space) 0 5 8 4 4 4 1 0 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10VI_0, rv10VI_1, lin3_apply, lin3_neg]) (by norm_num [rv10VI_0, rv10VI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10VI_0, rv10VI_1])
    · exact cross_mem rv10VI_0 rv10VI_1 (!₂[1, -1, 0] : Space) 0 5 9 4 4 4 1 0 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10VI_0, rv10VI_1, lin3_apply, lin3_neg]) (by norm_num [rv10VI_0, rv10VI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10VI_0, rv10VI_1])
    · exact cross_mem rv10VI_0 rv10VI_1 (!₂[1, -1, 0] : Space) 0 5 12 4 4 4 1 0 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10VI_0, rv10VI_1, lin3_apply, lin3_neg]) (by norm_num [rv10VI_0, rv10VI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10VI_0, rv10VI_1])
    · exact cross_mem rv10VI_0 rv10VI_1 (!₂[1, -1, 0] : Space) 0 5 14 4 4 4 1 0 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10VI_0, rv10VI_1, lin3_apply, lin3_neg]) (by norm_num [rv10VI_0, rv10VI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10VI_0, rv10VI_1])
    · exact cross_mem rv10VI_0 rv10VI_1 (!₂[1, -1, 0] : Space) 0 5 15 4 4 4 1 0 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10VI_0, rv10VI_1, lin3_apply, lin3_neg]) (by norm_num [rv10VI_0, rv10VI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10VI_0, rv10VI_1])
    · exact cross_mem rv10VI_0 rv10VI_1 (!₂[1, -1, 0] : Space) 0 6 4 10 11 11 (1/2) (1/2) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10VI_0, rv10VI_1, lin3_apply, lin3_neg]) (by norm_num [rv10VI_0, rv10VI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10VI_0, rv10VI_1])
    · exact cross_mem rv10VI_0 rv10VI_1 (!₂[1, -1, 0] : Space) 0 6 8 10 11 11 (1/6) (5/6) 0 (1/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10VI_0, rv10VI_1, lin3_apply, lin3_neg]) (by norm_num [rv10VI_0, rv10VI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10VI_0, rv10VI_1])
    · exact cross_mem rv10VI_0 rv10VI_1 (!₂[1, -1, 0] : Space) 0 6 9 11 11 11 1 0 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10VI_0, rv10VI_1, lin3_apply, lin3_neg]) (by norm_num [rv10VI_0, rv10VI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10VI_0, rv10VI_1])
    · exact cross_mem rv10VI_0 rv10VI_1 (!₂[1, -1, 0] : Space) 0 6 12 2 7 11 (1/51) (2/51) (16/17) (1/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10VI_0, rv10VI_1, lin3_apply, lin3_neg]) (by norm_num [rv10VI_0, rv10VI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10VI_0, rv10VI_1])
    · exact cross_mem rv10VI_0 rv10VI_1 (!₂[1, -1, 0] : Space) 0 6 14 11 12 12 (5/6) (1/6) 0 (1/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10VI_0, rv10VI_1, lin3_apply, lin3_neg]) (by norm_num [rv10VI_0, rv10VI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10VI_0, rv10VI_1])
    · exact cross_mem rv10VI_0 rv10VI_1 (!₂[1, -1, 0] : Space) 0 6 15 11 12 12 (1/2) (1/2) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10VI_0, rv10VI_1, lin3_apply, lin3_neg]) (by norm_num [rv10VI_0, rv10VI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10VI_0, rv10VI_1])
    · exact cross_mem rv10VI_0 rv10VI_1 (!₂[1, -1, 0] : Space) 0 7 4 2 4 11 (8/21) (5/21) (8/21) (2/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10VI_0, rv10VI_1, lin3_apply, lin3_neg]) (by norm_num [rv10VI_0, rv10VI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10VI_0, rv10VI_1])
    · exact cross_mem rv10VI_0 rv10VI_1 (!₂[1, -1, 0] : Space) 0 7 8 2 7 11 (2/17) (4/17) (11/17) (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10VI_0, rv10VI_1, lin3_apply, lin3_neg]) (by norm_num [rv10VI_0, rv10VI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10VI_0, rv10VI_1])
    · exact cross_mem rv10VI_0 rv10VI_1 (!₂[1, -1, 0] : Space) 0 7 9 11 12 12 (5/6) (1/6) 0 (2/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10VI_0, rv10VI_1, lin3_apply, lin3_neg]) (by norm_num [rv10VI_0, rv10VI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10VI_0, rv10VI_1])
    · exact cross_mem rv10VI_0 rv10VI_1 (!₂[1, -1, 0] : Space) 0 7 12 2 9 11 (1/40) (11/40) (7/10) (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10VI_0, rv10VI_1, lin3_apply, lin3_neg]) (by norm_num [rv10VI_0, rv10VI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10VI_0, rv10VI_1])
    · exact cross_mem rv10VI_0 rv10VI_1 (!₂[1, -1, 0] : Space) 0 7 14 11 12 12 (1/2) (1/2) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10VI_0, rv10VI_1, lin3_apply, lin3_neg]) (by norm_num [rv10VI_0, rv10VI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10VI_0, rv10VI_1])
    · exact cross_mem rv10VI_0 rv10VI_1 (!₂[1, -1, 0] : Space) 0 7 15 11 12 12 (1/6) (5/6) 0 (2/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10VI_0, rv10VI_1, lin3_apply, lin3_neg]) (by norm_num [rv10VI_0, rv10VI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10VI_0, rv10VI_1])
    · exact cross_mem rv10VI_0 rv10VI_1 (!₂[1, -1, 0] : Space) 0 10 4 7 7 7 1 0 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10VI_0, rv10VI_1, lin3_apply, lin3_neg]) (by norm_num [rv10VI_0, rv10VI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10VI_0, rv10VI_1])
    · exact cross_mem rv10VI_0 rv10VI_1 (!₂[1, -1, 0] : Space) 0 10 8 7 7 7 1 0 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10VI_0, rv10VI_1, lin3_apply, lin3_neg]) (by norm_num [rv10VI_0, rv10VI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10VI_0, rv10VI_1])
    · exact cross_mem rv10VI_0 rv10VI_1 (!₂[1, -1, 0] : Space) 0 10 9 7 7 7 1 0 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10VI_0, rv10VI_1, lin3_apply, lin3_neg]) (by norm_num [rv10VI_0, rv10VI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10VI_0, rv10VI_1])
    · exact cross_mem rv10VI_0 rv10VI_1 (!₂[1, -1, 0] : Space) 0 10 12 7 7 7 1 0 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10VI_0, rv10VI_1, lin3_apply, lin3_neg]) (by norm_num [rv10VI_0, rv10VI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10VI_0, rv10VI_1])
    · exact cross_mem rv10VI_0 rv10VI_1 (!₂[1, -1, 0] : Space) 0 10 14 7 7 7 1 0 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10VI_0, rv10VI_1, lin3_apply, lin3_neg]) (by norm_num [rv10VI_0, rv10VI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10VI_0, rv10VI_1])
    · exact cross_mem rv10VI_0 rv10VI_1 (!₂[1, -1, 0] : Space) 0 10 15 7 7 7 1 0 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10VI_0, rv10VI_1, lin3_apply, lin3_neg]) (by norm_num [rv10VI_0, rv10VI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10VI_0, rv10VI_1])
    · exact cross_mem rv10VI_0 rv10VI_1 (!₂[1, -1, 0] : Space) 0 11 4 10 12 12 (1/2) (1/2) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10VI_0, rv10VI_1, lin3_apply, lin3_neg]) (by norm_num [rv10VI_0, rv10VI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10VI_0, rv10VI_1])
    · exact cross_mem rv10VI_0 rv10VI_1 (!₂[1, -1, 0] : Space) 0 11 8 2 9 11 (1/12) (7/12) (1/3) (1/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10VI_0, rv10VI_1, lin3_apply, lin3_neg]) (by norm_num [rv10VI_0, rv10VI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10VI_0, rv10VI_1])
    · exact cross_mem rv10VI_0 rv10VI_1 (!₂[1, -1, 0] : Space) 0 11 9 11 12 12 (1/2) (1/2) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10VI_0, rv10VI_1, lin3_apply, lin3_neg]) (by norm_num [rv10VI_0, rv10VI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10VI_0, rv10VI_1])
    · exact cross_mem rv10VI_0 rv10VI_1 (!₂[1, -1, 0] : Space) 0 11 12 2 11 12 (1/27) (7/27) (19/27) (1/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10VI_0, rv10VI_1, lin3_apply, lin3_neg]) (by norm_num [rv10VI_0, rv10VI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10VI_0, rv10VI_1])
    · exact cross_mem rv10VI_0 rv10VI_1 (!₂[1, -1, 0] : Space) 0 11 14 11 12 12 (1/6) (5/6) 0 (1/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10VI_0, rv10VI_1, lin3_apply, lin3_neg]) (by norm_num [rv10VI_0, rv10VI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10VI_0, rv10VI_1])
    · exact cross_mem rv10VI_0 rv10VI_1 (!₂[1, -1, 0] : Space) 0 11 15 12 12 12 1 0 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10VI_0, rv10VI_1, lin3_apply, lin3_neg]) (by norm_num [rv10VI_0, rv10VI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10VI_0, rv10VI_1])
    · exact cross_mem rv10VI_0 rv10VI_1 (!₂[1, -1, 0] : Space) 0 13 4 9 9 9 1 0 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10VI_0, rv10VI_1, lin3_apply, lin3_neg]) (by norm_num [rv10VI_0, rv10VI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10VI_0, rv10VI_1])
    · exact cross_mem rv10VI_0 rv10VI_1 (!₂[1, -1, 0] : Space) 0 13 8 9 9 9 1 0 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10VI_0, rv10VI_1, lin3_apply, lin3_neg]) (by norm_num [rv10VI_0, rv10VI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10VI_0, rv10VI_1])
    · exact cross_mem rv10VI_0 rv10VI_1 (!₂[1, -1, 0] : Space) 0 13 9 9 9 9 1 0 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10VI_0, rv10VI_1, lin3_apply, lin3_neg]) (by norm_num [rv10VI_0, rv10VI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10VI_0, rv10VI_1])
    · exact cross_mem rv10VI_0 rv10VI_1 (!₂[1, -1, 0] : Space) 0 13 12 9 9 9 1 0 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10VI_0, rv10VI_1, lin3_apply, lin3_neg]) (by norm_num [rv10VI_0, rv10VI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10VI_0, rv10VI_1])
    · exact cross_mem rv10VI_0 rv10VI_1 (!₂[1, -1, 0] : Space) 0 13 14 9 9 9 1 0 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10VI_0, rv10VI_1, lin3_apply, lin3_neg]) (by norm_num [rv10VI_0, rv10VI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10VI_0, rv10VI_1])
    · exact cross_mem rv10VI_0 rv10VI_1 (!₂[1, -1, 0] : Space) 0 13 15 9 9 9 1 0 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10VI_0, rv10VI_1, lin3_apply, lin3_neg]) (by norm_num [rv10VI_0, rv10VI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10VI_0, rv10VI_1])

noncomputable def rv10VI_2 : Fin 12 → Space := ![!₂[(-3), (-1), 1], !₂[(-3), 1, (-1)], !₂[(-2), (-2), 2], !₂[(-2), 2, (-2)], !₂[(-1), (-1), 3], !₂[(-1), 3, (-1)], !₂[1, 1, 3], !₂[1, 3, 1], !₂[2, 2, 2], !₂[(-2), (-2), 1], !₂[(-2), 1, (-2)], !₂[(-1), (-1), (-1)]]

set_option maxHeartbeats 8000000 in
/-- 13 corners cut by `!₂[1, 0, -1] · z ≤ 0`: 12 corners (30 crossing segments) -/
theorem rs10VI_2 : convexHull ℝ (Set.range rv10VI_1) ∩ {z | inner ℝ (!₂[1, 0, -1] : Space) z ≤ 0} = convexHull ℝ (Set.range rv10VI_2) := by
  refine hull_cut_le rv10VI_1 rv10VI_2 _ _ (hull_cut rv10VI_1 rv10VI_2 (!₂[1, 0, -1] : Space) 0 ![true, true, true, true, true, false, true, true, true, true, true, false, false] ?_ ?_ ?_ ?_ ?_)
  · intro i; fin_cases i <;> norm_num [rv10VI_1, rv10VI_2, lin3_apply, lin3_neg]
  · intro i; fin_cases i <;> norm_num [rv10VI_1, rv10VI_2, lin3_apply, lin3_neg]
  · intro k; fin_cases k
    · exact ⟨mem_hull_two rv10VI_1 0 0 0 (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10VI_1, rv10VI_2]), by norm_num [rv10VI_1, rv10VI_2, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv10VI_1 1 1 0 (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10VI_1, rv10VI_2]), by norm_num [rv10VI_1, rv10VI_2, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv10VI_1 2 2 0 (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10VI_1, rv10VI_2]), by norm_num [rv10VI_1, rv10VI_2, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv10VI_1 3 3 0 (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10VI_1, rv10VI_2]), by norm_num [rv10VI_1, rv10VI_2, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv10VI_1 4 4 0 (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10VI_1, rv10VI_2]), by norm_num [rv10VI_1, rv10VI_2, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv10VI_1 6 6 0 (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10VI_1, rv10VI_2]), by norm_num [rv10VI_1, rv10VI_2, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv10VI_1 7 7 0 (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10VI_1, rv10VI_2]), by norm_num [rv10VI_1, rv10VI_2, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv10VI_1 8 8 0 (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10VI_1, rv10VI_2]), by norm_num [rv10VI_1, rv10VI_2, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv10VI_1 9 9 0 (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10VI_1, rv10VI_2]), by norm_num [rv10VI_1, rv10VI_2, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv10VI_1 10 10 0 (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10VI_1, rv10VI_2]), by norm_num [rv10VI_1, rv10VI_2, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv10VI_1 1 5 (1/2) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10VI_1, rv10VI_2]), by norm_num [rv10VI_1, rv10VI_2, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv10VI_1 10 11 (1/2) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10VI_1, rv10VI_2]), by norm_num [rv10VI_1, rv10VI_2, lin3_apply, lin3_neg]⟩
  · intro i; fin_cases i
    · intro _; exact mem_hull_three rv10VI_2 0 0 0 1 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10VI_1, rv10VI_2])
    · intro _; exact mem_hull_three rv10VI_2 1 1 1 1 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10VI_1, rv10VI_2])
    · intro _; exact mem_hull_three rv10VI_2 2 2 2 1 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10VI_1, rv10VI_2])
    · intro _; exact mem_hull_three rv10VI_2 3 3 3 1 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10VI_1, rv10VI_2])
    · intro _; exact mem_hull_three rv10VI_2 4 4 4 1 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10VI_1, rv10VI_2])
    · intro h; exact absurd h (by decide)
    · intro _; exact mem_hull_three rv10VI_2 5 5 5 1 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10VI_1, rv10VI_2])
    · intro _; exact mem_hull_three rv10VI_2 6 6 6 1 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10VI_1, rv10VI_2])
    · intro _; exact mem_hull_three rv10VI_2 7 7 7 1 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10VI_1, rv10VI_2])
    · intro _; exact mem_hull_three rv10VI_2 8 8 8 1 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10VI_1, rv10VI_2])
    · intro _; exact mem_hull_three rv10VI_2 9 9 9 1 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10VI_1, rv10VI_2])
    · intro h; exact absurd h (by decide)
    · intro h; exact absurd h (by decide)
  · intro i j
    fin_cases i <;> fin_cases j <;> first | (intro hi _; exact absurd hi (by decide)) | (intro _ hj; exact absurd hj (by decide)) | (intro _ _)
    · exact cross_mem rv10VI_1 rv10VI_2 (!₂[1, 0, -1] : Space) 0 0 5 10 11 11 (2/3) (1/3) 0 (2/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10VI_1, rv10VI_2, lin3_apply, lin3_neg]) (by norm_num [rv10VI_1, rv10VI_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10VI_1, rv10VI_2])
    · exact cross_mem rv10VI_1 rv10VI_2 (!₂[1, 0, -1] : Space) 0 0 11 10 11 11 (2/7) (5/7) 0 (4/7) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10VI_1, rv10VI_2, lin3_apply, lin3_neg]) (by norm_num [rv10VI_1, rv10VI_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10VI_1, rv10VI_2])
    · exact cross_mem rv10VI_1 rv10VI_2 (!₂[1, 0, -1] : Space) 0 0 12 3 8 11 (1/10) (7/10) (1/5) (4/5) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10VI_1, rv10VI_2, lin3_apply, lin3_neg]) (by norm_num [rv10VI_1, rv10VI_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10VI_1, rv10VI_2])
    · exact cross_mem rv10VI_1 rv10VI_2 (!₂[1, 0, -1] : Space) 0 1 5 10 10 10 1 0 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10VI_1, rv10VI_2, lin3_apply, lin3_neg]) (by norm_num [rv10VI_1, rv10VI_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10VI_1, rv10VI_2])
    · exact cross_mem rv10VI_1 rv10VI_2 (!₂[1, 0, -1] : Space) 0 1 11 10 11 11 (4/5) (1/5) 0 (2/5) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10VI_1, rv10VI_2, lin3_apply, lin3_neg]) (by norm_num [rv10VI_1, rv10VI_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10VI_1, rv10VI_2])
    · exact cross_mem rv10VI_1 rv10VI_2 (!₂[1, 0, -1] : Space) 0 1 12 7 11 11 (2/3) (1/3) 0 (2/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10VI_1, rv10VI_2, lin3_apply, lin3_neg]) (by norm_num [rv10VI_1, rv10VI_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10VI_1, rv10VI_2])
    · exact cross_mem rv10VI_1 rv10VI_2 (!₂[1, 0, -1] : Space) 0 2 5 3 11 11 (1/3) (2/3) 0 (2/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10VI_1, rv10VI_2, lin3_apply, lin3_neg]) (by norm_num [rv10VI_1, rv10VI_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10VI_1, rv10VI_2])
    · exact cross_mem rv10VI_1 rv10VI_2 (!₂[1, 0, -1] : Space) 0 2 11 8 11 11 (1/21) (20/21) 0 (4/7) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10VI_1, rv10VI_2, lin3_apply, lin3_neg]) (by norm_num [rv10VI_1, rv10VI_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10VI_1, rv10VI_2])
    · exact cross_mem rv10VI_1 rv10VI_2 (!₂[1, 0, -1] : Space) 0 2 12 8 11 11 (11/15) (4/15) 0 (4/5) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10VI_1, rv10VI_2, lin3_apply, lin3_neg]) (by norm_num [rv10VI_1, rv10VI_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10VI_1, rv10VI_2])
    · exact cross_mem rv10VI_1 rv10VI_2 (!₂[1, 0, -1] : Space) 0 3 5 3 3 3 1 0 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10VI_1, rv10VI_2, lin3_apply, lin3_neg]) (by norm_num [rv10VI_1, rv10VI_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10VI_1, rv10VI_2])
    · exact cross_mem rv10VI_1 rv10VI_2 (!₂[1, 0, -1] : Space) 0 3 11 3 3 3 1 0 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10VI_1, rv10VI_2, lin3_apply, lin3_neg]) (by norm_num [rv10VI_1, rv10VI_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10VI_1, rv10VI_2])
    · exact cross_mem rv10VI_1 rv10VI_2 (!₂[1, 0, -1] : Space) 0 3 12 3 3 3 1 0 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10VI_1, rv10VI_2, lin3_apply, lin3_neg]) (by norm_num [rv10VI_1, rv10VI_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10VI_1, rv10VI_2])
    · exact cross_mem rv10VI_1 rv10VI_2 (!₂[1, 0, -1] : Space) 0 4 5 5 11 11 (1/3) (2/3) 0 (2/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10VI_1, rv10VI_2, lin3_apply, lin3_neg]) (by norm_num [rv10VI_1, rv10VI_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10VI_1, rv10VI_2])
    · exact cross_mem rv10VI_1 rv10VI_2 (!₂[1, 0, -1] : Space) 0 4 11 8 11 11 (4/21) (17/21) 0 (4/7) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10VI_1, rv10VI_2, lin3_apply, lin3_neg]) (by norm_num [rv10VI_1, rv10VI_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10VI_1, rv10VI_2])
    · exact cross_mem rv10VI_1 rv10VI_2 (!₂[1, 0, -1] : Space) 0 4 12 8 11 11 (4/5) (1/5) 0 (4/5) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10VI_1, rv10VI_2, lin3_apply, lin3_neg]) (by norm_num [rv10VI_1, rv10VI_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10VI_1, rv10VI_2])
    · exact cross_mem rv10VI_1 rv10VI_2 (!₂[1, 0, -1] : Space) 0 6 5 5 5 5 1 0 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10VI_1, rv10VI_2, lin3_apply, lin3_neg]) (by norm_num [rv10VI_1, rv10VI_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10VI_1, rv10VI_2])
    · exact cross_mem rv10VI_1 rv10VI_2 (!₂[1, 0, -1] : Space) 0 6 11 5 5 5 1 0 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10VI_1, rv10VI_2, lin3_apply, lin3_neg]) (by norm_num [rv10VI_1, rv10VI_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10VI_1, rv10VI_2])
    · exact cross_mem rv10VI_1 rv10VI_2 (!₂[1, 0, -1] : Space) 0 6 12 5 5 5 1 0 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10VI_1, rv10VI_2, lin3_apply, lin3_neg]) (by norm_num [rv10VI_1, rv10VI_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10VI_1, rv10VI_2])
    · exact cross_mem rv10VI_1 rv10VI_2 (!₂[1, 0, -1] : Space) 0 7 5 7 11 11 (1/2) (1/2) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10VI_1, rv10VI_2, lin3_apply, lin3_neg]) (by norm_num [rv10VI_1, rv10VI_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10VI_1, rv10VI_2])
    · exact cross_mem rv10VI_1 rv10VI_2 (!₂[1, 0, -1] : Space) 0 7 11 8 11 11 (8/15) (7/15) 0 (2/5) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10VI_1, rv10VI_2, lin3_apply, lin3_neg]) (by norm_num [rv10VI_1, rv10VI_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10VI_1, rv10VI_2])
    · exact cross_mem rv10VI_1 rv10VI_2 (!₂[1, 0, -1] : Space) 0 7 12 8 11 11 (8/9) (1/9) 0 (2/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10VI_1, rv10VI_2, lin3_apply, lin3_neg]) (by norm_num [rv10VI_1, rv10VI_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10VI_1, rv10VI_2])
    · exact cross_mem rv10VI_1 rv10VI_2 (!₂[1, 0, -1] : Space) 0 8 5 7 7 7 1 0 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10VI_1, rv10VI_2, lin3_apply, lin3_neg]) (by norm_num [rv10VI_1, rv10VI_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10VI_1, rv10VI_2])
    · exact cross_mem rv10VI_1 rv10VI_2 (!₂[1, 0, -1] : Space) 0 8 11 7 7 7 1 0 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10VI_1, rv10VI_2, lin3_apply, lin3_neg]) (by norm_num [rv10VI_1, rv10VI_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10VI_1, rv10VI_2])
    · exact cross_mem rv10VI_1 rv10VI_2 (!₂[1, 0, -1] : Space) 0 8 12 7 7 7 1 0 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10VI_1, rv10VI_2, lin3_apply, lin3_neg]) (by norm_num [rv10VI_1, rv10VI_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10VI_1, rv10VI_2])
    · exact cross_mem rv10VI_1 rv10VI_2 (!₂[1, 0, -1] : Space) 0 9 5 8 8 8 1 0 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10VI_1, rv10VI_2, lin3_apply, lin3_neg]) (by norm_num [rv10VI_1, rv10VI_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10VI_1, rv10VI_2])
    · exact cross_mem rv10VI_1 rv10VI_2 (!₂[1, 0, -1] : Space) 0 9 11 8 8 8 1 0 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10VI_1, rv10VI_2, lin3_apply, lin3_neg]) (by norm_num [rv10VI_1, rv10VI_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10VI_1, rv10VI_2])
    · exact cross_mem rv10VI_1 rv10VI_2 (!₂[1, 0, -1] : Space) 0 9 12 8 8 8 1 0 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10VI_1, rv10VI_2, lin3_apply, lin3_neg]) (by norm_num [rv10VI_1, rv10VI_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10VI_1, rv10VI_2])
    · exact cross_mem rv10VI_1 rv10VI_2 (!₂[1, 0, -1] : Space) 0 10 5 10 11 11 (2/5) (3/5) 0 (3/5) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10VI_1, rv10VI_2, lin3_apply, lin3_neg]) (by norm_num [rv10VI_1, rv10VI_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10VI_1, rv10VI_2])
    · exact cross_mem rv10VI_1 rv10VI_2 (!₂[1, 0, -1] : Space) 0 10 11 11 11 11 1 0 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10VI_1, rv10VI_2, lin3_apply, lin3_neg]) (by norm_num [rv10VI_1, rv10VI_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10VI_1, rv10VI_2])
    · exact cross_mem rv10VI_1 rv10VI_2 (!₂[1, 0, -1] : Space) 0 10 12 8 11 11 (2/3) (1/3) 0 (3/4) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10VI_1, rv10VI_2, lin3_apply, lin3_neg]) (by norm_num [rv10VI_1, rv10VI_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10VI_1, rv10VI_2])

noncomputable def rv10VI_3 : Fin 12 → Space := ![!₂[(-3), (-1), 1], !₂[(-3), 1, (-1)], !₂[(-2), (-2), 2], !₂[(-2), 2, (-2)], !₂[(-1), (-1), 3], !₂[(-1), 3, (-1)], !₂[(-2), (-2), 1], !₂[(-2), 1, (-2)], !₂[(-1), (-1), (-1)], !₂[0, 0, 0], !₂[0, 0, 3], !₂[0, 3, 0]]

set_option maxHeartbeats 8000000 in
/-- 12 corners cut by `!₂[1, 0, 0] · z ≤ 0`: 12 corners (27 crossing segments) -/
theorem rs10VI_3 : convexHull ℝ (Set.range rv10VI_2) ∩ {z | inner ℝ (!₂[1, 0, 0] : Space) z ≤ 0} = convexHull ℝ (Set.range rv10VI_3) := by
  refine hull_cut_le rv10VI_2 rv10VI_3 _ _ (hull_cut rv10VI_2 rv10VI_3 (!₂[1, 0, 0] : Space) 0 ![true, true, true, true, true, true, false, false, false, true, true, true] ?_ ?_ ?_ ?_ ?_)
  · intro i; fin_cases i <;> norm_num [rv10VI_2, rv10VI_3, lin3_apply, lin3_neg]
  · intro i; fin_cases i <;> norm_num [rv10VI_2, rv10VI_3, lin3_apply, lin3_neg]
  · intro k; fin_cases k
    · exact ⟨mem_hull_two rv10VI_2 0 0 0 (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10VI_2, rv10VI_3]), by norm_num [rv10VI_2, rv10VI_3, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv10VI_2 1 1 0 (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10VI_2, rv10VI_3]), by norm_num [rv10VI_2, rv10VI_3, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv10VI_2 2 2 0 (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10VI_2, rv10VI_3]), by norm_num [rv10VI_2, rv10VI_3, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv10VI_2 3 3 0 (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10VI_2, rv10VI_3]), by norm_num [rv10VI_2, rv10VI_3, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv10VI_2 4 4 0 (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10VI_2, rv10VI_3]), by norm_num [rv10VI_2, rv10VI_3, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv10VI_2 5 5 0 (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10VI_2, rv10VI_3]), by norm_num [rv10VI_2, rv10VI_3, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv10VI_2 9 9 0 (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10VI_2, rv10VI_3]), by norm_num [rv10VI_2, rv10VI_3, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv10VI_2 10 10 0 (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10VI_2, rv10VI_3]), by norm_num [rv10VI_2, rv10VI_3, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv10VI_2 11 11 0 (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10VI_2, rv10VI_3]), by norm_num [rv10VI_2, rv10VI_3, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv10VI_2 11 8 (1/3) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10VI_2, rv10VI_3]), by norm_num [rv10VI_2, rv10VI_3, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv10VI_2 4 6 (1/2) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10VI_2, rv10VI_3]), by norm_num [rv10VI_2, rv10VI_3, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv10VI_2 5 7 (1/2) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10VI_2, rv10VI_3]), by norm_num [rv10VI_2, rv10VI_3, lin3_apply, lin3_neg]⟩
  · intro i; fin_cases i
    · intro _; exact mem_hull_three rv10VI_3 0 0 0 1 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10VI_2, rv10VI_3])
    · intro _; exact mem_hull_three rv10VI_3 1 1 1 1 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10VI_2, rv10VI_3])
    · intro _; exact mem_hull_three rv10VI_3 2 2 2 1 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10VI_2, rv10VI_3])
    · intro _; exact mem_hull_three rv10VI_3 3 3 3 1 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10VI_2, rv10VI_3])
    · intro _; exact mem_hull_three rv10VI_3 4 4 4 1 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10VI_2, rv10VI_3])
    · intro _; exact mem_hull_three rv10VI_3 5 5 5 1 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10VI_2, rv10VI_3])
    · intro h; exact absurd h (by decide)
    · intro h; exact absurd h (by decide)
    · intro h; exact absurd h (by decide)
    · intro _; exact mem_hull_three rv10VI_3 6 6 6 1 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10VI_2, rv10VI_3])
    · intro _; exact mem_hull_three rv10VI_3 7 7 7 1 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10VI_2, rv10VI_3])
    · intro _; exact mem_hull_three rv10VI_3 8 8 8 1 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10VI_2, rv10VI_3])
  · intro i j
    fin_cases i <;> fin_cases j <;> first | (intro hi _; exact absurd hi (by decide)) | (intro _ hj; exact absurd hj (by decide)) | (intro _ _)
    · exact cross_mem rv10VI_2 rv10VI_3 (!₂[1, 0, 0] : Space) 0 0 6 10 11 11 (5/6) (1/6) 0 (3/4) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10VI_2, rv10VI_3, lin3_apply, lin3_neg]) (by norm_num [rv10VI_2, rv10VI_3, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10VI_2, rv10VI_3])
    · exact cross_mem rv10VI_2 rv10VI_3 (!₂[1, 0, 0] : Space) 0 0 7 10 11 11 (1/3) (2/3) 0 (3/4) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10VI_2, rv10VI_3, lin3_apply, lin3_neg]) (by norm_num [rv10VI_2, rv10VI_3, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10VI_2, rv10VI_3])
    · exact cross_mem rv10VI_2 rv10VI_3 (!₂[1, 0, 0] : Space) 0 0 8 9 10 11 (1/5) (8/15) (4/15) (3/5) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10VI_2, rv10VI_3, lin3_apply, lin3_neg]) (by norm_num [rv10VI_2, rv10VI_3, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10VI_2, rv10VI_3])
    · exact cross_mem rv10VI_2 rv10VI_3 (!₂[1, 0, 0] : Space) 0 1 6 10 11 11 (2/3) (1/3) 0 (3/4) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10VI_2, rv10VI_3, lin3_apply, lin3_neg]) (by norm_num [rv10VI_2, rv10VI_3, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10VI_2, rv10VI_3])
    · exact cross_mem rv10VI_2 rv10VI_3 (!₂[1, 0, 0] : Space) 0 1 7 10 11 11 (1/6) (5/6) 0 (3/4) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10VI_2, rv10VI_3, lin3_apply, lin3_neg]) (by norm_num [rv10VI_2, rv10VI_3, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10VI_2, rv10VI_3])
    · exact cross_mem rv10VI_2 rv10VI_3 (!₂[1, 0, 0] : Space) 0 1 8 9 10 11 (1/5) (4/15) (8/15) (3/5) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10VI_2, rv10VI_3, lin3_apply, lin3_neg]) (by norm_num [rv10VI_2, rv10VI_3, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10VI_2, rv10VI_3])
    · exact cross_mem rv10VI_2 rv10VI_3 (!₂[1, 0, 0] : Space) 0 2 6 9 10 10 (1/9) (8/9) 0 (2/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10VI_2, rv10VI_3, lin3_apply, lin3_neg]) (by norm_num [rv10VI_2, rv10VI_3, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10VI_2, rv10VI_3])
    · exact cross_mem rv10VI_2 rv10VI_3 (!₂[1, 0, 0] : Space) 0 2 7 9 10 11 (1/9) (4/9) (4/9) (2/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10VI_2, rv10VI_3, lin3_apply, lin3_neg]) (by norm_num [rv10VI_2, rv10VI_3, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10VI_2, rv10VI_3])
    · exact cross_mem rv10VI_2 rv10VI_3 (!₂[1, 0, 0] : Space) 0 2 8 9 10 10 (1/3) (2/3) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10VI_2, rv10VI_3, lin3_apply, lin3_neg]) (by norm_num [rv10VI_2, rv10VI_3, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10VI_2, rv10VI_3])
    · exact cross_mem rv10VI_2 rv10VI_3 (!₂[1, 0, 0] : Space) 0 3 6 9 10 11 (1/9) (4/9) (4/9) (2/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10VI_2, rv10VI_3, lin3_apply, lin3_neg]) (by norm_num [rv10VI_2, rv10VI_3, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10VI_2, rv10VI_3])
    · exact cross_mem rv10VI_2 rv10VI_3 (!₂[1, 0, 0] : Space) 0 3 7 9 11 11 (1/9) (8/9) 0 (2/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10VI_2, rv10VI_3, lin3_apply, lin3_neg]) (by norm_num [rv10VI_2, rv10VI_3, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10VI_2, rv10VI_3])
    · exact cross_mem rv10VI_2 rv10VI_3 (!₂[1, 0, 0] : Space) 0 3 8 9 11 11 (1/3) (2/3) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10VI_2, rv10VI_3, lin3_apply, lin3_neg]) (by norm_num [rv10VI_2, rv10VI_3, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10VI_2, rv10VI_3])
    · exact cross_mem rv10VI_2 rv10VI_3 (!₂[1, 0, 0] : Space) 0 4 6 10 10 10 1 0 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10VI_2, rv10VI_3, lin3_apply, lin3_neg]) (by norm_num [rv10VI_2, rv10VI_3, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10VI_2, rv10VI_3])
    · exact cross_mem rv10VI_2 rv10VI_3 (!₂[1, 0, 0] : Space) 0 4 7 10 11 11 (2/3) (1/3) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10VI_2, rv10VI_3, lin3_apply, lin3_neg]) (by norm_num [rv10VI_2, rv10VI_3, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10VI_2, rv10VI_3])
    · exact cross_mem rv10VI_2 rv10VI_3 (!₂[1, 0, 0] : Space) 0 4 8 9 10 10 (1/9) (8/9) 0 (1/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10VI_2, rv10VI_3, lin3_apply, lin3_neg]) (by norm_num [rv10VI_2, rv10VI_3, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10VI_2, rv10VI_3])
    · exact cross_mem rv10VI_2 rv10VI_3 (!₂[1, 0, 0] : Space) 0 5 6 10 11 11 (1/3) (2/3) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10VI_2, rv10VI_3, lin3_apply, lin3_neg]) (by norm_num [rv10VI_2, rv10VI_3, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10VI_2, rv10VI_3])
    · exact cross_mem rv10VI_2 rv10VI_3 (!₂[1, 0, 0] : Space) 0 5 7 11 11 11 1 0 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10VI_2, rv10VI_3, lin3_apply, lin3_neg]) (by norm_num [rv10VI_2, rv10VI_3, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10VI_2, rv10VI_3])
    · exact cross_mem rv10VI_2 rv10VI_3 (!₂[1, 0, 0] : Space) 0 5 8 9 11 11 (1/9) (8/9) 0 (1/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10VI_2, rv10VI_3, lin3_apply, lin3_neg]) (by norm_num [rv10VI_2, rv10VI_3, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10VI_2, rv10VI_3])
    · exact cross_mem rv10VI_2 rv10VI_3 (!₂[1, 0, 0] : Space) 0 9 6 9 10 10 (2/9) (7/9) 0 (2/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10VI_2, rv10VI_3, lin3_apply, lin3_neg]) (by norm_num [rv10VI_2, rv10VI_3, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10VI_2, rv10VI_3])
    · exact cross_mem rv10VI_2 rv10VI_3 (!₂[1, 0, 0] : Space) 0 9 7 9 10 11 (2/9) (1/3) (4/9) (2/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10VI_2, rv10VI_3, lin3_apply, lin3_neg]) (by norm_num [rv10VI_2, rv10VI_3, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10VI_2, rv10VI_3])
    · exact cross_mem rv10VI_2 rv10VI_3 (!₂[1, 0, 0] : Space) 0 9 8 9 10 10 (1/2) (1/2) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10VI_2, rv10VI_3, lin3_apply, lin3_neg]) (by norm_num [rv10VI_2, rv10VI_3, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10VI_2, rv10VI_3])
    · exact cross_mem rv10VI_2 rv10VI_3 (!₂[1, 0, 0] : Space) 0 10 6 9 10 11 (2/9) (4/9) (1/3) (2/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10VI_2, rv10VI_3, lin3_apply, lin3_neg]) (by norm_num [rv10VI_2, rv10VI_3, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10VI_2, rv10VI_3])
    · exact cross_mem rv10VI_2 rv10VI_3 (!₂[1, 0, 0] : Space) 0 10 7 9 11 11 (2/9) (7/9) 0 (2/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10VI_2, rv10VI_3, lin3_apply, lin3_neg]) (by norm_num [rv10VI_2, rv10VI_3, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10VI_2, rv10VI_3])
    · exact cross_mem rv10VI_2 rv10VI_3 (!₂[1, 0, 0] : Space) 0 10 8 9 11 11 (1/2) (1/2) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10VI_2, rv10VI_3, lin3_apply, lin3_neg]) (by norm_num [rv10VI_2, rv10VI_3, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10VI_2, rv10VI_3])
    · exact cross_mem rv10VI_2 rv10VI_3 (!₂[1, 0, 0] : Space) 0 11 6 9 10 10 (2/3) (1/3) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10VI_2, rv10VI_3, lin3_apply, lin3_neg]) (by norm_num [rv10VI_2, rv10VI_3, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10VI_2, rv10VI_3])
    · exact cross_mem rv10VI_2 rv10VI_3 (!₂[1, 0, 0] : Space) 0 11 7 9 11 11 (2/3) (1/3) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10VI_2, rv10VI_3, lin3_apply, lin3_neg]) (by norm_num [rv10VI_2, rv10VI_3, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10VI_2, rv10VI_3])
    · exact cross_mem rv10VI_2 rv10VI_3 (!₂[1, 0, 0] : Space) 0 11 8 9 9 9 1 0 0 (1/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10VI_2, rv10VI_3, lin3_apply, lin3_neg]) (by norm_num [rv10VI_2, rv10VI_3, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10VI_2, rv10VI_3])

noncomputable def rv10VI_4 : Fin 11 → Space := ![!₂[(-3), (-1), 1], !₂[(-3), 1, (-1)], !₂[(-2), (-2), 2], !₂[(-2), 2, (-2)], !₂[(-1), (-1), 3], !₂[(-2), (-2), 1], !₂[(-2), 1, (-2)], !₂[(-1), (-1), (-1)], !₂[0, 0, 0], !₂[0, 0, 3], !₂[(-2), 2, (-1)]]

set_option maxHeartbeats 8000000 in
/-- 12 corners cut by `!₂[1, 1, 0] · z ≤ 0`: 11 corners (20 crossing segments) -/
theorem rs10VI_4 : convexHull ℝ (Set.range rv10VI_3) ∩ {z | inner ℝ (!₂[1, 1, 0] : Space) z ≤ 0} = convexHull ℝ (Set.range rv10VI_4) := by
  refine hull_cut_le rv10VI_3 rv10VI_4 _ _ (hull_cut rv10VI_3 rv10VI_4 (!₂[1, 1, 0] : Space) 0 ![true, true, true, true, true, false, true, true, true, true, true, false] ?_ ?_ ?_ ?_ ?_)
  · intro i; fin_cases i <;> norm_num [rv10VI_3, rv10VI_4, lin3_apply, lin3_neg]
  · intro i; fin_cases i <;> norm_num [rv10VI_3, rv10VI_4, lin3_apply, lin3_neg]
  · intro k; fin_cases k
    · exact ⟨mem_hull_two rv10VI_3 0 0 0 (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10VI_3, rv10VI_4]), by norm_num [rv10VI_3, rv10VI_4, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv10VI_3 1 1 0 (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10VI_3, rv10VI_4]), by norm_num [rv10VI_3, rv10VI_4, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv10VI_3 2 2 0 (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10VI_3, rv10VI_4]), by norm_num [rv10VI_3, rv10VI_4, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv10VI_3 3 3 0 (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10VI_3, rv10VI_4]), by norm_num [rv10VI_3, rv10VI_4, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv10VI_3 4 4 0 (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10VI_3, rv10VI_4]), by norm_num [rv10VI_3, rv10VI_4, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv10VI_3 6 6 0 (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10VI_3, rv10VI_4]), by norm_num [rv10VI_3, rv10VI_4, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv10VI_3 7 7 0 (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10VI_3, rv10VI_4]), by norm_num [rv10VI_3, rv10VI_4, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv10VI_3 8 8 0 (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10VI_3, rv10VI_4]), by norm_num [rv10VI_3, rv10VI_4, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv10VI_3 9 9 0 (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10VI_3, rv10VI_4]), by norm_num [rv10VI_3, rv10VI_4, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv10VI_3 10 10 0 (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10VI_3, rv10VI_4]), by norm_num [rv10VI_3, rv10VI_4, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv10VI_3 1 5 (1/2) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10VI_3, rv10VI_4]), by norm_num [rv10VI_3, rv10VI_4, lin3_apply, lin3_neg]⟩
  · intro i; fin_cases i
    · intro _; exact mem_hull_three rv10VI_4 0 0 0 1 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10VI_3, rv10VI_4])
    · intro _; exact mem_hull_three rv10VI_4 1 1 1 1 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10VI_3, rv10VI_4])
    · intro _; exact mem_hull_three rv10VI_4 2 2 2 1 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10VI_3, rv10VI_4])
    · intro _; exact mem_hull_three rv10VI_4 3 3 3 1 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10VI_3, rv10VI_4])
    · intro _; exact mem_hull_three rv10VI_4 4 4 4 1 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10VI_3, rv10VI_4])
    · intro h; exact absurd h (by decide)
    · intro _; exact mem_hull_three rv10VI_4 5 5 5 1 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10VI_3, rv10VI_4])
    · intro _; exact mem_hull_three rv10VI_4 6 6 6 1 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10VI_3, rv10VI_4])
    · intro _; exact mem_hull_three rv10VI_4 7 7 7 1 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10VI_3, rv10VI_4])
    · intro _; exact mem_hull_three rv10VI_4 8 8 8 1 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10VI_3, rv10VI_4])
    · intro _; exact mem_hull_three rv10VI_4 9 9 9 1 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10VI_3, rv10VI_4])
    · intro h; exact absurd h (by decide)
  · intro i j
    fin_cases i <;> fin_cases j <;> first | (intro hi _; exact absurd hi (by decide)) | (intro _ hj; exact absurd hj (by decide)) | (intro _ _)
    · exact cross_mem rv10VI_3 rv10VI_4 (!₂[1, 1, 0] : Space) 0 0 5 9 10 10 (1/6) (5/6) 0 (2/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10VI_3, rv10VI_4, lin3_apply, lin3_neg]) (by norm_num [rv10VI_3, rv10VI_4, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10VI_3, rv10VI_4])
    · exact cross_mem rv10VI_3 rv10VI_4 (!₂[1, 1, 0] : Space) 0 0 11 9 10 10 (5/14) (9/14) 0 (4/7) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10VI_3, rv10VI_4, lin3_apply, lin3_neg]) (by norm_num [rv10VI_3, rv10VI_4, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10VI_3, rv10VI_4])
    · exact cross_mem rv10VI_3 rv10VI_4 (!₂[1, 1, 0] : Space) 0 1 5 10 10 10 1 0 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10VI_3, rv10VI_4, lin3_apply, lin3_neg]) (by norm_num [rv10VI_3, rv10VI_4, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10VI_3, rv10VI_4])
    · exact cross_mem rv10VI_3 rv10VI_4 (!₂[1, 1, 0] : Space) 0 1 11 9 10 10 (1/10) (9/10) 0 (2/5) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10VI_3, rv10VI_4, lin3_apply, lin3_neg]) (by norm_num [rv10VI_3, rv10VI_4, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10VI_3, rv10VI_4])
    · exact cross_mem rv10VI_3 rv10VI_4 (!₂[1, 1, 0] : Space) 0 2 5 3 9 10 (1/3) (1/3) (1/3) (2/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10VI_3, rv10VI_4, lin3_apply, lin3_neg]) (by norm_num [rv10VI_3, rv10VI_4, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10VI_3, rv10VI_4])
    · exact cross_mem rv10VI_3 rv10VI_4 (!₂[1, 1, 0] : Space) 0 2 11 3 9 9 (3/7) (4/7) 0 (4/7) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10VI_3, rv10VI_4, lin3_apply, lin3_neg]) (by norm_num [rv10VI_3, rv10VI_4, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10VI_3, rv10VI_4])
    · exact cross_mem rv10VI_3 rv10VI_4 (!₂[1, 1, 0] : Space) 0 3 5 3 3 3 1 0 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10VI_3, rv10VI_4, lin3_apply, lin3_neg]) (by norm_num [rv10VI_3, rv10VI_4, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10VI_3, rv10VI_4])
    · exact cross_mem rv10VI_3 rv10VI_4 (!₂[1, 1, 0] : Space) 0 3 11 3 3 3 1 0 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10VI_3, rv10VI_4, lin3_apply, lin3_neg]) (by norm_num [rv10VI_3, rv10VI_4, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10VI_3, rv10VI_4])
    · exact cross_mem rv10VI_3 rv10VI_4 (!₂[1, 1, 0] : Space) 0 4 5 9 10 10 (1/2) (1/2) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10VI_3, rv10VI_4, lin3_apply, lin3_neg]) (by norm_num [rv10VI_3, rv10VI_4, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10VI_3, rv10VI_4])
    · exact cross_mem rv10VI_3 rv10VI_4 (!₂[1, 1, 0] : Space) 0 4 11 9 10 10 (7/10) (3/10) 0 (2/5) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10VI_3, rv10VI_4, lin3_apply, lin3_neg]) (by norm_num [rv10VI_3, rv10VI_4, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10VI_3, rv10VI_4])
    · exact cross_mem rv10VI_3 rv10VI_4 (!₂[1, 1, 0] : Space) 0 6 5 3 9 9 (2/3) (1/3) 0 (2/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10VI_3, rv10VI_4, lin3_apply, lin3_neg]) (by norm_num [rv10VI_3, rv10VI_4, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10VI_3, rv10VI_4])
    · exact cross_mem rv10VI_3 rv10VI_4 (!₂[1, 1, 0] : Space) 0 6 11 3 8 9 (3/7) (1/7) (3/7) (4/7) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10VI_3, rv10VI_4, lin3_apply, lin3_neg]) (by norm_num [rv10VI_3, rv10VI_4, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10VI_3, rv10VI_4])
    · exact cross_mem rv10VI_3 rv10VI_4 (!₂[1, 1, 0] : Space) 0 7 5 3 8 8 (5/6) (1/6) 0 (1/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10VI_3, rv10VI_4, lin3_apply, lin3_neg]) (by norm_num [rv10VI_3, rv10VI_4, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10VI_3, rv10VI_4])
    · exact cross_mem rv10VI_3 rv10VI_4 (!₂[1, 1, 0] : Space) 0 7 11 3 8 8 (3/4) (1/4) 0 (1/4) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10VI_3, rv10VI_4, lin3_apply, lin3_neg]) (by norm_num [rv10VI_3, rv10VI_4, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10VI_3, rv10VI_4])
    · exact cross_mem rv10VI_3 rv10VI_4 (!₂[1, 1, 0] : Space) 0 8 5 3 8 8 (1/2) (1/2) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10VI_3, rv10VI_4, lin3_apply, lin3_neg]) (by norm_num [rv10VI_3, rv10VI_4, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10VI_3, rv10VI_4])
    · exact cross_mem rv10VI_3 rv10VI_4 (!₂[1, 1, 0] : Space) 0 8 11 3 8 8 (3/10) (7/10) 0 (2/5) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10VI_3, rv10VI_4, lin3_apply, lin3_neg]) (by norm_num [rv10VI_3, rv10VI_4, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10VI_3, rv10VI_4])
    · exact cross_mem rv10VI_3 rv10VI_4 (!₂[1, 1, 0] : Space) 0 9 5 8 8 8 1 0 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10VI_3, rv10VI_4, lin3_apply, lin3_neg]) (by norm_num [rv10VI_3, rv10VI_4, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10VI_3, rv10VI_4])
    · exact cross_mem rv10VI_3 rv10VI_4 (!₂[1, 1, 0] : Space) 0 9 11 8 8 8 1 0 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10VI_3, rv10VI_4, lin3_apply, lin3_neg]) (by norm_num [rv10VI_3, rv10VI_4, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10VI_3, rv10VI_4])
    · exact cross_mem rv10VI_3 rv10VI_4 (!₂[1, 1, 0] : Space) 0 10 5 9 9 9 1 0 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10VI_3, rv10VI_4, lin3_apply, lin3_neg]) (by norm_num [rv10VI_3, rv10VI_4, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10VI_3, rv10VI_4])
    · exact cross_mem rv10VI_3 rv10VI_4 (!₂[1, 1, 0] : Space) 0 10 11 9 9 9 1 0 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10VI_3, rv10VI_4, lin3_apply, lin3_neg]) (by norm_num [rv10VI_3, rv10VI_4, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10VI_3, rv10VI_4])

noncomputable def rv10VI_5 : Fin 11 → Space := ![!₂[(-3), (-1), 1], !₂[(-3), 1, (-1)], !₂[(-2), (-2), 2], !₂[(-2), 2, (-2)], !₂[(-2), (-2), 1], !₂[(-2), 1, (-2)], !₂[(-1), (-1), (-1)], !₂[0, 0, 0], !₂[(-2), 2, (-1)], !₂[(-2), (-1), 2], !₂[(-1), 1, 1]]

set_option maxHeartbeats 8000000 in
/-- 11 corners cut by `!₂[1, 0, 1] · z ≤ 0`: 11 corners (18 crossing segments) -/
theorem rs10VI_5 : convexHull ℝ (Set.range rv10VI_4) ∩ {z | inner ℝ (!₂[1, 0, 1] : Space) z ≤ 0} = convexHull ℝ (Set.range rv10VI_5) := by
  refine hull_cut_le rv10VI_4 rv10VI_5 _ _ (hull_cut rv10VI_4 rv10VI_5 (!₂[1, 0, 1] : Space) 0 ![true, true, true, true, false, true, true, true, true, false, true] ?_ ?_ ?_ ?_ ?_)
  · intro i; fin_cases i <;> norm_num [rv10VI_4, rv10VI_5, lin3_apply, lin3_neg]
  · intro i; fin_cases i <;> norm_num [rv10VI_4, rv10VI_5, lin3_apply, lin3_neg]
  · intro k; fin_cases k
    · exact ⟨mem_hull_two rv10VI_4 0 0 0 (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10VI_4, rv10VI_5]), by norm_num [rv10VI_4, rv10VI_5, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv10VI_4 1 1 0 (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10VI_4, rv10VI_5]), by norm_num [rv10VI_4, rv10VI_5, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv10VI_4 2 2 0 (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10VI_4, rv10VI_5]), by norm_num [rv10VI_4, rv10VI_5, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv10VI_4 3 3 0 (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10VI_4, rv10VI_5]), by norm_num [rv10VI_4, rv10VI_5, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv10VI_4 5 5 0 (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10VI_4, rv10VI_5]), by norm_num [rv10VI_4, rv10VI_5, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv10VI_4 6 6 0 (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10VI_4, rv10VI_5]), by norm_num [rv10VI_4, rv10VI_5, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv10VI_4 7 7 0 (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10VI_4, rv10VI_5]), by norm_num [rv10VI_4, rv10VI_5, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv10VI_4 8 8 0 (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10VI_4, rv10VI_5]), by norm_num [rv10VI_4, rv10VI_5, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv10VI_4 10 10 0 (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10VI_4, rv10VI_5]), by norm_num [rv10VI_4, rv10VI_5, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv10VI_4 0 4 (1/2) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10VI_4, rv10VI_5]), by norm_num [rv10VI_4, rv10VI_5, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv10VI_4 10 9 (1/2) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10VI_4, rv10VI_5]), by norm_num [rv10VI_4, rv10VI_5, lin3_apply, lin3_neg]⟩
  · intro i; fin_cases i
    · intro _; exact mem_hull_three rv10VI_5 0 0 0 1 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10VI_4, rv10VI_5])
    · intro _; exact mem_hull_three rv10VI_5 1 1 1 1 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10VI_4, rv10VI_5])
    · intro _; exact mem_hull_three rv10VI_5 2 2 2 1 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10VI_4, rv10VI_5])
    · intro _; exact mem_hull_three rv10VI_5 3 3 3 1 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10VI_4, rv10VI_5])
    · intro h; exact absurd h (by decide)
    · intro _; exact mem_hull_three rv10VI_5 4 4 4 1 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10VI_4, rv10VI_5])
    · intro _; exact mem_hull_three rv10VI_5 5 5 5 1 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10VI_4, rv10VI_5])
    · intro _; exact mem_hull_three rv10VI_5 6 6 6 1 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10VI_4, rv10VI_5])
    · intro _; exact mem_hull_three rv10VI_5 7 7 7 1 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10VI_4, rv10VI_5])
    · intro h; exact absurd h (by decide)
    · intro _; exact mem_hull_three rv10VI_5 8 8 8 1 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10VI_4, rv10VI_5])
  · intro i j
    fin_cases i <;> fin_cases j <;> first | (intro hi _; exact absurd hi (by decide)) | (intro _ hj; exact absurd hj (by decide)) | (intro _ _)
    · exact cross_mem rv10VI_4 rv10VI_5 (!₂[1, 0, 1] : Space) 0 0 4 9 9 9 1 0 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10VI_4, rv10VI_5, lin3_apply, lin3_neg]) (by norm_num [rv10VI_4, rv10VI_5, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10VI_4, rv10VI_5])
    · exact cross_mem rv10VI_4 rv10VI_5 (!₂[1, 0, 1] : Space) 0 0 9 9 10 10 (4/5) (1/5) 0 (2/5) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10VI_4, rv10VI_5, lin3_apply, lin3_neg]) (by norm_num [rv10VI_4, rv10VI_5, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10VI_4, rv10VI_5])
    · exact cross_mem rv10VI_4 rv10VI_5 (!₂[1, 0, 1] : Space) 0 1 4 9 10 10 (2/3) (1/3) 0 (2/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10VI_4, rv10VI_5, lin3_apply, lin3_neg]) (by norm_num [rv10VI_4, rv10VI_5, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10VI_4, rv10VI_5])
    · exact cross_mem rv10VI_4 rv10VI_5 (!₂[1, 0, 1] : Space) 0 1 9 9 10 10 (2/7) (5/7) 0 (4/7) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10VI_4, rv10VI_5, lin3_apply, lin3_neg]) (by norm_num [rv10VI_4, rv10VI_5, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10VI_4, rv10VI_5])
    · exact cross_mem rv10VI_4 rv10VI_5 (!₂[1, 0, 1] : Space) 0 2 4 2 2 2 1 0 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10VI_4, rv10VI_5, lin3_apply, lin3_neg]) (by norm_num [rv10VI_4, rv10VI_5, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10VI_4, rv10VI_5])
    · exact cross_mem rv10VI_4 rv10VI_5 (!₂[1, 0, 1] : Space) 0 2 9 2 2 2 1 0 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10VI_4, rv10VI_5, lin3_apply, lin3_neg]) (by norm_num [rv10VI_4, rv10VI_5, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10VI_4, rv10VI_5])
    · exact cross_mem rv10VI_4 rv10VI_5 (!₂[1, 0, 1] : Space) 0 3 4 2 10 10 (1/3) (2/3) 0 (2/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10VI_4, rv10VI_5, lin3_apply, lin3_neg]) (by norm_num [rv10VI_4, rv10VI_5, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10VI_4, rv10VI_5])
    · exact cross_mem rv10VI_4 rv10VI_5 (!₂[1, 0, 1] : Space) 0 3 9 7 10 10 (1/7) (6/7) 0 (4/7) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10VI_4, rv10VI_5, lin3_apply, lin3_neg]) (by norm_num [rv10VI_4, rv10VI_5, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10VI_4, rv10VI_5])
    · exact cross_mem rv10VI_4 rv10VI_5 (!₂[1, 0, 1] : Space) 0 5 4 2 7 7 (5/6) (1/6) 0 (1/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10VI_4, rv10VI_5, lin3_apply, lin3_neg]) (by norm_num [rv10VI_4, rv10VI_5, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10VI_4, rv10VI_5])
    · exact cross_mem rv10VI_4 rv10VI_5 (!₂[1, 0, 1] : Space) 0 5 9 2 7 7 (3/4) (1/4) 0 (1/4) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10VI_4, rv10VI_5, lin3_apply, lin3_neg]) (by norm_num [rv10VI_4, rv10VI_5, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10VI_4, rv10VI_5])
    · exact cross_mem rv10VI_4 rv10VI_5 (!₂[1, 0, 1] : Space) 0 6 4 2 7 10 (5/12) (1/12) (1/2) (2/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10VI_4, rv10VI_5, lin3_apply, lin3_neg]) (by norm_num [rv10VI_4, rv10VI_5, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10VI_4, rv10VI_5])
    · exact cross_mem rv10VI_4 rv10VI_5 (!₂[1, 0, 1] : Space) 0 6 9 2 7 10 (3/28) (1/4) (9/14) (4/7) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10VI_4, rv10VI_5, lin3_apply, lin3_neg]) (by norm_num [rv10VI_4, rv10VI_5, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10VI_4, rv10VI_5])
    · exact cross_mem rv10VI_4 rv10VI_5 (!₂[1, 0, 1] : Space) 0 7 4 2 7 7 (1/2) (1/2) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10VI_4, rv10VI_5, lin3_apply, lin3_neg]) (by norm_num [rv10VI_4, rv10VI_5, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10VI_4, rv10VI_5])
    · exact cross_mem rv10VI_4 rv10VI_5 (!₂[1, 0, 1] : Space) 0 7 9 2 7 7 (3/10) (7/10) 0 (2/5) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10VI_4, rv10VI_5, lin3_apply, lin3_neg]) (by norm_num [rv10VI_4, rv10VI_5, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10VI_4, rv10VI_5])
    · exact cross_mem rv10VI_4 rv10VI_5 (!₂[1, 0, 1] : Space) 0 8 4 7 7 7 1 0 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10VI_4, rv10VI_5, lin3_apply, lin3_neg]) (by norm_num [rv10VI_4, rv10VI_5, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10VI_4, rv10VI_5])
    · exact cross_mem rv10VI_4 rv10VI_5 (!₂[1, 0, 1] : Space) 0 8 9 7 7 7 1 0 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10VI_4, rv10VI_5, lin3_apply, lin3_neg]) (by norm_num [rv10VI_4, rv10VI_5, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10VI_4, rv10VI_5])
    · exact cross_mem rv10VI_4 rv10VI_5 (!₂[1, 0, 1] : Space) 0 10 4 9 10 10 (2/5) (3/5) 0 (3/5) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10VI_4, rv10VI_5, lin3_apply, lin3_neg]) (by norm_num [rv10VI_4, rv10VI_5, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10VI_4, rv10VI_5])
    · exact cross_mem rv10VI_4 rv10VI_5 (!₂[1, 0, 1] : Space) 0 10 9 10 10 10 1 0 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10VI_4, rv10VI_5, lin3_apply, lin3_neg]) (by norm_num [rv10VI_4, rv10VI_5, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10VI_4, rv10VI_5])

theorem rc10VI : cell16 ∩ orbitCone a3u6 = cell16 ∩ {z | inner ℝ (!₂[1, -1, 0] : Space) z ≤ 0} ∩ {z | inner ℝ (!₂[1, 0, -1] : Space) z ≤ 0} ∩ {z | inner ℝ (!₂[1, 0, 0] : Space) z ≤ 0} ∩ {z | inner ℝ (!₂[1, 1, 0] : Space) z ≤ 0} ∩ {z | inner ℝ (!₂[1, 0, 1] : Space) z ≤ 0} := by
  ext z
  constructor
  · rintro ⟨h, hc⟩
    have c1 := hc 1
    have c2 := hc 2
    have c3 := hc 3
    have c4 := hc 4
    have c5 := hc 5
    simp only [a3u6, inner3] at c1 c2 c3 c4 c5
    simp at c1 c2 c3 c4 c5
    refine ⟨⟨⟨⟨⟨h, ?_⟩, ?_⟩, ?_⟩, ?_⟩, ?_⟩ <;> (show inner ℝ _ z ≤ 0; rw [inner3]; simp; linarith)
  · rintro ⟨⟨⟨⟨⟨h, h1⟩, h2⟩, h3⟩, h4⟩, h5⟩
    simp only [mem_ofPred_eq, inner3] at h1 h2 h3 h4 h5
    simp at h1 h2 h3 h4 h5
    refine ⟨h, fun k => ?_⟩
    fin_cases k <;> simp [a3u6, inner3] <;> linarith

/-- 10-VI: the piece is the hull of its 11 corners -/
theorem area3_10VI_hull : cell16 ∩ orbitCone a3u6 = convexHull ℝ (Set.range rv10VI_5) := by
  rw [rc10VI, rp10VI, rs10VI_1, rs10VI_2, rs10VI_3, rs10VI_4, rs10VI_5]

set_option maxHeartbeats 8000000 in
/-- **Goldberg's row of 10-VI**: 11 corners, 10 faces, 19 edges, formula 244-56 -/
theorem area3_10VI_row :
    Octahedra.FaceData (cell16 ∩ orbitCone a3u6) 11 10 19 [(5, 2), (4, 4), (3, 4)] [(4, 5), (3, 6)] := by
  refine faceData_of_slack ![!₂[(-3), (-1), 1], !₂[(-3), 1, (-1)], !₂[(-2), (-2), 2], !₂[(-2), 2, (-2)], !₂[(-2), (-2), 1], !₂[(-2), 1, (-2)], !₂[(-1), (-1), (-1)], !₂[0, 0, 0], !₂[(-2), 2, (-1)], !₂[(-2), (-1), 2], !₂[(-1), 1, 1]]
    ![(!₂[(-1), (-1), (-1)], 3), (!₂[(-1), (-1), 0], 4), (!₂[(-1), 0, (-1)], 4), (!₂[(-1), 0, 1], 4), (!₂[(-1), 1, 0], 4), (!₂[(-1), 1, 1], 3), (!₂[1, (-1), 0], 0), (!₂[1, 0, (-1)], 0), (!₂[1, 0, 1], 0), (!₂[1, 1, 0], 0)]
    ![![true, true, false, true, false, true, false, false, false, false], ![true, false, true, false, true, true, false, false, false, false], ![false, true, false, true, false, false, true, false, true, false], ![false, false, true, false, true, false, false, true, false, true], ![true, true, false, false, false, false, true, false, false, false], ![true, false, true, false, false, false, false, true, false, false], ![true, false, false, false, false, false, true, true, false, false], ![false, false, false, false, false, false, true, true, true, true], ![false, false, false, false, true, true, false, false, false, true], ![false, false, false, true, false, true, false, false, true, false], ![false, false, false, false, false, true, false, false, true, true]]
    ![![0, 0, 2, 0, 2, 0, 2, 4, 2, 4], ![0, 2, 0, 2, 0, 0, 4, 2, 4, 2], ![1, 0, 4, 0, 4, 1, 0, 4, 0, 4], ![1, 4, 0, 4, 0, 1, 4, 0, 4, 0], ![0, 0, 3, 1, 4, 2, 0, 3, 1, 4], ![0, 3, 0, 4, 1, 2, 3, 0, 4, 1], ![0, 2, 2, 4, 4, 4, 0, 0, 2, 2], ![3, 4, 4, 4, 4, 3, 0, 0, 0, 0], ![2, 4, 1, 3, 0, 0, 4, 1, 3, 0], ![2, 1, 4, 0, 3, 0, 1, 4, 0, 3], ![4, 4, 4, 2, 2, 0, 2, 2, 0, 0]]
    ![(0, 1, 4, 5, 1), (0, 2, 4, 3, 0), (1, 3, 5, 4, 0), (0, 2, 9, 1, 0), (1, 3, 8, 2, 0), (0, 1, 8, 0, 1), (2, 4, 6, 1, 3), (3, 5, 6, 2, 4), (2, 7, 9, 6, 1), (3, 7, 8, 7, 2)] (area3_10VI_hull.trans rfl) ?_ (by decide) (by decide) (by decide) (by decide)
  intro i j
  fin_cases i <;> fin_cases j
  · show inner ℝ (!₂[(-1), (-1), (-1)] : Space) (!₂[(-3), (-1), 1] : Space) + 0 = 3 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), (-1), 0] : Space) (!₂[(-3), (-1), 1] : Space) + 0 = 4 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), 0, (-1)] : Space) (!₂[(-3), (-1), 1] : Space) + 2 = 4 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 0, 1] : Space) (!₂[(-3), (-1), 1] : Space) + 0 = 4 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), 1, 0] : Space) (!₂[(-3), (-1), 1] : Space) + 2 = 4 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, 1] : Space) (!₂[(-3), (-1), 1] : Space) + 0 = 3 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, (-1), 0] : Space) (!₂[(-3), (-1), 1] : Space) + 2 = 0 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 0, (-1)] : Space) (!₂[(-3), (-1), 1] : Space) + 4 = 0 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 0, 1] : Space) (!₂[(-3), (-1), 1] : Space) + 2 = 0 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 1, 0] : Space) (!₂[(-3), (-1), 1] : Space) + 4 = 0 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-1), (-1)] : Space) (!₂[(-3), 1, (-1)] : Space) + 0 = 3 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), (-1), 0] : Space) (!₂[(-3), 1, (-1)] : Space) + 2 = 4 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 0, (-1)] : Space) (!₂[(-3), 1, (-1)] : Space) + 0 = 4 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), 0, 1] : Space) (!₂[(-3), 1, (-1)] : Space) + 2 = 4 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, 0] : Space) (!₂[(-3), 1, (-1)] : Space) + 0 = 4 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), 1, 1] : Space) (!₂[(-3), 1, (-1)] : Space) + 0 = 3 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, (-1), 0] : Space) (!₂[(-3), 1, (-1)] : Space) + 4 = 0 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 0, (-1)] : Space) (!₂[(-3), 1, (-1)] : Space) + 2 = 0 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 0, 1] : Space) (!₂[(-3), 1, (-1)] : Space) + 4 = 0 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 1, 0] : Space) (!₂[(-3), 1, (-1)] : Space) + 2 = 0 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-1), (-1)] : Space) (!₂[(-2), (-2), 2] : Space) + 1 = 3 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-1), 0] : Space) (!₂[(-2), (-2), 2] : Space) + 0 = 4 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), 0, (-1)] : Space) (!₂[(-2), (-2), 2] : Space) + 4 = 4 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 0, 1] : Space) (!₂[(-2), (-2), 2] : Space) + 0 = 4 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), 1, 0] : Space) (!₂[(-2), (-2), 2] : Space) + 4 = 4 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, 1] : Space) (!₂[(-2), (-2), 2] : Space) + 1 = 3 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 0] : Space) (!₂[(-2), (-2), 2] : Space) + 0 = 0 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, 0, (-1)] : Space) (!₂[(-2), (-2), 2] : Space) + 4 = 0 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 0, 1] : Space) (!₂[(-2), (-2), 2] : Space) + 0 = 0 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, 1, 0] : Space) (!₂[(-2), (-2), 2] : Space) + 4 = 0 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-1), (-1)] : Space) (!₂[(-2), 2, (-2)] : Space) + 1 = 3 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-1), 0] : Space) (!₂[(-2), 2, (-2)] : Space) + 4 = 4 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 0, (-1)] : Space) (!₂[(-2), 2, (-2)] : Space) + 0 = 4 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), 0, 1] : Space) (!₂[(-2), 2, (-2)] : Space) + 4 = 4 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, 0] : Space) (!₂[(-2), 2, (-2)] : Space) + 0 = 4 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), 1, 1] : Space) (!₂[(-2), 2, (-2)] : Space) + 1 = 3 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 0] : Space) (!₂[(-2), 2, (-2)] : Space) + 4 = 0 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 0, (-1)] : Space) (!₂[(-2), 2, (-2)] : Space) + 0 = 0 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, 0, 1] : Space) (!₂[(-2), 2, (-2)] : Space) + 4 = 0 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 1, 0] : Space) (!₂[(-2), 2, (-2)] : Space) + 0 = 0 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), (-1), (-1)] : Space) (!₂[(-2), (-2), 1] : Space) + 0 = 3 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), (-1), 0] : Space) (!₂[(-2), (-2), 1] : Space) + 0 = 4 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), 0, (-1)] : Space) (!₂[(-2), (-2), 1] : Space) + 3 = 4 ∧ (0:ℝ) < 3
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 0, 1] : Space) (!₂[(-2), (-2), 1] : Space) + 1 = 4 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, 0] : Space) (!₂[(-2), (-2), 1] : Space) + 4 = 4 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, 1] : Space) (!₂[(-2), (-2), 1] : Space) + 2 = 3 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 0] : Space) (!₂[(-2), (-2), 1] : Space) + 0 = 0 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, 0, (-1)] : Space) (!₂[(-2), (-2), 1] : Space) + 3 = 0 ∧ (0:ℝ) < 3
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 0, 1] : Space) (!₂[(-2), (-2), 1] : Space) + 1 = 0 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 1, 0] : Space) (!₂[(-2), (-2), 1] : Space) + 4 = 0 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-1), (-1)] : Space) (!₂[(-2), 1, (-2)] : Space) + 0 = 3 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), (-1), 0] : Space) (!₂[(-2), 1, (-2)] : Space) + 3 = 4 ∧ (0:ℝ) < 3
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 0, (-1)] : Space) (!₂[(-2), 1, (-2)] : Space) + 0 = 4 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), 0, 1] : Space) (!₂[(-2), 1, (-2)] : Space) + 4 = 4 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, 0] : Space) (!₂[(-2), 1, (-2)] : Space) + 1 = 4 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, 1] : Space) (!₂[(-2), 1, (-2)] : Space) + 2 = 3 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 0] : Space) (!₂[(-2), 1, (-2)] : Space) + 3 = 0 ∧ (0:ℝ) < 3
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 0, (-1)] : Space) (!₂[(-2), 1, (-2)] : Space) + 0 = 0 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, 0, 1] : Space) (!₂[(-2), 1, (-2)] : Space) + 4 = 0 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 1, 0] : Space) (!₂[(-2), 1, (-2)] : Space) + 1 = 0 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-1), (-1)] : Space) (!₂[(-1), (-1), (-1)] : Space) + 0 = 3 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), (-1), 0] : Space) (!₂[(-1), (-1), (-1)] : Space) + 2 = 4 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 0, (-1)] : Space) (!₂[(-1), (-1), (-1)] : Space) + 2 = 4 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 0, 1] : Space) (!₂[(-1), (-1), (-1)] : Space) + 4 = 4 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, 0] : Space) (!₂[(-1), (-1), (-1)] : Space) + 4 = 4 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, 1] : Space) (!₂[(-1), (-1), (-1)] : Space) + 4 = 3 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 0] : Space) (!₂[(-1), (-1), (-1)] : Space) + 0 = 0 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, 0, (-1)] : Space) (!₂[(-1), (-1), (-1)] : Space) + 0 = 0 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, 0, 1] : Space) (!₂[(-1), (-1), (-1)] : Space) + 2 = 0 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 1, 0] : Space) (!₂[(-1), (-1), (-1)] : Space) + 2 = 0 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-1), (-1)] : Space) (!₂[0, 0, 0] : Space) + 3 = 3 ∧ (0:ℝ) < 3
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-1), 0] : Space) (!₂[0, 0, 0] : Space) + 4 = 4 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 0, (-1)] : Space) (!₂[0, 0, 0] : Space) + 4 = 4 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 0, 1] : Space) (!₂[0, 0, 0] : Space) + 4 = 4 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, 0] : Space) (!₂[0, 0, 0] : Space) + 4 = 4 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, 1] : Space) (!₂[0, 0, 0] : Space) + 3 = 3 ∧ (0:ℝ) < 3
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 0] : Space) (!₂[0, 0, 0] : Space) + 0 = 0 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, 0, (-1)] : Space) (!₂[0, 0, 0] : Space) + 0 = 0 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, 0, 1] : Space) (!₂[0, 0, 0] : Space) + 0 = 0 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, 1, 0] : Space) (!₂[0, 0, 0] : Space) + 0 = 0 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), (-1), (-1)] : Space) (!₂[(-2), 2, (-1)] : Space) + 2 = 3 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-1), 0] : Space) (!₂[(-2), 2, (-1)] : Space) + 4 = 4 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 0, (-1)] : Space) (!₂[(-2), 2, (-1)] : Space) + 1 = 4 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 0, 1] : Space) (!₂[(-2), 2, (-1)] : Space) + 3 = 4 ∧ (0:ℝ) < 3
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, 0] : Space) (!₂[(-2), 2, (-1)] : Space) + 0 = 4 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), 1, 1] : Space) (!₂[(-2), 2, (-1)] : Space) + 0 = 3 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, (-1), 0] : Space) (!₂[(-2), 2, (-1)] : Space) + 4 = 0 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 0, (-1)] : Space) (!₂[(-2), 2, (-1)] : Space) + 1 = 0 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 0, 1] : Space) (!₂[(-2), 2, (-1)] : Space) + 3 = 0 ∧ (0:ℝ) < 3
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 1, 0] : Space) (!₂[(-2), 2, (-1)] : Space) + 0 = 0 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), (-1), (-1)] : Space) (!₂[(-2), (-1), 2] : Space) + 2 = 3 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-1), 0] : Space) (!₂[(-2), (-1), 2] : Space) + 1 = 4 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 0, (-1)] : Space) (!₂[(-2), (-1), 2] : Space) + 4 = 4 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 0, 1] : Space) (!₂[(-2), (-1), 2] : Space) + 0 = 4 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), 1, 0] : Space) (!₂[(-2), (-1), 2] : Space) + 3 = 4 ∧ (0:ℝ) < 3
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, 1] : Space) (!₂[(-2), (-1), 2] : Space) + 0 = 3 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, (-1), 0] : Space) (!₂[(-2), (-1), 2] : Space) + 1 = 0 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 0, (-1)] : Space) (!₂[(-2), (-1), 2] : Space) + 4 = 0 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 0, 1] : Space) (!₂[(-2), (-1), 2] : Space) + 0 = 0 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, 1, 0] : Space) (!₂[(-2), (-1), 2] : Space) + 3 = 0 ∧ (0:ℝ) < 3
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-1), (-1)] : Space) (!₂[(-1), 1, 1] : Space) + 4 = 3 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-1), 0] : Space) (!₂[(-1), 1, 1] : Space) + 4 = 4 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 0, (-1)] : Space) (!₂[(-1), 1, 1] : Space) + 4 = 4 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 0, 1] : Space) (!₂[(-1), 1, 1] : Space) + 2 = 4 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, 0] : Space) (!₂[(-1), 1, 1] : Space) + 2 = 4 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, 1] : Space) (!₂[(-1), 1, 1] : Space) + 0 = 3 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, (-1), 0] : Space) (!₂[(-1), 1, 1] : Space) + 2 = 0 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 0, (-1)] : Space) (!₂[(-1), 1, 1] : Space) + 2 = 0 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 0, 1] : Space) (!₂[(-1), 1, 1] : Space) + 0 = 0 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, 1, 0] : Space) (!₂[(-1), 1, 1] : Space) + 0 = 0 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩

#print axioms area3_10VI_row

end GoldbergRevisited
