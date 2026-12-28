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
Not done yet: proofs of the five fitted formulas; geometric identity of the triangular pyramid with #126's cone.
