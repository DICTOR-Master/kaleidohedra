import Area3Instances
import GoldbergRevisited.P4FamCert
/-!
# Area 3 (29 Dec 2026): Goldberg's row of 12-VIII in Lean

Written by `scripts/area3_gen_rows.py` of the atlas study. The half of the truncated octahedron of `area3_12VIII`.
The piece is proved equal to the convex hull of its listed corners (`area3_12VIII_hull`: the parent cut by one plane at a time,
`hull_cut` of the Part IV library), and the row (corners, faces, edges, faces by number of corners, corners by number of
faces) is `Octahedra.FaceData` by `faceData_of_slack` (`area3_12VIII_row`). With Claude (Anthropic).
-/
namespace GoldbergRevisited
open Set

noncomputable def rv12VIII_0 : Fin 24 → Space := ![!₂[2, 1, 0], !₂[2, 0, 1], !₂[2, 0, (-1)], !₂[2, (-1), 0], !₂[(-2), 1, 0], !₂[(-2), 0, 1], !₂[(-2), 0, (-1)], !₂[(-2), (-1), 0], !₂[1, 2, 0], !₂[0, 2, 1], !₂[0, 2, (-1)], !₂[(-1), 2, 0], !₂[1, (-2), 0], !₂[0, (-2), 1], !₂[0, (-2), (-1)], !₂[(-1), (-2), 0], !₂[1, 0, 2], !₂[0, 1, 2], !₂[0, (-1), 2], !₂[(-1), 0, 2], !₂[1, 0, (-2)], !₂[0, 1, (-2)], !₂[0, (-1), (-2)], !₂[(-1), 0, (-2)]]

theorem rp12VIII : truncOct = convexHull ℝ (Set.range rv12VIII_0) := by
  simp only [truncOct, toPts, rv12VIII_0, Matrix.range_cons, Matrix.range_empty, Set.union_empty, Set.singleton_union]

noncomputable def rv12VIII_1 : Fin 20 → Space := ![!₂[2, 0, (-1)], !₂[2, (-1), 0], !₂[(-2), 0, (-1)], !₂[(-2), (-1), 0], !₂[0, 2, (-1)], !₂[1, (-2), 0], !₂[0, (-2), (-1)], !₂[(-1), (-2), 0], !₂[1, 0, (-2)], !₂[0, 1, (-2)], !₂[0, (-1), (-2)], !₂[(-1), 0, (-2)], !₂[(-2), (-3/4), (1/4)], !₂[(-2), (3/4), (-1/4)], !₂[(-1/3), (-2), (2/3)], !₂[(-1/3), 2, (-2/3)], !₂[(1/3), (-2), (2/3)], !₂[(1/3), 2, (-2/3)], !₂[2, (-3/4), (1/4)], !₂[2, (3/4), (-1/4)]]

set_option maxHeartbeats 8000000 in
/-- 24 corners cut by `!₂[0, 1, 3] · z ≤ 0`: 20 corners (144 crossing segments) -/
theorem rs12VIII_1 : convexHull ℝ (Set.range rv12VIII_0) ∩ {z | inner ℝ (!₂[0, 1, 3] : Space) z ≤ 0} = convexHull ℝ (Set.range rv12VIII_1) := by
  refine hull_cut_le rv12VIII_0 rv12VIII_1 _ _ (hull_cut rv12VIII_0 rv12VIII_1 (!₂[0, 1, 3] : Space) 0 ![false, false, true, true, false, false, true, true, false, false, true, false, true, false, true, true, false, false, false, false, true, true, true, true] ?_ ?_ ?_ ?_ ?_)
  · intro i; fin_cases i <;> norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]
  · intro i; fin_cases i <;> norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]
  · intro k; fin_cases k
    · exact ⟨mem_hull_two rv12VIII_0 2 2 0 (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv12VIII_0, rv12VIII_1]), by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv12VIII_0 3 3 0 (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv12VIII_0, rv12VIII_1]), by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv12VIII_0 6 6 0 (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv12VIII_0, rv12VIII_1]), by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv12VIII_0 7 7 0 (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv12VIII_0, rv12VIII_1]), by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv12VIII_0 10 10 0 (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv12VIII_0, rv12VIII_1]), by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv12VIII_0 12 12 0 (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv12VIII_0, rv12VIII_1]), by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv12VIII_0 14 14 0 (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv12VIII_0, rv12VIII_1]), by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv12VIII_0 15 15 0 (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv12VIII_0, rv12VIII_1]), by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv12VIII_0 20 20 0 (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv12VIII_0, rv12VIII_1]), by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv12VIII_0 21 21 0 (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv12VIII_0, rv12VIII_1]), by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv12VIII_0 22 22 0 (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv12VIII_0, rv12VIII_1]), by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv12VIII_0 23 23 0 (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv12VIII_0, rv12VIII_1]), by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv12VIII_0 7 5 (1/4) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv12VIII_0, rv12VIII_1]), by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv12VIII_0 6 4 (3/4) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv12VIII_0, rv12VIII_1]), by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv12VIII_0 15 13 (2/3) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv12VIII_0, rv12VIII_1]), by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv12VIII_0 10 11 (1/3) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv12VIII_0, rv12VIII_1]), by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv12VIII_0 12 13 (2/3) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv12VIII_0, rv12VIII_1]), by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv12VIII_0 10 8 (1/3) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv12VIII_0, rv12VIII_1]), by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv12VIII_0 3 1 (1/4) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv12VIII_0, rv12VIII_1]), by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv12VIII_0 2 0 (3/4) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv12VIII_0, rv12VIII_1]), by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]⟩
  · intro i; fin_cases i
    · intro h; exact absurd h (by decide)
    · intro h; exact absurd h (by decide)
    · intro _; exact mem_hull_three rv12VIII_1 0 0 0 1 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv12VIII_0, rv12VIII_1])
    · intro _; exact mem_hull_three rv12VIII_1 1 1 1 1 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv12VIII_0, rv12VIII_1])
    · intro h; exact absurd h (by decide)
    · intro h; exact absurd h (by decide)
    · intro _; exact mem_hull_three rv12VIII_1 2 2 2 1 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv12VIII_0, rv12VIII_1])
    · intro _; exact mem_hull_three rv12VIII_1 3 3 3 1 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv12VIII_0, rv12VIII_1])
    · intro h; exact absurd h (by decide)
    · intro h; exact absurd h (by decide)
    · intro _; exact mem_hull_three rv12VIII_1 4 4 4 1 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv12VIII_0, rv12VIII_1])
    · intro h; exact absurd h (by decide)
    · intro _; exact mem_hull_three rv12VIII_1 5 5 5 1 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv12VIII_0, rv12VIII_1])
    · intro h; exact absurd h (by decide)
    · intro _; exact mem_hull_three rv12VIII_1 6 6 6 1 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv12VIII_0, rv12VIII_1])
    · intro _; exact mem_hull_three rv12VIII_1 7 7 7 1 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv12VIII_0, rv12VIII_1])
    · intro h; exact absurd h (by decide)
    · intro h; exact absurd h (by decide)
    · intro h; exact absurd h (by decide)
    · intro h; exact absurd h (by decide)
    · intro _; exact mem_hull_three rv12VIII_1 8 8 8 1 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv12VIII_0, rv12VIII_1])
    · intro _; exact mem_hull_three rv12VIII_1 9 9 9 1 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv12VIII_0, rv12VIII_1])
    · intro _; exact mem_hull_three rv12VIII_1 10 10 10 1 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv12VIII_0, rv12VIII_1])
    · intro _; exact mem_hull_three rv12VIII_1 11 11 11 1 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv12VIII_0, rv12VIII_1])
  · intro i j
    fin_cases i <;> fin_cases j <;> first | (intro hi _; exact absurd hi (by decide)) | (intro _ hj; exact absurd hj (by decide)) | (intro _ _)
    · exact cross_mem rv12VIII_0 rv12VIII_1 (!₂[0, 1, 3] : Space) 0 2 0 19 19 19 1 0 0 (3/4) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12VIII_0, rv12VIII_1])
    · exact cross_mem rv12VIII_0 rv12VIII_1 (!₂[0, 1, 3] : Space) 0 2 1 18 19 19 (1/2) (1/2) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12VIII_0, rv12VIII_1])
    · exact cross_mem rv12VIII_0 rv12VIII_1 (!₂[0, 1, 3] : Space) 0 2 4 13 19 19 (3/4) (1/4) 0 (3/4) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12VIII_0, rv12VIII_1])
    · exact cross_mem rv12VIII_0 rv12VIII_1 (!₂[0, 1, 3] : Space) 0 2 5 12 19 19 (1/2) (1/2) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12VIII_0, rv12VIII_1])
    · exact cross_mem rv12VIII_0 rv12VIII_1 (!₂[0, 1, 3] : Space) 0 2 8 17 19 19 (9/25) (16/25) 0 (3/5) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12VIII_0, rv12VIII_1])
    · exact cross_mem rv12VIII_0 rv12VIII_1 (!₂[0, 1, 3] : Space) 0 2 9 13 19 19 (3/16) (13/16) 0 (3/8) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12VIII_0, rv12VIII_1])
    · exact cross_mem rv12VIII_0 rv12VIII_1 (!₂[0, 1, 3] : Space) 0 2 11 14 17 17 (1/5) (4/5) 0 (3/5) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12VIII_0, rv12VIII_1])
    · exact cross_mem rv12VIII_0 rv12VIII_1 (!₂[0, 1, 3] : Space) 0 2 13 12 14 18 (1/40) (3/5) (3/8) (3/4) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12VIII_0, rv12VIII_1])
    · exact cross_mem rv12VIII_0 rv12VIII_1 (!₂[0, 1, 3] : Space) 0 2 16 12 18 19 (1/12) (5/12) (1/2) (1/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12VIII_0, rv12VIII_1])
    · exact cross_mem rv12VIII_0 rv12VIII_1 (!₂[0, 1, 3] : Space) 0 2 17 12 14 19 (2/25) (3/25) (4/5) (3/10) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12VIII_0, rv12VIII_1])
    · exact cross_mem rv12VIII_0 rv12VIII_1 (!₂[0, 1, 3] : Space) 0 2 18 12 15 18 (19/176) (3/22) (133/176) (3/8) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12VIII_0, rv12VIII_1])
    · exact cross_mem rv12VIII_0 rv12VIII_1 (!₂[0, 1, 3] : Space) 0 2 19 12 14 19 (2/15) (1/5) (2/3) (1/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12VIII_0, rv12VIII_1])
    · exact cross_mem rv12VIII_0 rv12VIII_1 (!₂[0, 1, 3] : Space) 0 3 0 18 19 19 (1/2) (1/2) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12VIII_0, rv12VIII_1])
    · exact cross_mem rv12VIII_0 rv12VIII_1 (!₂[0, 1, 3] : Space) 0 3 1 18 18 18 1 0 0 (1/4) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12VIII_0, rv12VIII_1])
    · exact cross_mem rv12VIII_0 rv12VIII_1 (!₂[0, 1, 3] : Space) 0 3 4 12 19 19 (1/2) (1/2) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12VIII_0, rv12VIII_1])
    · exact cross_mem rv12VIII_0 rv12VIII_1 (!₂[0, 1, 3] : Space) 0 3 5 12 18 18 (1/4) (3/4) 0 (1/4) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12VIII_0, rv12VIII_1])
    · exact cross_mem rv12VIII_0 rv12VIII_1 (!₂[0, 1, 3] : Space) 0 3 8 12 18 19 (1/12) (5/12) (1/2) (1/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12VIII_0, rv12VIII_1])
    · exact cross_mem rv12VIII_0 rv12VIII_1 (!₂[0, 1, 3] : Space) 0 3 9 12 15 18 (1/33) (1/11) (29/33) (1/6) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12VIII_0, rv12VIII_1])
    · exact cross_mem rv12VIII_0 rv12VIII_1 (!₂[0, 1, 3] : Space) 0 3 11 12 14 19 (2/15) (1/5) (2/3) (1/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12VIII_0, rv12VIII_1])
    · exact cross_mem rv12VIII_0 rv12VIII_1 (!₂[0, 1, 3] : Space) 0 3 13 16 18 18 (3/5) (2/5) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12VIII_0, rv12VIII_1])
    · exact cross_mem rv12VIII_0 rv12VIII_1 (!₂[0, 1, 3] : Space) 0 3 16 16 18 18 (3/35) (32/35) 0 (1/7) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12VIII_0, rv12VIII_1])
    · exact cross_mem rv12VIII_0 rv12VIII_1 (!₂[0, 1, 3] : Space) 0 3 17 12 18 18 (1/16) (15/16) 0 (1/8) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12VIII_0, rv12VIII_1])
    · exact cross_mem rv12VIII_0 rv12VIII_1 (!₂[0, 1, 3] : Space) 0 3 18 16 18 18 (1/5) (4/5) 0 (1/6) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12VIII_0, rv12VIII_1])
    · exact cross_mem rv12VIII_0 rv12VIII_1 (!₂[0, 1, 3] : Space) 0 3 19 12 14 18 (2/35) (3/35) (6/7) (1/7) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12VIII_0, rv12VIII_1])
    · exact cross_mem rv12VIII_0 rv12VIII_1 (!₂[0, 1, 3] : Space) 0 6 0 13 19 19 (1/4) (3/4) 0 (3/4) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12VIII_0, rv12VIII_1])
    · exact cross_mem rv12VIII_0 rv12VIII_1 (!₂[0, 1, 3] : Space) 0 6 1 12 19 19 (1/2) (1/2) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12VIII_0, rv12VIII_1])
    · exact cross_mem rv12VIII_0 rv12VIII_1 (!₂[0, 1, 3] : Space) 0 6 4 13 13 13 1 0 0 (3/4) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12VIII_0, rv12VIII_1])
    · exact cross_mem rv12VIII_0 rv12VIII_1 (!₂[0, 1, 3] : Space) 0 6 5 12 13 13 (1/2) (1/2) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12VIII_0, rv12VIII_1])
    · exact cross_mem rv12VIII_0 rv12VIII_1 (!₂[0, 1, 3] : Space) 0 6 8 15 16 16 (4/5) (1/5) 0 (3/5) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12VIII_0, rv12VIII_1])
    · exact cross_mem rv12VIII_0 rv12VIII_1 (!₂[0, 1, 3] : Space) 0 6 9 13 19 19 (13/16) (3/16) 0 (3/8) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12VIII_0, rv12VIII_1])
    · exact cross_mem rv12VIII_0 rv12VIII_1 (!₂[0, 1, 3] : Space) 0 6 11 13 15 15 (16/25) (9/25) 0 (3/5) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12VIII_0, rv12VIII_1])
    · exact cross_mem rv12VIII_0 rv12VIII_1 (!₂[0, 1, 3] : Space) 0 6 13 12 13 16 (9/28) (1/28) (9/14) (3/4) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12VIII_0, rv12VIII_1])
    · exact cross_mem rv12VIII_0 rv12VIII_1 (!₂[0, 1, 3] : Space) 0 6 16 12 13 18 (1/4) (1/2) (1/4) (1/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12VIII_0, rv12VIII_1])
    · exact cross_mem rv12VIII_0 rv12VIII_1 (!₂[0, 1, 3] : Space) 0 6 17 12 13 15 (3/5) (1/25) (9/25) (3/10) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12VIII_0, rv12VIII_1])
    · exact cross_mem rv12VIII_0 rv12VIII_1 (!₂[0, 1, 3] : Space) 0 6 18 12 13 16 (9/56) (29/56) (9/28) (3/8) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12VIII_0, rv12VIII_1])
    · exact cross_mem rv12VIII_0 rv12VIII_1 (!₂[0, 1, 3] : Space) 0 6 19 12 13 14 (2/15) (2/3) (1/5) (1/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12VIII_0, rv12VIII_1])
    · exact cross_mem rv12VIII_0 rv12VIII_1 (!₂[0, 1, 3] : Space) 0 7 0 12 19 19 (1/2) (1/2) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12VIII_0, rv12VIII_1])
    · exact cross_mem rv12VIII_0 rv12VIII_1 (!₂[0, 1, 3] : Space) 0 7 1 12 18 18 (3/4) (1/4) 0 (1/4) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12VIII_0, rv12VIII_1])
    · exact cross_mem rv12VIII_0 rv12VIII_1 (!₂[0, 1, 3] : Space) 0 7 4 12 13 13 (1/2) (1/2) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12VIII_0, rv12VIII_1])
    · exact cross_mem rv12VIII_0 rv12VIII_1 (!₂[0, 1, 3] : Space) 0 7 5 12 12 12 1 0 0 (1/4) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12VIII_0, rv12VIII_1])
    · exact cross_mem rv12VIII_0 rv12VIII_1 (!₂[0, 1, 3] : Space) 0 7 8 12 13 18 (1/4) (1/2) (1/4) (1/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12VIII_0, rv12VIII_1])
    · exact cross_mem rv12VIII_0 rv12VIII_1 (!₂[0, 1, 3] : Space) 0 7 9 12 13 14 (7/15) (1/3) (1/5) (1/6) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12VIII_0, rv12VIII_1])
    · exact cross_mem rv12VIII_0 rv12VIII_1 (!₂[0, 1, 3] : Space) 0 7 11 12 13 14 (2/15) (2/3) (1/5) (1/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12VIII_0, rv12VIII_1])
    · exact cross_mem rv12VIII_0 rv12VIII_1 (!₂[0, 1, 3] : Space) 0 7 13 12 14 14 (2/5) (3/5) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12VIII_0, rv12VIII_1])
    · exact cross_mem rv12VIII_0 rv12VIII_1 (!₂[0, 1, 3] : Space) 0 7 16 12 13 14 (3/5) (1/7) (9/35) (1/7) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12VIII_0, rv12VIII_1])
    · exact cross_mem rv12VIII_0 rv12VIII_1 (!₂[0, 1, 3] : Space) 0 7 17 12 18 18 (15/16) (1/16) 0 (1/8) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12VIII_0, rv12VIII_1])
    · exact cross_mem rv12VIII_0 rv12VIII_1 (!₂[0, 1, 3] : Space) 0 7 18 12 14 14 (4/5) (1/5) 0 (1/6) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12VIII_0, rv12VIII_1])
    · exact cross_mem rv12VIII_0 rv12VIII_1 (!₂[0, 1, 3] : Space) 0 7 19 12 14 14 (32/35) (3/35) 0 (1/7) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12VIII_0, rv12VIII_1])
    · exact cross_mem rv12VIII_0 rv12VIII_1 (!₂[0, 1, 3] : Space) 0 10 0 17 19 19 (3/5) (2/5) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12VIII_0, rv12VIII_1])
    · exact cross_mem rv12VIII_0 rv12VIII_1 (!₂[0, 1, 3] : Space) 0 10 1 12 15 19 (1/68) (21/34) (25/68) (1/4) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12VIII_0, rv12VIII_1])
    · exact cross_mem rv12VIII_0 rv12VIII_1 (!₂[0, 1, 3] : Space) 0 10 4 13 15 15 (2/5) (3/5) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12VIII_0, rv12VIII_1])
    · exact cross_mem rv12VIII_0 rv12VIII_1 (!₂[0, 1, 3] : Space) 0 10 5 12 13 17 (1/28) (9/28) (9/14) (1/4) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12VIII_0, rv12VIII_1])
    · exact cross_mem rv12VIII_0 rv12VIII_1 (!₂[0, 1, 3] : Space) 0 10 8 17 17 17 1 0 0 (1/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12VIII_0, rv12VIII_1])
    · exact cross_mem rv12VIII_0 rv12VIII_1 (!₂[0, 1, 3] : Space) 0 10 9 15 17 17 (1/2) (1/2) 0 (1/6) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12VIII_0, rv12VIII_1])
    · exact cross_mem rv12VIII_0 rv12VIII_1 (!₂[0, 1, 3] : Space) 0 10 11 15 15 15 1 0 0 (1/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12VIII_0, rv12VIII_1])
    · exact cross_mem rv12VIII_0 rv12VIII_1 (!₂[0, 1, 3] : Space) 0 10 13 12 19 19 (1/2) (1/2) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12VIII_0, rv12VIII_1])
    · exact cross_mem rv12VIII_0 rv12VIII_1 (!₂[0, 1, 3] : Space) 0 10 16 12 14 17 (8/105) (2/105) (19/21) (1/7) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12VIII_0, rv12VIII_1])
    · exact cross_mem rv12VIII_0 rv12VIII_1 (!₂[0, 1, 3] : Space) 0 10 17 12 15 17 (1/22) (15/44) (27/44) (1/8) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12VIII_0, rv12VIII_1])
    · exact cross_mem rv12VIII_0 rv12VIII_1 (!₂[0, 1, 3] : Space) 0 10 18 12 14 17 (2/15) (1/30) (5/6) (1/6) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12VIII_0, rv12VIII_1])
    · exact cross_mem rv12VIII_0 rv12VIII_1 (!₂[0, 1, 3] : Space) 0 10 19 12 13 17 (1/49) (9/49) (39/49) (1/7) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12VIII_0, rv12VIII_1])
    · exact cross_mem rv12VIII_0 rv12VIII_1 (!₂[0, 1, 3] : Space) 0 12 0 12 18 19 (1/12) (5/12) (1/2) (2/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12VIII_0, rv12VIII_1])
    · exact cross_mem rv12VIII_0 rv12VIII_1 (!₂[0, 1, 3] : Space) 0 12 1 16 18 18 (9/25) (16/25) 0 (2/5) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12VIII_0, rv12VIII_1])
    · exact cross_mem rv12VIII_0 rv12VIII_1 (!₂[0, 1, 3] : Space) 0 12 4 12 13 18 (1/4) (1/2) (1/4) (2/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12VIII_0, rv12VIII_1])
    · exact cross_mem rv12VIII_0 rv12VIII_1 (!₂[0, 1, 3] : Space) 0 12 5 14 17 17 (4/5) (1/5) 0 (2/5) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12VIII_0, rv12VIII_1])
    · exact cross_mem rv12VIII_0 rv12VIII_1 (!₂[0, 1, 3] : Space) 0 12 8 12 14 19 (2/15) (1/5) (2/3) (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12VIII_0, rv12VIII_1])
    · exact cross_mem rv12VIII_0 rv12VIII_1 (!₂[0, 1, 3] : Space) 0 12 9 12 14 18 (19/70) (3/35) (9/14) (2/7) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12VIII_0, rv12VIII_1])
    · exact cross_mem rv12VIII_0 rv12VIII_1 (!₂[0, 1, 3] : Space) 0 12 11 12 19 19 (1/2) (1/2) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12VIII_0, rv12VIII_1])
    · exact cross_mem rv12VIII_0 rv12VIII_1 (!₂[0, 1, 3] : Space) 0 12 13 16 16 16 1 0 0 (2/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12VIII_0, rv12VIII_1])
    · exact cross_mem rv12VIII_0 rv12VIII_1 (!₂[0, 1, 3] : Space) 0 12 16 16 18 18 (3/5) (2/5) 0 (1/4) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12VIII_0, rv12VIII_1])
    · exact cross_mem rv12VIII_0 rv12VIII_1 (!₂[0, 1, 3] : Space) 0 12 17 12 14 18 (1/30) (7/15) (1/2) (2/9) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12VIII_0, rv12VIII_1])
    · exact cross_mem rv12VIII_0 rv12VIII_1 (!₂[0, 1, 3] : Space) 0 12 18 16 18 18 (27/35) (8/35) 0 (2/7) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12VIII_0, rv12VIII_1])
    · exact cross_mem rv12VIII_0 rv12VIII_1 (!₂[0, 1, 3] : Space) 0 12 19 12 14 18 (1/40) (3/5) (3/8) (1/4) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12VIII_0, rv12VIII_1])
    · exact cross_mem rv12VIII_0 rv12VIII_1 (!₂[0, 1, 3] : Space) 0 14 0 12 14 19 (2/45) (1/15) (8/9) (5/6) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12VIII_0, rv12VIII_1])
    · exact cross_mem rv12VIII_0 rv12VIII_1 (!₂[0, 1, 3] : Space) 0 14 1 12 18 18 (3/16) (13/16) 0 (5/8) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12VIII_0, rv12VIII_1])
    · exact cross_mem rv12VIII_0 rv12VIII_1 (!₂[0, 1, 3] : Space) 0 14 4 12 13 15 (1/3) (7/15) (1/5) (5/6) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12VIII_0, rv12VIII_1])
    · exact cross_mem rv12VIII_0 rv12VIII_1 (!₂[0, 1, 3] : Space) 0 14 5 12 18 18 (13/16) (3/16) 0 (5/8) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12VIII_0, rv12VIII_1])
    · exact cross_mem rv12VIII_0 rv12VIII_1 (!₂[0, 1, 3] : Space) 0 14 8 12 15 19 (19/119) (33/119) (67/119) (5/7) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12VIII_0, rv12VIII_1])
    · exact cross_mem rv12VIII_0 rv12VIII_1 (!₂[0, 1, 3] : Space) 0 14 9 12 19 19 (1/2) (1/2) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12VIII_0, rv12VIII_1])
    · exact cross_mem rv12VIII_0 rv12VIII_1 (!₂[0, 1, 3] : Space) 0 14 11 12 13 17 (19/49) (3/49) (27/49) (5/7) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12VIII_0, rv12VIII_1])
    · exact cross_mem rv12VIII_0 rv12VIII_1 (!₂[0, 1, 3] : Space) 0 14 13 14 16 16 (1/2) (1/2) 0 (5/6) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12VIII_0, rv12VIII_1])
    · exact cross_mem rv12VIII_0 rv12VIII_1 (!₂[0, 1, 3] : Space) 0 14 16 12 14 18 (5/22) (3/11) (1/2) (5/11) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12VIII_0, rv12VIII_1])
    · exact cross_mem rv12VIII_0 rv12VIII_1 (!₂[0, 1, 3] : Space) 0 14 17 12 18 18 (1/2) (1/2) 0 (5/12) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12VIII_0, rv12VIII_1])
    · exact cross_mem rv12VIII_0 rv12VIII_1 (!₂[0, 1, 3] : Space) 0 14 18 12 14 18 (3/20) (3/5) (1/4) (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12VIII_0, rv12VIII_1])
    · exact cross_mem rv12VIII_0 rv12VIII_1 (!₂[0, 1, 3] : Space) 0 14 19 12 13 16 (1/77) (25/77) (51/77) (5/11) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12VIII_0, rv12VIII_1])
    · exact cross_mem rv12VIII_0 rv12VIII_1 (!₂[0, 1, 3] : Space) 0 15 0 12 14 19 (2/15) (1/5) (2/3) (2/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12VIII_0, rv12VIII_1])
    · exact cross_mem rv12VIII_0 rv12VIII_1 (!₂[0, 1, 3] : Space) 0 15 1 15 16 16 (1/5) (4/5) 0 (2/5) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12VIII_0, rv12VIII_1])
    · exact cross_mem rv12VIII_0 rv12VIII_1 (!₂[0, 1, 3] : Space) 0 15 4 12 13 14 (2/15) (2/3) (1/5) (2/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12VIII_0, rv12VIII_1])
    · exact cross_mem rv12VIII_0 rv12VIII_1 (!₂[0, 1, 3] : Space) 0 15 5 12 14 14 (16/25) (9/25) 0 (2/5) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12VIII_0, rv12VIII_1])
    · exact cross_mem rv12VIII_0 rv12VIII_1 (!₂[0, 1, 3] : Space) 0 15 8 12 19 19 (1/2) (1/2) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12VIII_0, rv12VIII_1])
    · exact cross_mem rv12VIII_0 rv12VIII_1 (!₂[0, 1, 3] : Space) 0 15 9 12 13 16 (3/49) (19/49) (27/49) (2/7) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12VIII_0, rv12VIII_1])
    · exact cross_mem rv12VIII_0 rv12VIII_1 (!₂[0, 1, 3] : Space) 0 15 11 12 13 18 (1/4) (1/2) (1/4) (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12VIII_0, rv12VIII_1])
    · exact cross_mem rv12VIII_0 rv12VIII_1 (!₂[0, 1, 3] : Space) 0 15 13 14 14 14 1 0 0 (2/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12VIII_0, rv12VIII_1])
    · exact cross_mem rv12VIII_0 rv12VIII_1 (!₂[0, 1, 3] : Space) 0 15 16 12 13 16 (9/28) (1/28) (9/14) (1/4) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12VIII_0, rv12VIII_1])
    · exact cross_mem rv12VIII_0 rv12VIII_1 (!₂[0, 1, 3] : Space) 0 15 17 12 13 14 (2/45) (2/9) (11/15) (2/9) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12VIII_0, rv12VIII_1])
    · exact cross_mem rv12VIII_0 rv12VIII_1 (!₂[0, 1, 3] : Space) 0 15 18 12 14 14 (8/35) (27/35) 0 (2/7) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12VIII_0, rv12VIII_1])
    · exact cross_mem rv12VIII_0 rv12VIII_1 (!₂[0, 1, 3] : Space) 0 15 19 12 14 14 (2/5) (3/5) 0 (1/4) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12VIII_0, rv12VIII_1])
    · exact cross_mem rv12VIII_0 rv12VIII_1 (!₂[0, 1, 3] : Space) 0 20 0 17 19 19 (3/35) (32/35) 0 (6/7) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12VIII_0, rv12VIII_1])
    · exact cross_mem rv12VIII_0 rv12VIII_1 (!₂[0, 1, 3] : Space) 0 20 1 12 18 19 (1/12) (5/12) (1/2) (2/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12VIII_0, rv12VIII_1])
    · exact cross_mem rv12VIII_0 rv12VIII_1 (!₂[0, 1, 3] : Space) 0 20 4 12 13 15 (1/7) (3/5) (9/35) (6/7) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12VIII_0, rv12VIII_1])
    · exact cross_mem rv12VIII_0 rv12VIII_1 (!₂[0, 1, 3] : Space) 0 20 5 12 13 18 (1/4) (1/2) (1/4) (2/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12VIII_0, rv12VIII_1])
    · exact cross_mem rv12VIII_0 rv12VIII_1 (!₂[0, 1, 3] : Space) 0 20 8 17 19 19 (3/5) (2/5) 0 (3/4) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12VIII_0, rv12VIII_1])
    · exact cross_mem rv12VIII_0 rv12VIII_1 (!₂[0, 1, 3] : Space) 0 20 9 12 15 19 (25/187) (81/187) (81/187) (6/11) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12VIII_0, rv12VIII_1])
    · exact cross_mem rv12VIII_0 rv12VIII_1 (!₂[0, 1, 3] : Space) 0 20 11 12 13 17 (1/28) (9/28) (9/14) (3/4) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12VIII_0, rv12VIII_1])
    · exact cross_mem rv12VIII_0 rv12VIII_1 (!₂[0, 1, 3] : Space) 0 20 13 12 14 18 (1/70) (27/35) (3/14) (6/7) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12VIII_0, rv12VIII_1])
    · exact cross_mem rv12VIII_0 rv12VIII_1 (!₂[0, 1, 3] : Space) 0 20 16 12 14 19 (2/15) (1/5) (2/3) (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12VIII_0, rv12VIII_1])
    · exact cross_mem rv12VIII_0 rv12VIII_1 (!₂[0, 1, 3] : Space) 0 20 17 12 13 19 (5/26) (9/52) (33/52) (6/13) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12VIII_0, rv12VIII_1])
    · exact cross_mem rv12VIII_0 rv12VIII_1 (!₂[0, 1, 3] : Space) 0 20 18 12 13 18 (1/4) (3/22) (27/44) (6/11) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12VIII_0, rv12VIII_1])
    · exact cross_mem rv12VIII_0 rv12VIII_1 (!₂[0, 1, 3] : Space) 0 20 19 12 19 19 (1/2) (1/2) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12VIII_0, rv12VIII_1])
    · exact cross_mem rv12VIII_0 rv12VIII_1 (!₂[0, 1, 3] : Space) 0 21 0 17 19 19 (1/5) (4/5) 0 (5/6) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12VIII_0, rv12VIII_1])
    · exact cross_mem rv12VIII_0 rv12VIII_1 (!₂[0, 1, 3] : Space) 0 21 1 12 14 19 (19/120) (1/20) (19/24) (5/8) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12VIII_0, rv12VIII_1])
    · exact cross_mem rv12VIII_0 rv12VIII_1 (!₂[0, 1, 3] : Space) 0 21 4 13 15 15 (4/5) (1/5) 0 (5/6) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12VIII_0, rv12VIII_1])
    · exact cross_mem rv12VIII_0 rv12VIII_1 (!₂[0, 1, 3] : Space) 0 21 5 12 13 17 (29/56) (9/56) (9/28) (5/8) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12VIII_0, rv12VIII_1])
    · exact cross_mem rv12VIII_0 rv12VIII_1 (!₂[0, 1, 3] : Space) 0 21 8 17 19 19 (27/35) (8/35) 0 (5/7) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12VIII_0, rv12VIII_1])
    · exact cross_mem rv12VIII_0 rv12VIII_1 (!₂[0, 1, 3] : Space) 0 21 9 12 14 17 (2/15) (1/30) (5/6) (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12VIII_0, rv12VIII_1])
    · exact cross_mem rv12VIII_0 rv12VIII_1 (!₂[0, 1, 3] : Space) 0 21 11 13 15 15 (8/35) (27/35) 0 (5/7) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12VIII_0, rv12VIII_1])
    · exact cross_mem rv12VIII_0 rv12VIII_1 (!₂[0, 1, 3] : Space) 0 21 13 12 14 18 (3/20) (3/5) (1/4) (5/6) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12VIII_0, rv12VIII_1])
    · exact cross_mem rv12VIII_0 rv12VIII_1 (!₂[0, 1, 3] : Space) 0 21 16 12 13 19 (3/22) (1/4) (27/44) (5/11) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12VIII_0, rv12VIII_1])
    · exact cross_mem rv12VIII_0 rv12VIII_1 (!₂[0, 1, 3] : Space) 0 21 17 12 14 17 (4/45) (17/90) (13/18) (5/12) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12VIII_0, rv12VIII_1])
    · exact cross_mem rv12VIII_0 rv12VIII_1 (!₂[0, 1, 3] : Space) 0 21 18 12 19 19 (1/2) (1/2) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12VIII_0, rv12VIII_1])
    · exact cross_mem rv12VIII_0 rv12VIII_1 (!₂[0, 1, 3] : Space) 0 21 19 12 13 19 (3/22) (21/44) (17/44) (5/11) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12VIII_0, rv12VIII_1])
    · exact cross_mem rv12VIII_0 rv12VIII_1 (!₂[0, 1, 3] : Space) 0 22 0 13 19 19 (1/16) (15/16) 0 (7/8) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12VIII_0, rv12VIII_1])
    · exact cross_mem rv12VIII_0 rv12VIII_1 (!₂[0, 1, 3] : Space) 0 22 1 12 15 18 (3/55) (9/55) (43/55) (7/10) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12VIII_0, rv12VIII_1])
    · exact cross_mem rv12VIII_0 rv12VIII_1 (!₂[0, 1, 3] : Space) 0 22 4 13 19 19 (15/16) (1/16) 0 (7/8) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12VIII_0, rv12VIII_1])
    · exact cross_mem rv12VIII_0 rv12VIII_1 (!₂[0, 1, 3] : Space) 0 22 5 12 13 14 (1/25) (3/5) (9/25) (7/10) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12VIII_0, rv12VIII_1])
    · exact cross_mem rv12VIII_0 rv12VIII_1 (!₂[0, 1, 3] : Space) 0 22 8 12 15 19 (1/51) (25/51) (25/51) (7/9) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12VIII_0, rv12VIII_1])
    · exact cross_mem rv12VIII_0 rv12VIII_1 (!₂[0, 1, 3] : Space) 0 22 9 13 19 19 (1/2) (1/2) 0 (7/12) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12VIII_0, rv12VIII_1])
    · exact cross_mem rv12VIII_0 rv12VIII_1 (!₂[0, 1, 3] : Space) 0 22 11 12 13 15 (2/9) (2/45) (11/15) (7/9) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12VIII_0, rv12VIII_1])
    · exact cross_mem rv12VIII_0 rv12VIII_1 (!₂[0, 1, 3] : Space) 0 22 13 12 14 16 (1/10) (3/20) (3/4) (7/8) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12VIII_0, rv12VIII_1])
    · exact cross_mem rv12VIII_0 rv12VIII_1 (!₂[0, 1, 3] : Space) 0 22 16 12 13 18 (9/52) (5/26) (33/52) (7/13) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12VIII_0, rv12VIII_1])
    · exact cross_mem rv12VIII_0 rv12VIII_1 (!₂[0, 1, 3] : Space) 0 22 17 12 19 19 (1/2) (1/2) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12VIII_0, rv12VIII_1])
    · exact cross_mem rv12VIII_0 rv12VIII_1 (!₂[0, 1, 3] : Space) 0 22 18 12 14 18 (23/60) (1/5) (5/12) (7/12) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12VIII_0, rv12VIII_1])
    · exact cross_mem rv12VIII_0 rv12VIII_1 (!₂[0, 1, 3] : Space) 0 22 19 12 13 18 (23/52) (5/26) (19/52) (7/13) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12VIII_0, rv12VIII_1])
    · exact cross_mem rv12VIII_0 rv12VIII_1 (!₂[0, 1, 3] : Space) 0 23 0 12 15 19 (4/119) (15/119) (100/119) (6/7) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12VIII_0, rv12VIII_1])
    · exact cross_mem rv12VIII_0 rv12VIII_1 (!₂[0, 1, 3] : Space) 0 23 1 12 14 19 (2/15) (1/5) (2/3) (2/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12VIII_0, rv12VIII_1])
    · exact cross_mem rv12VIII_0 rv12VIII_1 (!₂[0, 1, 3] : Space) 0 23 4 13 15 15 (32/35) (3/35) 0 (6/7) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12VIII_0, rv12VIII_1])
    · exact cross_mem rv12VIII_0 rv12VIII_1 (!₂[0, 1, 3] : Space) 0 23 5 12 13 14 (2/15) (2/3) (1/5) (2/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12VIII_0, rv12VIII_1])
    · exact cross_mem rv12VIII_0 rv12VIII_1 (!₂[0, 1, 3] : Space) 0 23 8 12 15 19 (1/68) (21/34) (25/68) (3/4) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12VIII_0, rv12VIII_1])
    · exact cross_mem rv12VIII_0 rv12VIII_1 (!₂[0, 1, 3] : Space) 0 23 9 12 13 17 (25/77) (1/77) (51/77) (6/11) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12VIII_0, rv12VIII_1])
    · exact cross_mem rv12VIII_0 rv12VIII_1 (!₂[0, 1, 3] : Space) 0 23 11 13 15 15 (2/5) (3/5) 0 (3/4) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12VIII_0, rv12VIII_1])
    · exact cross_mem rv12VIII_0 rv12VIII_1 (!₂[0, 1, 3] : Space) 0 23 13 12 13 16 (9/49) (1/49) (39/49) (6/7) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12VIII_0, rv12VIII_1])
    · exact cross_mem rv12VIII_0 rv12VIII_1 (!₂[0, 1, 3] : Space) 0 23 16 12 19 19 (1/2) (1/2) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12VIII_0, rv12VIII_1])
    · exact cross_mem rv12VIII_0 rv12VIII_1 (!₂[0, 1, 3] : Space) 0 23 17 12 13 19 (5/26) (23/52) (19/52) (6/13) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12VIII_0, rv12VIII_1])
    · exact cross_mem rv12VIII_0 rv12VIII_1 (!₂[0, 1, 3] : Space) 0 23 18 12 13 18 (21/44) (3/22) (17/44) (6/11) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12VIII_0, rv12VIII_1])
    · exact cross_mem rv12VIII_0 rv12VIII_1 (!₂[0, 1, 3] : Space) 0 23 19 12 13 18 (1/4) (1/2) (1/4) (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by norm_num [rv12VIII_0, rv12VIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv12VIII_0, rv12VIII_1])

/-- 12-VIII: the piece is the hull of its 20 corners -/
theorem area3_12VIII_hull : truncOct ∩ {z | inner ℝ (!₂[0, 1, 3] : Space) z ≤ 0} = convexHull ℝ (Set.range rv12VIII_1) := by
  rw [rp12VIII, rs12VIII_1]

set_option maxHeartbeats 8000000 in
/-- **Goldberg's row of 12-VIII**: 20 corners, 12 faces, 30 edges, formula 104151-(20) -/
theorem area3_12VIII_row :
    Octahedra.FaceData (truncOct ∩ {z | inner ℝ (!₂[0, 1, 3] : Space) z ≤ 0}) 20 12 30 [(8, 1), (7, 0), (6, 4), (5, 1), (4, 5), (3, 1)] [(3, 20)] := by
  refine faceData_of_slack ![!₂[2, 0, (-1)], !₂[2, (-1), 0], !₂[(-2), 0, (-1)], !₂[(-2), (-1), 0], !₂[0, 2, (-1)], !₂[1, (-2), 0], !₂[0, (-2), (-1)], !₂[(-1), (-2), 0], !₂[1, 0, (-2)], !₂[0, 1, (-2)], !₂[0, (-1), (-2)], !₂[(-1), 0, (-2)], !₂[(-2), (-3/4), (1/4)], !₂[(-2), (3/4), (-1/4)], !₂[(-1/3), (-2), (2/3)], !₂[(-1/3), 2, (-2/3)], !₂[(1/3), (-2), (2/3)], !₂[(1/3), 2, (-2/3)], !₂[2, (-3/4), (1/4)], !₂[2, (3/4), (-1/4)]]
    ![(!₂[(-1), (-1), (-1)], 3), (!₂[(-1), (-1), 1], 3), (!₂[(-1), 0, 0], 2), (!₂[(-1), 1, (-1)], 3), (!₂[0, (-1), 0], 2), (!₂[0, 0, (-1)], 2), (!₂[0, 1, 0], 2), (!₂[0, 1, 3], 0), (!₂[1, (-1), (-1)], 3), (!₂[1, (-1), 1], 3), (!₂[1, 0, 0], 2), (!₂[1, 1, (-1)], 3)]
    ![![false, false, false, false, false, false, false, false, true, false, true, true], ![false, false, false, false, false, false, false, false, true, true, true, false], ![true, false, true, true, false, false, false, false, false, false, false, false], ![true, true, true, false, false, false, false, false, false, false, false, false], ![false, false, false, true, false, false, true, false, false, false, false, true], ![false, false, false, false, true, false, false, false, true, true, false, false], ![true, false, false, false, true, false, false, false, true, false, false, false], ![true, true, false, false, true, false, false, false, false, false, false, false], ![false, false, false, false, false, true, false, false, true, false, false, true], ![false, false, false, true, false, true, false, false, false, false, false, true], ![true, false, false, false, false, true, false, false, true, false, false, false], ![true, false, false, true, false, true, false, false, false, false, false, false], ![false, true, true, false, false, false, false, true, false, false, false, false], ![false, false, true, true, false, false, false, true, false, false, false, false], ![false, true, false, false, true, false, false, true, false, false, false, false], ![false, false, false, true, false, false, true, true, false, false, false, false], ![false, false, false, false, true, false, false, true, false, true, false, false], ![false, false, false, false, false, false, true, true, false, false, false, true], ![false, false, false, false, false, false, false, true, false, true, true, false], ![false, false, false, false, false, false, false, true, false, false, true, true]]
    ![![4, 6, 4, 4, 2, 1, 2, 3, 0, 2, 0, 0], ![4, 4, 4, 6, 1, 2, 3, 1, 0, 0, 0, 2], ![0, 2, 0, 0, 2, 1, 2, 3, 4, 6, 4, 4], ![0, 0, 0, 2, 1, 2, 3, 1, 4, 4, 4, 6], ![4, 6, 2, 0, 4, 1, 0, 1, 4, 6, 2, 0], ![2, 2, 3, 6, 0, 2, 4, 2, 0, 0, 1, 4], ![0, 2, 2, 4, 0, 1, 4, 5, 0, 2, 2, 4], ![0, 0, 1, 4, 0, 2, 4, 2, 2, 2, 3, 6], ![2, 6, 3, 2, 2, 0, 2, 6, 0, 4, 1, 0], ![2, 6, 2, 0, 3, 0, 1, 5, 2, 6, 2, 0], ![0, 4, 2, 2, 1, 0, 3, 7, 0, 4, 2, 2], ![0, 4, 1, 0, 2, 0, 2, 6, 2, 6, 3, 2], ![(1/2), 0, 0, 2, (5/4), (9/4), (11/4), 0, (9/2), 4, 4, 6], ![(3/2), 2, 0, 0, (11/4), (7/4), (5/4), 0, (11/2), 6, 4, 4], ![(4/3), 0, (5/3), (16/3), 0, (8/3), 4, 0, 2, (2/3), (7/3), 6], ![4, (16/3), (5/3), 0, 4, (4/3), 0, 0, (14/3), 6, (7/3), (2/3)], ![2, (2/3), (7/3), 6, 0, (8/3), 4, 0, (4/3), 0, (5/3), (16/3)], ![(14/3), 6, (7/3), (2/3), 4, (4/3), 0, 0, 4, (16/3), (5/3), 0], ![(9/2), 4, 4, 6, (5/4), (9/4), (11/4), 0, (1/2), 0, 0, 2], ![(11/2), 6, 4, 4, (11/4), (7/4), (5/4), 0, (3/2), 2, 0, 0]]
    ![(2, 3, 6, 2, 3), (3, 7, 12, 0, 2), (2, 3, 12, 0, 3), (2, 11, 4, 0, 2), (5, 6, 7, 8, 9), (8, 9, 10, 11, 8), (4, 15, 17, 3, 11), (12, 13, 14, 2, 1), (0, 1, 5, 10, 11), (1, 5, 16, 8, 10), (0, 1, 18, 8, 11), (0, 8, 4, 8, 10)] (area3_12VIII_hull.trans rfl) ?_ (by decide) (by decide) (by decide) (by decide)
  intro i j
  fin_cases i <;> fin_cases j
  · show inner ℝ (!₂[(-1), (-1), (-1)] : Space) (!₂[2, 0, (-1)] : Space) + 4 = 3 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-1), 1] : Space) (!₂[2, 0, (-1)] : Space) + 6 = 3 ∧ (0:ℝ) < 6
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 0, 0] : Space) (!₂[2, 0, (-1)] : Space) + 4 = 2 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, (-1)] : Space) (!₂[2, 0, (-1)] : Space) + 4 = 3 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-1), 0] : Space) (!₂[2, 0, (-1)] : Space) + 2 = 2 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 0, (-1)] : Space) (!₂[2, 0, (-1)] : Space) + 1 = 2 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 1, 0] : Space) (!₂[2, 0, (-1)] : Space) + 2 = 2 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 1, 3] : Space) (!₂[2, 0, (-1)] : Space) + 3 = 0 ∧ (0:ℝ) < 3
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), (-1)] : Space) (!₂[2, 0, (-1)] : Space) + 0 = 3 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, (-1), 1] : Space) (!₂[2, 0, (-1)] : Space) + 2 = 3 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 0, 0] : Space) (!₂[2, 0, (-1)] : Space) + 0 = 2 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, 1, (-1)] : Space) (!₂[2, 0, (-1)] : Space) + 0 = 3 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), (-1), (-1)] : Space) (!₂[2, (-1), 0] : Space) + 4 = 3 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-1), 1] : Space) (!₂[2, (-1), 0] : Space) + 4 = 3 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 0, 0] : Space) (!₂[2, (-1), 0] : Space) + 4 = 2 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, (-1)] : Space) (!₂[2, (-1), 0] : Space) + 6 = 3 ∧ (0:ℝ) < 6
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-1), 0] : Space) (!₂[2, (-1), 0] : Space) + 1 = 2 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 0, (-1)] : Space) (!₂[2, (-1), 0] : Space) + 2 = 2 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 1, 0] : Space) (!₂[2, (-1), 0] : Space) + 3 = 2 ∧ (0:ℝ) < 3
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 1, 3] : Space) (!₂[2, (-1), 0] : Space) + 1 = 0 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), (-1)] : Space) (!₂[2, (-1), 0] : Space) + 0 = 3 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, (-1), 1] : Space) (!₂[2, (-1), 0] : Space) + 0 = 3 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, 0, 0] : Space) (!₂[2, (-1), 0] : Space) + 0 = 2 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, 1, (-1)] : Space) (!₂[2, (-1), 0] : Space) + 2 = 3 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-1), (-1)] : Space) (!₂[(-2), 0, (-1)] : Space) + 0 = 3 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), (-1), 1] : Space) (!₂[(-2), 0, (-1)] : Space) + 2 = 3 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 0, 0] : Space) (!₂[(-2), 0, (-1)] : Space) + 0 = 2 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), 1, (-1)] : Space) (!₂[(-2), 0, (-1)] : Space) + 0 = 3 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[0, (-1), 0] : Space) (!₂[(-2), 0, (-1)] : Space) + 2 = 2 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 0, (-1)] : Space) (!₂[(-2), 0, (-1)] : Space) + 1 = 2 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 1, 0] : Space) (!₂[(-2), 0, (-1)] : Space) + 2 = 2 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 1, 3] : Space) (!₂[(-2), 0, (-1)] : Space) + 3 = 0 ∧ (0:ℝ) < 3
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), (-1)] : Space) (!₂[(-2), 0, (-1)] : Space) + 4 = 3 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 1] : Space) (!₂[(-2), 0, (-1)] : Space) + 6 = 3 ∧ (0:ℝ) < 6
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 0, 0] : Space) (!₂[(-2), 0, (-1)] : Space) + 4 = 2 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 1, (-1)] : Space) (!₂[(-2), 0, (-1)] : Space) + 4 = 3 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-1), (-1)] : Space) (!₂[(-2), (-1), 0] : Space) + 0 = 3 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), (-1), 1] : Space) (!₂[(-2), (-1), 0] : Space) + 0 = 3 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), 0, 0] : Space) (!₂[(-2), (-1), 0] : Space) + 0 = 2 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), 1, (-1)] : Space) (!₂[(-2), (-1), 0] : Space) + 2 = 3 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-1), 0] : Space) (!₂[(-2), (-1), 0] : Space) + 1 = 2 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 0, (-1)] : Space) (!₂[(-2), (-1), 0] : Space) + 2 = 2 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 1, 0] : Space) (!₂[(-2), (-1), 0] : Space) + 3 = 2 ∧ (0:ℝ) < 3
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 1, 3] : Space) (!₂[(-2), (-1), 0] : Space) + 1 = 0 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), (-1)] : Space) (!₂[(-2), (-1), 0] : Space) + 4 = 3 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 1] : Space) (!₂[(-2), (-1), 0] : Space) + 4 = 3 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 0, 0] : Space) (!₂[(-2), (-1), 0] : Space) + 4 = 2 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 1, (-1)] : Space) (!₂[(-2), (-1), 0] : Space) + 6 = 3 ∧ (0:ℝ) < 6
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-1), (-1)] : Space) (!₂[0, 2, (-1)] : Space) + 4 = 3 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-1), 1] : Space) (!₂[0, 2, (-1)] : Space) + 6 = 3 ∧ (0:ℝ) < 6
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 0, 0] : Space) (!₂[0, 2, (-1)] : Space) + 2 = 2 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, (-1)] : Space) (!₂[0, 2, (-1)] : Space) + 0 = 3 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[0, (-1), 0] : Space) (!₂[0, 2, (-1)] : Space) + 4 = 2 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 0, (-1)] : Space) (!₂[0, 2, (-1)] : Space) + 1 = 2 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 1, 0] : Space) (!₂[0, 2, (-1)] : Space) + 0 = 2 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[0, 1, 3] : Space) (!₂[0, 2, (-1)] : Space) + 1 = 0 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), (-1)] : Space) (!₂[0, 2, (-1)] : Space) + 4 = 3 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 1] : Space) (!₂[0, 2, (-1)] : Space) + 6 = 3 ∧ (0:ℝ) < 6
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 0, 0] : Space) (!₂[0, 2, (-1)] : Space) + 2 = 2 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 1, (-1)] : Space) (!₂[0, 2, (-1)] : Space) + 0 = 3 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), (-1), (-1)] : Space) (!₂[1, (-2), 0] : Space) + 2 = 3 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-1), 1] : Space) (!₂[1, (-2), 0] : Space) + 2 = 3 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 0, 0] : Space) (!₂[1, (-2), 0] : Space) + 3 = 2 ∧ (0:ℝ) < 3
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, (-1)] : Space) (!₂[1, (-2), 0] : Space) + 6 = 3 ∧ (0:ℝ) < 6
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-1), 0] : Space) (!₂[1, (-2), 0] : Space) + 0 = 2 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[0, 0, (-1)] : Space) (!₂[1, (-2), 0] : Space) + 2 = 2 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 1, 0] : Space) (!₂[1, (-2), 0] : Space) + 4 = 2 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 1, 3] : Space) (!₂[1, (-2), 0] : Space) + 2 = 0 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), (-1)] : Space) (!₂[1, (-2), 0] : Space) + 0 = 3 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, (-1), 1] : Space) (!₂[1, (-2), 0] : Space) + 0 = 3 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, 0, 0] : Space) (!₂[1, (-2), 0] : Space) + 1 = 2 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 1, (-1)] : Space) (!₂[1, (-2), 0] : Space) + 4 = 3 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-1), (-1)] : Space) (!₂[0, (-2), (-1)] : Space) + 0 = 3 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), (-1), 1] : Space) (!₂[0, (-2), (-1)] : Space) + 2 = 3 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 0, 0] : Space) (!₂[0, (-2), (-1)] : Space) + 2 = 2 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, (-1)] : Space) (!₂[0, (-2), (-1)] : Space) + 4 = 3 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-1), 0] : Space) (!₂[0, (-2), (-1)] : Space) + 0 = 2 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[0, 0, (-1)] : Space) (!₂[0, (-2), (-1)] : Space) + 1 = 2 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 1, 0] : Space) (!₂[0, (-2), (-1)] : Space) + 4 = 2 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 1, 3] : Space) (!₂[0, (-2), (-1)] : Space) + 5 = 0 ∧ (0:ℝ) < 5
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), (-1)] : Space) (!₂[0, (-2), (-1)] : Space) + 0 = 3 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, (-1), 1] : Space) (!₂[0, (-2), (-1)] : Space) + 2 = 3 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 0, 0] : Space) (!₂[0, (-2), (-1)] : Space) + 2 = 2 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 1, (-1)] : Space) (!₂[0, (-2), (-1)] : Space) + 4 = 3 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-1), (-1)] : Space) (!₂[(-1), (-2), 0] : Space) + 0 = 3 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), (-1), 1] : Space) (!₂[(-1), (-2), 0] : Space) + 0 = 3 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), 0, 0] : Space) (!₂[(-1), (-2), 0] : Space) + 1 = 2 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, (-1)] : Space) (!₂[(-1), (-2), 0] : Space) + 4 = 3 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-1), 0] : Space) (!₂[(-1), (-2), 0] : Space) + 0 = 2 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[0, 0, (-1)] : Space) (!₂[(-1), (-2), 0] : Space) + 2 = 2 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 1, 0] : Space) (!₂[(-1), (-2), 0] : Space) + 4 = 2 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 1, 3] : Space) (!₂[(-1), (-2), 0] : Space) + 2 = 0 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), (-1)] : Space) (!₂[(-1), (-2), 0] : Space) + 2 = 3 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 1] : Space) (!₂[(-1), (-2), 0] : Space) + 2 = 3 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 0, 0] : Space) (!₂[(-1), (-2), 0] : Space) + 3 = 2 ∧ (0:ℝ) < 3
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 1, (-1)] : Space) (!₂[(-1), (-2), 0] : Space) + 6 = 3 ∧ (0:ℝ) < 6
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-1), (-1)] : Space) (!₂[1, 0, (-2)] : Space) + 2 = 3 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-1), 1] : Space) (!₂[1, 0, (-2)] : Space) + 6 = 3 ∧ (0:ℝ) < 6
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 0, 0] : Space) (!₂[1, 0, (-2)] : Space) + 3 = 2 ∧ (0:ℝ) < 3
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, (-1)] : Space) (!₂[1, 0, (-2)] : Space) + 2 = 3 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-1), 0] : Space) (!₂[1, 0, (-2)] : Space) + 2 = 2 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 0, (-1)] : Space) (!₂[1, 0, (-2)] : Space) + 0 = 2 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[0, 1, 0] : Space) (!₂[1, 0, (-2)] : Space) + 2 = 2 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 1, 3] : Space) (!₂[1, 0, (-2)] : Space) + 6 = 0 ∧ (0:ℝ) < 6
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), (-1)] : Space) (!₂[1, 0, (-2)] : Space) + 0 = 3 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, (-1), 1] : Space) (!₂[1, 0, (-2)] : Space) + 4 = 3 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 0, 0] : Space) (!₂[1, 0, (-2)] : Space) + 1 = 2 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 1, (-1)] : Space) (!₂[1, 0, (-2)] : Space) + 0 = 3 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), (-1), (-1)] : Space) (!₂[0, 1, (-2)] : Space) + 2 = 3 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-1), 1] : Space) (!₂[0, 1, (-2)] : Space) + 6 = 3 ∧ (0:ℝ) < 6
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 0, 0] : Space) (!₂[0, 1, (-2)] : Space) + 2 = 2 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, (-1)] : Space) (!₂[0, 1, (-2)] : Space) + 0 = 3 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[0, (-1), 0] : Space) (!₂[0, 1, (-2)] : Space) + 3 = 2 ∧ (0:ℝ) < 3
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 0, (-1)] : Space) (!₂[0, 1, (-2)] : Space) + 0 = 2 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[0, 1, 0] : Space) (!₂[0, 1, (-2)] : Space) + 1 = 2 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 1, 3] : Space) (!₂[0, 1, (-2)] : Space) + 5 = 0 ∧ (0:ℝ) < 5
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), (-1)] : Space) (!₂[0, 1, (-2)] : Space) + 2 = 3 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 1] : Space) (!₂[0, 1, (-2)] : Space) + 6 = 3 ∧ (0:ℝ) < 6
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 0, 0] : Space) (!₂[0, 1, (-2)] : Space) + 2 = 2 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 1, (-1)] : Space) (!₂[0, 1, (-2)] : Space) + 0 = 3 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), (-1), (-1)] : Space) (!₂[0, (-1), (-2)] : Space) + 0 = 3 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), (-1), 1] : Space) (!₂[0, (-1), (-2)] : Space) + 4 = 3 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 0, 0] : Space) (!₂[0, (-1), (-2)] : Space) + 2 = 2 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, (-1)] : Space) (!₂[0, (-1), (-2)] : Space) + 2 = 3 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-1), 0] : Space) (!₂[0, (-1), (-2)] : Space) + 1 = 2 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 0, (-1)] : Space) (!₂[0, (-1), (-2)] : Space) + 0 = 2 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[0, 1, 0] : Space) (!₂[0, (-1), (-2)] : Space) + 3 = 2 ∧ (0:ℝ) < 3
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 1, 3] : Space) (!₂[0, (-1), (-2)] : Space) + 7 = 0 ∧ (0:ℝ) < 7
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), (-1)] : Space) (!₂[0, (-1), (-2)] : Space) + 0 = 3 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, (-1), 1] : Space) (!₂[0, (-1), (-2)] : Space) + 4 = 3 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 0, 0] : Space) (!₂[0, (-1), (-2)] : Space) + 2 = 2 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 1, (-1)] : Space) (!₂[0, (-1), (-2)] : Space) + 2 = 3 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-1), (-1)] : Space) (!₂[(-1), 0, (-2)] : Space) + 0 = 3 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), (-1), 1] : Space) (!₂[(-1), 0, (-2)] : Space) + 4 = 3 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 0, 0] : Space) (!₂[(-1), 0, (-2)] : Space) + 1 = 2 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, (-1)] : Space) (!₂[(-1), 0, (-2)] : Space) + 0 = 3 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[0, (-1), 0] : Space) (!₂[(-1), 0, (-2)] : Space) + 2 = 2 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 0, (-1)] : Space) (!₂[(-1), 0, (-2)] : Space) + 0 = 2 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[0, 1, 0] : Space) (!₂[(-1), 0, (-2)] : Space) + 2 = 2 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 1, 3] : Space) (!₂[(-1), 0, (-2)] : Space) + 6 = 0 ∧ (0:ℝ) < 6
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), (-1)] : Space) (!₂[(-1), 0, (-2)] : Space) + 2 = 3 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 1] : Space) (!₂[(-1), 0, (-2)] : Space) + 6 = 3 ∧ (0:ℝ) < 6
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 0, 0] : Space) (!₂[(-1), 0, (-2)] : Space) + 3 = 2 ∧ (0:ℝ) < 3
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 1, (-1)] : Space) (!₂[(-1), 0, (-2)] : Space) + 2 = 3 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-1), (-1)] : Space) (!₂[(-2), (-3/4), (1/4)] : Space) + (1/2) = 3 ∧ (0:ℝ) < (1/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-1), 1] : Space) (!₂[(-2), (-3/4), (1/4)] : Space) + 0 = 3 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), 0, 0] : Space) (!₂[(-2), (-3/4), (1/4)] : Space) + 0 = 2 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), 1, (-1)] : Space) (!₂[(-2), (-3/4), (1/4)] : Space) + 2 = 3 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-1), 0] : Space) (!₂[(-2), (-3/4), (1/4)] : Space) + (5/4) = 2 ∧ (0:ℝ) < (5/4)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 0, (-1)] : Space) (!₂[(-2), (-3/4), (1/4)] : Space) + (9/4) = 2 ∧ (0:ℝ) < (9/4)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 1, 0] : Space) (!₂[(-2), (-3/4), (1/4)] : Space) + (11/4) = 2 ∧ (0:ℝ) < (11/4)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 1, 3] : Space) (!₂[(-2), (-3/4), (1/4)] : Space) + 0 = 0 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, (-1), (-1)] : Space) (!₂[(-2), (-3/4), (1/4)] : Space) + (9/2) = 3 ∧ (0:ℝ) < (9/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 1] : Space) (!₂[(-2), (-3/4), (1/4)] : Space) + 4 = 3 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 0, 0] : Space) (!₂[(-2), (-3/4), (1/4)] : Space) + 4 = 2 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 1, (-1)] : Space) (!₂[(-2), (-3/4), (1/4)] : Space) + 6 = 3 ∧ (0:ℝ) < 6
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-1), (-1)] : Space) (!₂[(-2), (3/4), (-1/4)] : Space) + (3/2) = 3 ∧ (0:ℝ) < (3/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-1), 1] : Space) (!₂[(-2), (3/4), (-1/4)] : Space) + 2 = 3 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 0, 0] : Space) (!₂[(-2), (3/4), (-1/4)] : Space) + 0 = 2 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), 1, (-1)] : Space) (!₂[(-2), (3/4), (-1/4)] : Space) + 0 = 3 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[0, (-1), 0] : Space) (!₂[(-2), (3/4), (-1/4)] : Space) + (11/4) = 2 ∧ (0:ℝ) < (11/4)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 0, (-1)] : Space) (!₂[(-2), (3/4), (-1/4)] : Space) + (7/4) = 2 ∧ (0:ℝ) < (7/4)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 1, 0] : Space) (!₂[(-2), (3/4), (-1/4)] : Space) + (5/4) = 2 ∧ (0:ℝ) < (5/4)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 1, 3] : Space) (!₂[(-2), (3/4), (-1/4)] : Space) + 0 = 0 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, (-1), (-1)] : Space) (!₂[(-2), (3/4), (-1/4)] : Space) + (11/2) = 3 ∧ (0:ℝ) < (11/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 1] : Space) (!₂[(-2), (3/4), (-1/4)] : Space) + 6 = 3 ∧ (0:ℝ) < 6
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 0, 0] : Space) (!₂[(-2), (3/4), (-1/4)] : Space) + 4 = 2 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 1, (-1)] : Space) (!₂[(-2), (3/4), (-1/4)] : Space) + 4 = 3 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-1), (-1)] : Space) (!₂[(-1/3), (-2), (2/3)] : Space) + (4/3) = 3 ∧ (0:ℝ) < (4/3)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-1), 1] : Space) (!₂[(-1/3), (-2), (2/3)] : Space) + 0 = 3 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), 0, 0] : Space) (!₂[(-1/3), (-2), (2/3)] : Space) + (5/3) = 2 ∧ (0:ℝ) < (5/3)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, (-1)] : Space) (!₂[(-1/3), (-2), (2/3)] : Space) + (16/3) = 3 ∧ (0:ℝ) < (16/3)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-1), 0] : Space) (!₂[(-1/3), (-2), (2/3)] : Space) + 0 = 2 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[0, 0, (-1)] : Space) (!₂[(-1/3), (-2), (2/3)] : Space) + (8/3) = 2 ∧ (0:ℝ) < (8/3)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 1, 0] : Space) (!₂[(-1/3), (-2), (2/3)] : Space) + 4 = 2 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 1, 3] : Space) (!₂[(-1/3), (-2), (2/3)] : Space) + 0 = 0 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, (-1), (-1)] : Space) (!₂[(-1/3), (-2), (2/3)] : Space) + 2 = 3 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 1] : Space) (!₂[(-1/3), (-2), (2/3)] : Space) + (2/3) = 3 ∧ (0:ℝ) < (2/3)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 0, 0] : Space) (!₂[(-1/3), (-2), (2/3)] : Space) + (7/3) = 2 ∧ (0:ℝ) < (7/3)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 1, (-1)] : Space) (!₂[(-1/3), (-2), (2/3)] : Space) + 6 = 3 ∧ (0:ℝ) < 6
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-1), (-1)] : Space) (!₂[(-1/3), 2, (-2/3)] : Space) + 4 = 3 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-1), 1] : Space) (!₂[(-1/3), 2, (-2/3)] : Space) + (16/3) = 3 ∧ (0:ℝ) < (16/3)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 0, 0] : Space) (!₂[(-1/3), 2, (-2/3)] : Space) + (5/3) = 2 ∧ (0:ℝ) < (5/3)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, (-1)] : Space) (!₂[(-1/3), 2, (-2/3)] : Space) + 0 = 3 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[0, (-1), 0] : Space) (!₂[(-1/3), 2, (-2/3)] : Space) + 4 = 2 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 0, (-1)] : Space) (!₂[(-1/3), 2, (-2/3)] : Space) + (4/3) = 2 ∧ (0:ℝ) < (4/3)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 1, 0] : Space) (!₂[(-1/3), 2, (-2/3)] : Space) + 0 = 2 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[0, 1, 3] : Space) (!₂[(-1/3), 2, (-2/3)] : Space) + 0 = 0 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, (-1), (-1)] : Space) (!₂[(-1/3), 2, (-2/3)] : Space) + (14/3) = 3 ∧ (0:ℝ) < (14/3)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 1] : Space) (!₂[(-1/3), 2, (-2/3)] : Space) + 6 = 3 ∧ (0:ℝ) < 6
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 0, 0] : Space) (!₂[(-1/3), 2, (-2/3)] : Space) + (7/3) = 2 ∧ (0:ℝ) < (7/3)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 1, (-1)] : Space) (!₂[(-1/3), 2, (-2/3)] : Space) + (2/3) = 3 ∧ (0:ℝ) < (2/3)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-1), (-1)] : Space) (!₂[(1/3), (-2), (2/3)] : Space) + 2 = 3 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-1), 1] : Space) (!₂[(1/3), (-2), (2/3)] : Space) + (2/3) = 3 ∧ (0:ℝ) < (2/3)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 0, 0] : Space) (!₂[(1/3), (-2), (2/3)] : Space) + (7/3) = 2 ∧ (0:ℝ) < (7/3)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, (-1)] : Space) (!₂[(1/3), (-2), (2/3)] : Space) + 6 = 3 ∧ (0:ℝ) < 6
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-1), 0] : Space) (!₂[(1/3), (-2), (2/3)] : Space) + 0 = 2 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[0, 0, (-1)] : Space) (!₂[(1/3), (-2), (2/3)] : Space) + (8/3) = 2 ∧ (0:ℝ) < (8/3)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 1, 0] : Space) (!₂[(1/3), (-2), (2/3)] : Space) + 4 = 2 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 1, 3] : Space) (!₂[(1/3), (-2), (2/3)] : Space) + 0 = 0 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, (-1), (-1)] : Space) (!₂[(1/3), (-2), (2/3)] : Space) + (4/3) = 3 ∧ (0:ℝ) < (4/3)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 1] : Space) (!₂[(1/3), (-2), (2/3)] : Space) + 0 = 3 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, 0, 0] : Space) (!₂[(1/3), (-2), (2/3)] : Space) + (5/3) = 2 ∧ (0:ℝ) < (5/3)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 1, (-1)] : Space) (!₂[(1/3), (-2), (2/3)] : Space) + (16/3) = 3 ∧ (0:ℝ) < (16/3)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-1), (-1)] : Space) (!₂[(1/3), 2, (-2/3)] : Space) + (14/3) = 3 ∧ (0:ℝ) < (14/3)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-1), 1] : Space) (!₂[(1/3), 2, (-2/3)] : Space) + 6 = 3 ∧ (0:ℝ) < 6
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 0, 0] : Space) (!₂[(1/3), 2, (-2/3)] : Space) + (7/3) = 2 ∧ (0:ℝ) < (7/3)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, (-1)] : Space) (!₂[(1/3), 2, (-2/3)] : Space) + (2/3) = 3 ∧ (0:ℝ) < (2/3)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-1), 0] : Space) (!₂[(1/3), 2, (-2/3)] : Space) + 4 = 2 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 0, (-1)] : Space) (!₂[(1/3), 2, (-2/3)] : Space) + (4/3) = 2 ∧ (0:ℝ) < (4/3)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 1, 0] : Space) (!₂[(1/3), 2, (-2/3)] : Space) + 0 = 2 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[0, 1, 3] : Space) (!₂[(1/3), 2, (-2/3)] : Space) + 0 = 0 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, (-1), (-1)] : Space) (!₂[(1/3), 2, (-2/3)] : Space) + 4 = 3 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 1] : Space) (!₂[(1/3), 2, (-2/3)] : Space) + (16/3) = 3 ∧ (0:ℝ) < (16/3)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 0, 0] : Space) (!₂[(1/3), 2, (-2/3)] : Space) + (5/3) = 2 ∧ (0:ℝ) < (5/3)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 1, (-1)] : Space) (!₂[(1/3), 2, (-2/3)] : Space) + 0 = 3 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), (-1), (-1)] : Space) (!₂[2, (-3/4), (1/4)] : Space) + (9/2) = 3 ∧ (0:ℝ) < (9/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-1), 1] : Space) (!₂[2, (-3/4), (1/4)] : Space) + 4 = 3 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 0, 0] : Space) (!₂[2, (-3/4), (1/4)] : Space) + 4 = 2 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, (-1)] : Space) (!₂[2, (-3/4), (1/4)] : Space) + 6 = 3 ∧ (0:ℝ) < 6
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-1), 0] : Space) (!₂[2, (-3/4), (1/4)] : Space) + (5/4) = 2 ∧ (0:ℝ) < (5/4)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 0, (-1)] : Space) (!₂[2, (-3/4), (1/4)] : Space) + (9/4) = 2 ∧ (0:ℝ) < (9/4)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 1, 0] : Space) (!₂[2, (-3/4), (1/4)] : Space) + (11/4) = 2 ∧ (0:ℝ) < (11/4)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 1, 3] : Space) (!₂[2, (-3/4), (1/4)] : Space) + 0 = 0 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, (-1), (-1)] : Space) (!₂[2, (-3/4), (1/4)] : Space) + (1/2) = 3 ∧ (0:ℝ) < (1/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 1] : Space) (!₂[2, (-3/4), (1/4)] : Space) + 0 = 3 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, 0, 0] : Space) (!₂[2, (-3/4), (1/4)] : Space) + 0 = 2 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, 1, (-1)] : Space) (!₂[2, (-3/4), (1/4)] : Space) + 2 = 3 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-1), (-1)] : Space) (!₂[2, (3/4), (-1/4)] : Space) + (11/2) = 3 ∧ (0:ℝ) < (11/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-1), 1] : Space) (!₂[2, (3/4), (-1/4)] : Space) + 6 = 3 ∧ (0:ℝ) < 6
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 0, 0] : Space) (!₂[2, (3/4), (-1/4)] : Space) + 4 = 2 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, (-1)] : Space) (!₂[2, (3/4), (-1/4)] : Space) + 4 = 3 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-1), 0] : Space) (!₂[2, (3/4), (-1/4)] : Space) + (11/4) = 2 ∧ (0:ℝ) < (11/4)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 0, (-1)] : Space) (!₂[2, (3/4), (-1/4)] : Space) + (7/4) = 2 ∧ (0:ℝ) < (7/4)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 1, 0] : Space) (!₂[2, (3/4), (-1/4)] : Space) + (5/4) = 2 ∧ (0:ℝ) < (5/4)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 1, 3] : Space) (!₂[2, (3/4), (-1/4)] : Space) + 0 = 0 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, (-1), (-1)] : Space) (!₂[2, (3/4), (-1/4)] : Space) + (3/2) = 3 ∧ (0:ℝ) < (3/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 1] : Space) (!₂[2, (3/4), (-1/4)] : Space) + 2 = 3 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 0, 0] : Space) (!₂[2, (3/4), (-1/4)] : Space) + 0 = 2 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, 1, (-1)] : Space) (!₂[2, (3/4), (-1/4)] : Space) + 0 = 3 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩

#print axioms area3_12VIII_row

end GoldbergRevisited
