# The DICTO-Heptahedra networks: lattice, sectors, seams (14 Dec 2026)

With Claude (Anthropic). Computation on the compute host. DICTO 14 Dec: the networks "fill space infinitely but are subtly
different to each other because of parent solid. Are they similar to or equivalent to lattices ... spherical lattices perhaps as the
longest lines always point to or away from epicentres ... is it possible that other families of solids exist within the networks?"

**Known, new, question.** Known: #126 Theorem 7 and #130 Proposition 3 (the shell build over the cones of any convex solid fills
space; cone part in Lean). New here: what that build is, as a lattice. Question: are the networks lattices, and what makes the five
differ?

## Results (scripts/frames.py, scripts/seams.py, depth 3, FINAL ok; numeric 1e-9, exact form to follow)

1. **Each sector is the cube grid.** In a cone (O, X, Y, Z) take the frame a = (2/3)(X − O), b, c likewise. Every network piece
   is a unit cube of the positive octant cut by its hexagonal plane u + v + w = s + 3/2 (s = the cube's corner sum): the DICTO
   Heptahedron is the lower half, the window piece the upper half. Checked on all 1140 + 380 + 456 + 76 + 152 pieces of the
   shell build (D, I, C, T, O): every one is such a half-cube (#126's half-cube form, Lean M1, here per cone).
2. **Concentric shells of the parent.** The hexagonal planes are parallel to the parent's faces: the hexagons of corner sum s lie
   on the parent scaled by 1 + 2s/3, the grid points of sum d on the parent scaled by 2d/3, forming the frequency-d subdivision
   of its faces. Scale 1 for the icosahedron: 20 hexagons round 12 pentagonal pits (DICTO's twenty-hexagon sphere).
3. **Walls meet face to face.** Neighbouring cones share two corners, hence two frame vectors; on the wall both sides show the
   same squares cut by the same lines (all 174 walls checked).
4. **The longest lines** are the grid lines: straight lines of edges parallel to a sector's corner rays. Those through the
   centre (the spines) are the lines where sectors meet. Elsewhere the lines are parallel to the spines, not through the centre.
5. **Seams: what differs between the five** (scripts/seams.py). Wall between (O,X,Y,Z) and (O,X,Y,Z'): the grid continues iff
   Z' = −Z + pX + qY with p, q whole numbers; the hexagonal planes bend unless both cones lie over one flat face.

   | parent | sectors | walls where the grid continues | walls where the grid breaks | bend of the hexagonal planes |
   |---|---|---|---|---|
   | tetrahedron | 4 | all 6 | none | 109.47° at every wall (arccos(−1/3); corrected 14 Dec, the first exact run took abs(cos)) |
   | octahedron | 8 | all 12 | none | 70.53° at every wall |
   | cube | 24 cones = 6 face sectors | 24 (inside faces, flat) | 12 (cube edges) | 90° at the edges |
   | icosahedron | 20 | none | all 30 | 41.81° at every wall |
   | dodecahedron | 60 cones, 12 faces | none | 60 inside faces (flat) + 30 edges | 63.43° at the edges |

   So: **T and O carry one lattice of points** (O also one grid of cells: Z' = −Z, the cells continue; T's cells shear at every
   wall), cut in 4 or 8 directions by sector. **C** is six lattice
   regions (one pyramid per face) joined at the 12 edges. **I** is twenty lattice sectors, all walls seams: a twinned lattice
   (like the 20 fcc tetrahedra of an icosahedral twinned particle; prior art to check). **D** breaks its grid even inside a face
   (the pentagon is golden, not a lattice), with flat planes there: 60 sectors.

Answer to the question: none of the networks is one periodic tiling (the hexagonal cuts change direction from sector to sector);
T and O carry one lattice of points; C, I, D are twinned lattices, the parent fixing the number of sectors, where the grid breaks,
and the bend.

## Exact seams (scripts/seams_exact.py, sympy in Q(√5), one wall per kind, FINAL ok)

Z + Z' = pX + qY: tetrahedron (p, q) = (−1, −1), octahedron (0, 0), cube in-face (2, 0): whole numbers, the grid continues;
cube edge (1/2, 1/2), icosahedron (1/φ, 1/φ), dodecahedron in-face (5/2 − √5/2, 1/φ), dodecahedron edge (1/2 + √5/10, twice):
the grid breaks. cos(bend) = 1/3 (T, O), 0 (cube edge), √5/3 (I), 1/√5 (D edge), 1 (in-face walls of C and D).

## Shell surfaces (scripts/shell_surfaces.py, s = 0..3, FINAL ok: Euler 2 every shell, every edge paired)

The shell at scale 1 + 2s/3 is cut into hexagons (real faces: heptahedron / window) and triangles (sections through pieces), the
kagome pattern on each face. Icosahedron: hexagons 20, 60, 120, 200 = 20 T(s+1); triangles 60, 140, 260, 420; 12 five-valent
vertices; hexagons share edges only across the icosahedron's edges (30(s+1) such edges). s = 0 is the truncated icosahedron with each
pentagon cut into five triangles (DICTO's twenty-hexagon sphere). For s >= 1 the hexagon count equals that of the Goldberg polyhedron
GP(s+1, 1) (T = s^2 + 3s + 3, hexagons 10(T − 1)), but the shells are not Goldberg polyhedra: within a face the hexagons are kept apart
by triangles, and the shells keep the full mirror symmetry while GP(s+1, 1) is chiral for s >= 1. The same holds per parent:
D 60 T(s+1) hexagons (12 five-valent and 20 six-valent vertices), C 24 T(s+1) (8 six-valent), T 4 T(s+1) (4 three-valent),
O 8 T(s+1) (all four-valent).

## Correction to scripts/frames.py (14 Dec, same day)

The first run used a half-cube with 7 of its 10 corners, and its "frame form" test compared a set with itself. Fixed: the half-cube
has 10 corners (origin, three of (1,0,0) type, six of (1,1/2,0) type); test (1) now compares every piece the layer2 rule builds,
corner for corner, with the half-cube of its cube in its cone's frame. Rerun: all five parents FINAL ok, walls face to face with the
full pieces.

## Mackay (prior art, item 2) and grid points (scripts/grid_points.py, FINAL ok)

Grid points per level d (distinct (2/3)(n1 X + n2 Y + n3 Z), sum d): icosahedron 1, 12, 42, 92, 162 = 10 d^2 + 2, totals 1, 13, 55,
147, 309: the shells of the Mackay icosahedron (A. L. Mackay, A dense non-crystallographic packing of equal spheres, Acta Cryst. 15
(1962) 916-918, doi:10.1107/S0365110X6200239X: sphere centres of successive shells on icosahedra, 20 slightly distorted fcc
tetrahedra round a common vertex; the same 20-tetrahedra structure as icosahedral twinned particles, Ino, J. Phys. Soc. Japan 27
(1969) 941-953; Marks 1984). So the icosahedron network is a tiling of all space by heptahedra and their windows whose corners'
grid is Mackay's packing: credit Mackay for the points and the shells; new here (as far as checked): the space-filling cells, the
seam classification for the five parents, the shell surfaces. Others: D 1, 32, 122, 272, 482 (30 d^2 + 2); C 1, 14, 50, 110, 194
(12 d^2 + 2); T 1, 4, 10, 20, 34 (2 d^2 + 2); O 1, 6, 18, 38, 66 (4 d^2 + 2). Searches (14 Dec): icosahedral twins (Wikipedia; Marks,
Phil. Mag. 1984), Mackay icosahedron, Goldberg polyhedra (classes, chirality), space-filling cones / twin boundaries / concentric
shells (nothing found), Mackay icosahedron as a space-filling cell tiling (nothing found). OEIS (14 Dec): all totals are known sequences, to credit, not claim: D A005904 (centred dodecahedral
numbers), I A005902 (centred icosahedral / cuboctahedral numbers), C A005917 (rhombic dodecahedral numbers), T A005894 (centred
tetrahedral numbers), O A001845 (centred octahedral numbers); per level A005903, A005901, A005914, A005893, A005899 (points on
surfaces). Mackay 1962: page 916 read (the opening page as displayed by the publisher, 14 Dec; pages 917-918 not seen: only paid or subscription access (DICTO 14 Dec); no further attempts). What it
says: in cubic close packing each sphere has 12 neighbours at the corners of a cuboctahedron, the second layer 42, the n-th layer
10n^2 + 2 spheres. R. Buckminster Fuller (private communication, 1962) pointed out that a cuboctahedron of rigid rods jointed at its
12 vertices can be distorted into a regular icosahedron (and further into an octahedron), the distances from the vertices to the
centre contracting uniformly by 5%, each square face splitting into two equilateral triangles (Figs. 1, 2). The coordination
polyhedron in hexagonal close packing is the twinned cuboctahedron. The icosahedral packing (Fig. 3, third layer shown): on each
triangular face the layers succeed each other in the cubic close-packing sequence; each sphere not on an edge or vertex touches only
6 neighbours, 3 above and 3 below, and is separated by 5% of its radius from its 6 neighbours in the plane of the face; the whole
assembly can be distorted by the movement of Figs. 1-2 to cubic close packing in the form of a cuboctahedron.
Credit in paper 1: the point counts (10n^2 + 2), the icosahedral packing with close packing on each face, and the distortion to the
cuboctahedron are Mackay's (with Fuller's cuboctahedron-icosahedron movement, credited by Mackay). Not claimed from Mackay: anything
on pages 917-918 (cells, density) until read.
Secondary source for pages 917-918 (read 14 Dec, arXiv 2406.07137 = Nature Communications 2025, 'General theory for packing
icosahedral shells into multi-component aggregates'): it attributes to Mackay 1962 (i) the shells around a central particle, the
icosahedron built of 20 distorted tetrahedra with fcc stacking (ABCABC); (ii) a possible termination by one shell in hcp stacking
(ABCABCB), now called the anti-Mackay shell ('Shells with q = 0 have been described in the original work of Mackay'); (iii) the
Mackay shells are the achiral Caspar-Klug shells on a coordinate axis, (h, 0), 10T + 2 particles; (iv) neighbouring shells about 5%
closer than spheres in one shell. Royal Society memoir of Mackay and the PMC copy: refused automated reading (403 / bot check).
Not found anywhere: the density Mackay gave, or any statement of his on cells or filling space.
FRAMING (DICTO 14 Dec: "he calls it a distortion not one of aristotles pyramids"): Mackay (p. 916) treats the 20 sectors as
regular close-packing tetrahedra distorted (a 'movement' from the cuboctahedron, 5% contraction): a strain to be measured. In
DICTO's reading (#44 Aristotle's Pyramid) the same region is an exact solid of its own, the Cleo-Icos (face edge 1, centre edges
about 0.951), twenty of which close the icosahedron exactly. So the icosahedron network is exact, not a distorted packing: each
sector is the Cleo-Icos grid, its three-corner-cut pieces fill space with no strain, the only joins being the seams (exact bend
arccos(sqrt5/3)). Turn for paper 1: where crystallography sees distorted tetrahedra there is an exact pyramid, Aristotle's, whose
cut pieces fill all space. Credit: Mackay for the points and shells in his own terms; the shape also older (Bradwardine).

IDEA from page 916 (to test): since every sector is an affine image of the same cut cube grid, two parents whose cone fans match
cone for cone (Fuller's movement: the icosahedron and the cuboctahedron with each square split into two triangles) have networks
carried onto each other piece by piece by one piecewise-affine map, the exact, cell-level form of Mackay's "the whole assembly can
be distorted". Under it the icosahedron's 20 twinned sectors would map to sectors of a cuboctahedron network; check which of its
walls are seams.

## Families inside (scripts/families.py, k <= 6 pieces, FINAL ok)

Inside a sector the tiling is NOT face to face (each piece has 10 neighbours; on a square shared by two cubes the two hexagonal
planes cut different diagonals, one unit apart); across walls it is (result 3). Convex unions of k pieces, up to translation and
the 12 symmetries of the cut grid: k = 1: the piece (7 faces, 10 corners, 15 edges); k = 2: the cube (H + window); k = 3, 5: none;
k = 4: 1 x 1 x 2 box; k = 6: 1 x 1 x 3 box (connected sets checked: 1, 3, 10, 77, 625, 6256).
**Proposition (families inside a sector).** In the cut cube grid (cubes C_n = n + [0,1]^3, n in Z^3; σ = u + v + w; |n| = n1+n2+n3;
H_n = C_n ∩ {σ <= |n| + 3/2}, W_n = C_n ∩ {σ >= |n| + 3/2}), a convex union K of k >= 2 pieces is a box of whole cubes.

*Proof.* (i) A point in the interior of a piece lies in no other piece (interiors are disjoint and each piece is the closure of
its interior), so K holds it iff K holds that piece. (ii) Suppose H_n ⊂ K but W_n ⊄ K. At a point p of the relative interior of
the hexagon Q = H_n ∩ W_n, K contains a half-ball below Q (in H_n), and the half-ball above lies in int W_n, outside K by (i). A
supporting plane of the convex K at p must contain the half-ball on one side, so it is σ = |n| + 3/2 and K ⊂ {σ <= |n| + 3/2}.
(iii) Across the triangle face of H_n on u = n1 + 1 (points with (v − n2) + (w − n3) < 1/2) lies the interior of H_{n+e1}, whose
top reaches σ = |n| + 5/2: not in K by (ii) and (i). So K is supported by u = n1 + 1 there: K ⊂ {u <= n1 + 1}; likewise for v, w.
(iv) Across the pentagon face of H_n on u = n1, at points with 1/2 < (v − n2) + (w − n3) < 3/2, lies the interior of W_{n−e1},
whose top reaches σ = |n| + 2: not in K. So K ⊂ {u >= n1}; likewise for v, w. (v) Then K ⊂ C_n ∩ {σ <= |n| + 3/2} = H_n, so K = H_n
and k = 1, a contradiction. (vi) The case W_n ⊂ K, H_n ⊄ K follows by the symmetry x -> −x, which maps the cut grid to itself and
swaps H and W (C_n -> C_{−n−(1,1,1)}, and σ = |n| + 3/2 -> σ = |m| + 3/2 for m = −n − (1,1,1)). (vii) So K is a union of whole
unit cubes; its facets lie in grid planes u, v, w = const, so the convex K is a box. ∎

Affine maps keep convexity, so in every sector of every parent the convex unions of pieces are the piece itself and the
parallelepipeds of whole cells (cell = heptahedron + window). The k <= 6 enumeration agrees (control). In each sector: the only families inside are the piece itself and the parallelepipeds of whole cells
(affine boxes). Across walls: boxes continue where the grid continues (T, O everywhere; C inside faces); elsewhere open.

## Fuller's movement (scripts/jitterbug.py, exact, FINAL ok)

**Proposition (same fan, same network).** If the cones of two convex parents correspond one to one with matching corners, the map
that is linear on each cone (sending each cone's three corners to its partner's) carries the network of one onto the network of the
other, piece to piece. Proof: by result 1 each sector is the cut cube grid in its cone's frame, and the linear map sends frame to
frame; neighbouring cones share two corners, so the maps agree on the wall. So the network depends only on how the cones fit
together; the geometry decides the stretch per sector and which walls are seams.

Cuboctahedron with each square split by a diagonal so that every corner has five triangles (2 choices, a mirror pair = the two turns
of Fuller's movement): 20 cones matching the icosahedron's. Seams: grid continues across all 30 walls, (p, q) = (1, 1) inside the
squares (flat), (1, 0) or (0, 1) at the triangle-square edges (bend arccos(1/sqrt3) = 54.7356 deg). So the cuboctahedron network carries
ONE lattice of points (its cells shear at the walls), and the icosahedron network (all 30 walls seams) is its image under the cone-by-cone map: Fuller's movement takes a single
lattice to a fully twinned one, piece for piece, the cell-level form of Mackay's "the whole assembly can be distorted" (p. 916).

## Wording correction (14 Dec): points versus cells

"The grid continues" (whole-number test) means the lattice POINTS of the two sectors are one lattice. The cells (parallelepipeds)
continue only when Z' = −Z (octahedron only); otherwise they shear at the wall. General test (needed where walls are not mirror
planes): Z' = iX + jY + kZ with i, j, k whole numbers; for the five regular parents every wall is a mirror, k = −1, and the table
above stands.

## Along the jitterbug (scripts/jitterbug_path.py, exact in t, FINAL ok)

Fuller's jitterbug up to scale: corners (0, ±1, ±t) and cyclic shifts, t = 1 cuboctahedron, t = phi icosahedron; 20 triangles, five
at a corner, throughout (one network by the Proposition). Wall coefficients: 6 walls (1/t, 1/t, −1); 13 walls ((t^3−1)/(t^3+1),
2t/(t^3+1), −2t^2/(t^3+1)) up to order; 11 walls (1/t, (t^3−1)/(2t^2), −(t^3+1)/(2t^2)) up to order. Each kind has a coefficient that
is a whole number only at t = 1 in [1, phi]. So: the lattice of points continues only at the cuboctahedron; as soon as the jitterbug
starts, all 30 walls become seams at once, and stay so to the icosahedron, where k = −1 again (the walls become mirror planes).
No stage in between reconnects.

## Lean: the seams (lean/Seams.lean; host project dicto-heptahedra, module DictoHeptahedra.Seams; 14 Dec)

SameLattice X Y Z Z' (Z' = iX + jY − Z, whole i, j: the lattices are equal) for tetrahedron, octahedron, cube in-face, cuboctahedron
(square and triangle-square walls); Seam X Y Z Z' (no whole i, j, k with Z' = iX + jY + kZ) for cube edge, dodecahedron in-face and
edge (irrationality of sqrt5), jitterbug square and edge walls for every t > 1, icosahedron (= jitterbug at t = phi > 1). One wall per
kind; the others by the symmetry group (paper). 11 theorems, axioms propext, Classical.choice, Quot.sound; no sorry, no
native_decide (lean/SeamsCheck.lean). Negative control lean/SeamsNeg.lean (Seam at the cuboctahedron): fails, as it must (1 < 1).
Next Lean milestone: the families proposition (piece or box).

## The anti-Mackay shell (item 3; reasoning, exact; corroborated by the shell surfaces)

Mackay's anti-Mackay shell (one outer shell in hcp stacking, ABCABCB; attributed via Canestrari-Nelli-Ferrando 2025) is a stacking
change across a layer parallel to the faces. In the networks it would be a flat seam on a plane σ = u + v + w = c in a sector.
**Impossible (exact scope: flat seams parallel to the parent's faces, made of whole pieces):** every such plane meets the interior of
a piece. If |n| < c < |n| + 3/2 for a cube n of the sector it crosses the heptahedron H_n; if |n| + 3/2 < c < |n| + 3, the window W_n;
if c = |n| + 3/2, take a cube m of the sector with |m| = |n| + 1: c = |m| + 1/2 crosses H_m. (Corroborated: the shell surfaces
σ = s + 3/2 carry triangles, which are sections through pieces.) So the anti-Mackay termination has no counterpart by whole cells;
this separates the networks from Mackay's packing. Open (not pursued unless DICTO asks): stepped seams.

## Lean: the families (lean/Families.lean; module DictoHeptahedra.Families; 14 Dec)

Cut cube grid on Z^3 (heptahedron below sigma = |n| + 3/2, window above). H_imp_W: if the union K S of a finite set S of at least two
pieces is convex, each heptahedron in S comes with its window (hexagon on the boundary, then the three triangle faces and three pentagon
faces each force a neighbour that crosses the hexagon plane, then a second piece must lie in the same cube). W_imp_H by the point
reflection x -> -x. pair, union_eq: K S is a union of whole cubes. Axioms propext, Classical.choice, Quot.sound; no sorry
(lean/FamCheck.lean). Negative control lean/FamNeg.lean (drop "at least two"): fails. Not yet in Lean: "convex union of unit cubes is a box".

## 14 Dec, DICTO "123 do please": exact Johnson counts and the box step

2. scripts/delta_exact.py (FINAL ok): triaugmented triangular prism 21/21 and gyroelongated square bipyramid 24/24 walls are seams,
exact in radicals (a coefficient whose minimal polynomial is not x - n); snub disphenoid 18/18 seams by elimination (lex Groebner of
the edge equations and c*den - num; the factor the real solid satisfies, picked by the numerical c, is an irreducible cubic, e.g.
8x^3 - 4x^2 - 3x + 1, so c is irrational). Table 2 of paper 1 now fully exact.
3. lean/Box.lean (host 35a7900): box (convex union of the cubes of any set T: every cube coordinatewise between two cubes of T is in
T) and pieces_box (Theorem 3 in full). Standard axioms; negative control lean/BoxNeg.lean (no convexity) fails.

## Proposal (DICTO 14 Dec): the other deltahedra (scripts/delta.py; NUMERICAL scan, centre = the symmetry centre)

Does an all-triangle parent tie its sectors closer? No: the triangles alone do not decide it. Walls where the lattice continues:
tetrahedron 6/6, triangular bipyramid 9/9 (any height: the equator corners sum to zero, S = -N), octahedron 12/12,
pentagonal bipyramid 5/15 (equator walls continue, S = -N; meridian walls break with coefficient 1/phi, as in the icosahedron),
snub disphenoid 0/18, triaugmented triangular prism 0/21, gyroelongated square bipyramid 0/24, icosahedron 0/30.
What decides it is whole-number relations among the corners (mirror poles, corner sums zero), not triangle faces.
Exact for the bipyramids by the two relations above; the three Johnson solids numerical only.

## Tied networks: distortion and 6D lift (DICTO "yes to all", 14 Dec; lean/Lift.lean, module DictoHeptahedra.Lift)

1. Distortion. Every wall continues (Z' = iX + jY - Z, whole) iff, up to a linear map, the corners are whole-number points and every
face with the centre is a lattice basis: a smooth Fano 3-polytope (toric geometry). Sources read (arXiv, free): Casagrande,
math/0411073 (a smooth Fano d-polytope has at most 3d vertices, 3d only for d even; so at most 8 in 3D); Batyrev, math/9801107
Thm 2.5.2 (18 types; vertex counts 4:1, 5:4, 6:7, 7:4, 8:2; classification also Watanabe-Watanabe 1982), Prop 2.5.9 (7 vertices:
pentagonal-bipyramid type E), Prop 2.5.8 (8 vertices: type F, six vertices in a plane = hexagonal bipyramid).
Deltahedra: tetrahedron, triangular bipyramid, octahedron tie already; pentagonal bipyramid ties once distorted (Lean: corners
(1,0,0),(1,1,0),(0,1,0),(-1,0,0),(0,-1,0),(0,0,+-1); 15 walls SameLattice, 10 faces det +-1); snub disphenoid (8 corners, degrees
4,4,4,4,5,5,5,5, not type F), triaugmented triangular prism (9), gyroelongated square bipyramid (10), icosahedron (12): never,
whatever the angles (exact, by the classification).
2. Lift. The 12 icosahedron corners are +-v_k (k < 6); the six v_k are independent over Z (Lean ico_indep, by irrationality of
sqrt5), so the corner group is a one-to-one image of Z^6; each of the 20 faces is +-v_a, +-v_b, +-v_c with distinct a, b, c (Lean
faces_distinct, 30 edges of length 2), so every sector's lattice is the image of a coordinate 3-lattice of one 6D cubic lattice;
in 3D a rank-6 group cannot be a lattice, hence the seams. Cut-and-project picture: Kramer-Neri 1984, Duneau-Katz 1985, Elser 1985
(credit at point of use). Negative control lean/LiftNeg.lean: at t = 1 the six vectors are dependent; the same proof fails.
Axioms: standard (faces_distinct: propext only). Candidate closing section of paper 1: the twin lattice as one 6D lattice in shadow.

## Papers (DICTO 14 Dec: "just this study for now ... 1 definitely.. and the rest as appropriate")

Paper 1 (decided): the DICTO-Heptahedra networks are twinned lattices (seam classification + results 1-5 + shell surfaces). As
appropriate: core-shape fact into #126 next version; families inside as a section of paper 1 unless a theorem of its own; twinned
crystals as credited context after prior art; exact seams in Lean for a later Palomar entry.

## Paper 1 outline (DICTO 14 Dec: "yes to all, a twin lattice icosahedral and cuboctahedral seems significant")

Working line for the headline (DICTO's): the cuboctahedral and icosahedral networks are one twin lattice: the same network, single
lattice in one, fully twinned in the other, turned into each other by Fuller's movement. One line per section:
0. Known, new, question: #126 shells fill space; Mackay's icosahedral packing (1962) is called a distortion of close packing; question:
   what are the networks as lattices, and what does the parent change?
1. Pledge: Aristotle's pyramid (Cleo-Icos, #44) against Mackay's distorted tetrahedra: an exact solid where crystallography sees strain.
2. Each sector is the cut cube grid (result 1, from #126 Thm 7 and the half-cube form); concentric parent shells (result 2); walls face
   to face, not face to face inside a sector (result 3); the grid lines and spines (result 4).
3. Turn: same fan, same network (Proposition); seams decide everything: the whole-number test, exact bends (table, five parents).
4. The twin pair (Fuller's jitterbug, credited): cuboctahedron (one lattice of points, no seam) and icosahedron (20 sectors, all seams) carried piece to piece by Fuller's
   movement: the exact, cell-level form of Mackay's distortion; all 30 seams appear at once as the jitterbug starts.
5. Shell surfaces: twenty hexagons and twelve pentagons at scale 1 (DICTO's twenty-hexagon sphere), kagome shells after, Goldberg
   counts but not Goldberg polyhedra.
6. Prestige: no other families inside a sector (Proposition: piece or box), so the networks are exactly twinned lattices of one cell.
7. The anti-Mackay shell has no counterpart by whole cells (every face-parallel plane cuts pieces): where the networks differ from Mackay.
7a. Tied networks: an all-triangle parent ties only through whole-number corner relations; the eight convex deltahedra (table); by
   reshaping, exactly the smooth Fano parents tie (at most 8 corners; pentagonal bipyramid yes, icosahedron never; Batyrev,
   Casagrande, Watanabe-Watanabe credited).
7b. Prestige close: the icosahedron ties in 6D: the twin lattice is one 6D cubic lattice in shadow (Kramer-Neri, Duneau-Katz, Elser).
8. Lean: what is machine-checked; prior art and sources checked; contributions (Winston close).

## Next (decisions given to DICTO 14 Dec)

- Exact form of results 1-5 (sympy, Q(√5)); Lean: the per-cone frame is already #126's cone part.
- Prior art before any claim: twinned particles (Ino 1969, Marks, Mackay 1962), geodesic subdivision / Goldberg polyhedra (Goldberg
  1937), Caspar-Klug.
- The shells as faceted spheres: the hexagon pattern on the scale 1 + 2s/3 copy for s = 1, 2, 3 of the icosahedron (20, 60, 120,
  200 hexagons round 12 pentagonal pits?) against Goldberg polyhedra.
- Families inside: convex unions of 2-6 pieces of the half-cube grid, mapped to each sector.

## 14 Dec: every check exact (DICTO: "make the math exact before you request a push")

The floating-point checks are replaced and deleted: frames_exact.py (Proposition 1: cut piece = half-cube in rationals; hexagons on
the scaled parent by exact gauge; walls face to face by exact keys), shell_surfaces_exact.py (Proposition 3, s <= 3: hexagon count
F*T(s+1), Euler 2, no unpaired edge), grid_points_exact.py (1, 13, 55, 147, 309), families_exact.py (connected unions 1, 3, 10, 77,
625, 6256; hulls certified exactly, volumes exact; convex: piece, cell, boxes), delta_exact.py (all eight deltahedra; faces certified;
snub disphenoid in Q(t, s), [Q(t,s):Q] = 6). exact_fans.py: Q(sqrt5) arithmetic, exact Platonic fans, point keys. Controls fail as
they should (wrong scale; windows to depth D; pentagonal bipyramid expected 0 seams). delta.py remains only as the source of the
numerical solids whose face lists delta_exact.py then certifies. Paper build.sh refuses any cited non-figure script not *_exact.py.

## DECIDED (DICTO's words; do not re-ask)
- Title (DICTO 14 Dec 09:47 JST "a twin lattice icosahedral and cuboctahedral seems significant"; 10:37 JST "should it not mention the 6D
  shadow aspect"): "The DICTO Heptahedra Networks: One Twin Lattice, the Shadow of a Lattice in Six Dimensions", subtitle
  "Cuboctahedral and Icosahedral: Seams, Shells and Families". Paper #136. "read okay" 14 Dec 14:3x JST; Fable review before release.
- Cube <-> rhombic dodecahedron twin pair (Fable review finding 1, verified exactly 14 Dec: s=1 cube 24 continue/12 seams; 1<s<2 all
  36 seams; s=2 rhombic dodecahedron all 36 continue, cone det 4, body-centred cubic): DICTO 14 Dec "yes add to paper highly
  important finding" -> a result in #136 (section + Lean theorem) before release. Fable findings 2-10: rewording fixes, same pass.
- DICTO 14 Dec: Lean scope: everything into the entry now except (a) Euler characteristic of the shells and (b) the smooth Fano
  classification ("so it was euler and fanotypes to go on roadmap"; ROADMAP.md entry). DICTO: "maybe we can update this paper soon
  with those roadmap entries added" -> a new version of #136 (Zenodo version + Palomar update) when (a)/(b) are done.
