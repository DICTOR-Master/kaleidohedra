module

public import GoldbergRevisited.Hepta7XXII

@[expose] public section

/-!
# Goldberg's 7-XXXIV, 7-XXXIV-1 and 7-XXXIV-2 (quarters of capped square prisms): every member fills space

M. Goldberg, "On the space-filling heptahedra", Geom. Dedicata 7 (1978), table: 7-XXXIV "1/8 of pencil cube", 7-XXXIV-1 and
7-XXXIV-2 "1/4 of capped quadrilateral prism".

* `capPrism L` (`L = 1, 2, 4`): the square prism `[-1, 1]² × [0, L]` with the apex `(0, 0, L + 1)`. For `L = 1` two of them
  make Goldberg's pencil cube (the cube `[-1, 1]³` with apexes `(0, 0, ±2)`), and six pencil cubes per period of `4ℤ³` tile
  space; for `L = 2` (`4`) six of them are the arms of Stein's 7-cube (13-cube) cross, which tiles by the lattice
  `x + 2y + 3z ≡ 0 mod 7` (`x + 3y + 4z ≡ 0 mod 13`) of cube centres (`scripts/gen_cp.py`, as in the 5 Dec study). Each is a
  certificate checked by `decide +kernel`.
* The piece: `capPrism L` in the wedge between the directions `(1, t)` and `(-t, 1)`. The four quarter-turns about the
  axis map the capped prism to itself, and with `u = t x - y`, `v = x + t y` they carry the wedge onto the four quadrants
  of `(u, v)`: they cover, and any two are separated by `u = 0` or `v = 0` (`fillsSpace_inter_of_cover`,
  `Hepta7XXII.lean`; `scripts/gen7XXXIV.py`). Every `t`.
* 7-XXXIV is `L = 1`, 7-XXXIV-1 is `L = 2`, 7-XXXIV-2 is `L = 4`.
-/

namespace GoldbergRevisited

open Set MeasureTheory

def w34m0 : Fin 3 → Fin 3 → ℝ := ![![1, 0, 0], ![0, 1, 0], ![0, 0, 1]]

theorem w34m0_ortho : OrthoR w34m0 := by
  simp only [OrthoR, w34m0]; norm_num

theorem w34m0_apply (z : Space) : isoR w34m0 w34m0_ortho 0 z = !₂[z 0, z 1, z 2] := by
  ext i; fin_cases i <;> simp [isoR_coord, w34m0]

theorem w34m0_pt (a b c : ℝ) : isoR w34m0 w34m0_ortho 0 !₂[a, b, c] = !₂[a, b, c] := by
  rw [w34m0_apply]; ext i; fin_cases i <;> simp

def w34m1 : Fin 3 → Fin 3 → ℝ := ![![0, -1, 0], ![1, 0, 0], ![0, 0, 1]]

theorem w34m1_ortho : OrthoR w34m1 := by
  simp only [OrthoR, w34m1]; norm_num

theorem w34m1_apply (z : Space) : isoR w34m1 w34m1_ortho 0 z = !₂[-z 1, z 0, z 2] := by
  ext i; fin_cases i <;> simp [isoR_coord, w34m1]

theorem w34m1_pt (a b c : ℝ) : isoR w34m1 w34m1_ortho 0 !₂[a, b, c] = !₂[-b, a, c] := by
  rw [w34m1_apply]; ext i; fin_cases i <;> simp

def w34m2 : Fin 3 → Fin 3 → ℝ := ![![-1, 0, 0], ![0, -1, 0], ![0, 0, 1]]

theorem w34m2_ortho : OrthoR w34m2 := by
  simp only [OrthoR, w34m2]; norm_num

theorem w34m2_apply (z : Space) : isoR w34m2 w34m2_ortho 0 z = !₂[-z 0, -z 1, z 2] := by
  ext i; fin_cases i <;> simp [isoR_coord, w34m2]

theorem w34m2_pt (a b c : ℝ) : isoR w34m2 w34m2_ortho 0 !₂[a, b, c] = !₂[-a, -b, c] := by
  rw [w34m2_apply]; ext i; fin_cases i <;> simp

def w34m3 : Fin 3 → Fin 3 → ℝ := ![![0, 1, 0], ![-1, 0, 0], ![0, 0, 1]]

theorem w34m3_ortho : OrthoR w34m3 := by
  simp only [OrthoR, w34m3]; norm_num

theorem w34m3_apply (z : Space) : isoR w34m3 w34m3_ortho 0 z = !₂[z 1, -z 0, z 2] := by
  ext i; fin_cases i <;> simp [isoR_coord, w34m3]

theorem w34m3_pt (a b c : ℝ) : isoR w34m3 w34m3_ortho 0 !₂[a, b, c] = !₂[b, -a, c] := by
  rw [w34m3_apply]; ext i; fin_cases i <;> simp

noncomputable def tau34 : Fin 4 → Space ≃ᵃⁱ[ℝ] Space := ![isoR w34m0 w34m0_ortho 0, isoR w34m1 w34m1_ortho 0, isoR w34m2 w34m2_ortho 0, isoR w34m3 w34m3_ortho 0]

/-- the wedge between the directions `(1, t)` and `(-t, 1)` -/
def wedge34 (t : ℝ) : Set Space :=
  {z | 0 ≤ inner ℝ (!₂[-t, 1, 0] : Space) z} ∩ {z | 0 ≤ inner ℝ (!₂[1, t, 0] : Space) z}

theorem isClosed_wedge34 (t : ℝ) : IsClosed (wedge34 t) :=
  (isClosed_le continuous_const (by fun_prop)).inter (isClosed_le continuous_const (by fun_prop))

theorem convex_wedge34 (t : ℝ) : Convex ℝ (wedge34 t) :=
  (convex_halfSpace_ge (isLinearMap_inner _) 0).inter (convex_halfSpace_ge (isLinearMap_inner _) 0)

theorem tau34_disj (t : ℝ) :
    Pairwise fun j k => Disjoint (interior (tau34 j '' wedge34 t)) (interior (tau34 k '' wedge34 t)) := by
  intro j k hjk
  fin_cases j <;> fin_cases k
  · exact absurd rfl hjk
  · refine disjoint_interior_of_sides (N := !₂[-1, -t, 0]) (ne_zero_of_coord 0 (by simp)) (c := 0) ?_ ?_
    · rintro _ ⟨c, ⟨h1, h2⟩, rfl⟩
      simp only [mem_setOf_eq, inner3] at h1 h2
      change inner ℝ _ (isoR w34m0 w34m0_ortho 0 c) ≤ 0
      rw [w34m0_apply]
      simp [inner3] at h1 h2 ⊢; nlinarith
    · rintro _ ⟨c, ⟨h1, h2⟩, rfl⟩
      simp only [mem_setOf_eq, inner3] at h1 h2
      change 0 ≤ inner ℝ _ (isoR w34m1 w34m1_ortho 0 c)
      rw [w34m1_apply]
      simp [inner3] at h1 h2 ⊢; nlinarith
  · refine disjoint_interior_of_sides (N := !₂[-1, -t, 0]) (ne_zero_of_coord 0 (by simp)) (c := 0) ?_ ?_
    · rintro _ ⟨c, ⟨h1, h2⟩, rfl⟩
      simp only [mem_setOf_eq, inner3] at h1 h2
      change inner ℝ _ (isoR w34m0 w34m0_ortho 0 c) ≤ 0
      rw [w34m0_apply]
      simp [inner3] at h1 h2 ⊢; nlinarith
    · rintro _ ⟨c, ⟨h1, h2⟩, rfl⟩
      simp only [mem_setOf_eq, inner3] at h1 h2
      change 0 ≤ inner ℝ _ (isoR w34m2 w34m2_ortho 0 c)
      rw [w34m2_apply]
      simp [inner3] at h1 h2 ⊢; nlinarith
  · refine disjoint_interior_of_sides (N := !₂[t, -1, 0]) (ne_zero_of_coord 1 (by simp)) (c := 0) ?_ ?_
    · rintro _ ⟨c, ⟨h1, h2⟩, rfl⟩
      simp only [mem_setOf_eq, inner3] at h1 h2
      change inner ℝ _ (isoR w34m0 w34m0_ortho 0 c) ≤ 0
      rw [w34m0_apply]
      simp [inner3] at h1 h2 ⊢; nlinarith
    · rintro _ ⟨c, ⟨h1, h2⟩, rfl⟩
      simp only [mem_setOf_eq, inner3] at h1 h2
      change 0 ≤ inner ℝ _ (isoR w34m3 w34m3_ortho 0 c)
      rw [w34m3_apply]
      simp [inner3] at h1 h2 ⊢; nlinarith
  · refine disjoint_interior_of_sides (N := !₂[1, t, 0]) (ne_zero_of_coord 0 (by simp)) (c := 0) ?_ ?_
    · rintro _ ⟨c, ⟨h1, h2⟩, rfl⟩
      simp only [mem_setOf_eq, inner3] at h1 h2
      change inner ℝ _ (isoR w34m1 w34m1_ortho 0 c) ≤ 0
      rw [w34m1_apply]
      simp [inner3] at h1 h2 ⊢; nlinarith
    · rintro _ ⟨c, ⟨h1, h2⟩, rfl⟩
      simp only [mem_setOf_eq, inner3] at h1 h2
      change 0 ≤ inner ℝ _ (isoR w34m0 w34m0_ortho 0 c)
      rw [w34m0_apply]
      simp [inner3] at h1 h2 ⊢; nlinarith
  · exact absurd rfl hjk
  · refine disjoint_interior_of_sides (N := !₂[t, -1, 0]) (ne_zero_of_coord 1 (by simp)) (c := 0) ?_ ?_
    · rintro _ ⟨c, ⟨h1, h2⟩, rfl⟩
      simp only [mem_setOf_eq, inner3] at h1 h2
      change inner ℝ _ (isoR w34m1 w34m1_ortho 0 c) ≤ 0
      rw [w34m1_apply]
      simp [inner3] at h1 h2 ⊢; nlinarith
    · rintro _ ⟨c, ⟨h1, h2⟩, rfl⟩
      simp only [mem_setOf_eq, inner3] at h1 h2
      change 0 ≤ inner ℝ _ (isoR w34m2 w34m2_ortho 0 c)
      rw [w34m2_apply]
      simp [inner3] at h1 h2 ⊢; nlinarith
  · refine disjoint_interior_of_sides (N := !₂[t, -1, 0]) (ne_zero_of_coord 1 (by simp)) (c := 0) ?_ ?_
    · rintro _ ⟨c, ⟨h1, h2⟩, rfl⟩
      simp only [mem_setOf_eq, inner3] at h1 h2
      change inner ℝ _ (isoR w34m1 w34m1_ortho 0 c) ≤ 0
      rw [w34m1_apply]
      simp [inner3] at h1 h2 ⊢; nlinarith
    · rintro _ ⟨c, ⟨h1, h2⟩, rfl⟩
      simp only [mem_setOf_eq, inner3] at h1 h2
      change 0 ≤ inner ℝ _ (isoR w34m3 w34m3_ortho 0 c)
      rw [w34m3_apply]
      simp [inner3] at h1 h2 ⊢; nlinarith
  · refine disjoint_interior_of_sides (N := !₂[1, t, 0]) (ne_zero_of_coord 0 (by simp)) (c := 0) ?_ ?_
    · rintro _ ⟨c, ⟨h1, h2⟩, rfl⟩
      simp only [mem_setOf_eq, inner3] at h1 h2
      change inner ℝ _ (isoR w34m2 w34m2_ortho 0 c) ≤ 0
      rw [w34m2_apply]
      simp [inner3] at h1 h2 ⊢; nlinarith
    · rintro _ ⟨c, ⟨h1, h2⟩, rfl⟩
      simp only [mem_setOf_eq, inner3] at h1 h2
      change 0 ≤ inner ℝ _ (isoR w34m0 w34m0_ortho 0 c)
      rw [w34m0_apply]
      simp [inner3] at h1 h2 ⊢; nlinarith
  · refine disjoint_interior_of_sides (N := !₂[-t, 1, 0]) (ne_zero_of_coord 1 (by simp)) (c := 0) ?_ ?_
    · rintro _ ⟨c, ⟨h1, h2⟩, rfl⟩
      simp only [mem_setOf_eq, inner3] at h1 h2
      change inner ℝ _ (isoR w34m2 w34m2_ortho 0 c) ≤ 0
      rw [w34m2_apply]
      simp [inner3] at h1 h2 ⊢; nlinarith
    · rintro _ ⟨c, ⟨h1, h2⟩, rfl⟩
      simp only [mem_setOf_eq, inner3] at h1 h2
      change 0 ≤ inner ℝ _ (isoR w34m1 w34m1_ortho 0 c)
      rw [w34m1_apply]
      simp [inner3] at h1 h2 ⊢; nlinarith
  · exact absurd rfl hjk
  · refine disjoint_interior_of_sides (N := !₂[1, t, 0]) (ne_zero_of_coord 0 (by simp)) (c := 0) ?_ ?_
    · rintro _ ⟨c, ⟨h1, h2⟩, rfl⟩
      simp only [mem_setOf_eq, inner3] at h1 h2
      change inner ℝ _ (isoR w34m2 w34m2_ortho 0 c) ≤ 0
      rw [w34m2_apply]
      simp [inner3] at h1 h2 ⊢; nlinarith
    · rintro _ ⟨c, ⟨h1, h2⟩, rfl⟩
      simp only [mem_setOf_eq, inner3] at h1 h2
      change 0 ≤ inner ℝ _ (isoR w34m3 w34m3_ortho 0 c)
      rw [w34m3_apply]
      simp [inner3] at h1 h2 ⊢; nlinarith
  · refine disjoint_interior_of_sides (N := !₂[-t, 1, 0]) (ne_zero_of_coord 1 (by simp)) (c := 0) ?_ ?_
    · rintro _ ⟨c, ⟨h1, h2⟩, rfl⟩
      simp only [mem_setOf_eq, inner3] at h1 h2
      change inner ℝ _ (isoR w34m3 w34m3_ortho 0 c) ≤ 0
      rw [w34m3_apply]
      simp [inner3] at h1 h2 ⊢; nlinarith
    · rintro _ ⟨c, ⟨h1, h2⟩, rfl⟩
      simp only [mem_setOf_eq, inner3] at h1 h2
      change 0 ≤ inner ℝ _ (isoR w34m0 w34m0_ortho 0 c)
      rw [w34m0_apply]
      simp [inner3] at h1 h2 ⊢; nlinarith
  · refine disjoint_interior_of_sides (N := !₂[-t, 1, 0]) (ne_zero_of_coord 1 (by simp)) (c := 0) ?_ ?_
    · rintro _ ⟨c, ⟨h1, h2⟩, rfl⟩
      simp only [mem_setOf_eq, inner3] at h1 h2
      change inner ℝ _ (isoR w34m3 w34m3_ortho 0 c) ≤ 0
      rw [w34m3_apply]
      simp [inner3] at h1 h2 ⊢; nlinarith
    · rintro _ ⟨c, ⟨h1, h2⟩, rfl⟩
      simp only [mem_setOf_eq, inner3] at h1 h2
      change 0 ≤ inner ℝ _ (isoR w34m1 w34m1_ortho 0 c)
      rw [w34m1_apply]
      simp [inner3] at h1 h2 ⊢; nlinarith
  · refine disjoint_interior_of_sides (N := !₂[-1, -t, 0]) (ne_zero_of_coord 0 (by simp)) (c := 0) ?_ ?_
    · rintro _ ⟨c, ⟨h1, h2⟩, rfl⟩
      simp only [mem_setOf_eq, inner3] at h1 h2
      change inner ℝ _ (isoR w34m3 w34m3_ortho 0 c) ≤ 0
      rw [w34m3_apply]
      simp [inner3] at h1 h2 ⊢; nlinarith
    · rintro _ ⟨c, ⟨h1, h2⟩, rfl⟩
      simp only [mem_setOf_eq, inner3] at h1 h2
      change 0 ≤ inner ℝ _ (isoR w34m2 w34m2_ortho 0 c)
      rw [w34m2_apply]
      simp [inner3] at h1 h2 ⊢; nlinarith
  · exact absurd rfl hjk
def cp1Corners : List Q3 :=
  [![-1, -1, 0], ![-1, -1, 1], ![-1, 1, 0], ![-1, 1, 1], ![1, -1, 0], ![1, -1, 1], ![1, 1, 0], ![0, 0, 2], ![1, 1, 1]]

def cp1Mots : Fin 12 → Mot := ![
  ⟨![![0, 0, 1], ![1, 0, 0], ![0, 1, 0]], ![2, 0, 0]⟩,
  ⟨![![0, 0, -1], ![1, 0, 0], ![0, -1, 0]], ![2, 0, 0]⟩,
  ⟨![![0, 0, 1], ![1, 0, 0], ![0, 1, 0]], ![0, 2, 2]⟩,
  ⟨![![0, 0, -1], ![1, 0, 0], ![0, -1, 0]], ![0, 2, 2]⟩,
  ⟨![![0, 1, 0], ![0, 0, 1], ![1, 0, 0]], ![0, 2, 0]⟩,
  ⟨![![0, -1, 0], ![0, 0, -1], ![1, 0, 0]], ![0, 2, 0]⟩,
  ⟨![![0, 1, 0], ![0, 0, 1], ![1, 0, 0]], ![2, 0, 2]⟩,
  ⟨![![0, -1, 0], ![0, 0, -1], ![1, 0, 0]], ![2, 0, 2]⟩,
  ⟨![![1, 0, 0], ![0, 1, 0], ![0, 0, 1]], ![0, 0, 2]⟩,
  ⟨![![1, 0, 0], ![0, -1, 0], ![0, 0, -1]], ![0, 0, 2]⟩,
  ⟨![![1, 0, 0], ![0, 1, 0], ![0, 0, 1]], ![2, 2, 0]⟩,
  ⟨![![1, 0, 0], ![0, -1, 0], ![0, 0, -1]], ![2, 2, 0]⟩]

def cp1Normals : List Q3 :=
  [![0, 1, 0], ![0, 0, 1], ![1, 0, 0], ![1, -1, 0], ![1, 0, -1], ![1, 0, 1], ![1, 1, 0], ![0, 1, -1], ![0, 1, 1], ![2, -3, -1], ![2, -1, -3], ![2, 1, -1], ![2, 0, -1], ![2, -1, 1], ![2, -1, 0], ![2, 3, -1], ![2, 1, -3], ![2, -1, -1], ![2, 1, 1], ![2, 1, 0], ![1, -2, -1], ![1, -2, 0], ![1, -2, 3], ![0, 2, -1], ![3, -2, 1], ![1, 2, -1], ![1, -2, -3], ![3, -2, -1], ![1, -2, 1], ![1, 2, 1], ![0, 2, 1], ![0, 1, -2], ![3, 1, -2], ![1, -1, -2], ![1, 0, -2], ![1, 3, -2], ![1, -1, 2], ![3, -1, 2], ![1, -3, 2], ![1, 1, -2], ![1, 1, 2], ![1, 0, 2]]

def cp1Basis : Fin 3 → Q3 := ![![4, 0, 0], ![0, 4, 0], ![0, 0, 4]]

def cp1Cert : Cert where
  corners := cp1Corners
  m := 12
  mot := cp1Mots
  basis := cp1Basis
  reach := 1
  normals := cp1Normals
  tets := [(0, 3, 1, 7), (0, 7, 1, 5), (0, 6, 2, 3), (0, 6, 3, 8), (0, 8, 3, 7), (0, 5, 4, 6), (0, 5, 6, 8), (0, 7, 5, 8)]

theorem cp1Cert_check : cp1Cert.check = true := by decide +kernel

/-- the corners of the capped square prism with `L = 1` -/
def capPrism1Pts : Set Space :=
  {!₂[-1, -1, 0], !₂[-1, -1, 1], !₂[-1, 1, 0], !₂[-1, 1, 1], !₂[1, -1, 0], !₂[1, -1, 1], !₂[1, 1, 0], !₂[0, 0, 2], !₂[1, 1, 1]}

/-- **the capped square prism**, `L = 1` -/
def capPrism1 : Set Space := convexHull ℝ capPrism1Pts

theorem cp1Cert_piece : cp1Cert.piece = capPrism1 := by
  rw [Cert.piece, hullL, capPrism1, capPrism1Pts]
  congr 1
  simp only [cp1Cert, cp1Corners, cornerSet_cons, cornerSet_nil, insert_empty_eq, toSp_lit]
  norm_num

theorem capPrism1_fillsSpace : FillsSpace capPrism1 := cp1Cert_piece ▸ Cert.fillsSpace cp1Cert_check

theorem w34m0_sub1 : isoR w34m0 w34m0_ortho 0 '' capPrism1 ⊆ capPrism1 := by
  rw [capPrism1, image_hull]
  apply convexHull_min _ (convex_convexHull ℝ _)
  rintro _ ⟨v, hv, rfl⟩
  simp only [capPrism1Pts, mem_insert_iff, mem_singleton_iff] at hv
  apply subset_convexHull
  rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [w34m0_pt] <;> norm_num [capPrism1Pts]

theorem w34m1_sub1 : isoR w34m1 w34m1_ortho 0 '' capPrism1 ⊆ capPrism1 := by
  rw [capPrism1, image_hull]
  apply convexHull_min _ (convex_convexHull ℝ _)
  rintro _ ⟨v, hv, rfl⟩
  simp only [capPrism1Pts, mem_insert_iff, mem_singleton_iff] at hv
  apply subset_convexHull
  rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [w34m1_pt] <;> norm_num [capPrism1Pts]

theorem w34m2_sub1 : isoR w34m2 w34m2_ortho 0 '' capPrism1 ⊆ capPrism1 := by
  rw [capPrism1, image_hull]
  apply convexHull_min _ (convex_convexHull ℝ _)
  rintro _ ⟨v, hv, rfl⟩
  simp only [capPrism1Pts, mem_insert_iff, mem_singleton_iff] at hv
  apply subset_convexHull
  rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [w34m2_pt] <;> norm_num [capPrism1Pts]

theorem w34m3_sub1 : isoR w34m3 w34m3_ortho 0 '' capPrism1 ⊆ capPrism1 := by
  rw [capPrism1, image_hull]
  apply convexHull_min _ (convex_convexHull ℝ _)
  rintro _ ⟨v, hv, rfl⟩
  simp only [capPrism1Pts, mem_insert_iff, mem_singleton_iff] at hv
  apply subset_convexHull
  rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [w34m3_pt] <;> norm_num [capPrism1Pts]

theorem tau34_sub1 : ∀ j, tau34 j '' capPrism1 ⊆ capPrism1 := by
  intro j; fin_cases j
  exacts [w34m0_sub1, w34m1_sub1, w34m2_sub1, w34m3_sub1]

theorem tau34_cover1 (t : ℝ) : ∀ z ∈ capPrism1, ∃ j, ∃ c ∈ capPrism1 ∩ wedge34 t, tau34 j c = z := by
  intro z hz
  rcases le_total 0 (t * z 0 - z 1) with hu | hu <;> rcases le_total 0 (z 0 + t * z 1) with hv | hv
  · refine ⟨3, isoR w34m1 w34m1_ortho 0 z, ⟨w34m1_sub1 ⟨z, hz, rfl⟩, ?_⟩, ?_⟩
    · simp only [wedge34, mem_inter_iff, mem_setOf_eq, w34m1_apply]
      simp [inner3]; constructor <;> nlinarith
    · show isoR w34m3 w34m3_ortho 0 (isoR w34m1 w34m1_ortho 0 z) = z
      rw [w34m1_apply, w34m3_apply]; ext i; fin_cases i <;> simp
  · refine ⟨2, isoR w34m2 w34m2_ortho 0 z, ⟨w34m2_sub1 ⟨z, hz, rfl⟩, ?_⟩, ?_⟩
    · simp only [wedge34, mem_inter_iff, mem_setOf_eq, w34m2_apply]
      simp [inner3]; constructor <;> nlinarith
    · show isoR w34m2 w34m2_ortho 0 (isoR w34m2 w34m2_ortho 0 z) = z
      rw [w34m2_apply, w34m2_apply]; ext i; fin_cases i <;> simp
  · refine ⟨0, isoR w34m0 w34m0_ortho 0 z, ⟨w34m0_sub1 ⟨z, hz, rfl⟩, ?_⟩, ?_⟩
    · simp only [wedge34, mem_inter_iff, mem_setOf_eq, w34m0_apply]
      simp [inner3]; constructor <;> nlinarith
    · show isoR w34m0 w34m0_ortho 0 (isoR w34m0 w34m0_ortho 0 z) = z
      rw [w34m0_apply, w34m0_apply]; ext i; fin_cases i <;> simp
  · refine ⟨1, isoR w34m3 w34m3_ortho 0 z, ⟨w34m3_sub1 ⟨z, hz, rfl⟩, ?_⟩, ?_⟩
    · simp only [wedge34, mem_inter_iff, mem_setOf_eq, w34m3_apply]
      simp [inner3]; constructor <;> nlinarith
    · show isoR w34m1 w34m1_ortho 0 (isoR w34m3 w34m3_ortho 0 z) = z
      rw [w34m3_apply, w34m1_apply]; ext i; fin_cases i <;> simp

/-- **Goldberg's 7-XXXIV**: the capped prism (`L = 1`) in the wedge between `(1, t)` and `(-t, 1)` -/
def goldberg7XXXIV (t : ℝ) : Set Space := capPrism1 ∩ wedge34 t

/-- **every member of 7-XXXIV fills space** (every `t`) -/
theorem goldberg7XXXIV_fillsSpace (t : ℝ) : FillsSpace (goldberg7XXXIV t) :=
  fillsSpace_inter_of_cover capPrism1_fillsSpace
    (by rw [capPrism1, capPrism1Pts]; exact (Set.toFinite _).isCompact_convexHull (𝕜 := ℝ))
    (by rw [capPrism1]; exact convex_convexHull ℝ _) (isClosed_wedge34 t) (convex_wedge34 t) tau34 tau34_sub1
    (tau34_cover1 t) (tau34_disj t)

def cp2Corners : List Q3 :=
  [![-1, -1, 0], ![-1, -1, 2], ![-1, 1, 0], ![-1, 1, 2], ![1, -1, 0], ![1, -1, 2], ![1, 1, 0], ![0, 0, 3], ![1, 1, 2]]

def cp2Mots : Fin 6 → Mot := ![
  ⟨![![1, 0, 0], ![0, -1, 0], ![0, 0, -1]], ![0, 0, 3]⟩,
  ⟨![![1, 0, 0], ![0, 1, 0], ![0, 0, 1]], ![0, 0, -3]⟩,
  ⟨![![0, 0, -1], ![1, 0, 0], ![0, -1, 0]], ![3, 0, 0]⟩,
  ⟨![![0, 0, 1], ![1, 0, 0], ![0, 1, 0]], ![-3, 0, 0]⟩,
  ⟨![![0, -1, 0], ![0, 0, -1], ![1, 0, 0]], ![0, 3, 0]⟩,
  ⟨![![0, 1, 0], ![0, 0, 1], ![1, 0, 0]], ![0, -3, 0]⟩]

def cp2Normals : List Q3 :=
  [![1, 0, 0], ![0, 1, 0], ![0, 0, 1], ![1, 0, 1], ![0, 1, -1], ![0, 1, 1], ![1, 0, -1], ![1, 1, 0], ![1, -1, 0], ![2, -1, 1], ![1, -2, 1], ![1, 1, -1], ![1, 1, 1], ![2, 1, -1], ![1, 2, -1], ![1, -1, 1], ![1, -1, -1], ![1, 1, -2], ![1, -2, -1], ![1, -1, -2], ![2, -1, -1], ![1, -1, 2]]

def cp2Basis : Fin 3 → Q3 := ![![14, 0, 0], ![-4, 2, 0], ![-6, 0, 2]]

def cp2Cert : Cert where
  corners := cp2Corners
  m := 6
  mot := cp2Mots
  basis := cp2Basis
  reach := 3
  normals := cp2Normals
  tets := [(0, 3, 1, 7), (0, 7, 1, 5), (0, 6, 2, 3), (0, 6, 3, 8), (0, 8, 3, 7), (0, 5, 4, 6), (0, 5, 6, 8), (0, 7, 5, 8)]

theorem cp2Cert_rest : (cp2Cert.orthoOK && cp2Cert.normalsOK && cp2Cert.detOK && cp2Cert.tetsIdxOK &&
    cp2Cert.tetSepOK && cp2Cert.volOK) = true := by decide +kernel

theorem cp2Cert_reach0 : (cp2Cert.allCorners.all fun u => cp2Cert.allCorners.all fun w =>
    decide (dotQ (cp2Cert.dual 0) u - dotQ (cp2Cert.dual 0) w < ((cp2Cert.reach : ℚ) + 1) * cp2Cert.delta)) = true := by
  decide +kernel

theorem cp2Cert_reach1 : (cp2Cert.allCorners.all fun u => cp2Cert.allCorners.all fun w =>
    decide (dotQ (cp2Cert.dual 1) u - dotQ (cp2Cert.dual 1) w < ((cp2Cert.reach : ℚ) + 1) * cp2Cert.delta)) = true := by
  decide +kernel

theorem cp2Cert_reach2 : (cp2Cert.allCorners.all fun u => cp2Cert.allCorners.all fun w =>
    decide (dotQ (cp2Cert.dual 2) u - dotQ (cp2Cert.dual 2) w < ((cp2Cert.reach : ℚ) + 1) * cp2Cert.delta)) = true := by
  decide +kernel

theorem cp2Cert_row0 : cp2Cert.sepRow ⟨0, by decide⟩ = true := by decide +kernel

theorem cp2Cert_row1 : cp2Cert.sepRow ⟨1, by decide⟩ = true := by decide +kernel

theorem cp2Cert_row2 : cp2Cert.sepRow ⟨2, by decide⟩ = true := by decide +kernel

theorem cp2Cert_row3 : cp2Cert.sepRow ⟨3, by decide⟩ = true := by decide +kernel

theorem cp2Cert_row4 : cp2Cert.sepRow ⟨4, by decide⟩ = true := by decide +kernel

theorem cp2Cert_row5 : cp2Cert.sepRow ⟨5, by decide⟩ = true := by decide +kernel

theorem cp2Cert_check : cp2Cert.check = true :=
  Cert.check_of_parts cp2Cert_rest
    (Cert.reachOK_of fun r => by fin_cases r; exacts [cp2Cert_reach0, cp2Cert_reach1, cp2Cert_reach2])
    (fun ⟨i, hi⟩ => by
      have hi' : i < 6 := hi
      interval_cases i
      exacts [cp2Cert_row0, cp2Cert_row1, cp2Cert_row2, cp2Cert_row3, cp2Cert_row4, cp2Cert_row5])

/-- the corners of the capped square prism with `L = 2` -/
def capPrism2Pts : Set Space :=
  {!₂[-1, -1, 0], !₂[-1, -1, 2], !₂[-1, 1, 0], !₂[-1, 1, 2], !₂[1, -1, 0], !₂[1, -1, 2], !₂[1, 1, 0], !₂[0, 0, 3], !₂[1, 1, 2]}

/-- **the capped square prism**, `L = 2` -/
def capPrism2 : Set Space := convexHull ℝ capPrism2Pts

theorem cp2Cert_piece : cp2Cert.piece = capPrism2 := by
  rw [Cert.piece, hullL, capPrism2, capPrism2Pts]
  congr 1
  simp only [cp2Cert, cp2Corners, cornerSet_cons, cornerSet_nil, insert_empty_eq, toSp_lit]
  norm_num

theorem capPrism2_fillsSpace : FillsSpace capPrism2 := cp2Cert_piece ▸ Cert.fillsSpace cp2Cert_check

theorem w34m0_sub2 : isoR w34m0 w34m0_ortho 0 '' capPrism2 ⊆ capPrism2 := by
  rw [capPrism2, image_hull]
  apply convexHull_min _ (convex_convexHull ℝ _)
  rintro _ ⟨v, hv, rfl⟩
  simp only [capPrism2Pts, mem_insert_iff, mem_singleton_iff] at hv
  apply subset_convexHull
  rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [w34m0_pt] <;> norm_num [capPrism2Pts]

theorem w34m1_sub2 : isoR w34m1 w34m1_ortho 0 '' capPrism2 ⊆ capPrism2 := by
  rw [capPrism2, image_hull]
  apply convexHull_min _ (convex_convexHull ℝ _)
  rintro _ ⟨v, hv, rfl⟩
  simp only [capPrism2Pts, mem_insert_iff, mem_singleton_iff] at hv
  apply subset_convexHull
  rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [w34m1_pt] <;> norm_num [capPrism2Pts]

theorem w34m2_sub2 : isoR w34m2 w34m2_ortho 0 '' capPrism2 ⊆ capPrism2 := by
  rw [capPrism2, image_hull]
  apply convexHull_min _ (convex_convexHull ℝ _)
  rintro _ ⟨v, hv, rfl⟩
  simp only [capPrism2Pts, mem_insert_iff, mem_singleton_iff] at hv
  apply subset_convexHull
  rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [w34m2_pt] <;> norm_num [capPrism2Pts]

theorem w34m3_sub2 : isoR w34m3 w34m3_ortho 0 '' capPrism2 ⊆ capPrism2 := by
  rw [capPrism2, image_hull]
  apply convexHull_min _ (convex_convexHull ℝ _)
  rintro _ ⟨v, hv, rfl⟩
  simp only [capPrism2Pts, mem_insert_iff, mem_singleton_iff] at hv
  apply subset_convexHull
  rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [w34m3_pt] <;> norm_num [capPrism2Pts]

theorem tau34_sub2 : ∀ j, tau34 j '' capPrism2 ⊆ capPrism2 := by
  intro j; fin_cases j
  exacts [w34m0_sub2, w34m1_sub2, w34m2_sub2, w34m3_sub2]

theorem tau34_cover2 (t : ℝ) : ∀ z ∈ capPrism2, ∃ j, ∃ c ∈ capPrism2 ∩ wedge34 t, tau34 j c = z := by
  intro z hz
  rcases le_total 0 (t * z 0 - z 1) with hu | hu <;> rcases le_total 0 (z 0 + t * z 1) with hv | hv
  · refine ⟨3, isoR w34m1 w34m1_ortho 0 z, ⟨w34m1_sub2 ⟨z, hz, rfl⟩, ?_⟩, ?_⟩
    · simp only [wedge34, mem_inter_iff, mem_setOf_eq, w34m1_apply]
      simp [inner3]; constructor <;> nlinarith
    · show isoR w34m3 w34m3_ortho 0 (isoR w34m1 w34m1_ortho 0 z) = z
      rw [w34m1_apply, w34m3_apply]; ext i; fin_cases i <;> simp
  · refine ⟨2, isoR w34m2 w34m2_ortho 0 z, ⟨w34m2_sub2 ⟨z, hz, rfl⟩, ?_⟩, ?_⟩
    · simp only [wedge34, mem_inter_iff, mem_setOf_eq, w34m2_apply]
      simp [inner3]; constructor <;> nlinarith
    · show isoR w34m2 w34m2_ortho 0 (isoR w34m2 w34m2_ortho 0 z) = z
      rw [w34m2_apply, w34m2_apply]; ext i; fin_cases i <;> simp
  · refine ⟨0, isoR w34m0 w34m0_ortho 0 z, ⟨w34m0_sub2 ⟨z, hz, rfl⟩, ?_⟩, ?_⟩
    · simp only [wedge34, mem_inter_iff, mem_setOf_eq, w34m0_apply]
      simp [inner3]; constructor <;> nlinarith
    · show isoR w34m0 w34m0_ortho 0 (isoR w34m0 w34m0_ortho 0 z) = z
      rw [w34m0_apply, w34m0_apply]; ext i; fin_cases i <;> simp
  · refine ⟨1, isoR w34m3 w34m3_ortho 0 z, ⟨w34m3_sub2 ⟨z, hz, rfl⟩, ?_⟩, ?_⟩
    · simp only [wedge34, mem_inter_iff, mem_setOf_eq, w34m3_apply]
      simp [inner3]; constructor <;> nlinarith
    · show isoR w34m1 w34m1_ortho 0 (isoR w34m3 w34m3_ortho 0 z) = z
      rw [w34m3_apply, w34m1_apply]; ext i; fin_cases i <;> simp

/-- **Goldberg's 7-XXXIV-1**: the capped prism (`L = 2`) in the wedge between `(1, t)` and `(-t, 1)` -/
def goldberg7XXXIV1 (t : ℝ) : Set Space := capPrism2 ∩ wedge34 t

/-- **every member of 7-XXXIV-1 fills space** (every `t`) -/
theorem goldberg7XXXIV1_fillsSpace (t : ℝ) : FillsSpace (goldberg7XXXIV1 t) :=
  fillsSpace_inter_of_cover capPrism2_fillsSpace
    (by rw [capPrism2, capPrism2Pts]; exact (Set.toFinite _).isCompact_convexHull (𝕜 := ℝ))
    (by rw [capPrism2]; exact convex_convexHull ℝ _) (isClosed_wedge34 t) (convex_wedge34 t) tau34 tau34_sub2
    (tau34_cover2 t) (tau34_disj t)

def cp4Corners : List Q3 :=
  [![-1, -1, 0], ![-1, -1, 4], ![-1, 1, 0], ![-1, 1, 4], ![1, -1, 0], ![1, -1, 4], ![1, 1, 0], ![0, 0, 5], ![1, 1, 4]]

def cp4Mots : Fin 6 → Mot := ![
  ⟨![![1, 0, 0], ![0, -1, 0], ![0, 0, -1]], ![0, 0, 5]⟩,
  ⟨![![1, 0, 0], ![0, 1, 0], ![0, 0, 1]], ![0, 0, -5]⟩,
  ⟨![![0, 0, -1], ![1, 0, 0], ![0, -1, 0]], ![5, 0, 0]⟩,
  ⟨![![0, 0, 1], ![1, 0, 0], ![0, 1, 0]], ![-5, 0, 0]⟩,
  ⟨![![0, -1, 0], ![0, 0, -1], ![1, 0, 0]], ![0, 5, 0]⟩,
  ⟨![![0, 1, 0], ![0, 0, 1], ![1, 0, 0]], ![0, -5, 0]⟩]

def cp4Normals : List Q3 :=
  [![1, 0, 0], ![0, 1, 0], ![0, 0, 1], ![1, 0, 1], ![0, 1, -1], ![0, 1, 1], ![1, 0, -1], ![1, 1, 0], ![1, -1, 0], ![0, 2, -1], ![3, -2, 1], ![2, -3, 1], ![2, 2, -1], ![2, 2, 1], ![2, 0, 1], ![3, 2, -1], ![2, 3, -1], ![2, -2, 1], ![2, -2, -1], ![2, 0, -1], ![1, -2, -2], ![1, 0, -2], ![1, 3, -2], ![1, 2, -3], ![1, 2, 2], ![1, 2, 0], ![1, -3, -2], ![1, -2, -3], ![1, 2, -2], ![1, -2, 2], ![1, -2, 0], ![2, -1, -3], ![0, 1, 2], ![3, -1, -2], ![2, -1, 2], ![2, -1, 0], ![2, 1, 2], ![2, -1, 3], ![3, -1, 2], ![2, -1, -2], ![2, 1, -2], ![0, 1, -2]]

def cp4Basis : Fin 3 → Q3 := ![![-2, -2, 2], ![-4, 4, -2], ![-4, -2, -4]]

def cp4Cert : Cert where
  corners := cp4Corners
  m := 6
  mot := cp4Mots
  basis := cp4Basis
  reach := 2
  normals := cp4Normals
  tets := [(0, 3, 1, 7), (0, 7, 1, 5), (0, 6, 2, 3), (0, 6, 3, 8), (0, 8, 3, 7), (0, 5, 4, 6), (0, 5, 6, 8), (0, 7, 5, 8)]

theorem cp4Cert_check : cp4Cert.check = true := by decide +kernel

/-- the corners of the capped square prism with `L = 4` -/
def capPrism4Pts : Set Space :=
  {!₂[-1, -1, 0], !₂[-1, -1, 4], !₂[-1, 1, 0], !₂[-1, 1, 4], !₂[1, -1, 0], !₂[1, -1, 4], !₂[1, 1, 0], !₂[0, 0, 5], !₂[1, 1, 4]}

/-- **the capped square prism**, `L = 4` -/
def capPrism4 : Set Space := convexHull ℝ capPrism4Pts

theorem cp4Cert_piece : cp4Cert.piece = capPrism4 := by
  rw [Cert.piece, hullL, capPrism4, capPrism4Pts]
  congr 1
  simp only [cp4Cert, cp4Corners, cornerSet_cons, cornerSet_nil, insert_empty_eq, toSp_lit]
  norm_num

theorem capPrism4_fillsSpace : FillsSpace capPrism4 := cp4Cert_piece ▸ Cert.fillsSpace cp4Cert_check

theorem w34m0_sub4 : isoR w34m0 w34m0_ortho 0 '' capPrism4 ⊆ capPrism4 := by
  rw [capPrism4, image_hull]
  apply convexHull_min _ (convex_convexHull ℝ _)
  rintro _ ⟨v, hv, rfl⟩
  simp only [capPrism4Pts, mem_insert_iff, mem_singleton_iff] at hv
  apply subset_convexHull
  rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [w34m0_pt] <;> norm_num [capPrism4Pts]

theorem w34m1_sub4 : isoR w34m1 w34m1_ortho 0 '' capPrism4 ⊆ capPrism4 := by
  rw [capPrism4, image_hull]
  apply convexHull_min _ (convex_convexHull ℝ _)
  rintro _ ⟨v, hv, rfl⟩
  simp only [capPrism4Pts, mem_insert_iff, mem_singleton_iff] at hv
  apply subset_convexHull
  rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [w34m1_pt] <;> norm_num [capPrism4Pts]

theorem w34m2_sub4 : isoR w34m2 w34m2_ortho 0 '' capPrism4 ⊆ capPrism4 := by
  rw [capPrism4, image_hull]
  apply convexHull_min _ (convex_convexHull ℝ _)
  rintro _ ⟨v, hv, rfl⟩
  simp only [capPrism4Pts, mem_insert_iff, mem_singleton_iff] at hv
  apply subset_convexHull
  rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [w34m2_pt] <;> norm_num [capPrism4Pts]

theorem w34m3_sub4 : isoR w34m3 w34m3_ortho 0 '' capPrism4 ⊆ capPrism4 := by
  rw [capPrism4, image_hull]
  apply convexHull_min _ (convex_convexHull ℝ _)
  rintro _ ⟨v, hv, rfl⟩
  simp only [capPrism4Pts, mem_insert_iff, mem_singleton_iff] at hv
  apply subset_convexHull
  rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [w34m3_pt] <;> norm_num [capPrism4Pts]

theorem tau34_sub4 : ∀ j, tau34 j '' capPrism4 ⊆ capPrism4 := by
  intro j; fin_cases j
  exacts [w34m0_sub4, w34m1_sub4, w34m2_sub4, w34m3_sub4]

theorem tau34_cover4 (t : ℝ) : ∀ z ∈ capPrism4, ∃ j, ∃ c ∈ capPrism4 ∩ wedge34 t, tau34 j c = z := by
  intro z hz
  rcases le_total 0 (t * z 0 - z 1) with hu | hu <;> rcases le_total 0 (z 0 + t * z 1) with hv | hv
  · refine ⟨3, isoR w34m1 w34m1_ortho 0 z, ⟨w34m1_sub4 ⟨z, hz, rfl⟩, ?_⟩, ?_⟩
    · simp only [wedge34, mem_inter_iff, mem_setOf_eq, w34m1_apply]
      simp [inner3]; constructor <;> nlinarith
    · show isoR w34m3 w34m3_ortho 0 (isoR w34m1 w34m1_ortho 0 z) = z
      rw [w34m1_apply, w34m3_apply]; ext i; fin_cases i <;> simp
  · refine ⟨2, isoR w34m2 w34m2_ortho 0 z, ⟨w34m2_sub4 ⟨z, hz, rfl⟩, ?_⟩, ?_⟩
    · simp only [wedge34, mem_inter_iff, mem_setOf_eq, w34m2_apply]
      simp [inner3]; constructor <;> nlinarith
    · show isoR w34m2 w34m2_ortho 0 (isoR w34m2 w34m2_ortho 0 z) = z
      rw [w34m2_apply, w34m2_apply]; ext i; fin_cases i <;> simp
  · refine ⟨0, isoR w34m0 w34m0_ortho 0 z, ⟨w34m0_sub4 ⟨z, hz, rfl⟩, ?_⟩, ?_⟩
    · simp only [wedge34, mem_inter_iff, mem_setOf_eq, w34m0_apply]
      simp [inner3]; constructor <;> nlinarith
    · show isoR w34m0 w34m0_ortho 0 (isoR w34m0 w34m0_ortho 0 z) = z
      rw [w34m0_apply, w34m0_apply]; ext i; fin_cases i <;> simp
  · refine ⟨1, isoR w34m3 w34m3_ortho 0 z, ⟨w34m3_sub4 ⟨z, hz, rfl⟩, ?_⟩, ?_⟩
    · simp only [wedge34, mem_inter_iff, mem_setOf_eq, w34m3_apply]
      simp [inner3]; constructor <;> nlinarith
    · show isoR w34m1 w34m1_ortho 0 (isoR w34m3 w34m3_ortho 0 z) = z
      rw [w34m3_apply, w34m1_apply]; ext i; fin_cases i <;> simp

/-- **Goldberg's 7-XXXIV-2**: the capped prism (`L = 4`) in the wedge between `(1, t)` and `(-t, 1)` -/
def goldberg7XXXIV2 (t : ℝ) : Set Space := capPrism4 ∩ wedge34 t

/-- **every member of 7-XXXIV-2 fills space** (every `t`) -/
theorem goldberg7XXXIV2_fillsSpace (t : ℝ) : FillsSpace (goldberg7XXXIV2 t) :=
  fillsSpace_inter_of_cover capPrism4_fillsSpace
    (by rw [capPrism4, capPrism4Pts]; exact (Set.toFinite _).isCompact_convexHull (𝕜 := ℝ))
    (by rw [capPrism4]; exact convex_convexHull ℝ _) (isClosed_wedge34 t) (convex_wedge34 t) tau34 tau34_sub4
    (tau34_cover4 t) (tau34_disj t)

end GoldbergRevisited
