import Area3XFam
import GoldbergRevisited.P4FamCert
/-! # Area 3 (29 Dec 2026): 12-X for every inner point, Goldberg's rows (faces, edges, corners) by the face data of Part IV (written by `scripts/area3_gen_12xfam.py`; see `Area3XFam.lean`).
With Claude (Anthropic). -/
set_option linter.unusedVariables false
set_option linter.unusedTactic false
set_option linter.unreachableTactic false
namespace GoldbergRevisited
open Set MeasureTheory
open scoped Pointwise

section XFam

variable {a b L d : ℝ}

set_option maxHeartbeats 4000000 in
/-- **Goldberg's row of 12-X**, for every inner point: corners, faces, edges, faces by number of corners, corners by number of faces -/
theorem cellX_faceData (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hd : 0 < d) (he : 0 < L - d) (hL : 0 < L) :
    Octahedra.FaceData (cellX a b L d) 14 12 24 [(4, 12), (3, 0)] [(4, 6), (3, 8)] := by
  have s0 : (0:ℝ) < 3 * d := by linarith
  have s1 : (0:ℝ) < 6 * b * L := by linarith [mul_pos hb hL]
  have s2 : (0:ℝ) < -6 * a * L - 6 * b * L + 6 * L + 3 * d := by linarith [mul_pos hc hL]
  have s3 : (0:ℝ) < 6 * a * L := by linarith [mul_pos ha hL]
  have s4 : (0:ℝ) < -6 * a * L + 6 * L := by linarith [mul_pos hb hL, mul_pos hc hL]
  have s5 : (0:ℝ) < -6 * b * L + 6 * L := by linarith [mul_pos ha hL, mul_pos hc hL]
  have s6 : (0:ℝ) < -6 * a * L - 6 * b * L + 6 * L := by linarith [mul_pos hc hL]
  have s7 : (0:ℝ) < 6 * a * L + 3 * d := by linarith [mul_pos ha hL]
  have s8 : (0:ℝ) < 6 * a * L + 6 * b * L := by linarith [mul_pos ha hL, mul_pos hb hL]
  have s9 : (0:ℝ) < 6 * b * L + 3 * d := by linarith [mul_pos hb hL]
  have s10 : (0:ℝ) < -6 * a * d - 3 * b * d + 6 * d := by linarith [mul_pos hb hd, mul_pos hc hd]
  have s11 : (0:ℝ) < 6 * a * d + 3 * b * d := by linarith [mul_pos ha hd, mul_pos hb hd]
  have s12 : (0:ℝ) < 6 * b * L - 6 * b * d := by linarith [mul_pos hb he]
  have s13 : (0:ℝ) < -6 * a * L - 6 * b * L + 3 * b * d + 6 * L := by linarith [mul_pos hb hd, mul_pos hc hL]
  have s14 : (0:ℝ) < 6 * a * L + 3 * b * d := by linarith [mul_pos ha hL, mul_pos hb hd]
  have s15 : (0:ℝ) < 6 * a ^ 2 * L + 6 * a * b * L - 12 * a * L + 6 * b ^ 2 * L - 6 * b * L + 6 * L := by linarith [mul_pos (mul_pos hb hb) hL, mul_pos (mul_pos hb hc) hL, mul_pos (mul_pos hc hc) hL]
  have s16 : (0:ℝ) < -6 * a ^ 2 * L - 6 * a * b * L - 6 * b ^ 2 * L + 6 * L := by linarith [mul_pos hc hL, mul_pos (mul_pos ha hb) hL, mul_pos (mul_pos ha hc) hL, mul_pos (mul_pos hb hc) hL]
  have s17 : (0:ℝ) < -6 * a ^ 2 * L - 6 * a * b * L + 12 * a * L - 6 * b ^ 2 * L + 6 * b * L := by linarith [mul_pos ha hL, mul_pos (mul_pos ha hb) hL, mul_pos (mul_pos ha hc) hL, mul_pos (mul_pos hb hc) hL]
  have s18 : (0:ℝ) < 6 * a ^ 2 * L + 6 * a * b * L + 6 * b ^ 2 * L := by linarith [mul_pos (mul_pos ha ha) hL, mul_pos (mul_pos ha hb) hL, mul_pos (mul_pos hb hb) hL]
  have s19 : (0:ℝ) < -3 * a * d + 3 * b * d + 3 * d := by linarith [mul_pos hb hd, mul_pos hc hd]
  have s20 : (0:ℝ) < 3 * a * d - 3 * b * d + 3 * d := by linarith [mul_pos ha hd, mul_pos hc hd]
  have s21 : (0:ℝ) < -3 * a * d + 6 * b * L - 3 * b * d + 3 * d := by linarith [mul_pos hb hL, mul_pos hc hd]
  have s22 : (0:ℝ) < -6 * a * L + 6 * a * d - 6 * b * L + 6 * b * d + 6 * L - 6 * d := by linarith [mul_pos hc he]
  have s23 : (0:ℝ) < 6 * a * L - 3 * a * d - 3 * b * d + 3 * d := by linarith [mul_pos ha hL, mul_pos hc hd]
  have s24 : (0:ℝ) < -6 * a ^ 2 * L - 6 * a * b * L + 6 * a * L - 6 * b ^ 2 * L + 12 * b * L := by linarith [mul_pos hb hL, mul_pos (mul_pos ha hb) hL, mul_pos (mul_pos ha hc) hL, mul_pos (mul_pos hb hc) hL]
  have s25 : (0:ℝ) < 6 * a ^ 2 * L + 6 * a * b * L - 6 * a * L + 6 * b ^ 2 * L - 12 * b * L + 6 * L := by linarith [mul_pos (mul_pos ha ha) hL, mul_pos (mul_pos ha hc) hL, mul_pos (mul_pos hc hc) hL]
  have s26 : (0:ℝ) < 3 * a * d + 6 * b * d := by linarith [mul_pos ha hd, mul_pos hb hd]
  have s27 : (0:ℝ) < -3 * a * d - 6 * b * d + 6 * d := by linarith [mul_pos ha hd, mul_pos hc hd]
  have s28 : (0:ℝ) < 3 * a * d + 6 * b * L := by linarith [mul_pos ha hd, mul_pos hb hL]
  have s29 : (0:ℝ) < -6 * a * L + 3 * a * d - 6 * b * L + 6 * L := by linarith [mul_pos ha hd, mul_pos hc hL]
  have s30 : (0:ℝ) < 6 * a * L - 6 * a * d := by linarith [mul_pos ha he]
  have s31 : (0:ℝ) < 6 * b * L + 6 * b * d := by linarith [mul_pos hb hd, mul_pos hb hL]
  have s32 : (0:ℝ) < -6 * a * L - 6 * a * d - 6 * b * L - 6 * b * d + 6 * L + 6 * d := by linarith [mul_pos hc hd, mul_pos hc hL]
  have s33 : (0:ℝ) < 6 * a * L + 6 * a * d := by linarith [mul_pos ha hd, mul_pos ha hL]
  have s34 : (0:ℝ) < 12 * a * b * L + 6 * b ^ 2 * L := by linarith [mul_pos (mul_pos ha hb) hL, mul_pos (mul_pos hb hb) hL]
  have s35 : (0:ℝ) < -12 * a * b * L - 6 * b ^ 2 * L + 12 * b * L := by linarith [mul_pos (mul_pos hb hb) hL, mul_pos (mul_pos hb hc) hL]
  have s36 : (0:ℝ) < 6 * a ^ 2 * L - 12 * a * L - 6 * b ^ 2 * L + 6 * L := by linarith [mul_pos (mul_pos hb hc) hL, mul_pos (mul_pos hc hc) hL]
  have s37 : (0:ℝ) < -6 * a ^ 2 * L + 6 * b ^ 2 * L - 12 * b * L + 6 * L := by linarith [mul_pos (mul_pos ha hc) hL, mul_pos (mul_pos hc hc) hL]
  have s38 : (0:ℝ) < -6 * a ^ 2 * L - 12 * a * b * L + 12 * a * L := by linarith [mul_pos (mul_pos ha ha) hL, mul_pos (mul_pos ha hc) hL]
  have s39 : (0:ℝ) < 6 * a ^ 2 * L + 12 * a * b * L := by linarith [mul_pos (mul_pos ha ha) hL, mul_pos (mul_pos ha hb) hL]
  refine faceData_of_slack ![!₂[L, L, L], !₂[L + 1, L - 1, L], !₂[L + 1, L, L - 1], !₂[a + L - d, -a - b + L - d, b + L - d], !₂[-a - b + L - d + 2, b + L - d - 1, a + L - d - 1], !₂[b + L - d, a + L - d, -a - b + L - d], !₂[a + b + L + d, -a + L + d, -b + L + d], !₂[-L, -L, -L], !₂[-L + 1, -L - 1, -L], !₂[-L + 1, -L, -L - 1], !₂[a - L + d, -a - b - L + d, b - L + d], !₂[-a - b - L + d + 2, b - L + d - 1, a - L + d - 1], !₂[b - L + d, a - L + d, -a - b - L + d], !₂[a + b - L - d, -a - L - d, -b - L - d]]
    ![(!₂[b - d, b - d, b + 2 * d], 3 * b * L), (!₂[-a - b + 2 * d + 1, -a - b - d + 1, -a - b - d + 1], -3 * a * L - 3 * b * L + 3 * L + 3 * d), (!₂[a - d, a + 2 * d, a - d], 3 * a * L), (!₂[-b - d, -b - d, -b + 2 * d], 3 * b * L), (!₂[a + b + 2 * d - 1, a + b - d - 1, a + b - d - 1], -3 * a * L - 3 * b * L + 3 * L + 3 * d), (!₂[-a - d, -a + 2 * d, -a - d], 3 * a * L), (!₂[-2 * a * L - 4 * b * L, -2 * a * L + 2 * b * L, 4 * a * L + 2 * b * L], 0), (!₂[2 * a * L + 4 * b * L - 2 * L, 2 * a * L - 2 * b * L - 2 * L, -4 * a * L - 2 * b * L + 4 * L], 6 * b * L), (!₂[-2 * a * L + 2 * b * L + 2 * L, 4 * a * L + 2 * b * L - 4 * L, -2 * a * L - 4 * b * L + 2 * L], -6 * a * L + 6 * L), (!₂[2 * a * L - 2 * b * L + 2 * L, -4 * a * L - 2 * b * L + 2 * L, 2 * a * L + 4 * b * L - 4 * L], -6 * b * L + 6 * L), (!₂[4 * a * L + 2 * b * L - 2 * L, -2 * a * L - 4 * b * L + 4 * L, -2 * a * L + 2 * b * L - 2 * L], 6 * a * L), (!₂[-4 * a * L - 2 * b * L, 2 * a * L + 4 * b * L, 2 * a * L - 2 * b * L], 0)]
    ![![true, false, true, false, false, false, true, false, false, false, false, true], ![true, true, false, false, false, false, false, true, true, false, false, false], ![false, true, true, false, false, false, false, false, false, true, true, false], ![true, false, false, false, false, false, true, true, false, false, false, false], ![false, true, false, false, false, false, false, false, true, true, false, false], ![false, false, true, false, false, false, false, false, false, false, true, true], ![true, true, true, false, false, false, false, false, false, false, false, false], ![false, false, false, true, false, true, true, false, false, false, false, true], ![false, false, false, true, true, false, false, true, true, false, false, false], ![false, false, false, false, true, true, false, false, false, true, true, false], ![false, false, false, true, false, false, true, true, false, false, false, false], ![false, false, false, false, true, false, false, false, true, true, false, false], ![false, false, false, false, false, true, false, false, false, false, true, true], ![false, false, false, true, true, true, false, false, false, false, false, false]]
    ![![0, 3 * d, 0, 6 * b * L, -6 * a * L - 6 * b * L + 6 * L + 3 * d, 6 * a * L, 0, 6 * b * L, -6 * a * L + 6 * L, -6 * b * L + 6 * L, 6 * a * L, 0], ![0, 0, 3 * d, 6 * b * L, -6 * a * L - 6 * b * L + 6 * L, 6 * a * L + 3 * d, 6 * b * L, 0, 0, -6 * a * L - 6 * b * L + 6 * L, -6 * b * L + 6 * L, 6 * a * L + 6 * b * L], ![3 * d, 0, 0, 6 * b * L + 3 * d, -6 * a * L - 6 * b * L + 6 * L, 6 * a * L, 6 * a * L + 6 * b * L, -6 * a * L + 6 * L, -6 * a * L - 6 * b * L + 6 * L, 0, 0, 6 * a * L], ![0, -6 * a * d - 3 * b * d + 6 * d, 6 * a * d + 3 * b * d, 6 * b * L - 6 * b * d, -6 * a * L - 6 * b * L + 3 * b * d + 6 * L, 6 * a * L + 3 * b * d, 0, 0, 6 * a ^ 2 * L + 6 * a * b * L - 12 * a * L + 6 * b ^ 2 * L - 6 * b * L + 6 * L, -6 * a ^ 2 * L - 6 * a * b * L - 6 * b ^ 2 * L + 6 * L, -6 * a ^ 2 * L - 6 * a * b * L + 12 * a * L - 6 * b ^ 2 * L + 6 * b * L, 6 * a ^ 2 * L + 6 * a * b * L + 6 * b ^ 2 * L], ![-3 * a * d + 3 * b * d + 3 * d, 0, 3 * a * d - 3 * b * d + 3 * d, -3 * a * d + 6 * b * L - 3 * b * d + 3 * d, -6 * a * L + 6 * a * d - 6 * b * L + 6 * b * d + 6 * L - 6 * d, 6 * a * L - 3 * a * d - 3 * b * d + 3 * d, -6 * a ^ 2 * L - 6 * a * b * L + 6 * a * L - 6 * b ^ 2 * L + 12 * b * L, 6 * a ^ 2 * L + 6 * a * b * L - 12 * a * L + 6 * b ^ 2 * L - 6 * b * L + 6 * L, 0, 0, 6 * a ^ 2 * L + 6 * a * b * L - 6 * a * L + 6 * b ^ 2 * L - 12 * b * L + 6 * L, -6 * a ^ 2 * L - 6 * a * b * L + 12 * a * L - 6 * b ^ 2 * L + 6 * b * L], ![3 * a * d + 6 * b * d, -3 * a * d - 6 * b * d + 6 * d, 0, 3 * a * d + 6 * b * L, -6 * a * L + 3 * a * d - 6 * b * L + 6 * L, 6 * a * L - 6 * a * d, 6 * a ^ 2 * L + 6 * a * b * L + 6 * b ^ 2 * L, -6 * a ^ 2 * L - 6 * a * b * L + 6 * a * L - 6 * b ^ 2 * L + 12 * b * L, -6 * a ^ 2 * L - 6 * a * b * L - 6 * b ^ 2 * L + 6 * L, 6 * a ^ 2 * L + 6 * a * b * L - 6 * a * L + 6 * b ^ 2 * L - 12 * b * L + 6 * L, 0, 0], ![0, 0, 0, 6 * b * L + 6 * b * d, -6 * a * L - 6 * a * d - 6 * b * L - 6 * b * d + 6 * L + 6 * d, 6 * a * L + 6 * a * d, 12 * a * b * L + 6 * b ^ 2 * L, -12 * a * b * L - 6 * b ^ 2 * L + 12 * b * L, 6 * a ^ 2 * L - 12 * a * L - 6 * b ^ 2 * L + 6 * L, -6 * a ^ 2 * L + 6 * b ^ 2 * L - 12 * b * L + 6 * L, -6 * a ^ 2 * L - 12 * a * b * L + 12 * a * L, 6 * a ^ 2 * L + 12 * a * b * L], ![6 * b * L, -6 * a * L - 6 * b * L + 6 * L + 3 * d, 6 * a * L, 0, 3 * d, 0, 0, 6 * b * L, -6 * a * L + 6 * L, -6 * b * L + 6 * L, 6 * a * L, 0], ![6 * b * L, -6 * a * L - 6 * b * L + 6 * L, 6 * a * L + 3 * d, 0, 0, 3 * d, 6 * b * L, 0, 0, -6 * a * L - 6 * b * L + 6 * L, -6 * b * L + 6 * L, 6 * a * L + 6 * b * L], ![6 * b * L + 3 * d, -6 * a * L - 6 * b * L + 6 * L, 6 * a * L, 3 * d, 0, 0, 6 * a * L + 6 * b * L, -6 * a * L + 6 * L, -6 * a * L - 6 * b * L + 6 * L, 0, 0, 6 * a * L], ![6 * b * L - 6 * b * d, -6 * a * L - 6 * b * L + 3 * b * d + 6 * L, 6 * a * L + 3 * b * d, 0, -6 * a * d - 3 * b * d + 6 * d, 6 * a * d + 3 * b * d, 0, 0, 6 * a ^ 2 * L + 6 * a * b * L - 12 * a * L + 6 * b ^ 2 * L - 6 * b * L + 6 * L, -6 * a ^ 2 * L - 6 * a * b * L - 6 * b ^ 2 * L + 6 * L, -6 * a ^ 2 * L - 6 * a * b * L + 12 * a * L - 6 * b ^ 2 * L + 6 * b * L, 6 * a ^ 2 * L + 6 * a * b * L + 6 * b ^ 2 * L], ![-3 * a * d + 6 * b * L - 3 * b * d + 3 * d, -6 * a * L + 6 * a * d - 6 * b * L + 6 * b * d + 6 * L - 6 * d, 6 * a * L - 3 * a * d - 3 * b * d + 3 * d, -3 * a * d + 3 * b * d + 3 * d, 0, 3 * a * d - 3 * b * d + 3 * d, -6 * a ^ 2 * L - 6 * a * b * L + 6 * a * L - 6 * b ^ 2 * L + 12 * b * L, 6 * a ^ 2 * L + 6 * a * b * L - 12 * a * L + 6 * b ^ 2 * L - 6 * b * L + 6 * L, 0, 0, 6 * a ^ 2 * L + 6 * a * b * L - 6 * a * L + 6 * b ^ 2 * L - 12 * b * L + 6 * L, -6 * a ^ 2 * L - 6 * a * b * L + 12 * a * L - 6 * b ^ 2 * L + 6 * b * L], ![3 * a * d + 6 * b * L, -6 * a * L + 3 * a * d - 6 * b * L + 6 * L, 6 * a * L - 6 * a * d, 3 * a * d + 6 * b * d, -3 * a * d - 6 * b * d + 6 * d, 0, 6 * a ^ 2 * L + 6 * a * b * L + 6 * b ^ 2 * L, -6 * a ^ 2 * L - 6 * a * b * L + 6 * a * L - 6 * b ^ 2 * L + 12 * b * L, -6 * a ^ 2 * L - 6 * a * b * L - 6 * b ^ 2 * L + 6 * L, 6 * a ^ 2 * L + 6 * a * b * L - 6 * a * L + 6 * b ^ 2 * L - 12 * b * L + 6 * L, 0, 0], ![6 * b * L + 6 * b * d, -6 * a * L - 6 * a * d - 6 * b * L - 6 * b * d + 6 * L + 6 * d, 6 * a * L + 6 * a * d, 0, 0, 0, 12 * a * b * L + 6 * b ^ 2 * L, -12 * a * b * L - 6 * b ^ 2 * L + 12 * b * L, 6 * a ^ 2 * L - 12 * a * L - 6 * b ^ 2 * L + 6 * L, -6 * a ^ 2 * L + 6 * b ^ 2 * L - 12 * b * L + 6 * L, -6 * a ^ 2 * L - 12 * a * b * L + 12 * a * L, 6 * a ^ 2 * L + 12 * a * b * L]]
    ![(0, 3, 1, 6, 2), (1, 4, 2, 8, 0), (0, 5, 2, 11, 0), (7, 10, 8, 6, 5), (8, 11, 9, 8, 3), (7, 12, 9, 11, 3), (0, 3, 7, 0, 2), (1, 3, 8, 0, 1), (1, 4, 8, 1, 0), (2, 4, 9, 1, 2), (2, 5, 9, 2, 1), (0, 5, 7, 2, 0)] ?_ ?_ (by decide) (by decide) (by decide) (by decide)
  · unfold cellX xPts; congr 1
    simp only [Matrix.range_cons, Matrix.range_empty, Set.union_empty, Set.singleton_union]
  · intro i j
    fin_cases i <;> fin_cases j
    · show inner ℝ (!₂[b - d, b - d, b + 2 * d] : Space) (!₂[L, L, L] : Space) + (0) = 3 * b * L ∧ (0:ℝ) = 0
      exact ⟨by rw [x_inner]; ring, rfl⟩
    · show inner ℝ (!₂[-a - b + 2 * d + 1, -a - b - d + 1, -a - b - d + 1] : Space) (!₂[L, L, L] : Space) + (3 * d) = -3 * a * L - 3 * b * L + 3 * L + 3 * d ∧ (0:ℝ) < 3 * d
      exact ⟨by rw [x_inner]; ring, s0⟩
    · show inner ℝ (!₂[a - d, a + 2 * d, a - d] : Space) (!₂[L, L, L] : Space) + (0) = 3 * a * L ∧ (0:ℝ) = 0
      exact ⟨by rw [x_inner]; ring, rfl⟩
    · show inner ℝ (!₂[-b - d, -b - d, -b + 2 * d] : Space) (!₂[L, L, L] : Space) + (6 * b * L) = 3 * b * L ∧ (0:ℝ) < 6 * b * L
      exact ⟨by rw [x_inner]; ring, s1⟩
    · show inner ℝ (!₂[a + b + 2 * d - 1, a + b - d - 1, a + b - d - 1] : Space) (!₂[L, L, L] : Space) + (-6 * a * L - 6 * b * L + 6 * L + 3 * d) = -3 * a * L - 3 * b * L + 3 * L + 3 * d ∧ (0:ℝ) < -6 * a * L - 6 * b * L + 6 * L + 3 * d
      exact ⟨by rw [x_inner]; ring, s2⟩
    · show inner ℝ (!₂[-a - d, -a + 2 * d, -a - d] : Space) (!₂[L, L, L] : Space) + (6 * a * L) = 3 * a * L ∧ (0:ℝ) < 6 * a * L
      exact ⟨by rw [x_inner]; ring, s3⟩
    · show inner ℝ (!₂[-2 * a * L - 4 * b * L, -2 * a * L + 2 * b * L, 4 * a * L + 2 * b * L] : Space) (!₂[L, L, L] : Space) + (0) = 0 ∧ (0:ℝ) = 0
      exact ⟨by rw [x_inner]; ring, rfl⟩
    · show inner ℝ (!₂[2 * a * L + 4 * b * L - 2 * L, 2 * a * L - 2 * b * L - 2 * L, -4 * a * L - 2 * b * L + 4 * L] : Space) (!₂[L, L, L] : Space) + (6 * b * L) = 6 * b * L ∧ (0:ℝ) < 6 * b * L
      exact ⟨by rw [x_inner]; ring, s1⟩
    · show inner ℝ (!₂[-2 * a * L + 2 * b * L + 2 * L, 4 * a * L + 2 * b * L - 4 * L, -2 * a * L - 4 * b * L + 2 * L] : Space) (!₂[L, L, L] : Space) + (-6 * a * L + 6 * L) = -6 * a * L + 6 * L ∧ (0:ℝ) < -6 * a * L + 6 * L
      exact ⟨by rw [x_inner]; ring, s4⟩
    · show inner ℝ (!₂[2 * a * L - 2 * b * L + 2 * L, -4 * a * L - 2 * b * L + 2 * L, 2 * a * L + 4 * b * L - 4 * L] : Space) (!₂[L, L, L] : Space) + (-6 * b * L + 6 * L) = -6 * b * L + 6 * L ∧ (0:ℝ) < -6 * b * L + 6 * L
      exact ⟨by rw [x_inner]; ring, s5⟩
    · show inner ℝ (!₂[4 * a * L + 2 * b * L - 2 * L, -2 * a * L - 4 * b * L + 4 * L, -2 * a * L + 2 * b * L - 2 * L] : Space) (!₂[L, L, L] : Space) + (6 * a * L) = 6 * a * L ∧ (0:ℝ) < 6 * a * L
      exact ⟨by rw [x_inner]; ring, s3⟩
    · show inner ℝ (!₂[-4 * a * L - 2 * b * L, 2 * a * L + 4 * b * L, 2 * a * L - 2 * b * L] : Space) (!₂[L, L, L] : Space) + (0) = 0 ∧ (0:ℝ) = 0
      exact ⟨by rw [x_inner]; ring, rfl⟩
    · show inner ℝ (!₂[b - d, b - d, b + 2 * d] : Space) (!₂[L + 1, L - 1, L] : Space) + (0) = 3 * b * L ∧ (0:ℝ) = 0
      exact ⟨by rw [x_inner]; ring, rfl⟩
    · show inner ℝ (!₂[-a - b + 2 * d + 1, -a - b - d + 1, -a - b - d + 1] : Space) (!₂[L + 1, L - 1, L] : Space) + (0) = -3 * a * L - 3 * b * L + 3 * L + 3 * d ∧ (0:ℝ) = 0
      exact ⟨by rw [x_inner]; ring, rfl⟩
    · show inner ℝ (!₂[a - d, a + 2 * d, a - d] : Space) (!₂[L + 1, L - 1, L] : Space) + (3 * d) = 3 * a * L ∧ (0:ℝ) < 3 * d
      exact ⟨by rw [x_inner]; ring, s0⟩
    · show inner ℝ (!₂[-b - d, -b - d, -b + 2 * d] : Space) (!₂[L + 1, L - 1, L] : Space) + (6 * b * L) = 3 * b * L ∧ (0:ℝ) < 6 * b * L
      exact ⟨by rw [x_inner]; ring, s1⟩
    · show inner ℝ (!₂[a + b + 2 * d - 1, a + b - d - 1, a + b - d - 1] : Space) (!₂[L + 1, L - 1, L] : Space) + (-6 * a * L - 6 * b * L + 6 * L) = -3 * a * L - 3 * b * L + 3 * L + 3 * d ∧ (0:ℝ) < -6 * a * L - 6 * b * L + 6 * L
      exact ⟨by rw [x_inner]; ring, s6⟩
    · show inner ℝ (!₂[-a - d, -a + 2 * d, -a - d] : Space) (!₂[L + 1, L - 1, L] : Space) + (6 * a * L + 3 * d) = 3 * a * L ∧ (0:ℝ) < 6 * a * L + 3 * d
      exact ⟨by rw [x_inner]; ring, s7⟩
    · show inner ℝ (!₂[-2 * a * L - 4 * b * L, -2 * a * L + 2 * b * L, 4 * a * L + 2 * b * L] : Space) (!₂[L + 1, L - 1, L] : Space) + (6 * b * L) = 0 ∧ (0:ℝ) < 6 * b * L
      exact ⟨by rw [x_inner]; ring, s1⟩
    · show inner ℝ (!₂[2 * a * L + 4 * b * L - 2 * L, 2 * a * L - 2 * b * L - 2 * L, -4 * a * L - 2 * b * L + 4 * L] : Space) (!₂[L + 1, L - 1, L] : Space) + (0) = 6 * b * L ∧ (0:ℝ) = 0
      exact ⟨by rw [x_inner]; ring, rfl⟩
    · show inner ℝ (!₂[-2 * a * L + 2 * b * L + 2 * L, 4 * a * L + 2 * b * L - 4 * L, -2 * a * L - 4 * b * L + 2 * L] : Space) (!₂[L + 1, L - 1, L] : Space) + (0) = -6 * a * L + 6 * L ∧ (0:ℝ) = 0
      exact ⟨by rw [x_inner]; ring, rfl⟩
    · show inner ℝ (!₂[2 * a * L - 2 * b * L + 2 * L, -4 * a * L - 2 * b * L + 2 * L, 2 * a * L + 4 * b * L - 4 * L] : Space) (!₂[L + 1, L - 1, L] : Space) + (-6 * a * L - 6 * b * L + 6 * L) = -6 * b * L + 6 * L ∧ (0:ℝ) < -6 * a * L - 6 * b * L + 6 * L
      exact ⟨by rw [x_inner]; ring, s6⟩
    · show inner ℝ (!₂[4 * a * L + 2 * b * L - 2 * L, -2 * a * L - 4 * b * L + 4 * L, -2 * a * L + 2 * b * L - 2 * L] : Space) (!₂[L + 1, L - 1, L] : Space) + (-6 * b * L + 6 * L) = 6 * a * L ∧ (0:ℝ) < -6 * b * L + 6 * L
      exact ⟨by rw [x_inner]; ring, s5⟩
    · show inner ℝ (!₂[-4 * a * L - 2 * b * L, 2 * a * L + 4 * b * L, 2 * a * L - 2 * b * L] : Space) (!₂[L + 1, L - 1, L] : Space) + (6 * a * L + 6 * b * L) = 0 ∧ (0:ℝ) < 6 * a * L + 6 * b * L
      exact ⟨by rw [x_inner]; ring, s8⟩
    · show inner ℝ (!₂[b - d, b - d, b + 2 * d] : Space) (!₂[L + 1, L, L - 1] : Space) + (3 * d) = 3 * b * L ∧ (0:ℝ) < 3 * d
      exact ⟨by rw [x_inner]; ring, s0⟩
    · show inner ℝ (!₂[-a - b + 2 * d + 1, -a - b - d + 1, -a - b - d + 1] : Space) (!₂[L + 1, L, L - 1] : Space) + (0) = -3 * a * L - 3 * b * L + 3 * L + 3 * d ∧ (0:ℝ) = 0
      exact ⟨by rw [x_inner]; ring, rfl⟩
    · show inner ℝ (!₂[a - d, a + 2 * d, a - d] : Space) (!₂[L + 1, L, L - 1] : Space) + (0) = 3 * a * L ∧ (0:ℝ) = 0
      exact ⟨by rw [x_inner]; ring, rfl⟩
    · show inner ℝ (!₂[-b - d, -b - d, -b + 2 * d] : Space) (!₂[L + 1, L, L - 1] : Space) + (6 * b * L + 3 * d) = 3 * b * L ∧ (0:ℝ) < 6 * b * L + 3 * d
      exact ⟨by rw [x_inner]; ring, s9⟩
    · show inner ℝ (!₂[a + b + 2 * d - 1, a + b - d - 1, a + b - d - 1] : Space) (!₂[L + 1, L, L - 1] : Space) + (-6 * a * L - 6 * b * L + 6 * L) = -3 * a * L - 3 * b * L + 3 * L + 3 * d ∧ (0:ℝ) < -6 * a * L - 6 * b * L + 6 * L
      exact ⟨by rw [x_inner]; ring, s6⟩
    · show inner ℝ (!₂[-a - d, -a + 2 * d, -a - d] : Space) (!₂[L + 1, L, L - 1] : Space) + (6 * a * L) = 3 * a * L ∧ (0:ℝ) < 6 * a * L
      exact ⟨by rw [x_inner]; ring, s3⟩
    · show inner ℝ (!₂[-2 * a * L - 4 * b * L, -2 * a * L + 2 * b * L, 4 * a * L + 2 * b * L] : Space) (!₂[L + 1, L, L - 1] : Space) + (6 * a * L + 6 * b * L) = 0 ∧ (0:ℝ) < 6 * a * L + 6 * b * L
      exact ⟨by rw [x_inner]; ring, s8⟩
    · show inner ℝ (!₂[2 * a * L + 4 * b * L - 2 * L, 2 * a * L - 2 * b * L - 2 * L, -4 * a * L - 2 * b * L + 4 * L] : Space) (!₂[L + 1, L, L - 1] : Space) + (-6 * a * L + 6 * L) = 6 * b * L ∧ (0:ℝ) < -6 * a * L + 6 * L
      exact ⟨by rw [x_inner]; ring, s4⟩
    · show inner ℝ (!₂[-2 * a * L + 2 * b * L + 2 * L, 4 * a * L + 2 * b * L - 4 * L, -2 * a * L - 4 * b * L + 2 * L] : Space) (!₂[L + 1, L, L - 1] : Space) + (-6 * a * L - 6 * b * L + 6 * L) = -6 * a * L + 6 * L ∧ (0:ℝ) < -6 * a * L - 6 * b * L + 6 * L
      exact ⟨by rw [x_inner]; ring, s6⟩
    · show inner ℝ (!₂[2 * a * L - 2 * b * L + 2 * L, -4 * a * L - 2 * b * L + 2 * L, 2 * a * L + 4 * b * L - 4 * L] : Space) (!₂[L + 1, L, L - 1] : Space) + (0) = -6 * b * L + 6 * L ∧ (0:ℝ) = 0
      exact ⟨by rw [x_inner]; ring, rfl⟩
    · show inner ℝ (!₂[4 * a * L + 2 * b * L - 2 * L, -2 * a * L - 4 * b * L + 4 * L, -2 * a * L + 2 * b * L - 2 * L] : Space) (!₂[L + 1, L, L - 1] : Space) + (0) = 6 * a * L ∧ (0:ℝ) = 0
      exact ⟨by rw [x_inner]; ring, rfl⟩
    · show inner ℝ (!₂[-4 * a * L - 2 * b * L, 2 * a * L + 4 * b * L, 2 * a * L - 2 * b * L] : Space) (!₂[L + 1, L, L - 1] : Space) + (6 * a * L) = 0 ∧ (0:ℝ) < 6 * a * L
      exact ⟨by rw [x_inner]; ring, s3⟩
    · show inner ℝ (!₂[b - d, b - d, b + 2 * d] : Space) (!₂[a + L - d, -a - b + L - d, b + L - d] : Space) + (0) = 3 * b * L ∧ (0:ℝ) = 0
      exact ⟨by rw [x_inner]; ring, rfl⟩
    · show inner ℝ (!₂[-a - b + 2 * d + 1, -a - b - d + 1, -a - b - d + 1] : Space) (!₂[a + L - d, -a - b + L - d, b + L - d] : Space) + (-6 * a * d - 3 * b * d + 6 * d) = -3 * a * L - 3 * b * L + 3 * L + 3 * d ∧ (0:ℝ) < -6 * a * d - 3 * b * d + 6 * d
      exact ⟨by rw [x_inner]; ring, s10⟩
    · show inner ℝ (!₂[a - d, a + 2 * d, a - d] : Space) (!₂[a + L - d, -a - b + L - d, b + L - d] : Space) + (6 * a * d + 3 * b * d) = 3 * a * L ∧ (0:ℝ) < 6 * a * d + 3 * b * d
      exact ⟨by rw [x_inner]; ring, s11⟩
    · show inner ℝ (!₂[-b - d, -b - d, -b + 2 * d] : Space) (!₂[a + L - d, -a - b + L - d, b + L - d] : Space) + (6 * b * L - 6 * b * d) = 3 * b * L ∧ (0:ℝ) < 6 * b * L - 6 * b * d
      exact ⟨by rw [x_inner]; ring, s12⟩
    · show inner ℝ (!₂[a + b + 2 * d - 1, a + b - d - 1, a + b - d - 1] : Space) (!₂[a + L - d, -a - b + L - d, b + L - d] : Space) + (-6 * a * L - 6 * b * L + 3 * b * d + 6 * L) = -3 * a * L - 3 * b * L + 3 * L + 3 * d ∧ (0:ℝ) < -6 * a * L - 6 * b * L + 3 * b * d + 6 * L
      exact ⟨by rw [x_inner]; ring, s13⟩
    · show inner ℝ (!₂[-a - d, -a + 2 * d, -a - d] : Space) (!₂[a + L - d, -a - b + L - d, b + L - d] : Space) + (6 * a * L + 3 * b * d) = 3 * a * L ∧ (0:ℝ) < 6 * a * L + 3 * b * d
      exact ⟨by rw [x_inner]; ring, s14⟩
    · show inner ℝ (!₂[-2 * a * L - 4 * b * L, -2 * a * L + 2 * b * L, 4 * a * L + 2 * b * L] : Space) (!₂[a + L - d, -a - b + L - d, b + L - d] : Space) + (0) = 0 ∧ (0:ℝ) = 0
      exact ⟨by rw [x_inner]; ring, rfl⟩
    · show inner ℝ (!₂[2 * a * L + 4 * b * L - 2 * L, 2 * a * L - 2 * b * L - 2 * L, -4 * a * L - 2 * b * L + 4 * L] : Space) (!₂[a + L - d, -a - b + L - d, b + L - d] : Space) + (0) = 6 * b * L ∧ (0:ℝ) = 0
      exact ⟨by rw [x_inner]; ring, rfl⟩
    · show inner ℝ (!₂[-2 * a * L + 2 * b * L + 2 * L, 4 * a * L + 2 * b * L - 4 * L, -2 * a * L - 4 * b * L + 2 * L] : Space) (!₂[a + L - d, -a - b + L - d, b + L - d] : Space) + (6 * a ^ 2 * L + 6 * a * b * L - 12 * a * L + 6 * b ^ 2 * L - 6 * b * L + 6 * L) = -6 * a * L + 6 * L ∧ (0:ℝ) < 6 * a ^ 2 * L + 6 * a * b * L - 12 * a * L + 6 * b ^ 2 * L - 6 * b * L + 6 * L
      exact ⟨by rw [x_inner]; ring, s15⟩
    · show inner ℝ (!₂[2 * a * L - 2 * b * L + 2 * L, -4 * a * L - 2 * b * L + 2 * L, 2 * a * L + 4 * b * L - 4 * L] : Space) (!₂[a + L - d, -a - b + L - d, b + L - d] : Space) + (-6 * a ^ 2 * L - 6 * a * b * L - 6 * b ^ 2 * L + 6 * L) = -6 * b * L + 6 * L ∧ (0:ℝ) < -6 * a ^ 2 * L - 6 * a * b * L - 6 * b ^ 2 * L + 6 * L
      exact ⟨by rw [x_inner]; ring, s16⟩
    · show inner ℝ (!₂[4 * a * L + 2 * b * L - 2 * L, -2 * a * L - 4 * b * L + 4 * L, -2 * a * L + 2 * b * L - 2 * L] : Space) (!₂[a + L - d, -a - b + L - d, b + L - d] : Space) + (-6 * a ^ 2 * L - 6 * a * b * L + 12 * a * L - 6 * b ^ 2 * L + 6 * b * L) = 6 * a * L ∧ (0:ℝ) < -6 * a ^ 2 * L - 6 * a * b * L + 12 * a * L - 6 * b ^ 2 * L + 6 * b * L
      exact ⟨by rw [x_inner]; ring, s17⟩
    · show inner ℝ (!₂[-4 * a * L - 2 * b * L, 2 * a * L + 4 * b * L, 2 * a * L - 2 * b * L] : Space) (!₂[a + L - d, -a - b + L - d, b + L - d] : Space) + (6 * a ^ 2 * L + 6 * a * b * L + 6 * b ^ 2 * L) = 0 ∧ (0:ℝ) < 6 * a ^ 2 * L + 6 * a * b * L + 6 * b ^ 2 * L
      exact ⟨by rw [x_inner]; ring, s18⟩
    · show inner ℝ (!₂[b - d, b - d, b + 2 * d] : Space) (!₂[-a - b + L - d + 2, b + L - d - 1, a + L - d - 1] : Space) + (-3 * a * d + 3 * b * d + 3 * d) = 3 * b * L ∧ (0:ℝ) < -3 * a * d + 3 * b * d + 3 * d
      exact ⟨by rw [x_inner]; ring, s19⟩
    · show inner ℝ (!₂[-a - b + 2 * d + 1, -a - b - d + 1, -a - b - d + 1] : Space) (!₂[-a - b + L - d + 2, b + L - d - 1, a + L - d - 1] : Space) + (0) = -3 * a * L - 3 * b * L + 3 * L + 3 * d ∧ (0:ℝ) = 0
      exact ⟨by rw [x_inner]; ring, rfl⟩
    · show inner ℝ (!₂[a - d, a + 2 * d, a - d] : Space) (!₂[-a - b + L - d + 2, b + L - d - 1, a + L - d - 1] : Space) + (3 * a * d - 3 * b * d + 3 * d) = 3 * a * L ∧ (0:ℝ) < 3 * a * d - 3 * b * d + 3 * d
      exact ⟨by rw [x_inner]; ring, s20⟩
    · show inner ℝ (!₂[-b - d, -b - d, -b + 2 * d] : Space) (!₂[-a - b + L - d + 2, b + L - d - 1, a + L - d - 1] : Space) + (-3 * a * d + 6 * b * L - 3 * b * d + 3 * d) = 3 * b * L ∧ (0:ℝ) < -3 * a * d + 6 * b * L - 3 * b * d + 3 * d
      exact ⟨by rw [x_inner]; ring, s21⟩
    · show inner ℝ (!₂[a + b + 2 * d - 1, a + b - d - 1, a + b - d - 1] : Space) (!₂[-a - b + L - d + 2, b + L - d - 1, a + L - d - 1] : Space) + (-6 * a * L + 6 * a * d - 6 * b * L + 6 * b * d + 6 * L - 6 * d) = -3 * a * L - 3 * b * L + 3 * L + 3 * d ∧ (0:ℝ) < -6 * a * L + 6 * a * d - 6 * b * L + 6 * b * d + 6 * L - 6 * d
      exact ⟨by rw [x_inner]; ring, s22⟩
    · show inner ℝ (!₂[-a - d, -a + 2 * d, -a - d] : Space) (!₂[-a - b + L - d + 2, b + L - d - 1, a + L - d - 1] : Space) + (6 * a * L - 3 * a * d - 3 * b * d + 3 * d) = 3 * a * L ∧ (0:ℝ) < 6 * a * L - 3 * a * d - 3 * b * d + 3 * d
      exact ⟨by rw [x_inner]; ring, s23⟩
    · show inner ℝ (!₂[-2 * a * L - 4 * b * L, -2 * a * L + 2 * b * L, 4 * a * L + 2 * b * L] : Space) (!₂[-a - b + L - d + 2, b + L - d - 1, a + L - d - 1] : Space) + (-6 * a ^ 2 * L - 6 * a * b * L + 6 * a * L - 6 * b ^ 2 * L + 12 * b * L) = 0 ∧ (0:ℝ) < -6 * a ^ 2 * L - 6 * a * b * L + 6 * a * L - 6 * b ^ 2 * L + 12 * b * L
      exact ⟨by rw [x_inner]; ring, s24⟩
    · show inner ℝ (!₂[2 * a * L + 4 * b * L - 2 * L, 2 * a * L - 2 * b * L - 2 * L, -4 * a * L - 2 * b * L + 4 * L] : Space) (!₂[-a - b + L - d + 2, b + L - d - 1, a + L - d - 1] : Space) + (6 * a ^ 2 * L + 6 * a * b * L - 12 * a * L + 6 * b ^ 2 * L - 6 * b * L + 6 * L) = 6 * b * L ∧ (0:ℝ) < 6 * a ^ 2 * L + 6 * a * b * L - 12 * a * L + 6 * b ^ 2 * L - 6 * b * L + 6 * L
      exact ⟨by rw [x_inner]; ring, s15⟩
    · show inner ℝ (!₂[-2 * a * L + 2 * b * L + 2 * L, 4 * a * L + 2 * b * L - 4 * L, -2 * a * L - 4 * b * L + 2 * L] : Space) (!₂[-a - b + L - d + 2, b + L - d - 1, a + L - d - 1] : Space) + (0) = -6 * a * L + 6 * L ∧ (0:ℝ) = 0
      exact ⟨by rw [x_inner]; ring, rfl⟩
    · show inner ℝ (!₂[2 * a * L - 2 * b * L + 2 * L, -4 * a * L - 2 * b * L + 2 * L, 2 * a * L + 4 * b * L - 4 * L] : Space) (!₂[-a - b + L - d + 2, b + L - d - 1, a + L - d - 1] : Space) + (0) = -6 * b * L + 6 * L ∧ (0:ℝ) = 0
      exact ⟨by rw [x_inner]; ring, rfl⟩
    · show inner ℝ (!₂[4 * a * L + 2 * b * L - 2 * L, -2 * a * L - 4 * b * L + 4 * L, -2 * a * L + 2 * b * L - 2 * L] : Space) (!₂[-a - b + L - d + 2, b + L - d - 1, a + L - d - 1] : Space) + (6 * a ^ 2 * L + 6 * a * b * L - 6 * a * L + 6 * b ^ 2 * L - 12 * b * L + 6 * L) = 6 * a * L ∧ (0:ℝ) < 6 * a ^ 2 * L + 6 * a * b * L - 6 * a * L + 6 * b ^ 2 * L - 12 * b * L + 6 * L
      exact ⟨by rw [x_inner]; ring, s25⟩
    · show inner ℝ (!₂[-4 * a * L - 2 * b * L, 2 * a * L + 4 * b * L, 2 * a * L - 2 * b * L] : Space) (!₂[-a - b + L - d + 2, b + L - d - 1, a + L - d - 1] : Space) + (-6 * a ^ 2 * L - 6 * a * b * L + 12 * a * L - 6 * b ^ 2 * L + 6 * b * L) = 0 ∧ (0:ℝ) < -6 * a ^ 2 * L - 6 * a * b * L + 12 * a * L - 6 * b ^ 2 * L + 6 * b * L
      exact ⟨by rw [x_inner]; ring, s17⟩
    · show inner ℝ (!₂[b - d, b - d, b + 2 * d] : Space) (!₂[b + L - d, a + L - d, -a - b + L - d] : Space) + (3 * a * d + 6 * b * d) = 3 * b * L ∧ (0:ℝ) < 3 * a * d + 6 * b * d
      exact ⟨by rw [x_inner]; ring, s26⟩
    · show inner ℝ (!₂[-a - b + 2 * d + 1, -a - b - d + 1, -a - b - d + 1] : Space) (!₂[b + L - d, a + L - d, -a - b + L - d] : Space) + (-3 * a * d - 6 * b * d + 6 * d) = -3 * a * L - 3 * b * L + 3 * L + 3 * d ∧ (0:ℝ) < -3 * a * d - 6 * b * d + 6 * d
      exact ⟨by rw [x_inner]; ring, s27⟩
    · show inner ℝ (!₂[a - d, a + 2 * d, a - d] : Space) (!₂[b + L - d, a + L - d, -a - b + L - d] : Space) + (0) = 3 * a * L ∧ (0:ℝ) = 0
      exact ⟨by rw [x_inner]; ring, rfl⟩
    · show inner ℝ (!₂[-b - d, -b - d, -b + 2 * d] : Space) (!₂[b + L - d, a + L - d, -a - b + L - d] : Space) + (3 * a * d + 6 * b * L) = 3 * b * L ∧ (0:ℝ) < 3 * a * d + 6 * b * L
      exact ⟨by rw [x_inner]; ring, s28⟩
    · show inner ℝ (!₂[a + b + 2 * d - 1, a + b - d - 1, a + b - d - 1] : Space) (!₂[b + L - d, a + L - d, -a - b + L - d] : Space) + (-6 * a * L + 3 * a * d - 6 * b * L + 6 * L) = -3 * a * L - 3 * b * L + 3 * L + 3 * d ∧ (0:ℝ) < -6 * a * L + 3 * a * d - 6 * b * L + 6 * L
      exact ⟨by rw [x_inner]; ring, s29⟩
    · show inner ℝ (!₂[-a - d, -a + 2 * d, -a - d] : Space) (!₂[b + L - d, a + L - d, -a - b + L - d] : Space) + (6 * a * L - 6 * a * d) = 3 * a * L ∧ (0:ℝ) < 6 * a * L - 6 * a * d
      exact ⟨by rw [x_inner]; ring, s30⟩
    · show inner ℝ (!₂[-2 * a * L - 4 * b * L, -2 * a * L + 2 * b * L, 4 * a * L + 2 * b * L] : Space) (!₂[b + L - d, a + L - d, -a - b + L - d] : Space) + (6 * a ^ 2 * L + 6 * a * b * L + 6 * b ^ 2 * L) = 0 ∧ (0:ℝ) < 6 * a ^ 2 * L + 6 * a * b * L + 6 * b ^ 2 * L
      exact ⟨by rw [x_inner]; ring, s18⟩
    · show inner ℝ (!₂[2 * a * L + 4 * b * L - 2 * L, 2 * a * L - 2 * b * L - 2 * L, -4 * a * L - 2 * b * L + 4 * L] : Space) (!₂[b + L - d, a + L - d, -a - b + L - d] : Space) + (-6 * a ^ 2 * L - 6 * a * b * L + 6 * a * L - 6 * b ^ 2 * L + 12 * b * L) = 6 * b * L ∧ (0:ℝ) < -6 * a ^ 2 * L - 6 * a * b * L + 6 * a * L - 6 * b ^ 2 * L + 12 * b * L
      exact ⟨by rw [x_inner]; ring, s24⟩
    · show inner ℝ (!₂[-2 * a * L + 2 * b * L + 2 * L, 4 * a * L + 2 * b * L - 4 * L, -2 * a * L - 4 * b * L + 2 * L] : Space) (!₂[b + L - d, a + L - d, -a - b + L - d] : Space) + (-6 * a ^ 2 * L - 6 * a * b * L - 6 * b ^ 2 * L + 6 * L) = -6 * a * L + 6 * L ∧ (0:ℝ) < -6 * a ^ 2 * L - 6 * a * b * L - 6 * b ^ 2 * L + 6 * L
      exact ⟨by rw [x_inner]; ring, s16⟩
    · show inner ℝ (!₂[2 * a * L - 2 * b * L + 2 * L, -4 * a * L - 2 * b * L + 2 * L, 2 * a * L + 4 * b * L - 4 * L] : Space) (!₂[b + L - d, a + L - d, -a - b + L - d] : Space) + (6 * a ^ 2 * L + 6 * a * b * L - 6 * a * L + 6 * b ^ 2 * L - 12 * b * L + 6 * L) = -6 * b * L + 6 * L ∧ (0:ℝ) < 6 * a ^ 2 * L + 6 * a * b * L - 6 * a * L + 6 * b ^ 2 * L - 12 * b * L + 6 * L
      exact ⟨by rw [x_inner]; ring, s25⟩
    · show inner ℝ (!₂[4 * a * L + 2 * b * L - 2 * L, -2 * a * L - 4 * b * L + 4 * L, -2 * a * L + 2 * b * L - 2 * L] : Space) (!₂[b + L - d, a + L - d, -a - b + L - d] : Space) + (0) = 6 * a * L ∧ (0:ℝ) = 0
      exact ⟨by rw [x_inner]; ring, rfl⟩
    · show inner ℝ (!₂[-4 * a * L - 2 * b * L, 2 * a * L + 4 * b * L, 2 * a * L - 2 * b * L] : Space) (!₂[b + L - d, a + L - d, -a - b + L - d] : Space) + (0) = 0 ∧ (0:ℝ) = 0
      exact ⟨by rw [x_inner]; ring, rfl⟩
    · show inner ℝ (!₂[b - d, b - d, b + 2 * d] : Space) (!₂[a + b + L + d, -a + L + d, -b + L + d] : Space) + (0) = 3 * b * L ∧ (0:ℝ) = 0
      exact ⟨by rw [x_inner]; ring, rfl⟩
    · show inner ℝ (!₂[-a - b + 2 * d + 1, -a - b - d + 1, -a - b - d + 1] : Space) (!₂[a + b + L + d, -a + L + d, -b + L + d] : Space) + (0) = -3 * a * L - 3 * b * L + 3 * L + 3 * d ∧ (0:ℝ) = 0
      exact ⟨by rw [x_inner]; ring, rfl⟩
    · show inner ℝ (!₂[a - d, a + 2 * d, a - d] : Space) (!₂[a + b + L + d, -a + L + d, -b + L + d] : Space) + (0) = 3 * a * L ∧ (0:ℝ) = 0
      exact ⟨by rw [x_inner]; ring, rfl⟩
    · show inner ℝ (!₂[-b - d, -b - d, -b + 2 * d] : Space) (!₂[a + b + L + d, -a + L + d, -b + L + d] : Space) + (6 * b * L + 6 * b * d) = 3 * b * L ∧ (0:ℝ) < 6 * b * L + 6 * b * d
      exact ⟨by rw [x_inner]; ring, s31⟩
    · show inner ℝ (!₂[a + b + 2 * d - 1, a + b - d - 1, a + b - d - 1] : Space) (!₂[a + b + L + d, -a + L + d, -b + L + d] : Space) + (-6 * a * L - 6 * a * d - 6 * b * L - 6 * b * d + 6 * L + 6 * d) = -3 * a * L - 3 * b * L + 3 * L + 3 * d ∧ (0:ℝ) < -6 * a * L - 6 * a * d - 6 * b * L - 6 * b * d + 6 * L + 6 * d
      exact ⟨by rw [x_inner]; ring, s32⟩
    · show inner ℝ (!₂[-a - d, -a + 2 * d, -a - d] : Space) (!₂[a + b + L + d, -a + L + d, -b + L + d] : Space) + (6 * a * L + 6 * a * d) = 3 * a * L ∧ (0:ℝ) < 6 * a * L + 6 * a * d
      exact ⟨by rw [x_inner]; ring, s33⟩
    · show inner ℝ (!₂[-2 * a * L - 4 * b * L, -2 * a * L + 2 * b * L, 4 * a * L + 2 * b * L] : Space) (!₂[a + b + L + d, -a + L + d, -b + L + d] : Space) + (12 * a * b * L + 6 * b ^ 2 * L) = 0 ∧ (0:ℝ) < 12 * a * b * L + 6 * b ^ 2 * L
      exact ⟨by rw [x_inner]; ring, s34⟩
    · show inner ℝ (!₂[2 * a * L + 4 * b * L - 2 * L, 2 * a * L - 2 * b * L - 2 * L, -4 * a * L - 2 * b * L + 4 * L] : Space) (!₂[a + b + L + d, -a + L + d, -b + L + d] : Space) + (-12 * a * b * L - 6 * b ^ 2 * L + 12 * b * L) = 6 * b * L ∧ (0:ℝ) < -12 * a * b * L - 6 * b ^ 2 * L + 12 * b * L
      exact ⟨by rw [x_inner]; ring, s35⟩
    · show inner ℝ (!₂[-2 * a * L + 2 * b * L + 2 * L, 4 * a * L + 2 * b * L - 4 * L, -2 * a * L - 4 * b * L + 2 * L] : Space) (!₂[a + b + L + d, -a + L + d, -b + L + d] : Space) + (6 * a ^ 2 * L - 12 * a * L - 6 * b ^ 2 * L + 6 * L) = -6 * a * L + 6 * L ∧ (0:ℝ) < 6 * a ^ 2 * L - 12 * a * L - 6 * b ^ 2 * L + 6 * L
      exact ⟨by rw [x_inner]; ring, s36⟩
    · show inner ℝ (!₂[2 * a * L - 2 * b * L + 2 * L, -4 * a * L - 2 * b * L + 2 * L, 2 * a * L + 4 * b * L - 4 * L] : Space) (!₂[a + b + L + d, -a + L + d, -b + L + d] : Space) + (-6 * a ^ 2 * L + 6 * b ^ 2 * L - 12 * b * L + 6 * L) = -6 * b * L + 6 * L ∧ (0:ℝ) < -6 * a ^ 2 * L + 6 * b ^ 2 * L - 12 * b * L + 6 * L
      exact ⟨by rw [x_inner]; ring, s37⟩
    · show inner ℝ (!₂[4 * a * L + 2 * b * L - 2 * L, -2 * a * L - 4 * b * L + 4 * L, -2 * a * L + 2 * b * L - 2 * L] : Space) (!₂[a + b + L + d, -a + L + d, -b + L + d] : Space) + (-6 * a ^ 2 * L - 12 * a * b * L + 12 * a * L) = 6 * a * L ∧ (0:ℝ) < -6 * a ^ 2 * L - 12 * a * b * L + 12 * a * L
      exact ⟨by rw [x_inner]; ring, s38⟩
    · show inner ℝ (!₂[-4 * a * L - 2 * b * L, 2 * a * L + 4 * b * L, 2 * a * L - 2 * b * L] : Space) (!₂[a + b + L + d, -a + L + d, -b + L + d] : Space) + (6 * a ^ 2 * L + 12 * a * b * L) = 0 ∧ (0:ℝ) < 6 * a ^ 2 * L + 12 * a * b * L
      exact ⟨by rw [x_inner]; ring, s39⟩
    · show inner ℝ (!₂[b - d, b - d, b + 2 * d] : Space) (!₂[-L, -L, -L] : Space) + (6 * b * L) = 3 * b * L ∧ (0:ℝ) < 6 * b * L
      exact ⟨by rw [x_inner]; ring, s1⟩
    · show inner ℝ (!₂[-a - b + 2 * d + 1, -a - b - d + 1, -a - b - d + 1] : Space) (!₂[-L, -L, -L] : Space) + (-6 * a * L - 6 * b * L + 6 * L + 3 * d) = -3 * a * L - 3 * b * L + 3 * L + 3 * d ∧ (0:ℝ) < -6 * a * L - 6 * b * L + 6 * L + 3 * d
      exact ⟨by rw [x_inner]; ring, s2⟩
    · show inner ℝ (!₂[a - d, a + 2 * d, a - d] : Space) (!₂[-L, -L, -L] : Space) + (6 * a * L) = 3 * a * L ∧ (0:ℝ) < 6 * a * L
      exact ⟨by rw [x_inner]; ring, s3⟩
    · show inner ℝ (!₂[-b - d, -b - d, -b + 2 * d] : Space) (!₂[-L, -L, -L] : Space) + (0) = 3 * b * L ∧ (0:ℝ) = 0
      exact ⟨by rw [x_inner]; ring, rfl⟩
    · show inner ℝ (!₂[a + b + 2 * d - 1, a + b - d - 1, a + b - d - 1] : Space) (!₂[-L, -L, -L] : Space) + (3 * d) = -3 * a * L - 3 * b * L + 3 * L + 3 * d ∧ (0:ℝ) < 3 * d
      exact ⟨by rw [x_inner]; ring, s0⟩
    · show inner ℝ (!₂[-a - d, -a + 2 * d, -a - d] : Space) (!₂[-L, -L, -L] : Space) + (0) = 3 * a * L ∧ (0:ℝ) = 0
      exact ⟨by rw [x_inner]; ring, rfl⟩
    · show inner ℝ (!₂[-2 * a * L - 4 * b * L, -2 * a * L + 2 * b * L, 4 * a * L + 2 * b * L] : Space) (!₂[-L, -L, -L] : Space) + (0) = 0 ∧ (0:ℝ) = 0
      exact ⟨by rw [x_inner]; ring, rfl⟩
    · show inner ℝ (!₂[2 * a * L + 4 * b * L - 2 * L, 2 * a * L - 2 * b * L - 2 * L, -4 * a * L - 2 * b * L + 4 * L] : Space) (!₂[-L, -L, -L] : Space) + (6 * b * L) = 6 * b * L ∧ (0:ℝ) < 6 * b * L
      exact ⟨by rw [x_inner]; ring, s1⟩
    · show inner ℝ (!₂[-2 * a * L + 2 * b * L + 2 * L, 4 * a * L + 2 * b * L - 4 * L, -2 * a * L - 4 * b * L + 2 * L] : Space) (!₂[-L, -L, -L] : Space) + (-6 * a * L + 6 * L) = -6 * a * L + 6 * L ∧ (0:ℝ) < -6 * a * L + 6 * L
      exact ⟨by rw [x_inner]; ring, s4⟩
    · show inner ℝ (!₂[2 * a * L - 2 * b * L + 2 * L, -4 * a * L - 2 * b * L + 2 * L, 2 * a * L + 4 * b * L - 4 * L] : Space) (!₂[-L, -L, -L] : Space) + (-6 * b * L + 6 * L) = -6 * b * L + 6 * L ∧ (0:ℝ) < -6 * b * L + 6 * L
      exact ⟨by rw [x_inner]; ring, s5⟩
    · show inner ℝ (!₂[4 * a * L + 2 * b * L - 2 * L, -2 * a * L - 4 * b * L + 4 * L, -2 * a * L + 2 * b * L - 2 * L] : Space) (!₂[-L, -L, -L] : Space) + (6 * a * L) = 6 * a * L ∧ (0:ℝ) < 6 * a * L
      exact ⟨by rw [x_inner]; ring, s3⟩
    · show inner ℝ (!₂[-4 * a * L - 2 * b * L, 2 * a * L + 4 * b * L, 2 * a * L - 2 * b * L] : Space) (!₂[-L, -L, -L] : Space) + (0) = 0 ∧ (0:ℝ) = 0
      exact ⟨by rw [x_inner]; ring, rfl⟩
    · show inner ℝ (!₂[b - d, b - d, b + 2 * d] : Space) (!₂[-L + 1, -L - 1, -L] : Space) + (6 * b * L) = 3 * b * L ∧ (0:ℝ) < 6 * b * L
      exact ⟨by rw [x_inner]; ring, s1⟩
    · show inner ℝ (!₂[-a - b + 2 * d + 1, -a - b - d + 1, -a - b - d + 1] : Space) (!₂[-L + 1, -L - 1, -L] : Space) + (-6 * a * L - 6 * b * L + 6 * L) = -3 * a * L - 3 * b * L + 3 * L + 3 * d ∧ (0:ℝ) < -6 * a * L - 6 * b * L + 6 * L
      exact ⟨by rw [x_inner]; ring, s6⟩
    · show inner ℝ (!₂[a - d, a + 2 * d, a - d] : Space) (!₂[-L + 1, -L - 1, -L] : Space) + (6 * a * L + 3 * d) = 3 * a * L ∧ (0:ℝ) < 6 * a * L + 3 * d
      exact ⟨by rw [x_inner]; ring, s7⟩
    · show inner ℝ (!₂[-b - d, -b - d, -b + 2 * d] : Space) (!₂[-L + 1, -L - 1, -L] : Space) + (0) = 3 * b * L ∧ (0:ℝ) = 0
      exact ⟨by rw [x_inner]; ring, rfl⟩
    · show inner ℝ (!₂[a + b + 2 * d - 1, a + b - d - 1, a + b - d - 1] : Space) (!₂[-L + 1, -L - 1, -L] : Space) + (0) = -3 * a * L - 3 * b * L + 3 * L + 3 * d ∧ (0:ℝ) = 0
      exact ⟨by rw [x_inner]; ring, rfl⟩
    · show inner ℝ (!₂[-a - d, -a + 2 * d, -a - d] : Space) (!₂[-L + 1, -L - 1, -L] : Space) + (3 * d) = 3 * a * L ∧ (0:ℝ) < 3 * d
      exact ⟨by rw [x_inner]; ring, s0⟩
    · show inner ℝ (!₂[-2 * a * L - 4 * b * L, -2 * a * L + 2 * b * L, 4 * a * L + 2 * b * L] : Space) (!₂[-L + 1, -L - 1, -L] : Space) + (6 * b * L) = 0 ∧ (0:ℝ) < 6 * b * L
      exact ⟨by rw [x_inner]; ring, s1⟩
    · show inner ℝ (!₂[2 * a * L + 4 * b * L - 2 * L, 2 * a * L - 2 * b * L - 2 * L, -4 * a * L - 2 * b * L + 4 * L] : Space) (!₂[-L + 1, -L - 1, -L] : Space) + (0) = 6 * b * L ∧ (0:ℝ) = 0
      exact ⟨by rw [x_inner]; ring, rfl⟩
    · show inner ℝ (!₂[-2 * a * L + 2 * b * L + 2 * L, 4 * a * L + 2 * b * L - 4 * L, -2 * a * L - 4 * b * L + 2 * L] : Space) (!₂[-L + 1, -L - 1, -L] : Space) + (0) = -6 * a * L + 6 * L ∧ (0:ℝ) = 0
      exact ⟨by rw [x_inner]; ring, rfl⟩
    · show inner ℝ (!₂[2 * a * L - 2 * b * L + 2 * L, -4 * a * L - 2 * b * L + 2 * L, 2 * a * L + 4 * b * L - 4 * L] : Space) (!₂[-L + 1, -L - 1, -L] : Space) + (-6 * a * L - 6 * b * L + 6 * L) = -6 * b * L + 6 * L ∧ (0:ℝ) < -6 * a * L - 6 * b * L + 6 * L
      exact ⟨by rw [x_inner]; ring, s6⟩
    · show inner ℝ (!₂[4 * a * L + 2 * b * L - 2 * L, -2 * a * L - 4 * b * L + 4 * L, -2 * a * L + 2 * b * L - 2 * L] : Space) (!₂[-L + 1, -L - 1, -L] : Space) + (-6 * b * L + 6 * L) = 6 * a * L ∧ (0:ℝ) < -6 * b * L + 6 * L
      exact ⟨by rw [x_inner]; ring, s5⟩
    · show inner ℝ (!₂[-4 * a * L - 2 * b * L, 2 * a * L + 4 * b * L, 2 * a * L - 2 * b * L] : Space) (!₂[-L + 1, -L - 1, -L] : Space) + (6 * a * L + 6 * b * L) = 0 ∧ (0:ℝ) < 6 * a * L + 6 * b * L
      exact ⟨by rw [x_inner]; ring, s8⟩
    · show inner ℝ (!₂[b - d, b - d, b + 2 * d] : Space) (!₂[-L + 1, -L, -L - 1] : Space) + (6 * b * L + 3 * d) = 3 * b * L ∧ (0:ℝ) < 6 * b * L + 3 * d
      exact ⟨by rw [x_inner]; ring, s9⟩
    · show inner ℝ (!₂[-a - b + 2 * d + 1, -a - b - d + 1, -a - b - d + 1] : Space) (!₂[-L + 1, -L, -L - 1] : Space) + (-6 * a * L - 6 * b * L + 6 * L) = -3 * a * L - 3 * b * L + 3 * L + 3 * d ∧ (0:ℝ) < -6 * a * L - 6 * b * L + 6 * L
      exact ⟨by rw [x_inner]; ring, s6⟩
    · show inner ℝ (!₂[a - d, a + 2 * d, a - d] : Space) (!₂[-L + 1, -L, -L - 1] : Space) + (6 * a * L) = 3 * a * L ∧ (0:ℝ) < 6 * a * L
      exact ⟨by rw [x_inner]; ring, s3⟩
    · show inner ℝ (!₂[-b - d, -b - d, -b + 2 * d] : Space) (!₂[-L + 1, -L, -L - 1] : Space) + (3 * d) = 3 * b * L ∧ (0:ℝ) < 3 * d
      exact ⟨by rw [x_inner]; ring, s0⟩
    · show inner ℝ (!₂[a + b + 2 * d - 1, a + b - d - 1, a + b - d - 1] : Space) (!₂[-L + 1, -L, -L - 1] : Space) + (0) = -3 * a * L - 3 * b * L + 3 * L + 3 * d ∧ (0:ℝ) = 0
      exact ⟨by rw [x_inner]; ring, rfl⟩
    · show inner ℝ (!₂[-a - d, -a + 2 * d, -a - d] : Space) (!₂[-L + 1, -L, -L - 1] : Space) + (0) = 3 * a * L ∧ (0:ℝ) = 0
      exact ⟨by rw [x_inner]; ring, rfl⟩
    · show inner ℝ (!₂[-2 * a * L - 4 * b * L, -2 * a * L + 2 * b * L, 4 * a * L + 2 * b * L] : Space) (!₂[-L + 1, -L, -L - 1] : Space) + (6 * a * L + 6 * b * L) = 0 ∧ (0:ℝ) < 6 * a * L + 6 * b * L
      exact ⟨by rw [x_inner]; ring, s8⟩
    · show inner ℝ (!₂[2 * a * L + 4 * b * L - 2 * L, 2 * a * L - 2 * b * L - 2 * L, -4 * a * L - 2 * b * L + 4 * L] : Space) (!₂[-L + 1, -L, -L - 1] : Space) + (-6 * a * L + 6 * L) = 6 * b * L ∧ (0:ℝ) < -6 * a * L + 6 * L
      exact ⟨by rw [x_inner]; ring, s4⟩
    · show inner ℝ (!₂[-2 * a * L + 2 * b * L + 2 * L, 4 * a * L + 2 * b * L - 4 * L, -2 * a * L - 4 * b * L + 2 * L] : Space) (!₂[-L + 1, -L, -L - 1] : Space) + (-6 * a * L - 6 * b * L + 6 * L) = -6 * a * L + 6 * L ∧ (0:ℝ) < -6 * a * L - 6 * b * L + 6 * L
      exact ⟨by rw [x_inner]; ring, s6⟩
    · show inner ℝ (!₂[2 * a * L - 2 * b * L + 2 * L, -4 * a * L - 2 * b * L + 2 * L, 2 * a * L + 4 * b * L - 4 * L] : Space) (!₂[-L + 1, -L, -L - 1] : Space) + (0) = -6 * b * L + 6 * L ∧ (0:ℝ) = 0
      exact ⟨by rw [x_inner]; ring, rfl⟩
    · show inner ℝ (!₂[4 * a * L + 2 * b * L - 2 * L, -2 * a * L - 4 * b * L + 4 * L, -2 * a * L + 2 * b * L - 2 * L] : Space) (!₂[-L + 1, -L, -L - 1] : Space) + (0) = 6 * a * L ∧ (0:ℝ) = 0
      exact ⟨by rw [x_inner]; ring, rfl⟩
    · show inner ℝ (!₂[-4 * a * L - 2 * b * L, 2 * a * L + 4 * b * L, 2 * a * L - 2 * b * L] : Space) (!₂[-L + 1, -L, -L - 1] : Space) + (6 * a * L) = 0 ∧ (0:ℝ) < 6 * a * L
      exact ⟨by rw [x_inner]; ring, s3⟩
    · show inner ℝ (!₂[b - d, b - d, b + 2 * d] : Space) (!₂[a - L + d, -a - b - L + d, b - L + d] : Space) + (6 * b * L - 6 * b * d) = 3 * b * L ∧ (0:ℝ) < 6 * b * L - 6 * b * d
      exact ⟨by rw [x_inner]; ring, s12⟩
    · show inner ℝ (!₂[-a - b + 2 * d + 1, -a - b - d + 1, -a - b - d + 1] : Space) (!₂[a - L + d, -a - b - L + d, b - L + d] : Space) + (-6 * a * L - 6 * b * L + 3 * b * d + 6 * L) = -3 * a * L - 3 * b * L + 3 * L + 3 * d ∧ (0:ℝ) < -6 * a * L - 6 * b * L + 3 * b * d + 6 * L
      exact ⟨by rw [x_inner]; ring, s13⟩
    · show inner ℝ (!₂[a - d, a + 2 * d, a - d] : Space) (!₂[a - L + d, -a - b - L + d, b - L + d] : Space) + (6 * a * L + 3 * b * d) = 3 * a * L ∧ (0:ℝ) < 6 * a * L + 3 * b * d
      exact ⟨by rw [x_inner]; ring, s14⟩
    · show inner ℝ (!₂[-b - d, -b - d, -b + 2 * d] : Space) (!₂[a - L + d, -a - b - L + d, b - L + d] : Space) + (0) = 3 * b * L ∧ (0:ℝ) = 0
      exact ⟨by rw [x_inner]; ring, rfl⟩
    · show inner ℝ (!₂[a + b + 2 * d - 1, a + b - d - 1, a + b - d - 1] : Space) (!₂[a - L + d, -a - b - L + d, b - L + d] : Space) + (-6 * a * d - 3 * b * d + 6 * d) = -3 * a * L - 3 * b * L + 3 * L + 3 * d ∧ (0:ℝ) < -6 * a * d - 3 * b * d + 6 * d
      exact ⟨by rw [x_inner]; ring, s10⟩
    · show inner ℝ (!₂[-a - d, -a + 2 * d, -a - d] : Space) (!₂[a - L + d, -a - b - L + d, b - L + d] : Space) + (6 * a * d + 3 * b * d) = 3 * a * L ∧ (0:ℝ) < 6 * a * d + 3 * b * d
      exact ⟨by rw [x_inner]; ring, s11⟩
    · show inner ℝ (!₂[-2 * a * L - 4 * b * L, -2 * a * L + 2 * b * L, 4 * a * L + 2 * b * L] : Space) (!₂[a - L + d, -a - b - L + d, b - L + d] : Space) + (0) = 0 ∧ (0:ℝ) = 0
      exact ⟨by rw [x_inner]; ring, rfl⟩
    · show inner ℝ (!₂[2 * a * L + 4 * b * L - 2 * L, 2 * a * L - 2 * b * L - 2 * L, -4 * a * L - 2 * b * L + 4 * L] : Space) (!₂[a - L + d, -a - b - L + d, b - L + d] : Space) + (0) = 6 * b * L ∧ (0:ℝ) = 0
      exact ⟨by rw [x_inner]; ring, rfl⟩
    · show inner ℝ (!₂[-2 * a * L + 2 * b * L + 2 * L, 4 * a * L + 2 * b * L - 4 * L, -2 * a * L - 4 * b * L + 2 * L] : Space) (!₂[a - L + d, -a - b - L + d, b - L + d] : Space) + (6 * a ^ 2 * L + 6 * a * b * L - 12 * a * L + 6 * b ^ 2 * L - 6 * b * L + 6 * L) = -6 * a * L + 6 * L ∧ (0:ℝ) < 6 * a ^ 2 * L + 6 * a * b * L - 12 * a * L + 6 * b ^ 2 * L - 6 * b * L + 6 * L
      exact ⟨by rw [x_inner]; ring, s15⟩
    · show inner ℝ (!₂[2 * a * L - 2 * b * L + 2 * L, -4 * a * L - 2 * b * L + 2 * L, 2 * a * L + 4 * b * L - 4 * L] : Space) (!₂[a - L + d, -a - b - L + d, b - L + d] : Space) + (-6 * a ^ 2 * L - 6 * a * b * L - 6 * b ^ 2 * L + 6 * L) = -6 * b * L + 6 * L ∧ (0:ℝ) < -6 * a ^ 2 * L - 6 * a * b * L - 6 * b ^ 2 * L + 6 * L
      exact ⟨by rw [x_inner]; ring, s16⟩
    · show inner ℝ (!₂[4 * a * L + 2 * b * L - 2 * L, -2 * a * L - 4 * b * L + 4 * L, -2 * a * L + 2 * b * L - 2 * L] : Space) (!₂[a - L + d, -a - b - L + d, b - L + d] : Space) + (-6 * a ^ 2 * L - 6 * a * b * L + 12 * a * L - 6 * b ^ 2 * L + 6 * b * L) = 6 * a * L ∧ (0:ℝ) < -6 * a ^ 2 * L - 6 * a * b * L + 12 * a * L - 6 * b ^ 2 * L + 6 * b * L
      exact ⟨by rw [x_inner]; ring, s17⟩
    · show inner ℝ (!₂[-4 * a * L - 2 * b * L, 2 * a * L + 4 * b * L, 2 * a * L - 2 * b * L] : Space) (!₂[a - L + d, -a - b - L + d, b - L + d] : Space) + (6 * a ^ 2 * L + 6 * a * b * L + 6 * b ^ 2 * L) = 0 ∧ (0:ℝ) < 6 * a ^ 2 * L + 6 * a * b * L + 6 * b ^ 2 * L
      exact ⟨by rw [x_inner]; ring, s18⟩
    · show inner ℝ (!₂[b - d, b - d, b + 2 * d] : Space) (!₂[-a - b - L + d + 2, b - L + d - 1, a - L + d - 1] : Space) + (-3 * a * d + 6 * b * L - 3 * b * d + 3 * d) = 3 * b * L ∧ (0:ℝ) < -3 * a * d + 6 * b * L - 3 * b * d + 3 * d
      exact ⟨by rw [x_inner]; ring, s21⟩
    · show inner ℝ (!₂[-a - b + 2 * d + 1, -a - b - d + 1, -a - b - d + 1] : Space) (!₂[-a - b - L + d + 2, b - L + d - 1, a - L + d - 1] : Space) + (-6 * a * L + 6 * a * d - 6 * b * L + 6 * b * d + 6 * L - 6 * d) = -3 * a * L - 3 * b * L + 3 * L + 3 * d ∧ (0:ℝ) < -6 * a * L + 6 * a * d - 6 * b * L + 6 * b * d + 6 * L - 6 * d
      exact ⟨by rw [x_inner]; ring, s22⟩
    · show inner ℝ (!₂[a - d, a + 2 * d, a - d] : Space) (!₂[-a - b - L + d + 2, b - L + d - 1, a - L + d - 1] : Space) + (6 * a * L - 3 * a * d - 3 * b * d + 3 * d) = 3 * a * L ∧ (0:ℝ) < 6 * a * L - 3 * a * d - 3 * b * d + 3 * d
      exact ⟨by rw [x_inner]; ring, s23⟩
    · show inner ℝ (!₂[-b - d, -b - d, -b + 2 * d] : Space) (!₂[-a - b - L + d + 2, b - L + d - 1, a - L + d - 1] : Space) + (-3 * a * d + 3 * b * d + 3 * d) = 3 * b * L ∧ (0:ℝ) < -3 * a * d + 3 * b * d + 3 * d
      exact ⟨by rw [x_inner]; ring, s19⟩
    · show inner ℝ (!₂[a + b + 2 * d - 1, a + b - d - 1, a + b - d - 1] : Space) (!₂[-a - b - L + d + 2, b - L + d - 1, a - L + d - 1] : Space) + (0) = -3 * a * L - 3 * b * L + 3 * L + 3 * d ∧ (0:ℝ) = 0
      exact ⟨by rw [x_inner]; ring, rfl⟩
    · show inner ℝ (!₂[-a - d, -a + 2 * d, -a - d] : Space) (!₂[-a - b - L + d + 2, b - L + d - 1, a - L + d - 1] : Space) + (3 * a * d - 3 * b * d + 3 * d) = 3 * a * L ∧ (0:ℝ) < 3 * a * d - 3 * b * d + 3 * d
      exact ⟨by rw [x_inner]; ring, s20⟩
    · show inner ℝ (!₂[-2 * a * L - 4 * b * L, -2 * a * L + 2 * b * L, 4 * a * L + 2 * b * L] : Space) (!₂[-a - b - L + d + 2, b - L + d - 1, a - L + d - 1] : Space) + (-6 * a ^ 2 * L - 6 * a * b * L + 6 * a * L - 6 * b ^ 2 * L + 12 * b * L) = 0 ∧ (0:ℝ) < -6 * a ^ 2 * L - 6 * a * b * L + 6 * a * L - 6 * b ^ 2 * L + 12 * b * L
      exact ⟨by rw [x_inner]; ring, s24⟩
    · show inner ℝ (!₂[2 * a * L + 4 * b * L - 2 * L, 2 * a * L - 2 * b * L - 2 * L, -4 * a * L - 2 * b * L + 4 * L] : Space) (!₂[-a - b - L + d + 2, b - L + d - 1, a - L + d - 1] : Space) + (6 * a ^ 2 * L + 6 * a * b * L - 12 * a * L + 6 * b ^ 2 * L - 6 * b * L + 6 * L) = 6 * b * L ∧ (0:ℝ) < 6 * a ^ 2 * L + 6 * a * b * L - 12 * a * L + 6 * b ^ 2 * L - 6 * b * L + 6 * L
      exact ⟨by rw [x_inner]; ring, s15⟩
    · show inner ℝ (!₂[-2 * a * L + 2 * b * L + 2 * L, 4 * a * L + 2 * b * L - 4 * L, -2 * a * L - 4 * b * L + 2 * L] : Space) (!₂[-a - b - L + d + 2, b - L + d - 1, a - L + d - 1] : Space) + (0) = -6 * a * L + 6 * L ∧ (0:ℝ) = 0
      exact ⟨by rw [x_inner]; ring, rfl⟩
    · show inner ℝ (!₂[2 * a * L - 2 * b * L + 2 * L, -4 * a * L - 2 * b * L + 2 * L, 2 * a * L + 4 * b * L - 4 * L] : Space) (!₂[-a - b - L + d + 2, b - L + d - 1, a - L + d - 1] : Space) + (0) = -6 * b * L + 6 * L ∧ (0:ℝ) = 0
      exact ⟨by rw [x_inner]; ring, rfl⟩
    · show inner ℝ (!₂[4 * a * L + 2 * b * L - 2 * L, -2 * a * L - 4 * b * L + 4 * L, -2 * a * L + 2 * b * L - 2 * L] : Space) (!₂[-a - b - L + d + 2, b - L + d - 1, a - L + d - 1] : Space) + (6 * a ^ 2 * L + 6 * a * b * L - 6 * a * L + 6 * b ^ 2 * L - 12 * b * L + 6 * L) = 6 * a * L ∧ (0:ℝ) < 6 * a ^ 2 * L + 6 * a * b * L - 6 * a * L + 6 * b ^ 2 * L - 12 * b * L + 6 * L
      exact ⟨by rw [x_inner]; ring, s25⟩
    · show inner ℝ (!₂[-4 * a * L - 2 * b * L, 2 * a * L + 4 * b * L, 2 * a * L - 2 * b * L] : Space) (!₂[-a - b - L + d + 2, b - L + d - 1, a - L + d - 1] : Space) + (-6 * a ^ 2 * L - 6 * a * b * L + 12 * a * L - 6 * b ^ 2 * L + 6 * b * L) = 0 ∧ (0:ℝ) < -6 * a ^ 2 * L - 6 * a * b * L + 12 * a * L - 6 * b ^ 2 * L + 6 * b * L
      exact ⟨by rw [x_inner]; ring, s17⟩
    · show inner ℝ (!₂[b - d, b - d, b + 2 * d] : Space) (!₂[b - L + d, a - L + d, -a - b - L + d] : Space) + (3 * a * d + 6 * b * L) = 3 * b * L ∧ (0:ℝ) < 3 * a * d + 6 * b * L
      exact ⟨by rw [x_inner]; ring, s28⟩
    · show inner ℝ (!₂[-a - b + 2 * d + 1, -a - b - d + 1, -a - b - d + 1] : Space) (!₂[b - L + d, a - L + d, -a - b - L + d] : Space) + (-6 * a * L + 3 * a * d - 6 * b * L + 6 * L) = -3 * a * L - 3 * b * L + 3 * L + 3 * d ∧ (0:ℝ) < -6 * a * L + 3 * a * d - 6 * b * L + 6 * L
      exact ⟨by rw [x_inner]; ring, s29⟩
    · show inner ℝ (!₂[a - d, a + 2 * d, a - d] : Space) (!₂[b - L + d, a - L + d, -a - b - L + d] : Space) + (6 * a * L - 6 * a * d) = 3 * a * L ∧ (0:ℝ) < 6 * a * L - 6 * a * d
      exact ⟨by rw [x_inner]; ring, s30⟩
    · show inner ℝ (!₂[-b - d, -b - d, -b + 2 * d] : Space) (!₂[b - L + d, a - L + d, -a - b - L + d] : Space) + (3 * a * d + 6 * b * d) = 3 * b * L ∧ (0:ℝ) < 3 * a * d + 6 * b * d
      exact ⟨by rw [x_inner]; ring, s26⟩
    · show inner ℝ (!₂[a + b + 2 * d - 1, a + b - d - 1, a + b - d - 1] : Space) (!₂[b - L + d, a - L + d, -a - b - L + d] : Space) + (-3 * a * d - 6 * b * d + 6 * d) = -3 * a * L - 3 * b * L + 3 * L + 3 * d ∧ (0:ℝ) < -3 * a * d - 6 * b * d + 6 * d
      exact ⟨by rw [x_inner]; ring, s27⟩
    · show inner ℝ (!₂[-a - d, -a + 2 * d, -a - d] : Space) (!₂[b - L + d, a - L + d, -a - b - L + d] : Space) + (0) = 3 * a * L ∧ (0:ℝ) = 0
      exact ⟨by rw [x_inner]; ring, rfl⟩
    · show inner ℝ (!₂[-2 * a * L - 4 * b * L, -2 * a * L + 2 * b * L, 4 * a * L + 2 * b * L] : Space) (!₂[b - L + d, a - L + d, -a - b - L + d] : Space) + (6 * a ^ 2 * L + 6 * a * b * L + 6 * b ^ 2 * L) = 0 ∧ (0:ℝ) < 6 * a ^ 2 * L + 6 * a * b * L + 6 * b ^ 2 * L
      exact ⟨by rw [x_inner]; ring, s18⟩
    · show inner ℝ (!₂[2 * a * L + 4 * b * L - 2 * L, 2 * a * L - 2 * b * L - 2 * L, -4 * a * L - 2 * b * L + 4 * L] : Space) (!₂[b - L + d, a - L + d, -a - b - L + d] : Space) + (-6 * a ^ 2 * L - 6 * a * b * L + 6 * a * L - 6 * b ^ 2 * L + 12 * b * L) = 6 * b * L ∧ (0:ℝ) < -6 * a ^ 2 * L - 6 * a * b * L + 6 * a * L - 6 * b ^ 2 * L + 12 * b * L
      exact ⟨by rw [x_inner]; ring, s24⟩
    · show inner ℝ (!₂[-2 * a * L + 2 * b * L + 2 * L, 4 * a * L + 2 * b * L - 4 * L, -2 * a * L - 4 * b * L + 2 * L] : Space) (!₂[b - L + d, a - L + d, -a - b - L + d] : Space) + (-6 * a ^ 2 * L - 6 * a * b * L - 6 * b ^ 2 * L + 6 * L) = -6 * a * L + 6 * L ∧ (0:ℝ) < -6 * a ^ 2 * L - 6 * a * b * L - 6 * b ^ 2 * L + 6 * L
      exact ⟨by rw [x_inner]; ring, s16⟩
    · show inner ℝ (!₂[2 * a * L - 2 * b * L + 2 * L, -4 * a * L - 2 * b * L + 2 * L, 2 * a * L + 4 * b * L - 4 * L] : Space) (!₂[b - L + d, a - L + d, -a - b - L + d] : Space) + (6 * a ^ 2 * L + 6 * a * b * L - 6 * a * L + 6 * b ^ 2 * L - 12 * b * L + 6 * L) = -6 * b * L + 6 * L ∧ (0:ℝ) < 6 * a ^ 2 * L + 6 * a * b * L - 6 * a * L + 6 * b ^ 2 * L - 12 * b * L + 6 * L
      exact ⟨by rw [x_inner]; ring, s25⟩
    · show inner ℝ (!₂[4 * a * L + 2 * b * L - 2 * L, -2 * a * L - 4 * b * L + 4 * L, -2 * a * L + 2 * b * L - 2 * L] : Space) (!₂[b - L + d, a - L + d, -a - b - L + d] : Space) + (0) = 6 * a * L ∧ (0:ℝ) = 0
      exact ⟨by rw [x_inner]; ring, rfl⟩
    · show inner ℝ (!₂[-4 * a * L - 2 * b * L, 2 * a * L + 4 * b * L, 2 * a * L - 2 * b * L] : Space) (!₂[b - L + d, a - L + d, -a - b - L + d] : Space) + (0) = 0 ∧ (0:ℝ) = 0
      exact ⟨by rw [x_inner]; ring, rfl⟩
    · show inner ℝ (!₂[b - d, b - d, b + 2 * d] : Space) (!₂[a + b - L - d, -a - L - d, -b - L - d] : Space) + (6 * b * L + 6 * b * d) = 3 * b * L ∧ (0:ℝ) < 6 * b * L + 6 * b * d
      exact ⟨by rw [x_inner]; ring, s31⟩
    · show inner ℝ (!₂[-a - b + 2 * d + 1, -a - b - d + 1, -a - b - d + 1] : Space) (!₂[a + b - L - d, -a - L - d, -b - L - d] : Space) + (-6 * a * L - 6 * a * d - 6 * b * L - 6 * b * d + 6 * L + 6 * d) = -3 * a * L - 3 * b * L + 3 * L + 3 * d ∧ (0:ℝ) < -6 * a * L - 6 * a * d - 6 * b * L - 6 * b * d + 6 * L + 6 * d
      exact ⟨by rw [x_inner]; ring, s32⟩
    · show inner ℝ (!₂[a - d, a + 2 * d, a - d] : Space) (!₂[a + b - L - d, -a - L - d, -b - L - d] : Space) + (6 * a * L + 6 * a * d) = 3 * a * L ∧ (0:ℝ) < 6 * a * L + 6 * a * d
      exact ⟨by rw [x_inner]; ring, s33⟩
    · show inner ℝ (!₂[-b - d, -b - d, -b + 2 * d] : Space) (!₂[a + b - L - d, -a - L - d, -b - L - d] : Space) + (0) = 3 * b * L ∧ (0:ℝ) = 0
      exact ⟨by rw [x_inner]; ring, rfl⟩
    · show inner ℝ (!₂[a + b + 2 * d - 1, a + b - d - 1, a + b - d - 1] : Space) (!₂[a + b - L - d, -a - L - d, -b - L - d] : Space) + (0) = -3 * a * L - 3 * b * L + 3 * L + 3 * d ∧ (0:ℝ) = 0
      exact ⟨by rw [x_inner]; ring, rfl⟩
    · show inner ℝ (!₂[-a - d, -a + 2 * d, -a - d] : Space) (!₂[a + b - L - d, -a - L - d, -b - L - d] : Space) + (0) = 3 * a * L ∧ (0:ℝ) = 0
      exact ⟨by rw [x_inner]; ring, rfl⟩
    · show inner ℝ (!₂[-2 * a * L - 4 * b * L, -2 * a * L + 2 * b * L, 4 * a * L + 2 * b * L] : Space) (!₂[a + b - L - d, -a - L - d, -b - L - d] : Space) + (12 * a * b * L + 6 * b ^ 2 * L) = 0 ∧ (0:ℝ) < 12 * a * b * L + 6 * b ^ 2 * L
      exact ⟨by rw [x_inner]; ring, s34⟩
    · show inner ℝ (!₂[2 * a * L + 4 * b * L - 2 * L, 2 * a * L - 2 * b * L - 2 * L, -4 * a * L - 2 * b * L + 4 * L] : Space) (!₂[a + b - L - d, -a - L - d, -b - L - d] : Space) + (-12 * a * b * L - 6 * b ^ 2 * L + 12 * b * L) = 6 * b * L ∧ (0:ℝ) < -12 * a * b * L - 6 * b ^ 2 * L + 12 * b * L
      exact ⟨by rw [x_inner]; ring, s35⟩
    · show inner ℝ (!₂[-2 * a * L + 2 * b * L + 2 * L, 4 * a * L + 2 * b * L - 4 * L, -2 * a * L - 4 * b * L + 2 * L] : Space) (!₂[a + b - L - d, -a - L - d, -b - L - d] : Space) + (6 * a ^ 2 * L - 12 * a * L - 6 * b ^ 2 * L + 6 * L) = -6 * a * L + 6 * L ∧ (0:ℝ) < 6 * a ^ 2 * L - 12 * a * L - 6 * b ^ 2 * L + 6 * L
      exact ⟨by rw [x_inner]; ring, s36⟩
    · show inner ℝ (!₂[2 * a * L - 2 * b * L + 2 * L, -4 * a * L - 2 * b * L + 2 * L, 2 * a * L + 4 * b * L - 4 * L] : Space) (!₂[a + b - L - d, -a - L - d, -b - L - d] : Space) + (-6 * a ^ 2 * L + 6 * b ^ 2 * L - 12 * b * L + 6 * L) = -6 * b * L + 6 * L ∧ (0:ℝ) < -6 * a ^ 2 * L + 6 * b ^ 2 * L - 12 * b * L + 6 * L
      exact ⟨by rw [x_inner]; ring, s37⟩
    · show inner ℝ (!₂[4 * a * L + 2 * b * L - 2 * L, -2 * a * L - 4 * b * L + 4 * L, -2 * a * L + 2 * b * L - 2 * L] : Space) (!₂[a + b - L - d, -a - L - d, -b - L - d] : Space) + (-6 * a ^ 2 * L - 12 * a * b * L + 12 * a * L) = 6 * a * L ∧ (0:ℝ) < -6 * a ^ 2 * L - 12 * a * b * L + 12 * a * L
      exact ⟨by rw [x_inner]; ring, s38⟩
    · show inner ℝ (!₂[-4 * a * L - 2 * b * L, 2 * a * L + 4 * b * L, 2 * a * L - 2 * b * L] : Space) (!₂[a + b - L - d, -a - L - d, -b - L - d] : Space) + (6 * a ^ 2 * L + 12 * a * b * L) = 0 ∧ (0:ℝ) < 6 * a ^ 2 * L + 12 * a * b * L
      exact ⟨by rw [x_inner]; ring, s39⟩

#print axioms cellX_faceData

set_option maxHeartbeats 4000000 in
/-- **Goldberg's row of 12-X-0**, for every inner point: corners, faces, edges, faces by number of corners, corners by number of faces -/
theorem cellX0_faceData (ha : 0 < a) (hb : 0 < b) (hc : 0 < 1 - a - b) (hL : 0 < L) :
    Octahedra.FaceData (cellX a b L L) 11 12 21 [(4, 6), (3, 6)] [(4, 9), (3, 2)] := by
  have s0 : (0:ℝ) < 3 * L := by linarith
  have s1 : (0:ℝ) < 6 * b * L := by linarith [mul_pos hb hL]
  have s2 : (0:ℝ) < -6 * a * L - 6 * b * L + 9 * L := by linarith [mul_pos hc hL]
  have s3 : (0:ℝ) < 6 * a * L := by linarith [mul_pos ha hL]
  have s4 : (0:ℝ) < -6 * a * L + 6 * L := by linarith [mul_pos hb hL, mul_pos hc hL]
  have s5 : (0:ℝ) < -6 * b * L + 6 * L := by linarith [mul_pos ha hL, mul_pos hc hL]
  have s6 : (0:ℝ) < -6 * a * L - 6 * b * L + 6 * L := by linarith [mul_pos hc hL]
  have s7 : (0:ℝ) < 6 * a * L + 3 * L := by linarith [mul_pos ha hL]
  have s8 : (0:ℝ) < 6 * a * L + 6 * b * L := by linarith [mul_pos ha hL, mul_pos hb hL]
  have s9 : (0:ℝ) < 6 * b * L + 3 * L := by linarith [mul_pos hb hL]
  have s10 : (0:ℝ) < -6 * a * L - 3 * b * L + 6 * L := by linarith [mul_pos hb hL, mul_pos hc hL]
  have s11 : (0:ℝ) < 6 * a * L + 3 * b * L := by linarith [mul_pos ha hL, mul_pos hb hL]
  have s12 : (0:ℝ) < 6 * a ^ 2 * L + 6 * a * b * L - 12 * a * L + 6 * b ^ 2 * L - 6 * b * L + 6 * L := by linarith [mul_pos (mul_pos hb hb) hL, mul_pos (mul_pos hb hc) hL, mul_pos (mul_pos hc hc) hL]
  have s13 : (0:ℝ) < -6 * a ^ 2 * L - 6 * a * b * L - 6 * b ^ 2 * L + 6 * L := by linarith [mul_pos hc hL, mul_pos (mul_pos ha hb) hL, mul_pos (mul_pos ha hc) hL, mul_pos (mul_pos hb hc) hL]
  have s14 : (0:ℝ) < -6 * a ^ 2 * L - 6 * a * b * L + 12 * a * L - 6 * b ^ 2 * L + 6 * b * L := by linarith [mul_pos ha hL, mul_pos (mul_pos ha hb) hL, mul_pos (mul_pos ha hc) hL, mul_pos (mul_pos hb hc) hL]
  have s15 : (0:ℝ) < 6 * a ^ 2 * L + 6 * a * b * L + 6 * b ^ 2 * L := by linarith [mul_pos (mul_pos ha ha) hL, mul_pos (mul_pos ha hb) hL, mul_pos (mul_pos hb hb) hL]
  have s16 : (0:ℝ) < -3 * a * L + 3 * b * L + 3 * L := by linarith [mul_pos hb hL, mul_pos hc hL]
  have s17 : (0:ℝ) < 3 * a * L - 3 * b * L + 3 * L := by linarith [mul_pos ha hL, mul_pos hc hL]
  have s18 : (0:ℝ) < -6 * a ^ 2 * L - 6 * a * b * L + 6 * a * L - 6 * b ^ 2 * L + 12 * b * L := by linarith [mul_pos hb hL, mul_pos (mul_pos ha hb) hL, mul_pos (mul_pos ha hc) hL, mul_pos (mul_pos hb hc) hL]
  have s19 : (0:ℝ) < 6 * a ^ 2 * L + 6 * a * b * L - 6 * a * L + 6 * b ^ 2 * L - 12 * b * L + 6 * L := by linarith [mul_pos (mul_pos ha ha) hL, mul_pos (mul_pos ha hc) hL, mul_pos (mul_pos hc hc) hL]
  have s20 : (0:ℝ) < 3 * a * L + 6 * b * L := by linarith [mul_pos ha hL, mul_pos hb hL]
  have s21 : (0:ℝ) < -3 * a * L - 6 * b * L + 6 * L := by linarith [mul_pos ha hL, mul_pos hc hL]
  have s22 : (0:ℝ) < 12 * b * L := by linarith [mul_pos hb hL]
  have s23 : (0:ℝ) < -12 * a * L - 12 * b * L + 12 * L := by linarith [mul_pos hc hL]
  have s24 : (0:ℝ) < 12 * a * L := by linarith [mul_pos ha hL]
  have s25 : (0:ℝ) < 12 * a * b * L + 6 * b ^ 2 * L := by linarith [mul_pos (mul_pos ha hb) hL, mul_pos (mul_pos hb hb) hL]
  have s26 : (0:ℝ) < -12 * a * b * L - 6 * b ^ 2 * L + 12 * b * L := by linarith [mul_pos (mul_pos hb hb) hL, mul_pos (mul_pos hb hc) hL]
  have s27 : (0:ℝ) < 6 * a ^ 2 * L - 12 * a * L - 6 * b ^ 2 * L + 6 * L := by linarith [mul_pos (mul_pos hb hc) hL, mul_pos (mul_pos hc hc) hL]
  have s28 : (0:ℝ) < -6 * a ^ 2 * L + 6 * b ^ 2 * L - 12 * b * L + 6 * L := by linarith [mul_pos (mul_pos ha hc) hL, mul_pos (mul_pos hc hc) hL]
  have s29 : (0:ℝ) < -6 * a ^ 2 * L - 12 * a * b * L + 12 * a * L := by linarith [mul_pos (mul_pos ha ha) hL, mul_pos (mul_pos ha hc) hL]
  have s30 : (0:ℝ) < 6 * a ^ 2 * L + 12 * a * b * L := by linarith [mul_pos (mul_pos ha ha) hL, mul_pos (mul_pos ha hb) hL]
  refine faceData_of_slack ![!₂[L, L, L], !₂[L + 1, L - 1, L], !₂[L + 1, L, L - 1], !₂[a, -a - b, b], !₂[-a - b + 2, b - 1, a - 1], !₂[b, a, -a - b], !₂[a + b + 2 * L, -a + 2 * L, -b + 2 * L], !₂[-L, -L, -L], !₂[-L + 1, -L - 1, -L], !₂[-L + 1, -L, -L - 1], !₂[a + b - 2 * L, -a - 2 * L, -b - 2 * L]]
    ![(!₂[b - L, b - L, b + 2 * L], 3 * b * L), (!₂[-a - b + 2 * L + 1, -a - b - L + 1, -a - b - L + 1], -3 * a * L - 3 * b * L + 6 * L), (!₂[a - L, a + 2 * L, a - L], 3 * a * L), (!₂[-b - L, -b - L, -b + 2 * L], 3 * b * L), (!₂[a + b + 2 * L - 1, a + b - L - 1, a + b - L - 1], -3 * a * L - 3 * b * L + 6 * L), (!₂[-a - L, -a + 2 * L, -a - L], 3 * a * L), (!₂[-2 * a * L - 4 * b * L, -2 * a * L + 2 * b * L, 4 * a * L + 2 * b * L], 0), (!₂[2 * a * L + 4 * b * L - 2 * L, 2 * a * L - 2 * b * L - 2 * L, -4 * a * L - 2 * b * L + 4 * L], 6 * b * L), (!₂[-2 * a * L + 2 * b * L + 2 * L, 4 * a * L + 2 * b * L - 4 * L, -2 * a * L - 4 * b * L + 2 * L], -6 * a * L + 6 * L), (!₂[2 * a * L - 2 * b * L + 2 * L, -4 * a * L - 2 * b * L + 2 * L, 2 * a * L + 4 * b * L - 4 * L], -6 * b * L + 6 * L), (!₂[4 * a * L + 2 * b * L - 2 * L, -2 * a * L - 4 * b * L + 4 * L, -2 * a * L + 2 * b * L - 2 * L], 6 * a * L), (!₂[-4 * a * L - 2 * b * L, 2 * a * L + 4 * b * L, 2 * a * L - 2 * b * L], 0)]
    ![![true, false, true, false, false, false, true, false, false, false, false, true], ![true, true, false, false, false, false, false, true, true, false, false, false], ![false, true, true, false, false, false, false, false, false, true, true, false], ![true, false, false, true, false, false, true, true, false, false, false, false], ![false, true, false, false, true, false, false, false, true, true, false, false], ![false, false, true, false, false, true, false, false, false, false, true, true], ![true, true, true, false, false, false, false, false, false, false, false, false], ![false, false, false, true, false, true, true, false, false, false, false, true], ![false, false, false, true, true, false, false, true, true, false, false, false], ![false, false, false, false, true, true, false, false, false, true, true, false], ![false, false, false, true, true, true, false, false, false, false, false, false]]
    ![![0, 3 * L, 0, 6 * b * L, -6 * a * L - 6 * b * L + 9 * L, 6 * a * L, 0, 6 * b * L, -6 * a * L + 6 * L, -6 * b * L + 6 * L, 6 * a * L, 0], ![0, 0, 3 * L, 6 * b * L, -6 * a * L - 6 * b * L + 6 * L, 6 * a * L + 3 * L, 6 * b * L, 0, 0, -6 * a * L - 6 * b * L + 6 * L, -6 * b * L + 6 * L, 6 * a * L + 6 * b * L], ![3 * L, 0, 0, 6 * b * L + 3 * L, -6 * a * L - 6 * b * L + 6 * L, 6 * a * L, 6 * a * L + 6 * b * L, -6 * a * L + 6 * L, -6 * a * L - 6 * b * L + 6 * L, 0, 0, 6 * a * L], ![0, -6 * a * L - 3 * b * L + 6 * L, 6 * a * L + 3 * b * L, 0, -6 * a * L - 3 * b * L + 6 * L, 6 * a * L + 3 * b * L, 0, 0, 6 * a ^ 2 * L + 6 * a * b * L - 12 * a * L + 6 * b ^ 2 * L - 6 * b * L + 6 * L, -6 * a ^ 2 * L - 6 * a * b * L - 6 * b ^ 2 * L + 6 * L, -6 * a ^ 2 * L - 6 * a * b * L + 12 * a * L - 6 * b ^ 2 * L + 6 * b * L, 6 * a ^ 2 * L + 6 * a * b * L + 6 * b ^ 2 * L], ![-3 * a * L + 3 * b * L + 3 * L, 0, 3 * a * L - 3 * b * L + 3 * L, -3 * a * L + 3 * b * L + 3 * L, 0, 3 * a * L - 3 * b * L + 3 * L, -6 * a ^ 2 * L - 6 * a * b * L + 6 * a * L - 6 * b ^ 2 * L + 12 * b * L, 6 * a ^ 2 * L + 6 * a * b * L - 12 * a * L + 6 * b ^ 2 * L - 6 * b * L + 6 * L, 0, 0, 6 * a ^ 2 * L + 6 * a * b * L - 6 * a * L + 6 * b ^ 2 * L - 12 * b * L + 6 * L, -6 * a ^ 2 * L - 6 * a * b * L + 12 * a * L - 6 * b ^ 2 * L + 6 * b * L], ![3 * a * L + 6 * b * L, -3 * a * L - 6 * b * L + 6 * L, 0, 3 * a * L + 6 * b * L, -3 * a * L - 6 * b * L + 6 * L, 0, 6 * a ^ 2 * L + 6 * a * b * L + 6 * b ^ 2 * L, -6 * a ^ 2 * L - 6 * a * b * L + 6 * a * L - 6 * b ^ 2 * L + 12 * b * L, -6 * a ^ 2 * L - 6 * a * b * L - 6 * b ^ 2 * L + 6 * L, 6 * a ^ 2 * L + 6 * a * b * L - 6 * a * L + 6 * b ^ 2 * L - 12 * b * L + 6 * L, 0, 0], ![0, 0, 0, 12 * b * L, -12 * a * L - 12 * b * L + 12 * L, 12 * a * L, 12 * a * b * L + 6 * b ^ 2 * L, -12 * a * b * L - 6 * b ^ 2 * L + 12 * b * L, 6 * a ^ 2 * L - 12 * a * L - 6 * b ^ 2 * L + 6 * L, -6 * a ^ 2 * L + 6 * b ^ 2 * L - 12 * b * L + 6 * L, -6 * a ^ 2 * L - 12 * a * b * L + 12 * a * L, 6 * a ^ 2 * L + 12 * a * b * L], ![6 * b * L, -6 * a * L - 6 * b * L + 9 * L, 6 * a * L, 0, 3 * L, 0, 0, 6 * b * L, -6 * a * L + 6 * L, -6 * b * L + 6 * L, 6 * a * L, 0], ![6 * b * L, -6 * a * L - 6 * b * L + 6 * L, 6 * a * L + 3 * L, 0, 0, 3 * L, 6 * b * L, 0, 0, -6 * a * L - 6 * b * L + 6 * L, -6 * b * L + 6 * L, 6 * a * L + 6 * b * L], ![6 * b * L + 3 * L, -6 * a * L - 6 * b * L + 6 * L, 6 * a * L, 3 * L, 0, 0, 6 * a * L + 6 * b * L, -6 * a * L + 6 * L, -6 * a * L - 6 * b * L + 6 * L, 0, 0, 6 * a * L], ![12 * b * L, -12 * a * L - 12 * b * L + 12 * L, 12 * a * L, 0, 0, 0, 12 * a * b * L + 6 * b ^ 2 * L, -12 * a * b * L - 6 * b ^ 2 * L + 12 * b * L, 6 * a ^ 2 * L - 12 * a * L - 6 * b ^ 2 * L + 6 * L, -6 * a ^ 2 * L + 6 * b ^ 2 * L - 12 * b * L + 6 * L, -6 * a ^ 2 * L - 12 * a * b * L + 12 * a * L, 6 * a ^ 2 * L + 12 * a * b * L]]
    ![(0, 3, 1, 6, 2), (1, 4, 2, 8, 0), (0, 5, 2, 11, 0), (3, 7, 8, 6, 0), (4, 8, 9, 8, 1), (5, 7, 9, 11, 2), (0, 3, 7, 0, 2), (1, 3, 8, 0, 1), (1, 4, 8, 1, 0), (2, 4, 9, 1, 2), (2, 5, 9, 2, 1), (0, 5, 7, 2, 0)] ?_ ?_ (by decide) (by decide) (by decide) (by decide)
  · unfold cellX xPts; congr 1
    simp only [(show (!₂[a + L - L, -a - b + L - L, b + L - L] : Space) = !₂[a, -a - b, b] by ext i; fin_cases i <;> simp <;> ring),
      (show (!₂[-a - b + L - L + 2, b + L - L - 1, a + L - L - 1] : Space) = !₂[-a - b + 2, b - 1, a - 1] by ext i; fin_cases i <;> simp <;> ring),
      (show (!₂[b + L - L, a + L - L, -a - b + L - L] : Space) = !₂[b, a, -a - b] by ext i; fin_cases i <;> simp <;> ring),
      (show (!₂[a + b + L + L, -a + L + L, -b + L + L] : Space) = !₂[a + b + 2 * L, -a + 2 * L, -b + 2 * L] by ext i; fin_cases i <;> simp <;> ring),
      (show (!₂[a - L + L, -a - b - L + L, b - L + L] : Space) = !₂[a, -a - b, b] by ext i; fin_cases i <;> simp <;> ring),
      (show (!₂[-a - b - L + L + 2, b - L + L - 1, a - L + L - 1] : Space) = !₂[-a - b + 2, b - 1, a - 1] by ext i; fin_cases i <;> simp <;> ring),
      (show (!₂[b - L + L, a - L + L, -a - b - L + L] : Space) = !₂[b, a, -a - b] by ext i; fin_cases i <;> simp <;> ring),
      (show (!₂[a + b - L - L, -a - L - L, -b - L - L] : Space) = !₂[a + b - 2 * L, -a - 2 * L, -b - 2 * L] by ext i; fin_cases i <;> simp <;> ring)]
    ext z
    simp only [mem_insert_iff, mem_singleton_iff, Matrix.range_cons, Matrix.range_empty, Set.union_empty, Set.singleton_union]
    tauto
  · intro i j
    fin_cases i <;> fin_cases j
    · show inner ℝ (!₂[b - L, b - L, b + 2 * L] : Space) (!₂[L, L, L] : Space) + (0) = 3 * b * L ∧ (0:ℝ) = 0
      exact ⟨by rw [x_inner]; ring, rfl⟩
    · show inner ℝ (!₂[-a - b + 2 * L + 1, -a - b - L + 1, -a - b - L + 1] : Space) (!₂[L, L, L] : Space) + (3 * L) = -3 * a * L - 3 * b * L + 6 * L ∧ (0:ℝ) < 3 * L
      exact ⟨by rw [x_inner]; ring, s0⟩
    · show inner ℝ (!₂[a - L, a + 2 * L, a - L] : Space) (!₂[L, L, L] : Space) + (0) = 3 * a * L ∧ (0:ℝ) = 0
      exact ⟨by rw [x_inner]; ring, rfl⟩
    · show inner ℝ (!₂[-b - L, -b - L, -b + 2 * L] : Space) (!₂[L, L, L] : Space) + (6 * b * L) = 3 * b * L ∧ (0:ℝ) < 6 * b * L
      exact ⟨by rw [x_inner]; ring, s1⟩
    · show inner ℝ (!₂[a + b + 2 * L - 1, a + b - L - 1, a + b - L - 1] : Space) (!₂[L, L, L] : Space) + (-6 * a * L - 6 * b * L + 9 * L) = -3 * a * L - 3 * b * L + 6 * L ∧ (0:ℝ) < -6 * a * L - 6 * b * L + 9 * L
      exact ⟨by rw [x_inner]; ring, s2⟩
    · show inner ℝ (!₂[-a - L, -a + 2 * L, -a - L] : Space) (!₂[L, L, L] : Space) + (6 * a * L) = 3 * a * L ∧ (0:ℝ) < 6 * a * L
      exact ⟨by rw [x_inner]; ring, s3⟩
    · show inner ℝ (!₂[-2 * a * L - 4 * b * L, -2 * a * L + 2 * b * L, 4 * a * L + 2 * b * L] : Space) (!₂[L, L, L] : Space) + (0) = 0 ∧ (0:ℝ) = 0
      exact ⟨by rw [x_inner]; ring, rfl⟩
    · show inner ℝ (!₂[2 * a * L + 4 * b * L - 2 * L, 2 * a * L - 2 * b * L - 2 * L, -4 * a * L - 2 * b * L + 4 * L] : Space) (!₂[L, L, L] : Space) + (6 * b * L) = 6 * b * L ∧ (0:ℝ) < 6 * b * L
      exact ⟨by rw [x_inner]; ring, s1⟩
    · show inner ℝ (!₂[-2 * a * L + 2 * b * L + 2 * L, 4 * a * L + 2 * b * L - 4 * L, -2 * a * L - 4 * b * L + 2 * L] : Space) (!₂[L, L, L] : Space) + (-6 * a * L + 6 * L) = -6 * a * L + 6 * L ∧ (0:ℝ) < -6 * a * L + 6 * L
      exact ⟨by rw [x_inner]; ring, s4⟩
    · show inner ℝ (!₂[2 * a * L - 2 * b * L + 2 * L, -4 * a * L - 2 * b * L + 2 * L, 2 * a * L + 4 * b * L - 4 * L] : Space) (!₂[L, L, L] : Space) + (-6 * b * L + 6 * L) = -6 * b * L + 6 * L ∧ (0:ℝ) < -6 * b * L + 6 * L
      exact ⟨by rw [x_inner]; ring, s5⟩
    · show inner ℝ (!₂[4 * a * L + 2 * b * L - 2 * L, -2 * a * L - 4 * b * L + 4 * L, -2 * a * L + 2 * b * L - 2 * L] : Space) (!₂[L, L, L] : Space) + (6 * a * L) = 6 * a * L ∧ (0:ℝ) < 6 * a * L
      exact ⟨by rw [x_inner]; ring, s3⟩
    · show inner ℝ (!₂[-4 * a * L - 2 * b * L, 2 * a * L + 4 * b * L, 2 * a * L - 2 * b * L] : Space) (!₂[L, L, L] : Space) + (0) = 0 ∧ (0:ℝ) = 0
      exact ⟨by rw [x_inner]; ring, rfl⟩
    · show inner ℝ (!₂[b - L, b - L, b + 2 * L] : Space) (!₂[L + 1, L - 1, L] : Space) + (0) = 3 * b * L ∧ (0:ℝ) = 0
      exact ⟨by rw [x_inner]; ring, rfl⟩
    · show inner ℝ (!₂[-a - b + 2 * L + 1, -a - b - L + 1, -a - b - L + 1] : Space) (!₂[L + 1, L - 1, L] : Space) + (0) = -3 * a * L - 3 * b * L + 6 * L ∧ (0:ℝ) = 0
      exact ⟨by rw [x_inner]; ring, rfl⟩
    · show inner ℝ (!₂[a - L, a + 2 * L, a - L] : Space) (!₂[L + 1, L - 1, L] : Space) + (3 * L) = 3 * a * L ∧ (0:ℝ) < 3 * L
      exact ⟨by rw [x_inner]; ring, s0⟩
    · show inner ℝ (!₂[-b - L, -b - L, -b + 2 * L] : Space) (!₂[L + 1, L - 1, L] : Space) + (6 * b * L) = 3 * b * L ∧ (0:ℝ) < 6 * b * L
      exact ⟨by rw [x_inner]; ring, s1⟩
    · show inner ℝ (!₂[a + b + 2 * L - 1, a + b - L - 1, a + b - L - 1] : Space) (!₂[L + 1, L - 1, L] : Space) + (-6 * a * L - 6 * b * L + 6 * L) = -3 * a * L - 3 * b * L + 6 * L ∧ (0:ℝ) < -6 * a * L - 6 * b * L + 6 * L
      exact ⟨by rw [x_inner]; ring, s6⟩
    · show inner ℝ (!₂[-a - L, -a + 2 * L, -a - L] : Space) (!₂[L + 1, L - 1, L] : Space) + (6 * a * L + 3 * L) = 3 * a * L ∧ (0:ℝ) < 6 * a * L + 3 * L
      exact ⟨by rw [x_inner]; ring, s7⟩
    · show inner ℝ (!₂[-2 * a * L - 4 * b * L, -2 * a * L + 2 * b * L, 4 * a * L + 2 * b * L] : Space) (!₂[L + 1, L - 1, L] : Space) + (6 * b * L) = 0 ∧ (0:ℝ) < 6 * b * L
      exact ⟨by rw [x_inner]; ring, s1⟩
    · show inner ℝ (!₂[2 * a * L + 4 * b * L - 2 * L, 2 * a * L - 2 * b * L - 2 * L, -4 * a * L - 2 * b * L + 4 * L] : Space) (!₂[L + 1, L - 1, L] : Space) + (0) = 6 * b * L ∧ (0:ℝ) = 0
      exact ⟨by rw [x_inner]; ring, rfl⟩
    · show inner ℝ (!₂[-2 * a * L + 2 * b * L + 2 * L, 4 * a * L + 2 * b * L - 4 * L, -2 * a * L - 4 * b * L + 2 * L] : Space) (!₂[L + 1, L - 1, L] : Space) + (0) = -6 * a * L + 6 * L ∧ (0:ℝ) = 0
      exact ⟨by rw [x_inner]; ring, rfl⟩
    · show inner ℝ (!₂[2 * a * L - 2 * b * L + 2 * L, -4 * a * L - 2 * b * L + 2 * L, 2 * a * L + 4 * b * L - 4 * L] : Space) (!₂[L + 1, L - 1, L] : Space) + (-6 * a * L - 6 * b * L + 6 * L) = -6 * b * L + 6 * L ∧ (0:ℝ) < -6 * a * L - 6 * b * L + 6 * L
      exact ⟨by rw [x_inner]; ring, s6⟩
    · show inner ℝ (!₂[4 * a * L + 2 * b * L - 2 * L, -2 * a * L - 4 * b * L + 4 * L, -2 * a * L + 2 * b * L - 2 * L] : Space) (!₂[L + 1, L - 1, L] : Space) + (-6 * b * L + 6 * L) = 6 * a * L ∧ (0:ℝ) < -6 * b * L + 6 * L
      exact ⟨by rw [x_inner]; ring, s5⟩
    · show inner ℝ (!₂[-4 * a * L - 2 * b * L, 2 * a * L + 4 * b * L, 2 * a * L - 2 * b * L] : Space) (!₂[L + 1, L - 1, L] : Space) + (6 * a * L + 6 * b * L) = 0 ∧ (0:ℝ) < 6 * a * L + 6 * b * L
      exact ⟨by rw [x_inner]; ring, s8⟩
    · show inner ℝ (!₂[b - L, b - L, b + 2 * L] : Space) (!₂[L + 1, L, L - 1] : Space) + (3 * L) = 3 * b * L ∧ (0:ℝ) < 3 * L
      exact ⟨by rw [x_inner]; ring, s0⟩
    · show inner ℝ (!₂[-a - b + 2 * L + 1, -a - b - L + 1, -a - b - L + 1] : Space) (!₂[L + 1, L, L - 1] : Space) + (0) = -3 * a * L - 3 * b * L + 6 * L ∧ (0:ℝ) = 0
      exact ⟨by rw [x_inner]; ring, rfl⟩
    · show inner ℝ (!₂[a - L, a + 2 * L, a - L] : Space) (!₂[L + 1, L, L - 1] : Space) + (0) = 3 * a * L ∧ (0:ℝ) = 0
      exact ⟨by rw [x_inner]; ring, rfl⟩
    · show inner ℝ (!₂[-b - L, -b - L, -b + 2 * L] : Space) (!₂[L + 1, L, L - 1] : Space) + (6 * b * L + 3 * L) = 3 * b * L ∧ (0:ℝ) < 6 * b * L + 3 * L
      exact ⟨by rw [x_inner]; ring, s9⟩
    · show inner ℝ (!₂[a + b + 2 * L - 1, a + b - L - 1, a + b - L - 1] : Space) (!₂[L + 1, L, L - 1] : Space) + (-6 * a * L - 6 * b * L + 6 * L) = -3 * a * L - 3 * b * L + 6 * L ∧ (0:ℝ) < -6 * a * L - 6 * b * L + 6 * L
      exact ⟨by rw [x_inner]; ring, s6⟩
    · show inner ℝ (!₂[-a - L, -a + 2 * L, -a - L] : Space) (!₂[L + 1, L, L - 1] : Space) + (6 * a * L) = 3 * a * L ∧ (0:ℝ) < 6 * a * L
      exact ⟨by rw [x_inner]; ring, s3⟩
    · show inner ℝ (!₂[-2 * a * L - 4 * b * L, -2 * a * L + 2 * b * L, 4 * a * L + 2 * b * L] : Space) (!₂[L + 1, L, L - 1] : Space) + (6 * a * L + 6 * b * L) = 0 ∧ (0:ℝ) < 6 * a * L + 6 * b * L
      exact ⟨by rw [x_inner]; ring, s8⟩
    · show inner ℝ (!₂[2 * a * L + 4 * b * L - 2 * L, 2 * a * L - 2 * b * L - 2 * L, -4 * a * L - 2 * b * L + 4 * L] : Space) (!₂[L + 1, L, L - 1] : Space) + (-6 * a * L + 6 * L) = 6 * b * L ∧ (0:ℝ) < -6 * a * L + 6 * L
      exact ⟨by rw [x_inner]; ring, s4⟩
    · show inner ℝ (!₂[-2 * a * L + 2 * b * L + 2 * L, 4 * a * L + 2 * b * L - 4 * L, -2 * a * L - 4 * b * L + 2 * L] : Space) (!₂[L + 1, L, L - 1] : Space) + (-6 * a * L - 6 * b * L + 6 * L) = -6 * a * L + 6 * L ∧ (0:ℝ) < -6 * a * L - 6 * b * L + 6 * L
      exact ⟨by rw [x_inner]; ring, s6⟩
    · show inner ℝ (!₂[2 * a * L - 2 * b * L + 2 * L, -4 * a * L - 2 * b * L + 2 * L, 2 * a * L + 4 * b * L - 4 * L] : Space) (!₂[L + 1, L, L - 1] : Space) + (0) = -6 * b * L + 6 * L ∧ (0:ℝ) = 0
      exact ⟨by rw [x_inner]; ring, rfl⟩
    · show inner ℝ (!₂[4 * a * L + 2 * b * L - 2 * L, -2 * a * L - 4 * b * L + 4 * L, -2 * a * L + 2 * b * L - 2 * L] : Space) (!₂[L + 1, L, L - 1] : Space) + (0) = 6 * a * L ∧ (0:ℝ) = 0
      exact ⟨by rw [x_inner]; ring, rfl⟩
    · show inner ℝ (!₂[-4 * a * L - 2 * b * L, 2 * a * L + 4 * b * L, 2 * a * L - 2 * b * L] : Space) (!₂[L + 1, L, L - 1] : Space) + (6 * a * L) = 0 ∧ (0:ℝ) < 6 * a * L
      exact ⟨by rw [x_inner]; ring, s3⟩
    · show inner ℝ (!₂[b - L, b - L, b + 2 * L] : Space) (!₂[a, -a - b, b] : Space) + (0) = 3 * b * L ∧ (0:ℝ) = 0
      exact ⟨by rw [x_inner]; ring, rfl⟩
    · show inner ℝ (!₂[-a - b + 2 * L + 1, -a - b - L + 1, -a - b - L + 1] : Space) (!₂[a, -a - b, b] : Space) + (-6 * a * L - 3 * b * L + 6 * L) = -3 * a * L - 3 * b * L + 6 * L ∧ (0:ℝ) < -6 * a * L - 3 * b * L + 6 * L
      exact ⟨by rw [x_inner]; ring, s10⟩
    · show inner ℝ (!₂[a - L, a + 2 * L, a - L] : Space) (!₂[a, -a - b, b] : Space) + (6 * a * L + 3 * b * L) = 3 * a * L ∧ (0:ℝ) < 6 * a * L + 3 * b * L
      exact ⟨by rw [x_inner]; ring, s11⟩
    · show inner ℝ (!₂[-b - L, -b - L, -b + 2 * L] : Space) (!₂[a, -a - b, b] : Space) + (0) = 3 * b * L ∧ (0:ℝ) = 0
      exact ⟨by rw [x_inner]; ring, rfl⟩
    · show inner ℝ (!₂[a + b + 2 * L - 1, a + b - L - 1, a + b - L - 1] : Space) (!₂[a, -a - b, b] : Space) + (-6 * a * L - 3 * b * L + 6 * L) = -3 * a * L - 3 * b * L + 6 * L ∧ (0:ℝ) < -6 * a * L - 3 * b * L + 6 * L
      exact ⟨by rw [x_inner]; ring, s10⟩
    · show inner ℝ (!₂[-a - L, -a + 2 * L, -a - L] : Space) (!₂[a, -a - b, b] : Space) + (6 * a * L + 3 * b * L) = 3 * a * L ∧ (0:ℝ) < 6 * a * L + 3 * b * L
      exact ⟨by rw [x_inner]; ring, s11⟩
    · show inner ℝ (!₂[-2 * a * L - 4 * b * L, -2 * a * L + 2 * b * L, 4 * a * L + 2 * b * L] : Space) (!₂[a, -a - b, b] : Space) + (0) = 0 ∧ (0:ℝ) = 0
      exact ⟨by rw [x_inner]; ring, rfl⟩
    · show inner ℝ (!₂[2 * a * L + 4 * b * L - 2 * L, 2 * a * L - 2 * b * L - 2 * L, -4 * a * L - 2 * b * L + 4 * L] : Space) (!₂[a, -a - b, b] : Space) + (0) = 6 * b * L ∧ (0:ℝ) = 0
      exact ⟨by rw [x_inner]; ring, rfl⟩
    · show inner ℝ (!₂[-2 * a * L + 2 * b * L + 2 * L, 4 * a * L + 2 * b * L - 4 * L, -2 * a * L - 4 * b * L + 2 * L] : Space) (!₂[a, -a - b, b] : Space) + (6 * a ^ 2 * L + 6 * a * b * L - 12 * a * L + 6 * b ^ 2 * L - 6 * b * L + 6 * L) = -6 * a * L + 6 * L ∧ (0:ℝ) < 6 * a ^ 2 * L + 6 * a * b * L - 12 * a * L + 6 * b ^ 2 * L - 6 * b * L + 6 * L
      exact ⟨by rw [x_inner]; ring, s12⟩
    · show inner ℝ (!₂[2 * a * L - 2 * b * L + 2 * L, -4 * a * L - 2 * b * L + 2 * L, 2 * a * L + 4 * b * L - 4 * L] : Space) (!₂[a, -a - b, b] : Space) + (-6 * a ^ 2 * L - 6 * a * b * L - 6 * b ^ 2 * L + 6 * L) = -6 * b * L + 6 * L ∧ (0:ℝ) < -6 * a ^ 2 * L - 6 * a * b * L - 6 * b ^ 2 * L + 6 * L
      exact ⟨by rw [x_inner]; ring, s13⟩
    · show inner ℝ (!₂[4 * a * L + 2 * b * L - 2 * L, -2 * a * L - 4 * b * L + 4 * L, -2 * a * L + 2 * b * L - 2 * L] : Space) (!₂[a, -a - b, b] : Space) + (-6 * a ^ 2 * L - 6 * a * b * L + 12 * a * L - 6 * b ^ 2 * L + 6 * b * L) = 6 * a * L ∧ (0:ℝ) < -6 * a ^ 2 * L - 6 * a * b * L + 12 * a * L - 6 * b ^ 2 * L + 6 * b * L
      exact ⟨by rw [x_inner]; ring, s14⟩
    · show inner ℝ (!₂[-4 * a * L - 2 * b * L, 2 * a * L + 4 * b * L, 2 * a * L - 2 * b * L] : Space) (!₂[a, -a - b, b] : Space) + (6 * a ^ 2 * L + 6 * a * b * L + 6 * b ^ 2 * L) = 0 ∧ (0:ℝ) < 6 * a ^ 2 * L + 6 * a * b * L + 6 * b ^ 2 * L
      exact ⟨by rw [x_inner]; ring, s15⟩
    · show inner ℝ (!₂[b - L, b - L, b + 2 * L] : Space) (!₂[-a - b + 2, b - 1, a - 1] : Space) + (-3 * a * L + 3 * b * L + 3 * L) = 3 * b * L ∧ (0:ℝ) < -3 * a * L + 3 * b * L + 3 * L
      exact ⟨by rw [x_inner]; ring, s16⟩
    · show inner ℝ (!₂[-a - b + 2 * L + 1, -a - b - L + 1, -a - b - L + 1] : Space) (!₂[-a - b + 2, b - 1, a - 1] : Space) + (0) = -3 * a * L - 3 * b * L + 6 * L ∧ (0:ℝ) = 0
      exact ⟨by rw [x_inner]; ring, rfl⟩
    · show inner ℝ (!₂[a - L, a + 2 * L, a - L] : Space) (!₂[-a - b + 2, b - 1, a - 1] : Space) + (3 * a * L - 3 * b * L + 3 * L) = 3 * a * L ∧ (0:ℝ) < 3 * a * L - 3 * b * L + 3 * L
      exact ⟨by rw [x_inner]; ring, s17⟩
    · show inner ℝ (!₂[-b - L, -b - L, -b + 2 * L] : Space) (!₂[-a - b + 2, b - 1, a - 1] : Space) + (-3 * a * L + 3 * b * L + 3 * L) = 3 * b * L ∧ (0:ℝ) < -3 * a * L + 3 * b * L + 3 * L
      exact ⟨by rw [x_inner]; ring, s16⟩
    · show inner ℝ (!₂[a + b + 2 * L - 1, a + b - L - 1, a + b - L - 1] : Space) (!₂[-a - b + 2, b - 1, a - 1] : Space) + (0) = -3 * a * L - 3 * b * L + 6 * L ∧ (0:ℝ) = 0
      exact ⟨by rw [x_inner]; ring, rfl⟩
    · show inner ℝ (!₂[-a - L, -a + 2 * L, -a - L] : Space) (!₂[-a - b + 2, b - 1, a - 1] : Space) + (3 * a * L - 3 * b * L + 3 * L) = 3 * a * L ∧ (0:ℝ) < 3 * a * L - 3 * b * L + 3 * L
      exact ⟨by rw [x_inner]; ring, s17⟩
    · show inner ℝ (!₂[-2 * a * L - 4 * b * L, -2 * a * L + 2 * b * L, 4 * a * L + 2 * b * L] : Space) (!₂[-a - b + 2, b - 1, a - 1] : Space) + (-6 * a ^ 2 * L - 6 * a * b * L + 6 * a * L - 6 * b ^ 2 * L + 12 * b * L) = 0 ∧ (0:ℝ) < -6 * a ^ 2 * L - 6 * a * b * L + 6 * a * L - 6 * b ^ 2 * L + 12 * b * L
      exact ⟨by rw [x_inner]; ring, s18⟩
    · show inner ℝ (!₂[2 * a * L + 4 * b * L - 2 * L, 2 * a * L - 2 * b * L - 2 * L, -4 * a * L - 2 * b * L + 4 * L] : Space) (!₂[-a - b + 2, b - 1, a - 1] : Space) + (6 * a ^ 2 * L + 6 * a * b * L - 12 * a * L + 6 * b ^ 2 * L - 6 * b * L + 6 * L) = 6 * b * L ∧ (0:ℝ) < 6 * a ^ 2 * L + 6 * a * b * L - 12 * a * L + 6 * b ^ 2 * L - 6 * b * L + 6 * L
      exact ⟨by rw [x_inner]; ring, s12⟩
    · show inner ℝ (!₂[-2 * a * L + 2 * b * L + 2 * L, 4 * a * L + 2 * b * L - 4 * L, -2 * a * L - 4 * b * L + 2 * L] : Space) (!₂[-a - b + 2, b - 1, a - 1] : Space) + (0) = -6 * a * L + 6 * L ∧ (0:ℝ) = 0
      exact ⟨by rw [x_inner]; ring, rfl⟩
    · show inner ℝ (!₂[2 * a * L - 2 * b * L + 2 * L, -4 * a * L - 2 * b * L + 2 * L, 2 * a * L + 4 * b * L - 4 * L] : Space) (!₂[-a - b + 2, b - 1, a - 1] : Space) + (0) = -6 * b * L + 6 * L ∧ (0:ℝ) = 0
      exact ⟨by rw [x_inner]; ring, rfl⟩
    · show inner ℝ (!₂[4 * a * L + 2 * b * L - 2 * L, -2 * a * L - 4 * b * L + 4 * L, -2 * a * L + 2 * b * L - 2 * L] : Space) (!₂[-a - b + 2, b - 1, a - 1] : Space) + (6 * a ^ 2 * L + 6 * a * b * L - 6 * a * L + 6 * b ^ 2 * L - 12 * b * L + 6 * L) = 6 * a * L ∧ (0:ℝ) < 6 * a ^ 2 * L + 6 * a * b * L - 6 * a * L + 6 * b ^ 2 * L - 12 * b * L + 6 * L
      exact ⟨by rw [x_inner]; ring, s19⟩
    · show inner ℝ (!₂[-4 * a * L - 2 * b * L, 2 * a * L + 4 * b * L, 2 * a * L - 2 * b * L] : Space) (!₂[-a - b + 2, b - 1, a - 1] : Space) + (-6 * a ^ 2 * L - 6 * a * b * L + 12 * a * L - 6 * b ^ 2 * L + 6 * b * L) = 0 ∧ (0:ℝ) < -6 * a ^ 2 * L - 6 * a * b * L + 12 * a * L - 6 * b ^ 2 * L + 6 * b * L
      exact ⟨by rw [x_inner]; ring, s14⟩
    · show inner ℝ (!₂[b - L, b - L, b + 2 * L] : Space) (!₂[b, a, -a - b] : Space) + (3 * a * L + 6 * b * L) = 3 * b * L ∧ (0:ℝ) < 3 * a * L + 6 * b * L
      exact ⟨by rw [x_inner]; ring, s20⟩
    · show inner ℝ (!₂[-a - b + 2 * L + 1, -a - b - L + 1, -a - b - L + 1] : Space) (!₂[b, a, -a - b] : Space) + (-3 * a * L - 6 * b * L + 6 * L) = -3 * a * L - 3 * b * L + 6 * L ∧ (0:ℝ) < -3 * a * L - 6 * b * L + 6 * L
      exact ⟨by rw [x_inner]; ring, s21⟩
    · show inner ℝ (!₂[a - L, a + 2 * L, a - L] : Space) (!₂[b, a, -a - b] : Space) + (0) = 3 * a * L ∧ (0:ℝ) = 0
      exact ⟨by rw [x_inner]; ring, rfl⟩
    · show inner ℝ (!₂[-b - L, -b - L, -b + 2 * L] : Space) (!₂[b, a, -a - b] : Space) + (3 * a * L + 6 * b * L) = 3 * b * L ∧ (0:ℝ) < 3 * a * L + 6 * b * L
      exact ⟨by rw [x_inner]; ring, s20⟩
    · show inner ℝ (!₂[a + b + 2 * L - 1, a + b - L - 1, a + b - L - 1] : Space) (!₂[b, a, -a - b] : Space) + (-3 * a * L - 6 * b * L + 6 * L) = -3 * a * L - 3 * b * L + 6 * L ∧ (0:ℝ) < -3 * a * L - 6 * b * L + 6 * L
      exact ⟨by rw [x_inner]; ring, s21⟩
    · show inner ℝ (!₂[-a - L, -a + 2 * L, -a - L] : Space) (!₂[b, a, -a - b] : Space) + (0) = 3 * a * L ∧ (0:ℝ) = 0
      exact ⟨by rw [x_inner]; ring, rfl⟩
    · show inner ℝ (!₂[-2 * a * L - 4 * b * L, -2 * a * L + 2 * b * L, 4 * a * L + 2 * b * L] : Space) (!₂[b, a, -a - b] : Space) + (6 * a ^ 2 * L + 6 * a * b * L + 6 * b ^ 2 * L) = 0 ∧ (0:ℝ) < 6 * a ^ 2 * L + 6 * a * b * L + 6 * b ^ 2 * L
      exact ⟨by rw [x_inner]; ring, s15⟩
    · show inner ℝ (!₂[2 * a * L + 4 * b * L - 2 * L, 2 * a * L - 2 * b * L - 2 * L, -4 * a * L - 2 * b * L + 4 * L] : Space) (!₂[b, a, -a - b] : Space) + (-6 * a ^ 2 * L - 6 * a * b * L + 6 * a * L - 6 * b ^ 2 * L + 12 * b * L) = 6 * b * L ∧ (0:ℝ) < -6 * a ^ 2 * L - 6 * a * b * L + 6 * a * L - 6 * b ^ 2 * L + 12 * b * L
      exact ⟨by rw [x_inner]; ring, s18⟩
    · show inner ℝ (!₂[-2 * a * L + 2 * b * L + 2 * L, 4 * a * L + 2 * b * L - 4 * L, -2 * a * L - 4 * b * L + 2 * L] : Space) (!₂[b, a, -a - b] : Space) + (-6 * a ^ 2 * L - 6 * a * b * L - 6 * b ^ 2 * L + 6 * L) = -6 * a * L + 6 * L ∧ (0:ℝ) < -6 * a ^ 2 * L - 6 * a * b * L - 6 * b ^ 2 * L + 6 * L
      exact ⟨by rw [x_inner]; ring, s13⟩
    · show inner ℝ (!₂[2 * a * L - 2 * b * L + 2 * L, -4 * a * L - 2 * b * L + 2 * L, 2 * a * L + 4 * b * L - 4 * L] : Space) (!₂[b, a, -a - b] : Space) + (6 * a ^ 2 * L + 6 * a * b * L - 6 * a * L + 6 * b ^ 2 * L - 12 * b * L + 6 * L) = -6 * b * L + 6 * L ∧ (0:ℝ) < 6 * a ^ 2 * L + 6 * a * b * L - 6 * a * L + 6 * b ^ 2 * L - 12 * b * L + 6 * L
      exact ⟨by rw [x_inner]; ring, s19⟩
    · show inner ℝ (!₂[4 * a * L + 2 * b * L - 2 * L, -2 * a * L - 4 * b * L + 4 * L, -2 * a * L + 2 * b * L - 2 * L] : Space) (!₂[b, a, -a - b] : Space) + (0) = 6 * a * L ∧ (0:ℝ) = 0
      exact ⟨by rw [x_inner]; ring, rfl⟩
    · show inner ℝ (!₂[-4 * a * L - 2 * b * L, 2 * a * L + 4 * b * L, 2 * a * L - 2 * b * L] : Space) (!₂[b, a, -a - b] : Space) + (0) = 0 ∧ (0:ℝ) = 0
      exact ⟨by rw [x_inner]; ring, rfl⟩
    · show inner ℝ (!₂[b - L, b - L, b + 2 * L] : Space) (!₂[a + b + 2 * L, -a + 2 * L, -b + 2 * L] : Space) + (0) = 3 * b * L ∧ (0:ℝ) = 0
      exact ⟨by rw [x_inner]; ring, rfl⟩
    · show inner ℝ (!₂[-a - b + 2 * L + 1, -a - b - L + 1, -a - b - L + 1] : Space) (!₂[a + b + 2 * L, -a + 2 * L, -b + 2 * L] : Space) + (0) = -3 * a * L - 3 * b * L + 6 * L ∧ (0:ℝ) = 0
      exact ⟨by rw [x_inner]; ring, rfl⟩
    · show inner ℝ (!₂[a - L, a + 2 * L, a - L] : Space) (!₂[a + b + 2 * L, -a + 2 * L, -b + 2 * L] : Space) + (0) = 3 * a * L ∧ (0:ℝ) = 0
      exact ⟨by rw [x_inner]; ring, rfl⟩
    · show inner ℝ (!₂[-b - L, -b - L, -b + 2 * L] : Space) (!₂[a + b + 2 * L, -a + 2 * L, -b + 2 * L] : Space) + (12 * b * L) = 3 * b * L ∧ (0:ℝ) < 12 * b * L
      exact ⟨by rw [x_inner]; ring, s22⟩
    · show inner ℝ (!₂[a + b + 2 * L - 1, a + b - L - 1, a + b - L - 1] : Space) (!₂[a + b + 2 * L, -a + 2 * L, -b + 2 * L] : Space) + (-12 * a * L - 12 * b * L + 12 * L) = -3 * a * L - 3 * b * L + 6 * L ∧ (0:ℝ) < -12 * a * L - 12 * b * L + 12 * L
      exact ⟨by rw [x_inner]; ring, s23⟩
    · show inner ℝ (!₂[-a - L, -a + 2 * L, -a - L] : Space) (!₂[a + b + 2 * L, -a + 2 * L, -b + 2 * L] : Space) + (12 * a * L) = 3 * a * L ∧ (0:ℝ) < 12 * a * L
      exact ⟨by rw [x_inner]; ring, s24⟩
    · show inner ℝ (!₂[-2 * a * L - 4 * b * L, -2 * a * L + 2 * b * L, 4 * a * L + 2 * b * L] : Space) (!₂[a + b + 2 * L, -a + 2 * L, -b + 2 * L] : Space) + (12 * a * b * L + 6 * b ^ 2 * L) = 0 ∧ (0:ℝ) < 12 * a * b * L + 6 * b ^ 2 * L
      exact ⟨by rw [x_inner]; ring, s25⟩
    · show inner ℝ (!₂[2 * a * L + 4 * b * L - 2 * L, 2 * a * L - 2 * b * L - 2 * L, -4 * a * L - 2 * b * L + 4 * L] : Space) (!₂[a + b + 2 * L, -a + 2 * L, -b + 2 * L] : Space) + (-12 * a * b * L - 6 * b ^ 2 * L + 12 * b * L) = 6 * b * L ∧ (0:ℝ) < -12 * a * b * L - 6 * b ^ 2 * L + 12 * b * L
      exact ⟨by rw [x_inner]; ring, s26⟩
    · show inner ℝ (!₂[-2 * a * L + 2 * b * L + 2 * L, 4 * a * L + 2 * b * L - 4 * L, -2 * a * L - 4 * b * L + 2 * L] : Space) (!₂[a + b + 2 * L, -a + 2 * L, -b + 2 * L] : Space) + (6 * a ^ 2 * L - 12 * a * L - 6 * b ^ 2 * L + 6 * L) = -6 * a * L + 6 * L ∧ (0:ℝ) < 6 * a ^ 2 * L - 12 * a * L - 6 * b ^ 2 * L + 6 * L
      exact ⟨by rw [x_inner]; ring, s27⟩
    · show inner ℝ (!₂[2 * a * L - 2 * b * L + 2 * L, -4 * a * L - 2 * b * L + 2 * L, 2 * a * L + 4 * b * L - 4 * L] : Space) (!₂[a + b + 2 * L, -a + 2 * L, -b + 2 * L] : Space) + (-6 * a ^ 2 * L + 6 * b ^ 2 * L - 12 * b * L + 6 * L) = -6 * b * L + 6 * L ∧ (0:ℝ) < -6 * a ^ 2 * L + 6 * b ^ 2 * L - 12 * b * L + 6 * L
      exact ⟨by rw [x_inner]; ring, s28⟩
    · show inner ℝ (!₂[4 * a * L + 2 * b * L - 2 * L, -2 * a * L - 4 * b * L + 4 * L, -2 * a * L + 2 * b * L - 2 * L] : Space) (!₂[a + b + 2 * L, -a + 2 * L, -b + 2 * L] : Space) + (-6 * a ^ 2 * L - 12 * a * b * L + 12 * a * L) = 6 * a * L ∧ (0:ℝ) < -6 * a ^ 2 * L - 12 * a * b * L + 12 * a * L
      exact ⟨by rw [x_inner]; ring, s29⟩
    · show inner ℝ (!₂[-4 * a * L - 2 * b * L, 2 * a * L + 4 * b * L, 2 * a * L - 2 * b * L] : Space) (!₂[a + b + 2 * L, -a + 2 * L, -b + 2 * L] : Space) + (6 * a ^ 2 * L + 12 * a * b * L) = 0 ∧ (0:ℝ) < 6 * a ^ 2 * L + 12 * a * b * L
      exact ⟨by rw [x_inner]; ring, s30⟩
    · show inner ℝ (!₂[b - L, b - L, b + 2 * L] : Space) (!₂[-L, -L, -L] : Space) + (6 * b * L) = 3 * b * L ∧ (0:ℝ) < 6 * b * L
      exact ⟨by rw [x_inner]; ring, s1⟩
    · show inner ℝ (!₂[-a - b + 2 * L + 1, -a - b - L + 1, -a - b - L + 1] : Space) (!₂[-L, -L, -L] : Space) + (-6 * a * L - 6 * b * L + 9 * L) = -3 * a * L - 3 * b * L + 6 * L ∧ (0:ℝ) < -6 * a * L - 6 * b * L + 9 * L
      exact ⟨by rw [x_inner]; ring, s2⟩
    · show inner ℝ (!₂[a - L, a + 2 * L, a - L] : Space) (!₂[-L, -L, -L] : Space) + (6 * a * L) = 3 * a * L ∧ (0:ℝ) < 6 * a * L
      exact ⟨by rw [x_inner]; ring, s3⟩
    · show inner ℝ (!₂[-b - L, -b - L, -b + 2 * L] : Space) (!₂[-L, -L, -L] : Space) + (0) = 3 * b * L ∧ (0:ℝ) = 0
      exact ⟨by rw [x_inner]; ring, rfl⟩
    · show inner ℝ (!₂[a + b + 2 * L - 1, a + b - L - 1, a + b - L - 1] : Space) (!₂[-L, -L, -L] : Space) + (3 * L) = -3 * a * L - 3 * b * L + 6 * L ∧ (0:ℝ) < 3 * L
      exact ⟨by rw [x_inner]; ring, s0⟩
    · show inner ℝ (!₂[-a - L, -a + 2 * L, -a - L] : Space) (!₂[-L, -L, -L] : Space) + (0) = 3 * a * L ∧ (0:ℝ) = 0
      exact ⟨by rw [x_inner]; ring, rfl⟩
    · show inner ℝ (!₂[-2 * a * L - 4 * b * L, -2 * a * L + 2 * b * L, 4 * a * L + 2 * b * L] : Space) (!₂[-L, -L, -L] : Space) + (0) = 0 ∧ (0:ℝ) = 0
      exact ⟨by rw [x_inner]; ring, rfl⟩
    · show inner ℝ (!₂[2 * a * L + 4 * b * L - 2 * L, 2 * a * L - 2 * b * L - 2 * L, -4 * a * L - 2 * b * L + 4 * L] : Space) (!₂[-L, -L, -L] : Space) + (6 * b * L) = 6 * b * L ∧ (0:ℝ) < 6 * b * L
      exact ⟨by rw [x_inner]; ring, s1⟩
    · show inner ℝ (!₂[-2 * a * L + 2 * b * L + 2 * L, 4 * a * L + 2 * b * L - 4 * L, -2 * a * L - 4 * b * L + 2 * L] : Space) (!₂[-L, -L, -L] : Space) + (-6 * a * L + 6 * L) = -6 * a * L + 6 * L ∧ (0:ℝ) < -6 * a * L + 6 * L
      exact ⟨by rw [x_inner]; ring, s4⟩
    · show inner ℝ (!₂[2 * a * L - 2 * b * L + 2 * L, -4 * a * L - 2 * b * L + 2 * L, 2 * a * L + 4 * b * L - 4 * L] : Space) (!₂[-L, -L, -L] : Space) + (-6 * b * L + 6 * L) = -6 * b * L + 6 * L ∧ (0:ℝ) < -6 * b * L + 6 * L
      exact ⟨by rw [x_inner]; ring, s5⟩
    · show inner ℝ (!₂[4 * a * L + 2 * b * L - 2 * L, -2 * a * L - 4 * b * L + 4 * L, -2 * a * L + 2 * b * L - 2 * L] : Space) (!₂[-L, -L, -L] : Space) + (6 * a * L) = 6 * a * L ∧ (0:ℝ) < 6 * a * L
      exact ⟨by rw [x_inner]; ring, s3⟩
    · show inner ℝ (!₂[-4 * a * L - 2 * b * L, 2 * a * L + 4 * b * L, 2 * a * L - 2 * b * L] : Space) (!₂[-L, -L, -L] : Space) + (0) = 0 ∧ (0:ℝ) = 0
      exact ⟨by rw [x_inner]; ring, rfl⟩
    · show inner ℝ (!₂[b - L, b - L, b + 2 * L] : Space) (!₂[-L + 1, -L - 1, -L] : Space) + (6 * b * L) = 3 * b * L ∧ (0:ℝ) < 6 * b * L
      exact ⟨by rw [x_inner]; ring, s1⟩
    · show inner ℝ (!₂[-a - b + 2 * L + 1, -a - b - L + 1, -a - b - L + 1] : Space) (!₂[-L + 1, -L - 1, -L] : Space) + (-6 * a * L - 6 * b * L + 6 * L) = -3 * a * L - 3 * b * L + 6 * L ∧ (0:ℝ) < -6 * a * L - 6 * b * L + 6 * L
      exact ⟨by rw [x_inner]; ring, s6⟩
    · show inner ℝ (!₂[a - L, a + 2 * L, a - L] : Space) (!₂[-L + 1, -L - 1, -L] : Space) + (6 * a * L + 3 * L) = 3 * a * L ∧ (0:ℝ) < 6 * a * L + 3 * L
      exact ⟨by rw [x_inner]; ring, s7⟩
    · show inner ℝ (!₂[-b - L, -b - L, -b + 2 * L] : Space) (!₂[-L + 1, -L - 1, -L] : Space) + (0) = 3 * b * L ∧ (0:ℝ) = 0
      exact ⟨by rw [x_inner]; ring, rfl⟩
    · show inner ℝ (!₂[a + b + 2 * L - 1, a + b - L - 1, a + b - L - 1] : Space) (!₂[-L + 1, -L - 1, -L] : Space) + (0) = -3 * a * L - 3 * b * L + 6 * L ∧ (0:ℝ) = 0
      exact ⟨by rw [x_inner]; ring, rfl⟩
    · show inner ℝ (!₂[-a - L, -a + 2 * L, -a - L] : Space) (!₂[-L + 1, -L - 1, -L] : Space) + (3 * L) = 3 * a * L ∧ (0:ℝ) < 3 * L
      exact ⟨by rw [x_inner]; ring, s0⟩
    · show inner ℝ (!₂[-2 * a * L - 4 * b * L, -2 * a * L + 2 * b * L, 4 * a * L + 2 * b * L] : Space) (!₂[-L + 1, -L - 1, -L] : Space) + (6 * b * L) = 0 ∧ (0:ℝ) < 6 * b * L
      exact ⟨by rw [x_inner]; ring, s1⟩
    · show inner ℝ (!₂[2 * a * L + 4 * b * L - 2 * L, 2 * a * L - 2 * b * L - 2 * L, -4 * a * L - 2 * b * L + 4 * L] : Space) (!₂[-L + 1, -L - 1, -L] : Space) + (0) = 6 * b * L ∧ (0:ℝ) = 0
      exact ⟨by rw [x_inner]; ring, rfl⟩
    · show inner ℝ (!₂[-2 * a * L + 2 * b * L + 2 * L, 4 * a * L + 2 * b * L - 4 * L, -2 * a * L - 4 * b * L + 2 * L] : Space) (!₂[-L + 1, -L - 1, -L] : Space) + (0) = -6 * a * L + 6 * L ∧ (0:ℝ) = 0
      exact ⟨by rw [x_inner]; ring, rfl⟩
    · show inner ℝ (!₂[2 * a * L - 2 * b * L + 2 * L, -4 * a * L - 2 * b * L + 2 * L, 2 * a * L + 4 * b * L - 4 * L] : Space) (!₂[-L + 1, -L - 1, -L] : Space) + (-6 * a * L - 6 * b * L + 6 * L) = -6 * b * L + 6 * L ∧ (0:ℝ) < -6 * a * L - 6 * b * L + 6 * L
      exact ⟨by rw [x_inner]; ring, s6⟩
    · show inner ℝ (!₂[4 * a * L + 2 * b * L - 2 * L, -2 * a * L - 4 * b * L + 4 * L, -2 * a * L + 2 * b * L - 2 * L] : Space) (!₂[-L + 1, -L - 1, -L] : Space) + (-6 * b * L + 6 * L) = 6 * a * L ∧ (0:ℝ) < -6 * b * L + 6 * L
      exact ⟨by rw [x_inner]; ring, s5⟩
    · show inner ℝ (!₂[-4 * a * L - 2 * b * L, 2 * a * L + 4 * b * L, 2 * a * L - 2 * b * L] : Space) (!₂[-L + 1, -L - 1, -L] : Space) + (6 * a * L + 6 * b * L) = 0 ∧ (0:ℝ) < 6 * a * L + 6 * b * L
      exact ⟨by rw [x_inner]; ring, s8⟩
    · show inner ℝ (!₂[b - L, b - L, b + 2 * L] : Space) (!₂[-L + 1, -L, -L - 1] : Space) + (6 * b * L + 3 * L) = 3 * b * L ∧ (0:ℝ) < 6 * b * L + 3 * L
      exact ⟨by rw [x_inner]; ring, s9⟩
    · show inner ℝ (!₂[-a - b + 2 * L + 1, -a - b - L + 1, -a - b - L + 1] : Space) (!₂[-L + 1, -L, -L - 1] : Space) + (-6 * a * L - 6 * b * L + 6 * L) = -3 * a * L - 3 * b * L + 6 * L ∧ (0:ℝ) < -6 * a * L - 6 * b * L + 6 * L
      exact ⟨by rw [x_inner]; ring, s6⟩
    · show inner ℝ (!₂[a - L, a + 2 * L, a - L] : Space) (!₂[-L + 1, -L, -L - 1] : Space) + (6 * a * L) = 3 * a * L ∧ (0:ℝ) < 6 * a * L
      exact ⟨by rw [x_inner]; ring, s3⟩
    · show inner ℝ (!₂[-b - L, -b - L, -b + 2 * L] : Space) (!₂[-L + 1, -L, -L - 1] : Space) + (3 * L) = 3 * b * L ∧ (0:ℝ) < 3 * L
      exact ⟨by rw [x_inner]; ring, s0⟩
    · show inner ℝ (!₂[a + b + 2 * L - 1, a + b - L - 1, a + b - L - 1] : Space) (!₂[-L + 1, -L, -L - 1] : Space) + (0) = -3 * a * L - 3 * b * L + 6 * L ∧ (0:ℝ) = 0
      exact ⟨by rw [x_inner]; ring, rfl⟩
    · show inner ℝ (!₂[-a - L, -a + 2 * L, -a - L] : Space) (!₂[-L + 1, -L, -L - 1] : Space) + (0) = 3 * a * L ∧ (0:ℝ) = 0
      exact ⟨by rw [x_inner]; ring, rfl⟩
    · show inner ℝ (!₂[-2 * a * L - 4 * b * L, -2 * a * L + 2 * b * L, 4 * a * L + 2 * b * L] : Space) (!₂[-L + 1, -L, -L - 1] : Space) + (6 * a * L + 6 * b * L) = 0 ∧ (0:ℝ) < 6 * a * L + 6 * b * L
      exact ⟨by rw [x_inner]; ring, s8⟩
    · show inner ℝ (!₂[2 * a * L + 4 * b * L - 2 * L, 2 * a * L - 2 * b * L - 2 * L, -4 * a * L - 2 * b * L + 4 * L] : Space) (!₂[-L + 1, -L, -L - 1] : Space) + (-6 * a * L + 6 * L) = 6 * b * L ∧ (0:ℝ) < -6 * a * L + 6 * L
      exact ⟨by rw [x_inner]; ring, s4⟩
    · show inner ℝ (!₂[-2 * a * L + 2 * b * L + 2 * L, 4 * a * L + 2 * b * L - 4 * L, -2 * a * L - 4 * b * L + 2 * L] : Space) (!₂[-L + 1, -L, -L - 1] : Space) + (-6 * a * L - 6 * b * L + 6 * L) = -6 * a * L + 6 * L ∧ (0:ℝ) < -6 * a * L - 6 * b * L + 6 * L
      exact ⟨by rw [x_inner]; ring, s6⟩
    · show inner ℝ (!₂[2 * a * L - 2 * b * L + 2 * L, -4 * a * L - 2 * b * L + 2 * L, 2 * a * L + 4 * b * L - 4 * L] : Space) (!₂[-L + 1, -L, -L - 1] : Space) + (0) = -6 * b * L + 6 * L ∧ (0:ℝ) = 0
      exact ⟨by rw [x_inner]; ring, rfl⟩
    · show inner ℝ (!₂[4 * a * L + 2 * b * L - 2 * L, -2 * a * L - 4 * b * L + 4 * L, -2 * a * L + 2 * b * L - 2 * L] : Space) (!₂[-L + 1, -L, -L - 1] : Space) + (0) = 6 * a * L ∧ (0:ℝ) = 0
      exact ⟨by rw [x_inner]; ring, rfl⟩
    · show inner ℝ (!₂[-4 * a * L - 2 * b * L, 2 * a * L + 4 * b * L, 2 * a * L - 2 * b * L] : Space) (!₂[-L + 1, -L, -L - 1] : Space) + (6 * a * L) = 0 ∧ (0:ℝ) < 6 * a * L
      exact ⟨by rw [x_inner]; ring, s3⟩
    · show inner ℝ (!₂[b - L, b - L, b + 2 * L] : Space) (!₂[a + b - 2 * L, -a - 2 * L, -b - 2 * L] : Space) + (12 * b * L) = 3 * b * L ∧ (0:ℝ) < 12 * b * L
      exact ⟨by rw [x_inner]; ring, s22⟩
    · show inner ℝ (!₂[-a - b + 2 * L + 1, -a - b - L + 1, -a - b - L + 1] : Space) (!₂[a + b - 2 * L, -a - 2 * L, -b - 2 * L] : Space) + (-12 * a * L - 12 * b * L + 12 * L) = -3 * a * L - 3 * b * L + 6 * L ∧ (0:ℝ) < -12 * a * L - 12 * b * L + 12 * L
      exact ⟨by rw [x_inner]; ring, s23⟩
    · show inner ℝ (!₂[a - L, a + 2 * L, a - L] : Space) (!₂[a + b - 2 * L, -a - 2 * L, -b - 2 * L] : Space) + (12 * a * L) = 3 * a * L ∧ (0:ℝ) < 12 * a * L
      exact ⟨by rw [x_inner]; ring, s24⟩
    · show inner ℝ (!₂[-b - L, -b - L, -b + 2 * L] : Space) (!₂[a + b - 2 * L, -a - 2 * L, -b - 2 * L] : Space) + (0) = 3 * b * L ∧ (0:ℝ) = 0
      exact ⟨by rw [x_inner]; ring, rfl⟩
    · show inner ℝ (!₂[a + b + 2 * L - 1, a + b - L - 1, a + b - L - 1] : Space) (!₂[a + b - 2 * L, -a - 2 * L, -b - 2 * L] : Space) + (0) = -3 * a * L - 3 * b * L + 6 * L ∧ (0:ℝ) = 0
      exact ⟨by rw [x_inner]; ring, rfl⟩
    · show inner ℝ (!₂[-a - L, -a + 2 * L, -a - L] : Space) (!₂[a + b - 2 * L, -a - 2 * L, -b - 2 * L] : Space) + (0) = 3 * a * L ∧ (0:ℝ) = 0
      exact ⟨by rw [x_inner]; ring, rfl⟩
    · show inner ℝ (!₂[-2 * a * L - 4 * b * L, -2 * a * L + 2 * b * L, 4 * a * L + 2 * b * L] : Space) (!₂[a + b - 2 * L, -a - 2 * L, -b - 2 * L] : Space) + (12 * a * b * L + 6 * b ^ 2 * L) = 0 ∧ (0:ℝ) < 12 * a * b * L + 6 * b ^ 2 * L
      exact ⟨by rw [x_inner]; ring, s25⟩
    · show inner ℝ (!₂[2 * a * L + 4 * b * L - 2 * L, 2 * a * L - 2 * b * L - 2 * L, -4 * a * L - 2 * b * L + 4 * L] : Space) (!₂[a + b - 2 * L, -a - 2 * L, -b - 2 * L] : Space) + (-12 * a * b * L - 6 * b ^ 2 * L + 12 * b * L) = 6 * b * L ∧ (0:ℝ) < -12 * a * b * L - 6 * b ^ 2 * L + 12 * b * L
      exact ⟨by rw [x_inner]; ring, s26⟩
    · show inner ℝ (!₂[-2 * a * L + 2 * b * L + 2 * L, 4 * a * L + 2 * b * L - 4 * L, -2 * a * L - 4 * b * L + 2 * L] : Space) (!₂[a + b - 2 * L, -a - 2 * L, -b - 2 * L] : Space) + (6 * a ^ 2 * L - 12 * a * L - 6 * b ^ 2 * L + 6 * L) = -6 * a * L + 6 * L ∧ (0:ℝ) < 6 * a ^ 2 * L - 12 * a * L - 6 * b ^ 2 * L + 6 * L
      exact ⟨by rw [x_inner]; ring, s27⟩
    · show inner ℝ (!₂[2 * a * L - 2 * b * L + 2 * L, -4 * a * L - 2 * b * L + 2 * L, 2 * a * L + 4 * b * L - 4 * L] : Space) (!₂[a + b - 2 * L, -a - 2 * L, -b - 2 * L] : Space) + (-6 * a ^ 2 * L + 6 * b ^ 2 * L - 12 * b * L + 6 * L) = -6 * b * L + 6 * L ∧ (0:ℝ) < -6 * a ^ 2 * L + 6 * b ^ 2 * L - 12 * b * L + 6 * L
      exact ⟨by rw [x_inner]; ring, s28⟩
    · show inner ℝ (!₂[4 * a * L + 2 * b * L - 2 * L, -2 * a * L - 4 * b * L + 4 * L, -2 * a * L + 2 * b * L - 2 * L] : Space) (!₂[a + b - 2 * L, -a - 2 * L, -b - 2 * L] : Space) + (-6 * a ^ 2 * L - 12 * a * b * L + 12 * a * L) = 6 * a * L ∧ (0:ℝ) < -6 * a ^ 2 * L - 12 * a * b * L + 12 * a * L
      exact ⟨by rw [x_inner]; ring, s29⟩
    · show inner ℝ (!₂[-4 * a * L - 2 * b * L, 2 * a * L + 4 * b * L, 2 * a * L - 2 * b * L] : Space) (!₂[a + b - 2 * L, -a - 2 * L, -b - 2 * L] : Space) + (6 * a ^ 2 * L + 12 * a * b * L) = 0 ∧ (0:ℝ) < 6 * a ^ 2 * L + 12 * a * b * L
      exact ⟨by rw [x_inner]; ring, s30⟩

#print axioms cellX0_faceData

end XFam

end GoldbergRevisited
