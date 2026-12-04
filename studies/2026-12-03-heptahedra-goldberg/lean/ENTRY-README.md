# The DICTO Heptahedra in Lean

A Lean 4 / Mathlib formalisation of **Corollary 2, Proposition 3, the cone part of Theorem 7, Theorem 8 for the
icosahedron, dodecahedron, octahedron and cube builds, and Proposition 10 (the star law) of DICTO's paper #126**, *The DICTO
Heptahedra: Every Tetrahedron Cut at Three Corners by a Third Fills Space* (Zenodo 2026, version 3; version 2
[doi:10.5281/zenodo.24769694](https://doi.org/10.5281/zenodo.24769694); all versions
[doi:10.5281/zenodo.24698637](https://doi.org/10.5281/zenodo.24698637)).

**Known, new, and the question answered.** The piece is known as a type: a plane through the centre of a parallelepiped that
cuts all six faces divides it into two congruent space-filling heptahedra (Goldberg 1978, Section 4 and types 7-XVI, 7-XVII;
Goldberg 1977 for the halves of the cube and of rhombohedra cut at right angles to the main diagonal), and for the regular
tetrahedron the piece and its tiling are in Conway and Torquato (2006). DICTO found the pieces independently, by another
route, and Goldberg's general fact is credited. The cages are classical too: the Goldberg polyhedra GP(h, k) (Goldberg 1937),
the icosahedral triangulations of class (h, k) (Caspar and Klug 1962; Coxeter 1971), whose duals include the carbon cages
C20, C60, C80, C240, …. New in the source and proved here for every depth `d`: build the pieces outward from the centre of a
solid, cone by cone over its surface triangles; then the pieces of skin `d` touching through their pentagon faces form exactly
the dual graph of the surface cut into `(d + 1)²` small triangles per face (`global_network`), one piece for each vertex of
that graph and one pentagon contact for each edge. For the dodecahedron and icosahedron builds (proved to satisfy the
hypothesis from exact coordinates) this is the network of the Goldberg cages GP(d + 1, d + 1) (C60, C240, C540, C960, …) and
GP(d + 1, 0) (C20, C80, C180, C320, …), matched to independently built cage graphs by kernel-checked isomorphisms for
`d = 0` to `3`; the octahedron and cube builds give the cube graph and the truncated octahedron. Question answered (DICTO's):
which pieces cut from the centre of a solid fill space, and what do their skins build around it? And where do the cut
corners go: the corner cut at a point is the one-third homothety of its tetrahedron (1/27 of the volume, the heptahedron
keeping exactly 8/9), and at an atom of the close-packed honeycomb the 48 corners cut there form one solid star.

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

* **The whole build, Theorem 8** (`Challenge.lean`, last section). `ClosedFan` is the cone-adjacency hypothesis (independent
  steps; across each wall a partner cone sharing two steps with its third step strictly on the other side; any two cones
  that are not partners separated by a linear form vanishing at most along one edge ray).
  - `global_network`: in a closed fan, two different members of skin `d` have a bond (a pentagon contact) exactly when
    their small triangles share a side; the bond network of skin `d` is the dual graph of the surface cut into `(d + 1)²`
    small triangles per face.
  - `ico_closedFan`, `dod_closedFan`: the icosahedron build (20 cones over the faces of the icosahedron) and the
    dodecahedron build (60 cones over the triangles of the pentakis dodecahedron) are closed fans, proved from exact
    coordinates in `ℤ[φ]` by kernel-checked certificates (wall coefficients by Cramer's rule, a separating plane for every
    other pair), for any positive placement `λ` of the corners along their directions; `ico_surface`, `dod_surface` check
    that the triangles are the faces of the icosahedron and of the pentakis dodecahedron.
  - `ico_network`, `dod_network`: the global statement for the two builds; `ico_pieces`, `dod_pieces`: skin `d` has
    `20 (d + 1)²` and `60 (d + 1)²` members; `ico_bonds`, `dod_bonds`: every member has exactly three bonds, and there are
    `30 (d + 1)²` and `90 (d + 1)²` bonds.
  - `ico_skin0_C20`, `ico_skin1_C80`, `ico_skin2_C180`, `ico_skin3_C320`, `dod_skin0_C60`, `dod_skin1_C240`,
    `dod_skin2_C540`, `dod_skin3_C960`: for skins 0 to 3 the bond graph is isomorphic to the Goldberg graphs C20, C80,
    C180, C320 (GP(1,0), GP(2,0), GP(3,0), GP(4,0)) and C60, C240, C540, C960 (GP(1,1), GP(2,2), GP(3,3), GP(4,4)). These
    are built independently: the dodecahedron and the truncated icosahedron from coordinates, then chamfers (C80, C240,
    C320 = chamfer of C80, C960 = chamfer of C240) and leapfrogs (C180 = leapfrog of C60, C540 = leapfrog of C180), each
    stage tabulated and checked against its definition by the kernel. That the chamfer and the leapfrog are the
    Goldberg–Coxeter operations GC(2,0) and GC(1,1), multiplying the class, is cited (Dutour Sikirić and Deza 2004), not
    formalised. Each isomorphism is a permutation found by search and checked by the kernel.
* **The octahedron and cube builds (the swap)** (`OctBody.lean`, `OcBuilds.lean`). `octBody`: the 8 half cubes of the
  octahedron with vertices `±3 e_i` make exactly the truncated octahedron `|xᵢ| ≤ 2, |x₀| + |x₁| + |x₂| ≤ 3`, and two of
  them meet only on a coordinate plane (`octBody_disjoint`). `oct_closedFan`, `cub_closedFan`, `oct_surface`,
  `cub_surface`, `oct_network`, `cub_network`, `oct_bonds`, `cub_bonds`: the octahedron build (8 cones) and the cube build
  (24 cones over the tetrakis hexahedron) are closed fans from exact coordinates, with the global network theorem,
  `8 (d + 1)²` and `24 (d + 1)²` members and three bonds each. `oct_skin0_Q3`, `cub_skin0_truncOct`: the octahedron build's
  body has the bond network of the cube, and the cube build's body that of the truncated octahedron (the permutohedron of
  order 4), both graphs from coordinates.

* **Every class (h, k), M3 — in the library, not compared** (`Builds2.lean`, `GPNet.lean`, `ClassData.lean`, `ClassIsoData.lean`, `ClassBuilds.lean`). For
  the heptahedron sets of classes (1,1), (2,0), (2,1), (3,1), (3,2) (as in the paper's Figures 8, 9: the class-(h, k) lattice
  points on the icosahedron, projected to the sphere, cut from the centre over the faces of their convex hull):
  `c*_closedFan` (closed fans, by an exact convexity certificate, `closedFan_of_convex`), `c*_network`, `c*_bonds`, and
  `c*_body_GP`: the body's bond network is isomorphic to GP(h, k) = `gpNet h k`, the dual of the class-(h, k) geodesic
  triangulation computed from the triangular-lattice net on the icosahedron (Goldberg's and Coxeter's definition; no
  Goldberg–Coxeter operation cited). The chiral classes give C140, C260, C380. A graph isomorphism does not distinguish
  GP(h, k) from its mirror GP(k, h). These theorems are proved and checked by Lean's kernel when the library builds, but
  they are not in `Challenge.lean`: replaying them in the independent kernel con-ron exceeded the memory limit.

* **The star law, Proposition 10** (`Challenge.lean`, section Stars). The corner cut at `v` is the image of the tetrahedron
  under the homothety of centre `v` and ratio `1/3` (`cornerAt_eq_third`); a tetrahedron is its heptahedron and its three cut
  corners (`tetra_eq_cut_union`); the corner has `1/27` of the volume for any Haar measure in dimension 3
  (`volume_cornerAt`), and in `ℝ³` the heptahedron has exactly `8/9` (`volume_cutTet`). The vertex star of the
  tetrahedral-octahedral honeycomb (atom `0`, neighbours `(±6, ±6, 0)`, …; 48 corners indexed by `SIdx`): the corners
  cover the octahedron `|x₀| + |x₁| + |x₂| ≤ 2` (`fcc_star_cover`), their open cones are disjoint (`fcc_star_disjoint`),
  each wall through the atom belongs to exactly two corners (`fcc_star_walls`, kernel computation in 18 blocks), and there
  are 48 (`fcc_star_card`).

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
| Theorem 8: the network of skin `d` has the graph of the dual of `Δ_{d+1}` (whole build) | `global_network`, `ico_network`, `dod_network` |
| Theorem 8, hypothesis: the cones fill space without overlap (for the two builds, from coordinates) | `ico_closedFan`, `dod_closedFan`, `ico_surface`, `dod_surface` |
| Theorem 8 (a): one heptahedron per atom, 3 bonds per piece | `ico_pieces`, `dod_pieces`, `ico_bonds`, `dod_bonds` |
| Theorem 8 (a): C20, C80, C180, C320 (icosahedron), C60, C240, C540, C960 (dodecahedron) | `ico_skin0_C20` … `ico_skin3_C320`, `dod_skin0_C60` … `dod_skin3_C960` |
| Theorem 8 (a): the octahedron body is the truncated octahedron; the cube and octahedron networks (Figure 10) | `octBody`, `octBody_disjoint`, `oct_skin0_Q3`, `cub_skin0_truncOct`, `oct_bonds`, `cub_bonds` |
| Proposition 10 (a), (c): the cut corner is the one-third homothety; 1/27 and 8/9 of the volume | `cornerAt_eq_third`, `tetra_eq_cut_union`, `volume_cornerAt`, `volume_cutTet` |
| Proposition 10 (b), the close-packed vertex star: one solid star of 48 corners | `fcc_star_cover`, `fcc_star_disjoint`, `fcc_star_walls`, `fcc_star_card` |

Not formalised: the congruence clause of Corollary 2; that the cones of a convex solid's tetrahedra have disjoint interiors
and the counts of Theorem 7; Propositions 4 (Dehn), 5 (fractal dissection), 6 (pits) and 9 (every dimension). From
Theorem 8: the identification of the dual of the subdivided triangulation with the Goldberg polyhedron GP(d + 1, d + 1) or
GP(d + 1, 0) for `d ≥ 4` (Goldberg 1937; Caspar and Klug 1962; Coxeter 1971; checked here for `d = 0` to `3`); the lattice
refinement (class `(h, k)` cut into `(d + 1)²` gives class `((d + 1)h, (d + 1)k)`); part (b) (for the five classes above only in the library, not compared; other classes not at all), and Steinitz's theorem for part (b), which the paper cites. The cone-adjacency hypothesis is proved
for the icosahedron, dodecahedron, octahedron and cube builds (general convex solids: stated as the hypothesis `ClosedFan`).
From Proposition 10: part (b) for honeycombs other than the tetrahedral-octahedral vertex star (the paper's proof, through the
triangulation of space by the tetrahedra), and parts (d) (Vacuus fins) and (e) (Voronoi corners).

## Proof account

The proofs are in the library `DictoHeptahedra` (namespace `DictoHeptahedraProof`): `Halves` (Proposition 3), `Corollary`
(the cut tetrahedron is the first half; cover by floors of the coordinates; strict parts of two tiles meet only if the tiles
are equal, by uniqueness of coordinates), `Tiling` (interior points satisfy the strict inequalities: from an interior point
one can step a little along each edge and along the diagonal and stay in the tile), `Shells` (cone and cover), `Glue` (permuted cone coordinates; walls and separated cones; the global network, the three
bond partners `nbr`, counts), `ZPhi` (exact `ℤ[φ]` arithmetic with a proved sign test), `BuildData`, `Builds` (the two builds
and their certificates), `GPGraphs`, `IsoDefs`, `IsoData`, `Iso` (Goldberg graphs and isomorphism certificates), `Skins` (Theorem 8: contacts of positive area as three points
not on a line; two coordinates fixed, or one coordinate and the coordinate sum fixed, leave only a line; two different cells
meet only where every differing coordinate is one fixed number; the cone wall by uniqueness of coordinates). The large kernel certificates (the dodecahedron build's closed fan, the isomorphisms of skins 1 to 3, the
chamfer and leapfrog tables of C540 and C960) are split into blocks, each its own declaration evaluated by `decide +kernel`
and combined by `all_range_of_blocks` and `list_eq_of_blocks`, so that each stays near 1 GB in the independent checkers.
`Solution.lean` transfers each theorem by definitional unfolding.

## Why it is of interest

* **A solid build whose skins have the networks of carbon cages.** Goldberg polyhedra and the class-(h, k) geodesic
  triangulations are the standard models of fullerene cages and of icosahedral virus capsids (Goldberg 1937; Caspar and Klug
  1962; Coxeter 1971). Here they appear as the contact networks of a space-filling build: the build is solid inside its last
  skin (the cone part of Theorem 7, `window_cover`), every member of a skin is the heptahedron cut from its cone's tetrahedron (a piece)
  or its point reflection (a window piece), and the pentagon contacts between the pieces of a skin form the cage's graph, one piece for each atom and one contact for each bond.
* **Every depth at once.** The network statement is proved for every `d` by a local-to-global argument (a contact lemma in a
  unit cell, one cone, the walls between cones, and a cone-adjacency hypothesis `ClosedFan` checked from exact coordinates in
  `ℤ[φ]` for the icosahedron and dodecahedron builds), not by enumeration; the counts `20 (d + 1)²`, `60 (d + 1)²` and three
  bonds per piece follow. The identifications with the named cages for `d ≤ 3` are kernel-checked graph isomorphisms against
  cage graphs built independently from coordinates, chamfers and leapfrogs.
* **Audience.** Space-filling polyhedra and tilings (Goldberg; Conway and Torquato; Gabbrielli, Jiao and Torquato), the
  combinatorics of Goldberg polyhedra and of the Goldberg–Coxeter construction (Dutour Sikirić and Deza 2004), and
  mathematical chemistry of fullerenes and carbon onions: the running totals 60, 300, 840, 1800 of the filled dodecahedron
  build at depths 0 to 3 equal the numbers of atoms in the first one to four shells of the icosahedral carbon onion C60, C240,
  C540, … (OEIS A063497).

## Literature and sources checked

As listed in the paper: Goldberg 1978 (Section 4, types 7-XVI and 7-XVII, read) and 1977 (Section 4); Conway and Torquato 2006;
Gabbrielli, Jiao and Torquato 2012; OEIS A063497 (read 3 December 2026); Goldberg 1937, Caspar and Klug 1962 and Coxeter 1971
are cited from secondary reports, not read; Dutour Sikirić and Deza 2004 for chamfer and leapfrog as Goldberg–Coxeter
operations. A web search (3 December 2026) for heptahedra or tetrahedra cut from the centre of geodesic polyhedra and fullerenes
found none. As far as these sources show, the use of these pieces to build the cages' networks skin by skin, one piece per
atom, is new; the pieces as a type and the cages are not. We know of no earlier formalisation of these statements.

## Files

- `Challenge.lean`: the statement surface (definitions and statements, every proof `sorry`), 63 compared theorems; read this
  first.
- `Solution.lean`: the same definitions and statements with proofs, each transferred from the library by definitional
  unfolding.
- `DictoHeptahedra/`: the proof library (see the proof account).
- `comparator.json`: the 63 compared theorems and the permitted axioms.
- `formalization.yaml`: metadata (v0.4).

## Build and check

```text
lake exe cache get
lake build
python3 scripts/check-lean-sources.py
./scripts/verify-comparator.sh
```

Toolchain `leanprover/lean4:v4.35.0-rc2`, Mathlib `v4.35.0-rc2`. `scripts/verify-comparator.sh` runs the toolchain's
`lake comparator` with Lean's kernel and the independent kernels NanoDa and con-ron. Axioms: `propext`, `Classical.choice`,
`Quot.sound` only; no `sorry` outside `Challenge.lean`, no `native_decide`; the certificates (closed fans, cage graphs,
isomorphisms) are kernel evaluations (`decide +kernel`).

Controls. Changed library statements fail to compile: cutting at 3/5 instead of a third, and the window bound `d + 2` instead
of `d + 1`; for Theorem 8, the window piece at `n + e_k` instead of `n - e_k` in the pentagon lemma, the sections taken at
`∑ xᵢ = d + 2` instead of `d + 1`, and the neighbour's third step allowed in the wall plane (`γ ≥ 0` instead of `γ > 0`); for
the whole build, the icosahedron data with one corner direction reversed fails the certificate check, a C240 certificate
composed with a transposition fails the isomorphism check, and the global statement with every contact of positive area in
place of the pentagon contacts does not follow (window pieces of neighbouring cones meet along small triangles). Changed
For Proposition 10, these fail to compile: the star cover claimed out to `3` (the corners reach only `2` along the axes), the
disjointness claimed for the closed cones, a corner cut at a half taken for the one-third homothety, and the wall count with
one corner removed (the kernel evaluates it to false).
Challenge statements (`n + e_k` in `pent_contact_iff`, `(d + 2)²` in `ico_pieces`, skin 2 for C960, `9 *` for `27 *` in
`volume_cornerAt`, one corner per wall in `fcc_star_walls`) are rejected by the comparator.

Submission, when the author decides: <https://submit.palomar-registry.org/>.

## Authorship

DICTO: the question of the heptahedron, the construction (centre tetrahedra, three corners cut, pits covered by the solid's
own pieces), the name DICTO Heptahedra, the shells, and the correspondence of the skins with Goldberg cages (Theorem 8).
Proofs, computations, the Lean statements and proofs, and drafting were done with Claude (Anthropic); see
`formalization.yaml`, section `automation`. The paper had an adversarial AI review and has not had human peer review; no
independent human line-by-line audit of the Lean code has been made.

## Licence

Apache-2.0 (`LICENSE`). The paper is CC BY-SA 4.0.
