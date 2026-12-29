import Area3Instances
import GoldbergRevisited.P4FamCert
/-!
# Area 3 (29 Dec 2026): Goldberg's row of 10-XVIII in Lean

Written by `scripts/area3_gen_rows.py` of the atlas study. The quarter of the truncated octahedron of `area3_10XVIII`.
The piece is proved equal to the convex hull of its listed corners (`area3_10XVIII_hull`: the parent cut by one plane at a time,
`hull_cut` of the Part IV library), and the row (corners, faces, edges, faces by number of corners, corners by number of
faces) is `Octahedra.FaceData` by `faceData_of_slack` (`area3_10XVIII_row`). With Claude (Anthropic).
-/
namespace GoldbergRevisited
open Set

noncomputable def rv10XVIII_0 : Fin 24 → Space := ![!₂[2, 1, 0], !₂[2, 0, 1], !₂[2, 0, (-1)], !₂[2, (-1), 0], !₂[(-2), 1, 0], !₂[(-2), 0, 1], !₂[(-2), 0, (-1)], !₂[(-2), (-1), 0], !₂[1, 2, 0], !₂[0, 2, 1], !₂[0, 2, (-1)], !₂[(-1), 2, 0], !₂[1, (-2), 0], !₂[0, (-2), 1], !₂[0, (-2), (-1)], !₂[(-1), (-2), 0], !₂[1, 0, 2], !₂[0, 1, 2], !₂[0, (-1), 2], !₂[(-1), 0, 2], !₂[1, 0, (-2)], !₂[0, 1, (-2)], !₂[0, (-1), (-2)], !₂[(-1), 0, (-2)]]

theorem rp10XVIII : truncOct = convexHull ℝ (Set.range rv10XVIII_0) := by
  simp only [truncOct, toPts, rv10XVIII_0, Matrix.range_cons, Matrix.range_empty, Set.union_empty, Set.singleton_union]

noncomputable def rv10XVIII_1 : Fin 18 → Space := ![!₂[2, 0, 1], !₂[2, (-1), 0], !₂[(-2), 0, 1], !₂[(-2), (-1), 0], !₂[1, (-2), 0], !₂[0, (-2), 1], !₂[0, (-2), (-1)], !₂[(-1), (-2), 0], !₂[1, 0, 2], !₂[0, 1, 2], !₂[0, (-1), 2], !₂[(-1), 0, 2], !₂[(-2), (-1/2), (-1/2)], !₂[(-2), (1/2), (1/2)], !₂[0, (-3/2), (-3/2)], !₂[0, (3/2), (3/2)], !₂[2, (-1/2), (-1/2)], !₂[2, (1/2), (1/2)]]

set_option maxHeartbeats 8000000 in
/-- 24 corners cut by `!₂[0, 1, -1] · z ≤ 0`: 18 corners (144 crossing segments) -/
theorem rs10XVIII_1 : convexHull ℝ (Set.range rv10XVIII_0) ∩ {z | inner ℝ (!₂[0, 1, -1] : Space) z ≤ 0} = convexHull ℝ (Set.range rv10XVIII_1) := by
  refine hull_cut_le rv10XVIII_0 rv10XVIII_1 _ _ (hull_cut rv10XVIII_0 rv10XVIII_1 (!₂[0, 1, -1] : Space) 0 ![false, true, false, true, false, true, false, true, false, false, false, false, true, true, true, true, true, true, true, true, false, false, false, false] ?_ ?_ ?_ ?_ ?_)
  · intro i; fin_cases i <;> norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]
  · intro i; fin_cases i <;> norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]
  · intro k; fin_cases k
    · exact ⟨mem_hull_two rv10XVIII_0 1 1 0 (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XVIII_0, rv10XVIII_1]), by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv10XVIII_0 3 3 0 (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XVIII_0, rv10XVIII_1]), by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv10XVIII_0 5 5 0 (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XVIII_0, rv10XVIII_1]), by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv10XVIII_0 7 7 0 (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XVIII_0, rv10XVIII_1]), by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv10XVIII_0 12 12 0 (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XVIII_0, rv10XVIII_1]), by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv10XVIII_0 13 13 0 (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XVIII_0, rv10XVIII_1]), by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv10XVIII_0 14 14 0 (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XVIII_0, rv10XVIII_1]), by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv10XVIII_0 15 15 0 (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XVIII_0, rv10XVIII_1]), by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv10XVIII_0 16 16 0 (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XVIII_0, rv10XVIII_1]), by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv10XVIII_0 17 17 0 (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XVIII_0, rv10XVIII_1]), by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv10XVIII_0 18 18 0 (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XVIII_0, rv10XVIII_1]), by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv10XVIII_0 19 19 0 (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XVIII_0, rv10XVIII_1]), by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv10XVIII_0 7 6 (1/2) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XVIII_0, rv10XVIII_1]), by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv10XVIII_0 5 4 (1/2) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XVIII_0, rv10XVIII_1]), by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv10XVIII_0 14 22 (1/2) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XVIII_0, rv10XVIII_1]), by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv10XVIII_0 17 9 (1/2) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XVIII_0, rv10XVIII_1]), by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv10XVIII_0 3 2 (1/2) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XVIII_0, rv10XVIII_1]), by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv10XVIII_0 1 0 (1/2) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XVIII_0, rv10XVIII_1]), by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]⟩
  · intro i; fin_cases i
    · intro h; exact absurd h (by decide)
    · intro _; exact mem_hull_three rv10XVIII_1 0 0 0 1 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XVIII_0, rv10XVIII_1])
    · intro h; exact absurd h (by decide)
    · intro _; exact mem_hull_three rv10XVIII_1 1 1 1 1 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XVIII_0, rv10XVIII_1])
    · intro h; exact absurd h (by decide)
    · intro _; exact mem_hull_three rv10XVIII_1 2 2 2 1 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XVIII_0, rv10XVIII_1])
    · intro h; exact absurd h (by decide)
    · intro _; exact mem_hull_three rv10XVIII_1 3 3 3 1 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XVIII_0, rv10XVIII_1])
    · intro h; exact absurd h (by decide)
    · intro h; exact absurd h (by decide)
    · intro h; exact absurd h (by decide)
    · intro h; exact absurd h (by decide)
    · intro _; exact mem_hull_three rv10XVIII_1 4 4 4 1 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XVIII_0, rv10XVIII_1])
    · intro _; exact mem_hull_three rv10XVIII_1 5 5 5 1 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XVIII_0, rv10XVIII_1])
    · intro _; exact mem_hull_three rv10XVIII_1 6 6 6 1 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XVIII_0, rv10XVIII_1])
    · intro _; exact mem_hull_three rv10XVIII_1 7 7 7 1 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XVIII_0, rv10XVIII_1])
    · intro _; exact mem_hull_three rv10XVIII_1 8 8 8 1 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XVIII_0, rv10XVIII_1])
    · intro _; exact mem_hull_three rv10XVIII_1 9 9 9 1 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XVIII_0, rv10XVIII_1])
    · intro _; exact mem_hull_three rv10XVIII_1 10 10 10 1 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XVIII_0, rv10XVIII_1])
    · intro _; exact mem_hull_three rv10XVIII_1 11 11 11 1 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XVIII_0, rv10XVIII_1])
    · intro h; exact absurd h (by decide)
    · intro h; exact absurd h (by decide)
    · intro h; exact absurd h (by decide)
    · intro h; exact absurd h (by decide)
  · intro i j
    fin_cases i <;> fin_cases j <;> first | (intro hi _; exact absurd hi (by decide)) | (intro _ hj; exact absurd hj (by decide)) | (intro _ _)
    · exact cross_mem rv10XVIII_0 rv10XVIII_1 (!₂[0, 1, -1] : Space) 0 1 0 17 17 17 1 0 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_0, rv10XVIII_1])
    · exact cross_mem rv10XVIII_0 rv10XVIII_1 (!₂[0, 1, -1] : Space) 0 1 2 16 17 17 (1/2) (1/2) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_0, rv10XVIII_1])
    · exact cross_mem rv10XVIII_0 rv10XVIII_1 (!₂[0, 1, -1] : Space) 0 1 4 13 17 17 (1/2) (1/2) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_0, rv10XVIII_1])
    · exact cross_mem rv10XVIII_0 rv10XVIII_1 (!₂[0, 1, -1] : Space) 0 1 6 12 17 17 (1/2) (1/2) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_0, rv10XVIII_1])
    · exact cross_mem rv10XVIII_0 rv10XVIII_1 (!₂[0, 1, -1] : Space) 0 1 8 15 17 17 (1/6) (5/6) 0 (1/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_0, rv10XVIII_1])
    · exact cross_mem rv10XVIII_0 rv10XVIII_1 (!₂[0, 1, -1] : Space) 0 1 9 15 17 17 (1/2) (1/2) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_0, rv10XVIII_1])
    · exact cross_mem rv10XVIII_0 rv10XVIII_1 (!₂[0, 1, -1] : Space) 0 1 10 13 17 17 (1/8) (7/8) 0 (1/4) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_0, rv10XVIII_1])
    · exact cross_mem rv10XVIII_0 rv10XVIII_1 (!₂[0, 1, -1] : Space) 0 1 11 12 15 17 (1/9) (5/18) (11/18) (1/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_0, rv10XVIII_1])
    · exact cross_mem rv10XVIII_0 rv10XVIII_1 (!₂[0, 1, -1] : Space) 0 1 20 12 16 17 (1/12) (5/12) (1/2) (1/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_0, rv10XVIII_1])
    · exact cross_mem rv10XVIII_0 rv10XVIII_1 (!₂[0, 1, -1] : Space) 0 1 21 12 14 17 (1/12) (1/12) (5/6) (1/4) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_0, rv10XVIII_1])
    · exact cross_mem rv10XVIII_0 rv10XVIII_1 (!₂[0, 1, -1] : Space) 0 1 22 12 16 16 (1/4) (3/4) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_0, rv10XVIII_1])
    · exact cross_mem rv10XVIII_0 rv10XVIII_1 (!₂[0, 1, -1] : Space) 0 1 23 12 14 17 (1/6) (1/6) (2/3) (1/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_0, rv10XVIII_1])
    · exact cross_mem rv10XVIII_0 rv10XVIII_1 (!₂[0, 1, -1] : Space) 0 3 0 16 17 17 (1/2) (1/2) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_0, rv10XVIII_1])
    · exact cross_mem rv10XVIII_0 rv10XVIII_1 (!₂[0, 1, -1] : Space) 0 3 2 16 16 16 1 0 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_0, rv10XVIII_1])
    · exact cross_mem rv10XVIII_0 rv10XVIII_1 (!₂[0, 1, -1] : Space) 0 3 4 12 17 17 (1/2) (1/2) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_0, rv10XVIII_1])
    · exact cross_mem rv10XVIII_0 rv10XVIII_1 (!₂[0, 1, -1] : Space) 0 3 6 12 16 16 (1/2) (1/2) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_0, rv10XVIII_1])
    · exact cross_mem rv10XVIII_0 rv10XVIII_1 (!₂[0, 1, -1] : Space) 0 3 8 12 16 17 (1/12) (5/12) (1/2) (1/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_0, rv10XVIII_1])
    · exact cross_mem rv10XVIII_0 rv10XVIII_1 (!₂[0, 1, -1] : Space) 0 3 9 13 17 17 (1/4) (3/4) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_0, rv10XVIII_1])
    · exact cross_mem rv10XVIII_0 rv10XVIII_1 (!₂[0, 1, -1] : Space) 0 3 10 12 15 16 (1/16) (1/8) (13/16) (1/4) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_0, rv10XVIII_1])
    · exact cross_mem rv10XVIII_0 rv10XVIII_1 (!₂[0, 1, -1] : Space) 0 3 11 12 14 17 (1/6) (1/6) (2/3) (1/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_0, rv10XVIII_1])
    · exact cross_mem rv10XVIII_0 rv10XVIII_1 (!₂[0, 1, -1] : Space) 0 3 20 14 16 16 (1/6) (5/6) 0 (1/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_0, rv10XVIII_1])
    · exact cross_mem rv10XVIII_0 rv10XVIII_1 (!₂[0, 1, -1] : Space) 0 3 21 12 16 16 (1/8) (7/8) 0 (1/4) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_0, rv10XVIII_1])
    · exact cross_mem rv10XVIII_0 rv10XVIII_1 (!₂[0, 1, -1] : Space) 0 3 22 14 16 16 (1/2) (1/2) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_0, rv10XVIII_1])
    · exact cross_mem rv10XVIII_0 rv10XVIII_1 (!₂[0, 1, -1] : Space) 0 3 23 12 14 16 (1/6) (1/6) (2/3) (1/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_0, rv10XVIII_1])
    · exact cross_mem rv10XVIII_0 rv10XVIII_1 (!₂[0, 1, -1] : Space) 0 5 0 13 17 17 (1/2) (1/2) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_0, rv10XVIII_1])
    · exact cross_mem rv10XVIII_0 rv10XVIII_1 (!₂[0, 1, -1] : Space) 0 5 2 12 17 17 (1/2) (1/2) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_0, rv10XVIII_1])
    · exact cross_mem rv10XVIII_0 rv10XVIII_1 (!₂[0, 1, -1] : Space) 0 5 4 13 13 13 1 0 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_0, rv10XVIII_1])
    · exact cross_mem rv10XVIII_0 rv10XVIII_1 (!₂[0, 1, -1] : Space) 0 5 6 12 13 13 (1/2) (1/2) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_0, rv10XVIII_1])
    · exact cross_mem rv10XVIII_0 rv10XVIII_1 (!₂[0, 1, -1] : Space) 0 5 8 12 13 15 (1/3) (1/6) (1/2) (1/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_0, rv10XVIII_1])
    · exact cross_mem rv10XVIII_0 rv10XVIII_1 (!₂[0, 1, -1] : Space) 0 5 9 13 15 15 (1/2) (1/2) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_0, rv10XVIII_1])
    · exact cross_mem rv10XVIII_0 rv10XVIII_1 (!₂[0, 1, -1] : Space) 0 5 10 13 17 17 (7/8) (1/8) 0 (1/4) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_0, rv10XVIII_1])
    · exact cross_mem rv10XVIII_0 rv10XVIII_1 (!₂[0, 1, -1] : Space) 0 5 11 13 15 15 (5/6) (1/6) 0 (1/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_0, rv10XVIII_1])
    · exact cross_mem rv10XVIII_0 rv10XVIII_1 (!₂[0, 1, -1] : Space) 0 5 20 12 13 16 (1/4) (1/2) (1/4) (1/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_0, rv10XVIII_1])
    · exact cross_mem rv10XVIII_0 rv10XVIII_1 (!₂[0, 1, -1] : Space) 0 5 21 12 13 15 (1/2) (1/4) (1/4) (1/4) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_0, rv10XVIII_1])
    · exact cross_mem rv10XVIII_0 rv10XVIII_1 (!₂[0, 1, -1] : Space) 0 5 22 12 16 16 (3/4) (1/4) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_0, rv10XVIII_1])
    · exact cross_mem rv10XVIII_0 rv10XVIII_1 (!₂[0, 1, -1] : Space) 0 5 23 12 13 14 (1/6) (2/3) (1/6) (1/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_0, rv10XVIII_1])
    · exact cross_mem rv10XVIII_0 rv10XVIII_1 (!₂[0, 1, -1] : Space) 0 7 0 12 17 17 (1/2) (1/2) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_0, rv10XVIII_1])
    · exact cross_mem rv10XVIII_0 rv10XVIII_1 (!₂[0, 1, -1] : Space) 0 7 2 12 16 16 (1/2) (1/2) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_0, rv10XVIII_1])
    · exact cross_mem rv10XVIII_0 rv10XVIII_1 (!₂[0, 1, -1] : Space) 0 7 4 12 13 13 (1/2) (1/2) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_0, rv10XVIII_1])
    · exact cross_mem rv10XVIII_0 rv10XVIII_1 (!₂[0, 1, -1] : Space) 0 7 6 12 12 12 1 0 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_0, rv10XVIII_1])
    · exact cross_mem rv10XVIII_0 rv10XVIII_1 (!₂[0, 1, -1] : Space) 0 7 8 12 13 16 (1/4) (1/2) (1/4) (1/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_0, rv10XVIII_1])
    · exact cross_mem rv10XVIII_0 rv10XVIII_1 (!₂[0, 1, -1] : Space) 0 7 9 12 15 15 (1/2) (1/2) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_0, rv10XVIII_1])
    · exact cross_mem rv10XVIII_0 rv10XVIII_1 (!₂[0, 1, -1] : Space) 0 7 10 12 13 14 (1/4) (1/2) (1/4) (1/4) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_0, rv10XVIII_1])
    · exact cross_mem rv10XVIII_0 rv10XVIII_1 (!₂[0, 1, -1] : Space) 0 7 11 12 13 14 (1/6) (2/3) (1/6) (1/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_0, rv10XVIII_1])
    · exact cross_mem rv10XVIII_0 rv10XVIII_1 (!₂[0, 1, -1] : Space) 0 7 20 12 13 14 (1/6) (1/3) (1/2) (1/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_0, rv10XVIII_1])
    · exact cross_mem rv10XVIII_0 rv10XVIII_1 (!₂[0, 1, -1] : Space) 0 7 21 12 16 16 (7/8) (1/8) 0 (1/4) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_0, rv10XVIII_1])
    · exact cross_mem rv10XVIII_0 rv10XVIII_1 (!₂[0, 1, -1] : Space) 0 7 22 12 14 14 (1/2) (1/2) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_0, rv10XVIII_1])
    · exact cross_mem rv10XVIII_0 rv10XVIII_1 (!₂[0, 1, -1] : Space) 0 7 23 12 14 14 (5/6) (1/6) 0 (1/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_0, rv10XVIII_1])
    · exact cross_mem rv10XVIII_0 rv10XVIII_1 (!₂[0, 1, -1] : Space) 0 12 0 12 16 17 (1/12) (5/12) (1/2) (2/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_0, rv10XVIII_1])
    · exact cross_mem rv10XVIII_0 rv10XVIII_1 (!₂[0, 1, -1] : Space) 0 12 2 14 16 16 (1/6) (5/6) 0 (2/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_0, rv10XVIII_1])
    · exact cross_mem rv10XVIII_0 rv10XVIII_1 (!₂[0, 1, -1] : Space) 0 12 4 12 13 16 (1/4) (1/2) (1/4) (2/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_0, rv10XVIII_1])
    · exact cross_mem rv10XVIII_0 rv10XVIII_1 (!₂[0, 1, -1] : Space) 0 12 6 12 13 14 (1/6) (1/3) (1/2) (2/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_0, rv10XVIII_1])
    · exact cross_mem rv10XVIII_0 rv10XVIII_1 (!₂[0, 1, -1] : Space) 0 12 8 12 14 17 (1/6) (1/6) (2/3) (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_0, rv10XVIII_1])
    · exact cross_mem rv10XVIII_0 rv10XVIII_1 (!₂[0, 1, -1] : Space) 0 12 9 12 15 16 (1/8) (7/12) (7/24) (2/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_0, rv10XVIII_1])
    · exact cross_mem rv10XVIII_0 rv10XVIII_1 (!₂[0, 1, -1] : Space) 0 12 10 12 13 16 (1/4) (1/10) (13/20) (2/5) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_0, rv10XVIII_1])
    · exact cross_mem rv10XVIII_0 rv10XVIII_1 (!₂[0, 1, -1] : Space) 0 12 11 12 17 17 (1/2) (1/2) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_0, rv10XVIII_1])
    · exact cross_mem rv10XVIII_0 rv10XVIII_1 (!₂[0, 1, -1] : Space) 0 12 20 14 16 16 (1/2) (1/2) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_0, rv10XVIII_1])
    · exact cross_mem rv10XVIII_0 rv10XVIII_1 (!₂[0, 1, -1] : Space) 0 12 21 12 14 16 (1/5) (3/10) (1/2) (2/5) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_0, rv10XVIII_1])
    · exact cross_mem rv10XVIII_0 rv10XVIII_1 (!₂[0, 1, -1] : Space) 0 12 22 14 16 16 (5/6) (1/6) 0 (2/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_0, rv10XVIII_1])
    · exact cross_mem rv10XVIII_0 rv10XVIII_1 (!₂[0, 1, -1] : Space) 0 12 23 14 15 15 (5/6) (1/6) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_0, rv10XVIII_1])
    · exact cross_mem rv10XVIII_0 rv10XVIII_1 (!₂[0, 1, -1] : Space) 0 13 0 12 14 17 (1/12) (1/12) (5/6) (3/4) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_0, rv10XVIII_1])
    · exact cross_mem rv10XVIII_0 rv10XVIII_1 (!₂[0, 1, -1] : Space) 0 13 2 12 16 16 (1/8) (7/8) 0 (3/4) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_0, rv10XVIII_1])
    · exact cross_mem rv10XVIII_0 rv10XVIII_1 (!₂[0, 1, -1] : Space) 0 13 4 12 13 15 (1/2) (1/4) (1/4) (3/4) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_0, rv10XVIII_1])
    · exact cross_mem rv10XVIII_0 rv10XVIII_1 (!₂[0, 1, -1] : Space) 0 13 6 12 16 16 (7/8) (1/8) 0 (3/4) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_0, rv10XVIII_1])
    · exact cross_mem rv10XVIII_0 rv10XVIII_1 (!₂[0, 1, -1] : Space) 0 13 8 12 13 17 (1/10) (1/4) (13/20) (3/5) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_0, rv10XVIII_1])
    · exact cross_mem rv10XVIII_0 rv10XVIII_1 (!₂[0, 1, -1] : Space) 0 13 9 14 15 15 (1/6) (5/6) 0 (3/4) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_0, rv10XVIII_1])
    · exact cross_mem rv10XVIII_0 rv10XVIII_1 (!₂[0, 1, -1] : Space) 0 13 10 12 17 17 (1/2) (1/2) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_0, rv10XVIII_1])
    · exact cross_mem rv10XVIII_0 rv10XVIII_1 (!₂[0, 1, -1] : Space) 0 13 11 12 13 17 (1/10) (11/20) (7/20) (3/5) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_0, rv10XVIII_1])
    · exact cross_mem rv10XVIII_0 rv10XVIII_1 (!₂[0, 1, -1] : Space) 0 13 20 12 14 16 (1/5) (3/10) (1/2) (3/5) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_0, rv10XVIII_1])
    · exact cross_mem rv10XVIII_0 rv10XVIII_1 (!₂[0, 1, -1] : Space) 0 13 21 12 16 16 (1/2) (1/2) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_0, rv10XVIII_1])
    · exact cross_mem rv10XVIII_0 rv10XVIII_1 (!₂[0, 1, -1] : Space) 0 13 22 14 15 15 (11/12) (1/12) 0 (3/4) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_0, rv10XVIII_1])
    · exact cross_mem rv10XVIII_0 rv10XVIII_1 (!₂[0, 1, -1] : Space) 0 13 23 12 14 15 (3/10) (17/30) (2/15) (3/5) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_0, rv10XVIII_1])
    · exact cross_mem rv10XVIII_0 rv10XVIII_1 (!₂[0, 1, -1] : Space) 0 14 0 12 16 16 (1/4) (3/4) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_0, rv10XVIII_1])
    · exact cross_mem rv10XVIII_0 rv10XVIII_1 (!₂[0, 1, -1] : Space) 0 14 2 14 16 16 (1/2) (1/2) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_0, rv10XVIII_1])
    · exact cross_mem rv10XVIII_0 rv10XVIII_1 (!₂[0, 1, -1] : Space) 0 14 4 12 16 16 (3/4) (1/4) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_0, rv10XVIII_1])
    · exact cross_mem rv10XVIII_0 rv10XVIII_1 (!₂[0, 1, -1] : Space) 0 14 6 12 14 14 (1/2) (1/2) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_0, rv10XVIII_1])
    · exact cross_mem rv10XVIII_0 rv10XVIII_1 (!₂[0, 1, -1] : Space) 0 14 8 12 14 16 (1/3) (1/6) (1/2) (1/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_0, rv10XVIII_1])
    · exact cross_mem rv10XVIII_0 rv10XVIII_1 (!₂[0, 1, -1] : Space) 0 14 9 12 17 17 (1/2) (1/2) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_0, rv10XVIII_1])
    · exact cross_mem rv10XVIII_0 rv10XVIII_1 (!₂[0, 1, -1] : Space) 0 14 10 14 15 15 (5/6) (1/6) 0 (1/4) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_0, rv10XVIII_1])
    · exact cross_mem rv10XVIII_0 rv10XVIII_1 (!₂[0, 1, -1] : Space) 0 14 11 12 14 15 (1/6) (11/18) (2/9) (1/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_0, rv10XVIII_1])
    · exact cross_mem rv10XVIII_0 rv10XVIII_1 (!₂[0, 1, -1] : Space) 0 14 20 14 16 16 (5/6) (1/6) 0 (1/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_0, rv10XVIII_1])
    · exact cross_mem rv10XVIII_0 rv10XVIII_1 (!₂[0, 1, -1] : Space) 0 14 21 14 15 15 (11/12) (1/12) 0 (1/4) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_0, rv10XVIII_1])
    · exact cross_mem rv10XVIII_0 rv10XVIII_1 (!₂[0, 1, -1] : Space) 0 14 22 14 14 14 1 0 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_0, rv10XVIII_1])
    · exact cross_mem rv10XVIII_0 rv10XVIII_1 (!₂[0, 1, -1] : Space) 0 14 23 12 14 14 (1/6) (5/6) 0 (1/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_0, rv10XVIII_1])
    · exact cross_mem rv10XVIII_0 rv10XVIII_1 (!₂[0, 1, -1] : Space) 0 15 0 12 14 17 (1/6) (1/6) (2/3) (2/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_0, rv10XVIII_1])
    · exact cross_mem rv10XVIII_0 rv10XVIII_1 (!₂[0, 1, -1] : Space) 0 15 2 12 14 16 (1/6) (1/6) (2/3) (2/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_0, rv10XVIII_1])
    · exact cross_mem rv10XVIII_0 rv10XVIII_1 (!₂[0, 1, -1] : Space) 0 15 4 12 13 14 (1/6) (2/3) (1/6) (2/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_0, rv10XVIII_1])
    · exact cross_mem rv10XVIII_0 rv10XVIII_1 (!₂[0, 1, -1] : Space) 0 15 6 12 14 14 (5/6) (1/6) 0 (2/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_0, rv10XVIII_1])
    · exact cross_mem rv10XVIII_0 rv10XVIII_1 (!₂[0, 1, -1] : Space) 0 15 8 12 17 17 (1/2) (1/2) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_0, rv10XVIII_1])
    · exact cross_mem rv10XVIII_0 rv10XVIII_1 (!₂[0, 1, -1] : Space) 0 15 9 12 14 15 (1/6) (1/6) (2/3) (2/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_0, rv10XVIII_1])
    · exact cross_mem rv10XVIII_0 rv10XVIII_1 (!₂[0, 1, -1] : Space) 0 15 10 12 13 16 (11/20) (1/10) (7/20) (2/5) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_0, rv10XVIII_1])
    · exact cross_mem rv10XVIII_0 rv10XVIII_1 (!₂[0, 1, -1] : Space) 0 15 11 12 13 16 (1/4) (1/2) (1/4) (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_0, rv10XVIII_1])
    · exact cross_mem rv10XVIII_0 rv10XVIII_1 (!₂[0, 1, -1] : Space) 0 15 20 14 15 15 (5/6) (1/6) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_0, rv10XVIII_1])
    · exact cross_mem rv10XVIII_0 rv10XVIII_1 (!₂[0, 1, -1] : Space) 0 15 21 12 14 15 (3/10) (17/30) (2/15) (2/5) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_0, rv10XVIII_1])
    · exact cross_mem rv10XVIII_0 rv10XVIII_1 (!₂[0, 1, -1] : Space) 0 15 22 12 14 14 (1/6) (5/6) 0 (2/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_0, rv10XVIII_1])
    · exact cross_mem rv10XVIII_0 rv10XVIII_1 (!₂[0, 1, -1] : Space) 0 15 23 12 14 14 (1/2) (1/2) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_0, rv10XVIII_1])
    · exact cross_mem rv10XVIII_0 rv10XVIII_1 (!₂[0, 1, -1] : Space) 0 16 0 15 17 17 (1/6) (5/6) 0 (2/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_0, rv10XVIII_1])
    · exact cross_mem rv10XVIII_0 rv10XVIII_1 (!₂[0, 1, -1] : Space) 0 16 2 12 16 17 (1/12) (5/12) (1/2) (2/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_0, rv10XVIII_1])
    · exact cross_mem rv10XVIII_0 rv10XVIII_1 (!₂[0, 1, -1] : Space) 0 16 4 12 13 15 (1/3) (1/6) (1/2) (2/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_0, rv10XVIII_1])
    · exact cross_mem rv10XVIII_0 rv10XVIII_1 (!₂[0, 1, -1] : Space) 0 16 6 12 13 16 (1/4) (1/2) (1/4) (2/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_0, rv10XVIII_1])
    · exact cross_mem rv10XVIII_0 rv10XVIII_1 (!₂[0, 1, -1] : Space) 0 16 8 15 17 17 (1/2) (1/2) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_0, rv10XVIII_1])
    · exact cross_mem rv10XVIII_0 rv10XVIII_1 (!₂[0, 1, -1] : Space) 0 16 9 15 17 17 (5/6) (1/6) 0 (2/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_0, rv10XVIII_1])
    · exact cross_mem rv10XVIII_0 rv10XVIII_1 (!₂[0, 1, -1] : Space) 0 16 10 12 15 16 (1/40) (13/20) (13/40) (2/5) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_0, rv10XVIII_1])
    · exact cross_mem rv10XVIII_0 rv10XVIII_1 (!₂[0, 1, -1] : Space) 0 16 11 14 15 15 (1/6) (5/6) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_0, rv10XVIII_1])
    · exact cross_mem rv10XVIII_0 rv10XVIII_1 (!₂[0, 1, -1] : Space) 0 16 20 12 14 17 (1/6) (1/6) (2/3) (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_0, rv10XVIII_1])
    · exact cross_mem rv10XVIII_0 rv10XVIII_1 (!₂[0, 1, -1] : Space) 0 16 21 12 13 17 (1/10) (1/4) (13/20) (2/5) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_0, rv10XVIII_1])
    · exact cross_mem rv10XVIII_0 rv10XVIII_1 (!₂[0, 1, -1] : Space) 0 16 22 12 14 16 (1/3) (1/6) (1/2) (2/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_0, rv10XVIII_1])
    · exact cross_mem rv10XVIII_0 rv10XVIII_1 (!₂[0, 1, -1] : Space) 0 16 23 12 17 17 (1/2) (1/2) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_0, rv10XVIII_1])
    · exact cross_mem rv10XVIII_0 rv10XVIII_1 (!₂[0, 1, -1] : Space) 0 17 0 15 17 17 (1/2) (1/2) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_0, rv10XVIII_1])
    · exact cross_mem rv10XVIII_0 rv10XVIII_1 (!₂[0, 1, -1] : Space) 0 17 2 13 17 17 (1/4) (3/4) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_0, rv10XVIII_1])
    · exact cross_mem rv10XVIII_0 rv10XVIII_1 (!₂[0, 1, -1] : Space) 0 17 4 13 15 15 (1/2) (1/2) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_0, rv10XVIII_1])
    · exact cross_mem rv10XVIII_0 rv10XVIII_1 (!₂[0, 1, -1] : Space) 0 17 6 12 15 15 (1/2) (1/2) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_0, rv10XVIII_1])
    · exact cross_mem rv10XVIII_0 rv10XVIII_1 (!₂[0, 1, -1] : Space) 0 17 8 15 17 17 (5/6) (1/6) 0 (1/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_0, rv10XVIII_1])
    · exact cross_mem rv10XVIII_0 rv10XVIII_1 (!₂[0, 1, -1] : Space) 0 17 9 15 15 15 1 0 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_0, rv10XVIII_1])
    · exact cross_mem rv10XVIII_0 rv10XVIII_1 (!₂[0, 1, -1] : Space) 0 17 10 14 15 15 (1/12) (11/12) 0 (1/4) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_0, rv10XVIII_1])
    · exact cross_mem rv10XVIII_0 rv10XVIII_1 (!₂[0, 1, -1] : Space) 0 17 11 13 15 15 (1/6) (5/6) 0 (1/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_0, rv10XVIII_1])
    · exact cross_mem rv10XVIII_0 rv10XVIII_1 (!₂[0, 1, -1] : Space) 0 17 20 12 15 16 (1/8) (7/12) (7/24) (1/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_0, rv10XVIII_1])
    · exact cross_mem rv10XVIII_0 rv10XVIII_1 (!₂[0, 1, -1] : Space) 0 17 21 14 15 15 (1/6) (5/6) 0 (1/4) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_0, rv10XVIII_1])
    · exact cross_mem rv10XVIII_0 rv10XVIII_1 (!₂[0, 1, -1] : Space) 0 17 22 12 17 17 (1/2) (1/2) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_0, rv10XVIII_1])
    · exact cross_mem rv10XVIII_0 rv10XVIII_1 (!₂[0, 1, -1] : Space) 0 17 23 12 14 15 (1/6) (1/6) (2/3) (1/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_0, rv10XVIII_1])
    · exact cross_mem rv10XVIII_0 rv10XVIII_1 (!₂[0, 1, -1] : Space) 0 18 0 13 17 17 (1/8) (7/8) 0 (3/4) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_0, rv10XVIII_1])
    · exact cross_mem rv10XVIII_0 rv10XVIII_1 (!₂[0, 1, -1] : Space) 0 18 2 12 15 16 (1/16) (1/8) (13/16) (3/4) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_0, rv10XVIII_1])
    · exact cross_mem rv10XVIII_0 rv10XVIII_1 (!₂[0, 1, -1] : Space) 0 18 4 13 17 17 (7/8) (1/8) 0 (3/4) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_0, rv10XVIII_1])
    · exact cross_mem rv10XVIII_0 rv10XVIII_1 (!₂[0, 1, -1] : Space) 0 18 6 12 13 14 (1/4) (1/2) (1/4) (3/4) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_0, rv10XVIII_1])
    · exact cross_mem rv10XVIII_0 rv10XVIII_1 (!₂[0, 1, -1] : Space) 0 18 8 12 15 16 (1/40) (13/20) (13/40) (3/5) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_0, rv10XVIII_1])
    · exact cross_mem rv10XVIII_0 rv10XVIII_1 (!₂[0, 1, -1] : Space) 0 18 9 14 15 15 (1/12) (11/12) 0 (3/4) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_0, rv10XVIII_1])
    · exact cross_mem rv10XVIII_0 rv10XVIII_1 (!₂[0, 1, -1] : Space) 0 18 10 13 17 17 (1/2) (1/2) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_0, rv10XVIII_1])
    · exact cross_mem rv10XVIII_0 rv10XVIII_1 (!₂[0, 1, -1] : Space) 0 18 11 12 14 15 (3/10) (1/30) (2/3) (3/5) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_0, rv10XVIII_1])
    · exact cross_mem rv10XVIII_0 rv10XVIII_1 (!₂[0, 1, -1] : Space) 0 18 20 12 13 16 (1/4) (1/10) (13/20) (3/5) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_0, rv10XVIII_1])
    · exact cross_mem rv10XVIII_0 rv10XVIII_1 (!₂[0, 1, -1] : Space) 0 18 21 12 17 17 (1/2) (1/2) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_0, rv10XVIII_1])
    · exact cross_mem rv10XVIII_0 rv10XVIII_1 (!₂[0, 1, -1] : Space) 0 18 22 14 15 15 (5/6) (1/6) 0 (3/4) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_0, rv10XVIII_1])
    · exact cross_mem rv10XVIII_0 rv10XVIII_1 (!₂[0, 1, -1] : Space) 0 18 23 12 13 16 (11/20) (1/10) (7/20) (3/5) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_0, rv10XVIII_1])
    · exact cross_mem rv10XVIII_0 rv10XVIII_1 (!₂[0, 1, -1] : Space) 0 19 0 12 15 17 (1/9) (5/18) (11/18) (2/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_0, rv10XVIII_1])
    · exact cross_mem rv10XVIII_0 rv10XVIII_1 (!₂[0, 1, -1] : Space) 0 19 2 12 14 17 (1/6) (1/6) (2/3) (2/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_0, rv10XVIII_1])
    · exact cross_mem rv10XVIII_0 rv10XVIII_1 (!₂[0, 1, -1] : Space) 0 19 4 13 15 15 (5/6) (1/6) 0 (2/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_0, rv10XVIII_1])
    · exact cross_mem rv10XVIII_0 rv10XVIII_1 (!₂[0, 1, -1] : Space) 0 19 6 12 13 14 (1/6) (2/3) (1/6) (2/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_0, rv10XVIII_1])
    · exact cross_mem rv10XVIII_0 rv10XVIII_1 (!₂[0, 1, -1] : Space) 0 19 8 14 15 15 (1/6) (5/6) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_0, rv10XVIII_1])
    · exact cross_mem rv10XVIII_0 rv10XVIII_1 (!₂[0, 1, -1] : Space) 0 19 9 13 15 15 (1/6) (5/6) 0 (2/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_0, rv10XVIII_1])
    · exact cross_mem rv10XVIII_0 rv10XVIII_1 (!₂[0, 1, -1] : Space) 0 19 10 12 14 15 (3/10) (1/30) (2/3) (2/5) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_0, rv10XVIII_1])
    · exact cross_mem rv10XVIII_0 rv10XVIII_1 (!₂[0, 1, -1] : Space) 0 19 11 13 15 15 (1/2) (1/2) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_0, rv10XVIII_1])
    · exact cross_mem rv10XVIII_0 rv10XVIII_1 (!₂[0, 1, -1] : Space) 0 19 20 12 17 17 (1/2) (1/2) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_0, rv10XVIII_1])
    · exact cross_mem rv10XVIII_0 rv10XVIII_1 (!₂[0, 1, -1] : Space) 0 19 21 12 13 17 (1/10) (11/20) (7/20) (2/5) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_0, rv10XVIII_1])
    · exact cross_mem rv10XVIII_0 rv10XVIII_1 (!₂[0, 1, -1] : Space) 0 19 22 12 14 15 (1/6) (11/18) (2/9) (2/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_0, rv10XVIII_1])
    · exact cross_mem rv10XVIII_0 rv10XVIII_1 (!₂[0, 1, -1] : Space) 0 19 23 12 13 16 (1/4) (1/2) (1/4) (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_0, rv10XVIII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_0, rv10XVIII_1])

noncomputable def rv10XVIII_2 : Fin 16 → Space := ![!₂[(-2), 0, 1], !₂[(-2), (-1), 0], !₂[0, (-2), 1], !₂[(-1), (-2), 0], !₂[1, 0, 2], !₂[0, 1, 2], !₂[0, (-1), 2], !₂[(-1), 0, 2], !₂[(-2), (-1/2), (-1/2)], !₂[(-2), (1/2), (1/2)], !₂[0, (3/2), (3/2)], !₂[(-1), (-1), (-1)], !₂[(-1/2), (-2), (-1/2)], !₂[(1/2), (-2), (1/2)], !₂[1, 1, 1], !₂[(3/2), 0, (3/2)]]

set_option maxHeartbeats 8000000 in
/-- 18 corners cut by `!₂[1, 0, -1] · z ≤ 0`: 16 corners (77 crossing segments) -/
theorem rs10XVIII_2 : convexHull ℝ (Set.range rv10XVIII_1) ∩ {z | inner ℝ (!₂[1, 0, -1] : Space) z ≤ 0} = convexHull ℝ (Set.range rv10XVIII_2) := by
  refine hull_cut_le rv10XVIII_1 rv10XVIII_2 _ _ (hull_cut rv10XVIII_1 rv10XVIII_2 (!₂[1, 0, -1] : Space) 0 ![false, false, true, true, false, true, false, true, true, true, true, true, true, true, false, true, false, false] ?_ ?_ ?_ ?_ ?_)
  · intro i; fin_cases i <;> norm_num [rv10XVIII_1, rv10XVIII_2, lin3_apply, lin3_neg]
  · intro i; fin_cases i <;> norm_num [rv10XVIII_1, rv10XVIII_2, lin3_apply, lin3_neg]
  · intro k; fin_cases k
    · exact ⟨mem_hull_two rv10XVIII_1 2 2 0 (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XVIII_1, rv10XVIII_2]), by norm_num [rv10XVIII_1, rv10XVIII_2, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv10XVIII_1 3 3 0 (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XVIII_1, rv10XVIII_2]), by norm_num [rv10XVIII_1, rv10XVIII_2, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv10XVIII_1 5 5 0 (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XVIII_1, rv10XVIII_2]), by norm_num [rv10XVIII_1, rv10XVIII_2, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv10XVIII_1 7 7 0 (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XVIII_1, rv10XVIII_2]), by norm_num [rv10XVIII_1, rv10XVIII_2, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv10XVIII_1 8 8 0 (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XVIII_1, rv10XVIII_2]), by norm_num [rv10XVIII_1, rv10XVIII_2, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv10XVIII_1 9 9 0 (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XVIII_1, rv10XVIII_2]), by norm_num [rv10XVIII_1, rv10XVIII_2, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv10XVIII_1 10 10 0 (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XVIII_1, rv10XVIII_2]), by norm_num [rv10XVIII_1, rv10XVIII_2, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv10XVIII_1 11 11 0 (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XVIII_1, rv10XVIII_2]), by norm_num [rv10XVIII_1, rv10XVIII_2, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv10XVIII_1 12 12 0 (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XVIII_1, rv10XVIII_2]), by norm_num [rv10XVIII_1, rv10XVIII_2, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv10XVIII_1 13 13 0 (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XVIII_1, rv10XVIII_2]), by norm_num [rv10XVIII_1, rv10XVIII_2, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv10XVIII_1 15 15 0 (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XVIII_1, rv10XVIII_2]), by norm_num [rv10XVIII_1, rv10XVIII_2, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv10XVIII_1 12 14 (1/2) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XVIII_1, rv10XVIII_2]), by norm_num [rv10XVIII_1, rv10XVIII_2, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv10XVIII_1 7 6 (1/2) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XVIII_1, rv10XVIII_2]), by norm_num [rv10XVIII_1, rv10XVIII_2, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv10XVIII_1 5 4 (1/2) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XVIII_1, rv10XVIII_2]), by norm_num [rv10XVIII_1, rv10XVIII_2, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv10XVIII_1 15 17 (1/2) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XVIII_1, rv10XVIII_2]), by norm_num [rv10XVIII_1, rv10XVIII_2, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv10XVIII_1 8 0 (1/2) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XVIII_1, rv10XVIII_2]), by norm_num [rv10XVIII_1, rv10XVIII_2, lin3_apply, lin3_neg]⟩
  · intro i; fin_cases i
    · intro h; exact absurd h (by decide)
    · intro h; exact absurd h (by decide)
    · intro _; exact mem_hull_three rv10XVIII_2 0 0 0 1 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XVIII_1, rv10XVIII_2])
    · intro _; exact mem_hull_three rv10XVIII_2 1 1 1 1 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XVIII_1, rv10XVIII_2])
    · intro h; exact absurd h (by decide)
    · intro _; exact mem_hull_three rv10XVIII_2 2 2 2 1 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XVIII_1, rv10XVIII_2])
    · intro h; exact absurd h (by decide)
    · intro _; exact mem_hull_three rv10XVIII_2 3 3 3 1 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XVIII_1, rv10XVIII_2])
    · intro _; exact mem_hull_three rv10XVIII_2 4 4 4 1 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XVIII_1, rv10XVIII_2])
    · intro _; exact mem_hull_three rv10XVIII_2 5 5 5 1 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XVIII_1, rv10XVIII_2])
    · intro _; exact mem_hull_three rv10XVIII_2 6 6 6 1 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XVIII_1, rv10XVIII_2])
    · intro _; exact mem_hull_three rv10XVIII_2 7 7 7 1 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XVIII_1, rv10XVIII_2])
    · intro _; exact mem_hull_three rv10XVIII_2 8 8 8 1 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XVIII_1, rv10XVIII_2])
    · intro _; exact mem_hull_three rv10XVIII_2 9 9 9 1 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XVIII_1, rv10XVIII_2])
    · intro h; exact absurd h (by decide)
    · intro _; exact mem_hull_three rv10XVIII_2 10 10 10 1 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XVIII_1, rv10XVIII_2])
    · intro h; exact absurd h (by decide)
    · intro h; exact absurd h (by decide)
  · intro i j
    fin_cases i <;> fin_cases j <;> first | (intro hi _; exact absurd hi (by decide)) | (intro _ hj; exact absurd hj (by decide)) | (intro _ _)
    · exact cross_mem rv10XVIII_1 rv10XVIII_2 (!₂[1, 0, -1] : Space) 0 2 0 11 14 15 (1/6) (1/6) (2/3) (3/4) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_1, rv10XVIII_2, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_1, rv10XVIII_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_1, rv10XVIII_2])
    · exact cross_mem rv10XVIII_1 rv10XVIII_2 (!₂[1, 0, -1] : Space) 0 2 1 11 12 15 (1/3) (2/15) (8/15) (3/5) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_1, rv10XVIII_2, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_1, rv10XVIII_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_1, rv10XVIII_2])
    · exact cross_mem rv10XVIII_1 rv10XVIII_2 (!₂[1, 0, -1] : Space) 0 2 4 11 13 14 (1/5) (7/10) (1/10) (3/4) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_1, rv10XVIII_2, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_1, rv10XVIII_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_1, rv10XVIII_2])
    · exact cross_mem rv10XVIII_1 rv10XVIII_2 (!₂[1, 0, -1] : Space) 0 2 6 11 12 13 (1/2) (1/4) (1/4) (3/4) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_1, rv10XVIII_2, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_1, rv10XVIII_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_1, rv10XVIII_2])
    · exact cross_mem rv10XVIII_1 rv10XVIII_2 (!₂[1, 0, -1] : Space) 0 2 14 11 12 14 (2/3) (2/9) (1/9) (2/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_1, rv10XVIII_2, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_1, rv10XVIII_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_1, rv10XVIII_2])
    · exact cross_mem rv10XVIII_1 rv10XVIII_2 (!₂[1, 0, -1] : Space) 0 2 16 11 12 14 (2/11) (10/33) (17/33) (6/11) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_1, rv10XVIII_2, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_1, rv10XVIII_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_1, rv10XVIII_2])
    · exact cross_mem rv10XVIII_1 rv10XVIII_2 (!₂[1, 0, -1] : Space) 0 2 17 12 14 14 (2/9) (7/9) 0 (2/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_1, rv10XVIII_2, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_1, rv10XVIII_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_1, rv10XVIII_2])
    · exact cross_mem rv10XVIII_1 rv10XVIII_2 (!₂[1, 0, -1] : Space) 0 3 0 11 15 15 (1/3) (2/3) 0 (2/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_1, rv10XVIII_2, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_1, rv10XVIII_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_1, rv10XVIII_2])
    · exact cross_mem rv10XVIII_1 rv10XVIII_2 (!₂[1, 0, -1] : Space) 0 3 1 12 14 14 (2/3) (1/3) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_1, rv10XVIII_2, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_1, rv10XVIII_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_1, rv10XVIII_2])
    · exact cross_mem rv10XVIII_1 rv10XVIII_2 (!₂[1, 0, -1] : Space) 0 3 4 11 13 13 (1/3) (2/3) 0 (2/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_1, rv10XVIII_2, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_1, rv10XVIII_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_1, rv10XVIII_2])
    · exact cross_mem rv10XVIII_1 rv10XVIII_2 (!₂[1, 0, -1] : Space) 0 3 6 11 12 12 (1/3) (2/3) 0 (2/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_1, rv10XVIII_2, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_1, rv10XVIII_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_1, rv10XVIII_2])
    · exact cross_mem rv10XVIII_1 rv10XVIII_2 (!₂[1, 0, -1] : Space) 0 3 14 11 12 12 (5/7) (2/7) 0 (4/7) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_1, rv10XVIII_2, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_1, rv10XVIII_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_1, rv10XVIII_2])
    · exact cross_mem rv10XVIII_1 rv10XVIII_2 (!₂[1, 0, -1] : Space) 0 3 16 11 12 14 (1/3) (10/27) (8/27) (4/9) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_1, rv10XVIII_2, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_1, rv10XVIII_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_1, rv10XVIII_2])
    · exact cross_mem rv10XVIII_1 rv10XVIII_2 (!₂[1, 0, -1] : Space) 0 3 17 11 12 14 (1/7) (2/7) (4/7) (4/7) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_1, rv10XVIII_2, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_1, rv10XVIII_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_1, rv10XVIII_2])
    · exact cross_mem rv10XVIII_1 rv10XVIII_2 (!₂[1, 0, -1] : Space) 0 5 0 13 15 15 (1/2) (1/2) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_1, rv10XVIII_2, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_1, rv10XVIII_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_1, rv10XVIII_2])
    · exact cross_mem rv10XVIII_1 rv10XVIII_2 (!₂[1, 0, -1] : Space) 0 5 1 13 15 15 (5/6) (1/6) 0 (1/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_1, rv10XVIII_2, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_1, rv10XVIII_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_1, rv10XVIII_2])
    · exact cross_mem rv10XVIII_1 rv10XVIII_2 (!₂[1, 0, -1] : Space) 0 5 4 13 13 13 1 0 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_1, rv10XVIII_2, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_1, rv10XVIII_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_1, rv10XVIII_2])
    · exact cross_mem rv10XVIII_1 rv10XVIII_2 (!₂[1, 0, -1] : Space) 0 5 6 12 13 13 (1/2) (1/2) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_1, rv10XVIII_2, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_1, rv10XVIII_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_1, rv10XVIII_2])
    · exact cross_mem rv10XVIII_1 rv10XVIII_2 (!₂[1, 0, -1] : Space) 0 5 14 11 12 13 (1/5) (1/5) (3/5) (2/5) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_1, rv10XVIII_2, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_1, rv10XVIII_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_1, rv10XVIII_2])
    · exact cross_mem rv10XVIII_1 rv10XVIII_2 (!₂[1, 0, -1] : Space) 0 5 16 13 14 14 (6/7) (1/7) 0 (2/7) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_1, rv10XVIII_2, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_1, rv10XVIII_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_1, rv10XVIII_2])
    · exact cross_mem rv10XVIII_1 rv10XVIII_2 (!₂[1, 0, -1] : Space) 0 5 17 11 13 15 (1/10) (9/20) (9/20) (2/5) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_1, rv10XVIII_2, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_1, rv10XVIII_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_1, rv10XVIII_2])
    · exact cross_mem rv10XVIII_1 rv10XVIII_2 (!₂[1, 0, -1] : Space) 0 7 0 12 15 15 (1/2) (1/2) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_1, rv10XVIII_2, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_1, rv10XVIII_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_1, rv10XVIII_2])
    · exact cross_mem rv10XVIII_1 rv10XVIII_2 (!₂[1, 0, -1] : Space) 0 7 1 11 13 13 (1/3) (2/3) 0 (1/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_1, rv10XVIII_2, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_1, rv10XVIII_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_1, rv10XVIII_2])
    · exact cross_mem rv10XVIII_1 rv10XVIII_2 (!₂[1, 0, -1] : Space) 0 7 4 12 13 13 (1/2) (1/2) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_1, rv10XVIII_2, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_1, rv10XVIII_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_1, rv10XVIII_2])
    · exact cross_mem rv10XVIII_1 rv10XVIII_2 (!₂[1, 0, -1] : Space) 0 7 6 12 12 12 1 0 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_1, rv10XVIII_2, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_1, rv10XVIII_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_1, rv10XVIII_2])
    · exact cross_mem rv10XVIII_1 rv10XVIII_2 (!₂[1, 0, -1] : Space) 0 7 14 11 12 12 (1/5) (4/5) 0 (2/5) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_1, rv10XVIII_2, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_1, rv10XVIII_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_1, rv10XVIII_2])
    · exact cross_mem rv10XVIII_1 rv10XVIII_2 (!₂[1, 0, -1] : Space) 0 7 16 11 13 13 (3/7) (4/7) 0 (2/7) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_1, rv10XVIII_2, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_1, rv10XVIII_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_1, rv10XVIII_2])
    · exact cross_mem rv10XVIII_1 rv10XVIII_2 (!₂[1, 0, -1] : Space) 0 7 17 11 12 15 (1/5) (2/5) (2/5) (2/5) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_1, rv10XVIII_2, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_1, rv10XVIII_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_1, rv10XVIII_2])
    · exact cross_mem rv10XVIII_1 rv10XVIII_2 (!₂[1, 0, -1] : Space) 0 8 0 15 15 15 1 0 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_1, rv10XVIII_2, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_1, rv10XVIII_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_1, rv10XVIII_2])
    · exact cross_mem rv10XVIII_1 rv10XVIII_2 (!₂[1, 0, -1] : Space) 0 8 1 13 15 15 (1/6) (5/6) 0 (1/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_1, rv10XVIII_2, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_1, rv10XVIII_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_1, rv10XVIII_2])
    · exact cross_mem rv10XVIII_1 rv10XVIII_2 (!₂[1, 0, -1] : Space) 0 8 4 13 15 15 (1/2) (1/2) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_1, rv10XVIII_2, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_1, rv10XVIII_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_1, rv10XVIII_2])
    · exact cross_mem rv10XVIII_1 rv10XVIII_2 (!₂[1, 0, -1] : Space) 0 8 6 12 15 15 (1/2) (1/2) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_1, rv10XVIII_2, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_1, rv10XVIII_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_1, rv10XVIII_2])
    · exact cross_mem rv10XVIII_1 rv10XVIII_2 (!₂[1, 0, -1] : Space) 0 8 14 11 12 15 (1/5) (1/5) (3/5) (2/5) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_1, rv10XVIII_2, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_1, rv10XVIII_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_1, rv10XVIII_2])
    · exact cross_mem rv10XVIII_1 rv10XVIII_2 (!₂[1, 0, -1] : Space) 0 8 16 11 12 15 (1/21) (1/21) (19/21) (2/7) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_1, rv10XVIII_2, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_1, rv10XVIII_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_1, rv10XVIII_2])
    · exact cross_mem rv10XVIII_1 rv10XVIII_2 (!₂[1, 0, -1] : Space) 0 8 17 14 15 15 (1/5) (4/5) 0 (2/5) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_1, rv10XVIII_2, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_1, rv10XVIII_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_1, rv10XVIII_2])
    · exact cross_mem rv10XVIII_1 rv10XVIII_2 (!₂[1, 0, -1] : Space) 0 9 0 14 15 15 (1/3) (2/3) 0 (2/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_1, rv10XVIII_2, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_1, rv10XVIII_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_1, rv10XVIII_2])
    · exact cross_mem rv10XVIII_1 rv10XVIII_2 (!₂[1, 0, -1] : Space) 0 9 1 11 14 15 (1/6) (1/6) (2/3) (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_1, rv10XVIII_2, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_1, rv10XVIII_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_1, rv10XVIII_2])
    · exact cross_mem rv10XVIII_1 rv10XVIII_2 (!₂[1, 0, -1] : Space) 0 9 4 13 14 14 (2/3) (1/3) 0 (2/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_1, rv10XVIII_2, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_1, rv10XVIII_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_1, rv10XVIII_2])
    · exact cross_mem rv10XVIII_1 rv10XVIII_2 (!₂[1, 0, -1] : Space) 0 9 6 12 14 14 (2/3) (1/3) 0 (2/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_1, rv10XVIII_2, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_1, rv10XVIII_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_1, rv10XVIII_2])
    · exact cross_mem rv10XVIII_1 rv10XVIII_2 (!₂[1, 0, -1] : Space) 0 9 14 11 12 14 (2/7) (2/7) (3/7) (4/7) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_1, rv10XVIII_2, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_1, rv10XVIII_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_1, rv10XVIII_2])
    · exact cross_mem rv10XVIII_1 rv10XVIII_2 (!₂[1, 0, -1] : Space) 0 9 16 13 14 14 (2/9) (7/9) 0 (4/9) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_1, rv10XVIII_2, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_1, rv10XVIII_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_1, rv10XVIII_2])
    · exact cross_mem rv10XVIII_1 rv10XVIII_2 (!₂[1, 0, -1] : Space) 0 9 17 14 15 15 (5/7) (2/7) 0 (4/7) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_1, rv10XVIII_2, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_1, rv10XVIII_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_1, rv10XVIII_2])
    · exact cross_mem rv10XVIII_1 rv10XVIII_2 (!₂[1, 0, -1] : Space) 0 10 0 13 15 15 (1/6) (5/6) 0 (2/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_1, rv10XVIII_2, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_1, rv10XVIII_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_1, rv10XVIII_2])
    · exact cross_mem rv10XVIII_1 rv10XVIII_2 (!₂[1, 0, -1] : Space) 0 10 1 13 15 15 (1/2) (1/2) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_1, rv10XVIII_2, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_1, rv10XVIII_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_1, rv10XVIII_2])
    · exact cross_mem rv10XVIII_1 rv10XVIII_2 (!₂[1, 0, -1] : Space) 0 10 4 13 15 15 (5/6) (1/6) 0 (2/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_1, rv10XVIII_2, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_1, rv10XVIII_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_1, rv10XVIII_2])
    · exact cross_mem rv10XVIII_1 rv10XVIII_2 (!₂[1, 0, -1] : Space) 0 10 6 11 13 13 (1/3) (2/3) 0 (2/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_1, rv10XVIII_2, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_1, rv10XVIII_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_1, rv10XVIII_2])
    · exact cross_mem rv10XVIII_1 rv10XVIII_2 (!₂[1, 0, -1] : Space) 0 10 14 11 12 15 (1/7) (4/7) (2/7) (4/7) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_1, rv10XVIII_2, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_1, rv10XVIII_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_1, rv10XVIII_2])
    · exact cross_mem rv10XVIII_1 rv10XVIII_2 (!₂[1, 0, -1] : Space) 0 10 16 11 13 15 (1/9) (1/3) (5/9) (4/9) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_1, rv10XVIII_2, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_1, rv10XVIII_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_1, rv10XVIII_2])
    · exact cross_mem rv10XVIII_1 rv10XVIII_2 (!₂[1, 0, -1] : Space) 0 10 17 11 15 15 (1/7) (6/7) 0 (4/7) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_1, rv10XVIII_2, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_1, rv10XVIII_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_1, rv10XVIII_2])
    · exact cross_mem rv10XVIII_1 rv10XVIII_2 (!₂[1, 0, -1] : Space) 0 11 0 11 14 15 (1/12) (1/12) (5/6) (3/4) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_1, rv10XVIII_2, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_1, rv10XVIII_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_1, rv10XVIII_2])
    · exact cross_mem rv10XVIII_1 rv10XVIII_2 (!₂[1, 0, -1] : Space) 0 11 1 11 12 15 (1/15) (4/15) (2/3) (3/5) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_1, rv10XVIII_2, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_1, rv10XVIII_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_1, rv10XVIII_2])
    · exact cross_mem rv10XVIII_1 rv10XVIII_2 (!₂[1, 0, -1] : Space) 0 11 4 11 13 14 (1/20) (4/5) (3/20) (3/4) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_1, rv10XVIII_2, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_1, rv10XVIII_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_1, rv10XVIII_2])
    · exact cross_mem rv10XVIII_1 rv10XVIII_2 (!₂[1, 0, -1] : Space) 0 11 6 11 13 13 (1/2) (1/2) 0 (3/4) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_1, rv10XVIII_2, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_1, rv10XVIII_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_1, rv10XVIII_2])
    · exact cross_mem rv10XVIII_1 rv10XVIII_2 (!₂[1, 0, -1] : Space) 0 11 14 11 12 14 (1/3) (4/9) (2/9) (2/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_1, rv10XVIII_2, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_1, rv10XVIII_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_1, rv10XVIII_2])
    · exact cross_mem rv10XVIII_1 rv10XVIII_2 (!₂[1, 0, -1] : Space) 0 11 16 11 13 14 (1/11) (4/11) (6/11) (6/11) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_1, rv10XVIII_2, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_1, rv10XVIII_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_1, rv10XVIII_2])
    · exact cross_mem rv10XVIII_1 rv10XVIII_2 (!₂[1, 0, -1] : Space) 0 11 17 11 14 15 (1/9) (4/9) (4/9) (2/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_1, rv10XVIII_2, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_1, rv10XVIII_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_1, rv10XVIII_2])
    · exact cross_mem rv10XVIII_1 rv10XVIII_2 (!₂[1, 0, -1] : Space) 0 12 0 12 14 14 (2/5) (3/5) 0 (3/5) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_1, rv10XVIII_2, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_1, rv10XVIII_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_1, rv10XVIII_2])
    · exact cross_mem rv10XVIII_1 rv10XVIII_2 (!₂[1, 0, -1] : Space) 0 12 1 11 15 15 (5/7) (2/7) 0 (3/7) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_1, rv10XVIII_2, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_1, rv10XVIII_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_1, rv10XVIII_2])
    · exact cross_mem rv10XVIII_1 rv10XVIII_2 (!₂[1, 0, -1] : Space) 0 12 4 12 14 14 (4/5) (1/5) 0 (3/5) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_1, rv10XVIII_2, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_1, rv10XVIII_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_1, rv10XVIII_2])
    · exact cross_mem rv10XVIII_1 rv10XVIII_2 (!₂[1, 0, -1] : Space) 0 12 6 11 12 12 (3/5) (2/5) 0 (3/5) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_1, rv10XVIII_2, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_1, rv10XVIII_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_1, rv10XVIII_2])
    · exact cross_mem rv10XVIII_1 rv10XVIII_2 (!₂[1, 0, -1] : Space) 0 12 14 11 11 11 1 0 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_1, rv10XVIII_2, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_1, rv10XVIII_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_1, rv10XVIII_2])
    · exact cross_mem rv10XVIII_1 rv10XVIII_2 (!₂[1, 0, -1] : Space) 0 12 16 11 14 14 (3/4) (1/4) 0 (3/8) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_1, rv10XVIII_2, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_1, rv10XVIII_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_1, rv10XVIII_2])
    · exact cross_mem rv10XVIII_1 rv10XVIII_2 (!₂[1, 0, -1] : Space) 0 12 17 11 14 14 (1/2) (1/2) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_1, rv10XVIII_2, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_1, rv10XVIII_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_1, rv10XVIII_2])
    · exact cross_mem rv10XVIII_1 rv10XVIII_2 (!₂[1, 0, -1] : Space) 0 13 0 13 14 14 (2/7) (5/7) 0 (5/7) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_1, rv10XVIII_2, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_1, rv10XVIII_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_1, rv10XVIII_2])
    · exact cross_mem rv10XVIII_1 rv10XVIII_2 (!₂[1, 0, -1] : Space) 0 13 1 11 12 14 (1/9) (10/27) (14/27) (5/9) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_1, rv10XVIII_2, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_1, rv10XVIII_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_1, rv10XVIII_2])
    · exact cross_mem rv10XVIII_1 rv10XVIII_2 (!₂[1, 0, -1] : Space) 0 13 4 11 12 15 (1/21) (13/21) (1/3) (5/7) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_1, rv10XVIII_2, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_1, rv10XVIII_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_1, rv10XVIII_2])
    · exact cross_mem rv10XVIII_1 rv10XVIII_2 (!₂[1, 0, -1] : Space) 0 13 6 11 13 13 (5/7) (2/7) 0 (5/7) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_1, rv10XVIII_2, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_1, rv10XVIII_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_1, rv10XVIII_2])
    · exact cross_mem rv10XVIII_1 rv10XVIII_2 (!₂[1, 0, -1] : Space) 0 13 14 11 14 14 (7/8) (1/8) 0 (5/8) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_1, rv10XVIII_2, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_1, rv10XVIII_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_1, rv10XVIII_2])
    · exact cross_mem rv10XVIII_1 rv10XVIII_2 (!₂[1, 0, -1] : Space) 0 13 16 11 14 14 (1/2) (1/2) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_1, rv10XVIII_2, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_1, rv10XVIII_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_1, rv10XVIII_2])
    · exact cross_mem rv10XVIII_1 rv10XVIII_2 (!₂[1, 0, -1] : Space) 0 13 17 11 14 14 (1/4) (3/4) 0 (5/8) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_1, rv10XVIII_2, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_1, rv10XVIII_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_1, rv10XVIII_2])
    · exact cross_mem rv10XVIII_1 rv10XVIII_2 (!₂[1, 0, -1] : Space) 0 15 0 14 15 15 (3/5) (2/5) 0 (3/5) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_1, rv10XVIII_2, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_1, rv10XVIII_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_1, rv10XVIII_2])
    · exact cross_mem rv10XVIII_1 rv10XVIII_2 (!₂[1, 0, -1] : Space) 0 15 1 11 13 14 (1/35) (6/35) (4/5) (3/7) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_1, rv10XVIII_2, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_1, rv10XVIII_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_1, rv10XVIII_2])
    · exact cross_mem rv10XVIII_1 rv10XVIII_2 (!₂[1, 0, -1] : Space) 0 15 4 11 12 15 (1/5) (1/5) (3/5) (3/5) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_1, rv10XVIII_2, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_1, rv10XVIII_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_1, rv10XVIII_2])
    · exact cross_mem rv10XVIII_1 rv10XVIII_2 (!₂[1, 0, -1] : Space) 0 15 6 11 15 15 (3/5) (2/5) 0 (3/5) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_1, rv10XVIII_2, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_1, rv10XVIII_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_1, rv10XVIII_2])
    · exact cross_mem rv10XVIII_1 rv10XVIII_2 (!₂[1, 0, -1] : Space) 0 15 14 11 14 14 (1/2) (1/2) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_1, rv10XVIII_2, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_1, rv10XVIII_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_1, rv10XVIII_2])
    · exact cross_mem rv10XVIII_1 rv10XVIII_2 (!₂[1, 0, -1] : Space) 0 15 16 11 14 14 (1/8) (7/8) 0 (3/8) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_1, rv10XVIII_2, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_1, rv10XVIII_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_1, rv10XVIII_2])
    · exact cross_mem rv10XVIII_1 rv10XVIII_2 (!₂[1, 0, -1] : Space) 0 15 17 14 14 14 1 0 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_1, rv10XVIII_2, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_1, rv10XVIII_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_1, rv10XVIII_2])

noncomputable def rv10XVIII_3 : Fin 16 → Space := ![!₂[(-2), 0, 1], !₂[(-2), (-1), 0], !₂[0, (-2), 1], !₂[(-1), (-2), 0], !₂[0, (-1), 2], !₂[(-1), 0, 2], !₂[(-2), (-1/2), (-1/2)], !₂[(-2), (1/2), (1/2)], !₂[(-1), (-1), (-1)], !₂[(-1/2), (-2), (-1/2)], !₂[(1/2), (-2), (1/2)], !₂[(-1), 1, 1], !₂[(-1/2), (1/2), 2], !₂[0, 0, 0], !₂[(1/2), (-1/2), 2], !₂[1, (-1), 1]]

set_option maxHeartbeats 8000000 in
/-- 16 corners cut by `!₂[1, 1, 0] · z ≤ 0`: 16 corners (55 crossing segments) -/
theorem rs10XVIII_3 : convexHull ℝ (Set.range rv10XVIII_2) ∩ {z | inner ℝ (!₂[1, 1, 0] : Space) z ≤ 0} = convexHull ℝ (Set.range rv10XVIII_3) := by
  refine hull_cut_le rv10XVIII_2 rv10XVIII_3 _ _ (hull_cut rv10XVIII_2 rv10XVIII_3 (!₂[1, 1, 0] : Space) 0 ![true, true, true, true, false, false, true, true, true, true, false, true, true, true, false, false] ?_ ?_ ?_ ?_ ?_)
  · intro i; fin_cases i <;> norm_num [rv10XVIII_2, rv10XVIII_3, lin3_apply, lin3_neg]
  · intro i; fin_cases i <;> norm_num [rv10XVIII_2, rv10XVIII_3, lin3_apply, lin3_neg]
  · intro k; fin_cases k
    · exact ⟨mem_hull_two rv10XVIII_2 0 0 0 (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XVIII_2, rv10XVIII_3]), by norm_num [rv10XVIII_2, rv10XVIII_3, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv10XVIII_2 1 1 0 (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XVIII_2, rv10XVIII_3]), by norm_num [rv10XVIII_2, rv10XVIII_3, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv10XVIII_2 2 2 0 (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XVIII_2, rv10XVIII_3]), by norm_num [rv10XVIII_2, rv10XVIII_3, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv10XVIII_2 3 3 0 (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XVIII_2, rv10XVIII_3]), by norm_num [rv10XVIII_2, rv10XVIII_3, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv10XVIII_2 6 6 0 (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XVIII_2, rv10XVIII_3]), by norm_num [rv10XVIII_2, rv10XVIII_3, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv10XVIII_2 7 7 0 (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XVIII_2, rv10XVIII_3]), by norm_num [rv10XVIII_2, rv10XVIII_3, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv10XVIII_2 8 8 0 (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XVIII_2, rv10XVIII_3]), by norm_num [rv10XVIII_2, rv10XVIII_3, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv10XVIII_2 9 9 0 (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XVIII_2, rv10XVIII_3]), by norm_num [rv10XVIII_2, rv10XVIII_3, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv10XVIII_2 11 11 0 (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XVIII_2, rv10XVIII_3]), by norm_num [rv10XVIII_2, rv10XVIII_3, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv10XVIII_2 12 12 0 (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XVIII_2, rv10XVIII_3]), by norm_num [rv10XVIII_2, rv10XVIII_3, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv10XVIII_2 13 13 0 (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XVIII_2, rv10XVIII_3]), by norm_num [rv10XVIII_2, rv10XVIII_3, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv10XVIII_2 9 10 (1/2) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XVIII_2, rv10XVIII_3]), by norm_num [rv10XVIII_2, rv10XVIII_3, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv10XVIII_2 7 5 (1/2) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XVIII_2, rv10XVIII_3]), by norm_num [rv10XVIII_2, rv10XVIII_3, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv10XVIII_2 11 14 (1/2) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XVIII_2, rv10XVIII_3]), by norm_num [rv10XVIII_2, rv10XVIII_3, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv10XVIII_2 6 4 (1/2) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XVIII_2, rv10XVIII_3]), by norm_num [rv10XVIII_2, rv10XVIII_3, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv10XVIII_2 13 15 (1/2) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XVIII_2, rv10XVIII_3]), by norm_num [rv10XVIII_2, rv10XVIII_3, lin3_apply, lin3_neg]⟩
  · intro i; fin_cases i
    · intro _; exact mem_hull_three rv10XVIII_3 0 0 0 1 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XVIII_2, rv10XVIII_3])
    · intro _; exact mem_hull_three rv10XVIII_3 1 1 1 1 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XVIII_2, rv10XVIII_3])
    · intro _; exact mem_hull_three rv10XVIII_3 2 2 2 1 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XVIII_2, rv10XVIII_3])
    · intro _; exact mem_hull_three rv10XVIII_3 3 3 3 1 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XVIII_2, rv10XVIII_3])
    · intro h; exact absurd h (by decide)
    · intro h; exact absurd h (by decide)
    · intro _; exact mem_hull_three rv10XVIII_3 4 4 4 1 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XVIII_2, rv10XVIII_3])
    · intro _; exact mem_hull_three rv10XVIII_3 5 5 5 1 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XVIII_2, rv10XVIII_3])
    · intro _; exact mem_hull_three rv10XVIII_3 6 6 6 1 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XVIII_2, rv10XVIII_3])
    · intro _; exact mem_hull_three rv10XVIII_3 7 7 7 1 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XVIII_2, rv10XVIII_3])
    · intro h; exact absurd h (by decide)
    · intro _; exact mem_hull_three rv10XVIII_3 8 8 8 1 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XVIII_2, rv10XVIII_3])
    · intro _; exact mem_hull_three rv10XVIII_3 9 9 9 1 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XVIII_2, rv10XVIII_3])
    · intro _; exact mem_hull_three rv10XVIII_3 10 10 10 1 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XVIII_2, rv10XVIII_3])
    · intro h; exact absurd h (by decide)
    · intro h; exact absurd h (by decide)
  · intro i j
    fin_cases i <;> fin_cases j <;> first | (intro hi _; exact absurd hi (by decide)) | (intro _ hj; exact absurd hj (by decide)) | (intro _ _)
    · exact cross_mem rv10XVIII_2 rv10XVIII_3 (!₂[1, 1, 0] : Space) 0 0 4 11 14 14 (1/3) (2/3) 0 (2/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_2, rv10XVIII_3, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_2, rv10XVIII_3, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_2, rv10XVIII_3])
    · exact cross_mem rv10XVIII_2 rv10XVIII_3 (!₂[1, 1, 0] : Space) 0 0 5 11 12 12 (1/3) (2/3) 0 (2/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_2, rv10XVIII_3, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_2, rv10XVIII_3, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_2, rv10XVIII_3])
    · exact cross_mem rv10XVIII_2 rv10XVIII_3 (!₂[1, 1, 0] : Space) 0 0 10 11 12 12 (5/7) (2/7) 0 (4/7) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_2, rv10XVIII_3, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_2, rv10XVIII_3, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_2, rv10XVIII_3])
    · exact cross_mem rv10XVIII_2 rv10XVIII_3 (!₂[1, 1, 0] : Space) 0 0 14 11 15 15 (3/4) (1/4) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_2, rv10XVIII_3, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_2, rv10XVIII_3, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_2, rv10XVIII_3])
    · exact cross_mem rv10XVIII_2 rv10XVIII_3 (!₂[1, 1, 0] : Space) 0 0 15 11 12 15 (2/7) (2/7) (3/7) (4/7) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_2, rv10XVIII_3, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_2, rv10XVIII_3, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_2, rv10XVIII_3])
    · exact cross_mem rv10XVIII_2 rv10XVIII_3 (!₂[1, 1, 0] : Space) 0 1 4 12 15 15 (1/2) (1/2) 0 (3/4) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_2, rv10XVIII_3, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_2, rv10XVIII_3, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_2, rv10XVIII_3])
    · exact cross_mem rv10XVIII_2 rv10XVIII_3 (!₂[1, 1, 0] : Space) 0 1 5 11 12 13 (1/6) (2/3) (1/6) (3/4) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_2, rv10XVIII_3, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_2, rv10XVIII_3, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_2, rv10XVIII_3])
    · exact cross_mem rv10XVIII_2 rv10XVIII_3 (!₂[1, 1, 0] : Space) 0 1 10 11 15 15 (5/6) (1/6) 0 (2/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_2, rv10XVIII_3, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_2, rv10XVIII_3, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_2, rv10XVIII_3])
    · exact cross_mem rv10XVIII_2 rv10XVIII_3 (!₂[1, 1, 0] : Space) 0 1 14 11 12 13 (1/15) (4/15) (2/3) (3/5) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_2, rv10XVIII_3, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_2, rv10XVIII_3, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_2, rv10XVIII_3])
    · exact cross_mem rv10XVIII_2 rv10XVIII_3 (!₂[1, 1, 0] : Space) 0 1 15 11 15 15 (1/3) (2/3) 0 (2/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_2, rv10XVIII_3, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_2, rv10XVIII_3, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_2, rv10XVIII_3])
    · exact cross_mem rv10XVIII_2 rv10XVIII_3 (!₂[1, 1, 0] : Space) 0 2 4 14 15 15 (2/3) (1/3) 0 (2/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_2, rv10XVIII_3, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_2, rv10XVIII_3, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_2, rv10XVIII_3])
    · exact cross_mem rv10XVIII_2 rv10XVIII_3 (!₂[1, 1, 0] : Space) 0 2 5 11 14 14 (1/3) (2/3) 0 (2/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_2, rv10XVIII_3, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_2, rv10XVIII_3, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_2, rv10XVIII_3])
    · exact cross_mem rv10XVIII_2 rv10XVIII_3 (!₂[1, 1, 0] : Space) 0 2 10 11 12 15 (2/7) (2/7) (3/7) (4/7) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_2, rv10XVIII_3, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_2, rv10XVIII_3, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_2, rv10XVIII_3])
    · exact cross_mem rv10XVIII_2 rv10XVIII_3 (!₂[1, 1, 0] : Space) 0 2 14 11 15 15 (1/4) (3/4) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_2, rv10XVIII_3, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_2, rv10XVIII_3, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_2, rv10XVIII_3])
    · exact cross_mem rv10XVIII_2 rv10XVIII_3 (!₂[1, 1, 0] : Space) 0 2 15 14 15 15 (2/7) (5/7) 0 (4/7) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_2, rv10XVIII_3, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_2, rv10XVIII_3, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_2, rv10XVIII_3])
    · exact cross_mem rv10XVIII_2 rv10XVIII_3 (!₂[1, 1, 0] : Space) 0 3 4 11 14 15 (1/8) (1/2) (3/8) (3/4) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_2, rv10XVIII_3, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_2, rv10XVIII_3, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_2, rv10XVIII_3])
    · exact cross_mem rv10XVIII_2 rv10XVIII_3 (!₂[1, 1, 0] : Space) 0 3 5 11 14 14 (1/2) (1/2) 0 (3/4) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_2, rv10XVIII_3, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_2, rv10XVIII_3, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_2, rv10XVIII_3])
    · exact cross_mem rv10XVIII_2 rv10XVIII_3 (!₂[1, 1, 0] : Space) 0 3 10 11 15 15 (2/3) (1/3) 0 (2/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_2, rv10XVIII_3, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_2, rv10XVIII_3, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_2, rv10XVIII_3])
    · exact cross_mem rv10XVIII_2 rv10XVIII_3 (!₂[1, 1, 0] : Space) 0 3 14 11 13 15 (1/5) (2/5) (2/5) (3/5) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_2, rv10XVIII_3, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_2, rv10XVIII_3, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_2, rv10XVIII_3])
    · exact cross_mem rv10XVIII_2 rv10XVIII_3 (!₂[1, 1, 0] : Space) 0 3 15 11 15 15 (1/6) (5/6) 0 (2/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_2, rv10XVIII_3, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_2, rv10XVIII_3, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_2, rv10XVIII_3])
    · exact cross_mem rv10XVIII_2 rv10XVIII_3 (!₂[1, 1, 0] : Space) 0 6 4 14 14 14 1 0 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_2, rv10XVIII_3, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_2, rv10XVIII_3, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_2, rv10XVIII_3])
    · exact cross_mem rv10XVIII_2 rv10XVIII_3 (!₂[1, 1, 0] : Space) 0 6 5 12 14 14 (1/2) (1/2) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_2, rv10XVIII_3, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_2, rv10XVIII_3, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_2, rv10XVIII_3])
    · exact cross_mem rv10XVIII_2 rv10XVIII_3 (!₂[1, 1, 0] : Space) 0 6 10 11 12 14 (1/5) (1/5) (3/5) (2/5) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_2, rv10XVIII_3, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_2, rv10XVIII_3, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_2, rv10XVIII_3])
    · exact cross_mem rv10XVIII_2 rv10XVIII_3 (!₂[1, 1, 0] : Space) 0 6 14 11 13 14 (1/15) (2/15) (4/5) (1/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_2, rv10XVIII_3, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_2, rv10XVIII_3, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_2, rv10XVIII_3])
    · exact cross_mem rv10XVIII_2 rv10XVIII_3 (!₂[1, 1, 0] : Space) 0 6 15 14 15 15 (4/5) (1/5) 0 (2/5) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_2, rv10XVIII_3, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_2, rv10XVIII_3, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_2, rv10XVIII_3])
    · exact cross_mem rv10XVIII_2 rv10XVIII_3 (!₂[1, 1, 0] : Space) 0 7 4 12 14 14 (1/2) (1/2) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_2, rv10XVIII_3, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_2, rv10XVIII_3, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_2, rv10XVIII_3])
    · exact cross_mem rv10XVIII_2 rv10XVIII_3 (!₂[1, 1, 0] : Space) 0 7 5 12 12 12 1 0 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_2, rv10XVIII_3, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_2, rv10XVIII_3, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_2, rv10XVIII_3])
    · exact cross_mem rv10XVIII_2 rv10XVIII_3 (!₂[1, 1, 0] : Space) 0 7 10 11 12 12 (1/5) (4/5) 0 (2/5) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_2, rv10XVIII_3, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_2, rv10XVIII_3, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_2, rv10XVIII_3])
    · exact cross_mem rv10XVIII_2 rv10XVIII_3 (!₂[1, 1, 0] : Space) 0 7 14 11 12 14 (1/3) (1/3) (1/3) (1/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_2, rv10XVIII_3, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_2, rv10XVIII_3, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_2, rv10XVIII_3])
    · exact cross_mem rv10XVIII_2 rv10XVIII_3 (!₂[1, 1, 0] : Space) 0 7 15 11 12 14 (1/5) (1/5) (3/5) (2/5) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_2, rv10XVIII_3, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_2, rv10XVIII_3, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_2, rv10XVIII_3])
    · exact cross_mem rv10XVIII_2 rv10XVIII_3 (!₂[1, 1, 0] : Space) 0 8 4 11 12 15 (3/14) (2/7) (1/2) (5/7) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_2, rv10XVIII_3, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_2, rv10XVIII_3, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_2, rv10XVIII_3])
    · exact cross_mem rv10XVIII_2 rv10XVIII_3 (!₂[1, 1, 0] : Space) 0 8 5 11 14 14 (5/7) (2/7) 0 (5/7) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_2, rv10XVIII_3, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_2, rv10XVIII_3, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_2, rv10XVIII_3])
    · exact cross_mem rv10XVIII_2 rv10XVIII_3 (!₂[1, 1, 0] : Space) 0 8 10 11 13 13 (3/4) (1/4) 0 (5/8) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_2, rv10XVIII_3, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_2, rv10XVIII_3, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_2, rv10XVIII_3])
    · exact cross_mem rv10XVIII_2 rv10XVIII_3 (!₂[1, 1, 0] : Space) 0 8 14 11 13 13 (1/3) (2/3) 0 (5/9) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_2, rv10XVIII_3, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_2, rv10XVIII_3, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_2, rv10XVIII_3])
    · exact cross_mem rv10XVIII_2 rv10XVIII_3 (!₂[1, 1, 0] : Space) 0 8 15 13 14 14 (5/8) (3/8) 0 (5/8) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_2, rv10XVIII_3, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_2, rv10XVIII_3, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_2, rv10XVIII_3])
    · exact cross_mem rv10XVIII_2 rv10XVIII_3 (!₂[1, 1, 0] : Space) 0 9 4 11 12 15 (3/10) (2/5) (3/10) (3/5) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_2, rv10XVIII_3, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_2, rv10XVIII_3, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_2, rv10XVIII_3])
    · exact cross_mem rv10XVIII_2 rv10XVIII_3 (!₂[1, 1, 0] : Space) 0 9 5 11 12 12 (3/5) (2/5) 0 (3/5) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_2, rv10XVIII_3, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_2, rv10XVIII_3, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_2, rv10XVIII_3])
    · exact cross_mem rv10XVIII_2 rv10XVIII_3 (!₂[1, 1, 0] : Space) 0 9 10 11 11 11 1 0 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_2, rv10XVIII_3, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_2, rv10XVIII_3, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_2, rv10XVIII_3])
    · exact cross_mem rv10XVIII_2 rv10XVIII_3 (!₂[1, 1, 0] : Space) 0 9 14 11 13 13 (5/7) (2/7) 0 (3/7) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_2, rv10XVIII_3, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_2, rv10XVIII_3, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_2, rv10XVIII_3])
    · exact cross_mem rv10XVIII_2 rv10XVIII_3 (!₂[1, 1, 0] : Space) 0 9 15 11 15 15 (5/8) (3/8) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_2, rv10XVIII_3, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_2, rv10XVIII_3, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_2, rv10XVIII_3])
    · exact cross_mem rv10XVIII_2 rv10XVIII_3 (!₂[1, 1, 0] : Space) 0 11 4 11 15 15 (1/3) (2/3) 0 (2/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_2, rv10XVIII_3, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_2, rv10XVIII_3, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_2, rv10XVIII_3])
    · exact cross_mem rv10XVIII_2 rv10XVIII_3 (!₂[1, 1, 0] : Space) 0 11 5 11 15 15 (2/3) (1/3) 0 (2/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_2, rv10XVIII_3, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_2, rv10XVIII_3, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_2, rv10XVIII_3])
    · exact cross_mem rv10XVIII_2 rv10XVIII_3 (!₂[1, 1, 0] : Space) 0 11 10 11 13 13 (3/7) (4/7) 0 (4/7) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_2, rv10XVIII_3, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_2, rv10XVIII_3, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_2, rv10XVIII_3])
    · exact cross_mem rv10XVIII_2 rv10XVIII_3 (!₂[1, 1, 0] : Space) 0 11 14 13 13 13 1 0 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_2, rv10XVIII_3, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_2, rv10XVIII_3, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_2, rv10XVIII_3])
    · exact cross_mem rv10XVIII_2 rv10XVIII_3 (!₂[1, 1, 0] : Space) 0 11 15 13 15 15 (4/7) (3/7) 0 (4/7) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_2, rv10XVIII_3, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_2, rv10XVIII_3, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_2, rv10XVIII_3])
    · exact cross_mem rv10XVIII_2 rv10XVIII_3 (!₂[1, 1, 0] : Space) 0 12 4 12 15 15 (2/7) (5/7) 0 (5/7) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_2, rv10XVIII_3, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_2, rv10XVIII_3, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_2, rv10XVIII_3])
    · exact cross_mem rv10XVIII_2 rv10XVIII_3 (!₂[1, 1, 0] : Space) 0 12 5 11 12 15 (5/14) (2/7) (5/14) (5/7) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_2, rv10XVIII_3, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_2, rv10XVIII_3, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_2, rv10XVIII_3])
    · exact cross_mem rv10XVIII_2 rv10XVIII_3 (!₂[1, 1, 0] : Space) 0 12 10 12 13 13 (3/8) (5/8) 0 (5/8) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_2, rv10XVIII_3, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_2, rv10XVIII_3, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_2, rv10XVIII_3])
    · exact cross_mem rv10XVIII_2 rv10XVIII_3 (!₂[1, 1, 0] : Space) 0 12 14 13 15 15 (2/3) (1/3) 0 (5/9) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_2, rv10XVIII_3, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_2, rv10XVIII_3, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_2, rv10XVIII_3])
    · exact cross_mem rv10XVIII_2 rv10XVIII_3 (!₂[1, 1, 0] : Space) 0 12 15 13 15 15 (1/4) (3/4) 0 (5/8) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_2, rv10XVIII_3, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_2, rv10XVIII_3, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_2, rv10XVIII_3])
    · exact cross_mem rv10XVIII_2 rv10XVIII_3 (!₂[1, 1, 0] : Space) 0 13 4 14 15 15 (2/5) (3/5) 0 (3/5) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_2, rv10XVIII_3, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_2, rv10XVIII_3, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_2, rv10XVIII_3])
    · exact cross_mem rv10XVIII_2 rv10XVIII_3 (!₂[1, 1, 0] : Space) 0 13 5 11 12 15 (1/10) (2/5) (1/2) (3/5) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_2, rv10XVIII_3, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_2, rv10XVIII_3, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_2, rv10XVIII_3])
    · exact cross_mem rv10XVIII_2 rv10XVIII_3 (!₂[1, 1, 0] : Space) 0 13 10 11 15 15 (3/8) (5/8) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_2, rv10XVIII_3, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_2, rv10XVIII_3, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_2, rv10XVIII_3])
    · exact cross_mem rv10XVIII_2 rv10XVIII_3 (!₂[1, 1, 0] : Space) 0 13 14 13 15 15 (2/7) (5/7) 0 (3/7) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_2, rv10XVIII_3, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_2, rv10XVIII_3, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_2, rv10XVIII_3])
    · exact cross_mem rv10XVIII_2 rv10XVIII_3 (!₂[1, 1, 0] : Space) 0 13 15 15 15 15 1 0 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XVIII_2, rv10XVIII_3, lin3_apply, lin3_neg]) (by norm_num [rv10XVIII_2, rv10XVIII_3, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XVIII_2, rv10XVIII_3])

theorem rc10XVIII : truncOct ∩ orbitCone a3u4 = truncOct ∩ {z | inner ℝ (!₂[0, 1, -1] : Space) z ≤ 0} ∩ {z | inner ℝ (!₂[1, 0, -1] : Space) z ≤ 0} ∩ {z | inner ℝ (!₂[1, 1, 0] : Space) z ≤ 0} := by
  ext z
  constructor
  · rintro ⟨h, hc⟩
    have c1 := hc 1
    have c2 := hc 2
    have c3 := hc 3
    simp only [a3u4, inner3] at c1 c2 c3
    simp at c1 c2 c3
    refine ⟨⟨⟨h, ?_⟩, ?_⟩, ?_⟩ <;> (show inner ℝ _ z ≤ 0; rw [inner3]; simp; linarith)
  · rintro ⟨⟨⟨h, h1⟩, h2⟩, h3⟩
    simp only [mem_ofPred_eq, inner3] at h1 h2 h3
    simp at h1 h2 h3
    refine ⟨h, fun k => ?_⟩
    fin_cases k <;> simp [a3u4, inner3] <;> linarith

/-- 10-XVIII: the piece is the hull of its 16 corners -/
theorem area3_10XVIII_hull : truncOct ∩ orbitCone a3u4 = convexHull ℝ (Set.range rv10XVIII_3) := by
  rw [rc10XVIII, rp10XVIII, rs10XVIII_1, rs10XVIII_2, rs10XVIII_3]

set_option maxHeartbeats 8000000 in
/-- **Goldberg's row of 10-XVIII**: 16 corners, 10 faces, 24 edges, formula 1630-(16) -/
theorem area3_10XVIII_row :
    Octahedra.FaceData (truncOct ∩ orbitCone a3u4) 16 10 24 [(6, 1), (5, 6), (4, 3), (3, 0)] [(3, 16)] := by
  refine faceData_of_slack ![!₂[(-2), 0, 1], !₂[(-2), (-1), 0], !₂[0, (-2), 1], !₂[(-1), (-2), 0], !₂[0, (-1), 2], !₂[(-1), 0, 2], !₂[(-2), (-1/2), (-1/2)], !₂[(-2), (1/2), (1/2)], !₂[(-1), (-1), (-1)], !₂[(-1/2), (-2), (-1/2)], !₂[(1/2), (-2), (1/2)], !₂[(-1), 1, 1], !₂[(-1/2), (1/2), 2], !₂[0, 0, 0], !₂[(1/2), (-1/2), 2], !₂[1, (-1), 1]]
    ![(!₂[(-1), (-1), (-1)], 3), (!₂[(-1), (-1), 1], 3), (!₂[(-1), 0, 0], 2), (!₂[(-1), 1, 1], 3), (!₂[0, (-1), 0], 2), (!₂[0, 0, 1], 2), (!₂[0, 1, (-1)], 0), (!₂[1, (-1), 1], 3), (!₂[1, 0, (-1)], 0), (!₂[1, 1, 0], 0)]
    ![![false, true, true, true, false, false, false, false, false, false], ![true, true, true, false, false, false, false, false, false, false], ![false, true, false, false, true, false, false, true, false, false], ![true, true, false, false, true, false, false, false, false, false], ![false, true, false, false, false, true, false, true, false, false], ![false, true, false, true, false, true, false, false, false, false], ![true, false, true, false, false, false, true, false, false, false], ![false, false, true, true, false, false, true, false, false, false], ![true, false, false, false, false, false, true, false, true, false], ![true, false, false, false, true, false, false, false, true, false], ![false, false, false, false, true, false, false, true, true, false], ![false, false, false, true, false, false, true, false, false, true], ![false, false, false, true, false, true, false, false, false, true], ![false, false, false, false, false, false, true, false, true, true], ![false, false, false, false, false, true, false, true, false, true], ![false, false, false, false, false, false, false, true, true, true]]
    ![![2, 0, 0, 0, 2, 1, 1, 4, 3, 2], ![0, 0, 0, 2, 1, 2, 1, 4, 2, 3], ![2, 0, 2, 4, 0, 1, 3, 0, 1, 2], ![0, 0, 1, 4, 0, 2, 2, 2, 1, 3], ![4, 0, 2, 2, 1, 0, 3, 0, 2, 1], ![4, 0, 1, 0, 2, 0, 2, 2, 3, 1], ![0, 1, 0, 2, (3/2), (5/2), 0, 5, (3/2), (5/2)], ![2, 1, 0, 0, (5/2), (3/2), 0, 5, (5/2), (3/2)], ![0, 2, 1, 4, 1, 3, 0, 4, 0, 2], ![0, 1, (3/2), 5, 0, (5/2), (3/2), 2, 0, (5/2)], ![2, 1, (5/2), 5, 0, (3/2), (5/2), 0, 0, (3/2)], ![4, 2, 1, 0, 3, 1, 0, 4, 2, 0], ![5, 1, (3/2), 0, (5/2), 0, (3/2), 2, (5/2), 0], ![3, 3, 2, 3, 2, 2, 0, 3, 0, 0], ![5, 1, (5/2), 2, (3/2), 0, (5/2), 0, (3/2), 0], ![4, 2, 3, 4, 1, 1, 2, 0, 0, 0]]
    ![(1, 3, 6, 1, 2), (0, 1, 2, 2, 3), (0, 1, 6, 1, 3), (0, 5, 7, 1, 2), (2, 3, 9, 1, 7), (4, 5, 12, 1, 7), (6, 7, 8, 2, 0), (2, 4, 10, 1, 4), (8, 9, 10, 0, 6), (11, 12, 13, 3, 6)] (area3_10XVIII_hull.trans rfl) ?_ (by decide) (by decide) (by decide) (by decide)
  intro i j
  fin_cases i <;> fin_cases j
  · show inner ℝ (!₂[(-1), (-1), (-1)] : Space) (!₂[(-2), 0, 1] : Space) + 2 = 3 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-1), 1] : Space) (!₂[(-2), 0, 1] : Space) + 0 = 3 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), 0, 0] : Space) (!₂[(-2), 0, 1] : Space) + 0 = 2 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), 1, 1] : Space) (!₂[(-2), 0, 1] : Space) + 0 = 3 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[0, (-1), 0] : Space) (!₂[(-2), 0, 1] : Space) + 2 = 2 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 0, 1] : Space) (!₂[(-2), 0, 1] : Space) + 1 = 2 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 1, (-1)] : Space) (!₂[(-2), 0, 1] : Space) + 1 = 0 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 1] : Space) (!₂[(-2), 0, 1] : Space) + 4 = 3 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 0, (-1)] : Space) (!₂[(-2), 0, 1] : Space) + 3 = 0 ∧ (0:ℝ) < 3
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 1, 0] : Space) (!₂[(-2), 0, 1] : Space) + 2 = 0 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-1), (-1)] : Space) (!₂[(-2), (-1), 0] : Space) + 0 = 3 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), (-1), 1] : Space) (!₂[(-2), (-1), 0] : Space) + 0 = 3 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), 0, 0] : Space) (!₂[(-2), (-1), 0] : Space) + 0 = 2 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), 1, 1] : Space) (!₂[(-2), (-1), 0] : Space) + 2 = 3 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-1), 0] : Space) (!₂[(-2), (-1), 0] : Space) + 1 = 2 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 0, 1] : Space) (!₂[(-2), (-1), 0] : Space) + 2 = 2 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 1, (-1)] : Space) (!₂[(-2), (-1), 0] : Space) + 1 = 0 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 1] : Space) (!₂[(-2), (-1), 0] : Space) + 4 = 3 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 0, (-1)] : Space) (!₂[(-2), (-1), 0] : Space) + 2 = 0 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 1, 0] : Space) (!₂[(-2), (-1), 0] : Space) + 3 = 0 ∧ (0:ℝ) < 3
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-1), (-1)] : Space) (!₂[0, (-2), 1] : Space) + 2 = 3 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-1), 1] : Space) (!₂[0, (-2), 1] : Space) + 0 = 3 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), 0, 0] : Space) (!₂[0, (-2), 1] : Space) + 2 = 2 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, 1] : Space) (!₂[0, (-2), 1] : Space) + 4 = 3 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-1), 0] : Space) (!₂[0, (-2), 1] : Space) + 0 = 2 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[0, 0, 1] : Space) (!₂[0, (-2), 1] : Space) + 1 = 2 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 1, (-1)] : Space) (!₂[0, (-2), 1] : Space) + 3 = 0 ∧ (0:ℝ) < 3
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 1] : Space) (!₂[0, (-2), 1] : Space) + 0 = 3 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, 0, (-1)] : Space) (!₂[0, (-2), 1] : Space) + 1 = 0 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 1, 0] : Space) (!₂[0, (-2), 1] : Space) + 2 = 0 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-1), (-1)] : Space) (!₂[(-1), (-2), 0] : Space) + 0 = 3 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), (-1), 1] : Space) (!₂[(-1), (-2), 0] : Space) + 0 = 3 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), 0, 0] : Space) (!₂[(-1), (-2), 0] : Space) + 1 = 2 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, 1] : Space) (!₂[(-1), (-2), 0] : Space) + 4 = 3 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-1), 0] : Space) (!₂[(-1), (-2), 0] : Space) + 0 = 2 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[0, 0, 1] : Space) (!₂[(-1), (-2), 0] : Space) + 2 = 2 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 1, (-1)] : Space) (!₂[(-1), (-2), 0] : Space) + 2 = 0 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 1] : Space) (!₂[(-1), (-2), 0] : Space) + 2 = 3 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 0, (-1)] : Space) (!₂[(-1), (-2), 0] : Space) + 1 = 0 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 1, 0] : Space) (!₂[(-1), (-2), 0] : Space) + 3 = 0 ∧ (0:ℝ) < 3
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-1), (-1)] : Space) (!₂[0, (-1), 2] : Space) + 4 = 3 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-1), 1] : Space) (!₂[0, (-1), 2] : Space) + 0 = 3 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), 0, 0] : Space) (!₂[0, (-1), 2] : Space) + 2 = 2 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, 1] : Space) (!₂[0, (-1), 2] : Space) + 2 = 3 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-1), 0] : Space) (!₂[0, (-1), 2] : Space) + 1 = 2 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 0, 1] : Space) (!₂[0, (-1), 2] : Space) + 0 = 2 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[0, 1, (-1)] : Space) (!₂[0, (-1), 2] : Space) + 3 = 0 ∧ (0:ℝ) < 3
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 1] : Space) (!₂[0, (-1), 2] : Space) + 0 = 3 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, 0, (-1)] : Space) (!₂[0, (-1), 2] : Space) + 2 = 0 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 1, 0] : Space) (!₂[0, (-1), 2] : Space) + 1 = 0 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-1), (-1)] : Space) (!₂[(-1), 0, 2] : Space) + 4 = 3 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-1), 1] : Space) (!₂[(-1), 0, 2] : Space) + 0 = 3 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), 0, 0] : Space) (!₂[(-1), 0, 2] : Space) + 1 = 2 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, 1] : Space) (!₂[(-1), 0, 2] : Space) + 0 = 3 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[0, (-1), 0] : Space) (!₂[(-1), 0, 2] : Space) + 2 = 2 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 0, 1] : Space) (!₂[(-1), 0, 2] : Space) + 0 = 2 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[0, 1, (-1)] : Space) (!₂[(-1), 0, 2] : Space) + 2 = 0 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 1] : Space) (!₂[(-1), 0, 2] : Space) + 2 = 3 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 0, (-1)] : Space) (!₂[(-1), 0, 2] : Space) + 3 = 0 ∧ (0:ℝ) < 3
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 1, 0] : Space) (!₂[(-1), 0, 2] : Space) + 1 = 0 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-1), (-1)] : Space) (!₂[(-2), (-1/2), (-1/2)] : Space) + 0 = 3 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), (-1), 1] : Space) (!₂[(-2), (-1/2), (-1/2)] : Space) + 1 = 3 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 0, 0] : Space) (!₂[(-2), (-1/2), (-1/2)] : Space) + 0 = 2 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), 1, 1] : Space) (!₂[(-2), (-1/2), (-1/2)] : Space) + 2 = 3 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-1), 0] : Space) (!₂[(-2), (-1/2), (-1/2)] : Space) + (3/2) = 2 ∧ (0:ℝ) < (3/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 0, 1] : Space) (!₂[(-2), (-1/2), (-1/2)] : Space) + (5/2) = 2 ∧ (0:ℝ) < (5/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 1, (-1)] : Space) (!₂[(-2), (-1/2), (-1/2)] : Space) + 0 = 0 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, (-1), 1] : Space) (!₂[(-2), (-1/2), (-1/2)] : Space) + 5 = 3 ∧ (0:ℝ) < 5
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 0, (-1)] : Space) (!₂[(-2), (-1/2), (-1/2)] : Space) + (3/2) = 0 ∧ (0:ℝ) < (3/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 1, 0] : Space) (!₂[(-2), (-1/2), (-1/2)] : Space) + (5/2) = 0 ∧ (0:ℝ) < (5/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-1), (-1)] : Space) (!₂[(-2), (1/2), (1/2)] : Space) + 2 = 3 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-1), 1] : Space) (!₂[(-2), (1/2), (1/2)] : Space) + 1 = 3 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 0, 0] : Space) (!₂[(-2), (1/2), (1/2)] : Space) + 0 = 2 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), 1, 1] : Space) (!₂[(-2), (1/2), (1/2)] : Space) + 0 = 3 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[0, (-1), 0] : Space) (!₂[(-2), (1/2), (1/2)] : Space) + (5/2) = 2 ∧ (0:ℝ) < (5/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 0, 1] : Space) (!₂[(-2), (1/2), (1/2)] : Space) + (3/2) = 2 ∧ (0:ℝ) < (3/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 1, (-1)] : Space) (!₂[(-2), (1/2), (1/2)] : Space) + 0 = 0 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, (-1), 1] : Space) (!₂[(-2), (1/2), (1/2)] : Space) + 5 = 3 ∧ (0:ℝ) < 5
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 0, (-1)] : Space) (!₂[(-2), (1/2), (1/2)] : Space) + (5/2) = 0 ∧ (0:ℝ) < (5/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 1, 0] : Space) (!₂[(-2), (1/2), (1/2)] : Space) + (3/2) = 0 ∧ (0:ℝ) < (3/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-1), (-1)] : Space) (!₂[(-1), (-1), (-1)] : Space) + 0 = 3 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), (-1), 1] : Space) (!₂[(-1), (-1), (-1)] : Space) + 2 = 3 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 0, 0] : Space) (!₂[(-1), (-1), (-1)] : Space) + 1 = 2 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, 1] : Space) (!₂[(-1), (-1), (-1)] : Space) + 4 = 3 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-1), 0] : Space) (!₂[(-1), (-1), (-1)] : Space) + 1 = 2 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 0, 1] : Space) (!₂[(-1), (-1), (-1)] : Space) + 3 = 2 ∧ (0:ℝ) < 3
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 1, (-1)] : Space) (!₂[(-1), (-1), (-1)] : Space) + 0 = 0 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, (-1), 1] : Space) (!₂[(-1), (-1), (-1)] : Space) + 4 = 3 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 0, (-1)] : Space) (!₂[(-1), (-1), (-1)] : Space) + 0 = 0 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, 1, 0] : Space) (!₂[(-1), (-1), (-1)] : Space) + 2 = 0 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-1), (-1)] : Space) (!₂[(-1/2), (-2), (-1/2)] : Space) + 0 = 3 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), (-1), 1] : Space) (!₂[(-1/2), (-2), (-1/2)] : Space) + 1 = 3 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 0, 0] : Space) (!₂[(-1/2), (-2), (-1/2)] : Space) + (3/2) = 2 ∧ (0:ℝ) < (3/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, 1] : Space) (!₂[(-1/2), (-2), (-1/2)] : Space) + 5 = 3 ∧ (0:ℝ) < 5
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-1), 0] : Space) (!₂[(-1/2), (-2), (-1/2)] : Space) + 0 = 2 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[0, 0, 1] : Space) (!₂[(-1/2), (-2), (-1/2)] : Space) + (5/2) = 2 ∧ (0:ℝ) < (5/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 1, (-1)] : Space) (!₂[(-1/2), (-2), (-1/2)] : Space) + (3/2) = 0 ∧ (0:ℝ) < (3/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 1] : Space) (!₂[(-1/2), (-2), (-1/2)] : Space) + 2 = 3 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 0, (-1)] : Space) (!₂[(-1/2), (-2), (-1/2)] : Space) + 0 = 0 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, 1, 0] : Space) (!₂[(-1/2), (-2), (-1/2)] : Space) + (5/2) = 0 ∧ (0:ℝ) < (5/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-1), (-1)] : Space) (!₂[(1/2), (-2), (1/2)] : Space) + 2 = 3 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-1), 1] : Space) (!₂[(1/2), (-2), (1/2)] : Space) + 1 = 3 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 0, 0] : Space) (!₂[(1/2), (-2), (1/2)] : Space) + (5/2) = 2 ∧ (0:ℝ) < (5/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, 1] : Space) (!₂[(1/2), (-2), (1/2)] : Space) + 5 = 3 ∧ (0:ℝ) < 5
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-1), 0] : Space) (!₂[(1/2), (-2), (1/2)] : Space) + 0 = 2 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[0, 0, 1] : Space) (!₂[(1/2), (-2), (1/2)] : Space) + (3/2) = 2 ∧ (0:ℝ) < (3/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 1, (-1)] : Space) (!₂[(1/2), (-2), (1/2)] : Space) + (5/2) = 0 ∧ (0:ℝ) < (5/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 1] : Space) (!₂[(1/2), (-2), (1/2)] : Space) + 0 = 3 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, 0, (-1)] : Space) (!₂[(1/2), (-2), (1/2)] : Space) + 0 = 0 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, 1, 0] : Space) (!₂[(1/2), (-2), (1/2)] : Space) + (3/2) = 0 ∧ (0:ℝ) < (3/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-1), (-1)] : Space) (!₂[(-1), 1, 1] : Space) + 4 = 3 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-1), 1] : Space) (!₂[(-1), 1, 1] : Space) + 2 = 3 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 0, 0] : Space) (!₂[(-1), 1, 1] : Space) + 1 = 2 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, 1] : Space) (!₂[(-1), 1, 1] : Space) + 0 = 3 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[0, (-1), 0] : Space) (!₂[(-1), 1, 1] : Space) + 3 = 2 ∧ (0:ℝ) < 3
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 0, 1] : Space) (!₂[(-1), 1, 1] : Space) + 1 = 2 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 1, (-1)] : Space) (!₂[(-1), 1, 1] : Space) + 0 = 0 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, (-1), 1] : Space) (!₂[(-1), 1, 1] : Space) + 4 = 3 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 0, (-1)] : Space) (!₂[(-1), 1, 1] : Space) + 2 = 0 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 1, 0] : Space) (!₂[(-1), 1, 1] : Space) + 0 = 0 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), (-1), (-1)] : Space) (!₂[(-1/2), (1/2), 2] : Space) + 5 = 3 ∧ (0:ℝ) < 5
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-1), 1] : Space) (!₂[(-1/2), (1/2), 2] : Space) + 1 = 3 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 0, 0] : Space) (!₂[(-1/2), (1/2), 2] : Space) + (3/2) = 2 ∧ (0:ℝ) < (3/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, 1] : Space) (!₂[(-1/2), (1/2), 2] : Space) + 0 = 3 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[0, (-1), 0] : Space) (!₂[(-1/2), (1/2), 2] : Space) + (5/2) = 2 ∧ (0:ℝ) < (5/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 0, 1] : Space) (!₂[(-1/2), (1/2), 2] : Space) + 0 = 2 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[0, 1, (-1)] : Space) (!₂[(-1/2), (1/2), 2] : Space) + (3/2) = 0 ∧ (0:ℝ) < (3/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 1] : Space) (!₂[(-1/2), (1/2), 2] : Space) + 2 = 3 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 0, (-1)] : Space) (!₂[(-1/2), (1/2), 2] : Space) + (5/2) = 0 ∧ (0:ℝ) < (5/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 1, 0] : Space) (!₂[(-1/2), (1/2), 2] : Space) + 0 = 0 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), (-1), (-1)] : Space) (!₂[0, 0, 0] : Space) + 3 = 3 ∧ (0:ℝ) < 3
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-1), 1] : Space) (!₂[0, 0, 0] : Space) + 3 = 3 ∧ (0:ℝ) < 3
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 0, 0] : Space) (!₂[0, 0, 0] : Space) + 2 = 2 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, 1] : Space) (!₂[0, 0, 0] : Space) + 3 = 3 ∧ (0:ℝ) < 3
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-1), 0] : Space) (!₂[0, 0, 0] : Space) + 2 = 2 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 0, 1] : Space) (!₂[0, 0, 0] : Space) + 2 = 2 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 1, (-1)] : Space) (!₂[0, 0, 0] : Space) + 0 = 0 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, (-1), 1] : Space) (!₂[0, 0, 0] : Space) + 3 = 3 ∧ (0:ℝ) < 3
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 0, (-1)] : Space) (!₂[0, 0, 0] : Space) + 0 = 0 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, 1, 0] : Space) (!₂[0, 0, 0] : Space) + 0 = 0 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), (-1), (-1)] : Space) (!₂[(1/2), (-1/2), 2] : Space) + 5 = 3 ∧ (0:ℝ) < 5
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-1), 1] : Space) (!₂[(1/2), (-1/2), 2] : Space) + 1 = 3 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 0, 0] : Space) (!₂[(1/2), (-1/2), 2] : Space) + (5/2) = 2 ∧ (0:ℝ) < (5/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, 1] : Space) (!₂[(1/2), (-1/2), 2] : Space) + 2 = 3 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-1), 0] : Space) (!₂[(1/2), (-1/2), 2] : Space) + (3/2) = 2 ∧ (0:ℝ) < (3/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 0, 1] : Space) (!₂[(1/2), (-1/2), 2] : Space) + 0 = 2 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[0, 1, (-1)] : Space) (!₂[(1/2), (-1/2), 2] : Space) + (5/2) = 0 ∧ (0:ℝ) < (5/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 1] : Space) (!₂[(1/2), (-1/2), 2] : Space) + 0 = 3 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, 0, (-1)] : Space) (!₂[(1/2), (-1/2), 2] : Space) + (3/2) = 0 ∧ (0:ℝ) < (3/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 1, 0] : Space) (!₂[(1/2), (-1/2), 2] : Space) + 0 = 0 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), (-1), (-1)] : Space) (!₂[1, (-1), 1] : Space) + 4 = 3 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-1), 1] : Space) (!₂[1, (-1), 1] : Space) + 2 = 3 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 0, 0] : Space) (!₂[1, (-1), 1] : Space) + 3 = 2 ∧ (0:ℝ) < 3
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, 1] : Space) (!₂[1, (-1), 1] : Space) + 4 = 3 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-1), 0] : Space) (!₂[1, (-1), 1] : Space) + 1 = 2 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 0, 1] : Space) (!₂[1, (-1), 1] : Space) + 1 = 2 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 1, (-1)] : Space) (!₂[1, (-1), 1] : Space) + 2 = 0 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 1] : Space) (!₂[1, (-1), 1] : Space) + 0 = 3 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, 0, (-1)] : Space) (!₂[1, (-1), 1] : Space) + 0 = 0 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, 1, 0] : Space) (!₂[1, (-1), 1] : Space) + 0 = 0 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩

#print axioms area3_10XVIII_row

end GoldbergRevisited
