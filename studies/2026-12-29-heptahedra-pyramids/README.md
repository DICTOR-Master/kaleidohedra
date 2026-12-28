# Heptahedra pyramids and octahedra: OEIS check (29 Dec 2026)

Brief: BRIEF-from-chat.md (DICTO's Claude chat, 29 Dec). Candidates only; nothing to be proposed or submitted without DICTO.
OEIS JSON search (scripts/pyr_oeis.py; 8 terms from n = 1 and terms 2-7; control A000330 found), 29 Dec:

| Sequence | OEIS |
|---|---|
| triangular pyramid, corners / copper sites | no hits |
| square pyramid, corners / copper sites | no hits |
| octahedron, copper sites | no hits |
| octahedron, solids 2, 12, 38, 88, ... | A035597 (points of L1 norm 3 in Z^n): same values, other meaning |
| octahedron, corners 14, 55, 140, ... | A100157 (structured rhombic dodecahedral numbers, vertex structure 9) and A000330 bisected |
| octahedron from its own centre 8, 40, 112, 240, ... (8 x A000330) | no hits |

Overlap with #126 (whole shells, its Theorem 7; studies/2026-12-21-heptahedra-whole-shells): the triangular pyramid's rule (U at
every point of layer k, D at every point except the bottom layer) is #126's cone rule: moved pieces at a + b + c = k, turned window
pieces at a + b + c = k - 1. Its counts are #126's per-cone counts (layer sums (k+1)^2, totals A000330); the octahedron grown from
its own centre is #126's octahedron build (8 x A000330). Geometric identity of the chat's coordinates with #126's cone not yet checked.
Independent recount (scripts/recount_indep.py, 29 Dec; written from the brief's definitions, not its script: corners cut a third
along the edges, U = point reflection of D through its hexagon centre, exact x3 coordinates): solids, corners and copper sites of
all three bodies for n = 1..14 agree with the fitted formulas (42 rows, FINAL ok; the chat's terms were to n = 9). The reflection
definition of U agrees with the brief's "signs reversed at o + (2,2,2)" (hexagon centre o + (1,1,1)).
Done on 29 Dec (next section): proofs of all the formulas; the identity of the triangular pyramid with #126's cone.

## Proofs (29 Dec)
PURPOSE: prove the fitted formulas for every n and settle the two identity questions. Written proofs: PROOFS.md.
- Proved for every n ≥ 1 (PROOFS.md Sections 3 to 5), all nine counts: solids (triangular P(n) = A000330, square 2P(n) = A006331,
  octahedron 2 Oct(n) = twice A005900), corners (triangular (4n³+27n²+23n+6)/6, square (4n³+21n²+14n+3)/3, octahedron
  (n+1)(2n+1)(4n+3)/3 = P(2n+1)), copper sites (triangular (4n³+27n²+41n+6)/6, square (8n³+57n²+49n+6)/6, octahedron
  (n+1)(8n²+19n+3)/3). Method: with q = (P − (1,1,1))/2 the tips and cut corners are doubled lattice points and the hexagon
  corners and long-edge sites are midpoints of lattice edges; corners = |X| + |H|, sites = corners + |Λ \ H|, each an explicit set.
  The OEIS entries met (A000330, A006331, A005900, A035597, A100157) belong to their authors.
- Octahedron corners = P(2n+1) (Section 6): no matching of corners with the solids of the triangular pyramid of 2n + 1 layers
  was found. Proved: for n ≥ 2 no matching can commute with the three-fold turn (fixed points: at most n/3 + 3 corners against at
  least (4n+1)/3 solids). The two totals split into the same two numbers 8P(n) and (n+1)(2n+1), as totals of parts only. The
  equality rests on the two formula proofs.
- Triangular pyramid = one cone of #126 (Section 7): YES. The similarity φ(P) = ((5,5,5) − P)/2 takes the brief's U at
  o = (−4i−4j, −4i−4m, −4j−4m) onto H(T₀) + i a₁ + j a₂ + m a₃ and D at o onto H′(T₀) + i a₁ + j a₂ + m a₃, with
  T₀ = (0,0,0), (3,3,0), (3,0,3), (0,3,3) the regular tetrahedron of #126's Theorem 1, aᵢ = (2/3)Xᵢ. So U is the moved piece, D the
  turned (window) piece, layer k is shell k, and "D except in the bottom layer" is "the window pieces of shells 1..n−1": the
  pyramid of n layers is the filled build of depth n − 1 in the cone of T₀ (#126 Theorem 7). The cones of #126's five Platonic
  builds are affine images of it (their centre tetrahedra are not regular), so the three triangular counts hold for one cone of
  each of them.
- Lean (PROOFS.md Section 8; lean-pilot/TriPyramid.lean, SquarePyramid.lean, Octahedron.lean; local only, nothing pushed to any
  Lean repository or to Palomar): all nine formulas proved for every n as cardinalities of explicit finite sets of triples of
  natural numbers (theorems solids_formula, corners_formula, sites_formula in each file, corners_eq_pyramidal for the octahedron;
  axioms propext, Classical.choice, Quot.sound; no sorry, no native_decide). Outside Lean, checked exactly by
  scripts/lean_frame_checks.py (n = 1..12): the lists of corners and sites written in the Lean files are the brief's solids in a
  whole-number frame, and the position sets are the brief's. The files are scratch files compiled one by one against an existing
  Mathlib build (lean-pilot/check.sh); they are not a Palomar entry (no lake project, no statement comparison, no comparator run).
- Checks: scripts/proof_checks.py (every set named in the proofs compared, as sets, with the geometry, n = 1..14: FINAL ok);
  scripts/lean_frame_checks.py (n = 1..12: FINAL ok); lean-pilot/check.sh (the three files compile without errors; first terms
  from the Lean definitions = the brief's terms for n = 1..4; six controls, one coefficient changed in each corner and site
  statement, all rejected: FINAL ok). Logs: results/proof-checks.log, results/lean-frame-checks.log, results/lean-check.log.
- Not done, by design: nothing submitted or proposed (candidates only); no Palomar packaging of the Lean files.
