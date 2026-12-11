module

public import GoldbergRevisited.HexaBasic
public import GoldbergRevisited.HeptaCell

@[expose] public section

/-!
# Goldberg's 7-XXII (1/8 of the truncated octahedron): every member fills space

M. Goldberg, "On the space-filling heptahedra", Geom. Dedicata 7 (1978), table and text p. 182: the truncated octahedron
halved midway between two opposite squares, each half cut into four by two perpendicular planes through the axis.

* `truncOct`: the truncated octahedron `|x|, |y|, |z| ≤ 2`, `|x| + |y| + |z| ≤ 3` (corners the permutations of `(0, ±1, ±2)`);
  it tiles space by the body-centred cubic lattice (one-copy certificate, `decide +kernel`, `scripts/gen_to.py`).
* `fillsSpace_inter_of_cover` (general): if `Q` fills space, isometries `τⱼ` map `Q` into `Q`, every point of `Q` is
  `τⱼ c` for some `c ∈ Q ∩ C`, and the sets `τⱼ '' C` have pairwise disjoint interiors, then `Q ∩ C` fills space
  (`fillsSpace_of_split`).
* `goldberg7XXII t`: `truncOct ∩ C t`, `C t = {z ≥ 0, t x - y ≤ 0, x + t y ≥ 0}` (the quarter of the half `z ≥ 0` between the
  directions `(1, t)` and `(-t, 1)`). The four quarter-turns about the `z`-axis and their compositions with the half-turn
  about the `x`-axis map `truncOct` to itself. With `u = t x - y`, `v = x + t y` the four images in `z ≥ 0` are the four
  quadrants of `(u, v)`; with `u' = t x + y`, `v' = x - t y` the four in `z ≤ 0` are the quadrants of `(u', v')`. So they
  cover, and any two are separated by one of the planes `z = 0`, `u = 0`, `v = 0`, `u' = 0`, `v' = 0`
  (`scripts/gen7XXII.py` writes the case analysis). Every `t`; Goldberg's heptahedra are `1/2 < t < 2`, and `t = 1/2` is
  7-XXII-0 (`Hepta7XXI.lean`).
-/

namespace GoldbergRevisited

open Set MeasureTheory

/-- **a piece cut from a space-filler by a set whose images under symmetries cover** -/
theorem fillsSpace_inter_of_cover {n : ℕ} {Q C : Set Space} (hQ : FillsSpace Q) (hQc : IsCompact Q)
    (hQv : Convex ℝ Q) (hC : IsClosed C) (hCv : Convex ℝ C) (τ : Fin n → Space ≃ᵃⁱ[ℝ] Space)
    (hsub : ∀ j, τ j '' Q ⊆ Q) (hcov : ∀ z ∈ Q, ∃ j, ∃ c ∈ Q ∩ C, τ j c = z)
    (hdis : Pairwise fun j k => Disjoint (interior (τ j '' C)) (interior (τ k '' C))) : FillsSpace (Q ∩ C) := by
  refine fillsSpace_of_split hQ τ (hQc.inter_right hC) (hQv.inter hCv)
    (fun j => (image_mono inter_subset_left).trans (hsub j)) ?_ ?_
  · intro z hz
    obtain ⟨j, c, hc, rfl⟩ := hcov z hz
    exact mem_iUnion.mpr ⟨j, c, hc, rfl⟩
  · intro j k hjk
    exact (hdis hjk).mono (interior_mono (image_mono inter_subset_right))
      (interior_mono (image_mono inter_subset_right))

def toCorners : List Q3 :=
  [![2, 1, 0], ![2, 0, 1], ![2, 0, -1], ![2, -1, 0], ![-2, 1, 0], ![-2, 0, 1], ![-2, 0, -1], ![-2, -1, 0], ![1, 2, 0], ![0, 2, 1], ![0, 2, -1], ![-1, 2, 0], ![1, -2, 0], ![0, -2, 1], ![0, -2, -1], ![-1, -2, 0], ![1, 0, 2], ![0, 1, 2], ![0, -1, 2], ![-1, 0, 2], ![1, 0, -2], ![0, 1, -2], ![0, -1, -2], ![-1, 0, -2]]

def toMots : Fin 1 → Mot := ![
  ⟨![![1, 0, 0], ![0, 1, 0], ![0, 0, 1]], ![0, 0, 0]⟩]

def toNormals : List Q3 :=
  [![1, 0, 0], ![1, 1, 1], ![1, 1, -1], ![1, -1, 1], ![1, -1, -1], ![0, 1, 0], ![0, 0, 1], ![1, -4, 0], ![0, 1, 1], ![0, 1, -1], ![1, -2, 2], ![1, -2, -2], ![1, 2, 0], ![1, 3, -1], ![1, 3, 1], ![3, -2, 0], ![3, -1, -1], ![3, -1, 1], ![3, -1, 2], ![3, -1, 3], ![1, 0, -2], ![3, -1, -3], ![1, 0, 1], ![1, -1, 0], ![1, 1, 2], ![1, 0, -1], ![1, 1, -2], ![2, -1, 1], ![3, -1, -2], ![2, -1, -1], ![1, -1, 3], ![3, 1, 5], ![1, -5, -1], ![0, 2, -1], ![1, -5, 1], ![1, 3, -3], ![3, 1, -5], ![1, -2, -1], ![1, -1, -3]]

def toBasis : Fin 3 → Q3 := ![![4, 0, 0], ![0, 4, 0], ![2, 2, 2]]

def toCert : Cert where
  corners := toCorners
  m := 1
  mot := toMots
  basis := toBasis
  reach := 2
  normals := toNormals
  tets := [(0, 5, 4, 6), (0, 5, 6, 7), (0, 9, 8, 10), (0, 9, 10, 11), (0, 14, 12, 13), (0, 14, 13, 15), (0, 18, 16, 17), (0, 18, 17, 19), (0, 21, 20, 22), (0, 21, 22, 23), (0, 12, 3, 1), (0, 12, 1, 16), (0, 12, 16, 18), (0, 12, 18, 13), (0, 22, 20, 2), (0, 22, 2, 3), (0, 22, 3, 12), (0, 22, 12, 14), (0, 9, 11, 4), (0, 9, 4, 5), (0, 9, 5, 19), (0, 9, 19, 17), (0, 23, 6, 4), (0, 23, 4, 11), (0, 23, 11, 10), (0, 23, 10, 21), (0, 18, 19, 5), (0, 18, 5, 7), (0, 18, 7, 15), (0, 18, 15, 13), (0, 15, 7, 6), (0, 15, 6, 23), (0, 15, 23, 22), (0, 15, 22, 14)]

theorem toCert_check : toCert.check = true := by decide +kernel

/-- the corners of the truncated octahedron -/
def toPts : Set Space :=
  {!₂[2, 1, 0], !₂[2, 0, 1], !₂[2, 0, -1], !₂[2, -1, 0], !₂[-2, 1, 0], !₂[-2, 0, 1], !₂[-2, 0, -1], !₂[-2, -1, 0], !₂[1, 2, 0], !₂[0, 2, 1], !₂[0, 2, -1], !₂[-1, 2, 0], !₂[1, -2, 0], !₂[0, -2, 1], !₂[0, -2, -1], !₂[-1, -2, 0], !₂[1, 0, 2], !₂[0, 1, 2], !₂[0, -1, 2], !₂[-1, 0, 2], !₂[1, 0, -2], !₂[0, 1, -2], !₂[0, -1, -2], !₂[-1, 0, -2]}

/-- **the truncated octahedron** -/
def truncOct : Set Space := convexHull ℝ toPts

theorem toCert_piece : toCert.piece = truncOct := by
  rw [Cert.piece, hullL, truncOct, toPts]
  congr 1
  simp only [toCert, toCorners, cornerSet_cons, cornerSet_nil, insert_empty_eq, toSp_lit]
  norm_num

theorem truncOct_fillsSpace : FillsSpace truncOct := toCert_piece ▸ Cert.fillsSpace toCert_check

def w22m0 : Fin 3 → Fin 3 → ℝ := ![![1, 0, 0], ![0, 1, 0], ![0, 0, 1]]

theorem w22m0_ortho : OrthoR w22m0 := by
  simp only [OrthoR, w22m0]; norm_num

theorem w22m0_apply (z : Space) : isoR w22m0 w22m0_ortho 0 z = !₂[z 0, z 1, z 2] := by
  ext i; fin_cases i <;> simp [isoR_coord, w22m0]

theorem w22m0_pt (a b c : ℝ) : isoR w22m0 w22m0_ortho 0 !₂[a, b, c] = !₂[a, b, c] := by
  rw [w22m0_apply]; ext i; fin_cases i <;> simp

def w22m1 : Fin 3 → Fin 3 → ℝ := ![![0, -1, 0], ![1, 0, 0], ![0, 0, 1]]

theorem w22m1_ortho : OrthoR w22m1 := by
  simp only [OrthoR, w22m1]; norm_num

theorem w22m1_apply (z : Space) : isoR w22m1 w22m1_ortho 0 z = !₂[-z 1, z 0, z 2] := by
  ext i; fin_cases i <;> simp [isoR_coord, w22m1]

theorem w22m1_pt (a b c : ℝ) : isoR w22m1 w22m1_ortho 0 !₂[a, b, c] = !₂[-b, a, c] := by
  rw [w22m1_apply]; ext i; fin_cases i <;> simp

def w22m2 : Fin 3 → Fin 3 → ℝ := ![![-1, 0, 0], ![0, -1, 0], ![0, 0, 1]]

theorem w22m2_ortho : OrthoR w22m2 := by
  simp only [OrthoR, w22m2]; norm_num

theorem w22m2_apply (z : Space) : isoR w22m2 w22m2_ortho 0 z = !₂[-z 0, -z 1, z 2] := by
  ext i; fin_cases i <;> simp [isoR_coord, w22m2]

theorem w22m2_pt (a b c : ℝ) : isoR w22m2 w22m2_ortho 0 !₂[a, b, c] = !₂[-a, -b, c] := by
  rw [w22m2_apply]; ext i; fin_cases i <;> simp

def w22m3 : Fin 3 → Fin 3 → ℝ := ![![0, 1, 0], ![-1, 0, 0], ![0, 0, 1]]

theorem w22m3_ortho : OrthoR w22m3 := by
  simp only [OrthoR, w22m3]; norm_num

theorem w22m3_apply (z : Space) : isoR w22m3 w22m3_ortho 0 z = !₂[z 1, -z 0, z 2] := by
  ext i; fin_cases i <;> simp [isoR_coord, w22m3]

theorem w22m3_pt (a b c : ℝ) : isoR w22m3 w22m3_ortho 0 !₂[a, b, c] = !₂[b, -a, c] := by
  rw [w22m3_apply]; ext i; fin_cases i <;> simp

def w22m4 : Fin 3 → Fin 3 → ℝ := ![![0, -1, 0], ![-1, 0, 0], ![0, 0, -1]]

theorem w22m4_ortho : OrthoR w22m4 := by
  simp only [OrthoR, w22m4]; norm_num

theorem w22m4_apply (z : Space) : isoR w22m4 w22m4_ortho 0 z = !₂[-z 1, -z 0, -z 2] := by
  ext i; fin_cases i <;> simp [isoR_coord, w22m4]

theorem w22m4_pt (a b c : ℝ) : isoR w22m4 w22m4_ortho 0 !₂[a, b, c] = !₂[-b, -a, -c] := by
  rw [w22m4_apply]; ext i; fin_cases i <;> simp

def w22m5 : Fin 3 → Fin 3 → ℝ := ![![-1, 0, 0], ![0, 1, 0], ![0, 0, -1]]

theorem w22m5_ortho : OrthoR w22m5 := by
  simp only [OrthoR, w22m5]; norm_num

theorem w22m5_apply (z : Space) : isoR w22m5 w22m5_ortho 0 z = !₂[-z 0, z 1, -z 2] := by
  ext i; fin_cases i <;> simp [isoR_coord, w22m5]

theorem w22m5_pt (a b c : ℝ) : isoR w22m5 w22m5_ortho 0 !₂[a, b, c] = !₂[-a, b, -c] := by
  rw [w22m5_apply]; ext i; fin_cases i <;> simp

def w22m6 : Fin 3 → Fin 3 → ℝ := ![![0, 1, 0], ![1, 0, 0], ![0, 0, -1]]

theorem w22m6_ortho : OrthoR w22m6 := by
  simp only [OrthoR, w22m6]; norm_num

theorem w22m6_apply (z : Space) : isoR w22m6 w22m6_ortho 0 z = !₂[z 1, z 0, -z 2] := by
  ext i; fin_cases i <;> simp [isoR_coord, w22m6]

theorem w22m6_pt (a b c : ℝ) : isoR w22m6 w22m6_ortho 0 !₂[a, b, c] = !₂[b, a, -c] := by
  rw [w22m6_apply]; ext i; fin_cases i <;> simp

def w22m7 : Fin 3 → Fin 3 → ℝ := ![![1, 0, 0], ![0, -1, 0], ![0, 0, -1]]

theorem w22m7_ortho : OrthoR w22m7 := by
  simp only [OrthoR, w22m7]; norm_num

theorem w22m7_apply (z : Space) : isoR w22m7 w22m7_ortho 0 z = !₂[z 0, -z 1, -z 2] := by
  ext i; fin_cases i <;> simp [isoR_coord, w22m7]

theorem w22m7_pt (a b c : ℝ) : isoR w22m7 w22m7_ortho 0 !₂[a, b, c] = !₂[a, -b, -c] := by
  rw [w22m7_apply]; ext i; fin_cases i <;> simp

noncomputable def tau22 : Fin 8 → Space ≃ᵃⁱ[ℝ] Space := ![isoR w22m0 w22m0_ortho 0, isoR w22m1 w22m1_ortho 0, isoR w22m2 w22m2_ortho 0, isoR w22m3 w22m3_ortho 0, isoR w22m4 w22m4_ortho 0, isoR w22m5 w22m5_ortho 0, isoR w22m6 w22m6_ortho 0, isoR w22m7 w22m7_ortho 0]

set_option maxHeartbeats 4000000 in
theorem w22m0_sub : isoR w22m0 w22m0_ortho 0 '' truncOct ⊆ truncOct := by
  rw [truncOct, image_hull]
  apply convexHull_min _ (convex_convexHull ℝ _)
  rintro _ ⟨v, hv, rfl⟩
  simp only [toPts, mem_insert_iff, mem_singleton_iff] at hv
  apply subset_convexHull
  rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [w22m0_pt] <;> norm_num [toPts]

set_option maxHeartbeats 4000000 in
theorem w22m1_sub : isoR w22m1 w22m1_ortho 0 '' truncOct ⊆ truncOct := by
  rw [truncOct, image_hull]
  apply convexHull_min _ (convex_convexHull ℝ _)
  rintro _ ⟨v, hv, rfl⟩
  simp only [toPts, mem_insert_iff, mem_singleton_iff] at hv
  apply subset_convexHull
  rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [w22m1_pt] <;> norm_num [toPts]

set_option maxHeartbeats 4000000 in
theorem w22m2_sub : isoR w22m2 w22m2_ortho 0 '' truncOct ⊆ truncOct := by
  rw [truncOct, image_hull]
  apply convexHull_min _ (convex_convexHull ℝ _)
  rintro _ ⟨v, hv, rfl⟩
  simp only [toPts, mem_insert_iff, mem_singleton_iff] at hv
  apply subset_convexHull
  rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [w22m2_pt] <;> norm_num [toPts]

set_option maxHeartbeats 4000000 in
theorem w22m3_sub : isoR w22m3 w22m3_ortho 0 '' truncOct ⊆ truncOct := by
  rw [truncOct, image_hull]
  apply convexHull_min _ (convex_convexHull ℝ _)
  rintro _ ⟨v, hv, rfl⟩
  simp only [toPts, mem_insert_iff, mem_singleton_iff] at hv
  apply subset_convexHull
  rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [w22m3_pt] <;> norm_num [toPts]

set_option maxHeartbeats 4000000 in
theorem w22m4_sub : isoR w22m4 w22m4_ortho 0 '' truncOct ⊆ truncOct := by
  rw [truncOct, image_hull]
  apply convexHull_min _ (convex_convexHull ℝ _)
  rintro _ ⟨v, hv, rfl⟩
  simp only [toPts, mem_insert_iff, mem_singleton_iff] at hv
  apply subset_convexHull
  rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [w22m4_pt] <;> norm_num [toPts]

set_option maxHeartbeats 4000000 in
theorem w22m5_sub : isoR w22m5 w22m5_ortho 0 '' truncOct ⊆ truncOct := by
  rw [truncOct, image_hull]
  apply convexHull_min _ (convex_convexHull ℝ _)
  rintro _ ⟨v, hv, rfl⟩
  simp only [toPts, mem_insert_iff, mem_singleton_iff] at hv
  apply subset_convexHull
  rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [w22m5_pt] <;> norm_num [toPts]

set_option maxHeartbeats 4000000 in
theorem w22m6_sub : isoR w22m6 w22m6_ortho 0 '' truncOct ⊆ truncOct := by
  rw [truncOct, image_hull]
  apply convexHull_min _ (convex_convexHull ℝ _)
  rintro _ ⟨v, hv, rfl⟩
  simp only [toPts, mem_insert_iff, mem_singleton_iff] at hv
  apply subset_convexHull
  rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [w22m6_pt] <;> norm_num [toPts]

set_option maxHeartbeats 4000000 in
theorem w22m7_sub : isoR w22m7 w22m7_ortho 0 '' truncOct ⊆ truncOct := by
  rw [truncOct, image_hull]
  apply convexHull_min _ (convex_convexHull ℝ _)
  rintro _ ⟨v, hv, rfl⟩
  simp only [toPts, mem_insert_iff, mem_singleton_iff] at hv
  apply subset_convexHull
  rcases hv with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl <;> rw [w22m7_pt] <;> norm_num [toPts]

theorem tau22_sub : ∀ j, tau22 j '' truncOct ⊆ truncOct := by
  intro j; fin_cases j
  exacts [w22m0_sub, w22m1_sub, w22m2_sub, w22m3_sub, w22m4_sub, w22m5_sub, w22m6_sub, w22m7_sub]

/-- the wedge: `z ≥ 0`, between the directions `(1, t)` and `(-t, 1)` -/
def wedge22 (t : ℝ) : Set Space :=
  {z | 0 ≤ inner ℝ (!₂[0, 0, 1] : Space) z} ∩ {z | 0 ≤ inner ℝ (!₂[-t, 1, 0] : Space) z} ∩
    {z | 0 ≤ inner ℝ (!₂[1, t, 0] : Space) z}

theorem isClosed_wedge22 (t : ℝ) : IsClosed (wedge22 t) :=
  ((isClosed_le continuous_const (by fun_prop)).inter (isClosed_le continuous_const (by fun_prop))).inter
    (isClosed_le continuous_const (by fun_prop))

theorem convex_wedge22 (t : ℝ) : Convex ℝ (wedge22 t) :=
  ((convex_halfSpace_ge (isLinearMap_inner _) 0).inter (convex_halfSpace_ge (isLinearMap_inner _) 0)).inter
    (convex_halfSpace_ge (isLinearMap_inner _) 0)

variable (t : ℝ)

/-- **Goldberg's 7-XXII** (`1/2 < t < 2`; `t = 1/2` is 7-XXII-0): the part of the truncated octahedron in the wedge -/
def goldberg7XXII : Set Space := truncOct ∩ wedge22 t

variable {t}

theorem tau22_disj : Pairwise fun j k => Disjoint (interior (tau22 j '' wedge22 t)) (interior (tau22 k '' wedge22 t)) := by
  intro j k hjk
  fin_cases j <;> fin_cases k

  · exact absurd rfl hjk
  · refine disjoint_interior_of_sides (N := !₂[-1, -t, 0]) (ne_zero_of_coord 0 (by simp)) (c := 0) ?_ ?_
    · rintro _ ⟨c, ⟨⟨h1, h2⟩, h3⟩, rfl⟩
      simp only [mem_setOf_eq, inner3] at h1 h2 h3
      change inner ℝ _ (isoR w22m0 w22m0_ortho 0 c) ≤ 0
      rw [w22m0_apply]
      simp [inner3] at h1 h2 h3 ⊢; nlinarith
    · rintro _ ⟨c, ⟨⟨h1, h2⟩, h3⟩, rfl⟩
      simp only [mem_setOf_eq, inner3] at h1 h2 h3
      change 0 ≤ inner ℝ _ (isoR w22m1 w22m1_ortho 0 c)
      rw [w22m1_apply]
      simp [inner3] at h1 h2 h3 ⊢; nlinarith
  · refine disjoint_interior_of_sides (N := !₂[t, -1, 0]) (ne_zero_of_coord 1 (by simp)) (c := 0) ?_ ?_
    · rintro _ ⟨c, ⟨⟨h1, h2⟩, h3⟩, rfl⟩
      simp only [mem_setOf_eq, inner3] at h1 h2 h3
      change inner ℝ _ (isoR w22m0 w22m0_ortho 0 c) ≤ 0
      rw [w22m0_apply]
      simp [inner3] at h1 h2 h3 ⊢; nlinarith
    · rintro _ ⟨c, ⟨⟨h1, h2⟩, h3⟩, rfl⟩
      simp only [mem_setOf_eq, inner3] at h1 h2 h3
      change 0 ≤ inner ℝ _ (isoR w22m2 w22m2_ortho 0 c)
      rw [w22m2_apply]
      simp [inner3] at h1 h2 h3 ⊢; nlinarith
  · refine disjoint_interior_of_sides (N := !₂[t, -1, 0]) (ne_zero_of_coord 1 (by simp)) (c := 0) ?_ ?_
    · rintro _ ⟨c, ⟨⟨h1, h2⟩, h3⟩, rfl⟩
      simp only [mem_setOf_eq, inner3] at h1 h2 h3
      change inner ℝ _ (isoR w22m0 w22m0_ortho 0 c) ≤ 0
      rw [w22m0_apply]
      simp [inner3] at h1 h2 h3 ⊢; nlinarith
    · rintro _ ⟨c, ⟨⟨h1, h2⟩, h3⟩, rfl⟩
      simp only [mem_setOf_eq, inner3] at h1 h2 h3
      change 0 ≤ inner ℝ _ (isoR w22m3 w22m3_ortho 0 c)
      rw [w22m3_apply]
      simp [inner3] at h1 h2 h3 ⊢; nlinarith
  · refine disjoint_interior_of_sides (N := !₂[0, 0, -1]) (ne_zero_of_coord 2 (by simp)) (c := 0) ?_ ?_
    · rintro _ ⟨c, ⟨⟨h1, h2⟩, h3⟩, rfl⟩
      simp only [mem_setOf_eq, inner3] at h1 h2 h3
      change inner ℝ _ (isoR w22m0 w22m0_ortho 0 c) ≤ 0
      rw [w22m0_apply]
      simp [inner3] at h1 h2 h3 ⊢; nlinarith
    · rintro _ ⟨c, ⟨⟨h1, h2⟩, h3⟩, rfl⟩
      simp only [mem_setOf_eq, inner3] at h1 h2 h3
      change 0 ≤ inner ℝ _ (isoR w22m4 w22m4_ortho 0 c)
      rw [w22m4_apply]
      simp [inner3] at h1 h2 h3 ⊢; nlinarith
  · refine disjoint_interior_of_sides (N := !₂[0, 0, -1]) (ne_zero_of_coord 2 (by simp)) (c := 0) ?_ ?_
    · rintro _ ⟨c, ⟨⟨h1, h2⟩, h3⟩, rfl⟩
      simp only [mem_setOf_eq, inner3] at h1 h2 h3
      change inner ℝ _ (isoR w22m0 w22m0_ortho 0 c) ≤ 0
      rw [w22m0_apply]
      simp [inner3] at h1 h2 h3 ⊢; nlinarith
    · rintro _ ⟨c, ⟨⟨h1, h2⟩, h3⟩, rfl⟩
      simp only [mem_setOf_eq, inner3] at h1 h2 h3
      change 0 ≤ inner ℝ _ (isoR w22m5 w22m5_ortho 0 c)
      rw [w22m5_apply]
      simp [inner3] at h1 h2 h3 ⊢; nlinarith
  · refine disjoint_interior_of_sides (N := !₂[0, 0, -1]) (ne_zero_of_coord 2 (by simp)) (c := 0) ?_ ?_
    · rintro _ ⟨c, ⟨⟨h1, h2⟩, h3⟩, rfl⟩
      simp only [mem_setOf_eq, inner3] at h1 h2 h3
      change inner ℝ _ (isoR w22m0 w22m0_ortho 0 c) ≤ 0
      rw [w22m0_apply]
      simp [inner3] at h1 h2 h3 ⊢; nlinarith
    · rintro _ ⟨c, ⟨⟨h1, h2⟩, h3⟩, rfl⟩
      simp only [mem_setOf_eq, inner3] at h1 h2 h3
      change 0 ≤ inner ℝ _ (isoR w22m6 w22m6_ortho 0 c)
      rw [w22m6_apply]
      simp [inner3] at h1 h2 h3 ⊢; nlinarith
  · refine disjoint_interior_of_sides (N := !₂[0, 0, -1]) (ne_zero_of_coord 2 (by simp)) (c := 0) ?_ ?_
    · rintro _ ⟨c, ⟨⟨h1, h2⟩, h3⟩, rfl⟩
      simp only [mem_setOf_eq, inner3] at h1 h2 h3
      change inner ℝ _ (isoR w22m0 w22m0_ortho 0 c) ≤ 0
      rw [w22m0_apply]
      simp [inner3] at h1 h2 h3 ⊢; nlinarith
    · rintro _ ⟨c, ⟨⟨h1, h2⟩, h3⟩, rfl⟩
      simp only [mem_setOf_eq, inner3] at h1 h2 h3
      change 0 ≤ inner ℝ _ (isoR w22m7 w22m7_ortho 0 c)
      rw [w22m7_apply]
      simp [inner3] at h1 h2 h3 ⊢; nlinarith
  · refine disjoint_interior_of_sides (N := !₂[1, t, 0]) (ne_zero_of_coord 0 (by simp)) (c := 0) ?_ ?_
    · rintro _ ⟨c, ⟨⟨h1, h2⟩, h3⟩, rfl⟩
      simp only [mem_setOf_eq, inner3] at h1 h2 h3
      change inner ℝ _ (isoR w22m1 w22m1_ortho 0 c) ≤ 0
      rw [w22m1_apply]
      simp [inner3] at h1 h2 h3 ⊢; nlinarith
    · rintro _ ⟨c, ⟨⟨h1, h2⟩, h3⟩, rfl⟩
      simp only [mem_setOf_eq, inner3] at h1 h2 h3
      change 0 ≤ inner ℝ _ (isoR w22m0 w22m0_ortho 0 c)
      rw [w22m0_apply]
      simp [inner3] at h1 h2 h3 ⊢; nlinarith
  · exact absurd rfl hjk
  · refine disjoint_interior_of_sides (N := !₂[t, -1, 0]) (ne_zero_of_coord 1 (by simp)) (c := 0) ?_ ?_
    · rintro _ ⟨c, ⟨⟨h1, h2⟩, h3⟩, rfl⟩
      simp only [mem_setOf_eq, inner3] at h1 h2 h3
      change inner ℝ _ (isoR w22m1 w22m1_ortho 0 c) ≤ 0
      rw [w22m1_apply]
      simp [inner3] at h1 h2 h3 ⊢; nlinarith
    · rintro _ ⟨c, ⟨⟨h1, h2⟩, h3⟩, rfl⟩
      simp only [mem_setOf_eq, inner3] at h1 h2 h3
      change 0 ≤ inner ℝ _ (isoR w22m2 w22m2_ortho 0 c)
      rw [w22m2_apply]
      simp [inner3] at h1 h2 h3 ⊢; nlinarith
  · refine disjoint_interior_of_sides (N := !₂[1, t, 0]) (ne_zero_of_coord 0 (by simp)) (c := 0) ?_ ?_
    · rintro _ ⟨c, ⟨⟨h1, h2⟩, h3⟩, rfl⟩
      simp only [mem_setOf_eq, inner3] at h1 h2 h3
      change inner ℝ _ (isoR w22m1 w22m1_ortho 0 c) ≤ 0
      rw [w22m1_apply]
      simp [inner3] at h1 h2 h3 ⊢; nlinarith
    · rintro _ ⟨c, ⟨⟨h1, h2⟩, h3⟩, rfl⟩
      simp only [mem_setOf_eq, inner3] at h1 h2 h3
      change 0 ≤ inner ℝ _ (isoR w22m3 w22m3_ortho 0 c)
      rw [w22m3_apply]
      simp [inner3] at h1 h2 h3 ⊢; nlinarith
  · refine disjoint_interior_of_sides (N := !₂[0, 0, -1]) (ne_zero_of_coord 2 (by simp)) (c := 0) ?_ ?_
    · rintro _ ⟨c, ⟨⟨h1, h2⟩, h3⟩, rfl⟩
      simp only [mem_setOf_eq, inner3] at h1 h2 h3
      change inner ℝ _ (isoR w22m1 w22m1_ortho 0 c) ≤ 0
      rw [w22m1_apply]
      simp [inner3] at h1 h2 h3 ⊢; nlinarith
    · rintro _ ⟨c, ⟨⟨h1, h2⟩, h3⟩, rfl⟩
      simp only [mem_setOf_eq, inner3] at h1 h2 h3
      change 0 ≤ inner ℝ _ (isoR w22m4 w22m4_ortho 0 c)
      rw [w22m4_apply]
      simp [inner3] at h1 h2 h3 ⊢; nlinarith
  · refine disjoint_interior_of_sides (N := !₂[0, 0, -1]) (ne_zero_of_coord 2 (by simp)) (c := 0) ?_ ?_
    · rintro _ ⟨c, ⟨⟨h1, h2⟩, h3⟩, rfl⟩
      simp only [mem_setOf_eq, inner3] at h1 h2 h3
      change inner ℝ _ (isoR w22m1 w22m1_ortho 0 c) ≤ 0
      rw [w22m1_apply]
      simp [inner3] at h1 h2 h3 ⊢; nlinarith
    · rintro _ ⟨c, ⟨⟨h1, h2⟩, h3⟩, rfl⟩
      simp only [mem_setOf_eq, inner3] at h1 h2 h3
      change 0 ≤ inner ℝ _ (isoR w22m5 w22m5_ortho 0 c)
      rw [w22m5_apply]
      simp [inner3] at h1 h2 h3 ⊢; nlinarith
  · refine disjoint_interior_of_sides (N := !₂[0, 0, -1]) (ne_zero_of_coord 2 (by simp)) (c := 0) ?_ ?_
    · rintro _ ⟨c, ⟨⟨h1, h2⟩, h3⟩, rfl⟩
      simp only [mem_setOf_eq, inner3] at h1 h2 h3
      change inner ℝ _ (isoR w22m1 w22m1_ortho 0 c) ≤ 0
      rw [w22m1_apply]
      simp [inner3] at h1 h2 h3 ⊢; nlinarith
    · rintro _ ⟨c, ⟨⟨h1, h2⟩, h3⟩, rfl⟩
      simp only [mem_setOf_eq, inner3] at h1 h2 h3
      change 0 ≤ inner ℝ _ (isoR w22m6 w22m6_ortho 0 c)
      rw [w22m6_apply]
      simp [inner3] at h1 h2 h3 ⊢; nlinarith
  · refine disjoint_interior_of_sides (N := !₂[0, 0, -1]) (ne_zero_of_coord 2 (by simp)) (c := 0) ?_ ?_
    · rintro _ ⟨c, ⟨⟨h1, h2⟩, h3⟩, rfl⟩
      simp only [mem_setOf_eq, inner3] at h1 h2 h3
      change inner ℝ _ (isoR w22m1 w22m1_ortho 0 c) ≤ 0
      rw [w22m1_apply]
      simp [inner3] at h1 h2 h3 ⊢; nlinarith
    · rintro _ ⟨c, ⟨⟨h1, h2⟩, h3⟩, rfl⟩
      simp only [mem_setOf_eq, inner3] at h1 h2 h3
      change 0 ≤ inner ℝ _ (isoR w22m7 w22m7_ortho 0 c)
      rw [w22m7_apply]
      simp [inner3] at h1 h2 h3 ⊢; nlinarith
  · refine disjoint_interior_of_sides (N := !₂[-t, 1, 0]) (ne_zero_of_coord 1 (by simp)) (c := 0) ?_ ?_
    · rintro _ ⟨c, ⟨⟨h1, h2⟩, h3⟩, rfl⟩
      simp only [mem_setOf_eq, inner3] at h1 h2 h3
      change inner ℝ _ (isoR w22m2 w22m2_ortho 0 c) ≤ 0
      rw [w22m2_apply]
      simp [inner3] at h1 h2 h3 ⊢; nlinarith
    · rintro _ ⟨c, ⟨⟨h1, h2⟩, h3⟩, rfl⟩
      simp only [mem_setOf_eq, inner3] at h1 h2 h3
      change 0 ≤ inner ℝ _ (isoR w22m0 w22m0_ortho 0 c)
      rw [w22m0_apply]
      simp [inner3] at h1 h2 h3 ⊢; nlinarith
  · refine disjoint_interior_of_sides (N := !₂[-t, 1, 0]) (ne_zero_of_coord 1 (by simp)) (c := 0) ?_ ?_
    · rintro _ ⟨c, ⟨⟨h1, h2⟩, h3⟩, rfl⟩
      simp only [mem_setOf_eq, inner3] at h1 h2 h3
      change inner ℝ _ (isoR w22m2 w22m2_ortho 0 c) ≤ 0
      rw [w22m2_apply]
      simp [inner3] at h1 h2 h3 ⊢; nlinarith
    · rintro _ ⟨c, ⟨⟨h1, h2⟩, h3⟩, rfl⟩
      simp only [mem_setOf_eq, inner3] at h1 h2 h3
      change 0 ≤ inner ℝ _ (isoR w22m1 w22m1_ortho 0 c)
      rw [w22m1_apply]
      simp [inner3] at h1 h2 h3 ⊢; nlinarith
  · exact absurd rfl hjk
  · refine disjoint_interior_of_sides (N := !₂[1, t, 0]) (ne_zero_of_coord 0 (by simp)) (c := 0) ?_ ?_
    · rintro _ ⟨c, ⟨⟨h1, h2⟩, h3⟩, rfl⟩
      simp only [mem_setOf_eq, inner3] at h1 h2 h3
      change inner ℝ _ (isoR w22m2 w22m2_ortho 0 c) ≤ 0
      rw [w22m2_apply]
      simp [inner3] at h1 h2 h3 ⊢; nlinarith
    · rintro _ ⟨c, ⟨⟨h1, h2⟩, h3⟩, rfl⟩
      simp only [mem_setOf_eq, inner3] at h1 h2 h3
      change 0 ≤ inner ℝ _ (isoR w22m3 w22m3_ortho 0 c)
      rw [w22m3_apply]
      simp [inner3] at h1 h2 h3 ⊢; nlinarith
  · refine disjoint_interior_of_sides (N := !₂[0, 0, -1]) (ne_zero_of_coord 2 (by simp)) (c := 0) ?_ ?_
    · rintro _ ⟨c, ⟨⟨h1, h2⟩, h3⟩, rfl⟩
      simp only [mem_setOf_eq, inner3] at h1 h2 h3
      change inner ℝ _ (isoR w22m2 w22m2_ortho 0 c) ≤ 0
      rw [w22m2_apply]
      simp [inner3] at h1 h2 h3 ⊢; nlinarith
    · rintro _ ⟨c, ⟨⟨h1, h2⟩, h3⟩, rfl⟩
      simp only [mem_setOf_eq, inner3] at h1 h2 h3
      change 0 ≤ inner ℝ _ (isoR w22m4 w22m4_ortho 0 c)
      rw [w22m4_apply]
      simp [inner3] at h1 h2 h3 ⊢; nlinarith
  · refine disjoint_interior_of_sides (N := !₂[0, 0, -1]) (ne_zero_of_coord 2 (by simp)) (c := 0) ?_ ?_
    · rintro _ ⟨c, ⟨⟨h1, h2⟩, h3⟩, rfl⟩
      simp only [mem_setOf_eq, inner3] at h1 h2 h3
      change inner ℝ _ (isoR w22m2 w22m2_ortho 0 c) ≤ 0
      rw [w22m2_apply]
      simp [inner3] at h1 h2 h3 ⊢; nlinarith
    · rintro _ ⟨c, ⟨⟨h1, h2⟩, h3⟩, rfl⟩
      simp only [mem_setOf_eq, inner3] at h1 h2 h3
      change 0 ≤ inner ℝ _ (isoR w22m5 w22m5_ortho 0 c)
      rw [w22m5_apply]
      simp [inner3] at h1 h2 h3 ⊢; nlinarith
  · refine disjoint_interior_of_sides (N := !₂[0, 0, -1]) (ne_zero_of_coord 2 (by simp)) (c := 0) ?_ ?_
    · rintro _ ⟨c, ⟨⟨h1, h2⟩, h3⟩, rfl⟩
      simp only [mem_setOf_eq, inner3] at h1 h2 h3
      change inner ℝ _ (isoR w22m2 w22m2_ortho 0 c) ≤ 0
      rw [w22m2_apply]
      simp [inner3] at h1 h2 h3 ⊢; nlinarith
    · rintro _ ⟨c, ⟨⟨h1, h2⟩, h3⟩, rfl⟩
      simp only [mem_setOf_eq, inner3] at h1 h2 h3
      change 0 ≤ inner ℝ _ (isoR w22m6 w22m6_ortho 0 c)
      rw [w22m6_apply]
      simp [inner3] at h1 h2 h3 ⊢; nlinarith
  · refine disjoint_interior_of_sides (N := !₂[0, 0, -1]) (ne_zero_of_coord 2 (by simp)) (c := 0) ?_ ?_
    · rintro _ ⟨c, ⟨⟨h1, h2⟩, h3⟩, rfl⟩
      simp only [mem_setOf_eq, inner3] at h1 h2 h3
      change inner ℝ _ (isoR w22m2 w22m2_ortho 0 c) ≤ 0
      rw [w22m2_apply]
      simp [inner3] at h1 h2 h3 ⊢; nlinarith
    · rintro _ ⟨c, ⟨⟨h1, h2⟩, h3⟩, rfl⟩
      simp only [mem_setOf_eq, inner3] at h1 h2 h3
      change 0 ≤ inner ℝ _ (isoR w22m7 w22m7_ortho 0 c)
      rw [w22m7_apply]
      simp [inner3] at h1 h2 h3 ⊢; nlinarith
  · refine disjoint_interior_of_sides (N := !₂[-t, 1, 0]) (ne_zero_of_coord 1 (by simp)) (c := 0) ?_ ?_
    · rintro _ ⟨c, ⟨⟨h1, h2⟩, h3⟩, rfl⟩
      simp only [mem_setOf_eq, inner3] at h1 h2 h3
      change inner ℝ _ (isoR w22m3 w22m3_ortho 0 c) ≤ 0
      rw [w22m3_apply]
      simp [inner3] at h1 h2 h3 ⊢; nlinarith
    · rintro _ ⟨c, ⟨⟨h1, h2⟩, h3⟩, rfl⟩
      simp only [mem_setOf_eq, inner3] at h1 h2 h3
      change 0 ≤ inner ℝ _ (isoR w22m0 w22m0_ortho 0 c)
      rw [w22m0_apply]
      simp [inner3] at h1 h2 h3 ⊢; nlinarith
  · refine disjoint_interior_of_sides (N := !₂[-1, -t, 0]) (ne_zero_of_coord 0 (by simp)) (c := 0) ?_ ?_
    · rintro _ ⟨c, ⟨⟨h1, h2⟩, h3⟩, rfl⟩
      simp only [mem_setOf_eq, inner3] at h1 h2 h3
      change inner ℝ _ (isoR w22m3 w22m3_ortho 0 c) ≤ 0
      rw [w22m3_apply]
      simp [inner3] at h1 h2 h3 ⊢; nlinarith
    · rintro _ ⟨c, ⟨⟨h1, h2⟩, h3⟩, rfl⟩
      simp only [mem_setOf_eq, inner3] at h1 h2 h3
      change 0 ≤ inner ℝ _ (isoR w22m1 w22m1_ortho 0 c)
      rw [w22m1_apply]
      simp [inner3] at h1 h2 h3 ⊢; nlinarith
  · refine disjoint_interior_of_sides (N := !₂[-1, -t, 0]) (ne_zero_of_coord 0 (by simp)) (c := 0) ?_ ?_
    · rintro _ ⟨c, ⟨⟨h1, h2⟩, h3⟩, rfl⟩
      simp only [mem_setOf_eq, inner3] at h1 h2 h3
      change inner ℝ _ (isoR w22m3 w22m3_ortho 0 c) ≤ 0
      rw [w22m3_apply]
      simp [inner3] at h1 h2 h3 ⊢; nlinarith
    · rintro _ ⟨c, ⟨⟨h1, h2⟩, h3⟩, rfl⟩
      simp only [mem_setOf_eq, inner3] at h1 h2 h3
      change 0 ≤ inner ℝ _ (isoR w22m2 w22m2_ortho 0 c)
      rw [w22m2_apply]
      simp [inner3] at h1 h2 h3 ⊢; nlinarith
  · exact absurd rfl hjk
  · refine disjoint_interior_of_sides (N := !₂[0, 0, -1]) (ne_zero_of_coord 2 (by simp)) (c := 0) ?_ ?_
    · rintro _ ⟨c, ⟨⟨h1, h2⟩, h3⟩, rfl⟩
      simp only [mem_setOf_eq, inner3] at h1 h2 h3
      change inner ℝ _ (isoR w22m3 w22m3_ortho 0 c) ≤ 0
      rw [w22m3_apply]
      simp [inner3] at h1 h2 h3 ⊢; nlinarith
    · rintro _ ⟨c, ⟨⟨h1, h2⟩, h3⟩, rfl⟩
      simp only [mem_setOf_eq, inner3] at h1 h2 h3
      change 0 ≤ inner ℝ _ (isoR w22m4 w22m4_ortho 0 c)
      rw [w22m4_apply]
      simp [inner3] at h1 h2 h3 ⊢; nlinarith
  · refine disjoint_interior_of_sides (N := !₂[0, 0, -1]) (ne_zero_of_coord 2 (by simp)) (c := 0) ?_ ?_
    · rintro _ ⟨c, ⟨⟨h1, h2⟩, h3⟩, rfl⟩
      simp only [mem_setOf_eq, inner3] at h1 h2 h3
      change inner ℝ _ (isoR w22m3 w22m3_ortho 0 c) ≤ 0
      rw [w22m3_apply]
      simp [inner3] at h1 h2 h3 ⊢; nlinarith
    · rintro _ ⟨c, ⟨⟨h1, h2⟩, h3⟩, rfl⟩
      simp only [mem_setOf_eq, inner3] at h1 h2 h3
      change 0 ≤ inner ℝ _ (isoR w22m5 w22m5_ortho 0 c)
      rw [w22m5_apply]
      simp [inner3] at h1 h2 h3 ⊢; nlinarith
  · refine disjoint_interior_of_sides (N := !₂[0, 0, -1]) (ne_zero_of_coord 2 (by simp)) (c := 0) ?_ ?_
    · rintro _ ⟨c, ⟨⟨h1, h2⟩, h3⟩, rfl⟩
      simp only [mem_setOf_eq, inner3] at h1 h2 h3
      change inner ℝ _ (isoR w22m3 w22m3_ortho 0 c) ≤ 0
      rw [w22m3_apply]
      simp [inner3] at h1 h2 h3 ⊢; nlinarith
    · rintro _ ⟨c, ⟨⟨h1, h2⟩, h3⟩, rfl⟩
      simp only [mem_setOf_eq, inner3] at h1 h2 h3
      change 0 ≤ inner ℝ _ (isoR w22m6 w22m6_ortho 0 c)
      rw [w22m6_apply]
      simp [inner3] at h1 h2 h3 ⊢; nlinarith
  · refine disjoint_interior_of_sides (N := !₂[0, 0, -1]) (ne_zero_of_coord 2 (by simp)) (c := 0) ?_ ?_
    · rintro _ ⟨c, ⟨⟨h1, h2⟩, h3⟩, rfl⟩
      simp only [mem_setOf_eq, inner3] at h1 h2 h3
      change inner ℝ _ (isoR w22m3 w22m3_ortho 0 c) ≤ 0
      rw [w22m3_apply]
      simp [inner3] at h1 h2 h3 ⊢; nlinarith
    · rintro _ ⟨c, ⟨⟨h1, h2⟩, h3⟩, rfl⟩
      simp only [mem_setOf_eq, inner3] at h1 h2 h3
      change 0 ≤ inner ℝ _ (isoR w22m7 w22m7_ortho 0 c)
      rw [w22m7_apply]
      simp [inner3] at h1 h2 h3 ⊢; nlinarith
  · refine disjoint_interior_of_sides (N := !₂[0, 0, 1]) (ne_zero_of_coord 2 (by simp)) (c := 0) ?_ ?_
    · rintro _ ⟨c, ⟨⟨h1, h2⟩, h3⟩, rfl⟩
      simp only [mem_setOf_eq, inner3] at h1 h2 h3
      change inner ℝ _ (isoR w22m4 w22m4_ortho 0 c) ≤ 0
      rw [w22m4_apply]
      simp [inner3] at h1 h2 h3 ⊢; nlinarith
    · rintro _ ⟨c, ⟨⟨h1, h2⟩, h3⟩, rfl⟩
      simp only [mem_setOf_eq, inner3] at h1 h2 h3
      change 0 ≤ inner ℝ _ (isoR w22m0 w22m0_ortho 0 c)
      rw [w22m0_apply]
      simp [inner3] at h1 h2 h3 ⊢; nlinarith
  · refine disjoint_interior_of_sides (N := !₂[0, 0, 1]) (ne_zero_of_coord 2 (by simp)) (c := 0) ?_ ?_
    · rintro _ ⟨c, ⟨⟨h1, h2⟩, h3⟩, rfl⟩
      simp only [mem_setOf_eq, inner3] at h1 h2 h3
      change inner ℝ _ (isoR w22m4 w22m4_ortho 0 c) ≤ 0
      rw [w22m4_apply]
      simp [inner3] at h1 h2 h3 ⊢; nlinarith
    · rintro _ ⟨c, ⟨⟨h1, h2⟩, h3⟩, rfl⟩
      simp only [mem_setOf_eq, inner3] at h1 h2 h3
      change 0 ≤ inner ℝ _ (isoR w22m1 w22m1_ortho 0 c)
      rw [w22m1_apply]
      simp [inner3] at h1 h2 h3 ⊢; nlinarith
  · refine disjoint_interior_of_sides (N := !₂[0, 0, 1]) (ne_zero_of_coord 2 (by simp)) (c := 0) ?_ ?_
    · rintro _ ⟨c, ⟨⟨h1, h2⟩, h3⟩, rfl⟩
      simp only [mem_setOf_eq, inner3] at h1 h2 h3
      change inner ℝ _ (isoR w22m4 w22m4_ortho 0 c) ≤ 0
      rw [w22m4_apply]
      simp [inner3] at h1 h2 h3 ⊢; nlinarith
    · rintro _ ⟨c, ⟨⟨h1, h2⟩, h3⟩, rfl⟩
      simp only [mem_setOf_eq, inner3] at h1 h2 h3
      change 0 ≤ inner ℝ _ (isoR w22m2 w22m2_ortho 0 c)
      rw [w22m2_apply]
      simp [inner3] at h1 h2 h3 ⊢; nlinarith
  · refine disjoint_interior_of_sides (N := !₂[0, 0, 1]) (ne_zero_of_coord 2 (by simp)) (c := 0) ?_ ?_
    · rintro _ ⟨c, ⟨⟨h1, h2⟩, h3⟩, rfl⟩
      simp only [mem_setOf_eq, inner3] at h1 h2 h3
      change inner ℝ _ (isoR w22m4 w22m4_ortho 0 c) ≤ 0
      rw [w22m4_apply]
      simp [inner3] at h1 h2 h3 ⊢; nlinarith
    · rintro _ ⟨c, ⟨⟨h1, h2⟩, h3⟩, rfl⟩
      simp only [mem_setOf_eq, inner3] at h1 h2 h3
      change 0 ≤ inner ℝ _ (isoR w22m3 w22m3_ortho 0 c)
      rw [w22m3_apply]
      simp [inner3] at h1 h2 h3 ⊢; nlinarith
  · exact absurd rfl hjk
  · refine disjoint_interior_of_sides (N := !₂[t, 1, 0]) (ne_zero_of_coord 1 (by simp)) (c := 0) ?_ ?_
    · rintro _ ⟨c, ⟨⟨h1, h2⟩, h3⟩, rfl⟩
      simp only [mem_setOf_eq, inner3] at h1 h2 h3
      change inner ℝ _ (isoR w22m4 w22m4_ortho 0 c) ≤ 0
      rw [w22m4_apply]
      simp [inner3] at h1 h2 h3 ⊢; nlinarith
    · rintro _ ⟨c, ⟨⟨h1, h2⟩, h3⟩, rfl⟩
      simp only [mem_setOf_eq, inner3] at h1 h2 h3
      change 0 ≤ inner ℝ _ (isoR w22m5 w22m5_ortho 0 c)
      rw [w22m5_apply]
      simp [inner3] at h1 h2 h3 ⊢; nlinarith
  · refine disjoint_interior_of_sides (N := !₂[1, -t, 0]) (ne_zero_of_coord 0 (by simp)) (c := 0) ?_ ?_
    · rintro _ ⟨c, ⟨⟨h1, h2⟩, h3⟩, rfl⟩
      simp only [mem_setOf_eq, inner3] at h1 h2 h3
      change inner ℝ _ (isoR w22m4 w22m4_ortho 0 c) ≤ 0
      rw [w22m4_apply]
      simp [inner3] at h1 h2 h3 ⊢; nlinarith
    · rintro _ ⟨c, ⟨⟨h1, h2⟩, h3⟩, rfl⟩
      simp only [mem_setOf_eq, inner3] at h1 h2 h3
      change 0 ≤ inner ℝ _ (isoR w22m6 w22m6_ortho 0 c)
      rw [w22m6_apply]
      simp [inner3] at h1 h2 h3 ⊢; nlinarith
  · refine disjoint_interior_of_sides (N := !₂[1, -t, 0]) (ne_zero_of_coord 0 (by simp)) (c := 0) ?_ ?_
    · rintro _ ⟨c, ⟨⟨h1, h2⟩, h3⟩, rfl⟩
      simp only [mem_setOf_eq, inner3] at h1 h2 h3
      change inner ℝ _ (isoR w22m4 w22m4_ortho 0 c) ≤ 0
      rw [w22m4_apply]
      simp [inner3] at h1 h2 h3 ⊢; nlinarith
    · rintro _ ⟨c, ⟨⟨h1, h2⟩, h3⟩, rfl⟩
      simp only [mem_setOf_eq, inner3] at h1 h2 h3
      change 0 ≤ inner ℝ _ (isoR w22m7 w22m7_ortho 0 c)
      rw [w22m7_apply]
      simp [inner3] at h1 h2 h3 ⊢; nlinarith
  · refine disjoint_interior_of_sides (N := !₂[0, 0, 1]) (ne_zero_of_coord 2 (by simp)) (c := 0) ?_ ?_
    · rintro _ ⟨c, ⟨⟨h1, h2⟩, h3⟩, rfl⟩
      simp only [mem_setOf_eq, inner3] at h1 h2 h3
      change inner ℝ _ (isoR w22m5 w22m5_ortho 0 c) ≤ 0
      rw [w22m5_apply]
      simp [inner3] at h1 h2 h3 ⊢; nlinarith
    · rintro _ ⟨c, ⟨⟨h1, h2⟩, h3⟩, rfl⟩
      simp only [mem_setOf_eq, inner3] at h1 h2 h3
      change 0 ≤ inner ℝ _ (isoR w22m0 w22m0_ortho 0 c)
      rw [w22m0_apply]
      simp [inner3] at h1 h2 h3 ⊢; nlinarith
  · refine disjoint_interior_of_sides (N := !₂[0, 0, 1]) (ne_zero_of_coord 2 (by simp)) (c := 0) ?_ ?_
    · rintro _ ⟨c, ⟨⟨h1, h2⟩, h3⟩, rfl⟩
      simp only [mem_setOf_eq, inner3] at h1 h2 h3
      change inner ℝ _ (isoR w22m5 w22m5_ortho 0 c) ≤ 0
      rw [w22m5_apply]
      simp [inner3] at h1 h2 h3 ⊢; nlinarith
    · rintro _ ⟨c, ⟨⟨h1, h2⟩, h3⟩, rfl⟩
      simp only [mem_setOf_eq, inner3] at h1 h2 h3
      change 0 ≤ inner ℝ _ (isoR w22m1 w22m1_ortho 0 c)
      rw [w22m1_apply]
      simp [inner3] at h1 h2 h3 ⊢; nlinarith
  · refine disjoint_interior_of_sides (N := !₂[0, 0, 1]) (ne_zero_of_coord 2 (by simp)) (c := 0) ?_ ?_
    · rintro _ ⟨c, ⟨⟨h1, h2⟩, h3⟩, rfl⟩
      simp only [mem_setOf_eq, inner3] at h1 h2 h3
      change inner ℝ _ (isoR w22m5 w22m5_ortho 0 c) ≤ 0
      rw [w22m5_apply]
      simp [inner3] at h1 h2 h3 ⊢; nlinarith
    · rintro _ ⟨c, ⟨⟨h1, h2⟩, h3⟩, rfl⟩
      simp only [mem_setOf_eq, inner3] at h1 h2 h3
      change 0 ≤ inner ℝ _ (isoR w22m2 w22m2_ortho 0 c)
      rw [w22m2_apply]
      simp [inner3] at h1 h2 h3 ⊢; nlinarith
  · refine disjoint_interior_of_sides (N := !₂[0, 0, 1]) (ne_zero_of_coord 2 (by simp)) (c := 0) ?_ ?_
    · rintro _ ⟨c, ⟨⟨h1, h2⟩, h3⟩, rfl⟩
      simp only [mem_setOf_eq, inner3] at h1 h2 h3
      change inner ℝ _ (isoR w22m5 w22m5_ortho 0 c) ≤ 0
      rw [w22m5_apply]
      simp [inner3] at h1 h2 h3 ⊢; nlinarith
    · rintro _ ⟨c, ⟨⟨h1, h2⟩, h3⟩, rfl⟩
      simp only [mem_setOf_eq, inner3] at h1 h2 h3
      change 0 ≤ inner ℝ _ (isoR w22m3 w22m3_ortho 0 c)
      rw [w22m3_apply]
      simp [inner3] at h1 h2 h3 ⊢; nlinarith
  · refine disjoint_interior_of_sides (N := !₂[-t, -1, 0]) (ne_zero_of_coord 1 (by simp)) (c := 0) ?_ ?_
    · rintro _ ⟨c, ⟨⟨h1, h2⟩, h3⟩, rfl⟩
      simp only [mem_setOf_eq, inner3] at h1 h2 h3
      change inner ℝ _ (isoR w22m5 w22m5_ortho 0 c) ≤ 0
      rw [w22m5_apply]
      simp [inner3] at h1 h2 h3 ⊢; nlinarith
    · rintro _ ⟨c, ⟨⟨h1, h2⟩, h3⟩, rfl⟩
      simp only [mem_setOf_eq, inner3] at h1 h2 h3
      change 0 ≤ inner ℝ _ (isoR w22m4 w22m4_ortho 0 c)
      rw [w22m4_apply]
      simp [inner3] at h1 h2 h3 ⊢; nlinarith
  · exact absurd rfl hjk
  · refine disjoint_interior_of_sides (N := !₂[1, -t, 0]) (ne_zero_of_coord 0 (by simp)) (c := 0) ?_ ?_
    · rintro _ ⟨c, ⟨⟨h1, h2⟩, h3⟩, rfl⟩
      simp only [mem_setOf_eq, inner3] at h1 h2 h3
      change inner ℝ _ (isoR w22m5 w22m5_ortho 0 c) ≤ 0
      rw [w22m5_apply]
      simp [inner3] at h1 h2 h3 ⊢; nlinarith
    · rintro _ ⟨c, ⟨⟨h1, h2⟩, h3⟩, rfl⟩
      simp only [mem_setOf_eq, inner3] at h1 h2 h3
      change 0 ≤ inner ℝ _ (isoR w22m6 w22m6_ortho 0 c)
      rw [w22m6_apply]
      simp [inner3] at h1 h2 h3 ⊢; nlinarith
  · refine disjoint_interior_of_sides (N := !₂[-t, -1, 0]) (ne_zero_of_coord 1 (by simp)) (c := 0) ?_ ?_
    · rintro _ ⟨c, ⟨⟨h1, h2⟩, h3⟩, rfl⟩
      simp only [mem_setOf_eq, inner3] at h1 h2 h3
      change inner ℝ _ (isoR w22m5 w22m5_ortho 0 c) ≤ 0
      rw [w22m5_apply]
      simp [inner3] at h1 h2 h3 ⊢; nlinarith
    · rintro _ ⟨c, ⟨⟨h1, h2⟩, h3⟩, rfl⟩
      simp only [mem_setOf_eq, inner3] at h1 h2 h3
      change 0 ≤ inner ℝ _ (isoR w22m7 w22m7_ortho 0 c)
      rw [w22m7_apply]
      simp [inner3] at h1 h2 h3 ⊢; nlinarith
  · refine disjoint_interior_of_sides (N := !₂[0, 0, 1]) (ne_zero_of_coord 2 (by simp)) (c := 0) ?_ ?_
    · rintro _ ⟨c, ⟨⟨h1, h2⟩, h3⟩, rfl⟩
      simp only [mem_setOf_eq, inner3] at h1 h2 h3
      change inner ℝ _ (isoR w22m6 w22m6_ortho 0 c) ≤ 0
      rw [w22m6_apply]
      simp [inner3] at h1 h2 h3 ⊢; nlinarith
    · rintro _ ⟨c, ⟨⟨h1, h2⟩, h3⟩, rfl⟩
      simp only [mem_setOf_eq, inner3] at h1 h2 h3
      change 0 ≤ inner ℝ _ (isoR w22m0 w22m0_ortho 0 c)
      rw [w22m0_apply]
      simp [inner3] at h1 h2 h3 ⊢; nlinarith
  · refine disjoint_interior_of_sides (N := !₂[0, 0, 1]) (ne_zero_of_coord 2 (by simp)) (c := 0) ?_ ?_
    · rintro _ ⟨c, ⟨⟨h1, h2⟩, h3⟩, rfl⟩
      simp only [mem_setOf_eq, inner3] at h1 h2 h3
      change inner ℝ _ (isoR w22m6 w22m6_ortho 0 c) ≤ 0
      rw [w22m6_apply]
      simp [inner3] at h1 h2 h3 ⊢; nlinarith
    · rintro _ ⟨c, ⟨⟨h1, h2⟩, h3⟩, rfl⟩
      simp only [mem_setOf_eq, inner3] at h1 h2 h3
      change 0 ≤ inner ℝ _ (isoR w22m1 w22m1_ortho 0 c)
      rw [w22m1_apply]
      simp [inner3] at h1 h2 h3 ⊢; nlinarith
  · refine disjoint_interior_of_sides (N := !₂[0, 0, 1]) (ne_zero_of_coord 2 (by simp)) (c := 0) ?_ ?_
    · rintro _ ⟨c, ⟨⟨h1, h2⟩, h3⟩, rfl⟩
      simp only [mem_setOf_eq, inner3] at h1 h2 h3
      change inner ℝ _ (isoR w22m6 w22m6_ortho 0 c) ≤ 0
      rw [w22m6_apply]
      simp [inner3] at h1 h2 h3 ⊢; nlinarith
    · rintro _ ⟨c, ⟨⟨h1, h2⟩, h3⟩, rfl⟩
      simp only [mem_setOf_eq, inner3] at h1 h2 h3
      change 0 ≤ inner ℝ _ (isoR w22m2 w22m2_ortho 0 c)
      rw [w22m2_apply]
      simp [inner3] at h1 h2 h3 ⊢; nlinarith
  · refine disjoint_interior_of_sides (N := !₂[0, 0, 1]) (ne_zero_of_coord 2 (by simp)) (c := 0) ?_ ?_
    · rintro _ ⟨c, ⟨⟨h1, h2⟩, h3⟩, rfl⟩
      simp only [mem_setOf_eq, inner3] at h1 h2 h3
      change inner ℝ _ (isoR w22m6 w22m6_ortho 0 c) ≤ 0
      rw [w22m6_apply]
      simp [inner3] at h1 h2 h3 ⊢; nlinarith
    · rintro _ ⟨c, ⟨⟨h1, h2⟩, h3⟩, rfl⟩
      simp only [mem_setOf_eq, inner3] at h1 h2 h3
      change 0 ≤ inner ℝ _ (isoR w22m3 w22m3_ortho 0 c)
      rw [w22m3_apply]
      simp [inner3] at h1 h2 h3 ⊢; nlinarith
  · refine disjoint_interior_of_sides (N := !₂[-1, t, 0]) (ne_zero_of_coord 0 (by simp)) (c := 0) ?_ ?_
    · rintro _ ⟨c, ⟨⟨h1, h2⟩, h3⟩, rfl⟩
      simp only [mem_setOf_eq, inner3] at h1 h2 h3
      change inner ℝ _ (isoR w22m6 w22m6_ortho 0 c) ≤ 0
      rw [w22m6_apply]
      simp [inner3] at h1 h2 h3 ⊢; nlinarith
    · rintro _ ⟨c, ⟨⟨h1, h2⟩, h3⟩, rfl⟩
      simp only [mem_setOf_eq, inner3] at h1 h2 h3
      change 0 ≤ inner ℝ _ (isoR w22m4 w22m4_ortho 0 c)
      rw [w22m4_apply]
      simp [inner3] at h1 h2 h3 ⊢; nlinarith
  · refine disjoint_interior_of_sides (N := !₂[-1, t, 0]) (ne_zero_of_coord 0 (by simp)) (c := 0) ?_ ?_
    · rintro _ ⟨c, ⟨⟨h1, h2⟩, h3⟩, rfl⟩
      simp only [mem_setOf_eq, inner3] at h1 h2 h3
      change inner ℝ _ (isoR w22m6 w22m6_ortho 0 c) ≤ 0
      rw [w22m6_apply]
      simp [inner3] at h1 h2 h3 ⊢; nlinarith
    · rintro _ ⟨c, ⟨⟨h1, h2⟩, h3⟩, rfl⟩
      simp only [mem_setOf_eq, inner3] at h1 h2 h3
      change 0 ≤ inner ℝ _ (isoR w22m5 w22m5_ortho 0 c)
      rw [w22m5_apply]
      simp [inner3] at h1 h2 h3 ⊢; nlinarith
  · exact absurd rfl hjk
  · refine disjoint_interior_of_sides (N := !₂[-t, -1, 0]) (ne_zero_of_coord 1 (by simp)) (c := 0) ?_ ?_
    · rintro _ ⟨c, ⟨⟨h1, h2⟩, h3⟩, rfl⟩
      simp only [mem_setOf_eq, inner3] at h1 h2 h3
      change inner ℝ _ (isoR w22m6 w22m6_ortho 0 c) ≤ 0
      rw [w22m6_apply]
      simp [inner3] at h1 h2 h3 ⊢; nlinarith
    · rintro _ ⟨c, ⟨⟨h1, h2⟩, h3⟩, rfl⟩
      simp only [mem_setOf_eq, inner3] at h1 h2 h3
      change 0 ≤ inner ℝ _ (isoR w22m7 w22m7_ortho 0 c)
      rw [w22m7_apply]
      simp [inner3] at h1 h2 h3 ⊢; nlinarith
  · refine disjoint_interior_of_sides (N := !₂[0, 0, 1]) (ne_zero_of_coord 2 (by simp)) (c := 0) ?_ ?_
    · rintro _ ⟨c, ⟨⟨h1, h2⟩, h3⟩, rfl⟩
      simp only [mem_setOf_eq, inner3] at h1 h2 h3
      change inner ℝ _ (isoR w22m7 w22m7_ortho 0 c) ≤ 0
      rw [w22m7_apply]
      simp [inner3] at h1 h2 h3 ⊢; nlinarith
    · rintro _ ⟨c, ⟨⟨h1, h2⟩, h3⟩, rfl⟩
      simp only [mem_setOf_eq, inner3] at h1 h2 h3
      change 0 ≤ inner ℝ _ (isoR w22m0 w22m0_ortho 0 c)
      rw [w22m0_apply]
      simp [inner3] at h1 h2 h3 ⊢; nlinarith
  · refine disjoint_interior_of_sides (N := !₂[0, 0, 1]) (ne_zero_of_coord 2 (by simp)) (c := 0) ?_ ?_
    · rintro _ ⟨c, ⟨⟨h1, h2⟩, h3⟩, rfl⟩
      simp only [mem_setOf_eq, inner3] at h1 h2 h3
      change inner ℝ _ (isoR w22m7 w22m7_ortho 0 c) ≤ 0
      rw [w22m7_apply]
      simp [inner3] at h1 h2 h3 ⊢; nlinarith
    · rintro _ ⟨c, ⟨⟨h1, h2⟩, h3⟩, rfl⟩
      simp only [mem_setOf_eq, inner3] at h1 h2 h3
      change 0 ≤ inner ℝ _ (isoR w22m1 w22m1_ortho 0 c)
      rw [w22m1_apply]
      simp [inner3] at h1 h2 h3 ⊢; nlinarith
  · refine disjoint_interior_of_sides (N := !₂[0, 0, 1]) (ne_zero_of_coord 2 (by simp)) (c := 0) ?_ ?_
    · rintro _ ⟨c, ⟨⟨h1, h2⟩, h3⟩, rfl⟩
      simp only [mem_setOf_eq, inner3] at h1 h2 h3
      change inner ℝ _ (isoR w22m7 w22m7_ortho 0 c) ≤ 0
      rw [w22m7_apply]
      simp [inner3] at h1 h2 h3 ⊢; nlinarith
    · rintro _ ⟨c, ⟨⟨h1, h2⟩, h3⟩, rfl⟩
      simp only [mem_setOf_eq, inner3] at h1 h2 h3
      change 0 ≤ inner ℝ _ (isoR w22m2 w22m2_ortho 0 c)
      rw [w22m2_apply]
      simp [inner3] at h1 h2 h3 ⊢; nlinarith
  · refine disjoint_interior_of_sides (N := !₂[0, 0, 1]) (ne_zero_of_coord 2 (by simp)) (c := 0) ?_ ?_
    · rintro _ ⟨c, ⟨⟨h1, h2⟩, h3⟩, rfl⟩
      simp only [mem_setOf_eq, inner3] at h1 h2 h3
      change inner ℝ _ (isoR w22m7 w22m7_ortho 0 c) ≤ 0
      rw [w22m7_apply]
      simp [inner3] at h1 h2 h3 ⊢; nlinarith
    · rintro _ ⟨c, ⟨⟨h1, h2⟩, h3⟩, rfl⟩
      simp only [mem_setOf_eq, inner3] at h1 h2 h3
      change 0 ≤ inner ℝ _ (isoR w22m3 w22m3_ortho 0 c)
      rw [w22m3_apply]
      simp [inner3] at h1 h2 h3 ⊢; nlinarith
  · refine disjoint_interior_of_sides (N := !₂[-1, t, 0]) (ne_zero_of_coord 0 (by simp)) (c := 0) ?_ ?_
    · rintro _ ⟨c, ⟨⟨h1, h2⟩, h3⟩, rfl⟩
      simp only [mem_setOf_eq, inner3] at h1 h2 h3
      change inner ℝ _ (isoR w22m7 w22m7_ortho 0 c) ≤ 0
      rw [w22m7_apply]
      simp [inner3] at h1 h2 h3 ⊢; nlinarith
    · rintro _ ⟨c, ⟨⟨h1, h2⟩, h3⟩, rfl⟩
      simp only [mem_setOf_eq, inner3] at h1 h2 h3
      change 0 ≤ inner ℝ _ (isoR w22m4 w22m4_ortho 0 c)
      rw [w22m4_apply]
      simp [inner3] at h1 h2 h3 ⊢; nlinarith
  · refine disjoint_interior_of_sides (N := !₂[t, 1, 0]) (ne_zero_of_coord 1 (by simp)) (c := 0) ?_ ?_
    · rintro _ ⟨c, ⟨⟨h1, h2⟩, h3⟩, rfl⟩
      simp only [mem_setOf_eq, inner3] at h1 h2 h3
      change inner ℝ _ (isoR w22m7 w22m7_ortho 0 c) ≤ 0
      rw [w22m7_apply]
      simp [inner3] at h1 h2 h3 ⊢; nlinarith
    · rintro _ ⟨c, ⟨⟨h1, h2⟩, h3⟩, rfl⟩
      simp only [mem_setOf_eq, inner3] at h1 h2 h3
      change 0 ≤ inner ℝ _ (isoR w22m5 w22m5_ortho 0 c)
      rw [w22m5_apply]
      simp [inner3] at h1 h2 h3 ⊢; nlinarith
  · refine disjoint_interior_of_sides (N := !₂[t, 1, 0]) (ne_zero_of_coord 1 (by simp)) (c := 0) ?_ ?_
    · rintro _ ⟨c, ⟨⟨h1, h2⟩, h3⟩, rfl⟩
      simp only [mem_setOf_eq, inner3] at h1 h2 h3
      change inner ℝ _ (isoR w22m7 w22m7_ortho 0 c) ≤ 0
      rw [w22m7_apply]
      simp [inner3] at h1 h2 h3 ⊢; nlinarith
    · rintro _ ⟨c, ⟨⟨h1, h2⟩, h3⟩, rfl⟩
      simp only [mem_setOf_eq, inner3] at h1 h2 h3
      change 0 ≤ inner ℝ _ (isoR w22m6 w22m6_ortho 0 c)
      rw [w22m6_apply]
      simp [inner3] at h1 h2 h3 ⊢; nlinarith
  · exact absurd rfl hjk
theorem tau22_cover : ∀ z ∈ truncOct, ∃ j, ∃ c ∈ truncOct ∩ wedge22 t, tau22 j c = z := by
  intro z hz
  rcases le_total 0 (z 2) with hz2 | hz2

  · rcases le_total 0 (t * z 0 - z 1) with hu | hu <;> rcases le_total 0 (z 0 + t * z 1) with hv | hv
    · refine ⟨3, isoR w22m1 w22m1_ortho 0 z, ⟨w22m1_sub ⟨z, hz, rfl⟩, ?_⟩, ?_⟩
      · simp only [wedge22, mem_inter_iff, mem_setOf_eq, w22m1_apply]
        simp [inner3]; refine ⟨⟨?_, ?_⟩, ?_⟩ <;> nlinarith
      · show isoR w22m3 w22m3_ortho 0 (isoR w22m1 w22m1_ortho 0 z) = z
        rw [w22m1_apply, w22m3_apply]; ext i; fin_cases i <;> simp
    · refine ⟨2, isoR w22m2 w22m2_ortho 0 z, ⟨w22m2_sub ⟨z, hz, rfl⟩, ?_⟩, ?_⟩
      · simp only [wedge22, mem_inter_iff, mem_setOf_eq, w22m2_apply]
        simp [inner3]; refine ⟨⟨?_, ?_⟩, ?_⟩ <;> nlinarith
      · show isoR w22m2 w22m2_ortho 0 (isoR w22m2 w22m2_ortho 0 z) = z
        rw [w22m2_apply, w22m2_apply]; ext i; fin_cases i <;> simp
    · refine ⟨0, isoR w22m0 w22m0_ortho 0 z, ⟨w22m0_sub ⟨z, hz, rfl⟩, ?_⟩, ?_⟩
      · simp only [wedge22, mem_inter_iff, mem_setOf_eq, w22m0_apply]
        simp [inner3]; refine ⟨⟨?_, ?_⟩, ?_⟩ <;> nlinarith
      · show isoR w22m0 w22m0_ortho 0 (isoR w22m0 w22m0_ortho 0 z) = z
        rw [w22m0_apply, w22m0_apply]; ext i; fin_cases i <;> simp
    · refine ⟨1, isoR w22m3 w22m3_ortho 0 z, ⟨w22m3_sub ⟨z, hz, rfl⟩, ?_⟩, ?_⟩
      · simp only [wedge22, mem_inter_iff, mem_setOf_eq, w22m3_apply]
        simp [inner3]; refine ⟨⟨?_, ?_⟩, ?_⟩ <;> nlinarith
      · show isoR w22m1 w22m1_ortho 0 (isoR w22m3 w22m3_ortho 0 z) = z
        rw [w22m3_apply, w22m1_apply]; ext i; fin_cases i <;> simp
  · rcases le_total 0 (t * z 0 + z 1) with hu | hu <;> rcases le_total 0 (z 0 - t * z 1) with hv | hv
    · refine ⟨6, isoR w22m6 w22m6_ortho 0 z, ⟨w22m6_sub ⟨z, hz, rfl⟩, ?_⟩, ?_⟩
      · simp only [wedge22, mem_inter_iff, mem_setOf_eq, w22m6_apply]
        simp [inner3]; refine ⟨⟨?_, ?_⟩, ?_⟩ <;> nlinarith
      · show isoR w22m6 w22m6_ortho 0 (isoR w22m6 w22m6_ortho 0 z) = z
        rw [w22m6_apply, w22m6_apply]; ext i; fin_cases i <;> simp
    · refine ⟨5, isoR w22m5 w22m5_ortho 0 z, ⟨w22m5_sub ⟨z, hz, rfl⟩, ?_⟩, ?_⟩
      · simp only [wedge22, mem_inter_iff, mem_setOf_eq, w22m5_apply]
        simp [inner3]; refine ⟨⟨?_, ?_⟩, ?_⟩ <;> nlinarith
      · show isoR w22m5 w22m5_ortho 0 (isoR w22m5 w22m5_ortho 0 z) = z
        rw [w22m5_apply, w22m5_apply]; ext i; fin_cases i <;> simp
    · refine ⟨7, isoR w22m7 w22m7_ortho 0 z, ⟨w22m7_sub ⟨z, hz, rfl⟩, ?_⟩, ?_⟩
      · simp only [wedge22, mem_inter_iff, mem_setOf_eq, w22m7_apply]
        simp [inner3]; refine ⟨⟨?_, ?_⟩, ?_⟩ <;> nlinarith
      · show isoR w22m7 w22m7_ortho 0 (isoR w22m7 w22m7_ortho 0 z) = z
        rw [w22m7_apply, w22m7_apply]; ext i; fin_cases i <;> simp
    · refine ⟨4, isoR w22m4 w22m4_ortho 0 z, ⟨w22m4_sub ⟨z, hz, rfl⟩, ?_⟩, ?_⟩
      · simp only [wedge22, mem_inter_iff, mem_setOf_eq, w22m4_apply]
        simp [inner3]; refine ⟨⟨?_, ?_⟩, ?_⟩ <;> nlinarith
      · show isoR w22m4 w22m4_ortho 0 (isoR w22m4 w22m4_ortho 0 z) = z
        rw [w22m4_apply, w22m4_apply]; ext i; fin_cases i <;> simp
/-- **every member of 7-XXII fills space** (every `t`) -/
theorem goldberg7XXII_fillsSpace (t : ℝ) : FillsSpace (goldberg7XXII t) :=
  fillsSpace_inter_of_cover truncOct_fillsSpace
    (by rw [truncOct, toPts]; exact (Set.toFinite _).isCompact_convexHull (𝕜 := ℝ))
    (by rw [truncOct]; exact convex_convexHull ℝ _) (isClosed_wedge22 t) (convex_wedge22 t) tau22 tau22_sub tau22_cover tau22_disj

end GoldbergRevisited
