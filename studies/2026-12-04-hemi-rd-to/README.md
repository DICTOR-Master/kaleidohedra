# DICTO's half rhombic dodecahedron build, exactly (4 Dec 2026)

Purpose: Book Two (Space-Fillers and Lattice Moves), new Chapter 3, section 4 (DICTO's approval of 4 Dec): make DICTO's build of 11 Nov
exact, so that the section states only checked results. Earlier work: studies/2026-11-11-hemi-rd-build (float match of the build to its
hull; exact tiling of the hull with cubes).

DICTO's record (11 Nov): "RD-Hemi (bare) + 13x face-attached RD-Hemi" = a TO-like solid whose hexagons are irregular with the long sides
opposite (the Hemi RD cut face, sides sqrt3, sqrt3, 2, ...), long sides meeting squares; triangular dents; "that can be filled with
pyramids derived from a cube or similar octahedra".

Data: data/dicto-build-worldpoly.json = DICTO's own Polyhedraverse export of the build (14 nodes with transforms, 13 connections),
copied from the 11 Nov study. The attach order is therefore known; nothing was guessed.

Job hemi-rd-exact (scripts/exact_hemi_build.py, compute host, rational arithmetic; output data/exact_hemi_build.out):
21 checks, 0 failed, FINAL ok. The only floating-point step is reading the export (positions snapped to tenths, rotations to signed
permutation matrices; largest change 5e-16).

## Results (exact)
- The piece. The app's RD-Hemi is the rhombic dodecahedron (RD) cut through its centre by the plane perpendicular to a face normal
  (a 2-fold axis). Faces: the cut hexagon, 5 whole rhombi, 2 triangles (half rhombi); volume half the RD. The hexagon has sides
  1, sqrt3/2, sqrt3/2, 1, sqrt3/2, sqrt3/2 (DICTO's 2, sqrt3, sqrt3 at twice the size): the long sides opposite; two corners of
  109.47 deg (cos -1/3, between two short sides) and four of 125.26 deg (cos -1/sqrt3, where a long side meets a short one).
- The build. Two halves (n1, n6), glued hexagon to hexagon, make a whole RD. The other 12 halves sit one on each of its 12 rhombi, each
  glued by its whole rhombus (the face opposite its cut hexagon), cut hexagon outward. Each of the 12 is exactly the NEAR HALF of the
  face-neighbour RD of Kepler's tiling. (Two of them, n10 and n13, were attached in the app to side rhombi of neighbouring halves; they
  lie on the two rhombi of the central RD that the cut splits into triangles.) No two pieces overlap.
- The hull is NOT a truncated octahedron: it has 6 squares (side 1) and 12 hexagons, 32 corners, 48 edges, volume 15 (one half = 1).
  It is the zonohedron Z with edges e1, e2, e3 and the four half body diagonals, equivalently the RD of twice the size with its six
  4-valent corners cut off (each cut-off corner a cube pyramid; 15 + 6 x 1/6 = 16): the chamfered cube in its zonohedral form.
  Each hull hexagon is the cut face of one half, so DICTO's description of the hexagons is exact: long sides opposite, and every long
  side is a side of a square.
- The dents. Hull minus build = exactly 6 cube pyramids (base the hull square, side 1; apex 1/2 inside, at a 4-valent corner of the
  central RD; volume 1/6 each): 14 + 1 = 15. Their 24 triangular walls are the 24 triangle faces of the 12 halves. So the outer surface of
  the build is 12 hexagons + 24 triangles. DICTO's "filled with pyramids derived from a cube": exact. "Or similar octahedra": a dent is
  half of the octahedron made by two cube pyramids base to base (axis 1, square side 1), not half of a regular octahedron
  (height^2 1/4 against 1/2).
- The configurations. On one rhombus a half can be placed face to face, rhombus on rhombus, in exactly 5 ways: the 5 halves of the
  face-neighbour RD that hold that rhombus whole (the near half, and 4 halves cut across other 2-fold axes). All lie inside the
  neighbour RD, so every one of the 5^12 choices on the 12 rhombi is overlap-free (pieces of Kepler's tiling). Only the near half keeps the
  build inside Z (each side placement has a corner outside Z), so DICTO's build, every half on its near side, is the only one whose hull
  hexagons are the halves' cut faces.
- Alone. Z's dihedral angles are 135 deg (square to hexagon) and 120 deg (hexagon to hexagon) only. Round a 135-degree edge the other tiles
  would have to supply 225 deg from 120, 135 and 180 (180 = an edge lying across a face): impossible. So Z does not fill space by congruent
  copies, with any motions and mirror images. (Also its belt round each axis has 8 faces, so it is not a parallelohedron.)
- With cubes. Z at the lattice L = {(a,b,c) even, a+b+c = 0 mod 4} (index 8 in the fcc lattice, det 16) and unit cubes at (2,0,0) + L
  fill space: 487 pairs within reach separated exactly; density (15 + 1)/16 = 1. This is Kepler's RD tiling regrouped: the central RD at
  each point of L; each RD at a face-neighbour point split by its hexagonal plane, one half to each of the two Z on either side; each
  RD at (2,0,0) + L split into its cube and its 6 pyramids, the pyramids filling the dents of the 6 Z round it.
  In DICTO's pieces: per point of L, 14 halves + 12 cube pyramids (6 in the dents, 6 in the cube between six squares).

Controls: positive, Kepler's RD = cube + 6 cube pyramids (disjoint, inside, 1 + 1 = 2; each rhombus = two pyramid triangles in one
plane); negative, a half pushed 1/10 inward overlaps, one half dropped breaks the volume count, a side placement leaves Z.

## Figures (scripts/render_build.py, from data/exact_build.json; house rasteriser; neutral colours)
- figures/fig1-build.png: (a) the build; (b) pulled apart.
- figures/fig2-closed.png: (a) the six dents filled by cube pyramids; (b) the closed solid Z.
- figures/fig3-control-rd.png: the control, cube + six pyramids = Kepler's RD.

## Prior art (to check before any "new")
Known: Kepler's RD tiling and RD = cube + 6 pyramids (Kepler 1611); the chamfered cube (Goldberg 1937, as a Goldberg polyhedron; the
zonohedral form with 7 zones); halving the RD (half RD = Goldberg's heptahedron classes, Goldberg 1978, not read). The tiling of Z with
cubes follows from Kepler's tiling by regrouping and is very likely stated somewhere (chamfered-cube honeycombs); sources not yet checked:
Wikipedia "Chamfered cube", Grünbaum-Shephard, Conway-Burgiel-Goodman-Strauss. DICTO's part: the build, the observation of the
long-sides-opposite hexagons and of the dents, and the idea of filling them with cube pyramids.

## Open for DICTO
1. Section 4 of the new chapter should name the solid as it is: the build closes into a chamfered cube (6 squares, 12 hexagons), not a
   truncated octahedron (6 squares, 8 hexagons). The truncated octahedron from halves is the HALF CUBE's (8 half cubes, #126 [4]).
2. The open-squares echo of the 4D permutohedron (11 Nov idea) stands as in the 11 Nov study (squares on the cube axes); not part of
   this chapter.
