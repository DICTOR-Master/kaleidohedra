# The octahedron converse: which affine octahedra fill space alone? (31 Dec 2026)

**Status box.** DICTO's conjecture: an affine image of the regular octahedron, Oct = conv{c ± u, c ± v, c ± w}, fills space
alone only if it satisfies the rhombohedral frame condition, that is, only if it is a similar copy of Goldberg's 8-V.
The "if" half is proved in Lean (Part IV, branch v3-affine-oct, `affineOct_fillsSpace`). This study proves the converse
exactly for **every** octahedron whose dihedral angles are all rational multiples of π (all of KKPR's list; the last 29
shapes, Y and 28 sporadic ones, by the exact cyclotomic corner search `cyccorner.py`). It also settles exactly every one of DICTO's
34 grid survivors, the "last shape" X included. The general converse (octahedra with an irrational dihedral angle)
stays OPEN; the gap is stated below.

## Known / new
**Known.** Goldberg 1981 (On the space-filling octahedra, Geom. Dedicata 10, 323–335), Section 3, constructs 8-V: the
cube's six centre pyramids paired across faces, then compressed or stretched along a main diagonal. His table has no
other octahedron of combinatorial type F300 (eight triangles), and he writes: "it is not known if the list is complete"
(Section 9). Hill (1895) found the first family of rational tetrahedra. Kedlaya, Kolpakov, Poonen and Rubinstein
(arXiv:2011.14232, Theorem 1.8 and Table 3) classify all tetrahedra with rational dihedral angles: two 1-parameter
families and 59 sporadic tetrahedra. Debrunner (1980): a space-filler has Dehn invariant zero. Besicovitch (1940):
square roots of distinct squarefree integers are linearly independent over Q. Niven: a rational multiple of π whose
squared cosine is rational has cos² in {0, 1/4, 1/2, 3/4, 1}.

**New (this study).**
1. *Correspondence (exact).* Let (a, b, c) be the basis dual to (u, v, w). The face normals of Oct are ±a ± b ± c, so
   with n0 = a+b+c, n1 = −a+b+c, n2 = a−b+c, n3 = a+b−c we have n0 = n1+n2+n3. Then m1 = n1, m2 = n2, m3 = n3,
   m4 = −n0 sum to zero, so they are the area vectors of a tetrahedron T(Oct) (Minkowski). Every interior dihedral angle
   of Oct is π minus the dihedral angle of T at the matching edge. The two parallel octahedron edges of each of the six
   classes go to one T edge, the three opposite-edge pairs of T are the three edge directions of Oct, and the corner
   pair ±u of Oct carries the four T angles outside one opposite pair. The map is a bijection between similarity classes
   of affine octahedra and of tetrahedra: both have 5 shape parameters, and Oct depends only on {±m_i}, the diagonals
   of its polar parallelepiped. The proof is the two lines above; `setup.py` checks it edge by edge on exact examples.
2. *8-V is Hill's family (exact).* The dihedral angles of 8-V(λ) are 90° (4 edges), 120° (2), π − x (4) and 2x (2),
   with cos x = √3 λ / (2√(λ² + 2)). These are exactly π minus Hill's family (π/2, π/2, π − 2x, π/3, x, x), and
   λ ∈ (0, ∞) covers x ∈ (π/6, π/2), KKPR's full range. So **T maps the 8-V octahedra onto Hill's first family.**
3. *Rational case (exact).* Call Oct rational when all six dihedral angles are
   rational multiples of π. Equivalently, T is rational, so T is in KKPR's list.
   - Family 1 (Hill) = 8-V: all members fill space (Lean).
   - Family 2, (5π/6 − x, π/6 + x, 2π/3 − x, 2π/3 − x, x, x), π/6 < x ≤ π/3, checked for **every real x**:
     the Gram determinant vanishes identically, and the edge test (below) holds only at x = π/4 and x = π/3. At π/3 the
     tetrahedron is (π/2, π/2, π/3, π/3, π/3, π/3), the same as Hill's member at x = π/3, so the octahedron is the 90°
     8-V (four tetrapaks). At π/4 it is a new candidate, **Y**, with octahedron angles 75°, 105°, 105°, 105°, 135°, 135°.
     So no member with irrational x passes.
   - The 59 sporadic tetrahedra, parsed from the paper's Table 3: the table agrees with KKPR's data file tetrahedron for tetrahedron (`kkprcmp.py`: in KKPR's edge order (α12, α34, α13,
     α24, α14, α23), up to relabelling the four vertices, 59 distinct tetrahedra in both; the data file's 76 rows list some
     tetrahedra under several labellings, and the table has two non-similar tetrahedra with the same angle multiset, which is
     why rational.py's count-sensitive comparison prints "False"), and
     the Gram determinant is exactly 0 for all 59 (cyclotomic arithmetic). The edge test and the corner count test cut
     them to 30.
   - Corner surround (method of the yangma study's xcorner.py, generalised; see `gxcorner.py`):
     * **X = the octahedron of H2(π/4)** (KKPR's first sporadic row; DICTO's last shape): **cannot fill space,
       EXACT.** Its 150° corner has exactly 2 surrounds and no FLEX state. In surround 1 the neighbouring corner v+, and
       in surround 2 the corner u+, cannot be surrounded once the copies fixed at the 150° corner are in place. Copies
       that show only an edge are ignored, which only weakens the test. Controls: the same procedure does not refute the
       60° and 90° members of 8-V.
     * **T0** (KKPR (3, 6, 4, 6, 4, 6), N = 12; octahedron angles 135°, 90°, 120°, 90°, 120°, 90°): **cannot fill space,
       EXACT.** Its 75° corner has no surround and no FLEX state.
     * **The other 29 (Y and 28 sporadic shapes): cannot fill space, EXACT** (`cyccorner.py`, results/cyccorner.txt).
       Each has a corner whose complete exact search finds no surround and no FLEX state; see "Exact cyclotomic corner
       search" below. (Earlier versions of this README counted these as "28 (27 sporadic and Y)"; rational.py leaves 30
       sporadic survivors, X and T0 among them, so the count is 28 sporadic plus Y = 29.)
4. *DICTO's grid survey, regenerated and decided exactly* (`gridscan.py`, `gridexact.py`; no pickle loaded). The scan
   reproduces the kit's counts: 562,700 candidates on ten grids, 260 rhombohedral (all confirmed exactly) and 460 others
   in **34 classes**. For each class:
   - 21 have an irrational angle and **fail the edge test exactly**, checked in multiquadratic arithmetic. DICTO's
     "21 pass only by rounding" is confirmed.
   - 2 are rational: X = H2(π/4) and T0. Both are refuted exactly (above).
   - 11 have an irrational angle and pass the edge test exactly. **All 11 are refuted exactly** by a corner with no
     surround and no FLEX state (results/corner_G1.txt … corner_G11.txt).
   - So **all 34 are settled exactly**: none fills space. DICTO's "12 corner + 1 longer argument" split is confirmed
     (11 + T0 at a single corner; X by the two-corner argument).

## Tests (all exact unless marked)
- EDGE: around a generic point of an edge with angle θ_e, 2π − θ_e = Σ k_f θ_f + mπ with integers k_f, m ≥ 0.
  Rational angles use integer arithmetic. Irrational angles (cos² rational) use enumeration by floats, margin 1e-7,
  and each candidate identity is then checked exactly as e^{i(θ_e + Σ kθ)} = (−1)^m in a multiquadratic field (`mq.py`).
- CORNER COUNT: 4π − Ω_P = Σ n_Q Ω_Q + Σ k_f (2θ_f) + 2πh with nonnegative integers, where Ω_P is the solid angle at
  corner pair P.
- CORNER SURROUND (`gxcorner.py`): exact coordinates (MQ), exact zero tests, and signs from exact rational intervals
  (isqrt). A gap decomposition is accepted only if rotating the sector end by the summed angle gives the next sector
  start exactly. Overlap is an exact separating-plane test. A search that reaches its cap reports `cap` and is never
  counted as complete. The kit's flaw in cornerq.solve, where a partial list at CAP was treated as complete, is absent
  here.

## The remaining gap toward the full converse
What is left: **affine octahedra with at least one irrational dihedral angle, outside Hill's family**, The rational case is closed
(every rational shape is refuted exactly or is a member of 8-V).

Structure of the irrational part. Let W be the Q-span of the angles modulo Qπ, with dimension d ≥ 1. The edge tests
require each irrational angle to appear with positive coefficient in a nonnegative relation in W. The Gram condition is
one analytic equation in 6 angles. So the candidates form a countable union of subvarieties: (i) d = 1 lines
θ = rπ + q t that meet the Gram hypersurface at isolated points, and (ii) families where an affine subspace lies inside
it. Lines lying inside it give rational points densely, so those are KKPR's families, settled above. The coefficients
are unbounded for thin shapes, where an angle tends to 0, so this does not reduce to a finite list as it stands. Dehn
invariant zero adds the length conditions Σ_c l_c q_cj = 0 for each basis direction j of W. It is a further necessary
condition, not a finiteness argument. No finiteness argument is known to us. The analogous problem for tetrahedra (which
tetrahedra tile space) is itself not fully solved in the sources checked.

## Prior art (sources checked)
- Goldberg 1981, octahedra (local copy, text searched): 8-V is the only F300 entry; no completeness claim ("it is not
  known if the list is complete").
- KKPR 2020/2021 (arXiv:2011.14232 and its GitHub data, kedlaya/tetrahedra): classification of rational tetrahedra.
  Used as a tool. They do not treat octahedra.
- Huson and Delgado-Friedrichs, Tiling space by Platonic solids I (Discrete Comput. Geom., 1999): tile-transitive
  tilings by *topological* octahedra. The review gives 58 equivariant types in 3 families. That is a combinatorial
  classification, not a geometric one for affine octahedra; read from a review only, the paper itself not checked.
  The isohedral (tile-transitive) case of the converse could be attacked type by type from it. Not done.
- Delgado-Friedrichs and Huson 2000 (4-regular vertex-transitive tilings of E3): extetrahedra; not relevant.
- Statement of the converse for affine octahedra: **not found in the sources checked** (the above, plus web searches on
  affine/space-filling octahedra and octahedral stereohedra).

## Scripts and results
`scripts/`: octcore.py (exact core), setup.py (correspondence, 8-V, X), rational.py (59 sporadic tetrahedra; arguments:
KKPR paper text and their data file), families.py (both families, all x), gridscan.py (float search, regenerating
huge.py), gridexact.py (exact decision of the grid survivors), mq.py (multiquadratic arithmetic), gxcorner.py (exact
corner search), corners.py (grid shapes and controls), settle_x.py (two-corner argument), numcorners.py (NUMERICAL corner
search from tetrahedron angles), cyccorner.py (EXACT corner search over cyclotomic fields; also reruns the controls, X
with its two-corner argument, and T0). `results/`: the outputs of each script (`numcorners.txt` is numerical;
`cyccorner.txt` is exact). All runs: python3 with sympy and mpmath (cyccorner.py also python-flint and cypari2); the KKPR text comes from `pdftotext -layout` of arXiv:2011.14232.

Credit: 8-V is Goldberg's; the conjecture is DICTO's; the rational-tetrahedron list is KKPR's (family 1 Hill's).

## T3 numerical run (31 Dec, job octT3num1)
KKPR sporadic (6, 12, 10, 10, 15, 18), N = 30, octahedron angles 72, 90, 108, 120, 144: corner u+ (132 deg) "done c0 f0" with the cap
raised to 2,000,000 (76 s): NUMERICALLY REFUTED (a corner with no surround, 50-digit search). w+ still running. So all 28 rational
shapes then had a numerically refuted corner. Superseded by the exact search below (T3 u+: 4,279 states, no surround, no FLEX).

## Exact cyclotomic corner search (31 Dec; `cyccorner.py`, results/cyccorner.txt)
**All 29 remaining rational shapes (Y and 28 sporadic ones, T3 included) are now refuted EXACTLY**, each by one corner
whose complete search has no surround and no FLEX state. With X and T0 (exact, above) and 8-V = Hill's family, this
settles every rational affine octahedron: **an affine octahedron with all dihedral angles rational multiples of π fills
space alone only if it is an 8-V.** No rational shape remains open.

Method. The search is gxcorner.py's; only the number system and the gap test change. With angles in units π/N, every
coordinate lies in F = K(√D), where K = Q(cos π/(2N)) is the real cyclotomic field Q(ζ_4N)+ (it holds cos and sin of
every k π/N) and D ∈ K is the Gram determinant of three face normals of T. In the orthonormal frame nu_1 = (1, 0, 0),
nu_2 = (g12, sin α12, 0), nu_3 = (g13, (g23 − g12 g13)/sin α12, √D / sin α12), the unit face normals (±nu_k), unit edge
directions ((nu_i × nu_j)/sin α_ij) and in-face edge normals all lie in F^3, so every placement (an orthogonal map between
such frames) and every lune rotation stays in F^3: no further square roots. Elements are pairs of polynomials over Q
reduced modulo the minimal polynomial of 2cos(π/(2N)) (canonical, so equality is exact; whether D is a square in K is
decided by PARI's nfroots). Signs come from arb ball arithmetic, with the precision doubled until the ball excludes 0
(this terminates, since a nonzero field element has a nonzero real image). Gaps: each dihedral angle is identified
exactly as k π/N from its (cos, sin) pair; a gap is accepted as m π/N only if its exact (cos, sin) pair equals
(cos m π/N, sin m π/N), and otherwise it is dead, because every sum of dihedral angles and π is a multiple of π/N.
Decompositions are integer partitions of m. No float decides a verdict. Overlap is the exact separating-plane test.

Controls (same code). 8-V at 60°: corners 30°, 90°, 120° give 0 surrounds + 1 FLEX, 35 and 5 surrounds; 8-V at 90°: 1
surround at each corner. Neither is refuted, as with gxcorner.py and numcorners.py. X: the 150° corner has 2 surrounds
and no FLEX, the 45° corners 7 each, and the two-corner argument of settle_x.py (run in the cyclotomic field) refutes
both surrounds, as before. T0: the 75° corner has no surround and no FLEX (the 60° corner: 26 surrounds and 3 FLEX).
These reproduce gxcorner.py's surround and FLEX counts; state counts differ slightly because the copies are built in a
different frame. For every corner that also finished in numcorners.py, the exact surround and FLEX counts agree with it.

Certificates (index as in numcorners.py; corner = the refuting corner with its solid angle; field degree = [K : Q]):

| # | shape | KKPR angles | field | corner | states | surrounds | FLEX |
|---|---|---|---|---|---|---|---|
| 0 | Y | N=12 alpha=(7, 5, 5, 5, 3, 3) | 8, F = K(√D) | v+ (90°) | 94 | 0 | 0 |
| 1 | sporadic | N=24 alpha=(5, 9, 6, 8, 13, 15) | 16, F = K(√D) | u+ (150°) | 6 | 0 | 0 |
| 2 | sporadic | N=15 alpha=(3, 3, 4, 4, 9, 11) | 8, F = K(√D) | u+ (192°) | 117 | 0 | 0 |
| 3 | sporadic | N=15 alpha=(3, 3, 5, 5, 9, 9) | 8, F = K | u+ (168°) | 7 | 0 | 0 |
| 4 | sporadic | N=15 alpha=(5, 5, 5, 9, 6, 6) | 8, F = K | v+ (96°) | 649 | 0 | 0 |
| 5 | sporadic | N=15 alpha=(4, 8, 5, 5, 7, 7) | 8, F = K(√D) | u+ (96°) | 32 | 0 | 0 |
| 6 | sporadic | N=21 alpha=(3, 9, 7, 7, 12, 12) | 12, F = K(√D) | u+ (960/7°) | 4 | 0 | 0 |
| 7 | sporadic | N=21 alpha=(6, 6, 7, 7, 9, 15) | 12, F = K(√D) | u+ (960/7°) | 52 | 0 | 0 |
| 8 | sporadic | N=30 alpha=(6, 12, 10, 15, 10, 20) | 16, F = K | u+ (102°) | 383 | 0 | 0 |
| 9 | sporadic | N=30 alpha=(4, 14, 10, 15, 12, 18) | 16, F = K(√D) | u+ (102°) | 108 | 0 | 0 |
| 10 | sporadic | N=60 alpha=(12, 24, 15, 35, 25, 35) | 32, F = K(√D) | u+ (102°) | 39 | 0 | 0 |
| 11 | sporadic | N=60 alpha=(13, 23, 15, 35, 24, 36) | 32, F = K(√D) | u+ (102°) | 6 | 0 | 0 |
| 12 | sporadic | N=30 alpha=(6, 18, 10, 10, 15, 15) | 16, F = K | u+ (96°) | 24 | 0 | 0 |
| 13 | sporadic | N=30 alpha=(9, 21, 10, 10, 12, 12) | 16, F = K(√D) | u+ (60°) | 34 | 0 | 0 |
| 14 | sporadic | N=30 alpha=(6, 6, 10, 12, 15, 20) | 16, F = K | u+ (156°) | 902 | 0 | 0 |
| 15 | sporadic | N=30 alpha=(6, 10, 10, 15, 12, 18) | 16, F = K | u+ (114°) | 330 | 0 | 0 |
| 16 | sporadic | N=30 alpha=(5, 11, 10, 15, 13, 17) | 16, F = K(√D) | u+ (114°) | 136 | 0 | 0 |
| 17 | sporadic | N=30 alpha=(6, 10, 6, 10, 15, 24) | 16, F = K | u+ (168°) | 255 | 0 | 0 |
| 18 | sporadic | N=30 alpha=(6, 12, 6, 12, 15, 20) | 16, F = K | u+ (144°) | 34 | 0 | 0 |
| 19 | sporadic (T3) | N=30 alpha=(6, 12, 10, 10, 15, 18) | 16, F = K | u+ (132°) | 4279 | 0 | 0 |
| 20 | sporadic | N=60 alpha=(15, 21, 20, 20, 27, 39) | 32, F = K(√D) | u+ (132°) | 10 | 0 | 0 |
| 21 | sporadic | N=30 alpha=(6, 15, 6, 18, 10, 20) | 16, F = K | u+ (90°) | 310 | 0 | 0 |
| 22 | sporadic | N=30 alpha=(6, 15, 7, 17, 9, 21) | 16, F = K(√D) | u+ (90°) | 544 | 0 | 0 |
| 23 | sporadic | N=60 alpha=(9, 33, 14, 34, 21, 39) | 32, F = K(√D) | u+ (90°) | 26 | 0 | 0 |
| 24 | sporadic | N=60 alpha=(11, 31, 12, 36, 21, 39) | 32, F = K(√D) | u+ (90°) | 56 | 0 | 0 |
| 25 | sporadic | N=30 alpha=(6, 15, 10, 15, 12, 15) | 16, F = K | u+ (84°) | 86 | 0 | 0 |
| 26 | sporadic | N=30 alpha=(8, 13, 9, 18, 11, 14) | 16, F = K(√D) | u+ (72°) | 16 | 0 | 0 |
| 27 | sporadic | N=30 alpha=(8, 17, 9, 12, 11, 16) | 16, F = K(√D) | u+ (84°) | 6 | 0 | 0 |
| 28 | sporadic | N=30 alpha=(9, 12, 9, 18, 10, 15) | 16, F = K(√D) | u+ (72°) | 65 | 0 | 0 |

The largest is T3 (4,279 states, 60 s). Every search finished well below the cap of 200,000. No heavy job is needed.

## Irrational case: first steps (31 Dec, evening)
**DICTO's remark.** A skewed octahedron has six edge angles but only five degrees of freedom in its shape (9 for a linear
map, less 3 rotations and 1 scale). So the six angles obey exactly one equation, the Gram determinant of T(Oct) = 0, and they
fix the shape. Consequence (heuristic count, not a proof): if the angles span d irrational directions over Q mod Qπ, the edge
relations put them on a d-dimensional rational flat, his equation leaves d − 1 dimensions, and Dehn invariant zero adds d more
equations (below), so the expected dimension is −1. Solutions need the equations to coincide, as along 8-V (d = 1, the whole
line lies on the Gram hypersurface).

**Dehn correspondence (new, exact).** The octahedron edge between faces with normals n_i, n_j has vector (n_i × n_j)/(2[abc]),
and the T edge between faces m_i, m_j has length (2/3)|m_i × m_j|/V; since m_i = ±n_i, the six edge lengths of Oct are a fixed
multiple κ of those of T, and each Oct angle is π minus the T angle. So D(Oct) = −2 D(κT), and **Oct has Dehn invariant zero
iff T(Oct) does.** Checked exactly on all seven test tetrahedra below (`tet2oct.py`: one squared-length ratio per shape,
angle cosines opposite). Debrunner: every space-filler has Dehn invariant zero, so the irrational converse sits on the open
question of which tetrahedra have Dehn invariant zero (KKPR §1.2 states only that rational tetrahedra do).

**Test bed: the octahedra of the known space-filling tetrahedra** (all Dehn-zero; tetrahedra from our tetrahedra paper,
Goldberg 1974 / Hill 1895 / Sommerville / Baumgartner). `tetcorners.py` (exact edge test of gridexact.py, exact corner search of
gxcorner.py):
- Goldberg family 1 (Hill) → 8-V: control, not refuted (one surround at each corner, a = 1/2).
- Sommerville No. 2 → a rational octahedron (90, 120, 135): covered by the rational theorem.
- Sommerville No. 4 → refuted, EXACT edge test (fails at two edges).
- Family 2, a = 1/2 → refuted, EXACT (no surround at any of the three corners). Also refuted EXACTLY at corner v+ for a = 1/10, 1/5, 1/3,
  1/2, 2/3, 1, 3/2, 2, 3, 5, 10 (45–63 states each, no surround, no FLEX; results/fam2_sweep_vplus.txt). At a² = 1/8 the tetrahedron is
  Baumgartner's T2 (tetrahedra paper, goldbergTetra2_member_baumgartnerT2), the same as family 3 at a² = 1/8, refuted below
  (mirror images allowed throughout, so chirality does not matter); at a² = 1/2 it is Sommerville No. 3, rational, covered by
  the rational theorem. The whole family passes the edge test for every
  a (θ + ψ = 3π/2, φ + φ' = π identically), so a uniform corner argument is still needed. OPEN for a ≠ 1/2.
- Family 3: angles θ, 2π − 2θ, χ, π − χ, π/2, 5π/6 with cos θ = −√3a/√(4a²+1), cos χ = −a/√(4a²+1); every angle exceeds 60°.
  The 5π/6 edge needs angles summing to exactly 7π/6 (or π/6), so at most three terms: `fam3edge.py` scans every multiset over
  a ∈ [1e−8, 1e8] (40 digits) and finds no identity and 11 isolated roots. So **family 3 fails the edge test for every a > 0
  except 11 values** (made RIGOROUS by `fam3roots.py`: parametrised by θ on the closed interval [π/2, 5π/6], interval arithmetic
  with derivative enclosures shows each of the 12 root-giving sums strictly monotone with a sign change, so exactly one interior
  root each, two of them at the same a² = 1/8; every other multiset is cleared, and the sums that reach 7π/6 only at the excluded
  endpoint θ = 5π/6 (exact limit values) are strictly monotone, so they have no root; results/fam3roots.txt). `fam3exc.py` (rigorous interval arithmetic, each root enclosed by interval bisection) finds that all
  11 then pass the full edge test (only the 5π/6 edge was the obstruction). Exact corner search:
  * a² = 1/8 (the octahedron of Baumgartner's T2): u+ no surround, no FLEX (176 states): **refuted, EXACT**.
  * a² = 1/24 (θ + χ = 7π/6): u+, v+, w+ all without surround (226, 2473, 489 states): **refuted, EXACT**.
  * The other 9: **all refuted, EXACT** (exact computer proof in Python, not Lean; `nfbuild.py`, `nffield.py`, `nfcorner.py`,
    results/nfcorner/). Each exceptional a is found exactly by eliminating the square roots from e^{i·sum} = e^{7πi/6}
    (resultants, PARI), keeping the factor with one Sturm-isolated root in the enclosure; the relation is then confirmed exactly
    in the field. The search runs in one absolute number field L (degree 16 to 48), canonical polynomials mod its minimal
    polynomial, signs by Sturm-isolated rational intervals, cyccorner.py's frame; a gap is accepted only after the exact
    rotation-product test. States / surrounds / FLEX at u+, v+, w+:
    θ+θ (a² = (3√3−5)/8, θ = 105°): 1212/0/0, 7194/0/0, 1489/0/0 · 2(2π−2θ): 41, 1098, 250 · (2π−2θ)+χ: 90, 1274, 342 ·
    (2π−2θ)+(π−χ): 118, 1422, 176 · χ+χ (a² = (√3−1)/8, χ = 105°): 433, 2266, 479 · 3(2π−2θ) (degree 48): 91, v+ not
    finished within the 110 s limit, 820 · 2(2π−2θ)+(π−χ): 77, 912, 236 · (2π−2θ)+2(π−χ): 79, 906, 167 · 3(π−χ): 31, 1134,
    68; every one with 0 surrounds and 0 FLEX. (The two closed forms were also checked by hand.) Controls with the same code:
    a² = 1/24 (0 surrounds; on the mirrored frame exactly 226/2473/489 as tetcorners), 8-V at a = 1/2 (one surround per corner,
    193/84/116 as tetcorners), 8-V at 60° and 90° (identical to cyccorner.py, state counts included).
  **So no member of Goldberg's third family gives a space-filling octahedron** (every a > 0: the 150° edge test fails, proved
  with interval arithmetic, except at 11 values, each refuted by an exact corner search).
Results: results/tetcorners_fam3_exceptional.txt.

## Goldberg's second family settled (31 Dec; `fam2param.py`, `fam2xcheck.py`; exact computer proof in Python, not Lean)
**No member of Goldberg's second family gives a space-filling octahedron.** Method: gxcorner.py's search at corner v+, run with
a as a symbol. Arithmetic in L = Q(a)(√3, √(a²+1), √(a²+4), √(4a²+1)) (degree 16 over Q(a); radicands independent modulo
squares, so the normal form is canonical; zero tests exact, identically in a). The sign of each element on an a-interval: norm
down to Q[a], exact isolation of its positive roots (flint, PARI polsturm); a root is a zero only if an exact recursive test
confirms it; zeros split the interval and go into the exceptional set E. Gaps: each angle has a proven lower bound on (0, ∞), so
only 218 combinations (157 classes) can sum to at most 2π; a combination is accepted on an interval only if the identity holds
identically; every isolated a where a combination meets a gap goes into E.
- 25 open intervals cover (0, ∞) minus E: on each, the search finishes with 0 surrounds, 0 FLEX (45–63 states).
- E has 57 points (24 interval ends, 33 gap coincidences; degrees 2–16). Exact point searches (same code, exact zero tests at
  one algebraic a): 56 have no surround and no FLEX (16–232 states); the 7 with rational a² (1/11, 1/8, 1/6, 4/11, 2, 3, 8)
  also agree with tetcorners.py (state counts equal except a² = 1/8, 93 against 176, where two 120° angles are merged by
  gxcorner and kept apart here; both are valid complete searches).
- The 57th point, a = 1/√2: the octahedron is rational (60, 90, 120, 120, 135, 135) and has 2 surrounds at v+ (205 states,
  tetcorners). Its tetrahedron's normal-cosine matrix equals that of X's tetrahedron exactly under a face permutation
  (`fam2xcheck.py`), so **this octahedron is X**, refuted by the two-corner argument above. (Goldberg's second family at
  a² = 1/2 is Sommerville's No. 3, so **X is the octahedron of Sommerville's space-filling tetrahedron No. 3.**)
- Controls: point mode reproduces tetcorners.py exactly (family 2 at a = 1/2: 54 states, 0, 0; a = 2: 46, 0, 0; 8-V at
  a = 1/2: 84 states, 1 surround; a = 2: 29, 1). The parametric run on family 1 (8-V) refutes nothing: 22 intervals, each
  exactly 1 surround; its first 11 E points also 1 surround each (the other 12 not run).
- Only corner v+ was needed. Results: results/fam2param_goldberg2_v+.txt, .E.json, _E_*.txt, fam2_X_point_v+.txt,
  fam2xcheck.txt; control fam2param_goldberg1_v+*.txt.

**Status after this:** the octahedra of every known space-filling tetrahedron (Goldberg's three families, Sommerville's four,
Baumgartner's T2) are settled; the only one that fills space is 8-V (family 1, Hill). The general irrational case stays open.

## Correspondence in Lean (31 Dec; Lean project octahedron-converse-lean, commit 86b37e3, OctConverse/Correspondence.lean; proved in Lean)
For any dual frame (u, v, w; a, b, c), proved in Lean (axioms: propext, Classical.choice, Quot.sound; no sorry):
m1 + m2 + m3 + m4 = 0 (`tetNormals_sum`); every octahedron edge vector is n × n′ / (2[a,b,c]) (`edge_vector`, `edge_vector_sign`,
the six classes `tet_cross`); the 12 octahedron edge lengths are κ‖m_i × m_j‖ with the one constant κ = 1/(2|[a,b,c]|)
(`edge_lengths`, the length half of the Dehn correspondence); each octahedron angle = π − the matching tetrahedron angle
(`oct_angle_eq_pi_sub_tet`, `oct_cos_eq_neg_tet_cos`); 8-V's angles are π − x, π/2, 2x, 2π/3 with cos x = √3λ/(2√(λ²+2)), Hill's first
family (`v8_dihedrals`, `hill_cos_identities`, `hillX_range`). Still open in Lean (being done): the 12 face pairs distinct; that faces
s and s-flipped-at-k meet along that edge (face lattice of affineOct, taken from sign patterns so far); 8-V(λ) = affineOct as sets.

## Edge lemma in Lean (31 Dec; octahedron-converse-lean commit 0911674; proved in Lean)
SectorArea, PlaneAngleSum, EdgeLemma, OctHRep (1,015 lines; axioms propext, Classical.choice, Quot.sound; no sorry). Angles measured by
area (coneAngle = 2·area within the unit disc): sector α, half-plane π, wedge = the `dihedral` formula. Finitely many convex sets with
disjoint interiors covering a disc have angles summing to 2π. For any tiling by a polytope given by half-spaces: generic points exist
on every line (countably many bad points), the angles of the tiles through a generic point sum to 2π (`IsTiling.germAngle_sum`), and
`IsTiling.edge_lemma`: 2π − θ₀ = Σ of the other tiles' angles there. The affine octahedron is cut out by its 8 face planes
(`affineOct_eq_hPoly`), giving `affineOct_edge_lemma`. Still open (being done): naming each term as π (a face) or a dihedral angle
of the octahedron (classification at a generic point), and the ray-from-corner step; then solid angles for the corner cover.
Serves yangma SCOPE-4-4 too (angle sum around a ray).
Correspondence completed in Lean (31 Dec, commit 5d5fc49, CorrespondenceFaces.lean): the 12 face pairs are distinct
(`face_pairs_distinct`); the faces of affineOct are exactly the triangles conv{o + s0 u, o + s1 v, o + s2 w} (`affineOct_face`, via
`exposed_hull` and `affineOct_support`), and faces s and s-flipped-at-k meet exactly in the edge segment (`affineOct_face_inter`);
8-V(λ) as a set = affineOct 0 u v w (`octStretch_image_bipyramid`). Left: the formal identity of `octStretch`/`octBipyramid` with
Part IV's `pcMap`/`bipyramid` (separate Lake package; checked by reading the two definitions side by side, not by Lean).

## Corner-search certificates in Lean: pilot (31 Dec; octahedron-converse-lean commit f6166aa; kernel computation, no native_decide)
CertCore.lean: a checker run by `decide +kernel` (axioms propext, Classical.choice, Quot.sound). Field elements stored as a(2^W) mod
P(2^W); signs by interval arithmetic; dead gap / branch (children recomputed by Lean) / overlap (integer witness inside both cones);
a surround or FLEX state cannot be written into a certificate. Pilot: shape 3 u+ (degree 8, 7 states) 2.2 s; T0 u+ (degree 8, 437
states) 64 s, 12.6 GB; shape 25 u+ (degree 16, 86 states) 18 s. Estimate for all ~10,400 states: about 45–75 min kernel time in
70–100 modules (≤ 200 states each, memory-bound). Hypothesised so far: the base data are the octahedron's corner germs, the cos/sin
table, the root bracket, and the soundness theorem ("check = true ⇒ no surround"), which is being proved next. Not yet: √D fields
(18 of 29 shapes), subtree splitting, X's two-corner argument.

## Dehn correspondence in Lean (31 Dec; commit 4a85c7c, DehnCorrespondence.lean; proved in Lean)
Dehn invariant defined in ℝ ⊗[ℚ] (ℝ ⧸ ℚπ) (Mathlib has none). `octDehn_eq`: D(affineOct) = −2 · D_κ(T) exactly, κ = 1/(2|[a,b,c]|).
`dehnInvariant_scale_zero_iff`: Dehn-zero is unchanged by ANY nonzero real scaling of lengths (ℚ-modules are flat). Main:
`octDehn_zero_iff`: for every dual frame, Oct is Dehn-zero ⇔ the tetrahedron with area vectors m_i is Dehn-zero, at any positive scale.
Axioms propext, Classical.choice, Quot.sound. Not in Lean: the tetrahedron edge-length formula (2/3)|m_i × m_j|/V for a tetrahedron built
as a hull (standard), and citing affineOct_face_inter for the edge list (proved separately).
Edge lemma completed for the octahedron (31 Dec, commit 542b4e1; proved in Lean): `affineOct_edge_lemma'` gives 2π − θ₀ = Σ of the
octahedron's own edge-class angles + m·π at a generic point (each other tile contributes one edge along the line or one face);
`IsTiling.ray_angle_sum` (the ray step from a corner); `IsTiling.germSolidAngle_sum` (solid angles at any point sum to 4π). Left: solid
angle of a wedge and Girard's formula (only for the corner-count test), the branching/rigidity rule.
Dehn correspondence completed (31 Dec, commit a1a6e37, DehnTet.lean; proved in Lean): the tetrahedron with area vectors m_i built
explicitly (vertices λ m_j × m_k), its face planes, outward normals, face areas ‖m_i‖, edge vectors λ(m_i × m_j), edge lengths
(2/3)‖m_i × m_j‖/V; `octDehn_zero_iff_true`: Oct Dehn-zero ⇔ the true tetrahedron (actual edge lengths and dihedral angles) Dehn-zero;
`octDehn_edges` ties every term to the hull's actual edges. Not used and not proved: V as Mathlib's volume measure (V here is the
determinant formula, which only scales lengths) and hull = intersection of the four half-spaces for the tetrahedron.
Certificate soundness (31 Dec, commit a9da05d; proved in Lean): the encoded arithmetic and sign tests are sound (`rep_*`), and
`check_sound`: check = true ⇒ no surround extends the root (dead leaves, overlap leaves, branch completeness proved);
`Shape3.no_surround`. Hypotheses still to discharge: the cos/sin table (TableRep), the gap fact (edge lemma, now proved separately as
affineOct_edge_lemma' — to be connected) and the flush/rigidity fact. Two checker flaws found while proving and fixed (list length;
overlap witness now an integer triple). CertT0Check and CertShape25Check are stale (CertCore changed) and need a queued rebuild.
Certificates over K(√D) (31 Dec, commit c23528c; kernel computation): pairs x + y√D over CertCore's K; signs from K-signs and the norm.
Shapes 6 (degree 12, 4 states, 1.4 s), 11 (degree 32, 6 states, 4.0 s), 5 (degree 8, 32 states, 19 s, 4.1 GB) checked; four tampered
certificates rejected. Remaining: 15 √D shapes (~990 states total, ~10–17 min kernel, memory-bound: queue), subtree splitting, the
soundness of the pair encoding (CERT-Q-NOTES.md). Yangma 4-4: same arithmetic (K = Q(√2), D = 3), needs its own search checker.
Solid angles (31 Dec, commit cf1fb1d; proved in Lean): wedge = 2θ (`solidAngle_wedge`); Girard for trihedral cones
(`solidAngle_trihedral`) and 4-face cones (`solidAngle_quad`); every affineOct corner: solid angle = sum of its four dihedral angles
− 2π (`solidAngle_octCorner*`). Wedge-volume part ported from the host's ~/lean/girard formalisation (credited in the docstrings).
Left: general n-face cones (not needed), and tying these to germSolidAngle at a tile's vertex (isometry invariance of solidAngle).
Stale certificates rebuilt after the soundness fixes (31 Dec, job octcert1): CertT0Check and CertShape25Check pass.
Cosine table discharged (31 Dec, commit dccac75; proved in Lean): `tabOK` (kernel-checked Dickson values), `root_eq_cos`,
`tableRep_of`; `Shape3.no_surround'` now assumes only Good and GeomFacts. Isometry invariance of solid angle and the germ solid angle at
an octahedron vertex written (pending/CertLinkSolid.lean), checking in queued job octlink1 (needs > 4 GB). Left: the bridge tiling
corner → Surround, the sector-angle lemma (computed (cos, sin) of a gap = the real angle), then gap and flush facts.
Bridge, first part (31 Dec, commit 1f5928a; proved in Lean): sector-angle lemma (`sector_ang`, `gapCS_rot`: the checker's gap numbers
are the real angle); `GeomFacts.gap` found FALSE as stated (it demanded m' ≥ 1, but an empty gap has angle 0) — replaced by `GapFacts`
(m' = 0 allowed), soundness re-proved (`check_sound'`); `gapFacts_of_arc` reduces it to `ArcFacts` about real vectors;
`Shape3.no_surround_arc` assumes Good + ArcFacts + FlushFacts. Left: Surround from a tiling vertex with the invariant "recorded sectors =
real sectors" (main obstacle), FlushFacts (rigidity), a Lean definition of the Shape 3 octahedron and root-normal match.
Bridge, second part (31 Dec, commit 947f3e3; proved in Lean): invariant `GermInv` (recorded sectors = real sectors), kept by every
child (`makeCone_inv`, `placeLune_inv`, `cands_inv`), root and base data kernel-checked; `Shape3.no_surround_geom` assumes only Good +
ArcGeom + FlushGeom. Left: ArcGeom (sectors of a Surround tile the circle round a ray: carry germAngle_sum over), FlushGeom (order round
the ray, before/clearArc soundness), and a Lean definition of the Shape 3 octahedron with tiling → Ext [root].
All 18 √D shapes certified (31 Dec, commit 6861c80; kernel computation): shapes 0, 1, 2, 5, 6, 7, 9, 10, 11, 13, 16, 20, 22, 23, 24, 26,
27, 28 at their smallest refuted corner (986 states; 944 new in 44 modules, ~918 s kernel, peak 3.2 GB); subtree splitting with a proved
joining lemma (CertQSplit). Correction: shape 24's smallest refuted corner is u+ (56 states), not w+. Left for the rational case in Lean:
the K-only shapes beyond 3 and 25 (4, 8, 12, 14, 15, 17, 18, 19, 21), X's two-corner argument, T0 done; soundness for the √D encoding;
the bridge hypotheses (ArcGeom, FlushGeom, Shape definitions).
All 29 rational shapes + X + T0 certified (31 Dec; commits 4a97ffc, eec8b2e, aa2e6cf; kernel computation): the nine remaining K-only
shapes (4, 8, 12, 14, 15, 17, 18, 19, 21; 7,041 states, 118 modules, ~5,440 s; shape 19 alone 4,279 states in 73 modules) and X's
two-corner argument (listing checker CertKMulti: u+ has exactly the surrounds S1, S2; links; v−, w− have no surround). Shape 3 end to end
(commits 79e8e90, 99222dc, 9bfbb4d, CertBridge3Oct): `Shape3.no_tiling : ¬ FillsSpace shape3Oct` assumes only SecParts (each germ's
sector is a wedge of kπ/15 or the plane) and FlushGeom (rigidity). A second false hypothesis found and replaced (ArcGeom lacked
"ray in both cones" → ArcGeom2). Left for the full rational case in Lean: SecParts and FlushGeom (general), √D soundness, X's links
(H1–H3), the per-shape solid definitions (as for Shape 3), and the KKPR list itself (a hypothesis of RationalConverse).
√D soundness and X links (1 Jan 2027, commit 8e2e76b; proved in Lean): `checkQ_sound`, `runQ_sound`, `runQ_sound_join` (sign via the
norm); X: H1 (`mrun_sound`: every surround is a listed leaf) and H3 discharged, `ShapeX.no_tiling_linked`. H2 as I worded it ("two
copies with the same corner germ coincide") is FALSE in general (a box with three edge lengths); what X needs instead: a finite check
that every Gram-preserving matching of corner normals is a symmetry of the solid, a corner lemma, the X frame, GermInv for the forced germ.

## Shape 3 cannot fill space — proved in Lean with no hypotheses (1 Jan 2027)
`OctConverse.Cert.Shape3.no_tiling_final : ¬ FillsSpace shape3Oct` (octahedron-converse-lean commit 666b540; axioms propext,
Classical.choice, Quot.sound only; built in jobs octbr5 and octfinal). Chain: kernel certificate (CertShape3) + checker soundness
(CertSound*, CertLink*) + bridge (CertBridge–CertBridge6: sector angles, invariant, SecParts, FlushGeom2 rigidity) + edge lemma, ray
step, local star, the solid's half-space form and dual frame. Four hypotheses stated on the way were false and replaced (ledger). This is
the template for the other 28 shapes and X: per shape, its frame, SecParts data check and the base-germ data; the general lemmas carry over.
- 1 Jan 2027: generator scripts/gen_shape_final.py + general ShapeGen modules (lean 5dfd255); one queued job per shape (scripts/shape_job.sh, DICTO "one at a time thru dbb"). **Shape 25 end to end, no hypotheses** (b8325c7; `Gen.Shape25.no_tiling_final : ¬ FillsSpace (affineOct (-u) u v w)` with its kernel-checked frame; axioms standard). Next in queue order: 4, 8, 12, 14, 15, 17, 18, 19, 21 (split K), then remaining K shapes; √D shapes need the Q port; X needs its two-corner final.
- 1 Jan 2027: **all 11 rational-field (K) shapes end to end in Lean, no hypotheses**: 3 (666b540), 25 (b8325c7), 4 (2378cd9), 8 (d2ca27e), 15 (03ceaa1), 21 (ee29274), 12 (fdd61cf), 14 (7672cd2), 17 (72c9628), 18 (f72b505), 19 (29cc329); each `no_tiling_final : ¬ FillsSpace shapeOct`, axioms standard, one queued job each. Generator bound fix faf28dd (ledger). Left for the full converse in Lean: the 18 √D shapes (port of the K bridge to CertQ arithmetic), X (two-corner final), and the KKPR list as a hypothesis of RationalConverse.
- 1 Jan 2027: √D shapes via re-encoding in one simple field F = K(√D) = Q(γ) (ShapeGenQ, gen_shape_final_q.py, lean cde1658): K bridge reused unchanged; new proof only tabA/tableRep_A. Shape Q6 up to Flush builds. Pinning of the root `th` requested before any Final is queued. Covers 13 of 18 √D shapes; N = 60 shapes (10, 11, 20, 23, 24) refused (degree 64, ~1,460-bit coefficients) and need the true pair-arithmetic port.
- 1 Jan 2027: √D shapes end to end in Lean with root pinned (d3dfb66) and frame stated: **Q6 (0325064), Q1 (86feb98), Q7 (b3afc34), Q27 (7f75703)**. Failing kernel checks (false, not errors in the mathematics yet established): Q0, Q2, Q9, Q16, Q22, Q28 (split pieces), Q5, Q13, Q26 (Check) — suspected coefficient bound as for the K frames; agent diagnosing.
- 1 Jan 2027: after the W fix, **Q0 (e15e341), Q2 (d71f597), Q5 (723a165), Q9 (fef8f8b), Q13 (209ca29), Q16 (79a1748), Q22 (a105ecc), Q26 (f28bc5a), Q28 (0224d56)** end to end. **24 of 29 shapes proved in Lean with no hypotheses** (11 K + 13 √D). Left: N = 60 shapes 10, 11, 20, 23, 24; X; the KKPR list.
- 1 Jan 2027: N = 60 shapes (10, 11, 20, 23, 24) — re-encoding measured on Shape 10 and ruled out: rewritten Cert 29 MB (pair cert 0.4 MB), bound ≥ 30,700 bits (vs ≤ 3,785 for the others), elements ~30× larger; F is not abelian, so no better generator. Remaining route: one checker over an arithmetic interface (CertQCore = CertCore line for line apart from arithmetic) and generalise the bridge soundness (~2,900 lines tree level + ~2,000 shape level). Awaiting DICTO's decision (recommended: after the frugal week, from Tue 5 Jan).
- 1 Jan 2027: **Shape X (Sommerville No. 3 octahedron) end to end in Lean, no hypotheses**: `GenX.ShapeX.no_tiling_final` + `shapeOct_frame` (θ = 2cos(π/24), u = √2(−1,1,1), v = √2(1,−1,3), w = √2(1,3,−1)); lean 03c7014, Final built in job shapeX (axioms standard; the job's commit step found Final already committed). Two-corner route: cert1 at u+ → S1, S2; link (true H2: Gram-preserving face matchings, 4 of 144, kernel-checked) → cert2a/2b refute. **25 of 30 (29 shapes + X) done**; left: N = 60 shapes (decision 1 pending), KKPR list.
- 1 Jan 2027: **N = 60 shapes 10, 11, 20, 23, 24 end to end in Lean, no hypotheses**, over the pair arithmetic (no re-encoding): general chain ported to CertQCore pairs (OctConverse/QB/, scripts/qport.py, lean b136935; `CertQ.Gen.OctShape.no_tiling_hP`), per-shape frame in F = K(√D) (scripts/gen_shape_final_p.py, frames ~10 KB, all kernel checks ≤ 17 s); commits 522ea6c, ed9b1ec, 4b0278e, 8a89dc0, f6b5ef0; each `no_tiling_final` + `shapeOct_frame`, axioms standard. **30 of 30 (29 shapes + X) done**; left: the KKPR list (hypothesis of RationalConverse).
- 1 Jan 2027: **the KKPR list in Lean** (lean 849c99e, 480ae87, 9fa4d4c, 09c9846, 0c600f6, 32e7b28, c8c3758; axioms standard): the 29 Table 3 rows outside the 30 survivors fail the edge lemma (`kkpr_table_no_fill`, `kkprTable3_split`); family 2 fills space only at x = π/4 (Y) or π/3, for every real x (`kkpr_fam2_fill`); octahedra whose tetrahedra have the same angles are similar and fill space together (`fills_of_tet_eq`); so every one of the 30 survivor rows and Y is refuted for every octahedron with its angles (`row_*`: kernel-checked match of the row with the shape's table angles, then its `no_tiling_final`); T0 end to end (ShapeT0) and Shape 3 through the general chain. Left for `RationalConverse kkprTable3`: family 1 and x = π/3 give FrameCond (8-V), and the RationalOct → KKPR step.
- 1 Jan 2027: **the rational converse assembled in Lean** (lean 22e7559; axioms standard): `OctConverse.rationalConverse_kkprTable3 : RationalConverse kkprTable3`, i.e. given `KKPRClassification kkprTable3` (KKPR, arXiv:2011.14232, Theorem 1.8, with the 59 rows of Table 3; the one named hypothesis, cited, not proved in Lean), every affine octahedron with all dihedral angles rational multiples of π that fills space satisfies FrameCond (8-V). New: family 1 and family 2 at x = π/3 give FrameCond (`fam1_frameCond`: T(8-V(λ)) is family 1, similar tetrahedra carry the half-diagonals onto each other up to order and sign); RationalOct gives a tetrahedron with rational angles; the 30 survivor rows collected (`survivor_no_fill`). The "if" direction (FrameCond ⇒ fills) is Part IV's `affineOct_fillsSpace` (separate repo, not imported).
