# Dehn-zero census: which solids have Dehn invariant zero, which of them tile, and their heptahedral cuts (DICTO 9 Dec 2026: "widen the paper")

With Claude (Anthropic). All runs on the compute host (python with mpmath, python-flint, sympy). Feeds draft 2 of the centre-pyramids paper
(papers/2026-12-09-centre-pyramids).

## Scope and method
- Regular-faced solids (5 Platonic, 13 Archimedean, all 92 Johnson, prisms and antiprisms n = 3..12): corners from the app
  (scripts/dump_app_solids.mjs, data/app_solids.json; the five Johnson deltahedra J12, J13, J17, J51, J84 are the app's D6, D10, D16, D14, D12)
  refined to ~88 digits (census_lib.refine: Gauss-Newton on every pairwise corner distance of every face, flint arb matrices, 320 bits;
  max residual 6e-88, max edge deviation 2e-88). Prisms (height 1) and antiprisms in closed form.
  Every edge has length 1, so D = 1 (x) S with S the sum of the dihedral angles, and D = 0 iff S is a rational multiple of pi.
- Decision: PSLQ on (S, pi) at 90 digits, relation re-checked to 85 digits (census.py). Dehn ZERO members then proved EXACTLY
  (exact_zero.py): every cosine identified in closed form (checked to 75 digits), every integer relation among the angles and pi proved by
  exact expansion of exp(i r.theta) (sympy minimal polynomial of the difference = X), and S rational by linear algebra. NONZERO verdicts
  are numerical (no relation with coefficients up to 10^9 at 90 digits), not proofs.
- Centre pyramids (pyramids.py): the Platonic and Archimedean solids, prisms and antiprisms n = 3..12, one pyramid per congruence class of
  faces; D = sum length (x) angle by an angle basis mod Q pi and real length sums (PSLQ; numerical). Catalan solids: Proposition 2 of the
  draft (exact, study 2026-12-09-centre-pyramids).
- DICTO's solids (dicto_solids.py): the RT's special Vacuus-Solid (s = 3 - sqrt5; D = 0 exactly by study 2026-11-27-protocol-vacuus-solids
  rt_dehn_exact.py), rebuilt here with its material (reflex) angles; the RT and its centre pyramid as controls.
- Tiling test for every Dehn-zero member: the local edge-angle count (census_lib.local_edge_test_mp; Chentouf-Sun Prop. 2.3 for tetrahedra,
  step (1) of the draft's Theorem 3): for a material angle a, 360 - a must be a sum of the piece's angles and 180s; if not for some a, no
  tiling by copies (mirror copies allowed) exists. Equalities are exact relations of algebraic numbers (seen < 1e-80); non-solutions
  differ by more than 1e-40.
- Heptahedral cut (#126, #130 Prop. 3): cones from the centre (the corner mean) to each face split at its corner mean, each cut as in #126;
  kinds by the Gram matrix of the three edges from the centre up to order (mirror images together; keys at 40 digits); chirality and
  hands by the transposition test and the sign of the determinant in the key-minimising order.

## Results (all FINAL ok: census.log, exact_zero.log, pyramids.log, dicto_solids.log)
Controls: cube, truncated octahedron, gyrobifastigium, every prism: zero; tetrahedron, octahedron, dodecahedron: nonzero; cube pyramid zero;
tetrahedron, octahedron, dodecahedron pyramids nonzero; RT 120 pieces of 1 kind (60 + 60); RT pyramid 4 pieces (2 + 2).

Dehn ZERO (exact), regular-faced:

| solid | dihedral angles (deg) | S | tiles alone? | heptahedral cut (pieces, kinds) |
|---|---|---|---|---|
| cube | 90 | 6 pi | yes | 24, 1 achiral |
| truncated octahedron | 109.47, 125.26 | 24 pi | yes (Fedorov, Kelvin) | 72, 2 achiral |
| truncated cuboctahedron | 125.26, 135, 144.74 (125.26 + 144.74 = 270) | 54 pi | NO: local test fails at all three angles | 144, 3 achiral (#126 Sect. 6) |
| truncated icosidodecahedron | 142.62, 148.28, 159.09 (sum 450) | 150 pi | NO: local test fails at all three | 360, 3 achiral (#126 Sect. 6) |
| J26 gyrobifastigium | 60, 90, 150 | 8 pi | yes (classical) | 28, 5 (2 chiral) |
| J65 augmented truncated tetrahedron | 70.53, 109.47, 125.26, 141.06, 164.21 | 18 pi | OPEN: local test passes at every angle | 54, 13 (5 chiral) |
| J67 biaugmented truncated cube | 90, 125.26, 135, 144.74, 170.26 | 46 pi | NO: local test fails at 170.26 | 120, 8 (2 chiral) |
| n-gonal prism, every n | 90, (n - 2)180/n | 2(n - 1) pi | n = 3, 4, 6 yes; n = 8 OPEN (135 + 135 + 90); all other n NO (local test at the lateral edge; n >= 13 by the rule below) | 6n, 2 achiral |

Rule for prisms: for n >= 13, 360 - a (a = (n - 2)180/n > 152.3) is below 208; one more a leaves less than 56, which must be 0 or 90 or 180:
impossible; without it, 360 - a would be a multiple of 90: impossible. n = 5, 7, 9, 10, 11, 12 fail by the computed test; n = 8 passes.
Dehn NONZERO (numerical): the other 3 Platonic, the other 10 Archimedean (incl. both snubs), the other 89 Johnson solids, every antiprism
n = 3..12 (S/pi - 3n tends to about 0.2696; a general proof for all n is open).
Centre pyramids: of the 72 pyramid classes of the Platonic and Archimedean solids, prisms and antiprisms n <= 12, only the cube's (= the
square prism's) has D = 0 (numerical). With Proposition 2: the Dehn-zero centre pyramids in these families are exactly those of the cube,
the RD and the RT.
DICTO's solids: the Vacuus-Solid (RT, 3 - sqrt5) (120 walls, 180 edges; material angles 72 (knife edges), 216 (pit edges to 3-fold
corners), 240 (pit edges to 5-fold corners)): D = 0 (exact, protocol study; recomputed here numerically), does NOT tile: at a 240 edge the
other pieces must fill 120 with angles 72, 216, 240 and 180s, impossible. Every wall is seen from the centre; the cut gives 360 pieces of
3 kinds, all chiral, 60 + 60 each; cone volumes sum to the solid's 20 phi^3 - 30 pits = 64.7213595... The other ten Vacuus-Solids of the
protocol study: D != 0 (numerical screen there); the excavated dodecahedron, the great dodecahedron and #62's 12-dented icosahedron:
D != 0 (exact, study 2026-12-08-frustruus-additions). Stellation cells individually: not computed here (open).

## The plane-piece conjecture (C4)
Not settled beyond the known scope (truncated octahedron, up to three cutting planes: 9 of 200 Dehn-zero, all fill; study
2026-11-27-vacuus-resonus-arrangement). Blocker unchanged: the k = 4 enumeration and non-convex unions. Found here: read broadly, for all
Vacuus-Solids, the statement is false: the Vacuus-Solid (RT, 3 - sqrt5) has D = 0 and does not tile.

## Files
scripts: census_lib.py, census.py, exact_zero.py, pyramids.py, dicto_solids.py, dump_app_solids.mjs; data: app_solids.json,
census.json, exact_zero.json, pyramids.json; logs: census.log, exact_zero.log, pyramids.log, dicto_solids.log.
