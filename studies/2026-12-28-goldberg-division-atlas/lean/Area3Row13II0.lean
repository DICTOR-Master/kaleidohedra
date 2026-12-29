import Area3Layers13II
import GoldbergRevisited.P4FamCert
/-!
# Area 3 (29 Dec 2026): Goldberg's row of 13-II-0 in Lean

Written by `scripts/area3_gen_rows.py` of the atlas study. The certificate cell of `area3_13II0_image`.
The piece is proved equal to the convex hull of its listed corners (`area3_13II0_hull`: the parent cut by one plane at a time,
`hull_cut` of the Part IV library), and the row (corners, faces, edges, faces by number of corners, corners by number of
faces) is `Octahedra.FaceData` by `faceData_of_slack` (`area3_13II0_row`). With Claude (Anthropic).
-/
namespace GoldbergRevisited
open Set

noncomputable def rv13II0_0 : Fin 16 → Space := ![!₂[(1/3), (1/3), (-1/48)], !₂[(2/3), (-1/3), (7/48)], !₂[(2/3), (-1/3), (-1/48)], !₂[(-1/3), (-1/3), (7/48)], !₂[(-1/3), (-1/3), (-1/48)], !₂[(-2/3), (1/3), (-1/48)], !₂[(-1/3), (2/3), (7/48)], !₂[(-1/3), (2/3), (-1/48)], !₂[0, (1/2), (-7/48)], !₂[(1/3), (-2/3), (-1/48)], !₂[0, (-1/2), (-7/48)], !₂[(1/2), (-1/2), (-7/48)], !₂[(-1/2), (1/2), (-7/48)], !₂[0, 0, (5/16)], !₂[(-1/6), (1/3), (-13/48)], !₂[(1/6), (-1/3), (-13/48)]]

theorem rp13II0 : cell13II0 = convexHull ℝ (Set.range rv13II0_0) := by
  rw [cell13II0, Cert.piece, hullL]; congr 1
  simp only [c13ii0Cert, c13ii0Corners, cornerSet_cons, cornerSet_nil, insert_empty_eq, toSp_lit, rv13II0_0, Matrix.range_cons, Matrix.range_empty, Set.union_empty, Set.singleton_union]
  norm_num

/-- 13-II-0: the piece is the hull of its 16 corners -/
theorem area3_13II0_hull : cell13II0 = convexHull ℝ (Set.range rv13II0_0) := by
  rw [rp13II0]

set_option maxHeartbeats 8000000 in
/-- **Goldberg's row of 13-II-0** (the cell in the frame of the layers): 16 corners, 13 faces, 27 edges, formula 2092-6(10) -/
theorem area3_13II0_row_frame :
    Octahedra.FaceData (cell13II0) 16 13 27 [(6, 2), (5, 0), (4, 9), (3, 2)] [(4, 6), (3, 10)] := by
  refine faceData_of_slack ![!₂[(1/3), (1/3), (-1/48)], !₂[(2/3), (-1/3), (7/48)], !₂[(2/3), (-1/3), (-1/48)], !₂[(-1/3), (-1/3), (7/48)], !₂[(-1/3), (-1/3), (-1/48)], !₂[(-2/3), (1/3), (-1/48)], !₂[(-1/3), (2/3), (7/48)], !₂[(-1/3), (2/3), (-1/48)], !₂[0, (1/2), (-7/48)], !₂[(1/3), (-2/3), (-1/48)], !₂[0, (-1/2), (-7/48)], !₂[(1/2), (-1/2), (-7/48)], !₂[(-1/2), (1/2), (-7/48)], !₂[0, 0, (5/16)], !₂[(-1/6), (1/3), (-13/48)], !₂[(1/6), (-1/3), (-13/48)]]
    ![(!₂[(-2), (-1), (-4)], (13/12)), (!₂[(-2), (-1), 0], 1), (!₂[(-1), (-2), 0], 1), (!₂[(-1), 0, 2], (5/8)), (!₂[(-1), 1, 0], 1), (!₂[0, (-3), (-4)], (25/12)), (!₂[0, (-1), 2], (5/8)), (!₂[0, 3, (-4)], (25/12)), (!₂[1, (-1), 0], 1), (!₂[1, 1, 2], (5/8)), (!₂[1, 2, 0], 1), (!₂[2, 1, (-4)], (13/12)), (!₂[2, 1, 0], 1)]
    ![![false, false, false, false, false, false, false, false, false, true, true, true, true], ![false, false, false, false, false, false, true, false, true, true, false, false, true], ![false, false, false, false, false, false, false, false, true, false, false, true, true], ![false, true, true, true, false, false, true, false, false, false, false, false, false], ![true, true, true, false, false, false, false, false, false, false, false, false, false], ![true, true, false, true, true, false, false, false, false, false, false, false, false], ![false, false, false, true, true, false, false, false, false, true, true, false, false], ![false, false, false, false, true, false, false, true, false, false, true, false, false], ![false, false, false, false, false, false, false, true, false, false, true, true, false], ![false, false, true, false, false, true, true, false, true, false, false, false, false], ![true, false, true, false, false, true, false, false, false, false, false, false, false], ![false, false, false, false, false, true, false, false, true, false, false, true, false], ![true, false, false, false, true, false, false, true, false, false, false, false, false], ![false, false, false, true, false, false, true, false, false, true, false, false, false], ![true, false, false, false, false, false, false, true, false, false, false, true, false], ![true, false, false, false, false, true, false, false, false, false, false, true, false]]
    ![![2, 2, 2, 1, 1, 3, 1, 1, 1, 0, 0, 0, 0], ![(8/3), 2, 1, 1, 2, (5/3), 0, (11/3), 0, 0, 1, (2/3), 0], ![2, 2, 1, (4/3), 2, 1, (1/3), 3, 0, (1/3), 1, 0, 0], ![(2/3), 0, 0, 0, 1, (5/3), 0, (11/3), 1, 1, 2, (8/3), 2], ![0, 0, 0, (1/3), 1, 1, (1/3), 3, 1, (4/3), 2, 2, 2], ![0, 0, 1, 0, 0, 3, 1, 1, 2, 1, 1, 2, 2], ![(5/3), 1, 2, 0, 0, (14/3), 1, (2/3), 2, 0, 0, (5/3), 1], ![1, 1, 2, (1/3), 0, 4, (4/3), 0, 2, (1/3), 0, 1, 1], ![1, (3/2), 2, (11/12), (1/2), 3, (17/12), 0, (3/2), (5/12), 0, 0, (1/2)], ![1, 1, 0, 1, 2, 0, 0, 4, 0, 1, 2, 1, 1], ![0, (1/2), 0, (11/12), (3/2), 0, (5/12), 3, (1/2), (17/12), 2, 1, (3/2)], ![1, (3/2), (1/2), (17/12), 2, 0, (5/12), 3, 0, (11/12), (3/2), 0, (1/2)], ![0, (1/2), (3/2), (5/12), 0, 3, (17/12), 0, 2, (11/12), (1/2), 1, (3/2)], ![(7/3), 1, 1, 0, 1, (10/3), 0, (10/3), 1, 0, 1, (7/3), 1], ![0, 1, (3/2), 1, (1/2), 2, (3/2), 0, (3/2), 1, (1/2), 0, 1], ![0, 1, (1/2), (4/3), (3/2), 0, (5/6), 2, (1/2), (4/3), (3/2), 0, 1]]
    ![(4, 5, 10, 1, 2), (3, 4, 5, 2, 3), (3, 4, 9, 1, 3), (3, 5, 6, 1, 2), (5, 6, 7, 3, 0), (9, 10, 11, 2, 6), (1, 9, 3, 8, 9), (7, 8, 12, 10, 4), (1, 2, 9, 12, 6), (0, 1, 6, 12, 10), (0, 6, 7, 9, 11), (0, 2, 8, 12, 9), (0, 1, 2, 9, 10)] (area3_13II0_hull.trans rfl) ?_ (by decide) (by decide) (by decide) (by decide)
  intro i j
  fin_cases i <;> fin_cases j
  · show inner ℝ (!₂[(-2), (-1), (-4)] : Space) (!₂[(1/3), (1/3), (-1/48)] : Space) + 2 = (13/12) ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), 0] : Space) (!₂[(1/3), (1/3), (-1/48)] : Space) + 2 = 1 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-2), 0] : Space) (!₂[(1/3), (1/3), (-1/48)] : Space) + 2 = 1 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 0, 2] : Space) (!₂[(1/3), (1/3), (-1/48)] : Space) + 1 = (5/8) ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, 0] : Space) (!₂[(1/3), (1/3), (-1/48)] : Space) + 1 = 1 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-3), (-4)] : Space) (!₂[(1/3), (1/3), (-1/48)] : Space) + 3 = (25/12) ∧ (0:ℝ) < 3
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-1), 2] : Space) (!₂[(1/3), (1/3), (-1/48)] : Space) + 1 = (5/8) ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 3, (-4)] : Space) (!₂[(1/3), (1/3), (-1/48)] : Space) + 1 = (25/12) ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 0] : Space) (!₂[(1/3), (1/3), (-1/48)] : Space) + 1 = 1 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 1, 2] : Space) (!₂[(1/3), (1/3), (-1/48)] : Space) + 0 = (5/8) ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, 2, 0] : Space) (!₂[(1/3), (1/3), (-1/48)] : Space) + 0 = 1 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[2, 1, (-4)] : Space) (!₂[(1/3), (1/3), (-1/48)] : Space) + 0 = (13/12) ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[2, 1, 0] : Space) (!₂[(1/3), (1/3), (-1/48)] : Space) + 0 = 1 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-2), (-1), (-4)] : Space) (!₂[(2/3), (-1/3), (7/48)] : Space) + (8/3) = (13/12) ∧ (0:ℝ) < (8/3)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), 0] : Space) (!₂[(2/3), (-1/3), (7/48)] : Space) + 2 = 1 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-2), 0] : Space) (!₂[(2/3), (-1/3), (7/48)] : Space) + 1 = 1 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 0, 2] : Space) (!₂[(2/3), (-1/3), (7/48)] : Space) + 1 = (5/8) ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, 0] : Space) (!₂[(2/3), (-1/3), (7/48)] : Space) + 2 = 1 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-3), (-4)] : Space) (!₂[(2/3), (-1/3), (7/48)] : Space) + (5/3) = (25/12) ∧ (0:ℝ) < (5/3)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-1), 2] : Space) (!₂[(2/3), (-1/3), (7/48)] : Space) + 0 = (5/8) ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[0, 3, (-4)] : Space) (!₂[(2/3), (-1/3), (7/48)] : Space) + (11/3) = (25/12) ∧ (0:ℝ) < (11/3)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 0] : Space) (!₂[(2/3), (-1/3), (7/48)] : Space) + 0 = 1 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, 1, 2] : Space) (!₂[(2/3), (-1/3), (7/48)] : Space) + 0 = (5/8) ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, 2, 0] : Space) (!₂[(2/3), (-1/3), (7/48)] : Space) + 1 = 1 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, (-4)] : Space) (!₂[(2/3), (-1/3), (7/48)] : Space) + (2/3) = (13/12) ∧ (0:ℝ) < (2/3)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, 0] : Space) (!₂[(2/3), (-1/3), (7/48)] : Space) + 0 = 1 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-2), (-1), (-4)] : Space) (!₂[(2/3), (-1/3), (-1/48)] : Space) + 2 = (13/12) ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), 0] : Space) (!₂[(2/3), (-1/3), (-1/48)] : Space) + 2 = 1 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-2), 0] : Space) (!₂[(2/3), (-1/3), (-1/48)] : Space) + 1 = 1 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 0, 2] : Space) (!₂[(2/3), (-1/3), (-1/48)] : Space) + (4/3) = (5/8) ∧ (0:ℝ) < (4/3)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, 0] : Space) (!₂[(2/3), (-1/3), (-1/48)] : Space) + 2 = 1 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-3), (-4)] : Space) (!₂[(2/3), (-1/3), (-1/48)] : Space) + 1 = (25/12) ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-1), 2] : Space) (!₂[(2/3), (-1/3), (-1/48)] : Space) + (1/3) = (5/8) ∧ (0:ℝ) < (1/3)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 3, (-4)] : Space) (!₂[(2/3), (-1/3), (-1/48)] : Space) + 3 = (25/12) ∧ (0:ℝ) < 3
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 0] : Space) (!₂[(2/3), (-1/3), (-1/48)] : Space) + 0 = 1 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, 1, 2] : Space) (!₂[(2/3), (-1/3), (-1/48)] : Space) + (1/3) = (5/8) ∧ (0:ℝ) < (1/3)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 2, 0] : Space) (!₂[(2/3), (-1/3), (-1/48)] : Space) + 1 = 1 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, (-4)] : Space) (!₂[(2/3), (-1/3), (-1/48)] : Space) + 0 = (13/12) ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[2, 1, 0] : Space) (!₂[(2/3), (-1/3), (-1/48)] : Space) + 0 = 1 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-2), (-1), (-4)] : Space) (!₂[(-1/3), (-1/3), (7/48)] : Space) + (2/3) = (13/12) ∧ (0:ℝ) < (2/3)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), 0] : Space) (!₂[(-1/3), (-1/3), (7/48)] : Space) + 0 = 1 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), (-2), 0] : Space) (!₂[(-1/3), (-1/3), (7/48)] : Space) + 0 = 1 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), 0, 2] : Space) (!₂[(-1/3), (-1/3), (7/48)] : Space) + 0 = (5/8) ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), 1, 0] : Space) (!₂[(-1/3), (-1/3), (7/48)] : Space) + 1 = 1 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-3), (-4)] : Space) (!₂[(-1/3), (-1/3), (7/48)] : Space) + (5/3) = (25/12) ∧ (0:ℝ) < (5/3)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-1), 2] : Space) (!₂[(-1/3), (-1/3), (7/48)] : Space) + 0 = (5/8) ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[0, 3, (-4)] : Space) (!₂[(-1/3), (-1/3), (7/48)] : Space) + (11/3) = (25/12) ∧ (0:ℝ) < (11/3)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 0] : Space) (!₂[(-1/3), (-1/3), (7/48)] : Space) + 1 = 1 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 1, 2] : Space) (!₂[(-1/3), (-1/3), (7/48)] : Space) + 1 = (5/8) ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 2, 0] : Space) (!₂[(-1/3), (-1/3), (7/48)] : Space) + 2 = 1 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, (-4)] : Space) (!₂[(-1/3), (-1/3), (7/48)] : Space) + (8/3) = (13/12) ∧ (0:ℝ) < (8/3)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, 0] : Space) (!₂[(-1/3), (-1/3), (7/48)] : Space) + 2 = 1 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), (-4)] : Space) (!₂[(-1/3), (-1/3), (-1/48)] : Space) + 0 = (13/12) ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-2), (-1), 0] : Space) (!₂[(-1/3), (-1/3), (-1/48)] : Space) + 0 = 1 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), (-2), 0] : Space) (!₂[(-1/3), (-1/3), (-1/48)] : Space) + 0 = 1 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), 0, 2] : Space) (!₂[(-1/3), (-1/3), (-1/48)] : Space) + (1/3) = (5/8) ∧ (0:ℝ) < (1/3)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, 0] : Space) (!₂[(-1/3), (-1/3), (-1/48)] : Space) + 1 = 1 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-3), (-4)] : Space) (!₂[(-1/3), (-1/3), (-1/48)] : Space) + 1 = (25/12) ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-1), 2] : Space) (!₂[(-1/3), (-1/3), (-1/48)] : Space) + (1/3) = (5/8) ∧ (0:ℝ) < (1/3)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 3, (-4)] : Space) (!₂[(-1/3), (-1/3), (-1/48)] : Space) + 3 = (25/12) ∧ (0:ℝ) < 3
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 0] : Space) (!₂[(-1/3), (-1/3), (-1/48)] : Space) + 1 = 1 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 1, 2] : Space) (!₂[(-1/3), (-1/3), (-1/48)] : Space) + (4/3) = (5/8) ∧ (0:ℝ) < (4/3)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 2, 0] : Space) (!₂[(-1/3), (-1/3), (-1/48)] : Space) + 2 = 1 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, (-4)] : Space) (!₂[(-1/3), (-1/3), (-1/48)] : Space) + 2 = (13/12) ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, 0] : Space) (!₂[(-1/3), (-1/3), (-1/48)] : Space) + 2 = 1 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), (-4)] : Space) (!₂[(-2/3), (1/3), (-1/48)] : Space) + 0 = (13/12) ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-2), (-1), 0] : Space) (!₂[(-2/3), (1/3), (-1/48)] : Space) + 0 = 1 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), (-2), 0] : Space) (!₂[(-2/3), (1/3), (-1/48)] : Space) + 1 = 1 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 0, 2] : Space) (!₂[(-2/3), (1/3), (-1/48)] : Space) + 0 = (5/8) ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), 1, 0] : Space) (!₂[(-2/3), (1/3), (-1/48)] : Space) + 0 = 1 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[0, (-3), (-4)] : Space) (!₂[(-2/3), (1/3), (-1/48)] : Space) + 3 = (25/12) ∧ (0:ℝ) < 3
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-1), 2] : Space) (!₂[(-2/3), (1/3), (-1/48)] : Space) + 1 = (5/8) ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 3, (-4)] : Space) (!₂[(-2/3), (1/3), (-1/48)] : Space) + 1 = (25/12) ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 0] : Space) (!₂[(-2/3), (1/3), (-1/48)] : Space) + 2 = 1 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 1, 2] : Space) (!₂[(-2/3), (1/3), (-1/48)] : Space) + 1 = (5/8) ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 2, 0] : Space) (!₂[(-2/3), (1/3), (-1/48)] : Space) + 1 = 1 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, (-4)] : Space) (!₂[(-2/3), (1/3), (-1/48)] : Space) + 2 = (13/12) ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, 0] : Space) (!₂[(-2/3), (1/3), (-1/48)] : Space) + 2 = 1 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), (-4)] : Space) (!₂[(-1/3), (2/3), (7/48)] : Space) + (5/3) = (13/12) ∧ (0:ℝ) < (5/3)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), 0] : Space) (!₂[(-1/3), (2/3), (7/48)] : Space) + 1 = 1 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-2), 0] : Space) (!₂[(-1/3), (2/3), (7/48)] : Space) + 2 = 1 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 0, 2] : Space) (!₂[(-1/3), (2/3), (7/48)] : Space) + 0 = (5/8) ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), 1, 0] : Space) (!₂[(-1/3), (2/3), (7/48)] : Space) + 0 = 1 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[0, (-3), (-4)] : Space) (!₂[(-1/3), (2/3), (7/48)] : Space) + (14/3) = (25/12) ∧ (0:ℝ) < (14/3)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-1), 2] : Space) (!₂[(-1/3), (2/3), (7/48)] : Space) + 1 = (5/8) ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 3, (-4)] : Space) (!₂[(-1/3), (2/3), (7/48)] : Space) + (2/3) = (25/12) ∧ (0:ℝ) < (2/3)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 0] : Space) (!₂[(-1/3), (2/3), (7/48)] : Space) + 2 = 1 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 1, 2] : Space) (!₂[(-1/3), (2/3), (7/48)] : Space) + 0 = (5/8) ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, 2, 0] : Space) (!₂[(-1/3), (2/3), (7/48)] : Space) + 0 = 1 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[2, 1, (-4)] : Space) (!₂[(-1/3), (2/3), (7/48)] : Space) + (5/3) = (13/12) ∧ (0:ℝ) < (5/3)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, 0] : Space) (!₂[(-1/3), (2/3), (7/48)] : Space) + 1 = 1 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), (-4)] : Space) (!₂[(-1/3), (2/3), (-1/48)] : Space) + 1 = (13/12) ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), 0] : Space) (!₂[(-1/3), (2/3), (-1/48)] : Space) + 1 = 1 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-2), 0] : Space) (!₂[(-1/3), (2/3), (-1/48)] : Space) + 2 = 1 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 0, 2] : Space) (!₂[(-1/3), (2/3), (-1/48)] : Space) + (1/3) = (5/8) ∧ (0:ℝ) < (1/3)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, 0] : Space) (!₂[(-1/3), (2/3), (-1/48)] : Space) + 0 = 1 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[0, (-3), (-4)] : Space) (!₂[(-1/3), (2/3), (-1/48)] : Space) + 4 = (25/12) ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-1), 2] : Space) (!₂[(-1/3), (2/3), (-1/48)] : Space) + (4/3) = (5/8) ∧ (0:ℝ) < (4/3)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 3, (-4)] : Space) (!₂[(-1/3), (2/3), (-1/48)] : Space) + 0 = (25/12) ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, (-1), 0] : Space) (!₂[(-1/3), (2/3), (-1/48)] : Space) + 2 = 1 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 1, 2] : Space) (!₂[(-1/3), (2/3), (-1/48)] : Space) + (1/3) = (5/8) ∧ (0:ℝ) < (1/3)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 2, 0] : Space) (!₂[(-1/3), (2/3), (-1/48)] : Space) + 0 = 1 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[2, 1, (-4)] : Space) (!₂[(-1/3), (2/3), (-1/48)] : Space) + 1 = (13/12) ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, 0] : Space) (!₂[(-1/3), (2/3), (-1/48)] : Space) + 1 = 1 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), (-4)] : Space) (!₂[0, (1/2), (-7/48)] : Space) + 1 = (13/12) ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), 0] : Space) (!₂[0, (1/2), (-7/48)] : Space) + (3/2) = 1 ∧ (0:ℝ) < (3/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-2), 0] : Space) (!₂[0, (1/2), (-7/48)] : Space) + 2 = 1 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 0, 2] : Space) (!₂[0, (1/2), (-7/48)] : Space) + (11/12) = (5/8) ∧ (0:ℝ) < (11/12)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, 0] : Space) (!₂[0, (1/2), (-7/48)] : Space) + (1/2) = 1 ∧ (0:ℝ) < (1/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-3), (-4)] : Space) (!₂[0, (1/2), (-7/48)] : Space) + 3 = (25/12) ∧ (0:ℝ) < 3
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-1), 2] : Space) (!₂[0, (1/2), (-7/48)] : Space) + (17/12) = (5/8) ∧ (0:ℝ) < (17/12)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 3, (-4)] : Space) (!₂[0, (1/2), (-7/48)] : Space) + 0 = (25/12) ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, (-1), 0] : Space) (!₂[0, (1/2), (-7/48)] : Space) + (3/2) = 1 ∧ (0:ℝ) < (3/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 1, 2] : Space) (!₂[0, (1/2), (-7/48)] : Space) + (5/12) = (5/8) ∧ (0:ℝ) < (5/12)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 2, 0] : Space) (!₂[0, (1/2), (-7/48)] : Space) + 0 = 1 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[2, 1, (-4)] : Space) (!₂[0, (1/2), (-7/48)] : Space) + 0 = (13/12) ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[2, 1, 0] : Space) (!₂[0, (1/2), (-7/48)] : Space) + (1/2) = 1 ∧ (0:ℝ) < (1/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), (-4)] : Space) (!₂[(1/3), (-2/3), (-1/48)] : Space) + 1 = (13/12) ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), 0] : Space) (!₂[(1/3), (-2/3), (-1/48)] : Space) + 1 = 1 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-2), 0] : Space) (!₂[(1/3), (-2/3), (-1/48)] : Space) + 0 = 1 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), 0, 2] : Space) (!₂[(1/3), (-2/3), (-1/48)] : Space) + 1 = (5/8) ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, 0] : Space) (!₂[(1/3), (-2/3), (-1/48)] : Space) + 2 = 1 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-3), (-4)] : Space) (!₂[(1/3), (-2/3), (-1/48)] : Space) + 0 = (25/12) ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[0, (-1), 2] : Space) (!₂[(1/3), (-2/3), (-1/48)] : Space) + 0 = (5/8) ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[0, 3, (-4)] : Space) (!₂[(1/3), (-2/3), (-1/48)] : Space) + 4 = (25/12) ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 0] : Space) (!₂[(1/3), (-2/3), (-1/48)] : Space) + 0 = 1 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, 1, 2] : Space) (!₂[(1/3), (-2/3), (-1/48)] : Space) + 1 = (5/8) ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 2, 0] : Space) (!₂[(1/3), (-2/3), (-1/48)] : Space) + 2 = 1 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, (-4)] : Space) (!₂[(1/3), (-2/3), (-1/48)] : Space) + 1 = (13/12) ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, 0] : Space) (!₂[(1/3), (-2/3), (-1/48)] : Space) + 1 = 1 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), (-4)] : Space) (!₂[0, (-1/2), (-7/48)] : Space) + 0 = (13/12) ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-2), (-1), 0] : Space) (!₂[0, (-1/2), (-7/48)] : Space) + (1/2) = 1 ∧ (0:ℝ) < (1/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-2), 0] : Space) (!₂[0, (-1/2), (-7/48)] : Space) + 0 = 1 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), 0, 2] : Space) (!₂[0, (-1/2), (-7/48)] : Space) + (11/12) = (5/8) ∧ (0:ℝ) < (11/12)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, 0] : Space) (!₂[0, (-1/2), (-7/48)] : Space) + (3/2) = 1 ∧ (0:ℝ) < (3/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-3), (-4)] : Space) (!₂[0, (-1/2), (-7/48)] : Space) + 0 = (25/12) ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[0, (-1), 2] : Space) (!₂[0, (-1/2), (-7/48)] : Space) + (5/12) = (5/8) ∧ (0:ℝ) < (5/12)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 3, (-4)] : Space) (!₂[0, (-1/2), (-7/48)] : Space) + 3 = (25/12) ∧ (0:ℝ) < 3
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 0] : Space) (!₂[0, (-1/2), (-7/48)] : Space) + (1/2) = 1 ∧ (0:ℝ) < (1/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 1, 2] : Space) (!₂[0, (-1/2), (-7/48)] : Space) + (17/12) = (5/8) ∧ (0:ℝ) < (17/12)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 2, 0] : Space) (!₂[0, (-1/2), (-7/48)] : Space) + 2 = 1 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, (-4)] : Space) (!₂[0, (-1/2), (-7/48)] : Space) + 1 = (13/12) ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, 0] : Space) (!₂[0, (-1/2), (-7/48)] : Space) + (3/2) = 1 ∧ (0:ℝ) < (3/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), (-4)] : Space) (!₂[(1/2), (-1/2), (-7/48)] : Space) + 1 = (13/12) ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), 0] : Space) (!₂[(1/2), (-1/2), (-7/48)] : Space) + (3/2) = 1 ∧ (0:ℝ) < (3/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-2), 0] : Space) (!₂[(1/2), (-1/2), (-7/48)] : Space) + (1/2) = 1 ∧ (0:ℝ) < (1/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 0, 2] : Space) (!₂[(1/2), (-1/2), (-7/48)] : Space) + (17/12) = (5/8) ∧ (0:ℝ) < (17/12)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, 0] : Space) (!₂[(1/2), (-1/2), (-7/48)] : Space) + 2 = 1 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-3), (-4)] : Space) (!₂[(1/2), (-1/2), (-7/48)] : Space) + 0 = (25/12) ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[0, (-1), 2] : Space) (!₂[(1/2), (-1/2), (-7/48)] : Space) + (5/12) = (5/8) ∧ (0:ℝ) < (5/12)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 3, (-4)] : Space) (!₂[(1/2), (-1/2), (-7/48)] : Space) + 3 = (25/12) ∧ (0:ℝ) < 3
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 0] : Space) (!₂[(1/2), (-1/2), (-7/48)] : Space) + 0 = 1 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, 1, 2] : Space) (!₂[(1/2), (-1/2), (-7/48)] : Space) + (11/12) = (5/8) ∧ (0:ℝ) < (11/12)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 2, 0] : Space) (!₂[(1/2), (-1/2), (-7/48)] : Space) + (3/2) = 1 ∧ (0:ℝ) < (3/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, (-4)] : Space) (!₂[(1/2), (-1/2), (-7/48)] : Space) + 0 = (13/12) ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[2, 1, 0] : Space) (!₂[(1/2), (-1/2), (-7/48)] : Space) + (1/2) = 1 ∧ (0:ℝ) < (1/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), (-4)] : Space) (!₂[(-1/2), (1/2), (-7/48)] : Space) + 0 = (13/12) ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-2), (-1), 0] : Space) (!₂[(-1/2), (1/2), (-7/48)] : Space) + (1/2) = 1 ∧ (0:ℝ) < (1/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-2), 0] : Space) (!₂[(-1/2), (1/2), (-7/48)] : Space) + (3/2) = 1 ∧ (0:ℝ) < (3/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 0, 2] : Space) (!₂[(-1/2), (1/2), (-7/48)] : Space) + (5/12) = (5/8) ∧ (0:ℝ) < (5/12)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, 0] : Space) (!₂[(-1/2), (1/2), (-7/48)] : Space) + 0 = 1 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[0, (-3), (-4)] : Space) (!₂[(-1/2), (1/2), (-7/48)] : Space) + 3 = (25/12) ∧ (0:ℝ) < 3
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-1), 2] : Space) (!₂[(-1/2), (1/2), (-7/48)] : Space) + (17/12) = (5/8) ∧ (0:ℝ) < (17/12)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 3, (-4)] : Space) (!₂[(-1/2), (1/2), (-7/48)] : Space) + 0 = (25/12) ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, (-1), 0] : Space) (!₂[(-1/2), (1/2), (-7/48)] : Space) + 2 = 1 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 1, 2] : Space) (!₂[(-1/2), (1/2), (-7/48)] : Space) + (11/12) = (5/8) ∧ (0:ℝ) < (11/12)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 2, 0] : Space) (!₂[(-1/2), (1/2), (-7/48)] : Space) + (1/2) = 1 ∧ (0:ℝ) < (1/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, (-4)] : Space) (!₂[(-1/2), (1/2), (-7/48)] : Space) + 1 = (13/12) ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, 0] : Space) (!₂[(-1/2), (1/2), (-7/48)] : Space) + (3/2) = 1 ∧ (0:ℝ) < (3/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), (-4)] : Space) (!₂[0, 0, (5/16)] : Space) + (7/3) = (13/12) ∧ (0:ℝ) < (7/3)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), 0] : Space) (!₂[0, 0, (5/16)] : Space) + 1 = 1 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-2), 0] : Space) (!₂[0, 0, (5/16)] : Space) + 1 = 1 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 0, 2] : Space) (!₂[0, 0, (5/16)] : Space) + 0 = (5/8) ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), 1, 0] : Space) (!₂[0, 0, (5/16)] : Space) + 1 = 1 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-3), (-4)] : Space) (!₂[0, 0, (5/16)] : Space) + (10/3) = (25/12) ∧ (0:ℝ) < (10/3)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-1), 2] : Space) (!₂[0, 0, (5/16)] : Space) + 0 = (5/8) ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[0, 3, (-4)] : Space) (!₂[0, 0, (5/16)] : Space) + (10/3) = (25/12) ∧ (0:ℝ) < (10/3)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 0] : Space) (!₂[0, 0, (5/16)] : Space) + 1 = 1 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 1, 2] : Space) (!₂[0, 0, (5/16)] : Space) + 0 = (5/8) ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, 2, 0] : Space) (!₂[0, 0, (5/16)] : Space) + 1 = 1 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, (-4)] : Space) (!₂[0, 0, (5/16)] : Space) + (7/3) = (13/12) ∧ (0:ℝ) < (7/3)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, 0] : Space) (!₂[0, 0, (5/16)] : Space) + 1 = 1 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), (-4)] : Space) (!₂[(-1/6), (1/3), (-13/48)] : Space) + 0 = (13/12) ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-2), (-1), 0] : Space) (!₂[(-1/6), (1/3), (-13/48)] : Space) + 1 = 1 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-2), 0] : Space) (!₂[(-1/6), (1/3), (-13/48)] : Space) + (3/2) = 1 ∧ (0:ℝ) < (3/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 0, 2] : Space) (!₂[(-1/6), (1/3), (-13/48)] : Space) + 1 = (5/8) ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, 0] : Space) (!₂[(-1/6), (1/3), (-13/48)] : Space) + (1/2) = 1 ∧ (0:ℝ) < (1/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-3), (-4)] : Space) (!₂[(-1/6), (1/3), (-13/48)] : Space) + 2 = (25/12) ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-1), 2] : Space) (!₂[(-1/6), (1/3), (-13/48)] : Space) + (3/2) = (5/8) ∧ (0:ℝ) < (3/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 3, (-4)] : Space) (!₂[(-1/6), (1/3), (-13/48)] : Space) + 0 = (25/12) ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, (-1), 0] : Space) (!₂[(-1/6), (1/3), (-13/48)] : Space) + (3/2) = 1 ∧ (0:ℝ) < (3/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 1, 2] : Space) (!₂[(-1/6), (1/3), (-13/48)] : Space) + 1 = (5/8) ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 2, 0] : Space) (!₂[(-1/6), (1/3), (-13/48)] : Space) + (1/2) = 1 ∧ (0:ℝ) < (1/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, (-4)] : Space) (!₂[(-1/6), (1/3), (-13/48)] : Space) + 0 = (13/12) ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[2, 1, 0] : Space) (!₂[(-1/6), (1/3), (-13/48)] : Space) + 1 = 1 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), (-4)] : Space) (!₂[(1/6), (-1/3), (-13/48)] : Space) + 0 = (13/12) ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-2), (-1), 0] : Space) (!₂[(1/6), (-1/3), (-13/48)] : Space) + 1 = 1 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-2), 0] : Space) (!₂[(1/6), (-1/3), (-13/48)] : Space) + (1/2) = 1 ∧ (0:ℝ) < (1/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 0, 2] : Space) (!₂[(1/6), (-1/3), (-13/48)] : Space) + (4/3) = (5/8) ∧ (0:ℝ) < (4/3)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, 0] : Space) (!₂[(1/6), (-1/3), (-13/48)] : Space) + (3/2) = 1 ∧ (0:ℝ) < (3/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-3), (-4)] : Space) (!₂[(1/6), (-1/3), (-13/48)] : Space) + 0 = (25/12) ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[0, (-1), 2] : Space) (!₂[(1/6), (-1/3), (-13/48)] : Space) + (5/6) = (5/8) ∧ (0:ℝ) < (5/6)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 3, (-4)] : Space) (!₂[(1/6), (-1/3), (-13/48)] : Space) + 2 = (25/12) ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 0] : Space) (!₂[(1/6), (-1/3), (-13/48)] : Space) + (1/2) = 1 ∧ (0:ℝ) < (1/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 1, 2] : Space) (!₂[(1/6), (-1/3), (-13/48)] : Space) + (4/3) = (5/8) ∧ (0:ℝ) < (4/3)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 2, 0] : Space) (!₂[(1/6), (-1/3), (-13/48)] : Space) + (3/2) = 1 ∧ (0:ℝ) < (3/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, (-4)] : Space) (!₂[(1/6), (-1/3), (-13/48)] : Space) + 0 = (13/12) ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[2, 1, 0] : Space) (!₂[(1/6), (-1/3), (-13/48)] : Space) + 1 = 1 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩

#print axioms area3_13II0_row_frame

/-- **Goldberg's row of 13-II-0**: the true cell, the image by `hexF` -/
theorem area3_13II0_row :
    Octahedra.FaceData (hexF '' (cell13II0)) 16 13 27 [(6, 2), (5, 0), (4, 9), (3, 2)] [(4, 6), (3, 10)] :=
  faceData_image area3_13II0_row_frame hexF.toContinuousLinearEquiv

#print axioms area3_13II0_row

end GoldbergRevisited
