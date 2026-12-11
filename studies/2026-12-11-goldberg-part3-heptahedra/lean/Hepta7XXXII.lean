module

public import GoldbergRevisited.HexaBasic
public import GoldbergRevisited.HeptaHalf
public import GoldbergRevisited.HeptaHex

@[expose] public section

/-!
# Goldberg's 7-XXXII (every member), 7-XXXIII and 7-XXXV: pieces of the pencil cube

M. Goldberg, "On the space-filling heptahedra", Geom. Dedicata 7 (1978), table: 7-XXXII "1/2 of pencil cube" (the 1980
family, deformed along x = y = z), 7-XXXIII "1/4 of pencil cube", 7-XXXV "1/4 of pencil cube". The pencil cube: the cube
`[-1, 1]³` with the apexes `(0, 0, ±2)`; six of them per period of `4ℤ³` tile space by cyclic permutations and
translations (as in the 5 Dec study).

* **7-XXXII**: `halfPencil`, the half `x + y ≤ 0` of the pencil cube (the plane through its 2-fold axis and two opposite
  pyramid edges). Each pencil cube is `halfPencil` and its point reflection in the centre, so the twelve motions are
  `±` permutation matrices (`scripts/gen_pencil.py`; certificate by `decide +kernel`). They commute with every stretch
  along `(1, 1, 1)` (`circL`, `Mot.circOK`), so `goldberg7XXXII lam`, the image of `halfPencil` under the stretch by `lam`
  along `x = y = z`, fills space for every `lam > 0` (`Cert.tiles_conj`).
* **7-XXXIII**: the half-turn `(x, y, z) ↦ (y, x, -z)` about the axis `(1, 1, 0)` maps `halfPencil` to itself and exchanges
  the two sides of every plane through that axis, so every such half fills space (`fillsSpace_half`; the member `lam = 1`).
* **7-XXXV**: the part `x ≥ 0`, `y ≤ z` of the pencil cube (halved midway between two parallel squares, then through the
  axis and two parallel edges); a single shape, one certificate (24 copies, motions read off the 5 Dec tiling,
  `scripts/gen5.py XXXV`).
-/

namespace GoldbergRevisited

open Set

def hpCorners : List Q3 :=
  [![-1, -1, -1], ![-1, -1, 1], ![-1, 1, -1], ![-1, 1, 1], ![1, -1, -1], ![1, -1, 1], ![0, 0, -2], ![0, 0, 2]]

def hpMots : Fin 12 → Mot := ![
  ⟨![![0, 0, 1], ![1, 0, 0], ![0, 1, 0]], ![2, 0, 0]⟩,
  ⟨![![0, 0, -1], ![-1, 0, 0], ![0, -1, 0]], ![2, 0, 0]⟩,
  ⟨![![0, 0, 1], ![1, 0, 0], ![0, 1, 0]], ![0, 2, 2]⟩,
  ⟨![![0, 0, -1], ![-1, 0, 0], ![0, -1, 0]], ![0, 2, 2]⟩,
  ⟨![![0, 1, 0], ![0, 0, 1], ![1, 0, 0]], ![0, 2, 0]⟩,
  ⟨![![0, -1, 0], ![0, 0, -1], ![-1, 0, 0]], ![0, 2, 0]⟩,
  ⟨![![0, 1, 0], ![0, 0, 1], ![1, 0, 0]], ![2, 0, 2]⟩,
  ⟨![![0, -1, 0], ![0, 0, -1], ![-1, 0, 0]], ![2, 0, 2]⟩,
  ⟨![![1, 0, 0], ![0, 1, 0], ![0, 0, 1]], ![0, 0, 2]⟩,
  ⟨![![-1, 0, 0], ![0, -1, 0], ![0, 0, -1]], ![0, 0, 2]⟩,
  ⟨![![1, 0, 0], ![0, 1, 0], ![0, 0, 1]], ![2, 2, 0]⟩,
  ⟨![![-1, 0, 0], ![0, -1, 0], ![0, 0, -1]], ![2, 2, 0]⟩]

def hpNormals : List Q3 :=
  [![0, 1, 0], ![0, 0, 1], ![1, 1, 0], ![1, 0, 1], ![1, -1, 0], ![1, 0, -1], ![0, 1, 1], ![1, 0, 0], ![0, 1, -1], ![1, -2, -1], ![1, -1, -2], ![1, 0, -3], ![1, -1, 2], ![2, -1, 1], ![3, -1, 0], ![2, 1, -1], ![0, 3, -1], ![1, 2, -1]]

def hpBasis : Fin 3 → Q3 := ![![4, 0, 0], ![0, 4, 0], ![0, 0, 4]]

def hpCert : Cert where
  corners := hpCorners
  m := 12
  mot := hpMots
  basis := hpBasis
  reach := 1
  normals := hpNormals
  tets := [(0, 3, 1, 7), (0, 7, 1, 5), (0, 4, 6, 2), (0, 4, 2, 3), (0, 4, 3, 7), (0, 4, 7, 5)]

theorem hpCert_check : hpCert.check = true := by decide +kernel

theorem hpCert_circ : ∀ k, (hpCert.mot k).circOK = true := by decide +kernel

/-- **the half pencil cube** (the member `lam = 1` of 7-XXXII) -/
def halfPencil : Set Space :=
  convexHull ℝ {!₂[-1, -1, -1], !₂[-1, -1, 1], !₂[-1, 1, -1], !₂[-1, 1, 1], !₂[1, -1, -1], !₂[1, -1, 1], !₂[0, 0, -2], !₂[0, 0, 2]}

theorem hpCert_piece : hpCert.piece = halfPencil := by
  rw [Cert.piece, hullL, halfPencil]
  congr 1
  simp only [hpCert, hpCorners, cornerSet_cons, cornerSet_nil, insert_empty_eq, toSp_lit]
  norm_num

theorem halfPencil_fillsSpace : FillsSpace halfPencil := hpCert_piece ▸ Cert.fillsSpace hpCert_check

/-- the stretch by `lam` along `(1, 1, 1)`: the circulant map with `r = (2 + lam)/3`, `s = (lam - 1)/3` -/
noncomputable def pcMap (lam : ℝ) (hl : 0 < lam) : Space ≃L[ℝ] Space :=
  circE ((2 + lam) / 3) ((lam - 1) / 3) (by intro h; linarith) (by intro h; linarith)

theorem pcMap_toSp (lam : ℝ) (hl : 0 < lam) (a b d : ℚ) :
    pcMap lam hl (toSp ![a, b, d]) = !₂[a + (lam - 1) / 3 * (a + b + d), b + (lam - 1) / 3 * (a + b + d),
      d + (lam - 1) / 3 * (a + b + d)] := by
  rw [pcMap, circE_apply]
  ext i
  fin_cases i <;> simp [circL_apply, toSp] <;> ring

/-- **Goldberg's 7-XXXII**: the half pencil cube stretched by `lam` along `x = y = z` -/
def goldberg7XXXII (lam : ℝ) : Set Space :=
  convexHull ℝ {!₂[-1 + (lam - 1) / 3 * (-1 + -1 + -1), -1 + (lam - 1) / 3 * (-1 + -1 + -1), -1 + (lam - 1) / 3 * (-1 + -1 + -1)], !₂[-1 + (lam - 1) / 3 * (-1 + -1 + 1), -1 + (lam - 1) / 3 * (-1 + -1 + 1), 1 + (lam - 1) / 3 * (-1 + -1 + 1)], !₂[-1 + (lam - 1) / 3 * (-1 + 1 + -1), 1 + (lam - 1) / 3 * (-1 + 1 + -1), -1 + (lam - 1) / 3 * (-1 + 1 + -1)], !₂[-1 + (lam - 1) / 3 * (-1 + 1 + 1), 1 + (lam - 1) / 3 * (-1 + 1 + 1), 1 + (lam - 1) / 3 * (-1 + 1 + 1)], !₂[1 + (lam - 1) / 3 * (1 + -1 + -1), -1 + (lam - 1) / 3 * (1 + -1 + -1), -1 + (lam - 1) / 3 * (1 + -1 + -1)], !₂[1 + (lam - 1) / 3 * (1 + -1 + 1), -1 + (lam - 1) / 3 * (1 + -1 + 1), 1 + (lam - 1) / 3 * (1 + -1 + 1)], !₂[0 + (lam - 1) / 3 * (0 + 0 + -2), 0 + (lam - 1) / 3 * (0 + 0 + -2), -2 + (lam - 1) / 3 * (0 + 0 + -2)], !₂[0 + (lam - 1) / 3 * (0 + 0 + 2), 0 + (lam - 1) / 3 * (0 + 0 + 2), 2 + (lam - 1) / 3 * (0 + 0 + 2)]}

theorem pcMap_piece (lam : ℝ) (hl : 0 < lam) : pcMap lam hl '' hpCert.piece = goldberg7XXXII lam := by
  rw [Cert.piece, hullL, ← ContinuousLinearEquiv.coe_toLinearEquiv, ← LinearEquiv.coe_toLinearMap,
    LinearMap.image_convexHull, goldberg7XXXII]
  congr 1
  simp only [LinearEquiv.coe_toLinearMap, ContinuousLinearEquiv.coe_toLinearEquiv, hpCert, hpCorners,
    cornerSet_cons, cornerSet_nil, insert_empty_eq, image_insert_eq, image_singleton, pcMap_toSp]
  repeat' first | apply insert_eq_of | apply singleton_eq_of | apply pt3_eq
  all_goals (push_cast; ring)

/-- **every member of 7-XXXII fills space** (`lam > 0`) -/
theorem goldberg7XXXII_fillsSpace (lam : ℝ) (hl : 0 < lam) : FillsSpace (goldberg7XXXII lam) := by
  have h := Cert.tiles_conj hpCert_check (pcMap lam hl) (fun k z => by
    rw [pcMap, circE_apply, circE_apply]
    exact Mot.linR_circL _ (hpCert_circ k) _ _ z)
  rw [pcMap_piece] at h
  exact ⟨_, _, h⟩

/-- the half-turn about the axis `(1, 1, 0)` -/
def hTurn110 : Fin 3 → Fin 3 → ℝ := ![![0, 1, 0], ![1, 0, 0], ![0, 0, -1]]

theorem hTurn110_ortho : OrthoR hTurn110 := by
  simp only [OrthoR, hTurn110]; norm_num

noncomputable def sig110 : Space ≃ᵃⁱ[ℝ] Space := isoR hTurn110 hTurn110_ortho 0

theorem sig110_apply (z : Space) : sig110 z = !₂[z 1, z 0, -z 2] := by
  ext i; fin_cases i <;> simp [sig110, isoR_coord, hTurn110]

theorem sig110_pt (a b c : ℝ) : sig110 !₂[a, b, c] = !₂[b, a, -c] := by
  rw [sig110_apply]; ext i; fin_cases i <;> simp

theorem sig110_sig110 (z : Space) : sig110 (sig110 z) = z := by
  rw [sig110_apply, sig110_apply]; ext i; fin_cases i <;> simp

theorem sig110_sub : sig110 '' halfPencil ⊆ halfPencil := by
  rw [halfPencil, image_hull]
  apply convexHull_min _ (convex_convexHull ℝ _)
  rintro _ ⟨v, hv, rfl⟩
  simp only [mem_insert_iff, mem_singleton_iff] at hv
  apply subset_convexHull
  rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [sig110_pt] <;> norm_num

/-- **every plane through the axis `(1, 1, 0)` halves the half pencil cube into space-fillers** -/
theorem halfPencil_half_fillsSpace {a b : ℝ} (hn : ¬ (a = 0 ∧ b = 0)) :
    FillsSpace (halfPencil ∩ {z | inner ℝ (!₂[a, -a, b] : Space) z ≤ 0}) := by
  refine fillsSpace_half halfPencil_fillsSpace
    (by rw [halfPencil]; exact (Set.toFinite _).isCompact_convexHull (𝕜 := ℝ))
    (by rw [halfPencil]; exact convex_convexHull ℝ _) sig110 (image_eq_of_invol sig110_sig110 sig110_sub)
    sig110_sig110 ?_ 0 ?_
  · intro h0; apply hn
    exact ⟨by simpa using congrArg (fun z : Space => z 0) h0, by simpa using congrArg (fun z : Space => z 2) h0⟩
  · intro z; simp [inner3, sig110_apply]; ring

/-- **Goldberg's 7-XXXIII**: the half pencil cube cut by the plane through the axis `(1, 1, 0)` with normal
`(1, -1, t)` -/
def goldberg7XXXIII (t : ℝ) : Set Space := halfPencil ∩ {z | inner ℝ (!₂[1, -1, t] : Space) z ≤ 0}

theorem goldberg7XXXIII_fillsSpace (t : ℝ) : FillsSpace (goldberg7XXXIII t) := by
  have h := halfPencil_half_fillsSpace (a := 1) (b := t) (fun h => one_ne_zero h.1)
  simpa [goldberg7XXXIII] using h

def txxxvCorners : List Q3 :=
  [![1, -1, -1], ![0, -1, -1], ![1, -1, 1], ![0, -1, 1], ![1, 1, 1], ![0, 1, 1], ![0, 0, 2]]

def txxxvMots : Fin 24 → Mot := ![
  ⟨![![0, 0, 1], ![1, 0, 0], ![0, 1, 0]], ![2, 0, 0]⟩,
  ⟨![![0, 0, -1], ![1, 0, 0], ![0, -1, 0]], ![2, 0, 0]⟩,
  ⟨![![0, 0, 1], ![-1, 0, 0], ![0, -1, 0]], ![2, 0, 0]⟩,
  ⟨![![0, 0, -1], ![-1, 0, 0], ![0, 1, 0]], ![2, 0, 0]⟩,
  ⟨![![0, 0, 1], ![1, 0, 0], ![0, 1, 0]], ![0, 2, 2]⟩,
  ⟨![![0, 0, -1], ![1, 0, 0], ![0, -1, 0]], ![0, 2, 2]⟩,
  ⟨![![0, 0, 1], ![-1, 0, 0], ![0, -1, 0]], ![0, 2, 2]⟩,
  ⟨![![0, 0, -1], ![-1, 0, 0], ![0, 1, 0]], ![0, 2, 2]⟩,
  ⟨![![0, 1, 0], ![0, 0, 1], ![1, 0, 0]], ![0, 2, 0]⟩,
  ⟨![![0, -1, 0], ![0, 0, -1], ![1, 0, 0]], ![0, 2, 0]⟩,
  ⟨![![0, -1, 0], ![0, 0, 1], ![-1, 0, 0]], ![0, 2, 0]⟩,
  ⟨![![0, 1, 0], ![0, 0, -1], ![-1, 0, 0]], ![0, 2, 0]⟩,
  ⟨![![0, 1, 0], ![0, 0, 1], ![1, 0, 0]], ![2, 0, 2]⟩,
  ⟨![![0, -1, 0], ![0, 0, -1], ![1, 0, 0]], ![2, 0, 2]⟩,
  ⟨![![0, -1, 0], ![0, 0, 1], ![-1, 0, 0]], ![2, 0, 2]⟩,
  ⟨![![0, 1, 0], ![0, 0, -1], ![-1, 0, 0]], ![2, 0, 2]⟩,
  ⟨![![1, 0, 0], ![0, 1, 0], ![0, 0, 1]], ![0, 0, 2]⟩,
  ⟨![![1, 0, 0], ![0, -1, 0], ![0, 0, -1]], ![0, 0, 2]⟩,
  ⟨![![-1, 0, 0], ![0, -1, 0], ![0, 0, 1]], ![0, 0, 2]⟩,
  ⟨![![-1, 0, 0], ![0, 1, 0], ![0, 0, -1]], ![0, 0, 2]⟩,
  ⟨![![1, 0, 0], ![0, 1, 0], ![0, 0, 1]], ![2, 2, 0]⟩,
  ⟨![![1, 0, 0], ![0, -1, 0], ![0, 0, -1]], ![2, 2, 0]⟩,
  ⟨![![-1, 0, 0], ![0, -1, 0], ![0, 0, 1]], ![2, 2, 0]⟩,
  ⟨![![-1, 0, 0], ![0, 1, 0], ![0, 0, -1]], ![2, 2, 0]⟩]

def txxxvNormals : List Q3 :=
  [![0, 0, 1], ![1, 0, -1], ![0, 1, 0], ![1, 1, 0], ![1, 0, 1], ![1, -1, 0], ![1, 0, 0], ![0, 1, 1], ![0, 1, -1], ![1, 2, 0], ![1, 2, -1], ![1, 4, 1], ![1, -2, 0], ![1, -2, -1], ![1, -4, 1], ![1, -2, 1], ![1, -4, -1], ![1, 2, 1], ![1, 4, -1], ![0, 1, 2], ![1, -1, -2], ![1, 1, 4], ![0, 1, -2], ![1, -1, 2], ![1, 1, -4], ![1, 1, -2], ![1, -1, 4], ![1, 1, 2], ![1, -1, -4], ![2, 0, 1], ![2, -1, 1], ![4, 1, 1], ![2, 0, -1], ![2, 1, -1], ![4, -1, -1], ![2, -1, -1], ![4, 1, -1], ![2, 1, 1], ![4, -1, 1]]

def txxxvBasis : Fin 3 → Q3 := ![![4, 0, 0], ![0, 4, 0], ![0, 0, 4]]

def txxxvCert : Cert where
  corners := txxxvCorners
  m := 24
  mot := txxxvMots
  basis := txxxvBasis
  reach := 1
  normals := txxxvNormals
  tets := [(0, 5, 1, 3), (0, 5, 3, 6), (0, 3, 2, 6), (0, 6, 2, 4), (0, 6, 4, 5)]

theorem txxxvCert_rest : (txxxvCert.orthoOK && txxxvCert.normalsOK && txxxvCert.detOK && txxxvCert.tetsIdxOK &&
    txxxvCert.tetSepOK && txxxvCert.volOK) = true := by decide +kernel

theorem txxxvCert_reach0 : (txxxvCert.allCorners.all fun u => txxxvCert.allCorners.all fun w =>
    decide (dotQ (txxxvCert.dual 0) u - dotQ (txxxvCert.dual 0) w < ((txxxvCert.reach : ℚ) + 1) * txxxvCert.delta)) = true := by
  decide +kernel

theorem txxxvCert_reach1 : (txxxvCert.allCorners.all fun u => txxxvCert.allCorners.all fun w =>
    decide (dotQ (txxxvCert.dual 1) u - dotQ (txxxvCert.dual 1) w < ((txxxvCert.reach : ℚ) + 1) * txxxvCert.delta)) = true := by
  decide +kernel

theorem txxxvCert_reach2 : (txxxvCert.allCorners.all fun u => txxxvCert.allCorners.all fun w =>
    decide (dotQ (txxxvCert.dual 2) u - dotQ (txxxvCert.dual 2) w < ((txxxvCert.reach : ℚ) + 1) * txxxvCert.delta)) = true := by
  decide +kernel

theorem txxxvCert_row0 : txxxvCert.sepRow ⟨0, by decide⟩ = true := by decide +kernel

theorem txxxvCert_row1 : txxxvCert.sepRow ⟨1, by decide⟩ = true := by decide +kernel

theorem txxxvCert_row2 : txxxvCert.sepRow ⟨2, by decide⟩ = true := by decide +kernel

theorem txxxvCert_row3 : txxxvCert.sepRow ⟨3, by decide⟩ = true := by decide +kernel

theorem txxxvCert_row4 : txxxvCert.sepRow ⟨4, by decide⟩ = true := by decide +kernel

theorem txxxvCert_row5 : txxxvCert.sepRow ⟨5, by decide⟩ = true := by decide +kernel

theorem txxxvCert_row6 : txxxvCert.sepRow ⟨6, by decide⟩ = true := by decide +kernel

theorem txxxvCert_row7 : txxxvCert.sepRow ⟨7, by decide⟩ = true := by decide +kernel

theorem txxxvCert_row8 : txxxvCert.sepRow ⟨8, by decide⟩ = true := by decide +kernel

theorem txxxvCert_row9 : txxxvCert.sepRow ⟨9, by decide⟩ = true := by decide +kernel

theorem txxxvCert_row10 : txxxvCert.sepRow ⟨10, by decide⟩ = true := by decide +kernel

theorem txxxvCert_row11 : txxxvCert.sepRow ⟨11, by decide⟩ = true := by decide +kernel

theorem txxxvCert_row12 : txxxvCert.sepRow ⟨12, by decide⟩ = true := by decide +kernel

theorem txxxvCert_row13 : txxxvCert.sepRow ⟨13, by decide⟩ = true := by decide +kernel

theorem txxxvCert_row14 : txxxvCert.sepRow ⟨14, by decide⟩ = true := by decide +kernel

theorem txxxvCert_row15 : txxxvCert.sepRow ⟨15, by decide⟩ = true := by decide +kernel

theorem txxxvCert_row16 : txxxvCert.sepRow ⟨16, by decide⟩ = true := by decide +kernel

theorem txxxvCert_row17 : txxxvCert.sepRow ⟨17, by decide⟩ = true := by decide +kernel

theorem txxxvCert_row18 : txxxvCert.sepRow ⟨18, by decide⟩ = true := by decide +kernel

theorem txxxvCert_row19 : txxxvCert.sepRow ⟨19, by decide⟩ = true := by decide +kernel

theorem txxxvCert_row20 : txxxvCert.sepRow ⟨20, by decide⟩ = true := by decide +kernel

theorem txxxvCert_row21 : txxxvCert.sepRow ⟨21, by decide⟩ = true := by decide +kernel

theorem txxxvCert_row22 : txxxvCert.sepRow ⟨22, by decide⟩ = true := by decide +kernel

theorem txxxvCert_row23 : txxxvCert.sepRow ⟨23, by decide⟩ = true := by decide +kernel

theorem txxxvCert_check : txxxvCert.check = true :=
  Cert.check_of_parts txxxvCert_rest
    (Cert.reachOK_of fun r => by fin_cases r; exacts [txxxvCert_reach0, txxxvCert_reach1, txxxvCert_reach2])
    (fun ⟨i, hi⟩ => by
      have hi' : i < 24 := hi
      interval_cases i
      exacts [txxxvCert_row0, txxxvCert_row1, txxxvCert_row2, txxxvCert_row3, txxxvCert_row4, txxxvCert_row5, txxxvCert_row6, txxxvCert_row7, txxxvCert_row8, txxxvCert_row9, txxxvCert_row10, txxxvCert_row11, txxxvCert_row12, txxxvCert_row13, txxxvCert_row14, txxxvCert_row15, txxxvCert_row16, txxxvCert_row17, txxxvCert_row18, txxxvCert_row19, txxxvCert_row20, txxxvCert_row21, txxxvCert_row22, txxxvCert_row23])

/-- **Goldberg's 7-XXXV**: the part `x ≥ 0`, `y ≤ z` of the pencil cube (its corners) -/
def goldberg7XXXV : Set Space :=
  convexHull ℝ {!₂[1, -1, -1], !₂[0, -1, -1], !₂[1, -1, 1], !₂[0, -1, 1], !₂[1, 1, 1], !₂[0, 1, 1], !₂[0, 0, 2]}

theorem txxxvCert_piece : txxxvCert.piece = goldberg7XXXV := by
  rw [Cert.piece, hullL, goldberg7XXXV]
  congr 1
  simp only [txxxvCert, txxxvCorners, cornerSet_cons, cornerSet_nil, insert_empty_eq, toSp_lit]
  norm_num

theorem goldberg7XXXV_fillsSpace : FillsSpace goldberg7XXXV := txxxvCert_piece ▸ Cert.fillsSpace txxxvCert_check

end GoldbergRevisited
