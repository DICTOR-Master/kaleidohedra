# A cube from one heptahedron type (29 Dec 2026)

DICTO, 29 Dec 2026: "are we building the cube in the optimal way? could there be another structure of heptahedra that does parallel
something in the real world?!" then "try but only use structures where there is only one heptahedra type to build the cube".
The question and the one-type rule are DICTO's; checks with Claude (Anthropic).

PURPOSE: list the builds of a cube in which every piece is the same DICTO heptahedron (#126: a tetrahedron cut at three corners by a
third, one corner kept), say for each whether mirror images are needed, whether the cube is filled or has pits, which points the
corners make, the exact symmetry groups, the crystal with the same points, and the counts; prove where a candidate cannot be one type;
and say which build is the best. It also takes up the parked question "heptahedra on the cube's outside"
(studies/2026-12-10-platonic-flat-outside).

Known before: every piece is half of a slanted box, its pair cell (#126 Proposition 3); two octahedron pieces make a cube and the
octahedron's build grown for ever is the cube grid with every cube in two halves (#126; the 10 Dec study); the sites of that grid are
the α-ReO3 points, and #126's own cube build (24 cones) carries three site sets and no crystal (pyramids study, "Crystal parallels").
New here: the complete list for the cuts treated, the proofs that only the octahedron piece closes a cube, the two divisions of the
cube grid with their groups, the best division (all 48 symmetries at every even size), the 12-cone and 48-cone builds as single
lattices (body-centred cubic, simple cubic), and the answer to the parked question for pieces of one size.

Script scripts/cube_one_type.py, log results/cube-one-type.log: FINAL ok, 66 of 66 checks, about 20 seconds, exact arithmetic (whole
numbers and fractions; lengths enter as squares). It reuses the exact symmetry-group finder and the piece frame of
studies/2026-12-29-heptahedra-pyramids/scripts/crystal_parallels.py. Counts: results/counts.json. OEIS search: scripts/oeis_search.py,
results/oeis_summary.txt (50 searches, no errors).

## Verdict

1. The best one-type cube is DICTO's octahedron piece, two to a small cube (candidate (a)). It is the only candidate that fills the
   cube with no pits, at every size; it needs no mirror images; its sites are a real crystal's points (α-ReO3; cubic perovskite with
   the hexagon centres); cut towards the body-centred points it keeps all 48 symmetries of the cube at every even size and grows
   layer by layer without moving a piece.
2. The present cube build (#126, 24 cones) is one type without mirror images and keeps all 48 symmetries, but it has pits (8/9
   filled) at every stage, three lattices with seams on the 12 edges, and no crystal.
3. The 12-cone build (two triangles to a face) is one type without mirror images, and its tips and cut corners form ONE lattice
   across every wall: the body-centred cubic lattice (tungsten, iron). It has pits, at most 24 of the 48 symmetries, and its other
   sites split into four sets.
4. Cuts into path tetrahedra (6 of Kuhn, or 48) are one type only with mirror images (half left, half right).
5. Five tetrahedra: never one type.
6. Heptahedra on the outside of the #126 cube (the parked question), pieces of the one size: impossible. No piece fits a pit, and
   no stage of the growth is a flat cube.

| build | pieces | one type | mirror images | cube filled | tips and cut corners | all sites | symmetry kept |
|---|---|---|---|---|---|---|---|
| (a) octahedron piece, two to a cube | 2n³ | yes | no | yes, every n | simple cubic lattice (α-Po) | α-ReO3; + hexagon centres: perovskite | 48 for even n (division 2); 12 for odd n |
| (b) 5 tetrahedra | 5 | NO (proved) | – | 8/9 | – | – | – |
| (b) 6 path tetrahedra (Kuhn) | 6 | yes | yes, 3 + 3 | 8/9 | simple cubic | P4₂/mmc, 2a + 2c: no entry | at most 12 |
| (c) 12 cones | 12 (d+1)(d+2)(2d+3)/6 | yes | no | 8/9, pits | body-centred cubic (W), one lattice | 4 sets (each R-3m): no entry | at most 24 |
| (d) 24 cones, centre kept (#126) | 24 (d+1)(d+2)(2d+3)/6 | yes | no | 8/9, pits | 3 tetragonal lattices, 12 seams | 3 sets (each P4/mmm): no entry | 48 |
| (d) 24 cones, face centre kept | 24 | yes | no | 8/9, pits | tetragonal, box 1 × √2 × √2 | ReO3 pressed to c/a = 1/√2: no entry | 48 |
| (d) 24 cones, cube corner kept | 24 | yes | no (one hand can be chosen) | 8/9, pits | tetragonal | P4/mmm | at most 24 |
| 48 path tetrahedra, centre kept | 48 (d+1)(d+2)(2d+3)/6 | yes | yes, 24 + 24 | 8/9, pits | simple cubic, one lattice | 6 sets (each P4₂/mmc) | 48 |

Counts with d are for the build grown to depth d with its windows filled (#126 Theorem 7). "No entry": no structure of AFLOW Part 1
has these positions (the comparisons are listed below).

## Terms and two facts used throughout

A piece H(T, O) is the tetrahedron T with corner O kept and the other three corners cut by a third. Steps aᵢ = (2/3)(Xᵢ − O). The
pair cell is the slanted box on a₁, a₂, a₃: the piece and its point reflection fill it (#126 Proposition 3, Corollary 2). Sites =
corners of the pieces and the midpoints of their three long edges, as in the pyramids study.

Lemma A (one type). H(T, O) and H(T′, O′) are congruent exactly when a congruence takes T to T′ and O to O′. Proof: the piece has
one hexagon; its plane and the planes of the three pentagons bound T, and O is the corner opposite the hexagon; so the piece gives
back (T, O). ∎ So "one type" = all the tetrahedra congruent with the kept corners matching, and "no mirror images" = the congruences
can all be chosen as turns. The script decides this from the six squared edges and the hand. Controls: the three pieces of the one
tetrahedron (centre, face centre, edge) have three different sets of corner distances (rejected); a moved copy is recognised.

The 8/9 law. A piece is 8/9 of its tetrahedron. So a cube cut into tetrahedra, each then cut at three corners, is never filled:
the candidates (b), (c), (d) all have pits, one ninth of the cube. A cube can be filled by heptahedra only when pieces pair up.

## (a) The octahedron piece: two make a cube

Proved exactly (script): with the octahedron's corners at 3/2 on the axes, the piece from the centre to a face has steps
a₁, a₂, a₃ = the unit vectors, and equals the unit cube cut by x + y + z ≤ 3/2 (the same 10 corners). Its point reflection in the
cube centre is the other half x + y + z ≥ 3/2. The two meet only in the hexagon, which is regular, has the cube centre as its
centre and is square to the body diagonal from the tip (0,0,0) to (1,1,1). Control: cut at x + y + z ≤ 1 the halves are not point
reflections of each other. The piece has a mirror, so its point reflection is the piece itself turned: no mirror images.

Theorem B (two pieces). If a cube is made of two DICTO heptahedra of any kind, they are two octahedron pieces cut across a body
diagonal. Proof: two convex solids filling a cube are parted by a plane. Each needs 7 faces, so the plane crosses all six faces of
the cube and the section is the hexagon of both. The three pentagons of a piece meet at its kept corner O and lie in three faces
of the cube, so O is a cube corner and the faces of T at O are the cube's. The three triangles lie in the three opposite faces, so
(2/3)|Xᵢ − O| is the cube edge for each i: T has three equal legs at right angles at O. ∎ One piece cannot be a cube (7 faces), so
two is the least number, and the shape is forced. A cube has four body diagonals: four ways.

Theorem C (which pair cells are cubes, which builds of whole cells are cubes). (i) The pair cell of H(T, O) is a cube exactly when
the three edges of T at O are equal and at right angles: the octahedron piece (the cube's own corner tetrahedron, kept at the cube
corner). (ii) A cube is a union of whole cells of one lattice tiling of #126 Corollary 2 exactly when the three edges at O are at
right angles and their lengths are in whole-number ratio p : q : r. Proof of (ii): each face of the cube is covered by faces of
cells, so each of the cube's three face directions is one of the three face directions of the cell; then the cell is a box with
edges along the cube's, and the cube edge is a whole number of each cell edge. ∎
So there is a family of one-type cubes without pits: three right angles at the kept corner, legs p : q : r, cube edge a multiple of
lcm(p, q, r) cell units. When p, q, r are all different the piece has no mirror and its point reflection is its mirror image, so
mirror images are needed; with two legs equal they are not. Only 1 : 1 : 1 has sites of cubic symmetry (script: 1 : 1 : 2 gives
P4/mmm, 1 : 2 : 3 gives Pmmm). Among all the candidates of (b), (c), (d) and the 48 (every one-type choice of kept corners,
table below) no pair cell is a cube, and one is a box: the 24-cone piece kept at the face centre, 1 × √2 × √2.
(iii) No cube is a union of boxes 1 × √2 × √2 with edges along the cube's edges. Proof: for a rule f on lengths that is additive
and takes fractions out, f(x) f(y) f(z) adds up when a box is cut into boxes with parallel edges. If the cube edge L is not a
fraction times √2, take f(√2) = 0, f(L) = 1: every brick gives 0, the cube 1. If L = q√2, take f(1) = 0, f(√2) = 1: every brick
has an edge 1 and gives 0, the cube q³. ∎

Sites (n³ small cubes, any choice of diagonals): all corners and all edge midpoints of the grid, (n+1)³ + 3n(n+1)² = (n+1)²(4n+1).
Group of the sites: Pm-3m (No. 221), 1 + 3 to a cube. They are literally the AFLOW α-ReO3 positions (Re 1a = tips and cut corners,
O 3d = hexagon corners and long-edge sites; Cu3N and WO3 have this structure, as noted in the pyramids study); with the hexagon centres, cubic perovskite
after the shift (1/2,1/2,1/2) (Ti = tips and cut corners, O = edge midpoints, Ca = hexagon centres). Tips and cut corners alone: the
simple cubic lattice (α-Po). Controls: Cu3Au rejected; ReO3 found again in a shifted copy.

The division (which diagonal in which cube) is free: 4 choices in each small cube. Two divisions stand out.
- Division 1, the same diagonal everywhere (#126 Corollary 2): R-3m (No. 166). The cube of edge n keeps 12 of its 48 symmetries.
- Division 2, each cube cut across the diagonal from its all-even corner to its all-odd corner, so that 8 tips meet at every
  body-centred point (round each a truncated octahedron of 8 pieces): Im-3m (No. 229), to a primitive cell 1 tip (site m-3m), 3 cut
  corners (4/mmm), 6 hexagon corners (-42m), 6 long-edge sites (4mm), 8 pieces. Every site has one kind. Tips = the body-centred
  cubic points (W); tips + cut corners = the AFLOW high-pressure H3S positions (S 2a, H 6b). This is the octahedron's build of #126
  grown for ever (10 Dec study). No division can do better: a symmetry of a division is a symmetry of the sites (Pm-3m), and no
  division has all of Pm-3m (the quarter turn about an axis through the centre of a small cube moves its diagonal); Im-3m is half
  of Pm-3m.
- A cube of even edge 2m about a body-centred point, division 2: all 48 symmetries (checked m = 1, 2, 3). A cube of odd edge keeps
  at most 12 in any division, because its middle small cube is cut across one diagonal (proved by that remark); division 1 and
  division 2 reach 12.
- Number of divisions of the cube of edge 2m with all 48 symmetries: 2^(m(m²−1)/3) = 1, 4, 256, 2²⁰, 2⁴⁰. Proof: a small cube on
  no mirror plane is free (4 diagonals, C(m,3) such classes in the 48th part); on one mirror plane it has 2 (m(m−1) classes); on a
  body diagonal 1. Checked by listing orbits for m = 1..5 and, for edge 2, by trying all 4⁸ divisions (one survives: division 2).
- Growth by layers (division 2): the cube of edge 2m − 2 sits inside the cube of edge 2m with the same pieces (checked m = 1..4);
  layer m adds 16(3m² − 3m + 1) pieces = 16, 112, 304, 592.

Counts (script, n = 1..12; pieces and sites proved, corners fitted and checked on all 12):
| | pieces | corners | sites |
|---|---|---|---|
| division 1, edge n | 2n³ = 2, 16, 54, 128, 250 | 4n³ + 9n² + 1 = 14, 69, 190, 401, 726 | (n+1)²(4n+1) = 20, 81, 208, 425, 756 |
| division 2 from a corner, edge n | 2n³ | (5n³ + 12n² + 6n + 2)/2 for even n, (5n³ + 12n² + 9n + 2)/2 for odd n = 14, 51, 136, 269, 486 | the same |
| division 2, edge 2m about a body-centred point | 16m³ = 16, 128, 432, 1024 | 20m³ + 24m² + 6m + 1 = 51, 269, 775, 1689 | (2m+1)²(8m+1) = 81, 425, 1225, 2673 |
OEIS: 2n³ is A033431; (n+1)²(4n+1) is A103532 (the number of divisors of 240ⁿ; the same numbers, another meaning); the corner
counts, 16m³ from its first term, the layer counts and 1, 4, 256, 2²⁰ gave no hits.

## (b) The cube cut into tetrahedra with corners at its corners: complete list

There are 58 tetrahedra with corners at cube corners. Exhaustive search (exact separating-plane test): 182 cuts of the cube into
them, in 10 classes under the 48 symmetries. Control: those that meet face to face are 74, in 6 classes, the count of
triangulations of the cube that I know from the literature (De Loera, Rambau, Santos, Triangulations, 2010; not read for this study).
- 5 tetrahedra (1 regular + 4 corner; 2 cuts): NEVER one type, because the regular one has twice the volume of a corner one, and
  congruent pieces come from congruent tetrahedra (Lemma A). Its parts are familiar: the corner tetrahedron kept at the cube corner
  is the octahedron piece (scale 2/3), the regular one gives the regular piece of #126 Theorem 1 (the MgCu2 piece).
- 6 tetrahedra, nine classes: exactly two have six congruent tetrahedra, both made of path tetrahedra (corners 0, e₁, e₁+e₂,
  e₁+e₂+e₃ up to symmetry): the six round a body diagonal, 3 left + 3 right, face to face (4 cuts; Freudenthal 1942, Kuhn 1960),
  and a class of 12 cuts with 2 of one hand and 4 of the other, not face to face. The other seven classes mix corner, path and
  slanted tetrahedra.
- So no cut of the cube with corners at its corners gives one type without mirror images (proved by the list): a path tetrahedron
  has no mirror (turning it end for end is a rotation, checked), and no class has six of one hand.
- One-type choices in the two path classes: keep an end of the path, or keep a middle point. Both: pair cell slanted, lattice of
  tips and cut corners simple cubic, sites with only tetragonal symmetry.
Path tetrahedra are the right-angled case of Hill's tetrahedra (Hill 1895), as the standard account has it (0 ≤ c₁ ≤ c₂ ≤ c₃ ≤ 1 on
three equal edges at right angles); Hill's, Freudenthal's and Kuhn's papers were not read for this study.

## (c), (d) and the 48: cuts through the centre

One chain of cuts: each Kuhn path tetrahedron halves through the cube centre into two 12-cone tetrahedra (centre + half a face);
each of those halves into two 24-cone tetrahedra (centre, face centre, edge: #126's); each of those into two path tetrahedra of half
size (centre, face centre, edge midpoint, corner): 6 → 12 → 24 → 48 (seen directly from the corners; not in the script).
Cuts with other extra points were not treated.

Every one-type choice of kept corners (script; cube edge 3, steps a in thirds of the edge):
| cut | kept corner | mirror images | pair cell | lattice of tips and cut corners | sites | lattice tiling | pits in one cube (cut corners; a piece = 24) |
|---|---|---|---|---|---|---|---|
| 6 path (Kuhn) | an end of the path | needed | slanted | simple cubic | P4₂/mmc, 2a + 2c | P-1 | 2, 6 |
| 6 path (Kuhn) | a middle point | needed | slanted | simple cubic | P4₂/mmc, 2a + 2c | P-1 | 2, 6 |
| (c) 12 cones | the centre | no | slanted (the body-centred cubic primitive cell) | body-centred cubic | R-3m | C2/m | 3, 6 |
| (c) 12 cones | right-angled corner of the face triangle | no | slanted | body-centred cubic | R-3m | C2/m | 6, 12 |
| (c) 12 cones | an acute corner of the face triangle | no (one hand can be chosen) | slanted | body-centred cubic | R-3m | P-1 | 3, 12 |
| (d) 24 cones | the centre (#126) | no | slanted | tetragonal, c/a = 1/√2 | P4/mmm: 1a, 1b, 2e | C2/m | 4, 6 |
| (d) 24 cones | the face centre | no | box 1 × √2 × √2 | tetragonal, c/a = 1/√2 | P4/mmm: 1a, 1b, 2f (ReO3 pressed) | C2/m | 6, 24 |
| (d) 24 cones | a cube corner | no (one hand can be chosen) | slanted | tetragonal | P4/mmm | P-1 | 3, 4, 24 |
| 48 path | an end (centre or cube corner) | needed, 24 + 24 | slanted | simple cubic | P4₂/mmc, 2a + 2c | P-1 | 4, 6, 8 |
| 48 path | a middle point (face centre or edge midpoint) | needed, 24 + 24 | slanted | simple cubic | P4₂/mmc, 2a + 2c | P-1 | 4, 6, 48 |
"Symmetry kept" in the first table: the cut's own symmetries that also keep the kept corners (a tetrahedron's mirror must not move
its kept corner; the Kuhn cut has 12, from its class of 4 cuts). "Lattice tiling" = the piece and its point reflection on the lattice of its steps (#126 Corollary 2); for a piece without mirror
that tiling itself uses both hands (P-1). The pit column is for one representative choice where a tetrahedron offers two corners
of the same kind. "P4₂/mmc, 2a + 2c": the finder gives 16 maps to a cell and two orbits of 2 with site symmetry mmm; the set is
then matched to the positions 2a + 2c of No. 131 with c = a, and the generators of that group keep it.

(c) 12 cones. The 64 choices of face diagonals fall into 7 classes with symmetry orders 2, 4, 4, 8, 12, 12, 24; none keeps all 48.
The best (order 24) has the six diagonals as the edges of an inscribed regular tetrahedron. The 12 tetrahedra are congruent by turns
for every choice, and the piece has a mirror. Steps a = (±1, ±1, ±1): the pair cell is the primitive cell of the body-centred cubic
lattice, the same cell as that of #126's tetrahedron piece but cut across another diagonal (squared diagonal 11 against 3, edges 3).
Build from the centre: ONE lattice across all 18 walls, no seams (against 3 lattices and 12 seams for the 24 cones). Tips and cut
corners are therefore the points of one body-centred cubic lattice (AFLOW W, A2). The other sites are quarter points (positions 8c
of Im-3m); each cone has three of their four kinds, so there are four site sets, 3 cones each. No AFLOW Part 1 label of No. 229 is
2a + 8c alone, and none of the 11 labels of No. 166 has a position of site symmetry 2/m: no entry. The counts do not depend on the
choice of diagonals (checked).

(d) 24 cones. Centre kept: #126's build; 3 lattices, seams on the 12 edges, 3 site sets of 8 cones (as in the pyramids study). Face
centre kept: the pair cell is a box, 1 × √2 × √2, so the sites are the ReO3 positions in a cell pressed to c/a = 1/√2 exactly; not
cubic, and by Theorem C (iii) these boxes never make a cube. Neither site set is the CuTi3 or the CaCuO2 positions (the AFLOW Part 1
entries of No. 123 with four positions; control: CaCuO2 found in a shifted copy). With the face centre or a cube corner kept there are
6 or 8 kept points instead of one centre, so there is no shell growth from one point (#126 Theorem 7 needs one); only the centre-kept
builds grow in shells.

The 48. One lattice across all 72 walls: the simple cubic lattice. Six site sets of 8 cones; all sites lie on the simple cubic
lattice of half the edge. Mirror images needed (24 left + 24 right). The one Part 1 entry of No. 131, PtS (2c + 2e), is rejected.

Counts of the builds from the centre, depth d = 0..5 (script; formulas fitted to all six values):
| build | pieces, open | pieces, windows filled | corners, open | corners, filled | sites, filled |
|---|---|---|---|---|---|
| 12 cones | 12, 48, 120, 240, 420, 672 | 12, 60, 168, 360, 660, 1092 | 8d³+45d²+81d+45 = 45, 179, 451, 909 | 8d³+51d²+87d+45 = 45, 191, 487, 981 | 8d³+51d²+95d+53 = 53, 207, 511, 1013 |
| 24 cones (#126) | 24, 96, 240, 480, 840, 1344 | 24, 120, 336, 720, 1320, 2184 | 16d³+90d²+160d+87 = 87, 353, 895, 1809 | 16d³+102d²+172d+87 = 87, 377, 967, 1953 | 16d³+102d²+186d+101 = 101, 405, 1009, 2009 |
| 48 cones | 48, 192, 480, 960, 1680, 2688 | 48, 240, 672, 1440, 2640, 4368 | 32d³+180d²+318d+171 = 171, 701, 1783, 3609 | 32d³+204d²+342d+171 = 171, 749, 1927, 3897 | 32d³+204d²+368d+197 = 197, 801, 2005, 4001 |
Pieces are 12, 24, 48 times the tetrahedral numbers (open) and the square pyramidal numbers (filled), by #126 Theorem 7. OEIS: the
piece counts are there under other meanings (A280058, A300758; A272871, A069074; A181773); the corner and site counts gave no hits.
New counts are recorded here only; nothing was submitted.

Lemma D (no flat stage). In a build from the centre with its windows filled, no scaled copy of the parent about the centre is a
union of whole pieces, at any depth, for any parent. Proof in the frame of one cone (#126 Theorem 7): the parent scaled is bounded
there by the plane s₁ + s₂ + s₃ = c, c > 0. The growth piece at cell n fills the cell n + cube from sum |n| up to |n| + 3/2. Let m
be the whole number with m < c ≤ m + 1. Then m < c < m + 3/2, so the plane passes through the inside of every growth piece with
|n| = m. If the build has depth below m those pieces are missing, and then the cells with |n| = m, which the scaled parent
enters, are empty. ∎ (Script: c = 1/4 .. 6 in quarters; control: the planes s₁ = whole number cut no piece.) So (c), (d) and the 48 never close into a flat cube.

## (e) Heptahedra on the cube's outside (the parked question of 10 Dec)

The 10 Dec study left open whether the pits of the #126 cube can be filled with heptahedra of other sizes, and DICTO parked it
("the cube builds itself at any scale without heptahedra"). Under the one-type rule (all pieces one size) it is now closed:
- No piece fits a pit. A piece has the volume of 24 cut corners; the 6 face pits hold 4 (1/6 of a piece) and the 8 corner pits 6
  (1/4), exact, as in the 10 Dec study.
- Growing outward (the shells and windows of #126 Theorem 7) covers the pits but never gives a flat cube (Lemma D).
- For the other candidates the largest pits are at the centre: 24 cut corners for the 24 cones kept at face centres (exactly the
  cube of a third of the edge, volume of one piece; a cube is not a heptahedron) and 48 for the 48 kept at middle points (the same
  small cube, volume of two pieces; by Theorem B only two octahedron pieces make a cube, a second type).
- The flat cube of one piece type does exist, by another road: (a).
Still parked: pits filled by heptahedra of other sizes (several sizes are not one type).
Suggested concordance note for the parked row: "one size: closed 29 Dec (studies/2026-12-29-cube-one-heptahedron); other sizes:
parked as before".

## Which is optimal

| test | (a) octahedron piece | (c) 12 cones | (d) 24 cones, #126 | Kuhn 6 / the 48 |
|---|---|---|---|---|
| one type | yes | yes | yes | yes |
| no mirror images | yes | yes | yes | no |
| cube filled, flat outside | yes, every size | no (8/9) | no (8/9) | no (8/9) |
| crystal with the same points | α-ReO3, perovskite; division 2: W, H3S | tips and cut corners: W (body-centred cubic) | none | tips and cut corners: α-Po (simple cubic) |
| symmetry kept | 48 (even edge), 12 (odd) | at most 24 | 48 | 48 (the 48), at most 12 (Kuhn) |
| grows layer by layer, pieces stay | yes | yes (shells) | yes (shells) | the 48: yes (shells) |
So the cube is best built from its dual's piece: the octahedron piece, two to a small cube, cut towards the body-centred points.
The present 24-cone build stays the cube's own build (pieces cut from the cube's own centre tetrahedra), with its pits.

## Sources, obstacles, what is not proved

Structure data: Mehl, Hicks, Toher, Levy, Hanson, Hart, Curtarolo, The AFLOW Library of Crystallographic Prototypes: Part 1,
Comput. Mater. Sci. 136 (2017) S1–S828, arXiv:1607.02532 (read as text for this study): entries α-Po (A_cP1_221_a), α-ReO3
(A3B_cP4_221_d_a), cubic perovskite (AB3C_cP5_221_a_c_b), Cu3Au (AB3_cP4_221_a_c), W (A_cI2_229_a), high-pressure H3S
(A3B_cI8_229_b_a), CuTi3, CaCuO2 (No. 123), PtS (AB_tP4_131_c_e), and the label lists of Nos. 166 and 229. Only Part 1 was compared.
Obstacles: aflow.org did not answer (the arXiv text was used). The group finder names no screw groups, so P4₂/mmc was settled by
matching the positions and checking the generators by hand in the script.
Not proved, not treated:
- A cube from one heptahedron type whose pieces do not pair into cells of one lattice tiling (or, for the box 1 × √2 × √2, into
  boxes along the cube's edges). Obstacle: it needs an exact placement search, a heavy job that was not run. Theorem B settles two
  pieces.
- Cuts of the cube with extra points other than the 12, 24 and 48, and a cut into path tetrahedra of one hand using extra points.
- The corner-count formulas are fitted to the computed values (n = 1..12, d = 0..5), not proved for all sizes.
- The pit column of the table is for one representative choice of kept corners.
