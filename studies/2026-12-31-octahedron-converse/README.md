# The octahedron converse: which affine octahedra fill space alone? (31 Dec 2026)

**Status box.** DICTO's conjecture: an affine image of the regular octahedron, Oct = conv{c ± u, c ± v, c ± w}, fills space
alone only if it satisfies the rhombohedral frame condition, that is, only if it is a similar copy of Goldberg's 8-V.
The "if" half is proved in Lean (Part IV, branch v3-affine-oct, `affineOct_fillsSpace`). This study proves the converse
exactly for every octahedron whose dihedral angles are all rational multiples of π, except 28 shapes (27 sporadic shapes
and Y). Of those 28, 27 are refuted numerically only and 1 is undecided. It also settles exactly every one of DICTO's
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
3. *Rational case (exact, apart from the corner certificates in 3d).* Call Oct rational when all six dihedral angles are
   rational multiples of π. Equivalently, T is rational, so T is in KKPR's list.
   - Family 1 (Hill) = 8-V: all members fill space (Lean).
   - Family 2, (5π/6 − x, π/6 + x, 2π/3 − x, 2π/3 − x, x, x), π/6 < x ≤ π/3, checked for **every real x**:
     the Gram determinant vanishes identically, and the edge test (below) holds only at x = π/4 and x = π/3. At π/3 the
     tetrahedron is (π/2, π/2, π/3, π/3, π/3, π/3), the same as Hill's member at x = π/3, so the octahedron is the 90°
     8-V (four tetrapaks). At π/4 it is a new candidate, **Y**, with octahedron angles 75°, 105°, 105°, 105°, 135°, 135°.
     So no member with irrational x passes.
   - The 59 sporadic tetrahedra, parsed from the paper's Table 3: the angle multisets agree with KKPR's data file, and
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
     * The other 28 (27 sporadic shapes and Y): **NUMERICAL ONLY** (50-digit search, `numcorners.py`). 27 of them,
       Y included, each have a corner with no surround. The sporadic shape (6, 12, 10, 10, 15, 18), N = 30 (Bol'shakov's
       T3), is undecided: one corner has 6 surrounds and 2 FLEX states, and the other two corners hit the cap of 4,000
       states. These shapes have no corners in a multiquadratic field, so the exact search does not apply as written.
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
What is left: **affine octahedra with at least one irrational dihedral angle, outside Hill's family**, plus the 28
rational shapes above (27 without an exact certificate, and T3, which is undecided even numerically).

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
search from tetrahedron angles). `results/`: the outputs of each script (`numcorners.txt` is numerical).
All runs: python3 with sympy and mpmath; the KKPR text comes from `pdftotext -layout` of arXiv:2011.14232.

Credit: 8-V is Goldberg's; the conjecture is DICTO's; the rational-tetrahedron list is KKPR's (family 1 Hill's).

## T3 numerical run (31 Dec, job octT3num1)
KKPR sporadic (6, 12, 10, 10, 15, 18), N = 30, octahedron angles 72, 90, 108, 120, 144: corner u+ (132 deg) "done c0 f0" with the cap
raised to 2,000,000 (76 s): NUMERICALLY REFUTED (a corner with no surround, 50-digit search). w+ still running. So all 28 rational
shapes without an exact certificate now have a numerically refuted corner; the exact versions need the corner search over
cyclotomic fields.
