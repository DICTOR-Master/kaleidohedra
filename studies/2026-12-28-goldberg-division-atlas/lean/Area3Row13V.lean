import Area3Instances
import GoldbergRevisited.P4FamCert
/-!
# Area 3 (29 Dec 2026): Goldberg's row of 13-V in Lean

Written by `scripts/area3_gen_rows.py` of the atlas study. The half of 16-I of `area3_13V`.
The piece is proved equal to the convex hull of its listed corners (`area3_13V_hull`: the parent cut by one plane at a time,
`hull_cut` of the Part IV library), and the row (corners, faces, edges, faces by number of corners, corners by number of
faces) is `Octahedra.FaceData` by `faceData_of_slack` (`area3_13V_row`). With Claude (Anthropic).
-/
namespace GoldbergRevisited
open Set

noncomputable def rv13V_0 : Fin 16 → Space := ![!₂[(-3), (-1), 1], !₂[(-3), 1, (-1)], !₂[(-2), (-2), 2], !₂[(-2), 2, (-2)], !₂[(-1), (-3), 1], !₂[(-1), (-1), 3], !₂[(-1), 1, (-3)], !₂[(-1), 3, (-1)], !₂[1, (-3), (-1)], !₂[1, (-1), (-3)], !₂[1, 1, 3], !₂[1, 3, 1], !₂[2, (-2), (-2)], !₂[2, 2, 2], !₂[3, (-1), (-1)], !₂[3, 1, 1]]

theorem rp13V : cell16 = convexHull ℝ (Set.range rv13V_0) := by
  simp only [cell16, cell16Pts, rv13V_0, Matrix.range_cons, Matrix.range_empty, Set.union_empty, Set.singleton_union]

noncomputable def rv13V_1 : Fin 16 → Space := ![!₂[(-3), (-1), 1], !₂[(-2), (-2), 2], !₂[(-1), (-3), 1], !₂[(-1), (-1), 3], !₂[1, (-3), (-1)], !₂[1, 1, 3], !₂[2, 2, 2], !₂[3, 1, 1], !₂[(-3), 0, 0], !₂[1, (-8/3), (-4/3)], !₂[1, (8/3), (4/3)], !₂[(4/3), (-8/3), (-4/3)], !₂[(4/3), (8/3), (4/3)], !₂[2, (-2), (-1)], !₂[2, 2, 1], !₂[3, 0, 0]]

set_option maxHeartbeats 8000000 in
/-- 16 corners cut by `!₂[0, 1, -2] · z ≤ 0`: 16 corners (64 crossing segments) -/
theorem rs13V_1 : convexHull ℝ (Set.range rv13V_0) ∩ {z | inner ℝ (!₂[0, 1, -2] : Space) z ≤ 0} = convexHull ℝ (Set.range rv13V_1) := by
  refine hull_cut_le rv13V_0 rv13V_1 _ _ (hull_cut rv13V_0 rv13V_1 (!₂[0, 1, -2] : Space) 0 ![true, false, true, false, true, true, false, false, true, false, true, false, false, true, false, true] ?_ ?_ ?_ ?_ ?_)
  · intro i; fin_cases i <;> norm_num [rv13V_0, rv13V_1, lin3_apply, lin3_neg]
  · intro i; fin_cases i <;> norm_num [rv13V_0, rv13V_1, lin3_apply, lin3_neg]
  · intro k; fin_cases k
    · exact ⟨mem_hull_two rv13V_0 0 0 0 (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv13V_0, rv13V_1]), by norm_num [rv13V_0, rv13V_1, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv13V_0 2 2 0 (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv13V_0, rv13V_1]), by norm_num [rv13V_0, rv13V_1, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv13V_0 4 4 0 (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv13V_0, rv13V_1]), by norm_num [rv13V_0, rv13V_1, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv13V_0 5 5 0 (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv13V_0, rv13V_1]), by norm_num [rv13V_0, rv13V_1, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv13V_0 8 8 0 (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv13V_0, rv13V_1]), by norm_num [rv13V_0, rv13V_1, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv13V_0 10 10 0 (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv13V_0, rv13V_1]), by norm_num [rv13V_0, rv13V_1, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv13V_0 13 13 0 (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv13V_0, rv13V_1]), by norm_num [rv13V_0, rv13V_1, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv13V_0 15 15 0 (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv13V_0, rv13V_1]), by norm_num [rv13V_0, rv13V_1, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv13V_0 0 1 (1/2) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv13V_0, rv13V_1]), by norm_num [rv13V_0, rv13V_1, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv13V_0 8 9 (1/6) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv13V_0, rv13V_1]), by norm_num [rv13V_0, rv13V_1, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv13V_0 10 11 (5/6) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv13V_0, rv13V_1]), by norm_num [rv13V_0, rv13V_1, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv13V_0 8 12 (1/3) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv13V_0, rv13V_1]), by norm_num [rv13V_0, rv13V_1, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv13V_0 13 11 (2/3) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv13V_0, rv13V_1]), by norm_num [rv13V_0, rv13V_1, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv13V_0 8 14 (1/2) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv13V_0, rv13V_1]), by norm_num [rv13V_0, rv13V_1, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv13V_0 15 11 (1/2) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv13V_0, rv13V_1]), by norm_num [rv13V_0, rv13V_1, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv13V_0 15 14 (1/2) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv13V_0, rv13V_1]), by norm_num [rv13V_0, rv13V_1, lin3_apply, lin3_neg]⟩
  · intro i; fin_cases i
    · intro _; exact mem_hull_three rv13V_1 0 0 0 1 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv13V_0, rv13V_1])
    · intro h; exact absurd h (by decide)
    · intro _; exact mem_hull_three rv13V_1 1 1 1 1 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv13V_0, rv13V_1])
    · intro h; exact absurd h (by decide)
    · intro _; exact mem_hull_three rv13V_1 2 2 2 1 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv13V_0, rv13V_1])
    · intro _; exact mem_hull_three rv13V_1 3 3 3 1 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv13V_0, rv13V_1])
    · intro h; exact absurd h (by decide)
    · intro h; exact absurd h (by decide)
    · intro _; exact mem_hull_three rv13V_1 4 4 4 1 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv13V_0, rv13V_1])
    · intro h; exact absurd h (by decide)
    · intro _; exact mem_hull_three rv13V_1 5 5 5 1 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv13V_0, rv13V_1])
    · intro h; exact absurd h (by decide)
    · intro h; exact absurd h (by decide)
    · intro _; exact mem_hull_three rv13V_1 6 6 6 1 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv13V_0, rv13V_1])
    · intro h; exact absurd h (by decide)
    · intro _; exact mem_hull_three rv13V_1 7 7 7 1 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv13V_0, rv13V_1])
  · intro i j
    fin_cases i <;> fin_cases j <;> first | (intro hi _; exact absurd hi (by decide)) | (intro _ hj; exact absurd hj (by decide)) | (intro _ _)
    · exact cross_mem rv13V_0 rv13V_1 (!₂[0, 1, -2] : Space) 0 0 1 8 8 8 1 0 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13V_0, rv13V_1, lin3_apply, lin3_neg]) (by norm_num [rv13V_0, rv13V_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13V_0, rv13V_1])
    · exact cross_mem rv13V_0 rv13V_1 (!₂[0, 1, -2] : Space) 0 0 3 8 15 15 (17/18) (1/18) 0 (1/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13V_0, rv13V_1, lin3_apply, lin3_neg]) (by norm_num [rv13V_0, rv13V_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13V_0, rv13V_1])
    · exact cross_mem rv13V_0 rv13V_1 (!₂[0, 1, -2] : Space) 0 0 6 8 9 9 (17/20) (3/20) 0 (3/10) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13V_0, rv13V_1, lin3_apply, lin3_neg]) (by norm_num [rv13V_0, rv13V_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13V_0, rv13V_1])
    · exact cross_mem rv13V_0 rv13V_1 (!₂[0, 1, -2] : Space) 0 0 7 8 10 10 (13/16) (3/16) 0 (3/8) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13V_0, rv13V_1, lin3_apply, lin3_neg]) (by norm_num [rv13V_0, rv13V_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13V_0, rv13V_1])
    · exact cross_mem rv13V_0 rv13V_1 (!₂[0, 1, -2] : Space) 0 0 9 8 9 9 (5/8) (3/8) 0 (3/8) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13V_0, rv13V_1, lin3_apply, lin3_neg]) (by norm_num [rv13V_0, rv13V_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13V_0, rv13V_1])
    · exact cross_mem rv13V_0 rv13V_1 (!₂[0, 1, -2] : Space) 0 0 11 8 10 10 (1/4) (3/4) 0 (3/4) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13V_0, rv13V_1, lin3_apply, lin3_neg]) (by norm_num [rv13V_0, rv13V_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13V_0, rv13V_1])
    · exact cross_mem rv13V_0 rv13V_1 (!₂[0, 1, -2] : Space) 0 0 12 8 9 10 (1/4) (27/40) (3/40) (3/5) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13V_0, rv13V_1, lin3_apply, lin3_neg]) (by norm_num [rv13V_0, rv13V_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13V_0, rv13V_1])
    · exact cross_mem rv13V_0 rv13V_1 (!₂[0, 1, -2] : Space) 0 0 14 8 9 15 (1/8) (3/8) (1/2) (3/4) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13V_0, rv13V_1, lin3_apply, lin3_neg]) (by norm_num [rv13V_0, rv13V_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13V_0, rv13V_1])
    · exact cross_mem rv13V_0 rv13V_1 (!₂[0, 1, -2] : Space) 0 2 1 8 15 15 (17/18) (1/18) 0 (2/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13V_0, rv13V_1, lin3_apply, lin3_neg]) (by norm_num [rv13V_0, rv13V_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13V_0, rv13V_1])
    · exact cross_mem rv13V_0 rv13V_1 (!₂[0, 1, -2] : Space) 0 2 3 8 15 15 (5/6) (1/6) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13V_0, rv13V_1, lin3_apply, lin3_neg]) (by norm_num [rv13V_0, rv13V_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13V_0, rv13V_1])
    · exact cross_mem rv13V_0 rv13V_1 (!₂[0, 1, -2] : Space) 0 2 6 8 9 10 (33/52) (31/104) (7/104) (6/13) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13V_0, rv13V_1, lin3_apply, lin3_neg]) (by norm_num [rv13V_0, rv13V_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13V_0, rv13V_1])
    · exact cross_mem rv13V_0 rv13V_1 (!₂[0, 1, -2] : Space) 0 2 7 8 9 10 (27/44) (5/88) (29/88) (6/11) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13V_0, rv13V_1, lin3_apply, lin3_neg]) (by norm_num [rv13V_0, rv13V_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13V_0, rv13V_1])
    · exact cross_mem rv13V_0 rv13V_1 (!₂[0, 1, -2] : Space) 0 2 9 8 9 10 (15/44) (53/88) (5/88) (6/11) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13V_0, rv13V_1, lin3_apply, lin3_neg]) (by norm_num [rv13V_0, rv13V_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13V_0, rv13V_1])
    · exact cross_mem rv13V_0 rv13V_1 (!₂[0, 1, -2] : Space) 0 2 11 8 9 10 (3/28) (1/56) (7/8) (6/7) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13V_0, rv13V_1, lin3_apply, lin3_neg]) (by norm_num [rv13V_0, rv13V_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13V_0, rv13V_1])
    · exact cross_mem rv13V_0 rv13V_1 (!₂[0, 1, -2] : Space) 0 2 12 9 10 10 (7/8) (1/8) 0 (3/4) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13V_0, rv13V_1, lin3_apply, lin3_neg]) (by norm_num [rv13V_0, rv13V_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13V_0, rv13V_1])
    · exact cross_mem rv13V_0 rv13V_1 (!₂[0, 1, -2] : Space) 0 2 14 11 15 15 (3/7) (4/7) 0 (6/7) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13V_0, rv13V_1, lin3_apply, lin3_neg]) (by norm_num [rv13V_0, rv13V_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13V_0, rv13V_1])
    · exact cross_mem rv13V_0 rv13V_1 (!₂[0, 1, -2] : Space) 0 4 1 8 9 9 (13/16) (3/16) 0 (5/8) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13V_0, rv13V_1, lin3_apply, lin3_neg]) (by norm_num [rv13V_0, rv13V_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13V_0, rv13V_1])
    · exact cross_mem rv13V_0 rv13V_1 (!₂[0, 1, -2] : Space) 0 4 3 8 9 10 (27/44) (29/88) (5/88) (5/11) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13V_0, rv13V_1, lin3_apply, lin3_neg]) (by norm_num [rv13V_0, rv13V_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13V_0, rv13V_1])
    · exact cross_mem rv13V_0 rv13V_1 (!₂[0, 1, -2] : Space) 0 4 6 8 9 9 (1/2) (1/2) 0 (5/12) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13V_0, rv13V_1, lin3_apply, lin3_neg]) (by norm_num [rv13V_0, rv13V_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13V_0, rv13V_1])
    · exact cross_mem rv13V_0 rv13V_1 (!₂[0, 1, -2] : Space) 0 4 7 8 15 15 (2/3) (1/3) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13V_0, rv13V_1, lin3_apply, lin3_neg]) (by norm_num [rv13V_0, rv13V_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13V_0, rv13V_1])
    · exact cross_mem rv13V_0 rv13V_1 (!₂[0, 1, -2] : Space) 0 4 9 8 9 9 (1/4) (3/4) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13V_0, rv13V_1, lin3_apply, lin3_neg]) (by norm_num [rv13V_0, rv13V_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13V_0, rv13V_1])
    · exact cross_mem rv13V_0 rv13V_1 (!₂[0, 1, -2] : Space) 0 4 11 8 9 10 (1/12) (1/12) (5/6) (5/6) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13V_0, rv13V_1, lin3_apply, lin3_neg]) (by norm_num [rv13V_0, rv13V_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13V_0, rv13V_1])
    · exact cross_mem rv13V_0 rv13V_1 (!₂[0, 1, -2] : Space) 0 4 12 8 9 13 (3/56) (33/56) (5/14) (5/7) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13V_0, rv13V_1, lin3_apply, lin3_neg]) (by norm_num [rv13V_0, rv13V_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13V_0, rv13V_1])
    · exact cross_mem rv13V_0 rv13V_1 (!₂[0, 1, -2] : Space) 0 4 14 13 15 15 (2/3) (1/3) 0 (5/6) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13V_0, rv13V_1, lin3_apply, lin3_neg]) (by norm_num [rv13V_0, rv13V_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13V_0, rv13V_1])
    · exact cross_mem rv13V_0 rv13V_1 (!₂[0, 1, -2] : Space) 0 5 1 8 10 10 (17/20) (3/20) 0 (7/10) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13V_0, rv13V_1, lin3_apply, lin3_neg]) (by norm_num [rv13V_0, rv13V_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13V_0, rv13V_1])
    · exact cross_mem rv13V_0 rv13V_1 (!₂[0, 1, -2] : Space) 0 5 3 8 9 10 (33/52) (7/104) (31/104) (7/13) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13V_0, rv13V_1, lin3_apply, lin3_neg]) (by norm_num [rv13V_0, rv13V_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13V_0, rv13V_1])
    · exact cross_mem rv13V_0 rv13V_1 (!₂[0, 1, -2] : Space) 0 5 6 8 15 15 (2/3) (1/3) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13V_0, rv13V_1, lin3_apply, lin3_neg]) (by norm_num [rv13V_0, rv13V_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13V_0, rv13V_1])
    · exact cross_mem rv13V_0 rv13V_1 (!₂[0, 1, -2] : Space) 0 5 7 8 10 10 (1/2) (1/2) 0 (7/12) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13V_0, rv13V_1, lin3_apply, lin3_neg]) (by norm_num [rv13V_0, rv13V_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13V_0, rv13V_1])
    · exact cross_mem rv13V_0 rv13V_1 (!₂[0, 1, -2] : Space) 0 5 9 8 9 10 (5/24) (7/12) (5/24) (7/12) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13V_0, rv13V_1, lin3_apply, lin3_neg]) (by norm_num [rv13V_0, rv13V_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13V_0, rv13V_1])
    · exact cross_mem rv13V_0 rv13V_1 (!₂[0, 1, -2] : Space) 0 5 11 8 10 10 (1/16) (15/16) 0 (7/8) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13V_0, rv13V_1, lin3_apply, lin3_neg]) (by norm_num [rv13V_0, rv13V_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13V_0, rv13V_1])
    · exact cross_mem rv13V_0 rv13V_1 (!₂[0, 1, -2] : Space) 0 5 12 11 12 12 (5/6) (1/6) 0 (7/9) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13V_0, rv13V_1, lin3_apply, lin3_neg]) (by norm_num [rv13V_0, rv13V_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13V_0, rv13V_1])
    · exact cross_mem rv13V_0 rv13V_1 (!₂[0, 1, -2] : Space) 0 5 14 13 15 15 (1/2) (1/2) 0 (7/8) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13V_0, rv13V_1, lin3_apply, lin3_neg]) (by norm_num [rv13V_0, rv13V_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13V_0, rv13V_1])
    · exact cross_mem rv13V_0 rv13V_1 (!₂[0, 1, -2] : Space) 0 8 1 8 9 9 (1/4) (3/4) 0 (1/4) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13V_0, rv13V_1, lin3_apply, lin3_neg]) (by norm_num [rv13V_0, rv13V_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13V_0, rv13V_1])
    · exact cross_mem rv13V_0 rv13V_1 (!₂[0, 1, -2] : Space) 0 8 3 8 9 10 (3/28) (7/8) (1/56) (1/7) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13V_0, rv13V_1, lin3_apply, lin3_neg]) (by norm_num [rv13V_0, rv13V_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13V_0, rv13V_1])
    · exact cross_mem rv13V_0 rv13V_1 (!₂[0, 1, -2] : Space) 0 8 6 8 9 9 (1/16) (15/16) 0 (1/8) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13V_0, rv13V_1, lin3_apply, lin3_neg]) (by norm_num [rv13V_0, rv13V_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13V_0, rv13V_1])
    · exact cross_mem rv13V_0 rv13V_1 (!₂[0, 1, -2] : Space) 0 8 7 8 9 10 (1/12) (5/6) (1/12) (1/6) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13V_0, rv13V_1, lin3_apply, lin3_neg]) (by norm_num [rv13V_0, rv13V_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13V_0, rv13V_1])
    · exact cross_mem rv13V_0 rv13V_1 (!₂[0, 1, -2] : Space) 0 8 9 9 9 9 1 0 0 (1/6) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13V_0, rv13V_1, lin3_apply, lin3_neg]) (by norm_num [rv13V_0, rv13V_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13V_0, rv13V_1])
    · exact cross_mem rv13V_0 rv13V_1 (!₂[0, 1, -2] : Space) 0 8 11 8 15 15 (1/3) (2/3) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13V_0, rv13V_1, lin3_apply, lin3_neg]) (by norm_num [rv13V_0, rv13V_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13V_0, rv13V_1])
    · exact cross_mem rv13V_0 rv13V_1 (!₂[0, 1, -2] : Space) 0 8 12 11 11 11 1 0 0 (1/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13V_0, rv13V_1, lin3_apply, lin3_neg]) (by norm_num [rv13V_0, rv13V_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13V_0, rv13V_1])
    · exact cross_mem rv13V_0 rv13V_1 (!₂[0, 1, -2] : Space) 0 8 14 13 13 13 1 0 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13V_0, rv13V_1, lin3_apply, lin3_neg]) (by norm_num [rv13V_0, rv13V_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13V_0, rv13V_1])
    · exact cross_mem rv13V_0 rv13V_1 (!₂[0, 1, -2] : Space) 0 10 1 8 10 10 (5/8) (3/8) 0 (5/8) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13V_0, rv13V_1, lin3_apply, lin3_neg]) (by norm_num [rv13V_0, rv13V_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13V_0, rv13V_1])
    · exact cross_mem rv13V_0 rv13V_1 (!₂[0, 1, -2] : Space) 0 10 3 8 9 10 (15/44) (5/88) (53/88) (5/11) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13V_0, rv13V_1, lin3_apply, lin3_neg]) (by norm_num [rv13V_0, rv13V_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13V_0, rv13V_1])
    · exact cross_mem rv13V_0 rv13V_1 (!₂[0, 1, -2] : Space) 0 10 6 8 9 10 (5/24) (5/24) (7/12) (5/12) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13V_0, rv13V_1, lin3_apply, lin3_neg]) (by norm_num [rv13V_0, rv13V_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13V_0, rv13V_1])
    · exact cross_mem rv13V_0 rv13V_1 (!₂[0, 1, -2] : Space) 0 10 7 8 10 10 (1/4) (3/4) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13V_0, rv13V_1, lin3_apply, lin3_neg]) (by norm_num [rv13V_0, rv13V_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13V_0, rv13V_1])
    · exact cross_mem rv13V_0 rv13V_1 (!₂[0, 1, -2] : Space) 0 10 9 8 15 15 (1/3) (2/3) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13V_0, rv13V_1, lin3_apply, lin3_neg]) (by norm_num [rv13V_0, rv13V_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13V_0, rv13V_1])
    · exact cross_mem rv13V_0 rv13V_1 (!₂[0, 1, -2] : Space) 0 10 11 10 10 10 1 0 0 (5/6) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13V_0, rv13V_1, lin3_apply, lin3_neg]) (by norm_num [rv13V_0, rv13V_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13V_0, rv13V_1])
    · exact cross_mem rv13V_0 rv13V_1 (!₂[0, 1, -2] : Space) 0 10 12 8 9 15 (1/14) (3/7) (1/2) (5/7) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13V_0, rv13V_1, lin3_apply, lin3_neg]) (by norm_num [rv13V_0, rv13V_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13V_0, rv13V_1])
    · exact cross_mem rv13V_0 rv13V_1 (!₂[0, 1, -2] : Space) 0 10 14 13 15 15 (1/3) (2/3) 0 (5/6) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13V_0, rv13V_1, lin3_apply, lin3_neg]) (by norm_num [rv13V_0, rv13V_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13V_0, rv13V_1])
    · exact cross_mem rv13V_0 rv13V_1 (!₂[0, 1, -2] : Space) 0 13 1 8 9 10 (1/4) (3/40) (27/40) (2/5) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13V_0, rv13V_1, lin3_apply, lin3_neg]) (by norm_num [rv13V_0, rv13V_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13V_0, rv13V_1])
    · exact cross_mem rv13V_0 rv13V_1 (!₂[0, 1, -2] : Space) 0 13 3 9 10 10 (1/8) (7/8) 0 (1/4) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13V_0, rv13V_1, lin3_apply, lin3_neg]) (by norm_num [rv13V_0, rv13V_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13V_0, rv13V_1])
    · exact cross_mem rv13V_0 rv13V_1 (!₂[0, 1, -2] : Space) 0 13 6 11 12 12 (1/6) (5/6) 0 (2/9) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13V_0, rv13V_1, lin3_apply, lin3_neg]) (by norm_num [rv13V_0, rv13V_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13V_0, rv13V_1])
    · exact cross_mem rv13V_0 rv13V_1 (!₂[0, 1, -2] : Space) 0 13 7 8 9 12 (1/25) (9/175) (159/175) (2/7) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13V_0, rv13V_1, lin3_apply, lin3_neg]) (by norm_num [rv13V_0, rv13V_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13V_0, rv13V_1])
    · exact cross_mem rv13V_0 rv13V_1 (!₂[0, 1, -2] : Space) 0 13 9 8 9 14 (5/224) (39/224) (45/56) (2/7) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13V_0, rv13V_1, lin3_apply, lin3_neg]) (by norm_num [rv13V_0, rv13V_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13V_0, rv13V_1])
    · exact cross_mem rv13V_0 rv13V_1 (!₂[0, 1, -2] : Space) 0 13 11 12 12 12 1 0 0 (2/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13V_0, rv13V_1, lin3_apply, lin3_neg]) (by norm_num [rv13V_0, rv13V_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13V_0, rv13V_1])
    · exact cross_mem rv13V_0 rv13V_1 (!₂[0, 1, -2] : Space) 0 13 12 8 15 15 (1/6) (5/6) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13V_0, rv13V_1, lin3_apply, lin3_neg]) (by norm_num [rv13V_0, rv13V_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13V_0, rv13V_1])
    · exact cross_mem rv13V_0 rv13V_1 (!₂[0, 1, -2] : Space) 0 13 14 8 15 15 (1/18) (17/18) 0 (2/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13V_0, rv13V_1, lin3_apply, lin3_neg]) (by norm_num [rv13V_0, rv13V_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13V_0, rv13V_1])
    · exact cross_mem rv13V_0 rv13V_1 (!₂[0, 1, -2] : Space) 0 15 1 8 9 14 (1/16) (3/16) (3/4) (1/4) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13V_0, rv13V_1, lin3_apply, lin3_neg]) (by norm_num [rv13V_0, rv13V_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13V_0, rv13V_1])
    · exact cross_mem rv13V_0 rv13V_1 (!₂[0, 1, -2] : Space) 0 15 3 12 15 15 (3/7) (4/7) 0 (1/7) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13V_0, rv13V_1, lin3_apply, lin3_neg]) (by norm_num [rv13V_0, rv13V_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13V_0, rv13V_1])
    · exact cross_mem rv13V_0 rv13V_1 (!₂[0, 1, -2] : Space) 0 15 6 14 15 15 (1/2) (1/2) 0 (1/8) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13V_0, rv13V_1, lin3_apply, lin3_neg]) (by norm_num [rv13V_0, rv13V_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13V_0, rv13V_1])
    · exact cross_mem rv13V_0 rv13V_1 (!₂[0, 1, -2] : Space) 0 15 7 14 15 15 (2/3) (1/3) 0 (1/6) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13V_0, rv13V_1, lin3_apply, lin3_neg]) (by norm_num [rv13V_0, rv13V_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13V_0, rv13V_1])
    · exact cross_mem rv13V_0 rv13V_1 (!₂[0, 1, -2] : Space) 0 15 9 14 15 15 (1/3) (2/3) 0 (1/6) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13V_0, rv13V_1, lin3_apply, lin3_neg]) (by norm_num [rv13V_0, rv13V_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13V_0, rv13V_1])
    · exact cross_mem rv13V_0 rv13V_1 (!₂[0, 1, -2] : Space) 0 15 11 14 14 14 1 0 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13V_0, rv13V_1, lin3_apply, lin3_neg]) (by norm_num [rv13V_0, rv13V_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13V_0, rv13V_1])
    · exact cross_mem rv13V_0 rv13V_1 (!₂[0, 1, -2] : Space) 0 15 12 8 15 15 (1/18) (17/18) 0 (1/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13V_0, rv13V_1, lin3_apply, lin3_neg]) (by norm_num [rv13V_0, rv13V_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13V_0, rv13V_1])
    · exact cross_mem rv13V_0 rv13V_1 (!₂[0, 1, -2] : Space) 0 15 14 15 15 15 1 0 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13V_0, rv13V_1, lin3_apply, lin3_neg]) (by norm_num [rv13V_0, rv13V_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13V_0, rv13V_1])

/-- 13-V: the piece is the hull of its 16 corners -/
theorem area3_13V_hull : cell16 ∩ {z | inner ℝ (!₂[0, 1, -2] : Space) z ≤ 0} = convexHull ℝ (Set.range rv13V_1) := by
  rw [rp13V, rs13V_1]

set_option maxHeartbeats 8000000 in
/-- **Goldberg's row of 13-V**: 16 corners, 13 faces, 27 edges, formula 110227-6(10) -/
theorem area3_13V_row :
    Octahedra.FaceData (cell16 ∩ {z | inner ℝ (!₂[0, 1, -2] : Space) z ≤ 0}) 16 13 27 [(8, 1), (7, 1), (6, 0), (5, 2), (4, 2), (3, 7)] [(4, 6), (3, 10)] := by
  refine faceData_of_slack ![!₂[(-3), (-1), 1], !₂[(-2), (-2), 2], !₂[(-1), (-3), 1], !₂[(-1), (-1), 3], !₂[1, (-3), (-1)], !₂[1, 1, 3], !₂[2, 2, 2], !₂[3, 1, 1], !₂[(-3), 0, 0], !₂[1, (-8/3), (-4/3)], !₂[1, (8/3), (4/3)], !₂[(4/3), (-8/3), (-4/3)], !₂[(4/3), (8/3), (4/3)], !₂[2, (-2), (-1)], !₂[2, 2, 1], !₂[3, 0, 0]]
    ![(!₂[(-1), (-1), (-1)], 3), (!₂[(-1), (-1), 0], 4), (!₂[(-1), 0, 1], 4), (!₂[(-1), 1, 1], 3), (!₂[0, (-1), (-1)], 4), (!₂[0, (-1), 1], 4), (!₂[0, 1, (-2)], 0), (!₂[0, 1, 1], 4), (!₂[1, (-1), 0], 4), (!₂[1, (-1), 1], 3), (!₂[1, 0, 1], 4), (!₂[1, 1, (-1)], 3), (!₂[1, 1, 0], 4)]
    ![![true, true, true, true, false, false, false, false, false, false, false, false, false], ![false, true, true, false, false, true, false, false, false, false, false, false, false], ![true, true, false, false, false, true, false, false, false, true, false, false, false], ![false, false, true, true, false, true, false, false, false, true, false, false, false], ![true, false, false, false, true, false, false, false, true, true, false, false, false], ![false, false, false, true, false, false, false, true, false, true, true, false, false], ![false, false, false, false, false, false, false, true, false, false, true, false, true], ![false, false, false, false, false, false, false, false, false, true, true, true, true], ![true, false, false, true, false, false, true, false, false, false, false, false, false], ![true, false, false, false, true, false, true, false, false, false, false, false, false], ![false, false, false, true, false, false, true, true, false, false, false, false, false], ![false, false, false, false, true, false, true, false, true, false, false, false, false], ![false, false, false, false, false, false, true, true, false, false, false, false, true], ![false, false, false, false, false, false, true, false, true, true, false, false, false], ![false, false, false, false, false, false, true, false, false, false, false, true, true], ![false, false, false, false, false, false, true, false, false, true, false, true, false]]
    ![![0, 0, 0, 0, 4, 2, 3, 4, 6, 4, 6, 8, 8], ![1, 0, 0, 1, 4, 0, 6, 4, 4, 1, 4, 9, 8], ![0, 0, 2, 4, 2, 0, 5, 6, 2, 0, 4, 8, 8], ![4, 2, 0, 0, 6, 0, 7, 2, 4, 0, 2, 8, 6], ![0, 2, 6, 8, 0, 2, 1, 8, 0, 0, 4, 4, 6], ![8, 6, 2, 0, 8, 2, 5, 0, 4, 0, 0, 4, 2], ![9, 8, 4, 1, 8, 4, 2, 0, 4, 1, 0, 1, 0], ![8, 8, 6, 4, 6, 4, 1, 2, 2, 0, 0, 0, 0], ![0, 1, 1, 0, 4, 4, 0, 4, 7, 6, 7, 6, 7], ![0, (7/3), (19/3), 8, 0, (8/3), 0, 8, (1/3), (2/3), (13/3), (10/3), (17/3)], ![8, (23/3), (11/3), 0, 8, (16/3), 0, 0, (17/3), (10/3), (5/3), (2/3), (1/3)], ![(1/3), (8/3), (20/3), (25/3), 0, (8/3), 0, 8, 0, (1/3), 4, 3, (16/3)], ![(25/3), 8, 4, (1/3), 8, (16/3), 0, 0, (16/3), 3, (4/3), (1/3), 0], ![2, 4, 7, 8, 1, 3, 0, 7, 0, 0, 3, 2, 4], ![8, 8, 5, 2, 7, 5, 0, 1, 4, 2, 1, 0, 0], ![6, 7, 7, 6, 4, 4, 0, 4, 1, 0, 1, 0, 1]]
    ![(0, 2, 4, 1, 2), (0, 1, 2, 2, 0), (0, 1, 3, 1, 0), (0, 3, 5, 2, 0), (4, 9, 11, 0, 8), (1, 2, 3, 1, 2), (8, 9, 10, 0, 3), (5, 6, 10, 10, 3), (4, 11, 13, 4, 0), (2, 3, 4, 5, 0), (5, 6, 7, 7, 3), (7, 14, 15, 12, 9), (6, 7, 12, 10, 7)] (area3_13V_hull.trans rfl) ?_ (by decide) (by decide) (by decide) (by decide)
  intro i j
  fin_cases i <;> fin_cases j
  · show inner ℝ (!₂[(-1), (-1), (-1)] : Space) (!₂[(-3), (-1), 1] : Space) + 0 = 3 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), (-1), 0] : Space) (!₂[(-3), (-1), 1] : Space) + 0 = 4 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), 0, 1] : Space) (!₂[(-3), (-1), 1] : Space) + 0 = 4 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), 1, 1] : Space) (!₂[(-3), (-1), 1] : Space) + 0 = 3 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[0, (-1), (-1)] : Space) (!₂[(-3), (-1), 1] : Space) + 4 = 4 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-1), 1] : Space) (!₂[(-3), (-1), 1] : Space) + 2 = 4 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 1, (-2)] : Space) (!₂[(-3), (-1), 1] : Space) + 3 = 0 ∧ (0:ℝ) < 3
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 1, 1] : Space) (!₂[(-3), (-1), 1] : Space) + 4 = 4 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 0] : Space) (!₂[(-3), (-1), 1] : Space) + 6 = 4 ∧ (0:ℝ) < 6
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 1] : Space) (!₂[(-3), (-1), 1] : Space) + 4 = 3 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 0, 1] : Space) (!₂[(-3), (-1), 1] : Space) + 6 = 4 ∧ (0:ℝ) < 6
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 1, (-1)] : Space) (!₂[(-3), (-1), 1] : Space) + 8 = 3 ∧ (0:ℝ) < 8
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 1, 0] : Space) (!₂[(-3), (-1), 1] : Space) + 8 = 4 ∧ (0:ℝ) < 8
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
  · show inner ℝ (!₂[0, 1, (-2)] : Space) (!₂[(-2), (-2), 2] : Space) + 6 = 0 ∧ (0:ℝ) < 6
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 1, 1] : Space) (!₂[(-2), (-2), 2] : Space) + 4 = 4 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 0] : Space) (!₂[(-2), (-2), 2] : Space) + 4 = 4 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 1] : Space) (!₂[(-2), (-2), 2] : Space) + 1 = 3 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 0, 1] : Space) (!₂[(-2), (-2), 2] : Space) + 4 = 4 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 1, (-1)] : Space) (!₂[(-2), (-2), 2] : Space) + 9 = 3 ∧ (0:ℝ) < 9
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 1, 0] : Space) (!₂[(-2), (-2), 2] : Space) + 8 = 4 ∧ (0:ℝ) < 8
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
  · show inner ℝ (!₂[0, 1, (-2)] : Space) (!₂[(-1), (-3), 1] : Space) + 5 = 0 ∧ (0:ℝ) < 5
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 1, 1] : Space) (!₂[(-1), (-3), 1] : Space) + 6 = 4 ∧ (0:ℝ) < 6
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 0] : Space) (!₂[(-1), (-3), 1] : Space) + 2 = 4 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 1] : Space) (!₂[(-1), (-3), 1] : Space) + 0 = 3 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, 0, 1] : Space) (!₂[(-1), (-3), 1] : Space) + 4 = 4 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 1, (-1)] : Space) (!₂[(-1), (-3), 1] : Space) + 8 = 3 ∧ (0:ℝ) < 8
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 1, 0] : Space) (!₂[(-1), (-3), 1] : Space) + 8 = 4 ∧ (0:ℝ) < 8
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
  · show inner ℝ (!₂[0, 1, (-2)] : Space) (!₂[(-1), (-1), 3] : Space) + 7 = 0 ∧ (0:ℝ) < 7
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 1, 1] : Space) (!₂[(-1), (-1), 3] : Space) + 2 = 4 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 0] : Space) (!₂[(-1), (-1), 3] : Space) + 4 = 4 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 1] : Space) (!₂[(-1), (-1), 3] : Space) + 0 = 3 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, 0, 1] : Space) (!₂[(-1), (-1), 3] : Space) + 2 = 4 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 1, (-1)] : Space) (!₂[(-1), (-1), 3] : Space) + 8 = 3 ∧ (0:ℝ) < 8
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 1, 0] : Space) (!₂[(-1), (-1), 3] : Space) + 6 = 4 ∧ (0:ℝ) < 6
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
  · show inner ℝ (!₂[0, 1, (-2)] : Space) (!₂[1, (-3), (-1)] : Space) + 1 = 0 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 1, 1] : Space) (!₂[1, (-3), (-1)] : Space) + 8 = 4 ∧ (0:ℝ) < 8
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 0] : Space) (!₂[1, (-3), (-1)] : Space) + 0 = 4 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, (-1), 1] : Space) (!₂[1, (-3), (-1)] : Space) + 0 = 3 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, 0, 1] : Space) (!₂[1, (-3), (-1)] : Space) + 4 = 4 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 1, (-1)] : Space) (!₂[1, (-3), (-1)] : Space) + 4 = 3 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 1, 0] : Space) (!₂[1, (-3), (-1)] : Space) + 6 = 4 ∧ (0:ℝ) < 6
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
  · show inner ℝ (!₂[0, 1, (-2)] : Space) (!₂[1, 1, 3] : Space) + 5 = 0 ∧ (0:ℝ) < 5
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 1, 1] : Space) (!₂[1, 1, 3] : Space) + 0 = 4 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, (-1), 0] : Space) (!₂[1, 1, 3] : Space) + 4 = 4 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 1] : Space) (!₂[1, 1, 3] : Space) + 0 = 3 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, 0, 1] : Space) (!₂[1, 1, 3] : Space) + 0 = 4 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, 1, (-1)] : Space) (!₂[1, 1, 3] : Space) + 4 = 3 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 1, 0] : Space) (!₂[1, 1, 3] : Space) + 2 = 4 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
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
  · show inner ℝ (!₂[0, 1, (-2)] : Space) (!₂[2, 2, 2] : Space) + 2 = 0 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 1, 1] : Space) (!₂[2, 2, 2] : Space) + 0 = 4 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, (-1), 0] : Space) (!₂[2, 2, 2] : Space) + 4 = 4 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 1] : Space) (!₂[2, 2, 2] : Space) + 1 = 3 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 0, 1] : Space) (!₂[2, 2, 2] : Space) + 0 = 4 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, 1, (-1)] : Space) (!₂[2, 2, 2] : Space) + 1 = 3 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 1, 0] : Space) (!₂[2, 2, 2] : Space) + 0 = 4 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), (-1), (-1)] : Space) (!₂[3, 1, 1] : Space) + 8 = 3 ∧ (0:ℝ) < 8
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-1), 0] : Space) (!₂[3, 1, 1] : Space) + 8 = 4 ∧ (0:ℝ) < 8
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 0, 1] : Space) (!₂[3, 1, 1] : Space) + 6 = 4 ∧ (0:ℝ) < 6
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, 1] : Space) (!₂[3, 1, 1] : Space) + 4 = 3 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-1), (-1)] : Space) (!₂[3, 1, 1] : Space) + 6 = 4 ∧ (0:ℝ) < 6
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-1), 1] : Space) (!₂[3, 1, 1] : Space) + 4 = 4 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 1, (-2)] : Space) (!₂[3, 1, 1] : Space) + 1 = 0 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 1, 1] : Space) (!₂[3, 1, 1] : Space) + 2 = 4 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 0] : Space) (!₂[3, 1, 1] : Space) + 2 = 4 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 1] : Space) (!₂[3, 1, 1] : Space) + 0 = 3 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, 0, 1] : Space) (!₂[3, 1, 1] : Space) + 0 = 4 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, 1, (-1)] : Space) (!₂[3, 1, 1] : Space) + 0 = 3 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, 1, 0] : Space) (!₂[3, 1, 1] : Space) + 0 = 4 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), (-1), (-1)] : Space) (!₂[(-3), 0, 0] : Space) + 0 = 3 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), (-1), 0] : Space) (!₂[(-3), 0, 0] : Space) + 1 = 4 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 0, 1] : Space) (!₂[(-3), 0, 0] : Space) + 1 = 4 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, 1] : Space) (!₂[(-3), 0, 0] : Space) + 0 = 3 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[0, (-1), (-1)] : Space) (!₂[(-3), 0, 0] : Space) + 4 = 4 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-1), 1] : Space) (!₂[(-3), 0, 0] : Space) + 4 = 4 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 1, (-2)] : Space) (!₂[(-3), 0, 0] : Space) + 0 = 0 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[0, 1, 1] : Space) (!₂[(-3), 0, 0] : Space) + 4 = 4 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 0] : Space) (!₂[(-3), 0, 0] : Space) + 7 = 4 ∧ (0:ℝ) < 7
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 1] : Space) (!₂[(-3), 0, 0] : Space) + 6 = 3 ∧ (0:ℝ) < 6
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 0, 1] : Space) (!₂[(-3), 0, 0] : Space) + 7 = 4 ∧ (0:ℝ) < 7
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 1, (-1)] : Space) (!₂[(-3), 0, 0] : Space) + 6 = 3 ∧ (0:ℝ) < 6
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 1, 0] : Space) (!₂[(-3), 0, 0] : Space) + 7 = 4 ∧ (0:ℝ) < 7
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-1), (-1)] : Space) (!₂[1, (-8/3), (-4/3)] : Space) + 0 = 3 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), (-1), 0] : Space) (!₂[1, (-8/3), (-4/3)] : Space) + (7/3) = 4 ∧ (0:ℝ) < (7/3)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 0, 1] : Space) (!₂[1, (-8/3), (-4/3)] : Space) + (19/3) = 4 ∧ (0:ℝ) < (19/3)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, 1] : Space) (!₂[1, (-8/3), (-4/3)] : Space) + 8 = 3 ∧ (0:ℝ) < 8
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-1), (-1)] : Space) (!₂[1, (-8/3), (-4/3)] : Space) + 0 = 4 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[0, (-1), 1] : Space) (!₂[1, (-8/3), (-4/3)] : Space) + (8/3) = 4 ∧ (0:ℝ) < (8/3)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 1, (-2)] : Space) (!₂[1, (-8/3), (-4/3)] : Space) + 0 = 0 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[0, 1, 1] : Space) (!₂[1, (-8/3), (-4/3)] : Space) + 8 = 4 ∧ (0:ℝ) < 8
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 0] : Space) (!₂[1, (-8/3), (-4/3)] : Space) + (1/3) = 4 ∧ (0:ℝ) < (1/3)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 1] : Space) (!₂[1, (-8/3), (-4/3)] : Space) + (2/3) = 3 ∧ (0:ℝ) < (2/3)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 0, 1] : Space) (!₂[1, (-8/3), (-4/3)] : Space) + (13/3) = 4 ∧ (0:ℝ) < (13/3)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 1, (-1)] : Space) (!₂[1, (-8/3), (-4/3)] : Space) + (10/3) = 3 ∧ (0:ℝ) < (10/3)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 1, 0] : Space) (!₂[1, (-8/3), (-4/3)] : Space) + (17/3) = 4 ∧ (0:ℝ) < (17/3)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-1), (-1)] : Space) (!₂[1, (8/3), (4/3)] : Space) + 8 = 3 ∧ (0:ℝ) < 8
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-1), 0] : Space) (!₂[1, (8/3), (4/3)] : Space) + (23/3) = 4 ∧ (0:ℝ) < (23/3)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 0, 1] : Space) (!₂[1, (8/3), (4/3)] : Space) + (11/3) = 4 ∧ (0:ℝ) < (11/3)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, 1] : Space) (!₂[1, (8/3), (4/3)] : Space) + 0 = 3 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[0, (-1), (-1)] : Space) (!₂[1, (8/3), (4/3)] : Space) + 8 = 4 ∧ (0:ℝ) < 8
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-1), 1] : Space) (!₂[1, (8/3), (4/3)] : Space) + (16/3) = 4 ∧ (0:ℝ) < (16/3)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 1, (-2)] : Space) (!₂[1, (8/3), (4/3)] : Space) + 0 = 0 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[0, 1, 1] : Space) (!₂[1, (8/3), (4/3)] : Space) + 0 = 4 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, (-1), 0] : Space) (!₂[1, (8/3), (4/3)] : Space) + (17/3) = 4 ∧ (0:ℝ) < (17/3)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 1] : Space) (!₂[1, (8/3), (4/3)] : Space) + (10/3) = 3 ∧ (0:ℝ) < (10/3)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 0, 1] : Space) (!₂[1, (8/3), (4/3)] : Space) + (5/3) = 4 ∧ (0:ℝ) < (5/3)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 1, (-1)] : Space) (!₂[1, (8/3), (4/3)] : Space) + (2/3) = 3 ∧ (0:ℝ) < (2/3)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 1, 0] : Space) (!₂[1, (8/3), (4/3)] : Space) + (1/3) = 4 ∧ (0:ℝ) < (1/3)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-1), (-1)] : Space) (!₂[(4/3), (-8/3), (-4/3)] : Space) + (1/3) = 3 ∧ (0:ℝ) < (1/3)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-1), 0] : Space) (!₂[(4/3), (-8/3), (-4/3)] : Space) + (8/3) = 4 ∧ (0:ℝ) < (8/3)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 0, 1] : Space) (!₂[(4/3), (-8/3), (-4/3)] : Space) + (20/3) = 4 ∧ (0:ℝ) < (20/3)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, 1] : Space) (!₂[(4/3), (-8/3), (-4/3)] : Space) + (25/3) = 3 ∧ (0:ℝ) < (25/3)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-1), (-1)] : Space) (!₂[(4/3), (-8/3), (-4/3)] : Space) + 0 = 4 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[0, (-1), 1] : Space) (!₂[(4/3), (-8/3), (-4/3)] : Space) + (8/3) = 4 ∧ (0:ℝ) < (8/3)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 1, (-2)] : Space) (!₂[(4/3), (-8/3), (-4/3)] : Space) + 0 = 0 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[0, 1, 1] : Space) (!₂[(4/3), (-8/3), (-4/3)] : Space) + 8 = 4 ∧ (0:ℝ) < 8
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 0] : Space) (!₂[(4/3), (-8/3), (-4/3)] : Space) + 0 = 4 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, (-1), 1] : Space) (!₂[(4/3), (-8/3), (-4/3)] : Space) + (1/3) = 3 ∧ (0:ℝ) < (1/3)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 0, 1] : Space) (!₂[(4/3), (-8/3), (-4/3)] : Space) + 4 = 4 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 1, (-1)] : Space) (!₂[(4/3), (-8/3), (-4/3)] : Space) + 3 = 3 ∧ (0:ℝ) < 3
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 1, 0] : Space) (!₂[(4/3), (-8/3), (-4/3)] : Space) + (16/3) = 4 ∧ (0:ℝ) < (16/3)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-1), (-1)] : Space) (!₂[(4/3), (8/3), (4/3)] : Space) + (25/3) = 3 ∧ (0:ℝ) < (25/3)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-1), 0] : Space) (!₂[(4/3), (8/3), (4/3)] : Space) + 8 = 4 ∧ (0:ℝ) < 8
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 0, 1] : Space) (!₂[(4/3), (8/3), (4/3)] : Space) + 4 = 4 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, 1] : Space) (!₂[(4/3), (8/3), (4/3)] : Space) + (1/3) = 3 ∧ (0:ℝ) < (1/3)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-1), (-1)] : Space) (!₂[(4/3), (8/3), (4/3)] : Space) + 8 = 4 ∧ (0:ℝ) < 8
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-1), 1] : Space) (!₂[(4/3), (8/3), (4/3)] : Space) + (16/3) = 4 ∧ (0:ℝ) < (16/3)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 1, (-2)] : Space) (!₂[(4/3), (8/3), (4/3)] : Space) + 0 = 0 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[0, 1, 1] : Space) (!₂[(4/3), (8/3), (4/3)] : Space) + 0 = 4 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, (-1), 0] : Space) (!₂[(4/3), (8/3), (4/3)] : Space) + (16/3) = 4 ∧ (0:ℝ) < (16/3)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 1] : Space) (!₂[(4/3), (8/3), (4/3)] : Space) + 3 = 3 ∧ (0:ℝ) < 3
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 0, 1] : Space) (!₂[(4/3), (8/3), (4/3)] : Space) + (4/3) = 4 ∧ (0:ℝ) < (4/3)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 1, (-1)] : Space) (!₂[(4/3), (8/3), (4/3)] : Space) + (1/3) = 3 ∧ (0:ℝ) < (1/3)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 1, 0] : Space) (!₂[(4/3), (8/3), (4/3)] : Space) + 0 = 4 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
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
  · show inner ℝ (!₂[0, 1, (-2)] : Space) (!₂[2, (-2), (-1)] : Space) + 0 = 0 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[0, 1, 1] : Space) (!₂[2, (-2), (-1)] : Space) + 7 = 4 ∧ (0:ℝ) < 7
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 0] : Space) (!₂[2, (-2), (-1)] : Space) + 0 = 4 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, (-1), 1] : Space) (!₂[2, (-2), (-1)] : Space) + 0 = 3 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, 0, 1] : Space) (!₂[2, (-2), (-1)] : Space) + 3 = 4 ∧ (0:ℝ) < 3
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 1, (-1)] : Space) (!₂[2, (-2), (-1)] : Space) + 2 = 3 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 1, 0] : Space) (!₂[2, (-2), (-1)] : Space) + 4 = 4 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-1), (-1)] : Space) (!₂[2, 2, 1] : Space) + 8 = 3 ∧ (0:ℝ) < 8
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-1), 0] : Space) (!₂[2, 2, 1] : Space) + 8 = 4 ∧ (0:ℝ) < 8
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 0, 1] : Space) (!₂[2, 2, 1] : Space) + 5 = 4 ∧ (0:ℝ) < 5
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, 1] : Space) (!₂[2, 2, 1] : Space) + 2 = 3 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-1), (-1)] : Space) (!₂[2, 2, 1] : Space) + 7 = 4 ∧ (0:ℝ) < 7
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-1), 1] : Space) (!₂[2, 2, 1] : Space) + 5 = 4 ∧ (0:ℝ) < 5
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 1, (-2)] : Space) (!₂[2, 2, 1] : Space) + 0 = 0 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[0, 1, 1] : Space) (!₂[2, 2, 1] : Space) + 1 = 4 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 0] : Space) (!₂[2, 2, 1] : Space) + 4 = 4 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 1] : Space) (!₂[2, 2, 1] : Space) + 2 = 3 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 0, 1] : Space) (!₂[2, 2, 1] : Space) + 1 = 4 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 1, (-1)] : Space) (!₂[2, 2, 1] : Space) + 0 = 3 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, 1, 0] : Space) (!₂[2, 2, 1] : Space) + 0 = 4 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), (-1), (-1)] : Space) (!₂[3, 0, 0] : Space) + 6 = 3 ∧ (0:ℝ) < 6
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-1), 0] : Space) (!₂[3, 0, 0] : Space) + 7 = 4 ∧ (0:ℝ) < 7
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 0, 1] : Space) (!₂[3, 0, 0] : Space) + 7 = 4 ∧ (0:ℝ) < 7
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, 1] : Space) (!₂[3, 0, 0] : Space) + 6 = 3 ∧ (0:ℝ) < 6
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-1), (-1)] : Space) (!₂[3, 0, 0] : Space) + 4 = 4 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-1), 1] : Space) (!₂[3, 0, 0] : Space) + 4 = 4 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 1, (-2)] : Space) (!₂[3, 0, 0] : Space) + 0 = 0 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[0, 1, 1] : Space) (!₂[3, 0, 0] : Space) + 4 = 4 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 0] : Space) (!₂[3, 0, 0] : Space) + 1 = 4 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 1] : Space) (!₂[3, 0, 0] : Space) + 0 = 3 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, 0, 1] : Space) (!₂[3, 0, 0] : Space) + 1 = 4 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 1, (-1)] : Space) (!₂[3, 0, 0] : Space) + 0 = 3 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, 1, 0] : Space) (!₂[3, 0, 0] : Space) + 1 = 4 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩

#print axioms area3_13V_row

end GoldbergRevisited
