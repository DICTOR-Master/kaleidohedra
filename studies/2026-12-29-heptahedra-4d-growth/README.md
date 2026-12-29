# Heptahedra growth in four dimensions (29 Dec 2026)

Tie 5 of DICTO's loose ends (approved 29 Dec, "yes to all six ties"). It joins three loose ends: the parked study "Ogdoecontahedron
in 4D" (studies/2026-11-11-og-4d), the study "Cleo-Icos and the 600-cell" (studies/2026-12-12-cleo-icos-4d) and avenue 5 of the
whole-shells avenues map (studies/2026-12-21-heptahedra-whole-shells: "4D: the same growth on the 120-cell and 600-cell").
With Claude (Anthropic). Names: White Queen = 600-cell, Red Queen = 120-cell (DICTO).

KNOWN: the 4D piece itself. #126 Proposition 9(a) already has it: the 4-simplex with its four outer corners cut by a half is half of
a parallelotope and fills four-dimensional space; Proposition 9(b) has the 16 pieces of the 16-cell making the 24-cell. The Dehn
invariant in four dimensions is Hadwiger's; that volume and this invariant decide scissors congruence in four dimensions is
Jessen's theorem (after Dehn and Sydler in three); that a polytope filling space has zero invariant is Debrunner (three dimensions)
and Lagarias and Moews (every dimension); the polytopes, their sections and volumes are Coxeter's.
NEW here: (1) the shell growth of #126 carried to four dimensions round all six regular polytopes, with its counts; (2) the law of
the cut in four dimensions, "the squares of the cuts sum to one", and that it leaves the half cut as the only one; (3) the 3D
whole-shell growth of every one of the five DICTO Heptahedra (T, O, I, C, D) found inside the 4D growth, as a section along a wall
followed by the shadow, and the one case (16-cell) where that section is a flat slice; (4) the Ogdoecontahedron question settled
by an exact count.

## Verdicts
1. **4D growth: defined and proved.** The half cut is forced. For a 4-simplex T cut at its four outer corners at fractions c1..c4
   (corners disjoint), the Dehn–Hadwiger invariant of the piece is (1 − c1² − c2² − c3² − c4²) D(T). When D(T) ≠ 0 (the cones of the
   5-cell and of the 600-cell) the piece can fill space only if the squares sum to one, and with disjoint corners that happens only
   at c = 1/2 four times. At a half it does fill (#126 Proposition 9(a)), and the growth fills four-dimensional space round every
   one of the six regular polytopes. No obstacle remains for the half cut; other cuts are excluded for the 5-cell and 600-cell.
2. **Shadow or section: yes, exactly, in two ways; no for flat slices of the two Queens.**
   (a) The 3D whole-shell growth of T, O, I is, shell by shell and piece by piece, the shadow along v of the same growth with the
   regular piece laid on the cell hyperplanes through a vertex v (P3 of the Cleo-Icos study extended from the star to shells
   0, 1, 2; true for every shell by the same affine argument). From shell 1 on this growth leaves the polytope's surface.
   (b) The 4D growth itself (pieces cut by a half) contains the 3D growth: cut along the wall hypersurface s_v = 1/2 of the cones
   round v and projected along v, whole shell d of the 4D growth gives exactly whole shell d of the link solid scaled by 3/4.
   The same holds round a cell centre, so all five appear: T (5-cell vertex), O (16-cell vertex, 24-cell cell), I (600-cell vertex:
   the Cleo-Icos), C (tesseract cell), D (120-cell cell). The hypersurface is bent along the cone walls, except for the 16-cell,
   where it is the flat slice at a quarter of the height: there the slice of the 4D growth IS the O growth.
   (c) DICTO's flat slices of the 600-cell at right angles to a vertex axis (every vertex layer and every gap between layers,
   and the quarter heights) are not made of heptahedra: every one cuts pieces in sections with other corner and face counts.
   The plain shadow of the 4D star pieces is another seven-faced solid (3 four-sided faces, 4 triangles), not the DICTO Heptahedron.
3. **Counts.** Pieces per whole shell d: N (d+1)(d+2)(2d+3)/6, N = 5, 16, 192, 192, 600, 7200 (5-cell, 16-cell, tesseract, 24-cell,
   600-cell, 120-cell): N times the square pyramidal numbers (OEIS A000330); in all, N times the 4-dimensional pyramidal numbers
   (A002415). Corners per whole shell and of the filled build: closed formulas from the face counts of the cone fan, checked on
   every computed term; no OEIS entry for any of them (56 searches). The corners on the scaled polytope are known sequences.
4. **Ogdoecontahedron: settled, by an exact count, not by the growth.** The question (DICTO 11 Nov) was whether a slice or the
   shadow of a uniform polytope of the 600-cell family is the OG (102 corners, 80 faces). No: none of the 1,187 slices and none of
   the 15 shadows, axis a 600-cell vertex, has 102 corners. The growth itself says nothing about the OG; the count is the "4D
   method" the parked row was waiting for.

## 1. The 4D piece and its growth (scripts/piece4d.py, results/piece4d.json, FINAL ok)

Definition (the rule of #126 with one more step). A convex 4-polytope with centre O is cut into 4-simplices T = (O; X1, X2, X3, X4)
from O: the cones over its cells when the cells are tetrahedra (5-cell, 16-cell, 600-cell: 5, 16, 600 simplices), and for the
other three the cells split as #126 splits the cube and dodecahedron: (O, cell centre, face centre, two ends of an edge) for the
tesseract and the 120-cell (192 and 7200), (O, cell centre, the three corners of a face) for the 24-cell (192). The PIECE H(T) is T
with each outer corner Xi cut off by the hyperplane parallel to the opposite wall, half way along the edges from Xi. With steps
ai = (Xi − O)/2 and coordinates x = O + Σ si ai, H(T) = {0 ≤ si ≤ 1, Σ s ≤ 2}: half of the parallelotope on a1..a4, and the other
half H′(T) = {Σ s ≥ 2} is its point reflection (#126 Proposition 9(a)). SHELL d: the pieces H(T) + Σ ni ai, ni ≥ 0, Σ n = d.
WHOLE SHELL d: shell d with the turned pieces H′(T) + Σ mi ai, Σ m = d − 1 (the windows: a turned piece comes in when the four
pieces round it are there, as in #126 Theorem 7(b)).

The piece (exact enumeration): 11 corners, 28 edges, 26 faces, 9 cells: **4 heptahedra, 4 tetrahedra, 1 octahedron.** The four
walls through O are heptahedra of another kind (7 corners; 3 four-sided faces and 4 triangles: the wall tetrahedron cut at three
corners by a half); the four cuts are tetrahedra; the outer cell is the octahedron on the edge midpoints of the polytope's cell.
The piece is 3/4 of its simplex, so a body is 3/4 of its polytope (8/9 in three dimensions) and the corners cut away 1/4.

Theorem A (growth; proof as #126 Theorem 7, one dimension up). (a) The cone of T is filled by the parallelotopes n + [0,1]⁴ in
the coordinates s, each split into its two halves; so no two pieces of a build meet inside, at any depth, and pieces of different
cones stay in their cones. (b) Shell d has (d+1)(d+2)(d+3)/6 pieces per cone and brings d(d+1)(d+2)/6 turned pieces: a whole shell
has (d+1)(d+2)(2d+3)/6 = 1, 5, 14, 30, 55, … pieces per cone (DICTO's square shells of #126 become square pyramids) and the
filled build of depth d has 1, 6, 20, 50, 105, … (c) The filled build of depth d contains the polytope scaled by (d+1)/2 about O
(a point with Σ s ≤ d+1 lies in a cell with Σ n ≤ d − 1, both halves present, or in a cell with Σ n = d at fractional sum ≤ 1,
in its first half); the shell pieces reach the scale (d+2)/2 and the turned pieces (d+3)/2. (d) Pits are covered as in #126
Proposition 6: the corners cut at an outer corner X form X/2 + S/2 (S the simplices at X), and the pieces at X moved by X/2
contain it. Whole growth: all of four-dimensional space, every point in one piece.
Checked by scripts/growth4d.py for all six polytopes: the cone simplices add up to Coxeter's volume of the polytope exactly
(5-cell (2/3)√5, 16-cell 2/3, tesseract 16, 24-cell 8, 600-cell (25/8)(√5 − 1), 120-cell, at the edge lengths used); 60 exact
sample points (25 for the 120-cell) of the polytope scaled by 3/2 lie each in exactly one cone and exactly one piece of the
filled build of depth 2. Controls that must fail, and do: with the windows left empty the centre of a turned piece is in no piece;
with the corners cut by a third instead of a half a point of fractional sum 39/20 is in no piece.

Theorem B (the squares of the cuts sum to one; 4D form of #126 Proposition 4). Cut the outer corners of a 4-simplex T at fractions
c1..c4 with ci + cj ≤ 1. The Dehn–Hadwiger invariant (areas of the 2-faces ⊗ their dihedral angles, Hadwiger) of the piece is
(1 − c1² − c2² − c3² − c4²) D(T).
Proof. The corner at Xi is T scaled by ci about Xi; areas scale by ci², angles do not change; the invariant is additive. ∎
Checked independently, 2-face by 2-face, from the piece's own faces for five sets of cuts: every pair of walls carries the
coefficient 1 − Σ c²: 0 at (1/2, 1/2, 1/2, 1/2); 5/9 at thirds (control); 3/4 at quarters; 39/64 at (1/2, 1/4, 1/4, 1/8).
Corollary B1 (only the half cut). With disjoint corners, Σ c² = 1 only at c = (1/2, 1/2, 1/2, 1/2) (or one cut 1, which removes
everything): if all ci ≤ 1/2 then Σ c² ≤ 1 with equality only at four halves; if c1 > 1/2 the others are at most 1 − c1 and
c1² + 3(1 − c1)² < 1 between 1/2 and 1. (Grid check in 60ths: the same two solutions.) In three dimensions only the sum is forced
(1/2, 1/2, 0 also fills); in four the cut is fixed.
Corollary B2 (where it is forced). A polytope that fills space has zero invariant (Lagarias and Moews 1995; Debrunner 1980 in
three dimensions), so when D(T) ≠ 0 the half cut is the only cut of this kind that can fill. Exact angles of the cone simplices
(a dihedral angle with cos 2θ in ℚ(√5) is a rational multiple of π only if cos 2θ is 0, ±1, ±1/2 or (±1 ± √5)/4):
- 5-cell: four outer 2-faces at half the dihedral angle arccos(1/4), not rational; D(T) ≠ 0. Forced.
- 600-cell: four outer 2-faces at half the dihedral angle, cos = −(1 + 3√5)/8, not rational; D(T) ≠ 0. Forced.
- 16-cell, tesseract, 24-cell, 120-cell: all ten angles rational; D(T) = 0; nothing is forced by this invariant (as for the cube's
  tetrahedron in #126). The 16-cell, tesseract and 24-cell fill space, so their cone simplices fill it uncut.
This agrees with the Lean entry on the Dehn–Hadwiger invariant in four dimensions (20 Nov: zero for the tesseract, 16-cell,
24-cell, 120-cell; not zero for the 5-cell and 600-cell).
Every dimension (check, d = 3..12): at the cut 1 − 2/d the corners overlap from d = 5 on, and the invariant's coefficient becomes
Σk (−1)^k C(d,k) (1 − 2k/d)₊^(d−2), which is 0 for every d checked, as it must be for a half parallelotope.
Not claimed: cuts with overlapping corners in four dimensions, and cuts not parallel to the opposite wall.

The bodies. 16-cell: the 24-cell (#126 Proposition 9(b); flat faces over the corners, as the O body). 600-cell (White Queen): 600
pieces showing the 600 octahedra on the edge midpoints, with a pit over each of the 120 corners (20 tetrahedral walls meeting at the
point half way to the corner): 841 corners = 1 + 120 + 720. 5-cell: bumps instead of pits (as the T body). The 20 pieces round a
corner of the 600-cell, moved out by half the corner, fill its pit: shell 1 of the 600-cell is 120 × 20 = 600 × 4 pieces.

## 2. Shadow and section (scripts/shadow.py, results/shadow.json, FINAL ok)

Test 1 (P3 of the Cleo-Icos study, shells 0, 1, 2). In each cell (v, a, b, c) of the star of v lay the 3D growth of the regular
piece: kept corner v, cut a third, steps (2/3)(X − v), turned pieces included. Projected along v onto the hyperplane of the link,
the pieces equal the pieces of the whole shell of the link solid, as sets of exact corner sets: 5-cell 4, 16, 36 pieces = T;
16-cell 8, 32, 72 = O; 600-cell 20, 80, 180 = I (the Cleo-Icos growth). Control: pieces cut by a half do not match. The projection
is affine on each cell hyperplane, so the same holds at every shell. The pieces of shell 1 lie in their cell's hyperplane outside
the polytope (exact: a point of one violates another cell's inequality), so this is a growth on the 4, 8 or 20 hyperplanes through
v (the cone of the surface at v), not on the surface of the polytope.

Test 2 (the 4D growth itself). In the cone (O; v, a, b, c) the hypersurface s_v = 1/2 runs parallel to the wall (O, a, b, c) through
the point a quarter of the way to v. It cuts the piece with n_v = 0 in {Σ of the other three ≤ 3/2}: a DICTO heptahedron (10
corners), and the turned piece in the turned heptahedron. Projected along v:
**whole shell d of the 4D growth, cut at s_v = 1/2, = whole shell d of the link solid scaled by 3/4**, piece by piece, d = 0, 1, 2,
for the three stars (T, O, I), and the same with a cell centre C in place of v for one cell of the tesseract (cube: C heptahedra,
24, 96, 216 pieces), of the 24-cell (octahedron, 8, 32, 72) and of the 120-cell, the Red Queen (dodecahedron: D heptahedra,
60, 240, 540). Control: the cut at s_v = 1/3 does not match. Proof for every shell: π(v/4 + Σ si Xi/2) = c0 + Σ si (Xi − c0)/2,
c0 the centre of the link, and {0 ≤ si ≤ 1, Σ s ≤ 3/2} on the edges (Xi − c0)/2 is the piece of the tetrahedron
(c0; c0 + (3/4)(Xi − c0)); the shell numbers agree because n_v = 0. ∎
The hypersurface is v/4 + the cone from O over the surface of the link: bent along the walls (its points span four dimensions, exact) for
the 5-cell and 600-cell; round a cell centre it is bent too, since the cell's hyperplane does not pass through O. For the 16-cell the link lies in a hyperplane through O and the hypersurface is
FLAT: the slice of the 16-cell at a quarter of the height of v is an octahedron of 3/4 the size, and the 4D growth cut by that
hyperplane is exactly the O heptahedra growth of it.

Test 3 (flat slices at right angles to v: DICTO's slices). Each piece of the filled build (depth 1 for the 600-cell, which already
contains the polytope; depth 3 for the 5-cell and 16-cell) cut by the hyperplane, with the exact corner and face counts of its
section (corners = piece corners on the hyperplane + edges crossed). A DICTO heptahedron has 10 corners and 7 faces.
- 600-cell, 17 heights (the seven inner vertex layers ±(1+√5)/4, ±1/2, ±(√5−1)/4, 0, the eight gaps between layers, and 1/4,
  3/4): 240 to 1130 pieces cut per slice, at most 200 of them with 10 corners and 7 faces; the others have 4 to 14 corners.
  The slice through the centre cuts 240 pieces, each in a section of 7 corners and 6 faces. No slice is made of heptahedra.
- 5-cell: none (4 of 36, 40 of 72, 52 of 60).
- 16-cell: the quarter heights 1/4 and 3/4: all 240 and all 112 sections have 10 corners and 7 faces (Test 2); at the heights
  0 and ±1/2 the hyperplane cuts no piece: it runs along walls.
So the 3D whole-shell growth on DICTO's flat slices of the White Queen is not a section of the 4D growth.

Test 4 (plain shadow of the 4D star). The 4, 8, 20 body pieces round v, projected along v, are the link tetrahedra (centre, a, b, c)
cut at a, b, c by a half: 7 corners, 7 faces (3 four-sided, 4 triangles), with outer corners the 6, 12, 30 edge midpoints of the
link solid (so together the octahedron, cuboctahedron and icosidodecahedron). By #126 Proposition 4 this solid has Dehn invariant
−D(T)/2 and cannot fill space when D(T) ≠ 0. The DICTO Heptahedron is the section of the 4D piece, not its shadow.

## 3. Counts and sequences (scripts/growth4d.py, results/growth_*.json, growth_summary.json; scripts/oeis_search.py, results/oeis_search.json)

Per whole shell d = 0, 1, 2, …; the tesseract and 24-cell have the same counts (same face counts of the cone fan).
- Pieces: N × 1, 5, 14, 30, 55, 91, … (N = 5, 16, 192, 192, 600, 7200). 600-cell: 600, 3000, 8400, 18000, 33000, 54600, 84000,
  122400, 171000. In all: N × 1, 6, 20, 50, 105, …; 600-cell 600, 3600, 12000, 30000, 63000, …
- Distinct corners of whole shell d (exact, computed to d = 9; 600-cell to 8; 120-cell to 4):
  5-cell 16, 55, 135, 275, 495, 815, 1255, 1835, 2575, 3495;  16-cell 33, 136, 368, 792, 1472, 2472, 3856, 5688, 8032, 10952;
  tesseract and 24-cell 289, 1392, 4032, 8976, 16992, 28848, 45312, 67152, 95136, 130032;
  600-cell 841, 4200, 12360, 27720, 52680, 89640, 141000, 209160, 296520 (= 400d³ + 1200d² + 1760d + 840 for d ≥ 1);
  120-cell 10081, 50400, 148320, 332640, 632160.
- Distinct corners of the filled build of depth d: 5-cell 16, 56, 141, 296, 551, 941, …; 16-cell 33, 137, 377, 833, 1601, 2793, …;
  tesseract and 24-cell 289, 1393, 4081, 9313, 18241, …; 600-cell 841, 4201, 12481, 28681, 56401, 99841, 163801, 253681, 375481
  (= 25d⁴ + 350d³ + 1235d² + 1750d + 841); 120-cell 10081, 50401, 149761, 344161, 676801.
- Corners on the polytope scaled by L/2 (the cells divided into tetrahedra and octahedra, L parts to an edge; the octahedral
  outer cells of shell d are all the octahedra of the division with L = d + 2): 5-cell 5, 15, 35, 70, 125, …; 16-cell 8, 32, 88,
  192, 360, …; tesseract and 24-cell 48, 288, 912, 2112, …; 600-cell 120, 840, 2760, 6480, 12600, … (= 100L³ + 20L);
  120-cell 1440, 10080, 33120, 77760, …
- Formula (holds on every computed term of all six; f0, f1, f2, f3 = rays, 2-cones, 3-cones, cones of the fan, e.g. 120, 720, 1200,
  600): σ(0) = 1, σ(L) = f0 + f1 (L−1) + f2 C(L−1, 2) + f3 C(L−1, 3); corners of whole shell d = σ(d) + σ(d+1) + σ(d+2) − f0 + f3 C(d+2, 3).
  Reason: in a cone the corners of whole shell d are the lattice points with Σ s = d, d + 1, those with Σ s = d + 2 and at least two
  positive coordinates, and those with Σ s = d + 3 and all four positive.
- OEIS (29 Dec, 56 term searches, 8 terms each where computed: raw, divided by the common factor, and from shell 1; positive control
  1, 5, 14, … returns A000330). Matches: pieces = N × A000330 (square pyramidal numbers); pieces in all = N × A002415
  (4-dimensional pyramidal numbers); scaled-polytope corners: 5-cell = A008487 from its second term (= 5 × A004006), 16-cell = A008412
  (coordination sequence of the 4D cubic lattice: points on the surface of the cross-polytope; = 8 × A006527), tesseract and 24-cell
  = 48 × A005900 (octahedral numbers), 600-cell = 120 × A004068 and 120-cell = 1440 × A004068 (atoms in a decahedron with n shells).
  NO match: corners of whole shell and corners of the filled build, all six polytopes (38 searches without a match).
  No OEIS entry is proposed here (DICTO decides; these are multiples of known sequences or cubic and quartic polynomials).
Not done: the angle sequence (distinct rays seen along an axis) of the 4D shells; faces and contacts per shell.

## 4. The Ogdoecontahedron loose end (scripts/og_h4.py, results/og_h4.json, FINAL ok)

What was asked (DICTO 11 Nov: "so is it possible that the OG is the same form as a 4D polytope"): does any slice or shadow of a
uniform polytope of the 600-cell family (the 15 with the symmetry H4), taken along a 600-cell vertex (the axis with icosahedral
symmetry), have the OG's 102 corners and 80 faces (20 hexagons, 60 kites)? The study was parked on 12 Nov: its float hulls gave
wrong face counts.
Method (exact, no hull; integers in ℤ[φ]). The corners of a slice of a convex polytope are its vertices on the hyperplane and
the points where the hyperplane crosses its edges, so the corner count of every slice follows from the vertices and edges alone, and
is constant between two vertex layers. A projected vertex is a corner of the shadow exactly when the projected edges leaving its
fibre lie in an open half-space (tested with exact cross products). Vertices and edges by Wythoff's construction (orbits of a
point and of its edges under the four mirrors).
Result: **no slice and no shadow has 102 corners**: 1,187 slices (every vertex layer and every gap between layers, all 15
polytopes) and 15 shadows. Corner counts that occur in slices: 12, 20, 30, 32, 42, 60, 72, 80, 120, 132, 140, 150, 180, 192, …;
shadows: 42, 80, 132, 140, 192, 200, 240, 240, 300, 300, 360, 360, 420, 420, 480. So the OG is not such a slice or shadow.
Controls: vertex and edge counts of all 15 equal the standard tables (120/720 … 14400/28800); every vertex has the same number
of edges and all edges one length; the half-space test is right on a cube corner, a face point, an edge point and an inside point;
shadow corners fall in sets whose sizes are sums of the icosahedral orbit sizes 12, 20, 30, 60, 120; the 600-cell's shadow has
42 corners and the 120-cell's 80, the known envelopes (pentakis icosidodecahedron; chamfered dodecahedron).
Does the growth settle it? Not by itself: the growth concerns pieces from a centre, the OG question a hull. What settles it is the
exact count. The link that stays: the OG has its own heptahedra build (#126, Figure 14: 360 pieces), and the hull of the 600-cell
body is the rectified 600-cell, one of the 15 tested.
Scope: slices at right angles to a 600-cell vertex axis and the shadow along it, as the parked study set it; other axes have no
icosahedral symmetry and were not tested. The parked row can leave the parked list (DICTO decides); here only its last_looked
is updated.

## Credits and sources
H. S. M. Coxeter, Regular Polytopes (the six polytopes, sections, volumes, Wythoff's construction); M. Dehn (1901) and
J.-P. Sydler (Comment. Math. Helv. 40 (1965) 43–80) for three dimensions; H. Hadwiger for the invariant in higher dimensions;
B. Jessen, The algebra of polyhedra and the Dehn–Sydler theorem, Math. Scand. 22 (1968) 241–256, and Zur Algebra der Polytope,
Nachr. Akad. Wiss. Göttingen (1972) 47–53 (four dimensions); H. E. Debrunner, Arch. Math. 35 (1980) 583–587; J. C. Lagarias and
D. Moews, Polytopes that fill ℝⁿ and scissors congruence, Discrete Comput. Geom. 13 (1995) 573–583 (with their acknowledgment of
priority, 14 (1995) 359–360); I. Niven for the rational angles; J. H. Conway and S. Torquato (the regular piece) and M. Goldberg
(1978, halves of parallelepipeds), as in #126; OEIS A000330, A002415, A004006, A004068, A005900, A006527, A008412, A008487.
Checked on Crossref today: Lagarias–Moews, Jessen 1968, Debrunner, Sydler. Not opened today: the papers themselves (their
statements are used as generally cited), Jessen 1972, and the names of the two known shadow envelopes.

FILES: scripts/q5.py (exact ℚ(√5) arithmetic, the polytopes), piece4d.py, growth4d.py, growth_summary.py (the table of sequences and the corner formula, with a failing control), shadow.py, og_h4.py, oeis_search.py;
results/piece4d.json, growth_5-cell.json, growth_16-cell.json, growth_tesseract.json, growth_24-cell.json, growth_600-cell.json,
growth_120-cell.json, growth_summary.json, shadow.json, og_h4.json, oeis_search.json. Every run took under a minute.
