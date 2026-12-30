# Lean note: DICTO Heptahedra grown from a corner

Lean 4 (v4.35.0-rc2) with Mathlib (v4.35.0-rc2). No `sorry`, no new axioms: `#print axioms` for all 65 theorems and lemmas
(`Axioms.lean`, output `axioms.log`) shows only `propext`, `Classical.choice`, `Quot.sound` (`cone_table`: `propext` only).
Negative controls: `controls.sh` (output `controls.log`), 12 changed statements, all rejected; an unchanged copy accepted.
Build: `lake build` (each module builds in under 15 s).

## Vendored from #126 (credit)

`DictoHeptahedra/Halves.lean`, `Corollary.lean`, `Shells.lean`: verbatim copies of DICTO's #126 Lean
(study `2026-11-30-heptahedron-spacefiller`, commit 48e84416), unchanged. They state the one-cone lemmas for any tetrahedron
cone (kept corner `o`, steps `a, b, c` in any real vector space).

## New modules (`CornerVariants/`)

| module | content |
|---|---|
| `Coning` | Step 3 in general: coning a convex polytope (face planes) from any of its points over a triangulation of the faces not containing it |
| `Fan` | #126's face split (centre to the edges) is a triangulation of the face, from the edges |
| `Growth` | Theorem 1(a), (b) assembled over all cones; Step 4 on the closed region |
| `Corollary2` | Corollary 2 with all conclusions, Theorem 1 included |
| `Counts` | Theorem 1(c), the counts, the cone numbers and the tables |
| `Shared` | kinds: affine maps carry pieces onto pieces; Proposition 6 |
| `TetraCorner` | Corollary 2 applied in full to the tetrahedron's corner variant |

## Paper claim → Lean name

"Disjoint interiors" is read in coordinates, as in #126's Lean: a cone's interior is the set of points with all cone
coordinates positive (`scone`), a piece's open part the points with all its coordinates strict (`pieceOpen`, #126's
`open1`, `open2`). For a tetrahedron with independent edges spanning space these are the topological interiors (by hand, not in
Lean).

### Theorem 1 (growth from any common apex): formalised

| claim | Lean | status |
|---|---|---|
| Step 1: pieces stay in their cone | `DictoHeptahedra.half1_shift_cone`, `half2_shift_cone` (#126) | formalised (#126) |
| Step 2: no overlap inside one cone | `DictoHeptahedra.disjoint11`, `disjoint12`, `disjoint22` (#126) | formalised (#126) |
| Step 3: pieces of different cones have no common interior point | `piece_open_scone` (open part of a piece inside the cone's interior) with the hypothesis of disjoint cones | formalised |
| (a) no two pieces of the build overlap | `growth_disjoint` (any two different pieces, any shells) | formalised |
| pieces are different solids | `pieceOpen_nonempty` with `growth_disjoint` | formalised |
| Step 4, open region Σsᵢ < d + 1 | `DictoHeptahedra.window_cover` (#126) | formalised (#126) |
| Step 4, closed region Σsᵢ ≤ d + 1 (the corner case Σnᵢ = d + 1) | `window_cover_closed`, `corner_case` | formalised |
| (b) the build of depth d contains A + (2(d + 1)/3)(T − A), and the scaled solid | `growth_cover` (any μ with 0 ≤ μ ≤ 2(d + 1)/3); with a dissection: `corollary2`, last part | formalised |
| (c) / Step 5 | see Counts | formalised |

### Step 3 in general, and Corollary 2: formalised

The general lemma, in any real vector space and any dimension: a polytope `P = {x | ℓ f x ≤ h f}` (finitely many faces),
bounded (`hbdd`: no ray from the apex stays in `P`), any point `A` of `P`, and on each face not containing `A` simplices on the
face covering it (`hcov`).

| claim | Lean | status |
|---|---|---|
| the cones from A cover P | `coning_cover` (gauge argument), `coning_eq_union` (P is the union of the tetrahedra) | formalised |
| the tetrahedra lie in P | `tet_subset_poly` | formalised |
| their cones have pairwise disjoint interiors | `coning_disjoint` (needs: relative interiors of the triangles of one face disjoint, `hrel`; no triangle of a face lies in another face not containing A, `hnot`) | formalised |
| `hnot` from facets | `not_on_two_faces` (from: the tetrahedron spans space, `hspan`; each face a facet, `hfacet`) | formalised |
| none is flat ("flat ones left out": none arise, since A is off every face plane that does not contain it) | `cone_indep` | formalised |
| Corollary 2 as stated, with Theorem 1 | `corollary2`: dissection (union, disjoint cone interiors), independence of every cone, Theorem 1(a) and (b) for the pieces | formalised |
| #126's face split is a triangulation of the face | `fan_cover`, `fan_disjoint` (the coning lemma inside the face: `faceL`, `faceH`), from: the centre on no other face plane; every point of P on the face and on another face lies on an edge segment; each edge on no third face; one edge per neighbouring face | formalised |
| the face planes, corners and edges of D, I, C, O (and T) in exact coordinates, so that the hypotheses of `corollary2` and `fan_*` hold for the 15 sets of Sections 3 and 4 | `tetra_corner` for the tetrahedron's corner variant (every hypothesis checked from its four face planes); the other 14 sets: not in Lean | T corner: formalised. Others: by computation, `exact_screens.py` (faces found by a floating-point hull, then verified exactly in Q(√5)) and `whole_shells.py` check 3 (ii) (the cones pairwise separated by planes, exactly) |

### Counts (Theorem 1(c), Sections 3, 4): formalised

Pieces are indexed by `Piece (Fin N)` (cone, moved or turned, lattice vector); by `growth_disjoint` and `pieceOpen_nonempty`
different indices are different solids.

| claim | Lean | status |
|---|---|---|
| (d + 1)(d + 2)/2 moved pieces per cone in whole shell d | `card_layer`, `mem_layer` | formalised |
| d(d + 1)/2 turned pieces per cone | `card_tlayer` | formalised |
| whole shell d holds (d + 1)²N pieces | `card_shellSet`, `mem_shellSet` | formalised |
| the filled build N(d + 1)(d + 2)(2d + 3)/6 | `card_buildSet`, `mem_buildSet` | formalised |
| 30N at depth 3; 5N for body and whole shell 1; N in the body | `card_build3`, `card_build1`, `card_body` | formalised |
| cones N = (F − a)·t: 45, 15, 12, 1, 4 (corner); 50, 18, 16, 2, 6 (edge); 55, 19, 20, 3, 7 (face); 60, 20, 24, 4, 8 (centre) | `cone_table` | arithmetic formalised; the face numbers F, the faces a at the apex and the triangles t per face are the standard ones, entered as numbers (by hand) |
| table rows: whole shells 0–3 of the corner variants; filled builds of depth 3 for corner, edge, face apexes | `shell_table`, `build3_table` | formalised |

### Sections 3–5

| claim | Lean | status |
|---|---|---|
| Proposition 3, proof: tetrahedra congruent apex to apex give pieces of one kind | `cutTet_map` (an affine map carries the piece onto the piece), `cutTet_swap12`, `cutTet_swap23` (order of the outer corners) | formalised |
| Proposition 3, proof: the piece fixes its tetrahedron and its apex | — | by hand (#126, proof of Corollary 2) |
| Proposition 3: 9, 3, 2, 1, 1 kinds (15, 3, 4, 1, 1 apart) | — | by computation, `kinds_exact.py` (study 2026-12-21-heptahedra-any-apex; results `kinds_exact_corner.json`, control `kinds_exact_centre.json`) |
| Section 4 kinds table (edge midpoint, face centre) | — | by computation, `kinds_exact.py` (`kinds_exact_edge.json`, `kinds_exact_face.json`) |
| Proposition 5 (only the centre gives one kind for every solid) | — | by computation, `kinds_exact.py` (the tables); the symmetry argument for the centre by hand |
| Check 4 (exact to whole shell 3) | — | by computation, `whole_shells.py` check 3 |
| Proposition 6: the octahedron's cone from a face centre over the opposite face and the tetrahedron's corner cone are congruent regular tetrahedra, apex to apex; the two pieces are congruent | `prop6` (a distance-keeping affine map `g` takes the cone onto the cone, apex to apex, and the piece onto the piece), `g_isometry`, `octa_cone_regular`, `tetra_regular`, `octa_face_centre` | formalised in the coordinates of the proof (octahedron ±eᵢ; tetrahedron (1, 1, 1), e₁, e₂, e₃; both edge √2); "any two regular tetrahedra of one edge are congruent" for other coordinates: by hand |
| search for other shared pieces (142 / 223 shapes, one shared) | — | by computation, `exact_screens.py` (`exact_screens.json`) |
| the body is 8/9 of the solid | — | #126, Proposition 10(a); not formalised here |

## Controls (`controls.sh`)

p00 an unchanged copy of Counts: accepted. Rejected, as they must be: c01 30N → 31N at depth 3; c02 (d + 1)² → (d + 2)² per
shell; c03 (d + 1)(d + 2)/2 → (d + 1)²/2 per cone; c04 the closed window cover one layer further (Σ ≤ d + 2); c05 the scale
2(d + 2)/3; c06 Theorem 1(a) without the disjoint cones; c07 the gauge on a face with the wrong sign; c08 Corollary 2 without the
facet hypothesis; c09 a tetrahedron edge squared 3; c10 the map taking the octahedron's adjacent corner; c11 the tetrahedron's
apex moved outside the solid; c12 the fan without the edge hypothesis.

With Claude (Anthropic).
