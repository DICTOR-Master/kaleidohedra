import Area3Cell14
import GoldbergRevisited.P4FamCert
/-!
# Area 3 (29 Dec 2026): Goldberg's row of 14-IV in Lean

Written by `scripts/area3_gen_rows.py` of the atlas study. The certificate cell of `area3_14IV`.
The piece is proved equal to the convex hull of its listed corners (`area3_14IV_hull`: the parent cut by one plane at a time,
`hull_cut` of the Part IV library), and the row (corners, faces, edges, faces by number of corners, corners by number of
faces) is `Octahedra.FaceData` by `faceData_of_slack` (`area3_14IV_row`). With Claude (Anthropic).
-/
namespace GoldbergRevisited
open Set

noncomputable def rv14IV_0 : Fin 24 → Space := ![!₂[(1/3), (1/3), (3/8)], !₂[(1/3), (1/3), (-3/8)], !₂[(2/3), (-1/3), (3/8)], !₂[(2/3), (-1/3), (-3/8)], !₂[(-1/3), (-1/3), (3/8)], !₂[(-1/3), (-1/3), (-3/8)], !₂[(-2/3), (1/3), (3/8)], !₂[(-2/3), (1/3), (-3/8)], !₂[(-1/3), (2/3), (3/8)], !₂[(-1/3), (2/3), (-3/8)], !₂[0, (1/2), (1/2)], !₂[0, (1/2), (-1/2)], !₂[(1/3), (-2/3), (3/8)], !₂[(1/3), (-2/3), (-3/8)], !₂[0, (-1/2), (1/2)], !₂[0, (-1/2), (-1/2)], !₂[(1/2), (-1/2), (1/2)], !₂[(1/2), (-1/2), (-1/2)], !₂[(-1/2), (1/2), (1/2)], !₂[(-1/2), (1/2), (-1/2)], !₂[(-1/6), (1/3), (5/8)], !₂[(1/6), (-1/3), (5/8)], !₂[(-1/6), (1/3), (-5/8)], !₂[(1/6), (-1/3), (-5/8)]]

theorem rp14IV : cell14IV = convexHull ℝ (Set.range rv14IV_0) := by
  rw [cell14IV, Cert.piece, hullL]; congr 1
  simp only [c14Cert, c14Corners, cornerSet_cons, cornerSet_nil, insert_empty_eq, toSp_lit, rv14IV_0, Matrix.range_cons, Matrix.range_empty, Set.union_empty, Set.singleton_union]
  norm_num

/-- 14-IV: the piece is the hull of its 24 corners -/
theorem area3_14IV_hull : cell14IV = convexHull ℝ (Set.range rv14IV_0) := by
  rw [rp14IV]

set_option maxHeartbeats 8000000 in
/-- **Goldberg's row of 14-IV** (the cell in the frame of the layers): 24 corners, 14 faces, 36 edges, formula 8060-(24) -/
theorem area3_14IV_row_frame :
    Octahedra.FaceData (cell14IV) 24 14 36 [(6, 8), (5, 0), (4, 6), (3, 0)] [(3, 24)] := by
  refine faceData_of_slack ![!₂[(1/3), (1/3), (3/8)], !₂[(1/3), (1/3), (-3/8)], !₂[(2/3), (-1/3), (3/8)], !₂[(2/3), (-1/3), (-3/8)], !₂[(-1/3), (-1/3), (3/8)], !₂[(-1/3), (-1/3), (-3/8)], !₂[(-2/3), (1/3), (3/8)], !₂[(-2/3), (1/3), (-3/8)], !₂[(-1/3), (2/3), (3/8)], !₂[(-1/3), (2/3), (-3/8)], !₂[0, (1/2), (1/2)], !₂[0, (1/2), (-1/2)], !₂[(1/3), (-2/3), (3/8)], !₂[(1/3), (-2/3), (-3/8)], !₂[0, (-1/2), (1/2)], !₂[0, (-1/2), (-1/2)], !₂[(1/2), (-1/2), (1/2)], !₂[(1/2), (-1/2), (-1/2)], !₂[(-1/2), (1/2), (1/2)], !₂[(-1/2), (1/2), (-1/2)], !₂[(-1/6), (1/3), (5/8)], !₂[(1/6), (-1/3), (5/8)], !₂[(-1/6), (1/3), (-5/8)], !₂[(1/6), (-1/3), (-5/8)]]
    ![(!₂[(-2), (-1), (-4)], (5/2)), (!₂[(-2), (-1), 0], 1), (!₂[(-2), (-1), 4], (5/2)), (!₂[(-1), (-2), 0], 1), (!₂[(-1), 1, 0], 1), (!₂[0, (-3), (-4)], (7/2)), (!₂[0, (-3), 4], (7/2)), (!₂[0, 3, (-4)], (7/2)), (!₂[0, 3, 4], (7/2)), (!₂[1, (-1), 0], 1), (!₂[1, 2, 0], 1), (!₂[2, 1, (-4)], (5/2)), (!₂[2, 1, 0], 1), (!₂[2, 1, 4], (5/2))]
    ![![false, false, false, false, false, false, false, false, false, false, true, false, true, true], ![false, false, false, false, false, false, false, false, false, false, true, true, true, false], ![false, false, false, false, false, false, false, false, false, true, false, false, true, true], ![false, false, false, false, false, false, false, false, false, true, false, true, true, false], ![false, true, true, true, false, false, false, false, false, false, false, false, false, false], ![true, true, false, true, false, false, false, false, false, false, false, false, false, false], ![false, true, true, false, true, false, false, false, false, false, false, false, false, false], ![true, true, false, false, true, false, false, false, false, false, false, false, false, false], ![false, false, false, false, true, false, false, false, true, false, true, false, false, false], ![false, false, false, false, true, false, false, true, false, false, true, false, false, false], ![false, false, false, false, false, false, false, false, true, false, true, false, false, true], ![false, false, false, false, false, false, false, true, false, false, true, true, false, false], ![false, false, false, true, false, false, true, false, false, true, false, false, false, false], ![false, false, false, true, false, true, false, false, false, true, false, false, false, false], ![false, false, true, true, false, false, true, false, false, false, false, false, false, false], ![true, false, false, true, false, true, false, false, false, false, false, false, false, false], ![false, false, false, false, false, false, true, false, false, true, false, false, false, true], ![false, false, false, false, false, true, false, false, false, true, false, true, false, false], ![false, false, true, false, true, false, false, false, true, false, false, false, false, false], ![true, false, false, false, true, false, false, true, false, false, false, false, false, false], ![false, false, true, false, false, false, false, false, true, false, false, false, false, true], ![false, false, true, false, false, false, true, false, false, false, false, false, false, true], ![true, false, false, false, false, false, false, true, false, false, false, true, false, false], ![true, false, false, false, false, true, false, false, false, false, false, true, false, false]]
    ![![5, 2, 2, 2, 1, 6, 3, 4, 1, 1, 0, 3, 0, 0], ![2, 2, 5, 2, 1, 3, 6, 1, 4, 1, 0, 0, 0, 3], ![5, 2, 2, 1, 2, 4, 1, 6, 3, 0, 1, 3, 0, 0], ![2, 2, 5, 1, 2, 1, 4, 3, 6, 0, 1, 0, 0, 3], ![3, 0, 0, 0, 1, 4, 1, 6, 3, 1, 2, 5, 2, 2], ![0, 0, 3, 0, 1, 1, 4, 3, 6, 1, 2, 2, 2, 5], ![3, 0, 0, 1, 0, 6, 3, 4, 1, 2, 1, 5, 2, 2], ![0, 0, 3, 1, 0, 3, 6, 1, 4, 2, 1, 2, 2, 5], ![4, 1, 1, 2, 0, 7, 4, 3, 0, 2, 0, 4, 1, 1], ![1, 1, 4, 2, 0, 4, 7, 0, 3, 2, 0, 1, 1, 4], ![5, (3/2), 1, 2, (1/2), 7, 3, 4, 0, (3/2), 0, 4, (1/2), 0], ![1, (3/2), 5, 2, (1/2), 3, 7, 0, 4, (3/2), 0, 0, (1/2), 4], ![4, 1, 1, 0, 2, 3, 0, 7, 4, 0, 2, 4, 1, 1], ![1, 1, 4, 0, 2, 0, 3, 4, 7, 0, 2, 1, 1, 4], ![4, (1/2), 0, 0, (3/2), 4, 0, 7, 3, (1/2), 2, 5, (3/2), 1], ![0, (1/2), 4, 0, (3/2), 0, 4, 3, 7, (1/2), 2, 1, (3/2), 5], ![5, (3/2), 1, (1/2), 2, 4, 0, 7, 3, 0, (3/2), 4, (1/2), 0], ![1, (3/2), 5, (1/2), 2, 0, 4, 3, 7, 0, (3/2), 0, (1/2), 4], ![4, (1/2), 0, (3/2), 0, 7, 3, 4, 0, 2, (1/2), 5, (3/2), 1], ![0, (1/2), 4, (3/2), 0, 3, 7, 0, 4, 2, (1/2), 1, (3/2), 5], ![5, 1, 0, (3/2), (1/2), 7, 2, 5, 0, (3/2), (1/2), 5, 1, 0], ![5, 1, 0, (1/2), (3/2), 5, 0, 7, 2, (1/2), (3/2), 5, 1, 0], ![0, 1, 5, (3/2), (1/2), 2, 7, 0, 5, (3/2), (1/2), 0, 1, 5], ![0, 1, 5, (1/2), (3/2), 0, 5, 2, 7, (1/2), (3/2), 0, 1, 5]]
    ![(5, 7, 15, 1, 3), (4, 5, 6, 3, 2), (4, 6, 14, 1, 3), (4, 5, 12, 1, 2), (6, 7, 8, 1, 2), (13, 15, 17, 3, 9), (12, 14, 16, 3, 9), (9, 11, 19, 10, 4), (8, 10, 18, 10, 4), (2, 3, 12, 12, 13), (0, 1, 8, 12, 13), (1, 3, 11, 12, 10), (0, 1, 2, 10, 13), (0, 2, 10, 12, 10)] (area3_14IV_hull.trans rfl) ?_ (by decide) (by decide) (by decide) (by decide)
  intro i j
  fin_cases i <;> fin_cases j
  · show inner ℝ (!₂[(-2), (-1), (-4)] : Space) (!₂[(1/3), (1/3), (3/8)] : Space) + 5 = (5/2) ∧ (0:ℝ) < 5
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), 0] : Space) (!₂[(1/3), (1/3), (3/8)] : Space) + 2 = 1 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), 4] : Space) (!₂[(1/3), (1/3), (3/8)] : Space) + 2 = (5/2) ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-2), 0] : Space) (!₂[(1/3), (1/3), (3/8)] : Space) + 2 = 1 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, 0] : Space) (!₂[(1/3), (1/3), (3/8)] : Space) + 1 = 1 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-3), (-4)] : Space) (!₂[(1/3), (1/3), (3/8)] : Space) + 6 = (7/2) ∧ (0:ℝ) < 6
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-3), 4] : Space) (!₂[(1/3), (1/3), (3/8)] : Space) + 3 = (7/2) ∧ (0:ℝ) < 3
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 3, (-4)] : Space) (!₂[(1/3), (1/3), (3/8)] : Space) + 4 = (7/2) ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 3, 4] : Space) (!₂[(1/3), (1/3), (3/8)] : Space) + 1 = (7/2) ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 0] : Space) (!₂[(1/3), (1/3), (3/8)] : Space) + 1 = 1 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 2, 0] : Space) (!₂[(1/3), (1/3), (3/8)] : Space) + 0 = 1 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[2, 1, (-4)] : Space) (!₂[(1/3), (1/3), (3/8)] : Space) + 3 = (5/2) ∧ (0:ℝ) < 3
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, 0] : Space) (!₂[(1/3), (1/3), (3/8)] : Space) + 0 = 1 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[2, 1, 4] : Space) (!₂[(1/3), (1/3), (3/8)] : Space) + 0 = (5/2) ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-2), (-1), (-4)] : Space) (!₂[(1/3), (1/3), (-3/8)] : Space) + 2 = (5/2) ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), 0] : Space) (!₂[(1/3), (1/3), (-3/8)] : Space) + 2 = 1 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), 4] : Space) (!₂[(1/3), (1/3), (-3/8)] : Space) + 5 = (5/2) ∧ (0:ℝ) < 5
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-2), 0] : Space) (!₂[(1/3), (1/3), (-3/8)] : Space) + 2 = 1 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, 0] : Space) (!₂[(1/3), (1/3), (-3/8)] : Space) + 1 = 1 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-3), (-4)] : Space) (!₂[(1/3), (1/3), (-3/8)] : Space) + 3 = (7/2) ∧ (0:ℝ) < 3
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-3), 4] : Space) (!₂[(1/3), (1/3), (-3/8)] : Space) + 6 = (7/2) ∧ (0:ℝ) < 6
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 3, (-4)] : Space) (!₂[(1/3), (1/3), (-3/8)] : Space) + 1 = (7/2) ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 3, 4] : Space) (!₂[(1/3), (1/3), (-3/8)] : Space) + 4 = (7/2) ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 0] : Space) (!₂[(1/3), (1/3), (-3/8)] : Space) + 1 = 1 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 2, 0] : Space) (!₂[(1/3), (1/3), (-3/8)] : Space) + 0 = 1 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[2, 1, (-4)] : Space) (!₂[(1/3), (1/3), (-3/8)] : Space) + 0 = (5/2) ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[2, 1, 0] : Space) (!₂[(1/3), (1/3), (-3/8)] : Space) + 0 = 1 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[2, 1, 4] : Space) (!₂[(1/3), (1/3), (-3/8)] : Space) + 3 = (5/2) ∧ (0:ℝ) < 3
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), (-4)] : Space) (!₂[(2/3), (-1/3), (3/8)] : Space) + 5 = (5/2) ∧ (0:ℝ) < 5
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), 0] : Space) (!₂[(2/3), (-1/3), (3/8)] : Space) + 2 = 1 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), 4] : Space) (!₂[(2/3), (-1/3), (3/8)] : Space) + 2 = (5/2) ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-2), 0] : Space) (!₂[(2/3), (-1/3), (3/8)] : Space) + 1 = 1 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, 0] : Space) (!₂[(2/3), (-1/3), (3/8)] : Space) + 2 = 1 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-3), (-4)] : Space) (!₂[(2/3), (-1/3), (3/8)] : Space) + 4 = (7/2) ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-3), 4] : Space) (!₂[(2/3), (-1/3), (3/8)] : Space) + 1 = (7/2) ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 3, (-4)] : Space) (!₂[(2/3), (-1/3), (3/8)] : Space) + 6 = (7/2) ∧ (0:ℝ) < 6
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 3, 4] : Space) (!₂[(2/3), (-1/3), (3/8)] : Space) + 3 = (7/2) ∧ (0:ℝ) < 3
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 0] : Space) (!₂[(2/3), (-1/3), (3/8)] : Space) + 0 = 1 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, 2, 0] : Space) (!₂[(2/3), (-1/3), (3/8)] : Space) + 1 = 1 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, (-4)] : Space) (!₂[(2/3), (-1/3), (3/8)] : Space) + 3 = (5/2) ∧ (0:ℝ) < 3
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, 0] : Space) (!₂[(2/3), (-1/3), (3/8)] : Space) + 0 = 1 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[2, 1, 4] : Space) (!₂[(2/3), (-1/3), (3/8)] : Space) + 0 = (5/2) ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-2), (-1), (-4)] : Space) (!₂[(2/3), (-1/3), (-3/8)] : Space) + 2 = (5/2) ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), 0] : Space) (!₂[(2/3), (-1/3), (-3/8)] : Space) + 2 = 1 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), 4] : Space) (!₂[(2/3), (-1/3), (-3/8)] : Space) + 5 = (5/2) ∧ (0:ℝ) < 5
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-2), 0] : Space) (!₂[(2/3), (-1/3), (-3/8)] : Space) + 1 = 1 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, 0] : Space) (!₂[(2/3), (-1/3), (-3/8)] : Space) + 2 = 1 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-3), (-4)] : Space) (!₂[(2/3), (-1/3), (-3/8)] : Space) + 1 = (7/2) ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-3), 4] : Space) (!₂[(2/3), (-1/3), (-3/8)] : Space) + 4 = (7/2) ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 3, (-4)] : Space) (!₂[(2/3), (-1/3), (-3/8)] : Space) + 3 = (7/2) ∧ (0:ℝ) < 3
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 3, 4] : Space) (!₂[(2/3), (-1/3), (-3/8)] : Space) + 6 = (7/2) ∧ (0:ℝ) < 6
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 0] : Space) (!₂[(2/3), (-1/3), (-3/8)] : Space) + 0 = 1 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, 2, 0] : Space) (!₂[(2/3), (-1/3), (-3/8)] : Space) + 1 = 1 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, (-4)] : Space) (!₂[(2/3), (-1/3), (-3/8)] : Space) + 0 = (5/2) ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[2, 1, 0] : Space) (!₂[(2/3), (-1/3), (-3/8)] : Space) + 0 = 1 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[2, 1, 4] : Space) (!₂[(2/3), (-1/3), (-3/8)] : Space) + 3 = (5/2) ∧ (0:ℝ) < 3
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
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
  · show inner ℝ (!₂[1, 2, 0] : Space) (!₂[(-1/3), (-1/3), (3/8)] : Space) + 2 = 1 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, (-4)] : Space) (!₂[(-1/3), (-1/3), (3/8)] : Space) + 5 = (5/2) ∧ (0:ℝ) < 5
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, 0] : Space) (!₂[(-1/3), (-1/3), (3/8)] : Space) + 2 = 1 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, 4] : Space) (!₂[(-1/3), (-1/3), (3/8)] : Space) + 2 = (5/2) ∧ (0:ℝ) < 2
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
  · show inner ℝ (!₂[1, 2, 0] : Space) (!₂[(-1/3), (-1/3), (-3/8)] : Space) + 2 = 1 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, (-4)] : Space) (!₂[(-1/3), (-1/3), (-3/8)] : Space) + 2 = (5/2) ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, 0] : Space) (!₂[(-1/3), (-1/3), (-3/8)] : Space) + 2 = 1 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, 4] : Space) (!₂[(-1/3), (-1/3), (-3/8)] : Space) + 5 = (5/2) ∧ (0:ℝ) < 5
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
  · show inner ℝ (!₂[1, 2, 0] : Space) (!₂[(-2/3), (1/3), (3/8)] : Space) + 1 = 1 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, (-4)] : Space) (!₂[(-2/3), (1/3), (3/8)] : Space) + 5 = (5/2) ∧ (0:ℝ) < 5
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, 0] : Space) (!₂[(-2/3), (1/3), (3/8)] : Space) + 2 = 1 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, 4] : Space) (!₂[(-2/3), (1/3), (3/8)] : Space) + 2 = (5/2) ∧ (0:ℝ) < 2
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
  · show inner ℝ (!₂[1, 2, 0] : Space) (!₂[(-2/3), (1/3), (-3/8)] : Space) + 1 = 1 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, (-4)] : Space) (!₂[(-2/3), (1/3), (-3/8)] : Space) + 2 = (5/2) ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, 0] : Space) (!₂[(-2/3), (1/3), (-3/8)] : Space) + 2 = 1 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, 4] : Space) (!₂[(-2/3), (1/3), (-3/8)] : Space) + 5 = (5/2) ∧ (0:ℝ) < 5
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), (-4)] : Space) (!₂[(-1/3), (2/3), (3/8)] : Space) + 4 = (5/2) ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), 0] : Space) (!₂[(-1/3), (2/3), (3/8)] : Space) + 1 = 1 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), 4] : Space) (!₂[(-1/3), (2/3), (3/8)] : Space) + 1 = (5/2) ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-2), 0] : Space) (!₂[(-1/3), (2/3), (3/8)] : Space) + 2 = 1 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, 0] : Space) (!₂[(-1/3), (2/3), (3/8)] : Space) + 0 = 1 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[0, (-3), (-4)] : Space) (!₂[(-1/3), (2/3), (3/8)] : Space) + 7 = (7/2) ∧ (0:ℝ) < 7
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-3), 4] : Space) (!₂[(-1/3), (2/3), (3/8)] : Space) + 4 = (7/2) ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 3, (-4)] : Space) (!₂[(-1/3), (2/3), (3/8)] : Space) + 3 = (7/2) ∧ (0:ℝ) < 3
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 3, 4] : Space) (!₂[(-1/3), (2/3), (3/8)] : Space) + 0 = (7/2) ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, (-1), 0] : Space) (!₂[(-1/3), (2/3), (3/8)] : Space) + 2 = 1 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 2, 0] : Space) (!₂[(-1/3), (2/3), (3/8)] : Space) + 0 = 1 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[2, 1, (-4)] : Space) (!₂[(-1/3), (2/3), (3/8)] : Space) + 4 = (5/2) ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, 0] : Space) (!₂[(-1/3), (2/3), (3/8)] : Space) + 1 = 1 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, 4] : Space) (!₂[(-1/3), (2/3), (3/8)] : Space) + 1 = (5/2) ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), (-4)] : Space) (!₂[(-1/3), (2/3), (-3/8)] : Space) + 1 = (5/2) ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), 0] : Space) (!₂[(-1/3), (2/3), (-3/8)] : Space) + 1 = 1 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), 4] : Space) (!₂[(-1/3), (2/3), (-3/8)] : Space) + 4 = (5/2) ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-2), 0] : Space) (!₂[(-1/3), (2/3), (-3/8)] : Space) + 2 = 1 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, 0] : Space) (!₂[(-1/3), (2/3), (-3/8)] : Space) + 0 = 1 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[0, (-3), (-4)] : Space) (!₂[(-1/3), (2/3), (-3/8)] : Space) + 4 = (7/2) ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-3), 4] : Space) (!₂[(-1/3), (2/3), (-3/8)] : Space) + 7 = (7/2) ∧ (0:ℝ) < 7
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 3, (-4)] : Space) (!₂[(-1/3), (2/3), (-3/8)] : Space) + 0 = (7/2) ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[0, 3, 4] : Space) (!₂[(-1/3), (2/3), (-3/8)] : Space) + 3 = (7/2) ∧ (0:ℝ) < 3
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 0] : Space) (!₂[(-1/3), (2/3), (-3/8)] : Space) + 2 = 1 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 2, 0] : Space) (!₂[(-1/3), (2/3), (-3/8)] : Space) + 0 = 1 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[2, 1, (-4)] : Space) (!₂[(-1/3), (2/3), (-3/8)] : Space) + 1 = (5/2) ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, 0] : Space) (!₂[(-1/3), (2/3), (-3/8)] : Space) + 1 = 1 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, 4] : Space) (!₂[(-1/3), (2/3), (-3/8)] : Space) + 4 = (5/2) ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), (-4)] : Space) (!₂[0, (1/2), (1/2)] : Space) + 5 = (5/2) ∧ (0:ℝ) < 5
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), 0] : Space) (!₂[0, (1/2), (1/2)] : Space) + (3/2) = 1 ∧ (0:ℝ) < (3/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), 4] : Space) (!₂[0, (1/2), (1/2)] : Space) + 1 = (5/2) ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-2), 0] : Space) (!₂[0, (1/2), (1/2)] : Space) + 2 = 1 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, 0] : Space) (!₂[0, (1/2), (1/2)] : Space) + (1/2) = 1 ∧ (0:ℝ) < (1/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-3), (-4)] : Space) (!₂[0, (1/2), (1/2)] : Space) + 7 = (7/2) ∧ (0:ℝ) < 7
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-3), 4] : Space) (!₂[0, (1/2), (1/2)] : Space) + 3 = (7/2) ∧ (0:ℝ) < 3
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 3, (-4)] : Space) (!₂[0, (1/2), (1/2)] : Space) + 4 = (7/2) ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 3, 4] : Space) (!₂[0, (1/2), (1/2)] : Space) + 0 = (7/2) ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, (-1), 0] : Space) (!₂[0, (1/2), (1/2)] : Space) + (3/2) = 1 ∧ (0:ℝ) < (3/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 2, 0] : Space) (!₂[0, (1/2), (1/2)] : Space) + 0 = 1 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[2, 1, (-4)] : Space) (!₂[0, (1/2), (1/2)] : Space) + 4 = (5/2) ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, 0] : Space) (!₂[0, (1/2), (1/2)] : Space) + (1/2) = 1 ∧ (0:ℝ) < (1/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, 4] : Space) (!₂[0, (1/2), (1/2)] : Space) + 0 = (5/2) ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-2), (-1), (-4)] : Space) (!₂[0, (1/2), (-1/2)] : Space) + 1 = (5/2) ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), 0] : Space) (!₂[0, (1/2), (-1/2)] : Space) + (3/2) = 1 ∧ (0:ℝ) < (3/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), 4] : Space) (!₂[0, (1/2), (-1/2)] : Space) + 5 = (5/2) ∧ (0:ℝ) < 5
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-2), 0] : Space) (!₂[0, (1/2), (-1/2)] : Space) + 2 = 1 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, 0] : Space) (!₂[0, (1/2), (-1/2)] : Space) + (1/2) = 1 ∧ (0:ℝ) < (1/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-3), (-4)] : Space) (!₂[0, (1/2), (-1/2)] : Space) + 3 = (7/2) ∧ (0:ℝ) < 3
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-3), 4] : Space) (!₂[0, (1/2), (-1/2)] : Space) + 7 = (7/2) ∧ (0:ℝ) < 7
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 3, (-4)] : Space) (!₂[0, (1/2), (-1/2)] : Space) + 0 = (7/2) ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[0, 3, 4] : Space) (!₂[0, (1/2), (-1/2)] : Space) + 4 = (7/2) ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 0] : Space) (!₂[0, (1/2), (-1/2)] : Space) + (3/2) = 1 ∧ (0:ℝ) < (3/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 2, 0] : Space) (!₂[0, (1/2), (-1/2)] : Space) + 0 = 1 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[2, 1, (-4)] : Space) (!₂[0, (1/2), (-1/2)] : Space) + 0 = (5/2) ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[2, 1, 0] : Space) (!₂[0, (1/2), (-1/2)] : Space) + (1/2) = 1 ∧ (0:ℝ) < (1/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, 4] : Space) (!₂[0, (1/2), (-1/2)] : Space) + 4 = (5/2) ∧ (0:ℝ) < 4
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
  · show inner ℝ (!₂[1, 2, 0] : Space) (!₂[(1/3), (-2/3), (3/8)] : Space) + 2 = 1 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, (-4)] : Space) (!₂[(1/3), (-2/3), (3/8)] : Space) + 4 = (5/2) ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, 0] : Space) (!₂[(1/3), (-2/3), (3/8)] : Space) + 1 = 1 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, 4] : Space) (!₂[(1/3), (-2/3), (3/8)] : Space) + 1 = (5/2) ∧ (0:ℝ) < 1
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
  · show inner ℝ (!₂[1, 2, 0] : Space) (!₂[(1/3), (-2/3), (-3/8)] : Space) + 2 = 1 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, (-4)] : Space) (!₂[(1/3), (-2/3), (-3/8)] : Space) + 1 = (5/2) ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, 0] : Space) (!₂[(1/3), (-2/3), (-3/8)] : Space) + 1 = 1 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, 4] : Space) (!₂[(1/3), (-2/3), (-3/8)] : Space) + 4 = (5/2) ∧ (0:ℝ) < 4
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
  · show inner ℝ (!₂[1, 2, 0] : Space) (!₂[0, (-1/2), (1/2)] : Space) + 2 = 1 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, (-4)] : Space) (!₂[0, (-1/2), (1/2)] : Space) + 5 = (5/2) ∧ (0:ℝ) < 5
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, 0] : Space) (!₂[0, (-1/2), (1/2)] : Space) + (3/2) = 1 ∧ (0:ℝ) < (3/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, 4] : Space) (!₂[0, (-1/2), (1/2)] : Space) + 1 = (5/2) ∧ (0:ℝ) < 1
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
  · show inner ℝ (!₂[1, 2, 0] : Space) (!₂[0, (-1/2), (-1/2)] : Space) + 2 = 1 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, (-4)] : Space) (!₂[0, (-1/2), (-1/2)] : Space) + 1 = (5/2) ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, 0] : Space) (!₂[0, (-1/2), (-1/2)] : Space) + (3/2) = 1 ∧ (0:ℝ) < (3/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, 4] : Space) (!₂[0, (-1/2), (-1/2)] : Space) + 5 = (5/2) ∧ (0:ℝ) < 5
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), (-4)] : Space) (!₂[(1/2), (-1/2), (1/2)] : Space) + 5 = (5/2) ∧ (0:ℝ) < 5
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), 0] : Space) (!₂[(1/2), (-1/2), (1/2)] : Space) + (3/2) = 1 ∧ (0:ℝ) < (3/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), 4] : Space) (!₂[(1/2), (-1/2), (1/2)] : Space) + 1 = (5/2) ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-2), 0] : Space) (!₂[(1/2), (-1/2), (1/2)] : Space) + (1/2) = 1 ∧ (0:ℝ) < (1/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, 0] : Space) (!₂[(1/2), (-1/2), (1/2)] : Space) + 2 = 1 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-3), (-4)] : Space) (!₂[(1/2), (-1/2), (1/2)] : Space) + 4 = (7/2) ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-3), 4] : Space) (!₂[(1/2), (-1/2), (1/2)] : Space) + 0 = (7/2) ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[0, 3, (-4)] : Space) (!₂[(1/2), (-1/2), (1/2)] : Space) + 7 = (7/2) ∧ (0:ℝ) < 7
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 3, 4] : Space) (!₂[(1/2), (-1/2), (1/2)] : Space) + 3 = (7/2) ∧ (0:ℝ) < 3
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 0] : Space) (!₂[(1/2), (-1/2), (1/2)] : Space) + 0 = 1 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, 2, 0] : Space) (!₂[(1/2), (-1/2), (1/2)] : Space) + (3/2) = 1 ∧ (0:ℝ) < (3/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, (-4)] : Space) (!₂[(1/2), (-1/2), (1/2)] : Space) + 4 = (5/2) ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, 0] : Space) (!₂[(1/2), (-1/2), (1/2)] : Space) + (1/2) = 1 ∧ (0:ℝ) < (1/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, 4] : Space) (!₂[(1/2), (-1/2), (1/2)] : Space) + 0 = (5/2) ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-2), (-1), (-4)] : Space) (!₂[(1/2), (-1/2), (-1/2)] : Space) + 1 = (5/2) ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), 0] : Space) (!₂[(1/2), (-1/2), (-1/2)] : Space) + (3/2) = 1 ∧ (0:ℝ) < (3/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), 4] : Space) (!₂[(1/2), (-1/2), (-1/2)] : Space) + 5 = (5/2) ∧ (0:ℝ) < 5
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-2), 0] : Space) (!₂[(1/2), (-1/2), (-1/2)] : Space) + (1/2) = 1 ∧ (0:ℝ) < (1/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, 0] : Space) (!₂[(1/2), (-1/2), (-1/2)] : Space) + 2 = 1 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-3), (-4)] : Space) (!₂[(1/2), (-1/2), (-1/2)] : Space) + 0 = (7/2) ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[0, (-3), 4] : Space) (!₂[(1/2), (-1/2), (-1/2)] : Space) + 4 = (7/2) ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 3, (-4)] : Space) (!₂[(1/2), (-1/2), (-1/2)] : Space) + 3 = (7/2) ∧ (0:ℝ) < 3
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 3, 4] : Space) (!₂[(1/2), (-1/2), (-1/2)] : Space) + 7 = (7/2) ∧ (0:ℝ) < 7
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 0] : Space) (!₂[(1/2), (-1/2), (-1/2)] : Space) + 0 = 1 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, 2, 0] : Space) (!₂[(1/2), (-1/2), (-1/2)] : Space) + (3/2) = 1 ∧ (0:ℝ) < (3/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, (-4)] : Space) (!₂[(1/2), (-1/2), (-1/2)] : Space) + 0 = (5/2) ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[2, 1, 0] : Space) (!₂[(1/2), (-1/2), (-1/2)] : Space) + (1/2) = 1 ∧ (0:ℝ) < (1/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, 4] : Space) (!₂[(1/2), (-1/2), (-1/2)] : Space) + 4 = (5/2) ∧ (0:ℝ) < 4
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
  · show inner ℝ (!₂[1, 2, 0] : Space) (!₂[(-1/2), (1/2), (1/2)] : Space) + (1/2) = 1 ∧ (0:ℝ) < (1/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, (-4)] : Space) (!₂[(-1/2), (1/2), (1/2)] : Space) + 5 = (5/2) ∧ (0:ℝ) < 5
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, 0] : Space) (!₂[(-1/2), (1/2), (1/2)] : Space) + (3/2) = 1 ∧ (0:ℝ) < (3/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, 4] : Space) (!₂[(-1/2), (1/2), (1/2)] : Space) + 1 = (5/2) ∧ (0:ℝ) < 1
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
  · show inner ℝ (!₂[1, 2, 0] : Space) (!₂[(-1/2), (1/2), (-1/2)] : Space) + (1/2) = 1 ∧ (0:ℝ) < (1/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, (-4)] : Space) (!₂[(-1/2), (1/2), (-1/2)] : Space) + 1 = (5/2) ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, 0] : Space) (!₂[(-1/2), (1/2), (-1/2)] : Space) + (3/2) = 1 ∧ (0:ℝ) < (3/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, 4] : Space) (!₂[(-1/2), (1/2), (-1/2)] : Space) + 5 = (5/2) ∧ (0:ℝ) < 5
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), (-4)] : Space) (!₂[(-1/6), (1/3), (5/8)] : Space) + 5 = (5/2) ∧ (0:ℝ) < 5
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), 0] : Space) (!₂[(-1/6), (1/3), (5/8)] : Space) + 1 = 1 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), 4] : Space) (!₂[(-1/6), (1/3), (5/8)] : Space) + 0 = (5/2) ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), (-2), 0] : Space) (!₂[(-1/6), (1/3), (5/8)] : Space) + (3/2) = 1 ∧ (0:ℝ) < (3/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, 0] : Space) (!₂[(-1/6), (1/3), (5/8)] : Space) + (1/2) = 1 ∧ (0:ℝ) < (1/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-3), (-4)] : Space) (!₂[(-1/6), (1/3), (5/8)] : Space) + 7 = (7/2) ∧ (0:ℝ) < 7
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-3), 4] : Space) (!₂[(-1/6), (1/3), (5/8)] : Space) + 2 = (7/2) ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 3, (-4)] : Space) (!₂[(-1/6), (1/3), (5/8)] : Space) + 5 = (7/2) ∧ (0:ℝ) < 5
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 3, 4] : Space) (!₂[(-1/6), (1/3), (5/8)] : Space) + 0 = (7/2) ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, (-1), 0] : Space) (!₂[(-1/6), (1/3), (5/8)] : Space) + (3/2) = 1 ∧ (0:ℝ) < (3/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 2, 0] : Space) (!₂[(-1/6), (1/3), (5/8)] : Space) + (1/2) = 1 ∧ (0:ℝ) < (1/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, (-4)] : Space) (!₂[(-1/6), (1/3), (5/8)] : Space) + 5 = (5/2) ∧ (0:ℝ) < 5
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, 0] : Space) (!₂[(-1/6), (1/3), (5/8)] : Space) + 1 = 1 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, 4] : Space) (!₂[(-1/6), (1/3), (5/8)] : Space) + 0 = (5/2) ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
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
  · show inner ℝ (!₂[1, 2, 0] : Space) (!₂[(1/6), (-1/3), (5/8)] : Space) + (3/2) = 1 ∧ (0:ℝ) < (3/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, (-4)] : Space) (!₂[(1/6), (-1/3), (5/8)] : Space) + 5 = (5/2) ∧ (0:ℝ) < 5
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, 0] : Space) (!₂[(1/6), (-1/3), (5/8)] : Space) + 1 = 1 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, 4] : Space) (!₂[(1/6), (-1/3), (5/8)] : Space) + 0 = (5/2) ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-2), (-1), (-4)] : Space) (!₂[(-1/6), (1/3), (-5/8)] : Space) + 0 = (5/2) ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-2), (-1), 0] : Space) (!₂[(-1/6), (1/3), (-5/8)] : Space) + 1 = 1 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), 4] : Space) (!₂[(-1/6), (1/3), (-5/8)] : Space) + 5 = (5/2) ∧ (0:ℝ) < 5
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-2), 0] : Space) (!₂[(-1/6), (1/3), (-5/8)] : Space) + (3/2) = 1 ∧ (0:ℝ) < (3/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, 0] : Space) (!₂[(-1/6), (1/3), (-5/8)] : Space) + (1/2) = 1 ∧ (0:ℝ) < (1/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-3), (-4)] : Space) (!₂[(-1/6), (1/3), (-5/8)] : Space) + 2 = (7/2) ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-3), 4] : Space) (!₂[(-1/6), (1/3), (-5/8)] : Space) + 7 = (7/2) ∧ (0:ℝ) < 7
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 3, (-4)] : Space) (!₂[(-1/6), (1/3), (-5/8)] : Space) + 0 = (7/2) ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[0, 3, 4] : Space) (!₂[(-1/6), (1/3), (-5/8)] : Space) + 5 = (7/2) ∧ (0:ℝ) < 5
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 0] : Space) (!₂[(-1/6), (1/3), (-5/8)] : Space) + (3/2) = 1 ∧ (0:ℝ) < (3/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 2, 0] : Space) (!₂[(-1/6), (1/3), (-5/8)] : Space) + (1/2) = 1 ∧ (0:ℝ) < (1/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, (-4)] : Space) (!₂[(-1/6), (1/3), (-5/8)] : Space) + 0 = (5/2) ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[2, 1, 0] : Space) (!₂[(-1/6), (1/3), (-5/8)] : Space) + 1 = 1 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, 4] : Space) (!₂[(-1/6), (1/3), (-5/8)] : Space) + 5 = (5/2) ∧ (0:ℝ) < 5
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
  · show inner ℝ (!₂[1, 2, 0] : Space) (!₂[(1/6), (-1/3), (-5/8)] : Space) + (3/2) = 1 ∧ (0:ℝ) < (3/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, (-4)] : Space) (!₂[(1/6), (-1/3), (-5/8)] : Space) + 0 = (5/2) ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[2, 1, 0] : Space) (!₂[(1/6), (-1/3), (-5/8)] : Space) + 1 = 1 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, 4] : Space) (!₂[(1/6), (-1/3), (-5/8)] : Space) + 5 = (5/2) ∧ (0:ℝ) < 5
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩

#print axioms area3_14IV_row_frame

/-- **Goldberg's row of 14-IV**: the true cell, the image by `hexF` -/
theorem area3_14IV_row :
    Octahedra.FaceData (hexF '' (cell14IV)) 24 14 36 [(6, 8), (5, 0), (4, 6), (3, 0)] [(3, 24)] :=
  faceData_image area3_14IV_row_frame hexF.toContinuousLinearEquiv

#print axioms area3_14IV_row

end GoldbergRevisited
