# Five DICTO Heptahedra in one solid (DICTO 16 Dec 2026)
Question (DICTO): "is it possible to build a shape using all five DICTO Heptahedra and only those five?" Sense chosen by DICTO:
a closed solid (sense 2), sizes free; only if impossible, fixed sizes.

## Step 1: faces up to similarity (scripts/faces_similar.py, 16 Dec, FINAL ok; floats, margins large; exact check to follow)
Each piece has 7 faces (3 triangles, 3 pentagons, 1 hexagon); over the five pieces 17 face shapes up to similarity. ONLY ONE is
shared between different kinds: the regular hexagon (outer face) of the I, O and T heptahedra. The D and C heptahedra have no
face similar to any face of another kind (their hexagons are not regular: D 126, 108, 126, 126, 108, 126; C 135, 90, 135, ...).
Consequence: if pieces must meet WHOLE FACE TO WHOLE FACE, a D piece can touch only D pieces and a C piece only C pieces, at any
sizes; so no connected solid of that kind contains all five. Fixed sizes only remove matches. Dihedral angles per piece listed in
the log (D: 58.28, 60, 72, 90, 108, 120, 121.72; I: 69.09, 72, 108, 110.91; C: 45, 60, 90, 120, 135; T: 35.26, 60, 120, 144.74;
O: 54.74, 90, 125.26).
Open: the sense with PARTIAL face contact (a face lying against part of a larger face, as bricks do), which is trivially possible
for a loose cluster; a meaningful version needs a further condition (e.g. a convex result, or every face of the outside flat).

## One common piece for all five solids? (DICTO 16 Dec: "finding a common heptahedra that could make all five shapes, but
sounds impossible") — IMPOSSIBLE, by Dehn's invariant (argument, no compute)
Dehn invariant D(P) = Σ over edges length ⊗ dihedral angle, in R ⊗ (R/πQ); additive under dissection, D(λP) = λD(P), mirror images
equal. If one polyhedron P (copies at any sizes, mirrors allowed) dissects the cube, then 0 = D(cube) = Σ λ_i D(P), and since the
pieces' D are all multiples of D(P) the same sum argument gives D(P)... precisely: D(cube) = (Σ λ_i) D(P) with Σ λ_i > 0, so
D(P) = 0; then D(tetrahedron) = (Σ μ_j) D(P) = 0, false (the regular tetrahedron's dihedral arccos(1/3) is not a rational multiple
of π: Dehn 1901). So no single piece, of any shape, builds both the cube and the tetrahedron (nor the octahedron, icosahedron or
dodecahedron, whose Dehn invariants are also non-zero). This is the classical answer to Hilbert's third problem (Dehn 1901;
space-fillers have D = 0: Debrunner 1980). Each DICTO Heptahedron fills space, so has D = 0: that is why 60 of them make a PITTED
dodecahedron and never the solid itself.
Open, not excluded by Dehn: one common piece for the five PITTED bodies (their invariants are zero).

## Common piece for the five PITTED bodies (DICTO 16 Dec: "try the common piece for the five pitted bodies")
Step 1, necessary condition on angles (scripts/body_angles.py, FINAL ok). Body dihedral angles (degrees):
D 90, 116.565051, 121.717474, 216, 240 | I 110.905157, 138.189685, 216 | C 90, 135, 240 | T 70.528779, 120, 144.73561 |
O 109.471221, 125.26439 (the O body is the flat truncated octahedron). Modulo rational multiples of π they come from three angles:
a = arctan(1/√2) = 35.264° (C, T, O: 70.53 = 2a, 109.47 = π − 2a, 125.26 = π/2 + a, 144.74 = π − a), b = arctan 2 = 63.435°
(D: 116.565 = π − b, 121.717 = π/2 + b/2), c = arcsin(2/3) = 41.810° (I: 138.19 = π − c, 110.905 = π/2 + c/2). No integer relation
among π, a, b, c (PSLQ, coefficients up to 10^6, at 60 and 200 digits); all four have rational squared trigonometric functions,
the class treated by Conway, Radin and Sadun, "On angles whose squared trigonometric functions are rational" (arXiv
math-ph/9812019, 1998; READ 16 Dec, HTML v1; journal reference not given on arXiv). Their Theorem 1 (basis pi and <p>_d) with
Theorem 2 gives a = pi/2 − <3>_2, b = <5>_1, c = pi/2 − 2<3>_5 (classes d = 2, 1, 5): the coefficient matrix has determinant 2,
so pi, a, b, c ARE linearly independent over Q (theorem, CRS 1998).
Consequence: if one piece P (any sizes, mirrors) builds all five pitted bodies, each body angle is a non-negative integer sum of
P's dihedral angles plus a multiple of π, so P's dihedral angles must reach all of a, b, c (cubic AND golden families in one
piece); and D(P) = 0 (the bodies' Dehn invariants are 0), separately in each of the three angle classes. Not a contradiction:
the angle test does NOT rule P out. None of the five DICTO Heptahedra (each has angles of one family only) can be P.
Next, if pursued: a constructive search for such a P (a tetrahedron or three-corner-cut tetrahedron whose dihedral angles mix the
families) — a real search, not cheap.

## Which Catalan and Archimedean pieces go part way? (DICTO 16 Dec; scripts/bridge_pieces.py, results/bridge_table_2026-12-16.txt)
For the 39 distinct DICTO-type pieces of the piece table: the angle classes of each piece's dihedral angles, and its faces similar
(any scale) to faces of the five DICTO Heptahedra.
- The angle c = arcsin(2/3) is NOT only icosahedral: the TRUNCATED OCTAHEDRON's pieces have dihedral angles 48.189685° =
  π/2 − c (square-face piece) and 65.905157° = (π + 2c)/4 (hexagon-face piece), beside a-class angles
  (70.53°, 54.74°) — PSLQ at 80 digits. So the TO pieces carry the cubic class a AND the class c of the icosahedron.
- The ICOSIDODECAHEDRON's triangle-face piece uses exactly b and c (dodecahedral and icosahedral classes, nothing else).
- So no single known piece has all three classes, but two go part way and chain the families: a–c (truncated octahedron) and b–c
  (icosidodecahedron). Pieces marked "other" (most Catalan, truncated and rhombi- pieces) also have angles outside the span of
  π, a, b, c: they cannot appear in a dissection of the bodies at an angle that is not compensated by another such angle.
- Face bridges (similar faces): the regular hexagon joins I, T, O with every hexagon-face piece (TO, truncated tetrahedron,
  truncated icosahedron, truncated cuboctahedron, truncated icosidodecahedron) and the oblate Penrose half; the C faces appear in the
  square-face pieces (TO, cuboctahedron, truncated cuboctahedron, truncated icosidodecahedron, rhombi- pieces, tetrakis hexahedron);
  the D faces in the pentagon-face pieces (icosidodecahedron, truncated icosahedron, rhombicosidodecahedron, pentakis dodecahedron).

## A piece with a triangle, a regular pentagon and a square? (DICTO 16 Dec; scripts/face_kinds.py, FINAL ok)
No. All 39 pieces have the same face kinds: 3 triangles (the cut faces), 3 pentagons (side faces cut at two corners), 1 hexagon
(outer face cut at three corners): the three-corner cut of a tetrahedron always gives this. No piece has a square or a regular
pentagon face. The three shapes together belong to a BODY, the rhombicosidodecahedron (3.4.5.4); its three piece kinds (triangle,
square, pentagon faces) use the angle classes b, c and others, not the cubic class a.

## Scutoid-Frusta heptahedra as another way in (DICTO 16 Dec: "how about a heptahedra of a Scutoid-Frusta, that could provide
another way in"; data: studies/2026-11-24-scutoid-frusta-enumeration/data/type_list.csv)
Seven-faced convex Scutoid-Frusta: lateral faces = 5 = (n + m + k)/2, so n + m + k = 10; the enumeration has exactly seven types:
SF 3-5-2.1 (chiral; lateral 3 4 4 5 6), SF 3-5-2.2 (3 3 5 5 6), SF 4-4-2.1 (chiral; 3 3 5 5 6), SF 4-4-2.2 (3 3 4 6 6),
SF 4-4-2.3 (4 4 4 5 5), SF 4-5-1 (3 4 4 5 5), SF 5-5-0 (the pentagonal frustum, 4 4 4 4 4).
FINDING (combinatorial, by inspection): every DICTO Heptahedron (three-corner-cut tetrahedron, corners O kept, X, Y, Z cut) IS a
Scutoid-Frustum of type SF 3-5-2.2: ends = the cut triangle at X and the side pentagon OYZ (disjoint); lateral faces = hexagon,
pentagons OXY, OZX, triangles at Y and Z (sides 6 5 5 3 3); the two vertices on neither end are Y-corners (k = 2). So the
Goldberg type F12 (7-XVI/7-XVII) of the pieces is the Scutoid-Frustum type 3-5-2.2. To confirm by the enumeration's own checker.
The other six heptahedral types have square faces (SF 4-5-1: triangle, squares and pentagons; SF 4-4-2.3: squares and pentagons)
and so are candidates beyond the three-corner cut for a common piece (not yet searched).

## Scutoid-Frusta search, normals from DICTO's 12 + 14 directions (scripts/sf_search.py, pilot 3004 of 657,800 normal sets)
Pilot: 10,312 chambers (7-faced heptahedra) use all three angle classes; every one fails the body-angle test, most often at the
pitted dodecahedron's 216° edges (and its 90°, 121.7°, 116.6° edges).
WHY, in general (argument): the angle between any two of the 12 + 14 directions is one of b, π − b, b/2, π/2 ± b/2, c/2, π − c/2,
π/2 ± c/2 ... , 2a, π − 2a, π/2 ± a, π/2: its rational part is a multiple of π/2 [to confirm over all 325 pairs by the classify
table]. So every dihedral angle of such a piece, and every sum of them plus m π, has rational part a multiple of π/2, and can
never equal 216° = 6π/5. So NO piece whose face normals all lie in the 12 + 14 directions builds the pitted dodecahedron: the full
run is not needed. The fifths of π come from planes through the five-fold axes, i.e. normals along the 15 two-fold axes (the
30 edge-midpoint directions): the next search must include them (56 signed directions; 231 million sets of 7; symmetry reduction
by the icosahedral group needed).

## Tetrahedron search, full run (common-search, 16 Dec, 569 s, FINAL ok; results/common_search_2026-12-16.log)
620,620 tetrahedra (O, X, Y, Z) on 156 icosahedral points: 7,496 have all angles in the span but miss a class; 3,336 have all three
classes but non-zero Dehn invariant; 0 pass Dehn; ALL FOUR PASSED: 0. Within this search space there is no common piece.
CONFIRMED (all 325 pairs of the 12 + 14 directions, exact classify): every angle between them has rational part a multiple of π/2.

## Golden rhombohedra broken into heptahedra (DICTO 16 Dec: "so maybe a golden rhombus broken down into heptahedra")
The two golden rhombohedra (faces golden rhombi) have RATIONAL dihedral angles: prolate 72° and 108°, oblate 36° and 144°; so
their Dehn invariant is 0 at once, and both fill space. Each splits by its hexagonal cut into two congruent DICTO-type pieces
(piece table, "Penrose halves"); the prolate half has the same shape as the icosahedron's piece (same key in the piece table).
Piece angles: prolate half 72° (x3) and π/2 − c/2 (x3); oblate half 144° (x3) and c/2 (x3). So the golden pieces carry only the
class c; with the prolate and oblate halves the icosahedron's family closes up (I piece = prolate half). The cubic class a and the
dodecahedral class b must come from other pieces: the truncated-octahedron pieces bring a with c, the icosidodecahedron's triangle
piece brings b with c (bridge table above). Lead: one assembly with golden halves + TO pieces + icosidodecahedron triangle pieces,
whose Dehn invariants cancel class by class.

## The five DICTO Heptahedra all have Dehn invariant 0 (16 Dec; numeric per-class check, and by construction)
Per-class Dehn coefficients (a, b, c) of the D, I, C, T, O pieces, computed edge by edge (every dihedral angle classified exactly):
0, 0, 0 for all five. This is forced by the construction (study 2026-11-30-heptahedron-spacefiller, "why one third"): cutting three
corners at 1/3 removes three copies of the tetrahedron scaled 1/3, so D(piece) = (1 − 3·1/3) D(tetrahedron) = 0, for ANY tetrahedron.
Consequences: (1) Dehn's invariant puts NO obstruction on building any space-filling solid (cube, block, layer) from the five pieces,
sizes free: the obstruction found earlier belongs to the pitted BODIES and the Platonic solids, not to the pieces. (2) By Sydler's
theorem (1965: equal volume and equal Dehn invariant imply scissors congruence), each piece is scissors-congruent to a cube of the same
volume, so at equal volume the five pieces are scissors-congruent to each other: cut into finitely many polyhedral parts, any one
can be reassembled into any other. (Sydler and Debrunner to be opened before any public statement.)
So the open question (sense 2, face-to-face, sizes free) is combinatorial and metric, not Dehn: whole-face contact is impossible
(only the hexagon is shared, by I, T, O; step 1), so a solid from all five needs partial-face contacts.

## Step 1 EXACT (scripts/faces_exact.py, FINAL ok, 16 Dec)
Exact over Q(√5): a piece's faces are fixed by its tetrahedron's triangles (cut triangle at Z ~ OXY; pentagon from OXY with O uncut;
hexagon from XYZ), so face similarity = triangle similarity. Result as by floats: 17 face shapes; the ONLY face shared between kinds
is the regular hexagon, by I, T, O; D and C share no face shape with any other kind.

## ALL SENSES of "one shape from all five, and only the five" (DICTO 16 Dec: "multifaceted approach in all possible senses")
1. Face-to-face, whole faces, closed solid: IMPOSSIBLE at any sizes (step 1 exact: D and C share no face shape with anything).
2. Finite solid, faces meeting in part allowed: trivially POSSIBLE (pieces glued on parts of faces); not interesting by itself.
3. SPACE FILLED by the five kinds and only them (non-face-to-face): POSSIBLE, by construction ("layer cake"):
   each piece + its point reflection = a parallelepiped (Lean M2a; hulls: O → cube, I → prolate golden rhombohedron,
   T → 109.47° rhombohedron, C and D → parallelepipeds). Parallelepipeds of one shape fill a slab between two planes parallel to a
   face pair; slabs of any five shapes stack (turn each so its boundary plane is horizontal; sizes free). Stack slabs C, D, I, T, O
   (repeat as wished): every point of space in exactly one piece, all five kinds present, no others. Pieces of different kinds meet
   on parts of faces across the slab planes. Not periodic in general (the in-plane lattices, e.g. square and golden rhombus, are not
   commensurable); the stacking order is free (uncountably many tilings). Lean route: M2a + slab tiling (new module, to plan).
4. Finite CONVEX solid tiled by all five (partial contacts allowed): OPEN. Each layer's lateral sides are slanted unless its
   parallelepiped has an edge normal to the layer (only the cube from O does), so the layer cake does not close to a convex prism.
5. Common piece for the five bodies: impossible for the Platonic solids (Dehn: cube 0, tetrahedron not); for the pitted bodies no
   piece in two searches (tetrahedra on 156 points: 0; Scutoid-Frusta heptahedra on 12+14 directions: impossible by the π/2 argument;
   on 50 directions: running, sf-search50).
6. Scissors congruence: the five pieces have Dehn invariant 0, so by Sydler (1965) each is scissors-congruent to a cube of equal
   volume, hence to each other (to open Sydler before public use).
7. Higher-dimensional shadows (DICTO): lead, followups.list (600-cell, 6-cube).

## D and C: the Euclid roof link (DICTO 16 Dec: "D and C share the Euclid roof construction, even though incompatible on whole
## face meeting")
Body-level link, not face-level: the dodecahedron = its inscribed cube + six Euclid roofs (Euclid XIII.17; DICTO's Roofed Cube,
Eave, Gable names, study 2026-12-10-dodecahedron-cube-bridges). The cube's edges are diagonals of the pentagons.
By the symmetry planes (argument, not yet computed): the two piece decompositions do not refine each other (the C cuts lie in the cube's diagonal planes such as
x = y, which are not mirror planes of the dodecahedron; the D cuts lie in the dodecahedron's own mirror planes and edge planes).
So D and C meet through the roof, not through shared pieces or faces.
SENSE 8 (from this): NESTING. The classical chain of inscribed solids D ⊃ C ⊃ T ⊃ O ⊃ I holds all five in one figure: the cube on
8 dodecahedron vertices (Euclid XIII.17), the tetrahedron on 4 cube vertices, the octahedron on the tetrahedron's 6 edge midpoints,
the icosahedron on the octahedron's 12 edges at the golden points (classical; source to cite before public use). The shells between
neighbours: 6 roofs (D − C), 4 corner pyramids (C − T), 4 small tetrahedra (T − O), 6 vertex wedges (O − I, below).
Lead: are the shells, or the whole nested figure, made of DICTO Heptahedra of the five kinds (the pitted-body layers suggest a test).

## O and I: the octet (DICTO 16 Dec: "the connection between octahedron and icosahedron is the octet it can fit")
Exact (sympy, 16 Dec): the icosahedron (0, ±1, ±φ) cyclic lies in the octahedron |x| + |y| + |z| = φ², one vertex on each of the 12
octahedron edges at a golden point, and EIGHT of its 20 faces lie in the octahedron's eight faces (the octet: (0,1,φ), (φ,0,1),
(1,φ,0) has x + y + z = φ²). The gap is 6 congruent pieces, one at each octahedron vertex: e.g. at (φ², 0, 0) the solid on
(φ,0,±1), (1,±φ,0) (two tetrahedra on two icosahedron faces sharing the edge (φ,0,1)–(φ,0,−1)); volume (1 + √5)/3 each.
Check: octahedron 12 + 16√5/3 = icosahedron 10 + 10√5/3 + 6 × (1 + √5)/3. So the nesting shells are: 6 roofs (D − C), 4 corner
pyramids (C − T), 4 small tetrahedra (T − O), 6 vertex wedges (O − I), with the octet of shared faces between O and I.

## The nesting shells cannot be built of DICTO Heptahedra (Dehn, 16 Dec; argument with classical values)
Every DICTO Heptahedron has Dehn invariant 0 (above), so ANY solid built of them (any kinds, sizes, partial contacts) has Dehn 0.
Classical values (edge e): tetrahedron 6e ⊗ arccos(1/3) (class a, non-zero: Dehn 1901), octahedron 12e ⊗ (π − arccos(1/3)) (class a,
non-zero), icosahedron 30e ⊗ (π − arccos(√5/3)) (class c, non-zero), dodecahedron 30e ⊗ (π − arctan 2) (class b, non-zero), cube 0.
By additivity:
- roof: 6 D(roof) = D(dodecahedron) − 0 ≠ 0;      - corner pyramid: 4 D(pyramid) = 0 − D(tetrahedron) ≠ 0;
- small tetrahedron: regular, ≠ 0;                - O − I wedge: 6 D(wedge) = D(octahedron) − D(icosahedron) ≠ 0 (classes a and c
  are independent, CRS 1998).
So NO shell piece, and no Platonic solid except the cube, is a union of DICTO Heptahedra. The cube is (two O pieces make a cube,
Lean M2a). In the nesting picture the five kinds can only appear as decorations or surfaces, not as the solid filling of a shell.
Conclusion for sense 8: the nested figure (outer body the dodecahedron, Dehn ≠ 0) cannot be filled by the five kinds.

## Crossover with Goldberg (DICTO 16 Dec: "there must be a lot of crossover from Goldberg work that could point us towards some
## resolutions"; scripts/goldberg_sf_concordance.py, results/goldberg_sf_concordance_2026-12-16.txt, FINAL ok)
Concordance of the 56 Goldberg heptahedra classes of Part III (#135, one exact member each, data/gallery56.json) with the seven
heptahedral Scutoid-Frusta types (k ≤ 2 enumeration): 25 classes are simple, hence convex Scutoid-Frusta (often for several choices
of ends; type = solid + ends). EVERY ONE of the seven heptahedral types occurs among Goldberg's space-fillers:
  SF 5-5-0 and SF 4-4-2.3: the pentagonal prisms 7-I to 7-IX, their -s halves, 7-XII, 7-XX, 7-XXI (17 classes, one solid F23);
  SF 3-5-2.2: 7-XVI, 7-XVII (the DICTO Heptahedra's type; 7-XVII = half a rhombohedron = DICTO's piece + point reflection);
  SF 4-5-1: 7-X, 7-XXII;   SF 4-4-2.2: 7-XI, 7-XXX, 7-XXXI;   SF 3-5-2.1 and SF 4-4-2.1: 7-XIX.
(Other end choices give k = 3, 4: outside the k ≤ 2 enumeration, listed as "unlisted".) Since Part III proves in Lean that every
member of every class fills space: EVERY HEPTAHEDRAL SCUTOID-FRUSTUM TYPE IS REALISED BY A SPACE-FILLER (a corollary of Part III +
the enumeration, to state in the Scutoid-Frusta paper with credit to Goldberg 1978).
Leads for the five-heptahedra question from this crossover:
- The DICTO pieces are five points of Goldberg's 7-XVII family (half of a parallelepiped on any three vectors). The family is a
  continuum: the "common piece" and "layer cake" questions can be asked inside it (all members fill space; layers by Part III's
  method (b), halves by symmetry: fillsSpace_half gives the Lean route for sense 3).
- Part III's inclined prisms (the open point: tilts making a convex pentagon tile) are SF 5-5-0 results: each tilt found is a new
  space-filling Scutoid-Frustum of that type.
- The convex-solid sense (4) asks for a convex body tiled by several 7-XVII members; Part III's method (a) (a lattice and finitely
  many copies) is the test to run on candidate clusters.

## Sense 4 (convex solid), first test: zonohedra (16 Dec; argument)
Each piece + point reflection is a parallelepiped (7-XVII), and a zonohedron on vectors V is tiled by the parallelepipeds on ALL
triples of V (one each). For a convex zonohedron of the five kinds only, every triple must give a hull similar (sizes free, edge signs
free) to one of the five hulls. Cube-system test, V = 3 axes (length 1) + 4 diagonals (±1, ±1, ±1): 3 axes → cube (O) ✓; 3 diagonals →
the 109.47° rhombohedron (T) ✓; 1 axis + 2 diagonals → angles 54.74, 54.74, 70.53, edges 1, √3, √3 = the C hull ✓; but 2 axes + 1
diagonal → angles 90, 54.74, 54.74, edges 1, 1, √3: NOT one of the five (its half is a 7-XVII member of another shape) ✗. So the
cube-system zonohedron (V = 7) has O, T, C pieces plus one foreign kind; dropping one axis removes O. Mixed icosahedral + cubic V
make more foreign triples. Fine zonotopal tilings will not give sense 4; a convex solid needs non-face-to-face tilings (cubes of
different sizes in a box, etc.). Open.

## Sense 4: Fable's answer (16 Dec night, sent on DICTO's "yes send the sense 4 question to Fable"), reviewed by Claude Code
STATUS: partial result. Not settled in full.
THEOREM 1 (Fable, proof reviewed: steps (a), (c) classical/clear; (b) a fibre-length argument, plausible, to write out in full).
If a convex polytope Z is tiled by finitely many parallelepipeds (any sizes, not face-to-face):
(a) Z is a zonohedron (each facet is tiled by parallelograms, so it is centrally symmetric; Alexandrov);
(b) every edge direction of every tile is an edge direction of Z;
(c) for edge directions a, b of Z, some tile has a parallelogram face with sides ∥ a and ∥ b.
COROLLARY A: a box (any parallelepiped) tiled by parallelepipeds has only tiles with its own three edge directions; so no non-cube hull
can be hidden in a box with cubes. COROLLARY B: the angle between any two tile edge directions is a face angle of some tile.
THEOREM 2 (Fable; the exact step RECHECKED independently by Claude Code in sympy, 465 pairs, 0 and 0 hits). No convex polyhedron is
tiled by whole HULLS (each piece paired with its point reflection) with a cube (O) together with a D or an I hull. Proof: the hull face
angles have cos² in {0, 1/5, 1/9, 1/3, 5/9, (5 + 2√5)/15}; any edge direction d makes angles with the cube's three edges whose cos² sum
to 1, which forces d to be an axis, a cube diagonal or one of 24 lines (±√5, ±√3, ±1)/3 (31 lines); an I hull needs two edges with
cos² = 1/5, a D hull two with cos² = (5 + 2√5)/15; among the 31 lines neither occurs. So HULL-ONLY tilings never give all five.
ANGLE FACTS (Fable's table, matches ours): in each piece the irrational dihedral angles are only on the 6 hexagon edges, alternately δ and
π − δ; all five hulls have only rational dihedral angles; the D piece has exactly two b-edges. So edge-angle bookkeeping gives no obstruction.
CONVEX CLUSTERS OF ONE KIND (Fable): 8 O pieces around the kept corner = the regular TRUNCATED OCTAHEDRON (octahedron |x|+|y|+|z| ≤ 1
cut by |x|,|y|,|z| ≤ 2/3; clear from the definition); 4 T pieces around the kept corner = a convex body (4 regular hexagons + 12 triangles;
volume checked numerically by Fable); 4 T hulls + 4 C hulls = the elongated dodecahedron (zonotope on 4 diagonals + 1 axis; derived, not
computed: TO CHECK). I, D, C clusters around the kept corner are not convex (reasoned). Cross-kind gluing along the shared regular hexagon
always breaks convexity (alternate edge sums exceed 180°).
OPEN (Fable's conjecture): no convex polyhedron with unpaired pieces either; route: extend Theorem 1(b) to the piece H (4 face-plane
directions, 6 edge directions) and control the exposed D b-edges.
Correction noted by Fable: our brief described D with "two adjacent vertices" (correct); his check used Y = (1,1,1), Z = (0, 1/φ, φ).

## Scutoid-Frusta search, 50 directions: FULL RUN (sf-search50, 16 Dec, 3419 s, FINAL ok; results/sf_search50_2026-12-16.log)
4,165,384 sets of 7 normals (12 pentagon + 14 cube + 24 two-fold directions, up to the order-24 symmetry), 150 offset samples each.
711,162 seven-faced chambers use all three angle classes; EVERY ONE fails the body-angle test (F4), none reaches the Dehn test;
SURVIVORS 0. First failing body angle, by count: the pitted dodecahedron's 116.565° = π − b edges (328,645), 121.717° (136,596),
90° (81,763), 216° (71,768), 240° (35,696); then the icosahedron body's 138.19° and 110.905°, and the cube body's 90°.
So within these directions no seven-faced piece builds all five pitted bodies; the dodecahedron body is the barrier. (F4 counts
sums of at most 6 dihedral angles below 2π, plus multiples of π; a deeper test allows more sums: the rerun with sums of up to 10 angles (sf-search50d10, FINAL ok, 3534 s) gives the SAME: 711,162 fail F4, 0 survivors.)

## Cube and dodecahedron through the roofs, with PITTED bodies (DICTO 16 Dec: "I feel there is more between at least cube and
## dodecahedron based on the roofs"; scripts/roof_pitted.py, float pilot)
KEY POINT: Euclid's roof has Dehn invariant ≠ 0 (above), but the PITTED bodies are unions of DICTO Heptahedra, so they have Dehn 0;
any shell between a pitted dodecahedron (60 D pieces) and a pitted cube (24 C pieces) inside it has Dehn 0 − 0 = 0. The obstruction
that kills Euclid's roofs vanishes for "pitted roofs".
Pilot, Euclid position (cube on 8 dodecahedron vertices, both bodies at that scale): volumes pitted D 12.8641, pitted C 7.1111
(dodecahedron 14.4721, cube 8); 925 of 53,536 sample points of the pitted cube lie OUTSIDE the pitted dodecahedron (1.7%), so in this
exact position the pitted cube pokes out (where: to locate; likely near the cube corners, which are cut corners of D pieces too).
Next: (1) locate the poking parts; (2) the largest scale s with s × pitted C inside pitted D (sizes free); (3) the shell
pitted D − s × pitted C: its pieces ("pitted roofs"), and whether they split into D and C pieces (Dehn allows it).

## The cube need not be pitted (DICTO 16 Dec: "cube isn't necessarily pitted, from octahedron version")
Two O pieces make a WHOLE cube (O hull), so the inner body can be an unpitted cube of O pieces. Pilot (roof_pitted.py, float bisection
with a 9 × 9 surface grid): the largest cube in Euclid's orientation inside the pitted dodecahedron has half-edge 2/3 of Euclid's cube
(volume 64/27 = 2.37037; shell 10.49375). Its 8 corners are the points (2/3)v at the 8 dodecahedron vertices v of Euclid's cube, and
(2/3)v is exactly the deepest point of the vertex pit (every D piece with cut corner v has (2/3)v as a corner of its cut triangle).
So: the one-third cut that makes the pits is the same one third that sizes the cube: THE CUBE OF O PIECES SITS IN THE PITTED
DODECAHEDRON WITH ITS CORNERS IN EIGHT OF THE TWENTY PITS (Euclid's eight). Exact check of the containment (edges and faces, not only
the grid) DONE: scripts/cube_in_pits_exact.py, FINAL ok (exact over Q(√5): the cube |x|,|y|,|z| ≤ 2/3 is separated from all 180 small cut
tetrahedra; 48 of the separations are tight, i.e. the cube touches those pits). Shell = pitted D − cube: Dehn 0, volume 10.494; next: its shape (the "pitted roofs": six pieces over the cube faces?)
and whether it splits into D, C, I, T pieces, which would give a solid with D, O and more.
Shell shape, first look (scripts/shell_shape.py, float, 16 Dec): every D piece contains the centre, so the cube takes a part of EACH of
the 60 pieces: 36 pieces are cut by one cube face, 24 by two (cube-edge pieces); parts inside the cube 0.0233 to 0.0494 (piece volume
0.2144), summing to 64/27 (check). So the shell = 60 × (D piece minus its central part): the pitted roofs are not unions of whole D
pieces; next: the six regions over the cube faces (Euclid's roof positions) and their faces.

## The pitted roofs (16 Dec, DICTO "keep going with the pitted roofs"; scripts/roof_sector.py, render_roof.py,
## figures/pitted-roof-working.png = working picture, not a release render)
Split the shell (pitted dodecahedron minus the cube |x|,|y|,|z| ≤ 2/3) by the cube's six diagonal sectors (x ≥ |y|, |z| etc.): SIX
congruent PITTED ROOFS, one over each cube face, where Euclid's roofs stand. Each: volume 1.748958 (= shell/6, check), x from 2/3 to φ,
made of parts of 14 D pieces (no whole piece).
DEHN ZERO (proof): the pyritohedral group (order 24) keeps the pitted dodecahedron and the cube and permutes the six sectors, so the
six pitted roofs are congruent; 6 D(roof) = D(shell) = 0 − 0, and the Dehn group is a Q-vector space, so D(pitted roof) = 0.
CONTRAST: Euclid's roof has 6 D(roof) = D(dodecahedron) ≠ 0. The pits remove exactly what blocks the roof.
So each pitted roof is scissors-congruent to a cube (Sydler 1965, to open), hence to a block of O pieces: the whole pitted dodecahedron
is scissors-congruent to cubes of O pieces. Open: a DIRECT split of the pitted roof into DICTO Heptahedra (any of the five kinds).
Note: the 14 D pieces per roof and the 12/14 of DICTO's remark: a count, not yet a reason.

## 60 D pieces cut to form a cube (DICTO 16 Dec: "60 D pieces cut to form a cube"; scripts/cube_from_D.py, float)
The cube planes |x|, |y|, |z| = 2/3 cut each of the 60 D pieces in two: the 60 INNER parts make up exactly the cube (volumes sum to
64/27), the 60 outer parts make the six pitted roofs. The inner parts are cones from the centre over regions of the cube's surface, in
three shapes: 12 tetrahedra (volume 0.023315, one cube face), 24 tetrahedra (0.037725, one cube face), 24 five-faced pyramids
(0.049383; 4 triangles + 1 quadrilateral, bent over a cube edge: cut by two cube faces). Check: 12·0.023315 + 24·0.037725 +
24·0.049383 = 2.37037 = 64/27. So the cube is tiled by the 60 D-piece cores (3 shapes, the dodecahedron's planes through the centre
drawn on the cube), and each D piece = core (in the cube) + outer part (in a pitted roof). Exact check of the three shapes to do.

## ALL FIVE PLATONIC SOLIDS NESTED, CUT FROM ONE SET OF HEPTAHEDRA (DICTO 16 Dec: "maybe the answer is all the platonic shapes nested
## created by cuts across one set of heptahedra")
LEMMA (proof, barycentric): a DICTO Heptahedron H(O; X, Y, Z) contains the tetrahedron O + (2/3)(T − O), i.e. (O, (2/3)X, (2/3)Y,
(2/3)Z) for O at the origin. Proof: the removed corner at X is the set of points of T with barycentric weight at X at least 2/3; the
scaled tetrahedron has weight at O at least 1/3, so its weights at X, Y, Z are at most 2/3: it meets the removed corners only on their
boundary. Its outer face is the plane through the three apices (2/3)X, (2/3)Y, (2/3)Z of the cut triangles. ∎
COROLLARY: every pitted body contains its Platonic solid at 2/3 scale exactly: the union of the 2/3-tetrahedra of its pieces (they
tile the solid scaled by 2/3). Each piece = its 2/3-tetrahedron + an outer cap (between that plane and the hexagon).
SO, for the 60 D pieces (one set): cutting each piece by its cap plane gives the dodecahedron D' = (2/3) × dodecahedron (vertices the
20 pit bottoms (2/3)v: the pits are exactly where D' touches); Euclid's cube of D' is the cube |x|, |y|, |z| ≤ 2/3 (found above,
exact); in it the tetrahedron on 4 alternate corners, the octahedron on that tetrahedron's 6 edge midpoints, the icosahedron on the
octahedron's 12 edges at the golden points (the octet). Every one of these solids is cut out of the same 60 D pieces by planes:
  D' ⊃ C ⊃ T ⊃ O ⊃ I, volumes (dodecahedron units as here): D' 4.28804 (= 14.472136 × 8/27), C 64/27 = 2.37037, T 64/81 = 0.79012,
  O 32/81 = 0.39506, I = O × (30 + 10√5)/(36 + 16√5) ≈ 0.288194.
Shells: 6 Euclid roofs (D' − C), 4 corner pyramids (C − T), 4 small tetrahedra (T − O), 6 octet wedges (O − I), all cut from D pieces;
and the outer caps (pitted D − D') as the pitted surface. The Dehn invariants of the shells are not 0 (above), so these are CUTS of the
pieces, not tilings by whole pieces: the answer in the sense "nested, by cuts across one set" is YES, explicitly.
Also: the cube C is itself two O pieces (hull), so the O kind enters as whole pieces, not only as a cut.
Exact checks to do: the D' and nested-chain inclusions in exact arithmetic (by the lemma, D' ⊂ pitted D is already proved).
Render (16 Dec, DICTO "render the nested chain inside the pitted dodecahedron"): figures/nested-chain-working.png (scripts/render_nested.py;
element colours D violet, C green, T red, O yellow, I blue): five steps (each solid solid-faced inside the previous one as wire) and the
whole chain inside the 60 translucent D pieces. Working picture (matplotlib; some face-order artefacts in the octahedron panel), not a
release render; a three.js render to the render standard if wanted.
DICTO: "many of them can form a cube anyway": the cube recurs: 2 O pieces (hull), the 60 D-piece cores (above), and Kepler's rhombic
dodecahedron = 8 T pieces = cube + 6 pyramids.
Three.js render (16 Dec, DICTO "yes do the three.js render"): renders/nested.html (+ gen.py for data.js, shot.mjs headless on the
render machine), figures/nested-chain-threejs.png; PDF in the reading folder as nested-chain-pitted-dodecahedron-1612-0842.pdf.
Solid faces with polygon offset, fat edges (LineSegments2), element colours. Looked at: the cube corners sit on the 2/3 dodecahedron's
vertices, the octahedron on the tetrahedron's edge midpoints, the icosahedron's vertices on the octahedron's edges.

## Wider frame: the fewest BLOCKS that build all five Platonic solids (DICTO 16 Dec: "maybe the heptahedra frame is too narrow; what
## is the minimal amount of blocks we need to build the five; comes back to the axes and Cleos of the nesting builds")
Question: the least number of block SHAPES (any polyhedra; copies of a shape at any size allowed, so "shape" = up to similarity) from
which each of D, I, C, T, O can be assembled exactly.
LOWER BOUND 4 (proof, Dehn). The Dehn group is a real vector space on the Q-independent angles π (dropped), a, b, c (CRS 1998), plus
other classes. Components (edge e, signs from the dihedral angles): T 6e·(2a) = +12e·a; O 12e·(π − 2a) → −24e·a; D 30e·(π − b) → −30e·b;
I 30e·(π − c) → −30e·c; C 0. A solid built from copies of blocks B_i scaled by λ_ij has D = Σ λ_ij D(B_i): every D(solid) lies in the
closed convex cone K spanned by the D(B_i). K must contain +a and −a (T and O), a negative b-ray and a negative c-ray. A cone
spanned by 3 vectors is either pointed (3 independent vectors: contains no line, so not both ±a) or lies in a plane (cannot contain
the a, b and c directions). Blocks of Dehn 0 add nothing to K. So AT LEAST 4 BLOCK SHAPES with non-zero Dehn invariant are needed
(any other classes they carry must cancel too, which only adds). The five solids themselves are 5 blocks.
OPEN: are 4 enough? Needed: four shapes whose Dehn rays give ±a, −b, −c in combination, and actual assemblies (the cube from blocks
whose a-parts cancel, as T and O do in the tetrahedral-octahedral honeycomb, though the cube itself is not a union of regular
tetrahedra and octahedra: its 90° edges are not sums of 70.53° and 109.47°).
Candidates from our work: the Lotus-seed gap pieces AXE, CLEO, FUJI (paper 10.5281/zenodo.23351291) with the icosahedron; the nesting
shells (roofs, corner pyramids, small tetrahedra, octet wedges); the DICTO Heptahedra (Dehn 0: useful only as fillers). To compute:
the Dehn rays of AXE, CLEO, FUJI and the shells.

## Dehn rays of AXE, CLEO, FUJI (DICTO 16 Dec: "compute the Dehn rays of AXE CLEO FUJI"; scripts/dehn_rays.py, coordinates restored
## exactly in Q(√5) from the 9-decimal nets/pieces.json of paper 10.5281/zenodo.23351291; results/dehn_rays_2026-12-16.txt, FINAL ok)
Units: icosahedron edge 1. Components (a, b, c), every edge angle classified (no other class):
  AXE (0, −(5 − √5)/2, +3) = (0, −1.381966, +3);  CLEO (0, +3(5 − √5)/4, +3(√5 − 1)/4) = (0, +2.072949, +0.927051);
  FUJI (0, +3(5 − √5)/4, 3 + 3(5 − √5)/4) = (0, +2.072949, +5.072949);  J11 (0, +2.5, −22.5);  controls: dodecahedron (0, −30, 0),
  icosahedron (0, 0, −30).
So the Lotus-seed pieces are purely icosahedral (no a-part): with D and I they reach every (b, c) direction, but never T or O.
FOUR BLOCKS ARE ALLOWED BY DEHN: e.g. {regular tetrahedron (+a), regular octahedron (−a), AXE, J11}: the cone of AXE and J11 contains
−b (J11 + 7.5 AXE) and −c (J11 + 1.809 AXE), and T + O-combinations give ±a and 0. Even {T, O, D, I} passes Dehn.
BUT the cube cannot be built from regular T, O, D, I at any sizes (proof): along a cube edge the blocks meeting there fill the 90°
with their dihedral angles (none can contribute 180° there), and these are 70.53°, 109.47°, 116.57°, 138.19°: no sum is 90°. So a
four-block set needs a block with suitable angles for the cube (90°, 45°, …) as well as the Dehn rays: open, the next search.
On "a heptahedron of these pieces and other famous tiles" (DICTO): the three-corner cut of ANY tetrahedron has Dehn 0, so heptahedra of
AXE/CLEO/FUJI cells, Hill or Sommerville tetrahedra, orthoschemes etc. all have Dehn 0: they fill space (Goldberg 7-XVII family) and can
serve as fillers, but cannot supply the ±a, −b, −c rays the four blocks need.

## Rays FROM heptahedra (DICTO 16 Dec: "but if heptahedra form those pieces you can get their rays")
(1) Anything built only of DICTO Heptahedra (cut at 1/3) has Dehn 0, so AXE, CLEO, FUJI (non-zero rays) are NOT unions of DICTO
Heptahedra: a proof, by additivity.
(2) THE CUT FRACTION IS THE DIAL (proof): cut the three corners of a tetrahedron T at fraction t (0 < t < 1/2) by planes parallel to the
opposite faces. Each removed corner is T scaled by t, so D(H_t) = D(T) − 3t·D(T) = (1 − 3t)·D(T). At t = 1/3 the ray is 0 (the DICTO
pieces); for t < 1/3 it points along D(T), for t > 1/3 the OPPOSITE way. So heptahedra of ONE combinatorial type (Scutoid-Frustum
3-5-2.2) supply every ray: from the T-tetrahedron ±a (t either side of 1/3), from the D-tetrahedron ±b, from the I-tetrahedron ±c
(sign of each D(T) to read off), and the 1/3 pieces for Dehn 0. The Dehn bound of 4 blocks can therefore be met by heptahedra alone
(e.g. T-heptahedra at t = 1/4 and t = 2/5 for +a and −a, a D- and an I-heptahedron for −b and −c): Dehn allows it; actual assemblies
of the five solids from such blocks are the open question (they no longer fill space alone).

## Building the five from dialled heptahedra (DICTO 16 Dec: "try building the five from dialled heptahedra"), first results
(1) THE DIAL KEEPS EVERY ANGLE (proof): the cut planes are parallel to the opposite faces, so H_t has the tetrahedron's dihedral
angles at its kept edges and their supplements at the cut edges, for every t: only lengths, hence the Dehn ray (1 − 3t)D(T), change.
So the edge-angle tests (a cube edge of 90°, a dodecahedron edge of 116.57°, ...) are the same for all t; only the Dehn balance moves.
(2) INFINITE BUILD, for every solid and any t (construction): solid = its cells (centre + face, or face-centre splits for C, D); each
cell = H_t + 3 corner tetrahedra similar to the cell (scale t); cut each corner again as a heptahedron (kept corner toward the
centre) and repeat. Volume left after n rounds = (3t³)^n of the start → 0. So each Platonic solid is filled by countably many
heptahedra of its own kind, even with t = 1/3 (DICTO pieces only), up to a set of measure zero (a Cantor-like dust of limit points).
Not a finite tiling: Dehn's theory applies to finite dissections only, which is why the infinite build escapes it.
(3) FINITE BUILD: open. Dehn allows it (four dialled shapes give every ray); a finite build must close the last corners with
heptahedra too, i.e. a corner tetrahedron (Dehn ≠ 0) must itself be a finite union of dialled heptahedra. Next: search the smallest
case, the regular tetrahedron T from T-type H_t (t ≠ 1/3) and O-type pieces: its Dehn 12e·a must equal Σ (1 − 3t_i) d_i over the
pieces used, with the edge angles 70.53° filled by 70.53° (the cell's outer-edge angle a? to list) — an exact small enumeration.

## The D cores in detail (DICTO 16 Dec: "what kind of shapes do cores of D come out at"; scripts/cores_detail.py, float; coordinates
## in units of the cube half-edge, values 0.618034 = 1/φ and 0.381966 = 1/φ² read as exact, to confirm)
Every core is a cone from the centre over a piece of the cube's surface; on each cube face (shown for z = −1, coordinates (x, y)):
- A, 12 cores (2 per face), volume 0.023315: base triangle (−1/φ, 0), (0, −1/φ²), (0, 1/φ²);
- B, 24 cores (4 per face), volume 0.037725: base triangle with a cube corner: (−1, 1), (−1/φ, 0), (0, 1/φ²);
- C, 24 cores (2 per cube edge), volume 0.049383: base bent over a cube edge: (−1, 0, −1) (edge midpoint), (−1, 1, −1) (corner),
  (−1/φ, 0, −1) on one face and (−1, 0, −1/φ²) on the other.
So the dodecahedron's planes draw on each cube face a GOLDEN RHOMBUS in the middle (vertices (±1/φ, 0), (0, ±1/φ²): diagonals 2/φ and
2/φ², ratio φ), split into the two A triangles; four B triangles run from the rhombus to the corners, and the C halves meet the edge
midpoints. The rhombi turn by 90° from face to face in the pyritohedral way (the long diagonal is the cube-face line under the
dodecahedron edge of Euclid's roof). DICTO's golden rhombus (earlier tonight) appears here on every face of the cube.
Render (DICTO "render the cube with the golden rhombi"): renders/rhombi.html, figures/cube-golden-rhombi.png, reading folder
cube-golden-rhombi-1612-0855.pdf: the cube (green) with the 12 A bases in gold (6 golden rhombi), and the same cube in the 2/3
dodecahedron (each rhombus under a roof ridge). Looked at: rhombi turn by 90° face to face.

## "So 60 Scutoid-Frusta with golden rhombi faces" (DICTO 16 Dec; scripts/outer_sf.py, float)
The OUTER parts (D piece minus its core), with the cube face as one end:
- 12 (over the A cores): convex, simple, 8 faces (4 triangles, 4 hexagons), 12 vertices: convex SCUTOID-FRUSTA of type 3-6-3 (small end
  = half a golden rhombus on the cube, large end a hexagon, 3 Y-corners; octahedra, not heptahedra). They are mirror images in pairs
  across the coordinate planes (the rhombus's short diagonal lies in one), so 6 pairs, each pair standing on a whole golden rhombus.
- 24 (over the B cores): convex, 8 faces (4 triangles, 2 pentagons, 2 hexagons), 11 vertices, NOT simple (a four-edged corner at the
  cube corner): Scutoid-Frusta of the general tier, type 3-6-2.
- 24 (over the C cores, bent over a cube edge): not convex.
So partly yes: 12 + 24 of the 60 are Scutoid-Frusta standing on the cube, the 12 on golden-rhombus halves. Exact check to do.

## ALL FIVE IN ONE 4D SHADOW: the 600-cell seen from a vertex (DICTO 16 Dec: "building from the basis of Cleo-Icos inside the
## icosahedron ... projecting lines outwards and cutting inwards, also bearing in mind higher dimensional shadows";
## scripts/cell600_layers.py, exact over Q(√5), FINAL ok; results/cell600_layers_2026-12-16.txt)
The 120 vertices of the 600-cell (radius 1) in slices w = const from a vertex, with the share of ONE of its five inscribed 24-cells:
  w = 1: a point | w = φ/2: ICOSAHEDRON (12) | w = 1/2: DODECAHEDRON (20) ⊃ CUBE (8, the 24-cell) ⊃ TETRAHEDRON (4, one 16-cell half)
  | w = 1/(2φ): icosahedron (12) | w = 0: icosidodecahedron (30) ⊃ OCTAHEDRON (6, the 24-cell) | then the same mirrored to w = −1.
(The tetrahedron is printed as "4 points, degree 3": four mutually equidistant points.) Radii of the slices: icosahedron 0.5878,
dodecahedron + cube + tetrahedron 0.8660, icosahedron 0.9511 (= φ × 0.5878), icosidodecahedron + octahedron 1.
So ONE 4D figure, cast as a shadow along a vertex axis, holds all five Platonic solids as concentric shells, and the w = 1/2 shell is
exactly EUCLID'S CUBE IN THE DODECAHEDRON (the roof relation), with the tetrahedron on alternate cube corners: the five 24-cells give the
five cubes of the dodecahedron (the compound of five cubes) — classical (Coxeter, Regular Polytopes; to cite exactly), recomputed here.
The innermost shell is the icosahedron: DICTO's "basis of Cleo-Icos inside the icosahedron" (20 I pieces build it: the icosahedron body, pitted) is
the core of this shadow; "projecting outwards" = the next shells (dodecahedron with cube and tetrahedron, larger icosahedron,
icosidodecahedron with octahedron); "cutting inwards" = the nesting chain inside each shell (as with the 60 D pieces above).
Next (lead): build the shadow's shells from pieces: Cleo-Icos core; D pieces for the dodecahedron shell (its cube and tetrahedron cut
from them as above); the gap between consecutive shells as pieces (Dehn of each gap from the shells' invariants).
Render (DICTO "render the 600-cell shells with the five solids"): renders/s600.html (+ gen600.py, shot600.mjs), figures/
cell600-shells-five-solids.png, reading folder cell600-shells-five-solids-1612-0906.pdf. Six panels: inner icosahedron; dodecahedron with
Euclid's cube and tetrahedron; the larger icosahedron around the dodecahedron; icosidodecahedron with the octahedron; all shells;
the five solids alone at their shell sizes. Looked at. NOTE: in the shadow the shells are CONCENTRIC, not a single chain: the inner
icosahedron (radius 0.588) is inside the dodecahedron but overlaps the tetrahedron (inradius 0.289) and the cube.

## The shells built from pieces: the 600-cell's own cells (DICTO 16 Dec: "keep going, build the shells from pieces";
## scripts/cell600_cells.py, FINAL ok; results/cell600_cells_2026-12-16.txt; float, volumes to 1e-9)
The shadow (the icosidodecahedron of radius 1) is TILED by the orthogonal projections of the 270 cells of the 600-cell facing the vertex
(sum of projected volumes 3.530057 = the icosidodecahedron's; the 60 equator cells project flat). The tiles come in SEVEN layers, each
layer ONE tetrahedron shape (corners on the slices: apex, I, D, I* (larger icosahedron), ID):
  1. apex + I + I + I: 20 (vol 0.025751) — centre + an icosahedron face: exactly the CLEO-ICOS cells (cut at 1/3: the 20 Cleo-Icos);
  2. I I I D: 20 (0.021994);  3. I I D D: 30 (0.019672);  4. I D D I*: 60 (0.015915);  5. D D I* ID: 60 (0.009836);
  6. D I* ID ID: 60 (0.006079);  7. D ID ID ID: 20 (0.003757).   (20 + 20 + 30 + 60 + 60 + 60 + 20 = 270)
So the shells between the slices are built from seven kinds of tetrahedra, the core from the 20 Cleo-Icos cells: DICTO's "basis of
Cleo-Icos inside the icosahedron", "projecting outwards" layer by layer. Each tile has its DICTO cut (a 7-XVII heptahedron, Dehn 0)
plus three corners; seven tile shapes give seven heptahedra. Next: the exact shapes (edge lengths in Q(√5)), each tile's Dehn ray,
and whether the cut corners of neighbouring tiles fit together into pieces again (as the pits did in the pitted bodies).

## Crossover as a construction aid (DICTO 16 Dec: "could the crossover aid construction rather than hinder";
## scripts/crossover_cells.py on compute-host, results/crossover_cells_2026-12-16.txt; float, NOT YET CONTROLLED)
The five concentric solids of the 600-cell shadow cut by all 74 of their face planes: 2153 cells in the hull, 1265 inside the union,
95 distinct cell shapes (mirrors together). Per solid: I 5 cells (2 shapes), D 1079 (83), C 341 (30), T 61 (8), O 661 (49).
So the crossover DOES give one common block set for all five (each solid is a union of cells), but a large one: 95 shapes, far
above the Dehn floor of 4. WARNING: the icosahedron count (5 cells) does not fit its symmetry; membership is by cell centroid only and
the volume control (cells of each solid summing to its volume) is not yet in the script. Treat these numbers as unchecked until the
control is added and passes.

## EXACT: the cube from the 60 D cores and its golden rhombi (16 Dec; scripts/cores_exact.py, own Q(√5) arithmetic, FINAL ok;
## results/cores_exact_2026-12-16.txt) — DICTO decision 16 Dec: exact checks in gaps, for the paper
Cube |x_i| <= 2/3 inside the dodecahedron (vertices (±1,±1,±1), cyclic (0, ±1/φ, ±φ)); core = D piece ∩ cube. Exact volumes:
  A: 12 x 8(√5 − 2)/81 (0.023315);  B: 24 x 4(3 − √5)/81 (0.037725);  C: 24 x 4/81 (0.049383);
  sum = 64/27 = the cube's volume EXACTLY (control passed).
Each face carries exactly the golden rhombus with vertices (±1/φ, 0), (0, ±1/φ²) (half-edge units); long diagonal along y on the
x-faces, along z on the y-faces, along x on the z-faces: the cyclic (pyritohedral) turn. The float values recorded earlier are confirmed.
Still to make exact: the outer parts as Scutoid-Frusta (outer_sf.py is float).

## Sources for the paper (gap reading, 16 Dec)
- Sydler, Conditions nécessaires et suffisantes pour l'équivalence des polyèdres de l'espace euclidien à trois dimensions,
  Comment. Math. Helv. 40 (1965) 43-80, doi:10.1007/BF02564364 (bibliography confirmed by search; full text NOT yet read: try
  e-periodica (CMH back issues free) or Jessen, Math. Scand. 22 (1968) "The algebra of polyhedra and the Dehn-Sydler theorem").
  Encyclopedia of Mathematics "Sydler theorem" page: HTTP 502 on 16 Dec, retry.
- Debrunner: not yet located.
