import Area3Layers13II
import GoldbergRevisited.P4FamCert
/-!
# Area 3 (29 Dec 2026): Goldberg's row of 13-II in Lean

Written by `scripts/area3_gen_rows.py` of the atlas study. The certificate cell of `area3_13II`.
The piece is proved equal to the convex hull of its listed corners (`area3_13II_hull`: the parent cut by one plane at a time,
`hull_cut` of the Part IV library), and the row (corners, faces, edges, faces by number of corners, corners by number of
faces) is `Octahedra.FaceData` by `faceData_of_slack` (`area3_13II_row`). With Claude (Anthropic).
-/
namespace GoldbergRevisited
open Set

noncomputable def rv13II_0 : Fin 19 → Space := ![!₂[(1/3), (1/3), (1/3)], !₂[(1/3), (1/3), (-3/8)], !₂[(2/3), (-1/3), (1/2)], !₂[(2/3), (-1/3), (-3/8)], !₂[(-1/3), (-1/3), (1/2)], !₂[(-1/3), (-1/3), (-3/8)], !₂[(-2/3), (1/3), (1/3)], !₂[(-2/3), (1/3), (-3/8)], !₂[(-1/3), (2/3), (1/2)], !₂[(-1/3), (2/3), (-3/8)], !₂[0, (1/2), (-1/2)], !₂[(1/3), (-2/3), (1/3)], !₂[(1/3), (-2/3), (-3/8)], !₂[0, (-1/2), (-1/2)], !₂[(1/2), (-1/2), (-1/2)], !₂[(-1/2), (1/2), (-1/2)], !₂[0, 0, (2/3)], !₂[(-1/6), (1/3), (-5/8)], !₂[(1/6), (-1/3), (-5/8)]]

theorem rp13II : cell13II = convexHull ℝ (Set.range rv13II_0) := by
  rw [cell13II, Cert.piece, hullL]; congr 1
  simp only [c13iiCert, c13iiCorners, cornerSet_cons, cornerSet_nil, insert_empty_eq, toSp_lit, rv13II_0, Matrix.range_cons, Matrix.range_empty, Set.union_empty, Set.singleton_union]
  norm_num

/-- 13-II: the piece is the hull of its 19 corners -/
theorem area3_13II_hull : cell13II = convexHull ℝ (Set.range rv13II_0) := by
  rw [rp13II]

set_option maxHeartbeats 8000000 in
/-- **Goldberg's row of 13-II** (the cell in the frame of the layers): 19 corners, 13 faces, 30 edges, formula 2470-3(16) -/
theorem area3_13II_row_frame :
    Octahedra.FaceData (cell13II) 19 13 30 [(6, 2), (5, 4), (4, 7), (3, 0)] [(4, 3), (3, 16)] := by
  refine faceData_of_slack ![!₂[(1/3), (1/3), (1/3)], !₂[(1/3), (1/3), (-3/8)], !₂[(2/3), (-1/3), (1/2)], !₂[(2/3), (-1/3), (-3/8)], !₂[(-1/3), (-1/3), (1/2)], !₂[(-1/3), (-1/3), (-3/8)], !₂[(-2/3), (1/3), (1/3)], !₂[(-2/3), (1/3), (-3/8)], !₂[(-1/3), (2/3), (1/2)], !₂[(-1/3), (2/3), (-3/8)], !₂[0, (1/2), (-1/2)], !₂[(1/3), (-2/3), (1/3)], !₂[(1/3), (-2/3), (-3/8)], !₂[0, (-1/2), (-1/2)], !₂[(1/2), (-1/2), (-1/2)], !₂[(-1/2), (1/2), (-1/2)], !₂[0, 0, (2/3)], !₂[(-1/6), (1/3), (-5/8)], !₂[(1/6), (-1/3), (-5/8)]]
    ![(!₂[(-2), (-1), (-4)], (5/2)), (!₂[(-2), (-1), 0], 1), (!₂[(-1), (-2), 0], 1), (!₂[(-1), 0, 2], (4/3)), (!₂[(-1), 1, 0], 1), (!₂[0, (-3), (-4)], (7/2)), (!₂[0, (-1), 2], (4/3)), (!₂[0, 3, (-4)], (7/2)), (!₂[1, (-1), 0], 1), (!₂[1, 1, 2], (4/3)), (!₂[1, 2, 0], 1), (!₂[2, 1, (-4)], (5/2)), (!₂[2, 1, 0], 1)]
    ![![false, false, false, false, false, false, false, false, false, true, true, false, true], ![false, false, false, false, false, false, false, false, false, false, true, true, true], ![false, false, false, false, false, false, true, false, true, true, false, false, true], ![false, false, false, false, false, false, false, false, true, false, false, true, true], ![false, true, true, true, false, false, true, false, false, false, false, false, false], ![true, true, true, false, false, false, false, false, false, false, false, false, false], ![false, true, false, true, true, false, false, false, false, false, false, false, false], ![true, true, false, false, true, false, false, false, false, false, false, false, false], ![false, false, false, true, true, false, false, false, false, true, true, false, false], ![false, false, false, false, true, false, false, true, false, false, true, false, false], ![false, false, false, false, false, false, false, true, false, false, true, true, false], ![false, false, true, false, false, false, true, false, true, false, false, false, false], ![false, false, true, false, false, true, false, false, true, false, false, false, false], ![true, false, true, false, false, true, false, false, false, false, false, false, false], ![false, false, false, false, false, true, false, false, true, false, false, true, false], ![true, false, false, false, true, false, false, true, false, false, false, false, false], ![false, false, false, true, false, false, true, false, false, true, false, false, false], ![true, false, false, false, false, false, false, true, false, false, false, true, false], ![true, false, false, false, false, true, false, false, false, false, false, true, false]]
    ![![(29/6), 2, 2, 1, 1, (35/6), 1, (23/6), 1, 0, 0, (17/6), 0], ![2, 2, 2, (29/12), 1, 3, (29/12), 1, 1, (17/12), 0, 0, 0], ![(11/2), 2, 1, 1, 2, (9/2), 0, (13/2), 0, 0, 1, (7/2), 0], ![2, 2, 1, (11/4), 2, 1, (7/4), 3, 0, (7/4), 1, 0, 0], ![(7/2), 0, 0, 0, 1, (9/2), 0, (13/2), 1, 1, 2, (11/2), 2], ![0, 0, 0, (7/4), 1, 1, (7/4), 3, 1, (11/4), 2, 2, 2], ![(17/6), 0, 1, 0, 0, (35/6), 1, (23/6), 2, 1, 1, (29/6), 2], ![0, 0, 1, (17/12), 0, 3, (29/12), 1, 2, (29/12), 1, 2, 2], ![(9/2), 1, 2, 0, 0, (15/2), 1, (7/2), 2, 0, 0, (9/2), 1], ![1, 1, 2, (7/4), 0, 4, (11/4), 0, 2, (7/4), 0, 1, 1], ![1, (3/2), 2, (7/3), (1/2), 3, (17/6), 0, (3/2), (11/6), 0, 0, (1/2)], ![(23/6), 1, 0, 1, 2, (17/6), 0, (41/6), 0, 1, 2, (23/6), 1], ![1, 1, 0, (29/12), 2, 0, (17/12), 4, 0, (29/12), 2, 1, 1], ![0, (1/2), 0, (7/3), (3/2), 0, (11/6), 3, (1/2), (17/6), 2, 1, (3/2)], ![1, (3/2), (1/2), (17/6), 2, 0, (11/6), 3, 0, (7/3), (3/2), 0, (1/2)], ![0, (1/2), (3/2), (11/6), 0, 3, (17/6), 0, 2, (7/3), (1/2), 1, (3/2)], ![(31/6), 1, 1, 0, 1, (37/6), 0, (37/6), 1, 0, 1, (31/6), 1], ![0, 1, (3/2), (29/12), (1/2), 2, (35/12), 0, (3/2), (29/12), (1/2), 0, 1], ![0, 1, (1/2), (11/4), (3/2), 0, (9/4), 2, (1/2), (11/4), (3/2), 0, 1]]
    ![(5, 7, 13, 1, 2), (4, 5, 6, 2, 3), (4, 5, 11, 1, 3), (4, 6, 8, 1, 2), (6, 7, 8, 1, 3), (12, 13, 14, 2, 8), (2, 11, 4, 8, 9), (9, 10, 15, 10, 4), (2, 3, 11, 12, 6), (0, 2, 8, 12, 10), (0, 1, 8, 12, 9), (1, 3, 10, 12, 10), (0, 1, 2, 10, 9)] (area3_13II_hull.trans rfl) ?_ (by decide) (by decide) (by decide) (by decide)
  intro i j
  fin_cases i <;> fin_cases j
  · show inner ℝ (!₂[(-2), (-1), (-4)] : Space) (!₂[(1/3), (1/3), (1/3)] : Space) + (29/6) = (5/2) ∧ (0:ℝ) < (29/6)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), 0] : Space) (!₂[(1/3), (1/3), (1/3)] : Space) + 2 = 1 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-2), 0] : Space) (!₂[(1/3), (1/3), (1/3)] : Space) + 2 = 1 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 0, 2] : Space) (!₂[(1/3), (1/3), (1/3)] : Space) + 1 = (4/3) ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, 0] : Space) (!₂[(1/3), (1/3), (1/3)] : Space) + 1 = 1 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-3), (-4)] : Space) (!₂[(1/3), (1/3), (1/3)] : Space) + (35/6) = (7/2) ∧ (0:ℝ) < (35/6)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-1), 2] : Space) (!₂[(1/3), (1/3), (1/3)] : Space) + 1 = (4/3) ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 3, (-4)] : Space) (!₂[(1/3), (1/3), (1/3)] : Space) + (23/6) = (7/2) ∧ (0:ℝ) < (23/6)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 0] : Space) (!₂[(1/3), (1/3), (1/3)] : Space) + 1 = 1 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 1, 2] : Space) (!₂[(1/3), (1/3), (1/3)] : Space) + 0 = (4/3) ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, 2, 0] : Space) (!₂[(1/3), (1/3), (1/3)] : Space) + 0 = 1 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[2, 1, (-4)] : Space) (!₂[(1/3), (1/3), (1/3)] : Space) + (17/6) = (5/2) ∧ (0:ℝ) < (17/6)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, 0] : Space) (!₂[(1/3), (1/3), (1/3)] : Space) + 0 = 1 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-2), (-1), (-4)] : Space) (!₂[(1/3), (1/3), (-3/8)] : Space) + 2 = (5/2) ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), 0] : Space) (!₂[(1/3), (1/3), (-3/8)] : Space) + 2 = 1 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-2), 0] : Space) (!₂[(1/3), (1/3), (-3/8)] : Space) + 2 = 1 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 0, 2] : Space) (!₂[(1/3), (1/3), (-3/8)] : Space) + (29/12) = (4/3) ∧ (0:ℝ) < (29/12)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, 0] : Space) (!₂[(1/3), (1/3), (-3/8)] : Space) + 1 = 1 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-3), (-4)] : Space) (!₂[(1/3), (1/3), (-3/8)] : Space) + 3 = (7/2) ∧ (0:ℝ) < 3
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-1), 2] : Space) (!₂[(1/3), (1/3), (-3/8)] : Space) + (29/12) = (4/3) ∧ (0:ℝ) < (29/12)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 3, (-4)] : Space) (!₂[(1/3), (1/3), (-3/8)] : Space) + 1 = (7/2) ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 0] : Space) (!₂[(1/3), (1/3), (-3/8)] : Space) + 1 = 1 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 1, 2] : Space) (!₂[(1/3), (1/3), (-3/8)] : Space) + (17/12) = (4/3) ∧ (0:ℝ) < (17/12)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 2, 0] : Space) (!₂[(1/3), (1/3), (-3/8)] : Space) + 0 = 1 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[2, 1, (-4)] : Space) (!₂[(1/3), (1/3), (-3/8)] : Space) + 0 = (5/2) ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[2, 1, 0] : Space) (!₂[(1/3), (1/3), (-3/8)] : Space) + 0 = 1 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-2), (-1), (-4)] : Space) (!₂[(2/3), (-1/3), (1/2)] : Space) + (11/2) = (5/2) ∧ (0:ℝ) < (11/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), 0] : Space) (!₂[(2/3), (-1/3), (1/2)] : Space) + 2 = 1 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-2), 0] : Space) (!₂[(2/3), (-1/3), (1/2)] : Space) + 1 = 1 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 0, 2] : Space) (!₂[(2/3), (-1/3), (1/2)] : Space) + 1 = (4/3) ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, 0] : Space) (!₂[(2/3), (-1/3), (1/2)] : Space) + 2 = 1 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-3), (-4)] : Space) (!₂[(2/3), (-1/3), (1/2)] : Space) + (9/2) = (7/2) ∧ (0:ℝ) < (9/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-1), 2] : Space) (!₂[(2/3), (-1/3), (1/2)] : Space) + 0 = (4/3) ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[0, 3, (-4)] : Space) (!₂[(2/3), (-1/3), (1/2)] : Space) + (13/2) = (7/2) ∧ (0:ℝ) < (13/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 0] : Space) (!₂[(2/3), (-1/3), (1/2)] : Space) + 0 = 1 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, 1, 2] : Space) (!₂[(2/3), (-1/3), (1/2)] : Space) + 0 = (4/3) ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, 2, 0] : Space) (!₂[(2/3), (-1/3), (1/2)] : Space) + 1 = 1 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, (-4)] : Space) (!₂[(2/3), (-1/3), (1/2)] : Space) + (7/2) = (5/2) ∧ (0:ℝ) < (7/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, 0] : Space) (!₂[(2/3), (-1/3), (1/2)] : Space) + 0 = 1 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-2), (-1), (-4)] : Space) (!₂[(2/3), (-1/3), (-3/8)] : Space) + 2 = (5/2) ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), 0] : Space) (!₂[(2/3), (-1/3), (-3/8)] : Space) + 2 = 1 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-2), 0] : Space) (!₂[(2/3), (-1/3), (-3/8)] : Space) + 1 = 1 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 0, 2] : Space) (!₂[(2/3), (-1/3), (-3/8)] : Space) + (11/4) = (4/3) ∧ (0:ℝ) < (11/4)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, 0] : Space) (!₂[(2/3), (-1/3), (-3/8)] : Space) + 2 = 1 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-3), (-4)] : Space) (!₂[(2/3), (-1/3), (-3/8)] : Space) + 1 = (7/2) ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-1), 2] : Space) (!₂[(2/3), (-1/3), (-3/8)] : Space) + (7/4) = (4/3) ∧ (0:ℝ) < (7/4)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 3, (-4)] : Space) (!₂[(2/3), (-1/3), (-3/8)] : Space) + 3 = (7/2) ∧ (0:ℝ) < 3
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 0] : Space) (!₂[(2/3), (-1/3), (-3/8)] : Space) + 0 = 1 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, 1, 2] : Space) (!₂[(2/3), (-1/3), (-3/8)] : Space) + (7/4) = (4/3) ∧ (0:ℝ) < (7/4)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 2, 0] : Space) (!₂[(2/3), (-1/3), (-3/8)] : Space) + 1 = 1 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, (-4)] : Space) (!₂[(2/3), (-1/3), (-3/8)] : Space) + 0 = (5/2) ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[2, 1, 0] : Space) (!₂[(2/3), (-1/3), (-3/8)] : Space) + 0 = 1 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-2), (-1), (-4)] : Space) (!₂[(-1/3), (-1/3), (1/2)] : Space) + (7/2) = (5/2) ∧ (0:ℝ) < (7/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), 0] : Space) (!₂[(-1/3), (-1/3), (1/2)] : Space) + 0 = 1 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), (-2), 0] : Space) (!₂[(-1/3), (-1/3), (1/2)] : Space) + 0 = 1 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), 0, 2] : Space) (!₂[(-1/3), (-1/3), (1/2)] : Space) + 0 = (4/3) ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), 1, 0] : Space) (!₂[(-1/3), (-1/3), (1/2)] : Space) + 1 = 1 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-3), (-4)] : Space) (!₂[(-1/3), (-1/3), (1/2)] : Space) + (9/2) = (7/2) ∧ (0:ℝ) < (9/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-1), 2] : Space) (!₂[(-1/3), (-1/3), (1/2)] : Space) + 0 = (4/3) ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[0, 3, (-4)] : Space) (!₂[(-1/3), (-1/3), (1/2)] : Space) + (13/2) = (7/2) ∧ (0:ℝ) < (13/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 0] : Space) (!₂[(-1/3), (-1/3), (1/2)] : Space) + 1 = 1 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 1, 2] : Space) (!₂[(-1/3), (-1/3), (1/2)] : Space) + 1 = (4/3) ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 2, 0] : Space) (!₂[(-1/3), (-1/3), (1/2)] : Space) + 2 = 1 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, (-4)] : Space) (!₂[(-1/3), (-1/3), (1/2)] : Space) + (11/2) = (5/2) ∧ (0:ℝ) < (11/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, 0] : Space) (!₂[(-1/3), (-1/3), (1/2)] : Space) + 2 = 1 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), (-4)] : Space) (!₂[(-1/3), (-1/3), (-3/8)] : Space) + 0 = (5/2) ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-2), (-1), 0] : Space) (!₂[(-1/3), (-1/3), (-3/8)] : Space) + 0 = 1 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), (-2), 0] : Space) (!₂[(-1/3), (-1/3), (-3/8)] : Space) + 0 = 1 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), 0, 2] : Space) (!₂[(-1/3), (-1/3), (-3/8)] : Space) + (7/4) = (4/3) ∧ (0:ℝ) < (7/4)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, 0] : Space) (!₂[(-1/3), (-1/3), (-3/8)] : Space) + 1 = 1 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-3), (-4)] : Space) (!₂[(-1/3), (-1/3), (-3/8)] : Space) + 1 = (7/2) ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-1), 2] : Space) (!₂[(-1/3), (-1/3), (-3/8)] : Space) + (7/4) = (4/3) ∧ (0:ℝ) < (7/4)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 3, (-4)] : Space) (!₂[(-1/3), (-1/3), (-3/8)] : Space) + 3 = (7/2) ∧ (0:ℝ) < 3
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 0] : Space) (!₂[(-1/3), (-1/3), (-3/8)] : Space) + 1 = 1 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 1, 2] : Space) (!₂[(-1/3), (-1/3), (-3/8)] : Space) + (11/4) = (4/3) ∧ (0:ℝ) < (11/4)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 2, 0] : Space) (!₂[(-1/3), (-1/3), (-3/8)] : Space) + 2 = 1 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, (-4)] : Space) (!₂[(-1/3), (-1/3), (-3/8)] : Space) + 2 = (5/2) ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, 0] : Space) (!₂[(-1/3), (-1/3), (-3/8)] : Space) + 2 = 1 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), (-4)] : Space) (!₂[(-2/3), (1/3), (1/3)] : Space) + (17/6) = (5/2) ∧ (0:ℝ) < (17/6)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), 0] : Space) (!₂[(-2/3), (1/3), (1/3)] : Space) + 0 = 1 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), (-2), 0] : Space) (!₂[(-2/3), (1/3), (1/3)] : Space) + 1 = 1 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 0, 2] : Space) (!₂[(-2/3), (1/3), (1/3)] : Space) + 0 = (4/3) ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), 1, 0] : Space) (!₂[(-2/3), (1/3), (1/3)] : Space) + 0 = 1 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[0, (-3), (-4)] : Space) (!₂[(-2/3), (1/3), (1/3)] : Space) + (35/6) = (7/2) ∧ (0:ℝ) < (35/6)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-1), 2] : Space) (!₂[(-2/3), (1/3), (1/3)] : Space) + 1 = (4/3) ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 3, (-4)] : Space) (!₂[(-2/3), (1/3), (1/3)] : Space) + (23/6) = (7/2) ∧ (0:ℝ) < (23/6)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 0] : Space) (!₂[(-2/3), (1/3), (1/3)] : Space) + 2 = 1 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 1, 2] : Space) (!₂[(-2/3), (1/3), (1/3)] : Space) + 1 = (4/3) ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 2, 0] : Space) (!₂[(-2/3), (1/3), (1/3)] : Space) + 1 = 1 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, (-4)] : Space) (!₂[(-2/3), (1/3), (1/3)] : Space) + (29/6) = (5/2) ∧ (0:ℝ) < (29/6)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, 0] : Space) (!₂[(-2/3), (1/3), (1/3)] : Space) + 2 = 1 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), (-4)] : Space) (!₂[(-2/3), (1/3), (-3/8)] : Space) + 0 = (5/2) ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-2), (-1), 0] : Space) (!₂[(-2/3), (1/3), (-3/8)] : Space) + 0 = 1 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), (-2), 0] : Space) (!₂[(-2/3), (1/3), (-3/8)] : Space) + 1 = 1 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 0, 2] : Space) (!₂[(-2/3), (1/3), (-3/8)] : Space) + (17/12) = (4/3) ∧ (0:ℝ) < (17/12)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, 0] : Space) (!₂[(-2/3), (1/3), (-3/8)] : Space) + 0 = 1 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[0, (-3), (-4)] : Space) (!₂[(-2/3), (1/3), (-3/8)] : Space) + 3 = (7/2) ∧ (0:ℝ) < 3
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-1), 2] : Space) (!₂[(-2/3), (1/3), (-3/8)] : Space) + (29/12) = (4/3) ∧ (0:ℝ) < (29/12)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 3, (-4)] : Space) (!₂[(-2/3), (1/3), (-3/8)] : Space) + 1 = (7/2) ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 0] : Space) (!₂[(-2/3), (1/3), (-3/8)] : Space) + 2 = 1 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 1, 2] : Space) (!₂[(-2/3), (1/3), (-3/8)] : Space) + (29/12) = (4/3) ∧ (0:ℝ) < (29/12)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 2, 0] : Space) (!₂[(-2/3), (1/3), (-3/8)] : Space) + 1 = 1 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, (-4)] : Space) (!₂[(-2/3), (1/3), (-3/8)] : Space) + 2 = (5/2) ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, 0] : Space) (!₂[(-2/3), (1/3), (-3/8)] : Space) + 2 = 1 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), (-4)] : Space) (!₂[(-1/3), (2/3), (1/2)] : Space) + (9/2) = (5/2) ∧ (0:ℝ) < (9/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), 0] : Space) (!₂[(-1/3), (2/3), (1/2)] : Space) + 1 = 1 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-2), 0] : Space) (!₂[(-1/3), (2/3), (1/2)] : Space) + 2 = 1 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 0, 2] : Space) (!₂[(-1/3), (2/3), (1/2)] : Space) + 0 = (4/3) ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), 1, 0] : Space) (!₂[(-1/3), (2/3), (1/2)] : Space) + 0 = 1 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[0, (-3), (-4)] : Space) (!₂[(-1/3), (2/3), (1/2)] : Space) + (15/2) = (7/2) ∧ (0:ℝ) < (15/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-1), 2] : Space) (!₂[(-1/3), (2/3), (1/2)] : Space) + 1 = (4/3) ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 3, (-4)] : Space) (!₂[(-1/3), (2/3), (1/2)] : Space) + (7/2) = (7/2) ∧ (0:ℝ) < (7/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 0] : Space) (!₂[(-1/3), (2/3), (1/2)] : Space) + 2 = 1 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 1, 2] : Space) (!₂[(-1/3), (2/3), (1/2)] : Space) + 0 = (4/3) ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, 2, 0] : Space) (!₂[(-1/3), (2/3), (1/2)] : Space) + 0 = 1 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[2, 1, (-4)] : Space) (!₂[(-1/3), (2/3), (1/2)] : Space) + (9/2) = (5/2) ∧ (0:ℝ) < (9/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, 0] : Space) (!₂[(-1/3), (2/3), (1/2)] : Space) + 1 = 1 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), (-4)] : Space) (!₂[(-1/3), (2/3), (-3/8)] : Space) + 1 = (5/2) ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), 0] : Space) (!₂[(-1/3), (2/3), (-3/8)] : Space) + 1 = 1 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-2), 0] : Space) (!₂[(-1/3), (2/3), (-3/8)] : Space) + 2 = 1 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 0, 2] : Space) (!₂[(-1/3), (2/3), (-3/8)] : Space) + (7/4) = (4/3) ∧ (0:ℝ) < (7/4)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, 0] : Space) (!₂[(-1/3), (2/3), (-3/8)] : Space) + 0 = 1 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[0, (-3), (-4)] : Space) (!₂[(-1/3), (2/3), (-3/8)] : Space) + 4 = (7/2) ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-1), 2] : Space) (!₂[(-1/3), (2/3), (-3/8)] : Space) + (11/4) = (4/3) ∧ (0:ℝ) < (11/4)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 3, (-4)] : Space) (!₂[(-1/3), (2/3), (-3/8)] : Space) + 0 = (7/2) ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, (-1), 0] : Space) (!₂[(-1/3), (2/3), (-3/8)] : Space) + 2 = 1 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 1, 2] : Space) (!₂[(-1/3), (2/3), (-3/8)] : Space) + (7/4) = (4/3) ∧ (0:ℝ) < (7/4)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 2, 0] : Space) (!₂[(-1/3), (2/3), (-3/8)] : Space) + 0 = 1 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[2, 1, (-4)] : Space) (!₂[(-1/3), (2/3), (-3/8)] : Space) + 1 = (5/2) ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, 0] : Space) (!₂[(-1/3), (2/3), (-3/8)] : Space) + 1 = 1 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), (-4)] : Space) (!₂[0, (1/2), (-1/2)] : Space) + 1 = (5/2) ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), 0] : Space) (!₂[0, (1/2), (-1/2)] : Space) + (3/2) = 1 ∧ (0:ℝ) < (3/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-2), 0] : Space) (!₂[0, (1/2), (-1/2)] : Space) + 2 = 1 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 0, 2] : Space) (!₂[0, (1/2), (-1/2)] : Space) + (7/3) = (4/3) ∧ (0:ℝ) < (7/3)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, 0] : Space) (!₂[0, (1/2), (-1/2)] : Space) + (1/2) = 1 ∧ (0:ℝ) < (1/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-3), (-4)] : Space) (!₂[0, (1/2), (-1/2)] : Space) + 3 = (7/2) ∧ (0:ℝ) < 3
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-1), 2] : Space) (!₂[0, (1/2), (-1/2)] : Space) + (17/6) = (4/3) ∧ (0:ℝ) < (17/6)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 3, (-4)] : Space) (!₂[0, (1/2), (-1/2)] : Space) + 0 = (7/2) ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, (-1), 0] : Space) (!₂[0, (1/2), (-1/2)] : Space) + (3/2) = 1 ∧ (0:ℝ) < (3/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 1, 2] : Space) (!₂[0, (1/2), (-1/2)] : Space) + (11/6) = (4/3) ∧ (0:ℝ) < (11/6)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 2, 0] : Space) (!₂[0, (1/2), (-1/2)] : Space) + 0 = 1 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[2, 1, (-4)] : Space) (!₂[0, (1/2), (-1/2)] : Space) + 0 = (5/2) ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[2, 1, 0] : Space) (!₂[0, (1/2), (-1/2)] : Space) + (1/2) = 1 ∧ (0:ℝ) < (1/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), (-4)] : Space) (!₂[(1/3), (-2/3), (1/3)] : Space) + (23/6) = (5/2) ∧ (0:ℝ) < (23/6)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), 0] : Space) (!₂[(1/3), (-2/3), (1/3)] : Space) + 1 = 1 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-2), 0] : Space) (!₂[(1/3), (-2/3), (1/3)] : Space) + 0 = 1 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), 0, 2] : Space) (!₂[(1/3), (-2/3), (1/3)] : Space) + 1 = (4/3) ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, 0] : Space) (!₂[(1/3), (-2/3), (1/3)] : Space) + 2 = 1 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-3), (-4)] : Space) (!₂[(1/3), (-2/3), (1/3)] : Space) + (17/6) = (7/2) ∧ (0:ℝ) < (17/6)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-1), 2] : Space) (!₂[(1/3), (-2/3), (1/3)] : Space) + 0 = (4/3) ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[0, 3, (-4)] : Space) (!₂[(1/3), (-2/3), (1/3)] : Space) + (41/6) = (7/2) ∧ (0:ℝ) < (41/6)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 0] : Space) (!₂[(1/3), (-2/3), (1/3)] : Space) + 0 = 1 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, 1, 2] : Space) (!₂[(1/3), (-2/3), (1/3)] : Space) + 1 = (4/3) ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 2, 0] : Space) (!₂[(1/3), (-2/3), (1/3)] : Space) + 2 = 1 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, (-4)] : Space) (!₂[(1/3), (-2/3), (1/3)] : Space) + (23/6) = (5/2) ∧ (0:ℝ) < (23/6)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, 0] : Space) (!₂[(1/3), (-2/3), (1/3)] : Space) + 1 = 1 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), (-4)] : Space) (!₂[(1/3), (-2/3), (-3/8)] : Space) + 1 = (5/2) ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), 0] : Space) (!₂[(1/3), (-2/3), (-3/8)] : Space) + 1 = 1 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-2), 0] : Space) (!₂[(1/3), (-2/3), (-3/8)] : Space) + 0 = 1 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), 0, 2] : Space) (!₂[(1/3), (-2/3), (-3/8)] : Space) + (29/12) = (4/3) ∧ (0:ℝ) < (29/12)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, 0] : Space) (!₂[(1/3), (-2/3), (-3/8)] : Space) + 2 = 1 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-3), (-4)] : Space) (!₂[(1/3), (-2/3), (-3/8)] : Space) + 0 = (7/2) ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[0, (-1), 2] : Space) (!₂[(1/3), (-2/3), (-3/8)] : Space) + (17/12) = (4/3) ∧ (0:ℝ) < (17/12)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 3, (-4)] : Space) (!₂[(1/3), (-2/3), (-3/8)] : Space) + 4 = (7/2) ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 0] : Space) (!₂[(1/3), (-2/3), (-3/8)] : Space) + 0 = 1 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, 1, 2] : Space) (!₂[(1/3), (-2/3), (-3/8)] : Space) + (29/12) = (4/3) ∧ (0:ℝ) < (29/12)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 2, 0] : Space) (!₂[(1/3), (-2/3), (-3/8)] : Space) + 2 = 1 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, (-4)] : Space) (!₂[(1/3), (-2/3), (-3/8)] : Space) + 1 = (5/2) ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, 0] : Space) (!₂[(1/3), (-2/3), (-3/8)] : Space) + 1 = 1 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), (-4)] : Space) (!₂[0, (-1/2), (-1/2)] : Space) + 0 = (5/2) ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-2), (-1), 0] : Space) (!₂[0, (-1/2), (-1/2)] : Space) + (1/2) = 1 ∧ (0:ℝ) < (1/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-2), 0] : Space) (!₂[0, (-1/2), (-1/2)] : Space) + 0 = 1 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), 0, 2] : Space) (!₂[0, (-1/2), (-1/2)] : Space) + (7/3) = (4/3) ∧ (0:ℝ) < (7/3)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, 0] : Space) (!₂[0, (-1/2), (-1/2)] : Space) + (3/2) = 1 ∧ (0:ℝ) < (3/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-3), (-4)] : Space) (!₂[0, (-1/2), (-1/2)] : Space) + 0 = (7/2) ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[0, (-1), 2] : Space) (!₂[0, (-1/2), (-1/2)] : Space) + (11/6) = (4/3) ∧ (0:ℝ) < (11/6)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 3, (-4)] : Space) (!₂[0, (-1/2), (-1/2)] : Space) + 3 = (7/2) ∧ (0:ℝ) < 3
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 0] : Space) (!₂[0, (-1/2), (-1/2)] : Space) + (1/2) = 1 ∧ (0:ℝ) < (1/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 1, 2] : Space) (!₂[0, (-1/2), (-1/2)] : Space) + (17/6) = (4/3) ∧ (0:ℝ) < (17/6)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 2, 0] : Space) (!₂[0, (-1/2), (-1/2)] : Space) + 2 = 1 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, (-4)] : Space) (!₂[0, (-1/2), (-1/2)] : Space) + 1 = (5/2) ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, 0] : Space) (!₂[0, (-1/2), (-1/2)] : Space) + (3/2) = 1 ∧ (0:ℝ) < (3/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), (-4)] : Space) (!₂[(1/2), (-1/2), (-1/2)] : Space) + 1 = (5/2) ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), 0] : Space) (!₂[(1/2), (-1/2), (-1/2)] : Space) + (3/2) = 1 ∧ (0:ℝ) < (3/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-2), 0] : Space) (!₂[(1/2), (-1/2), (-1/2)] : Space) + (1/2) = 1 ∧ (0:ℝ) < (1/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 0, 2] : Space) (!₂[(1/2), (-1/2), (-1/2)] : Space) + (17/6) = (4/3) ∧ (0:ℝ) < (17/6)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, 0] : Space) (!₂[(1/2), (-1/2), (-1/2)] : Space) + 2 = 1 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-3), (-4)] : Space) (!₂[(1/2), (-1/2), (-1/2)] : Space) + 0 = (7/2) ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[0, (-1), 2] : Space) (!₂[(1/2), (-1/2), (-1/2)] : Space) + (11/6) = (4/3) ∧ (0:ℝ) < (11/6)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 3, (-4)] : Space) (!₂[(1/2), (-1/2), (-1/2)] : Space) + 3 = (7/2) ∧ (0:ℝ) < 3
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 0] : Space) (!₂[(1/2), (-1/2), (-1/2)] : Space) + 0 = 1 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, 1, 2] : Space) (!₂[(1/2), (-1/2), (-1/2)] : Space) + (7/3) = (4/3) ∧ (0:ℝ) < (7/3)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 2, 0] : Space) (!₂[(1/2), (-1/2), (-1/2)] : Space) + (3/2) = 1 ∧ (0:ℝ) < (3/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, (-4)] : Space) (!₂[(1/2), (-1/2), (-1/2)] : Space) + 0 = (5/2) ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[2, 1, 0] : Space) (!₂[(1/2), (-1/2), (-1/2)] : Space) + (1/2) = 1 ∧ (0:ℝ) < (1/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), (-4)] : Space) (!₂[(-1/2), (1/2), (-1/2)] : Space) + 0 = (5/2) ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-2), (-1), 0] : Space) (!₂[(-1/2), (1/2), (-1/2)] : Space) + (1/2) = 1 ∧ (0:ℝ) < (1/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-2), 0] : Space) (!₂[(-1/2), (1/2), (-1/2)] : Space) + (3/2) = 1 ∧ (0:ℝ) < (3/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 0, 2] : Space) (!₂[(-1/2), (1/2), (-1/2)] : Space) + (11/6) = (4/3) ∧ (0:ℝ) < (11/6)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, 0] : Space) (!₂[(-1/2), (1/2), (-1/2)] : Space) + 0 = 1 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[0, (-3), (-4)] : Space) (!₂[(-1/2), (1/2), (-1/2)] : Space) + 3 = (7/2) ∧ (0:ℝ) < 3
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-1), 2] : Space) (!₂[(-1/2), (1/2), (-1/2)] : Space) + (17/6) = (4/3) ∧ (0:ℝ) < (17/6)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 3, (-4)] : Space) (!₂[(-1/2), (1/2), (-1/2)] : Space) + 0 = (7/2) ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, (-1), 0] : Space) (!₂[(-1/2), (1/2), (-1/2)] : Space) + 2 = 1 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 1, 2] : Space) (!₂[(-1/2), (1/2), (-1/2)] : Space) + (7/3) = (4/3) ∧ (0:ℝ) < (7/3)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 2, 0] : Space) (!₂[(-1/2), (1/2), (-1/2)] : Space) + (1/2) = 1 ∧ (0:ℝ) < (1/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, (-4)] : Space) (!₂[(-1/2), (1/2), (-1/2)] : Space) + 1 = (5/2) ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, 0] : Space) (!₂[(-1/2), (1/2), (-1/2)] : Space) + (3/2) = 1 ∧ (0:ℝ) < (3/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), (-4)] : Space) (!₂[0, 0, (2/3)] : Space) + (31/6) = (5/2) ∧ (0:ℝ) < (31/6)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), 0] : Space) (!₂[0, 0, (2/3)] : Space) + 1 = 1 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-2), 0] : Space) (!₂[0, 0, (2/3)] : Space) + 1 = 1 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 0, 2] : Space) (!₂[0, 0, (2/3)] : Space) + 0 = (4/3) ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), 1, 0] : Space) (!₂[0, 0, (2/3)] : Space) + 1 = 1 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-3), (-4)] : Space) (!₂[0, 0, (2/3)] : Space) + (37/6) = (7/2) ∧ (0:ℝ) < (37/6)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-1), 2] : Space) (!₂[0, 0, (2/3)] : Space) + 0 = (4/3) ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[0, 3, (-4)] : Space) (!₂[0, 0, (2/3)] : Space) + (37/6) = (7/2) ∧ (0:ℝ) < (37/6)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 0] : Space) (!₂[0, 0, (2/3)] : Space) + 1 = 1 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 1, 2] : Space) (!₂[0, 0, (2/3)] : Space) + 0 = (4/3) ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, 2, 0] : Space) (!₂[0, 0, (2/3)] : Space) + 1 = 1 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, (-4)] : Space) (!₂[0, 0, (2/3)] : Space) + (31/6) = (5/2) ∧ (0:ℝ) < (31/6)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, 0] : Space) (!₂[0, 0, (2/3)] : Space) + 1 = 1 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), (-4)] : Space) (!₂[(-1/6), (1/3), (-5/8)] : Space) + 0 = (5/2) ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-2), (-1), 0] : Space) (!₂[(-1/6), (1/3), (-5/8)] : Space) + 1 = 1 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-2), 0] : Space) (!₂[(-1/6), (1/3), (-5/8)] : Space) + (3/2) = 1 ∧ (0:ℝ) < (3/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 0, 2] : Space) (!₂[(-1/6), (1/3), (-5/8)] : Space) + (29/12) = (4/3) ∧ (0:ℝ) < (29/12)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, 0] : Space) (!₂[(-1/6), (1/3), (-5/8)] : Space) + (1/2) = 1 ∧ (0:ℝ) < (1/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-3), (-4)] : Space) (!₂[(-1/6), (1/3), (-5/8)] : Space) + 2 = (7/2) ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-1), 2] : Space) (!₂[(-1/6), (1/3), (-5/8)] : Space) + (35/12) = (4/3) ∧ (0:ℝ) < (35/12)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 3, (-4)] : Space) (!₂[(-1/6), (1/3), (-5/8)] : Space) + 0 = (7/2) ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, (-1), 0] : Space) (!₂[(-1/6), (1/3), (-5/8)] : Space) + (3/2) = 1 ∧ (0:ℝ) < (3/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 1, 2] : Space) (!₂[(-1/6), (1/3), (-5/8)] : Space) + (29/12) = (4/3) ∧ (0:ℝ) < (29/12)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 2, 0] : Space) (!₂[(-1/6), (1/3), (-5/8)] : Space) + (1/2) = 1 ∧ (0:ℝ) < (1/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, (-4)] : Space) (!₂[(-1/6), (1/3), (-5/8)] : Space) + 0 = (5/2) ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[2, 1, 0] : Space) (!₂[(-1/6), (1/3), (-5/8)] : Space) + 1 = 1 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), (-4)] : Space) (!₂[(1/6), (-1/3), (-5/8)] : Space) + 0 = (5/2) ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-2), (-1), 0] : Space) (!₂[(1/6), (-1/3), (-5/8)] : Space) + 1 = 1 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-2), 0] : Space) (!₂[(1/6), (-1/3), (-5/8)] : Space) + (1/2) = 1 ∧ (0:ℝ) < (1/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 0, 2] : Space) (!₂[(1/6), (-1/3), (-5/8)] : Space) + (11/4) = (4/3) ∧ (0:ℝ) < (11/4)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, 0] : Space) (!₂[(1/6), (-1/3), (-5/8)] : Space) + (3/2) = 1 ∧ (0:ℝ) < (3/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-3), (-4)] : Space) (!₂[(1/6), (-1/3), (-5/8)] : Space) + 0 = (7/2) ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[0, (-1), 2] : Space) (!₂[(1/6), (-1/3), (-5/8)] : Space) + (9/4) = (4/3) ∧ (0:ℝ) < (9/4)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 3, (-4)] : Space) (!₂[(1/6), (-1/3), (-5/8)] : Space) + 2 = (7/2) ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 0] : Space) (!₂[(1/6), (-1/3), (-5/8)] : Space) + (1/2) = 1 ∧ (0:ℝ) < (1/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 1, 2] : Space) (!₂[(1/6), (-1/3), (-5/8)] : Space) + (11/4) = (4/3) ∧ (0:ℝ) < (11/4)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 2, 0] : Space) (!₂[(1/6), (-1/3), (-5/8)] : Space) + (3/2) = 1 ∧ (0:ℝ) < (3/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, (-4)] : Space) (!₂[(1/6), (-1/3), (-5/8)] : Space) + 0 = (5/2) ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[2, 1, 0] : Space) (!₂[(1/6), (-1/3), (-5/8)] : Space) + 1 = 1 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩

#print axioms area3_13II_row_frame

/-- **Goldberg's row of 13-II**: the true cell, the image by `hexF` -/
theorem area3_13II_row :
    Octahedra.FaceData (hexF '' (cell13II)) 19 13 30 [(6, 2), (5, 4), (4, 7), (3, 0)] [(4, 3), (3, 16)] :=
  faceData_image area3_13II_row_frame hexF.toContinuousLinearEquiv

#print axioms area3_13II_row

end GoldbergRevisited
