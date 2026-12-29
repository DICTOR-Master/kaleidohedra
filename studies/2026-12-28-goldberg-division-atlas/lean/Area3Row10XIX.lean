import Area3Instances
import GoldbergRevisited.P4FamCert
/-!
# Area 3 (29 Dec 2026): Goldberg's row of 10-XIX in Lean

Written by `scripts/area3_gen_rows.py` of the atlas study. The third of the truncated octahedron of `area3_10XIX`.
The piece is proved equal to the convex hull of its listed corners (`area3_10XIX_hull`: the parent cut by one plane at a time,
`hull_cut` of the Part IV library), and the row (corners, faces, edges, faces by number of corners, corners by number of
faces) is `Octahedra.FaceData` by `faceData_of_slack` (`area3_10XIX_row`). With Claude (Anthropic).
-/
namespace GoldbergRevisited
open Set

noncomputable def rv10XIX_0 : Fin 24 → Space := ![!₂[2, 1, 0], !₂[2, 0, 1], !₂[2, 0, (-1)], !₂[2, (-1), 0], !₂[(-2), 1, 0], !₂[(-2), 0, 1], !₂[(-2), 0, (-1)], !₂[(-2), (-1), 0], !₂[1, 2, 0], !₂[0, 2, 1], !₂[0, 2, (-1)], !₂[(-1), 2, 0], !₂[1, (-2), 0], !₂[0, (-2), 1], !₂[0, (-2), (-1)], !₂[(-1), (-2), 0], !₂[1, 0, 2], !₂[0, 1, 2], !₂[0, (-1), 2], !₂[(-1), 0, 2], !₂[1, 0, (-2)], !₂[0, 1, (-2)], !₂[0, (-1), (-2)], !₂[(-1), 0, (-2)]]

theorem rp10XIX : truncOct = convexHull ℝ (Set.range rv10XIX_0) := by
  simp only [truncOct, toPts, rv10XIX_0, Matrix.range_cons, Matrix.range_empty, Set.union_empty, Set.singleton_union]

noncomputable def rv10XIX_1 : Fin 18 → Space := ![!₂[2, 1, 0], !₂[2, 0, (-1)], !₂[(-2), 1, 0], !₂[(-2), 0, (-1)], !₂[1, 2, 0], !₂[0, 2, 1], !₂[0, 2, (-1)], !₂[(-1), 2, 0], !₂[1, 0, (-2)], !₂[0, 1, (-2)], !₂[0, (-1), (-2)], !₂[(-1), 0, (-2)], !₂[(-2), (-1/2), (-1/2)], !₂[(-2), (1/2), (1/2)], !₂[0, (-3/2), (-3/2)], !₂[0, (3/2), (3/2)], !₂[2, (-1/2), (-1/2)], !₂[2, (1/2), (1/2)]]

set_option maxHeartbeats 8000000 in
/-- 24 corners cut by `!₂[0, 1, -1] · z ≥ 0`: 18 corners (144 crossing segments) -/
theorem rs10XIX_1 : convexHull ℝ (Set.range rv10XIX_0) ∩ {z | 0 ≤ inner ℝ (!₂[0, 1, -1] : Space) z} = convexHull ℝ (Set.range rv10XIX_1) := by
  refine hull_cut_ge rv10XIX_0 rv10XIX_1 _ (hull_cut rv10XIX_0 rv10XIX_1 (-(!₂[0, 1, -1] : Space)) 0 ![true, false, true, false, true, false, true, false, true, true, true, true, false, false, false, false, false, false, false, false, true, true, true, true] ?_ ?_ ?_ ?_ ?_)
  · intro i; fin_cases i <;> norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]
  · intro i; fin_cases i <;> norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]
  · intro k; fin_cases k
    · exact ⟨mem_hull_two rv10XIX_0 0 0 0 (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XIX_0, rv10XIX_1]), by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv10XIX_0 2 2 0 (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XIX_0, rv10XIX_1]), by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv10XIX_0 4 4 0 (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XIX_0, rv10XIX_1]), by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv10XIX_0 6 6 0 (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XIX_0, rv10XIX_1]), by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv10XIX_0 8 8 0 (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XIX_0, rv10XIX_1]), by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv10XIX_0 9 9 0 (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XIX_0, rv10XIX_1]), by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv10XIX_0 10 10 0 (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XIX_0, rv10XIX_1]), by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv10XIX_0 11 11 0 (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XIX_0, rv10XIX_1]), by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv10XIX_0 20 20 0 (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XIX_0, rv10XIX_1]), by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv10XIX_0 21 21 0 (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XIX_0, rv10XIX_1]), by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv10XIX_0 22 22 0 (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XIX_0, rv10XIX_1]), by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv10XIX_0 23 23 0 (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XIX_0, rv10XIX_1]), by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv10XIX_0 6 7 (1/2) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XIX_0, rv10XIX_1]), by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv10XIX_0 4 5 (1/2) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XIX_0, rv10XIX_1]), by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv10XIX_0 22 14 (1/2) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XIX_0, rv10XIX_1]), by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv10XIX_0 9 17 (1/2) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XIX_0, rv10XIX_1]), by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv10XIX_0 2 3 (1/2) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XIX_0, rv10XIX_1]), by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv10XIX_0 0 1 (1/2) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XIX_0, rv10XIX_1]), by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]⟩
  · intro i; fin_cases i
    · intro _; exact mem_hull_three rv10XIX_1 0 0 0 1 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XIX_0, rv10XIX_1])
    · intro h; exact absurd h (by decide)
    · intro _; exact mem_hull_three rv10XIX_1 1 1 1 1 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XIX_0, rv10XIX_1])
    · intro h; exact absurd h (by decide)
    · intro _; exact mem_hull_three rv10XIX_1 2 2 2 1 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XIX_0, rv10XIX_1])
    · intro h; exact absurd h (by decide)
    · intro _; exact mem_hull_three rv10XIX_1 3 3 3 1 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XIX_0, rv10XIX_1])
    · intro h; exact absurd h (by decide)
    · intro _; exact mem_hull_three rv10XIX_1 4 4 4 1 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XIX_0, rv10XIX_1])
    · intro _; exact mem_hull_three rv10XIX_1 5 5 5 1 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XIX_0, rv10XIX_1])
    · intro _; exact mem_hull_three rv10XIX_1 6 6 6 1 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XIX_0, rv10XIX_1])
    · intro _; exact mem_hull_three rv10XIX_1 7 7 7 1 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XIX_0, rv10XIX_1])
    · intro h; exact absurd h (by decide)
    · intro h; exact absurd h (by decide)
    · intro h; exact absurd h (by decide)
    · intro h; exact absurd h (by decide)
    · intro h; exact absurd h (by decide)
    · intro h; exact absurd h (by decide)
    · intro h; exact absurd h (by decide)
    · intro h; exact absurd h (by decide)
    · intro _; exact mem_hull_three rv10XIX_1 8 8 8 1 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XIX_0, rv10XIX_1])
    · intro _; exact mem_hull_three rv10XIX_1 9 9 9 1 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XIX_0, rv10XIX_1])
    · intro _; exact mem_hull_three rv10XIX_1 10 10 10 1 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XIX_0, rv10XIX_1])
    · intro _; exact mem_hull_three rv10XIX_1 11 11 11 1 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XIX_0, rv10XIX_1])
  · intro i j
    fin_cases i <;> fin_cases j <;> first | (intro hi _; exact absurd hi (by decide)) | (intro _ hj; exact absurd hj (by decide)) | (intro _ _)
    · exact cross_mem rv10XIX_0 rv10XIX_1 (-(!₂[0, 1, -1] : Space)) 0 0 1 17 17 17 1 0 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_0, rv10XIX_1])
    · exact cross_mem rv10XIX_0 rv10XIX_1 (-(!₂[0, 1, -1] : Space)) 0 0 3 16 17 17 (1/2) (1/2) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_0, rv10XIX_1])
    · exact cross_mem rv10XIX_0 rv10XIX_1 (-(!₂[0, 1, -1] : Space)) 0 0 5 13 17 17 (1/2) (1/2) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_0, rv10XIX_1])
    · exact cross_mem rv10XIX_0 rv10XIX_1 (-(!₂[0, 1, -1] : Space)) 0 0 7 12 17 17 (1/2) (1/2) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_0, rv10XIX_1])
    · exact cross_mem rv10XIX_0 rv10XIX_1 (-(!₂[0, 1, -1] : Space)) 0 0 12 12 16 17 (1/12) (5/12) (1/2) (1/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_0, rv10XIX_1])
    · exact cross_mem rv10XIX_0 rv10XIX_1 (-(!₂[0, 1, -1] : Space)) 0 0 13 12 14 17 (1/12) (1/12) (5/6) (1/4) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_0, rv10XIX_1])
    · exact cross_mem rv10XIX_0 rv10XIX_1 (-(!₂[0, 1, -1] : Space)) 0 0 14 12 16 16 (1/4) (3/4) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_0, rv10XIX_1])
    · exact cross_mem rv10XIX_0 rv10XIX_1 (-(!₂[0, 1, -1] : Space)) 0 0 15 12 14 17 (1/6) (1/6) (2/3) (1/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_0, rv10XIX_1])
    · exact cross_mem rv10XIX_0 rv10XIX_1 (-(!₂[0, 1, -1] : Space)) 0 0 16 15 17 17 (1/6) (5/6) 0 (1/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_0, rv10XIX_1])
    · exact cross_mem rv10XIX_0 rv10XIX_1 (-(!₂[0, 1, -1] : Space)) 0 0 17 15 17 17 (1/2) (1/2) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_0, rv10XIX_1])
    · exact cross_mem rv10XIX_0 rv10XIX_1 (-(!₂[0, 1, -1] : Space)) 0 0 18 13 17 17 (1/8) (7/8) 0 (1/4) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_0, rv10XIX_1])
    · exact cross_mem rv10XIX_0 rv10XIX_1 (-(!₂[0, 1, -1] : Space)) 0 0 19 12 15 17 (1/9) (5/18) (11/18) (1/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_0, rv10XIX_1])
    · exact cross_mem rv10XIX_0 rv10XIX_1 (-(!₂[0, 1, -1] : Space)) 0 2 1 16 17 17 (1/2) (1/2) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_0, rv10XIX_1])
    · exact cross_mem rv10XIX_0 rv10XIX_1 (-(!₂[0, 1, -1] : Space)) 0 2 3 16 16 16 1 0 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_0, rv10XIX_1])
    · exact cross_mem rv10XIX_0 rv10XIX_1 (-(!₂[0, 1, -1] : Space)) 0 2 5 12 17 17 (1/2) (1/2) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_0, rv10XIX_1])
    · exact cross_mem rv10XIX_0 rv10XIX_1 (-(!₂[0, 1, -1] : Space)) 0 2 7 12 16 16 (1/2) (1/2) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_0, rv10XIX_1])
    · exact cross_mem rv10XIX_0 rv10XIX_1 (-(!₂[0, 1, -1] : Space)) 0 2 12 14 16 16 (1/6) (5/6) 0 (1/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_0, rv10XIX_1])
    · exact cross_mem rv10XIX_0 rv10XIX_1 (-(!₂[0, 1, -1] : Space)) 0 2 13 12 16 16 (1/8) (7/8) 0 (1/4) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_0, rv10XIX_1])
    · exact cross_mem rv10XIX_0 rv10XIX_1 (-(!₂[0, 1, -1] : Space)) 0 2 14 14 16 16 (1/2) (1/2) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_0, rv10XIX_1])
    · exact cross_mem rv10XIX_0 rv10XIX_1 (-(!₂[0, 1, -1] : Space)) 0 2 15 12 14 16 (1/6) (1/6) (2/3) (1/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_0, rv10XIX_1])
    · exact cross_mem rv10XIX_0 rv10XIX_1 (-(!₂[0, 1, -1] : Space)) 0 2 16 12 16 17 (1/12) (5/12) (1/2) (1/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_0, rv10XIX_1])
    · exact cross_mem rv10XIX_0 rv10XIX_1 (-(!₂[0, 1, -1] : Space)) 0 2 17 13 17 17 (1/4) (3/4) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_0, rv10XIX_1])
    · exact cross_mem rv10XIX_0 rv10XIX_1 (-(!₂[0, 1, -1] : Space)) 0 2 18 12 15 16 (1/16) (1/8) (13/16) (1/4) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_0, rv10XIX_1])
    · exact cross_mem rv10XIX_0 rv10XIX_1 (-(!₂[0, 1, -1] : Space)) 0 2 19 12 14 17 (1/6) (1/6) (2/3) (1/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_0, rv10XIX_1])
    · exact cross_mem rv10XIX_0 rv10XIX_1 (-(!₂[0, 1, -1] : Space)) 0 4 1 13 17 17 (1/2) (1/2) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_0, rv10XIX_1])
    · exact cross_mem rv10XIX_0 rv10XIX_1 (-(!₂[0, 1, -1] : Space)) 0 4 3 12 17 17 (1/2) (1/2) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_0, rv10XIX_1])
    · exact cross_mem rv10XIX_0 rv10XIX_1 (-(!₂[0, 1, -1] : Space)) 0 4 5 13 13 13 1 0 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_0, rv10XIX_1])
    · exact cross_mem rv10XIX_0 rv10XIX_1 (-(!₂[0, 1, -1] : Space)) 0 4 7 12 13 13 (1/2) (1/2) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_0, rv10XIX_1])
    · exact cross_mem rv10XIX_0 rv10XIX_1 (-(!₂[0, 1, -1] : Space)) 0 4 12 12 13 16 (1/4) (1/2) (1/4) (1/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_0, rv10XIX_1])
    · exact cross_mem rv10XIX_0 rv10XIX_1 (-(!₂[0, 1, -1] : Space)) 0 4 13 12 13 15 (1/2) (1/4) (1/4) (1/4) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_0, rv10XIX_1])
    · exact cross_mem rv10XIX_0 rv10XIX_1 (-(!₂[0, 1, -1] : Space)) 0 4 14 12 16 16 (3/4) (1/4) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_0, rv10XIX_1])
    · exact cross_mem rv10XIX_0 rv10XIX_1 (-(!₂[0, 1, -1] : Space)) 0 4 15 12 13 14 (1/6) (2/3) (1/6) (1/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_0, rv10XIX_1])
    · exact cross_mem rv10XIX_0 rv10XIX_1 (-(!₂[0, 1, -1] : Space)) 0 4 16 12 13 15 (1/3) (1/6) (1/2) (1/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_0, rv10XIX_1])
    · exact cross_mem rv10XIX_0 rv10XIX_1 (-(!₂[0, 1, -1] : Space)) 0 4 17 13 15 15 (1/2) (1/2) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_0, rv10XIX_1])
    · exact cross_mem rv10XIX_0 rv10XIX_1 (-(!₂[0, 1, -1] : Space)) 0 4 18 13 17 17 (7/8) (1/8) 0 (1/4) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_0, rv10XIX_1])
    · exact cross_mem rv10XIX_0 rv10XIX_1 (-(!₂[0, 1, -1] : Space)) 0 4 19 13 15 15 (5/6) (1/6) 0 (1/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_0, rv10XIX_1])
    · exact cross_mem rv10XIX_0 rv10XIX_1 (-(!₂[0, 1, -1] : Space)) 0 6 1 12 17 17 (1/2) (1/2) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_0, rv10XIX_1])
    · exact cross_mem rv10XIX_0 rv10XIX_1 (-(!₂[0, 1, -1] : Space)) 0 6 3 12 16 16 (1/2) (1/2) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_0, rv10XIX_1])
    · exact cross_mem rv10XIX_0 rv10XIX_1 (-(!₂[0, 1, -1] : Space)) 0 6 5 12 13 13 (1/2) (1/2) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_0, rv10XIX_1])
    · exact cross_mem rv10XIX_0 rv10XIX_1 (-(!₂[0, 1, -1] : Space)) 0 6 7 12 12 12 1 0 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_0, rv10XIX_1])
    · exact cross_mem rv10XIX_0 rv10XIX_1 (-(!₂[0, 1, -1] : Space)) 0 6 12 12 13 14 (1/6) (1/3) (1/2) (1/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_0, rv10XIX_1])
    · exact cross_mem rv10XIX_0 rv10XIX_1 (-(!₂[0, 1, -1] : Space)) 0 6 13 12 16 16 (7/8) (1/8) 0 (1/4) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_0, rv10XIX_1])
    · exact cross_mem rv10XIX_0 rv10XIX_1 (-(!₂[0, 1, -1] : Space)) 0 6 14 12 14 14 (1/2) (1/2) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_0, rv10XIX_1])
    · exact cross_mem rv10XIX_0 rv10XIX_1 (-(!₂[0, 1, -1] : Space)) 0 6 15 12 14 14 (5/6) (1/6) 0 (1/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_0, rv10XIX_1])
    · exact cross_mem rv10XIX_0 rv10XIX_1 (-(!₂[0, 1, -1] : Space)) 0 6 16 12 13 16 (1/4) (1/2) (1/4) (1/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_0, rv10XIX_1])
    · exact cross_mem rv10XIX_0 rv10XIX_1 (-(!₂[0, 1, -1] : Space)) 0 6 17 12 15 15 (1/2) (1/2) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_0, rv10XIX_1])
    · exact cross_mem rv10XIX_0 rv10XIX_1 (-(!₂[0, 1, -1] : Space)) 0 6 18 12 13 14 (1/4) (1/2) (1/4) (1/4) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_0, rv10XIX_1])
    · exact cross_mem rv10XIX_0 rv10XIX_1 (-(!₂[0, 1, -1] : Space)) 0 6 19 12 13 14 (1/6) (2/3) (1/6) (1/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_0, rv10XIX_1])
    · exact cross_mem rv10XIX_0 rv10XIX_1 (-(!₂[0, 1, -1] : Space)) 0 8 1 15 17 17 (1/6) (5/6) 0 (2/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_0, rv10XIX_1])
    · exact cross_mem rv10XIX_0 rv10XIX_1 (-(!₂[0, 1, -1] : Space)) 0 8 3 12 16 17 (1/12) (5/12) (1/2) (2/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_0, rv10XIX_1])
    · exact cross_mem rv10XIX_0 rv10XIX_1 (-(!₂[0, 1, -1] : Space)) 0 8 5 12 13 15 (1/3) (1/6) (1/2) (2/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_0, rv10XIX_1])
    · exact cross_mem rv10XIX_0 rv10XIX_1 (-(!₂[0, 1, -1] : Space)) 0 8 7 12 13 16 (1/4) (1/2) (1/4) (2/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_0, rv10XIX_1])
    · exact cross_mem rv10XIX_0 rv10XIX_1 (-(!₂[0, 1, -1] : Space)) 0 8 12 12 14 17 (1/6) (1/6) (2/3) (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_0, rv10XIX_1])
    · exact cross_mem rv10XIX_0 rv10XIX_1 (-(!₂[0, 1, -1] : Space)) 0 8 13 12 13 17 (1/10) (1/4) (13/20) (2/5) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_0, rv10XIX_1])
    · exact cross_mem rv10XIX_0 rv10XIX_1 (-(!₂[0, 1, -1] : Space)) 0 8 14 12 14 16 (1/3) (1/6) (1/2) (2/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_0, rv10XIX_1])
    · exact cross_mem rv10XIX_0 rv10XIX_1 (-(!₂[0, 1, -1] : Space)) 0 8 15 12 17 17 (1/2) (1/2) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_0, rv10XIX_1])
    · exact cross_mem rv10XIX_0 rv10XIX_1 (-(!₂[0, 1, -1] : Space)) 0 8 16 15 17 17 (1/2) (1/2) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_0, rv10XIX_1])
    · exact cross_mem rv10XIX_0 rv10XIX_1 (-(!₂[0, 1, -1] : Space)) 0 8 17 15 17 17 (5/6) (1/6) 0 (2/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_0, rv10XIX_1])
    · exact cross_mem rv10XIX_0 rv10XIX_1 (-(!₂[0, 1, -1] : Space)) 0 8 18 12 15 16 (1/40) (13/20) (13/40) (2/5) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_0, rv10XIX_1])
    · exact cross_mem rv10XIX_0 rv10XIX_1 (-(!₂[0, 1, -1] : Space)) 0 8 19 14 15 15 (1/6) (5/6) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_0, rv10XIX_1])
    · exact cross_mem rv10XIX_0 rv10XIX_1 (-(!₂[0, 1, -1] : Space)) 0 9 1 15 17 17 (1/2) (1/2) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_0, rv10XIX_1])
    · exact cross_mem rv10XIX_0 rv10XIX_1 (-(!₂[0, 1, -1] : Space)) 0 9 3 13 17 17 (1/4) (3/4) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_0, rv10XIX_1])
    · exact cross_mem rv10XIX_0 rv10XIX_1 (-(!₂[0, 1, -1] : Space)) 0 9 5 13 15 15 (1/2) (1/2) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_0, rv10XIX_1])
    · exact cross_mem rv10XIX_0 rv10XIX_1 (-(!₂[0, 1, -1] : Space)) 0 9 7 12 15 15 (1/2) (1/2) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_0, rv10XIX_1])
    · exact cross_mem rv10XIX_0 rv10XIX_1 (-(!₂[0, 1, -1] : Space)) 0 9 12 12 15 16 (1/8) (7/12) (7/24) (1/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_0, rv10XIX_1])
    · exact cross_mem rv10XIX_0 rv10XIX_1 (-(!₂[0, 1, -1] : Space)) 0 9 13 14 15 15 (1/6) (5/6) 0 (1/4) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_0, rv10XIX_1])
    · exact cross_mem rv10XIX_0 rv10XIX_1 (-(!₂[0, 1, -1] : Space)) 0 9 14 12 17 17 (1/2) (1/2) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_0, rv10XIX_1])
    · exact cross_mem rv10XIX_0 rv10XIX_1 (-(!₂[0, 1, -1] : Space)) 0 9 15 12 14 15 (1/6) (1/6) (2/3) (1/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_0, rv10XIX_1])
    · exact cross_mem rv10XIX_0 rv10XIX_1 (-(!₂[0, 1, -1] : Space)) 0 9 16 15 17 17 (5/6) (1/6) 0 (1/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_0, rv10XIX_1])
    · exact cross_mem rv10XIX_0 rv10XIX_1 (-(!₂[0, 1, -1] : Space)) 0 9 17 15 15 15 1 0 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_0, rv10XIX_1])
    · exact cross_mem rv10XIX_0 rv10XIX_1 (-(!₂[0, 1, -1] : Space)) 0 9 18 14 15 15 (1/12) (11/12) 0 (1/4) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_0, rv10XIX_1])
    · exact cross_mem rv10XIX_0 rv10XIX_1 (-(!₂[0, 1, -1] : Space)) 0 9 19 13 15 15 (1/6) (5/6) 0 (1/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_0, rv10XIX_1])
    · exact cross_mem rv10XIX_0 rv10XIX_1 (-(!₂[0, 1, -1] : Space)) 0 10 1 13 17 17 (1/8) (7/8) 0 (3/4) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_0, rv10XIX_1])
    · exact cross_mem rv10XIX_0 rv10XIX_1 (-(!₂[0, 1, -1] : Space)) 0 10 3 12 15 16 (1/16) (1/8) (13/16) (3/4) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_0, rv10XIX_1])
    · exact cross_mem rv10XIX_0 rv10XIX_1 (-(!₂[0, 1, -1] : Space)) 0 10 5 13 17 17 (7/8) (1/8) 0 (3/4) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_0, rv10XIX_1])
    · exact cross_mem rv10XIX_0 rv10XIX_1 (-(!₂[0, 1, -1] : Space)) 0 10 7 12 13 14 (1/4) (1/2) (1/4) (3/4) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_0, rv10XIX_1])
    · exact cross_mem rv10XIX_0 rv10XIX_1 (-(!₂[0, 1, -1] : Space)) 0 10 12 12 13 16 (1/4) (1/10) (13/20) (3/5) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_0, rv10XIX_1])
    · exact cross_mem rv10XIX_0 rv10XIX_1 (-(!₂[0, 1, -1] : Space)) 0 10 13 12 17 17 (1/2) (1/2) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_0, rv10XIX_1])
    · exact cross_mem rv10XIX_0 rv10XIX_1 (-(!₂[0, 1, -1] : Space)) 0 10 14 14 15 15 (5/6) (1/6) 0 (3/4) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_0, rv10XIX_1])
    · exact cross_mem rv10XIX_0 rv10XIX_1 (-(!₂[0, 1, -1] : Space)) 0 10 15 12 13 16 (11/20) (1/10) (7/20) (3/5) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_0, rv10XIX_1])
    · exact cross_mem rv10XIX_0 rv10XIX_1 (-(!₂[0, 1, -1] : Space)) 0 10 16 12 15 16 (1/40) (13/20) (13/40) (3/5) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_0, rv10XIX_1])
    · exact cross_mem rv10XIX_0 rv10XIX_1 (-(!₂[0, 1, -1] : Space)) 0 10 17 14 15 15 (1/12) (11/12) 0 (3/4) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_0, rv10XIX_1])
    · exact cross_mem rv10XIX_0 rv10XIX_1 (-(!₂[0, 1, -1] : Space)) 0 10 18 13 17 17 (1/2) (1/2) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_0, rv10XIX_1])
    · exact cross_mem rv10XIX_0 rv10XIX_1 (-(!₂[0, 1, -1] : Space)) 0 10 19 12 14 15 (3/10) (1/30) (2/3) (3/5) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_0, rv10XIX_1])
    · exact cross_mem rv10XIX_0 rv10XIX_1 (-(!₂[0, 1, -1] : Space)) 0 11 1 12 15 17 (1/9) (5/18) (11/18) (2/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_0, rv10XIX_1])
    · exact cross_mem rv10XIX_0 rv10XIX_1 (-(!₂[0, 1, -1] : Space)) 0 11 3 12 14 17 (1/6) (1/6) (2/3) (2/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_0, rv10XIX_1])
    · exact cross_mem rv10XIX_0 rv10XIX_1 (-(!₂[0, 1, -1] : Space)) 0 11 5 13 15 15 (5/6) (1/6) 0 (2/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_0, rv10XIX_1])
    · exact cross_mem rv10XIX_0 rv10XIX_1 (-(!₂[0, 1, -1] : Space)) 0 11 7 12 13 14 (1/6) (2/3) (1/6) (2/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_0, rv10XIX_1])
    · exact cross_mem rv10XIX_0 rv10XIX_1 (-(!₂[0, 1, -1] : Space)) 0 11 12 12 17 17 (1/2) (1/2) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_0, rv10XIX_1])
    · exact cross_mem rv10XIX_0 rv10XIX_1 (-(!₂[0, 1, -1] : Space)) 0 11 13 12 13 17 (1/10) (11/20) (7/20) (2/5) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_0, rv10XIX_1])
    · exact cross_mem rv10XIX_0 rv10XIX_1 (-(!₂[0, 1, -1] : Space)) 0 11 14 12 14 15 (1/6) (11/18) (2/9) (2/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_0, rv10XIX_1])
    · exact cross_mem rv10XIX_0 rv10XIX_1 (-(!₂[0, 1, -1] : Space)) 0 11 15 12 13 16 (1/4) (1/2) (1/4) (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_0, rv10XIX_1])
    · exact cross_mem rv10XIX_0 rv10XIX_1 (-(!₂[0, 1, -1] : Space)) 0 11 16 14 15 15 (1/6) (5/6) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_0, rv10XIX_1])
    · exact cross_mem rv10XIX_0 rv10XIX_1 (-(!₂[0, 1, -1] : Space)) 0 11 17 13 15 15 (1/6) (5/6) 0 (2/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_0, rv10XIX_1])
    · exact cross_mem rv10XIX_0 rv10XIX_1 (-(!₂[0, 1, -1] : Space)) 0 11 18 12 14 15 (3/10) (1/30) (2/3) (2/5) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_0, rv10XIX_1])
    · exact cross_mem rv10XIX_0 rv10XIX_1 (-(!₂[0, 1, -1] : Space)) 0 11 19 13 15 15 (1/2) (1/2) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_0, rv10XIX_1])
    · exact cross_mem rv10XIX_0 rv10XIX_1 (-(!₂[0, 1, -1] : Space)) 0 20 1 12 16 17 (1/12) (5/12) (1/2) (2/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_0, rv10XIX_1])
    · exact cross_mem rv10XIX_0 rv10XIX_1 (-(!₂[0, 1, -1] : Space)) 0 20 3 14 16 16 (1/6) (5/6) 0 (2/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_0, rv10XIX_1])
    · exact cross_mem rv10XIX_0 rv10XIX_1 (-(!₂[0, 1, -1] : Space)) 0 20 5 12 13 16 (1/4) (1/2) (1/4) (2/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_0, rv10XIX_1])
    · exact cross_mem rv10XIX_0 rv10XIX_1 (-(!₂[0, 1, -1] : Space)) 0 20 7 12 13 14 (1/6) (1/3) (1/2) (2/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_0, rv10XIX_1])
    · exact cross_mem rv10XIX_0 rv10XIX_1 (-(!₂[0, 1, -1] : Space)) 0 20 12 14 16 16 (1/2) (1/2) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_0, rv10XIX_1])
    · exact cross_mem rv10XIX_0 rv10XIX_1 (-(!₂[0, 1, -1] : Space)) 0 20 13 12 14 16 (1/5) (3/10) (1/2) (2/5) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_0, rv10XIX_1])
    · exact cross_mem rv10XIX_0 rv10XIX_1 (-(!₂[0, 1, -1] : Space)) 0 20 14 14 16 16 (5/6) (1/6) 0 (2/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_0, rv10XIX_1])
    · exact cross_mem rv10XIX_0 rv10XIX_1 (-(!₂[0, 1, -1] : Space)) 0 20 15 14 15 15 (5/6) (1/6) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_0, rv10XIX_1])
    · exact cross_mem rv10XIX_0 rv10XIX_1 (-(!₂[0, 1, -1] : Space)) 0 20 16 12 14 17 (1/6) (1/6) (2/3) (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_0, rv10XIX_1])
    · exact cross_mem rv10XIX_0 rv10XIX_1 (-(!₂[0, 1, -1] : Space)) 0 20 17 12 15 16 (1/8) (7/12) (7/24) (2/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_0, rv10XIX_1])
    · exact cross_mem rv10XIX_0 rv10XIX_1 (-(!₂[0, 1, -1] : Space)) 0 20 18 12 13 16 (1/4) (1/10) (13/20) (2/5) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_0, rv10XIX_1])
    · exact cross_mem rv10XIX_0 rv10XIX_1 (-(!₂[0, 1, -1] : Space)) 0 20 19 12 17 17 (1/2) (1/2) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_0, rv10XIX_1])
    · exact cross_mem rv10XIX_0 rv10XIX_1 (-(!₂[0, 1, -1] : Space)) 0 21 1 12 14 17 (1/12) (1/12) (5/6) (3/4) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_0, rv10XIX_1])
    · exact cross_mem rv10XIX_0 rv10XIX_1 (-(!₂[0, 1, -1] : Space)) 0 21 3 12 16 16 (1/8) (7/8) 0 (3/4) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_0, rv10XIX_1])
    · exact cross_mem rv10XIX_0 rv10XIX_1 (-(!₂[0, 1, -1] : Space)) 0 21 5 12 13 15 (1/2) (1/4) (1/4) (3/4) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_0, rv10XIX_1])
    · exact cross_mem rv10XIX_0 rv10XIX_1 (-(!₂[0, 1, -1] : Space)) 0 21 7 12 16 16 (7/8) (1/8) 0 (3/4) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_0, rv10XIX_1])
    · exact cross_mem rv10XIX_0 rv10XIX_1 (-(!₂[0, 1, -1] : Space)) 0 21 12 12 14 16 (1/5) (3/10) (1/2) (3/5) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_0, rv10XIX_1])
    · exact cross_mem rv10XIX_0 rv10XIX_1 (-(!₂[0, 1, -1] : Space)) 0 21 13 12 16 16 (1/2) (1/2) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_0, rv10XIX_1])
    · exact cross_mem rv10XIX_0 rv10XIX_1 (-(!₂[0, 1, -1] : Space)) 0 21 14 14 15 15 (11/12) (1/12) 0 (3/4) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_0, rv10XIX_1])
    · exact cross_mem rv10XIX_0 rv10XIX_1 (-(!₂[0, 1, -1] : Space)) 0 21 15 12 14 15 (3/10) (17/30) (2/15) (3/5) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_0, rv10XIX_1])
    · exact cross_mem rv10XIX_0 rv10XIX_1 (-(!₂[0, 1, -1] : Space)) 0 21 16 12 13 17 (1/10) (1/4) (13/20) (3/5) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_0, rv10XIX_1])
    · exact cross_mem rv10XIX_0 rv10XIX_1 (-(!₂[0, 1, -1] : Space)) 0 21 17 14 15 15 (1/6) (5/6) 0 (3/4) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_0, rv10XIX_1])
    · exact cross_mem rv10XIX_0 rv10XIX_1 (-(!₂[0, 1, -1] : Space)) 0 21 18 12 17 17 (1/2) (1/2) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_0, rv10XIX_1])
    · exact cross_mem rv10XIX_0 rv10XIX_1 (-(!₂[0, 1, -1] : Space)) 0 21 19 12 13 17 (1/10) (11/20) (7/20) (3/5) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_0, rv10XIX_1])
    · exact cross_mem rv10XIX_0 rv10XIX_1 (-(!₂[0, 1, -1] : Space)) 0 22 1 12 16 16 (1/4) (3/4) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_0, rv10XIX_1])
    · exact cross_mem rv10XIX_0 rv10XIX_1 (-(!₂[0, 1, -1] : Space)) 0 22 3 14 16 16 (1/2) (1/2) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_0, rv10XIX_1])
    · exact cross_mem rv10XIX_0 rv10XIX_1 (-(!₂[0, 1, -1] : Space)) 0 22 5 12 16 16 (3/4) (1/4) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_0, rv10XIX_1])
    · exact cross_mem rv10XIX_0 rv10XIX_1 (-(!₂[0, 1, -1] : Space)) 0 22 7 12 14 14 (1/2) (1/2) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_0, rv10XIX_1])
    · exact cross_mem rv10XIX_0 rv10XIX_1 (-(!₂[0, 1, -1] : Space)) 0 22 12 14 16 16 (5/6) (1/6) 0 (1/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_0, rv10XIX_1])
    · exact cross_mem rv10XIX_0 rv10XIX_1 (-(!₂[0, 1, -1] : Space)) 0 22 13 14 15 15 (11/12) (1/12) 0 (1/4) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_0, rv10XIX_1])
    · exact cross_mem rv10XIX_0 rv10XIX_1 (-(!₂[0, 1, -1] : Space)) 0 22 14 14 14 14 1 0 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_0, rv10XIX_1])
    · exact cross_mem rv10XIX_0 rv10XIX_1 (-(!₂[0, 1, -1] : Space)) 0 22 15 12 14 14 (1/6) (5/6) 0 (1/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_0, rv10XIX_1])
    · exact cross_mem rv10XIX_0 rv10XIX_1 (-(!₂[0, 1, -1] : Space)) 0 22 16 12 14 16 (1/3) (1/6) (1/2) (1/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_0, rv10XIX_1])
    · exact cross_mem rv10XIX_0 rv10XIX_1 (-(!₂[0, 1, -1] : Space)) 0 22 17 12 17 17 (1/2) (1/2) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_0, rv10XIX_1])
    · exact cross_mem rv10XIX_0 rv10XIX_1 (-(!₂[0, 1, -1] : Space)) 0 22 18 14 15 15 (5/6) (1/6) 0 (1/4) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_0, rv10XIX_1])
    · exact cross_mem rv10XIX_0 rv10XIX_1 (-(!₂[0, 1, -1] : Space)) 0 22 19 12 14 15 (1/6) (11/18) (2/9) (1/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_0, rv10XIX_1])
    · exact cross_mem rv10XIX_0 rv10XIX_1 (-(!₂[0, 1, -1] : Space)) 0 23 1 12 14 17 (1/6) (1/6) (2/3) (2/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_0, rv10XIX_1])
    · exact cross_mem rv10XIX_0 rv10XIX_1 (-(!₂[0, 1, -1] : Space)) 0 23 3 12 14 16 (1/6) (1/6) (2/3) (2/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_0, rv10XIX_1])
    · exact cross_mem rv10XIX_0 rv10XIX_1 (-(!₂[0, 1, -1] : Space)) 0 23 5 12 13 14 (1/6) (2/3) (1/6) (2/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_0, rv10XIX_1])
    · exact cross_mem rv10XIX_0 rv10XIX_1 (-(!₂[0, 1, -1] : Space)) 0 23 7 12 14 14 (5/6) (1/6) 0 (2/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_0, rv10XIX_1])
    · exact cross_mem rv10XIX_0 rv10XIX_1 (-(!₂[0, 1, -1] : Space)) 0 23 12 14 15 15 (5/6) (1/6) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_0, rv10XIX_1])
    · exact cross_mem rv10XIX_0 rv10XIX_1 (-(!₂[0, 1, -1] : Space)) 0 23 13 12 14 15 (3/10) (17/30) (2/15) (2/5) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_0, rv10XIX_1])
    · exact cross_mem rv10XIX_0 rv10XIX_1 (-(!₂[0, 1, -1] : Space)) 0 23 14 12 14 14 (1/6) (5/6) 0 (2/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_0, rv10XIX_1])
    · exact cross_mem rv10XIX_0 rv10XIX_1 (-(!₂[0, 1, -1] : Space)) 0 23 15 12 14 14 (1/2) (1/2) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_0, rv10XIX_1])
    · exact cross_mem rv10XIX_0 rv10XIX_1 (-(!₂[0, 1, -1] : Space)) 0 23 16 12 17 17 (1/2) (1/2) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_0, rv10XIX_1])
    · exact cross_mem rv10XIX_0 rv10XIX_1 (-(!₂[0, 1, -1] : Space)) 0 23 17 12 14 15 (1/6) (1/6) (2/3) (2/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_0, rv10XIX_1])
    · exact cross_mem rv10XIX_0 rv10XIX_1 (-(!₂[0, 1, -1] : Space)) 0 23 18 12 13 16 (11/20) (1/10) (7/20) (2/5) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_0, rv10XIX_1])
    · exact cross_mem rv10XIX_0 rv10XIX_1 (-(!₂[0, 1, -1] : Space)) 0 23 19 12 13 16 (1/4) (1/2) (1/4) (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_0, rv10XIX_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_0, rv10XIX_1])

noncomputable def rv10XIX_2 : Fin 16 → Space := ![!₂[(-2), 1, 0], !₂[(-2), 0, (-1)], !₂[1, 2, 0], !₂[0, 2, 1], !₂[0, 2, (-1)], !₂[(-1), 2, 0], !₂[0, 1, (-2)], !₂[(-1), 0, (-2)], !₂[(-2), (-1/2), (-1/2)], !₂[(-2), (1/2), (1/2)], !₂[0, (3/2), (3/2)], !₂[(-1), (-1), (-1)], !₂[(-1/2), (-1/2), (-2)], !₂[(1/2), (1/2), (-2)], !₂[1, 1, 1], !₂[(3/2), (3/2), 0]]

set_option maxHeartbeats 8000000 in
/-- 18 corners cut by `!₂[1, -1, 0] · z ≤ 0`: 16 corners (77 crossing segments) -/
theorem rs10XIX_2 : convexHull ℝ (Set.range rv10XIX_1) ∩ {z | inner ℝ (!₂[1, -1, 0] : Space) z ≤ 0} = convexHull ℝ (Set.range rv10XIX_2) := by
  refine hull_cut_le rv10XIX_1 rv10XIX_2 _ _ (hull_cut rv10XIX_1 rv10XIX_2 (!₂[1, -1, 0] : Space) 0 ![false, false, true, true, true, true, true, true, false, true, false, true, true, true, false, true, false, false] ?_ ?_ ?_ ?_ ?_)
  · intro i; fin_cases i <;> norm_num [rv10XIX_1, rv10XIX_2, lin3_apply, lin3_neg]
  · intro i; fin_cases i <;> norm_num [rv10XIX_1, rv10XIX_2, lin3_apply, lin3_neg]
  · intro k; fin_cases k
    · exact ⟨mem_hull_two rv10XIX_1 2 2 0 (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XIX_1, rv10XIX_2]), by norm_num [rv10XIX_1, rv10XIX_2, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv10XIX_1 3 3 0 (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XIX_1, rv10XIX_2]), by norm_num [rv10XIX_1, rv10XIX_2, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv10XIX_1 4 4 0 (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XIX_1, rv10XIX_2]), by norm_num [rv10XIX_1, rv10XIX_2, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv10XIX_1 5 5 0 (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XIX_1, rv10XIX_2]), by norm_num [rv10XIX_1, rv10XIX_2, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv10XIX_1 6 6 0 (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XIX_1, rv10XIX_2]), by norm_num [rv10XIX_1, rv10XIX_2, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv10XIX_1 7 7 0 (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XIX_1, rv10XIX_2]), by norm_num [rv10XIX_1, rv10XIX_2, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv10XIX_1 9 9 0 (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XIX_1, rv10XIX_2]), by norm_num [rv10XIX_1, rv10XIX_2, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv10XIX_1 11 11 0 (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XIX_1, rv10XIX_2]), by norm_num [rv10XIX_1, rv10XIX_2, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv10XIX_1 12 12 0 (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XIX_1, rv10XIX_2]), by norm_num [rv10XIX_1, rv10XIX_2, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv10XIX_1 13 13 0 (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XIX_1, rv10XIX_2]), by norm_num [rv10XIX_1, rv10XIX_2, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv10XIX_1 15 15 0 (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XIX_1, rv10XIX_2]), by norm_num [rv10XIX_1, rv10XIX_2, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv10XIX_1 12 14 (1/2) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XIX_1, rv10XIX_2]), by norm_num [rv10XIX_1, rv10XIX_2, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv10XIX_1 11 10 (1/2) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XIX_1, rv10XIX_2]), by norm_num [rv10XIX_1, rv10XIX_2, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv10XIX_1 9 8 (1/2) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XIX_1, rv10XIX_2]), by norm_num [rv10XIX_1, rv10XIX_2, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv10XIX_1 15 17 (1/2) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XIX_1, rv10XIX_2]), by norm_num [rv10XIX_1, rv10XIX_2, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv10XIX_1 4 0 (1/2) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XIX_1, rv10XIX_2]), by norm_num [rv10XIX_1, rv10XIX_2, lin3_apply, lin3_neg]⟩
  · intro i; fin_cases i
    · intro h; exact absurd h (by decide)
    · intro h; exact absurd h (by decide)
    · intro _; exact mem_hull_three rv10XIX_2 0 0 0 1 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XIX_1, rv10XIX_2])
    · intro _; exact mem_hull_three rv10XIX_2 1 1 1 1 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XIX_1, rv10XIX_2])
    · intro _; exact mem_hull_three rv10XIX_2 2 2 2 1 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XIX_1, rv10XIX_2])
    · intro _; exact mem_hull_three rv10XIX_2 3 3 3 1 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XIX_1, rv10XIX_2])
    · intro _; exact mem_hull_three rv10XIX_2 4 4 4 1 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XIX_1, rv10XIX_2])
    · intro _; exact mem_hull_three rv10XIX_2 5 5 5 1 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XIX_1, rv10XIX_2])
    · intro h; exact absurd h (by decide)
    · intro _; exact mem_hull_three rv10XIX_2 6 6 6 1 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XIX_1, rv10XIX_2])
    · intro h; exact absurd h (by decide)
    · intro _; exact mem_hull_three rv10XIX_2 7 7 7 1 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XIX_1, rv10XIX_2])
    · intro _; exact mem_hull_three rv10XIX_2 8 8 8 1 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XIX_1, rv10XIX_2])
    · intro _; exact mem_hull_three rv10XIX_2 9 9 9 1 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XIX_1, rv10XIX_2])
    · intro h; exact absurd h (by decide)
    · intro _; exact mem_hull_three rv10XIX_2 10 10 10 1 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XIX_1, rv10XIX_2])
    · intro h; exact absurd h (by decide)
    · intro h; exact absurd h (by decide)
  · intro i j
    fin_cases i <;> fin_cases j <;> first | (intro hi _; exact absurd hi (by decide)) | (intro _ hj; exact absurd hj (by decide)) | (intro _ _)
    · exact cross_mem rv10XIX_1 rv10XIX_2 (!₂[1, -1, 0] : Space) 0 2 0 11 14 15 (1/6) (1/6) (2/3) (3/4) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_1, rv10XIX_2, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_1, rv10XIX_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_1, rv10XIX_2])
    · exact cross_mem rv10XIX_1 rv10XIX_2 (!₂[1, -1, 0] : Space) 0 2 1 11 12 15 (1/3) (2/15) (8/15) (3/5) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_1, rv10XIX_2, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_1, rv10XIX_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_1, rv10XIX_2])
    · exact cross_mem rv10XIX_1 rv10XIX_2 (!₂[1, -1, 0] : Space) 0 2 8 11 13 14 (1/5) (7/10) (1/10) (3/4) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_1, rv10XIX_2, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_1, rv10XIX_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_1, rv10XIX_2])
    · exact cross_mem rv10XIX_1 rv10XIX_2 (!₂[1, -1, 0] : Space) 0 2 10 11 12 13 (1/2) (1/4) (1/4) (3/4) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_1, rv10XIX_2, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_1, rv10XIX_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_1, rv10XIX_2])
    · exact cross_mem rv10XIX_1 rv10XIX_2 (!₂[1, -1, 0] : Space) 0 2 14 11 12 14 (2/3) (2/9) (1/9) (2/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_1, rv10XIX_2, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_1, rv10XIX_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_1, rv10XIX_2])
    · exact cross_mem rv10XIX_1 rv10XIX_2 (!₂[1, -1, 0] : Space) 0 2 16 11 12 14 (2/11) (10/33) (17/33) (6/11) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_1, rv10XIX_2, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_1, rv10XIX_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_1, rv10XIX_2])
    · exact cross_mem rv10XIX_1 rv10XIX_2 (!₂[1, -1, 0] : Space) 0 2 17 12 14 14 (2/9) (7/9) 0 (2/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_1, rv10XIX_2, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_1, rv10XIX_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_1, rv10XIX_2])
    · exact cross_mem rv10XIX_1 rv10XIX_2 (!₂[1, -1, 0] : Space) 0 3 0 11 15 15 (1/3) (2/3) 0 (2/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_1, rv10XIX_2, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_1, rv10XIX_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_1, rv10XIX_2])
    · exact cross_mem rv10XIX_1 rv10XIX_2 (!₂[1, -1, 0] : Space) 0 3 1 12 14 14 (2/3) (1/3) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_1, rv10XIX_2, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_1, rv10XIX_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_1, rv10XIX_2])
    · exact cross_mem rv10XIX_1 rv10XIX_2 (!₂[1, -1, 0] : Space) 0 3 8 11 13 13 (1/3) (2/3) 0 (2/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_1, rv10XIX_2, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_1, rv10XIX_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_1, rv10XIX_2])
    · exact cross_mem rv10XIX_1 rv10XIX_2 (!₂[1, -1, 0] : Space) 0 3 10 11 12 12 (1/3) (2/3) 0 (2/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_1, rv10XIX_2, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_1, rv10XIX_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_1, rv10XIX_2])
    · exact cross_mem rv10XIX_1 rv10XIX_2 (!₂[1, -1, 0] : Space) 0 3 14 11 12 12 (5/7) (2/7) 0 (4/7) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_1, rv10XIX_2, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_1, rv10XIX_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_1, rv10XIX_2])
    · exact cross_mem rv10XIX_1 rv10XIX_2 (!₂[1, -1, 0] : Space) 0 3 16 11 12 14 (1/3) (10/27) (8/27) (4/9) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_1, rv10XIX_2, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_1, rv10XIX_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_1, rv10XIX_2])
    · exact cross_mem rv10XIX_1 rv10XIX_2 (!₂[1, -1, 0] : Space) 0 3 17 11 12 14 (1/7) (2/7) (4/7) (4/7) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_1, rv10XIX_2, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_1, rv10XIX_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_1, rv10XIX_2])
    · exact cross_mem rv10XIX_1 rv10XIX_2 (!₂[1, -1, 0] : Space) 0 4 0 15 15 15 1 0 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_1, rv10XIX_2, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_1, rv10XIX_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_1, rv10XIX_2])
    · exact cross_mem rv10XIX_1 rv10XIX_2 (!₂[1, -1, 0] : Space) 0 4 1 13 15 15 (1/6) (5/6) 0 (1/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_1, rv10XIX_2, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_1, rv10XIX_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_1, rv10XIX_2])
    · exact cross_mem rv10XIX_1 rv10XIX_2 (!₂[1, -1, 0] : Space) 0 4 8 13 15 15 (1/2) (1/2) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_1, rv10XIX_2, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_1, rv10XIX_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_1, rv10XIX_2])
    · exact cross_mem rv10XIX_1 rv10XIX_2 (!₂[1, -1, 0] : Space) 0 4 10 12 15 15 (1/2) (1/2) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_1, rv10XIX_2, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_1, rv10XIX_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_1, rv10XIX_2])
    · exact cross_mem rv10XIX_1 rv10XIX_2 (!₂[1, -1, 0] : Space) 0 4 14 11 12 15 (1/5) (1/5) (3/5) (2/5) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_1, rv10XIX_2, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_1, rv10XIX_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_1, rv10XIX_2])
    · exact cross_mem rv10XIX_1 rv10XIX_2 (!₂[1, -1, 0] : Space) 0 4 16 11 12 15 (1/21) (1/21) (19/21) (2/7) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_1, rv10XIX_2, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_1, rv10XIX_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_1, rv10XIX_2])
    · exact cross_mem rv10XIX_1 rv10XIX_2 (!₂[1, -1, 0] : Space) 0 4 17 14 15 15 (1/5) (4/5) 0 (2/5) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_1, rv10XIX_2, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_1, rv10XIX_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_1, rv10XIX_2])
    · exact cross_mem rv10XIX_1 rv10XIX_2 (!₂[1, -1, 0] : Space) 0 5 0 14 15 15 (1/3) (2/3) 0 (2/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_1, rv10XIX_2, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_1, rv10XIX_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_1, rv10XIX_2])
    · exact cross_mem rv10XIX_1 rv10XIX_2 (!₂[1, -1, 0] : Space) 0 5 1 11 14 15 (1/6) (1/6) (2/3) (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_1, rv10XIX_2, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_1, rv10XIX_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_1, rv10XIX_2])
    · exact cross_mem rv10XIX_1 rv10XIX_2 (!₂[1, -1, 0] : Space) 0 5 8 13 14 14 (2/3) (1/3) 0 (2/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_1, rv10XIX_2, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_1, rv10XIX_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_1, rv10XIX_2])
    · exact cross_mem rv10XIX_1 rv10XIX_2 (!₂[1, -1, 0] : Space) 0 5 10 12 14 14 (2/3) (1/3) 0 (2/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_1, rv10XIX_2, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_1, rv10XIX_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_1, rv10XIX_2])
    · exact cross_mem rv10XIX_1 rv10XIX_2 (!₂[1, -1, 0] : Space) 0 5 14 11 12 14 (2/7) (2/7) (3/7) (4/7) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_1, rv10XIX_2, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_1, rv10XIX_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_1, rv10XIX_2])
    · exact cross_mem rv10XIX_1 rv10XIX_2 (!₂[1, -1, 0] : Space) 0 5 16 13 14 14 (2/9) (7/9) 0 (4/9) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_1, rv10XIX_2, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_1, rv10XIX_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_1, rv10XIX_2])
    · exact cross_mem rv10XIX_1 rv10XIX_2 (!₂[1, -1, 0] : Space) 0 5 17 14 15 15 (5/7) (2/7) 0 (4/7) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_1, rv10XIX_2, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_1, rv10XIX_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_1, rv10XIX_2])
    · exact cross_mem rv10XIX_1 rv10XIX_2 (!₂[1, -1, 0] : Space) 0 6 0 13 15 15 (1/6) (5/6) 0 (2/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_1, rv10XIX_2, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_1, rv10XIX_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_1, rv10XIX_2])
    · exact cross_mem rv10XIX_1 rv10XIX_2 (!₂[1, -1, 0] : Space) 0 6 1 13 15 15 (1/2) (1/2) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_1, rv10XIX_2, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_1, rv10XIX_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_1, rv10XIX_2])
    · exact cross_mem rv10XIX_1 rv10XIX_2 (!₂[1, -1, 0] : Space) 0 6 8 13 15 15 (5/6) (1/6) 0 (2/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_1, rv10XIX_2, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_1, rv10XIX_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_1, rv10XIX_2])
    · exact cross_mem rv10XIX_1 rv10XIX_2 (!₂[1, -1, 0] : Space) 0 6 10 11 13 13 (1/3) (2/3) 0 (2/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_1, rv10XIX_2, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_1, rv10XIX_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_1, rv10XIX_2])
    · exact cross_mem rv10XIX_1 rv10XIX_2 (!₂[1, -1, 0] : Space) 0 6 14 11 12 15 (1/7) (4/7) (2/7) (4/7) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_1, rv10XIX_2, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_1, rv10XIX_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_1, rv10XIX_2])
    · exact cross_mem rv10XIX_1 rv10XIX_2 (!₂[1, -1, 0] : Space) 0 6 16 11 13 15 (1/9) (1/3) (5/9) (4/9) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_1, rv10XIX_2, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_1, rv10XIX_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_1, rv10XIX_2])
    · exact cross_mem rv10XIX_1 rv10XIX_2 (!₂[1, -1, 0] : Space) 0 6 17 11 15 15 (1/7) (6/7) 0 (4/7) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_1, rv10XIX_2, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_1, rv10XIX_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_1, rv10XIX_2])
    · exact cross_mem rv10XIX_1 rv10XIX_2 (!₂[1, -1, 0] : Space) 0 7 0 11 14 15 (1/12) (1/12) (5/6) (3/4) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_1, rv10XIX_2, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_1, rv10XIX_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_1, rv10XIX_2])
    · exact cross_mem rv10XIX_1 rv10XIX_2 (!₂[1, -1, 0] : Space) 0 7 1 11 12 15 (1/15) (4/15) (2/3) (3/5) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_1, rv10XIX_2, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_1, rv10XIX_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_1, rv10XIX_2])
    · exact cross_mem rv10XIX_1 rv10XIX_2 (!₂[1, -1, 0] : Space) 0 7 8 11 13 14 (1/20) (4/5) (3/20) (3/4) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_1, rv10XIX_2, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_1, rv10XIX_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_1, rv10XIX_2])
    · exact cross_mem rv10XIX_1 rv10XIX_2 (!₂[1, -1, 0] : Space) 0 7 10 11 13 13 (1/2) (1/2) 0 (3/4) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_1, rv10XIX_2, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_1, rv10XIX_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_1, rv10XIX_2])
    · exact cross_mem rv10XIX_1 rv10XIX_2 (!₂[1, -1, 0] : Space) 0 7 14 11 12 14 (1/3) (4/9) (2/9) (2/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_1, rv10XIX_2, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_1, rv10XIX_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_1, rv10XIX_2])
    · exact cross_mem rv10XIX_1 rv10XIX_2 (!₂[1, -1, 0] : Space) 0 7 16 11 13 14 (1/11) (4/11) (6/11) (6/11) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_1, rv10XIX_2, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_1, rv10XIX_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_1, rv10XIX_2])
    · exact cross_mem rv10XIX_1 rv10XIX_2 (!₂[1, -1, 0] : Space) 0 7 17 11 14 15 (1/9) (4/9) (4/9) (2/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_1, rv10XIX_2, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_1, rv10XIX_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_1, rv10XIX_2])
    · exact cross_mem rv10XIX_1 rv10XIX_2 (!₂[1, -1, 0] : Space) 0 9 0 13 15 15 (1/2) (1/2) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_1, rv10XIX_2, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_1, rv10XIX_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_1, rv10XIX_2])
    · exact cross_mem rv10XIX_1 rv10XIX_2 (!₂[1, -1, 0] : Space) 0 9 1 13 15 15 (5/6) (1/6) 0 (1/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_1, rv10XIX_2, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_1, rv10XIX_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_1, rv10XIX_2])
    · exact cross_mem rv10XIX_1 rv10XIX_2 (!₂[1, -1, 0] : Space) 0 9 8 13 13 13 1 0 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_1, rv10XIX_2, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_1, rv10XIX_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_1, rv10XIX_2])
    · exact cross_mem rv10XIX_1 rv10XIX_2 (!₂[1, -1, 0] : Space) 0 9 10 12 13 13 (1/2) (1/2) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_1, rv10XIX_2, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_1, rv10XIX_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_1, rv10XIX_2])
    · exact cross_mem rv10XIX_1 rv10XIX_2 (!₂[1, -1, 0] : Space) 0 9 14 11 12 13 (1/5) (1/5) (3/5) (2/5) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_1, rv10XIX_2, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_1, rv10XIX_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_1, rv10XIX_2])
    · exact cross_mem rv10XIX_1 rv10XIX_2 (!₂[1, -1, 0] : Space) 0 9 16 13 14 14 (6/7) (1/7) 0 (2/7) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_1, rv10XIX_2, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_1, rv10XIX_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_1, rv10XIX_2])
    · exact cross_mem rv10XIX_1 rv10XIX_2 (!₂[1, -1, 0] : Space) 0 9 17 11 13 15 (1/10) (9/20) (9/20) (2/5) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_1, rv10XIX_2, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_1, rv10XIX_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_1, rv10XIX_2])
    · exact cross_mem rv10XIX_1 rv10XIX_2 (!₂[1, -1, 0] : Space) 0 11 0 12 15 15 (1/2) (1/2) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_1, rv10XIX_2, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_1, rv10XIX_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_1, rv10XIX_2])
    · exact cross_mem rv10XIX_1 rv10XIX_2 (!₂[1, -1, 0] : Space) 0 11 1 11 13 13 (1/3) (2/3) 0 (1/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_1, rv10XIX_2, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_1, rv10XIX_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_1, rv10XIX_2])
    · exact cross_mem rv10XIX_1 rv10XIX_2 (!₂[1, -1, 0] : Space) 0 11 8 12 13 13 (1/2) (1/2) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_1, rv10XIX_2, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_1, rv10XIX_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_1, rv10XIX_2])
    · exact cross_mem rv10XIX_1 rv10XIX_2 (!₂[1, -1, 0] : Space) 0 11 10 12 12 12 1 0 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_1, rv10XIX_2, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_1, rv10XIX_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_1, rv10XIX_2])
    · exact cross_mem rv10XIX_1 rv10XIX_2 (!₂[1, -1, 0] : Space) 0 11 14 11 12 12 (1/5) (4/5) 0 (2/5) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_1, rv10XIX_2, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_1, rv10XIX_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_1, rv10XIX_2])
    · exact cross_mem rv10XIX_1 rv10XIX_2 (!₂[1, -1, 0] : Space) 0 11 16 11 13 13 (3/7) (4/7) 0 (2/7) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_1, rv10XIX_2, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_1, rv10XIX_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_1, rv10XIX_2])
    · exact cross_mem rv10XIX_1 rv10XIX_2 (!₂[1, -1, 0] : Space) 0 11 17 11 12 15 (1/5) (2/5) (2/5) (2/5) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_1, rv10XIX_2, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_1, rv10XIX_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_1, rv10XIX_2])
    · exact cross_mem rv10XIX_1 rv10XIX_2 (!₂[1, -1, 0] : Space) 0 12 0 12 14 14 (2/5) (3/5) 0 (3/5) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_1, rv10XIX_2, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_1, rv10XIX_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_1, rv10XIX_2])
    · exact cross_mem rv10XIX_1 rv10XIX_2 (!₂[1, -1, 0] : Space) 0 12 1 11 15 15 (5/7) (2/7) 0 (3/7) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_1, rv10XIX_2, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_1, rv10XIX_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_1, rv10XIX_2])
    · exact cross_mem rv10XIX_1 rv10XIX_2 (!₂[1, -1, 0] : Space) 0 12 8 12 14 14 (4/5) (1/5) 0 (3/5) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_1, rv10XIX_2, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_1, rv10XIX_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_1, rv10XIX_2])
    · exact cross_mem rv10XIX_1 rv10XIX_2 (!₂[1, -1, 0] : Space) 0 12 10 11 12 12 (3/5) (2/5) 0 (3/5) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_1, rv10XIX_2, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_1, rv10XIX_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_1, rv10XIX_2])
    · exact cross_mem rv10XIX_1 rv10XIX_2 (!₂[1, -1, 0] : Space) 0 12 14 11 11 11 1 0 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_1, rv10XIX_2, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_1, rv10XIX_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_1, rv10XIX_2])
    · exact cross_mem rv10XIX_1 rv10XIX_2 (!₂[1, -1, 0] : Space) 0 12 16 11 14 14 (3/4) (1/4) 0 (3/8) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_1, rv10XIX_2, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_1, rv10XIX_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_1, rv10XIX_2])
    · exact cross_mem rv10XIX_1 rv10XIX_2 (!₂[1, -1, 0] : Space) 0 12 17 11 14 14 (1/2) (1/2) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_1, rv10XIX_2, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_1, rv10XIX_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_1, rv10XIX_2])
    · exact cross_mem rv10XIX_1 rv10XIX_2 (!₂[1, -1, 0] : Space) 0 13 0 13 14 14 (2/7) (5/7) 0 (5/7) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_1, rv10XIX_2, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_1, rv10XIX_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_1, rv10XIX_2])
    · exact cross_mem rv10XIX_1 rv10XIX_2 (!₂[1, -1, 0] : Space) 0 13 1 11 12 14 (1/9) (10/27) (14/27) (5/9) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_1, rv10XIX_2, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_1, rv10XIX_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_1, rv10XIX_2])
    · exact cross_mem rv10XIX_1 rv10XIX_2 (!₂[1, -1, 0] : Space) 0 13 8 11 12 15 (1/21) (13/21) (1/3) (5/7) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_1, rv10XIX_2, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_1, rv10XIX_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_1, rv10XIX_2])
    · exact cross_mem rv10XIX_1 rv10XIX_2 (!₂[1, -1, 0] : Space) 0 13 10 11 13 13 (5/7) (2/7) 0 (5/7) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_1, rv10XIX_2, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_1, rv10XIX_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_1, rv10XIX_2])
    · exact cross_mem rv10XIX_1 rv10XIX_2 (!₂[1, -1, 0] : Space) 0 13 14 11 14 14 (7/8) (1/8) 0 (5/8) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_1, rv10XIX_2, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_1, rv10XIX_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_1, rv10XIX_2])
    · exact cross_mem rv10XIX_1 rv10XIX_2 (!₂[1, -1, 0] : Space) 0 13 16 11 14 14 (1/2) (1/2) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_1, rv10XIX_2, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_1, rv10XIX_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_1, rv10XIX_2])
    · exact cross_mem rv10XIX_1 rv10XIX_2 (!₂[1, -1, 0] : Space) 0 13 17 11 14 14 (1/4) (3/4) 0 (5/8) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_1, rv10XIX_2, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_1, rv10XIX_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_1, rv10XIX_2])
    · exact cross_mem rv10XIX_1 rv10XIX_2 (!₂[1, -1, 0] : Space) 0 15 0 14 15 15 (3/5) (2/5) 0 (3/5) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_1, rv10XIX_2, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_1, rv10XIX_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_1, rv10XIX_2])
    · exact cross_mem rv10XIX_1 rv10XIX_2 (!₂[1, -1, 0] : Space) 0 15 1 11 13 14 (1/35) (6/35) (4/5) (3/7) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_1, rv10XIX_2, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_1, rv10XIX_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_1, rv10XIX_2])
    · exact cross_mem rv10XIX_1 rv10XIX_2 (!₂[1, -1, 0] : Space) 0 15 8 11 12 15 (1/5) (1/5) (3/5) (3/5) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_1, rv10XIX_2, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_1, rv10XIX_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_1, rv10XIX_2])
    · exact cross_mem rv10XIX_1 rv10XIX_2 (!₂[1, -1, 0] : Space) 0 15 10 11 15 15 (3/5) (2/5) 0 (3/5) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_1, rv10XIX_2, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_1, rv10XIX_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_1, rv10XIX_2])
    · exact cross_mem rv10XIX_1 rv10XIX_2 (!₂[1, -1, 0] : Space) 0 15 14 11 14 14 (1/2) (1/2) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_1, rv10XIX_2, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_1, rv10XIX_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_1, rv10XIX_2])
    · exact cross_mem rv10XIX_1 rv10XIX_2 (!₂[1, -1, 0] : Space) 0 15 16 11 14 14 (1/8) (7/8) 0 (3/8) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_1, rv10XIX_2, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_1, rv10XIX_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_1, rv10XIX_2])
    · exact cross_mem rv10XIX_1 rv10XIX_2 (!₂[1, -1, 0] : Space) 0 15 17 14 14 14 1 0 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XIX_1, rv10XIX_2, lin3_apply, lin3_neg]) (by norm_num [rv10XIX_1, rv10XIX_2, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XIX_1, rv10XIX_2])

theorem rc10XIX : truncOct ∩ p7cone 0 1 (-1) = truncOct ∩ {z | 0 ≤ inner ℝ (!₂[0, 1, -1] : Space) z} ∩ {z | inner ℝ (!₂[1, -1, 0] : Space) z ≤ 0} := by
  simp only [p7cone, ← inter_assoc]

/-- 10-XIX: the piece is the hull of its 16 corners -/
theorem area3_10XIX_hull : truncOct ∩ p7cone 0 1 (-1) = convexHull ℝ (Set.range rv10XIX_2) := by
  rw [rc10XIX, rp10XIX, rs10XIX_1, rs10XIX_2]

set_option maxHeartbeats 8000000 in
/-- **Goldberg's row of 10-XIX**: 16 corners, 10 faces, 24 edges, formula 1630-(16) -/
theorem area3_10XIX_row :
    Octahedra.FaceData (truncOct ∩ p7cone 0 1 (-1)) 16 10 24 [(6, 1), (5, 6), (4, 3), (3, 0)] [(3, 16)] := by
  refine faceData_of_slack ![!₂[(-2), 1, 0], !₂[(-2), 0, (-1)], !₂[1, 2, 0], !₂[0, 2, 1], !₂[0, 2, (-1)], !₂[(-1), 2, 0], !₂[0, 1, (-2)], !₂[(-1), 0, (-2)], !₂[(-2), (-1/2), (-1/2)], !₂[(-2), (1/2), (1/2)], !₂[0, (3/2), (3/2)], !₂[(-1), (-1), (-1)], !₂[(-1/2), (-1/2), (-2)], !₂[(1/2), (1/2), (-2)], !₂[1, 1, 1], !₂[(3/2), (3/2), 0]]
    ![(!₂[(-1), (-1), (-1)], 3), (!₂[(-1), 0, 0], 2), (!₂[(-1), 1, (-1)], 3), (!₂[(-1), 1, 1], 3), (!₂[0, (-1), 1], 0), (!₂[0, 0, (-1)], 2), (!₂[0, 1, 0], 2), (!₂[1, (-1), 0], 0), (!₂[1, 1, (-1)], 3), (!₂[1, 1, 1], 3)]
    ![![false, true, true, true, false, false, false, false, false, false], ![true, true, true, false, false, false, false, false, false, false], ![false, false, false, false, false, false, true, false, true, true], ![false, false, false, true, false, false, true, false, false, true], ![false, false, true, false, false, false, true, false, true, false], ![false, false, true, true, false, false, true, false, false, false], ![false, false, true, false, false, true, false, false, true, false], ![true, false, true, false, false, true, false, false, false, false], ![true, true, false, false, true, false, false, false, false, false], ![false, true, false, true, true, false, false, false, false, false], ![false, false, false, true, true, false, false, false, false, true], ![true, false, false, false, true, false, false, true, false, false], ![true, false, false, false, false, true, false, true, false, false], ![false, false, false, false, false, true, false, true, true, false], ![false, false, false, false, true, false, false, true, false, true], ![false, false, false, false, false, false, false, true, true, true]]
    ![![2, 0, 0, 0, 1, 2, 1, 3, 4, 4], ![0, 0, 0, 2, 1, 1, 2, 2, 4, 6], ![6, 3, 2, 2, 2, 2, 0, 1, 0, 0], ![6, 2, 2, 0, 1, 3, 0, 2, 2, 0], ![4, 2, 0, 2, 3, 1, 0, 2, 0, 2], ![4, 1, 0, 0, 2, 2, 0, 3, 2, 2], ![2, 2, 0, 4, 3, 0, 1, 1, 0, 4], ![0, 1, 0, 4, 2, 0, 2, 1, 2, 6], ![0, 0, 1, 2, 0, (3/2), (5/2), (3/2), 5, 6], ![2, 0, 1, 0, 0, (5/2), (3/2), (5/2), 5, 4], ![6, 2, 3, 0, 0, (7/2), (1/2), (3/2), 3, 0], ![0, 1, 2, 4, 0, 1, 3, 0, 4, 6], ![0, (3/2), 1, 5, (3/2), 0, (5/2), 0, 2, 6], ![2, (5/2), 1, 5, (5/2), 0, (3/2), 0, 0, 4], ![6, 3, 4, 2, 0, 3, 1, 0, 2, 0], ![6, (7/2), 3, 3, (3/2), 2, (1/2), 0, 0, 0]]
    ![(1, 7, 8, 2, 1), (0, 1, 8, 2, 3), (0, 1, 4, 1, 3), (0, 5, 3, 2, 1), (8, 9, 10, 1, 0), (6, 7, 12, 2, 8), (2, 3, 4, 9, 8), (11, 12, 13, 0, 4), (2, 4, 6, 6, 9), (2, 3, 10, 6, 8)] (area3_10XIX_hull.trans rfl) ?_ (by decide) (by decide) (by decide) (by decide)
  intro i j
  fin_cases i <;> fin_cases j
  · show inner ℝ (!₂[(-1), (-1), (-1)] : Space) (!₂[(-2), 1, 0] : Space) + 2 = 3 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 0, 0] : Space) (!₂[(-2), 1, 0] : Space) + 0 = 2 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), 1, (-1)] : Space) (!₂[(-2), 1, 0] : Space) + 0 = 3 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), 1, 1] : Space) (!₂[(-2), 1, 0] : Space) + 0 = 3 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[0, (-1), 1] : Space) (!₂[(-2), 1, 0] : Space) + 1 = 0 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 0, (-1)] : Space) (!₂[(-2), 1, 0] : Space) + 2 = 2 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 1, 0] : Space) (!₂[(-2), 1, 0] : Space) + 1 = 2 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 0] : Space) (!₂[(-2), 1, 0] : Space) + 3 = 0 ∧ (0:ℝ) < 3
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 1, (-1)] : Space) (!₂[(-2), 1, 0] : Space) + 4 = 3 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 1, 1] : Space) (!₂[(-2), 1, 0] : Space) + 4 = 3 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-1), (-1)] : Space) (!₂[(-2), 0, (-1)] : Space) + 0 = 3 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), 0, 0] : Space) (!₂[(-2), 0, (-1)] : Space) + 0 = 2 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), 1, (-1)] : Space) (!₂[(-2), 0, (-1)] : Space) + 0 = 3 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), 1, 1] : Space) (!₂[(-2), 0, (-1)] : Space) + 2 = 3 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-1), 1] : Space) (!₂[(-2), 0, (-1)] : Space) + 1 = 0 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 0, (-1)] : Space) (!₂[(-2), 0, (-1)] : Space) + 1 = 2 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 1, 0] : Space) (!₂[(-2), 0, (-1)] : Space) + 2 = 2 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 0] : Space) (!₂[(-2), 0, (-1)] : Space) + 2 = 0 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 1, (-1)] : Space) (!₂[(-2), 0, (-1)] : Space) + 4 = 3 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 1, 1] : Space) (!₂[(-2), 0, (-1)] : Space) + 6 = 3 ∧ (0:ℝ) < 6
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-1), (-1)] : Space) (!₂[1, 2, 0] : Space) + 6 = 3 ∧ (0:ℝ) < 6
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 0, 0] : Space) (!₂[1, 2, 0] : Space) + 3 = 2 ∧ (0:ℝ) < 3
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, (-1)] : Space) (!₂[1, 2, 0] : Space) + 2 = 3 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, 1] : Space) (!₂[1, 2, 0] : Space) + 2 = 3 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-1), 1] : Space) (!₂[1, 2, 0] : Space) + 2 = 0 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 0, (-1)] : Space) (!₂[1, 2, 0] : Space) + 2 = 2 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 1, 0] : Space) (!₂[1, 2, 0] : Space) + 0 = 2 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, (-1), 0] : Space) (!₂[1, 2, 0] : Space) + 1 = 0 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 1, (-1)] : Space) (!₂[1, 2, 0] : Space) + 0 = 3 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, 1, 1] : Space) (!₂[1, 2, 0] : Space) + 0 = 3 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), (-1), (-1)] : Space) (!₂[0, 2, 1] : Space) + 6 = 3 ∧ (0:ℝ) < 6
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 0, 0] : Space) (!₂[0, 2, 1] : Space) + 2 = 2 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, (-1)] : Space) (!₂[0, 2, 1] : Space) + 2 = 3 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, 1] : Space) (!₂[0, 2, 1] : Space) + 0 = 3 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[0, (-1), 1] : Space) (!₂[0, 2, 1] : Space) + 1 = 0 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 0, (-1)] : Space) (!₂[0, 2, 1] : Space) + 3 = 2 ∧ (0:ℝ) < 3
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 1, 0] : Space) (!₂[0, 2, 1] : Space) + 0 = 2 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, (-1), 0] : Space) (!₂[0, 2, 1] : Space) + 2 = 0 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 1, (-1)] : Space) (!₂[0, 2, 1] : Space) + 2 = 3 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 1, 1] : Space) (!₂[0, 2, 1] : Space) + 0 = 3 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), (-1), (-1)] : Space) (!₂[0, 2, (-1)] : Space) + 4 = 3 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 0, 0] : Space) (!₂[0, 2, (-1)] : Space) + 2 = 2 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, (-1)] : Space) (!₂[0, 2, (-1)] : Space) + 0 = 3 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), 1, 1] : Space) (!₂[0, 2, (-1)] : Space) + 2 = 3 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-1), 1] : Space) (!₂[0, 2, (-1)] : Space) + 3 = 0 ∧ (0:ℝ) < 3
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 0, (-1)] : Space) (!₂[0, 2, (-1)] : Space) + 1 = 2 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 1, 0] : Space) (!₂[0, 2, (-1)] : Space) + 0 = 2 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, (-1), 0] : Space) (!₂[0, 2, (-1)] : Space) + 2 = 0 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 1, (-1)] : Space) (!₂[0, 2, (-1)] : Space) + 0 = 3 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, 1, 1] : Space) (!₂[0, 2, (-1)] : Space) + 2 = 3 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-1), (-1)] : Space) (!₂[(-1), 2, 0] : Space) + 4 = 3 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 0, 0] : Space) (!₂[(-1), 2, 0] : Space) + 1 = 2 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, (-1)] : Space) (!₂[(-1), 2, 0] : Space) + 0 = 3 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), 1, 1] : Space) (!₂[(-1), 2, 0] : Space) + 0 = 3 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[0, (-1), 1] : Space) (!₂[(-1), 2, 0] : Space) + 2 = 0 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 0, (-1)] : Space) (!₂[(-1), 2, 0] : Space) + 2 = 2 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 1, 0] : Space) (!₂[(-1), 2, 0] : Space) + 0 = 2 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, (-1), 0] : Space) (!₂[(-1), 2, 0] : Space) + 3 = 0 ∧ (0:ℝ) < 3
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 1, (-1)] : Space) (!₂[(-1), 2, 0] : Space) + 2 = 3 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 1, 1] : Space) (!₂[(-1), 2, 0] : Space) + 2 = 3 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-1), (-1)] : Space) (!₂[0, 1, (-2)] : Space) + 2 = 3 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 0, 0] : Space) (!₂[0, 1, (-2)] : Space) + 2 = 2 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, (-1)] : Space) (!₂[0, 1, (-2)] : Space) + 0 = 3 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), 1, 1] : Space) (!₂[0, 1, (-2)] : Space) + 4 = 3 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-1), 1] : Space) (!₂[0, 1, (-2)] : Space) + 3 = 0 ∧ (0:ℝ) < 3
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 0, (-1)] : Space) (!₂[0, 1, (-2)] : Space) + 0 = 2 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[0, 1, 0] : Space) (!₂[0, 1, (-2)] : Space) + 1 = 2 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 0] : Space) (!₂[0, 1, (-2)] : Space) + 1 = 0 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 1, (-1)] : Space) (!₂[0, 1, (-2)] : Space) + 0 = 3 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, 1, 1] : Space) (!₂[0, 1, (-2)] : Space) + 4 = 3 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-1), (-1)] : Space) (!₂[(-1), 0, (-2)] : Space) + 0 = 3 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), 0, 0] : Space) (!₂[(-1), 0, (-2)] : Space) + 1 = 2 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, (-1)] : Space) (!₂[(-1), 0, (-2)] : Space) + 0 = 3 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), 1, 1] : Space) (!₂[(-1), 0, (-2)] : Space) + 4 = 3 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-1), 1] : Space) (!₂[(-1), 0, (-2)] : Space) + 2 = 0 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 0, (-1)] : Space) (!₂[(-1), 0, (-2)] : Space) + 0 = 2 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[0, 1, 0] : Space) (!₂[(-1), 0, (-2)] : Space) + 2 = 2 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 0] : Space) (!₂[(-1), 0, (-2)] : Space) + 1 = 0 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 1, (-1)] : Space) (!₂[(-1), 0, (-2)] : Space) + 2 = 3 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 1, 1] : Space) (!₂[(-1), 0, (-2)] : Space) + 6 = 3 ∧ (0:ℝ) < 6
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-1), (-1)] : Space) (!₂[(-2), (-1/2), (-1/2)] : Space) + 0 = 3 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), 0, 0] : Space) (!₂[(-2), (-1/2), (-1/2)] : Space) + 0 = 2 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), 1, (-1)] : Space) (!₂[(-2), (-1/2), (-1/2)] : Space) + 1 = 3 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, 1] : Space) (!₂[(-2), (-1/2), (-1/2)] : Space) + 2 = 3 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-1), 1] : Space) (!₂[(-2), (-1/2), (-1/2)] : Space) + 0 = 0 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[0, 0, (-1)] : Space) (!₂[(-2), (-1/2), (-1/2)] : Space) + (3/2) = 2 ∧ (0:ℝ) < (3/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 1, 0] : Space) (!₂[(-2), (-1/2), (-1/2)] : Space) + (5/2) = 2 ∧ (0:ℝ) < (5/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 0] : Space) (!₂[(-2), (-1/2), (-1/2)] : Space) + (3/2) = 0 ∧ (0:ℝ) < (3/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 1, (-1)] : Space) (!₂[(-2), (-1/2), (-1/2)] : Space) + 5 = 3 ∧ (0:ℝ) < 5
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 1, 1] : Space) (!₂[(-2), (-1/2), (-1/2)] : Space) + 6 = 3 ∧ (0:ℝ) < 6
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-1), (-1)] : Space) (!₂[(-2), (1/2), (1/2)] : Space) + 2 = 3 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 0, 0] : Space) (!₂[(-2), (1/2), (1/2)] : Space) + 0 = 2 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), 1, (-1)] : Space) (!₂[(-2), (1/2), (1/2)] : Space) + 1 = 3 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, 1] : Space) (!₂[(-2), (1/2), (1/2)] : Space) + 0 = 3 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[0, (-1), 1] : Space) (!₂[(-2), (1/2), (1/2)] : Space) + 0 = 0 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[0, 0, (-1)] : Space) (!₂[(-2), (1/2), (1/2)] : Space) + (5/2) = 2 ∧ (0:ℝ) < (5/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 1, 0] : Space) (!₂[(-2), (1/2), (1/2)] : Space) + (3/2) = 2 ∧ (0:ℝ) < (3/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 0] : Space) (!₂[(-2), (1/2), (1/2)] : Space) + (5/2) = 0 ∧ (0:ℝ) < (5/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 1, (-1)] : Space) (!₂[(-2), (1/2), (1/2)] : Space) + 5 = 3 ∧ (0:ℝ) < 5
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 1, 1] : Space) (!₂[(-2), (1/2), (1/2)] : Space) + 4 = 3 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-1), (-1)] : Space) (!₂[0, (3/2), (3/2)] : Space) + 6 = 3 ∧ (0:ℝ) < 6
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 0, 0] : Space) (!₂[0, (3/2), (3/2)] : Space) + 2 = 2 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, (-1)] : Space) (!₂[0, (3/2), (3/2)] : Space) + 3 = 3 ∧ (0:ℝ) < 3
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, 1] : Space) (!₂[0, (3/2), (3/2)] : Space) + 0 = 3 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[0, (-1), 1] : Space) (!₂[0, (3/2), (3/2)] : Space) + 0 = 0 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[0, 0, (-1)] : Space) (!₂[0, (3/2), (3/2)] : Space) + (7/2) = 2 ∧ (0:ℝ) < (7/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 1, 0] : Space) (!₂[0, (3/2), (3/2)] : Space) + (1/2) = 2 ∧ (0:ℝ) < (1/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 0] : Space) (!₂[0, (3/2), (3/2)] : Space) + (3/2) = 0 ∧ (0:ℝ) < (3/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 1, (-1)] : Space) (!₂[0, (3/2), (3/2)] : Space) + 3 = 3 ∧ (0:ℝ) < 3
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 1, 1] : Space) (!₂[0, (3/2), (3/2)] : Space) + 0 = 3 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), (-1), (-1)] : Space) (!₂[(-1), (-1), (-1)] : Space) + 0 = 3 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), 0, 0] : Space) (!₂[(-1), (-1), (-1)] : Space) + 1 = 2 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, (-1)] : Space) (!₂[(-1), (-1), (-1)] : Space) + 2 = 3 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, 1] : Space) (!₂[(-1), (-1), (-1)] : Space) + 4 = 3 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-1), 1] : Space) (!₂[(-1), (-1), (-1)] : Space) + 0 = 0 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[0, 0, (-1)] : Space) (!₂[(-1), (-1), (-1)] : Space) + 1 = 2 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 1, 0] : Space) (!₂[(-1), (-1), (-1)] : Space) + 3 = 2 ∧ (0:ℝ) < 3
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 0] : Space) (!₂[(-1), (-1), (-1)] : Space) + 0 = 0 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, 1, (-1)] : Space) (!₂[(-1), (-1), (-1)] : Space) + 4 = 3 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 1, 1] : Space) (!₂[(-1), (-1), (-1)] : Space) + 6 = 3 ∧ (0:ℝ) < 6
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-1), (-1)] : Space) (!₂[(-1/2), (-1/2), (-2)] : Space) + 0 = 3 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), 0, 0] : Space) (!₂[(-1/2), (-1/2), (-2)] : Space) + (3/2) = 2 ∧ (0:ℝ) < (3/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, (-1)] : Space) (!₂[(-1/2), (-1/2), (-2)] : Space) + 1 = 3 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, 1] : Space) (!₂[(-1/2), (-1/2), (-2)] : Space) + 5 = 3 ∧ (0:ℝ) < 5
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-1), 1] : Space) (!₂[(-1/2), (-1/2), (-2)] : Space) + (3/2) = 0 ∧ (0:ℝ) < (3/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 0, (-1)] : Space) (!₂[(-1/2), (-1/2), (-2)] : Space) + 0 = 2 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[0, 1, 0] : Space) (!₂[(-1/2), (-1/2), (-2)] : Space) + (5/2) = 2 ∧ (0:ℝ) < (5/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 0] : Space) (!₂[(-1/2), (-1/2), (-2)] : Space) + 0 = 0 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, 1, (-1)] : Space) (!₂[(-1/2), (-1/2), (-2)] : Space) + 2 = 3 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 1, 1] : Space) (!₂[(-1/2), (-1/2), (-2)] : Space) + 6 = 3 ∧ (0:ℝ) < 6
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-1), (-1)] : Space) (!₂[(1/2), (1/2), (-2)] : Space) + 2 = 3 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 0, 0] : Space) (!₂[(1/2), (1/2), (-2)] : Space) + (5/2) = 2 ∧ (0:ℝ) < (5/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, (-1)] : Space) (!₂[(1/2), (1/2), (-2)] : Space) + 1 = 3 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, 1] : Space) (!₂[(1/2), (1/2), (-2)] : Space) + 5 = 3 ∧ (0:ℝ) < 5
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-1), 1] : Space) (!₂[(1/2), (1/2), (-2)] : Space) + (5/2) = 0 ∧ (0:ℝ) < (5/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 0, (-1)] : Space) (!₂[(1/2), (1/2), (-2)] : Space) + 0 = 2 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[0, 1, 0] : Space) (!₂[(1/2), (1/2), (-2)] : Space) + (3/2) = 2 ∧ (0:ℝ) < (3/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 0] : Space) (!₂[(1/2), (1/2), (-2)] : Space) + 0 = 0 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, 1, (-1)] : Space) (!₂[(1/2), (1/2), (-2)] : Space) + 0 = 3 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, 1, 1] : Space) (!₂[(1/2), (1/2), (-2)] : Space) + 4 = 3 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-1), (-1)] : Space) (!₂[1, 1, 1] : Space) + 6 = 3 ∧ (0:ℝ) < 6
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 0, 0] : Space) (!₂[1, 1, 1] : Space) + 3 = 2 ∧ (0:ℝ) < 3
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, (-1)] : Space) (!₂[1, 1, 1] : Space) + 4 = 3 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, 1] : Space) (!₂[1, 1, 1] : Space) + 2 = 3 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-1), 1] : Space) (!₂[1, 1, 1] : Space) + 0 = 0 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[0, 0, (-1)] : Space) (!₂[1, 1, 1] : Space) + 3 = 2 ∧ (0:ℝ) < 3
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 1, 0] : Space) (!₂[1, 1, 1] : Space) + 1 = 2 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 0] : Space) (!₂[1, 1, 1] : Space) + 0 = 0 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, 1, (-1)] : Space) (!₂[1, 1, 1] : Space) + 2 = 3 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 1, 1] : Space) (!₂[1, 1, 1] : Space) + 0 = 3 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), (-1), (-1)] : Space) (!₂[(3/2), (3/2), 0] : Space) + 6 = 3 ∧ (0:ℝ) < 6
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 0, 0] : Space) (!₂[(3/2), (3/2), 0] : Space) + (7/2) = 2 ∧ (0:ℝ) < (7/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, (-1)] : Space) (!₂[(3/2), (3/2), 0] : Space) + 3 = 3 ∧ (0:ℝ) < 3
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, 1] : Space) (!₂[(3/2), (3/2), 0] : Space) + 3 = 3 ∧ (0:ℝ) < 3
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-1), 1] : Space) (!₂[(3/2), (3/2), 0] : Space) + (3/2) = 0 ∧ (0:ℝ) < (3/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 0, (-1)] : Space) (!₂[(3/2), (3/2), 0] : Space) + 2 = 2 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 1, 0] : Space) (!₂[(3/2), (3/2), 0] : Space) + (1/2) = 2 ∧ (0:ℝ) < (1/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 0] : Space) (!₂[(3/2), (3/2), 0] : Space) + 0 = 0 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, 1, (-1)] : Space) (!₂[(3/2), (3/2), 0] : Space) + 0 = 3 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, 1, 1] : Space) (!₂[(3/2), (3/2), 0] : Space) + 0 = 3 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩

#print axioms area3_10XIX_row

end GoldbergRevisited
