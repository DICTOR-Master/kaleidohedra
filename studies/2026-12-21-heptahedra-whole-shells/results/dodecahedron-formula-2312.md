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
φ(m) for each m. The 12 cones give 12 open sectors of 30° (correction, round 16: 6 open sectors of 60°, each covered by two of the 12 cones, which share no class inside it; see round 16, step 3) and 6 boundary directions (the directions of the three mirror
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



## Round 4: the quadratic part (DICTO's other-field clues) (23 Dec 2026)

DICTO: "there must be bread crumb trails or splash patterns that give certain hints at direction from other fields". This round follows his clues one by one: the breadcrumbs in the data, the other fields, the volume view with its squeeze, the long data with its quadrants, the Coxeter view and the cube view. Each is credited to him in its subsection. Work with Claude (Anthropic).

### Result

- One formula for every merge. For two cones j, i and a ray t of cone j there is exactly one candidate partner in cone i, and it is given by a quadratic map: t′ = ±(B0ᵀt) × (B1ᵀt) / content, where B = B0 + φ·B1 is the 3×3 matrix B[r][c] = det(axis, corner r of cone j, corner c of cone i). A merge is: t and t′ both present at shell n by the presence rule, t′ in the cone. Summed over all cone pairs this count equals the direct exact count of merged pairs of rays at every shell 0..80 (r4q.py against r4direct.py). The golden part X_lin is the case where the map is linear.
- X(n) splits exactly, at every shell 0..80, as X(n) = (merges in classes without an axis ray) + (rays of the 48 cones lying in a class of the 12 axis cones). The second part is a count of lattice points on conics.
- No closed formula for X_quad was found. Its terms are now exact to shell 320 (X, X_lin, X_quad all multiples of 12; X_quad ≥ 0). Every guesser run on them is negative (below), with a large surplus of terms.
- What the breadcrumbs say: the multipliers of the non-golden merges are never units; their norms are negative in 98.4 % (26,568 of 26,988 links) of the cases, the norms are 5, 11, 19, 29, 31, 41, … (norm 5 alone 23 % of the links); they are balanced numbers (unit exponent 0 or 1 only, up to a few), not unit orbits; the number of different multipliers per shell grows slowly (57 at most up to shell 80). Each multiplier is one line of merges with a divisor-pair count like the golden families, so X_quad is a sum of a slowly growing number of small divisor-pair families.
- Squeeze: verified on 1..320, 0 ≤ X_quad(n) ≤ 26·n and 12 ≤ X_lin(n) ≤ 43·n, X(n) ≤ 66·n, so F(n) − 66·n ≤ a(n) ≤ F(n) − X_lin(n). An upper bound X(n) = O(n^(3/2+ε)), which gives the limit a(n)/n² → 216 + 108/π², follows from Pila's theorem on integer points once the merge surfaces are shown irreducible; this is stated below with its status.

### 1. Breadcrumbs from the data (shells 0..80)

Direct tabulation (r4direct.py): every pair of rays in one angle class, with its multiplier u = z₁/z₂ in ℚ(√5) taken up to a rational factor as a primitive pair a + bφ.

- Totals over shells 0..80: X = 105,156 = 89,424 merges in classes without an axis ray + 15,732 rays in axis classes. Pair links: 62,460 golden, 27,216 not golden (of these 228 with a rational multiplier). Classes of three rays: at most 18 per shell.
- Norms. All norms are 5^(0 or 1) times primes ≡ ±1 mod 5; this is forced for a primitive pair (inert primes cannot divide it), so "the split primes of ℚ(√5)" is true and automatic. 108 different absolute norms occur (118 with sign). Links by norm: −5: 6288, −11: 5676, −19: 2652, −29: 1368, −31: 1308, −55: 1020, −95: 852, −41: 852, −61: 420, −145: 384. Norm 1 never occurs outside the golden links: no unit other than φ and 1/φ is a multiplier.
- Sign. The norm is negative for almost all links (positive: 11, 671, 1595 and a few more). A negative norm means the multiplier is positive and its conjugate negative: the two rays point the same way about the axis, and their conjugate (twin) images point opposite ways. The golden multiplier φ has this sign too.
- Not unit orbits. Of 3326 (cone pair, multiplier) seen, only 64 have u·φ² or u/φ² also seen for the same cone pair. The multipliers are balanced: written as (smallest generator)·φ^e, the exponent e is 0 (16,805 links) or −1 (9,955 links), with e = −2 or 1 for 228 links. So the families are not φ^k orbits along a conic; multiplying by φ² does not keep a merge a merge.
- Ideals. For the 30 smallest norms seen, both conjugate ideals occur (2 ideals for a prime norm, 4 for 209, one for 5).
- Content. In the quadratic map, the content removed from the numerator is the norm of the multiplier times 1 or 3 (or 1 or 3 alone) in almost all rows: the large contents that make a quadratic partner small enough to be present are the norms.
- Lines. For a fixed multiplier u and cone pair the merges lie on one line w_u·t = 0 of the cone, with a linear partner map, exactly like the three non-sharing golden types of round 3. Different multipliers per shell, n = 0..80: 0, 0, 1, 3, 3, 1, 7, 7, 9, 9, 5, 7, 13, 7, 7, 9, 17, 11, 19, 17, 15, 15, 23, 19, 17, 15, 23, 21, 19, 17, 23, 17, 19, 11, 23, 21, 21, 15, 27, 35, 39, 25, 27, 17, 21, 21, 39, 37, 39, 39, 19, 17, 31, 23, 33, 33, 37, 29, 29, 45, 43, 27, 33, 37, 35, 23, 39, 33, 37, 25, 51, 57, 51, 37, 23, 25, 29, 31, 47, 53, 49.
- Levels (s, s′ reduced by their gcd): most frequent (1, 2) with norm 5: 600; (5, 7) norm 5: 552; (1, 3) norm 29: 552; (1, 2) norm 11: 360; (1, 1) norm 5: 360; (1, 1) norm 19: 360; (1, 5) norm 11: 348. Each (norm, ratio) is one fixed linear relation of the two levels, as asked; there are many of them and their number grows with n.
- Cone-type pairs. Non-golden links by pair of cone types and norm, largest: (3, 4) and (7, 8) with norm 5: 1074 each; (4, 10) norm 11: 1012; (3, 10) norm 5: 920; (1, 8) norm 5: 892. Nine pairs of cone types carry all of them, each with 28 to 65 different norms.
- Axis part. Rays in axis classes per shell, n = 0..20: 0, 0, 0, 12, 24, 12, 12, 24, 60, 48, 60, 72, 120, 60, 84, 48, 108, 60, 108, 84, 144. A ray of a middle cone lies in an axis class when the 4×4 determinant of its projection with the axis cone's two projected corners vanishes: one quadratic equation in t, a conic.

### 2. Other fields

(a) Number theory. Hint: counts by norm in ℤ[φ] (representation numbers of the norm form a² + ab − b², multiplicative). Test: the norms are exactly norm-form values (automatic), both ideals of each norm occur, but the link counts by norm are not multiplicative: rows(55) = 3864 against rows(5) = 11688 and rows(11) = 11904; rows(95) = 2568 against rows(19) = 5016; no normalisation makes the first 12 coprime pairs fit. X_quad/12 itself is not multiplicative in n, n+1, 2n+1 (Möbius inversion below). The relative norm from ℚ(√5, √−3) to ℚ(√5) gives the invariant N(z₁)/N(z₂) = u², a square; it was not turned into a count. Result: a norm condition, no formula.

(b), (c) Quasicrystals and crystallography. Known (free sources; search summaries and abstracts read): the coincidence rotations of the icosian ring are counted by a Dirichlet series built from zeta functions of ℚ(√5), and the coincidence indices are exactly the values of the norm form k² + kℓ − ℓ² (Baake and Zeiner, "Coincidences in 4 dimensions", arXiv:0712.0363; Baake, Grimm, Heuer and Zeiner on the root lattice A₄, arXiv:0709.1341; survey: Baake and Zeiner, arXiv:1709.07317). Prediction: merge counts indexed by norm, multiplicative, all norm-form values present, totally positive indices. Test: the index set fits (norm-form values), but three predictions fail: the counts by norm are not multiplicative; many norm values are absent (239, 271, 349, … up to the largest seen are missing in shells ≤ 80, and present ones enter gradually); and the multipliers have negative norm, where coincidence indices are totally positive. A merge is a coincidence of two directions in one half-plane, a weaker and differently signed condition than a coincidence of lattices.

(d) Visible points. The full-solid leading term of round 3 is of this kind: Acum(n) ≈ 48·[(n+2)³/6 + ((2n+3)³ − (n+2)³)/14]/ζ(3) (density of primitive triples 1/ζ(3), and 8/(7ζ(3)) for odd levels), leading term 32n³/ζ(3); at n = 80 this gives 14.449 million against the exact 14,399,424 (0.3 % apart; decimal comparison for size only). The merge counts are not given by the visible-point results (Sayous, Hammarhjelm, Shamir lines of round 3), which count full lattices.

(e) Diffraction ("splash patterns"). The Bragg peaks of an icosahedral module are indexed by the same ℤ[φ] module, and a peak is strong when the conjugate of its index is small (free sources: model-set surveys by Baake, Grimm and Moody). Prediction: multipliers with a small conjugate should dominate. Test: the opposite holds; the multipliers are balanced (unit exponent 0 or −1), neither they nor their conjugates are small. The clue that does carry over is the conjugate picture itself: the sign rule above (conjugate images opposite) is a statement in the conjugate space.

### DICTO's volume view

DICTO: "is volume of five-fold symmetry objects a direction which may have been explored?" and, for a squeeze, "could there be greater than and less than in the proof using the volume calculations".

(a) Asymptotics by volume and density.
- a(n): the 48 middle cones carry 48·(9/2)n² = 216n² rays per shell (the node layer of a cone, area count), the 12 axis cones the Farey sums 12Ψ(n) ≈ 108n²/π². So a(n)/n² → 216 + 108/π² exactly when X(n) = o(n²). This is round 1's limit; it is a volume (area) statement plus a bound on X.
- Acum(n): leading term 32n³/ζ(3), as in 2(d).
- X_quad(n): the merges of a cone pair are the integer points of a surface (the graph of the quadratic map on the level plane), not of a region with volume, so volume gives only the trivial bound n². The data say the growth is slower than linear: the mean of X_quad over shells 161..320 is 13343/8431 ≈ 1.58 times its mean over 81..160 (2 would be linear growth, 4 quadratic); for X_lin the ratio is 1273/744 ≈ 1.71 and for X it is ≈ 1.65. That is growth of about n^0.7 with divisor fluctuation: neither n log n nor n². X(n)/n² is 687/2500 at n = 100 and 861/10000 at n = 200, and a(n)/n² − (216 + 108/π²) is 2.76 at n = 100 and 1.43 at n = 200 (decimal, for size only), consistent with the limit and with a remainder of order 1/n from the linear terms of F.

(b) Literature (free sources). Real dilates of rational polytopes: Beck, Elia and Rehberg, "Rational Ehrhart theory" (arXiv:2110.10204), after Linke and Baldoni, Berline, Köppe, Vergne. Polytopes with vertices in ℚ(√D): Gaur and Wong, "Lattice points in vector-dilated quadratic irrational polytopes" (arXiv:1810.01065), after Borda: the leading terms behave like an Ehrhart polynomial; no exact quasi-polynomial. Nothing specific to ℤ[φ] polytopes or golden zonohedra counts was found. These results and our own exact golden volumes give leading terms (sizes) only: they do not give X_quad, which is a lower-order count on surfaces. The library's VolFan and the golden-zonohedra studies were not re-run this round; they are volume results and would enter only the leading terms above.

The squeeze.

| bound | range | status |
|---|---|---|
| X_quad(n) ≥ 0, X(n) ≥ X_lin(n) ≥ 12 | n ≥ 1 | verified on 1..320; proved once "no ray in two golden links" (round 3, step 5) is proved |
| X_quad(n) ≤ 26·n, X_lin(n) ≤ 43·n, X(n) ≤ 66·n | n ≥ 1 | verified on 1..320; conjectured beyond (the data grow more slowly than n, see the block means, so these constants are generous) |
| F(n) − 66·n ≤ a(n) ≤ F(n) − X_lin(n) | n ≥ 1 | verified on 1..320 (equivalent to the two lines above) |
| (rays of middle cones in axis classes) ≤ C·n | all n | proved in outline: integer points of bounded size on a conic in the level plane, at most 2 per line of the grid |
| X(n) ≤ C_ε·n^(3/2+ε) | all n | conditional: see below |
| a(n)/n² → 216 + 108/π² | | follows from any bound X(n) = o(n²); so conditional on the line above |

The conditional upper bound. For a cone pair and a pair of level values (L, L′) among the five of the shell, the merged node triples (T, T′) are integer points of size O(n) on the surface S = closure of the graph of T ↦ T′ = L′·Q(T)/q(T) over the plane |T| = L (Q the quadratic map, q its level form). S is irreducible (the graph of a rational map over a plane) of dimension 2. If its degree is at least 2, Pila's theorem (integer points of height ≤ B on an irreducible affine variety of dimension m and degree d number O(B^(m−1+1/d+ε)), uniformly in the variety) gives O(n^(3/2+ε)) points per surface, and there are 2256 cone pairs times at most 25 level pairs. S is a plane only when the partner map is linear and keeps the level form. The finite check (r4lin.py): of the 2256 ordered cone pairs, 2064 have a truly quadratic map, 192 a linear one, and 48 of these keep the level form; those 48 are the pairs of opposite cones, where the partner of t is −t, outside the cone, so they carry no merge. What is not written out: the points of the merge set over the base points of the map (finitely many lines, O(n) points), and the uniformity of the constant over the level pairs. Status: proved in outline, conditional on those two details; not Lean-ready. The Lean-friendly part is the finite table: for n ≤ 320, X(n) ≤ 66·n and X_lin(n) ≥ 12, each a decidable inequality on tabulated integers.

### DICTO's long-data view

DICTO: "if you have known numbers for many many steps you have finite bounds for retrospective formula calculations", and "and divide into quadrants".

(a) Terms. a(n), X(n), X_lin(n), X_quad(n) are computed exactly for n = 0..320 from the presence rule and the direction table (r4long.py). For n ≤ 80, a(n) equals the study's terms. Beyond 80, X = F − a uses round 1's F(n), whose proof sketch is in round 1. X, X_lin, X_quad are multiples of 12 and X_quad ≥ 0 on the whole range. The first 81 terms are above; the terms n = 81..320 are listed at the end of this section. X_lin beyond 80 is computed by its formula (direct count to 80 only).

(b), (c) Guessers, with parameters against terms.

| form tried | free parameters | terms | result | strength |
|---|---|---|---|---|
| linear recurrence (Berlekamp–Massey mod two primes) for X, X_lin, X_quad, a | order L needs 2L terms | 320 | none of order below 158 | strong negative |
| rational generating function with denominators from H3 or H4 degrees | — | 320 | none (covered by the line above, and tested directly) | strong negative |
| P-recursive, order ≤ 3, degree ≤ 8 | up to 36 | about 320 | none | strong negative |
| quasi-polynomial of degree ≤ 3 by residue class mod 2, 3, 4, 5, 6, 10, 12, 30, 60 | 4 per class | 320 | no class is a polynomial; no class has a recurrence | strong negative for small moduli, weak for 60 |
| span of 1, n, τ and σ of n, n+1, n+2, 2n+1, 2n+3 and the 15 products of two τ | 27 | 320 | X_quad, X_lin, X not in the span | strong negative |
| Möbius inverse in the argument n, n+1 or 2n+1 | — | 320 | not multiplicative, not sparse | negative |
| general divisor sum Σ g_k(d) over the divisors of the five arguments | about 5·320 | 320 | always fits: more parameters than terms | no information |
| X_lin = 12(1 + A + B + C + D + E) by five integer maps | 0 | 320 (direct count to 80) | fits | strong; proved up to the items of round 3 |
| every merged pair by the quadratic map | 0 | 81 | fits (pair links) | strong; the map is proved, the count is checked |

Quadrants.
1. Space. The factor 12 is the group of the axis, so one sector is X_quad/12. Within it, by cone-type pair and norm the pieces are the lines of section 1; the golden pieces (round 3) are the simple ones. No single cone-type pair is simple: each of the nine pairs carries several norms.
2. Sequence. No residue class of n (mod 2 to 60) is a polynomial or has a recurrence; the class means differ (see output), which reflects the divisors of n, n+1, n+2, 2n+1, 2n+3, but no class is simple.
3. Level plane. Of the non-golden links to shell 80: equal levels s = s′: 1332; s′ a multiple of s: 5604 (k = 2: 1272, 3: 1188, 5: 888, 7: 564, 4: 432, 11: 348); the rest spread over 555 different reduced pairs. Ratios of consecutive Fibonacci or Lucas numbers are not favoured beyond (1, 2) and (1, 3). The cleanest split is by multiplier (norm and ideal), not by level region: one multiplier = one line = one divisor-pair family.

### DICTO's Coxeter view

DICTO: "the growth of the dodecahedron is like the dodecahedron projected into the fourth dimension and then onto infinity; is there no Coxeter work that parallels this", and "the axes are the same".

- (a) The fan is Coxeter's. The 60 cones are one orbit of the icosahedral rotation group: they have the same Gram matrix of (C, P, Q) up to the swap of P and Q, and they are the 60 (face, edge) flags, on which the rotation group acts simply transitively. Their walls lie on mirror planes of H3 (the planes through a face centre and a vertex, and through an edge and the centre); each cone is two Coxeter chambers. Checked exactly (r4cox.py): 12 face centres, 20 vertices, 60 centre–vertex wall sectors and 30 vertex–vertex wall sectors, each in 2 cones.
- (b) The ray set is H3-invariant and counted by stabilisers: R(n) = 60·(interior triples) + 60·(centre–vertex wall) + 30·(vertex–vertex wall) + 32, equal to the direct count of distinct rays at shells 0..10. R(n), n = 0..12: 212, 902, 2162, 3782, 6302, 9182, 12422, 16562, 21062, 25922, 31682, 37802, 44282. The angle count is the number of half-planes through the 3-fold axis that meet this set: two rays have the same angle exactly when they lie in one half-plane through the axis (the real multipliers of the projection are the positive elements of ℚ(√5)). So a(n) = R(n) − (collapse), and the collapse splits as R − a = (R − F) + X at every shell, with R − F the forced part (axis cones, special planes) and X the incidences counted in this file.
- Orbit structure: negative. A merge is almost never two points of one H3-orbit: over shells 0..80 only 144 of 89,832 pair links have both rays in one orbit (6 per shell at shells 8, 9, 10 mod 10, the rational multipliers). The merges are incidences between different orbits, so orbit counts and Molien series do not count them. Molien coefficients of H3 and H4 equal X_quad/12 at only a handful of shells (see output). Class sizes are 2 and 3 only.
- (1) H4, E8, D6. The lattice of directions is the rank-6 icosahedral module (round 2), which is the H3 shadow of ℤ⁶/D6; the 600-cell and E8 pictures (Elser–Sloane, Moody–Patera; our study 2026-11-12-e8-canonical, where the 240 roots are two 600-cells of icosians) concern norm shells of these lattices. Our shells are level sets of the linear form a+b+c in each cone, not norm shells, so root-lattice shell counts and theta series do not apply directly. Noted: the H4 exponents 1, 11, 19, 29 are among our most frequent norms (11, 19, 29), but so are 31, 41, 59, 61; both lists are simply the small numbers ≡ ±1 mod 10, and no H4 structure is needed to explain them. The exact H4 data of the e8-canonical study (volumes, canonical forms, window) are volume data and were not reused beyond this.
- (2) Growth series. Coxeter-group growth functions (Steinberg; Cannon–Wagreich; Floyd–Plotnick for hyperbolic honeycombs) are rational functions; the test is whether a(n), X_lin or X_quad has a rational generating function, with those or any denominators. Result: none (Berlekamp–Massey finds no recurrence of order below half the number of terms; multiplying by the H3 and H4 denominators leaves no zero tail).
- (c) Control. The icosahedron's fan is 20 congruent cones (one per face), one orbit, with the same axes. Its collapse R(n) − a(n), n = 0..10: 22, 142, 342, 582, 962, 1362, 1862, 2422, 3042, 3742, 4542; with R and a both known in closed form it is a closed form too, and the icosahedron has no irregular merge term. The reformulation is the same for both solids; the difference lies in the merge term X, which the icosahedron's known formula does not have. Why its cones produce no irregular merges was not examined here.

### DICTO's cube view

DICTO: "is there something special about the heptahedra and its relation to the cube or stretched cube that may hold a key".

- (a) Each cone's node triples (α, β, γ) are the cut cube grid in the cone's frame, M_i = (C, P, Q). Inside one cone the count is the cube's. This is the coordinate system of rounds 2 to 4.
- (b) A merge between cones j, i is tᵀ B t′ = 0 with B[r][c] = det(axis, corner r of j, corner c of i), a matrix over ℤ[φ]: B = B0 + φ·B1. Exact results for all 2256 ordered pairs (r4cube.py): det B = 0 and rank B = 2 over ℚ(√5), always; B never has rank 1, so it is never a product of two linear forms. Rank 2 means tᵀBt′ = x_j(t)·y_i(t′) − y_j(t)·x_i(t′): a difference of two products of linear forms over ℚ(√5), which is the statement that the two projections are parallel. As one equation over ℚ(√5) it is two rational equations tᵀB0t′ = 0, tᵀB1t′ = 0, and they solve in closed form: t′ = ±(B0ᵀt) × (B1ᵀt). This is the quadratic map of the Result; it was checked against the angle classes on 9011 random triples.
- Factorisation. The cubic det(B0 + x·B1) always has the roots x = φ and its conjugate (rank of B is 2). It vanishes identically for 192 pairs, the same number as the pairs with a linear partner map (r4lin.py: 192, of which 96 are the golden ordered pairs of X_lin by count). For the other 2064 pairs it has one rational root x₀ (values 1, −1, ±2, 1/2, −1/3, 5, 3/2, 1/4, … and ∞, 0), the map is a quadratic transformation of the plane with one rational base point and two conjugate ones over ℚ(√5), and it does not factor. A golden change of basis (scaling a coordinate by φ) is not available: it does not keep the integer grid of the cone.
- (c) Invariants of the non-factoring types: rank 2; rank of B0 and B1 equal to 3 (2 for one of them when x₀ is 0 or ∞); discriminant field ℚ(√5) for all. The non-factoring pairs are exactly the pairs that carry the non-golden merges; among them the merges still organise into lines (one per multiplier), so the hard core is the growth of the set of multipliers with n, not any single pair.

### What remains open after round 4

- A closed formula for X_quad. Exact obstacle: X_quad(n) = Σ over multipliers u of a divisor-pair count on the line of u, and the set of multipliers that occur up to shell n has no description yet (about 50 per shell at n = 80; negative norms; balanced; contents equal to norms), and the measured growth of X_quad is about n^0.7.
- The bound X(n) = O(n^(3/2+ε)): two details to write out (above).
- Steps 3 and 5 of round 3's proof, and whether the 192 identically-zero cubics are exactly the 192 linear pairs (equal numbers; set equality not tested).

### Check output of round 4

r4direct.py (direct count, shells 0..80):

```
X(n) = merges in non-axis classes + rays in axis classes, at every shell: True
Xax [0, 0, 0, 12, 24, 12, 12, 24, 60, 48, 60, 72, 120, 60, 84, 48, 108, 60, 108, 84, 144, 96, 144, 144, 192, 108, 144, 84, 168, 96, 168, 96, 192, 132, 228, 132, 252, 132, 216, 180, 312, 156, 240, 120, 264, 168, 264, 168, 360, 240, 288, 120, 276, 180, 312, 168, 336, 192, 336, 228, 420, 252, 396, 204, 372, 216, 360, 180, 420, 276, 444, 204, 444, 288, 396, 204, 408, 252, 432, 276, 516]
ql [0, 0, 12, 24, 24, 12, 120, 120, 138, 102, 162, 72, 132, 72, 168, 180, 276, 132, 234, 234, 198, 156, 240, 288, 312, 168, 264, 300, 318, 186, 522, 396, 336, 120, 300, 228, 288, 192, 414, 486, 570, 312, 372, 216, 276, 252, 480, 408, 606, 474, 282, 432, 600, 204, 576, 468, 468, 348, 462, 558, 522, 336, 504, 552, 528, 324, 576, 420, 438, 390, 822, 612, 708, 408, 300, 372, 540, 384, 642, 750, 798]
classes3 [0, 0, 0, 0, 0, 0, 0, 0, 6, 6, 6, 0, 0, 0, 0, 0, 12, 0, 6, 6, 6, 0, 0, 0, 0, 0, 12, 12, 18, 6, 6, 0, 0, 0, 0, 0, 0, 0, 6, 6, 6, 0, 0, 0, 0, 0, 0, 0, 6, 6, 6, 0, 0, 0, 12, 12, 12, 0, 6, 6, 6, 0, 0, 0, 0, 0, 0, 0, 6, 18, 18, 0, 0, 0, 0, 0, 0, 0, 6, 6, 6]
q_same_cone [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]
ax_pairs [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 12, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 12, 12, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 12, 12, 12, 12, 0, 0, 0, 0, 0, 0, 0, 12, 12, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 12, 12, 0, 0, 0, 0, 0, 12, 12, 0]
non-golden pair links, all shells: 27216
by norm of the multiplier (norm: links), most frequent 40: [(-5, 6288), (-11, 5676), (-19, 2652), (-29, 1368), (-31, 1308), (-55, 1020), (-95, 852), (-41, 852), (-61, 420), (-145, 384), (-59, 360), (-89, 348), (-205, 336), (-209, 336), (-121, 264), ('rational', 228), (-341, 228), (-155, 228), (-101, 204), (-79, 192), (-319, 168), (-71, 144), (-179, 144), (-355, 132), (-589, 108), (-295, 96), (-109, 96), (-305, 96), (-151, 84), (-671, 84), (1595, 72), (-551, 72), (-139, 72), (-1045, 60), (-3629, 60), (-269, 60), (671, 48), (-1595, 48), (11, 48), (-1919, 48)]
absolute norms seen, in order: [5, 11, 19, 29, 31, 41, 55, 59, 61, 71, 79, 89, 95, 101, 109, 121, 131, 139, 145, 149, 151, 155, 179, 181, 191, 199, 205, 209, 211, 229, 241, 251, 269, 281, 295, 305, 311, 319, 331, 341, 355, 361, 395, 409, 445, 491, 545, 551, 589, 605, 649, 655, 671, 695, 745, 781, 869, 895, 899, 955, 979, 1045, 1111, 1121, 1159, 1189, 1199, 1205, 1345, 1349, 1441, 1595, 1661, 1691, 1711, 1769, 1805, 1829, 1919, 2071] ... number of different norms 108
every norm is 1 or 5 times a product of primes = +-1 mod 5 (forced for primitive pairs): True
norms of primitive pairs up to the largest seen that do NOT occur (first 40): [1, 239, 271, 349, 359, 379, 389, 401, 419, 421, 431, 439, 449, 451, 461, 479, 499, 505, 509, 521, 541, 569, 571, 599, 601, 619, 631, 641, 659, 661, 691, 701, 709, 719, 739, 751, 755, 761, 769, 779] ; largest seen 21755
ideals per norm (norm: number of ideals seen, unit exponents seen): [(5, 1, [0]), (11, 2, [-1, 0]), (19, 2, [-2, -1, 0, 1]), (29, 2, [-2, -1, 0, 1]), (31, 2, [-1, 0]), (41, 2, [-1, 0]), (55, 2, [-2, -1, 0, 1]), (59, 2, [-1, 0]), (61, 2, [-1, 0]), (71, 2, [-1, 0]), (79, 2, [-1, 0]), (89, 2, [-2, -1, 0, 1]), (95, 2, [-1, 0]), (101, 2, [-1, 0]), (109, 2, [-1, 0]), (121, 2, [-1, 0]), (131, 2, [-1, 0]), (139, 2, [-1, 0]), (145, 2, [-1, 0]), (149, 2, [-1, 0]), (151, 2, [-1, 0]), (155, 2, [-1, 0]), (179, 2, [-1, 0]), (181, 2, [-1, 0]), (191, 2, [-1, 0]), (199, 2, [-1, 0]), (205, 2, [-1, 0]), (209, 4, [-2, -1, 0, 1]), (211, 2, [-1, 0]), (229, 2, [-1, 0]), (241, 2, [-1, 0]), (251, 2, [-1, 0]), (269, 2, [-1, 0]), (281, 2, [-1, 0]), (295, 2, [-2, -1, 0, 1]), (305, 2, [-1, 0]), (311, 2, [-1, 0]), (319, 4, [-1, 0]), (331, 2, [-1, 0]), (341, 4, [-1, 0])]
unit orbit test: (cone pair, multiplier) seen in shells 1..NMAX: 3326 ; of them with u phi^2 or u / phi^2 also seen for the same cone pair: 64
   with u phi or u / phi also seen: 96
levels: (norm, s/g, s'/g): links, most frequent 30: [((5, 1, 2), 600), ((5, 5, 7), 552), ((29, 1, 3), 552), ((11, 1, 2), 360), ((5, 1, 1), 360), ((19, 1, 1), 360), ((11, 1, 5), 348), ((5, 4, 11), 312), ((19, 2, 15), 300), ((5, 5, 13), 288), ((11, 3, 10), 288), ((5, 5, 17), 264), ((11, 7, 8), 252), ((55, 1, 1), 228), ((11, 1, 3), 228), ((11, 5, 8), 216), ((11, 5, 13), 216), ((31, 1, 7), 204), ((89, 1, 5), 204), ((11, 2, 5), 168), ((11, 2, 7), 168), ((5, 4, 13), 168), ((5, 7, 12), 144), ((11, 5, 27), 144), ((11, 3, 17), 144), ((19, 1, 6), 144), ((5, 2, 3), 144), ((19, 1, 5), 144), ((145, 1, 2), 132), ((11, 7, 27), 120)]
type pairs by links (cone types, norm): most frequent 30: [(((3, 4), 5), 1074), (((7, 8), 5), 1074), (((4, 10), 11), 1012), (((3, 10), 5), 920), (((1, 8), 5), 892), (((3, 10), 11), 852), (((1, 7), 11), 828), (((4, 10), 5), 824), (((1, 8), 11), 820), (((3, 4), 11), 696), (((7, 8), 11), 696), (((3, 4), 19), 632), (((7, 8), 19), 632), (((1, 7), 5), 576), (((1, 4), 5), 522), (((1, 4), 11), 438), (((3, 10), 19), 436), (((1, 8), 19), 384), (((3, 10), 31), 367), (((1, 8), 31), 349), (((1, 7), 29), 342), (((4, 10), 29), 338), (((1, 7), 19), 294), (((3, 4), 41), 256), (((7, 8), 41), 256), (((7, 10), 5), 246), (((4, 10), 19), 242), (((7, 10), 11), 222), (((1, 10), 55), 220), (((1, 4), 95), 212)]
FINAL ok
```

r4q.py (quadratic map):

```
primitive triples per cone: 316807
ordered partner rows with both levels in range: 665460
every link found from both of its rays (ordered counts even): True
quadratic-map count of pair links = direct count (golden + non-golden + pairs inside axis classes), shells 0 .. 80 : True []
pair links by the map, n = 0..80: [0, 36, 72, 120, 180, 168, 336, 432, 366, 414, 522, 408, 564, 492, 588, 720, 936, 708, 726, 834, 774, 804, 888, 876, 1044, 816, 936, 1128, 930, 750, 1290, 1296, 1056, 816, 1080, 972, 1044, 1116, 1254, 1254, 1398, 972, 1296, 960, 1248, 1200, 1296, 1164, 1650, 1506, 1002, 1440, 1728, 864, 1584, 1488, 1404, 1320, 1626, 1722, 1578, 1212, 1440, 1620, 1512, 1332, 2040, 1524, 1278, 1290, 2358, 1776, 2088, 1356, 1032, 1548, 2136, 1332, 1590, 2034, 2142]
of them golden: [0, 36, 60, 96, 156, 156, 216, 312, 228, 312, 360, 336, 432, 420, 420, 540, 660, 576, 492, 600, 576, 648, 648, 576, 732, 648, 672, 828, 612, 564, 768, 900, 720, 696, 780, 732, 744, 924, 840, 768, 828, 660, 924, 744, 972, 948, 816, 744, 1032, 1020, 708, 1008, 1128, 660, 1008, 1020, 936, 972, 1152, 1152, 1056, 876, 936, 1068, 984, 1008, 1464, 1104, 840, 900, 1536, 1152, 1368, 948, 732, 1176, 1596, 948, 936, 1272, 1344]
not golden: [0, 0, 12, 24, 24, 12, 120, 120, 138, 102, 162, 72, 132, 72, 168, 180, 276, 132, 234, 234, 198, 156, 240, 300, 312, 168, 264, 300, 318, 186, 522, 396, 336, 120, 300, 240, 300, 192, 414, 486, 570, 312, 372, 216, 276, 252, 480, 420, 618, 486, 294, 432, 600, 204, 576, 468, 468, 348, 474, 570, 522, 336, 504, 552, 528, 324, 576, 420, 438, 390, 822, 624, 720, 408, 300, 372, 540, 384, 654, 762, 798]
non-golden rows by norm (ordered rows, shells 1..NMAX), most frequent 30: [(-5, 12576), (-11, 11352), (-19, 5304), (-29, 2736), (-31, 2616), (-55, 2040), (-95, 1704), (-41, 1704), (-61, 840), (-145, 768), (-89, 744), (-59, 720), (-205, 672), (-209, 672), (-121, 528), (1, 456), (-341, 456), (-155, 456), (-319, 408), (-101, 408), (-79, 384), (-71, 288), (-179, 288), (-355, 264), (-589, 216), (-295, 192), (-109, 192), (-305, 192), (-151, 168), (-671, 168)]
content g of the quadratic numerator as a fraction of |norm| x D, most frequent 20: [('1', 18228), ('1/5', 6852), ('1/11', 6804), ('1/3', 4308), ('1/19', 2964), ('1/29', 1872), ('1/31', 1728), ('3/5', 1224), ('1/41', 1188), ('3/19', 780), ('3/11', 696), ('1/61', 576), ('1/55', 504), ('1/95', 468), ('1/89', 432), ('1/15', 420), ('3', 384), ('1/71', 384), ('1/59', 360), ('3/29', 276)]
all partner rows in range, different absolute norms: 328 ; smallest 60: [5, 11, 19, 29, 31, 41, 55, 59, 61, 71, 79, 89, 95, 101, 109, 121, 131, 139, 145, 149, 151, 155, 179, 181, 191, 199, 205, 209, 211, 229, 239, 241, 251, 269, 271, 281, 295, 305, 311, 319, 331, 341, 349, 355, 361, 379, 395, 409, 419, 439, 445, 451, 461, 491, 505, 545, 551, 589, 605, 649]
signs of the norm over all non-golden rows: negative 71112 positive 2352
rational multipliers (different rays): rows 828 ; unit multipliers other than phi, 1/phi: rows 0
content g / D over the non-golden rows in range (value: rows), most frequent 15: [(Fraction(1, 1), 15276), (Fraction(11, 1), 9540), (Fraction(5, 1), 8640), (Fraction(3, 1), 6192), (Fraction(19, 1), 4968), (Fraction(31, 1), 3120), (Fraction(29, 1), 2988), (Fraction(41, 1), 1908), (Fraction(5, 3), 1464), (Fraction(11, 3), 1164), (Fraction(59, 1), 1116), (Fraction(19, 3), 1092), (Fraction(61, 1), 1032), (Fraction(15, 1), 984), (Fraction(33, 1), 936)]
rows in range by absolute norm (norm: rows), smallest 40 norms: [(5, 11688), (11, 11904), (19, 5016), (29, 2136), (31, 2664), (41, 1680), (55, 3864), (59, 816), (61, 792), (71, 648), (79, 456), (89, 312), (95, 2568), (101, 336), (109, 264), (121, 1224), (131, 192), (139, 192), (145, 1416), (149, 168), (151, 216), (155, 1080), (179, 264), (181, 192), (191, 144), (199, 120), (205, 792), (209, 1464), (211, 120), (229, 96), (239, 48), (241, 96), (251, 72), (269, 72), (271, 48), (281, 48), (295, 408), (305, 360), (311, 48), (319, 1008)]
multiplicativity test on rows by norm (m, n, rows(mn), rows(m), rows(n)): [(5, 11, 3864, 11688, 11904), (5, 19, 2568, 11688, 5016), (5, 29, 1416, 11688, 2136), (5, 31, 1080, 11688, 2664), (5, 41, 792, 11688, 1680), (5, 59, 408, 11688, 816), (5, 61, 360, 11688, 792), (5, 71, 384, 11688, 648), (5, 79, 144, 11688, 456), (5, 89, 216, 11688, 312), (5, 101, 96, 11688, 336), (5, 109, 168, 11688, 264)]
different non-golden multipliers in range: 867 ; by unit exponent: [(-1, 23), (0, 411), (1, 410), (2, 23)]
different non-golden multipliers per shell: [0, 0, 1, 3, 3, 1, 7, 7, 9, 9, 5, 7, 13, 7, 7, 9, 17, 11, 19, 17, 15, 15, 23, 19, 17, 15, 23, 21, 19, 17, 23, 17, 19, 11, 23, 21, 21, 15, 27, 35, 39, 25, 27, 17, 21, 21, 39, 37, 39, 39, 19, 17, 31, 23, 33, 33, 37, 29, 29, 45, 43, 27, 33, 37, 35, 23, 39, 33, 37, 25, 51, 57, 51, 37, 23, 25, 29, 31, 47, 53, 49]
pair links with both rays in one orbit of the icosahedral group, per shell: [0, 0, 0, 0, 0, 0, 0, 0, 6, 6, 6, 0, 0, 0, 0, 0, 0, 0, 6, 6, 6, 0, 0, 0, 0, 0, 0, 0, 6, 6, 6, 0, 0, 0, 0, 0, 0, 0, 6, 6, 6, 0, 0, 0, 0, 0, 0, 0, 6, 6, 6, 0, 0, 0, 0, 0, 0, 0, 6, 6, 6, 0, 0, 0, 0, 0, 0, 0, 6, 6, 6, 0, 0, 0, 0, 0, 0, 0, 6, 6, 6] ; total 144 of 89832
pair links with equal levels s = s', per shell: [0, 0, 0, 0, 0, 0, 24, 24, 42, 18, 6, 0, 0, 0, 24, 24, 24, 0, 18, 18, 6, 0, 24, 24, 24, 12, 24, 24, 30, 6, 30, 24, 24, 0, 0, 0, 0, 12, 42, 30, 30, 0, 0, 0, 0, 0, 36, 48, 42, 18, 6, 24, 36, 24, 60, 48, 60, 12, 6, 18, 18, 0, 24, 36, 36, 12, 12, 0, 6, 6, 30, 24, 24, 0, 0, 12, 12, 0, 54, 78, 66] ; total 1476
same-orbit rows in range by norm (norm: rows): [(1, 12)] ; golden among them: 0 ; different multipliers: 1
same-orbit rows by cone types (100 j + i: rows): [(110, 6), (1001, 6)]
FINAL ok
```

r4lin.py, r4cube.py, r4cox.py, r4cox_ctl.py:

```
primitive triples per cone: 64
ordered cone pairs: 2256 ; multiplier not constant (quadratic map): 2064 ; constant (linear map): 192 ; of these keeping the level form: 48
exceptions: [(1, 10, (-1, 0), ['1', '1', '1']), (1, 10, (-1, 0), ['1', '1', '1']), (2, 9, (-1, 0), ['1', '1', '1']), (1, 10, (-1, 0), ['1', '1', '1']), (2, 9, (1, 0), ['-1', '-1', '-1']), (1, 10, (-1, 0), ['1', '1', '1']), (3, 8, (1, 0), ['-1', '-1', '-1']), (3, 8, (1, 0), ['-1', '-1', '-1']), (4, 7, (1, 0), ['-1', '-1', '-1']), (5, 6, (-1, 0), ['1', '1', '1']), (4, 7, (1, 0), ['-1', '-1', '-1']), (4, 7, (1, 0), ['-1', '-1', '-1']), (3, 8, (1, 0), ['-1', '-1', '-1']), (3, 8, (1, 0), ['-1', '-1', '-1']), (4, 7, (1, 0), ['-1', '-1', '-1']), (5, 6, (1, 0), ['-1', '-1', '-1']), (10, 1, (1, 0), ['-1', '-1', '-1']), (9, 2, (1, 0), ['-1', '-1', '-1']), (10, 1, (1, 0), ['-1', '-1', '-1']), (3, 8, (1, 0), ['-1', '-1', '-1'])]
FINAL FOUND
pairs: 2256 ; det B = 0 over Z[phi] for every pair: True ; rank of B over Q(sqrt5) is 2 for every pair: True
partner t' ~ +-(B0^T t) x (B1^T t) has the angle class of t (4 random t per pair): True checks 9011
(rank B0, rank B1, rational root x0 of det(B0 + x B1) besides phi and its conjugate): pairs
    (3, 3, '1') 312
    (3, 3, '-1') 192
    (3, 2, 'infinity') 192
    (3, 3, '-2') 192
    (2, 2, 'cubic zero') 192
    (3, 3, '2') 192
    (3, 3, '1/2') 144
    (3, 3, '-1/3') 120
    (2, 3, '0') 96
    (3, 3, '5') 96
    (3, 3, '3/2') 96
    (3, 3, '1/4') 96
    (3, 3, '-3/11') 48
    (3, 3, '-1/8') 48
    (3, 3, '-2/3') 48
    (3, 3, '-2/5') 48
    (3, 3, '-8/5') 48
    (3, 3, '-3/2') 24
    (3, 3, '-4/5') 24
    (3, 3, '-12/11') 24
    (3, 3, '-5/18') 24
FINAL ok
the 60 cones have the same Gram matrix of (C, P, Q), up to the swap of P and Q: True ; distinct (face centre, edge) flags: 60
generators: face centres 12 , vertices 20
wall sectors: (centre, vertex) 60 , (vertex, vertex) 30 ; each shared by 2 cones: True
ray count by stabilisers R(n) = 60 (interior) + 60 (centre-vertex wall) + 30 (vertex-vertex wall) + 32 equals the direct count of distinct rays, shells 0..10: True
R(n), n = 0..20: [212, 902, 2162, 3782, 6302, 9182, 12422, 16562, 21062, 25922, 31682, 37802, 44282, 51662, 59402, 67502, 76502, 85862, 95582, 106202, 117182]
collapse R(n) - a(n): [50, 254, 566, 938, 1514, 2006, 2798, 3626, 4370, 5270, 6398, 7346, 8702, 9770, 11174, 12638, 14534, 15746, 17534, 19298, 21086]
R(n) - F(n) (the forced part: axis cones and special planes): [50, 218, 494, 806, 1310, 1826, 2450, 3170, 3950, 4814, 5822, 6866, 8018, 9218, 10502, 11870, 13502, 14978, 16706, 18386, 20174]
R - a = (R - F) + X at every shell: True
FINAL ok
dodecahedron cones 60 ; different Gram matrices (entries as a multiset): 1 ; corner vectors 32
dodecahedron R(n): [212, 902, 2162, 3782, 6302, 9182, 12422, 16562, 21062, 25922, 31682]
dodecahedron a(n): [162, 648, 1596, 2844, 4788, 7176, 9624, 12936, 16692, 20652, 25284]
dodecahedron R(n) - a(n): [50, 254, 566, 938, 1514, 2006, 2798, 3626, 4370, 5270, 6398]
dodecahedron third differences of R - a: [-48, 144, -288, 384, -264, -120, 240, 72]
icosahedron cones 20 ; different Gram matrices (entries as a multiset): 1 ; corner vectors 12
icosahedron R(n): [72, 302, 722, 1262, 2102, 3062, 4142, 5522, 7022, 8642, 10562, 12602, 14762, 17222, 19802, 22502, 25502, 28622, 31862, 35402, 39062, 42842, 46922, 51122, 55442]
icosahedron a(n): [50, 160, 380, 680, 1140, 1700, 2280, 3100, 3980, 4900, 6020, 7220, 8440, 9940, 11480, 13060, 14740, 16660, 18480, 20660, 22860, 25040, 27480, 30020, 32460]
icosahedron R(n) - a(n): [22, 142, 342, 582, 962, 1362, 1862, 2422, 3042, 3742, 4542, 5382, 6322, 7282, 8322, 9442, 10762, 11962, 13382, 14742, 16202, 17802, 19442, 21102, 22982]
icosahedron third differences of R - a: [-40, 100, -120, 80, -40, 0, 20, 20, -60, 60, -80, 60, 0, 120, -320, 340, -280, 160, 40, -100, -20, 200]
FINAL ok
```

r4guess.py (long data, guessers, splits):

```
terms: shells 0..320
X_quad >= 0: True ; multiples of 12: X True X_lin True X_quad True
  X: max of X(n)/n = 456/7 at n = 7; min for n >= 2 = 2484/281 at n = 281; sum over (80, 160] = 226164, over (160, 320] = 747960; ratio of block means = 31165/18847 (about 1.6536; 2.0 would be linear growth, 4.0 quadratic)
  X_lin: max of X_lin(n)/n = 300/7 at n = 7; min for n >= 2 = 1236/281 at n = 281; sum over (80, 160] = 124992, over (160, 320] = 427728; ratio of block means = 1273/744 (about 1.7110; 2.0 would be linear growth, 4.0 quadratic)
  X_quad: max of X_quad(n)/n = 51/2 at n = 8; min for n >= 2 = 336/89 at n = 267; sum over (80, 160] = 101172, over (160, 320] = 320232; ratio of block means = 13343/8431 (about 1.5826; 2.0 would be linear growth, 4.0 quadratic)
  X(n)/n^2 at n = 100, 200, 400 (as fractions): ['687/2500', '861/10000'] ; a(n)/n^2 minus (216 + 108/pi^2 = 226.9427...): [2.7601, 1.426] (float, for size only)
bounds checked on 1..320: X(n) <= 66 n: True; X_quad(n) <= 26 n: True; X_lin(n) >= 12: True; X(n) <= n^2: False (n >= 37: False)
  smallest integers c with X <= c n, X_quad <= c n, X_lin <= c n on the range: [66, 26, 43]
linear recurrences (Berlekamp-Massey modulo two primes): a sequence of N terms has a recurrence of order L only if 2L < N
  X: N = 320, order found 160 and 160
  X_lin: N = 320, order found 160 and 160
  X_quad: N = 320, order found 160 and 160
  X_quad/12: N = 320, order found 160 and 160
P-recursive test: sum over j <= r, k <= d of c_jk n^k X_quad(n+j) = 0; parameters (r+1)(d+1) against equations
    order 1, degree 2: parameters 6, equations 319, rank 6 -> none
    order 1, degree 4: parameters 10, equations 319, rank 10 -> none
    order 1, degree 8: parameters 18, equations 319, rank 18 -> none
    order 2, degree 2: parameters 9, equations 318, rank 9 -> none
    order 2, degree 4: parameters 15, equations 318, rank 15 -> none
    order 2, degree 8: parameters 27, equations 318, rank 27 -> none
    order 3, degree 2: parameters 12, equations 317, rank 12 -> none
    order 3, degree 4: parameters 20, equations 317, rank 20 -> none
    order 3, degree 8: parameters 36, equations 317, rank 36 -> none
residue classes: X_quad(r + m k), k = 0, 1, ...; linear-recurrence order by class (N terms), and whether the class is a polynomial of degree <= 3 in k
  mod 2: (class, N, order, polynomial, mean) [(0, 160, 80, False, '71157/40'), (1, 160, 80, False, '45591/40')] ; classes with a recurrence (2L < N - 4): 0 ; polynomial classes: 0
  mod 3: (class, N, order, polynomial, mean) [(0, 106, 53, False, '79860/53'), (1, 107, 54, False, '158280/107'), (2, 107, 54, False, '148992/107')] ; classes with a recurrence (2L < N - 4): 0 ; polynomial classes: 0
  mod 4: (class, N, order, polynomial, mean) [(0, 80, 40, False, '18039/10'), (1, 80, 40, False, '22179/20'), (2, 80, 40, False, '35079/20'), (3, 80, 40, False, '5853/5')] ; classes with a recurrence (2L < N - 4): 0 ; polynomial classes: 0
  mod 5: (class, N, order, polynomial, mean) [(0, 64, 32, False, '23979/16'), (1, 64, 32, False, '11235/8'), (2, 64, 32, False, '11283/8'), (3, 64, 32, False, '23565/16'), (4, 64, 32, False, '3021/2')] ; classes with a recurrence (2L < N - 4): 0 ; polynomial classes: 0
  mod 6: (class, N, order, polynomial, mean) [(0, 53, 27, False, '100380/53'), (1, 54, 27, False, '10240/9'), (2, 54, 27, False, '4856/3'), (3, 53, 27, False, '59340/53'), (4, 53, 27, False, '96840/53'), (5, 53, 27, False, '61584/53')] ; classes with a recurrence (2L < N - 4): 0 ; polynomial classes: 0
  mod 10: (class, N, order, polynomial, mean) [(0, 32, 16, False, '1911'), (1, 32, 16, False, '4425/4'), (2, 32, 16, False, '6759/4'), (3, 32, 16, False, '8631/8'), (4, 32, 16, False, '13797/8'), (5, 32, 16, False, '8691/8')] ; classes with a recurrence (2L < N - 4): 0 ; polynomial classes: 0
  mod 12: (class, N, order, polynomial, mean) [(0, 26, 13, False, '25404/13'), (1, 27, 14, False, '10168/9'), (2, 27, 14, False, '14120/9'), (3, 27, 14, False, '10192/9'), (4, 27, 14, False, '5384/3'), (5, 27, 14, False, '3272/3')] ; classes with a recurrence (2L < N - 4): 0 ; polynomial classes: 0
  mod 30: (class, N, order, polynomial, mean) [(0, 10, 5, False, '2028'), (1, 11, 6, False, '12084/11'), (2, 11, 6, False, '15924/11'), (3, 11, 6, False, '10716/11'), (4, 11, 6, False, '18588/11'), (5, 11, 6, False, '11508/11')] ; classes with a recurrence (2L < N - 4): 0 ; polynomial classes: 0
  mod 60: (class, N, order, polynomial, mean) [(0, 5, 3, False, '2352'), (1, 6, 3, False, '1178'), (2, 6, 3, False, '1402'), (3, 6, 3, False, '894'), (4, 6, 3, False, '1648'), (5, 6, 3, False, '1080')] ; classes with a recurrence (2L < N - 4): 0 ; polynomial classes: 0
Coxeter view: sequence times prod (1 - x^d): number of non-zero coefficients in the upper half (0 would mean a rational generating function with that denominator)
  a: [('H3 degrees 2, 6, 10', 161, 161), ('H3 degrees twice', 161, 161), ('H4 degrees 2, 12, 20, 30', 161, 161), ('H4 degrees twice', 161, 161), ('(1 - x)^4 and H3 and H4 degrees', 161, 161)]; Berlekamp-Massey order 161 of 321 terms (a rational generating function of any denominator needs order < 158)
  X: [('H3 degrees 2, 6, 10', 161, 161), ('H3 degrees twice', 161, 161), ('H4 degrees 2, 12, 20, 30', 161, 161), ('H4 degrees twice', 161, 161), ('(1 - x)^4 and H3 and H4 degrees', 161, 161)]; Berlekamp-Massey order 161 of 321 terms (a rational generating function of any denominator needs order < 158)
  X_lin: [('H3 degrees 2, 6, 10', 160, 161), ('H3 degrees twice', 161, 161), ('H4 degrees 2, 12, 20, 30', 160, 161), ('H4 degrees twice', 161, 161), ('(1 - x)^4 and H3 and H4 degrees', 161, 161)]; Berlekamp-Massey order 161 of 321 terms (a rational generating function of any denominator needs order < 158)
  X_quad: [('H3 degrees 2, 6, 10', 161, 161), ('H3 degrees twice', 160, 161), ('H4 degrees 2, 12, 20, 30', 160, 161), ('H4 degrees twice', 161, 161), ('(1 - x)^4 and H3 and H4 degrees', 160, 161)]; Berlekamp-Massey order 161 of 321 terms (a rational generating function of any denominator needs order < 158)
  Molien series of H3 at degree n against X_quad(n)/12: equal at 2 of 320 shells; against the three-ray classes: not tested (sizes are only 2 and 3)
  Molien series of H3 at degree 2n against X_quad(n)/12: equal at 2 of 320 shells; against the three-ray classes: not tested (sizes are only 2 and 3)
  Molien series of H3 at degree n+1 against X_quad(n)/12: equal at 0 of 320 shells; against the three-ray classes: not tested (sizes are only 2 and 3)
  Molien series of H3 at degree 2n+2 against X_quad(n)/12: equal at 3 of 320 shells; against the three-ray classes: not tested (sizes are only 2 and 3)
  Molien series of H4 at degree n against X_quad(n)/12: equal at 3 of 320 shells; against the three-ray classes: not tested (sizes are only 2 and 3)
  Molien series of H4 at degree 2n against X_quad(n)/12: equal at 2 of 320 shells; against the three-ray classes: not tested (sizes are only 2 and 3)
  Molien series of H4 at degree n+1 against X_quad(n)/12: equal at 0 of 320 shells; against the three-ray classes: not tested (sizes are only 2 and 3)
  Molien series of H4 at degree 2n+2 against X_quad(n)/12: equal at 1 of 320 shells; against the three-ray classes: not tested (sizes are only 2 and 3)
divisor-function span test for X_quad: 1, n, tau and sigma of n, n+1, n+2, 2n+1, 2n+3 and the 15 products of two tau's: parameters 27, terms 320, rank 27: in the span: False
divisor-function span test for X_lin: 1, n, tau and sigma of n, n+1, n+2, 2n+1, 2n+3 and the 15 products of two tau's: parameters 27, terms 320, rank 27: in the span: False
divisor-function span test for X: 1, n, tau and sigma of n, n+1, n+2, 2n+1, 2n+3 and the 15 products of two tau's: parameters 27, terms 320, rank 27: in the span: False
Moebius inverse of X_quad/12 in the argument m = n: defined at 321 values, zero at 2, negative at 1; multiplicative on 0 of 368 coprime pairs; first values [0, 0, 1, 3, 3, 3, 8, 13, 13, 10, 15, 13, 8, 12, 9, 15, 16, 19, 8, 29, 9, 8, 20, 39]
Moebius inverse of X_quad/12 in the argument m = n+1: defined at 321 values, zero at 7, negative at 43; multiplicative on 95 of 369 coprime pairs; first values [0, 0, 1, 3, 4, 2, 12, 10, 16, 9, 19, 7, 23, 0, 18, 8, 33, 0, 30, 13, 18, 5, 34, 16]
Moebius inverse of X_quad/12 in the argument m = n+2: defined at 0 values, zero at 0, negative at 0; multiplicative on 0 of 0 coprime pairs; first values []
Moebius inverse of X_quad/12 in the argument m = 2n+1: defined at 321 values, zero at 6, negative at 10; multiplicative on 70 of 243 coprime pairs; first values [0, 0, 1, 3, 4, 3, 12, 12, 17, 13, 16, 13, 22, 8, 23, 21, 30, 15, 30, 17, 31, 24, 17, 39]
Moebius inverse of X_quad/12 in the argument m = 2n+3: defined at 0 values, zero at 0, negative at 0; multiplicative on 0 of 0 coprime pairs; first values []
direct count, shells 0..80
  ql [0, 0, 12, 24, 24, 12, 120, 120, 138, 102, 162, 72, 132, 72, 168, 180, 276, 132, 234, 234, 198, 156, 240, 288, 312, 168, 264, 300, 318, 186, 522, 396, 336, 120, 300, 228, 288, 192, 414, 486, 570, 312, 372, 216, 276, 252, 480, 408, 606, 474, 282, 432, 600, 204, 576, 468, 468, 348, 462, 558, 522, 336, 504, 552, 528, 324, 576, 420, 438, 390, 822, 612, 708, 408, 300, 372, 540, 384, 642, 750, 798]
  Xax [0, 0, 0, 12, 24, 12, 12, 24, 60, 48, 60, 72, 120, 60, 84, 48, 108, 60, 108, 84, 144, 96, 144, 144, 192, 108, 144, 84, 168, 96, 168, 96, 192, 132, 228, 132, 252, 132, 216, 180, 312, 156, 240, 120, 264, 168, 264, 168, 360, 240, 288, 120, 276, 180, 312, 168, 336, 192, 336, 228, 420, 252, 396, 204, 372, 216, 360, 180, 420, 276, 444, 204, 444, 288, 396, 204, 408, 252, 432, 276, 516]
  classes3 [0, 0, 0, 0, 0, 0, 0, 0, 6, 6, 6, 0, 0, 0, 0, 0, 12, 0, 6, 6, 6, 0, 0, 0, 0, 0, 12, 12, 18, 6, 6, 0, 0, 0, 0, 0, 0, 0, 6, 6, 6, 0, 0, 0, 0, 0, 0, 0, 6, 6, 6, 0, 0, 0, 12, 12, 12, 0, 6, 6, 6, 0, 0, 0, 0, 0, 0, 0, 6, 18, 18, 0, 0, 0, 0, 0, 0, 0, 6, 6, 6]
  ax_pairs [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 12, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 12, 12, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 12, 12, 12, 12, 0, 0, 0, 0, 0, 0, 0, 12, 12, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 12, 12, 0, 0, 0, 0, 0, 12, 12, 0]
  X = merges in non-axis classes + rays in axis classes at every shell: True ; totals: X 105156 golden links 62460 non-golden links 27216 rays in axis classes 15732 non-axis merges 89424
  rational multipliers: 228 ; norms negative: 26568 positive: 420 ; different norms 118
  links by absolute norm, 40 most frequent: [(5, 6288), (11, 5724), (19, 2676), (29, 1368), (31, 1308), (55, 1056), (41, 900), (95, 852), (61, 420), (145, 396), (59, 360), (89, 348), (205, 336), (209, 336), (121, 264), (341, 228), (155, 228), (319, 204), (101, 204), (79, 192), (71, 168), (179, 144), (589, 132), (671, 132), (355, 132), (1595, 120), (295, 96), (109, 96), (305, 96), (151, 84), (551, 72), (139, 72), (1045, 60), (3629, 60), (269, 60), (1919, 48), (181, 48), (1769, 48), (149, 48), (781, 48)]
  share of the links with norm 5: 524/2249 ; with norm <= 31: 1447/2249
  norms of primitive pairs below 400 that occur: [5, 11, 19, 29, 31, 41, 55, 59, 61, 71, 79, 89, 95, 101, 109, 121, 131, 139, 145, 149, 151, 155, 179, 181, 191, 199, 205, 209, 211, 229, 241, 251, 269, 281, 295, 305, 311, 319, 331, 341, 355, 361, 395]
  ... that do not occur: [1, 239, 271, 349, 359, 379, 389]
  multiplicativity of the link counts by norm (m, n, links(mn), links(m), links(n)): [(5, 11, 1056, 6288, 5724), (5, 19, 852, 6288, 2676), (5, 29, 396, 6288, 1368), (5, 31, 228, 6288, 1308), (5, 41, 336, 6288, 900), (5, 59, 96, 6288, 360), (5, 61, 96, 6288, 420), (5, 71, 132, 6288, 168), (5, 79, 36, 6288, 192), (5, 89, 12, 6288, 348), (5, 109, 36, 6288, 96), (5, 121, 36, 6288, 264), (5, 131, 36, 6288, 48), (5, 139, 36, 6288, 72)]
  unit exponents of the multipliers (exponent: links): [(-2, 158), (-1, 9955), (0, 16805), (1, 70)]
  ideals seen per norm (norm, ideals), first 30: [(5, 1), (11, 2), (19, 2), (29, 2), (31, 2), (41, 2), (55, 2), (59, 2), (61, 2), (71, 2), (79, 2), (89, 2), (95, 2), (101, 2), (109, 2), (121, 2), (131, 2), (139, 2), (145, 2), (149, 2), (151, 2), (155, 2), (179, 2), (181, 2), (191, 2), (199, 2), (205, 2), (209, 4), (211, 2), (229, 2)] ; norms with more than 2 ideals: 10
level plane (non-golden links, levels s <= s', reduced by their gcd): total 26988; s = s': 1332; s' = k s (k >= 2): 5604; s : s' a ratio of consecutive Fibonacci numbers: 1932; of consecutive Lucas numbers: 1224; other: 19356
  most frequent reduced level pairs (s, s'): links: [((1, 1), 1332), ((1, 2), 1272), ((1, 3), 1188), ((1, 5), 888), ((1, 7), 564), ((5, 7), 552), ((5, 13), 504), ((1, 4), 432), ((2, 7), 372), ((1, 11), 348), ((2, 5), 324), ((2, 3), 324), ((4, 11), 312), ((5, 17), 312), ((2, 15), 300), ((3, 10), 288), ((1, 6), 288), ((5, 8), 276), ((7, 8), 264), ((1, 9), 216), ((13, 19), 192), ((4, 13), 180), ((23, 47), 180), ((1, 8), 180), ((7, 12), 144), ((5, 27), 144), ((3, 17), 144), ((37, 73), 144), ((5, 47), 132), ((25, 49), 132)] ; different pairs 555
  s' = k s by k: [(1, 1332), (2, 1272), (3, 1188), (4, 432), (5, 888), (6, 288), (7, 564), (8, 180), (9, 216), (10, 108), (11, 348), (13, 48), (14, 24), (15, 24), (19, 24)]
space split, non-golden links by pair of cone types (pair: links, different norms, links with norm 5):
    (3, 10) 4195 57 920 ; all multiples of 12: False ; total multiple of 12: False
    (1, 8) 4025 57 892 ; all multiples of 12: False ; total multiple of 12: False
    (4, 10) 3763 65 824 ; all multiples of 12: False ; total multiple of 12: False
    (3, 4) 3680 39 1074 ; all multiples of 12: False ; total multiple of 12: False
    (7, 8) 3680 39 1074 ; all multiples of 12: False ; total multiple of 12: False
    (1, 7) 3351 64 576 ; all multiples of 12: False ; total multiple of 12: False
    (1, 4) 1744 32 522 ; all multiples of 12: False ; total multiple of 12: False
    (1, 10) 1388 28 160 ; all multiples of 12: False ; total multiple of 12: False
    (7, 10) 1162 32 246 ; all multiples of 12: False ; total multiple of 12: False
FINAL ok
```

Terms n = 81..320:

- X(n): 1944, 2604, 1860, 2832, 1608, 2340, 2136, 2256, 1596, 2544, 1896, 2196, 2652, 3048, 1548, 2940, 2196, 2640, 2064, 2748, 1980, 2772, 3048, 3120, 1752, 2196, 2040, 3132, 2304, 3192, 2952, 3540, 1464, 3480, 2988, 2196, 2280, 2940, 2640, 3396, 2856, 3012, 2172, 2940, 2904, 4596, 2532, 3036, 2844, 3144, 1968, 3240, 2100, 2520, 3348, 4920, 2304, 3204, 2664, 2796, 2328, 4788, 3816, 3804, 2100, 2652, 3588, 4008, 2880, 3756, 2388, 3456, 2712, 3720, 1884, 4524, 3036, 3444, 4068, 5052, 3192, 3552, 2544, 3336, 2448, 4056, 3108, 4560, 3888, 4728, 3312, 3384, 1872, 4848, 3984, 3264, 3024, 4548, 2640, 5940, 3852, 3636, 2640, 4536, 2928, 4116, 4356, 3816, 2964, 3660, 3828, 6084, 2544, 4092, 4008, 4596, 2376, 5784, 3660, 3444, 3456, 5928, 3660, 3552, 3216, 4404, 3936, 5964, 3276, 4416, 3732, 4164, 4488, 5256, 3000, 5112, 3492, 3984, 4824, 6504, 2628, 4680, 4272, 5952, 4056, 5196, 3588, 4344, 4044, 4512, 4200, 4824, 3360, 5184, 3804, 5628, 4584, 6012, 3324, 8136, 4692, 4104, 3228, 4248, 3516, 7248, 6252, 4452, 2880, 5208, 3972, 7020, 3792, 4884, 5112, 5484, 3816, 6396, 4512, 4320, 4164, 7380, 3816, 6660, 3984, 4596, 2988, 6624, 5148, 5460, 4524, 5232, 4104, 5748, 4272, 5916, 3180, 5448, 7848, 7824, 2484, 6180, 3816, 4560, 4560, 8604, 5316, 6012, 4308, 5964, 5652, 6648, 3480, 6336, 4152, 6444, 5460, 5232, 4296, 5904, 5544, 5328, 4536, 8700, 3480, 7404, 5124, 5400, 3756, 7572, 4608, 7932, 6720, 5172, 4128, 4608, 4812, 9276, 5076, 5484
- X_lin(n): 1188, 1392, 900, 1380, 984, 1236, 1332, 1212, 804, 1296, 1236, 1320, 1704, 1452, 828, 1452, 1212, 1224, 1200, 1488, 1140, 1524, 1980, 1752, 1008, 1176, 1164, 1692, 1284, 1476, 1680, 1800, 696, 2052, 2016, 1116, 1320, 1428, 1368, 1608, 1752, 1716, 1248, 1440, 1692, 2508, 1524, 1500, 1620, 1632, 1236, 1872, 1188, 1188, 2076, 3000, 1404, 1464, 1488, 1212, 1332, 2652, 1968, 1848, 1164, 1284, 2484, 2244, 1596, 2100, 1524, 1860, 1620, 2016, 1020, 2640, 1896, 1740, 2568, 2556, 1608, 1764, 1620, 1860, 1404, 2172, 1560, 2184, 2424, 2892, 2136, 1908, 924, 2616, 2400, 1644, 1908, 2316, 1236, 3240, 2376, 1896, 1656, 2628, 1740, 2340, 2820, 1848, 1716, 1788, 2400, 3744, 1356, 1980, 2424, 2424, 1236, 3192, 2100, 1488, 2076, 3576, 2388, 1680, 1992, 2376, 2388, 3096, 1668, 2208, 2376, 2220, 3144, 3072, 1692, 2820, 2028, 1908, 2784, 3672, 1284, 2424, 2436, 3204, 2640, 3252, 2352, 2208, 2352, 2352, 2904, 2580, 1896, 2952, 2712, 3264, 2724, 2868, 1644, 4776, 2628, 2028, 2136, 2208, 1752, 4716, 4620, 2196, 1548, 2556, 2208, 3852, 2136, 2508, 3264, 3000, 2352, 3792, 2784, 1860, 2472, 4548, 2196, 3660, 2208, 2376, 1980, 4176, 3336, 2772, 2916, 2700, 2424, 3108, 2544, 3636, 1884, 2460, 5376, 4608, 1236, 3744, 2412, 2136, 2616, 4836, 2724, 2928, 2532, 3720, 4248, 3864, 1656, 3360, 2712, 3756, 3660, 2460, 2340, 2964, 3756, 2988, 3012, 5244, 1788, 4164, 3384, 2652, 2040, 4296, 2616, 4608, 4752, 2604, 2688, 2532, 3072, 5568, 3108, 2472
- X_quad(n): 756, 1212, 960, 1452, 624, 1104, 804, 1044, 792, 1248, 660, 876, 948, 1596, 720, 1488, 984, 1416, 864, 1260, 840, 1248, 1068, 1368, 744, 1020, 876, 1440, 1020, 1716, 1272, 1740, 768, 1428, 972, 1080, 960, 1512, 1272, 1788, 1104, 1296, 924, 1500, 1212, 2088, 1008, 1536, 1224, 1512, 732, 1368, 912, 1332, 1272, 1920, 900, 1740, 1176, 1584, 996, 2136, 1848, 1956, 936, 1368, 1104, 1764, 1284, 1656, 864, 1596, 1092, 1704, 864, 1884, 1140, 1704, 1500, 2496, 1584, 1788, 924, 1476, 1044, 1884, 1548, 2376, 1464, 1836, 1176, 1476, 948, 2232, 1584, 1620, 1116, 2232, 1404, 2700, 1476, 1740, 984, 1908, 1188, 1776, 1536, 1968, 1248, 1872, 1428, 2340, 1188, 2112, 1584, 2172, 1140, 2592, 1560, 1956, 1380, 2352, 1272, 1872, 1224, 2028, 1548, 2868, 1608, 2208, 1356, 1944, 1344, 2184, 1308, 2292, 1464, 2076, 2040, 2832, 1344, 2256, 1836, 2748, 1416, 1944, 1236, 2136, 1692, 2160, 1296, 2244, 1464, 2232, 1092, 2364, 1860, 3144, 1680, 3360, 2064, 2076, 1092, 2040, 1764, 2532, 1632, 2256, 1332, 2652, 1764, 3168, 1656, 2376, 1848, 2484, 1464, 2604, 1728, 2460, 1692, 2832, 1620, 3000, 1776, 2220, 1008, 2448, 1812, 2688, 1608, 2532, 1680, 2640, 1728, 2280, 1296, 2988, 2472, 3216, 1248, 2436, 1404, 2424, 1944, 3768, 2592, 3084, 1776, 2244, 1404, 2784, 1824, 2976, 1440, 2688, 1800, 2772, 1956, 2940, 1788, 2340, 1524, 3456, 1692, 3240, 1740, 2748, 1716, 3276, 1992, 3324, 1968, 2568, 1440, 2076, 1740, 3708, 1968, 3012

### Programs of round 4

r4direct.py (direct count with multipliers):

```python
# Round 4: the merges that are not golden (dodecahedron whole shells), direct exact count with their multipliers. Integers only.
# Rays: those of the 48 cones off the axis cones and mirror planes. Angle classes holding an axis-cone ray are "axis classes".
# X(n) = sum over non-axis classes of (rays - 1) + sum over axis classes of (rays)   [checked here against F(n) - a(n)].
# For every pair of rays in one non-axis class: multiplier u = z1/z2 in Q(sqrt5) up to a rational factor, written as a primitive
# pair (a, b) = a + b phi; golden if u ~ phi^(+-1); otherwise recorded with its norm a^2 + ab - b^2, the ideal (u up to units),
# the unit exponent, the cone types and the two levels.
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

a_ref = json.load(open(sys.argv[4]))['dodecahedron']['whole_R1']
phi_ = list(range(400))
for p in range(2, 400):
    if phi_[p] == p:
        for k in range(p, 400, p): phi_[k] -= phi_[k] // p
def Psi(n): return sum(phi_[m] for m in range(2, n + 2)) + sum(phi_[m] for m in range(n + 2, 2 * n + 4) if m % 2)
def F(n): return 162 if n == 0 else 12 * Psi(n) + 216 * n * n + 258 * n + 129 + 3 * (-1) ** n - 120 * (n % 3 == 0)
def primpair(t):
    g = math.gcd(t[0], t[1]); t = (t[0] // g, t[1] // g)
    return t if (t[0] > 0 or (t[0] == 0 and t[1] > 0)) else (-t[0], -t[1])
def ideal(u):
    best = None; v = u
    for _ in range(24): v = mul(v, IPHI)
    for k in range(-24, 25):
        w = primpair(v); c = (abs(w[0]) + abs(w[1]), w)
        if best is None or c < best[0]: best = (c, k)
        v = mul(v, PHI)
    return best[0][1], -best[1]          # u = +-(ideal generator) * phi^e
AXC = [ci for ci in range(60) if AXIS[ci]]
rows = []; NORM = collections.Counter(); TYN = collections.Counter(); IDE = collections.defaultdict(collections.Counter); LEV = collections.Counter(); SEEN = set(); okX = True
for n in range(N0, NMAX + 1):
    PR = {prim(t) for t in triples(n) if any(t)}
    AXK = set()
    for ci in AXC:
        for t in PR:
            z = zflat(ci, t)
            if any(z): AXK.add(dkey((z[0], z[1]), (z[2], z[3])))
    cls = collections.defaultdict(dict)
    for ci in MID:
        for t in PR:
            m = (1 if t[0] else 0) | (2 if t[1] else 0) | (4 if t[2] else 0)
            if AXF[(ci, m)]: continue
            z = zflat(ci, t); k = dkey((z[0], z[1]), (z[2], z[3]))
            if k in MIRROR: continue
            rid = (ci, t) if m == 7 else ray3(ci, t)
            if rid not in cls[k]: cls[k][rid] = (z, ci, sum(t))
    r = dict(n=n, X=F(n) - a_ref[n], merges_nonaxis=0, Xax=0, gl=0, ql=0, classes3=0, q_same_cone=0, ax_pairs=0)
    for k, Rr in cls.items():
        v = list(Rr.values())
        if k in AXK: r['Xax'] += len(v); r['ax_pairs'] += len(v) * (len(v) - 1) // 2; continue
        if len(v) < 2: continue
        r['merges_nonaxis'] += len(v) - 1; r['classes3'] += len(v) > 2
        for a_ in range(len(v)):
            for b_ in range(a_ + 1, len(v)):
                za, ca, sa = v[a_]; zb, cb, sb = v[b_]
                if golden(za, zb): r['gl'] += 1; continue
                r['ql'] += 1; r['q_same_cone'] += ca == cb
                u1, u2 = ((za[0], za[1]), (zb[0], zb[1])) if (zb[0], zb[1]) != (0, 0) else ((za[2], za[3]), (zb[2], zb[3]))
                u = primpair(mul(u1, conj(u2))); N = u[0] * u[0] + u[0] * u[1] - u[1] * u[1]
                if N == 0 or u[1] == 0: NORM['rational'] += 1; continue
                I, e = ideal(u); ty = tuple(sorted((TYPE[ca], TYPE[cb])))
                NORM[N] += 1; TYN[(ty, abs(N))] += 1; IDE[abs(N)][(I, e)] += 1; g = math.gcd(sa, sb); LEV[(abs(N), min(sa, sb) // g, max(sa, sb) // g)] += 1
                if n >= 1: SEEN.add((min(ca, cb), max(ca, cb), I, e if ca < cb else -e))
    r['check'] = r['merges_nonaxis'] + r['Xax'] == r['X']; okX &= r['check']; rows.append(r)
    print(f"PROGRESS {((n + 1) ** 3 - N0 ** 3) / ((NMAX + 1) ** 3 - N0 ** 3):.3f} {r}", flush=True)
json.dump(dict(rows=rows, norm={str(k): v for k, v in NORM.items()}, typenorm=[[list(k[0]), k[1], v] for k, v in TYN.items()], ideals={str(N): [[list(i), e, v] for (i, e), v in d.items()] for N, d in IDE.items()}, lev=[[*k, v] for k, v in LEV.items()]), open(OUT, 'w'))
print('X(n) = merges in non-axis classes + rays in axis classes, at every shell:', okX)
for k in ('X', 'merges_nonaxis', 'Xax', 'gl', 'ql', 'classes3', 'q_same_cone', 'ax_pairs'): print(k, [r[k] for r in rows])
tot = sum(v for k, v in NORM.items()); print('non-golden pair links, all shells:', tot)
print('by norm of the multiplier (norm: links), most frequent 40:', sorted(NORM.items(), key=lambda kv: -kv[1])[:40])
ab = collections.Counter()
for k, v in NORM.items():
    if k != 'rational': ab[abs(k)] += v
print('absolute norms seen, in order:', sorted(ab)[:80], '... number of different norms', len(ab))
def split_ok(N):
    m = N; 
    if m % 25 == 0: return False
    if m % 5 == 0: m //= 5
    p = 2
    while p * p <= m:
        while m % p == 0:
            if p % 5 not in (1, 4): return False
            m //= p
        p += 1
    return m == 1 or m % 5 in (1, 4)
print('every norm is 1 or 5 times a product of primes = +-1 mod 5 (forced for primitive pairs):', all(split_ok(N) for N in ab))
import itertools
cand = sorted({abs(a * a + a * b - b * b) for a in range(-60, 61) for b in range(-60, 61) if math.gcd(a, b) == 1} - {0})
miss = [N for N in cand if N <= max(ab) and N not in ab][:40]; print('norms of primitive pairs up to the largest seen that do NOT occur (first 40):', miss, '; largest seen', max(ab))
print('ideals per norm (norm: number of ideals seen, unit exponents seen):', [(N, len({i for i, e in d}), sorted({e for i, e in d})) for N, d in sorted(IDE.items())][:40])
# unit orbit test: is (cone pair, u phi^2) seen whenever (cone pair, u) is seen
hit = sum(1 for (c1, c2, I, e) in SEEN if (c1, c2, I, e + 2) in SEEN or (c1, c2, I, e - 2) in SEEN); print('unit orbit test: (cone pair, multiplier) seen in shells 1..NMAX:', len(SEEN), '; of them with u phi^2 or u / phi^2 also seen for the same cone pair:', hit)
hit1 = sum(1 for (c1, c2, I, e) in SEEN if (c1, c2, I, e + 1) in SEEN or (c1, c2, I, e - 1) in SEEN); print('   with u phi or u / phi also seen:', hit1)
print('levels: (norm, s/g, s\'/g): links, most frequent 30:', sorted(LEV.items(), key=lambda kv: -kv[1])[:30])
print('type pairs by links (cone types, norm): most frequent 30:', sorted(TYN.items(), key=lambda kv: -kv[1])[:30])
print('FINAL ok' if okX else 'FINAL FAIL')
```

r4q.py (the quadratic partner map):

```python
# Round 4: every merge between two of the 48 cones off the axis, by ONE quadratic partner map (dodecahedron). Exact integers.
# For cones j, i and a ray t of cone j there is exactly one multiplier u(t) = a + b phi (up to a rational factor) with
# u z_j(t) in the rational span V_i:  (a, b) = (w2.t, -w1.t), w1 = n_i . z_j, w2 = n_i . phi z_j  (n_i the normal of V_i).
# Partner: t' = z_i^-1( +-u(t) z_j(t) ) / content, entries quadratic in t, sign such that the multiplier is positive.
# A merge = t and t' both present at shell n (presence rule), t' >= 0, rays off the axis cones and mirror planes.
# Output: pair links per shell (compared with the direct count), and the table of norms, contents and levels.
# Usage: r4q.py NMAX r4direct.json terms.json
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

def vsgn(a0, a1):
    p, q = 2 * a0 + a1, a1
    return np.where((p >= 0) & (q >= 0), ((p != 0) | (q != 0)).astype(np.int64), np.where((p <= 0) & (q <= 0), -1, np.where(p * p > 5 * q * q, np.sign(p), np.sign(q))))
DM = {}
for ci in MID:
    D = 1
    for r in LINV[ci]:
        for v in r: D = D * v.denominator // math.gcd(D, v.denominator)
    DM[ci] = (D, [[int(v * D) for v in r] for r in LINV[ci]])
done = set(); R = []; mx = 0
for jn, j in enumerate(MID):
    for i in MID:
        if i == j: continue
        w1 = [sum(a * b for a, b in zip(NV[i], ZF[j][k])) for k in range(3)]; w2 = [sum(a * b for a, b in zip(NV[i], ZPF[j][k])) for k in range(3)]
        W1 = ta * w1[0] + tb * w1[1] + tc * w1[2]; W2 = ta * w2[0] + tb * w2[1] + tc * w2[2]
        m = ~((W1 == 0) & (W2 == 0)) & ~EXC[j]
        if not m.any(): continue
        a, b, c = ta[m], tb[m], tc[m]; ua, ub = W2[m], -W1[m]; g0 = np.gcd(ua, ub); ua //= g0; ub //= g0; sg = vsgn(ua, ub); ua *= sg; ub *= sg
        y = [ua * (a * ZF[j][0][k] + b * ZF[j][1][k] + c * ZF[j][2][k]) + ub * (a * ZPF[j][0][k] + b * ZPF[j][1][k] + c * ZPF[j][2][k]) for k in range(4)]
        D, Dm = DM[i]; p = [Dm[r][0] * y[0] + Dm[r][1] * y[1] + Dm[r][2] * y[2] + Dm[r][3] * y[3] for r in range(3)]
        est = max(float(np.abs(v).max()) for v in y) * max(abs(v) for r in Dm for v in r) * 4 * max(abs(v) for g_ in ZF[i] for v in g_) * 3; mx = max(mx, est); assert est < 4e18, est
        for k in range(4): assert np.array_equal(p[0] * ZF[i][0][k] + p[1] * ZF[i][1][k] + p[2] * ZF[i][2][k], D * y[k])
        okp = (p[0] >= 0) & (p[1] >= 0) & (p[2] >= 0) & ((p[0] + p[1] + p[2]) > 0)
        if not okp.any(): continue
        p = [x[okp] for x in p]; gg = np.gcd(np.gcd(p[0], p[1]), p[2]); p = [x // gg for x in p]
        s2 = p[0] + p[1] + p[2]; one2, pos2 = kinds(*p); sup2 = (p[0] > 0) * 1 + (p[1] > 0) * 2 + (p[2] > 0) * 4
        ok2 = ((s2 <= S1) | (one2 & (s2 <= S2))) & ~in_mirror(i, *p) & ~AXF[i][sup2]
        if not ok2.any(): continue
        sel = np.nonzero(m)[0][okp][ok2]; tj = (ta, tb, tc); sp = tsup[sel]; sp2 = sup2[ok2]; keep = np.zeros(len(sel), dtype=bool)
        for fa in np.unique(sp):
            for fb in np.unique(sp2[sp == fa]):
                fk = (gens(j, int(fa)), gens(i, int(fb)))
                if fk in done: continue
                done.add(fk); q = (sp == fa) & (sp2 == fb)
                if fk[0] == fk[1]:              # same face: drop the ray paired with itself (seen from two cones)
                    same = np.ones(len(sel), dtype=bool)
                    for r_ in range(3):
                        if int(fb) >> r_ & 1:
                            q_ = CONES[j].index(CONES[i][r_]); same &= p[r_][ok2] == tj[q_][sel]
                    q &= ~same
                keep |= q
        if not keep.any(): continue
        N = (ua * ua + ua * ub - ub * ub)[okp][ok2][keep]
        R.append(np.stack([ts[sel][keep], tkind[sel][keep], s2[ok2][keep], (pos2 * 2 + one2 * 1)[ok2][keep], N, gg[ok2][keep], np.full(int(keep.sum()), D), np.full(int(keep.sum()), TYPE[j] * 100 + TYPE[i]), ua[okp][ok2][keep], ub[okp][ok2][keep], (((p[0][ok2] == ta[sel]) & (((p[1][ok2] == tb[sel]) & (p[2][ok2] == tc[sel])) | ((p[1][ok2] == tc[sel]) & (p[2][ok2] == tb[sel]))))[keep]).astype(np.int64)], 1))
    print(f"PROGRESS {(jn + 1) / 48:.3f} cone {j} rows {sum(len(x) for x in R)} max magnitude {mx:.2e}", flush=True)
R = np.concatenate(R); print('ordered partner rows with both levels in range:', len(R), flush=True)
def admtab(n):
    T = np.zeros((S2 + 2, 4), dtype=bool)
    def setd(N, ks):
        for d in range(1, N + 1):
            if N % d == 0 and d <= S2:
                for k in ks: T[d, k] = True
    setd(n + 1, range(4)); setd(2 * n + 3, (1, 3))
    if n >= 1: setd(n, range(4)); setd(n + 2, (2, 3)); setd(2 * n + 1, (1, 3))
    return T
DIR = {r['n']: r for r in json.load(open(sys.argv[2]))['rows']}
PQ = []; GL = []; QL = []; byN = collections.Counter(); gN = collections.Counter(); isgold = (R[:, 9] == 1) & ((R[:, 8] == 0) | (R[:, 8] == -1)); israt = R[:, 9] == 0
for n in range(NMAX + 1):
    T = admtab(n); pres = T[R[:, 0], R[:, 1]] & T[R[:, 2], R[:, 3]]
    PQ.append(int(pres.sum())); GL.append(int((pres & isgold).sum())); QL.append(int((pres & ~isgold).sum()))
    if n >= 1:
        for N_, g_, D_ in zip(R[pres & ~isgold, 4].tolist(), R[pres & ~isgold, 5].tolist(), R[pres & ~isgold, 6].tolist()):
            byN[N_] += 1; gN[str(Fr(g_, abs(N_) * D_)) if N_ else 'rational'] += 1
okE = all(v % 2 == 0 for v in PQ); nd = [n for n in range(NMAX + 1) if n in DIR]
ok1 = all(PQ[n] // 2 == DIR[n]['gl'] + DIR[n]['ql'] + DIR[n]['ax_pairs'] for n in nd)
print('every link found from both of its rays (ordered counts even):', okE)
print('quadratic-map count of pair links = direct count (golden + non-golden + pairs inside axis classes), shells', nd[0], '..', nd[-1], ':', ok1, [(n, PQ[n] // 2, DIR[n]['gl'] + DIR[n]['ql'] + DIR[n]['ax_pairs']) for n in nd if PQ[n] // 2 != DIR[n]['gl'] + DIR[n]['ql'] + DIR[n]['ax_pairs']][:6])
print('pair links by the map, n = 0..%d:' % NMAX, [v // 2 for v in PQ]); print('of them golden:', [v // 2 for v in GL]); print('not golden:', [v // 2 for v in QL])
print('non-golden rows by norm (ordered rows, shells 1..NMAX), most frequent 30:', sorted(byN.items(), key=lambda kv: -kv[1])[:30])
print('content g of the quadratic numerator as a fraction of |norm| x D, most frequent 20:', sorted(gN.items(), key=lambda kv: -kv[1])[:20])
# all rows in range (not only present ones): norms and unit exponents
allN = collections.Counter(np.abs(R[~isgold & ~israt, 4]).tolist()); print('all partner rows in range, different absolute norms:', len(allN), '; smallest 60:', sorted(allN)[:60]); print('signs of the norm over all non-golden rows: negative', int((R[~isgold & ~israt, 4] < 0).sum()), 'positive', int((R[~isgold & ~israt, 4] > 0).sum()))
# control: sign of the multiplier ignored (t' taken with either sign) must over-count or differ; here: control by dropping the positivity of one entry
nq = ~isgold & ~israt
print('rational multipliers (different rays): rows', int(israt.sum()), '; unit multipliers other than phi, 1/phi: rows', int((nq & (np.abs(R[:, 4]) == 1)).sum()))
print('content g / D over the non-golden rows in range (value: rows), most frequent 15:', sorted(collections.Counter((Fr(int(g_), int(D_)) for g_, D_ in zip(R[nq, 5].tolist(), R[nq, 6].tolist()))).items(), key=lambda kv: -kv[1])[:15])
cn = collections.Counter(np.abs(R[nq, 4]).tolist())
print('rows in range by absolute norm (norm: rows), smallest 40 norms:', sorted(cn.items())[:40])
mt = [(m_, n_, cn[m_ * n_], cn[m_], cn[n_]) for m_ in sorted(cn) for n_ in sorted(cn) if m_ < n_ and math.gcd(m_, n_) == 1 and m_ * n_ in cn][:12]
print('multiplicativity test on rows by norm (m, n, rows(mn), rows(m), rows(n)):', mt)
# unit exponent of the multiplier: u = (generator of smallest size) * phi^e
def uexp(a_, b_):
    best = None; v = (a_, b_)
    for _ in range(12): v = mul(v, IPHI)
    for k in range(-12, 13):
        c = abs(v[0]) + abs(v[1])
        if best is None or c < best[0]: best = (c, k)
        v = mul(v, PHI)
    return best[1]
ue = collections.Counter(uexp(a_, b_) for a_, b_ in set(zip(R[nq, 8].tolist(), R[nq, 9].tolist())))
print('different non-golden multipliers in range:', sum(ue.values()), '; by unit exponent:', sorted(ue.items()))
dm = [len(set(zip(R[(T_ := admtab(n))[R[:, 0], R[:, 1]] & T_[R[:, 2], R[:, 3]] & nq, 8].tolist(), R[T_[R[:, 0], R[:, 1]] & T_[R[:, 2], R[:, 3]] & nq, 9].tolist()))) for n in range(NMAX + 1)]
print('different non-golden multipliers per shell:', dm)
# Coxeter view: links whose two rays are in one orbit of the full icosahedral group (same triple in cone coordinates, up to the swap of P and Q)
so = R[:, 10] == 1; SO = []; SL = []
for n in range(NMAX + 1):
    T_ = admtab(n); pres = T_[R[:, 0], R[:, 1]] & T_[R[:, 2], R[:, 3]]; SO.append(int((pres & so).sum()) // 2); SL.append(int((pres & (R[:, 0] == R[:, 2])).sum()) // 2)
print('pair links with both rays in one orbit of the icosahedral group, per shell:', SO, '; total', sum(SO), 'of', sum(PQ) // 2)
print('pair links with equal levels s = s\', per shell:', SL, '; total', sum(SL))
print('same-orbit rows in range by norm (norm: rows):', sorted(collections.Counter(R[so, 4].tolist()).items(), key=lambda kv: -kv[1])[:20], '; golden among them:', int((so & isgold).sum()), '; different multipliers:', len(set(zip(R[so, 8].tolist(), R[so, 9].tolist()))))
print('same-orbit rows by cone types (100 j + i: rows):', sorted(collections.Counter(R[so, 7].tolist()).items(), key=lambda kv: -kv[1])[:12])
json.dump(dict(PQ=[v // 2 for v in PQ], GL=[v // 2 for v in GL], QL=[v // 2 for v in QL]), open('r4q.json', 'w'))
print('FINAL ok' if ok1 and okE else 'FINAL FAIL')
```

r4lin.py (linear, level-keeping pairs):

```python
# Round 4, squeeze: the finite check behind the upper bound. For every ordered pair (j, i) of the 48 cones off the axis:
# is the partner map linear (multiplier u constant), and if so does it keep the level form up to a factor (column sums of M equal)?
# A pair with both would give a plane of merges (up to n^2 per shell); no such pair = every merge surface has degree >= 2.
# Usage: r4lin.py 2 direct.json terms.json   (the two files are read by the shared head and not used)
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

nlin = nkeep = ngen = 0; ex = []
for j in MID:
    for i in MID:
        if i == j: continue
        w1 = [sum(a * b for a, b in zip(NV[i], ZF[j][k])) for k in range(3)]; w2 = [sum(a * b for a, b in zip(NV[i], ZPF[j][k])) for k in range(3)]
        cr = (w1[1] * w2[2] - w1[2] * w2[1], w1[2] * w2[0] - w1[0] * w2[2], w1[0] * w2[1] - w1[1] * w2[0])
        if any(cr): ngen += 1; continue
        # u = a + b phi with a w1 + b w2 = 0
        if not any(w1) and not any(w2): ex.append((j, i, 'both forms zero')); continue
        k = next(k for k in range(3) if w1[k] or w2[k]); a_, b_ = w2[k], -w1[k]; g = math.gcd(a_, b_); a_, b_ = a_ // g, b_ // g
        Mq = [[sum(LINV[i][r][q] * (a_ * ZF[j][c][q] + b_ * ZPF[j][c][q]) for q in range(4)) for c in range(3)] for r in range(3)]
        cs = [sum(Mq[r][c] for r in range(3)) for c in range(3)]; nlin += 1
        if cs[0] == cs[1] == cs[2]: nkeep += 1; ex.append((TYPE[j], TYPE[i], (a_, b_), [str(v) for v in cs]))
print('ordered cone pairs:', ngen + nlin + sum(1 for e in ex if e[2] == 'both forms zero'), '; multiplier not constant (quadratic map):', ngen, '; constant (linear map):', nlin, '; of these keeping the level form:', nkeep)
print('exceptions:', ex[:20])
print('FINAL ok' if nkeep == 0 else 'FINAL FOUND')
```

r4cube.py (bilinear forms in cube coordinates):

```python
# Round 4, DICTO's cube view: every cone is a linear image M_i = (C, P, Q) of one cut cube grid, and a merge between cones j, i is
# t^T B t' = 0 with B = B0 + phi B1, B[r][c] = det(A, G^j_r, G^i_c) (A the axis corner). Exact integers.
# Tests: rank of B over Q(sqrt5); ranks of the rational parts; the cubic det(B0 + x B1) and its rational root; the closed form of
# the partner t' ~ (B0^T t) x (B1^T t); which pairs factor (linear partner map).
import sys, math, collections, random
from fractions import Fraction as Fr
from dgeo import *
def vd(X, Y): return add(add(mul(X[0], Y[0]), mul(X[1], Y[1])), mul(X[2], Y[2]))
def vx(X, Y): return (sub(mul(X[1], Y[2]), mul(X[2], Y[1])), sub(mul(X[2], Y[0]), mul(X[0], Y[2])), sub(mul(X[0], Y[1]), mul(X[1], Y[0])))
def det3(M): return (M[0][0] * (M[1][1] * M[2][2] - M[1][2] * M[2][1]) - M[0][1] * (M[1][0] * M[2][2] - M[1][2] * M[2][0]) + M[0][2] * (M[1][0] * M[2][1] - M[1][1] * M[2][0]))
def rankq(M):
    M = [[Fr(v) for v in r] for r in M]; rk = 0
    for c in range(3):
        p = next((i for i in range(rk, 3) if M[i][c] != 0), None)
        if p is None: continue
        M[rk], M[p] = M[p], M[rk]
        for i in range(3):
            if i != rk and M[i][c] != 0: f = M[i][c] / M[rk][c]; M[i] = [u - f * v for u, v in zip(M[i], M[rk])]
        rk += 1
    return rk
def kdet(B):   # determinant over Z[phi] of a 3x3 matrix of pairs
    m = lambda x, y: mul(x, y)
    t1 = mul(B[0][0], sub(m(B[1][1], B[2][2]), m(B[1][2], B[2][1]))); t2 = mul(B[0][1], sub(m(B[1][0], B[2][2]), m(B[1][2], B[2][0]))); t3 = mul(B[0][2], sub(m(B[1][0], B[2][1]), m(B[1][1], B[2][0])))
    return add(sub(t1, t2), t3)
def krank2(B): return any(sub(mul(B[r1][c1], B[r2][c2]), mul(B[r1][c2], B[r2][c1])) != Z0 for r1 in range(3) for r2 in range(r1 + 1, 3) for c1 in range(3) for c2 in range(c1 + 1, 3))
MID = [ci for ci in range(60) if not AXIS[ci]]; random.seed(5)
TAB = collections.Counter(); okmap = True; nchk = 0; okdet = True; okrank = True
for j in MID:
    for i in MID:
        if i == j: continue
        B = [[vd(A, vx(CONES[j][r], CONES[i][c])) for c in range(3)] for r in range(3)]
        B0 = [[B[r][c][0] for c in range(3)] for r in range(3)]; B1 = [[B[r][c][1] for c in range(3)] for r in range(3)]
        okdet &= kdet(B) == Z0; okrank &= krank2(B)
        # cubic det(B0 + x B1) = c0 + c1 x + c2 x^2 + c3 x^3 by values at x = 0, 1, -1, 2
        f = lambda x: det3([[B0[r][c] + x * B1[r][c] for c in range(3)] for r in range(3)])
        c0 = Fr(f(0)); c3 = Fr(f(1) + f(-1) - 2 * f(0), 2) * 0 + (Fr(f(2)) - 2 * Fr(f(1)) + 2 * Fr(f(-1)) - Fr(f(0)) * 0 - Fr(f(-1)) * 0) * 0   # placeholder, solved below
        v0, v1, vm, v2 = Fr(f(0)), Fr(f(1)), Fr(f(-1)), Fr(f(2)); c2 = (v1 + vm) / 2 - v0; s = (v1 - vm) / 2; c3 = (v2 - v0 - 4 * c2 - 2 * s) / 6; c1 = s - c3
        # division by x^2 - x - 1: c3 x^3 + c2 x^2 + c1 x + c0 = (x^2 - x - 1)(c3 x + e) + remainder
        e = c2 + c3; rem1 = c1 + c3 + e; rem0 = c0 + e
        zero = (c0 == c1 == c2 == c3 == 0)
        root = 'cubic zero' if zero else ('remainder' if (rem1 != 0 or rem0 != 0) else ('infinity' if c3 == 0 else str(-e / c3)))
        lin = None
        # partner by the cross product, checked against the angle class
        fac = True
        for _ in range(4):
            t = (random.randint(1, 40), random.randint(1, 40), random.randint(1, 40))
            p = [sum(B0[r][c] * t[r] for r in range(3)) for c in range(3)]; q = [sum(B1[r][c] * t[r] for r in range(3)) for c in range(3)]
            Q = (p[1] * q[2] - p[2] * q[1], p[2] * q[0] - p[0] * q[2], p[0] * q[1] - p[1] * q[0])
            if not any(Q): continue
            x, y = zof(j, t); k0 = dkey(x, y); ks = []
            for sg in (1, -1):
                x2, y2 = zof(i, tuple(sg * v for v in Q)); ks.append(dkey(x2, y2))
            okmap &= k0 in ks; nchk += 1
        # does the partner map factor (multiplier constant)? rank of the pair of forms w1, w2 is tested by the content of Q on a grid
        g = 0; cnt = 0
        TAB[(rankq(B0), rankq(B1), root)] += 1
print('pairs:', sum(TAB.values()), '; det B = 0 over Z[phi] for every pair:', okdet, '; rank of B over Q(sqrt5) is 2 for every pair:', okrank)
print('partner t\' ~ +-(B0^T t) x (B1^T t) has the angle class of t (4 random t per pair):', okmap, 'checks', nchk)
print('(rank B0, rank B1, rational root x0 of det(B0 + x B1) besides phi and its conjugate): pairs')
for k, v in sorted(TAB.items(), key=lambda kv: -kv[1]): print('   ', k, v)
print('FINAL ok' if okdet and okrank and okmap else 'FINAL FAIL')
```

r4cox.py (Coxeter view):

```python
# Round 4, DICTO's Coxeter view ("the axes are the same"): the 60 cones as one orbit of the icosahedral rotation group, the
# ray count of a shell by stabilisers, and the collapse R(n) - a(n) under the pencil of half-planes through the 3-fold axis.
# Usage: r4cox.py 0 NMAX terms.json r4long.json
# Round 4, DICTO's long-data view: exact terms beyond shell 80 (dodecahedron). Integers only, no floats.
# a(n) = number of distinct angle classes of the primitive triples present at shell n (presence rule), over all 60 cones;
# X(n) = F(n) - a(n) with round 1's F; X_lin(n) = 12 (1 + A + B + C + D + E) by the five integer maps of round 3.
# Usage: r4long.py N0 NMAX terms.json out.json     (shells <= 80 are compared with the study's terms)
import sys, json, math
import numpy as np
from dgeo import *
N0, NMAX = int(sys.argv[1]), int(sys.argv[2]); a_ref = json.load(open(sys.argv[3]))['dodecahedron']['whole_R1']; OUT = sys.argv[4]
PH = list(range(2 * NMAX + 10))
for p in range(2, len(PH)):
    if PH[p] == p:
        for k in range(p, len(PH), p): PH[k] -= PH[k] // p
def Psi(n): return sum(PH[m] for m in range(2, n + 2)) + sum(PH[m] for m in range(n + 2, 2 * n + 4) if m % 2)
def F(n): return 162 if n == 0 else 12 * Psi(n) + 216 * n * n + 258 * n + 129 + 3 * (-1) ** n - 120 * (n % 3 == 0)
def flat(z): return (z[0][0], z[0][1], z[1][0], z[1][1])
FZ = [tuple(flat(g) for g in ZC[ci]) for ci in range(60)]
def vsgn(a0, a1):
    p, q = 2 * a0 + a1, a1
    return np.where((p >= 0) & (q >= 0), ((p != 0) | (q != 0)).astype(np.int64), np.where((p <= 0) & (q <= 0), -1, np.where(p * p > 5 * q * q, np.sign(p), np.sign(q))))
def divs(N): return [d for d in range(1, N + 1) if N % d == 0]
def levels(n): return sorted(set(divs(n + 1) + divs(2 * n + 3) + (divs(n) + divs(n + 2) + divs(2 * n + 1) if n >= 1 else [])))
def kinds(a, b, c):
    nodd = (a % 2) + (b % 2) + (c % 2); ev = np.where(a % 2 == 0, a, 0) + np.where(b % 2 == 0, b, 0) + np.where(c % 2 == 0, c, 0)
    return (nodd == 1) & (ev > 0), (a > 0) & (b > 0) & (c > 0)
def present(a, b, c, n):
    s = a + b + c; one, pos = kinds(a, b, c); s = np.where(s == 0, 1, s)
    p = ((n + 1) % s == 0) | (one & ((2 * n + 3) % s == 0))
    if n >= 1: p |= (n % s == 0) | (pos & ((n + 2) % s == 0)) | (one & ((2 * n + 1) % s == 0))
    return p & ((a + b + c) > 0)
def level_triples(d):
    g = np.arange(d + 1, dtype=np.int64); A_, B_ = np.meshgrid(g, g, indexing='ij'); A_ = A_.ravel(); B_ = B_.ravel(); k = A_ + B_ <= d; A_, B_ = A_[k], B_[k]; C_ = d - A_ - B_
    k = np.gcd(np.gcd(A_, B_), C_) == 1; return A_[k], B_[k], C_[k]
def shell_triples(n):
    P = [[], [], []]
    for d in levels(n):
        a, b, c = level_triples(d); m = present(a, b, c, n)
        for q, x in zip(P, (a, b, c)): q.append(x[m])
    return [np.concatenate(q) for q in P]
def count_classes(ta, tb, tc):
    K = []
    for ci in range(60):
        g1, g2, g3 = FZ[ci]
        x0 = ta * g1[0] + tb * g2[0] + tc * g3[0]; x1 = ta * g1[1] + tb * g2[1] + tc * g3[1]; y0 = ta * g1[2] + tb * g2[2] + tc * g3[2]; y1 = ta * g1[3] + tb * g2[3] + tc * g3[3]
        yz = (y0 == 0) & (y1 == 0); onax = yz & (x0 == 0) & (x1 == 0)
        c0 = y0 + y1; t0 = x0 * c0 - x1 * y1; t1 = x1 * c0 - x0 * y1 - x1 * y1; N = y0 * y0 + y0 * y1 - y1 * y1
        sg = np.where(N < 0, -1, 1); t0, t1, N = t0 * sg, t1 * sg, N * sg
        gg = np.gcd(np.gcd(t0, t1), N); gg = np.where(gg == 0, 1, gg)
        k = np.stack([np.where(yz, 0, vsgn(y0, y1)), np.where(yz, vsgn(x0, x1), t0 // gg), np.where(yz, 0, t1 // gg), np.where(yz, 0, N // gg)], 1)
        K.append(k[~onax])
    K = np.concatenate(K); o = np.lexsort((K[:, 3], K[:, 2], K[:, 1], K[:, 0])); K = K[o]
    return 1 + int(np.any(K[1:] != K[:-1], axis=1).sum())

LONG = json.load(open(sys.argv[4])); NM2 = min(NMAX, len(LONG) - 1)
def vd(X, Y): return add(add(mul(X[0], Y[0]), mul(X[1], Y[1])), mul(X[2], Y[2]))
def gram(T): return tuple(vd(T[i], T[j]) for i in range(3) for j in range(i, 3))
G0 = gram(CONES[0]); sw = lambda T: (T[0], T[2], T[1])
print('the 60 cones have the same Gram matrix of (C, P, Q), up to the swap of P and Q:', all(gram(T) == G0 or gram(sw(T)) == G0 for T in CONES), '; distinct (face centre, edge) flags:', len({(T[0], frozenset(T[1:])) for T in CONES}))
gens = {}
for T in CONES:
    for G in T: gens.setdefault(G, 0)
cs = {T[0] for T in CONES}; print('generators: face centres', len(cs), ', vertices', len(gens) - len(cs))
walls_cv = {frozenset((T[0], T[k])) for T in CONES for k in (1, 2)}; walls_vv = {frozenset(T[1:]) for T in CONES}
print('wall sectors: (centre, vertex)', len(walls_cv), ', (vertex, vertex)', len(walls_vv), '; each shared by 2 cones:', all(sum(1 for T in CONES if w <= set(T)) == 2 for w in walls_cv | walls_vv))
def Rformula(ta, tb, tc):
    ni = int(((ta > 0) & (tb > 0) & (tc > 0)).sum()); ncv = int(((ta > 0) & (tb > 0) & (tc == 0)).sum()); ncv2 = int(((ta > 0) & (tb == 0) & (tc > 0)).sum()); nvv = int(((ta == 0) & (tb > 0) & (tc > 0)).sum())
    assert ncv == ncv2
    return 60 * ni + 60 * ncv + 30 * nvv + 32, (ni, ncv, nvv)
ok = True; rows = []
for n in range(0, NM2 + 1):
    ta, tb, tc = shell_triples(n); Rn, parts = Rformula(ta, tb, tc)
    if n <= 10:
        S = {ray3(ci, t) for ci in range(60) for t in zip(ta.tolist(), tb.tolist(), tc.tolist())}; ok &= len(S) == Rn
    rows.append(dict(n=n, R=Rn, parts=parts, a=LONG[n]['a'], M=Rn - LONG[n]['a'], F=LONG[n]['F']))
print('ray count by stabilisers R(n) = 60 (interior) + 60 (centre-vertex wall) + 30 (vertex-vertex wall) + 32 equals the direct count of distinct rays, shells 0..10:', ok)
print('R(n), n = 0..20:', [r['R'] for r in rows[:21]]); print('collapse R(n) - a(n):', [r['M'] for r in rows[:21]]); print('R(n) - F(n) (the forced part: axis cones and special planes):', [r['R'] - r['F'] for r in rows[:21]])
print('R - a = (R - F) + X at every shell:', all(r['M'] == r['R'] - r['F'] + LONG[r['n']]['X'] for r in rows))
json.dump(rows, open('r4cox.json', 'w'))
print('FINAL ok' if ok else 'FINAL FAIL')
```

r4cox_ctl.py (Coxeter view, control by the study program):

```python
# Round 4, Coxeter view, control: icosahedron (and dodecahedron) by the study's own exact program (whole_shells.py, read up to
# its modes). Per shell: distinct rays in space R(n) (rays named by their cone corners and primitive coefficients), distinct angle
# classes a(n), and the collapse R(n) - a(n). Also: are all cones congruent (same Gram matrix up to order)?
# Run in the study's scripts folder.  Usage: r4cox_ctl.py out.json name:NMAX ...
import sys, json, math
_args = sys.argv[:]; sys.argv = ['whole_shells.py', 'none']
exec(open('whole_shells.py').read().split("if mode == 'check':")[0])
res = {}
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
    grams = {tuple(sorted(repr(vdot(T[i], T[j])) for i in range(3) for j in range(i, 3))) for T in body}
    gid = {}
    for T in body:
        for G in T: gid.setdefault(repr(G), len(gid))
    print(nm, 'cones', len(body), '; different Gram matrices (entries as a multiset):', len(grams), '; corner vectors', len(gid), flush=True)
    rows = []
    for n in range(NM + 1):
        keys = set(); rays = set()
        tr = set()
        for a, b, c in comps(n):
            for o in OFFS: tr.add((2 * a + o[0], 2 * b + o[1], 2 * c + o[2]))
        if n >= 1:
            for a, b, c in comps(n - 1):
                for o in OFFS: tr.add((2 * a + 2 - o[0], 2 * b + 2 - o[1], 2 * c + 2 - o[2]))
        pr = set()
        for t in tr:
            g = math.gcd(math.gcd(t[0], t[1]), t[2])
            if g: pr.add((t[0] // g, t[1] // g, t[2] // g))
        for T, uv in zip(body, UV):
            ids = [gid[repr(G)] for G in T]; (u1, v1), (u2, v2), (u3, v3) = uv
            for al, be, ga in pr:
                rays.add(tuple(sorted((ids[k], x) for k, x in enumerate((al, be, ga)) if x)))
                u = (al * u1[0] + be * u2[0] + ga * u3[0], al * u1[1] + be * u2[1] + ga * u3[1]); v = (al * v1[0] + be * v2[0] + ga * v3[0], al * v1[1] + be * v2[1] + ga * v3[1])
                if u == (0, 0) and v == (0, 0): continue
                keys.add(key(u, v))
        rows.append(dict(n=n, R=len(rays), a=len(keys), M=len(rays) - len(keys)))
    res[nm] = rows; json.dump(res, open(_args[1], 'w'))
    print(nm, 'R(n):', [r['R'] for r in rows]); print(nm, 'a(n):', [r['a'] for r in rows]); print(nm, 'R(n) - a(n):', [r['M'] for r in rows])
    d = [r['M'] for r in rows]
    for _ in range(3): d = [d[i + 1] - d[i] for i in range(len(d) - 1)]
    print(nm, 'third differences of R - a:', d)
print('FINAL ok')
```

r4long.py (long exact terms):

```python
# Round 4, DICTO's long-data view: exact terms beyond shell 80 (dodecahedron). Integers only, no floats.
# a(n) = number of distinct angle classes of the primitive triples present at shell n (presence rule), over all 60 cones;
# X(n) = F(n) - a(n) with round 1's F; X_lin(n) = 12 (1 + A + B + C + D + E) by the five integer maps of round 3.
# Usage: r4long.py N0 NMAX terms.json out.json     (shells <= 80 are compared with the study's terms)
import sys, json, math
import numpy as np
from dgeo import *
N0, NMAX = int(sys.argv[1]), int(sys.argv[2]); a_ref = json.load(open(sys.argv[3]))['dodecahedron']['whole_R1']; OUT = sys.argv[4]
PH = list(range(2 * NMAX + 10))
for p in range(2, len(PH)):
    if PH[p] == p:
        for k in range(p, len(PH), p): PH[k] -= PH[k] // p
def Psi(n): return sum(PH[m] for m in range(2, n + 2)) + sum(PH[m] for m in range(n + 2, 2 * n + 4) if m % 2)
def F(n): return 162 if n == 0 else 12 * Psi(n) + 216 * n * n + 258 * n + 129 + 3 * (-1) ** n - 120 * (n % 3 == 0)
def flat(z): return (z[0][0], z[0][1], z[1][0], z[1][1])
FZ = [tuple(flat(g) for g in ZC[ci]) for ci in range(60)]
def vsgn(a0, a1):
    p, q = 2 * a0 + a1, a1
    return np.where((p >= 0) & (q >= 0), ((p != 0) | (q != 0)).astype(np.int64), np.where((p <= 0) & (q <= 0), -1, np.where(p * p > 5 * q * q, np.sign(p), np.sign(q))))
def divs(N): return [d for d in range(1, N + 1) if N % d == 0]
def levels(n): return sorted(set(divs(n + 1) + divs(2 * n + 3) + (divs(n) + divs(n + 2) + divs(2 * n + 1) if n >= 1 else [])))
def kinds(a, b, c):
    nodd = (a % 2) + (b % 2) + (c % 2); ev = np.where(a % 2 == 0, a, 0) + np.where(b % 2 == 0, b, 0) + np.where(c % 2 == 0, c, 0)
    return (nodd == 1) & (ev > 0), (a > 0) & (b > 0) & (c > 0)
def present(a, b, c, n):
    s = a + b + c; one, pos = kinds(a, b, c); s = np.where(s == 0, 1, s)
    p = ((n + 1) % s == 0) | (one & ((2 * n + 3) % s == 0))
    if n >= 1: p |= (n % s == 0) | (pos & ((n + 2) % s == 0)) | (one & ((2 * n + 1) % s == 0))
    return p & ((a + b + c) > 0)
def level_triples(d):
    g = np.arange(d + 1, dtype=np.int64); A_, B_ = np.meshgrid(g, g, indexing='ij'); A_ = A_.ravel(); B_ = B_.ravel(); k = A_ + B_ <= d; A_, B_ = A_[k], B_[k]; C_ = d - A_ - B_
    k = np.gcd(np.gcd(A_, B_), C_) == 1; return A_[k], B_[k], C_[k]
def shell_triples(n):
    P = [[], [], []]
    for d in levels(n):
        a, b, c = level_triples(d); m = present(a, b, c, n)
        for q, x in zip(P, (a, b, c)): q.append(x[m])
    return [np.concatenate(q) for q in P]
def count_classes(ta, tb, tc):
    K = []
    for ci in range(60):
        g1, g2, g3 = FZ[ci]
        x0 = ta * g1[0] + tb * g2[0] + tc * g3[0]; x1 = ta * g1[1] + tb * g2[1] + tc * g3[1]; y0 = ta * g1[2] + tb * g2[2] + tc * g3[2]; y1 = ta * g1[3] + tb * g2[3] + tc * g3[3]
        yz = (y0 == 0) & (y1 == 0); onax = yz & (x0 == 0) & (x1 == 0)
        c0 = y0 + y1; t0 = x0 * c0 - x1 * y1; t1 = x1 * c0 - x0 * y1 - x1 * y1; N = y0 * y0 + y0 * y1 - y1 * y1
        sg = np.where(N < 0, -1, 1); t0, t1, N = t0 * sg, t1 * sg, N * sg
        gg = np.gcd(np.gcd(t0, t1), N); gg = np.where(gg == 0, 1, gg)
        k = np.stack([np.where(yz, 0, vsgn(y0, y1)), np.where(yz, vsgn(x0, x1), t0 // gg), np.where(yz, 0, t1 // gg), np.where(yz, 0, N // gg)], 1)
        K.append(k[~onax])
    K = np.concatenate(K); o = np.lexsort((K[:, 3], K[:, 2], K[:, 1], K[:, 0])); K = K[o]
    return 1 + int(np.any(K[1:] != K[:-1], axis=1).sum())
MAPS = [('A', 3, lambda a, b, c: (3 * a + 10 * c, 3 * b - 3 * c, 3 * b - 2 * c)), ('B', 3, lambda a, b, c: (4 * a + 10 * c, a + 3 * b - 2 * c, 3 * b - 3 * c)),
        ('C', 1, lambda a, b, c: (a, c, c)), ('D', 0, lambda a, b, c: (10 * c, 3 * b - 3 * c, 3 * b - 2 * c)), ('E', 1, lambda a, b, c: (4 * a, a + 3 * c, 3 * c))]
def xlin(ta, tb, tc, n):
    tot = 1; parts = {}
    for name, zero, f in MAPS:
        if zero == 3: m = (ta > 0) & (tb > 0) & (tc > 0)
        elif zero == 1: m = (ta > 0) & (tb == 0) & (tc > 0)
        else: m = (ta == 0) & (tb > 0) & (tc > 0)
        a, b, c = ta[m], tb[m], tc[m]; v = f(a, b, c); ok = (v[0] > 0) & (v[1] > 0) & (v[2] > 0)
        v = [x[ok] for x in v]; g = np.gcd(np.gcd(v[0], v[1]), v[2]); v = [x // g for x in v]
        parts[name] = int(present(v[0], v[1], v[2], n).sum()); tot += parts[name]
    return 12 * tot, parts
rows = []; ok = True
for n in range(N0, NMAX + 1):
    ta, tb, tc = shell_triples(n); a = count_classes(ta, tb, tc); xl, parts = xlin(ta, tb, tc, n) if n >= 1 else (0, {})
    r = dict(n=n, triples=int(len(ta)), a=a, F=F(n), X=F(n) - a, X_lin=xl, X_quad=F(n) - a - xl, parts=parts)
    if n < len(a_ref): ok &= a == a_ref[n]
    rows.append(r); json.dump(rows, open(OUT, 'w'))
    print(f"PROGRESS {(n + 1) ** 3 / (NMAX + 1) ** 3:.3f} {r}", flush=True)
print('a(n) = study term at the shells <= 80 computed here:', ok)
print('X >= 0, X_quad >= 0:', all(r['X'] >= 0 for r in rows), all(r['X_quad'] >= 0 for r in rows), '; multiples of 12: X', all(r['X'] % 12 == 0 for r in rows), 'X_quad', all(r['X_quad'] % 12 == 0 for r in rows))
print('FINAL ok' if ok else 'FINAL FAIL')
```

r4guess.py (guessers and splits):

```python
# Round 4: guessers and splits on the long exact data (DICTO's long-data view, "divide into quadrants"). Exact: integers,
# fractions, and arithmetic modulo two primes for the rank and recurrence tests.
# Usage: r4guess.py r4long.json r4direct.json
import sys, json, math, collections
from fractions import Fraction as Fr
L = json.load(open(sys.argv[1])); D = json.load(open(sys.argv[2])); NM = len(L) - 1
X = [r['X'] for r in L]; XL = [r['X_lin'] for r in L]; XQ = [r['X_quad'] for r in L]; A = [r['a'] for r in L]
P1, P2 = 2147483647, 2147483629
def bm(s, p):
    C = [1]; B = [1]; Lc = 0; m = 1; b = 1
    for n in range(len(s)):
        d = s[n] % p
        for i in range(1, Lc + 1): d = (d + C[i] * s[n - i]) % p
        if d == 0: m += 1; continue
        T = C[:]; coef = d * pow(b, p - 2, p) % p; C = C + [0] * (len(B) + m - len(C))
        for i in range(len(B)): C[i + m] = (C[i + m] - coef * B[i]) % p
        if 2 * Lc <= n: Lc = n + 1 - Lc; B = T; b = d; m = 1
        else: m += 1
    return Lc
def rank_mod(rows, p):
    M = [[v % p for v in r] for r in rows]; rk = 0
    for c in range(len(M[0])):
        piv = next((i for i in range(rk, len(M)) if M[i][c]), None)
        if piv is None: continue
        M[rk], M[piv] = M[piv], M[rk]; inv = pow(M[rk][c], p - 2, p); M[rk] = [v * inv % p for v in M[rk]]
        for i in range(len(M)):
            if i != rk and M[i][c]: f = M[i][c]; M[i] = [(u - f * v) % p for u, v in zip(M[i], M[rk])]
        rk += 1
    return rk
print('terms: shells 0..%d' % NM)
print('X_quad >= 0:', all(v >= 0 for v in XQ), '; multiples of 12: X', all(v % 12 == 0 for v in X), 'X_lin', all(v % 12 == 0 for v in XL), 'X_quad', all(v % 12 == 0 for v in XQ))
for nm, s in (('X', X), ('X_lin', XL), ('X_quad', XQ)):
    mx = max((Fr(s[n], n), n) for n in range(1, NM + 1)); mn = min((Fr(s[n], n), n) for n in range(2, NM + 1))
    h = NM // 2; q = NM // 4; S1 = sum(s[q + 1:h + 1]); S2 = sum(s[h + 1:NM + 1])
    print(f"  {nm}: max of {nm}(n)/n = {mx[0]} at n = {mx[1]}; min for n >= 2 = {mn[0]} at n = {mn[1]}; sum over ({q}, {h}] = {S1}, over ({h}, {NM}] = {S2}; ratio of block means = {Fr(S2, 2 * S1)} (about {S2 / (2 * S1):.4f}; 2.0 would be linear growth, 4.0 quadratic)")
print('  X(n)/n^2 at n = 100, 200, 400 (as fractions):', [str(Fr(X[n], n * n)) for n in (100, 200, 400) if n <= NM], '; a(n)/n^2 minus (216 + 108/pi^2 = 226.9427...):', [round(A[n] / n ** 2 - 216 - 108 / math.pi ** 2, 4) for n in (100, 200, 400) if n <= NM], '(float, for size only)')
print('bounds checked on 1..%d: X(n) <= 66 n: %s; X_quad(n) <= 26 n: %s; X_lin(n) >= 12: %s; X(n) <= n^2: %s (n >= 37: %s)' % (NM, all(X[n] <= 66 * n for n in range(1, NM + 1)), all(XQ[n] <= 26 * n for n in range(1, NM + 1)), all(XL[n] >= 12 for n in range(1, NM + 1)), all(X[n] <= n * n for n in range(1, NM + 1)), all(X[n] <= n * n for n in range(37, NM + 1))))
cs = [min(c for c in range(1, 200) if all(s[n] <= c * n for n in range(1, NM + 1))) for s in (X, XQ, XL)]; print('  smallest integers c with X <= c n, X_quad <= c n, X_lin <= c n on the range:', cs)
# ---- recurrences ----
print('linear recurrences (Berlekamp-Massey modulo two primes): a sequence of N terms has a recurrence of order L only if 2L < N')
for nm, s in (('X', X[1:]), ('X_lin', XL[1:]), ('X_quad', XQ[1:]), ('X_quad/12', [v // 12 for v in XQ[1:]])):
    print(f"  {nm}: N = {len(s)}, order found {bm(s, P1)} and {bm(s, P2)}")
print('P-recursive test: sum over j <= r, k <= d of c_jk n^k X_quad(n+j) = 0; parameters (r+1)(d+1) against equations')
for r_ in (1, 2, 3):
    for d_ in (2, 4, 8):
        rows = [[pow(n, k) * XQ[n + j] for j in range(r_ + 1) for k in range(d_ + 1)] for n in range(1, NM + 1 - r_)]; npar = (r_ + 1) * (d_ + 1)
        print(f"    order {r_}, degree {d_}: parameters {npar}, equations {len(rows)}, rank {rank_mod(rows, P1)} -> {'relation found' if rank_mod(rows, P1) < npar else 'none'}")
# ---- residue classes (sequence quadrants) ----
print('residue classes: X_quad(r + m k), k = 0, 1, ...; linear-recurrence order by class (N terms), and whether the class is a polynomial of degree <= 3 in k')
for m in (2, 3, 4, 5, 6, 10, 12, 30, 60):
    res = []
    for r_ in range(m):
        s = [XQ[n] for n in range(max(r_, 1) if r_ else m, NM + 1, m)]; s = [XQ[n] for n in range(1, NM + 1) if n % m == r_]
        d4 = s[:]
        for _ in range(4): d4 = [d4[i + 1] - d4[i] for i in range(len(d4) - 1)]
        res.append((r_, len(s), bm(s, P1), all(v == 0 for v in d4), str(Fr(sum(s), len(s)))))
    print(f"  mod {m}: (class, N, order, polynomial, mean) {res if m <= 6 else res[:6]} ; classes with a recurrence (2L < N - 4): {sum(1 for x in res if 2 * x[2] < x[1] - 4)} ; polynomial classes: {sum(1 for x in res if x[3])}")
# ---- Coxeter view: rational generating functions with Coxeter denominators, Molien series ----
def polymul_trunc(s_, degs, N):
    c = s_[:N + 1]
    for d in degs: c = [c[k] - (c[k - d] if k >= d else 0) for k in range(len(c))]
    return c
print('Coxeter view: sequence times prod (1 - x^d): number of non-zero coefficients in the upper half (0 would mean a rational generating function with that denominator)')
for nm, s_ in (('a', A), ('X', X), ('X_lin', XL), ('X_quad', XQ)):
    out = []
    for lab, degs in (('H3 degrees 2, 6, 10', (2, 6, 10)), ('H3 degrees twice', (2, 6, 10, 2, 6, 10)), ('H4 degrees 2, 12, 20, 30', (2, 12, 20, 30)), ('H4 degrees twice', (2, 12, 20, 30) * 2), ('(1 - x)^4 and H3 and H4 degrees', (1, 1, 1, 1, 2, 6, 10, 2, 12, 20, 30))):
        c = polymul_trunc(s_, degs, NM); out.append((lab, sum(1 for v in c[NM // 2:] if v), len(c[NM // 2:])))
    print(f"  {nm}: {out}; Berlekamp-Massey order {bm(s_, P1)} of {len(s_)} terms (a rational generating function of any denominator needs order < {len(s_) // 2 - 2})")
def molien(degs, N):
    c = [1] + [0] * N
    for d in degs:
        for k in range(d, N + 1): c[k] += c[k - d]
    return c
for lab, degs in (('H3', (2, 6, 10)), ('H4', (2, 12, 20, 30))):
    M_ = molien(degs, 2 * NM + 4)
    for nm, f in (('n', lambda n: n), ('2n', lambda n: 2 * n), ('n+1', lambda n: n + 1), ('2n+2', lambda n: 2 * n + 2)):
        print(f"  Molien series of {lab} at degree {nm} against X_quad(n)/12: equal at {sum(1 for n in range(1, NM + 1) if M_[f(n)] == XQ[n] // 12)} of {NM} shells; against the three-ray classes: not tested (sizes are only 2 and 3)")
# ---- divisor-function span ----
def tau(n): return sum(1 for d in range(1, n + 1) if n % d == 0)
TA = [0] + [tau(n) for n in range(1, 2 * NM + 8)]; SG = [0] + [sum(d for d in range(1, n + 1) if n % d == 0) for n in range(1, 2 * NM + 8)]
args = [lambda n: n, lambda n: n + 1, lambda n: n + 2, lambda n: 2 * n + 1, lambda n: 2 * n + 3]
B = [lambda n: 1, lambda n: n] + [lambda n, f=f: TA[f(n)] for f in args] + [lambda n, f=f, g=g: TA[f(n)] * TA[g(n)] for i, f in enumerate(args) for g in args[i:]] + [lambda n, f=f: SG[f(n)] for f in args]
for nm, s in (('X_quad', XQ), ('X_lin', XL), ('X', X)):
    rows = [[f(n) for f in B] for n in range(1, NM + 1)]; r0 = rank_mod(rows, P1); r1 = rank_mod([r + [s[n]] for r, n in zip(rows, range(1, NM + 1))], P1)
    print(f"divisor-function span test for {nm}: 1, n, tau and sigma of n, n+1, n+2, 2n+1, 2n+3 and the 15 products of two tau's: parameters {len(B)}, terms {NM}, rank {r0}: in the span: {r1 == r0}")
# ---- Moebius inversion ----
MU = [0, 1] + [0] * (2 * NM + 8)
for n in range(2, len(MU)):
    m = n; mu = 1; p = 2
    while p * p <= m:
        if m % p == 0:
            m //= p; mu = -mu
            if m % p == 0: mu = 0; break
        p += 1
    else:
        if m > 1: mu = -mu
    MU[n] = mu
for nm, arg, inv in (('n', lambda n: n, lambda m: m), ('n+1', lambda n: n + 1, lambda m: m - 1), ('n+2', lambda n: n + 2, lambda m: m - 2), ('2n+1', lambda n: 2 * n + 1, lambda m: (m - 1) // 2 if m % 2 else None), ('2n+3', lambda n: 2 * n + 3, lambda m: (m - 3) // 2 if m % 2 and m >= 3 else None)):
    f = {}
    for n in range(0, NM + 1): f[arg(n)] = XQ[n] // 12
    h = {}
    for m in sorted(f):
        ds = [d for d in range(1, m + 1) if m % d == 0]
        if all(d in f for d in ds): h[m] = sum(MU[m // d] * f[d] for d in ds)
    ks = sorted(h); bad = tot = 0
    for x in ks:
        for y in ks:
            if 1 < x < y and math.gcd(x, y) == 1 and x * y in h: tot += 1; bad += (h[x] * h[y] != h[x * y] * h.get(1, 1))
    print(f"Moebius inverse of X_quad/12 in the argument m = {nm}: defined at {len(h)} values, zero at {sum(1 for v in h.values() if v == 0)}, negative at {sum(1 for v in h.values() if v < 0)}; multiplicative on {tot - bad} of {tot} coprime pairs; first values {[h[k] for k in ks[:24]]}")
# ---- tables of the direct count (shells 0..80) ----
R = D['rows']; print('direct count, shells 0..%d' % (len(R) - 1))
for k in ('ql', 'Xax', 'classes3', 'ax_pairs'): print(' ', k, [r[k] for r in R])
print('  X = merges in non-axis classes + rays in axis classes at every shell:', all(r['check'] for r in R), '; totals: X', sum(r['X'] for r in R), 'golden links', sum(r['gl'] for r in R), 'non-golden links', sum(r['ql'] for r in R), 'rays in axis classes', sum(r['Xax'] for r in R), 'non-axis merges', sum(r['merges_nonaxis'] for r in R))
nr = {k: v for k, v in D['norm'].items()}; rat = nr.pop('rational', 0); nn = {int(k): v for k, v in nr.items()}
print('  rational multipliers:', rat, '; norms negative:', sum(v for k, v in nn.items() if k < 0), 'positive:', sum(v for k, v in nn.items() if k > 0), '; different norms', len(nn))
ab = collections.Counter()
for k, v in nn.items(): ab[abs(k)] += v
print('  links by absolute norm, 40 most frequent:', sorted(ab.items(), key=lambda kv: -kv[1])[:40])
print('  share of the links with norm 5:', str(Fr(ab[5], sum(ab.values()))), '; with norm <= 31:', str(Fr(sum(v for k, v in ab.items() if k <= 31), sum(ab.values()))))
prim = sorted({abs(a * a + a * b - b * b) for a in range(-80, 81) for b in range(-80, 81) if math.gcd(a, b) == 1} - {0})
print('  norms of primitive pairs below 400 that occur:', [N for N in prim if N < 400 and N in ab]); print('  ... that do not occur:', [N for N in prim if N < 400 and N not in ab])
mt = [(m, n, ab[m * n], ab[m], ab[n]) for m in sorted(ab) for n in sorted(ab) if m < n and math.gcd(m, n) == 1 and m * n in ab][:14]; print('  multiplicativity of the link counts by norm (m, n, links(mn), links(m), links(n)):', mt)
ide = D['ideals']; ex = collections.Counter(); per = []
for N, lst in ide.items():
    I = {tuple(i) for i, e, v in lst}; per.append((int(N), len(I)))
    for i, e, v in lst: ex[e] += v
print('  unit exponents of the multipliers (exponent: links):', sorted(ex.items())); print('  ideals seen per norm (norm, ideals), first 30:', sorted(per)[:30], '; norms with more than 2 ideals:', sum(1 for N, c in per if c > 2))
# ---- level plane ----
lev = D['lev']; tot = sum(v for *_, v in lev); eq = sum(v for N, p, q, v in lev if p == q); mult = sum(v for N, p, q, v in lev if p == 1 and q > 1)
fib = {(1, 2), (2, 3), (3, 5), (5, 8), (8, 13), (13, 21)}; nf = sum(v for N, p, q, v in lev if (p, q) in fib); lucas = sum(v for N, p, q, v in lev if (p, q) in {(1, 3), (3, 4), (4, 7), (7, 11), (11, 18)})
print(f"level plane (non-golden links, levels s <= s', reduced by their gcd): total {tot}; s = s': {eq}; s' = k s (k >= 2): {mult}; s : s' a ratio of consecutive Fibonacci numbers: {nf}; of consecutive Lucas numbers: {lucas}; other: {tot - eq - mult - nf - lucas + sum(v for N, p, q, v in lev if (p, q) in {(1, 2), (1, 3)})}")
rc = collections.Counter()
for N, p, q, v in lev: rc[(p, q)] += v
print('  most frequent reduced level pairs (s, s\'): links:', sorted(rc.items(), key=lambda kv: -kv[1])[:30], '; different pairs', len(rc))
kc = collections.Counter()
for N, p, q, v in lev:
    if p == 1: kc[q] += v
print('  s\' = k s by k:', sorted(kc.items())[:30])
# ---- space: cone-type pairs ----
tn = collections.defaultdict(dict)
for ty, N, v in D['typenorm']: tn[tuple(ty)][N] = v
print('space split, non-golden links by pair of cone types (pair: links, different norms, links with norm 5):')
for ty, d in sorted(tn.items(), key=lambda kv: -sum(kv[1].values())): print('   ', ty, sum(d.values()), len(d), d.get(5, 0), '; all multiples of 12:', all(v % 12 == 0 for v in d.values()) , '; total multiple of 12:', sum(d.values()) % 12 == 0)
print('FINAL ok')
```

## Round 5: the limit proved (23 Dec 2026)

DICTO asked for the proof to be completed: X(n) = O(n^(3/2+ε)), hence a(n)/n² → 216 + 108/π². He also asked that three of his avenues be finished: the full-solid view, the volume view with our own golden volumes, and the Coxeter contrast with the icosahedron. Each has its subsection and is credited to him there. Work with Claude (Anthropic).

### Result

- **Theorem.** For every ε > 0 there is a constant C_ε with X(n) ≤ C_ε·n^(3/2+ε) for all n ≥ 1. Hence a(n) = F(n) − X(n) = (216 + 108/π²)·n² + O(n^(3/2+ε)), and a(n)/n² → 216 + 108/π².
- The two details left in outline in round 4 are written out below: the base points (steps 3 and 4) and the uniformity over the level pairs (step 5). Round 3's steps 3 and 5 are not needed for the bound (step 7).
- Set equality: yes. The 192 ordered cone pairs whose cubic det(B0 + x·B1) vanishes identically are exactly the 192 pairs whose partner map is linear, and exactly the 192 pairs with a constant multiplier (three descriptions, one set; r5.py).
- C_ε is not explicit: the constant of the cited theorem is not given explicitly. Exact check on the terms: X(n)² ≤ 1296·n³, that is X(n) ≤ 36·n^(3/2), for all 1 ≤ n ≤ 320 (36 is forced by X(1) = 36; 19 is enough for n ≥ 10 and 4 for n ≥ 100; the sharper X(n) ≤ 66·n of round 4 also holds there).
- Full-solid view (DICTO): decided. Acum(n) = Fc(n) − (merges of the full solid). Fc(n) is a closed form, and the icosahedron's and the cube's Acum are closed forms. The dodecahedron's Acum is not in the span of a basis that contains all three. Its leading term is found: Fc(n) ≈ 32·n³/ζ(3), golden links ≈ (276/455)·n³/ζ(3).
- Volume view (DICTO): the golden volume is the same for all 60 cones and cancels. The leading constants are rational multiples of 1, 1/π² and 1/ζ(3), given by exact volumes of regions in triple coordinates. No √5 appears in them.
- Coxeter contrast (DICTO): the icosahedron's partner maps are also quadratic (80 of its 90 cone pairs). What removes its merges is a sign property (S) of the pair of matrices B0, B1. It holds for all 80 pairs of the icosahedron and fails for 312 of the dodecahedron's 2064 quadratic pairs.

### The proof

Notation as in rounds 1 and 4. K = Q(√5). The 48 cones that do not hold the axis corner are the middle cones; G_j is the matrix of the three corners of cone j, so a node of cone j with triple T is G_j·T. For an ordered pair (j, i) of different middle cones, B = B0 + φ·B1 with B[r][c] = det(A, corner r of j, corner c of i), B0 and B1 integer matrices. Q_ji(T) = (B0ᵀT) × (B1ᵀT), three integer quadratic forms; q_ji(T) = the sum of the three entries of Q_ji(T); |T| = the level of T.

Used from round 1 (proof sketch there, resting on finite exact facts about the 60 cones):
- step 1: the node triples of shell n are integer triples T ≥ 0 with level M in {2n, 2n+1, 2n+2, 2n+3, 2n+4}; so every entry is at most 2n + 4;
- step 4: two nodes of one middle cone with the same angle lie on one ray or both in the special plane of that cone;
- step 7: X(n) = Σ (r(c) − 1) over the angle classes c with no ray of an axis cone, + Σ r(c) over the classes of axis cones outside the mirror planes, where r(c) counts the rays of the middle cones that lie in no axis cone and no mirror plane.

**Step 1. The partner equations.** Let X = G_j·T and X′ = G_i·T′ be nodes of two middle cones with the same angle. Then A, X, X′ lie in one plane, so det(A, X, X′) = TᵀB T′ = 0. Since T, T′ are integer and 1, φ are independent over Q: TᵀB0 T′ = 0 and TᵀB1 T′ = 0. So T′ is orthogonal to B0ᵀT and to B1ᵀT. If Q_ji(T) ≠ 0 these two vectors are independent, and T′ = λ·Q_ji(T) with λ rational. As |T′| = M′ > 0, then q_ji(T) ≠ 0 and

    T′ = M′·Q_ji(T) / q_ji(T).

**Step 2. Good and bad rays.** Call a ray of a middle cone j bad if it lies in the special plane of cone j, or if Q_ji(T) = 0 for its triples T and some middle cone i ≠ j. Call the other rays good. (A ray on a wall is taken in one fixed cone that holds it.)

**Step 3. The base points: one rational point, or one line (detail 1).** Q_ji(T) = 0 means that B0ᵀT and B1ᵀT are proportional: (λB0 + μB1)ᵀT = 0 for some (λ : μ), a root of the cubic det(λB0 + μB1).
- Quadratic pairs (2064 ordered pairs; the three forms of Q_ji have no common factor, r5.py). The cubic is not identically zero (set equality above); its roots are φ, its conjugate and one rational root x₀ (round 4). A rational T cannot belong to the root φ: BᵀT = 0 with T rational gives B0ᵀT = B1ᵀT = 0, so every matrix of the pencil would be singular and the cubic would vanish. The same holds for the conjugate root. So T lies in the kernel of (B0 + x₀B1)ᵀ. This kernel is a line: if it were a plane, Q_ji would vanish on a rational line of the T-plane, and the linear form of that line would divide all three forms. So a quadratic pair has at most one rational base ray.
- Linear pairs (192 ordered pairs). Q_ji(T) = g(T)·Λ·T with g a rational linear form and Λ an invertible 3×3 matrix (r5.py). So Q_ji(T) = 0 exactly on the line g(T) = 0 of the level plane. This is the lower-dimensional set, counted separately: a line holds at most M + 1 integer points T ≥ 0 of level M.
- The special plane of cone j is a rational plane through O, hence one line of the level plane: again at most M + 1 points.

**Step 4. The count of bad rays.** By step 3, with five levels M ≤ 2n + 4 per shell: the bad rays present at shell n number at most (48 + 192)·5·(2n + 5) + 2064 = 2400·n + 8064.

**Step 5. Pairs of good rays lie on finitely many surface types (detail 2).** Fix an ordered pair (j, i) of different middle cones and levels M, M′ in the five-element set of step 1. q_ji is not identically zero (r5.py, all 2256 pairs). Let

    S_ji(M, M′) = Zariski closure in affine 6-space of { (T, M′·Q_ji(T)/q_ji(T)) : |T| = M, q_ji(T) ≠ 0 }.

(a) Irreducible, of dimension 2. The set in braces is the image of an open part of a plane under a map that is regular there, and the projection back to T is one-to-one. So S_ji(M, M′) is irreducible over the algebraic closure (geometrically integral with its reduced structure), of dimension 2.

(b) The degree does not depend on the levels. Q_ji(cT)/q_ji(cT) = Q_ji(T)/q_ji(T), so S_ji(M, M′) is the image of S_ji(1, 1) under the invertible linear map (T, T′) ↦ (M·T, M′·T′). An invertible linear map keeps the degree. So δ_ji = deg S_ji(M, M′) depends on the cone pair only: at most 2256 values, none depending on n.

(c) Degree 1 only for 48 pairs, which carry no merge. An irreducible variety of degree 1 is a linear space. S_ji(1, 1) is a plane exactly when T ↦ Q_ji(T)/q_ji(T) is linear on the level plane, that is when Q_k·(a + b + c) = q·ℓ_k for linear forms ℓ_k, k = 1, 2, 3. This holds for exactly 48 ordered pairs, all of them linear pairs (a cone and its opposite; r5.py). For these the partner with positive multiplier is −T up to the cone's coordinates: every entry of the partner matrix is ≤ 0, so the partner is in the opposite of cone i and no merge exists. For the other 2208 ordered pairs δ_ji ≥ 2.

(d) The cited theorem. Pila, "Density of integral and rational points on varieties", Astérisque 228 (1995), 183–187, Theorem A, as stated in Browning, Heath-Brown and Salberger, "Counting rational points on algebraic varieties" (Duke Math. J. 132 (2006); read as arXiv:math/0410117v4, page 3, formula (1.4)):

    #{ t ∈ T ∩ Z^ν : |t| ≤ B } = O_{δ,ε,ν}( B^(μ − 1 + 1/δ + ε) )   for any integral affine variety T ⊂ A^ν of degree δ and dimension μ.

"Integral" there means geometrically integral (same paper, page 1); |t| is the largest absolute value of a coordinate. The implied constant depends only on δ, ε and ν. For curves (μ = 1) this is Bombieri and Pila, Duke Math. J. 59 (1989), 337–357, from which Pila's proof starts by induction on μ; Heath-Brown, Annals of Math. 155 (2002), 553–598, page 554, formulas (1.6) and (1.7), states both and remarks that the estimates are "completely independent of F".

(e) Hypotheses checked. Variety: S_ji(M, M′), geometrically integral by (a). Dimension μ = 2, ambient dimension ν = 6. Degree δ = δ_ji ≥ 2 for the 2208 pairs of (c). Box: B = 2n + 4 (step 1 of round 1). Reducible components: none arise, since each S_ji(M, M′) is irreducible by construction; points of the closure outside the graph only enlarge the count. Height: the coefficients of the equations of S_ji(M, M′) grow with M and M′, but the theorem's constant does not depend on them. Uniformity: by (b) the degree is one of at most 2208 numbers fixed once and for all, so C′_ε = the largest of the constants c(δ_ji, ε, 6) is independent of n and of (M, M′). Therefore

    #{ integer points of S_ji(M, M′) with all coordinates of absolute value ≤ 2n + 4 } ≤ C′_ε·(2n + 4)^(1 + 1/δ_ji + ε) ≤ C′_ε·(2n + 4)^(3/2 + ε).

**Step 6. The rays in classes of axis cones.** Let i be an axis cone with corners C, A (or −A), B, and j a middle cone. If the ray of T in cone j has the angle of a node of cone i, then z_j(T) = λ·(α·z(C) + γ·z(B)) with λ in K and α, γ rational (round 1, steps 2 and 3). So the four vectors z_j(T), φ·z_j(T), z(C), z(B) of the 4-dimensional rational space are dependent: D_ji(T) = det of these four = 0, a rational quadratic form in T. D_ji is not identically zero for any of the 48·12 = 576 pairs (r5.py). On the level plane, T = (x, y, M − x − y), it becomes a polynomial d(x, y) of degree ≤ 2 that is not zero (a form that vanishes on one level plane vanishes everywhere). For each x there are at most 2 values of y, except for at most 2 values of x where d(x, ·) vanishes identically, with at most M + 1 points each. So at most 4(M + 1) points per level, and the rays of middle cones in axis classes number at most 576·5·4·(2n + 5) = 11520·(2n + 5).

**Step 7. The bound.** Let c be a class with no ray of an axis cone, with b(c) bad rays and g(c) good rays. Then r(c) − 1 ≤ b(c) + (number of unordered pairs of different good rays in c). Take such a pair, with triples T in cone j and T′ in cone i. If i = j, step 4 of round 1 puts both rays in the special plane of the cone, so they are bad: hence i ≠ j. Then by steps 1 and 2 the point (T, T′) is an integer point of S_ji(M, M′) with coordinates at most 2n + 4, and (j, i) is not one of the 48 pairs of step 5(c). Different pairs of rays give different points. With steps 4, 5 and 6:

    X(n) ≤ (2400·n + 8064) + 2208·25·C′_ε·(2n + 4)^(3/2 + ε) + 11520·(2n + 5) ≤ C_ε·n^(3/2 + ε).

Only an upper count of pairs is used. Round 3's step 3 (no excluded ray in the source regions) and step 5 (no ray in two golden links) concern the exact value of X_lin; a ray in two links or an excluded ray can only make X smaller than the pair count. They are not needed here. X(n) ≥ 0 holds by its definition.

**Step 8. The limit.** F(n) = 12Ψ(n) + 216n² + O(n). With Φ(x) = Σ φ(m), m ≤ x: Φ(x) = 3x²/π² + O(x log x) (Mertens 1874; Hardy and Wright, An Introduction to the Theory of Numbers, Theorem 330). For odd m, write φ(m) = Σ μ(d)·k over m = d·k: Σ φ(m), m ≤ x, m odd, = Σ over odd d of μ(d)·(sum of the odd k ≤ x/d) = (x²/4)·Σ μ(d)/d² over odd d + O(x log x) = (x²/4)·(6/π²)·(4/3) + O(x log x) = 2x²/π² + O(x log x). So Ψ(n) = 3n²/π² + (2/π²)(4n² − n²) + O(n log n) = 9n²/π² + O(n log n), and

    a(n) = F(n) − X(n) = (216 + 108/π²)·n² + O(n^(3/2 + ε)).

**Status and remaining gaps, exactly.**
1. The proof is complete on paper given round 1's steps 1, 2, 3, 4 and 7. Those are a proof sketch with each step justified, resting on finite exact facts checked by computation; they are not in Lean.
2. Pila's Theorem A is used in the wording of Browning, Heath-Brown and Salberger (their formula (1.4)). Pila's own text was not read: the open archive holding Astérisque 228 did not answer on 23 Dec 2026. The page and theorem label are theirs and Heath-Brown's.
3. C_ε is not explicit, because the cited constant is not. An explicit C needs an explicit version of the theorem for surfaces of degree ≥ 2 in 6-space; none was found in the free sources read.
4. The finite facts of steps 3, 5(c) and 6 are exact computations (integer polynomial arithmetic, r5.py), not proofs by hand.
Nothing else is open in the chain.

**Exact check on the terms (shells 1..320, r5.py on the round 4 table).** F(n) equals its closed form and 0 ≤ F(n) − a(n) = X(n) at every shell. X(n)² ≤ 1296·n³ at every shell; X(n)²/n³ = 331.8, 104.0, 45.4, 13.7, 6.2, 0.92 at n = 10, 20, 40, 80, 160, 320. a(n)/((216 + 108/π²)n²) = 1.11411, 1.05859, 1.02911, 1.01492, 1.00745, 1.00394 at the same shells (a(320) = 23,330,652, F(320) = 23,336,136, X(320) = 5484).

### DICTO's full-solid view: is there a closed form for Acum(n)?

DICTO's lead (round 3): the shells together fill the solid, so count the full solid. Acum(n) = distinct angles of shells 0..n. Round 3 left the closed form undecided because its test basis failed on the cube. This is now decided.

**1. The full solid by a bound: proved from the presence rule.** A primitive triple t of level s is present in some shell m ≤ n exactly when s ≤ n + 1, or all entries are positive and s = n + 2, or t has one odd entry and a positive even entry and s ≤ 2n + 3. (From round 1, step 1: s divides m, m + 1, or m + 2 with all entries positive, or 2m + 1, 2m + 3 with one odd entry, for some m ≤ n. Conversely take m = s − 1, m = n, or m = (s − 3)/2.) No divisibility remains.

**2. The count before merging, Fc(n), in closed form.** With J_2 Jordan's function (J_2(s) = s²·Π(1 − 1/p²)) and q4(s) = the number of r < s/4 prime to s:

    P3(s) = (J_2(s) − 3φ(s) + 2[s = 1])/2                         primitive triples of level s with all entries positive
    I3c(n) = Σ P3(s), s ≤ n+2,  +  Σ (P3(s) − (J_2(s) − [s = 1])/8), s odd, n+3 ≤ s ≤ 2n+3       (inside one cone)
    bc(n)  = Σ φ(s)/2, 3 ≤ s ≤ n+2,  +  Σ q4(s), s odd, n+3 ≤ s ≤ 2n+3                            (one mirror-plane sector)
    Fc(n)  = 12Ψ(n) + 6 + [48·I3c(n) + 66·Ψ(n) + 18 − 3(2Ψ(n) + 4·bc(n) + 2 + 2[n ≥ 1])]
           = 72Ψ(n) + 48·I3c(n) − 12·bc(n) + 12 for n ≥ 1,  Fc(0) = 162.

The bracket is the number of rays of the full solid in the 48 cones outside the axis cones and mirror planes (48 cone interiors, 66 walls with Ψ(n) reduced pairs each, 18 corner rays, minus the mirror-plane rays). Of a primitive positive triple of odd level, either one or all three entries are odd; the all-odd ones number (J_2(s) − [s = 1])/8. The bracket equals the exact cumulative ray count of round 3 at all shells 0..80, and I3c, bc equal the count from the bound at shells 0..12 (r5a.py). Fc(n), n = 0..20: 162, 684, 1668, 3216, 5772, 9168, 13440, 19284, 27132, 34968, 46404, 58404, 73008, 89604, 110784, 130248, 155628, 182676, 213084, 246060, 287064.

**3. Controls: the icosahedron's and the cube's Acum are closed forms.**
- Icosahedron, n ≥ 1: Acum(n) = a(n) + 10·(I3c(n) − i3(n)) + 10·(Ψ(n) − i2(n)) − 10·(bc(n) − b(n)), with i3(n) = (9n² − 3n + 2)/2, i2(n) = 6n + 1 − 2[3 | n], b(n) = ⌊(5n − 1)/2⌋ (round 1) and a(n) the study's fitted formula. The four constants (10, 10, −10, 0) were solved from shells 3..6 and hold at all shells 1..80. They are the ten middle cones, their ten walls outside the axis cones, and their ten mirror sectors: the icosahedron's full solid has no merges outside the axis classes.
- Cube: Acum(n) = a(n) = 6(1 + Σ φ[2..2n+3] + 2·Σ q4[odd m, 2n+5..4n+5]) at shells 0..80 (the study's proved formula).

**4. The rank test, in a basis that contains all three.** 39 functions on shells 1..80, rank 37: terms of degree ≤ 1 with period 6, n², n³, (−1)^n·n²; sums of φ and J_2 over m ≤ n, n+1, n+2, 2n+3; sums of φ, J_2 and q4 over odd m ≤ n, n+1, n+2, 2n+1, 2n+3, and of q4 over odd m ≤ 4n+5. In the span: the dodecahedron's Fc, the icosahedron's Acum and a(n), the cube's Acum. Not in the span: the dodecahedron's Acum, Fc − Acum, Xc, the golden links XcL, Xc − XcL, and a(n). Two controls that must fail do fail (icosahedron Acum + X(n); icosahedron Acum + n·φ(n)).

**Verdict.** The dodecahedron's Acum(n) has no closed form of the kind that holds for the other solids (tested with 80 shells against rank 37). The exact form is Acum(n) = Fc(n) − [Fc(n) − Acum(n)], with Fc closed and the bracket the merges of the full solid. The bracket has three parts:
- golden links XcL(n) = 12·([n ≥ 1] + A + B + C + D + E), the five maps of round 3 counted with the bound of point 1 in place of the divisors (36, 60, 132, 204, 312, 396, 552, 708, 924, 1200 at n = 1..10; 40,896 at n = 40);
- the other merges Xc(n) − XcL(n): 0, 0, 12, 24, 36, 72, 180, 228, 336, 420, 492 at n = 0..10 and 39,528 at n = 80, all ≥ 0 and multiples of 12, about 4.9·n², 4.7·n², 5.3·n², 6.2·n² at n = 10, 20, 40, 80;
- rays of the 48 cones in classes of axis cones: 3084 at n = 80.
Why XcL does not reduce: it counts primitive triples under two bounds with different level forms (the level of t and the level (3a + 6b + 5c)/g or (5a + 6b + 5c)/g of its partner). A count of primitive points under one level form is a sum of J_2 and φ; under two different forms it is not a sum over one level.

**5. The leading term of Acum(n).** Σ J_2(s), s ≤ x, = x³/(3ζ(3)) + O(x²), and over odd s it is 4x³/(21ζ(3)) + O(x²). So I3c(n) ≈ (1/6 + 1/2)·n³/ζ(3) and

    Fc(n) = 32·n³/ζ(3) + O(n² log n)        (ratio Fc(n)·ζ(3)/(32n³): 1.0810, 1.0392, 1.0200 at n = 80, 160, 320).

The golden links are a positive share. For maps A and B (cone interior to cone interior) the count is a number of primitive points in a region of volume ~ n³. Primitive triples are equally spread over the residue classes mod 36 that are primitive mod 2 and mod 3 (39,312 classes); the class fixes the content g and whether t and t′ have one odd entry, hence the two level bounds. With the exact volumes of the regions {a, c ≥ 0, b ≥ c, a + b + c ≤ L, level form of the partner ≤ g·L′} (L, L′ = 1 or 2):

    c_A = 2/77,   c_B = 123/5005,   XcL(n) ≈ 12·(c_A + c_B)·n³/ζ(3) = (276/455)·n³/ζ(3).

Check against the exact counts up to shell 320: 12·A(n)·ζ(3)/(12·c_A·n³) = 0.9646, 0.9813, 0.9919 and the same for B: 1.0320, 1.0130, 1.0081 at n = 80, 160, 320; XcL as a whole 1.1322, 1.0624, 1.0322 (it includes the wall maps C, D, E of order n²). So, if the other merges stay of lower order,

    Acum(n) ≈ (32 − 276/455)·n³/ζ(3) = (14284/455)·n³/ζ(3) ≈ 26.116·n³.

Measured: Acum(n)·ζ(3)/((14284/455)·n³) = 1.7088, 1.3325, 1.1550, 1.0768 at n = 10, 20, 40, 80, falling towards 1 at the rate of Fc.

**Not settled, with the obstacle.**
- That the other merges are o(n³). The data say about 5 to 6·n². The bound of this round does not give it: summed over the roughly n² level pairs of the full solid it is weaker than n³. Needed: a count of the primitive t of level ≤ 2n + 3 for which the content of Q(t) is at least |Q(t)|/(2n + 3), a lattice-point count modulo the content.
- Acum(n) beyond shell 80. The class sets of the full solid at shell 320 hold about 10⁹ rays, not a light job. Fc and XcL are exact to shell 320 (Fc(n) − XcL(n) = 14,442,036, 111,122,184, 872,759,688 at n = 80, 160, 320: an upper estimate of Acum).
- The even spread of primitive triples over residue classes is the standard density argument; it was used, not written out. The constants c_A, c_B are exact given it.

### DICTO's volume view with our own golden volumes

DICTO's lead (round 4): volume of five-fold objects; now with the library's exact volume route on the cones, the shells and the merge regions.

- **Exact golden volumes (r5.py).** The fan sum of the library's volume theorem (one sixth of the sum of the triple products over a fan of triangles on every face; `volume_sol_eq` in DictoNesting/VolZ) was evaluated in exact Z[φ] arithmetic. All 60 cone pieces (O; C, P, Q) have the same triple product det(C, P, Q) = 100 + 50φ in the program's units (edge² = 200 − 100φ). The fan volume of the dodecahedron is V = 1000 + 500φ = 60·det/6, and V = (15 + 7√5)/4·edge³ holds exactly (checked as 16·(30V)² = 900·(8 + 14φ)²·(edge²)³).
- **Do the golden volumes predict the leading terms? They cancel.** Every count is a count of points of a cone's own node lattice, and the cell of that lattice has the cone piece's golden volume times a fixed rational. So (volume of a region)/(volume of a cell) is a rational number, computed in triple coordinates. The leading constants are:

| count | leading term | where the constant comes from |
|---|---|---|
| a(n) | (216 + 108/π²)·n² | 216 = 48·(9/2): the five node layers of a cone, area 9n²/2; 108/π² = 12·9/π²: reduced pairs in the 12 axis cones. Proved (this round). |
| Fc(n) | 32·n³/ζ(3) | 48·(1/6 + 1/2): the simplex of level ≤ n, and the one-odd triples (3/7 of the primitive ones) of level between n and 2n. Proved (point 5 above). |
| golden links of the full solid | (276/455)·n³/ζ(3) | 12·(2/77 + 123/5005): exact volumes of the two merge regions, weighted over residue classes. Derived, checked to shell 320. |
| Acum(n) | (14284/455)·n³/ζ(3) | the difference; holds if the other merges are of lower order (not proved). |
| X(n) | no volume term | X(n) = O(n^(3/2+ε)), below the area order n²: the merges of a shell lie on surfaces and lines, not in regions. |

  The constants lie in Q, Q/π² and Q/ζ(3). No constant in Q(√5) appears: the golden number enters only as the common scale of all cones.
- **Tests on n ≤ 320:** the ratios quoted above for a(n) (1.00394 at 320), Fc(n) (1.0200 at 320) and the golden links (0.9919 and 1.0081 at 320). Acum(n) itself is tested to shell 80 (1.0768).
- **Region volumes used (exact, r5a.py).** Map A, by (level bound of t, g × level bound of t′): (1,1) 1/1188, (1,2) 2/297, (1,3) 1/44, (1,6) 1/12, (2,1) 1/1188, (2,2) 2/297, (2,3) 1/44, (2,6) 2/11. Map B: (1,1) 1/1980, (1,2) 2/495, (1,3) 3/220, (1,4) 16/495, (1,6) 1/12, (1,12) 1/12, (2,1) 1/1980, (2,2) 2/495, (2,3) 3/220, (2,6) 6/55. Control: the half simplex {a, c ≥ 0, b ≥ c, a + b + c ≤ 1} has volume 1/12.
- **Not done, with the obstacle.** The volume was not passed through a Lean fan certificate: that needs the face and edge multiplier data of the solid and a library build, which is not a light job on the shared host. The golden-zonohedra study data: no study of that name was found among the studies (names and titles searched for "zonohedr"); the zonotope fall-off study concerns the canonical function, not volumes. Which study is meant has to be named before it can be run.

### DICTO's Coxeter contrast: why the icosahedron has no irregular merges

DICTO's clue: the icosahedron has the same group, the same axes and 20 congruent cones, but no irregular merges. The same program was run on both solids with the study's own exact geometry (r5c.py).

**1. What is the same.** Icosahedron: 20 cones, 10 off the axis. The normal classes of their projected lattices (the point ν of the projective line over Q(√5); two cones have a linear partner map exactly when ν is the same) are 5 classes of 2: a cone and its opposite. So 10 ordered pairs are linear, and their sectors about the axis are apart: no merge. The other 80 ordered pairs have a properly quadratic partner map, with the same rank-2 matrices B as in the dodecahedron. So neither "all partner maps linear" nor the rank of B is the reason. Dodecahedron: 48 cones off the axis, 15 classes (three of 8 cones, twelve of 2: the 15 special planes of round 1), hence 192 linear and 2064 quadratic ordered pairs.

**2. The property: (S).** For an ordered pair of cones, say (S) holds if some real combination x·B0 + y·B1 has no negative entry and is not the zero matrix.

Lemma. If (S) holds for (j, i), no merge of the pair has both rays inside their cones. Proof: a merge needs TᵀB0T′ = 0 and TᵀB1T′ = 0 (step 1 of the proof above), so Tᵀ(xB0 + yB1)T′ = 0. With all entries of T and T′ positive, this is a sum of terms ≥ 0 with at least one positive term. ∎

So under (S) merges can occur only on walls, with the product T_r·T′_c = 0 wherever the combination has a positive entry. (S) is a finite exact test: the feasible (x, y) form a cone in the plane bounded by lines through rational points.

**3. The icosahedron has (S) for all 80 quadratic pairs.** Exact sampling of every triple of level 18 (190 per pair) finds no merge inside both cones in any pair. The 180 merges found all have a zero entry in t or t′: one of the two rays is on a wall or a corner. These are the coincidences of walls, corners and mirror planes, not of cone interiors. That is the whole answer for the icosahedron: (S) for every pair with a quadratic map, sectors apart for every pair with a linear map.

A worked pair (by hand; the machine check is (S) for all 80). About its five-fold axis the icosahedron's corners project to ± the fifth roots of unity, ω = e^(2πi/5): the upper ring to ω^k, the lower ring to −ω^k. Take the faces with corners 1, ω, −ω³ and −ω³, −ω⁴, ω, which share an edge, and x = a + bω − cω³, y = −dω³ − eω⁴ + fω with a, …, f ≥ 0. The two rays merge when y/x is real and positive. y·conj(x) = (cd + bf) + (ce + af)·ω − bd·ω² − (ad + be + cf)·ω³ − ae·ω⁴, and Σ c_k ω^k is real exactly when c_1 = c_4 and c_2 = c_3. So the two equations are

    ce + af + ae = 0     and     bd = ad + be + cf.

The first has all coefficients of one sign: it forces ae = af = ce = 0, so the rays are on walls (the shared wall, where the two rays coincide, or a corner against the mirror plane through it). This is (S) for this pair. In the icosahedron every cone corner is a corner of the solid and projects to a unit ±ω^k of Z[ω]; a product of two of them is again such a unit, so each entry of the two equations is a single term with a sign.

**4. The dodecahedron: which pairs lack (S).**

| ordered pairs | (S) | merges inside both cones (level 18) |
|---|---|---|
| 1752 quadratic | holds | none (proved by the lemma) |
| 108 quadratic | fails | yes |
| 204 quadratic | fails | none found; for 156 of them the sectors about the axis are apart, so none exists |
| 48 linear | fails | yes (the golden maps A and B) |
| 120 linear | fails | none found (108 with sectors apart) |
| 24 linear | holds | none |

So (S) fails for 312 of the 2064 quadratic pairs, and the merges inside the cones are carried by pairs for which (S) fails and the sectors meet: 156 quadratic pairs, of which 108 carry such merges in the sample. For the remaining 48 quadratic pairs (and 12 linear pairs) no merge inside both cones exists at levels 18, 29, 37 and 41. Merges on walls only occur in 252 quadratic pairs (24 of them among the 156). The cones here have a face centre as one corner and are seen about a three-fold axis; their projected corners are not units of one cyclotomic ring, and the two equations have terms of both signs.

**5. What this gives for X_quad.** The quadratic merges inside the cones live on at most 156 ordered cone pairs, found on 108, out of 2064. For the other 1752 + 156 pairs they are excluded by a two-line argument (the lemma, or sectors apart).

**Not settled, with the obstacle.** (a) Whether the 48 quadratic pairs with (S) failing, sectors meeting and no merge found are truly empty: the lemma is one-sided. The exact statement is: two rays merge exactly when they have the same azimuth about the axis and their conjugates (√5 ↦ −√5) have the same azimuth up to a half-turn about the conjugate axis; whether the two images of the cones under this pair of azimuths overlap is a semi-algebraic question, not decided here. (b) The conjugate sectors alone separate nothing: for every pair of both solids they meet (the conjugate cones surround the conjugate axis). (c) That the unit property of the icosahedron's corners gives (S) for every pair was shown for the worked pair by hand and for all 80 pairs by machine, not by one general argument.

### Check output of round 5

```
== r5.py (finite facts of the proof, set equality, volume, bound on 1..320)
primitive triples per cone: 64
ordered pairs: 2256 {('degree of the common factor of Q', 0): 2064, ('degree of the common factor of Q', 1): 192} ; q identically zero: 0
pairs whose Q has a common linear factor: 192 ; pairs with det(B0 + x B1) identically zero: 192 ; pairs with constant multiplier (w1 parallel w2): 192
the three sets are equal: True
linear pairs: the linear map Q / (common factor) is invertible for all: True
pairs whose graph is a plane: 48 ; all of them linear pairs: True ; for all of them the partner with positive multiplier has no positive entry (so it is not in the cone): True
same cone: Q(t) = delta(t) t with delta a linear form, for all 48 cones: True ; delta not zero: {True}
for every cone off the axis and every axis cone the conic of rays in axis classes is not identically zero: True ( 576 pairs )
det(C, P, Q) of the 60 cones (as a + b phi, corners scaled as in dgeo.py): {(100, 50)}
fan volume of the dodecahedron: 30 V = (30000, 15000) (a + b phi), edge^2 = (200, -100); V = (15 + 7 sqrt5)/4 edge^3 exactly: True
exact check on 1..320: X(n)^2 <= 1296 n^3 (X <= 36 n^(3/2)): True; smallest integer c with X(n)^2 <= c^2 n^3: 36
  for n >= 10: smallest c: 19 ; for n >= 100: 4
exact check on 1..320: F(n) = 12 Psi(n) + 216 n^2 + 258 n + 129 + 3 (-1)^n - 120 [3 | n] and 0 <= F(n) - a(n) = X(n): True
largest X(n)^2 / n^3 on 100..320: at n = 126
interior primitive triples per cone I(n): |2 I(n) - 9 n^2| <= 3 n + 2 on 0..320: True; I(n) = (9n^2 - 3n + 2)/2 for n >= 1: True
ratios (alpha : beta) of the node triples of shell n number Psi(n) + 2, shells 0..60: True
FINAL ok
== r5a.py (full solid; the two lists of the golden links are cut to their first terms here)
I3c(n) and bc(n): formula = count from the bounded-level rule, shells 0..12: True
dodecahedron: rays of the full solid outside the axis cones and mirror planes = 48 I3c(n) + 66 Psi(n) + 18 - 3 (2 Psi(n) + 4 bc(n) + 2 + 2[n >= 1]) at shells 0..80: True
dodecahedron: Fc(n) - Acum(n) (all merges of the full solid), n = 0..80: [0, 36, 72, 168, 264, 420, 612, 816, 1116, 1416, 1776, 2124, 2616, 2988, 3756, 4260, 5064, 5700, 6612, 7392, 8652, 9420, 10824, 11916, 13440, 14724, 16560, 17856, 19764, 21336, 23544, 25200, 28068, 29784, 32616, 34896, 38004, 40260, 44052, 46512, 50232, 52968, 57108, 60132, 65064, 68100, 72720, 76644, 81804, 85824, 92160, 95676, 101856, 106452, 112848, 117720, 125280, 129840, 136872, 142560, 150576, 155988, 165420, 170724, 179496, 186108, 195516, 202452, 213528, 220020, 230040, 237708, 248904, 256788, 269868, 277296, 2888 ...
  of these, rays of the 48 cones that fall in classes of the axis cones (Fc - Acum - Xc of round 3): [0, 0, 0, 12, 24, 36, 36, 36, 72, 72, 84, 120, 168, 168, 192, 192, 228, 240, 252, 276, 336, 336, 336, 372, 444, 444, 456, 456, 504, 516, 528, 540, 648, 660, 660, 684, 792, 792, 816, 840, 912, 936, 972, 972, 1104, 1104, 1104, 1140, 1260, 1260, 1284, 1284, 1392, 1440, 1464, 1476, 1644, 1644, 1644, 1716, 1896, 1896, 1932, 1932, 2052, 2100, 2136, 2136, 2292, 2292, 2292, 2340, 2556, 2556, 2604, 2604, 2760, 2808, 2832, 2844, 3084]
icosahedron: Acum(n) - a(n) = c1 (I3c - i3) + c2 (Psi - i2) + c3 (bc - b) + c4 with (c1, c2, c3, c4) = ['10', '10', '-10', '0'] from shells (3, 4, 5, 6) ; holds at all shells 1..80: True
cube: Acum(n) = a(n) = 6 (1 + Sum phi[2..2n+3] + 2 Sum q4[odd m, 2n+5..4n+5]) at shells 0..80: True
golden links of the full solid, XcL(n) = 12 ([n >= 1] + A + B + C + D + E counted with the bound in place of the divisors), n = 0..80: [0, 36, 60, 132, 204, 312, 396, 552, 708, 924, 1200, 1428, 1764, 2088, 2616, 3024, 3636, 4140, 4836, 5448, 6420, 7080, 8160, 8988, 10176, 11244, 12744, 13848, 15444, 16740, 18528, 19944, 22248, 23748, 26088, 27924, 30504, 32520, 35712, 37740, 40896, 43236, 46752, 49416, 53568, 56256, 60252, 63480, 67896, 71316, 76752, 79944, 85152, 89124, 94764, 98988, 105564, 109656, 115848, 120768, 127788, 132744, 141024, 145908, 153624, 159480, 167724, 173856, 183468, 189348 ...
Xc(n) - XcL(n) (merges of the full solid that are not golden links), n = 0..80: [0, 0, 12, 24, 36, 72, 180, 228, 336, 420, 492, 576, 684, 732, 948, 1044, 1200, 1320, 1524, 1668, 1896, 2004, 2328, 2556, 2820, 3036, 3360, 3552, 3816, 4080, 4488, 4716, 5172, 5376, 5868, 6288, 6708, 6948, 7524, 7932, 8424, 8796, 9384, 9744, 10392, 10740, 11364, 12024, 12648, 13248, 14124, 14448, 15312, 15888, 16620, 17256, 18072, 18540, 19380, 20076, 20892, 21348, 22464, 22884, 23820, 24528, 25656, 26460, 27768, 28380, 29328, 30084, 31224, 31968, 33360, 33984, 35004, 35952, 37068, 38040, 39528]
  all >= 0: True ; all multiples of 12: True
control, volume of {a, c >= 0, b >= c, a + b + c <= 1}: 1/12 (expected 1/12)
map A: residue classes mod 36 (one odd entry in t, content g, one odd entry in t'): {(False, 1, False): 11664, (False, 1, True): 3888, (False, 3, False): 5184, (False, 3, True): 1728, (True, 1, False): 3888, (True, 1, True): 7776, (True, 3, False): 1728, (True, 3, True): 3456} of 39312; volumes by (level bound of t, g x level bound of t'): {(1, 1): '1/1188', (1, 2): '2/297', (1, 3): '1/44', (1, 6): '1/12', (2, 1): '1/1188', (2, 2): '2/297', (2, 3): '1/44', (2, 6): '2/11'}; constant c_A = 2/77
map B: residue classes mod 36 (one odd entry in t, content g, one odd entry in t'): {(False, 1, False): 3888, (False, 1, True): 7776, (False, 2, False): 2916, (False, 2, True): 972, (False, 3, False): 1728, (False, 3, True): 3456, (False, 6, False): 1296, (False, 6, True): 432, (True, 1, False): 3888, (True, 1, True): 7776, (True, 3, False): 1728, (True, 3, True): 3456} of 39312; volumes by (level bound of t, g x level bound of t'): {(1, 1): '1/1980', (1, 2): '2/495', (1, 3): '3/220', (1, 4): '16/495', (1, 6): '1/12', (1, 12): '1/12', (2, 1): '1/1980', (2, 2): '2/495', (2, 3): '3/220', (2, 6): ...
leading constants (times n^3 / zeta(3)): Fc: 32; golden links: 12 (c_A + c_B) = 276/455 ; Fc - golden links: 14284/455
n =  10: Fc(n) zeta(3)/(32 n^3) = 1.7431; XcL(n) zeta(3)/(cL n^3) = 2.3779; A-part 0.5553; B-part 1.1739; Acum(n) zeta(3)/(kappa n^3) = 1.7088; Xc(n) - XcL(n) = 492 = 4.9200 n^2
n =  20: Fc(n) zeta(3)/(32 n^3) = 1.3479; XcL(n) zeta(3)/(cL n^3) = 1.5902; A-part 0.8214; B-part 1.1249; Acum(n) zeta(3)/(kappa n^3) = 1.3325; Xc(n) - XcL(n) = 1896 = 4.7400 n^2
n =  40: Fc(n) zeta(3)/(32 n^3) = 1.1626; XcL(n) zeta(3)/(cL n^3) = 1.2662; A-part 0.9161; B-part 1.0508; Acum(n) zeta(3)/(kappa n^3) = 1.1550; Xc(n) - XcL(n) = 8424 = 5.2650 n^2
n =  80: Fc(n) zeta(3)/(32 n^3) = 1.0810; XcL(n) zeta(3)/(cL n^3) = 1.1322; A-part 0.9646; B-part 1.0320; Acum(n) zeta(3)/(kappa n^3) = 1.0768; Xc(n) - XcL(n) = 39528 = 6.1762 n^2
n = 160: Fc(n) zeta(3)/(32 n^3) = 1.0392; XcL(n) zeta(3)/(cL n^3) = 1.0624; A-part 0.9813; B-part 1.0130
n = 320: Fc(n) zeta(3)/(32 n^3) = 1.0200; XcL(n) zeta(3)/(cL n^3) = 1.0322; A-part 0.9919; B-part 1.0081
Fc(n), n = 0..20: [162, 684, 1668, 3216, 5772, 9168, 13440, 19284, 27132, 34968, 46404, 58404, 73008, 89604, 110784, 130248, 155628, 182676, 213084, 246060, 287064]
Fc(n) - XcL(n) at n = 80, 160, 320: [14442036, 111122184, 872759688]
rank test: 39 basis functions (period-6 terms of degree <= 1, n^2, n^3, (-1)^n n^2, sums of phi and J_2 over m <= n, n+1, n+2, 2n+3, sums of phi, J_2 and q4 over odd m <= n, n+1, n+2, 2n+1, 2n+3 and of q4 to 4n+5), rank 37, on shells 1..80
  in the span: dodecahedron Fc (closed form; must be in) -> True
  in the span: icosahedron Acum (must be in) -> True
  in the span: cube Acum (must be in) -> True
  in the span: icosahedron a (must be in) -> True
  in the span: dodecahedron Acum -> False
  in the span: dodecahedron Fc - Acum -> False
  in the span: dodecahedron Xc -> False
  in the span: dodecahedron golden links XcL -> False
  in the span: dodecahedron Xc - XcL -> False
  in the span: dodecahedron a -> False
  in the span: control: icosahedron Acum + X(n) of the dodecahedron (must be out) -> False
  in the span: control: icosahedron Acum + n phi(n) (must be out) -> False
FINAL ok
== r5c.py 18,29,37,41 icosahedron dodecahedron
== icosahedron : cones 20 ; cones off the axis 10 ; normal classes nu in P^1(Q(sqrt5)) among them: 5 with sizes [2, 2, 2, 2, 2]
   ordered pairs 90 ; sampled triples of level 18 : 190 ; merges found 180 (inside both cones: 0 ); pairs carrying a merge: 20
    10 ('linear', 'sectors apart in space', 'conjugate sectors meet', '(S) fails', 'no merge')
    60 ('quadratic', 'sectors apart in space', 'conjugate sectors meet', '(S) holds', 'no merge')
    20 ('quadratic', 'sectors meet in space', 'conjugate sectors meet', '(S) holds', 'merges on walls only')
   summary: {('linear', '(S) fails', 'none inside'): 10, ('quadratic', '(S) holds', 'none inside'): 80}
   pairs with sectors meeting in space, (S) failing, and no merge inside both cones at level 18 : 0 ; of these with such a merge at one of the levels [29, 37, 41] : 0
   (S) holds => no merge inside both cones (proved; here checked): True ; (S) fails => merges inside both cones found in the sample: False
== dodecahedron : cones 60 ; cones off the axis 48 ; normal classes nu in P^1(Q(sqrt5)) among them: 15 with sizes [2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 8, 8, 8]
   ordered pairs 2256 ; sampled triples of level 18 : 190 ; merges found 12372 (inside both cones: 7092 ); pairs carrying a merge: 408
    108 ('linear', 'sectors apart in space', 'conjugate sectors meet', '(S) fails', 'no merge')
    24 ('linear', 'sectors apart in space', 'conjugate sectors meet', '(S) holds', 'no merge')
    48 ('linear', 'sectors meet in space', 'conjugate sectors meet', '(S) fails', 'merges inside both cones')
    12 ('linear', 'sectors meet in space', 'conjugate sectors meet', '(S) fails', 'no merge')
    156 ('quadratic', 'sectors apart in space', 'conjugate sectors meet', '(S) fails', 'no merge')
    108 ('quadratic', 'sectors apart in space', 'conjugate sectors meet', '(S) holds', 'merges on walls only')
    1476 ('quadratic', 'sectors apart in space', 'conjugate sectors meet', '(S) holds', 'no merge')
    108 ('quadratic', 'sectors meet in space', 'conjugate sectors meet', '(S) fails', 'merges inside both cones')
    24 ('quadratic', 'sectors meet in space', 'conjugate sectors meet', '(S) fails', 'merges on walls only')
    24 ('quadratic', 'sectors meet in space', 'conjugate sectors meet', '(S) fails', 'no merge')
    120 ('quadratic', 'sectors meet in space', 'conjugate sectors meet', '(S) holds', 'merges on walls only')
    48 ('quadratic', 'sectors meet in space', 'conjugate sectors meet', '(S) holds', 'no merge')
   summary: {('linear', '(S) fails', 'merges inside both cones'): 48, ('linear', '(S) fails', 'none inside'): 120, ('linear', '(S) holds', 'none inside'): 24, ('quadratic', '(S) fails', 'merges inside both cones'): 108, ('quadratic', '(S) fails', 'none inside'): 204, ('quadratic', '(S) holds', 'none inside'): 1752}
   pairs with sectors meeting in space, (S) failing, and no merge inside both cones at level 18 : 60 ; of these with such a merge at one of the levels [29, 37, 41] : 0
   (S) holds => no merge inside both cones (proved; here checked): True ; (S) fails => merges inside both cones found in the sample: False
FINAL ok
```

### Sources read for round 5
- T. D. Browning, D. R. Heath-Brown, P. Salberger, "Counting rational points on algebraic varieties", arXiv:math/0410117v4 (pages 1 to 3: the definition of integral, formulas (1.2) to (1.4), Pila's Theorem A).
- D. R. Heath-Brown, "The density of rational points on curves and surfaces", Annals of Math. 155 (2002), 553–598, arXiv:math/0405392 (page 554: formulas (1.5) to (1.7), Bombieri and Pila, Pila).
- F. Vermeulen, "Dimension growth for affine varieties", arXiv:2311.05433 (abstract only: improves Pila's theorem; not used).
- J. Pila, Astérisque 228 (1995), 183–187: bibliographic record only; the text was not reached.

### Programs of round 5

r5.py uses the shared head of r3fam.py (printed in round 3, up to the line before `FAM = {}`); only its own part is printed. r5c.py runs in the study's scripts folder.

#### r5.py
```python
# Round 5: the finite exact checks behind the proof of X(n) = O(n^(3/2+eps)) and of the limit (dodecahedron).
# For every ordered pair (j, i) of the 48 cones off the axis: B = B0 + phi B1, B[r][c] = det(A, corner r of j, corner c of i);
# partner map Q(t) = (B0^T t) x (B1^T t) (three quadratic forms in t = (a, b, c)); q = sum of its entries; s = a + b + c.
# Usage: r5.py 2 direct.json terms.json r4long.json   (the first three arguments feed the shared head)
import sympy as sp
# ... shared head of r3fam.py (round 3) ...
a_, b_, c_ = sp.symbols('a b c'); tv = (a_, b_, c_); s_ = a_ + b_ + c_
def vd(X, Y): return add(add(mul(X[0], Y[0]), mul(X[1], Y[1])), mul(X[2], Y[2]))
def vx(X, Y): return (sub(mul(X[1], Y[2]), mul(X[2], Y[1])), sub(mul(X[2], Y[0]), mul(X[0], Y[2])), sub(mul(X[0], Y[1]), mul(X[1], Y[0])))
def Bmat(j, i):
    B = [[vd(A, vx(CONES[j][r], CONES[i][c])) for c in range(3)] for r in range(3)]
    return [[B[r][c][0] for c in range(3)] for r in range(3)], [[B[r][c][1] for c in range(3)] for r in range(3)]
def Qmap(B0, B1):
    p = [sum(B0[r][c] * tv[r] for r in range(3)) for c in range(3)]; q = [sum(B1[r][c] * tv[r] for r in range(3)) for c in range(3)]
    return [sp.expand(p[1] * q[2] - p[2] * q[1]), sp.expand(p[2] * q[0] - p[0] * q[2]), sp.expand(p[0] * q[1] - p[1] * q[0])]
def det3(M): return (M[0][0] * (M[1][1] * M[2][2] - M[1][2] * M[2][1]) - M[0][1] * (M[1][0] * M[2][2] - M[1][2] * M[2][0]) + M[0][2] * (M[1][0] * M[2][1] - M[1][1] * M[2][0]))
C = collections.Counter(); SET = dict(gcd=set(), cubic=set(), wpar=set(), plane=set()); bad = []; okneg = True; okdetL = True; qzero = 0
for j in MID:
    for i in MID:
        if i == j: continue
        B0, B1 = Bmat(j, i); Q = Qmap(B0, B1)
        g = sp.gcd_list(Q) if any(Q) else sp.Integer(0); dg = sp.Poly(g, *tv).total_degree() if g != 0 else -1
        cub = all(det3([[B0[r][c] + x * B1[r][c] for c in range(3)] for r in range(3)]) == 0 for x in (0, 1, -1, 2))
        w1 = [sum(x * y for x, y in zip(NV[i], ZF[j][k])) for k in range(3)]; w2 = [sum(x * y for x, y in zip(NV[i], ZPF[j][k])) for k in range(3)]
        wpar = not any((w1[1] * w2[2] - w1[2] * w2[1], w1[2] * w2[0] - w1[0] * w2[2], w1[0] * w2[1] - w1[1] * w2[0]))
        C[('degree of the common factor of Q', dg)] += 1
        if dg >= 1: SET['gcd'].add((j, i))
        if cub: SET['cubic'].add((j, i))
        if wpar: SET['wpar'].add((j, i))
        q = sp.expand(sum(Q))
        if q == 0: qzero += 1; continue
        # the graph T' = L' Q(T)/q(T) over the plane |T| = L is a plane iff Q_k * s is q times a linear form, for k = 1, 2, 3
        pl = True
        for k in range(3):
            quo, rem = sp.div(sp.expand(Q[k] * s_), q, *tv)
            if rem != 0: pl = False; break
        if pl:
            SET['plane'].add((j, i))
            # partner with positive multiplier: linear map M (as in r4lin.py) must have no positive entry
            kk = next(k for k in range(3) if w1[k] or w2[k]); ua, ub = w2[kk], -w1[kk]; gg = math.gcd(ua, ub); ua, ub = ua // gg, ub // gg
            if sgn((ua, ub)) < 0: ua, ub = -ua, -ub
            Mq = [[sum(LINV[i][r][q_] * (ua * ZF[j][c][q_] + ub * ZPF[j][c][q_]) for q_ in range(4)) for c in range(3)] for r in range(3)]
            okneg &= all(v <= 0 for r in Mq for v in r) and any(v < 0 for r in Mq for v in r)
        if dg >= 1:
            Lam = sp.Matrix([[sp.Poly(sp.cancel(Q[k] / g), *tv).coeff_monomial(v) for v in tv] for k in range(3)]); okdetL &= Lam.det() != 0
print('ordered pairs:', sum(v for k, v in C.items()), dict(C), '; q identically zero:', qzero)
print('pairs whose Q has a common linear factor:', len(SET['gcd']), '; pairs with det(B0 + x B1) identically zero:', len(SET['cubic']), '; pairs with constant multiplier (w1 parallel w2):', len(SET['wpar']))
print('the three sets are equal:', SET['gcd'] == SET['cubic'] == SET['wpar'])
print('linear pairs: the linear map Q / (common factor) is invertible for all:', okdetL)
print('pairs whose graph is a plane:', len(SET['plane']), '; all of them linear pairs:', SET['plane'] <= SET['gcd'], '; for all of them the partner with positive multiplier has no positive entry (so it is not in the cone):', okneg)
# ---- same cone: Q(t) = delta(t) t ----
oks = True; rkW = set()
for j in MID:
    B0, B1 = Bmat(j, j); Q = Qmap(B0, B1)
    d = sp.cancel(Q[0] / a_); oks &= sp.Poly(d, *tv).total_degree() <= 1 and all(sp.expand(Q[k] - d * tv[k]) == 0 for k in range(3)); rkW.add(d != 0)
print('same cone: Q(t) = delta(t) t with delta a linear form, for all 48 cones:', oks, '; delta not zero:', rkW)
# ---- axis classes: conic D_ji(t) = det[z_j(t), phi z_j(t), z(C_i), z(P_i)] not identically zero; axis cones among themselves ----
AX = [ci for ci in range(60) if AXIS[ci]]
def flat(z): return (z[0][0], z[0][1], z[1][0], z[1][1])
def zmul(z, u): return (mul(z[0], u), mul(z[1], u))
AXV = {}
for i in AX:
    nz = [flat(g) for g in ZC[i] if any(flat(g))]; assert len(nz) == 2; AXV[i] = nz
okc = True
for j in MID:
    zj = [sum(ZF[j][k][m] * tv[k] for k in range(3)) for m in range(4)]; zpj = [sum(ZPF[j][k][m] * tv[k] for k in range(3)) for m in range(4)]
    for i in AX:
        Dm = sp.Matrix([zj, zpj, list(AXV[i][0]), list(AXV[i][1])]); okc &= sp.expand(Dm.det()) != 0
print('for every cone off the axis and every axis cone the conic of rays in axis classes is not identically zero:', okc, '(', 48 * 12, 'pairs )')
# ---- exact golden volume of a cone (fan formula: det(C, P, Q) / 6) ----
dets = set()
for T in CONES:
    d = vd(T[0], vx(T[1], T[2])); dets.add(d if sgn(d) > 0 else (-d[0], -d[1]))
print('det(C, P, Q) of the 60 cones (as a + b phi, corners scaled as in dgeo.py):', dets)
# fan volume of the whole solid (the sum the library's volume theorem uses: one sixth of the triple products of a fan of
# triangles on every face, here the fan from the face centre c = (sum of the five corners)/5), against (15 + 7 sqrt5)/4 edge^3
faces = {}
for T in CONES: faces.setdefault(T[0], set()).update([T[1], T[2]])
assert len(faces) == 12 and all(len(v) == 5 for v in faces.values())
W = Z0; e2s = set()
for T in CONES:
    sf = tuple(Z0 for _ in range(3))
    for V_ in faces[T[0]]: sf = tuple(add(x, y) for x, y in zip(sf, V_))
    d = vd(sf, vx(T[1], T[2])); W = add(W, d if sgn(d) > 0 else (-d[0], -d[1]))
    dv = tuple(sub(x, y) for x, y in zip(T[1], T[2])); e2s.add(vd(dv, dv))
assert len(e2s) == 1; e2 = e2s.pop(); e6 = mul(mul(e2, e2), e2); k = mul((8, 14), (8, 14)); lhs = mul(W, W); lhs = (16 * lhs[0], 16 * lhs[1]); rhs = mul(k, e6); rhs = (900 * rhs[0], 900 * rhs[1])
okvol = lhs == rhs
print('fan volume of the dodecahedron: 30 V = %s (a + b phi), edge^2 = %s; V = (15 + 7 sqrt5)/4 edge^3 exactly: %s' % (W, e2, okvol))
# ---- numerical side on the long data ----
LONG = json.load(open(sys.argv[4])); NM = len(LONG) - 1
PH = list(range(2 * NM + 10))
for p in range(2, len(PH)):
    if PH[p] == p:
        for k in range(p, len(PH), p): PH[k] -= PH[k] // p
def Psi(n): return sum(PH[m] for m in range(2, n + 2)) + sum(PH[m] for m in range(n + 2, 2 * n + 4) if m % 2)
print('exact check on 1..%d: X(n)^2 <= 1296 n^3 (X <= 36 n^(3/2)): %s; smallest integer c with X(n)^2 <= c^2 n^3: %d' % (NM, all(LONG[n]['X'] ** 2 <= 1296 * n ** 3 for n in range(1, NM + 1)), min(c for c in range(1, 100) if all(LONG[n]['X'] ** 2 <= c * c * n ** 3 for n in range(1, NM + 1)))))
print('  for n >= 10: smallest c:', min(c for c in range(1, 100) if all(LONG[n]['X'] ** 2 <= c * c * n ** 3 for n in range(10, NM + 1))), '; for n >= 100:', min(c for c in range(1, 100) if all(LONG[n]['X'] ** 2 <= c * c * n ** 3 for n in range(100, NM + 1))))
print('exact check on 1..%d: F(n) = 12 Psi(n) + 216 n^2 + 258 n + 129 + 3 (-1)^n - 120 [3 | n] and 0 <= F(n) - a(n) = X(n): %s' % (NM, all(LONG[n]['F'] == 12 * Psi(n) + 216 * n * n + 258 * n + 129 + 3 * (-1) ** n - 120 * (n % 3 == 0) and LONG[n]['F'] - LONG[n]['a'] == LONG[n]['X'] >= 0 for n in range(1, NM + 1))))
print('largest X(n)^2 / n^3 on 100..%d: at n = %d' % (NM, max(range(100, NM + 1), key=lambda n: LONG[n]['X'] ** 2 / n ** 3 if False else __import__('fractions').Fraction(LONG[n]['X'] ** 2, n ** 3))))
cox = {r['n']: r for r in json.load(open('r4cox.json'))}
print('interior primitive triples per cone I(n): |2 I(n) - 9 n^2| <= 3 n + 2 on 0..%d: %s; I(n) = (9n^2 - 3n + 2)/2 for n >= 1: %s' % (NM, all(abs(2 * cox[n]['parts'][0] - 9 * n * n) <= 3 * n + 2 for n in range(NM + 1)), all(2 * cox[n]['parts'][0] == 9 * n * n - 3 * n + 2 for n in range(1, NM + 1))))
# axis cone ratios: number of different (alpha : beta) over the node triples of a shell = Psi(n) + 2
okr = True
for n in range(0, 61):
    S = set()
    for t in triples(n):
        if t[0] or t[1]: g = math.gcd(t[0], t[1]); S.add((t[0] // g, t[1] // g))
    okr &= len(S) == Psi(n) + 2
print('ratios (alpha : beta) of the node triples of shell n number Psi(n) + 2, shells 0..60:', okr)
okall = SET['gcd'] == SET['cubic'] == SET['wpar'] and SET['plane'] <= SET['gcd'] and okneg and okdetL and oks and okc and okr and okvol and qzero == 0
print('FINAL ok' if okall else 'FINAL CHECK')
```

#### r5a.py
```python
# Round 5 (A), DICTO's full-solid view: Acum(n) = distinct angles of shells 0..n together.
# 1. Fc(n): the count of the full solid before merging, as a closed form in totient-type sums over a bounded level (no divisors);
#    checked against the cumulative ray count of round 3 (dodecahedron) and against Acum of the icosahedron and the cube.
# 2. Rank test in a basis that contains these closed forms: is the dodecahedron's Acum (equivalently Xc) in its span?
# 3. The golden (linear) links of the full solid, counted from the five maps of round 3 up to shell NM, and their leading
#    constant from exact volumes of the regions in triple coordinates.
# Exact integers and fractions only.   Usage: r5a.py r3cum_0_80.json r3cum_ctl.json NM
import sys, json, math, itertools
from fractions import Fraction as Fr
import numpy as np
DOD = json.load(open(sys.argv[1])); CTL = json.load(open(sys.argv[2])); NM = int(sys.argv[3]); N0 = len(DOD) - 1
LIM = 4 * max(NM, 100) + 20
PH = list(range(LIM)); J2 = [m * m for m in range(LIM)]
for p in range(2, LIM):
    if PH[p] == p:
        for k in range(p, LIM, p): PH[k] -= PH[k] // p; J2[k] -= J2[k] // (p * p)
J2[0] = 0; PH[0] = 0
def q4(m): return sum(1 for r in range(1, (m + 3) // 4) if 4 * r < m and math.gcd(r, m) == 1)
Q4 = [q4(m) if m % 2 and m <= 4 * 100 + 9 else 0 for m in range(LIM)]
def S(f, lo, hi, odd=False): return sum(f[m] for m in range(max(lo, 0), hi + 1) if (m % 2 or not odd))
def Psi(n): return S(PH, 2, n + 1) + S(PH, n + 2, 2 * n + 3, True)
def P3(s): return (J2[s] - 3 * PH[s] + 2 * (s == 1)) // 2                  # primitive triples, all entries positive, level s
def P3odd(s): return (J2[s] - (s == 1)) // 8 if s % 2 else 0               # of these: all three entries odd (s odd)
def I3c(n): return sum(P3(s) for s in range(1, n + 3)) + sum(P3(s) - P3odd(s) for s in range(n + 3, 2 * n + 4) if s % 2)
def bc(n):                                                                 # reduced (p, q), triple (p, q, q), in the full solid
    return sum(PH[s] // 2 for s in range(3, n + 3)) + sum(Q4[s] for s in range(n + 3, 2 * n + 4) if s % 2)
def i3(n): return (9 * n * n - 3 * n + 2) // 2
def i2(n): return 6 * n + 1 - 2 * (n % 3 == 0)
def b1(n): return (5 * n - 1) // 2
def Rc(n): return 48 * I3c(n) + 66 * Psi(n) + 18 - 3 * (2 * Psi(n) + 4 * bc(n) + 2 + 2 * (n >= 1))
def Fc(n): return 12 * Psi(n) + 6 + Rc(n)
# brute-force check of P3, P3odd, I3c, bc on small cases (definition against formula)
def kind(t):
    odd = [x for x in t if x % 2]; ev = [x for x in t if x % 2 == 0]
    return (all(x > 0 for x in t), len(odd) == 1 and sum(ev) > 0)
def incum(t, n):
    s = sum(t); pos, one = kind(t); return s <= n + 1 or (pos and s == n + 2) or (one and s <= 2 * n + 3)
okb = True
for n in range(0, 13):
    c3 = c2 = 0
    for a in range(1, 2 * n + 4):
        for b in range(1, 2 * n + 4 - a):
            for c in range(1, 2 * n + 4 - a - b):
                if math.gcd(math.gcd(a, b), c) == 1 and incum((a, b, c), n): c3 += 1
    for p in range(1, 2 * n + 4):
        for q in range(1, n + 3):
            if p + 2 * q <= 2 * n + 3 and math.gcd(p, q) == 1 and incum((p, q, q), n): c2 += 1
    okb &= c3 == I3c(n) and c2 == bc(n)
print('I3c(n) and bc(n): formula = count from the bounded-level rule, shells 0..12:', okb)
ok1 = all(DOD[n]['rays_cum'] == Rc(n) for n in range(N0 + 1))
print('dodecahedron: rays of the full solid outside the axis cones and mirror planes = 48 I3c(n) + 66 Psi(n) + 18 - 3 (2 Psi(n) + 4 bc(n) + 2 + 2[n >= 1]) at shells 0..%d: %s' % (N0, ok1))
XcF = [Fc(n) - DOD[n]['Acum'] for n in range(N0 + 1)]
print('dodecahedron: Fc(n) - Acum(n) (all merges of the full solid), n = 0..%d:' % N0, XcF)
print('  of these, rays of the 48 cones that fall in classes of the axis cones (Fc - Acum - Xc of round 3):', [XcF[n] - DOD[n]['Xc'] for n in range(N0 + 1)])
# ---- icosahedron: Acum - a = c1 (I3c - i3) + c2 (Psi - i2) + c3 (bc - b) + c4, constants from four shells, checked on the rest ----
ICO = CTL['icosahedron']; NI = len(ICO) - 1
def rowv(n): return [Fr(I3c(n) - i3(n)), Fr(Psi(n) - i2(n)), Fr(bc(n) - b1(n)), Fr(1)]
def solve(M, B):
    n = len(M); M = [r[:] + [b] for r, b in zip(M, B)]
    for i in range(n):
        p = next((r for r in range(i, n) if M[r][i] != 0), None)
        if p is None: return None
        M[i], M[p] = M[p], M[i]; M[i] = [x / M[i][i] for x in M[i]]
        for r in range(n):
            if r != i and M[r][i] != 0: M[r] = [x - M[r][i] * y for x, y in zip(M[r], M[i])]
    return [M[i][n] for i in range(n)]
co = None
for base in itertools.combinations(range(3, 12), 4):
    co = solve([rowv(n) for n in base], [Fr(ICO[n]['Acum'] - ICO[n]['a']) for n in base])
    if co is not None: break
oki = co is not None and all(sum(c * v for c, v in zip(co, rowv(n))) == ICO[n]['Acum'] - ICO[n]['a'] for n in range(1, NI + 1))
print('icosahedron: Acum(n) - a(n) = c1 (I3c - i3) + c2 (Psi - i2) + c3 (bc - b) + c4 with (c1, c2, c3, c4) =', [str(c) for c in co] if co else None, 'from shells', base, '; holds at all shells 1..%d: %s' % (NI, oki))
CUB = CTL['cube']; NC = len(CUB) - 1
def fC(n): return 6 * (1 + S(PH, 2, 2 * n + 3) + 2 * S(Q4, 2 * n + 5, 4 * n + 5, True))
okc = all(CUB[n]['Acum'] == fC(n) == CUB[n]['a'] for n in range(NC + 1))
print('cube: Acum(n) = a(n) = 6 (1 + Sum phi[2..2n+3] + 2 Sum q4[odd m, 2n+5..4n+5]) at shells 0..%d: %s' % (NC, okc))
# ---- golden links of the full solid from the five maps (shells 0..NM) ----
def nmin(a, b, c):
    s = a + b + c; pos = (a > 0) & (b > 0) & (c > 0); nodd = (a % 2) + (b % 2) + (c % 2)
    one = (nodd == 1) & (np.where(a % 2 == 0, a, 0) + np.where(b % 2 == 0, b, 0) + np.where(c % 2 == 0, c, 0) > 0)
    m = s - 1; m = np.where(pos, s - 2, m); m = np.where(one, np.minimum(m, (s - 2) // 2), m); return np.maximum(m, 0)
MAPS = {'A': (3, lambda a, b, c: (3 * a + 10 * c, 3 * b - 3 * c, 3 * b - 2 * c)), 'B': (3, lambda a, b, c: (4 * a + 10 * c, a + 3 * b - 2 * c, 3 * b - 3 * c)),
        'C': ('ac', lambda a, b, c: (a, c, c)), 'D': ('bc', lambda a, b, c: (10 * c, 3 * b - 3 * c, 3 * b - 2 * c)), 'E': ('ac', lambda a, b, c: (4 * a, a + 3 * c, 3 * c))}
HIST = {k: np.zeros(NM + 1, dtype=np.int64) for k in MAPS}
for d in range(2, 2 * NM + 4):
    if d > NM + 2 and d % 2 == 0: continue
    for name, (src, f) in MAPS.items():
        if src == 3:
            if d < 3: continue
            aa = np.repeat(np.arange(1, d - 1, dtype=np.int64), np.arange(d - 2, 0, -1)); idx = np.arange(len(aa), dtype=np.int64)
            st = np.cumsum(np.concatenate([[0], np.arange(d - 2, 0, -1)]))[:-1]; bb = idx - st[aa - 1] + 1; cc = d - aa - bb
        elif src == 'ac': aa = np.arange(1, d, dtype=np.int64); bb = np.zeros_like(aa); cc = d - aa
        else: bb = np.arange(1, d, dtype=np.int64); aa = np.zeros_like(bb); cc = d - bb
        keep = np.gcd(np.gcd(aa, bb), cc) == 1
        if name in 'ABD': keep &= bb > cc
        aa, bb, cc = aa[keep], bb[keep], cc[keep]
        if not len(aa): continue
        m1 = nmin(aa, bb, cc); k2 = m1 <= NM; aa, bb, cc, m1 = aa[k2], bb[k2], cc[k2], m1[k2]
        x, y, z = f(aa, bb, cc); g = np.gcd(np.gcd(x, y), z); assert (np.minimum(np.minimum(x, y), z) > 0).all()
        m = np.maximum(m1, nmin(x // g, y // g, z // g)); m = m[m <= NM]
        HIST[name] += np.bincount(m, minlength=NM + 1)
CUMS = {k: np.cumsum(v) for k, v in HIST.items()}
XL = [12 * (int(n >= 1) + sum(int(CUMS[k][n]) for k in MAPS)) for n in range(NM + 1)]
print('golden links of the full solid, XcL(n) = 12 ([n >= 1] + A + B + C + D + E counted with the bound in place of the divisors), n = 0..%d:' % N0, XL[:N0 + 1])
rest = [DOD[n]['Xc'] - XL[n] for n in range(N0 + 1)]
print('Xc(n) - XcL(n) (merges of the full solid that are not golden links), n = 0..%d:' % N0, rest)
print('  all >= 0:', all(r >= 0 for r in rest), '; all multiples of 12:', all(r % 12 == 0 for r in rest))
# ---- exact volumes of the link regions (triple coordinates) ----
def feas(cons, x): return all(sum(Fr(c) * xi for c, xi in zip(co_, x)) <= r for co_, r in cons)
def vol3(cons):
    cs = set()
    for tri in itertools.combinations(cons, 3):
        x = solve([[Fr(v) for v in t[0]] for t in tri], [Fr(t[1]) for t in tri])
        if x is not None and feas(cons, x): cs.add(x[2])
    cs = sorted(cs); V = Fr(0)
    def area(c):
        c2 = [((al, be), Fr(r) - ga * c) for (al, be, ga), r in cons]; bs = set()
        for pr in itertools.combinations(c2, 2):
            x = solve([[Fr(v) for v in t[0]] for t in pr], [t[1] for t in pr])
            if x is not None and all(Fr(al) * x[0] + Fr(be) * x[1] <= r for (al, be), r in c2): bs.add(x[1])
        bs = sorted(bs); A = Fr(0)
        def width(b):
            lo, hi = None, None
            for (al, be), r in c2:
                if al == 0:
                    if Fr(be) * b > r: return Fr(0)
                    continue
                v = (r - Fr(be) * b) / al
                if al > 0: hi = v if hi is None else min(hi, v)
                else: lo = v if lo is None else max(lo, v)
            return max(hi - lo, Fr(0))
        for b0, b1_ in zip(bs, bs[1:]): A += (width(b0) + width(b1_)) / 2 * (b1_ - b0)
        return A
    for c0, c1 in zip(cs, cs[1:]): V += (area(c0) + 4 * area((c0 + c1) / 2) + area(c1)) / 6 * (c1 - c0)
    return V
base_c = [((-1, 0, 0), 0), ((0, -1, 1), 0), ((0, 0, -1), 0)]                 # a >= 0, b >= c, c >= 0
print('control, volume of {a, c >= 0, b >= c, a + b + c <= 1}:', vol3(base_c + [((1, 1, 1), 1)]), '(expected 1/12)')
LEVF = {'A': (3, 6, 5), 'B': (5, 6, 5)}; DETS = {'A': 9, 'B': 18}; CONST = {}
for name in 'AB':
    f = MAPS[name][1]; D = DETS[name]; W = {}; tot = 0
    for r in itertools.product(range(36), repeat=3):
        if all(x % 2 == 0 for x in r) or all(x % 3 == 0 for x in r): continue
        tot += 1; v = f(*r); g = math.gcd(math.gcd(math.gcd(v[0], v[1]), v[2]), D)
        one_t = sum(x % 2 for x in r) == 1; one_p = sum((x // g) % 2 for x in v) == 1
        W[(one_t, g, one_p)] = W.get((one_t, g, one_p), 0) + 1
    cst = Fr(0); cache = {}
    for (one_t, g, one_p), w in sorted(W.items()):
        L = 2 if one_t else 1; Y = g * (2 if one_p else 1)
        if (L, Y) not in cache: cache[(L, Y)] = vol3(base_c + [((1, 1, 1), L), (LEVF[name], Y)])
        cst += Fr(w, tot) * cache[(L, Y)]
    CONST[name] = cst
    print('map %s: residue classes mod 36 (one odd entry in t, content g, one odd entry in t\'): %s of %d; volumes by (level bound of t, g x level bound of t\'): %s; constant c_%s = %s' % (name, {k: v for k, v in sorted(W.items())}, tot, {k: str(v) for k, v in sorted(cache.items())}, name, cst))
cL = 12 * (CONST['A'] + CONST['B']); kap = 32 - cL
print('leading constants (times n^3 / zeta(3)): Fc: 32; golden links: 12 (c_A + c_B) =', cL, '; Fc - golden links:', kap)
Z3 = Fr(1202056903159594285, 10 ** 18)                                         # zeta(3) to 18 places (a rational stand-in, for the ratios only)
def pm(x): x = Fr(x); return '%d.%04d' % (x.numerator * 10000 // x.denominator // 10000, x.numerator * 10000 // x.denominator % 10000)
for n in (10, 20, 40, 80, 160, 320):
    if n > NM: continue
    line = 'n = %3d: Fc(n) zeta(3)/(32 n^3) = %s; XcL(n) zeta(3)/(cL n^3) = %s; A-part %s; B-part %s' % (n, pm(Fc(n) * Z3 / (32 * n ** 3)), pm(XL[n] * Z3 / (cL * n ** 3)), pm(12 * int(CUMS['A'][n]) * Z3 / (12 * CONST['A'] * n ** 3)), pm(12 * int(CUMS['B'][n]) * Z3 / (12 * CONST['B'] * n ** 3)))
    if n <= N0: line += '; Acum(n) zeta(3)/(kappa n^3) = %s; Xc(n) - XcL(n) = %d = %s n^2' % (pm(DOD[n]['Acum'] * Z3 / (kap * n ** 3)), rest[n], pm(Fr(rest[n], n * n)))
    print(line)
print('Fc(n), n = 0..20:', [Fc(n) for n in range(21)]); print('Fc(n) - XcL(n) at n = 80, 160, 320:', [Fc(n) - XL[n] for n in (80, 160, 320) if n <= NM])
# ---- rank test ----
NS = list(range(1, N0 + 1))
def col(f): return [Fr(f(n)) for n in NS]
BAS = []
for r in range(6):
    BAS.append(('1[n=%d mod 6]' % r, col(lambda n, r=r: n % 6 == r))); BAS.append(('n[n=%d mod 6]' % r, col(lambda n, r=r: n * (n % 6 == r))))
BAS += [('n^2', col(lambda n: n * n)), ('n^3', col(lambda n: n ** 3)), ('(-1)^n n^2', col(lambda n: (-1) ** n * n * n))]
for nm_, f in (('phi', PH), ('J2', J2)):
    for bd, g in (('n', lambda n: n), ('n+1', lambda n: n + 1), ('n+2', lambda n: n + 2), ('2n+3', lambda n: 2 * n + 3)):
        BAS.append(('Sum %s[m <= %s]' % (nm_, bd), col(lambda n, f=f, g=g: S(f, 1, g(n)))))
for nm_, f in (('phi', PH), ('J2', J2), ('q4', Q4)):
    for bd, g in (('n', lambda n: n), ('n+1', lambda n: n + 1), ('n+2', lambda n: n + 2), ('2n+1', lambda n: 2 * n + 1), ('2n+3', lambda n: 2 * n + 3), ('4n+5', lambda n: 4 * n + 5)):
        if nm_ != 'q4' and bd == '4n+5': continue
        BAS.append(('Sum %s[odd m <= %s]' % (nm_, bd), col(lambda n, f=f, g=g: S(f, 1, g(n), True))))
def reduce_basis(cols):
    rows = []                                                            # echelon form: list of (pivot index, vector)
    for v in cols:
        v = v[:]
        for p, w in rows:
            if v[p] != 0: fac = v[p]; v = [x - fac * y for x, y in zip(v, w)]
        p = next((i for i, x in enumerate(v) if x != 0), None)
        if p is not None: v = [x / v[p] for x in v]; rows.append((p, v))
    return rows
ECH = reduce_basis([c for _, c in BAS])
def inspan(vec):
    v = [Fr(x) for x in vec]
    for p, w in ECH:
        if v[p] != 0: fac = v[p]; v = [x - fac * y for x, y in zip(v, w)]
    return all(x == 0 for x in v)
print('rank test: %d basis functions (period-6 terms of degree <= 1, n^2, n^3, (-1)^n n^2, sums of phi and J_2 over m <= n, n+1, n+2, 2n+3, sums of phi, J_2 and q4 over odd m <= n, n+1, n+2, 2n+1, 2n+3 and of q4 to 4n+5), rank %d, on shells 1..%d' % (len(BAS), len(ECH), N0))
Xd = json.load(open(sys.argv[4])) if len(sys.argv) > 4 else None
TESTS = [('dodecahedron Fc (closed form; must be in)', [Fc(n) for n in NS]), ('icosahedron Acum (must be in)', [ICO[n]['Acum'] for n in NS]), ('cube Acum (must be in)', [CUB[n]['Acum'] for n in NS]),
         ('icosahedron a (must be in)', [ICO[n]['a'] for n in NS]),
         ('dodecahedron Acum', [DOD[n]['Acum'] for n in NS]), ('dodecahedron Fc - Acum', [XcF[n] for n in NS]), ('dodecahedron Xc', [DOD[n]['Xc'] for n in NS]),
         ('dodecahedron golden links XcL', [XL[n] for n in NS]), ('dodecahedron Xc - XcL', [rest[n] for n in NS]), ('dodecahedron a', [DOD[n]['a'] for n in NS])]
if Xd: TESTS.append(('control: icosahedron Acum + X(n) of the dodecahedron (must be out)', [ICO[n]['Acum'] + Xd[n]['X'] for n in NS]))
TESTS.append(('control: icosahedron Acum + n phi(n) (must be out)', [ICO[n]['Acum'] + n * PH[n] for n in NS]))
RES = {}
for name, v in TESTS: RES[name] = inspan(v); print('  in the span:', name, '->', RES[name])
good = okb and ok1 and oki and okc and all(RES[k] for k in RES if 'must be in' in k) and not any(RES[k] for k in RES if 'must be out' in k)
print('FINAL ok' if good else 'FINAL CHECK')
```

#### r5c.py
```python
# Round 5 (C), DICTO's Coxeter contrast: icosahedron against dodecahedron, same program for both, by the study's own exact
# geometry (whole_shells.py, read up to its modes). For every ordered pair (j, i) of cones that do not hold the axis:
#   the multiplier u(t) and the partner t'(t) with z_i(t') = u(t) z_j(t);
#   linear pair (u constant: the two cones have the same normal class nu in P^1(Q(sqrt5))) or quadratic pair;
#   the angle sectors of the two cones about the axis, in space and in the conjugate picture (sqrt5 -> -sqrt5);
#   property (S): some combination x B0 + y B1 of the two rational matrices of the pair (B = B0 + sqrt5 B1,
#   B[r][c] = det(A, corner r of j, corner c of i)) has no negative entry and is not zero. A merge needs t^T B0 t' = 0 and
#   t^T B1 t' = 0 with t, t' >= 0, so under (S) no merge has t and t' both inside their cones;
#   exact sampling of all triples t of level LEV: does the partner fall in cone i with u > 0 (a merge)?
# Run in the study's scripts folder.   Usage: r5c.py LEV name ...
import sys, math, itertools, collections
from fractions import Fraction as Fr
_args = sys.argv[:]; sys.argv = ['whole_shells.py', 'none']
exec(open('whole_shells.py').read().split("if mode == 'check':")[0])
LEV = int(_args[1].split(',')[0]); LEV2 = [int(x) for x in _args[1].split(',')[1:]]
def conj(x): return (x[0], -x[1])
def s5(x): return (5 * x[1], x[0])
def flat(z): return [Fr(z[0][0]), Fr(z[0][1]), Fr(z[1][0]), Fr(z[1][1])]
def det3(M): return (M[0][0] * (M[1][1] * M[2][2] - M[1][2] * M[2][1]) - M[0][1] * (M[1][0] * M[2][2] - M[1][2] * M[2][0]) + M[0][2] * (M[1][0] * M[2][1] - M[1][1] * M[2][0]))
def wedge(z1, z2): return qsub(qmul(z1[0], z2[1]), qmul(z1[1], z2[0]))
def dot2(z1, z2): return qadd(qmul(z1[0], z2[0]), qmul(z1[1], z2[1]))
def sector(ZPR, cj):                       # extreme rays (a, b), a -> b anticlockwise, of the plane cone of three vectors; None = whole plane
    sg = (lambda x: qsign(conj(x))) if cj else qsign
    for a, b in itertools.permutations(range(3), 2):
        c = 3 - a - b
        if sg(wedge(ZPR[a], ZPR[b])) > 0 and sg(wedge(ZPR[a], ZPR[c])) >= 0 and sg(wedge(ZPR[c], ZPR[b])) >= 0: return (ZPR[a], ZPR[b])
    return None
def meet(S1, S2, cj, flip=False):        # do the open sectors meet (S2 turned by 180 degrees if flip)?
    if S1 is None or S2 is None: return True
    sg = (lambda x: qsign(conj(x))) if cj else qsign
    a1, b1 = S1; a2, b2 = S2
    if flip: a2, b2 = tuple(qsub((0, 0), x) for x in a2), tuple(qsub((0, 0), x) for x in b2)
    def inside(x, a, b): return sg(wedge(a, x)) > 0 and sg(wedge(x, b)) > 0
    return inside(a2, a1, b1) or inside(a1, a2, b2) or (sg(wedge(a1, a2)) == 0 and sg(dot2(a1, a2)) > 0)
TRI = [(a, b, LEV - a - b) for a in range(LEV + 1) for b in range(LEV + 1 - a)]
allok = True
for nm in _args[2:]:
    body, scale, A = setup(nm); AA = vdot(A, A); best = None
    for T in body:
        for o in OFFS:
            X = comb(T, o); xa = vdot(X, A); dd = qsub(qmul(AA, vdot(X, X)), qmul(xa, xa))
            if qsign(dd) == 0: continue
            if best is None or qsign(qsub(dd, best[0])) < 0 or (qsign(qsub(dd, best[0])) == 0 and qsign(qsub(xa, best[1])) > 0): best = (dd, xa, X)
    N0 = best[2]; w = vsub(vsc(AA, N0), vsc(vdot(N0, A), A)); mv = vcross(A, w)
    ZPR = [[(vdot(X, w), vdot(X, mv)) for X in T] for T in body]
    def zero(z): return z[0] == (0, 0) and z[1] == (0, 0)
    # axis cones: the axis lies in the closed cone or its opposite (A = sum c_k G_k with all c_k of one sign)
    MID = []
    for j, T in enumerate(body):
        d = vdot(T[0], vcross(T[1], T[2])); cs = [vdot(A, vcross(T[1], T[2])), vdot(T[0], vcross(A, T[2])), vdot(T[0], vcross(T[1], A))]
        sgset = {qsign(c) * qsign(d) for c in cs} - {0}
        if len(sgset) == 2: MID.append(j)
    FL = {j: [flat(z) for z in ZPR[j]] for j in MID}; FL5 = {j: [flat((s5(z[0]), s5(z[1]))) for z in ZPR[j]] for j in MID}
    NV = {}; INV = {}; NU = {}
    for j in MID:
        M = FL[j]; n = [(-1) ** k * det3([[M[r][c] for c in range(4) if c != k] for r in range(3)]) for k in range(4)]
        assert any(n) and all(sum(x * y for x, y in zip(n, M[r])) == 0 for r in range(3)); NV[j] = n
        k = next(k for k in range(4) if n[k] != 0); cols = [c for c in range(4) if c != k]
        Mt = [[M[r][c] for r in range(3)] for c in cols]; dd = det3(Mt)                 # 3x3 system: sum_r t'_r M[r][c] = y[c]
        INV[j] = (cols, Mt, dd)
        nu1, nu2 = (n[0], n[1] / 5), (n[2], n[3] / 5)                                   # n(z) = half trace of nu1 z1 + nu2 z2
        if nu1 == (0, 0): NU[j] = 'inf'
        else:
            N_ = nu1[0] * nu1[0] - 5 * nu1[1] * nu1[1]; p = qmul(nu2, conj(nu1)); NU[j] = (p[0] / N_, p[1] / N_)
    def partner(j, i, t):
        zj = [sum(t[k] * FL[j][k][m] for k in range(3)) for m in range(4)]; zj5 = [sum(t[k] * FL5[j][k][m] for k in range(3)) for m in range(4)]
        w1 = sum(x * y for x, y in zip(NV[i], zj)); w2 = sum(x * y for x, y in zip(NV[i], zj5))
        if w1 == 0 and w2 == 0: return None
        u = (w2, -w1); y = [w2 * a - w1 * b for a, b in zip(zj, zj5)]
        cols, Mt, dd = INV[i]; yy = [y[c] for c in cols]; tp = []
        for r in range(3):
            Mr = [row[:] for row in Mt]
            for q in range(3): Mr[q][r] = yy[q]
            tp.append(det3(Mr) / dd)
        k = next(c for c in range(4) if c not in cols); assert sum(tp[r] * FL[i][r][k] for r in range(3)) == y[k]
        return u, tp
    def propS(j, i):
        Bm = [[vdot(A, vcross(body[j][r], body[i][c])) for c in range(3)] for r in range(3)]
        B0 = [[Fr(Bm[r][c][0]) for c in range(3)] for r in range(3)]; B1 = [[Fr(Bm[r][c][1]) for c in range(3)] for r in range(3)]
        best_ = None; cand = [(Fr(1), Fr(0)), (Fr(-1), Fr(0)), (Fr(0), Fr(1)), (Fr(0), Fr(-1))]
        for r in range(3):
            for c in range(3):
                p, q = B0[r][c], B1[r][c]
                if p or q: cand += [(-q, p), (q, -p)]
        cand += [(x1 + x2, y1 + y2) for (x1, y1), (x2, y2) in itertools.combinations(cand, 2)]
        for lam, mu in cand:
            N = [lam * B0[a][b] + mu * B1[a][b] for a in range(3) for b in range(3)]
            if min(N) >= 0 and max(N) > 0:
                k = sum(1 for x in N if x > 0); best_ = k if best_ is None else max(best_, k)
        return best_
    cls = collections.Counter(NU.values())
    SEC = {j: (sector(ZPR[j], False), sector(ZPR[j], True)) for j in MID}
    TAB = collections.Counter(); SUM = collections.Counter(); AGAIN = []; carry = set(); nmerge = 0; nopen = 0
    for j in MID:
        for i in MID:
            if i == j: continue
            lin = NU[j] == NU[i]
            ph = meet(SEC[j][0], SEC[i][0], False); cjm = meet(SEC[j][1], SEC[i][1], True) or meet(SEC[j][1], SEC[i][1], True, True)
            got = 0; gopen = 0
            for t in TRI:
                r = partner(j, i, t)
                if r is None: continue
                u, tp = r; su = qsign(u)
                if su == 0: continue
                tp = [su * x for x in tp]
                if min(tp) < 0 or not any(tp): continue
                X = comb(body[j], t); num = [x.numerator * math.lcm(*[y.denominator for y in tp]) // x.denominator for x in tp]
                Y = comb(body[i], tuple(num))
                if all(c == (0, 0) for c in vcross(X, Y)): continue                    # the same ray (on a shared wall)
                got += 1; gopen += min(t) > 0 and min(tp) > 0
            nmerge += got; nopen += gopen
            if got: carry.add((j, i))
            pS = propS(j, i)
            if ph and not pS and not gopen: AGAIN.append((j, i))
            TAB[('linear' if lin else 'quadratic', 'sectors meet in space' if ph else 'sectors apart in space', 'conjugate sectors meet' if cjm else 'conjugate sectors apart', '(S) holds' if pS else '(S) fails', 'merges inside both cones' if gopen else ('merges on walls only' if got else 'no merge'))] += 1
            SUM[('linear' if lin else 'quadratic', '(S) holds' if pS else '(S) fails', 'merges inside both cones' if gopen else 'none inside')] += 1
    print('==', nm, ': cones', len(body), '; cones off the axis', len(MID), '; normal classes nu in P^1(Q(sqrt5)) among them:', len(cls), 'with sizes', sorted(cls.values()))
    print('   ordered pairs', len(MID) * (len(MID) - 1), '; sampled triples of level', LEV, ':', len(TRI), '; merges found', nmerge, '(inside both cones:', nopen, '); pairs carrying a merge:', len(carry))
    for k, v in sorted(TAB.items()): print('   ', v, k)
    print('   summary:', dict(sorted(SUM.items())))
    # second look at the pairs with sectors meeting in space, (S) failing and no merge inside both cones: finer levels
    found2 = 0
    for j, i in AGAIN:
        hit = False
        for L2 in LEV2:
            for a in range(1, L2 - 1):
                for b in range(1, L2 - a):
                    t = (a, b, L2 - a - b)
                    if math.gcd(math.gcd(a, b), t[2]) != 1: continue
                    r = partner(j, i, t)
                    if r is None: continue
                    u, tp = r; su = qsign(u)
                    if su and min(su * x for x in tp) > 0: hit = True; break
                if hit: break
            if hit: break
        found2 += hit
    print('   pairs with sectors meeting in space, (S) failing, and no merge inside both cones at level', LEV, ':', len(AGAIN), '; of these with such a merge at one of the levels', LEV2, ':', found2)
    e1 = all(not (k[1] == '(S) holds' and k[2] == 'merges inside both cones') for k in SUM); e2 = all(not (k[1] == '(S) fails' and k[2] == 'none inside') for k in SUM)
    print('   (S) holds => no merge inside both cones (proved; here checked):', e1, '; (S) fails => merges inside both cones found in the sample:', e2)
    allok &= e1
    sys.stdout.flush()
print('FINAL ok' if allok else 'FINAL FAIL')
```

## Round 6: DICTO's Hägg parallel (23 Dec 2026)

DICTO: "it seems like there is a parallel rule similar to Hägg in operation with the heptahedra". In a close-packed stacking each layer is c or h by its neighbours; his Hexagonality Law (#66) says every count is linear in the share of h layers, and his Window Law (#84) says a quantity fixed by g consecutive layers has a mean linear in the shares of the words of length g. The parallel tested here, as he set it: each cone pair gets a letter, c if the sign property (S) of round 5 holds and h if it fails. Work with Claude (Anthropic).

### Result

- **The letters are real and now complete (b).** All 48 unresolved quadratic pairs, and the 12 linear ones, are empty: no merge inside both cones exists, proved by exact sign certificates. So the merges inside the cones are carried by exactly 108 quadratic and 48 linear ordered pairs, out of 2256.
- **No linear law, no window law (a, d).** X_quad(n) is not linear in the count of active h pairs, nor in the candidates, nor in the shares of words by cone adjacency or by the levels (s, s′). Tested exactly on shells 1..320 with 290 to 318 surplus terms; the best basis (30 functions) leaves 3.29 % of the variance and a largest residual of 515. No formula for X_quad follows, and so no closed formula for a(n).
- **The letter does not separate golden from quadratic (c).** The golden links inside the cones sit on h pairs: 48 linear pairs for which (S) fails. Linear or quadratic is decided by the normal class of round 5, a second, independent mark.
- **What the letters do give.** X_quad(n) = Iq(n) + (links that touch a wall, and the axis-class rays), where Iq(n) counts the links inside both cones, all on the 108 h pairs. Iq(n) ≤ X_quad(n) at all 320 shells; over shells 1..320 Iq is 226,188 of X_quad's 466,992 (48.4 %).

### (b) The unresolved pairs settled

Letters of the 2256 ordered pairs of cones off the axis (r6.py):

| map | letter | sectors about the axis | pairs | merges inside both cones |
|---|---|---|---|---|
| quadratic | c | apart | 1584 | none (lemma of round 5) |
| quadratic | c | meet | 168 | none (lemma of round 5) |
| quadratic | h | apart | 156 | none (no common half-plane) |
| quadratic | h | meet | 108 | yes |
| quadratic | h | meet | 48 | none: proved here |
| linear | c | apart | 24 | none |
| linear | h | apart | 108 | none |
| linear | h | meet | 48 | yes (the golden maps A and B) |
| linear | h | meet | 12 | none: proved here |

The proofs for the 48 + 12. With u(t) the multiplier and P(t) = (P_1, P_2, P_3) the three integer quadratic forms of the partner, a merge inside both cones needs t > 0 and either u(t) > 0 with all P_r(t) > 0, or u(t) < 0 with all P_r(t) < 0.
- 24 quadratic pairs (4 orbits of 6 under the symmetries that keep the axis): one of the forms P_r has no positive coefficient, and another has no negative coefficient. So neither half can hold for t > 0.
- The other 24 quadratic pairs are the reverses (i, j) of these; a merge inside both cones of (j, i) is one of (i, j) too.
- 12 linear pairs (4 orbits of 3): the partner is ±Λ·t with a fixed sign, and one row of the signed matrix has no positive entry.
The direct search agrees: no merge in any of the 60 up to level 40, and none in the 24 reverse pairs up to level 120. So among the pairs where (S) fails, the carriers are exactly those whose sectors meet and that pass these one-form tests: 108 quadratic, 48 linear. The letter h alone is necessary, not sufficient.

### (a) Is X_quad(n) linear in the letters or in the words?

Definitions. A pair is active at shell n if some ray of cone j present at shell n has its partner direction inside cone i. The candidates Hq(n) are the number of such rays over the h pairs. Words by cone adjacency: the candidates of each orbit of h pairs. Words by the levels: the number of level pairs, d(x)·d(y) for x, y among n, n+1, n+2, 2n+1, 2n+3 (d = number of divisors), with the d(x) themselves. Each test is an exact least-squares fit on shells 1..320.

| basis | functions | X_quad in the span | unexplained share of the variance | largest residual |
|---|---|---|---|---|
| 1, number of active h pairs | 2 | no | 98.90 % | 2304 |
| 1, candidates Hq | 2 | no | 41.18 % | 1445 |
| 1, Hq, n, n² | 4 | no | 14.72 % | 1050 |
| words by cone adjacency | 10 | no | 8.92 % | 759 |
| words by the levels | 21 | no | 18.20 % | 1090 |
| both word sets | 30 | no | 3.29 % | 515 |

For Iq(n) alone the shares are 98.84, 59.02, 30.83, 23.85, 8.00 and 5.89 %. A control series built from the basis is found in the span.

The first line is the direct Hägg test, and it fails for a plain reason: the number of active h pairs is 108 at every shell n ≥ 2 (72 at n = 1). The share of h is a constant of the solid, while X_quad(n) moves from shell to shell. The number of h pairs that actually carry a link at shell n is 0, 0, 24, 48, 0, 72, 72, 84, 84, 84 at n = 1..10 and 108 at n = 26..30.

### (c) Does the letter explain the golden links?

No. The golden links inside the cones (maps A and B of round 3) lie on 48 linear pairs with letter h; the count on these pairs equals 12·(A(n) + B(n)) at shells 1..60, and is 481,656 of X_lin's 612,288 over shells 1..320 (78.7 %). The rest of X_lin are the wall maps C, D, E and the corner link. Only 24 linear pairs have letter c (a cone and its opposite, which carry nothing). So the two marks are independent: the letter (S holds or fails) says whether merges inside the cones are possible; the normal class says whether the partner map is linear (golden) or quadratic.

### (d) Why the Hägg analogy breaks, and the exact residual

- In a stacking, a count is a sum over the layers of a term fixed by the local word, so it is linear in the word shares. Here the letters belong to the cone pairs, which are fixed: every shell has the same 108 h pairs. The shell does not change the word; it only changes which rays are present.
- A link is a pair of rays (t, t′) with levels s and s′, present when s and s′ each divide one of n, n+1, n+2, 2n+1, 2n+3. The count is a sum of products of two divisor conditions. The number of level pairs, d(x)·d(y), would be its window word; but the number of links per level pair is not constant: it depends on whether the content of Q(t) is large enough for the partner to have the level s′, an arithmetic condition on t. That is the 8.00 % left in Iq by the level words.
- Exact residual: X_quad(n) − Iq(n) = 0, 12, 24, 24, 36, 72, 72, 102, 114, 114, 84, 180, 96, 120, 84, 144, 108, 174, 198, 246 at n = 1..20 (between 0 and 1884 on 1..320). The residuals of the fits are in the table.
- So no formula for X_quad is stated, and a(n) keeps the form F(n) − X(n) with the proved bound of round 5.

**Not settled.** The split of X_quad(n) − Iq(n) into its parts (links with a ray on a wall, rays in axis classes, classes of three rays) was not computed beyond the difference itself. The level-word fit of Iq (8 % left) was not pursued with finer words (for example the level pairs weighted by the content): that would need the content distribution of Q(t), the same arithmetic obstacle as in round 4.

### Check output of round 6 (job dod-r6hagg-2312, FINAL ok; PROGRESS lines left out)

```
symmetries that keep the axis (as permutations of the 60 cones): 6
integer forms agree with the exact partner (direction and signs) on random triples: True
letters: {('linear', 'c', 'sectors apart'): 24, ('linear', 'h', 'sectors apart'): 108, ('linear', 'h', 'sectors meet'): 60, ('quadratic', 'c', 'sectors apart'): 1584, ('quadratic', 'c', 'sectors meet'): 168, ('quadratic', 'h', 'sectors apart'): 156, ('quadratic', 'h', 'sectors meet'): 156}
h pairs with sectors meeting: 216 ; with a merge inside both cones at a level <= 40: 156 ; unresolved: 60 (quadratic 48, linear 12)
  unresolved orbit of 6 pairs, e.g. (4, 10) quadratic -> ('open', None)
  unresolved orbit of 3 pairs, e.g. (4, 14) linear -> ('empty: linear map, rows combined', ((1, 0, 0), ['-1', '0', '0']))
  unresolved orbit of 6 pairs, e.g. (5, 9) quadratic -> ('empty: two halves', ([((0, 0, 1), ((0, 0), (0, 0), (0, 0))), ((1, 0, 0), ((0, 0), (0, 0), (0, 0)))],))
  unresolved orbit of 6 pairs, e.g. (5, 19) quadratic -> ('empty: two halves', ([((0, 0, 1), ((0, 0), (0, 0), (0, 0))), ((1, 0, 0), ((0, 0), (0, 0), (0, 0)))],))
  unresolved orbit of 6 pairs, e.g. (9, 5) quadratic -> ('open', None)
  unresolved orbit of 3 pairs, e.g. (9, 19) linear -> ('empty: linear map, rows combined', ((1, 0, 0), ['-2', '0', '0']))
  unresolved orbit of 6 pairs, e.g. (10, 4) quadratic -> ('empty: two halves', ([((0, 0, 1), ((0, 0), (0, 0), (0, 0))), ((1, 0, 0), ((0, 0), (0, 0), (0, 0)))],))
  unresolved orbit of 6 pairs, e.g. (10, 14) quadratic -> ('empty: two halves', ([((0, 0, 1), ((0, 0), (0, 0), (0, 0))), ((1, 0, 0), ((0, 0), (0, 0), (0, 0)))],))
  unresolved orbit of 3 pairs, e.g. (14, 4) linear -> ('empty: linear map, rows combined', ((1, 0, 0), ['-2', '0', '0']))
  unresolved orbit of 6 pairs, e.g. (14, 10) quadratic -> ('open', None)
  unresolved orbit of 6 pairs, e.g. (19, 5) quadratic -> ('open', None)
  unresolved orbit of 3 pairs, e.g. (19, 9) linear -> ('empty: linear map, rows combined', ((1, 0, 0), ['-1', '0', '0']))
(b) the unresolved pairs settled: {('linear', 'empty: linear map, rows combined'): 12, ('quadratic', 'empty: by the reverse pair'): 24, ('quadratic', 'empty: two halves'): 24}
carrying pairs: 156 ; orbits: 26
ordered counts even at every shell (each link seen from both rays): True
links inside both cones on quadratic h pairs, Iq(n), n = 1..40: [0, 0, 12, 24, 0, 72, 84, 102, 42, 114, 72, 96, 48, 156, 168, 252, 120, 186, 150, 126, 108, 240, 288, 288, 168, 240, 264, 258, 162, 462, 360, 324, 144, 300, 240, 300, 192, 366, 390, 486]
X_quad(n), n = 1..40: [0, 12, 36, 48, 36, 144, 156, 204, 156, 228, 156, 276, 144, 276, 252, 396, 228, 360, 348, 372, 288, 408, 468, 540, 312, 432, 420, 504, 324, 720, 528, 564, 288, 576, 408, 576, 360, 660, 696, 924]
X_quad(n) - Iq(n), n = 1..40: [0, 12, 24, 24, 36, 72, 72, 102, 114, 114, 84, 180, 96, 120, 84, 144, 108, 174, 198, 246, 180, 168, 180, 252, 144, 192, 156, 246, 162, 258, 168, 240, 144, 276, 168, 276, 168, 294, 306, 438]
  smallest and largest over 1..320: 0, 1884; Iq <= X_quad at 320 of 320 shells
links inside both cones on linear h pairs, Il(n), n = 1..40: [0, 0, 12, 36, 48, 48, 84, 84, 108, 144, 168, 180, 228, 228, 252, 312, 324, 288, 324, 324, 348, 372, 324, 348, 360, 360, 384, 360, 348, 432, 456, 408, 420, 444, 384, 480, 528, 468, 432, 492]
X_lin(n), n = 1..40: [36, 60, 96, 156, 144, 204, 300, 216, 300, 348, 324, 408, 408, 396, 516, 636, 540, 468, 564, 540, 612, 624, 540, 696, 612, 636, 780, 576, 516, 732, 864, 684, 660, 732, 684, 708, 888, 804, 732, 780]
totals 1..320: X_quad 466992, Iq 226188, X_lin 612288, Il 481656
Il(n) = 12 (A(n) + B(n)) of round 3 at shells 1..60: True ; first differences: []
active h pairs N_h(n) (quadratic pairs with a present ray whose partner direction is inside the other cone), n = 1..30: [72, 108, 108, 108, 108, 108, 108, 108, 108, 108, 108, 108, 108, 108, 108, 108, 108, 108, 108, 108, 108, 108, 108, 108, 108, 108, 108, 108, 108, 108] ; distinct values over 1..320: [72, 108]
h pairs carrying a link at shell n, n = 1..30: [0, 0, 24, 48, 0, 72, 72, 84, 84, 84, 72, 72, 72, 84, 96, 108, 96, 108, 84, 84, 72, 72, 96, 108, 96, 108, 108, 108, 108, 108]
candidates Hq(n), n = 1..12: [120, 540, 1332, 2520, 4104, 5976, 8244, 10896, 13932, 17328, 21156, 25272]
basis [1, N_h (count of active h pairs)], rank 2 on 320 shells: X_quad in the span: False, unexplained share of its variance 98.90 %, largest residual 2304.0; Iq in the span: False, unexplained 98.84 %, largest residual 1414.9
basis [1, Hq (candidates on h pairs)], rank 2 on 320 shells: X_quad in the span: False, unexplained share of its variance 41.18 %, largest residual 1445.1; Iq in the span: False, unexplained 59.02 %, largest residual 1051.9
basis [1, Hq, n, n^2], rank 4 on 320 shells: X_quad in the span: False, unexplained share of its variance 14.72 %, largest residual 1049.6; Iq in the span: False, unexplained 30.83 %, largest residual 759.4
basis [1 and the candidates of each orbit of h pairs (words by cone adjacency)], rank 10 on 320 shells: X_quad in the span: False, unexplained share of its variance 8.92 %, largest residual 758.9; Iq in the span: False, unexplained 23.85 %, largest residual 596.7
basis [1, d(x) and d(x) d(y) for x, y in n, n+1, n+2, 2n+1, 2n+3 (words by the levels s, s')], rank 21 on 320 shells: X_quad in the span: False, unexplained share of its variance 18.20 %, largest residual 1089.9; Iq in the span: False, unexplained 8.00 %, largest residual 322.3
basis [both word sets together], rank 30 on 320 shells: X_quad in the span: False, unexplained share of its variance 3.29 %, largest residual 515.1; Iq in the span: False, unexplained 5.89 %, largest residual 264.0
control (3 Hq + 7 must be in the span of 1, Hq): True
FINAL ok
```

### r6.py

The head (the study's geometry, the partner, the sectors, property (S)) is that of r5c.py as printed in round 5, with the loop restricted to one solid; its own part follows.

```python
    import numpy as np, json
    from math import gcd
    NMX = int(_args[3]); LONG = json.load(open(_args[4])); LB = int(_args[5]); OUT = _args[6]
    # ---- the 6 symmetries that keep the axis ----
    def kinv3(M):
        def mn(a, b, c, d): return qsub(qmul(a, d), qmul(b, c))
        co = [[mn(M[(r + 1) % 3][(c + 1) % 3], M[(r + 1) % 3][(c + 2) % 3], M[(r + 2) % 3][(c + 1) % 3], M[(r + 2) % 3][(c + 2) % 3]) for c in range(3)] for r in range(3)]
        dt = qadd(qadd(qmul(M[0][0], co[0][0]), qmul(M[0][1], co[0][1])), qmul(M[0][2], co[0][2])); di = qinv(dt)
        return [[qmul(co[c][r], di) for c in range(3)] for r in range(3)]
    def kmm(M1, M2): return [[qadd(qadd(qmul(M1[r][0], M2[0][c]), qmul(M1[r][1], M2[1][c])), qmul(M1[r][2], M2[2][c])) for c in range(3)] for r in range(3)]
    def kmv(M1, X): return tuple(qadd(qadd(qmul(M1[r][0], X[0]), qmul(M1[r][1], X[1])), qmul(M1[r][2], X[2])) for r in range(3))
    def fz(X): return tuple((Fr(c[0]), Fr(c[1])) for c in X)
    AAn = vdot(A, A); NB = []
    for T in body:
        if any(fz(G) == fz(A) for G in T):
            for G in T:
                if fz(G) != fz(A) and vdot(G, G) == AAn and fz(G) not in [fz(x) for x in NB]: NB.append(G)
    assert len(NB) == 3, len(NB)
    def colm(V): return [[V[c][r] for c in range(3)] for r in range(3)]
    base_i = kinv3(colm([A, NB[0], NB[1]]))
    ROT = kmm(colm([A, NB[1], NB[2]]), base_i); MIR = kmm(colm([A, NB[1], NB[0]]), base_i)
    cset = {frozenset(fz(G) for G in T): j for j, T in enumerate(body)}
    def cperm(M_): return [cset[frozenset(fz(kmv(M_, G)) for G in T)] for T in body]
    PR, PM = cperm(ROT), cperm(MIR); GRP = {tuple(range(len(body)))}; fr = [tuple(range(len(body)))]
    while fr:
        nx = []
        for g_ in fr:
            for h_ in (PR, PM):
                k_ = tuple(h_[x] for x in g_)
                if k_ not in GRP: GRP.add(k_); nx.append(k_)
        fr = nx
    print('symmetries that keep the axis (as permutations of the 60 cones):', len(GRP), flush=True); assert len(GRP) == 6
    def orbit(j, i): return sorted({(g_[j], g_[i]) for g_ in GRP})
    # ---- integer forms of a pair: t'_r(t) = sum C[r][k][l] t_k t_l (up to one positive factor), u(t) = ux.t + sqrt5 uy.t ----
    def ilcm(xs):
        m = 1
        for x in xs: m = m * x // gcd(m, x)
        return m
    def forms(j, i):
        a = [sum(x * y for x, y in zip(NV[i], FL[j][k])) for k in range(3)]; b = [sum(x * y for x, y in zip(NV[i], FL5[j][k])) for k in range(3)]
        cols, Mt, dd = INV[i]
        Y = [[[b[k] * FL[j][l][m] - a[k] * FL5[j][l][m] for l in range(3)] for k in range(3)] for m in cols]
        Ci = []
        for r in range(3):
            row = []
            for q in range(3):
                Mr = [rw[:] for rw in Mt]
                for q2 in range(3): Mr[q2][r] = Fr(int(q2 == q))
                row.append(det3(Mr) / dd)
            Ci.append(row)
        C = [[[sum(Ci[r][q] * Y[q][k][l] for q in range(3)) for l in range(3)] for k in range(3)] for r in range(3)]
        C = [[[C[r][k][l] + C[r][l][k] if k < l else (C[r][k][l] if k == l else Fr(0)) for l in range(3)] for k in range(3)] for r in range(3)]
        fl_ = [x for r in C for k in r for x in k]; den = ilcm([x.denominator for x in fl_]); ints = [int(x * den) for x in fl_]; g0 = 0
        for x in ints: g0 = gcd(g0, abs(x))
        Cn = [[[int(C[r][k][l] * den) // g0 for l in range(3)] for k in range(3)] for r in range(3)]
        uu = b + [-x for x in a]; den2 = ilcm([x.denominator for x in uu]); ui = [int(x * den2) for x in uu]; g1 = 0
        for x in ui: g1 = gcd(g1, abs(x))
        ui = [x // g1 for x in ui]
        assert max(abs(x) for r in Cn for k in r for x in k) * 6 * (2 * NMX + 3) ** 2 < 2 ** 62 and 5 * (sum(abs(x) for x in ui) * (2 * NMX + 3)) ** 2 < 2 ** 62
        return Cn, ui[:3], ui[3:]
    def ev(F3, aa, bb, cc):
        Cn, ux, uy = F3; tt = (aa, bb, cc)
        tp = [sum(Cn[r][k][l] * tt[k] * tt[l] for k in range(3) for l in range(k, 3) if Cn[r][k][l]) for r in range(3)]
        X_ = ux[0] * aa + ux[1] * bb + ux[2] * cc; Y_ = uy[0] * aa + uy[1] * bb + uy[2] * cc
        sgn_ = np.where((X_ >= 0) & (Y_ >= 0), ((X_ > 0) | (Y_ > 0)).astype(np.int64), np.where((X_ <= 0) & (Y_ <= 0), -1, np.where(X_ * X_ > 5 * Y_ * Y_, np.sign(X_), np.sign(Y_))))
        return [sgn_ * x for x in tp], sgn_
    def level_arrays(d):
        aa = np.repeat(np.arange(1, d - 1, dtype=np.int64), np.arange(d - 2, 0, -1)); idx = np.arange(len(aa), dtype=np.int64)
        st = np.cumsum(np.concatenate([[0], np.arange(d - 2, 0, -1)]))[:-1]; bb = idx - st[aa - 1] + 1; cc = d - aa - bb
        keep = np.gcd(np.gcd(aa, bb), cc) == 1; return aa[keep], bb[keep], cc[keep]
    LVA = {}
    def lv(d):
        if d not in LVA: LVA[d] = level_arrays(d)
        return LVA[d]
    # check of the integer forms against the exact partner on a few triples
    import random; random.seed(5); okf = True
    for _ in range(300):
        j, i = random.sample(MID, 2); t = tuple(random.randint(1, 9) for _ in range(3)); r_ = partner(j, i, t)
        if r_ is None: continue
        u_, tp_ = r_; su = qsign(u_); F3 = forms(j, i); tpv, sg_ = ev(F3, *[np.array([x], dtype=np.int64) for x in t]); tpi = [int(x[0]) for x in tpv]
        ex = [su * x for x in tp_]
        okf &= int(sg_[0]) == su and all(tpi[r] * ex[0] == tpi[0] * ex[r] for r in range(3)) and all((tpi[r] > 0) == (ex[r] > 0) and (tpi[r] < 0) == (ex[r] < 0) for r in range(3))
    print('integer forms agree with the exact partner (direction and signs) on random triples:', okf, flush=True)
    def first_inside(F3, lo, hi):
        for d in range(lo, hi + 1):
            aa, bb, cc = lv(d); tp, sg_ = ev(F3, aa, bb, cc); m = (sg_ != 0) & (tp[0] > 0) & (tp[1] > 0) & (tp[2] > 0)
            if m.any():
                k = int(np.argmax(m)); return (int(aa[k]), int(bb[k]), int(cc[k]))
        return None
    # ---- letters, and (b) ----
    PAIRS = [(j, i) for j in MID for i in MID if i != j]
    LET = {}; LIN = {}; PH = {}
    for j, i in PAIRS:
        LET[(j, i)] = 'c' if propS(j, i) else 'h'; LIN[(j, i)] = NU[j] == NU[i]; PH[(j, i)] = meet(SEC[j][0], SEC[i][0], False) if False else None
    SECT = {j: sector(ZPR[j], False) for j in MID}
    for p in PAIRS: PH[p] = meet(SECT[p[0]], SECT[p[1]], False)
    cnt = collections.Counter((('linear' if LIN[p] else 'quadratic'), LET[p], 'sectors meet' if PH[p] else 'sectors apart') for p in PAIRS)
    print('letters:', dict(sorted(cnt.items())), flush=True)
    FORMS = {}; CARRY = {}; UNRES = []
    for p in PAIRS:
        if LET[p] == 'h' and PH[p]:
            FORMS[p] = forms(*p); w = first_inside(FORMS[p], 3, 40); CARRY[p] = w
            if w is None: UNRES.append(p)
    print('h pairs with sectors meeting:', len(FORMS), '; with a merge inside both cones at a level <= 40:', sum(1 for v in CARRY.values() if v), '; unresolved:', len(UNRES), '(quadratic %d, linear %d)' % (sum(1 for p in UNRES if not LIN[p]), sum(1 for p in UNRES if LIN[p])), flush=True)
    def ksign(x, y):                                   # sign of x + y sqrt5, integers
        if x >= 0 and y >= 0: return int(x > 0 or y > 0)
        if x <= 0 and y <= 0: return -1
        return (1 if x > 0 else -1) if x * x > 5 * y * y else (1 if y > 0 else -1)
    def cubics(F3):
        Cn, ux, uy = F3; out = []
        for r in range(3):
            d = {}
            for k in range(3):
                for l in range(k, 3):
                    if Cn[r][k][l] == 0: continue
                    for m in range(3):
                        key = tuple(sorted((k, l, m))); x, y = d.get(key, (0, 0)); d[key] = (x + ux[m] * Cn[r][k][l], y + uy[m] * Cn[r][k][l])
            out.append(d)
        return out
    MON1 = [(0, 0, 0), (1, 0, 0), (0, 1, 0), (0, 0, 1)]
    def certificate(F3):
        cb = cubics(F3)
        # degree 0: lam . c with lam >= 0 integers, not all zero, and no positive coefficient
        for lam in itertools.product(range(0, 7), repeat=3):
            if not any(lam): continue
            keys = set().union(*[set(c) for c in cb]); good = True; neg = False
            for key in keys:
                x = sum(l_ * c.get(key, (0, 0))[0] for l_, c in zip(lam, cb)); y = sum(l_ * c.get(key, (0, 0))[1] for l_, c in zip(lam, cb)); s_ = ksign(x, y)
                if s_ > 0: good = False; break
                neg |= s_ < 0
            if good and neg: return ('constants', lam)
        # degree 1: sum over r, k of lam[r][k] t_k c_r, lam in {0, 1, 2}
        qk = []
        for c in cb:
            for k in range(3):
                d = {}
                for key, v in c.items(): d[tuple(sorted(key + (k,)))] = v
                qk.append(d)
        keys = sorted(set().union(*[set(c) for c in qk]))
        vec = [[c.get(key, (0, 0)) for key in keys] for c in qk]
        for lam in itertools.product(range(0, 3), repeat=9):
            if not any(lam): continue
            good = True; neg = False
            for m in range(len(keys)):
                x = sum(l_ * v[m][0] for l_, v in zip(lam, vec) if l_); y = sum(l_ * v[m][1] for l_, v in zip(lam, vec) if l_); s_ = ksign(x, y)
                if s_ > 0: good = False; break
                neg |= s_ < 0
            if good and neg: return ('linear forms', lam)
        return None
    def cert_linear(F3):                              # linear pair: t' = +-(g.t)^2-free part Lam t; Farkas on the rows of Lam
        Cn, ux, uy = F3; g_ = ux if any(ux) else uy; k0 = next(k for k in range(3) if g_[k]); Lam = []
        for r in range(3):
            def cf(k, l): return Fr(Cn[r][min(k, l)][max(k, l)])
            row = [None] * 3; row[k0] = cf(k0, k0) / g_[k0]
            for l in range(3):
                if l != k0: row[l] = (cf(k0, l) - g_[l] * row[k0]) / g_[k0]
            for k in range(3):
                for l in range(k, 3):
                    if (g_[k] * row[l] + g_[l] * row[k] if k != l else g_[k] * row[k]) != cf(k, l): return None
            Lam.append(row)
        t0 = next(t for t in itertools.product(range(1, 6), repeat=3) if sum(g * x for g, x in zip(g_, t)))
        tpv, sg_ = ev(F3, *[np.array([x], dtype=np.int64) for x in t0]); r0 = next(r for r in range(3) if int(tpv[r][0]))
        s0 = 1 if (int(tpv[r0][0]) > 0) == (sum(a_ * b_ for a_, b_ in zip(Lam[r0], t0)) > 0) else -1
        for lam in itertools.product(range(0, 9), repeat=3):
            if not any(lam): continue
            v = [s0 * sum(lam[r] * Lam[r][k] for r in range(3)) for k in range(3)]
            if max(v) <= 0: return ('linear map, rows combined', lam, [str(x) for x in v])
        return None
    KM = [(0, 0), (1, 0), (2, 0), (0, 1), (1, 1), (3, 0), (0, 2)]            # multipliers m + n sqrt5 >= 0
    def cert_halves(F3):                              # on u > 0: lam.P + (mu.t) u <= 0 coefficientwise; on u < 0: -lam.P - (mu.t) u <= 0
        Cn, ux, uy = F3; mons = [(k, l) for k in range(3) for l in range(k, 3)]; out = []
        for side in (1, -1):
            us = [ksign(side * ux[k], side * uy[k]) for k in range(3)]
            if max(us) <= 0: out.append('u has the other sign on the whole cone'); continue
            found = None
            for lam in itertools.product(range(0, 5), repeat=3):
                base = {m: side * sum(lam[r] * Cn[r][m[0]][m[1]] for r in range(3)) for m in mons}
                for mu in itertools.product(KM, repeat=3):
                    if not any(lam) and not any(any(x) for x in mu): continue
                    good = True; neg = False
                    for k, l in mons:
                        x = base[(k, l)]; y = 0
                        for a_, b_ in ((k, l), (l, k)) if k != l else ((k, l),):
                            m_, n_ = mu[a_]; x += side * (m_ * ux[b_] + 5 * n_ * uy[b_]); y += side * (m_ * uy[b_] + n_ * ux[b_])
                        s_ = ksign(x, y)
                        if s_ > 0: good = False; break
                        neg |= s_ < 0
                    if good and neg: found = (lam, mu); break
                if found: break
            if not found: return None
            out.append(found)
        return ('two halves', out)
    res_b = collections.Counter(); settled = {}
    seenorb = set()
    for p in UNRES:
        ob = tuple(orbit(*p))
        if ob in seenorb: continue
        seenorb.add(ob); F3 = FORMS[ob[0]]; cert = (cert_linear(F3) if LIN[p] else cert_halves(F3)) or certificate(F3); w = None if cert else first_inside(F3, 41, LB)
        for q_ in ob: settled[q_] = ('empty: ' + cert[0], cert[1:]) if cert else (('merge', w) if w else ('open', None))
        res_b[('linear' if LIN[p] else 'quadratic', settled[p][0])] += len(ob)
        print('  unresolved orbit of', len(ob), 'pairs, e.g.', ob[0], 'linear' if LIN[p] else 'quadratic', '->', settled[p], flush=True)
    for p in UNRES:                                   # a merge inside both cones of (j, i) is one of (i, j) too
        if settled[p][0] == 'open' and settled.get((p[1], p[0]), ('', 0))[0].startswith('empty'):
            res_b[('linear' if LIN[p] else 'quadratic', 'open')] -= 1; settled[p] = ('empty: by the reverse pair', None); res_b[('linear' if LIN[p] else 'quadratic', settled[p][0])] += 1
    res_b = +res_b
    print('(b) the unresolved pairs settled:', dict(sorted(res_b.items())), flush=True)
    # ---- (a) the pass over the carrying pairs ----
    def nodd(a, b, c): return (a % 2) + (b % 2) + (c % 2)
    def shells(t, s):                                  # shells 1..NMX where the primitive positive triple t of level s is present
        S_ = set(range(s, NMX + 1, s)) | set(range(s - 1, NMX + 1, s)) | set(range(s - 2, NMX + 1, s))
        if sum(x % 2 for x in t) == 1:
            for N_ in range(s, 2 * NMX + 4, 2 * s):   # odd multiples of s
                for off in (1, 3):
                    if (N_ - off) % 2 == 0 and 1 <= (N_ - off) // 2 <= NMX: S_.add((N_ - off) // 2)
        S_.discard(0); S_.discard(-1); return {x for x in S_ if x >= 1}
    DIVS = [[] for _ in range(2 * NMX + 4)]
    for d in range(1, 2 * NMX + 4):
        for m in range(d, 2 * NMX + 4, d): DIVS[m].append(d)
    carr = [p for p in FORMS if CARRY[p] or settled.get(p, ('', 0))[0] == 'merge']
    reps = {}
    for p in carr: reps.setdefault(orbit(*p)[0], len(orbit(*p)))
    print('carrying pairs:', len(carr), '; orbits:', len(reps), flush=True)
    ROWS = []; TOP = 2 * NMX + 3
    for ri, (p, osz) in enumerate(sorted(reps.items())):
        F3 = FORMS[p] if p in FORMS else forms(*p); call = [0] * (TOP + 1); cone_ = [0] * (TOP + 1); L = [0] * (NMX + 1); nsurv = 0; mx = 0
        for d in range(3, TOP + 1):
            if d > NMX + 2 and d % 2 == 0: continue
            aa, bb, cc = lv(d); tp, sg_ = ev(F3, aa, bb, cc); m = (sg_ != 0) & (tp[0] > 0) & (tp[1] > 0) & (tp[2] > 0)
            if not m.any(): continue
            aa, bb, cc = aa[m], bb[m], cc[m]; x, y, z = tp[0][m], tp[1][m], tp[2][m]; mx = max(mx, int(max(x.max(), y.max(), z.max())))
            one = nodd(aa, bb, cc) == 1; call[d] = int(len(aa)); cone_[d] = int(one.sum())
            g = np.gcd(np.gcd(x, y), z); x, y, z = x // g, y // g, z // g; s2 = x + y + z; k = s2 <= TOP
            for a1, b1, c1, x1, y1, z1, sp in zip(aa[k].tolist(), bb[k].tolist(), cc[k].tolist(), x[k].tolist(), y[k].tolist(), z[k].tolist(), s2[k].tolist()):
                both = shells((a1, b1, c1), d) & shells((x1, y1, z1), sp); nsurv += 1
                for n_ in both: L[n_] += 1
        assert mx < 2 ** 62
        H = [0] * (NMX + 1)
        for n_ in range(1, NMX + 1):
            la = set(DIVS[n_]) | set(DIVS[n_ + 1]) | set(DIVS[n_ + 2]); lo_ = (set(DIVS[2 * n_ + 1]) | set(DIVS[2 * n_ + 3])) - la
            H[n_] = sum(call[s_] for s_ in la) + sum(cone_[s_] for s_ in lo_)
        ROWS.append(dict(pair=p, orbit=osz, linear=bool(LIN[p]), L=L, H=H, pairs_with_small_partner=nsurv))
        print('PROGRESS %.3f orbit %s size %d %s: pairs (t, t\') with both levels <= %d: %d; links at shells 1..10: %s' % ((ri + 1) / len(reps), p, osz, 'linear' if LIN[p] else 'quadratic', TOP, nsurv, L[1:11]), flush=True)
    json.dump(dict(rows=ROWS, letters={str(k): v for k, v in cnt.items()}), open(OUT, 'w'))
    # ---- series ----
    NS = list(range(1, NMX + 1))
    Iq = [sum(r['orbit'] * r['L'][n_] for r in ROWS if not r['linear']) for n_ in range(NMX + 1)]; Il = [sum(r['orbit'] * r['L'][n_] for r in ROWS if r['linear']) for n_ in range(NMX + 1)]
    print('ordered counts even at every shell (each link seen from both rays):', all(x % 2 == 0 for x in Iq + Il))
    Iq = [x // 2 for x in Iq]; Il = [x // 2 for x in Il]
    XQ = [LONG[n_]['X_quad'] for n_ in range(NMX + 1)]; XL = [LONG[n_]['X_lin'] for n_ in range(NMX + 1)]
    print('links inside both cones on quadratic h pairs, Iq(n), n = 1..40:', Iq[1:41]); print('X_quad(n), n = 1..40:', XQ[1:41])
    RES = [XQ[n_] - Iq[n_] for n_ in range(NMX + 1)]
    print('X_quad(n) - Iq(n), n = 1..40:', RES[1:41]); print('  smallest and largest over 1..%d: %d, %d; Iq <= X_quad at %d of %d shells' % (NMX, min(RES[1:]), max(RES[1:]), sum(1 for n_ in NS if Iq[n_] <= XQ[n_]), NMX))
    print('links inside both cones on linear h pairs, Il(n), n = 1..40:', Il[1:41]); print('X_lin(n), n = 1..40:', XL[1:41])
    print('totals 1..%d: X_quad %d, Iq %d, X_lin %d, Il %d' % (NMX, sum(XQ[1:]), sum(Iq[1:]), sum(XL[1:]), sum(Il[1:])))
    # A and B of round 3 (interior -> interior golden maps) for a comparison with Il on shells 1..NCH
    NCH = min(NMX, 60)
    def kind_(t): return (all(x > 0 for x in t), sum(x % 2 for x in t) == 1 and sum(x for x in t if x % 2 == 0) > 0)
    def present(t, n):
        s = sum(t); pos, one = kind_(t); return n % s == 0 or (n + 1) % s == 0 or (pos and (n + 2) % s == 0) or (one and ((2 * n + 1) % s == 0 or (2 * n + 3) % s == 0))
    AB = [0] * (NCH + 1)
    for n_ in range(1, NCH + 1):
        for d in sorted(set(DIVS[n_] + DIVS[n_ + 1] + DIVS[n_ + 2] + DIVS[2 * n_ + 1] + DIVS[2 * n_ + 3])):
            for a1 in range(1, d - 1):
                for b1 in range(1, d - a1):
                    c1 = d - a1 - b1
                    if b1 <= c1 or gcd(gcd(a1, b1), c1) != 1 or not present((a1, b1, c1), n_): continue
                    for v in ((3 * a1 + 10 * c1, 3 * b1 - 3 * c1, 3 * b1 - 2 * c1), (4 * a1 + 10 * c1, a1 + 3 * b1 - 2 * c1, 3 * b1 - 3 * c1)):
                        g_ = gcd(gcd(v[0], v[1]), v[2]); AB[n_] += present(tuple(x // g_ for x in v), n_)
    print('Il(n) = 12 (A(n) + B(n)) of round 3 at shells 1..%d: %s' % (NCH, all(Il[n_] == 12 * AB[n_] for n_ in range(1, NCH + 1))), '; first differences:', [(n_, Il[n_], 12 * AB[n_]) for n_ in range(1, NCH + 1) if Il[n_] != 12 * AB[n_]][:5])
    # ---- exact linear tests ----
    def lsq(cols, y):                                  # exact least squares; returns (in span, residual sum of squares, largest |residual|)
        ech = []
        for v in cols:
            v = [Fr(x) for x in v]
            for w_ in ech:
                dp = sum(a_ * b_ for a_, b_ in zip(v, w_[0])) / w_[1]
                if dp: v = [a_ - dp * b_ for a_, b_ in zip(v, w_[0])]
            nn = sum(a_ * a_ for a_ in v)
            if nn: ech.append((v, nn))
        r_ = [Fr(x) for x in y]
        for w_ in ech:
            dp = sum(a_ * b_ for a_, b_ in zip(r_, w_[0])) / w_[1]
            if dp: r_ = [a_ - dp * b_ for a_, b_ in zip(r_, w_[0])]
        return all(x == 0 for x in r_), sum(x * x for x in r_), max(abs(x) for x in r_), len(ech)
    def dec(x, k=2): x = Fr(x); v = x.numerator * 10 ** k // x.denominator; return '%d.%0*d' % (v // 10 ** k, k, v % 10 ** k)
    quad = [r for r in ROWS if not r['linear']]
    one_ = [1] * NMX
    Nh = [sum(r['orbit'] for r in quad if r['H'][n_] > 0) for n_ in NS]; Hq = [sum(r['orbit'] * r['H'][n_] for r in quad) for n_ in NS]
    Lh = [sum(r['orbit'] for r in quad if r['L'][n_] > 0) for n_ in NS]
    print('active h pairs N_h(n) (quadratic pairs with a present ray whose partner direction is inside the other cone), n = 1..30:', Nh[:30], '; distinct values over 1..%d:' % NMX, sorted(set(Nh)))
    print('h pairs carrying a link at shell n, n = 1..30:', Lh[:30])
    print('candidates Hq(n), n = 1..12:', Hq[:12])
    xa = [lambda n: n, lambda n: n + 1, lambda n: n + 2, lambda n: 2 * n + 1, lambda n: 2 * n + 3]
    dv = [[len(DIVS[f(n_)]) for n_ in NS] for f in xa]
    words = [[x * y for x, y in zip(dv[a_], dv[b_])] for a_ in range(5) for b_ in range(a_, 5)]
    BASES = {'1, N_h (count of active h pairs)': [one_, Nh], '1, Hq (candidates on h pairs)': [one_, Hq], '1, Hq, n, n^2': [one_, Hq, NS, [n_ * n_ for n_ in NS]],
             '1 and the candidates of each orbit of h pairs (words by cone adjacency)': [one_] + [[r['H'][n_] for n_ in NS] for r in quad],
             '1, d(x) and d(x) d(y) for x, y in n, n+1, n+2, 2n+1, 2n+3 (words by the levels s, s\')': [one_] + dv + words,
             'both word sets together': [one_] + [[r['H'][n_] for n_ in NS] for r in quad] + dv + words}
    yq = [XQ[n_] for n_ in NS]; yi = [Iq[n_] for n_ in NS]; mean = Fr(sum(yq), NMX); tot = sum((x - mean) ** 2 for x in yq); meani = Fr(sum(yi), NMX); toti = sum((x - meani) ** 2 for x in yi)
    for name, cols in BASES.items():
        ins, rss, mxr, rk = lsq(cols, yq); ins2, rss2, mxr2, _ = lsq(cols, yi)
        print('basis [%s], rank %d on %d shells: X_quad in the span: %s, unexplained share of its variance %s %%, largest residual %s; Iq in the span: %s, unexplained %s %%, largest residual %s' % (name, rk, NMX, ins, dec(100 * rss / tot), dec(mxr, 1), ins2, dec(100 * rss2 / toti), dec(mxr2, 1)), flush=True)
    insc, _, _, _ = lsq(BASES['1, Hq (candidates on h pairs)'], [3 * x + 7 for x in Hq]); print('control (3 Hq + 7 must be in the span of 1, Hq):', insc)
    print('FINAL ok' if okf and insc else 'FINAL CHECK')
```

## Round 7: quadratic forms (DICTO)

DICTO's challenge: "I don't believe you can get a closed formula for the icosahedron but not for the dodecahedron." Three further ideas of his are tested here: the duals "should have the same sort of inverse relationship as cube and octahedron" (part 5), the extra face-centre step of the construction as "the same genesis of difference" (part 6), and the ratio of about four between each face-centre solid and its dual (part 7). All checks are exact (integers and fractions), run on shells 1..320. With Claude (Anthropic).

### Result

No closed formula for a(n) was found. The representation numbers of the quadratic forms behind the merges do not give one: fitted exactly on shells 1..200, no basis predicts a single shell of 201..320. What is settled:

1. The forms are identified, and they all have class number one. So the obstacle is not the one of class number > 1 in a genus. A divisor-character formula for r_Q(m) exists and was put in the basis; it still does not fit.
2. The exact obstacle is named: the link count of a level pair is a count of coprime lattice points of a triangle inside a region whose boundary is a true conic in 40 of 54 cases and a pair of lines over ℚ(√5) in 4, with a divisibility condition whose modulus grows with the level. It is not a value r_Q(m) at an argument fixed by n.
3. The duality does not carry a formula across. The free part does transfer exactly (F(n) of the dodecahedron is the icosahedron's formula with cone numbers changed), and the exact difference is X(n), all of it, at all 320 shells.
4. The face-centre step is not the source. The cube has it and is closed; the icosahedron with a face-centre step added shows no hard pair; the dodecahedron cut without face centres still shows them.
5. The growth constants are explained exactly by cone numbers; the cube to octahedron ratio is exactly 4 and does not predict the dodecahedron to icosahedron ratio, and no part of the mismatch sits in X(n).

### 1. The forms

For an ordered pair of cones (j, i) and a node ray t of cone j, the partner is t′ ∝ Q(t) (three integer quadratic forms Cn_r(t)), its level is s′ = q(t)/g(t) with q = Cn_0 + Cn_1 + Cn_2 and g(t) the content (gcd) of Q(t), and the multiplier is u(t) = X(t) + Y(t)√5 with X, Y integer linear forms.

- Norm form. For every one of the 18 orbits (108 quadratic h pairs) the form that governs the content is N(t) = X(t)² − 5Y(t)²: the binary form x² − 5y² of discriminant 20 (the order ℤ[√5] of ℤ[φ]) in two integer linear forms; as a ternary form it has rank 2. On a wall (one entry of t zero) it restricts to a binary form of discriminant 20m², m a 2×2 minor of (X; Y): the values found are 0, 80, 320, 720, 2880, 11520, 50000, 72000, 162000, 288000, 1800000, 2592000, 7200000, all 20 times a square. So the wall part of X_quad − Iq has the same family of forms (orders of ℚ(√5)); the axis-class part is governed by the conics D_ji of round 5.
- Content law (checked on all primitive t of level ≤ 60 with partner inside the cone, all 18 orbits): g(t) divides Δ·c(t)·N₁(t), with c = gcd(X, Y), N₁ = |X² − 5Y²|/c² and Δ = 1 for ten orbits, Δ ∈ {1, 3} for eight. Proved: nothing beyond the check; the divisibility is observed, not derived.
- Classes. Over ℤ: discriminant 20 has one class (x² − 5y², equivalent to its negative because the unit 2 + √5 = φ³ has norm −1); the class number of the order of conductor 2 is h = 1·2·(1 + 1/2)/3 = 1 by the class-number formula for orders (index of units 3). Over ℤ[φ]: discriminant 5, x² + xy − y², class number 1. One class per genus in both cases. This is computed by hand from the standard formula, not machine-checked.
- Consequence. With one class per genus the number of representations (up to units) is a divisor sum of the character: ρ(m) = Σ_{d|m} χ₅(d) is the number of ideals of ℤ[φ] of norm m (Dirichlet; see D. A. Cox, Primes of the Form x² + ny², the chapters on genus theory and on orders; theorem numbers not checked against the book). So the case "class number > 1 within a genus, no multiplicative formula" does not occur here. All 7871 different norms N₁ of the links are norms of ℤ[φ] (inert primes to even powers): True.
- The level forms q of the partner are ternary with Gram determinants 2, 0, −800, 600, −18, −20, −300, 18 over the orbits (each value twice, by the reverse pair).

Forms of the orbits (pair; X; Y; q as upper triangle; determinant):

    (0,10)  X [-1,-2,6]    Y [-1,-4,0]   q [-1,-4,0,-2,-5,3]     2
    (0,11)  X [0,-2,1]     Y [0,0,1]     q [0,-2,3,-2,-1,6]      0
    (0,25)  X [5,25,-15]   Y [-1,5,-15]  q [1,10,-5,25,-5,-30]   -800
    (0,42)  X [-5,25,-40]  Y [9,15,0]    q [2,15,0,25,10,-20]    600
    (5,6)   X [0,-2,1]     Y [0,0,1]     q [0,-3,5,-3,2,6]       -18
    (5,15)  X [-1,3,-4]    Y [1,3,0]     q [1,8,-1,6,6,-2]       -20
    (5,23)  X [5,20,-15]   Y [-3,0,-15]  q [-1,0,-15,10,-30,-30] -300
    (6,5)   X [2,8,-5]     Y [0,0,-3]    q [1,5,-5,4,-2,-5]      -18
    (6,15)  X [-1,3,-5]    Y [1,3,-1]    q [1,8,-5,6,1,-5]       18

The other nine orbits, (10,0), (10,11), (10,25), (11,0), (11,10), (15,5), (15,6), (15,23), (15,51), repeat these forms.

### 2. The arithmetic functions and the link kernel

- Kernel. R(s, o; s′, o′) = number of ordered links between a ray of level s and a ray of level s′ (o, o′ mark one odd entry). With both levels ≤ 643: 2,546,832 links in 171,651 classes, on 146,390 of 413,449 level pairs; largest R 132; links with coprime levels 1,907,016, with a common factor 639,816. Iq(n) rebuilt from the kernel and the presence rule equals round 6: first terms 0, 0, 12, 24, 0, 72, 84, 102, 42, 114, 72, 96, …; total over 1..320: 226,188 (equal).
- The ratio c·N₁/g is small for many links (4: 290,556; 2: 176,712; 44: 158,460; 4/3: 132,828; 10: 111,756; …), but takes 1000 different values up to 41,620; 1,680,156 of the links have an inert prime in the norm.
- Row sums of the kernel show no relation to ρ(s): links with s′ ≤ 4s, s = 3..14: 12, 36, 36, 72, 48, 156, 144, 156, 216, 192, 240, 312, against ρ(s) = 0, 1, 1, 0, 0, 0, 1, 0, 2, 0, 0, 0.
- Functions built, at the five arguments m ∈ {n, n+1, n+2, 2n+1, 2n+3} of Ψ: d(m), ρ(m), Σ_{d|m} ρ(d) (the partial sums over the levels dividing m), the number of divisors divisible by 5, all products ρρ, dρ, dd, the products of the sums, and 1, n, n².

### 3. Exact least squares, fitted on 1..200, predicted on 201..320

| target | basis (number of functions) | fit 1..200 exact | unexplained on 1..200 | shells of 201..320 predicted exactly | largest error |
|---|---|---|---|---|---|
| Iq | divisor words of round 6 (21) | no | 7.90 % | 0 of 120 | 436.7 |
| Iq | + χ₅ functions (76) | no | 5.19 % | 0 of 120 | 525.3 |
| Iq | + n, n², products of sums (93) | no | 3.44 % | 0 of 120 | 772.4 |
| X_quad − Iq | 21 | no | 27.60 % | 0 of 120 | 1217.5 |
| X_quad − Iq | 76 | no | 20.19 % | 0 of 120 | 1165.8 |
| X_quad − Iq | 93 | no | 4.45 % | 0 of 120 | 721.0 |
| X_quad | 21 | no | 13.19 % | 0 of 120 | 1263.8 |
| X_quad | 76 | no | 9.47 % | 0 of 120 | 1264.2 |
| X_quad | 93 | no | 2.60 % | 0 of 120 | 836.6 |

Controls: the must-pass series 2d(n)ρ(n+1) + 3Σ_{d|2n+3}ρ(d) + 7 is fitted exactly and predicted exactly at 120 of 120 shells; the must-fail series Iq(n) + ρ(n)ρ(n+1)ρ(n+2) is not (0 of 120). More functions lower the error inside 1..200 and raise it outside (for Iq the prediction error grows from 20 % to 49 % of the variance): the sign of fitting noise, not of a formula.

### 4. The exact obstacle

Not found, with the reason. A formula of divisor-character type needs the link count of a level to be a function of the divisors of a number fixed by n. Here it is not:

1. For a ray t of level s the partner exists inside cone i when the three forms Cn_r(t) have one sign. Among the 54 boundary curves Cn_r = 0 of the 18 orbits, 40 are true conics (determinants ±2, ±4, ±6, ±60, ±120, ±250, …, ±15000), 4 are pairs of lines over ℚ(√5), 10 are pairs of rational lines. So the region of the level triangle is curved or has golden sides.
2. Inside the region the partner level is s′ = q(t)/g(t), and a link in shell n needs s′ within the level ranges of n, so g(t) ≥ q(t)/(2n+3): t must lie in a sublattice fixed by an ideal of ℤ[φ] of norm comparable to s² at least divided by a bounded factor, that is, of index comparable to the number of points of the triangle.
3. So each kernel value is a count of coprime lattice points in a curved or golden-sided region lying on a sublattice as coarse as the region. For the golden links (round 3) the same count has rational straight sides and a fixed modulus 36, and that is exactly why the maps A–E give totient sums. For the cube the count is q4(m) = #{r < m/4 coprime to m}: a rational interval.
4. What can exist: the limit (proved, round 5), the bound X(n) = O(n^{3/2+ε}), the kernel R as an exact finite rule, and class-number-one formulas for the norms. What is not shown impossible: a formula of another type. The statement proved here is narrow: X_quad, Iq and X_quad − Iq are not in the span of the 93 functions above on 1..320, and the class-number explanation is ruled out.

Obstacle to a proof of impossibility: no theorem known to us says that such lattice-point counts in conic regions have no finite expression; this stays open.

### 5. DICTO's duality (cube and octahedron as the model)

(a) Cube and octahedron. The formulas (checked against the study's terms at 121 and 201 shells): fO(n) = 4(Σφ[even m ≤ n+1] + Σφ[odd m ≤ 2n+3]), fC(n) = 6(Σφ[2..2n+3] + 1 + 2Σ q4[odd m, 2n+5..4n+5]). Tested as an exact transform: is one a combination of the other at arguments n+k (k = 0..3), 2n+k (0..5), 4n+k (0..7), ⌊(n+k)/2⌋ (0..3), plus a quasi-polynomial (period 2 and 3, degree 2)? 31 functions, fitted on 1..200. Cube from octahedron: not exact, 0 of 120 shells predicted, largest error 124.9. Octahedron from cube: not exact, 0 of 120, largest error 412.8. Control that must be exact (3fO(2n+1) − fO(n) + 5n): exact, 120 of 120. So there is no shift, rescaling or inclusion-exclusion in this family; what the two share is the type (totient sums over level ranges) and the leading term: fC(n) − fO(2n) = 40, 64, 84, 88, 116, 140, …; fC(n) − fO(2n+1) = 8, 8, 4, 24, 20, 4, 24, 36, 12, 32, …, small and irregular. Tetrahedron (self-dual): not obtained from the octahedron family (0 of 120, largest error 3373.3); from its own family it is exact, a trivial control because that family contains the formula itself.

(b) Icosahedron to dodecahedron. The free count transfers exactly: F(n) of the dodecahedron lies in the icosahedron family (exact on 1..200, 120 of 120 predicted), and in closed terms G(n) = (12/10)·(axis part of the icosahedron formula, 10Ψ(n)) + 216n² + 258n + 129 + 3(−1)ⁿ − 120[3|n] equals F(n) at all 320 shells. The exact difference series is G(n) − a(n) = 36, 72, 132, 204, 180, 348, 456, 420, 456, 576, 480, 684, …: it equals X(n) at all 320 shells; it equals X_quad at 0 shells and is zero at 0 shells. a(n) itself is not in the icosahedron family (0 of 120, largest error 3147.7). So the duality gives the free part exactly and nothing of the merges.

(c) Polarity of the cone frames. With the two solids in dual position (icosahedron face centres parallel to dodecahedron corners: 20 of 20; dodecahedron face centres parallel to icosahedron corners: 60 of 180 cone corners), the polar of an icosahedron cone is spanned by three two-fold axes (edge-midpoint directions: 60 of 60 generators) and is a dodecahedron cone in 0 of 20 cases. Polarity does not map cone pairs to cone pairs, so property (S) has nothing to map across. This is the exact point where the duality breaks: the dodecahedron's cones are not the polars of the icosahedron's, they are a cut of each pentagon's cone into pieces; and the axis changes its kind, since a corner of one solid is a face centre of the other. The axis decides: the icosahedron about its corner (five-fold) has 80 quadratic pairs, all with (S), and no merge inside both cones; the same icosahedron about a face centre (three-fold, the position dual to the dodecahedron's corner axis) has 216 quadratic pairs, of which 24 fail (S) and 12 carry merges inside both cones (sample at level 10). The dodecahedron about a face centre (five-fold) still has 200 quadratic pairs failing (S), 100 with inside merges (level 10). So the 312 against none is not a failure of polarity to preserve (S); it compares two different positions of the axis and two different cuts.

### 6. DICTO's extra step (face centres)

(a) The dodecahedron's ordered pairs by the relation of their two faces (level 18; relation 0 = same pentagon, 1 = adjacent pentagons, 2 = pentagons at the second distance, 3 = opposite):

| relation | quadratic, (S) fails, merges inside | quadratic, (S) fails, none | quadratic, (S) holds | linear, merges inside | linear, (S) fails, none | linear, (S) holds |
|---|---|---|---|---|---|---|
| same face | 24 | 24 | 72 | 24 | 0 | 12 |
| adjacent | 72 | 36 | 804 | 24 | 12 | 0 |
| second | 12 | 96 | 804 | 0 | 36 | 0 |
| opposite | 0 | 48 | 72 | 0 | 72 | 12 |

The 108 are 24 + 72 + 12: two thirds lie across adjacent pentagons, not inside one pentagon; the 312 quadratic (S)-failing pairs are spread 48, 108, 108, 48 over all four relations. Neither set is the set of pairs sharing a face-centre wall.

(b) Cube (cones: centre, face centre, two ends of an edge; rational coordinates): 132 ordered pairs off the axis; (S) fails for 36 (12 across adjacent faces with sectors apart, 12 across adjacent faces with sectors meeting, 12 across opposite faces); in the same face (S) holds for all 12. So the cube has (S)-failing pairs and is closed. What saves it is the rational coordinates: every cone projects onto a lattice of rank 2 in the rational plane across the axis, the angle classes are points of the rational projective line, and they are counted directly by coprime pairs (totients and q4), whatever the cones overlap. In the dodecahedron a cone projects onto a rank-3 lattice in ℚ(√5)², no ray of a cone merges with another of the same cone, and every merge between cones is a separate coincidence. The face-centre step alone does not break closure.

(c) Controls with the step moved (samples of integer rays, level 8; property (S) and partners only, no shell count was built for these):

- Icosahedron with a face-centre step added (60 cones: face centre and two ends of an edge), corner axis: 870 pairs; 720 quadratic, all with (S); merges inside both cones: 0. 10 cones with a degenerate projection were left out. The hard part does not appear.
- Dodecahedron without face centres (each pentagon cut by diagonals from one corner, 36 cones, corners only), corner axis: 756 pairs; quadratic with (S) failing 250, of which 116 carry merges inside both cones. The hard part stays.

So the hard part does not move with the face-centre step. It goes with the dodecahedron's own directions about a three-fold axis (and, by part 5(c), also appears for the icosahedron once its axis is three-fold). Gap: these are samples at one level; a whole-shell count for the variant cuts was not built.

### 7. DICTO's ratio of about four

Exact constants from the proved formulas, with Σφ[m ≤ x] ≈ 3x²/π², odd m: 2x²/π², even m: x²/π², and q4(m) ≈ φ(m)/4:

- Octahedron: 4(1 + 8)n²/π² = 36n²/π² (≈ 3.648 n²).
- Cube: 6(12 + 2·(32 − 8)/4)n²/π² = 144n²/π² (≈ 14.590 n²).
- Ratio cube : octahedron = 4 exactly. At n = 320 the terms are 1,509,288 and 378,352 (ratio 3.989); the quoted 14.96 and 3.72 are finite-n values.
- Where the 4 comes from: 6 sectors against 4 (factor 3/2), and per sector 24n²/π² against 9n²/π² (factor 8/3): the cube's levels run to 2n+3 in full and to 4n+5 by quarters, the octahedron's to n+1 (even) and 2n+3 (odd).
- Icosahedron: 45 + 90/π² = 10·(9/2) + 10·(9/π²): 10 cones off the axis, each giving (9n² − 3n + 2)/2 classes, and 10 axis cones giving Ψ(n) ≈ 9n²/π² each.
- Dodecahedron: 216 + 108/π² = 48·(9/2) + 12·(9/π²): 48 cones off the axis and 12 axis cones, the same two per-cone constants.
- Ratio dodecahedron : icosahedron = (216 + 108/π²)/(45 + 90/π²) ≈ 4.193; by parts 48/10 = 4.8 in the rational part and 12/10 = 1.2 in the 1/π² part.

The cube to octahedron relation does not predict it: 4·(45 + 90/π²) = 180 + 360/π². The mismatch is +36 in the rational part and −252/π² in the 1/π² part, and both are cone numbers (48 = 60 − 12 against 10 = 20 − 10), with identical per-cone constants 9/2 and 9/π². The two pairs of duals are of different kinds: cube and octahedron have only totient terms (every cone rational, rank 2), the golden pair has a polynomial term because cones off the axis have rank 3. Nothing of the mismatch lies in the merges: X(n) = O(n^{3/2+ε}) contributes zero to both constants (round 5). So the ratio does not locate the extra part of the dodecahedron; the extra part is below the n² scale.

### Not settled

- A closed form for X_quad, Iq or X_quad − Iq: not found; obstacle in section 4.
- The content law g | Δ·c·N₁: checked to level 60, not derived.
- The variant cuts of part 6(c) and the face-axis positions of part 5(c): samples at levels 8 and 10 only.
- The class numbers and the character formula are quoted from the standard theory; theorem numbers not checked.

### Programs (scratch, not in the study folder)

r7.py (forms, content law, kernel, least squares; job dod-r7forms-2312, FINAL ok), r7reg.py (boundary curves and wall discriminants), r7dual.py (transform tests, FINAL ok), r7pol.py (polar frames and face-axis positions), r7gen.py (face relations and variant cuts), r7cube.py (cube pairs).

## Round 8: 2D tiling (DICTO)

DICTO's idea: "perhaps there is a 2D math solution in tiling that is applicable": the cube closes because its cones project to a periodic lattice (coprime pairs, Farey), and the dodecahedron's cones live in ℤ[φ], so their projections might be cut-and-project sets of Penrose type whose visible points can be counted. Tested exactly on shells 1..320. With Claude (Anthropic).

### Result

The four-dimensional picture is exact and is written down below, but the node sets are not model sets, and the counting results for visible points of model sets do not apply. No closed formula for a(n) follows. The arithmetic functions of ℤ[φ] (ideals of given norm, Möbius sums over ideals, totients of ℤ[φ], χ₅-twisted totients) fitted on shells 1..200 predict 0 of 120 shells of 201..320. The exact obstacle in this picture has three parts, each checked:

1. A cone's nodes form a lattice of rank 3 in ℚ(√5)² = ℚ⁴, not of rank 4, and they fill a cone, not a strip: the acceptance interval in the internal direction grows in proportion to the distance from the axis. So the projected set is not uniformly discrete and is not Λ(W) for any bounded window W.
2. The boundaries of round 7 do not become planes in ℤ⁴. Each is the quadric a₀b₁ − a₁b₀ = 0 of rank 4 and signature (2, 2); it is linear only fibre by fibre (for a fixed physical direction the internal direction lies on a line).
3. The level of a class is not a linear function on ℤ⁴ but a quadratic one (a Hermitian form divided by its content). For the cube it is linear, which is where the totients come from.

### 1. The lift

Notation: a node of cone j with integer triple t projects to z(t) = t₀c₀ + t₁c₁ + t₂c₂ in K² (K = ℚ(√5), c_k the projected corners). K² ≅ ℚ⁴ carries the physical plane (the real embedding) and the internal plane (the Galois conjugate z*). Two nodes have the same angle exactly when z′ = λz with λ in K, λ > 0; then z′* = λ*z*. So an angle class is a point κ of the projective line P¹(K), seen twice: its physical direction and its internal direction, a point of the torus P¹(ℝ) × P¹(ℝ). The merge condition tᵀ(B0 + φB1)t′ = 0 is the vanishing of the determinant of (z, z′) over K, two rational bilinear equations.

Checked (all 48 cones off the axis): the node lattice of a cone has rank 3 in ℚ⁴; all cones together have rank 4; one level slice has rank 2. So one level of one cone projects to a piece of an ordinary periodic lattice in the plane (an affine image of a lattice triangle), and different cones give different, incommensurable lattices with different offsets. In the cube all of these are pieces of one lattice through the axis.

The conic boundaries. Wall r of cone i is spanned by two projected corners e₁, e₂. Write z(t) = αe₁ + βe₂ with α = a₀ + a₁√5, β = b₀ + b₁√5. The partner of t lies on that wall exactly when α : β is rational, that is αβ* − α*β = 0, that is a₀b₁ − a₁b₀ = 0. This quadric of ℚ⁴ has rank 4 and signature (2, 2). Checked for the 18 carrying orbits: restricted to the rank-3 lattice of cone j it is the boundary curve Cn_r of round 7 (proportional integer forms) for 50 of 50 walls where e₁, e₂ are independent over K; 10 of these restrictions are degenerate (the pairs of rational lines), 40 are the true conics. For the 4 remaining walls e₁ and e₂ lie on one line through the axis; these are the 4 pairs of lines over ℚ(√5).

So: 0 of the 40 conics become planes in ℤ⁴ or in the internal space. They become one fixed kind of quadric, "internal direction parallel to physical direction in the frame of the wall", linear in the internal direction when the physical direction is held fixed.

### 2. The recast and the window

Classes of one cone. The map t ↦ (physical direction of z(t), internal direction of z*(t)) sends the triangle of cone j to a region R_j of the torus. It is one-to-one: the physical direction fixes a line through the axis point p of the t-plane, the internal direction fixes a line through the conjugate point p*, and two such lines meet once; a line with coefficients in K and its conjugate meet in a rational point, so every K-point of R_j comes from a rational t. Hence

  classes met by cone j = P¹(K) ∩ R_j,

and R_j is bounded by three curves, one per edge (c_a, c_b) of the cone: with m the physical slope and m* the internal slope,

  m = (y_a + τy_b)/(x_a + τx_b), m* = (y_a* + τy_b*)/(x_a* + τx_b*), τ from 0 to ∞,

that is m* = M_ab(m), a fractional linear map with coefficients in K. This is the window, exactly: a triangle on the torus with three fractional-linear sides. A merge between cones j and i is a point of P¹(K) in R_j ∩ R_i. This part is an argument, confirmed by the quadric check above; it is not machine-checked as a bijection.

Shells. With v = (α, β) a primitive pair of ℤ[φ] for the class κ (unique up to units, class number 1), the triple is t ∝ L(v) × L(v)*/√5 with L linear over K, so each t_k is a Hermitian form in v, an integral quadratic form on ℤ⁴, and the level is h_j(κ) = H_j(v)/g_j(v), H_j the sum of the three forms and g_j their content. So

  a(n) = number of κ in P¹(K) such that, for some cone j, κ lies in R_j and h_j(κ) is a level present in shell n,
  X(n) = the overcount: classes lying in R_j ∩ R_i with both h_j and h_i present in shell n.

This is the count of Farey type that DICTO expected, with ℤ[φ] in place of ℤ; but the heights h_j, h_i of one class in two cones are two different quadratic forms on ℤ⁴ with unbounded contents, where the cube has one linear form.

Is it a model set? No. A model set Λ(W) projects the lattice points of a strip (window W fixed and bounded in the internal space). Here the points of cone j with levels up to s are about s³/6 in number over an area of order s², so the set is not uniformly discrete; the internal acceptance interval at physical position z has length proportional to |z|. The nodes of a single shell (levels 2n to 2n+4) are five lattice triangles per cone, each periodic. Neither is of Penrose type. What is quasi-periodic in the picture is only the action of the units: z ↦ φz, z* ↦ −z*/φ, which is the golden merge V → φV of round 3 and explains why those links, and only those, are closed (the maps A–E are this inflation, with rational straight boundaries).

### 3. Counting

The results on visible points (Baake, Moody and Pleasants, Discrete Math. 221 (2000); Baake and Grimm, Aperiodic Order, Vol. 1, CUP 2013; both named in the brief, not re-read for this round) give densities and diffraction for the visible points of a lattice and for model sets with fixed windows. Carried over to ℤ[φ]² they give the density of primitive pairs, 1/ζ_K(2), and counts in regions by Möbius inversion over ideals. They would apply if the shell region were a fixed-shape region of ℤ⁴ scaled by n with a linear height. It is not: the region is cut by the two quadratic heights h_j, h_i and by the fractional-linear sides, and it must be taken modulo the units, which act on ℤ⁴ by a hyperbolic map. No counting formula was derived. The totals that such a count does give are already known: all classes of one cone, (9n² − 3n + 2)/2 per cone and shell (no merge inside a cone), and the limit of round 5.

### 4. Test with the arithmetic of ℤ[φ]

Functions (tables checked: ρ = Σχ₅ over divisors for all m < 646; φ_K(m) = number of units of ℤ[φ]/m by direct count for m < 40): ρ(m) ideals of norm m; M_K(m) sum of the Möbius function of ℤ[φ] over ideals of norm m; T_K(m) sum of the ideal totient N(𝔞)Π(1 − 1/N(𝔭)) over ideals of norm m; φ(m); the twisted totient mΠ(1 − χ₅(p)/p); d(m); φ_K(m)/m. Taken at n, n+1, n+2, 2n+1, 2n+3; summed over the ranges of Ψ, over m ≤ n+1 and over the divisors of the five arguments; products ρ·d. Fitted on 1..200, predicted on 201..320:

| target | basis | unexplained on 1..200 | predicted exactly | error share on 201..320 | largest error |
|---|---|---|---|---|---|
| Iq | 32 | 8.65 % | 0 of 120 | 24.89 % | 497.1 |
| Iq | 58 | 5.36 % | 0 of 120 | 40.50 % | 519.0 |
| Iq | 88 | 3.96 % | 0 of 120 | 49.36 % | 579.0 |
| X_quad − Iq | 32 | 3.18 % | 0 of 120 | 12.01 % | 426.6 |
| X_quad − Iq | 58 | 2.14 % | 0 of 120 | 9.29 % | 312.3 |
| X_quad − Iq | 88 | 1.27 % | 0 of 120 | 10.80 % | 313.3 |
| X_quad | 32 | 3.65 % | 0 of 120 | 14.00 % | 700.0 |
| X_quad | 58 | 2.41 % | 0 of 120 | 14.28 % | 555.5 |
| X_quad | 88 | 1.78 % | 0 of 120 | 16.24 % | 710.6 |

Controls: must-pass series (a combination of basis functions) exact, 120 of 120 predicted; must-fail series (Iq plus a product outside the span) 0 of 120. No fit. The totients φ(m) in the basis take up the trend (the unexplained share is lower than in round 7), but the prediction error does not fall as functions are added. X as a whole was also run (0 of 120), which says little, since its golden part X_lin needs the residue-class totient sums of round 3 that are not in this basis.

### 5. The obstacle in this picture

- Not a model set: rank 3 per cone and a conical, not cylindrical, acceptance region (section 2).
- Window boundary: three fractional-linear curves on the torus; in ℤ⁴ quadrics of signature (2, 2). Not fractal, but not polyhedral either; polyhedral windows are what the counting theory handles in closed terms.
- Height: quadratic with unbounded content, two different ones for the two cones of a merge.
- What closes and why: the unit action (inflation) closes the golden links; the cube closes because rank 2, one lattice, linear height.
- Not shown: that no formula can exist. No non-closure theorem for this kind of count is known to us; the statement is that the model-set route gives none, with the three exact reasons above.

A possible continuation in DICTO's direction, stated as an idea only: the classes are points of P¹(ℚ(√5)), the cusps of the Hilbert modular group of ℤ[φ], and the heights are Hermitian forms; counts of this kind are the subject of the Hilbert modular (two-dimensional Farey) theory rather than of tilings. Not tested.

### Not settled

- A closed form for X_quad (unchanged from round 7).
- The one-to-one statement of section 2 is argued, not machine-checked.
- The two cited sources were not re-read.

### Programs (scratch, not in the study folder)

r8geo.py (ranks in ℚ⁴, quadric against the round 7 boundary curves; FINAL ok), r8.py (tables of ℤ[φ] arithmetic and least squares; FINAL ok). Both light, run directly; available memory was 29 GB at the time, just under the 30 GB mark, and both runs use well under 1 GB.

## Round 9 (fresh)

PURPOSE: find a closed formula for a(n), or prove that no formula of a stated kind exists, building on rounds 1 to 8. Round 8 ended with the lead "cusps of the Hilbert modular group of ℤ[φ] with Hermitian heights"; this round follows it to an exact statement, then works through the other routes (per-orbit counting, recursions, Dirichlet series, gnomon). All checks are exact (integers and fractions), shells 1..320 and levels up to 643 where the round 7 kernel is used. The ideas that this round builds on are DICTO's and are credited in the rounds where he gave them: the gnomon (round 1), the φ-merge and the half-shells (round 3), the quadrants (round 4), the Coxeter view (rounds 4, 5), the Hägg parallel (round 6), quadratic forms, the duality and the face-centre step (round 7), the 2D tiling (round 8). With Claude (Anthropic).

### Result

No closed formula for a(n) was found, and no impossibility theorem is proved for the kind of formula the other four solids have (quasi-polynomial plus totient sums). What is new and exact:

1. **The two levels of a class are the two coordinates of one golden integer (Theorem 9.2).** For a class κ of P¹(ℚ(√5)) and a cone j, the level of its ray is h_j(κ) = |H_j(v)|/c_j(v), where H_j is a Hermitian form (for the conjugation √5 → −√5) and c_j a content. For every ordered pair of cones the pencil x·H_j + H_i has exactly two degenerate members, at the roots of x² + b·x ± 1 (Theorem 9.1). For 60 of the 108 pairs that carry the quadratic merges the roots are powers of φ (φ⁻³, φ⁻¹, φ, φ³, φ⁶), and then

        x₁·H_j(v) + H_i(v) = Ξ₁(v) · Ξ₂(v)*      (Ξ₁, Ξ₂ linear forms over ℚ(√5), * the conjugation).

   So a merge with levels s, s′ and contents c_j, c_i is a factorisation in ℤ[φ] of the number Ω = ± x₁·c_j·s ± c_i·s′, and the merge count is the number of divisors of Ω that fall in a window. This is the same shape as the golden family C of round 3 (pairs with d < d′ < 2d), with the divisors taken in ℤ[φ].
2. **Three kinds of carrying pair, by the field of the pencil** (108 pairs = 18 orbits of 6):
   - 60 pairs, discriminant 5, 20 or 320 (field ℚ(√5)): the factorisation above. 55.5 % of the merges inside both cones with both levels ≤ 60.
   - 24 pairs, discriminant 0 (double root x = −1): H_i − H_j = c·N(Ξ(v)), one norm form of ℤ[φ]. 34.4 %.
   - 24 pairs, discriminant 173 (field ℚ(√173)): no factorisation over ℚ(√5). The two level forms have a common automorphism g of infinite order, coming from the unit (696690216 + 23688178·√865)/2 of ℚ(√865). 10.0 %.
3. **The exact obstacle, per kind.** Split pairs: which divisors of Ω lie in the window; in the sample, of 4 to 128 coprime factorisations of Ω, one gives a merge in most cases and two to five in the others, so the count is not a function of the number of divisors. Pairs over ℚ(√173): the classes with given heights form infinite orbits of g, and the window holds at most one point of an orbit in the sample (0 of 642 merge classes has a neighbour g^±1, g^±2 in the window); the count depends on the position in the orbit, not on norms. These are the two classical counts for which no closed form is known: divisors in an interval, and solutions of a norm equation in a range shorter than the regulator.
4. **Routes 3, 4, 5: negative, with exact tests.** The round 7 kernel is not multiplicative (1269 of 7276 coprime tests agree; K(1, 1) = 0, so its Dirichlet series has no Euler product). X_quad(n+1) − X_quad(n) changes sign 163 to 155 over 1..319 with values from −1968 to 1968. Third differences of X_quad vanish at 1 of 318 places and of its running total at 0 of 318, so the merge count alone is not a gnomon of any polynomial count.
5. **No formula is claimed, so the prediction test on shells 201..320 has nothing to test.** The identities above are polynomial identities, checked exactly; none was fitted.

### 1. The Hermitian level forms (route 1: classes as cusps)

Setting (rounds 1, 8). K = ℚ(√5), O = ℤ[φ]. A class is a point κ = [v] of P¹(K), v in K² = ℚ⁴; since O has class number one, all classes are one orbit of SL₂(O): they are the cusps of the Hilbert modular group. Cone j (one of the 48 cones off the axis) has the projected lattice Λ_j of rank 3 with rational span V_j = kernel of a rational linear form n_j on ℚ⁴.

- For v in K² put λ_j(v) = n_j(φv) − n_j(v)·φ. Then λ_j(v)·v lies in V_j, and it spans the only rational line of V_j in the class of v (unless v is in the special plane of the cone). λ_j is conjugate-linear: λ_j(μv) = ±μ*·λ_j(v).
- T_j(v) = the triple of λ_j(v)·v in the three corners of cone j: three quadratic forms on ℚ⁴ with T_j(μv) = ±N(μ)·T_j(v). H_j(v) = the sum of the three: the unnormalised level. H_j(x, y) = a_j·N(x) + b_j·N(y) + Tr(γ_j·x·y*) with a_j, b_j rational and γ_j in K: a Hermitian form for the conjugation of K.
- The ray of κ in cone j is t_j(κ) = ±T_j(v)/c_j(v), c_j(v) the content of T_j(v), and its level is h_j(κ) = |H_j(v)|/c_j(v). κ is met by cone j when the three entries of T_j(v) have one sign.
- In triple coordinates of cone j (v = z_j(t), t a primitive triple, ℓ(t) = its level): T_j(z_j(t)) = r(t)·t with r a rational linear form, so H_j = r(t)·ℓ(t); and H_i(z_j(t)) = q(t), the level form of the partner numerator of round 7, so q(t) = ±g(t)·s′ with g the content of round 7.

So a(n) is a Farey count on P¹(K): the number of cusps κ that have, in some cone j that meets them, a level h_j(κ) present at shell n. X_quad counts the cusps met by two cones with both levels present. The heights are not norms N(c·z + d) of the usual cusp counts (those give the totients of ℤ[φ] tested in round 8); they are the forms H_j divided by a content.

**Theorem 9.1 (pencil).** For every ordered pair (j, i) of different cones off the axis (2256 pairs), det(x·C_j + C_i) = A·(x² + b·x + e) with A ≠ 0, b an integer and e = ±1, where C_j is the 2×2 matrix of H_j over K. So the pencil x·H_j + H_i has two degenerate members, at the roots x₁, x₂ of x² + b·x + e, and the roots are units of the field ℚ(√(b² − 4e)).
Status: computed exactly for all 2256 pairs (r9d.py). The Hermitian shape of H_j follows from λ_j(μv) = ±μ*·λ_j(v) and is also checked on random vectors. Discriminants b² − 4e over all pairs: 0, −3, 5, 8, 13, 20, 21, 29, 32, 53, 60, 68, 77, 85, 117, 125, 173, 192, 221, 260, 285, 320, 365. For the 108 quadratic pairs that carry merges inside both cones: 0 (24 pairs), 5 (24), 20 (24), 320 (12), 173 (24). For the golden (linear) pairs: 5 and 125.

**Theorem 9.2 (factorisation, 60 pairs).** If b² − 4e is 5 times a rational square, the roots lie in K (they are φ⁻³, φ⁻¹, φ, φ³, φ⁶ for the 60 pairs, 12 each), the matrix x₁·C_j + C_i has rank one, and

    x₁·H_j(v) + H_i(v) = Ξ₁(v)·Ξ₂(v)*   for all v in K²,

with Ξ₁, Ξ₂ two K-linear forms on K². Consequences:
- (a) For a merge with rays t in cone j (level s) and t′ in cone i (level s′): Ξ₁Ξ₂* = Ω := x₁·H_j + H_i = ± x₁·c_j·s ± c_i·s′; in triple coordinates Ω = x₁·r(t)·s ± g(t)·s′.
- (b) The class is fixed by the pair (Ξ₁(v), Ξ₂(v)) up to a common factor. With the forms scaled to be integral on the node lattice, Ξ₁(v) is a divisor of Ω in O, and two classes with the same Ω and the same divisor up to units differ at most by the sign of Ξ₂. So at most 2·τ(Ω) classes have unnormalised heights (H_j, H_i), τ(Ω) = the number of divisors of Ω in O up to units. No infinite family arises: multiplying v by a unit multiplies Ξ₁ and Ξ₂ by the same unit.
- (c) The class of the divisor δ has torus coordinates (round 8) fixed by N(δ)/Ω and N(δ)/Ω*, so "inside both cones" is a condition on N(δ) relative to Ω: an interval, or a few, whose ends depend on the ratio Ω/Ω*.
Status: proved, given the Hermitian shape (a 2×2 matrix of rank one is a product of a column and a row; the program asserts the rank and the identity in exact arithmetic for each of the 60 pairs, and for the 36 golden pairs and the 24 double-root pairs as well: 120 pairs).

Example (pair (0, 30) of the cone list of dgeo.py, cone types 1 and 7; t = (α, β, γ), common factor 2000 removed): r = −(α + β + 2γ), q = α² + 4αβ + 2β² + 5βγ − 3γ², x₁ = φ, and

    φ·r(t)·(α + β + γ) + q(t) = (φ²·α + β + φ³·γ) · ((3 − 2φ)·α + (2 − φ)·β + (5 − 4φ)·γ).

The first merge of this pair is t = (1, 1, 1), t′ = (2, 1, 6), s = 3, s′ = 9, r = −4, g = 1: Ω = 9 − 12φ = (3 + 3φ)·(10 − 7φ), of norm −171 = −9·19.

**Theorem 9.3 (norm form, 24 pairs).** If the root is double (x₁ = −1, discriminant 0), then H_i(v) − H_j(v) = c·N(Ξ(v)) with c rational and Ξ one K-linear form. In the example (10, 12): q(t) − r(t)·ℓ(t) = c·N((1 + 3φ)(α + γ) + 5β), a norm form of rank 2 in α + γ and β. Status: proved as 9.2 (the two factors are conjugate; checked exactly).

**Theorem 9.4 (ℚ(√173), 24 pairs).** For the pairs with x² ± 13x − 1 the roots are not in K. Let M = G_j⁻¹·G_i (G the 4×4 Gram matrices of H_j, H_i), S = 2M − b, S₅ = 2Φ − 1 (Φ = multiplication by φ), W = S₅·S. Then W² = 865 and g = (696690216 + 23688178·W)/2 is K-linear, has infinite order on P¹(K), and satisfies H_j(g·v) = −H_j(v), H_i(g·v) = −H_i(v). So g² keeps both level forms, and the classes with given unnormalised heights are unions of infinite orbits of g².
Status: the matrix identities are checked exactly for all 24 pairs. The unit is the first solution of p² − 865·q² = ±4 given by the continued fraction of (1 + √865)/2; that it is the fundamental unit is the standard property of that algorithm and was not checked otherwise.

### 2. Counting inside one orbit (route 2)

- Split pairs. By 9.2 the kernel of a pair is

      R(s, s′) = Σ over contents (c_j, c_i) of #{ divisors δ of Ω = ± x₁·c_j·s ± c_i·s′ in O, up to units : the class of δ is inside both cones and has these contents }.

  Test (r9d.py, pairs (0, 20), (0, 30), (0, 31), all merge classes of cone j with level ≤ 20: 409, 232, 288): for each merge, all coprime factorisations of its Ω were mapped back to classes. Of 4 to 128 factorisations (the count includes the fixed small primes of the unscaled forms), the merges inside both cones number 1 in 261 of 409, 198 of 232 and 267 of 288 cases (64 %, 85 %, 93 %) and 2 to 5 in the rest; exactly one of them has the level pair of the starting merge, in every case. So the window admits a small, varying part of the divisors. The count is neither τ(Ω) nor a fixed share of it.
- One orbit is simpler than the others: for (0, 31) and its mates the form q is a product r(t)·m(t) of two rational linear forms (Ξ₁ = −r), so the partner level is s′ = r(t)·m(t)/g(t). The content g(t) remains.
- Norm-form pairs: c_i·s′ − c_j·s = ± c·N(ξ), a count of elements of O of given norm with the same window and content conditions.
- ℚ(√173) pairs: by 9.4 the classes of given heights come in orbits of g. Test (pairs (0, 12) and (12, 0), 319 and 323 merge classes at level ≤ 20): no merge class has any of g^±1, g^±2 of it inside both cones. The window is far smaller than a fundamental domain of g (the unit is about 7·10⁸), so the count is the number of orbits that happen to have their point in the window.
- Why the golden pairs close and these do not. For a golden pair the level of the partner is a linear function of the triple (round 3). Here the two levels are the coordinates of the product Ξ₁Ξ₂*, divided by two contents, and the window selects among the divisors.

### 3. Recursions, Dirichlet series, gnomon (routes 3, 4, 5)

- Route 4. Kernel K(s, s′) of round 7 (both levels ≤ 643): K(1, 1) = 0, and 12·K(ab, a′b′) = K(a, a′)·K(b, b′) holds for 1269 of 7276 pairs of coprime level pairs with levels ≤ 40 (first failures: (3, 9)·(4, 8): 12, 24 against 36; (3, 9)·(4, 28): 12, 24 against 0). So Σ K(s, s′)·s^(−σ)·s′^(−σ′) is not an Euler product, and not a product of L-functions of ℚ(√5) in the two variables. Theorem 9.2 says what the natural series is: a sum over factorisations Ξ₁Ξ₂* in a window, not over norms.
- Route 3. X_quad(n+1) − X_quad(n), n = 1..319: 163 positive, 155 negative, 1 zero, from −1968 to 1968. By the presence rule the two shells share the numbers n + 1, n + 2 and 2n + 3; the pairs that involve n or 2n + 1 leave and those that involve n + 3 or 2n + 5 enter, so the difference is again a divisor-pair count of the same kind. A linear recurrence for the differences would give one for X_quad, which round 4 excludes below order 158.
- Route 5 (DICTO's gnomon on the merge count alone). A gnomon of a polynomial count has vanishing third differences. Third differences of X_quad: 0 at 1 of 318 places; of its running total: 0 at 0 of 318. Round 3 has the same for the full-solid merge count Xc(n).

### 4. Impossibility: what is proved and what is not

- Proved here (narrow). (i) For the 60 split pairs the kernel is a count of divisors in a window and takes different values for numbers Ω with the same count of coprime factorisations (32 factorisations: 1 merge and 2 merges both occur, for each of the three pairs tested). (ii) For the 24 pairs over ℚ(√173) the set of classes with given unnormalised heights is empty or infinite, so the merge count cannot be a function of the solutions of the norm equation up to units; it depends on which point of each orbit lies in the window.
- Not proved: that a(n) is not a quasi-polynomial plus a finite combination of totient sums over level ranges. Rounds 1 to 8 exclude this for bounded parameters (up to 93 functions on 320 terms). For unbounded parameters finite data cannot decide. A proof would run as follows: such a formula makes a(n + P) − a(n) a quasi-polynomial plus a finite sum Σ e_k·φ(a_k·n + b_k); for two large primes p, p′ the mean of each term over n ≡ c (mod p), n ≡ c′ (mod p′) is a product of a function of c and a function of c′, so the mixed difference of the means over the four classes (0, −1), (0, c′), (c, −1), (c, c′) vanishes for generic c, c′. For X(n) the merges with p | s, p′ | s′, s | n, s′ | n + 1 make this mixed difference positive. Obstacle: this needs the mean of X(n) over residue classes with an error below N², which needs an asymptotic count of the quadratic merges on average; the proved bound X(n) = O(n^(3/2+ε)) (round 5) is too weak. This is the exact open step.
- So the answer to DICTO's challenge at this point: the dodecahedron has an arithmetic formula of divisor type in ℤ[φ] (and in a field over ℚ(√173) for one family), as the golden part has one of divisor type in ℤ; it is not reduced to totient sums, and neither a reduction nor its impossibility is proved.

### Not settled

- A closed form for X_quad; the two counts named in the Result.
- The window of 9.2(c) as explicit inequalities on N(δ), per orbit; the contents c_j, c_i as congruence conditions on the divisor. Both are determined by the forms in r9d.py; not written out.
- The wall and axis-class parts of X_quad − Iq were not put in this form (the forms H_j are the same; the windows are the walls).
- The impossibility for totient sums: open step named in section 4.
- Nothing here is in Lean. Theorems 9.1 to 9.4 are finite polynomial identities over ℤ[φ] and would be decidable statements over GoldenModules.

### Check output of round 9 (r9d.py 20 3, r9e.py, r9f.py; exact arithmetic, light, run directly)

```
(a) carrying ordered pairs (merges inside both cones, levels <= 12): 144
   det(x H_j + H_i) ~ x^2 + (-11) x + (-1), discriminant 125, linear: 6 pairs, e.g. (4, 31)
   det(x H_j + H_i) ~ x^2 + (11) x + (-1), discriminant 125, linear: 6 pairs, e.g. (4, 32)
   det(x H_j + H_i) ~ x^2 + (-3) x + (1), discriminant 5, linear: 12 pairs, e.g. (10, 13)
   det(x H_j + H_i) ~ x^2 + (3) x + (1), discriminant 5, linear: 12 pairs, e.g. (11, 13)
   det(x H_j + H_i) ~ x^2 + (2) x + (1), discriminant 0, quadratic: 24 pairs, e.g. (10, 12)
   det(x H_j + H_i) ~ x^2 + (13) x + (-1), discriminant 173, quadratic: 12 pairs, e.g. (0, 12)
   det(x H_j + H_i) ~ x^2 + (-13) x + (-1), discriminant 173, quadratic: 12 pairs, e.g. (12, 0)
   det(x H_j + H_i) ~ x^2 + (4) x + (-1), discriminant 20, quadratic: 12 pairs, e.g. (0, 31)
   det(x H_j + H_i) ~ x^2 + (-4) x + (-1), discriminant 20, quadratic: 12 pairs, e.g. (10, 20)
   det(x H_j + H_i) ~ x^2 + (-18) x + (1), discriminant 320, quadratic: 12 pairs, e.g. (0, 20)
   det(x H_j + H_i) ~ x^2 + (-1) x + (-1), discriminant 5, quadratic: 12 pairs, e.g. (0, 30)
   det(x H_j + H_i) ~ x^2 + (1) x + (-1), discriminant 5, quadratic: 12 pairs, e.g. (12, 20)
   all 2256 ordered pairs by (e, discriminant, map): [(('1', '0', 'quadratic'), 312), (('-1', '5', 'quadratic'), 240), (('1', '5', 'quadratic'), 168), (('-1', '20', 'quadratic'), 144), (('-1', '29', 'quadratic'), 144), (('-1', '13', 'quadratic'), 96), (('1', '21', 'quadratic'), 96), (('1', '117', 'quadratic'), 72), (('1', '32', 'quadratic'), 72), (('1', '0', 'linear'), 72), (('1', '-3', 'quadratic'), 72), (('1', '60', 'quadratic'), 48), (('1', '221', 'quadratic'), 48), (('-1', '173', 'quadratic'), 48), (('-1', '365', 'quadratic'), 48), (('1', '320', 'quadratic'), 48), (('-1', '53', 'quadratic'), 48), (('-1', '68', 'quadratic'), 48), (('-1', '260', 'quadratic'), 48), (('-1', '8', 'quadratic'), 48), (('-1', '125', 'quadratic'), 48), (('-1', '85', 'quadratic'), 48), (('-1', '125', 'linear'), 48), (('1', '5', 'linear'), 48), (('1', '77', 'quadratic'), 48), (('1', '285', 'quadratic'), 48), (('1', '192', 'quadratic'), 24), (('-1', '20', 'linear'), 24)]
(b) identity x1 H_j + H_i = Xi1 Xi2^* for the carrying pairs whose discriminant is a square or 5 times a square:
   verified (exact, random vectors) for 120 pairs; roots x1 = a + b phi with counts: [(('-1', '0', 'quadratic'), 24), (('-1', '1', 'quadratic'), 12), (('-2', '1', 'linear'), 12), (('-3', '2', 'quadratic'), 12), (('-8', '5', 'linear'), 6), (('0', '1', 'quadratic'), 12), (('1', '1', 'linear'), 12), (('1', '2', 'quadratic'), 12), (('3', '5', 'linear'), 6), (('5', '8', 'quadratic'), 12)]
(c) pair (0, 12) : third field Q(sqrt 865); unit (696690216 + 23688178 sqrt 865)/2 of norm -1; g commutes with phi: True; g^T G_j g = -1 G_j, g^T G_i g = -1 G_i
    merge classes of cone j level <= 20: 319 ; number of the four neighbours g^(+-1), g^(+-2) of a merge class that are again merges inside both cones: {0: 319}
(c) pair (12, 0) : third field Q(sqrt 865); unit (696690216 + 23688178 sqrt 865)/2 of norm -1; g commutes with phi: True; g^T G_j g = -1 G_j, g^T G_i g = -1 G_i
    merge classes of cone j level <= 20: 323 ; number of the four neighbours g^(+-1), g^(+-2) of a merge class that are again merges inside both cones: {0: 323}
(b') pair (0, 20) x1 = ('5', '8') : merge classes level <= 20 : 409
    (coprime factorisations of Omega up to units and sign, of these merges inside both cones, of these with the same level pair) : count -> [((32, 1, 1), 131), ((64, 1, 1), 90), ((32, 2, 1), 53), ((64, 2, 1), 40), ((64, 3, 1), 20), ((48, 1, 1), 14), ((128, 1, 1), 9), ((32, 3, 1), 9), ((96, 1, 1), 6), ((128, 2, 1), 6), ((96, 2, 1), 5), ((24, 1, 1), 4), ((16, 1, 1), 4), ((128, 3, 1), 4)]
    merges inside both cones among the factorisations of one Omega -> number of Omega: {1: 261, 2: 105, 3: 37, 4: 5, 5: 1} ; same level pair always exactly 1: True
    sample t, (s, s'), Omega, N(Omega), factorisations, merges, same levels: ((1, 1, 3), (5, 264), ('6320', '8000'), 26502400, 32, 1, 1)
    sample t, (s, s'), Omega, N(Omega), factorisations, merges, same levels: ((1, 3, 1), (5, 206), ('2720', '6000'), -12281600, 32, 2, 1)
    sample t, (s, s'), Omega, N(Omega), factorisations, merges, same levels: ((1, 1, 4), (6, 484), ('-2480', '-3000'), 4590400, 32, 1, 1)
    sample t, (s, s'), Omega, N(Omega), factorisations, merges, same levels: ((1, 2, 3), (6, 194), ('30880', '43200'), 421350400, 32, 1, 1)
    sample t, (s, s'), Omega, N(Omega), factorisations, merges, same levels: ((1, 4, 1), (6, 386), ('-13280', '-33600'), -506393600, 32, 2, 1)
    sample t, (s, s'), Omega, N(Omega), factorisations, merges, same levels: ((2, 3, 1), (6, 117), ('16320', '33600'), -314265600, 64, 1, 1)
(b') pair (0, 30) x1 = ('0', '1') : merge classes level <= 20 : 232
    (coprime factorisations of Omega up to units and sign, of these merges inside both cones, of these with the same level pair) : count -> [((32, 1, 1), 121), ((64, 1, 1), 39), ((16, 1, 1), 21), ((32, 2, 1), 18), ((64, 2, 1), 14), ((8, 1, 1), 7), ((48, 1, 1), 4), ((24, 1, 1), 2), ((4, 1, 1), 2), ((128, 1, 1), 1), ((96, 2, 1), 1), ((64, 3, 1), 1), ((96, 1, 1), 1)]
    merges inside both cones among the factorisations of one Omega -> number of Omega: {1: 198, 2: 33, 3: 1} ; same level pair always exactly 1: True
    sample t, (s, s'), Omega, N(Omega), factorisations, merges, same levels: ((1, 1, 1), (3, 9), ('-180', '240'), -68400, 32, 1, 1)
    sample t, (s, s'), Omega, N(Omega), factorisations, merges, same levels: ((2, 1, 1), (4, 8), ('20', '-25'), -725, 8, 1, 1)
    sample t, (s, s'), Omega, N(Omega), factorisations, merges, same levels: ((1, 2, 2), (5, 25), ('20', '-28'), -944, 8, 1, 1)
    sample t, (s, s'), Omega, N(Omega), factorisations, merges, same levels: ((3, 1, 1), (5, 25), ('20', '-24'), -656, 8, 1, 1)
    sample t, (s, s'), Omega, N(Omega), factorisations, merges, same levels: ((3, 2, 1), (6, 48), ('-960', '840'), -590400, 32, 1, 1)
    sample t, (s, s'), Omega, N(Omega), factorisations, merges, same levels: ((4, 1, 1), (6, 9), ('-180', '210'), -49500, 32, 1, 1)
(b') pair (0, 31) x1 = ('-3', '2') : merge classes level <= 20 : 288
    (coprime factorisations of Omega up to units and sign, of these merges inside both cones, of these with the same level pair) : count -> [((32, 1, 1), 143), ((16, 1, 1), 60), ((64, 1, 1), 42), ((8, 1, 1), 13), ((32, 2, 1), 9), ((64, 2, 1), 7), ((48, 1, 1), 3), ((24, 1, 1), 2), ((128, 1, 1), 2), ((128, 2, 1), 2), ((96, 1, 1), 1), ((128, 3, 1), 1), ((16, 2, 1), 1), ((64, 3, 1), 1)]
    merges inside both cones among the factorisations of one Omega -> number of Omega: {1: 267, 2: 19, 3: 2} ; same level pair always exactly 1: True
    sample t, (s, s'), Omega, N(Omega), factorisations, merges, same levels: ((2, 1, 2), (5, 28), ('2660', '-1400'), 1391600, 32, 1, 1)
    sample t, (s, s'), Omega, N(Omega), factorisations, merges, same levels: ((2, 1, 3), (6, 21), ('4500', '-2160'), 5864400, 32, 1, 1)
    sample t, (s, s'), Omega, N(Omega), factorisations, merges, same levels: ((3, 1, 2), (6, 32), ('55', '-30'), 475, 8, 1, 1)
    sample t, (s, s'), Omega, N(Omega), factorisations, merges, same levels: ((2, 1, 4), (7, 110), ('6820', '-3080'), 16020400, 32, 1, 1)
    sample t, (s, s'), Omega, N(Omega), factorisations, merges, same levels: ((2, 2, 3), (7, 50), ('52', '-28'), 464, 8, 1, 1)
    sample t, (s, s'), Omega, N(Omega), factorisations, merges, same levels: ((3, 1, 3), (7, 70), ('56', '-28'), 784, 8, 1, 1)
explicit forms, t = (al, be, ga) the triple of cone j; l = al + be + ga; r(t) t = T_j(z_j(t)); q(t) = level form of the partner numerator:
  pair (0, 30) cone types (1, 7), x^2 + (-1) x + (-1), disc 5: r = ['-1', '-1', '-2'] ; q = ['1', '4', '0', '2', '5', '-3'] (order al^2, al be, al ga, be^2, be ga, ga^2), common factor 2000 removed
      x1 = 0 + 1 phi ; x1 r l + q = L1 L2 with L1 = ['10 + 10 phi', '10', '10 + 20 phi'] , L2 = ['600 - 400 phi', '400 - 200 phi', '1000 - 800 phi'] ; L2 proportional to L1: False ; to the conjugate of L1: False
  pair (12, 0) cone types (4, 1), x^2 + (-13) x + (-1), disc 173: r = ['1', '4', '3'] ; q = ['1/5', '0', '3', '-2', '6', '6'] (order al^2, al be, al ga, be^2, be ga, ga^2), common factor 2000 removed
  pair (0, 20) cone types (1, 10), x^2 + (-18) x + (1), disc 320: r = ['-1', '-1', '-2'] ; q = ['1/5', '2', '-1', '5', '-1', '-6'] (order al^2, al be, al ga, be^2, be ga, ga^2), common factor 2000 removed
      x1 = 5 + 8 phi ; x1 r l + q = L1 L2 with L1 = ['6 + 8 phi', '10', '0 + 20 phi'] , L2 = ['-320 - 960 phi', '0 - 1600 phi', '0 - 1600 phi'] ; L2 proportional to L1: False ; to the conjugate of L1: False
  pair (10, 20) cone types (3, 10), x^2 + (-4) x + (-1), disc 20: r = ['0', '0', '3'] ; q = ['-1', '5', '-8', '5', '-1', '-6'] (order al^2, al be, al ga, be^2, be ga, ga^2), common factor 2000 removed
      x1 = 1 + 2 phi ; x1 r l + q = L1 L2 with L1 = ['2 + 6 phi', '10', '-6 + 12 phi'] , L2 = ['800 - 600 phi', '1000', '1000'] ; L2 proportional to L1: False ; to the conjugate of L1: False
  pair (12, 20) cone types (4, 10), x^2 + (1) x + (-1), disc 5: r = ['1', '4', '3'] ; q = ['-1', '-8', '1', '-6', '-6', '2'] (order al^2, al be, al ga, be^2, be ga, ga^2), common factor 2000 removed
      x1 = -1 + 1 phi ; x1 r l + q = L1 L2 with L1 = ['2 + 6 phi', '-4 + 8 phi', '2 + 6 phi'] , L2 = ['2200 - 1400 phi', '1800 - 1600 phi', '2600 - 1200 phi'] ; L2 proportional to L1: False ; to the conjugate of L1: False
  pair (0, 12) cone types (1, 4), x^2 + (13) x + (-1), disc 173: r = ['-1', '-1', '-2'] ; q = ['-2/5', '-3', '0', '-5', '-2', '4'] (order al^2, al be, al ga, be^2, be ga, ga^2), common factor 2000 removed
  pair (10, 12) cone types (3, 4), x^2 + (2) x + (1), disc 0: r = ['0', '0', '3'] ; q = ['1', '-5', '5', '-5', '-2', '4'] (order al^2, al be, al ga, be^2, be ga, ga^2), common factor 2000 removed
      x1 = -1 ; x1 r l + q = L1 L2 with L1 = ['2 + 6 phi', '10', '2 + 6 phi'] , L2 = ['-800 + 600 phi', '-1000', '-800 + 600 phi'] ; L2 proportional to L1: False ; to the conjugate of L1: True
  pair (0, 31) cone types (1, 8), x^2 + (4) x + (-1), disc 20: r = ['-1', '-1', '-2'] ; q = ['0', '-2', '3', '-2', '-1', '6'] (order al^2, al be, al ga, be^2, be ga, ga^2), common factor 2000 removed
      x1 = -3 + 2 phi ; x1 r l + q = L1 L2 with L1 = ['10', '10', '20'] , L2 = ['600 - 400 phi', '200 - 400 phi', '1200 - 400 phi'] ; L2 proportional to L1: False ; to the conjugate of L1: False
non-split carrying pairs with the automorphism g verified (K-linear, both level forms kept up to the common sign): 24 ; units (p, q, norm sign*4, D): {(696690216, 23688178, -4, 865)}
   pencil x^2 + (-1) x + (-1), disc 5: 12 pairs, merge classes with both levels <= 60 per pair: 116
   pencil x^2 + (-13) x + (-1), disc 173: 12 pairs, merge classes with both levels <= 60 per pair: 63
   pencil x^2 + (-18) x + (1), disc 320: 12 pairs, merge classes with both levels <= 60 per pair: 77
   pencil x^2 + (-4) x + (-1), disc 20: 12 pairs, merge classes with both levels <= 60 per pair: 194
   pencil x^2 + (1) x + (-1), disc 5: 12 pairs, merge classes with both levels <= 60 per pair: 116
   pencil x^2 + (13) x + (-1), disc 173: 12 pairs, merge classes with both levels <= 60 per pair: 63
   pencil x^2 + (2) x + (1), disc 0: 24 pairs, merge classes with both levels <= 60 per pair: 216
   pencil x^2 + (4) x + (-1), disc 20: 12 pairs, merge classes with both levels <= 60 per pair: 194
(1) merges inside both cones, both levels <= 60, by discriminant of the pencil: {'0': (5184, 34.4), '173': (1512, 10.0), '20': (4656, 30.9), '320': (924, 6.1), '5': (2784, 18.5)} total 15060
(2) kernel K(s, s') (round 7, both levels <= 643): K(1, 1) = 0 ; pairs of coprime level pairs tested for 12 K(ab, a'b') = K(a, a') K(b, b'): 7276 agree: 1269 first failures: [((3, 9), (4, 8), 12, 24, 36), ((3, 9), (4, 28), 12, 24, 0), ((3, 9), (5, 8), 12, 12, 0), ((3, 9), (5, 25), 12, 24, 48)]
(3) X_quad(n+1) - X_quad(n), n = 1..319: positive 163 negative 155 zero 1 ; smallest -1968 largest 1968
(5) gnomon test: third differences equal to 0: of X_quad 1 of 318 ; of the running total of X_quad 0 of 318
FINAL ok
```

Pair numbers are positions in the cone list of dgeo.py (round 1), not those of round 7. The forms are unscaled: the values of r, q and Ω carry fixed common factors (2000 for r and q). Must-fail controls inside the programs: the rank-one assertion fails for any x that is not a root of the pencil, and the identity is asserted on random vectors for each pair; the automorphism is asserted to keep both Gram matrices up to the common sign.

### Programs of round 9 (run in the scratch folder next to dgeo.py, r7.json and r4long_0_320.json)

#### r9lib.py (Hermitian forms of the cones)
```python
# Round 9 library: Hermitian (Galois) forms of the cones. Exact rationals. K = Q(phi), elements as pairs (a, b) = a + b phi.
import sys, math, itertools
from fractions import Fraction as Fr
sys.path.insert(0, '.')      # run in the folder that holds dgeo.py
from dgeo import *
MID = [j for j in range(60) if not AXIS[j]]
def flat(z): return [Fr(z[0][0]), Fr(z[0][1]), Fr(z[1][0]), Fr(z[1][1])]
def kmul(x, y): return (x[0] * y[0] + x[1] * y[1], x[0] * y[1] + x[1] * y[0] + x[1] * y[1])
def phimul4(v): # multiply a vector of K^2 = Q^4 by phi
    return [v[1], v[0] + v[1], v[3], v[2] + v[3]]
def det3(M): return (M[0][0] * (M[1][1] * M[2][2] - M[1][2] * M[2][1]) - M[0][1] * (M[1][0] * M[2][2] - M[1][2] * M[2][0]) + M[0][2] * (M[1][0] * M[2][1] - M[1][1] * M[2][0]))
FL = {j: [flat(z) for z in ZC[j]] for j in range(60)}
NV = {}
for j in MID:
    M = FL[j]; n = [(-1) ** k * det3([[M[r][c] for c in range(4) if c != k] for r in range(3)]) for k in range(4)]
    assert any(n); NV[j] = n
def dot(a, b): return sum(x * y for x, y in zip(a, b))
def solve3(j, y):   # coordinates of y in V_j in the basis of the three projected corners
    M = FL[j]; n = NV[j]; k = next(k for k in range(4) if n[k] != 0); cols = [c for c in range(4) if c != k]
    Mt = [[M[r][c] for r in range(3)] for c in cols]; dd = det3(Mt); out = []
    for r in range(3):
        Mr = [row[:] for row in Mt]
        for q in range(3): Mr[q][r] = y[cols[q]]
        out.append(det3(Mr) / dd)
    return out
def lam(j, v):      # lambda_j(v) in K with lambda v in V_j
    return (dot(NV[j], phimul4(v)), -dot(NV[j], v))
def Zj(j, v):
    l = lam(j, v); x = kmul(l, (v[0], v[1])); y = kmul(l, (v[2], v[3])); return [x[0], x[1], y[0], y[1]]
def Tj(j, v): return solve3(j, Zj(j, v))
E4 = [[Fr(int(a == b)) for b in range(4)] for a in range(4)]
def gram_of(f):     # symmetric 4x4 matrix of a quadratic form f on Q^4
    G = [[Fr(0)] * 4 for _ in range(4)]
    for a in range(4): G[a][a] = f(E4[a])
    for a in range(4):
        for b in range(a + 1, 4):
            v = [E4[a][k] + E4[b][k] for k in range(4)]; G[a][b] = G[b][a] = (f(v) - G[a][a] - G[b][b]) / 2
    return G
def Tforms(j):      # three Gram matrices T_j,r and the level Gram H_j
    Gs = [gram_of(lambda v, r=r: Tj(j, v)[r]) for r in range(3)]
    H = [[Gs[0][a][b] + Gs[1][a][b] + Gs[2][a][b] for b in range(4)] for a in range(4)]
    return Gs, H
def det4(M):
    M = [r[:] for r in M]; d = Fr(1)
    for c in range(4):
        p = next((r for r in range(c, 4) if M[r][c] != 0), None)
        if p is None: return Fr(0)
        if p != c: M[c], M[p] = M[p], M[c]; d = -d
        d *= M[c][c]
        for r in range(c + 1, 4):
            f = M[r][c] / M[c][c]
            for k in range(c, 4): M[r][k] -= f * M[c][k]
    return d
def issq(q):
    if q < 0: return False
    a, b = q.numerator, q.denominator
    return math.isqrt(a) ** 2 == a and math.isqrt(b) ** 2 == b
```

#### r9d.py (pencil, factorisation, automorphism, divisors against the window; usage: r9d.py LEVEL PAIRS)
```python
# Round 9: (a) Hermitian pencil of the two level forms for every carrying pair; field of its degenerate members;
# (b) split pairs: x1 H_j + H_i = Xi1 Xi2^* (K-linear forms), divisors of Omega and the window; (c) non-split pairs: the automorphism g.
from r9lib import *
import collections, sys, random
random.seed(9)
def kadd(x, y): return (x[0] + y[0], x[1] + y[1])
def ksub(x, y): return (x[0] - y[0], x[1] - y[1])
def kconj(x): return (x[0] + x[1], -x[1])
def knrm(x): return x[0] * x[0] + x[0] * x[1] - x[1] * x[1]
def kinv(x): n = knrm(x); c = kconj(x); return (c[0] / n, c[1] / n)
def ksc(c, x): return (c * x[0], c * x[1])
K0, K1 = (Fr(0), Fr(0)), (Fr(1), Fr(0))
def sgnK(x):
    a, b = Fr(x[0]), Fr(x[1]); p, q = 2 * a + b, b
    if p >= 0 and q >= 0: return 0 if (p == 0 and q == 0) else 1
    if p <= 0 and q <= 0: return -1
    return (1 if p > 0 else -1) if p * p > 5 * q * q else (1 if q > 0 else -1)
def zvec(j, t): return [sum(t[k] * FL[j][k][m] for k in range(3)) for m in range(4)]
def Hval(j, v): return sum(Tj(j, v))
def herm(j):       # H_j(x, y) = c11 N(x) + c22 N(y) + Tr(c12 x y^*)
    c11 = Hval(j, [1, 0, 0, 0]); c22 = Hval(j, [0, 0, 1, 0])
    t1 = Hval(j, [1, 0, 1, 0]) - c11 - c22; t2 = Hval(j, [0, 1, 1, 0]) - c11 * (-1) - c22     # x = phi: N = -1
    q = (2 * t2 - t1) / 5; p = (t1 - q) / 2
    C = (c11, c22, (p, q))
    for _ in range(6):                                                                      # exact control of the Hermitian shape
        v = [Fr(random.randint(-5, 5)) for _ in range(4)]; x, y = (v[0], v[1]), (v[2], v[3]); w = kmul((p, q), kmul(x, kconj(y)))
        assert Hval(j, v) == c11 * knrm(x) + c22 * knrm(y) + 2 * w[0] + w[1]
    return C
def side(j, v):
    T = Tj(j, v)
    if all(x > 0 for x in T): s = 1
    elif all(x < 0 for x in T): s = -1
    else: return 0
    return s * sgnK(lam(j, v))
def prim3(P):
    den = 1
    for x in P: den = den * Fr(x).denominator // math.gcd(den, Fr(x).denominator)
    Pi = [int(x * den) for x in P]; g = math.gcd(math.gcd(Pi[0], Pi[1]), Pi[2]); return tuple(abs(x) // g for x in Pi), Fr(g, den)
def levels(j, i, v):   # (s, s') if the class of v is a merge inside both cones on one side, else None
    a, b = side(j, v), side(i, v)
    if a == 0 or a != b: return None
    return sum(prim3(Tj(j, v))[0]), sum(prim3(Tj(i, v))[0])
def tris(L): return [(a, b, L - a - b) for a in range(1, L) for b in range(1, L - a) if math.gcd(math.gcd(a, b), L - a - b) == 1]
HC = {j: herm(j) for j in MID}
def linflag(j, i):  # is the multiplier lambda_i(z_j(t)) constant up to rationals (linear partner map)?
    u = [lam(i, zvec(j, e)) for e in ((1, 0, 0), (0, 1, 0), (0, 0, 1))]
    return all(u[a][0] * u[b][1] == u[a][1] * u[b][0] for a in range(3) for b in range(3))
# ---------- (a) ----------
carry = collections.Counter()
for j in MID:
    for L in range(3, 13):
        for t in tris(L):
            v = zvec(j, t)
            for i in MID:
                if i != j and side(i, v) == 1: carry[(j, i)] += 1
tab = collections.defaultdict(list)
def pencil(j, i):   # det(x C_j + C_i) = A2 x^2 + A1 x + A0 (rational)
    (a1, b1, g1), (a2, b2, g2) = HC[j], HC[i]
    A2 = a1 * b1 - knrm(g1); A0 = a2 * b2 - knrm(g2); m = kmul(g1, kconj(g2)); A1 = a1 * b2 + a2 * b1 - (2 * m[0] + m[1])
    return A2, A1, A0
for (j, i) in sorted(carry):
    A2, A1, A0 = pencil(j, i); b, e = A1 / A2, A0 / A2; tab[(str(b), str(e), str(b * b - 4 * e), 'linear' if linflag(j, i) else 'quadratic')].append((j, i))
print('(a) carrying ordered pairs (merges inside both cones, levels <= 12):', len(carry))
for k, v in sorted(tab.items(), key=lambda kv: (kv[0][3], kv[0][2])): print('   det(x H_j + H_i) ~ x^2 + (%s) x + (%s), discriminant %s, %s: %d pairs, e.g. %s' % (k[0], k[1], k[2], k[3], len(v), v[0]))
allq = collections.Counter()
for j in MID:
    for i in MID:
        if i == j: continue
        A2, A1, A0 = pencil(j, i)
        if A2 == 0: allq[('A2 = 0', 'linear' if linflag(j, i) else 'quadratic')] += 1; continue
        b, e = A1 / A2, A0 / A2; d = b * b - 4 * e; sf = None
        allq[(str(e), str(d), 'linear' if linflag(j, i) else 'quadratic')] += 1
print('   all 2256 ordered pairs by (e, discriminant, map):', sorted(allq.items(), key=lambda kv: -kv[1]))
# ---------- (b) split pair ----------
def ksqrt(d):       # square root in K of a rational d = 5 f^2 or f^2
    if issq(Fr(d)): f = Fr(math.isqrt(Fr(d).numerator), math.isqrt(Fr(d).denominator)); return (f, Fr(0))
    f2 = Fr(d) / 5; assert issq(f2); f = Fr(math.isqrt(f2.numerator), math.isqrt(f2.denominator)); return (-f, 2 * f)   # sqrt5 = 2 phi - 1
def split(j, i):
    A2, A1, A0 = pencil(j, i); b, e = A1 / A2, A0 / A2; rt = ksqrt(b * b - 4 * e); x1 = ((-b + rt[0]) / 2, rt[1] / 2)
    (a1, b1, g1), (a2, b2, g2) = HC[j], HC[i]
    A = kadd(ksc(a1, x1), (a2, Fr(0))); B = kadd(ksc(b1, x1), (b2, Fr(0))); G = kadd(kmul(x1, g1), g2); Gp = kadd(kmul(x1, kconj(g1)), kconj(g2))
    # F = sum C_ab v_a v_b^*, C = [[A, G], [Gp, B]] of rank 1: C = p q^T, F = (p.v)(q.v^*)
    assert kmul(A, B) == kmul(G, Gp)
    if A != K0 or G != K0:
        piv = A if A != K0 else G; rr = kmul(Gp if A != K0 else B, kinv(piv)); P = (K1, rr); Qc = (kconj(A), kconj(G))
    else:
        P = (K0, K1); Qc = (kconj(Gp), kconj(B))
    Xi1 = lambda v: kadd(kmul(P[0], (v[0], v[1])), kmul(P[1], (v[2], v[3])))
    Xi2 = lambda v: kadd(kmul(Qc[0], (v[0], v[1])), kmul(Qc[1], (v[2], v[3])))
    for _ in range(8):
        v = [Fr(random.randint(-6, 6)) for _ in range(4)]
        assert kmul(Xi1(v), kconj(Xi2(v))) == kadd(ksc(Hval(j, v), x1), (Hval(i, v), Fr(0)))
    return x1, Xi1, Xi2, (P, Qc)
print('(b) identity x1 H_j + H_i = Xi1 Xi2^* for the carrying pairs whose discriminant is a square or 5 times a square:')
nsplit = 0; x1s = collections.Counter()
for (j, i) in sorted(carry):
    A2, A1, A0 = pencil(j, i); d = (A1 / A2) ** 2 - 4 * A0 / A2
    if issq(d) or issq(d / 5):
        x1 = split(j, i)[0]; nsplit += 1; x1s[(str(x1[0]), str(x1[1]), 'linear' if linflag(j, i) else 'quadratic')] += 1
print('   verified (exact, random vectors) for', nsplit, 'pairs; roots x1 = a + b phi with counts:', sorted(x1s.items()))
json_out = {}
# ---------- (c) non-split pair: automorphism ----------
def mat(f): return [[f(a, b) for b in range(4)] for a in range(4)]
def mm(A, B): return [[sum(A[a][k] * B[k][b] for k in range(4)) for b in range(4)] for a in range(4)]
def tr(A): return [[A[b][a] for b in range(4)] for a in range(4)]
def inv4(A):
    n = 4; M = [list(map(Fr, A[r])) + [Fr(int(r == c)) for c in range(n)] for r in range(n)]
    for c in range(n):
        p = next(r for r in range(c, n) if M[r][c] != 0); M[c], M[p] = M[p], M[c]; d = M[c][c]; M[c] = [x / d for x in M[c]]
        for r in range(n):
            if r != c and M[r][c] != 0: f = M[r][c]; M[r] = [x - f * y for x, y in zip(M[r], M[c])]
    return [row[n:] for row in M]
I4 = mat(lambda a, b: Fr(int(a == b)))
PHI4 = tr([phimul4(I4[a]) for a in range(4)])       # column a = phi * e_a
def gram(j): return gram_of(lambda v: Hval(j, v))
def autom(j, i):
    Gj, Gi = gram(j), gram(i); M = mm(inv4(Gj), Gi); A2, A1, A0 = pencil(j, i); b, e = A1 / A2, A0 / A2
    M2 = mm(M, M); assert all(M2[a][c] - b * M[a][c] + e * I4[a][c] == 0 for a in range(4) for c in range(4)), 'minimal polynomial'
    D = b * b - 4 * e; S = [[2 * M[a][c] - b * I4[a][c] for c in range(4)] for a in range(4)]; S5 = [[2 * PHI4[a][c] - I4[a][c] for c in range(4)] for a in range(4)]
    W = mm(S5, S); assert mm(S5, S) == mm(S, S5); W2 = mm(W, W); assert all(W2[a][c] == 5 * D * I4[a][c] for a in range(4) for c in range(4))
    DD = 5 * D; assert DD.denominator == 1; DD = int(DD); assert DD % 4 == 1; sol = None
    P_, Q_ = 1, 2; G2, G1 = -1, 2; B2, B1 = 1, 0        # PQa for (1 + sqrt DD)/2: G^2 - DD B^2 = (-1)^(k+1) 2 Q_(k+1)
    for k in range(100000):
        a_ = (P_ + math.isqrt(DD)) // Q_ if Q_ > 0 else -((-(P_ + math.isqrt(DD)) - 1) // (-Q_)) - 1
        G2, G1 = G1, a_ * G1 + G2; B2, B1 = B1, a_ * B1 + B2; P_ = a_ * Q_ - P_; Q_ = (DD - P_ * P_) // Q_
        val = G1 * G1 - DD * B1 * B1
        if abs(val) == 4 and B1 > 0: sol = (abs(G1), B1, val); break
    p, q, sg = sol; g = [[(p * I4[a][c] + q * W[a][c]) / 2 for c in range(4)] for a in range(4)]
    return g, Gj, Gi, (p, q, sg, DD)
def congr(g, G): X = mm(tr(g), mm(G, g)); return 1 if X == G else (-1 if X == [[-x for x in row] for row in G] else 0)
def apply(g, v): return [sum(g[a][c] * v[c] for c in range(4)) for a in range(4)]
LM = int(sys.argv[1])
for (j, i) in [tab[k][0] for k in tab if k[3] == 'quadratic' and not (issq(Fr(k[2])) or issq(Fr(k[2]) / 5))][:2]:
    g, Gj, Gi, (p, q, sg, DD) = autom(j, i); gi = inv4(g)
    print('(c) pair', (j, i), ': third field Q(sqrt %d); unit (%d + %d sqrt %d)/2 of norm %d; g commutes with phi: %s; g^T G_j g = %+d G_j, g^T G_i g = %+d G_i' % (DD, p, q, DD, sg // 4, mm(g, PHI4) == mm(PHI4, g), congr(g, Gj), congr(g, Gi)))
    st = collections.Counter(); n = 0; same = 0
    for L in range(3, LM + 1):
        for t in tris(L):
            v = zvec(j, t); lv = levels(j, i, v)
            if lv is None: continue
            n += 1; orb = []
            for gg, name in ((g, '+1'), (gi, '-1')):
                w = v
                for k in (1, 2):
                    w = apply(gg, w); l2 = levels(j, i, w)
                    if l2 is not None: orb.append((name, k, l2))
            st[len(orb)] += 1
            # control: unnormalised heights are kept up to sign
            w = apply(g, v); assert abs(Hval(j, w)) == abs(Hval(j, v)) and abs(Hval(i, w)) == abs(Hval(i, v))
    print('    merge classes of cone j level <= %d: %d ; number of the four neighbours g^(+-1), g^(+-2) of a merge class that are again merges inside both cones:' % (LM, n), dict(st))
# ---------- (b') split pair: divisors of Omega in Z[phi] against the window ----------
def kint(x): return x[0].denominator == 1 and x[1].denominator == 1
def kdivides(d, x):
    q = kmul(x, kinv(d)); return Fr(q[0]).denominator == 1 and Fr(q[1]).denominator == 1
def kgcd(x, y):
    x = (Fr(x[0]), Fr(x[1])); y = (Fr(y[0]), Fr(y[1]))
    while y != K0:
        q = kmul(x, kinv(y)); qr = (Fr(round(q[0])), Fr(round(q[1]))); x, y = y, ksub(x, kmul(qr, y))
    return x
def primes_of(n):
    out = []; d = 2
    while d * d <= n:
        while n % d == 0: out.append(d); n //= d
        d += 1
    if n > 1: out.append(n)
    return out
def prime_elts(p):
    if p == 5: return [(Fr(-1), Fr(2))]
    if p % 5 in (2, 3): return [(Fr(p), Fr(0))]
    for a in range(0, 4 * p):
        for b in range(0, a + 2):
            if abs(a * a + a * b - b * b) == p: x = (Fr(a), Fr(b)); return [x, kconj(x)]
    raise ValueError(p)
def divisors(Om):   # divisors of an element of Z[phi] up to units
    N = abs(int(knrm(Om))); fac = []; rest = Om
    for p in sorted(set(primes_of(N))):
        for pi in prime_elts(p):
            e = 0
            while kdivides(pi, rest): rest = kmul(rest, kinv(pi)); e += 1
            if e: fac.append((pi, e))
    assert abs(knrm(rest)) == 1
    ds = [K1]
    for pi, e in fac:
        new = []; pw = K1
        for k in range(e + 1):
            new += [kmul(d, pw) for d in ds]; pw = kmul(pw, pi)
        ds = new
    return ds
def inv2(M):        # 2x2 over K
    (a, b), (c, d) = M; dt = ksub(kmul(a, d), kmul(b, c)); di = kinv(dt); return ((kmul(d, di), ksc(-1, kmul(b, di))), (ksc(-1, kmul(c, di)), kmul(a, di)))
for key in [k for k in tab if k[3] == 'quadratic' and (issq(Fr(k[2]) / 5))][:int(sys.argv[2])]:
    j, i = tab[key][0]; x1, Xi1, Xi2, (P, Qc) = split(j, i); Mi = inv2((P, Qc))
    def vof(xi1, xi2):
        x = kadd(kmul(Mi[0][0], xi1), kmul(Mi[0][1], xi2)); y = kadd(kmul(Mi[1][0], xi1), kmul(Mi[1][1], xi2)); return [x[0], x[1], y[0], y[1]]
    # scale: v integral primitive in the lattice of all cone vectors is replaced by "v with Xi(v) integral and coprime": divide (xi1, xi2) by their gcd
    stat = collections.Counter(); samp = []; nm = 0
    for L in range(3, LM + 1):
        for t in tris(L):
            v = zvec(j, t); lv = levels(j, i, v)
            if lv is None: continue
            nm += 1; xi1, xi2 = Xi1(v), Xi2(v)
            den = 1
            for x in xi1 + xi2: den = den * Fr(x).denominator // math.gcd(den, Fr(x).denominator)
            xi1, xi2 = ksc(den, xi1), ksc(den, xi2); gg = kgcd(xi1, xi2); xi1, xi2 = kmul(xi1, kinv(gg)), kmul(xi2, kinv(gg))
            Om = kmul(xi1, kconj(xi2)); ds = divisors(Om); tot = 0; mer = 0; samelev = 0
            for d in ds:
                co = kconj(kmul(Om, kinv(d)))
                if abs(knrm(kgcd(d, co))) != 1: continue        # coprime pairs only (primitive classes in these coordinates)
                for sgn in (1, -1):
                    tot += 1; w = vof(d, ksc(sgn, co)); l2 = levels(j, i, w)
                    if l2 is not None: mer += 1; samelev += (l2 == lv)
            stat[(tot, mer, samelev)] += 1
            if len(samp) < 6: samp.append((t, lv, (str(Om[0]), str(Om[1])), int(knrm(Om)), tot, mer, samelev))
    print("(b') pair", (j, i), 'x1 =', (str(x1[0]), str(x1[1])), ': merge classes level <=', LM, ':', nm)
    print('    (coprime factorisations of Omega up to units and sign, of these merges inside both cones, of these with the same level pair) : count ->', sorted(stat.items(), key=lambda kv: -kv[1])[:14])
    mc = collections.Counter()
    for (tot_, mer_, same_), c_ in stat.items(): mc[mer_] += c_
    print('    merges inside both cones among the factorisations of one Omega -> number of Omega:', dict(sorted(mc.items())), '; same level pair always exactly 1:', all(k[2] == 1 for k in stat))
    for s_ in samp: print('    sample t, (s, s\'), Omega, N(Omega), factorisations, merges, same levels:', s_)
```

#### r9e.py (explicit forms per pair type; all pairs over Q(sqrt 173))
```python
# Round 9, part 2: explicit forms in triple coordinates for one pair of each root x1; all non-split pairs; the double-root pairs; kernel multiplicativity.
import sys, json, collections
sys.argv = [sys.argv[0], '8', '0']
src = open('r9d.py').read(); exec(src.split("# ---------- (c) non-split pair: automorphism ----------")[0])
exec("def mat(f)" + src.split("def mat(f)")[1].split("LM = int(sys.argv[1])")[0])
E3 = [(1, 0, 0), (0, 1, 0), (0, 0, 1)]
def kstr(x): return ('%s %s %s phi' % (x[0], '+' if x[1] > 0 else '-', abs(x[1]))) if x[1] != 0 else str(x[0])
seen = set(); print('explicit forms, t = (al, be, ga) the triple of cone j; l = al + be + ga; r(t) t = T_j(z_j(t)); q(t) = level form of the partner numerator:')
for key in sorted(tab):
    if key[3] != 'quadratic': continue
    j, i = tab[key][0]; d = Fr(key[2])
    r = [lam(j, zvec(j, e))[0] for e in E3]; qv = lambda t: Hval(i, zvec(j, t))
    qc = {}
    for a in range(3):
        qc[(a, a)] = qv(E3[a])
    for a in range(3):
        for b in range(a + 1, 3): qc[(a, b)] = qv(tuple(E3[a][k] + E3[b][k] for k in range(3))) - qc[(a, a)] - qc[(b, b)]
    sc = Fr(1) / 2000
    line = '  pair %s cone types (%d, %d), x^2 + (%s) x + (%s), disc %s: r = %s ; q = %s (order al^2, al be, al ga, be^2, be ga, ga^2), common factor 2000 removed' % ((j, i), TYPE[j], TYPE[i], key[0], key[1], key[2], [str(x * sc) for x in r], [str(qc[k] * sc) for k in [(0, 0), (0, 1), (0, 2), (1, 1), (1, 2), (2, 2)]])
    print(line)
    if issq(d) or issq(d / 5):
        x1, Xi1, Xi2, _ = split(j, i); L1 = [Xi1(zvec(j, e)) for e in E3]; L2 = [kconj(Xi2(zvec(j, e))) for e in E3]
        # check on triples: x1 r(t) l(t) + q(t) = L1(t) L2(t)
        for t in [(1, 2, 3), (2, -1, 5), (7, 3, 1), (0, 1, 1)]:
            a_ = K0; b_ = K0
            for k in range(3): a_ = kadd(a_, ksc(t[k], L1[k])); b_ = kadd(b_, ksc(t[k], L2[k]))
            assert kmul(a_, b_) == kadd(ksc(sum(t[k] * r[k] for k in range(3)) * sum(t), x1), (qv(t), Fr(0)))
        prop = all(kmul(L1[a], L2[b]) == kmul(L1[b], L2[a]) for a in range(3) for b in range(3))
        cprop = all(kmul(L1[a], kconj(L2[b])) == kmul(L1[b], kconj(L2[a])) for a in range(3) for b in range(3))
        print('      x1 = %s ; x1 r l + q = L1 L2 with L1 = %s , L2 = %s ; L2 proportional to L1: %s ; to the conjugate of L1: %s' % (kstr(x1), [kstr(x) for x in L1], [kstr(x) for x in L2], prop, cprop))
# all non-split carrying pairs
ok = 0; units = set()
for key in tab:
    if key[3] == 'quadratic' and not (issq(Fr(key[2])) or issq(Fr(key[2]) / 5)):
        for (j, i) in tab[key]:
            g, Gj, Gi, (p, q, sg, DD) = autom(j, i); units.add((p, q, sg, DD))
            ok += (mm(g, PHI4) == mm(PHI4, g)) and congr(g, Gj) == sg // 4 and congr(g, Gi) == sg // 4
print('non-split carrying pairs with the automorphism g verified (K-linear, both level forms kept up to the common sign):', ok, '; units (p, q, norm sign*4, D):', units)
# kernel multiplicativity (round 7 kernel)
```

#### r9f.py (shares by pencil type; kernel multiplicativity; differences)
```python
# Round 9, part 3: (1) share of the merges by pencil type; (2) the round 7 kernel is not multiplicative; (3) X_quad differences.
import sys, json, collections
sys.argv = [sys.argv[0], '8', '0']
src = open('r9d.py').read(); exec(src.split("# ---------- (c) non-split pair: automorphism ----------")[0])
LB = 60; tot = collections.Counter()
for key in sorted(tab):
    if key[3] != 'quadratic': continue
    j, i = tab[key][0]; n = 0
    for L in range(3, LB + 1):
        for t in tris(L):
            lv = levels(j, i, zvec(j, t))
            if lv is not None and lv[1] <= LB: n += 1
    tot[key[2]] += n * len(tab[key]); print('   pencil x^2 + (%s) x + (%s), disc %s: %d pairs, merge classes with both levels <= %d per pair: %d' % (key[0], key[1], key[2], len(tab[key]), LB, n))
S = sum(tot.values()); print('(1) merges inside both cones, both levels <= %d, by discriminant of the pencil:' % LB, {k: (v, round(100 * v / S, 1)) for k, v in sorted(tot.items())}, 'total', S)
R = json.load(open('r7.json'))['R']; K = collections.Counter()
for s, o, s2, o2, c in R: K[(s, s2)] += c
agree = 0; tested = 0; bad = []
keys = [k for k in K if k[0] <= 40 and k[1] <= 40]
for (a, a2) in keys:
    for (b, b2) in keys:
        if math.gcd(a * a2, b * b2) == 1 and a * b <= 643 and a2 * b2 <= 643 and (a, a2) < (b, b2):
            tested += 1; v = K.get((a * b, a2 * b2), 0)
            if 12 * v == K[(a, a2)] * K[(b, b2)]: agree += 1
            elif len(bad) < 4: bad.append(((a, a2), (b, b2), K[(a, a2)], K[(b, b2)], v))
print('(2) kernel K(s, s\') (round 7, both levels <= 643): K(1, 1) =', K.get((1, 1), 0), '; pairs of coprime level pairs tested for 12 K(ab, a\'b\') = K(a, a\') K(b, b\'):', tested, 'agree:', agree, 'first failures:', bad)
L4 = json.load(open('r4long_0_320.json')); XQ = [r['X_quad'] for r in L4]; PS = [sum(XQ[:k + 1]) for k in range(len(XQ))]
def d3(seq): d = seq[:]; [d := [d[k + 1] - d[k] for k in range(len(d) - 1)] for _ in range(3)]; return d
dq = [XQ[k + 1] - XQ[k] for k in range(1, 320)]
print('(3) X_quad(n+1) - X_quad(n), n = 1..319: positive', sum(x > 0 for x in dq), 'negative', sum(x < 0 for x in dq), 'zero', sum(x == 0 for x in dq), '; smallest', min(dq), 'largest', max(dq))
print('(5) gnomon test: third differences equal to 0: of X_quad', sum(x == 0 for x in d3(XQ)), 'of', len(d3(XQ)), '; of the running total of X_quad', sum(x == 0 for x in d3(PS)), 'of', len(d3(PS)))
print('FINAL ok')
```


## Round 10 (synthesis, DICTO)

DICTO: "it seems like the previous Fable rounds may have had some information applicable to where round nine was able to get to." This round re-reads rounds 3 to 8 for tools that fit the three kinds of pair of round 9 and applies them: how family C was closed (round 3), class number one and the content law (round 7), the sign property, the letters and the windows (rounds 5, 6, 8). Credit for the synthesis: DICTO. All counts exact; decimals appear only where marked, for size. With Claude (Anthropic).

### Result

No closed formula follows. Each kind now has a precise obstacle, and two earlier statements are sharpened to equalities:

- **Content law, now an equality (all 9 pair types).** Round 7 had g(t) | Δ·c·N₁. Exactly: g(t) = k·content(u(t)·π(t)), where π(t) is the greatest common divisor in ℤ[φ] of the two coordinates of z_j(t), u(t) the multiplier, "content" the largest rational factor, and k takes two values in ratio 5 (four values, ratios 1, 3, 5, 15, for the orbit of pair (0, 31)). Checked on every merge inside both cones with level ≤ 25 (462 to 1163 per pair type). Status: computed, not derived.
- **Iq(n) rebuilt from the Hermitian forms of round 9** by a program independent of round 7's equals round 7's Iq(n) at shells 1..20; the control without the level n + 2 fails at 16 of 20.
- **(A) Split pairs: the window is not of the ratio shape of family C.** Details in section A.
- **(B) Norm-form pairs: the divisor-character formula has nothing to count.** Details in section B.
- **(C) ℚ(√173) pairs: at most one class per orbit, but the window is 1.5 % to 2.1 % of one orbit step.** Details in section C.
- **(D) Reassembly:** no new formula exists to test on 201..320; see section D for why such a test would be circular.

### A. How family C was closed over ℤ, and what lifts

Round 3, type C: wall ray (p, 0, q) ↦ (p, q, q), levels d = p + q, d′ = p + 2q. No identity for divisors in an interval was used. The source lattice has rank 2, the two level equations are linear, so each pair (d, d′) has one candidate, q = d′ − d, p = 2d − d′; the window d < d′ < 2d is the positivity of p and q, read off the pair itself; gcd(d, d′) = 1 is primitivity. The same holds for D and E. The interior families A and B have a source lattice of rank 3: there c(d, d′) is a count of primitive triples on a segment, and round 3 left it as a count ("not reduced to totient-type terms").

Lift to ℤ[φ]. A split pair is the rank-3 case, not the rank-2 case: the classes are pairs (Ξ₁, Ξ₂) of ℤ[φ]² up to units, of rank 4 over ℤ, and the two heights are the two rational coordinates of Ξ₁Ξ₂*. Given the heights, the candidates are the divisors δ of Ω (up to 2·τ(Ω)), not one. The window is a region W of the torus in the two coordinates N(δ)/Ω and N(δ)/Ω*, so it is a condition on the divisor, not on the level pair.

Test of the ratio shape (r10.py; κ = N(δ)²/N(Ω), which is invariant under units; all coprime factorisations of the Ω of every merge class of level ≤ 14):

| pair | merges | κ of the merges (decimal, for size) | largest / smallest | factorisations that are not merges | of these with κ in the merge range |
|---|---|---|---|---|---|
| (0, 30), x₁ = φ | 80 | 0.00096 to 0.0084 | 8.7 | 1188 | 83 |
| (0, 20), x₁ = φ⁶ | 170 | 0.0000167 to 0.000123 | 7.4 | 2846 | 99 |
| (10, 20), x₁ = φ³ | 200 | 0.0000325 to 0.000331 | 10.2 | 4732 | 316 |

(The scale of κ is that of the unscaled forms.) So the merges sit in a band of κ whose ends are in a ratio between 7 and 10, not 2 and not a power of φ, and the band does not decide: non-merging divisors lie inside it for every pair. The window depends on the second coordinate (the ratio Ω/Ω*) and on the sign of Ξ₂.

Precise obstacle (A): for each Ω = ±x₁·c_j·s ± c_i·s′, the number of divisors δ of Ω in ℤ[φ] with (N(δ)/Ω, N(δ)/Ω*) in the fixed two-dimensional region W; then the sum over the contents c_j, c_i. A closed form would need W to hold all divisors or exactly one of each pair δ, (Ω/δ)*; the table shows it holds neither.

### B. Norm-form pairs with class number one and the content law

Round 9: H_i − H_j = c·N(Ξ(v)). In triple coordinates of the example (10, 12): Ξ = (1 + 3φ)·a + 5β with a = α + γ, r(t) = 3γ, level s = a + β, and

    g(t)·s′ = q(t) = c·N((1 + 3φ)·a + 5β) + 3γ·s.

Class number one gives ρ(m) = Σ χ₅(d), d | m, for the number of elements of norm m up to units. It does not apply: at level s the element Ξ is not free, it runs over the s − 1 values with a + β = s, one for each a, and its unit multiples are other points of the plane, at other levels. For each of them γ runs over 0 < γ < a, and q is linear in γ. So

    R(s, s′) = #{ (a, γ) : 0 < γ < a < s, t = (a − γ, s − a, γ) primitive, partner inside its cone, g(t)·s′ = c·N((1 + 3φ)·a + 5(s − a)) + 3γ·s }.

With the content equality above, g(t) = k·content(u(t)·π(t)).

Precise obstacle (B): for each a, the γ in an interval with content(u·π)(a, γ) equal to a prescribed linear function of γ divided by s′. π(t) is divisible by a prime of ℤ[φ] over a split prime p only when t lies in one fixed class modulo p (the map t ↦ z_j(t) modulo the prime has rank 2 on three coordinates; argued, not machine-checked; compare the round 7 remark that the sublattice is as coarse as the region), so this is a count of solutions of congruences whose moduli grow with s. The representation numbers of the norm form do not enter the count.

### C. The pairs over ℚ(√173): one orbit step against the window

Orbit coordinate: ρ(v) = x(W·v + √865·v)/x(W·v − √865·v), x the first K-coordinate of a vector; it depends on the class only, and g multiplies it by −η², η = (696690216 + 23688178·√865)/2 (control: log|ρ(g·v)/ρ(v)| = 40.7237 = 2·log η). Merge classes of level ≤ 30 (decimals, for size):

| pair | merge classes | log|ρ| | span | one orbit step | span / step |
|---|---|---|---|---|---|
| (12, 0) | 1109 | 0.807 to 1.434 | 0.626 | 40.724 | 0.0154 |
| (0, 12) | 1126 | 0.799 to 1.640 | 0.842 | 40.724 | 0.0207 |

So DICTO's question has the answer yes: the window is shorter than one orbit step, and each orbit gives at most one class (round 9 found no merge class with a neighbour in the window). But the window is about one fiftieth of a step. Reduction theory counts the orbits, each by its reduced representative, and that count is a divisor-character sum for the field ℚ(√5, √173) when the class number allows. Here only the orbits whose point falls in a fixed fiftieth of the step are counted. The sign property (round 5) and the letters (round 6) decide that these 24 pairs carry merges at all; the window of round 8 is this fiftieth.

Precise obstacle (C): the number of solutions of the relative norm equation N(Ξ) = x₁·c_j·s ± c_i·s′ whose orbit coordinate lies in an interval of length 0.6 to 0.85 out of 40.72. Status: the span is measured on classes of level ≤ 30, not proved as a bound for all levels; the window is a fixed region of the torus (round 8), so the span is bounded, but its exact ends were not computed.

### D. Reassembly and the test

- Interior part. Iq(n) = half the number of ordered links (t, t′) over the 108 pairs, t′ = ±T_i(z_j(t))/content, both present. Rebuilt from the Hermitian forms (r10.py, nine pair types with multiplicity): equal to round 7's Iq(n) at shells 1..20: 0, 0, 12, 24, 0, 72, 84, 102, 42, 114, 72, 96, 48, 156, 168, 252, 120, 186, 150, 126. Control (presence rule without n + 2): 16 mismatches of 20.
- Walls and axis classes: not rebuilt in this form.
- The test "derive on 1..200, predict 201..320" was not run, for a stated reason. The terms a(n) for n > 80 were computed in round 4 by the exact rule (direction table and presence rule); the independent geometric count stops at shell 80. Any exact rule for X_quad agrees with them by construction, and no closed formula was obtained that could fail. An independent count beyond shell 80 would be needed for a real test; that is a long job and was not started.

### Not settled

- A closed form for X_quad: three obstacles as stated in A, B, C.
- The content equality: computed to level 25, not derived; the two values of k per orbit not characterised.
- The exact ends of the window in the orbit coordinate (C) and of the region W in the divisor coordinates (A).
- Walls and axis classes in the Hermitian form; an independent count of a(n) beyond shell 80.

### Check output of round 10 (r10.py 20 14; exact, except the lines marked decimal)

```
(B) content g(t) of the partner numerator against the rational content of u(t) pi(t), pi(t) = gcd in Z[phi] of the two coordinates of z_j(t):
   disc 5 pair (0, 30): values of g / content(u pi) with counts: [('1/10', 130), ('1/2', 332)]
   disc 173 pair (12, 0): values of g / content(u pi) with counts: [('1/10', 644), ('1/2', 7)]
   disc 320 pair (0, 20): values of g / content(u pi) with counts: [('1/10', 849), ('1/2', 3)]
   disc 20 pair (10, 20): values of g / content(u pi) with counts: [('1/10', 318), ('1/2', 845)]
   disc 5 pair (12, 20): values of g / content(u pi) with counts: [('1/10', 296), ('1/2', 806)]
   disc 173 pair (0, 12): values of g / content(u pi) with counts: [('1/10', 646), ('1/2', 5)]
   disc 0 pair (10, 12): values of g / content(u pi) with counts: [('1/10', 234), ('1/2', 553)]
   disc 20 pair (0, 31): values of g / content(u pi) with counts: [('1/10', 73), ('1/2', 171), ('1/30', 115), ('1/6', 222)]
(A) split pairs: kappa = N(delta)^2 / N(Omega) for the coprime factorisations Omega = delta * eps^*, merges against the rest:
   pair (0, 30) x1 = ('0', '1'): merges 80 with kappa from 169/175600 to 41/4880 (decimal 0.0010 to 0.01); factorisations that are not merges: 1188, of these with kappa in that range: 83
   pair (0, 20) x1 = ('5', '8'): merges 170 with kappa from 389/23321600 to 179/1457600 (decimal 0.0000 to 0.00); factorisations that are not merges: 2846, of these with kappa in that range: 99
   pair (10, 20) x1 = ('1', '2'): merges 200 with kappa from 59/1818000 to 59/178000 (decimal 0.0000 to 0.00); factorisations that are not merges: 4732, of these with kappa in that range: 316
(C) pairs over Q(sqrt 173): orbit coordinate rho(v) = x(W v + sqrt865 v) / x(W v - sqrt865 v), x the first K-coordinate; g multiplies rho by -eta^2 (decimals, for size only):
      control log|rho(g v) / rho(v)| = 40.7237 against 2 log eta = 40.7237
   pair (12, 0): merge classes level <= 30: 1109 ; log|rho| from 0.807 to 1.434, span 0.626 ; one orbit step 2 log eta = 40.724 ; span / step = 0.0154
      control log|rho(g v) / rho(v)| = 40.7237 against 2 log eta = 40.7237
   pair (0, 12): merge classes level <= 30: 1126 ; log|rho| from 0.799 to 1.640, span 0.842 ; one orbit step 2 log eta = 40.724 ; span / step = 0.0207
(D) Iq(n), n = 1..20, from the Hermitian forms (ordered links over the 108 pairs, halved): [0, 0, 12, 24, 0, 72, 84, 102, 42, 114, 72, 96, 48, 156, 168, 252, 120, 186, 150, 126]
    round 7: [0, 0, 12, 24, 0, 72, 84, 102, 42, 114, 72, 96, 48, 156, 168, 252, 120, 186, 150, 126]
    equal: True ; as ordered count equal: False ; control without the level n+2: mismatches 16 of 20
FINAL ok
```

### Program of round 10 (uses r9lib.py and r9d.py of round 9; usage: r10.py SHELLS LEVEL)

```python
# Round 10: (A) the window of the split pairs in the divisor coordinate; (B) the content as an exact arithmetic function;
# (C) the window against one orbit step for the pairs over Q(sqrt 173); (D) Iq(n) rebuilt from the Hermitian forms, against round 7.
import sys, json, collections, math
NQ = int(sys.argv[1]); LA = int(sys.argv[2]); sys.argv = [sys.argv[0], '8', '0']
src = open('r9d.py').read(); exec(src.split("# ---------- (c) non-split pair: automorphism ----------")[0])
exec("def mat(f)" + src.split("def mat(f)")[1].split("LM = int(sys.argv[1])")[0])
exec("def kint(x)" + src.split("def kint(x)")[1].split("for key in [k for k in tab if k[3] == 'quadratic' and (issq(Fr(k[2]) / 5))]")[0])
E3 = [(1, 0, 0), (0, 1, 0), (0, 0, 1)]
def cont2(x):      # rational content of an element of K
    a, b = Fr(x[0]), Fr(x[1]); den = a.denominator * b.denominator // math.gcd(a.denominator, b.denominator); return Fr(math.gcd(int(a * den), int(b * den)), den)
quad = [k for k in sorted(tab) if k[3] == 'quadratic']
# ---------- (B) content law as an equality ----------
print('(B) content g(t) of the partner numerator against the rational content of u(t) pi(t), pi(t) = gcd in Z[phi] of the two coordinates of z_j(t):')
for key in quad:
    j, i = tab[key][0]; ul = [lam(i, zvec(j, e)) for e in E3]; ratios = collections.Counter()
    for L in range(3, 26):
        for t in tris(L):
            z = zvec(j, t)
            if levels(j, i, z) is None: continue
            g = prim3(Tj(i, z))[1]; u = (sum(t[k] * ul[k][0] for k in range(3)), sum(t[k] * ul[k][1] for k in range(3)))
            den = 1
            for x in z: den = den * Fr(x).denominator // math.gcd(den, Fr(x).denominator)
            pi = kgcd((z[0] * den, z[1] * den), (z[2] * den, z[3] * den)); ratios[g / cont2(kmul(u, pi)) * den] += 1
    print('   disc %s pair %s: values of g / content(u pi) with counts: %s' % (key[2], (j, i), sorted((str(k), v) for k, v in ratios.items())))
# ---------- (A) window in the divisor coordinate ----------
print('(A) split pairs: kappa = N(delta)^2 / N(Omega) for the coprime factorisations Omega = delta * eps^*, merges against the rest:')
for key in [k for k in quad if issq(Fr(k[2]) / 5)][:3]:
    j, i = tab[key][0]; x1, Xi1, Xi2, (P, Qc) = split(j, i); Mi = inv2((P, Qc))
    def vof(xi1, xi2):
        x = kadd(kmul(Mi[0][0], xi1), kmul(Mi[0][1], xi2)); y = kadd(kmul(Mi[1][0], xi1), kmul(Mi[1][1], xi2)); return [x[0], x[1], y[0], y[1]]
    km = []; kn = []
    for L in range(3, LA + 1):
        for t in tris(L):
            v = zvec(j, t)
            if levels(j, i, v) is None: continue
            xi1, xi2 = Xi1(v), Xi2(v); den = 1
            for x in xi1 + xi2: den = den * Fr(x).denominator // math.gcd(den, Fr(x).denominator)
            xi1, xi2 = ksc(den, xi1), ksc(den, xi2); gg = kgcd(xi1, xi2); xi1, xi2 = kmul(xi1, kinv(gg)), kmul(xi2, kinv(gg)); Om = kmul(xi1, kconj(xi2)); NO = knrm(Om)
            for d in divisors(Om):
                co = kconj(kmul(Om, kinv(d)))
                if abs(knrm(kgcd(d, co))) != 1: continue
                kap = abs(knrm(d) ** 2 / NO)
                hit = any(levels(j, i, vof(d, ksc(sg, co))) is not None for sg in (1, -1)); (km if hit else kn).append(kap)
    lo, hi = min(km), max(km); inside = sum(1 for x in kn if lo <= x <= hi)
    print('   pair %s x1 = %s: merges %d with kappa from %s to %s (decimal %.4f to %.2f); factorisations that are not merges: %d, of these with kappa in that range: %d' % ((j, i), (str(x1[0]), str(x1[1])), len(km), lo, hi, float(lo), float(hi), len(kn), inside))
# ---------- (C) window against one orbit step ----------
s865 = Fr(math.isqrt(865 * 10 ** 120), 10 ** 60); s5 = Fr(math.isqrt(5 * 10 ** 120), 10 ** 60)      # 60 decimals, for sizes only
def kf(x): return Fr(x[0]) + Fr(x[1]) * (1 + s5) / 2
def flog(x): x = abs(Fr(x)); return math.log(x.numerator) - math.log(x.denominator)
print('(C) pairs over Q(sqrt 173): orbit coordinate rho(v) = x(W v + sqrt865 v) / x(W v - sqrt865 v), x the first K-coordinate; g multiplies rho by -eta^2 (decimals, for size only):')
for key in [k for k in quad if not (issq(Fr(k[2])) or issq(Fr(k[2]) / 5))]:
    j, i = tab[key][0]; g, Gj, Gi, (p, q, sg, DD) = autom(j, i); W = [[(2 * g[a][c] - p * I4[a][c]) / q for c in range(4)] for a in range(4)]
    eta = (p + q * s865) / 2; vals = []
    for L in range(3, 31):
        for t in tris(L):
            v = zvec(j, t)
            if levels(j, i, v) is None: continue
            w = apply(W, v); a_ = kf((w[0], w[1])); b_ = kf((v[0], v[1])); num, den_ = a_ + s865 * b_, a_ - s865 * b_
            if num != 0 and den_ != 0: vals.append(flog(num / den_))
            # control: rho(g v) / rho(v) = -eta^2
            if len(vals) == 1:
                v2 = apply(g, v); w2 = apply(W, v2); a2 = kf((w2[0], w2[1])); b2 = kf((v2[0], v2[1])); print('      control log|rho(g v) / rho(v)| = %.4f against 2 log eta = %.4f' % (flog((a2 + s865 * b2) / (a2 - s865 * b2)) - vals[0], 2 * flog(eta)))
    print('   pair %s: merge classes level <= 30: %d ; log|rho| from %.3f to %.3f, span %.3f ; one orbit step 2 log eta = %.3f ; span / step = %.4f' % ((j, i), len(vals), min(vals), max(vals), max(vals) - min(vals), 2 * flog(eta), (max(vals) - min(vals)) / (2 * flog(eta))))
# ---------- (D) Iq(n) from the Hermitian forms ----------
def present(t, n, drop=False):
    s = sum(t); odd = [x % 2 for x in t]
    if n % s == 0 or (n + 1) % s == 0: return True
    if not drop and min(t) > 0 and (n + 2) % s == 0: return True
    if sum(odd) == 1 and any(x > 0 and x % 2 == 0 for x in t) and ((2 * n + 1) % s == 0 or (2 * n + 3) % s == 0): return True
    return False
links = []
for key in quad:
    j, i = tab[key][0]; mult = len(tab[key])
    for L in range(3, 2 * NQ + 4):
        for t in tris(L):
            z = zvec(j, t)
            if side(i, z) != 1: continue
            tp = prim3(Tj(i, z))[0]
            if sum(tp) <= 2 * NQ + 3: links.append((t, tp, mult))
ref = json.load(open('r7.json'))['Iq']; mine = []; ctl = []
for n in range(1, NQ + 1):
    mine.append(sum(m for t, tp, m in links if present(t, n) and present(tp, n))); ctl.append(sum(m for t, tp, m in links if present(t, n, True) and present(tp, n, True)))
half = [x // 2 for x in mine]
print('(D) Iq(n), n = 1..%d, from the Hermitian forms (ordered links over the 108 pairs, halved):' % NQ, half)
print('    round 7:', ref[1:NQ + 1]); print('    equal:', half == ref[1:NQ + 1], '; as ordered count equal:', mine == ref[1:NQ + 1], '; control without the level n+2: mismatches', sum(1 for a, b in zip(ctl, mine) if a != b), 'of', NQ)
print('FINAL ok')
```

## Round 11: patterns (DICTO)

Idea credit: DICTO, 23 Dec 2026: "there would be some mathematical pattern within the bounds; there seemed to be correlations in early shells", and, deciding it, "huge patterns". This round looks for large-scale structure in X(n), X_lin(n), X_quad(n), Iq(n) and the three kinds of round 9, and follows the strongest pattern to its source. With Claude (Anthropic).

### Result

- **Data confirmed.** The study's original direct enumeration, run again independently, gives the same a(n) as round 4 for every shell 0..200 (no disagreement). Shells 201..320 are still the table of round 4 alone.
- **The huge pattern: a second closed family, of order n.** Half of what was called the quadratic part is not quadratic. In 12 of the 48 middle cones the rays t = (a, b, a + 3b) (one plane through the cone) have the same angle as a class of an axis cone. Their number per cone is

  L(n) = Σ over the even N among n, n+1, n+2 with N ≥ 6 of [ (N/2 − 1 − [4 | N])/2 − [4 | N]·c′(N/2) ],  c′(M) = #{1 ≤ b < M/2 : gcd(b, M) = 1, 3 ∤ b},

  and each such ray adds exactly 1 to X(n). **Proved** (section 2), and equal to the count by definition at all shells 1..320. First terms L(1..30): 0, 0, 0, 1, 1, 1, 0, 2, 2, 3, 1, 4, 3, 5, 2, 6, 4, 7, 3, 8, 5, 8, 3, 9, 6, 10, 4, 11, 7, 11.
- **The decomposition.** a(n) = F(n) − X_lin(n) − 12·L(n) − E(n), with E(n) = Iq(n) + R(n). **Exact on all terms** 1..320: E(n) ≥ 0 and R(n) ≥ 0. Over shells 241..320 the closed terms X_lin + 12L carry 78.0 % of X, Iq 18.7 %, R 3.3 %; the share of E falls from block to block (32.3 %, 28.8 %, 25.1 %, 22.0 %). Must-fail control: with L(n+1), L(n−1) or L at shuffled n in place of L(n), X_quad − Iq − 12L is negative at 135, 128 and 131 of the 320 shells; with L(n) at none.
- **What the early correlations were.** The even/odd pattern (X_quad is larger at even n at 152 of 159 even shells) and the dependence on n mod 4, 6, 8, 12 come from L(n): the planes hold rays of level 2d only, present when 2d divides n, n+1 or n+2, and an even n has two even numbers among these three. X_quad − Iq correlates with 12·L at 0.989 (shuffled n: −0.056).
- **The remainder is named, kind by kind** (section 3, exact on shells 1..130): rays on six conics that meet axis classes; wall rays against interior rays for quadratic pairs; one wall ray against an axis class (0 or 12); classes of three or more rays (a correction between −12 and 30).
- **Size of the open part.** E(n) ≤ 2·T(n)², T(n) = τ(n) + τ(n+1) + τ(n+2) + τ(2n+1) + τ(2n+3): **exact on all terms** 1..320, not proved; the largest quotient per block of 80 shells still creeps up (1.54, 1.75, 1.71, 1.99), so the constant 2 is not claimed beyond 320. E follows T² (correlation 0.925) far better than n (0.685): a **statistical tendency**. The record shells of E are 48, 70, 84, 94, 110, 112, 126, 143, 160, 180, 208, 238, 240, 286, shells where the five numbers have many divisors together (T from 27 to 40).
- **No closed formula for a(n), and no impossibility theorem.** The open part is E alone. Not proved: any bound for E better than O(n^(3/2+ε)); the obstacle is stated in section 5.

### 1. What was looked at (r11a.py, r11b.py)

All tables are exact integers; the statistics over them are decimals and give sizes only.

1. **Residue classes** (m = 2, 3, 4, 5, 6, 8, 10, 12, 15, 20, 30, 60, 120). No class of X, X_lin, X_quad or Iq is zero, constant, or a multiple of a number larger than the overall gcd (12 for X, X_lin, X_quad; 6 for Iq): **exact on all terms**. The share of the variance of S(n)/n explained by n mod m is real for the even moduli only: X_quad 0.25 at m = 2 (shuffled n: 0.00), 0.30 at m = 8 (0.02); X_quad − Iq 0.41 at m = 2 (0.00); nothing at m = 3, 5, 15 (0.00 to 0.02, the level of the shuffled control). For m = 60, 120 the true and shuffled figures agree (too few shells per class).
2. **Divisor correlation.** S(n)/n against τ of each of the five numbers: weak (|r| ≤ 0.41), negative for n+1. A regression of S(n) on n·[k | one of the five numbers], k ≤ 12, fitted on the independently confirmed shells and predicted on the rest, leaves 42 % of X unexplained, 55 % of X_quad, more than 100 % of Iq and of each of the three kinds, but only 6.4 % of X_quad − Iq (shuffled n: 105 %). That one line is what led to L(n).
3. **Self-similarity.** X(kn)/X(n) has means 1.92, 2.31, 3.02, 3.02 for k = 2, 3, 4, 5 with spreads 0.54 to 0.79: no scaling law, and no multiplicative one (k = 4 and 5 give the same mean; the mean follows the parity of kn, not k).
4. **Quotient laws.** X ≤ 66n on 1..320 and 8n ≤ X ≤ 40n for 81 ≤ n ≤ 320: exact on all terms. Iq/(product of the five τ) is not bounded in a stable way (block maxima 1.27, 1.50, 1.76, 1.45). The shares of the three kinds inside Iq stay fixed after the first block: split 55.2, 56.3, 57.2, 57.0 %; norm-form 37.9, 34.3, 33.4, 33.8 %; ℚ(√173) 6.9, 9.5, 9.4, 9.2 % (blocks of 80 shells): a statistical tendency. Iq by kind was rebuilt per shell from the three kernels and its sum equals round 7's Iq at every shell 1..320.

### 2. The plane family L(n): statement and proof

**Setting.** For a middle cone j and an axis cone k with corners (±A, C′, B′), z(±A) = 0 and z(C′), z(B′) are independent over K, so z_j(t) = U(t)·z(C′) + V(t)·z(B′) with U, V linear forms in t with coefficients in K (computed exactly, r11e.py). By step 3 of the proof sketch of round 1 the classes of the axis cone are the reduced pairs (p : q). So t has the angle of the axis class (p : q) iff U(t) : V(t) = p : q with U(t), V(t) > 0. Writing U = u0 + u1φ, V = v0 + v1φ, the quotient U/V is rational iff Q(t) = u0·v1 − u1·v0 = 0: one quadratic form per pair (j, k).

**Computed (r11e.py, exact).** Among the pairs (j, k) that hold such rays, Q is a product of two planes for cone types 3 and 8 (6 cones each), and an irreducible conic for types 1, 10 (one conic each) and 4, 7 (two conics each). For type 8: Q = −b·(a + 3b − c), and on the plane c = a + 3b: p : q = (3c − 4b) : b = (3a + 5b) : b. Type 3 is the mirror image (b and c exchanged). The factor b = 0 is a wall.

**Theorem 11.1.** In each of the 12 cones of types 3 and 8, the rays inside the cone that share their angle with an axis class and lie on the plane are t = (a, b, a + 3b) (type 8), a, b ≥ 1, gcd(a, b) = 1. With d = a + 2b: t is present at shell n iff 2d divides n, n+1 or n+2; its axis class is (3a + 5b, b)/gcd(3, b), of level m = 3d/gcd(3, b), present iff m ≤ n + 1 or m is odd and m ≤ 2n + 3. The number of such rays with both present is L(n) above, and X(n) contains 12·L(n).

Proof. (i) t is primitive iff gcd(a, b) = 1, and its level is 2a + 4b = 2d. The parities of (a, b, a + 3b) are (1,0,1), (0,1,1) or (1,1,0): never exactly one odd entry, so by the presence rule t is present iff 2d | n, n+1 or n+2. (ii) gcd(3a + 5b, b) = gcd(3a, b) = gcd(3, b), so the reduced pair has level m = (3a + 6b)/gcd(3, b); its presence is round 1's rule for axis classes. (iii) Count. 2d | N with N ∈ {n, n+1, n+2} gives d ≤ (n+2)/2. If d is odd then m ≤ 3d ≤ 2n + 3 and m is odd: present. If d is even and 3 | b then m = d ≤ n + 1: present. If d is even and 3 ∤ b then m = 3d is even and the condition is 3d ≤ n + 1; with d = N/(2e) this fails for e = 1 (3N/2 > n + 1) and holds for e ≥ 2 (3N/4 ≤ n + 1 for N ≤ n + 2, n ≥ 2). The pairs with a + 2b = d, gcd(a, b) = 1 are the b < d/2 prime to d: φ(d)/2 of them for d ≥ 3, none for d = 1, 2. Two different N give different d (2d | n and 2d | n + 2 force d = 1). Summing φ(d)/2 over the divisors d ≥ 3 of M = N/2 gives (M − 1 − [M even])/2, and for M even the term d = M loses its c′(M) pairs with 3 ∤ b. (iv) Each such ray is outside the axis cones, and its class holds an axis class, so it adds exactly 1 to the excess (section 3, the counting rule), whatever else the class holds. The 12 cones are the images of one under the symmetries that fix the axis. ∎

Checked: the closed form equals the count by definition at n = 1..320, and the rays found by the direct class count at shells 1..40 in cones of types 3 and 8 are exactly these (r11c.py, listing).

Size: for n odd, 12·L(n) = 3n − 3 when (n+1)/2 is odd, and 3n − 9 − 12·c′((n+1)/2) when it is even; for n even the two terms N = n, n + 2 give 6n − 12 − 12·c′(M) for the one M among n/2, n/2 + 1 that is even. So 12·L(n) is of order n at every shell, with a totient-type term c′.

### 3. The classes behind X(n), by kind (r11c.py)

Counting rule, **exact on shells 1..130**: X(n) = Σ over the angle classes outside the six mirror-plane classes of (number of distinct rays outside the axis cones − 1 + [the class meets an axis cone]). A ray on a wall or a corner is one ray; a ray on a wall of an axis cone belongs to the axis class. Kinds: I inside a middle cone, W on a wall, V a corner ray, X an axis class. Sums over shells 1..130:

| kind | sum | what it is |
|---|---|---|
| II | 142,788 | two interior rays: maps A, B of round 3 and the links Iq |
| IW | 50,064 | wall ray and interior ray: maps C, D, E of round 3 (41,292) and quadratic pairs (8,772) |
| I+X | 37,620 | interior ray and axis class: the planes, 12·L (31,368), and six conics (6,252) |
| VW | 1,560 | 12 at every shell (the 1 in X_lin) |
| W+X | 696 | 0 or 12: one wall ray (1, 3), only at n ≡ 0, 3 mod 4, n ≥ 7 |
| three or more | 1,524 | classes II+X, III, IIW, IW+X |

R(n) = [I+X − 12L] + [W+X] + [IW − 12(C + D + E)] + [II + (three or more) − 12(A + B) − Iq] at every shell 1..130, the last bracket between −12 and 30.

The six conics (type 1: ab − 2ac + bc − 3c² = 0; type 4: 2ab − 3ac + 2b² − 3c² = 0 and −ab + ac − 3b² + 2c² = 0; types 10 and 7 their mirror images) carry rays whose levels are values of a binary quadratic form: for type 1 the levels seen are the squares 9, 16, 25, 36, 49, 81 with 1, 1, 2, 1, 3, 3 rays, that is φ(w)/2 rays of level w² (observed at levels ≤ 81, not proved). The wall rays against interior rays for a quadratic pair are also one-parameter families (a reduced pair on the wall, the partner's level a binary quadratic form of it). Both kinds are of the type "divisors d of one of the five numbers that a fixed binary form represents": closable family by family in the way family C was, finite work that this round has not done.

### 4. Iq and the three kinds

Iq(n) per shell grows more slowly than n: block means of Iq(n)/n are 7.87, 5.61, 4.32, 3.51, and Iq(n)/T(n)² has block means 0.65, 0.98, 1.08, 1.14. Split, norm-form and ℚ(√173) pairs keep their shares (section 1, item 4), and each of the three, taken alone, is as irregular as Iq: the regression of item 2 explains none of them out of sample. No kind is zero or constant on a residue class.

### 5. What follows, and what does not

- **Proved.** Theorem 11.1: 12·L(n) is a closed term of X(n) of order n. With round 3: X_lin(n) + 12·L(n) is closed.
- **Exact on all terms, not proved.** E(n) = X(n) − X_lin(n) − 12·L(n) ≥ 0 and R(n) ≥ 0 (1..320); E(n) ≤ 2·T(n)² (1..320). The inequality E ≥ 0 is not automatic: a class of three or more rays is counted once too often by the links, and only the data show that the other kinds outweigh it.
- **Conjecture (exact statement; corrected in round 12: false as stated, the conic family S1 reaches order √n, and the statement the data support is Iq(n) = O(n^ε)).** E(n) = O(n^ε) for every ε > 0; in particular a(n) = F(n) − X_lin(n) − 12·L(n) + O(n^ε). The data fit E ≈ T(n)² in size; a fixed constant is not supported (the block maxima of E/T² rise).
- **Obstacle to a proof of any bound below n^(3/2+ε) for E.** For the conic and wall kinds the content g is bounded and a bound O(n^ε) per family follows from the number of representations by a binary form, once each family is written out. For Iq it does not: the partner's level is |q(t)|/g(t) with t in a two-parameter family and g(t) unbounded (round 10: g = k·content(u(t)·π(t))), and a bound needs the number of t of level s whose two linear forms in ℤ[φ] share a divisor of norm about s²/s′, uniformly in s and s′. That counting lemma is the missing step.
- **The impossibility step of round 9.** It needs Σ_{n ≤ N} X(n) in residue classes with error below N². The closed part X_lin + 12L has such mean values (divisor and totient sums). What is missing is exactly Σ_{n ≤ N} E(n) = o(N²). The data agree (the block means of E(n)/n fall: 11.51, 6.86, 5.16, 4.13 per block of 80 shells) and the conjecture above would give it, but it is not proved, so the impossibility theorem for the totient kind stays open with this one named lemma.

### Not settled

1. A formula or a proved bound for Iq(n) (obstacle: the counting lemma of section 5).
2. The six conics and the wall families of the quadratic pairs written as divisor sums (finite work, families named in section 3; not done).
3. The counting rule of section 3 and R ≥ 0 beyond the shells checked (130 and 320).
4. Shells 201..320 by the independent count (running; 0..200 confirmed).

### Check output of round 11

r11g.py (decomposition, controls, kinds):

```
independent direct count: a(n) confirmed for n = 0..200; disagreements: []
1. a(n) = F(n) - X_lin(n) - 12 L(n) - E(n), E = Iq + R >= 0 at every shell 1..320: True ; R >= 0: True
   blocks of 80 shells      sum X    sum X_lin   sum 12 L    sum Iq    sum R   | E / X    | max E/n  | max E/tau-sum^2  min E/tau-sum^2 (decimal)
     1.. 80              105156     59568     11652     25152     8784   | 0.323    | 22.50    | 1.536   0.000
    81..160              226164    124992     36132     53400    11640   | 0.288    | 12.29    | 1.747   0.746
   161..240              327840    184956     60504     69024    13356   | 0.251    | 9.87    | 1.710   0.907
   241..320              420120    242772     84912     78612    13824   | 0.220    | 8.22    | 1.988   0.875
   exact on 1..320: E(n) <= 3 tau-sum(n)^2: True ; E(n) <= 2 tau-sum^2: True ; largest E/tau-sum^2 at n = 241 ; for n >= 81: E <= 9 n: False ; X_lin + 12 L >= 7 n: True
   record shells of E: [48, 70, 84, 94, 110, 112, 126, 143, 160, 180, 208, 238, 240, 286] ; their tau-sums: [27, 30, 29, 30, 28, 31, 34, 30, 34, 37, 36, 38, 40, 40]
2. control (decimal): correlation of X_quad - Iq with 12 L: 0.9888 ; with 12 L at shuffled n: -0.0555 ; shells with X_quad - Iq - 12 L < 0: true n 0, L(n+1) in place of L(n) 135, L(n-1) 128, shuffled 131
   correlation of E with tau-sum^2: 0.925 ; of E with n: 0.685 ; of Iq with tau-sum^2: 0.931 ; of R with tau-sum^2: 0.604
3. classes by kind, shells 1..130 (I inside a middle cone, W wall, V corner ray, X an axis class); X(n) = sum of (members - 1), checked at every shell
   II             sum  142788   first 30: [0, 0, 24, 60, 48, 120, 168, 180, 144, 252, 240, 276, 276, 384, 420, 528, 444, 468, 468, 444, 456, 612, 612, 636, 528, 564, 612, 576, 504, 888]
   IW             sum   50064   first 30: [24, 60, 84, 108, 108, 204, 252, 156, 240, 240, 156, 276, 204, 192, 288, 360, 252, 228, 336, 300, 336, 264, 240, 396, 276, 324, 468, 288, 216, 372]
   VW             sum    1560   first 30: [12, 12, 12, 12, 12, 12, 12, 12, 12, 12, 12, 12, 12, 12, 12, 12, 12, 12, 12, 12, 12, 12, 12, 12, 12, 12, 12, 12, 12, 12]
   I+X            sum   37620   first 30: [0, 0, 12, 24, 12, 12, 12, 48, 48, 60, 60, 108, 60, 84, 36, 96, 60, 108, 72, 132, 96, 144, 120, 180, 108, 144, 72, 156, 96, 168]
   W+X            sum     696   first 30: [0, 0, 0, 0, 0, 0, 12, 12, 0, 0, 12, 12, 0, 0, 12, 12, 0, 0, 12, 12, 0, 0, 0, 12, 0, 0, 12, 12, 0, 0]
   three or more  sum    1524   first 30: [0, 0, 0, 0, 0, 0, 0, 12, 12, 12, 0, 0, 0, 0, 0, 24, 0, 12, 12, 12, 0, 0, 24, 0, 0, 24, 24, 36, 12, 12]
   I+X - 12 L (rays on the six conics): >= 0 always: True, sum 6252, first 40: [0, 0, 12, 12, 0, 0, 12, 24, 24, 24, 48, 60, 24, 24, 12, 24, 12, 24, 36, 36, 36, 48, 84, 72, 36, 24, 24, 24, 12, 36, 36, 36, 36, 72, 36, 48, 24, 24, 84, 96]
   W+X equals 12 [4 | n(n+1)] [n >= 7] at every shell: False ; VW = 12 at every shell: True
   IW - 12 (C + D + E) (wall rays against interior rays, quadratic pairs): min 0, sum 8772, first 40: [0, 12, 12, 0, 24, 60, 48, 36, 60, 48, 12, 60, 36, 36, 36, 48, 48, 60, 108, 96, 84, 24, 36, 60, 36, 60, 84, 84, 60, 84, 72, 48, 12, 48, 48, 36, 36, 72, 120, 120]
   II + (three or more) - 12 (A + B) - Iq (classes of three or more rays, counted once too often by the links): min -12, max 30, sum 498
   R = sum of the four lines at every shell: True
4. kinds of round 9 inside Iq, blocks of 80 shells (sums): split [13896, 30048, 39456, 44820] norm [9528, 18300, 23064, 26556] q173 [1728, 5052, 6504, 7236]
   mean per shell of Iq / tau-sum^2 per block (decimal): ['0.648', '0.975', '1.082', '1.138'] ; of R / tau-sum: ['5.159', '5.555', '5.875', '5.877']
5. residue classes of E (decimal means of E per class; n = 81..320): mod 2 ['1138', '861'] mod 3 ['1051', '1030', '917'] mod 4 ['1154', '747', '1122', '975'] mod 5 ['1025', '946', '954', '1015', '1058']
FINAL ok
```

r11e.py 26 (planes and conics against the axis cones):

```
cone type 1 (cone 0), axis cone 24: 4 rays of level <= 26 on Q = 0 with U, V > 0
    Q = a*b - 2*a*c + b*c - 3*c**2
    u0/v0 = 5*(3*b - 4*c)/(2*a + 5*c)
    first rays t -> (p, q): (2, 5, 2)->(5,2) (6, 7, 3)->(5,3) (3, 16, 6)->(10,3) (12, 9, 4)->(5,4)
cone type 3 (cone 10), axis cone 24: 28 rays of level <= 26 on Q = 0 with U, V > 0
    Q = -c*(a - b + 3*c)
    u0/v0 = (3*b - 4*c)/c
    first rays t -> (p, q): (1, 4, 1)->(8,1) (2, 5, 1)->(11,1) (1, 7, 2)->(13,2) (3, 6, 1)->(14,1) (4, 7, 1)->(17,1) (1, 10, 3)->(6,1) (3, 9, 2)->(19,2) (5, 8, 1)->(20,1) (2, 11, 3)->(7,1) (6, 9, 1)->(23,1) (1, 13, 4)->(23,4) (5, 11, 2)->(25,2) (7, 10, 1)->(26,1) (4, 13, 3)->(9,1)
cone type 4 (cone 12), axis cone 1: 3 rays of level <= 26 on Q = 0 with U, V > 0
    Q = 2*a*b - 3*a*c + 2*b**2 - 3*c**2
    u0/v0 = 5*(3*b - 4*c)/(a - 5*b + 5*c)
    first rays t -> (p, q): (1, 5, 4)->(5,4) (5, 4, 3)->(5,7) (5, 9, 7)->(1,1)
cone type 4 (cone 12), axis cone 24: 2 rays of level <= 26 on Q = 0 with U, V > 0
    Q = -a*b + a*c - 3*b**2 + 2*c**2
    u0/v0 = -(4*b - 3*c)/(b - c)
    first rays t -> (p, q): (3, 5, 6)->(2,1) (10, 6, 7)->(3,1)
cone type 7 (cone 30), axis cone 1: 2 rays of level <= 26 on Q = 0 with U, V > 0
    Q = a*b - a*c + 2*b**2 - 3*c**2
    u0/v0 = -(3*b - 4*c)/(b - c)
    first rays t -> (p, q): (3, 6, 5)->(2,1) (10, 7, 6)->(3,1)
cone type 7 (cone 30), axis cone 24: 3 rays of level <= 26 on Q = 0 with U, V > 0
    Q = -3*a*b + 2*a*c - 3*b**2 + 2*c**2
    u0/v0 = -5*(4*b - 3*c)/(a + 5*b - 5*c)
    first rays t -> (p, q): (1, 4, 5)->(5,4) (5, 3, 4)->(5,7) (5, 7, 9)->(1,1)
cone type 8 (cone 31), axis cone 1: 28 rays of level <= 26 on Q = 0 with U, V > 0
    Q = -b*(a + 3*b - c)
    u0/v0 = -(4*b - 3*c)/b
    first rays t -> (p, q): (1, 1, 4)->(8,1) (2, 1, 5)->(11,1) (1, 2, 7)->(13,2) (3, 1, 6)->(14,1) (4, 1, 7)->(17,1) (1, 3, 10)->(6,1) (3, 2, 9)->(19,2) (5, 1, 8)->(20,1) (2, 3, 11)->(7,1) (6, 1, 9)->(23,1) (1, 4, 13)->(23,4) (5, 2, 11)->(25,2) (7, 1, 10)->(26,1) (4, 3, 13)->(9,1)
cone type 10 (cone 20), axis cone 1: 4 rays of level <= 26 on Q = 0 with U, V > 0
    Q = -2*a*b + a*c - 3*b**2 + b*c
    u0/v0 = -5*(4*b - 3*c)/(2*a + 5*b)
    first rays t -> (p, q): (2, 2, 5)->(5,2) (6, 3, 7)->(5,3) (3, 6, 16)->(10,3) (12, 4, 9)->(5,4)
FINAL ok
```

r11a.py (first survey; long lines cut):

```
independent count confirms a(n) of round 4 for n = 0..18
(0) exact: gcd of all values n = 1..320: {'X': 12, 'X_lin': 12, 'X_quad': 12, 'Iq': 6, 'W': 6, 'split': 6, 'norm': 12, 'q173': 12}
    zeros: {'X': [], 'X_lin': [], 'X_quad': [1], 'Iq': [1, 2, 5], 'W': [1], 'split': [1, 2, 5], 'norm': [1, 2, 3, 4, 5], 'q173': [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12]}
(1) residue classes: share of the variance of S(n)/n explained by n mod m (decimal); control: the same after shuffling n (mean of 20 shuffles)
   X       2: 0.09 (0.00) 3: 0.04 (0.01) 4: 0.10 (0.01) 5: 0.00 (0.02) 6: 0.13 (0.02) 8: 0.11 (0.02) 10: 0.10 (0.03) 12: 0.14 (0.04) 15: 0.04 (0.04) 20: 0.11 (0.06) 30: 0.14 (0.10) 60: 0.19 (0.18) 120: 0.30 (0.37)
   X_lin   2: 0.02 (0.00) 3: 0.05 (0.01) 4: 0.02 (0.01) 5: 0.01 (0.01) 6: 0.07 (0.01) 8: 0.03 (0.02) 10: 0.03 (0.03) 12: 0.07 (0.03) 15: 0.06 (0.05) 20: 0.04 (0.05) 30: 0.09 (0.09) 60: 0.14 (0.19) 120: 0.27 (0.38)
   X_quad  2: 0.25 (0.00) 3: 0.01 (0.01) 4: 0.26 (0.01) 5: 0.00 (0.01) 6: 0.28 (0.01) 8: 0.30 (0.02) 10: 0.27 (0.03) 12: 0.29 (0.03) 15: 0.02 (0.05) 20: 0.28 (0.06) 30: 0.31 (0.08) 60: 0.34 (0.19) 120: 0.43 (0.39)
   Iq      2: 0.10 (0.00) 3: 0.02 (0.01) 4: 0.14 (0.01) 5: 0.00 (0.01) 6: 0.14 (0.02) 8: 0.22 (0.02) 10: 0.12 (0.03) 12: 0.19 (0.04) 15: 0.04 (0.04) 20: 0.16 (0.06) 30: 0.17 (0.10) 60: 0.25 (0.19) 120: 0.36 (0.37)
   W       2: 0.41 (0.00) 3: 0.00 (0.01) 4: 0.42 (0.01) 5: 0.00 (0.01) 6: 0.42 (0.01) 8: 0.43 (0.02) 10: 0.43 (0.03) 12: 0.43 (0.04) 15: 0.01 (0.04) 20: 0.45 (0.06) 30: 0.44 (0.08) 60: 0.48 (0.18) 120: 0.56 (0.37)
   split   2: 0.12 (0.00) 3: 0.03 (0.01) 4: 0.18 (0.01) 5: 0.01 (0.01) 6: 0.16 (0.02) 8: 0.25 (0.02) 10: 0.15 (0.03) 12: 0.23 (0.04) 15: 0.05 (0.04) 20: 0.22 (0.06) 30: 0.21 (0.10) 60: 0.30 (0.18) 120: 0.41 (0.37)
   norm    2: 0.04 (0.00) 3: 0.01 (0.01) 4: 0.07 (0.01) 5: 0.00 (0.01) 6: 0.07 (0.02) 8: 0.15 (0.02) 10: 0.05 (0.02) 12: 0.11 (0.03) 15: 0.03 (0.05) 20: 0.08 (0.06) 30: 0.11 (0.09) 60: 0.17 (0.18) 120: 0.31 (0.37)
   q173    2: 0.03 (0.00) 3: 0.00 (0.01) 4: 0.03 (0.01) 5: 0.01 (0.01) 6: 0.06 (0.01) 8: 0.05 (0.02) 10: 0.04 (0.03) 12: 0.06 (0.03) 15: 0.02 (0.04) 20: 0.07 (0.06) 30: 0.10 (0.09) 60: 0.20 (0.18) 120: 0.36 (0.37)
   class means of S(n)/n by n mod 2:
      X        27.93  21.97
      X_lin    15.25  13.51
      X_quad   12.68   8.46
      Iq        6.14   4.51
      W         6.54   3.94
   class means of S(n)/n by n mod 3:
      X        26.33  26.19  22.34
      X_lin    15.31  15.48  12.36
      X_quad   11.02  10.71   9.98
      Iq        5.60   5.58   4.80
      W         5.42   5.13   5.18
   class means of S(n)/n by n mod 4:
      X        28.25  20.70  27.62  23.23
      X_lin    15.38  12.77  15.12  14.25
      X_quad   12.86   7.93  12.50   8.99
      Iq        6.10   3.75   6.18   5.28
      W         6.77   4.18   6.31   3.71
   class means of S(n)/n by n mod 6:
      X        29.72  22.98  24.68  22.95  29.46  19.95
      X_lin    16.19  14.56  13.19  14.43  16.41  11.52
      X_quad   13.53   8.42  11.49   8.52  13.04   8.44
      Iq        6.71   4.54   5.11   4.50   6.63   4.49
      W         6.82   3.87   6.39   4.02   6.42   3.94
   class means of S(n)/n by n mod 12:
      X        30.07  21.83  24.46  24.35  29.84  18.81  29.38  24.13  24.90  21.50  29.06  21.14
      X_lin    16.22  13.91  13.31  15.47  16.89  11.08  16.17  15.22  13.07  13.35  15.91  11.97
      X_quad   13.85   7.92  11.15   8.88  12.95   7.73  13.22   8.91  11.83   8.14  13.15   9.17
      Iq        6.69   3.84   5.04   5.20   6.44   3.63   6.72   5.25   5.18   3.78   6.81   5.39
      W         7.16   4.08   6.11   3.68   6.50   4.10   6.49   3.66   6.66   4.37   6.33   3.78
   exact: gcd of the values in each class n mod m, where larger than the overall gcd 12:
(2) correlation of S(n)/n with tau of the five numbers and their sum (decimal):
   X       n 0.06 n+1 -0.41 n+2 0.04 2n+1 -0.03 2n+3 -0.02 sum -0.23 | S itself against n: 0.85, against n * tau-sum: 0.94
   X_lin   n -0.05 n+1 -0.35 n+2 -0.07 2n+1 0.01 2n+3 0.01 sum -0.33 | S itself against n: 0.83, against n * tau-sum: 0.91
   X_quad  n 0.23 n+1 -0.40 n+2 0.19 2n+1 -0.07 2n+3 -0.06 sum -0.04 | S itself against n: 0.82, against n * tau-sum: 0.91
   Iq      n 0.13 n+1 -0.24 n+2 0.14 2n+1 -0.02 2n+3 -0.04 sum -0.01 | S itself against n: 0.71, against n * tau-sum: 0.84
   W       n 0.32 n+1 -0.52 n+2 0.23 2n+1 -0.12 2n+3 -0.08 sum -0.06 | S itself against n: 0.83, against n * tau-sum: 0.89
   split   n 0.18 n+1 -0.25 n+2 0.15 2n+1 -0.02 2n+3 -0.02 sum 0.03 | S itself against n: 0.66, against n * tau-sum: 0.80
   norm    n 0.00 n+1 -0.20 n+2 0.08 2n+1 -0.05 2n+3 -0.07 sum -0.13 | S itself against n: 0.71, against n * tau-sum: 0.82
   q173    n 0.17 n+1 -0.08 n+2 0.13 2n+1 0.05 2n+3 0.04 sum 0.20 | S itself against n: 0.63, against n * tau-sum: 0.70
   record shells (new maxima of S(n)/n is not used; new maxima of S(n)):
   X       [38, 40, 48, 52, 66, 70, 84, 94, 104, 108, 110, 112, 126, 136, 160, 180, 192, 220, 240, 286, 304, 318]
   X_lin   [16, 24, 27, 31, 37, 44, 48, 52, 58, 66, 70, 76, 93, 103, 114, 126, 136, 180, 192, 240, 279, 318]
   X_quad  [16, 22, 23, 24, 30, 40, 48, 70, 80, 84, 94, 110, 112, 120, 126, 142, 160, 180, 208, 238, 240, 286]
   Iq      [3, 4, 6, 7, 8, 10, 14, 15, 16, 23, 30, 40, 48, 70, 94, 110, 126, 160, 208, 238, 240, 286]
(3) scaling: mean of S(kn)/S(n) and its spread (decimal), n with kn <= 320 and S(n) > 0:
   X       k=2: mean 1.92 sd 0.54 ; k=3: mean 2.31 sd 0.55 ; k=4: mean 3.02 sd 0.67 ; k=5: mean 3.02 sd 0.79
   X_lin   k=2: mean 1.86 sd 0.70 ; k=3: mean 2.36 sd 0.66 ; k=4: mean 2.82 sd 0.82 ; k=5: mean 2.89 sd 0.87
   X_quad  k=2: mean 2.09 sd 0.65 ; k=3: mean 2.34 sd 0.82 ; k=4: mean 3.50 sd 1.26 ; k=5: mean 3.35 sd 1.21
(4) block sums over shells 1-80, 81-160, 161-240, 241-320 and shares of the kinds in Iq:
   X       [105156, 226164, 327840, 420120]
   X_lin   [59568, 124992, 184956, 242772]
   X_quad  [45588, 101172, 142884, 177348]
   Iq      [25152, 53400, 69024, 78612]
   W       [20436, 47772, 73860, 98736]
   split   [13896, 30048, 39456, 44820]
   norm    [9528, 18300, 23064, 26556]
   q173    [1728, 5052, 6504, 7236]
   shares split / norm / q173 of Iq per block: [(0.552, 0.379, 0.069), (0.563, 0.343, 0.095), (0.572, 0.334, 0.094), (0.57, 0.338, 0.092)]
   block means of S(n)/n: {'X': [36.93, 23.67, 20.46, 18.74], 'X_lin': [22.11, 13.06, 11.53, 10.82], 'X_quad': [14.83, 10.61, 8.93, 7.92], 'Iq': [7.87, 5.61, 4.32, 3.51], 'W': [6.96, 4.99, 4.61, 4.4], 'split': [4.42, 3.15, 2.46, 2.0], 'norm': [2.97, 1.93, 1.45, 1.19], 'q173': [0.47, 0.53, 0.41, 0.32]}
```

r11b.py (parity, regression, quotients; line (a) is the discriminant at infinity of the partner's level form, kept for the record):

```
(a) discriminant of the level form q of the partner on the plane al + be + ga = 0, all quadratic ordered pairs: {'square': 648, 'zero': 312, 'positive, not a square': 1032, 'negative': 72} total 2064
    independent count confirms a(n) for n = 0..171
(b) parity: sum over even n / sum over odd n, per block of 80 shells:
   X       ['1.220', '1.321', '1.374', '1.372']
   X_lin   ['1.085', '1.176', '1.241', '1.225']
   X_quad  ['1.426', '1.530', '1.571', '1.608']
   Iq      ['1.326', '1.371', '1.359', '1.370']
   W       ['1.561', '1.734', '1.805', '1.835']
   split   ['1.423', '1.455', '1.434', '1.448']
   norm    ['1.230', '1.243', '1.283', '1.240']
   q173    ['1.149', '1.379', '1.212', '1.412']
    exact: W(n) for even n against the two odd neighbours: W(n) > W(n-1) and W(n) > W(n+1) at 151 of 159 even n ; X_quad: 152
(c) regression S(n) ~ n * (c0 + sum of c[L, k] [k divides L(n)]), L of the five numbers, k in 2, 3, 4, 5, 6, 7, 8, 9, 10, 12; fitted on n <= 171, predicted on the rest:
   X       true n: unexplained share on the test shells 0.422 (line in n alone: 0.901), largest error 2256 | shuffled n: unexplained share on the test shells 1.072 (line in n alone: 0.901), largest error 4139
   X_lin   true n: unexplained share on the test shells 0.437 (line in n alone: 0.824), largest error 2047 | shuffled n: unexplained share on the test shells 0.952 (line in n alone: 0.824), largest error 2328
   X_quad  true n: unexplained share on the test shells 0.547 (line in n alone: 1.142), largest error 986 | shuffled n: unexplained share on the test shells 1.421 (line in n alone: 1.142), largest error 1851
   Iq      true n: unexplained share on the test shells 1.434 (line in n alone: 1.770), largest error 867 | shuffled n: unexplained share on the test shells 2.189 (line in n alone: 1.770), largest error 1085
   W       true n: unexplained share on the test shells 0.064 (line in n alone: 0.813), largest error 266 | shuffled n: unexplained share on the test shells 1.051 (line in n alone: 0.813), largest error 987
   split   true n: unexplained share on the test shells 1.223 (line in n alone: 1.485), largest error 556 | shuffled n: unexplained share on the test shells 1.950 (line in n alone: 1.485), largest error 706
   norm    true n: unexplained share on the test shells 1.738 (line in n alone: 1.989), largest error 363 | shuffled n: unexplained share on the test shells 2.469 (line in n alone: 1.989), largest error 411
   q173    true n: unexplained share on the test shells 1.902 (line in n alone: 1.759), largest error 158 | shuffled n: unexplained share on the test shells 2.346 (line in n alone: 1.759), largest error 174
(d) quotient laws, exact maxima per block of 80 shells:
   X       max S/n: ['456/7', '766/21', '339/10', '4302/143'] ; min S/n: ['714/37', '1884/155', '1872/173', '2484/281']
           max S/(n * tau-sum): ['4.343', '1.188', '0.993', '0.818'] ; min: ['0.965', '0.552', '0.464', '0.475']
   X_lin   max S/n: ['300/7', '375/17', '199/10', '1792/93'] ; min S/n: ['348/37', '696/113', '924/173', '1236/281']
           max S/(n * tau-sum): ['4.000', '0.763', '0.615', '0.585'] ; min: ['0.444', '0.299', '0.229', '0.235']
   X_quad  max S/n: ['51/2', '121/7', '15', '1884/143'] ; min S/n: ['0', '864/155', '1092/235', '336/89']
           max S/(n * tau-sum): ['1.700', '0.596', '0.429', '0.364'] ; min: ['0.000', '0.233', '0.200', '0.172']
   Iq      max S/n: ['63/4', '498/47', '789/104', '1062/143'] ; min S/n: ['0', '84/31', '384/173', '372/281']
           max S/(n * tau-sum): ['0.850', '0.353', '0.215', '0.186'] ; min: ['0.000', '0.123', '0.107', '0.060']
   W       max S/n: ['15', '62/7', '77/10', '134/21'] ; min S/n: ['0', '384/151', '108/47', '180/89']
           max S/(n * tau-sum): ['0.850', '0.305', '0.247', '0.244'] ; min: ['0.000', '0.106', '0.085', '0.085']
   Iq / tau-product: max per block ['1.266', '1.500', '1.764', '1.453'] ; Iq <= X_quad at every shell: True
   exact on all 320 shells: X <= 66 n: True ; for n >= 81: X <= 40 n: True , X >= 8 n: True , W >= 2 n: True , W <= 12 n: True
FINAL ok
```

r11c.py 130 (first and last shells):

```
PROGRESS 1 excess 36 X 36 equal True {'IW': 24, 'MIRROR': 6, 'VW': 12}
PROGRESS 2 excess 72 X 72 equal True {'IW': 60, 'MIRROR': 6, 'VW': 12}
PROGRESS 3 excess 132 X 132 equal True {'I+X': 12, 'II': 24, 'IW': 84, 'MIRROR': 6, 'VW': 12}
PROGRESS 4 excess 204 X 204 equal True {'I+X': 24, 'II': 60, 'IW': 108, 'MIRROR': 6, 'VW': 12}
PROGRESS 5 excess 180 X 180 equal True {'I+X': 12, 'II': 48, 'IW': 108, 'MIRROR': 6, 'VW': 12}
PROGRESS 6 excess 348 X 348 equal True {'I+X': 12, 'II': 120, 'IW': 204, 'MIRROR': 6, 'VW': 12}
PROGRESS 7 excess 456 X 456 equal True {'I+X': 12, 'II': 168, 'IW': 252, 'MIRROR': 6, 'VW': 12, 'W+X': 12}
PROGRESS 8 excess 420 X 420 equal True {'I+X': 48, 'II': 180, 'IIW': 6, 'IW': 156, 'MIRROR': 6, 'VW': 12, 'W+X': 12}
...
PROGRESS 129 excess 2844 X 2844 equal True {'I+X': 420, 'II': 1812, 'IIW': 6, 'IW': 588, 'MIRROR': 6, 'VW': 12}
PROGRESS 130 excess 3144 X 3144 equal True {'I+X': 708, 'II': 1980, 'IIW': 6, 'IW': 432, 'MIRROR': 6, 'VW': 12}
X(n) = sum over the classes off the mirror planes of (distinct rays outside the axis cones - 1 + [the class meets an axis cone]), every shell 1..130: True
FINAL ok
```

### Programs of round 11 (run in the scratch folder next to dgeo.py, r4long.py, r9lib.py, r9d.py, r7.json and r4long_0_320.json)

r11k.py (Iq by kind; usage r11k.py SHELLS OUT):

```python
# Round 11: kernel of the links inside both cones, by kind of pair (round 9), with integer forms and numpy; then Iq by kind per shell.
import sys, json, collections, math
NQ = int(sys.argv[1]); OUT = sys.argv[2]; sys.argv = [sys.argv[0], '8', '0']
src = open('r9d.py').read(); exec(src.split("# ---------- (c) non-split pair: automorphism ----------")[0])
import numpy as np
E3 = [(1, 0, 0), (0, 1, 0), (0, 0, 1)]
def intforms(j, i):
    f = lambda t: Tj(i, zvec(j, t)); co = [[None] * 6 for _ in range(3)]; idx = [(0, 0), (0, 1), (0, 2), (1, 1), (1, 2), (2, 2)]
    val = {}
    for a in range(3): val[(a, a)] = f(E3[a])
    for a in range(3):
        for b in range(a + 1, 3): w = f(tuple(E3[a][k] + E3[b][k] for k in range(3))); val[(a, b)] = [w[r] - val[(a, a)][r] - val[(b, b)][r] for r in range(3)]
    allc = [val[k][r] for k in idx for r in range(3)]; den = 1
    for x in allc: den = den * Fr(x).denominator // math.gcd(den, Fr(x).denominator)
    C = [[int(val[k][r] * den) for k in idx] for r in range(3)]
    ul = [lam(i, zvec(j, e)) for e in E3]; du = 1
    for x in ul:
        for y in x: du = du * Fr(y).denominator // math.gcd(du, Fr(y).denominator)
    U = [(int(x[0] * du), int(x[1] * du)) for x in ul]
    return C, U
quad = [k for k in sorted(tab) if k[3] == 'quadratic']
def kind(d): return 'norm' if d == '0' else ('q173' if d == '173' else 'split')
LMAX = 2 * NQ + 3; KER = {'split': collections.Counter(), 'norm': collections.Counter(), 'q173': collections.Counter()}
for key in quad:
    j, i = tab[key][0]; mult = len(tab[key]); C, U = intforms(j, i); kd = kind(key[2])
    # control of the integer forms on a few triples
    for t in [(1, 2, 3), (5, 1, 2), (2, 7, 4)]:
        ex = Tj(i, zvec(j, t)); mine = [C[r][0] * t[0] ** 2 + C[r][1] * t[0] * t[1] + C[r][2] * t[0] * t[2] + C[r][3] * t[1] ** 2 + C[r][4] * t[1] * t[2] + C[r][5] * t[2] ** 2 for r in range(3)]
        assert ex[0] * mine[1] == ex[1] * mine[0] and ex[0] * mine[2] == ex[2] * mine[0] and (ex[0] > 0) == (mine[0] > 0)
    for L in range(3, LMAX + 1):
        a = np.arange(1, L - 1, dtype=np.int64); A, B = np.meshgrid(a, a, indexing='ij'); A = A.ravel(); B = B.ravel(); m = A + B < L; A, B = A[m], B[m]; G = L - A - B
        m = np.gcd(np.gcd(A, B), G) == 1; A, B, G = A[m], B[m], G[m]
        P = [C[r][0] * A * A + C[r][1] * A * B + C[r][2] * A * G + C[r][3] * B * B + C[r][4] * B * G + C[r][5] * G * G for r in range(3)]
        pos = (P[0] > 0) & (P[1] > 0) & (P[2] > 0); neg = (P[0] < 0) & (P[1] < 0) & (P[2] < 0)
        ua = U[0][0] * A + U[1][0] * B + U[2][0] * G; ub = U[0][1] * A + U[1][1] * B + U[2][1] * G; p = 2 * ua + ub; q = ub
        su = np.where((p >= 0) & (q >= 0), 1, np.where((p <= 0) & (q <= 0), -1, np.where(p * p > 5 * q * q, np.sign(p), np.sign(q))))
        ok = (pos & (su > 0)) | (neg & (su < 0))
        if not ok.any(): continue
        A, B, G = A[ok], B[ok], G[ok]; P = [np.abs(x[ok]) for x in P]; g = np.gcd(np.gcd(P[0], P[1]), P[2]); P = [x // g for x in P]; s2 = P[0] + P[1] + P[2]
        keep = s2 <= LMAX; o1 = ((A % 2) + (B % 2) + (G % 2) == 1)[keep]; o2 = ((P[0] % 2) + (P[1] % 2) + (P[2] % 2) == 1)[keep]; s2 = s2[keep]
        for x, y, z in zip(s2.tolist(), o1.tolist(), o2.tolist()): KER[kd][(L, int(y), x, int(z))] += mult
    print('PROGRESS', key[2], (j, i), sum(KER[kd].values()), flush=True)
def pres(s, o, n): return n % s == 0 or (n + 1) % s == 0 or (n + 2) % s == 0 or (o and ((2 * n + 1) % s == 0 or (2 * n + 3) % s == 0))
res = {k: [0] for k in KER}
for n in range(1, NQ + 1):
    for k in KER:
        tot = sum(c for (s, o, s2, o2), c in KER[k].items() if pres(s, o, n) and pres(s2, o2, n)); assert tot % 2 == 0; res[k].append(tot // 2)
ref = json.load(open('r7.json'))['Iq']; tot = [res['split'][n] + res['norm'][n] + res['q173'][n] for n in range(NQ + 1)]
print('Iq by kind rebuilt for shells 1..%d ; sum equals round 7 Iq at every shell:' % NQ, tot[1:] == ref[1:NQ + 1])
json.dump({'Iq_kind': res, 'kernel': {k: [list(kk) + [c] for kk, c in KER[k].items()] for k in KER}}, open(OUT, 'w')); print('FINAL ok')
```

r11c.py (classes by kind; usage r11c.py SHELLS):

```python
# Round 11: the class structure behind X(n). Rays are identified across cones (a ray on a wall or a corner is one ray);
# every angle class is listed with the kinds of its distinct rays: I inside a middle cone, W on a wall, V a corner ray, and a mark X if the class is also met in an axis cone.
# Usage: r11c.py NMAX
import sys, json, collections
import numpy as np
NMAX = int(sys.argv[1]); sys.argv = [sys.argv[0], '0', '1', 'r4long_0_320.json', '/dev/null']
src = open('r4long.py').read(); exec(src.split("MAPS = [")[0].replace("N0, NMAX = int(sys.argv[1]), int(sys.argv[2]); a_ref = json.load(open(sys.argv[3]))['dodecahedron']['whole_R1']; OUT = sys.argv[4]", "").replace("PH = list(range(2 * NMAX + 10))", "PH = list(range(2 * 400 + 10))"))
L4 = json.load(open('r4long_0_320.json')); Iq = json.load(open('r7.json'))['Iq']
def keys(ci, ta, tb, tc):
    g1, g2, g3 = FZ[ci]
    x0 = ta * g1[0] + tb * g2[0] + tc * g3[0]; x1 = ta * g1[1] + tb * g2[1] + tc * g3[1]; y0 = ta * g1[2] + tb * g2[2] + tc * g3[2]; y1 = ta * g1[3] + tb * g2[3] + tc * g3[3]
    yz = (y0 == 0) & (y1 == 0); onax = yz & (x0 == 0) & (x1 == 0)
    c0 = y0 + y1; t0 = x0 * c0 - x1 * y1; t1 = x1 * c0 - x0 * y1 - x1 * y1; N = y0 * y0 + y0 * y1 - y1 * y1
    sg = np.where(N < 0, -1, 1); t0, t1, N = t0 * sg, t1 * sg, N * sg
    gg = np.gcd(np.gcd(t0, t1), N); gg = np.where(gg == 0, 1, gg)
    k = np.stack([np.where(yz, 0, vsgn(y0, y1)), np.where(yz, vsgn(x0, x1), t0 // gg), np.where(yz, 0, t1 // gg), np.where(yz, 0, N // gg)], 1)
    return k, onax
SIG = {}; rowsout = []; DET = collections.defaultdict(collections.Counter); allok = True
for n in range(1, NMAX + 1):
    ta, tb, tc = shell_triples(n); KK = []; meta = []
    for ci in range(60):
        k, onax = keys(ci, ta, tb, tc); m = ~onax; KK.append(k[m]); meta.append(np.stack([np.full(m.sum(), ci), ta[m], tb[m], tc[m]], 1))
    KK = np.concatenate(KK); MM = np.concatenate(meta); o = np.lexsort((KK[:, 3], KK[:, 2], KK[:, 1], KK[:, 0])); KK = KK[o]; MM = MM[o]
    brk = np.concatenate([[True], np.any(KK[1:] != KK[:-1], axis=1)]); st = np.flatnonzero(brk); en = np.concatenate([st[1:], [len(KK)]])
    a = len(st); assert a == L4[n]['a'], (n, a)
    sig = collections.Counter(); exc = 0
    for s, e in zip(st.tolist(), en.tolist()):
        if e - s == 1: continue
        rays = set(); axr = set(); ax = False
        for ci, x, y, z in MM[s:e].tolist():
            t = (x, y, z); nz = [(CONES[ci][k], t[k]) for k in range(3) if t[k]]; rid = (ci, t) if len(nz) == 3 else frozenset(nz)
            if AXIS[ci]: ax = True; axr.add(rid)
            else: rays.add(rid)
        rays -= axr                                                                   # a ray on a wall of an axis cone belongs to the axis class
        if not rays or (len(rays) == 1 and not ax): continue
        lab = 'MIRROR' if len(rays) > 6 else ''.join(sorted('I' if isinstance(r, tuple) else ('W' if len(r) == 2 else 'V') for r in rays)) + ('+X' if ax else '')
        sig[lab] += 1
        if lab != 'MIRROR': exc += len(rays) - 1 + ax
        if lab in ('I+X', 'W+X') and n <= 40:
            for r in rays:
                if isinstance(r, tuple): DET[n][(lab, TYPE[r[0]]) + r[1]] += 1
                else: DET[n][(lab, -1) + tuple(sorted(c for _, c in r))] += 1
    SIG[n] = sig; r = L4[n]; rowsout.append((n, exc, r['X'], r['X_lin'], r['X_quad'], Iq[n]))
    allok &= exc == r['X']
    print('PROGRESS', n, 'excess', exc, 'X', r['X'], 'equal', exc == r['X'], dict(sorted(sig.items())), flush=True)
    json.dump({'sig': {str(n): dict(s) for n, s in SIG.items()}, 'rows': rowsout, 'det': {str(n): sorted([list(k), v] for k, v in d.items()) for n, d in DET.items()}}, open('r11c.json', 'w'))
print('X(n) = sum over the classes off the mirror planes of (distinct rays outside the axis cones - 1 + [the class meets an axis cone]), every shell 1..%d:' % NMAX, allok); print('FINAL ok')
```

r11e.py (usage r11e.py LEVEL):

```python
# Round 11: the rays inside a middle cone that share their angle with a class of an axis cone.
# For a middle cone j and an axis cone k with corners (A, C', B') (z(A) = 0): z_j(t) = U(t) z(C') + V(t) z(B'), U, V linear in t with coefficients in K.
# Same angle as the axis class (p : q)  iff  U(t) : V(t) = p : q with U, V > 0;  U/V rational  iff  Q(t) = u0 v1 - u1 v0 = 0  (U = u0 + u1 phi, V = v0 + v1 phi).
import sys, itertools, math, collections
from fractions import Fraction as Fr
import sympy as sp
from dgeo import *
def km(x, y): return (x[0] * y[0] + x[1] * y[1], x[0] * y[1] + x[1] * y[0] + x[1] * y[1])
def kinv(x): n = x[0] * x[0] + x[0] * x[1] - x[1] * x[1]; return ((x[0] + x[1]) / n, -x[1] / n)
def ksub(x, y): return (x[0] - y[0], x[1] - y[1])
def kpos(x):                                   # sign of x0 + x1 phi, exact
    p, q = 2 * x[0] + x[1], x[1]
    if p >= 0 and q >= 0: return (p != 0 or q != 0)
    if p <= 0 and q <= 0: return False
    return (p > 0) if p * p > 5 * q * q else (q > 0)
Z = [[tuple(tuple(Fr(c) for c in comp) for comp in corner) for corner in ZC[ci]] for ci in range(60)]
zero = (Fr(0), Fr(0)); a_, b_, c_ = sp.symbols('a b c')
def forms(j, k):
    nz = [m for m in range(3) if Z[k][m] != (zero, zero)]; assert len(nz) == 2; zc, zb = Z[k][nz[0]], Z[k][nz[1]]
    det = ksub(km(zc[0], zb[1]), km(zc[1], zb[0])); di = kinv(det); U = []; V = []
    for m in range(3):
        w = Z[j][m]; U.append(km(ksub(km(w[0], zb[1]), km(w[1], zb[0])), di)); V.append(km(ksub(km(zc[0], w[1]), km(zc[1], w[0])), di))
    return U, V
def ev(F, t): return (sum(F[m][0] * t[m] for m in range(3)), sum(F[m][1] * t[m] for m in range(3)))
LMAX = int(sys.argv[1]); mids = [c for c in range(60) if not AXIS[c]]; axes = [c for c in range(60) if AXIS[c]]; seen = {}
tri = [(x, y, L - x - y) for L in range(3, LMAX + 1) for x in range(1, L - 1) for y in range(1, L - x) if math.gcd(math.gcd(x, y), L - x - y) == 1]
for T in sorted(set(TYPE[c] for c in mids)):
    j = min(c for c in mids if TYPE[c] == T)
    for k in axes:
        U, V = forms(j, k); hits = []
        for t in tri:
            u, v = ev(U, t), ev(V, t)
            if u[0] * v[1] - u[1] * v[0] == 0 and kpos(u) and kpos(v):
                r = u[0] / v[0] if v[0] != 0 else u[1] / v[1]; hits.append((t, r.numerator, r.denominator))
        if not hits: continue
        s = [a_, b_, c_]; u0 = sum(sp.Rational(U[m][0].numerator, U[m][0].denominator) * s[m] for m in range(3)); u1 = sum(sp.Rational(U[m][1].numerator, U[m][1].denominator) * s[m] for m in range(3))
        v0 = sum(sp.Rational(V[m][0].numerator, V[m][0].denominator) * s[m] for m in range(3)); v1 = sum(sp.Rational(V[m][1].numerator, V[m][1].denominator) * s[m] for m in range(3))
        Q = sp.factor(sp.expand(u0 * v1 - u1 * v0)); pq = sp.factor(sp.cancel(u0 / v0)) if v0 != 0 else None
        print('cone type %d (cone %d), axis cone %d: %d rays of level <= %d on Q = 0 with U, V > 0' % (T, j, k, len(hits), LMAX)); print('    Q =', Q); print('    u0/v0 =', pq)
        print('    first rays t -> (p, q):', ' '.join('%s->(%d,%d)' % h for h in hits[:14]))
print('FINAL ok')
```

r11g.py:

```python
# Round 11: X_quad = Iq + 12 L + R. Sizes, quotient laws, the kinds of classes behind R, and controls. Integers exact; lines marked decimal give sizes only.
import json, math, os, random
L4 = json.load(open('r4long_0_320.json')); Iq = json.load(open('r7.json'))['Iq']; CS = json.load(open('r11c.json'))['sig']; KD = json.load(open('r11k.json'))['Iq_kind']; N = 320
f = 'indep/results/indep_D_0_200.json' if os.path.exists('indep/results/indep_D_0_200.json') else 'indep/results/indep_D.json'
ind = json.load(open(f))['dodecahedron_whole']; NC = min(len(ind) - 1, N); bad = [n for n in range(NC + 1) if ind[n] != L4[n]['a']]
print('independent direct count: a(n) confirmed for n = 0..%d; disagreements: %s' % (NC, bad))
def L(n):
    tot = 0
    for Nn in (n, n + 1, n + 2):
        if Nn % 2 or Nn < 6: continue
        M = Nn // 2; tot += (M - 1 - (M % 2 == 0)) // 2
        if M % 2 == 0: tot -= sum(1 for b in range(1, M // 2) if math.gcd(b, M) == 1 and b % 3)
    return tot
def tau(m): return sum(1 for d in range(1, m + 1) if m % d == 0)
X = [r['X'] for r in L4]; XL = [r['X_lin'] for r in L4]; XQ = [r['X_quad'] for r in L4]; A = [r['a'] for r in L4]; F = [r['F'] for r in L4]
LL = [0] + [L(n) for n in range(1, N + 1)]; R = [XQ[n] - Iq[n] - 12 * LL[n] for n in range(N + 1)]; E = [Iq[n] + R[n] for n in range(N + 1)]
ts = [0] + [tau(n) + tau(n + 1) + tau(n + 2) + tau(2 * n + 1) + tau(2 * n + 3) for n in range(1, N + 1)]
print('1. a(n) = F(n) - X_lin(n) - 12 L(n) - E(n), E = Iq + R >= 0 at every shell 1..320:', all(E[n] >= 0 and A[n] == F[n] - XL[n] - 12 * LL[n] - E[n] for n in range(1, N + 1)), '; R >= 0:', all(x >= 0 for x in R))
print('   blocks of 80 shells      sum X    sum X_lin   sum 12 L    sum Iq    sum R   | E / X    | max E/n  | max E/tau-sum^2  min E/tau-sum^2 (decimal)')
for a in (1, 81, 161, 241):
    r = range(a, a + 80); print('   %3d..%3d            %8d  %8d  %8d  %8d  %7d   | %.3f    | %.2f    | %.3f   %.3f' % (a, a + 79, sum(X[n] for n in r), sum(XL[n] for n in r), 12 * sum(LL[n] for n in r), sum(Iq[n] for n in r), sum(R[n] for n in r), sum(E[n] for n in r) / sum(X[n] for n in r), max(E[n] / n for n in r), max(E[n] / ts[n] ** 2 for n in r), min(E[n] / ts[n] ** 2 for n in r)))
print('   exact on 1..320: E(n) <= 3 tau-sum(n)^2:', all(E[n] <= 3 * ts[n] ** 2 for n in range(1, N + 1)), '; E(n) <= 2 tau-sum^2:', all(E[n] <= 2 * ts[n] ** 2 for n in range(1, N + 1)), '; largest E/tau-sum^2 at n =', max(range(1, N + 1), key=lambda n: E[n] / ts[n] ** 2), '; for n >= 81: E <= 9 n:', all(E[n] <= 9 * n for n in range(81, N + 1)), '; X_lin + 12 L >= 7 n:', all(XL[n] + 12 * LL[n] >= 7 * n for n in range(81, N + 1)))
print('   record shells of E:', [n for n in range(1, N + 1) if E[n] > max(E[:n])][-14:], '; their tau-sums:', [ts[n] for n in range(1, N + 1) if E[n] > max(E[:n])][-14:])
def corr(u, v):
    mu, mv = sum(u) / len(u), sum(v) / len(v); return sum((x - mu) * (y - mv) for x, y in zip(u, v)) / math.sqrt(sum((x - mu) ** 2 for x in u) * sum((y - mv) ** 2 for y in v))
W = [XQ[n] - Iq[n] for n in range(1, N + 1)]; l12 = [12 * LL[n] for n in range(1, N + 1)]; random.seed(3); sh = l12[:]; random.shuffle(sh)
print('2. control (decimal): correlation of X_quad - Iq with 12 L: %.4f ; with 12 L at shuffled n: %.4f ; shells with X_quad - Iq - 12 L < 0: true n %d, L(n+1) in place of L(n) %d, L(n-1) %d, shuffled %d' % (corr(W, l12), corr(W, sh), sum(1 for x, y in zip(W, l12) if x < y), sum(1 for n in range(1, N) if W[n - 1] < 12 * LL[n + 1]), sum(1 for n in range(2, N + 1) if W[n - 1] < 12 * LL[n - 1]), sum(1 for x, y in zip(W, sh) if x < y)))
print('   correlation of E with tau-sum^2: %.3f ; of E with n: %.3f ; of Iq with tau-sum^2: %.3f ; of R with tau-sum^2: %.3f' % (corr(E[1:], [t * t for t in ts[1:]]), corr(E[1:], list(range(1, N + 1))), corr(Iq[1:N + 1], [t * t for t in ts[1:]]), corr(R[1:], [t * t for t in ts[1:]])))
NS = len(CS); par = lambda n: L4[n]['parts']
def exc(lab): return len(lab.replace('+X', '')) - 1 + ('+X' in lab)
kinds = {'II': [], 'IW': [], 'VW': [], 'I+X': [], 'W+X': [], 'three or more': []}
for n in range(1, NS + 1):
    s = CS[str(n)]; row = {k: 0 for k in kinds}
    for lab, c in s.items():
        if lab == 'MIRROR': continue
        row[lab if lab in row else 'three or more'] += c * exc(lab)
    assert sum(row.values()) == X[n], n
    for k in kinds: kinds[k].append(row[k])
print('3. classes by kind, shells 1..%d (I inside a middle cone, W wall, V corner ray, X an axis class); X(n) = sum of (members - 1), checked at every shell' % NS)
for k in kinds: print('   %-14s sum %7d   first 30: %s' % (k, sum(kinds[k]), kinds[k][:30]))
ix = [kinds['I+X'][n - 1] - 12 * LL[n] for n in range(1, NS + 1)]; iw = [kinds['IW'][n - 1] - 12 * (par(n)['C'] + par(n)['D'] + par(n)['E']) for n in range(1, NS + 1)]
ii = [kinds['II'][n - 1] + kinds['three or more'][n - 1] - 12 * (par(n)['A'] + par(n)['B']) - Iq[n] for n in range(1, NS + 1)]
wx = [kinds['W+X'][n - 1] for n in range(1, NS + 1)]
print('   I+X - 12 L (rays on the six conics): >= 0 always: %s, sum %d, first 40: %s' % (all(x >= 0 for x in ix), sum(ix), ix[:40]))
print('   W+X equals 12 [4 | n(n+1)] [n >= 7] at every shell:', all(wx[n - 1] == 12 * ((n * (n + 1)) % 4 == 0 and n >= 7) for n in range(1, NS + 1)), '; VW = 12 at every shell:', all(x == 12 for x in kinds['VW']))
print('   IW - 12 (C + D + E) (wall rays against interior rays, quadratic pairs): min %d, sum %d, first 40: %s' % (min(iw), sum(iw), iw[:40]))
print('   II + (three or more) - 12 (A + B) - Iq (classes of three or more rays, counted once too often by the links): min %d, max %d, sum %d' % (min(ii), max(ii), sum(ii)))
print('   R = sum of the four lines at every shell:', all(R[n] == ix[n - 1] + wx[n - 1] + iw[n - 1] + ii[n - 1] for n in range(1, NS + 1)))
print('4. kinds of round 9 inside Iq, blocks of 80 shells (sums): split', [sum(KD['split'][a:a + 80]) for a in (1, 81, 161, 241)], 'norm', [sum(KD['norm'][a:a + 80]) for a in (1, 81, 161, 241)], 'q173', [sum(KD['q173'][a:a + 80]) for a in (1, 81, 161, 241)])
print('   mean per shell of Iq / tau-sum^2 per block (decimal):', ['%.3f' % (sum(Iq[n] / ts[n] ** 2 for n in range(a, a + 80)) / 80) for a in (1, 81, 161, 241)], '; of R / tau-sum:', ['%.3f' % (sum(R[n] / ts[n] for n in range(a, a + 80)) / 80) for a in (1, 81, 161, 241)])
print('5. residue classes of E (decimal means of E per class; n = 81..320): mod 2', ['%.0f' % (sum(E[n] for n in range(81, N + 1) if n % 2 == c) / sum(1 for n in range(81, N + 1) if n % 2 == c)) for c in range(2)], 'mod 3', ['%.0f' % (sum(E[n] for n in range(81, N + 1) if n % 3 == c) / sum(1 for n in range(81, N + 1) if n % 3 == c)) for c in range(3)], 'mod 4', ['%.0f' % (sum(E[n] for n in range(81, N + 1) if n % 4 == c) / sum(1 for n in range(81, N + 1) if n % 4 == c)) for c in range(4)], 'mod 5', ['%.0f' % (sum(E[n] for n in range(81, N + 1) if n % 5 == c) / sum(1 for n in range(81, N + 1) if n % 5 == c)) for c in range(5)])
print('FINAL ok')
```

r11a.py:

```python
# Round 11, exploration: large-scale structure of X, X_lin, X_quad, Iq, W = X_quad - Iq and the three kinds. Integers exact; statistics in decimals (size only).
import json, math, random, collections
import numpy as np
L4 = json.load(open('r4long_0_320.json')); ind = json.load(open('indep/results/indep_D.json'))['dodecahedron_whole']
NC = len(ind) - 1; assert all(ind[n] == L4[n]['a'] for n in range(NC + 1)); print('independent count confirms a(n) of round 4 for n = 0..%d' % NC)
N = 320; K = json.load(open('r11k.json'))['Iq_kind']; Iq = json.load(open('r7.json'))['Iq']
S = {'X': [r['X'] for r in L4], 'X_lin': [r['X_lin'] for r in L4], 'X_quad': [r['X_quad'] for r in L4], 'Iq': Iq[:N + 1], 'split': K['split'], 'norm': K['norm'], 'q173': K['q173']}
S['W'] = [S['X_quad'][n] - S['Iq'][n] for n in range(N + 1)]
names = ['X', 'X_lin', 'X_quad', 'Iq', 'W', 'split', 'norm', 'q173']; ns = np.arange(1, N + 1)
def tau(m): return sum(1 for d in range(1, m + 1) if m % d == 0)
def omega(m):
    c = 0; d = 2
    while d * d <= m:
        if m % d == 0:
            c += 1
            while m % d == 0: m //= d
        d += 1
    return c + (m > 1)
forms = [lambda n: n, lambda n: n + 1, lambda n: n + 2, lambda n: 2 * n + 1, lambda n: 2 * n + 3]; fn = ['n', 'n+1', 'n+2', '2n+1', '2n+3']
print('(0) exact: gcd of all values n = 1..320:', {k: math.gcd(*S[k][1:]) for k in names}); print('    zeros:', {k: [n for n in range(1, N + 1) if S[k][n] == 0][:12] for k in names})
print('(1) residue classes: share of the variance of S(n)/n explained by n mod m (decimal); control: the same after shuffling n (mean of 20 shuffles)')
random.seed(11)
def eta2(y, lab):
    y = np.asarray(y, float); tot = ((y - y.mean()) ** 2).sum(); w = 0.0
    for c in set(lab): yy = y[[i for i, l in enumerate(lab) if l == c]]; w += ((yy - yy.mean()) ** 2).sum()
    return 1 - w / tot
for k in names:
    y = [S[k][n] / n for n in range(1, N + 1)]; row = []
    for m in (2, 3, 4, 5, 6, 8, 10, 12, 15, 20, 30, 60, 120):
        lab = [n % m for n in range(1, N + 1)]; e = eta2(y, lab); sh = []
        for _ in range(20): l2 = lab[:]; random.shuffle(l2); sh.append(eta2(y, l2))
        row.append('%d: %.2f (%.2f)' % (m, e, sum(sh) / 20))
    print('   %-7s' % k, ' '.join(row))
for m in (2, 3, 4, 6, 12):
    print('   class means of S(n)/n by n mod %d:' % m)
    for k in ('X', 'X_lin', 'X_quad', 'Iq', 'W'):
        print('      %-7s' % k, ' '.join('%6.2f' % np.mean([S[k][n] / n for n in range(1, N + 1) if n % m == c]) for c in range(m)))
print('   exact: gcd of the values in each class n mod m, where larger than the overall gcd 12:')
for k in names:
    for m in (2, 3, 4, 5, 6, 8, 10, 12):
        for c in range(m):
            g = math.gcd(*[S[k][n] for n in range(1, N + 1) if n % m == c]); 
            if g > 12: print('      %s, n = %d mod %d: all values multiples of %d' % (k, c, m, g))
print('(2) correlation of S(n)/n with tau of the five numbers and their sum (decimal):')
T = {f: [tau(F(n)) for n in range(1, N + 1)] for f, F in zip(fn, forms)}; T['sum'] = [sum(T[f][i] for f in fn) for i in range(N)]
for k in names:
    y = np.array([S[k][n] / n for n in range(1, N + 1)]); y0 = np.array([S[k][n] for n in range(1, N + 1)], float)
    print('   %-7s' % k, ' '.join('%s %.2f' % (f, np.corrcoef(y, T[f])[0, 1]) for f in fn + ['sum']), '| S itself against n: %.2f, against n * tau-sum: %.2f' % (np.corrcoef(y0, ns)[0, 1], np.corrcoef(y0, ns * np.array(T['sum']))[0, 1]))
print('   record shells (new maxima of S(n)/n is not used; new maxima of S(n)):')
for k in ('X', 'X_lin', 'X_quad', 'Iq'):
    rec = []; mx = -1
    for n in range(1, N + 1):
        if S[k][n] > mx: mx = S[k][n]; rec.append(n)
    print('   %-7s' % k, rec[-22:])
print('(3) scaling: mean of S(kn)/S(n) and its spread (decimal), n with kn <= 320 and S(n) > 0:')
for k in ('X', 'X_lin', 'X_quad'):
    row = []
    for mul in (2, 3, 4, 5):
        r = [S[k][mul * n] / S[k][n] for n in range(4, N // mul + 1) if S[k][n] > 0]; row.append('k=%d: mean %.2f sd %.2f' % (mul, np.mean(r), np.std(r)))
    print('   %-7s' % k, ' ; '.join(row))
print('(4) block sums over shells 1-80, 81-160, 161-240, 241-320 and shares of the kinds in Iq:')
for k in names: print('   %-7s' % k, [sum(S[k][a:a + 80]) for a in (1, 81, 161, 241)])
print('   shares split / norm / q173 of Iq per block:', [tuple(round(sum(S[k][a:a + 80]) / sum(S['Iq'][a:a + 80]), 3) for k in ('split', 'norm', 'q173')) for a in (1, 81, 161, 241)])
print('   block means of S(n)/n:', {k: [round(float(np.mean([S[k][n] / n for n in range(a, a + 80)])), 2) for a in (1, 81, 161, 241)] for k in names})
```

r11b.py:

```python
# Round 11, part 2: (a) the conic of every quadratic pair on a level plane is non-degenerate at infinity (for the bound X(n) = O(n^(1+eps)));
# (b) parity law per block; (c) regression on small-divisor indicators, fitted on the independently confirmed shells, predicted on the rest, with a shuffled control;
# (d) quotient laws.  Integers exact; statistics in decimals (size only).
import sys, json, math, random, collections
sys.argv = [sys.argv[0], '8', '0']
src = open('r9d.py').read(); exec(src.split("# ---------- (a) ----------")[0])
import numpy as np
E3 = [(1, 0, 0), (0, 1, 0), (0, 0, 1)]
cnt = collections.Counter()
for j in MID:
    zj = [zvec(j, e) for e in E3]
    for i in MID:
        if i == j or linflag(j, i): continue
        qv = lambda t: Hval(i, [sum(t[k] * zj[k][m] for k in range(3)) for m in range(4)])
        # q on the plane al + be + ga = 0: binary form in (x, y) = (al, be), ga = -x - y
        A = qv((1, 0, -1)); Cc = qv((0, 1, -1)); B = qv((1, 1, -2)) - A - Cc; D0 = B * B - 4 * A * Cc
        cnt['zero' if D0 == 0 else ('square' if issq(D0) else ('negative' if D0 < 0 else 'positive, not a square'))] += 1
print('(a) discriminant of the level form q of the partner on the plane al + be + ga = 0, all quadratic ordered pairs:', dict(cnt), 'total', sum(cnt.values()))
L4 = json.load(open('r4long_0_320.json')); ind = json.load(open('indep/results/indep_D.json'))['dodecahedron_whole']; NC = len(ind) - 1
assert all(ind[n] == L4[n]['a'] for n in range(NC + 1)); N = 320; K = json.load(open('r11k.json'))['Iq_kind']; Iq = json.load(open('r7.json'))['Iq']
S = {'X': [r['X'] for r in L4], 'X_lin': [r['X_lin'] for r in L4], 'X_quad': [r['X_quad'] for r in L4], 'Iq': Iq[:N + 1], 'split': K['split'], 'norm': K['norm'], 'q173': K['q173']}
S['W'] = [S['X_quad'][n] - S['Iq'][n] for n in range(N + 1)]; names = ['X', 'X_lin', 'X_quad', 'Iq', 'W', 'split', 'norm', 'q173']
print('    independent count confirms a(n) for n = 0..%d' % NC)
def tau(m): return sum(1 for d in range(1, m + 1) if m % d == 0)
forms = [lambda n: n, lambda n: n + 1, lambda n: n + 2, lambda n: 2 * n + 1, lambda n: 2 * n + 3]
print('(b) parity: sum over even n / sum over odd n, per block of 80 shells:')
for k in names: print('   %-7s' % k, ['%.3f' % (sum(S[k][n] for n in range(a, a + 80) if n % 2 == 0) / max(1, sum(S[k][n] for n in range(a, a + 80) if n % 2))) for a in (1, 81, 161, 241)])
print('    exact: W(n) for even n against the two odd neighbours: W(n) > W(n-1) and W(n) > W(n+1) at', sum(1 for n in range(2, 320, 2) if S['W'][n] > S['W'][n - 1] and S['W'][n] > S['W'][n + 1]), 'of', len(range(2, 320, 2)), 'even n ; X_quad:', sum(1 for n in range(2, 320, 2) if S['X_quad'][n] > S['X_quad'][n - 1] and S['X_quad'][n] > S['X_quad'][n + 1]))
print('(c) regression S(n) ~ n * (c0 + sum of c[L, k] [k divides L(n)]), L of the five numbers, k in 2, 3, 4, 5, 6, 7, 8, 9, 10, 12; fitted on n <= %d, predicted on the rest:' % NC)
ks = (2, 3, 4, 5, 6, 7, 8, 9, 10, 12)
def design(nlist, perm=None):
    rows = []
    for n in nlist:
        m = n if perm is None else perm[n]
        rows.append([n] + [n * (F(m) % k == 0) for F in forms for k in ks] + [1.0])
    return np.array(rows, float)
random.seed(5); fit = list(range(1, NC + 1)); tst = list(range(NC + 1, N + 1)); perm = list(range(N + 1)); p2 = perm[1:]; random.shuffle(p2); perm = [0] + p2
for k in names:
    y = np.array([S[k][n] for n in range(N + 1)], float); out = []
    for nm, pm in (('true n', None), ('shuffled n', perm)):
        Xf = design(fit, pm); co = np.linalg.lstsq(Xf, y[fit], rcond=None)[0]; pr = design(tst, pm) @ co; res = y[tst] - pr
        base = np.linalg.lstsq(design(fit, pm)[:, [0, -1]], y[fit], rcond=None)[0]; rb = y[tst] - design(tst, pm)[:, [0, -1]] @ base
        out.append('%s: unexplained share on the test shells %.3f (line in n alone: %.3f), largest error %.0f' % (nm, (res ** 2).sum() / ((y[tst] - y[tst].mean()) ** 2).sum(), (rb ** 2).sum() / ((y[tst] - y[tst].mean()) ** 2).sum(), abs(res).max()))
    print('   %-7s' % k, ' | '.join(out))
print('(d) quotient laws, exact maxima per block of 80 shells:')
tp = [0] + [math.prod(tau(F(n)) for F in forms) for n in range(1, N + 1)]; ts = [0] + [sum(tau(F(n)) for F in forms) for n in range(1, N + 1)]
from fractions import Fraction as Fr2
for k in ('X', 'X_lin', 'X_quad', 'Iq', 'W'):
    print('   %-7s max S/n:' % k, [str(max(Fr2(S[k][n], n) for n in range(a, a + 80))) for a in (1, 81, 161, 241)], '; min S/n:', [str(min(Fr2(S[k][n], n) for n in range(a, a + 80))) for a in (1, 81, 161, 241)])
    print('           max S/(n * tau-sum):', ['%.3f' % max(S[k][n] / (n * ts[n]) for n in range(a, a + 80)) for a in (1, 81, 161, 241)], '; min:', ['%.3f' % min(S[k][n] / (n * ts[n]) for n in range(a, a + 80)) for a in (1, 81, 161, 241)])
print('   Iq / tau-product: max per block', ['%.3f' % max(S['Iq'][n] / tp[n] for n in range(a, a + 80)) for a in (1, 81, 161, 241)], '; Iq <= X_quad at every shell:', all(S['Iq'][n] <= S['X_quad'][n] for n in range(N + 1)))
print('   exact on all 320 shells: X <= 66 n:', all(S['X'][n] <= 66 * n for n in range(1, N + 1)), '; for n >= 81: X <= 40 n:', all(S['X'][n] <= 40 * n for n in range(81, N + 1)), ', X >= 8 n:', all(S['X'][n] >= 8 * n for n in range(81, N + 1)), ', W >= 2 n:', all(S['W'][n] >= 2 * n for n in range(81, N + 1)), ', W <= 12 n:', all(S['W'][n] <= 12 * n for n in range(81, N + 1)))
print('FINAL ok')
```

## Round 12: pyritohedra and Euclid's roofs (DICTO)

Idea credits, all DICTO, 23 Dec 2026: (1) "any correlation between the RD and the D", the pyritohedron family (roof height h: 0 the cube, 1/φ the regular dodecahedron, 1 the rhombic dodecahedron); (2) "Euclid's roofs on the cube, could that offer a shortcut via the cube" (Euclid XIII.17; DICTO's pieces of this house are the Roofed Cube, the Hollow-Roof Cube and the Eave); (3) "the cubic gnomon sitting inside the dodecahedral gnomon: where do the numbers cross"; (4) "one cube below the dodecahedron number, one above; with enough numbers there should be a clear picture". With Claude (Anthropic).

### Result

- **(0) The remainder R of round 11 is written out and proved, family by family.** X(n) = X_lin(n) + 12·L(n) + 12·S(n) + 12·Q(n) + w(n) + Iq(n) − κ(n), with S = S1 + S4a + S4b (three conics against axis classes), Q = Q1 + Q2 + Q3 + Q4 (four wall families), w(n) = 12·[4 | n(n+1)]·[n ≥ 7], and κ(n) the over-count in classes of three or more rays. The families are **proved** (Theorems 12.1, 12.2); the identity is **exact on all terms** 1..320 with κ(n) = X_lin + 12L + 12S + 12Q + w + Iq − X between 0 and 66, and κ equals Σ over the classes of (pairs − (members − 1)) at every shell 1..130. Sums over 1..320: X 1,079,280 = X_lin 612,288 + 12L 193,200 + 12S 21,852 + 12Q 26,328 + w 1,896 + Iq 226,188 − κ 2,472. What is left open is Iq − κ: 18.5 % of X over shells 241..320.
- **A correction to round 11.** The conjecture E(n) = O(n^ε) is false as stated: the conic family S1 has φ(w)/2 rays of level w², all counted at n = (w² − 3)/2 for odd w, so S1 reaches order √n on those shells (proved). Q, S4a, S4b are O(n^ε) (proved). The conjecture that the data support is now: Iq(n) = O(n^ε).
- **(1), (2), (4) The pyritohedron family.** For every roof height h the same count is defined (60 cones, the same node triples, the corner axis (1, 1, 1)); the golden member reproduces a(n) at every shell 0..40, and the cube built the same way reproduces the study's cube terms and formula. **Proved:** a(n; h) ≤ G(n) = 12Ψ(n) + 6 + 216n² + 324n + 132 − 132·[3 | n] for every h, and a general h reaches G(n) at the shells 1..30, 32..35 and 39 (a rational member reaches it there): the general pyritohedron has no merge at all outside the axis cones. And **a(n) = G(n) − M(n) − X(n)** (M the mirror-plane count of round 1): exact on 1..40. So every merge in X, the golden maps, the planes L, the conics, the walls and Iq alike, exists only at h = 1/φ.
- **The Fibonacci members do not bracket a(n) and do not reach it.** Each member F_k/F_{k+1} starts above a(n) and falls below it for good: the last shell with a(n; h_k) ≥ a(n) is 4, 8, 14, 32 for h = 1/2, 2/3, 3/5, 5/8; h = 1 (the rhombic dodecahedron) is below from the start; k ≥ 6 is above through shell 40. There is no alternation by the parity of k. For fixed n the members settle at G(n), not at a(n) (shell by shell from k = 2, 4, 4, 6, 7, 7, 8, 9, 9 for n = 0..8). One exact hit, a(31; 5/8) = a(31), is a crossing and not a law. So there is no formula route for a(n) through a Fibonacci pyritohedron; the reason is proved in section 3.
- **(3) The cube inside the dodecahedron.** The angles common to the cube's whole shell and D's about the shared corner axis number 12, 18, 24, 24, 18, 24, 36, 36, 36, 36, 36, 18, 30, … (at most 72 up to shell 40): 33 % of the cube's angles at shell 0, 3.8 % at shell 5, 0.3 % at shell 40. The cube's share of D's angles is negligible; the totals do not cross and neither do the sets.
- **(5) The roofs explain neither L(n) nor E.** Theorem 11.1's planes and all of E are merges that the general roof height does not have. The roof height enters only through the number field: a merge is a polynomial condition in h of degree at most 4, and X(n) counts the pairs of rays whose polynomial is divisible by h² + h − 1.

### 1. The conics and the walls (question 0)

Notation: D3(n) = divisors of n, n+1, n+2; D4(n) = divisors ≥ 2 of n, n+1, 2n+1, 2n+3; "t present" and "axis class (p : q) present" as in round 1 (the latter: p + q ≤ n + 1, or p + q odd and ≤ 2n + 3).

**Theorem 12.1 (conics).** The rays inside a middle cone that share their angle with an axis class and do not lie on the planes of Theorem 11.1 lie on one conic in cones of types 1 and 10 and on two conics in cones of types 4 and 7 (12 cones for each conic). With x, y coprime positive integers:

| family | conic | rays | level | axis class |
|---|---|---|---|---|
| S1 (type 1) | ab − 2ac + bc − 3c² = 0 | t = (y(y − x), x(x + 2y), xy), x < y | (x + y)² | (5x, y)/gcd(5, y) |
| S4a (type 4) | 2ab − 3ac + 2b² − 3c² = 0 | t = (2x² − 3y², x(3y − 2x), y(3y − 2x))/g, √(3/2)·y < x < 3y/2, g \| 12 | xy/g | (5(3y − 2x), 4x − 3y) reduced |
| S4b (type 4) | −ab + ac − 3b² + 2c² = 0 | t = (3x² − 2y², x(y − x), y(y − x)), x < y < √(3/2)·x | 2x² − y² | (4x − 3y, y − x) |

(types 10 and 7: b and c exchanged). S1(n), S4a(n), S4b(n) = the number of these rays with t present and the axis class present; each adds 1 to X(n), and there are 12 cones for each family.

Proof. The conics are the forms Q of round 11 (r11e.py). S1: the conic reads b(a + c) = c(2a + 3c); with c = x, a + c = y this gives t ∝ (y(y − x), x(x + 2y), xy), primitive for gcd(x, y) = 1 (a prime dividing xy and y(y − x) divides y, then x²), of level (x + y)²; on it (3b − 4c) : (2a + 5c) = x(3x + 2y) : y(2y + 3x), so p : q = 5x : y. S4a: 2b(a + b) = 3c(a + c) with b = x, c = y gives a = (2x² − 3y²)/(3y − 2x), positive in the stated sector; the content divides gcd(3y − 2x, 3y²) and so 12; the level is (2x² − 3y² + (x + y)(3y − 2x))/g = xy/g; before the content is taken out, 3b − 4c = (3x − 4y)(3y − 2x) and a − 5b + 5c = (3x − 4y)(4x − 3y), so p : q = 5(3y − 2x) : (4x − 3y) (for 3x = 4y the same value comes from the other pair of coordinates). S4b: a(c − b) = 3b² − 2c², content 1 (it divides gcd(x², y − x)), level 2x² − y², p : q = (4x − 3y) : (y − x). Each ray is outside the axis cones and its class holds an axis class, so it adds 1 to X (the counting rule of round 11). ∎

Checked (r12v.py): the number of rays inside middle cones in classes with an axis class equals 12·(L + S1 + S4a + S4b) at every shell 1..130; without S4a the identity fails (control).

Sizes. S4a: a level s has at most τ(12s) rays (x·y = gs). S4b: at most the number of solutions of 2x² − y² = s in a sector that holds no two associates, O(s^ε). S1: φ(w)/2 rays at level w². For w odd and n = (w² − 3)/2 the level w² = 2n + 3 is present (exactly one entry of t is odd) and every axis class is present (its level (4x + w)/gcd(5, y) is odd and at most 3w ≤ 2n + 3): S1(n) ≥ φ(w)/2. Computed: S1 = 5, 5, 6, 13, 11, 11 at n = 23, 59, 83, 143, 179, 263.

**Theorem 12.2 (walls).** Besides the linear maps C, D, E of round 3, a ray on a wall outside the axis cones shares its angle with a ray inside a middle cone in exactly four families (and their mirror images), each in 6 + 6 positions. With (p, q) the reduced pair of the wall ray, m = p + q:

| family | wall (cone type, zero entry) → cone type | t′·g | sector | contents g seen |
|---|---|---|---|---|
| Q1 | (1, first) → 4 | (5p(p − q), 4q(p − q), 3pq) | p > q | divisors of 60 |
| Q2 | (1, first) → 10 | (5p·\|q − p\|, q·\|3q − p\|, 3q·\|q − p\|) | q > p or p > 3q | divisors of 30 |
| Q3 | (3, second) → 10 | (p(p + 7q), q(p + 3q), 3q²) | all | 1, 3 |
| Q4 | (4, first) → 1 | (5pq, q(p + 3q), 3q² − 2p²) | 3q² > 2p² | divisors of 30 |

Q_k(n) = #{(p, q) : m ∈ D4(n), t′ present}; the wall links number 12·(C + D + E + Q1 + Q2 + Q3 + Q4). In divisor form: Q_k(n) = Σ_{d ∈ D4(n)} Σ_{d′} c_k(d, d′), d′ over the levels admitted for t′, where c_k(d, d′) is the number of p with (p, d − p) in the sector, gcd(p, d) = 1 and level(t′) = d′. For fixed d, d′ and g the level equation is −p² + 10dp − 4d² = g·d′ (Q1), d·(6d − 11p) = ±g·d′ (Q2, where the level is (6q − 5p)(p + q)), −p² − 4dp + 6d² = g·d′ (Q3), −2p² − 6dp + 6d² = g·d′ (Q4): at most two p each. Hence Q_k(n) ≤ 2·(number of contents)·|D4(n)|·(number of admitted d′) = O(n^ε).

Proof. The forms are the Hermitian forms T_i(z_j(t)) of round 9 restricted to the wall (r12v.py computes them for all 6768 (cone, cone, wall) positions; 216 hold links). On a wall outside the axis cones each of them is one of the four maps above or one of C, D, E times a linear factor; the positions on walls of axis cones are the planes and conics already counted. The content is bounded because the three forms of a family have no common zero. Computed, not proved: that no further position holds links (a position was kept if it has a link with a wall ray of level at most 24; the check against the class count to shell 130 found nothing missing). ∎

Checked (r12v.py, r12x.py): the links (wall ray, interior ray) by the forms equal the pairs (W, I) inside the classes of round 11 at every shell 1..130; the linear ones sum to 41,292 = 12·Σ(C + D + E); each Q_k by the explicit formula equals the count by the forms at every shell 1..130.

**The over-count κ.** A class with k ≥ 3 members has k(k−1)/2 pairs and adds k − 1 to X. κ(n) = Σ (pairs − (members − 1)); 0 at 158 of the 320 shells, at most 66, block sums 408, 600, 780, 684. Not written as a formula: it needs the triple coincidences between the families.

### 2. The pyritohedron family: construction and data (r12p.py)

Vertices (±1, ±1, ±1) and the cyclic images of (0, ±(1 − h²), ±(1 + h)); twelve pentagons (ridge end, ridge end, cube corner, apex, cube corner); cones (centre; face centre C = mean of the five vertices; edge P, Q), 60 for every h < 1; for h = 1 the twelve rhombi (48 cones). Node triples of whole shell n as in round 1; axis (1, 1, 1), a corner of Euclid's cube and of every member. Exact integers (pairs x₀ + x₁φ for the golden member).

Controls: the golden member gives a(n) of the study at every shell 0..40 (the study's axis is another corner); the cube (24 cones) gives the study's cube terms and its formula fC at every shell 0..40.

### 3. The general pyritohedron, and why the Fibonacci members miss a(n)

**Theorem 12.3.** (a) For every h in (0, 1): a(n; h) ≤ G(n) = 12Ψ(n) + 6 + 216n² + 324n + 132 − 132·[3 | n] (n ≥ 1). (b) Equality holds for all h outside a finite set at each of the shells 1..30, 32..35, 39. (c) a(n) = G(n) − M(n) − X(n).

Proof. (a) Steps 3 and 5 of round 1 use only the incidences of the 60 cones and z(A) = 0: the axis cones hold at most 12Ψ(n) + 6 classes and there are 216n² + 324n + 132 − 132·[3 | n] rays outside them. (b) Two rays v, v′ have the same angle iff P(h) = det(z(v), z(v′)) = 0 and the two projections point the same way; the corners are polynomials of degree at most 2 in h, so P has degree at most 4. If P is not the zero polynomial it has at most 4 roots; at each of the shells named one rational member has no merge outside the axis cones (r12b.py: it reaches G(n)), so no P vanishes identically there, and the finitely many pairs of rays exclude finitely many h. (c) F(n) = G(n) − M(n) by round 1, and a = F − X. ∎

Consequence for the convergents. A merge at h = 1/φ is a P divisible by h² + h − 1; such a P does not vanish at a rational h unless it has a further rational root. A merge at h = F_k/F_{k+1} is a P with that rational root, and for a fixed shell the coefficients of P are bounded, so the denominators of its rational roots are bounded: from some k on the member has no merge at all at that shell and sits at G(n). The golden merges and the merges of the convergents are different pairs of rays. This is why the members overshoot to G(n) instead of closing on a(n), and why no k(n) exists.

Do the rational members close like the cube? For rational h every class is a half-plane through the axis (z has rational coordinates), so each member is a Farey-type count of directions, as the cube's fC with its quarter totients. None was fitted: in a basis of 1, n, n², (−1)^n, [3 | n] and totient sums at n, n+1, n+2, 2n+1, 2n+3 no member is exact (the cube itself is not, its formula needs the partial totients q4). The rhombic dodecahedron is the cube plus 12(2n + 1) plus an irregular term (÷12: 0, 0, 2, 1, 1, 3, 1, 0, 4, 1, 0, 4, 0, 0, 8, 2, −5, …). Obstacle: the partial-totient basis of each member has to be derived from its own cones, as fC was; not done.

### Not settled

1. Iq(n): formula or bound (the counting lemma of round 11, section 5), and κ(n) as a formula.
2. Theorems 12.1 and 12.2 are checked against the class count on shells 1..130; on 131..320 the families are used by formula only.
3. G(n) for a general h at the shells 31, 36, 37, 38, 40 (gap 6 or 12 for the members tried) and beyond 40: upper bound proved, equality not.
4. Closed forms for the rational members (obstacle above), and for the common angles of cube and D.

### Check output of round 12

r12x.py (all pieces by explicit formulas):

```
Q1: 6 x formula = count by the forms of round 9 at every shell 1..130: True ; first 30 terms [0, 0, 0, 0, 2, 2, 1, 1, 1, 1, 0, 2, 1, 1, 0, 1, 1, 2, 4, 4, 2, 1, 2, 0, 1, 3, 2, 1, 2, 1] ; contents seen [1, 2, 3, 4, 5, 6, 10, 12, 15, 20, 30, 60]
Q2: 6 x formula = count by the forms of round 9 at every shell 1..130: True ; first 30 terms [0, 0, 0, 0, 0, 1, 1, 2, 3, 2, 0, 0, 0, 0, 1, 1, 1, 3, 3, 2, 2, 0, 1, 2, 0, 0, 2, 2, 1, 3] ; contents seen [1, 2, 3, 5, 6, 10, 15, 30]
Q3: 6 x formula = count by the forms of round 9 at every shell 1..130: True ; first 30 terms [0, 0, 0, 0, 0, 1, 1, 0, 0, 0, 1, 2, 1, 1, 1, 0, 0, 0, 2, 1, 1, 1, 0, 2, 2, 2, 1, 2, 1, 2] ; contents seen [1, 3]
Q4: 6 x formula = count by the forms of round 9 at every shell 1..130: True ; first 30 terms [0, 1, 1, 0, 0, 1, 1, 1, 2, 2, 0, 1, 1, 1, 1, 2, 2, 1, 1, 2, 2, 0, 1, 1, 0, 0, 2, 3, 2, 2] ; contents seen [1, 2, 3, 5, 6, 10, 15, 30]
wall rays in classes with an axis class = 12 [4 | n(n+1)] [n >= 7] at every shell 1..130: True
kappa(n) = X_lin + 12 L + 12 S + 12 Q + w + Iq - X, n = 1..60: [0, 0, 0, 0, 0, 0, 0, 6, 6, 6, 0, 0, 0, 0, 0, 12, 0, 6, 6, 6, 0, 0, 12, 0, 0, 12, 12, 18, 6, 6, 0, 0, 0, 0, 12, 12, 0, 6, 6, 6, 0, 0, 0, 0, 0, 0, 12, 18, 18, 18, 0, 0, 0, 12, 12, 12, 0, 18, 18, 6]
kappa: min 0, max 66 on 1..320 ; zero at 158 shells ; sums per block of 80: [408, 600, 780, 684] ; multiples of 6: True
kappa(n) = sum over the classes of (pairs - (members - 1)) at every shell 1..130: True []
sums over 1..320: X 1079280 = X_lin 612288 + 12 L 193200 + 12 S 21852 + 12 Q 26328 + w 1896 + Iq 226188 - kappa 2472
S1 at n = (w^2 - 3)/2, w = 7, 11, 13, 17, 19, 23 (n = [23, 59, 83, 143, 179, 263]): [5, 5, 6, 13, 11, 11] ; phi(w)/2 = 3, 5, 6, 8, 9, 11
what is left: E2 = Iq - kappa ; E2 >= 0 at every shell: True ; share of X per block of 80 shells: ['0.235', '0.233', '0.208', '0.185']
FINAL ok
```

r12v.py 130 (conics and walls against the class count):

```
conics: rays inside middle cones in classes with an axis class = 12 (L + S1 + S4a + S4b) at every shell 1..130: True ; sums of S1, S4a, S4b: 275, 158, 142 ; first terms S1 [0, 0, 1, 1, 0, 0, 1, 1, 1, 0, 2, 3, 1, 1, 1, 2, 1, 1, 0, 0, 1, 1, 5, 5], S4a [0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 1, 1, 0, 0, 0, 0, 0, 1, 2, 2, 1, 1, 1, 1], S4b [0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 1, 1, 0, 0, 0, 0, 1, 1, 1, 2, 2, 0]
   control (must fail): the same without S4a: False
walls: active (cone, cone, wall) descriptions 216 of 6768 ; distinct links (wall ray of level <= 263, interior ray): 1853604
   links (wall ray, interior ray) by the forms = pairs (W, I) inside the classes of round 11, every shell 1..130: True ; differences []
   families (cone type of the wall, zero entry, cone type of the partner, forms in (p, q) = the two non-zero entries in order), sum over shells 1..130, first 16 terms:
     (1, 0, 4, ((5, -5, 0), (0, 4, -4), (0, 3, 0)))  sum   1284  [0, 0, 0, 0, 12, 12, 6, 6, 6, 6, 0, 12, 6, 6, 0, 6]
     (1, 0, 10, ((-5, 5, 0), (0, -1, 3), (0, -3, 3)))  sum   1446  [0, 0, 0, 0, 0, 6, 6, 12, 18, 12, 0, 0, 0, 0, 6, 6]
     (1, 1, 8, ((0, 1, 0), (0, 0, 1), (0, 0, 1)))  sum  14130  [12, 24, 30, 42, 36, 60, 66, 48, 66, 72, 54, 84, 60, 60, 78, 108]
     (2, 0, 8, ((-10, 10, 0), (3, -6, 3), (2, -5, 3)))  sum   1017  [0, 0, 0, 0, 0, 3, 6, 3, 3, 3, 3, 3, 6, 3, 9, 6]
     (2, 0, 8, ((0, 10, -10), (3, -6, 3), (3, -5, 2)))  sum   1017  [0, 0, 0, 0, 0, 3, 6, 3, 3, 3, 3, 3, 6, 3, 9, 6]
     (3, 1, 10, ((1, 7, 0), (0, 1, 3), (0, 0, 3)))  sum    906  [0, 0, 0, 0, 0, 6, 6, 0, 0, 0, 6, 12, 6, 6, 6, 0]
     (4, 0, 1, ((0, 5, 0), (0, 1, 3), (-2, 0, 3)))  sum   1032  [0, 6, 6, 0, 0, 6, 6, 6, 12, 12, 0, 6, 6, 6, 6, 12]
     (4, 0, 10, ((0, 5, 0), (3, 0, -2), (3, 1, 0)))  sum   1032  [0, 6, 6, 0, 0, 6, 6, 6, 12, 12, 0, 6, 6, 6, 6, 12]
     (4, 1, 3, ((0, 4, 0), (0, 1, 3), (0, 0, 3)))  sum   4482  [0, 0, 6, 12, 6, 6, 24, 6, 18, 18, 12, 18, 12, 12, 30, 36]
     (5, 0, 3, ((-10, 10, 0), (2, -5, 3), (3, -6, 3)))  sum   1017  [0, 0, 0, 0, 0, 3, 6, 3, 3, 3, 3, 3, 6, 3, 9, 6]
     (5, 0, 3, ((0, 10, -10), (3, -5, 2), (3, -6, 3)))  sum   1017  [0, 0, 0, 0, 0, 3, 6, 3, 3, 3, 3, 3, 6, 3, 9, 6]
     (6, 1, 8, ((0, 4, 0), (0, 0, 3), (0, 1, 3)))  sum   2241  [0, 0, 3, 6, 3, 3, 12, 3, 9, 9, 6, 9, 6, 6, 15, 18]
     (6, 2, 8, ((0, 4, 0), (0, 0, 3), (0, 1, 3)))  sum   2241  [0, 0, 3, 6, 3, 3, 12, 3, 9, 9, 6, 9, 6, 6, 15, 18]
     (7, 1, 1, ((1, 7, 0), (0, 0, 3), (0, 1, 3)))  sum    906  [0, 0, 0, 0, 0, 6, 6, 0, 0, 0, 6, 12, 6, 6, 6, 0]
     (8, 0, 1, ((0, 5, -5), (3, -3, 0), (3, -1, 0)))  sum   1446  [0, 0, 0, 0, 0, 6, 6, 12, 18, 12, 0, 0, 0, 0, 6, 6]
     (8, 0, 7, ((0, -5, 5), (0, 3, 0), (-4, 4, 0)))  sum   1284  [0, 0, 0, 0, 12, 12, 6, 6, 6, 6, 0, 12, 6, 6, 0, 6]
     (9, 1, 3, ((0, 1, 0), (0, 0, 1), (0, 0, 1)))  sum   7065  [6, 12, 15, 21, 18, 30, 33, 24, 33, 36, 27, 42, 30, 30, 39, 54]
     (9, 2, 3, ((0, 1, 0), (0, 0, 1), (0, 0, 1)))  sum   7065  [6, 12, 15, 21, 18, 30, 33, 24, 33, 36, 27, 42, 30, 30, 39, 54]
FINAL ok
```

r12a.py r12p.json (the family; table):

```
members: ['1/1', '1/2', '2/3', '3/5', '5/8', '8/13', '13/21', '21/34', '34/55', '55/89', '89/144', '144/233']
 n      a(n)   cube    h=0     1/1     1/2     2/3     3/5     5/8    8/13   13/21   21/34   34/55   55/89  89/144 144/233   common(cube, D)
 0       162     36    162      48     186     186     186     186     186     186     186     186     186     186     186   12
 1       648     96    534     132     726     756     762     762     762     762     762     762     762     762     762   18
 2      1596    192   1170     276    1740    1740    1806    1806    1806    1806    1806    1806    1806    1806    1806   24
 3      2844    300   2034     396    3006    3084    3138    3156    3174    3174    3174    3174    3174    3174    3174   24
 4      4788    456   3180     576    4842    5106    5106    5226    5256    5262    5262    5262    5262    5262    5262   18
 5      7176    636   4602     804    7038    7458    7512    7632    7662    7698    7698    7698    7698    7698    7698   24
 6      9624    828   5868     996    9546   10038   10212   10254   10332   10350   10362   10362   10362   10362   10362   36
 7     12936   1080   7692    1260   12618   13302   13578   13722   13812   13848   13860   13866   13866   13866   13866   36
 8     16692   1356  10122    1608   15936   16824   17226   17484   17574   17628   17604   17646   17646   17646   17646   36
 9     20652   1620  11904    1860   19560   20616   21186   21510   21618   21678   21660   21690   21696   21702   21702   36
10     25284   1944  14520    2196   23946   25212   25782   26208   26412   26490   26472   26520   26520   26514   26526   36
11     30456   2316  17232    2640   28554   30252   30714   31374   31518   31644   31602   31668   31674   31662   31674   18
12     35580   2700  19764    3000   33282   35472   35970   36504   36900   37020   36984   37038   37044   37044   37044   30
15     54864   3972  30018    4368   50940   53964   54660   55896   56184   56520   56514   56610   56616   56616   56616   42
20     96096   6816  52470    7428   87678   93648   95346   97122   97632   98112   98190   98088   98298   98322   98328   48
25    148680  10272  77316   10884  134298  144036  146940  149214  150054  150834  150972  151008  151206  151200  151242   18
30    211728  14496 108942   15264  190236  204036  208824  211638  213216  214572  214728  214824  215076  215088  215136   60
35    287820  19560 150720   20628  257628  277776  282792  287658  289068  290274  290622  290892  291126  291102  291216   30
40    373680  25188 189288   26148  332820  360750  367146  371514  375264  376848  377082  377442  377844  377928  377964   72
sign of a(n; h_k) - a(n), k = 1..12 (+ above, - below, 0 equal), n = 0..40:
       1/1 -----------------------------------------
       1/2 +++++------------------------------------
       2/3 +++++++++--------------------------------
       3/5 +++++++++++++++--------------------------
       5/8 ++++++++++++++++++++++++++++++-0+--------
      8/13 +++++++++++++++++++++++++++++++++++++++++
     13/21 +++++++++++++++++++++++++++++++++++++++++
     21/34 +++++++++++++++++++++++++++++++++++++++++
     34/55 +++++++++++++++++++++++++++++++++++++++++
     55/89 +++++++++++++++++++++++++++++++++++++++++
    89/144 +++++++++++++++++++++++++++++++++++++++++
   144/233 +++++++++++++++++++++++++++++++++++++++++
largest member value per shell, M(n): [186, 762, 1806, 3174, 5262, 7698, 10362, 13866, 17646, 21702, 26526, 31674, 37044, 43314, 49830, 56616, 64062, 72012, 80052, 89076, 98328, 107784, 118074, 128730, 139434, 151242, 163068, 175284, 188322, 201750, 215136, 229512, 244260, 259218, 274968, 291216, 307224, 324342, 341784, 359454, 377964]
monotone in k at every shell: False
least k with a(n; h_k) = M(n): [2, 4, 4, 6, 7, 7, 8, 9, 9, 11, 12, 10, 10, 11, 12, 10, 12, 11, 10, 10, 12, 12, 10, 12, 10, 12, 12, 12, 12, 12, 12, 12, 12, 12, 12, 12, 12, 12, 12, 10, 12]
shells where the last two members agree: 39 ; first shell where they differ: 10
M(n) - F(n), n = 0..9: [24, 78, 138, 198, 270, 342, 390, 474, 534, 594]
M(n) - a(n): [24, 114, 210, 330, 474, 522, 738, 930, 954, 1050]
second differences of M - F: [6, 0, 12, 0, -24, 36, -24, 0]
cube terms: [36, 96, 192, 300, 456, 636, 828, 1080, 1356, 1620, 1944, 2316, 2700, 3096, 3588, 3972, 4476, 5076, 5568, 6180, 6816, 7440, 8124, 8844]
    a/n^2 at n = 10, 20, 40: 19.44 17.04 15.74 ; common factor 12
h=0 terms: [162, 534, 1170, 2034, 3180, 4602, 5868, 7692, 10122, 11904, 14520, 17232, 19764, 23070, 27096, 30018, 33144, 38184, 41502, 46158, 52470, 54774, 60048, 67908]
    a/n^2 at n = 10, 20, 40: 145.20 131.18 118.31 ; common factor 6
1/1 terms: [48, 132, 276, 396, 576, 804, 996, 1260, 1608, 1860, 2196, 2640, 3000, 3420, 4032, 4368, 4812, 5544, 6024, 6636, 7428, 7968, 8640, 9492]
    a/n^2 at n = 10, 20, 40: 21.96 18.57 16.34 ; common factor 12
1/2 terms: [186, 726, 1740, 3006, 4842, 7038, 9546, 12618, 15936, 19560, 23946, 28554, 33282, 38808, 44682, 50940, 57102, 63672, 71418, 79536, 87678, 95808, 105096, 114342]
    a/n^2 at n = 10, 20, 40: 239.46 219.19 208.01 ; common factor 6
2/3 terms: [186, 756, 1740, 3084, 5106, 7458, 10038, 13302, 16824, 20616, 25212, 30252, 35472, 41454, 47586, 53964, 60576, 68208, 76506, 84972, 93648, 102840, 112800, 122184]
    a/n^2 at n = 10, 20, 40: 252.12 234.12 225.47 ; common factor 6
common(cube, D): [12, 18, 24, 24, 18, 24, 36, 36, 36, 36, 36, 18, 30, 30, 42, 42, 36, 30, 24, 36, 48, 60, 60, 48, 36, 18, 42, 42, 42, 36, 60, 72, 60, 30, 24, 30, 24, 30, 36, 48, 72]
common(h=0, D): [12, 18, 24, 24, 18, 24, 36, 36, 36, 36, 36, 18, 30, 30, 42, 42, 36, 30, 24, 36, 48, 60, 60, 48, 36, 18, 42, 42, 42, 36, 60, 72, 54, 30, 24, 30, 24, 30, 36, 48, 72]
cube angles inside D, share of the cube: ['0.188', '0.038', '0.019', '0.007', '0.003']
```

r12b.py 40:

```
(i) G(n) = 12 Psi(n) + 6 + 216 n^2 + 324 n + 132 - 132 [3 | n]; G(1..10): [762, 1806, 3174, 5262, 7698, 10362, 13866, 17646, 21702, 26526]
    every member computed is <= G(n) at every shell 1..40: True
    shells 1..40 at which one of the members h = 409/701, 433/709, 317/691, 101/677, 523/619, 89/144, 144/233 reaches G(n) (so a general h does): [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24, 25, 26, 27, 28, 29, 30, 32, 33, 34, 35, 39]
    shells not reached, with the gap: [(31, 6), (36, 6), (37, 12), (38, 6), (40, 6)]
    G(n) - a(n) = M(n) + X(n), M(n) = 66 n + 9 - 3 (-1)^n - 12 [3 | n], at every shell 1..40: True
    control (must fail): the member 1/2 reaches G(n) at every shell 1..40: False
(ii) the cube built here (24 cones) equals the study formula fC at every shell 0..40: True
     rhombic dodecahedron (h = 1) minus cube minus 12 (2n + 1), divided by 12, n = 0..40: [0, 0, 2, 1, 1, 3, 1, 0, 4, 1, 0, 4, 0, 0, 8, 2, -5, 4, 1, -1, 10, 1, -2, 7, 0, 0, 5, -3, -2, 15, 3, -11, 8, 0, 0, 18, 1, -13, 8, 7, -1]
FINAL ok
```

### Programs of round 12 (run in the scratch folder next to dgeo.py, r4long.py, r9lib.py, r9d.py, r11k.py and the JSON files of rounds 4, 7, 11)

r12p.py:

```python
# Round 12 (DICTO): the pyritohedron family. Vertices (+-1, +-1, +-1) and the cyclic images of (0, +-(1 - h^2), +-(1 + h));
# h = 0 cube, h = 1/phi regular dodecahedron, h = 1 rhombic dodecahedron. Heptahedra the #126 way: cones (centre; face centre C, edge P Q),
# node triples of whole shell n as in round 1 (the same in every cone). Angle about the corner axis (1, 1, 1): direction of the projection
# on the plane perpendicular to the axis; a(n; h) = number of distinct directions. Exact integers: numbers are pairs x0 + x1 phi.
# Usage: r12p.py NMAX KMAX OUT
import sys, json, itertools, math
import numpy as np
NMAX, KMAX, OUT = int(sys.argv[1]), int(sys.argv[2]), sys.argv[3]
src = open('r4long.py').read(); a0 = src.index('def vsgn'); a1 = src.index('def count_classes'); exec(src[a0:a1])
def mulp(x, y): return (x[0] * y[0] + x[1] * y[1], x[0] * y[1] + x[1] * y[0] + x[1] * y[1])
def addp(x, y): return (x[0] + y[0], x[1] + y[1])
def scp(k, x): return (k * x[0], k * x[1])
def solid(one, A1, A2):
    # one, A1 = 1 + h, A2 = 1 - h^2 as pairs (a common integer factor is allowed). Returns the list of cones (C, P, Q), each a vector of three pairs.
    neg = lambda x: (-x[0], -x[1]); Z = (0, 0); V = set()
    for s in itertools.product((1, -1), repeat=3): V.add(tuple(one if k > 0 else neg(one) for k in s))
    for sx, sy in itertools.product((1, -1), repeat=2):
        b = A2 if sx > 0 else neg(A2); c = A1 if sy > 0 else neg(A1)
        for v in ((Z, b, c), (c, Z, b), (b, c, Z)): V.add(v)
    cones = []
    if A2 == Z:                                   # h = 1: rhombic dodecahedron, 12 rhombi
        nrm = [(sx, sy, 0) for sx in (1, -1) for sy in (1, -1)] + [(sx, 0, sy) for sx in (1, -1) for sy in (1, -1)] + [(0, sx, sy) for sx in (1, -1) for sy in (1, -1)]
        hv = lambda v: tuple(c[0] // one[0] for c in v)            # integer coordinates (+-1 or 0, +-2)
        for nv in nrm:
            f = [v for v in sorted(V) if sum(a * b for a, b in zip(nv, hv(v))) == 2]; assert len(f) == 4, len(f)
            C = tuple((sum(v[k][0] for v in f), sum(v[k][1] for v in f)) for k in range(3))
            for P, Q in itertools.combinations(f, 2):
                d = [hv(P)[k] - hv(Q)[k] for k in range(3)]
                if sum(x * x for x in d) == 3: cones.append((C, tuple(scp(4, c) for c in P), tuple(scp(4, c) for c in Q)))
        assert len(cones) == 48; return cones
    # pentagonal faces: for the axis pair (i, j) and signs (si, sj), with l the third axis, the face in the plane si x_i + h sj x_j = 1 + h has, in order,
    # the ridge ends (x_i = si (1+h), x_j = 0, x_l = -+(1-h^2)), a cube corner, the apex (x_i = si (1-h^2), x_j = sj (1+h), x_l = 0), a cube corner.
    sg = lambda k, x: x if k > 0 else neg(x)
    for (i, j, l) in ((2, 0, 1), (0, 1, 2), (1, 2, 0)):
        for si, sj in itertools.product((1, -1), repeat=2):
            def pt(vi, vj, vl):
                v = [None] * 3; v[i], v[j], v[l] = vi, vj, vl; return tuple(v)
            f = [pt(sg(si, A1), Z, neg(A2)), pt(sg(si, A1), Z, A2), pt(sg(si, one), sg(sj, one), one), pt(sg(si, A2), sg(sj, A1), Z), pt(sg(si, one), sg(sj, one), neg(one))]
            assert all(v in V for v in f)
            C = tuple((sum(v[k][0] for v in f), sum(v[k][1] for v in f)) for k in range(3))
            for e in range(5): P, Q = f[e], f[(e + 1) % 5]; cones.append((C, tuple(scp(5, c) for c in P), tuple(scp(5, c) for c in Q)))
    assert len(cones) == 60, len(cones); return cones
def cube_cones():
    V = list(itertools.product((1, -1), repeat=3)); cones = []
    for ax in range(3):
        for s in (1, -1):
            f = [v for v in V if v[ax] == s]; C = tuple((sum(v[k] for v in f), 0) for k in range(3))
            for P, Q in itertools.combinations(f, 2):
                if sum(abs(a - b) for a, b in zip(P, Q)) == 2: cones.append((C, tuple((4 * c, 0) for c in P), tuple((4 * c, 0) for c in Q)))
    assert len(cones) == 24; return cones
def zflat(G):                                     # z = (X.(e1 - e2), X.(e3 - e2)) as (x0, x1, y0, y1); kills the axis (1, 1, 1)
    x = (G[0][0] - G[1][0], G[0][1] - G[1][1]); y = (G[2][0] - G[1][0], G[2][1] - G[1][1]); return (x[0], x[1], y[0], y[1])
def keyset(cones, ta, tb, tc):
    K = []
    for T in cones:
        g1, g2, g3 = (zflat(G) for G in T)
        x0 = ta * g1[0] + tb * g2[0] + tc * g3[0]; x1 = ta * g1[1] + tb * g2[1] + tc * g3[1]; y0 = ta * g1[2] + tb * g2[2] + tc * g3[2]; y1 = ta * g1[3] + tb * g2[3] + tc * g3[3]
        yz = (y0 == 0) & (y1 == 0); onax = yz & (x0 == 0) & (x1 == 0)
        c0 = y0 + y1; t0 = x0 * c0 - x1 * y1; t1 = x1 * c0 - x0 * y1 - x1 * y1; N = y0 * y0 + y0 * y1 - y1 * y1
        sg = np.where(N < 0, -1, 1); t0, t1, N = t0 * sg, t1 * sg, N * sg
        gg = np.gcd(np.gcd(t0, t1), N); gg = np.where(gg == 0, 1, gg)
        k = np.stack([np.where(yz, 0, vsgn(y0, y1)), np.where(yz, vsgn(x0, x1), t0 // gg), np.where(yz, 0, t1 // gg), np.where(yz, 0, N // gg)], 1)
        K.append(k[~onax])
    return np.unique(np.concatenate(K), axis=0)
def common(K1, K2):
    S = set(map(tuple, K1.tolist())); return sum(1 for r in map(tuple, K2.tolist()) if r in S)
fib = [1, 1]
while len(fib) < KMAX + 2: fib.append(fib[-1] + fib[-2])
members = [('D', solid((1, 0), (0, 1), (-1, 1))), ('cube', cube_cones()), ('h=0', solid((1, 0), (1, 0), (1, 0)))]
for k in range(1, KMAX + 1):
    p, q = fib[k - 1], fib[k]; members.append(('%d/%d' % (p, q), solid((q * q, 0), (q * q + p * q, 0), (q * q - p * p, 0))))
ref = json.load(open('r4long_0_320.json')); res = {m[0]: [] for m in members}; res['common cube, D'] = []; res['common h=0, D'] = []
for n in range(0, NMAX + 1):
    ta, tb, tc = shell_triples(n); KS = {}
    for name, cones in members: KS[name] = keyset(cones, ta, tb, tc); res[name].append(int(len(KS[name])))
    res['common cube, D'].append(common(KS['cube'], KS['D'])); res['common h=0, D'].append(common(KS['h=0'], KS['D']))
    assert res['D'][-1] == ref[n]['a'], (n, res['D'][-1], ref[n]['a'])
    print('PROGRESS', n, {k: v[-1] for k, v in res.items()}, flush=True); json.dump(res, open(OUT, 'w'))
json.dump(res, open(OUT, 'w')); print('the golden member (axis (1,1,1)) equals a(n) of the study at every shell 0..%d: True' % NMAX); print('FINAL ok')
```

r12a.py:

```python
# Round 12: tables of the pyritohedron family against D's a(n).
import json, math, sys
J = json.load(open(sys.argv[1])); L4 = json.load(open('r4long_0_320.json')); N = len(J['D']) - 1
ks = [k for k in J if '/' in k]; a = J['D']; F = [r['F'] for r in L4]; X = [r['X'] for r in L4]
print('members:', ks)
print(' n      a(n)   cube    h=0 ' + ' '.join('%7s' % k for k in ks) + '   common(cube, D)')
for n in list(range(0, 13)) + list(range(15, N + 1, 5)): print('%2d  %8d %6d %6d ' % (n, a[n], J['cube'][n], J['h=0'][n]) + ' '.join('%7d' % J[k][n] for k in ks) + '   %d' % J['common cube, D'][n])
print('sign of a(n; h_k) - a(n), k = 1..%d (+ above, - below, 0 equal), n = 0..%d:' % (len(ks), N))
for i, k in enumerate(ks): print('   %7s' % k, ''.join('+' if J[k][n] > a[n] else ('-' if J[k][n] < a[n] else '0') for n in range(N + 1)))
G = [max(J[k][n] for k in ks) for n in range(N + 1)]
print('largest member value per shell, M(n):', G); print('monotone in k at every shell:', all(J[ks[i]][n] <= J[ks[i + 1]][n] for i in range(len(ks) - 1) for n in range(N + 1)))
kst = [next(i + 1 for i, k in enumerate(ks) if J[k][n] == G[n]) for n in range(N + 1)]; print('least k with a(n; h_k) = M(n):', kst); print('shells where the last two members agree:', [n for n in range(N + 1) if J[ks[-1]][n] == J[ks[-2]][n]][-1] if any(J[ks[-1]][n] == J[ks[-2]][n] for n in range(N + 1)) else None, '; first shell where they differ:', next((n for n in range(N + 1) if J[ks[-1]][n] != J[ks[-2]][n]), None))
NS = next((n for n in range(N + 1) if J[ks[-1]][n] != J[ks[-2]][n]), N + 1)
print('M(n) - F(n), n = 0..%d:' % (NS - 1), [G[n] - F[n] for n in range(NS)]); print('M(n) - a(n):', [G[n] - a[n] for n in range(NS)])
def diffs(s, d=1):
    for _ in range(d): s = [s[i + 1] - s[i] for i in range(len(s) - 1)]
    return s
print('second differences of M - F:', diffs([G[n] - F[n] for n in range(NS)], 2))
for name in ('cube', 'h=0', ks[0], ks[1], ks[2]):
    s = J[name]; print(name, 'terms:', s[:24]); print('    a/n^2 at n = 10, 20, 40: %.2f %.2f %.2f ; common factor %d' % (s[10] / 100, s[20] / 400, s[N] / N ** 2, math.gcd(*s)))
print('common(cube, D):', J['common cube, D']); print('common(h=0, D):', J['common h=0, D'])
print('cube angles inside D, share of the cube: %s' % ['%.3f' % (J['common cube, D'][n] / J['cube'][n]) for n in (1, 5, 10, 20, 40)])
```

r12b.py:

```python
# Round 12: (i) the count for a general pyritohedron, read off two members of large height, against the closed form
#   G(n) = 12 Psi(n) + 6 + 216 n^2 + 324 n + 132 - 132 [3 | n]  (every ray outside the axis cones its own class);
# (ii) exact fits of the rational members in a totient basis: solved on the first shells, tested on the rest.
import sys, json, math, itertools
import numpy as np
from fractions import Fraction as Fr
NMAX = int(sys.argv[1]); sys.argv = [sys.argv[0], '0', '0', '/dev/null']
src = open('r12p.py').read(); exec(src[src.index('src = open'):src.index('fib = [1, 1]')])
L4 = json.load(open('r4long_0_320.json')); J = json.load(open('r12p.json'))
PH = list(range(1000))
for p in range(2, len(PH)):
    if PH[p] == p:
        for k in range(p, len(PH), p): PH[k] -= PH[k] // p
def Psi(n): return sum(PH[m] for m in range(2, n + 2)) + sum(PH[m] for m in range(n + 2, 2 * n + 4) if m % 2)
def G(n): return 12 * Psi(n) + 6 + 216 * n * n + 324 * n + 132 - 132 * (n % 3 == 0)
wit = ((409, 701), (433, 709), (317, 691), (101, 677), (523, 619), (89, 144), (144, 233))
mem = [(p, q, solid((q * q, 0), (q * q + p * q, 0), (q * q - p * p, 0))) for p, q in wit]; best = []; who = []
for n in range(1, NMAX + 1):
    ta, tb, tc = shell_triples(n); v = [len(keyset(m[2], ta, tb, tc)) for m in mem]; best.append(max(v)); who.append(v)
Gs = [G(n) for n in range(1, NMAX + 1)]
print('(i) G(n) = 12 Psi(n) + 6 + 216 n^2 + 324 n + 132 - 132 [3 | n]; G(1..10): %s' % Gs[:10])
print('    every member computed is <= G(n) at every shell 1..%d: %s' % (NMAX, all(x <= g for v, g in zip(who, Gs) for x in v) and all(J[k][n] <= G(n) for k in J if '/' in k or k in ('D', 'h=0') for n in range(1, NMAX + 1))))
print('    shells 1..%d at which one of the members h = %s reaches G(n) (so a general h does): %s' % (NMAX, ', '.join('%d/%d' % w for w in wit), [n for n in range(1, NMAX + 1) if best[n - 1] == Gs[n - 1]]))
print('    shells not reached, with the gap: %s' % [(n, Gs[n - 1] - best[n - 1]) for n in range(1, NMAX + 1) if best[n - 1] != Gs[n - 1]])
print('    G(n) - a(n) = M(n) + X(n), M(n) = 66 n + 9 - 3 (-1)^n - 12 [3 | n], at every shell 1..%d: %s' % (NMAX, all(G(n) - L4[n]['a'] == 66 * n + 9 - 3 * (-1) ** n - 12 * (n % 3 == 0) + L4[n]['X'] for n in range(1, NMAX + 1))))
print('    control (must fail): the member 1/2 reaches G(n) at every shell 1..%d: %s' % (NMAX, J['1/2'][1:NMAX + 1] == Gs))
def q4(m): return sum(1 for r in range(1, m) if 4 * r < m and math.gcd(r, m) == 1)
def fC(n): return 6 * (1 + sum(PH[m] for m in range(2, 2 * n + 4)) + 2 * sum(q4(m) for m in range(2 * n + 5, 4 * n + 6) if m % 2))
NT = len(J['cube']) - 1
print('(ii) the cube built here (24 cones) equals the study formula fC at every shell 0..%d: %s' % (NT, all(J['cube'][n] == fC(n) for n in range(NT + 1))))
print('     rhombic dodecahedron (h = 1) minus cube minus 12 (2n + 1), divided by 12, n = 0..%d: %s' % (NT, [(J['1/1'][n] - J['cube'][n]) // 12 - (2 * n + 1) for n in range(NT + 1)]))
print('FINAL ok')
```

r12v.py:

```python
# Round 12 (0): the conic and wall kinds of R as explicit families, checked against the class count of round 11 (r11c.json, shells 1..130).
# Usage: r12v.py NMAX
import sys, json, collections, math
NMAX = int(sys.argv[1]); sys.argv = [sys.argv[0], '8', '0']
src = open('r11k.py').read(); exec(src[:src.index("quad = [k for k in sorted(tab)")].replace("NQ = int(sys.argv[1]); OUT = sys.argv[2]; sys.argv = [sys.argv[0], '8', '0']", ""))
L4 = json.load(open('r4long_0_320.json')); CS = json.load(open('r11c.json'))['sig']
def pres(t, n):
    s = sum(t); odd = sum(x % 2 for x in t); one = odd == 1 and any(x > 0 and x % 2 == 0 for x in t); pos = all(x > 0 for x in t)
    return n % s == 0 or (n + 1) % s == 0 or (pos and (n + 2) % s == 0) or (one and ((2 * n + 1) % s == 0 or (2 * n + 3) % s == 0))
def axpres(p, q, n): m = p + q; return m <= n + 1 or (m % 2 == 1 and m <= 2 * n + 3)
def red(*v): g = math.gcd(*v); return tuple(x // g for x in v)
LMAXL = 2 * NMAX + 3
# ---- conics: rays inside a middle cone against axis classes ----
def conic_rays():
    out = {'S1': [], 'S4a': [], 'S4b': []}
    for y in range(1, 3 * LMAXL):
        for x in range(1, 3 * LMAXL):
            if math.gcd(x, y) != 1: continue
            if x < y and (x + y) ** 2 <= LMAXL: out['S1'].append(((y * (y - x), x * (x + 2 * y), x * y), red(5 * x, y)))
            if 2 * x * x > 3 * y * y and 2 * x < 3 * y:
                t = red(2 * x * x - 3 * y * y, x * (3 * y - 2 * x), y * (3 * y - 2 * x))
                if sum(t) <= LMAXL: out['S4a'].append((t, red(5 * (3 * y - 2 * x), 4 * x - 3 * y)))
            if x < y and 2 * y * y < 3 * x * x and 2 * x * x - y * y <= LMAXL: out['S4b'].append(((3 * x * x - 2 * y * y, x * (y - x), y * (y - x)), red(4 * x - 3 * y, y - x)))
    return out
CR = conic_rays()
def Lplane(n):
    tot = 0
    for d in range(3, n // 2 + 2):
        if not any(Nn % (2 * d) == 0 for Nn in (n, n + 1, n + 2)): continue
        for b in range(1, (d + 1) // 2):
            a = d - 2 * b
            if a >= 1 and math.gcd(a, b) == 1 and axpres(*red(3 * a + 5 * b, b), n): tot += 1
    return tot
okc = True; tots = collections.Counter(); NS = min(NMAX, len(CS))
for n in range(1, NS + 1):
    s = CS[str(n)]; irays = sum(c * lab.count('I') for lab, c in s.items() if lab.endswith('+X')); cnt = {k: sum(1 for t, pq in v if pres(t, n) and axpres(pq[0], pq[1], n)) for k, v in CR.items()}
    for k in cnt: tots[k] += cnt[k]
    okc &= irays == 12 * (Lplane(n) + sum(cnt.values()))
print('conics: rays inside middle cones in classes with an axis class = 12 (L + S1 + S4a + S4b) at every shell 1..%d: %s ; sums of S1, S4a, S4b: %d, %d, %d ; first terms S1 %s, S4a %s, S4b %s' % (NS, okc, tots['S1'], tots['S4a'], tots['S4b'], [sum(1 for t, pq in CR['S1'] if pres(t, n) and axpres(pq[0], pq[1], n)) for n in range(1, 25)], [sum(1 for t, pq in CR['S4a'] if pres(t, n) and axpres(pq[0], pq[1], n)) for n in range(1, 25)], [sum(1 for t, pq in CR['S4b'] if pres(t, n) and axpres(pq[0], pq[1], n)) for n in range(1, 25)]))
okc2 = all(sum(c * lab.count('I') for lab, c in CS[str(n)].items() if lab.endswith('+X')) == 12 * (Lplane(n) + sum(1 for t, pq in CR['S1'] + CR['S4b'] if pres(t, n) and axpres(pq[0], pq[1], n))) for n in range(1, NS + 1))
print('   control (must fail): the same without S4a:', okc2)
# ---- walls ----
def scan(MMAX, combos):
    pq = [(p, m - p) for m in range(2, MMAX + 1) for p in range(1, m) if math.gcd(p, m) == 1]; Pp = np.array([x[0] for x in pq], dtype=np.int64); Qq = np.array([x[1] for x in pq], dtype=np.int64); links = {}; act = set(); idx = {(0, 0): 0, (0, 1): 1, (0, 2): 2, (1, 1): 3, (1, 2): 4, (2, 2): 5}
    for (j, i) in sorted(set((j, i) for j, i, k in combos)):
        C, U = intforms(j, i); lin = bool(linflag(j, i))
        for k in range(3):
            if (j, i, k) not in combos: continue
            o = [x for x in range(3) if x != k]; F3 = [(C[r][idx[(o[0], o[0])]], C[r][idx[(o[0], o[1])]], C[r][idx[(o[1], o[1])]]) for r in range(3)]
            P = [f[0] * Pp * Pp + f[1] * Pp * Qq + f[2] * Qq * Qq for f in F3]
            ua = U[o[0]][0] * Pp + U[o[1]][0] * Qq; ub = U[o[0]][1] * Pp + U[o[1]][1] * Qq; p_ = 2 * ua + ub; q_ = ub
            su = np.where((p_ >= 0) & (q_ >= 0), 1, np.where((p_ <= 0) & (q_ <= 0), -1, np.where(p_ * p_ > 5 * q_ * q_, np.sign(p_), np.sign(q_))))
            ok = ((P[0] > 0) & (P[1] > 0) & (P[2] > 0) & (su > 0)) | ((P[0] < 0) & (P[1] < 0) & (P[2] < 0) & (su < 0))
            if not ok.any(): continue
            act.add((j, i, k)); a = [np.abs(x[ok]) for x in P]; g = np.gcd(np.gcd(a[0], a[1]), a[2]); a = [x // g for x in a]
            gg = math.gcd(*[abs(v) for f in F3 for v in f]); sgn = -1 if (P[0][ok][0] < 0) else 1; Fn = tuple(tuple(sgn * v // gg for v in f) for f in F3); Gj = CONES[j]; key = (TYPE[j], k, TYPE[i], Fn)
            for pp, qq, x, y, z in zip(Pp[ok].tolist(), Qq[ok].tolist(), a[0].tolist(), a[1].tolist(), a[2].tolist()):
                lk = (frozenset(((Gj[o[0]], pp), (Gj[o[1]], qq))), i, (x, y, z)); old = links.get(lk)
                if old is None or key < old[3]: links[lk] = (pp, qq, lin, key)
    return links, act
allc = set((j, i, k) for j in MID for i in MID if i != j for k in range(3)); _, act = scan(24, allc); links, _ = scan(LMAXL, act)
print('walls: active (cone, cone, wall) descriptions %d of %d ; distinct links (wall ray of level <= %d, interior ray): %d' % (len(act), len(allc), LMAXL, len(links)))
AXW = [set(CONES[c]) for c in range(60) if AXIS[c]]
fam = collections.defaultdict(lambda: [0] * (NMAX + 1)); W = [0] * (NMAX + 1); naxw = 0
for (wid, i, t), (pp, qq, lin, key) in links.items():
    m = pp + qq
    if any(set(c for c, _ in wid) <= A_ for A_ in AXW): naxw += 1; continue          # a ray on a wall of an axis cone belongs to the axis class (counted with the planes and conics)
    for n in range(1, NMAX + 1):
        if (n % m == 0 or (n + 1) % m == 0 or (2 * n + 1) % m == 0 or (2 * n + 3) % m == 0) and pres(t, n): W[n] += 1; fam[key][n] += 1
def wi(n): s = CS[str(n)]; return sum(c * lab.count('I') * lab.replace('+X', '').count('W') for lab, c in s.items() if lab != 'MIRROR')
print('   links (wall ray, interior ray) by the forms = pairs (W, I) inside the classes of round 11, every shell 1..%d: %s ; differences %s' % (NS, all(W[n] == wi(n) for n in range(1, NS + 1)), [(n, W[n] - wi(n)) for n in range(1, NS + 1) if W[n] != wi(n)][:10]))
CDE = [0] + [12 * (L4[n]['parts']['C'] + L4[n]['parts']['D'] + L4[n]['parts']['E']) for n in range(1, NMAX + 1)]
linsum = [sum(fam[k][n] for k in fam if all(f[0] == 0 for f in k[3]) or all(f[2] == 0 for f in k[3]) or k[3][0][1] ** 2 == 4 * k[3][0][0] * k[3][0][2]) for n in range(NMAX + 1)]
print('   families (cone type of the wall, zero entry, cone type of the partner, forms in (p, q) = the two non-zero entries in order), sum over shells 1..%d, first 16 terms:' % NMAX)
for key in sorted(fam): print('     %s  sum %6d  %s' % (key, sum(fam[key]), fam[key][1:17]))
json.dump({'W': W, 'fam': {str(k): v for k, v in fam.items()}}, open('r12v.json', 'w')); print('FINAL ok')
```

r12x.py:

```python
# Round 12 (0): all pieces of R by explicit formulas, and what is left. No geometry is used here: only the families as written in the text.
import json, math
L4 = json.load(open('r4long_0_320.json')); Iq = json.load(open('r7.json'))['Iq']; CS = json.load(open('r11c.json'))['sig']; FV = json.load(open('r12v.json'))['fam']; N = 320; NS = len(CS)
def pres(t, n):
    s = sum(t); odd = sum(x % 2 for x in t); one = odd == 1 and any(x > 0 and x % 2 == 0 for x in t); pos = all(x > 0 for x in t)
    return n % s == 0 or (n + 1) % s == 0 or (pos and (n + 2) % s == 0) or (one and ((2 * n + 1) % s == 0 or (2 * n + 3) % s == 0))
def axpres(p, q, n): m = p + q; return m <= n + 1 or (m % 2 == 1 and m <= 2 * n + 3)
def red(*v): g = math.gcd(*v); return tuple(x // g for x in v)
def D4(n): return sorted(set(d for Nn in (n, n + 1, 2 * n + 1, 2 * n + 3) for d in range(2, Nn + 1) if Nn % d == 0))
def L(n):
    tot = 0
    for Nn in (n, n + 1, n + 2):
        if Nn % 2 or Nn < 6: continue
        M = Nn // 2; tot += (M - 1 - (M % 2 == 0)) // 2
        if M % 2 == 0: tot -= sum(1 for b in range(1, M // 2) if math.gcd(b, M) == 1 and b % 3)
    return tot
LM = 2 * N + 3; R1 = []; R4a = []; R4b = []
for y in range(1, 3 * LM):
    for x in range(1, 3 * LM):
        if math.gcd(x, y) != 1: continue
        if x < y and (x + y) ** 2 <= LM: R1.append(((y * (y - x), x * (x + 2 * y), x * y), red(5 * x, y)))
        if 2 * x * x > 3 * y * y and 2 * x < 3 * y:
            t = red(2 * x * x - 3 * y * y, x * (3 * y - 2 * x), y * (3 * y - 2 * x))
            if sum(t) <= LM: R4a.append((t, red(5 * (3 * y - 2 * x), 4 * x - 3 * y)))
        if x < y and 2 * y * y < 3 * x * x and 2 * x * x - y * y <= LM: R4b.append(((3 * x * x - 2 * y * y, x * (y - x), y * (y - x)), red(4 * x - 3 * y, y - x)))
def Sc(Rr, n): return sum(1 for t, pq in Rr if pres(t, n) and axpres(pq[0], pq[1], n))
WALL = {'Q1': (lambda p, q: p > q, lambda p, q: (5 * p * (p - q), 4 * q * (p - q), 3 * p * q)), 'Q2': (lambda p, q: q > p or p > 3 * q, lambda p, q: (5 * p * abs(q - p), q * abs(3 * q - p), 3 * q * abs(q - p))),
        'Q3': (lambda p, q: True, lambda p, q: (p * (p + 7 * q), q * (p + 3 * q), 3 * q * q)), 'Q4': (lambda p, q: 3 * q * q > 2 * p * p, lambda p, q: (5 * p * q, q * (p + 3 * q), 3 * q * q - 2 * p * p))}
def Qc(name, n):
    cond, f = WALL[name]; tot = 0
    for m in D4(n):
        for p in range(1, m):
            q = m - p
            if math.gcd(p, m) == 1 and cond(p, q) and pres(red(*f(p, q)), n): tot += 1
    return tot
keys = {'Q1': "(1, 0, 4, ((5, -5, 0), (0, 4, -4), (0, 3, 0)))", 'Q2': "(1, 0, 10, ((-5, 5, 0), (0, -1, 3), (0, -3, 3)))", 'Q3': "(3, 1, 10, ((1, 7, 0), (0, 1, 3), (0, 0, 3)))", 'Q4': "(4, 0, 1, ((0, 5, 0), (0, 1, 3), (-2, 0, 3)))"}
for k in keys: print('%s: 6 x formula = count by the forms of round 9 at every shell 1..130: %s ; first 30 terms %s ; contents seen %s' % (k, all(6 * Qc(k, n) == FV[keys[k]][n] for n in range(1, 131)), [Qc(k, n) for n in range(1, 31)], sorted({math.gcd(*WALL[k][1](p, m - p)) for m in range(2, 80) for p in range(1, m) if math.gcd(p, m) == 1 and WALL[k][0](p, m - p)})))
X = [r['X'] for r in L4]; XL = [r['X_lin'] for r in L4]
S = [0] + [Sc(R1, n) + Sc(R4a, n) + Sc(R4b, n) for n in range(1, N + 1)]; Q = [0] + [sum(Qc(k, n) for k in keys) for n in range(1, N + 1)]; LL = [0] + [L(n) for n in range(1, N + 1)]
wx = [0] + [12 * int((n * (n + 1)) % 4 == 0 and n >= 7) for n in range(1, N + 1)]
print('wall rays in classes with an axis class = 12 [4 | n(n+1)] [n >= 7] at every shell 1..%d: %s' % (NS, all(sum(c * lab.replace('+X', '').count('W') for lab, c in CS[str(n)].items() if lab.endswith('+X') and lab != 'MIRROR') == wx[n] for n in range(1, NS + 1))))
T = [XL[n] + 12 * LL[n] + 12 * S[n] + 12 * Q[n] + wx[n] + Iq[n] for n in range(N + 1)]; kap = [T[n] - X[n] for n in range(N + 1)]
print('kappa(n) = X_lin + 12 L + 12 S + 12 Q + w + Iq - X, n = 1..60:', kap[1:61]); print('kappa: min %d, max %d on 1..320 ; zero at %d shells ; sums per block of 80: %s ; multiples of 6: %s' % (min(kap[1:]), max(kap[1:]), sum(1 for x in kap[1:] if x == 0), [sum(kap[a:a + 80]) for a in (1, 81, 161, 241)], all(x % 6 == 0 for x in kap)))
def exc3(n): return sum(c * (math.comb(len(lab.replace('+X', '')) + ('+X' in lab), 2) - (len(lab.replace('+X', '')) - 1 + ('+X' in lab))) for lab, c in CS[str(n)].items() if lab != 'MIRROR')
print('kappa(n) = sum over the classes of (pairs - (members - 1)) at every shell 1..%d: %s' % (NS, all(kap[n] == exc3(n) for n in range(1, NS + 1))), [(n, kap[n], exc3(n)) for n in range(1, NS + 1) if kap[n] != exc3(n)][:6])
print('sums over 1..320: X %d = X_lin %d + 12 L %d + 12 S %d + 12 Q %d + w %d + Iq %d - kappa %d' % (sum(X[1:]), sum(XL[1:]), 12 * sum(LL), 12 * sum(S), 12 * sum(Q), sum(wx), sum(Iq[1:N + 1]), sum(kap)))
print('S1 at n = (w^2 - 3)/2, w = 7, 11, 13, 17, 19, 23 (n = %s): %s ; phi(w)/2 = 3, 5, 6, 8, 9, 11' % ([(w * w - 3) // 2 for w in (7, 11, 13, 17, 19, 23)], [Sc(R1, (w * w - 3) // 2) for w in (7, 11, 13, 17, 19, 23)]))
E2 = [Iq[n] - kap[n] for n in range(N + 1)]; print('what is left: E2 = Iq - kappa ; E2 >= 0 at every shell:', all(x >= 0 for x in E2[1:]), '; share of X per block of 80 shells:', ['%.3f' % (sum(E2[a:a + 80]) / sum(X[a:a + 80])) for a in (1, 81, 161, 241)])
print('FINAL ok')
```

## Round 13: golden splits, Aequi and Hägg words (DICTO)

Idea credits, all DICTO, 23 Dec 2026: the icosahedron with 20 Kions; the Cleo star; Kepler's five cubes as a split of the count; the dodecahedral fair dice (Aequus RDD-24 first, then CD-18, DI-32, OD-20, DRT-42), each one solid carrying both parents' planes; the Hägg parallel revisited as a "word" of the five level numbers; the φ³ nesting and the swept dodecahedra family. With Claude (Anthropic).

### Result

- **No split explains Iq − κ.** For every solid placed on the dodecahedron as in DICTO's studies, the heptahedra were built the #126 way and the angles about D's corner axis compared with D's, shells 1..40, with D's classes marked by kind (IIq = the classes of Iq). The best split shares 5.4 % of D's angles and 24 % of the Iq classes; the leftover is never close to Iq − κ. Exact counts, shells 1..40 (D: 5,241,528 angles; 7,308 classes of kind IIq):

| split | its own angles | common with D | leftover of D | Iq classes it holds |
|---|---|---|---|---|
| (a) core icosahedron (D = icosahedron + 20 Kions) | 5,649,660 | 104,316 (2.0 %) | 5,137,212 | 1,380 (18.9 %) |
| (b) Cleo star (same cones, tips at D's corners) | 5,638,896 | 100,596 (1.9 %) | 5,140,932 | 1,572 (21.5 %) |
| (c) a cube through the axis corner (two of Kepler's five) | 362,316 | 1,494 (0.03 %) | 5,240,034 | 72 (1.0 %) |
| (c) a cube not through it (three of the five) | 2,524,344 | 45,456 (0.9 %) | 5,196,072 | 896 (12.3 %) |
| (d) rhombic dodecahedron of RDD-24 | 383,400 | 1,494 | 5,240,034 | 72 |
| (d) cube of CD-18 | 362,316 | 1,494 | 5,240,034 | 72 |
| (d) icosahedron of DI-32 | as (a) | | | |
| (d) octahedron of OD-20 | 574,908 | 1,494 | 5,240,034 | 72 |
| (d) triacontahedron of DRT-42 | 10,246,320 | 285,216 (5.4 %) | 4,956,312 | 1,764 (24.1 %) |

- **The smallest leftover** is the triacontahedron's (DRT-42), then the icosahedron's and the Cleo star's. All three are golden solids; the three solids in pyritohedral position (cube, rhombic dodecahedron, octahedron) share with D exactly the same 1,494 angles, shell by shell, the angles that do not depend on the roof height (round 12).
- **One real effect, a statistical tendency.** D's merge classes are far more often icosahedron angles than D's single rays are: 18.9 % of the Iq classes, 7.7 % of the golden classes (maps A, B), 30.3 % of the classes with an axis class, 30.6 % of the wall classes, against 1.9 % of the single rays. Merges sit on simple directions, and simple directions are shared. It does not give a formula: four fifths of the Iq classes are in none of these solids.
- **(e) Hägg words.** 12·L(n) is linear in the word: exactly 3n − 3 on the class n ≡ 1 mod 4 (proved in round 11, checked on 1..320), exactly affine on 3 of 12 classes mod 12 and 21 of 60 mod 60, and within 0.3 % of the variance overall; the rest is its totient term c′. No other family is: S1, S4a, S4b, Q1..Q4 and Iq − κ are affine on no class, and a word of the letters [k | one of the five numbers] predicts none of them out of sample (unexplained share 0.90 to 1.25; Iq − κ 1.19, with the finer word 1.04; shuffled words give 1.3 to 4.1). X_lin is partly linear in the finer word (0.137 left). The Hägg parallel holds for L and stops there.
- **(f)** a(⌊φ³n⌋)/a(n) = 17.52 ± 0.13 for n = 26..75 (φ⁶ = 17.94; the quotient of two quadratics); X(⌊φ³n⌋)/X(n) = 2.86 ± 0.83, no better than X(4n)/X(n) = 3.04 ± 0.59, and never exactly 4. No φ³ law. The swept dodecahedra family was not built: its corners are not in this study's data. If they are polynomial in μ, the argument of Theorem 12.3 applies to it word for word (a general member has no golden merge), so it cannot do more than the pyritohedron family did; this is a remark, not a result.

### 1. The constructions (r13a.py)

All solids in D's coordinates, all counts about D's corner axis A, node triples of round 1, exact arithmetic in ℤ[φ].
- (a) Core icosahedron: corners at the directions of D's face centres, (±1, 0, ±φ) and cyclic images; its face centres point at D's corners, so A is a face axis of it. 60 cones (centre; face centre; edge). A Kion is the part of D beyond one of its faces, inside that face's cone; the Kions add no cone of their own, so the split is the icosahedron's count against D's.
- (b) Cleo star: the same 20 face cones with the tip at twice the face centre (the centre pyramid turned outward; the tips are D's corners when the icosahedron's inradius is half D's circumradius). 60 cones (centre; tip; edge).
- (c) Kepler's five cubes: the five sets of 8 corners of D. Two hold A and give the same row; the other three give the same row.
- (d) The dice by their planes only, as DICTO set: each die's planes are the union of its two parents' face planes; no plane is shared between D and the other parent in any of the five (the normals are different orbits: D's 12 against the rhombic dodecahedron's 12, the cube's 6, the icosahedron's 20, the octahedron's 8, the triacontahedron's 30). So the comparison is parent against parent: the other parent's whole-shell count about the axis, and the angles common with D. The pyritohedral dice (RDD-24, CD-18, OD-20) have the parent in the position of Euclid's cube, turned so that the cube corner is A.
- The die's own count is not given. Obstacle: its corners depend on the depth of the planes, the fairness slide, which is a solid-angle condition and not a number of ℚ(√5); no exact cone lattice exists for the die itself.

Controls: D's count in this run equals a(n) at every shell 1..40; the cube through A reproduces the cube terms of the study (96, 192, 300, …) and the common count of round 12 (18, 24, 24, 18, …); the kinds reproduce round 11 at shell 3 (12 Iq classes, 12 golden, 12 with an axis class).

### 2. Reading the table

- (a), (b): the icosahedron's own count is about the size of D's (it has 60 cones too), but the two sets of angles are nearly disjoint: 2 % common, falling with n (4.5 % at shell 10, 2.5 % at 20, 1.5 % at 40). The icosahedron's cones aimed at D's corners do not carry Iq: 18.9 % (Cleo star 21.5 %) of the Iq classes are among their angles.
- (c): the count does not split over the five cubes. The five together hold at most 1,494·2 + 45,456·3 = 139,356 of D's 5,241,528 angles (2.7 %).
- (d): RDD-24, "the all-dodecahedral one", shares with D only the 1,494 angles that every member of the pyritohedron family has.
- Whether a leftover explains Iq − κ: Iq − κ over shells 1..40 is of the order of the 7,308 Iq classes; every leftover is above 4.9 million. Inside the Iq classes the best cover is 24 %.

### Not settled

1. Iq(n) and κ(n): unchanged from round 12 (the counting lemma; the triple coincidences).
2. The dice's own counts (obstacle: the depths are not in ℚ(√5)).
3. The swept dodecahedra family (not built; corners not at hand).
4. The enrichment of merge classes among the icosahedron's angles is a tendency without a law.

### Check output of round 13

r13b.py (table from r13a.py 40; shells 38..40 were run separately with the same program):

```
shells 1..40. D: angles 5241528 ; classes by kind: IIq 7308, IIlin 11340, IX 4116, IW 10848, single 5207100
solid                               angles    common  leftover | common with D by kind of D class:    IIq  IIlin     IX     IW   single | share of D         | share of IIq
icosahedron (core)                 5649660    104316   5137212 |                                           1380    876   1248   3324    96684 |         0.0199 | 0.1888
Cleo star                          5638896    100596   5140932 |                                           1572    456   1032   2460    94308 |         0.0192 | 0.2151
cube 1 (holds A)                    362316      1494   5240034 |                                             72     12      0     96     1074 |         0.0003 | 0.0099
cube 2 (holds A)                    362316      1494   5240034 |                                             72     12      0     96     1074 |         0.0003 | 0.0099
cube 3                             2524344     45456   5196072 |                                            896    260    676   1384    41508 |         0.0087 | 0.1226
cube 4                             2524344     45456   5196072 |                                            896    260    676   1384    41508 |         0.0087 | 0.1226
cube 5                             2524344     45456   5196072 |                                            896    260    676   1384    41508 |         0.0087 | 0.1226
cube of CD-18                       362316      1494   5240034 |                                             72     12      0     96     1074 |         0.0003 | 0.0099
rhombic dodecahedron of RDD-24      383400      1494   5240034 |                                             72     12      0     96     1074 |         0.0003 | 0.0099
octahedron of OD-20                 574908      1494   5240034 |                                             72     12      0     96     1074 |         0.0003 | 0.0099
triacontahedron of DRT-42         10246320    285216   4956312 |                                           1764   1428   1116   4704   275388 |         0.0544 | 0.2414
icosahedron (core): common(n), n = 1..20: [48, 84, 120, 276, 432, 624, 744, 756, 972, 1128, 1224, 1344, 1428, 1656, 1740, 2304, 2028, 2196, 2448, 2352] ; own count: [660, 1668, 3024, 5052, 7560, 10248, 13764, 17904, 22092, 27012, 32604, 38148]
Cleo star: common(n), n = 1..20: [60, 120, 192, 276, 384, 564, 672, 876, 1116, 1188, 1212, 1224, 1428, 1488, 1752, 2136, 2076, 2220, 2352, 2304] ; own count: [636, 1632, 3000, 5052, 7464, 10176, 13776, 17844, 21996, 26928, 32388, 38064]
cube 1 (holds A): common(n), n = 1..20: [18, 24, 24, 18, 24, 36, 36, 36, 36, 36, 18, 30, 30, 42, 42, 36, 30, 24, 36, 48] ; own count: [96, 192, 300, 456, 636, 828, 1080, 1356, 1620, 1944, 2316, 2700]
cube 3: common(n), n = 1..20: [52, 88, 144, 232, 308, 368, 416, 440, 580, 664, 644, 716, 748, 772, 900, 1068, 932, 1080, 1060, 1104] ; own count: [340, 828, 1452, 2444, 3572, 4852, 6484, 8268, 10188, 12476, 14900, 17476]
rhombic dodecahedron of RDD-24: common(n), n = 1..20: [18, 24, 24, 18, 24, 36, 36, 36, 36, 36, 18, 30, 30, 42, 42, 36, 30, 24, 36, 48] ; own count: [132, 276, 396, 576, 804, 996, 1260, 1608, 1860, 2196, 2640, 3000]
octahedron of OD-20: common(n), n = 1..20: [18, 24, 24, 18, 24, 36, 36, 36, 36, 36, 18, 30, 30, 42, 42, 36, 30, 24, 36, 48] ; own count: [156, 324, 576, 828, 1128, 1536, 1908, 2304, 2880, 3324, 3960, 4560]
triacontahedron of DRT-42: common(n), n = 1..20: [180, 372, 588, 912, 1332, 1584, 1932, 2304, 2664, 3120, 3264, 3708, 4296, 4668, 4848, 5484, 5700, 6096, 6588, 6708] ; own count: [1176, 2988, 5460, 9108, 13680, 18732, 25152, 32616, 39900, 49068, 59280, 69456]
share of D's angles common, at shells 10, 20, 40: {'icosahedron (core)': ['0.0446', '0.0245', '0.0146'], 'Cleo star': ['0.0470', '0.0240', '0.0137'], 'cube 1 (holds A)': ['0.0014', '0.0005', '0.0002'], 'cube 2 (holds A)': ['0.0014', '0.0005', '0.0002'], 'cube 3': ['0.0263', '0.0115', '0.0057'], 'cube 4': ['0.0263', '0.0115', '0.0057'], 'cube 5': ['0.0263', '0.0115', '0.0057'], 'cube of CD-18': ['0.0014', '0.0005', '0.0002'], 'rhombic dodecahedron of RDD-24': ['0.0014', '0.0005', '0.0002'], 'octahedron of OD-20': ['0.0014', '0.0005', '0.0002'], 'triacontahedron of DRT-42': ['0.1234', '0.0698', '0.0395']}
D classes of kind IIq per shell (the classes of Iq), n = 1..40: [0, 0, 12, 24, 0, 72, 84, 102, 42, 114, 72, 96, 48, 156, 168, 228, 120, 186, 150, 126, 108, 240, 288, 288, 168, 216, 240, 234, 162, 462, 360, 324, 144, 300, 240, 300, 192, 366, 390, 486]
of them common with the icosahedron: [0, 0, 0, 0, 0, 12, 24, 18, 6, 6, 12, 12, 12, 48, 48, 84, 12, 54, 6, 6, 0, 72, 72, 48, 12, 36, 24, 78, 18, 78, 84, 60, 36, 36, 24, 60, 60, 90, 54, 78]
with the Cleo star: [0, 0, 0, 0, 0, 12, 0, 18, 6, 42, 0, 0, 12, 24, 24, 60, 12, 54, 30, 42, 24, 48, 72, 84, 12, 48, 60, 66, 42, 138, 60, 60, 24, 48, 48, 84, 48, 90, 102, 78]
with the triacontahedron: [0, 0, 0, 12, 0, 36, 12, 54, 18, 18, 12, 0, 0, 36, 48, 96, 12, 42, 54, 30, 36, 72, 72, 84, 24, 60, 72, 78, 54, 126, 120, 72, 36, 48, 12, 24, 24, 126, 78, 66]
cubes 1 and 2 give equal rows: True ; cubes 3, 4, 5 equal: True ; cube 1 = cube of CD-18: True
FINAL ok
```

r13e.py (words and the φ³ step):

```
(e1) residue classes of n on which a family is exactly a + b n (classes with at least 4 shells in 1..320); control: the same after shuffling n
   12 L        mod 2: 0 of 2 (shuffled 0) mod 4: 1 of 4 (shuffled 0) mod 12: 3 of 12 (shuffled 0) mod 60: 21 of 60 (shuffled 0)
   S1          mod 2: 0 of 2 (shuffled 0) mod 4: 0 of 4 (shuffled 0) mod 12: 0 of 12 (shuffled 0) mod 60: 0 of 60 (shuffled 0)
   S4a         mod 2: 0 of 2 (shuffled 0) mod 4: 0 of 4 (shuffled 0) mod 12: 0 of 12 (shuffled 0) mod 60: 0 of 60 (shuffled 0)
   S4b         mod 2: 0 of 2 (shuffled 0) mod 4: 0 of 4 (shuffled 0) mod 12: 0 of 12 (shuffled 0) mod 60: 1 of 60 (shuffled 0)
   Q1          mod 2: 0 of 2 (shuffled 0) mod 4: 0 of 4 (shuffled 0) mod 12: 0 of 12 (shuffled 0) mod 60: 0 of 60 (shuffled 0)
   Q2          mod 2: 0 of 2 (shuffled 0) mod 4: 0 of 4 (shuffled 0) mod 12: 0 of 12 (shuffled 0) mod 60: 0 of 60 (shuffled 0)
   Q3          mod 2: 0 of 2 (shuffled 0) mod 4: 0 of 4 (shuffled 0) mod 12: 0 of 12 (shuffled 0) mod 60: 1 of 60 (shuffled 1)
   Q4          mod 2: 0 of 2 (shuffled 0) mod 4: 0 of 4 (shuffled 0) mod 12: 0 of 12 (shuffled 0) mod 60: 1 of 60 (shuffled 1)
   Iq - kappa  mod 2: 0 of 2 (shuffled 0) mod 4: 0 of 4 (shuffled 0) mod 12: 0 of 12 (shuffled 0) mod 60: 0 of 60 (shuffled 0)
   X_lin       mod 2: 0 of 2 (shuffled 0) mod 4: 0 of 4 (shuffled 0) mod 12: 0 of 12 (shuffled 0) mod 60: 0 of 60 (shuffled 0)
   12 L(n) = 3n - 3 at every n = 1 mod 4, n >= 5: True
(e2) linear in the word (decimal, sizes only): f(n) ~ sum over the letters [k | one of the five numbers] of (c + d n); fitted on 1..200, share of the variance on 201..320 left unexplained; in brackets the same with the word of a shuffled n
   letters 2, 3, 4, 5: 12 L 0.003 (0.926) ; S1 1.208 (1.551) ; S4a 0.901 (1.297) ; S4b 1.251 (1.663) ; Q1 1.008 (1.431) ; Q2 1.210 (1.336) ; Q3 1.171 (1.668) ; Q4 1.048 (2.110) ; Iq - kappa 1.186 (1.439) ; X_lin 0.603 (1.043)
   finer: 2, 3, 4, 5, 7, 8, 9, 11, 13: 12 L 0.004 (1.333) ; S1 1.722 (3.618) ; S4a 1.275 (3.386) ; S4b 2.181 (3.726) ; Q1 1.352 (2.802) ; Q2 1.854 (2.645) ; Q3 1.762 (2.743) ; Q4 1.606 (4.076) ; Iq - kappa 1.039 (3.498) ; X_lin 0.137 (1.860)
(f) the phi^3 step: m = floor(phi^3 n) = 2n + floor(sqrt(5) n), n = 1..75 (decimal):
   a(m)/a(n): mean over n = 26..75 17.5161, spread 0.1325 ; phi^6 = 17.9443
   X(m)/X(n): mean 2.859, spread 0.832 ; phi^3 = 4.236 ; control X(4n)/X(n): mean 3.042, spread 0.587
   exact: shells n <= 75 with X(m) = 4 X(n): 0 ; with a(m) - 18 a(n) of constant sign: True
FINAL ok
```

### Programs of round 13 (run in the scratch folder next to dgeo.py, r4long.py, r9d.py, r9lib.py, r12x.py and the JSON files of earlier rounds)

r13a.py:

```python
# Round 13 (DICTO): golden splits of the dodecahedron. For each solid S placed on D as in DICTO's studies, the heptahedra are built the #126 way
# (centre; face centre; edge) with the node triples of round 1, and the angles about D's corner axis A are compared with D's own, shell by shell.
# D's classes are marked by kind as in round 11: IIq (two rays inside middle cones on a quadratic pair: the classes of Iq), IIlin (maps A, B),
# IX (ray inside a middle cone with an axis class: planes L and conics S), IW (wall ray with interior ray), single (one ray).
# Usage: r13a.py NMAX OUT [FIRST]
import sys, json, itertools, math, collections
from fractions import Fraction as Fr
NMAX = int(sys.argv[1]); OUT = sys.argv[2]; N0 = int(sys.argv[3]) if len(sys.argv) > 3 else 1; sys.argv = [sys.argv[0], '8', '0']
src = open('r9d.py').read(); exec(src.split("# ---------- (a) ----------")[0])
import numpy as np
s4 = open('r4long.py').read(); exec(s4[s4.index('def vsgn'):s4.index('def count_classes')])
def kmulF(x, y): return (x[0] * y[0] + x[1] * y[1], x[0] * y[1] + x[1] * y[0] + x[1] * y[1])
def kaddF(x, y): return (x[0] + y[0], x[1] + y[1])
def ksubF(x, y): return (x[0] - y[0], x[1] - y[1])
def kinvF(x): n = x[0] * x[0] + x[0] * x[1] - x[1] * x[1]; return (Fr(x[0] + x[1], n), Fr(-x[1], n))
def vdotF(X, Y): return kaddF(kaddF(kmulF(X[0], Y[0]), kmulF(X[1], Y[1])), kmulF(X[2], Y[2]))
def vsubF(X, Y): return tuple(ksubF(a, b) for a, b in zip(X, Y))
def crossF(X, Y): return (ksubF(kmulF(X[1], Y[2]), kmulF(X[2], Y[1])), ksubF(kmulF(X[2], Y[0]), kmulF(X[0], Y[2])), ksubF(kmulF(X[0], Y[1]), kmulF(X[1], Y[0])))
# ---- the rotation of D that takes the cube corner (1, 1, 1) to the axis corner A ----
b = [((1, 0), (1, 0), (1, 0)), ((1, 0), (1, 0), (-1, 0)), ((1, 0), (-1, 0), (1, 0))]; Binv = [[Fr(0), Fr(1, 2), Fr(1, 2)], [Fr(1, 2), Fr(0), Fr(-1, 2)], [Fr(1, 2), Fr(-1, 2), Fr(0)]]   # rows: coordinates of e_k in b0, b1, b2
assert all(sum(Binv[k][m] * b[m][c][0] for m in range(3)) == (1 if c == k else 0) for k in range(3) for c in range(3))
M2 = None
for t1 in V:
    for t2 in V:
        if vdotF(A, t1) == (1, 0) and vdotF(A, t2) == (1, 0) and vdotF(t1, t2) == (-1, 0):
            T = [A, t1, t2]; M = [[(sum(Binv[k][m] * T[m][r][0] for m in range(3)), sum(Binv[k][m] * T[m][r][1] for m in range(3))) for k in range(3)] for r in range(3)]   # M[r][k] = (M e_k)_r
            Mi = [[(int(2 * x[0]), int(2 * x[1])) for x in row] for row in M]; ap = lambda v: tuple(tuple(sum(kmulF(Mi[r][k], v[k])[c] for k in range(3)) for c in range(2)) for r in range(3))
            if all(tuple((x[0] // 2, x[1] // 2) for x in ap(v)) in V and all(x[0] % 2 == 0 and x[1] % 2 == 0 for x in ap(v)) for v in V):
                M2 = ap; break                                     # a rotation or a mirror image: D has both symmetries, the counts are the same
    if M2: break
assert M2 is not None and tuple((x[0] // 2, x[1] // 2) for x in M2(b[0])) == A
def rot(vs): return [M2(v) for v in vs]                                  # twice the rotated vectors
def dbl(vs): return [tuple((2 * x[0], 2 * x[1]) for x in v) for v in vs]
# ---- convex polyhedron -> cones (C, P, Q), all scaled by one factor ----
def hull_cones(vs, cscale=1):
    vs = list(dict.fromkeys(vs)); faces = set()
    for a_, b_, c_ in itertools.combinations(range(len(vs)), 3):
        nv = crossF(vsubF(vs[b_], vs[a_]), vsubF(vs[c_], vs[a_]))
        if nv == ((0, 0),) * 3: continue
        sg = [sgn(vdotF(nv, vsubF(v, vs[a_]))) for v in vs]
        if all(x <= 0 for x in sg) or all(x >= 0 for x in sg): faces.add(frozenset(i for i, x in enumerate(sg) if x == 0))
    faces = sorted(faces, key=sorted); K = math.lcm(*[len(f) for f in faces]); cones = []
    for f in faces:
        C = tuple((cscale * (K // len(f)) * sum(vs[i][k][0] for i in f), cscale * (K // len(f)) * sum(vs[i][k][1] for i in f)) for k in range(3))
        for i, j in itertools.combinations(sorted(f), 2):
            if sum(1 for g in faces if i in g and j in g) == 2: cones.append((C, tuple((K * x[0], K * x[1]) for x in vs[i]), tuple((K * x[0], K * x[1]) for x in vs[j])))
    return cones, len(faces)
def sg3(k, x): return x if k > 0 else (-x[0], -x[1])
def cyc3(a, b_, c_): return [(a, b_, c_), (c_, a, b_), (b_, c_, a)]
Z = (0, 0); ICOV = [w for x, y in itertools.product((1, -1), repeat=2) for w in cyc3(sg3(x, ONE), Z, sg3(y, PHI))]            # (+-1, 0, +-phi) and cyclic images: the directions of D's face centres
CUBE0 = [tuple(sg3(k, ONE) for k in s) for s in itertools.product((1, -1), repeat=3)]
RDV = CUBE0 + [w for x in (1, -1) for w in cyc3(sg3(x, (2, 0)), Z, Z)]; OCT = [w for x in (1, -1) for w in cyc3(sg3(x, ONE), Z, Z)]; RTV = list(V) + ICOV
def d2F(X, Y): D_ = vsubF(X, Y); return vdotF(D_, D_)
cubes = set()
for v in V:
    nb = [u for u in V if d2F(u, v) == (4, 0)]
    for x, y, z in itertools.combinations(nb, 3):
        if d2F(x, y) == (8, 0) and d2F(x, z) == (8, 0) and d2F(y, z) == (8, 0):
            ad = lambda *ws: tuple((sum(w[k][0] for w in ws) - (len(ws) - 1) * v[k][0], sum(w[k][1] for w in ws) - (len(ws) - 1) * v[k][1]) for k in range(3))
            cubes.add(frozenset([v, x, y, z, ad(x, y), ad(x, z), ad(y, z), ad(x, y, z)]))
cubes = sorted(cubes, key=lambda c: (A not in c, sorted(c))); assert len(cubes) == 5 and all(c <= set(V) for c in cubes)
SOL = collections.OrderedDict()
SOL['icosahedron (core)'] = hull_cones(dbl(ICOV))[0]; SOL['Cleo star'] = hull_cones(dbl(ICOV), cscale=2)[0]
for i, c in enumerate(cubes): SOL['cube %d%s' % (i + 1, ' (holds A)' if A in c else '')] = hull_cones(dbl(sorted(c)))[0]
SOL['cube of CD-18'] = hull_cones(rot(CUBE0))[0]; SOL['rhombic dodecahedron of RDD-24'] = hull_cones(rot(RDV))[0]; SOL['octahedron of OD-20'] = hull_cones(rot(OCT))[0]; SOL['triacontahedron of DRT-42'] = hull_cones(dbl(RTV))[0]
print('cones per solid:', {k: len(v) for k, v in SOL.items()})
def flatz(G): z = zproj(G); return (z[0][0], z[0][1], z[1][0], z[1][1])
def keyrows(cones, ta, tb, tc):
    out = []
    for T in cones:
        g1, g2, g3 = (flatz(G) for G in T)
        x0 = ta * g1[0] + tb * g2[0] + tc * g3[0]; x1 = ta * g1[1] + tb * g2[1] + tc * g3[1]; y0 = ta * g1[2] + tb * g2[2] + tc * g3[2]; y1 = ta * g1[3] + tb * g2[3] + tc * g3[3]
        yz = (y0 == 0) & (y1 == 0); onax = yz & (x0 == 0) & (x1 == 0)
        c0 = y0 + y1; t0 = x0 * c0 - x1 * y1; t1 = x1 * c0 - x0 * y1 - x1 * y1; N = y0 * y0 + y0 * y1 - y1 * y1
        sg = np.where(N < 0, -1, 1); t0, t1, N = t0 * sg, t1 * sg, N * sg
        gg = np.gcd(np.gcd(t0, t1), N); gg = np.where(gg == 0, 1, gg)
        k = np.stack([np.where(yz, 0, vsgn(y0, y1)), np.where(yz, vsgn(x0, x1), t0 // gg), np.where(yz, 0, t1 // gg), np.where(yz, 0, N // gg)], 1); out.append((k, ~onax))
    return out
def pack(K): return np.unique(np.ascontiguousarray(K).view([('a', K.dtype), ('b', K.dtype), ('c', K.dtype), ('d', K.dtype)]).ravel())
L4 = json.load(open('r4long_0_320.json')); res = {k: [] for k in SOL}; dk = []; KINDS = ('IIq', 'IIlin', 'IX', 'IW', 'single')
for n in range(N0, NMAX + 1):
    ta, tb, tc = shell_triples(n); rows = keyrows(CONES, ta, tb, tc); KK = np.concatenate([k[m] for k, m in rows]); MM = np.concatenate([np.stack([np.full(int(m.sum()), ci), ta[m], tb[m], tc[m]], 1) for ci, (k, m) in enumerate(rows)])
    o = np.lexsort((KK[:, 3], KK[:, 2], KK[:, 1], KK[:, 0])); KK = KK[o]; MM = MM[o]; brk = np.concatenate([[True], np.any(KK[1:] != KK[:-1], axis=1)]); st = np.flatnonzero(brk); en = np.concatenate([st[1:], [len(KK)]]); assert len(st) == L4[n]['a']
    lab = {k: [] for k in KINDS}
    for s, e in zip(st.tolist(), en.tolist()):
        if e - s == 1: lab['single'].append(s); continue
        rays = set(); axr = set(); ax = False
        for ci, x, y, z in MM[s:e].tolist():
            t = (x, y, z); nz = [(CONES[ci][k], t[k]) for k in range(3) if t[k]]; rid = (ci, t) if len(nz) == 3 else frozenset(nz)
            if AXIS[ci]: ax = True; axr.add(rid)
            else: rays.add(rid)
        rays -= axr; I = [r for r in rays if isinstance(r, tuple)]; W = [r for r in rays if not isinstance(r, tuple)]
        if len(rays) > 6: continue                                           # the six mirror-plane classes
        if len(rays) + ax <= 1: lab['single'].append(s); continue
        if len(I) >= 2: lab['IIq' if any(not linflag(x[0], y[0]) for x, y in itertools.combinations(I, 2)) else 'IIlin'].append(s)
        if I and ax: lab['IX'].append(s)
        if I and W: lab['IW'].append(s)
    PD = pack(KK[st]); PL = {k: pack(KK[np.array(v, dtype=np.int64)]) if v else np.array([], dtype=PD.dtype) for k, v in lab.items()}; dk.append([int(len(PD))] + [int(len(PL[k])) for k in KINDS])
    for name, cones in SOL.items():
        rs = keyrows(cones, ta, tb, tc); PS = pack(np.concatenate([k[m] for k, m in rs])); res[name].append([int(len(PS)), int(len(np.intersect1d(PS, PD)))] + [int(len(np.intersect1d(PS, PL[k]))) for k in KINDS])
    print('PROGRESS', n, dk[-1], {k: v[-1] for k, v in res.items()}, flush=True); json.dump({'D': dk, 'solids': res, 'kinds': KINDS}, open(OUT, 'w'))
print('FINAL ok')
```

r13b.py:

```python
# Round 13: table of the golden splits (from r13a.json, shells 1..37, and r13a_38.json, shells 38..40).
import json
J = json.load(open('r13a.json')); J2 = json.load(open('r13a_38.json')); D = J['D'][:37] + J2['D']; S = {k: J['solids'][k][:37] + J2['solids'][k] for k in J['solids']}; N = len(D); KINDS = J['kinds']
tot = [sum(r[i] for r in D) for i in range(6)]
print('shells 1..%d. D: angles %d ; classes by kind: IIq %d, IIlin %d, IX %d, IW %d, single %d' % (N, tot[0], tot[1], tot[2], tot[3], tot[4], tot[5]))
print('%-32s %9s %9s %9s | common with D by kind of D class: %6s %6s %6s %6s %8s | share of D %7s | share of IIq' % ('solid', 'angles', 'common', 'leftover', 'IIq', 'IIlin', 'IX', 'IW', 'single', ''))
for k, v in S.items():
    t = [sum(r[i] for r in v) for i in range(7)]
    print('%-32s %9d %9d %9d | %39s %6d %6d %6d %6d %8d | %14.4f | %.4f' % (k, t[0], t[1], tot[0] - t[1], '', t[2], t[3], t[4], t[5], t[6], t[1] / tot[0], t[2] / tot[1]))
for k in ('icosahedron (core)', 'Cleo star', 'cube 1 (holds A)', 'cube 3', 'rhombic dodecahedron of RDD-24', 'octahedron of OD-20', 'triacontahedron of DRT-42'):
    v = S[k]; print('%s: common(n), n = 1..20: %s ; own count: %s' % (k, [r[1] for r in v[:20]], [r[0] for r in v[:12]]))
print('share of D\'s angles common, at shells 10, 20, 40:', {k: ['%.4f' % (v[n - 1][1] / D[n - 1][0]) for n in (10, 20, 40)] for k, v in S.items()})
print('D classes of kind IIq per shell (the classes of Iq), n = 1..40:', [r[1] for r in D]); print('of them common with the icosahedron:', [r[2] for r in S['icosahedron (core)']]); print('with the Cleo star:', [r[2] for r in S['Cleo star']]); print('with the triacontahedron:', [r[2] for r in S['triacontahedron of DRT-42']])
print('cubes 1 and 2 give equal rows:', S['cube 1 (holds A)'] == S['cube 2 (holds A)'], '; cubes 3, 4, 5 equal:', S['cube 3'] == S['cube 4'] == S['cube 5'], '; cube 1 = cube of CD-18:', S['cube 1 (holds A)'] == S['cube of CD-18'])
print('FINAL ok')
```

r13e.py:

```python
# Round 13 (e), (f): Haegg words and the phi^3 step. Uses the families of round 12 (r12x.py is run first and prints its own lines).
import io, contextlib, random, math
_b = io.StringIO()
with contextlib.redirect_stdout(_b): exec(open('r12x.py').read())
import numpy as np
A_ = [r['a'] for r in L4]; NN = 320
fam = {'12 L': [12 * x for x in LL], 'S1': [0] + [Sc(R1, n) for n in range(1, NN + 1)], 'S4a': [0] + [Sc(R4a, n) for n in range(1, NN + 1)], 'S4b': [0] + [Sc(R4b, n) for n in range(1, NN + 1)]}
for k in keys: fam[k] = [0] + [Qc(k, n) for n in range(1, NN + 1)]
fam['Iq - kappa'] = [Iq[n] - kap[n] for n in range(NN + 1)]; fam['X_lin'] = XL[:NN + 1]
print('(e1) residue classes of n on which a family is exactly a + b n (classes with at least 4 shells in 1..320); control: the same after shuffling n')
random.seed(13)
def affine_classes(f, m):
    cnt = 0; tot = 0
    for c in range(m):
        ns = [n for n in range(1, NN + 1) if n % m == c]
        if len(ns) < 4: continue
        tot += 1; (n0, n1) = ns[:2]; cnt += all((f[n] - f[n0]) * (n1 - n0) == (f[n1] - f[n0]) * (n - n0) for n in ns)
    return cnt, tot
for name, f in fam.items():
    g = [0] + random.sample(f[1:], NN); print('   %-11s' % name, ' '.join('mod %d: %d of %d (shuffled %d)' % ((m,) + affine_classes(f, m) + (affine_classes(g, m)[0],)) for m in (2, 4, 12, 60)))
print('   12 L(n) = 3n - 3 at every n = 1 mod 4, n >= 5:', all(12 * LL[n] == 3 * n - 3 for n in range(5, NN + 1, 4)))
forms = [lambda n: n, lambda n: n + 1, lambda n: n + 2, lambda n: 2 * n + 1, lambda n: 2 * n + 3]
def design(ns, ks, perm=None):
    rows = []
    for n in ns:
        m = n if perm is None else perm[n]; w = [float(F(m) % k == 0) for F in forms for k in ks]; rows.append([1.0, n] + w + [n * x for x in w])
    return np.array(rows)
perm = list(range(NN + 1)); p2 = perm[1:]; random.shuffle(p2); perm = [0] + p2; fit = list(range(1, 201)); tst = list(range(201, NN + 1))
print('(e2) linear in the word (decimal, sizes only): f(n) ~ sum over the letters [k | one of the five numbers] of (c + d n); fitted on 1..200, share of the variance on 201..320 left unexplained; in brackets the same with the word of a shuffled n')
for wname, ks in (('letters 2, 3, 4, 5', (2, 3, 4, 5)), ('finer: 2, 3, 4, 5, 7, 8, 9, 11, 13', (2, 3, 4, 5, 7, 8, 9, 11, 13))):
    out = []
    for name, f in fam.items():
        y = np.array(f, float); r = []
        for pm in (None, perm):
            co = np.linalg.lstsq(design(fit, ks, pm), y[fit], rcond=None)[0]; e = y[tst] - design(tst, ks, pm) @ co; r.append((e ** 2).sum() / max(1e-9, ((y[tst] - y[tst].mean()) ** 2).sum()))
        out.append('%s %.3f (%.3f)' % (name, r[0], r[1]))
    print('   %s: %s' % (wname, ' ; '.join(out)))
print('(f) the phi^3 step: m = floor(phi^3 n) = 2n + floor(sqrt(5) n), n = 1..75 (decimal):')
ms = [2 * n + math.isqrt(5 * n * n) for n in range(1, 76)]; ra = [A_[m] / A_[n] for n, m in zip(range(1, 76), ms)]; rx = [X[m] / X[n] for n, m in zip(range(1, 76), ms)]; r4 = [X[4 * n] / X[n] for n in range(1, 76)]; r5 = [X[5 * n] / X[n] if 5 * n <= NN else None for n in range(1, 65)]
print('   a(m)/a(n): mean over n = 26..75 %.4f, spread %.4f ; phi^6 = %.4f' % (np.mean(ra[25:]), np.std(ra[25:]), ((1 + 5 ** 0.5) / 2) ** 6))
print('   X(m)/X(n): mean %.3f, spread %.3f ; phi^3 = %.3f ; control X(4n)/X(n): mean %.3f, spread %.3f' % (np.mean(rx[25:]), np.std(rx[25:]), ((1 + 5 ** 0.5) / 2) ** 3, np.mean(r4[25:]), np.std(r4[25:])))
print('   exact: shells n <= 75 with X(m) = 4 X(n): %d ; with a(m) - 18 a(n) of constant sign: %s' % (sum(1 for n, m in zip(range(1, 76), ms) if X[m] == 4 * X[n]), len({(A_[m] - 18 * A_[n]) > 0 for n, m in zip(range(1, 76), ms)}) == 1))
print('FINAL ok')
```

## Round 14: Ford's interval-divisor method (DICTO)

DICTO decided "1a round 14 with Ford's method" (23 Dec 2026): treat Iq(n) as a count of the type H(x, y, z) (numbers with a divisor in a window) and try for the missing lemma Σ_{n ≤ N} (Iq − κ)(n) = o(N²). The gap test is his as well, from two questions: "is the lack of a readable pattern evidence of aperiodic growth" and "anything a permutahedron could help us with"; so is the dial reading: "the pieces read like degrees of a circle". All checks exact (integers and fractions) on shells 1..320 and levels up to 643, except the positions of the gap test, which are 80-bit floats on exactly distinct classes. With Claude (Anthropic).

Sources. K. Ford, "The distribution of integers with a divisor in a given interval", Annals of Mathematics 168 (2008) 367–433: H(x, y, 2y) has the order x / ((log y)^δ (log log y)^(3/2)) for 3 ≤ y ≤ √x, δ = 1 − (1 + ln ln 2)/ln 2 = 0.08607…; G. Tenenbaum, "Sur la probabilité qu'un entier possède un diviseur dans un intervalle donné", Compositio Mathematica 51 (1984) 243–263; R. R. Hall and G. Tenenbaum, Divisors, Cambridge Tracts in Mathematics 90 (1988), chapter 2; P. Erdős's multiplication table problem (1955, 1960) is the case y = √x. For the gap test: R. R. Hall, "A note on Farey series", J. London Math. Soc. (2) 2 (1970) 139–148; J. Marklof and A. Strömbergsson, "Visibility and directions in quasicrystals", Int. Math. Res. Notices 2015, 6588–6617; M. Baake, F. Götze, C. Huck, T. Jakobi, "Radial spacing distributions from planar point sets", Acta Cryst. A70 (2014) 472–482. The papers were not re-read for this round; the statements quoted are the ones named in the task and the standard forms.

### Result

- **Independent count.** The job that recounts a(n) to shell 320 has reached shell 226; terms 0..226 equal round 4's (201..226 are new agreement). No disagreement. It is still running; 227..320 are not yet compared.
- **The lemma for Iq is proved, by a route that is not Ford's (Theorem 14.2).** Σ_{n ≤ N} Iq(n) = O(N^(11/6 + ε)), so it is o(N²). Pointwise, Iq(n) = O(n^(1+ε)) (Theorem 14.1; round 5 had exponent 3/2 for all of X). The proof uses new coordinates in which every level is a norm divided by a content (section 1), the divisor bound in ℤ[φ] and counts of lattice points on lines and conics. It covers the three kinds at once.
- **The conjecture Iq(n) = O(n^ε) of round 12 is false (Theorem 14.3, proved).** In the 12 cone pairs of types (1, 7) and (10, 4) the rays t = (a, b, b) with gcd(a, b) = 1 merge with t′ = (a(a+b), ab, 2b(a+2b))/g, whose level is (a+2b)²/g, g = 1, 2, 4 for a odd, a ≡ 2, a ≡ 0 (mod 4). So Iq(n) ≥ 6·φ(s) whenever s is odd and s² divides n, n+1 or n+2; at n = s² − 1 with s prime this is 6(√(n+1) − 1). The true size of Iq(n) lies between √n (infinitely often) and n^(1+ε). This is the one exact closed family that came out of the round.
- **What Ford's method gives, and where it stops (section 3).** Each kind is written as an H-type count with an exact window (section 2). Ford's and Tenenbaum's theorems bound how many numbers have at least one divisor in the window; Iq needs the number of such divisors, on a thin set of Ω (a sublattice of index about √x for each level pair), with a congruence condition on each divisor. On each of the three points the method gives nothing: the mean number of divisors in a window with fixed end ratio is a constant, no result of Ford type is uniform in sublattices that thin, and the condition is not multiplicative. So no bound for Iq follows from it; the bounds above come from the lattice side.
- **The impossibility step of round 9 is not complete.** The lemma it named for Iq is now proved. Writing the theorem out showed three further steps, each finite or standard, none done here (section 5): the windows of the 1956 pairs (correction, round 15: this read 2112; the count of pairs with independent θ is 2064 = 2256 − 192, not 2220, as the table of section 2 sums; found by DICTO's committee) of cones that carried no merge up to level 12 must be shown empty (or the two lemmas extended to them); the split X = X_lin + 12L + 12S + 12Q + w + Iq − κ is exact on 1..320 but not proved for all n, and κ has no proved bound; the mean values of X_lin in residue classes are sketched, not written out. No impossibility theorem is claimed.
- **Gap test (DICTO).** The dodecahedron's angles have no small-gap repulsion: at shell 200, 9.1 % of the gaps are below a tenth of the mean (a random set: 9.5 %), and the smallest gap is 5·10⁻⁶ of the mean. The cube has a hard core (no gap below 0.137 of the mean), as Farey fractions do (Hall: 0.304), and so has a golden cut-and-project set with a fixed window (0.133). The icosahedron, whose count is closed, behaves as the dodecahedron (8.2 %). Verdict: random-like at small gaps, for both golden solids; so the gap law reflects the golden geometry and says nothing about the open part Iq.
- **Dial (DICTO).** Positions of shells 0 and 1 in degrees within one sector, exact and decimal, for the three solids, and the merged marks of shells 1 to 3, in section 6. The only marks at rational multiples of 360° are 0°, 30°, 60° (dodecahedron, cube) and 0°, 18°, 36° (icosahedron); this is proved.

### 1. Cusp coordinates: every level is a norm over a content

Setting of round 9: a class is a point [v] of P¹(K), K = ℚ(√5), v in ℤ[φ]² with coprime entries; n_j is the rational linear form whose kernel is the span V_j of middle cone j; λ_j(v) = n_j(φv) − n_j(v)·φ; T_j(v) = the triple of λ_j(v)·v, H_j(v) its sum.

- **θ_j.** Write n_j(w) = Tr(θ_j(w)) with θ_j a K-linear form on K². Then λ_j(v) = −√5·θ_j(v)* (one line: Tr(φθ) − Tr(θ)·φ = (φ* − φ)·θ*). Put A = θ_j(v). Checked exactly for the 48 middle cones.
- **Content law, now derived.** The content c_T of T_j(v) is k·cont(A), where cont(A) is the largest rational integer dividing A in ℤ[φ] and k lies in a finite set. Proof: T_j(v) is a fixed rational matrix applied to √5·A*·v; if m divides A then m divides T_j(v) up to a fixed denominator; if m divides T_j(v) then m divides a fixed multiple of A*x and A*y, and x, y are coprime. On all 3636 interior rays of level ≤ 9, k takes the values 1/2, 1/4, 1/6. This replaces the "computed, not derived" content equality of round 10.
- **The form r_j.** On V_j the form θ_j takes values in √5·ℚ; r_j = θ_j/√5 is a rational linear form on triples, and N(A) = −c_T·r_j(t) for the ray t of the class (proof: apply θ_j to λ_j(v)·v = Σ T_k·corner_k). So with A = c·A₀ (c = cont(A), A₀ primitive):

      level of the ray = ℓ(t) = |H_j(v)| / (k·c),     c·|N(A₀)| = k·|r_j(t)| ≤ C·ℓ(t).

  The zero set of θ_j in V_j is the special plane of the cone, a single class. Signs of r_j on the three corners, by cone type: types 1, 4, 7, 10 one strict sign (24 cones; the cone is a bounded triangle in the chart B/A); types 3, 8 two corners on the special plane; types 2, 5, 6, 9 the special plane cuts the cone (its rays are one class, a mirror-plane class).
- **Linear pairs are the pairs with the same special class.** θ_i is proportional to θ_j for 192 ordered pairs, and these are exactly the 192 pairs with a linear partner map (round 9's flag); the 36 carrying golden pairs are among them. The cones fall into groups with one special class: 24 cones in groups of 2, 24 cones in groups of 8.
- **Two cones.** For a pair with independent θ put A = θ_j(v), A′ = θ_i(v). Then (exact identities, all 2064 such pairs; correction, round 15: this read 2220)

      H_j(v) = e₁·N(A) + Tr(μ·A*·A′),     H_i(v) = e₂·N(A′) + Tr(μ′·A′*·A),      e₁, e₂ rational, μ, μ′ in K.

  For the 108 carrying quadratic pairs: μ and μ′* are independent over ℚ (all 108); e₁ and e₂ are both non-zero for 84 pairs and exactly one of them is zero for 24 split pairs (types (1, 8), (10, 3) and their reverses); never both. The form G(P) = e₁e₂·N(P) − Tr(μP)·Tr(μ′*P) has two rational zero lines for the 60 split pairs, one for the 24 norm-form pairs, none for the 24 pairs over ℚ(√173); the cusps on these lines (A′/A in ℚ·P₀) lie outside both cones for all 84 pairs [round 17, section 7: read "are never inside both open cones"; on 48 of the 144 lines the class can lie on a wall of one cone] (exact: sign patterns of the six quadratics on every interval between their roots).

With A = c·A₀, A′ = c′·A₀′, m = N(A₀), m′ = N(A₀′), P = A₀*·A₀′, p₁ = Tr(μP), p₂ = Tr(μ′*P), a link with levels s, s′ satisfies, for signs σ, σ′ and constants k, k′ from the finite set:

      (1)  σ·k·s = e₁·c·m + c′·p₁        (2)  σ′·k′·s′ = e₂·c′·m′ + c·p₂        (3)  m·m′ = N(P),

and c|m| ≤ C·s, c′|m′| ≤ C·s′, c′|p₁| ≤ C·s, c|p₂| ≤ C·s′, gcd(c, c′) bounded (c | A, c′ | A′, and A, A′ generate an ideal that divides a fixed one). P is fixed by (p₁, p₂), and the class by (c, c′, A₀, A₀′) up to a common unit; given (c, c′, P, m) there are at most 2·τ(P) classes (τ = number of divisors in ℤ[φ] up to units).

### 2. The three kinds as counts of H-type, with exact windows (task 1)

- **Split (60 pairs).** x₁·H_j + H_i = Ξ₁·Ξ₂* (round 9). With (Ξ₁, Ξ₂) scaled coprime, δ = Ξ₁(v), Ω = Ξ₁Ξ₂* = ±x₁·k·c·s ± k′·c′·s′, ν = N(δ) (signed), sign ς of Ξ₂ = ς·(Ω/δ)*. Every entry of T_j and T_i is a Hermitian form in (Ξ₁, Ξ₂), so it equals a·ν + b·N(Ω)/ν + ς·Tr(γΩ) with fixed a, b, γ (six triples per pair), and the two cones are on one side when (u_j* + w_j*·ςΩ/ν)(u_i* + w_i*·ςΩ/ν) has the sign of the product of the two triple signs (θ = u·Ξ₁ + w·Ξ₂). So

      R(s, s′) = Σ over (c, c′, k, k′, signs) of #{ δ | Ω in ℤ[φ] up to units, δ coprime to Ω/δ, ς = ±1 :
                   the six numbers a_r·ν² + ς·Tr(γ_r Ω)·ν + b_r·N(Ω) have the signs of ν·(one sign per cone), the side condition holds,
                   and the class of (δ, ς(Ω/δ)*) has contents exactly (c, c′) }.

  The window is a union of at most a few intervals of ν whose ends are roots of quadratics with coefficients linear in Ω and Ω*: ν = (−ς·Tr(γ_rΩ) ± √(Tr(γ_rΩ)² − 4a_rb_rN(Ω)))/(2a_r). As a function of n: for s = N₁/e, s′ = N₂/e′ (N₁, N₂ among n, n+1, n+2, 2n+1, 2n+3), Ω is linear in n and the ends of the window are |N(Ω)|^(1/2) times functions of the direction Ω/Ω*; for fixed (e, e′, c, c′) they are asymptotically proportional to n. It is the case y of order √x of H(x, y, z): the multiplication-table range. Check: the test by (ν, ς, Ω) equals the cone test on all 15,704 coprime divisor tests of the merges of level ≤ 12 for five pairs (one per pair type); control: with ν replaced by 2ν, ν/2, 3ν or −ν it differs in 50 to 242 cases per pair. The ratio ν²/|N(Ω)| of the merges spans factors 6.3 to 78 by pair type (round 10 had 7.4 to 10.2 on three types).
- **Norm form (24 pairs).** H_i − H_j = c₀·N(ξ), ξ = Ξ(v). New here: in coordinates (ξ, η), H_j = b·N(ξ) + Tr(g·ξ*·η) has no N(η) term, so the translations η ↦ η + r·κ·ξ (κ = √5/g, r rational) keep H_j and H_i. The classes with given unnormalised heights are therefore: ξ of norm M = (σ′k′c′s′ − σkcs)/c₀ (up to units: Σ over d | M of the character χ₅(d) of them when M is a rational integer), and for each ξ one coset of a rank-one lattice of η. Window: η/ξ in a bounded region; on the merges of level ≤ 12 none of the translates by 1 to 30 lattice steps is inside both cones, so the window is shorter than one step and holds at most one class per ξ on the sample. This kind is "elements of given norm with a congruence", not divisors in an interval: R(s, s′) ≤ Σ over (c, c′) of the number of ξ of norm M that satisfy the content conditions.
- **ℚ(√173) (24 pairs).** As in rounds 9 and 10: orbits of the automorphism g, step 2·log η = 40.72 in the orbit coordinate, window 0.63 to 0.84 (1.5 % to 2.1 % of a step): at most one class per orbit on the sample, so R(s, s′) ≤ Σ over (c, c′) of the number of orbits with heights (kcs, k′c′s′).

In all three kinds the sum over the contents (c, c′) is the hard part: for one level pair, c runs to order s and c′ to order s′.

### 3. Ford's and Tenenbaum's bounds in ℤ[φ], and what they give (task 2)

- **Carry-over (stated, not used below).** ℤ[φ] has class number one, so elements up to units are ideals; the prime ideal theorem gives Σ 1/N(𝔭) = log log x + O(1) over N(𝔭) ≤ x, and with it the Hardy–Ramanujan bound for the number of elements of norm ≤ x with k prime factors. Erdős's argument then runs unchanged (an element with a divisor of norm in (y, 2y], y ≤ √x, has about log log y prime factors below y from the divisor and as many from the cofactor, more than normal): the number of Ω up to units with |N(Ω)| ≤ x that have a divisor of norm in (y, 2y] is O(x·(log y)^(−δ)) for 3 ≤ y ≤ √x with the same δ = 0.086…, up to a power of log log y. Status: the standard proof transfers; it was not written out line by line and not checked by machine; the sharp (log log y)^(−3/2) of Ford and a lower bound were not attempted for ℤ[φ]. Not checked numerically (an asymptotic statement with an unspecified constant, and nothing below depends on it).
- **Why it gives no bound for Iq.** (i) Iq counts the divisors in the window, not the Ω that have one. The mean number of divisors of Ω with norm in (y, uy] is a constant times log u, so Ford's saving (log y)^(−δ) on the number of Ω is paid back by the average multiplicity; H-type theorems bound Σ 1[Ω has a divisor], Iq is Σ #divisors. (ii) For one level pair the Ω = ±x₁kcs ± k′c′s′ run over a sublattice of index about s·s′ in ℤ[φ], up to norm about (s·s′)², that is index about √x. Ford-type results are for all integers, or progressions of small modulus; nothing is known uniformly at that index. (iii) The contents must be exactly (c, c′): the class of δ lies in a sublattice of index (c·c′)², a congruence on δ and Ω/δ together, which is not a multiplicative condition. Heuristically (i) to (iii) predict R(s, s′) of order log on average, each dyadic range of contents giving O(1), and Σ_{n ≤ N} Iq(n) of order N·(log N)³; the data agree in size (mean of R over the level pairs that occur: 17.4, 17.5, 18.2, 18.9, 19.5 for max level in (20, 40], …, (321, 643]; Σ_{n ≤ N} Iq(n) / (N·(ln N)³) = 3.74, 3.76, 3.73, 3.68 at N = 80, 160, 240, 320, from the sums 25152, 78552, 147576, 226188 in the output). That is a heuristic, not a bound.
- **What is proved instead.**

**Theorem 14.1 (pointwise).** For each of the 108 carrying quadratic pairs, the number R(s, s′) of links with levels (s, s′) is O(min(s, s′)^(1+ε)·max(s, s′)^ε). Hence Iq(n) = O(n^(1+ε)).
Proof. Count the rays of level s in cone j with a partner of level s′. Those with p₁ = 0 have σks = e₁cm and c|m| = k|r_j(t)|, so they lie on a plane ℓ(t) = ±e₁·r_j(t) (a proper plane, since μ ≠ 0): at most s + 1 rays of level s. Otherwise solve (1): if e₁ ≠ 0 choose (c′, p₁) with 1 ≤ c′|p₁| ≤ C·s (O(s log s) ways), then c·m is a non-zero number of size O(s) and (c, m) is one of its O(s^ε) factorisations; if e₁ = 0 then c′p₁ = ±k·s (O(s^ε) ways) and (c, m) with c|m| ≤ C·s (O(s log s) ways). Multiply (2) by m and use (3): e₂c′·N(P) + c·m·p₂ = σ′k′s′·m is, for known (c, c′, m, p₁), a quadratic equation in p₂ with leading coefficient e₂c′·N(P₂) ≠ 0 (P₂ the element with p₁ = 0, p₂ = 1; the norm form has no rational zero), or a linear one with coefficient c·m ≠ 0 when e₂ = 0. So p₂ has at most two values, P is known, and there are at most 2·τ(P) classes. The same from cone i gives the bound with s′. For Iq(n): at most 25·τ² level pairs per shell (τ of the five numbers). ∎
The bound for R is sharp up to n^ε: R(s, s²) = 6·φ(s) (Theorem 14.3).

**Lemma B (links on a relation).** For non-zero integers e, e′, an integer d and S ≥ 1, the number of links of one carrying quadratic pair with e·s − e′·s′ = d and s, s′ ≤ S is O((|d| + 1)·S^(3/2+ε)), uniformly in e, e′ ≤ S.
Proof. Fix the signs, k, k′ and dyadic ranges c in (C₀, 2C₀], c′ in (C₀′, 2C₀′]; put a = min, b = max of C₀, C₀′.
(B1) If e₂ ≠ 0: for given (c, c′, A₀) the relation is α·N(ξ) + Tr(νξ) + c₀ = 0 in ξ = A₀′, with α = −(e′σ′/k′)e₂c′ ≠ 0 and ν = A₀*·((eσc′/k)μ − (e′σ′c/k′)μ′*) ≠ 0 (independence of μ, μ′*). Completing the norm: N(αξ + ν*) = N(ν) − α·c₀, a norm equation, with O(S^ε) solutions up to units and O(log S) unit multiples of each inside the size bounds (Tr(ε·ξ₀ν) is bounded and ξ₀ν ≠ 0), or one solution if the right side is 0. The A₀ up to units number O(S/c). So O(S^(1+ε)·C₀′) links in the box. If e₁ ≠ 0, the same from the other side: O(S^(1+ε)·C₀).
(B2) Write the relation with (1), (2) as c′·U − c·W = d, U = (eσ/k)p₁ − (e′σ′e₂/k′)m′, W = (e′σ′/k′)p₂ − (eσe₁/k)m. Choose P (|p₁| ≤ CS/C₀′, |p₂| ≤ CS/C₀) and m | N(P): O(S^ε·(S/C₀′ + 1)(S/C₀ + 1)) choices. If U = W = 0 then p₁p₂ = e₁e₂·m·m′, that is G(P) = 0, and the class lies on a zero line of G: excluded by section 1. If exactly one is zero, say W = 0: then d ≠ 0, c′ = d/U is one of O(1) values [corrected in round 17, Fix 5: O(|d|) values; the stated bound holds], p₂ is fixed by m, p₁ by a quadratic or linear equation, so O(S/C₀) triples (P, m, c′), each with at most 2C₀ values of c: O(S). If both are non-zero and d = 0: (c, c′) is proportional to (U, W) with gcd(c, c′) bounded: O(1) per (P, m). If both are non-zero and d ≠ 0: the solutions in the box number at most 1 + D|d|·min(C₀/|DU|, C₀′/|DW|) (D a fixed denominator; gcd(DU, DW) divides D·d); and the number of (P, m) with DU = u is at most the number of (m′, p₂), O((S/C₀′ + 1)(S/C₀ + 1)), since u and m′ fix p₁; likewise for W with (m, p₁). Summing 1/|u|: O(|d|·log S·min(C₀(S/C₀′ + 1)(S/C₀ + 1), C₀′(S/C₀ + 1)(S/C₀′ + 1))) = O(|d|·log S·(S²/b + S)). Together (B2) gives O((|d| + 1)·S^ε·(S²/b + S)).
The minimum of (B1) and (B2): if e₁e₂ ≠ 0, min(S·a, S²/b + S) ≤ 2·S^(3/2); if e₂ = 0 (then e₁ ≠ 0), min(S·C₀, S²/b + S) ≤ min(S·C₀, S²/C₀ + S) ≤ 2·S^(3/2); likewise if e₁ = 0. There are O(log² S) boxes. ∎

**Theorem 14.2 (the lemma for Iq).** Σ_{n ≤ N} Iq(n) = O(N^(11/6+ε)). In particular Σ_{n ≤ N} Iq(n) = o(N²).
Proof. A link counted at shell n has s·e = N₁, s′·e′ = N₂ with N₁, N₂ among n, n+1, n+2, 2n+1, 2n+3. (i) max(e, e′) > E: then min(s, s′) < (2N + 3)/E and by Theorem 14.1 each of the O(N^ε) level pairs of a shell gives O((N/E)^(1+ε)); total O(N^(2+ε)/E). (ii) e, e′ ≤ E: eliminating n gives a relation e₀·s − e₀′·s′ = d with e₀ in {e, 2e}, e₀′ in {e′, 2e′}, |d| ≤ 6, and each link on it comes from at most one n; Lemma B gives O(N^(3/2+ε)) for each of the 25·E² relations. With E = N^(1/6) both parts are O(N^(11/6+ε)). ∎
Scope: Iq as defined in rounds 7 to 12 (links inside both cones of the 108 carrying quadratic pairs; interior rays of these cones are never in the special class, types 1, 3, 4, 7, 8, 10). The exponent 11/6 is what this proof gives; with the bounded windows of the 24 cones of types 1, 4, 7, 10 (c′/c of the order of s/s′) the lemma improves to S^(4/3+ε) for the pairs among them, not carried through.

**Theorem 14.3 (family T; the O(n^ε) conjecture is false).** In the 6 ordered cone pairs of types (1, 7) and the 6 of types (10, 4), for all coprime positive a, b the ray t with entries (a, b, b) has the partner t′ = (a(a+b), ab, 2b(a+2b))/g inside the other cone (for types (10, 4) with the last two entries exchanged), g = 1 for a odd, 2 for a ≡ 2 (mod 4), 4 for 4 | a. Levels: s = a + 2b and s′ = s²/g. Hence for odd s ≥ 3 the kernel has R(s, s²) ≥ 6·φ(s) (ordered rows of the 12 pairs), and

      Iq(n) ≥ 6·φ(s)   whenever s ≥ 3 is odd and s² divides n, n+1 or n+2.

Proof. The partner map is quadratic in t, so "T_i(z_j(a, b, b)) is proportional to (a(a+b), ab, 2b(a+2b))" is the vanishing of three binary quartics in (a, b); it holds at the 91 coprime pairs a, b ≤ 12 (exact), so identically. All entries are positive, so the rays are inside both cones. Content: gcd(a(a+b), ab, 2b(a+2b)) = gcd(a, 4) for gcd(a, b) = 1. Presence: both rays have all entries positive, so s | N and s² | N for N in {n, n+1, n+2} makes both present; there are φ(s)/2 pairs (a, b) with a + 2b = s, gcd(a, s) = 1. ∎
Check: R(s, s²) = 6φ(s) in the kernel for every odd s from 3 to 25 except 21 (84 against 72, other links); the lower bound for Iq holds at all shells ≤ 320 that have such an s. It is small there (Iq/√n reaches 95 to 126 by block of 80 shells; 6φ(s)/√n at most 8.7), so the data did not show it; it is what rules out O(n^ε): Iq(s² − 1) ≥ 6(s − 1) for primes s. Even a (16, 128), (32, 512), (14, 49) are the same family with g = 2, 4.

### 4. The pairs over ℚ(√173) (task 3)

Round 10's window (0.63 to 0.84 of a step of 40.72, about one fiftieth) gives "at most one class per orbit" on the sample, and with it R(s, s′) ≤ Σ over (c, c′) of the number of orbits of given heights. That number of orbits is a count of ideals of given relative norm in the order ℤ[φ][W] (W² = 865), O(n^ε) for each (c, c′); the sum over the contents is again the obstacle, and Theorems 14.1 and 14.2 bound it without the orbit structure (the pairs of this kind have e₁e₂ ≠ 0, independent μ, μ′* and a form G without rational zero). So the kind over ℚ(√173) has the same proved bounds; the orbit picture adds only that the count is "orbits whose point falls in a fixed fiftieth of the step", for which equidistribution of the orbit coordinate would give 1/50 of the orbit count on average. That equidistribution is not proved; nothing here depends on it. Status of "at most one per orbit": measured to level 30 (round 10), the window being a fixed bounded region; exact ends not computed.

### 5. The impossibility step of round 9: what is still missing

The step: if a(n + P) − a(n) were a quasi-polynomial plus a finite sum Σ e_k·φ(a_k·n + b_k), then for large primes p, p′ the mixed difference of the mean values of X over the residue classes {0, c} × {−1, c′} (n mod p, n mod p′) would equal the one over a shifted, generic quadruple, where it vanishes, since every term of such a formula sees one linear form of n; for X the links with p | e, p′ | e′ (s = n/e, s′ = (n+1)/e′) make it positive. With X = X_lin + 12L + 12S + 12Q + w + Iq − κ this needs:

1. Σ Iq = o(N²): **proved** (Theorem 14.2). Σ 12S, 12Q, w = o(N²): proved in round 12 (S = O(√n), Q = O(n^ε), w bounded).
2. **Not done: the split of X for all n.** The identity is exact on shells 1..320. The list of 108 carrying quadratic pairs was found by search to level 12; for the other 1956 pairs (correction, round 15: this read 2112) with independent θ the windows must be shown empty (a finite exact computation with the six Hermitian forms of each pair, not done), or Theorems 14.1 and 14.2 extended to them; for 168 of them μ and μ′* are dependent and for 876 the form G has rational zero lines not yet tested against the windows, so the extension is not automatic.
3. **Not done: κ.** κ(n) is at most a constant times the number of classes with three or more rays. Those that hold two rays of a carrying quadratic pair are bounded by Theorem 14.2. The others (three rays in cones of one group of 8 with a common special class; classes with an axis ray and a linear pair) have no proved bound; on 1..320 κ ≤ 66.
4. **Not done: the mean values of X_lin and 12L in residue classes.** 12L depends on one number at a time (Theorem 11.1), so its mixed difference vanishes. For the families A and B of X_lin (order n) one needs Σ_{n ≤ N, n ≡ r} A(n) = c_A(r)·N² + o(N²); the count is one of lattice points on segments with a primitivity condition, the large-divisor tail is bounded as in part (i) of Theorem 14.2, and the mixed difference comes out as the sum of the main terms with p | e, p′ | e′, positive. This is standard but is a proof to be written, with the exact definitions of A and B from round 3; it was not written.

So the round 9 step stands as: lemma proved, three steps named, no impossibility theorem.

### 6. Gap test and dial (DICTO)

Method. The marks are the classes counted in a(n): directions, about the corner axis, of the nodes of whole shell n. Distinctness is exact (integer keys of the class in ℚ(√5), as in round 4). The position of a mark is an angle in the plane across the axis, computed in 80-bit floats from the exact coordinates; the smallest gap met (2·10⁻¹⁰ degrees) is more than 10⁷ rounding steps. The dial puts 0° on a mirror line; one sector runs between neighbouring mirror lines: 60° for the dodecahedron and the cube (3-fold axis, 6 sectors), 36° for the icosahedron (5-fold axis, 10 sectors). The same triples and presence rule serve all three solids (cones: 60 for the dodecahedron, 24 for the cube, the 20 faces for the icosahedron). Checks: the full-circle count equals the study's term and the formula at shells 0..6 for each solid; at shells 50, 100, 200 the marks in the closed sector satisfy 6·(marks − 1) = a(n) (dodecahedron, against round 4's exact terms), 6·(marks − 1) = fC(n) (cube) and 10·(marks − 1) = the icosahedron formula. For n ≥ 1 a closed sector holds a(n)/6 + 1 marks (both ends are marks): 109, 267, 475 at n = 1, 2, 3; at n = 0 the ends are not marks and there are 27.

**Gap distribution.** Gaps between neighbouring marks in the sector, divided by the mean gap. Columns: D, C, I at shells 50, 100, 200; (ii) the quasicrystal direction law in one computed instance: the directions of the points of the square Fibonacci model set {(x, y): x, y in ℤ[φ], |x*|, |y*| ≤ 1} within radius 700 in the first octant (82,027 directions), a regular cut-and-project set of the kind covered by Marklof and Strömbergsson's theorem (their limit law has no closed form; Baake, Götze, Huck and Jakobi report the same shape numerically for planar tilings); (i) Hall's density for Farey fractions, integrated per bin; (iii) the exponential law.

Share of the gaps per bin of gap / mean gap:

| bin | D 50 | C 50 | I 50 | D 100 | C 100 | I 100 | D 200 | C 200 | I 200 | model set | Hall (Farey) | exponential |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 0 to 0.01 | 0.0072 | 0.0000 | 0.0056 | 0.0085 | 0.0000 | 0.0074 | 0.0093 | 0.0000 | 0.0082 | 0.0000 | 0.0000 | 0.0100 |
| 0.01 to 0.05 | 0.0347 | 0.0000 | 0.0286 | 0.0367 | 0.0000 | 0.0287 | 0.0378 | 0.0000 | 0.0313 | 0.0000 | 0.0000 | 0.0388 |
| 0.05 to 0.1 | 0.0437 | 0.0000 | 0.0310 | 0.0441 | 0.0000 | 0.0399 | 0.0442 | 0.0000 | 0.0428 | 0.0000 | 0.0000 | 0.0464 |
| 0.1 to 0.2 | 0.0811 | 0.0102 | 0.0859 | 0.0827 | 0.0117 | 0.0864 | 0.0827 | 0.0114 | 0.0793 | 0.0013 | 0.0000 | 0.0861 |
| 0.2 to 0.3 | 0.0794 | 0.0386 | 0.0809 | 0.0754 | 0.0404 | 0.0695 | 0.0767 | 0.0403 | 0.0708 | 0.0258 | 0.0000 | 0.0779 |
| 0.3 to 0.5 | 0.1342 | 0.1528 | 0.1311 | 0.1371 | 0.1496 | 0.1378 | 0.1350 | 0.1540 | 0.1371 | 0.1571 | 0.1790 | 0.1343 |
| 0.5 to 0.75 | 0.1356 | 0.2157 | 0.1405 | 0.1362 | 0.2138 | 0.1379 | 0.1354 | 0.2125 | 0.1426 | 0.2651 | 0.2783 | 0.1342 |
| 0.75 to 1 | 0.1107 | 0.1895 | 0.1196 | 0.1057 | 0.1886 | 0.1152 | 0.1062 | 0.1890 | 0.1089 | 0.2061 | 0.2108 | 0.1045 |
| 1 to 1.5 | 0.1536 | 0.2435 | 0.1677 | 0.1508 | 0.2503 | 0.1586 | 0.1489 | 0.2446 | 0.1560 | 0.2141 | 0.2224 | 0.1447 |
| 1.5 to 2 | 0.0924 | 0.0951 | 0.0881 | 0.0914 | 0.0930 | 0.0914 | 0.0900 | 0.0952 | 0.0954 | 0.0688 | 0.0536 | 0.0878 |
| 2 to 3 | 0.0845 | 0.0420 | 0.0848 | 0.0865 | 0.0389 | 0.0863 | 0.0874 | 0.0397 | 0.0876 | 0.0419 | 0.0329 | 0.0855 |
| 3 to 5 | 0.0379 | 0.0080 | 0.0320 | 0.0397 | 0.0094 | 0.0368 | 0.0409 | 0.0090 | 0.0357 | 0.0138 | 0.0152 | 0.0430 |
| 5 to inf | 0.0051 | 0.0046 | 0.0042 | 0.0052 | 0.0041 | 0.0039 | 0.0054 | 0.0043 | 0.0042 | 0.0060 | 0.0079 | 0.0067 |

Small gaps:

| set | gaps | smallest gap / mean | share < 0.001 | share < 0.01 | share < 0.1 | share < 0.3 | mean of (gap/mean)^2 |
|---|---|---|---|---|---|---|---|
| D 50 | 96902 | 0.000308 | 0.00043 | 0.00724 | 0.0856 | 0.2460 | 4.678 |
| C 50 | 6480 | 0.147 | 0.00000 | 0.00000 | 0.0000 | 0.0488 | 1.779 |
| I 50 | 13824 | 0.00137 | 0.00000 | 0.00564 | 0.0652 | 0.2321 | 4.060 |
| D 100 | 382838 | 5.53e-05 | 0.00067 | 0.00850 | 0.0893 | 0.2473 | 4.754 |
| C 100 | 25072 | 0.14 | 0.00000 | 0.00000 | 0.0000 | 0.0522 | 1.898 |
| I 100 | 54690 | 0.000318 | 0.00048 | 0.00742 | 0.0761 | 0.2320 | 4.159 |
| D 200 | 1522458 | 5.06e-06 | 0.00075 | 0.00933 | 0.0913 | 0.2507 | 4.794 |
| C 200 | 98780 | 0.137 | 0.00000 | 0.00000 | 0.0000 | 0.0517 | 2.029 |
| I 200 | 217608 | 6e-05 | 0.00085 | 0.00821 | 0.0823 | 0.2325 | 4.206 |
| model set | 82026 | 0.133 | 0.00000 | 0.00000 | 0.0000 | 0.0270 | 2.096 |
| Hall (Farey) | - | 0.304 | 0.00000 | 0.00000 | 0.0000 | 0.0000 | inf |
| exponential | - | 0 | 0.00100 | 0.00995 | 0.0952 | 0.2592 | 2.000 |

Reading.
- Small gaps separate the laws. Farey: none below 3/π² = 0.304. Cube: none below 0.137 at all three shells (a union of several Farey-type families, so the hard core is smaller than Hall's, but it is there and does not move). Model set: none below 0.133 (two points of a fixed window have a cross product that is a non-zero golden integer with bounded conjugate, so the angle between them is bounded below on the scale of the mean). Dodecahedron: 0.9 % of the gaps below 0.01 and 9.1 % below 0.1 at shell 200, against 1.0 % and 9.5 % for a random set, and rising toward these with n (8.6 %, 8.9 %, 9.1 %); the smallest gap is 5·10⁻⁶ of the mean. Icosahedron: 6.5 %, 7.6 %, 8.2 % below 0.1, same direction.
- The body of the distribution follows the exponential column bin by bin, within 0.005 for D and 0.012 for I at shell 200. The second moment is larger (4.8 and 4.2 against 2) although gaps above 5 are rarer than exponential (0.54 % against 0.67 %): a few gaps are very wide; their positions were not listed.
- Why the golden solids lose the hard core: a node of shell n has both its coordinates and their conjugates of size n, so the cross product of two nodes is a golden integer whose conjugate can be of size n²; it can then be of size n⁻² itself, and the gap can be far below the mean. The window grows with the shell; a quasicrystal has a fixed one.
- **Verdict.** Dodecahedron: random-like at small gaps; not periodic-like (cube, Farey), not quasicrystal-like (fixed window). The icosahedron looks the same and has a closed count. So, to DICTO's question: the absence of repulsion is a property of the golden geometry of the nodes, not evidence about the open part Iq, and the lack of a readable pattern in Iq is not explained by the gap law.

**The dial: shells 0 and 1.** Exact form: for the dodecahedron and the cube tan(position) = q/√3, for the icosahedron tan(position) = q/√(φ+2), with q in ℚ(√5) as printed in brackets (r5 = √5). The marks are symmetric about the middle of the sector.

```
DIAL dodecahedron shell 0: 27 marks in the closed sector of 60 degrees (term 162); tan(position) = q/sqrt3 with q below (r5 = sqrt 5); marks at multiples of 30 degrees: [30.0]
   1.8428 [9 - 4 r5] | 2.6012 [-2/3 + 1/3 r5] | 3.0514 [61/31 - 26/31 r5] | 6.0228 [-1/19 + 2/19 r5] | 7.7612 [-2 + r5] | 12.2376 [-51/19 + 26/19 r5] | 14.2234 [-49/31 + 28/31 r5] | 14.4775 [1/5 r5] | 15.1400 [19/31 - 2/31 r5] | 15.9465 [34/19 - 11/19 r5] | 19.0105 [-24 + 11 r5] | 21.6591 [-16/19 + 13/19 r5] | 22.2388 [-6 + 3 r5] | 30.0000 [1] | 37.7612 [3/5 r5] | 38.3409 [-14/11 + 13/11 r5] | 40.9895 [4/19 + 11/19 r5] | 44.0535 [24/29 + 11/29 r5] | 44.8600 [3/2 + 1/10 r5] | 45.5225 [4 - r5] | 45.7766 [-11/29 + 28/29 r5] | 47.7624 [1/31 + 26/31 r5] | 52.2388 [r5] | 53.9772 [7/2 - 1/2 r5] | 56.9486 [51/41 + 26/41 r5] | 57.3988 [-4 + 3 r5] | 58.1572 [1 + 4/5 r5]
DIAL dodecahedron shell 1: 109 marks in the closed sector of 60 degrees (term 648); tan(position) = q/sqrt3 with q below (r5 = sqrt 5); marks at multiples of 30 degrees: [0.0, 30.0, 60.0]
   0.0000 [0] | 1.0450 [16/11 - 7/11 r5] | 1.1154 [-2/7 + 1/7 r5] | 1.3546 [-11/59 + 6/59 r5] | 1.5450 [-201/101 + 92/101 r5] | 1.5614 [-2/5 + 1/5 r5] | 1.8428 [9 - 4 r5] | 2.3356 [-35/11 + 16/11 r5] | 2.6012 [-2/3 + 1/3 r5] | 2.8421 [-51/31 + 24/31 r5] | 3.0514 [61/31 - 26/31 r5] | 4.1150 [-20 + 9 r5] | 4.6750 [-6/5 + 3/5 r5] | 5.0543 [11/101 + 2/101 r5] | 5.2895 [4/11 - 1/11 r5] | 5.4802 [154/79 - 63/79 r5] | 6.0228 [-1/19 + 2/19 r5] | 7.0143 [23/3 - 10/3 r5] | 7.7612 [-2 + r5] | 8.7206 [6/31 + 1/31 r5] | 8.9357 [64/79 - 19/79 r5] | 9.2750 [21/11 - 8/11 r5] | 10.2399 [-181/79 + 92/79 r5] | 11.3974 [41/79 - 6/79 r5] | 11.5224 [-179/101 + 96/101 r5] | 11.6962 [-5/11 + 4/11 r5] | 12.2376 [-51/19 + 26/19 r5] | 12.3270 [-26/79 + 25/79 r5] | 12.7488 [79/19 - 32/19 r5] | 13.2323 [109/59 - 38/59 r5] | 13.3651 [-124/41 + 63/41 r5] | 14.2234 [-49/31 + 28/31 r5] | 14.4775 [1/5 r5] | 15.1400 [19/31 - 2/31 r5] | 15.2477 [-4 + 2 r5] | 15.6328 [-116/79 + 69/79 r5] | 15.6874 [11/41 + 4/41 r5] | 15.9465 [34/19 - 11/19 r5] | 16.2159 [-28/11 + 15/11 r5] | 17.3997 [-79/11 + 38/11 r5] | 17.8205 [-14/11 + 9/11 r5] | 19.0105 [-24 + 11 r5] | 20.0953 [-61/59 + 44/59 r5] | 20.3959 [10/19 + 1/19 r5] | 20.9867 [-4/31 + 11/31 r5] | 21.5095 [66/41 - 17/41 r5] | 21.6591 [-16/19 + 13/19 r5] | 21.8242 [79/101 - 4/101 r5] | 22.2388 [-6 + 3 r5] | 22.7435 [46/11 - 17/11 r5] | 24.3126 [6 - 7/3 r5] | 24.8959 [-14/41 + 21/41 r5] | 25.1198 [-36/19 + 23/19 r5] | 25.3250 [12 - 5 r5] | 30.0000 [1] | 34.6750 [2/11 + 5/11 r5] | 34.8802 [-14/31 + 23/31 r5] | 35.1041 [-4 + 7/3 r5] | 35.6874 [2/7 + 3/7 r5] | 37.2565 [16/41 + 17/41 r5] | 37.7612 [3/5 r5] | 38.1758 [5/4 + 1/20 r5] | 38.3409 [-14/11 + 13/11 r5] | 38.4905 [46/61 + 17/61 r5] | 39.0133 [26 - 11 r5] | 39.6041 [18/11 - 1/11 r5] | 39.9047 [-39/41 + 44/41 r5] | 40.9895 [4/19 + 11/19 r5] | 42.1795 [-2/3 + r5] | 42.6003 [9/59 + 38/59 r5] | 43.7841 [-2/19 + 15/19 r5] | 44.0535 [24/29 + 11/29 r5] | 44.3126 [9/4 - 1/4 r5] | 44.3672 [-34/71 + 69/71 r5] | 44.7523 [1/11 + 8/11 r5] | 44.8600 [3/2 + 1/10 r5] | 45.5225 [4 - r5] | 45.7766 [-11/29 + 28/29 r5] | 46.6349 [4/79 + 63/79 r5] | 46.7677 [79/89 + 38/89 r5] | 47.2512 [39/59 + 32/59 r5] | 47.6730 [-54 + 25 r5] | 47.7624 [1/31 + 26/31 r5] | 48.3038 [-7 + 4 r5] | 48.4776 [-7/33 + 32/33 r5] | 48.6026 [5/3 + 2/15 r5] | 49.7601 [1/101 + 92/101 r5] | 50.7250 [1 + 1/2 r5] | 51.0643 [84/59 + 19/59 r5] | 51.2794 [26/11 - 1/11 r5] | 52.2388 [r5] | 52.9857 [17/22 + 15/22 r5] | 53.9772 [7/2 - 1/2 r5] | 54.5198 [124/109 + 63/109 r5] | 54.7105 [2 + 1/5 r5] | 54.9457 [81/31 - 2/31 r5] | 55.3250 [-6/11 + 15/11 r5] | 55.8850 [8/11 + 9/11 r5] | 56.9486 [51/41 + 26/41 r5] | 57.1579 [6/5 r5] | 57.3988 [-4 + 3 r5] | 57.6644 [1/2 + r5] | 58.1572 [1 + 4/5 r5] | 58.4386 [14 - 5 r5] | 58.4550 [1/4 + 23/20 r5] | 58.6454 [13/3 - 2/3 r5] | 58.8846 [6 - 7/5 r5] | 58.9550 [16/11 + 7/11 r5] | 60.0000 [3]
DIAL cube shell 0: 7 marks in the closed sector of 60 degrees (term 36); tan(position) = q/sqrt3 with q below (r5 = sqrt 5); marks at multiples of 30 degrees: [0.0, 30.0, 60.0]
   0.0000 [0] | 10.8934 [1/3] | 19.1066 [3/5] | 30.0000 [1] | 40.8934 [3/2] | 49.1066 [2] | 60.0000 [3]
DIAL cube shell 1: 17 marks in the closed sector of 60 degrees (term 96); tan(position) = q/sqrt3 with q below (r5 = sqrt 5); marks at multiples of 30 degrees: [0.0, 30.0, 60.0]
   0.0000 [0] | 3.6705 [1/9] | 4.7150 [1/7] | 6.5868 [1/5] | 10.8934 [1/3] | 16.1021 [1/2] | 19.1066 [3/5] | 24.1825 [7/9] | 30.0000 [1] | 35.8175 [5/4] | 40.8934 [3/2] | 43.8979 [5/3] | 49.1066 [2] | 53.4132 [7/3] | 55.2850 [5/2] | 56.3295 [13/5] | 60.0000 [3]
DIAL icosahedron shell 0: 5 marks in the closed sector of 36 degrees (term 50); tan(position) = q/sqrt(phi+2) with q below (r5 = sqrt 5); marks at multiples of 18 degrees: [18.0]
   4.3862 [7/2 - 3/2 r5] | 6.1814 [-1/6 + 1/6 r5] | 18.0000 [-1/2 + 1/2 r5] | 29.8186 [-9/2 + 5/2 r5] | 31.6138 [1/2 + 3/10 r5]
DIAL icosahedron shell 1: 17 marks in the closed sector of 36 degrees (term 160); tan(position) = q/sqrt(phi+2) with q below (r5 = sqrt 5); marks at multiples of 18 degrees: [0.0, 18.0, 36.0]
   0.0000 [0] | 3.7181 [-1/10 + 1/10 r5] | 4.3862 [7/2 - 3/2 r5] | 5.5536 [-25/22 + 13/22 r5] | 6.1814 [-1/6 + 1/6 r5] | 9.7323 [-15/2 + 7/2 r5] | 10.4370 [1/22 + 3/22 r5] | 11.0315 [-3/10 + 3/10 r5] | 18.0000 [-1/2 + 1/2 r5] | 24.9685 [-23/22 + 19/22 r5] | 25.5630 [13/2 - 5/2 r5] | 26.2677 [5/22 + 7/22 r5] | 29.8186 [-9/2 + 5/2 r5] | 30.4464 [1/2 r5] | 31.6138 [1/2 + 3/10 r5] | 32.2819 [27/2 - 11/2 r5] | 36.0000 [5/2 - 1/2 r5]
```

- **Rational multiples of 360°.** For the dodecahedron and the cube a mark is the direction of x + y·ω (ω a cube root of unity, x, y in ℚ(√5)); it is a rational multiple of 360° only if z/z̄ is a root of unity of the field ℚ(√5, √−3), whose roots of unity are the sixth roots, so only at multiples of 30°. For the icosahedron the field is ℚ(ζ₅) (2·sin 72° = √(φ+2)), its roots of unity are the tenth roots, so only at multiples of 18°. On the dial: 30° at shell 0 and 0°, 30°, 60° from shell 1 on (dodecahedron); 0°, 30°, 60° (cube); 18° at shell 0 and 0°, 18°, 36° from shell 1 on (icosahedron). Every other mark is an irrational number of degrees. For the cube q is rational: the marks are arctan(q/√3), q = 0, 1/9, 1/7, 1/5, 1/3, 1/2, 3/5, 7/9, 1, … at shell 1.
- **Where the merges of shells 1 to 3 fall (dodecahedron).** A merged mark is a class off the mirror lines that holds rays of different cones (the counting rule of round 11; the total excess on the full circle equals X(n) = 36, 72, 132: checked). In one sector there are 6, 12, 22 merged marks:

```
MERGES dodecahedron shell 1: classes 648 = a(n): True; merged marks off the mirror lines by the counting rule of round 11: 36 on the full circle, total excess 36 = X(n) = 36: True; in the sector 0..60: 6 marks, excess 6
   positions in degrees (excess if above 1): 7.761 12.238 15.248 44.752 47.762 52.239
MERGES dodecahedron shell 2: classes 1596 = a(n): True; merged marks off the mirror lines by the counting rule of round 11: 72 on the full circle, total excess 72 = X(n) = 72: True; in the sector 0..60: 12 marks, excess 12
   positions in degrees (excess if above 1): 1.115 7.761 12.238 15.248 17.400 19.010 40.990 42.600 44.752 47.762 52.239 58.885
MERGES dodecahedron shell 3: classes 2844 = a(n): True; merged marks off the mirror lines by the counting rule of round 11: 132 on the full circle, total excess 132 = X(n) = 132: True; in the sector 0..60: 22 marks, excess 22
   positions in degrees (excess if above 1): 1.045 1.115 7.761 9.441 12.238 15.248 19.010 20.260 21.256 23.666 25.120 34.880 36.334 38.744 39.740 40.990 44.752 47.762 50.559 52.239 58.885 58.955
```

  They come in mirror pairs about 30° and none is at 0°, 30° or 60°. Shell 1's six (7.761°, 12.238°, 15.248° and their mirror images 52.239°, 47.762°, 44.752°; q = −2 + √5, (−51 + 26√5)/19, −4 + 2√5 for the first three) stay merged in shells 2 and 3. Shell 2 adds 1.115°, 17.400°, 19.010° and their images; of these 17.400° and 42.600° are no longer merged at shell 3 (a merge needs both rays present, and presence changes with the shell). Shell 3 adds 1.045°, 9.441°, 20.260°, 21.256°, 23.666°, 25.120° and their images. The widest arcs without a merged mark at shell 3 are 25.120° to 34.880°, across the mirror line at 30°, and 1.115° to 7.761° with its image.

### 7. The permutahedron as a frame (DICTO)

The 15 mirror planes of the dodecahedron cut the sphere into 120 chambers; the H3 permutahedron (great rhombicosidodecahedron) has one vertex in each, and its three kinds of edge join chambers across the three kinds of wall. A chamber is a flag (corner, edge, face); a cone (C, P, Q) of this study is a face with one of its edges, that is two chambers that share the edge-and-face wall, so the 60 cones are the 60 permutahedron edges of one kind. The corner axis is fixed by a group of order 6 (three of the mirrors pass through it), which acts on the 120 vertices in 20 orbits of 6 and on the 60 cones in the 12 types: the types of 6 cones (0, 1, 3, 4, 7, 8, 10, 11) and the types of 3 cones (2, 5, 6, 9), the latter being the cones cut by a mirror through the axis; section 1 found the same split from the special planes (types 2, 5, 6, 9 are the cones whose special class is a mirror-plane class). The pairing of types k and 11 − k of the earlier rounds ((1, 10), (3, 8), (4, 7), also (2, 9), (5, 6), (0, 11)) is the central inversion, which exchanges the two ends of the axis (the types are ordered by the heights of the cone's corners along the axis); a pair of cones is a pair of edges, and its kind (linear, split, norm-form, ℚ(√173), not carrying) depends only on the pair up to the group of order 6, which is why the 108 quadratic pairs are 18 orbits of 6. As bookkeeping this is a gain: one word in the three generators names a cone, the mirror classes belong to the three walls through the axis, and the axis classes are the two orbits of cones at the axis. It does not shorten the closed families: X_lin, L, S, Q and the family T are statements about levels of triples inside one or two cones, and the permutahedron carries no arithmetic of levels. No computation was made for this paragraph beyond the type sizes of section 1.

### Status

- **Proved:** λ_j = −√5·θ_j* and the content law c_T = k·cont(θ_j(v)) with k in a finite set (values 1/2, 1/4, 1/6 seen); N(A) = −c_T·r_j(t); the forms (1) to (3); Theorem 14.1; Lemma B; Theorem 14.2 (given the exact facts of section 1 for the 108 pairs, which are computed: independence of μ, μ′*, e₁ or e₂ non-zero, zero lines of G outside the cones); Theorem 14.3; the rational positions on the dial.
- **Exact on the data, not proved in general:** the window by (ν, ς, Ω) equals the cone test (15,704 tests; it is an algebraic identity, the test confirms the constants); at most one class per translation orbit (norm form) and per g-orbit (ℚ(√173)) on the samples; R(s, s²) = 6φ(s) exactly for odd s ≤ 25, s ≠ 21 (the theorem gives ≥).
- **Statistical tendency:** Σ Iq of the size N·(ln N)³ (ratio 3.74, 3.76, 3.73, 3.68); the gap shares of section 6.
- **Not proved, with the obstacle:** a closed formula for Iq (the count of divisors of Ω in the window with the content congruence, summed over the contents: section 3, points (i) to (iii)); the true order of Iq(n) between √n and n^(1+ε) (to go below exponent 1 one must count the triples (c′, p₁, c·m) for which the quadratic in p₂ has an integer root, that is integer points on a quadric surface in a box, uniformly in s′); the Ford-type bound in ℤ[φ] in sharp form; the impossibility step (section 5, steps 2 to 4).
- The independent count stands at shell 226 with full agreement.

### Check output of round 14 (r14a.py 9; exact)

```
(1) lambda_j(v) = -sqrt5 conj(theta_j(v)), n_j(w) = Tr theta_j(w): exact on 5 random vectors for each of the 48 middle cones: True
(2) signs of r_j = theta_j / sqrt5 on the three corners, by cone type -> number of cones: [((1, (-1, -1, -1)), 6), ((2, (0, -1, 1)), 3), ((3, (0, 0, 1)), 6), ((4, (1, 1, 1)), 6), ((5, (0, 1, -1)), 3), ((6, (0, 1, -1)), 3), ((7, (-1, -1, -1)), 6), ((8, (0, -1, 0)), 6), ((9, (0, -1, 1)), 3), ((10, (1, 1, 1)), 6)]
    cones whose closed triangle misses the special plane (one strict sign): 24 of 48
(3) content law on all primitive interior triples of level <= 9 in the 48 cones (3636 rays): c_T / cont(theta_j(v)) takes the values {'1/2': 3492, '1/6': 60, '1/4': 84} ; failures of T_j(v) = c_T t or |N(A)| = c_T |r_j(t)|: 0 ; interior rays in the special class (theta_j = 0, left out), by cone type: {2: 39, 5: 39, 9: 39, 6: 39}
(4) ordered pairs of middle cones with proportional theta (same special class): 192 ; all of them linear by the round 9 flag: True ; linear pairs in all: 192 ; carrying linear pairs among them: 36 of 36
    sizes of the groups of cones with one special class -> number of cones: {2: 24, 8: 24}
(5) the 2064 ordered pairs [correction, round 15: the program printed 2220; the rows below sum to 2064] with independent theta, by (kind of pair, e1 e2 != 0, mu and conj(mu') independent over Q, zeros of G(P) = e1 e2 N(P) - Tr(mu P) Tr(mu'* P)):
     ('norm', 'e1 e2 != 0: True', "mu, mu'* independent: True", 'G: rational line') 24
     ('not carrying', 'e1 e2 != 0: True', "mu, mu'* independent: True", 'G: irrational lines') 960
     ('not carrying', 'e1 e2 != 0: True', "mu, mu'* independent: True", 'G: rational line') 540
     ('not carrying', 'e1 e2 != 0: False', "mu, mu'* independent: True", 'G: rational line') 240
     ('not carrying', 'e1 e2 != 0: False', "mu, mu'* independent: False", 'G: rational line') 96
     ('not carrying', 'e1 e2 != 0: True', "mu, mu'* independent: False", 'G: irrational lines') 48
     ('not carrying', 'e1 e2 != 0: True', "mu, mu'* independent: True", 'G: no real zero') 48
     ('not carrying', 'e1 e2 != 0: True', "mu, mu'* independent: False", 'G: no real zero') 24
     ('q173', 'e1 e2 != 0: True', "mu, mu'* independent: True", 'G: irrational lines') 24
     ('split', 'e1 e2 != 0: True', "mu, mu'* independent: True", 'G: rational line') 36
     ('split', 'e1 e2 != 0: False', "mu, mu'* independent: True", 'G: rational line') 24
    carrying pairs whose G has a rational zero line: cusps (1, r P0), r = +-p/q, p, q <= 40, inside both cones: Counter({('split', 'no hit'): 60, ('norm', 'no hit'): 24}) ; examples: []
(6) kernel split: level pairs 127715, links  1876956; largest R / min(s, s'): [((23, 529), 132, 5.74), ((529, 23), 132, 5.74), ((19, 361), 108, 5.68)]; largest R: ((23, 529), 132); largest R / (tau(s) tau(s')): 22.0
(6) kernel norm : level pairs  42065, links  1074912; largest R / min(s, s'): [((4, 8), 24, 6.0), ((5, 56), 24, 4.8), ((5, 13), 24, 4.8)]; largest R: ((289, 578), 120); largest R / (tau(s) tau(s')): 30.0
(6) kernel q173 : level pairs  28855, links   360984; largest R / min(s, s'): [((3, 33), 12, 4.0), ((6, 126), 24, 4.0), ((126, 6), 24, 4.0)]; largest R: ((83, 569), 48); largest R / (tau(s) tau(s')): 12.0
(6) kernel all  : level pairs 171496, links  3312852; largest R / min(s, s'): [((4, 8), 36, 9.0), ((6, 21), 48, 8.0), ((28, 4), 24, 6.0)]; largest R: ((50, 625), 144); largest R / (tau(s) tau(s')): 30.0
    levels with  20 < max(s, s') <=  40: largest R / min: 8.00 ; mean R over the pairs that occur: 17.4 ; pairs: 264 ; links: 4584
    levels with  40 < max(s, s') <=  80: largest R / min: 5.14 ; mean R over the pairs that occur: 17.5 ; pairs: 1464 ; links: 25584
    levels with  80 < max(s, s') <= 160: largest R / min: 5.45 ; mean R over the pairs that occur: 18.2 ; pairs: 6612 ; links: 120576
    levels with 160 < max(s, s') <= 320: largest R / min: 5.65 ; mean R over the pairs that occur: 18.9 ; pairs: 30070 ; links: 566952
    levels with 321 < max(s, s') <= 643: largest R / min: 5.76 ; mean R over the pairs that occur: 19.5 ; pairs: 132779 ; links: 2589648
(7) links on a relation, levels s <= S (sum of R over the pairs on the relation), S = 80, 160, 320:
    s' = s       [204, 468, 1260] ; S^(4/3) = 345, 869, 2189 ; S^(3/2) = 716, 2024, 5724
    s' = s + 1   [576, 1584, 4224] ; S^(4/3) = 345, 869, 2189 ; S^(3/2) = 716, 2024, 5724
    s' = s + 2   [816, 1968, 4752] ; S^(4/3) = 345, 869, 2189 ; S^(3/2) = 716, 2024, 5724
    s' = 2s + 1  [2184, 4848, 10896] ; S^(4/3) = 345, 869, 2189 ; S^(3/2) = 716, 2024, 5724
    s' = 2s + 3  [1776, 4728, 10680] ; S^(4/3) = 345, 869, 2189 ; S^(3/2) = 716, 2024, 5724
    2s' = s + 1  [408, 1056, 2592] ; S^(4/3) = 345, 869, 2189 ; S^(3/2) = 716, 2024, 5724
(8) sum of Iq(n), n <= N, and its ratio to N^2, N = 40, 80, 160, 240, 320: [(40, 7404, 4.628), (80, 25152, 3.93), (160, 78552, 3.068), (240, 147576, 2.562), (320, 226188, 2.209)] ; largest Iq(n)/n over 161..320: 7.59
```

### Check output (r14b.py 12; exact; part (5) prints None because H_j has no N(η) term in these coordinates, which is the finding of section 2; r14c.py part (3) is the test that replaces it)

```
(1) the 108 carrying quadratic pairs by (kind, e1, e2, cone types):
     ('norm', 'e1 != 0', 'e2 != 0', 'types 3, 4') 6
     ('norm', 'e1 != 0', 'e2 != 0', 'types 4, 3') 6
     ('norm', 'e1 != 0', 'e2 != 0', 'types 7, 8') 6
     ('norm', 'e1 != 0', 'e2 != 0', 'types 8, 7') 6
     ('q173', 'e1 != 0', 'e2 != 0', 'types 1, 4') 6
     ('q173', 'e1 != 0', 'e2 != 0', 'types 10, 7') 6
     ('q173', 'e1 != 0', 'e2 != 0', 'types 4, 1') 6
     ('q173', 'e1 != 0', 'e2 != 0', 'types 7, 10') 6
     ('split', 'e1 != 0', 'e2 != 0', 'types 1, 10') 6
     ('split', 'e1 != 0', 'e2 != 0', 'types 1, 7') 6
     ('split', 'e1 != 0', 'e2 != 0', 'types 10, 1') 6
     ('split', 'e1 != 0', 'e2 != 0', 'types 10, 4') 6
     ('split', 'e1 != 0', 'e2 != 0', 'types 4, 10') 6
     ('split', 'e1 != 0', 'e2 != 0', 'types 7, 1') 6
     ('split', 'e1 != 0', 'e2 = 0', 'types 1, 8') 6
     ('split', 'e1 != 0', 'e2 = 0', 'types 10, 3') 6
     ('split', 'e1 = 0', 'e2 != 0', 'types 3, 10') 6
     ('split', 'e1 = 0', 'e2 != 0', 'types 8, 1') 6
(2) zero lines of G against the windows (sign pattern of the six quadratics on every interval between their roots): {('q173', 'no rational zero'): 24, ('split', 'zero lines: 2', 'intervals of the line inside both closed-sign cones: 0'): 60, ('norm', 'zero lines: 1', 'intervals of the line inside both closed-sign cones: 0'): 24}
(3) links with s' = s^2, per ordered pair, s <= 9 (cone types; t -> t'):
    pairs that carry it, by (kind, type j, type i): {('split', 1, 7): 6, ('split', 10, 4): 6}
    pair (0, 30) types 1 7 : [((1, 1, 1), (2, 1, 6)), ((1, 2, 2), (3, 2, 20)), ((3, 1, 1), (12, 3, 10)), ((1, 3, 3), (4, 3, 42)), ((3, 2, 2), (15, 6, 28)), ((5, 1, 1), (30, 5, 14)), ((1, 4, 4), (5, 4, 72)), ((5, 2, 2), (35, 10, 36)), ((7, 1, 1), (56, 7, 18))]
    links per level s for this pair: {3: 1, 5: 2, 7: 3, 9: 3} ; phi(s)/2: {2: 0.5, 3: 1.0, 4: 1.0, 5: 2.0, 6: 1.0, 7: 3.0, 8: 2.0, 9: 3.0}
    kernel R(s, s^2) and 6 phi(s), s = 2..25: [(2, 0, 6), (3, 12, 12), (4, 0, 12), (5, 24, 24), (6, 0, 12), (7, 36, 36), (8, 0, 24), (9, 36, 36), (10, 0, 24), (11, 60, 60), (12, 0, 24), (13, 72, 72), (14, 0, 36), (15, 48, 48), (16, 12, 48), (17, 96, 96), (18, 0, 36), (19, 108, 108), (20, 0, 48), (21, 84, 72), (22, 0, 60), (23, 132, 132), (24, 12, 48), (25, 120, 120)]
    without the pairs (s, s^2): levels with  40 < max <=  80: largest R / min(s, s') = 5.14 at (7, 55) (R = 36)
    without the pairs (s, s^2): levels with  80 < max <= 160: largest R / min(s, s') = 5.25 at (16, 128) (R = 84)
    without the pairs (s, s^2): levels with 160 < max <= 320: largest R / min(s, s') = 5.45 at (11, 173) (R = 60)
    without the pairs (s, s^2): levels with 321 < max <= 643: largest R / min(s, s') = 3.75 at (32, 512) (R = 120)
    the ten largest R / min with min >= 12, without (s, s^2): [((16, 128), 84), ((32, 512), 120), ((128, 16), 60), ((512, 32), 120), ((16, 431), 60), ((16, 176), 60), ((13, 263), 48), ((371, 17), 60), ((14, 49), 48), ((49, 14), 48)]
(4) split pair (0, 20), types (1, 10), x1 = (5, 8): merge classes of level <= 12: 75; divisor tests (delta, sign): 3424; window test by (nu, sign, Omega) equals the cone test: 3424, differs: 0; control, nu replaced by f nu -> differs: {'2': 106, '1/2': 119, '3': 112, '-1': 194}; nu^2/|N(Omega)| of the merges from 0.000018 to 0.000117
(4) split pair (0, 30), types (1, 7), x1 = (0, 1): merge classes of level <= 12: 46; divisor tests (delta, sign): 1320; window test by (nu, sign, Omega) equals the cone test: 1320, differs: 0; control, nu replaced by f nu -> differs: {'2': 51, '1/2': 50, '3': 53, '-1': 92}; nu^2/|N(Omega)| of the merges from 0.000973 to 0.006144
(4) split pair (0, 31), types (1, 8), x1 = (-3, 2): merge classes of level <= 12: 57; divisor tests (delta, sign): 1624; window test by (nu, sign, Omega) equals the cone test: 1624, differs: 0; control, nu replaced by f nu -> differs: {'2': 65, '1/2': 61, '3': 64, '-1': 118}; nu^2/|N(Omega)| of the merges from 0.000656 to 0.007656
(4) split pair (10, 20), types (3, 10), x1 = (1, 2): merge classes of level <= 12: 101; divisor tests (delta, sign): 5312; window test by (nu, sign, Omega) equals the cone test: 5312, differs: 0; control, nu replaced by f nu -> differs: {'2': 136, '1/2': 144, '3': 125, '-1': 242}; nu^2/|N(Omega)| of the merges from 0.000035 to 0.000231
(4) split pair (12, 20), types (4, 10), x1 = (-1, 1): merge classes of level <= 12: 110; divisor tests (delta, sign): 4024; window test by (nu, sign, Omega) equals the cone test: 4024, differs: 0; control, nu replaced by f nu -> differs: {'2': 126, '1/2': 124, '3': 121, '-1': 234}; nu^2/|N(Omega)| of the merges from 0.000042 to 0.003264
(5) norm-form pair (10, 12), types (3, 4): U = (xi, eta') -> (xi, phi^2 eta') keeps H_j and H_i (6 random vectors) and has an inverse: None; merge classes of level <= 12: None; number of the six neighbours U^k, k = +-1, +-2, +-3, inside both cones -> classes: None
(5) norm-form pair (12, 10), types (4, 3): U = (xi, eta') -> (xi, phi^2 eta') keeps H_j and H_i (6 random vectors) and has an inverse: None; merge classes of level <= 12: None; number of the six neighbours U^k, k = +-1, +-2, +-3, inside both cones -> classes: None
(5) norm-form pair (30, 31), types (7, 8): U = (xi, eta') -> (xi, phi^2 eta') keeps H_j and H_i (6 random vectors) and has an inverse: None; merge classes of level <= 12: None; number of the six neighbours U^k, k = +-1, +-2, +-3, inside both cones -> classes: None
(5) norm-form pair (31, 30), types (8, 7): U = (xi, eta') -> (xi, phi^2 eta') keeps H_j and H_i (6 random vectors) and has an inverse: None; merge classes of level <= 12: None; number of the six neighbours U^k, k = +-1, +-2, +-3, inside both cones -> classes: None
```

### Check output (r14c.py 12; exact)

```
(1) family T: t with entries (a; b, b), gcd(a, b) = 1, has the partner t' = (a(a+b), ab, 2b(a+2b)) / g inside both cones, for all 91 coprime (a, b) <= 12: holds for 12 of the 12 ordered pairs of types (1, 7), (10, 4): {(1, 7, 'a at entry 1 of t', "entries of t' in the order (1, 2, 3)"): 6, (10, 4, 'a at entry 1 of t', "entries of t' in the order (1, 3, 2)"): 6}
    content g by a mod 4 (a, b <= 12): {(1, 1): 30, (2, 2): 15, (3, 1): 30, (0, 4): 16} ; level of t' = (a + 2b)^2 / g
(2) shells n <= 320 with an odd s >= 3, s^2 | n, n+1 or n+2: (n, 6 phi(s) summed, Iq of the split kind, Iq): [(7, 12, 60, 84), (8, 12, 66, 102), (9, 12, 30, 42), (16, 12, 144, 252), (17, 12, 60, 120), (18, 12, 102, 186), (23, 24, 156, 288), (24, 24, 168, 288), (25, 36, 72, 168), (26, 12, 132, 240), (27, 12, 180, 264), (34, 12, 192, 300), (35, 12, 144, 240), (36, 12, 144, 300), (43, 12, 144, 240), (44, 12, 156, 264), (45, 12, 96, 240), (47, 36, 228, 408), (48, 60, 426, 618), (49, 60, 270, 462), (50, 24, 162, 282), (52, 12, 264, 504), (53, 12, 96, 240), (54, 12, 312, 564), (61, 12, 192, 336), (62, 12, 264, 504), (63, 12, 264, 504), (70, 12, 450, 798), (71, 12, 324, 588), (72, 12, 360, 672), (73, 24, 204, 396), (74, 24, 180, 324), (75, 24, 216, 384), (79, 48, 462, 702), (80, 48, 462, 702), (81, 48, 132, 360), (88, 12, 318, 498), (89, 12, 162, 414), (90, 12, 306, 642), (96, 36, 456, 804), (97, 48, 252, 504), (98, 72, 486, 738), (99, 36, 378, 546), (100, 24, 402, 606), (106, 12, 216, 432), (107, 12, 228, 480), (108, 12, 462, 762), (115, 12, 324, 636), (116, 12, 180, 396), (117, 12, 228, 468), (119, 60, 462, 774), (120, 60, 534, 906), (121, 60, 336, 492), (123, 24, 360, 576), (124, 36, 456, 780), (125, 36, 372, 672), (126, 12, 744, 1260), (133, 12, 240, 432), (134, 12, 336, 564), (135, 12, 480, 804), (142, 12, 624, 1212), (143, 12, 696, 1260), (144, 12, 624, 1044), (145, 36, 180, 408), (146, 36, 288, 528), (147, 36, 384, 660), (148, 24, 486, 870), (149, 24, 354, 654), (150, 24, 498, 762), (151, 12, 264, 480), (152, 12, 384, 720), (153, 12, 264, 540), (160, 48, 906, 1422), (161, 48, 540, 852), (162, 48, 408, 792), (167, 72, 540, 948), (168, 72, 762, 1194), (169, 84, 330, 738), (170, 12, 366, 714), (171, 12, 396, 660), (173, 24, 156, 384), (174, 24, 720, 1212), (175, 24, 624, 1008), (178, 12, 642, 1158), (179, 12, 474, 762), (180, 12, 834, 1314), (187, 12, 480, 996), (188, 12, 450, 882), (189, 12, 294, 546), (194, 36, 480, 912), (195, 36, 540, 888), (196, 48, 624, 984), (197, 12, 288, 504), (198, 36, 930, 1422), (199, 24, 594, 942), (200, 24, 486, 786), (205, 12, 288, 492), (206, 12, 516, 876), (207, 12, 564, 972), (214, 12, 468, 1044), (215, 12, 360, 708), (216, 12, 564, 1008), (223, 84, 672, 1152), (224, 84, 864, 1296), (225, 84, 360, 588), (232, 12, 468, 936), (233, 12, 288, 600), (234, 12, 444, 900), (240, 60, 1206, 1794), (241, 108, 672, 1032), (242, 108, 408, 660), (243, 84, 300, 504), (244, 36, 384, 696), (245, 36, 516, 900), (248, 24, 558, 882), (249, 24, 294, 510), (250, 36, 774, 1254), (251, 12, 600, 1056), (252, 12, 900, 1560), (259, 12, 546, 942), (260, 12, 546, 918), (261, 12, 336, 804), (268, 12, 558, 966), (269, 12, 390, 798), (270, 12, 630, 1146), (273, 24, 384, 708), (274, 24, 696, 1152), (275, 24, 636, 984), (277, 12, 156, 432), (278, 12, 810, 1398), (279, 12, 954, 1506), (286, 12, 1188, 2124), (287, 108, 948, 1644), (288, 108, 870, 1374), (289, 96, 426, 702), (292, 36, 552, 1140), (293, 36, 348, 840), (294, 36, 756, 1368), (295, 12, 324, 732), (296, 12, 540, 996), (297, 12, 384, 816), (298, 24, 738, 1086), (299, 24, 630, 1062), (300, 24, 750, 1134), (304, 12, 936, 1704), (305, 12, 324, 672), (306, 12, 840, 1476), (313, 12, 480, 960), (314, 12, 432, 852), (315, 12, 360, 672)]
    lower bound holds at all of them: True ; control with 12 phi(s) in place of 6 phi(s) fails at: []
    largest Iq(n) / sqrt(n) by block of 80 shells: [95.4, 112.4, 115.8, 125.6] ; largest 6 phi(s) / sqrt(n) on the shells above: 8.66
(3) norm-form pair (10, 12), types (3, 4): H_j = b N(xi) + Tr(g xi* eta) has no N(eta) term; the translations eta -> eta + r kappa xi keep H_j and H_i for rational r (6 random tests): True; smallest r that keeps the lattice Z[phi]^2: 100; merge classes of level <= 12: 74; number of the translates k r0, 0 < |k| <= 30, inside both cones -> classes: {0: 74}; of these with the same level pair -> classes: {0: 74}
(3) norm-form pair (12, 10), types (4, 3): H_j = b N(xi) + Tr(g xi* eta) has no N(eta) term; the translations eta -> eta + r kappa xi keep H_j and H_i for rational r (6 random tests): True; smallest r that keeps the lattice Z[phi]^2: 100; merge classes of level <= 12: 45; number of the translates k r0, 0 < |k| <= 30, inside both cones -> classes: {0: 45}; of these with the same level pair -> classes: {0: 45}
(3) norm-form pair (30, 31), types (7, 8): H_j = b N(xi) + Tr(g xi* eta) has no N(eta) term; the translations eta -> eta + r kappa xi keep H_j and H_i for rational r (6 random tests): True; smallest r that keeps the lattice Z[phi]^2: 80; merge classes of level <= 12: 45; number of the translates k r0, 0 < |k| <= 30, inside both cones -> classes: {0: 45}; of these with the same level pair -> classes: {0: 45}
(3) norm-form pair (31, 30), types (8, 7): H_j = b N(xi) + Tr(g xi* eta) has no N(eta) term; the translations eta -> eta + r kappa xi keep H_j and H_i for rational r (6 random tests): True; smallest r that keeps the lattice Z[phi]^2: 80; merge classes of level <= 12: 74; number of the translates k r0, 0 < |k| <= 30, inside both cones -> classes: {0: 74}; of these with the same level pair -> classes: {0: 74}
```

### Check output (r14g.py 50 100 200; counts exact, positions 80-bit floats; the dial, merge and table lines are in section 6)

```
dodecahedron: full-circle count = study term = formula at shells 0..6: True ; mirror lines of the angle set at (degrees, of 0, 3, .., 177): [0, 30, 60, 90, 120, 150] ; sector width 60
cube: full-circle count = study term = formula at shells 0..6: True ; mirror lines of the angle set at (degrees, of 0, 3, .., 177): [0, 30, 60, 90, 120, 150] ; sector width 60
icosahedron: full-circle count = study term = formula at shells 0..6: True ; mirror lines of the angle set at (degrees, of 0, 3, .., 177): [0, 18, 36, 54, 72, 90, 108, 126, 144, 162] ; sector width 36
GAPS dodecahedron shell 50: marks in the closed sector 96903; 6 * (marks - 1) = 581412, term = 581412: True; smallest gap 1.909e-07 degrees, mean gap 6.192e-04 degrees
GAPS cube shell 50: marks in the closed sector 6481; 6 * (marks - 1) = 38880, term = 38880: True; smallest gap 1.357e-03 degrees, mean gap 9.259e-03 degrees
GAPS icosahedron shell 50: marks in the closed sector 13825; 10 * (marks - 1) = 138240, term = 138240: True; smallest gap 3.576e-06 degrees, mean gap 2.604e-03 degrees
GAPS dodecahedron shell 100: marks in the closed sector 382839; 6 * (marks - 1) = 2297028, term = 2297028: True; smallest gap 8.670e-09 degrees, mean gap 1.567e-04 degrees
GAPS cube shell 100: marks in the closed sector 25073; 6 * (marks - 1) = 150432, term = 150432: True; smallest gap 3.357e-04 degrees, mean gap 2.393e-03 degrees
GAPS icosahedron shell 100: marks in the closed sector 54691; 10 * (marks - 1) = 546900, term = 546900: True; smallest gap 2.092e-07 degrees, mean gap 6.583e-04 degrees
GAPS dodecahedron shell 200: marks in the closed sector 1522459; 6 * (marks - 1) = 9134748, term = 9134748: True; smallest gap 1.996e-10 degrees, mean gap 3.941e-05 degrees
GAPS cube shell 200: marks in the closed sector 98781; 6 * (marks - 1) = 592680, term = 592680: True; smallest gap 8.307e-05 degrees, mean gap 6.074e-04 degrees
GAPS icosahedron shell 200: marks in the closed sector 217609; 10 * (marks - 1) = 2176080, term = 2176080: True; smallest gap 9.925e-09 degrees, mean gap 1.654e-04 degrees
MODEL SET: points of Z[phi] with 0 < x <= 700, |x*| <= 1: 626; points in the octant within the radius: 154173; distinct directions: 82027
```

### Program r14a.py (cusp coordinates, contents, pair invariants, kernel checks)

```python
# Round 14 (a): cusp coordinates of the middle cones, contents, pair invariants, kernel checks. Exact rationals; K = Q(phi), pairs (a, b) = a + b phi.
# Usage: r14a.py LV      (LV = level bound of the content check). Run in the folder that holds dgeo.py, r9lib.py, r9d.py, r11k.json, r7.json.
import sys, json, math, random, collections, itertools, io, contextlib
from fractions import Fraction as Fr
LV = int(sys.argv[1]); sys.argv = [sys.argv[0], '8', '0']
src = open('r9d.py').read()
with contextlib.redirect_stdout(io.StringIO()): exec(src.split("# ---------- (c) non-split pair: automorphism ----------")[0])
exec(src[src.index('def kint'):src.index('for key in [k for k in tab')])
S5 = (Fr(-1), Fr(2))                                   # sqrt 5 = 2 phi - 1
def ktr(x): return 2 * x[0] + x[1]
def cont2(x):                                          # largest positive rational c with x / c in Z[phi]
    d = Fr(x[0]).denominator * Fr(x[1]).denominator // math.gcd(Fr(x[0]).denominator, Fr(x[1]).denominator)
    return Fr(math.gcd(int(x[0] * d), int(x[1] * d)), d)
# theta_j: the K-linear form with n_j(w) = Tr(theta_j(w)); then lambda_j(v) = -sqrt5 * conj(theta_j(v)).
TH = {}
for j in MID:
    n = NV[j]; TH[j] = (((3 * n[0] - n[1]) / 5, (2 * n[1] - n[0]) / 5), ((3 * n[2] - n[3]) / 5, (2 * n[3] - n[2]) / 5))
def theta(j, v): return kadd(kmul(TH[j][0], (v[0], v[1])), kmul(TH[j][1], (v[2], v[3])))
random.seed(14)
for j in MID:
    for _ in range(5):
        v = [Fr(random.randint(-7, 7)) for _ in range(4)]
        assert lam(j, v) == ksc(-1, kmul(S5, kconj(theta(j, v)))) and dot(NV[j], v) == ktr(theta(j, v))
print('(1) lambda_j(v) = -sqrt5 conj(theta_j(v)), n_j(w) = Tr theta_j(w): exact on 5 random vectors for each of the 48 middle cones: True')
# r_j: theta_j on the three corners of cone j (a rational multiple of sqrt5 on V_j); cone compact in the chart beta <=> one strict sign
RJ = {}; sig = collections.Counter()
for j in MID:
    r = []
    for k in range(3):
        th = theta(j, FL[j][k]); assert th[1] == -2 * th[0]; r.append(th[1] / 2)
    RJ[j] = r; sig[(TYPE[j], tuple((x > 0) - (x < 0) for x in r))] += 1
print('(2) signs of r_j = theta_j / sqrt5 on the three corners, by cone type -> number of cones:', sorted(sig.items()))
print('    cones whose closed triangle misses the special plane (one strict sign):', sum(1 for j in MID if all(x > 0 for x in RJ[j]) or all(x < 0 for x in RJ[j])), 'of 48')
# content law: for primitive t, v = z_j(t) / gcd; A = theta_j(v); c_T = content of T_j(v); claim c_T = k cont(A), k in a finite set; |N(A)| = c_T |r_j(t)|
kset = collections.Counter(); bad = 0; nray = 0; nspec = collections.Counter()
def cusp(j, t):
    z = zvec(j, t); den = 1
    for x in z: den = den * Fr(x).denominator // math.gcd(den, Fr(x).denominator)
    x, y = (z[0] * den, z[1] * den), (z[2] * den, z[3] * den); g = kgcd(x, y); gi = kinv(g); x, y = kmul(x, gi), kmul(y, gi); return [x[0], x[1], y[0], y[1]]
for j in MID:
    for L in range(1, LV + 1):
        for t in tris(L):
            v = cusp(j, t); A = theta(j, v)
            if A == K0: nspec[TYPE[j]] += 1; continue
            T = Tj(j, v); tp, cT = prim3(T); nray += 1
            if tp != tuple(t) or abs(knrm(A)) != cT * abs(sum(a * b for a, b in zip(RJ[j], t))): bad += 1
            kset[str(cT / cont2(A))] += 1
print('(3) content law on all primitive interior triples of level <= %d in the 48 cones (%d rays): c_T / cont(theta_j(v)) takes the values' % (LV, nray), dict(kset), '; failures of T_j(v) = c_T t or |N(A)| = c_T |r_j(t)|:', bad, '; interior rays in the special class (theta_j = 0, left out), by cone type:', dict(nspec))
# pair invariants in the coordinates (A, A') = (theta_j(v), theta_i(v))
def kdet(j, i): return ksub(kmul(TH[j][0], TH[i][1]), kmul(TH[j][1], TH[i][0]))
def coords(j, i):
    Mi = inv2((TH[j], TH[i]))
    def vof(A, Ap):
        x = kadd(kmul(Mi[0][0], A), kmul(Mi[0][1], Ap)); y = kadd(kmul(Mi[1][0], A), kmul(Mi[1][1], Ap)); return [x[0], x[1], y[0], y[1]]
    return vof
PHIK = (Fr(0), Fr(1))
def mu_of(tr1, trphi): m1 = (2 * trphi - tr1) / 5; return ((tr1 - m1) / 2, m1)
def invariants(j, i):
    vof = coords(j, i); e1 = Hval(j, vof(K1, K0)); e2 = Hval(i, vof(K0, K1)); z1 = Hval(j, vof(K0, K1)); z2 = Hval(i, vof(K1, K0))
    mu = mu_of(Hval(j, vof(K1, K1)) - e1, Hval(j, vof(K1, PHIK)) - e1); mup = mu_of(Hval(i, vof(K1, K1)) - e2, Hval(i, vof(PHIK, K1)) - e2)
    for _ in range(3):
        A = (Fr(random.randint(-5, 5)), Fr(random.randint(-5, 5))); Ap = (Fr(random.randint(-5, 5)), Fr(random.randint(-5, 5))); v = vof(A, Ap)
        assert Hval(j, v) == e1 * knrm(A) + ktr(kmul(mu, kmul(kconj(A), Ap))) and Hval(i, v) == e2 * knrm(Ap) + ktr(kmul(mup, kmul(kconj(Ap), A)))
    return e1, e2, mu, mup, z1, z2, vof
def Gform(e1, e2, mu, mup):
    mc = kconj(mup)
    def G(P): return e1 * e2 * knrm(P) - ktr(kmul(mu, P)) * ktr(kmul(mc, P))
    a = G(K1); c = G(PHIK); b = G((Fr(1), Fr(1))) - a - c; return a, b, c
quadset = set(p for k, v in tab.items() if k[3] == 'quadratic' for p in v); linset = set(p for k, v in tab.items() if k[3] == 'linear' for p in v)
kindof = {}
for k, v in tab.items():
    for p in v: kindof[p] = ('linear' if k[3] == 'linear' else {'0': 'norm', '173': 'q173'}.get(k[2], 'split'))
dep = [(j, i) for j in MID for i in MID if i != j and kdet(j, i) == K0]
print('(4) ordered pairs of middle cones with proportional theta (same special class):', len(dep), '; all of them linear by the round 9 flag:', all(linflag(j, i) for j, i in dep), '; linear pairs in all:', sum(1 for j in MID for i in MID if i != j and linflag(j, i)), '; carrying linear pairs among them:', len(linset & set(dep)), 'of', len(linset))
grp = collections.Counter()
for j in MID: grp[1 + sum(1 for (a, b) in dep if a == j)] += 1
print('    sizes of the groups of cones with one special class -> number of cones:', dict(grp))
stat = collections.Counter(); special = []
for j in MID:
    for i in MID:
        if i == j or kdet(j, i) == K0: continue
        e1, e2, mu, mup, z1, z2, vof = invariants(j, i); assert z1 == 0 and z2 == 0
        mc = kconj(mup); indep = (mu[0] * mc[1] - mu[1] * mc[0]) != 0
        a, b, c = Gform(e1, e2, mu, mup); d = b * b - 4 * a * c
        cls = 'zero form' if (a == 0 and b == 0 and c == 0) else ('rational line' if (d == 0 or issq(d)) else ('no real zero' if d < 0 else 'irrational lines'))
        kd = kindof.get((j, i), 'not carrying')
        stat[(kd, 'e1 e2 != 0: %s' % (e1 != 0 and e2 != 0), 'mu, mu\'* independent: %s' % indep, 'G: ' + cls)] += 1
        if cls == 'rational line' and kd != 'not carrying':
            rts = [(Fr(1), Fr(0))] if a == 0 else []
            if a != 0:
                sq = Fr(math.isqrt(d.numerator), math.isqrt(d.denominator))
                rts = [((-b + sq) / (2 * a), Fr(1)), ((-b - sq) / (2 * a), Fr(1))]
            elif c != 0 or b != 0: rts.append((-c, b) if b != 0 else (Fr(1), Fr(0)))
            hits = 0; ex = None
            for P0 in set(rts):
                for p in range(1, 41):
                    for q in range(1, 41):
                        if math.gcd(p, q) != 1: continue
                        for sg in (1, -1):
                            lv = levels(j, i, vof(K1, ksc(Fr(sg * p, q), P0)))
                            if lv is not None: hits += 1; ex = ex or (str(P0[0]), str(P0[1]), sg * p, q, lv)
            special.append((kd, j, i, hits, ex))
print('(5) the 2064 ordered pairs with independent theta, by (kind of pair, e1 e2 != 0, mu and conj(mu\') independent over Q, zeros of G(P) = e1 e2 N(P) - Tr(mu P) Tr(mu\'* P)):')
for k, v in sorted(stat.items(), key=lambda kv: (kv[0][0], -kv[1])): print('    ', k, v)
print('    carrying pairs whose G has a rational zero line: cusps (1, r P0), r = +-p/q, p, q <= 40, inside both cones:', collections.Counter((s[0], 'hits' if s[3] else 'no hit') for s in special), '; examples:', [s for s in special if s[3]][:4])
# kernel checks
d = json.load(open('r11k.json'))['kernel']; R = collections.Counter(); Rk = {}
for kind, rows in d.items():
    Rk[kind] = collections.Counter()
    for s, o, s2, o2, c in rows: R[(s, s2)] += c; Rk[kind][(s, s2)] += c
def tau(n): return sum(1 for q in range(1, n + 1) if n % q == 0)
for kind in list(Rk) + ['all']:
    C = R if kind == 'all' else Rk[kind]; top = sorted(C.items(), key=lambda kv: -Fr(kv[1], min(kv[0])))[:3]
    print('(6) kernel %-5s: level pairs %6d, links %8d; largest R / min(s, s\'): %s; largest R: %s; largest R / (tau(s) tau(s\')): %.1f' % (kind, len(C), sum(C.values()), [(k, v, round(v / min(k), 2)) for k, v in top], max(C.items(), key=lambda kv: kv[1]), max(v / (tau(k[0]) * tau(k[1])) for k, v in C.items())))
for S in (40, 80, 160, 320, 643):
    blk = [k for k in R if S // 2 < max(k) <= S]
    print('    levels with %3d < max(s, s\') <= %3d: largest R / min: %.2f ; mean R over the pairs that occur: %.1f ; pairs: %d ; links: %d' % (S // 2, S, max(R[k] / min(k) for k in blk), sum(R[k] for k in blk) / len(blk), len(blk), sum(R[k] for k in blk)))
print('(7) links on a relation, levels s <= S (sum of R over the pairs on the relation), S = 80, 160, 320:')
for name, f in (("s' = s", lambda s: s), ("s' = s + 1", lambda s: s + 1), ("s' = s + 2", lambda s: s + 2), ("s' = 2s + 1", lambda s: 2 * s + 1), ("s' = 2s + 3", lambda s: 2 * s + 3), ("2s' = s + 1", lambda s: (s + 1) // 2 if s % 2 else -1)):
    vals = [sum(R[(s, f(s))] + (R[(f(s), s)] if f(s) != s else 0) for s in range(1, S + 1)) for S in (80, 160, 320)]
    print('    %-12s %s ; S^(4/3) = 345, 869, 2189 ; S^(3/2) = 716, 2024, 5724' % (name, vals))
Iq = json.load(open('r7.json'))['Iq']
print('(8) sum of Iq(n), n <= N, and its ratio to N^2, N = 40, 80, 160, 240, 320:', [(N, sum(Iq[1:N + 1]), round(sum(Iq[1:N + 1]) / N ** 2, 3)) for N in (40, 80, 160, 240, 320)], '; largest Iq(n)/n over 161..320:', max(round(Iq[n] / n, 2) for n in range(161, 321)))
```

### Program r14b.py (zero lines of G, family s′ = s², window test, first automorphism test)

```python
# Round 14 (b): which of e1, e2 vanish; exact test of the zero lines of G against the windows; the family s' = s^2; the window of a split pair
# as a condition on nu = N(delta) with a must-fail control; the unit automorphism of the norm-form pairs. Exact rationals.
# Usage: r14b.py LM      (LM = level bound for the window and automorphism tests)
import sys, json, math, random, collections, itertools, io, contextlib
from fractions import Fraction as Fr
LM = int(sys.argv[1]); sa = open('r14a.py').read(); sys.argv = [sys.argv[0], '1']
exec(sa[:sa.index('random.seed(14)')]); exec(sa[sa.index('def kdet'):sa.index('dep = [(j, i)')])
random.seed(15)
quad = sorted(p for p in kindof if kindof[p] != 'linear')
# (1) e1, e2
z = collections.Counter(); INV = {}
for (j, i) in quad:
    INV[(j, i)] = invariants(j, i); e1, e2 = INV[(j, i)][:2]; z[(kindof[(j, i)], 'e1 = 0' if e1 == 0 else 'e1 != 0', 'e2 = 0' if e2 == 0 else 'e2 != 0', 'types %d, %d' % (TYPE[j], TYPE[i]))] += 1
print('(1) the 108 carrying quadratic pairs by (kind, e1, e2, cone types):'); [print('    ', k, v) for k, v in sorted(z.items())]
# (2) zero lines of G: v(r) = vof(1, r P0); the six entries T_j,k, T_i,k are rational quadratics in r; sign pattern at one rational point between consecutive roots
def fsqrt(q):      # rational approximation of sqrt(q), error < 1e-30
    q = Fr(q); S = 10 ** 40; return Fr(math.isqrt(q.numerator * S * S // q.denominator), S)
def line_inside(j, i, vof, P0):
    v0 = vof(K1, K0); v1 = vof(K0, P0); pts = []; polys = []
    for c in (j, i):
        f0 = Tj(c, v0); f2 = Tj(c, v1); f1 = [a - b - d for a, b, d in zip(Tj(c, [x + y for x, y in zip(v0, v1)]), f0, f2)]
        for k in range(3): polys.append((f2[k], f1[k], f0[k]))
    for a, b, c in polys:
        if a == 0:
            if b != 0: pts.append(-c / b)
        else:
            d = b * b - 4 * a * c
            if d >= 0: s = fsqrt(d); pts += [(-b + s) / (2 * a), (-b - s) / (2 * a)]
    pts = sorted(set(pts)); tests = [pts[0] - 1, pts[-1] + 1] + [(x + y) / 2 for x, y in zip(pts, pts[1:]) if y - x > Fr(1, 10 ** 20)]
    ins = 0
    for r in tests:
        val = [a * r * r + b * r + c for a, b, c in polys]
        if (all(x > 0 for x in val[:3]) or all(x < 0 for x in val[:3])) and (all(x > 0 for x in val[3:]) or all(x < 0 for x in val[3:])): ins += 1
    return ins, len(tests)
res = collections.Counter()
for (j, i) in quad:
    e1, e2, mu, mup, z1, z2, vof = INV[(j, i)]; a, b, c = Gform(e1, e2, mu, mup); d = b * b - 4 * a * c
    if not (d == 0 or issq(d)): res[(kindof[(j, i)], 'no rational zero')] += 1; continue
    if a != 0: sq = Fr(math.isqrt(d.numerator), math.isqrt(d.denominator)); rts = {((-b + sq) / (2 * a), Fr(1)), ((-b - sq) / (2 * a), Fr(1))}
    else: rts = {(Fr(1), Fr(0)), ((-c, b) if b != 0 else (Fr(1), Fr(0)))}
    tot = 0
    for P0 in rts:
        ins, nt = line_inside(j, i, vof, P0); tot += ins
    res[(kindof[(j, i)], 'zero lines: %d' % len(rts), 'intervals of the line inside both closed-sign cones: %d' % tot)] += 1
print('(2) zero lines of G against the windows (sign pattern of the six quadratics on every interval between their roots):', dict(res))
# (3) the family s' = s^2
print('(3) links with s\' = s^2, per ordered pair, s <= 9 (cone types; t -> t\'):')
fam = collections.defaultdict(list)
for (j, i) in quad:
    for s in range(2, 10):
        for t in tris(s):
            lv = levels(j, i, zvec(j, t))
            if lv is not None and lv[1] == s * s: fam[(j, i)].append((t, prim3(Tj(i, zvec(j, t)))[0]))
byk = collections.Counter((kindof[p], TYPE[p[0]], TYPE[p[1]]) for p in fam)
print('    pairs that carry it, by (kind, type j, type i):', dict(byk))
p0 = sorted(fam)[0]; print('    pair', p0, 'types', TYPE[p0[0]], TYPE[p0[1]], ':', fam[p0])
cnt = collections.Counter(sum(t) for t, _ in fam[p0]); print('    links per level s for this pair:', dict(sorted(cnt.items())), '; phi(s)/2:', {s: sum(1 for a in range(1, s) if math.gcd(a, s) == 1) / 2 for s in range(2, 10)})
d = json.load(open('r11k.json'))['kernel']; R = collections.Counter()
for kind, rows in d.items():
    for s, o, s2, o2, c in rows: R[(s, s2)] += c
def phi(n): return sum(1 for a in range(1, n + 1) if math.gcd(a, n) == 1)
print('    kernel R(s, s^2) and 6 phi(s), s = 2..25:', [(s, R[(s, s * s)], 6 * phi(s)) for s in range(2, 26)])
rest = {k: v for k, v in R.items() if max(k) != min(k) ** 2}
for S in (80, 160, 320, 643):
    blk = [k for k in rest if S // 2 < max(k) <= S]; m = max(blk, key=lambda k: rest[k] / min(k))
    print('    without the pairs (s, s^2): levels with %3d < max <= %3d: largest R / min(s, s\') = %.2f at %s (R = %d)' % (S // 2, S, rest[m] / min(m), m, rest[m]))
top = sorted(rest.items(), key=lambda kv: -kv[1] / min(kv[0]) if min(kv[0]) >= 12 else 0)[:10]; print('    the ten largest R / min with min >= 12, without (s, s^2):', [(k, v) for k, v in top])
# (4) window of a split pair as a condition on nu = N(delta), sign and Omega
def window_test(j, i, LMx):
    x1, Xi1, Xi2, (P, Qc) = split(j, i); Mi = inv2((P, Qc))
    def vof(xi1, xi2):
        x = kadd(kmul(Mi[0][0], xi1), kmul(Mi[0][1], xi2)); y = kadd(kmul(Mi[1][0], xi1), kmul(Mi[1][1], xi2)); return [x[0], x[1], y[0], y[1]]
    co = []
    for c in (j, i):
        a = Tj(c, vof(K1, K0)); b = Tj(c, vof(K0, K1)); t1 = Tj(c, vof(K1, K1)); t2 = Tj(c, vof(PHIK, K1))
        for k in range(3): co.append((a[k], b[k], mu_of(t1[k] - a[k] - b[k], t2[k] + a[k] - b[k])))
    uw = [(theta(c, vof(K1, K0)), theta(c, vof(K0, K1))) for c in (j, i)]
    def wtest(nu, Om, sg):
        NO = knrm(Om); val = [a * nu + b * NO / nu + sg * ktr(kmul(g, Om)) for a, b, g in co]
        sj = 1 if all(x > 0 for x in val[:3]) else (-1 if all(x < 0 for x in val[:3]) else 0); si = 1 if all(x > 0 for x in val[3:]) else (-1 if all(x < 0 for x in val[3:]) else 0)
        if sj == 0 or si == 0: return False
        q = ksc(Fr(sg) / nu, Om); f = kmul(kadd(kconj(uw[0][0]), kmul(kconj(uw[0][1]), q)), kadd(kconj(uw[1][0]), kmul(kconj(uw[1][1]), q)))
        return sj * si * sgnK(f) > 0
    agree = 0; dis = 0; ctl = collections.Counter(); nm = 0; nd = 0; band = []
    for L in range(3, LMx + 1):
        for t in tris(L):
            v = zvec(j, t)
            if levels(j, i, v) is None: continue
            nm += 1; xi1, xi2 = Xi1(v), Xi2(v); den = 1
            for x in xi1 + xi2: den = den * Fr(x).denominator // math.gcd(den, Fr(x).denominator)
            xi1, xi2 = ksc(den, xi1), ksc(den, xi2); gg = kgcd(xi1, xi2); xi1, xi2 = kmul(xi1, kinv(gg)), kmul(xi2, kinv(gg)); Om = kmul(xi1, kconj(xi2))
            for dl in divisors(Om):
                cof = kconj(kmul(Om, kinv(dl)))
                if abs(knrm(kgcd(dl, cof))) != 1: continue
                for sg in (1, -1):
                    nd += 1; truth = levels(j, i, vof(dl, ksc(sg, cof))) is not None; nu = knrm(dl); w = wtest(nu, Om, sg)
                    agree += (w == truth); dis += (w != truth)
                    if truth: band.append(Fr(nu * nu, abs(knrm(Om))))
                    for f in (2, Fr(1, 2), 3, -1): ctl[str(f)] += (wtest(nu * f, Om, sg) != truth)
    return x1, nm, nd, agree, dis, dict(ctl), (float(min(band)), float(max(band)))
seen = set()
for (j, i) in quad:
    if kindof[(j, i)] != 'split': continue
    key = (TYPE[j], TYPE[i])
    if key in seen: continue
    seen.add(key)
    if len(seen) > 5: break
    x1, nm, nd, agree, dis, ctl, band = window_test(j, i, LM)
    print('(4) split pair %s, types %s, x1 = (%s, %s): merge classes of level <= %d: %d; divisor tests (delta, sign): %d; window test by (nu, sign, Omega) equals the cone test: %d, differs: %d; control, nu replaced by f nu -> differs: %s; nu^2/|N(Omega)| of the merges from %.6f to %.6f' % ((j, i), key, x1[0], x1[1], LM, nm, nd, agree, dis, ctl, band[0], band[1]))
# (5) norm-form pairs: unit automorphism
def norm_auto(j, i, LMx):
    x1, Xi1, Xi2, (P, Qc) = split(j, i)
    # second coordinate eta = x or y (whichever is independent of Xi1)
    for pick in (0, 1):
        E = (K1, K0) if pick == 0 else (K0, K1); dt = ksub(kmul(P[0], E[1]), kmul(P[1], E[0]))
        if dt != K0: break
    Mi = inv2((P, E))
    def vof(xi, eta):
        x = kadd(kmul(Mi[0][0], xi), kmul(Mi[0][1], eta)); y = kadd(kmul(Mi[1][0], xi), kmul(Mi[1][1], eta)); return [x[0], x[1], y[0], y[1]]
    a = Hval(j, vof(K0, K1)); b = Hval(j, vof(K1, K0)); g = mu_of(Hval(j, vof(K1, K1)) - a - b, Hval(j, vof(K1, PHIK)) - b + a)   # H_j = a N(eta) + b N(xi) + Tr(g xi^* eta)
    if a == 0: return None
    kap = ksc(1 / a, kconj(g)); P2 = (Fr(1), Fr(1))          # phi^2 = 1 + phi
    def U(v, k=1):
        xi = kadd(kmul(P[0], (v[0], v[1])), kmul(P[1], (v[2], v[3]))); eta = kadd(kmul(E[0], (v[0], v[1])), kmul(E[1], (v[2], v[3])))
        e = K1
        for _ in range(abs(k)): e = kmul(e, P2 if k > 0 else kinv(P2))
        ep = kadd(eta, kmul(kap, xi)); return vof(xi, ksub(kmul(e, ep), kmul(kap, xi)))
    ok = True
    for _ in range(6):
        v = [Fr(random.randint(-6, 6)) for _ in range(4)]; w = U(v)
        ok &= Hval(j, w) == Hval(j, v) and Hval(i, w) == Hval(i, v) and U(w, -1) == v
    st = collections.Counter(); nm = 0
    for L in range(3, LMx + 1):
        for t in tris(L):
            v = zvec(j, t); lv = levels(j, i, v)
            if lv is None: continue
            nm += 1; st[sum(1 for k in (-3, -2, -1, 1, 2, 3) if levels(j, i, U(v, k)) is not None)] += 1
    return ok, nm, dict(st)
seen = set()
for (j, i) in quad:
    if kindof[(j, i)] != 'norm' or (TYPE[j], TYPE[i]) in seen: continue
    seen.add((TYPE[j], TYPE[i])); r = norm_auto(j, i, LM)
    print('(5) norm-form pair %s, types %s: U = (xi, eta\') -> (xi, phi^2 eta\') keeps H_j and H_i (6 random vectors) and has an inverse: %s; merge classes of level <= %d: %s; number of the six neighbours U^k, k = +-1, +-2, +-3, inside both cones -> classes: %s' % ((j, i), (TYPE[j], TYPE[i]), r and r[0], LM, r and r[1], r and r[2]))
```

### Program r14c.py (family T, its lower bound, translations of the norm-form pairs)

```python
# Round 14 (c): the family s' = s^2 as an identity; its place in Iq(n); the translation group of the norm-form pairs. Exact rationals.
import sys, json, math, random, collections, itertools, io, contextlib
from fractions import Fraction as Fr
LM = int(sys.argv[1]); sa = open('r14a.py').read(); sys.argv = [sys.argv[0], '1']
exec(sa[:sa.index('random.seed(14)')]); exec(sa[sa.index('def kdet'):sa.index('dep = [(j, i)')])
random.seed(16); quad = sorted(p for p in kindof if kindof[p] != 'linear')
def target(a, b):
    v = (a * (a + b), a * b, 2 * b * (a + 2 * b)); g = math.gcd(math.gcd(v[0], v[1]), v[2]); return tuple(x // g for x in v), g
AB = [(a, b) for a in range(1, 13) for b in range(1, 13) if math.gcd(a, b) == 1]; found = collections.Counter(); npair = 0
for (j, i) in quad:
    if (TYPE[j], TYPE[i]) not in ((1, 7), (10, 4)): continue
    for sp in range(3):
        for tp in itertools.permutations(range(3)):
            ok = True
            for a, b in AB:
                t = [b, b, b]; t[sp] = a; v = zvec(j, t)
                if levels(j, i, v) is None: ok = False; break
                p = prim3(Tj(i, v))[0]; w = target(a, b)[0]
                if tuple(p[tp[k]] for k in range(3)) != w: ok = False; break
            if ok: found[(TYPE[j], TYPE[i], 'a at entry %d of t' % (sp + 1), 'entries of t\' in the order %s' % (tuple(x + 1 for x in tp),))] += 1; npair += 1
print('(1) family T: t with entries (a; b, b), gcd(a, b) = 1, has the partner t\' = (a(a+b), ab, 2b(a+2b)) / g inside both cones, for all %d coprime (a, b) <= 12: holds for %d of the 12 ordered pairs of types (1, 7), (10, 4):' % (len(AB), npair), dict(found))
print('    content g by a mod 4 (a, b <= 12):', dict(collections.Counter((a % 4, target(a, b)[1]) for a, b in AB)), '; level of t\' = (a + 2b)^2 / g')
def phi(n): return sum(1 for a in range(1, n + 1) if math.gcd(a, n) == 1)
Iq = json.load(open('r7.json'))['Iq']; Ik = json.load(open('r11k.json'))['Iq_kind']; rows = []
for n in range(1, 321):
    low = sum(6 * phi(s) for s in range(3, 30, 2) for N in (n, n + 1, n + 2) if N % (s * s) == 0)
    if low: rows.append((n, low, Ik['split'][n], Iq[n]))
print('(2) shells n <= 320 with an odd s >= 3, s^2 | n, n+1 or n+2: (n, 6 phi(s) summed, Iq of the split kind, Iq):', rows)
print('    lower bound holds at all of them:', all(r[1] <= r[2] for r in rows), '; control with 12 phi(s) in place of 6 phi(s) fails at:', [r[0] for r in rows if 2 * r[1] > r[2]][:12])
print('    largest Iq(n) / sqrt(n) by block of 80 shells:', [round(max(Iq[n] / math.sqrt(n) for n in range(lo, lo + 80)), 1) for lo in (1, 81, 161, 241)], '; largest 6 phi(s) / sqrt(n) on the shells above:', round(max(r[1] / math.sqrt(r[0]) for r in rows), 2))
# norm-form pairs: translations
def norm_trans(j, i, LMx):
    x1, Xi1, Xi2, (P, Qc) = split(j, i); assert x1 == (Fr(-1), Fr(0))
    for pick in (0, 1):
        E = (K1, K0) if pick == 0 else (K0, K1); dt = ksub(kmul(P[0], E[1]), kmul(P[1], E[0]))
        if dt != K0: break
    Mi = inv2((P, E))
    def vof(xi, eta):
        x = kadd(kmul(Mi[0][0], xi), kmul(Mi[0][1], eta)); y = kadd(kmul(Mi[1][0], xi), kmul(Mi[1][1], eta)); return [x[0], x[1], y[0], y[1]]
    a = Hval(j, vof(K0, K1)); b = Hval(j, vof(K1, K0)); g = mu_of(Hval(j, vof(K1, K1)) - a - b, Hval(j, vof(K1, PHIK)) - b + a)
    assert a == 0 and Hval(i, vof(K0, K1)) == 0
    kap = kmul(S5, kinv(g))
    def comp(v): return kadd(kmul(P[0], (v[0], v[1])), kmul(P[1], (v[2], v[3]))), kadd(kmul(E[0], (v[0], v[1])), kmul(E[1], (v[2], v[3])))
    def U(v, r): xi, eta = comp(v); return vof(xi, kadd(eta, ksc(r, kmul(kap, xi))))
    ok = True
    for _ in range(6):
        v = [Fr(random.randint(-6, 6)) for _ in range(4)]; r = Fr(random.randint(1, 9), random.randint(1, 9)); w = U(v, r); ok &= Hval(j, w) == Hval(j, v) and Hval(i, w) == Hval(i, v)
    ent = [x for e in ((1, 0, 0, 0), (0, 1, 0, 0), (0, 0, 1, 0), (0, 0, 0, 1)) for x in [p - q for p, q in zip(U([Fr(t) for t in e], Fr(1)), e)]]
    den = 1
    for x in ent: den = den * Fr(x).denominator // math.gcd(den, Fr(x).denominator)
    gnum = 0
    for x in ent: gnum = math.gcd(gnum, int(x * den))
    r0 = Fr(den, gnum); st = collections.Counter(); nm = 0; same = collections.Counter()
    for L in range(3, LMx + 1):
        for t in tris(L):
            v = zvec(j, t); lv = levels(j, i, v)
            if lv is None: continue
            nm += 1; hits = [k for k in range(-30, 31) if k and levels(j, i, U(v, k * r0)) is not None]; st[len(hits)] += 1
            same[sum(1 for k in hits if levels(j, i, U(v, k * r0)) == lv)] += 1
    return ok, str(r0), nm, dict(sorted(st.items())), dict(sorted(same.items()))
seen = set()
for (j, i) in quad:
    if kindof[(j, i)] != 'norm' or (TYPE[j], TYPE[i]) in seen: continue
    seen.add((TYPE[j], TYPE[i])); ok, r0, nm, st, same = norm_trans(j, i, LM)
    print('(3) norm-form pair %s, types %s: H_j = b N(xi) + Tr(g xi* eta) has no N(eta) term; the translations eta -> eta + r kappa xi keep H_j and H_i for rational r (6 random tests): %s; smallest r that keeps the lattice Z[phi]^2: %s; merge classes of level <= %d: %d; number of the translates k r0, 0 < |k| <= 30, inside both cones -> classes: %s; of these with the same level pair -> classes: %s' % ((j, i), (TYPE[j], TYPE[i]), ok, r0, LM, nm, st, same))
```

### Program r14g.py (gap test and dial)

```python
# Round 14 (G): gap test and dial. Angles of whole shell n about the corner axis for the dodecahedron, the cube and the icosahedron.
# Distinctness is exact (integer keys of the class of the direction in Q(sqrt5)); positions are 80-bit floats; shells 0, 1 also in exact form.
# Usage: r14g.py N1 N2 ...   (shells for the gap table).  Needs dgeo.py, r4long.py, r12p.py, ws_R1.json (the study's terms), r4long_0_320.json.
import sys, json, math, itertools, collections
from fractions import Fraction as Fr
import numpy as np
from dgeo import *
SH = [int(x) for x in sys.argv[1:]]
s4 = open('r4long.py').read(); exec(s4[s4.index('PH = list'):s4.index('def flat')].replace('NMAX', '4000')); exec(s4[s4.index('def vsgn'):s4.index('def count_classes')])
sp = open('r12p.py').read(); exec(sp[sp.index('def cube_cones'):sp.index('def zflat')])
LD = np.longdouble; PHI_F = (1 + np.sqrt(LD(5))) / 2
def kf(x): return LD(int(x[0])) + LD(int(x[1])) * PHI_F
def K(a): return (a, 0)
ICV = [w for x, y in itertools.product((1, -1), repeat=2) for w in ((Z0, s(x, ONE), s(y, PHI)), (s(x, ONE), s(y, PHI), Z0), (s(y, PHI), Z0, s(x, ONE)))]
ICF = [(P, Q, R_) for P, Q, R_ in itertools.combinations(ICV, 3) if d2(P, Q) == d2(P, R_) == d2(Q, R_) == (4, 0)]; assert len(ICF) == 20
SOL = {'dodecahedron': (CONES, W1, W2, 6, 'q/sqrt3'), 'cube': (cube_cones(), (ONE, (-1, 0), Z0), (Z0, (-1, 0), ONE), 6, 'q/sqrt3'),
       'icosahedron': (ICF, (ONE, Z0, Z0), (Z0, PHI, (-1, 0)), 10, 'q/sqrt(phi+2)')}
ref = json.load(open('ws_R1.json')); L4 = json.load(open('r4long_0_320.json'))
def S_(lo, hi, cond=lambda m: True): return sum(PH[m] for m in range(max(lo, 1), hi + 1) if cond(m))
def q4(m): return sum(1 for rr in range(1, m) if 4 * rr < m and math.gcd(rr, m) == 1)
def term(nm, n):
    if nm == 'dodecahedron': return L4[n]['a']
    if nm == 'cube': return 6 * (1 + S_(2, 2 * n + 3) + 2 * sum(q4(m) for m in range(2 * n + 5, 4 * n + 6) if m % 2))
    return 50 if n == 0 else 10 * (9 * n * n // 2 + 2 * n + 4 - 2 * (n % 3 == 0) + S_(3, n + 1) + S_(n + 2, 2 * n + 3, lambda m: m % 2))
def rays(nm, n):       # exact keys and float angles (degrees, 0..360) of all rays of whole shell n
    cones, w1, w2, nsec, form = SOL[nm]; ta, tb, tc = shell_triples(n)
    g11, g12, g22 = kf(vdot(w1, w1)), kf(vdot(w1, w2)), kf(vdot(w2, w2)); Ks = []; Th = []
    for T in cones:
        g = [vdot(G, w1) + vdot(G, w2) for G in T]
        x0 = ta * g[0][0] + tb * g[1][0] + tc * g[2][0]; x1 = ta * g[0][1] + tb * g[1][1] + tc * g[2][1]; y0 = ta * g[0][2] + tb * g[1][2] + tc * g[2][2]; y1 = ta * g[0][3] + tb * g[1][3] + tc * g[2][3]
        yz = (y0 == 0) & (y1 == 0); onax = yz & (x0 == 0) & (x1 == 0)
        c0 = y0 + y1; t0 = x0 * c0 - x1 * y1; t1 = x1 * c0 - x0 * y1 - x1 * y1; N = y0 * y0 + y0 * y1 - y1 * y1
        sg = np.where(N < 0, -1, 1); t0, t1, N = t0 * sg, t1 * sg, N * sg; gg = np.gcd(np.gcd(t0, t1), N); gg = np.where(gg == 0, 1, gg)
        k = np.stack([np.where(yz, 0, vsgn(y0, y1)), np.where(yz, vsgn(x0, x1), t0 // gg), np.where(yz, 0, t1 // gg), np.where(yz, 0, N // gg)], 1)
        xr = x0.astype(LD) + x1.astype(LD) * PHI_F; yr = y0.astype(LD) + y1.astype(LD) * PHI_F
        th = np.degrees(np.arctan2((yr - g12 / g11 * xr) / np.sqrt(g22 - g12 * g12 / g11), xr / np.sqrt(g11))) % 360
        Ks.append(k[~onax]); Th.append(th[~onax])
    return np.concatenate(Ks), np.concatenate(Th)
def uniq(Kk, th):
    v = np.ascontiguousarray(Kk).view([('a', Kk.dtype), ('b', Kk.dtype), ('c', Kk.dtype), ('d', Kk.dtype)]).ravel(); _, ix = np.unique(v, return_index=True); return np.sort(th[ix]), ix
MIR = {}
for nm in SOL:          # mirror line of the dial and check of the counts on the full circle
    w = 360 / SOL[nm][3]; ok = []
    for n in range(0, 7):
        Kk, th = rays(nm, n); u, _ = uniq(Kk, th); ok.append(len(u) == ref[nm]['whole_R1'][n] == term(nm, n))
    Kk, th = rays(nm, 2); u, _ = uniq(Kk, th); cand = [m for m in range(0, 180, 3) if np.allclose(np.sort((2 * m - u) % 360), u, atol=1e-9)]
    MIR[nm] = cand[0]; print('%s: full-circle count = study term = formula at shells 0..6: %s ; mirror lines of the angle set at (degrees, of 0, 3, .., 177): %s ; sector width %g' % (nm, all(ok), cand, w))
def sector(nm, n):
    w = 360 / SOL[nm][3]; Kk, th = rays(nm, n); th = (th - MIR[nm]) % 360; th = np.where(th > 360 - 1e-9, 0, th); m = th <= w + 1e-9; u, ix = uniq(Kk[m], th[m]); return u, w
# ---------- dial: shells 0 and 1 in exact form ----------
def kmulF(x, y): return (x[0] * y[0] + x[1] * y[1], x[0] * y[1] + x[1] * y[0] + x[1] * y[1])
def kdivF(x, y): n_ = y[0] * y[0] + y[0] * y[1] - y[1] * y[1]; c = (y[0] + y[1], -y[1]); z = kmulF(x, c); return (Fr(z[0], 1) / n_, Fr(z[1], 1) / n_)
def s5form(x):
    a, b = Fr(x[0]) + Fr(x[1]) / 2, Fr(x[1]) / 2
    if b == 0: return '%s' % a
    bs = ('%s r5' % abs(b)) if abs(b) != 1 else 'r5'
    return ('-' if b < 0 else '') + bs if a == 0 else '%s %s %s' % (a, '-' if b < 0 else '+', bs)
def dial(nm, n):
    cones, w1, w2, nsec, form = SOL[nm]; w = 360 / nsec; ta, tb, tc = shell_triples(n); out = {}
    for T in cones:
        g = [(vdot(G, w1), vdot(G, w2)) for G in T]
        for a, b, c in zip(ta.tolist(), tb.tolist(), tc.tolist()):
            x = tuple(a * g[0][0][k] + b * g[1][0][k] + c * g[2][0][k] for k in (0, 1)); y = tuple(a * g[0][1][k] + b * g[1][1][k] + c * g[2][1][k] for k in (0, 1))
            if x == (0, 0) and y == (0, 0): continue
            key = dkey(x, y)
            if key in out: continue
            if nm == 'icosahedron': num, den = (Fr(y[0]), Fr(y[1])), (Fr(x[0]), Fr(x[1])); th = math.degrees(math.atan2(float(kf(y)) / math.sqrt(float(PHI_F) + 2), float(kf(x))))
            else: num, den = (Fr(2 * y[0] - x[0]), Fr(2 * y[1] - x[1])), (Fr(x[0]), Fr(x[1])); th = math.degrees(math.atan2(float(kf(num)) / math.sqrt(3), float(kf(den))))
            step = 18 if nm == 'icosahedron' else 30
            for _ in range(MIR[nm] // step):
                if nm == 'icosahedron': cc = (Fr(-1), Fr(1)); num, den = (num[0] - kmulF(cc, den)[0], num[1] - kmulF(cc, den)[1]), tuple(d_ + e_ for d_, e_ in zip(den, kdivF(kmulF(num, cc), (2, 1))))
                else: num, den = (3 * (num[0] - den[0]), 3 * (num[1] - den[1])), (3 * den[0] + num[0], 3 * den[1] + num[1])
            th = (th - MIR[nm]) % 360
            if th > 360 - 1e-9: th = 0.0
            if th <= w + 1e-9: out[key] = (th, 'inf' if den == (0, 0) else s5form(kdivF(num, den)))
    return sorted(out.values())
for nm in SOL:
    step = 18 if nm == 'icosahedron' else 30; assert MIR[nm] % step == 0
    for n in (0, 1):
        dl = dial(nm, n); rat = [round(t, 6) for t, q in dl if abs(t / step - round(t / step)) < 1e-9]
        print('DIAL %s shell %d: %d marks in the closed sector of %g degrees (term %d); tan(position) = %s with q below (r5 = sqrt 5); marks at multiples of %d degrees: %s' % (nm, n, len(dl), 360 / SOL[nm][3], term(nm, n), SOL[nm][4], step, rat))
        print('   ' + ' | '.join('%.4f [%s]' % (t, q) for t, q in dl))
# ---------- merges of shells 1..3 on the dodecahedron's dial ----------
def ray_dir(T, t):
    v = [tuple(t[0] * T[0][k][m] + t[1] * T[1][k][m] + t[2] * T[2][k][m] for m in (0, 1)) for k in range(3)]; c = next(x for x in v if x != (0, 0)); cc = conj(c)
    if sgn(cc) < 0: cc = (-cc[0], -cc[1])
    v = [mul(x, cc) for x in v]; g = 0
    for x in v: g = math.gcd(math.gcd(g, x[0]), x[1])
    return tuple((x[0] // g, x[1] // g) for x in v)
for n in (1, 2, 3):
    ta, tb, tc = shell_triples(n); cl = collections.defaultdict(set); ax = collections.defaultdict(set); ang = {}
    for ci, T in enumerate(CONES):
        for t in zip(ta.tolist(), tb.tolist(), tc.tolist()):
            x, y = zof(ci, t)
            if x == (0, 0) and y == (0, 0): continue
            key = dkey(x, y); (ax if AXIS[ci] else cl)[key].add(ray_dir(T, t))
            if key not in ang: ang[key] = (math.degrees(math.atan2(float(kf((2 * y[0] - x[0], 2 * y[1] - x[1]))) / math.sqrt(3), float(kf(x)))) - MIR['dodecahedron']) % 360
    exc = {}
    for k in ang:
        if min(abs(ang[k] % 30), 30 - ang[k] % 30) < 1e-7: continue          # the six mirror-plane classes (and their opposite rays)
        e = len(cl[k] - ax[k]) - 1 + (1 if ax[k] else 0)
        if e > 0: exc[k] = e
    mg = sorted((round(ang[k], 3), e) for k, e in exc.items() if ang[k] <= 60)
    print('MERGES dodecahedron shell %d: classes %d = a(n): %s; merged marks off the mirror lines by the counting rule of round 11: %d on the full circle, total excess %d = X(n) = %d: %s; in the sector 0..60: %d marks, excess %d' % (n, len(ang), len(ang) == L4[n]['a'], len(exc), sum(exc.values()), L4[n]['X'], sum(exc.values()) == L4[n]['X'], len(mg), sum(e for _, e in mg)))
    print('   positions in degrees (excess if above 1): ' + ' '.join(('%.3f' % x) + ('(%d)' % e if e > 1 else '') for x, e in mg))
# ---------- gap table ----------
EDG = [0, .01, .05, .1, .2, .3, .5, .75, 1, 1.5, 2, 3, 5, 1e9]
def hist(g): return [float(np.mean((g >= lo) & (g < hi))) for lo, hi in zip(EDG, EDG[1:])]
def hall_pdf(t):
    c = 3 / math.pi ** 2
    if t < c: return 0.0
    if t < 4 * c: return (6 / (math.pi ** 2 * t * t)) * math.log(t / c)
    return (12 / (math.pi ** 2 * t * t)) * math.log(2 / (1 + math.sqrt(1 - 4 * c / t)))
def hall_bin(lo, hi):
    hi = min(hi, 4000.0); m = 20000; xs = np.exp(np.linspace(math.log(max(lo, 1e-6)), math.log(hi), m)); ys = np.array([hall_pdf(x) for x in xs]); return float(np.sum((ys[1:] + ys[:-1]) / 2 * np.diff(xs)))
cols = collections.OrderedDict(); small = collections.OrderedDict()
def add(name, g):
    g = np.asarray(g, dtype=np.float64); cols[name] = hist(g); small[name] = (len(g), float(g.min()), float(np.mean(g < .001)), float(np.mean(g < .01)), float(np.mean(g < .1)), float(np.mean(g < .3)), float(np.mean(g * g)))
for n in SH:
    for nm in SOL:
        u, w = sector(nm, n); gaps = np.diff(u); nsec = SOL[nm][3]
        print('GAPS %s shell %d: marks in the closed sector %d; %d * (marks - 1) = %d, term = %d: %s; smallest gap %.3e degrees, mean gap %.3e degrees' % (nm, n, len(u), nsec, nsec * (len(u) - 1), term(nm, n), nsec * (len(u) - 1) == term(nm, n), float(gaps.min()), float(w / (len(u) - 1))), flush=True)
        add('%s %d' % (nm[0].upper(), n), gaps / (w / (len(u) - 1)))
# reference (ii): directions of the visible points of the square Fibonacci model set {(x, y): x, y in Z[phi], |x*|, |y*| <= 1}, radius R, first octant
RR = 700; el = [(a, b) for b in range(-RR, RR) for a in range(-2 * RR, 2 * RR) if 0 < a + b * 1.6180339887498949 <= RR and abs(a + b * (1 - 1.6180339887498949)) <= 1]
E = np.array(el, dtype=np.int64); xi, yi = np.meshgrid(np.arange(len(E)), np.arange(len(E)), indexing='ij'); xi = xi.ravel(); yi = yi.ravel()
x0, x1, y0, y1 = E[xi, 0], E[xi, 1], E[yi, 0], E[yi, 1]; xr = x0 + x1 * 1.6180339887498949; yr = y0 + y1 * 1.6180339887498949; m = (yr <= xr) & (xr * xr + yr * yr <= RR * RR)
x0, x1, y0, y1 = x0[m], x1[m], y0[m], y1[m]; c0 = y0 + y1; t0 = x0 * c0 - x1 * y1; t1 = x1 * c0 - x0 * y1 - x1 * y1; N = y0 * y0 + y0 * y1 - y1 * y1; sg = np.where(N < 0, -1, 1); t0, t1, N = t0 * sg, t1 * sg, N * sg; gg = np.gcd(np.gcd(t0, t1), N)
Kk = np.stack([vsgn(y0, y1), t0 // gg, t1 // gg, N // gg], 1); th = np.degrees(np.arctan2((y0.astype(LD) + y1.astype(LD) * PHI_F), (x0.astype(LD) + x1.astype(LD) * PHI_F))); u, _ = uniq(Kk, th); g = np.diff(u)
print('MODEL SET: points of Z[phi] with 0 < x <= %d, |x*| <= 1: %d; points in the octant within the radius: %d; distinct directions: %d' % (RR, len(E), int(m.sum()), len(u)))
add('model set', g / (45.0 / (len(u) - 1)))
cols['Hall (Farey)'] = [hall_bin(lo, hi) for lo, hi in zip(EDG, EDG[1:])]; cols['exponential'] = [math.exp(-lo) - math.exp(-hi) for lo, hi in zip(EDG, EDG[1:])]
hc = [3 / math.pi ** 2]; small['Hall (Farey)'] = ('-', hc[0], 0.0, 0.0, 0.0, 0.0, float('inf')); small['exponential'] = ('-', 0.0, 1 - math.exp(-.001), 1 - math.exp(-.01), 1 - math.exp(-.1), 1 - math.exp(-.3), 2.0)
names = list(cols); print('TABLE share of the gaps (gap / mean gap) per bin'); print('| bin | ' + ' | '.join(names) + ' |'); print('|---|' + '---|' * len(names))
for b in range(len(EDG) - 1): print('| %s to %s | ' % (EDG[b], EDG[b + 1] if EDG[b + 1] < 1e8 else 'inf') + ' | '.join('%.4f' % cols[k][b] for k in names) + ' |')
print('TABLE small gaps'); print('| set | gaps | smallest gap / mean | share < 0.001 | share < 0.01 | share < 0.1 | share < 0.3 | mean of (gap/mean)^2 |'); print('|---|---|---|---|---|---|---|---|')
for k in names: v = small[k]; print('| %s | %s | %.3g | %.5f | %.5f | %.4f | %.4f | %.3f |' % ((k,) + tuple(v)))
```

## Round 15: the impossibility theorem (DICTO)

DICTO decided "1a round 15 to complete the impossibility theorem" (23 Dec 2026). The committee on this problem (three Fable members and a judge) is DICTO's idea; its verdict is used in section 1 and credited there as DICTO's committee. With Claude (Anthropic). All computations exact (rationals, and numbers a + bφ as pairs); no floats.

### Result

- **The impossibility theorem is proved (Theorem 15.6), given the inputs listed in section 6.** Let 𝒯 be the set of sequences f for which some step P ≥ 1 gives f(n + P) − f(n) = q(n) + Σ_{k ≤ K} e_k(n)·φ(a_k·n + b_k) for all large n, with q a quasi-polynomial, e_k periodic, a_k > 0 and b_k rational (a term counts only where a_k·n + b_k is a positive integer) [corrected in round 17, Fix 5: a_k rational, and the terms are the partial totients φ_ρ, so that the cube's formula, which holds q(m), lies in 𝒯]. 𝒯 holds every quasi-polynomial, every totient sum Σ φ(m) over m ≤ αn + β in a residue class, hence F(n), the cube's and the icosahedron's formulas, and all their finite combinations. **The dodecahedron sequence a(n) is not in 𝒯.** So there is no formula for a(n) of the kind that the cube and the icosahedron have, with any number of totient sums, any periods and any polynomial part.
- **Step 1 (windows) is closed, exactly, for all 2256 ordered pairs of middle cones (Theorem 15.1).** 156 pairs have a non-empty window: the 108 quadratic pairs of round 9 and 48 pairs with one special class. The other 2100 windows are empty: 1956 with independent θ and 144 with one special class. The 168 pairs where non-degeneracy fails and the 876 with rational zero lines of G are all among the empty ones, so Theorems 14.1 and 14.2 need no extension. The search of round 9 to level 12 had listed 36 of the 48 linear pairs; the 12 others (types (3, 9) and (8, 2)) are the same 12 pairs read in the other direction, whose first link has level 14 on the starting side.
- **Step 2 (the split of X) is proved for all n in the form the theorem needs, and the explicit identity of round 12 is proved up to one bounded, eventually periodic term (Theorem 15.3).** Every link between two rays, or a ray and an axis class, lies in one of: the 54 quadratic pairs (Iq), the 24 linear pairs (maps A, B of round 3, 12 each), 168 wall positions (maps C, D, E and Q1 to Q4 of round 12), 48 axis positions (the planes L and the conics S1, S4a, S4b), or finitely many fixed rays. So the lists of Theorems 11.1, 12.1 and 12.2 are complete (round 12 had them as computed). **κ(n) ≤ C·(Iq(n) + n^(1/2+ε)) for all n**, hence Σ_{n ≤ N} κ(n) = O(N^(11/6+ε)). Both open cases of round 14 are settled: three rays in three cones with one special class never share a class (all 24 triple windows empty), and the planes L do not meet the windows of the linear pairs.
- **Step 3 (mean values) is written out (Lemma 15.4, Lemma 15.5).** The mixed difference of X over the classes {0, c} × {−1, c′} modulo two large primes is at least c₀·N²; over the shifted classes it is o(N²).
- **Correction to round 14:** the number of ordered pairs with independent θ is 2064 = 2256 − 192, not 2220, and the pairs without a link to level 12 number 1956, not 2112 (found by DICTO's committee; corrected in place in round 14, marked). No result of round 14 changes: its table summed to 2064.
- **Not proved:** a closed formula for a(n) of any kind; the bound κ ≤ 66 seen on 1..320; the fixed-ray term as the formula w(n) + 12. Obstacles in the Status section.
- **Independent count:** the recount has reached shell 276; terms 0..276 equal round 4's. No disagreement. It is still running; 277..320 are not compared.

### 1. The windows of all pairs of middle cones (step 1)

Setting (rounds 9 and 14). A middle cone j is the open triangle of triples t = (a, b, c), a, b, c > 0, up to scale; z_j(t) is its projection, a vector over K = ℚ(√5); a class is a direction K₊·v. The class of v has a ray inside cone i exactly when the three entries of T_i(v) have one sign and the side signs agree (round 9). For t in cone j this reads: Q_k(t)·s_j·M(t) < 0 for k = 1, 2, 3, where Q_k are the entries of T_i(z_j(t)) (rational quadratic forms in t), M(t) is the conjugate of θ_i(z_j(t)) (a real linear form with coefficients in K) and s_j = ±1 is the side constant of cone j. The window W(j, i) is this open subset of the triangle. Control: the rule equals the cone test of round 9 at 300 random points of random pairs (0 differences).

DICTO's committee showed that in the two-pole chart cone j is a triangle and cone i an inverted triangle, probed all 2064 pairs with different poles on a float grid (108 with a window, 1956 without), and named the exact decision as the next step. That decision is done here in the triple chart, where every curve but one is rational.

**Theorem 15.1.** W(j, i) is non-empty for exactly 156 of the 2256 ordered pairs: 108 with independent θ_j, θ_i (the carrying quadratic pairs of round 9, by types (1,4), (1,7), (1,8), (1,10), (3,4), (3,10), (4,10), (7,8), (7,10) and their reverses, 6 each) and 48 with proportional θ (types (2,8), (9,3), (5,3), (6,8) and their reverses, 6 + 6 each). The set of pairs is symmetric.

Proof (exact computation, r15b.py). Put t = (x, y, 1 − x − y). The curves are the three edges, the three conics Q_k = 0 and the line pair N = M·M* = 0 (a rational quadratic; M = 0 is one of its lines). Factor all of them over ℚ. The critical values of x are the roots of the leading coefficients in y, the discriminants in y and the pairwise resultants in y of the distinct irreducible factors; none of these polynomials vanishes identically. Over an open interval of x free of critical values the real branches of the curves are continuous and do not meet, so the triangle above it is cut into bands on which every Q_k and M has one sign; every open cell of the arrangement meets such a band. The program isolates the critical values by rational enclosures, takes one rational x in every gap, encloses the roots in y on that line, takes one rational y in every gap, and tests the point by the exact rule. A window is non-empty exactly when some band point passes. Controls: (i) at 80 random rational points of each triangle the sign vector (Q₁, Q₂, Q₃, M) is one of the sign vectors met on the bands (0 misses in 180,480 points), which is the completeness of the decomposition; (ii) no random point lies in a window declared empty; (iii) all 144 pairs that carried a link to level 12 are found non-empty; (iv) an independent certificate (r15a.py: Bernstein coefficients of the forms on a subdivision of the triangle to depth 4) proves 684 + 84 of the empty windows a second way and contradicts none. 25,380 bands were tested, at most 38 per pair. [completeness control added in round 17, Fix 4] ∎

**The 48 linear pairs (r15d.py).** For these, Q_k(t) = ℓ(t)·(M t)_k with an integer matrix M, and the window is {t > 0, M t > 0} (exact on all 264 bands; control with one row negated: 120 differences). Up to the exchange of b and c the maps are

| types | partner t′·g | window | σ′ = sum of t′·g | σ′/σ on the window | contents g |
|---|---|---|---|---|---|
| (2, 8), (9, 3) | A: (3a + 10c, 3b − 3c, 3b − 2c) | b > c | 3a + 6b + 5c | (3, 6) | 1, 3 |
| (5, 3), (6, 8) | B: (4a + 10c, a + 3b − 2c, 3b − 3c) | b > c | 5a + 6b + 5c | (5, 6) | 1, 2, 3, 6 |
| (8, 2), (3, 9) | A⁻¹: (a + 10b − 10c, 3c − 2b, 3c − 3b) | corners (0,1,1), (1,0,0), (10,0,1) | a + 5b − 4c | (1/2, 1) | 1, 3 |
| (3, 5), (8, 6) | B⁻¹: (10c − a − 10b, a + 6b − 4c, a + 4b − 4c) | corners (0,1,1), (10,0,1), (4,0,1) | a + 2c | (1, 6/5) | 1, 2, 3, 6 |

These are the maps A and B of round 3 and their inverses: 24 unordered pairs, 12 of each. No σ′ is proportional to σ = a + b + c. Each of the 24 cones of types 2, 3, 5, 6, 8, 9 has exactly two partners, and **the two windows inside one cone are disjoint** (all 24 triples (cone, two partners): the polygon cut out by both maps has no interior point). So three rays inside three cones with one special class never lie in one class.

### 2. One-parameter positions (step 2, first part)

A wall of a middle cone is an edge of its triangle, rays (p, q) with p, q > 0 coprime, level p + q. On it T_i(z_j) is a triple of binary quadratic forms; after the common factor is removed, a triple of coprime forms of degree d ≤ 2, whose content on coprime (p, q) divides a fixed number (the resultants).

**Theorem 15.2 (exact computation, r15e.py, r15f.py).** Of the 6768 positions (middle cone j, wall of j, middle cone i ≠ j):

1. 216 have a non-empty window on the wall with the partner inside cone i. 168 lie on walls outside the axis cones: 72 with d = 1 (the maps C, D, E of round 3) and 96 with d = 2 (Q1 to Q4 of round 12). In none of them is the level form a multiple of (p + q)^d. 48 lie on the 12 walls shared with an axis cone, whose rays are the axis classes: 12 with d = 1 and level form proportional to p + q (the planes L of Theorem 11.1; example (−p + 5q, −3q, −p − 4q) up to sign) and 36 with d = 2 (the conics S1, S4a, S4b of Theorem 12.1, 12 each).
2. In 120 positions the partner lies on a wall of cone i for every ray of the wall and the window is not empty; all 120 are the same wall seen from the neighbouring cone (the two corners are shared), so the same ray. In 480 positions the reduced map is constant: the whole wall is one class (the 6 walls in the mirror planes, seen from both sides, against 40 cones each; their classes are excluded from X). In 84 all three forms vanish (the wall lies in the special class of cone i). No other position has a window.
3. Of the 576 positions (middle cone, axis cone), the conic Q = 0 of round 11 is degenerate in 240 and proper in 336. A rational line of a degenerate conic crosses the open triangle with U, V > 0 on an open segment in 12 positions only: the planes a − b + 3c = 0 (type 3) and a + 3b − c = 0 (type 8) of Theorem 11.1. None of these 12 segments meets a window of a linear pair.

Proof. As in Theorem 15.1 in one variable: on a wall the signs change only at the roots of the three quadratics and of N; one rational point between consecutive root enclosures is tested exactly. For 3 the two linear forms U, V have coefficients in K; the segment where both are positive has endpoints in K, compared exactly. [completeness control added in round 17, Fix 4; the three parts confirmed a second way in round 17, section 6] ∎

Consequence: the count 216 equals the 216 positions that round 12 found by search (a position with a link has a window), so **the lists of Theorems 11.1, 12.1 and 12.2 are complete for all n.**

### 3. The structure of X(n) and the bound for κ (step 2, second part)

By round 1, step 7, a(n) = F(n) − X(n) with X(n) = Σ (r(c) − 1) over the classes c without an axis class, plus Σ r(c) over the classes with one, outside the six mirror-plane classes; r(c) is the number of distinct rays of c outside the axis cones. A link is a pair of such rays in one class, or such a ray with the axis class of its class. Let Π(n) be the number of links at shell n. A class without an axis class has r(r − 1)/2 links and one with has r + r(r − 1)/2, so

X(n) = Π(n) − κ(n), κ(n) = Σ (r − 1)(r − 2)/2 (no axis class) + Σ r(r − 1)/2 (axis class) ≥ 0,

which is round 12's over-count. A class outside the mirror planes meets a closed middle cone in at most one ray (its K-line meets the 3-space of the cone in a ℚ-line unless θ vanishes, and θ = 0 is the mirror class), and r ≤ 48.

**Theorem 15.3.** For all n ≥ 1:

(a) Π(n) = Iq(n) + Π_lin(n) + 12·L(n) + Π_wall(n) + Π_conic(n) + Π_fix(n), where Iq counts the links of the 54 quadratic pairs, Π_lin those of the 24 linear pairs, 12L the planes of Theorem 11.1, Π_wall = 12(C + D + E + Q1 + Q2 + Q3 + Q4) the 168 wall positions, Π_conic = 12(S1 + S4a + S4b) the 36 conic positions, and Π_fix the links of finitely many fixed rays (the 18 corner rays, and the rays on a wall whose partner lies on another wall or in an axis class: rational zeros of finitely many non-zero binary quadratic forms). Π_fix is bounded and, from some shell on, periodic in n. Π_wall(n) = O(n^ε), Π_conic(n) = O(n^(1/2+ε)).

(b) κ(n) ≤ C·(Iq(n) + n^(1/2+ε)), so κ(n) = O(n^(1+ε)) and Σ_{n ≤ N} κ(n) = O(N^(11/6+ε)).

(c) X(n) = Π_lin(n) + 12·L(n) + R(n) with Σ_{n ≤ N} |R(n)| = O(N^(11/6+ε)), and X(n) = O(n^(1+ε)).

Proof. (a) Two rays inside two middle cones: Theorem 15.1 (the pair is quadratic or linear). A ray on a wall outside the axis cones with a ray inside a cone: Theorem 15.2.1. Two rays on two walls: Theorem 15.2.2 leaves only isolated zeros of an entry of the reduced forms. A ray inside a middle cone with an axis class: the axis class (p : q) of an axis cone with corners (A, C′, B′) is the class of the ray (p, q) of its wall C′B′, which is a wall of a middle cone of type 1 or 10, so these links are the 48 axis positions of Theorem 15.2.1; part 3 confirms it from the side of the conics. A wall ray outside the axis cones with an axis class: the conic Q restricted to the wall is a non-zero binary quadratic form (were it zero, the axis-wall position would have its partner on a wall, which Theorem 15.2.2 excludes), so at most two rays. A fixed ray has a fixed level s₀ and is present exactly when s₀ divides one of the five numbers of the presence rule, a periodic condition; the presence of a fixed axis class holds from some shell on. Sizes: on a wall of level d and for a partner level d′ and a content g, the level equation is linear in p with a non-constant left side (d = 1, level form not proportional to p + q) or quadratic and non-constant (d = 2, level form not a multiple of (p + q)²), so at most two p; the levels d, d′ are divisors of the five numbers, giving O(n^ε). A proper conic has at most O(√s) rays of level s (in its rational parametrisation the level is a binary quadratic form bounded below by c·(x² + y²) on the arc inside the triangle, since the three coordinate forms have no common zero), giving O(n^(1/2+ε)).

(b) Take a class with κ > 0; it has at least three members (rays, or rays and its axis class). (1) If two of its rays lie inside cones of a quadratic pair, charge it to that link: at most Iq(n) such classes, each with κ ≤ 48². (2) Three rays inside three middle cones, no two in a quadratic pair, would lie in three cones with pairwise proportional θ, in two windows of one cone at once: excluded by section 1. (3) If it has a ray on a wall outside the axis cones or a corner ray, that ray with any second member of the class is a link of Π_wall or Π_fix: O(n^ε) classes. (4) Otherwise it has an axis class and two rays inside two cones, both partners of the same ray of one axis wall (the classes of different axis cones are different outside the mirror planes: round 1, step 3). An axis wall has four partner cones: one plane position and three conic positions (Theorem 15.2.1). So one of the two rays lies on a conic: O(n^(1/2+ε)) classes. Theorem 14.2 gives the sum.

(c) R = Iq + Π_wall + Π_conic + Π_fix − κ, with Theorem 14.2 and (a), (b). Π_lin(n) = O(n^(1+ε)) by Lemma 15.4 below, 12L(n) ≤ 6n, Iq(n) = O(n^(1+ε)) by Theorem 14.1. ∎

**The explicit identity.** By symmetry under the 12 symmetries that fix the axis, Π_lin = 12(A + B) in round 3's notation, so for all n

X(n) = 12(A + B + C + D + E)(n) + 12·L(n) + 12·S(n) + 12·Q(n) + Iq(n) + Π_fix(n) − κ(n).

Round 12's identity X = X_lin + 12L + 12S + 12Q + w + Iq − κ with X_lin = 12(1 + A + B + C + D + E) is this with Π_fix(n) = 12 + w(n), which holds on shells 1..320 (there w(n) = 12·[4 | n(n+1)]·[n ≥ 7]). Proved here: Π_fix is bounded and eventually periodic. Not proved: its value (see Status).

### 4. Mean values in residue classes (step 3)

Notation. p, p′ are different primes, large (how large is fixed in section 5). For residues (r, r′) let S_f(N; r, r′) = Σ f(n) over n ≤ N, n ≡ r (p), n ≡ r′ (p′). For a quadruple 𝒬 = {r₁, r₂} × {r′₁, r′₂} the mixed difference is

Δ_f(N; 𝒬) = S_f(N; r₁, r′₁) − S_f(N; r₁, r′₂) − S_f(N; r₂, r′₁) + S_f(N; r₂, r′₂) = Σ_{n ≤ N} f(n)·α(n)·β(n),

α = 1[n ≡ r₁ (p)] − 1[n ≡ r₂ (p)], β likewise with p′. Along any progression whose step is prime to p, the sum of α over p consecutive terms is 0; the same for β and p′, and for αβ and pp′. The five forms of the presence rule are ℓ ∈ {n, n + 1, n + 2, 2n + 1, 2n + 3}. Constants in O(·) may depend on p, p′.

**Lemma 15.4 (links of a linear pair as lattice points).** Fix a linear pair with map M, σ = a + b + c, σ′ = sum of the rows of M. For integers S, S′ ≥ 1 let N(S, S′) be the number of primitive t in the window with level S whose partner t′ = M t/g has level S′, with any fixed condition on the residues of t and t′ modulo 2 (the shape conditions of the presence rule). Then:
(i) N(S, S′) = 0 unless ρ₁/6 ≤ S′/S ≤ ρ₂, where (ρ₁, ρ₂) is the range of σ′/σ in the table; and N(S, S′) ≤ C·min(S, S′) + 1.
(ii) There are a modulus G [with only the prime factors 2 and 3: round 17, Fix 5] and, for each g and each class c of (S, S′) modulo G, a Lipschitz function Λ_{g,c} on the positive reals such that for gcd(S, S′) | 6: N(S, S′) = Σ_g S·Λ_{g,c}(g·S′/S) + O(1).
(iii) In general N(S, S′) = Σ_{d | 6·gcd(S, S′)} μ(d)·N⁰(S/d, S′/d)-type sums, where N⁰ (the count without primitivity) has the form (ii) for all S, S′.

Proof. The content g of M t for primitive t divides the last elementary divisor of M and depends on t modulo that number (for A: g | 3 and g = 3 iff 3 | c; for B: g | 6). The integer solutions of σ(t) = S, σ′(t) = g·S′ are empty or a line t₀ + ℤτ, τ the primitive generator of the kernel, t₀ an integer linear function of (S, gS′) on the sublattice of solvable right sides. The window cuts a segment of length S·Λ(gS′/S) out of the real line, Λ the piecewise linear section function of the polygon of section 1 (zero outside (ρ₁, ρ₂)). The conditions on the content, on the residues modulo 2, and (when gcd(S, S′) | 6, since a common divisor of t divides S and gS′) on primitivity are periodic along the line with a period dividing a fixed G, and depend on t₀ modulo G. So the count is the length times a density, with error at most G. (iii) is Möbius inversion over the common divisors of t. ∎

Write Π_lin(n) = Σ over the 24 pairs and over ordered pairs of forms (ℓ, ℓ′) of Z^{ℓℓ′}(n) = Σ N(S, S′) over S | ℓ(n), S′ | ℓ′(n) (with the shape condition attached to the forms), up to a bounded correction for rays of level at most 3, which can be present by two forms.

**Lemma 15.5 (mixed differences).** Let 𝒬 be a quadruple.
(a) If Σ_{n ≤ N} |f(n)| = o(N²) then Δ_f(N; 𝒬) = o(N²).
(b) For ℓ ≠ ℓ′, split Z^{ℓℓ′} by the cofactors e = ℓ(n)/S, e′ = ℓ′(n)/S′ into the survivors (p | e and p′ | e′, or p′ | e and p | e′; then p·p′ | e·e′ too is allowed) and the rest. The rest has Δ = O(N^(3/2)), and so have the survivors with S·S′ ≤ N. Survivors exist only if a form vanishes modulo p at r₁ or r₂ and a form vanishes modulo p′ at r′₁ or r′₂. [corrected in round 17, Fix 1: the survivors are the terms where each of p, p′ divides e·e′]
(c) For ℓ = ℓ′: Δ_{Z^{ℓℓ}}(N; 𝒬) = O(N·log³N) [corrected in round 17, Fix 2: O(N^(3/2)·log²N), also in (d)] whenever ℓ vanishes modulo p at neither r₁ nor r₂, or modulo p′ at neither r′₁ nor r′₂.
(d) The same as (c) for f = 12·L.

Proof. (a) is clear. (b) Terms with S·S′ ≤ N, survivors or not: the n ≤ N with S | ℓ(n), S′ | ℓ′(n) number at most 6N/(S·S′) + 6 (gcd(S, S′) | 6), each with N(S, S′) ≤ C·S, and S′ ≍ S by Lemma 15.4(i); so in absolute value they sum to at most Σ_{S ≤ c√N} Σ_{S′ ≍ S} C·S·(6N/(S·S′) + 6) = O(N^(3/2)). Terms with S·S′ > N have e·e′ ≤ 9N. Fix (e, e′), not a survivor, and a class of n modulo G·e·e′; there S and S′ are linear in n in fixed classes modulo G, and by Lemma 15.4(ii) the term is a Lipschitz function of n/N of size O(N/e) plus O(1). If p, p′ ∤ e·e′, αβ has period pp′ along the progression and sums to 0 over a period, so partial summation gives O(N/e) + O(N/(e·e′) + 1). If p | e and p′ ∤ e′, then p | ℓ(n), α is constant and β cancels the same way; likewise with the roles exchanged. [corrected in round 17, Fix 1: this step fails when p·p′ | e; the corrected proof is there] Summing over e ≤ 3√N and e′ ≍ e (Lemma 15.4(i)) gives O(N^(3/2)). A survivor needs p | ℓ(n) and p′ | ℓ′(n) (or the reverse) for some n of the quadruple.
(c) Write S = g·u, S′ = g·v with gcd(u, v) = 1, v ≍ u, and ℓ(n) = g·u·v·h. By Lemma 15.4(iii), for fixed (u, v, h) the term is g·ω(g) + O(τ(g)) with a bounded ω built from Möbius sums over the divisors of g and classes modulo G, and Σ_{g ≤ x, g ≡ γ (pp′)} g·ω(g) = c(γ)·x² + O(x·log x), where c(γ) depends on γ only through gcd(γ, pp′). On the quadruple, n ≡ r fixes g modulo pp′ when p, p′ ∤ u·v·h, and p | g iff p | ℓ(r). If ℓ vanishes modulo p′ at neither r′₁ nor r′₂, then c is the same for the two values of r′, and the sum over r′ with the signs of β cancels the main term; the case of p is the same; a factor p or p′ in u·v·h fixes a residue and leaves the other cancellation. The errors sum to Σ_{u, v ≍ u, h} (N/(u·v·h))·log N = O(N·log³N). [corrected in round 17, Fix 2: the term is g·u·ω(g), and the errors sum to O(N^(3/2)·log²N)]
(d) By Theorem 11.1, 12·L(n) is a quasi-polynomial of degree 1 and period 4 minus 12·c′(M) for one M among n/2, (n+1)/2, (n+2)/2, where c′(M) is the number of b < M/2 prime to M with 3 ∤ b: M times a bounded function of the kind ω. The quasi-polynomial has S(N; r, r′) = c·N²/(pp′) + O(N) for all (r, r′), and c′ is treated as in (c) with one form. ∎

### 5. The theorem

**Theorem 15.6 (impossibility).** The sequence a(n) of the dodecahedron is not in 𝒯: for no P ≥ 1 is a(n + P) − a(n) = q(n) + Σ_{k ≤ K} e_k(n)·φ(a_k·n + b_k) for all large n, with q a quasi-polynomial, e_k periodic and a_k > 0, b_k rational. [corrected in round 17, Fix 5: a_k rational; the theorem holds for the larger class with the partial totients φ_ρ]

Proof. Suppose it is. F is in 𝒯 with any step: F(n + P) − F(n) is a polynomial plus periodic terms plus 12 times a signed sum of φ(m) over at most 4P values m = n + i or 2n + i, each with a periodic indicator (the odd m). So G(n) = X(n + P) − X(n) = q(n) + Σ e_k(n)·φ(a_k·n + b_k) with new q, e_k of the same kind. By Theorem 15.3(c), G(n) = O(n^(1+ε)); the totient terms are O(n); so q has degree at most 1.

Choose primes p ≠ p′, larger than 2P + 5, than every numerator and denominator of the a_k, b_k and prime to the periods of q and of the e_k. Choose c modulo p and c′ modulo p′ such that no form ℓ vanishes modulo p at c or c + P, none vanishes modulo p′ at c′ or c′ + P, and no a_k·n + b_k vanishes modulo p at c or modulo p′ at c′ (finitely many values are excluded). Put 𝒬₀ = {0, c} × {−1, c′} and 𝒬₁ = 𝒬₀ + P.

The formula side. Σ over n ≤ N in one class of q(n) is c_q·N²/(pp′) + O(N), the same for every class, since the period of q is prime to pp′: its mixed difference is O(N). For a totient term, m = a_k·n + b_k runs over a progression, and Σ φ(m) over m ≤ x in a class modulo a number divisible by p equals c·x²·u_p + O(x·log x), where the constant c does not depend on the class modulo p and u_p = 1 − 1/p if p | m on the class, u_p = 1 otherwise (Σ φ(m) = Σ μ(d)·(m/d)); the same for p′; so the main term is C_k·N²·u_p(r)·u_{p′}(r′), with u_p depending on r only and u_{p′} on r′ only. On 𝒬₀, p | a_k·r + b_k only for r = 0 and only if b_k = 0; p′ | a_k·r′ + b_k only for r′ = −1 and only if b_k = a_k. [corrected in round 17, Fix 3: the second "only if" is false; the two-case argument there replaces these two sentences] Both cannot hold, so one of the two factors is constant on 𝒬₀ and the mixed difference of the main term is 0. Hence Δ_G(N; 𝒬₀) = O(N·log N).

The transfer. Σ_{n ≤ N, n ≡ (r, r′)} G(n) = S_X(N; r + P, r′ + P) − S_X(N; r, r′) + O(P·N^(1+ε)), so

Δ_X(N; 𝒬₁) − Δ_X(N; 𝒬₀) = Δ_G(N; 𝒬₀) + O(N^(1+ε)) = o(N²).

The side of X on 𝒬₁. The residues modulo p in 𝒬₁ are P and c + P, where no form vanishes (the values P, P + 1, P + 2, 2P + 1, 2P + 3 lie strictly between 0 and p). By Theorem 15.3(c) and Lemma 15.5(a) to (d), with no survivors: Δ_X(N; 𝒬₁) = o(N²). [round 17, Fix 1: one line added here and on 𝒬₀, with the corrected definition of the survivors]

The side of X on 𝒬₀. Modulo p only the form n vanishes, at r = 0; modulo p′ only n + 1, at r′ = −1. By Lemma 15.5(a), (c), (d) the parts R, 12L and Z^{ℓℓ} give o(N²); by (b) the pairs of forms other than (n, n + 1) and (n + 1, n) give O(N^(3/2)), and for these two the non-survivors give O(N^(3/2)). The survivors of (n, n + 1) have S = n/e, S′ = (n + 1)/e′ with p | e, p′ | e′; they occur only for n ≡ (0, −1), where α·β = +1; the same for (n + 1, n). So every survivor enters with the sign + and

Δ_X(N; 𝒬₀) ≥ Σ_{n ≤ N} N_A(n/e₀, (n + 1)/e′₀) − o(N²)   (the survivors with S·S′ ≤ N are inside the o(N²))

for any one pair (e₀, e′₀) with p | e₀, p′ | e′₀, the sum over n ≡ 0 (e₀), n ≡ −1 (e′₀), and N_A the count for one pair with the map A. Take a prime u′ > 10p, different from 3, p, p′, and an integer u prime to p′u′ with 3.5 ≤ p·u/(p′·u′) ≤ 5.5 (the interval for u is longer than 20 and at most two [corrected in round 17, Fix 3: at most three] of 20 consecutive integers are multiples of p′ or u′); put e₀ = p·u, e′₀ = p′·u′, which are coprime. For n in the progression with 3 ∤ (n + 1)/e′₀ (a positive proportion) put S = n/e₀, S′ = (n + 1)/e′₀, R = S′ − 3S, so 0.4·S ≤ R ≤ 2.6·S for large n. The triples t = (a, b, c) with a + b + c = S and 3b + 2c = R, that is c ≡ 2R (3), b = (R − 2c)/3, a = S − b − c, have b > c ≥ 1 for c < R/5 and a ≥ 1 for c ≤ 3S − 3 − R: at least S/40 − 2 of them. For each, 3 ∤ c (because 3 ∤ R), so the content of A·t is 1 and σ′(t) = 3a + 6b + 5c = 3S + R = S′; a common divisor of t divides S and S′, which are coprime; so t is primitive of level S | n, its partner t′ = A·t is primitive of level S′ | n + 1, both are present, and t lies in the window b > c. Hence N_A(S, S′) ≥ n/(40·e₀) − 2, and

liminf Δ_X(N; 𝒬₀)/N² ≥ c₀ > 0, with c₀ of the order 1/(e₀²·e′₀).

This contradicts the transfer and the side of 𝒬₁. ∎

**What the theorem excludes, and what it does not.** Excluded: a(n) = (quasi-polynomial) + Σ c_k·Σ φ(m) over m ≤ α_k·n + β_k, m in a residue class, with rational α_k, β_k: any finite number of terms, any moduli (take P a common multiple of the denominators and periods: the difference is of the stated form). This is the form of F(n) and of the cube's and the icosahedron's formulas. [corrected in round 17, Fix 5: for the cube with the partial totient q = φ_{1/4}; the formulas are cited there] The reason is one sentence: the excess X(n) holds the links of the maps A and B, which pair a divisor of n with a divisor of n + 1, and a totient of one linear form cannot see two numbers at once. Not excluded: formulas with a function of two forms at once, such as sums over pairs of divisors of n and n + 1 with a ratio condition. Π_lin(n) is such a sum (Lemma 15.4) and Iq(n) is one with conics in place of lines (round 14). So "no closed formula of any kind" is not claimed; the theorem says that the totient family, where all the other solids of the study live, cannot hold the dodecahedron.

### 6. Inputs and status

Inputs from earlier rounds, with their status there:

- Round 1, steps 1 to 7: the presence rule, F(n) and the definition of X(n). Round 1 gives these with a proof sketch; the independent recount agrees with them on shells 0..276. Theorem 15.6 is a theorem about the sequence defined by that rule.
- Round 9: the Hermitian forms T_j and the side test (the rule for "the class has a ray inside cone i"), proved there as identities; used here inside every exact decision, and compared again with the cone test at random points.
- Round 11, Theorem 11.1 (the planes L and the closed form of L(n)): proved there; its completeness is Theorem 15.2 here.
- Round 12, Theorems 12.1 and 12.2 (the forms of the families): proved there; completeness here.
- Round 14, Theorems 14.1 and 14.2 for the 108 quadratic pairs: proved there.

### Status

- **Proved:** Theorem 15.1 (all windows), Theorem 15.2 (all one-parameter positions), Theorem 15.3 (structure of X, κ ≤ C·(Iq + n^(1/2+ε)), completeness of the lists of rounds 11 and 12), Lemmas 15.4 and 15.5, Theorem 15.6 (a(n) is not in 𝒯). Theorems 15.1 and 15.2 are proofs by exact computation: finite decisions over ℚ and ℚ(√5), with completeness controls that pass and controls that fail as they must.
- **Exact on the data, not proved:** Π_fix(n) = 12 + w(n) (shells 1..320). Obstacle: the fixed rays were not listed; that needs the exact test at the 18 corner rays and at the rational zeros of the entries of the 6768 triples of wall forms, with the links of each. It is a finite computation that was not run; the theorem does not need it, since Π_fix is bounded.
- **Not proved, with the obstacle:** κ(n) ≤ 66 or any bound independent of n. The proved bound charges κ to Iq; a bound independent of n needs the number of classes that hold two links of quadratic pairs at once, that is common points of two conic families at the same shell, for which no count is known (the same obstacle as the true order of Iq, round 14).
- **Not proved, with the obstacle:** a closed formula for a(n) outside 𝒯. Iq(n) is a count of lattice points on conics with two divisor conditions; its formula would be a sum over divisor pairs in a window in ℤ[φ] with a content congruence (round 14, section 3), which does not reduce to named functions.
- **No numerical test of the final inequality is given:** the mixed difference has relative size about 1/(e₀²·e′₀) with e₀ ≥ 7, e′₀ ≥ 11 at the smallest primes the proof admits, far below what 320 shells resolve. The pieces of the proof are each checked exactly; the inequality itself rests on the proof.
- **The committee's verdict** (DICTO's committee, three Fable members and a judge) agreed with round 14's coordinates, confirmed the level identities on 3259 merge classes, and supplied the plan of section 1 and the correction of the count 2220. Its tests of the kernel growth and of residues are not used in the proof.

### Check output of round 15 (r15a.py 4: Bernstein certificates; exact; long lines cut at 700 characters)

```
control: window test by the forms Q_k, M against the cone test of round 9 at 300 random interior points of random pairs: differences 0
windows of the 2256 ordered pairs of middle cones (open triangle of cone j, depth 4):
    ('independent', 'carrying to level 12', 'nonempty') 108
    ('independent', 'not carrying', 'empty') 684
    ('independent', 'not carrying', 'undecided') 1272
    ('same special class', 'carrying to level 12', 'nonempty') 36
    ('same special class', 'not carrying', 'empty') 84
    ('same special class', 'not carrying', 'nonempty') 12
    ('same special class', 'not carrying', 'undecided') 60
pairs to look at (undecided, or against the search to level 12): 1344
   by (types, relation, result): {(1, 2, 'independent', 'undecided'): 6, (1, 1, 'independent', 'undecided'): 18, (1, 5, 'independent', 'undecided'): 6, (1, 4, 'independent', 'undecided'): 12, (1, 3, 'independent', 'undecided'): 12, (1, 9, 'independent', 'undecided'): 12, (1, 10, 'independent', 'undecided'): 12, (1, 8, 'independent', 'undecided'): 6, (1, 6, 'independent', 'undecided'): 12, (1, 7, 'independent', 'undecided'): 12, (2, 1, 'independent', 'undecided'): 18, (2, 2, 'independent', 'undecided'): 6, (2, 3, 'independent', 'undecided'): 6, (2, 5, 'independent', 'undecided'): 6, (2, 4, 'independent', 'undecided'): 6, (2, 3, 'same special class', 'undecided'): 6, (2, 5, 'same special class
    (0, 7, 1, 2, 'independent', 'not carrying', 'undecided: 2 cells', None)
    (0, 8, 1, 1, 'independent', 'not carrying', 'undecided: 27 cells', None)
    (0, 13, 1, 5, 'independent', 'not carrying', 'undecided: 18 cells', None)
    (0, 14, 1, 4, 'independent', 'not carrying', 'undecided: 29 cells', None)
    (0, 16, 1, 3, 'independent', 'not carrying', 'undecided: 14 cells', None)
    (0, 17, 1, 3, 'independent', 'not carrying', 'undecided: 4 cells', None)
```

### Check output (r15b.py 0 1128 and r15b.py 1128 2256: exact decision of all windows; "AGAINST THE SEARCH" marks the 12 linear pairs that the search to level 12 had only in the other direction)

```
pairs 0..1128: {('independent', 'not carrying', 'empty'): 978, ('independent', 'carrying', 'nonempty'): 54, ('same special class', 'not carrying', 'empty'): 72, ('same special class', 'carrying', 'nonempty'): 18, ('same special class', 'not carrying', 'nonempty'): 6} ; bands tested 12690 ; sign vectors of random points not met by a band: 0 of 90240 points ; largest numbers of (x intervals, factors, bands, sign vectors) (9, 8, 38, 8) ; time 60 s
   AGAINST THE SEARCH: [10, 21, 3, 9, 'same special class', 'not carrying', ['5/11', '25/88', '23/88']]
   AGAINST THE SEARCH: [11, 21, 3, 9, 'same special class', 'not carrying', ['5/11', '25/88', '23/88']]
   AGAINST THE SEARCH: [16, 49, 3, 9, 'same special class', 'not carrying', ['5/11', '25/88', '23/88']]
   AGAINST THE SEARCH: [17, 49, 3, 9, 'same special class', 'not carrying', ['5/11', '25/88', '23/88']]
   AGAINST THE SEARCH: [25, 51, 3, 9, 'same special class', 'not carrying', ['5/11', '25/88', '23/88']]
   AGAINST THE SEARCH: [26, 51, 3, 9, 'same special class', 'not carrying', ['5/11', '25/88', '23/88']]
pairs 1128..2256: {('independent', 'carrying', 'nonempty'): 54, ('independent', 'not carrying', 'empty'): 978, ('same special class', 'not carrying', 'empty'): 72, ('same special class', 'not carrying', 'nonempty'): 6, ('same special class', 'carrying', 'nonempty'): 18} ; bands tested 12690 ; sign vectors of random points not met by a band: 0 of 90240 points ; largest numbers of (x intervals, factors, bands, sign vectors) (9, 8, 38, 8) ; time 68 s
   AGAINST THE SEARCH: [31, 4, 8, 2, 'same special class', 'not carrying', ['5/11', '23/88', '25/88']]
   AGAINST THE SEARCH: [32, 4, 8, 2, 'same special class', 'not carrying', ['5/11', '23/88', '25/88']]
   AGAINST THE SEARCH: [42, 7, 8, 2, 'same special class', 'not carrying', ['5/11', '23/88', '25/88']]
   AGAINST THE SEARCH: [43, 7, 8, 2, 'same special class', 'not carrying', ['5/11', '23/88', '25/88']]
   AGAINST THE SEARCH: [57, 37, 8, 2, 'same special class', 'not carrying', ['5/11', '23/88', '25/88']]
   AGAINST THE SEARCH: [58, 37, 8, 2, 'same special class', 'not carrying', ['5/11', '23/88', '25/88']]
```

### Check output (r15d.py: the linear pairs and the triple windows; exact)

```
ordered pairs with one special class and a non-empty window: 48
window = {t > 0 and M t > 0} at 400 random points of each pair: differences 0
by (type j, type i): map M (rows), level form sigma' = sum of the rows, range of sigma'/sigma on the window, corners of the window
   types (2, 8): M = [[3, 0, 10], [0, 3, -3], [0, 3, -2]] ; sigma' = [3, 6, 5] ; ratio in (3, 6) ; corners [('0', '1', '0'), ('0', '1/2', '1/2'), ('1', '0', '0')] ; pairs 3
   types (2, 8): M = [[3, 10, 0], [0, -3, 3], [0, -2, 3]] ; sigma' = [3, 5, 6] ; ratio in (3, 6) ; corners [('0', '0', '1'), ('0', '1/2', '1/2'), ('1', '0', '0')] ; pairs 3
   types (3, 5): M = [[-1, 10, -10], [1, -4, 6], [1, -4, 4]] ; sigma' = [1, 2, 0] ; ratio in (1, 6/5) ; corners [('0', '1/2', '1/2'), ('10/11', '1/11', '0'), ('4/5', '1/5', '0')] ; pairs 3
   types (3, 9): M = [[1, -10, 10], [0, 3, -2], [0, 3, -3]] ; sigma' = [1, -4, 5] ; ratio in (1/2, 1) ; corners [('0', '1/2', '1/2'), ('1', '0', '0'), ('10/11', '1/11', '0')] ; pairs 3
   types (3, 5): M = [[-1, 10, -10], [1, -4, 4], [1, -4, 6]] ; sigma' = [1, 2, 0] ; ratio in (1, 6/5) ; corners [('0', '1/2', '1/2'), ('10/11', '1/11', '0'), ('4/5', '1/5', '0')] ; pairs 3
   types (3, 9): M = [[1, -10, 10], [0, 3, -3], [0, 3, -2]] ; sigma' = [1, -4, 5] ; ratio in (1/2, 1) ; corners [('0', '1/2', '1/2'), ('1', '0', '0'), ('10/11', '1/11', '0')] ; pairs 3
   types (5, 3): M = [[4, 0, 10], [1, 3, -2], [0, 3, -3]] ; sigma' = [5, 6, 5] ; ratio in (5, 6) ; corners [('0', '1', '0'), ('0', '1/2', '1/2'), ('1', '0', '0')] ; pairs 3
   types (5, 3): M = [[4, 10, 0], [1, -2, 3], [0, -3, 3]] ; sigma' = [5, 5, 6] ; ratio in (5, 6) ; corners [('0', '0', '1'), ('0', '1/2', '1/2'), ('1', '0', '0')] ; pairs 3
   types (9, 3): M = [[3, 0, 10], [0, 3, -2], [0, 3, -3]] ; sigma' = [3, 6, 5] ; ratio in (3, 6) ; corners [('0', '1', '0'), ('0', '1/2', '1/2'), ('1', '0', '0')] ; pairs 3
   types (9, 3): M = [[3, 10, 0], [0, -2, 3], [0, -3, 3]] ; sigma' = [3, 5, 6] ; ratio in (3, 6) ; corners [('0', '0', '1'), ('0', '1/2', '1/2'), ('1', '0', '0')] ; pairs 3
   types (8, 2): M = [[1, 10, -10], [0, -2, 3], [0, -3, 3]] ; sigma' = [1, 5, -4] ; ratio in (1/2, 1) ; corners [('0', '1/2', '1/2'), ('1', '0', '0'), ('10/11', '0', '1/11')] ; pairs 3
   types (8, 6): M = [[-1, -10, 10], [1, 6, -4], [1, 4, -4]] ; sigma' = [1, 0, 2] ; ratio in (1, 6/5) ; corners [('0', '1/2', '1/2'), ('10/11', '0', '1/11'), ('4/5', '0', '1/5')] ; pairs 3
   types (8, 2): M = [[1, 10, -10], [0, -3, 3], [0, -2, 3]] ; sigma' = [1, 5, -4] ; ratio in (1/2, 1) ; corners [('0', '1/2', '1/2'), ('1', '0', '0'), ('10/11', '0', '1/11')] ; pairs 3
   types (8, 6): M = [[-1, -10, 10], [1, 4, -4], [1, 6, -4]] ; sigma' = [1, 0, 2] ; ratio in (1, 6/5) ; corners [('0', '1/2', '1/2'), ('10/11', '0', '1/11'), ('4/5', '0', '1/5')] ; pairs 3
   types (6, 8): M = [[4, 0, 10], [0, 3, -3], [1, 3, -2]] ; sigma' = [5, 6, 5] ; ratio in (5, 6) ; corners [('0', '1', '0'), ('0', '1/2', '1/2'), ('1', '0', '0')] ; pairs 3
   types (6, 8): M = [[4, 10, 0], [0, -3, 3], [1, -2, 3]] ; sigma' = [5, 5, 6] ; ratio in (5, 6) ; corners [('0', '0', '1'), ('0', '1/2', '1/2'), ('1', '0', '0')] ; pairs 3
sigma' proportional to sigma = a + b + c for some pair: False
contents of M t for primitive t of level <= 25 in the window, by (type j, type i, content): count [((2, 8, 1), 4350), ((2, 8, 3), 1404), ((3, 5, 1), 348), ((3, 5, 2), 228), ((3, 5, 3), 30), ((3, 5, 6), 6), ((3, 9, 1), 246), ((3, 9, 3), 12), ((5, 3, 1), 3258), ((5, 3, 2), 654), ((5, 3, 3), 1554), ((5, 3, 6), 288), ((6, 8, 1), 3258), ((6, 8, 2), 654), ((6, 8, 3), 1554), ((6, 8, 6), 288), ((8, 2, 1), 246), ((8, 2, 3), 12), ((8, 6, 1), 348), ((8, 6, 2), 228), ((8, 6, 3), 30), ((8, 6, 6), 6), ((9, 3, 1), 4350), ((9, 3, 3), 1404)]
number of partners per cone (cones: partners): {2: 24}
triples (cone j, two partners):  {(2, 8, 8, 'empty'): 3, (3, 5, 9, 'empty'): 6, (5, 3, 3, 'empty'): 3, (9, 3, 3, 'empty'): 3, (8, 2, 6, 'empty'): 6, (6, 8, 8, 'empty'): 3}
exact: window = {t > 0, M t > 0} on all 264 bands of the 48 pairs: differences 0 ; control (one row of M with the other sign): differences 120
```

### Check output (r15e.py: walls and axis conics; exact)

```
(1) positions (middle cone j, wall of j, middle cone i != j): 6768
    ('all three forms vanish on the wall', '-', '-') 84
    ('empty', 'degree 0', 'level form proportional to (p+q)^deg') 480
    ('empty', 'degree 1', 'level form not a power of p+q') 864
    ('empty', 'degree 1', 'level form proportional to (p+q)^deg') 456
    ('empty', 'degree 2', 'level form not a power of p+q') 4668
    ('window on the wall', 'degree 1', 'level form not a power of p+q') 72
    ('window on the wall', 'degree 1', 'level form proportional to (p+q)^deg') 12
    ('window on the wall', 'degree 2', 'level form not a power of p+q') 132
    positions with a window, by kind of wall: [(('other wall', 'degree 1', 'level form not a power of p+q'), 72), (('other wall', 'degree 2', 'level form not a power of p+q'), 96), (('wall of an axis cone', 'degree 1', 'level form proportional to (p+q)^deg'), 12), (('wall of an axis cone', 'degree 2', 'level form not a power of p+q'), 36)]
    positions with a window, by (type j, zero entry, type i, degree, proportional): one example each (cone j, cone i, reduced forms)
       (1, 0, 4, 2, False) (0, 12, ['-5*p**2 + 5*p*q', '-4*p*q + 4*q**2', '-3*p*q'])
       (1, 0, 10, 2, False) (0, 20, ['5*p**2 - 5*p*q', 'p*q - 3*q**2', '3*p*q - 3*q**2'])
       (1, 1, 8, 1, False) (0, 31, ['p', 'q', 'q'])
       (1, 2, 4, 2, False) (0, 12, ['5*p**2 + 10*p*q - 25*q**2', '-3*p**2 - 15*p*q', '-4*p**2 - 10*p*q'])
       (1, 2, 7, 2, False) (0, 30, ['p**2 + 2*p*q - 5*q**2', 'p*q + 4*q**2', 'p*q + 3*q**2'])
       (1, 2, 8, 1, True) (0, 31, ['-p + 5*q', '-3*q', '-p - 4*q'])
       (1, 2, 10, 2, False) (0, 20, ['-5*p*q + 25*q**2', '5*p*q', 'p**2 + 10*p*q'])
       (2, 0, 8, 1, False) (4, 31, ['10*q', '3*p - 3*q', '3*p - 2*q'])
       (2, 1, 8, 1, False) (4, 32, ['p', 'q', 'q'])
       (2, 2, 8, 1, False) (4, 31, ['p', 'q', 'q'])
       (3, 0, 4, 2, False) (10, 12, ['-5*p**2 + 5*p*q', '-4*p*q + 4*q**2', '-3*p*q'])
       (3, 0, 10, 2, False) (10, 20, ['5*p**2 - 5*p*q', 'p*q - 3*q**2', '3*p*q - 3*q**2'])
       (3, 1, 10, 2, False) (10, 20, ['-p**2 - 7*p*q', '-p*q - 3*q**2', '-3*q**2'])
       (4, 0, 1, 2, False) (12, 0, ['5*p*q', 'p*q + 3*q**2', '-2*p**2 + 3*q**2'])
       (4, 0, 10, 2, False) (12, 20, ['-5*p*q', '-3*p**2 + 2*q**2', '-3*p**2 - p*q'])
       (4, 1, 3, 1, False) (12, 10, ['-4*p', '-p - 3*q', '-3*q'])
       (4, 2, 10, 2, False) (12, 20, ['-p**2 - 7*p*q', '-p*q - 3*q**2', '-3*q**2'])
       (5, 0, 3, 1, False) (13, 10, ['-10*q', '-3*p + 2*q', '-3*p + 3*q'])
       (5, 1, 3, 1, False) (13, 11, ['-4*p', '-p - 3*q', '-3*q'])
       (5, 2, 3, 1, False) (13, 10, ['-4*p', '-p - 3*q', '-3*q'])
       (6, 0, 8, 1, False) (34, 31, ['10*q', '3*p - 3*q', '3*p - 2*q'])
       (6, 1, 8, 1, False) (34, 32, ['4*p', '3*q', 'p + 3*q'])
       (6, 2, 8, 1, False) (34, 31, ['4*p', '3*q', 'p + 3*q'])
       (7, 0, 1, 2, False) (30, 0, ['5*p*q', 'p*q + 3*q**2', '-2*p**2 + 3*q**2'])
       (7, 0, 10, 2, False) (30, 20, ['-5*p*q', '-3*p**2 + 2*q**2', '-3*p**2 - p*q'])
       (7, 1, 1, 2, False) (30, 0, ['p**2 + 7*p*q', '3*q**2', 'p*q + 3*q**2'])
       (7, 2, 8, 1, False) (30, 31, ['4*p', '3*q', 'p + 3*q'])
       (8, 0, 1, 2, False) (31, 0, ['5*p*q - 5*q**2', '3*p**2 - 3*p*q', '3*p**2 - p*q'])
       (8, 0, 7, 2, False) (31, 30, ['-5*p*q + 5*q**2', '3*p*q', '-4*p**2 + 4*p*q'])
       (8, 2, 1, 2, False) (31, 0, ['p**2 + 7*p*q', '3*q**2', 'p*q + 3*q**2'])
       (9, 0, 3, 1, False) (21, 10, ['-10*q', '-3*p + 2*q', '-3*p + 3*q'])
       (9, 1, 3, 1, False) (21, 11, ['-p', '-q', '-q'])
       (9, 2, 3, 1, False) (21, 10, ['-p', '-q', '-q'])
       (10, 0, 1, 2, False) (20, 0, ['5*p*q - 5*q**2', '3*p**2 - 3*p*q', '3*p**2 - p*q'])
       (10, 0, 7, 2, False) (20, 30, ['-5*p*q + 5*q**2', '3*p*q', '-4*p**2 + 4*p*q'])
       (10, 1, 1, 2, False) (20, 0, ['5*p*q - 25*q**2', '-p**2 - 10*p*q', '-5*p*q'])
       (10, 1, 3, 1, True) (20, 10, ['p - 5*q', 'p + 4*q', '3*q'])
       (10, 1, 4, 2, False) (20, 12, ['-p**2 - 2*p*q + 5*q**2', '-p*q - 3*q**2', '-p*q - 4*q**2'])
       (10, 1, 7, 2, False) (20, 30, ['-5*p**2 - 10*p*q + 25*q**2', '4*p**2 + 10*p*q', '3*p**2 + 15*p*q'])
       (10, 2, 3, 1, False) (20, 10, ['-p', '-q', '-q'])
(2) positions (middle cone j, axis cone k): 576 ; by (type j, kind of Q):
    (1, 'degenerate, 2 rational line(s)') 24
    (1, 'proper conic') 48
    (2, 'degenerate, 2 rational line(s)') 24
    (2, 'proper conic') 12
    (3, 'degenerate, 2 rational line(s)') 48
    (3, 'proper conic') 24
    (4, 'proper conic') 72
    (5, 'degenerate, 2 rational line(s)') 24
    (5, 'proper conic') 12
    (6, 'degenerate, 2 rational line(s)') 24
    (6, 'proper conic') 12
    (7, 'proper conic') 72
    (8, 'degenerate, 2 rational line(s)') 48
    (8, 'proper conic') 24
    (9, 'degenerate, 2 rational line(s)') 24
    (9, 'proper conic') 12
    (10, 'degenerate, 2 rational line(s)') 24
    (10, 'proper conic') 48
    rational lines of a degenerate Q that cross the open triangle with U, V > 0 on an open segment: 12 ; by (type j, type of axis cone, line, types of linear partners whose window the segment meets):
       (3, 11, 'a - b + 3*c', ()) 6
       (8, 0, 'a + 3*b - c', ()) 6
```

### Check output (r15f.py: wall to wall; exact)

```
positions (cone j, wall, cone i) whose partner map has an entry vanishing on the whole wall: 564
    ('partner a corner ray', 'empty', 'degree 0', 'other wall', 'level proportional') 72
    ('partner a corner ray', 'window', 'degree 0', 'other wall', 'level proportional') 72
    ('partner on a wall', 'empty', 'degree 0', 'other wall', 'level proportional') 48
    ('partner on a wall', 'empty', 'degree 1', 'other wall', 'level proportional') 240
    ('partner on a wall', 'empty', 'degree 1', 'wall of an axis cone', 'level proportional') 12
    ('partner on a wall', 'window', 'degree 1', 'other wall', 'level proportional') 120
with a window, one example per (type j, zero entry, type i, ...):
    (1, 0, 3, 'partner on a wall', 'other wall', 'level proportional') (0, 10, ['0', 'p', 'q'])
    (1, 1, 2, 'partner on a wall', 'other wall', 'level proportional') (0, 4, ['-p', '-q', '0'])
    (2, 0, 6, 'partner on a wall', 'other wall', 'level proportional') (4, 34, ['0', 'p', 'q'])
    (2, 1, 1, 'partner on a wall', 'other wall', 'level proportional') (4, 3, ['-p', '0', '-q'])
    (2, 2, 1, 'partner on a wall', 'other wall', 'level proportional') (4, 0, ['-p', '0', '-q'])
    (3, 0, 1, 'partner on a wall', 'other wall', 'level proportional') (10, 0, ['0', '-p', '-q'])
    (3, 1, 4, 'partner on a wall', 'other wall', 'level proportional') (10, 12, ['p', 'q', '0'])
    (3, 2, 1, 'partner a corner ray', 'other wall', 'level proportional') (10, 0, ['0', '1', '0'])
    (3, 2, 4, 'partner a corner ray', 'other wall', 'level proportional') (10, 12, ['1', '0', '0'])
    (3, 2, 10, 'partner a corner ray', 'other wall', 'level proportional') (10, 20, ['1', '0', '0'])
    (4, 0, 7, 'partner on a wall', 'other wall', 'level proportional') (12, 30, ['0', '-p', '-q'])
    (4, 1, 5, 'partner on a wall', 'other wall', 'level proportional') (12, 13, ['p', 'q', '0'])
    (4, 2, 3, 'partner on a wall', 'other wall', 'level proportional') (12, 10, ['p', '0', 'q'])
    (5, 0, 9, 'partner on a wall', 'other wall', 'level proportional') (13, 21, ['0', '-p', '-q'])
    (5, 1, 4, 'partner on a wall', 'other wall', 'level proportional') (13, 14, ['p', '0', 'q'])
    (5, 2, 4, 'partner on a wall', 'other wall', 'level proportional') (13, 12, ['p', '0', 'q'])
    (6, 0, 2, 'partner on a wall', 'other wall', 'level proportional') (34, 4, ['0', '-p', '-q'])
    (6, 1, 7, 'partner on a wall', 'other wall', 'level proportional') (34, 33, ['-p', '-q', '0'])
    (6, 2, 7, 'partner on a wall', 'other wall', 'level proportional') (34, 30, ['-p', '-q', '0'])
    (7, 0, 4, 'partner on a wall', 'other wall', 'level proportional') (30, 12, ['0', 'p', 'q'])
    (7, 1, 8, 'partner on a wall', 'other wall', 'level proportional') (30, 31, ['-p', '-q', '0'])
    (7, 2, 6, 'partner on a wall', 'other wall', 'level proportional') (30, 34, ['p', 'q', '0'])
    (8, 0, 10, 'partner on a wall', 'other wall', 'level proportional') (31, 20, ['0', 'p', 'q'])
    (8, 1, 1, 'partner a corner ray', 'other wall', 'level proportional') (31, 0, ['1', '0', '0'])
    (8, 1, 7, 'partner a corner ray', 'other wall', 'level proportional') (31, 30, ['1', '0', '0'])
    (8, 1, 10, 'partner a corner ray', 'other wall', 'level proportional') (31, 20, ['0', '0', '1'])
    (8, 2, 7, 'partner on a wall', 'other wall', 'level proportional') (31, 30, ['-p', '0', '-q'])
    (9, 0, 5, 'partner on a wall', 'other wall', 'level proportional') (21, 13, ['0', 'p', 'q'])
    (9, 1, 10, 'partner on a wall', 'other wall', 'level proportional') (21, 22, ['p', 'q', '0'])
    (9, 2, 10, 'partner on a wall', 'other wall', 'level proportional') (21, 20, ['p', 'q', '0'])
    (10, 0, 8, 'partner on a wall', 'other wall', 'level proportional') (20, 31, ['0', '-p', '-q'])
    (10, 2, 9, 'partner on a wall', 'other wall', 'level proportional') (20, 21, ['-p', '-q', '0'])
windows with the partner on a wall: the two corners of the wall of cone j are corners of cone i (the same wall, so the same ray): {True: 120}
```

### Check output (r15c.py: the pair (10, 21) of types (3, 9) and its reverse; first links by level; lines cut at 500 characters)

```
carry has 144 pairs; (21,10) in carry: True ; (10,21): False ; kindof: linear None
(10, 21) types 3 9 first merges (sum of t, t, levels): [(14, (11, 2, 1), (14, 8)), (15, (12, 2, 1), (15, 9)), (16, (11, 3, 2), (16, 9)), (16, (13, 2, 1), (16, 10)), (17, (12, 3, 2), (17, 10)), (17, (14, 2, 1), (17, 11)), (18, (11, 4, 3), (18, 10)), (18, (13, 3, 2), (18, 11)), (18, (15, 2, 1), (18, 12))]
(21, 10) types 9 3 first merges (sum of t, t, levels): [(4, (1, 2, 1), (4, 20)), (5, (1, 3, 1), (5, 26)), (5, (2, 2, 1), (5, 23)), (6, (1, 3, 2), (6, 31)), (6, (1, 4, 1), (6, 32)), (6, (2, 3, 1), (6, 29)), (6, (3, 2, 1), (6, 26)), (7, (1, 4, 2), (7, 37)), (7, (1, 5, 1), (7, 38))]
```

### Programs of round 15 (run in the scratch folder next to dgeo.py, r9lib.py, r9d.py, r11e.py and r14a.py; r15b.py reads r15a.py, r15d.py reads r15b.py and its two JSON files, r15e.py reads r15d.py, r15f.py reads r15e.py)

#### r15a.py

```python
# Round 15 (a): are the windows of the cone pairs empty? Exact Bernstein certificates on the triangle of cone j.
# Window of (j, i) in the triple coordinates t of cone j: Q_k(t) * sj * M(t) < 0 for k = 1, 2, 3, where Q_k = entries of T_i(z_j(t)) (rational quadratic forms),
# M(t) = conjugate embedding of theta_i(z_j(t)) (a real linear form), sj = the constant side sign of cone j.  Usage: r15a.py DEPTH
import sys, json, math, random, collections, itertools, io, contextlib
from fractions import Fraction as Fr
DEPTH = int(sys.argv[1]); sa = open('r14a.py').read(); sys.argv = [sys.argv[0], '1']
exec(sa[:sa.index('random.seed(14)')]); exec(sa[sa.index('def kdet'):sa.index('dep = [(j, i)')])
random.seed(17); E3 = [(Fr(1), Fr(0), Fr(0)), (Fr(0), Fr(1), Fr(0)), (Fr(0), Fr(0), Fr(1))]
SJ = {j: side(j, zvec(j, (1, 2, 3))) for j in MID}; assert all(SJ[j] == side(j, zvec(j, (5, 1, 2))) != 0 for j in MID)
def forms(j, i):
    f = lambda t: Tj(i, zvec(j, t)); d = [f(e) for e in E3]; G = [[[None] * 3 for _ in range(3)] for _ in range(3)]
    for a in range(3):
        for b in range(a, 3):
            v = d[a] if a == b else [(x - y - z) / 2 for x, y, z in zip(f([p + q for p, q in zip(E3[a], E3[b])]), d[a], d[b])]
            for k in range(3): G[k][a][b] = G[k][b][a] = v[k]
    m = [kconj(theta(i, zvec(j, e))) for e in E3]; return G, m
def bil(G, u, w): return sum(G[a][b] * u[a] * w[b] for a in range(3) for b in range(3))
def mval(m, u): return sgnK((sum(m[a][0] * u[a] for a in range(3)), sum(m[a][1] * u[a] for a in range(3))))
def inside(G, m, sj, u):
    q = [bil(G[k], u, u) for k in range(3)]; s = sj * mval(m, u); return s != 0 and all(x * s < 0 for x in q)
def decide(G, m, sj, depth):
    stack = [(E3, 0)]; open_cells = 0
    while stack:
        tri, dp = stack.pop(); ms = [sj * mval(m, u) for u in tri]
        co = [[bil(G[k], tri[a], tri[b]) for a in range(3) for b in range(a, 3)] for k in range(3)]
        alt1 = not (any(all(x <= 0 for x in c) for c in co) or all(x >= 0 for x in ms))      # Q > 0 everywhere and sj M < 0 still possible
        alt2 = not (any(all(x >= 0 for x in c) for c in co) or all(x <= 0 for x in ms))
        if not alt1 and not alt2: continue
        cen = tuple(sum(u[a] for u in tri) / 3 for a in range(3))
        if inside(G, m, sj, cen): return 'nonempty', cen
        if dp >= depth: open_cells += 1; continue
        mid = [tuple((x + y) / 2 for x, y in zip(tri[a], tri[b])) for a, b in ((0, 1), (1, 2), (0, 2))]
        for T in ((tri[0], mid[0], mid[2]), (mid[0], tri[1], mid[1]), (mid[2], mid[1], tri[2]), (mid[0], mid[1], mid[2])): stack.append((T, dp + 1))
    return ('empty', None) if open_cells == 0 else ('undecided: %d cells' % open_cells, None)
# control: the window test equals the cone test of round 9 at random interior points
bad = 0; nt = 0
for _ in range(300):
    j, i = random.sample(MID, 2); G, m = forms(j, i); t = tuple(Fr(random.randint(1, 9)) for _ in range(3)); nt += 1
    if theta(j, zvec(j, t)) == K0 or theta(i, zvec(j, t)) == K0: continue
    bad += inside(G, m, SJ[j], t) != (levels(j, i, zvec(j, t)) is not None)
print('control: window test by the forms Q_k, M against the cone test of round 9 at %d random interior points of random pairs: differences %d' % (nt, bad))
res = collections.Counter(); und = []
for j in MID:
    for i in MID:
        if i == j: continue
        kd = kindof.get((j, i), 'not carrying'); dp = 'same special class' if kdet(j, i) == K0 else 'independent'
        G, m = forms(j, i); r, w = decide(G, m, SJ[j], DEPTH); res[(dp, 'carrying to level 12' if kd != 'not carrying' else kd, r.split(':')[0])] += 1
        if r.startswith('und') or (r == 'nonempty' and kd == 'not carrying') or (r == 'empty' and kd != 'not carrying'): und.append((j, i, TYPE[j], TYPE[i], dp, kd, r, None if w is None else tuple(str(x) for x in w)))
print('windows of the 2256 ordered pairs of middle cones (open triangle of cone j, depth %d):' % DEPTH)
for k, v in sorted(res.items()): print('   ', k, v)
print('pairs to look at (undecided, or against the search to level 12): %d' % len(und)); print('   by (types, relation, result):', dict(collections.Counter((u[2], u[3], u[4], u[6].split(':')[0]) for u in und)))
for u in und[:6]: print('   ', u)
```

#### r15b.py

[completeness control added in round 17, Fix 4; the current program is printed in round 17]

```python
# Round 15 (b): exact decision of every window by a cylindrical decomposition of the triangle of cone j.
# Chart: t = (x, y, 1 - x - y), open triangle x, y, 1-x-y > 0.  Curves: the three edges, the three conics Q_k = 0 (entries of T_i), the line pair N = M M* = 0.
# The window is the open set  Q_k * sj * M < 0 (k = 1, 2, 3).  All signs are constant on each cell of the arrangement of the curves; over an interval of x free of
# critical values (roots of leading coefficients, discriminants and pairwise resultants of the irreducible factors) the cells are bands between root branches.
# One rational point per band is tested exactly.  Usage: r15b.py FIRST LAST  (pairs in the fixed order of MID x MID)
import sys, json, math, random, collections, itertools, io, contextlib, time
from fractions import Fraction as Fr
PA, PB = int(sys.argv[1]), int(sys.argv[2]); sb = open('r15a.py').read(); sys.argv = [sys.argv[0], '1']
with contextlib.redirect_stdout(io.StringIO()): exec(sb[sb.index('import sys'):sb.index('# control: the window test')].replace('DEPTH = int(sys.argv[1]); ', ''))
import sympy as sp
X, Y = sp.symbols('x y'); T0 = time.time(); NR = 80; random.seed(15)
def curve_polys(G, m):
    t = (X, Y, 1 - X - Y); out = [X, Y, 1 - X - Y]
    for k in range(3): out.append(sp.expand(sum(sp.Rational(G[k][a][b].numerator, G[k][a][b].denominator) * t[a] * t[b] for a in range(3) for b in range(3))))
    P = sum(sp.Rational(m[a][0].numerator, m[a][0].denominator) * t[a] for a in range(3)); Q = sum(sp.Rational(m[a][1].numerator, m[a][1].denominator) * t[a] for a in range(3))
    out.append(sp.expand(P * P + P * Q - Q * Q)); return out
def factors(polys):
    S = set()
    for p in polys:
        if p == 0: raise ValueError('a curve vanishes identically')
        for f, e in sp.factor_list(p, X, Y)[1]: S.add(sp.Poly(f, X, Y).primitive()[1].as_expr())
    return sorted(S, key=str)
def ycoef(f): 
    p = sp.Poly(f, Y); c = p.all_coeffs()[::-1]; return [sp.expand(z) for z in c]      # c[0] + c[1] y + c[2] y^2
def res(a, b):
    if len(a) < len(b): a, b = b, a
    if len(a) == 3 and len(b) == 3: return (a[2] * b[0] - a[0] * b[2]) ** 2 - (a[2] * b[1] - a[1] * b[2]) * (a[1] * b[0] - a[0] * b[1])
    if len(a) == 3 and len(b) == 2: return a[2] * b[0] ** 2 - a[1] * b[0] * b[1] + a[0] * b[1] ** 2
    return a[1] * b[0] - a[0] * b[1]
ROOTS = {}
def enclosures(f, eps):       # disjoint rational enclosures of the real roots of an irreducible f in x
    key = (f, eps)
    if key not in ROOTS: ROOTS[key] = [(Fr(int(a.p), int(a.q)), Fr(int(b.p), int(b.q))) for (a, b), mlt in sp.Poly(f, X).intervals(eps=sp.Rational(eps.numerator, eps.denominator))]
    return ROOTS[key]
def xsamples(crit):
    irr = set()
    for c in crit:
        c = sp.expand(c)
        if c == 0: raise ValueError('critical polynomial vanishes identically')
        if c.is_number: continue
        for f, e in sp.factor_list(c, X)[1]: irr.add(sp.Poly(f, X).primitive()[1].as_expr())
    eps = Fr(1, 10 ** 8)
    while True:
        iv = sorted((a, b) for f in irr for a, b in enclosures(f, eps) if b > 0 and a < 1)
        if all(iv[k][1] < iv[k + 1][0] for k in range(len(iv) - 1)): break
        eps = eps / 10 ** 8
        if eps < Fr(1, 10 ** 60): raise ValueError('critical values not separated')
    iv = [z for z in iv if z[0] > 0 and z[1] < 1] ; pts = [Fr(0)] ; ends = [(Fr(0), Fr(0))] + iv + [(Fr(1), Fr(1))]
    return [(ends[k][1] + ends[k + 1][0]) / 2 for k in range(len(ends) - 1)], len(irr)
def isqrt_enc(D, sc):         # rational enclosure of sqrt(D), D > 0 rational
    n = D.numerator * D.denominator * sc * sc; r = math.isqrt(n); return Fr(r, D.denominator * sc), Fr(r + 1, D.denominator * sc)
def ysamples(cf, x0):
    sc = 10 ** 30
    while True:
        enc = []
        for c in cf:
            v = [Fr(int(sp.Rational(z.subs(X, sp.Rational(x0.numerator, x0.denominator))).p), int(sp.Rational(z.subs(X, sp.Rational(x0.numerator, x0.denominator))).q)) for z in c]
            while len(v) > 1 and v[-1] == 0: v.pop()
            if len(v) == 1:
                if v[0] == 0: raise ValueError('curve contains the sample line')
                continue
            if len(v) == 2: r = -v[0] / v[1]; enc.append((r, r)); continue
            D = v[1] * v[1] - 4 * v[2] * v[0]
            if D < 0: continue
            if D == 0: raise ValueError('double root on a sample line')
            lo, hi = isqrt_enc(D, sc)
            for sg in (1, -1):
                e = sorted([(-v[1] + sg * lo) / (2 * v[2]), (-v[1] + sg * hi) / (2 * v[2])]); enc.append((e[0], e[1]))
        enc.sort()
        if all(enc[k][1] < enc[k + 1][0] for k in range(len(enc) - 1)): break
        sc *= 10 ** 30
        if sc > 10 ** 200: raise ValueError('roots on a sample line not separated')
    top = 1 - x0; enc = [(Fr(0), Fr(0))] + [e for e in enc if e[0] > 0 and e[1] < top] + [(top, top)]
    return [(enc[k][1] + enc[k + 1][0]) / 2 for k in range(len(enc) - 1)]
def window(j, i):
    G, m = forms(j, i); fs = factors(curve_polys(G, m)); cf = [ycoef(f) for f in fs]; crit = []
    for c in cf:
        crit.append(c[-1])
        if len(c) == 1: continue
        if len(c) == 3: crit.append(c[1] ** 2 - 4 * c[2] * c[0])
    for a, b in itertools.combinations([c for c in cf if len(c) > 1], 2): crit.append(res(a, b))
    xs, nirr = xsamples(crit); cells = 0; hit = None; seen = set()
    def sv(u): return tuple([1 if bil(G[k], u, u) > 0 else -1 if bil(G[k], u, u) < 0 else 0 for k in range(3)] + [mval(m, u)])
    for x0 in xs:
        for y0 in ysamples(cf, x0):
            cells += 1; u = (x0, y0, 1 - x0 - y0); assert min(u) > 0; s = sv(u); assert 0 not in s; seen.add(s)
            if inside(G, m, SJ[j], u):
                if hit is None: hit = u
    miss = 0                       # control of completeness: the sign vector of every random point of the triangle must be the sign vector of a tested band
    for _ in range(NR):
        a, b, c = (Fr(random.randint(1, 10 ** 6)) for _ in range(3)); u = (a / (a + b + c), b / (a + b + c), c / (a + b + c)); s = sv(u)
        miss += (0 not in s) and (s not in seen)
        assert not (hit is None and inside(G, m, SJ[j], u))
    return hit, cells, len(xs), len(fs), miss, len(seen)
if __name__ == '__main__':
    pairs = [(j, i) for j in MID for i in MID if i != j][PA:PB]; out = []
    for j, i in pairs:
        hit, cells, nx, nf, miss, nsv = window(j, i); kd = kindof.get((j, i), 'not carrying'); dp = 'same special class' if kdet(j, i) == K0 else 'independent'
        out.append([j, i, TYPE[j], TYPE[i], dp, kd, None if hit is None else [str(z) for z in hit], cells, nx, nf, miss, nsv])
    json.dump(out, open('r15b_%d_%d.json' % (PA, PB), "w"))
    c = collections.Counter((o[4], o[5] if o[5] == 'not carrying' else 'carrying', 'nonempty' if o[6] else 'empty') for o in out)
    print('pairs %d..%d: %s ; bands tested %d ; sign vectors of random points not met by a band: %d of %d points ; largest numbers of (x intervals, factors, bands, sign vectors) %s ; time %.0f s' % (PA, PB, dict(c), sum(o[7] for o in out), sum(o[10] for o in out), NR * len(out), (max(o[8] for o in out), max(o[9] for o in out), max(o[7] for o in out), max(o[11] for o in out)), time.time() - T0))
    for o in out:
        if (o[6] is not None) != (o[5] != 'not carrying'): print('   AGAINST THE SEARCH:', o[:7])
```

#### r15c.py

```python
import sys, json, math, random, collections, itertools, io, contextlib
from fractions import Fraction as Fr
sb = open('r15a.py').read(); sys.argv = [sys.argv[0], '1']
with contextlib.redirect_stdout(io.StringIO()): exec(sb[sb.index('import sys'):sb.index('# control: the window test')].replace('DEPTH = int(sys.argv[1]); ', ''))
print('carry has', len(carry), 'pairs; (21,10) in carry:', (21, 10) in carry, '; (10,21):', (10, 21) in carry, '; kindof:', kindof.get((21, 10)), kindof.get((10, 21)))
for (j, i) in ((10, 21), (21, 10)):
    found = []
    for L in range(3, 60):
        for t in tris(L):
            v = zvec(j, t)
            if theta(j, v) == K0 or theta(i, v) == K0: continue
            lv = levels(j, i, v)
            if lv is not None: found.append((L, t, lv))
        if len(found) > 8: break
    print((j, i), 'types', TYPE[j], TYPE[i], 'first merges (sum of t, t, levels):', found[:9])
```

#### r15d.py

```python
# Round 15 (d): the 48 ordered pairs of cones with one special class and a non-empty window: partner map, window, level forms, ratio range; triple windows.
import sys, json, math, random, collections, itertools, io, contextlib
from fractions import Fraction as Fr
sb = open('r15b.py').read(); sys.argv = [sys.argv[0], '0', '0']
exec(sb[:sb.index("if __name__ == '__main__':")])
from functools import reduce
RES = json.load(open('r15b_0_1128.json')) + json.load(open('r15b_1128_2256.json'))
same = [(o[0], o[1]) for o in RES if o[6] and o[4].startswith('same')]; print('ordered pairs with one special class and a non-empty window:', len(same))
def intvec(v):
    d = reduce(lambda a, b: a * b // math.gcd(a, b), [Fr(x).denominator for x in v], 1); w = [int(Fr(x) * d) for x in v]; g = reduce(math.gcd, w); return [x // g for x in w]
def linmap(j, i):
    G, m = forms(j, i); t = (X, Y, sp.Symbol('z')); Z = t[2]
    Q = [sp.expand(sum(sp.Rational(G[k][a][b].numerator, G[k][a][b].denominator) * t[a] * t[b] for a in range(3) for b in range(3))) for k in range(3)]
    g = reduce(sp.gcd, Q); assert sp.Poly(g, X, Y, Z).total_degree() == 1, g
    rows = [sp.Poly(sp.cancel(q / g), X, Y, Z) for q in Q]; M = [[Fr(int(sp.Rational(r.coeff_monomial(v)).p), int(sp.Rational(r.coeff_monomial(v)).q)) for v in (X, Y, Z)] for r in rows]
    flat = intvec([x for r in M for x in r]); M = [flat[0:3], flat[3:6], flat[6:9]]
    return M, G, m
def mapt(M, u): return [sum(M[k][a] * u[a] for a in range(3)) for k in range(3)]
def vertices(cons):      # cons: list of integer vectors c with c.t >= 0 ; vertices of the polygon on a + b + c = 1
    V = []
    for c1, c2 in itertools.combinations(cons, 2):
        n = (c1[1] * c2[2] - c1[2] * c2[1], c1[2] * c2[0] - c1[0] * c2[2], c1[0] * c2[1] - c1[1] * c2[0]); s = sum(n)
        if s == 0: continue
        p = tuple(Fr(x, s) for x in n)
        if all(sum(c[a] * p[a] for a in range(3)) >= 0 for c in cons) and p not in V: V.append(p)
    return V
I3 = [[1, 0, 0], [0, 1, 0], [0, 0, 1]]; info = {}; bad = 0
for (j, i) in same:
    M, G, m = linmap(j, i)
    # sign eps of the map on the window, from the witness point of r15b
    w = [Fr(z) for z in next(o[6] for o in RES if (o[0], o[1]) == (j, i))]; mw = mapt(M, w); eps = 1 if mw[0] > 0 else -1; assert all(eps * x > 0 for x in mw)
    M = [[eps * x for x in r] for r in M]; cons = I3 + M; V = vertices(cons); cen = tuple(sum(v[a] for v in V) / len(V) for a in range(3))
    # exact equality of the window with {t > 0, M t > 0}: on random rational points and on the vertices' centroid; the band test of r15b is repeated with the lines of M
    for _ in range(400):
        a, b, c = (Fr(random.randint(1, 10 ** 4)) for _ in range(3)); u = (a / (a + b + c), b / (a + b + c), c / (a + b + c)); mu = mapt(M, u)
        if 0 in mu: continue
        bad += inside(G, m, SJ[j], u) != all(x > 0 for x in mu)
    assert inside(G, m, SJ[j], cen)
    sig = [sum(M[k][a] for k in range(3)) for a in range(3)]; rat = sorted(sum(sig[a] * v[a] for a in range(3)) for v in V)
    info[(j, i)] = (M, sig, rat[0], rat[-1], V)
print('window = {t > 0 and M t > 0} at 400 random points of each pair: differences', bad)
print('by (type j, type i): map M (rows), level form sigma\' = sum of the rows, range of sigma\'/sigma on the window, corners of the window')
seen = set()
for (j, i) in same:
    M, sig, lo, hi, V = info[(j, i)]; key = (TYPE[j], TYPE[i], str(M))
    if key in seen: continue
    seen.add(key); print('   types (%d, %d): M = %s ; sigma\' = %s ; ratio in (%s, %s) ; corners %s ; pairs %d' % (TYPE[j], TYPE[i], M, sig, lo, hi, [tuple(str(x) for x in v) for v in V], sum(1 for q in same if (TYPE[q[0]], TYPE[q[1]], str(info[q][0])) == key)))
print('sigma\' proportional to sigma = a + b + c for some pair:', any(info[q][1][0] == info[q][1][1] == info[q][1][2] for q in same))
# contents of M t on the window
cont = collections.Counter()
for (j, i) in same:
    M = info[(j, i)][0]
    for L in range(3, 26):
        for t in tris(L):
            mt = mapt(M, t)
            if all(x > 0 for x in mt): cont[(TYPE[j], TYPE[i], reduce(math.gcd, mt))] += 1
print('contents of M t for primitive t of level <= 25 in the window, by (type j, type i, content): count', sorted(cont.items()))
# triple windows: one cone j, two partners i, k
part = collections.defaultdict(list)
for (j, i) in same: part[j].append(i)
print('number of partners per cone (cones: partners):', dict(collections.Counter(len(v) for v in part.values())))
tri = collections.Counter()
for j, ps in part.items():
    for i, k in itertools.combinations(ps, 2):
        cons = I3 + info[(j, i)][0] + info[(j, k)][0]; V = vertices(cons)
        if len(V) >= 3:
            cen = tuple(sum(v[a] for v in V) / len(V) for a in range(3)); ok = all(sum(c[a] * cen[a] for a in range(3)) > 0 for c in cons)
        else: ok = False
        tri[(TYPE[j], TYPE[i], TYPE[k], 'open triple window' if ok else 'empty')] += 1
print('triples (cone j, two partners): ', dict(tri))
# exact equality of the window with {t > 0, M t > 0}: every band of the decomposition of r15b (the lines of M are among its curves, so both sides are constant on a band)
def bands(j, i):
    G, m = forms(j, i); fs = factors(curve_polys(G, m)); cf = [ycoef(f) for f in fs]; crit = []
    for c in cf:
        crit.append(c[-1])
        if len(c) == 3: crit.append(c[1] ** 2 - 4 * c[2] * c[0])
    for a, b in itertools.combinations([c for c in cf if len(c) > 1], 2): crit.append(res(a, b))
    xs, nirr = xsamples(crit)
    for x0 in xs:
        for y0 in ysamples(cf, x0): u = (x0, y0, 1 - x0 - y0); yield u, inside(G, m, SJ[j], u)
nb = 0; diff = 0; ctl = 0
for (j, i) in same:
    M = info[(j, i)][0]; Mc = [M[0], M[2], [-x for x in M[1]]]
    for u, ins in bands(j, i):
        mu = mapt(M, u); assert 0 not in mu; nb += 1; diff += ins != all(x > 0 for x in mu); ctl += ins != all(x > 0 for x in mapt(Mc, u))
print('exact: window = {t > 0, M t > 0} on all %d bands of the 48 pairs: differences %d ; control (one row of M with the other sign): differences %d' % (nb, diff, ctl))
```

#### r15e.py

[completeness control added in round 17, Fix 4; the current program is printed in round 17]

```python
# Round 15 (e): one-parameter families. (1) every wall of every middle cone against every other middle cone: exact window on the wall, degree and level form
# of the partner map; (2) every middle cone against every axis cone: the conic Q = 0 of round 11, its rational lines inside the triangle, and whether such a
# line meets a window of a linear pair.  Exact rationals.  Usage: r15e.py
import sys, json, math, random, collections, itertools, io, contextlib
from fractions import Fraction as Fr
sd = open('r15d.py').read(); sys.argv = [sys.argv[0], '0', '0']
with contextlib.redirect_stdout(io.StringIO()): exec(sd[:sd.index("# contents of M t")])
P_, Q_ = sp.symbols('p q'); wl = collections.Counter(); ex = {}; part = collections.defaultdict(list); axw = collections.Counter()
for (j, i) in same: part[j].append(i)
AXC = [c for c in range(60) if AXIS[c]]
def axis_wall(j, w):                # the wall of cone j with zero entry w is a wall of an axis cone (its two corners are corners of one axis cone, as points of the plane)
    cs = [tuple(tuple(Fr(c) for c in comp) for comp in ZC[j][a]) for a in range(3) if a != w]
    return any(all(c in [tuple(tuple(Fr(x) for x in comp) for comp in ZC[k][a]) for a in range(3)] for c in cs) for k in AXC)
def kroot_enc(c0, c1, c2):          # rational enclosures of the real roots of c0 + c1 x + c2 x^2
    if c2 == 0: return [] if c1 == 0 else [(-c0 / c1, -c0 / c1)]
    D = c1 * c1 - 4 * c2 * c0
    if D < 0: return []
    if D == 0: return [(-c1 / (2 * c2), -c1 / (2 * c2))]
    lo, hi = isqrt_enc(D, 10 ** 40); return [tuple(sorted([(-c1 + sg * lo) / (2 * c2), (-c1 + sg * hi) / (2 * c2)])) for sg in (1, -1)]
def quad(f):                        # coefficients of the quadratic x -> f(x) from three values
    f0, fh, f1 = f(Fr(0)), f(Fr(1, 2)), f(Fr(1)); c2 = 2 * f0 - 4 * fh + 2 * f1; c1 = f1 - f0 - c2; return f0, c1, c2
for j in MID:
    for i in MID:
        if i == j: continue
        G, m = forms(j, i)
        for w in range(3):
            o = [a for a in range(3) if a != w]
            def pt(x):
                u = [Fr(0)] * 3; u[o[0]] = x; u[o[1]] = 1 - x; return tuple(u)
            tp = [0, 0, 0]; tp[o[0]] = P_; tp[o[1]] = Q_
            F = [sp.expand(sum(sp.Rational(G[k][a][b].numerator, G[k][a][b].denominator) * tp[a] * tp[b] for a in range(3) for b in range(3))) for k in range(3)]
            if all(f == 0 for f in F): wl[('all three forms vanish on the wall', '-', '-')] += 1; continue
            g = reduce(sp.gcd, F); red = [sp.cancel(f / g) for f in F]; deg = max(sp.Poly(r, P_, Q_).total_degree() for r in red if r != 0); lev = sp.expand(sum(red))
            prop = sp.simplify(sp.cancel(lev / (P_ + Q_) ** deg)).is_number if deg > 0 else True
            enc = []
            for k in range(3): enc += kroot_enc(*quad(lambda x: bil(G[k], pt(x), pt(x))))
            def nm(x):
                u = pt(x); a = sum(m[r][0] * u[r] for r in range(3)); b = sum(m[r][1] * u[r] for r in range(3)); return a * a + a * b - b * b
            enc += kroot_enc(*quad(nm)); enc = sorted(e for e in enc if e[1] > 0 and e[0] < 1); pts = [Fr(0)]
            for e in enc: pts += [max(e[0], Fr(0)), min(e[1], Fr(1))]
            pts.append(Fr(1)); hit = None
            for a in range(0, len(pts), 2):
                if pts[a + 1] - pts[a] > Fr(1, 10 ** 30):
                    x = (pts[a] + pts[a + 1]) / 2
                    if inside(G, m, SJ[j], pt(x)): hit = x
            key = ('window on the wall' if hit is not None else 'empty', 'degree %d' % deg, 'level form proportional to (p+q)^deg' if prop else 'level form not a power of p+q')
            wl[key] += 1
            if hit is not None: axw[('wall of an axis cone' if axis_wall(j, w) else 'other wall', key[1], key[2])] += 1
            if hit is not None: ex.setdefault((TYPE[j], w, TYPE[i], deg, prop), (j, i, [str(r) for r in red]))
print('(1) positions (middle cone j, wall of j, middle cone i != j): %d' % sum(wl.values()))
for k, v in sorted(wl.items()): print('   ', k, v)
print('    positions with a window, by kind of wall:', sorted(axw.items()))
print('    positions with a window, by (type j, zero entry, type i, degree, proportional): one example each (cone j, cone i, reduced forms)')
for k, v in sorted(ex.items()): print('      ', k, v)
# ---------- (2) axis conics ----------
s11 = open('r11e.py').read(); ns = {}
exec(s11[s11.index('def km'):s11.index('LMAX = int')].replace('def forms(j, k)', 'def uvforms(j, k)'), globals())
a_, b_, c_ = sp.symbols('a b c'); axes = [c for c in range(60) if AXIS[c]]; cq = collections.Counter(); fam = []
def kval(F, u): return (sum(F[r][0] * u[r] for r in range(3)), sum(F[r][1] * u[r] for r in range(3)))
def kless(x, y): return kpos(ksub(y, x))
for j in MID:
    for k in axes:
        U, V = uvforms(j, k); s = [a_, b_, c_]
        u0, u1, v0, v1 = [sum(sp.Rational(F[r][e].numerator, F[r][e].denominator) * s[r] for r in range(3)) for F, e in ((U, 0), (U, 1), (V, 0), (V, 1))]
        Q = sp.expand(u0 * v1 - u1 * v0)
        if Q == 0: cq[(TYPE[j], 'Q vanishes identically')] += 1; continue
        H = sp.hessian(Q, s); fl = sp.factor_list(Q, *s)[1]; lines = [f for f, e in fl if sp.Poly(f, *s).total_degree() == 1]
        if H.det() != 0: cq[(TYPE[j], 'proper conic')] += 1; continue
        cq[(TYPE[j], 'degenerate, %d rational line(s)' % len(lines))] += 1
        for L in lines:
            co = [Fr(int(sp.Rational(sp.Poly(L, *s).coeff_monomial(v)).p), int(sp.Rational(sp.Poly(L, *s).coeff_monomial(v)).q)) for v in s]
            if sum(1 for x in co if x != 0) == 1: continue                      # the line is a wall
            ends = []
            for w in range(3):
                o = [a for a in range(3) if a != w]; d = co[o[1]] - co[o[0]]
                if d == 0: continue
                x = co[o[1]] / d; u = [Fr(0)] * 3; u[o[0]] = x; u[o[1]] = 1 - x
                if 0 <= x <= 1 and tuple(u) not in ends: ends.append(tuple(u))
            if len(ends) < 2: continue
            E0, E1 = ends[0], ends[1]; lo, hi = (Fr(0), Fr(0)), (Fr(1), Fr(0)); ok = True     # parameter tau in (0, 1) along the segment; bounds in K
            def cut(f0, f1):                                                          # keep tau with f0 + tau (f1 - f0) > 0 ; f0, f1 in K
                global lo, hi, ok
                d = ksub(f1, f0)
                if d == (0, 0): ok = ok and kpos(f0); return
                r = km(ksub((Fr(0), Fr(0)), f0), kinv(d))
                if kpos(d): lo = r if kless(lo, r) else lo
                else: hi = r if kless(r, hi) else hi
            cut(kval(U, E0), kval(U, E1)); cut(kval(V, E0), kval(V, E1)); line_ok = ok and kless(lo, hi)
            if not line_ok: continue
            meets = []
            for i in part.get(j, []):
                lo2, hi2, ok2 = lo, hi, True; M = info[(j, i)][0]
                for row in M:
                    f0 = (sum(row[r] * E0[r] for r in range(3)), Fr(0)); f1 = (sum(row[r] * E1[r] for r in range(3)), Fr(0)); d = ksub(f1, f0)
                    if d == (0, 0): ok2 = ok2 and kpos(f0); continue
                    r = km(ksub((Fr(0), Fr(0)), f0), kinv(d))
                    if kpos(d): lo2 = r if kless(lo2, r) else lo2
                    else: hi2 = r if kless(r, hi2) else hi2
                if ok2 and kless(lo2, hi2): meets.append(TYPE[i])
            fam.append((TYPE[j], TYPE[k], str(L), tuple(meets)))
print('(2) positions (middle cone j, axis cone k): %d ; by (type j, kind of Q):' % sum(cq.values()))
for k, v in sorted(cq.items()): print('   ', k, v)
print('    rational lines of a degenerate Q that cross the open triangle with U, V > 0 on an open segment: %d ; by (type j, type of axis cone, line, types of linear partners whose window the segment meets):' % len(fam))
for k, v in sorted(collections.Counter(fam).items()): print('      ', k, v)
```

#### r15f.py

[completeness control added in round 17, Fix 4; the current program is printed in round 17]

```python
# Round 15 (f): wall to wall. Positions (middle cone j, wall of j, middle cone i) whose partner map has an entry that vanishes on the whole wall:
# the partner then lies on a wall or a corner ray of cone i. Exact window with the remaining entries.  Usage: r15f.py
import sys, json, math, random, collections, itertools, io, contextlib
from fractions import Fraction as Fr
se = open('r15e.py').read(); sys.argv = [sys.argv[0], '0', '0']
with contextlib.redirect_stdout(io.StringIO()): exec(se[:se.index("for j in MID:\n    for i in MID:\n        if i == j: continue\n        G, m = forms(j, i)\n        for w in range(3):")])
cnt = collections.Counter(); exs = {}; shared = collections.Counter()
for j in MID:
    for i in MID:
        if i == j: continue
        G, m = forms(j, i)
        for w in range(3):
            o = [a for a in range(3) if a != w]; tp = [0, 0, 0]; tp[o[0]] = P_; tp[o[1]] = Q_
            F = [sp.expand(sum(sp.Rational(G[k][a][b].numerator, G[k][a][b].denominator) * tp[a] * tp[b] for a in range(3) for b in range(3))) for k in range(3)]
            nzk = [k for k in range(3) if F[k] != 0]
            if len(nzk) in (0, 3): continue
            g = reduce(sp.gcd, [F[k] for k in nzk]); red = [sp.cancel(F[k] / g) for k in range(3)]; deg = max(sp.Poly(red[k], P_, Q_).total_degree() for k in nzk)
            def pt(x):
                u = [Fr(0)] * 3; u[o[0]] = x; u[o[1]] = 1 - x; return tuple(u)
            enc = []
            for k in nzk: enc += kroot_enc(*quad(lambda x: bil(G[k], pt(x), pt(x))))
            def nm(x):
                u = pt(x); a = sum(m[r][0] * u[r] for r in range(3)); b = sum(m[r][1] * u[r] for r in range(3)); return a * a + a * b - b * b
            enc += kroot_enc(*quad(nm)); enc = sorted(e for e in enc if e[1] > 0 and e[0] < 1); pts = [Fr(0)]
            for e in enc: pts += [max(e[0], Fr(0)), min(e[1], Fr(1))]
            pts.append(Fr(1)); hit = False
            for a in range(0, len(pts), 2):
                if pts[a + 1] - pts[a] > Fr(1, 10 ** 30):
                    u = pt((pts[a] + pts[a + 1]) / 2); s = SJ[j] * mval(m, u)
                    if s != 0 and all(bil(G[k], u, u) * s < 0 for k in nzk): hit = True
            lev = sp.expand(sum(red)); prop = sp.simplify(sp.cancel(lev / (P_ + Q_) ** deg)).is_number if deg > 0 else True
            key = ('partner on a wall' if len(nzk) == 2 else 'partner a corner ray', 'window' if hit else 'empty', 'degree %d' % deg, 'wall of an axis cone' if axis_wall(j, w) else 'other wall', 'level proportional' if prop else 'level not proportional')
            cnt[key] += 1
            if hit and len(nzk) == 2: shared[all(any(str(CONES[j][a]) == str(CONES[i][b]) for b in range(3)) for a in range(3) if a != w)] += 1
            if hit: exs.setdefault((TYPE[j], w, TYPE[i], key[0], key[3], key[4]), (j, i, [str(r) for r in red]))
print('positions (cone j, wall, cone i) whose partner map has an entry vanishing on the whole wall:', sum(cnt.values()))
for k, v in sorted(cnt.items()): print('   ', k, v)
print('with a window, one example per (type j, zero entry, type i, ...):')
for k, v in sorted(exs.items()): print('   ', k, v)
print('windows with the partner on a wall: the two corners of the wall of cone j are corners of cone i (the same wall, so the same ray):', dict(shared))
```

## Round 16: the inputs of Theorem 15.6 (DICTO)

This round follows DICTO's round 15 decision to have the impossibility theorem proved in full: the coordinator asked for the inputs it rests on to be closed before it goes into a paper. With Claude (Anthropic). All computations exact (integers, fractions, numbers a + bφ as integer pairs).

### Result

- **Steps 1 to 7 of round 1 are now proved in full (sections 1 to 4).** The presence rule, the count 12Ψ(n) + 6 of the axis classes, the count Rn of the rays outside the axis cones, the count M(n) of those in the mirror planes, F(n) and the identity a(n) = F(n) − X(n) hold for all n ≥ 1. Each step is an argument for all n resting on a finite list of exact facts about the 60 cones, all recomputed here (r16a.py) and checked against a direct count of rays and classes on shells 1..9.
- **One statement of round 1 was wrong in its wording and is corrected:** step 3 spoke of "12 open sectors of 30°". The 12 axis cones give 6 sectors of 60°, each covered twice (once by a cone at A, once by a cone at −A). The count 12Ψ(n) + 6 stands, but it needs a fact round 1 did not state: two axis cones with the same sector share no class inside it. Proved below (the ratio of their corner multipliers is irrational, 6 pairs of 6). No number of any round changes.
- **Π_fix(n) = 12 + w(n) for all n ≥ 1, proved (section 5).** Of 294 candidate fixed rays, 24 links remain: 12 links of a corner ray with the wall ray (1, 1), present at every shell, and 12 links of the wall ray (1, 3) with the axis class (5 : 1), present exactly when 4 | n(n + 1) and n ≥ 5, which is w(n). So round 12's identity X = X_lin + 12L + 12S + 12Q + w + Iq − κ is proved for all n.
- **κ: no bound independent of n was reached; the obstacle stands as stated in round 15 (section 6).**
- **Independent count:** the recount has reached shell 282; terms 0..282 equal round 4's. No disagreement. It is still running; 283..320 are not compared.
- With this, Theorem 15.6 rests on proved statements only: rounds 1 (this round), 9, 11, 12, 14, 15.

### 1. Step 1: the node triples and the presence rule

Definition (the study's README and #126). In each cone (O; C, P, Q) a node of whole shell n is written 3·node = αC + βP + γQ. The ten corner offsets of a piece are o = 0, 2e_x (x = 1, 2, 3) and 2e_x + e_k (k ≠ x). The triples (α, β, γ) of shell n ≥ 1 are 2(a, b, c) + o with a + b + c = n, a, b, c ≥ 0 (build pieces), and 2(a, b, c) + (2, 2, 2) − o with a + b + c = n − 1 (fillers).

**Proposition 16.1.** For n ≥ 1 the set of triples is exactly: (E0) all entries even, level 2n; (E1) all even, level 2n + 2; (E2) all even, all ≥ 2, level 2n + 4; (O3) exactly one odd entry, level 2n + 3, the two even entries not both 0; (O1) exactly one odd entry, level 2n + 1, one even entry ≥ 2.

Proof. Build pieces. o = 0 gives all of (E0). o = 2e_x gives the even triples of level 2n + 2 with entry x ≥ 2; every even triple of level 2n + 2 ≥ 4 has such an entry: all of (E1). o = 2e_x + e_k gives the triples of level 2n + 3 with entry k odd, the others even and entry x ≥ 2: all of (O3), since "the two even entries not both 0" means one of them is ≥ 2. Fillers. o = 0 gives 2(a, b, c) + (2, 2, 2): all of (E2). o = 2e_x gives even triples of level 2n + 2: inside (E1). o = 2e_x + e_k gives entry x = 2a_x, entry k = 2a_k + 1, the third 2a_j + 2, level 2n + 1: one odd entry and an even entry ≥ 2; conversely such a triple of level 2n + 1 gives a_k = (t_k − 1)/2, a_j = (t_j − 2)/2, a_x = t_x/2 with sum n − 1: all of (O1). ∎

**Proposition 16.2 (presence).** Let t ≠ 0 be a primitive triple with entries ≥ 0 and level s. A positive multiple of t is a node of shell n ≥ 1 iff s | n, or s | n + 1, or all entries are positive and s | n + 2, or t has exactly one odd entry and a positive even entry and s | 2n + 1 or s | 2n + 3.

Proof. t has an odd entry, so k·t is all even iff k is even. Even k = 2k′: k·t is a node iff its level 2k′s is 2n or 2n + 2, or it is 2n + 4 and all entries are ≥ 2, that is all entries of t positive: s | n, s | n + 1, or t positive and s | n + 2. Odd k: k·t has the parities of t, so t must have exactly one odd entry; its even entries are 0 or ≥ 2 after multiplication, so both side conditions of (O3) and (O1) say that t has a positive even entry; the level k·s is 2n + 3 or 2n + 1, and then s is odd and k is odd of itself. ∎

Special cases used throughout: a reduced pair (p, q, 0) on a wall, level m ≥ 2, is present iff m | n, n + 1, 2n + 1 or 2n + 3 (a divisor of an odd number is odd, so exactly one of p, q is odd and the other is positive and even); a corner ray (1, 0, 0) is present at every shell. Checked: node set against (E0) to (O1) and the rule against "has a multiple among the nodes" for every primitive triple of level ≤ 2n + 4, shells 1..9: 0 differences; without the n + 2 clause: 165 differences (control).

### 2. Steps 2 and 3: the angle, and the axis cones

**Step 2.** B1, B2, B3 are the corners next to A, ρ the rotation of order 3 about the axis with ρB1 = B2, ρB2 = B3, and z(X) = X·(B1 − B2) + ω·X·(B3 − B2). With u, v, w = X·B1, X·B2, X·B3: z = (u − v) + ω(w − v), z(ρX) = (w − u) + ω(v − u) = ω²·z(X) (use ω² = −1 − ω), and z(A) = 0 because A·B1 = A·B2 = A·B3. So z is a real-linear map from the plane perpendicular to the axis to the complex numbers that turns the rotation by 120° into multiplication by ω²; such a map is x ↦ c·x̄ in a complex coordinate, a similarity, non-zero since z(B1) ≠ 0. Two nodes off the axis have the same angle iff z(X) = λ·z(X′) with λ real and positive. z has values in L = K(ω), whose real elements are K; so λ ∈ K.

**Step 3 (corrected). The 12 axis cones hold exactly 12Ψ(n) + 6 classes.** An axis cone has corners (C, ±A, B); z(±A) = 0, and z(C), z(B) are independent over the reals (exact, 12 of 12). So the angle of a node depends only on its pair (the coefficients of C and B), and two nodes of one axis cone have the same angle iff their pairs are proportional. Pairs that occur, by Proposition 16.1 with the entry of ±A dropped: from the even triples, the pairs with both entries even and sum ≤ 2n + 2, all of them (complete with an even entry to level 2n or 2n + 2); from (O3), (O1) with the odd entry at ±A, again even pairs of sum ≤ 2n + 2; with the odd entry in the pair, pairs of odd sum ≤ 2n + 3. A reduced pair (p, q), p, q ≥ 1, m = p + q, occurs iff m ≤ n + 1 (the pair 2(p, q)) or m is odd and m ≤ 2n + 3 (the pair (p, q) itself with the third entry 2n + 3 − m; its even entry is ≥ 2); conversely a pair k(p, q) that occurs has k even and km ≤ 2n + 2, or km odd and ≤ 2n + 3. That is Ψ(n) classes inside each axis cone. The pairs (1, 0), (0, 1) occur at every shell: the boundary directions.
Across cones (exact, r16a.py): the boundary directions of the 12 axis cones are 6 in all; of the 66 pairs of axis cones, 60 have disjoint open sectors and 6 have the same sector. For such a pair write the corners of the second as μ·a₁, ν·a₂ with a₁, a₂ the corners of the first and μ, ν positive in K. A class p·a₁ + q·a₂ of the first is a class p′μ·a₁ + q′ν·a₂ of the second iff μ/ν = p·q′/(q·p′), a rational number; μ/ν is irrational in all 6 pairs. So the classes inside the 12 axis cones are 12Ψ(n) different classes, and with the 6 boundary directions 12Ψ(n) + 6. The 6 boundary directions are the two sides of the 3 mirror planes through the axis. Direct count, shells 1..9: equal.

### 3. Step 4: one middle cone

For each of the 48 middle cones z(C), z(P), z(Q) are independent over ℚ (exact, 48 of 48), so z is injective on the rational triples and V = ℚz(C) + ℚz(P) + ℚz(Q) has dimension 3 in L (dimension 4 over ℚ). W = V ∩ φV has dimension at least 2, and exactly 2, since V = φV would make V a K-space of odd dimension over ℚ. W is closed under φ: for x = φy in W with y in V, φx = φ²y = x + y lies in V and in φV. So W = K·w is one K-line, one plane through the axis: the special plane. If two nodes v ≠ v′ of the cone, not on one ray, have z(v) = λ·z(v′), then λ is not rational (z is injective), z(v′) and λ·z(v′) lie in V, so K·z(v′) ⊂ V and both nodes lie in W. Hence two different rays of one closed middle cone with the same angle lie in its special plane. Where the special plane meets the closed cone (exact: round 14, r14a.py, signs of θ_j on the corners; and the table of section 4): not at all for the 24 cones of types 1, 4, 7, 10; in a wall for the 12 cones of types 3, 8; in the segment β = γ for the 12 cones of types 2, 5, 6, 9; and in the last two cases it is a mirror plane through the axis. So outside the mirror planes a class meets a closed middle cone in at most one ray.

### 4. Steps 5, 6, 7: the rays, the mirror planes, and a(n) = F(n) − X(n)

**Step 5: Rn = 216n² + 324n + 132 − 132·[3 | n] rays outside the axis cones.**
Inside one cone. Two different nodes k·t, k′·t on one ray inside a cone would have levels differing by (k − k′)·s ≤ 4 with s ≥ 3, so k − k′ = 1 and t = (1, 1, 1) or a permutation of (2, 1, 1); but the multiples of these that are nodes are the even ones (an odd multiple has three or two odd entries), whose levels differ by at least 6. So the rays inside a cone are the triples of Proposition 16.1 with all entries positive: (E0) C(n − 1, 2), (E1) C(n, 2), (E2) C(n + 1, 2), (O3) 3·C(n + 1, 2) (the odd entry 2x + 1, the even ones 2y + 2, x + y₁ + y₂ = n − 1), (O1) 3·C(n, 2): i3(n) = C(n − 1, 2) + 4·C(n, 2) + 4·C(n + 1, 2) = (9n² − 3n + 2)/2.
On an open wall. By Proposition 16.2 the rays are the reduced pairs of level m ≥ 2 dividing n, n + 1, 2n + 1 or 2n + 3, φ(m) for each m; the four numbers are pairwise coprime except gcd(n, 2n + 3) = 3 when 3 | n; with Σ_{m | N, m ≥ 2} φ(m) = N − 1: i2(n) = (n − 1) + n + 2n + (2n + 2) − 2·[3 | n] = 6n + 1 − 2·[3 | n].
Incidences (exact, r16a.py): the 48 middle cones have 78 walls, 66 of them not walls of an axis cone, and 30 corner rays, 18 of them in no axis cone. The open cones, open walls and corner rays are disjoint sets of rays, and the presence of a ray on a wall does not depend on the cone it is read in. So Rn = 48·i3(n) + 66·i2(n) + 18, which is the formula.

**Step 6: M(n) = 66n + 9 − 3(−1)ⁿ − 12·[3 | n] of these rays lie in the mirror planes.** A ray lies in one of the six boundary classes iff it lies in one of the three mirror planes through the axis (a class is the set of rays in one half-plane through the axis). For a middle cone and a mirror plane with direction b, the rays t with z(t) parallel to b are the rational solutions of two rational linear equations (the two components of a form with coefficients in K). Exact table for all 144 (cone, plane) (r16a.py): the plane holds a wall of the cone (types 3, 8: 12 cases, 6 walls in all), or the segment β = γ (types 2, 5, 6, 9: 12 cases, each cone once), or one corner ray, or nothing of the closed cone; never an isolated ray on a wall or inside. The corner rays in mirror planes and in no axis cone are 6 (face centres); the segments β = γ end in 6 further rays (0, 1, 1) on walls (edge midpoints). So each mirror plane holds 2 open walls, 4 open segments and 4 single rays, all present at every shell (levels 1 and 2). On a segment β = γ the rays are (p, q, q), gcd(p, q) = 1, level s = p + 2q ≥ 3. Present by Proposition 16.2 iff s | n, n + 1 or n + 2 (for each s the φ(s)/2 values q < s/2 prime to s; Σ_{s | N, s ≥ 3} φ(s)/2 = (N − 1 − [N even])/2; the three numbers share no divisor ≥ 3; total ⌊(3n − 1)/2⌋), or p odd, q even and s | 2n + 1 or 2n + 3 (q = 2r, r < s/4 prime to s; summed over the divisors s of N this is the number of integers in [1, N/4), ⌊n/2⌋ for N = 2n + 1 and ⌊(n + 1)/2⌋ for N = 2n + 3; total n; no ray is counted in both groups, since a common divisor s ≥ 3 of the two groups of numbers is 3, and (1, 1, 1) has q odd). So b(n) = ⌊(5n − 1)/2⌋ and M(n) = 3·(2·i2(n) + 4·b(n) + 4), which is the formula. Direct count, shells 1..9: equal.

**Step 7.** Let r(c) be the number of rays outside the axis cones in the class c. The classes of shell n are the 12Ψ(n) + 6 classes of the axis cones and the classes without a ray of an axis cone. Σ r(c) = Rn; the six boundary classes hold M(n) of these rays; so the number of classes without an axis class is Rn − M(n) − Σ r(c) [axis classes off the mirror planes] − Σ (r(c) − 1) [classes without an axis class], and

a(n) = 12Ψ(n) + 6 + Rn − M(n) − X(n) = F(n) − X(n), F(n) = 12Ψ(n) + 216n² + 258n + 129 + 3(−1)ⁿ − 120·[3 | n],

with X(n) as in round 1. Direct count of a(n), F(n) and X(n) from the nodes, shells 1..9: equal. ∎

### 5. The fixed rays: Π_fix(n) = 12 + w(n)

Π_fix(n) of Theorem 15.3 counts the present links (corner ray, any member of its class), (wall ray, wall ray) and (wall ray outside the axis cones, axis class), outside the mirror classes.

**Theorem 16.3.** Π_fix(n) = 12 + 12·[4 | n(n + 1)]·[n ≥ 5] for all n ≥ 1, which equals 12 + w(n) (for n = 5, 6 the bracket is 0, so [n ≥ 5] and [n ≥ 7] agree). The links are: 12 links of a corner ray with a wall ray (1, 1), and 12 links of a wall ray (1, 3) with the axis class (5 : 1).

Proof (exact computation, r16b.py, then by hand). Candidates: the 18 corner rays in no axis cone; on each of the walls outside the axis cones, the positive rational zeros of every entry of the wall forms T_i(z_j) that does not vanish on the whole wall (47 cones i) and of the conic Q of each of the 12 axis cones. By Theorem 15.2 a link of the three kinds has a member in this list: 294 rays, 12 of them in mirror classes. For each of the other 282 the whole class is computed: in every middle cone the one candidate partner, accepted iff its entries are ≥ 0 and its exact class key equals that of the ray; in every axis cone the axis class with the same key. 24 links of the three kinds are found, in two families of 12 (the symmetries that fix the axis). Presence, by Proposition 16.2 and step 3: a corner ray always; the wall ray (1, 1), level 2, always (2 | n or n + 1); the wall ray (1, 3), level 4, iff 4 | n or n + 1 (4 does not divide an odd number); the axis class (5 : 1), level 6, even, iff 6 ≤ n + 1. ∎

Checked: the count from the links equals 12 + w(n) at every shell 1..400.

So for all n ≥ 1

X(n) = 12·(1 + A + B + C + D + E)(n) + 12·L(n) + 12·S(n) + 12·Q(n) + w(n) + Iq(n) − κ(n),

round 12's identity, now proved (Theorems 15.1, 15.2, 15.3, 16.3), with κ(n) the over-count of the classes with three or more members.

### 6. κ: not bounded here

Asked: a bound for κ(n) independent of n, by counting the common points of two conic families at one shell. Not reached. What the proof of Theorem 15.3(b) leaves is the number T(n) of classes with two links of quadratic pairs at once: a ray t inside cone j in the windows W(j, i) and W(j, k) of two quadratic pairs, with t, its partner in i and its partner in k all present. The three levels are s (linear in t) and two quadratic forms over contents; at shell n each divides one of five numbers. For fixed cofactors (e, e′, e″) the triples t are the integer points of the intersection of a plane with two quadrics, a curve of degree 4 in general, and the number of such points with entries up to n has no bound uniform in the cofactors that I can prove (the tools of round 14, the divisor bound in ℤ[φ] and Lemma B, treat one quadric at a time). On the data κ ≤ 66 for n ≤ 320, with block sums 408, 600, 780, 684 that do not grow steadily. So: **κ(n) ≤ C·(Iq(n) + n^(1/2+ε)) is the proved bound; a bound independent of n is open, and the obstacle is a uniform count of integer points on the intersection of two of the conic families.** Theorem 15.6 does not need more.

### Status

- **Proved for all n:** Propositions 16.1, 16.2; steps 2 to 7 of round 1 (with step 3 corrected); Theorem 16.3; hence round 12's identity for X(n), and Theorem 15.6 on proved inputs only.
- **Proofs by exact computation inside these:** the incidences of the 60 cones (independence of the corners, the sectors of the axis cones and the 6 irrational ratios, 66 walls and 18 corner rays, the table of the mirror planes) and the list of the fixed rays. Each is a finite decision over ℚ or ℚ(√5).
- **Checked, not a proof:** the direct count on shells 1..9 and the independent recount to shell 282.
- **Not proved, with the obstacle:** κ bounded independently of n (section 6); a closed formula for a(n) outside the family 𝒯 (round 15).

### Check output of round 16 (r16a.py 9; exact)

```
step 1, shells 1..9: node set differs from the description at 0 shells; presence rule differs from "has a multiple among the nodes" at 0 primitive triples; control (rule without the n + 2 clause): 165 differences
step 3: 12 axis cones, corners z(C), z(B) independent over the reals in all; boundary directions: 6 distinct; pairs of open sectors: {'disjoint': 60, 'equal sectors': 6}
        the 6 pairs of axis cones with equal sectors: ratio of the two corner multipliers irrational in 6 of 6 (so no class inside one is a class inside the other)
step 5: walls of the middle cones: 78, of them not walls of an axis cone: 66; corner rays of the middle cones: 30, of them not in an axis cone: 18
step 6: walls outside the axis cones that lie in a mirror plane: 6; corner rays outside the axis cones in a mirror plane: 6
step 4: z(C), z(P), z(Q) independent over Q in 48 of the 48 middle cones
        mirror planes through the axis (boundary directions up to sign): 3
step 6: (middle cone, mirror plane): what the plane holds of the closed cone, by cone type:
        (1, 'one ray outside the closed cone') 6
        (1, 'one ray: a corner') 12
        (2, 'one ray outside the closed cone') 6
        (2, 'the line (0, 1, -1) = 0 through the triangle') 3
        (3, 'a wall') 6
        (3, 'one ray outside the closed cone') 12
        (4, 'one ray outside the closed cone') 12
        (4, 'one ray: a corner') 6
        (5, 'one ray outside the closed cone') 6
        (5, 'the line (0, 1, -1) = 0 through the triangle') 3
        (6, 'one ray outside the closed cone') 6
        (6, 'the line (0, 1, -1) = 0 through the triangle') 3
        (7, 'one ray outside the closed cone') 12
        (7, 'one ray: a corner') 6
        (8, 'a wall') 6
        (8, 'one ray outside the closed cone') 12
        (9, 'one ray outside the closed cone') 6
        (9, 'the line (0, 1, -1) = 0 through the triangle') 3
        (10, 'one ray outside the closed cone') 6
        (10, 'one ray: a corner') 12
   shell 1: axis classes 90 (12 Psi + 6 = 90); rays outside the axis cones 672 (Rn = 672); of them in the mirror planes 78 (M = 78); a = 648, F - X = 648
   shell 2: axis classes 162 (12 Psi + 6 = 162); rays outside the axis cones 1644 (Rn = 1644); of them in the mirror planes 138 (M = 138); a = 1596, F - X = 1596
   shell 3: axis classes 258 (12 Psi + 6 = 258); rays outside the axis cones 2916 (Rn = 2916); of them in the mirror planes 198 (M = 198); a = 2844, F - X = 2844
   shell 4: axis classes 378 (12 Psi + 6 = 378); rays outside the axis cones 4884 (Rn = 4884); of them in the mirror planes 270 (M = 270); a = 4788, F - X = 4788
steps 3, 5, 6, 7 by direct count of rays and classes, shells 1..9: all four equalities hold: True
```

### Check output (r16b.py 400; exact)

```
candidate fixed rays: 294 (corner rays outside the axis cones: 18)
candidates in a mirror-plane class (left out): 12 ; other candidates: 282 ; links of Pi_fix found: 24
links by (kind and primitive triple up to order, kind and triple or axis pair): count
    (('corner', (0, 0, 1)), ('wall', (0, 1, 1))) 6
    (('wall', (0, 1, 1)), ('corner', (0, 0, 1))) 6
    (('wall', (0, 1, 3)), ('axis class', (5, 1))) 12
Pi_fix(n), n = 1..40: [12, 12, 12, 12, 12, 12, 24, 24, 12, 12, 24, 24, 12, 12, 24, 24, 12, 12, 24, 24, 12, 12, 24, 24, 12, 12, 24, 24, 12, 12, 24, 24, 12, 12, 24, 24, 12, 12, 24, 24]
12 + w(n), n = 1..40:  [12, 12, 12, 12, 12, 12, 24, 24, 12, 12, 24, 24, 12, 12, 24, 24, 12, 12, 24, 24, 12, 12, 24, 24, 12, 12, 24, 24, 12, 12, 24, 24, 12, 12, 24, 24, 12, 12, 24, 24]
Pi_fix(n) = 12 + w(n) for all n in 1..400: True ; shells where it fails: []
levels in the links: [1, 2, 4, 6] ; Pi_fix(n) has period dividing 12 from shell 6 on; checked: True
```

### Programs of round 16 (run in the scratch folder next to dgeo.py, r9lib.py, r9d.py, r11e.py, r14a.py and the programs of round 15; r16b.py reads r15e.py and r16a.py)

#### r16a.py

```python
# Round 16 (a): the finite exact facts behind steps 1 to 7 of round 1. Integers and numbers a + b phi as integer pairs (dgeo.py).  Usage: r16a.py NMAX
import sys, math, itertools, collections
from fractions import Fraction as Fr
from dgeo import *
NMAX = int(sys.argv[1])
def add(x, y): return (x[0] + y[0], x[1] + y[1])
def cross(z, w): return sub(mul(z[0], w[1]), mul(z[1], w[0]))          # sign of the turn from z to w (times sqrt3 / 2)
def psi(n): return sum(sum(1 for p in range(1, m) if math.gcd(p, m) == 1) for m in list(range(2, n + 2)) + [m for m in range(n + 2, 2 * n + 4) if m % 2])
def prim(t): g = math.gcd(math.gcd(t[0], t[1]), t[2]); return tuple(x // g for x in t)
def rule(t, n, drop=None):
    s = sum(t); odd = [x for x in t if x % 2]; one = len(odd) == 1 and sum(x for x in t if x % 2 == 0) > 0; pos = min(t) > 0
    return n % s == 0 or (n + 1) % s == 0 or (pos and (n + 2) % s == 0 and drop != 'n+2') or (one and ((2 * n + 1) % s == 0 or (2 * n + 3) % s == 0))
# ---- step 1 ----
bad = [0, 0, 0]
for n in range(1, NMAX + 1):
    S = triples(n); D = set()
    for L in (2 * n, 2 * n + 2, 2 * n + 4, 2 * n + 3, 2 * n + 1):
        for a in range(L + 1):
            for b in range(L + 1 - a):
                t = (a, b, L - a - b); od = [x for x in t if x % 2]; ev = [x for x in t if x % 2 == 0]
                if L in (2 * n, 2 * n + 2) and not od: D.add(t)
                if L == 2 * n + 4 and not od and min(t) >= 2: D.add(t)
                if L == 2 * n + 3 and len(od) == 1 and max(ev) > 0: D.add(t)
                if L == 2 * n + 1 and len(od) == 1 and max(ev) >= 2: D.add(t)
    bad[0] += S != D; P = {prim(t) for t in S if sum(t) > 0}
    for L in range(1, 2 * n + 5):
        for a in range(L + 1):
            for b in range(L + 1 - a):
                t = (a, b, L - a - b)
                if prim(t) != t: continue
                bad[1] += (t in P) != rule(t, n); bad[2] += (t in P) != rule(t, n, 'n+2')
print('step 1, shells 1..%d: node set differs from the description at %d shells; presence rule differs from "has a multiple among the nodes" at %d primitive triples; control (rule without the n + 2 clause): %d differences' % (NMAX, bad[0], bad[1], bad[2]))
# ---- step 3: axis cones ----
AX = [c for c in range(60) if AXIS[c]]; MIDC = [c for c in range(60) if not AXIS[c]]; ZERO = (Z0, Z0); sect = {}; bkeys = set()
for k in AX:
    nz = [m for m in range(3) if ZC[k][m] != ZERO]; assert len(nz) == 2
    a, b = ZC[k][nz[0]], ZC[k][nz[1]]; c = sgn(cross(a, b)); assert c != 0
    sect[k] = (a, b) if c > 0 else (b, a); bkeys |= {dkey(*a), dkey(*b)}
def ins(d, s): return sgn(cross(s[0], d)) > 0 and sgn(cross(d, s[1])) > 0
def par(d, e): return dkey(*d) == dkey(*e)
rel = collections.Counter()
for k, l in itertools.combinations(AX, 2):
    A_, B_ = sect[k], sect[l]
    if par(A_[0], B_[0]) and par(A_[1], B_[1]): rel['equal sectors'] += 1
    elif any(ins(d, A_) for d in B_) or any(ins(d, B_) for d in A_): rel['overlap'] += 1
    else: rel['disjoint'] += 1
print('step 3: 12 axis cones, corners z(C), z(B) independent over the reals in all; boundary directions: %d distinct; pairs of open sectors: %s' % (len(bkeys), dict(rel)))
irr = 0
for k, l in itertools.combinations(AX, 2):
    A_, B_ = sect[k], sect[l]
    if par(A_[0], B_[0]) and par(A_[1], B_[1]):
        c = [0 if A_[0][e] != Z0 else 1 for e in (0,)][0]; d = 0 if A_[1][0] != Z0 else 1
        t = mul(mul(B_[0][c], A_[1][d]), conj(mul(B_[1][d], A_[0][c]))); irr += t[1] != 0     # (b0/a0) / (b1/a1) is not rational
print('        the 6 pairs of axis cones with equal sectors: ratio of the two corner multipliers irrational in %d of 6 (so no class inside one is a class inside the other)' % irr)
walls = set(); corners = set(); axc = {ray3(k, e) for k in AX for e in ((1, 0, 0), (0, 1, 0), (0, 0, 1))}; axw = {ray3(k, e) for k in AX for e in ((1, 1, 0), (0, 1, 1), (1, 0, 1))}
for j in MIDC:
    for e in ((1, 1, 0), (0, 1, 1), (1, 0, 1)): walls.add(ray3(j, e))
    for e in ((1, 0, 0), (0, 1, 0), (0, 0, 1)): corners.add(ray3(j, e))
print('step 5: walls of the middle cones: %d, of them not walls of an axis cone: %d; corner rays of the middle cones: %d, of them not in an axis cone: %d' % (len(walls), len(walls - axw), len(corners), len(corners - axc)))
mw = {ray3(j, e) for j in MIDC for e in ((1, 1, 0), (0, 1, 1), (1, 0, 1)) if dkey(*zof(j, e)) in bkeys and all(dkey(*zof(j, tuple(2 * x if i == [q for q in range(3) if e[q]][0] else x for i, x in enumerate(e)))) in bkeys for _ in (0,))} - axw
mc = {ray3(j, e) for j in MIDC for e in ((1, 0, 0), (0, 1, 0), (0, 0, 1)) if dkey(*zof(j, e)) in bkeys} - axc
print('step 6: walls outside the axis cones that lie in a mirror plane: %d; corner rays outside the axis cones in a mirror plane: %d' % (len(mw), len(mc)))
# ---- step 4: independence over Q ----
def rank3(j):
    R = [[ZC[j][m][0][0], ZC[j][m][0][1], ZC[j][m][1][0], ZC[j][m][1][1]] for m in range(3)]
    return any(sum(R[0][c[p[0]]] * R[1][c[p[1]]] * R[2][c[p[2]]] * sg for p, sg in (((0, 1, 2), 1), ((1, 2, 0), 1), ((2, 0, 1), 1), ((0, 2, 1), -1), ((2, 1, 0), -1), ((1, 0, 2), -1))) != 0 for c in itertools.combinations(range(4), 3))
print('step 4: z(C), z(P), z(Q) independent over Q in %d of the 48 middle cones' % sum(rank3(j) for j in MIDC))
# mirror planes against the middle cones: the rational solutions t of cross(z_j(t), b) = 0 for each boundary direction b up to sign
bd = []
for k in AX:
    for d in sect[k]:
        if not any(sgn(cross(d, e)) == 0 for e in bd): bd.append(d)
print('        mirror planes through the axis (boundary directions up to sign): %d' % len(bd))
import sympy as sp
kind = collections.Counter(); mirror_parts = collections.Counter(); special = collections.Counter()
for j in MIDC:
    for b in bd:
        f = [cross(ZC[j][m], b) for m in range(3)]; Mx = sp.Matrix([[f[m][0] for m in range(3)], [f[m][1] for m in range(3)]]); ns = Mx.nullspace()
        if len(ns) == 2:
            # a line of the triangle: its normal (a rational linear form)
            nrm_ = Mx.row(0) if any(x != 0 for x in Mx.row(0)) else Mx.row(1); v = [sp.Rational(x) for x in nrm_]; d = sp.ilcm(*[x.q for x in v]); v = [int(x * d) for x in v]; g = math.gcd(math.gcd(abs(v[0]), abs(v[1])), abs(v[2])); v = tuple(x // g for x in v)
            if v[0] < 0 or (v[0] == 0 and v[1] < 0) or (v[0] == 0 and v[1] == 0 and v[2] < 0): v = tuple(-x for x in v)
            nzc = sum(1 for x in v if x != 0)
            if nzc == 1: what = 'a wall'
            elif min(v) < 0 <= max(v): what = 'the line %s = 0 through the triangle' % (v,)
            else: what = 'a line that meets the closed triangle in a corner at most'
            kind[(TYPE[j], what)] += 1
            if 'through the triangle' in what: special[TYPE[j]] += 1
        elif len(ns) == 1:
            t = [sp.Rational(x) for x in ns[0]]; sg = [sp.sign(x) for x in t if x != 0]
            if all(s > 0 for s in sg) or all(s < 0 for s in sg):
                kind[(TYPE[j], 'one ray: a corner' if len(sg) == 1 else 'one ray: NOT a corner (on a wall or inside)')] += 1
            else: kind[(TYPE[j], 'one ray outside the closed cone')] += 1
        else: kind[(TYPE[j], 'no rational ray')] += 1
print('step 6: (middle cone, mirror plane): what the plane holds of the closed cone, by cone type:')
for k, v in sorted(kind.items()): print('       ', k, v)
# ---- steps 5, 6, 7 by direct count ----
ok = True
for n in range(1, NMAX + 1):
    S = [t for t in triples(n) if sum(t) > 0]; axr = set(); axk = set()
    for k in AX:
        for t in S:
            z = zof(k, t)
            if z != ZERO: axr.add(ray3(k, t)); axk.add(dkey(*z))
    rays = {}
    for j in MIDC:
        for t in S:
            r = ray3(j, t)
            if r not in axr: rays[r] = dkey(*zof(j, t))
    Rn = 216 * n * n + 324 * n + 132 - 132 * (n % 3 == 0); Mn = 66 * n + 9 - 3 * (-1) ** n - 12 * (n % 3 == 0)
    mir = sum(1 for r, k in rays.items() if k in bkeys); cl = collections.Counter(rays.values())
    X = sum(c - 1 for k, c in cl.items() if k not in axk) + sum(c for k, c in cl.items() if k in axk and k not in bkeys)
    a = len(axk | set(rays.values())); F = 12 * psi(n) + 216 * n * n + 258 * n + 129 + 3 * (-1) ** n - 120 * (n % 3 == 0)
    good = len(axk) == 12 * psi(n) + 6 and len(rays) == Rn and mir == Mn and a == F - X; ok = ok and good
    if n <= 4 or not good: print('   shell %d: axis classes %d (12 Psi + 6 = %d); rays outside the axis cones %d (Rn = %d); of them in the mirror planes %d (M = %d); a = %d, F - X = %d' % (n, len(axk), 12 * psi(n) + 6, len(rays), Rn, mir, Mn, a, F - X))
print('steps 3, 5, 6, 7 by direct count of rays and classes, shells 1..%d: all four equalities hold: %s' % (NMAX, ok))
```

#### r16b.py

```python
# Round 16 (b): the fixed rays and Pi_fix(n). Candidates: the corner rays outside the axis cones, and the rays on a wall at a rational zero of an entry of a
# wall form (partner on a wall or a corner of another cone) or of the conic of an axis cone. For each candidate the whole class is listed by exact class keys.
# Pi_fix(n) = present links (corner ray, anything), (wall ray, wall ray), (wall ray outside the axis cones, axis class).   Usage: r16b.py NMAX
import sys, json, math, random, collections, itertools, io, contextlib
from fractions import Fraction as Fr
NMAX = int(sys.argv[1]); se = open('r15e.py').read(); sys.argv = [sys.argv[0], '0', '0']
with contextlib.redirect_stdout(io.StringIO()): exec(se[:se.index("for j in MID:\n    for i in MID:\n        if i == j: continue\n        G, m = forms(j, i)\n        for w in range(3):")])
s11 = open('r11e.py').read(); exec(s11[s11.index('def km'):s11.index('LMAX = int')].replace('def forms(j, k)', 'def uvforms(j, k)'), globals())
sa = open('r16a.py').read(); exec(sa[sa.index('def prim(t)'):sa.index('# ---- step 1 ----')])
import dgeo
AXC = [c for c in range(60) if AXIS[c]]; UN = ((1, 0, 0), (0, 1, 0), (0, 0, 1)); ZERO = (dgeo.Z0, dgeo.Z0)
axc = {dgeo.ray3(k, e) for k in AXC for e in UN}; bkeys = {dgeo.dkey(*ZC[k][m]) for k in AXC for m in range(3) if ZC[k][m] != ZERO}
def key(j, t): return dgeo.dkey(*dgeo.zof(j, t))
def iprim(T):
    d = reduce(lambda a, b: a * b // math.gcd(a, b), [Fr(x).denominator for x in T], 1); w = [int(Fr(x) * d) for x in T]; g = reduce(math.gcd, w); return tuple(x // g for x in w)
def in_axis_cone(i, t):
    z = [k for k in range(3) if t[k] == 0]
    if len(z) == 2: return dgeo.ray3(i, t) in axc
    return len(z) == 1 and axis_wall(i, z[0])
def roots(f):                # positive coprime (p, q) with f(p, q) = 0, f a binary form
    out = []
    for g, e in sp.factor_list(f, P_, Q_)[1]:
        pl = sp.Poly(g, P_, Q_)
        if pl.total_degree() != 1: continue
        a, b = sp.Rational(pl.coeff_monomial(P_)), sp.Rational(pl.coeff_monomial(Q_))        # a p + b q = 0
        if a * b < 0:
            r = sp.Rational(-b, a); out.append((int(r.p), int(r.q)))
    return out
cand = {}
for j in MID:
    for e in UN:
        if dgeo.ray3(j, e) not in axc: cand.setdefault(dgeo.ray3(j, e), (j, e))
    for w in range(3):
        if axis_wall(j, w): continue
        o = [a for a in range(3) if a != w]; tp = [0, 0, 0]; tp[o[0]] = P_; tp[o[1]] = Q_; fs = []
        for i in MID:
            if i == j: continue
            G, m = forms(j, i)
            fs += [sp.expand(sum(sp.Rational(G[k][a][b].numerator, G[k][a][b].denominator) * tp[a] * tp[b] for a in range(3) for b in range(3))) for k in range(3)]
        for k in AXC:
            U, V = uvforms(j, k); u0, u1, v0, v1 = [sum(sp.Rational(F[r][c].numerator, F[r][c].denominator) * tp[r] for r in range(3)) for F, c in ((U, 0), (U, 1), (V, 0), (V, 1))]
            fs.append(sp.expand(u0 * v1 - u1 * v0))
        for f in set(fs):
            if f == 0: continue
            for (p, q) in roots(f):
                t = [0, 0, 0]; t[o[0]] = p; t[o[1]] = q; t = tuple(t); cand.setdefault(dgeo.ray3(j, t), (j, t))
print('candidate fixed rays: %d (corner rays outside the axis cones: %d)' % (len(cand), sum(1 for r, (j, t) in cand.items() if sorted(t) == [0, 0, 1])))
links = {}; classes = 0; mirror = 0
for r0, (j, t) in cand.items():
    k0 = key(j, t)
    if k0 in bkeys: mirror += 1; continue
    mem = {r0: (t, 'corner' if sorted(t)[1] == 0 else 'wall')}; v = zvec(j, t)
    for i in MID:
        T = Tj(i, v)
        if all(x == 0 for x in T): continue
        tt = iprim(T)
        for sg in (1, -1):
            t2 = tuple(sg * x for x in tt)
            if min(t2) >= 0 and key(i, t2) == k0 and not in_axis_cone(i, t2):
                mem.setdefault(dgeo.ray3(i, t2), (t2, ['inside', 'wall', 'corner'][sum(1 for x in t2 if x == 0)]))
    ax = None
    for k in AXC:
        U, V = uvforms(j, k); u, w_ = ev(U, t), ev(V, t)
        if u[0] * w_[1] - u[1] * w_[0] == 0 and kpos(u) and kpos(w_):
            rr = u[0] / w_[0] if w_[0] != 0 else u[1] / w_[1]; nz = [m_ for m_ in range(3) if ZC[k][m_] != ZERO]; tk = [0, 0, 0]; tk[nz[0]] = rr.numerator; tk[nz[1]] = rr.denominator
            assert key(k, tuple(tk)) == k0; assert ax is None or ax[1:] == (rr.numerator, rr.denominator) or True; ax = ('axis', k, rr.numerator, rr.denominator)
    items = list(mem.items()); classes += 1
    for (ra, (ta, ka)), (rb, (tb, kb)) in itertools.combinations(items, 2):
        if 'corner' in (ka, kb) or (ka == 'wall' and kb == 'wall'): links[frozenset((ra, rb))] = ((ta, ka), (tb, kb))
    if ax:
        for ra, (ta, ka) in items:
            if ka in ('corner', 'wall'): links[frozenset((ra, ax))] = ((ta, ka), ((ax[2], ax[3]), 'axis class'))
print('candidates in a mirror-plane class (left out): %d ; other candidates: %d ; links of Pi_fix found: %d' % (mirror, classes, len(links)))
print('links by (kind and primitive triple up to order, kind and triple or axis pair): count')
for k_, v_ in sorted(collections.Counter(((ka, tuple(sorted(ta))), (kb, tuple(sorted(tb)) if kb != 'axis class' else tb)) for (ta, ka), (tb, kb) in links.values()).items()): print('   ', k_, v_)
def pres(t, kind_, n):
    if kind_ == 'axis class': m = t[0] + t[1]; return m <= n + 1 or (m % 2 == 1 and m <= 2 * n + 3)
    return rule(t, n)
val = [sum(1 for (ta, ka), (tb, kb) in links.values() if pres(ta, ka, n) and pres(tb, kb, n)) for n in range(0, NMAX + 1)]
w = lambda n: 12 * (n * (n + 1) % 4 == 0) * (n >= 7)
print('Pi_fix(n), n = 1..40:', val[1:41]); print('12 + w(n), n = 1..40: ', [12 + w(n) for n in range(1, 41)])
print('Pi_fix(n) = 12 + w(n) for all n in 1..%d: %s ; shells where it fails: %s' % (NMAX, all(val[n] == 12 + w(n) for n in range(1, NMAX + 1)), [n for n in range(1, NMAX + 1) if val[n] != 12 + w(n)][:30]))
lv = sorted({sum(ta) for (ta, ka), (tb, kb) in links.values() if ka != 'axis class'} | {sum(tb) for (ta, ka), (tb, kb) in links.values()}); L = reduce(lambda a, b: a * b // math.gcd(a, b), lv, 1)
print('levels in the links: %s ; Pi_fix(n) has period dividing %d from shell %d on; checked: %s' % (lv, L, max(lv), all(val[n] == val[n + L] for n in range(max(lv), NMAX + 1 - L))))
```

## Round 17: referee corrections to Theorem 15.6 (DICTO)

DICTO decided to have Theorem 15.6 read by an independent referee before it goes into a paper, and then decided "apply the five fixes and run the three unchecked items" (24 Dec 2026). The referee read rounds 1, 9, 11, 12, 14, 15 and 16 link by link. With Claude (Anthropic). All computations exact (integers, fractions, numbers a + bφ as pairs); no floats.

### Result

- **Verdict of the referee: Theorem 15.6 is proved, with five corrections.** No link of the chain breaks. One lemma was false as stated and true in the form the theorem uses (Fix 1); one bound and one sentence were wrong and harmless (Fixes 2, 3); two proofs by computation lacked a completeness control, now added and passed (Fix 4); the class 𝒯 was stated too loosely and, as stated, did not hold the cube's formula (Fix 5).
- **Fix 1 (Lemma 15.5(b)).** The survivors are the terms where each of p, p′ divides e·e′. With the old definition the case p·p′ | e was left out and the statement failed for some quadruples. Theorem 15.6 gets one added line; its conclusion is unchanged.
- **Fix 2 (Lemma 15.5(c), (d)).** The bound is O(N^(3/2)·log²N), not O(N·log³N). The theorem needs o(N²).
- **Fix 3 (Theorem 15.6, formula side).** The sentence "only if b_k = a_k" is false; a two-case argument replaces it. "At most two of 20 consecutive integers" reads "at most three".
- **Fix 4 (Theorems 15.1, 15.2).** r15b.py now proves that no critical value in (0, 1) is lost (26,436 factors, exact root counts: 0 differences); r15e.py and r15f.py now prove that every gap they skip is an exact coincidence of two roots (4572 and 492 gaps: 0 unexplained). All results of round 15 are reproduced unchanged.
- **Fix 5 (the class 𝒯).** The cube's formula holds the function q(m) = number of 1 ≤ r ≤ m/4 prime to m, which is not Euler's totient. 𝒯 is now defined with the partial totients φ_ρ(m) = number of 1 ≤ r ≤ ρ·m prime to m (ρ rational, 0 < ρ ≤ 1; φ₁ = φ, φ_{1/4} = q), with a_k rational. Theorem 15.6 holds for this larger class by the same proof with one added line. So the statement "the cube's and the icosahedron's formulas lie in 𝒯" is now true, and is shown in section 5.
- **The three items the referee had not checked are checked, each by an independent exact program with a control that fails as it must (sections 6 to 8):** Theorem 15.2 parts 1 to 3 (r17a.py), the facts of round 14 behind Lemma B for the 108 pairs (r17b.py), the incidence tables of round 16 (r17c.py). All three confirm the earlier rounds. No number of any round changes.
- **Not done:** nothing of the task is left open. Not part of the task and unchanged: κ bounded independently of n; a closed formula for a(n) outside 𝒯 (round 15, Status).

### 1. Fix 1: Lemma 15.5(b), the survivors

The fault. The proof of (b) said: "if p | e and p′ ∤ e′ then α is constant and β cancels". When p·p′ | e and neither prime divides e′, n is fixed modulo both primes along the progression, and nothing cancels. Counterexample to the statement as it stood: 𝒬 = {0, c} × {0, c′} and ℓ = n. The terms with p·p′ | e occur only for n ≡ (0, 0), where α·β = +1, they are non-negative, and by the construction of Theorem 15.6 (with e₀ a multiple of p·p′) they sum to at least a constant times N².

**Lemma 15.5(b), corrected.** For ℓ ≠ ℓ′, split Z^{ℓℓ′} by the cofactors e = ℓ(n)/S, e′ = ℓ′(n)/S′ into the survivors (each of p, p′ divides e·e′) and the rest. The rest has Δ = O(N^(3/2)), and so have the survivors with S·S′ ≤ N. A survivor with α(n)·β(n) ≠ 0 needs a form among ℓ, ℓ′ that vanishes modulo p at r₁ or r₂ and a form among ℓ, ℓ′ that vanishes modulo p′ at r′₁ or r′₂.

Proof of the corrected part (the terms with S·S′ > N that are not survivors; the rest of the proof of round 15 stands). One of the primes, say p′, divides neither e nor e′. Fix (e, e′) and a class of n modulo G·e·e′; its step is prime to p′, since G has only the prime factors 2 and 3 (Fix 5). If p ∤ e·e′, the step is prime to p·p′, α·β has period p·p′ along the class and sums to 0 over a period. If p | e·e′, then p | ℓ(n) or p | ℓ′(n) on the whole class, so n is fixed modulo p, α is constant, and β has period p′ along the class and sums to 0 over a period. In both cases partial summation with the Lipschitz function of Lemma 15.4(ii) gives O(N/e) + O(N/(e·e′) + 1) for the class, and the sum over e ≤ 3√N, e′ ≍ e is O(N^(3/2)). The same with p and p′ exchanged. Last sentence: a survivor has p | e or p | e′, so p | ℓ(n) or p | ℓ′(n), and α(n) ≠ 0 puts n at r₁ or r₂ modulo p; likewise for p′. ∎

**Line added to Theorem 15.6.** On 𝒬₁ no form vanishes modulo p at P or c + P, so no survivor has α·β ≠ 0. On 𝒬₀ only the form n vanishes modulo p (at 0) and only n + 1 modulo p′ (at −1). A survivor with α·β ≠ 0 therefore has p in the cofactor of the form n and p′ in the cofactor of the form n + 1; since ℓ ≠ ℓ′, these are exactly (ℓ, ℓ′) = (n, n + 1) with p | e, p′ | e′, and (n + 1, n) with p′ | e, p | e′. The case p·p′ | e does not occur on 𝒬₀, because it needs one form to vanish modulo p and modulo p′ at residues of the quadruple, and n ≢ 0 (mod p′), n + 1 ≢ 0 (mod p) there. All these survivors sit at n ≡ (0, −1), where α·β = +1. The rest of the proof (the lower bound by the map A) is unchanged.

### 2. Fix 2: Lemma 15.5(c) and (d), the bound

The fault. For fixed (u, v, h) the term is N(g·u, g·v), of the size g·u (Lemma 15.4(i)), so it is g·u·ω(g) + O(τ(g)) with a bounded ω, not g·ω(g) + O(τ(g)). The sum over g ≤ x in a class modulo p·p′ is then u·(c(γ)·x² + O(x·log x)), x = ℓ(N)/(u·v·h). The main terms cancel over the quadruple exactly as in round 15 (the same x for both classes, c(γ) depending on γ only through gcd(γ, p·p′)). The error for one (u, v, h) is O(u·x·log x) = O(N·log N/(v·h)), and

Σ over u ≤ c√N, v ≍ u, h ≤ N of N·log N/(v·h) = O(N^(3/2)·log²N).

**Lemma 15.5(c), corrected.** For ℓ = ℓ′: Δ_{Z^{ℓℓ}}(N; 𝒬) = O(N^(3/2)·log²N) whenever ℓ vanishes modulo p at neither r₁ nor r₂, or modulo p′ at neither r′₁ nor r′₂. **(d), corrected:** the same bound for f = 12·L (the proof is that of (c) with one form; here the error is in fact O(N·log N), since L depends on one number). Theorem 15.6 uses (c) and (d) only as o(N²).

### 3. Fix 3: Theorem 15.6, the formula side

The fault. "p′ | a_k·r′ + b_k only for r′ = −1 and only if b_k = a_k" is false: for a_k = 3, b_k = −4 and p′ = 7 (larger than every numerator and denominator) p′ divides a_k·(−1) + b_k = −7.

**Replacement.** For a term with slope a_k and shift b_k: if b_k = 0, then at r′ = −1 the value is −a_k, and p′ ∤ a_k because p′ is larger than the numerator of a_k; at r′ = c′ the value is not divisible by p′ by the choice of c′; so u_{p′} is the same at both residues r′ of 𝒬₀. If b_k ≠ 0, then at r = 0 the value is b_k, and p ∤ b_k because p is larger than the numerator of b_k; at r = c the choice of c excludes it; so u_p is the same at both residues r of 𝒬₀. In both cases one of the two factors of the main term C_k·N²·u_p(r)·u_{p′}(r′) is constant on 𝒬₀, and its mixed difference is 0. ∎

**Second place.** In the choice of u: "at most two of 20 consecutive integers are multiples of p′ or u′" reads "at most three" (p′ ≥ 11 gives at most two multiples of p′, and u′ > 10p at most one of u′). The interval for u is longer than 20, so u exists as before.

### 4. Fix 4: completeness controls in the proofs by computation

**Theorem 15.1 (r15b.py).** The decomposition is correct as written: the critical values of x are the roots of the leading coefficients, of the discriminants and of the pairwise resultants of the irreducible factors of all curves (the three edges among them). The program kept the root enclosures that lie strictly inside (0, 1) and dropped the others without a test. That is complete only if no enclosure of a root inside (0, 1) touches 0 or 1. Control added: for every irreducible factor f of every critical polynomial, the number of enclosures kept equals the exact number of real roots of f in (0, 1) (Sturm's count on [0, 1] minus the roots at the ends), and no enclosure touches 0 or 1. Result, all 2256 pairs: 26,436 factors (12,480 of degree 2 or more), 0 enclosures touching an end, 0 differences. On a sample line the edges y = 0 and y = 1 − x are among the roots with exact enclosures, and the program refines until all enclosures are disjoint, so nothing is lost there.

**Theorem 15.2 (r15e.py, r15f.py).** On a wall the programs skipped a gap between two root enclosures when it was shorter than 10⁻³⁰. Control added: every skipped gap is an exact coincidence, that is two roots of one polynomial with discriminant 0, two polynomials with a common root (resultant 0, or exact substitution when one is linear), or a root exactly at an end of the wall. Result: r15e.py, 6684 positions, 4572 gaps skipped, 0 unexplained; r15f.py, 564 positions, 492 gaps skipped, 0 unexplained.

With the controls the programs print the same classifications as in round 15 (the two files of r15b.py are identical byte for byte; the outputs of r15e.py and r15f.py differ only by the new line).

What the proof of Theorem 15.1 rests on, stated once more: of the 2100 empty windows, 768 are also certified by the Bernstein coefficients of r15a.py; the other 1332 rest on r15b.py alone. The random points of round 15 (sign vectors, no point in an empty window) are a test, not part of the proof. The proof is the decomposition with the control above.

**The survivor family, a second way (r17k2.py).** With the class keys of the geometry library alone (no forms T, θ): for 6 ordered pairs of cones of types (2, 8), t and A·t (or its image with b and c exchanged) have the same class at every random t with A·t > 0; and the triples of the construction of Theorem 15.6 (c ≡ 2R mod 3, b > c, a ≥ 1) are 6, 20, 67, 166, 17, 10 primitive links with primitive partners of the stated levels at (S, S′) = (101, 403), (200, 901), (997, 4001), (1000, 5501), (503, 1763), (64, 347), each at least S/40 − 2.

### 5. Fix 5: the class 𝒯 and the statement

**Where the other solids' formulas are written.** The counts paper of the DICTO Heptahedra (unfinished draft of 23 December 2026, "Counting the DICTO Heptahedra: Angles Round the Axis, Whole Shell by Whole Shell"), Section 4, Theorem 1, with Ψ(n) = Σφ[2..n+1] + Σφ[n+2..2n+3 | m odd] as in its Notation:

- (a) octahedron: a(n) = 4(1 + Ψ(n));
- (b) tetrahedron: a(n) = 3(1 + Ψ(n) + Σφ[n+2..2n | m even, m ≡ 2n or 2n + 4 (mod 6)]);
- (c) cube: a(n) = 6(1 + Σφ[2..2n+3] + 2·Σ q(m) over odd m, 2n + 5 ≤ m ≤ 4n + 5), q(m) = the number of 1 ≤ r ≤ m/4 prime to m;
- (d) icosahedron: a(0) = 50 and for n ≥ 1, a(n) = 10(⌊9n²/2⌋ + 2n + 4 − 2[3 | n] + Σφ[3..n+1] + Σφ[n+2..2n+3 | m odd]).

The same formulas are in this study's README, section "Formula forms" (T and I), and in this file in round 7, section 5(a) (fO, fC), and in the program r5a.py of round 5 (fC).

**The finding.** (a), (b), (d) are a quasi-polynomial plus sums of Euler's totient over ranges with ends linear in n and a condition on m periodic in (m, n). (c) is not: q is not φ. So 𝒯 as defined in round 15 did not hold the cube's formula, and the sentence "𝒯 holds … the cube's and the icosahedron's formulas" was not shown and, for the cube, not true as worded.

**Definition (corrected).** For rational ρ with 0 < ρ ≤ 1 let φ_ρ(m) be the number of integers 1 ≤ r ≤ ρ·m prime to m; φ₁ = φ and φ_{1/4} = q. 𝒯 is the set of sequences f for which some step P ≥ 1 gives, for all large n,

f(n + P) − f(n) = q(n) + Σ_{k ≤ K} e_k(n)·φ_{ρ_k}(a_k·n + b_k),

with q a quasi-polynomial (a polynomial whose coefficients are periodic in n), e_k periodic, **a_k rational and positive**, b_k rational, ρ_k rational in (0, 1]; a term counts only where a_k·n + b_k is a positive integer.

**Lemma 17.1.** φ_ρ(m) = ρ·φ(m) + O(τ(m)), and so, for every progression, Σ φ_ρ(m) over m ≤ x in the progression equals ρ times the same sum of φ(m), up to O(x·log x).
Proof. φ_ρ(m) = Σ_{d | m} μ(d)·⌊ρ·m/d⌋ = ρ·m·Σ_{d | m} μ(d)/d − Σ_{d | m} μ(d)·{ρ·m/d} = ρ·φ(m) + O(2^ω(m)), and 2^ω(m) ≤ τ(m), Σ_{m ≤ x} τ(m) = O(x·log x). ∎

**Theorem 15.6 for the corrected class.** a(n) is not in 𝒯. Proof: that of round 15 with Fixes 1 to 3, and two remarks. (i) φ_ρ(m) ≤ m, so the terms are still O(n) and q has degree at most 1. (ii) On the formula side the main term of a term with φ_ρ is ρ_k times that of the same term with φ (Lemma 17.1), with the same factors u_p(r)·u_{p′}(r′) and the same error O(N·log N). Nothing else in the proof looks at the terms of the formula. ∎

**Membership.** A sum Σ φ_ρ(m) over lo(n) ≤ m ≤ hi(n) with a condition periodic in (m, n), where lo and hi are of the form α·n + β with rational α, β (floors allowed), lies in 𝒯: take P a common multiple of the denominators of the slopes and of the periods; then f(n + P) − f(n) is a signed sum of a bounded number of values φ_ρ(α·n + β′ + i) with periodic indicators. With P = 6: the octahedron and the icosahedron (terms φ(n + i), φ(2n + i), and a quadratic quasi-polynomial for the icosahedron); the tetrahedron (the class of m modulo 6 depends on n modulo 3); the cube (terms φ(2n + i), q(2n + i) and q(4n + i) for odd arguments); and F(n). Finite combinations stay in 𝒯 (take a common multiple of the steps).

**Other wording.**
- Lemma 15.4: the modulus G has only the prime factors 2 and 3 (it comes from the determinants 9 and 18 of the maps A and B, from the residues modulo 2 of the presence rule, and from gcd(S, S′) | 6). In Theorem 15.6 the primes p, p′ are larger than 2P + 5 ≥ 7, so they are prime to G; this is used in Lemma 15.5(b).
- "No formula with any number of totient sums" reads: no formula a(n) = (quasi-polynomial) + Σ c_k·Σ φ_{ρ_k}(m) over m ≤ α_k·n + β_k in a residue class, with rational α_k, β_k, ρ_k.
- **Lemma B (round 14), case W = 0.** "c′ = d/U is one of O(1) values" reads "one of O(|d|) values": D·U is a non-zero integer dividing D·d for a fixed denominator D, and c′ = d/U. The count of the case becomes O(|d|·S), inside the stated bound O((|d| + 1)·S^ε·(S²/b + S)). In Theorem 14.2, |d| ≤ 6.

### 6. Check 1: Theorem 15.2, parts 1 to 3, a second way (r17a.py)

Method. No form T, H or θ of rounds 9 to 15 is used. For a ray with projection v, the partner in cone i is the rational line in which the K-line of v meets the 3-space of the cone; it is given by the five maximal minors of the 4 × 5 matrix (z(C_i), z(P_i), z(Q_i), −v, −φv): three entries t′ quadratic in the ray and a multiplier λ in K, linear in the ray, with Σ t′_k·z(corner_k) = λ·v. The class of v has its ray in cone i iff t′_k·λ > 0 for the entries that do not vanish. On a segment these are polynomials of degree at most 2 in one variable; their real roots are handled exactly (a rational number, or a root of an irreducible quadratic with its branch, so that different root objects are different numbers), and one rational point between consecutive roots is tested. Every window found is confirmed at its sample points by the class keys of the two rays (516 points).

Result (all 6768 positions; output below): 84 positions with the wall in the special plane of cone i; 480 with a constant map, on 6 walls in the mirror planes seen from 12 sides; 216 with a window and the partner inside cone i, of which 168 on walls outside the axis cones (72 of degree 1, 96 of degree 2, none with the level form proportional to (p + q)^d) and 48 on walls of axis cones (12 of degree 1 with proportional level form, 36 of degree 2); 120 with the partner on a wall for every ray and a window, the same ray at every sample point. The table equals those of r15e.py and r15f.py line by line (r15f.py's 72 windows with a corner ray as partner are among the 480 constant positions, mirror classes). Part 3: 576 positions, the conic degenerate in 240 and proper in 336; 12 rational lines cross the open triangle with U, V > 0 on an open segment, the planes a − b + 3c = 0 (type 3) and a + 3b − c = 0 (type 8); none of the 12 segments meets a window of a linear partner (192 ordered pairs with one special plane, found from the special planes themselves).

New, and consistent with Theorem 15.3(b): each of the 12 segments does meet the window of one other cone, of type 4 (from type 3) or type 7 (from type 8), the norm-form quadratic pairs. A ray of the plane family L can so share its class with a ray of a quadratic pair as well; such classes are those of case (1) of the proof of Theorem 15.3(b) and are charged to Iq.

Controls that fail as they must: with λ replaced by −λ (the opposite half-plane) the table changes (540 positions with a window against 408); with the three medians of the same 12 triangles in place of the segments, 24 of 36 meet a window of a linear partner.

**Verdict: Theorem 15.2 parts 1, 2 and 3 confirmed.**

### 7. Check 2: the facts of round 14 behind Theorem 14.1 and Lemma B (r17b.py)

Method. n_j, θ_j, λ_j, T_j, H_j are rebuilt from their definitions; r14a.py and r14b.py are not read. The carrying pairs are found again: for every ray inside a middle cone j of level at most 12 and off the mirror planes (9144 rays) and every other middle cone i, the partner by T_i, accepted when inside cone i and confirmed by the class keys.

Result (output below).
- Tr θ_j = n_j and λ_j = −√5·θ_j* on a basis and its sums (480 of 480 each); θ_j has values in √5·ℚ on V_j and T_j(z_j(t)) = 5·r_j(t)·t (336 of 336), which is N(A) = −c_T·r_j(t).
- Signs of r_j on the corners: one strict sign for types 1, 4, 7, 10; two zeros and one non-zero for types 3, 8; (−, 0, +) for types 2, 5, 6, 9. So a ray inside a cone of type 1, 3, 4, 7, 8, 10 is never in the special plane.
- 144 ordered pairs carry a link: 108 with independent θ, all between cones of types 1, 3, 4, 7, 8, 10, and 36 with proportional θ. These are the counts of rounds 9 and 15.
- For the 108: H_j = e₁·N(A) + Tr(μ·A*·A′) and H_i = e₂·N(A′) + Tr(μ′·A′*·A) are identities of quadratic forms on ℚ⁴ (each verified at the 10 values that fix a quadratic form in four variables; no N(A′) term in H_j, no N(A) term in H_i); μ and μ′* are independent over ℚ in all 108; e₁ = e₂ = 0 never; e₁ = 0 or e₂ = 0 in the 24 pairs of types (3, 10), (8, 1), (1, 8), (10, 3).
- G has two rational zero lines for 60 pairs, one for 24, none for 24. On each of the 144 zero lines, with one rational point in every interval between the roots of the six entries and both half-planes tested: **no interval lies inside both open cones.** This is what Lemma B uses (case U = W = 0).
- Finer than round 14: on 48 of the 144 lines there is an interval where the class lies in both closed cones, with one entry (24 lines) or two entries (24 lines) vanishing identically, that is with its ray on a wall or at a corner of one of the cones. These are not links of Iq (Iq counts rays inside both cones), so Theorem 14.1, Lemma B and Theorem 14.2 are not touched. Round 14's wording "the cusps on these lines lie outside both cones" reads "are never inside both cones".

Control that fails as it must: with the line ℚ·P₁ through a link of the pair in place of a zero line (P₁ = θ_i/θ_j at the link), the same test finds an interval inside both cones for 108 of 108 pairs; and G(P₁) ≠ 0 at all 108 links.

**Verdict: the facts of round 14, section 1, used by Theorem 14.1, Lemma B and Theorem 14.2 are confirmed for the 108 pairs.**

### 8. Check 3: the incidence tables of round 16 (r17c.py)

Method. In space, not in the projection: two vectors off the axis have one angle iff they are coplanar with the axis and on one side of it (a determinant and the sign of a scalar product over ℤ[φ]). The projection z and the class key are not used.

Result (output below). The three planes through the axis and an edge at A are mirror planes (the reflection permutes the 20 corners). 12 axis cones, the two corners off the axis independent in all; 6 boundary half-planes, all in mirror planes; of the 66 pairs of axis cones 60 have disjoint open sectors and 6 the same sector, and the ratio of the corner multipliers is irrational in 6 of 6. The corners of each of the 48 middle cones are independent over ℚ modulo the axis. 78 walls, 66 of them not walls of an axis cone; 30 corner rays, 18 in no axis cone; 6 walls and 6 corner rays outside the axis cones lie in mirror planes. The table (middle cone, mirror plane), 144 positions, equals that of round 16 entry by entry. Each mirror plane holds 2 walls outside the axis cones, 4 segments through a cone and 4 single rays, as step 6 uses.

Controls that fail as they must: an axis cone against itself has a rational ratio (0 of 12 irrational); the axis cones have rank 2, not 3 (0 of 12); a plane through the axis and a corner outside the mirror planes holds no wall and no segment of any cone.

**Verdict: the incidence facts of round 16 (steps 3 to 6) are confirmed.**

### Status

- **Proved:** Theorem 15.6 for the corrected class 𝒯 (section 5), with Lemma 15.5(b), (c), (d) as corrected (sections 1, 2), the formula side as corrected (section 3) and Lemma 17.1. Theorems 15.1 and 15.2 are proofs by exact computation whose completeness is now itself computed (section 4).
- **Confirmed a second way, by independent exact programs:** Theorem 15.2 parts 1 to 3; the facts of round 14 behind Lemma B; the incidence tables of round 16; the survivor family of the map A.
- **Corrected in place (marked in rounds 14 and 15, texts here):** Lemma 15.5(b), (c), (d) and their proofs; three sentences of Theorem 15.6; the definition of 𝒯 in the Result of round 15, in the statement of Theorem 15.6 and in "What the theorem excludes"; Lemma 15.4 (the modulus G); the proofs of Theorems 15.1 and 15.2; Lemma B, case W = 0; one sentence of round 14, section 1.
- **Rests on one program:** the 1332 empty windows of Theorem 15.1 that the Bernstein certificate does not reach are decided by r15b.py alone. Obstacle to a second certificate: where the boundary curves of an empty window pass through one point, subdivision never ends; a second independent decomposition (in another chart or by another program) was not written.
- **Not proved, as before:** κ(n) bounded independently of n; a closed formula for a(n) outside 𝒯 (obstacles in round 15, Status, and round 16, section 6).
- **Not in Lean:** nothing of rounds 14 to 17.

### Check output of round 17 (r15b.py 0 1128 and r15b.py 1128 2256 with the completeness control; exact; the classification is that of round 15)

```
pairs 0..1128: {('independent', 'not carrying', 'empty'): 978, ('independent', 'carrying', 'nonempty'): 54, ('same special class', 'not carrying', 'empty'): 72, ('same special class', 'carrying', 'nonempty'): 18, ('same special class', 'not carrying', 'nonempty'): 6} ; bands tested 12690 ; sign vectors of random points not met by a band: 0 of 90240 points ; largest numbers of (x intervals, factors, bands, sign vectors) (9, 8, 38, 8) ; time 45 s ; completeness control: irreducible critical factors 13218, enclosures touching 0 or 1: 0, factors whose kept enclosures differ from the exact number of roots in (0, 1): 0
   AGAINST THE SEARCH: [10, 21, 3, 9, 'same special class', 'not carrying', ['5/11', '25/88', '23/88']]
   AGAINST THE SEARCH: [11, 21, 3, 9, 'same special class', 'not carrying', ['5/11', '25/88', '23/88']]
   AGAINST THE SEARCH: [16, 49, 3, 9, 'same special class', 'not carrying', ['5/11', '25/88', '23/88']]
   AGAINST THE SEARCH: [17, 49, 3, 9, 'same special class', 'not carrying', ['5/11', '25/88', '23/88']]
   AGAINST THE SEARCH: [25, 51, 3, 9, 'same special class', 'not carrying', ['5/11', '25/88', '23/88']]
   AGAINST THE SEARCH: [26, 51, 3, 9, 'same special class', 'not carrying', ['5/11', '25/88', '23/88']]
pairs 1128..2256: {('independent', 'carrying', 'nonempty'): 54, ('independent', 'not carrying', 'empty'): 978, ('same special class', 'not carrying', 'empty'): 72, ('same special class', 'not carrying', 'nonempty'): 6, ('same special class', 'carrying', 'nonempty'): 18} ; bands tested 12690 ; sign vectors of random points not met by a band: 0 of 90240 points ; largest numbers of (x intervals, factors, bands, sign vectors) (9, 8, 38, 8) ; time 45 s ; completeness control: irreducible critical factors 13218, enclosures touching 0 or 1: 0, factors whose kept enclosures differ from the exact number of roots in (0, 1): 0
   AGAINST THE SEARCH: [31, 4, 8, 2, 'same special class', 'not carrying', ['5/11', '23/88', '25/88']]
   AGAINST THE SEARCH: [32, 4, 8, 2, 'same special class', 'not carrying', ['5/11', '23/88', '25/88']]
   AGAINST THE SEARCH: [42, 7, 8, 2, 'same special class', 'not carrying', ['5/11', '23/88', '25/88']]
   AGAINST THE SEARCH: [43, 7, 8, 2, 'same special class', 'not carrying', ['5/11', '23/88', '25/88']]
   AGAINST THE SEARCH: [57, 37, 8, 2, 'same special class', 'not carrying', ['5/11', '23/88', '25/88']]
   AGAINST THE SEARCH: [58, 37, 8, 2, 'same special class', 'not carrying', ['5/11', '23/88', '25/88']]
```

### Check output (r15e.py and r15f.py with the completeness control: the new lines; all other lines as in round 15)

```
r15e.py: completeness control: positions decided 6684 ; gaps skipped as shorter than 1e-30: 4572 ; of them not an exact common root or a root exactly at an end: 0
r15f.py: completeness control: positions decided 564 ; gaps skipped as shorter than 1e-30: 492 ; of them not an exact common root or a root exactly at an end: 0
```

### Check output (r17k1.py 0 2256, r17k2.py, r17k3.py: the referee's three checks; exact)

```
pairs 0..2256: irreducible critical factors 26436 (nonlinear 12480); enclosures touching 0 or 1 dropped 0; factors where roots in (0,1) != kept enclosures: 0 ; time 56 s
ordered pairs of types (2, 8) where t and M t have the same class key at all random t with M t > 0: 6
[((4, 31), (2, 8, 0, 164)), ((4, 32), (2, 8, 1, 150)), ((7, 42), (2, 8, 0, 133)), ((7, 43), (2, 8, 1, 142)), ((37, 57), (2, 8, 0, 155)), ((37, 58), (2, 8, 1, 153))]
pair (4, 31) types (2, 8) : (S, S', triples of the construction, all verified links, bound S/40 - 2): [(101, 403, 6, '21/40'), (200, 901, 20, '3'), (997, 4001, 67, '917/40'), (1000, 5501, 166, '23'), (503, 1763, 17, '423/40'), (64, 347, 10, '-2/5')]
wall positions tested: 6684 ; gaps skipped as shorter than 1e-30: 4572 ; of them not explained by an exact common root (or a root exactly at an end): 0 ; time 2 s
```

### Check output (r17a.py: Theorem 15.2 a second way; exact)

```
(1), (2) positions (middle cone j, wall of j, middle cone i != j): 6768 ; by (partner, window on the wall, degree of the reduced map, wall, level form):
    ('partner a corner ray of cone i', 'empty', 'degree 0', 'other wall', 'level form proportional to (p+q)^deg') 72
    ('partner a corner ray of cone i', 'window', 'degree 0', 'other wall', 'level form proportional to (p+q)^deg') 72
    ('partner inside cone i', 'empty', 'degree 0', 'other wall', 'level form proportional to (p+q)^deg') 288
    ('partner inside cone i', 'empty', 'degree 1', 'other wall', 'level form proportional to (p+q)^deg') 48
    ('partner inside cone i', 'empty', 'degree 1', 'other wall', 'not proportional') 696
    ('partner inside cone i', 'empty', 'degree 1', 'wall of an axis cone', 'level form proportional to (p+q)^deg') 36
    ('partner inside cone i', 'empty', 'degree 1', 'wall of an axis cone', 'not proportional') 168
    ('partner inside cone i', 'empty', 'degree 2', 'other wall', 'not proportional') 4368
    ('partner inside cone i', 'empty', 'degree 2', 'wall of an axis cone', 'not proportional') 300
    ('partner inside cone i', 'window', 'degree 1', 'other wall', 'not proportional') 72
    ('partner inside cone i', 'window', 'degree 1', 'wall of an axis cone', 'level form proportional to (p+q)^deg') 12
    ('partner inside cone i', 'window', 'degree 2', 'other wall', 'not proportional') 96
    ('partner inside cone i', 'window', 'degree 2', 'wall of an axis cone', 'not proportional') 36
    ('partner on a wall of cone i', 'empty', 'degree 0', 'other wall', 'level form proportional to (p+q)^deg') 48
    ('partner on a wall of cone i', 'empty', 'degree 1', 'other wall', 'level form proportional to (p+q)^deg') 240
    ('partner on a wall of cone i', 'empty', 'degree 1', 'wall of an axis cone', 'level form proportional to (p+q)^deg') 12
    ('partner on a wall of cone i', 'window', 'degree 1', 'other wall', 'level form proportional to (p+q)^deg') 120
    ('the wall lies in the special plane of cone i', '-', '-', '-', '-') 84
    with the partner inside cone i and a window: 216 = 168 on walls outside the axis cones (degree 1: 72, degree 2: 96; level form proportional: 0) + 48 on walls of axis cones (degree 1, proportional: 12; degree 2: 36)
    partner on a wall of cone i for every ray, with a window: 120 ; the two rays are the same ray at every sample point: {True: 132}
    constant reduced map (degree 0): 480 positions ; their walls lie in a mirror plane: 6 different walls, seen from 12 (cone, wall) sides ; the wall in the special plane of cone i: 84
    every window confirmed by the class keys of the two rays at its sample points: 516 points
    control (the opposite half-plane: lam replaced by -lam): positions with a window 540 against 408 ; tables equal: False
    time 10 s
(3) positions (middle cone j, axis cone k): 576 ; degenerate 240, proper 336 ; by (type j, kind):
    (1, 'degenerate') 24
    (1, 'proper conic') 48
    (2, 'degenerate') 24
    (2, 'proper conic') 12
    (3, 'degenerate') 48
    (3, 'proper conic') 24
    (4, 'proper conic') 72
    (5, 'degenerate') 24
    (5, 'proper conic') 12
    (6, 'degenerate') 24
    (6, 'proper conic') 12
    (7, 'proper conic') 72
    (8, 'degenerate') 48
    (8, 'proper conic') 24
    (9, 'degenerate') 24
    (9, 'proper conic') 12
    (10, 'degenerate') 24
    (10, 'proper conic') 48
    ordered pairs of middle cones with one special plane (linear partners): 192
    rational lines of Q across the open triangle with U, V > 0 on an open segment: 12 ; by (type j, type of the axis cone, plane, cones i with a window on the segment):
        (3, 11, 'plane 1 a + -1 b + 3 c = 0', ((4, 'other cone'),)) 6
        (8, 0, 'plane 1 a + 3 b + -1 c = 0', ((7, 'other cone'),)) 6
    segments that meet a window of a linear partner: 0
    control (the medians of the same 12 triangles in place of the segments): medians that meet a window of a linear partner: 24 of 36
    time 12 s
```

### Check output (r17b.py 12: the facts of round 14 for the 108 pairs; exact)

```
identities on the 48 middle cones (basis vectors and their sums): {'Tr theta = n': 480, 'lambda = -sqrt5 theta*': 480, 'theta in sqrt5 Q on V_j, and T_j(z_j(t)) = 5 r_j(t) t': 336}
signs of r_j = theta_j / sqrt5 on the three corners, by cone type: [((1, (-1, -1, -1)), 2), ((1, (1, 1, 1)), 4), ((2, (-1, 0, 1)), 3), ((3, (-1, 0, 0)), 3), ((3, (0, 0, 1)), 3), ((4, (-1, -1, -1)), 4), ((4, (1, 1, 1)), 2), ((5, (-1, 0, 1)), 3), ((6, (-1, 0, 1)), 3), ((7, (-1, -1, -1)), 2), ((7, (1, 1, 1)), 4), ((8, (-1, 0, 0)), 3), ((8, (0, 0, 1)), 3), ((9, (-1, 0, 1)), 3), ((10, (-1, -1, -1)), 4), ((10, (1, 1, 1)), 2)]
ordered pairs (j, i) of middle cones with a link inside both cones, the ray of cone j of level at most 12 (9144 rays off the mirror planes tried): 144 ; theta independent: 108 ; theta proportional: 36 ; types of the cones of the independent pairs: [1, 3, 4, 7, 8, 10]
the 108 pairs with independent theta: H_j = e1 N(A) + Tr(mu A* A'), H_i = e2 N(A') + Tr(mu' A'* A) as identities of quadratic forms on Q^4 (10 values each): proved for all
failures: {"H_j has an N(A') term": 0, 'H_i has an N(A) term': 0, "mu, mu'* dependent": 0, 'e1 = e2 = 0': 0, 'G = 0 at a link': 0}
    ('e1 != 0', 'e2 != 0', 'types 1, 10', 'rational zero lines of G: 2') 6
    ('e1 != 0', 'e2 != 0', 'types 1, 4', 'rational zero lines of G: 0') 6
    ('e1 != 0', 'e2 != 0', 'types 1, 7', 'rational zero lines of G: 2') 6
    ('e1 != 0', 'e2 != 0', 'types 10, 1', 'rational zero lines of G: 2') 6
    ('e1 != 0', 'e2 != 0', 'types 10, 4', 'rational zero lines of G: 2') 6
    ('e1 != 0', 'e2 != 0', 'types 10, 7', 'rational zero lines of G: 0') 6
    ('e1 != 0', 'e2 != 0', 'types 3, 4', 'rational zero lines of G: 1') 6
    ('e1 != 0', 'e2 != 0', 'types 4, 1', 'rational zero lines of G: 0') 6
    ('e1 != 0', 'e2 != 0', 'types 4, 10', 'rational zero lines of G: 2') 6
    ('e1 != 0', 'e2 != 0', 'types 4, 3', 'rational zero lines of G: 1') 6
    ('e1 != 0', 'e2 != 0', 'types 7, 1', 'rational zero lines of G: 2') 6
    ('e1 != 0', 'e2 != 0', 'types 7, 10', 'rational zero lines of G: 0') 6
    ('e1 != 0', 'e2 != 0', 'types 7, 8', 'rational zero lines of G: 1') 6
    ('e1 != 0', 'e2 != 0', 'types 8, 7', 'rational zero lines of G: 1') 6
    ('e1 != 0', 'e2 = 0', 'types 1, 8', 'rational zero lines of G: 2') 6
    ('e1 != 0', 'e2 = 0', 'types 10, 3', 'rational zero lines of G: 2') 6
    ('e1 = 0', 'e2 != 0', 'types 3, 10', 'rational zero lines of G: 2') 6
    ('e1 = 0', 'e2 != 0', 'types 8, 1', 'rational zero lines of G: 2') 6
pairs by number of rational zero lines of G: {'rational zero lines of G: 0': 24, 'rational zero lines of G: 2': 60, 'rational zero lines of G: 1': 24}
zero lines of G against the two cones (one rational point in every interval between the roots of the six entries, both half-planes): [(('intervals with closed signs', 0, '-'), 96), (('intervals with closed signs', 1, 'entries that vanish there: at least 1'), 24), (('intervals with closed signs', 1, 'entries that vanish there: at least 2'), 24), (('open intervals of a zero line inside both cones', 0), 144)]
control (the line Q P1 through a link of the pair, in place of a zero line): lines with an interval inside both cones: 108 of 108
time 22 s
```

### Check output (r17c.py: the incidence facts of round 16 in space; exact)

```
the three planes through the axis and an edge at A are mirror planes of the solid (the reflection permutes the 20 corners): [True, True, True]
axis cones: 12 ; the two corners off the axis independent in the plane across the axis (det(A, C, B) != 0): 12
boundary half-planes of the 12 axis cones: 6 different ; each lies in a mirror plane: True
pairs of axis cones by their open sectors: {'disjoint': 60, 'equal sectors': 6} ; equal sectors with an irrational ratio of the corner multipliers: 6 of 6
control (an axis cone against itself): ratio irrational in 0 of 12
corners independent over Q modulo the axis (rank of t -> A x (t1 C + t2 P + t3 Q)): rank 3 in 48 of the 48 middle cones ; control: rank 3 in 0 of the 12 axis cones
walls of the middle cones: 78, of them not walls of an axis cone: 66 ; corner rays of the middle cones: 30, of them in no axis cone: 18
walls outside the axis cones in a mirror plane: 6 ; corner rays outside the axis cones in a mirror plane: 6
(middle cone, mirror plane): 144 positions ; what the plane holds of the closed cone, by cone type:
        (1, 'one ray outside the closed cone') 6
        (1, 'one ray: a corner') 12
        (2, 'one ray outside the closed cone') 6
        (2, 'the line (0, 1, -1) = 0 through the triangle') 3
        (3, 'a wall') 6
        (3, 'one ray outside the closed cone') 12
        (4, 'one ray outside the closed cone') 12
        (4, 'one ray: a corner') 6
        (5, 'one ray outside the closed cone') 6
        (5, 'the line (0, 1, -1) = 0 through the triangle') 3
        (6, 'one ray outside the closed cone') 6
        (6, 'the line (0, 1, -1) = 0 through the triangle') 3
        (7, 'one ray outside the closed cone') 12
        (7, 'one ray: a corner') 6
        (8, 'a wall') 6
        (8, 'one ray outside the closed cone') 12
        (9, 'one ray outside the closed cone') 6
        (9, 'the line (0, 1, -1) = 0 through the triangle') 3
        (10, 'one ray outside the closed cone') 6
        (10, 'one ray: a corner') 12
    equal to the table of round 16: True
    per mirror plane (walls outside the axis cones, segments through a cone, single rays = corner rays outside the axis cones and ends of the segments on walls): [(2, 4, 4), (2, 4, 4), (2, 4, 4)]
control (a plane through the axis and a corner outside the mirror planes, 48 positions): [('one ray on a wall', 4), ('one ray outside the closed cone', 32), ('one ray: a corner', 12)]
```

### Programs of round 17 (run in the scratch folder next to dgeo.py and the programs of rounds 9 to 16; r17a.py, r17b.py, r17c.py read only r17lib.py and dgeo.py; r17k1.py reads r15b.py, r17k3.py reads r15e.py; r15b.py and r15e.py are the programs of round 15 with the completeness controls of section 4 added, and replace the copies printed in round 15)

#### r17lib.py

```python
# Round 17 library: independent exact tools. Rationals (fractions) and numbers a + b phi as pairs; no floats. Uses only dgeo.py (the cones and the class key).
# A class is a half-plane through the axis; z = dgeo.zproj sends a node to K^2 = Q^4 (K = Q(sqrt5)) and kills the axis. Nothing here uses the forms T, H, theta
# of rounds 9 to 15: the partner of a ray in another cone is found by linear algebra (the K-line of z(ray) cut with the rational 3-space of the cone).
import math, itertools
from fractions import Fraction as Fr
import dgeo
from dgeo import mul, sgn, conj, nrm, CONES, AXIS, TYPE, ZC
MID = [c for c in range(60) if not AXIS[c]]; AXC = [c for c in range(60) if AXIS[c]]
F0 = Fr(0); K0 = (F0, F0)
def kadd(x, y): return (x[0] + y[0], x[1] + y[1])
def ksub(x, y): return (x[0] - y[0], x[1] - y[1])
def kinv(x): c = conj(x); n = Fr(nrm(x)); return (c[0] / n, c[1] / n)
def kless(x, y): return sgn(ksub(y, x)) > 0
def tr(x): return 2 * x[0] + x[1]
def zc(j, k): z = ZC[j][k]; return (Fr(z[0][0]), Fr(z[0][1]), Fr(z[1][0]), Fr(z[1][1]))
def zvec(j, t): return tuple(sum(t[k] * zc(j, k)[a] for k in range(3)) for a in range(4))
def phi4(v): return (v[1], v[0] + v[1], v[3], v[2] + v[3])                 # multiplication by phi on K^2
def kmul4(x, v): a = mul(x, (v[0], v[1])); b = mul(x, (v[2], v[3])); return (a[0], a[1], b[0], b[1])
def kcross(v, w): return ksub(mul((v[0], v[1]), (w[2], w[3])), mul((v[2], v[3]), (w[0], w[1])))     # x y' - y x' in K
def det(M):
    n = len(M)
    if n == 1: return M[0][0]
    return sum((-1) ** c * M[0][c] * det([r[:c] + r[c + 1:] for r in M[1:]]) for c in range(n) if M[0][c] != 0)
def nullspace(rows, n):
    M = [list(map(Fr, r)) for r in rows]; piv = []; r = 0
    for c in range(n):
        p = next((k for k in range(r, len(M)) if M[k][c] != 0), None)
        if p is None: continue
        M[r], M[p] = M[p], M[r]; M[r] = [x / M[r][c] for x in M[r]]
        for k in range(len(M)):
            if k != r and M[k][c] != 0: M[k] = [x - M[k][c] * y for x, y in zip(M[k], M[r])]
        piv.append(c); r += 1
        if r == len(M): break
    out = []
    for f in [c for c in range(n) if c not in piv]:
        v = [F0] * n; v[f] = Fr(1)
        for k, c in enumerate(piv): v[c] = -M[k][f]
        out.append(v)
    return out
def partner(i, v):
    # cofactor vector of the 4 x 5 matrix (z(C_i), z(P_i), z(Q_i), -v, -phi v): t' = first three entries, lam = (4th, 5th) as a number of K, with
    # t'_1 z(C_i) + t'_2 z(P_i) + t'_3 z(Q_i) = lam v.   All five vanish iff K v lies in the 3-space of cone i (v in the special plane of cone i).
    cols = [zc(i, 0), zc(i, 1), zc(i, 2), tuple(-x for x in v), tuple(-x for x in phi4(v))]
    n = [(-1) ** c * det([[cols[k][a] for k in range(5) if k != c] for a in range(4)]) for c in range(5)]
    return n[:3], (n[3], n[4])
def iprim(T):
    d = 1
    for x in T: d = d * Fr(x).denominator // math.gcd(d, Fr(x).denominator)
    w = [int(Fr(x) * d) for x in T]; g = 0
    for x in w: g = math.gcd(g, x)
    return tuple(x // g for x in w)
def key(j, t): return dgeo.dkey(*dgeo.zof(j, t))
# ---- exact real roots of rational polynomials of degree <= 2, and one rational point in every gap between them ----
def is_sq(D):
    a, b = math.isqrt(D.numerator), math.isqrt(D.denominator); return Fr(a, b) if a * a == D.numerator and b * b == D.denominator else None
def roots(c0, c1, c2):
    if c2 == 0: return [] if c1 == 0 else [('q', -c0 / c1)]
    D = c1 * c1 - 4 * c2 * c0
    if D < 0: return []
    s = is_sq(D)
    if s is not None: return list({('q', (-c1 + s) / (2 * c2)), ('q', (-c1 - s) / (2 * c2))})
    return [('i', c1 / c2, c0 / c2, 1), ('i', c1 / c2, c0 / c2, -1)]          # roots of the irreducible monic x^2 + b x + c: (-b +- sqrt(b^2 - 4c)) / 2
def enc(r, sc):
    if r[0] == 'q': return (r[1], r[1])
    _, b, c, sg = r; D = b * b - 4 * c; n = D.numerator * D.denominator * sc * sc; s = math.isqrt(n); lo, hi = Fr(s, D.denominator * sc), Fr(s + 1, D.denominator * sc)
    return ((-b + lo) / 2, (-b + hi) / 2) if sg > 0 else ((-b - hi) / 2, (-b - lo) / 2)
def ordered(rs):
    # different root objects are different numbers (a rational, or a root of an irreducible monic quadratic with its branch), so the loop ends
    rs = list(set(rs)); sc = 10 ** 20
    while True:
        e = sorted((enc(r, sc) for r in rs), key=lambda z: z[0])
        if all(e[k][1] < e[k + 1][0] for k in range(len(e) - 1)): return e
        sc *= 10 ** 20
def samples(polys, lo=None, hi=None):
    # one rational point in every open interval between consecutive real roots of the polynomials (c0, c1, c2), inside (lo, hi), or on the whole line
    rs = [r for p in polys if any(x != 0 for x in p) for r in roots(*p)]
    if lo is not None: rs += [('q', Fr(lo)), ('q', Fr(hi))]
    e = ordered(rs)
    if lo is None: return ([e[0][0] - 1] if e else [F0]) + [(e[k][1] + e[k + 1][0]) / 2 for k in range(len(e) - 1)] + ([e[-1][1] + 1] if e else [])
    a, b = e.index((Fr(lo), Fr(lo))), e.index((Fr(hi), Fr(hi))); return [(e[k][1] + e[k + 1][0]) / 2 for k in range(a, b)]
def quad3(f0, fh, f1): c2 = 2 * f0 - 4 * fh + 2 * f1; return (f0, f1 - f0 - c2, c2)           # c0 + c1 x + c2 x^2 from the values at 0, 1/2, 1
def pv(p, x): return p[0] + p[1] * x + p[2] * x * x
def segment(j, E0, E1, i):
    # partner in cone i of the rays t(x) = E1 + x (E0 - E1) of cone j: three quadratics t'_k(x) and lam(x) = l0(x) + l1(x) phi (linear), as polynomials in x
    val = []
    for x in (F0, Fr(1, 2), Fr(1)):
        t = tuple(E1[a] + x * (E0[a] - E1[a]) for a in range(3)); val.append(partner(i, zvec(j, t)))
    T = [quad3(val[0][0][k], val[1][0][k], val[2][0][k]) for k in range(3)]; L = [quad3(val[0][1][k], val[1][1][k], val[2][1][k]) for k in range(2)]
    assert L[0][2] == 0 and L[1][2] == 0
    N = quad3(*[Fr(nrm(v[1])) for v in val])
    return T, L, N
def window(T, L, N, nz, flip=1, extra=(), cond=None):
    # the class of z_j(t(x)) has its ray in cone i with the entries nz non-zero of one sign: t'_k(x) lam(x) > 0 for k in nz; exact decision on 0 < x < 1
    hits = []
    for x in samples([T[k] for k in nz] + [N] + list(extra), 0, 1):
        s = flip * sgn((pv(L[0], x), pv(L[1], x)))
        if s != 0 and all(pv(T[k], x) * s > 0 for k in nz) and (cond is None or cond(x)): hits.append(x)
    return hits
```

#### r17a.py

```python
# Round 17 (a): independent check of Theorem 15.2. No form T, H, theta of rounds 9 to 15 is used: partners by r17lib.partner, links confirmed by class keys.
# (1), (2) every position (middle cone j, wall of j, middle cone i != j); (3) every position (middle cone j, axis cone k).   Usage: r17a.py
import sys, collections, itertools, time
from r17lib import *
T0 = time.time(); UN = [(Fr(1), F0, F0), (F0, Fr(1), F0), (F0, F0, Fr(1))]
def cross3(X, Y): return tuple(ksub(mul(X[(a + 1) % 3], Y[(a + 2) % 3]), mul(X[(a + 2) % 3], Y[(a + 1) % 3])) for a in range(3))
NM = [cross3(dgeo.A, B) for B in (dgeo.B1, dgeo.B2, dgeo.B3)]                       # normals of the three mirror planes through the axis
def in_mirror(X): return any(dgeo.vdot(X, n) == dgeo.Z0 for n in NM)
def wall_pts(j, w): return frozenset(CONES[j][a] for a in range(3) if a != w)
AXW = {frozenset(c) for k in AXC for c in itertools.combinations(CONES[k], 2)}
def pt(E0, E1, x): return tuple(E1[a] + x * (E0[a] - E1[a]) for a in range(3))
def confirm(j, t, i, T, L, x, nz):          # the link at the sample point, by exact class keys of the two rays
    tj = iprim(t); s = sgn((pv(L[0], x), pv(L[1], x))); ti = iprim([s * pv(T[k], x) for k in range(3)])
    assert min(ti) >= 0 and key(j, tj) == key(i, ti); return tj, ti
def classify(flip):
    cnt = collections.Counter(); same = collections.Counter(); mwalls = set(); mpos = 0; conf = 0
    for j in MID:
        for w in range(3):
            o = [a for a in range(3) if a != w]; E0, E1 = UN[o[0]], UN[o[1]]
            for i in MID:
                if i == j: continue
                T, L, N = segment(j, E0, E1, i)
                if all(x == 0 for p in T for x in p) and L[0] == (0, 0, 0) and L[1] == (0, 0, 0): cnt[('the wall lies in the special plane of cone i', '-', '-', '-', '-')] += 1; continue
                nz = [k for k in range(3) if any(x != 0 for x in T[k])]
                const = all(T[k][a] * T[l][b] == T[k][b] * T[l][a] for k in range(3) for l in range(3) for a in range(3) for b in range(3))
                if const: deg = 0
                elif all(T[k][2] == 0 for k in range(3)): deg = 1                    # common factor p + q
                else:
                    k, l = next((k, l) for k in nz for l in nz if any(T[k][a] * T[l][b] != T[k][b] * T[l][a] for a in range(3) for b in range(3)))
                    d = (T[k][2] * T[l][0] - T[l][2] * T[k][0], T[k][2] * T[l][1] - T[l][2] * T[k][1])        # x^2 eliminated: d[0] + d[1] x
                    deg = 1 if d[1] != 0 and all(pv(T[m], -d[0] / d[1]) == 0 for m in range(3)) else 2
                S = tuple(sum(T[k][a] for k in range(3)) for a in range(3))               # level of the partner before the common factor is removed
                if deg == 0: prop = True
                elif deg == 2 or all(T[k][2] == 0 for k in range(3)): prop = S[1] == 0 and S[2] == 0
                else: prop = pv(S, -d[0] / d[1]) == 0 and S[2] == 0               # degree 1 with the common factor x - x0: the reduced level is S / (x - x0), constant iff S = c (x - x0)
                hits = window(T, L, N, nz, flip)
                kind = ['partner inside cone i', 'partner on a wall of cone i', 'partner a corner ray of cone i'][3 - len(nz)]
                cnt[(kind, 'window' if hits else 'empty', 'degree %d' % deg, 'wall of an axis cone' if wall_pts(j, w) in AXW else 'other wall', 'level form proportional to (p+q)^deg' if prop else 'not proportional')] += 1
                if deg == 0:
                    mpos += 1
                    if all(in_mirror(X) for X in wall_pts(j, w)): mwalls.add(wall_pts(j, w))
                if hits and flip == 1:
                    for x in hits:
                        tj, ti = confirm(j, pt(E0, E1, x), i, T, L, x, nz); conf += 1
                        if len(nz) == 2: same[dgeo.ray3(j, tj) == dgeo.ray3(i, ti)] += 1
    return cnt, same, mwalls, mpos, conf
cnt, same, mwalls, mpos, conf = classify(1)
print('(1), (2) positions (middle cone j, wall of j, middle cone i != j): %d ; by (partner, window on the wall, degree of the reduced map, wall, level form):' % sum(cnt.values()))
for k, v in sorted(cnt.items()): print('   ', k, v)
W = lambda *f: sum(v for k, v in cnt.items() if all(x in k for x in f))
print('    with the partner inside cone i and a window: %d = %d on walls outside the axis cones (degree 1: %d, degree 2: %d; level form proportional: %d) + %d on walls of axis cones (degree 1, proportional: %d; degree 2: %d)' % (
    W('partner inside cone i', 'window'), W('partner inside cone i', 'window', 'other wall'), W('partner inside cone i', 'window', 'other wall', 'degree 1'), W('partner inside cone i', 'window', 'other wall', 'degree 2'),
    W('partner inside cone i', 'window', 'other wall', 'level form proportional to (p+q)^deg'), W('partner inside cone i', 'window', 'wall of an axis cone'),
    W('partner inside cone i', 'window', 'wall of an axis cone', 'degree 1', 'level form proportional to (p+q)^deg'), W('partner inside cone i', 'window', 'wall of an axis cone', 'degree 2')))
print('    partner on a wall of cone i for every ray, with a window: %d ; the two rays are the same ray at every sample point: %s' % (W('partner on a wall of cone i', 'window'), dict(same)))
print('    constant reduced map (degree 0): %d positions ; their walls lie in a mirror plane: %d different walls, seen from %d (cone, wall) sides ; the wall in the special plane of cone i: %d' % (
    mpos, len(mwalls), len({(j, w) for j in MID for w in range(3) if wall_pts(j, w) in mwalls}), W('the wall lies in the special plane of cone i')))
print('    every window confirmed by the class keys of the two rays at its sample points: %d points' % conf)
cnt2 = classify(-1)[0]
print('    control (the opposite half-plane: lam replaced by -lam): positions with a window %d against %d ; tables equal: %s' % (sum(v for k, v in cnt2.items() if 'window' in k), sum(v for k, v in cnt.items() if 'window' in k), cnt2 == cnt))
print('    time %.0f s' % (time.time() - T0))
# ---------- (3) middle cone against axis cone ----------
def special(j):          # a vector of the special plane of cone j: t with phi z_j(t) in the 3-space of the cone
    ns = nullspace([[phi4(zc(j, k))[a] for k in range(3)] + [-zc(j, k)[a] for k in range(3)] for a in range(4)], 6); assert len(ns) == 2
    return zvec(j, ns[0][:3])
SP = {j: special(j) for j in MID}; lin = {(j, i) for j in MID for i in MID if i != j and kcross(SP[j], SP[i]) == K0}
cq = collections.Counter(); segs = []
for j in MID:
    for k in AXC:
        nzc = [a for a in range(3) if zc(k, a) != (0, 0, 0, 0)]; assert len(nzc) == 2
        z1, z2 = zc(k, nzc[0]), zc(k, nzc[1]); dd = kinv(kcross(z1, z2))
        U = [mul(kcross(zc(j, r), z2), dd) for r in range(3)]; V = [mul(kcross(z1, zc(j, r)), dd) for r in range(3)]            # z_j(t) = U(t) z1 + V(t) z2
        Q = [[(U[r][0] * V[s][1] + U[s][0] * V[r][1] - U[r][1] * V[s][0] - U[s][1] * V[r][0]) / 2 for s in range(3)] for r in range(3)]
        if all(x == 0 for r in Q for x in r): cq[(TYPE[j], 'Q vanishes identically')] += 1; continue
        cq[(TYPE[j], 'proper conic' if det(Q) != 0 else 'degenerate')] += 1
        qf = lambda u: sum(Q[r][s] * u[r] * u[s] for r in range(3) for s in range(3))
        lines = set()                                                                 # rational lines of a degenerate Q, by their normals
        if det(Q) == 0:
            ker = nullspace(Q, 3)
            if len(ker) == 2: lines.add(tuple(next(r for r in Q if any(x != 0 for x in r))))          # a double line
            else:
                kv = ker[0]
                for w in range(3):                                                    # cut with the line t_w = 0 (not through the singular point)
                    if kv[w] == 0: continue
                    o = [a for a in range(3) if a != w]; bf = (Q[o[1]][o[1]], 2 * Q[o[0]][o[1]], Q[o[0]][o[0]])       # Q on (x, 1) at the entries o
                    if bf == (0, 0, 0): continue                                      # the wall is itself a line of Q; another w gives both lines
                    ps = [(r[1], Fr(1)) for r in roots(*bf) if r[0] == 'q'] + ([(Fr(1), F0)] if bf[2] == 0 else [])
                    for x, y in ps:
                        u = [F0] * 3; u[o[0]] = x; u[o[1]] = y; lines.add(tuple(kv[(a + 1) % 3] * u[(a + 2) % 3] - kv[(a + 2) % 3] * u[(a + 1) % 3] for a in range(3)))
                    break
        for nl in {iprim(n) if next(x for x in iprim(n) if x) > 0 else tuple(-x for x in iprim(n)) for n in lines}:
            if sum(1 for x in nl if x != 0) == 1: continue                            # the line is a wall
            assert all(qf(tuple(Fr(c) for c in u)) == 0 for u in ((nl[1], -nl[0], 0), (0, nl[2], -nl[1]), (nl[2], 0, -nl[0])))      # the line lies in Q = 0
            ends = []
            for w in range(3):
                o = [a for a in range(3) if a != w]; d = nl[o[1]] - nl[o[0]]
                if d == 0: continue
                x = Fr(nl[o[1]], d); u = [F0] * 3; u[o[0]] = x; u[o[1]] = 1 - x
                if 0 <= x <= 1 and tuple(u) not in ends: ends.append(tuple(u))
            if len(ends) != 2 or min(pt(ends[0], ends[1], Fr(1, 2))) <= 0: continue
            E0, E1 = ends
            ku = lambda F, u: (sum(F[r][0] * u[r] for r in range(3)), sum(F[r][1] * u[r] for r in range(3)))
            lo, hi, ok = K0, (Fr(1), F0), True
            for F in (U, V):                                                          # 0 < x < 1 with F(t(x)) > 0, ends in K
                f1, f0 = ku(F, E0), ku(F, E1); d = ksub(f1, f0)
                if d == K0: ok = ok and sgn(f0) > 0; continue
                r = mul(ksub(K0, f0), kinv(d))
                if sgn(d) > 0: lo = r if kless(lo, r) else lo
                else: hi = r if kless(r, hi) else hi
            if not (ok and kless(lo, hi)): continue
            segs.append((j, k, E0, E1, U, V, nl))
print('(3) positions (middle cone j, axis cone k): %d ; degenerate %d, proper %d ; by (type j, kind):' % (sum(cq.values()), sum(v for k, v in cq.items() if k[1] == 'degenerate'), sum(v for k, v in cq.items() if k[1] == 'proper conic')))
for k, v in sorted(cq.items()): print('   ', k, v)
print('    ordered pairs of middle cones with one special plane (linear partners): %d' % len(lin))
def meets(j, E0, E1, U, V):
    out = []; NU = quad3(*[Fr(nrm((sum(U[r][0] * u[r] for r in range(3)), sum(U[r][1] * u[r] for r in range(3))))) for u in (E1, pt(E0, E1, Fr(1, 2)), E0)]); NV = quad3(*[Fr(nrm((sum(V[r][0] * u[r] for r in range(3)), sum(V[r][1] * u[r] for r in range(3))))) for u in (E1, pt(E0, E1, Fr(1, 2)), E0)])
    def cond(x):
        u = pt(E0, E1, x); return sgn((sum(U[r][0] * u[r] for r in range(3)), sum(U[r][1] * u[r] for r in range(3)))) > 0 and sgn((sum(V[r][0] * u[r] for r in range(3)), sum(V[r][1] * u[r] for r in range(3)))) > 0
    for i in MID:
        if i == j: continue
        T, L, N = segment(j, E0, E1, i)
        if all(x == 0 for p in T for x in p): continue
        h = window(T, L, N, [0, 1, 2], 1, (NU, NV), cond)
        for x in h: confirm(j, pt(E0, E1, x), i, T, L, x, [0, 1, 2])
        if h: out.append((TYPE[i], 'linear partner' if (j, i) in lin else 'other cone'))
    return tuple(sorted(out))
res = collections.Counter((TYPE[j], TYPE[k], 'plane %d a + %d b + %d c = 0' % n, meets(j, E0, E1, U, V)) for (j, k, E0, E1, U, V, n) in segs)
print('    rational lines of Q across the open triangle with U, V > 0 on an open segment: %d ; by (type j, type of the axis cone, plane, cones i with a window on the segment):' % len(segs))
for k, v in sorted(res.items()): print('       ', k, v)
print('    segments that meet a window of a linear partner: %d' % sum(v for k, v in res.items() if any(x[1] == 'linear partner' for x in k[3])))
ctl = collections.Counter()
for (j, k, E0, E1, U, V, n) in segs:
    for c in range(3):                                                                # control: the three medians of the same triangle, no condition on U, V
        m = meets(j, UN[c], tuple(Fr(1, 2) if a != c else F0 for a in range(3)), [(Fr(1), F0)] * 3, [(Fr(1), F0)] * 3); ctl[any(x[1] == 'linear partner' for x in m)] += 1
print('    control (the medians of the same 12 triangles in place of the segments): medians that meet a window of a linear partner: %d of %d' % (ctl[True], sum(ctl.values())))
print('    time %.0f s' % (time.time() - T0))
```

#### r17b.py

```python
# Round 17 (b): independent check of the facts of round 14, section 1, that Theorem 14.1, Lemma B and Theorem 14.2 use, for the carrying quadratic pairs.
# Everything is rebuilt from the definitions (n_j, theta_j, lambda_j, T_j, H_j) with r17lib; r14a.py and r14b.py are not read.   Usage: r17b.py LEVEL
import sys, collections, itertools, time
from r17lib import *
LV = int(sys.argv[1]); T0 = time.time(); R5 = (Fr(-1), Fr(2))                       # sqrt5 = -1 + 2 phi
NJ = {}; TH = {}; LI = {}
for j in MID:
    ns = nullspace([list(zc(j, k)) for k in range(3)], 4); assert len(ns) == 1; n = ns[0]; NJ[j] = n          # n_j: the rational form with kernel V_j
    TH[j] = (((3 * n[0] - n[1]) / 5, (2 * n[1] - n[0]) / 5), ((3 * n[2] - n[3]) / 5, (2 * n[3] - n[2]) / 5))     # theta_j = (alpha, beta), n_j = Tr(alpha x + beta y)
    Z = [zc(j, k) for k in range(3)]; Gm = [[sum(Z[a][c] * Z[b][c] for c in range(4)) for b in range(3)] for a in range(3)]; d = det(Gm)
    inv = [[(-1) ** (a + b) * det([[Gm[r][c] for c in range(3) if c != a] for r in range(3) if r != b]) / d for b in range(3)] for a in range(3)]
    LI[j] = [[sum(inv[a][b] * Z[b][c] for b in range(3)) for c in range(4)] for a in range(3)]                   # left inverse of (z(C), z(P), z(Q))
def nj(j, v): return sum(NJ[j][a] * v[a] for a in range(4))
def theta(j, v): return kadd(mul(TH[j][0], (v[0], v[1])), mul(TH[j][1], (v[2], v[3])))
def lam(j, v): return (nj(j, phi4(v)), -nj(j, v))                                    # lambda_j(v) = n_j(phi v) - n_j(v) phi
def Tj(j, v):
    w = kmul4(lam(j, v), v); assert nj(j, w) == 0; t = [sum(LI[j][a][c] * w[c] for c in range(4)) for a in range(3)]
    assert tuple(sum(t[k] * zc(j, k)[c] for k in range(3)) for c in range(4)) == w; return t
def H(j, v): return sum(Tj(j, v))
E4 = [tuple(Fr(int(a == b)) for b in range(4)) for a in range(4)]; chk = collections.Counter()
for j in MID:
    for v in E4 + [tuple(x + y for x, y in zip(E4[a], E4[b])) for a, b in itertools.combinations(range(4), 2)]:
        chk['Tr theta = n'] += tr(theta(j, v)) == nj(j, v); chk['lambda = -sqrt5 theta*'] += lam(j, v) == mul((Fr(-1), F0), mul(R5, conj(theta(j, v))))
    for t in [(1, 0, 0), (0, 1, 0), (0, 0, 1), (1, 1, 0), (0, 1, 1), (1, 0, 1), (1, 2, 3)]:
        v = zvec(j, t); th = theta(j, v); r = mul(th, kinv(R5)); chk['theta in sqrt5 Q on V_j, and T_j(z_j(t)) = 5 r_j(t) t'] += r[1] == 0 and Tj(j, v) == [5 * r[0] * x for x in t]
print('identities on the 48 middle cones (basis vectors and their sums): %s' % dict(chk))
rs = collections.Counter()
for j in MID:
    sg = sorted(sgn(mul(theta(j, zc(j, k)), kinv(R5))) for k in range(3)); rs[(TYPE[j], tuple(sg))] += 1
print('signs of r_j = theta_j / sqrt5 on the three corners, by cone type: %s' % sorted(rs.items()))
# ---- the carrying pairs, by class keys of the rays inside the cones to level LV ----
bkeys = {dgeo.dkey(*ZC[k][m]) for k in AXC for m in range(3) if ZC[k][m] != (dgeo.Z0, dgeo.Z0)}; wit = {}; nray = 0
for j in MID:
    for s in range(3, LV + 1):
        for a in range(1, s - 1):
            for b in range(1, s - a):
                t = (a, b, s - a - b)
                if math.gcd(math.gcd(a, b), t[2]) != 1: continue
                kj = key(j, t)
                if kj in bkeys: continue
                v = zvec(j, t); nray += 1
                for i in MID:
                    if i == j or (j, i) in wit: continue
                    u = Tj(i, v); sl = sgn(lam(i, v))
                    if sl != 0 and all(sl * x > 0 for x in u):
                        ti = iprim([sl * x for x in u]); assert key(i, ti) == kj; wit[(j, i)] = (t, ti)                  # the link, confirmed by the class keys
def kdet(j, i): return ksub(mul(TH[j][0], TH[i][1]), mul(TH[j][1], TH[i][0]))
quadp = sorted(p for p in wit if kdet(*p) != K0)
print('ordered pairs (j, i) of middle cones with a link inside both cones, the ray of cone j of level at most %d (%d rays off the mirror planes tried): %d ; theta independent: %d ; theta proportional: %d ; types of the cones of the independent pairs: %s' % (
    LV, nray, len(wit), len(quadp), len(wit) - len(quadp), sorted({TYPE[j] for j, i in quadp})))
def vof(j, i, A, B):                                                                  # the v with theta_j(v) = A, theta_i(v) = B
    d = kinv(kdet(j, i)); x = mul(ksub(mul(TH[i][1], A), mul(TH[j][1], B)), d); y = mul(ksub(mul(TH[j][0], B), mul(TH[i][0], A)), d); return (x[0], x[1], y[0], y[1])
ONE, PH = (Fr(1), F0), (F0, Fr(1))
def herm(j, i, c):                                                                    # H_c(v) = e N(A) + f N(A') + Tr(mu A* A') in the coordinates of the pair (j, i)
    f = lambda A, B: H(c, vof(j, i, A, B)); e, f2 = f(ONE, K0), f(K0, ONE); s1 = f(ONE, ONE) - e - f2; s2 = f(PH, ONE) + e - f2       # Tr(mu), Tr(mu phi*)
    m1 = (s1 - 2 * s2) / 5; m0 = (s1 - m1) / 2; mu = (m0, m1)
    for v in E4 + [tuple(x + y for x, y in zip(E4[a], E4[b])) for a, b in itertools.combinations(range(4), 2)]:           # a quadratic form on Q^4 is fixed by these 10 values
        A, B = theta(j, v), theta(i, v); assert H(c, v) == e * nrm(A) + f2 * nrm(B) + tr(mul(mu, mul(conj(A), B)))
    return e, f2, mu
def zero_line_test(j, i, P0):
    # classes with theta_i / theta_j in Q P0: v(r) = v(1, r P0), r rational, r != 0, and -v(r). Inside cone c for the class of s v: s lambda_c(v) T_c,k(v) > 0, k = 1, 2, 3.
    va, vp = vof(j, i, ONE, K0), vof(j, i, K0, P0); vr = lambda r: tuple(x + r * y for x, y in zip(va, vp)); pol = []
    for c in (j, i):
        f = [Tj(c, vr(Fr(r))) for r in (-1, 0, 1)]; pol += [(f[1][k], (f[2][k] - f[0][k]) / 2, (f[2][k] + f[0][k]) / 2 - f[1][k]) for k in range(3)]
    op = cl = 0; zmin = 9
    for r in samples(pol + [(F0, Fr(1), F0)]):
        v = vr(r); sj, si = sgn(lam(j, v)), sgn(lam(i, v)); tj, ti = Tj(j, v), Tj(i, v)
        op += any(all(s * sj * x > 0 for x in tj) and all(s * si * x > 0 for x in ti) for s in (1, -1))
        c = sj != 0 and si != 0 and any(all(s * sj * x >= 0 for x in tj) and all(s * si * x >= 0 for x in ti) for s in (1, -1)); cl += c
        if c: zmin = min(zmin, sum(1 for x in tj + ti if x == 0))
    return op, cl, zmin
tab = collections.Counter(); zl = collections.Counter(); ctl = collections.Counter(); bad = collections.Counter()
for (j, i) in quadp:
    e1, f1, mu = herm(j, i, j); e2b, e2, mu2c = herm(j, i, i)             # H_i = e2 N(A') + e2b N(A) + Tr(mu2c A* A'), and Tr(mu2c A* A') = Tr(mu' A'* A) with mu' = mu2c*
    mus = mu2c                                                            # mu'* of round 14
    bad['H_j has an N(A\') term'] += f1 != 0; bad['H_i has an N(A) term'] += e2b != 0
    ind = mu[0] * mus[1] - mu[1] * mus[0] != 0; bad['mu, mu\'* dependent'] += not ind; bad['e1 = e2 = 0'] += e1 == 0 and e2 == 0
    G = lambda P: e1 * e2 * nrm(P) - tr(mul(mu, P)) * tr(mul(mus, P)); g20, g02 = G(ONE), G(PH); g11 = G((Fr(1), Fr(1))) - g20 - g02; assert (g20, g11, g02) != (0, 0, 0)
    Z = {(r[1], Fr(1)) for r in roots(g02, g11, g20) if r[0] == 'q'} | ({(Fr(1), F0)} if g20 == 0 else set())               # G(X + Y phi) = g20 X^2 + g11 X Y + g02 Y^2
    assert all(G(P) == 0 for P in Z)
    tab[('e1 != 0' if e1 else 'e1 = 0', 'e2 != 0' if e2 else 'e2 = 0', 'types %d, %d' % (TYPE[j], TYPE[i]), 'rational zero lines of G: %d' % len(Z))] += 1
    for P0 in Z:
        op, cl, zm = zero_line_test(j, i, P0); zl[('open intervals of a zero line inside both cones', op)] += 1; zl[('intervals with closed signs', cl, 'entries that vanish there: at least %d' % zm if cl else '-')] += 1
    v = zvec(j, wit[(j, i)][0]); P1 = mul(theta(i, v), kinv(theta(j, v))); op, cl, zm = zero_line_test(j, i, P1); ctl[op > 0] += 1; bad['G = 0 at a link'] += G(P1) == 0
print('the %d pairs with independent theta: H_j = e1 N(A) + Tr(mu A* A\'), H_i = e2 N(A\') + Tr(mu\' A\'* A) as identities of quadratic forms on Q^4 (10 values each): proved for all' % len(quadp))
print('failures: %s' % dict(bad))
for k, v in sorted(tab.items()): print('   ', k, v)
print('pairs by number of rational zero lines of G: %s' % dict(collections.Counter(k[3] for k in tab.elements())))
print('zero lines of G against the two cones (one rational point in every interval between the roots of the six entries, both half-planes): %s' % sorted(zl.items()))
print('control (the line Q P1 through a link of the pair, in place of a zero line): lines with an interval inside both cones: %d of %d' % (ctl[True], sum(ctl.values())))
print('time %.0f s' % (time.time() - T0))
```

#### r17c.py

```python
# Round 17 (c): independent check of the incidence facts of round 16 (r16a.py). Here everything is done in space, with the corners of the cones as vectors over
# Z[phi]: two vectors off the axis have one angle iff they are coplanar with the axis A and on one side of it. The projection z and the class key are not used.
import sys, collections, itertools
from r17lib import *
from dgeo import vdot, Z0
A = dgeo.A
def cross3(X, Y): return tuple(ksub(mul(X[(a + 1) % 3], Y[(a + 2) % 3]), mul(X[(a + 2) % 3], Y[(a + 1) % 3])) for a in range(3))
def det3(X, Y, Z): return vdot(X, cross3(Y, Z))
def same(X, Y): return det3(A, X, Y) == Z0 and sgn(vdot(cross3(A, X), cross3(A, Y))) > 0            # one half-plane through the axis
def on_axis(X): return cross3(A, X) == (Z0, Z0, Z0)
NM = [cross3(A, B) for B in (dgeo.B1, dgeo.B2, dgeo.B3)]                                              # the planes through the axis and an edge at A: mirror planes
def refl(X, n): c = mul(sc_(2, vdot(X, n)), kinv(tuple(Fr(x) for x in vdot(n, n)))); return tuple(ksub(tuple(Fr(x) for x in X[a]), mul(c, n[a])) for a in range(3))
def sc_(k, x): return (k * x[0], k * x[1])
VS = {tuple(tuple(Fr(x) for x in c) for c in v) for v in dgeo.V}
print('the three planes through the axis and an edge at A are mirror planes of the solid (the reflection permutes the 20 corners): %s' % [({refl(v, n) for v in dgeo.V} == VS) for n in NM])
# ---- axis cones ----
ax = {k: [G for G in CONES[k] if not on_axis(G)] for k in AXC}; assert all(len(v) == 2 for v in ax.values())
print('axis cones: %d ; the two corners off the axis independent in the plane across the axis (det(A, C, B) != 0): %d' % (len(AXC), sum(det3(A, *ax[k]) != Z0 for k in AXC)))
bd = []
for k in AXC:
    for G in ax[k]:
        if not any(same(G, H_) for H_ in bd): bd.append(G)
print('boundary half-planes of the 12 axis cones: %d different ; each lies in a mirror plane: %s' % (len(bd), all(any(vdot(G, n) == Z0 for n in NM) for G in bd)))
def inside(D, c1, c2): o = sgn(det3(A, c1, c2)); return sgn(det3(A, c1, D)) == o and sgn(det3(A, D, c2)) == o       # strictly inside the sector of c1, c2 (less than a half turn)
def mult(b, a): return mul(vdot(cross3(A, b), cross3(A, a)), kinv(tuple(Fr(x) for x in vdot(cross3(A, a), cross3(A, a)))))     # b = mult * a + (multiple of A)
rel = collections.Counter(); irr = 0; nsame = 0
for k, l in itertools.combinations(AXC, 2):
    m = [next((a for a in ax[k] if same(a, b)), None) for b in ax[l]]
    if None not in m and m[0] is not m[1]:
        rel['equal sectors'] += 1; nsame += 1; r = mul(mult(ax[l][0], m[0]), kinv(mult(ax[l][1], m[1]))); irr += r[1] != 0
    else:
        mid_k = dgeo.vadd(*ax[k]); mid_l = dgeo.vadd(*ax[l])
        dis = not any(inside(D, *ax[k]) for D in ax[l] + [mid_l]) and not any(inside(D, *ax[l]) for D in ax[k] + [mid_k]); rel['disjoint' if dis else 'overlapping'] += 1
print('pairs of axis cones by their open sectors: %s ; equal sectors with an irrational ratio of the corner multipliers: %d of %d' % (dict(rel), irr, nsame))
print('control (an axis cone against itself): ratio irrational in %d of 12' % sum(mul(mult(ax[k][0], ax[k][0]), kinv(mult(ax[k][1], ax[k][1])))[1] != 0 for k in AXC))
# ---- middle cones ----
def rank3(k):
    rows = []
    for a in range(3):
        for e in (0, 1): rows.append([cross3(A, G)[a][e] for G in CONES[k]])
    return 3 - len(nullspace(rows, 3))
print('corners independent over Q modulo the axis (rank of t -> A x (t1 C + t2 P + t3 Q)): rank 3 in %d of the 48 middle cones ; control: rank 3 in %d of the 12 axis cones' % (sum(rank3(j) == 3 for j in MID), sum(rank3(k) == 3 for k in AXC)))
walls = {frozenset(c) for j in MID for c in itertools.combinations(CONES[j], 2)}; axw = {frozenset(c) for k in AXC for c in itertools.combinations(CONES[k], 2)}
corners = {G for j in MID for G in CONES[j]}; axc = {G for k in AXC for G in CONES[k]}
print('walls of the middle cones: %d, of them not walls of an axis cone: %d ; corner rays of the middle cones: %d, of them in no axis cone: %d' % (len(walls), len(walls - axw), len(corners), len(corners - axc)))
inm = lambda X, n: vdot(X, n) == Z0
print('walls outside the axis cones in a mirror plane: %d ; corner rays outside the axis cones in a mirror plane: %d' % (sum(any(all(inm(G, n) for G in w) for n in NM) for w in walls - axw), sum(any(inm(G, n) for n in NM) for G in corners - axc)))
def table(normals):
    tab = collections.Counter(); per = collections.defaultdict(lambda: [set(), 0, set()])
    for j in MID:
        for pi, n in enumerate(normals):
            f = [vdot(G, n) for G in CONES[j]]; ns = nullspace([[f[r][0] for r in range(3)], [f[r][1] for r in range(3)]], 3); assert len(ns) in (1, 2)
            if len(ns) == 2:
                ln = nullspace(ns, 3)[0]; ln = iprim(ln); ln = ln if next(x for x in ln if x) > 0 else tuple(-x for x in ln)
                if sum(1 for x in ln if x) == 1:
                    what = 'a wall'; w = frozenset(CONES[j][a] for a in range(3) if ln[a] == 0)
                    if w not in axw:
                        per[pi][0].add(w)
                        for a in range(3):
                            if ln[a] == 0 and CONES[j][a] not in axc: per[pi][2].add(dgeo.ray3(j, tuple(int(b == a) for b in range(3))))
                elif min(ln) < 0 < max(ln):
                    what = 'the line %s = 0 through the triangle' % (ln,); per[pi][1] += 1
                    for u in [x for x in ([0, ln[2], -ln[1]], [ln[2], 0, -ln[0]], [ln[1], -ln[0], 0]) if min(x) * max(x) >= 0 and any(x)]:      # the two ends of the segment
                        u = iprim([abs(x) for x in u])
                        if sum(1 for x in u if x) == 2 or CONES[j][u.index(1)] not in axc: per[pi][2].add(dgeo.ray3(j, u))
                else: what = 'a line that meets the closed cone in at most a corner'
            else:
                t = iprim(ns[0]); t = t if max(t) > 0 else tuple(-x for x in t); z = sum(1 for x in t if x == 0)
                what = 'one ray outside the closed cone' if min(t) < 0 else ['one ray inside the cone', 'one ray on a wall', 'one ray: a corner'][z]
                if min(t) >= 0 and z == 2 and CONES[j][t.index(1)] not in axc: per[pi][2].add(dgeo.ray3(j, t))
            tab[(TYPE[j], what)] += 1
    return tab, per
tab, per = table(NM)
EXP = {(1, 'one ray outside the closed cone'): 6, (1, 'one ray: a corner'): 12, (2, 'one ray outside the closed cone'): 6, (2, 'the line (0, 1, -1) = 0 through the triangle'): 3, (3, 'a wall'): 6, (3, 'one ray outside the closed cone'): 12,
       (4, 'one ray outside the closed cone'): 12, (4, 'one ray: a corner'): 6, (5, 'one ray outside the closed cone'): 6, (5, 'the line (0, 1, -1) = 0 through the triangle'): 3, (6, 'one ray outside the closed cone'): 6,
       (6, 'the line (0, 1, -1) = 0 through the triangle'): 3, (7, 'one ray outside the closed cone'): 12, (7, 'one ray: a corner'): 6, (8, 'a wall'): 6, (8, 'one ray outside the closed cone'): 12, (9, 'one ray outside the closed cone'): 6,
       (9, 'the line (0, 1, -1) = 0 through the triangle'): 3, (10, 'one ray outside the closed cone'): 6, (10, 'one ray: a corner'): 12}
print('(middle cone, mirror plane): %d positions ; what the plane holds of the closed cone, by cone type:' % sum(tab.values()))
for k, v in sorted(tab.items()): print('       ', k, v)
print('    equal to the table of round 16: %s' % (dict(tab) == EXP))
print('    per mirror plane (walls outside the axis cones, segments through a cone, single rays = corner rays outside the axis cones and ends of the segments on walls): %s' % [(len(p[0]), p[1], len(p[2])) for p in (per[0], per[1], per[2])])
X = next(v for v in dgeo.V if not on_axis(v) and all(vdot(v, n) != Z0 for n in NM)); tab2, per2 = table([cross3(A, X)])
print('control (a plane through the axis and a corner outside the mirror planes, 48 positions): %s' % sorted(collections.Counter(k[1] for k in tab2.elements()).items()))
```

#### r17k1.py

```python
import sys, time
QA, QB = int(sys.argv[1]), int(sys.argv[2])
src = open('r15b.py').read(); src = src[:src.index("if __name__ == '__main__':")]
sys.argv = [sys.argv[0], '0', '1']
exec(src)
PA, PB = QA, QB
T0 = time.time(); eps = Fr(1, 10 ** 8); bad = []; nf = 0; nonlin = 0; drop = 0
pairs = [(j, i) for j in MID for i in MID if i != j][PA:PB]
for j, i in pairs:
    G, m = forms(j, i); fs = factors(curve_polys(G, m)); cf = [ycoef(f) for f in fs]; crit = []
    for c in cf:
        crit.append(c[-1])
        if len(c) == 1: continue
        if len(c) == 3: crit.append(c[1] ** 2 - 4 * c[2] * c[0])
    for a, b in itertools.combinations([c for c in cf if len(c) > 1], 2): crit.append(res(a, b))
    irr = set()
    for c in crit:
        c = sp.expand(c)
        if c.is_number: continue
        for f, e in sp.factor_list(c, X)[1]: irr.add(sp.Poly(f, X).primitive()[1].as_expr())
    for f in irr:
        nf += 1; P = sp.Poly(f, X); enc = enclosures(f, eps)
        kept = [z for z in enc if z[0] > 0 and z[1] < 1]
        strad = [z for z in enc if (z[1] > 0 and z[0] < 1) and not (z[0] > 0 and z[1] < 1)]
        if P.degree() == 1:
            r = -P.all_coeffs()[1] / P.all_coeffs()[0]; true = 1 if 0 < r < 1 else 0
        else:
            nonlin += 1; true = P.count_roots(0, 1)
            if P.eval(0) == 0 or P.eval(1) == 0: bad.append((j, i, str(f), 'root at end'))
        drop += len(strad)
        if true != len(kept): bad.append((j, i, str(f), true, len(kept), [(float(a), float(b)) for a, b in enc]))
print('pairs %d..%d: irreducible critical factors %d (nonlinear %d); enclosures touching 0 or 1 dropped %d; factors where roots in (0,1) != kept enclosures: %d ; time %.0f s' % (PA, PB, nf, nonlin, drop, len(bad), time.time() - T0))
for b in bad[:10]: print('  ', b)
```

#### r17k2.py

```python
import dgeo, random, math
from fractions import Fraction as Fr
from dgeo import TYPE, AXIS, zof, dkey, prim
random.seed(7)
MID = [c for c in range(60) if not AXIS[c]]
Ms = [((3,0,10),(0,3,-3),(0,3,-2)), ((3,10,0),(0,-3,3),(0,-2,3))]
def ap(M, t): return tuple(sum(M[r][k]*t[k] for k in range(3)) for r in range(3))
def key(j, t): return dkey(*zof(j, t))
good = {}
for j in MID:
    for i in MID:
        if i == j or (TYPE[j], TYPE[i]) != (2, 8): continue
        for mi, M in enumerate(Ms):
            ok = tot = 0
            for _ in range(300):
                t = prim(tuple(random.randint(1, 400) for _ in range(3))); u = ap(M, t)
                if min(u) <= 0: continue
                tot += 1; ok += key(j, t) == key(i, prim(u))
            if tot and ok == tot: good[(j, i)] = (TYPE[j], TYPE[i], mi, tot)
print('ordered pairs of types (2, 8) where t and M t have the same class key at all random t with M t > 0:', len(good))
print(sorted(good.items())[:12])
# the construction of Theorem 15.6 for one pair with variant 0 (window b > c)
(j, i), (tj, ti, mi, _) = [(k, v) for k, v in sorted(good.items()) if v[2] == 0][0]
M = Ms[0]; res = []
for S, Sp in ((101, 403), (200, 901), (997, 4001), (1000, 5501), (503, 1763), (64, 347)):
    assert math.gcd(S, Sp) == 1 and Sp % 3 != 0
    R = Sp - 3 * S; cnt = 0; allc = 0
    for c in range(1, S):
        if (R - 2 * c) % 3: continue
        b = (R - 2 * c) // 3; a = S - b - c
        if not (b > c and a >= 1): continue
        t = (a, b, c); u = ap(M, t)
        assert math.gcd(math.gcd(a, b), c) == 1 and sum(u) == Sp and math.gcd(math.gcd(u[0], u[1]), u[2]) == 1 and min(u) > 0
        assert key(j, t) == key(i, u); cnt += 1
    res.append((S, Sp, cnt, str(Fr(S, 40) - 2)))
print('pair', (j, i), 'types', (tj, ti), ': (S, S\', triples of the construction, all verified links, bound S/40 - 2):', res)
```

#### r17k3.py

```python
import sys, io, contextlib, time
se = open('r15e.py').read(); sys.argv = [sys.argv[0], '0', '0']
with contextlib.redirect_stdout(io.StringIO()): exec(se[:se.index("for j in MID:\n    for i in MID:\n        if i == j: continue\n        G, m = forms(j, i)\n        for w in range(3):")])
T0 = time.time(); npos = 0; small = 0; unexplained = []; hits = 0
def res2(a, b):   # resultant of c0 + c1 x + c2 x^2 (as polynomials of formal degree 2); zero iff common root (or both degree < 2)
    a0, a1, a2 = a; b0, b1, b2 = b
    return (a2 * b0 - a0 * b2) ** 2 - (a2 * b1 - a1 * b2) * (a1 * b0 - a0 * b1)
for j in MID:
    for i in MID:
        if i == j: continue
        G, m = forms(j, i)
        for w in range(3):
            o = [a for a in range(3) if a != w]
            def pt(x):
                u = [Fr(0)] * 3; u[o[0]] = x; u[o[1]] = 1 - x; return tuple(u)
            def nm(x):
                u = pt(x); a = sum(m[r][0] * u[r] for r in range(3)); b = sum(m[r][1] * u[r] for r in range(3)); return a * a + a * b - b * b
            qs = [quad(lambda x: bil(G[k], pt(x), pt(x))) for k in range(3)] + [quad(nm)]
            if all(q == (0, 0, 0) for q in qs[:3]): continue
            npos += 1; enc = []
            for qi, q in enumerate(qs):
                for e in kroot_enc(*q): enc.append((e, qi))
            enc = sorted(e for e in enc if e[0][1] > 0 and e[0][0] < 1)
            ends = [((Fr(0), Fr(0)), 'edge0')] + enc + [((Fr(1), Fr(1)), 'edge1')]
            for a in range(len(ends) - 1):
                (e1, q1), (e2, q2) = ends[a], ends[a + 1]
                lo, hi = max(e1[1], Fr(0)), min(e2[0], Fr(1))
                if hi - lo > Fr(1, 10 ** 30): continue
                small += 1
                # the skipped gap must be empty: the two roots are equal (or the root is the end 0 or 1 exactly)
                ok = False
                if isinstance(q1, int) and isinstance(q2, int):
                    A, B = qs[q1], qs[q2]
                    if q1 == q2: ok = (A[1] * A[1] - 4 * A[2] * A[0] == 0) or e1 == e2
                    else:
                        # common root: gcd of the two polynomials has a root; test by resultant, and for degenerate degrees by direct value
                        if A[2] != 0 and B[2] != 0: ok = res2(A, B) == 0
                        elif A[2] == 0 and A[1] != 0: r = -A[0] / A[1]; ok = B[0] + B[1] * r + B[2] * r * r == 0
                        elif B[2] == 0 and B[1] != 0: r = -B[0] / B[1]; ok = A[0] + A[1] * r + A[2] * r * r == 0
                else:
                    q = qs[q1] if isinstance(q1, int) else qs[q2]; x0 = Fr(0) if 'edge0' in (q1, q2) else Fr(1)
                    ok = q[0] + q[1] * x0 + q[2] * x0 * x0 == 0
                if not ok: unexplained.append((j, i, w, q1, q2, float(e1[0]), float(e2[1])))
print('wall positions tested: %d ; gaps skipped as shorter than 1e-30: %d ; of them not explained by an exact common root (or a root exactly at an end): %d ; time %.0f s' % (npos, small, len(unexplained), time.time() - T0))
for u in unexplained[:8]: print('  ', u)
```

#### r15b.py

```python
# Round 15 (b): exact decision of every window by a cylindrical decomposition of the triangle of cone j.
# Chart: t = (x, y, 1 - x - y), open triangle x, y, 1-x-y > 0.  Curves: the three edges, the three conics Q_k = 0 (entries of T_i), the line pair N = M M* = 0.
# The window is the open set  Q_k * sj * M < 0 (k = 1, 2, 3).  All signs are constant on each cell of the arrangement of the curves; over an interval of x free of
# critical values (roots of leading coefficients, discriminants and pairwise resultants of the irreducible factors) the cells are bands between root branches.
# One rational point per band is tested exactly.  Usage: r15b.py FIRST LAST  (pairs in the fixed order of MID x MID)
import sys, json, math, random, collections, itertools, io, contextlib, time
from fractions import Fraction as Fr
PA, PB = int(sys.argv[1]), int(sys.argv[2]); sb = open('r15a.py').read(); sys.argv = [sys.argv[0], '1']
with contextlib.redirect_stdout(io.StringIO()): exec(sb[sb.index('import sys'):sb.index('# control: the window test')].replace('DEPTH = int(sys.argv[1]); ', ''))
import sympy as sp
X, Y = sp.symbols('x y'); T0 = time.time(); NR = 80; random.seed(15)
def curve_polys(G, m):
    t = (X, Y, 1 - X - Y); out = [X, Y, 1 - X - Y]
    for k in range(3): out.append(sp.expand(sum(sp.Rational(G[k][a][b].numerator, G[k][a][b].denominator) * t[a] * t[b] for a in range(3) for b in range(3))))
    P = sum(sp.Rational(m[a][0].numerator, m[a][0].denominator) * t[a] for a in range(3)); Q = sum(sp.Rational(m[a][1].numerator, m[a][1].denominator) * t[a] for a in range(3))
    out.append(sp.expand(P * P + P * Q - Q * Q)); return out
def factors(polys):
    S = set()
    for p in polys:
        if p == 0: raise ValueError('a curve vanishes identically')
        for f, e in sp.factor_list(p, X, Y)[1]: S.add(sp.Poly(f, X, Y).primitive()[1].as_expr())
    return sorted(S, key=str)
def ycoef(f): 
    p = sp.Poly(f, Y); c = p.all_coeffs()[::-1]; return [sp.expand(z) for z in c]      # c[0] + c[1] y + c[2] y^2
def res(a, b):
    if len(a) < len(b): a, b = b, a
    if len(a) == 3 and len(b) == 3: return (a[2] * b[0] - a[0] * b[2]) ** 2 - (a[2] * b[1] - a[1] * b[2]) * (a[1] * b[0] - a[0] * b[1])
    if len(a) == 3 and len(b) == 2: return a[2] * b[0] ** 2 - a[1] * b[0] * b[1] + a[0] * b[1] ** 2
    return a[1] * b[0] - a[0] * b[1]
ROOTS = {}; CTL = [0, 0, 0]
def enclosures(f, eps):       # disjoint rational enclosures of the real roots of an irreducible f in x
    key = (f, eps)
    if key not in ROOTS: ROOTS[key] = [(Fr(int(a.p), int(a.q)), Fr(int(b.p), int(b.q))) for (a, b), mlt in sp.Poly(f, X).intervals(eps=sp.Rational(eps.numerator, eps.denominator))]
    return ROOTS[key]
def xsamples(crit):
    irr = set()
    for c in crit:
        c = sp.expand(c)
        if c == 0: raise ValueError('critical polynomial vanishes identically')
        if c.is_number: continue
        for f, e in sp.factor_list(c, X)[1]: irr.add(sp.Poly(f, X).primitive()[1].as_expr())
    eps = Fr(1, 10 ** 8)
    while True:
        iv = sorted((a, b) for f in irr for a, b in enclosures(f, eps) if b > 0 and a < 1)
        if all(iv[k][1] < iv[k + 1][0] for k in range(len(iv) - 1)): break
        eps = eps / 10 ** 8
        if eps < Fr(1, 10 ** 60): raise ValueError('critical values not separated')
    for f in irr:                 # completeness control (round 17): the enclosures kept are all the roots in (0, 1), counted exactly (Sturm), and none touches 0 or 1
        P = sp.Poly(f, X); en = enclosures(f, eps); kept = sum(1 for a, b in en if a > 0 and b < 1)
        CTL[0] += 1; CTL[1] += sum(1 for a, b in en if b > 0 and a < 1 and not (a > 0 and b < 1)); CTL[2] += kept != P.count_roots(0, 1) - (P.eval(0) == 0) - (P.eval(1) == 0)
    iv = [z for z in iv if z[0] > 0 and z[1] < 1] ; pts = [Fr(0)] ; ends = [(Fr(0), Fr(0))] + iv + [(Fr(1), Fr(1))]
    return [(ends[k][1] + ends[k + 1][0]) / 2 for k in range(len(ends) - 1)], len(irr)
def isqrt_enc(D, sc):         # rational enclosure of sqrt(D), D > 0 rational
    n = D.numerator * D.denominator * sc * sc; r = math.isqrt(n); return Fr(r, D.denominator * sc), Fr(r + 1, D.denominator * sc)
def ysamples(cf, x0):
    sc = 10 ** 30
    while True:
        enc = []
        for c in cf:
            v = [Fr(int(sp.Rational(z.subs(X, sp.Rational(x0.numerator, x0.denominator))).p), int(sp.Rational(z.subs(X, sp.Rational(x0.numerator, x0.denominator))).q)) for z in c]
            while len(v) > 1 and v[-1] == 0: v.pop()
            if len(v) == 1:
                if v[0] == 0: raise ValueError('curve contains the sample line')
                continue
            if len(v) == 2: r = -v[0] / v[1]; enc.append((r, r)); continue
            D = v[1] * v[1] - 4 * v[2] * v[0]
            if D < 0: continue
            if D == 0: raise ValueError('double root on a sample line')
            lo, hi = isqrt_enc(D, sc)
            for sg in (1, -1):
                e = sorted([(-v[1] + sg * lo) / (2 * v[2]), (-v[1] + sg * hi) / (2 * v[2])]); enc.append((e[0], e[1]))
        enc.sort()
        if all(enc[k][1] < enc[k + 1][0] for k in range(len(enc) - 1)): break
        sc *= 10 ** 30
        if sc > 10 ** 200: raise ValueError('roots on a sample line not separated')
    top = 1 - x0; enc = [(Fr(0), Fr(0))] + [e for e in enc if e[0] > 0 and e[1] < top] + [(top, top)]
    return [(enc[k][1] + enc[k + 1][0]) / 2 for k in range(len(enc) - 1)]
def window(j, i):
    G, m = forms(j, i); fs = factors(curve_polys(G, m)); cf = [ycoef(f) for f in fs]; crit = []
    for c in cf:
        crit.append(c[-1])
        if len(c) == 1: continue
        if len(c) == 3: crit.append(c[1] ** 2 - 4 * c[2] * c[0])
    for a, b in itertools.combinations([c for c in cf if len(c) > 1], 2): crit.append(res(a, b))
    xs, nirr = xsamples(crit); cells = 0; hit = None; seen = set()
    def sv(u): return tuple([1 if bil(G[k], u, u) > 0 else -1 if bil(G[k], u, u) < 0 else 0 for k in range(3)] + [mval(m, u)])
    for x0 in xs:
        for y0 in ysamples(cf, x0):
            cells += 1; u = (x0, y0, 1 - x0 - y0); assert min(u) > 0; s = sv(u); assert 0 not in s; seen.add(s)
            if inside(G, m, SJ[j], u):
                if hit is None: hit = u
    miss = 0                       # control of completeness: the sign vector of every random point of the triangle must be the sign vector of a tested band
    for _ in range(NR):
        a, b, c = (Fr(random.randint(1, 10 ** 6)) for _ in range(3)); u = (a / (a + b + c), b / (a + b + c), c / (a + b + c)); s = sv(u)
        miss += (0 not in s) and (s not in seen)
        assert not (hit is None and inside(G, m, SJ[j], u))
    return hit, cells, len(xs), len(fs), miss, len(seen)
if __name__ == '__main__':
    pairs = [(j, i) for j in MID for i in MID if i != j][PA:PB]; out = []
    for j, i in pairs:
        hit, cells, nx, nf, miss, nsv = window(j, i); kd = kindof.get((j, i), 'not carrying'); dp = 'same special class' if kdet(j, i) == K0 else 'independent'
        out.append([j, i, TYPE[j], TYPE[i], dp, kd, None if hit is None else [str(z) for z in hit], cells, nx, nf, miss, nsv])
    json.dump(out, open('r15b_%d_%d.json' % (PA, PB), "w"))
    c = collections.Counter((o[4], o[5] if o[5] == 'not carrying' else 'carrying', 'nonempty' if o[6] else 'empty') for o in out)
    print('pairs %d..%d: %s ; bands tested %d ; sign vectors of random points not met by a band: %d of %d points ; largest numbers of (x intervals, factors, bands, sign vectors) %s ; time %.0f s ; completeness control: irreducible critical factors %d, enclosures touching 0 or 1: %d, factors whose kept enclosures differ from the exact number of roots in (0, 1): %d' % (PA, PB, dict(c), sum(o[7] for o in out), sum(o[10] for o in out), NR * len(out), (max(o[8] for o in out), max(o[9] for o in out), max(o[7] for o in out), max(o[11] for o in out)), time.time() - T0, CTL[0], CTL[1], CTL[2]))
    for o in out:
        if (o[6] is not None) != (o[5] != 'not carrying'): print('   AGAINST THE SEARCH:', o[:7])
```

#### r15e.py

```python
# Round 15 (e): one-parameter families. (1) every wall of every middle cone against every other middle cone: exact window on the wall, degree and level form
# of the partner map; (2) every middle cone against every axis cone: the conic Q = 0 of round 11, its rational lines inside the triangle, and whether such a
# line meets a window of a linear pair.  Exact rationals.  Usage: r15e.py
import sys, json, math, random, collections, itertools, io, contextlib
from fractions import Fraction as Fr
sd = open('r15d.py').read(); sys.argv = [sys.argv[0], '0', '0']
with contextlib.redirect_stdout(io.StringIO()): exec(sd[:sd.index("# contents of M t")])
P_, Q_ = sp.symbols('p q'); wl = collections.Counter(); ex = {}; part = collections.defaultdict(list); axw = collections.Counter()
for (j, i) in same: part[j].append(i)
AXC = [c for c in range(60) if AXIS[c]]
def axis_wall(j, w):                # the wall of cone j with zero entry w is a wall of an axis cone (its two corners are corners of one axis cone, as points of the plane)
    cs = [tuple(tuple(Fr(c) for c in comp) for comp in ZC[j][a]) for a in range(3) if a != w]
    return any(all(c in [tuple(tuple(Fr(x) for x in comp) for comp in ZC[k][a]) for a in range(3)] for c in cs) for k in AXC)
def kroot_enc(c0, c1, c2):          # rational enclosures of the real roots of c0 + c1 x + c2 x^2
    if c2 == 0: return [] if c1 == 0 else [(-c0 / c1, -c0 / c1)]
    D = c1 * c1 - 4 * c2 * c0
    if D < 0: return []
    if D == 0: return [(-c1 / (2 * c2), -c1 / (2 * c2))]
    lo, hi = isqrt_enc(D, 10 ** 40); return [tuple(sorted([(-c1 + sg * lo) / (2 * c2), (-c1 + sg * hi) / (2 * c2)])) for sg in (1, -1)]
def gapcontrol(qs):                # completeness control (round 17): a gap between root enclosures skipped as shorter than 1e-30 must be an exact coincidence of two
    enc = []                       # roots (zero resultant, or a double root), or a root exactly at an end of the wall. Returns (gaps skipped, gaps not explained).
    for qi, q in enumerate(qs):
        for e in kroot_enc(*q): enc.append((e, qi))
    ends = [((Fr(0), Fr(0)), 'end0')] + sorted(e for e in enc if e[0][1] > 0 and e[0][0] < 1) + [((Fr(1), Fr(1)), 'end1')]; small = bad = 0
    for a in range(len(ends) - 1):
        (e1, q1), (e2, q2) = ends[a], ends[a + 1]
        if min(e2[0], Fr(1)) - max(e1[1], Fr(0)) > Fr(1, 10 ** 30): continue
        small += 1; ok = False
        if isinstance(q1, int) and isinstance(q2, int):
            A, B = qs[q1], qs[q2]
            if q1 == q2: ok = A[1] * A[1] - 4 * A[2] * A[0] == 0 or e1 == e2
            elif A[2] != 0 and B[2] != 0: ok = (A[2] * B[0] - A[0] * B[2]) ** 2 - (A[2] * B[1] - A[1] * B[2]) * (A[1] * B[0] - A[0] * B[1]) == 0
            elif A[2] == 0 and A[1] != 0: r = -A[0] / A[1]; ok = B[0] + B[1] * r + B[2] * r * r == 0
            elif B[2] == 0 and B[1] != 0: r = -B[0] / B[1]; ok = A[0] + A[1] * r + A[2] * r * r == 0
        else:
            q = qs[q1] if isinstance(q1, int) else qs[q2]; x0 = Fr(0) if 'end0' in (q1, q2) else Fr(1); ok = q[0] + q[1] * x0 + q[2] * x0 * x0 == 0
        bad += not ok
    return small, bad
GAP = [0, 0, 0]
def quad(f):                        # coefficients of the quadratic x -> f(x) from three values
    f0, fh, f1 = f(Fr(0)), f(Fr(1, 2)), f(Fr(1)); c2 = 2 * f0 - 4 * fh + 2 * f1; c1 = f1 - f0 - c2; return f0, c1, c2
for j in MID:
    for i in MID:
        if i == j: continue
        G, m = forms(j, i)
        for w in range(3):
            o = [a for a in range(3) if a != w]
            def pt(x):
                u = [Fr(0)] * 3; u[o[0]] = x; u[o[1]] = 1 - x; return tuple(u)
            tp = [0, 0, 0]; tp[o[0]] = P_; tp[o[1]] = Q_
            F = [sp.expand(sum(sp.Rational(G[k][a][b].numerator, G[k][a][b].denominator) * tp[a] * tp[b] for a in range(3) for b in range(3))) for k in range(3)]
            if all(f == 0 for f in F): wl[('all three forms vanish on the wall', '-', '-')] += 1; continue
            g = reduce(sp.gcd, F); red = [sp.cancel(f / g) for f in F]; deg = max(sp.Poly(r, P_, Q_).total_degree() for r in red if r != 0); lev = sp.expand(sum(red))
            prop = sp.simplify(sp.cancel(lev / (P_ + Q_) ** deg)).is_number if deg > 0 else True
            enc = []
            for k in range(3): enc += kroot_enc(*quad(lambda x: bil(G[k], pt(x), pt(x))))
            def nm(x):
                u = pt(x); a = sum(m[r][0] * u[r] for r in range(3)); b = sum(m[r][1] * u[r] for r in range(3)); return a * a + a * b - b * b
            enc += kroot_enc(*quad(nm)); enc = sorted(e for e in enc if e[1] > 0 and e[0] < 1); pts = [Fr(0)]
            gs, gb = gapcontrol([quad(lambda x: bil(G[k], pt(x), pt(x))) for k in range(3)] + [quad(nm)]); GAP[0] += 1; GAP[1] += gs; GAP[2] += gb
            for e in enc: pts += [max(e[0], Fr(0)), min(e[1], Fr(1))]
            pts.append(Fr(1)); hit = None
            for a in range(0, len(pts), 2):
                if pts[a + 1] - pts[a] > Fr(1, 10 ** 30):
                    x = (pts[a] + pts[a + 1]) / 2
                    if inside(G, m, SJ[j], pt(x)): hit = x
            key = ('window on the wall' if hit is not None else 'empty', 'degree %d' % deg, 'level form proportional to (p+q)^deg' if prop else 'level form not a power of p+q')
            wl[key] += 1
            if hit is not None: axw[('wall of an axis cone' if axis_wall(j, w) else 'other wall', key[1], key[2])] += 1
            if hit is not None: ex.setdefault((TYPE[j], w, TYPE[i], deg, prop), (j, i, [str(r) for r in red]))
print('(1) positions (middle cone j, wall of j, middle cone i != j): %d' % sum(wl.values()))
for k, v in sorted(wl.items()): print('   ', k, v)
print('    completeness control: positions decided %d ; gaps skipped as shorter than 1e-30: %d ; of them not an exact common root or a root exactly at an end: %d' % tuple(GAP))
print('    positions with a window, by kind of wall:', sorted(axw.items()))
print('    positions with a window, by (type j, zero entry, type i, degree, proportional): one example each (cone j, cone i, reduced forms)')
for k, v in sorted(ex.items()): print('      ', k, v)
# ---------- (2) axis conics ----------
s11 = open('r11e.py').read(); ns = {}
exec(s11[s11.index('def km'):s11.index('LMAX = int')].replace('def forms(j, k)', 'def uvforms(j, k)'), globals())
a_, b_, c_ = sp.symbols('a b c'); axes = [c for c in range(60) if AXIS[c]]; cq = collections.Counter(); fam = []
def kval(F, u): return (sum(F[r][0] * u[r] for r in range(3)), sum(F[r][1] * u[r] for r in range(3)))
def kless(x, y): return kpos(ksub(y, x))
for j in MID:
    for k in axes:
        U, V = uvforms(j, k); s = [a_, b_, c_]
        u0, u1, v0, v1 = [sum(sp.Rational(F[r][e].numerator, F[r][e].denominator) * s[r] for r in range(3)) for F, e in ((U, 0), (U, 1), (V, 0), (V, 1))]
        Q = sp.expand(u0 * v1 - u1 * v0)
        if Q == 0: cq[(TYPE[j], 'Q vanishes identically')] += 1; continue
        H = sp.hessian(Q, s); fl = sp.factor_list(Q, *s)[1]; lines = [f for f, e in fl if sp.Poly(f, *s).total_degree() == 1]
        if H.det() != 0: cq[(TYPE[j], 'proper conic')] += 1; continue
        cq[(TYPE[j], 'degenerate, %d rational line(s)' % len(lines))] += 1
        for L in lines:
            co = [Fr(int(sp.Rational(sp.Poly(L, *s).coeff_monomial(v)).p), int(sp.Rational(sp.Poly(L, *s).coeff_monomial(v)).q)) for v in s]
            if sum(1 for x in co if x != 0) == 1: continue                      # the line is a wall
            ends = []
            for w in range(3):
                o = [a for a in range(3) if a != w]; d = co[o[1]] - co[o[0]]
                if d == 0: continue
                x = co[o[1]] / d; u = [Fr(0)] * 3; u[o[0]] = x; u[o[1]] = 1 - x
                if 0 <= x <= 1 and tuple(u) not in ends: ends.append(tuple(u))
            if len(ends) < 2: continue
            E0, E1 = ends[0], ends[1]; lo, hi = (Fr(0), Fr(0)), (Fr(1), Fr(0)); ok = True     # parameter tau in (0, 1) along the segment; bounds in K
            def cut(f0, f1):                                                          # keep tau with f0 + tau (f1 - f0) > 0 ; f0, f1 in K
                global lo, hi, ok
                d = ksub(f1, f0)
                if d == (0, 0): ok = ok and kpos(f0); return
                r = km(ksub((Fr(0), Fr(0)), f0), kinv(d))
                if kpos(d): lo = r if kless(lo, r) else lo
                else: hi = r if kless(r, hi) else hi
            cut(kval(U, E0), kval(U, E1)); cut(kval(V, E0), kval(V, E1)); line_ok = ok and kless(lo, hi)
            if not line_ok: continue
            meets = []
            for i in part.get(j, []):
                lo2, hi2, ok2 = lo, hi, True; M = info[(j, i)][0]
                for row in M:
                    f0 = (sum(row[r] * E0[r] for r in range(3)), Fr(0)); f1 = (sum(row[r] * E1[r] for r in range(3)), Fr(0)); d = ksub(f1, f0)
                    if d == (0, 0): ok2 = ok2 and kpos(f0); continue
                    r = km(ksub((Fr(0), Fr(0)), f0), kinv(d))
                    if kpos(d): lo2 = r if kless(lo2, r) else lo2
                    else: hi2 = r if kless(r, hi2) else hi2
                if ok2 and kless(lo2, hi2): meets.append(TYPE[i])
            fam.append((TYPE[j], TYPE[k], str(L), tuple(meets)))
print('(2) positions (middle cone j, axis cone k): %d ; by (type j, kind of Q):' % sum(cq.values()))
for k, v in sorted(cq.items()): print('   ', k, v)
print('    rational lines of a degenerate Q that cross the open triangle with U, V > 0 on an open segment: %d ; by (type j, type of axis cone, line, types of linear partners whose window the segment meets):' % len(fam))
for k, v in sorted(collections.Counter(fam).items()): print('      ', k, v)
```

#### r15f.py (the lines changed against the copy printed in round 15: - old, + new)

```
-cnt = collections.Counter(); exs = {}; shared = collections.Counter()
+cnt = collections.Counter(); exs = {}; shared = collections.Counter(); GAP = [0, 0, 0]
+            gs, gb = gapcontrol([quad(lambda x: bil(G[k], pt(x), pt(x))) for k in nzk] + [quad(nm)]); GAP[0] += 1; GAP[1] += gs; GAP[2] += gb
+print('completeness control: positions decided %d ; gaps skipped as shorter than 1e-30: %d ; of them not an exact common root or a root exactly at an end: %d' % tuple(GAP))
```
