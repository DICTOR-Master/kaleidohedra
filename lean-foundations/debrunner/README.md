# Debrunner's Theorem in Lean

A Lean 4 / Mathlib formalisation of **Debrunner's theorem**: if congruent copies of a convex polytope tile
Euclidean 3-space, the Dehn invariant of the polytope is zero.

**Known, new, and the question answered.** Known: H. E. Debrunner, *Über Zerlegungsgleichheit von Pflasterpolyedern
mit Würfeln*, Arch. Math. 35 (1980) 583–587 (doi:10.1007/BF01235384): a polyhedron that tiles space by congruent
copies is scissors congruent to a cube, and so has Dehn invariant zero (accounts of the paper differ on whether the
tiling is assumed periodic; J. C. Lagarias and D. Moews, *Polytopes that fill ℝⁿ and scissors congruence*, Discrete
Comput. Geom. 13 (1995) 573–583, prove the Dehn-invariant statement for every tiling, in every dimension). The
proof tests the invariant with Hadwiger's additive functionals `ℓ ⊗ θ ↦ ℓ · f(θ)`, `f` ℚ-linear with `f(π) = 0`
(H. Hadwiger, *Vorlesungen über Inhalt, Oberfläche und Isoperimetrie*, Springer 1957). New: a machine-checked proof,
for tilings with no periodicity assumed, with the Dehn invariant defined from the set alone (DICTO's Dehn Canon)
and tilings in the strict sense of DICTO's Goldberg Revisited entries (countably many isometric copies, mirror
images allowed, covering space, pairwise disjoint interiors, locally finite). A web search (31 December 2026) found
no other Lean formalisation of the theorem. Question answered: does every convex polytope that tiles space by
congruent copies have Dehn invariant zero, in these definitions? Yes.

6 compared theorems (namespace `DictoDebrunner`), standard axioms only (`propext`, `Classical.choice`,
`Quot.sound`).

## Definitions carried from other DICTO entries

`Challenge.lean` imports only Mathlib. Every definition in it is copied word for word, with its namespace:

* `GoldbergRevisited.Space`, `IsConvexBody`, `IsTiling` and `intShift` (the translation by an integer vector):
  DICTO's Goldberg Revisited Part II entry (goldberg-revisited-part2-lean, PALOMAR-2026-12-12-000015), which carries
  them unchanged from the Part I entry (PALOMAR-2026-12-06-000062).
* `DehnCanon.ratPi`, `Angle`, `DehnSpace`, `sol`, `IsPoly`, `tcone`, `linSpace`, `wedgeSet`, `wedgeAngle`, `theta`,
  `edgeAngle`, `dehnSet`, `R3`, `tetN`, `tetraSet`, `cubeN`, `cubeSet`: DICTO's entry on Hilbert's third problem
  (dehn-canon-lean, PALOMAR-2026-11-20-000003). Its instance `Fact (finrank ℝ R3 = 3)` is not needed and is not
  carried.

```lean
abbrev Space := EuclideanSpace ℝ (Fin 3)

def IsConvexBody (P : Set Space) : Prop :=
  IsCompact P ∧ Convex ℝ P ∧ (interior P).Nonempty

def IsTiling {ι : Type} (P : Set Space) (g : ι → Space ≃ᵃⁱ[ℝ] Space) : Prop :=
  IsConvexBody P ∧ Countable ι ∧ (⋃ i, g i '' P) = univ ∧
    (Pairwise fun i j => Disjoint (interior (g i '' P)) (interior (g j '' P))) ∧
    ∀ B : Set Space, Bornology.IsBounded B → {i | (g i '' P ∩ B).Nonempty}.Finite

def IsPoly (P : Set E) : Prop :=
  Bornology.IsBounded P ∧ ∃ (ι : Type) (_ : Fintype ι) (a : ι → E) (b : ι → ℝ), P = sol a b

noncomputable def dehnSet (P : Set E) : DehnSpace :=
  ∑ᶠ θ : Angle, (μH[1] {x | edgeAngle P x = θ}).toReal ⊗ₜ[ℚ] θ
```

`dehnSet P` lives in `ℝ ⊗[ℚ] (ℝ / ℚπ)`. At a point `x` of `P` the directions that stay in `P` form a cone
(`tcone`); where the directions `v` with `v` and `-v` in the cone span a line `K`, the angle class at `x` is
`2π · area(cone ∩ unit disc of K^⊥) / area(unit disc of K^⊥)` (`wedgeAngle`) modulo rational multiples of `π`, and
elsewhere it is `0`; `dehnSet P` adds (length of the points of class `θ`) `⊗ θ` over the classes. The Dehn Canon
entry proves that for a convex polytope with interior points this is the sum over the edges of (length) `⊗`
(interior dihedral angle) (`dehnSet_eq_edge_sum`, compared there).

## The result

```lean
theorem debrunner {ι : Type} {P : Set Space} {g : ι → Space ≃ᵃⁱ[ℝ] Space} (h : IsTiling P g) (hP : IsPoly P) :
    dehnSet P = 0
```

The family `g` is any family of isometries of space (mirror images included), indexed by any type; nothing about
periodicity or a lattice is assumed. `IsTiling` makes `P` a convex body, so `P` is a convex polytope with interior
points.

## The statements

| Statement | Lean (`DictoDebrunner`) | Scope and hypotheses |
|---|---|---|
| Debrunner's theorem | `debrunner` | every index type `ι`, every family of isometries `g`, every set `P` with `IsTiling P g` and `IsPoly P` |
| The hypotheses can hold | `cube_isTiling`, `cube_isPoly` | the cube `cubeSet (1/2) = [-1/2, 1/2]³` and its translates by all integer vectors (`intShift`) form a tiling; the cube is a convex polytope |
| The conclusion for the cube | `cube_dehnSet` | the Dehn invariant of `[-1/2, 1/2]³` is zero |
| The conclusion is not automatic | `tetra_dehnSet_ne_zero`, `tetra_not_isTiling` | the regular tetrahedron `tetraSet` (corners (−1,−1,−1), (1,1,−1), (1,−1,1), (−1,1,1)) has Dehn invariant not zero (Dehn 1901); for every index type and every family of isometries, its copies are not a tiling |

**Not formalised:**

* Debrunner's stronger conclusion, that a tiling polyhedron is scissors congruent to a cube: it needs Sydler's
  converse of Dehn's theorem (J.-P. Sydler, Comment. Math. Helv. 40 (1965) 43–80), which is not formalised;
* tilings by polyhedra that are not convex, tilings by copies of several different solids, and dimensions other
  than 3 (Lagarias and Moews);
* the edge form of the conclusion (the sum over the edges of length ⊗ dihedral angle is zero): the library proves
  the edge reading `dehnSet_eq_sum_edges` and its Hadwiger form `hadwiger_dehnSet`, not compared here; the Dehn
  Canon entry compares `dehnSet_eq_edge_sum`.

## Proof account

The proofs are in the library `Debrunner` (with `DehnCanon/`, seventeen modules of the Dehn Canon entry,
unchanged). `Solution.lean` restates the definitions and statements of `Challenge.lean` word for word and proves
each statement by `exact` of a library theorem; `scripts/check-constants.sh` checks that every constant of
`Challenge.lean` (31, with the auxiliary constants Lean makes) has the same type and, for definitions, the same value
in `Solution.lean`. The library states its theorems with its own copies of the same definitions (namespaces
`Debrunner` and `DehnCanon.Library`); the two copies are equal by definition.

* `DehnEdges`: the edge reading of `dehnSet` from the set alone. The points of `P` with one tangent cone form a
  segment when that cone has a line as lineality space; for a convex polytope there are finitely many, and
  `dehnSet P = Σ over edges e of length(e) ⊗ dihedral(e)` (`dehnSet_eq_sum_edges`).
* `Hadwiger`: for `f : ℝ →ₗ[ℚ] ℚ` with `f π = 0`, the map `ℓ ⊗ θ ↦ ℓ · f(θ)` on `ℝ ⊗[ℚ] (ℝ/ℚπ)`; an element is zero
  if and only if every such functional vanishes on it (`dehnSpace_eq_zero_iff`, from a ℚ-basis of `ℝ/ℚπ`).
* `AngleSum`: convex cones invariant along a line `K`, with pairwise disjoint interiors, have angles round `K`
  adding to at most 2π, and exactly 2π when they cover space (measure additivity on the unit disc of `K^⊥`).
* `Integral`: the Hadwiger invariant of a convex polytope is the integral over its points of `f` of its angle class
  (the Hadwiger density), and congruent copies have the same integral.
* `Tiling`: for a locally finite family of convex polytopes covering space with disjoint interiors, finitely many
  tiles contain a point, near the point each tile is its tangent cone, and the tangent cones of the tiles at the
  point cover space with disjoint interiors; so the angles round a line add to 2π.
* `Faces`: at a point of a face the cone is a half-space (angle π), at an interior point all of space (2π); on every
  edge of every tile, the points where the Hadwiger densities of the tiles do not add to zero have length zero
  (`f(π) = f(2π) = 0`).
* `Cancel`: for a finite patch `F` of tiles only the boundary tiles (those meeting a tile outside `F`) contribute, so
  `#F · |Φ_f(P)| ≤ #∂F · ∫ |density of P|`; if patches with `#∂F ≤ ε · #F` exist for every `ε > 0`, then
  `dehnSet P = 0`.
* `Counting`: the tiles meeting a ball of radius `R` give such patches: their number is at least `vol B(0,R) / vol P`,
  and the boundary tiles lie in the shell `R − D < |x| ≤ R + D` (`D` the diameter of `P`), whose volume is of order
  `R²` (volumes of tiles add because two tiles meet in a null set).
* `Main`: `debrunner`. `Anchors`: `cube_isTiling` (round each coordinate to cover; two different integer translates
  differ by at least 1 in some coordinate, so their interiors are disjoint; a bounded set meets the translates in a
  box only) and `tetra_not_isTiling` (the canon's `dehnSet_tetra_ne_zero` with `debrunner`).
* `Controls`, `CountingControls`: negative controls, proved in the build (below).

## Why it is of interest

* **No periodicity.** The theorem holds for every tiling by congruent copies in the strict sense of `IsTiling`, with
  any countable index set and mirror images allowed. DICTO's Goldberg Revisited Part II entry proves the
  lattice-periodic case (`periodicTiling_dehnSet`); this entry removes the lattice.
* **One invariant, read from the set.** The Dehn invariant is the Dehn Canon's `dehnSet`, defined from the set with
  no list of edges; the edge reading is proved in the library for every convex polytope.
* **A tool for impossibility.** Any convex polytope with a non-zero Dehn invariant fills space in no way at all; the
  regular tetrahedron is the example compared here.

## Files

- `Challenge.lean`: the statement surface (definitions and statements, every proof `sorry`), 6 compared theorems;
  read this first.
- `Solution.lean`: the same definitions and statements with proofs.
- `Debrunner/`, `Debrunner.lean`: the proof library; `DehnCanon/`: the Dehn Canon modules (above).
- `comparator.json`: the 6 compared theorems and the permitted axioms.
- `Axioms.lean`, `axioms.log`: `#print axioms` for the library theorems; `SolutionAxioms.lean`, `SolutionAxioms.log`:
  for the 6 statements.
- `lean/`: progress notes and an axiom log of the library.
- `scripts/check-constants.sh`: the constants check above; `scripts/check-lean-sources.py`,
  `scripts/verify-comparator.sh`, `scripts/validate-formalization.rb` (Palomar template).
- `CLAIMS.md`: every claim with its compared theorems.
- `formalization.yaml`: metadata (v0.4).

## Build and check

```text
lake exe cache get
lake build
lake env lean SolutionAxioms.lean
./scripts/check-constants.sh
python3 scripts/check-lean-sources.py
./scripts/verify-comparator.sh
```

Toolchain `leanprover/lean4:v4.35.0-rc2`, Mathlib `v4.35.0-rc2`. `scripts/verify-comparator.sh` runs the toolchain's
`lake comparator` with Lean's kernel and the independent kernels NanoDa and con-ron; it needs the packages as real
directories in `.lake/packages` (as `lake exe cache get` makes them). Axioms: `propext`, `Classical.choice`,
`Quot.sound` only; no `sorry` outside `Challenge.lean`, no `native_decide`, no `axiom`.

Submission, when the author decides: <https://submit.palomar-registry.org/>.

Controls in the library (proved in the build): the regular tetrahedron has an edge in the sense of the edge reading,
and dropping the lengths or the angles from the edge sum changes its value; the cube's edge sum is zero; Hadwiger
functionals need `f π = 0`; a half-space has angle π round a line in its boundary, and two opposite half-spaces add
to 2π; without the cover, or without disjoint interiors, the angle sum fails; without disjoint interiors, `k` sets of
volume `v` inside a set `B` need not have `k · v ≤ vol B`.

## Authorship

DICTO: the project, the choice of the theorem, and the definitions of filling space and of the Dehn invariant (from
his registered entries). The theorem is Debrunner's; the proof route (Hadwiger functionals, cancellation inside a
patch, a volume count) is classical, and the Lean proof is not a transcription of Debrunner's paper. No independent
human line-by-line audit of the Lean code has been made. The Lean code was written with Claude (Anthropic), as
declared in formalization.yaml.

## Licence

Apache-2.0 (`LICENSE`).
