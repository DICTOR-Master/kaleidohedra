/-
# Theorem 6, the column "corners", for the dodecahedron build

Heptahedra counts paper, Theorem 6. 1 January 2027. With Claude (Anthropic). As `SurfaceCount`, with the finite exact weights
computed pattern by pattern (60 cones).
-/
import HeptaCounts.SurfaceCorners
open Finset HeptaAngles

namespace HeptaCells

theorem nd_dod : dodBody.Nodup := by decide +kernel
theorem ar_dod : ∀ T ∈ dodBody, ∀ q ∈ patsL, (around dodBody T q).length ∣ 120 := by decide +kernel
theorem wd0 : Wq dodBody (Cnr dodBody) (2, 2, 2) = 7200 := by decide +kernel
theorem wd1 : Wq dodBody (Cnr dodBody) (2, 2, 0) = 3600 := by decide +kernel
theorem wd2 : Wq dodBody (Cnr dodBody) (2, 0, 2) = 3600 := by decide +kernel
theorem wd3 : Wq dodBody (Cnr dodBody) (0, 2, 2) = 3600 := by decide +kernel
theorem wd4 : Wq dodBody (Cnr dodBody) (2, 0, 0) = 1440 := by decide +kernel
theorem wd5 : Wq dodBody (Cnr dodBody) (0, 2, 0) = 1200 := by decide +kernel
theorem wd6 : Wq dodBody (Cnr dodBody) (0, 0, 2) = 1200 := by decide +kernel
theorem wd7 : Wq dodBody (Cnr dodBody) (1, 2, 2) = 7200 := by decide +kernel
theorem wd8 : Wq dodBody (Cnr dodBody) (2, 1, 2) = 7200 := by decide +kernel
theorem wd9 : Wq dodBody (Cnr dodBody) (2, 2, 1) = 7200 := by decide +kernel
theorem wd10 : Wq dodBody (Cnr dodBody) (1, 2, 0) = 3600 := by decide +kernel
theorem wd11 : Wq dodBody (Cnr dodBody) (1, 0, 2) = 3600 := by decide +kernel
theorem wd12 : Wq dodBody (Cnr dodBody) (2, 1, 0) = 3600 := by decide +kernel
theorem wd13 : Wq dodBody (Cnr dodBody) (0, 1, 2) = 3600 := by decide +kernel
theorem wd14 : Wq dodBody (Cnr dodBody) (2, 0, 1) = 3600 := by decide +kernel
theorem wd15 : Wq dodBody (Cnr dodBody) (0, 2, 1) = 3600 := by decide +kernel
theorem wt_dod : ∀ c, Wc dodBody (Cnr dodBody) c = 120 * (![60, 90, 32, 180, 180] : Fin 5 → ℕ) c := by
  intro c
  rw [Wc_eq]
  fin_cases c <;> simp [cls, wd0, wd1, wd2, wd3, wd4, wd5, wd6, wd7, wd8, wd9, wd10, wd11, wd12, wd13, wd14, wd15]

/-- **Theorem 6, corners, dodecahedron build**, every n ≥ 0. -/
theorem surface_corners_dodecahedron (n : ℕ) :
    {X | IsCorner (filled dodecahedron.body n) X}.ncard = 150 * n ^ 2 + 360 * n + 212 := by
  have h := corner_count build_dodecahedron nd_dod ar_dod _ wt_dod n
  simp only [Matrix.cons_val] at h
  have h' : 2 * {X | IsCorner (filled dodecahedron.body n) X}.ncard = 2 * (150 * n ^ 2 + 360 * n + 212) := by rw [h]; ring
  omega

end HeptaCells

#print axioms HeptaCells.surface_corners_dodecahedron
