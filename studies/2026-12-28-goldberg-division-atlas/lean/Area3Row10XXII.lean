import Area3Instances
import GoldbergRevisited.P4FamCert
/-!
# Area 3 (29 Dec 2026): Goldberg's row of 10-XXII in Lean

Written by `scripts/area3_gen_rows.py` of the atlas study. The half of the truncated octahedron of `area3_10XXII`.
The piece is proved equal to the convex hull of its listed corners (`area3_10XXII_hull`: the parent cut by one plane at a time,
`hull_cut` of the Part IV library), and the row (corners, faces, edges, faces by number of corners, corners by number of
faces) is `Octahedra.FaceData` by `faceData_of_slack` (`area3_10XXII_row`). With Claude (Anthropic).
-/
namespace GoldbergRevisited
open Set

noncomputable def rv10XXII_0 : Fin 24 → Space := ![!₂[2, 1, 0], !₂[2, 0, 1], !₂[2, 0, (-1)], !₂[2, (-1), 0], !₂[(-2), 1, 0], !₂[(-2), 0, 1], !₂[(-2), 0, (-1)], !₂[(-2), (-1), 0], !₂[1, 2, 0], !₂[0, 2, 1], !₂[0, 2, (-1)], !₂[(-1), 2, 0], !₂[1, (-2), 0], !₂[0, (-2), 1], !₂[0, (-2), (-1)], !₂[(-1), (-2), 0], !₂[1, 0, 2], !₂[0, 1, 2], !₂[0, (-1), 2], !₂[(-1), 0, 2], !₂[1, 0, (-2)], !₂[0, 1, (-2)], !₂[0, (-1), (-2)], !₂[(-1), 0, (-2)]]

theorem rp10XXII : truncOct = convexHull ℝ (Set.range rv10XXII_0) := by
  simp only [truncOct, toPts, rv10XXII_0, Matrix.range_cons, Matrix.range_empty, Set.union_empty, Set.singleton_union]

noncomputable def rv10XXII_1 : Fin 16 → Space := ![!₂[2, 0, (-1)], !₂[2, (-1), 0], !₂[(-2), 1, 0], !₂[(-2), 0, 1], !₂[(-2), 0, (-1)], !₂[(-2), (-1), 0], !₂[1, (-2), 0], !₂[0, (-2), 1], !₂[0, (-2), (-1)], !₂[(-1), (-2), 0], !₂[1, 0, (-2)], !₂[0, 1, (-2)], !₂[0, (-1), (-2)], !₂[(-1), 0, (-2)], !₂[0, (-3/2), (3/2)], !₂[0, (3/2), (-3/2)]]

set_option maxHeartbeats 8000000 in
/-- 24 corners cut by `!₂[1, 2, 2] · z ≤ 0`: 16 corners (140 crossing segments) -/
theorem rs10XXII_1 : convexHull ℝ (Set.range rv10XXII_0) ∩ {z | inner ℝ (!₂[1, 2, 2] : Space) z ≤ 0} = convexHull ℝ (Set.range rv10XXII_1) := by
  refine hull_cut_le rv10XXII_0 rv10XXII_1 _ _ (hull_cut rv10XXII_0 rv10XXII_1 (!₂[1, 2, 2] : Space) 0 ![false, false, true, true, true, true, true, true, false, false, false, false, true, true, true, true, false, false, false, false, true, true, true, true] ?_ ?_ ?_ ?_ ?_)
  · intro i; fin_cases i <;> norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]
  · intro i; fin_cases i <;> norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]
  · intro k; fin_cases k
    · exact ⟨mem_hull_two rv10XXII_0 2 2 0 (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XXII_0, rv10XXII_1]), by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv10XXII_0 3 3 0 (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XXII_0, rv10XXII_1]), by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv10XXII_0 4 4 0 (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XXII_0, rv10XXII_1]), by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv10XXII_0 5 5 0 (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XXII_0, rv10XXII_1]), by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv10XXII_0 6 6 0 (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XXII_0, rv10XXII_1]), by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv10XXII_0 7 7 0 (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XXII_0, rv10XXII_1]), by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv10XXII_0 12 12 0 (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XXII_0, rv10XXII_1]), by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv10XXII_0 13 13 0 (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XXII_0, rv10XXII_1]), by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv10XXII_0 14 14 0 (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XXII_0, rv10XXII_1]), by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv10XXII_0 15 15 0 (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XXII_0, rv10XXII_1]), by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv10XXII_0 20 20 0 (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XXII_0, rv10XXII_1]), by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv10XXII_0 21 21 0 (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XXII_0, rv10XXII_1]), by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv10XXII_0 22 22 0 (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XXII_0, rv10XXII_1]), by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv10XXII_0 23 23 0 (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XXII_0, rv10XXII_1]), by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv10XXII_0 13 18 (1/2) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XXII_0, rv10XXII_1]), by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv10XXII_0 21 10 (1/2) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XXII_0, rv10XXII_1]), by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]⟩
  · intro i; fin_cases i
    · intro h; exact absurd h (by decide)
    · intro h; exact absurd h (by decide)
    · intro _; exact mem_hull_three rv10XXII_1 0 0 0 1 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XXII_0, rv10XXII_1])
    · intro _; exact mem_hull_three rv10XXII_1 1 1 1 1 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XXII_0, rv10XXII_1])
    · intro _; exact mem_hull_three rv10XXII_1 2 2 2 1 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XXII_0, rv10XXII_1])
    · intro _; exact mem_hull_three rv10XXII_1 3 3 3 1 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XXII_0, rv10XXII_1])
    · intro _; exact mem_hull_three rv10XXII_1 4 4 4 1 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XXII_0, rv10XXII_1])
    · intro _; exact mem_hull_three rv10XXII_1 5 5 5 1 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XXII_0, rv10XXII_1])
    · intro h; exact absurd h (by decide)
    · intro h; exact absurd h (by decide)
    · intro h; exact absurd h (by decide)
    · intro h; exact absurd h (by decide)
    · intro _; exact mem_hull_three rv10XXII_1 6 6 6 1 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XXII_0, rv10XXII_1])
    · intro _; exact mem_hull_three rv10XXII_1 7 7 7 1 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XXII_0, rv10XXII_1])
    · intro _; exact mem_hull_three rv10XXII_1 8 8 8 1 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XXII_0, rv10XXII_1])
    · intro _; exact mem_hull_three rv10XXII_1 9 9 9 1 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XXII_0, rv10XXII_1])
    · intro h; exact absurd h (by decide)
    · intro h; exact absurd h (by decide)
    · intro h; exact absurd h (by decide)
    · intro h; exact absurd h (by decide)
    · intro _; exact mem_hull_three rv10XXII_1 10 10 10 1 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XXII_0, rv10XXII_1])
    · intro _; exact mem_hull_three rv10XXII_1 11 11 11 1 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XXII_0, rv10XXII_1])
    · intro _; exact mem_hull_three rv10XXII_1 12 12 12 1 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XXII_0, rv10XXII_1])
    · intro _; exact mem_hull_three rv10XXII_1 13 13 13 1 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv10XXII_0, rv10XXII_1])
  · intro i j
    fin_cases i <;> fin_cases j <;> first | (intro hi _; exact absurd hi (by decide)) | (intro _ hj; exact absurd hj (by decide)) | (intro _ _)
    · exact cross_mem rv10XXII_0 rv10XXII_1 (!₂[1, 2, 2] : Space) 0 2 0 0 0 0 1 0 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXII_0, rv10XXII_1])
    · exact cross_mem rv10XXII_0 rv10XXII_1 (!₂[1, 2, 2] : Space) 0 2 1 0 0 0 1 0 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXII_0, rv10XXII_1])
    · exact cross_mem rv10XXII_0 rv10XXII_1 (!₂[1, 2, 2] : Space) 0 2 8 0 0 0 1 0 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXII_0, rv10XXII_1])
    · exact cross_mem rv10XXII_0 rv10XXII_1 (!₂[1, 2, 2] : Space) 0 2 9 0 0 0 1 0 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXII_0, rv10XXII_1])
    · exact cross_mem rv10XXII_0 rv10XXII_1 (!₂[1, 2, 2] : Space) 0 2 10 0 0 0 1 0 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXII_0, rv10XXII_1])
    · exact cross_mem rv10XXII_0 rv10XXII_1 (!₂[1, 2, 2] : Space) 0 2 11 0 0 0 1 0 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXII_0, rv10XXII_1])
    · exact cross_mem rv10XXII_0 rv10XXII_1 (!₂[1, 2, 2] : Space) 0 2 16 0 0 0 1 0 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXII_0, rv10XXII_1])
    · exact cross_mem rv10XXII_0 rv10XXII_1 (!₂[1, 2, 2] : Space) 0 2 17 0 0 0 1 0 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXII_0, rv10XXII_1])
    · exact cross_mem rv10XXII_0 rv10XXII_1 (!₂[1, 2, 2] : Space) 0 2 18 0 0 0 1 0 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXII_0, rv10XXII_1])
    · exact cross_mem rv10XXII_0 rv10XXII_1 (!₂[1, 2, 2] : Space) 0 2 19 0 0 0 1 0 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXII_0, rv10XXII_1])
    · exact cross_mem rv10XXII_0 rv10XXII_1 (!₂[1, 2, 2] : Space) 0 3 0 1 1 1 1 0 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXII_0, rv10XXII_1])
    · exact cross_mem rv10XXII_0 rv10XXII_1 (!₂[1, 2, 2] : Space) 0 3 1 1 1 1 1 0 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXII_0, rv10XXII_1])
    · exact cross_mem rv10XXII_0 rv10XXII_1 (!₂[1, 2, 2] : Space) 0 3 8 1 1 1 1 0 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXII_0, rv10XXII_1])
    · exact cross_mem rv10XXII_0 rv10XXII_1 (!₂[1, 2, 2] : Space) 0 3 9 1 1 1 1 0 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXII_0, rv10XXII_1])
    · exact cross_mem rv10XXII_0 rv10XXII_1 (!₂[1, 2, 2] : Space) 0 3 10 1 1 1 1 0 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXII_0, rv10XXII_1])
    · exact cross_mem rv10XXII_0 rv10XXII_1 (!₂[1, 2, 2] : Space) 0 3 11 1 1 1 1 0 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXII_0, rv10XXII_1])
    · exact cross_mem rv10XXII_0 rv10XXII_1 (!₂[1, 2, 2] : Space) 0 3 16 1 1 1 1 0 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXII_0, rv10XXII_1])
    · exact cross_mem rv10XXII_0 rv10XXII_1 (!₂[1, 2, 2] : Space) 0 3 17 1 1 1 1 0 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXII_0, rv10XXII_1])
    · exact cross_mem rv10XXII_0 rv10XXII_1 (!₂[1, 2, 2] : Space) 0 3 18 1 1 1 1 0 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXII_0, rv10XXII_1])
    · exact cross_mem rv10XXII_0 rv10XXII_1 (!₂[1, 2, 2] : Space) 0 3 19 1 1 1 1 0 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXII_0, rv10XXII_1])
    · exact cross_mem rv10XXII_0 rv10XXII_1 (!₂[1, 2, 2] : Space) 0 4 0 2 2 2 1 0 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXII_0, rv10XXII_1])
    · exact cross_mem rv10XXII_0 rv10XXII_1 (!₂[1, 2, 2] : Space) 0 4 1 2 2 2 1 0 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXII_0, rv10XXII_1])
    · exact cross_mem rv10XXII_0 rv10XXII_1 (!₂[1, 2, 2] : Space) 0 4 8 2 2 2 1 0 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXII_0, rv10XXII_1])
    · exact cross_mem rv10XXII_0 rv10XXII_1 (!₂[1, 2, 2] : Space) 0 4 9 2 2 2 1 0 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXII_0, rv10XXII_1])
    · exact cross_mem rv10XXII_0 rv10XXII_1 (!₂[1, 2, 2] : Space) 0 4 10 2 2 2 1 0 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXII_0, rv10XXII_1])
    · exact cross_mem rv10XXII_0 rv10XXII_1 (!₂[1, 2, 2] : Space) 0 4 11 2 2 2 1 0 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXII_0, rv10XXII_1])
    · exact cross_mem rv10XXII_0 rv10XXII_1 (!₂[1, 2, 2] : Space) 0 4 16 2 2 2 1 0 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXII_0, rv10XXII_1])
    · exact cross_mem rv10XXII_0 rv10XXII_1 (!₂[1, 2, 2] : Space) 0 4 17 2 2 2 1 0 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXII_0, rv10XXII_1])
    · exact cross_mem rv10XXII_0 rv10XXII_1 (!₂[1, 2, 2] : Space) 0 4 18 2 2 2 1 0 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXII_0, rv10XXII_1])
    · exact cross_mem rv10XXII_0 rv10XXII_1 (!₂[1, 2, 2] : Space) 0 4 19 2 2 2 1 0 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXII_0, rv10XXII_1])
    · exact cross_mem rv10XXII_0 rv10XXII_1 (!₂[1, 2, 2] : Space) 0 5 0 3 3 3 1 0 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXII_0, rv10XXII_1])
    · exact cross_mem rv10XXII_0 rv10XXII_1 (!₂[1, 2, 2] : Space) 0 5 1 3 3 3 1 0 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXII_0, rv10XXII_1])
    · exact cross_mem rv10XXII_0 rv10XXII_1 (!₂[1, 2, 2] : Space) 0 5 8 3 3 3 1 0 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXII_0, rv10XXII_1])
    · exact cross_mem rv10XXII_0 rv10XXII_1 (!₂[1, 2, 2] : Space) 0 5 9 3 3 3 1 0 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXII_0, rv10XXII_1])
    · exact cross_mem rv10XXII_0 rv10XXII_1 (!₂[1, 2, 2] : Space) 0 5 10 3 3 3 1 0 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXII_0, rv10XXII_1])
    · exact cross_mem rv10XXII_0 rv10XXII_1 (!₂[1, 2, 2] : Space) 0 5 11 3 3 3 1 0 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXII_0, rv10XXII_1])
    · exact cross_mem rv10XXII_0 rv10XXII_1 (!₂[1, 2, 2] : Space) 0 5 16 3 3 3 1 0 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXII_0, rv10XXII_1])
    · exact cross_mem rv10XXII_0 rv10XXII_1 (!₂[1, 2, 2] : Space) 0 5 17 3 3 3 1 0 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXII_0, rv10XXII_1])
    · exact cross_mem rv10XXII_0 rv10XXII_1 (!₂[1, 2, 2] : Space) 0 5 18 3 3 3 1 0 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXII_0, rv10XXII_1])
    · exact cross_mem rv10XXII_0 rv10XXII_1 (!₂[1, 2, 2] : Space) 0 5 19 3 3 3 1 0 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXII_0, rv10XXII_1])
    · exact cross_mem rv10XXII_0 rv10XXII_1 (!₂[1, 2, 2] : Space) 0 6 0 0 2 2 (1/2) (1/2) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXII_0, rv10XXII_1])
    · exact cross_mem rv10XXII_0 rv10XXII_1 (!₂[1, 2, 2] : Space) 0 6 1 0 3 3 (1/2) (1/2) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXII_0, rv10XXII_1])
    · exact cross_mem rv10XXII_0 rv10XXII_1 (!₂[1, 2, 2] : Space) 0 6 8 0 2 15 (2/9) (5/9) (2/9) (4/9) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXII_0, rv10XXII_1])
    · exact cross_mem rv10XXII_0 rv10XXII_1 (!₂[1, 2, 2] : Space) 0 6 9 0 2 2 (1/5) (4/5) 0 (2/5) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXII_0, rv10XXII_1])
    · exact cross_mem rv10XXII_0 rv10XXII_1 (!₂[1, 2, 2] : Space) 0 6 10 2 15 15 (1/3) (2/3) 0 (2/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXII_0, rv10XXII_1])
    · exact cross_mem rv10XXII_0 rv10XXII_1 (!₂[1, 2, 2] : Space) 0 6 11 2 15 15 (5/7) (2/7) 0 (4/7) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXII_0, rv10XXII_1])
    · exact cross_mem rv10XXII_0 rv10XXII_1 (!₂[1, 2, 2] : Space) 0 6 16 0 3 3 (1/3) (2/3) 0 (4/9) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXII_0, rv10XXII_1])
    · exact cross_mem rv10XXII_0 rv10XXII_1 (!₂[1, 2, 2] : Space) 0 6 17 0 2 3 (1/5) (2/5) (2/5) (2/5) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXII_0, rv10XXII_1])
    · exact cross_mem rv10XXII_0 rv10XXII_1 (!₂[1, 2, 2] : Space) 0 6 18 2 14 14 (1/3) (2/3) 0 (2/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXII_0, rv10XXII_1])
    · exact cross_mem rv10XXII_0 rv10XXII_1 (!₂[1, 2, 2] : Space) 0 6 19 0 3 3 (1/7) (6/7) 0 (4/7) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXII_0, rv10XXII_1])
    · exact cross_mem rv10XXII_0 rv10XXII_1 (!₂[1, 2, 2] : Space) 0 7 0 0 3 3 (1/2) (1/2) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXII_0, rv10XXII_1])
    · exact cross_mem rv10XXII_0 rv10XXII_1 (!₂[1, 2, 2] : Space) 0 7 1 1 3 3 (1/2) (1/2) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXII_0, rv10XXII_1])
    · exact cross_mem rv10XXII_0 rv10XXII_1 (!₂[1, 2, 2] : Space) 0 7 8 1 2 2 (1/3) (2/3) 0 (4/9) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXII_0, rv10XXII_1])
    · exact cross_mem rv10XXII_0 rv10XXII_1 (!₂[1, 2, 2] : Space) 0 7 9 0 2 3 (1/5) (1/5) (3/5) (2/5) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXII_0, rv10XXII_1])
    · exact cross_mem rv10XXII_0 rv10XXII_1 (!₂[1, 2, 2] : Space) 0 7 10 3 15 15 (1/3) (2/3) 0 (2/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXII_0, rv10XXII_1])
    · exact cross_mem rv10XXII_0 rv10XXII_1 (!₂[1, 2, 2] : Space) 0 7 11 1 2 2 (1/7) (6/7) 0 (4/7) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXII_0, rv10XXII_1])
    · exact cross_mem rv10XXII_0 rv10XXII_1 (!₂[1, 2, 2] : Space) 0 7 16 0 2 14 (1/36) (13/36) (11/18) (4/9) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXII_0, rv10XXII_1])
    · exact cross_mem rv10XXII_0 rv10XXII_1 (!₂[1, 2, 2] : Space) 0 7 17 1 3 3 (1/5) (4/5) 0 (2/5) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXII_0, rv10XXII_1])
    · exact cross_mem rv10XXII_0 rv10XXII_1 (!₂[1, 2, 2] : Space) 0 7 18 3 14 14 (1/3) (2/3) 0 (2/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXII_0, rv10XXII_1])
    · exact cross_mem rv10XXII_0 rv10XXII_1 (!₂[1, 2, 2] : Space) 0 7 19 3 14 14 (5/7) (2/7) 0 (4/7) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXII_0, rv10XXII_1])
    · exact cross_mem rv10XXII_0 rv10XXII_1 (!₂[1, 2, 2] : Space) 0 12 0 1 2 2 (6/7) (1/7) 0 (3/7) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXII_0, rv10XXII_1])
    · exact cross_mem rv10XXII_0 rv10XXII_1 (!₂[1, 2, 2] : Space) 0 12 1 1 14 14 (5/7) (2/7) 0 (3/7) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXII_0, rv10XXII_1])
    · exact cross_mem rv10XXII_0 rv10XXII_1 (!₂[1, 2, 2] : Space) 0 12 8 1 2 2 (3/4) (1/4) 0 (3/8) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXII_0, rv10XXII_1])
    · exact cross_mem rv10XXII_0 rv10XXII_1 (!₂[1, 2, 2] : Space) 0 12 9 1 3 3 (2/3) (1/3) 0 (1/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXII_0, rv10XXII_1])
    · exact cross_mem rv10XXII_0 rv10XXII_1 (!₂[1, 2, 2] : Space) 0 12 10 0 2 2 (3/5) (2/5) 0 (3/5) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXII_0, rv10XXII_1])
    · exact cross_mem rv10XXII_0 rv10XXII_1 (!₂[1, 2, 2] : Space) 0 12 11 0 3 3 (1/2) (1/2) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXII_0, rv10XXII_1])
    · exact cross_mem rv10XXII_0 rv10XXII_1 (!₂[1, 2, 2] : Space) 0 12 16 1 14 14 (1/2) (1/2) 0 (3/8) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXII_0, rv10XXII_1])
    · exact cross_mem rv10XXII_0 rv10XXII_1 (!₂[1, 2, 2] : Space) 0 12 17 0 14 14 (1/3) (2/3) 0 (1/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXII_0, rv10XXII_1])
    · exact cross_mem rv10XXII_0 rv10XXII_1 (!₂[1, 2, 2] : Space) 0 12 18 1 14 14 (1/5) (4/5) 0 (3/5) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXII_0, rv10XXII_1])
    · exact cross_mem rv10XXII_0 rv10XXII_1 (!₂[1, 2, 2] : Space) 0 12 19 14 15 15 (5/6) (1/6) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXII_0, rv10XXII_1])
    · exact cross_mem rv10XXII_0 rv10XXII_1 (!₂[1, 2, 2] : Space) 0 13 0 0 14 14 (1/3) (2/3) 0 (1/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXII_0, rv10XXII_1])
    · exact cross_mem rv10XXII_0 rv10XXII_1 (!₂[1, 2, 2] : Space) 0 13 1 1 14 14 (1/3) (2/3) 0 (1/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXII_0, rv10XXII_1])
    · exact cross_mem rv10XXII_0 rv10XXII_1 (!₂[1, 2, 2] : Space) 0 13 8 0 2 14 (1/4) (3/28) (9/14) (2/7) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXII_0, rv10XXII_1])
    · exact cross_mem rv10XXII_0 rv10XXII_1 (!₂[1, 2, 2] : Space) 0 13 9 14 15 15 (5/6) (1/6) 0 (1/4) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXII_0, rv10XXII_1])
    · exact cross_mem rv10XXII_0 rv10XXII_1 (!₂[1, 2, 2] : Space) 0 13 10 0 3 3 (1/2) (1/2) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXII_0, rv10XXII_1])
    · exact cross_mem rv10XXII_0 rv10XXII_1 (!₂[1, 2, 2] : Space) 0 13 11 1 3 3 (2/5) (3/5) 0 (2/5) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXII_0, rv10XXII_1])
    · exact cross_mem rv10XXII_0 rv10XXII_1 (!₂[1, 2, 2] : Space) 0 13 16 1 14 14 (1/7) (6/7) 0 (2/7) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXII_0, rv10XXII_1])
    · exact cross_mem rv10XXII_0 rv10XXII_1 (!₂[1, 2, 2] : Space) 0 13 17 14 15 15 (11/12) (1/12) 0 (1/4) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXII_0, rv10XXII_1])
    · exact cross_mem rv10XXII_0 rv10XXII_1 (!₂[1, 2, 2] : Space) 0 13 18 14 14 14 1 0 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXII_0, rv10XXII_1])
    · exact cross_mem rv10XXII_0 rv10XXII_1 (!₂[1, 2, 2] : Space) 0 13 19 3 14 14 (1/5) (4/5) 0 (2/5) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXII_0, rv10XXII_1])
    · exact cross_mem rv10XXII_0 rv10XXII_1 (!₂[1, 2, 2] : Space) 0 14 0 0 1 2 (2/5) (2/5) (1/5) (3/5) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXII_0, rv10XXII_1])
    · exact cross_mem rv10XXII_0 rv10XXII_1 (!₂[1, 2, 2] : Space) 0 14 1 1 3 3 (4/5) (1/5) 0 (3/5) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXII_0, rv10XXII_1])
    · exact cross_mem rv10XXII_0 rv10XXII_1 (!₂[1, 2, 2] : Space) 0 14 8 0 1 2 (5/11) (2/11) (4/11) (6/11) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXII_0, rv10XXII_1])
    · exact cross_mem rv10XXII_0 rv10XXII_1 (!₂[1, 2, 2] : Space) 0 14 9 0 3 3 (1/2) (1/2) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXII_0, rv10XXII_1])
    · exact cross_mem rv10XXII_0 rv10XXII_1 (!₂[1, 2, 2] : Space) 0 14 10 14 15 15 (1/6) (5/6) 0 (3/4) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXII_0, rv10XXII_1])
    · exact cross_mem rv10XXII_0 rv10XXII_1 (!₂[1, 2, 2] : Space) 0 14 11 0 2 2 (1/3) (2/3) 0 (2/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXII_0, rv10XXII_1])
    · exact cross_mem rv10XXII_0 rv10XXII_1 (!₂[1, 2, 2] : Space) 0 14 16 0 2 14 (7/22) (1/22) (7/11) (6/11) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXII_0, rv10XXII_1])
    · exact cross_mem rv10XXII_0 rv10XXII_1 (!₂[1, 2, 2] : Space) 0 14 17 1 3 3 (1/2) (1/2) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXII_0, rv10XXII_1])
    · exact cross_mem rv10XXII_0 rv10XXII_1 (!₂[1, 2, 2] : Space) 0 14 18 14 15 15 (11/12) (1/12) 0 (3/4) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXII_0, rv10XXII_1])
    · exact cross_mem rv10XXII_0 rv10XXII_1 (!₂[1, 2, 2] : Space) 0 14 19 2 14 14 (1/3) (2/3) 0 (2/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXII_0, rv10XXII_1])
    · exact cross_mem rv10XXII_0 rv10XXII_1 (!₂[1, 2, 2] : Space) 0 15 0 1 2 2 (2/3) (1/3) 0 (5/9) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXII_0, rv10XXII_1])
    · exact cross_mem rv10XXII_0 rv10XXII_1 (!₂[1, 2, 2] : Space) 0 15 1 0 2 14 (13/36) (1/36) (11/18) (5/9) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXII_0, rv10XXII_1])
    · exact cross_mem rv10XXII_0 rv10XXII_1 (!₂[1, 2, 2] : Space) 0 15 8 0 3 3 (1/2) (1/2) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXII_0, rv10XXII_1])
    · exact cross_mem rv10XXII_0 rv10XXII_1 (!₂[1, 2, 2] : Space) 0 15 9 0 1 3 (2/11) (2/11) (7/11) (5/11) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXII_0, rv10XXII_1])
    · exact cross_mem rv10XXII_0 rv10XXII_1 (!₂[1, 2, 2] : Space) 0 15 10 0 2 15 (2/7) (3/7) (2/7) (5/7) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXII_0, rv10XXII_1])
    · exact cross_mem rv10XXII_0 rv10XXII_1 (!₂[1, 2, 2] : Space) 0 15 11 1 2 2 (1/4) (3/4) 0 (5/8) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXII_0, rv10XXII_1])
    · exact cross_mem rv10XXII_0 rv10XXII_1 (!₂[1, 2, 2] : Space) 0 15 16 14 15 15 (5/6) (1/6) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXII_0, rv10XXII_1])
    · exact cross_mem rv10XXII_0 rv10XXII_1 (!₂[1, 2, 2] : Space) 0 15 17 0 2 14 (1/22) (7/22) (7/11) (5/11) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXII_0, rv10XXII_1])
    · exact cross_mem rv10XXII_0 rv10XXII_1 (!₂[1, 2, 2] : Space) 0 15 18 3 14 14 (1/7) (6/7) 0 (5/7) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXII_0, rv10XXII_1])
    · exact cross_mem rv10XXII_0 rv10XXII_1 (!₂[1, 2, 2] : Space) 0 15 19 3 14 14 (1/2) (1/2) 0 (5/8) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXII_0, rv10XXII_1])
    · exact cross_mem rv10XXII_0 rv10XXII_1 (!₂[1, 2, 2] : Space) 0 20 0 0 15 15 (5/7) (2/7) 0 (3/7) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXII_0, rv10XXII_1])
    · exact cross_mem rv10XXII_0 rv10XXII_1 (!₂[1, 2, 2] : Space) 0 20 1 0 3 3 (6/7) (1/7) 0 (3/7) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXII_0, rv10XXII_1])
    · exact cross_mem rv10XXII_0 rv10XXII_1 (!₂[1, 2, 2] : Space) 0 20 8 0 15 15 (1/2) (1/2) 0 (3/8) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXII_0, rv10XXII_1])
    · exact cross_mem rv10XXII_0 rv10XXII_1 (!₂[1, 2, 2] : Space) 0 20 9 1 15 15 (1/3) (2/3) 0 (1/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXII_0, rv10XXII_1])
    · exact cross_mem rv10XXII_0 rv10XXII_1 (!₂[1, 2, 2] : Space) 0 20 10 0 15 15 (1/5) (4/5) 0 (3/5) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXII_0, rv10XXII_1])
    · exact cross_mem rv10XXII_0 rv10XXII_1 (!₂[1, 2, 2] : Space) 0 20 11 14 15 15 (1/6) (5/6) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXII_0, rv10XXII_1])
    · exact cross_mem rv10XXII_0 rv10XXII_1 (!₂[1, 2, 2] : Space) 0 20 16 0 3 3 (3/4) (1/4) 0 (3/8) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXII_0, rv10XXII_1])
    · exact cross_mem rv10XXII_0 rv10XXII_1 (!₂[1, 2, 2] : Space) 0 20 17 0 2 2 (2/3) (1/3) 0 (1/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXII_0, rv10XXII_1])
    · exact cross_mem rv10XXII_0 rv10XXII_1 (!₂[1, 2, 2] : Space) 0 20 18 1 3 3 (3/5) (2/5) 0 (3/5) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXII_0, rv10XXII_1])
    · exact cross_mem rv10XXII_0 rv10XXII_1 (!₂[1, 2, 2] : Space) 0 20 19 0 3 3 (1/2) (1/2) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXII_0, rv10XXII_1])
    · exact cross_mem rv10XXII_0 rv10XXII_1 (!₂[1, 2, 2] : Space) 0 21 0 0 15 15 (1/3) (2/3) 0 (1/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXII_0, rv10XXII_1])
    · exact cross_mem rv10XXII_0 rv10XXII_1 (!₂[1, 2, 2] : Space) 0 21 1 1 15 15 (1/3) (2/3) 0 (1/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXII_0, rv10XXII_1])
    · exact cross_mem rv10XXII_0 rv10XXII_1 (!₂[1, 2, 2] : Space) 0 21 8 0 15 15 (1/7) (6/7) 0 (2/7) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXII_0, rv10XXII_1])
    · exact cross_mem rv10XXII_0 rv10XXII_1 (!₂[1, 2, 2] : Space) 0 21 9 14 15 15 (1/12) (11/12) 0 (1/4) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXII_0, rv10XXII_1])
    · exact cross_mem rv10XXII_0 rv10XXII_1 (!₂[1, 2, 2] : Space) 0 21 10 15 15 15 1 0 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXII_0, rv10XXII_1])
    · exact cross_mem rv10XXII_0 rv10XXII_1 (!₂[1, 2, 2] : Space) 0 21 11 2 15 15 (1/5) (4/5) 0 (2/5) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXII_0, rv10XXII_1])
    · exact cross_mem rv10XXII_0 rv10XXII_1 (!₂[1, 2, 2] : Space) 0 21 16 0 2 15 (3/7) (2/7) (2/7) (2/7) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXII_0, rv10XXII_1])
    · exact cross_mem rv10XXII_0 rv10XXII_1 (!₂[1, 2, 2] : Space) 0 21 17 14 15 15 (1/6) (5/6) 0 (1/4) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXII_0, rv10XXII_1])
    · exact cross_mem rv10XXII_0 rv10XXII_1 (!₂[1, 2, 2] : Space) 0 21 18 0 3 3 (1/2) (1/2) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXII_0, rv10XXII_1])
    · exact cross_mem rv10XXII_0 rv10XXII_1 (!₂[1, 2, 2] : Space) 0 21 19 0 2 2 (2/5) (3/5) 0 (2/5) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXII_0, rv10XXII_1])
    · exact cross_mem rv10XXII_0 rv10XXII_1 (!₂[1, 2, 2] : Space) 0 22 0 0 2 2 (4/5) (1/5) 0 (3/5) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXII_0, rv10XXII_1])
    · exact cross_mem rv10XXII_0 rv10XXII_1 (!₂[1, 2, 2] : Space) 0 22 1 0 1 2 (1/5) (3/5) (1/5) (3/5) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXII_0, rv10XXII_1])
    · exact cross_mem rv10XXII_0 rv10XXII_1 (!₂[1, 2, 2] : Space) 0 22 8 0 2 15 (1/2) (5/22) (3/11) (6/11) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXII_0, rv10XXII_1])
    · exact cross_mem rv10XXII_0 rv10XXII_1 (!₂[1, 2, 2] : Space) 0 22 9 0 2 2 (1/2) (1/2) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXII_0, rv10XXII_1])
    · exact cross_mem rv10XXII_0 rv10XXII_1 (!₂[1, 2, 2] : Space) 0 22 10 14 15 15 (1/12) (11/12) 0 (3/4) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXII_0, rv10XXII_1])
    · exact cross_mem rv10XXII_0 rv10XXII_1 (!₂[1, 2, 2] : Space) 0 22 11 3 15 15 (1/3) (2/3) 0 (2/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXII_0, rv10XXII_1])
    · exact cross_mem rv10XXII_0 rv10XXII_1 (!₂[1, 2, 2] : Space) 0 22 16 0 1 3 (2/11) (5/11) (4/11) (6/11) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXII_0, rv10XXII_1])
    · exact cross_mem rv10XXII_0 rv10XXII_1 (!₂[1, 2, 2] : Space) 0 22 17 0 3 3 (1/2) (1/2) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXII_0, rv10XXII_1])
    · exact cross_mem rv10XXII_0 rv10XXII_1 (!₂[1, 2, 2] : Space) 0 22 18 14 15 15 (5/6) (1/6) 0 (3/4) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXII_0, rv10XXII_1])
    · exact cross_mem rv10XXII_0 rv10XXII_1 (!₂[1, 2, 2] : Space) 0 22 19 1 3 3 (1/3) (2/3) 0 (2/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXII_0, rv10XXII_1])
    · exact cross_mem rv10XXII_0 rv10XXII_1 (!₂[1, 2, 2] : Space) 0 23 0 0 2 15 (5/9) (2/9) (2/9) (5/9) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXII_0, rv10XXII_1])
    · exact cross_mem rv10XXII_0 rv10XXII_1 (!₂[1, 2, 2] : Space) 0 23 1 0 3 3 (2/3) (1/3) 0 (5/9) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXII_0, rv10XXII_1])
    · exact cross_mem rv10XXII_0 rv10XXII_1 (!₂[1, 2, 2] : Space) 0 23 8 14 15 15 (1/6) (5/6) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXII_0, rv10XXII_1])
    · exact cross_mem rv10XXII_0 rv10XXII_1 (!₂[1, 2, 2] : Space) 0 23 9 0 2 15 (5/22) (1/2) (3/11) (5/11) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXII_0, rv10XXII_1])
    · exact cross_mem rv10XXII_0 rv10XXII_1 (!₂[1, 2, 2] : Space) 0 23 10 2 15 15 (1/7) (6/7) 0 (5/7) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXII_0, rv10XXII_1])
    · exact cross_mem rv10XXII_0 rv10XXII_1 (!₂[1, 2, 2] : Space) 0 23 11 2 15 15 (1/2) (1/2) 0 (5/8) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXII_0, rv10XXII_1])
    · exact cross_mem rv10XXII_0 rv10XXII_1 (!₂[1, 2, 2] : Space) 0 23 16 0 3 3 (1/2) (1/2) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXII_0, rv10XXII_1])
    · exact cross_mem rv10XXII_0 rv10XXII_1 (!₂[1, 2, 2] : Space) 0 23 17 0 1 2 (2/11) (2/11) (7/11) (5/11) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXII_0, rv10XXII_1])
    · exact cross_mem rv10XXII_0 rv10XXII_1 (!₂[1, 2, 2] : Space) 0 23 18 0 2 14 (3/28) (1/4) (9/14) (5/7) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXII_0, rv10XXII_1])
    · exact cross_mem rv10XXII_0 rv10XXII_1 (!₂[1, 2, 2] : Space) 0 23 19 0 3 3 (1/4) (3/4) 0 (5/8) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by norm_num [rv10XXII_0, rv10XXII_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv10XXII_0, rv10XXII_1])

/-- 10-XXII: the piece is the hull of its 16 corners -/
theorem area3_10XXII_hull : truncOct ∩ {z | inner ℝ (!₂[1, 2, 2] : Space) z ≤ 0} = convexHull ℝ (Set.range rv10XXII_1) := by
  rw [rp10XXII, rs10XXII_1]

set_option maxHeartbeats 8000000 in
/-- **Goldberg's row of 10-XXII**: 16 corners, 10 faces, 24 edges, formula 3250-(16) -/
theorem area3_10XXII_row :
    Octahedra.FaceData (truncOct ∩ {z | inner ℝ (!₂[1, 2, 2] : Space) z ≤ 0}) 16 10 24 [(6, 3), (5, 2), (4, 5), (3, 0)] [(3, 16)] := by
  refine faceData_of_slack ![!₂[2, 0, (-1)], !₂[2, (-1), 0], !₂[(-2), 1, 0], !₂[(-2), 0, 1], !₂[(-2), 0, (-1)], !₂[(-2), (-1), 0], !₂[1, (-2), 0], !₂[0, (-2), 1], !₂[0, (-2), (-1)], !₂[(-1), (-2), 0], !₂[1, 0, (-2)], !₂[0, 1, (-2)], !₂[0, (-1), (-2)], !₂[(-1), 0, (-2)], !₂[0, (-3/2), (3/2)], !₂[0, (3/2), (-3/2)]]
    ![(!₂[(-1), (-1), (-1)], 3), (!₂[(-1), (-1), 1], 3), (!₂[(-1), 0, 0], 2), (!₂[(-1), 1, (-1)], 3), (!₂[0, (-1), 0], 2), (!₂[0, 0, (-1)], 2), (!₂[1, (-1), (-1)], 3), (!₂[1, (-1), 1], 3), (!₂[1, 1, (-1)], 3), (!₂[1, 2, 2], 0)]
    ![![false, false, false, false, false, false, true, false, true, true], ![false, false, false, false, false, false, true, true, false, true], ![false, false, true, true, false, false, false, false, false, true], ![false, true, true, false, false, false, false, false, false, true], ![true, false, true, true, false, false, false, false, false, false], ![true, true, true, false, false, false, false, false, false, false], ![false, false, false, false, true, false, true, true, false, false], ![false, true, false, false, true, false, false, true, false, false], ![true, false, false, false, true, false, true, false, false, false], ![true, true, false, false, true, false, false, false, false, false], ![false, false, false, false, false, true, true, false, true, false], ![false, false, false, true, false, true, false, false, true, false], ![true, false, false, false, false, true, true, false, false, false], ![true, false, false, true, false, true, false, false, false, false], ![false, true, false, false, false, false, false, true, false, true], ![false, false, false, true, false, false, false, false, true, true]]
    ![![4, 6, 4, 4, 2, 1, 0, 2, 0, 0], ![4, 4, 4, 6, 1, 2, 0, 0, 2, 0], ![2, 2, 0, 0, 3, 2, 6, 6, 4, 0], ![2, 0, 0, 2, 2, 3, 6, 4, 6, 0], ![0, 2, 0, 0, 2, 1, 4, 6, 4, 4], ![0, 0, 0, 2, 1, 2, 4, 4, 6, 4], ![2, 2, 3, 6, 0, 2, 0, 0, 4, 3], ![2, 0, 2, 6, 0, 3, 2, 0, 6, 2], ![0, 2, 2, 4, 0, 1, 0, 2, 4, 6], ![0, 0, 1, 4, 0, 2, 2, 2, 6, 5], ![2, 6, 3, 2, 2, 0, 0, 4, 0, 3], ![2, 6, 2, 0, 3, 0, 2, 6, 0, 2], ![0, 4, 2, 2, 1, 0, 0, 4, 2, 6], ![0, 4, 1, 0, 2, 0, 2, 6, 2, 5], ![3, 0, 2, 6, (1/2), (7/2), 3, 0, 6, 0], ![3, 6, 2, 0, (7/2), (1/2), 3, 6, 0, 0]]
    ![(4, 5, 8, 2, 3), (3, 5, 7, 2, 9), (2, 3, 4, 9, 3), (2, 4, 11, 2, 9), (6, 7, 8, 7, 6), (10, 11, 12, 8, 6), (0, 1, 6, 9, 8), (1, 6, 7, 6, 9), (0, 10, 11, 6, 9), (0, 1, 2, 6, 8)] (area3_10XXII_hull.trans rfl) ?_ (by decide) (by decide) (by decide) (by decide)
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
  · show inner ℝ (!₂[1, (-1), (-1)] : Space) (!₂[2, 0, (-1)] : Space) + 0 = 3 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, (-1), 1] : Space) (!₂[2, 0, (-1)] : Space) + 2 = 3 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 1, (-1)] : Space) (!₂[2, 0, (-1)] : Space) + 0 = 3 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, 2, 2] : Space) (!₂[2, 0, (-1)] : Space) + 0 = 0 ∧ (0:ℝ) = 0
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
  · show inner ℝ (!₂[1, (-1), (-1)] : Space) (!₂[2, (-1), 0] : Space) + 0 = 3 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, (-1), 1] : Space) (!₂[2, (-1), 0] : Space) + 0 = 3 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, 1, (-1)] : Space) (!₂[2, (-1), 0] : Space) + 2 = 3 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 2, 2] : Space) (!₂[2, (-1), 0] : Space) + 0 = 0 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), (-1), (-1)] : Space) (!₂[(-2), 1, 0] : Space) + 2 = 3 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-1), 1] : Space) (!₂[(-2), 1, 0] : Space) + 2 = 3 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 0, 0] : Space) (!₂[(-2), 1, 0] : Space) + 0 = 2 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), 1, (-1)] : Space) (!₂[(-2), 1, 0] : Space) + 0 = 3 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[0, (-1), 0] : Space) (!₂[(-2), 1, 0] : Space) + 3 = 2 ∧ (0:ℝ) < 3
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 0, (-1)] : Space) (!₂[(-2), 1, 0] : Space) + 2 = 2 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), (-1)] : Space) (!₂[(-2), 1, 0] : Space) + 6 = 3 ∧ (0:ℝ) < 6
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 1] : Space) (!₂[(-2), 1, 0] : Space) + 6 = 3 ∧ (0:ℝ) < 6
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 1, (-1)] : Space) (!₂[(-2), 1, 0] : Space) + 4 = 3 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 2, 2] : Space) (!₂[(-2), 1, 0] : Space) + 0 = 0 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), (-1), (-1)] : Space) (!₂[(-2), 0, 1] : Space) + 2 = 3 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-1), 1] : Space) (!₂[(-2), 0, 1] : Space) + 0 = 3 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), 0, 0] : Space) (!₂[(-2), 0, 1] : Space) + 0 = 2 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), 1, (-1)] : Space) (!₂[(-2), 0, 1] : Space) + 2 = 3 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-1), 0] : Space) (!₂[(-2), 0, 1] : Space) + 2 = 2 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 0, (-1)] : Space) (!₂[(-2), 0, 1] : Space) + 3 = 2 ∧ (0:ℝ) < 3
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), (-1)] : Space) (!₂[(-2), 0, 1] : Space) + 6 = 3 ∧ (0:ℝ) < 6
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 1] : Space) (!₂[(-2), 0, 1] : Space) + 4 = 3 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 1, (-1)] : Space) (!₂[(-2), 0, 1] : Space) + 6 = 3 ∧ (0:ℝ) < 6
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 2, 2] : Space) (!₂[(-2), 0, 1] : Space) + 0 = 0 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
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
  · show inner ℝ (!₂[1, (-1), (-1)] : Space) (!₂[(-2), 0, (-1)] : Space) + 4 = 3 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 1] : Space) (!₂[(-2), 0, (-1)] : Space) + 6 = 3 ∧ (0:ℝ) < 6
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 1, (-1)] : Space) (!₂[(-2), 0, (-1)] : Space) + 4 = 3 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 2, 2] : Space) (!₂[(-2), 0, (-1)] : Space) + 4 = 0 ∧ (0:ℝ) < 4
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
  · show inner ℝ (!₂[1, (-1), (-1)] : Space) (!₂[(-2), (-1), 0] : Space) + 4 = 3 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 1] : Space) (!₂[(-2), (-1), 0] : Space) + 4 = 3 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 1, (-1)] : Space) (!₂[(-2), (-1), 0] : Space) + 6 = 3 ∧ (0:ℝ) < 6
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 2, 2] : Space) (!₂[(-2), (-1), 0] : Space) + 4 = 0 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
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
  · show inner ℝ (!₂[1, (-1), (-1)] : Space) (!₂[1, (-2), 0] : Space) + 0 = 3 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, (-1), 1] : Space) (!₂[1, (-2), 0] : Space) + 0 = 3 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, 1, (-1)] : Space) (!₂[1, (-2), 0] : Space) + 4 = 3 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 2, 2] : Space) (!₂[1, (-2), 0] : Space) + 3 = 0 ∧ (0:ℝ) < 3
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-1), (-1)] : Space) (!₂[0, (-2), 1] : Space) + 2 = 3 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-1), 1] : Space) (!₂[0, (-2), 1] : Space) + 0 = 3 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), 0, 0] : Space) (!₂[0, (-2), 1] : Space) + 2 = 2 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, (-1)] : Space) (!₂[0, (-2), 1] : Space) + 6 = 3 ∧ (0:ℝ) < 6
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-1), 0] : Space) (!₂[0, (-2), 1] : Space) + 0 = 2 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[0, 0, (-1)] : Space) (!₂[0, (-2), 1] : Space) + 3 = 2 ∧ (0:ℝ) < 3
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), (-1)] : Space) (!₂[0, (-2), 1] : Space) + 2 = 3 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 1] : Space) (!₂[0, (-2), 1] : Space) + 0 = 3 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, 1, (-1)] : Space) (!₂[0, (-2), 1] : Space) + 6 = 3 ∧ (0:ℝ) < 6
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 2, 2] : Space) (!₂[0, (-2), 1] : Space) + 2 = 0 ∧ (0:ℝ) < 2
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
  · show inner ℝ (!₂[1, (-1), (-1)] : Space) (!₂[0, (-2), (-1)] : Space) + 0 = 3 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, (-1), 1] : Space) (!₂[0, (-2), (-1)] : Space) + 2 = 3 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 1, (-1)] : Space) (!₂[0, (-2), (-1)] : Space) + 4 = 3 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 2, 2] : Space) (!₂[0, (-2), (-1)] : Space) + 6 = 0 ∧ (0:ℝ) < 6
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
  · show inner ℝ (!₂[1, (-1), (-1)] : Space) (!₂[(-1), (-2), 0] : Space) + 2 = 3 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 1] : Space) (!₂[(-1), (-2), 0] : Space) + 2 = 3 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 1, (-1)] : Space) (!₂[(-1), (-2), 0] : Space) + 6 = 3 ∧ (0:ℝ) < 6
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 2, 2] : Space) (!₂[(-1), (-2), 0] : Space) + 5 = 0 ∧ (0:ℝ) < 5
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
  · show inner ℝ (!₂[1, (-1), (-1)] : Space) (!₂[1, 0, (-2)] : Space) + 0 = 3 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, (-1), 1] : Space) (!₂[1, 0, (-2)] : Space) + 4 = 3 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 1, (-1)] : Space) (!₂[1, 0, (-2)] : Space) + 0 = 3 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, 2, 2] : Space) (!₂[1, 0, (-2)] : Space) + 3 = 0 ∧ (0:ℝ) < 3
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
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
  · show inner ℝ (!₂[1, (-1), (-1)] : Space) (!₂[0, 1, (-2)] : Space) + 2 = 3 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 1] : Space) (!₂[0, 1, (-2)] : Space) + 6 = 3 ∧ (0:ℝ) < 6
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 1, (-1)] : Space) (!₂[0, 1, (-2)] : Space) + 0 = 3 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, 2, 2] : Space) (!₂[0, 1, (-2)] : Space) + 2 = 0 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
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
  · show inner ℝ (!₂[1, (-1), (-1)] : Space) (!₂[0, (-1), (-2)] : Space) + 0 = 3 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, (-1), 1] : Space) (!₂[0, (-1), (-2)] : Space) + 4 = 3 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 1, (-1)] : Space) (!₂[0, (-1), (-2)] : Space) + 2 = 3 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 2, 2] : Space) (!₂[0, (-1), (-2)] : Space) + 6 = 0 ∧ (0:ℝ) < 6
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
  · show inner ℝ (!₂[1, (-1), (-1)] : Space) (!₂[(-1), 0, (-2)] : Space) + 2 = 3 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 1] : Space) (!₂[(-1), 0, (-2)] : Space) + 6 = 3 ∧ (0:ℝ) < 6
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 1, (-1)] : Space) (!₂[(-1), 0, (-2)] : Space) + 2 = 3 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 2, 2] : Space) (!₂[(-1), 0, (-2)] : Space) + 5 = 0 ∧ (0:ℝ) < 5
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-1), (-1)] : Space) (!₂[0, (-3/2), (3/2)] : Space) + 3 = 3 ∧ (0:ℝ) < 3
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-1), 1] : Space) (!₂[0, (-3/2), (3/2)] : Space) + 0 = 3 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), 0, 0] : Space) (!₂[0, (-3/2), (3/2)] : Space) + 2 = 2 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, (-1)] : Space) (!₂[0, (-3/2), (3/2)] : Space) + 6 = 3 ∧ (0:ℝ) < 6
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-1), 0] : Space) (!₂[0, (-3/2), (3/2)] : Space) + (1/2) = 2 ∧ (0:ℝ) < (1/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 0, (-1)] : Space) (!₂[0, (-3/2), (3/2)] : Space) + (7/2) = 2 ∧ (0:ℝ) < (7/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), (-1)] : Space) (!₂[0, (-3/2), (3/2)] : Space) + 3 = 3 ∧ (0:ℝ) < 3
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 1] : Space) (!₂[0, (-3/2), (3/2)] : Space) + 0 = 3 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, 1, (-1)] : Space) (!₂[0, (-3/2), (3/2)] : Space) + 6 = 3 ∧ (0:ℝ) < 6
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 2, 2] : Space) (!₂[0, (-3/2), (3/2)] : Space) + 0 = 0 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), (-1), (-1)] : Space) (!₂[0, (3/2), (-3/2)] : Space) + 3 = 3 ∧ (0:ℝ) < 3
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-1), 1] : Space) (!₂[0, (3/2), (-3/2)] : Space) + 6 = 3 ∧ (0:ℝ) < 6
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 0, 0] : Space) (!₂[0, (3/2), (-3/2)] : Space) + 2 = 2 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, (-1)] : Space) (!₂[0, (3/2), (-3/2)] : Space) + 0 = 3 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[0, (-1), 0] : Space) (!₂[0, (3/2), (-3/2)] : Space) + (7/2) = 2 ∧ (0:ℝ) < (7/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 0, (-1)] : Space) (!₂[0, (3/2), (-3/2)] : Space) + (1/2) = 2 ∧ (0:ℝ) < (1/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), (-1)] : Space) (!₂[0, (3/2), (-3/2)] : Space) + 3 = 3 ∧ (0:ℝ) < 3
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 1] : Space) (!₂[0, (3/2), (-3/2)] : Space) + 6 = 3 ∧ (0:ℝ) < 6
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 1, (-1)] : Space) (!₂[0, (3/2), (-3/2)] : Space) + 0 = 3 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, 2, 2] : Space) (!₂[0, (3/2), (-3/2)] : Space) + 0 = 0 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩

#print axioms area3_10XXII_row

end GoldbergRevisited
