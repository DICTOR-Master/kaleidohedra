module

public import Mathlib
public import Debrunner

@[expose] public section

/-!
# Debrunner's theorem (DICTO): the statements, proved

**Informal statement.** If congruent copies of a convex polytope `P` tile Euclidean 3-space, then the Dehn invariant
of `P` is zero (H. E. Debrunner, Über Zerlegungsgleichheit von Pflasterpolyedern mit Würfeln, Arch. Math. 35 (1980)
583–587). No periodicity is assumed.

**Tilings.** `IsTiling P g` (for a family `g : ι → Space ≃ᵃⁱ[ℝ] Space` of isometries of Euclidean 3-space, mirror
images allowed) says: `P` is a convex body (compact, convex, with non-empty interior); the index type is countable;
the copies `g i '' P` cover space; they have pairwise disjoint interiors; and they are locally finite (every bounded
set meets only finitely many of them). `Space`, `IsConvexBody`, `IsTiling` and `intShift` are the definitions of
DICTO's Goldberg Revisited Part II entry (goldberg-revisited-part2-lean, PALOMAR-2026-12-12-000015), copied
unchanged, with their namespace `GoldbergRevisited`.

**Convex polytopes and the Dehn invariant.** `IsPoly P`: `P` is a bounded intersection of finitely many closed
half-spaces. `dehnSet P` is defined from the set `P` alone, in `ℝ ⊗[ℚ] (ℝ / ℚπ)`: at a point `x` of `P` the
directions that stay in `P` form a cone (`tcone`); where the directions `v` with `v` and `-v` in the cone span a line
`K`, the angle at `x` is `2π · area(cone ∩ unit disc of K^⊥) / area(unit disc of K^⊥)` (`wedgeAngle`), taken modulo
rational multiples of `π`; elsewhere the class is `0`; `dehnSet P` adds, over the angle classes `θ`, (length of the
points with class `θ`) `⊗ θ`. For a convex polytope with interior points this is the sum over the edges of
(length) `⊗` (interior dihedral angle), proved in the Dehn Canon entry (`dehnSet_eq_edge_sum`; not restated here).
These definitions, and the regular tetrahedron `tetraSet` and the cube `cubeSet s = [-s, s]³`, are those of DICTO's
entry on Hilbert's third problem (dehn-canon-lean, PALOMAR-2026-11-20-000003), copied unchanged, with their namespace
`DehnCanon`.

**Statements** (namespace `DictoDebrunner`):
1. `debrunner`: **Debrunner's theorem.** For every family `g` of isometries and every convex polytope `P`, if the
   copies `g i '' P` tile space (`IsTiling P g`), then `dehnSet P = 0`.
2. The hypotheses can hold, and the conclusion is not automatic: `cube_isTiling` (the translates of the cube
   `[-1/2, 1/2]³` by the integer vectors tile space), `cube_isPoly` (it is a convex polytope), `cube_dehnSet` (its
   Dehn invariant is zero); `tetra_dehnSet_ne_zero` (the regular tetrahedron's Dehn invariant is not zero) and
   `tetra_not_isTiling` (so no family of isometric copies of it tiles space).
-/

namespace GoldbergRevisited

open Set

/-- Euclidean 3-space -/
abbrev Space := EuclideanSpace ℝ (Fin 3)

/-- `P` is a convex body: compact, convex, with non-empty interior -/
def IsConvexBody (P : Set Space) : Prop :=
  IsCompact P ∧ Convex ℝ P ∧ (interior P).Nonempty

/-- **the isometric copies `g i '' P` tile space**: (d) `P` is a convex body (compact, convex, non-empty
interior), the index type is countable, and the copies (a) cover space, (b) have pairwise disjoint interiors, and
(c) are locally finite: every bounded set meets only finitely many of them -/
def IsTiling {ι : Type} (P : Set Space) (g : ι → Space ≃ᵃⁱ[ℝ] Space) : Prop :=
  IsConvexBody P ∧ Countable ι ∧ (⋃ i, g i '' P) = univ ∧
    (Pairwise fun i j => Disjoint (interior (g i '' P)) (interior (g j '' P))) ∧
    ∀ B : Set Space, Bornology.IsBounded B → {i | (g i '' P ∩ B).Nonempty}.Finite

/-- the translation of space by the integer vector `x` -/
noncomputable def intShift (x : Fin 3 → ℤ) : Space ≃ᵃⁱ[ℝ] Space :=
  AffineIsometryEquiv.constVAdd ℝ Space (WithLp.toLp 2 fun i => (x i : ℝ))

end GoldbergRevisited

namespace DehnCanon

-- from DehnCanon1.lean
section
open Real TensorProduct

/-- The rational multiples of π, a ℚ-subspace of ℝ. -/
noncomputable def ratPi : Submodule ℚ ℝ := Submodule.span ℚ {π}

/-- Angles modulo rational multiples of π. -/
abbrev Angle := ℝ ⧸ ratPi

/-- Where Dehn invariants live. -/
abbrev DehnSpace := ℝ ⊗[ℚ] Angle

end

-- from Dehn2Poly.lean
section
open scoped RealInnerProductSpace
open Set

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E]

/-- The solution set of a system of linear inequalities `⟪a i, x⟫ ≤ b i`. -/
def sol {ι : Type} (a : ι → E) (b : ι → ℝ) : Set E := {x | ∀ i, ⟪a i, x⟫ ≤ b i}

/-- A convex polytope: a bounded intersection of finitely many closed half-spaces. -/
def IsPoly (P : Set E) : Prop :=
  Bornology.IsBounded P ∧ ∃ (ι : Type) (_ : Fintype ι) (a : ι → E) (b : ι → ℝ), P = sol a b

end

-- from Dehn2Local.lean
section
open scoped RealInnerProductSpace
open Set MeasureTheory Module TensorProduct

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℝ E] [FiniteDimensional ℝ E]
  [MeasurableSpace E] [BorelSpace E]

/-- The cone of directions that stay in `P` near the point `x` of `P` (empty when `x ∉ P`). -/
def tcone (P : Set E) (x : E) : Set E := {v | x ∈ P ∧ ∃ t : ℝ, 0 < t ∧ x + t • v ∈ P}

/-- The span of the directions `v` of a cone for which `-v` is in the cone too. -/
def linSpace (T : Set E) : Submodule ℝ E := Submodule.span ℝ {v | v ∈ T ∧ -v ∈ T}

/-- The part of the cone `T` inside the open unit disc of the space perpendicular to `K`. -/
def wedgeSet (T : Set E) (K : Submodule ℝ E) : Set Kᗮ := {w | (w : E) ∈ T ∧ ‖w‖ < 1}

/-- The angle of the cone `T` around the line `K`: 2π × area(T ∩ unit disc of Kᗮ) / area(unit disc of Kᗮ). -/
noncomputable def wedgeAngle (T : Set E) (K : Submodule ℝ E) : ℝ :=
  2 * Real.pi * ((volume (wedgeSet T K)).toReal / (volume (Metric.ball (0 : Kᗮ) 1)).toReal)

/-- The angle class in ℝ/ℚπ of a cone: its angle around `linSpace` when that is a line, else 0. -/
noncomputable def theta (T : Set E) : Angle :=
  if finrank ℝ (linSpace T) = 1 then Submodule.Quotient.mk (wedgeAngle T (linSpace T)) else 0

/-- The dihedral angle class of the set `P` at the point `x` (0 unless `x` is an edge point). -/
noncomputable def edgeAngle (P : Set E) (x : E) : Angle := theta (tcone P x)

/-- **The Dehn invariant of a set**, in ℝ ⊗[ℚ] (ℝ/ℚπ): Σ over angle classes θ of length{edge points with class θ} ⊗ θ. -/
noncomputable def dehnSet (P : Set E) : DehnSpace :=
  ∑ᶠ θ : Angle, (μH[1] {x | edgeAngle P x = θ}).toReal ⊗ₜ[ℚ] θ

end

-- from Dehn2R3.lean
section
open scoped RealInnerProductSpace
open Set MeasureTheory Measure Module TensorProduct

/-- Coordinate 3-space. -/
abbrev R3 := EuclideanSpace ℝ (Fin 3)

/-- Outward face normals of the regular tetrahedron with corners (−1,−1,−1), (1,1,−1), (1,−1,1), (−1,1,1). -/
def tetN : Fin 4 → R3 := ![!₂[1, 1, 1], !₂[-1, -1, 1], !₂[-1, 1, -1], !₂[1, -1, -1]]

/-- The regular tetrahedron with corners (−1,−1,−1), (1,1,−1), (1,−1,1), (−1,1,1) (edge 2√2). -/
def tetraSet : Set R3 := sol tetN (fun _ => 1)

/-- Outward face normals of a cube: ± the three coordinate directions. -/
noncomputable def cubeN : Fin 3 × Bool → R3 :=
  fun p => if p.2 then EuclideanSpace.single p.1 1 else -EuclideanSpace.single p.1 1

/-- The cube `[-s, s]³` (edge 2s). -/
def cubeSet (s : ℝ) : Set R3 := sol cubeN (fun _ => s)

end

end DehnCanon
-- END DEFINITIONS

namespace DictoDebrunner

open GoldbergRevisited DehnCanon

/-- **Debrunner's theorem (1980)**: if the isometric copies `g i '' P` of a convex polytope `P` tile space (cover
it, with pairwise disjoint interiors, locally finite; mirror images allowed; no periodicity assumed), then the Dehn
invariant of `P` is zero. -/
theorem debrunner {ι : Type} {P : Set Space} {g : ι → Space ≃ᵃⁱ[ℝ] Space} (h : IsTiling P g) (hP : IsPoly P) :
    dehnSet P = 0 :=
  _root_.Debrunner.debrunner h hP

/-- **The cube tiles space**: the translates of the cube `[-1/2, 1/2]³` by the integer vectors form a tiling. -/
theorem cube_isTiling : IsTiling (cubeSet (1 / 2)) intShift :=
  _root_.Debrunner.cube_isTiling

/-- The cube `[-1/2, 1/2]³` is a convex polytope. -/
theorem cube_isPoly : IsPoly (cubeSet (1 / 2)) :=
  _root_.DehnCanon.Library.isPoly_cube (1 / 2)

/-- The Dehn invariant of the cube `[-1/2, 1/2]³` is zero. -/
theorem cube_dehnSet : dehnSet (cubeSet (1 / 2)) = 0 :=
  _root_.DehnCanon.Library.dehnSet_cube (1 / 2) one_half_pos

/-- The Dehn invariant of the regular tetrahedron is not zero (Dehn 1901). -/
theorem tetra_dehnSet_ne_zero : dehnSet tetraSet ≠ 0 :=
  _root_.DehnCanon.Library.dehnSet_tetra_ne_zero

/-- **The regular tetrahedron does not tile space**: no family of isometric copies of it is a tiling. -/
theorem tetra_not_isTiling {ι : Type} (g : ι → Space ≃ᵃⁱ[ℝ] Space) : ¬ IsTiling tetraSet g :=
  _root_.Debrunner.tetra_not_isTiling g

end DictoDebrunner
