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


## Round 3: the φ-merge part (23 Dec 2026)

DICTO chose to solve the φ-merge part first, before the OEIS entry. He also gave three further leads for this round: the half-shell split, the refinement view and the full-solid view. Each has its own subsection below. Work with Claude (Anthropic).

### Result

For n ≥ 1 the golden part of the merge count is

**X_lin(n) = 12 · (1 + A(n) + B(n) + C(n) + D(n) + E(n))**,

where each letter counts primitive integer triples t under one fixed integer map t → t′, both t and t′ being present at shell n by the presence rule of round 2. It equals the direct exact count of golden merges at every shell 1..80 (X_lin(0) = 0). The formula uses no geometry: five integer maps and the presence rule.

Presence rule (round 2). A primitive triple t with level s = sum of entries is present at shell n ≥ 1 if s | n, or s | n+1, or all entries are positive and s | n+2, or t has exactly one odd entry and a positive even entry and s | 2n+1 or s | 2n+3.

| type | source triples t | partner t′ (g = content of the numerator) | level of t | level of t′ | per shell, n = 1..20 |
|---|---|---|---|---|---|
| A | (a, b, c), all > 0, b > c | (3a+10c, 3b−3c, 3b−2c)/g, g = 3 if 3 divides c, else 1 | a+b+c | (3a+6b+5c)/g | 0, 0, 0, 0, 0, 0, 1, 1, 1, 2, 2, 1, 4, 3, 3, 6, 5, 4, 6, 5 |
| B | (a, b, c), all > 0, b > c | (4a+10c, a+3b−2c, 3b−3c)/g, g in 1, 2, 3, 6 | a+b+c | (5a+6b+5c)/g | 0, 0, 1, 3, 4, 4, 6, 6, 8, 10, 12, 14, 15, 16, 18, 20, 22, 20, 21, 22 |
| C | (p, 0, q), p, q > 0 | (p, q, q) | p+q | p+2q | 2, 4, 5, 7, 6, 10, 11, 8, 11, 12, 9, 14, 10, 10, 13, 18, 11, 12, 14, 13 |
| D | (0, b, c), b > c > 0 | (10c, 3b−3c, 3b−2c)/g, g = 3 if 3 divides c, else 1 | b+c | (6b+5c)/g | 0, 0, 0, 0, 0, 1, 2, 1, 1, 1, 1, 1, 2, 1, 3, 2, 2, 1, 2, 1 |
| E | (a, 0, c), a, c > 0 | (4a, a+3c, 3c)/g, g = 3 if 3 divides a, else 1 | a+c | (5a+6c)/g | 0, 0, 1, 2, 1, 1, 4, 1, 3, 3, 2, 3, 2, 2, 5, 6, 4, 1, 3, 3 |
| 1 | vertex ray (0, 0, 1) or (0, 1, 0) | edge-midpoint ray (0, 1, 1) | 1 | 2 | 1 at every shell |

Divisor-pair form. Write Div(n) for the set of divisors of n, n+1, n+2, 2n+1, 2n+3. Each letter is

Σ over d in Div(n), d′ in Div(n) of c(d, d′), with c(d, d′) = number of primitive source triples t of level d, admitted at n by the rule, whose partner t′ has level d′ and is admitted at n.

For the wall types C, D, E the two level equations fix t, so c(d, d′) is 0 or 1. Type C: q = d′ − d, p = 2d − d′, so c = 1 exactly when d < d′ < 2d and gcd(d, d′) = 1, with t admitted (d | n, d | n+1, or d odd and d | 2n+1 or 2n+3) and t′ admitted (d′ | n, n+1 or n+2, or p odd, q even and d′ | 2n+1 or 2n+3). This is the wall family of round 2. For D and E the same holds with their level forms. For the interior types A and B, c(d, d′) counts the primitive triples on the segment a+b+c = d, level form = g·d′, inside the region b > c.

Values, n = 0..80:

- X_lin(n): 0, 36, 60, 96, 156, 144, 204, 300, 216, 300, 348, 324, 408, 408, 396, 516, 636, 540, 468, 564, 540, 612, 624, 540, 696, 612, 636, 780, 576, 516, 732, 864, 684, 660, 732, 684, 708, 888, 804, 732, 780, 600, 876, 708, 936, 912, 780, 696, 984, 960, 672, 972, 1092, 612, 960, 972, 888, 936, 1104, 1104, 1020, 828, 888, 1020, 948, 960, 1416, 1068, 792, 840, 1476, 1116, 1332, 912, 696, 1128, 1536, 888, 900, 1224, 1296
- X_quad(n) = X(n) − X_lin(n): 0, 0, 12, 36, 48, 36, 144, 156, 204, 156, 228, 156, 276, 144, 276, 252, 396, 228, 360, 348, 372, 288, 408, 468, 540, 312, 432, 420, 504, 324, 720, 528, 564, 288, 576, 408, 576, 360, 660, 696, 924, 528, 660, 372, 576, 456, 780, 624, 1008, 768, 600, 588, 912, 432, 924, 672, 840, 576, 840, 828, 972, 636, 948, 804, 936, 588, 984, 636, 900, 708, 1308, 852, 1188, 732, 732, 624, 1008, 696, 1104, 1068, 1356
- A(n), n = 1..80: 0, 0, 0, 0, 0, 0, 1, 1, 1, 2, 2, 1, 4, 3, 3, 6, 5, 4, 6, 5, 6, 7, 4, 5, 6, 7, 7, 8, 6, 11, 11, 11, 12, 14, 7, 16, 15, 11, 12, 16, 9, 18, 15, 13, 16, 22, 12, 18, 17, 14, 21, 29, 10, 21, 20, 22, 22, 28, 18, 24, 23, 22, 23, 26, 18, 38, 29, 22, 25, 38, 21, 39, 29, 21, 29, 42, 19, 33, 34, 32
- B(n): 0, 0, 1, 3, 4, 4, 6, 6, 8, 10, 12, 14, 15, 16, 18, 20, 22, 20, 21, 22, 23, 24, 23, 24, 24, 23, 25, 22, 23, 25, 27, 23, 23, 23, 25, 24, 29, 28, 24, 25, 23, 26, 25, 29, 30, 22, 24, 30, 30, 23, 28, 32, 26, 29, 28, 24, 28, 30, 36, 33, 25, 27, 30, 28, 32, 41, 32, 23, 24, 43, 38, 36, 28, 22, 31, 41, 29, 24, 30, 35
- C(n): 2, 4, 5, 7, 6, 10, 11, 8, 11, 12, 9, 14, 10, 10, 13, 18, 11, 12, 14, 13, 15, 15, 11, 19, 12, 15, 20, 14, 8, 19, 23, 15, 12, 17, 16, 15, 18, 17, 18, 18, 11, 20, 13, 23, 19, 17, 14, 24, 20, 12, 21, 21, 9, 22, 21, 18, 18, 24, 21, 17, 15, 19, 22, 18, 18, 29, 17, 13, 15, 29, 20, 25, 13, 11, 22, 31, 15, 14, 23, 25
- D(n): 0, 0, 0, 0, 0, 1, 2, 1, 1, 1, 1, 1, 2, 1, 3, 2, 2, 1, 2, 1, 2, 1, 2, 3, 3, 2, 4, 1, 2, 1, 3, 2, 3, 2, 2, 1, 3, 3, 2, 1, 3, 3, 2, 3, 3, 1, 2, 2, 4, 2, 4, 2, 2, 2, 3, 4, 3, 3, 4, 3, 2, 1, 3, 1, 3, 2, 4, 3, 2, 3, 5, 2, 2, 1, 3, 3, 3, 1, 4, 4
- E(n): 0, 0, 1, 2, 1, 1, 4, 1, 3, 3, 2, 3, 2, 2, 5, 6, 4, 1, 3, 3, 4, 4, 4, 6, 5, 5, 8, 2, 3, 4, 7, 5, 4, 4, 6, 2, 8, 7, 4, 4, 3, 5, 3, 9, 7, 2, 5, 7, 8, 4, 6, 6, 3, 5, 8, 5, 6, 6, 12, 7, 3, 4, 6, 5, 8, 7, 6, 4, 3, 9, 8, 8, 3, 2, 8, 10, 7, 2, 10, 11

Size. Summed over shells 1..80, X_lin is 59,568 of 105,156 merges (56.6 %) and X_quad is 45,588 (43.4 %). X_lin(n)/n lies between 348/37 (n = 74) and 300/7 (n = 7); X_quad(n)/n between 0 (n = 1) and 51/2 (n = 8). X_lin, X_quad and X are multiples of 12 at every shell; X_quad ≥ 0 at every shell.

Definition used. X_lin counts golden merges between cones whose projected lattices are golden multiples (the 96 ordered = 48 unordered pairs with V_i = φ V_j). There are further golden merges between cones that do not share the lattice: 12 or more per shell from n = 5, on single planes (three more types, 12 face pairs each, with planes (1, −1, 4)·t = 0 and (7, −5, 20)·t = 0). With them, X_φ(n) = all golden merges:

- X_φ(n), n = 0..80: 0, 36, 60, 96, 156, 156, 216, 312, 228, 312, 360, 336, 432, 420, 420, 540, 660, 576, 492, 600, 576, 648, 648, 576, 732, 648, 672, 828, 612, 564, 768, 900, 720, 696, 780, 732, 744, 924, 840, 768, 828, 660, 924, 744, 972, 948, 816, 744, 1032, 1020, 708, 1008, 1128, 660, 1008, 1020, 936, 972, 1152, 1152, 1056, 876, 936, 1068, 984, 1008, 1464, 1104, 840, 900, 1536, 1152, 1368, 948, 732, 1176, 1596, 948, 936, 1272, 1344
- X(n) − X_φ(n): 0, 0, 12, 36, 48, 24, 132, 144, 192, 144, 216, 144, 252, 132, 252, 228, 372, 192, 336, 312, 336, 252, 384, 432, 504, 276, 396, 372, 468, 276, 684, 492, 528, 252, 528, 360, 540, 324, 624, 660, 876, 468, 612, 336, 540, 420, 744, 576, 960, 708, 564, 552, 876, 384, 876, 624, 792, 540, 792, 780, 936, 588, 900, 756, 900, 540, 936, 600, 852, 648, 1248, 816, 1152, 696, 696, 576, 948, 636, 1068, 1020, 1308

X_φ is 62,460 of 105,156 (59.4 %). These three types are in the divisor-pair table of the check (r3fam.py, types 10 to 12), equal to the direct count at all shells, but have no map-only formula above.

### 1. The merge families

Of the 1128 pairs of the 48 cones that do not hold the axis corner, 48 unordered pairs have V_i = φ V_j (round 1). The exact enumeration over all 2256 ordered cone pairs (r3fam.py) finds 62 families (cone types, faces of the two rays, plane or whole cone, integer matrix M with t′ = M t / content), every face pair of a family having the same table. Grouped by equal counts they give 12 types; 9 belong to golden cone pairs:

| r3fam type | face of t → face of t′ | cone types (j → i) | face pairs | letter |
|---|---|---|---|---|
| 1 | interior → interior | 2 → 8, 9 → 3 | 12 | A |
| 2 | interior → interior | 5 → 3, 6 → 8 | 12 | B |
| 3, 4 | wall (C, Q) or (C, P) → interior | 1 → 8, 10 → 3; 2 → 8, 9 → 3 | 8 + 4 | C |
| 5 | wall (P, Q) → interior | 2 → 8, 5 → 3 | 12 | D |
| 6, 7 | wall (C, Q) → interior | 4 → 3, 7 → 8; 5 → 3, 6 → 8 | 6 + 6 | E |
| 8, 9 | vertex ray → wall (P, Q) | several | 10 + 2 | 1 |

Each letter has 12 face pairs, which is the order of the symmetry group fixing the axis (rotations by thirds, half-turns and mirrors, order 12). The check confirms that the 12 face pairs of a letter have identical count tables. That they are one orbit of the group was not run as a separate test; it is read from the count 12 and the identical tables. In the printed output of r3fam.py the supports are bit strings in the order Q, P, C (the label printed there says C, P, Q).

Overlaps. At every shell 0..80 the graph of golden links is a set of disjoint pairs: no ray has two golden partners, no cycle, every component has two rays. So merges = links and no inclusion–exclusion term is needed up to shell 80.

### 2. Proof of the linear part, step by step

1. Presence rule. The node triples of whole shell n (n ≥ 1) are: all entries even with sum 2n or 2n+2; all even, all ≥ 2, sum 2n+4; one odd entry and a positive even entry, sum 2n+1 or 2n+3. A primitive t of level s gives a ray of the shell exactly when some multiple k·t is a node triple. If k·t has all entries even then k is even (t is primitive), so (k/2)·s = n, n+1 or n+2, and "all ≥ 2" means all entries of t positive. If k·t has one odd entry then k is odd, t has one odd entry and a positive even entry, and k·s = 2n+1 or 2n+3. This is the rule. Proved from the node list; checked on all 60 cones and 81 shells in round 2.
2. The partner map is linear. For a golden cone pair, φ·V_j = V_i as rational spaces of dimension 3 (a finite fact: three generator identities; Lean statement below). The projection z_i is injective on the rational span of cone i (rank 3; finite fact). So M = z_i⁻¹ ∘ (multiplication by φ) ∘ z_j is a rational linear map of triples, and z_i(M t) = φ z_j(t). A ray t of cone j and a ray t′ of cone i have projections in the ratio (positive rational)·φ exactly when t′ is a positive multiple of M t. Hence the golden partners of cone j in cone i are the rays with M t ≥ 0, and t′ = M t / content. Proved, given the finite facts.
3. Which rays count. A link merges two directions only if the two rays are different rays in space, lie in no cone holding the axis corner and in no mirror plane. On the listed source regions the check finds no excluded ray: the map-only count (r3closed.py), which applies no exclusion, equals the geometric count at all shells. Verified to shell 80, not proved for all n.
4. Families are disjoint. A ray lies in the relative interior of exactly one face of the fan of 60 cones, and by step 2 it has at most one partner in a given cone. So links with different face pairs are different links, and each link is counted once. Proved.
5. No ray in two links. Verified at shells 0..80 (all components are pairs). Not proved for all n. Obstacle: it needs the finite exact computation that the image regions M(cone j) ∩ cone i of the listed maps contain no source region of another map (an intersection of rational cones for each chain of two maps); this was not run.
6. X_lin ≤ X. Each golden link joins two rays that F(n) counts separately and a(n) counts once, and the links are disjoint pairs, so X − X_lin ≥ 0. Verified at all shells.

Status: the formula is proved up to the finite facts of step 2 and the two items marked "verified to shell 80" (steps 3 and 5); it is checked exactly against the direct count at shells 1..80.

Lean statement for a later step (statement only, not built). Over GoldenModules (V = Fin 6 → ℤ, phiV = multiplication by φ), with axisA the axis corner and G i k the k-th generator of cone i:

```lean
/-- φ · (cone j) lies in the rational span of cone i modulo the ℤ[φ]-line of the axis. -/
def GoldenIncl (A : V) (Gi Gj : Fin 3 → V) : Prop :=
  ∀ k : Fin 3, ∃ (m : ℤ) (c : Fin 3 → ℤ) (a b : ℤ), m ≠ 0 ∧
    m • phiV (Gj k) = ∑ l, c l • Gi l + a • A + b • phiV A

/-- (cone i) lies in the rational span of φ · (cone j) modulo the axis line. -/
def GoldenInclRev (A : V) (Gi Gj : Fin 3 → V) : Prop :=
  ∀ k : Fin 3, ∃ (m : ℤ) (c : Fin 3 → ℤ) (a b : ℤ), m ≠ 0 ∧
    m • Gi k = ∑ l, c l • phiV (Gj l) + a • A + b • phiV A

def RationalIncl (A : V) (Gi Gj : Fin 3 → V) : Prop :=
  ∀ k : Fin 3, ∃ (m : ℤ) (c : Fin 3 → ℤ) (a b : ℤ), m ≠ 0 ∧
    m • Gj k = ∑ l, c l • Gi l + a • A + b • phiV A

/-- The 96 pairs of cones with a shared special plane: 48 with e = ±1, 48 with e = 0. -/
theorem dodecahedron_golden_pairs :
    (∀ p ∈ goldenPairs, GoldenIncl axisA (G p.1) (G p.2) ∧ GoldenInclRev axisA (G p.1) (G p.2)) ∧
    (∀ p ∈ rationalPairs, RationalIncl axisA (G p.1) (G p.2) ∧ RationalIncl axisA (G p.2) (G p.1)) ∧
    goldenPairs.length = 48 ∧ rationalPairs.length = 48
```

Here goldenPairs, rationalPairs : List (Fin 60 × Fin 60) and G : Fin 60 → Fin 3 → V are the tables given by an3.py and dgeo.py; each instance is a finite identity in ℤ⁶ with explicit witnesses m, c, a, b.

### 3. Check

Direct count (r3direct.py, own geometry, exact integers): per shell, the rays of the 48 cones outside the axis cones and mirror planes are grouped by exact angle class; pairs with multiplier (rational)·φ^±1 are links. Formula side (r3fam.py): table of links for all cone pairs and all 316,807 primitive triples per cone, summed by the presence rule. Map-only side (r3closed.py): the five integer maps above.

```
primitive triples per cone: 316807
formula links (all golden) = direct count, shells 0..80: True []
formula links (golden cone pairs) = direct count, shells 0..80: True []
direct: link graph is a forest (links = merges, no cycle) at every shell, both versions: True ; component sizes seen: ['2']
families (cone-pair maps with face supports): 62 ; every face pair of a family has the same table: True
orbit types (same sharing flag, face dimensions, plane or whole cone, and the same counts at all shells): 12
type 1: golden cone pair True; faces of dimension 3 -> 3; whole cone; cone types (j, i) [(2, 8), (9, 3)]; face pairs 12; links per face pair n = 1..16: [0, 0, 0, 0, 0, 0, 1, 1, 1, 2, 2, 1, 4, 3, 3, 6]
     example: types 2 -> 8, supports 111 -> 111 (bits: C, P, Q), t' = M t / 3 / g, M = ((3, 0, 10), (0, 3, -3), (0, 3, -2)), contents g seen [1, 3]; total links of the type n = 1..12: [0, 0, 0, 0, 0, 0, 12, 12, 12, 24, 24, 12]
type 2: golden cone pair True; faces of dimension 3 -> 3; whole cone; cone types (j, i) [(5, 3), (6, 8)]; face pairs 12; links per face pair n = 1..16: [0, 0, 1, 3, 4, 4, 6, 6, 8, 10, 12, 14, 15, 16, 18, 20]
     example: types 5 -> 3, supports 111 -> 111 (bits: C, P, Q), t' = M t / 3 / g, M = ((4, 0, 10), (1, 3, -2), (0, 3, -3)), contents g seen [1, 2, 3, 6]; total links of the type n = 1..12: [0, 0, 12, 36, 48, 48, 72, 72, 96, 120, 144, 168]
type 3: golden cone pair True; faces of dimension 2 -> 3; plane w.t = 0, w = (0, 1, 0); cone types (j, i) [(1, 8), (10, 3)]; face pairs 8; links per face pair n = 1..16: [2, 4, 5, 7, 6, 10, 11, 8, 11, 12, 9, 14, 10, 10, 13, 18]
     example: types 1 -> 8, supports 101 -> 111 (bits: C, P, Q), t' = M t / 1 / g, M = ((1, 0, 0), (0, 0, 1), (0, 0, 1)), contents g seen [1]; total links of the type n = 1..12: [16, 32, 40, 56, 48, 80, 88, 64, 88, 96, 72, 112]
type 4: golden cone pair True; faces of dimension 2 -> 3; whole cone; cone types (j, i) [(2, 8), (9, 3)]; face pairs 4; links per face pair n = 1..16: [2, 4, 5, 7, 6, 10, 11, 8, 11, 12, 9, 14, 10, 10, 13, 18]
     example: types 2 -> 8, supports 011 -> 111 (bits: C, P, Q), t' = M t / 3 / g, M = ((3, 0, 10), (0, 3, -3), (0, 3, -2)), contents g seen [3]; total links of the type n = 1..12: [8, 16, 20, 28, 24, 40, 44, 32, 44, 48, 36, 56]
type 5: golden cone pair True; faces of dimension 2 -> 3; whole cone; cone types (j, i) [(2, 8), (5, 3)]; face pairs 12; links per face pair n = 1..16: [0, 0, 0, 0, 0, 1, 2, 1, 1, 1, 1, 1, 2, 1, 3, 2]
     example: types 2 -> 8, supports 110 -> 111 (bits: C, P, Q), t' = M t / 3 / g, M = ((3, 0, 10), (0, 3, -3), (0, 3, -2)), contents g seen [1, 3]; total links of the type n = 1..12: [0, 0, 0, 0, 0, 12, 24, 12, 12, 12, 12, 12]
type 6: golden cone pair True; faces of dimension 2 -> 3; plane w.t = 0, w = (0, 1, 0); cone types (j, i) [(4, 3), (7, 8)]; face pairs 6; links per face pair n = 1..16: [0, 0, 1, 2, 1, 1, 4, 1, 3, 3, 2, 3, 2, 2, 5, 6]
     example: types 4 -> 3, supports 101 -> 111 (bits: C, P, Q), t' = M t / 3 / g, M = ((4, 0, 0), (1, 3, 3), (0, 0, 3)), contents g seen [1, 3]; total links of the type n = 1..12: [0, 0, 6, 12, 6, 6, 24, 6, 18, 18, 12, 18]
type 7: golden cone pair True; faces of dimension 2 -> 3; whole cone; cone types (j, i) [(5, 3), (6, 8)]; face pairs 6; links per face pair n = 1..16: [0, 0, 1, 2, 1, 1, 4, 1, 3, 3, 2, 3, 2, 2, 5, 6]
     example: types 5 -> 3, supports 101 -> 111 (bits: C, P, Q), t' = M t / 3 / g, M = ((4, 10, 0), (1, -2, 3), (0, -3, 3)), contents g seen [1, 3]; total links of the type n = 1..12: [0, 0, 6, 12, 6, 6, 24, 6, 18, 18, 12, 18]
type 8: golden cone pair True; faces of dimension 1 -> 2; plane w.t = 0, w = (0, 1, 0); cone types (j, i) [(1, 8), (1, 10), (3, 10), (4, 1), (4, 3), (5, 1)]; face pairs 10; links per face pair n = 1..16: [1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1]
     example: types 1 -> 8, supports 100 -> 110 (bits: C, P, Q), t' = M t / 3 / g, M = ((3, 5, 0), (0, 0, 3), (0, -1, 3)), contents g seen [3]; total links of the type n = 1..12: [10, 10, 10, 10, 10, 10, 10, 10, 10, 10, 10, 10]
type 9: golden cone pair True; faces of dimension 1 -> 2; whole cone; cone types (j, i) [(2, 8), (5, 3)]; face pairs 2; links per face pair n = 1..16: [1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1]
     example: types 2 -> 8, supports 010 -> 110 (bits: C, P, Q), t' = M t / 3 / g, M = ((3, 0, 10), (0, 3, -3), (0, 3, -2)), contents g seen [3]; total links of the type n = 1..12: [2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2]
type 10: golden cone pair False; faces of dimension 3 -> 3; plane w.t = 0, w = (7, -5, 20); cone types (j, i) [(1, 4), (10, 7)]; face pairs 12; links per face pair n = 1..16: [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]
     example: types 1 -> 4, supports 111 -> 111 (bits: C, P, Q), t' = M t / 135 / g, M = ((-110, 175, -25), (73, 25, 35), (74, 5, 115)), contents g seen [135]; total links of the type n = 1..12: [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]
type 11: golden cone pair False; faces of dimension 3 -> 3; plane w.t = 0, w = (1, -1, 4); cone types (j, i) [(3, 4), (8, 7)]; face pairs 12; links per face pair n = 1..16: [0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 1, 1, 1, 1, 2, 2]
     example: types 3 -> 4, supports 111 -> 111 (bits: C, P, Q), t' = M t / 15 / g, M = ((30, 15, 15), (-3, 3, 3), (-2, 2, 7)), contents g seen [15, 45]; total links of the type n = 1..12: [0, 0, 0, 0, 0, 0, 0, 12, 12, 12, 12, 12]
type 12: golden cone pair False; faces of dimension 2 -> 3; plane w.t = 0, w = (7, -5, 20); cone types (j, i) [(1, 4), (3, 4), (8, 7), (10, 7)]; face pairs 12; links per face pair n = 1..16: [0, 0, 0, 0, 1, 1, 1, 0, 0, 0, 0, 1, 0, 1, 0, 0]
     example: types 1 -> 4, supports 110 -> 111 (bits: C, P, Q), t' = M t / 135 / g, M = ((-110, 175, -25), (73, 25, 35), (74, 5, 115)), contents g seen [135]; total links of the type n = 1..12: [0, 0, 0, 0, 12, 12, 12, 0, 0, 0, 0, 12]
X_lin(n) (golden cone pairs), n = 0..80: [0, 36, 60, 96, 156, 144, 204, 300, 216, 300, 348, 324, 408, 408, 396, 516, 636, 540, 468, 564, 540, 612, 624, 540, 696, 612, 636, 780, 576, 516, 732, 864, 684, 660, 732, 684, 708, 888, 804, 732, 780, 600, 876, 708, 936, 912, 780, 696, 984, 960, 672, 972, 1092, 612, 960, 972, 888, 936, 1104, 1104, 1020, 828, 888, 1020, 948, 960, 1416, 1068, 792, 840, 1476, 1116, 1332, 912, 696, 1128, 1536, 888, 900, 1224, 1296]
X_phi(n) (all golden links), n = 0..80: [0, 36, 60, 96, 156, 156, 216, 312, 228, 312, 360, 336, 432, 420, 420, 540, 660, 576, 492, 600, 576, 648, 648, 576, 732, 648, 672, 828, 612, 564, 768, 900, 720, 696, 780, 732, 744, 924, 840, 768, 828, 660, 924, 744, 972, 948, 816, 744, 1032, 1020, 708, 1008, 1128, 660, 1008, 1020, 936, 972, 1152, 1152, 1056, 876, 936, 1068, 984, 1008, 1464, 1104, 840, 900, 1536, 1152, 1368, 948, 732, 1176, 1596, 948, 936, 1272, 1344]
X_quad(n) = X(n) - X_lin(n): [0, 0, 12, 36, 48, 36, 144, 156, 204, 156, 228, 156, 276, 144, 276, 252, 396, 228, 360, 348, 372, 288, 408, 468, 540, 312, 432, 420, 504, 324, 720, 528, 564, 288, 576, 408, 576, 360, 660, 696, 924, 528, 660, 372, 576, 456, 780, 624, 1008, 768, 600, 588, 912, 432, 924, 672, 840, 576, 840, 828, 972, 636, 948, 804, 936, 588, 984, 636, 900, 708, 1308, 852, 1188, 732, 732, 624, 1008, 696, 1104, 1068, 1356]
X(n) - X_phi(n): [0, 0, 12, 36, 48, 24, 132, 144, 192, 144, 216, 144, 252, 132, 252, 228, 372, 192, 336, 312, 336, 252, 384, 432, 504, 276, 396, 372, 468, 276, 684, 492, 528, 252, 528, 360, 540, 324, 624, 660, 876, 468, 612, 336, 540, 420, 744, 576, 960, 708, 564, 552, 876, 384, 876, 624, 792, 540, 792, 780, 936, 588, 900, 756, 900, 540, 936, 600, 852, 648, 1248, 816, 1152, 696, 696, 576, 948, 636, 1068, 1020, 1308]
X_quad >= 0: True ; X - X_phi >= 0: True ; multiples of 12: X_lin True X_phi True X_quad True X - X_phi True
share of X summed over shells 1..80: X_lin (59568, 0.5664726691772224), X_phi (62460, 0.593974666210202), X_quad (45588, 0.4335273308227776)
X_lin/n range: (Fraction(348, 37), 74) (Fraction(300, 7), 7) ; X_quad/n range: (Fraction(0, 1), 1) (Fraction(51, 2), 8)
control (presence rule without the level n+2): mismatches in shells 1..20: 19
FINAL ok
```

```
type A  interior -> interior, t' = (3a+10c, 3b-3c, 3b-2c)/g, b > c: equals the geometric count per face pair (r3fam type 1) at shells 1..80: True; contents g seen [1, 3]; first terms [0, 0, 0, 0, 0, 0, 1, 1, 1, 2, 2, 1, 4, 3, 3, 6, 5, 4, 6, 5]
type B  interior -> interior, t' = (4a+10c, a+3b-2c, 3b-3c)/g, b > c: equals the geometric count per face pair (r3fam type 2) at shells 1..80: True; contents g seen [1, 2, 3, 6]; first terms [0, 0, 1, 3, 4, 4, 6, 6, 8, 10, 12, 14, 15, 16, 18, 20, 22, 20, 21, 22]
type C  wall (p, q) -> interior, t' = (p, q, q): equals the geometric count per face pair (r3fam type 3) at shells 1..80: True; contents g seen [1]; first terms [2, 4, 5, 7, 6, 10, 11, 8, 11, 12, 9, 14, 10, 10, 13, 18, 11, 12, 14, 13]
type D  wall (b, c) -> interior, t' = (10c, 3b-3c, 3b-2c)/g, b > c: equals the geometric count per face pair (r3fam type 5) at shells 1..80: True; contents g seen [1, 3]; first terms [0, 0, 0, 0, 0, 1, 2, 1, 1, 1, 1, 1, 2, 1, 3, 2, 2, 1, 2, 1]
type E  wall (a, c) -> interior, t' = (4a, a+3c, 3c)/g: equals the geometric count per face pair (r3fam type 6) at shells 1..80: True; contents g seen [1, 3]; first terms [0, 0, 1, 2, 1, 1, 4, 1, 3, 3, 2, 3, 2, 2, 5, 6, 4, 1, 3, 3]
X_lin(n) = 12 (1 + A(n) + B(n) + C(n) + D(n) + E(n)) equals the direct count of golden merges between golden cone pairs, shells 1..80: True
control (type E with a wrong map): mismatches in shells 1..20: 18
FINAL ok
```

Controls that fail as they must: the presence rule without the level n+2 misses at 19 of shells 1..20; type E with a wrong map misses at 18 of 20.

### 4. OEIS search (read only, 23 Dec 2026)

No match for: X_lin(n); X_lin(n)/12 (3, 5, 8, 13, 12, 17, 25, 18, 25, 29, 27, 34); A(n); B(n); D(n); E(n); X_quad(n); |A_out(n)|; |A_in(n)|; the overlap of the halves. C(n) was searched in round 2 (no match). Also no match for Acum(n) and its gnomon (dodecahedron) and for Acum(n) of the icosahedron.

### DICTO's half-shell split

DICTO: "there must be a finite proportional connection between the inward pointing heptahedra and the outward pointing ones in successive half shells". Whole shell n = outward half (moved pieces, a+b+c = n) ∪ inward half (turned window pieces, a+b+c = n−1). A_out(n), A_in(n) are their angle sets.

Verdict: partly. The piece counts of the two halves are shifted copies (T_n inward, T_(n+1) outward), but the angle sets are not: A_in(n+1) is not A_out(n), not its half-turn, and the sizes differ at every shell. The connection that does hold is by levels, and it is finite:

- Outward half of shell n: levels n and n+1, and the odd level 2n+3 (one odd entry, a positive even entry).
- Inward half of shell n: level n+2 with all entries positive, level n+1 with at least two entries positive, and the odd level 2n+1.
- So A_in(n) ⊂ A_out(n−1) ∪ A_out(n+1): the even levels of the inward half are those of the next outward half, restricted to nodes off the corners and edges, and its odd level is the odd level of the previous outward half. This follows from the presence rule, split by half; the split rule reproduces the study's build-only terms (outward) and whole terms (union) at all 81 shells.

(a) Exact, shells 0..80 (r3half.py): |A_in(n)| = |A_out(n−1)| at 0 of 80 shells; A_in(n) = A_out(n−1) as sets at 0 of 80; equal after a half-turn at 0 of 80. A_out(n−1) lies inside A_in(n) only at n = 1. Both sets are closed under the half-turn at every shell.

- |A_out(n)|, n = 0..20: 162, 516, 1140, 1872, 3168, 4584, 6012, 8136, 10308, 12552, 15492, 18456, 21540, 25296, 29028, 32772, 37128, 41892, 46368, 51756, 57048 (the build-only terms)
- |A_in(n)|: 0, 240, 726, 1500, 2442, 3780, 5274, 6924, 9084, 11496, 13902, 16884, 19902, 23232, 26898, 30936, 34914, 39252, 44148, 48816, 54234
- overlap |A_out ∩ A_in|: 0, 108, 270, 528, 822, 1188, 1662, 2124, 2700, 3396, 4110, 4884, 5862, 6636, 7698, 8844, 10074, 11028, 12468, 13668, 15186

(b) a(n) = |A_out| + |A_in| − overlap holds at all shells. For the dodecahedron none of the four sequences (whole, outward, inward, overlap) lies in the span of the test basis (quadratic quasi-polynomials of period 6, totient sums, quarter-totient sums; 40 functions, 79 shells, exact rank test); for the icosahedron and the cube all four do. So the split does not remove the irregular part: each half already carries merges.

The merges are not mainly half-to-half coincidences (r3cross.py, shells 0..80, rays of the 48 cones outside the axis cones and mirror planes): of 89,328 merged classes, 30,060 are merged inside the outward half, 37,020 inside the inward half, and 25,788 (28.9 %) only across the halves; per shell the across-only share lies between 16.3 % (n = 69) and 43.1 % (n = 58). Of the 62,460 golden links, 18,588 lie in the outward half, 26,112 in the inward half, 18,960 (30.4 %) in no common half. The overlap of the halves (15 % of a(80)) is almost all the same ray present in both halves, not a merge. So X(n) is not an overlap of two shifted copies of one sequence, and no recurrence follows from the split.

(c) Controls by the study's own program (r3half_ctl.py; dodecahedron to shell 12 agrees with the table). Cube: A_out(n−1) ⊂ A_in(n) ⊂ A_out(n) at 80 of 80 shells, so the inward half adds no new angle and the whole count equals the outward count. Icosahedron: neither inclusion holds beyond n = 1 (|A_out| = 50, 140, 300, 500, 820, 1200; |A_in| = 0, 60, 170, 380, 610, 960; overlap 0, 40, 90, 200, 290, 460); all its parts have closed forms in the basis.

```
basis: quadratic quasi-polynomial of period 6 (18), totient sums T(n+k), T_odd(n+k), k = -1..3, T_odd(2n+k), k = -1, 1, 3, 5 (14), sums of q(m) over odd m to 2n+k and 4n+k (8)
== dodecahedron: shells 0..12
  |A_out| : [162, 516, 1140, 1872, 3168, 4584, 6012, 8136, 10308, 12552, 15492, 18456, 21540]
  |A_in|  : [0, 240, 726, 1500, 2442, 3780, 5274, 6924, 9084, 11496, 13902, 16884, 19902]
  overlap : [0, 108, 270, 528, 822, 1188, 1662, 2124, 2700, 3396, 4110, 4884, 5862]
  whole   : [162, 648, 1596, 2844, 4788, 7176, 9624, 12936, 16692, 20652, 25284, 30456, 35580]
  |A_in(n)| = |A_out(n-1)| at 0 of 12 shells; A_in(n) = A_out(n-1) as sets at 0 ; turned by 180 degrees at 0
  A_out(n-1) inside A_in(n) at 1 of 12 shells; A_in(n) inside A_out(n) at 0 of 12
  new in A_in(n) against A_out(n-1): [78, 252, 480, 840, 1248, 1800, 2328, 3132, 3996, 4896, 5964, 7068] ; lost: [0, 42, 120, 270, 636, 1110, 1416, 2184, 2808, 3546, 4572, 5622]
  share of the whole count: outward only [408, 870, 1344, 2346, 3396, 4350, 6012, 7608] inward only [132, 456, 972, 1620, 2592, 3612, 4800, 6384] ; at the last shell: overlap/whole = 0.1648, inward only/whole = 0.3946
== icosahedron: shells 0..80
  |A_out| : [50, 140, 300, 500, 820, 1200, 1560, 2120, 2700, 3280, 4020, 4800, 5560]
  |A_in|  : [0, 60, 170, 380, 610, 960, 1350, 1800, 2330, 2980, 3570, 4360, 5130]
  overlap : [0, 40, 90, 200, 290, 460, 630, 820, 1050, 1360, 1570, 1940, 2250]
  whole   : [50, 160, 380, 680, 1140, 1700, 2280, 3100, 3980, 4900, 6020, 7220, 8440]
  |A_in(n)| = |A_out(n-1)| at 0 of 80 shells; A_in(n) = A_out(n-1) as sets at 0 ; turned by 180 degrees at 0
  A_out(n-1) inside A_in(n) at 1 of 80 shells; A_in(n) inside A_out(n) at 0 of 80
  new in A_in(n) against A_out(n-1): [10, 40, 100, 160, 260, 360, 520, 640, 840, 1000, 1240, 1440] ; lost: [0, 10, 20, 50, 120, 210, 280, 430, 560, 710, 900, 1110]
  share of the whole count: outward only [100, 210, 300, 530, 740, 930, 1300, 1650] inward only [20, 80, 180, 320, 500, 720, 980, 1280] ; at the last shell: overlap/whole = 0.2613, inward only/whole = 0.3647
  closed-form test (79 shells, rank 40): whole in the span of the basis: True
  closed-form test (79 shells, rank 40): |A_out| in the span of the basis: True
  closed-form test (79 shells, rank 40): |A_in| in the span of the basis: True
  closed-form test (79 shells, rank 40): overlap in the span of the basis: True
== cube: shells 0..80
  |A_out| : [36, 96, 192, 300, 456, 636, 828, 1080, 1356, 1620, 1944, 2316, 2700]
  |A_in|  : [0, 48, 108, 204, 324, 492, 648, 876, 1128, 1380, 1680, 2004, 2364]
  overlap : [0, 48, 108, 204, 324, 492, 648, 876, 1128, 1380, 1680, 2004, 2364]
  whole   : [36, 96, 192, 300, 456, 636, 828, 1080, 1356, 1620, 1944, 2316, 2700]
  |A_in(n)| = |A_out(n-1)| at 0 of 80 shells; A_in(n) = A_out(n-1) as sets at 0 ; turned by 180 degrees at 0
  A_out(n-1) inside A_in(n) at 80 of 80 shells; A_in(n) inside A_out(n) at 80 of 80
  new in A_in(n) against A_out(n-1): [12, 12, 12, 24, 36, 12, 48, 48, 24, 60, 60, 48] ; lost: [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]
  share of the whole count: outward only [48, 84, 96, 132, 144, 180, 204, 228] inward only [0, 0, 0, 0, 0, 0, 0, 0] ; at the last shell: overlap/whole = 0.9802, inward only/whole = 0.0000
  closed-form test (79 shells, rank 40): whole in the span of the basis: True
  closed-form test (79 shells, rank 40): |A_out| in the span of the basis: True
  closed-form test (79 shells, rank 40): |A_in| in the span of the basis: True
  closed-form test (79 shells, rank 40): overlap in the span of the basis: True
== dodecahedron (table, 0..80): shells 0..80
  |A_out| : [162, 516, 1140, 1872, 3168, 4584, 6012, 8136, 10308, 12552, 15492, 18456, 21540]
  |A_in|  : [0, 240, 726, 1500, 2442, 3780, 5274, 6924, 9084, 11496, 13902, 16884, 19902]
  overlap : [0, 108, 270, 528, 822, 1188, 1662, 2124, 2700, 3396, 4110, 4884, 5862]
  whole   : [162, 648, 1596, 2844, 4788, 7176, 9624, 12936, 16692, 20652, 25284, 30456, 35580]
  |A_in(n)| = |A_out(n-1)| at 0 of 80 shells; A_in(n) = A_out(n-1) as sets at 0 ; turned by 180 degrees at 0
  A_out(n-1) inside A_in(n) at 1 of 80 shells; A_in(n) inside A_out(n) at 0 of 80
  new in A_in(n) against A_out(n-1): [78, 252, 480, 840, 1248, 1800, 2328, 3132, 3996, 4896, 5964, 7068] ; lost: [0, 42, 120, 270, 636, 1110, 1416, 2184, 2808, 3546, 4572, 5622]
  share of the whole count: outward only [408, 870, 1344, 2346, 3396, 4350, 6012, 7608] inward only [132, 456, 972, 1620, 2592, 3612, 4800, 6384] ; at the last shell: overlap/whole = 0.1548, inward only/whole = 0.4190
  closed-form test (79 shells, rank 40): whole in the span of the basis: False
  closed-form test (79 shells, rank 40): |A_out| in the span of the basis: False
  closed-form test (79 shells, rank 40): |A_in| in the span of the basis: False
  closed-form test (79 shells, rank 40): overlap in the span of the basis: False
```

```
r3cross.py, totals over the shells 0..80: merged classes 89328, merges 89580, within_out 30060, within_in 37020, across_only 25788; golden links 62460 (equal to the direct count at 81 of 81 shells), out 18588, in 26112, across 18960; FINAL ok
```

### DICTO's refinement view

DICTO: "there are also axes going out in a set number of directions and each shell lies between the limits of their expansion... making more shells is the same mathematically as making each shell's pieces smaller". So a(n) counts the distinct directions of the points of one fixed fan of 60 cones refined to mesh 1/(n+1).

Verdict: confirmed as the structure of the count; it does not by itself give the merge count.

- Confirmed. The direction table of round 2 is this view made exact: a direction is a primitive triple of a cone, and it belongs to shell n when its level divides n, n+1, n+2, 2n+1 or 2n+3. For the 12 cones at the axis the angle depends on two of the three coordinates only, the third is free, and the divisor condition becomes a bound on the height: this is why their count is the Farey-type totient sum Ψ(n), as for the tetrahedron, cube and octahedron. For the other 48 cones the projection is injective, each primitive triple is its own slope, and the count is of visible points of ℤ³ with level dividing the mesh numbers.
- Over ℤ[φ]. The angle class of a ray is the slope x/y of z = x + ωy with x, y in ℤ[φ], a Farey fraction of ℚ(√5). A merge is a slope reached from two cones. The lattice of each cone has rank 3 inside the rank-4 lattice ℤ[φ]², so the slopes of a cone are a thin subset of the Farey fractions of ℚ(√5): about B³ of them up to level B, against about B⁴ for all coprime pairs of ℤ[φ] in a box.
- Known results searched (free sources, abstracts read): visible points of the ring of integers O of a number field have density 1/ζ_K(m) in O^m (Sittinger, as cited in Kumar and Takeda, arXiv:2603.16332; Takeda, arXiv:1612.00087); visible points of cut-and-project sets over real quadratic fields (Hammarhjelm, arXiv:1803.06481, for ℚ(√2), density 2(√2−1)/ζ_K(2); Shamir, arXiv:2611.08257, for all real quadratic fields); Farey fractions and their gaps in imaginary quadratic fields (Sayous, arXiv:2407.04380; Parkkonen and Paulin). All of these count points of the full lattice O^m or of a cut-and-project set by bounded height. None gives the merge count: here the points lie in rank-3 sublattices of ℤ[φ]², and membership in a shell is by divisibility of the level, not by a bound. No result on Farey fractions of ℚ(√5) restricted to such sublattices was found.
- What the view gives for the merges. Golden merges: the divisor-pair formula above, so X_lin(n) fluctuates with the divisors of n, n+1, n+2, 2n+1, 2n+3. Other merges: a pair (t, t′) of two cones merges when z_j(t) and z_i(t′) are proportional over ℚ(√5); this is two bilinear equations with rational coefficients in the two triples, so the merges of a cone pair are the rational points of a surface in P² × P² (a surface of degree 6 when it is smooth), with the same divisibility conditions on the two levels. Counting them is a rational-points problem on these surfaces; this was not carried out, and it is the exact obstacle for a closed form of X_quad.

### DICTO's full-solid view

DICTO: "our heptahedra are space-fillers, as are the structures that expand outwards, so perhaps the points that need calculating in the shells is when they are proportionately full space, and shell counts are those one to another". Shells 0..n together fill the solid scaled by 2(n+1)/3 (#126 Theorem 7(c)). Acum(n) = distinct angles over all pieces of shells 0..n.

Verdict: partly. The full solid is a true Farey-type set, with a bound in place of the divisor conditions; this holds exactly at all 81 shells. The merges do not disappear there, and no closed form for Acum(n) was found for the dodecahedron.

- The full solid by a bound (checked at shells 0..80, dodecahedron, all 60 cones). The directions of shells 0..n together are exactly the primitive triples with level ≤ n+1; or level n+2 with all entries positive; or one odd entry, a positive even entry and level ≤ 2n+3. No divisibility remains.
- (c) The exact relation. a(n) = [Acum(n) − Acum(n−1)] + reused(n), where reused(n) is the number of angles of shell n already present in shells 0..n−1. It holds at every shell (dodecahedron, icosahedron, cube). The gnomon Acum(n) − Acum(n−1) is the number of new angle classes among three sets of triples: level n+1 with an entry 0 and not of the one-odd kind; level n+2 with all entries positive and not of the one-odd kind; level 2n+3 of the one-odd kind. At shell 80 the reused share of a(n) is 60.6 % (dodecahedron), 64.5 % (icosahedron), 97.5 % (cube).
- Controls. Cube: Acum(n) = a(n) at 81 of 81 shells and reused(n) = a(n−1) at 80 of 80; every shell contains all angles of the shells inside it, so the full-solid count is the known whole-shell formula. Icosahedron: Acum(n) = a(n) only for n ≤ 2 (Acum = 50, 160, 380, 720, 1280, 2020, 2920, 4200, 5880, 7540). Dodecahedron: only for n ≤ 2.
- (a) Closed form. Not found. The rank test (cubic quasi-polynomials of period 6 with sums of φ(m), m·φ(m) and J_2(m); rank 56 on 79 shells) is negative for Acum, the gnomon and the reused count of all three solids, but it gives no verdict: it also fails to contain the cube's known whole-shell count, so the basis is not adequate. What is settled is the form: Acum(n) = (number of bounded-level primitive triples of the fan, a sum of totient-type terms) − (merges of the full solid).
- (b) Merges in the full solid. For the rays of the 48 cones outside the axis cones and mirror planes, Xc(n) = rays present in shells 0..n − their angle classes. Xc does not vanish: it grows from 36 (n = 1) to 332,076 (n = 80), which is 2.3 % of Acum(80) = 14,399,424, against 0.18 % for X(80)/a(80). Its steps Xc(n) − Xc(n−1) alternate strongly with the parity of n (for example 7428, 11436, 9228, 12528, 9108, 15084 at n = 75..80) and are not in the test basis. For the golden part the divisor conditions become bounds, so its full-solid count is a count of primitive points of the five regions A to E up to a level bound; this follows from the maps and the bound above, and its closed form was not derived.

Values, dodecahedron, n = 0..80:

- Acum(n): 162, 648, 1596, 3048, 5508, 8748, 12828, 18468, 26016, 33552, 44628, 56280, 70392, 86616, 107028, 125988, 150564, 176976, 206472, 238668, 278412, 312492, 359292, 404520, 455532, 509328, 572100, 628344, 702108, 773556, 850644, 928284, 1025496, 1107660, 1215144, 1317516, 1425204, 1535724, 1670424, 1783884, 1930620, 2063928, 2213580, 2364588, 2540892, 2690592, 2876892, 3057168, 3249000, 3443448, 3674268, 3854916, 4099740, 4327116, 4570920, 4814448, 5093016, 5328684, 5624244, 5902872, 6203316, 6490380, 6842112, 7129008, 7496292, 7828548, 8179308, 8537316, 8954664, 9297588, 9731160, 10119516, 10542456, 10965000, 11462748, 11865264, 12362928, 12835776, 13335360, 13819164, 14399424
- gnomon Acum(n) − Acum(n−1) (first term Acum(0)): 162, 486, 948, 1452, 2460, 3240, 4080, 5640, 7548, 7536, 11076, 11652, 14112, 16224, 20412, 18960, 24576, 26412, 29496, 32196, 39744, 34080, 46800, 45228, 51012, 53796, 62772, 56244, 73764, 71448, 77088, 77640, 97212, 82164, 107484, 102372, 107688, 110520, 134700, 113460, 146736, 133308, 149652, 151008, 176304, 149700, 186300, 180276, 191832, 194448, 230820, 180648, 244824, 227376, 243804, 243528, 278568, 235668, 295560, 278628, 300444, 287064, 351732, 286896, 367284, 332256, 350760, 358008, 417348, 342924, 433572, 388356, 422940, 422544, 497748, 402516, 497664, 472848, 499584, 483804, 580260
- reused(n): 0, 162, 648, 1392, 2328, 3936, 5544, 7296, 9144, 13116, 14208, 18804, 21468, 25668, 27816, 35904, 37392, 43704, 48552, 54708, 56352, 71424, 68796, 80964, 85632, 94884, 97524, 116076, 111636, 127572, 134640, 148464, 143700, 173940, 163956, 185448, 195900, 210180, 203184, 242064, 226944, 259608, 261600, 280728, 274920, 322008, 306120, 334068, 343224, 363636, 350592, 423288, 382572, 425424, 432276, 458340, 448512, 517368, 483420, 527400, 532332, 574308, 537612, 630984, 579912, 644928, 654876, 679440, 651192, 756876, 696840, 775212, 772116, 807288, 766116, 894924, 833424, 894660, 902376, 954120, 893856
- Xc(n): 0, 36, 72, 156, 240, 384, 576, 780, 1044, 1344, 1692, 2004, 2448, 2820, 3564, 4068, 4836, 5460, 6360, 7116, 8316, 9084, 10488, 11544, 12996, 14280, 16104, 17400, 19260, 20820, 23016, 24660, 27420, 29124, 31956, 34212, 37212, 39468, 43236, 45672, 49320, 52032, 56136, 59160, 63960, 66996, 71616, 75504, 80544, 84564, 90876, 94392, 100464, 105012, 111384, 116244, 123636, 128196, 135228, 140844, 148680, 154092, 163488, 168792, 177444, 184008, 193380, 200316, 211236, 217728, 227748, 235368, 246348, 254232, 267264, 274692, 286128, 295356, 307884, 316992, 332076

```
basis: cubic quasi-polynomial of period 6 (24) with further totient sums (15 more); sums of phi(m), m phi(m), J_2(m) to n, n+1, n+2 (9) and over odd m to 2n+1, 2n+3 (6); n times the phi sums (5)
== dodecahedron: shells 0..12
  a: [162, 648, 1596, 2844, 4788, 7176, 9624, 12936, 16692, 20652, 25284, 30456, 35580]
  Acum: [162, 648, 1596, 3048, 5508, 8748, 12828, 18468, 26016, 33552, 44628, 56280, 70392]
  new: [162, 486, 948, 1452, 2460, 3240, 4080, 5640, 7548, 7536, 11076, 11652, 14112]
  reused: [0, 162, 648, 1392, 2328, 3936, 5544, 7296, 9144, 13116, 14208, 18804, 21468]
  a(n) = new(n) + reused(n) and Acum(n) - Acum(n-1) = new(n) at every shell: True
  reused/a at the last shell: 0.6034
  Acum(n) = a(n) at 3 of 13 shells; reused(n) = a(n-1) at 2 of 12
== cube: shells 0..80
  a: [36, 96, 192, 300, 456, 636, 828, 1080, 1356, 1620, 1944, 2316, 2700, 3096]
  Acum: [36, 96, 192, 300, 456, 636, 828, 1080, 1356, 1620, 1944, 2316, 2700, 3096]
  new: [36, 60, 96, 108, 156, 180, 192, 252, 276, 264, 324, 372, 384, 396]
  reused: [0, 36, 96, 192, 300, 456, 636, 828, 1080, 1356, 1620, 1944, 2316, 2700]
  a(n) = new(n) + reused(n) and Acum(n) - Acum(n-1) = new(n) at every shell: True
  reused/a at the last shell: 0.9753
  Acum(n) = a(n) at 81 of 81 shells; reused(n) = a(n-1) at 80 of 80
  closed-form test (79 shells, rank 56): a in the span of the basis: False
  closed-form test (79 shells, rank 56): Acum in the span of the basis: False
  closed-form test (79 shells, rank 56): new in the span of the basis: False
  closed-form test (79 shells, rank 56): reused in the span of the basis: False
== icosahedron: shells 0..80
  a: [50, 160, 380, 680, 1140, 1700, 2280, 3100, 3980, 4900, 6020, 7220, 8440, 9940]
  Acum: [50, 160, 380, 720, 1280, 2020, 2920, 4200, 5880, 7540, 9980, 12540, 15620, 19180]
  new: [50, 110, 220, 340, 560, 740, 900, 1280, 1680, 1660, 2440, 2560, 3080, 3560]
  reused: [0, 50, 160, 340, 580, 960, 1380, 1820, 2300, 3240, 3580, 4660, 5360, 6380]
  a(n) = new(n) + reused(n) and Acum(n) - Acum(n-1) = new(n) at every shell: True
  reused/a at the last shell: 0.6454
  Acum(n) = a(n) at 3 of 81 shells; reused(n) = a(n-1) at 2 of 80
  closed-form test (79 shells, rank 56): a in the span of the basis: True
  closed-form test (79 shells, rank 56): Acum in the span of the basis: False
  closed-form test (79 shells, rank 56): new in the span of the basis: False
  closed-form test (79 shells, rank 56): reused in the span of the basis: False
== dodecahedron (table, 0..80): shells 0..80
  a: [162, 648, 1596, 2844, 4788, 7176, 9624, 12936, 16692, 20652, 25284, 30456, 35580, 41892]
  Acum: [162, 648, 1596, 3048, 5508, 8748, 12828, 18468, 26016, 33552, 44628, 56280, 70392, 86616]
  new: [162, 486, 948, 1452, 2460, 3240, 4080, 5640, 7548, 7536, 11076, 11652, 14112, 16224]
  reused: [0, 162, 648, 1392, 2328, 3936, 5544, 7296, 9144, 13116, 14208, 18804, 21468, 25668]
  Xc: [0, 36, 72, 156, 240, 384, 576, 780, 1044, 1344, 1692, 2004, 2448, 2820]
  Xshell: [0, 36, 72, 120, 180, 168, 336, 432, 360, 408, 516, 408, 564, 492]
  rays_cum: [132, 594, 1506, 2958, 5394, 8622, 12798, 18402, 26034, 33678, 44850, 56562, 70950, 87138]
  a(n) = new(n) + reused(n) and Acum(n) - Acum(n-1) = new(n) at every shell: True
  reused/a at the last shell: 0.6064
  Acum(n) = a(n) at 3 of 81 shells; reused(n) = a(n-1) at 2 of 80
  closed-form test (79 shells, rank 56): a in the span of the basis: False
  closed-form test (79 shells, rank 56): Acum in the span of the basis: False
  closed-form test (79 shells, rank 56): new in the span of the basis: False
  closed-form test (79 shells, rank 56): reused in the span of the basis: False
  closed-form test (79 shells, rank 56): Xc in the span of the basis: False
  closed-form test (79 shells, rank 56): rays_cum in the span of the basis: False
a(n) = study whole term, and the full solid = all primitive triples of bounded level (level <= n+1; level n+2 with all entries positive; one odd entry with a positive even entry and level <= 2n+3), at every shell: True
FINAL ok
```

### Not settled in round 3

- X_quad(n): values recorded above; no formula. Obstacle: rational points of the surfaces described under the refinement view.
- Steps 3 and 5 of the proof hold to shell 80; a proof for all n needs the finite cone-intersection computation named there.
- A(n) and B(n) are sums of segment counts; they were not reduced to totient-type terms.

### Programs of round 3

r3direct.py (direct count):

```python
# Round 3: direct exact count of the golden merges of whole shell n (dodecahedron). Own geometry dgeo.py, integers only.
# Rays counted: rays of the 48 cones that do not hold the axis corner, not lying in an axis cone, not in a mirror plane.
# Link: two such rays (different 3D rays) whose projections satisfy z(r1) = c * phi^(+-1) * z(r2), c a positive rational.
# "sharing" link: some cone holding r1 and some cone holding r2 have projected lattices V_i = +-phi^(+-1) V_j.
# Output per shell: rays, links, merges = rays - components (all links; sharing links only), and the class sizes.
import sys, json, collections, math
from dgeo import *
N0, NMAX, OUT = int(sys.argv[1]), int(sys.argv[2]), sys.argv[3]
def flat(z): return (z[0][0], z[0][1], z[1][0], z[1][1])
def zmul(z, u): return (mul(z[0], u), mul(z[1], u))
def cross4(a, b, c):
    M = [a, b, c]; out = []
    for k in range(4):
        cols = [j for j in range(4) if j != k]
        d = sum(M[0][cols[p[0]]] * M[1][cols[p[1]]] * M[2][cols[p[2]]] * s_ for p, s_ in (((0, 1, 2), 1), ((1, 2, 0), 1), ((2, 0, 1), 1), ((0, 2, 1), -1), ((1, 0, 2), -1), ((2, 1, 0), -1)))
        out.append((-1) ** k * d)
    return out
MID = [ci for ci in range(60) if not AXIS[ci]]
NV = {ci: cross4(*(flat(g) for g in ZC[ci])) for ci in MID}
PHIPAIR = set()
for i in MID:
    for j in MID:
        if i != j and any(all(sum(a * b for a, b in zip(NV[i], flat(zmul(g, u)))) == 0 for g in ZC[j]) for u in (PHI, IPHI)): PHIPAIR.add((i, j))
assert len(PHIPAIR) == 96 and all((j, i) in PHIPAIR for i, j in PHIPAIR)      # 48 unordered pairs
AXGEN = [set(CONES[ci]) for ci in range(60) if AXIS[ci]]
def axface(ci, t): G = {CONES[ci][k] for k in range(3) if t[k]}; return any(G <= S for S in AXGEN)
AXF = {(ci, m): axface(ci, (m & 1, m & 2, m & 4)) for ci in MID for m in range(1, 8)}
MIRROR = set()
for B in (B1, B2, B3):
    x, y = zproj(B); MIRROR.add(dkey(x, y)); MIRROR.add(dkey((-x[0], -x[1]), (-y[0], -y[1])))
assert len(MIRROR) == 6
FZ = [tuple(flat(g) for g in ZC[ci]) for ci in range(60)]
def zflat(ci, t):
    g1, g2, g3 = FZ[ci]; a, b, c = t
    return (a * g1[0] + b * g2[0] + c * g3[0], a * g1[1] + b * g2[1] + c * g3[1], a * g1[2] + b * g2[2] + c * g3[2], a * g1[3] + b * g2[3] + c * g3[3])
def golden(z1, z2):
    # z1 = c phi^(+-1) z2 with c rational (same class assumed): returns +1 if z1 = c phi z2, -1 if z1 = c z2 / phi, else 0
    u1, u2 = ((z1[0], z1[1]), (z2[0], z2[1])) if (z2[0], z2[1]) != (0, 0) else ((z1[2], z1[3]), (z2[2], z2[3]))
    t = mul(u1, conj(u2))
    if mul(t, IPHI)[1] == 0: return 1
    if mul(t, PHI)[1] == 0: return -1
    return 0
rows = []
for n in range(N0, NMAX + 1):
    PR = {prim(t) for t in triples(n) if any(t)}
    cls = collections.defaultdict(dict)
    for ci in MID:
        for t in PR:
            m = (1 if t[0] else 0) | (2 if t[1] else 0) | (4 if t[2] else 0)
            if AXF[(ci, m)]: continue
            z = zflat(ci, t); k = dkey((z[0], z[1]), (z[2], z[3]))
            if k in MIRROR: continue
            rid = (ci, t) if m == 7 else ray3(ci, t)
            e = cls[k].get(rid)
            if e is None: cls[k][rid] = [z, [ci]]
            else: e[1].append(ci)
    nrays = sum(len(v) for v in cls.values()); L = Ls = X = Xs = 0; sizes = collections.Counter(); cyc = 0
    for k, Rr in cls.items():
        if len(Rr) < 2: continue
        ids = list(Rr); par = list(range(len(ids))); pars = list(range(len(ids)))
        def find(p, x):
            while p[x] != x: p[x] = p[p[x]]; x = p[x]
            return x
        for a_ in range(len(ids)):
            for b_ in range(a_ + 1, len(ids)):
                za, oa = Rr[ids[a_]]; zb, ob = Rr[ids[b_]]
                if golden(za, zb) == 0: continue
                L += 1; ra, rb = find(par, a_), find(par, b_)
                if ra != rb: par[ra] = rb; X += 1
                else: cyc += 1
                if any((c1, c2) in PHIPAIR for c1 in oa for c2 in ob):
                    Ls += 1; ra, rb = find(pars, a_), find(pars, b_)
                    if ra != rb: pars[ra] = rb; Xs += 1
        comp = collections.Counter(find(par, x) for x in range(len(ids)))
        for v in comp.values():
            if v > 1: sizes[v] += 1
    rows.append(dict(n=n, rays=nrays, links=L, merges=X, cycles=cyc, links_sharing=Ls, merges_sharing=Xs, component_sizes={str(k): v for k, v in sizes.items()}))
    print(f"PROGRESS {((n + 1) ** 3 - N0 ** 3) / ((NMAX + 1) ** 3 - N0 ** 3):.3f} n {n} rays {nrays} golden links {L} merges {X} cycles {cyc} sharing links {Ls} merges {Xs} sizes {dict(sizes)}", flush=True)
    json.dump(rows, open(OUT, 'w'))
print('FINAL ok' if all(r['links'] - r['cycles'] == r['merges'] for r in rows) else 'FINAL FAIL')
```

r3fam.py (table of links for all cone pairs, divisor-pair evaluation):

```python
# Round 3: the golden (phi^+-1) merges of the dodecahedron whole shells as a divisor-pair formula. Exact integers only.
# For every ordered pair (j, i) of the 48 cones that do not hold the axis corner: the triples t of cone j with phi z_j(t) in V_i
# form a rational subspace U (all of Q^3 for the 96 ordered golden pairs, a plane w.t = 0 otherwise), and on U the partner is
# t' = M t, M a rational 3x3 matrix, with z_i(M t) = phi z_j(t). A link = primitive t >= 0 in U with M t >= 0, both rays outside
# the axis cones and the mirror planes. Each link is listed once (ordered pairs give the orientation; faces shared by several
# cones are taken once). c(d, k; d', k') = number of links with level sums d, d' and kinds k, k' (kind = all entries positive or
# not, one odd entry with a positive even entry or not). Then  links(n) = sum over d, d' admitted at n of c(d, k; d', k').
# Usage: r3fam.py NMAX direct.json terms.json > out
import sys, json, math, collections
import numpy as np
from fractions import Fraction as Fr
from dgeo import *
NMAX = int(sys.argv[1]); DIR = json.load(open(sys.argv[2])); a_ref = json.load(open(sys.argv[3]))['dodecahedron']['whole_R1']
S1, S2 = NMAX + 2, 2 * NMAX + 3
def flat(z): return (z[0][0], z[0][1], z[1][0], z[1][1])
def zmul(z, u): return (mul(z[0], u), mul(z[1], u))
def cross4(a, b, c):
    M = [a, b, c]; out = []
    for k in range(4):
        cols = [j for j in range(4) if j != k]
        d = sum(M[0][cols[p[0]]] * M[1][cols[p[1]]] * M[2][cols[p[2]]] * s_ for p, s_ in (((0, 1, 2), 1), ((1, 2, 0), 1), ((2, 0, 1), 1), ((0, 2, 1), -1), ((1, 0, 2), -1), ((2, 1, 0), -1)))
        out.append((-1) ** k * d)
    return out
def vcross(X, Y): return (sub(mul(X[1], Y[2]), mul(X[2], Y[1])), sub(mul(X[2], Y[0]), mul(X[0], Y[2])), sub(mul(X[0], Y[1]), mul(X[1], Y[0])))
MID = [ci for ci in range(60) if not AXIS[ci]]
NV = {ci: cross4(*(flat(g) for g in ZC[ci])) for ci in MID}
ZF = {ci: [flat(g) for g in ZC[ci]] for ci in MID}; ZPF = {ci: [flat(zmul(g, PHI)) for g in ZC[ci]] for ci in MID}
PHIPAIR = {(i, j) for i in MID for j in MID if i != j and any(all(sum(a * b for a, b in zip(NV[i], flat(zmul(g, u)))) == 0 for g in ZC[j]) for u in (PHI, IPHI))}
assert len(PHIPAIR) == 96
AXGEN = [set(CONES[ci]) for ci in range(60) if AXIS[ci]]
def gens(ci, m): return frozenset(CONES[ci][k] for k in range(3) if m >> k & 1)
AXF = {ci: np.array([False] + [any(gens(ci, m) <= S for S in AXGEN) for m in range(1, 8)]) for ci in MID}
OWN = collections.defaultdict(list)
for ci in MID:
    for m in range(1, 8): OWN[gens(ci, m)].append(ci)
MIRN = [vcross(A, B) for B in (B1, B2, B3)]
MF = {ci: [[vdot(G, nk) for G in CONES[ci]] for nk in MIRN] for ci in MID}     # per mirror plane: three Z[phi] coefficients
def in_mirror(ci, ta, tb, tc):
    out = np.zeros(ta.shape, dtype=bool)
    for co in MF[ci]:
        f0 = ta * co[0][0] + tb * co[1][0] + tc * co[2][0]; f1 = ta * co[0][1] + tb * co[1][1] + tc * co[2][1]; out |= (f0 == 0) & (f1 == 0)
    return out
# ---------- primitive triples that can be present at some shell <= NMAX ----------
g = np.arange(S2 + 1, dtype=np.int64); A_, B_ = np.meshgrid(g, g, indexing='ij'); A_ = A_.ravel(); B_ = B_.ravel(); keep = A_ + B_ <= S2; A_, B_ = A_[keep], B_[keep]
def kinds(a, b, c):
    nodd = (a % 2) + (b % 2) + (c % 2); ev = np.where(a % 2 == 0, a, 0) + np.where(b % 2 == 0, b, 0) + np.where(c % 2 == 0, c, 0)
    return (nodd == 1) & (ev > 0), (a > 0) & (b > 0) & (c > 0)
tri = []
for c in range(S2 + 1):
    m = A_ + B_ + c <= S2; a, b = A_[m], B_[m]; cc = np.full(a.shape, c, dtype=np.int64); s = a + b + cc
    one, pos = kinds(a, b, cc); ok = (s > 0) & (np.gcd(np.gcd(a, b), cc) == 1) & ((s <= S1) | one)
    tri.append(np.stack([a[ok], b[ok], cc[ok]], 1))
tri = np.concatenate(tri); ta, tb, tc = tri[:, 0], tri[:, 1], tri[:, 2]; ts = ta + tb + tc; tone, tpos = kinds(ta, tb, tc)
tsup = (ta > 0) * 1 + (tb > 0) * 2 + (tc > 0) * 4; tkind = tpos * 2 + tone * 1
EXC = {ci: in_mirror(ci, ta, tb, tc) | AXF[ci][tsup] for ci in MID}
print('primitive triples per cone:', len(tri), flush=True)
def leftinv(ci):
    Z = [[Fr(v) for v in r] for r in ZF[ci]]                     # 3 x 4
    Gm = [[sum(Z[a][k] * Z[b][k] for k in range(4)) for b in range(3)] for a in range(3)]
    # inverse of the 3x3 Gram matrix
    M = [Gm[r] + [Fr(int(r == c)) for c in range(3)] for r in range(3)]
    for c in range(3):
        p = next(r for r in range(c, 3) if M[r][c] != 0); M[c], M[p] = M[p], M[c]; pv = M[c][c]; M[c] = [v / pv for v in M[c]]
        for r in range(3):
            if r != c and M[r][c] != 0: f = M[r][c]; M[r] = [u - f * v for u, v in zip(M[r], M[c])]
    Gi = [r[3:] for r in M]
    return [[sum(Gi[a][b] * Z[b][k] for b in range(3)) for k in range(4)] for a in range(3)]   # 3 x 4: coordinates of a vector of V_i
LINV = {ci: leftinv(ci) for ci in MID}
FAM = {}; done = set(); nlinks = 0
for jn, j in enumerate(MID):
    for i in MID:
        if i == j: continue
        w = [sum(a * b for a, b in zip(NV[i], ZPF[j][k])) for k in range(3)]
        Mq = [[sum(LINV[i][r][k] * ZPF[j][c][k] for k in range(4)) for c in range(3)] for r in range(3)]
        D = 1
        for r in Mq:
            for v in r: D = D * v.denominator // math.gcd(D, v.denominator)
        Mi = [[int(v * D) for v in r] for r in Mq]
        m = (ta * w[0] + tb * w[1] + tc * w[2] == 0) & ~EXC[j]
        if not m.any(): continue
        a, b, c = ta[m], tb[m], tc[m]
        p = [Mi[r][0] * a + Mi[r][1] * b + Mi[r][2] * c for r in range(3)]
        # exactness: sum_r p_r z(G^i_r) = D phi z_j(t)
        for k in range(4):
            assert np.array_equal(p[0] * ZF[i][0][k] + p[1] * ZF[i][1][k] + p[2] * ZF[i][2][k], D * (a * ZPF[j][0][k] + b * ZPF[j][1][k] + c * ZPF[j][2][k]))
        okp = (p[0] >= 0) & (p[1] >= 0) & (p[2] >= 0) & ((p[0] + p[1] + p[2]) > 0)
        if not okp.any(): continue
        a, b, c = a[okp], b[okp], c[okp]; p = [x[okp] for x in p]; gg = np.gcd(np.gcd(p[0], p[1]), p[2]); p = [x // gg for x in p]
        s2 = p[0] + p[1] + p[2]; one2, pos2 = kinds(*p); sup2 = (p[0] > 0) * 1 + (p[1] > 0) * 2 + (p[2] > 0) * 4
        ok2 = ((s2 <= S1) | (one2 & (s2 <= S2))) & ~in_mirror(i, *p) & ~AXF[i][sup2]
        if not ok2.any(): continue
        sel = np.nonzero(m)[0][okp][ok2]
        s_, k_, sp = ts[sel], tkind[sel], tsup[sel]; s2, k2, sp2 = s2[ok2], (pos2 * 2 + one2 * 1)[ok2], sup2[ok2]; gq = gg[ok2]
        for fa in np.unique(sp):
            for fb in np.unique(sp2[sp == fa]):
                fkey_ = (gens(j, int(fa)), gens(i, int(fb)))
                if fkey_ in done: continue
                done.add(fkey_); q = (sp == fa) & (sp2 == fb)
                share = any((c1, c2) in PHIPAIR for c1 in OWN[fkey_[0]] for c2 in OWN[fkey_[1]])
                wp = tuple(w) if any(w) else (0, 0, 0)
                gw = math.gcd(math.gcd(abs(wp[0]), abs(wp[1])), abs(wp[2])) or 1; wp = tuple(v // gw for v in wp)
                if any(wp) and next(v for v in wp if v) < 0: wp = tuple(-v for v in wp)
                key = (TYPE[j], TYPE[i], int(fa), int(fb), share, wp, tuple(tuple(r) for r in Mi), D)
                tab = collections.Counter(zip(s_[q].tolist(), k_[q].tolist(), s2[q].tolist(), k2[q].tolist()))
                e = FAM.setdefault(key, dict(mult=0, tab=collections.Counter(), same=True, first=None, gs=set()))
                if e['first'] is None: e['first'] = tab
                elif e['first'] != tab: e['same'] = False
                e['mult'] += 1; e['tab'] += tab; e['gs'] |= set(np.unique(gq[q]).tolist()); nlinks += int(q.sum())
    print(f"PROGRESS {(jn + 1) / 48:.3f} cone {j} families {len(FAM)} links in the table {nlinks}", flush=True)
def adm(n):   # admitted (level, kind) at shell n: the presence rule
    out = set()
    def divs(N): return [d for d in range(1, N + 1) if N % d == 0]
    for d in divs(n + 1): out |= {(d, k) for k in range(4)}
    for d in divs(2 * n + 3): out |= {(d, 1), (d, 3)}
    if n >= 1:
        for d in divs(n): out |= {(d, k) for k in range(4)}
        for d in divs(n + 2): out |= {(d, 2), (d, 3)}
        for d in divs(2 * n + 1): out |= {(d, 1), (d, 3)}
    return out
ADM = [adm(n) for n in range(NMAX + 1)]
def count(tab, n): Aset = ADM[n]; return sum(v for (s, k, s2, k2), v in tab.items() if (s, k) in Aset and (s2, k2) in Aset)
seq = {key: [count(e['tab'], n) for n in range(NMAX + 1)] for key, e in FAM.items()}; seq1 = {key: [count(e['first'], n) for n in range(NMAX + 1)] for key, e in FAM.items()}
Lall = [sum(seq[k][n] for k in FAM) for n in range(NMAX + 1)]; Lsh = [sum(seq[k][n] for k in FAM if k[4]) for n in range(NMAX + 1)]
dl = {r['n']: r for r in DIR}
ok1 = all(Lall[n] == dl[n]['links'] for n in range(NMAX + 1)); ok2 = all(Lsh[n] == dl[n]['links_sharing'] for n in range(NMAX + 1))
ok3 = all(dl[n]['links'] == dl[n]['merges'] and dl[n]['cycles'] == 0 and dl[n]['links_sharing'] == dl[n]['merges_sharing'] for n in range(NMAX + 1))
print('formula links (all golden) = direct count, shells 0..%d:' % NMAX, ok1, [n for n in range(NMAX + 1) if Lall[n] != dl[n]['links']][:8])
print('formula links (golden cone pairs) = direct count, shells 0..%d:' % NMAX, ok2, [n for n in range(NMAX + 1) if Lsh[n] != dl[n]['links_sharing']][:8])
print('direct: link graph is a forest (links = merges, no cycle) at every shell, both versions:', ok3, '; component sizes seen:', sorted({k for n in dl for k in dl[n]['component_sizes']}))
print('families (cone-pair maps with face supports):', len(FAM), '; every face pair of a family has the same table:', all(e['same'] for e in FAM.values()))
# merge families with the same per-shell sequence, kinds of faces and sharing flag
dim = lambda m: bin(m).count('1')
grp = collections.defaultdict(list)
for key, e in FAM.items(): grp[(key[4], dim(key[2]), dim(key[3]), any(key[5]), tuple(seq1[key]))].append(key)
print('orbit types (same sharing flag, face dimensions, plane or whole cone, and the same counts at all shells):', len(grp))
OUTF = []
for gi, (gk, keys) in enumerate(sorted(grp.items(), key=lambda kv: (not kv[0][0], -kv[0][1], -kv[0][2], kv[1][0][:4]))):
    share, da, db, plane, sq = gk; k0 = sorted(keys)[0]; mult = sum(FAM[k]['mult'] for k in keys); tot = [mult // len(keys) * 0 + sum(seq[k][n] for k in keys) for n in range(NMAX + 1)]
    tps = sorted({(k[0], k[1]) for k in keys})
    print(f"type {gi + 1}: golden cone pair {share}; faces of dimension {da} -> {db}; {'plane w.t = 0, w = ' + str(k0[5]) if plane else 'whole cone'}; cone types (j, i) {tps}; face pairs {mult}; links per face pair n = 1..16: {list(sq[1:17])}")
    print(f"     example: types {k0[0]} -> {k0[1]}, supports {k0[2]:03b} -> {k0[3]:03b} (bits: C, P, Q), t' = M t / {k0[7]} / g, M = {k0[6]}, contents g seen {sorted(FAM[k0]['gs'])}; total links of the type n = 1..12: {tot[1:13]}")
    OUTF.append(dict(type=gi + 1, sharing=share, dims=[da, db], plane=plane, w=list(k0[5]), cone_types=tps, face_pairs=mult, M=[list(r) for r in k0[6]], den=k0[7], per_face_pair=list(sq), total=tot))
# ---------- remainder ----------
phi_ = list(range(400))
for p in range(2, 400):
    if phi_[p] == p:
        for k in range(p, 400, p): phi_[k] -= phi_[k] // p
def Psi(n): return sum(phi_[m] for m in range(2, n + 2)) + sum(phi_[m] for m in range(n + 2, 2 * n + 4) if m % 2)
def F(n): return 162 if n == 0 else 12 * Psi(n) + 216 * n * n + 258 * n + 129 + 3 * (-1) ** n - 120 * (n % 3 == 0)
X = [F(n) - a_ref[n] for n in range(NMAX + 1)]
Xq = [X[n] - Lsh[n] for n in range(NMAX + 1)]; Xr = [X[n] - Lall[n] for n in range(NMAX + 1)]
print('X_lin(n) (golden cone pairs), n = 0..%d:' % NMAX, Lsh)
print('X_phi(n) (all golden links), n = 0..%d:' % NMAX, Lall)
print('X_quad(n) = X(n) - X_lin(n):', Xq)
print('X(n) - X_phi(n):', Xr)
print('X_quad >= 0:', all(v >= 0 for v in Xq), '; X - X_phi >= 0:', all(v >= 0 for v in Xr), '; multiples of 12: X_lin', all(v % 12 == 0 for v in Lsh), 'X_phi', all(v % 12 == 0 for v in Lall), 'X_quad', all(v % 12 == 0 for v in Xq), 'X - X_phi', all(v % 12 == 0 for v in Xr))
sh = lambda L: (sum(L[1:]), float(Fr(sum(L[1:]), sum(X[1:]))))
print('share of X summed over shells 1..%d: X_lin %s, X_phi %s, X_quad %s' % (NMAX, sh(Lsh), sh(Lall), sh(Xq)))
print('X_lin/n range:', min((Fr(Lsh[n], n), n) for n in range(1, NMAX + 1)), max((Fr(Lsh[n], n), n) for n in range(1, NMAX + 1)), '; X_quad/n range:', min((Fr(Xq[n], n), n) for n in range(1, NMAX + 1)), max((Fr(Xq[n], n), n) for n in range(1, NMAX + 1)))
# control: the formula with the level n+2 left out of the presence rule must fail
def adm_bad(n): return {x for x in adm(n) if not ((n + 2) % x[0] == 0 and n % x[0] and (n + 1) % x[0] and (2 * n + 1) % x[0] and (2 * n + 3) % x[0])}
badc = 0
for n in range(1, min(NMAX, 20) + 1):
    Aset = adm_bad(n); badc += sum(v for key, e in FAM.items() for (s, k, s2, k2), v in e['tab'].items() if (s, k) in Aset and (s2, k2) in Aset) != dl[n]['links']
print('control (presence rule without the level n+2): mismatches in shells 1..%d:' % min(NMAX, 20), badc)
json.dump(dict(types=OUTF, X_lin=Lsh, X_phi=Lall, X_quad=Xq, X=X), open('r3fam.json', 'w'))
print('FINAL ok' if ok1 and ok2 and ok3 and badc > 0 else 'FINAL FAIL')
```

r3closed.py (the five integer maps):

```python
# Round 3: the six orbit types of golden merges between golden cone pairs, as explicit divisor-pair counts, with no geometry:
# only the integer maps t -> t' and the presence rule. Compared with the per-face-pair counts of r3fam.py (which come from the
# exact geometry) for shells 1..NMAX.   Usage: r3closed.py NMAX r3fam.json
import sys, json, math
NMAX = int(sys.argv[1]); J = json.load(open(sys.argv[2])); per = {t['type']: t['per_face_pair'] for t in J['types']}
def kind(t):
    odd = [x for x in t if x % 2]; ev = [x for x in t if x % 2 == 0]
    return (all(x > 0 for x in t), len(odd) == 1 and sum(ev) > 0)
def divs(N): return [d for d in range(1, N + 1) if N % d == 0]
def present(t, n):                      # the presence rule (round 2) for a primitive triple at shell n >= 1
    s = sum(t); pos, one = kind(t)
    return n % s == 0 or (n + 1) % s == 0 or (pos and (n + 2) % s == 0) or (one and ((2 * n + 1) % s == 0 or (2 * n + 3) % s == 0))
def levels(n): return sorted(set(divs(n) + divs(n + 1) + divs(n + 2) + divs(2 * n + 1) + divs(2 * n + 3)))
def red(v): g = math.gcd(math.gcd(v[0], v[1]), v[2]); return tuple(x // g for x in v)
# name: (source triples of level d, map)
def src3(d): return [(a, b, d - a - b) for a in range(1, d) for b in range(1, d - a)]
TYPES = {
 'A  interior -> interior, t\' = (3a+10c, 3b-3c, 3b-2c)/g, b > c': (1, src3, lambda a, b, c: (3 * a + 10 * c, 3 * b - 3 * c, 3 * b - 2 * c)),
 'B  interior -> interior, t\' = (4a+10c, a+3b-2c, 3b-3c)/g, b > c': (2, src3, lambda a, b, c: (4 * a + 10 * c, a + 3 * b - 2 * c, 3 * b - 3 * c)),
 'C  wall (p, q) -> interior, t\' = (p, q, q)': (3, lambda d: [(p, 0, d - p) for p in range(1, d)], lambda a, b, c: (a, c, c)),
 'D  wall (b, c) -> interior, t\' = (10c, 3b-3c, 3b-2c)/g, b > c': (5, lambda d: [(0, b, d - b) for b in range(1, d)], lambda a, b, c: (10 * c, 3 * b - 3 * c, 3 * b - 2 * c)),
 'E  wall (a, c) -> interior, t\' = (4a, a+3c, 3c)/g': (6, lambda d: [(a, 0, d - a) for a in range(1, d)], lambda a, b, c: (4 * a, a + 3 * c, 3 * c)),
}
ok = True; SEQ = {}
for name, (ty, src, f) in TYPES.items():
    seq = [0]; gs = set()
    for n in range(1, NMAX + 1):
        cnt = 0
        for d in levels(n):
            for t in src(d):
                if math.gcd(math.gcd(t[0], t[1]), t[2]) != 1 or not present(t, n): continue
                v = f(*t)
                if min(v) <= 0: continue
                u = red(v)
                if present(u, n): cnt += 1; gs.add(v[0] // u[0])
        seq.append(cnt)
    good = seq[1:] == per[ty][1:NMAX + 1]; ok &= good; SEQ[name[0]] = seq
    print(f"type {name}: equals the geometric count per face pair (r3fam type {ty}) at shells 1..{NMAX}: {good}; contents g seen {sorted(gs)}; first terms {seq[1:21]}")
X = [0] + [12 * (1 + sum(SEQ[k][n] for k in 'ABCDE')) for n in range(1, NMAX + 1)]
g2 = X == J['X_lin'][:NMAX + 1]; ok &= g2
print('X_lin(n) = 12 (1 + A(n) + B(n) + C(n) + D(n) + E(n)) equals the direct count of golden merges between golden cone pairs, shells 1..%d: %s' % (NMAX, g2))
# control: the map of type E with 3c replaced by 2c must fail
bad = 0
for n in range(1, 21):
    cnt = 0
    for d in levels(n):
        for a in range(1, d):
            t = (a, 0, d - a)
            if math.gcd(a, d - a) != 1 or not present(t, n): continue
            u = red((4 * a, a + 2 * (d - a), 2 * (d - a)))
            if present(u, n): cnt += 1
    bad += cnt != per[6][n]
print('control (type E with a wrong map): mismatches in shells 1..20:', bad)
print('FINAL ok' if ok and bad > 0 else 'FINAL FAIL')
```

r3half.py (half-shell split by the direction table):

```python
# Round 3, DICTO's half-shell split (dodecahedron, by the direction table of round 2; exact integers).
# Outward half of whole shell n = the moved pieces (a+b+c = n); inward half = the turned window pieces (a+b+c = n-1).
# Presence of a primitive triple t (level s) in the OUTWARD half: s | n or s | n+1, or one odd entry (a positive even entry) and
# s | 2n+3. In the INWARD half (n >= 1): all entries positive and s | n+2; at least two entries positive and s | n+1; one odd
# entry (a positive even entry) and s | 2n+1.  A_out, A_in = the angle classes of the two halves.
# Usage: r3half.py NMAX terms.json out.json
import sys, json, math
import numpy as np
from dgeo import *
NMAX = int(sys.argv[1]); J = json.load(open(sys.argv[2]))['dodecahedron']; a_ref, b_ref = J['whole_R1'], J['build_R1_recomputed']
S1, S2 = NMAX + 2, 2 * NMAX + 3
g = np.arange(S2 + 1, dtype=np.int64); A_, B_ = np.meshgrid(g, g, indexing='ij'); A_ = A_.ravel(); B_ = B_.ravel(); keep = A_ + B_ <= S2; A_, B_ = A_[keep], B_[keep]
tri = []
for c in range(S2 + 1):
    m = A_ + B_ + c <= S2; a, b = A_[m], B_[m]; cc = np.full(a.shape, c, dtype=np.int64); s = a + b + cc
    nodd = (a % 2) + (b % 2) + (cc % 2); ev = np.where(a % 2 == 0, a, 0) + np.where(b % 2 == 0, b, 0) + np.where(cc % 2 == 0, cc, 0)
    one = (nodd == 1) & (ev > 0); ok = (s > 0) & (np.gcd(np.gcd(a, b), cc) == 1) & ((s <= S1) | one)
    tri.append(np.stack([a[ok], b[ok], cc[ok], one[ok].astype(np.int64)], 1))
tri = np.concatenate(tri); ta, tb, tc = tri[:, 0], tri[:, 1], tri[:, 2]; ts = ta + tb + tc; tone = tri[:, 3] == 1
tnp = (ta > 0) * 1 + (tb > 0) * 1 + (tc > 0) * 1
def flat(z): return (z[0][0], z[0][1], z[1][0], z[1][1])
def vsgn(a0, a1):
    p, q = 2 * a0 + a1, a1
    return np.where((p >= 0) & (q >= 0), ((p != 0) | (q != 0)).astype(np.int64), np.where((p <= 0) & (q <= 0), -1, np.where(p * p > 5 * q * q, np.sign(p), np.sign(q))))
keys = []; lev = []; one = []; npos = []
for ci in range(60):
    g1, g2, g3 = (flat(gz) for gz in ZC[ci])
    x0 = ta * g1[0] + tb * g2[0] + tc * g3[0]; x1 = ta * g1[1] + tb * g2[1] + tc * g3[1]; y0 = ta * g1[2] + tb * g2[2] + tc * g3[2]; y1 = ta * g1[3] + tb * g2[3] + tc * g3[3]
    yz = (y0 == 0) & (y1 == 0); onax = yz & (x0 == 0) & (x1 == 0)
    c0 = y0 + y1; t0 = x0 * c0 - x1 * y1; t1 = x1 * c0 - x0 * y1 - x1 * y1; N = y0 * y0 + y0 * y1 - y1 * y1
    sg = np.where(N < 0, -1, 1); t0, t1, N = t0 * sg, t1 * sg, N * sg
    gg = np.gcd(np.gcd(t0, t1), N); gg = np.where(gg == 0, 1, gg)
    k = np.stack([np.where(yz, 0, vsgn(y0, y1)), np.where(yz, vsgn(x0, x1), t0 // gg), np.where(yz, 0, t1 // gg), np.where(yz, 0, N // gg)], 1)
    m = ~onax; keys.append(k[m]); lev.append(ts[m]); one.append(tone[m]); npos.append(tnp[m])
keys = np.concatenate(keys); lev = np.concatenate(lev); one = np.concatenate(one); npos = np.concatenate(npos)
order = np.lexsort((keys[:, 3], keys[:, 2], keys[:, 1], keys[:, 0])); ks = keys[order]
new = np.ones(len(ks), dtype=bool); new[1:] = np.any(ks[1:] != ks[:-1], axis=1); cid = np.empty(len(ks), dtype=np.int64); cid[order] = np.cumsum(new) - 1
U = ks[new]; ncls = len(U); del keys, ks, order
# the half-turn (angle + 180 degrees) as a map of classes: (sign, p, q, N) -> (-sign, p, q, N); (0, s, 0, 0) -> (0, -s, 0, 0)
i0, i1 = int(np.searchsorted(U[:, 0], 0, 'left')), int(np.searchsorted(U[:, 0], 0, 'right'))
sym = (i0 == ncls - i1) and np.array_equal(U[:i0, 1:], U[i1:, 1:]) and (i1 - i0 == 2)
neg = np.arange(ncls); 
if sym: neg[:i0] = np.arange(i1, ncls); neg[i1:] = np.arange(0, i0); neg[i0], neg[i0 + 1] = i0 + 1, i0
print('table classes', ncls, '; table closed under the half-turn:', bool(sym), flush=True)
rows = []; prev_out = None; okc = True
for n in range(NMAX + 1):
    po = ((n + 1) % lev == 0) | (one & ((2 * n + 3) % lev == 0))
    if n >= 1: po |= (n % lev == 0)
    pi = np.zeros(len(lev), dtype=bool)
    if n >= 1: pi = ((npos == 3) & ((n + 2) % lev == 0)) | ((npos >= 2) & ((n + 1) % lev == 0)) | (one & ((2 * n + 1) % lev == 0))
    so = np.zeros(ncls, dtype=bool); so[cid[po]] = True; si = np.zeros(ncls, dtype=bool); si[cid[pi]] = True
    r = dict(n=n, out=int(so.sum()), inn=int(si.sum()), both=int((so & si).sum()), whole=int((so | si).sum()))
    r['ok'] = (r['out'] == b_ref[n]) and (r['whole'] == a_ref[n]); okc &= r['ok']
    if prev_out is not None:
        r['in_eq_prev_out'] = bool(np.array_equal(si, prev_out)); r['in_eq_halfturn_prev_out'] = bool(np.array_equal(si, prev_out[neg]))
        r['in_minus_prev_out'] = int((si & ~prev_out).sum()); r['prev_out_minus_in'] = int((prev_out & ~si).sum())
        r['in_minus_halfturn_prev_out'] = int((si & ~prev_out[neg]).sum())
    r['in_invariant_under_halfturn'] = bool(np.array_equal(si, si[neg])); r['out_invariant_under_halfturn'] = bool(np.array_equal(so, so[neg]))
    prev_out = so; rows.append(r)
    print(f"PROGRESS {(n + 1) / (NMAX + 1):.3f} {r}", flush=True)
json.dump(rows, open(sys.argv[3], 'w'))
print('outward count = study build-only term and union = study whole term at every shell:', okc)
print('FINAL ok' if okc else 'FINAL FAIL')
```

r3half_ctl.py (the same split by the study's own program, for the controls):

```python
# Round 3, DICTO's half-shell split: controls by the study's own exact program (whole_shells.py, unchanged, read up to its modes).
# Run in the study's scripts folder. For each solid and shell: the angle sets of the outward half (moved pieces) and of the inward
# half (turned window pieces), their sizes, the overlap, and whether the inward set of shell n is the outward set of shell n-1
# (as it is, or turned by 180 degrees).  Usage: r3half_ctl.py out.json name:NMAX ...
import sys, json
_args = sys.argv[:]; sys.argv = ['whole_shells.py', 'none']
exec(open('whole_shells.py').read().split("if mode == 'check':")[0])
OUT = _args[1]; res = {}
def negk(k): return (-k[0],) + tuple(k[1:]) if k[0] != 0 else (0, -k[1])
for spec in _args[2:]:
    nm, NM = spec.split(':'); NM = int(NM)
    body, scale, A = setup(nm); AA = vdot(A, A); best = None
    for T in body:
        for o in OFFS:
            X = comb(T, o); xa = vdot(X, A); dd = qsub(qmul(AA, vdot(X, X)), qmul(xa, xa))
            if qsign(dd) == 0: continue
            if best is None or qsign(qsub(dd, best[0])) < 0 or (qsign(qsub(dd, best[0])) == 0 and qsign(qsub(xa, best[1])) > 0): best = (dd, xa, X)
    N0 = best[2]; w = vsub(vsc(AA, N0), vsc(vdot(N0, A), A)); mv = vcross(A, w)
    UV = [[(vdot(X, w), vdot(X, mv)) for X in T] for T in body]
    rows = []; prev = None
    for n in range(NM + 1):
        kb, kw = set(), set()
        for uv in UV:
            (u1, v1), (u2, v2), (u3, v3) = uv
            def add(S, al, be, ga):
                u = (al * u1[0] + be * u2[0] + ga * u3[0], al * u1[1] + be * u2[1] + ga * u3[1])
                v = (al * v1[0] + be * v2[0] + ga * v3[0], al * v1[1] + be * v2[1] + ga * v3[1])
                if u == (0, 0) and v == (0, 0): return
                S.add(key(u, v))
            for a, b, c in comps(n):
                for o in OFFS: add(kb, 2 * a + o[0], 2 * b + o[1], 2 * c + o[2])
            if n >= 1:
                for a, b, c in comps(n - 1):
                    for o in OFFS: add(kw, 2 * a + 2 - o[0], 2 * b + 2 - o[1], 2 * c + 2 - o[2])
        r = dict(n=n, out=len(kb), inn=len(kw), both=len(kb & kw), whole=len(kb | kw))
        if prev is not None:
            pn = {negk(k) for k in prev}
            r.update(in_eq_prev_out=(kw == prev), in_eq_halfturn_prev_out=(kw == pn), in_minus_prev_out=len(kw - prev), prev_out_minus_in=len(prev - kw), in_subset_whole_prev=None)
        prev = kb; rows.append(r)
        print(f"PROGRESS {n / (NM + 1):.3f} {nm} {r}", flush=True)
        res[nm] = rows; json.dump(res, open(OUT, 'w'))
print('FINAL ok' if res else 'FINAL FAIL')
```

r3half_an.py (summary and rank tests):

```python
# Round 3, half-shell split: summary and closed-form tests (exact rank tests over Q).
# Usage: r3half_an.py r3half_0_80.json r3ctl.json
import json, sys, math
from fractions import Fraction as Fr
D = json.load(open(sys.argv[1])); C = json.load(open(sys.argv[2])); C['dodecahedron (table, 0..80)'] = D
NPH = 700; phi = list(range(NPH + 1))
for p in range(2, NPH + 1):
    if phi[p] == p:
        for k in range(p, NPH + 1, p): phi[k] -= phi[k] // p
T = [0] * (NPH + 1); To = [0] * (NPH + 1); Qo = [0] * (NPH + 1)
def q4(m): return sum(1 for r in range(1, m) if 4 * r < m and math.gcd(r, m) == 1)
for m in range(1, NPH + 1):
    T[m] = T[m - 1] + phi[m]; To[m] = To[m - 1] + (phi[m] if m % 2 else 0); Qo[m] = Qo[m - 1] + (q4(m) if m % 2 else 0)
def rank(rows):
    M = [list(map(Fr, r)) for r in rows]; rk = 0
    for c in range(len(M[0])):
        piv = next((i for i in range(rk, len(M)) if M[i][c] != 0), None)
        if piv is None: continue
        M[rk], M[piv] = M[piv], M[rk]; pv = M[rk][c]; M[rk] = [v / pv for v in M[rk]]
        for i in range(len(M)):
            if i != rk and M[i][c] != 0: f = M[i][c]; M[i] = [u - f * v for u, v in zip(M[i], M[rk])]
        rk += 1
    return rk
QP = [(lambda n, r=r, k=k: (n ** k) if n % 6 == r else 0) for r in range(6) for k in range(3)]
TOT = [lambda n, k=k: T[n + k] for k in (-1, 0, 1, 2, 3)] + [lambda n, k=k: To[n + k] for k in (-1, 0, 1, 2, 3)] + [lambda n, k=k: To[2 * n + k] for k in (-1, 1, 3, 5)]
QQ = [lambda n, k=k: Qo[2 * n + k] for k in (1, 3, 5)] + [lambda n, k=k: Qo[4 * n + k] for k in (-1, 1, 3, 5, 7)]
BASIS = QP + TOT + QQ
def inspan(seq, NN):
    rows = [[f(n) for f in BASIS] for n in NN]; r0 = rank(rows); return r0, rank([r + [seq[n]] for r, n in zip(rows, NN)]) == r0
print('basis: quadratic quasi-polynomial of period 6 (18), totient sums T(n+k), T_odd(n+k), k = -1..3, T_odd(2n+k), k = -1, 1, 3, 5 (14), sums of q(m) over odd m to 2n+k and 4n+k (8)')
for nm, rows in C.items():
    N = len(rows) - 1; out = [r['out'] for r in rows]; inn = [r['inn'] for r in rows]; both = [r['both'] for r in rows]; whole = [r['whole'] for r in rows]
    print(f"== {nm}: shells 0..{N}")
    print('  |A_out| :', out[:13]); print('  |A_in|  :', inn[:13]); print('  overlap :', both[:13]); print('  whole   :', whole[:13])
    print('  |A_in(n)| = |A_out(n-1)| at', sum(1 for n in range(1, N + 1) if inn[n] == out[n - 1]), 'of', N, 'shells; A_in(n) = A_out(n-1) as sets at', sum(1 for r in rows[1:] if r['in_eq_prev_out']), '; turned by 180 degrees at', sum(1 for r in rows[1:] if r['in_eq_halfturn_prev_out']))
    print('  A_out(n-1) inside A_in(n) at', sum(1 for r in rows[1:] if r['prev_out_minus_in'] == 0), 'of', N, 'shells; A_in(n) inside A_out(n) at', sum(1 for n in range(1, N + 1) if both[n] == inn[n]), 'of', N)
    print('  new in A_in(n) against A_out(n-1):', [r['in_minus_prev_out'] for r in rows[1:13]], '; lost:', [r['prev_out_minus_in'] for r in rows[1:13]])
    print('  share of the whole count: outward only', [whole[n] - inn[n] for n in range(1, 9)], 'inward only', [whole[n] - out[n] for n in range(1, 9)], '; at the last shell: overlap/whole = %.4f, inward only/whole = %.4f' % (both[N] / whole[N], (whole[N] - out[N]) / whole[N]))
    if N >= 60:
        NN = list(range(2, N + 1))
        for sname, s in (('whole', whole), ('|A_out|', out), ('|A_in|', inn), ('overlap', both)):
            r0, ins = inspan(s, NN); print(f"  closed-form test ({len(NN)} shells, rank {r0}): {sname} in the span of the basis: {ins}")
```

r3cross.py (merges by half):

```python
# Round 3, DICTO's half-shell split: are the merges coincidences between the outward and the inward half? Own geometry dgeo.py, integers only.
# For every angle class with two or more rays (rays as below): k rays, k_out of them in the outward half, k_in in the inward half.
# within_out: k_out >= 2; within_in: k_in >= 2; across_only: k_out <= 1 and k_in <= 1 (the class is a merge of the whole shell only).
# Golden links are split the same way: both rays in the outward half, both in the inward half, or in no common half.
# Rays counted: rays of the 48 cones that do not hold the axis corner, not lying in an axis cone, not in a mirror plane.
# Link: two such rays (different 3D rays) whose projections satisfy z(r1) = c * phi^(+-1) * z(r2), c a positive rational.
# "sharing" link: some cone holding r1 and some cone holding r2 have projected lattices V_i = +-phi^(+-1) V_j.
# Output per shell: rays, links, merges = rays - components (all links; sharing links only), and the class sizes.
import sys, json, collections, math
from dgeo import *
N0, NMAX, OUT = int(sys.argv[1]), int(sys.argv[2]), sys.argv[3]
def flat(z): return (z[0][0], z[0][1], z[1][0], z[1][1])
def zmul(z, u): return (mul(z[0], u), mul(z[1], u))
def cross4(a, b, c):
    M = [a, b, c]; out = []
    for k in range(4):
        cols = [j for j in range(4) if j != k]
        d = sum(M[0][cols[p[0]]] * M[1][cols[p[1]]] * M[2][cols[p[2]]] * s_ for p, s_ in (((0, 1, 2), 1), ((1, 2, 0), 1), ((2, 0, 1), 1), ((0, 2, 1), -1), ((1, 0, 2), -1), ((2, 1, 0), -1)))
        out.append((-1) ** k * d)
    return out
MID = [ci for ci in range(60) if not AXIS[ci]]
NV = {ci: cross4(*(flat(g) for g in ZC[ci])) for ci in MID}
PHIPAIR = set()
for i in MID:
    for j in MID:
        if i != j and any(all(sum(a * b for a, b in zip(NV[i], flat(zmul(g, u)))) == 0 for g in ZC[j]) for u in (PHI, IPHI)): PHIPAIR.add((i, j))
assert len(PHIPAIR) == 96 and all((j, i) in PHIPAIR for i, j in PHIPAIR)      # 48 unordered pairs
AXGEN = [set(CONES[ci]) for ci in range(60) if AXIS[ci]]
def axface(ci, t): G = {CONES[ci][k] for k in range(3) if t[k]}; return any(G <= S for S in AXGEN)
AXF = {(ci, m): axface(ci, (m & 1, m & 2, m & 4)) for ci in MID for m in range(1, 8)}
MIRROR = set()
for B in (B1, B2, B3):
    x, y = zproj(B); MIRROR.add(dkey(x, y)); MIRROR.add(dkey((-x[0], -x[1]), (-y[0], -y[1])))
assert len(MIRROR) == 6
FZ = [tuple(flat(g) for g in ZC[ci]) for ci in range(60)]
def zflat(ci, t):
    g1, g2, g3 = FZ[ci]; a, b, c = t
    return (a * g1[0] + b * g2[0] + c * g3[0], a * g1[1] + b * g2[1] + c * g3[1], a * g1[2] + b * g2[2] + c * g3[2], a * g1[3] + b * g2[3] + c * g3[3])
def golden(z1, z2):
    # z1 = c phi^(+-1) z2 with c rational (same class assumed): returns +1 if z1 = c phi z2, -1 if z1 = c z2 / phi, else 0
    u1, u2 = ((z1[0], z1[1]), (z2[0], z2[1])) if (z2[0], z2[1]) != (0, 0) else ((z1[2], z1[3]), (z2[2], z2[3]))
    t = mul(u1, conj(u2))
    if mul(t, IPHI)[1] == 0: return 1
    if mul(t, PHI)[1] == 0: return -1
    return 0
def half_out(n):
    S = set()
    for a, b, c in comps(n):
        for o in OFFS: S.add((2 * a + o[0], 2 * b + o[1], 2 * c + o[2]))
    return {prim(t) for t in S if any(t)}
def half_in(n):
    S = set()
    if n >= 1:
        for a, b, c in comps(n - 1):
            for o in OFFS: S.add((2 * a + 2 - o[0], 2 * b + 2 - o[1], 2 * c + 2 - o[2]))
    return {prim(t) for t in S if any(t)}
rows = []
for n in range(N0, NMAX + 1):
    PO, PI = half_out(n), half_in(n); PR = PO | PI
    assert PR == {prim(t) for t in triples(n) if any(t)}
    cls = collections.defaultdict(dict)
    for ci in MID:
        for t in PR:
            m = (1 if t[0] else 0) | (2 if t[1] else 0) | (4 if t[2] else 0)
            if AXF[(ci, m)]: continue
            z = zflat(ci, t); k = dkey((z[0], z[1]), (z[2], z[3]))
            if k in MIRROR: continue
            rid = (ci, t) if m == 7 else ray3(ci, t)
            e = cls[k].get(rid)
            if e is None: cls[k][rid] = [z, t in PO, t in PI]
            else: assert e[1] == (t in PO) and e[2] == (t in PI)
    r = dict(n=n, merged_classes=0, merges=0, within_out=0, within_in=0, across_only=0, gl=0, gl_out=0, gl_in=0, gl_across=0)
    for k, Rr in cls.items():
        if len(Rr) < 2: continue
        v = list(Rr.values()); ko = sum(1 for e in v if e[1]); ki = sum(1 for e in v if e[2])
        r['merged_classes'] += 1; r['merges'] += len(v) - 1; r['within_out'] += ko >= 2; r['within_in'] += ki >= 2; r['across_only'] += (ko <= 1 and ki <= 1)
        for a_ in range(len(v)):
            for b_ in range(a_ + 1, len(v)):
                if golden(v[a_][0], v[b_][0]) == 0: continue
                bo = v[a_][1] and v[b_][1]; bi = v[a_][2] and v[b_][2]
                r['gl'] += 1; r['gl_out'] += bo; r['gl_in'] += bi; r['gl_across'] += not (bo or bi)
    rows.append(r); print(f"PROGRESS {((n + 1) ** 3 - N0 ** 3) / ((NMAX + 1) ** 3 - N0 ** 3):.3f} {r}", flush=True)
    json.dump(rows, open(OUT, 'w'))
T = {k: sum(r[k] for r in rows) for k in rows[0] if k != 'n'}
print('totals over the shells:', T)
for k in ('merged_classes', 'within_out', 'within_in', 'across_only', 'gl', 'gl_out', 'gl_in', 'gl_across'): print(k, [r[k] for r in rows])
print('shells where every merged class is across_only:', sum(1 for r in rows if r['merged_classes'] == r['across_only']), 'of', len(rows))
print('FINAL ok')
```

r3cum.py (full solid, by the direction table):

```python
# Round 3, DICTO's full-solid view (dodecahedron, by the direction table of round 2; exact integers).
# Acum(n) = distinct angles over all pieces of shells 0..n (the solid scaled by 2(n+1)/3). new(n) = angles of shell n not in
# shells 0..n-1; reused(n) = a(n) - new(n). Merges in the full solid, for the rays of the 48 cones off the axis cones and mirror
# planes: Xc(n) = (distinct rays present in shells 0..n) - (their distinct angle classes).
# Outward half of whole shell n = the moved pieces (a+b+c = n); inward half = the turned window pieces (a+b+c = n-1).
# Presence of a primitive triple t (level s) in the OUTWARD half: s | n or s | n+1, or one odd entry (a positive even entry) and
# s | 2n+3. In the INWARD half (n >= 1): all entries positive and s | n+2; at least two entries positive and s | n+1; one odd
# entry (a positive even entry) and s | 2n+1.  A_out, A_in = the angle classes of the two halves.
# Usage: r3half.py NMAX terms.json out.json
import sys, json, math
import numpy as np
from dgeo import *
NMAX = int(sys.argv[1]); J = json.load(open(sys.argv[2]))['dodecahedron']; a_ref, b_ref = J['whole_R1'], J['build_R1_recomputed']
S1, S2 = NMAX + 2, 2 * NMAX + 3
g = np.arange(S2 + 1, dtype=np.int64); A_, B_ = np.meshgrid(g, g, indexing='ij'); A_ = A_.ravel(); B_ = B_.ravel(); keep = A_ + B_ <= S2; A_, B_ = A_[keep], B_[keep]
tri = []
for c in range(S2 + 1):
    m = A_ + B_ + c <= S2; a, b = A_[m], B_[m]; cc = np.full(a.shape, c, dtype=np.int64); s = a + b + cc
    nodd = (a % 2) + (b % 2) + (cc % 2); ev = np.where(a % 2 == 0, a, 0) + np.where(b % 2 == 0, b, 0) + np.where(cc % 2 == 0, cc, 0)
    one = (nodd == 1) & (ev > 0); ok = (s > 0) & (np.gcd(np.gcd(a, b), cc) == 1) & ((s <= S1) | one)
    tri.append(np.stack([a[ok], b[ok], cc[ok], one[ok].astype(np.int64)], 1))
tri = np.concatenate(tri); ta, tb, tc = tri[:, 0], tri[:, 1], tri[:, 2]; ts = ta + tb + tc; tone = tri[:, 3] == 1
tnp = (ta > 0) * 1 + (tb > 0) * 1 + (tc > 0) * 1
def flat(z): return (z[0][0], z[0][1], z[1][0], z[1][1])
def vsgn(a0, a1):
    p, q = 2 * a0 + a1, a1
    return np.where((p >= 0) & (q >= 0), ((p != 0) | (q != 0)).astype(np.int64), np.where((p <= 0) & (q <= 0), -1, np.where(p * p > 5 * q * q, np.sign(p), np.sign(q))))
keys = []; lev = []; one = []; npos = []; rcone = []; rtri = []
for ci in range(60):
    g1, g2, g3 = (flat(gz) for gz in ZC[ci])
    x0 = ta * g1[0] + tb * g2[0] + tc * g3[0]; x1 = ta * g1[1] + tb * g2[1] + tc * g3[1]; y0 = ta * g1[2] + tb * g2[2] + tc * g3[2]; y1 = ta * g1[3] + tb * g2[3] + tc * g3[3]
    yz = (y0 == 0) & (y1 == 0); onax = yz & (x0 == 0) & (x1 == 0)
    c0 = y0 + y1; t0 = x0 * c0 - x1 * y1; t1 = x1 * c0 - x0 * y1 - x1 * y1; N = y0 * y0 + y0 * y1 - y1 * y1
    sg = np.where(N < 0, -1, 1); t0, t1, N = t0 * sg, t1 * sg, N * sg
    gg = np.gcd(np.gcd(t0, t1), N); gg = np.where(gg == 0, 1, gg)
    k = np.stack([np.where(yz, 0, vsgn(y0, y1)), np.where(yz, vsgn(x0, x1), t0 // gg), np.where(yz, 0, t1 // gg), np.where(yz, 0, N // gg)], 1)
    m = ~onax; keys.append(k[m]); lev.append(ts[m]); one.append(tone[m]); npos.append(tnp[m]); rcone.append(np.full(int(m.sum()), ci, dtype=np.int64)); rtri.append(np.nonzero(m)[0])
rcone = np.concatenate(rcone); rtri = np.concatenate(rtri); keys = np.concatenate(keys); lev = np.concatenate(lev); one = np.concatenate(one); npos = np.concatenate(npos)
order = np.lexsort((keys[:, 3], keys[:, 2], keys[:, 1], keys[:, 0])); ks = keys[order]
new = np.ones(len(ks), dtype=bool); new[1:] = np.any(ks[1:] != ks[:-1], axis=1); cid = np.empty(len(ks), dtype=np.int64); cid[order] = np.cumsum(new) - 1
U = ks[new]; ncls = len(U); del keys, ks, order

# ---- rays of the 48 cones off the axis cones and the mirror planes, with a ray id in space ----
GEN = {}; 
for ci in range(60):
    for G in CONES[ci]: GEN.setdefault(G, len(GEN))
assert len(GEN) == 32
AXGEN = [set(CONES[ci]) for ci in range(60) if AXIS[ci]]
MIRKEY = set()
for B in (B1, B2, B3):
    x, y = zproj(B); MIRKEY.add(dkey(x, y)); MIRKEY.add(dkey((-x[0], -x[1]), (-y[0], -y[1])))
mircls = np.zeros(ncls, dtype=bool)
for k in MIRKEY:
    kk = np.array(k if len(k) == 4 else (0, k[1], 0, 0), dtype=np.int64); hit = np.nonzero(np.all(U == kk, axis=1))[0]
    mircls[hit] = True
print('mirror classes found in the table:', int(mircls.sum()), flush=True)
T3 = tri[:, :3][rtri]; sup = (T3[:, 0] > 0) * 1 + (T3[:, 1] > 0) * 2 + (T3[:, 2] > 0) * 4
midrow = np.zeros(len(lev), dtype=bool); gi = np.zeros((len(lev), 3), dtype=np.int64)
for ci in range(60):
    r = rcone == ci
    if AXIS[ci]: continue
    axf = np.array([False] + [any({CONES[ci][k] for k in range(3) if m_ >> k & 1} <= S for S in AXGEN) for m_ in range(1, 8)])
    midrow[r] = ~axf[sup[r]]
    gi[r] = np.array([GEN[G] for G in CONES[ci]], dtype=np.int64)
midrow &= ~mircls[cid]
gi = np.where(T3 > 0, gi, 99); o = np.argsort(gi, axis=1, kind='stable'); gs = np.take_along_axis(gi, o, 1); cs = np.take_along_axis(T3, o, 1)
code = ((gs[:, 0] * 100 + gs[:, 1]) * 100 + gs[:, 2]); big = np.stack([code, cs[:, 0], cs[:, 1], cs[:, 2]], 1)[midrow]
_, rid = np.unique(big, axis=0, return_inverse=True); rid = rid.ravel(); nray = int(rid.max()) + 1; mcid = cid[midrow]; del big, gi, gs, cs, o
print('rays of the 48 cones in the table:', nray, 'rows:', int(midrow.sum()), flush=True)
seen = np.zeros(ncls, dtype=bool); seenr = np.zeros(nray, dtype=bool); seenc = np.zeros(ncls, dtype=bool); rows = []; okc = True
for n in range(NMAX + 1):
    p = ((n + 1) % lev == 0) | (one & ((2 * n + 3) % lev == 0))
    if n >= 1: p |= (n % lev == 0) | ((npos == 3) & ((n + 2) % lev == 0)) | (one & ((2 * n + 1) % lev == 0))
    cur = np.zeros(ncls, dtype=bool); cur[cid[p]] = True
    a = int(cur.sum()); new = int((cur & ~seen).sum()); seen |= cur
    pm = p[midrow]; seenr[rid[pm]] = True; seenc[mcid[pm]] = True
    # the shell alone, same rays: merges of the shell
    cr = np.zeros(nray, dtype=bool); cr[rid[pm]] = True; cc = np.zeros(ncls, dtype=bool); cc[mcid[pm]] = True
    # bounded-height description of the full solid
    bh = (lev <= n + 1) | ((npos == 3) & (lev == n + 2)) | (one & (lev <= 2 * n + 3))
    bset = np.zeros(ncls, dtype=bool); bset[cid[bh]] = True
    r = dict(n=n, a=a, Acum=int(seen.sum()), new=new, reused=a - new, rays_cum=int(seenr.sum()), cls_cum=int(seenc.sum()), Xc=int(seenr.sum() - seenc.sum()), Xshell=int(cr.sum() - cc.sum()), bounded_height_eq=bool(np.array_equal(bset, seen)))
    okc &= (a == a_ref[n]) and r['bounded_height_eq']; rows.append(r)
    print(f"PROGRESS {(n + 1) / (NMAX + 1):.3f} {r}", flush=True)
json.dump(rows, open(sys.argv[3], 'w'))
print('a(n) = study whole term, and the full solid = all primitive triples of bounded level (level <= n+1; level n+2 with all entries positive; one odd entry with a positive even entry and level <= 2n+3), at every shell:', okc)
print('FINAL ok' if okc else 'FINAL FAIL')
```

r3cum_ctl.py (full solid by the study's own program, for the controls):

```python
# Round 3, DICTO's full-solid view: cumulative angle sets by the study's own exact program (whole_shells.py, unchanged, read up to its modes).
# Run in the study's scripts folder. For each solid and shell: the angle sets of the outward half (moved pieces) and of the inward
# half (turned window pieces), their sizes, the overlap, and whether the inward set of shell n is the outward set of shell n-1
# (as it is, or turned by 180 degrees).  Usage: r3half_ctl.py out.json name:NMAX ...
import sys, json
_args = sys.argv[:]; sys.argv = ['whole_shells.py', 'none']
exec(open('whole_shells.py').read().split("if mode == 'check':")[0])
OUT = _args[1]; res = {}
def negk(k): return (-k[0],) + tuple(k[1:]) if k[0] != 0 else (0, -k[1])
for spec in _args[2:]:
    nm, NM = spec.split(':'); NM = int(NM)
    body, scale, A = setup(nm); AA = vdot(A, A); best = None
    for T in body:
        for o in OFFS:
            X = comb(T, o); xa = vdot(X, A); dd = qsub(qmul(AA, vdot(X, X)), qmul(xa, xa))
            if qsign(dd) == 0: continue
            if best is None or qsign(qsub(dd, best[0])) < 0 or (qsign(qsub(dd, best[0])) == 0 and qsign(qsub(xa, best[1])) > 0): best = (dd, xa, X)
    N0 = best[2]; w = vsub(vsc(AA, N0), vsc(vdot(N0, A), A)); mv = vcross(A, w)
    UV = [[(vdot(X, w), vdot(X, mv)) for X in T] for T in body]
    rows = []; prev = None; CUM = set()
    for n in range(NM + 1):
        kb, kw = set(), set()
        for uv in UV:
            (u1, v1), (u2, v2), (u3, v3) = uv
            def add(S, al, be, ga):
                u = (al * u1[0] + be * u2[0] + ga * u3[0], al * u1[1] + be * u2[1] + ga * u3[1])
                v = (al * v1[0] + be * v2[0] + ga * v3[0], al * v1[1] + be * v2[1] + ga * v3[1])
                if u == (0, 0) and v == (0, 0): return
                S.add(key(u, v))
            for a, b, c in comps(n):
                for o in OFFS: add(kb, 2 * a + o[0], 2 * b + o[1], 2 * c + o[2])
            if n >= 1:
                for a, b, c in comps(n - 1):
                    for o in OFFS: add(kw, 2 * a + 2 - o[0], 2 * b + 2 - o[1], 2 * c + 2 - o[2])
        wh = kb | kw; new = len(wh - CUM); CUM |= wh
        r = dict(n=n, a=len(wh), Acum=len(CUM), new=new, reused=len(wh) - new)
        rows.append(r); print(f"PROGRESS {n / (NM + 1):.3f} {nm} {r}", flush=True); res[nm] = rows; json.dump(res, open(OUT, 'w')); continue
        if prev is not None:
            pn = {negk(k) for k in prev}
            r.update(in_eq_prev_out=(kw == prev), in_eq_halfturn_prev_out=(kw == pn), in_minus_prev_out=len(kw - prev), prev_out_minus_in=len(prev - kw), in_subset_whole_prev=None)
        prev = kb; rows.append(r)
        print(f"PROGRESS {n / (NM + 1):.3f} {nm} {r}", flush=True)
        res[nm] = rows; json.dump(res, open(OUT, 'w'))
print('FINAL ok' if res else 'FINAL FAIL')
```

r3cum_an.py (summary and rank tests):

```python
# Round 3, full-solid view: closed-form tests (exact rank tests over Q).  Usage: r3cum_an.py r3cum_0_80.json r3cum_ctl.json
import json, sys, math
from fractions import Fraction as Fr
D = json.load(open(sys.argv[1])); C = json.load(open(sys.argv[2])); C['dodecahedron (table, 0..80)'] = D
NPH = 400; phi = list(range(NPH + 1)); J2 = [m * m for m in range(NPH + 1)]
for p in range(2, NPH + 1):
    if phi[p] == p:
        for k in range(p, NPH + 1, p): phi[k] -= phi[k] // p; J2[k] -= J2[k] // (p * p)
def cums(f, odd=False):
    out = [0] * (NPH + 1)
    for m in range(1, NPH + 1): out[m] = out[m - 1] + (f(m) if (m % 2 or not odd) else 0)
    return out
S = dict(T=cums(lambda m: phi[m]), To=cums(lambda m: phi[m], True), M=cums(lambda m: m * phi[m]), Mo=cums(lambda m: m * phi[m], True), J=cums(lambda m: J2[m]), Jo=cums(lambda m: J2[m], True))
def rank(rows):
    M = [list(map(Fr, r)) for r in rows]; rk = 0
    for c in range(len(M[0])):
        piv = next((i for i in range(rk, len(M)) if M[i][c] != 0), None)
        if piv is None: continue
        M[rk], M[piv] = M[piv], M[rk]; pv = M[rk][c]; M[rk] = [v / pv for v in M[rk]]
        for i in range(len(M)):
            if i != rk and M[i][c] != 0: f = M[i][c]; M[i] = [u - f * v for u, v in zip(M[i], M[rk])]
        rk += 1
    return rk
B = [(lambda n, r=r, k=k: (n ** k) if n % 6 == r else 0) for r in range(6) for k in range(4)]
B += [lambda n, k=k, nm=nm: S[nm][n + k] for nm in ('T', 'M', 'J') for k in (0, 1, 2)] + [lambda n, k=k, nm=nm: S[nm][2 * n + k] for nm in ('To', 'Mo', 'Jo') for k in (1, 3)]
B += [lambda n, k=k, nm=nm: n * S[nm][n + k] for nm in ('T',) for k in (0, 1, 2)] + [lambda n, k=k: n * S['To'][2 * n + k] for k in (1, 3)]
B += [lambda n, k=k: S['T'][n + k] for k in (-1, 3)] + [lambda n, k=k: S['To'][n + k] for k in (-1, 0, 1, 2, 3)] + [lambda n, k=k: S['To'][2 * n + k] for k in (-1, 5)] + [lambda n, k=k, nm=nm: S[nm][n + k] for nm in ('Mo', 'Jo') for k in (0, 1, 2)]
print('basis: cubic quasi-polynomial of period 6 (24) with further totient sums (15 more); sums of phi(m), m phi(m), J_2(m) to n, n+1, n+2 (9) and over odd m to 2n+1, 2n+3 (6); n times the phi sums (5)')
def inspan(seq, NN):
    rows = [[f(n) for f in B] for n in NN]; r0 = rank(rows); return r0, rank([r + [seq[n]] for r, n in zip(rows, NN)]) == r0
for nm, rows in C.items():
    N = len(rows) - 1; print(f"== {nm}: shells 0..{N}")
    for k in ('a', 'Acum', 'new', 'reused') + (('Xc', 'Xshell', 'rays_cum') if 'Xc' in rows[0] else ()): print(f"  {k}: {[r[k] for r in rows[:14]]}")
    print('  a(n) = new(n) + reused(n) and Acum(n) - Acum(n-1) = new(n) at every shell:', all(r['a'] == r['new'] + r['reused'] for r in rows) and all(rows[n]['Acum'] - rows[n - 1]['Acum'] == rows[n]['new'] for n in range(1, N + 1)))
    print('  reused/a at the last shell: %.4f' % (rows[N]['reused'] / rows[N]['a']))
    print('  Acum(n) = a(n) at', sum(1 for r in rows if r['Acum'] == r['a']), 'of', N + 1, 'shells; reused(n) = a(n-1) at', sum(1 for n in range(1, N + 1) if rows[n]['reused'] == rows[n - 1]['a']), 'of', N)
    if N >= 60:
        NN = list(range(2, N + 1))
        for k in ('a', 'Acum', 'new', 'reused') + (('Xc', 'rays_cum') if 'Xc' in rows[0] else ()):
            r0, ins = inspan([r[k] for r in rows], NN); print(f"  closed-form test ({len(NN)} shells, rank {r0}): {k} in the span of the basis: {ins}")
    if 'Xc' in rows[0]:
        xc = [r['Xc'] for r in rows]; d1 = [xc[n] - xc[n - 1] for n in range(1, N + 1)]
        print('  Xc(n) - Xc(n-1), n = 1..%d:' % N, d1); print('  Xc full:', xc); print('  Xshell full:', [r['Xshell'] for r in rows])
        print('  Acum full:', [r['Acum'] for r in rows]); print('  new full:', [r['new'] for r in rows]); print('  reused full:', [r['reused'] for r in rows])
```

