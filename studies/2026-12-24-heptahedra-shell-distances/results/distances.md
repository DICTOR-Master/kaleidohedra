# Whole shells of the DICTO Heptahedra: distances, corners, faces (24 Dec 2026)

Avenue 2 of the avenues map (study 2026-12-21-heptahedra-whole-shells). Same growth, same construction, new counts. Order D, I, C, T, O.
Whole shell n as #126 (Theorems 7-8): in each cone (O, T1, T2, T3) of a body tetrahedron, 3x lattice coordinates p in the basis
T1, T2, T3 (point = (p1 T1 + p2 T2 + p3 T3)/3): build pieces with corners 2a + o, a1 + a2 + a3 = n, and turned window pieces with
corners 2m + (2,2,2) - o, m1 + m2 + m3 = n - 1; o the ten corner offsets of the piece {x in [0,2]^3, x1 + x2 + x3 <= 3}.
c = number of body pieces (cones): D 60, I 20, C 24, T 4, O 8. r = number of distinct corners of the body tetrahedra other than O
(rays of the cones): D 32, I 12, C 14, T 4, O 6.

Terms computed exactly: D n = 0..80, I 0..100, C 0..120, T and O 0..200 (job hsd-counts, FINAL ok, results/counts.json,
counts-run.log). Controls, all as required: the angle terms (reading R1) recomputed from the corner set of this run equal the
21 Dec whole-shell terms at every shell of all five solids (must pass); a pure-Python exact recount of corners and distances for
n <= 5 equals the numpy counts (must pass); every lattice unit triangle of a piece face occurs at most twice (no overlap; must
pass); build pieces alone give other corner counts at every n >= 1 (must fail, fails); one window piece of whole shell 1 removed
changes the exposed surface (must fail, fails).

## (b) Distinct corner positions: PROVED, exact on all terms

corners(0) = 3c + r + 1, and for n >= 1

    corners(n) = c (9n^2 + 15n + 5)/2 + 2r

- D: 270n^2 + 450n + 214   (213, 934, 2194, 3994, 6334, 9214, 12634, ...)
- I: 90n^2 + 150n + 74     (73, 314, 734, 1334, 2114, 3074, ...)
- C: 108n^2 + 180n + 88    (87, 376, 880, 1600, 2536, 3688, ...)
- T: 18n^2 + 30n + 18      (17, 66, 150, 270, 426, 618, ...)
- O: 36n^2 + 60n + 32      (31, 128, 296, 536, 848, 1232, ...)

Proof. Within one cone the corners lie on the five planes p1 + p2 + p3 = 2n, ..., 2n + 4 (build: 2n, 2n+2, 2n+3; window: 2n+1,
2n+2, 2n+4). Level by level (n >= 1):
level 2n: all even p, (n+1)(n+2)/2; level 2n+2: all even p, (n+2)(n+3)/2 (every b with b1+b2+b3 = n+1 has some b_i >= 1, so p =
2b is a build corner 2a + 2e_i); level 2n+3: p = 2b + e_j with b1+b2+b3 = n+1 and b != (n+1)e_j (a build corner 2a + 2e_i + e_j
needs some p_i >= 2, i != j), 3((n+2)(n+3)/2 - 1); level 2n+1: p = 2b + e_j, b1+b2+b3 = n, b != n e_j (window corners), 3((n+1)(n+2)/2 - 1);
level 2n+4: p = 2b, all b_i >= 1, b1+b2+b3 = n+2, n(n+1)/2. Sum: (9n^2 + 33n + 20)/2 per cone (checked, all n).
Cones meet only on their walls. Points inside a wall (one coordinate 0): levels 2n: n-1, 2n+2: n, 2n+1: 2n, 2n+3: 2n+2, 2n+4: none;
total 6n + 1, each shared by exactly 2 cones (3c/2 walls; the wall lattice is the same from both sides, being spanned by the same
two body corners). Points on a ray (two coordinates 0): levels 2n and 2n+2 only (at 2n+1 and 2n+3 the excluded b is the ray
point; level 2n+4 has all coordinates >= 2): 2 per ray, shared by the k_X cones at that ray, sum of k_X = 3c. Hence
corners(n) = c(9n^2+33n+20)/2 - (3c/2)(6n+1) - 2(3c - r) = c(9n^2+15n+5)/2 + 2r. For n = 0 the same count with O shared by all
cones gives 3c + r + 1. QED. Checked on every term (results/formulas.json); out-of-sample control: a quadratic fitted on n = 1..40
predicts all later terms (0 misses), the same test that the distances fail below.

## (c) Faces and surface per shell: PROVED, exact on all terms

Each piece has 7 faces (3 pentagons, 3 triangles, 1 hexagon). Total faces 7c(n+1)^2. A face is "free" if it touches no other
piece of the same shell over any area, "whole" if all of it lies on faces of other pieces of the same shell, "part" otherwise.

    free(n) = c (4n^2 + 5n + 4),   part(n) = 3c n(n+1),   whole(n) = 3c (2n+1)

- D: free 240, 780, 1800, 3300, 5280, ...; part 0, 360, 1080, 2160, ...; whole 180, 540, 900, 1260, ...
- I: free 80, 260, 600, 1100, ...; part 0, 120, 360, 720, ...; whole 60, 180, 300, 420, ...
- C: free 96, 312, 720, 1320, ...; part 0, 144, 432, 864, ...; whole 72, 216, 360, 504, ...
- T: free 16, 52, 120, 220, ...; part 0, 24, 72, 144, ...; whole 12, 36, 60, 84, ...
- O: free 32, 104, 240, 440, ...; part 0, 48, 144, 288, ...; whole 24, 72, 120, 168, ...

Proof. Faces lie on the cell walls x_i = 2k or on the plane x1+x2+x3 = 2|cell| + 3. Within a cone, two pieces of the same shell
touch over an area only as (window piece at m, build piece at m + e_i): the window's pentagon {y+z >= 1} on x_i = 2m_i + 2 meets the
build piece's pentagon {y+z <= 3}: both faces are partly shared (3 of 3.5 cell units). Build pieces of one shell sit in cells that
share at most an edge; hexagons pair a build piece of shell d with the window piece of shell d+1; the build triangle at x_i = 2
faces only cells of shells d+1 and d+2; the window triangle at x_i = 0 faces only shells d-1 and d-2. On a wall (coordinate i = 0)
the build pentagon (a_i = 0) and the window triangle (m_i = 0) coincide exactly with the same face of the same piece of the
neighbouring cone (same wall lattice, same shell): whole. Counting per cone: whole = 3(n+1) + 3n; part = 3 n(n+1)/2 (windows) +
3n(n+1)/2 (build pentagons with a_i >= 1); free = the rest. QED.

Exposed surface (the unit triangles of the faces that occur once; exact counts per face-plane class, results/counts.json): per
cone, (2n^2+2n+1) unit triangles in each of the three wall directions and 6(n+1)^2 in the hexagon direction (same contact count).
Hence, in units of the edge length of the solid, with W = total area of the inner walls of the cone subdivision and F = surface of the solid,

    S(n) = (2/9) W (2n^2 + 2n + 1) + (2/3) F (n + 1)^2

- D: S(n) = (35 + 13 sqrt5)/6 (2n^2+2n+1) + 2 sqrt(25 + 10 sqrt5) (n+1)^2
- I: S(n) = 5(1 + sqrt5)/6 (2n^2+2n+1) + (10 sqrt3/3) (n+1)^2
- C: S(n) = (4 sqrt2/3) (2n^2+2n+1) + 4 (n+1)^2
- T: S(n) = (sqrt2/6) (2n^2+2n+1) + (2 sqrt3/3) (n+1)^2
- O: S(n) = (2/3) (2n^2+2n+1) + (4 sqrt3/3) (n+1)^2

(The face coefficient is 2/3 of the solid's surface: 2 sqrt(25+10 sqrt5) = (2/3) 3 sqrt(25+10 sqrt5), 10 sqrt3/3 = (2/3) 5 sqrt3, etc.)
Checked: the unit-triangle counts per class equal the formula at every term (all five); the exact area equals the float sum of
the counted unit triangles at n = 7; controls (formula with 2n^2+2n in place of 2n^2+2n+1, free faces with +1) fail at every term.

## (a) Distinct distances from the centre

Terms n = 0..60 (exact squared distances in Z, or Z[sqrt5] for D and I; full lists to n = 80, 100, 120, 200, 200 in counts.json):

- D: 6, 18, 34, 55, 80, 110, 144, 182, 226, 273, 326, 382, 444, 510, 580, 653, 734, 818, 906, 997, 1094, 1198, 1304, 1410, 1529, 1650, 1772, 1901, 2036, 2170, 2316, 2460, 2613, 2770, 2927, 3087, 3264, 3438, 3614, 3791, 3986, 4173, 4374, 4575, 4775, 4990, 5204, 5408, 5643, 5871, 6105, 6342, 6584, 6826, 7079, 7329, 7593, 7858, 8126, 8377, 8676
- I: 3, 8, 14, 20, 29, 40, 47, 60, 77, 85, 102, 126, 131, 151, 184, 189, 212, 254, 254, 283, 333, 328, 360, 423, 415, 449, 522, 507, 544, 634, 610, 651, 752, 720, 765, 882, 839, 888, 1019, 968, 1023, 1171, 1103, 1163, 1332, 1252, 1309, 1495, 1403, 1468, 1677, 1569, 1630, 1860, 1740, 1808, 2059, 1922, 1991, 2269, 2110
- C: 6, 18, 30, 48, 69, 90, 114, 141, 167, 216, 251, 269, 339, 381, 420, 458, 549, 570, 663, 707, 758, 861, 935, 910, 1091, 1178, 1184, 1273, 1446, 1470, 1622, 1604, 1733, 1927, 2000, 1900, 2259, 2352, 2400, 2456, 2730, 2680, 2982, 2973, 3057, 3356, 3514, 3235, 3716, 3939, 3952, 4104, 4413, 4257, 4653, 4515, 4838, 5204, 5381, 5093, 5735
- T: 3, 6, 14, 16, 29, 29, 47, 48, 77, 69, 102, 95, 131, 125, 184, 158, 212, 196, 254, 232, 333, 274, 360, 321, 415, 380, 522, 430, 544, 480, 610, 546, 752, 610, 765, 694, 839, 758, 1019, 791, 1023, 928, 1103, 983, 1332, 1074, 1309, 1164, 1403, 1220, 1677, 1345, 1630, 1494, 1740, 1535, 2059, 1653, 1991, 1734, 2110
- O: 3, 8, 13, 18, 25, 33, 42, 51, 64, 70, 87, 101, 115, 130, 141, 159, 183, 202, 218, 233, 271, 275, 307, 333, 343, 381, 419, 432, 466, 475, 523, 548, 594, 610, 639, 694, 720, 757, 824, 790, 882, 929, 949, 982, 1020, 1062, 1126, 1178, 1211, 1195, 1331, 1341, 1409, 1480, 1437, 1540, 1656, 1635, 1718, 1717, 1820

Out of sample (fit on n = 0..40, predict 41..; quasi-polynomials of degree 2, every period with at least one in-sample check per
residue class, up to 10; degree 3 up to period 8; also from n = 5): NO fit for any solid. Best degree-2 fits miss D 34 of 40,
I 60 of 60, C 80 of 80, T 159 of 160, O 159 of 160 later terms (results/formulas.json). The same test finds the corner formula
with 0 misses (control).

### Structure, PROVED (checked on every term, results/dist_structure.json)

The rotation (and reflection) group of each solid permutes its cones transitively and the cone's corner set is symmetric under
permuting p1, p2, p3, so the distances of whole shell n are those of one cone. With s = p1 + p2 + p3 and Q = p1^2 + p2^2 + p3^2:

1. Icosahedron and tetrahedron. Both cones are equilateral (T_i.T_i = alpha, T_i.T_j = beta), so |X|^2 = ((alpha - beta) Q + beta s^2)/9.
   For I, beta = 8 + 2 sqrt5 (body coordinates) is irrational, so |X|^2 determines (Q, s): dist_I(n) = N(n), the number of
   distinct pairs (Q, s) over the cone's corners. For T, |X|^2 = (4Q - s^2)/9 (alpha = 3, beta = -1). Values of different levels
   can coincide only between the levels 2n and 2n+4 or 2n+1 and 2n+3 (the classes mod 16 / mod 8 separate the rest), and only
   when n is odd (parity of sum of squares against sum: for 2b, Q/4 = sum b^2 == sum b mod 2). Hence
   **dist_T(n) = dist_I(n) for every even n** (checked for all 51 even n <= 100), and dist_T(n) < dist_I(n) for every odd n
   computed (deficit 2, 4, 11, 12, 16, 31, ... ; must-fail control: no odd n with equality).
2. Cube: |X|^2 = s^2 + 2(p2^2 + p3^2) in the body coordinates (T1 the face centre (1,0,0), T2, T3 = (1,1,1), (1,1,-1)): on each
   level the distances are sums of two squares, doubled and shifted.
3. Octahedron: |X|^2 = Q (orthogonal cone).
4. Dodecahedron: |X|^2 = c s^2 + rho^2 (p2^2 + p3^2 + 2 cos72 p2 p3) (C = T1 the face centre, c = |C|^2, rho the pentagon's
   circumradius): on each level a relative norm form of Q(zeta5) over Q(sqrt5). The mirror p2 <-> p3 fixes the cone, so
   dist_D(n) = M(n) - delta(n) with the PROVED orbit count
   **M(n) = (9n^2 + 38n + 24 + [n odd]) / 4** (corners (9n^2+33n+20)/2 per cone, of which 5n/2 + 2 (n even) or (5n+5)/2 (n odd)
   on the mirror: levels 2n, 2n+2: floor(n/2)+1, floor((n+1)/2)+1; 2n+1: floor(n/2); 2n+3, 2n+4: floor((n+1)/2) each),
   and delta(n) >= 0 the number of further coincidences of exact distances in Z[sqrt5]:
   delta = 0 for n <= 6, then 1, 0, 1, 0, 1, 0, 0, 0, 2, 0, 0, 0, 2, 2, 0, 0, 5, ... ; largest 22 (n = 59 and 71); the largest values come at
   n = 11 mod 12 (n = 11, 23, 35, 47, 59, 71: 1, 5, 8, 15, 22, 22), though not only there (n = 39: 8, n = 79: 13).

### Status

- C, O, T, I: **PROVED: dist(n) is not a quasi-polynomial of any period.** Upper bound: on a level, the distinct values are
  values of one positive binary form (I, T, O: 3Q = s^2 + 2(u^2 + uv + v^2), u = p1 - p2, v = p2 - p3; C: x^2 + y^2) below a
  constant times n^2; by Landau (sums of two squares) and Bernays (any positive definite integral binary form) at most
  K n^2 / sqrt(log n) integers there are represented, so dist(n) = o(n^2) (5 levels). Lower bound: level 2n alone has about n^2/2
  lattice points and each value m is taken at most r(m) <= 6 d(m) = O(n^eps) times (divisor bound), so dist(n) >> n^(2-eps). A
  quasi-polynomial that is o(n^2) on every residue class has degree <= 1, hence is O(n): contradiction. (Proof by hand from
  these classical theorems; not in Lean.) The data agree: dist(n) sqrt(log n) / n^2 stays between 1.0 and 1.6 (O, T, I) and 3.1 and 3.8 (C), n = 10 to the last term,
  while dist(n)/n^2 falls (O 0.87 at n = 10 to 0.46 at n = 200).
- D: exact on all terms as M(n) - delta(n), M proved; **OPEN** whether delta(n) has a closed form. Obstacle: delta(n) counts the
  accidental solutions of |X|^2 = |Y|^2 in Z[sqrt5] (two simultaneous quadratic equations in the lattice coordinates of two
  corners not related by the mirror), a Diophantine count with no visible period (the larger values cluster at n = 11 mod 12); the
  Landau-type argument does not apply because the values are pairs (rational and sqrt5 parts), so most distinct corners do give
  distinct distances (delta is small: <= 22 up to n = 80). Fits for dist_D fail out of sample (34 of 40).
- OEIS (offline knowledge only, hint, nothing queried): no sequence known to me matches these terms; the corner and face counts
  are plain quadratics in n, the distance counts of C, O, T, I are of Landau type (compare the counts of numbers that are sums of
  two squares or norms x^2 + xy + y^2).

FILES: scripts/shell_counts.py (counts, controls), formulas.py (closed forms, out-of-sample tests, exact areas),
dist_structure.py (the identities above), angle_seq_20dec.py and layer2.py (copies of the 20 Dec construction, unchanged);
results/counts.json, counts-run.log, formulas.json, formulas-run.log, dist_structure.json, dist_structure-run.log,
whole_shells_R1.json (copy of the 21 Dec angle terms, the control).
