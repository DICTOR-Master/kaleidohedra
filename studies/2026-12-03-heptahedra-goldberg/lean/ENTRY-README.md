# The DICTO Heptahedra in Lean

A Lean 4 / Mathlib formalisation of **Corollary 2, Proposition 3, the cone part of Theorem 7 and the core of Theorem 8
(one cone and the walls between cones) of DICTO's paper #126**, *The DICTO Heptahedra: Every Tetrahedron Cut at Three
Corners by a Third Fills Space* (Zenodo 2026, version 2,
[doi:10.5281/zenodo.24769694](https://doi.org/10.5281/zenodo.24769694); all versions
[doi:10.5281/zenodo.24698637](https://doi.org/10.5281/zenodo.24698637)).

Author and maintainer: DICTO. The Lean code was written with an AI agent (Claude Code, Opus); see `formalization.yaml`,
section `automation`.

## The result

Take any tetrahedron `O, X₁, X₂, X₃`, keep the corner `O`, and cut each other corner off by the plane parallel to the
opposite face, a third of the way along its edges (`cutTet`). The piece is a heptahedron (3 triangles, 3 pentagons, 1 hexagon).

* **Every tetrahedron** (`corollary2`). The translates of the piece and of its point reflection by the lattice spanned by
  `(2/3)(Xᵢ - O)` cover space, and two different tiles have disjoint interiors. For the regular tetrahedron this is the
  tiling of Conway and Torquato (2006).
* **Parallelepiped halves** (`par_eq_union`, `half2_eq_refl`, `cutTet_eq_half1`). The plane `s + t + r = 3/2` through the
  centre of the parallelepiped `o + s a + t b + r c` splits it into two halves, each the point reflection of the other; the cut
  tetrahedron is the first half for the edges `(2/3)(Xᵢ - O)`.
* **Shells and windows, cone part** (`half1_shift_cone`, `half2_shift_cone`, `window_cover`). Pieces moved by whole-number
  steps stay in the cone of their tetrahedron, and every cone point with `s + t + r < d + 1` lies in a first half of depth at
  most `d` (the build of the growth rule) or a second half of depth at most `d - 1` (the window pieces).

* **Skins and their bond networks, Theorem 8 core** (`Challenge.lean`, section Theorem 8). In the cone coordinates
  `coordMap o a b c x = o + x₀ a + x₁ b + x₂ c` the piece at `n ∈ ℤ³` is the half `∑ tᵢ ≤ 3/2` of the unit cell at `n`
  (`t = x - n`) and the window piece the other half (`coordMap_piece`, `coordMap_window`: the translates of `half1`, `half2`).
  A contact of positive area is three points not on a line in the intersection (`areaContact`); the affine coordinate map
  keeps it both ways (`areaContact_image_iff`).
  - Unit-cube contact lemma (`pent_contact_iff`, `pent_piece_piece`, `pent_window_window`, `pent_overlap`,
    `contact_in_pentagons`): in the whole lattice tiling a pentagon face of the piece at `n` and a pentagon face of the window
    piece at `m` overlap in positive area exactly when `m = n - e_k`; then the overlap is the hexagon `1/2 ≤ ∑ tᵢ ≤ 3/2` on
    the plane `x_k = n_k`, and it is the whole contact of the two pieces. Two different pieces, or two different window
    pieces, never have overlapping pentagon faces.
  - One cone (`skin_network`, `skin_network_real`, `skin_piece_window`): skin `d` is the pieces with `∑ nᵢ = d` and the
    window pieces with `∑ mᵢ = d - 1` (`n, m ≥ 0`). For two different members, a pentagon contact, and also any contact of
    positive area, happens exactly when their sections by the plane `∑ xᵢ = d + 1` share a side. These sections are the up
    triangles (pieces) and down triangles (window pieces) of the triangle `xᵢ ≥ 0, ∑ xᵢ = d + 1` cut into `(d + 1)²`
    (`section_eq`, `skin_sections_cover`, `sections_no_overlap`). So the bond network of skin `d` in one cone is the dual
    graph of that subdivision.
  - A wall between two cones (`wall_piece_piece`, `wall_window_window`, `wall_piece_window`): for the neighbouring cone
    over the same two steps `a, b` with third step `α a + β b - γ c`, `γ > 0`, two pieces meet in positive area exactly when
    both sit on the wall in the same wall cell, and then their pentagon faces on the wall overlap; two window pieces on the
    wall in the same wall cell meet in positive area, inside a triangle face, and no pentagon face of a window piece takes
    part in a contact across the wall; a piece and a window piece of the two cones never meet in positive area.

## Correspondence with the paper

| #126 | Lean (`Challenge.lean`) |
|---|---|
| Corollary 2, tiling part | `corollary2` |
| Proposition 3 | `par_eq_union`, `half2_eq_refl`, `cutTet_eq_half1` |
| Theorem 7, cone part | `half1_shift_cone`, `half2_shift_cone`, `window_cover` |
| Theorem 8, proof: contacts read in unit cubes (affine maps keep them) | `areaContact_image_iff`, `coordMap_piece`, `coordMap_window` |
| Theorem 8, proof: piece at `n` and window piece at `n - e_k`, pentagons overlap in the hexagon `1/2 ≤ tᵢ + tⱼ ≤ 3/2` | `pent_contact_iff`, `pent_overlap`, `contact_in_pentagons`, `skin_piece_window` |
| Theorem 8, proof: no other contacts inside a cone | `pent_piece_piece`, `pent_window_window`, `skin_network` |
| Theorem 8, proof: up triangles = pieces, down triangles = windows; the network in a cone is the dual of the `(d + 1)²` subdivision | `section_eq`, `skin_sections_cover`, `sections_no_overlap`, `skin_network`, `skin_network_real` |
| Theorem 8, proof: across a cone wall, whole pentagons for pieces, small triangles for window pieces, nothing between a piece and a window piece | `wall_piece_piece`, `wall_window_window`, `wall_piece_window` |

Not formalised: the congruence clause of Corollary 2; that the cones of a convex solid's tetrahedra have disjoint interiors
and the counts of Theorem 7; Propositions 4 (Dehn), 5 (fractal dissection), 6 (pits) and 8 (every dimension). From
Theorem 8: the gluing of all cones over a triangulated surface into one network (that two cones without a common wall meet
at most along a ray is a hypothesis of the paper's theorem and is not formalised); the identification of the dual of the
subdivided triangulation with the Goldberg polyhedron GP(d + 1, d + 1) or GP(d + 1, 0) (Goldberg 1937; Caspar and Klug
1962; Coxeter 1971); the lattice refinement (class `(h, k)` cut into `(d + 1)²` gives class `((d + 1)h, (d + 1)k)`); and
Steinitz's theorem for part (b), which the paper cites.

## Proof account

The proofs are in the library `DictoHeptahedra` (namespace `DictoHeptahedraProof`): `Halves` (Proposition 3), `Corollary`
(the cut tetrahedron is the first half; cover by floors of the coordinates; strict parts of two tiles meet only if the tiles
are equal, by uniqueness of coordinates), `Tiling` (interior points satisfy the strict inequalities: from an interior point
one can step a little along each edge and along the diagonal and stay in the tile), `Shells` (cone and cover), `Skins` (Theorem 8: contacts of positive area as three points
not on a line; two coordinates fixed, or one coordinate and the coordinate sum fixed, leave only a line; two different cells
meet only where every differing coordinate is one fixed number; the cone wall by uniqueness of coordinates). `Solution.lean`
transfers each theorem by definitional unfolding.

## Checking

`lake build`, then `scripts/verify-comparator.sh` (Lean's kernel and the toolchain's independent kernels NanoDa and
con-ron). Axioms: `propext`, `Classical.choice`, `Quot.sound` only. Negative controls (in the paper's study record): cutting at
3/5 instead of a third, and the window bound `d + 2` instead of `d + 1`, break the proofs; for Theorem 8: the window piece at `n + e_k` instead of `n - e_k` in the pentagon lemma, the sections taken at
`∑ xᵢ = d + 2` instead of `d + 1`, and the neighbour's third step allowed in the wall plane (`γ ≥ 0` instead of `γ > 0`)
each fail to compile; a changed Challenge statement (`n + e_k` in `pent_contact_iff`) is rejected by the comparator.

## Licence

Apache-2.0 (code); the paper is CC BY-SA 4.0.
