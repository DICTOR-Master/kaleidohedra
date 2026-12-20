import HybridHemi.Data

/-!
# (A) Possibility: the five Hybrid-Vacuus members at depth zero are the uniform hemipolyhedra

For each of the five rows (hull, dug faces) we prove, by exact computation in `ℤ[√5]` checked by the
kernel (`decide +kernel`; no native code evaluation):
* the listed faces are the faces of the hull (`FacesValid`);
* (a) every edge borders one dug and one kept face (`Alternates`);
* (b) the plane through the centre `O` and any edge meets the vertex set in exactly the corners of one
  polygon whose sides are hull edges (`CentralPlanesArePolygons`, from the certificate `EquatorCert`);
* (c) the `t = 0` walls, the triangles `(O, a, b)` over the sides `ab` of the dug faces, use every edge
  exactly once, and every edge lies on exactly one central polygon (`WallCert`). The central polygons
  are centrally symmetric and inscribed in a great circle, so the wall triangles in the plane of a
  central polygon are exactly its fan from its centre `O` and fill it (elementary geometry, stated, not
  formalised). The `t = 0` member therefore has the kept faces and the central polygons as faces;
  the face counts are proved;
* (d) the equal-edge stop, exactly (`stop_*`).

That a polyhedron with these faces (the kept faces of the quasiregular hull and its central polygons)
is the named uniform hemipolyhedron is the classical description (Badoureau 1881; Coxeter,
Longuet-Higgins and Miller 1954); it is cited, not formalised.

All the statements in `ℤ[√d]` transfer to the real points through `Q.val`, which is an injective ring
map preserving the sign test (`Q.val_add`, `Q.val_mul`, `Q.eq_zero_of_val_eq_zero`,
`Q.val_pos_of_posB`, `V3.val_det3`). The icosidodecahedron is used scaled by 4 (cyclic permutations
of `(0, 0, ±4φ)` and `(±2, ±2φ, ±2φ²)`); scaling changes none of the statements, and the stop `t` is
scale-free.
-/

namespace HybridHemi
open Real
open Hull

theorem sqrt5_irrational : Irrational (Real.sqrt (5 : ℕ)) := Nat.Prime.irrational_sqrt (by norm_num)
theorem sqrt2_irrational : Irrational (Real.sqrt (2 : ℕ)) := Nat.Prime.irrational_sqrt (by norm_num)

/-! ## octahedron, four alternate triangles dug: the tetrahemihexahedron -/

/-- The listed faces of the octahedron are its faces. -/
theorem octa_faces : octa.FacesValid := by decide +kernel

/-- (a) for the octahedron, four alternate triangles dug. -/
theorem octa_alternates : octa.Alternates := by decide +kernel

set_option synthInstance.maxSize 2000 in
set_option synthInstance.maxHeartbeats 400000 in
theorem octa_equatorCert : octa.EquatorCert := by decide +kernel

/-- (b) for the octahedron; each edge is a side of its central polygon. -/
theorem octa_planes : octa.CentralPlanesArePolygons := octa.planes_of_cert octa_equatorCert

/-- (c) for the octahedron, four alternate triangles dug. -/
theorem octa_walls : octa.WallCert := by decide +kernel

/-- The `t = 0` member (tetrahemihexahedron) has 4 kept faces and 3 central polygons. -/
theorem octa_counts : octa.K.length = 4 ∧ octa.E.length = 3 ∧ octa.D.length = 4 := by decide +kernel

/-- (d) data for the equal-edge stop of the octahedron, four alternate triangles dug. -/
theorem octa_stopCert : octa.StopCert 3 ⟨3, 0⟩ ⟨1, 0⟩ ⟨1, 0⟩ ⟨2, 0⟩ := by decide +kernel

/-- Summary, octahedron, four alternate triangles dug: faces, (a), (b), (c) and the face counts of the tetrahemihexahedron. -/
theorem octa_member : octa.FacesValid ∧ octa.Alternates ∧ octa.CentralPlanesArePolygons ∧
    octa.WallCert ∧ octa.K.length + octa.E.length = 4 + 3 :=
  ⟨octa_faces, octa_alternates, octa_planes, octa_walls, by rw [octa_counts.1, octa_counts.2.1]⟩

/-! ## cuboctahedron, six squares dug: the octahemioctahedron -/

/-- The listed faces of the cuboctahedron are its faces. -/
theorem cuboSq_faces : cuboSq.FacesValid := by decide +kernel

/-- (a) for the cuboctahedron, six squares dug. -/
theorem cuboSq_alternates : cuboSq.Alternates := by decide +kernel

set_option synthInstance.maxSize 2000 in
set_option synthInstance.maxHeartbeats 400000 in
theorem cuboSq_equatorCert : cuboSq.EquatorCert := by decide +kernel

/-- (b) for the cuboctahedron; each edge is a side of its central polygon. -/
theorem cuboSq_planes : cuboSq.CentralPlanesArePolygons := cuboSq.planes_of_cert cuboSq_equatorCert

/-- (c) for the cuboctahedron, six squares dug. -/
theorem cuboSq_walls : cuboSq.WallCert := by decide +kernel

/-- The `t = 0` member (octahemioctahedron) has 8 kept faces and 4 central polygons. -/
theorem cuboSq_counts : cuboSq.K.length = 8 ∧ cuboSq.E.length = 4 ∧ cuboSq.D.length = 6 := by decide +kernel

/-- (d) data for the equal-edge stop of the cuboctahedron, six squares dug. -/
theorem cuboSq_stopCert : cuboSq.StopCert 4 ⟨16, 0⟩ ⟨4, 0⟩ ⟨2, 0⟩ ⟨2, 0⟩ := by decide +kernel

/-- Summary, cuboctahedron, six squares dug: faces, (a), (b), (c) and the face counts of the octahemioctahedron. -/
theorem cuboSq_member : cuboSq.FacesValid ∧ cuboSq.Alternates ∧ cuboSq.CentralPlanesArePolygons ∧
    cuboSq.WallCert ∧ cuboSq.K.length + cuboSq.E.length = 8 + 4 :=
  ⟨cuboSq_faces, cuboSq_alternates, cuboSq_planes, cuboSq_walls, by rw [cuboSq_counts.1, cuboSq_counts.2.1]⟩

/-! ## cuboctahedron, eight triangles dug: the cubohemioctahedron -/

/-- The listed faces of the cuboctahedron are its faces. -/
theorem cuboTri_faces : cuboTri.FacesValid := by decide +kernel

/-- (a) for the cuboctahedron, eight triangles dug. -/
theorem cuboTri_alternates : cuboTri.Alternates := by decide +kernel

set_option synthInstance.maxSize 2000 in
set_option synthInstance.maxHeartbeats 400000 in
theorem cuboTri_equatorCert : cuboTri.EquatorCert := by decide +kernel

/-- (b) for the cuboctahedron; each edge is a side of its central polygon. -/
theorem cuboTri_planes : cuboTri.CentralPlanesArePolygons := cuboTri.planes_of_cert cuboTri_equatorCert

/-- (c) for the cuboctahedron, eight triangles dug. -/
theorem cuboTri_walls : cuboTri.WallCert := by decide +kernel

/-- The `t = 0` member (cubohemioctahedron) has 6 kept faces and 4 central polygons. -/
theorem cuboTri_counts : cuboTri.K.length = 6 ∧ cuboTri.E.length = 4 ∧ cuboTri.D.length = 8 := by decide +kernel

/-- (d) data for the equal-edge stop of the cuboctahedron, eight triangles dug. -/
theorem cuboTri_stopCert : cuboTri.StopCert 3 ⟨12, 0⟩ ⟨4, 0⟩ ⟨2, 0⟩ ⟨2, 0⟩ := by decide +kernel

/-- Summary, cuboctahedron, eight triangles dug: faces, (a), (b), (c) and the face counts of the cubohemioctahedron. -/
theorem cuboTri_member : cuboTri.FacesValid ∧ cuboTri.Alternates ∧ cuboTri.CentralPlanesArePolygons ∧
    cuboTri.WallCert ∧ cuboTri.K.length + cuboTri.E.length = 6 + 4 :=
  ⟨cuboTri_faces, cuboTri_alternates, cuboTri_planes, cuboTri_walls, by rw [cuboTri_counts.1, cuboTri_counts.2.1]⟩

/-! ## icosidodecahedron, twelve pentagons dug: the small icosihemidodecahedron -/

/-- The listed faces of the icosidodecahedron are its faces. -/
theorem icosiPent_faces : icosiPent.FacesValid := by decide +kernel

/-- (a) for the icosidodecahedron, twelve pentagons dug. -/
theorem icosiPent_alternates : icosiPent.Alternates := by decide +kernel

set_option synthInstance.maxSize 2000 in
set_option synthInstance.maxHeartbeats 400000 in
theorem icosiPent_equatorCert : icosiPent.EquatorCert := by decide +kernel

/-- (b) for the icosidodecahedron; each edge is a side of its central polygon. -/
theorem icosiPent_planes : icosiPent.CentralPlanesArePolygons := icosiPent.planes_of_cert icosiPent_equatorCert

/-- (c) for the icosidodecahedron, twelve pentagons dug. -/
theorem icosiPent_walls : icosiPent.WallCert := by decide +kernel

/-- The `t = 0` member (small icosihemidodecahedron) has 20 kept faces and 6 central polygons. -/
theorem icosiPent_counts : icosiPent.K.length = 20 ∧ icosiPent.E.length = 6 ∧ icosiPent.D.length = 12 := by decide +kernel

/-- (d) data for the equal-edge stop of the icosidodecahedron, twelve pentagons dug. -/
theorem icosiPent_stopCert : icosiPent.StopCert 5 ⟨400, 160⟩ ⟨80, 32⟩ ⟨24, 8⟩ ⟨16, 0⟩ := by decide +kernel

/-- Summary, icosidodecahedron, twelve pentagons dug: faces, (a), (b), (c) and the face counts of the small icosihemidodecahedron. -/
theorem icosiPent_member : icosiPent.FacesValid ∧ icosiPent.Alternates ∧ icosiPent.CentralPlanesArePolygons ∧
    icosiPent.WallCert ∧ icosiPent.K.length + icosiPent.E.length = 20 + 6 :=
  ⟨icosiPent_faces, icosiPent_alternates, icosiPent_planes, icosiPent_walls, by rw [icosiPent_counts.1, icosiPent_counts.2.1]⟩

/-! ## icosidodecahedron, twenty triangles dug: the small dodecahemidodecahedron -/

/-- The listed faces of the icosidodecahedron are its faces. -/
theorem icosiTri_faces : icosiTri.FacesValid := by decide +kernel

/-- (a) for the icosidodecahedron, twenty triangles dug. -/
theorem icosiTri_alternates : icosiTri.Alternates := by decide +kernel

set_option synthInstance.maxSize 2000 in
set_option synthInstance.maxHeartbeats 400000 in
theorem icosiTri_equatorCert : icosiTri.EquatorCert := by decide +kernel

/-- (b) for the icosidodecahedron; each edge is a side of its central polygon. -/
theorem icosiTri_planes : icosiTri.CentralPlanesArePolygons := icosiTri.planes_of_cert icosiTri_equatorCert

/-- (c) for the icosidodecahedron, twenty triangles dug. -/
theorem icosiTri_walls : icosiTri.WallCert := by decide +kernel

/-- The `t = 0` member (small dodecahemidodecahedron) has 12 kept faces and 6 central polygons. -/
theorem icosiTri_counts : icosiTri.K.length = 12 ∧ icosiTri.E.length = 6 ∧ icosiTri.D.length = 20 := by decide +kernel

/-- (d) data for the equal-edge stop of the icosidodecahedron, twenty triangles dug. -/
theorem icosiTri_stopCert : icosiTri.StopCert 3 ⟨168, 72⟩ ⟨56, 24⟩ ⟨24, 8⟩ ⟨16, 0⟩ := by decide +kernel

/-- Summary, icosidodecahedron, twenty triangles dug: faces, (a), (b), (c) and the face counts of the small dodecahemidodecahedron. -/
theorem icosiTri_member : icosiTri.FacesValid ∧ icosiTri.Alternates ∧ icosiTri.CentralPlanesArePolygons ∧
    icosiTri.WallCert ∧ icosiTri.K.length + icosiTri.E.length = 12 + 6 :=
  ⟨icosiTri_faces, icosiTri_alternates, icosiTri_planes, icosiTri_walls, by rw [icosiTri_counts.1, icosiTri_counts.2.1]⟩

/-! ## (d) The equal-edge stops

With the data of `*_stopCert`, `|t c_F - v|² = t² A / k² - 2 t B / k + C` for every dug face `F` and
corner `v` (`c_F = (k c_F) / k`), and the stop is where this equals the squared edge length `L`. The
values below are `Q.val` of the certified constants. -/

open Real in
/-- (d) Octahedron: no equal-edge stop for `0 ≤ t ≤ 1`. -/
theorem stop_octa (t : ℝ) (h0 : 0 ≤ t) (h1 : t ≤ 1) :
    t ^ 2 * (3 / 3 ^ 2) - 2 * t * (1 / 3) + 1 ≠ 2 := by
  intro h; nlinarith [mul_nonneg h0 (sub_nonneg.2 h1)]

/-- (d) Cuboctahedron, squares dug: the only stop in `[0, 1]` is `t = 0`. -/
theorem stop_cuboSq (t : ℝ) (h0 : 0 ≤ t) (h1 : t ≤ 1) :
    t ^ 2 * (16 / 4 ^ 2) - 2 * t * (4 / 4) + 2 = 2 ↔ t = 0 := by
  constructor
  · intro h; nlinarith [mul_nonneg h0 (sub_nonneg.2 h1)]
  · rintro rfl; norm_num

/-- (d) Cuboctahedron, triangles dug: the only stop in `[0, 1]` is `t = 0`. -/
theorem stop_cuboTri (t : ℝ) (h0 : 0 ≤ t) (h1 : t ≤ 1) :
    t ^ 2 * (12 / 3 ^ 2) - 2 * t * (4 / 3) + 2 = 2 ↔ t = 0 := by
  constructor
  · intro h; nlinarith [mul_nonneg h0 (sub_nonneg.2 h1)]
  · rintro rfl; norm_num

/-- (d) Icosidodecahedron, pentagons dug: the only stop in `[0, 1]` is `t = (√5 - 1)/2 = 1/φ`. -/
theorem stop_icosiPent (t : ℝ) (h0 : 0 ≤ t) (h1 : t ≤ 1) :
    t ^ 2 * ((400 + 160 * √5) / 5 ^ 2) - 2 * t * ((80 + 32 * √5) / 5) + (24 + 8 * √5) = 16 ↔
      t = (√5 - 1) / 2 := by
  have hs : √5 ^ 2 = 5 := Real.sq_sqrt (by norm_num)
  have h5 : √5 < 3 := (Real.sqrt_lt' (by norm_num)).2 (by norm_num)
  have hid : ∀ t : ℝ,
      t ^ 2 * ((400 + 160 * √5) / 5 ^ 2) - 2 * t * ((80 + 32 * √5) / 5) + (24 + 8 * √5) - 16 =
        ((400 + 160 * √5) / 5 ^ 2) * ((t - (√5 - 1) / 2) * (t - (5 - √5) / 2)) := by
    intro t; linear_combination (4 * (2 * √5 - 7) / 5) * hs
  have hα : 0 < (400 + 160 * √5) / 5 ^ 2 := by positivity
  constructor
  · intro h
    have h' := hid t
    rw [h, sub_self] at h'
    rcases mul_eq_zero.1 ((mul_eq_zero.1 h'.symm).resolve_left hα.ne') with h'' | h''
    · linarith
    · linarith
  · intro ht
    subst ht
    have := hid ((√5 - 1) / 2)
    rw [sub_self, zero_mul, mul_zero] at this
    linarith

/-- The stop `(√5 - 1)/2` of the pentagon line is `1/φ`. -/
theorem stop_icosiPent_eq_inv_gold : (√5 - 1) / 2 = Real.goldenRatio⁻¹ := by
  rw [Real.inv_goldenRatio]; unfold Real.goldenConj; ring

/-- (d) Icosidodecahedron, triangles dug: the only stop in `[0, 1]` is
`t = 1 + (√10 - 3√2)/2`. -/
theorem stop_icosiTri (t : ℝ) (h0 : 0 ≤ t) (h1 : t ≤ 1) :
    t ^ 2 * ((168 + 72 * √5) / 3 ^ 2) - 2 * t * ((56 + 24 * √5) / 3) + (24 + 8 * √5) = 16 ↔
      t = 1 + (√10 - 3 * √2) / 2 := by
  have h10 : √10 = √2 * √5 := by
    rw [← Real.sqrt_mul (by norm_num)]; norm_num
  rw [h10]
  have hs : √5 ^ 2 = 5 := Real.sq_sqrt (by norm_num)
  have hr : √2 ^ 2 = 2 := Real.sq_sqrt (by norm_num)
  have h5 : √5 < 3 := (Real.sqrt_lt' (by norm_num)).2 (by norm_num)
  have hr0 : 0 < √2 := Real.sqrt_pos.2 (by norm_num)
  have hid : ∀ t : ℝ,
      t ^ 2 * ((168 + 72 * √5) / 3 ^ 2) - 2 * t * ((56 + 24 * √5) / 3) + (24 + 8 * √5) - 16 =
        ((168 + 72 * √5) / 3 ^ 2) *
          ((t - (1 + (√2 * √5 - 3 * √2) / 2)) * (t - (1 - (√2 * √5 - 3 * √2) / 2))) := by
    intro t
    linear_combination (2 * (√5 - 3) ^ 2 * (3 * √5 + 7) / 3) * hr + (4 * (3 * √5 - 11) / 3) * hs
  have hα : 0 < (168 + 72 * √5) / 3 ^ 2 := by positivity
  have hp : 0 < √2 * (3 - √5) := mul_pos hr0 (by linarith)
  constructor
  · intro h
    have h' := hid t
    rw [h, sub_self] at h'
    rcases mul_eq_zero.1 ((mul_eq_zero.1 h'.symm).resolve_left hα.ne') with h'' | h''
    · linarith
    · nlinarith
  · intro ht
    subst ht
    have := hid (1 + (√2 * √5 - 3 * √2) / 2)
    rw [sub_self, zero_mul, mul_zero] at this
    linarith

/-- The two stops in the open interval lie strictly between 0 and 1. -/
theorem stops_in_unit_interval :
    0 < (√5 - 1) / 2 ∧ (√5 - 1) / 2 < 1 ∧ 0 < 1 + (√10 - 3 * √2) / 2 ∧ 1 + (√10 - 3 * √2) / 2 < 1 := by
  have h10 : √10 = √2 * √5 := by
    rw [← Real.sqrt_mul (by norm_num)]; norm_num
  rw [h10]
  have h5 : √5 < 3 := (Real.sqrt_lt' (by norm_num)).2 (by norm_num)
  have h5' : 11 / 5 < √5 := (Real.lt_sqrt (by norm_num)).2 (by norm_num)
  have hr0 : 0 < √2 := Real.sqrt_pos.2 (by norm_num)
  have hr : √2 < 3 / 2 := (Real.sqrt_lt' (by norm_num)).2 (by norm_num)
  refine ⟨by linarith, by linarith, ?_, ?_⟩
  · nlinarith [mul_pos (sub_pos.2 hr) (sub_pos.2 h5)]
  · nlinarith [mul_pos hr0 (sub_pos.2 h5)]

end HybridHemi
