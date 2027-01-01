# Heptahedra builds: formulas for the distance counts (1 Jan 2027)

PURPOSE: find, and where possible prove, formulas for dist(n), the number of distinct distances from the centre O among the
corners of whole shell n, for the heptahedra builds of #126: the five Johnson deltahedra (deltahedra paper, Section 6, "no
formula is claimed", Observations 7 and 8 "not explained") and the five Platonic solids (study 2026-12-24-heptahedra-shell-distances,
counts paper Section 7). DICTO's heptahedra, DICTO's growth; with Claude (Anthropic).

Construction: the deltahedra study 2026-12-29-deltahedra-heptahedra (solids.py, field.py, geometry.json face lists, unchanged).
In each cone (O; X1, X2, X3) the corners of whole shell n are X = O + sum (u_i/3)(X_i - O), u in the explicit set C_n of whole
triples (scripts/terms_lib.py; the same set as counts.py there). So 9|X - O|^2 = u^T G u, with G the Gram matrix of the cone in the
solid's number field; written in the field's monomial basis, a distance is a vector of whole-number quadratic forms in u, and two
distances are equal exactly when the vectors are equal. Exact arithmetic throughout (no floats in any decision).

Runs (single core, each under 60 s): `terms.py <deltahedra study> results/terms.json 150` (terms n = 0..150; control: the terms
n = 0..24 of the deltahedra study, equal for all five), `analysis.py <deltahedra study> results/terms.json results/analysis.json`
(20 checks incl. 3 must-fail controls, FINAL ok).

Notation. s = u1 + u2 + u3 (the level; the corners lie on the levels 2n, ..., 2n + 4), Q = u1^2 + u2^2 + u3^2.
Proved orbit counts (mirror u2 <-> u3 on C_n):
- M(n) = (9n^2 + 38n + 24 + [n odd])/4, all corners (24 Dec study, proof there);
- A(n) = (9n^2 + 26n + 12 + [n odd])/4, corners with u1 >= 1 (proof 3.1).
- N(n) = number of distinct pairs (Q, s) over C_n = dist of the icosahedron build (24 Dec study; = dist of the tetrahedron build at
  even n). N is not a quasi-polynomial on any residue class: o(n^2) by Landau/Bernays, >> n^(2-eps) by the divisor bound (24 Dec study).
Quasi-polynomial (the sense of every "quasi-polynomial" in this README; Lean `DeltaDist.IsQuasiPoly`, J84Growth.lean): f is a
quasi-polynomial if there are a period p >= 1, polynomials P_0, ..., P_(p-1) with rational coefficients and an N such that
f(n) = P_(n mod p)(n) for every n >= N.

## 1. Results

Held-out test (analysis.json "qp_search"): quasi-polynomials of degree <= 2, periods 1..12, each residue class fitted exactly on
its first three terms from n = 1, checked in sample to n = 60 and on the held-out terms n = 61..150. No fit for any of the five
sequences (best: J12, J84, J51, J17 miss 90 of 90; J13 misses 27 of 90). Control: the same search finds A(n) with no miss.
Totient-type terms (as the counts paper's angle counts) do not arise: here the obstructions are norm forms, not reduced fractions.

| solid | exact formula | status |
|---|---|---|
| J17 gyroelongated square bipyramid | dist(n) = N(n) + A(n) | **proved** (3.2), all n; not a quasi-polynomial (proved) |
| J51 triaugmented triangular prism | dist(n) = J17(n) for n not 2 mod 3; dist(n) = J17(n) - E(n) - (N(n) - R(n)) < J17(n) for n = 2 mod 3, n >= 5 | **proved** (3.3); explains Observation 7; not a quasi-polynomial (proved) |
| J84 snub disphenoid | dist(n) = 2M(n) - I(n), I(n) = number of (Q, s, t) taken both as (Q, s, u3) and (Q, s, s - u3); I(n) = O(n) from corners with a zero coordinate (observed: 6n + 5) + the classes of solutions of ab = cd | exact reduction **proved** (3.4); not a quasi-polynomial (proved) |
| J12 triangular bipyramid | dist(n) = number of values of 2u1^2 + u2^2 - u2u3 + u3^2 on C_n | reduction **proved**; not a quasi-polynomial (proved, 3.5) |
| J13 pentagonal bipyramid | dist(n) = M(n) - delta(n), delta = cross-level coincidences | M proved; **conjecture**: delta(n) = 0 for every odd n, i.e. dist(n) = (9n^2 + 38n + 25)/4 for odd n (fits all 75 odd n <= 150); delta for even n: no formula (3.6) |
| Platonic D | M(n) - delta_D(n) | as 24 Dec study: open |
| Platonic C, O, T, I | values of binary norm forms per level | as 24 Dec study: proved not quasi-polynomial; no closed form |

Terms (n = 0..150) in results/terms.json; the Platonic terms stand in the 24 Dec study (D to 80, I to 100, C to 120, T, O to 200).
Observation 8 of the paper explained in part: J13 and the dodecahedron both have dist = M(n) - delta(n) with the same M(n)
(same mirror-orbit count, 3.6), so they agree exactly where their deltas agree (both 0 for n <= 6).

## 2. The distance forms (Gram matrices in the field basis; results/terms.json "gram_forms_times_L")

Up to one positive constant per solid (which cancels):
- J12 (Q(sqrt2)), one cone class: 2u1^2 + u2^2 - u2u3 + u3^2 (rational).
- J13 (basis 1, sqrt5 over Q(u)): A + B sqrt5, A = 4u1^2 - 2u1u2 + 4u2^2 + 6u3^2, B = 2u1u2 - 2u3^2; equivalently the pair
  X = (A + 5B)/4 = s(s - 2u3), Y = B/2 = u1u2 - u3^2.
- J84 (basis 1, q, q^2; r-parts vanish), two classes: (8Q + 2ts) + q(26ts - 4s^2) + q^2(4ts) with t = u3 (8 faces) or t = s - u1
  (4 faces).
- J51 (basis 1, sqrt2, sqrt3, sqrt6), two classes: 6Q + s^2 (2 faces), and 6Q + s^2 + 2 u3 s sqrt6 (12 faces).
- J17 (basis 1, g, g^2, g^3, g^4 = 2), two classes: 4Q + g^2 s^2, and 4Q + 4 u1 s g + g^2 s^2.
The corner set C_n is symmetric under all permutations of u (24 Dec study), so the special coordinate may be renamed at will.

## 3. Proofs (by hand, exact; every identity also checked for n = 0..150 in analysis.py)

### 3.1 A(n)
Level description of C_n (24 Dec study, n >= 1): level 2n: 2b, b in Delta(n); 2n+2: 2b, b in Delta(n+1); 2n+1: 2b + e_j, b in Delta(n),
b != n e_j; 2n+3: 2b + e_j, b in Delta(n+1), b != (n+1)e_j; 2n+4: 2b, b in Delta(n+2), all b_i >= 1. Corners with u1 = 0:
(n+1) + (n+2) + 2n + (2n+2) + 0 = 6n + 5, so C1 = (9n^2+33n+20)/2 - (6n+5) = (9n^2+21n+10)/2 corners with u1 >= 1. Of these, fixed by
u2 <-> u3 (u2 = u3, so on levels 2n+1, 2n+3 the odd coordinate is u1): floor((n+1)/2) + (floor(n/2)+1) + floor(n/2) + floor((n+1)/2) +
floor((n+1)/2) = (5n + 2 + [n odd])/2. Orbits = (C1 + fixed)/2 = A(n). n = 0 directly (3 orbits). QED.

### 3.2 J17: dist = N + A
Class-1 values 4Q + g^2 s^2 are the pairs (Q, s) (s >= 0), N(n) of them. A class-2 value with u1 = 0 is the class-1 value of the
same corner. A class-2 value with u1 >= 1 has g-coordinate 4 u1 s != 0, so is no class-1 value, and it gives (Q, s, u1); with s and
u1 fixed, u2 + u3 and u2^2 + u3^2 are fixed, so {u2, u3} is fixed: these values are exactly the A(n) orbits. QED. Since A is a
quasi-polynomial and N is not (on any residue class), J17 is not. Lean-suitable except the Landau/Bernays bound for N.

### 3.3 J51, and Observation 7
dist = R + P, R = number of values 6Q + s^2 (class 1, and class 2 at u3 = 0), P = number of class-2 values with u3 >= 1, i.e. of
pairs (6Q + s^2, u3 s). Within one level both are injective up to the mirror, so R <= N and P <= A; put E = A - P >= 0, so
dist_J51 = dist_J17 - E - (N - R). Cross-level equality 6Q + s^2 = 6Q' + s'^2: even against odd levels is impossible (parity of
s^2); levels 2n, 2n+2 (and 2n+2, 2n+4): 24(Sb^2 - Sb'^2) = 4(2n+1) (resp. 4(2n+3)), odd against even, impossible; levels 2n, 2n+4:
3(Sb^2 - Sb'^2) = 2(n+1), needs 3 | n+1; levels 2n+1, 2n+3 (Q = 4Sb^2 + 4b_j + 1): 24(...) = 8(n+1), needs 3 | n+1. So for
n not 2 mod 3 there is no cross-level coincidence: E = 0, R = N, **dist_J51 = dist_J17**. For n = 3k+2, k >= 1, the corners
u = 2(0, k-1, 2k+3) (level 2n) and v = 2(2, k, 2k+2) (level 2n+4) have equal 6Q + s^2, so R < N and **dist_J51 < dist_J17**. This is
Observation 7 for every n (the paper saw it for n <= 24). Not a quasi-polynomial: on n = 0 mod 3, dist_J51 = N + A. Lean-suitable
(mod-3 arithmetic, the witness by ring_nf) except the Landau/Bernays step.

### 3.4 J84: dist = 2M - I, and not a quasi-polynomial
The value determines (Q, s, t): the q^2- and q-coordinates give ts and s^2, then the 1-coordinate gives Q; conversely (Q, s, t)
determines the value. With the symmetry of C_n, the values are K u K', K = {(Q, s, u3)}, K' = {(Q, s, s - u3)}, |K| = |K'| = M(n)
((Q, s, u3) fixes the mirror orbit). So dist = 2M(n) - I(n), I = |K n K'|. An element of K n K' comes from u = (a, b, t),
v = (c, d, s - t) in C_n with c + d = t and equal Q, i.e. **ab = cd**. If ab = 0 the element comes from a corner with a zero
coordinate: O(n) of them (observed: exactly 6n + 5). If ab = cd != 0, write a = xy, b = zw, c = xz, d = yw (x = gcd(a, c),
gcd(y, z) = 1; unique); then s = a + b + c + d = (x + w)(y + z). Upper bound: at most sum over e | s of (e - 1)(s/e - 1) <= s d(s)
<= 2 s^(3/2) solutions per level, so I(n) = O(n^(3/2)) = o(n^2). Lower bound: on level 2n (all 2b, b in Delta(n); a, b, c, d halved, sum n), every
(x, y, z, w) >= 1 with gcd(y, z) = 1 and (x + w)(y + z) = n gives an element, each element at most 4 times; there are
sum over d | n, d > 1 of (n/d - 1) phi(d) >= (n/2) sum over primes p | n, p <= n/2 of (1 - 1/p) >= n omega(n)/4 of them (omega(n) >= 2), so
I(n) >= n omega(n)/16. If dist were a quasi-polynomial, so would I be; o(n^2) forces degree <= 1 on each residue class, but by the
Chinese remainder theorem every residue class holds n with omega(n) as large as we like, so I(n)/n is unbounded there. Hence
**dist_J84 is not a quasi-polynomial** (elementary: no Landau, no divisor bound beyond d(s) <= 2 sqrt s). Lean-suitable, long.

### 3.5 J12: not a quasi-polynomial
On each level the form is a positive definite binary quadratic polynomial in (u2, u3); completing squares maps its values <= C n^2
injectively into the integers <= C' n^2 represented by one positive definite binary form, at most K n^2 / sqrt(log n) of them
(Landau/Bernays): dist = o(n^2). Level 2n alone has about n^2/2 corners and each value is taken O(n^eps) times (divisor bound), so
dist >> n^(2-eps). A quasi-polynomial that is o(n^2) is O(n): contradiction. (As the 24 Dec study for C, O, T, I; by hand from the
classical theorems; dist/n^2 falls 2.29, 2.01, 1.52, 1.61, 1.40 at n = 10, 20, 40, 80, 150, while dist sqrt(log n)/n^2 stays 2.9 to 3.5.)

### 3.6 J13: M - delta, and the odd-n conjecture
Within one level s > 0, X = s(s - 2u3) fixes u3 and Y = u1u2 - u3^2 then fixes {u1, u2}: the values on one level are exactly the
mirror orbits. So dist = M(n) - delta(n), delta counting coincidences between levels; X = s(s - 2u3) has the parity of s, and adjacent
even levels 2b, 2b' have X/4 = sigma(sigma - 2b3) of different parities, so coincidences need levels (2n, 2n+4) or (2n+1, 2n+3).
Observed (n <= 150): delta = 0 for every odd n; for even n delta = 0 to 4, first non-zero at n = 14 (results/analysis.json "J13_delta").
Also dist <= orbits under the symmetry group and the orbit count equals M(n) (n <= 30). **Conjecture** (fits all 75 odd terms):
dist_J13(n) = (9n^2 + 38n + 25)/4 for odd n. Obstacle: for odd n, show that the two norm equations
s(s - 2u3) = s'(s' - 2u3'), u1u2 - u3^2 = u1'u2' - u3'^2 have no solution between the level pairs above; for even n they do
(sporadically), so no formula is expected for even n, as for the dodecahedron.

## 4. Lean plan
1. Terms for small n: define C_n as a Finset (Nat x Nat x Nat) from the level description, and each solid's key map into integer
   tuples (J17: (Q, s) and (Q, s, u1); J51: 6Q + s^2 and (6Q + s^2, u3 s); J84: (Q, s, t); J13: (X, Y); J12: the form); prove
   (image key C_n).card = term by `decide` for n <= 4 (sizes <= 200; beyond that `decide` is slow).
2. The field step (distance equality = key equality) needs linear independence of the basis: Q(sqrt5, u), Q(q, r), Q(sqrt2, sqrt3),
   Q(2^(1/4)) (irreducibility by Eisenstein / the study's is_field check); or state the theorem on the key tuples, with the Gram
   reduction as a separate lemma in each field.
3. Formulas: A(n) (3.1) as a card computation over the level description (the same pattern as the paper's Lean proofs of Theorem 2);
   J17 = N + A (3.2) and J51 = J17 for n not 2 mod 3 plus the witness (3.3): injectivity lemmas by nlinarith / omega, then Finset
   card arithmetic; J84 = 2M - I (3.4). All suitable.
4. Not-a-quasi-polynomial: J84 elementary (needs d(s) <= 2 sqrt s and omega unbounded on residue classes: Mathlib has the pieces);
   J12, J17, J51 rest on Landau/Bernays (not in Mathlib): state as hypotheses or leave by hand.

FILES: scripts/terms.py, terms_lib.py, analysis.py; results/terms.json, terms-run.log, analysis.json, analysis-run.log.
