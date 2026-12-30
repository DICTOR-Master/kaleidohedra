# Debrunner's theorem in Lean: scope (now proved; see the update)

**Update, 31 December 2026:** the theorem is now proved in Lean, in the DICTO foundations project `lean-foundations/debrunner` (k-research 4f6b84433, theorem `debrunner`: `IsTiling P g → IsPoly P → dehnSet P = 0`, tilings as in Goldberg Revisited II, standard axioms only). The route below was followed, with the cancellation read as an integral over edge points. Also on 31 December the local comparator accepted this entry at da6ac1742 (Lean kernel, NanoDa, con-ron).

Status, 31 December 2026: **nothing of this is formalised and no work has started.** This note sizes the job.

## What is used, and what is already in Lean

Theorems 5 and 6 of *From Cube to C60* say that the C60 Heptahedron and the flat T, C, D pieces fill space in no
way. The Lean entry proves the periodic case: a convex polytope with a lattice-periodic tiling by congruent copies
(mirror images allowed) has Dehn invariant zero (`periodicTiling_dehnSet`, copied from Goldberg Revisited II), and
these pieces have non-zero Dehn invariant (`dehn_*_ne_zero`, from their edge lists, read from the solids). The step
to tilings of any kind, periodic or not, is Debrunner's theorem:

> [De80] H. E. Debrunner, Über Zerlegungsgleichheit von Pflasterpolyedern mit Würfeln, Arch. Math. 35 (1980)
> 583–587: a polyhedron that tiles space by congruent copies is scissors-congruent to a cube; in particular its
> Dehn invariant is zero.

(Generalised to all dimensions by J. C. Lagarias and D. Moews, Polytopes that fill ℝⁿ and scissors congruence,
Discrete Comput. Geom. 13 (1995) 573–583.) Only the Dehn-invariant consequence is needed here.

Available now: the DehnCanon Dehn invariant `dehnSet` in `ℝ ⊗[ℚ] (ℝ / ℚπ)` for convex polytopes (`IsPoly`, bounded
intersections of finitely many half-spaces), its dissection theorem, isometry invariance and scaling; edge reading
by certificates for named solids; `IsTiling` (cover, disjoint interiors, local finiteness, convex body);
Lebesgue measure on `EuclideanSpace ℝ (Fin 3)`.

## A route (to be checked against [De80] before any work)

1. **Hadwiger invariants.** For a ℚ-linear `f : ℝ → ℚ` with `f(π) = 0`, defined on the ℚ-span of `π` and the
   dihedral angles of `P`, the map `ℓ ⊗ θ ↦ ℓ · f(θ)` is a real-valued additive invariant `Φ_f`. The Dehn invariant
   of `P` is zero if and only if `Φ_f(P) = 0` for every such `f` (the span is finite-dimensional; take coordinate
   functionals of a basis extending `π`).
2. **Interior edges cancel.** Fix a tiling and a large cube `C_n = [−n, n]³`; let `B_n` be the set of tiles meeting
   `C_n`. Cut every edge line of every tile of `B_n` at the end points of the edges and faces it meets: finitely
   many segments. Around a segment in the interior of the union, the tiles containing it fill the full turn, so
   their angles at it (dihedral angles of the tiles, or `π` where the segment lies inside a face) add to `2π`, and
   `f(2π) = 0`. Hence `N_n · Φ_f(P)` is a sum over the segments on the boundary of the union only.
3. **Growth.** By local finiteness and the minimum dihedral angle, at most `K` tiles meet at a segment, so each
   boundary term is at most `K · max |f(αᵢ)|` times its length; the boundary lies in the tiles meeting `∂C_n`, of
   which there are `O(n²)` (volume count), so the boundary sum is `O(n²)`. But `N_n ≥ vol(C_n) / vol(P)`, of order
   `n³`. So `Φ_f(P) = 0` for every `f`, and the Dehn invariant of `P` is zero.

## Mathlib gaps

* **Polytope faces and edges.** Mathlib has convex sets, exposed faces and extreme points, but no face lattice of a
  polytope, no edges with lengths and dihedral angles as a general construction. The DehnCanon reads edges only
  through per-solid certificates; a general theorem "the `dehnSet` of an `IsPoly` set is the sum over its geometric
  edges of length ⊗ interior dihedral angle" is missing.
* **Tangent cones and angle additivity.** The cone of a polytope at a point of an edge (a wedge of the dihedral
  angle), of a face (a half-space), of the interior (all of space); that the cones of the tiles at a point cover
  space with disjoint interiors; that wedges round a line with disjoint interiors that cover space have angles adding
  to `2π` (a measure on the circle of directions; Mathlib has `Real.Angle` and oriented angles in the plane, not this
  additivity).
* **Segments of an arrangement.** Finitely many break points on each edge line inside a bounded region, from local
  finiteness.
* **Hadwiger functionals on the tensor product.** Separation of `ℝ ⊗[ℚ] W` (`W` finite-dimensional over ℚ) by the
  maps `ℓ ⊗ w ↦ ℓ · f(w)`: available in pieces (`Basis.extend`, `TensorProduct` with a basis), not assembled.
* **Counting tiles.** Volume bounds for the tiles meeting a cube and its boundary: elementary with Mathlib's
  measure theory, but not in the library.

## Rough size

| Part | Lemmas (rough) |
|---|---|
| General edge reading of `dehnSet` (geometric edges, lengths, dihedral angles) | 25–40 |
| Tangent cones of polytopes; cones of tiles at a point cover space | 15–25 |
| Angle additivity round a line (`2π`) | 15–25 |
| Segments of the edge arrangement in a bounded region | 10–15 |
| Hadwiger functionals and the separation of the tensor product | 10–15 |
| Counting: `N_n` of order `n³`, boundary of order `n²` | 10–15 |
| Assembly | 5–10 |
| **Total** | **about 90–145** |

The largest single gap is the general edge reading (the first row): with it, the rest is ordinary analysis and
combinatorics. Nothing has been started.
