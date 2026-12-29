import Area3Layers14V
import GoldbergRevisited.P4FamCert
/-!
# Area 3 (29 Dec 2026): Goldberg's row of 14-V in Lean

Written by `scripts/area3_gen_rows.py` of the atlas study. The certificate cell of `area3_14V`.
The piece is proved equal to the convex hull of its listed corners (`area3_14V_hull`: the parent cut by one plane at a time,
`hull_cut` of the Part IV library), and the row (corners, faces, edges, faces by number of corners, corners by number of
faces) is `Octahedra.FaceData` by `faceData_of_slack` (`area3_14V_row`). With Claude (Anthropic).
-/
namespace GoldbergRevisited
open Set

noncomputable def rv14V_0 : Fin 24 → Space := ![!₂[(1/3), (1/3), (3/8)], !₂[(1/3), (1/3), (-3/8)], !₂[(2/3), (-1/3), (3/8)], !₂[(2/3), (-1/3), (-3/8)], !₂[(1/2), 0, (-1/2)], !₂[(-1/3), (-1/3), (3/8)], !₂[(-1/3), (-1/3), (-3/8)], !₂[(-2/3), (1/3), (3/8)], !₂[(-2/3), (1/3), (-3/8)], !₂[(-1/2), 0, (-1/2)], !₂[(-1/3), (2/3), (3/8)], !₂[(-1/3), (2/3), (-3/8)], !₂[0, (1/2), (1/2)], !₂[(1/3), (-2/3), (3/8)], !₂[(1/3), (-2/3), (-3/8)], !₂[0, (-1/2), (1/2)], !₂[(1/2), (-1/2), (1/2)], !₂[(1/2), (-1/2), (-1/2)], !₂[(-1/2), (1/2), (1/2)], !₂[(-1/2), (1/2), (-1/2)], !₂[(-1/6), (1/3), (5/8)], !₂[(1/6), (-1/3), (5/8)], !₂[(-1/3), (1/6), (-5/8)], !₂[(1/3), (-1/6), (-5/8)]]

theorem rp14V : cell14V = convexHull ℝ (Set.range rv14V_0) := by
  rw [cell14V, Cert.piece, hullL]; congr 1
  simp only [c14vCert, c14vCorners, cornerSet_cons, cornerSet_nil, insert_empty_eq, toSp_lit, rv14V_0, Matrix.range_cons, Matrix.range_empty, Set.union_empty, Set.singleton_union]
  norm_num

/-- 14-V: the piece is the hull of its 24 corners -/
theorem area3_14V_hull : cell14V = convexHull ℝ (Set.range rv14V_0) := by
  rw [rp14V]

set_option maxHeartbeats 8000000 in
/-- **Goldberg's row of 14-V** (the cell in the frame of the layers): 24 corners, 14 faces, 36 edges, formula 6440-(24) -/
theorem area3_14V_row_frame :
    Octahedra.FaceData (cell14V) 24 14 36 [(6, 6), (5, 4), (4, 4), (3, 0)] [(3, 24)] := by
  refine faceData_of_slack ![!₂[(1/3), (1/3), (3/8)], !₂[(1/3), (1/3), (-3/8)], !₂[(2/3), (-1/3), (3/8)], !₂[(2/3), (-1/3), (-3/8)], !₂[(1/2), 0, (-1/2)], !₂[(-1/3), (-1/3), (3/8)], !₂[(-1/3), (-1/3), (-3/8)], !₂[(-2/3), (1/3), (3/8)], !₂[(-2/3), (1/3), (-3/8)], !₂[(-1/2), 0, (-1/2)], !₂[(-1/3), (2/3), (3/8)], !₂[(-1/3), (2/3), (-3/8)], !₂[0, (1/2), (1/2)], !₂[(1/3), (-2/3), (3/8)], !₂[(1/3), (-2/3), (-3/8)], !₂[0, (-1/2), (1/2)], !₂[(1/2), (-1/2), (1/2)], !₂[(1/2), (-1/2), (-1/2)], !₂[(-1/2), (1/2), (1/2)], !₂[(-1/2), (1/2), (-1/2)], !₂[(-1/6), (1/3), (5/8)], !₂[(1/6), (-1/3), (5/8)], !₂[(-1/3), (1/6), (-5/8)], !₂[(1/3), (-1/6), (-5/8)]]
    ![(!₂[(-3), 0, (-4)], (7/2)), (!₂[(-2), (-1), 0], 1), (!₂[(-2), (-1), 4], (5/2)), (!₂[(-1), (-2), (-4)], (5/2)), (!₂[(-1), (-2), 0], 1), (!₂[(-1), 1, 0], 1), (!₂[0, (-3), 4], (7/2)), (!₂[0, 3, 4], (7/2)), (!₂[1, (-1), 0], 1), (!₂[1, 2, (-4)], (5/2)), (!₂[1, 2, 0], 1), (!₂[2, 1, 0], 1), (!₂[2, 1, 4], (5/2)), (!₂[3, 0, (-4)], (7/2))]
    ![![false, false, false, false, false, false, false, false, false, false, true, true, true, false], ![false, false, false, false, false, false, false, false, false, true, true, true, false, false], ![false, false, false, false, false, false, false, false, true, false, false, true, true, false], ![false, false, false, false, false, false, false, false, true, false, false, true, false, true], ![false, false, false, false, false, false, false, false, false, true, false, true, false, true], ![false, true, true, false, true, false, false, false, false, false, false, false, false, false], ![false, true, false, true, true, false, false, false, false, false, false, false, false, false], ![false, true, true, false, false, true, false, false, false, false, false, false, false, false], ![true, true, false, false, false, true, false, false, false, false, false, false, false, false], ![true, true, false, true, false, false, false, false, false, false, false, false, false, false], ![false, false, false, false, false, true, false, true, false, false, true, false, false, false], ![false, false, false, false, false, true, false, false, false, true, true, false, false, false], ![false, false, false, false, false, false, false, true, false, false, true, false, true, false], ![false, false, false, false, true, false, true, false, true, false, false, false, false, false], ![false, false, false, true, true, false, false, false, true, false, false, false, false, false], ![false, false, true, false, true, false, true, false, false, false, false, false, false, false], ![false, false, false, false, false, false, true, false, true, false, false, false, true, false], ![false, false, false, true, false, false, false, false, true, false, false, false, false, true], ![false, false, true, false, false, true, false, true, false, false, false, false, false, false], ![true, false, false, false, false, true, false, false, false, true, false, false, false, false], ![false, false, true, false, false, false, false, true, false, false, false, false, true, false], ![false, false, true, false, false, false, true, false, false, false, false, false, true, false], ![true, false, false, true, false, false, false, false, false, true, false, false, false, false], ![false, false, false, true, false, false, false, false, false, true, false, false, false, true]]
    ![![6, 2, 2, 5, 2, 1, 3, 1, 1, 3, 0, 0, 0, 4], ![3, 2, 5, 2, 2, 1, 6, 4, 1, 0, 0, 0, 3, 1], ![7, 2, 2, 4, 1, 2, 1, 3, 0, 4, 1, 0, 0, 3], ![4, 2, 5, 1, 1, 2, 4, 6, 0, 1, 1, 0, 3, 0], ![3, 2, (11/2), 1, (3/2), (3/2), (11/2), (11/2), (1/2), 0, (1/2), 0, (7/2), 0], ![4, 0, 0, 3, 0, 1, 1, 3, 1, 5, 2, 2, 2, 6], ![1, 0, 3, 0, 0, 1, 4, 6, 1, 2, 2, 2, 5, 3], ![3, 0, 0, 4, 1, 0, 3, 1, 2, 4, 1, 2, 2, 7], ![0, 0, 3, 1, 1, 0, 6, 4, 2, 1, 1, 2, 5, 4], ![0, 0, (7/2), 0, (1/2), (1/2), (11/2), (11/2), (3/2), 1, (3/2), 2, (11/2), 3], ![4, 1, 1, 5, 2, 0, 4, 0, 2, 3, 0, 1, 1, 6], ![1, 1, 4, 2, 2, 0, 7, 3, 2, 0, 0, 1, 4, 3], ![(11/2), (3/2), 1, (11/2), 2, (1/2), 3, 0, (3/2), (7/2), 0, (1/2), 0, (11/2)], ![6, 1, 1, 3, 0, 2, 0, 4, 0, 5, 2, 1, 1, 4], ![3, 1, 4, 0, 0, 2, 3, 7, 0, 2, 2, 1, 4, 1], ![(11/2), (1/2), 0, (7/2), 0, (3/2), 0, 3, (1/2), (11/2), 2, (3/2), 1, (11/2)], ![7, (3/2), 1, 4, (1/2), 2, 0, 3, 0, 5, (3/2), (1/2), 0, 4], ![3, (3/2), 5, 0, (1/2), 2, 4, 7, 0, 1, (3/2), (1/2), 4, 0], ![4, (1/2), 0, 5, (3/2), 0, 3, 0, 2, 4, (1/2), (3/2), 1, 7], ![0, (1/2), 4, 1, (3/2), 0, 7, 4, 2, 0, (1/2), (3/2), 5, 3], ![(11/2), 1, 0, (11/2), (3/2), (1/2), 2, 0, (3/2), (9/2), (1/2), 1, 0, (13/2)], ![(13/2), 1, 0, (9/2), (1/2), (3/2), 0, 2, (1/2), (11/2), (3/2), 1, 0, (11/2)], ![0, (1/2), (9/2), 0, 1, (1/2), (13/2), (11/2), (3/2), 0, 1, (3/2), (11/2), 2], ![2, (3/2), (11/2), 0, 1, (3/2), (11/2), (13/2), (1/2), 0, 1, (1/2), (9/2), 0]]
    ![(8, 9, 19, 1, 5), (5, 6, 7, 4, 2), (5, 7, 15, 1, 4), (6, 9, 14, 1, 4), (5, 6, 13, 1, 2), (7, 8, 10, 1, 2), (13, 15, 16, 4, 8), (10, 12, 18, 10, 5), (2, 3, 13, 11, 12), (1, 4, 11, 11, 10), (0, 1, 10, 11, 12), (0, 1, 2, 10, 12), (0, 2, 12, 11, 10), (3, 4, 17, 11, 8)] (area3_14V_hull.trans rfl) ?_ (by decide) (by decide) (by decide) (by decide)
  intro i j
  fin_cases i <;> fin_cases j
  · show inner ℝ (!₂[(-3), 0, (-4)] : Space) (!₂[(1/3), (1/3), (3/8)] : Space) + 6 = (7/2) ∧ (0:ℝ) < 6
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), 0] : Space) (!₂[(1/3), (1/3), (3/8)] : Space) + 2 = 1 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), 4] : Space) (!₂[(1/3), (1/3), (3/8)] : Space) + 2 = (5/2) ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-2), (-4)] : Space) (!₂[(1/3), (1/3), (3/8)] : Space) + 5 = (5/2) ∧ (0:ℝ) < 5
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-2), 0] : Space) (!₂[(1/3), (1/3), (3/8)] : Space) + 2 = 1 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, 0] : Space) (!₂[(1/3), (1/3), (3/8)] : Space) + 1 = 1 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-3), 4] : Space) (!₂[(1/3), (1/3), (3/8)] : Space) + 3 = (7/2) ∧ (0:ℝ) < 3
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 3, 4] : Space) (!₂[(1/3), (1/3), (3/8)] : Space) + 1 = (7/2) ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 0] : Space) (!₂[(1/3), (1/3), (3/8)] : Space) + 1 = 1 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 2, (-4)] : Space) (!₂[(1/3), (1/3), (3/8)] : Space) + 3 = (5/2) ∧ (0:ℝ) < 3
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 2, 0] : Space) (!₂[(1/3), (1/3), (3/8)] : Space) + 0 = 1 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[2, 1, 0] : Space) (!₂[(1/3), (1/3), (3/8)] : Space) + 0 = 1 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[2, 1, 4] : Space) (!₂[(1/3), (1/3), (3/8)] : Space) + 0 = (5/2) ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[3, 0, (-4)] : Space) (!₂[(1/3), (1/3), (3/8)] : Space) + 4 = (7/2) ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-3), 0, (-4)] : Space) (!₂[(1/3), (1/3), (-3/8)] : Space) + 3 = (7/2) ∧ (0:ℝ) < 3
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), 0] : Space) (!₂[(1/3), (1/3), (-3/8)] : Space) + 2 = 1 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), 4] : Space) (!₂[(1/3), (1/3), (-3/8)] : Space) + 5 = (5/2) ∧ (0:ℝ) < 5
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-2), (-4)] : Space) (!₂[(1/3), (1/3), (-3/8)] : Space) + 2 = (5/2) ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-2), 0] : Space) (!₂[(1/3), (1/3), (-3/8)] : Space) + 2 = 1 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, 0] : Space) (!₂[(1/3), (1/3), (-3/8)] : Space) + 1 = 1 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-3), 4] : Space) (!₂[(1/3), (1/3), (-3/8)] : Space) + 6 = (7/2) ∧ (0:ℝ) < 6
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 3, 4] : Space) (!₂[(1/3), (1/3), (-3/8)] : Space) + 4 = (7/2) ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 0] : Space) (!₂[(1/3), (1/3), (-3/8)] : Space) + 1 = 1 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 2, (-4)] : Space) (!₂[(1/3), (1/3), (-3/8)] : Space) + 0 = (5/2) ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, 2, 0] : Space) (!₂[(1/3), (1/3), (-3/8)] : Space) + 0 = 1 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[2, 1, 0] : Space) (!₂[(1/3), (1/3), (-3/8)] : Space) + 0 = 1 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[2, 1, 4] : Space) (!₂[(1/3), (1/3), (-3/8)] : Space) + 3 = (5/2) ∧ (0:ℝ) < 3
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[3, 0, (-4)] : Space) (!₂[(1/3), (1/3), (-3/8)] : Space) + 1 = (7/2) ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-3), 0, (-4)] : Space) (!₂[(2/3), (-1/3), (3/8)] : Space) + 7 = (7/2) ∧ (0:ℝ) < 7
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), 0] : Space) (!₂[(2/3), (-1/3), (3/8)] : Space) + 2 = 1 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), 4] : Space) (!₂[(2/3), (-1/3), (3/8)] : Space) + 2 = (5/2) ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-2), (-4)] : Space) (!₂[(2/3), (-1/3), (3/8)] : Space) + 4 = (5/2) ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-2), 0] : Space) (!₂[(2/3), (-1/3), (3/8)] : Space) + 1 = 1 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, 0] : Space) (!₂[(2/3), (-1/3), (3/8)] : Space) + 2 = 1 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-3), 4] : Space) (!₂[(2/3), (-1/3), (3/8)] : Space) + 1 = (7/2) ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 3, 4] : Space) (!₂[(2/3), (-1/3), (3/8)] : Space) + 3 = (7/2) ∧ (0:ℝ) < 3
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 0] : Space) (!₂[(2/3), (-1/3), (3/8)] : Space) + 0 = 1 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, 2, (-4)] : Space) (!₂[(2/3), (-1/3), (3/8)] : Space) + 4 = (5/2) ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 2, 0] : Space) (!₂[(2/3), (-1/3), (3/8)] : Space) + 1 = 1 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, 0] : Space) (!₂[(2/3), (-1/3), (3/8)] : Space) + 0 = 1 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[2, 1, 4] : Space) (!₂[(2/3), (-1/3), (3/8)] : Space) + 0 = (5/2) ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[3, 0, (-4)] : Space) (!₂[(2/3), (-1/3), (3/8)] : Space) + 3 = (7/2) ∧ (0:ℝ) < 3
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-3), 0, (-4)] : Space) (!₂[(2/3), (-1/3), (-3/8)] : Space) + 4 = (7/2) ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), 0] : Space) (!₂[(2/3), (-1/3), (-3/8)] : Space) + 2 = 1 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), 4] : Space) (!₂[(2/3), (-1/3), (-3/8)] : Space) + 5 = (5/2) ∧ (0:ℝ) < 5
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-2), (-4)] : Space) (!₂[(2/3), (-1/3), (-3/8)] : Space) + 1 = (5/2) ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-2), 0] : Space) (!₂[(2/3), (-1/3), (-3/8)] : Space) + 1 = 1 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, 0] : Space) (!₂[(2/3), (-1/3), (-3/8)] : Space) + 2 = 1 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-3), 4] : Space) (!₂[(2/3), (-1/3), (-3/8)] : Space) + 4 = (7/2) ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 3, 4] : Space) (!₂[(2/3), (-1/3), (-3/8)] : Space) + 6 = (7/2) ∧ (0:ℝ) < 6
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 0] : Space) (!₂[(2/3), (-1/3), (-3/8)] : Space) + 0 = 1 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, 2, (-4)] : Space) (!₂[(2/3), (-1/3), (-3/8)] : Space) + 1 = (5/2) ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 2, 0] : Space) (!₂[(2/3), (-1/3), (-3/8)] : Space) + 1 = 1 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, 0] : Space) (!₂[(2/3), (-1/3), (-3/8)] : Space) + 0 = 1 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[2, 1, 4] : Space) (!₂[(2/3), (-1/3), (-3/8)] : Space) + 3 = (5/2) ∧ (0:ℝ) < 3
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[3, 0, (-4)] : Space) (!₂[(2/3), (-1/3), (-3/8)] : Space) + 0 = (7/2) ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-3), 0, (-4)] : Space) (!₂[(1/2), 0, (-1/2)] : Space) + 3 = (7/2) ∧ (0:ℝ) < 3
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), 0] : Space) (!₂[(1/2), 0, (-1/2)] : Space) + 2 = 1 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), 4] : Space) (!₂[(1/2), 0, (-1/2)] : Space) + (11/2) = (5/2) ∧ (0:ℝ) < (11/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-2), (-4)] : Space) (!₂[(1/2), 0, (-1/2)] : Space) + 1 = (5/2) ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-2), 0] : Space) (!₂[(1/2), 0, (-1/2)] : Space) + (3/2) = 1 ∧ (0:ℝ) < (3/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, 0] : Space) (!₂[(1/2), 0, (-1/2)] : Space) + (3/2) = 1 ∧ (0:ℝ) < (3/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-3), 4] : Space) (!₂[(1/2), 0, (-1/2)] : Space) + (11/2) = (7/2) ∧ (0:ℝ) < (11/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 3, 4] : Space) (!₂[(1/2), 0, (-1/2)] : Space) + (11/2) = (7/2) ∧ (0:ℝ) < (11/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 0] : Space) (!₂[(1/2), 0, (-1/2)] : Space) + (1/2) = 1 ∧ (0:ℝ) < (1/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 2, (-4)] : Space) (!₂[(1/2), 0, (-1/2)] : Space) + 0 = (5/2) ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, 2, 0] : Space) (!₂[(1/2), 0, (-1/2)] : Space) + (1/2) = 1 ∧ (0:ℝ) < (1/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, 0] : Space) (!₂[(1/2), 0, (-1/2)] : Space) + 0 = 1 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[2, 1, 4] : Space) (!₂[(1/2), 0, (-1/2)] : Space) + (7/2) = (5/2) ∧ (0:ℝ) < (7/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[3, 0, (-4)] : Space) (!₂[(1/2), 0, (-1/2)] : Space) + 0 = (7/2) ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-3), 0, (-4)] : Space) (!₂[(-1/3), (-1/3), (3/8)] : Space) + 4 = (7/2) ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), 0] : Space) (!₂[(-1/3), (-1/3), (3/8)] : Space) + 0 = 1 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-2), (-1), 4] : Space) (!₂[(-1/3), (-1/3), (3/8)] : Space) + 0 = (5/2) ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), (-2), (-4)] : Space) (!₂[(-1/3), (-1/3), (3/8)] : Space) + 3 = (5/2) ∧ (0:ℝ) < 3
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-2), 0] : Space) (!₂[(-1/3), (-1/3), (3/8)] : Space) + 0 = 1 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), 1, 0] : Space) (!₂[(-1/3), (-1/3), (3/8)] : Space) + 1 = 1 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-3), 4] : Space) (!₂[(-1/3), (-1/3), (3/8)] : Space) + 1 = (7/2) ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 3, 4] : Space) (!₂[(-1/3), (-1/3), (3/8)] : Space) + 3 = (7/2) ∧ (0:ℝ) < 3
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 0] : Space) (!₂[(-1/3), (-1/3), (3/8)] : Space) + 1 = 1 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 2, (-4)] : Space) (!₂[(-1/3), (-1/3), (3/8)] : Space) + 5 = (5/2) ∧ (0:ℝ) < 5
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 2, 0] : Space) (!₂[(-1/3), (-1/3), (3/8)] : Space) + 2 = 1 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, 0] : Space) (!₂[(-1/3), (-1/3), (3/8)] : Space) + 2 = 1 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, 4] : Space) (!₂[(-1/3), (-1/3), (3/8)] : Space) + 2 = (5/2) ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[3, 0, (-4)] : Space) (!₂[(-1/3), (-1/3), (3/8)] : Space) + 6 = (7/2) ∧ (0:ℝ) < 6
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-3), 0, (-4)] : Space) (!₂[(-1/3), (-1/3), (-3/8)] : Space) + 1 = (7/2) ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), 0] : Space) (!₂[(-1/3), (-1/3), (-3/8)] : Space) + 0 = 1 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-2), (-1), 4] : Space) (!₂[(-1/3), (-1/3), (-3/8)] : Space) + 3 = (5/2) ∧ (0:ℝ) < 3
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-2), (-4)] : Space) (!₂[(-1/3), (-1/3), (-3/8)] : Space) + 0 = (5/2) ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), (-2), 0] : Space) (!₂[(-1/3), (-1/3), (-3/8)] : Space) + 0 = 1 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), 1, 0] : Space) (!₂[(-1/3), (-1/3), (-3/8)] : Space) + 1 = 1 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-3), 4] : Space) (!₂[(-1/3), (-1/3), (-3/8)] : Space) + 4 = (7/2) ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 3, 4] : Space) (!₂[(-1/3), (-1/3), (-3/8)] : Space) + 6 = (7/2) ∧ (0:ℝ) < 6
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 0] : Space) (!₂[(-1/3), (-1/3), (-3/8)] : Space) + 1 = 1 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 2, (-4)] : Space) (!₂[(-1/3), (-1/3), (-3/8)] : Space) + 2 = (5/2) ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 2, 0] : Space) (!₂[(-1/3), (-1/3), (-3/8)] : Space) + 2 = 1 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, 0] : Space) (!₂[(-1/3), (-1/3), (-3/8)] : Space) + 2 = 1 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, 4] : Space) (!₂[(-1/3), (-1/3), (-3/8)] : Space) + 5 = (5/2) ∧ (0:ℝ) < 5
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[3, 0, (-4)] : Space) (!₂[(-1/3), (-1/3), (-3/8)] : Space) + 3 = (7/2) ∧ (0:ℝ) < 3
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-3), 0, (-4)] : Space) (!₂[(-2/3), (1/3), (3/8)] : Space) + 3 = (7/2) ∧ (0:ℝ) < 3
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), 0] : Space) (!₂[(-2/3), (1/3), (3/8)] : Space) + 0 = 1 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-2), (-1), 4] : Space) (!₂[(-2/3), (1/3), (3/8)] : Space) + 0 = (5/2) ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), (-2), (-4)] : Space) (!₂[(-2/3), (1/3), (3/8)] : Space) + 4 = (5/2) ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-2), 0] : Space) (!₂[(-2/3), (1/3), (3/8)] : Space) + 1 = 1 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, 0] : Space) (!₂[(-2/3), (1/3), (3/8)] : Space) + 0 = 1 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[0, (-3), 4] : Space) (!₂[(-2/3), (1/3), (3/8)] : Space) + 3 = (7/2) ∧ (0:ℝ) < 3
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 3, 4] : Space) (!₂[(-2/3), (1/3), (3/8)] : Space) + 1 = (7/2) ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 0] : Space) (!₂[(-2/3), (1/3), (3/8)] : Space) + 2 = 1 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 2, (-4)] : Space) (!₂[(-2/3), (1/3), (3/8)] : Space) + 4 = (5/2) ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 2, 0] : Space) (!₂[(-2/3), (1/3), (3/8)] : Space) + 1 = 1 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, 0] : Space) (!₂[(-2/3), (1/3), (3/8)] : Space) + 2 = 1 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, 4] : Space) (!₂[(-2/3), (1/3), (3/8)] : Space) + 2 = (5/2) ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[3, 0, (-4)] : Space) (!₂[(-2/3), (1/3), (3/8)] : Space) + 7 = (7/2) ∧ (0:ℝ) < 7
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-3), 0, (-4)] : Space) (!₂[(-2/3), (1/3), (-3/8)] : Space) + 0 = (7/2) ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-2), (-1), 0] : Space) (!₂[(-2/3), (1/3), (-3/8)] : Space) + 0 = 1 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-2), (-1), 4] : Space) (!₂[(-2/3), (1/3), (-3/8)] : Space) + 3 = (5/2) ∧ (0:ℝ) < 3
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-2), (-4)] : Space) (!₂[(-2/3), (1/3), (-3/8)] : Space) + 1 = (5/2) ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-2), 0] : Space) (!₂[(-2/3), (1/3), (-3/8)] : Space) + 1 = 1 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, 0] : Space) (!₂[(-2/3), (1/3), (-3/8)] : Space) + 0 = 1 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[0, (-3), 4] : Space) (!₂[(-2/3), (1/3), (-3/8)] : Space) + 6 = (7/2) ∧ (0:ℝ) < 6
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 3, 4] : Space) (!₂[(-2/3), (1/3), (-3/8)] : Space) + 4 = (7/2) ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 0] : Space) (!₂[(-2/3), (1/3), (-3/8)] : Space) + 2 = 1 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 2, (-4)] : Space) (!₂[(-2/3), (1/3), (-3/8)] : Space) + 1 = (5/2) ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 2, 0] : Space) (!₂[(-2/3), (1/3), (-3/8)] : Space) + 1 = 1 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, 0] : Space) (!₂[(-2/3), (1/3), (-3/8)] : Space) + 2 = 1 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, 4] : Space) (!₂[(-2/3), (1/3), (-3/8)] : Space) + 5 = (5/2) ∧ (0:ℝ) < 5
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[3, 0, (-4)] : Space) (!₂[(-2/3), (1/3), (-3/8)] : Space) + 4 = (7/2) ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-3), 0, (-4)] : Space) (!₂[(-1/2), 0, (-1/2)] : Space) + 0 = (7/2) ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-2), (-1), 0] : Space) (!₂[(-1/2), 0, (-1/2)] : Space) + 0 = 1 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-2), (-1), 4] : Space) (!₂[(-1/2), 0, (-1/2)] : Space) + (7/2) = (5/2) ∧ (0:ℝ) < (7/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-2), (-4)] : Space) (!₂[(-1/2), 0, (-1/2)] : Space) + 0 = (5/2) ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), (-2), 0] : Space) (!₂[(-1/2), 0, (-1/2)] : Space) + (1/2) = 1 ∧ (0:ℝ) < (1/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, 0] : Space) (!₂[(-1/2), 0, (-1/2)] : Space) + (1/2) = 1 ∧ (0:ℝ) < (1/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-3), 4] : Space) (!₂[(-1/2), 0, (-1/2)] : Space) + (11/2) = (7/2) ∧ (0:ℝ) < (11/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 3, 4] : Space) (!₂[(-1/2), 0, (-1/2)] : Space) + (11/2) = (7/2) ∧ (0:ℝ) < (11/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 0] : Space) (!₂[(-1/2), 0, (-1/2)] : Space) + (3/2) = 1 ∧ (0:ℝ) < (3/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 2, (-4)] : Space) (!₂[(-1/2), 0, (-1/2)] : Space) + 1 = (5/2) ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 2, 0] : Space) (!₂[(-1/2), 0, (-1/2)] : Space) + (3/2) = 1 ∧ (0:ℝ) < (3/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, 0] : Space) (!₂[(-1/2), 0, (-1/2)] : Space) + 2 = 1 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, 4] : Space) (!₂[(-1/2), 0, (-1/2)] : Space) + (11/2) = (5/2) ∧ (0:ℝ) < (11/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[3, 0, (-4)] : Space) (!₂[(-1/2), 0, (-1/2)] : Space) + 3 = (7/2) ∧ (0:ℝ) < 3
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-3), 0, (-4)] : Space) (!₂[(-1/3), (2/3), (3/8)] : Space) + 4 = (7/2) ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), 0] : Space) (!₂[(-1/3), (2/3), (3/8)] : Space) + 1 = 1 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), 4] : Space) (!₂[(-1/3), (2/3), (3/8)] : Space) + 1 = (5/2) ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-2), (-4)] : Space) (!₂[(-1/3), (2/3), (3/8)] : Space) + 5 = (5/2) ∧ (0:ℝ) < 5
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-2), 0] : Space) (!₂[(-1/3), (2/3), (3/8)] : Space) + 2 = 1 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, 0] : Space) (!₂[(-1/3), (2/3), (3/8)] : Space) + 0 = 1 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[0, (-3), 4] : Space) (!₂[(-1/3), (2/3), (3/8)] : Space) + 4 = (7/2) ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 3, 4] : Space) (!₂[(-1/3), (2/3), (3/8)] : Space) + 0 = (7/2) ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, (-1), 0] : Space) (!₂[(-1/3), (2/3), (3/8)] : Space) + 2 = 1 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 2, (-4)] : Space) (!₂[(-1/3), (2/3), (3/8)] : Space) + 3 = (5/2) ∧ (0:ℝ) < 3
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 2, 0] : Space) (!₂[(-1/3), (2/3), (3/8)] : Space) + 0 = 1 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[2, 1, 0] : Space) (!₂[(-1/3), (2/3), (3/8)] : Space) + 1 = 1 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, 4] : Space) (!₂[(-1/3), (2/3), (3/8)] : Space) + 1 = (5/2) ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[3, 0, (-4)] : Space) (!₂[(-1/3), (2/3), (3/8)] : Space) + 6 = (7/2) ∧ (0:ℝ) < 6
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-3), 0, (-4)] : Space) (!₂[(-1/3), (2/3), (-3/8)] : Space) + 1 = (7/2) ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), 0] : Space) (!₂[(-1/3), (2/3), (-3/8)] : Space) + 1 = 1 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), 4] : Space) (!₂[(-1/3), (2/3), (-3/8)] : Space) + 4 = (5/2) ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-2), (-4)] : Space) (!₂[(-1/3), (2/3), (-3/8)] : Space) + 2 = (5/2) ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-2), 0] : Space) (!₂[(-1/3), (2/3), (-3/8)] : Space) + 2 = 1 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, 0] : Space) (!₂[(-1/3), (2/3), (-3/8)] : Space) + 0 = 1 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[0, (-3), 4] : Space) (!₂[(-1/3), (2/3), (-3/8)] : Space) + 7 = (7/2) ∧ (0:ℝ) < 7
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 3, 4] : Space) (!₂[(-1/3), (2/3), (-3/8)] : Space) + 3 = (7/2) ∧ (0:ℝ) < 3
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 0] : Space) (!₂[(-1/3), (2/3), (-3/8)] : Space) + 2 = 1 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 2, (-4)] : Space) (!₂[(-1/3), (2/3), (-3/8)] : Space) + 0 = (5/2) ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, 2, 0] : Space) (!₂[(-1/3), (2/3), (-3/8)] : Space) + 0 = 1 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[2, 1, 0] : Space) (!₂[(-1/3), (2/3), (-3/8)] : Space) + 1 = 1 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, 4] : Space) (!₂[(-1/3), (2/3), (-3/8)] : Space) + 4 = (5/2) ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[3, 0, (-4)] : Space) (!₂[(-1/3), (2/3), (-3/8)] : Space) + 3 = (7/2) ∧ (0:ℝ) < 3
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-3), 0, (-4)] : Space) (!₂[0, (1/2), (1/2)] : Space) + (11/2) = (7/2) ∧ (0:ℝ) < (11/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), 0] : Space) (!₂[0, (1/2), (1/2)] : Space) + (3/2) = 1 ∧ (0:ℝ) < (3/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), 4] : Space) (!₂[0, (1/2), (1/2)] : Space) + 1 = (5/2) ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-2), (-4)] : Space) (!₂[0, (1/2), (1/2)] : Space) + (11/2) = (5/2) ∧ (0:ℝ) < (11/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-2), 0] : Space) (!₂[0, (1/2), (1/2)] : Space) + 2 = 1 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, 0] : Space) (!₂[0, (1/2), (1/2)] : Space) + (1/2) = 1 ∧ (0:ℝ) < (1/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-3), 4] : Space) (!₂[0, (1/2), (1/2)] : Space) + 3 = (7/2) ∧ (0:ℝ) < 3
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 3, 4] : Space) (!₂[0, (1/2), (1/2)] : Space) + 0 = (7/2) ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, (-1), 0] : Space) (!₂[0, (1/2), (1/2)] : Space) + (3/2) = 1 ∧ (0:ℝ) < (3/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 2, (-4)] : Space) (!₂[0, (1/2), (1/2)] : Space) + (7/2) = (5/2) ∧ (0:ℝ) < (7/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 2, 0] : Space) (!₂[0, (1/2), (1/2)] : Space) + 0 = 1 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[2, 1, 0] : Space) (!₂[0, (1/2), (1/2)] : Space) + (1/2) = 1 ∧ (0:ℝ) < (1/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, 4] : Space) (!₂[0, (1/2), (1/2)] : Space) + 0 = (5/2) ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[3, 0, (-4)] : Space) (!₂[0, (1/2), (1/2)] : Space) + (11/2) = (7/2) ∧ (0:ℝ) < (11/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-3), 0, (-4)] : Space) (!₂[(1/3), (-2/3), (3/8)] : Space) + 6 = (7/2) ∧ (0:ℝ) < 6
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), 0] : Space) (!₂[(1/3), (-2/3), (3/8)] : Space) + 1 = 1 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), 4] : Space) (!₂[(1/3), (-2/3), (3/8)] : Space) + 1 = (5/2) ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-2), (-4)] : Space) (!₂[(1/3), (-2/3), (3/8)] : Space) + 3 = (5/2) ∧ (0:ℝ) < 3
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-2), 0] : Space) (!₂[(1/3), (-2/3), (3/8)] : Space) + 0 = 1 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), 1, 0] : Space) (!₂[(1/3), (-2/3), (3/8)] : Space) + 2 = 1 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-3), 4] : Space) (!₂[(1/3), (-2/3), (3/8)] : Space) + 0 = (7/2) ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[0, 3, 4] : Space) (!₂[(1/3), (-2/3), (3/8)] : Space) + 4 = (7/2) ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 0] : Space) (!₂[(1/3), (-2/3), (3/8)] : Space) + 0 = 1 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, 2, (-4)] : Space) (!₂[(1/3), (-2/3), (3/8)] : Space) + 5 = (5/2) ∧ (0:ℝ) < 5
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 2, 0] : Space) (!₂[(1/3), (-2/3), (3/8)] : Space) + 2 = 1 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, 0] : Space) (!₂[(1/3), (-2/3), (3/8)] : Space) + 1 = 1 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, 4] : Space) (!₂[(1/3), (-2/3), (3/8)] : Space) + 1 = (5/2) ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[3, 0, (-4)] : Space) (!₂[(1/3), (-2/3), (3/8)] : Space) + 4 = (7/2) ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-3), 0, (-4)] : Space) (!₂[(1/3), (-2/3), (-3/8)] : Space) + 3 = (7/2) ∧ (0:ℝ) < 3
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), 0] : Space) (!₂[(1/3), (-2/3), (-3/8)] : Space) + 1 = 1 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), 4] : Space) (!₂[(1/3), (-2/3), (-3/8)] : Space) + 4 = (5/2) ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-2), (-4)] : Space) (!₂[(1/3), (-2/3), (-3/8)] : Space) + 0 = (5/2) ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), (-2), 0] : Space) (!₂[(1/3), (-2/3), (-3/8)] : Space) + 0 = 1 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), 1, 0] : Space) (!₂[(1/3), (-2/3), (-3/8)] : Space) + 2 = 1 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-3), 4] : Space) (!₂[(1/3), (-2/3), (-3/8)] : Space) + 3 = (7/2) ∧ (0:ℝ) < 3
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 3, 4] : Space) (!₂[(1/3), (-2/3), (-3/8)] : Space) + 7 = (7/2) ∧ (0:ℝ) < 7
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 0] : Space) (!₂[(1/3), (-2/3), (-3/8)] : Space) + 0 = 1 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, 2, (-4)] : Space) (!₂[(1/3), (-2/3), (-3/8)] : Space) + 2 = (5/2) ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 2, 0] : Space) (!₂[(1/3), (-2/3), (-3/8)] : Space) + 2 = 1 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, 0] : Space) (!₂[(1/3), (-2/3), (-3/8)] : Space) + 1 = 1 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, 4] : Space) (!₂[(1/3), (-2/3), (-3/8)] : Space) + 4 = (5/2) ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[3, 0, (-4)] : Space) (!₂[(1/3), (-2/3), (-3/8)] : Space) + 1 = (7/2) ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-3), 0, (-4)] : Space) (!₂[0, (-1/2), (1/2)] : Space) + (11/2) = (7/2) ∧ (0:ℝ) < (11/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), 0] : Space) (!₂[0, (-1/2), (1/2)] : Space) + (1/2) = 1 ∧ (0:ℝ) < (1/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), 4] : Space) (!₂[0, (-1/2), (1/2)] : Space) + 0 = (5/2) ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), (-2), (-4)] : Space) (!₂[0, (-1/2), (1/2)] : Space) + (7/2) = (5/2) ∧ (0:ℝ) < (7/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-2), 0] : Space) (!₂[0, (-1/2), (1/2)] : Space) + 0 = 1 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), 1, 0] : Space) (!₂[0, (-1/2), (1/2)] : Space) + (3/2) = 1 ∧ (0:ℝ) < (3/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-3), 4] : Space) (!₂[0, (-1/2), (1/2)] : Space) + 0 = (7/2) ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[0, 3, 4] : Space) (!₂[0, (-1/2), (1/2)] : Space) + 3 = (7/2) ∧ (0:ℝ) < 3
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 0] : Space) (!₂[0, (-1/2), (1/2)] : Space) + (1/2) = 1 ∧ (0:ℝ) < (1/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 2, (-4)] : Space) (!₂[0, (-1/2), (1/2)] : Space) + (11/2) = (5/2) ∧ (0:ℝ) < (11/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 2, 0] : Space) (!₂[0, (-1/2), (1/2)] : Space) + 2 = 1 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, 0] : Space) (!₂[0, (-1/2), (1/2)] : Space) + (3/2) = 1 ∧ (0:ℝ) < (3/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, 4] : Space) (!₂[0, (-1/2), (1/2)] : Space) + 1 = (5/2) ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[3, 0, (-4)] : Space) (!₂[0, (-1/2), (1/2)] : Space) + (11/2) = (7/2) ∧ (0:ℝ) < (11/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-3), 0, (-4)] : Space) (!₂[(1/2), (-1/2), (1/2)] : Space) + 7 = (7/2) ∧ (0:ℝ) < 7
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), 0] : Space) (!₂[(1/2), (-1/2), (1/2)] : Space) + (3/2) = 1 ∧ (0:ℝ) < (3/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), 4] : Space) (!₂[(1/2), (-1/2), (1/2)] : Space) + 1 = (5/2) ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-2), (-4)] : Space) (!₂[(1/2), (-1/2), (1/2)] : Space) + 4 = (5/2) ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-2), 0] : Space) (!₂[(1/2), (-1/2), (1/2)] : Space) + (1/2) = 1 ∧ (0:ℝ) < (1/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, 0] : Space) (!₂[(1/2), (-1/2), (1/2)] : Space) + 2 = 1 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-3), 4] : Space) (!₂[(1/2), (-1/2), (1/2)] : Space) + 0 = (7/2) ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[0, 3, 4] : Space) (!₂[(1/2), (-1/2), (1/2)] : Space) + 3 = (7/2) ∧ (0:ℝ) < 3
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 0] : Space) (!₂[(1/2), (-1/2), (1/2)] : Space) + 0 = 1 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, 2, (-4)] : Space) (!₂[(1/2), (-1/2), (1/2)] : Space) + 5 = (5/2) ∧ (0:ℝ) < 5
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 2, 0] : Space) (!₂[(1/2), (-1/2), (1/2)] : Space) + (3/2) = 1 ∧ (0:ℝ) < (3/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, 0] : Space) (!₂[(1/2), (-1/2), (1/2)] : Space) + (1/2) = 1 ∧ (0:ℝ) < (1/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, 4] : Space) (!₂[(1/2), (-1/2), (1/2)] : Space) + 0 = (5/2) ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[3, 0, (-4)] : Space) (!₂[(1/2), (-1/2), (1/2)] : Space) + 4 = (7/2) ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-3), 0, (-4)] : Space) (!₂[(1/2), (-1/2), (-1/2)] : Space) + 3 = (7/2) ∧ (0:ℝ) < 3
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), 0] : Space) (!₂[(1/2), (-1/2), (-1/2)] : Space) + (3/2) = 1 ∧ (0:ℝ) < (3/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), 4] : Space) (!₂[(1/2), (-1/2), (-1/2)] : Space) + 5 = (5/2) ∧ (0:ℝ) < 5
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-2), (-4)] : Space) (!₂[(1/2), (-1/2), (-1/2)] : Space) + 0 = (5/2) ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), (-2), 0] : Space) (!₂[(1/2), (-1/2), (-1/2)] : Space) + (1/2) = 1 ∧ (0:ℝ) < (1/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, 0] : Space) (!₂[(1/2), (-1/2), (-1/2)] : Space) + 2 = 1 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-3), 4] : Space) (!₂[(1/2), (-1/2), (-1/2)] : Space) + 4 = (7/2) ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 3, 4] : Space) (!₂[(1/2), (-1/2), (-1/2)] : Space) + 7 = (7/2) ∧ (0:ℝ) < 7
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 0] : Space) (!₂[(1/2), (-1/2), (-1/2)] : Space) + 0 = 1 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, 2, (-4)] : Space) (!₂[(1/2), (-1/2), (-1/2)] : Space) + 1 = (5/2) ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 2, 0] : Space) (!₂[(1/2), (-1/2), (-1/2)] : Space) + (3/2) = 1 ∧ (0:ℝ) < (3/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, 0] : Space) (!₂[(1/2), (-1/2), (-1/2)] : Space) + (1/2) = 1 ∧ (0:ℝ) < (1/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, 4] : Space) (!₂[(1/2), (-1/2), (-1/2)] : Space) + 4 = (5/2) ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[3, 0, (-4)] : Space) (!₂[(1/2), (-1/2), (-1/2)] : Space) + 0 = (7/2) ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-3), 0, (-4)] : Space) (!₂[(-1/2), (1/2), (1/2)] : Space) + 4 = (7/2) ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), 0] : Space) (!₂[(-1/2), (1/2), (1/2)] : Space) + (1/2) = 1 ∧ (0:ℝ) < (1/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), 4] : Space) (!₂[(-1/2), (1/2), (1/2)] : Space) + 0 = (5/2) ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), (-2), (-4)] : Space) (!₂[(-1/2), (1/2), (1/2)] : Space) + 5 = (5/2) ∧ (0:ℝ) < 5
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-2), 0] : Space) (!₂[(-1/2), (1/2), (1/2)] : Space) + (3/2) = 1 ∧ (0:ℝ) < (3/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, 0] : Space) (!₂[(-1/2), (1/2), (1/2)] : Space) + 0 = 1 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[0, (-3), 4] : Space) (!₂[(-1/2), (1/2), (1/2)] : Space) + 3 = (7/2) ∧ (0:ℝ) < 3
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 3, 4] : Space) (!₂[(-1/2), (1/2), (1/2)] : Space) + 0 = (7/2) ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, (-1), 0] : Space) (!₂[(-1/2), (1/2), (1/2)] : Space) + 2 = 1 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 2, (-4)] : Space) (!₂[(-1/2), (1/2), (1/2)] : Space) + 4 = (5/2) ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 2, 0] : Space) (!₂[(-1/2), (1/2), (1/2)] : Space) + (1/2) = 1 ∧ (0:ℝ) < (1/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, 0] : Space) (!₂[(-1/2), (1/2), (1/2)] : Space) + (3/2) = 1 ∧ (0:ℝ) < (3/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, 4] : Space) (!₂[(-1/2), (1/2), (1/2)] : Space) + 1 = (5/2) ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[3, 0, (-4)] : Space) (!₂[(-1/2), (1/2), (1/2)] : Space) + 7 = (7/2) ∧ (0:ℝ) < 7
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-3), 0, (-4)] : Space) (!₂[(-1/2), (1/2), (-1/2)] : Space) + 0 = (7/2) ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-2), (-1), 0] : Space) (!₂[(-1/2), (1/2), (-1/2)] : Space) + (1/2) = 1 ∧ (0:ℝ) < (1/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), 4] : Space) (!₂[(-1/2), (1/2), (-1/2)] : Space) + 4 = (5/2) ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-2), (-4)] : Space) (!₂[(-1/2), (1/2), (-1/2)] : Space) + 1 = (5/2) ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-2), 0] : Space) (!₂[(-1/2), (1/2), (-1/2)] : Space) + (3/2) = 1 ∧ (0:ℝ) < (3/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, 0] : Space) (!₂[(-1/2), (1/2), (-1/2)] : Space) + 0 = 1 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[0, (-3), 4] : Space) (!₂[(-1/2), (1/2), (-1/2)] : Space) + 7 = (7/2) ∧ (0:ℝ) < 7
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 3, 4] : Space) (!₂[(-1/2), (1/2), (-1/2)] : Space) + 4 = (7/2) ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 0] : Space) (!₂[(-1/2), (1/2), (-1/2)] : Space) + 2 = 1 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 2, (-4)] : Space) (!₂[(-1/2), (1/2), (-1/2)] : Space) + 0 = (5/2) ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, 2, 0] : Space) (!₂[(-1/2), (1/2), (-1/2)] : Space) + (1/2) = 1 ∧ (0:ℝ) < (1/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, 0] : Space) (!₂[(-1/2), (1/2), (-1/2)] : Space) + (3/2) = 1 ∧ (0:ℝ) < (3/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, 4] : Space) (!₂[(-1/2), (1/2), (-1/2)] : Space) + 5 = (5/2) ∧ (0:ℝ) < 5
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[3, 0, (-4)] : Space) (!₂[(-1/2), (1/2), (-1/2)] : Space) + 3 = (7/2) ∧ (0:ℝ) < 3
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-3), 0, (-4)] : Space) (!₂[(-1/6), (1/3), (5/8)] : Space) + (11/2) = (7/2) ∧ (0:ℝ) < (11/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), 0] : Space) (!₂[(-1/6), (1/3), (5/8)] : Space) + 1 = 1 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), 4] : Space) (!₂[(-1/6), (1/3), (5/8)] : Space) + 0 = (5/2) ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), (-2), (-4)] : Space) (!₂[(-1/6), (1/3), (5/8)] : Space) + (11/2) = (5/2) ∧ (0:ℝ) < (11/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-2), 0] : Space) (!₂[(-1/6), (1/3), (5/8)] : Space) + (3/2) = 1 ∧ (0:ℝ) < (3/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, 0] : Space) (!₂[(-1/6), (1/3), (5/8)] : Space) + (1/2) = 1 ∧ (0:ℝ) < (1/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-3), 4] : Space) (!₂[(-1/6), (1/3), (5/8)] : Space) + 2 = (7/2) ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 3, 4] : Space) (!₂[(-1/6), (1/3), (5/8)] : Space) + 0 = (7/2) ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, (-1), 0] : Space) (!₂[(-1/6), (1/3), (5/8)] : Space) + (3/2) = 1 ∧ (0:ℝ) < (3/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 2, (-4)] : Space) (!₂[(-1/6), (1/3), (5/8)] : Space) + (9/2) = (5/2) ∧ (0:ℝ) < (9/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 2, 0] : Space) (!₂[(-1/6), (1/3), (5/8)] : Space) + (1/2) = 1 ∧ (0:ℝ) < (1/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, 0] : Space) (!₂[(-1/6), (1/3), (5/8)] : Space) + 1 = 1 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, 4] : Space) (!₂[(-1/6), (1/3), (5/8)] : Space) + 0 = (5/2) ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[3, 0, (-4)] : Space) (!₂[(-1/6), (1/3), (5/8)] : Space) + (13/2) = (7/2) ∧ (0:ℝ) < (13/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-3), 0, (-4)] : Space) (!₂[(1/6), (-1/3), (5/8)] : Space) + (13/2) = (7/2) ∧ (0:ℝ) < (13/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), 0] : Space) (!₂[(1/6), (-1/3), (5/8)] : Space) + 1 = 1 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), 4] : Space) (!₂[(1/6), (-1/3), (5/8)] : Space) + 0 = (5/2) ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), (-2), (-4)] : Space) (!₂[(1/6), (-1/3), (5/8)] : Space) + (9/2) = (5/2) ∧ (0:ℝ) < (9/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-2), 0] : Space) (!₂[(1/6), (-1/3), (5/8)] : Space) + (1/2) = 1 ∧ (0:ℝ) < (1/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, 0] : Space) (!₂[(1/6), (-1/3), (5/8)] : Space) + (3/2) = 1 ∧ (0:ℝ) < (3/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-3), 4] : Space) (!₂[(1/6), (-1/3), (5/8)] : Space) + 0 = (7/2) ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[0, 3, 4] : Space) (!₂[(1/6), (-1/3), (5/8)] : Space) + 2 = (7/2) ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 0] : Space) (!₂[(1/6), (-1/3), (5/8)] : Space) + (1/2) = 1 ∧ (0:ℝ) < (1/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 2, (-4)] : Space) (!₂[(1/6), (-1/3), (5/8)] : Space) + (11/2) = (5/2) ∧ (0:ℝ) < (11/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 2, 0] : Space) (!₂[(1/6), (-1/3), (5/8)] : Space) + (3/2) = 1 ∧ (0:ℝ) < (3/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, 0] : Space) (!₂[(1/6), (-1/3), (5/8)] : Space) + 1 = 1 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, 4] : Space) (!₂[(1/6), (-1/3), (5/8)] : Space) + 0 = (5/2) ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[3, 0, (-4)] : Space) (!₂[(1/6), (-1/3), (5/8)] : Space) + (11/2) = (7/2) ∧ (0:ℝ) < (11/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-3), 0, (-4)] : Space) (!₂[(-1/3), (1/6), (-5/8)] : Space) + 0 = (7/2) ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-2), (-1), 0] : Space) (!₂[(-1/3), (1/6), (-5/8)] : Space) + (1/2) = 1 ∧ (0:ℝ) < (1/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), 4] : Space) (!₂[(-1/3), (1/6), (-5/8)] : Space) + (9/2) = (5/2) ∧ (0:ℝ) < (9/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-2), (-4)] : Space) (!₂[(-1/3), (1/6), (-5/8)] : Space) + 0 = (5/2) ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), (-2), 0] : Space) (!₂[(-1/3), (1/6), (-5/8)] : Space) + 1 = 1 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, 0] : Space) (!₂[(-1/3), (1/6), (-5/8)] : Space) + (1/2) = 1 ∧ (0:ℝ) < (1/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-3), 4] : Space) (!₂[(-1/3), (1/6), (-5/8)] : Space) + (13/2) = (7/2) ∧ (0:ℝ) < (13/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 3, 4] : Space) (!₂[(-1/3), (1/6), (-5/8)] : Space) + (11/2) = (7/2) ∧ (0:ℝ) < (11/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 0] : Space) (!₂[(-1/3), (1/6), (-5/8)] : Space) + (3/2) = 1 ∧ (0:ℝ) < (3/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 2, (-4)] : Space) (!₂[(-1/3), (1/6), (-5/8)] : Space) + 0 = (5/2) ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, 2, 0] : Space) (!₂[(-1/3), (1/6), (-5/8)] : Space) + 1 = 1 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, 0] : Space) (!₂[(-1/3), (1/6), (-5/8)] : Space) + (3/2) = 1 ∧ (0:ℝ) < (3/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, 4] : Space) (!₂[(-1/3), (1/6), (-5/8)] : Space) + (11/2) = (5/2) ∧ (0:ℝ) < (11/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[3, 0, (-4)] : Space) (!₂[(-1/3), (1/6), (-5/8)] : Space) + 2 = (7/2) ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-3), 0, (-4)] : Space) (!₂[(1/3), (-1/6), (-5/8)] : Space) + 2 = (7/2) ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), 0] : Space) (!₂[(1/3), (-1/6), (-5/8)] : Space) + (3/2) = 1 ∧ (0:ℝ) < (3/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), 4] : Space) (!₂[(1/3), (-1/6), (-5/8)] : Space) + (11/2) = (5/2) ∧ (0:ℝ) < (11/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-2), (-4)] : Space) (!₂[(1/3), (-1/6), (-5/8)] : Space) + 0 = (5/2) ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), (-2), 0] : Space) (!₂[(1/3), (-1/6), (-5/8)] : Space) + 1 = 1 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, 0] : Space) (!₂[(1/3), (-1/6), (-5/8)] : Space) + (3/2) = 1 ∧ (0:ℝ) < (3/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-3), 4] : Space) (!₂[(1/3), (-1/6), (-5/8)] : Space) + (11/2) = (7/2) ∧ (0:ℝ) < (11/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 3, 4] : Space) (!₂[(1/3), (-1/6), (-5/8)] : Space) + (13/2) = (7/2) ∧ (0:ℝ) < (13/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 0] : Space) (!₂[(1/3), (-1/6), (-5/8)] : Space) + (1/2) = 1 ∧ (0:ℝ) < (1/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 2, (-4)] : Space) (!₂[(1/3), (-1/6), (-5/8)] : Space) + 0 = (5/2) ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, 2, 0] : Space) (!₂[(1/3), (-1/6), (-5/8)] : Space) + 1 = 1 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, 0] : Space) (!₂[(1/3), (-1/6), (-5/8)] : Space) + (1/2) = 1 ∧ (0:ℝ) < (1/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, 4] : Space) (!₂[(1/3), (-1/6), (-5/8)] : Space) + (9/2) = (5/2) ∧ (0:ℝ) < (9/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[3, 0, (-4)] : Space) (!₂[(1/3), (-1/6), (-5/8)] : Space) + 0 = (7/2) ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩

#print axioms area3_14V_row_frame

/-- **Goldberg's row of 14-V**: the true cell, the image by `hexF` -/
theorem area3_14V_row :
    Octahedra.FaceData (hexF '' (cell14V)) 24 14 36 [(6, 6), (5, 4), (4, 4), (3, 0)] [(3, 24)] :=
  faceData_image area3_14V_row_frame hexF.toContinuousLinearEquiv

#print axioms area3_14V_row

end GoldbergRevisited
