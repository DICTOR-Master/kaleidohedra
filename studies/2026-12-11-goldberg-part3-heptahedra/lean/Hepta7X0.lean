module

public import GoldbergRevisited.HexaXX

@[expose] public section

/-!
# Goldberg's 7-X-0 (ungulated pentagonal prism, F22, 14 edges): a reconstruction that fills space

M. Goldberg, On the space-filling heptahedra, Geom. Dedicata 7 (1978), table p. 176: "7-X-0, Ungulated pentagonal
prism, F22, 14 edges, ½ of pentagonal prism" (drawing only; no construction in the text).

**Our reconstruction.** The pentagon `(-s, 0)`, `(s, 0)`, `(2s, t)`, `(0, 3t)`, `(-2s, t)` has a mirror (`x = 0`) and two
parallel sides (Kershner type 1), but its walls are not parallel. The right prism of height `2u` over it has the half-turn
about the line `x = 0`, `z = u` (parallel to `y`); the plane through that axis and the corners `(-s, 0, 0)`, `(s, 0, 2u)`
halves it into two heptahedra with 9 corners, 14 edges, faces 3 pentagons, 1 quadrilateral, 3 triangles (computed
exactly; the face vector of Federico's F22). A plane through the same axis without corners gives 7-X (F20, 15 edges),
as for the house prism (`HeptaHex`).

**It fills space.** `x0Cert`: the piece, its half-turn and the point reflections of both in `(s, 2t, u)` (the prism and its
reflection form a centrally symmetric hexagonal prism) tile space by the lattice `(2s, 4t, 0)`, `(-3s, t, 0)`, `(0, 0, 2u)`;
the certificate is checked at `s = t = u = 1` (`decide +kernel`). All four motions are diagonal, so they commute with
`diag(s, t, u)`, and `Cert.tiles_conj` carries the tiling to every `s, t, u > 0`.
-/

namespace GoldbergRevisited

open Set

def x0Corners : List Q3 :=
  [![-1, 0, 0], ![-2, 1, 0], ![-1, 2, 0], ![1, 0, 2], ![-1, 0, 2], ![0, 3, 2], ![1, 2, 2], ![-2, 1, 2], ![0, 3, 1]]

def x0Mots : Fin 4 → Mot := ![
  ⟨![![1, 0, 0], ![0, 1, 0], ![0, 0, 1]], ![0, 0, 0]⟩,
  ⟨![![-1, 0, 0], ![0, 1, 0], ![0, 0, -1]], ![0, 0, 2]⟩,
  ⟨![![-1, 0, 0], ![0, -1, 0], ![0, 0, -1]], ![2, 4, 2]⟩,
  ⟨![![1, 0, 0], ![0, -1, 0], ![0, 0, 1]], ![2, 4, 0]⟩]

def x0Normals : List Q3 :=
  [![0, 0, 1], ![1, 1, 0], ![1, 0, -1], ![0, 1, 0], ![1, -1, 0], ![1, 3, -1], ![1, -3, 2], ![1, 1, -2], ![1, -1, 1], ![1, -1, 2], ![3, -1, 0], ![1, 1, -4], ![5, -3, 4], ![1, -3, -1], ![1, 3, 2], ![1, -1, -2], ![1, 1, 1], ![1, -1, -4], ![3, 1, 0], ![5, 3, 4]]

def x0Basis : Fin 3 → Q3 := ![![2, 4, 0], ![-3, 1, 0], ![0, 0, 2]]

def x0Cert : Cert where
  corners := x0Corners
  m := 4
  mot := x0Mots
  basis := x0Basis
  reach := 1
  normals := x0Normals
  tets := [(0, 7, 4, 3), (0, 7, 3, 6), (0, 7, 6, 5), (0, 8, 5, 6), (0, 8, 2, 1), (0, 8, 1, 7), (0, 8, 7, 5)]

/-- **the certificate checks** -/
theorem x0Cert_check : x0Cert.check = true := by decide +kernel

theorem x0Cert_diag : ∀ k, (x0Cert.mot k).diagOK = true := by decide +kernel

/-- **Goldberg's 7-X-0** (our reconstruction): the half of the right prism of height `2u` over the pentagon
`(-s, 0)`, `(s, 0)`, `(2s, t)`, `(0, 3t)`, `(-2s, t)` by the plane through its 2-fold axis and the corners `(-s, 0, 0)`,
`(s, 0, 2u)` -/
def goldberg7X0 (s t u : ℝ) : Set Space :=
  convexHull ℝ {!₂[-s, 0, 0], !₂[-(2 * s), t, 0], !₂[-s, 2 * t, 0], !₂[s, 0, 2 * u], !₂[-s, 0, 2 * u],
    !₂[0, 3 * t, 2 * u], !₂[s, 2 * t, 2 * u], !₂[-(2 * s), t, 2 * u], !₂[0, 3 * t, u]}

/-- the stretch `diag(s, t, u)` -/
noncomputable def x0Map (s t u : ℝ) (hs : 0 < s) (ht : 0 < t) (hu : 0 < u) : Space ≃L[ℝ] Space :=
  diagE ![s, t, u] (by
    intro i
    fin_cases i
    · exact hs.ne'
    · exact ht.ne'
    · exact hu.ne')

theorem x0Map_toSp (s t u : ℝ) (hs : 0 < s) (ht : 0 < t) (hu : 0 < u) (a b d : ℚ) :
    x0Map s t u hs ht hu (toSp ![a, b, d]) = !₂[s * a, t * b, u * d] := by
  rw [x0Map, diagE_apply]
  ext i
  fin_cases i <;> simp [diagL_apply, toSp]

theorem x0Map_piece (s t u : ℝ) (hs : 0 < s) (ht : 0 < t) (hu : 0 < u) :
    x0Map s t u hs ht hu '' x0Cert.piece = goldberg7X0 s t u := by
  rw [Cert.piece, hullL, ← ContinuousLinearEquiv.coe_toLinearEquiv, ← LinearEquiv.coe_toLinearMap,
    LinearMap.image_convexHull, goldberg7X0]
  congr 1
  simp only [LinearEquiv.coe_toLinearMap, ContinuousLinearEquiv.coe_toLinearEquiv, x0Cert, x0Corners,
    cornerSet_cons, cornerSet_nil, insert_empty_eq, image_insert_eq, image_singleton, x0Map_toSp]
  repeat' first | apply insert_eq_of | apply singleton_eq_of | apply pt3_eq
  all_goals (push_cast; ring)

/-- **every member of our 7-X-0 fills space** (`s, t, u > 0`; the reconstruction is ours, from Goldberg's drawing) -/
theorem goldberg7X0_fillsSpace (s t u : ℝ) (hs : 0 < s) (ht : 0 < t) (hu : 0 < u) :
    FillsSpace (goldberg7X0 s t u) := by
  have h := Cert.tiles_conj x0Cert_check (x0Map s t u hs ht hu) (fun k z => by
    rw [x0Map, diagE_apply, diagE_apply]
    exact Mot.linR_diagL _ (x0Cert_diag k) _ z)
  rw [x0Map_piece] at h
  exact ⟨_, _, h⟩

end GoldbergRevisited
