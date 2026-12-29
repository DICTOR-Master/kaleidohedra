import Area3Instances
import GoldbergRevisited.P4FamCert
/-!
# Area 3 (29 Dec 2026): Goldberg's row of 10-XXVI in Lean

Written by `scripts/area3_gen_rows.py` of the atlas study. The half of the truncated octahedron of `area3_10XXVI`.
The piece is proved equal to the convex hull of its listed corners (`area3_10XXVI_hull`: the parent cut by one plane at a time,
`hull_cut` of the Part IV library), and the row (corners, faces, edges, faces by number of corners, corners by number of
faces) is `Octahedra.FaceData` by `faceData_of_slack` (`area3_10XXVI_row`). With Claude (Anthropic).
-/
namespace GoldbergRevisited
open Set

noncomputable def rv10XXVI_0 : Fin 24 → Space := ![!₂[2, 1, 0], !₂[2, 0, 1], !₂[2, 0, (-1)], !₂[2, (-1), 0], !₂[(-2), 1, 0], !₂[(-2), 0, 1], !₂[(-2), 0, (-1)], !₂[(-2), (-1), 0], !₂[1, 2, 0], !₂[0, 2, 1], !₂[0, 2, (-1)], !₂[(-1), 2, 0], !₂[1, (-2), 0], !₂[0, (-2), 1], !₂[0, (-2), (-1)], !₂[(-1), (-2), 0], !₂[1, 0, 2], !₂[0, 1, 2], !₂[0, (-1), 2], !₂[(-1), 0, 2], !₂[1, 0, (-2)], !₂[0, 1, (-2)], !₂[0, (-1), (-2)], !₂[(-1), 0, (-2)]]

theorem rp10XXVI : truncOct = convexHull ℝ (Set.range rv10XXVI_0) := by
  simp only [truncOct, toPts, rv10XXVI_0, Matrix.range_cons, Matrix.range_empty, Set.union_empty, Set.singleton_union]

noncomputable def rv10XXVI_1 : Fin 16 → Space := ![!₂[2, 1, 0], !₂[2, 0, (-1)], !₂[2, (-1), 0], !₂[(-2), 1, 0], !₂[(-2), 0, (-1)], !₂[(-2), (-1), 0], !₂[1, 2, 0], !₂[0, 2, (-1)], !₂[(-1), 2, 0], !₂[1, (-2), 0], !₂[0, (-2), (-1)], !₂[(-1), (-2), 0], !₂[1, 0, (-2)], !₂[0, 1, (-2)], !₂[0, (-1), (-2)], !₂[(-1), 0, (-2)]]

set_option maxHeartbeats 8000000 in
/-- 24 corners cut by `!₂[0, 0, 1] · z ≤ 0`: 16 corners (128 crossing segments) -/
theorem rs10XXVI_1 : convexHull ℝ (Set.range rv10XXVI_0) ∩ {z | inner ℝ (!₂[0, 0, 1] : Space) z ≤ 0} = convexHull ℝ (Set.range rv10XXVI_1) := by
  refine hull_cut_le rv10XXVI_0 rv10XXVI_1 _ _ (hull_cut rv10XXVI_0 rv10XXVI_1 (!₂[0, 0, 1] : Space) 0 ![true, false, true, true, true, false, true, true, true, false, true, true, true, false, true, true, false, false, false, false, true, true, true, true] ?_ ?_ ?_ ?_ ?_)
  · intro i; fin_cases i <;> norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]
  · intro i; fin_cases i <;> norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]
  · intro k; fin_cases k
    · exact ⟨mem_hull_two rv10XXVI_0 0 0 0 (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XXVI_0, rv10XXVI_1]), by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv10XXVI_0 2 2 0 (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XXVI_0, rv10XXVI_1]), by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv10XXVI_0 3 3 0 (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XXVI_0, rv10XXVI_1]), by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv10XXVI_0 4 4 0 (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XXVI_0, rv10XXVI_1]), by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv10XXVI_0 6 6 0 (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XXVI_0, rv10XXVI_1]), by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv10XXVI_0 7 7 0 (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XXVI_0, rv10XXVI_1]), by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv10XXVI_0 8 8 0 (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XXVI_0, rv10XXVI_1]), by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv10XXVI_0 10 10 0 (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XXVI_0, rv10XXVI_1]), by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv10XXVI_0 11 11 0 (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XXVI_0, rv10XXVI_1]), by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv10XXVI_0 12 12 0 (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XXVI_0, rv10XXVI_1]), by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv10XXVI_0 14 14 0 (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XXVI_0, rv10XXVI_1]), by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv10XXVI_0 15 15 0 (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XXVI_0, rv10XXVI_1]), by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv10XXVI_0 20 20 0 (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XXVI_0, rv10XXVI_1]), by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv10XXVI_0 21 21 0 (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XXVI_0, rv10XXVI_1]), by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv10XXVI_0 22 22 0 (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XXVI_0, rv10XXVI_1]), by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv10XXVI_0 23 23 0 (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XXVI_0, rv10XXVI_1]), by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]⟩
  · intro i; fin_cases i
    · intro _; exact mem_hull_three rv10XXVI_1 0 0 0 1 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XXVI_0, rv10XXVI_1])
    · intro h; exact absurd h (by decide)
    · intro _; exact mem_hull_three rv10XXVI_1 1 1 1 1 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XXVI_0, rv10XXVI_1])
    · intro _; exact mem_hull_three rv10XXVI_1 2 2 2 1 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XXVI_0, rv10XXVI_1])
    · intro _; exact mem_hull_three rv10XXVI_1 3 3 3 1 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XXVI_0, rv10XXVI_1])
    · intro h; exact absurd h (by decide)
    · intro _; exact mem_hull_three rv10XXVI_1 4 4 4 1 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XXVI_0, rv10XXVI_1])
    · intro _; exact mem_hull_three rv10XXVI_1 5 5 5 1 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XXVI_0, rv10XXVI_1])
    · intro _; exact mem_hull_three rv10XXVI_1 6 6 6 1 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XXVI_0, rv10XXVI_1])
    · intro h; exact absurd h (by decide)
    · intro _; exact mem_hull_three rv10XXVI_1 7 7 7 1 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XXVI_0, rv10XXVI_1])
    · intro _; exact mem_hull_three rv10XXVI_1 8 8 8 1 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XXVI_0, rv10XXVI_1])
    · intro _; exact mem_hull_three rv10XXVI_1 9 9 9 1 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XXVI_0, rv10XXVI_1])
    · intro h; exact absurd h (by decide)
    · intro _; exact mem_hull_three rv10XXVI_1 10 10 10 1 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XXVI_0, rv10XXVI_1])
    · intro _; exact mem_hull_three rv10XXVI_1 11 11 11 1 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XXVI_0, rv10XXVI_1])
    · intro h; exact absurd h (by decide)
    · intro h; exact absurd h (by decide)
    · intro h; exact absurd h (by decide)
    · intro h; exact absurd h (by decide)
    · intro _; exact mem_hull_three rv10XXVI_1 12 12 12 1 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XXVI_0, rv10XXVI_1])
    · intro _; exact mem_hull_three rv10XXVI_1 13 13 13 1 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XXVI_0, rv10XXVI_1])
    · intro _; exact mem_hull_three rv10XXVI_1 14 14 14 1 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XXVI_0, rv10XXVI_1])
    · intro _; exact mem_hull_three rv10XXVI_1 15 15 15 1 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XXVI_0, rv10XXVI_1])
  · intro i j
    fin_cases i <;> fin_cases j <;> first | (intro hi _; exact absurd hi (by decide)) | (intro _ hj; exact absurd hj (by decide)) | (intro _ _)
    · exact cross_mem rv10XXVI_0 rv10XXVI_1 (!₂[0, 0, 1] : Space) 0 0 1 0 0 0 1 0 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXVI_0, rv10XXVI_1])
    · exact cross_mem rv10XXVI_0 rv10XXVI_1 (!₂[0, 0, 1] : Space) 0 0 5 0 0 0 1 0 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXVI_0, rv10XXVI_1])
    · exact cross_mem rv10XXVI_0 rv10XXVI_1 (!₂[0, 0, 1] : Space) 0 0 9 0 0 0 1 0 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXVI_0, rv10XXVI_1])
    · exact cross_mem rv10XXVI_0 rv10XXVI_1 (!₂[0, 0, 1] : Space) 0 0 13 0 0 0 1 0 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXVI_0, rv10XXVI_1])
    · exact cross_mem rv10XXVI_0 rv10XXVI_1 (!₂[0, 0, 1] : Space) 0 0 16 0 0 0 1 0 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXVI_0, rv10XXVI_1])
    · exact cross_mem rv10XXVI_0 rv10XXVI_1 (!₂[0, 0, 1] : Space) 0 0 17 0 0 0 1 0 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXVI_0, rv10XXVI_1])
    · exact cross_mem rv10XXVI_0 rv10XXVI_1 (!₂[0, 0, 1] : Space) 0 0 18 0 0 0 1 0 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXVI_0, rv10XXVI_1])
    · exact cross_mem rv10XXVI_0 rv10XXVI_1 (!₂[0, 0, 1] : Space) 0 0 19 0 0 0 1 0 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXVI_0, rv10XXVI_1])
    · exact cross_mem rv10XXVI_0 rv10XXVI_1 (!₂[0, 0, 1] : Space) 0 2 1 0 2 2 (1/2) (1/2) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXVI_0, rv10XXVI_1])
    · exact cross_mem rv10XXVI_0 rv10XXVI_1 (!₂[0, 0, 1] : Space) 0 2 5 0 5 5 (1/2) (1/2) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXVI_0, rv10XXVI_1])
    · exact cross_mem rv10XXVI_0 rv10XXVI_1 (!₂[0, 0, 1] : Space) 0 2 9 0 3 3 (3/4) (1/4) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXVI_0, rv10XXVI_1])
    · exact cross_mem rv10XXVI_0 rv10XXVI_1 (!₂[0, 0, 1] : Space) 0 2 13 2 5 5 (3/4) (1/4) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXVI_0, rv10XXVI_1])
    · exact cross_mem rv10XXVI_0 rv10XXVI_1 (!₂[0, 0, 1] : Space) 0 2 16 0 9 9 (2/3) (1/3) 0 (1/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXVI_0, rv10XXVI_1])
    · exact cross_mem rv10XXVI_0 rv10XXVI_1 (!₂[0, 0, 1] : Space) 0 2 17 0 11 11 (7/9) (2/9) 0 (1/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXVI_0, rv10XXVI_1])
    · exact cross_mem rv10XXVI_0 rv10XXVI_1 (!₂[0, 0, 1] : Space) 0 2 18 2 8 8 (7/9) (2/9) 0 (1/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXVI_0, rv10XXVI_1])
    · exact cross_mem rv10XXVI_0 rv10XXVI_1 (!₂[0, 0, 1] : Space) 0 2 19 0 11 11 (2/3) (1/3) 0 (1/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXVI_0, rv10XXVI_1])
    · exact cross_mem rv10XXVI_0 rv10XXVI_1 (!₂[0, 0, 1] : Space) 0 3 1 2 2 2 1 0 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXVI_0, rv10XXVI_1])
    · exact cross_mem rv10XXVI_0 rv10XXVI_1 (!₂[0, 0, 1] : Space) 0 3 5 2 2 2 1 0 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXVI_0, rv10XXVI_1])
    · exact cross_mem rv10XXVI_0 rv10XXVI_1 (!₂[0, 0, 1] : Space) 0 3 9 2 2 2 1 0 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXVI_0, rv10XXVI_1])
    · exact cross_mem rv10XXVI_0 rv10XXVI_1 (!₂[0, 0, 1] : Space) 0 3 13 2 2 2 1 0 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXVI_0, rv10XXVI_1])
    · exact cross_mem rv10XXVI_0 rv10XXVI_1 (!₂[0, 0, 1] : Space) 0 3 16 2 2 2 1 0 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXVI_0, rv10XXVI_1])
    · exact cross_mem rv10XXVI_0 rv10XXVI_1 (!₂[0, 0, 1] : Space) 0 3 17 2 2 2 1 0 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXVI_0, rv10XXVI_1])
    · exact cross_mem rv10XXVI_0 rv10XXVI_1 (!₂[0, 0, 1] : Space) 0 3 18 2 2 2 1 0 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXVI_0, rv10XXVI_1])
    · exact cross_mem rv10XXVI_0 rv10XXVI_1 (!₂[0, 0, 1] : Space) 0 3 19 2 2 2 1 0 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXVI_0, rv10XXVI_1])
    · exact cross_mem rv10XXVI_0 rv10XXVI_1 (!₂[0, 0, 1] : Space) 0 4 1 3 3 3 1 0 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXVI_0, rv10XXVI_1])
    · exact cross_mem rv10XXVI_0 rv10XXVI_1 (!₂[0, 0, 1] : Space) 0 4 5 3 3 3 1 0 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXVI_0, rv10XXVI_1])
    · exact cross_mem rv10XXVI_0 rv10XXVI_1 (!₂[0, 0, 1] : Space) 0 4 9 3 3 3 1 0 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXVI_0, rv10XXVI_1])
    · exact cross_mem rv10XXVI_0 rv10XXVI_1 (!₂[0, 0, 1] : Space) 0 4 13 3 3 3 1 0 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXVI_0, rv10XXVI_1])
    · exact cross_mem rv10XXVI_0 rv10XXVI_1 (!₂[0, 0, 1] : Space) 0 4 16 3 3 3 1 0 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXVI_0, rv10XXVI_1])
    · exact cross_mem rv10XXVI_0 rv10XXVI_1 (!₂[0, 0, 1] : Space) 0 4 17 3 3 3 1 0 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXVI_0, rv10XXVI_1])
    · exact cross_mem rv10XXVI_0 rv10XXVI_1 (!₂[0, 0, 1] : Space) 0 4 18 3 3 3 1 0 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXVI_0, rv10XXVI_1])
    · exact cross_mem rv10XXVI_0 rv10XXVI_1 (!₂[0, 0, 1] : Space) 0 4 19 3 3 3 1 0 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXVI_0, rv10XXVI_1])
    · exact cross_mem rv10XXVI_0 rv10XXVI_1 (!₂[0, 0, 1] : Space) 0 6 1 0 5 5 (1/2) (1/2) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXVI_0, rv10XXVI_1])
    · exact cross_mem rv10XXVI_0 rv10XXVI_1 (!₂[0, 0, 1] : Space) 0 6 5 3 5 5 (1/2) (1/2) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXVI_0, rv10XXVI_1])
    · exact cross_mem rv10XXVI_0 rv10XXVI_1 (!₂[0, 0, 1] : Space) 0 6 9 0 3 3 (1/4) (3/4) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXVI_0, rv10XXVI_1])
    · exact cross_mem rv10XXVI_0 rv10XXVI_1 (!₂[0, 0, 1] : Space) 0 6 13 2 5 5 (1/4) (3/4) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXVI_0, rv10XXVI_1])
    · exact cross_mem rv10XXVI_0 rv10XXVI_1 (!₂[0, 0, 1] : Space) 0 6 16 3 9 9 (2/3) (1/3) 0 (1/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXVI_0, rv10XXVI_1])
    · exact cross_mem rv10XXVI_0 rv10XXVI_1 (!₂[0, 0, 1] : Space) 0 6 17 3 9 9 (7/9) (2/9) 0 (1/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXVI_0, rv10XXVI_1])
    · exact cross_mem rv10XXVI_0 rv10XXVI_1 (!₂[0, 0, 1] : Space) 0 6 18 5 6 6 (7/9) (2/9) 0 (1/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXVI_0, rv10XXVI_1])
    · exact cross_mem rv10XXVI_0 rv10XXVI_1 (!₂[0, 0, 1] : Space) 0 6 19 3 11 11 (2/3) (1/3) 0 (1/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXVI_0, rv10XXVI_1])
    · exact cross_mem rv10XXVI_0 rv10XXVI_1 (!₂[0, 0, 1] : Space) 0 7 1 5 5 5 1 0 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXVI_0, rv10XXVI_1])
    · exact cross_mem rv10XXVI_0 rv10XXVI_1 (!₂[0, 0, 1] : Space) 0 7 5 5 5 5 1 0 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXVI_0, rv10XXVI_1])
    · exact cross_mem rv10XXVI_0 rv10XXVI_1 (!₂[0, 0, 1] : Space) 0 7 9 5 5 5 1 0 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXVI_0, rv10XXVI_1])
    · exact cross_mem rv10XXVI_0 rv10XXVI_1 (!₂[0, 0, 1] : Space) 0 7 13 5 5 5 1 0 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXVI_0, rv10XXVI_1])
    · exact cross_mem rv10XXVI_0 rv10XXVI_1 (!₂[0, 0, 1] : Space) 0 7 16 5 5 5 1 0 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXVI_0, rv10XXVI_1])
    · exact cross_mem rv10XXVI_0 rv10XXVI_1 (!₂[0, 0, 1] : Space) 0 7 17 5 5 5 1 0 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXVI_0, rv10XXVI_1])
    · exact cross_mem rv10XXVI_0 rv10XXVI_1 (!₂[0, 0, 1] : Space) 0 7 18 5 5 5 1 0 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXVI_0, rv10XXVI_1])
    · exact cross_mem rv10XXVI_0 rv10XXVI_1 (!₂[0, 0, 1] : Space) 0 7 19 5 5 5 1 0 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXVI_0, rv10XXVI_1])
    · exact cross_mem rv10XXVI_0 rv10XXVI_1 (!₂[0, 0, 1] : Space) 0 8 1 6 6 6 1 0 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXVI_0, rv10XXVI_1])
    · exact cross_mem rv10XXVI_0 rv10XXVI_1 (!₂[0, 0, 1] : Space) 0 8 5 6 6 6 1 0 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXVI_0, rv10XXVI_1])
    · exact cross_mem rv10XXVI_0 rv10XXVI_1 (!₂[0, 0, 1] : Space) 0 8 9 6 6 6 1 0 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXVI_0, rv10XXVI_1])
    · exact cross_mem rv10XXVI_0 rv10XXVI_1 (!₂[0, 0, 1] : Space) 0 8 13 6 6 6 1 0 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXVI_0, rv10XXVI_1])
    · exact cross_mem rv10XXVI_0 rv10XXVI_1 (!₂[0, 0, 1] : Space) 0 8 16 6 6 6 1 0 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXVI_0, rv10XXVI_1])
    · exact cross_mem rv10XXVI_0 rv10XXVI_1 (!₂[0, 0, 1] : Space) 0 8 17 6 6 6 1 0 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXVI_0, rv10XXVI_1])
    · exact cross_mem rv10XXVI_0 rv10XXVI_1 (!₂[0, 0, 1] : Space) 0 8 18 6 6 6 1 0 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXVI_0, rv10XXVI_1])
    · exact cross_mem rv10XXVI_0 rv10XXVI_1 (!₂[0, 0, 1] : Space) 0 8 19 6 6 6 1 0 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXVI_0, rv10XXVI_1])
    · exact cross_mem rv10XXVI_0 rv10XXVI_1 (!₂[0, 0, 1] : Space) 0 10 1 0 3 3 (3/4) (1/4) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXVI_0, rv10XXVI_1])
    · exact cross_mem rv10XXVI_0 rv10XXVI_1 (!₂[0, 0, 1] : Space) 0 10 5 0 3 3 (1/4) (3/4) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXVI_0, rv10XXVI_1])
    · exact cross_mem rv10XXVI_0 rv10XXVI_1 (!₂[0, 0, 1] : Space) 0 10 9 6 8 8 (1/2) (1/2) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXVI_0, rv10XXVI_1])
    · exact cross_mem rv10XXVI_0 rv10XXVI_1 (!₂[0, 0, 1] : Space) 0 10 13 0 5 5 (1/2) (1/2) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXVI_0, rv10XXVI_1])
    · exact cross_mem rv10XXVI_0 rv10XXVI_1 (!₂[0, 0, 1] : Space) 0 10 16 5 6 6 (2/9) (7/9) 0 (1/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXVI_0, rv10XXVI_1])
    · exact cross_mem rv10XXVI_0 rv10XXVI_1 (!₂[0, 0, 1] : Space) 0 10 17 0 8 8 (1/3) (2/3) 0 (1/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXVI_0, rv10XXVI_1])
    · exact cross_mem rv10XXVI_0 rv10XXVI_1 (!₂[0, 0, 1] : Space) 0 10 18 0 3 3 (1/2) (1/2) 0 (1/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXVI_0, rv10XXVI_1])
    · exact cross_mem rv10XXVI_0 rv10XXVI_1 (!₂[0, 0, 1] : Space) 0 10 19 2 8 8 (2/9) (7/9) 0 (1/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXVI_0, rv10XXVI_1])
    · exact cross_mem rv10XXVI_0 rv10XXVI_1 (!₂[0, 0, 1] : Space) 0 11 1 8 8 8 1 0 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXVI_0, rv10XXVI_1])
    · exact cross_mem rv10XXVI_0 rv10XXVI_1 (!₂[0, 0, 1] : Space) 0 11 5 8 8 8 1 0 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXVI_0, rv10XXVI_1])
    · exact cross_mem rv10XXVI_0 rv10XXVI_1 (!₂[0, 0, 1] : Space) 0 11 9 8 8 8 1 0 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXVI_0, rv10XXVI_1])
    · exact cross_mem rv10XXVI_0 rv10XXVI_1 (!₂[0, 0, 1] : Space) 0 11 13 8 8 8 1 0 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXVI_0, rv10XXVI_1])
    · exact cross_mem rv10XXVI_0 rv10XXVI_1 (!₂[0, 0, 1] : Space) 0 11 16 8 8 8 1 0 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXVI_0, rv10XXVI_1])
    · exact cross_mem rv10XXVI_0 rv10XXVI_1 (!₂[0, 0, 1] : Space) 0 11 17 8 8 8 1 0 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXVI_0, rv10XXVI_1])
    · exact cross_mem rv10XXVI_0 rv10XXVI_1 (!₂[0, 0, 1] : Space) 0 11 18 8 8 8 1 0 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXVI_0, rv10XXVI_1])
    · exact cross_mem rv10XXVI_0 rv10XXVI_1 (!₂[0, 0, 1] : Space) 0 11 19 8 8 8 1 0 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXVI_0, rv10XXVI_1])
    · exact cross_mem rv10XXVI_0 rv10XXVI_1 (!₂[0, 0, 1] : Space) 0 12 1 9 9 9 1 0 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXVI_0, rv10XXVI_1])
    · exact cross_mem rv10XXVI_0 rv10XXVI_1 (!₂[0, 0, 1] : Space) 0 12 5 9 9 9 1 0 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXVI_0, rv10XXVI_1])
    · exact cross_mem rv10XXVI_0 rv10XXVI_1 (!₂[0, 0, 1] : Space) 0 12 9 9 9 9 1 0 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXVI_0, rv10XXVI_1])
    · exact cross_mem rv10XXVI_0 rv10XXVI_1 (!₂[0, 0, 1] : Space) 0 12 13 9 9 9 1 0 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXVI_0, rv10XXVI_1])
    · exact cross_mem rv10XXVI_0 rv10XXVI_1 (!₂[0, 0, 1] : Space) 0 12 16 9 9 9 1 0 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXVI_0, rv10XXVI_1])
    · exact cross_mem rv10XXVI_0 rv10XXVI_1 (!₂[0, 0, 1] : Space) 0 12 17 9 9 9 1 0 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXVI_0, rv10XXVI_1])
    · exact cross_mem rv10XXVI_0 rv10XXVI_1 (!₂[0, 0, 1] : Space) 0 12 18 9 9 9 1 0 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXVI_0, rv10XXVI_1])
    · exact cross_mem rv10XXVI_0 rv10XXVI_1 (!₂[0, 0, 1] : Space) 0 12 19 9 9 9 1 0 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXVI_0, rv10XXVI_1])
    · exact cross_mem rv10XXVI_0 rv10XXVI_1 (!₂[0, 0, 1] : Space) 0 14 1 2 5 5 (3/4) (1/4) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXVI_0, rv10XXVI_1])
    · exact cross_mem rv10XXVI_0 rv10XXVI_1 (!₂[0, 0, 1] : Space) 0 14 5 2 5 5 (1/4) (3/4) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXVI_0, rv10XXVI_1])
    · exact cross_mem rv10XXVI_0 rv10XXVI_1 (!₂[0, 0, 1] : Space) 0 14 9 0 5 5 (1/2) (1/2) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXVI_0, rv10XXVI_1])
    · exact cross_mem rv10XXVI_0 rv10XXVI_1 (!₂[0, 0, 1] : Space) 0 14 13 9 11 11 (1/2) (1/2) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXVI_0, rv10XXVI_1])
    · exact cross_mem rv10XXVI_0 rv10XXVI_1 (!₂[0, 0, 1] : Space) 0 14 16 3 9 9 (2/9) (7/9) 0 (1/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXVI_0, rv10XXVI_1])
    · exact cross_mem rv10XXVI_0 rv10XXVI_1 (!₂[0, 0, 1] : Space) 0 14 17 0 11 11 (1/3) (2/3) 0 (1/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXVI_0, rv10XXVI_1])
    · exact cross_mem rv10XXVI_0 rv10XXVI_1 (!₂[0, 0, 1] : Space) 0 14 18 2 11 11 (1/3) (2/3) 0 (1/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXVI_0, rv10XXVI_1])
    · exact cross_mem rv10XXVI_0 rv10XXVI_1 (!₂[0, 0, 1] : Space) 0 14 19 0 11 11 (2/9) (7/9) 0 (1/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXVI_0, rv10XXVI_1])
    · exact cross_mem rv10XXVI_0 rv10XXVI_1 (!₂[0, 0, 1] : Space) 0 15 1 11 11 11 1 0 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXVI_0, rv10XXVI_1])
    · exact cross_mem rv10XXVI_0 rv10XXVI_1 (!₂[0, 0, 1] : Space) 0 15 5 11 11 11 1 0 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXVI_0, rv10XXVI_1])
    · exact cross_mem rv10XXVI_0 rv10XXVI_1 (!₂[0, 0, 1] : Space) 0 15 9 11 11 11 1 0 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXVI_0, rv10XXVI_1])
    · exact cross_mem rv10XXVI_0 rv10XXVI_1 (!₂[0, 0, 1] : Space) 0 15 13 11 11 11 1 0 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXVI_0, rv10XXVI_1])
    · exact cross_mem rv10XXVI_0 rv10XXVI_1 (!₂[0, 0, 1] : Space) 0 15 16 11 11 11 1 0 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXVI_0, rv10XXVI_1])
    · exact cross_mem rv10XXVI_0 rv10XXVI_1 (!₂[0, 0, 1] : Space) 0 15 17 11 11 11 1 0 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXVI_0, rv10XXVI_1])
    · exact cross_mem rv10XXVI_0 rv10XXVI_1 (!₂[0, 0, 1] : Space) 0 15 18 11 11 11 1 0 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXVI_0, rv10XXVI_1])
    · exact cross_mem rv10XXVI_0 rv10XXVI_1 (!₂[0, 0, 1] : Space) 0 15 19 11 11 11 1 0 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXVI_0, rv10XXVI_1])
    · exact cross_mem rv10XXVI_0 rv10XXVI_1 (!₂[0, 0, 1] : Space) 0 20 1 0 9 9 (2/3) (1/3) 0 (2/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXVI_0, rv10XXVI_1])
    · exact cross_mem rv10XXVI_0 rv10XXVI_1 (!₂[0, 0, 1] : Space) 0 20 5 3 9 9 (2/3) (1/3) 0 (2/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXVI_0, rv10XXVI_1])
    · exact cross_mem rv10XXVI_0 rv10XXVI_1 (!₂[0, 0, 1] : Space) 0 20 9 5 6 6 (2/9) (7/9) 0 (2/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXVI_0, rv10XXVI_1])
    · exact cross_mem rv10XXVI_0 rv10XXVI_1 (!₂[0, 0, 1] : Space) 0 20 13 3 9 9 (2/9) (7/9) 0 (2/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXVI_0, rv10XXVI_1])
    · exact cross_mem rv10XXVI_0 rv10XXVI_1 (!₂[0, 0, 1] : Space) 0 20 16 0 11 11 (2/3) (1/3) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXVI_0, rv10XXVI_1])
    · exact cross_mem rv10XXVI_0 rv10XXVI_1 (!₂[0, 0, 1] : Space) 0 20 17 2 8 8 (1/2) (1/2) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXVI_0, rv10XXVI_1])
    · exact cross_mem rv10XXVI_0 rv10XXVI_1 (!₂[0, 0, 1] : Space) 0 20 18 0 11 11 (1/2) (1/2) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXVI_0, rv10XXVI_1])
    · exact cross_mem rv10XXVI_0 rv10XXVI_1 (!₂[0, 0, 1] : Space) 0 20 19 0 5 5 (1/2) (1/2) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXVI_0, rv10XXVI_1])
    · exact cross_mem rv10XXVI_0 rv10XXVI_1 (!₂[0, 0, 1] : Space) 0 21 1 0 11 11 (7/9) (2/9) 0 (2/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXVI_0, rv10XXVI_1])
    · exact cross_mem rv10XXVI_0 rv10XXVI_1 (!₂[0, 0, 1] : Space) 0 21 5 3 9 9 (7/9) (2/9) 0 (2/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXVI_0, rv10XXVI_1])
    · exact cross_mem rv10XXVI_0 rv10XXVI_1 (!₂[0, 0, 1] : Space) 0 21 9 0 8 8 (1/3) (2/3) 0 (2/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXVI_0, rv10XXVI_1])
    · exact cross_mem rv10XXVI_0 rv10XXVI_1 (!₂[0, 0, 1] : Space) 0 21 13 0 11 11 (1/3) (2/3) 0 (2/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXVI_0, rv10XXVI_1])
    · exact cross_mem rv10XXVI_0 rv10XXVI_1 (!₂[0, 0, 1] : Space) 0 21 16 2 8 8 (1/2) (1/2) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXVI_0, rv10XXVI_1])
    · exact cross_mem rv10XXVI_0 rv10XXVI_1 (!₂[0, 0, 1] : Space) 0 21 17 0 3 3 (1/2) (1/2) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXVI_0, rv10XXVI_1])
    · exact cross_mem rv10XXVI_0 rv10XXVI_1 (!₂[0, 0, 1] : Space) 0 21 18 0 5 5 (1/2) (1/2) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXVI_0, rv10XXVI_1])
    · exact cross_mem rv10XXVI_0 rv10XXVI_1 (!₂[0, 0, 1] : Space) 0 21 19 5 6 6 (1/2) (1/2) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXVI_0, rv10XXVI_1])
    · exact cross_mem rv10XXVI_0 rv10XXVI_1 (!₂[0, 0, 1] : Space) 0 22 1 2 8 8 (7/9) (2/9) 0 (2/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXVI_0, rv10XXVI_1])
    · exact cross_mem rv10XXVI_0 rv10XXVI_1 (!₂[0, 0, 1] : Space) 0 22 5 5 6 6 (7/9) (2/9) 0 (2/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXVI_0, rv10XXVI_1])
    · exact cross_mem rv10XXVI_0 rv10XXVI_1 (!₂[0, 0, 1] : Space) 0 22 9 0 3 3 (1/2) (1/2) 0 (2/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXVI_0, rv10XXVI_1])
    · exact cross_mem rv10XXVI_0 rv10XXVI_1 (!₂[0, 0, 1] : Space) 0 22 13 2 11 11 (1/3) (2/3) 0 (2/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXVI_0, rv10XXVI_1])
    · exact cross_mem rv10XXVI_0 rv10XXVI_1 (!₂[0, 0, 1] : Space) 0 22 16 0 11 11 (1/2) (1/2) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXVI_0, rv10XXVI_1])
    · exact cross_mem rv10XXVI_0 rv10XXVI_1 (!₂[0, 0, 1] : Space) 0 22 17 0 5 5 (1/2) (1/2) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXVI_0, rv10XXVI_1])
    · exact cross_mem rv10XXVI_0 rv10XXVI_1 (!₂[0, 0, 1] : Space) 0 22 18 0 11 11 (1/3) (2/3) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXVI_0, rv10XXVI_1])
    · exact cross_mem rv10XXVI_0 rv10XXVI_1 (!₂[0, 0, 1] : Space) 0 22 19 3 9 9 (1/2) (1/2) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXVI_0, rv10XXVI_1])
    · exact cross_mem rv10XXVI_0 rv10XXVI_1 (!₂[0, 0, 1] : Space) 0 23 1 0 11 11 (2/3) (1/3) 0 (2/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXVI_0, rv10XXVI_1])
    · exact cross_mem rv10XXVI_0 rv10XXVI_1 (!₂[0, 0, 1] : Space) 0 23 5 3 11 11 (2/3) (1/3) 0 (2/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXVI_0, rv10XXVI_1])
    · exact cross_mem rv10XXVI_0 rv10XXVI_1 (!₂[0, 0, 1] : Space) 0 23 9 2 8 8 (2/9) (7/9) 0 (2/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXVI_0, rv10XXVI_1])
    · exact cross_mem rv10XXVI_0 rv10XXVI_1 (!₂[0, 0, 1] : Space) 0 23 13 0 11 11 (2/9) (7/9) 0 (2/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXVI_0, rv10XXVI_1])
    · exact cross_mem rv10XXVI_0 rv10XXVI_1 (!₂[0, 0, 1] : Space) 0 23 16 0 5 5 (1/2) (1/2) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXVI_0, rv10XXVI_1])
    · exact cross_mem rv10XXVI_0 rv10XXVI_1 (!₂[0, 0, 1] : Space) 0 23 17 5 6 6 (1/2) (1/2) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXVI_0, rv10XXVI_1])
    · exact cross_mem rv10XXVI_0 rv10XXVI_1 (!₂[0, 0, 1] : Space) 0 23 18 3 9 9 (1/2) (1/2) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXVI_0, rv10XXVI_1])
    · exact cross_mem rv10XXVI_0 rv10XXVI_1 (!₂[0, 0, 1] : Space) 0 23 19 3 9 9 (2/3) (1/3) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXVI_0, rv10XXVI_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXVI_0, rv10XXVI_1])

/-- 10-XXVI: the piece is the hull of its 16 corners -/
theorem area3_10XXVI_hull : truncOct ∩ {z | inner ℝ (!₂[0, 0, 1] : Space) z ≤ 0} = convexHull ℝ (Set.range rv10XXVI_1) := by
  rw [rp10XXVI, rs10XXVI_1]

set_option maxHeartbeats 8000000 in
/-- **Goldberg's row of 10-XXVI**: 16 corners, 10 faces, 24 edges, formula 104014-(16) -/
theorem area3_10XXVI_row :
    Octahedra.FaceData (truncOct ∩ {z | inner ℝ (!₂[0, 0, 1] : Space) z ≤ 0}) 16 10 24 [(8, 1), (7, 0), (6, 4), (5, 0), (4, 1), (3, 4)] [(3, 16)] := by
  refine faceData_of_slack ![!₂[2, 1, 0], !₂[2, 0, (-1)], !₂[2, (-1), 0], !₂[(-2), 1, 0], !₂[(-2), 0, (-1)], !₂[(-2), (-1), 0], !₂[1, 2, 0], !₂[0, 2, (-1)], !₂[(-1), 2, 0], !₂[1, (-2), 0], !₂[0, (-2), (-1)], !₂[(-1), (-2), 0], !₂[1, 0, (-2)], !₂[0, 1, (-2)], !₂[0, (-1), (-2)], !₂[(-1), 0, (-2)]]
    ![(!₂[(-1), (-1), (-1)], 3), (!₂[(-1), 0, 0], 2), (!₂[(-1), 1, (-1)], 3), (!₂[0, (-1), 0], 2), (!₂[0, 0, (-1)], 2), (!₂[0, 0, 1], 0), (!₂[0, 1, 0], 2), (!₂[1, (-1), (-1)], 3), (!₂[1, 0, 0], 2), (!₂[1, 1, (-1)], 3)]
    ![![false, false, false, false, false, true, false, false, true, true], ![false, false, false, false, false, false, false, true, true, true], ![false, false, false, false, false, true, false, true, true, false], ![false, true, true, false, false, true, false, false, false, false], ![true, true, true, false, false, false, false, false, false, false], ![true, true, false, false, false, true, false, false, false, false], ![false, false, false, false, false, true, true, false, false, true], ![false, false, true, false, false, false, true, false, false, true], ![false, false, true, false, false, true, true, false, false, false], ![false, false, false, true, false, true, false, true, false, false], ![true, false, false, true, false, false, false, true, false, false], ![true, false, false, true, false, true, false, false, false, false], ![false, false, false, false, true, false, false, true, false, true], ![false, false, true, false, true, false, false, false, false, true], ![true, false, false, false, true, false, false, true, false, false], ![true, false, true, false, true, false, false, false, false, false]]
    ![![6, 4, 4, 3, 2, 0, 1, 2, 0, 0], ![4, 4, 4, 2, 1, 1, 2, 0, 0, 0], ![4, 4, 6, 1, 2, 0, 3, 0, 0, 2], ![2, 0, 0, 3, 2, 0, 1, 6, 4, 4], ![0, 0, 0, 2, 1, 1, 2, 4, 4, 4], ![0, 0, 2, 1, 2, 0, 3, 4, 4, 6], ![6, 3, 2, 4, 2, 0, 0, 4, 1, 0], ![4, 2, 0, 4, 1, 1, 0, 4, 2, 0], ![4, 1, 0, 4, 2, 0, 0, 6, 3, 2], ![2, 3, 6, 0, 2, 0, 4, 0, 1, 4], ![0, 2, 4, 0, 1, 1, 4, 0, 2, 4], ![0, 1, 4, 0, 2, 0, 4, 2, 3, 6], ![2, 3, 2, 2, 0, 2, 2, 0, 1, 0], ![2, 2, 0, 3, 0, 2, 1, 2, 2, 0], ![0, 2, 2, 1, 0, 2, 3, 0, 2, 2], ![0, 1, 0, 2, 0, 2, 2, 2, 3, 2]]
    ![(4, 5, 10, 1, 2), (3, 4, 5, 2, 5), (3, 4, 7, 1, 5), (9, 10, 11, 7, 5), (12, 13, 14, 9, 7), (0, 2, 3, 8, 9), (6, 7, 8, 9, 5), (1, 2, 9, 8, 9), (0, 1, 2, 9, 5), (0, 1, 6, 8, 5)] (area3_10XXVI_hull.trans rfl) ?_ (by decide) (by decide) (by decide) (by decide)
  intro i j
  fin_cases i <;> fin_cases j
  · show inner ℝ (!₂[(-1), (-1), (-1)] : Space) (!₂[2, 1, 0] : Space) + 6 = 3 ∧ (0:ℝ) < 6
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 0, 0] : Space) (!₂[2, 1, 0] : Space) + 4 = 2 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, (-1)] : Space) (!₂[2, 1, 0] : Space) + 4 = 3 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-1), 0] : Space) (!₂[2, 1, 0] : Space) + 3 = 2 ∧ (0:ℝ) < 3
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 0, (-1)] : Space) (!₂[2, 1, 0] : Space) + 2 = 2 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 0, 1] : Space) (!₂[2, 1, 0] : Space) + 0 = 0 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[0, 1, 0] : Space) (!₂[2, 1, 0] : Space) + 1 = 2 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), (-1)] : Space) (!₂[2, 1, 0] : Space) + 2 = 3 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 0, 0] : Space) (!₂[2, 1, 0] : Space) + 0 = 2 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, 1, (-1)] : Space) (!₂[2, 1, 0] : Space) + 0 = 3 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), (-1), (-1)] : Space) (!₂[2, 0, (-1)] : Space) + 4 = 3 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 0, 0] : Space) (!₂[2, 0, (-1)] : Space) + 4 = 2 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, (-1)] : Space) (!₂[2, 0, (-1)] : Space) + 4 = 3 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-1), 0] : Space) (!₂[2, 0, (-1)] : Space) + 2 = 2 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 0, (-1)] : Space) (!₂[2, 0, (-1)] : Space) + 1 = 2 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 0, 1] : Space) (!₂[2, 0, (-1)] : Space) + 1 = 0 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 1, 0] : Space) (!₂[2, 0, (-1)] : Space) + 2 = 2 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), (-1)] : Space) (!₂[2, 0, (-1)] : Space) + 0 = 3 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, 0, 0] : Space) (!₂[2, 0, (-1)] : Space) + 0 = 2 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, 1, (-1)] : Space) (!₂[2, 0, (-1)] : Space) + 0 = 3 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), (-1), (-1)] : Space) (!₂[2, (-1), 0] : Space) + 4 = 3 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 0, 0] : Space) (!₂[2, (-1), 0] : Space) + 4 = 2 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, (-1)] : Space) (!₂[2, (-1), 0] : Space) + 6 = 3 ∧ (0:ℝ) < 6
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-1), 0] : Space) (!₂[2, (-1), 0] : Space) + 1 = 2 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 0, (-1)] : Space) (!₂[2, (-1), 0] : Space) + 2 = 2 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 0, 1] : Space) (!₂[2, (-1), 0] : Space) + 0 = 0 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[0, 1, 0] : Space) (!₂[2, (-1), 0] : Space) + 3 = 2 ∧ (0:ℝ) < 3
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), (-1)] : Space) (!₂[2, (-1), 0] : Space) + 0 = 3 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, 0, 0] : Space) (!₂[2, (-1), 0] : Space) + 0 = 2 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, 1, (-1)] : Space) (!₂[2, (-1), 0] : Space) + 2 = 3 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-1), (-1)] : Space) (!₂[(-2), 1, 0] : Space) + 2 = 3 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 0, 0] : Space) (!₂[(-2), 1, 0] : Space) + 0 = 2 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), 1, (-1)] : Space) (!₂[(-2), 1, 0] : Space) + 0 = 3 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[0, (-1), 0] : Space) (!₂[(-2), 1, 0] : Space) + 3 = 2 ∧ (0:ℝ) < 3
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 0, (-1)] : Space) (!₂[(-2), 1, 0] : Space) + 2 = 2 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 0, 1] : Space) (!₂[(-2), 1, 0] : Space) + 0 = 0 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[0, 1, 0] : Space) (!₂[(-2), 1, 0] : Space) + 1 = 2 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), (-1)] : Space) (!₂[(-2), 1, 0] : Space) + 6 = 3 ∧ (0:ℝ) < 6
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 0, 0] : Space) (!₂[(-2), 1, 0] : Space) + 4 = 2 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 1, (-1)] : Space) (!₂[(-2), 1, 0] : Space) + 4 = 3 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-1), (-1)] : Space) (!₂[(-2), 0, (-1)] : Space) + 0 = 3 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), 0, 0] : Space) (!₂[(-2), 0, (-1)] : Space) + 0 = 2 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), 1, (-1)] : Space) (!₂[(-2), 0, (-1)] : Space) + 0 = 3 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[0, (-1), 0] : Space) (!₂[(-2), 0, (-1)] : Space) + 2 = 2 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 0, (-1)] : Space) (!₂[(-2), 0, (-1)] : Space) + 1 = 2 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 0, 1] : Space) (!₂[(-2), 0, (-1)] : Space) + 1 = 0 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 1, 0] : Space) (!₂[(-2), 0, (-1)] : Space) + 2 = 2 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), (-1)] : Space) (!₂[(-2), 0, (-1)] : Space) + 4 = 3 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 0, 0] : Space) (!₂[(-2), 0, (-1)] : Space) + 4 = 2 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 1, (-1)] : Space) (!₂[(-2), 0, (-1)] : Space) + 4 = 3 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-1), (-1)] : Space) (!₂[(-2), (-1), 0] : Space) + 0 = 3 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), 0, 0] : Space) (!₂[(-2), (-1), 0] : Space) + 0 = 2 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), 1, (-1)] : Space) (!₂[(-2), (-1), 0] : Space) + 2 = 3 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-1), 0] : Space) (!₂[(-2), (-1), 0] : Space) + 1 = 2 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 0, (-1)] : Space) (!₂[(-2), (-1), 0] : Space) + 2 = 2 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 0, 1] : Space) (!₂[(-2), (-1), 0] : Space) + 0 = 0 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[0, 1, 0] : Space) (!₂[(-2), (-1), 0] : Space) + 3 = 2 ∧ (0:ℝ) < 3
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), (-1)] : Space) (!₂[(-2), (-1), 0] : Space) + 4 = 3 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 0, 0] : Space) (!₂[(-2), (-1), 0] : Space) + 4 = 2 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 1, (-1)] : Space) (!₂[(-2), (-1), 0] : Space) + 6 = 3 ∧ (0:ℝ) < 6
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-1), (-1)] : Space) (!₂[1, 2, 0] : Space) + 6 = 3 ∧ (0:ℝ) < 6
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 0, 0] : Space) (!₂[1, 2, 0] : Space) + 3 = 2 ∧ (0:ℝ) < 3
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, (-1)] : Space) (!₂[1, 2, 0] : Space) + 2 = 3 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-1), 0] : Space) (!₂[1, 2, 0] : Space) + 4 = 2 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 0, (-1)] : Space) (!₂[1, 2, 0] : Space) + 2 = 2 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 0, 1] : Space) (!₂[1, 2, 0] : Space) + 0 = 0 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[0, 1, 0] : Space) (!₂[1, 2, 0] : Space) + 0 = 2 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, (-1), (-1)] : Space) (!₂[1, 2, 0] : Space) + 4 = 3 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 0, 0] : Space) (!₂[1, 2, 0] : Space) + 1 = 2 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 1, (-1)] : Space) (!₂[1, 2, 0] : Space) + 0 = 3 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), (-1), (-1)] : Space) (!₂[0, 2, (-1)] : Space) + 4 = 3 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 0, 0] : Space) (!₂[0, 2, (-1)] : Space) + 2 = 2 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, (-1)] : Space) (!₂[0, 2, (-1)] : Space) + 0 = 3 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[0, (-1), 0] : Space) (!₂[0, 2, (-1)] : Space) + 4 = 2 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 0, (-1)] : Space) (!₂[0, 2, (-1)] : Space) + 1 = 2 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 0, 1] : Space) (!₂[0, 2, (-1)] : Space) + 1 = 0 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 1, 0] : Space) (!₂[0, 2, (-1)] : Space) + 0 = 2 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, (-1), (-1)] : Space) (!₂[0, 2, (-1)] : Space) + 4 = 3 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 0, 0] : Space) (!₂[0, 2, (-1)] : Space) + 2 = 2 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 1, (-1)] : Space) (!₂[0, 2, (-1)] : Space) + 0 = 3 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), (-1), (-1)] : Space) (!₂[(-1), 2, 0] : Space) + 4 = 3 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 0, 0] : Space) (!₂[(-1), 2, 0] : Space) + 1 = 2 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, (-1)] : Space) (!₂[(-1), 2, 0] : Space) + 0 = 3 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[0, (-1), 0] : Space) (!₂[(-1), 2, 0] : Space) + 4 = 2 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 0, (-1)] : Space) (!₂[(-1), 2, 0] : Space) + 2 = 2 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 0, 1] : Space) (!₂[(-1), 2, 0] : Space) + 0 = 0 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[0, 1, 0] : Space) (!₂[(-1), 2, 0] : Space) + 0 = 2 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, (-1), (-1)] : Space) (!₂[(-1), 2, 0] : Space) + 6 = 3 ∧ (0:ℝ) < 6
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 0, 0] : Space) (!₂[(-1), 2, 0] : Space) + 3 = 2 ∧ (0:ℝ) < 3
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 1, (-1)] : Space) (!₂[(-1), 2, 0] : Space) + 2 = 3 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-1), (-1)] : Space) (!₂[1, (-2), 0] : Space) + 2 = 3 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 0, 0] : Space) (!₂[1, (-2), 0] : Space) + 3 = 2 ∧ (0:ℝ) < 3
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, (-1)] : Space) (!₂[1, (-2), 0] : Space) + 6 = 3 ∧ (0:ℝ) < 6
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-1), 0] : Space) (!₂[1, (-2), 0] : Space) + 0 = 2 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[0, 0, (-1)] : Space) (!₂[1, (-2), 0] : Space) + 2 = 2 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 0, 1] : Space) (!₂[1, (-2), 0] : Space) + 0 = 0 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[0, 1, 0] : Space) (!₂[1, (-2), 0] : Space) + 4 = 2 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), (-1)] : Space) (!₂[1, (-2), 0] : Space) + 0 = 3 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, 0, 0] : Space) (!₂[1, (-2), 0] : Space) + 1 = 2 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 1, (-1)] : Space) (!₂[1, (-2), 0] : Space) + 4 = 3 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-1), (-1)] : Space) (!₂[0, (-2), (-1)] : Space) + 0 = 3 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), 0, 0] : Space) (!₂[0, (-2), (-1)] : Space) + 2 = 2 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, (-1)] : Space) (!₂[0, (-2), (-1)] : Space) + 4 = 3 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-1), 0] : Space) (!₂[0, (-2), (-1)] : Space) + 0 = 2 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[0, 0, (-1)] : Space) (!₂[0, (-2), (-1)] : Space) + 1 = 2 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 0, 1] : Space) (!₂[0, (-2), (-1)] : Space) + 1 = 0 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 1, 0] : Space) (!₂[0, (-2), (-1)] : Space) + 4 = 2 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), (-1)] : Space) (!₂[0, (-2), (-1)] : Space) + 0 = 3 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, 0, 0] : Space) (!₂[0, (-2), (-1)] : Space) + 2 = 2 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 1, (-1)] : Space) (!₂[0, (-2), (-1)] : Space) + 4 = 3 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-1), (-1)] : Space) (!₂[(-1), (-2), 0] : Space) + 0 = 3 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), 0, 0] : Space) (!₂[(-1), (-2), 0] : Space) + 1 = 2 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, (-1)] : Space) (!₂[(-1), (-2), 0] : Space) + 4 = 3 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-1), 0] : Space) (!₂[(-1), (-2), 0] : Space) + 0 = 2 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[0, 0, (-1)] : Space) (!₂[(-1), (-2), 0] : Space) + 2 = 2 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 0, 1] : Space) (!₂[(-1), (-2), 0] : Space) + 0 = 0 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[0, 1, 0] : Space) (!₂[(-1), (-2), 0] : Space) + 4 = 2 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), (-1)] : Space) (!₂[(-1), (-2), 0] : Space) + 2 = 3 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 0, 0] : Space) (!₂[(-1), (-2), 0] : Space) + 3 = 2 ∧ (0:ℝ) < 3
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 1, (-1)] : Space) (!₂[(-1), (-2), 0] : Space) + 6 = 3 ∧ (0:ℝ) < 6
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-1), (-1)] : Space) (!₂[1, 0, (-2)] : Space) + 2 = 3 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 0, 0] : Space) (!₂[1, 0, (-2)] : Space) + 3 = 2 ∧ (0:ℝ) < 3
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, (-1)] : Space) (!₂[1, 0, (-2)] : Space) + 2 = 3 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-1), 0] : Space) (!₂[1, 0, (-2)] : Space) + 2 = 2 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 0, (-1)] : Space) (!₂[1, 0, (-2)] : Space) + 0 = 2 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[0, 0, 1] : Space) (!₂[1, 0, (-2)] : Space) + 2 = 0 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 1, 0] : Space) (!₂[1, 0, (-2)] : Space) + 2 = 2 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), (-1)] : Space) (!₂[1, 0, (-2)] : Space) + 0 = 3 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, 0, 0] : Space) (!₂[1, 0, (-2)] : Space) + 1 = 2 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 1, (-1)] : Space) (!₂[1, 0, (-2)] : Space) + 0 = 3 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), (-1), (-1)] : Space) (!₂[0, 1, (-2)] : Space) + 2 = 3 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 0, 0] : Space) (!₂[0, 1, (-2)] : Space) + 2 = 2 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, (-1)] : Space) (!₂[0, 1, (-2)] : Space) + 0 = 3 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[0, (-1), 0] : Space) (!₂[0, 1, (-2)] : Space) + 3 = 2 ∧ (0:ℝ) < 3
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 0, (-1)] : Space) (!₂[0, 1, (-2)] : Space) + 0 = 2 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[0, 0, 1] : Space) (!₂[0, 1, (-2)] : Space) + 2 = 0 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 1, 0] : Space) (!₂[0, 1, (-2)] : Space) + 1 = 2 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), (-1)] : Space) (!₂[0, 1, (-2)] : Space) + 2 = 3 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 0, 0] : Space) (!₂[0, 1, (-2)] : Space) + 2 = 2 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 1, (-1)] : Space) (!₂[0, 1, (-2)] : Space) + 0 = 3 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), (-1), (-1)] : Space) (!₂[0, (-1), (-2)] : Space) + 0 = 3 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), 0, 0] : Space) (!₂[0, (-1), (-2)] : Space) + 2 = 2 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, (-1)] : Space) (!₂[0, (-1), (-2)] : Space) + 2 = 3 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-1), 0] : Space) (!₂[0, (-1), (-2)] : Space) + 1 = 2 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 0, (-1)] : Space) (!₂[0, (-1), (-2)] : Space) + 0 = 2 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[0, 0, 1] : Space) (!₂[0, (-1), (-2)] : Space) + 2 = 0 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 1, 0] : Space) (!₂[0, (-1), (-2)] : Space) + 3 = 2 ∧ (0:ℝ) < 3
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), (-1)] : Space) (!₂[0, (-1), (-2)] : Space) + 0 = 3 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, 0, 0] : Space) (!₂[0, (-1), (-2)] : Space) + 2 = 2 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 1, (-1)] : Space) (!₂[0, (-1), (-2)] : Space) + 2 = 3 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-1), (-1)] : Space) (!₂[(-1), 0, (-2)] : Space) + 0 = 3 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), 0, 0] : Space) (!₂[(-1), 0, (-2)] : Space) + 1 = 2 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, (-1)] : Space) (!₂[(-1), 0, (-2)] : Space) + 0 = 3 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[0, (-1), 0] : Space) (!₂[(-1), 0, (-2)] : Space) + 2 = 2 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 0, (-1)] : Space) (!₂[(-1), 0, (-2)] : Space) + 0 = 2 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[0, 0, 1] : Space) (!₂[(-1), 0, (-2)] : Space) + 2 = 0 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 1, 0] : Space) (!₂[(-1), 0, (-2)] : Space) + 2 = 2 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), (-1)] : Space) (!₂[(-1), 0, (-2)] : Space) + 2 = 3 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 0, 0] : Space) (!₂[(-1), 0, (-2)] : Space) + 3 = 2 ∧ (0:ℝ) < 3
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 1, (-1)] : Space) (!₂[(-1), 0, (-2)] : Space) + 2 = 3 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩

#print axioms area3_10XXVI_row

end GoldbergRevisited
