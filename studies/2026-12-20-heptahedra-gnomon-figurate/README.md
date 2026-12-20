# Heptahedra gnomon figurate numbers (20 Dec 2026)

> **SUPERSEDED 21 Dec 2026 (DICTO decision 1a):** the shells here leave out #126's turned window fillers (Theorems 7(b), 8: "skin d ... the filled shell"). Terms, counts and worksheets from this study are NOT DICTO's construction and must not be used or submitted. Whole-shell recompute: studies/2026-12-21-heptahedra-whole-shells.


DICTO's idea (20 Dec 2026), his words: "surely 3d heptahedral gnomons could give figures". He chose: FIGURATE NUMBERS (not
pictures). The idea is DICTO's; the counting and the proofs below were done with Claude (Anthropic).

PURPOSE: treat each shell of DICTO's heptahedra construction as the GNOMON of the growing solid (the piece added to pass from
one figure to the next, as an L-shaped border turns a square into the next square) and find the figurate-number families it
gives for each Platonic solid: exact counts, proved closed forms, generating functions, an OEIS search.

KNOWN / NEW. Known: the piece counts are N·T(n+1) per shell and N·Tet(n+1) for the figure (triangular and tetrahedral numbers
times the number N of body pieces). New here: the GEOMETRIC counts (corners, edges, faces, inner and outer faces, Euler
characteristic, boundary corners) of the gnomon and of the growing figure; every one is a polynomial in n, the same polynomial
for all five solids with N put in; all are proved by a counting argument (below) and equal every computed term.

## Definitions
- Body, shells: as in studies/2026-12-20-heptahedra-angle-sequence. One cut piece per cone (O; T1, T2, T3): triangle-faced
  solids use the whole face cone, the cube and the dodecahedron are split at the face centre. Body pieces N: D 60, I 20, C 24,
  T 4, O 8. Shell n = the body pieces moved by (2/3)(a T1 + b T2 + c T3), a + b + c = n: (n+1)(n+2)/2 copies of each.
- Gnomon n = shell n taken alone. Figure n = core (shell 0) + shells 1..n.
- Cone coordinates (unit = one third of T1, T2, T3): the piece (a, b, c) is the HALF BOX p + {0 ≤ x, y, z ≤ 2, x + y + z ≤ 3},
  p = 2(a, b, c): apex p, three long edges p to p + 2e_i, three triangles (in the planes x_i = p_i + 2), three pentagons (in
  the planes x_k = p_k), one hexagon (the cut x + y + z = 2n + 3). 10 corners, 15 edges, 7 faces.
- Corners, edges, faces are counted as point sets: two pieces share one when the point sets are equal.
- Gnomon counts: Vs, Es, Fs (its own corners, edges, faces; a corner it shares with the shell below still counts); a face is
  INNER if two pieces of the gnomon have it, OUTER if one has it. Vs_new = corners that no earlier shell has.
- Figure counts: V, E, F (literal piece corners, edges, faces).
- Convention for the Euler characteristic of the figure. The literal faces of the figure do not meet face to face: the
  triangle of a piece lies inside the pentagon of the piece above it, and a corner of the shell below lies at the middle of a
  long edge. The CELL COMPLEX of the figure cuts each long edge at such a corner and each pentagon along the triangle's third
  edge (pentagon = triangle + hexagon). Its cells: corners (V), cut edges (ER), cut faces (FR), pieces (C). A cut face is
  INNER if it lies in two pieces, OUTER if in one (the outer faces are exactly the boundary of the figure, including the walls
  of the pits and tunnels). chi = V − ER + FR − C. The gnomon alone needs no cuts (checked), so chi_s = Vs − Es + Fs − Cs.
- B = boundary corners of the figure = corners that lie on an outer face.

## Results (n ≥ 0; N = 60, 20, 24, 4, 8 for D, I, C, T, O; [n=0] = 1 at n = 0, else 0)
All PROVED (section Proof) and equal to every computed term (D n = 0..32; I, C, T, O n = 0..40). An independent polynomial fit
(from the terms n = 1..3 or 1..4 only) also reproduces every later term.

Gnomon n:
| count | closed form | generating function |
|---|---|---|
| pieces Cs | N(n+1)(n+2)/2 | N/(1−x)^3 |
| corners Vs | N(5n²+11n+7)/2 + 4 − [n=0] | (N/2)(7+2x+x²)/(1−x)^3 + 4/(1−x) − 1 |
| new corners Vs_new | N(n+1)(4n+7)/2 + 2 + [n=0] | (N/2)(7+x)/(1−x)^3 + 2/(1−x) + 1 |
| edges Es | N(12n²+27n+16)/2 + 2 | (N/2)(16+7x+x²)/(1−x)^3 + 2/(1−x) |
| faces Fs | N(n+1)(7n+11)/2 | (N/2)(11+3x)/(1−x)^3 |
| inner faces Fs_in | 3N(n+1)/2 | (3N/2)/(1−x)^2 |
| outer faces Fs_out | N(n+1)(7n+8)/2 | N(4+3x)/(1−x)^3 |
| Euler characteristic chi_s | 2 − N·n(n+1)/2 − [n=0] | 2/(1−x) − Nx/(1−x)^3 − 1 |

Figure n (core + shells 1..n):
| count | closed form | generating function |
|---|---|---|
| pieces C | N(n+1)(n+2)(n+3)/6 | N/(1−x)^4 |
| corners V | N(n+1)(n+2)(8n+21)/12 + 2n + 3 | (N/2)(7+x)/(1−x)^4 + (3−x)/(1−x)^2 |
| edges E (= ER) | N(n+1)(8n²+31n+32)/4 + 2(n+1) | (N/2)(16+7x+x²)/(1−x)^4 + 2/(1−x)^2 |
| faces F (= FR) | N(n+1)(n+2)(14n+33)/12 | (N/2)(11+3x)/(1−x)^4 |
| inner faces FR_in | N(n+1)(n+2)(2n+3)/4 | (3N/2)(1+x)/(1−x)^4 |
| outer faces FR_out | 2N(n+1)(n+2)(n+3)/3 = 4C | 4N/(1−x)^4 |
| literal faces shared whole (F_shared) | 3N(n+1)(n+2)/4 | (3N/2)/(1−x)^3 |
| Euler characteristic chi | 1 − N·n(n+1)(4n+5)/12 | 1/(1−x) − (N/2)x(3+x)/(1−x)^4 |
| boundary corners B | V − 1 − (N/2 + 2)n | g.f. of V − 1/(1−x) − (N/2+2)x/(1−x)^2 |

What the numbers say.
- The figure is the running sum of its gnomons for edges and faces (E(n) = Σ Es, F(n) = Σ Fs: no edge or face is repeated
  between shells); for corners V(n) = Σ Vs_new.
- Cutting changes no count: ER = E and FR = F (each cut long edge gives one piece that was already an edge and one new piece;
  each cut pentagon gives a triangle that was already a face and one new hexagon). So the literal counts obey Euler's formula
  as they stand.
- The core is a ball (chi = 1). Gnomon n ≥ 1 has chi_s = 2 − N·T(n): the value of a spherical shell (2) lowered by one for each
  of N·T(n) windows; in each cone the T(n+1) pieces of the shell touch only along edges and leave T(n) windows between them
  (reading of the number; the homology groups themselves were not computed).
- The figure has chi = 1 − (N/2)·n(n+1)(4n+5)/6: 1 − chi is N/2 times OEIS A016061 (3, 13, 34, 70, 125, ...).
- Every piece keeps 4 outer faces on average (FR_out = 4C): the boundary of the figure grows like its volume. Inner faces =
  (3N/2) times the square pyramidal numbers 1, 5, 14, 30, ... (A000330). Only the centre and the n corners on each of the
  N/2 + 2 centre beams (rays through corners and face centres) are not on the boundary.

First terms (n = 0..7; all terms in results/terms.txt):

D (N = 60)
- Vs 213, 694, 1474, 2554, 3934, 5614, 7594, 9874 · Vs_new 213, 662, 1352, 2282, 3452, 4862, 6512, 8402
- Es 482, 1652, 3542, 6152, 9482, 13532, 18302, 23792 · Fs 330, 1080, 2250, 3840, 5850, 8280, 11130, 14400
- Fs_in 90, 180, 270, ... · Fs_out 240, 900, 1980, 3480, 5400, 7740, 10500, 13680 · chi_s 1, −58, −178, −358, −598, −898, −1258, −1678
- V 213, 875, 2227, 4509, 7961, 12823, 19335, 27737 · E 482, 2134, 5676, 11828, 21310, 34842, 53144, 76936
- F 330, 1410, 3660, 7500, 13350, 21630, 32760, 47160 · FR_in 90, 450, 1260, 2700, 4950, 8190, 12600, 18360
- FR_out 240, 960, 2400, 4800, 8400, 13440, 20160, 28800 · chi 1, −89, −389, −1019, −2099, −3749, −6089, −9239
- B 212, 842, 2162, 4412, 7832, 12662, 19142, 27512

I (N = 20)
- Vs 73, 234, 494, 854, 1314, 1874, 2534, 3294 · Vs_new 73, 222, 452, 762, 1152, 1622, 2172, 2802
- Es 162, 552, 1182, 2052, 3162, 4512, 6102, 7932 · Fs 110, 360, 750, 1280, 1950, 2760, 3710, 4800
- Fs_in 30, 60, 90, ... · Fs_out 80, 300, 660, 1160, 1800, 2580, 3500, 4560 · chi_s 1, −18, −58, −118, −198, −298, −418, −558
- V 73, 295, 747, 1509, 2661, 4283, 6455, 9257 · E 162, 714, 1896, 3948, 7110, 11622, 17724, 25656
- F 110, 470, 1220, 2500, 4450, 7210, 10920, 15720 · FR_in 30, 150, 420, 900, 1650, 2730, 4200, 6120
- FR_out 80, 320, 800, 1600, 2800, 4480, 6720, 9600 · chi 1, −29, −129, −339, −699, −1249, −2029, −3079
- B 72, 282, 722, 1472, 2612, 4222, 6382, 9172

C (N = 24)
- Vs 87, 280, 592, 1024, 1576, 2248, 3040, 3952 · Vs_new 87, 266, 542, 914, 1382, 1946, 2606, 3362
- Es 194, 662, 1418, 2462, 3794, 5414, 7322, 9518 · Fs 132, 432, 900, 1536, 2340, 3312, 4452, 5760
- Fs_in 36, 72, 108, ... · Fs_out 96, 360, 792, 1392, 2160, 3096, 4200, 5472 · chi_s 1, −22, −70, −142, −238, −358, −502, −670
- V 87, 353, 895, 1809, 3191, 5137, 7743, 11105 · E 194, 856, 2274, 4736, 8530, 13944, 21266, 30784
- F 132, 564, 1464, 3000, 5340, 8652, 13104, 18864 · FR_in 36, 180, 504, 1080, 1980, 3276, 5040, 7344
- FR_out 96, 384, 960, 1920, 3360, 5376, 8064, 11520 · chi 1, −35, −155, −407, −839, −1499, −2435, −3695
- B 86, 338, 866, 1766, 3134, 5066, 7658, 11006

T (N = 4)
- Vs 17, 50, 102, 174, 266, 378, 510, 662 · Vs_new 17, 46, 92, 154, 232, 326, 436, 562
- Es 34, 112, 238, 412, 634, 904, 1222, 1588 · Fs 22, 72, 150, 256, 390, 552, 742, 960
- Fs_in 6, 12, 18, ... · Fs_out 16, 60, 132, 232, 360, 516, 700, 912 · chi_s 1, −2, −10, −22, −38, −58, −82, −110
- V 17, 63, 155, 309, 541, 867, 1303, 1865 · E 34, 146, 384, 796, 1430, 2334, 3556, 5144
- F 22, 94, 244, 500, 890, 1442, 2184, 3144 · FR_in 6, 30, 84, 180, 330, 546, 840, 1224
- FR_out 16, 64, 160, 320, 560, 896, 1344, 1920 · chi 1, −5, −25, −67, −139, −249, −405, −615
- B 16, 58, 146, 296, 524, 846, 1278, 1836

O (N = 8)
- Vs 31, 96, 200, 344, 528, 752, 1016, 1320 · Vs_new 31, 90, 182, 306, 462, 650, 870, 1122
- Es 66, 222, 474, 822, 1266, 1806, 2442, 3174 · Fs 44, 144, 300, 512, 780, 1104, 1484, 1920
- Fs_in 12, 24, 36, ... · Fs_out 32, 120, 264, 464, 720, 1032, 1400, 1824 · chi_s 1, −6, −22, −46, −78, −118, −166, −222
- V 31, 121, 303, 609, 1071, 1721, 2591, 3713 · E 66, 288, 762, 1584, 2850, 4656, 7098, 10272
- F 44, 188, 488, 1000, 1780, 2884, 4368, 6288 · FR_in 12, 60, 168, 360, 660, 1092, 1680, 2448
- FR_out 32, 128, 320, 640, 1120, 1792, 2688, 3840 · chi 1, −11, −51, −135, −279, −499, −811, −1231
- B 30, 114, 290, 590, 1046, 1690, 2554, 3670

## Proof (counting argument)
Setting. The N cones form a fan round O: W = 3N/2 walls (each in two cones), R = N/2 + 2 rays (the centre beams), by Euler's
formula for the triangulated sphere. A point of a cone has one coordinate triple (x, y, z) ≥ 0 and belongs to exactly one
STRATUM: the centre (all zero), an open ray (one nonzero coordinate), an open wall (two), a cone interior (three); points of
different cones are equal iff they lie on a common ray or wall with equal coordinates there. The half box and the shell rule
are symmetric in the three coordinates, so the description on a wall or ray is the same from every cone that holds it.
Hence every count = N·(number in one cone interior) + W·(number in one open wall) + R·(number on one open ray) + (centre),
where a corner, edge or face is filed under the smallest stratum closure that holds it. Notation: i, j, k = the three axes;
"even point" = all coordinates even; "odd point" = exactly one odd coordinate; sum = x + y + z.

(1) Corners of shell n. From the piece: the apex p (even, sum 2n); p + 2e_i (even, sum 2n+2: every even point of sum 2n+2);
p + 2e_i + e_j (odd point, sum 2n+3, with an even coordinate ≥ 2: every odd point of sum 2n+3 whose two even coordinates are
not both 0). Numbers (n ≥ 1): even of sum 2n: interior C(n−1, 2), wall n−1, ray 1; even of sum 2n+2: interior C(n, 2), wall n,
ray 1; odd of sum 2n+3: interior 3·n(n+1)/2 (odd coordinate 2t+1 on one of 3 axes, the other two = 2u, 2v, u, v ≥ 1,
u + v = n+1−t: n−t ways, t = 0..n−1), wall 2(n+1) (odd coordinate on one of the 2 axes of the wall, the other even ≥ 2), ray 0.
Sum: interior (5n²−n+2)/2, wall 4n+1, ray 2, so Vs = N(5n²−n+2)/2 + (3N/2)(4n+1) + 2(N/2+2) = N(5n²+11n+7)/2 + 4.
For n = 0 the even points of sum 0 reduce to the centre: Vs(0) = 1 + R + 2W = 7N/2 + 3, one less than the formula.
(2) New corners. Shells give sums 2m, 2m+2, 2m+3; shell n repeats exactly the even points of sum 2n (corners p + 2e_i of
shell n−1). Vs_new = Vs − [N·C(n−1, 2) + W(n−1) + R] = N(n+1)(4n+7)/2 + 2 (n ≥ 1), and V(n) = Σ Vs_new =
N(n+1)(n+2)(8n+21)/12 + 2n + 3 (sum of the quadratic, plus the centre).
(3) Edges of shell n, four kinds per piece. L: p to p + 2e_i (3). A: E to E + e_j with E = p + 2e_i, i ≠ j (6). H: the third
edge of a triangle, {Q + e_j, Q + e_k}, Q = p + 2e_i (3). G: the hexagon edge in a pentagon's plane, {M + e_i, M + e_j},
M = p + e_i + e_j (3). Equal edges: the endpoints fix the kind (parities) and then the piece, except A, where E − 2e_i and
E − 2e_k (i, k ≠ j) both have the edge; edges of different shells have different sums. Distinct edges by stratum:
L: ray 1 (p = n·e_i), wall 2n, interior 3n(n−1)/2 (p_j, p_k ≥ 1). A: pairs (E, j), E = 2e even of sum 2n+2, E not on the
ray j: interior 3n(n+1)/2 (e_i, e_k ≥ 1), wall 2(n+1), ray 0. H: always interior, 3(n+1)(n+2)/2. G: wall n+1 (p_k = 0),
interior 3n(n+1)/2. Sum: interior 6n²+6n+3, wall 5n+3, ray 1: Es = N(6n²+6n+3) + (3N/2)(5n+3) + N/2 + 2 =
N(12n²+27n+16)/2 + 2. E(n) = Σ Es = N(n+1)(8n²+31n+32)/4 + 2(n+1).
(4) Faces of shell n. Hexagons and triangles are interior and belong to one piece: 4·(n+1)(n+2)/2. A pentagon in the plane
x_k = p_k is interior if p_k ≥ 1 (3·n(n+1)/2 of them, one piece each) and lies in a wall if p_k = 0 (n+1 per wall, shared by
the two cones: the INNER faces of the gnomon). Fs = N(n+1)(7n+8)/2 + (3N/2)(n+1) = N(n+1)(7n+11)/2; Fs_in = 3N(n+1)/2;
Fs_out = N(n+1)(7n+8)/2. Faces of different shells differ (different sums), so F(n) = Σ Fs = N(n+1)(n+2)(14n+33)/12 and the
literal faces shared whole are the wall pentagons, 3N(n+1)(n+2)/4.
(5) The gnomon is a cell complex as it stands: the middle p + e_i of a long edge is an odd point of sum 2n+1 (a corner of
shell n−1 only), and the chord {p + e_i, p + e_j} of a pentagon is an H edge of shell n−1 only. So
chi_s = Vs − Es + Fs − Cs = 2 − N·n(n+1)/2 (n ≥ 1; 1 for the core).
(6) Cell complex of the figure. The only places where pieces of the figure meet without sharing a whole face or edge: (a) the
middle p + e_i of a long edge of shell m ≥ 1 that is not on a ray is a corner of shell m−1; the edge is cut into p to p + e_i,
which IS the A edge (E = p, j = i) of shell m−1, and p + e_i to p + 2e_i, which is new. (b) a pentagon with p_k ≥ 1 holds
the triangle of the piece p − 2e_k; it is cut into that triangle, which IS a face already, and a new hexagon. No other
corner lies inside an edge (the other edges join neighbouring lattice points) or inside a face (the only lattice point
inside a pentagon, p + e_i + e_j, has two odd coordinates and is no corner; the only edge across it is the chord). So ER = E
and FR = F, and chi = V − E + F − C = 1 − N·n(n+1)(4n+5)/12 (algebra on the four closed forms).
(7) Inner and outer faces of the figure. Inner: the wall pentagons (3N/2 · (n+1)(n+2)/2) and the triangles of shells 0..n−1,
each covered by the pentagon above (3N · n(n+1)(n+2)/6): FR_in = N(n+1)(n+2)(2n+3)/4. Outer: every hexagon, the triangles of
shell n, the new hexagons of the cut pentagons: N[Tet(n+1) + 3T(n+1) + 3Tet(n)] = 4N·Tet(n+1) = 4C.
(8) Boundary corners. Every odd corner lies on the hexagon of its piece. An even corner E = p' + 2e_i with a second nonzero
coordinate lies on the new hexagon of a cut pentagon of p'. An even corner on a ray, E = 2m·e_i, lies only on apexes, whole
wall pentagons (inner) and the triangles of the pieces (2m−2)e_i, outer only when m = n+1. The centre lies on wall pentagons
only. So the corners off the boundary are the centre and 2m·e_i, 1 ≤ m ≤ n, on each ray: B = V − 1 − (N/2+2)n.

## Method and controls (exact)
scripts/gnomon_fig.py (geometry from scripts/hgeom.py, exact integer / Q(√5) vectors, unchanged from the angle-sequence
study). Corners are identified by the rays that carry their nonzero cone coordinates; for shells 0..8 this identity is
compared with the exact coordinates (same key ⇔ same exact point: true for all five solids). The cuts of the cell complex are
found by testing the figure (is the middle of a long edge a corner; is the chord of a pentagon an edge), not by the rule of
the proof. Runs: D shells 0..32, I, C, T, O shells 0..40; each ends FINAL ok (results/run_*.log, gnomon_fig_*.json).
scripts/closed_forms.py (results/closed_forms.log, closed_forms.json, terms.txt; FINAL ok):
- every proved formula = every term (17 sequences × 5 solids: 85 of 85); the counts by stratum of proof steps (1), (3), (4)
  equal the measured counts by stratum for every shell;
- independent fit: polynomial through the terms n = 1..d+1 (d = degree) reproduces all later terms, 85 of 85;
- every generating function, expanded as a series, gives the terms back;
- pieces: N·T(n+1) per shell and N·Tet(n+1) for the figure recovered;
- Euler characteristic, two decompositions: chi of the cell complex equals chi_fine of a second, finer decomposition built
  without any cutting rule (each piece = 12 tetrahedra and octahedra of the planes x, y, z, x + y + z = integer), shells 0..8,
  all solids; the core gives 1 (a ball);
- the gnomon corners of shells 0..2 equal the "distinct nodes per shell" of the angle-sequence study (D 213, 694, 1474;
  I 73, 234, 494; C 87, 280, 592; T 17, 50, 102; O 31, 96, 200);
- face incidences: 2·Fs_in + Fs_out = 7·Cs;
- deliberately wrong formulas rejected: Vs with 7 changed to 8 fails at every term; Vs without the n = 0 correction fails at
  exactly one term; chi with 4n+5 changed to 4n+4 fails at every n ≥ 1.

## OEIS (results/oeis_search.jsonl: every query URL and its hits; oeis.org/search?q=<terms>&fmt=json, 20 Dec 2026)
122 searches: for each solid the first 9 terms of Vs, Es, Fs, Fs_out, |chi_s|, Vs_new, V, E, F, FR_in, FR_out, |chi|, B, each
also divided by the gcd of its terms, and 12 per-piece sequences (the polynomial with N taken out). 90 gave no result.
Known sequences met (credit to the OEIS and its contributors; none of these is claimed):
- A000217 triangular numbers: (2 − chi_s)/N = T(n); A000292 tetrahedral numbers: C/N and FR_out/(4N);
- A000330 square pyramidal numbers: FR_in/(3N/2) (so FR_in itself is in the OEIS for I as A316459, for T as A055112, for O as
  A300758);
- A016061 n(n+1)(4n+5)/6: 2(1 − chi)/N; A022265 n(7n+1)/2: Fs_out/N; A092277 7n²+n: 2Fs_out/N; A033954 n(4n+3):
  2(Vs_new − 2)/N; A244805 (12n²+3n+1): 2(Es − 2)/N; A059270: 2FR_in/N;
- single solids, quadratics met by chance: T |chi_s| = A090288, T |chi_s|/2 = A028387, O |chi_s|/2 = A142463, C |chi_s|/2 =
  A103115, O Es/6 = A188135.
No result (first 9 or 10 terms, raw and divided by the gcd), for every solid: gnomon corners Vs, gnomon edges Es (but O/6),
gnomon faces Fs, new corners Vs_new, figure corners V, figure edges E, figure faces F, boundary corners B, |chi| of the figure;
and the per-piece forms 5n²+11n+7, (n+1)(7n+11), (n+1)(n+2)(8n+21)/6, (n+1)(8n²+31n+32), (n+1)(n+2)(14n+33)/6.

CANDIDATE new entries (closed form proved; DICTO decides; nothing was submitted). In order of interest:
1. Corners of the growing figure, V(n) = N(n+1)(n+2)(8n+21)/12 + 2n + 3, one entry per solid:
   D 213, 875, 2227, 4509, ...; I 73, 295, 747, 1509, ...; C 87, 353, 895, 1809, ...; T 17, 63, 155, 309, ...; O 31, 121, 303, 609, ...
2. Corners of the gnomon, Vs(n) (D 213, 694, 1474, ...; I 73, 234, 494, ...; C 87, 280, 592, ...; T 17, 50, 102, ...; O 31, 96,
   200, ...): the "distinct nodes per shell" of the angle-sequence study, now with a proved formula.
3. Euler characteristic of the growing figure, chi(n) = 1 − N·n(n+1)(4n+5)/12 (T 1, −5, −25, −67, −139, ...): the tunnels of the
   figure counted; N/2 times the known A016061, shifted by 1.
4. Edges E(n) and faces F(n) of the figure, boundary corners B(n).
The per-piece polynomials are the natural single entries if one sequence should stand for all five solids, e.g.
(n+1)(n+2)(8n+21)/6 = 7, 29, 74, 150, 265, 427, ... (twice the corners of the figure per body piece, the centre beams left out).

## Follow-ups
- Lean (not started; short): the cleanest statement is the gnomon corner count. (a) the algebra, e.g. chi = V − E + F − C from
  the four closed forms and V(n) = Σ Vs_new (ring identities over ℚ); (b) the counting lemmas of step (1) as cardinalities of
  finite sets of triples (even or odd points of a given sum by number of zero coordinates); (c) the fan step
  count = N·interior + W·wall + R·ray + centre. (a) and (b) are small; (c) needs the cones as a structure.
- The cube and dodecahedron hexagons of one face of the solid lie in one plane (4 or 5 cones per face); counted here as
  separate faces, as the pieces have them.
- Homology of the gnomon and of the figure (the tunnels themselves), to turn the reading of chi_s = 2 − N·T(n) into a proof.

FILES: scripts/gnomon_fig.py, hgeom.py (copy), closed_forms.py, oeis_search.py; results/gnomon_fig_{D,I,C,T,O}.json,
run_{D,I,C,T,O}.log, closed_forms.json, closed_forms.log, terms.txt, oeis_queries.json, oeis_search.jsonl.
