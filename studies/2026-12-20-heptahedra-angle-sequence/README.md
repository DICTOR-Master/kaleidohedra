# Heptahedra angle sequence: exact terms (20 Dec 2026)

> **SUPERSEDED 21 Dec 2026 (DICTO decision 1a):** the shells here leave out #126's turned window fillers (Theorems 7(b), 8: "skin d ... the filled shell"). Terms, counts and worksheets from this study are NOT DICTO's construction and must not be used or submitted. Whole-shell recompute: studies/2026-12-21-heptahedra-whole-shells.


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

## Formula (20 Dec 2026)
PURPOSE: DICTO asked for a formula. Result: exact closed formulas for the octahedron, tetrahedron, cube and icosahedron (sums of
Euler's totient φ plus, for the icosahedron, a quadratic part), equal to EVERY computed term; for the dodecahedron a closed
count F_D(n) minus a small irregular residual X(n), with the reason no closed formula holds there.

Notation: Σφ[lo..hi | cond] = sum of φ(m) over lo ≤ m ≤ hi with cond; [P] = 1 if P holds, else 0;
Ψ(n) = Σφ[2..n+1] + Σφ[n+2..2n+3 | m odd] (the distinct angles strictly inside one sector of a cone that holds the axis corner).

Formulas (R1 unless said; n ≥ 0):
- O: a(n) = 4·(1 + Σφ[2..n+1 | m even] + Σφ[3..2n+3 | m odd]).
- T: a(n) = 3·(1 + Ψ(n) + Σφ[n+2..2n | m even, m ≡ 2n (mod 6)]).
- C: a(n) = 6·(1 + Σφ[2..2n+3] + 2·Σ q(m) over odd m, 2n+5 ≤ m ≤ 4n+5), q(m) = number of 1 ≤ r < m/4 prime to m
  (= Σ over d | m of μ(d)·⌊m/(4d)⌋).
- I, reading R2: a(n) = 10·(2n² + 3n + 3 + Σφ[3..n+1] + Σφ[n+2..2n+3 | m odd]).
  I, reading R1: a(0) = 50; for n ≥ 1, a(n) = R2 value + 10·(2⌊n²/4⌋ − n + 1 − 2·[3 | n]).
- O, T, C: R2 = R1 (the centre corners never add an angle: the same reduced pairs come from the next surface).
- D: a(n) = F_D(n) − X(n), X(n) ≥ 0, with
  R1: F_D(0) = 162; n ≥ 1: F_D(n) = 12Ψ(n) + 120n² + 198n + 117 + 3(−1)^n − 120·[3 | n];
  R2: F_D(n) = 12Ψ(n) + 96n² + 216n + 129 + 9(−1)^n.
  X(n), R1, n = 0..20: 0, 0, 12, 48, 36, 60, 132, 120, 168, 228, 156, 192, 168, 132, 204, 348, 324, 216, 312, 252, 348;
  R2: 0, 0, 0, 24, 0, 24, 48, 72, 48, 132, 36, 120, 36, 60, 36, 180, 72, 132, 84, 144, 60 (all 81 terms: results/formula_check.json).

Why (the counting step). In the basis T1, T2, T3 of a cone the nodes of shell n are the triples (al, be, ga) ≥ 0 that are all
even with sum 2n or 2n+2, or have exactly one odd entry and sum 2n+3 (the two even entries not both 0). Three facts:
(1) in a cone that holds the axis corner (T1 = ±A) the angle depends only on be : ga, and two nodes have the same angle iff
be·ga' = be'·ga, iff the pairs are equal in lowest terms; (2) the reduced pairs (p, q), p, q ≥ 1, p + q = m, number φ(m);
(3) a reduced pair (p, q) is present iff a multiple k·(p, q) is the (be, ga) of a node: p + q ≤ n+1 (k = 2), or p + q odd and
≤ 2n+3 (k = 1). That gives Ψ(n) per sector.
- O: every cone holds A or −A; the four quadrants give 4·(1 + ...), the pairs with p + q even needing p + q ≤ n+1.
- T: three cones hold A; the fourth (opposite face) projects onto the same triangular lattice, (x, y) = (al − ga, be − ga), and
  adds exactly the directions with p, q odd, p + q = 2n − 6i > n+1 (from al + be + ga = 2n+3, ga odd): the third sum, which
  depends on n mod 3. Three sectors of 120°.
- C: all 24 cones project onto one triangular lattice; in a 60° sector the nodes fill: both coordinates even with x + y ≤ 4n+6,
  or one odd and the other ≡ 0 (mod 4) with x + y ≤ 4n+5. So every reduced pair with p + q ≤ 2n+3 is present, and beyond it
  those with p + q odd ≤ 4n+5 whose even entry is divisible by 4: 2·q(m) of them for each odd m.
- I: ten cones hold A or −A (ten 72° sectors, staggered by 36°: 10·Ψ-type counts); the ten middle cones have coordinates in
  Z[1/φ] and there two nodes have the same angle only if they are on one ray from O or in a mirror plane through the axis
  (exact computation: with τ = 1/φ, ζ = e^(2πi/5), a middle node projects to (al + ga·τ) + (be + ga·τ)·ζ; equal ratios force
  al : be = al' : be' and (al − be) : ga = (al' − be') : ga'; between different cones the two equations force a zero
  coordinate, i.e. a shared face). So the middle cones contribute their number of distinct rays: a quadratic polynomial, with
  −2 per 36° sector when 3 | n (then (2n/3)·(1, 2, 0) and ((2n+3)/3)·(1, 2, 0) are two nodes on one ray).
- D: 12 cones hold A or −A (12Ψ(n) + 6 boundary directions), 12 more directions are the planes through the axis and another
  corner, and the other 48 cones would contribute their distinct rays (the quadratic part). But here rays of DIFFERENT cones do
  share a half-plane through the axis: the condition is two integer bilinear equations in (al, be, ga), (al', be', ga') (the
  rational and the √5 part of the cross product of the projections), so a ray has in general one partner ray in another cone,
  a quadratic function of its coordinates; the pair counts when the partner lies inside that cone and both rays carry a node of
  shell n, which is a divisibility condition on n. Examples (cone types by corner heights, results/coincidence_classes_D.txt):
  ray (1, 1, 1) of a type-3 cone with ray (1, 0, 1) of a type-9 cone (present whenever n mod 3 ≠ 1); (5, 4, 2) of type 1
  with (1, 1, 2) of type 8 (n = 4). X(n) counts these merges; it is irregular (X/n ≤ 25.3 for n ≤ 80; X/a(n) = 0.13 % at
  n = 80, at most 2.6 %). The icosahedron has none (results/coincidence_classes_I.txt).

Verification (scripts/formula_check.py, results/formula_check.log: FINAL ok; the program only sieves φ, it builds no node):
O 201 of 201 terms, T 201 of 201, C 121 of 121, I 101 of 101, for R1 and for R2: no mismatch. Controls (one changed piece per
formula) fail at 201, 199, 97 and 33 terms. D: X(n) = F_D(n) − a(n) ≥ 0 at all 81 terms (R1 and R2) and equal to the X(n)
measured directly for n ≤ 42. That measurement (scripts/d_structure.py with its own geometry scripts/hgeom.py and its own angle
key A × X; job hform-dstruct, FINAL ok, results/d_structure.json, d_structure-run.log): own count = terms.txt for n ≤ 42, both
readings; axis classes = 12Ψ(n) + 6; the quadratic part of F_D is FITTED per n mod 6 on three shells and holds on the other
24 check points (not proved by hand).

Growth (Σφ(m) over m ≤ x is 3x²/π² + O(x log x); odd m carry 2/3 of it, even m 1/3, 6 | m 1/12, m ≡ 2 or 4 mod 6 1/8 each;
q(m) = φ(m)/4 up to a bounded-on-average error):
- O: a(n)/n² → 36/π² = 3.6476 (3.7206 at n = 200; formula at n = 3000: 3.6517).
- C: → 144/π² = 14.5903 (14.9625 at n = 120; 14.6049 at 3000).
- I: R1 → 25 + 90/π² = 34.1189 (34.6900 at n = 100; 34.1359 at 3000); R2 → 20 + 90/π² = 29.1189.
- T: NO single limit: a(n)/n² → 117/(4π²) = 2.9636 along 3 | n and → 243/(8π²) = 3.0776 otherwise (3.1416 at n = 200;
  formula at n = 2999, 3000, 3001: 3.0816, 2.9670, 3.0811). This is the fluctuation noted under Results.
- D: F_D(n)/n² → 120 + 108/π² = 130.9427 (R1), 96 + 108/π² = 106.9427 (R2); a(n)/n² has the same limit IF X(n) = o(n²),
  which the data support (X ≤ 25.3·n for n ≤ 80, mostly 5n to 20n) but which is not proved. At n = 80: a/n² = 133.8206, F_D/n² = 133.9931.

Proved in Lean (20 Dec 2026; lean-formula/, module HeptaFormula; run.sh: FINAL ok, logs/run.out). `a1`, `a2` are the counts
of readings R1, R2 exactly as defined from the 3D model in the HeptaAngles project (which must be built next to it).
- PROVED FOR EVERY n (theorems, not term checks), both readings:
  O: octahedron_formula_all : ∀ n, a1 octahedron n = fO n; octahedron_formula_all_R2 : ∀ n, a2 octahedron n = fO n (Octa.lean);
  T: tetrahedron_formula_all, tetrahedron_formula_all_R2 (= fT n; Tetra.lean);
  C: cube_formula_all, cube_formula_all_R2 (= fC n; Cube.lean).
  So for O, T, C the formula is the sequence, and R2 = R1 at every shell.
- How. Fact 3 (the presence rule) is now proved: pres_only_if / pres_if (O: p + q even ≤ n+1, or odd ≤ 2n+3);
  presT_only_if_A, presT_only_if_B, presT_if (T: also p + q even ≤ 2n, ≡ 2n mod 6, from the piece opposite the axis corner);
  presC_only_if, presC_if (C: p + q ≤ 2n+3, or odd ≤ 4n+5 with the even entry divisible by 4). The angle of a node is
  turned into a key (key2: signs + reduced pair, O; secKey: sector + reduced pair in the sector, T three sectors of 120°,
  C six of 60°), proved to be equal exactly for equal angles (key2_eq_iff, secKey_eq_iff, sameDir_111); the symmetry round
  the axis is checked on the body pieces (tet_mapsTo/Onto, cube_mapsTo/Onto), so one sector is counted (angleCount_111);
  the reduced pairs with a given p + q number φ(p + q) (card_sector), and for the cube those with 4 | q number quarter(m)
  (card_S2a_fiber). R2: every direction is reached by an outer corner (the same theorems for any node set between the outer
  corners and all corners).
- ONLY FOR CHECKED n (kernel, against the terms proved from the 3D model): I: a1 = fI n and a2 = fI2 n for n < 8;
  D: the gap F_D(n) = a(n) + X(n) for n < 5, both readings. (O n < 11, T n < 11, C n < 8 are also checked this way,
  now corollaries.) run.sh picks up more terms by itself.
- NOT PROVED for every n: the icosahedron formulas (R1, R2). What resists: the ten middle cones have coordinates in Z[φ];
  one needs (a) two middle nodes have the same angle only on one ray from O or in a mirror plane through the axis (an
  irrationality argument per pair of cones), (b) the number of distinct rays of a cone's nodes (the quadratic part, with the
  3 | n coincidence between the planes 2n and 2n+3), (c) the meeting of the two staggered pentagons of axis cones (only the
  direction (1, 1)). The axis-cone part would reuse Sector.lean. The dodecahedron has no closed formula (see above).
- Checks: 199 theorems and lemmas; #print axioms of 30 theorems (the 6 for every n, the steps above, the term theorems), all
  within propext, Classical.choice, Quot.sound; no sorry, native_decide or axiom; 22 controls, all fail (one changed
  formula per every-n theorem and reading, a false instance of each presence rule, of the pair count, of the keys and of
  the quarter count, and the 9 earlier ones).
- Also proved for all values (Farey.lean): red_eq_iff, axis_cone_same_angle, axis_cone_same_angle_iff_red, card_coprime_pairs.

FILES: scripts/formula_check.py, hgeom.py, d_structure.py, coincidence_classes.py; results/formula_check.json,
formula_check.log, d_structure.json, d_structure-run.log, coincidence_classes_D.txt, coincidence_classes_I.txt;
lean-formula/ (HeptaFormula/Farey.lean, Defs.lean, Sector.lean, Octa.lean, Plane.lean, Tetra.lean, Cube.lean, Formulas.lean,
Controls.lean, Axioms.lean, py/gen.py, env.sh, run.sh, logs/).
