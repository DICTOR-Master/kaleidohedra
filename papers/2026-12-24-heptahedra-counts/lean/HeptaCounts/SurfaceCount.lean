/-
# Theorem 6, the column "corners": tetrahedron, octahedron, cube and icosahedron builds, every depth n

Heptahedra counts paper, Theorem 6. 1 January 2027. With Claude (Anthropic).

`surface_corners_*`: the number of points of space that are corners (`IsCorner`, at least three face planes) of the boundary of
the filled build of depth n, every n ≥ 0. The weights `wt_*` are finite exact computations over ℤ[φ], checked by the kernel:
v 0, v 3 per cone interior, v 1, v 4 in walls, v 2 on rays. In the octahedron build the planes of neighbouring cones
coincide in the walls and on the rays (no corners of the classes 1 and 2), in the cube build on half a class in the walls.
The dodecahedron build: `SurfaceDod`.
-/
import HeptaCounts.SurfaceCorners
open Finset HeptaAngles

namespace HeptaCells

theorem nd_tet : tetBody.Nodup := by decide +kernel
theorem nd_oct : octBody.Nodup := by decide +kernel
theorem nd_cube : cubeBody.Nodup := by decide +kernel
theorem nd_ico : icoBody.Nodup := by decide +kernel
theorem ar_tet : ∀ T ∈ tetBody, ∀ q ∈ patsL, (around tetBody T q).length ∣ 120 := by decide +kernel
theorem ar_oct : ∀ T ∈ octBody, ∀ q ∈ patsL, (around octBody T q).length ∣ 120 := by decide +kernel
theorem ar_cube : ∀ T ∈ cubeBody, ∀ q ∈ patsL, (around cubeBody T q).length ∣ 120 := by decide +kernel
theorem ar_ico : ∀ T ∈ icoBody, ∀ q ∈ patsL, (around icoBody T q).length ∣ 120 := by decide +kernel
theorem wt_tet : ∀ c, Wc tetBody (Cnr tetBody) c = 120 * (![4, 6, 4, 12, 12] : Fin 5 → ℕ) c := by decide +kernel
/-- octahedron: in a wall and on a ray the planes of neighbouring cones coincide, so no corners of classes 1 and 2 -/
theorem wt_oct : ∀ c, Wc octBody (Cnr octBody) c = 120 * (![8, 0, 0, 24, 24] : Fin 5 → ℕ) c := by decide +kernel
/-- cube: half a wall class is flat (the corner points on the lines from face centre to corner, odd along the centre) -/
theorem wt_cube : ∀ c, Wc cubeBody (Cnr cubeBody) c = 120 * (![24, 36, 14, 72, 48] : Fin 5 → ℕ) c := by decide +kernel
theorem wt_ico : ∀ c, Wc icoBody (Cnr icoBody) c = 120 * (![20, 30, 12, 60, 60] : Fin 5 → ℕ) c := by decide +kernel
/-- **Theorem 6, corners, tetrahedron build**, every n ≥ 0. -/
theorem surface_corners_tetrahedron (n : ℕ) :
    {X | IsCorner (filled tetrahedron.body n) X}.ncard = 10 * n ^ 2 + 24 * n + 16 := by
  have h := corner_count build_tetrahedron nd_tet ar_tet _ wt_tet n
  simp only [Matrix.cons_val] at h
  have h' : 2 * {X | IsCorner (filled tetrahedron.body n) X}.ncard = 2 * (10 * n ^ 2 + 24 * n + 16) := by rw [h]; ring
  omega
/-- **Theorem 6, corners, octahedron build**, every n ≥ 0. -/
theorem surface_corners_octahedron (n : ℕ) :
    {X | IsCorner (filled octahedron.body n) X}.ncard = 20 * n ^ 2 + 36 * n + 24 := by
  have h := corner_count build_octahedron nd_oct ar_oct _ wt_oct n
  simp only [Matrix.cons_val] at h
  have h' : 2 * {X | IsCorner (filled octahedron.body n) X}.ncard = 2 * (20 * n ^ 2 + 36 * n + 24) := by rw [h]; ring
  omega
/-- **Theorem 6, corners, cube build**, every n ≥ 0. -/
theorem surface_corners_cube (n : ℕ) :
    {X | IsCorner (filled cube.body n) X}.ncard = 60 * n ^ 2 + 120 * n + 62 := by
  have h := corner_count build_cube nd_cube ar_cube _ wt_cube n
  simp only [Matrix.cons_val] at h
  have h' : 2 * {X | IsCorner (filled cube.body n) X}.ncard = 2 * (60 * n ^ 2 + 120 * n + 62) := by rw [h]; ring
  omega
/-- **Theorem 6, corners, icosahedron build**, every n ≥ 0. -/
theorem surface_corners_icosahedron (n : ℕ) :
    {X | IsCorner (filled icosahedron.body n) X}.ncard = 50 * n ^ 2 + 120 * n + 72 := by
  have h := corner_count build_icosahedron nd_ico ar_ico _ wt_ico n
  simp only [Matrix.cons_val] at h
  have h' : 2 * {X | IsCorner (filled icosahedron.body n) X}.ncard = 2 * (50 * n ^ 2 + 120 * n + 72) := by rw [h]; ring
  omega
/-- check against the paper: the octahedron build of depth 1 has 80 corners on its surface -/
theorem check_octahedron : {X | IsCorner (filled octahedron.body 1) X}.ncard = 80 := by
  rw [surface_corners_octahedron]; norm_num
/-- control: 98, the number if the corner points where only two planes meet were counted as well, is refuted -/
theorem control_corners : ¬ {X | IsCorner (filled octahedron.body 1) X}.ncard = 98 := by
  rw [surface_corners_octahedron]; norm_num

end HeptaCells

#print axioms HeptaCells.surface_corners_tetrahedron
#print axioms HeptaCells.surface_corners_octahedron
#print axioms HeptaCells.surface_corners_cube
#print axioms HeptaCells.surface_corners_icosahedron
#print axioms HeptaCells.control_corners
