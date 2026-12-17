module

public import GoldbergRevisited.Hepta7XXXII
public import GoldbergRevisited.P4CapHalves

@[expose] public section

/-!
# The pencil cube fills space; Goldberg's 8-XII (its quarters) and 8-XXXV (its halves) fill space

M. Goldberg, "On the space-filling octahedra", Geom. Dedicata 10 (1981) 323-335: 8-XII, one-quarter of the pencil cube, and
8-XXXV, one-half of the pencil cube. The pencil cube (Goldberg's 12-I, "On the space-filling enneahedra", Geom. Dedicata 12
(1982)): the cube `[-1, 1]³` with square pyramids to `(0, 0, ±2)`, F12, 20 edges.

* `pencil_fillsSpace`: three pencil cubes to four cubes. Part III's certificate of the half pencil cube (`Hepta7XXXII.lean`,
  twelve copies per `4ℤ³`) places the halves in pairs `(M, t)`, `(-M, t)`, each pair one pencil cube; the six pencil cubes so
  placed are a certificate of their own (`pcCert`, checked by `decide +kernel`; generated and simulated exactly by
  `scripts/gen_pc.py` of the Part IV study).
* `goldberg8XXXV_fillsSpace`: the half-turn about the `x`-axis maps the pencil cube onto itself and exchanges the two sides of
  every plane through that axis (`fillsSpace_half`). Goldberg's 8-XXXV is the plane `y = z` through two opposite edges of the top
  and bottom squares (F8, 13 edges, 26-52, exact in the Part IV study); the theorem holds for every plane through the axis.
* `goldberg8XII_fillsSpace`: the half `x ≤ 0` (half-turn about the `z`-axis), then its half `y ≤ 0` (the mirror `y ↦ -y`
  maps the half onto itself and exchanges the sides of `y = 0`). Goldberg's 8-XII (F8, 14 edges, 44-44, exact in the study).
-/

namespace GoldbergRevisited

open Set MeasureTheory

/-- the corners -/
def pcCorners : List Q3 := [![-1, -1, -1], ![-1, -1, 1], ![-1, 1, -1], ![-1, 1, 1], ![1, -1, -1], ![1, -1, 1], ![1, 1, -1], ![1, 1, 1], ![0, 0, -2], ![0, 0, 2]]

/-- the 6 placed copies -/
def pcMots : Fin 6 → Mot := ![
  ⟨![![0, 0, 1], ![1, 0, 0], ![0, 1, 0]], ![2, 0, 0]⟩,
  ⟨![![0, 0, 1], ![1, 0, 0], ![0, 1, 0]], ![0, 2, 2]⟩,
  ⟨![![0, 1, 0], ![0, 0, 1], ![1, 0, 0]], ![0, 2, 0]⟩,
  ⟨![![0, 1, 0], ![0, 0, 1], ![1, 0, 0]], ![2, 0, 2]⟩,
  ⟨![![1, 0, 0], ![0, 1, 0], ![0, 0, 1]], ![0, 0, 2]⟩,
  ⟨![![1, 0, 0], ![0, 1, 0], ![0, 0, 1]], ![2, 2, 0]⟩]

/-- the candidate normals -/
def pcNormals : List Q3 :=
  [![0, 1, 0], ![1, -1, 0], ![0, 0, 1], ![1, 0, -1], ![0, 1, -1], ![1, 1, 0], ![1, 0, 0], ![1, 0, 1], ![0, 1, 1], ![1, -2, -1], ![1, -1, -2], ![1, -1, 2], ![2, -1, 1], ![2, 1, -1], ![1, 2, -1]]

/-- the period basis -/
def pcBasis : Fin 3 → Q3 := ![![4, 0, 0], ![0, 4, 0], ![0, 0, 4]]

def pcCert : Cert where
  corners := pcCorners
  m := 6
  mot := pcMots
  basis := pcBasis
  reach := 1
  normals := pcNormals
  tets := [(0, 1, 9, 3), (0, 1, 5, 9), (0, 2, 3, 7), (0, 2, 7, 6), (0, 2, 6, 8), (0, 3, 9, 7), (0, 4, 6, 7), (0, 4, 7, 5), (0, 4, 8, 6), (0, 5, 7, 9)]

theorem pcCert_check : pcCert.check = true := by decide +kernel

/-- **the pencil cube** -/
def pencil : Set Space :=
  convexHull ℝ {!₂[-1, -1, -1], !₂[-1, -1, 1], !₂[-1, 1, -1], !₂[-1, 1, 1], !₂[1, -1, -1], !₂[1, -1, 1], !₂[1, 1, -1],
    !₂[1, 1, 1], !₂[0, 0, -2], !₂[0, 0, 2]}

theorem pcCert_piece : pcCert.piece = pencil := by
  rw [Cert.piece, hullL, pencil]
  congr 1
  simp only [pcCert, pcCorners, cornerSet_cons, cornerSet_nil, insert_empty_eq, toSp_lit]
  norm_num

/-- **the pencil cube fills space** -/
theorem pencil_fillsSpace : FillsSpace pencil := pcCert_piece ▸ Cert.fillsSpace pcCert_check

theorem isCompact_pencil : IsCompact pencil := by
  rw [pencil]; exact (Set.toFinite _).isCompact_convexHull (𝕜 := ℝ)

theorem convex_pencil : Convex ℝ pencil := convex_convexHull ℝ _

/-- the half-turn about the `x`-axis -/
def p4hTurnX : Fin 3 → Fin 3 → ℝ := ![![1, 0, 0], ![0, -1, 0], ![0, 0, -1]]

theorem p4hTurnX_ortho : OrthoR p4hTurnX := by
  simp only [OrthoR, p4hTurnX]; norm_num

noncomputable def p4sigX : Space ≃ᵃⁱ[ℝ] Space := isoR p4hTurnX p4hTurnX_ortho 0

theorem p4sigX_apply (z : Space) : p4sigX z = !₂[z 0, -z 1, -z 2] := by
  ext i; fin_cases i <;> simp [p4sigX, isoR_coord, p4hTurnX]

theorem p4sigX_pt (a b c : ℝ) : p4sigX !₂[a, b, c] = !₂[a, -b, -c] := by
  rw [p4sigX_apply]; ext i; fin_cases i <;> simp

theorem p4sigX_sigX (z : Space) : p4sigX (p4sigX z) = z := by
  rw [p4sigX_apply, p4sigX_apply]; ext i; fin_cases i <;> simp

/-- the mirror `y ↦ -y` -/
def p4mirY : Fin 3 → Fin 3 → ℝ := ![![1, 0, 0], ![0, -1, 0], ![0, 0, 1]]

theorem p4mirY_ortho : OrthoR p4mirY := by
  simp only [OrthoR, p4mirY]; norm_num

noncomputable def p4myY : Space ≃ᵃⁱ[ℝ] Space := isoR p4mirY p4mirY_ortho 0

theorem p4myY_apply (z : Space) : p4myY z = !₂[z 0, -z 1, z 2] := by
  ext i; fin_cases i <;> simp [p4myY, isoR_coord, p4mirY]

theorem p4myY_pt (a b c : ℝ) : p4myY !₂[a, b, c] = !₂[a, -b, c] := by
  rw [p4myY_apply]; ext i; fin_cases i <;> simp

theorem p4myY_myY (z : Space) : p4myY (p4myY z) = z := by
  rw [p4myY_apply, p4myY_apply]; ext i; fin_cases i <;> simp

theorem pencil_sub_of {f : Space ≃ᵃⁱ[ℝ] Space}
    (h : ∀ v ∈ ({!₂[-1, -1, -1], !₂[-1, -1, 1], !₂[-1, 1, -1], !₂[-1, 1, 1], !₂[1, -1, -1], !₂[1, -1, 1], !₂[1, 1, -1],
      !₂[1, 1, 1], !₂[0, 0, -2], !₂[0, 0, 2]} : Set Space), f v ∈ pencil) : f '' pencil ⊆ pencil := by
  rw [pencil, image_hull]
  apply convexHull_min _ (convex_convexHull ℝ _)
  rintro _ ⟨v, hv, rfl⟩
  exact h v hv

theorem p4sigX_pencil : p4sigX '' pencil ⊆ pencil := by
  refine pencil_sub_of fun v hv => ?_
  simp only [mem_insert_iff, mem_singleton_iff] at hv
  rw [pencil]; apply subset_convexHull
  rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [p4sigX_pt] <;> norm_num

theorem p4sigZ_pencil : p4sigZ '' pencil ⊆ pencil := by
  refine pencil_sub_of fun v hv => ?_
  simp only [mem_insert_iff, mem_singleton_iff] at hv
  rw [pencil]; apply subset_convexHull
  rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [p4sigZ_pt] <;> norm_num

theorem p4myY_pencil : p4myY '' pencil ⊆ pencil := by
  refine pencil_sub_of fun v hv => ?_
  simp only [mem_insert_iff, mem_singleton_iff] at hv
  rw [pencil]; apply subset_convexHull
  rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [p4myY_pt] <;> norm_num

/-- **every half of the pencil cube by a plane through the `x`-axis fills space** -/
theorem pencilHalfX_fillsSpace {a b : ℝ} (hn : ¬ (a = 0 ∧ b = 0)) :
    FillsSpace (pencil ∩ {z | inner ℝ (!₂[0, a, b] : Space) z ≤ 0}) := by
  refine fillsSpace_half pencil_fillsSpace isCompact_pencil convex_pencil p4sigX
    (image_eq_of_invol p4sigX_sigX p4sigX_pencil) p4sigX_sigX ?_ 0 ?_
  · intro h0; apply hn
    exact ⟨by simpa using congrArg (fun z : Space => z 1) h0, by simpa using congrArg (fun z : Space => z 2) h0⟩
  · intro z; simp [inner3, p4sigX_apply]; ring

/-- **Goldberg's 8-XXXV**: the half of the pencil cube by the plane `y = z` through two opposite edges of its squares -/
def goldberg8XXXV : Set Space := pencil ∩ {z | inner ℝ (!₂[0, 1, -1] : Space) z ≤ 0}

theorem goldberg8XXXV_fillsSpace : FillsSpace goldberg8XXXV :=
  pencilHalfX_fillsSpace (fun h => one_ne_zero h.1)

/-- the half `x ≤ 0` of the pencil cube -/
def pencilHalf : Set Space := pencil ∩ {z | inner ℝ (!₂[1, 0, 0] : Space) z ≤ 0}

theorem pencilHalf_fillsSpace : FillsSpace pencilHalf :=
  fillsSpace_half pencil_fillsSpace isCompact_pencil convex_pencil p4sigZ
    (image_eq_of_invol p4sigZ_sigZ p4sigZ_pencil) p4sigZ_sigZ (p4_ne_zero_ab (fun h => one_ne_zero h.1)) 0
    (p4sigZ_swap 1 0)

theorem p4myY_pencilHalf : p4myY '' pencilHalf ⊆ pencilHalf := by
  rintro _ ⟨z, ⟨hz, hx⟩, rfl⟩
  refine ⟨p4myY_pencil ⟨z, hz, rfl⟩, ?_⟩
  simp only [mem_setOf_eq, inner3, p4myY_apply] at hx ⊢
  simpa using hx

/-- **Goldberg's 8-XII**: the quarter `x ≤ 0`, `y ≤ 0` of the pencil cube -/
def goldberg8XII : Set Space := pencilHalf ∩ {z | inner ℝ (!₂[0, 1, 0] : Space) z ≤ 0}

theorem goldberg8XII_fillsSpace : FillsSpace goldberg8XII :=
  fillsSpace_half pencilHalf_fillsSpace
    (isCompact_pencil.inter_right (isClosed_le (by fun_prop) continuous_const))
    (convex_pencil.inter (convex_halfSpace_le (isLinearMap_inner _) 0)) p4myY
    (image_eq_of_invol p4myY_myY p4myY_pencilHalf) p4myY_myY
    (by intro h0; simpa using congrArg (fun z : Space => z 1) h0) 0
    (fun z => by simp [inner3, p4myY_apply])

end GoldbergRevisited
