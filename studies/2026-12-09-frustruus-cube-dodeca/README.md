# Frustruus (cube, dodecahedron): Euclid's roofs, the five cubes, the tension map (DICTO 9 Dec 2026)

With Claude (Anthropic). DICTO's questions (9 Dec 2026): "I also wondered if there were Frustruus in the construction between all
different symmetries in dodecahedron, perhaps cancelling each other out"; "the tension between cubic and icosahedral"; and "I wonder
whether the Frustruus between icosahedral and cuboid actually spawns the dodecahedron".

## The definition used (DICTO's, quoted before any choice)

From the settled term (7 Dec 2026): "**Frustruus (P, Q)** = the whole space between an inner solid P of one order and an outer solid Q of
the other ... **Frustruus-Room** = each part cut by the invisible Vacuus planes ... 'Sector' stays reserved for the smallest symmetry
pieces." "**Cellular-Frustruus** = bounded space between nested solids of incommensurable orders ... Commensurate meetings ... are NOT a
Frustruus." Paper #132 §3 makes the room exact: "A Frustruus-Room is a part of the Frustruus cut by the mirror planes both solids keep;
the parts we count first are the connected parts of the open Frustruus."

Used here, exactly as in #132: **parts** = connected parts of the open region (cells joined through common faces of positive area);
**rooms** = parts cut by the mirror planes of the group both solids keep; **sectors** = fundamental pieces of that group.
**Incommensurable** is tested by groups: the group both keep is a proper subgroup of each solid's group (cube in dodecahedron: Oh ∩ Ih =
Th, index 2 in Oh and 5 in Ih). The commensurate control (cube in rhombic dodecahedron: both Oh, indices 1 and 1) is excluded.

Frame: Euclid's roofed cube of studies/2026-12-09-roof-paths (cube corners (±1, ±1, ±1), roof points the cyclic permutations of
(0, ±(1 + h), ±(1 − h²)); h = 1/φ gives the regular dodecahedron, corners (0, ±φ, ±1/φ) cyclic, edge 2/φ, volume 10 + 2√5).

## Method

Exact arithmetic in ℚ(√5) (`qs.py`: numbers a + b√5 with rational a, b; signs decided exactly). The 120 symmetries of the dodecahedron
are built from one corner frame and checked on all 20 corners. A region is computed as exact convex cells: the dodecahedron cut by every
face plane of the inscribed solids and by the 15 mirror planes (the full arrangement: 1200 cells for the cubes, 1320 for the
tetrahedra). Each cell has one cover depth k (how many inscribed solids contain it), read at its corner average. Volumes are exact sums.
Parts and rooms are counted by joining cells through common faces. The symmetry of a layer is tested on every cell: the arrangement is
Ih-invariant (checked), each element of Ih is applied to every cell's corner average, and the image cell is found (located in floats,
then confirmed exactly by equality of corner averages). A part's stabiliser = the elements sending all its cells into the same part.

## 1. Frustruus (cube, dodecahedron) = Euclid's six roofs (`roofs.py`)

| | exact | count |
|---|---|---|
| Frustruus volume | (10 + 2√5) − 8 = **2 + 2√5** ≈ 6.472 | |
| parts | the six roofs, **(1 + √5)/3** each (also by the wedge formula b·h·(2a + c)/6 = 2 × (1/φ) × (4 + 2/φ)/6) | 6 |
| rooms (cut by the 3 shared mirrors, the coordinate planes) | quarter-roofs, **(1 + √5)/12** each | 24 |
| sectors (group both keep: Th, order 24) | one room = one sector (Th sends one room onto all 24) | 24 |

Along the roof slider the six roofs have volume **4h(3 − h²)**: 2 + 2√5 at h = 1/φ, 8 at h = 1 (rhombic dodecahedron 16 minus cube 8).

## 2. Does the Frustruus spawn the dodecahedron? (`roofs.py`, `spawn.py`)

1. **Roof family, exact.** Cube + six roofs keeps Th for every h (the construction uses only cyclic permutations and sign changes).
   The full symmetry group is Oh at h = 0 (the cube) and h = 1 (the rhombic dodecahedron); **Ih only at h = 1/φ**; Th at every other h
   in (0, 1). Proof: the finite groups containing Th are Th, Oh and Ih. An element of Oh outside Th swaps two axes and so turns
   (0, a, b) into (0, b, a)-type points; the roofs stay a set only if 1 + h = 1 − h² (no h in (0, 1)), or b = 0 (h = 1). An element of
   order 5 would put the 12 faces in one orbit with a five-fold stabiliser, so the pentagons would be regular: ridge² 4(1 − h²)² = slant²
   1 + h² + h⁴, i.e. h⁴ − 3h² + 1 = 0, **h = 1/φ**. Checked exactly by counting symmetries at h = 0, 1/4, 1/2, 1/φ, 3/4, 9/10, 1
   (48/24, 24/24, 24/24, 24/120, 24/24, 24/24, 48/24 in Oh/Ih). At h = 1/φ the 6 ridges and 24 slants become the 30 equal edges (each
   pentagon = one roof's trapezoid + the gable of the next roof), the 12 cube edges become 12 of the 60 equal pentagon diagonals (the
   Ih-images of the cube edges are exactly the 60 diagonals), and Euclid's six roofs go over to six congruent roofs over each of the
   five cubes (30 roofs, one kind: the 5 cosets of Th in Ih).
2. **The five cubes bound the icosahedral solids on both sides.** Hull of the five cubes = the dodecahedron (each corner lies on exactly
   two of the cubes, 40 = 2 × 20); their common core = the **rhombic triacontahedron** (30 rhombi, 32 corners, edge² 5 − 2√5, squared
   diagonal ratio φ², volume **20√5 − 40**), exact (`depth.py`). Known: E. Hess (1876) for the compound; hull "a regular dodecahedron"
   and stellation core "rhombic triacontahedron" (Wikipedia, "Compound of five cubes", read 9 Dec 2026, citing Coxeter, Cromwell,
   Cundy and Rollett, Skilling). New here only the exact volume check in this frame.
3. **Pacioli, the companion.** Three rectangles (0, ±1, ±t) in the cube's three mirror planes span an icosahedron with all 30 edges
   equal only at t² − t − 1 = 0, **t = φ** (golden rectangles; L. Pacioli, *De divina proportione*, 1509, cited not opened). The
   symmetry is Th at t = 1/2, 1, 2 and Ih (120, the same group as Euclid's dodecahedron) at t = φ; this icosahedron lies on the
   dodecahedron's 12 face axes (the dual pair). The golden ratio is the condition both times: roofs at height 1/φ, rectangles of ratio φ.
4. **Uniqueness (proved, with its scope).** Let K be a convex body with cube ⊆ K ⊆ S, where S is the cube together with the six prisms
   over its faces (points with at most one |x_i| > 1): the added pieces may have any shape as long as each stays over its own face. If K
   keeps an icosahedral group containing Th, then **K is one of the two regular dodecahedra of Euclid's construction** (ridges one way or
   the other; they are mirror images in x = y and Th lies in exactly these two icosahedral groups). Proof: (a) K is convex and keeps Ih,
   so it contains the five cubes and their hull, the dodecahedron D. (b) Each point (s, 1, 1), |s| < 1, of a cube edge is on the boundary
   of K, since any ball around it contains points with two coordinates > 1; by symmetry all 60 pentagon diagonals lie on the boundary.
   (c) Two diagonals of one pentagon cross inside both (checked exactly for all 12); a supporting plane at the crossing contains both,
   so it is the pentagon's plane, and K lies inside all 12 face planes: K ⊆ D. Hence K = D. Control: φ × D keeps Ih and contains the
   cube but leaves S (the hypothesis is needed). Both dodecahedra lie in S (checked). Not covered: bodies that are not convex, or pieces
   that reach over the cube's edges; and solids with only Oh (h = 0, 1) or a smaller group.

So, in exact terms: within the cube-plus-face-pieces family, the only icosahedral completion of the Frustruus is the dodecahedron, at
the golden height, and the five cubic frames then hold the icosahedral solids between them (hull dodecahedron, core triacontahedron).

## 3. The five cubes: five Frustrua at once (`depth.py cubes`)

A point at depth k lies in 5 − k of the five Frustrua (cube_i, dodecahedron). Every layer keeps the **full group Ih**, although each
cube keeps only Th. Proof: each element of Ih permutes the five cubes, so it keeps the number of cubes containing a point; checked
exactly on all 1200 cells. **The compound of five cubes keeps Ih = the dodecahedron's group, so (compound, dodecahedron) is a
commensurate meeting: by DICTO's definition it is NOT a Frustruus.** The tension of each single pair (indices 2 and 5) cancels exactly in
the five together: DICTO's "cancelling" holds, in this precise sense. The pieces cut by the 15 mirrors are given as for the Ih pairs of #132.

| k | region | volume (exact) | ≈ | parts | part kinds (count × volume [stabiliser in Ih]) | pieces cut by the 15 mirrors | layer symmetry |
|---|---|---|---|---|---|---|---|
| 0 | in no cube (leftover in the hull) | 490 − 218√5 | 2.537181 | 102 | 30 × (5√5 − 11)/3 [C2v]; 60 × (47 − 21√5)/6 [Cs]; 12 × (65 − 29√5)/6 [C5v] | 360 | Ih |
| 1 | in one cube | 600√5 − 1340 | 1.640786 | 180 | 120 × (13√5 − 29)/6 [C1]; 60 × (17√5 − 38)/3 [Cs] | 240 | Ih |
| 2 | in two | 1300 − 580√5 | 3.080573 | 80 | 60 × (47/3 − 7√5) [Cs]; 20 × (18 − 8√5) [C3v] | 240 | Ih |
| 3 | in three | 260√5 − 580 | 1.377674 | 60 | 60 × (13√5 − 29)/3 [Cs] | 120 | Ih |
| 4 | in four | 180 − 80√5 | 1.114562 | 30 | 30 × (6 − 8√5/3) [C2v] | 120 | Ih |
| 5 | in all five: rhombic triacontahedron | 20√5 − 40 | 4.721360 | 1 | 1 [Ih] | 120 | Ih |

Union of the five cubes (k ≥ 1): **220√5 − 480** ≈ 11.934955; leftover inside the hull (k = 0): 490 − 218√5 ≈ 2.537181.
Controls: the layers sum to 10 + 2√5; Σ k × vol(layer k) = 5 × 8 = 40. Parts are joined through faces; parts that touch only along
edges or at corners are counted apart.

## 4. The ten tetrahedra (`depth.py tets5`, `depth.py tets10`)

Each inscribed tetrahedron keeps T (12) in Ih; the ten fall into two chiral sets of five (orbits of the rotations). Their 40 faces lie in
only **20 planes, the 20 truncated-triangle planes of the roof-paths study** (faces −v·x ≤ 1, distance √3/3, normal on a three-fold
axis), and the common core is the **regular icosahedron of edge 2/φ² (volume 70/3 − 10√5), the heart found there**. Known: compound of
five tetrahedra, chiral, symmetry I, stellation core icosahedron; compound of ten tetrahedra, Ih (Wikipedia, "Compound of five
tetrahedra", "Compound of ten tetrahedra", read 9 Dec 2026, citing Wenninger, Coxeter, Coxeter et al.; Hess 1876).

One chiral set of five (compound keeps I, which has no mirror: rooms = parts):

| k | volume | ≈ | parts = rooms | part kinds | layer symmetry |
|---|---|---|---|---|---|
| 0 | 62√5 − 130 | 8.636215 | 1 | 1 [I] | **I** (chiral) |
| 1 | 280 − 124√5 | 2.727571 | 20 | 20 × (14 − 31√5/5) [C3] | **I** (chiral) |
| 2 | 72√5 − 160 | 0.996894 | 60 | 60 × (6√5/5 − 8/3) [Cs] | Ih |
| 3 | 50 − 22√5 | 0.806504 | 30 | 30 × (5/3 − 11√5/15) [C2v] | Ih |
| 4 | 24√5 − 160/3 | 0.332298 | 20 | 20 × (6√5/5 − 8/3) [C3v] | Ih |
| 5 | 70/3 − 10√5 (icosahedron) | 0.972654 | 1 | 1 [Ih] | Ih |

All ten (compound keeps Ih: commensurate, every layer Ih):

| k | volume | ≈ | parts | part kinds | pieces cut by the 15 mirrors |
|---|---|---|---|---|---|
| 0 | 26√5 − 50 | 8.137767 | 1 | 1 [Ih] | 120 |
| 1 | 72√5 − 160 | 0.996894 | 120 | 120 × (3√5/5 − 4/3) [C1] | 120 |
| 2 | 360 − 160√5 | 2.229124 | 80 | 60 × (13/3 − 29√5/15) [Cs]; 20 × (5 − 11√5/5) [C3v] | 240 |
| 4 | 72√5 − 160 | 0.996894 | 60 | as k = 2 of one set | 120 |
| 6 | 50 − 22√5 | 0.806504 | 30 | as k = 3 of one set | 120 |
| 8 | 24√5 − 160/3 | 0.332298 | 20 | as k = 4 of one set | 120 |
| 10 | 70/3 − 10√5 | 0.972654 | 1 | icosahedron | 120 |

Depths 3, 5, 7, 9 are empty; the layers k = 4, 6, 8, 10 of the ten match the layers 2, 3, 4, 5 of one set exactly in volume and part
kinds (consistent with both sets having the same depth there; not checked cell by cell). Unions: one set 140 − 60√5 ≈ 5.835921, all ten 60 − 24√5 ≈ 6.334369. **Cancellation for the tetrahedra:** one
chiral set cancels the tension only partly: the inner four layers are Ih, the outer two keep the handedness (I only); the two sets
together cancel it completely. Each single (tetrahedron, dodecahedron) pair is a Frustruus (Td ∩ Ih = T, indices 2 and 10), volume
22/3 + 2√5. Controls as for the cubes (sum = 10 + 2√5; Σ k × vol = 5 × 8/3 and 10 × 8/3).

## 5. The tension map (`tension.py`)

Symmetry elements of the dodecahedron (Ih, 120) against Euclid's cube (Oh, 48); shared = Th (24).

| element / axis / plane | dodecahedron | shared with the cube | icosahedral-only | cubic-only |
|---|---|---|---|---|
| 5-fold axes (24 C5 rotations, 24 S10) | 6 | 0 | 6 | — |
| 3-fold axes (20 C3, 20 S6) | 10 | 4 (the cube diagonals; 8 C3 + 8 S6) | 6 | — |
| 2-fold axes (15 C2) | 15 | 3 (the cube's 4-fold axes, only 2-fold here) | 12 | the cube's 6 edge-midpoint 2-fold axes |
| mirror planes | 15 | 3 (coordinate planes) | 12 | the cube's 6 diagonal mirrors |
| inversion | 1 | 1 | — | — |

Plane families (sections exact; area ratio = dodecahedron section / cube section in the same plane):

| family | planes | shared | dodecahedron section | cube section (shared planes) | area ratio | icosahedral-only |
|---|---|---|---|---|---|---|
| truncated triangles (⟂ 3-fold, at √3/3) | 20 | 8 (⟂ cube diagonals) | truncated triangle, sides 2 and 2/φ | the triangle of 3 cube corners, side 2√2 | (1 + 3√5)/4 | 12 (cube section a quadrilateral, sides² 4 and 18 − 6√5; ratio 1 + √5/4) |
| regular central hexagons (⟂ 3-fold) | 10 | 4 | regular hexagon, side φ | the cube's central regular hexagon, side √2 | φ²/2 = (3 + √5)/4 | 6 (cube section a quadrilateral, sides² 4 and 18 − 6√5; ratio 3/4 + 3√5/8) |
| mirror hexagons | 15 | 3 | hexagon, sides² (5 + √5)/2 and 6 − 2√5 | the 2 × 2 square | (5 + √5)/4 | 12 |
| diagonal hexagons (two opposite pentagon diagonals) | 30 | 6 | hexagon, sides² 4 and (7 − √5)/2 | the cube's diagonal rectangle 2 × 2√2 | (3 + √5)/4 | 24 |
| cube face planes | 6 | 6 | the cube face itself | the face | 1 | — |
| central planes ⟂ 5-fold axes | 6 | 0 | regular decagon, side 1 | — | — | 6 |

The 30 diagonal-hexagon planes are exactly the diagonal mirror planes of the five cubes (6 each); none is a mirror of the dodecahedron:
the 6 of Euclid's cube are planes of the cube's own symmetry that the dodecahedron does not keep. In the 4 shared central planes both
sections are regular hexagons, the dodecahedron's of side φ and the cube's of side √2 (area ratio φ²/2). No plane ⟂ a five-fold axis holds six corners (layers 5, 5, 5, 5), so a "five-fold hexagon" does not
occur as a corner section; the five-fold elements are the purely icosahedral part (48 of 120 elements).

## Renders

Card `renders/cards/frustruus-cube-dodeca.png` (copy in the reading folder as RENDER-frustruus-cube-dodeca-0912.png): the six roofs
pulled out along their axes, rooms in two alternating tones; the roof slider at h = 1/4, 1/φ, 1; the tension map (shared planes and
three-fold axes orange, icosahedral-only planes and five-fold axes grey-blue); the six depth layers of the five cubes, parts pulled
apart from the centre. Violet = dodecahedron, green = cube (their app colours); all other colours are labels.

Parallel version (DICTO 9 Dec 2026, "fix them now as parallel version"; the card above unchanged): `renders/cards/frustruus-cube-dodeca-v2.png`
(reading folder: RENDER-frustruus-cube-dodeca-v2-0912.png), from `figs_v2.py` + `shots.sh frustruus-v2` + `compose_v2.py` (logs
`figs-v2.log`, `compose-v2.log`, `figs-v2.json`). Kept as they were: the roofs/rooms panel and the layers k = 2 … 5. Changed: (1) the
roof slider is a full-width row at h = 0, 1/4, 1/φ, 4/5, 1, one common scale, each roof cut into its 4 rooms, cube edges green, labelled
Oh / Th / Ih / Th / Oh ("icosahedral only at h = 1/φ"); control: 24 rooms with total volume 4h(3 − h²) at each h > 0. (2) The tension map
is two views: shared with the cube (4 three-fold axes = cube diagonals, 3 coordinate mirrors, the cube) and icosahedral only (6 five-fold
axes, 12 other mirrors); control: each five-fold axis passes exactly through 2 pentagon centres (12 in all), checked by exact cross
products in ℚ(√5). (3) Layers k = 0 and k = 1: one part of each kind (30 C2v + 60 Cs + 12 C5v; 120 C1 + 60 Cs), each turned rigidly
to an oblique view of its principal axes from the inner side, one scale per row, with the whole layer (coloured by kind) beside it;
control: the parts of each volume in logs/depth-cubes.json are found in exactly the stated counts.

## Controls

- Commensurate pair: cube in rhombic dodecahedron (both Oh) is excluded by the group test (indices 1, 1), cube in dodecahedron passes (2, 5).
- Volumes: layers sum to 10 + 2√5 and Σ k × vol(layer k) = n × vol(solid) in all three modes; roofs by cells = by the wedge formula.
- Rooms × sectors: the 24 rooms of the six roofs are the 24 images of one room under Th.
- Uniqueness: φ × dodecahedron keeps Ih and contains the cube but leaves S.

## Prior art (sources checked)

Opened: Wikipedia "Compound of five cubes", "Compound of five tetrahedra", "Compound of ten tetrahedra" (read 9 Dec 2026); paper #132;
study 2026-12-09-roof-paths. Cited, not opened: E. Hess (1876); H. S. M. Coxeter, *Regular Polytopes* (1973); P. R. Cromwell, *Polyhedra*
(1997), p. 360; H. Cundy and A. Rollett, *Mathematical Models* (1989), "Five cubes in a dodecahedron"; J. Skilling (1976); M. Wenninger,
*Polyhedron Models* (1974); Coxeter, Du Val, Flather, Petrie, *The Fifty-Nine Icosahedra*; L. Pacioli, *De divina proportione* (1509).
Known as geometry: the compounds, their hulls and cores, the roof slider's special values, Pacioli's rectangles. What is DICTO's: reading
the space between the cube and the dodecahedron as a Frustruus and asking whether the five cancel and whether it spawns the dodecahedron.
New here (not found in the sources checked): the exact depth layers with parts and stabilisers, the chirality surviving only in the outer
two layers of one set of five tetrahedra, the tension map with exact section ratios, and the uniqueness statement in the form above.

## Routes (to ask, not decided)

Concordance destination: #132's next version (a section "Frustrua inside one solid": the five cubes as commensurate cancellation) or a
new paper. Crosscheck for #132: its Table 2 lists 2 + 2√5 for the Dogstar pair ("core D−3 ⊂ Dogstar ⊂ its cube"), the same number as
the six roofs here; whether the two regions coincide or match only in volume is not checked.

## Open points

- "Five-fold hexagons": no hexagon section ⟂ a five-fold axis exists (sections there are pentagons and decagons); which planes DICTO
  meant is to be asked.
- Uniqueness beyond the stated scope (pieces over the cube's edges, non-convex completions) is open; the blocker is that step (b) needs
  the cube edges on the boundary.
- The Dehn invariants of the layer parts (as in #132 Theorem 5) are not computed.

## Run order (each script ends with FINAL ok and its controls)

`roofs.py` · `spawn.py` · `depth.py cubes` · `depth.py tets5` · `depth.py tets10` · `tension.py` · `figs.py` ·
`PLAYWRIGHT_DIR=… ./shots.sh frustruus` · `compose.py`. Library: `qs.py`. All exact runs take under 20 s each.
