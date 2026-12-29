# Goldberg Revisited: Knowns and Unknowns — step 1, first slice: the space-filling pentahedra (5 Dec 2026)

**Known, new, question.** Michael Goldberg tabulated the known convex space-filling pentahedra in Table II of *The space-filling
pentahedra*, J. Combin. Theory A 13 (1972) 437-443 (parts 1-2, 13 entries), and *The space-filling pentahedra II*, J. Combin.
Theory A 17 (1974) 375-378 (part 3, 6 entries). Every construction below is his. New here is only the checking: every one of
the 19 entries is rebuilt exactly from his own construction and compared with his table cell by cell (342 cells, angle sums,
figure formulas). For each entry the study gives an exact tiling certificate and an exact Dehn invariant. The question answered:
which printed values of Table II are right, which are misprints, and does every piece tile as he says? Answer: all 19 pieces
tile exactly as his constructions say (FINAL ok). Table II has 25 printed cells that disagree with his own construction, in 9
entries, plus 2 wrong angle-sum entries and 4 wrong statements in the text, listed in **Findings**. One finding bears on our
own work: the TRD trapezoid pyramid is exactly Goldberg's 5-II-0 (rhombus angle 120°). Step 2a missed this because it read the
misprinted cells.

Purpose (DICTO's title, *Goldberg Revisited: Knowns and Unknowns*): measure every space-filler in Goldberg's catalogue (11 papers,
1972-1982) with our own exact construction and check it, in Lean later; our own finds credited separately. This is the first slice
(pentahedra). The map of all eleven papers is `../2026-12-05-residual-goldberg/README.md`.

Pass condition: for every entry (i) the piece is built from Goldberg's stated construction, with free parameters as symbols;
(ii) each printed length/angle/sum is compared exactly; (iii) a tiling certificate passes in exact rational arithmetic;
(iv) the Dehn invariant is computed exactly and is zero. Items (iii)-(iv) are pass/fail controls. A table disagreement in (ii)
is recorded as a finding, not a failure.

## How to run

`python3 scripts/pentahedra.py` (needs sympy; about 15 s). Output:
`data/run.log` (full cell-by-cell printout), `data/pentahedra.json` (all coordinates, symbolic coordinates, verdicts, certificate
pieces and lattices). Last line: `FINAL ok`. `python3 scripts/pentahedra.py 5-XI` runs one entry and writes
`data/pentahedra-partial.json` instead.

## Method (all exact)

- **Coordinates.** Points are rational vectors in a basis with a rational Gram matrix G. G is the identity, or the basis
  b1 = (1,0,0), b2 = (1/2, √3/2, 0), b3 = (0,0,1) of the equilateral prism of edge e = 1 (entries 5-XI to 5-XIV). Squared lengths
  are rational, and cos² of every dihedral angle is rational.
- **Construction with symbols.** Each piece is a formula in Goldberg's free parameters (sympy symbols). The check: every face
  is planar identically in the parameters, and edges that the table gives the same letter have identical squared lengths.
- **Table check** at a rational representative and again at a second rational point (the verdicts agree at both points for all
  19 entries). Each Greek letter or length letter is defined from one *defining cell* (named in `data/run.log`). Every other
  cell is then compared exactly. Angles are compared as linear forms over Q in the basis angles T_i = arccos(rational surd)
  plus rational multiples of π. Each relation is proved by an exact cosine identity (zero tested by minimal polynomial), with a
  60-digit numerical check to pick the branch. A dihedral angle is a rational multiple of π exactly when cos 2θ is in
  {0, ±1/2, ±1}, by Niven's theorem (cos²θ is always rational here).
- **Tiling certificate.** The pieces of one period and the period lattice. The checks: (1) every piece is congruent to the
  representative: a vertex bijection keeps all pairwise squared distances under G, and the orientation sign tells direct from
  mirror; (2) the interiors are pairwise disjoint modulo the lattice, by the separating-axis test over face normals and the
  cross products of edge pairs (the test is complete for convex polytopes; candidate translates are pre-filtered by bounding
  boxes in lattice coordinates); (3) the piece volumes add up to |det(lattice)|. Disjoint interiors with full volume per period
  give a tiling. Wherever Goldberg names the filled region (n copies filling a parallelepiped in 1972, p copies filling a
  triangular prism in 1974), the study also checks that the pieces lie inside that region, are disjoint, and fill its volume
  with exactly n (p) pieces.
- **Dehn invariant** D = Σ ℓ_e ⊗ θ_e in R ⊗_Q (R/Qπ). Each angle is written by the exact relations above as Σ q T_b + rπ, so
  D = Σ_b L_b ⊗ T_b with L_b = Σ q ℓ_e. D = 0 is proved when every L_b is exactly 0; independence of the T_b is never needed.
  A space-filler must have D = 0 (H. Debrunner, Arch. Math. 35 (1980) 583-587), so this is a control.

## Per-entry results

Representative coordinates are in the basis of the stated G (Gram matrix GP for 5-XI to 5-XIV, O1 = (0,0), O2 = (1,0),
O3 = (0,1) the prism edges). "Table" counts printed cells (lengths + angles; defining cells included) and lists the cells that
differ. Every certificate passed. In every certificate the pieces are directly congruent to the representative ("direct").

| symbol | Goldberg's name | construction (his) | parameters → representative | representative corners | table | certificate (pieces / period) | Dehn |
|---|---|---|---|---|---|---|---|
| 5-I | Triangular prism | oblique triangular prism | B=(b1,0,0), C=(c1,c2,0), lateral d → (4,1,3; 1,1,3) | A(0,0,0) B(4,0,0) C(1,3,0) D(1,1,3) E(5,1,3) F(2,4,3) | 17/18; CA angle | ok, 2 pieces (P and its half-turn about an axis ∥ d); his n = 2 parallelepiped also checked (P + point-reflected copy, opposite hand) | 0 |
| 5-II-1 | Truncated prism (1/2 of doubly truncated rhombic prism) | rhombic prism, ends z = sx and z = 2h0 − sx (half-turn images), halved by the diagonal plane | p,q,s,h0 → 2,1,1/4,3/2 (u = 2, a = 1) | A(−2,0,−1/2) B(0,1,0) C(2,0,1/2) D(−2,0,7/2) E(0,1,3) F(2,0,5/2) | 14/18; DE, FD lengths; DE, EF angles | ok, 4; n = 4 parallelepiped ✓ | 0 |
| 5-II-0 | Trapezoidal pyramid | 5-II-1 with u = 0 | p,q,s → 2,1,1/4 | A(−2,0,−1/2) B(0,1,0) C=F(2,0,1/2) D(−2,0,3/2) E(0,1,1) | 14/18; same 4 cells | ok, 4; n = 4 ✓ | 0 |
| 5-III | Rhombic pyramid | rhombohedron exploded from its centre (6 face pyramids) | u=(r,s,s) cyclic → r,s = 3,1 | E(5/2,5/2,5/2) A(0,0,0) B(3,1,1) C(4,4,2) D(1,3,1) | 14/16; BC, DA angles | ok, 6; n = 6 rhombohedron ✓ | 0 |
| 5-IV | Rhombic pyramid (1/3 of rhombohedron) | pyramids from one 3-fold vertex to the three far faces | r,s → 3,1 | E(0,0,0) A(5,5,5) B(4,2,4) C(1,1,3) D(2,4,4) | 12/12 (4 apex lengths not printed) | ok, 3; n = 3 ✓ | 0 |
| 5-V | Truncated prism (1/2 of regular sphenoid) | Sommerville No. 1 cut midway between its two edges of length 2 | none | A(−1,0,0) B(−½,½,½) C(−½,−½,½) D(1,0,0) E(½,½,½) F(½,−½,½) | 18/18 | ok, 12 (No. 1 honeycomb, BCC period, det 4) | 0 |
| 5-VI-1 | Truncated prism (1/2 of 5-V) | 5-V cut by a plane x = ky through its 2-fold axis (a = k/2) | k → 1/3 | A,B,C as 5-V; D(0,0,0) E(1/6,½,½) F(−1/6,−½,½) | 15/18; DE, EF, FD lengths | ok, 24 | 0 |
| 5-VI-0 | Rhombic pyramid (1/2 of 5-V) | k = 1 | none | A,B,C as 5-V; D(0,0,0) E(½,½,½) C=F | 13/18 as printed; 16/18 with radicals restored; DE, FD lengths | ok, 24 | 0 |
| 5-VII | Truncated prism (1/2 of 5-V) | 5-V cut by its mirror plane y = 0 | none | A(−1,0,0) B(−½,0,½) C(−½,½,½) D(1,0,0) E(½,0,½) F(½,½,½) | 18/18 | ok, 24 | 0 |
| 5-VIII-1 | Truncated prism (1/4 of trapezoidal prism) | Fig. 1: trapezoid prism with square end view; cut AB, then each half cut by a diagonal plane of the end square through its 2-fold axis | h, cot θ, W → 1, 1/2, 4 (u = 5/4, a = 1/2) | A(0,0,0) B(0,1,0) C(½,0,1) D(7/4,0,0) E(9/4,1,0) F(7/4,0,1) | 16/18; AB, FD angles | ok, 8; n = 8 parallelogram prism ✓ | 0 |
| 5-VIII-0 | Trapezoidal pyramid (1/4 of trapezoidal prism) | u = 0 (W = 3h cot θ) | h, cot θ → 1, 1/2 | A(0,0,0) B(0,1,0) C=F(½,0,1) D(½,0,0) E(1,1,0) | 16/18; AB, FD angles; Σ | ok, 8; n = 8 ✓ | 0 |
| 5-IX | Trapezoidal pyramid (1/2 of special 5-III) | cube-centre pyramid cut through apex and altitude | a → 1/2 | A(−1,½,−1) B(1,−½,−1) C=F(0,0,0) D(−1,−1,−1) E(1,−1,−1) | 18/18 | ok, 12; n = 12 cube ✓ | 0 |
| 5-X | Trapezoidal pyramid (1/2 of special 5-IV) | special 5-IV (rhombohedron (−1,1,1) cyclic) cut through apex and altitude | t = a/√3 → 1/4 | A(¾,5/4,¾) B(5/4,¾,−¾) C=F(0,0,0) D(0,2,0) E(1,1,−1) | 18/18 | ok, 6; n = 6 ✓ | 0 |
| 5-XI | Truncated pyramid (1/2 of symmetric tetrahedron) | 1974 Fig. 1: family-1 tetrahedron AD′C′D cut through its axis X-X, not through an edge | a, λ = C′B/c → 1/2, 1/3 (e = 1) | A(0,0,0) B(0,⅔,⅔) C(0,0,¾) D(1,0,½) E(½,½,¾) F(⅔,0,5/6) | 18/18; Fig. 1 b², c² ✓ | ok, 12 (screw columns); 6 per prism period | 0 |
| 5-XII | Truncated prism (augmented sym. tetrahedron) | 1974 Fig. 2: AD′ lengthened by h, BE′, CF′ of length h | a, h → 1/2, 1 | A(0,0,0) B(1,0,½) C(0,1,1) D(0,0,5/2) E(1,0,3/2) F(0,1,2) | 16/18; DE, EF lengths | ok, 6; p = 3 ✓ | 0 |
| 5-XIII-1 | Truncated prism (1/2 of 5-XII) | 5-XII cut through its axis Y-Y, meeting BE′, CF′ | a, h, k → 1/2, 1, 1/3 | A(0,0,0) B(1,0,½) C(0,1,1) D(0,0,5/4) E(1,0,7/6) F(0,1,4/3) | 18/18 | ok, 12; p = 6 ✓ | 0 |
| 5-XIII-0 | Trapezoidal pyramid | k = 0 | a, h → 1/2, 1 | A(0,0,0) B(1,0,½) C=F(0,1,1) D(0,0,5/4) E(1,0,3/2) | 18/18 | ok, 12; p = 6 ✓ | 0 |
| 5-XIV-1 | Truncated prism | 1974 Fig. 3: three per screw period (120°) of an equilateral prism | p = √(a²−e²), q = √(b²−e²), f → 1/2, 1, 1/3 | A(0,0,0) B(1,0,½) C(0,1,3/2) D(0,0,7/3) E(1,0,10/3) F(0,1,11/6) | 18/18; Fig. 3 relation, g, h ✓ | ok, 6; p = 3 ✓ | 0 |
| 5-XIV-0 | Trapezoidal pyramid | f = 0 | p, q → 1/2, 1 | A(0,0,0) B(1,0,½) C=F(0,1,3/2) D(0,0,2) E(1,0,3) | 18/18; g, h ✓ | ok, 6; p = 3 ✓ | 0 |

Totals: 19/19 entries built. Table cells: 309 match, 25 differ, 4 not printed (5-IV apex lengths). Sums: 18/19 printed Σ agree
with the construction. Certificates: 19/19 ok. Dehn: 19/19 zero. Chirality: 5-II-1, 5-II-0, 5-III, 5-IV, 5-V, 5-VII are
achiral; the others are chiral, and in every certificate above they tile with directly congruent copies only.

## Findings (each quoted with page; values are exact; scans in `figures/`)

1. **5-I, 1972 p. 439.** Printed angles AB β, BC α, CA **β**, DE π−β, EF π−α, FD π−γ. The two bases are parallel, so
   angle(CA) + angle(FD) = π for every triangular prism. The printed CA = β makes his own row add to 4π + β − γ, not the printed
   48π/12. Correct: **CA = γ**. The printed Σ = 48π/12 is right.
2. **5-II-1 and 5-II-0, 1972 p. 439.** Printed DE (b, π−γ), EF (c, γ), FD (c, π/2). In the construction (half of the doubly
   truncated rhombic prism; the two halves are exchanged by the half-turn A↔D, C↔F), the true values are **DE (c, γ),
   EF (c, π−γ), FD (b, π/2)**. Reason: the face ACFD is carried onto itself, so FD = CA = b, and the top triangle is the
   half-turn image of the bottom one. An angle π−γ at DE with π/2 at CA would force the end planes to be parallel, which
   contradicts AD ≠ CF. The other 14 cells and Σ (48π/12; 48π/12 − α/2) match.
3. **5-III, 1972 p. 439.** Printed AB, BC = π/4 − α and CD, DA = π/4 + α. The printed row itself has EB = ED (b, π−β), and the
   pyramid has a mirror through E, A, C. So the two base edges at A carry one angle, and the two at C carry the other:
   **AB = DA = φ/2, BC = CD = (π−φ)/2** (φ = rhombohedron dihedral angle at its 3-fold vertex). BC and DA are exchanged in print.
4. **5-VI-1, 1972 p. 440.** Printed DE √3/2, EF 1, FD √2/2. Exact: **DE = FD = √(a² + 1/2), EF = √(1 + 4a²)**. DE = FD
   always, because the 2-fold axis fixes D and exchanges E and F. The printed EF and FD hold only at a = 0, the printed DE only
   at a = ±1/2. All angles (with α ≔ π/2 − angle DE) and Σ = 47π/12 match.
5. **5-VI-0, 1972 p. 440.** Lengths printed without radicals: "3/2, 1, 3/2, 6/2, 2, 6/2, 1, 1, 0". Exact: √3/2, 1, √3/2,
   **√3/2**, √2, **√3/2**, 1, 1, 0. With the radicals restored, AB, CA and EF match; **DE and FD ("6/2", or √6/2) are wrong**
   under either reading. All angles and Σ = 44π/12 match. Name: its only quadrilateral face ABED has sides √3/2, 1, √3/2, 1,
   a parallelogram, **not a rhombus**, so "Rhombic pyramid" does not fit.
6. **5-VIII-1 and 5-VIII-0, 1972 p. 440.** Printed angles AB π/2, CA π−α, DE α, FD π/2. In the Fig. 1 construction,
   **AB = θ, CA = π/2, DE = π/2, FD = π − θ** (θ the trapezoid base angle; ABC lies in the leg plane, DEF in the vertical
   cut AB). The printed angle row matches the construction with B↔C and E↔F exchanged (α = π − θ). The printed length row
   matches as printed. BC = β = θ + π/4 and EF = π − β match.
7. **5-VIII-0 Σ, 1972 p. 440.** Printed **48π/12**. His own row (CF has no angle) adds to **45π/12**, and the construction
   gives 45π/12. Also, AD and BE are printed "u+a, u+2a" although u = CF = 0 here (they are a, 2a).
8. **5-XII, 1974 p. 376.** Printed lengths DE **b**, EF **c**. Exact: **DE = c, EF = b**. The half-turn about Y-Y maps
   A↔D′, B↔F′, C↔E′, so DE ↔ CA = c and EF ↔ BC = b. The printed angles (DE π/2, EF π−α) are right, so only the two lengths
   are exchanged.
9. **Text, 1972 p. 441: "The trapezoid base of 5-II-0 can be made into a square. This special case can be obtained by
   exploding a cube from its center…"** Impossible: for every member, the parallel sides of the base are AD = 2a and BE = a
   (ratio 2 : 1, in the table and in the construction). The cube's centre pyramid is the member u, v, w = 2e1, 2e2, 2e3 of
   **5-III**, which the next paragraph of the same page says correctly (base edges 2, apex edges √3: checked).
10. **Text, 1972 p. 441: "the rhombic base of 5-VI can be made into a square to produce a square pyramid."** 5-VI-0 has no
    free parameter and its base is not a rhombus (finding 5). 5-VI-1 is a truncated prism, not a pyramid.
11. **Text, 1972 p. 442: "each of the sums of the dihedral angles … (except for 5-III and 5-II-0) meets this requirement"**
    (rational multiple of π). 5-III's printed sum 44π/12 is rational; the only printed irrational sum in parts 1-2 is
    5-II-0's. Naming 5-III as an exception is inconsistent with the table.
12. **1974 p. 376, column p.** The right edge of Table II part 3 is cut off in the copy held (`figures/goldberg1974-p376-…`).
    The p value for 5-XI is not legible. The construction gives **p = 6** (six halves per screw period of the prism), and our
    region check passes with 6. The step-1 map (`../2026-12-05-residual-goldberg/README.md`, G74b) lists "p 1" for 5-XI.
    That reading is not supported.
13. **Our own solid (backtrack; correction to step 2a).** The TRD trapezoid pyramid (half of shape (c) of 2026-12-04 by its
    mirror plane through A, F, G) is **congruent to Goldberg's 5-II-0 with rhombus angle α = 120°** (p² = 1/12, s² = 1/2).
    All ten squared distances {1/6, 3/8 ×4, 1/2 ×2, 2/3, 17/24 ×2} agree under the vertex map A→F, B→B, C→A, D→G, E→C
    (script, `trd_trapezoid_pyramid_check`). Step 2a excluded it by reading the printed 5-II-0 cells DE, EF, FD, which are the
    misprints of finding 2. In the true construction the two ends carry the same dihedral angles, as in the pyramid. So the
    pyramid is a tabulated Goldberg pentahedron (1972), not only a consequence of his 6-II-0 (1977). It must be credited to
    5-II-0 in any write-up.
14. **Ambiguity, 5-I, 1972 p. 439 "Three angles and a length".** A triangular prism up to similarity has 5 free parameters
    (triangle shape 2, lateral vector 3), with 6 if the scale is counted. The printed four does not say which quantities are
    counted. Recorded as an ambiguity, not a misprint.
15. **Hand.** 5-I as Goldberg fills the parallelepiped (n = 2) uses a point-reflected copy, which is the mirror image of a
    chiral prism (checked: hands direct + mirror). Directly congruent copies also tile, by columns along the lateral edges with
    every second column turned by a half-turn about the lateral direction (the certificate above). Everything else in Table II
    tiles with directly congruent copies in Goldberg's own construction.

Matches worth stating: every other printed cell (309 of 334), every 1974 figure formula (b² = e² + a², c² = e² + 4a² of
Figs. 1-2; √(a²−e²) + √(b²−e²) = √(c²−e²), g and h of Fig. 3), every printed n and p that we reproduced (5-I, 5-II-1, 5-II-0,
5-III, 5-IV, 5-VIII-1, 5-VIII-0, 5-IX, 5-X, 5-XII, 5-XIII-1, 5-XIII-0, 5-XIV-1, 5-XIV-0), the text's 5-IV claim (two Sommerville
No. 1 with base √3 and apex edges 2, √3, 2, √3: checked, both halves have edges 2, 2 opposite and four √3), and the 5-III
square-pyramid claim.

## What is left for later steps

- Goldberg's n for 5-V (6), 5-VI-1 (12), 5-VI-0 (12) and 5-VII (12): our certificates use the Sommerville No. 1 honeycomb
  (12 or 24 pieces per BCC period of volume 4). We did not reconstruct the parallelepiped of volume 2 that n implies.
- Text claims not checked here: "a square pyramid of type 5-III can be made by joining two tetrahedra of type Sommerville No. 3"
  (Table I belongs to the tetrahedra slice).
- 1974 §3, the hexahedra from a cut of 5-XII that misses BE′, CF′ (later 6-XV), and §6, the square-prism and hexagonal-prism
  screw divisions: hexahedra/octahedra slices.
- Lean: `LEAN.md` in this folder (separate work, same day) proves that a checked tiling certificate tiles space and applies
  it to the cube centre pyramid (5-III, cube case). Our 19 certificates are finite rational data (pieces, lattice) ready to
  feed it. Note: 5-XI to 5-XIV are given in the non-orthonormal prism basis (Gram matrix GP), and the Lean check expects
  orthogonal motions, so those need a change of basis or a Gram-matrix version. Not started: Lean instances for the 19 pieces,
  the Dehn computations in Lean, Palomar entries.
- Completeness of Table II (Goldberg 1972 p. 442, 1974 §6: "It is still not known whether all the space-filling pentahedra have
  been found") is not addressed here.
- Route findings 2 and 13 to the 2026-12-04 / step-2a write-ups (credit line) and record the results in the Concordance.

## Sources (opened 5 Dec 2026)

M. Goldberg, The space-filling pentahedra, J. Combin. Theory A 13 (1972) 437-443 (library PDF, all 7 pages; Table II and
Fig. 1 read at 400-800 dpi). M. Goldberg, The space-filling pentahedra II, J. Combin. Theory A 17 (1974) 375-378 (library PDF,
all 4 pages; Table II part 3 and Figs. 1-3 at 400 dpi). M. Goldberg, Three infinite families of tetrahedral space-fillers,
J. Combin. Theory A 16 (1974) 348-354 (summary in the step-1 map; the family-1 tetrahedron as used here, A..D at heights 0, a,
2a, 3a on the prism edges in turn). D. M. Y. Sommerville (1923), Sommerville No. 1, as given in Goldberg 1972 Table I. Methods
used, all standard and not ours: Dehn invariant (M. Dehn, Math. Ann. 55 (1902) 465-478); zero Dehn invariant for space-fillers
(H. Debrunner, Arch. Math. 35 (1980) 583-587; cited, not reopened here); Niven's theorem on rational values of cosine at
rational multiples of π; the separating-axis test for convex polytopes.

Our earlier work: `../2026-12-05-residual-goldberg/` (step-1 map, step 2a); `../2026-12-04-torus-sat-batch/` (TRD shapes).

---

# Hexahedra (1977, 1980, 1976) — step 1, second slice (5 Dec 2026)

**Known, new, question.** Michael Goldberg tabulated the convex space-filling hexahedra in *On the space-filling hexahedra*,
Geom. Dedicata 6 (1977) 99-108 (table pp. 100-103: 28 symbols, each with a drawing, the number of edges, a name and the method,
"1/n of ..."; text §§3-10 pp. 103-106). He added 6-XXI in *Some overlooked convex polyhedral space-fillers*, Geom. Dedicata 9
(1980) 375-379, and three of the 1977 entries first appear in *Several new space-filling polyhedra*, Geom. Dedicata 5 (1976)
517-523 (the clam, its halves, the half of the diamond-seven). Every construction below is his. New here is only the checking:
each entry is rebuilt exactly from his text, every printed cell is compared with the construction, and each piece gets an
exact tiling certificate and an exact Dehn invariant. The question answered: which printed cells and text statements hold, and
does every piece tile as he says? Answer: 26 pieces rebuilt, 25 from his constructions and 6-XX-0 by us (27 of the 29 symbols, since 6-XX-0-s is 6-XX); all 26 tile
(FINAL ok); all Dehn invariants are zero. Of 108 checked cells, 106 match and 2 differ: the 6-XIV edge count (with its Euler
vertex count). (Corrected 9 Dec: the 6-X caption reads "1/3 of cube" at 600 dpi, which matches; it was first read as 1/4.) The text has 6 further misstatements, and 2 statements need a narrower scope (**Findings**). Two symbols, 6-XX-1 and 6-XX-2, could
not be rebuilt: the text gives no construction for them. 6-XX-0 is rebuilt as our own reconstruction (marked). The TRD hexahedron
is exactly 6-II-0 with rhombus angles 120°/60° and s = 1/√2.

Pass condition (as for the pentahedra): (i) piece built from Goldberg's stated construction, free parameters as sympy symbols,
two rational points; (ii) every printed cell compared exactly; (iii) tiling certificate in exact rational arithmetic; (iv) exact
Dehn invariant, zero. (iii)-(iv) are pass/fail controls. A disagreement in (ii) is a finding, not a failure.

## How to run

`python3 scripts/hexahedra.py` (needs sympy; about 15 s; it imports the exact machinery of `scripts/pentahedra.py`). Output:
`data/hexahedra-run.log` (full printout), `data/hexahedra.json` (symbolic vertex formulas, coordinates, cells, Dehn data,
certificate pieces and lattices, all extra checks). Last line: `FINAL ok`. `python3 scripts/hexahedra.py 6-XV` runs one entry and
writes `data/hexahedra-partial.json`.

## Method (differences from the pentahedra slice)

- **The 1977 table prints no lengths or angles.** Its cells are: the drawing, the number of edges, the name, and the fraction
  "1/n of <parent>". Checked per entry: edges; "the number of vertices is always four less than the number of edges" (p. 99);
  six faces; the fraction (n pieces fill the named parent, exactly: inside, disjoint, volumes add up); and the face type where
  the name fixes it ("quadrilateral prism": six quadrilaterals; "double triangular pyramid": five vertices, six triangles).
  Drawings were read on screen (`figures/`) to decide between readings of the text. They were not measured.
- **Symbolic check.** Where the piece is given by its vertices, every face is planar identically in the parameters. Where it is
  given by half-spaces (a cut of a parent), each vertex is solved symbolically from its three planes, and the formulas evaluated at
  the second rational point reproduce exactly the polytope computed there. Both points give the same combinatorial type.
- **Dehn invariant** as before. One new step: when the one- and two-term relations leave a nonzero class (the generic 6-I prism:
  its four lateral angles add to 2π), basis angles whose coefficients are rational multiples of one length are grouped, and
  Σ m_b T_b ∈ Qπ is proved exactly from Π (cos T_b + i sin T_b)^{m_b} = cos kπ + i sin kπ.
- **Certificates** use the parent Goldberg names wherever possible, as for the pentahedra. New certificate devices: columns over a
  plane tiling of the normal section, with half-turns about axes parallel to the lateral edges (6-I, 6-XVIII, 6-XIX); the
  Sommerville No. 1 honeycomb with every face fused into a clam (6-XVI, 6-XVII) or with a No. 2 / No. 4 assignment (6-XX); the
  diamond structure, two 16-faced cells per FCC cell (6-XIII, 6-XIV); a lattice tiling of the seven-cube cluster by the lattice
  (1,0,3), (0,1,5), (0,0,7) (the seven unit cubes are distinct modulo it; ours, a certificate device only) instead of
  Goldberg's bow-tie layers (6-XXI).

## Per-entry results

"Table" = checked cells matching / checked (edges, Euler vertex count, six faces, fraction, and name type where it applies).
Every certificate passed, and in every one the pieces are directly congruent to the representative. Dehn = 0 at both rational
points for every entry.

| symbol | Goldberg's caption (short) | construction (his; section) | parameters → representative | type V/E, faces | table | certificate (pieces / period) |
|---|---|---|---|---|---|---|
| 6-I | quadrilateral prism, 12 e | every quadrilateral prism (§3) | base (0,0),(4,0),(5,3),(1,2), lateral (1,1,3) | 8/12, 4⁶ | 4/4 | 2: P + half-turn about an axis ∥ lateral edges |
| 6-II-1 | truncated rhombic prism, 12 e, 1/2 of rhombic prism | rhombic section, ends z = sx and z = h − sx (§3) | p,q,s,h → 2,1,1/4,3 | 8/12, 4⁶ | 4/4 | 2; n = 2 parallelepiped ✓ |
| 6-II-0 | same, 11 e | h = 2sp | p,q,s → 2,1,1/4 | 7/11, 3²4⁴ | 4/4 | 2; n = 2 ✓ |
| 6-III-1 | truncated prism, 12 e, 1/2 of isosceles trapezoidal prism | cut x = ky through the axis, k < x0/m (§3) | X,x0,Hh,m,k → 3,2,2,2,1/2 | 8/12, 4⁶ | 4/4 | 4; n = 2 ✓ |
| 6-III-0 | same, 11 e | k = x0/m (through two vertices of the narrow face, as drawn) | 3,2,2,2 | 7/11, 3²4⁴ | 4/4 | 4; n = 2 ✓ |
| 6-IV-1 | truncated square prism, 12 e, 1/4 of square prism | one twist segment (§3) | α,β,t → 1/2,1/4,2 | 8/12, 4⁶ | 4/4 | 4; n = 4 ✓ |
| 6-IV-0 | same, 11 e | shortest edge 0: t = 2α | 1/2,1/4 | 7/11, 3²4⁴ | 4/4 | 4; n = 4 ✓ |
| 6-V-1 | truncated square prism, 12 e, 1/2 | two twist segments (§3) | 1/2,1/4,2 | 8/12, 4⁶ | 4/4 | 2; n = 2 ✓ |
| 6-V-0 | same, 11 e | t = α + β | 1/2,1/4 | 7/11, 3²4⁴ | 4/4 | 2; n = 2 ✓ |
| 6-VI | double triangular pyramid, 9 e, 1/4 of cube | cube vertex, its 3 neighbours, centre (the text's "6-X", see finding 2) | none | 5/9, 3⁶ | 5/5 | 4; n = 4 cube ✓ |
| 6-VII | ungulated quadrilateral prism, 12 e, 1/6 of rhombohedron | half rhombohedron, half-planes cutting the small triangles (§4) | r,s → 3,1 | 8/12, 3²4²5² | 4/4 | 6; n = 6 ✓ |
| 6-VIII | ungulated quadrilateral pyramid, 11 e, 1/6 | same, not cutting the triangles: d = (1,a,−1−a), a > 0 or a < −1 | r,s,a → 3,1,1 | 7/11, 3³4²5 | 4/4 | 6; n = 6 ✓ |
| 6-IX | double triangular pyramid, 9 e, 1/12 of cube | one part per cube edge (§4) | none | 5/9, 3⁶ | 5/5 | 12; n = 12 ✓ |
| 6-X | ungulated quadrilateral pyramid, 10 e, 1/3 of cube | three half-planes at 120° (the text's "6-VI") | r,s,a → 2,0,1/3 | 6/10, 3⁴4² | 4/4 | 3; n = 3 ✓ |
| 6-XI | double triangular pyramid, 9 e, 1/4 of space-filling octahedron | two perpendicular planes through the axis (§5) | m → 1/3 | 5/9, 3⁶ | 5/5 | 12; n = 4 ✓ |
| 6-XII | truncated quadrilateral pyramid, 12 e, 1/24 of truncated octahedron | one part per vertex (§6; see finding 3) | none | 8/12, 4⁶ | 4/4 | 24; n = 24 ✓ |
| 6-XIII | ungulated quadrilateral pyramid, 12 e, 1/12 of 16-faced | seven-faced part, half-planes cutting the triangles (§7) | none (hexahedral only through the cap apexes) | 8/12, 3²4²5² | 4/4 | 24 (diamond); n = 12 ✓ |
| 6-XIV | ungulated quadrilateral pyramid, 12 e, 1/12 of 16-faced | same, not cutting the triangles, −1 < a < 0 | a → −1/2 | **7/11**, 3³4²5 | 2/4 | 24; n = 12 ✓ |
| 6-XV | doubly truncated prism, 12 e, 1/2 of 5-XII | 5-XII cut through Y-Y meeting only AD (§8) | a,h,ζ → 1/2,1,3 (prism basis) | 8/12, 3²4²5² | 4/4 | 12 (screw columns); n = 2 in 5-XII ✓ (and 6 per prism period) |
| 6-XVI | double triangular pyramid, 9 e, join of two No. 4 | the clam (§9; 1976 §2) | none | 5/9, 3⁶ | 4/4 | 12 (one clam per face of the No. 1 honeycomb) |
| 6-XVII | ungulated quadrilateral pyramid, 10 e, 1/2 of double triangular pyramid | clam cut through its axis, normal (1,t,−t) (§9; 1976 §3) | t → 1 | 6/10, 3⁴4² | 4/4 | 24; n = 2 in the clam ✓ |
| 6-XVIII | truncated pentagonal prism, 12 e, 1/2 | house-pentagon prism, plane through the axis and both wall edges (§4) | w,b,c,L,dx → 1,1,1,3,0 | 8/12, 3²4²5² | 4/4 | 4; n = 2 ✓ |
| 6-XIX | ungulated triangular prism, 12 e, 1/2 | isosceles-triangle prism, plane through the axis cutting both bases, 0 < e < w (§4) | w,c,L,dx,e → 1,2,2,0,1/2 | 8/12, 3²4²5² | 4/4 | 4; n = 2 ✓ |
| 6-XX | double triangular pyramid, 9 e, No. 2 + No. 4, 1/2 of diamond-seven | diamond-seven halved through the long diagonal of the diamond (§10; 1976 §5) | none | 5/9, 3⁶ | 5/5 | 8 (No. 1 honeycomb); n = 2 in the diamond-seven ✓ |
| 6-XX-0 | double triangular pyramid, 9 e, 1/4 of square prism | **ours** (no text): 6-XX stretched by λ along its right-angle edge | λ → 2 | 5/9, 3⁶ | 4/4 (fraction not checked) | 8 (the 6-XX tiling stretched) |
| 6-XX-0-s | as 6-XX-0, "combination of No. 2 and No. 4" | = 6-XX (λ = 1) | — | — | identified | as 6-XX |
| 6-XXI (1980) | frustums of rhombic pyramids | seven-cube cluster, deformed along the 3-fold axis, three half-planes through edges | λ → 1 (second point 1/2) | 8/12, 4⁶ | 4/4 | 3 per cluster (cluster lattice); n = 3 ✓ |

Totals: 26 pieces built; 108 cells checked: 106 match, 2 differ. Certificates 26/26 ok, Dehn 26/26 zero. Combinatorial types
found (Goldberg p. 99: six of Steiner's seven, never the pentagonal pyramid): exactly six (5 vertices: 3⁶; 6: 3⁴4²; 7: 3³4²5
and 3²4⁴; 8: 3²4²5² and 4⁶). No pentagonal pyramid. **MATCH.**

## Findings (each quoted with page; scans in `figures/`)

1. **The symbol slip 6-III-1..4 (1977 p. 103) against 6-III-1 / 6-III-0 (table p. 100), resolved.** The text: "If the cutting
   plane cuts four faces, it produces truncated prisms of rectangular section and rectangular bases, and they are shown as
   6-III-1 and 6-III-2. If it cuts through two vertices, it produces truncated trapezoidal prisms shown as 6-III-3 and
   6-III-4." The cut x = ky through the axis gives (X, x0 = top and bottom half-widths, depth 2m): k < x0/m: 8 V, 12 E, six
   quadrilaterals; k = x0/m (two vertices of the narrow face): 7 V, 11 E; x0/m < k < X/m: **a heptahedron** (10 V, 15 E);
   k = X/m (two vertices of the wide face): 7 V, 11 E; k > X/m: 8 V, 12 E. So there are four hexahedral cases, matching the
   text's four symbols in number. The text says nothing of the heptahedral range. The table keeps two of them under its own
   naming: 6-III-1 = k < x0/m (12 edges; the drawn cut meets the long edges of both rectangles), 6-III-0 = k = x0/m (11 edges;
   the drawn cut passes along the diagonal of the narrow face). The cases k ≥ X/m (the text's truncated trapezoidal prisms) are
   not drawn. Proposed reading: 6-III-1 (table) = text 6-III-1, 6-III-0 (table) = the vertex case of the same range; the
   symbols 6-III-2, -3, -4 do not occur in the table.
2. **6-VI and 6-X: the text swaps the symbols, and the 6-X description is impossible as written
   (1977 p. 101, p. 104).** Text p. 104: three half-planes at 120° give three parts, "shown as 6-VI"; the four-part division is
   "shown in 6-X ... a vertex of the cube, the three vertices at the other ends of the face diagonals, and the center of the
   cube". Table: 6-VI = "double triangular pyramid, 9 edges, 1/4 of cube"; 6-X = "ungulated quadrilateral pyramid, 10 edges,
   1/3 of cube". Exact: (a) the three half-planes give (generic position) 6 vertices, 10 edges, faces 3⁴4², volume **1/3** of
   the cube. The 6-X drawing shows exactly this (two cube vertices at the ends of a body diagonal, two more cube vertices,
   two points on edges), and the 6-X caption says **1/3** (read at 600 dpi, 9 Dec: the denominator is a clear 3, unlike
   the 4 of 6-VI on the same page; the first reading "1/4" and the text layer's "½" were wrong). MATCH. (b) The five points of the text's 6-X are the inscribed
   regular tetrahedron with the centre inside: 4 faces, volume 8/3 = 1/3 of the cube. Impossible as a quarter. With "edges"
   for "face diagonals" (a cube vertex, its three neighbours, the centre) it is the drawn 6-VI: 9 edges, double triangular
   pyramid, 4 of them fill the cube (checked). So the text attaches the two divisions to each other's symbols.
3. **6-XII description incomplete (1977 p. 105).** "The vertices of a part are the center and a vertex of the truncated
   octahedron, and the centers of the faces adjacent to this vertex." These five points span a solid with 9 edges and volume
   1, not 32/24. The 1/24 part also has the midpoints of the three edges at the vertex: 8 vertices, 12 edges, volume 4/3. That
   matches the caption ("12 edges, 1/24"), and 24 rotated copies fill the truncated octahedron (checked).
4. **The 16-faced space-filler: cap height 1/4, not 1/3 (1977 p. 105).** "The length of an edge of the removed tetrahedra is
   one-third of the length of the edge of the large tetrahedron" (right). "The height of the replaced tetrahedra is
   one-third of the height of the removed tetrahedra" (wrong). With height ratio **1/4** the solid is exactly the Voronoi cell
   of the diamond structure (volume 8, Dehn 0, the cell of our certificate). With the printed 1/3 the solid has volume 73/9,
   and its Dehn invariant is **nonzero, proved**: D = (4√66/3) ⊗ T1 + 6√2 ⊗ (2 T2 + T3), T1 = arccos(−5/17). The two lengths are
   rationally independent (ratio² = 44/27), and cos 2T1 = −239/289, so T1/π is irrational (Niven). Hence, by Debrunner, the
   solid as printed is not a space-filler at all.
5. **6-XIV has 11 edges, not 12 (1977 p. 102).** The seven-faced part of the 16-faced cell (cone over one hexagon, 3³5³6) is
   exactly half of the rhombohedron (−1,1,1), (1,−1,1), (1,1,−1) (two Sommerville No. 1) cut by its centre plane (vertex sets
   equal). So 6-XIII and 6-XIV are the 6-VII and 6-VIII of that rhombohedron. Every half-plane position that does not cut the
   small triangles gives 7 vertices and **11 edges** (as 6-VIII). The only 12-edge position is 6-XIII's. Caption "12 edges"
   for 6-XIV: **DIFFERS** (11).
6. **6-VII and 6-XIII are singular in the cut (1977 p. 104, p. 105).** "Each of these divisions is an infinite class." For
   the half-planes that cut the small triangles, the part is a hexahedron only when they pass through the edges at the 3-fold
   vertex (the cap apexes for 6-XIII). Every other such position gives a heptahedron (9 V, 14 E). So 6-VII varies only with
   the rhombohedron, and 6-XIII (one 16-faced cell) is a single shape. 6-VIII and 6-XIV are open ranges (infinite classes,
   MATCH).
7. **Fig. 1 and p. 106: "(6-XIII) + (6-XIV) = (5-III)", "5-III which is a rhombic pyramid and is one-sixth of the 16-faced
   space-filler".** Exact: the 5-IV of the rhombohedron (−1,1,1) cyclic, cut by its centre plane, is one 6-XIV member
   (d = (4/3, −2/3, −2/3)) plus a copy of 6-XIII (directly congruent). The union has volume 4/3 = 8/6 (one-sixth: right). But it
   is the special **5-IV** (two Sommerville No. 1; 1972 p. 441), not a 5-III of any rhombohedron (exact test: no vertex is the
   centre of a rhombohedron on the base). The companion Fig. 2, (6-VII) + (6-VIII) = (5-IV), is exact for the general
   rhombohedron (checked at r, s = 3, 1).
8. **6-XVIII: one plane per prism (1977 p. 104).** "Because this prism has an axis of symmetry, it can be cut by a plane
   through this axis into two congruent six-faced space-fillers." Of the planes through the axis, only the one through the two
   wall edges gives hexahedra (as drawn); all others give heptahedra (10 V, 15 E). The class is infinite through the pentagon
   and the prism (w, b, c, L, dx), not through the cut. Recorded as scope, not a misprint.

Matches worth stating: 6-II-1 halved by its mirror is the 1972 pentahedron 5-II-1 with h0 = h/2 (vertex sets equal). So the
"doubly truncated rhombic prism" of 5-II is 6-II-1. 6-XI with m = 0 is 6-IX ("same as 6-IX, in special case": directly
congruent). The clam is two No. 4 with the edges of 1972 Table I (√3, √3, 2, √5/2 ×3). The kite pyramid (plane CD) has five
faces (5-XV, 1977 p. 106; "seems to be new", 1976 p. 520). The diamond-seven is No. 1 + two No. 4, with one rhombus face. Its
half through the long diagonal is 6-XX = No. 2 + No. 4 (No. 2 edges 2, √3 ×2, √2 ×2, 1). Its half through the short diagonal
has five faces (1976 p. 523). 6-XIX is an infinite class (0 < e < w). The 1980 fragments are frustums of rhombic pyramids:
lateral edges meet in one point and the base is a rhombus, at λ = 1 and λ = 1/2. Every printed fraction we could rebuild
holds.

## The TRD hexahedron is 6-II-0 (confirmed exactly)

The hexahedron made of two TRD trapezoid pyramids side to side (shape (c) of 2026-12-04; step 2a of
`../2026-12-05-residual-goldberg/`) is **congruent to Goldberg's 6-II-0** with q = √3 p: the rhombus angle is **120° at the
corner whose lateral edge vanishes** (60° at the other two), the end planes have slope **s = 1/√2**, and h = 2sp. At TRD scale
the rhombus side is 1/√3 and the lateral edges are 0, 1/√6, 1/√6, 2/√6. Check: a distance-preserving map of all 7 vertices
(A→F, B→B, C→A, D→D, E→G, F→C, H→E; the construction's G coincides with C), in exact rationals with Gram matrices
diag(1/12, 1/4, 1/24) and diag(1/4, 1/12, 1/24). Step 2a described this member as "6-II-0 with rhombus angle 60°, the
vanishing edge at an obtuse corner". That is the same member. Its halves by the mirror y = 0 are the 5-II-0 at rhombus angle
120° of the pentahedra slice (finding 13 above).

## Lean, Part II milestone 1 (8 Dec 2026)

17 of the 26 rebuilt hexahedra now fill space in Lean for every member of each family (Part I's strict
`FillsSpace`; standard axioms; no `sorry`, no `native_decide`; clean build about 22 min, Part II peak 9.2 GB):
6-II-0, 6-II-1, 6-III-1, 6-III-0, 6-IV-1, 6-IV-0, 6-V-1, 6-V-0, 6-VI, 6-VII, 6-IX, 6-XII, 6-XIII, 6-XVI, 6-XX, 6-XX-0
(our reconstruction, marked) and 6-XXI. Pending: 6-I and 6-XVIII (a parallel-ended prism over a centrally
symmetric hexagon, for all parameters), and 6-VIII, 6-X, 6-XI, 6-XIV, 6-XV, 6-XVII, 6-XIX (cuts through a symmetry
axis with a free cut parameter). Details, theorem names, controls and build figures: `LEAN.md`, section "Part II".

## Lean, Part II milestone 2, first part (8 Dec 2026)

Three more entries fill space in Lean for every member: 6-I (every convex quadrilateral prism), 6-XVIII (the halved
house prism) and 6-XI (`0 ≤ m < 1`), so 20 of the 26 rebuilt hexahedra are done. New: the covering argument of
Part I for real, parametric lattice data; prisms over centrally symmetric hexagons for all parameters; and a volume
route for pieces cut through a symmetry axis (no clipping). Pending: 6-VIII, 6-X, 6-XIV, 6-XV, 6-XVII, 6-XIX (the
volume route applies; the blocker is a parametric decomposition into tetrahedra of volume `vol(Q)/n`). The host
Lean project is now under git. Details: `LEAN.md`, section "Part II, milestone 2 (first part)".

## Lean, Part II milestone 2, second part (9 Dec 2026)

All 26 rebuilt hexahedra now fill space in Lean, every member: 6-XVII, 6-XIX, 6-X, 6-VIII (`a > 0`), 6-XIV and 6-XV
added. The Part II definitions joined Part I's in one definitions block, and a local Part II entry passes the
three-kernel comparator gate (Lean kernel, NanoDa, con-ron; 7 min, 0.86 GB); a copy with one changed hypothesis is
rejected. The 6-XII and 6-XIII certificates were too heavy for con-ron, so 6-XII is now proved by volume (the
sectors of the truncated octahedron and the body-centred cubic lattice) and 6-XIII as a mirror image of a 6-VII
piece. Details: `LEAN.md`, section "Part II, milestone 2 (second part)".

## What could not be reconstructed

- **6-XX-1** ("doubly truncated isosceles right triangle prism, 11 edges, 1/4 of square prism") and **6-XX-2** (10 edges).
  No section of the 1977 text treats 6-XX-1, -2 or -0. The drawings show an isosceles right triangle prism whose top is cut by
  two planes that meet in a ridge from the right-angle edge to the front face. Blocker: the tiling is not given. Our 6-XX-0
  tiling (a stretch of the 6-XX tiling) cannot be lengthened into them by inserting slabs. Every plane across the piece meets its
  two upper faces, and these are not parallel to the prism edges. Goldberg 1974 §6 (square prism into four hexahedral
  truncated prisms "by the method of Section 4") gives the twist segments 6-IV, not these.
- **6-XX-0** is rebuilt by us (it is not his construction): 6-XX stretched by λ along its right-angle edge. Every motion relating
  the pieces of the 6-XX tiling maps that direction to itself, so the stretched tiling is again a tiling by congruent copies
  (certificate passed at λ = 2 and 1/2). It fits the caption (9 edges, double triangular pyramid; 6-XX-0-s = λ 1 = No. 2 +
  No. 4). His "1/4 of square prism" is not reproduced for 6-XX-0, 6-XX-0-s, 6-XX-1 or 6-XX-2.

## What is left for later steps

- 6-XX-1, 6-XX-2 and the "1/4 of square prism" division (above).
- Text claims not checked: 1976's statement that the ten-of-diamonds and the diamond-seven are special cases of an infinite
  family (not hexahedra); the bow-tie layer packing of 1980 (we certify the cluster by a lattice instead).
- Lean: as for the pentahedra, the 26 certificates are finite rational data ready for the certificate checker of `LEAN.md`.
  6-XV is in the equilateral-prism basis (Gram matrix GP). Not started here.
- Route findings 4 and 5 (16-faced filler), and the 6-II-0 identification, to the Concordance and to the 2026-12-04 / step-2a
  write-ups (credit line: 6-II-0, Goldberg 1977).

## Sources (opened 5 Dec 2026)

M. Goldberg, On the space-filling hexahedra, Geom. Dedicata 6 (1977) 99-108 (library PDF, all 10 pages; table pp. 100-103 and
Figs. 1-2 p. 107 read at 240 dpi). M. Goldberg, Some overlooked convex polyhedral space-fillers, Geom. Dedicata 9 (1980) 375-379
(all 5 pages; Fig. 4 p. 377 at 240 dpi). M. Goldberg, Several new space-filling polyhedra, Geom. Dedicata 5 (1976) 517-523 (all
7 pages text; Figs. 7-8 p. 522 at 240 dpi). M. Goldberg, The space-filling pentahedra, J. Combin. Theory A 13 (1972) 437-443,
Table I p. 438 (Sommerville No. 1-4 edges, 200 dpi). Pentahedra II (1974) for 5-XII. Methods used, all standard and not ours: as
in the pentahedra section (Dehn; Debrunner; Niven; separating axes); the Voronoi cell of the diamond structure as the
16-faced filler (standard crystallography).

---

# Octahedra (1981, 1982) — step 1, third slice (5 Dec 2026)

**Known, new, question.** Michael Goldberg tabulated the convex space-filling octahedra he knew in *On the space-filling octahedra*,
Geom. Dedicata 10 (1981) 323-335 (table pp. 329-335: 51 symbols 8-I ... 8-XXXVI, "at least 49" types), and added 8-XXXIX in *On the
space-filling decahedra*, Structural Topology 7 (1982) 39-44 (p. 41). Every construction below is his. His table prints no lengths or
angles; for each entry it prints a name, the Federico number F (P. J. Federico, Polyhedra with 4 to 8 faces, Geom. Dedicata 3 (1975)
469-481), the edge count, the face and vertex formulas and, for fragments, the fraction of the parent. New here is only the checking:
39 of the 52 printed entries (and the two text-only entries 8-I-1-0, 8-I-2-0) are rebuilt exactly from his descriptions, every printed
item is compared, and each piece gets an exact tiling certificate and an exact Dehn invariant. The question answered: which printed
items are right, does every rebuilt piece tile as he says, and are three of our own solids among his octahedra? Answer: all 41 rebuilt
pieces tile with directly congruent copies (FINAL ok); of 222 printed items checked, 220 match and 2 differ; the text has six further
errors; 13 entries could not be rebuilt from the text in this pass. Our trapezoid bipyramid is **not** congruent or similar to any
Goldberg octahedron; our TRD rhombus bipyramid **is** 8-V (its undeformed member); our solid (d) is the 8-XXIII member with cut
fraction 1/3 and equal heights, and no member with fraction 1/4 is similar to it.

Pass condition: as for the pentahedra. (i) each piece built from Goldberg's construction with free parameters as symbols (faces planar
identically); (ii) each printed item compared exactly; (iii) a tiling certificate passes in exact rational arithmetic, with directly
congruent pieces only; (iv) the Dehn invariant is exactly zero. (iii)-(iv) are pass/fail; a table disagreement is a finding.

## How to run

`python3 scripts/octahedra.py` (needs sympy; imports `pentahedra.py` for the polytope tools; about 45 s). Output `data/octahedra.json`
(constructions, symbolic checks, both test points, certificates with pieces and lattices, Dehn data, text claims, the three questions
about our solids) and the printout `data/octahedra-run.log`. Last line: `FINAL ok`. `python3 scripts/octahedra.py 8-XII 8-V` runs
single entries (writes `data/octahedra-partial.json`).

## Method (differences from the pentahedra slice)

- **What is compared.** Goldberg's octahedron table has no edge or angle cells. For each entry the script compares the edge count, the
  face formula, the vertex formula, F, V = E − 6 (his p. 328) and the fraction of the parent. F is identified by the invariants of
  Federico's Table I: face formula, vertex formula, order of the automorphism group of the edge graph (Federico's "Symmetry"; blank
  = 1) and number of spanning trees (his "Complexity"). Federico's table is in the script (rows 45-103 and 240-301 from the text
  layer of the library PDF, rows 104-239 read from the page images, `figures/federico1975-p472..474-tableI.png`). Federico's A/B
  marks flag equal complexities; where two rows share all four invariants (F221/F222, F287/F288) the script reports the tie.
- **Constructions.** Named points (V mode) or half-spaces (H mode) with sympy parameters. Planarity is checked identically in the
  parameters: in V mode by 4-point determinants, in H mode by the concurrency of the incident planes at every vertex (Cramer's rule).
  Points that are not vertices of the hull (on an edge or inside a face, e.g. in a union of two pieces) are removed before the
  combinatorics is computed. Bases: the identity, the 60-degree basis GP of the pentahedra slice, and for hcp the basis b1, b2 (60
  degrees), b3 = (0,0,sqrt(2/3)).
- **Certificates.** As for the pentahedra (direct congruence of every piece, interiors disjoint modulo the lattice by the separating-axis
  test, volumes summing to the period). For fragments, the parent tiling is built and each parent divided by its own symmetries; the
  script also checks that the pieces of one parent lie in it, are disjoint and fill it with Goldberg's count. For prisms and prism
  derivatives, columns over a plane tiling; plane isometries that reverse orientation are lifted to half-turns about horizontal lines.
- **Dehn invariant.** For each squarefree d, the edges of length r sqrt(d) give Phi_d = sum r theta. Angles that are rational
  multiples of pi are taken out exactly (Niven), obtuse angles are written as pi minus the acute angle with the same cos^2, and the
  rest is proved a rational multiple of pi by an exact product of (cos + i sin)^n. D = 0 follows; it is checked at both test points.

## Per-entry results

Representative parameters, our formulas and F, printed items matched (of those printed), certificate (pieces per period, hand of the
piece), parent fill check. In every certificate all pieces are directly congruent; every Dehn invariant is zero at both test points;
every second test point gives the same verdicts. Constructions in full in `data/octahedra.json`.

| symbol | Goldberg's construction (as rebuilt) | parameters → representative | ours | items | certificate | parent |
|---|---|---|---|---|---|---|
| 8-I | prism over a type-1 hexagon (one pair of opposite sides parallel and equal), ends z = s1x + s2y (+h) | hexagon (0,0),(2,0),(3,1),(2,3),(0,3),(-1,2), h = 2, right; 2nd point inclined | 2060-(12), 18, F54 | 5/5 | 2, achiral | - |
| 8-II | prism over a type-2 hexagon (Voronoi cell of a pgg orbit; Kershner type-2 sides exact, angle sum to 60 digits; not type 1) | orbit of (1/5,1/8), h = 1; 2nd inclined | 2060-(12), 18, F54 | 5/5 | 4 | - |
| 8-III | prism over a type-3 hexagon (rotation centres A, C, E; sides and 120° angles checked exactly) | k, B = 3, (2,-1), h = 2 (basis GP) | 2060-(12), 18, F54 | 5/5 | 3 | - |
| 8-I-s | symmetric type-1 hexagon prism, halved by a plane through the mirror line at mid-height (6 lateral faces cut) | c, y0, hh, H, slope = 3, 1, 4, 2, 1/4; 2nd sheared (inclined) | 2060-(12), 18, F54 | 6/6 | 4, chiral | 2 ✓ |
| 8-I-s-0 | the same, plane through a bottom and a top vertex | slope H/(2c) | 2042-1(10), 17, F74 | 6/6 | 4, chiral | 2 ✓ |
| 8-I-1, 8-I-2 | one / two consecutive segments of the uniformly sliced inclined prism of regular hexagonal section (60° screw) | tilt (1/2,1/5), step 1 | 2060-(12), 18, F54 | 6/6 each | 6 / 3, chiral | 6 / 3 ✓ |
| 8-I-1-0, 8-I-2-0 | the same with the least step (one lateral edge of length 0); text only | | 2042-1(10), 17, F74 | not printed | 6 / 3 | ✓ |
| 8-IV | symmetric hexagon prism (mirror line through two vertices), halved by a plane through the centre and the mirror line meeting both bases | (2,1,1,2,3), H = 2, slope 1 | 2222-(12), 18, **F51** | 5/6 | 4, chiral | 2 ✓ |
| 8-V | square bipyramid of two cube-centre pyramids, deformed by M = I + tJ (stretch along x = y = z) | t = 1/2 | 8-60, 12, F300 | 5/5 | 3 | - |
| 8-VI | parallelepiped on a rectangle with oblique lateral vector, top grooved into a ridge along x, bottom along y; layers overturned | a, b, w, c, k1, k2 = 2, 2, (1/2,1/3), 1, 1/2, 1/3 | 440-(12), 18, F58 | 5/5 | 2, chiral | - |
| 8-VI-0 | 8-VI with lateral edges reduced to zero (= two triangular prisms crossed, his §6 fusion) | 2, 2, 1/2, 1/3 | 44-44, 14, F287/F288 tie | 5/5 | 2 | - |
| 8-VII-1, -2, -3 | capped cube / double cube / half-cube (prism + cube-centre pyramid) halved by a plane through the axis | m = 1/3 | 143-36, 15, F236 | 6/6 each | 12 each, chiral | 2 ✓ |
| 8-VIII | trapezo-rhombic dodecahedron (hcp Voronoi cell) halved through two opposite vertical edges | - | 1052-28, 16, F137 | 6/6 | 4 | 2 ✓ |
| 8-IX | rectangular honeycomb cell 12-II halved by the plane through its four ridge edges | a, b, slopes, T = 2, 3, 1/2, 1/3, 3 | 2060-(12), 18, F54 | 6/6 | 2 | 2 ✓ |
| 8-X | ten-of-diamonds: half between the diamonds (octagon-ten), halved through the axis, no vertex | plane 2(x-1) + z = 0 | 1052-109, 16, F133 | 6/6 | 24, chiral | 4 ✓ |
| 8-XI | the same, plane through vertices other than the diamond diagonals | plane x - 1 + z = 0 | 143-117, 15, F221/F222 tie | 6/6 | 24, chiral | 4 ✓ |
| 8-XII | pencil cube quartered by half-planes through its axis at 90° | m = 1/3 (0 <= m < 1) | 44-44, 14, F282 | 6/6 | 12 | 4 ✓ |
| 8-XIII | rhombic dodecahedron quartered by half-planes through a 4-fold axis | m = 1/3 (0 < m < 1) | 143-36, 15, F233 | 6/6 | 4 | 4 ✓ |
| 8-XVI | 14-I reading of the caption: the 60° wedge of 8-XVIII (see 8-XV, 8-XVII below for the square honeycomb) | - | 1214-28, 16, F117 | 6/6 | 6 | 6 ✓ |
| 8-XVIII | 14-I: 60° wedge about a 3-fold axis between two 2-fold axes | - | 1214-28, 16, F117 | 6/6 | 6 | 6 ✓ |
| 8-XIX | 14-I: central plane ⟂ 3-fold axis + three half-planes at 120° in the mirror-plane directions | - | 440-(12), 18, F58 | 6/6 | 6 | 6 ✓ |
| 8-XXI, -XXII, -XXIII | 7-XXVII / 7-XXVIII / 7-XXIX heptahedron (height 2h1) joined at its base to the mirror heptahedron (height 2h2) | f, h1, h2 = 1/4, 1, 1/2 | 125-44, 14, F271 | 5/5 each | 8 / 12 / 12, chiral | - |
| 8-XXI-1, -XXII-1, -XXIII-1 | the same with a prism of height e over the base quadrilateral inserted | e = 1/3 | 1052-28, 16, F137 | 5/5 each | 8 / 12 / 12 | - |
| 8-XXIV, -XXV, -XXVI | 7-XXVII / XXVIII / XXIX heptahedron with slices s removed at top and bottom | f, h, s = 1/4, 1, 1/4 | 2204-1(10), 17, F66 | 6/6 each | 8 / 12 / 12, chiral | 8 / 12 / 6 ✓ |
| 8-XXIX | 8-V halved by a central plane meeting six edges | t = 0, plane parallel to a face | 1034-36, 15, F191 | 6/6 | 6 | 2 ✓ |
| 8-XXXI | 14-I: central plane + three half-planes at 120° in the 2-fold-axis directions | - | 161-28, 16, F171 | 6/6 | 6, chiral | 6 ✓ |
| 8-XXXII | 16-I: the nine-faced quarter around an apex, divided into thirds by half-planes not containing edges | first half-plane (1, -1, 0) | 143-36, 15, F235 | 6/6 | 24, chiral | 12 ✓ |
| 8-XXXIII | 16-I: 11-faced half (z = 0), halved by a plane -x + qy = 0 through its 2-fold axis (q > 0) | q = 1 | 224-36, 15, F215 | 6/6 | 8 | 4 ✓ |
| 8-XXXIV | the same, plane x = 0 | - | 125-44, 14, F265 | 6/6 | 8 | 4 ✓ |
| 8-XXXV | pencil cube halved by the plane through two opposite parallel cube edges | - | 26-52, 13, F299 | 6/6 | 6 | 2 ✓ |
| 8-XXXIX (1982) | four 7-XXVII (two hands; joined across a wall and a base: 11 faces, 74-74, checked) halved by the plane through its axis and the prism centre | f, h = 1/3, 1 | 143-36, 15, **F236** | 5/6 | 16, chiral | 2 ✓ |

Parents: 16-I is the Voronoi cell of the diamond points; 14-I the truncated octahedron (bcc); the pencil cube and the rhombic
dodecahedron are built from exploded cubes as in Goldberg 1981d; the ten-of-diamonds from a 2-colouring of the bcc tiling by
Sommerville No. 1 tetrahedra (six orientations per period 2Z^3, as Goldberg 1976 says); the capped prisms from crosses on lattices
(7 cubes: v1 + 2v2 + 3v3 ≡ 0 mod 7; 13 cubes: v1 + 3v2 + 4v3 ≡ 0 mod 13; cube with half-cubes: lattice (2,0,0), (0,2,0), (1,1,1),
found by search — so the 13-cube and half-cube clusters do tile, as Goldberg says).

Totals: 39 of 52 printed entries rebuilt (38 of 51 in the 1981 table, and 8-XXXIX), plus the two text-only entries. Printed items:
222 checked, 220 match (two of them only up to a Federico tie), 2 differ. Certificates 41/41 ok (all direct). Dehn 41/41 zero.

## Findings (each quoted with page; scans in `figures/goldberg1981o-p329..335-table.png`)

1. **8-IV, 1981 p. 329: "F52".** The rebuilt 8-IV, and every half of type 2222-(12) in a scan of prisms over three hexagons cut by
   central planes (122 cases, exact, in the script), has automorphism order 4 and complexity 7140, i.e. **F51**; F52 (same formulas)
   has order 2 and complexity 6580 and never occurs. Not proved for every hexagon; recorded as a discrepancy with all members built.
2. **8-XXXIX, 1982 p. 41: "143-36, ... F 235".** The union of four 7-XXVII is as stated (11 faces, 74-74, convex, axis of symmetry), and
   planes (x - 1) + beta z = 0 through the axis give 9 faces (|beta| < 1/h), 10 faces (|beta| > 1/h) and 8 faces only for
   beta = ±1/h, the planes through the prism centres (scan at f = 1/3, h = 1/2 in the script). Those halves have 143-36 but **F236** (order 2, complexity 1947), not F235 (order 1, complexity B1920). "Another family of
   cutting planes produces eight-faced space-fillers" does not hold in this reading: the 8-faced cut is a single plane per (f, h).
3. **8-XI, text 1981 p. 327: "8-XI ... one-half of the ten-of-diamonds".** The caption (p. 330) says 1/4. Planes through the axis cut the
   ten-of-diamonds into halves of 7 or 9 faces only (also Goldberg 1976 p. 520); 8-XI as rebuilt is a quarter. The caption is right.
4. **7-XXXVI, 1981 p. 326: "F36, 13 edges, 52-36".** The third of the nine-faced quarter of 16-I through edges has 7 faces, 13 edges,
   **52-26** (Federico F36: 52, 26). 52-36 would mean 9 vertices and 15 edges. Misprint 36 for 26.
5. **16-I, 1977 p. 105 vs 1981 p. 326.** The replaced corner tetrahedra have "one-third of the height" (1977) or "one-fourth of their
   height" (1981). For the diamond Voronoi cell (the "fundamental domain of the diamond crystal", 1981) the ratio is exactly **1/4**.
   The 1977 text is wrong (hexahedra slice; recorded here because 16-I is the parent of 8-XXXII to 8-XXXVI).
6. **16-I quarters, 1977 p. 105 ("seven-faced") vs 1981 p. 326 ("nine-faced").** The six planes normal to the tetrahedron edges bound
   two different quartets: cones around the four hexagon normals give 7 faces (1303-(10)); cones around the four apexes give 9 faces
   (333-38, Goldberg's 9-VI). Both statements are right for their own quartet; the 1981 thirds (8-XXXII, 7-XXXVI) need the nine-faced one.
7. **Counts, 1981 abstract and p. 328.** The table has 51 symbols ("at least 49" holds) but **29** distinct F numbers, not the "26 types"
   of p. 328 (F46, F50, F52, F54, F55, F58, F66, F74, F80, F95, F105, F117, F133, F136, F137, F171, F191, F206, F215, F222, F233, F235,
   F236, F265, F271, F282, F287, F299, F300; with finding 1 corrected, F51 replaces F52).
8. **8-XXIX for t ≠ 0 (not stated by Goldberg).** For a deformed 8-V (t ≠ 0) the octahedron has only two direct symmetries, and in
   every case tested (t = 1/2, −1/5; three planes) the two halves are **mirror images only**: the fragmentation then fills space with
   both hands. For t = 0 the halves are directly congruent (the certificate uses t = 0).
9. **8-XVI caption, 1981 p. 331.** "1/4 of square honeycomb, cut through edges 1/6 of truncated octahedron 14-I": the only 1/6 of 14-I
   of type F117 found is the 60° wedge of 8-XVIII, so in its 14-I reading 8-XVI is congruent to 8-XVIII. The square honeycomb reading
   was not reproduced (see below).
10. **Decahedra 1982 p. 41: "A regular triangular prism can be cut into eight seven-faced space-fillers, shown as 7-XXIX".** The 1978
    division has six (rebuilt here: 2n = 6). Outside the octahedra; recorded only.

Matches worth stating: 8-I-s = three segments of the uniformly sliced prism (p. 324, "The third is the same as 8-I-s": the 3-segment
piece and its half-turn image about the mirror line fill the inclined prism, exact); the 13-cube cross and the half-cube cluster tile
(p. 326); the 7-XXVII, 7-XXVIII, 7-XXIX divisions pass their certificates at f = 1/4 and 1/3; every printed F row is consistent
with its printed formulas in Federico's table.

## Our solids (the three questions)

- **Trapezoid bipyramid (a)** (TRD frame, corners (0,0,0), (1,1,±1), (2,−1,±2), (3,0,0); 8 triangles, all six corners of degree 4,
  F300, 6 copies per period). Its only Goldberg octahedron of the same type is 8-V. Every member of 8-V is centrally symmetric: the
  three opposite-vertex sums of M_t(octahedron) are (2t+2, 2t, 2t) for all three pairs, identically in t (a linear image of a centrally
  symmetric solid). In (a) the sums are (3,0,0), (3,0,1), (3,0,−1): not centrally symmetric. **So (a) is not congruent and not similar
  to any member of any of Goldberg's octahedron families** (similar solids have the same type, and similarities preserve central
  symmetry). Its pyramid halves remain Goldberg's 5-II-0 (pentahedra finding 13).
- **TRD rhombus bipyramid** (centrally symmetric). Its semi-axis Gram matrix is diag(1/4, 1/4, 1/8): a square bipyramid. 8-V's semi-axes
  M a, M b, M b' have the single off-diagonal product 2t(2 + 3t), so the 8-V members with orthogonal semi-axes are t = 0 and its mirror
  t = −2/3. An exact vertex map gives **similarity to 8-V at t = 0** (squared ratio 1/8): the rhombus bipyramid is Goldberg's undeformed
  8-V (two cube-centre pyramids; also Goldberg 1977 §5), up to scale. It is not similar to the members t = 1/2, −1/5 tested.
- **Solid (d)** against 8-XXIII (two 7-XXIX joined at their bases). With the heights h1, h2 free, the squared distances of the join are
  linear in lam^2, lam^2 h1^2, lam^2 h2^2, lam^2 h1 h2; solved exactly for both combinatorial isomorphisms: **for f = 1/3 the solution is
  h1^2 = h2^2 = 1/72 (triangle side 1; scale^2 = 3 to the TRD frame), for f = 1/4 there is none.** So (d) is the 8-XXIII member with
  one-third points and equal heights, congruent at triangle side sqrt3 (as step 2a found), and it is not any member with one-fourth
  points. Whether Goldberg's drawn 8-XXIII uses one-third points is still not decided by his text (7-XXVII's "midpoints or one-fourth
  points" refers to the square prism); his caption "of different heights" excludes h1 = h2 only if read strictly.

## What could not be reconstructed (13 entries; reasons in `data/octahedra.json`)

The searches named here were exploratory runs during this slice (not part of `octahedra.py`); they say what was tried, not that the
entries are wrong.

8-II-s, 8-II-s-0 (no mirror-symmetric type-2 hexagon built); 8-III-s, 8-III-s-0 (not built in this pass); 8-XIV (parent 13-III is
described only in words); 8-XV (F80) and 8-XVII (F55): no quarter of the square honeycomb cell (C4 or D2 cuts, slopes 1/4 to 1) nor of
14-I reproduces them — 14-I quarters by z = 0 and a vertical plane give F84, same formulas as F80, other graph; 8-XX (parent 12-V not
built); 8-XXVII, 8-XXVII-0: the triangular prism of six 7-XXIX trimmed to a regular hexagonal prism gives 7-faced pieces (f <= 1/3) or
224-36 (F203/F206 tie, f = 2/5) — the formulas of 8-XXVII-0, not of 8-XXVII; 8-XXVIII: with a pentagon having sides parallel to its
mirror line the ungulated half has 7 faces (a Cairo-type pentagon was not built); 8-XXX (no D2 quarter of the regular hexagonal prism
found); 8-XXXVI (F105): no halving of the 11-faced half of 16-I through its axis gives it.

## What is left for later steps

- The 13 entries above; for 8-XV, 8-XVII the meaning of "square honeycomb" in 1981 needs the 1981d cell variants (eccentric cells).
- A proof that every ungulated half of a symmetric hexagonal prism is F51 (finding 1); Federico's drawings to split the ties
  F221/F222 (8-XI) and F287/F288 (8-VI-0; ours is the gyrobifastigium type by construction).
- Lean: the 41 certificates are finite rational data for the Lean check of `LEAN.md` (the GP and hcp bases need the Gram-matrix
  version). Concordance entries; route the three verdicts on our solids to the 2026-12-04 and step-2a write-ups.

## Sources (opened 5 Dec 2026)

M. Goldberg, On the space-filling octahedra, Geom. Dedicata 10 (1981) 323-335 (library PDF, all 13 pages; table pages read at 240 dpi).
M. Goldberg, On the space-filling decahedra, Structural Topology 7 (1982) 39-44 (p. 41, page image). M. Goldberg, Several new space-
filling polyhedra, Geom. Dedicata 5 (1976) 517-523; On the space-filling hexahedra, 6 (1977) 99-108; On the space-filling heptahedra,
7 (1978) 175-184; Convex polyhedral space-fillers of more than twelve faces, 8 (1979) 491-500; On the dodecahedral space-fillers, 10
(1981) 79-89; On the space-filling enneahedra, 12 (1982) 297-306 (text layers of the library PDFs, sections used: ten-of-diamonds,
16-I, 13-III, honeycomb cells, pencil cube, 7-XXVII to 7-XXIX). P. J. Federico, Polyhedra with 4 to 8 faces, Geom. Dedicata 3 (1975)
469-481 (Table I, text layer and page images). R. B. Kershner, On paving the plane, Amer. Math. Monthly 75 (1968) 839-844 (hexagon
types as quoted by Goldberg 1978; not reopened). S. K. Stein (1972), the 7-cube cross (cited by Goldberg; not reopened). Methods, all
standard: Dehn invariant (Dehn 1902), zero for space-fillers (Debrunner 1980, cited), Niven's theorem, separating-axis test, Kirchhoff's
matrix-tree theorem.

# Heptahedra (1978, 1980, 1981, 1976, 1982) — step 1, fourth slice (5 Dec 2026)

**Known, new, question.** Michael Goldberg tabulated the convex space-filling heptahedra in *On the space-filling heptahedra*,
Geom. Dedicata 7 (1978) 175-184 (table pp. 176-180: 7-I to 7-XXXV with sub-types, each with a drawing, the number of edges, a name,
the Federico number and the method; text §§2-5 pp. 175-176, 181-183). He added the 7-XXXII family and 7-XXXVII to 7-XL in 1980,
7-XXXVI in *On the space-filling octahedra* (1981, p. 326), and the seven-faced fragments of the ten-of-diamonds and the
diamond-seven first appear in 1976. Every construction is his (the cube case of 7-XXVII: Bruce McPherson, a student of D. G. Wood,
as Goldberg states; the Federico numbers: P. J. Federico, Polyhedra with 4 to 8 faces, Geom. Dedicata 3 (1975), Table I). New
here is only the checking: each entry rebuilt exactly, every printed cell compared, an exact tiling certificate and an exact Dehn
invariant per piece. Question: which printed cells hold, does every piece tile, and where do DICTO's Heptahedra, Narcissus and the
Penta-die heptahedron sit? Answer: 47 pieces rebuilt (39 from his text, 8 from his drawings and marked as our reconstructions);
all 47 tile (FINAL ok), all Dehn invariants zero. Of 227 checked cells, 222 match and 5 differ (7-XXV and 7-XXVI). Six further
statements of the text are wrong or need a narrower scope (**Findings**). Not rebuilt: 7-VI to 7-IX, the symmetric halves of
types 2 and 9, 7-XI-0, 7-XVIII, 7-XVIII-0 (by type only), 7-XXXVII to 7-XL, and the 1982 halves (reasons below).

Pass condition: as for the hexahedra. (i) piece from Goldberg's construction, parameters as sympy symbols, two rational points;
(ii) every printed cell compared exactly; (iii) tiling certificate in exact rational arithmetic, pieces directly congruent;
(iv) exact Dehn invariant, zero. (iii)-(iv) are pass/fail; a disagreement in (ii) is a finding.

## How to run

`python3 scripts/heptahedra.py` (needs sympy; about one minute; imports the exact machinery of `pentahedra.py` and `hexahedra.py`).
Output: `data/heptahedra-run.log`, `data/heptahedra.json` (per entry: symbol, Goldberg's caption, construction, parameters,
representatives, `metric_G`, symbolic check, type, Federico number found, coordinates, table cells, Dehn data, certificate result,
`certificate_data` {lattice, pieces}; then `_extra_checks` and `_not_reconstructed`). Last line: `FINAL ok`.
`python3 scripts/heptahedra.py 7-XXIX` runs one entry; `--special` runs only the special tasks. One workaround inside the script:
sympy 1.14 `nsimplify` returns some exact rationals as products of fractional powers (972/1015 becomes
2^(291/386)·…/21); the script keeps rationals unchanged before the shared Dehn routine sees them.

## Method (differences from the hexahedra slice)

- **Cells checked per entry:** edges; "The number of vertices is always five less than the number of edges" (p. 175); seven
  faces; the Federico number; the fraction "1/n of <parent>" where printed. The Federico number is identified from the face code,
  the vertex code and the number of spanning trees (Kirchhoff), against Federico's Table I rows 11-44 (complexities are distinct
  within each face code). Each printed Federico number is also compared with the printed edge count.
- **Pentagonal prisms:** the plane tiling is found and proved exactly: the group generated by one to three motions (rotations
  about corners or side midpoints, or motions carrying a side onto a side of equal length) is closed by breadth-first search with an
  overlap test; the copies of one period must have total area equal to the lattice determinant; the prism columns are then checked
  again in 3D. Pentagon lettering: side a = EA, b = AB, c = BC, d = CD, e = DE (angle X between its two named sides); with this
  lettering the printed conditions of types 1-5 give tiling pentagons (MATCH). Types 3 and 5 live in the hexagonal frame
  (Gram matrix diag block [[1,1/2],[1/2,1]]). Inclined prisms are certified for type 1 (half-turns about axes parallel to the lateral
  edges); for the other types the certificate is for right prisms.
- **Subdivisions:** a reference parent is cut exactly; the parts are carried into every parent of the parent tiling by proper
  motions found from the vertex distances. Parent tilings used: lattice tilings (parallelepipeds, rhombohedra, hexagonal prisms,
  the truncated octahedron by BCC, elongated and stretched rhombic dodecahedra), the Sommerville No. 1 honeycomb (diamond-sevens:
  two thirds of the tetrahedra each take the two No. 4 at one long edge; ten-of-diamonds: two-colouring of the honeycomb), the bee
  comb (double cells and their half-turns about horizontal axes), the crossed-gable two-layer square honeycomb, the pencil-cube
  tiling of 1980, Stein's 7-cube cross (lattice x + 2y + 3z = 0 mod 7) and the 13-cube cross (x + 3y + 4z = 0 mod 13), the diamond
  structure (16-faced cells), Goldberg's 1974 screw tetrahedra in an equilateral column.
- **Augmented diamond-seven (7-XIV):** every diamond-seven of our tiling is cut by a plane y = k, and each plane y = k meets the
  tiling only in those cut triangles and in single corners; inserting a slab of width g along every such plane gives the tiling by
  augmented diamond-sevens (lattice (2,0,0), (0,2+2g,0), (1,1+g,1)).

## Per-entry results

Every certificate passed with directly congruent pieces; Dehn = 0 at both rational points for every entry. "Table" = matching /
checked cells. (ours) = construction read from the drawing, not from the text.

| symbol | caption (short) | construction | V/E, Federico | table | certificate (pieces / period) |
|---|---|---|---|---|---|
| 7-I | pent. prism, type 1 | E A B C D with DC ∥ EA; inclined (dx,dy,h) | 10/15 F23 | 4/4 | 2 (half-turn columns) |
| 7-II | pent. prism, type 2 | C + E = π, EA = CD, sides in rational directions | 10/15 F23 | 4/4 | 4 (right prisms) |
| 7-III | pent. prism, type 3 | hexagonal frame, c, e free | 10/15 F23 | 4/4 | 3 |
| 7-IV | pent. prism, type 4 | right angles at A, C | 10/15 F23 | 4/4 | 4 |
| 7-V | pent. prism, type 5 | A = 60°, C = 120° (hexagonal frame) | 10/15 F23 | 4/4 | 6 |
| 7-I-s | 1/2, symmetric type 1 | house prism, plane through the 2-fold axis meeting only lateral faces | 10/15 F23 | 5/5 | 4; n = 2 ✓ |
| 7-III-s | 1/2, symmetric type 3 | same on the symmetric type-3 pentagon | 10/15 F23 | 5/5 | 6; n = 2 ✓ |
| 7-III-s-0 | 1/2, one edge less | plane through two corners | 9/14 F24 | 5/5 | 6; n = 2 ✓ |
| 7-IV-s | 1/2, symmetric type 4 | mirror through B | 10/15 F23 | 5/5 | 8; n = 2 ✓ |
| 7-X (ours) | ungulated pent. prism | house prism, plane through the axis meeting both pentagons | 10/15 F20 | 5/5 | 4; n = 2 ✓ |
| 7-X-0 (ours) | same, 14 e | symmetric type 3, plane through the axis and two corners | 9/14 F22 | 5/5 | 6; n = 2 ✓ |
| 7-XI | truncated hex. prism | c.s. hexagonal prism, plane through the 2-fold axis, a top edge and the opposite bottom edge | 10/15 F11 | 5/5 | 2; n = 2 ✓ |
| 7-XII (ours) | ungula of hex. prism | plane through the axis normal to two edges, meeting both bases | 10/15 F23 | 5/5 | 2; n = 2 ✓ |
| 7-XII-0 (ours) | same, 13 e | that plane through two corners of each base | 8/13 F30 | 5/5 | 2; n = 2 ✓ |
| 7-XIII | 1/3 of skewed double bee-cell | caps of slopes s (top) and s2 (bottom, turned 60°); half-planes through the upper ridges | 8/13 F36 | 5/5 | 6 (bee comb); n = 3 ✓ |
| 7-XIII-0 | 1/3 …, 1/2 of octahedron | lateral edges at the ridge ends zero | 6/11 F44 | 5/5 | 6; n = 3 ✓ |
| 7-XIV | 1/4 of double rhombic dodecahedron | prism of length g between the halves of the diamond-seven | 8/13 F18 | 5/5 | 4; n = 4 ✓ |
| 7-XIV-0 | 1/4 of double rhombic honeycomb | diamond-seven (No. 1 + two No. 4) | 6/11 F44 | 5/5 | 4 (No. 1 honeycomb); n = 4 in the 12-faced rhombic cell ✓ |
| 7-XV (ours) | 1/2 of rhombic honeycomb | nine-faced cell (rhombic prism + rhombic-dodecahedron cap, stretched along x), mirror plane | 9/14 F22 | 5/5 | 4; n = 2 ✓ |
| 7-XV-0 (ours) | same, 11 e | prism length 0 | 6/11 F44 | 5/5 | 4; n = 2 ✓ |
| 7-XVI | 1/2 of symmetric quadrilateral prism | parallelepiped with a 2-fold axis, centre plane through the axis cutting all six faces | 10/15 F12 | 5/5 | 2; n = 2 ✓ |
| 7-XVII | 1/2 of rhombohedron | centre plane normal to the 3-fold axis | 10/15 F12 | 5/5 | 2; n = 2 ✓ |
| 7-XIX | 1/2 of skewed square honeycomb | gabled square cells joined with crossing ridges (g1 ≠ g2), plane through two opposite lateral edges | 10/15 F13 | 5/5 | 4; n = 2 ✓ |
| 7-XX (ours: plane) | 1/2 of rectangular honeycomb | nine-faced cell stretched along (1,1,0), plane through the axis parallel to two lateral faces | 10/15 F23 | 5/5 | 4; n = 2 ✓ |
| 7-XX-0 (ours) | same, 13 e | prism length 0 | 8/13 F30 | 5/5 | 4; n = 2 ✓ |
| 7-XXI | 1/12 of truncated octahedron | cone x ≥ y, x ≥ z, y + z ≥ 0 (planes x = ±y, y = ±z, z = ±x) | 10/15 F23 | 5/5 | 12 (tetrahedral rotations); n = 12 ✓ |
| 7-XXII | 1/8 of truncated octahedron | half, two perpendicular planes through the axis, directions (1,t), (−t,1), 1/2 < t < 2 | 10/15 F20 | 5/5 | 8; n = 8 ✓ |
| 7-XXII-0 | same, 14 e | t = 1/2 (through corners) | 9/14 F28 | 5/5 | 8; n = 8 ✓ |
| 7-XXIII | 1/4 of ten-of-diamonds | octagon-ten halved through the short diagonal | 8/13 F29 | 5/5 | 24; n = 4 ✓ |
| 7-XXIV | 1/2 of ten-of-diamonds | through the axis and a diagonal of each diamond | 6/11 F43 | 5/5 | 12; n = 2 ✓ |
| 7-XXV | 1/2 of 7-XIV-0 | diamond-seven, plane x + t y = 0 through the axis | **8/13** F30 | 3/5 | 8; n = 2 ✓ |
| 7-XXVI | 1/2 of 7-XIV | augmented diamond-seven, plane through the axis, abs(t) < 2/g | **9/14 F22** | 2/5 | 8; n = 2 ✓ |
| 7-XXVII | 1/8 of square prism | pinwheel of 16 triangles through the centre, points at fraction f | 7/12 F42 | 5/5 | 8; n = 8 ✓ |
| 7-XXVII-1 | add prism to base | base quadrilateral extended by g | 9/14 F28 | 4/4 | 8 |
| 7-XXVIII | 1/12 of regular hexagonal prism | same division | 7/12 F42 | 5/5 | 12; n = 12 ✓ |
| 7-XXVIII-1 | add prism | | 9/14 F28 | 4/4 | 12 |
| 7-XXIX | 1/6 of equilateral triangular prism | same division (f free) | 7/12 F42 | 5/5 | 12; n = 6 ✓ |
| 7-XXIX-1 | add prism | | 9/14 F28 | 4/4 | 12 |
| 7-XXX | 1/3 of inclined hexagonal prism | screw tetrahedra (0,0,0), (1,0,a), (0,1,2a), (0,0,3a) trimmed to the regular hexagon | 10/15 F11 | 5/5 | 3; n = 3 ✓ |
| 7-XXXI | 1/2 of 7-XXX | plane through the 2-fold axis and the opposite edge | 10/15 F11 | 5/5 | 6; n = 2 ✓ |
| 7-XXXII | 1/2 of pencil cube (1980 family) | deformed by λ along x = y = z; plane through the 2-fold axis and two opposite pyramid edges | 8/13 F18 | 5/5 | 12; n = 2 ✓ |
| 7-XXXIII | 1/4 of pencil cube | 7-XXXII cut through its axis (1,1,0) | 9/14 F22 | 5/5 | 24; n = 4 ✓ |
| 7-XXXIV | 1/8 of pencil cube | half normal to the axis, quartered by perpendicular planes through the axis | 8/13 F36 | 5/5 | 48; n = 8 ✓ |
| 7-XXXIV-1 | 1/4 of capped prism | arm of Stein's 7-cube cross | 8/13 F36 | 5/5 | 24; n = 4 ✓ |
| 7-XXXIV-2 | 1/4 of capped prism | arm of the 13-cube cross | 8/13 F36 | 5/5 | 24; n = 4 ✓ |
| 7-XXXV | 1/4 of pencil cube | half midway between two squares, then through the axis and two parallel edges | 7/12 F40 | 5/5 | 24; n = 4 ✓ |
| 7-XXXVI (1981) | 52-36, F36, 13 e | nine-faced quarter of the 16-faced filler (around −n0), 120° half-planes through edges | 8/13 F36 | 5/5 | 24 (diamond); n = 12 ✓ |

Totals: 47 pieces, 227 cells, 222 match, 5 differ. Certificates 47/47, Dehn 47/47 zero. One symbolic check could not run: for 7-XX
and 7-XX-0 the cutting plane passes through two corners of the cell, and the symbolic corner formulas are 0/0 at the second point;
both representatives were built and give the same type.

## Findings (each quoted with page; scans `figures/goldberg1978-p176..p180-table.png`)

1. **7-XXV: 13 edges, not 14 (p. 179).** Caption: "F30, 14 edges, infinite family, ½ of 7-XIV-0". Federico's F30 has 13 edges,
   and the diamond-seven halved through its axis (through no corner) has 8 corners, 13 edges, F30, for every such plane. The
   printed F30 is right; "14 edges" is a misprint.
2. **7-XXVI: F22 with 14 edges, not F25 with 15 (p. 179).** Caption: "F25, 15 edges, infinite family, ½ of 7-XIV". F25 itself has
   14 edges. Every plane through the axis of the augmented diamond-seven that meets its five faces (abs(t) < 2/g in our frame) gives 9
   corners, 14 edges, faces 3 pentagons + 1 quadrilateral + 3 triangles = F22; all other planes give hexahedra.
3. **"Only 16 types" (p. 181) against 17 printed numbers.** The table prints 17 distinct Federico numbers. With 7-XXVI corrected
   to F22 there are 16, and our 47 reconstructions show exactly these 16 types: F11, F12, F13, F18, F20, F22, F23, F24, F28, F29,
   F30, F36, F40, F42, F43, F44. So the text is right and the caption of 7-XXVI is the error.
4. **The space-filling octahedron's halves (text p. 182 against caption p. 177).** Text: the octahedron of two cube pyramids,
   "If the plane passes through two vertices, then the congruent polyhedra are heptahedra, shown as 7-XIV-0." Caption: 7-XIII-0
   "… ½ of space-filling octahedron". Exact: every such half (plane z = k(x − y)) is F44 with 11 edges, but **no half is similar to
   the diamond-seven** (all graph isomorphisms, squared-distance ratios), while for **k > 1** the half is the 7-XIII-0 member with
   H = √2/4, s = √2(k − 1)/(2(2k + 1)) (hexagon side 1; exact solve, all 15 distances). The caption is right (for k > 1); the
   text's symbol should be 7-XIII-0. Halves with 0 < k ≤ 1 are not 7-XIII-0 members.
5. **7-XI-0 (p. 181) has no table row and no construction.** For the plane through the 2-fold axis parallel to two base edges,
   only the plane through a top edge and the opposite bottom edge gives a heptahedron (F11, 15 edges); steeper and shallower planes
   give octahedra (computed). 7-XI is singular in the cut and varies only with the hexagon and the height.
6. **7-XXII (p. 182, "the infinite class 7-XXII"): only part of the range.** Directions (1,t), (−t,1): 1/2 < t < 2 give F20,
   15 edges (MATCH); t = 1/2 gives 7-XXII-0 (F28, 14 edges, MATCH); 0 < t < 1/2 gives octahedra.
7. **A second seven-faced quarter of the ten-of-diamonds is not listed (1976 §4, Fig. 6; 1978).** 1976: "If the plane passes
   through either diagonal of the diamond, then the fragments are seven-faced." Through the short diagonal: F29, 13 edges = 7-XXIII.
   Through the long diagonal: F30, 13 edges, a different shape; the 1978 table lists only the first.
8. **7-XX: "a skew plane through the axis" (p. 182).** In the nine-faced cell (rectangular prism capped by four rhombi on a
   rectangular pyramid) the planes through the axis parallel to the lateral faces give F23, 15 edges (MATCH with the caption);
   the other planes tested give octahedra, except directions (3,1) and (1,3) at stretch 1/2, which give F22 with 14 edges (computed
   at stretches 3/2 and 1/2). No other plane gave F23, so the caption's 7-XX is reproduced only with the plane parallel to two
   lateral faces; "skew" is not.

Matches worth stating: 7-XIII-0 halves the octahedron (finding 4). The diamond-seven tiles with four per BCC period, and four of
them fill a 12-faced cell with 14 corners and 12 rhombic faces (all edges √5/2): Goldberg's "double rhombic honeycomb" is
that cell (n = 4 ✓); four augmented diamond-sevens fill its elongation ("double rhombic dodecahedron", n = 4 ✓). The ten-of-diamonds
tiles by a two-colouring of the Sommerville No. 1 honeycomb. The pinwheel division is certified at f = 1/4 and 1/3 and two heights (the
residual study checked 0 < f < 1/2); the -1 forms are the same division with a slab added under each base quadrilateral. The
1980 pencil cube family: the deformed pencil cube keeps the 2-fold axis (1,−1,0), and the plane through it and two opposite
pyramid edges halves it into directly congruent parts; at λ = 1 it is the 1978 7-XXXII. Type-2 tiling found with four pentagons
per period using side-to-side motions, some orientation-reversing (right prisms).

## DICTO's three questions

**(a) DICTO's Heptahedra.** Exact identity (symbolic in all twelve coordinates): the tetrahedron A, A + 3u/2, A + 3v/2, A + 3w/2
with its three corners other than A cut at one third parallel to the opposite faces has exactly the ten corners of the half
{a u + b v + c w : 0 ≤ a, b, c ≤ 1, a + b + c ≤ 3/2} of the parallelepiped (u, v, w). The cutting plane passes through the centre,
is parallel to the triangle A + u, A + v, A + w, and meets all six faces. So **every** such heptahedron is a member of 7-XVI as
Goldberg describes it on p. 181 ("If it cuts all six faces, then two congruent heptahedra are formed"): any tetrahedron, any
shape. Within 7-XVI they are the members whose cutting plane is parallel to the triangle at one corner (the general 7-XVI plane has
two more degrees of freedom). The two halves are exchanged by the point reflection in the centre, so the tiling uses the piece and
its mirror image; the halves are directly congruent exactly when the piece has a mirror plane through the kept corner. The five
pieces (kept corner = centre of the solid): **T, O, I** have three equal edges with equal angles at the kept corner, so their
parallelepipeds are rhombohedra and they are also members of **7-XVII** (the rhombohedron cut normal to its 3-fold axis): T at the
obtuse rhombohedron (products −4/9 against squared edges 4/3), O at the cube, I at the rhombohedron with cos = 1/√5. The regular
Conway–Torquato piece (PNAS 2006; a regular tetrahedron, edges at 60°) is by the identity the 7-XVII member at the 60° rhombohedron;
it is not one of the five. **D, C** are members of 7-XVI only (centre, face centre and an edge of the face:
two equal edges). All five have a mirror plane through the kept corner, so their halves are directly congruent. Goldberg states
the class and the cutting rule; he does not state the description as a cut tetrahedron.

**(b) Narcissus against 7-XXIX.** The division of the equilateral prism into six 7-XXIX was rebuilt (pinwheel at each triangle
centre, points at fraction f of the edges, half-turn images for the top three; certificate for all f tested). A Narcissus half (by
the mirror plane through a lower corner and the axis) has 7 corners, 12 edges, F42, the type of 7-XXIX. Exact solve of all 21
squared distances over the only graph isomorphism: **a Narcissus half is the 7-XXIX piece with f = 1/3, prism height
2H = √6/3 = √(2/3) and triangle circumradius 1 (side √3)**. The mirror face of the half is the 7-XXIX face c, X, q2, m, which lies in
a lateral face of the prism. So Narcissus is exactly two 7-XXIX (f = 1/3) joined along a lateral face with its mirror image: the
metric member of Goldberg's 10-XII construction with one-third points (Goldberg 1978 gives no fraction for the triangular prism).

**(c) The Penta-die heptahedron.** Faces 1 hexagon, 4 quadrilaterals, 2 triangles: Federico's Table I has exactly one heptahedron
type with this face code, F16 (vertex code 18, symmetry 4, complexity 960). F16 occurs nowhere in Goldberg's heptahedra (1978
table, 1980, 1981). Not tiled, as asked.

## What could not be reconstructed (reasons also in `data/heptahedra.json`)

- **7-VI, 7-VII, 7-VIII, 7-IX** (Kershner types 6-8, James's type): no exact representative with a constructed plane tiling
  (types 7 and 8 need a rational point on a one-parameter curve). Their printed conditions were not compared with Kershner 1968 or
  with James (neither is in the held papers).
- **7-II-s, 7-IX-s, 7-II-s-0, 7-IX-s-0:** depend on symmetric type-2 and James pentagons with their tilings.
- **7-XI-0:** no table row, no construction (finding 5).
- **7-XVIII, 7-XVIII-0** ("¼ of unsymmetric dodecahedron", "two skew planes through the axis"): the unsymmetric rhombic
  dodecahedron is not specified. Quarters of the rhombic dodecahedron and of its stretches along a 4-fold axis by perpendicular skew
  planes are octahedra; quarters of the rhombic dodecahedron stretched along (1,1,0) by planes symmetric about that axis are F18 with
  13 edges but not congruent quarters (computed). 7-XVIII-0 (F44) has the type of the diamond-seven, which is the quarter of the
  12-faced rhombic cell by the two diagonal planes through its 4-fold axis; not certified as Goldberg's.
- **7-XXXVII to 7-XL (1980, Marjorie Rice's pentagons):** no exact representatives and tilings built.
- **1982** ("Planes cutting fewer faces produce new space-fillers of seven and eight faces", p. 299): halves of Koch's Dirichlet
  cells 9-XXIII, 9-XXIV; Koch's data are not in the held papers.

## What is left for later steps

- Exact plane tilings for types 6-9 and Rice's four types (rational representatives first), then 7-VI to 7-IX, the -s forms and
  7-XXXVII to 7-XL; inclined prisms beyond type 1.
- Route to the Concordance and the step-1 map: Narcissus = two 7-XXIX (f = 1/3) (closes "Narcissus against Goldberg's 10-XII" of
  `../2026-12-05-residual-goldberg/`); DICTO's Heptahedra in 7-XVI (all) and 7-XVII (T, O, I); 7-XIII-0 = octahedron halves k > 1.
- Lean: the 47 certificates are finite rational data for the certificate checker of `LEAN.md` (the hexagonal-frame entries need
  the Gram matrix). Not started here.

## Sources (opened 5 Dec 2026)

M. Goldberg, On the space-filling heptahedra, Geom. Dedicata 7 (1978) 175-184 (library PDF, all 10 pages; table pp. 176-180 read at
240 dpi). Some overlooked convex polyhedral space-fillers, Geom. Dedicata 9 (1980) 375-379 (pencil cube and Rice prisms, p. 379).
On the space-filling octahedra, Geom. Dedicata 10 (1981) 323-335 (§5, p. 326, 7-XXXVI). Several new space-filling polyhedra,
Geom. Dedicata 5 (1976) 517-523 (§§4-5). On the space-filling enneahedra, Geom. Dedicata 12 (1982) 297-306 (§§2, 4). P. J.
Federico, Polyhedra with 4 to 8 faces, Geom. Dedicata 3 (1975) 469-481, Table I rows 11-44. Narcissus: `../2026-12-05-residual-goldberg/`;
DICTO's Heptahedra: `../2026-11-30-heptahedron-spacefiller/`, `../2026-12-03-heptahedra-goldberg/`; Penta-die:
`../2026-12-04-gap-R14-L4/`. J. H. Conway and S. Torquato, PNAS 103 (2006) (the regular cut tetrahedron; cited, not opened here).
Methods (standard, not ours): Dehn invariant and Debrunner; Kirchhoff's matrix-tree theorem; separating axes; Stein's cross
lattices (S. K. Stein, Proc. AMS 36, 1972, cited by Goldberg).

**23 Dec 2026, Lean (Proposition 4).** Entry goldberg-revisited-lean commit ca7c53d: `FillsSpaceDirect` (every isometry of
determinant 1) for all nineteen entries (every member of 5-II-1, 5-II-0, 5-III, 5-IV, 5-VI-1, 5-IX, 5-X; 5-V, 5-VI-0,
5-VII; Table 4 representatives of the other nine) and the six achiral pieces; 53 compared theorems. dbb jobs gr1d-build
(baseline build OK) and gr1d-comp (scan, statement comparison, comparator with three kernels: OK, peak 0.86 GB).
Certificates by `scripts/gen_direct_certs.py` in the entry, from `data/pentahedra.json`.
Official Palomar gate on ca7c53d (request gr129d4prop4): pass, peak 15.91 GiB, con-ron and NanoDa accepted.

**23 Dec 2026, Lean (Proposition 4, chirality).** Entry commit 86bb5aa: modules Chiral, ChiralPenta (corner-map search
decided in the kernel; corners polynomial in one parameter with an interval sign test). Chiral at the Table 4
representatives (all thirteen) and every member of 5-VI-1, 5-X, 5-VIII-0 and of 5-IX except a = 1; achiral members
proved: 5-IX a = 1, right prisms of 5-I, 5-XIII-0 at a, h = √2/4, 3√2/4 (= 5-XIV-0 at p = q = √2/4). dbb job gr1d-chfam
(sympy solve per corner permutation): no achiral member of 5-VIII-1, 5-XI, 5-XII, 5-XIII-1, 5-XIV-1 in range; 5-I not
solved. gr1d-comp on 70 theorems: three kernels accept, peak 0.86 GB.
Official Palomar gate on 86bb5aa (request gr129chiral5): pass, peak 16.25 GiB, con-ron (47,633 declarations) and NanoDa accepted.
Official Palomar gate on c77c45d (two README sentences changed; request gr129readme6): pass, peak 16.11 GiB, con-ron and NanoDa accepted.

## Lean gaps Parts I-II (29 Dec)

Purpose: close the Part I and Part II rows of the 28 Dec inventory "Goldberg Lean gaps, provable now". Files in
`lean-gaps-2912/` (copies; the working branch is `final-lean-gaps-2912`, commit e9088b5, on top of the Part II
v3-release sources 62c1eb1, in a scratch clone, not pushed). Lean 4.35.0-rc2 with Mathlib; no `sorry`, no
`native_decide`; `#print axioms` on 61 declarations gives `propext, Classical.choice, Quot.sound` only (`axioms.log`).
The eight modules build on the existing library in under a minute; no full build was run and nothing is wired into
`Challenge`/`Solution` yet (that step needs the full build and gate from the job queue).

**New general theorems** (`DehnPeriodic.lean`, `DehnPrism.lean`; Dehn invariant = `dehnSet` of the DehnCanon library)

- `dehnSet_eq_zero_of_periodic`, `dehnSet_eq_zero_of_isTiling`: a convex polytope with a lattice-periodic tiling of
  space by congruent copies (finitely many classes modulo a lattice) has Dehn invariant zero. Proof: the tiles and a
  fundamental parallelepiped are two dissections of the same region up to lattice translations, so `m · D(P)` equals the
  invariant of the parallelepiped, which is zero (`Frame.dehnSet_cell`, by doubling: `2 D = 8 D`). This is the
  periodic case of Debrunner's theorem (H. E. Debrunner, 1980), proved here without the general theory.
- `dehnSet_eq_zero_of_parts`: `n ≥ 1` congruent copies of `P` making a polytope of Dehn invariant zero force `D(P) = 0`.
- `Cert.dehnSet_piece`, `Cert.dehnSet_conj`: the piece of a checked tiling certificate, and its image under a linear
  map commuting with the motions, have Dehn invariant zero.
- `tp_isPoly`, `dehnSet_tp_prism`, `dehnSet_tp_split`, `dehnSet_tp_stack3`, `dehnSet_split2`: truncated triangular
  prisms are polytopes; a prism with parallel ends has invariant zero; two or three congruent truncated prisms
  stacked into one of invariant zero have invariant zero.
- `isPoly_of_split2` (`DehnHexa.lean`): a convex half of a polytope is a polytope (separating plane).

**Part I, Dehn invariants (Proposition 4): proved for every member of all 19 entries** (`DehnPenta.lean`), in the
ranges of the fills-space theorems; the paper states them at the Table 4 representatives only.
`goldberg5I_dehnSet`, `goldberg5II1_dehnSet`, `goldberg5II0_dehnSet`, `goldberg5III_dehnSet`, `goldberg5IV_dehnSet`,
`goldberg5V_dehnSet`, `goldberg5VI1_dehnSet`, `goldberg5VI0_dehnSet`, `goldberg5VII_dehnSet`,
`goldberg5VIII1_dehnSet`, `goldberg5VIII0_dehnSet`, `goldberg5IX_dehnSet`, `goldberg5X_dehnSet`,
`goldberg5XI_dehnSet`, `goldberg5XII_dehnSet`, `goldberg5XIII1_dehnSet`, `goldberg5XIII0_dehnSet`,
`goldberg5XIV1_dehnSet`, `goldberg5XIV0_dehnSet`. No dihedral angle is computed: each proof follows the proof that the
piece fills space.

**Part II, Dehn invariants (Proposition 6): proved for all 26 hexahedra** (`DehnHexa.lean`, `DehnHexa2.lean`;
certificates in `DehnHexaCerts.lean`, `DehnHexaCerts2.lean`, generators `gen_piece_pcerts.py`,
`gen_parent_certs.py`). Theorem names `goldberg6…_dehnSet`.

- From the piece's own tiling certificate: 6-I, 6-III-1, 6-III-0, 6-IV-1, 6-IV-0, 6-X, 6-XVIII, 6-XIX (at the
  representatives); 6-VI, 6-IX, 6-XIII, 6-XVI, 6-XX (single solids); every member of 6-II-0, 6-VII, 6-XX-0, 6-XXI.
- As convex halves (every member): 6-XV (half of 5-XII), 6-XVII (half of 6-XVI).
- Through the parent of `goldberg_fractions` (at the representatives): 6-II-1 and 6-V-0 (parallelepipeds, which
  tile by translations: `tr6II1Cert`, `tr6V0Cert`); 6-XII (the truncated octahedron, body-centred cubic
  translations: `tr6XIICert`, giving also `truncOct_dehnSet`); 6-XI (the octahedron of two cube-centre pyramids,
  library certificate `octCert`); 6-V-1, 6-VIII, 6-XIV (their parents are those of 6-IV-1, 6-VII, 6-XIII, whose
  Dehn invariant is zero by additivity: `FracCert.dehn_up`, then `FracCert.dehn_down`).

**Part II, Proposition 6 at the second rational point: proved for the eight chiral representatives**
(`DehnSecond.lean`; certificates `DehnSecondCerts.lean`, generator `gen_second_point.py`, data `second_point.json`).
At the paper's second parameter point of each entry (6-I (3,4,4,-1,2,2,-1,4); 6-III-1 (4,3,3,1,1); 6-III-0
(4,3,3,1); 6-IV-1 (1/3,1/5,3/2); 6-IV-0 (1/3,1/5); 6-X (3,1,1/4); 6-XVIII (2,1,3,2,1); 6-XIX (2,1,3,1,1)) a tiling
certificate was generated with the study's own builder (`hexahedra.py`, second representative; its verifier and
its exact Dehn computation agree), and Lean proves `goldberg6…_second_direct : FillsSpaceDirect (…)` (direct
copies only) and `goldberg6…_second_dehnSet : dehnSet (…) = 0`, sixteen theorems, by the same route as the first
point. Controls (`DehnSecondControls.lean`): the corners of one second-point piece against another's certificate, a
changed period vector, a changed corner, the mirror-image motions (not proper), a foreign half-space certificate:
all rejected by the kernel. The every-member versions of 6-II-1, 6-V-1, 6-V-0, 6-VIII, 6-XI, 6-XIV are beyond the
paper's statement and not done.

Not done, Part II Proposition 4 (the sixteen-faced solid at ρ = 1/3 has non-zero Dehn invariant). Obstacle: the
library computes dihedral terms only for tetrahedra (`IsTetraData.dehnSet_eq`); the solid needs a certified
dissection into tetrahedra and the independence over ℚ of arccos(-5/17) and 2 arccos(-11√17/51) + arccos(1/3) modulo
π, which is not in the library (only the single-angle case used for the regular tetrahedron).

**Part I chirality of the multi-parameter families and the achiral sets of 5-I, 5-XIII-0, 5-XIV-0: proved** (`ChiralMulti.lean` the method,
`ChiralMultiCerts.lean` the certificates from `gen_chiral_multi.py`, `ChiralPentaMulti.lean` the theorems, namespace
`GoldbergRevisited.Multi`).

- Method. A sign certificate for polynomials in up to three parameters on a box whose sides are `lo < t < hi`,
  `lo < t` or `t = c`: substitute `t = (lo + hi s)/(1 + s)` (or `t = lo + s`) in each variable; if all coefficients of
  the result are nonnegative and one is positive, the polynomial is positive on the box (`posB_sound`, `nzB_sound`;
  the Bernstein/Pólya coefficient test, exact rationals, run by `decide +kernel`). The search over corner maps
  (`chk6M`, `chk5M`) closes a branch when some squared-distance difference has no zero on the box; at a full
  distance-keeping map it may use a combination Σ q·(d(πi,πj) − d(i,j)) with polynomial multipliers q
  (Positivstellensatz type; multipliers found by a linear programme, then checked exactly in Lean), and otherwise
  the orientation determinant must be positive. Boxes are covered by a tree of cuts (`Tr`, `chkT`, `chkT5`); the
  final theorems are `chiral6M`, `chiral5M`. √3 never enters the polynomials: the hexagonal frame is carried by its
  rational Gram form (`gH`; `gL` for heights in units of √2/4).
- `goldberg5VIII1_chiral`: every member (0 < h, 0 < c, 3hc < W).
- `goldberg5XI_chiral`: every member (0 < a, 0 < l < 1); three boxes, cuts at l = 1/4 and 1/2.
- `goldberg5XII_chiral`: every member with 0 < a, 0 < h (a = 0 is a right prism).
- `goldberg5XIII1_chiral`: every member with 0 ≤ a, 0 < k < h except the right prism a = 0, h = 2k (three charts).
- `goldberg5XIV1_chiral`: every member with 0 ≤ p, 0 ≤ q, 0 < p + q, 0 < f (p = q = 0 is a right prism).
- `goldberg5XIII0_chiral`: every member (0 ≤ a, 0 < h) other than a = √2/4, h = 3√2/4. With the achiral member of
  the Part I entry (`g5XIII0_achiral_member`) this is the complete achiral set of 5-XIII-0.
- `goldberg5XIV0_chiral`: every member (0 ≤ p, 0 ≤ q, 0 < p + q) other than p = q = √2/4; complete achiral set of
  5-XIV-0 likewise (`g5XIV0_diag`: on p = q the piece is 5-XIII-0 with h = 3a).
- **5-I, the complete achiral set: proved, both directions** (`ChiralPrism.lean`; no box certificate needed).
  Determined first outside Lean, exactly (`achiral_5I.py`, `achiral_5I.log`): an isometry of the prism onto itself
  is affine, and because the lateral edges are equal vectors only 12 of the 720 corner maps come from affine maps;
  6 of them reverse the orientation, and each keeps the distances only on a set given by two polynomial equations,
  linear in the Gram matrix of b, c, d (base 0, b, c; lateral edge d). The four sets: the right prisms
  d₁ = d₂ = 0 (three maps); |c| = |b| with d·(b − c) = 0; |c − b| = |b| with d·c = 0; |c − b| = |c| with d·b = 0
  (an isosceles base with the lateral edge in its mirror plane, one set per apex). In Lean, for b₁, c₂, d₃ ≠ 0 (the
  paper's range): `prism_maps` (the twelve maps, decided in the kernel), `goldberg5I_chiral` (chiral off the four
  sets), `goldberg5I_achiral_right`, `_apex0`, `_apexB`, `_apexC` (explicit reflections on each set), and
  `goldberg5I_achiral_iff` (Achiral ↔ one of the four conditions).
- **Ranges against the paper** (Table 2 of #129, Goldberg's open ranges). 5-VIII-1 (h, c > 0, W > 3hc), 5-XI
  (a > 0, 0 < λ < 1), 5-XII (a, h > 0), 5-XIV-1 (p, q, f > 0): the hypotheses are the printed ranges or wider.
  5-XIII-1 (a, h > 0, 0 < k < h), 5-XIII-0 (a, h > 0), 5-XIV-0 (p, q > 0): covered, the theorems also take a = 0
  (p = 0 or q = 0), with the exceptions named. 5-I: b₁, c₂, d₃ ≠ 0 as printed. No gap.
- **Ends of the ranges** (`ChiralPentaEnds.lean`, certificates `ChiralMultiCerts2.lean`). k = 0 of 5-XIII-1 is the
  piece 5-XIII-0 (`g5XIII1_k0`, equality of sets); f = 0 of 5-XIV-1 is 5-XIV-0 (`g5XIV1_f0`). k = h of 5-XIII-1 is
  a different pyramid, not congruent to the k = 0 end: `goldberg5XIII1_kh_chiral`, chiral for every a ≥ 0, h > 0,
  with no exception (the point a, h = √2/4, 3√2/4 was also checked exactly outside Lean: no improper symmetry).
  `goldberg5XIII1_chiral_closed` (0 ≤ a, 0 ≤ k ≤ h, 0 < h; exceptions: the right prism a = 0, h = 2k, and k = 0 at
  a, h = √2/4, 3√2/4), `goldberg5XIV1_chiral_closed` (f ≥ 0; exception p = q = √2/4, f = 0). The other ends are
  outside the entries: W = 3hc is 5-VIII-0 (one parameter, proved in the Part I entry), a = 0 of 5-XII is a right
  prism, h = 0 of 5-XII and λ = 0, 1 of 5-XI are tetrahedra.
- Not proved in Lean: that the right prisms a = 0, h = 2k of 5-XIII-1 and a = 0 of 5-XII, p = q = 0 of 5-XIV-1 are
  achiral (they are right prisms over an equilateral triangle; the mirror is the mid-plane). These are outside the
  paper's ranges (a, p, q > 0), so no statement of the paper depends on them.
- Controls (`ChiralMultiControls.lean`, kernel-decided `= false`): the sign test on a box with a zero; the search on
  boxes containing an achiral member (right prisms of 5-XII and 5-XIII-1, the achiral 5-XIII-0); the searches of
  5-XIV-1 and 5-XIII-1 without their combinations; a cover with a gap; the zero functional and foreign witnesses
  for extremality.

**This pass (second point and chirality)**: branch `final-lean-gaps-2912`, commits d9a5d20 and c4f80bf (on e9088b5,
scratch clone, not pushed). No `sorry`, no `native_decide`; `#print axioms` on 47 + 21 further declarations gives
`propext, Classical.choice, Quot.sound` only (`second-chiral-axioms.log`, `prism-ends-axioms.log`); eleven + seven
statements that must fail do fail (`SecondChiralNegControl.lean`, `PrismEndsNegControl.lean` and their logs: changed
parameters, wrong certificates, the excluded achiral members and right prisms, the tests claimed true). Controls of
5-I (`ChiralPrismControls.lean`): a member of each of the four achiral sets is achiral, so no hypothesis of
`goldberg5I_chiral` can be dropped; the paper's representative is chiral; the lattice relations without
injectivity do not give the twelve maps. Each module was built singly (longest: the chirality certificates,
130 s); no full build, and nothing is wired into the root module, `Challenge`/`Solution`, or the Part I entry
(branch `v3-table`, which has its own `ChiralPenta` module): that needs the full build and gate from the job queue.

**Counts n and p, table corrections (Part I); fractions, edge counts, corrections (Part II)**: already proved at the
papers' scope (the printed representatives) before this pass: Part I branch `v3-table` (`table_pieces`,
`table_edges`, `table_cells`, `table_counts`, `table_sums`, `g5VIII0_angleSum`, `g5VI0_radicals`, `g5I_lateral`);
Part II `v3-release` (`goldberg_table`, `goldberg6XIV_edges`, `goldberg6III_cases`, `cubeDiagonalPart_faces`,
`truncOctPart_edges`, `goldberg_fractions`, `goldberg6XV_half`, `goldberg6XVII_half`, `goldberg6XXI_third`,
`truncOctPart_not_fraction`). Nothing added. The every-member versions of the angle-sum cells stay open (arccos
identities of algebraic functions with sign conditions).

**Controls** (`DehnControls.lean`, `DehnNegControl.lean`, `negcontrol.log`): the regular tetrahedron (non-zero
invariant in DehnCanon) has no lattice-periodic tiling (`tetra_no_periodic_tiling`), so the theorem is not vacuous; a
half-space certificate with one changed offset or one changed corner is rejected by the kernel
(`control_pcert_offset`, `control_pcert_corner`); the corners of one piece fail against another piece's certificate
(`control_sameQ`); a translation certificate with one changed period vector is rejected (`control_cert_period`); a parent
fails against another parent's certificate (`control_parent`); five statements that must fail do fail (5-IX at
a = 3, 5-VIII-1 with W below 3hc, a changed offset claimed true, 6-I and 6-II-1 with a changed parameter).

## Lean gaps Parts III-VI (29 Dec)

Files in `lean-gaps-3to6-2912/` (new files only; no entry repository was changed). Each file was compiled alone, one
`lean` run under five minutes, against an already built entry library (`compile.sh`; `recompile_all.sh` runs all of
them in order). Lean v4.35.0-rc2 with Mathlib. No `sorry`, no `native_decide`; `#print axioms` of 79 theorems
(`Gaps36Axioms1` to `6`, logs in `logs/`) gives `propext`, `Classical.choice`, `Quot.sound` or fewer. Built
libraries used: the Part V entry at daea0f8 (Dirichlet, Cell13, the identification of 13-I and 13-I-0; the first two
were first compiled against the Part VI entry at 5333b06), the Part VII entry at e7b10ab (it holds the Part III
and Part IV statements and the face-data lemmas), the Part III entry at 80482ab (Proposition 5 bridge). Scratch branch
`final-lean-gaps-3to6-2912`, not pushed (hashes in the report). With Claude (Anthropic).

**Part V, the other members of 13-I and 13-I-0; Part VI, 10-X and 10-XI: proved for the family as Dirichlet regions.**
- `dirichlet_isTiling`, `dirichlet_fillsSpace` (`Gaps36Dirichlet.lean`): for a family of isometries closed under
  products and inverses, with a point whose images are distinct, finitely many in every bounded set and within a fixed
  distance of every point of space, the Dirichlet region of the point (the points at least as near to it as to any of
  its images) is a convex body and its copies under the family tile space. `dirichletCell_image_of_symm`: an isometry
  that is its own inverse, fixes the point and permutes the images maps the region onto itself.
- `cell13_isTiling`, `cell13_fillsSpace` (`Gaps36Cell13.lean`): for every 0 < a < 1/2 and every h > 0, the Dirichlet
  region of the point (a, 1/2 − a, 0) under the group of Part V, Section 4.11 (the quarter turns about the z axis,
  the odd ones with a rise of h, and the translations (1, 0, 0), (0, 1, 0), (0, 0, 2h): a 4₂ screw) fills space. This
  is every member of the family of 13-I, in true coordinates.
- `cell13_halfAxis`: every half of every member by a plane through its 2-fold axis x + y = 1/2, z = 0 fills space
  (the family of 10-X and 10-XI, and of the halves 9-XIII to 9-XVI); `cell13_halfHorizontal`, `cell13_halfVertical`
  are the two mirror positions.
- `goldberg13I_eq_C13`, `goldberg13I_dirichlet` (`Gaps36Cell13Id.lean`, made by `gen_c13id.py`): the entry's 13-I (21
  corners, coordinates (x, y, z/h)) IS the Dirichlet region at a = 1/6, h² = 1/20: v is in the entry's solid exactly when
  (v₀, v₁, h v₂) is in `cell13 (1/6) h`. `M130.goldberg13I0_eq_C13`, `M130.goldberg13I0_dirichlet`
  (`Gaps36Cell13Id0.lean`): the same for the entry's 13-I-0 (19 corners) at a = 1/8, h² = 1/4. So the two entry solids
  are members of the family that `cell13_fillsSpace` covers, and their halves are among those of `cell13_halfAxis`.
  The finite neighbour list at both members: the six translation neighbours (±1, 0, 0), (0, ±1, 0), (0, 0, ±2h) bound
  the region in a box, and the same eleven further neighbours cut the box to the solid (`c13s1` to `c13s11`; indices
  (quarter turn, x, y, layer): (2,0,1,0), (1,0,0,−1), (1,0,0,0), (1,1,0,−1), (1,1,0,0), (3,0,0,−1), (3,0,0,0),
  (3,0,1,−1), (3,0,1,0), (2,0,0,0), (2,1,1,0)); every other orbit point is farther from every corner (`corner_near`:
  a finite check of 900 orbit points and an estimate for the rest). `Gaps36CutBase6.lean` holds the hull-cut lemmas
  copied from the Part IV modules, which the Part V library does not contain.
- One member proved in each row of the family (`Gaps36Cell14a`, `14b`, `12a`, `12b`, same generator; each has
  `cell_eq_C13`: the hull of the listed rational corners is the Dirichlet region in the coordinates (x, y, z/h);
  `cell_dirichlet`: the link to `cell13 a h`; `cell_faces`: its faces, edges and formula): a = 1/4, h² = 1/20 and
  a = 5/24, h² = 1/10: 24 corners, 14 faces, 36 edges, 8060-(24), the row of Goldberg's 14-VIII (CANDIDATES for
  14-VIII: the row matches, the drawing has not been compared); a = 1/6, h² = 1/2: 12 faces, 28 edges, 4080-2(16);
  a = 1/4, h² = 1/4: 12 rhombs, 24 edges, (12)0-68. At these members one more neighbour, (2, 1, 0, 0), cuts the box
  (twelve neighbours beyond the box). Each of them fills space by `cell13_fillsSpace`. Compiled against the
  Part VII library (Dirichlet and Cell13 recompiled there, build directory `build7`).
- The regions, COMPUTED, not proved (`curve_c13.py`, `phase_c13.py`, `logs/phase_c13.txt`; exact arithmetic). With
  t = |1/2 − 2a| and D = h²: D < t gives the row of 13-I; D = t the row of 13-I-0; t < D < 1/4 + t² the row
  8060-(24) of 14-VIII; D = 1/4 + t² the twelve rhombs (12)0-68; D > 1/4 + t² the twelve-faced 4080-2(16). The first
  curve is exact for one corner (sympy: a corner of 13-I reaches the bisector plane of one more orbit point exactly
  when 2D + 4a − 1 = 0); the second was found by bracketing. Both were then tested at ten values of a, five values
  of D each (below, on, between, on, above): all fifty rows as stated. The Lean members above lie one in each of
  the five sets (13-I: a = 1/6, D = 1/20 < t = 1/6; 13-I-0: a = 1/8, D = 1/4 = t; and the four of this item).
- The five regions for all real a and h: PROVED (Lean (29 Dec 2026): scratch branch `final-lean-gaps-3to6-2912`,
  commits 9577f6b and adc0321, not yet in a Palomar entry; copies in `lean-gaps-3to6-2912/`). For every 0 < a < 1/2,
  h > 0, with t = |1/2 − 2a| and D = h² (`Gaps36C13Regions.lean`):
  - `c13_region1` (D < t): `FaceData (cell13 a h)` 21 corners, 13 faces, 32 edges, faces by sides 6:1, 5:10, 4:2,
    corners by degree 4:1, 3:20 (13-I); `c13_region2` (D = t): 19, 13, 30, faces 5:8, 4:5, corners 4:3, 3:16 (13-I-0);
    `c13_region3` (t < D < 1/4 + t²): 24, 14, 36, faces 6:8, 4:6, all corners of degree 3 (8060-(24), the row of 14-VIII);
    `c13_region4` (D = 1/4 + t²): 14, 12, 24, twelve quadrilaterals, corners 4:6, 3:8 ((12)0-68);
    `c13_region5` (D > 1/4 + t²): 18, 12, 28, faces 6:4, 4:8, corners 4:2, 3:16 (4080-2(16)).
    `c13_region1_hull` to `c13_region5_hull`: the cell is the convex hull of the listed corners (rational functions
    of a and D, z = h·ζ), for a ≤ 1/4 (strictly below 1/4 in the first two regions, where a = 1/4 is not in them).
  - Method: `Gaps36HullLocal.lean` (line 98 repaired: the field ℝ passed explicitly; `hull_of_slack`);
    `Gaps36C13Near.lean` (`near13`: for 0 < a ≤ 1/4 the cell is cut out by 26 near orbit points; `cell13_swap`: the
    mirror x ↔ y takes `cell13 a h` to `cell13 (1/2 − a) h`, which gives a ≥ 1/4); per region, generated by
    `gen_reg13.py`, the corners, the 26 slacks of every corner in factored form, and one lemma per factor: each is
    linear in D and positive on the region, from its values at the two ends of the D interval, each a polynomial in
    b = 1/4 − a with non-negative coefficients (no subdivision of a was needed). No finite case split.
  - Controls (`Gaps36C13Ctrl.lean`): `ctrl_R1_above_t` (a = 1/6, D = 53/300 > t: a corner of the region-1 table is not
    in the cell), `ctrl_R3_below_t`, `ctrl_R3_above_U`, `ctrl_R5_below_U` (the same for the wrong side of each
    boundary curve); `fail_if_success`: the region-1 table is rejected with 33 edges, with face row 2-9-2, and with no
    corner of degree 4. Axioms of all 21 printed theorems: propext, Classical.choice, Quot.sound
    (`logs/Gaps36C13Axioms.log`); no sorry, no native_decide.

- 14-VIII against the 14-faced region (item of 29 Dec): Goldberg's text (1979, p. 495) CHECKED, his drawing NOT
  fitted. `Gaps36C13Shape14.lean`, for every member of region 3 with a ≤ 1/4 (Lean, 29 Dec 2026, scratch branch, not
  yet in a Palomar entry): `r3_rhombs` the four vertical faces are rhombs; `r3_kites` the two horizontal faces are
  kites; `r3_equal_incline` the eight hexagons are equally inclined (horizontal part of every normal of squared length
  (8a² − 4a + 1)/2, vertical part h). His words: "rhombic parts of four of the lateral faces of the prism are
  retained. The remaining faces consist of two quadrilateral kites and eight hexagons", the hexagons from "equally
  inclined planes": all three agree. The hexagon planes run along four of the five edges of the plane cell of the
  projected orbit (a type-4 pentagon); the fifth edge direction carries one vertical rhomb. What differs from a literal
  reading of his construction: the cell's horizontal outline is an octagon, not that pentagon, and three of the four
  vertical rhombs do not lie on its edges, so the "prism" of his sentence is not the plane cell of the projection.
  Drawing (29 Dec, later): Fig. 5 MATCHED to the region-3 cell at a = 0.155, D = 0.218 (exact member a = 5/32,
  D = 7/32): six plan invariants meet at one member, fit 1.41 px against controls from 3.79 px, overlay line for line
  including the hatched lower layer (studies/2026-12-29-goldberg-14-VI-VII, section "14-VIII on Fig. 5"); Plate 2 not
  fitted. (An earlier by-eye note here put the member near the upper curve: wrong, it lies in the lower third.) The earlier rebuild (Part V `attempt13.py`,
  two layers moved by (t, −t)) has the same row 8060-(24) but a different cell: its four vertical faces are kites, the
  horizontal faces are neither rhombs nor kites, and the hexagons have three different inclinations
  (`c13_vs_attempt13b.py`); it does not match Goldberg's text. M14a and M14b (a = 1/4, D = 1/20; a = 5/24, D = 1/10)
  are members of region 3 and so match the text.
- Part IV free-plane cuts at every position, 8-IV, 8-XXIX stretched, 7-I faces (second agent, 29 Dec): NOT STARTED.

**Part III, Table 2 (Section 5), table check and shape counts: proved for the 56 exact pieces of the study.**
- `faceData_of_rat` (`Gaps36FaceRat.lean`): face data (corners, faces, edges, faces by number of sides, corners by
  degree) of the hull of rational corners from one kernel check of rational numbers.
- `heptaTable_faces` (`Gaps36HeptaTable.lean`, pieces in `Gaps36HeptaFacesA` to `F`): each of the 56 pieces of
  `gallery56.json` has seven faces and the edges and face-vertex formula of its row. `heptaTable_counts`: 56 shapes in
  35 classes; Euler's relation in every row; the printed number of edges differs from the solid's in exactly two rows,
  7-XXV (14 printed, 13) and 7-XXVI (15 printed, 14). `heptaTable_federico`: the counts of printed Federico numbers
  used in Section 5. `heptaTable_control`: a changed row is rejected.
- `pentPrism_faces`, `pentPrism_faces_image` (`Gaps36PentPrism.lean`): every right prism over a strictly convex
  pentagon, and every invertible linear image, is 250-(10) with 15 edges; `goldberg7II_faces`, `goldberg7VI_faces`,
  `goldberg7VII_faces`, `goldberg7VIII_faces`, `goldberg7IX_faces`: every convex member of these entry definitions.
- `goldberg7III_faces`, `goldberg7IV_faces`, `goldberg7V_faces` (`Gaps36PentPrism2.lean`): the entry's 7-III, 7-IV,
  7-V (defined by ten corners) are 250-(10) with 15 edges for every member whose pentagon is strictly convex in the
  listed order; `t3_member`, `t4_member`, `t5_member`: the hypothesis holds at one member each.
- Remaining, no obstacle known: 7-I of the entry (a prism in a skew frame f₁, f₂, f₃, E, o: needs the face data of an
  affine image with a translation, and the pentagon written in the basis f₁, f₂ + f₃); the 56 study pieces as images
  of the entry's definitions (one affine map per piece; the study pieces are in the study's frame, the entry's
  definitions are families or cuts of parents, so each of the 56 needs its own set equality). Not started.

**Part III, ColumnsProp5 into the compared theorems: wired in a scratch clone; the full build and comparator remain.**
- `part3-prop5-compared.patch` (made by `wire_p3.py`): the definitions `t3S`, `t4S`, `t5S`, `topEig` into
  `Statement.lean` and `Challenge.lean`, the seven statements `prop5b_7V_type4`, `prop5b_7V_type3`,
  `prop5b_7IV_type5`, `prop5b_7IV_type5_mirror`, `prop5b_7III_type5`, `prop5b_7III_type5_mirror`,
  `prop5c_7II_example` into `Challenge.lean` (997 lines, under the cap of 1,000) and `Solution.lean`, the names into
  `comparator.json`. The entry's `compare_statements.py` ends FINAL ok.
- `Gaps36P3Bridge.lean`: the same seven statements with the `Statement` definitions, proved from the built library
  (the lines of `Solution.lean`); compiled. Not done: `lake build` and the comparator on the clone; CLAIMS.md,
  README.md and formalization.yaml of the entry still describe these seven as outside the compared theorems.

**Part IV, faces of the pieces cut by a free plane, at the stated members: proved at one member on each stretch.**
- `ratHull_cut` (`Gaps36CutRat.lean`): the hull of rational corners cut by a rational half-space is the hull of the
  listed corners, from one kernel check.
- `Gaps36CutsP4.lean` (`gen_cuts.py`), for the entry's own definitions, `…_cut` (the corners) and `…_faces`:
  `c8IIs` (8-II-s, slope below the critical one: 18 edges, 2060-(12)), `c8IIs0` (8-II-s-0 at the critical slope
  r/t = 858/625: 17 edges, 2042-1(10)), `c8Is`, `c8Is0` (the same for the prism over the gabled square p = q = 1/2,
  e1 = e2 = 1, slopes 1/4 and 1/3), `c8VII1`, `c8VII2`, `c8VII3` (plane x + 2y = 0: 15 edges, 143-36), `c8XXVIII`
  (H = 1, k = 1: 18 edges, 11213-(12)), `c8XXIX` (unstretched bipyramid, plane 2x + z = 0: 15 edges, 1034-36).
- 8-XXVIII as defined has eight faces only for the slope k strictly between 1/2 and 2 (at H = 1; seven faces
  outside). Checked against the paper and the entry: the paper says the same ("between the two corner slopes it is
  F8, 18 edges, 11213-(12)"), and the entry's theorem `goldberg8XXVIII_fillsSpace` claims only that every half fills
  space, for every k, which is true for every k. No conflict. The stretches are computed, not proved in Lean.
- Remaining, no obstacle known: every position of the plane on a stretch. The half is not an affine image of one
  member (the crossing points move along the edges), so each family needs `hull_cut_le` and `faceData_of_slack` with
  the slope as a real parameter: the weights of the crossing certificates become rational functions of the slope and
  the slacks polynomials with a sign on the stretch. 8-IV (2222-(12)) and 8-XXIX on a stretched bipyramid: the same
  generator with their parents. 8-III-s and 8-III-s-0: corners in Q(√3); a check in Q(√3) is feasible (pairs of
  rationals with decidable order, since a + b√3 ≥ 0 is decided by signs and squares), and `ratHull_cut` and
  `faceData_of_rat` would have to be restated over that field. None of these is started.

**Part IV, Federico numbers: proved from the solid for F54 and F74, by enumeration.**
- `Gaps36Graph.lean`: `HasIncidence` (the corner-face table of a solid), `hasIncidence_of_rat`, `edgesOf`,
  `treeCount` (sets of n − 1 edges without a cycle), `autCount` (one-to-one maps of the corners keeping edges and
  non-edges). `treeCount_controls`, `autCount_controls`: triangular prism 75 and 12, cube 384 and 48.
  `hexPrism_treeCount`, `hexPrism_autCount`: 8100 and 24.
- `f8II_incidence`, `f8II_federico` (`Gaps36FedA.lean`): the prism of 8-II-s: 18 edges, symmetry 24, 8100 spanning
  trees (F54). `f8IIs_…` (`FedB`): its half below the critical slope, the same numbers. `f8IIs0_…` (`FedC`) and
  `f8Is0_…` (`FedD`): the halves at the critical slope: 17 edges, symmetry 4, 4680 (F74).
- `f8XXVIII_federico` (`FedE`): the half 8-XXVIII at H = 1, k = 1: 18 edges, symmetry 1, 6235 (F46, as printed).
  `f8VI_federico` (`FedF`), `f8VI_trees` (`FedG`): the gabled rhombohedron 8-VI of the entry: 18 edges, symmetry 8,
  8640 spanning trees (F58, as printed). Here the trees are counted edge by edge (`treeCountP`, `Gaps36Graph2.lean`:
  the same sets, a branch left as soon as a cycle appears); `treeCountP_controls` checks it on the triangular prism,
  the cube and the hexagonal prism (75, 384, 8100). That `treeCountP` equals `treeCount` in general is not proved.
- Obstacle: the matrix-tree theorem is not in Mathlib, so the count is by enumeration (two to three minutes for 18
  edges) and not by a determinant; Federico's list is a printed table, not in Lean.
- Remaining, no obstacle known: the other rows of Table 1. The entry defines most octahedra as cuts or joins of
  parents and proves their face data with the corner table hidden behind "there exist"; the enumeration needs the
  table itself, so each piece needs its corners restated as here (`…_cut`, then `…_incidence`). Rows whose formula is
  not among the twenty rows of Federico's list transcribed in `p4fed.py` could be counted but not matched.

**Normal-form completeness (Parts III and IV): proved for the three families given by equal vectors or fixed turns.**
- `hexFam1_normalForm` (`Gaps36NormalForms.lean`): every strictly convex hexagon with two opposite sides equal and
  parallel is an invertible affine image of the gabled unit square with 0 < p, q < 1 and e1, e2 > 0, the hypotheses
  of the entry's theorem for the first hexagon family. `hexFam1_control`: without the parallel sides it fails.
- `hexFam3_normalForm`: if C is A turned by a third about B, E is C turned about D and A is E turned about F, then
  B, D, F is an equilateral triangle and in its frame the corners are those of the entry's normal form.
- `pentType4_normalForm`: a pentagon with two quarter turns with equal arms is a similar image of the type-4 normal
  form.
- `pentType5_normalForm`, `pentType3_normalForm` (`Gaps36NormalForms2.lean`): type 5 (an angle of 60° with equal
  arms and an angle of 120° with equal arms) and type 3 (an angle of 120° with equal arms, two more angles of 120°,
  one side as long as its two neighbours together), written with a primitive sixth root of unity, are similar images
  of the entry's normal forms `t5S` and `t3S`.
- Remaining: pentagon types 1, 2, 6 to 9 and the second hexagon family. These are defined by a sum of angles equal
  to 360° (or 180°) together with equal sides. Two steps are missing. (i) A definition: the entries hold no angle
  of a polygon corner; a sum of three angles equal to 360° has to be stated with oriented turns (the product of
  the three turning factors of the sides is a negative real number), since the angle of Mathlib is unoriented and
  loses the sum. (ii) For each type, the closing equation of the polygon solved for the remaining corners in the
  free parameters; for types 7, 8 and 9 the entry's normal forms are one-parameter families with square roots, so
  the solution has a choice of root that must be matched with convexity. Step (ii) is the classification step; it
  has not been attempted here, and no obstacle is known beyond the work.

**Controls** (`Gaps36Controls.lean`, compiles only if each changed proof fails): 7-I with one corner moved; the cut of
8-XXIX with the plane moved; wrong numbers of spanning trees and symmetries; the hexagonal prism is not the row F74.
