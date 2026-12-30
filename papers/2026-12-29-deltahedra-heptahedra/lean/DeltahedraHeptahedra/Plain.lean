/-
The heptahedra of the deltahedra: the statements of the entry in plain coordinates (31 Dec 2026).

The Palomar Challenge (`Challenge.lean`) states its results with plain definitions: J51 as the solution set of its
14 face inequalities in Cartesian coordinates (`J51Set`, every normal doubled from `TriPrism.jN`), and the triangular
bipyramid's second tetrahedron as the image of the regular tetrahedron under the explicit reflection
`x ↦ (2/3) u + x − (2/3)⟪u, x⟫ u`. This module proves those forms from the library (`TriPrism.J51_eq_faces`,
`Bipyramid.bip_eq_union`), so that the Solution transfers each statement unchanged.

Coordinates: `F.n 0 = (√2/2, −√6/6, 0)`, `F.n 1 = (0, √6/3, 0)`, `F.n 2 = (0, 0, √2/2)`, `κ = √6/2`, so that
`2 · fn p q r = (p√2, (2q − p)√6/3, r√2)`. With Claude (Anthropic).
-/
import DeltahedraHeptahedra.J51Hull
import DeltahedraHeptahedra.Bipyramid

open scoped RealInnerProductSpace Pointwise
open Set Module DehnCanon.Library

namespace DeltaHepta.Plain

open TriPrism

/-- **The outward normals of the 14 faces of J51 (edge √2)**, in Cartesian coordinates: the two end triangles; the
four triangles of the pyramid on the face `a₀ = 0`, on `a₁ = 0`, on `a₂ = 0`. -/
noncomputable def j51N : Fin 14 → R3 :=
  ![!₂[0, 0, √2], !₂[0, 0, -√2],
    !₂[√2 + √3, 1 - √6, 0], !₂[√3 - √2, 1 + √6, 0], !₂[√3, 1, 2 * √2], !₂[√3, 1, -(2 * √2)],
    !₂[-(√2 + √3), 1 - √6, 0], !₂[√2 - √3, 1 + √6, 0], !₂[-√3, 1, 2 * √2], !₂[-√3, 1, -(2 * √2)],
    !₂[-(2 * √2), -2, 0], !₂[2 * √2, -2, 0], !₂[0, -2, 2 * √2], !₂[0, -2, -(2 * √2)]]

/-- The offsets of the 14 faces. -/
noncomputable def j51B : Fin 14 → ℝ := ![2, 0, 2 + √6, 2 + √6, 4 + √6, √6, 0, 4, 4, 0, 0, 4, 4, 0]

/-- **The triaugmented triangular prism J51** (edge √2), the solid bounded by its 14 face planes. -/
noncomputable def J51Set : Set R3 := sol j51N j51B

lemma sol_two_smul {ι : Type} (a : ι → R3) (b : ι → ℝ) :
    sol (fun i => (2 : ℝ) • a i) (fun i => 2 * b i) = sol a b := by
  ext x
  simp only [sol, mem_ofPred_eq, real_inner_smul_left]
  constructor <;> intro h i <;> have := h i <;> linarith

lemma s623 : √6 = √2 * √3 := by
  rw [← Real.sqrt_mul (by norm_num)]; norm_num

lemma j51N_eq : j51N = fun i => (2 : ℝ) • jN i := by
  have h2 : √2 ^ 2 = 2 := Real.sq_sqrt (by norm_num)
  have h3 : √3 ^ 2 = 3 := Real.sq_sqrt (by norm_num)
  funext i
  ext k
  fin_cases i <;> fin_cases k <;>
    simp [j51N, jN, fn, F, vc, v1, v2, v3, κ, s623] <;> ring_nf <;> (try simp only [h2, h3]) <;> (try ring_nf)

lemma j51B_eq : j51B = fun i => 2 * jB i := by
  funext i
  fin_cases i <;> simp [j51B, jB, κ] <;> ring

/-- **The plain J51 is the union of the prism and the three half octahedra.** -/
theorem J51Set_eq : J51Set = J51 := by
  rw [J51Set, j51N_eq, j51B_eq, sol_two_smul, J51_eq_faces]; rfl

theorem isPoly_J51Set : IsPoly J51Set := by rw [J51Set_eq]; exact isPoly_J51

theorem dehnSet_J51Set : dehnSet J51Set = (3 / 2 : ℝ) • dehnSet octSet := by
  rw [J51Set_eq]; exact dehnSet_J51

theorem dehnSet_J51Set_tetra : dehnSet J51Set = (-3 : ℝ) • dehnSet ((1 / 2 : ℝ) • tetraSet) := by
  rw [J51Set_eq]; exact dehnSet_J51_tetra

theorem dehnSet_J51Set_ne_zero : dehnSet J51Set ≠ 0 := by
  rw [J51Set_eq]; exact dehnSet_J51_ne_zero

theorem J51Set_copy_ne_zero {Q : Set R3} (h : IsSimilarCopy J51Set Q) : dehnSet Q ≠ 0 := by
  obtain ⟨a, ha, g, rfl⟩ := h
  rw [J51Set_eq]; exact dehnSet_J51_copy_ne_zero ha g

/-- **The triangular bipyramid is the regular tetrahedron with its mirror image in the face `⟪u, x⟫ = 1`**, the
reflection written out. -/
theorem bip_eq_union_plain : Bipyramid.bipSet = tetraSet ∪
    (fun x : R3 => (2 / 3 : ℝ) • Bipyramid.u + (x - ((2 / 3 : ℝ) * ⟪Bipyramid.u, x⟫) • Bipyramid.u)) '' tetraSet := by
  rw [Bipyramid.bip_eq_union]; rfl

end DeltaHepta.Plain
