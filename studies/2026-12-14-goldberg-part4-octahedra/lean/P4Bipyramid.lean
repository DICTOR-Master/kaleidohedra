module

public import GoldbergRevisited.HexaWedge
public import GoldbergRevisited.Hepta7XXXII
public import GoldbergRevisited.HeptaHalf

@[expose] public section

/-!
# Goldberg's 8-V (the stretched square bipyramid) and 8-XXIX (its halves) fill space

M. Goldberg, "On the space-filling octahedra", Geom. Dedicata 10 (1981) 323-335, Section 3: the cube divides into six square
pyramids from its centre; two pyramids of neighbouring cubes joined at their common square make a bipyramid, three per cube, and
the packing may be stretched along `x = y = z` (8-V); 8-XXIX is one-half of 8-V.

* `bipCert`: Part III's certificate of the bipyramid (`HexaWedge.lean`, `octCert`: square `(±1, ±1, 0)`, apexes `(0, 0, ±1)`,
  three copies per cell of `2ℤ³`), with the three copies placed by the cyclic permutations of the coordinates instead of
  quarter-turns (the bipyramid has both as symmetries, so the copies are the same sets). These motions commute with the stretch
  along `(1, 1, 1)` (`circOK`), so `Cert.tiles_conj` gives the stretched tiling (as Part III's 7-XXXII).
* `goldberg8V lam`: the image of the bipyramid under the stretch by `lam > 0` along `x = y = z` (`pcMap`, Part III).
* `goldberg8XXIX lam n`: its half by the plane through the centre with normal `n ≠ 0`; the point reflection `-id` maps the
  stretched bipyramid onto itself and exchanges the two sides (`fillsSpace_half`). Goldberg's 8-XXIX is the plane separating the
  corners of one face from those of the opposite face (F8, 15 edges, 1034-36, checked exactly in the Part IV study,
  `exact_v_xxix.py`); the theorem holds for every central plane.
-/

namespace GoldbergRevisited

open Set MeasureTheory

/-- the three copies placed by the cyclic permutations: along `z`; along `x` at `(1, 0, 1)`; along `y` at `(0, 1, 1)` -/
def bipMots : Fin 3 → Mot := ![
  ⟨![![1, 0, 0], ![0, 1, 0], ![0, 0, 1]], ![0, 0, 0]⟩,
  ⟨![![0, 0, 1], ![1, 0, 0], ![0, 1, 0]], ![1, 0, 1]⟩,
  ⟨![![0, 1, 0], ![0, 0, 1], ![1, 0, 0]], ![0, 1, 1]⟩]

def bipCert : Cert where
  corners := octCorners
  m := 3
  mot := bipMots
  basis := ![![2, 0, 0], ![0, 2, 0], ![0, 0, 2]]
  reach := 1
  normals := [![0, 0, 1], ![0, 1, 0], ![1, 0, 0], ![1, 0, 1], ![0, 1, 1], ![1, -1, 0], ![1, 0, -1], ![0, 1, -1],
    ![1, 1, 0]]
  tets := [(0, 1, 4, 2), (0, 1, 2, 5), (0, 2, 4, 3), (0, 2, 3, 5)]

theorem bipCert_check : bipCert.check = true := by decide +kernel

theorem bipCert_circ : ∀ k, (bipCert.mot k).circOK = true := by decide +kernel

/-- **the square bipyramid** (two of the cube's six centre pyramids) -/
def bipyramid : Set Space :=
  convexHull ℝ {!₂[1, 1, 0], !₂[1, -1, 0], !₂[-1, -1, 0], !₂[-1, 1, 0], !₂[0, 0, 1], !₂[0, 0, -1]}

theorem bipCert_piece : bipCert.piece = bipyramid := by
  rw [Cert.piece, hullL, bipyramid]
  congr 1
  simp only [bipCert, octCorners, cornerSet_cons, cornerSet_nil, insert_empty_eq, toSp_lit]
  norm_num

/-- **Goldberg's 8-V**: the bipyramid stretched by `lam` along `x = y = z` -/
def goldberg8V (lam : ℝ) (hl : 0 < lam) : Set Space := pcMap lam hl '' bipyramid

/-- **every member of 8-V fills space** (`lam > 0`) -/
theorem goldberg8V_fillsSpace (lam : ℝ) (hl : 0 < lam) : FillsSpace (goldberg8V lam hl) := by
  have h := Cert.tiles_conj bipCert_check (pcMap lam hl) (fun k z => by
    rw [pcMap, circE_apply, circE_apply]
    exact Mot.linR_circL _ (bipCert_circ k) _ _ z)
  rw [bipCert_piece] at h
  exact ⟨_, _, h⟩

/-- the point reflection -/
def p4negM : Fin 3 → Fin 3 → ℝ := ![![-1, 0, 0], ![0, -1, 0], ![0, 0, -1]]

theorem p4negM_ortho : OrthoR p4negM := by
  simp only [OrthoR, p4negM]; norm_num

noncomputable def p4neg : Space ≃ᵃⁱ[ℝ] Space := isoR p4negM p4negM_ortho 0

theorem p4neg_apply (z : Space) : p4neg z = -z := by
  ext i; fin_cases i <;> simp [p4neg, isoR_coord, p4negM]

theorem p4neg_pt (a b c : ℝ) : p4neg !₂[a, b, c] = !₂[-a, -b, -c] := by
  ext i; fin_cases i <;> simp [p4neg, isoR_coord, p4negM]

theorem p4neg_neg (z : Space) : p4neg (p4neg z) = z := by
  rw [p4neg_apply, p4neg_apply, neg_neg]

theorem p4neg_bip : p4neg '' bipyramid ⊆ bipyramid := by
  rw [bipyramid, image_hull]
  apply convexHull_min _ (convex_convexHull ℝ _)
  rintro _ ⟨v, hv, rfl⟩
  simp only [mem_insert_iff, mem_singleton_iff] at hv
  apply subset_convexHull
  rcases hv with rfl | rfl | rfl | rfl | rfl | rfl <;> rw [p4neg_pt] <;> norm_num

theorem p4neg_8V (lam : ℝ) (hl : 0 < lam) : p4neg '' goldberg8V lam hl = goldberg8V lam hl := by
  have hb : p4neg '' bipyramid = bipyramid := image_eq_of_invol p4neg_neg p4neg_bip
  rw [goldberg8V, image_image]
  conv_rhs => rw [← hb, image_image]
  congr 1; funext z; rw [p4neg_apply, p4neg_apply, map_neg]

/-- **Goldberg's 8-XXIX**: the half of 8-V by the plane through its centre with normal `n` -/
def goldberg8XXIX (lam : ℝ) (hl : 0 < lam) (n : Space) : Set Space := goldberg8V lam hl ∩ {z | inner ℝ n z ≤ 0}

/-- **every central half of every member of 8-V fills space** (8-XXIX and the other halves) -/
theorem goldberg8XXIX_fillsSpace (lam : ℝ) (hl : 0 < lam) {n : Space} (hn : n ≠ 0) :
    FillsSpace (goldberg8XXIX lam hl n) :=
  fillsSpace_half (goldberg8V_fillsSpace lam hl)
    ((by rw [bipyramid]; exact (Set.toFinite _).isCompact_convexHull (𝕜 := ℝ) : IsCompact bipyramid).image
      (pcMap lam hl).continuous)
    ((convex_convexHull ℝ _).linear_image (pcMap lam hl).toLinearEquiv.toLinearMap)
    p4neg (p4neg_8V lam hl) p4neg_neg hn 0 (fun z => by rw [p4neg_apply, inner_neg_right]; ring)

end GoldbergRevisited
