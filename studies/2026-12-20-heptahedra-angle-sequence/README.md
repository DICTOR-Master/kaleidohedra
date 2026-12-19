# Heptahedra angle sequence: exact terms (20 Dec 2026)

PURPOSE: make DICTO's new sequence legitimate: a precise definition, EXACT counts, many more terms, a formula search and an OEIS
search, ready for Lean and an OEIS entry. DICTO chose (20 Dec): term (a) = the number of distinct angles round the corner axis per
shell; (c) his opening 0, 72, 144, 216, 288, 360 for the comments. His words: "counting round the beams of my model at the very
centre closest to central nodes"; "counting upwards a few degrees at a time getting infinitely smaller divisions".
Float pilot: studies/2026-12-20-heptahedra-face-rings ("Pilot 2", beam_angles.py). Shell construction: studies/
2026-11-30-heptahedron-spacefiller/scripts/layer2.py (copied here unchanged, used for the float cross-check).

## Definition
- Body: the DICTO Heptahedra cluster of the solid: one cut piece per tetrahedron T = (O, T1, T2, T3), O the centre, T1..T3 corners
  (and, for the cube and dodecahedron, the face centre) of the solid; D 60, I 20, C 24, T 4, O 8 body pieces. A cut piece has the
  10 corners O, (2/3)Tx + (1/3)Ty (x = 1, 2, 3; y in {0, 1, 2, 3}, y != x; T0 = O).
- Shell n: the pieces (T, t), t = (2/3)(a T1 + b T2 + c T3), a + b + c = n, a, b, c >= 0 (layer2's rule: each piece spawns copies
  moved by (2/3)(Tx - T0); duplicates removed). (n+1)(n+2)/2 pieces per body piece; shell 0 = the body.
- Nodes of shell n: the corners of the pieces of shell n.
  - Reading R1 (the pilot's, recommended): a node counts in shell n if it is a corner of any shell-n piece, also when it is a
    corner of a shell-(n-1) piece too.
  - Reading R2: only nodes that are not corners of any earlier shell. Exactly, the old nodes are the centre corners t of the
    shell-n pieces (n >= 1): t = (2/3)Tx-corner of a shell-(n-1) piece. Proof: with f the face-plane gauge (f = 1 on the solid's
    face planes, linear on each face cone), a corner of shell n has 3f in {2n, 2n+2, 2n+3}; it can only coincide with a corner of
    shell n-1 at 3f = 2n, i.e. the centre corner. Checked by exact node sets for shells 0..10.
- Axis: the line from O through the corner A of the solid (I 5-fold, O 4-fold, D C T 3-fold). Nodes on the axis are left out.
- Angle of a node X: the angle of its projection on the plane perpendicular to the axis, measured counter-clockwise seen from A,
  from the projection of the reference node (the body node nearest the axis, on A's side); angles mod 360.
- a(n) = number of distinct angles in shell n. The count does not depend on the reference (another reference shifts every angle
  by the same amount); the reference only fixes where 0 deg lies in the listed opening.

## Method (exact)
scripts/angle_seq.py (job has-exact, FINAL ok, 5 min). Coordinates exact: cube in Z; octahedron and tetrahedron in Z after
scaling out sqrt 2; icosahedron and dodecahedron in Z[sqrt 5] after scaling (no sqrt 3 needed: the 3-fold axes are handled without
rotating). Each node is 3x = 2(a, b, c) + offset in the basis T1, T2, T3. Projection u = X.w, v = X.(A x w), w = (A.A)N0 - (N0.A)A:
exact, the v axis stretched by |A| > 0, which keeps equal directions equal and distinct ones distinct. Two nodes have the same angle
iff their (u, v) are positive multiples (2D cross product 0, dot > 0): key = (sign u, v/u in lowest terms in Z[sqrt 5]), or
(0, sign v) when u = 0.
Checks (all true): (1) exact nodes = the float layer2 nodes for shells 0..4 (all five solids; piece counts (n+1)(n+2)/2 x body);
(2) the solid's rotation about the axis by 360/fold, found as an exact matrix, maps the set of body pieces onto itself, so every
shell's node set and angle set is invariant (proof, not sample); (3) the R2 rule by exact node sets, shells 0..10;
(4) the float pilot's counts, shells 0..7. Opening: scripts/opening.py (sympy; whole degrees proved exactly).

## Results
Exact terms: results/terms.txt (full lists), results/angle_seq.json. Computed: D n = 0..80, I 0..100, C 0..120, T and O 0..200.
Float pilot vs exact: NO differences in shells 0..7 for any solid (the pilot's 1e-6 deg clustering was safe there).

R1 (first 21 terms):
- D: 162, 516, 1140, 1872, 3168, 4584, 6012, 8136, 10308, 12552, 15492, 18456, 21540, 25296, 29028, 32772, 37128, 41892, 46368, 51756, 57048
- I: 50, 140, 300, 500, 820, 1200, 1560, 2120, 2700, 3280, 4020, 4800, 5560, 6560, 7560, 8560, 9620, 10880, 12000, 13440, 14860
- C: 36, 96, 192, 300, 456, 636, 828, 1080, 1356, 1620, 1944, 2316, 2700, 3096, 3588, 3972, 4476, 5076, 5568, 6180, 6816
- T: 9, 24, 48, 72, 108, 150, 174, 240, 312, 354, 432, 516, 558, 678, 798, 858, 972, 1104, 1146, 1344, 1494
- O: 12, 32, 56, 88, 128, 184, 216, 296, 368, 432, 520, 616, 688, 824, 944, 1056, 1152, 1320, 1416, 1608, 1776
R2: equal to R1 for C, T, O at every computed shell (the centre corners' angles always recur). Differs for D and I from n = 2:
- D: 162, 516, 1110, 1860, 2910, 4116, 5478, 7140, 9054, 10992, 13410, 15828, 18570, 21552, 24762, 27936, 31542, 35352, 39282, 43548, 48114
- I: 50, 140, 290, 500, 770, 1120, 1450, 1940, 2450, 2980, 3610, 4300, 4970, 5840, 6710, 7600, 8490, 9600, 10570, 11820, 13050
Divisibility: gcd of all terms (R1 and R2) D 6, I 10, C 12, T 3, O 4 (= 2·fold for D, I, C, O, as rotation plus mirror symmetry would give; T only 3).
Refinement (each shell's angle set contains the previous one, R1): C and O at every shell (0..120, 0..200); T only at 3 of 200
shells; D and I never. Distinct nodes per shell (n <= 10): D 213, 694, 1474, ...; I 73, 234, 494, ...; C 87, 280, 592, ...;
T 17, 50, 102, ...; O 31, 96, 200, ... Nodes on the axis per shell: 3 or 4 (T 2 or 3).
Growth: a(n)/n^2 at the last shell (R1): D 133.8, I 34.69, C 14.96, T 3.14, O 3.72 (T fluctuates: 3.34, 3.20, 3.03, 3.14 at
n = 50, 100, 150, 200; the value near pi at n = 200 is a coincidence).

Formula search (scripts/formula_search.py, exact, results/formula_search.json): NO formula found. Tested on R1 and R2, from n = 0
and from n = 5: linear recurrences with constant coefficients (= rational generating functions) of every order up to
(training terms - 3)/2 (D 29, I 36, C 44, T and O 74; training = first 3/4 of the terms, the last quarter held out) — none fits
even the training terms; quasi-polynomials of degree 1..3 with period 1..30 (as many as the data allow, >= 2 checks per residue
class) — none fits the training terms. So no rational g.f. of small order and no quasi-polynomial of small period; the counts
behave like lattice-direction counts (coincidences decided by gcd-type conditions), which typically have no such formula.

OEIS (results/oeis_search.txt; json search, 20 Dec): no match for any solid, reading R1 or R2, 8 terms from n = 0, 1 or 2, raw or
divided by the gcd of the terms (60 searches).

Opening (c), the centre beams (O to (2/3)Tx), cone by cone from the axis; azimuths exact (results/opening.json):
- I: cone 63.43 deg: 0, 72, 144, 216, 288 (DICTO's 0, 72, 144, 216, 288, 360); cone 116.57 deg: 36, 108, 180, 252, 324.
- D: 37.38 deg: 0, 120, 240; 41.81: 60, 180, 300; 70.53: k·120 ± α (α = arctan √(27 − 12√5) = 22.2387560930 deg); 79.19: 60, 180,
  300; 100.81: 0, 120, 240; 109.47: 60 + k·120 ± α; 138.19: 0, 120, 240; 142.62: 60, 180, 300.
- C: 54.74 deg: 0, 120, 240; 70.53: 60, 180, 300; 109.47: 0, 120, 240; 125.26: 60, 180, 300.
- T: 109.47 deg: 0, 120, 240.   O: 90 deg: 0, 90, 180, 270.
(Polar angles given in float degrees; the azimuths are exact: whole degrees proved by sympy, α exact.)

FILES: scripts/angle_seq.py, scripts/opening.py, scripts/formula_search.py, scripts/oeis_search.sh, scripts/layer2.py (copy);
results/angle_seq.json, terms.txt, opening.json, formula_search.json, oeis_search.txt, has-exact-run.log.
