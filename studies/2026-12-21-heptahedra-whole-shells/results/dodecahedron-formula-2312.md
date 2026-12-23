# Dodecahedron whole-shell angle sequence: structure, the form a(n) = F(n) − X(n), and the two proposed forms (23 Dec 2026)

PURPOSE: find a closed formula for the dodecahedron term of DICTO's heptahedra angle sequence on whole shells (#126, The DICTO
Heptahedra; terms of this study, results/whole_shells_R1.json, key dodecahedron → whole_R1, shells 0..80), for an OEIS entry; and
test the two forms DICTO proposed on 23 Dec: "is it not maybe a 3D gnomon or 3d fibonacci".

## Result

No closed formula of the kind found for the other four solids (a quasi-polynomial plus totient sums) holds, and the reason is
now exact. What holds, for every n ≥ 1:

    a(n) = F(n) − X(n),
    F(n) = 12 Ψ(n) + 216 n² + 258 n + 129 + 3 (−1)^n − 120 [3 | n],          F(0) = a(0) = 162,
    Ψ(n) = Σ φ(m), 2 ≤ m ≤ n+1,  +  Σ φ(m), m odd, n+2 ≤ m ≤ 2n+3     (φ = Euler's totient),

    X(n) ≥ 0 = the number of merges: rays from the centre, in two different cones of the 48 that do not hold the axis corner
    (or in one such cone and an axis cone), that lie in one half-plane through the axis without lying in a mirror plane.

- F(n) is closed: 12 Ψ(n) + 6 angle classes of the 12 cones that hold the axis corner A or −A, plus the rays of the other 48
  cones, 216 n² + 324 n + 132 − 132 [3 | n], minus those of them in the three mirror planes through the axis,
  66 n + 9 − 3 (−1)^n − 12 [3 | n]. Each part is derived below and equals the exact count at all 81 shells.
- X(n) = F(n) − a(n) at all 81 shells equals the merges counted directly (exact, own geometry): X(0) = 0 and X(n) > 0 for
  1 ≤ n ≤ 80, so a(n) < F(n) there; X(n) is a multiple of 6 (of 12: round 2). X(n), n = 0..80:
  0, 36, 72, 132, 204, 180, 348, 456, 420, 456, 576, 480, 684, 552, 672, 768, 1032, 768, 828, 912, 912, 900, 1032, 1008, 1236,
  924, 1068, 1200, 1080, 840, 1452, 1392, 1248, 948, 1308, 1092, 1284, 1248, 1464, 1428, 1704, 1128, 1536, 1080, 1512, 1368,
  1560, 1320, 1992, 1728, 1272, 1560, 2004, 1044, 1884, 1644, 1728, 1512, 1944, 1932, 1992, 1464, 1836, 1824, 1884, 1548, 2400,
  1704, 1692, 1548, 2784, 1968, 2520, 1644, 1428, 1752, 2544, 1584, 2004, 2292, 2652.
  Size: 19.3 n ≤ X(n) ≤ 65.2 n for 1 ≤ n ≤ 80 (smallest ratio at n = 74, largest at n = 7); X(80)/a(80) = 0.18 %.
- X(n) fits no quadratic quasi-polynomial of period 1..20, also not after removing 6k times one of φ(n), φ(n+1), φ(n+2),
  φ(2n+1), φ(2n+3), Ψ(n) (periods 1..12; best 42 misses). It is a divisor-type count (step 8 below): a merged pair of rays with
  primitive level sums s and s′ is present at shell n exactly when s and s′ each divide one of n, n+1, n+2 (or, for triples
  with one odd entry, 2n+1 or 2n+3), and the partner of a ray is given by a linear map with multiplier φ or 1/φ (the 96 cone
  pairs that share their plane through the axis) or by a quadratic map (the other 1032 cone pairs).
- Consequence, proved at the level of the sketch below: a(n) ≤ F(n) for every n. If X(n) = o(n²), which the data support,
  a(n)/n² → 216 + 108/π² = 226.9427 (at n = 80: a/n² = 230.33, F/n² = 230.74).
- For the OEIS: the sequence has no known closed formula; the entry can give the terms, the bound a(n) ≤ F(n) with F as above,
  and the definition of X(n). The terms and every part searched return no match except A080855 (below).

Proof status: steps 1–7 (the closed form F and X ≥ 0) are a paper proof sketch with each step justified, resting on finite
exact facts about the 60 cones that were checked by computation in Z[φ]; nothing here is in Lean. Step 8 describes X(n);
no closed form for X(n) was found, and none is claimed not to exist.

## The two forms DICTO proposed (credit: DICTO, 23 Dec 2026)

**3D gnomon (DICTO): partly; ruled out for a(n) itself.**
- Ruled out for a(n): the gnomon (shell difference) of any figurate polyhedral number is a quadratic polynomial, so its third
  differences are 0. The third differences of a(n) are −162, 396, −252, −384, 804, … and are non-zero at all 78 places. Neither
  a(n), nor its first or second differences, nor the quadratic part F(n) − 12Ψ(n) is a constant multiple of any of: the centred
  dodecahedral shell 30k² + 2, the dodecahedral gnomon (27k² − 45k + 20)/2, the centred icosahedral shell 10k² + 2, the
  icosahedral gnomon (15k² − 25k + 12)/2, or the four numbers themselves (centred dodecahedral, dodecahedral, centred icosahedral,
  icosahedral), at shifts k = n − 2 … n + 3 (exact test, check output below).
- Confirmed for the interior directions of one cone: a cone that does not hold the axis corner has exactly
  i3(n) = (9n² − 3n + 2)/2 = C(n−1, 2) + 4 C(n, 2) + 4 C(n+1, 2) rays strictly inside it at whole shell n (n ≥ 1; all 80
  shells), one for each node triple with positive entries. This is a gnomon in the literal sense: it counts the lattice
  points of the five node layers of the shell, and it is the difference T(n) − T(n−1) of the running total
  T(n) = n(3n² + 3n + 2)/2 = 4, 20, 57, 124, 230, 384, 595, … (9n² − 3n + 2)/2 is OEIS A080855; T(n) is
  not in the OEIS. The piece count of a whole shell, (n + 1)² per body piece (#126), is likewise the gnomon of the square
  pyramidal numbers. So the n² part of a(n), 48 · i3(n), is a 3D gnomon; the totient sums (axis cones) and X(n) are not.

**3D Fibonacci (DICTO): partly; ruled out as a rule in n, confirmed as the golden multiplier of the regular merges.**
- Ruled out as a rule in n: X(n) at the Fibonacci shells n = 1, 2, 3, 5, 8, 13, 21, 34, 55 is 36, 72, 132, 180, 420, 552, 900,
  1308, 1644 and at the Lucas shells n = 1, 3, 4, 7, 11, 18, 29, 47, 76 is 36, 132, 204, 456, 480, 828, 840, 1320, 2544; the
  ranks of X(n)/n among the 80 shells (0 = smallest) are 40, 40, 60, 40, 74, 55, 57, 47, 23 and 40, 60, 71, 79, 58, 65, 19, 16,
  31: spread over the whole range, no extreme. Mean X(n)/n: all shells 36.93, Fibonacci shells 40.88, Lucas shells 42.54 (the
  small shells have larger ratios). Divisibility of n, n+1 or n+2 by 5, 8, 13, 21 or 4, 7, 11, 18 changes the mean of X/n by
  factors 0.84 … 1.23, no more than other moduli do (the largest effects are at 18, 12, 6, 8, 16, 10). X(n)/6 or X(n)/12 is a
  Fibonacci or Lucas number only at scattered shells (n = 4; 7, 9, 59; 1, 26, 49, 56; 1, 3, 6, 19, 20). One near-pattern is a
  coincidence: the linear merges divided by 12 begin 0, 3, 5, 8, 13 and continue 12, 17, 25, 18, 25, 29, 27, 34.
- Confirmed as structure: of the 1128 pairs of cones that do not hold the axis corner, 96 share their plane through the axis,
  and for every one of them the projected cone lattices satisfy V_i = ±φ^e V_j with e ∈ {−1, 0, 1} (exact, all 96). Every
  merge between two such cones found in shells 0..40 (6100 merged pairs of cone type and primitive triple, counted once per shell) has multiplier
  exactly φ or 1/φ: one ray is the golden multiple of the other. The merges between the other cone pairs (1538 in shells
  0..40) have multipliers a + bφ of many norms: √5 = −1 + 2φ is the most frequent (406), then norms −11 (308), −19 (148),
  −29, −31, −55, −41, …; 182 are φ or 1/φ and 6 are rational. Each of the 40 most frequent multipliers other than 1 has
  negative norm. No Fibonacci recurrence in n
  follows from this: a multiplier φ relates two different cones once; it is not iterated along the shells.

## What is counted (as this study's README)
Whole shell n = the pieces moved by (2/3)(aX1 + bX2 + cX3), a + b + c = n, plus the turned pieces (window fillers) moved with
a + b + c = n − 1, in each of the 60 cones T = (O; C, P, Q) (C a face centre, PQ an edge of that face). Nodes = all corners of
those pieces; a node is written 3·node = αC + βP + γQ. Axis: the line through the corner A = (φ, 0, 1/φ) of the dodecahedron
with corners (±1, ±1, ±1), (0, ±1/φ, ±φ) and cyclic. Two nodes have the same angle when their projections on the plane
perpendicular to the axis are positive multiples of each other; nodes on the axis are left out; a(n) = number of angles.

## Proof sketch
Notation: K = Q(√5), φ² = φ + 1; a ray = a half-line from O through a node; the level of a triple = α + β + γ.

**1. Node triples.** From the ten corner offsets of the piece (build corner 2(a, b, c) + o, filler corner 2(a, b, c) + (2,2,2) − o),
the triples (α, β, γ) ≥ 0 of whole shell n ≥ 1 are exactly: all even with level 2n; all even with level 2n + 2; all even, all
≥ 2, with level 2n + 4; exactly one odd entry, level 2n + 3, the two even entries not both 0; exactly one odd entry, level
2n + 1, one even entry ≥ 2. The set is the same in every cone and symmetric in the three coordinates. Consequence (presence):
a primitive triple t with level s and all entries positive has a multiple among the nodes iff s divides n, n + 1 or n + 2, or
t has exactly one odd entry and s divides 2n + 1 or 2n + 3. For a primitive pair on a wall (third entry 0), level m ≥ 2: iff
m divides n, n + 1, 2n + 1 or 2n + 3.

**2. The angle as a class in Q(√5, √−3).** Let B1, B2, B3 be the three corners next to A and z(X) = X·(B1 − B2) + ω X·(B3 − B2),
ω a primitive cube root of unity. z is K-linear, z(A) = 0, and the rotation of order 3 about the axis acts as multiplication
by ω; so z is the projection on the plane perpendicular to the axis followed by a similarity, and two nodes have the same
angle iff z(X) = λ z(X′) with λ real and positive. z takes values in L = K(ω), whose real subfield is K: so λ ∈ K, λ > 0.

**3. The 12 cones that hold A or −A: 12Ψ(n) + 6 classes.** In a cone (C, A, B) the angle depends only on the pair (α, γ)
(the coefficients of C and B), and z(C), z(B) are independent over the reals; two nodes have the same angle iff their pairs
are equal in lowest terms. By step 1 the pairs that occur are those with both entries even and sum ≤ 2n + 2, or with odd sum
≤ 2n + 3. A reduced pair (p, q), p, q ≥ 1, m = p + q, therefore occurs iff m ≤ n + 1, or m is odd and m ≤ 2n + 3: Ψ(n) pairs,
φ(m) for each m. The 12 cones give 12 open sectors of 30° and 6 boundary directions (the directions of the three mirror
planes through the axis, each on both sides): 12Ψ(n) + 6. (All 81 shells: check line "axis classes".) The fillers add no pair,
as for the octahedron.

**4. One of the other 48 cones: different rays, different angles, except in one plane.** For each of these cones the
three numbers z(C), z(P), z(Q) are linearly independent over Q (exact check, all 48), so V = Q z(C) + Q z(P) + Q z(Q) has
dimension 3 in L (dimension 4 over Q) and z is injective on the cone lattice. V ∩ φV has dimension 2 and is closed under
multiplication by φ, hence W = V ∩ φV = K·w is one K-line: the nodes of the cone lattice in one plane through the axis, the
cone's special plane. If two nodes v, v′ of the cone have z(v) = λ z(v′) with λ ∈ K not rational, then z(v′) and λ z(v′) both
lie in V, so K z(v′) ⊂ V and v′ ∈ W. Hence two nodes of one cone with the same angle are on one ray, or both in the special
plane. Exact facts (all 48 cones): there are 15 special planes; the three mirror planes through the axis are the special
planes of 8 cones each (24 cones), and 12 further planes are the special planes of 2 cones each (24 cones, a cone and its
opposite).

**5. Rays of the 48 cones: 216n² + 324n + 132 − 132[3 | n].**
- Inside a cone: by step 1 the triples with all entries positive number C(n−1, 2) + C(n, 2) + C(n+1, 2) (all even, levels
  2n, 2n + 2, 2n + 4) + 3C(n+1, 2) (level 2n + 3) + 3C(n, 2) (level 2n + 1) = (9n² − 3n + 2)/2 = i3(n). No two of them are on
  one ray: two such triples on one ray would have a primitive triple of level s ≥ 3 dividing a difference of levels ≤ 4, so
  (1,1,1) with levels differing by 3, or (2,1,1) with levels differing by 4; the multiples of (1,1,1) and of (2,1,1) that are
  nodes are the even multiples, whose levels differ by at least 6 and 8.
- On a wall between two cones (third entry 0, both others positive): by step 1 the reduced pairs of level m are present for
  the divisors m ≥ 2 of n, n + 1, 2n + 1, 2n + 3; these four numbers are pairwise coprime except gcd(n, 2n + 3) = 3 when
  3 | n; with Σ φ(m) = N over the divisors of N: i2(n) = (n − 1) + n + 2n + (2n + 2) − 2[3 | n] = 6n + 1 − 2[3 | n].
- The solid has 90 walls (60 through a face centre and a corner, 30 through an edge) and 32 edge rays (12 face centres, 20
  corners); 24 walls and 12 edge rays belong to the 12 axis cones and 2 edge rays are the axis itself. So the rays that lie in
  no axis cone number Rn = 48 i3(n) + 66 i2(n) + 18 = 216n² + 324n + 132 − 132[3 | n]. (All 81 shells: check lines i3, i2, Rn.)

**6. Rays in the mirror planes: M(n) = 66n + 9 − 3(−1)^n − 12[3 | n].** A mirror plane through the axis holds A, a neighbour
B, −A, −B, four face centres and two edge midpoints; going round it, the rays that lie in no axis cone are: 2 open walls
(centre to corner: i2(n) rays each), 4 open sectors from a face centre to the midpoint of an edge of that face (the plane
{β = γ} of a cone it halves), 2 face centres and 2 edge midpoints. In such a sector the rays are the reduced pairs (p, q),
triple (p, q, q), level s = p + 2q: present iff s divides n, n + 1 or n + 2 (φ(s)/2 pairs for each s ≥ 3, in all
⌊(3n − 1)/2⌋), or p is odd, q even and s divides 2n + 1 or 2n + 3 (the number of r < N/4 for N = 2n + 1 and 2n + 3, in all
⌊n/2⌋ + ⌊(n+1)/2⌋ = n): b(n) = ⌊(5n − 1)/2⌋. So M(n) = 3(2 i2(n) + 4 b(n) + 4). All these rays lie in the 6 boundary
classes of step 3. (All 80 shells: check line "mirror-plane rays by type".)

**7. The form a(n) = F(n) − X(n).** Let r(c) be the number of rays of step 5 in an angle class c. Then
a(n) = (12Ψ(n) + 6) + #{classes with no ray of an axis cone}, and counting the rays of step 5 class by class,
a(n) = 12Ψ(n) + 6 + Rn − M(n) − X(n), with
X(n) = Σ (r(c) − 1) over the classes with no ray of an axis cone, + Σ r(c) over the classes of axis cones outside the mirror planes.
X(n) ≥ 0, and F(n) = 12Ψ(n) + 6 + Rn − M(n) = 12Ψ(n) + 216n² + 258n + 129 + 3(−1)^n − 120[3 | n]. By step 4 every unit
of X(n) is a pair of rays in two different cones.

**8. What X(n) is, and why it is not of totient type.** Take two of the 48 cones, i ≠ j, with spaces V_i, V_j (step 4), and
let ψ_i be a rational linear form on L with kernel V_i. A node v of cone j has the angle of a node of cone i iff λ z(v) ∈ V_i
for some λ = x + yφ > 0, that is x ψ_i(z(v)) + y ψ_i(φ z(v)) = 0: one λ up to a rational factor, linear in v, unless v lies
in the special plane of cone i. So a ray of cone j has at most one partner ray in cone i, with coordinates
(q1, q2, q3)(v) = three integer quadratic forms in (α, β, γ), to be divided by their greatest common divisor g(v).
- If the two cones share their special plane (96 pairs), then V_i = ±φ^e V_j, e ∈ {−1, 0, 1} (exact check), and the partner
  map is linear with multiplier φ or 1/φ (the pairs with e = 0 project onto the same rational space; they gave no merge in
  shells 0..40).
- Otherwise (1032 pairs) the map is properly quadratic, and the level of the partner is (q1 + q2 + q3)(v)/g(v).
- In both cases the pair counts in X(n) iff the partner lies in cone i and both primitive triples are present, which by step 1
  means: both level sums divide one of n, n + 1, n + 2 (or 2n + 1, 2n + 3 with one odd entry). The rays that fall in axis-cone classes
  outside the mirror planes satisfy one quadratic equation in (α, β, γ) per cone (the √5-part of the direction vanishes),
  with the same presence rule; this part is described, not derived in detail.
So X(n) is a sum, over a fixed infinite list of pairs of rays with equal angle, of conditions "s and s′ divide one of n,
n + 1, n + 2, 2n + 1, 2n + 3": each pair returns periodically, with a period that grows with its levels, and the size of g(v)
is an arithmetic matter in Z[φ]. The totient sums of the other solids arise where a whole plane lattice projects onto one
sector (steps 3, 6); here the 48 cones project onto rank-3 lattices in a rank-4 space, and their overlaps are governed by
divisor pairs. Measured split of X(n) (per shell in the table below): conic part (axis classes), linear part (shared plane),
quadratic part, and classes of three rays (12, 24 or 36 per shell, at 30 of the 81 shells).
Not proved: any formula for X(n); that X(n) = o(n²); that X(n) > 0 for every n ≥ 1 (true for 1..80).

## Check (exact; all 81 terms)
Job dod-struct-2312 (FINAL ok, 81 shells): own geometry in Z[φ] (dgeo.py: corners, faces, cones built from the coordinates;
angle key = class of z modulo positive elements of K), not the study's program. For every shell it counts the angle classes
(equal to the study's term at all 81 shells) and splits them as in step 7. dcheck.py then evaluates F(n) from the formula
(sieve of φ only) and compares; an3.py checks the cone facts of steps 4 and 8; an2.py finds the multipliers. Output of dcheck.py:

```
ok   own exact count = study term, 81 shells
ok   axis classes KA = 12 Psi(n) + 6
ok   interior rays per cone i3 = (9n^2 - 3n + 2)/2, n >= 1
ok   wall rays i2 = 6n + 1 - 2[3|n], n >= 1
ok   rays outside axis cones Rn = 48 i3 + 66 i2 + 18
ok   mirror-plane rays by type: 3(b+1), 3(b+1), 3(b+1), 3b for types 2, 5, 6, 9 (n >= 1)
ok   X(n) = F(n) - a(n) equals the measured merges (Xabs - M) + Xlin + Xspor + Xmulti, 81 shells
ok   Xabs - M(n) >= 0
ok   X(n) >= 0, X(0) = 0, X(n) > 0 for 1 <= n <= 80
ok   X(n) divisible by 6
n, a(n), F(n), X(n) = F(n) - a(n), parts (conic = Xabs - M, lin, spor, multi):
0 162 162 0  (0, 0, 0, 0)
1 648 684 36  (0, 36, 0, 0)
2 1596 1668 72  (0, 60, 12, 0)
3 2844 2976 132  (12, 96, 24, 0)
4 4788 4992 204  (24, 156, 24, 0)
5 7176 7356 180  (12, 144, 24, 0)
6 9624 9972 348  (12, 204, 132, 0)
7 12936 13392 456  (24, 300, 132, 0)
8 16692 17112 420  (60, 216, 132, 12)
9 20652 21108 456  (48, 300, 96, 12)
10 25284 25860 576  (60, 348, 156, 12)
11 30456 30936 480  (72, 324, 84, 0)
12 35580 36264 684  (120, 408, 156, 0)
13 41892 42444 552  (60, 408, 84, 0)
14 48228 48900 672  (84, 396, 192, 0)
15 54864 55632 768  (48, 516, 204, 0)
16 61968 63000 1032  (108, 636, 264, 24)
17 70116 70884 768  (60, 540, 168, 0)
18 78048 78876 828  (108, 468, 240, 12)
19 86904 87816 912  (84, 564, 252, 12)
20 96096 97008 912  (144, 540, 216, 12)
21 105504 106404 900  (96, 612, 192, 0)
22 115596 116628 1032  (144, 624, 264, 0)
23 126192 127200 1008  (144, 540, 324, 0)
24 136644 137880 1236  (192, 696, 348, 0)
25 148680 149604 924  (108, 612, 204, 0)
26 160296 161364 1068  (144, 636, 264, 24)
27 172320 173520 1200  (84, 780, 312, 24)
28 185400 186480 1080  (168, 576, 300, 36)
29 199020 199860 840  (96, 516, 216, 12)
30 211728 213180 1452  (168, 732, 540, 12)
31 226104 227496 1392  (96, 864, 432, 0)
32 240912 242160 1248  (192, 684, 372, 0)
33 256104 257052 948  (132, 660, 156, 0)
34 271440 272748 1308  (228, 732, 348, 0)
35 287820 288912 1092  (132, 684, 276, 0)
36 303588 304872 1284  (252, 708, 324, 0)
37 320700 321948 1248  (132, 888, 228, 0)
38 337884 339348 1464  (216, 804, 432, 12)
39 355524 356952 1428  (180, 732, 504, 12)
40 373680 375384 1704  (312, 780, 600, 12)
41 392916 394044 1128  (156, 600, 372, 0)
42 411252 412788 1536  (240, 876, 420, 0)
43 431736 432816 1080  (120, 708, 252, 0)
44 451224 452736 1512  (264, 936, 312, 0)
45 471708 473076 1368  (168, 912, 288, 0)
46 492420 493980 1560  (264, 780, 516, 0)
47 514344 515664 1320  (168, 696, 456, 0)
48 535056 537048 1992  (360, 984, 636, 12)
49 558084 559812 1728  (240, 960, 516, 12)
50 581412 582684 1272  (288, 672, 300, 12)
51 603936 605496 1560  (120, 972, 468, 0)
52 627396 629400 2004  (276, 1092, 636, 0)
53 652800 653844 1044  (180, 612, 252, 0)
54 676080 677964 1884  (312, 960, 588, 24)
55 701868 703512 1644  (168, 972, 480, 24)
56 727080 728808 1728  (336, 888, 480, 24)
57 753036 754548 1512  (192, 936, 384, 0)
58 778980 780924 1944  (336, 1104, 492, 12)
59 806028 807960 1932  (228, 1104, 588, 12)
60 832776 834768 1992  (420, 1020, 540, 12)
61 861372 862836 1464  (252, 828, 384, 0)
62 889344 891180 1836  (396, 888, 552, 0)
63 917880 919704 1824  (204, 1020, 600, 0)
64 947196 949080 1884  (372, 948, 564, 0)
65 977184 978732 1548  (216, 960, 372, 0)
66 1005636 1008036 2400  (360, 1416, 624, 0)
67 1037448 1039152 1704  (180, 1068, 456, 0)
68 1068540 1070232 1692  (420, 792, 468, 12)
69 1099800 1101348 1548  (276, 840, 396, 36)
70 1130412 1133196 2784  (444, 1476, 828, 36)
71 1163568 1165536 1968  (204, 1116, 648, 0)
72 1195056 1197576 2520  (444, 1332, 744, 0)
73 1229832 1231476 1644  (288, 912, 444, 0)
74 1263864 1265292 1428  (396, 696, 336, 0)
75 1297440 1299192 1752  (204, 1128, 420, 0)
76 1331088 1333632 2544  (408, 1536, 600, 0)
77 1367508 1369092 1584  (252, 888, 444, 0)
78 1401960 1403964 2004  (432, 900, 660, 12)
79 1437924 1440216 2292  (276, 1224, 780, 12)
80 1474116 1476768 2652  (516, 1296, 828, 12)
X(n): [0, 36, 72, 132, 204, 180, 348, 456, 420, 456, 576, 480, 684, 552, 672, 768, 1032, 768, 828, 912, 912, 900, 1032, 1008, 1236, 924, 1068, 1200, 1080, 840, 1452, 1392, 1248, 948, 1308, 1092, 1284, 1248, 1464, 1428, 1704, 1128, 1536, 1080, 1512, 1368, 1560, 1320, 1992, 1728, 1272, 1560, 2004, 1044, 1884, 1644, 1728, 1512, 1944, 1932, 1992, 1464, 1836, 1824, 1884, 1548, 2400, 1704, 1692, 1548, 2784, 1968, 2520, 1644, 1428, 1752, 2544, 1584, 2004, 2292, 2652]
max X(n)/n: (Fraction(456, 7), 7)  min X(n)/n: (Fraction(714, 37), 74)  X(80)/a(80) = 0.001799044308589012
control a(n) = F(n) exactly (no merges): mismatches : 80
control build-only F of 20 Dec in place of F: shells with F_old - a < 0 : 80
control X(n) as a quadratic quasi-polynomial of period P <= 20: fewest misses (misses, P) : (20, 20)
control X(n) - k * (one totient term) as quadratic quasi-polynomial of period <= 12: fewest misses (misses, P, term, k) : (42, 12, 'phi(n+2)', -12)
--- 3D gnomon (DICTO) ---
a first differences: [486, 948, 1248, 1944, 2388, 2448, 3312, 3756, 3960, 4632]
a second differences: [462, 300, 696, 444, 60, 864, 444, 204, 672, 540]
a third differences: [-162, 396, -252, -384, 804, -420, -240, 468, -132, -588] ; zero at 0 of 78
  any series a constant multiple of one of the 8 figurate forms (shifts -2..3): False
  i3(n) = (9n^2-3n+2)/2 is the gnomon T(n) - T(n-1) of T(n) = n(3n^2+3n+2)/2: True [0, 4, 20, 57, 124, 230, 384, 595]
  i3(n) = C(n-1,2) + 4 C(n,2) + 4 C(n+1,2): True
--- 3D Fibonacci (DICTO) ---
  X(n) at Fibonacci n: [(1, 36), (2, 72), (3, 132), (5, 180), (8, 420), (13, 552), (21, 900), (34, 1308), (55, 1644)]
  X(n) at Lucas n: [(1, 36), (3, 132), (4, 204), (7, 456), (11, 480), (18, 828), (29, 840), (47, 1320), (76, 2544)]
  rank of X(n)/n among the 80 shells (0 = smallest) at Fibonacci n: [(1, 40), (2, 40), (3, 60), (5, 40), (8, 74), (13, 55), (21, 57), (34, 47), (55, 23)] ; at Lucas n: [(1, 40), (3, 60), (4, 71), (7, 79), (11, 58), (18, 65), (29, 19), (47, 16), (76, 31)]
  mean X(n)/n over all n = 36.932; Fibonacci n >= 3: 40.883; Lucas n >= 3: 42.538
  mean X/n when m divides n, n+1 or n+2, relative to the overall mean; largest 12 (ratio, m, which, shells): [(1.23, 18, 'n+2', 4), (1.15, 12, 'n', 6), (1.14, 6, 'n+2', 13), (1.14, 8, 'n', 10), (1.13, 12, 'n+2', 6), (1.12, 6, 'n', 13), (1.12, 16, 'n', 5), (1.1, 10, 'n', 8), (1.1, 4, 'n', 20), (1.1, 17, 'n+2', 4), (1.09, 8, 'n+2', 10), (1.09, 9, 'n+2', 9)]
  the same for the Fibonacci and Lucas moduli: [(1.23, 18, 'n+2'), (1.14, 8, 'n'), (1.1, 4, 'n'), (1.09, 8, 'n+2'), (1.05, 4, 'n+2'), (1.04, 8, 'n+1'), (1.03, 21, 'n+2'), (1.03, 7, 'n'), (1.03, 18, 'n'), (1.02, 7, 'n+1'), (1.0, 5, 'n+1'), (1.0, 5, 'n'), (0.99, 4, 'n+1'), (0.99, 11, 'n+1'), (0.98, 21, 'n'), (0.98, 13, 'n+2'), (0.97, 11, 'n+2'), (0.96, 13, 'n+1'), (0.96, 7, 'n+2'), (0.94, 5, 'n+2'), (0.94, 13, 'n'), (0.93, 11, 'n'), (0.93, 21, 'n+1'), (0.84, 18, 'n+1')]
  shells where X(n)/1 is a Fibonacci number: [] ; a Lucas number: []
  shells where X(n)/6 is a Fibonacci number: [4] ; a Lucas number: [7, 9, 59]
  shells where X(n)/12 is a Fibonacci number: [1, 26, 49, 56] ; a Lucas number: [1, 3, 6, 19, 20]
  Xlin/12, n = 0..12: [Fraction(0, 1), Fraction(3, 1), Fraction(5, 1), Fraction(8, 1), Fraction(13, 1), Fraction(12, 1), Fraction(17, 1), Fraction(25, 1), Fraction(18, 1), Fraction(25, 1), Fraction(29, 1), Fraction(27, 1), Fraction(34, 1)]
FINAL ok
```

Columns of the table: n, a(n), F(n), X(n), then the measured parts of X(n): (conic, linear, quadratic, triple classes).
Controls (each fails as it must): a(n) = F(n) without merges fails at 80 of 81 shells; the 20 Dec build-only F in place of F
gives a negative X at 80 shells; X(n) as a quadratic quasi-polynomial fails for every period 1..20 (for the period 20 at all
20 test points).

Output of an3.py (cone facts) and the head of an2.py (multipliers, shells 0..40):

```
special planes: 15 sizes [2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 8, 8, 8]
pairs of middle cones sharing their special plane: 96 ; pairs with V_i = phi^e V_j for no e in -2..2: 0
  types (1, 10) V_low = phi^0 V_high 6
  types (2, 3) V_low = phi^-1 V_high 6
  types (2, 5) V_low = phi^0 V_high 3
  types (2, 6) V_low = phi^0 V_high 3
  types (2, 8) V_low = phi^-1 V_high 6
  types (2, 9) V_low = phi^0 V_high 3
  types (3, 3) V_low = phi^0 V_high 3
  types (3, 5) V_low = phi^1 V_high 6
  types (3, 6) V_low = phi^1 V_high 6
  types (3, 8) V_low = phi^0 V_high 12
  types (3, 9) V_low = phi^1 V_high 6
  types (4, 7) V_low = phi^0 V_high 6
  types (5, 6) V_low = phi^0 V_high 3
  types (5, 8) V_low = phi^-1 V_high 6
  types (5, 9) V_low = phi^0 V_high 3
  types (6, 8) V_low = phi^-1 V_high 6
  types (6, 9) V_low = phi^0 V_high 3
  types (8, 8) V_low = phi^0 V_high 3
  types (8, 9) V_low = phi^1 V_high 6
pairs of middle cones NOT sharing the plane: 1032
planes that are mirror planes: 3 cones in them 24 types [2, 3, 5, 6, 8, 9] ; other planes types [(1, 10), (4, 7)]
ex_lin multipliers (primitive, up to positive rationals), count of merged ray pairs over shells 0..40:
    phi^1 3237
    phi^-1 2863
   unit multipliers (powers of phi): 6100 of 6100
ex_spor multipliers (primitive, up to positive rationals), count of merged ray pairs over shells 0..40:
    -1+2phi (norm -5) 406
    -1+3phi (norm -11) 154
    -2+3phi (norm -11) 154
    phi^-1 91
    phi^1 91
    -1+4phi (norm -19) 74
    -3+4phi (norm -19) 74
    -1+5phi (norm -29) 38
    -4+5phi (norm -29) 38
    -3+5phi (norm -31) 36
    -2+5phi (norm -31) 36
    -6+7phi (norm -55) 25
    -1+7phi (norm -55) 25
    -1+6phi (norm -41) 17
    -5+6phi (norm -41) 17
    -2+9phi (norm -95) 16
    -7+9phi (norm -95) 16
    -1+9phi (norm -89) 11
    -8+9phi (norm -89) 11
    -8+11phi (norm -145) 10
    -3+11phi (norm -145) 10
    -2+7phi (norm -59) 8
    -5+7phi (norm -59) 8
    -4+13phi (norm -205) 8
    -9+13phi (norm -205) 8
    -4+7phi (norm -61) 8
    -3+7phi (norm -61) 8
    phi^0 6
    -1+12phi (norm -155) 6
    -11+12phi (norm -155) 6
    -1+18phi (norm -341) 5
    -17+18phi (norm -341) 5
    -7+10phi (norm -121) 5
    -3+10phi (norm -121) 5
    -7+16phi (norm -319) 4
    -9+16phi (norm -319) 4
    -4+9phi (norm -101) 4
    -5+9phi (norm -101) 4
    -3+8phi (norm -79) 4
    -5+8phi (norm -79) 4
   unit multipliers (powers of phi): 188 of 1538
```

## OEIS search (oeis.org/search, read only, 23 Dec 2026; eight to thirteen terms each)
- a(n): 162, 648, 1596, 2844, 4788, 7176, 9624, 12936 — no match. a(n)/6: 27, 108, 266, 474, 798, 1196, 1604, 2156 — no match.
  (This study's 88 searches of 21 Dec, raw, divided and differenced, also found nothing.)
- F(n)/12: 57, 139, 248, 416, 613, 831, 1116, 1426, 1759 — no match.
- X(n): 36, 72, 132, 204, 180, 348, 456, 420, 456, 576 — no match. X(n)/12: 3, 6, 11, 17, 15, 29, 38, 35, 38, 48, 40, 57, 46 — no match.
- Ψ(n): 2, 7, 13, 21, 31, 45, 53, 73, 91, 107 — no match (its two parts are sums of Euler's totient, A000010; the partial sums
  of φ are A002088).
- (F(n) − 12Ψ(n))/12: 50, 126, 227, 385, 568, 778 — no match.
- i3(n): 4, 16, 37, 67, 106, 154, 211, 277, 352 — ONE match: A080855, a(n) = (9n² − 3n + 2)/2 (1, 4, 16, 37, 67, …; offset 0).
  Its partial sums T(n): 4, 20, 57, 124, 230, 384, 595 — no match.
- i2(n) = 6n + 1 − 2[3 | n]: 7, 13, 17, 25, 31, 35, 43, 49, 53, 61 — no match.

## Credits
- The construction, the whole shells and the angle sequence: DICTO (#126, The DICTO Heptahedra, Theorems 7 and 8; decision of
  21 Dec 2026 to count whole shells). The two proposed forms tested here, "3D gnomon" and "3D Fibonacci": DICTO, 23 Dec 2026.
- The form F(n) − X(n) for the build-only shells, the 12Ψ(n) + 6 axis classes and the observation that rays of different cones
  merge: the 20 Dec 2026 study (heptahedra-angle-sequence). New here: the whole-shell F(n) with its derivation, the special
  plane of a cone, the linear (multiplier φ) and quadratic partner maps, the presence rule, the exact X(n) and its split.
- Euler's totient and the count of reduced pairs (Farey counting): classical. A080855: OEIS (N. J. A. Sloane's On-Line
  Encyclopedia of Integer Sequences), entry as cited. Figurate numbers (dodecahedral, icosahedral, centred forms): classical.
- With Claude (Anthropic).

## Programs (kept with this result; exact integer arithmetic, no floats)
The five programs follow so that the result can be rerun. Arguments: dstruct.py N0 NMAX terms.json out.json;
dcheck.py terms.json out.json; an2.py out.json NMAX; an3.py (none).

### dgeo.py
```python
# Dodecahedron whole-shell angle structure: own exact geometry in Z[phi] (pairs (a, b) = a + b phi, phi^2 = phi + 1).
import itertools, math
def add(x, y): return (x[0] + y[0], x[1] + y[1])
def sub(x, y): return (x[0] - y[0], x[1] - y[1])
def mul(x, y): return (x[0] * y[0] + x[1] * y[1], x[0] * y[1] + x[1] * y[0] + x[1] * y[1])
def sc(k, x): return (k * x[0], k * x[1])
def sgn(x):
    # a + b phi = ((2a + b) + b sqrt5) / 2
    p, q = 2 * x[0] + x[1], x[1]
    if p >= 0 and q >= 0: return 0 if (p == 0 and q == 0) else 1
    if p <= 0 and q <= 0: return -1
    return (1 if p > 0 else -1) if p * p > 5 * q * q else (1 if q > 0 else -1)
def conj(x): return (x[0] + x[1], -x[1])       # phi -> 1 - phi
def nrm(x): return x[0] * x[0] + x[0] * x[1] - x[1] * x[1]
Z0, ONE, PHI, IPHI = (0, 0), (1, 0), (0, 1), (-1, 1)
def vdot(X, Y): return add(add(mul(X[0], Y[0]), mul(X[1], Y[1])), mul(X[2], Y[2]))
def vadd(X, Y): return tuple(add(a, b) for a, b in zip(X, Y))
def vsub(X, Y): return tuple(sub(a, b) for a, b in zip(X, Y))
def vneg(X): return tuple((-a[0], -a[1]) for a in X)
def s(k, x): return x if k > 0 else (-x[0], -x[1])
V = [tuple(s(k, ONE) for k in v) for v in itertools.product((1, -1), repeat=3)]
for x, y in itertools.product((1, -1), repeat=2):
    V += [(Z0, s(x, IPHI), s(y, PHI)), (s(x, IPHI), s(y, PHI), Z0), (s(y, PHI), Z0, s(x, IPHI))]
A = (PHI, Z0, IPHI)
E2 = (8, -4)
def d2(X, Y): D = vsub(X, Y); return vdot(D, D)
EDGES = [(i, j) for i in range(20) for j in range(i + 1, 20) if d2(V[i], V[j]) == E2]
assert len(EDGES) == 30
# faces: for each icosahedron direction, the 5 vertices of largest dot product
ICO = []
for x, y in itertools.product((1, -1), repeat=2):
    ICO += [(Z0, s(x, ONE), s(y, PHI)), (s(x, ONE), s(y, PHI), Z0), (s(y, PHI), Z0, s(x, ONE))]
FACES = []
for dv in ICO:
    dv = (dv[1], dv[0], dv[2])
    dots = [vdot(v, dv) for v in V]
    mx = dots[0]
    for t in dots:
        if sgn(sub(t, mx)) > 0: mx = t
    f = [i for i in range(20) if dots[i] == mx]; assert len(f) == 5; FACES.append(f)
iA = V.index(A); NB = [j if i == iA else i for i, j in EDGES if iA in (i, j)]; assert len(NB) == 3
B1, B2, B3 = (V[i] for i in NB)
W1, W2 = vsub(B1, B2), vsub(B3, B2)
def zproj(X): return (vdot(X, W1), vdot(X, W2))     # z = x + y w, w a primitive cube root of unity; kills A; 3-fold rotation = times w
assert zproj(A) == (Z0, Z0)
mA = vneg(A)
CONES = []      # (G1, G2, G3) = (5 C, 5 P, 5 Q): 5 node = al G1 + be G2 + ga G3
for f in FACES:
    C5 = (Z0, Z0, Z0)
    for i in f: C5 = vadd(C5, V[i])
    for i, j in EDGES:
        if i in f and j in f:
            P, Q = V[i], V[j]
            if sgn(sub(vdot(P, A), vdot(Q, A))) < 0: P, Q = Q, P
            CONES.append((C5, tuple(sc(5, c) for c in P), tuple(sc(5, c) for c in Q)))
assert len(CONES) == 60
AXIS = [any(G in (tuple(sc(5, c) for c in A), tuple(sc(5, c) for c in mA)) for G in T) for T in CONES]
assert sum(AXIS) == 12
def hts(T): return tuple(vdot(G, A) for G in T)
import functools
def tkey(T):
    h = hts(T); return tuple(round((x[0] + x[1] * (1 + 5 ** 0.5) / 2), 6) for x in h)   # label only
TYPES = sorted({tkey(T) for T in CONES}, reverse=True); TYPE = [TYPES.index(tkey(T)) for T in CONES]
ZC = [tuple(zproj(G) for G in T) for T in CONES]
OFFS = [(0, 0, 0)]
for x in range(3):
    for y in range(4):
        if y == x + 1: continue
        o = [0, 0, 0]; o[x] += 2
        if y: o[y - 1] += 1
        OFFS.append(tuple(o))
def comps(d): return [(a, b, d - a - b) for a in range(d + 1) for b in range(d + 1 - a)]
def triples(n):
    S = set()
    for a, b, c in comps(n):
        for o in OFFS: S.add((2 * a + o[0], 2 * b + o[1], 2 * c + o[2]))
    if n >= 1:
        for a, b, c in comps(n - 1):
            for o in OFFS: S.add((2 * a + 2 - o[0], 2 * b + 2 - o[1], 2 * c + 2 - o[2]))
    return S
def dkey(x, y):
    # class of z = x + y w modulo positive elements of Q(sqrt5)
    if y == Z0: return (0, sgn(x))
    t = mul(x, conj(y)); N = nrm(y)
    if N < 0: t = (-t[0], -t[1]); N = -N
    g = math.gcd(math.gcd(t[0], t[1]), N); return (sgn(y), t[0] // g, t[1] // g, N // g)
def zof(ci, tr):
    z = ZC[ci]; al, be, ga = tr
    return (tuple(al * z[0][0][k] + be * z[1][0][k] + ga * z[2][0][k] for k in (0, 1)), tuple(al * z[0][1][k] + be * z[1][1][k] + ga * z[2][1][k] for k in (0, 1)))
def ray3(ci, tr):
    T = CONES[ci]; X = [al * 0 for al in range(6)]
    v = []
    for k in range(3):
        for j in (0, 1): v.append(tr[0] * T[0][k][j] + tr[1] * T[1][k][j] + tr[2] * T[2][k][j])
    g = 0
    for t in v: g = math.gcd(g, t)
    return tuple(t // g for t in v)
def prim(tr):
    g = math.gcd(math.gcd(tr[0], tr[1]), tr[2]); return tuple(t // g for t in tr)
```

### dstruct.py
```python
# Dodecahedron whole shells: exact split of the angle count (own geometry dgeo.py, Z[phi] integers only).
# a(n) = KA + Rn - Xabs - Xlin - Xspor - Xmulti, where KA = classes holding a ray of an axis cone, Rn = rays in no axis cone,
# Xabs = those rays lying in a class of an axis cone, Xlin / Xspor = classes of exactly two such rays whose cones share / do not share
# their special plane through the axis, Xmulti = (k - 1) for classes of k >= 3 such rays. Control: a(n) = the study's term.
import sys, json, collections, math
from dgeo import *
N0, NMAX = int(sys.argv[1]), int(sys.argv[2]); ref = json.load(open(sys.argv[3]))['dodecahedron']['whole_R1']; OUT = sys.argv[4]
def flat(z): return (z[0][0], z[0][1], z[1][0], z[1][1])
def phimul(z): return (mul(z[0], PHI), mul(z[1], PHI))
def cross4(a, b, c):
    M = [a, b, c]; out = []
    for k in range(4):
        cols = [j for j in range(4) if j != k]
        d = sum(M[0][cols[p[0]]] * M[1][cols[p[1]]] * M[2][cols[p[2]]] * s_ for p, s_ in (((0, 1, 2), 1), ((1, 2, 0), 1), ((2, 0, 1), 1), ((0, 2, 1), -1), ((1, 0, 2), -1), ((2, 1, 0), -1)))
        out.append((-1) ** k * d)
    return out
def lkey(x, y):
    k = dkey(x, y); return k[1:] if k[0] != 0 else ('inf',)
WL = []
for ci in range(60):
    if AXIS[ci]: WL.append(None); continue
    z = ZC[ci]; nv = cross4(*(flat(g) for g in z))
    w = tuple(sum(a * b for a, b in zip(nv, flat(phimul(g)))) for g in z)
    cand = [(w[1], -w[0], 0), (w[2], 0, -w[0]), (0, w[2], -w[1])]; v = next(c for c in cand if any(c)); WL.append(lkey(*zof(ci, v)))
FZ = [tuple(flat(g) for g in ZC[ci]) for ci in range(60)]
gcd = math.gcd
def fkey(ci, t):
    g1, g2, g3 = FZ[ci]; a, b, c = t
    x0 = a * g1[0] + b * g2[0] + c * g3[0]; x1 = a * g1[1] + b * g2[1] + c * g3[1]; y0 = a * g1[2] + b * g2[2] + c * g3[2]; y1 = a * g1[3] + b * g2[3] + c * g3[3]
    if y0 == 0 and y1 == 0:
        if x0 == 0 and x1 == 0: return None
        return (0, sgn((x0, x1)))
    c0 = y0 + y1; t0 = x0 * c0 - x1 * y1; t1 = x1 * c0 - x0 * y1 - x1 * y1; N = y0 * y0 + y0 * y1 - y1 * y1
    if N < 0: t0, t1, N = -t0, -t1, -N
    g = gcd(gcd(t0, t1), N); return (sgn((y0, y1)), t0 // g, t1 // g, N // g)
# control of the fast key against the plain one
for ci in (0, 7, 33):
    for t in ((1, 2, 3), (5, 0, 2), (0, 1, 0), (7, 3, 11)):
        x, y = zof(ci, t); assert (fkey(ci, t) is None and x == Z0 and y == Z0) or fkey(ci, t) == dkey(x, y)
phi_ = list(range(400))
for p in range(2, 400):
    if phi_[p] == p:
        for k in range(p, 400, p): phi_[k] -= phi_[k] // p
def Psi(n): return sum(phi_[m] for m in range(2, n + 2)) + sum(phi_[m] for m in range(n + 2, 2 * n + 4) if m % 2)
ok = True; rows = []
for n in range(N0, NMAX + 1):
    PR = {prim(t) for t in triples(n) if any(t)}
    inner = [t for t in PR if min(t) > 0]; wall = [t for t in PR if min(t) == 0]
    i3 = len(inner); i2 = sum(1 for t in wall if t[0] == 0 and t[1] > 0 and t[2] > 0)
    rays = collections.defaultdict(list)
    for ci in range(60):
        for t in wall: rays[ray3(ci, t)].append((ci, t))
    cls = {}
    def put(k, own):
        if k is None: return
        e = cls.get(k)
        if e is None: cls[k] = own
        elif type(e) is list: e.append(own)
        else: cls[k] = [e, own]
    for own in rays.values(): put(fkey(*own[0]), tuple(own))
    del rays
    for ci in range(60):
        for t in inner: put(fkey(ci, t), ((ci, t),))
    a = len(cls); KA = Rn = Xabs = Xlin = Xspor = Xmulti = 0
    lin = collections.Counter(); spor = collections.Counter(); ab = collections.Counter(); ex = dict(lin=set(), spor=set(), multi=set(), abs=set())
    for k, e in cls.items():
        R = e if type(e) is list else [e]
        isax = [any(AXIS[c] for c, t in own) for own in R]
        nonax = [own for own, f in zip(R, isax) if not f]; Rn += len(nonax)
        if any(isax):
            KA += 1; Xabs += len(nonax)
            for own in nonax: s_ = min((TYPE[c], t) for c, t in own); ab[s_[0]] += 1; ex['abs'].add(s_)
            continue
        if len(nonax) == 1: continue
        sig = tuple(sorted(min((TYPE[c], t) for c, t in own) for own in nonax))
        if len(nonax) > 2: Xmulti += len(nonax) - 1; ex['multi'].add(sig); continue
        same = any(WL[c1] == WL[c2] for c1, _ in nonax[0] for c2, _ in nonax[1])
        tp = f"{sig[0][0]}-{sig[1][0]}"
        if same: Xlin += 1; lin[tp] += 1; ex['lin'].add(sig)
        else: Xspor += 1; spor[tp] += 1; ex['spor'].add(sig)
    Rpred = 48 * i3 + 66 * i2 + 18
    good = (a == ref[n]) and (KA == 12 * Psi(n) + 6) and (Rn == Rpred) and (a == Rn + KA - Xabs - Xlin - Xspor - Xmulti); ok &= good
    rows.append(dict(n=n, a=a, KA=KA, Rn=Rn, i3=i3, i2=i2, Xabs=Xabs, Xlin=Xlin, Xspor=Xspor, Xmulti=Xmulti, lin=dict(lin), spor=dict(spor), abs={str(k): v for k, v in ab.items()},
                     ex_lin=sorted(ex['lin']), ex_spor=sorted(ex['spor']), ex_multi=sorted(ex['multi']), ex_abs=sorted(ex['abs']) if n <= 30 else []))
    print(f"PROGRESS {((n + 1) ** 3 - N0 ** 3) / ((NMAX + 1) ** 3 - N0 ** 3):.3f} n {n} a {a} ok {good} KA {KA} Rn {Rn} i3 {i3} i2 {i2} Xabs {Xabs} Xlin {Xlin} Xspor {Xspor} Xmulti {Xmulti}", flush=True)
    json.dump(rows, open(OUT, 'w'))
print('all shells: own count = study term, KA = 12 Psi + 6, Rn = 48 i3 + 66 i2 + 18, split adds up:', ok)
print('FINAL ok' if ok else 'FINAL FAIL')
```

### dcheck.py
```python
# Dodecahedron whole-shell angle sequence: check of the structural form a(n) = F(n) - X(n) on all 81 terms, and the tests of the
# two forms DICTO proposed (3D gnomon, 3D Fibonacci). Exact integers only; no node is built here.
# Inputs: whole_shells_R1.json (the study's terms), dstruct_0_80.json (the exact split measured by dstruct.py).
import json, sys
from fractions import Fraction as Fr
a = json.load(open(sys.argv[1]))['dodecahedron']['whole_R1']; R = json.load(open(sys.argv[2])); NT = len(a)
assert NT == 81 and len(R) == 81
phi = list(range(400))
for p in range(2, 400):
    if phi[p] == p:
        for k in range(p, 400, p): phi[k] -= phi[k] // p
def Psi(n): return sum(phi[m] for m in range(2, n + 2)) + sum(phi[m] for m in range(n + 2, 2 * n + 4) if m % 2)
def F(n): return 162 if n == 0 else 12 * Psi(n) + 216 * n * n + 258 * n + 129 + 3 * (-1) ** n - 120 * (n % 3 == 0)
def M(n): return 18 if n == 0 else 66 * n + 6 + 6 * (n % 2) - 12 * (n % 3 == 0)
def b(n): return 0 if n == 0 else (5 * n - 1) // 2
X = [F(n) - a[n] for n in range(NT)]
c = {}
c['own exact count = study term, 81 shells'] = all(r['a'] == a[r['n']] for r in R)
c['axis classes KA = 12 Psi(n) + 6'] = all(r['KA'] == 12 * Psi(r['n']) + 6 for r in R)
c['interior rays per cone i3 = (9n^2 - 3n + 2)/2, n >= 1'] = all(r['i3'] == (9 * r['n'] ** 2 - 3 * r['n'] + 2) // 2 for r in R[1:]) and R[0]['i3'] == 0
c['wall rays i2 = 6n + 1 - 2[3|n], n >= 1'] = all(r['i2'] == 6 * r['n'] + 1 - 2 * (r['n'] % 3 == 0) for r in R[1:]) and R[0]['i2'] == 2
c['rays outside axis cones Rn = 48 i3 + 66 i2 + 18'] = all(r['Rn'] == 48 * r['i3'] + 66 * r['i2'] + 18 for r in R)
c['mirror-plane rays by type: 3(b+1), 3(b+1), 3(b+1), 3b for types 2, 5, 6, 9 (n >= 1)'] = all(r['abs'].get('2', 0) == 3 * (b(r['n']) + 1) and r['abs'].get('5', 0) == 3 * (b(r['n']) + 1) and r['abs'].get('6', 0) == 3 * (b(r['n']) + 1) and r['abs'].get('9', 0) == 3 * b(r['n']) for r in R[1:])
Xm = [r['Xabs'] - M(r['n']) + r['Xlin'] + r['Xspor'] + r['Xmulti'] for r in R]
c['X(n) = F(n) - a(n) equals the measured merges (Xabs - M) + Xlin + Xspor + Xmulti, 81 shells'] = (X == Xm)
c['Xabs - M(n) >= 0'] = all(r['Xabs'] - M(r['n']) >= 0 for r in R)
c['X(n) >= 0, X(0) = 0, X(n) > 0 for 1 <= n <= 80'] = X[0] == 0 and all(x > 0 for x in X[1:])
c['X(n) divisible by 6'] = all(x % 6 == 0 for x in X)
for k, v in c.items(): print(('ok  ' if v else 'FAIL'), k)
print('n, a(n), F(n), X(n) = F(n) - a(n), parts (conic = Xabs - M, lin, spor, multi):')
for n in range(NT): print(f"{n} {a[n]} {F(n)} {X[n]}  ({R[n]['Xabs'] - M(n)}, {R[n]['Xlin']}, {R[n]['Xspor']}, {R[n]['Xmulti']})")
print('X(n):', X)
print('max X(n)/n:', max((Fr(X[n], n), n) for n in range(1, NT)), ' min X(n)/n:', min((Fr(X[n], n), n) for n in range(1, NT)), ' X(80)/a(80) =', float(Fr(X[80], a[80])))
# controls: each must fail
ctl = {}
def Fold(n): return 162 if n == 0 else 12 * Psi(n) + 120 * n * n + 198 * n + 117 + 3 * (-1) ** n - 120 * (n % 3 == 0)
ctl['a(n) = F(n) exactly (no merges): mismatches'] = sum(1 for n in range(NT) if F(n) != a[n])
ctl['build-only F of 20 Dec in place of F: shells with F_old - a < 0'] = sum(1 for n in range(NT) if Fold(n) - a[n] < 0)
def qfit(vals, P):
    bad = 0
    for cl in range(P):
        ns = [n for n in range(1, NT) if n % P == cl]
        if len(ns) < 4: return None
        x = ns[:3]
        def q(z):
            s = Fr(0)
            for xi in x:
                v = Fr(vals[xi])
                for xj in x:
                    if xj != xi: v *= Fr(z - xj, xi - xj)
                s += v
            return s
        bad += sum(1 for n in ns if q(n) != vals[n])
    return bad
best = min((qfit(X, P), P) for P in range(1, 21) if qfit(X, P) is not None)
ctl['X(n) as a quadratic quasi-polynomial of period P <= 20: fewest misses (misses, P)'] = best
bestT = None
for nm, g in (('phi(n)', lambda n: phi[n]), ('phi(n+1)', lambda n: phi[n + 1]), ('phi(n+2)', lambda n: phi[n + 2]), ('phi(2n+1)', lambda n: phi[2 * n + 1]), ('phi(2n+3)', lambda n: phi[2 * n + 3]), ('Psi(n)', Psi)):
    for mult in (6, 12, 18, 24, 30, 36, 48, 60, -6, -12, -24):
        Y = [X[n] - mult * g(n) for n in range(NT)]
        r_ = min((qfit(Y, P), P) for P in range(1, 13) if qfit(Y, P) is not None)
        if bestT is None or r_[0] < bestT[0]: bestT = (r_[0], r_[1], nm, mult)
ctl['X(n) - k * (one totient term) as quadratic quasi-polynomial of period <= 12: fewest misses (misses, P, term, k)'] = bestT
for k, v in ctl.items(): print('control', k, ':', v)
ctl_ok = ctl['a(n) = F(n) exactly (no merges): mismatches'] == 80 and best[0] > 0 and bestT[0] > 0
# ---------- DICTO's form 1: 3D gnomon ----------
print('--- 3D gnomon (DICTO) ---')
d1 = [a[n + 1] - a[n] for n in range(NT - 1)]; d2 = [d1[n + 1] - d1[n] for n in range(NT - 2)]; d3 = [d2[n + 1] - d2[n] for n in range(NT - 3)]
print('a first differences:', d1[:10]); print('a second differences:', d2[:10]); print('a third differences:', d3[:10], '; zero at', sum(1 for x in d3 if x == 0), 'of', len(d3))
G = {'centred dodecahedral shell 30k^2+2': lambda k: 30 * k * k + 2, 'dodecahedral gnomon (27k^2-45k+20)/2': lambda k: Fr(27 * k * k - 45 * k + 20, 2),
     'centred icosahedral shell 10k^2+2': lambda k: 10 * k * k + 2, 'icosahedral gnomon (15k^2-25k+12)/2': lambda k: Fr(15 * k * k - 25 * k + 12, 2),
     'centred dodecahedral number (2k+1)(5k^2+5k+1)': lambda k: (2 * k + 1) * (5 * k * k + 5 * k + 1), 'dodecahedral number k(3k-1)(3k-2)/2': lambda k: Fr(k * (3 * k - 1) * (3 * k - 2), 2),
     'centred icosahedral number (2k+1)(5k^2+5k+3)/3': lambda k: Fr((2 * k + 1) * (5 * k * k + 5 * k + 3), 3), 'icosahedral number k(5k^2-5k+2)/2': lambda k: Fr(k * (5 * k * k - 5 * k + 2), 2)}
Q = [216 * n * n + 258 * n + 129 + 3 * (-1) ** n - 120 * (n % 3 == 0) for n in range(NT)]; I3 = [(9 * n * n - 3 * n + 2) // 2 for n in range(NT)]
anyhit = False
for sname, s in (('a(n)', a), ('first differences of a', d1), ('second differences of a', d2), ('quadratic part F - 12 Psi', Q), ('interior rays of one cone i3', I3)):
    for gname, g in G.items():
        for sh in range(-2, 4):
            ns = [n for n in range(1, len(s)) if g(n + sh) != 0]
            ratios = {Fr(s[n]) / g(n + sh) for n in ns}
            if len(ratios) == 1: anyhit = True; print('  GNOMON HIT:', sname, '=', ratios.pop(), 'x', gname, 'at k = n +', sh)
            # longest run of a constant ratio from n = 1
print('  any series a constant multiple of one of the 8 figurate forms (shifts -2..3):', anyhit)
T = [sum(I3[1:n + 1]) for n in range(NT)]
print('  i3(n) = (9n^2-3n+2)/2 is the gnomon T(n) - T(n-1) of T(n) = n(3n^2+3n+2)/2:', all(T[n] == n * (3 * n * n + 3 * n + 2) // 2 for n in range(NT)), T[:8])
print('  i3(n) = C(n-1,2) + 4 C(n,2) + 4 C(n+1,2):', all(I3[n] == (n - 1) * (n - 2) // 2 + 4 * (n * (n - 1) // 2) + 4 * (n * (n + 1) // 2) for n in range(1, NT)))
# ---------- DICTO's form 2: 3D Fibonacci ----------
print('--- 3D Fibonacci (DICTO) ---')
fib = [1, 2, 3, 5, 8, 13, 21, 34, 55]; luc = [1, 3, 4, 7, 11, 18, 29, 47, 76]
xr = [Fr(X[n], n) for n in range(1, NT)]
def rank(n): return sum(1 for v in xr if v < Fr(X[n], n))
print('  X(n) at Fibonacci n:', [(n, X[n]) for n in fib]); print('  X(n) at Lucas n:', [(n, X[n]) for n in luc])
print('  rank of X(n)/n among the 80 shells (0 = smallest) at Fibonacci n:', [(n, rank(n)) for n in fib], '; at Lucas n:', [(n, rank(n)) for n in luc])
mean = lambda L: Fr(sum(L), len(L))
allm = mean(xr)
print('  mean X(n)/n over all n = %.3f; Fibonacci n >= 3: %.3f; Lucas n >= 3: %.3f' % (allm, mean([Fr(X[n], n) for n in fib if n >= 3]), mean([Fr(X[n], n) for n in luc if n >= 3])))
rows = []
for m in range(2, 22):
    for sh, nm in ((0, 'n'), (1, 'n+1'), (2, 'n+2')):
        L = [Fr(X[n], n) for n in range(1, NT) if (n + sh) % m == 0]
        rows.append((float(mean(L) / allm), m, nm, len(L)))
rows.sort(reverse=True)
print('  mean X/n when m divides n, n+1 or n+2, relative to the overall mean; largest 12 (ratio, m, which, shells):', [(round(r_, 2), m, nm, k) for r_, m, nm, k in rows[:12]])
print('  the same for the Fibonacci and Lucas moduli:', [(round(r_, 2), m, nm) for r_, m, nm, k in rows if m in (5, 8, 13, 21, 4, 7, 11, 18)])
# residual equal to a Fibonacci or Lucas number?
FS = set(); x, y = 1, 2
while x < 10 ** 7: FS.add(x); x, y = y, x + y
LS = set(); x, y = 2, 1
while x < 10 ** 7: LS.add(x); x, y = y, x + y
for dv in (1, 6, 12):
    print(f'  shells where X(n)/{dv} is a Fibonacci number:', [n for n in range(1, NT) if X[n] % dv == 0 and X[n] // dv in FS], '; a Lucas number:', [n for n in range(1, NT) if X[n] % dv == 0 and X[n] // dv in LS])
print('  Xlin/12, n = 0..12:', [Fr(R[n]['Xlin'], 12) for n in range(13)])
ok = all(c.values()) and ctl_ok
print('FINAL ok' if ok else 'FINAL FAIL')
```

### an2.py
```python
# multipliers: for two merged rays (primitive triples r1, r2 of cones c1, c2) z(r1) = lam z(r2), lam > 0 in Q(sqrt5); lam up to a positive rational
import json, sys, collections, math
from dgeo import *
R = json.load(open(sys.argv[1])); NM = int(sys.argv[2])
def flat(z): return (z[0][0], z[0][1], z[1][0], z[1][1])
def lam(c1, t1, c2, t2):
    z1, z2 = zof(c1, t1), zof(c2, t2)
    if dkey(*z1) != dkey(*z2): return None
    u1, u2 = (z1[0], z2[0]) if z2[0] != Z0 else (z1[1], z2[1])
    t = mul(u1, conj(u2)); g = math.gcd(t[0], t[1]); N = nrm(u2); s_ = 1 if N > 0 else -1
    p = (s_ * t[0] // g, s_ * t[1] // g); assert sgn(p) > 0
    return p
def name(p):
    # write p as r * phi^k if possible (unit times integer), else by its norm
    n_ = nrm(p)
    for k in range(-12, 13):
        u = (1, 0)
        for _ in range(abs(k)): u = mul(u, PHI if k > 0 else IPHI)
        if u == p: return f'phi^{k}'
    return f'{p[0]}+{p[1]}phi (norm {n_})'
bytype = {t: [c for c in range(60) if TYPE[c] == t] for t in range(12)}
out = {}
for kind in ('ex_lin', 'ex_spor'):
    cnt = collections.Counter(); per = collections.defaultdict(collections.Counter)
    for r in R[:NM + 1]:
        for sig in r[kind]:
            (t1, p1), (t2, p2) = sig; p1, p2 = tuple(p1), tuple(p2); found = set()
            for c1 in bytype[t1]:
                for c2 in bytype[t2]:
                    if c1 == c2: continue
                    l_ = lam(c1, p1, c2, p2)
                    if l_ is not None: found.add(name(l_))
            for f in found: cnt[f] += 1; per[f"{t1}-{t2}"][f] += 1
    print(kind, 'multipliers (primitive, up to positive rationals), count of merged ray pairs over shells 0..%d:' % NM)
    for k, v in cnt.most_common(40): print('   ', k, v)
    for tp in sorted(per): print('   types', tp, dict(per[tp].most_common(8)))
    units = sum(v for k, v in cnt.items() if k.startswith('phi^')); print('   unit multipliers (powers of phi):', units, 'of', sum(cnt.values()))
```

### an3.py
```python
# cone pairs sharing their special plane through the axis: is V_i = lam V_j with lam = phi^k ?
import collections, math
from dgeo import *
def flat(z): return (z[0][0], z[0][1], z[1][0], z[1][1])
def zmul(z, u): return (mul(z[0], u), mul(z[1], u))
def cross4(a, b, c):
    M = [a, b, c]; out = []
    for k in range(4):
        cols = [j for j in range(4) if j != k]
        d = sum(M[0][cols[p[0]]] * M[1][cols[p[1]]] * M[2][cols[p[2]]] * s_ for p, s_ in (((0, 1, 2), 1), ((1, 2, 0), 1), ((2, 0, 1), 1), ((0, 2, 1), -1), ((1, 0, 2), -1), ((2, 1, 0), -1)))
        out.append((-1) ** k * d)
    return out
def lkey(x, y):
    k = dkey(x, y); return k[1:] if k[0] != 0 else ('inf',)
NV, WL = {}, {}
mid = [ci for ci in range(60) if not AXIS[ci]]
for ci in mid:
    z = ZC[ci]; nv = cross4(*(flat(g) for g in z)); assert any(nv); NV[ci] = nv     # rank 3 over Q: the projection is injective on the cone lattice
    w = tuple(sum(a * b for a, b in zip(nv, flat(zmul(g, PHI)))) for g in z); assert any(w)
    cand = [(w[1], -w[0], 0), (w[2], 0, -w[0]), (0, w[2], -w[1])]; ks = {lkey(*zof(ci, c)) for c in cand if any(c)}; assert len(ks) == 1; WL[ci] = ks.pop()
planes = collections.defaultdict(list)
for ci in mid: planes[WL[ci]].append(ci)
print('special planes:', len(planes), 'sizes', sorted(len(v) for v in planes.values()))
U = {0: ONE, 1: PHI, -1: IPHI, 2: mul(PHI, PHI), -2: mul(IPHI, IPHI)}
tally = collections.Counter(); other = 0; npairs = 0
for k, L in planes.items():
    for i in L:
        for j in L:
            if i >= j: continue
            npairs += 1; hit = [e for e, u in U.items() if all(sum(a * b for a, b in zip(NV[i], flat(zmul(g, u)))) == 0 for g in ZC[j])]
            hitn = [e for e, u in U.items() if all(sum(a * b for a, b in zip(NV[i], flat(zmul(g, (-u[0], -u[1]))))) == 0 for g in ZC[j])]
            if not hit: other += 1
            for e in hit: tally[(tuple(sorted((TYPE[i], TYPE[j]))), e if TYPE[i] <= TYPE[j] else -e)] += 1
print('pairs of middle cones sharing their special plane:', npairs, '; pairs with V_i = phi^e V_j for no e in -2..2:', other)
for k, v in sorted(tally.items()): print('  types', k[0], 'V_low = phi^%d V_high' % k[1], v)
print('pairs of middle cones NOT sharing the plane:', len(mid) * (len(mid) - 1) // 2 - npairs)
# mirror planes: the three lines through the axis and a neighbour corner
mir = {lkey(*zproj(B)) for B in (B1, B2, B3)}
print('planes that are mirror planes:', sum(1 for k in planes if k in mir), 'cones in them', sum(len(planes[k]) for k in planes if k in mir), 'types', sorted({TYPE[c] for k in planes if k in mir for c in planes[k]}), '; other planes types', sorted({tuple(sorted(TYPE[c] for c in planes[k])) for k in planes if k not in mir}))
```

## Round 2: higher-dimensional lift (23 Dec 2026)

PURPOSE: DICTO proposed "maybe there is a higher dimension algorithm applicable": lift the count to a lattice of higher
dimension and count there. Tested here: the lift, what in it is rational and what is irrational, whether Beatty terms such as
⌊nφ⌋ (the counting form of the Fibonacci word) describe X(n), and what exact formula the lift gives. Credit for the proposal: DICTO.

### Result of round 2
- **The lift gives an exact formula for the full count, equal to all 81 terms, but it is a count over a fixed table, not a
  closed expression.** Let 𝒟 be the set of angle classes of all primitive coefficient triples t of the 60 cones (each class a
  point of the projective line over Z[φ] with a sign; see the lift below). Then for every n

      a(n) = #{ classes of 𝒟 that hold a triple t present at n },
      t (primitive, level s = sum of its entries) is present at n  iff  s | n  or  s | n+1,
          or all entries of t are positive and s | n+2,
          or t has exactly one odd entry, its even entries are not both 0, and s | 2n+1 or s | 2n+3
      (for n = 0: s | 1, or the one-odd-entry case with s | 3).

  No shell is built: the table is made once for all shells and each term is read off by divisibility. For n ≤ 80 the table has
  316,807 primitive triples per cone, 19,008,408 rays and 14,402,052 classes; the count equals the study's term at every shell
  0..80 (job dod-round2-2312, FINAL ok; control: the rule without the level n + 2 fails at 12 of 12 shells). This is a third
  independent route to the 81 terms (the study's program, round 1's per-shell split, this table), and it proves nothing new by
  itself: it restates the definition in the lifted lattice. It does show that the presence rule of step 1 is exact for every
  cone and every triple.
- **X(n) is a multiple of 12** at all 81 shells (round 1 said 6).
- **Beatty terms: ruled out on the 81 terms.** X(n), its partial sums, and each of its three parts (linear, quadratic, conic)
  are not in the rational span of a quasi-polynomial (period 1, 2 or 6; degree 2, for the partial sums degree 3) together with
  the 14 terms ⌊nφ⌋, n⌊nφ⌋, ⌊nφ⌋², ⌊2nφ⌋, ⌊3nφ⌋, n⌊2nφ⌋, ⌊(n+1)φ⌋, ⌊(n+2)φ⌋, ⌊(2n+1)φ⌋, ⌊(2n+3)φ⌋, ⌊n√5⌋, n⌊n√5⌋, ⌊⌊nφ⌋φ⌋,
  ⌊nφ³⌋ (exact rank test over Q on shells 1..80, 15 tests, all negative; ⌊n/φ⌋ and ⌊nφ²⌋ are ⌊nφ⌋ ∓ n and so included).
  A made-up sequence of that form is found by the same test (positive control).
- **One family of merges has an exact divisor-pair formula** (equal to the direct count at shells 1..80): the wall ray
  (p, 0, q) of one cone and the ray (p, q, q) of another have the same angle for all p, q (the relation is linear, multiplier φ or 1/φ), and both are present
  at shell n iff the reduced pair (p, q), p, q ≥ 1, satisfies
      (p + q) | n, n+1, 2n+1 or 2n+3,   and   (p + 2q) | n, n+1 or n+2, or (p odd, q even and (p + 2q) | 2n+1 or 2n+3).
  Number of such pairs, n = 1..20: 2, 4, 5, 7, 6, 10, 11, 8, 11, 12, 9, 14, 10, 10, 13, 18, 11, 12, 14, 13 (not in the OEIS).
  This is the shape every part of X(n) has: a count of divisor pairs (d, d′) of the five numbers n, n+1, n+2, 2n+1, 2n+3
  joined by a fixed algebraic relation. It is not a totient sum, not a quasi-polynomial and not a Beatty sequence.

### The lift: dimension and polytope
- **Dimension 6 for the nodes.** All nodes lie in (1/15)·Z[φ]³, which is Z⁶ by a + bφ ↦ (a, b) (the encoding of
  GoldenModules.lean; multiplication by φ is the integer matrix phiV there). Physical space is the real embedding, the twin
  space the Galois twin φ ↦ −1/φ (GoldenMinpoly.lean).
- **But each cone is only a rank-3 sublattice** Z C + Z P + Z Q of that rank-6 lattice. On a rank-3 sublattice the twin
  coordinates are a linear function of the physical ones, so for one cone there is no window: its shell is the rational
  polytope of step 1 in its own coordinates (α, β, γ): five layers α + β + γ = 2n, 2n+1, 2n+2, 2n+3, 2n+4 of the positive
  octant with parity conditions. That is the Ehrhart part of the problem, and it is already closed: (9n² − 3n + 2)/2,
  6n + 1 − 2[3 | n], ⌊(5n − 1)/2⌋ and, for rays seen in a plane lattice, the totient sums Ψ(n).
- **Dimension 4 for the angles.** The projection z of step 2 takes a node to Z[φ]² = Z⁴ (physical plane × twin plane). An
  angle is not a lattice point but an orbit: z up to multiplication by a positive λ in Q(√5), which scales the physical plane
  by λ and the twin plane by its conjugate λ′. So a(n) counts the points of the projective line over Z[φ] (with a sign) met
  by 60 × 5 triangles that lie in 48 rank-3 and 12 rank-2 sublattices of Z⁴.
- **Dimension 6 for the merges.** A merge between cones j and i is a pair (t, t′) in Z³ × Z³, t in cone j, t′ in cone i, with
  z_j(t) z̄_i(t′) real and positive: two bilinear equations with rational coefficients (the rational part and the √5 part of
  the imaginary part) and one sign. The solution set is a 4-dimensional variety in R⁶ (a cone over the graph of the partner
  map of step 8), not a polytope; X(n) counts its primitive lattice points whose two level sums obey the presence rule.

### Which part is rational, which is irrational
- Rational: the shell polytope of each cone; the two bilinear equations; the partner map (a rational 3 × 3 matrix for the 96
  cone pairs with multiplier φ^±1, three rational quadratic forms for the other 1032 pairs); the condition that the partner
  lies in its cone; the presence rule. φ enters only through the integer matrix of multiplication by φ.
- Irrational: one condition only, the sign of the multiplier. For a quadratic pair the multiplier is λ(t) = x(t) + y(t)φ with
  x, y rational linear forms in t, and λ(t) > 0 is a half-space with an irrational boundary plane (it holds no rational ray
  outside the special plane). For the 96 linear pairs the sign is constant, so nothing irrational is left there.
- Why no Beatty term appears: Beatty and Sturmian terms come from counting ALL lattice points of a full-rank lattice in a
  region with an irrational boundary (the window of a cut-and-project set, as in the golden-slice study, where the heights
  l(L) = 5Z + φZ fill the window densely). Here the lattice points counted are not all points of the region: they are the
  thin set that also satisfies the two divisor conditions, and the irrational plane only decides on which side a partner
  falls. The rank tests above agree: no Beatty term on the 81 terms.

### Counting algorithms: what applies
- Ehrhart theory and Barvinok's algorithm apply to the rational polytopes, that is to the per-cone counts, which are closed
  already by hand (steps 3, 5, 6); they would reproduce those quasi-polynomials and add nothing.
- They do not apply to X(n): the merge set is a variety of degree 2 with divisibility side conditions, not a parametric
  polytope. For a pair of divisors (d, d′) the lattice points to count lie on {level of t = d} ∩ {level of the partner = d′}:
  a line segment for the 96 linear pairs, a conic for the 1032 quadratic pairs and for the conic part.

### Not settled, with the exact obstacle
- A closed formula for X(n). Obstacle, part by part:
  (i) linear part (96 cone pairs): each family is a divisor-pair count of lattice points on segments, as the wall family
  above; a complete formula needs every family listed with its matrix, its parities and the overlaps between families
  (classes of three rays, rays shared on walls). Finite work, not done; only the wall family is written out and checked.
  (ii) quadratic part and conic part: for divisors d, d′ the number of integer points t on a conic, with the partner divided
  by g(t) = gcd of three quadratic forms. That is a representation problem for binary quadratic forms over Z[φ] (the
  multipliers found have norms −5, −11, −19, −29, −31, …, the norms of Z[φ]), with the irrational sign condition on top. No
  formula found; this is the true obstacle to a closed form.
- X(n) = o(n²) and X(n) > 0 for every n ≥ 1: still unproved.
- Lean: the table formula is not a route for Lean at this size (14.4 million classes for 81 terms); the per-shell term
  modules (terms 0..13 proved) remain the method. GoldenModules (phiV, the Z⁶ encoding) is the right carrier for a future
  proof of step 8's linear case, V_i = φ^±1 V_j, which is a finite statement about 96 cone pairs.

### Sources read for this round
studies 2026-11-13-golden-slice-window (scripts/slice_window.py: window W = l(P), Lawrence's formula, exact Q(φ) pairs) and
2026-11-12-og-galois-window (og_window.py: Twin Step Lemma); GoldenModules.lean (ofList, phiV, phiHom, inflation). The
arithmetic in pairs a + bφ here follows the same convention as slice_window.py.

### Check output (round2.py, all 81 terms; PROGRESS lines "n, table count, study term, ok" for n = 0..80 all ok, left out)
```
primitive triples per cone in the table: 316807
table: rays (cone, triple) 19008408 ; direction classes 14402052
A. direction table + divisibility rule = study term at every shell 0..80: True
   control (rule without the level n+2): mismatches in shells 1..12: 12
B. X(n): in the span of a degree-2 quasi-polynomial of period 1 and the 14 Beatty terms (rank 13 on 80 shells)? False
B. X(n): in the span of a degree-2 quasi-polynomial of period 2 and the 14 Beatty terms (rank 16 on 80 shells)? False
B. X(n): in the span of a degree-2 quasi-polynomial of period 6 and the 14 Beatty terms (rank 28 on 80 shells)? False
B. partial sums of X: in the span of a degree-3 quasi-polynomial of period 1 and the 14 Beatty terms (rank 14 on 80 shells)? False
B. partial sums of X: in the span of a degree-3 quasi-polynomial of period 2 and the 14 Beatty terms (rank 18 on 80 shells)? False
B. partial sums of X: in the span of a degree-3 quasi-polynomial of period 6 and the 14 Beatty terms (rank 34 on 80 shells)? False
B. linear part: in the span of a degree-2 quasi-polynomial of period 1 and the 14 Beatty terms (rank 13 on 80 shells)? False
B. linear part: in the span of a degree-2 quasi-polynomial of period 2 and the 14 Beatty terms (rank 16 on 80 shells)? False
B. linear part: in the span of a degree-2 quasi-polynomial of period 6 and the 14 Beatty terms (rank 28 on 80 shells)? False
B. quadratic part: in the span of a degree-2 quasi-polynomial of period 1 and the 14 Beatty terms (rank 13 on 80 shells)? False
B. quadratic part: in the span of a degree-2 quasi-polynomial of period 2 and the 14 Beatty terms (rank 16 on 80 shells)? False
B. quadratic part: in the span of a degree-2 quasi-polynomial of period 6 and the 14 Beatty terms (rank 28 on 80 shells)? False
B. conic part: in the span of a degree-2 quasi-polynomial of period 1 and the 14 Beatty terms (rank 13 on 80 shells)? False
B. conic part: in the span of a degree-2 quasi-polynomial of period 2 and the 14 Beatty terms (rank 16 on 80 shells)? False
B. conic part: in the span of a degree-2 quasi-polynomial of period 6 and the 14 Beatty terms (rank 28 on 80 shells)? False
   positive control (a made-up sequence of this form) found in the span: True
   Fibonacci word w(n) = floor((n+1)phi) - floor(n phi) - 1 against X(n)/6 mod 2: agreements 30 of 80 ; ones in w 50 ; ones in X/6 mod 2 0
C. wall family: pairs (p, q) with wall ray (p, 0, q) and ray (p, q, q) both present, by the divisor rule, = the merged pairs of that family found directly, shells 1..80: True ; first differences []
   count of the family per shell, n = 1..20: [2, 4, 5, 7, 6, 10, 11, 8, 11, 12, 9, 14, 10, 10, 13, 18, 11, 12, 14, 13]
FINAL ok
```
(The line on the Fibonacci word is void: X(n)/6 is even at every shell.)

### round2.py
```python
# Round 2 (23 Dec 2026): DICTO's proposal "maybe there is a higher dimension algorithm applicable". Exact integers only.
# A. Direction table: every primitive coefficient triple t of every one of the 60 cones that can carry a node of some whole shell
#    n <= NMAX is listed ONCE (no shell is built), with its direction class (z(t) in Z[phi]^2 = Z^4 modulo positive elements of
#    Q(sqrt5)) and its level s. Then a(n) = number of classes holding a triple that is present at n, where "present" is the
#    divisibility rule: s | n or s | n+1; or all entries positive and s | n+2; or exactly one odd entry, the even entries not both 0,
#    and s | 2n+1 or s | 2n+3  (for n = 0: s | 1 or, with one odd entry, s | 3).  Compared with the study's terms.
# B. Beatty / Sturmian test of X(n) = F(n) - a(n) and of its partial sums: exact rank test over Q.
# C. One linear family as a divisor-pair count: wall ray (p, 0, q) against the ray (p, q, q).
# Usage: round2.py NMAX terms.json dstruct.json
import sys, json, math
import numpy as np
from fractions import Fraction as Fr
from dgeo import *
NMAX = int(sys.argv[1]); a_ref = json.load(open(sys.argv[2]))['dodecahedron']['whole_R1']; R = json.load(open(sys.argv[3]))
S1, S2 = NMAX + 2, 2 * NMAX + 3
# ---------- A ----------
g = np.arange(S2 + 1, dtype=np.int64)
A_, B_ = np.meshgrid(g, g, indexing='ij'); A_ = A_.ravel(); B_ = B_.ravel(); keep = A_ + B_ <= S2; A_, B_ = A_[keep], B_[keep]
tri = []
for c in range(S2 + 1):
    m = A_ + B_ + c <= S2; a, b = A_[m], B_[m]; cc = np.full(a.shape, c, dtype=np.int64); s = a + b + cc
    ok = (s > 0) & (np.gcd(np.gcd(a, b), cc) == 1)
    nodd = (a % 2) + (b % 2) + (cc % 2); evsum = np.where(a % 2 == 0, a, 0) + np.where(b % 2 == 0, b, 0) + np.where(cc % 2 == 0, cc, 0)
    oneodd = (nodd == 1) & (evsum > 0)
    ok &= (s <= S1) | oneodd
    tri.append(np.stack([a[ok], b[ok], cc[ok], oneodd[ok].astype(np.int64)], 1))
tri = np.concatenate(tri); ta, tb, tc = tri[:, 0], tri[:, 1], tri[:, 2]; ts = ta + tb + tc; tone = tri[:, 3] == 1; tpos = (ta > 0) & (tb > 0) & (tc > 0)
print('primitive triples per cone in the table:', len(tri), flush=True)
def flat(z): return (z[0][0], z[0][1], z[1][0], z[1][1])
def vsgn(a0, a1):
    p, q = 2 * a0 + a1, a1
    return np.where((p >= 0) & (q >= 0), ((p != 0) | (q != 0)).astype(np.int64), np.where((p <= 0) & (q <= 0), -1, np.where(p * p > 5 * q * q, np.sign(p), np.sign(q))))
keys = []; lev = []; one = []; pos = []
for ci in range(60):
    g1, g2, g3 = (flat(gz) for gz in ZC[ci])
    x0 = ta * g1[0] + tb * g2[0] + tc * g3[0]; x1 = ta * g1[1] + tb * g2[1] + tc * g3[1]; y0 = ta * g1[2] + tb * g2[2] + tc * g3[2]; y1 = ta * g1[3] + tb * g2[3] + tc * g3[3]
    yz = (y0 == 0) & (y1 == 0); onax = yz & (x0 == 0) & (x1 == 0)
    c0 = y0 + y1; t0 = x0 * c0 - x1 * y1; t1 = x1 * c0 - x0 * y1 - x1 * y1; N = y0 * y0 + y0 * y1 - y1 * y1
    assert max(abs(t0).max(), abs(t1).max(), abs(N).max()) < 2 ** 62
    sg = np.where(N < 0, -1, 1); t0, t1, N = t0 * sg, t1 * sg, N * sg
    gg = np.gcd(np.gcd(t0, t1), N); gg = np.where(gg == 0, 1, gg)
    k = np.stack([np.where(yz, 0, vsgn(y0, y1)), np.where(yz, vsgn(x0, x1), t0 // gg), np.where(yz, 0, t1 // gg), np.where(yz, 0, N // gg)], 1)
    m = ~onax; keys.append(k[m]); lev.append(ts[m]); one.append(tone[m]); pos.append(tpos[m])
    if ci in (0, 7, 33):      # control of the vector key against the plain exact key of dgeo
        for j in range(0, len(tri), max(1, len(tri) // 200)):
            x, y = zof(ci, (int(ta[j]), int(tb[j]), int(tc[j])))
            if x == Z0 and y == Z0: assert onax[j]
            else: assert tuple(int(v) for v in k[j]) == (dkey(x, y) + (0, 0))[:4], (ci, j)
keys = np.concatenate(keys); lev = np.concatenate(lev); one = np.concatenate(one); pos = np.concatenate(pos)
order = np.lexsort((keys[:, 3], keys[:, 2], keys[:, 1], keys[:, 0])); ks = keys[order]
new = np.ones(len(ks), dtype=bool); new[1:] = np.any(ks[1:] != ks[:-1], axis=1); cid = np.empty(len(ks), dtype=np.int64); cid[order] = np.cumsum(new) - 1
ncls = int(new.sum()); del keys, ks, order
print('table: rays (cone, triple)', len(lev), '; direction classes', ncls, flush=True)
a_tab = []
for n in range(NMAX + 1):
    pr = (lev > 0) & ((n + 1) % lev == 0)
    pr |= one & ((2 * n + 3) % lev == 0)
    if n >= 1: pr |= (n % lev == 0) | (pos & ((n + 2) % lev == 0)) | (one & ((2 * n + 1) % lev == 0))
    seen = np.zeros(ncls, dtype=bool); seen[cid[pr]] = True; a_tab.append(int(seen.sum()))
    print(f"PROGRESS {(n + 1) / (NMAX + 1):.3f} n {n} table count {a_tab[-1]} study term {a_ref[n]} {'ok' if a_tab[-1] == a_ref[n] else 'MISMATCH'}", flush=True)
okA = a_tab == a_ref[:NMAX + 1]
print('A. direction table + divisibility rule = study term at every shell 0..%d:' % NMAX, okA)
# control: the rule without the level n+2 (the window fillers' top layer) must fail
bad = 0
for n in range(1, min(NMAX, 12) + 1):
    pr = ((n + 1) % lev == 0) | (one & ((2 * n + 3) % lev == 0)) | (n % lev == 0) | (one & ((2 * n + 1) % lev == 0))
    seen = np.zeros(ncls, dtype=bool); seen[cid[pr]] = True; bad += int(seen.sum()) != a_ref[n]
print('   control (rule without the level n+2): mismatches in shells 1..%d:' % min(NMAX, 12), bad)
# ---------- B ----------
phi_ = list(range(400))
for p in range(2, 400):
    if phi_[p] == p:
        for k in range(p, 400, p): phi_[k] -= phi_[k] // p
def Psi(n): return sum(phi_[m] for m in range(2, n + 2)) + sum(phi_[m] for m in range(n + 2, 2 * n + 4) if m % 2)
def F(n): return 162 if n == 0 else 12 * Psi(n) + 216 * n * n + 258 * n + 129 + 3 * (-1) ** n - 120 * (n % 3 == 0)
NN = list(range(1, NMAX + 1)); X = {n: F(n) - a_ref[n] for n in range(NMAX + 1)}
def fphi(m): return (m + math.isqrt(5 * m * m)) // 2          # floor(m phi), exact
def fr5(m): return math.isqrt(5 * m * m)                       # floor(m sqrt5), exact
def rank(rows):
    M = [list(map(Fr, r)) for r in rows]; rk = 0; ncol = len(M[0])
    for c in range(ncol):
        piv = next((i for i in range(rk, len(M)) if M[i][c] != 0), None)
        if piv is None: continue
        M[rk], M[piv] = M[piv], M[rk]; pv = M[rk][c]; M[rk] = [v / pv for v in M[rk]]
        for i in range(len(M)):
            if i != rk and M[i][c] != 0:
                f = M[i][c]; M[i] = [u - f * v for u, v in zip(M[i], M[rk])]
        rk += 1
    return rk
def inspan(basis, target):      # columns = basis functions on NN; is target in their rational span?
    rows = [[f(n) for f in basis] for n in NN]; r0 = rank(rows); r1 = rank([r + [target[n]] for r, n in zip(rows, NN)])
    return r0, r1 == r0
def qp(P, deg): return [(lambda n, r=r, k=k: (n ** k) if n % P == r else 0) for r in range(P) for k in range(deg + 1)]
BEATTY = {'floor(n phi)': lambda n: fphi(n), 'n floor(n phi)': lambda n: n * fphi(n), 'floor(n phi)^2': lambda n: fphi(n) ** 2, 'floor(2n phi)': lambda n: fphi(2 * n),
          'floor((n+1) phi)': lambda n: fphi(n + 1), 'floor((n+2) phi)': lambda n: fphi(n + 2), 'floor((2n+1) phi)': lambda n: fphi(2 * n + 1), 'floor((2n+3) phi)': lambda n: fphi(2 * n + 3),
          'floor(n sqrt5)': lambda n: fr5(n), 'n floor(n sqrt5)': lambda n: n * fr5(n), 'floor(floor(n phi) phi)': lambda n: fphi(fphi(n)), 'floor(n phi^3)': lambda n: 2 * n + fr5(n),
          'floor(3n phi)': lambda n: fphi(3 * n), 'n floor(2n phi)': lambda n: n * fphi(2 * n)}
S = {}; acc = 0
for n in range(NMAX + 1): acc += X[n]; S[n] = acc
parts = {'X(n)': X, 'partial sums of X': S}
if len(R) > NMAX:
    Mf = lambda n: 18 if n == 0 else 66 * n + 6 + 6 * (n % 2) - 12 * (n % 3 == 0)
    parts['linear part'] = {r['n']: r['Xlin'] for r in R}; parts['quadratic part'] = {r['n']: r['Xspor'] + r['Xmulti'] for r in R}; parts['conic part'] = {r['n']: r['Xabs'] - Mf(r['n']) for r in R}
okB = True
if NMAX >= 80:
    for nm, tg in parts.items():
        for P in (1, 2, 6):
            deg = 3 if nm.startswith('partial') else 2
            basis = qp(P, deg) + list(BEATTY.values()); r0, ins = inspan(basis, tg)
            print(f"B. {nm}: in the span of a degree-{deg} quasi-polynomial of period {P} and the {len(BEATTY)} Beatty terms (rank {r0} on {len(NN)} shells)? {ins}")
            okB &= not ins
    # positive control: a sequence that is of this form must be found
    ctl = {n: 5 * n * n - 3 * n + 7 * (n % 6 == 2) + 3 * fphi(n) - 2 * n * fphi(2 * n) + fr5(n) for n in range(NMAX + 1)}
    r0, ins = inspan(qp(6, 2) + list(BEATTY.values()), ctl); print('   positive control (a made-up sequence of this form) found in the span:', ins); okB &= ins
    # first differences of the Sturmian (Fibonacci) word against X(n) mod small numbers: X(n)/6 mod 2 and the word
    w = [fphi(n + 1) - fphi(n) - 1 for n in NN]; x2 = [(X[n] // 6) % 2 for n in NN]
    print('   Fibonacci word w(n) = floor((n+1)phi) - floor(n phi) - 1 against X(n)/6 mod 2: agreements', sum(1 for u, v in zip(w, x2) if u == v), 'of', len(NN), '; ones in w', sum(w), '; ones in X/6 mod 2', sum(x2))
# ---------- C ----------
def divs(*Ns): return {m for N in Ns for m in range(2, N + 1) if N % m == 0}
okC = None
if len(R) > NMAX:
    miss = []
    for n in range(1, NMAX + 1):
        Wd = divs(n, n + 1, 2 * n + 1, 2 * n + 3); Bd = divs(n, n + 1, n + 2); Bo = divs(2 * n + 1, 2 * n + 3)
        pred = set()
        for m in Wd:
            for p in range(1, m):
                q = m - p
                if math.gcd(p, q) == 1 and ((p + 2 * q) in Bd or (p % 2 == 1 and q % 2 == 0 and (p + 2 * q) in Bo)): pred.add((p, q))
        got = {(s0[1][0], s0[1][2]) for s0, s1 in R[n]['ex_lin'] if s0[0] == 3 and s1[0] == 9 and s1[1][1] == 0 and s0[1][1] == s0[1][2] and s1[1][0] == s0[1][0] and s1[1][2] == s0[1][2]}
        if pred != got: miss.append((n, sorted(pred - got)[:3], sorted(got - pred)[:3]))
    okC = not miss
    print('C. wall family: pairs (p, q) with wall ray (p, 0, q) and ray (p, q, q) both present, by the divisor rule, = the merged pairs of that family found directly, shells 1..%d:' % NMAX, okC, '; first differences', miss[:5])
    print('   count of the family per shell, n = 1..20:', [sum(1 for s0, s1 in R[n]['ex_lin'] if s0[0] == 3 and s1[0] == 9 and s1[1][1] == 0 and s0[1][1] == s0[1][2]) for n in range(1, min(NMAX, 20) + 1)])
print('FINAL ok' if okA and bad > 0 and okB else 'FINAL FAIL')
```
