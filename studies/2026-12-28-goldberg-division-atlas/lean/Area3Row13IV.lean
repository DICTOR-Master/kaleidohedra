import Area3Cell14
import GoldbergRevisited.P4FamCert
/-!
# Area 3 (29 Dec 2026): Goldberg's row of 13-IV in Lean

Written by `scripts/area3_gen_rows.py` of the atlas study. The central half of the certificate cell, of `area3_13IV`.
The piece is proved equal to the convex hull of its listed corners (`area3_13IV_hull`: the parent cut by one plane at a time,
`hull_cut` of the Part IV library), and the row (corners, faces, edges, faces by number of corners, corners by number of
faces) is `Octahedra.FaceData` by `faceData_of_slack` (`area3_13IV_row`). With Claude (Anthropic).
-/
namespace GoldbergRevisited
open Set

noncomputable def rv13IV_0 : Fin 24 → Space := ![!₂[(1/3), (1/3), (3/8)], !₂[(1/3), (1/3), (-3/8)], !₂[(2/3), (-1/3), (3/8)], !₂[(2/3), (-1/3), (-3/8)], !₂[(-1/3), (-1/3), (3/8)], !₂[(-1/3), (-1/3), (-3/8)], !₂[(-2/3), (1/3), (3/8)], !₂[(-2/3), (1/3), (-3/8)], !₂[(-1/3), (2/3), (3/8)], !₂[(-1/3), (2/3), (-3/8)], !₂[0, (1/2), (1/2)], !₂[0, (1/2), (-1/2)], !₂[(1/3), (-2/3), (3/8)], !₂[(1/3), (-2/3), (-3/8)], !₂[0, (-1/2), (1/2)], !₂[0, (-1/2), (-1/2)], !₂[(1/2), (-1/2), (1/2)], !₂[(1/2), (-1/2), (-1/2)], !₂[(-1/2), (1/2), (1/2)], !₂[(-1/2), (1/2), (-1/2)], !₂[(-1/6), (1/3), (5/8)], !₂[(1/6), (-1/3), (5/8)], !₂[(-1/6), (1/3), (-5/8)], !₂[(1/6), (-1/3), (-5/8)]]

theorem rp13IV : cell14IV = convexHull ℝ (Set.range rv13IV_0) := by
  rw [cell14IV, Cert.piece, hullL]; congr 1
  simp only [c14Cert, c14Corners, cornerSet_cons, cornerSet_nil, insert_empty_eq, toSp_lit, rv13IV_0, Matrix.range_cons, Matrix.range_empty, Set.union_empty, Set.singleton_union]
  norm_num

noncomputable def rv13IV_1 : Fin 22 → Space := ![!₂[(-1/3), (-1/3), (3/8)], !₂[(-1/3), (-1/3), (-3/8)], !₂[(-2/3), (1/3), (3/8)], !₂[(-2/3), (1/3), (-3/8)], !₂[(1/3), (-2/3), (3/8)], !₂[(1/3), (-2/3), (-3/8)], !₂[0, (-1/2), (1/2)], !₂[0, (-1/2), (-1/2)], !₂[(-1/2), (1/2), (1/2)], !₂[(-1/2), (1/2), (-1/2)], !₂[(1/6), (-1/3), (5/8)], !₂[(1/6), (-1/3), (-5/8)], !₂[(-5/12), (7/12), (-7/16)], !₂[(-5/12), (7/12), (7/16)], !₂[(-5/18), (7/18), (-7/12)], !₂[(-5/18), (7/18), (7/12)], !₂[0, 0, (-5/8)], !₂[0, 0, (5/8)], !₂[(5/18), (-7/18), (-7/12)], !₂[(5/18), (-7/18), (7/12)], !₂[(5/12), (-7/12), (-7/16)], !₂[(5/12), (-7/12), (7/16)]]

set_option maxHeartbeats 8000000 in
/-- 24 corners cut by `!₂[7, 5, 0] · z ≤ 0`: 22 corners (144 crossing segments) -/
theorem rs13IV_1 : convexHull ℝ (Set.range rv13IV_0) ∩ {z | inner ℝ (!₂[7, 5, 0] : Space) z ≤ 0} = convexHull ℝ (Set.range rv13IV_1) := by
  refine hull_cut_le rv13IV_0 rv13IV_1 _ _ (hull_cut rv13IV_0 rv13IV_1 (!₂[7, 5, 0] : Space) 0 ![false, false, false, false, true, true, true, true, false, false, false, false, true, true, true, true, false, false, true, true, false, true, false, true] ?_ ?_ ?_ ?_ ?_)
  · intro i; fin_cases i <;> norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]
  · intro i; fin_cases i <;> norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]
  · intro k; fin_cases k
    · exact ⟨mem_hull_two rv13IV_0 4 4 0 (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv13IV_0, rv13IV_1]), by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv13IV_0 5 5 0 (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv13IV_0, rv13IV_1]), by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv13IV_0 6 6 0 (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv13IV_0, rv13IV_1]), by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv13IV_0 7 7 0 (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv13IV_0, rv13IV_1]), by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv13IV_0 12 12 0 (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv13IV_0, rv13IV_1]), by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv13IV_0 13 13 0 (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv13IV_0, rv13IV_1]), by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv13IV_0 14 14 0 (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv13IV_0, rv13IV_1]), by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv13IV_0 15 15 0 (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv13IV_0, rv13IV_1]), by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv13IV_0 18 18 0 (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv13IV_0, rv13IV_1]), by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv13IV_0 19 19 0 (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv13IV_0, rv13IV_1]), by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv13IV_0 21 21 0 (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv13IV_0, rv13IV_1]), by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv13IV_0 23 23 0 (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv13IV_0, rv13IV_1]), by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv13IV_0 19 9 (1/2) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv13IV_0, rv13IV_1]), by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv13IV_0 18 8 (1/2) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv13IV_0, rv13IV_1]), by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv13IV_0 19 22 (2/3) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv13IV_0, rv13IV_1]), by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv13IV_0 18 20 (2/3) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv13IV_0, rv13IV_1]), by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv13IV_0 23 22 (1/2) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv13IV_0, rv13IV_1]), by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv13IV_0 21 20 (1/2) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv13IV_0, rv13IV_1]), by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv13IV_0 23 17 (1/3) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv13IV_0, rv13IV_1]), by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv13IV_0 21 16 (1/3) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv13IV_0, rv13IV_1]), by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv13IV_0 13 17 (1/2) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv13IV_0, rv13IV_1]), by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]⟩
    · exact ⟨mem_hull_two rv13IV_0 12 16 (1/2) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv13IV_0, rv13IV_1]), by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]⟩
  · intro i; fin_cases i
    · intro h; exact absurd h (by decide)
    · intro h; exact absurd h (by decide)
    · intro h; exact absurd h (by decide)
    · intro h; exact absurd h (by decide)
    · intro _; exact mem_hull_three rv13IV_1 0 0 0 1 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv13IV_0, rv13IV_1])
    · intro _; exact mem_hull_three rv13IV_1 1 1 1 1 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv13IV_0, rv13IV_1])
    · intro _; exact mem_hull_three rv13IV_1 2 2 2 1 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv13IV_0, rv13IV_1])
    · intro _; exact mem_hull_three rv13IV_1 3 3 3 1 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv13IV_0, rv13IV_1])
    · intro h; exact absurd h (by decide)
    · intro h; exact absurd h (by decide)
    · intro h; exact absurd h (by decide)
    · intro h; exact absurd h (by decide)
    · intro _; exact mem_hull_three rv13IV_1 4 4 4 1 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv13IV_0, rv13IV_1])
    · intro _; exact mem_hull_three rv13IV_1 5 5 5 1 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv13IV_0, rv13IV_1])
    · intro _; exact mem_hull_three rv13IV_1 6 6 6 1 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv13IV_0, rv13IV_1])
    · intro _; exact mem_hull_three rv13IV_1 7 7 7 1 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv13IV_0, rv13IV_1])
    · intro h; exact absurd h (by decide)
    · intro h; exact absurd h (by decide)
    · intro _; exact mem_hull_three rv13IV_1 8 8 8 1 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv13IV_0, rv13IV_1])
    · intro _; exact mem_hull_three rv13IV_1 9 9 9 1 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv13IV_0, rv13IV_1])
    · intro h; exact absurd h (by decide)
    · intro _; exact mem_hull_three rv13IV_1 10 10 10 1 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv13IV_0, rv13IV_1])
    · intro h; exact absurd h (by decide)
    · intro _; exact mem_hull_three rv13IV_1 11 11 11 1 0 0 (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by ext c; fin_cases c <;> norm_num [rv13IV_0, rv13IV_1])
  · intro i j
    fin_cases i <;> fin_cases j <;> first | (intro hi _; exact absurd hi (by decide)) | (intro _ hj; exact absurd hj (by decide)) | (intro _ _)
    · exact cross_mem rv13IV_0 rv13IV_1 (!₂[7, 5, 0] : Space) 0 4 0 16 17 17 (1/5) (4/5) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13IV_0, rv13IV_1])
    · exact cross_mem rv13IV_0 rv13IV_1 (!₂[7, 5, 0] : Space) 0 4 1 12 21 21 (1/2) (1/2) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13IV_0, rv13IV_1])
    · exact cross_mem rv13IV_0 rv13IV_1 (!₂[7, 5, 0] : Space) 0 4 2 12 13 21 (1/14) (1/7) (11/14) (4/7) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13IV_0, rv13IV_1])
    · exact cross_mem rv13IV_0 rv13IV_1 (!₂[7, 5, 0] : Space) 0 4 3 12 17 20 (4/119) (43/119) (72/119) (4/7) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13IV_0, rv13IV_1])
    · exact cross_mem rv13IV_0 rv13IV_1 (!₂[7, 5, 0] : Space) 0 4 8 12 13 15 (6/35) (8/35) (3/5) (4/5) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13IV_0, rv13IV_1])
    · exact cross_mem rv13IV_0 rv13IV_1 (!₂[7, 5, 0] : Space) 0 4 9 12 17 17 (4/5) (1/5) 0 (4/5) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13IV_0, rv13IV_1])
    · exact cross_mem rv13IV_0 rv13IV_1 (!₂[7, 5, 0] : Space) 0 4 10 12 13 17 (12/91) (16/91) (9/13) (8/13) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13IV_0, rv13IV_1])
    · exact cross_mem rv13IV_0 rv13IV_1 (!₂[7, 5, 0] : Space) 0 4 11 12 13 18 (92/455) (174/455) (27/65) (8/13) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13IV_0, rv13IV_1])
    · exact cross_mem rv13IV_0 rv13IV_1 (!₂[7, 5, 0] : Space) 0 4 16 17 21 21 (1/5) (4/5) 0 (4/5) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13IV_0, rv13IV_1])
    · exact cross_mem rv13IV_0 rv13IV_1 (!₂[7, 5, 0] : Space) 0 4 17 12 15 20 (2/245) (27/245) (216/245) (4/5) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13IV_0, rv13IV_1])
    · exact cross_mem rv13IV_0 rv13IV_1 (!₂[7, 5, 0] : Space) 0 4 20 15 17 17 (2/3) (1/3) 0 (8/9) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13IV_0, rv13IV_1])
    · exact cross_mem rv13IV_0 rv13IV_1 (!₂[7, 5, 0] : Space) 0 4 22 12 13 16 (26/63) (2/63) (5/9) (8/9) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13IV_0, rv13IV_1])
    · exact cross_mem rv13IV_0 rv13IV_1 (!₂[7, 5, 0] : Space) 0 5 0 12 21 21 (1/2) (1/2) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13IV_0, rv13IV_1])
    · exact cross_mem rv13IV_0 rv13IV_1 (!₂[7, 5, 0] : Space) 0 5 1 16 17 17 (4/5) (1/5) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13IV_0, rv13IV_1])
    · exact cross_mem rv13IV_0 rv13IV_1 (!₂[7, 5, 0] : Space) 0 5 2 12 16 21 (2/35) (11/35) (22/35) (4/7) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13IV_0, rv13IV_1])
    · exact cross_mem rv13IV_0 rv13IV_1 (!₂[7, 5, 0] : Space) 0 5 3 12 13 20 (1/7) (1/14) (11/14) (4/7) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13IV_0, rv13IV_1])
    · exact cross_mem rv13IV_0 rv13IV_1 (!₂[7, 5, 0] : Space) 0 5 8 13 16 16 (4/5) (1/5) 0 (4/5) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13IV_0, rv13IV_1])
    · exact cross_mem rv13IV_0 rv13IV_1 (!₂[7, 5, 0] : Space) 0 5 9 12 13 14 (8/35) (6/35) (3/5) (4/5) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13IV_0, rv13IV_1])
    · exact cross_mem rv13IV_0 rv13IV_1 (!₂[7, 5, 0] : Space) 0 5 10 12 13 19 (174/455) (92/455) (27/65) (8/13) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13IV_0, rv13IV_1])
    · exact cross_mem rv13IV_0 rv13IV_1 (!₂[7, 5, 0] : Space) 0 5 11 12 13 16 (16/91) (12/91) (9/13) (8/13) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13IV_0, rv13IV_1])
    · exact cross_mem rv13IV_0 rv13IV_1 (!₂[7, 5, 0] : Space) 0 5 16 12 14 21 (1/35) (3/35) (31/35) (4/5) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13IV_0, rv13IV_1])
    · exact cross_mem rv13IV_0 rv13IV_1 (!₂[7, 5, 0] : Space) 0 5 17 16 20 20 (1/5) (4/5) 0 (4/5) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13IV_0, rv13IV_1])
    · exact cross_mem rv13IV_0 rv13IV_1 (!₂[7, 5, 0] : Space) 0 5 20 12 13 17 (2/63) (26/63) (5/9) (8/9) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13IV_0, rv13IV_1])
    · exact cross_mem rv13IV_0 rv13IV_1 (!₂[7, 5, 0] : Space) 0 5 22 14 16 16 (2/3) (1/3) 0 (8/9) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13IV_0, rv13IV_1])
    · exact cross_mem rv13IV_0 rv13IV_1 (!₂[7, 5, 0] : Space) 0 6 0 12 13 17 (8/49) (20/49) (3/7) (3/7) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13IV_0, rv13IV_1])
    · exact cross_mem rv13IV_0 rv13IV_1 (!₂[7, 5, 0] : Space) 0 6 1 12 13 17 (26/49) (2/49) (3/7) (3/7) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13IV_0, rv13IV_1])
    · exact cross_mem rv13IV_0 rv13IV_1 (!₂[7, 5, 0] : Space) 0 6 2 16 17 17 (1/5) (4/5) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13IV_0, rv13IV_1])
    · exact cross_mem rv13IV_0 rv13IV_1 (!₂[7, 5, 0] : Space) 0 6 3 12 21 21 (1/2) (1/2) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13IV_0, rv13IV_1])
    · exact cross_mem rv13IV_0 rv13IV_1 (!₂[7, 5, 0] : Space) 0 6 8 12 13 13 (1/14) (13/14) 0 (3/4) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13IV_0, rv13IV_1])
    · exact cross_mem rv13IV_0 rv13IV_1 (!₂[7, 5, 0] : Space) 0 6 9 12 13 13 (5/7) (2/7) 0 (3/4) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13IV_0, rv13IV_1])
    · exact cross_mem rv13IV_0 rv13IV_1 (!₂[7, 5, 0] : Space) 0 6 10 12 13 15 (10/77) (4/77) (9/11) (6/11) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13IV_0, rv13IV_1])
    · exact cross_mem rv13IV_0 rv13IV_1 (!₂[7, 5, 0] : Space) 0 6 11 12 13 16 (2/7) (34/77) (3/11) (6/11) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13IV_0, rv13IV_1])
    · exact cross_mem rv13IV_0 rv13IV_1 (!₂[7, 5, 0] : Space) 0 6 16 12 14 19 (1/14) (1/28) (25/28) (3/4) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13IV_0, rv13IV_1])
    · exact cross_mem rv13IV_0 rv13IV_1 (!₂[7, 5, 0] : Space) 0 6 17 17 18 18 (1/4) (3/4) 0 (3/4) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13IV_0, rv13IV_1])
    · exact cross_mem rv13IV_0 rv13IV_1 (!₂[7, 5, 0] : Space) 0 6 20 15 17 17 (6/7) (1/7) 0 (6/7) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13IV_0, rv13IV_1])
    · exact cross_mem rv13IV_0 rv13IV_1 (!₂[7, 5, 0] : Space) 0 6 22 12 13 16 (26/49) (2/49) (3/7) (6/7) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13IV_0, rv13IV_1])
    · exact cross_mem rv13IV_0 rv13IV_1 (!₂[7, 5, 0] : Space) 0 7 0 12 13 16 (2/49) (26/49) (3/7) (3/7) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13IV_0, rv13IV_1])
    · exact cross_mem rv13IV_0 rv13IV_1 (!₂[7, 5, 0] : Space) 0 7 1 12 13 16 (20/49) (8/49) (3/7) (3/7) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13IV_0, rv13IV_1])
    · exact cross_mem rv13IV_0 rv13IV_1 (!₂[7, 5, 0] : Space) 0 7 2 12 21 21 (1/2) (1/2) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13IV_0, rv13IV_1])
    · exact cross_mem rv13IV_0 rv13IV_1 (!₂[7, 5, 0] : Space) 0 7 3 16 17 17 (4/5) (1/5) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13IV_0, rv13IV_1])
    · exact cross_mem rv13IV_0 rv13IV_1 (!₂[7, 5, 0] : Space) 0 7 8 12 13 13 (2/7) (5/7) 0 (3/4) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13IV_0, rv13IV_1])
    · exact cross_mem rv13IV_0 rv13IV_1 (!₂[7, 5, 0] : Space) 0 7 9 12 13 13 (13/14) (1/14) 0 (3/4) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13IV_0, rv13IV_1])
    · exact cross_mem rv13IV_0 rv13IV_1 (!₂[7, 5, 0] : Space) 0 7 10 12 13 16 (4/77) (52/77) (3/11) (6/11) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13IV_0, rv13IV_1])
    · exact cross_mem rv13IV_0 rv13IV_1 (!₂[7, 5, 0] : Space) 0 7 11 12 13 14 (4/77) (10/77) (9/11) (6/11) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13IV_0, rv13IV_1])
    · exact cross_mem rv13IV_0 rv13IV_1 (!₂[7, 5, 0] : Space) 0 7 16 16 19 19 (1/4) (3/4) 0 (3/4) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13IV_0, rv13IV_1])
    · exact cross_mem rv13IV_0 rv13IV_1 (!₂[7, 5, 0] : Space) 0 7 17 12 14 20 (1/14) (3/14) (5/7) (3/4) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13IV_0, rv13IV_1])
    · exact cross_mem rv13IV_0 rv13IV_1 (!₂[7, 5, 0] : Space) 0 7 20 12 13 17 (2/49) (26/49) (3/7) (6/7) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13IV_0, rv13IV_1])
    · exact cross_mem rv13IV_0 rv13IV_1 (!₂[7, 5, 0] : Space) 0 7 22 14 16 16 (6/7) (1/7) 0 (6/7) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13IV_0, rv13IV_1])
    · exact cross_mem rv13IV_0 rv13IV_1 (!₂[7, 5, 0] : Space) 0 12 0 12 13 21 (1/14) (1/35) (9/10) (1/5) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13IV_0, rv13IV_1])
    · exact cross_mem rv13IV_0 rv13IV_1 (!₂[7, 5, 0] : Space) 0 12 1 16 21 21 (1/5) (4/5) 0 (1/5) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13IV_0, rv13IV_1])
    · exact cross_mem rv13IV_0 rv13IV_1 (!₂[7, 5, 0] : Space) 0 12 2 20 21 21 (1/14) (13/14) 0 (1/4) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13IV_0, rv13IV_1])
    · exact cross_mem rv13IV_0 rv13IV_1 (!₂[7, 5, 0] : Space) 0 12 3 20 21 21 (2/7) (5/7) 0 (1/4) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13IV_0, rv13IV_1])
    · exact cross_mem rv13IV_0 rv13IV_1 (!₂[7, 5, 0] : Space) 0 12 8 16 17 17 (1/5) (4/5) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13IV_0, rv13IV_1])
    · exact cross_mem rv13IV_0 rv13IV_1 (!₂[7, 5, 0] : Space) 0 12 9 12 21 21 (1/2) (1/2) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13IV_0, rv13IV_1])
    · exact cross_mem rv13IV_0 rv13IV_1 (!₂[7, 5, 0] : Space) 0 12 10 16 19 19 (1/7) (6/7) 0 (2/7) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13IV_0, rv13IV_1])
    · exact cross_mem rv13IV_0 rv13IV_1 (!₂[7, 5, 0] : Space) 0 12 11 12 16 21 (4/35) (1/5) (24/35) (2/7) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13IV_0, rv13IV_1])
    · exact cross_mem rv13IV_0 rv13IV_1 (!₂[7, 5, 0] : Space) 0 12 16 21 21 21 1 0 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13IV_0, rv13IV_1])
    · exact cross_mem rv13IV_0 rv13IV_1 (!₂[7, 5, 0] : Space) 0 12 17 20 21 21 (4/7) (3/7) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13IV_0, rv13IV_1])
    · exact cross_mem rv13IV_0 rv13IV_1 (!₂[7, 5, 0] : Space) 0 12 20 16 17 17 (1/15) (14/15) 0 (2/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13IV_0, rv13IV_1])
    · exact cross_mem rv13IV_0 rv13IV_1 (!₂[7, 5, 0] : Space) 0 12 22 16 17 17 (11/15) (4/15) 0 (2/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13IV_0, rv13IV_1])
    · exact cross_mem rv13IV_0 rv13IV_1 (!₂[7, 5, 0] : Space) 0 13 0 17 20 20 (1/5) (4/5) 0 (1/5) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13IV_0, rv13IV_1])
    · exact cross_mem rv13IV_0 rv13IV_1 (!₂[7, 5, 0] : Space) 0 13 1 12 13 20 (1/35) (1/14) (9/10) (1/5) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13IV_0, rv13IV_1])
    · exact cross_mem rv13IV_0 rv13IV_1 (!₂[7, 5, 0] : Space) 0 13 2 20 21 21 (5/7) (2/7) 0 (1/4) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13IV_0, rv13IV_1])
    · exact cross_mem rv13IV_0 rv13IV_1 (!₂[7, 5, 0] : Space) 0 13 3 20 21 21 (13/14) (1/14) 0 (1/4) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13IV_0, rv13IV_1])
    · exact cross_mem rv13IV_0 rv13IV_1 (!₂[7, 5, 0] : Space) 0 13 8 12 21 21 (1/2) (1/2) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13IV_0, rv13IV_1])
    · exact cross_mem rv13IV_0 rv13IV_1 (!₂[7, 5, 0] : Space) 0 13 9 16 17 17 (4/5) (1/5) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13IV_0, rv13IV_1])
    · exact cross_mem rv13IV_0 rv13IV_1 (!₂[7, 5, 0] : Space) 0 13 10 12 17 20 (8/119) (5/17) (76/119) (2/7) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13IV_0, rv13IV_1])
    · exact cross_mem rv13IV_0 rv13IV_1 (!₂[7, 5, 0] : Space) 0 13 11 17 18 18 (1/7) (6/7) 0 (2/7) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13IV_0, rv13IV_1])
    · exact cross_mem rv13IV_0 rv13IV_1 (!₂[7, 5, 0] : Space) 0 13 16 20 21 21 (3/7) (4/7) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13IV_0, rv13IV_1])
    · exact cross_mem rv13IV_0 rv13IV_1 (!₂[7, 5, 0] : Space) 0 13 17 20 20 20 1 0 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13IV_0, rv13IV_1])
    · exact cross_mem rv13IV_0 rv13IV_1 (!₂[7, 5, 0] : Space) 0 13 20 16 17 17 (4/15) (11/15) 0 (2/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13IV_0, rv13IV_1])
    · exact cross_mem rv13IV_0 rv13IV_1 (!₂[7, 5, 0] : Space) 0 13 22 16 17 17 (14/15) (1/15) 0 (2/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13IV_0, rv13IV_1])
    · exact cross_mem rv13IV_0 rv13IV_1 (!₂[7, 5, 0] : Space) 0 14 0 12 13 19 (4/35) (46/455) (51/65) (5/13) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13IV_0, rv13IV_1])
    · exact cross_mem rv13IV_0 rv13IV_1 (!₂[7, 5, 0] : Space) 0 14 1 12 13 21 (57/182) (3/91) (17/26) (5/13) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13IV_0, rv13IV_1])
    · exact cross_mem rv13IV_0 rv13IV_1 (!₂[7, 5, 0] : Space) 0 14 2 12 15 21 (4/231) (1/7) (194/231) (5/11) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13IV_0, rv13IV_1])
    · exact cross_mem rv13IV_0 rv13IV_1 (!₂[7, 5, 0] : Space) 0 14 3 12 18 21 (2/21) (19/77) (152/231) (5/11) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13IV_0, rv13IV_1])
    · exact cross_mem rv13IV_0 rv13IV_1 (!₂[7, 5, 0] : Space) 0 14 8 15 16 16 (6/7) (1/7) 0 (5/7) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13IV_0, rv13IV_1])
    · exact cross_mem rv13IV_0 rv13IV_1 (!₂[7, 5, 0] : Space) 0 14 9 12 13 16 (6/49) (22/49) (3/7) (5/7) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13IV_0, rv13IV_1])
    · exact cross_mem rv13IV_0 rv13IV_1 (!₂[7, 5, 0] : Space) 0 14 10 16 17 17 (1/10) (9/10) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13IV_0, rv13IV_1])
    · exact cross_mem rv13IV_0 rv13IV_1 (!₂[7, 5, 0] : Space) 0 14 11 12 21 21 (1/2) (1/2) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13IV_0, rv13IV_1])
    · exact cross_mem rv13IV_0 rv13IV_1 (!₂[7, 5, 0] : Space) 0 14 16 19 21 21 (3/7) (4/7) 0 (5/7) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13IV_0, rv13IV_1])
    · exact cross_mem rv13IV_0 rv13IV_1 (!₂[7, 5, 0] : Space) 0 14 17 12 19 20 (12/343) (75/343) (256/343) (5/7) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13IV_0, rv13IV_1])
    · exact cross_mem rv13IV_0 rv13IV_1 (!₂[7, 5, 0] : Space) 0 14 20 15 17 17 (1/2) (1/2) 0 (5/6) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13IV_0, rv13IV_1])
    · exact cross_mem rv13IV_0 rv13IV_1 (!₂[7, 5, 0] : Space) 0 14 22 12 20 20 (2/3) (1/3) 0 (5/6) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13IV_0, rv13IV_1])
    · exact cross_mem rv13IV_0 rv13IV_1 (!₂[7, 5, 0] : Space) 0 15 0 12 13 20 (3/91) (57/182) (17/26) (5/13) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13IV_0, rv13IV_1])
    · exact cross_mem rv13IV_0 rv13IV_1 (!₂[7, 5, 0] : Space) 0 15 1 12 13 18 (46/455) (4/35) (51/65) (5/13) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13IV_0, rv13IV_1])
    · exact cross_mem rv13IV_0 rv13IV_1 (!₂[7, 5, 0] : Space) 0 15 2 12 18 21 (13/231) (37/77) (107/231) (5/11) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13IV_0, rv13IV_1])
    · exact cross_mem rv13IV_0 rv13IV_1 (!₂[7, 5, 0] : Space) 0 15 3 12 14 20 (8/77) (3/77) (6/7) (5/11) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13IV_0, rv13IV_1])
    · exact cross_mem rv13IV_0 rv13IV_1 (!₂[7, 5, 0] : Space) 0 15 8 12 13 17 (22/49) (6/49) (3/7) (5/7) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13IV_0, rv13IV_1])
    · exact cross_mem rv13IV_0 rv13IV_1 (!₂[7, 5, 0] : Space) 0 15 9 14 17 17 (6/7) (1/7) 0 (5/7) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13IV_0, rv13IV_1])
    · exact cross_mem rv13IV_0 rv13IV_1 (!₂[7, 5, 0] : Space) 0 15 10 12 21 21 (1/2) (1/2) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13IV_0, rv13IV_1])
    · exact cross_mem rv13IV_0 rv13IV_1 (!₂[7, 5, 0] : Space) 0 15 11 16 17 17 (9/10) (1/10) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13IV_0, rv13IV_1])
    · exact cross_mem rv13IV_0 rv13IV_1 (!₂[7, 5, 0] : Space) 0 15 16 12 18 21 (2/49) (9/49) (38/49) (5/7) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13IV_0, rv13IV_1])
    · exact cross_mem rv13IV_0 rv13IV_1 (!₂[7, 5, 0] : Space) 0 15 17 18 20 20 (3/7) (4/7) 0 (5/7) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13IV_0, rv13IV_1])
    · exact cross_mem rv13IV_0 rv13IV_1 (!₂[7, 5, 0] : Space) 0 15 20 13 21 21 (2/3) (1/3) 0 (5/6) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13IV_0, rv13IV_1])
    · exact cross_mem rv13IV_0 rv13IV_1 (!₂[7, 5, 0] : Space) 0 15 22 14 16 16 (1/2) (1/2) 0 (5/6) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13IV_0, rv13IV_1])
    · exact cross_mem rv13IV_0 rv13IV_1 (!₂[7, 5, 0] : Space) 0 18 0 13 17 17 (4/5) (1/5) 0 (1/5) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13IV_0, rv13IV_1])
    · exact cross_mem rv13IV_0 rv13IV_1 (!₂[7, 5, 0] : Space) 0 18 1 12 13 15 (8/35) (6/35) (3/5) (1/5) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13IV_0, rv13IV_1])
    · exact cross_mem rv13IV_0 rv13IV_1 (!₂[7, 5, 0] : Space) 0 18 2 12 13 17 (1/14) (3/7) (1/2) (1/4) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13IV_0, rv13IV_1])
    · exact cross_mem rv13IV_0 rv13IV_1 (!₂[7, 5, 0] : Space) 0 18 3 15 16 16 (3/4) (1/4) 0 (1/4) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13IV_0, rv13IV_1])
    · exact cross_mem rv13IV_0 rv13IV_1 (!₂[7, 5, 0] : Space) 0 18 8 13 13 13 1 0 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13IV_0, rv13IV_1])
    · exact cross_mem rv13IV_0 rv13IV_1 (!₂[7, 5, 0] : Space) 0 18 9 12 13 13 (3/7) (4/7) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13IV_0, rv13IV_1])
    · exact cross_mem rv13IV_0 rv13IV_1 (!₂[7, 5, 0] : Space) 0 18 10 13 15 15 (4/7) (3/7) 0 (2/7) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13IV_0, rv13IV_1])
    · exact cross_mem rv13IV_0 rv13IV_1 (!₂[7, 5, 0] : Space) 0 18 11 12 13 15 (16/49) (12/49) (3/7) (2/7) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13IV_0, rv13IV_1])
    · exact cross_mem rv13IV_0 rv13IV_1 (!₂[7, 5, 0] : Space) 0 18 16 16 17 17 (1/10) (9/10) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13IV_0, rv13IV_1])
    · exact cross_mem rv13IV_0 rv13IV_1 (!₂[7, 5, 0] : Space) 0 18 17 12 21 21 (1/2) (1/2) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13IV_0, rv13IV_1])
    · exact cross_mem rv13IV_0 rv13IV_1 (!₂[7, 5, 0] : Space) 0 18 20 15 15 15 1 0 0 (2/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13IV_0, rv13IV_1])
    · exact cross_mem rv13IV_0 rv13IV_1 (!₂[7, 5, 0] : Space) 0 18 22 14 15 15 (5/7) (2/7) 0 (2/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13IV_0, rv13IV_1])
    · exact cross_mem rv13IV_0 rv13IV_1 (!₂[7, 5, 0] : Space) 0 19 0 12 13 14 (6/35) (8/35) (3/5) (1/5) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13IV_0, rv13IV_1])
    · exact cross_mem rv13IV_0 rv13IV_1 (!₂[7, 5, 0] : Space) 0 19 1 12 16 16 (4/5) (1/5) 0 (1/5) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13IV_0, rv13IV_1])
    · exact cross_mem rv13IV_0 rv13IV_1 (!₂[7, 5, 0] : Space) 0 19 2 14 17 17 (3/4) (1/4) 0 (1/4) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13IV_0, rv13IV_1])
    · exact cross_mem rv13IV_0 rv13IV_1 (!₂[7, 5, 0] : Space) 0 19 3 12 13 16 (3/7) (1/14) (1/2) (1/4) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13IV_0, rv13IV_1])
    · exact cross_mem rv13IV_0 rv13IV_1 (!₂[7, 5, 0] : Space) 0 19 8 12 13 13 (4/7) (3/7) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13IV_0, rv13IV_1])
    · exact cross_mem rv13IV_0 rv13IV_1 (!₂[7, 5, 0] : Space) 0 19 9 12 12 12 1 0 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13IV_0, rv13IV_1])
    · exact cross_mem rv13IV_0 rv13IV_1 (!₂[7, 5, 0] : Space) 0 19 10 12 13 14 (12/49) (16/49) (3/7) (2/7) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13IV_0, rv13IV_1])
    · exact cross_mem rv13IV_0 rv13IV_1 (!₂[7, 5, 0] : Space) 0 19 11 12 14 14 (4/7) (3/7) 0 (2/7) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13IV_0, rv13IV_1])
    · exact cross_mem rv13IV_0 rv13IV_1 (!₂[7, 5, 0] : Space) 0 19 16 12 21 21 (1/2) (1/2) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13IV_0, rv13IV_1])
    · exact cross_mem rv13IV_0 rv13IV_1 (!₂[7, 5, 0] : Space) 0 19 17 16 17 17 (9/10) (1/10) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13IV_0, rv13IV_1])
    · exact cross_mem rv13IV_0 rv13IV_1 (!₂[7, 5, 0] : Space) 0 19 20 14 15 15 (2/7) (5/7) 0 (2/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13IV_0, rv13IV_1])
    · exact cross_mem rv13IV_0 rv13IV_1 (!₂[7, 5, 0] : Space) 0 19 22 14 14 14 1 0 0 (2/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13IV_0, rv13IV_1])
    · exact cross_mem rv13IV_0 rv13IV_1 (!₂[7, 5, 0] : Space) 0 21 0 17 19 19 (1/3) (2/3) 0 (1/9) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13IV_0, rv13IV_1])
    · exact cross_mem rv13IV_0 rv13IV_1 (!₂[7, 5, 0] : Space) 0 21 1 12 13 19 (2/35) (8/105) (13/15) (1/9) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13IV_0, rv13IV_1])
    · exact cross_mem rv13IV_0 rv13IV_1 (!₂[7, 5, 0] : Space) 0 21 2 17 19 19 (1/7) (6/7) 0 (1/7) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13IV_0, rv13IV_1])
    · exact cross_mem rv13IV_0 rv13IV_1 (!₂[7, 5, 0] : Space) 0 21 3 12 16 19 (1/28) (3/56) (51/56) (1/7) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13IV_0, rv13IV_1])
    · exact cross_mem rv13IV_0 rv13IV_1 (!₂[7, 5, 0] : Space) 0 21 8 16 17 17 (1/15) (14/15) 0 (1/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13IV_0, rv13IV_1])
    · exact cross_mem rv13IV_0 rv13IV_1 (!₂[7, 5, 0] : Space) 0 21 9 16 17 17 (4/15) (11/15) 0 (1/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13IV_0, rv13IV_1])
    · exact cross_mem rv13IV_0 rv13IV_1 (!₂[7, 5, 0] : Space) 0 21 10 17 19 19 (1/2) (1/2) 0 (1/6) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13IV_0, rv13IV_1])
    · exact cross_mem rv13IV_0 rv13IV_1 (!₂[7, 5, 0] : Space) 0 21 11 13 21 21 (1/3) (2/3) 0 (1/6) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13IV_0, rv13IV_1])
    · exact cross_mem rv13IV_0 rv13IV_1 (!₂[7, 5, 0] : Space) 0 21 16 19 19 19 1 0 0 (1/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13IV_0, rv13IV_1])
    · exact cross_mem rv13IV_0 rv13IV_1 (!₂[7, 5, 0] : Space) 0 21 17 18 19 19 (2/7) (5/7) 0 (1/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13IV_0, rv13IV_1])
    · exact cross_mem rv13IV_0 rv13IV_1 (!₂[7, 5, 0] : Space) 0 21 20 17 17 17 1 0 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13IV_0, rv13IV_1])
    · exact cross_mem rv13IV_0 rv13IV_1 (!₂[7, 5, 0] : Space) 0 21 22 12 21 21 (1/2) (1/2) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13IV_0, rv13IV_1])
    · exact cross_mem rv13IV_0 rv13IV_1 (!₂[7, 5, 0] : Space) 0 23 0 12 13 18 (8/105) (2/35) (13/15) (1/9) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13IV_0, rv13IV_1])
    · exact cross_mem rv13IV_0 rv13IV_1 (!₂[7, 5, 0] : Space) 0 23 1 16 18 18 (1/3) (2/3) 0 (1/9) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13IV_0, rv13IV_1])
    · exact cross_mem rv13IV_0 rv13IV_1 (!₂[7, 5, 0] : Space) 0 23 2 12 16 20 (2/21) (5/21) (2/3) (1/7) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13IV_0, rv13IV_1])
    · exact cross_mem rv13IV_0 rv13IV_1 (!₂[7, 5, 0] : Space) 0 23 3 16 18 18 (1/7) (6/7) 0 (1/7) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13IV_0, rv13IV_1])
    · exact cross_mem rv13IV_0 rv13IV_1 (!₂[7, 5, 0] : Space) 0 23 8 16 17 17 (11/15) (4/15) 0 (1/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13IV_0, rv13IV_1])
    · exact cross_mem rv13IV_0 rv13IV_1 (!₂[7, 5, 0] : Space) 0 23 9 16 17 17 (14/15) (1/15) 0 (1/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13IV_0, rv13IV_1])
    · exact cross_mem rv13IV_0 rv13IV_1 (!₂[7, 5, 0] : Space) 0 23 10 12 20 20 (1/3) (2/3) 0 (1/6) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13IV_0, rv13IV_1])
    · exact cross_mem rv13IV_0 rv13IV_1 (!₂[7, 5, 0] : Space) 0 23 11 16 18 18 (1/2) (1/2) 0 (1/6) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13IV_0, rv13IV_1])
    · exact cross_mem rv13IV_0 rv13IV_1 (!₂[7, 5, 0] : Space) 0 23 16 18 19 19 (5/7) (2/7) 0 (1/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13IV_0, rv13IV_1])
    · exact cross_mem rv13IV_0 rv13IV_1 (!₂[7, 5, 0] : Space) 0 23 17 18 18 18 1 0 0 (1/3) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13IV_0, rv13IV_1])
    · exact cross_mem rv13IV_0 rv13IV_1 (!₂[7, 5, 0] : Space) 0 23 20 12 21 21 (1/2) (1/2) 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13IV_0, rv13IV_1])
    · exact cross_mem rv13IV_0 rv13IV_1 (!₂[7, 5, 0] : Space) 0 23 22 16 16 16 1 0 0 (1/2) (by norm_num) (by norm_num) (by norm_num) (by norm_num) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by norm_num [rv13IV_0, rv13IV_1, lin3_apply, lin3_neg]) (by ext c; fin_cases c <;> norm_num [rv13IV_0, rv13IV_1])

/-- 13-IV: the piece is the hull of its 22 corners -/
theorem area3_13IV_hull : cell14IV ∩ {z | inner ℝ (!₂[7, 5, 0] : Space) z ≤ 0} = convexHull ℝ (Set.range rv13IV_1) := by
  rw [rp13IV, rs13IV_1]

set_option maxHeartbeats 8000000 in
/-- **Goldberg's row of 13-IV** (the cell in the frame of the layers): 22 corners, 13 faces, 33 edges, formula 10022224-(22) -/
theorem area3_13IV_row_frame :
    Octahedra.FaceData (cell14IV ∩ {z | inner ℝ (!₂[7, 5, 0] : Space) z ≤ 0}) 22 13 33 [(10, 1), (9, 0), (8, 0), (7, 2), (6, 2), (5, 2), (4, 2), (3, 4)] [(3, 22)] := by
  refine faceData_of_slack ![!₂[(-1/3), (-1/3), (3/8)], !₂[(-1/3), (-1/3), (-3/8)], !₂[(-2/3), (1/3), (3/8)], !₂[(-2/3), (1/3), (-3/8)], !₂[(1/3), (-2/3), (3/8)], !₂[(1/3), (-2/3), (-3/8)], !₂[0, (-1/2), (1/2)], !₂[0, (-1/2), (-1/2)], !₂[(-1/2), (1/2), (1/2)], !₂[(-1/2), (1/2), (-1/2)], !₂[(1/6), (-1/3), (5/8)], !₂[(1/6), (-1/3), (-5/8)], !₂[(-5/12), (7/12), (-7/16)], !₂[(-5/12), (7/12), (7/16)], !₂[(-5/18), (7/18), (-7/12)], !₂[(-5/18), (7/18), (7/12)], !₂[0, 0, (-5/8)], !₂[0, 0, (5/8)], !₂[(5/18), (-7/18), (-7/12)], !₂[(5/18), (-7/18), (7/12)], !₂[(5/12), (-7/12), (-7/16)], !₂[(5/12), (-7/12), (7/16)]]
    ![(!₂[(-2), (-1), (-4)], (5/2)), (!₂[(-2), (-1), 0], 1), (!₂[(-2), (-1), 4], (5/2)), (!₂[(-1), (-2), 0], 1), (!₂[(-1), 1, 0], 1), (!₂[0, (-3), (-4)], (7/2)), (!₂[0, (-3), 4], (7/2)), (!₂[0, 3, (-4)], (7/2)), (!₂[0, 3, 4], (7/2)), (!₂[1, (-1), 0], 1), (!₂[2, 1, (-4)], (5/2)), (!₂[2, 1, 4], (5/2)), (!₂[7, 5, 0], 0)]
    ![![false, true, true, true, false, false, false, false, false, false, false, false, false], ![true, true, false, true, false, false, false, false, false, false, false, false, false], ![false, true, true, false, true, false, false, false, false, false, false, false, false], ![true, true, false, false, true, false, false, false, false, false, false, false, false], ![false, false, false, true, false, false, true, false, false, true, false, false, false], ![false, false, false, true, false, true, false, false, false, true, false, false, false], ![false, false, true, true, false, false, true, false, false, false, false, false, false], ![true, false, false, true, false, true, false, false, false, false, false, false, false], ![false, false, true, false, true, false, false, false, true, false, false, false, false], ![true, false, false, false, true, false, false, true, false, false, false, false, false], ![false, false, true, false, false, false, true, false, false, false, false, true, false], ![true, false, false, false, false, true, false, false, false, false, true, false, false], ![false, false, false, false, true, false, false, true, false, false, false, false, true], ![false, false, false, false, true, false, false, false, true, false, false, false, true], ![true, false, false, false, false, false, false, true, false, false, false, false, true], ![false, false, true, false, false, false, false, false, true, false, false, false, true], ![true, false, false, false, false, false, false, false, false, false, true, false, true], ![false, false, true, false, false, false, false, false, false, false, false, true, true], ![false, false, false, false, false, true, false, false, false, false, true, false, true], ![false, false, false, false, false, false, true, false, false, false, false, true, true], ![false, false, false, false, false, true, false, false, false, true, false, false, true], ![false, false, false, false, false, false, true, false, false, true, false, false, true]]
    ![![3, 0, 0, 0, 1, 4, 1, 6, 3, 1, 5, 2, 4], ![0, 0, 3, 0, 1, 1, 4, 3, 6, 1, 2, 5, 4], ![3, 0, 0, 1, 0, 6, 3, 4, 1, 2, 5, 2, 3], ![0, 0, 3, 1, 0, 3, 6, 1, 4, 2, 2, 5, 3], ![4, 1, 1, 0, 2, 3, 0, 7, 4, 0, 4, 1, 1], ![1, 1, 4, 0, 2, 0, 3, 4, 7, 0, 1, 4, 1], ![4, (1/2), 0, 0, (3/2), 4, 0, 7, 3, (1/2), 5, 1, (5/2)], ![0, (1/2), 4, 0, (3/2), 0, 4, 3, 7, (1/2), 1, 5, (5/2)], ![4, (1/2), 0, (3/2), 0, 7, 3, 4, 0, 2, 5, 1, 1], ![0, (1/2), 4, (3/2), 0, 3, 7, 0, 4, 2, 1, 5, 1], ![5, 1, 0, (1/2), (3/2), 5, 0, 7, 2, (1/2), 5, 0, (1/2)], ![0, 1, 5, (1/2), (3/2), 0, 5, 2, 7, (1/2), 0, 5, (1/2)], ![(1/2), (3/4), 4, (7/4), 0, (7/2), 7, 0, (7/2), 2, 1, (9/2), 0], ![4, (3/4), (1/2), (7/4), 0, 7, (7/2), (7/2), 0, 2, (9/2), 1, 0], ![0, (5/6), (14/3), (3/2), (1/3), (7/3), 7, 0, (14/3), (5/3), (1/3), 5, 0], ![(14/3), (5/6), 0, (3/2), (1/3), 7, (7/3), (14/3), 0, (5/3), 5, (1/3), 0], ![0, 1, 5, 1, 1, 1, 6, 1, 6, 1, 0, 5, 0], ![5, 1, 0, 1, 1, 6, 1, 6, 1, 1, 5, 0, 0], ![(1/3), (7/6), 5, (1/2), (5/3), 0, (14/3), (7/3), 7, (1/3), 0, (14/3), 0], ![5, (7/6), (1/3), (1/2), (5/3), (14/3), 0, 7, (7/3), (1/3), (14/3), 0, 0], ![1, (5/4), (9/2), (1/4), 2, 0, (7/2), (7/2), 7, 0, (1/2), 4, 0], ![(9/2), (5/4), 1, (1/4), 2, (7/2), 0, 7, (7/2), 0, 4, (1/2), 0]]
    ![(1, 3, 7, 1, 3), (0, 1, 2, 3, 2), (0, 2, 6, 1, 3), (0, 1, 4, 1, 2), (2, 3, 8, 1, 2), (5, 7, 11, 3, 9), (4, 6, 10, 3, 9), (9, 12, 14, 4, 0), (8, 13, 15, 4, 2), (4, 5, 20, 3, 6), (11, 16, 18, 0, 5), (10, 17, 19, 2, 6), (12, 13, 14, 4, 7)] (area3_13IV_hull.trans rfl) ?_ (by decide) (by decide) (by decide) (by decide)
  intro i j
  fin_cases i <;> fin_cases j
  · show inner ℝ (!₂[(-2), (-1), (-4)] : Space) (!₂[(-1/3), (-1/3), (3/8)] : Space) + 3 = (5/2) ∧ (0:ℝ) < 3
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), 0] : Space) (!₂[(-1/3), (-1/3), (3/8)] : Space) + 0 = 1 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-2), (-1), 4] : Space) (!₂[(-1/3), (-1/3), (3/8)] : Space) + 0 = (5/2) ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), (-2), 0] : Space) (!₂[(-1/3), (-1/3), (3/8)] : Space) + 0 = 1 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), 1, 0] : Space) (!₂[(-1/3), (-1/3), (3/8)] : Space) + 1 = 1 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-3), (-4)] : Space) (!₂[(-1/3), (-1/3), (3/8)] : Space) + 4 = (7/2) ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-3), 4] : Space) (!₂[(-1/3), (-1/3), (3/8)] : Space) + 1 = (7/2) ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 3, (-4)] : Space) (!₂[(-1/3), (-1/3), (3/8)] : Space) + 6 = (7/2) ∧ (0:ℝ) < 6
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 3, 4] : Space) (!₂[(-1/3), (-1/3), (3/8)] : Space) + 3 = (7/2) ∧ (0:ℝ) < 3
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 0] : Space) (!₂[(-1/3), (-1/3), (3/8)] : Space) + 1 = 1 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, (-4)] : Space) (!₂[(-1/3), (-1/3), (3/8)] : Space) + 5 = (5/2) ∧ (0:ℝ) < 5
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, 4] : Space) (!₂[(-1/3), (-1/3), (3/8)] : Space) + 2 = (5/2) ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[7, 5, 0] : Space) (!₂[(-1/3), (-1/3), (3/8)] : Space) + 4 = 0 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), (-4)] : Space) (!₂[(-1/3), (-1/3), (-3/8)] : Space) + 0 = (5/2) ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-2), (-1), 0] : Space) (!₂[(-1/3), (-1/3), (-3/8)] : Space) + 0 = 1 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-2), (-1), 4] : Space) (!₂[(-1/3), (-1/3), (-3/8)] : Space) + 3 = (5/2) ∧ (0:ℝ) < 3
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-2), 0] : Space) (!₂[(-1/3), (-1/3), (-3/8)] : Space) + 0 = 1 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), 1, 0] : Space) (!₂[(-1/3), (-1/3), (-3/8)] : Space) + 1 = 1 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-3), (-4)] : Space) (!₂[(-1/3), (-1/3), (-3/8)] : Space) + 1 = (7/2) ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-3), 4] : Space) (!₂[(-1/3), (-1/3), (-3/8)] : Space) + 4 = (7/2) ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 3, (-4)] : Space) (!₂[(-1/3), (-1/3), (-3/8)] : Space) + 3 = (7/2) ∧ (0:ℝ) < 3
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 3, 4] : Space) (!₂[(-1/3), (-1/3), (-3/8)] : Space) + 6 = (7/2) ∧ (0:ℝ) < 6
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 0] : Space) (!₂[(-1/3), (-1/3), (-3/8)] : Space) + 1 = 1 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, (-4)] : Space) (!₂[(-1/3), (-1/3), (-3/8)] : Space) + 2 = (5/2) ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, 4] : Space) (!₂[(-1/3), (-1/3), (-3/8)] : Space) + 5 = (5/2) ∧ (0:ℝ) < 5
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[7, 5, 0] : Space) (!₂[(-1/3), (-1/3), (-3/8)] : Space) + 4 = 0 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), (-4)] : Space) (!₂[(-2/3), (1/3), (3/8)] : Space) + 3 = (5/2) ∧ (0:ℝ) < 3
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), 0] : Space) (!₂[(-2/3), (1/3), (3/8)] : Space) + 0 = 1 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-2), (-1), 4] : Space) (!₂[(-2/3), (1/3), (3/8)] : Space) + 0 = (5/2) ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), (-2), 0] : Space) (!₂[(-2/3), (1/3), (3/8)] : Space) + 1 = 1 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, 0] : Space) (!₂[(-2/3), (1/3), (3/8)] : Space) + 0 = 1 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[0, (-3), (-4)] : Space) (!₂[(-2/3), (1/3), (3/8)] : Space) + 6 = (7/2) ∧ (0:ℝ) < 6
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-3), 4] : Space) (!₂[(-2/3), (1/3), (3/8)] : Space) + 3 = (7/2) ∧ (0:ℝ) < 3
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 3, (-4)] : Space) (!₂[(-2/3), (1/3), (3/8)] : Space) + 4 = (7/2) ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 3, 4] : Space) (!₂[(-2/3), (1/3), (3/8)] : Space) + 1 = (7/2) ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 0] : Space) (!₂[(-2/3), (1/3), (3/8)] : Space) + 2 = 1 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, (-4)] : Space) (!₂[(-2/3), (1/3), (3/8)] : Space) + 5 = (5/2) ∧ (0:ℝ) < 5
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, 4] : Space) (!₂[(-2/3), (1/3), (3/8)] : Space) + 2 = (5/2) ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[7, 5, 0] : Space) (!₂[(-2/3), (1/3), (3/8)] : Space) + 3 = 0 ∧ (0:ℝ) < 3
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), (-4)] : Space) (!₂[(-2/3), (1/3), (-3/8)] : Space) + 0 = (5/2) ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-2), (-1), 0] : Space) (!₂[(-2/3), (1/3), (-3/8)] : Space) + 0 = 1 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-2), (-1), 4] : Space) (!₂[(-2/3), (1/3), (-3/8)] : Space) + 3 = (5/2) ∧ (0:ℝ) < 3
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-2), 0] : Space) (!₂[(-2/3), (1/3), (-3/8)] : Space) + 1 = 1 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, 0] : Space) (!₂[(-2/3), (1/3), (-3/8)] : Space) + 0 = 1 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[0, (-3), (-4)] : Space) (!₂[(-2/3), (1/3), (-3/8)] : Space) + 3 = (7/2) ∧ (0:ℝ) < 3
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-3), 4] : Space) (!₂[(-2/3), (1/3), (-3/8)] : Space) + 6 = (7/2) ∧ (0:ℝ) < 6
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 3, (-4)] : Space) (!₂[(-2/3), (1/3), (-3/8)] : Space) + 1 = (7/2) ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 3, 4] : Space) (!₂[(-2/3), (1/3), (-3/8)] : Space) + 4 = (7/2) ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 0] : Space) (!₂[(-2/3), (1/3), (-3/8)] : Space) + 2 = 1 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, (-4)] : Space) (!₂[(-2/3), (1/3), (-3/8)] : Space) + 2 = (5/2) ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, 4] : Space) (!₂[(-2/3), (1/3), (-3/8)] : Space) + 5 = (5/2) ∧ (0:ℝ) < 5
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[7, 5, 0] : Space) (!₂[(-2/3), (1/3), (-3/8)] : Space) + 3 = 0 ∧ (0:ℝ) < 3
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), (-4)] : Space) (!₂[(1/3), (-2/3), (3/8)] : Space) + 4 = (5/2) ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), 0] : Space) (!₂[(1/3), (-2/3), (3/8)] : Space) + 1 = 1 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), 4] : Space) (!₂[(1/3), (-2/3), (3/8)] : Space) + 1 = (5/2) ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-2), 0] : Space) (!₂[(1/3), (-2/3), (3/8)] : Space) + 0 = 1 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), 1, 0] : Space) (!₂[(1/3), (-2/3), (3/8)] : Space) + 2 = 1 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-3), (-4)] : Space) (!₂[(1/3), (-2/3), (3/8)] : Space) + 3 = (7/2) ∧ (0:ℝ) < 3
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-3), 4] : Space) (!₂[(1/3), (-2/3), (3/8)] : Space) + 0 = (7/2) ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[0, 3, (-4)] : Space) (!₂[(1/3), (-2/3), (3/8)] : Space) + 7 = (7/2) ∧ (0:ℝ) < 7
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 3, 4] : Space) (!₂[(1/3), (-2/3), (3/8)] : Space) + 4 = (7/2) ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 0] : Space) (!₂[(1/3), (-2/3), (3/8)] : Space) + 0 = 1 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[2, 1, (-4)] : Space) (!₂[(1/3), (-2/3), (3/8)] : Space) + 4 = (5/2) ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, 4] : Space) (!₂[(1/3), (-2/3), (3/8)] : Space) + 1 = (5/2) ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[7, 5, 0] : Space) (!₂[(1/3), (-2/3), (3/8)] : Space) + 1 = 0 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), (-4)] : Space) (!₂[(1/3), (-2/3), (-3/8)] : Space) + 1 = (5/2) ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), 0] : Space) (!₂[(1/3), (-2/3), (-3/8)] : Space) + 1 = 1 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), 4] : Space) (!₂[(1/3), (-2/3), (-3/8)] : Space) + 4 = (5/2) ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-2), 0] : Space) (!₂[(1/3), (-2/3), (-3/8)] : Space) + 0 = 1 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), 1, 0] : Space) (!₂[(1/3), (-2/3), (-3/8)] : Space) + 2 = 1 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-3), (-4)] : Space) (!₂[(1/3), (-2/3), (-3/8)] : Space) + 0 = (7/2) ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[0, (-3), 4] : Space) (!₂[(1/3), (-2/3), (-3/8)] : Space) + 3 = (7/2) ∧ (0:ℝ) < 3
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 3, (-4)] : Space) (!₂[(1/3), (-2/3), (-3/8)] : Space) + 4 = (7/2) ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 3, 4] : Space) (!₂[(1/3), (-2/3), (-3/8)] : Space) + 7 = (7/2) ∧ (0:ℝ) < 7
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 0] : Space) (!₂[(1/3), (-2/3), (-3/8)] : Space) + 0 = 1 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[2, 1, (-4)] : Space) (!₂[(1/3), (-2/3), (-3/8)] : Space) + 1 = (5/2) ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, 4] : Space) (!₂[(1/3), (-2/3), (-3/8)] : Space) + 4 = (5/2) ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[7, 5, 0] : Space) (!₂[(1/3), (-2/3), (-3/8)] : Space) + 1 = 0 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), (-4)] : Space) (!₂[0, (-1/2), (1/2)] : Space) + 4 = (5/2) ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), 0] : Space) (!₂[0, (-1/2), (1/2)] : Space) + (1/2) = 1 ∧ (0:ℝ) < (1/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), 4] : Space) (!₂[0, (-1/2), (1/2)] : Space) + 0 = (5/2) ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), (-2), 0] : Space) (!₂[0, (-1/2), (1/2)] : Space) + 0 = 1 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), 1, 0] : Space) (!₂[0, (-1/2), (1/2)] : Space) + (3/2) = 1 ∧ (0:ℝ) < (3/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-3), (-4)] : Space) (!₂[0, (-1/2), (1/2)] : Space) + 4 = (7/2) ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-3), 4] : Space) (!₂[0, (-1/2), (1/2)] : Space) + 0 = (7/2) ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[0, 3, (-4)] : Space) (!₂[0, (-1/2), (1/2)] : Space) + 7 = (7/2) ∧ (0:ℝ) < 7
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 3, 4] : Space) (!₂[0, (-1/2), (1/2)] : Space) + 3 = (7/2) ∧ (0:ℝ) < 3
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 0] : Space) (!₂[0, (-1/2), (1/2)] : Space) + (1/2) = 1 ∧ (0:ℝ) < (1/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, (-4)] : Space) (!₂[0, (-1/2), (1/2)] : Space) + 5 = (5/2) ∧ (0:ℝ) < 5
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, 4] : Space) (!₂[0, (-1/2), (1/2)] : Space) + 1 = (5/2) ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[7, 5, 0] : Space) (!₂[0, (-1/2), (1/2)] : Space) + (5/2) = 0 ∧ (0:ℝ) < (5/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), (-4)] : Space) (!₂[0, (-1/2), (-1/2)] : Space) + 0 = (5/2) ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-2), (-1), 0] : Space) (!₂[0, (-1/2), (-1/2)] : Space) + (1/2) = 1 ∧ (0:ℝ) < (1/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), 4] : Space) (!₂[0, (-1/2), (-1/2)] : Space) + 4 = (5/2) ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-2), 0] : Space) (!₂[0, (-1/2), (-1/2)] : Space) + 0 = 1 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), 1, 0] : Space) (!₂[0, (-1/2), (-1/2)] : Space) + (3/2) = 1 ∧ (0:ℝ) < (3/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-3), (-4)] : Space) (!₂[0, (-1/2), (-1/2)] : Space) + 0 = (7/2) ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[0, (-3), 4] : Space) (!₂[0, (-1/2), (-1/2)] : Space) + 4 = (7/2) ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 3, (-4)] : Space) (!₂[0, (-1/2), (-1/2)] : Space) + 3 = (7/2) ∧ (0:ℝ) < 3
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 3, 4] : Space) (!₂[0, (-1/2), (-1/2)] : Space) + 7 = (7/2) ∧ (0:ℝ) < 7
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 0] : Space) (!₂[0, (-1/2), (-1/2)] : Space) + (1/2) = 1 ∧ (0:ℝ) < (1/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, (-4)] : Space) (!₂[0, (-1/2), (-1/2)] : Space) + 1 = (5/2) ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, 4] : Space) (!₂[0, (-1/2), (-1/2)] : Space) + 5 = (5/2) ∧ (0:ℝ) < 5
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[7, 5, 0] : Space) (!₂[0, (-1/2), (-1/2)] : Space) + (5/2) = 0 ∧ (0:ℝ) < (5/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), (-4)] : Space) (!₂[(-1/2), (1/2), (1/2)] : Space) + 4 = (5/2) ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), 0] : Space) (!₂[(-1/2), (1/2), (1/2)] : Space) + (1/2) = 1 ∧ (0:ℝ) < (1/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), 4] : Space) (!₂[(-1/2), (1/2), (1/2)] : Space) + 0 = (5/2) ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), (-2), 0] : Space) (!₂[(-1/2), (1/2), (1/2)] : Space) + (3/2) = 1 ∧ (0:ℝ) < (3/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, 0] : Space) (!₂[(-1/2), (1/2), (1/2)] : Space) + 0 = 1 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[0, (-3), (-4)] : Space) (!₂[(-1/2), (1/2), (1/2)] : Space) + 7 = (7/2) ∧ (0:ℝ) < 7
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-3), 4] : Space) (!₂[(-1/2), (1/2), (1/2)] : Space) + 3 = (7/2) ∧ (0:ℝ) < 3
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 3, (-4)] : Space) (!₂[(-1/2), (1/2), (1/2)] : Space) + 4 = (7/2) ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 3, 4] : Space) (!₂[(-1/2), (1/2), (1/2)] : Space) + 0 = (7/2) ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, (-1), 0] : Space) (!₂[(-1/2), (1/2), (1/2)] : Space) + 2 = 1 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, (-4)] : Space) (!₂[(-1/2), (1/2), (1/2)] : Space) + 5 = (5/2) ∧ (0:ℝ) < 5
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, 4] : Space) (!₂[(-1/2), (1/2), (1/2)] : Space) + 1 = (5/2) ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[7, 5, 0] : Space) (!₂[(-1/2), (1/2), (1/2)] : Space) + 1 = 0 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), (-4)] : Space) (!₂[(-1/2), (1/2), (-1/2)] : Space) + 0 = (5/2) ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-2), (-1), 0] : Space) (!₂[(-1/2), (1/2), (-1/2)] : Space) + (1/2) = 1 ∧ (0:ℝ) < (1/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), 4] : Space) (!₂[(-1/2), (1/2), (-1/2)] : Space) + 4 = (5/2) ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-2), 0] : Space) (!₂[(-1/2), (1/2), (-1/2)] : Space) + (3/2) = 1 ∧ (0:ℝ) < (3/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, 0] : Space) (!₂[(-1/2), (1/2), (-1/2)] : Space) + 0 = 1 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[0, (-3), (-4)] : Space) (!₂[(-1/2), (1/2), (-1/2)] : Space) + 3 = (7/2) ∧ (0:ℝ) < 3
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-3), 4] : Space) (!₂[(-1/2), (1/2), (-1/2)] : Space) + 7 = (7/2) ∧ (0:ℝ) < 7
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 3, (-4)] : Space) (!₂[(-1/2), (1/2), (-1/2)] : Space) + 0 = (7/2) ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[0, 3, 4] : Space) (!₂[(-1/2), (1/2), (-1/2)] : Space) + 4 = (7/2) ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 0] : Space) (!₂[(-1/2), (1/2), (-1/2)] : Space) + 2 = 1 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, (-4)] : Space) (!₂[(-1/2), (1/2), (-1/2)] : Space) + 1 = (5/2) ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, 4] : Space) (!₂[(-1/2), (1/2), (-1/2)] : Space) + 5 = (5/2) ∧ (0:ℝ) < 5
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[7, 5, 0] : Space) (!₂[(-1/2), (1/2), (-1/2)] : Space) + 1 = 0 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), (-4)] : Space) (!₂[(1/6), (-1/3), (5/8)] : Space) + 5 = (5/2) ∧ (0:ℝ) < 5
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), 0] : Space) (!₂[(1/6), (-1/3), (5/8)] : Space) + 1 = 1 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), 4] : Space) (!₂[(1/6), (-1/3), (5/8)] : Space) + 0 = (5/2) ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), (-2), 0] : Space) (!₂[(1/6), (-1/3), (5/8)] : Space) + (1/2) = 1 ∧ (0:ℝ) < (1/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, 0] : Space) (!₂[(1/6), (-1/3), (5/8)] : Space) + (3/2) = 1 ∧ (0:ℝ) < (3/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-3), (-4)] : Space) (!₂[(1/6), (-1/3), (5/8)] : Space) + 5 = (7/2) ∧ (0:ℝ) < 5
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-3), 4] : Space) (!₂[(1/6), (-1/3), (5/8)] : Space) + 0 = (7/2) ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[0, 3, (-4)] : Space) (!₂[(1/6), (-1/3), (5/8)] : Space) + 7 = (7/2) ∧ (0:ℝ) < 7
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 3, 4] : Space) (!₂[(1/6), (-1/3), (5/8)] : Space) + 2 = (7/2) ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 0] : Space) (!₂[(1/6), (-1/3), (5/8)] : Space) + (1/2) = 1 ∧ (0:ℝ) < (1/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, (-4)] : Space) (!₂[(1/6), (-1/3), (5/8)] : Space) + 5 = (5/2) ∧ (0:ℝ) < 5
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, 4] : Space) (!₂[(1/6), (-1/3), (5/8)] : Space) + 0 = (5/2) ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[7, 5, 0] : Space) (!₂[(1/6), (-1/3), (5/8)] : Space) + (1/2) = 0 ∧ (0:ℝ) < (1/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), (-4)] : Space) (!₂[(1/6), (-1/3), (-5/8)] : Space) + 0 = (5/2) ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-2), (-1), 0] : Space) (!₂[(1/6), (-1/3), (-5/8)] : Space) + 1 = 1 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), 4] : Space) (!₂[(1/6), (-1/3), (-5/8)] : Space) + 5 = (5/2) ∧ (0:ℝ) < 5
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-2), 0] : Space) (!₂[(1/6), (-1/3), (-5/8)] : Space) + (1/2) = 1 ∧ (0:ℝ) < (1/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, 0] : Space) (!₂[(1/6), (-1/3), (-5/8)] : Space) + (3/2) = 1 ∧ (0:ℝ) < (3/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-3), (-4)] : Space) (!₂[(1/6), (-1/3), (-5/8)] : Space) + 0 = (7/2) ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[0, (-3), 4] : Space) (!₂[(1/6), (-1/3), (-5/8)] : Space) + 5 = (7/2) ∧ (0:ℝ) < 5
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 3, (-4)] : Space) (!₂[(1/6), (-1/3), (-5/8)] : Space) + 2 = (7/2) ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 3, 4] : Space) (!₂[(1/6), (-1/3), (-5/8)] : Space) + 7 = (7/2) ∧ (0:ℝ) < 7
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 0] : Space) (!₂[(1/6), (-1/3), (-5/8)] : Space) + (1/2) = 1 ∧ (0:ℝ) < (1/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, (-4)] : Space) (!₂[(1/6), (-1/3), (-5/8)] : Space) + 0 = (5/2) ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[2, 1, 4] : Space) (!₂[(1/6), (-1/3), (-5/8)] : Space) + 5 = (5/2) ∧ (0:ℝ) < 5
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[7, 5, 0] : Space) (!₂[(1/6), (-1/3), (-5/8)] : Space) + (1/2) = 0 ∧ (0:ℝ) < (1/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), (-4)] : Space) (!₂[(-5/12), (7/12), (-7/16)] : Space) + (1/2) = (5/2) ∧ (0:ℝ) < (1/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), 0] : Space) (!₂[(-5/12), (7/12), (-7/16)] : Space) + (3/4) = 1 ∧ (0:ℝ) < (3/4)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), 4] : Space) (!₂[(-5/12), (7/12), (-7/16)] : Space) + 4 = (5/2) ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-2), 0] : Space) (!₂[(-5/12), (7/12), (-7/16)] : Space) + (7/4) = 1 ∧ (0:ℝ) < (7/4)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, 0] : Space) (!₂[(-5/12), (7/12), (-7/16)] : Space) + 0 = 1 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[0, (-3), (-4)] : Space) (!₂[(-5/12), (7/12), (-7/16)] : Space) + (7/2) = (7/2) ∧ (0:ℝ) < (7/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-3), 4] : Space) (!₂[(-5/12), (7/12), (-7/16)] : Space) + 7 = (7/2) ∧ (0:ℝ) < 7
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 3, (-4)] : Space) (!₂[(-5/12), (7/12), (-7/16)] : Space) + 0 = (7/2) ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[0, 3, 4] : Space) (!₂[(-5/12), (7/12), (-7/16)] : Space) + (7/2) = (7/2) ∧ (0:ℝ) < (7/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 0] : Space) (!₂[(-5/12), (7/12), (-7/16)] : Space) + 2 = 1 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, (-4)] : Space) (!₂[(-5/12), (7/12), (-7/16)] : Space) + 1 = (5/2) ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, 4] : Space) (!₂[(-5/12), (7/12), (-7/16)] : Space) + (9/2) = (5/2) ∧ (0:ℝ) < (9/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[7, 5, 0] : Space) (!₂[(-5/12), (7/12), (-7/16)] : Space) + 0 = 0 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-2), (-1), (-4)] : Space) (!₂[(-5/12), (7/12), (7/16)] : Space) + 4 = (5/2) ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), 0] : Space) (!₂[(-5/12), (7/12), (7/16)] : Space) + (3/4) = 1 ∧ (0:ℝ) < (3/4)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), 4] : Space) (!₂[(-5/12), (7/12), (7/16)] : Space) + (1/2) = (5/2) ∧ (0:ℝ) < (1/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-2), 0] : Space) (!₂[(-5/12), (7/12), (7/16)] : Space) + (7/4) = 1 ∧ (0:ℝ) < (7/4)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, 0] : Space) (!₂[(-5/12), (7/12), (7/16)] : Space) + 0 = 1 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[0, (-3), (-4)] : Space) (!₂[(-5/12), (7/12), (7/16)] : Space) + 7 = (7/2) ∧ (0:ℝ) < 7
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-3), 4] : Space) (!₂[(-5/12), (7/12), (7/16)] : Space) + (7/2) = (7/2) ∧ (0:ℝ) < (7/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 3, (-4)] : Space) (!₂[(-5/12), (7/12), (7/16)] : Space) + (7/2) = (7/2) ∧ (0:ℝ) < (7/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 3, 4] : Space) (!₂[(-5/12), (7/12), (7/16)] : Space) + 0 = (7/2) ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, (-1), 0] : Space) (!₂[(-5/12), (7/12), (7/16)] : Space) + 2 = 1 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, (-4)] : Space) (!₂[(-5/12), (7/12), (7/16)] : Space) + (9/2) = (5/2) ∧ (0:ℝ) < (9/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, 4] : Space) (!₂[(-5/12), (7/12), (7/16)] : Space) + 1 = (5/2) ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[7, 5, 0] : Space) (!₂[(-5/12), (7/12), (7/16)] : Space) + 0 = 0 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-2), (-1), (-4)] : Space) (!₂[(-5/18), (7/18), (-7/12)] : Space) + 0 = (5/2) ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-2), (-1), 0] : Space) (!₂[(-5/18), (7/18), (-7/12)] : Space) + (5/6) = 1 ∧ (0:ℝ) < (5/6)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), 4] : Space) (!₂[(-5/18), (7/18), (-7/12)] : Space) + (14/3) = (5/2) ∧ (0:ℝ) < (14/3)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-2), 0] : Space) (!₂[(-5/18), (7/18), (-7/12)] : Space) + (3/2) = 1 ∧ (0:ℝ) < (3/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, 0] : Space) (!₂[(-5/18), (7/18), (-7/12)] : Space) + (1/3) = 1 ∧ (0:ℝ) < (1/3)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-3), (-4)] : Space) (!₂[(-5/18), (7/18), (-7/12)] : Space) + (7/3) = (7/2) ∧ (0:ℝ) < (7/3)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-3), 4] : Space) (!₂[(-5/18), (7/18), (-7/12)] : Space) + 7 = (7/2) ∧ (0:ℝ) < 7
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 3, (-4)] : Space) (!₂[(-5/18), (7/18), (-7/12)] : Space) + 0 = (7/2) ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[0, 3, 4] : Space) (!₂[(-5/18), (7/18), (-7/12)] : Space) + (14/3) = (7/2) ∧ (0:ℝ) < (14/3)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 0] : Space) (!₂[(-5/18), (7/18), (-7/12)] : Space) + (5/3) = 1 ∧ (0:ℝ) < (5/3)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, (-4)] : Space) (!₂[(-5/18), (7/18), (-7/12)] : Space) + (1/3) = (5/2) ∧ (0:ℝ) < (1/3)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, 4] : Space) (!₂[(-5/18), (7/18), (-7/12)] : Space) + 5 = (5/2) ∧ (0:ℝ) < 5
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[7, 5, 0] : Space) (!₂[(-5/18), (7/18), (-7/12)] : Space) + 0 = 0 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-2), (-1), (-4)] : Space) (!₂[(-5/18), (7/18), (7/12)] : Space) + (14/3) = (5/2) ∧ (0:ℝ) < (14/3)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), 0] : Space) (!₂[(-5/18), (7/18), (7/12)] : Space) + (5/6) = 1 ∧ (0:ℝ) < (5/6)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), 4] : Space) (!₂[(-5/18), (7/18), (7/12)] : Space) + 0 = (5/2) ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), (-2), 0] : Space) (!₂[(-5/18), (7/18), (7/12)] : Space) + (3/2) = 1 ∧ (0:ℝ) < (3/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, 0] : Space) (!₂[(-5/18), (7/18), (7/12)] : Space) + (1/3) = 1 ∧ (0:ℝ) < (1/3)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-3), (-4)] : Space) (!₂[(-5/18), (7/18), (7/12)] : Space) + 7 = (7/2) ∧ (0:ℝ) < 7
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-3), 4] : Space) (!₂[(-5/18), (7/18), (7/12)] : Space) + (7/3) = (7/2) ∧ (0:ℝ) < (7/3)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 3, (-4)] : Space) (!₂[(-5/18), (7/18), (7/12)] : Space) + (14/3) = (7/2) ∧ (0:ℝ) < (14/3)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 3, 4] : Space) (!₂[(-5/18), (7/18), (7/12)] : Space) + 0 = (7/2) ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, (-1), 0] : Space) (!₂[(-5/18), (7/18), (7/12)] : Space) + (5/3) = 1 ∧ (0:ℝ) < (5/3)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, (-4)] : Space) (!₂[(-5/18), (7/18), (7/12)] : Space) + 5 = (5/2) ∧ (0:ℝ) < 5
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, 4] : Space) (!₂[(-5/18), (7/18), (7/12)] : Space) + (1/3) = (5/2) ∧ (0:ℝ) < (1/3)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[7, 5, 0] : Space) (!₂[(-5/18), (7/18), (7/12)] : Space) + 0 = 0 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-2), (-1), (-4)] : Space) (!₂[0, 0, (-5/8)] : Space) + 0 = (5/2) ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-2), (-1), 0] : Space) (!₂[0, 0, (-5/8)] : Space) + 1 = 1 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), 4] : Space) (!₂[0, 0, (-5/8)] : Space) + 5 = (5/2) ∧ (0:ℝ) < 5
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-2), 0] : Space) (!₂[0, 0, (-5/8)] : Space) + 1 = 1 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, 0] : Space) (!₂[0, 0, (-5/8)] : Space) + 1 = 1 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-3), (-4)] : Space) (!₂[0, 0, (-5/8)] : Space) + 1 = (7/2) ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-3), 4] : Space) (!₂[0, 0, (-5/8)] : Space) + 6 = (7/2) ∧ (0:ℝ) < 6
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 3, (-4)] : Space) (!₂[0, 0, (-5/8)] : Space) + 1 = (7/2) ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 3, 4] : Space) (!₂[0, 0, (-5/8)] : Space) + 6 = (7/2) ∧ (0:ℝ) < 6
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 0] : Space) (!₂[0, 0, (-5/8)] : Space) + 1 = 1 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, (-4)] : Space) (!₂[0, 0, (-5/8)] : Space) + 0 = (5/2) ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[2, 1, 4] : Space) (!₂[0, 0, (-5/8)] : Space) + 5 = (5/2) ∧ (0:ℝ) < 5
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[7, 5, 0] : Space) (!₂[0, 0, (-5/8)] : Space) + 0 = 0 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-2), (-1), (-4)] : Space) (!₂[0, 0, (5/8)] : Space) + 5 = (5/2) ∧ (0:ℝ) < 5
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), 0] : Space) (!₂[0, 0, (5/8)] : Space) + 1 = 1 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), 4] : Space) (!₂[0, 0, (5/8)] : Space) + 0 = (5/2) ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), (-2), 0] : Space) (!₂[0, 0, (5/8)] : Space) + 1 = 1 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, 0] : Space) (!₂[0, 0, (5/8)] : Space) + 1 = 1 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-3), (-4)] : Space) (!₂[0, 0, (5/8)] : Space) + 6 = (7/2) ∧ (0:ℝ) < 6
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-3), 4] : Space) (!₂[0, 0, (5/8)] : Space) + 1 = (7/2) ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 3, (-4)] : Space) (!₂[0, 0, (5/8)] : Space) + 6 = (7/2) ∧ (0:ℝ) < 6
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 3, 4] : Space) (!₂[0, 0, (5/8)] : Space) + 1 = (7/2) ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 0] : Space) (!₂[0, 0, (5/8)] : Space) + 1 = 1 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, (-4)] : Space) (!₂[0, 0, (5/8)] : Space) + 5 = (5/2) ∧ (0:ℝ) < 5
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, 4] : Space) (!₂[0, 0, (5/8)] : Space) + 0 = (5/2) ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[7, 5, 0] : Space) (!₂[0, 0, (5/8)] : Space) + 0 = 0 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-2), (-1), (-4)] : Space) (!₂[(5/18), (-7/18), (-7/12)] : Space) + (1/3) = (5/2) ∧ (0:ℝ) < (1/3)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), 0] : Space) (!₂[(5/18), (-7/18), (-7/12)] : Space) + (7/6) = 1 ∧ (0:ℝ) < (7/6)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), 4] : Space) (!₂[(5/18), (-7/18), (-7/12)] : Space) + 5 = (5/2) ∧ (0:ℝ) < 5
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-2), 0] : Space) (!₂[(5/18), (-7/18), (-7/12)] : Space) + (1/2) = 1 ∧ (0:ℝ) < (1/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, 0] : Space) (!₂[(5/18), (-7/18), (-7/12)] : Space) + (5/3) = 1 ∧ (0:ℝ) < (5/3)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-3), (-4)] : Space) (!₂[(5/18), (-7/18), (-7/12)] : Space) + 0 = (7/2) ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[0, (-3), 4] : Space) (!₂[(5/18), (-7/18), (-7/12)] : Space) + (14/3) = (7/2) ∧ (0:ℝ) < (14/3)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 3, (-4)] : Space) (!₂[(5/18), (-7/18), (-7/12)] : Space) + (7/3) = (7/2) ∧ (0:ℝ) < (7/3)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 3, 4] : Space) (!₂[(5/18), (-7/18), (-7/12)] : Space) + 7 = (7/2) ∧ (0:ℝ) < 7
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 0] : Space) (!₂[(5/18), (-7/18), (-7/12)] : Space) + (1/3) = 1 ∧ (0:ℝ) < (1/3)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, (-4)] : Space) (!₂[(5/18), (-7/18), (-7/12)] : Space) + 0 = (5/2) ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[2, 1, 4] : Space) (!₂[(5/18), (-7/18), (-7/12)] : Space) + (14/3) = (5/2) ∧ (0:ℝ) < (14/3)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[7, 5, 0] : Space) (!₂[(5/18), (-7/18), (-7/12)] : Space) + 0 = 0 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-2), (-1), (-4)] : Space) (!₂[(5/18), (-7/18), (7/12)] : Space) + 5 = (5/2) ∧ (0:ℝ) < 5
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), 0] : Space) (!₂[(5/18), (-7/18), (7/12)] : Space) + (7/6) = 1 ∧ (0:ℝ) < (7/6)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), 4] : Space) (!₂[(5/18), (-7/18), (7/12)] : Space) + (1/3) = (5/2) ∧ (0:ℝ) < (1/3)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-2), 0] : Space) (!₂[(5/18), (-7/18), (7/12)] : Space) + (1/2) = 1 ∧ (0:ℝ) < (1/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, 0] : Space) (!₂[(5/18), (-7/18), (7/12)] : Space) + (5/3) = 1 ∧ (0:ℝ) < (5/3)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-3), (-4)] : Space) (!₂[(5/18), (-7/18), (7/12)] : Space) + (14/3) = (7/2) ∧ (0:ℝ) < (14/3)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-3), 4] : Space) (!₂[(5/18), (-7/18), (7/12)] : Space) + 0 = (7/2) ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[0, 3, (-4)] : Space) (!₂[(5/18), (-7/18), (7/12)] : Space) + 7 = (7/2) ∧ (0:ℝ) < 7
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 3, 4] : Space) (!₂[(5/18), (-7/18), (7/12)] : Space) + (7/3) = (7/2) ∧ (0:ℝ) < (7/3)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 0] : Space) (!₂[(5/18), (-7/18), (7/12)] : Space) + (1/3) = 1 ∧ (0:ℝ) < (1/3)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, (-4)] : Space) (!₂[(5/18), (-7/18), (7/12)] : Space) + (14/3) = (5/2) ∧ (0:ℝ) < (14/3)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, 4] : Space) (!₂[(5/18), (-7/18), (7/12)] : Space) + 0 = (5/2) ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[7, 5, 0] : Space) (!₂[(5/18), (-7/18), (7/12)] : Space) + 0 = 0 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-2), (-1), (-4)] : Space) (!₂[(5/12), (-7/12), (-7/16)] : Space) + 1 = (5/2) ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), 0] : Space) (!₂[(5/12), (-7/12), (-7/16)] : Space) + (5/4) = 1 ∧ (0:ℝ) < (5/4)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), 4] : Space) (!₂[(5/12), (-7/12), (-7/16)] : Space) + (9/2) = (5/2) ∧ (0:ℝ) < (9/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-2), 0] : Space) (!₂[(5/12), (-7/12), (-7/16)] : Space) + (1/4) = 1 ∧ (0:ℝ) < (1/4)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, 0] : Space) (!₂[(5/12), (-7/12), (-7/16)] : Space) + 2 = 1 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-3), (-4)] : Space) (!₂[(5/12), (-7/12), (-7/16)] : Space) + 0 = (7/2) ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[0, (-3), 4] : Space) (!₂[(5/12), (-7/12), (-7/16)] : Space) + (7/2) = (7/2) ∧ (0:ℝ) < (7/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 3, (-4)] : Space) (!₂[(5/12), (-7/12), (-7/16)] : Space) + (7/2) = (7/2) ∧ (0:ℝ) < (7/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 3, 4] : Space) (!₂[(5/12), (-7/12), (-7/16)] : Space) + 7 = (7/2) ∧ (0:ℝ) < 7
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 0] : Space) (!₂[(5/12), (-7/12), (-7/16)] : Space) + 0 = 1 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[2, 1, (-4)] : Space) (!₂[(5/12), (-7/12), (-7/16)] : Space) + (1/2) = (5/2) ∧ (0:ℝ) < (1/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, 4] : Space) (!₂[(5/12), (-7/12), (-7/16)] : Space) + 4 = (5/2) ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[7, 5, 0] : Space) (!₂[(5/12), (-7/12), (-7/16)] : Space) + 0 = 0 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-2), (-1), (-4)] : Space) (!₂[(5/12), (-7/12), (7/16)] : Space) + (9/2) = (5/2) ∧ (0:ℝ) < (9/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), 0] : Space) (!₂[(5/12), (-7/12), (7/16)] : Space) + (5/4) = 1 ∧ (0:ℝ) < (5/4)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), 4] : Space) (!₂[(5/12), (-7/12), (7/16)] : Space) + 1 = (5/2) ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-2), 0] : Space) (!₂[(5/12), (-7/12), (7/16)] : Space) + (1/4) = 1 ∧ (0:ℝ) < (1/4)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, 0] : Space) (!₂[(5/12), (-7/12), (7/16)] : Space) + 2 = 1 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-3), (-4)] : Space) (!₂[(5/12), (-7/12), (7/16)] : Space) + (7/2) = (7/2) ∧ (0:ℝ) < (7/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-3), 4] : Space) (!₂[(5/12), (-7/12), (7/16)] : Space) + 0 = (7/2) ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[0, 3, (-4)] : Space) (!₂[(5/12), (-7/12), (7/16)] : Space) + 7 = (7/2) ∧ (0:ℝ) < 7
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 3, 4] : Space) (!₂[(5/12), (-7/12), (7/16)] : Space) + (7/2) = (7/2) ∧ (0:ℝ) < (7/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 0] : Space) (!₂[(5/12), (-7/12), (7/16)] : Space) + 0 = 1 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[2, 1, (-4)] : Space) (!₂[(5/12), (-7/12), (7/16)] : Space) + 4 = (5/2) ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, 4] : Space) (!₂[(5/12), (-7/12), (7/16)] : Space) + (1/2) = (5/2) ∧ (0:ℝ) < (1/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[7, 5, 0] : Space) (!₂[(5/12), (-7/12), (7/16)] : Space) + 0 = 0 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩

#print axioms area3_13IV_row_frame

/-- **Goldberg's row of 13-IV**: the true cell, the image by `hexF` -/
theorem area3_13IV_row :
    Octahedra.FaceData (hexF '' (cell14IV ∩ {z | inner ℝ (!₂[7, 5, 0] : Space) z ≤ 0})) 22 13 33 [(10, 1), (9, 0), (8, 0), (7, 2), (6, 2), (5, 2), (4, 2), (3, 4)] [(3, 22)] :=
  faceData_image area3_13IV_row_frame hexF.toContinuousLinearEquiv

#print axioms area3_13IV_row

end GoldbergRevisited
