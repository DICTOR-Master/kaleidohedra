module

public import GoldbergRevisited.HexaBasic
public import GoldbergRevisited.Transfer

@[expose] public section

/-!
# Goldberg's 8-XXX (a quarter of the regular hexagonal prism by volume) fills space

M. Goldberg, "On the space-filling octahedra", Geom. Dedicata 10 (1981) 323-335: 8-XXX, F50, 18 edges, 3113-(12),
"1/4 of regular hexagonal prism"; the text gives no construction. The piece is rebuilt from his drawing (p. 334).

Regular hexagon of side 1 with a vertex up, axis `x`. The piece lies in the half `y ≥ 0` of the column, under the
ridge `z ≤ min (m (x - L/4), m (3L/4 - x))`, `m = -4 z₉ / L`, between `x = 0` and `x = L`; here `z₉ = -3/4`, the member
read from the drawing (the drawn ratio of the strip on the right face, `(L - 2 x₃)/(L - 2 x₁₁) = 1/5`). Corners:
`B = (0, 0, -1)` and `(L, 0, -1)` (the whole bottom edge), the end triangles with `(0, 0, -3/4)`, `(0, √3/4, -3/4)`
and their mirror images at `x = L`, `(L/12, √3/2, -1/2)`, `(11L/12, √3/2, -1/2)` on the lower right edge,
`(5L/12, √3/2, 1/2)`, `(7L/12, √3/2, 1/2)` on the upper right edge, and the ridge `(L/2, 0, 3/4)`, `(L/2, √3/4, 3/4)`.

Tiling: the piece, its mirror image in `y = 0`, and both turned upside down (`z ↦ -z`) and moved by `L/2` along the
axis, with the lattice `(L, 0, 0)`, `(0, √3, 0)`, `(0, √3/2, 3/2)`: four copies per period of the column, so the piece
has a quarter of the volume of the hexagonal prism of length `L`. The certificate (`x30Cert`) is in the frame
`(x, y, z) ↦ (L x, √3 y, z)`; its motions are diagonal, so `Cert.tiles_conj` carries the tiling to every length
`L > 0`.
-/

namespace GoldbergRevisited

open Set

/-- the corners -/
def x30Corners : List Q3 := [![0, 0, -1], ![1, 0, -1], ![0, 0, -3 / 4], ![1, 0, -3 / 4], ![0, 1 / 4, -3 / 4], ![1, 1 / 4, -3 / 4], ![1 / 12, 1 / 2, -1 / 2], ![11 / 12, 1 / 2, -1 / 2], ![5 / 12, 1 / 2, 1 / 2], ![7 / 12, 1 / 2, 1 / 2], ![1 / 2, 0, 3 / 4], ![1 / 2, 1 / 4, 3 / 4]]

/-- the 4 placed copies -/
def x30Mots : Fin 4 → Mot := ![
  ⟨![![1, 0, 0], ![0, 1, 0], ![0, 0, 1]], ![0, 0, 0]⟩,
  ⟨![![1, 0, 0], ![0, -1, 0], ![0, 0, 1]], ![0, 0, 0]⟩,
  ⟨![![1, 0, 0], ![0, 1, 0], ![0, 0, -1]], ![1 / 2, 0, 0]⟩,
  ⟨![![1, 0, 0], ![0, -1, 0], ![0, 0, -1]], ![1 / 2, 0, 0]⟩]

/-- the candidate normals -/
def x30Normals : List Q3 :=
  [![0, 1, 0], ![1, -2, 0], ![3, 0, 1], ![1, 2, 0], ![3, 0, -1], ![0, 3, 1], ![7, 0, -2], ![6, -5, 0], ![6, 1, -2], ![6, 5, 0], ![0, 3, -1], ![1, 0, -4], ![1, 0, 4], ![6, 1, 2], ![6, 13, -24], ![6, -1, -2], ![7, 0, 2], ![6, 13, 24], ![1, 0, 0], ![0, 1, 1], ![0, 1, -1], ![6, 1, 0], ![6, -13, -24], ![6, -13, 24], ![6, 65, 24], ![6, 65, -24], ![6, -1, 0], ![6, -65, -24], ![6, -13, -2], ![6, -1, 2], ![6, -65, 24], ![1, 26, -4], ![6, -13, 2], ![6, 13, 2], ![24, 1, -7], ![24, -13, -5], ![6, 2, -3], ![24, -1, -7], ![1, -26, -4], ![24, 13, -5], ![6, -2, -3], ![24, 1, 7], ![1, 26, 4], ![24, -13, 5], ![6, 2, 3], ![24, -1, 7], ![6, 13, -2], ![1, -26, 4], ![24, 13, 5], ![6, -2, 3]]

/-- the period basis -/
def x30Basis : Fin 3 → Q3 := ![![1, 0, 0], ![0, 1, 0], ![0, 1 / 2, 3 / 2]]

def x30Cert : Cert where
  corners := x30Corners
  m := 4
  mot := x30Mots
  basis := x30Basis
  reach := 1
  normals := x30Normals
  tets := [(0, 1, 5, 3), (0, 2, 10, 11), (0, 2, 11, 8), (0, 2, 8, 6), (0, 2, 6, 4), (0, 3, 5, 7), (0, 3, 7, 9), (0, 3, 9, 11), (0, 3, 11, 10), (0, 6, 8, 9), (0, 6, 9, 7), (0, 8, 11, 9)]


theorem x30Cert_check : x30Cert.check = true := by decide +kernel

theorem x30Cert_diag : ∀ k, (x30Cert.mot k).diagOK = true := by decide +kernel

/-- the frame `(x, y, z) ↦ (L x, √3 y, z)` -/
noncomputable def x30Map (L : ℝ) (hL : 0 < L) : Space ≃L[ℝ] Space :=
  diagE ![L, √3, 1] (by
    intro i
    fin_cases i
    · exact hL.ne'
    · exact (Real.sqrt_pos.mpr (by norm_num : (0 : ℝ) < 3)).ne'
    · exact one_ne_zero)

theorem x30Map_toSp (L : ℝ) (hL : 0 < L) (a b d : ℚ) :
    x30Map L hL (toSp ![a, b, d]) = !₂[L * a, √3 * b, d] := by
  rw [x30Map, diagE_apply]
  ext i
  fin_cases i <;> simp [diagL_apply, toSp]

/-- **Goldberg's 8-XXX**, rebuilt from his drawing: the member `z₉ = -3/4`, for the length `L` of the column -/
def goldberg8XXX (L : ℝ) : Set Space :=
  convexHull ℝ {!₂[0, 0, -1], !₂[L, 0, -1], !₂[0, 0, -3 / 4], !₂[L, 0, -3 / 4], !₂[0, √3 / 4, -3 / 4],
    !₂[L, √3 / 4, -3 / 4], !₂[L / 12, √3 / 2, -1 / 2], !₂[11 * L / 12, √3 / 2, -1 / 2], !₂[5 * L / 12, √3 / 2, 1 / 2],
    !₂[7 * L / 12, √3 / 2, 1 / 2], !₂[L / 2, 0, 3 / 4], !₂[L / 2, √3 / 4, 3 / 4]}

theorem x30Map_piece (L : ℝ) (hL : 0 < L) : x30Map L hL '' x30Cert.piece = goldberg8XXX L := by
  rw [Cert.piece, hullL, ← ContinuousLinearEquiv.coe_toLinearEquiv, ← LinearEquiv.coe_toLinearMap,
    LinearMap.image_convexHull, goldberg8XXX]
  congr 1
  simp only [LinearEquiv.coe_toLinearMap, ContinuousLinearEquiv.coe_toLinearEquiv, x30Cert, x30Corners,
    cornerSet_cons, cornerSet_nil, insert_empty_eq, image_insert_eq, image_singleton, x30Map_toSp]
  repeat' first | apply insert_eq_of | apply singleton_eq_of | apply pt3_eq
  all_goals (push_cast; ring)

/-- **8-XXX fills space** for every length `L > 0` of the column (member `z₉ = -3/4`) -/
theorem goldberg8XXX_fillsSpace (L : ℝ) (hL : 0 < L) : FillsSpace (goldberg8XXX L) := by
  have h := Cert.tiles_conj x30Cert_check (x30Map L hL) (fun k z => by
    rw [x30Map, diagE_apply, diagE_apply]
    exact Mot.linR_diagL _ (x30Cert_diag k) _ z)
  rw [x30Map_piece] at h
  exact ⟨_, _, h⟩

end GoldbergRevisited
