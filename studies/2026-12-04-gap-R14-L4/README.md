# Gap R14 / L4: the λ test on the free-depth Aequi families, the loose step O ⊂ rTI (4 December 2026)

For DICTO, not for publication. Concordance gaps R14 (ranked) and L4 (loose), home #35 (Vajrayana), main priority
(V SF A), DICTO 4 Dec: "4 6 and 8 ok go ahead". Computed on the compute host through the job runner (jobs gapR14s, the
screen, and gapR14c, the certification; logs in `logs/`, last lines `FINAL ok`). Computation, checking and drafting with
Claude (Anthropic).

> **Status box.** Verdict: **closing solid exists (proved possible).** The loose step O ⊂ rTI of the Spheres of Dharma,
> which no golden-cut station (21 Nov), no uniform H₃ permutohedron and no axis-only Aequus of the 31 planes (25 Nov)
> closes, **is closed by fair dice of the free-depth families**: eight certified closing dice, on five two-orbit Ih families (N = 72, 80, 90), each pinned in a bracket of width 2·10⁻⁴ of the family parameter. The closing dice are defined by
> transcendental (solid-angle) equations, so they have no closed form; what is exact is the existence, with a certified
> bracket for the family parameter and the depth. The 9/φ⁴ part of L4 was already settled (stellation-cycle study, 25 Nov);
> the physical build is not mathematics. No paper was changed.

## The test (as defined earlier, not changed)

From study 2026-11-21-gaps-batch-c (item 1) and study 2026-11-25-stellation-cycle (scripts/gaps.py): O = the DICTO
Ogdoecontahedron and rTI = the rectified truncated icosahedron of #35, exact in ℚ(√5), in the Dharma frame (= the dice
frame, five-fold axes along (0, φ, 1)); for a die P with unit normals u_i and depths d_i,
- s₁ = the least scale with O ⊂ s₁P = max over corners o of O and faces i of u_i·o / d_i;
- t₁ = how far s₁P reaches toward rTI = max over corners x of P and facets (n, h) of rTI of n·(s₁x) / h.
The die fits the step iff t₁ ≤ 1 and closes it (touches O and rTI at once) iff t₁ = 1. Fair (an Aequus, DICTO's name):
every face subtends the solid angle 4π/N at the centre (the solid-angle model of the Aequi studies).

## The families tested (free depth)

Certify-extend Part 2(c) (24 Nov) found that fair dice with one face orbit off the symmetry axes come in continuous
one-parameter families: the orbit's direction moves along a mirror arc of the group and the depths follow. Tested here,
every family of this kind that lives in the Dharma frame with the step's own symmetry or Th:
- **Ih, 18 families:** one or two axis orbits (D12, I20, RT30) and a 60-face orbit on one of the three mirror arcs of the
  Möbius triangle D = (0, φ, 1), I = (1, φ², 0), RT = (0, 1, 0);
- **Th, 3 families:** C6, O8 or C6 + O8 and a 12-face orbit on the pyritohedral arc (cos a, sin a, 0);
- **Th, 2 families through Goi** (No.51, Aequus D·I·RT-56, Th 40, the best axis-only fit, t₁ = 0.99707): its D12 or its
  I12 orbit moved along the pyritohedral arc, the other three orbits kept.

## Results

**Screen** (double precision, 199 values of the parameter per family; a locator only, claims nothing):

| family | samples with a fair die | t₁ range | samples that fit (t₁ ≤ 1) | sign changes of t₁ − 1 |
|---|---|---|---|---|
| Ih: D12 + 60 on the arc D-I | 182 of 199 | 0.96097 – 1.22188 | 67 | 1 |
| Ih: I20 + 60 on the arc D-I | 192 of 199 | 0.94898 – 1.07754 | 89 | 2 |
| Ih: RT30 + 60 on the arc D-I | 192 of 199 | 0.98176 – 1.14846 | 34 | 2 |
| Ih: D12 + I20 + 60 on the arc D-I | 191 of 199 | 0.95042 – 1.07849 | 116 | 1 |
| Ih: D12 + RT30 + 60 on the arc D-I | 187 of 199 | 0.94898 – 1.14707 | 78 | 1 |
| Ih: I20 + RT30 + 60 on the arc D-I | 198 of 199 | 0.94898 – 1.06980 | 84 | 2 |
| Ih: D12 + 60 on the arc I-RT | 199 of 199 | 0.95335 – 1.00930 | 181 | 1 |
| Ih: I20 + 60 on the arc I-RT | 185 of 199 | 1.06980 – 1.06980 | 0 | 0 |
| Ih: RT30 + 60 on the arc I-RT | 157 of 199 | 1.06980 – 1.06980 | 0 | 0 |
| Ih: D12 + I20 + 60 on the arc I-RT | 196 of 199 | 0.94898 – 0.95346 | 196 | 0 |
| Ih: D12 + RT30 + 60 on the arc I-RT | 197 of 199 | 0.95604 – 0.99947 | 197 | 0 |
| Ih: I20 + RT30 + 60 on the arc I-RT | 182 of 199 | 1.06980 – 1.06980 | 0 | 0 |
| Ih: D12 + 60 on the arc D-RT | 189 of 199 | 1.01076 – 1.22462 | 0 | 0 |
| Ih: I20 + 60 on the arc D-RT | 199 of 199 | 0.94898 – 1.07776 | 102 | 2 |
| Ih: RT30 + 60 on the arc D-RT | 183 of 199 | 1.00000 – 1.14871 | 0 | 0 |
| Ih: D12 + I20 + 60 on the arc D-RT | 194 of 199 | 0.94898 – 1.08560 | 92 | 1 |
| Ih: D12 + RT30 + 60 on the arc D-RT | 188 of 199 | 1.00000 – 1.14809 | 0 | 0 |
| Ih: I20 + RT30 + 60 on the arc D-RT | 198 of 199 | 0.94898 – 1.06844 | 96 | 2 |
| Th: C6 + 12 on the pyritohedral arc | 187 of 199 | 1.17988 – 1.59031 | 0 | 0 |
| Th: O8 (= I8) + 12 on the pyritohedral arc | 197 of 199 | 1.07095 – 1.25255 | 0 | 0 |
| Th: C6 + O8 + 12 on the pyritohedral arc | 199 of 199 | 1.01312 – 1.24946 | 0 | 0 |
| Th through Goi: D12 moved on the pyritohedral arc (I8 + I12 + RT24 kept) | 199 of 199 | 0.97314 – 1.09559 | 38 | 2 |
| Th through Goi: I12 moved on the pyritohedral arc (I8 + D12 + RT24 kept) | 199 of 199 | 0.98235 – 1.12290 | 24 | 2 |

**Certified (exact in the sense above).** All 8 sign changes on the two-orbit Ih families are certified:

| family (N, corners) | bracket for the parameter s | fair depth of the moving orbit (axis orbit at depth 1) | t₁ at the two ends |
|---|---|---|---|
| D12 + 60 on D-I (72, 110) | [411/625, 3289/5000] | 1.00181402 … 1.00178515 | 1.00001563, 0.99995691 |
| I20 + 60 on D-I (80, 102) | [601/2500, 1203/5000] | 0.96285576 … 0.96289819 | 1.00001911, 0.99995488 |
| I20 + 60 on D-I (80, 102) | [1741/2500, 3483/5000] | 1.01553333 … 1.01553575 | 0.99996882, 1.00001148 |
| RT30 + 60 on D-I (90, 152) | [4427/10000, 4429/10000] | 0.99756130 … 0.99758643 | 1.00004105, 0.99997153 |
| RT30 + 60 on D-I (90, 152) | [6199/10000, 6201/10000] | 1.00903412 … 1.00903472 | 0.99998149, 1.00004005 |
| D12 + 60 on I-RT (72, 140) | [9081/10000, 9083/10000] | 0.97050506 … 0.97050166 | 0.99999101, 1.00001237 |
| I20 + 60 on D-RT (80, 132) | [2833/10000, 567/2000] | 0.96255040 … 0.96258503 | 1.00003390, 0.99998052 |
| I20 + 60 on D-RT (80, 132) | [7917/10000, 7919/10000] | 1.00650142 … 1.00650036 | 0.99995149, 1.00001619 |

For each certified bracket: (1) the combinatorial type is constant on the whole box (every listed corner strictly inside
every other plane, in Arb ball arithmetic; corners of four or more planes are allowed only on a symmetry axis whose
stabiliser permutes their planes, which forces them for every member); (2) the Krawczyk test holds on every piece of the
bracket (100 pieces, each with its own depth box, consecutive boxes chained), so the fair depth d(s) exists, is unique in
the boxes and is continuous; (3) t₁ at the two ends lies on opposite sides of 1 (Arb enclosures of width about 1e-58,
with O and rTI exact in ℚ(√5)). By the intermediate value theorem some member s* in the bracket has t₁ = 1 exactly: at
scale s₁ it holds O and touches rTI from inside. Every face of it has solid angle exactly 4π/N (the 60 moving faces by
the fairness equation, the axis faces because the rest of 4π is shared equally by symmetry).

**Not certified (listed).** The crossings on families with three or more orbits (two or more free depths) and on the two
Goi families: 11 crossings, on Ih: D12 + I20 + 60 on the arc D-I near s = 0.415; Ih: D12 + I20 + 60 on the arc D-RT near s = 0.52; Ih: D12 + RT30 + 60 on the arc D-I near s = 0.605; Ih: I20 + RT30 + 60 on the arc D-I near s = 0.205; Ih: I20 + RT30 + 60 on the arc D-I near s = 0.63; Ih: I20 + RT30 + 60 on the arc D-RT near s = 0.245; Ih: I20 + RT30 + 60 on the arc D-RT near s = 0.725; Th through Goi: D12 moved on the pyritohedral arc (I8 + I12 + RT24 kept) near s = 0.17; Th through Goi: D12 moved on the pyritohedral arc (I8 + I12 + RT24 kept) near s = 0.36; Th through Goi: I12 moved on the pyritohedral arc (I8 + D12 + RT24 kept) near s = 0.755; Th through Goi: I12 moved on the pyritohedral arc (I8 + D12 + RT24 kept) near s = 0.875. They need a Krawczyk test in two or three depths, not built here; they are candidates only.

**Near misses.** On the arcs D–RT the families RT30 + 60 and D12 + RT30 + 60 come down to t₁ = 1.0000000000000002 in
double precision at the end of the arc (the moving orbit merging into RT30): a limit, not a member; not claimed.

## Controls

- Positive: Goi (No.51) on both Goi families reproduces t₁ = 0.99707 and 108 corners (25 Nov screen); every certified
  bracket passes the type, Krawczyk and chaining checks.
- Negative: on D12 + 60 (arc D–I) the bracket [0.6560, 0.6562], before the crossing, gives t₁ > 1 at both ends and is
  not reported as a sign change.

## Credits and sources

The test, the stations O and rTI and the loose step are #35's and the 21/25 Nov studies'; the Aequi, their fairness
model and the families are DICTO's programme (studies 2026-11-19-aequi-complete, 2026-11-24-aequi-certify-extend).
Methods: Van Oosterom and Strackee (1983) solid angles; Krawczyk (1969) interval Newton test; Arb (Johansson) through
python-flint; the fair-by-continuity idea of tuning depths between face kinds is Diaconis and Keller's (1989), the
solid-angle fairness model Rawlins' (US patent 11033806), as credited in the certify-extend study. Concordance
cross-check (`crosscheck.py "loose step" "rTI" "Goi"`): the step appears in #35 (home; its Version 4 draft with the station table, papers/progenitors-2), #44 (Collected Works: "the last loose step is closed by a new solid that touches both", which refers to the earlier step RT ⊂ I·φ³ closed by the DICTO Metaxyhexecontahedron, not to O ⊂ rTI), #54, the Concordance rows R14, L4 and the 25 Nov waiting row; no other link.

## Proposal for #35's next version (not written into the paper)

In the open point "the loose step O ⊂ rTI", after the station table: "The step is closed by fair dice. Moving one face
orbit of a fair die off the symmetry axes gives continuous families of fair dice (the Aequi studies). On five such
icosahedral families, one axis orbit with 60 faces on a mirror arc (N = 72, 80, 90), the reach t₁ of the die that holds O
passes through 1, and at eight certified places a member holds O and touches rTI from inside, every face subtending exactly
4π/N (Krawczyk test and ball arithmetic; the members are fixed by transcendental equations, so they are located, not given
in closed form; study 2026-12-04-gap-R14-L4). The first, on D12 + 60 along the arc from a five-fold to a three-fold axis, lies
at s in [0.6576, 0.6578]." DICTO to choose whether one of them gets a name as the step's closing solid (decision 3).

## Files

- `scripts/screen.py` (double-precision screen), `scripts/certify.py` (Arb + Krawczyk certification of one bracket),
  `scripts/certify_all.py` (all two-orbit crossings, negative control), `scripts/run_screen.sh`, `scripts/run_certify.sh`.
- `data/screen.json` (23 families × 199 samples), `data/certify.json` (certified brackets, enclosures, listed
  crossings), `data/stations.json` (O, rTI exact; copy from the stellation-cycle study).
- `logs/gapR14s.log`, `logs/gapR14c.log`.

## Name (5 Dec): Penta-die
DICTO named the first certified closing die "Penta-die": all 72 faces are pentagons (12 regular, on the dodecahedron's face directions;
60 congruent irregular ones), 110 corners (80 of degree 3, 30 of degree 4); render RENDER-closing-die.png.
- 5 Dec (DICTO: "can we break it down into a heptahedron?"): the Penta-die's mirror planes cut it into 120 congruent pieces (5 faces each:
  2 triangles, 3 quadrilaterals). Two of them joined across the mirror through a three-fold axis I and a two-fold axis RT make a
  HEPTAHEDRON (2 triangles, 4 quadrilaterals, 1 hexagon): the Penta-die = 60 congruent heptahedra, each a mirror pair of the smallest
  pieces. Other unions: across D-I or D-RT: hexahedra; wedges round the 2-, 3-, 5-fold axes: 10, 9, 11 faces. (Double precision.)
- 5 Dec (DICTO: "it looks very Goldbergesque"; "1 ok"): shape type of the Penta-die. (V, E, F) = (110, 180, 72), corners of degree 3 (80) and 4 (30, on
  the two-fold axes), 72 pentagons (12 regular on the five-fold axes), mirror-symmetric (Ih). Its dual: (72, 180, 110), 72 corners of degree 5,
  80 triangles + 30 quadrilaterals. NOT among the standard Conway operations on the dodecahedron or icosahedron with 180 edges (bevel (120,180,62),
  meta (62,180,120), and the two-step combinations of truncate, kis, ambo, join: (92,180,90), (90,180,92)); not the pentagonal hexecontahedron
  (60 faces, chiral); not a Goldberg polyhedron (1937: 12 pentagons + hexagons, all corners of degree 3) — the resemblance DICTO saw: same
  backbone of 12 pentagons on the five-fold axes, the same Michael Goldberg. Not yet checked: G. W. Hart's extended operators and other
  catalogues. Wording for #35: "an all-pentagon icosahedral die; its 12 regular pentagons sit as in Goldberg's polyhedra (1937), but its other
  60 faces are pentagons, with 30 corners where four faces meet; its type is not among the standard Conway operations on the dodecahedron".
- 5 Dec, Hart check: the Penta-die's counts match the QUINTO operator of extended Conway notation (who introduced it is NOT yet confirmed; earlier wording 'Hart's quinto' corrected the same evening) on the dodecahedron: qD has (V, E, F) =
  (V + 3E, 6E, F + 2E) = (110, 180, 72), faces 12 + 60 pentagons, corners 20 + 60 of degree 3 and 30 (the edge midpoints) of degree 4 —
  exactly the Penta-die's (80 of degree 3, 30 of degree 4 on the two-fold axes). So its shape type is most likely the quinto dodecahedron
  (credit: the quinto operator's originator, to be found; formulas as given on the Wikipedia semioperator pages, mirror, to be checked against Hart's own page or Antiprism's
  conway program). Still to do: a full corner-face isomorphism check (counts and degrees match; the incidence pattern itself not yet compared).
  So the Penta-die = a fair (equal-solid-angle) realisation of the quinto dodecahedron; the earlier "not among standard operations" line holds
  only for the basic operators, not for Hart's extended set.
- 5 Dec (DICTO: "its Vacuus may be of interest too"): the Penta-die's Vacuus (planes through the centre and each edge): 180 edges lie in
  45 planes, of which 15 are the icosahedral mirrors (all 15) and 30 are not (4 edges per plane on average). Centre pyramids: 72 (one per
  face: 12 regular pentagonal + 60 irregular); heptahedra: 60 (mirror pairs); the two counts do not match (DICTO's presumption), as the
  heptahedra cut across faces. Double precision.
