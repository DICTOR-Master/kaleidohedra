import Area3Layers14V
import GoldbergRevisited.P4FamCert
/-!
# Area 3 (29 Dec 2026): Goldberg's row of 14-V-0 in Lean

Written by `scripts/area3_gen_rows.py` of the atlas study. The certificate cell of `area3_14V0_image`.
The piece is proved equal to the convex hull of its listed corners (`area3_14V0_hull`: the parent cut by one plane at a time,
`hull_cut` of the Part IV library), and the row (corners, faces, edges, faces by number of corners, corners by number of
faces) is `Octahedra.FaceData` by `faceData_of_slack` (`area3_14V0_row`). With Claude (Anthropic).
-/
namespace GoldbergRevisited
open Set

noncomputable def rv14V0_0 : Fin 18 → Space := ![!₂[(1/3), (1/3), 0], !₂[(2/3), (-1/3), 0], !₂[(1/2), 0, (-1/8)], !₂[(-1/3), (-1/3), 0], !₂[(-2/3), (1/3), 0], !₂[(-1/2), 0, (-1/8)], !₂[(-1/3), (2/3), 0], !₂[0, (1/2), (1/8)], !₂[(1/3), (-2/3), 0], !₂[0, (-1/2), (1/8)], !₂[(1/2), (-1/2), (1/8)], !₂[(1/2), (-1/2), (-1/8)], !₂[(-1/2), (1/2), (1/8)], !₂[(-1/2), (1/2), (-1/8)], !₂[(-1/6), (1/3), (1/4)], !₂[(1/6), (-1/3), (1/4)], !₂[(-1/3), (1/6), (-1/4)], !₂[(1/3), (-1/6), (-1/4)]]

theorem rp14V0 : cell14V0 = convexHull ℝ (Set.range rv14V0_0) := by
  rw [cell14V0, Cert.piece, hullL]; congr 1
  simp only [c14v0Cert, c14v0Corners, cornerSet_cons, cornerSet_nil, insert_empty_eq, toSp_lit, rv14V0_0, Matrix.range_cons, Matrix.range_empty, Set.union_empty, Set.singleton_union]
  norm_num

/-- 14-V-0: the piece is the hull of its 18 corners -/
theorem area3_14V0_hull : cell14V0 = convexHull ℝ (Set.range rv14V0_0) := by
  rw [rp14V0]

set_option maxHeartbeats 8000000 in
/-- **Goldberg's row of 14-V-0** (the cell in the frame of the layers): 18 corners, 14 faces, 30 edges, formula 4064-6(12) -/
theorem area3_14V0_row_frame :
    Octahedra.FaceData (cell14V0) 18 14 30 [(6, 4), (5, 0), (4, 6), (3, 4)] [(4, 6), (3, 12)] := by
  refine faceData_of_slack ![!₂[(1/3), (1/3), 0], !₂[(2/3), (-1/3), 0], !₂[(1/2), 0, (-1/8)], !₂[(-1/3), (-1/3), 0], !₂[(-2/3), (1/3), 0], !₂[(-1/2), 0, (-1/8)], !₂[(-1/3), (2/3), 0], !₂[0, (1/2), (1/8)], !₂[(1/3), (-2/3), 0], !₂[0, (-1/2), (1/8)], !₂[(1/2), (-1/2), (1/8)], !₂[(1/2), (-1/2), (-1/8)], !₂[(-1/2), (1/2), (1/8)], !₂[(-1/2), (1/2), (-1/8)], !₂[(-1/6), (1/3), (1/4)], !₂[(1/6), (-1/3), (1/4)], !₂[(-1/3), (1/6), (-1/4)], !₂[(1/3), (-1/6), (-1/4)]]
    ![(!₂[(-3), 0, (-4)], 2), (!₂[(-2), (-1), 0], 1), (!₂[(-2), (-1), 4], 1), (!₂[(-1), (-2), (-4)], 1), (!₂[(-1), (-2), 0], 1), (!₂[(-1), 1, 0], 1), (!₂[0, (-3), 4], 2), (!₂[0, 3, 4], 2), (!₂[1, (-1), 0], 1), (!₂[1, 2, (-4)], 1), (!₂[1, 2, 0], 1), (!₂[2, 1, 0], 1), (!₂[2, 1, 4], 1), (!₂[3, 0, (-4)], 2)]
    ![![false, false, false, false, false, false, false, false, false, true, true, true, true, false], ![false, false, false, false, false, false, false, false, true, false, false, true, true, true], ![false, false, false, false, false, false, false, false, false, true, false, true, false, true], ![false, true, true, true, true, false, false, false, false, false, false, false, false, false], ![true, true, true, false, false, true, false, false, false, false, false, false, false, false], ![true, true, false, true, false, false, false, false, false, false, false, false, false, false], ![false, false, false, false, false, true, false, true, false, true, true, false, false, false], ![false, false, false, false, false, false, false, true, false, false, true, false, true, false], ![false, false, false, true, true, false, true, false, true, false, false, false, false, false], ![false, false, true, false, true, false, true, false, false, false, false, false, false, false], ![false, false, false, false, false, false, true, false, true, false, false, false, true, false], ![false, false, false, true, false, false, false, false, true, false, false, false, false, true], ![false, false, true, false, false, true, false, true, false, false, false, false, false, false], ![true, false, false, false, false, true, false, false, false, true, false, false, false, false], ![false, false, true, false, false, false, false, true, false, false, false, false, true, false], ![false, false, true, false, false, false, true, false, false, false, false, false, true, false], ![true, false, false, true, false, false, false, false, false, true, false, false, false, false], ![false, false, false, true, false, false, false, false, false, true, false, false, false, true]]
    ![![3, 2, 2, 2, 2, 1, 3, 1, 1, 0, 0, 0, 0, 1], ![4, 2, 2, 1, 1, 2, 1, 3, 0, 1, 1, 0, 0, 0], ![3, 2, (5/2), 1, (3/2), (3/2), (5/2), (5/2), (1/2), 0, (1/2), 0, (1/2), 0], ![1, 0, 0, 0, 0, 1, 1, 3, 1, 2, 2, 2, 2, 3], ![0, 0, 0, 1, 1, 0, 3, 1, 2, 1, 1, 2, 2, 4], ![0, 0, (1/2), 0, (1/2), (1/2), (5/2), (5/2), (3/2), 1, (3/2), 2, (5/2), 3], ![1, 1, 1, 2, 2, 0, 4, 0, 2, 0, 0, 1, 1, 3], ![(5/2), (3/2), 1, (5/2), 2, (1/2), 3, 0, (3/2), (1/2), 0, (1/2), 0, (5/2)], ![3, 1, 1, 0, 0, 2, 0, 4, 0, 2, 2, 1, 1, 1], ![(5/2), (1/2), 0, (1/2), 0, (3/2), 0, 3, (1/2), (5/2), 2, (3/2), 1, (5/2)], ![4, (3/2), 1, 1, (1/2), 2, 0, 3, 0, 2, (3/2), (1/2), 0, 1], ![3, (3/2), 2, 0, (1/2), 2, 1, 4, 0, 1, (3/2), (1/2), 1, 0], ![1, (1/2), 0, 2, (3/2), 0, 3, 0, 2, 1, (1/2), (3/2), 1, 4], ![0, (1/2), 1, 1, (3/2), 0, 4, 1, 2, 0, (1/2), (3/2), 2, 3], ![(5/2), 1, 0, (5/2), (3/2), (1/2), 2, 0, (3/2), (3/2), (1/2), 1, 0, (7/2)], ![(7/2), 1, 0, (3/2), (1/2), (3/2), 0, 2, (1/2), (5/2), (3/2), 1, 0, (5/2)], ![0, (1/2), (3/2), 0, 1, (1/2), (7/2), (5/2), (3/2), 0, 1, (3/2), (5/2), 2], ![2, (3/2), (5/2), 0, 1, (3/2), (5/2), (7/2), (1/2), 0, 1, (1/2), (3/2), 0]]
    ![(4, 5, 13, 1, 2), (3, 4, 5, 2, 3), (3, 4, 9, 1, 3), (3, 5, 8, 1, 2), (3, 8, 9, 3, 1), (4, 12, 6, 2, 0), (8, 9, 10, 4, 3), (6, 7, 12, 10, 5), (1, 10, 8, 12, 11), (0, 2, 6, 11, 10), (0, 6, 7, 9, 11), (0, 1, 2, 12, 9), (0, 1, 7, 11, 9), (1, 2, 11, 11, 8)] (area3_14V0_hull.trans rfl) ?_ (by decide) (by decide) (by decide) (by decide)
  intro i j
  fin_cases i <;> fin_cases j
  · show inner ℝ (!₂[(-3), 0, (-4)] : Space) (!₂[(1/3), (1/3), 0] : Space) + 3 = 2 ∧ (0:ℝ) < 3
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), 0] : Space) (!₂[(1/3), (1/3), 0] : Space) + 2 = 1 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), 4] : Space) (!₂[(1/3), (1/3), 0] : Space) + 2 = 1 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-2), (-4)] : Space) (!₂[(1/3), (1/3), 0] : Space) + 2 = 1 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-2), 0] : Space) (!₂[(1/3), (1/3), 0] : Space) + 2 = 1 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, 0] : Space) (!₂[(1/3), (1/3), 0] : Space) + 1 = 1 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-3), 4] : Space) (!₂[(1/3), (1/3), 0] : Space) + 3 = 2 ∧ (0:ℝ) < 3
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 3, 4] : Space) (!₂[(1/3), (1/3), 0] : Space) + 1 = 2 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 0] : Space) (!₂[(1/3), (1/3), 0] : Space) + 1 = 1 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 2, (-4)] : Space) (!₂[(1/3), (1/3), 0] : Space) + 0 = 1 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, 2, 0] : Space) (!₂[(1/3), (1/3), 0] : Space) + 0 = 1 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[2, 1, 0] : Space) (!₂[(1/3), (1/3), 0] : Space) + 0 = 1 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[2, 1, 4] : Space) (!₂[(1/3), (1/3), 0] : Space) + 0 = 1 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[3, 0, (-4)] : Space) (!₂[(1/3), (1/3), 0] : Space) + 1 = 2 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-3), 0, (-4)] : Space) (!₂[(2/3), (-1/3), 0] : Space) + 4 = 2 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), 0] : Space) (!₂[(2/3), (-1/3), 0] : Space) + 2 = 1 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), 4] : Space) (!₂[(2/3), (-1/3), 0] : Space) + 2 = 1 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-2), (-4)] : Space) (!₂[(2/3), (-1/3), 0] : Space) + 1 = 1 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-2), 0] : Space) (!₂[(2/3), (-1/3), 0] : Space) + 1 = 1 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, 0] : Space) (!₂[(2/3), (-1/3), 0] : Space) + 2 = 1 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-3), 4] : Space) (!₂[(2/3), (-1/3), 0] : Space) + 1 = 2 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 3, 4] : Space) (!₂[(2/3), (-1/3), 0] : Space) + 3 = 2 ∧ (0:ℝ) < 3
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 0] : Space) (!₂[(2/3), (-1/3), 0] : Space) + 0 = 1 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, 2, (-4)] : Space) (!₂[(2/3), (-1/3), 0] : Space) + 1 = 1 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 2, 0] : Space) (!₂[(2/3), (-1/3), 0] : Space) + 1 = 1 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, 0] : Space) (!₂[(2/3), (-1/3), 0] : Space) + 0 = 1 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[2, 1, 4] : Space) (!₂[(2/3), (-1/3), 0] : Space) + 0 = 1 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[3, 0, (-4)] : Space) (!₂[(2/3), (-1/3), 0] : Space) + 0 = 2 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-3), 0, (-4)] : Space) (!₂[(1/2), 0, (-1/8)] : Space) + 3 = 2 ∧ (0:ℝ) < 3
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), 0] : Space) (!₂[(1/2), 0, (-1/8)] : Space) + 2 = 1 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), 4] : Space) (!₂[(1/2), 0, (-1/8)] : Space) + (5/2) = 1 ∧ (0:ℝ) < (5/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-2), (-4)] : Space) (!₂[(1/2), 0, (-1/8)] : Space) + 1 = 1 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-2), 0] : Space) (!₂[(1/2), 0, (-1/8)] : Space) + (3/2) = 1 ∧ (0:ℝ) < (3/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, 0] : Space) (!₂[(1/2), 0, (-1/8)] : Space) + (3/2) = 1 ∧ (0:ℝ) < (3/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-3), 4] : Space) (!₂[(1/2), 0, (-1/8)] : Space) + (5/2) = 2 ∧ (0:ℝ) < (5/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 3, 4] : Space) (!₂[(1/2), 0, (-1/8)] : Space) + (5/2) = 2 ∧ (0:ℝ) < (5/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 0] : Space) (!₂[(1/2), 0, (-1/8)] : Space) + (1/2) = 1 ∧ (0:ℝ) < (1/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 2, (-4)] : Space) (!₂[(1/2), 0, (-1/8)] : Space) + 0 = 1 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, 2, 0] : Space) (!₂[(1/2), 0, (-1/8)] : Space) + (1/2) = 1 ∧ (0:ℝ) < (1/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, 0] : Space) (!₂[(1/2), 0, (-1/8)] : Space) + 0 = 1 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[2, 1, 4] : Space) (!₂[(1/2), 0, (-1/8)] : Space) + (1/2) = 1 ∧ (0:ℝ) < (1/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[3, 0, (-4)] : Space) (!₂[(1/2), 0, (-1/8)] : Space) + 0 = 2 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-3), 0, (-4)] : Space) (!₂[(-1/3), (-1/3), 0] : Space) + 1 = 2 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), 0] : Space) (!₂[(-1/3), (-1/3), 0] : Space) + 0 = 1 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-2), (-1), 4] : Space) (!₂[(-1/3), (-1/3), 0] : Space) + 0 = 1 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), (-2), (-4)] : Space) (!₂[(-1/3), (-1/3), 0] : Space) + 0 = 1 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), (-2), 0] : Space) (!₂[(-1/3), (-1/3), 0] : Space) + 0 = 1 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), 1, 0] : Space) (!₂[(-1/3), (-1/3), 0] : Space) + 1 = 1 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-3), 4] : Space) (!₂[(-1/3), (-1/3), 0] : Space) + 1 = 2 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 3, 4] : Space) (!₂[(-1/3), (-1/3), 0] : Space) + 3 = 2 ∧ (0:ℝ) < 3
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 0] : Space) (!₂[(-1/3), (-1/3), 0] : Space) + 1 = 1 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 2, (-4)] : Space) (!₂[(-1/3), (-1/3), 0] : Space) + 2 = 1 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 2, 0] : Space) (!₂[(-1/3), (-1/3), 0] : Space) + 2 = 1 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, 0] : Space) (!₂[(-1/3), (-1/3), 0] : Space) + 2 = 1 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, 4] : Space) (!₂[(-1/3), (-1/3), 0] : Space) + 2 = 1 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[3, 0, (-4)] : Space) (!₂[(-1/3), (-1/3), 0] : Space) + 3 = 2 ∧ (0:ℝ) < 3
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-3), 0, (-4)] : Space) (!₂[(-2/3), (1/3), 0] : Space) + 0 = 2 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-2), (-1), 0] : Space) (!₂[(-2/3), (1/3), 0] : Space) + 0 = 1 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-2), (-1), 4] : Space) (!₂[(-2/3), (1/3), 0] : Space) + 0 = 1 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), (-2), (-4)] : Space) (!₂[(-2/3), (1/3), 0] : Space) + 1 = 1 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-2), 0] : Space) (!₂[(-2/3), (1/3), 0] : Space) + 1 = 1 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, 0] : Space) (!₂[(-2/3), (1/3), 0] : Space) + 0 = 1 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[0, (-3), 4] : Space) (!₂[(-2/3), (1/3), 0] : Space) + 3 = 2 ∧ (0:ℝ) < 3
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 3, 4] : Space) (!₂[(-2/3), (1/3), 0] : Space) + 1 = 2 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 0] : Space) (!₂[(-2/3), (1/3), 0] : Space) + 2 = 1 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 2, (-4)] : Space) (!₂[(-2/3), (1/3), 0] : Space) + 1 = 1 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 2, 0] : Space) (!₂[(-2/3), (1/3), 0] : Space) + 1 = 1 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, 0] : Space) (!₂[(-2/3), (1/3), 0] : Space) + 2 = 1 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, 4] : Space) (!₂[(-2/3), (1/3), 0] : Space) + 2 = 1 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[3, 0, (-4)] : Space) (!₂[(-2/3), (1/3), 0] : Space) + 4 = 2 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-3), 0, (-4)] : Space) (!₂[(-1/2), 0, (-1/8)] : Space) + 0 = 2 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-2), (-1), 0] : Space) (!₂[(-1/2), 0, (-1/8)] : Space) + 0 = 1 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-2), (-1), 4] : Space) (!₂[(-1/2), 0, (-1/8)] : Space) + (1/2) = 1 ∧ (0:ℝ) < (1/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-2), (-4)] : Space) (!₂[(-1/2), 0, (-1/8)] : Space) + 0 = 1 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), (-2), 0] : Space) (!₂[(-1/2), 0, (-1/8)] : Space) + (1/2) = 1 ∧ (0:ℝ) < (1/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, 0] : Space) (!₂[(-1/2), 0, (-1/8)] : Space) + (1/2) = 1 ∧ (0:ℝ) < (1/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-3), 4] : Space) (!₂[(-1/2), 0, (-1/8)] : Space) + (5/2) = 2 ∧ (0:ℝ) < (5/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 3, 4] : Space) (!₂[(-1/2), 0, (-1/8)] : Space) + (5/2) = 2 ∧ (0:ℝ) < (5/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 0] : Space) (!₂[(-1/2), 0, (-1/8)] : Space) + (3/2) = 1 ∧ (0:ℝ) < (3/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 2, (-4)] : Space) (!₂[(-1/2), 0, (-1/8)] : Space) + 1 = 1 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 2, 0] : Space) (!₂[(-1/2), 0, (-1/8)] : Space) + (3/2) = 1 ∧ (0:ℝ) < (3/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, 0] : Space) (!₂[(-1/2), 0, (-1/8)] : Space) + 2 = 1 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, 4] : Space) (!₂[(-1/2), 0, (-1/8)] : Space) + (5/2) = 1 ∧ (0:ℝ) < (5/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[3, 0, (-4)] : Space) (!₂[(-1/2), 0, (-1/8)] : Space) + 3 = 2 ∧ (0:ℝ) < 3
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-3), 0, (-4)] : Space) (!₂[(-1/3), (2/3), 0] : Space) + 1 = 2 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), 0] : Space) (!₂[(-1/3), (2/3), 0] : Space) + 1 = 1 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), 4] : Space) (!₂[(-1/3), (2/3), 0] : Space) + 1 = 1 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-2), (-4)] : Space) (!₂[(-1/3), (2/3), 0] : Space) + 2 = 1 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-2), 0] : Space) (!₂[(-1/3), (2/3), 0] : Space) + 2 = 1 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, 0] : Space) (!₂[(-1/3), (2/3), 0] : Space) + 0 = 1 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[0, (-3), 4] : Space) (!₂[(-1/3), (2/3), 0] : Space) + 4 = 2 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 3, 4] : Space) (!₂[(-1/3), (2/3), 0] : Space) + 0 = 2 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, (-1), 0] : Space) (!₂[(-1/3), (2/3), 0] : Space) + 2 = 1 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 2, (-4)] : Space) (!₂[(-1/3), (2/3), 0] : Space) + 0 = 1 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, 2, 0] : Space) (!₂[(-1/3), (2/3), 0] : Space) + 0 = 1 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[2, 1, 0] : Space) (!₂[(-1/3), (2/3), 0] : Space) + 1 = 1 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, 4] : Space) (!₂[(-1/3), (2/3), 0] : Space) + 1 = 1 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[3, 0, (-4)] : Space) (!₂[(-1/3), (2/3), 0] : Space) + 3 = 2 ∧ (0:ℝ) < 3
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-3), 0, (-4)] : Space) (!₂[0, (1/2), (1/8)] : Space) + (5/2) = 2 ∧ (0:ℝ) < (5/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), 0] : Space) (!₂[0, (1/2), (1/8)] : Space) + (3/2) = 1 ∧ (0:ℝ) < (3/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), 4] : Space) (!₂[0, (1/2), (1/8)] : Space) + 1 = 1 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-2), (-4)] : Space) (!₂[0, (1/2), (1/8)] : Space) + (5/2) = 1 ∧ (0:ℝ) < (5/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-2), 0] : Space) (!₂[0, (1/2), (1/8)] : Space) + 2 = 1 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, 0] : Space) (!₂[0, (1/2), (1/8)] : Space) + (1/2) = 1 ∧ (0:ℝ) < (1/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-3), 4] : Space) (!₂[0, (1/2), (1/8)] : Space) + 3 = 2 ∧ (0:ℝ) < 3
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 3, 4] : Space) (!₂[0, (1/2), (1/8)] : Space) + 0 = 2 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, (-1), 0] : Space) (!₂[0, (1/2), (1/8)] : Space) + (3/2) = 1 ∧ (0:ℝ) < (3/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 2, (-4)] : Space) (!₂[0, (1/2), (1/8)] : Space) + (1/2) = 1 ∧ (0:ℝ) < (1/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 2, 0] : Space) (!₂[0, (1/2), (1/8)] : Space) + 0 = 1 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[2, 1, 0] : Space) (!₂[0, (1/2), (1/8)] : Space) + (1/2) = 1 ∧ (0:ℝ) < (1/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, 4] : Space) (!₂[0, (1/2), (1/8)] : Space) + 0 = 1 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[3, 0, (-4)] : Space) (!₂[0, (1/2), (1/8)] : Space) + (5/2) = 2 ∧ (0:ℝ) < (5/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-3), 0, (-4)] : Space) (!₂[(1/3), (-2/3), 0] : Space) + 3 = 2 ∧ (0:ℝ) < 3
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), 0] : Space) (!₂[(1/3), (-2/3), 0] : Space) + 1 = 1 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), 4] : Space) (!₂[(1/3), (-2/3), 0] : Space) + 1 = 1 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-2), (-4)] : Space) (!₂[(1/3), (-2/3), 0] : Space) + 0 = 1 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), (-2), 0] : Space) (!₂[(1/3), (-2/3), 0] : Space) + 0 = 1 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), 1, 0] : Space) (!₂[(1/3), (-2/3), 0] : Space) + 2 = 1 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-3), 4] : Space) (!₂[(1/3), (-2/3), 0] : Space) + 0 = 2 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[0, 3, 4] : Space) (!₂[(1/3), (-2/3), 0] : Space) + 4 = 2 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 0] : Space) (!₂[(1/3), (-2/3), 0] : Space) + 0 = 1 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, 2, (-4)] : Space) (!₂[(1/3), (-2/3), 0] : Space) + 2 = 1 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 2, 0] : Space) (!₂[(1/3), (-2/3), 0] : Space) + 2 = 1 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, 0] : Space) (!₂[(1/3), (-2/3), 0] : Space) + 1 = 1 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, 4] : Space) (!₂[(1/3), (-2/3), 0] : Space) + 1 = 1 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[3, 0, (-4)] : Space) (!₂[(1/3), (-2/3), 0] : Space) + 1 = 2 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-3), 0, (-4)] : Space) (!₂[0, (-1/2), (1/8)] : Space) + (5/2) = 2 ∧ (0:ℝ) < (5/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), 0] : Space) (!₂[0, (-1/2), (1/8)] : Space) + (1/2) = 1 ∧ (0:ℝ) < (1/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), 4] : Space) (!₂[0, (-1/2), (1/8)] : Space) + 0 = 1 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), (-2), (-4)] : Space) (!₂[0, (-1/2), (1/8)] : Space) + (1/2) = 1 ∧ (0:ℝ) < (1/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-2), 0] : Space) (!₂[0, (-1/2), (1/8)] : Space) + 0 = 1 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), 1, 0] : Space) (!₂[0, (-1/2), (1/8)] : Space) + (3/2) = 1 ∧ (0:ℝ) < (3/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-3), 4] : Space) (!₂[0, (-1/2), (1/8)] : Space) + 0 = 2 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[0, 3, 4] : Space) (!₂[0, (-1/2), (1/8)] : Space) + 3 = 2 ∧ (0:ℝ) < 3
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 0] : Space) (!₂[0, (-1/2), (1/8)] : Space) + (1/2) = 1 ∧ (0:ℝ) < (1/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 2, (-4)] : Space) (!₂[0, (-1/2), (1/8)] : Space) + (5/2) = 1 ∧ (0:ℝ) < (5/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 2, 0] : Space) (!₂[0, (-1/2), (1/8)] : Space) + 2 = 1 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, 0] : Space) (!₂[0, (-1/2), (1/8)] : Space) + (3/2) = 1 ∧ (0:ℝ) < (3/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, 4] : Space) (!₂[0, (-1/2), (1/8)] : Space) + 1 = 1 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[3, 0, (-4)] : Space) (!₂[0, (-1/2), (1/8)] : Space) + (5/2) = 2 ∧ (0:ℝ) < (5/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-3), 0, (-4)] : Space) (!₂[(1/2), (-1/2), (1/8)] : Space) + 4 = 2 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), 0] : Space) (!₂[(1/2), (-1/2), (1/8)] : Space) + (3/2) = 1 ∧ (0:ℝ) < (3/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), 4] : Space) (!₂[(1/2), (-1/2), (1/8)] : Space) + 1 = 1 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-2), (-4)] : Space) (!₂[(1/2), (-1/2), (1/8)] : Space) + 1 = 1 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-2), 0] : Space) (!₂[(1/2), (-1/2), (1/8)] : Space) + (1/2) = 1 ∧ (0:ℝ) < (1/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, 0] : Space) (!₂[(1/2), (-1/2), (1/8)] : Space) + 2 = 1 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-3), 4] : Space) (!₂[(1/2), (-1/2), (1/8)] : Space) + 0 = 2 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[0, 3, 4] : Space) (!₂[(1/2), (-1/2), (1/8)] : Space) + 3 = 2 ∧ (0:ℝ) < 3
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 0] : Space) (!₂[(1/2), (-1/2), (1/8)] : Space) + 0 = 1 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, 2, (-4)] : Space) (!₂[(1/2), (-1/2), (1/8)] : Space) + 2 = 1 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 2, 0] : Space) (!₂[(1/2), (-1/2), (1/8)] : Space) + (3/2) = 1 ∧ (0:ℝ) < (3/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, 0] : Space) (!₂[(1/2), (-1/2), (1/8)] : Space) + (1/2) = 1 ∧ (0:ℝ) < (1/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, 4] : Space) (!₂[(1/2), (-1/2), (1/8)] : Space) + 0 = 1 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[3, 0, (-4)] : Space) (!₂[(1/2), (-1/2), (1/8)] : Space) + 1 = 2 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-3), 0, (-4)] : Space) (!₂[(1/2), (-1/2), (-1/8)] : Space) + 3 = 2 ∧ (0:ℝ) < 3
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), 0] : Space) (!₂[(1/2), (-1/2), (-1/8)] : Space) + (3/2) = 1 ∧ (0:ℝ) < (3/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), 4] : Space) (!₂[(1/2), (-1/2), (-1/8)] : Space) + 2 = 1 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-2), (-4)] : Space) (!₂[(1/2), (-1/2), (-1/8)] : Space) + 0 = 1 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), (-2), 0] : Space) (!₂[(1/2), (-1/2), (-1/8)] : Space) + (1/2) = 1 ∧ (0:ℝ) < (1/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, 0] : Space) (!₂[(1/2), (-1/2), (-1/8)] : Space) + 2 = 1 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-3), 4] : Space) (!₂[(1/2), (-1/2), (-1/8)] : Space) + 1 = 2 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 3, 4] : Space) (!₂[(1/2), (-1/2), (-1/8)] : Space) + 4 = 2 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 0] : Space) (!₂[(1/2), (-1/2), (-1/8)] : Space) + 0 = 1 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, 2, (-4)] : Space) (!₂[(1/2), (-1/2), (-1/8)] : Space) + 1 = 1 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 2, 0] : Space) (!₂[(1/2), (-1/2), (-1/8)] : Space) + (3/2) = 1 ∧ (0:ℝ) < (3/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, 0] : Space) (!₂[(1/2), (-1/2), (-1/8)] : Space) + (1/2) = 1 ∧ (0:ℝ) < (1/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, 4] : Space) (!₂[(1/2), (-1/2), (-1/8)] : Space) + 1 = 1 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[3, 0, (-4)] : Space) (!₂[(1/2), (-1/2), (-1/8)] : Space) + 0 = 2 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-3), 0, (-4)] : Space) (!₂[(-1/2), (1/2), (1/8)] : Space) + 1 = 2 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), 0] : Space) (!₂[(-1/2), (1/2), (1/8)] : Space) + (1/2) = 1 ∧ (0:ℝ) < (1/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), 4] : Space) (!₂[(-1/2), (1/2), (1/8)] : Space) + 0 = 1 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), (-2), (-4)] : Space) (!₂[(-1/2), (1/2), (1/8)] : Space) + 2 = 1 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-2), 0] : Space) (!₂[(-1/2), (1/2), (1/8)] : Space) + (3/2) = 1 ∧ (0:ℝ) < (3/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, 0] : Space) (!₂[(-1/2), (1/2), (1/8)] : Space) + 0 = 1 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[0, (-3), 4] : Space) (!₂[(-1/2), (1/2), (1/8)] : Space) + 3 = 2 ∧ (0:ℝ) < 3
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 3, 4] : Space) (!₂[(-1/2), (1/2), (1/8)] : Space) + 0 = 2 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, (-1), 0] : Space) (!₂[(-1/2), (1/2), (1/8)] : Space) + 2 = 1 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 2, (-4)] : Space) (!₂[(-1/2), (1/2), (1/8)] : Space) + 1 = 1 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 2, 0] : Space) (!₂[(-1/2), (1/2), (1/8)] : Space) + (1/2) = 1 ∧ (0:ℝ) < (1/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, 0] : Space) (!₂[(-1/2), (1/2), (1/8)] : Space) + (3/2) = 1 ∧ (0:ℝ) < (3/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, 4] : Space) (!₂[(-1/2), (1/2), (1/8)] : Space) + 1 = 1 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[3, 0, (-4)] : Space) (!₂[(-1/2), (1/2), (1/8)] : Space) + 4 = 2 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-3), 0, (-4)] : Space) (!₂[(-1/2), (1/2), (-1/8)] : Space) + 0 = 2 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-2), (-1), 0] : Space) (!₂[(-1/2), (1/2), (-1/8)] : Space) + (1/2) = 1 ∧ (0:ℝ) < (1/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), 4] : Space) (!₂[(-1/2), (1/2), (-1/8)] : Space) + 1 = 1 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-2), (-4)] : Space) (!₂[(-1/2), (1/2), (-1/8)] : Space) + 1 = 1 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-2), 0] : Space) (!₂[(-1/2), (1/2), (-1/8)] : Space) + (3/2) = 1 ∧ (0:ℝ) < (3/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, 0] : Space) (!₂[(-1/2), (1/2), (-1/8)] : Space) + 0 = 1 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[0, (-3), 4] : Space) (!₂[(-1/2), (1/2), (-1/8)] : Space) + 4 = 2 ∧ (0:ℝ) < 4
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 3, 4] : Space) (!₂[(-1/2), (1/2), (-1/8)] : Space) + 1 = 2 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 0] : Space) (!₂[(-1/2), (1/2), (-1/8)] : Space) + 2 = 1 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 2, (-4)] : Space) (!₂[(-1/2), (1/2), (-1/8)] : Space) + 0 = 1 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, 2, 0] : Space) (!₂[(-1/2), (1/2), (-1/8)] : Space) + (1/2) = 1 ∧ (0:ℝ) < (1/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, 0] : Space) (!₂[(-1/2), (1/2), (-1/8)] : Space) + (3/2) = 1 ∧ (0:ℝ) < (3/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, 4] : Space) (!₂[(-1/2), (1/2), (-1/8)] : Space) + 2 = 1 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[3, 0, (-4)] : Space) (!₂[(-1/2), (1/2), (-1/8)] : Space) + 3 = 2 ∧ (0:ℝ) < 3
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-3), 0, (-4)] : Space) (!₂[(-1/6), (1/3), (1/4)] : Space) + (5/2) = 2 ∧ (0:ℝ) < (5/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), 0] : Space) (!₂[(-1/6), (1/3), (1/4)] : Space) + 1 = 1 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), 4] : Space) (!₂[(-1/6), (1/3), (1/4)] : Space) + 0 = 1 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), (-2), (-4)] : Space) (!₂[(-1/6), (1/3), (1/4)] : Space) + (5/2) = 1 ∧ (0:ℝ) < (5/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-2), 0] : Space) (!₂[(-1/6), (1/3), (1/4)] : Space) + (3/2) = 1 ∧ (0:ℝ) < (3/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, 0] : Space) (!₂[(-1/6), (1/3), (1/4)] : Space) + (1/2) = 1 ∧ (0:ℝ) < (1/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-3), 4] : Space) (!₂[(-1/6), (1/3), (1/4)] : Space) + 2 = 2 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 3, 4] : Space) (!₂[(-1/6), (1/3), (1/4)] : Space) + 0 = 2 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, (-1), 0] : Space) (!₂[(-1/6), (1/3), (1/4)] : Space) + (3/2) = 1 ∧ (0:ℝ) < (3/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 2, (-4)] : Space) (!₂[(-1/6), (1/3), (1/4)] : Space) + (3/2) = 1 ∧ (0:ℝ) < (3/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 2, 0] : Space) (!₂[(-1/6), (1/3), (1/4)] : Space) + (1/2) = 1 ∧ (0:ℝ) < (1/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, 0] : Space) (!₂[(-1/6), (1/3), (1/4)] : Space) + 1 = 1 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, 4] : Space) (!₂[(-1/6), (1/3), (1/4)] : Space) + 0 = 1 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[3, 0, (-4)] : Space) (!₂[(-1/6), (1/3), (1/4)] : Space) + (7/2) = 2 ∧ (0:ℝ) < (7/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-3), 0, (-4)] : Space) (!₂[(1/6), (-1/3), (1/4)] : Space) + (7/2) = 2 ∧ (0:ℝ) < (7/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), 0] : Space) (!₂[(1/6), (-1/3), (1/4)] : Space) + 1 = 1 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), 4] : Space) (!₂[(1/6), (-1/3), (1/4)] : Space) + 0 = 1 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), (-2), (-4)] : Space) (!₂[(1/6), (-1/3), (1/4)] : Space) + (3/2) = 1 ∧ (0:ℝ) < (3/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-2), 0] : Space) (!₂[(1/6), (-1/3), (1/4)] : Space) + (1/2) = 1 ∧ (0:ℝ) < (1/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, 0] : Space) (!₂[(1/6), (-1/3), (1/4)] : Space) + (3/2) = 1 ∧ (0:ℝ) < (3/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-3), 4] : Space) (!₂[(1/6), (-1/3), (1/4)] : Space) + 0 = 2 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[0, 3, 4] : Space) (!₂[(1/6), (-1/3), (1/4)] : Space) + 2 = 2 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 0] : Space) (!₂[(1/6), (-1/3), (1/4)] : Space) + (1/2) = 1 ∧ (0:ℝ) < (1/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 2, (-4)] : Space) (!₂[(1/6), (-1/3), (1/4)] : Space) + (5/2) = 1 ∧ (0:ℝ) < (5/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 2, 0] : Space) (!₂[(1/6), (-1/3), (1/4)] : Space) + (3/2) = 1 ∧ (0:ℝ) < (3/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, 0] : Space) (!₂[(1/6), (-1/3), (1/4)] : Space) + 1 = 1 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, 4] : Space) (!₂[(1/6), (-1/3), (1/4)] : Space) + 0 = 1 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[3, 0, (-4)] : Space) (!₂[(1/6), (-1/3), (1/4)] : Space) + (5/2) = 2 ∧ (0:ℝ) < (5/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-3), 0, (-4)] : Space) (!₂[(-1/3), (1/6), (-1/4)] : Space) + 0 = 2 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-2), (-1), 0] : Space) (!₂[(-1/3), (1/6), (-1/4)] : Space) + (1/2) = 1 ∧ (0:ℝ) < (1/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), 4] : Space) (!₂[(-1/3), (1/6), (-1/4)] : Space) + (3/2) = 1 ∧ (0:ℝ) < (3/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-2), (-4)] : Space) (!₂[(-1/3), (1/6), (-1/4)] : Space) + 0 = 1 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), (-2), 0] : Space) (!₂[(-1/3), (1/6), (-1/4)] : Space) + 1 = 1 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, 0] : Space) (!₂[(-1/3), (1/6), (-1/4)] : Space) + (1/2) = 1 ∧ (0:ℝ) < (1/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-3), 4] : Space) (!₂[(-1/3), (1/6), (-1/4)] : Space) + (7/2) = 2 ∧ (0:ℝ) < (7/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 3, 4] : Space) (!₂[(-1/3), (1/6), (-1/4)] : Space) + (5/2) = 2 ∧ (0:ℝ) < (5/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 0] : Space) (!₂[(-1/3), (1/6), (-1/4)] : Space) + (3/2) = 1 ∧ (0:ℝ) < (3/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 2, (-4)] : Space) (!₂[(-1/3), (1/6), (-1/4)] : Space) + 0 = 1 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, 2, 0] : Space) (!₂[(-1/3), (1/6), (-1/4)] : Space) + 1 = 1 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, 0] : Space) (!₂[(-1/3), (1/6), (-1/4)] : Space) + (3/2) = 1 ∧ (0:ℝ) < (3/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, 4] : Space) (!₂[(-1/3), (1/6), (-1/4)] : Space) + (5/2) = 1 ∧ (0:ℝ) < (5/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[3, 0, (-4)] : Space) (!₂[(-1/3), (1/6), (-1/4)] : Space) + 2 = 2 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-3), 0, (-4)] : Space) (!₂[(1/3), (-1/6), (-1/4)] : Space) + 2 = 2 ∧ (0:ℝ) < 2
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), 0] : Space) (!₂[(1/3), (-1/6), (-1/4)] : Space) + (3/2) = 1 ∧ (0:ℝ) < (3/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-2), (-1), 4] : Space) (!₂[(1/3), (-1/6), (-1/4)] : Space) + (5/2) = 1 ∧ (0:ℝ) < (5/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), (-2), (-4)] : Space) (!₂[(1/3), (-1/6), (-1/4)] : Space) + 0 = 1 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[(-1), (-2), 0] : Space) (!₂[(1/3), (-1/6), (-1/4)] : Space) + 1 = 1 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[(-1), 1, 0] : Space) (!₂[(1/3), (-1/6), (-1/4)] : Space) + (3/2) = 1 ∧ (0:ℝ) < (3/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, (-3), 4] : Space) (!₂[(1/3), (-1/6), (-1/4)] : Space) + (5/2) = 2 ∧ (0:ℝ) < (5/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[0, 3, 4] : Space) (!₂[(1/3), (-1/6), (-1/4)] : Space) + (7/2) = 2 ∧ (0:ℝ) < (7/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, (-1), 0] : Space) (!₂[(1/3), (-1/6), (-1/4)] : Space) + (1/2) = 1 ∧ (0:ℝ) < (1/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[1, 2, (-4)] : Space) (!₂[(1/3), (-1/6), (-1/4)] : Space) + 0 = 1 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩
  · show inner ℝ (!₂[1, 2, 0] : Space) (!₂[(1/3), (-1/6), (-1/4)] : Space) + 1 = 1 ∧ (0:ℝ) < 1
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, 0] : Space) (!₂[(1/3), (-1/6), (-1/4)] : Space) + (1/2) = 1 ∧ (0:ℝ) < (1/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[2, 1, 4] : Space) (!₂[(1/3), (-1/6), (-1/4)] : Space) + (3/2) = 1 ∧ (0:ℝ) < (3/2)
    exact ⟨by rw [inner3v]; norm_num, by norm_num⟩
  · show inner ℝ (!₂[3, 0, (-4)] : Space) (!₂[(1/3), (-1/6), (-1/4)] : Space) + 0 = 2 ∧ (0:ℝ) = 0
    exact ⟨by rw [inner3v]; norm_num, rfl⟩

#print axioms area3_14V0_row_frame

/-- **Goldberg's row of 14-V-0**: the true cell, the image by `hexF` -/
theorem area3_14V0_row :
    Octahedra.FaceData (hexF '' (cell14V0)) 18 14 30 [(6, 4), (5, 0), (4, 6), (3, 4)] [(4, 6), (3, 12)] :=
  faceData_image area3_14V0_row_frame hexF.toContinuousLinearEquiv

#print axioms area3_14V0_row

end GoldbergRevisited
