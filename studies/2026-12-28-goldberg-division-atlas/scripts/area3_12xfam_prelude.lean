import GoldbergRevisited.Hepta7XXIX
/-!
# Area 3 (29 Dec 2026): Goldberg's 12-X and 12-X-0 for every inner point P and every 0 ≤ d ≤ L

Written by `scripts/area3_gen_12xfam.py` of the atlas study (this file: the cell, the six motions, and every pair of copies
separated by a plane). Goldberg, Part VII: 12-X is the cell over the hexagon `E₁ O₁₂ E₂ O₂₃ E₃ O₃₁` (`O_ij` the mirror image of
the inner point `P` of the equilateral triangle in the side `E_i E_j`) between the heights `±(L + d w_k / p_k)` over the kite
`E_i P E_j O_ij` (`w` the barycentric coordinates, `p` those of `P`): 12 quadrilateral faces; `d = L` is the reduced 12-X-0.
Coordinates: layer normal `N = (1, 1, 1)`, `E₁ = 0`, `E₂ = (1, -1, 0)`, `E₃ = (1, 0, -1)`, `P = a E₂ + b E₃`; a point at
height `h` is moved by `h N`. Motions: the turns by 120 degrees about the axis through `E₁` (cyclic changes of the
coordinates) and the half-turn about the line `E₁E₂` at height `L`; lattice `(1, -2, 1)`, `(2, -1, -1)`, `4L (1, 1, 1)`.
With Claude (Anthropic).
-/
set_option linter.unusedVariables false
set_option linter.unusedTactic false
set_option linter.unreachableTactic false
namespace GoldbergRevisited
open Set MeasureTheory
open scoped Pointwise

theorem x_inner (n0 n1 n2 p q r : ℝ) :
    inner ℝ (!₂[n0, n1, n2] : Space) (!₂[p, q, r] : Space) = n0 * p + n1 * q + n2 * r := by
  rw [inner3]; simp

theorem ne_zero_of_sum {N : Space} (h : N 0 + N 1 + N 2 ≠ 0) : N ≠ 0 := by
  rintro rfl; simp at h

noncomputable def xM0 : Fin 3 → Fin 3 → ℝ := ![![1, 0, 0], ![0, 1, 0], ![0, 0, 1]]
noncomputable def xM1 : Fin 3 → Fin 3 → ℝ := ![![0, 0, 1], ![1, 0, 0], ![0, 1, 0]]
noncomputable def xM2 : Fin 3 → Fin 3 → ℝ := ![![0, 1, 0], ![0, 0, 1], ![1, 0, 0]]
noncomputable def xM3 : Fin 3 → Fin 3 → ℝ := ![![0, -1, 0], ![-1, 0, 0], ![0, 0, -1]]
noncomputable def xM4 : Fin 3 → Fin 3 → ℝ := ![![-1, 0, 0], ![0, 0, -1], ![0, -1, 0]]
noncomputable def xM5 : Fin 3 → Fin 3 → ℝ := ![![0, 0, -1], ![0, -1, 0], ![-1, 0, 0]]
theorem xM0_ortho : OrthoR xM0 := by unfold OrthoR; refine ⟨?_, ?_, ?_, ?_, ?_, ?_⟩ <;> simp [xM0]
theorem xM1_ortho : OrthoR xM1 := by unfold OrthoR; refine ⟨?_, ?_, ?_, ?_, ?_, ?_⟩ <;> simp [xM1]
theorem xM2_ortho : OrthoR xM2 := by unfold OrthoR; refine ⟨?_, ?_, ?_, ?_, ?_, ?_⟩ <;> simp [xM2]
theorem xM3_ortho : OrthoR xM3 := by unfold OrthoR; refine ⟨?_, ?_, ?_, ?_, ?_, ?_⟩ <;> simp [xM3]
theorem xM4_ortho : OrthoR xM4 := by unfold OrthoR; refine ⟨?_, ?_, ?_, ?_, ?_, ?_⟩ <;> simp [xM4]
theorem xM5_ortho : OrthoR xM5 := by unfold OrthoR; refine ⟨?_, ?_, ?_, ?_, ?_, ?_⟩ <;> simp [xM5]

section XFam
variable (a b L d : ℝ)

/-- the six motions: identity, the two turns about the axis through `E₁`, and the three followed by the half-turn about
the line `E₁E₂` at height `L` -/
noncomputable def xFam : Fin 6 → Space ≃ᵃⁱ[ℝ] Space :=
  ![isoR xM0 xM0_ortho !₂[0, 0, 0], isoR xM1 xM1_ortho !₂[0, 0, 0], isoR xM2 xM2_ortho !₂[0, 0, 0],
    isoR xM3 xM3_ortho !₂[2 * L, 2 * L, 2 * L], isoR xM4 xM4_ortho !₂[2 * L, 2 * L, 2 * L],
    isoR xM5 xM5_ortho !₂[2 * L, 2 * L, 2 * L]]

/-- the lattice -/
noncomputable def xB : Fin 3 → Space := ![!₂[1, -2, 1], !₂[2, -1, -1], !₂[4 * L, 4 * L, 4 * L]]

/-- the lattice vector with coordinates `x0, x1, x2` -/
noncomputable def xT (x0 x1 x2 : ℝ) : Space := !₂[x0 + 2 * x1 + 4 * L * x2, -2 * x0 - x1 + 4 * L * x2, x0 - x1 + 4 * L * x2]

theorem xlat (x : Fin 3 → ℤ) : latR (xB L) x = xT L (x 0) (x 1) (x 2) := by
  ext i; fin_cases i <;> simp [latR, xB, xT, Fin.sum_univ_three] <;> ring

/-- a moved corner, for each of the six motions -/
theorem xmv0 (t0 t1 t2 p q r : ℝ) :
    (!₂[t0, t1, t2] : Space) + xFam L 0 !₂[p, q, r] = !₂[t0 + p, t1 + q, t2 + r] := by
  ext i; fin_cases i <;> simp [xFam, isoR_coord, xM0] <;> ring
theorem xmv1 (t0 t1 t2 p q r : ℝ) :
    (!₂[t0, t1, t2] : Space) + xFam L 1 !₂[p, q, r] = !₂[t0 + r, t1 + p, t2 + q] := by
  ext i; fin_cases i <;> simp [xFam, isoR_coord, xM1] <;> ring
theorem xmv2 (t0 t1 t2 p q r : ℝ) :
    (!₂[t0, t1, t2] : Space) + xFam L 2 !₂[p, q, r] = !₂[t0 + q, t1 + r, t2 + p] := by
  ext i; fin_cases i <;> simp [xFam, isoR_coord, xM2] <;> ring
theorem xmv3 (t0 t1 t2 p q r : ℝ) :
    (!₂[t0, t1, t2] : Space) + xFam L 3 !₂[p, q, r] = !₂[t0 + 2 * L - q, t1 + 2 * L - p, t2 + 2 * L - r] := by
  ext i; fin_cases i <;> simp [xFam, isoR_coord, xM3] <;> ring
theorem xmv4 (t0 t1 t2 p q r : ℝ) :
    (!₂[t0, t1, t2] : Space) + xFam L 4 !₂[p, q, r] = !₂[t0 + 2 * L - p, t1 + 2 * L - r, t2 + 2 * L - q] := by
  ext i; fin_cases i <;> simp [xFam, isoR_coord, xM4] <;> ring
theorem xmv5 (t0 t1 t2 p q r : ℝ) :
    (!₂[t0, t1, t2] : Space) + xFam L 5 !₂[p, q, r] = !₂[t0 + 2 * L - r, t1 + 2 * L - q, t2 + 2 * L - p] := by
  ext i; fin_cases i <;> simp [xFam, isoR_coord, xM5] <;> ring

/-- the six motions in coordinates -/
theorem xap0 (w : Space) : xFam L 0 w = !₂[w 0, w 1, w 2] := by
  ext i; fin_cases i <;> simp [xFam, isoR_coord, xM0] <;> ring
theorem xap1 (w : Space) : xFam L 1 w = !₂[w 2, w 0, w 1] := by
  ext i; fin_cases i <;> simp [xFam, isoR_coord, xM1] <;> ring
theorem xap2 (w : Space) : xFam L 2 w = !₂[w 1, w 2, w 0] := by
  ext i; fin_cases i <;> simp [xFam, isoR_coord, xM2] <;> ring
theorem xap3 (w : Space) : xFam L 3 w = !₂[2 * L - w 1, 2 * L - w 0, 2 * L - w 2] := by
  ext i; fin_cases i <;> simp [xFam, isoR_coord, xM3] <;> ring
theorem xap4 (w : Space) : xFam L 4 w = !₂[2 * L - w 0, 2 * L - w 2, 2 * L - w 1] := by
  ext i; fin_cases i <;> simp [xFam, isoR_coord, xM4] <;> ring
theorem xap5 (w : Space) : xFam L 5 w = !₂[2 * L - w 2, 2 * L - w 1, 2 * L - w 0] := by
  ext i; fin_cases i <;> simp [xFam, isoR_coord, xM5] <;> ring

