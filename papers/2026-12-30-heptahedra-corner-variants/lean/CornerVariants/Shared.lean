import DictoHeptahedra.Corollary

/-!
# Kinds of piece and the one shared piece (Sections 3 and 5)

* `cutTet_map`, `cutTet_swap12`, `cutTet_swap23`: an affine map carries the piece of a tetrahedron (#126's `cutTet`, apex kept)
  onto the piece of the image tetrahedron, and the piece does not depend on the order of the outer corners. So tetrahedra
  congruent apex to apex give congruent pieces: the half of Proposition 3's proof that makes congruent cones one kind.
* **Proposition 6** (`prop6`): the octahedron with corners `±eᵢ` (edge `√2`), its cone from the centre `(1, 1, 1)/3` of the face
  `e₁e₂e₃` over the opposite face `-e₁, -e₂, -e₃`, and the regular tetrahedron `(1, 1, 1), e₁, e₂, e₃` (edge `√2`) with its
  corner `(1, 1, 1)` as apex (its corner variant has this one cone): all six edges of each are `√2`, and the affine map
  `g x = -x + (2/3)(x₁ + x₂ + x₃ + 1)(1, 1, 1)`, which keeps all distances, takes the octahedron's cone onto the tetrahedron
  apex to apex and the octahedron's piece onto the tetrahedron's piece.

With Claude (Anthropic).
-/

namespace CornerVariants

open DictoHeptahedra

section kinds

variable {V W : Type*} [AddCommGroup V] [Module ℝ V] [AddCommGroup W] [Module ℝ W]

/-- **An affine map carries the piece onto the piece.** -/
theorem cutTet_map (L : V →ₗ[ℝ] W) (b : W) (O X₁ X₂ X₃ : V) :
    (fun x => L x + b) '' cutTet O X₁ X₂ X₃ = cutTet (L O + b) (L X₁ + b) (L X₂ + b) (L X₃ + b) := by
  ext y; constructor
  · rintro ⟨x, ⟨l₁, l₂, l₃, h1, h2, h3, h4, h5, h6, h7, rfl⟩, rfl⟩
    refine ⟨l₁, l₂, l₃, h1, h2, h3, h4, h5, h6, h7, ?_⟩
    simp only [map_add, map_smul, map_sub]; module
  · rintro ⟨l₁, l₂, l₃, h1, h2, h3, h4, h5, h6, h7, rfl⟩
    refine ⟨O + l₁ • (X₁ - O) + l₂ • (X₂ - O) + l₃ • (X₃ - O), ⟨l₁, l₂, l₃, h1, h2, h3, h4, h5, h6, h7, rfl⟩, ?_⟩
    simp only [map_add, map_smul, map_sub]; module

theorem cutTet_swap12 (O X₁ X₂ X₃ : V) : cutTet O X₁ X₂ X₃ = cutTet O X₂ X₁ X₃ := by
  ext y; constructor
  · rintro ⟨l₁, l₂, l₃, h1, h2, h3, h4, h5, h6, h7, rfl⟩
    exact ⟨l₂, l₁, l₃, h2, h1, h3, by linarith, h6, h5, h7, by abel⟩
  · rintro ⟨l₁, l₂, l₃, h1, h2, h3, h4, h5, h6, h7, rfl⟩
    exact ⟨l₂, l₁, l₃, h2, h1, h3, by linarith, h6, h5, h7, by abel⟩

theorem cutTet_swap23 (O X₁ X₂ X₃ : V) : cutTet O X₁ X₂ X₃ = cutTet O X₁ X₃ X₂ := by
  ext y; constructor
  · rintro ⟨l₁, l₂, l₃, h1, h2, h3, h4, h5, h6, h7, rfl⟩
    exact ⟨l₁, l₃, l₂, h1, h3, h2, by linarith, h5, h7, h6, by abel⟩
  · rintro ⟨l₁, l₂, l₃, h1, h2, h3, h4, h5, h6, h7, rfl⟩
    exact ⟨l₁, l₃, l₂, h1, h3, h2, by linarith, h5, h7, h6, by abel⟩

end kinds

section shared

/-- Space, with coordinates. -/
abbrev R3 := Fin 3 → ℝ

/-- Squared distance. -/
def sqd (x y : R3) : ℝ := ∑ i, (x i - y i) ^ 2

/-- The point with coordinates `x, y, z`. -/
def P3 (x y z : ℝ) : R3 := ![x, y, z]

/-- The linear part of `g`: `x ↦ -x + (2/3)(x₁ + x₂ + x₃)(1, 1, 1)`. -/
noncomputable def Lg : R3 →ₗ[ℝ] R3 where
  toFun x := fun i => -x i + 2 / 3 * (x 0 + x 1 + x 2)
  map_add' x y := by ext i; simp only [Pi.add_apply]; ring
  map_smul' r x := by ext i; simp only [Pi.smul_apply, smul_eq_mul, RingHom.id_apply]; ring

/-- The translation part of `g`. -/
noncomputable def bg : R3 := fun _ => 2 / 3

/-- `g` keeps every distance. -/
theorem g_isometry (x y : R3) : sqd (Lg x + bg) (Lg y + bg) = sqd x y := by
  simp only [sqd, Fin.sum_univ_three, Lg, LinearMap.coe_mk, AddHom.coe_mk, Pi.add_apply, bg]
  ring

theorem g_apex : Lg (P3 (1 / 3) (1 / 3) (1 / 3)) + bg = P3 1 1 1 := by
  ext i; fin_cases i <;> simp [Lg, bg, P3] <;> norm_num

theorem g_corner1 : Lg (P3 (-1) 0 0) + bg = P3 1 0 0 := by
  ext i; fin_cases i <;> simp [Lg, bg, P3]

theorem g_corner2 : Lg (P3 0 (-1) 0) + bg = P3 0 1 0 := by
  ext i; fin_cases i <;> simp [Lg, bg, P3]

theorem g_corner3 : Lg (P3 0 0 (-1)) + bg = P3 0 0 1 := by
  ext i; fin_cases i <;> simp [Lg, bg, P3]

/-- The octahedron's cone: apex the face centre `(1, 1, 1)/3`, base the opposite face; all six edges squared `2`. -/
theorem octa_cone_regular :
    sqd (P3 (1 / 3) (1 / 3) (1 / 3)) (P3 (-1) 0 0) = 2 ∧ sqd (P3 (1 / 3) (1 / 3) (1 / 3)) (P3 0 (-1) 0) = 2 ∧
    sqd (P3 (1 / 3) (1 / 3) (1 / 3)) (P3 0 0 (-1)) = 2 ∧ sqd (P3 (-1) 0 0) (P3 0 (-1) 0) = 2 ∧
    sqd (P3 (-1) 0 0) (P3 0 0 (-1)) = 2 ∧ sqd (P3 0 (-1) 0) (P3 0 0 (-1)) = 2 := by
  simp only [sqd, Fin.sum_univ_three, P3]; norm_num

/-- The octahedron's face centre is the centre of the face `e₁e₂e₃`, and the octahedron's corners are at squared distance `2`
when adjacent (edge `√2`). -/
theorem octa_face_centre : P3 (1 / 3) (1 / 3) (1 / 3) = (1 / 3 : ℝ) • (P3 1 0 0 + P3 0 1 0 + P3 0 0 1) ∧
    sqd (P3 1 0 0) (P3 0 1 0) = 2 := by
  constructor
  · ext i; fin_cases i <;> simp [P3]
  · simp only [sqd, Fin.sum_univ_three, P3]; norm_num

/-- The tetrahedron `(1, 1, 1), e₁, e₂, e₃`: all six edges squared `2` (regular, edge `√2`). -/
theorem tetra_regular :
    sqd (P3 1 1 1) (P3 1 0 0) = 2 ∧ sqd (P3 1 1 1) (P3 0 1 0) = 2 ∧ sqd (P3 1 1 1) (P3 0 0 1) = 2 ∧
    sqd (P3 1 0 0) (P3 0 1 0) = 2 ∧ sqd (P3 1 0 0) (P3 0 0 1) = 2 ∧ sqd (P3 0 1 0) (P3 0 0 1) = 2 := by
  simp only [sqd, Fin.sum_univ_three, P3]; norm_num

/-- **Proposition 6**: the distance-keeping affine map `g` takes the octahedron's cone from a face centre over the opposite
face onto the tetrahedron's corner cone, apex to apex, and the octahedron's piece onto the tetrahedron's piece. -/
theorem prop6 :
    (∀ x y : R3, sqd (Lg x + bg) (Lg y + bg) = sqd x y) ∧
    Lg (P3 (1 / 3) (1 / 3) (1 / 3)) + bg = P3 1 1 1 ∧
    (fun x => Lg x + bg) '' cutTet (P3 (1 / 3) (1 / 3) (1 / 3)) (P3 (-1) 0 0) (P3 0 (-1) 0) (P3 0 0 (-1)) =
      cutTet (P3 1 1 1) (P3 1 0 0) (P3 0 1 0) (P3 0 0 1) := by
  refine ⟨g_isometry, g_apex, ?_⟩
  rw [cutTet_map, g_apex, g_corner1, g_corner2, g_corner3]

end shared

end CornerVariants
