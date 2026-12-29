# Close packing of equal spheres on the surfaces of polyhedra, with the heptahedra skins as one family (29 Dec 2026)

Known: a triangulated polyhedron surface carries 10k² + 2 (icosahedron, Mackay 1962), 4k² + 2, 2k² + 2, ... points; all the counts
below are in the OEIS as "number of points on surface of ..." (Coxeter's polyhedral numbers). New here: the cut corners of every
skin of the heptahedra build of a deltahedron are a close packing of equal spheres on that skin, proved for all eight convex
deltahedra and every skin; the cube's skin is the face-centred cubic cube surface (square packing), the dodecahedron's is no
packing; the corner rule in two exact forms; and the 20-yantra layout is skin 0 of the icosahedron build.

PURPOSE: tie three of DICTO's loose ends into one study (tie 3, approved by DICTO 29 Dec 2026): his new study of 9 Nov 2026,
"close packing on the surfaces of polyhedra, any shape or shapes: corners decide (deficit multiple of 60 deg => perfect; else
5/7 defects; Caspar-Klug, Goldberg-Coxeter, Thurston); then several shapes matching"; the crystal-parallels finding of 29 Dec
(studies/2026-12-29-heptahedra-pyramids: skin n of the icosahedron build stands on Mackay shell n + 1); and the parked
"20-yantra layout, then diamond yantras (two Cleo-Icos)" (studies/2026-11-09-yantra-goldberg). The ideas are DICTO's; definitions,
proofs and checks with Claude (Anthropic). The 9 Nov idea had no study folder before this one (only its line in the follow-up list).
Nothing here is proposed or submitted anywhere.

Construction used, unchanged: #126 The DICTO Heptahedra (Theorems 7 and 8). A solid is cut from its centre O into cones
(O, X1, X2, X3): one per face for a solid with triangular faces, (centre, face centre, two ends of an edge) for the cube (24 cones)
and the dodecahedron (60). Skin n = whole shell n: the moved pieces at cells n1 + n2 + n3 = n and the turned window pieces at
m1 + m2 + m3 = n − 1. k = n + 1 throughout. "Corner" = vertex of the solid; "cut corner" = one of the three corners of a piece
where a third of the cone was cut off (the outer triangle of the piece).

## Verdicts

1. Definition and what is known: section 1.
2. Skins. For the tetrahedron, octahedron, icosahedron and the five other convex deltahedra: YES, the cut corners of every skin
   are a close packing on that skin (Theorem 2, every n). Cube: NO as close packing; its skin is a square packing, exactly the
   face-centred cubic points on a cube surface. Dodecahedron: NO (lattice of 72-54-54 triangles). All sphere counts are known
   OEIS sequences (c k²/2 + 2, c the number of cones); the icosahedron's running totals are the Mackay numbers 13, 55, 147, 309;
   nothing systematic with Marks decahedra.
3. Corners decide: proved in two forms (Theorem 4). Tetrahedron, octahedron, icosahedron and all deltahedra: every corner allows
   it (defects 180, 120, 60 degrees). Cube (90) and dodecahedron (36): no triangular packing can pass any corner, at any spacing
   or direction. For hard spheres the edges decide as well: every edge must be a lattice line.
4. Yantra: the 20-yantra layout is skin 0 of the icosahedron build (one piece under each yantra; the yantra circle is the
   inscribed circle of the face, tan = 1/φ², for every Mackay shell); the 81-triangle sphere is skin 1 / Mackay shell 2. The
   lattice lines of a skin run on as great circles only along the six decagon circles, and only for even k. No line of the stored
   yantras is a lattice line (numerical).

## 1. Definition and what is known

DICTO's row gives the subject and the rule "corners decide"; it has no definition. We use two, the second stronger.
- Surface form (the surface unfolded flat near each point). A set of points on the surface of a polyhedron such that near every
  point other than a corner, after unfolding across any edge, the points are those of one triangular lattice of spacing d.
- Hard-sphere form (DICTO's "equal spheres"). Spheres of diameter d centred at the points of a surface form (all of its points,
  on every closed face) such that (i) no two centres are closer than d in space, and (ii) neighbours in the unfolded surface
  touch in space (distance exactly d), also across edges. Then every sphere away from the corners touches at least 6 others.

Known, with credit (R = read here on 29 Dec; C = cited through the source named, original not read):
- Tammes problem (Tammes 1930): place N points on a sphere with the least distance as large as possible. Solved for N = 3, 4, 6,
  12 (Fejes Tóth 1943), 5, 7, 8, 9 (Schütte and van der Waerden 1951), 10, 11 (Danzer 1963), 24 (Robinson 1961), 13 and 14 (Musin
  and Tarasov, arXiv:1002.1439 and 1410.2536; abstracts R). It is a problem on the round sphere with N given; ours is on flat
  faces with a lattice given. Tarnai and Gáspár, Multi-symmetric close packings of equal spheres on the spherical surface, Acta
  Cryst. A43 (1987) 612 (title only, from the Wikipedia article "Tammes problem", R): nearest prior work by title, not read.
- Mackay icosahedron (Mackay, Acta Cryst. 15 (1962) 916, C through Canestrari, Nelli, Ferrando, arXiv:2406.07137, read in the
  crystal-parallels study): 20 distorted close-packed tetrahedra; shell k is the triangular lattice on the faces of an
  icosahedron, 10k² + 2 sites; totals 1, 13, 55, 147, 309.
- Goldberg 1937 (A class of multi-symmetric polyhedra, Tôhoku Math. J.; our stored text of pages 1–4 is scrambled, not usable)
  and Caspar and Klug 1962 (Cold Spring Harbor Symposia): the icosahedral networks with twelve five-fold points, classes (h, k),
  T = h² + hk + k², 10T + 2 points. Neither was read; this is stated from general knowledge. Our skins are the class (k, 0).
- Thurston, Shapes of polyhedra and triangulations of the sphere, arXiv:math/9801088 (abstract R): the classification of
  triangulations of the sphere with at most 6 triangles at a vertex. The surface form above is such a triangulation.
- Counts (OEIS entries R, with their references C): Coxeter, Polyhedral numbers, in For Dirk Struik (1974) 25–35; Deza and
  Deza, Figurate Numbers (2012); Conway and Sloane for the coordination sequences (shells 10k² + 2 of the face-centred cubic
  lattice, 4k² + 2 of the cubic lattice). OEIS: A005893, A005918, A005899, A010001, A005897, A005919, A008527, A005901, A005914,
  A005903, A005905 (surfaces) and A005894, A063488, A001845, A063489, A005898, A063490, A057813, A005902, A005917, A005904
  (centred totals). A005902 notes: "Called 'magic numbers' in some chemical contexts".
- Magic numbers of clusters: 13, 55, 147, 309 for the Mackay icosahedron, the cuboctahedron and Ino's decahedron with equal
  parameters (C, Canestrari et al.); the Marks decahedron formula is recalled, not re-read (it reproduces 1, 7, 23, 54; 13, 55,
  147; and 75).
Not found in the sources checked: the hard-sphere statements of Theorems 2 and 4, the contact counts, the great-circle statement
of section 5. They are elementary and may well be in the literature of geodesic domes or clusters; no wider search was made.

## 2. The skins are lattices (all five Platonic solids and the eight deltahedra)

Proposition 1. The cut corners of skin n are the points O + (2/3) Σ sᵢ (Xᵢ − O), sᵢ ≥ 0 whole, s₁ + s₂ + s₃ = k = n + 1, over all
cones: the points of frequency k of the solid enlarged by 2k/3, each cone face divided into k² triangles like itself. Their
number is c k²/2 + 2 for c cones.
Proof. A moved piece at cell n has cut corners n + eᵢ, so the moved pieces give every s with sum n + 1; the window pieces add
none (their cut corners m + (1,1,1) − eᵢ also have sum n + 1). Neighbouring cones divide their common side alike, so the points
are the corners of a triangulation of the sphere with c k² triangles; Euler's formula gives c k²/2 + 2. ∎
Checked from the pieces themselves, exactly, for k = 1..8 (dodecahedron 1..6): the set equals the lattice set, pieces c k², count
c k²/2 + 2 (scripts/skins.py).

Theorem 2 (deltahedra). For each of the eight convex deltahedra and every n ≥ 0, spheres of diameter d = (2/3) × edge centred at
the cut corners of skin n form a close packing on the skin in the hard-sphere form: each face carries the triangular lattice of
spacing d, no two centres are closer than d, lattice neighbours touch, also across every edge. A sphere at a corner where j faces meet
touches j others on its faces (j = 3, 4, 5); every other sphere touches at least 6.
Proof. The cone faces are the faces, equilateral, so by Proposition 1 each face carries the triangular lattice, and the edges are
lattice lines shared by both faces: the surface form and (ii) hold. For (i) take centres P, Q in different faces A, B (d = 1).
(a) A and B share an edge, dihedral angle θ. P lies in row p ≥ 1 and Q in row q ≥ 1 counted from the edge (rows are √3/2 apart;
row 0 is the edge and belongs to both faces), t = their offset along the edge. Then |PQ|² = t² + (3/4)(p² + q² − 2pq cos θ)
≥ (3/4)(p² + q²) − pq/2 ≥ pq ≥ 1 when cos θ ≤ 1/3. Equality only for cos θ = 1/3, p = q = 1, t = 0.
(b) A and B share only a corner V. P = V + p₁u₁ + p₂u₂, Q = V + q₁w₁ + q₂w₂ with unit vectors along the four edges and whole
numbers ≥ 0, a = p₁ + p₂ ≥ 1, b = q₁ + q₂ ≥ 1. If every two edges at V make an angle of at least 60 degrees, uᵢ·wⱼ ≤ 1/2 and
|PQ|² ≥ (a² − p₁p₂) + (b² − q₁q₂) − ab ≥ (3/4)(a² + b²) − ab, which is ≥ 7/4 for a ≠ b, ≥ 2 for a = b ≥ 2, and for a = b = 1 the
first form gives 1 + 1 − 1 = 1.
(c) A and B disjoint: at frequency k they are at least kδ apart, δ the least distance between disjoint faces in edge lengths.
Checked exactly for each solid: every dihedral angle has cos θ ≤ 1/3 (the smallest angle is arccos(1/3) = 70.53 degrees, at all 6
edges of the tetrahedron and 6 of the 9 of the triangular bipyramid; next 74.75 degrees, pentagonal bipyramid); any two edges at
a corner make at least 60 degrees (exactly 60 outside a face only at the three girdle corners of the triangular bipyramid);
δ ≥ 0.7246 (numerical, margin 10⁻⁹), so (c) holds for k ≥ 2, and k = 1 is the solid's own corners. ∎
Independent of the proof, the whole statement was tested pair by pair in exact arithmetic for k = 1..8 on all eight solids.

Contacts (touching pairs per skin). Octahedron, pentagonal bipyramid, snub disphenoid, triaugmented triangular prism,
gyroelongated square bipyramid, icosahedron: exactly the lattice bonds, (3F/2) k² (12, 15, 18, 21, 24, 30 times k²); every sphere
away from the corners touches exactly 6 (for every k: the equality cases above do not occur). Tetrahedron: 6, 24, 60, 108, 168,
240, 324, 420 = 6k² + 6(k − 2) for k = 2..8: across each edge the two first rows also touch (up to 9 contacts per sphere at
k = 3). Triangular bipyramid: 9, 39, 90, 159, 246, 351, 474, 615 = 9k² + 6k − 9 for k = 2..8. The two formulas fit the computed
terms; they are not proved for every k.

| Solid | cones | corners: faces meeting, defect | spheres per skin k = 1, 2, 3, ... | OEIS | close packing |
|---|---|---|---|---|---|
| tetrahedron | 4 | 4 × 3, 180° | 4, 10, 20, 34, 52, 74, 100, 130 = 2k² + 2 | A005893 | YES |
| triangular bipyramid J12 | 6 | 2 × 3, 180°; 3 × 4, 120° | 5, 14, 29, 50, 77, 110, 149, 194 = 3k² + 2 | A005918 | YES |
| octahedron | 8 | 6 × 4, 120° | 6, 18, 38, 66, 102, 146, 198, 258 = 4k² + 2 | A005899 | YES |
| pentagonal bipyramid J13 | 10 | 5 × 4, 120°; 2 × 5, 60° | 7, 22, 47, 82, 127, 182, 247, 322 = 5k² + 2 | A010001 | YES |
| snub disphenoid J84 | 12 | 4 × 4, 120°; 4 × 5, 60° | 8, 26, 56, 98, 152, 218, 296, 386 = 6k² + 2 | A005897 | YES |
| triaugmented triangular prism J51 | 14 | 3 × 4, 120°; 6 × 5, 60° | 9, 30, 65, 114, 177, 254, 345, 450 = 7k² + 2 | A005919 | YES |
| gyroelongated square bipyramid J17 | 16 | 2 × 4, 120°; 8 × 5, 60° | 10, 34, 74, 130, 202, 290, 394, 514 = 8k² + 2 | A008527 | YES |
| icosahedron | 20 | 12 × 5, 60° | 12, 42, 92, 162, 252, 362, 492, 642 = 10k² + 2 | A005901 | YES |
| cube | 24 | 8 × three squares, 90° | 14, 50, 110, 194, 302, 434, 590, 770 = 12k² + 2 | A005914 | NO: square packing |
| dodecahedron | 60 | 20 × three pentagons, 36° | 32, 122, 272, 482, 752, 1082 = 30k² + 2 | A005903 | NO |

The OEIS entries have the same values under their own meanings and belong to their authors: A005918 "points on surface of square
pyramid", A005919 "points on surface of tricapped prism" (the triaugmented triangular prism itself), A005914 "points on surface
of hexagonal prism", A008527 "coordination sequence for body-centered tetragonal lattice", A010001 a uniform-tiling coordination
sequence. Centre + skins 1..k: A005894, A063488, A001845, A063489, A005898, A063490, A057813, A005902, A005917, A005904 in the
order of the table. Touching pairs: the six k² multiples are A135453, A064761, A195321, A064762, A195824, A244636; the
tetrahedron's, the triangular bipyramid's, the cube's (12k(2k + 1) = 36, 120, 252, ...) and the dodecahedron's (60k²): no hits.
Search: scripts/oeis_search.sh, 66 searches (all terms, and from the second term), no errors, control A000290 found
(results/oeis_summary.txt, results/oeis_raw).

Cube. The cone faces are right-angled with two equal sides, so every face of the skin carries a square lattice set diagonally
(spacing = (2/3) × edge/√2). With the cube's corners at (±1, ±1, ±1) the points of frequency k are exactly the points of the
surface of the cube [−k, k]³ with x + y + z ≡ k (mod 2): the face-centred cubic points on a cube surface, 12k² + 2 (checked
k = 1..5; the whole cube cluster has 4k³ + 6k² + 3k + 1). Spheres of that spacing touch (36, 120, 252, 432, ... pairs) and none
overlap, but a sphere inside a face touches 4, not 6. This is the square packing of a cube face of the face-centred cubic
packing; it agrees with the crystal-parallels result that the cube build as a whole matches no crystal, since each skin is only
the surface.
Dodecahedron. The cone faces have angles 72, 54, 54 degrees (sides² 1.1056, 1.1056, 1.5279 for edge² 1.5279): no lattice of
equal distances; with spheres of the short spacing only the rows towards the face centres touch (60k² pairs).

## 3. The skins against known clusters and magic numbers

Each skin as the surface of a known cluster of spheres (point sets, exact, scripts/skins.py):
- Tetrahedron: skin k is the surface of the face-centred cubic tetrahedron with k + 1 spheres on an edge (20 = 20 + 0, 35 = 34 + 1,
  56 = 52 + 4, 84 = 74 + 10: the inside is the tetrahedron four sizes smaller).
- Triangular bipyramid: the surface of two such tetrahedra on a common face (a twin); totals 5, 14, 30, 55, 91, 140 = the square
  pyramidal numbers P(k + 1); inside P(k − 2).
- Octahedron: with corners (±1, 0, 0), ... skin k is the set of whole-number points with |x| + |y| + |z| = k, the surface of the
  face-centred cubic octahedron with k + 1 spheres on an edge (6, 19, 44, 85, 146; inside: the octahedron two sizes smaller).
- Pentagonal bipyramid: the surface of the decahedron (five tetrahedra round the axis; here not regular, axis/edge = 1.0515):
  totals 7, 23, 54, 105, 181, 287 = m(5m² + 1)/6 at m = k + 1; inside: the decahedron two sizes smaller.
- Icosahedron: Mackay shell k; centre + skins 1..k = 13, 55, 147, 309, 561, 923 (the Mackay totals, checked to k = 30; no other of
  the ten solids has these totals). The same numbers count the cuboctahedron and Ino's decahedron with equal parameters; none of
  the builds has a cuboctahedron or an Ino decahedron as skin, since every skin has only triangular, square or pentagonal faces
  of the solid itself.
- Snub disphenoid, triaugmented triangular prism, gyroelongated square bipyramid: no cluster compared.
Only the icosahedron's skins nest as a known cluster when taken one after another from the centre: a tetrahedron skin is the
surface of a cluster whose next surface is skin k − 4, octahedron and pentagonal bipyramid k − 2, triangular bipyramid k − 3,
while the build steps by 1. As hard spheres of one size, consecutive skins of every one of the eight overlap along the nearest
corner ray (edge / least centre-to-corner distance = 1.63, 1.73, 1.41, 1.90, 1.48, 1.31, 1.22, 1.0515 in the order of the
table): each skin is a packing by itself. For the icosahedron the ratio is exactly √((10 − 2√5)/5) = 1.0515, the known 5 per
cent of the Mackay icosahedron; the pentagonal bipyramid's axis/edge is the same number (2h/e = e/R, h the height of the cap of
five faces).
Cube and dodecahedron totals: centre + skins = (k + 1)⁴ − k⁴ = 15, 65, 175, 369 (the rhombic dodecahedral numbers A005917, as
numbers only) and (2k + 1)(5k² + 5k + 1) = 33, 155, 427 (A005904).
Marks decahedra (75, 101, 146, 192, ... from the recalled formula) and Ino decahedra with unequal parameters: no skin count and
no running total follows either family; single equal numbers occur (for example the octahedron's skin 146) and are listed in
results/skins.log; they carry no meaning by themselves.

## 4. Corners decide

Theorem 4.
(a) Surface form. A triangular lattice on the unfolded surface can be continued round a corner with angle sum Σ exactly when the
turn by the defect 360° − Σ about the corner maps the lattice to itself: the defect is a multiple of 60° with the corner at a
lattice point (the sphere there has Σ/60° neighbours), or a multiple of 120° with the corner at the centre of a lattice triangle,
or 180° with the corner at the middle of a bond. A corner whose defect is not a multiple of 60° allows no triangular lattice near
it, whatever the spacing and direction.
(b) Hard-sphere form. In a close packing in the hard-sphere form on a convex polyhedron whose edges are all longer than 2d,
every edge is a lattice line of both its faces. Hence every face angle is 60° or 120°, every edge is a whole number of spacings, every corner is a lattice point, its
angle sum is j × 60° with j = 3, 4 or 5 and the sphere there touches j others on the faces; with nⱼ such corners,
3n₃ + 2n₄ + n₅ = 12.
Proof. (a) Carry the lattice once round the corner through the faces; it returns turned by the defect about the corner, and must
agree with itself. The turns that keep a triangular lattice are by multiples of 60° about lattice points, 120° about triangle
centres, 180° about bond middles; none is by 90° or 36°.
(b) Suppose an edge is not a lattice line. Unfolded, it is a segment longer than 2d that lies on no lattice line. A lattice
triangle has diameter d, so the segment leaves a triangle at a point inside the segment; a segment through the inside of a
triangle cannot meet two of its corners; and if it passes through a lattice point it reaches the opposite bond within a length d
on either side. So, being longer than 2d, it crosses some bond at a point inside both. The two ends of that bond are neighbours
lying strictly on the two sides of the edge; folded to a dihedral angle below 180° they are closer than d (the chord is shorter
than the unfolded path), against (i). So all edges are lattice lines; two lattice lines that cross meet at a lattice point
at 60° or 120°; three or more faces with angles ≥ 60° and sum below 360° give j = 3, 4, 5 (two angles of 60° with one of 120°
would be flat); the defects add to 720° (Descartes). ∎
Remarks. In (b) the lattices of the classes (h, k) with h, k both non-zero (Caspar and Klug's skew classes) exist in the surface
form on the icosahedron, octahedron and tetrahedron but never as hard spheres on flat faces: their bonds cross the edges. A corner
at a triangle centre or bond middle is likewise possible only in the surface form. Besides (b) a packing needs no overlap between
spheres that are not neighbours; for triangular faces that is cos θ ≤ 1/3 at every edge and 60° between the edges at every corner
(Theorem 2).

Per solid (angle sums computed exactly; scripts/skins.py):
- Tetrahedron: 4 corners of 180° (defect 180°): allowed; hard-sphere packings exist at every k (Theorem 2). n₃ = 4.
- Octahedron: 6 corners of 240° (defect 120°): allowed; exist at every k. n₄ = 6.
- Icosahedron: 12 corners of 300° (defect 60°): allowed; exist at every k. n₅ = 12.
- The other five deltahedra: corners of defect 180°, 120°, 60° as in the table, 3n₃ + 2n₄ + n₅ = 12 in each: allowed; exist.
- Cube: 8 corners of 270° (defect 90°): no triangular lattice near any corner, in either form. 90° is a turn of the square
  lattice: the cube carries square packings, and its skins are one (section 2).
- Dodecahedron: 20 corners of 324° (defect 36°): neither a triangular nor a square lattice near any corner. In the skin the
  network has its twelve five-fold points at the face centres and six triangles at each corner of the solid, with triangles of
  angles 72, 54, 54: the five-fold points sit off the corners and the distances are no longer equal.
- Control that passes: the truncated tetrahedron (faces with angles 60° and 120° only; 12 corners with angles 60, 120, 120,
  defect 60°): the lattice points on its surface are a hard-sphere close packing for edge = 1..5 spacings, 14k² + 2 = 16, 58,
  128, 226, 352 spheres (A005905), the 12 corners with 5 contacts, all others at least 6.
DICTO's rule "deficit a multiple of 60° ⇒ perfect" is (a) with the corner at a lattice point, and it is also sufficient in the
hard-sphere form for the deltahedra (Theorem 2). "Else 5/7 defects": not examined beyond this: for any triangulation of the
sphere Σ (6 − degree) = 12 (Euler), so a solid whose corners do not carry the twelve units must carry them elsewhere, as the
dodecahedron skin does at its face centres and the cube skin at its face centres (degree 4) with degree 6 at the corners.
"Then several shapes matching": not started.

## 5. The 20-yantra layout

What it was (studies/2026-11-08-tetra-yantra, cleo_sphere.py; 2026-11-09-golayantra; 2026-11-09-yantra-goldberg): twenty
yantras on a sphere, one in the inscribed circle (20.9052°, tan = 1/φ²) of each face of the spherical icosahedron, "on the base of
each of the twenty Cleo-Icos", drawn by projection from the centre with its top at a face corner; neighbouring circles touch, the
twelve gaps sit at the corners. Found on 9 Nov: the sides of the third triangle run on exactly as great circles into the
neighbouring yantras (through the touching point); every other family of lines lines up only at its own scale, so "the 20-yantra
layout carries one continuous family at a time". Then paused for #43; next idea queued: diamond yantras (two Cleo-Icos).

Do the Mackay-shell skins give it (scripts/yantra_layout.py, exact in ℚ(√5) except (d))?
(a) The layout: YES. The cones of the icosahedron build are the twenty Cleo-Icos, and the piece of skin 0 is the Cleo-Icos with
its three outer corners cut: the 20-yantra layout is skin 0, one piece under each yantra, on Mackay shell 1. For every shell the
inscribed circle of a face, seen from the centre, has tan² = 1/φ⁴ exactly and touches the sides at their middles (30 touching
points). Skin n carries 20(n + 1)² triangles: 20, 80, 180, 320.
(b) The 81-triangle sphere of 8 Nov (80 triangles, 42 corners, 120 edges, with the centre 81) is Mackay shell 2 seen from the
centre: skin 1 has 80 pieces, one on each triangle, 42 spheres, 120 touching pairs. Its 30 new sites are the corners of the
icosidodecahedron and its 20 central triangles are the triangles of the hexagram network of 9 Nov.
(c) Lines running on. For k = 1..8: a great circle that carries a lattice line of one face is made of lattice lines all the way
round exactly for the 6 decagon circles of the icosidodecahedron, each through 10 edge middles, and only when k is even (the edge
middles are then sites). Every other lattice line breaks at the first edge: the 15 planes through an edge and the centre are
lattice lines in 4 of the 8 faces they cross, all others in 2 of 10. So the skins give one continuous family, like the yantra
layout, and it is the family of the 9 Nov hexagram network. Face centres are sites when 3 divides k.
(d) Yantra lines against lattice lines (numerical, stored 40-digit values of the perfect yantra V1 and the DICTO Yantra GF1):
with the top at a face corner the nine bases are parallel to the lattice lines of every skin, but none lies on one for k ≤ 12
(nearest: V1's second base at 0.5008 of the altitude against 1/2); no leg is at 60° (nearest 59.33° in V1, 55.8° in GF1). So the
skins give the places and circles of the layout, not the lines inside a yantra.
(e) Diamonds: 30 (one per edge); the 20 faces pair into 10 diamonds in 36 ways; unfolded, a diamond is a 60-120 rhombus of one
lattice with (k + 1)² sites. Nothing else was done on diamond yantras; the row stays parked.

## Method, files, controls

Exact arithmetic: each solid in its own number field (field.py, solids.py and hull() of studies/2026-12-29-deltahedra-heptahedra,
imported, not copied). Floating point only where the script headers say: sorting pairs before the exact distance test (margin
20 per cent), the distance between disjoint faces (margin 10⁻⁹, decides only from which k part (c) of the proof takes over), the
yantra lines of 5(d), and decimals printed for reading.
- scripts/skins.py → results/skins.log, skins.json: 188 of 188 checks, FINAL ok (compute host, single core, seconds).
- scripts/yantra_layout.py → results/yantra_layout.log, yantra_layout.json: 16 of 16 checks, FINAL ok.
- scripts/oeis_search.sh → results/oeis_queries.txt, oeis_summary.txt, oeis_raw/ (network requests only).
Controls that pass: tetrahedron, octahedron, icosahedron come out as the known clusters (face-centred cubic tetrahedron and
octahedron surfaces, Mackay shells and totals); truncated tetrahedron; OEIS search finds the squares. Controls that fail as they
must: cube and dodecahedron skins are rejected as close packings; spheres 1 per cent too large on the tetrahedron are caught
(108 overlapping pairs at k = 4); the count with one point more is rejected.
A check that first failed: "two edges at a corner make exactly 60° only inside a face" is false for the triangular bipyramid
(its three girdle corners; the two edges lie in the inner triangle); the lemma needs only "at least 60°", which holds; the check
now reports the three cases.

Sources checked: listed in section 1 with R / C marks. Not read: Mackay 1962; Caspar and Klug 1962; Goldberg 1937 (stored text
unusable); Coxeter 1974; Deza and Deza 2012; Conway and Sloane; Teo and Sloane, Magic numbers in polygonal and polyhedral
clusters, Inorg. Chem. 1985 (reference from memory; the likely origin of the surface counts; not confirmed); Tarnai and Gáspár 1987; Ino 1969
and Marks 1984 for the decahedra.

Not done: "several shapes matching" (DICTO's second half of the 9 Nov idea); 5/7 defects on solids whose corners do not allow a
lattice; a proof of the two contact formulas for every k; hard-sphere packings on other polyhedra with 60° and 120° faces beyond
the one control; any wider literature search; diamond yantras; figures. Nothing proposed to the OEIS: every count found is
already there.
