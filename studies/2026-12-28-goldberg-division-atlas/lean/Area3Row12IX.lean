import Area3Instances
import GoldbergRevisited.P4FamCert
/-!
# Area 3 (29 Dec 2026): Goldberg's row of 12-IX in Lean

Written by `scripts/area3_gen_rows.py` of the atlas study. The third of 16-I of `area3_12IX` at `t = 1/6` (one member of the family; the row holds on a range of `t`).
The piece is proved equal to the convex hull of its listed corners (`area3_12IX_hull`: the parent cut by one plane at a time,
`hull_cut` of the Part IV library), and the row (corners, faces, edges, faces by number of corners, corners by number of
faces) is `Octahedra.FaceData` by `faceData_of_slack` (`area3_12IX_row`). With Claude (Anthropic).
-/
namespace GoldbergRevisited
open Set

noncomputable def rv12IX_0 : Fin 16 → Space := ![!₂[(-3), (-1), 1], !₂[(-3), 1, (-1)], !₂[(-2), (-2), 2], !₂[(-2), 2, (-2)], !₂[(-1), (-3), 1], !₂[(-1), (-1), 3], !₂[(-1), 1, (-3)], !₂[(-1), 3, (-1)], !₂[1, (-3), (-1)], !₂[1, (-1), (-3)], !₂[1, 1, 3], !₂[1, 3, 1], !₂[2, (-2), (-2)], !₂[2, 2, 2], !₂[3, (-1), (-1)], !₂[3, 1, 1]]

theorem rp12IX : cell16 = convexHull ℝ (Set.range rv12IX_0) := by
  simp only [cell16, cell16Pts, rv12IX_0, Matrix.range_cons, Matrix.range_empty, Set.union_empty, Set.singleton_union]

noncomputable def rv12IX_1 : Fin 13 → Space := ![!₂[(-3), (-1), 1], !₂[(-2), (-2), 2], !₂[(-1), (-3), 1], !₂[(-1), (-1), 3], !₂[1, (-3), (-1)], !₂[1, 1, 3], !₂[2, 2, 2], !₂[(-3), (3/7), (-3/7)], !₂[1, (-17/7), (-11/7)], !₂[1, (15/7), (13/7)], !₂[(3/2), (-5/2), (-3/2)], !₂[2, (-2), (-1)], !₂[(13/5), 1, (7/5)]]

set_option maxHeartbeats 8000000 in
/-- 16 corners cut by `!₂[-1/2, -3/2, 2] · z ≥ 0`: 13 corners (63 crossing segments) -/
theorem rs12IX_1 : convexHull ℝ (Set.range rv12IX_0) ∩ {z | 0 ≤ inner ℝ (!₂[-1/2, -3/2, 2] : Space) z} = convexHull ℝ (Set.range rv12IX_1) := by
  refine hull_cut_ge rv12IX_0 rv12IX_1 _ (hull_cut rv12IX_0 rv12IX_1 (-(!₂[-1/2, -3/2, 2] : Space)) 0 ![true, false, true, false, true, true, false, false, true, false, true, false, false, true, false, false] ?_ ?_ ?_ ?_ ?_)
  · intro i; fin_cases i <;> norm_num [rv12IX_0, rv12IX_1, lin3_apply, lin3_neg]
  · intro i; fin_cases i <;> norm_num [rv12IX_0, rv12IX_1, lin3_apply, lin3_neg]
  · intro k; fin_cases k
    · exact ⟨mem_hull_two rv12IX_0 0 0 0 (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv12IX_0, rv12IX_1]), by norm_num [rv12IX_0, rv12IX_1, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv12IX_0 2 2 0 (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv12IX_0, rv12IX_1]), by norm_num [rv12IX_0, rv12IX_1, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv12IX_0 4 4 0 (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv12IX_0, rv12IX_1]), by norm_num [rv12IX_0, rv12IX_1, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv12IX_0 5 5 0 (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv12IX_0, rv12IX_1]), by norm_num [rv12IX_0, rv12IX_1, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv12IX_0 8 8 0 (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv12IX_0, rv12IX_1]), by norm_num [rv12IX_0, rv12IX_1, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv12IX_0 10 10 0 (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv12IX_0, rv12IX_1]), by norm_num [rv12IX_0, rv12IX_1, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv12IX_0 13 13 0 (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv12IX_0, rv12IX_1]), by norm_num [rv12IX_0, rv12IX_1, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv12IX_0 0 1 (5/7) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv12IX_0, rv12IX_1]), by norm_num [rv12IX_0, rv12IX_1, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv12IX_0 8 9 (2/7) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv12IX_0, rv12IX_1]), by norm_num [rv12IX_0, rv12IX_1, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv12IX_0 10 11 (4/7) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv12IX_0, rv12IX_1]), by norm_num [rv12IX_0, rv12IX_1, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv12IX_0 8 12 (1/2) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv12IX_0, rv12IX_1]), by norm_num [rv12IX_0, rv12IX_1, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv12IX_0 8 14 (1/2) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv12IX_0, rv12IX_1]), by norm_num [rv12IX_0, rv12IX_1, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv12IX_0 10 15 (4/5) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv12IX_0, rv12IX_1]), by norm_num [rv12IX_0, rv12IX_1, lin3_apply, lin3_neg]⟩
  · intro i; fin_cases i
    · intro _; exact mem_hull_three rv12IX_1 0 0 0 1 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv12IX_0, rv12IX_1])
    · intro h; exact absurd h (by decide)
    · intro _; exact mem_hull_three rv12IX_1 1 1 1 1 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv12IX_0, rv12IX_1])
    · intro h; exact absurd h (by decide)
    · intro _; exact mem_hull_three rv12IX_1 2 2 2 1 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv12IX_0, rv12IX_1])
    · intro _; exact mem_hull_three rv12IX_1 3 3 3 1 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv12IX_0, rv12IX_1])
    · intro h; exact absurd h (by decide)
    · intro h; exact absurd h (by decide)
    · intro _; exact mem_hull_three rv12IX_1 4 4 4 1 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv12IX_0, rv12IX_1])
    · intro h; exact absurd h (by decide)
    · intro _; exact mem_hull_three rv12IX_1 5 5 5 1 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv12IX_0, rv12IX_1])
    · intro h; exact absurd h (by decide)
    · intro h; exact absurd h (by decide)
    · intro _; exact mem_hull_three rv12IX_1 6 6 6 1 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv12IX_0, rv12IX_1])
    · intro h; exact absurd h (by decide)
    · intro h; exact absurd h (by decide)
  · intro i j
    fin_cases i <;> fin_cases j <;> first | (intro hi _; exact absurd hi (by decide)) | (intro _ hj; exact absurd hj (by decide)) | (intro _ _)
    · exact cross_mem rv12IX_0 rv12IX_1 (-(!₂[-1/2, -3/2, 2] : Space)) 0 0 1 7 7 7 1 0 0 (5/7) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12IX_0, rv12IX_1, lin3_apply, lin3_neg]) (by norm_num [rv12IX_0, rv12IX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12IX_0, rv12IX_1])
    · exact cross_mem rv12IX_0 rv12IX_1 (-(!₂[-1/2, -3/2, 2] : Space)) 0 0 3 6 7 8 (5/99) (89/99) (5/99) (5/11) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12IX_0, rv12IX_1, lin3_apply, lin3_neg]) (by norm_num [rv12IX_0, rv12IX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12IX_0, rv12IX_1])
    · exact cross_mem rv12IX_0 rv12IX_1 (-(!₂[-1/2, -3/2, 2] : Space)) 0 0 6 7 8 8 (19/24) (5/24) 0 (5/12) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12IX_0, rv12IX_1, lin3_apply, lin3_neg]) (by norm_num [rv12IX_0, rv12IX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12IX_0, rv12IX_1])
    · exact cross_mem rv12IX_0 rv12IX_1 (-(!₂[-1/2, -3/2, 2] : Space)) 0 0 7 7 9 9 (17/22) (5/22) 0 (5/11) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12IX_0, rv12IX_1, lin3_apply, lin3_neg]) (by norm_num [rv12IX_0, rv12IX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12IX_0, rv12IX_1])
    · exact cross_mem rv12IX_0 rv12IX_1 (-(!₂[-1/2, -3/2, 2] : Space)) 0 0 9 7 8 8 (1/2) (1/2) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12IX_0, rv12IX_1, lin3_apply, lin3_neg]) (by norm_num [rv12IX_0, rv12IX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12IX_0, rv12IX_1])
    · exact cross_mem rv12IX_0 rv12IX_1 (-(!₂[-1/2, -3/2, 2] : Space)) 0 0 11 7 9 9 (3/8) (5/8) 0 (5/8) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12IX_0, rv12IX_1, lin3_apply, lin3_neg]) (by norm_num [rv12IX_0, rv12IX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12IX_0, rv12IX_1])
    · exact cross_mem rv12IX_0 rv12IX_1 (-(!₂[-1/2, -3/2, 2] : Space)) 0 0 12 6 7 8 (5/63) (8/63) (50/63) (5/7) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12IX_0, rv12IX_1, lin3_apply, lin3_neg]) (by norm_num [rv12IX_0, rv12IX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12IX_0, rv12IX_1])
    · exact cross_mem rv12IX_0 rv12IX_1 (-(!₂[-1/2, -3/2, 2] : Space)) 0 0 14 6 7 8 (20/63) (1/126) (85/126) (5/7) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12IX_0, rv12IX_1, lin3_apply, lin3_neg]) (by norm_num [rv12IX_0, rv12IX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12IX_0, rv12IX_1])
    · exact cross_mem rv12IX_0 rv12IX_1 (-(!₂[-1/2, -3/2, 2] : Space)) 0 0 15 6 11 11 (2/3) (1/3) 0 (5/6) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12IX_0, rv12IX_1, lin3_apply, lin3_neg]) (by norm_num [rv12IX_0, rv12IX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12IX_0, rv12IX_1])
    · exact cross_mem rv12IX_0 rv12IX_1 (-(!₂[-1/2, -3/2, 2] : Space)) 0 2 1 6 7 8 (1/45) (43/45) (1/45) (4/5) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12IX_0, rv12IX_1, lin3_apply, lin3_neg]) (by norm_num [rv12IX_0, rv12IX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12IX_0, rv12IX_1])
    · exact cross_mem rv12IX_0 rv12IX_1 (-(!₂[-1/2, -3/2, 2] : Space)) 0 2 3 6 7 8 (1/9) (7/9) (1/9) (4/7) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12IX_0, rv12IX_1, lin3_apply, lin3_neg]) (by norm_num [rv12IX_0, rv12IX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12IX_0, rv12IX_1])
    · exact cross_mem rv12IX_0 rv12IX_1 (-(!₂[-1/2, -3/2, 2] : Space)) 0 2 6 6 7 8 (7/135) (17/27) (43/135) (8/15) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12IX_0, rv12IX_1, lin3_apply, lin3_neg]) (by norm_num [rv12IX_0, rv12IX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12IX_0, rv12IX_1])
    · exact cross_mem rv12IX_0 rv12IX_1 (-(!₂[-1/2, -3/2, 2] : Space)) 0 2 7 6 7 8 (19/63) (43/63) (1/63) (4/7) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12IX_0, rv12IX_1, lin3_apply, lin3_neg]) (by norm_num [rv12IX_0, rv12IX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12IX_0, rv12IX_1])
    · exact cross_mem rv12IX_0 rv12IX_1 (-(!₂[-1/2, -3/2, 2] : Space)) 0 2 9 6 7 8 (5/117) (35/117) (77/117) (8/13) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12IX_0, rv12IX_1, lin3_apply, lin3_neg]) (by norm_num [rv12IX_0, rv12IX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12IX_0, rv12IX_1])
    · exact cross_mem rv12IX_0 rv12IX_1 (-(!₂[-1/2, -3/2, 2] : Space)) 0 2 11 6 7 9 (3/11) (3/11) (5/11) (8/11) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12IX_0, rv12IX_1, lin3_apply, lin3_neg]) (by norm_num [rv12IX_0, rv12IX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12IX_0, rv12IX_1])
    · exact cross_mem rv12IX_0 rv12IX_1 (-(!₂[-1/2, -3/2, 2] : Space)) 0 2 12 8 12 12 (7/8) (1/8) 0 (4/5) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12IX_0, rv12IX_1, lin3_apply, lin3_neg]) (by norm_num [rv12IX_0, rv12IX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12IX_0, rv12IX_1])
    · exact cross_mem rv12IX_0 rv12IX_1 (-(!₂[-1/2, -3/2, 2] : Space)) 0 2 14 6 11 11 (1/5) (4/5) 0 (4/5) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12IX_0, rv12IX_1, lin3_apply, lin3_neg]) (by norm_num [rv12IX_0, rv12IX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12IX_0, rv12IX_1])
    · exact cross_mem rv12IX_0 rv12IX_1 (-(!₂[-1/2, -3/2, 2] : Space)) 0 2 15 8 12 12 (7/72) (65/72) 0 (8/9) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12IX_0, rv12IX_1, lin3_apply, lin3_neg]) (by norm_num [rv12IX_0, rv12IX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12IX_0, rv12IX_1])
    · exact cross_mem rv12IX_0 rv12IX_1 (-(!₂[-1/2, -3/2, 2] : Space)) 0 4 1 7 8 8 (8/9) (1/9) 0 (7/9) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12IX_0, rv12IX_1, lin3_apply, lin3_neg]) (by norm_num [rv12IX_0, rv12IX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12IX_0, rv12IX_1])
    · exact cross_mem rv12IX_0 rv12IX_1 (-(!₂[-1/2, -3/2, 2] : Space)) 0 4 3 6 7 8 (7/117) (76/117) (34/117) (7/13) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12IX_0, rv12IX_1, lin3_apply, lin3_neg]) (by norm_num [rv12IX_0, rv12IX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12IX_0, rv12IX_1])
    · exact cross_mem rv12IX_0 rv12IX_1 (-(!₂[-1/2, -3/2, 2] : Space)) 0 4 6 7 8 8 (1/2) (1/2) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12IX_0, rv12IX_1, lin3_apply, lin3_neg]) (by norm_num [rv12IX_0, rv12IX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12IX_0, rv12IX_1])
    · exact cross_mem rv12IX_0 rv12IX_1 (-(!₂[-1/2, -3/2, 2] : Space)) 0 4 7 6 7 8 (28/117) (131/234) (47/234) (7/13) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12IX_0, rv12IX_1, lin3_apply, lin3_neg]) (by norm_num [rv12IX_0, rv12IX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12IX_0, rv12IX_1])
    · exact cross_mem rv12IX_0 rv12IX_1 (-(!₂[-1/2, -3/2, 2] : Space)) 0 4 9 7 8 8 (5/24) (19/24) 0 (7/12) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12IX_0, rv12IX_1, lin3_apply, lin3_neg]) (by norm_num [rv12IX_0, rv12IX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12IX_0, rv12IX_1])
    · exact cross_mem rv12IX_0 rv12IX_1 (-(!₂[-1/2, -3/2, 2] : Space)) 0 4 11 6 7 8 (28/45) (11/36) (13/180) (7/10) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12IX_0, rv12IX_1, lin3_apply, lin3_neg]) (by norm_num [rv12IX_0, rv12IX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12IX_0, rv12IX_1])
    · exact cross_mem rv12IX_0 rv12IX_1 (-(!₂[-1/2, -3/2, 2] : Space)) 0 4 12 6 7 10 (2/57) (7/171) (158/171) (7/9) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12IX_0, rv12IX_1, lin3_apply, lin3_neg]) (by norm_num [rv12IX_0, rv12IX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12IX_0, rv12IX_1])
    · exact cross_mem rv12IX_0 rv12IX_1 (-(!₂[-1/2, -3/2, 2] : Space)) 0 4 14 11 12 12 (22/27) (5/27) 0 (7/9) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12IX_0, rv12IX_1, lin3_apply, lin3_neg]) (by norm_num [rv12IX_0, rv12IX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12IX_0, rv12IX_1])
    · exact cross_mem rv12IX_0 rv12IX_1 (-(!₂[-1/2, -3/2, 2] : Space)) 0 4 15 11 12 12 (1/6) (5/6) 0 (7/8) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12IX_0, rv12IX_1, lin3_apply, lin3_neg]) (by norm_num [rv12IX_0, rv12IX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12IX_0, rv12IX_1])
    · exact cross_mem rv12IX_0 rv12IX_1 (-(!₂[-1/2, -3/2, 2] : Space)) 0 5 1 7 9 9 (9/10) (1/10) 0 (4/5) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12IX_0, rv12IX_1, lin3_apply, lin3_neg]) (by norm_num [rv12IX_0, rv12IX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12IX_0, rv12IX_1])
    · exact cross_mem rv12IX_0 rv12IX_1 (-(!₂[-1/2, -3/2, 2] : Space)) 0 5 3 6 7 8 (16/63) (89/126) (5/126) (4/7) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12IX_0, rv12IX_1, lin3_apply, lin3_neg]) (by norm_num [rv12IX_0, rv12IX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12IX_0, rv12IX_1])
    · exact cross_mem rv12IX_0 rv12IX_1 (-(!₂[-1/2, -3/2, 2] : Space)) 0 5 6 6 7 8 (28/135) (149/270) (13/54) (8/15) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12IX_0, rv12IX_1, lin3_apply, lin3_neg]) (by norm_num [rv12IX_0, rv12IX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12IX_0, rv12IX_1])
    · exact cross_mem rv12IX_0 rv12IX_1 (-(!₂[-1/2, -3/2, 2] : Space)) 0 5 7 7 9 9 (1/2) (1/2) 0 (4/7) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12IX_0, rv12IX_1, lin3_apply, lin3_neg]) (by norm_num [rv12IX_0, rv12IX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12IX_0, rv12IX_1])
    · exact cross_mem rv12IX_0 rv12IX_1 (-(!₂[-1/2, -3/2, 2] : Space)) 0 5 9 6 7 8 (20/117) (55/234) (139/234) (8/13) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12IX_0, rv12IX_1, lin3_apply, lin3_neg]) (by norm_num [rv12IX_0, rv12IX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12IX_0, rv12IX_1])
    · exact cross_mem rv12IX_0 rv12IX_1 (-(!₂[-1/2, -3/2, 2] : Space)) 0 5 11 7 9 9 (3/22) (19/22) 0 (8/11) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12IX_0, rv12IX_1, lin3_apply, lin3_neg]) (by norm_num [rv12IX_0, rv12IX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12IX_0, rv12IX_1])
    · exact cross_mem rv12IX_0 rv12IX_1 (-(!₂[-1/2, -3/2, 2] : Space)) 0 5 12 6 7 10 (5/38) (7/190) (79/95) (4/5) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12IX_0, rv12IX_1, lin3_apply, lin3_neg]) (by norm_num [rv12IX_0, rv12IX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12IX_0, rv12IX_1])
    · exact cross_mem rv12IX_0 rv12IX_1 (-(!₂[-1/2, -3/2, 2] : Space)) 0 5 14 11 12 12 (2/3) (1/3) 0 (4/5) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12IX_0, rv12IX_1, lin3_apply, lin3_neg]) (by norm_num [rv12IX_0, rv12IX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12IX_0, rv12IX_1])
    · exact cross_mem rv12IX_0 rv12IX_1 (-(!₂[-1/2, -3/2, 2] : Space)) 0 5 15 11 12 12 (2/27) (25/27) 0 (8/9) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12IX_0, rv12IX_1, lin3_apply, lin3_neg]) (by norm_num [rv12IX_0, rv12IX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12IX_0, rv12IX_1])
    · exact cross_mem rv12IX_0 rv12IX_1 (-(!₂[-1/2, -3/2, 2] : Space)) 0 8 1 7 8 8 (1/2) (1/2) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12IX_0, rv12IX_1, lin3_apply, lin3_neg]) (by norm_num [rv12IX_0, rv12IX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12IX_0, rv12IX_1])
    · exact cross_mem rv12IX_0 rv12IX_1 (-(!₂[-1/2, -3/2, 2] : Space)) 0 8 3 6 7 8 (1/36) (7/36) (7/9) (1/4) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12IX_0, rv12IX_1, lin3_apply, lin3_neg]) (by norm_num [rv12IX_0, rv12IX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12IX_0, rv12IX_1])
    · exact cross_mem rv12IX_0 rv12IX_1 (-(!₂[-1/2, -3/2, 2] : Space)) 0 8 6 7 8 8 (1/9) (8/9) 0 (2/9) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12IX_0, rv12IX_1, lin3_apply, lin3_neg]) (by norm_num [rv12IX_0, rv12IX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12IX_0, rv12IX_1])
    · exact cross_mem rv12IX_0 rv12IX_1 (-(!₂[-1/2, -3/2, 2] : Space)) 0 8 7 6 7 8 (1/9) (11/72) (53/72) (1/4) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12IX_0, rv12IX_1, lin3_apply, lin3_neg]) (by norm_num [rv12IX_0, rv12IX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12IX_0, rv12IX_1])
    · exact cross_mem rv12IX_0 rv12IX_1 (-(!₂[-1/2, -3/2, 2] : Space)) 0 8 9 8 8 8 1 0 0 (2/7) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12IX_0, rv12IX_1, lin3_apply, lin3_neg]) (by norm_num [rv12IX_0, rv12IX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12IX_0, rv12IX_1])
    · exact cross_mem rv12IX_0 rv12IX_1 (-(!₂[-1/2, -3/2, 2] : Space)) 0 8 11 8 9 9 (3/5) (2/5) 0 (2/5) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12IX_0, rv12IX_1, lin3_apply, lin3_neg]) (by norm_num [rv12IX_0, rv12IX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12IX_0, rv12IX_1])
    · exact cross_mem rv12IX_0 rv12IX_1 (-(!₂[-1/2, -3/2, 2] : Space)) 0 8 12 10 10 10 1 0 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12IX_0, rv12IX_1, lin3_apply, lin3_neg]) (by norm_num [rv12IX_0, rv12IX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12IX_0, rv12IX_1])
    · exact cross_mem rv12IX_0 rv12IX_1 (-(!₂[-1/2, -3/2, 2] : Space)) 0 8 14 11 11 11 1 0 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12IX_0, rv12IX_1, lin3_apply, lin3_neg]) (by norm_num [rv12IX_0, rv12IX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12IX_0, rv12IX_1])
    · exact cross_mem rv12IX_0 rv12IX_1 (-(!₂[-1/2, -3/2, 2] : Space)) 0 8 15 11 12 12 (4/9) (5/9) 0 (2/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12IX_0, rv12IX_1, lin3_apply, lin3_neg]) (by norm_num [rv12IX_0, rv12IX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12IX_0, rv12IX_1])
    · exact cross_mem rv12IX_0 rv12IX_1 (-(!₂[-1/2, -3/2, 2] : Space)) 0 10 1 7 9 9 (2/3) (1/3) 0 (2/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12IX_0, rv12IX_1, lin3_apply, lin3_neg]) (by norm_num [rv12IX_0, rv12IX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12IX_0, rv12IX_1])
    · exact cross_mem rv12IX_0 rv12IX_1 (-(!₂[-1/2, -3/2, 2] : Space)) 0 10 3 6 7 9 (2/5) (2/5) (1/5) (2/5) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12IX_0, rv12IX_1, lin3_apply, lin3_neg]) (by norm_num [rv12IX_0, rv12IX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12IX_0, rv12IX_1])
    · exact cross_mem rv12IX_0 rv12IX_1 (-(!₂[-1/2, -3/2, 2] : Space)) 0 10 6 6 7 8 (56/99) (32/99) (1/9) (4/11) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12IX_0, rv12IX_1, lin3_apply, lin3_neg]) (by norm_num [rv12IX_0, rv12IX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12IX_0, rv12IX_1])
    · exact cross_mem rv12IX_0 rv12IX_1 (-(!₂[-1/2, -3/2, 2] : Space)) 0 10 7 7 9 9 (1/5) (4/5) 0 (2/5) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12IX_0, rv12IX_1, lin3_apply, lin3_neg]) (by norm_num [rv12IX_0, rv12IX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12IX_0, rv12IX_1])
    · exact cross_mem rv12IX_0 rv12IX_1 (-(!₂[-1/2, -3/2, 2] : Space)) 0 10 9 8 9 9 (4/9) (5/9) 0 (4/9) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12IX_0, rv12IX_1, lin3_apply, lin3_neg]) (by norm_num [rv12IX_0, rv12IX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12IX_0, rv12IX_1])
    · exact cross_mem rv12IX_0 rv12IX_1 (-(!₂[-1/2, -3/2, 2] : Space)) 0 10 11 9 9 9 1 0 0 (4/7) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12IX_0, rv12IX_1, lin3_apply, lin3_neg]) (by norm_num [rv12IX_0, rv12IX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12IX_0, rv12IX_1])
    · exact cross_mem rv12IX_0 rv12IX_1 (-(!₂[-1/2, -3/2, 2] : Space)) 0 10 12 6 10 10 (1/3) (2/3) 0 (2/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12IX_0, rv12IX_1, lin3_apply, lin3_neg]) (by norm_num [rv12IX_0, rv12IX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12IX_0, rv12IX_1])
    · exact cross_mem rv12IX_0 rv12IX_1 (-(!₂[-1/2, -3/2, 2] : Space)) 0 10 14 11 12 12 (4/9) (5/9) 0 (2/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12IX_0, rv12IX_1, lin3_apply, lin3_neg]) (by norm_num [rv12IX_0, rv12IX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12IX_0, rv12IX_1])
    · exact cross_mem rv12IX_0 rv12IX_1 (-(!₂[-1/2, -3/2, 2] : Space)) 0 10 15 12 12 12 1 0 0 (4/5) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12IX_0, rv12IX_1, lin3_apply, lin3_neg]) (by norm_num [rv12IX_0, rv12IX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12IX_0, rv12IX_1])
    · exact cross_mem rv12IX_0 rv12IX_1 (-(!₂[-1/2, -3/2, 2] : Space)) 0 13 1 6 6 6 1 0 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12IX_0, rv12IX_1, lin3_apply, lin3_neg]) (by norm_num [rv12IX_0, rv12IX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12IX_0, rv12IX_1])
    · exact cross_mem rv12IX_0 rv12IX_1 (-(!₂[-1/2, -3/2, 2] : Space)) 0 13 3 6 6 6 1 0 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12IX_0, rv12IX_1, lin3_apply, lin3_neg]) (by norm_num [rv12IX_0, rv12IX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12IX_0, rv12IX_1])
    · exact cross_mem rv12IX_0 rv12IX_1 (-(!₂[-1/2, -3/2, 2] : Space)) 0 13 6 6 6 6 1 0 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12IX_0, rv12IX_1, lin3_apply, lin3_neg]) (by norm_num [rv12IX_0, rv12IX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12IX_0, rv12IX_1])
    · exact cross_mem rv12IX_0 rv12IX_1 (-(!₂[-1/2, -3/2, 2] : Space)) 0 13 7 6 6 6 1 0 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12IX_0, rv12IX_1, lin3_apply, lin3_neg]) (by norm_num [rv12IX_0, rv12IX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12IX_0, rv12IX_1])
    · exact cross_mem rv12IX_0 rv12IX_1 (-(!₂[-1/2, -3/2, 2] : Space)) 0 13 9 6 6 6 1 0 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12IX_0, rv12IX_1, lin3_apply, lin3_neg]) (by norm_num [rv12IX_0, rv12IX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12IX_0, rv12IX_1])
    · exact cross_mem rv12IX_0 rv12IX_1 (-(!₂[-1/2, -3/2, 2] : Space)) 0 13 11 6 6 6 1 0 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12IX_0, rv12IX_1, lin3_apply, lin3_neg]) (by norm_num [rv12IX_0, rv12IX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12IX_0, rv12IX_1])
    · exact cross_mem rv12IX_0 rv12IX_1 (-(!₂[-1/2, -3/2, 2] : Space)) 0 13 12 6 6 6 1 0 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12IX_0, rv12IX_1, lin3_apply, lin3_neg]) (by norm_num [rv12IX_0, rv12IX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12IX_0, rv12IX_1])
    · exact cross_mem rv12IX_0 rv12IX_1 (-(!₂[-1/2, -3/2, 2] : Space)) 0 13 14 6 6 6 1 0 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12IX_0, rv12IX_1, lin3_apply, lin3_neg]) (by norm_num [rv12IX_0, rv12IX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12IX_0, rv12IX_1])
    · exact cross_mem rv12IX_0 rv12IX_1 (-(!₂[-1/2, -3/2, 2] : Space)) 0 13 15 6 6 6 1 0 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12IX_0, rv12IX_1, lin3_apply, lin3_neg]) (by norm_num [rv12IX_0, rv12IX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12IX_0, rv12IX_1])

noncomputable def rv12IX_2 : Fin 15 → Space := ![!₂[(-2), (-2), 2], !₂[(-1), (-3), 1], !₂[(-1), (-1), 3], !₂[1, (-3), (-1)], !₂[1, 1, 3], !₂[2, 2, 2], !₂[1, (-17/7), (-11/7)], !₂[(3/2), (-5/2), (-3/2)], !₂[2, (-2), (-1)], !₂[(13/5), 1, (7/5)], !₂[(-5/2), (-3/2), (3/2)], !₂[(-17/7), (-11/7), 1], !₂[(-2), (-1), 2], !₂[(-1), (-1), (-1)], !₂[1, (7/5), (13/5)]]

set_option maxHeartbeats 8000000 in
/-- 13 corners cut by `!₂[-3/2, 2, -1/2] · z ≤ 0`: 15 corners (30 crossing segments) -/
theorem rs12IX_2 : convexHull ℝ (Set.range rv12IX_1) ∩ {z | inner ℝ (!₂[-3/2, 2, -1/2] : Space) z ≤ 0} = convexHull ℝ (Set.range rv12IX_2) := by
  refine hull_cut_le rv12IX_1 rv12IX_2 _ _ (hull_cut rv12IX_1 rv12IX_2 (!₂[-3/2, 2, -1/2] : Space) 0 ![false, true, true, true, true, true, true, false, true, false, true, true, true] ?_ ?_ ?_ ?_ ?_)
  · intro i; fin_cases i <;> norm_num [rv12IX_1, rv12IX_2, lin3_apply, lin3_neg]
  · intro i; fin_cases i <;> norm_num [rv12IX_1, rv12IX_2, lin3_apply, lin3_neg]
  · intro k; fin_cases k
    · exact ⟨mem_hull_two rv12IX_1 1 1 0 (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv12IX_1, rv12IX_2]), by norm_num [rv12IX_1, rv12IX_2, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv12IX_1 2 2 0 (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv12IX_1, rv12IX_2]), by norm_num [rv12IX_1, rv12IX_2, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv12IX_1 3 3 0 (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv12IX_1, rv12IX_2]), by norm_num [rv12IX_1, rv12IX_2, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv12IX_1 4 4 0 (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv12IX_1, rv12IX_2]), by norm_num [rv12IX_1, rv12IX_2, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv12IX_1 5 5 0 (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv12IX_1, rv12IX_2]), by norm_num [rv12IX_1, rv12IX_2, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv12IX_1 6 6 0 (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv12IX_1, rv12IX_2]), by norm_num [rv12IX_1, rv12IX_2, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv12IX_1 8 8 0 (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv12IX_1, rv12IX_2]), by norm_num [rv12IX_1, rv12IX_2, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv12IX_1 10 10 0 (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv12IX_1, rv12IX_2]), by norm_num [rv12IX_1, rv12IX_2, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv12IX_1 11 11 0 (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv12IX_1, rv12IX_2]), by norm_num [rv12IX_1, rv12IX_2, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv12IX_1 12 12 0 (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv12IX_1, rv12IX_2]), by norm_num [rv12IX_1, rv12IX_2, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv12IX_1 1 0 (1/2) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv12IX_1, rv12IX_2]), by norm_num [rv12IX_1, rv12IX_2, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv12IX_1 2 0 (5/7) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv12IX_1, rv12IX_2]), by norm_num [rv12IX_1, rv12IX_2, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv12IX_1 3 0 (1/2) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv12IX_1, rv12IX_2]), by norm_num [rv12IX_1, rv12IX_2, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv12IX_1 8 7 (1/2) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv12IX_1, rv12IX_2]), by norm_num [rv12IX_1, rv12IX_2, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv12IX_1 5 9 (7/20) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv12IX_1, rv12IX_2]), by norm_num [rv12IX_1, rv12IX_2, lin3_apply, lin3_neg]⟩
  · intro i; fin_cases i
    · intro h; exact absurd h (by decide)
    · intro _; exact mem_hull_three rv12IX_2 0 0 0 1 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv12IX_1, rv12IX_2])
    · intro _; exact mem_hull_three rv12IX_2 1 1 1 1 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv12IX_1, rv12IX_2])
    · intro _; exact mem_hull_three rv12IX_2 2 2 2 1 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv12IX_1, rv12IX_2])
    · intro _; exact mem_hull_three rv12IX_2 3 3 3 1 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv12IX_1, rv12IX_2])
    · intro _; exact mem_hull_three rv12IX_2 4 4 4 1 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv12IX_1, rv12IX_2])
    · intro _; exact mem_hull_three rv12IX_2 5 5 5 1 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv12IX_1, rv12IX_2])
    · intro h; exact absurd h (by decide)
    · intro _; exact mem_hull_three rv12IX_2 6 6 6 1 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv12IX_1, rv12IX_2])
    · intro h; exact absurd h (by decide)
    · intro _; exact mem_hull_three rv12IX_2 7 7 7 1 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv12IX_1, rv12IX_2])
    · intro _; exact mem_hull_three rv12IX_2 8 8 8 1 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv12IX_1, rv12IX_2])
    · intro _; exact mem_hull_three rv12IX_2 9 9 9 1 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv12IX_1, rv12IX_2])
  · intro i j
    fin_cases i <;> fin_cases j <;> first | (intro hi _; exact absurd hi (by decide)) | (intro _ hj; exact absurd hj (by decide)) | (intro _ _)
    · exact cross_mem rv12IX_1 rv12IX_2 (!₂[-3/2, 2, -1/2] : Space) 0 1 0 10 10 10 1 0 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12IX_1, rv12IX_2, lin3_apply, lin3_neg]) (by norm_num [rv12IX_1, rv12IX_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12IX_1, rv12IX_2])
    · exact cross_mem rv12IX_1 rv12IX_2 (!₂[-3/2, 2, -1/2] : Space) 0 1 7 5 10 11 (5/106) (33/53) (35/106) (14/53) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12IX_1, rv12IX_2, lin3_apply, lin3_neg]) (by norm_num [rv12IX_1, rv12IX_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12IX_1, rv12IX_2])
    · exact cross_mem rv12IX_1 rv12IX_2 (!₂[-3/2, 2, -1/2] : Space) 0 1 9 11 14 14 (91/216) (125/216) 0 (14/27) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12IX_1, rv12IX_2, lin3_apply, lin3_neg]) (by norm_num [rv12IX_1, rv12IX_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12IX_1, rv12IX_2])
    · exact cross_mem rv12IX_1 rv12IX_2 (!₂[-3/2, 2, -1/2] : Space) 0 2 0 11 11 11 1 0 0 (5/7) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12IX_1, rv12IX_2, lin3_apply, lin3_neg]) (by norm_num [rv12IX_1, rv12IX_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12IX_1, rv12IX_2])
    · exact cross_mem rv12IX_1 rv12IX_2 (!₂[-3/2, 2, -1/2] : Space) 0 2 7 11 13 13 (49/74) (25/74) 0 (35/74) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12IX_1, rv12IX_2, lin3_apply, lin3_neg]) (by norm_num [rv12IX_1, rv12IX_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12IX_1, rv12IX_2])
    · exact cross_mem rv12IX_1 rv12IX_2 (!₂[-3/2, 2, -1/2] : Space) 0 2 9 13 14 14 (13/48) (35/48) 0 (35/48) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12IX_1, rv12IX_2, lin3_apply, lin3_neg]) (by norm_num [rv12IX_1, rv12IX_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12IX_1, rv12IX_2])
    · exact cross_mem rv12IX_1 rv12IX_2 (!₂[-3/2, 2, -1/2] : Space) 0 3 0 12 12 12 1 0 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12IX_1, rv12IX_2, lin3_apply, lin3_neg]) (by norm_num [rv12IX_1, rv12IX_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12IX_1, rv12IX_2])
    · exact cross_mem rv12IX_1 rv12IX_2 (!₂[-3/2, 2, -1/2] : Space) 0 3 7 12 14 14 (134/159) (25/159) 0 (14/53) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12IX_1, rv12IX_2, lin3_apply, lin3_neg]) (by norm_num [rv12IX_1, rv12IX_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12IX_1, rv12IX_2])
    · exact cross_mem rv12IX_1 rv12IX_2 (!₂[-3/2, 2, -1/2] : Space) 0 3 9 12 14 14 (26/81) (55/81) 0 (14/27) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12IX_1, rv12IX_2, lin3_apply, lin3_neg]) (by norm_num [rv12IX_1, rv12IX_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12IX_1, rv12IX_2])
    · exact cross_mem rv12IX_1 rv12IX_2 (!₂[-3/2, 2, -1/2] : Space) 0 4 0 11 13 13 (7/9) (2/9) 0 (7/9) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12IX_1, rv12IX_2, lin3_apply, lin3_neg]) (by norm_num [rv12IX_1, rv12IX_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12IX_1, rv12IX_2])
    · exact cross_mem rv12IX_1 rv12IX_2 (!₂[-3/2, 2, -1/2] : Space) 0 4 7 11 13 13 (7/44) (37/44) 0 (49/88) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12IX_1, rv12IX_2, lin3_apply, lin3_neg]) (by norm_num [rv12IX_1, rv12IX_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12IX_1, rv12IX_2])
    · exact cross_mem rv12IX_1 rv12IX_2 (!₂[-3/2, 2, -1/2] : Space) 0 4 9 5 10 13 (65/93) (2/31) (22/93) (49/62) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12IX_1, rv12IX_2, lin3_apply, lin3_neg]) (by norm_num [rv12IX_1, rv12IX_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12IX_1, rv12IX_2])
    · exact cross_mem rv12IX_1 rv12IX_2 (!₂[-3/2, 2, -1/2] : Space) 0 5 0 12 14 14 (4/9) (5/9) 0 (1/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12IX_1, rv12IX_2, lin3_apply, lin3_neg]) (by norm_num [rv12IX_1, rv12IX_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12IX_1, rv12IX_2])
    · exact cross_mem rv12IX_1 rv12IX_2 (!₂[-3/2, 2, -1/2] : Space) 0 5 7 12 14 14 (14/69) (55/69) 0 (7/46) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12IX_1, rv12IX_2, lin3_apply, lin3_neg]) (by norm_num [rv12IX_1, rv12IX_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12IX_1, rv12IX_2])
    · exact cross_mem rv12IX_1 rv12IX_2 (!₂[-3/2, 2, -1/2] : Space) 0 5 9 14 14 14 1 0 0 (7/20) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12IX_1, rv12IX_2, lin3_apply, lin3_neg]) (by norm_num [rv12IX_1, rv12IX_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12IX_1, rv12IX_2])
    · exact cross_mem rv12IX_1 rv12IX_2 (!₂[-3/2, 2, -1/2] : Space) 0 6 0 5 5 5 1 0 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12IX_1, rv12IX_2, lin3_apply, lin3_neg]) (by norm_num [rv12IX_1, rv12IX_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12IX_1, rv12IX_2])
    · exact cross_mem rv12IX_1 rv12IX_2 (!₂[-3/2, 2, -1/2] : Space) 0 6 7 5 5 5 1 0 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12IX_1, rv12IX_2, lin3_apply, lin3_neg]) (by norm_num [rv12IX_1, rv12IX_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12IX_1, rv12IX_2])
    · exact cross_mem rv12IX_1 rv12IX_2 (!₂[-3/2, 2, -1/2] : Space) 0 6 9 5 5 5 1 0 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12IX_1, rv12IX_2, lin3_apply, lin3_neg]) (by norm_num [rv12IX_1, rv12IX_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12IX_1, rv12IX_2])
    · exact cross_mem rv12IX_1 rv12IX_2 (!₂[-3/2, 2, -1/2] : Space) 0 8 0 11 13 13 (35/53) (18/53) 0 (39/53) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12IX_1, rv12IX_2, lin3_apply, lin3_neg]) (by norm_num [rv12IX_1, rv12IX_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12IX_1, rv12IX_2])
    · exact cross_mem rv12IX_1 rv12IX_2 (!₂[-3/2, 2, -1/2] : Space) 0 8 7 13 13 13 1 0 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12IX_1, rv12IX_2, lin3_apply, lin3_neg]) (by norm_num [rv12IX_1, rv12IX_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12IX_1, rv12IX_2])
    · exact cross_mem rv12IX_1 rv12IX_2 (!₂[-3/2, 2, -1/2] : Space) 0 8 9 5 13 13 (2/3) (1/3) 0 (3/4) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12IX_1, rv12IX_2, lin3_apply, lin3_neg]) (by norm_num [rv12IX_1, rv12IX_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12IX_1, rv12IX_2])
    · exact cross_mem rv12IX_1 rv12IX_2 (!₂[-3/2, 2, -1/2] : Space) 0 10 0 5 11 13 (2/153) (35/51) (46/153) (13/17) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12IX_1, rv12IX_2, lin3_apply, lin3_neg]) (by norm_num [rv12IX_1, rv12IX_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12IX_1, rv12IX_2])
    · exact cross_mem rv12IX_1 rv12IX_2 (!₂[-3/2, 2, -1/2] : Space) 0 10 7 5 13 13 (1/39) (38/39) 0 (7/13) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12IX_1, rv12IX_2, lin3_apply, lin3_neg]) (by norm_num [rv12IX_1, rv12IX_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12IX_1, rv12IX_2])
    · exact cross_mem rv12IX_1 rv12IX_2 (!₂[-3/2, 2, -1/2] : Space) 0 10 9 5 13 13 (19/27) (8/27) 0 (7/9) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12IX_1, rv12IX_2, lin3_apply, lin3_neg]) (by norm_num [rv12IX_1, rv12IX_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12IX_1, rv12IX_2])
    · exact cross_mem rv12IX_1 rv12IX_2 (!₂[-3/2, 2, -1/2] : Space) 0 11 0 5 10 13 (1/51) (10/17) (20/51) (13/17) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12IX_1, rv12IX_2, lin3_apply, lin3_neg]) (by norm_num [rv12IX_1, rv12IX_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12IX_1, rv12IX_2])
    · exact cross_mem rv12IX_1 rv12IX_2 (!₂[-3/2, 2, -1/2] : Space) 0 11 7 5 13 13 (4/39) (35/39) 0 (7/13) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12IX_1, rv12IX_2, lin3_apply, lin3_neg]) (by norm_num [rv12IX_1, rv12IX_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12IX_1, rv12IX_2])
    · exact cross_mem rv12IX_1 rv12IX_2 (!₂[-3/2, 2, -1/2] : Space) 0 11 9 5 13 13 (20/27) (7/27) 0 (7/9) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12IX_1, rv12IX_2, lin3_apply, lin3_neg]) (by norm_num [rv12IX_1, rv12IX_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12IX_1, rv12IX_2])
    · exact cross_mem rv12IX_1 rv12IX_2 (!₂[-3/2, 2, -1/2] : Space) 0 12 0 5 10 13 (25/69) (10/23) (14/69) (13/23) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12IX_1, rv12IX_2, lin3_apply, lin3_neg]) (by norm_num [rv12IX_1, rv12IX_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12IX_1, rv12IX_2])
    · exact cross_mem rv12IX_1 rv12IX_2 (!₂[-3/2, 2, -1/2] : Space) 0 12 7 5 13 13 (20/33) (13/33) 0 (7/22) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12IX_1, rv12IX_2, lin3_apply, lin3_neg]) (by norm_num [rv12IX_1, rv12IX_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12IX_1, rv12IX_2])
    · exact cross_mem rv12IX_1 rv12IX_2 (!₂[-3/2, 2, -1/2] : Space) 0 12 9 5 13 13 (8/9) (1/9) 0 (7/12) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12IX_1, rv12IX_2, lin3_apply, lin3_neg]) (by norm_num [rv12IX_1, rv12IX_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12IX_1, rv12IX_2])

theorem rc12IX : cell16 ∩ p7cone (-1/2) (-3/2) 2 = cell16 ∩ {z | 0 ≤ inner ℝ (!₂[-1/2, -3/2, 2] : Space) z} ∩ {z | inner ℝ (!₂[-3/2, 2, -1/2] : Space) z ≤ 0} := by
  simp only [p7cone, ← inter_assoc]

/-- 12-IX: the piece is the hull of its 15 corners -/
theorem area3_12IX_hull : cell16 ∩ p7cone (-1/2) (-3/2) 2 = convexHull ℝ (Set.range rv12IX_2) := by
  rw [rc12IX, rp12IX, rs12IX_1, rs12IX_2]

set_option maxHeartbeats 8000000 in
/-- **Goldberg's row of 12-IX**: 15 corners, 12 faces, 25 edges, formula 3135-5(10) -/
theorem area3_12IX_row :
    Octahedra.FaceData (cell16 ∩ p7cone (-1/2) (-3/2) 2) 15 12 25 [(6, 3), (5, 1), (4, 3), (3, 5)] [(4, 5), (3, 10)] := by
  refine faceData_of_slack ![!₂[(-2), (-2), 2], !₂[(-1), (-3), 1], !₂[(-1), (-1), 3], !₂[1, (-3), (-1)], !₂[1, 1, 3], !₂[2, 2, 2], !₂[1, (-17/7), (-11/7)], !₂[(3/2), (-5/2), (-3/2)], !₂[2, (-2), (-1)], !₂[(13/5), 1, (7/5)], !₂[(-5/2), (-3/2), (3/2)], !₂[(-17/7), (-11/7), 1], !₂[(-2), (-1), 2], !₂[(-1), (-1), (-1)], !₂[1, (7/5), (13/5)]]
    ![(!₂[(-3), 4, (-1)], 0), (!₂[(-1), (-1), (-1)], 3), (!₂[(-1), (-1), 0], 4), (!₂[(-1), 0, 1], 4), (!₂[(-1), 1, 1], 3), (!₂[0, (-1), (-1)], 4), (!₂[0, (-1), 1], 4), (!₂[0, 1, 1], 4), (!₂[1, (-1), 0], 4), (!₂[1, (-1), 1], 3), (!₂[1, 0, 1], 4), (!₂[1, 3, (-4)], 0)]
    ![![false, false, true, true, false, false, true, false, false, false, false, false], ![false, true, true, false, false, false, true, false, false, true, false, false], ![false, false, false, true, true, false, true, false, false, true, false, false], ![false, true, false, false, false, true, false, false, true, true, false, false], ![false, false, false, false, true, false, false, true, false, true, true, false], ![true, false, false, false, false, false, false, true, false, false, true, true], ![false, true, false, false, false, true, false, false, false, false, false, true], ![false, false, false, false, false, true, false, false, true, false, false, true], ![false, false, false, false, false, false, false, false, true, true, false, true], ![false, false, false, false, false, false, false, false, false, true, true, true], ![true, false, true, true, false, false, false, false, false, false, false, false], ![true, true, true, false, false, false, false, false, false, false, false, false], ![true, false, false, true, true, false, false, false, false, false, false, false], ![true, true, false, false, false, false, false, false, false, false, false, true], ![true, false, false, false, true, false, false, true, false, false, false, false]]
    ![![4, 1, 0, 0, 1, 4, 0, 4, 4, 1, 4, 16], ![10, 0, 0, 2, 4, 2, 0, 6, 2, 0, 4, 14], ![4, 4, 2, 0, 0, 6, 0, 2, 4, 0, 2, 16], ![14, 0, 2, 6, 8, 0, 2, 8, 0, 0, 4, 4], ![2, 8, 6, 2, 0, 8, 2, 0, 4, 0, 0, 8], ![0, 9, 8, 4, 1, 8, 4, 0, 4, 1, 0, 0], ![(78/7), 0, (18/7), (46/7), 8, 0, (22/7), 8, (4/7), (8/7), (32/7), 0], ![13, (1/2), 3, 7, (17/2), 0, 3, 8, 0, (1/2), 4, 0], ![13, 2, 4, 7, 8, 1, 3, 7, 0, 0, 3, 0], ![(26/5), 8, (38/5), (26/5), (16/5), (32/5), (18/5), (8/5), (12/5), 0, 0, 0], ![0, (1/2), 0, 0, (1/2), 4, 1, 4, 5, (5/2), 5, 13], ![0, 0, 0, (4/7), (8/7), (24/7), (10/7), (32/7), (34/7), (20/7), (38/7), (78/7)], ![0, 2, 1, 0, 0, 5, 1, 3, 5, 2, 4, 13], ![0, 0, 2, 4, 4, 2, 4, 6, 4, 4, 6, 0], ![0, 8, (32/5), (12/5), 0, 8, (14/5), 0, (22/5), (4/5), (2/5), (26/5)]]
    ![(5, 13, 10, 11, 7), (1, 3, 6, 9, 2), (0, 1, 10, 6, 3), (0, 2, 10, 6, 2), (2, 4, 12, 9, 3), (3, 6, 7, 1, 8), (0, 1, 2, 2, 3), (4, 5, 14, 10, 4), (3, 7, 8, 5, 1), (1, 2, 3, 6, 1), (4, 5, 9, 7, 4), (5, 9, 6, 10, 0)] (area3_12IX_hull.trans rfl) ?_ (by decide) (by decide) (by decide) (by decide)
  intro i j
  fin_cases i <;> fin_cases j
  · show inner ℝ (!₂[(-3), 4, (-1)] : Space) (!₂[(-2), (-2), 2] : Space) + 4 = 0 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-1), (-1)] : Space) (!₂[(-2), (-2), 2] : Space) + 1 = 3 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-1), 0] : Space) (!₂[(-2), (-2), 2] : Space) + 0 = 4 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), 0, 1] : Space) (!₂[(-2), (-2), 2] : Space) + 0 = 4 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), 1, 1] : Space) (!₂[(-2), (-2), 2] : Space) + 1 = 3 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-1), (-1)] : Space) (!₂[(-2), (-2), 2] : Space) + 4 = 4 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-1), 1] : Space) (!₂[(-2), (-2), 2] : Space) + 0 = 4 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[0, 1, 1] : Space) (!₂[(-2), (-2), 2] : Space) + 4 = 4 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 0] : Space) (!₂[(-2), (-2), 2] : Space) + 4 = 4 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 1] : Space) (!₂[(-2), (-2), 2] : Space) + 1 = 3 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 0, 1] : Space) (!₂[(-2), (-2), 2] : Space) + 4 = 4 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 3, (-4)] : Space) (!₂[(-2), (-2), 2] : Space) + 16 = 0 ∧ (0:ℝ) < 16
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-3), 4, (-1)] : Space) (!₂[(-1), (-3), 1] : Space) + 10 = 0 ∧ (0:ℝ) < 10
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-1), (-1)] : Space) (!₂[(-1), (-3), 1] : Space) + 0 = 3 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), (-1), 0] : Space) (!₂[(-1), (-3), 1] : Space) + 0 = 4 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), 0, 1] : Space) (!₂[(-1), (-3), 1] : Space) + 2 = 4 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, 1] : Space) (!₂[(-1), (-3), 1] : Space) + 4 = 3 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-1), (-1)] : Space) (!₂[(-1), (-3), 1] : Space) + 2 = 4 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-1), 1] : Space) (!₂[(-1), (-3), 1] : Space) + 0 = 4 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[0, 1, 1] : Space) (!₂[(-1), (-3), 1] : Space) + 6 = 4 ∧ (0:ℝ) < 6
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 0] : Space) (!₂[(-1), (-3), 1] : Space) + 2 = 4 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 1] : Space) (!₂[(-1), (-3), 1] : Space) + 0 = 3 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, 0, 1] : Space) (!₂[(-1), (-3), 1] : Space) + 4 = 4 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 3, (-4)] : Space) (!₂[(-1), (-3), 1] : Space) + 14 = 0 ∧ (0:ℝ) < 14
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-3), 4, (-1)] : Space) (!₂[(-1), (-1), 3] : Space) + 4 = 0 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-1), (-1)] : Space) (!₂[(-1), (-1), 3] : Space) + 4 = 3 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-1), 0] : Space) (!₂[(-1), (-1), 3] : Space) + 2 = 4 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 0, 1] : Space) (!₂[(-1), (-1), 3] : Space) + 0 = 4 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), 1, 1] : Space) (!₂[(-1), (-1), 3] : Space) + 0 = 3 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[0, (-1), (-1)] : Space) (!₂[(-1), (-1), 3] : Space) + 6 = 4 ∧ (0:ℝ) < 6
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-1), 1] : Space) (!₂[(-1), (-1), 3] : Space) + 0 = 4 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[0, 1, 1] : Space) (!₂[(-1), (-1), 3] : Space) + 2 = 4 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 0] : Space) (!₂[(-1), (-1), 3] : Space) + 4 = 4 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 1] : Space) (!₂[(-1), (-1), 3] : Space) + 0 = 3 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, 0, 1] : Space) (!₂[(-1), (-1), 3] : Space) + 2 = 4 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 3, (-4)] : Space) (!₂[(-1), (-1), 3] : Space) + 16 = 0 ∧ (0:ℝ) < 16
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-3), 4, (-1)] : Space) (!₂[1, (-3), (-1)] : Space) + 14 = 0 ∧ (0:ℝ) < 14
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-1), (-1)] : Space) (!₂[1, (-3), (-1)] : Space) + 0 = 3 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), (-1), 0] : Space) (!₂[1, (-3), (-1)] : Space) + 2 = 4 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 0, 1] : Space) (!₂[1, (-3), (-1)] : Space) + 6 = 4 ∧ (0:ℝ) < 6
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, 1] : Space) (!₂[1, (-3), (-1)] : Space) + 8 = 3 ∧ (0:ℝ) < 8
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-1), (-1)] : Space) (!₂[1, (-3), (-1)] : Space) + 0 = 4 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[0, (-1), 1] : Space) (!₂[1, (-3), (-1)] : Space) + 2 = 4 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 1, 1] : Space) (!₂[1, (-3), (-1)] : Space) + 8 = 4 ∧ (0:ℝ) < 8
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 0] : Space) (!₂[1, (-3), (-1)] : Space) + 0 = 4 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, (-1), 1] : Space) (!₂[1, (-3), (-1)] : Space) + 0 = 3 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, 0, 1] : Space) (!₂[1, (-3), (-1)] : Space) + 4 = 4 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 3, (-4)] : Space) (!₂[1, (-3), (-1)] : Space) + 4 = 0 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-3), 4, (-1)] : Space) (!₂[1, 1, 3] : Space) + 2 = 0 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-1), (-1)] : Space) (!₂[1, 1, 3] : Space) + 8 = 3 ∧ (0:ℝ) < 8
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-1), 0] : Space) (!₂[1, 1, 3] : Space) + 6 = 4 ∧ (0:ℝ) < 6
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 0, 1] : Space) (!₂[1, 1, 3] : Space) + 2 = 4 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, 1] : Space) (!₂[1, 1, 3] : Space) + 0 = 3 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[0, (-1), (-1)] : Space) (!₂[1, 1, 3] : Space) + 8 = 4 ∧ (0:ℝ) < 8
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-1), 1] : Space) (!₂[1, 1, 3] : Space) + 2 = 4 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 1, 1] : Space) (!₂[1, 1, 3] : Space) + 0 = 4 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, (-1), 0] : Space) (!₂[1, 1, 3] : Space) + 4 = 4 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 1] : Space) (!₂[1, 1, 3] : Space) + 0 = 3 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, 0, 1] : Space) (!₂[1, 1, 3] : Space) + 0 = 4 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, 3, (-4)] : Space) (!₂[1, 1, 3] : Space) + 8 = 0 ∧ (0:ℝ) < 8
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-3), 4, (-1)] : Space) (!₂[2, 2, 2] : Space) + 0 = 0 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), (-1), (-1)] : Space) (!₂[2, 2, 2] : Space) + 9 = 3 ∧ (0:ℝ) < 9
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-1), 0] : Space) (!₂[2, 2, 2] : Space) + 8 = 4 ∧ (0:ℝ) < 8
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 0, 1] : Space) (!₂[2, 2, 2] : Space) + 4 = 4 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, 1] : Space) (!₂[2, 2, 2] : Space) + 1 = 3 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-1), (-1)] : Space) (!₂[2, 2, 2] : Space) + 8 = 4 ∧ (0:ℝ) < 8
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-1), 1] : Space) (!₂[2, 2, 2] : Space) + 4 = 4 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 1, 1] : Space) (!₂[2, 2, 2] : Space) + 0 = 4 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, (-1), 0] : Space) (!₂[2, 2, 2] : Space) + 4 = 4 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 1] : Space) (!₂[2, 2, 2] : Space) + 1 = 3 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 0, 1] : Space) (!₂[2, 2, 2] : Space) + 0 = 4 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, 3, (-4)] : Space) (!₂[2, 2, 2] : Space) + 0 = 0 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-3), 4, (-1)] : Space) (!₂[1, (-17/7), (-11/7)] : Space) + (78/7) = 0 ∧ (0:ℝ) < (78/7)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-1), (-1)] : Space) (!₂[1, (-17/7), (-11/7)] : Space) + 0 = 3 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), (-1), 0] : Space) (!₂[1, (-17/7), (-11/7)] : Space) + (18/7) = 4 ∧ (0:ℝ) < (18/7)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 0, 1] : Space) (!₂[1, (-17/7), (-11/7)] : Space) + (46/7) = 4 ∧ (0:ℝ) < (46/7)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, 1] : Space) (!₂[1, (-17/7), (-11/7)] : Space) + 8 = 3 ∧ (0:ℝ) < 8
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-1), (-1)] : Space) (!₂[1, (-17/7), (-11/7)] : Space) + 0 = 4 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[0, (-1), 1] : Space) (!₂[1, (-17/7), (-11/7)] : Space) + (22/7) = 4 ∧ (0:ℝ) < (22/7)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 1, 1] : Space) (!₂[1, (-17/7), (-11/7)] : Space) + 8 = 4 ∧ (0:ℝ) < 8
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 0] : Space) (!₂[1, (-17/7), (-11/7)] : Space) + (4/7) = 4 ∧ (0:ℝ) < (4/7)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 1] : Space) (!₂[1, (-17/7), (-11/7)] : Space) + (8/7) = 3 ∧ (0:ℝ) < (8/7)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 0, 1] : Space) (!₂[1, (-17/7), (-11/7)] : Space) + (32/7) = 4 ∧ (0:ℝ) < (32/7)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 3, (-4)] : Space) (!₂[1, (-17/7), (-11/7)] : Space) + 0 = 0 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-3), 4, (-1)] : Space) (!₂[(3/2), (-5/2), (-3/2)] : Space) + 13 = 0 ∧ (0:ℝ) < 13
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-1), (-1)] : Space) (!₂[(3/2), (-5/2), (-3/2)] : Space) + (1/2) = 3 ∧ (0:ℝ) < (1/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-1), 0] : Space) (!₂[(3/2), (-5/2), (-3/2)] : Space) + 3 = 4 ∧ (0:ℝ) < 3
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 0, 1] : Space) (!₂[(3/2), (-5/2), (-3/2)] : Space) + 7 = 4 ∧ (0:ℝ) < 7
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, 1] : Space) (!₂[(3/2), (-5/2), (-3/2)] : Space) + (17/2) = 3 ∧ (0:ℝ) < (17/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-1), (-1)] : Space) (!₂[(3/2), (-5/2), (-3/2)] : Space) + 0 = 4 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[0, (-1), 1] : Space) (!₂[(3/2), (-5/2), (-3/2)] : Space) + 3 = 4 ∧ (0:ℝ) < 3
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 1, 1] : Space) (!₂[(3/2), (-5/2), (-3/2)] : Space) + 8 = 4 ∧ (0:ℝ) < 8
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 0] : Space) (!₂[(3/2), (-5/2), (-3/2)] : Space) + 0 = 4 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, (-1), 1] : Space) (!₂[(3/2), (-5/2), (-3/2)] : Space) + (1/2) = 3 ∧ (0:ℝ) < (1/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 0, 1] : Space) (!₂[(3/2), (-5/2), (-3/2)] : Space) + 4 = 4 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 3, (-4)] : Space) (!₂[(3/2), (-5/2), (-3/2)] : Space) + 0 = 0 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-3), 4, (-1)] : Space) (!₂[2, (-2), (-1)] : Space) + 13 = 0 ∧ (0:ℝ) < 13
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-1), (-1)] : Space) (!₂[2, (-2), (-1)] : Space) + 2 = 3 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-1), 0] : Space) (!₂[2, (-2), (-1)] : Space) + 4 = 4 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 0, 1] : Space) (!₂[2, (-2), (-1)] : Space) + 7 = 4 ∧ (0:ℝ) < 7
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, 1] : Space) (!₂[2, (-2), (-1)] : Space) + 8 = 3 ∧ (0:ℝ) < 8
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-1), (-1)] : Space) (!₂[2, (-2), (-1)] : Space) + 1 = 4 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-1), 1] : Space) (!₂[2, (-2), (-1)] : Space) + 3 = 4 ∧ (0:ℝ) < 3
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 1, 1] : Space) (!₂[2, (-2), (-1)] : Space) + 7 = 4 ∧ (0:ℝ) < 7
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 0] : Space) (!₂[2, (-2), (-1)] : Space) + 0 = 4 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, (-1), 1] : Space) (!₂[2, (-2), (-1)] : Space) + 0 = 3 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, 0, 1] : Space) (!₂[2, (-2), (-1)] : Space) + 3 = 4 ∧ (0:ℝ) < 3
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 3, (-4)] : Space) (!₂[2, (-2), (-1)] : Space) + 0 = 0 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-3), 4, (-1)] : Space) (!₂[(13/5), 1, (7/5)] : Space) + (26/5) = 0 ∧ (0:ℝ) < (26/5)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-1), (-1)] : Space) (!₂[(13/5), 1, (7/5)] : Space) + 8 = 3 ∧ (0:ℝ) < 8
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-1), 0] : Space) (!₂[(13/5), 1, (7/5)] : Space) + (38/5) = 4 ∧ (0:ℝ) < (38/5)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 0, 1] : Space) (!₂[(13/5), 1, (7/5)] : Space) + (26/5) = 4 ∧ (0:ℝ) < (26/5)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, 1] : Space) (!₂[(13/5), 1, (7/5)] : Space) + (16/5) = 3 ∧ (0:ℝ) < (16/5)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-1), (-1)] : Space) (!₂[(13/5), 1, (7/5)] : Space) + (32/5) = 4 ∧ (0:ℝ) < (32/5)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-1), 1] : Space) (!₂[(13/5), 1, (7/5)] : Space) + (18/5) = 4 ∧ (0:ℝ) < (18/5)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 1, 1] : Space) (!₂[(13/5), 1, (7/5)] : Space) + (8/5) = 4 ∧ (0:ℝ) < (8/5)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 0] : Space) (!₂[(13/5), 1, (7/5)] : Space) + (12/5) = 4 ∧ (0:ℝ) < (12/5)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 1] : Space) (!₂[(13/5), 1, (7/5)] : Space) + 0 = 3 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, 0, 1] : Space) (!₂[(13/5), 1, (7/5)] : Space) + 0 = 4 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, 3, (-4)] : Space) (!₂[(13/5), 1, (7/5)] : Space) + 0 = 0 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-3), 4, (-1)] : Space) (!₂[(-5/2), (-3/2), (3/2)] : Space) + 0 = 0 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), (-1), (-1)] : Space) (!₂[(-5/2), (-3/2), (3/2)] : Space) + (1/2) = 3 ∧ (0:ℝ) < (1/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-1), 0] : Space) (!₂[(-5/2), (-3/2), (3/2)] : Space) + 0 = 4 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), 0, 1] : Space) (!₂[(-5/2), (-3/2), (3/2)] : Space) + 0 = 4 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), 1, 1] : Space) (!₂[(-5/2), (-3/2), (3/2)] : Space) + (1/2) = 3 ∧ (0:ℝ) < (1/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-1), (-1)] : Space) (!₂[(-5/2), (-3/2), (3/2)] : Space) + 4 = 4 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-1), 1] : Space) (!₂[(-5/2), (-3/2), (3/2)] : Space) + 1 = 4 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 1, 1] : Space) (!₂[(-5/2), (-3/2), (3/2)] : Space) + 4 = 4 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 0] : Space) (!₂[(-5/2), (-3/2), (3/2)] : Space) + 5 = 4 ∧ (0:ℝ) < 5
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 1] : Space) (!₂[(-5/2), (-3/2), (3/2)] : Space) + (5/2) = 3 ∧ (0:ℝ) < (5/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 0, 1] : Space) (!₂[(-5/2), (-3/2), (3/2)] : Space) + 5 = 4 ∧ (0:ℝ) < 5
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 3, (-4)] : Space) (!₂[(-5/2), (-3/2), (3/2)] : Space) + 13 = 0 ∧ (0:ℝ) < 13
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-3), 4, (-1)] : Space) (!₂[(-17/7), (-11/7), 1] : Space) + 0 = 0 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), (-1), (-1)] : Space) (!₂[(-17/7), (-11/7), 1] : Space) + 0 = 3 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), (-1), 0] : Space) (!₂[(-17/7), (-11/7), 1] : Space) + 0 = 4 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), 0, 1] : Space) (!₂[(-17/7), (-11/7), 1] : Space) + (4/7) = 4 ∧ (0:ℝ) < (4/7)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, 1] : Space) (!₂[(-17/7), (-11/7), 1] : Space) + (8/7) = 3 ∧ (0:ℝ) < (8/7)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-1), (-1)] : Space) (!₂[(-17/7), (-11/7), 1] : Space) + (24/7) = 4 ∧ (0:ℝ) < (24/7)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-1), 1] : Space) (!₂[(-17/7), (-11/7), 1] : Space) + (10/7) = 4 ∧ (0:ℝ) < (10/7)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 1, 1] : Space) (!₂[(-17/7), (-11/7), 1] : Space) + (32/7) = 4 ∧ (0:ℝ) < (32/7)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 0] : Space) (!₂[(-17/7), (-11/7), 1] : Space) + (34/7) = 4 ∧ (0:ℝ) < (34/7)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 1] : Space) (!₂[(-17/7), (-11/7), 1] : Space) + (20/7) = 3 ∧ (0:ℝ) < (20/7)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 0, 1] : Space) (!₂[(-17/7), (-11/7), 1] : Space) + (38/7) = 4 ∧ (0:ℝ) < (38/7)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 3, (-4)] : Space) (!₂[(-17/7), (-11/7), 1] : Space) + (78/7) = 0 ∧ (0:ℝ) < (78/7)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-3), 4, (-1)] : Space) (!₂[(-2), (-1), 2] : Space) + 0 = 0 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), (-1), (-1)] : Space) (!₂[(-2), (-1), 2] : Space) + 2 = 3 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-1), 0] : Space) (!₂[(-2), (-1), 2] : Space) + 1 = 4 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 0, 1] : Space) (!₂[(-2), (-1), 2] : Space) + 0 = 4 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), 1, 1] : Space) (!₂[(-2), (-1), 2] : Space) + 0 = 3 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[0, (-1), (-1)] : Space) (!₂[(-2), (-1), 2] : Space) + 5 = 4 ∧ (0:ℝ) < 5
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-1), 1] : Space) (!₂[(-2), (-1), 2] : Space) + 1 = 4 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 1, 1] : Space) (!₂[(-2), (-1), 2] : Space) + 3 = 4 ∧ (0:ℝ) < 3
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 0] : Space) (!₂[(-2), (-1), 2] : Space) + 5 = 4 ∧ (0:ℝ) < 5
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 1] : Space) (!₂[(-2), (-1), 2] : Space) + 2 = 3 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 0, 1] : Space) (!₂[(-2), (-1), 2] : Space) + 4 = 4 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 3, (-4)] : Space) (!₂[(-2), (-1), 2] : Space) + 13 = 0 ∧ (0:ℝ) < 13
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-3), 4, (-1)] : Space) (!₂[(-1), (-1), (-1)] : Space) + 0 = 0 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), (-1), (-1)] : Space) (!₂[(-1), (-1), (-1)] : Space) + 0 = 3 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), (-1), 0] : Space) (!₂[(-1), (-1), (-1)] : Space) + 2 = 4 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 0, 1] : Space) (!₂[(-1), (-1), (-1)] : Space) + 4 = 4 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, 1] : Space) (!₂[(-1), (-1), (-1)] : Space) + 4 = 3 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-1), (-1)] : Space) (!₂[(-1), (-1), (-1)] : Space) + 2 = 4 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-1), 1] : Space) (!₂[(-1), (-1), (-1)] : Space) + 4 = 4 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 1, 1] : Space) (!₂[(-1), (-1), (-1)] : Space) + 6 = 4 ∧ (0:ℝ) < 6
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 0] : Space) (!₂[(-1), (-1), (-1)] : Space) + 4 = 4 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 1] : Space) (!₂[(-1), (-1), (-1)] : Space) + 4 = 3 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 0, 1] : Space) (!₂[(-1), (-1), (-1)] : Space) + 6 = 4 ∧ (0:ℝ) < 6
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 3, (-4)] : Space) (!₂[(-1), (-1), (-1)] : Space) + 0 = 0 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-3), 4, (-1)] : Space) (!₂[1, (7/5), (13/5)] : Space) + 0 = 0 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), (-1), (-1)] : Space) (!₂[1, (7/5), (13/5)] : Space) + 8 = 3 ∧ (0:ℝ) < 8
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-1), 0] : Space) (!₂[1, (7/5), (13/5)] : Space) + (32/5) = 4 ∧ (0:ℝ) < (32/5)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 0, 1] : Space) (!₂[1, (7/5), (13/5)] : Space) + (12/5) = 4 ∧ (0:ℝ) < (12/5)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, 1] : Space) (!₂[1, (7/5), (13/5)] : Space) + 0 = 3 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[0, (-1), (-1)] : Space) (!₂[1, (7/5), (13/5)] : Space) + 8 = 4 ∧ (0:ℝ) < 8
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-1), 1] : Space) (!₂[1, (7/5), (13/5)] : Space) + (14/5) = 4 ∧ (0:ℝ) < (14/5)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 1, 1] : Space) (!₂[1, (7/5), (13/5)] : Space) + 0 = 4 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, (-1), 0] : Space) (!₂[1, (7/5), (13/5)] : Space) + (22/5) = 4 ∧ (0:ℝ) < (22/5)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 1] : Space) (!₂[1, (7/5), (13/5)] : Space) + (4/5) = 3 ∧ (0:ℝ) < (4/5)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 0, 1] : Space) (!₂[1, (7/5), (13/5)] : Space) + (2/5) = 4 ∧ (0:ℝ) < (2/5)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 3, (-4)] : Space) (!₂[1, (7/5), (13/5)] : Space) + (26/5) = 0 ∧ (0:ℝ) < (26/5)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩

#print axioms area3_12IX_row

end GoldbergRevisited
