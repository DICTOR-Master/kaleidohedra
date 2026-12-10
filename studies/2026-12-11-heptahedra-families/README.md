# The heptahedra families built up (11 December 2026)

For DICTO, not for publication. Known: every tetrahedron with its three outer corners cut at a third fills space (#126, Corollary 2,
Lean); the truncated icosahedron, the Penta-die, the pentagonal hexecontahedron and the rhombic dodecahedron already cut so (studies of
5–6 Dec). New here: the same cut for every Archimedean and every Catalan solid (DICTO 10 Dec: "go ahead and build the families up
properly"). Question answered: into how many shapes of heptahedra does each solid break, how many of each, which are chiral?
Computation, checking and drafting with Claude (Anthropic).

> **Status box.** EXACT (11 Dec, scripts/exact.py, data/exact.json, data/exact.log, 52 checks, FINAL ok): every solid in a number
> field (Q(√2); the tribonacci field for the snub cube and its dual; the hexecontahedron study's Q(ξ), which contains √5, for every
> icosahedral solid); each face planar, Euler, each Archimedean solid's corners on one sphere and one edge length, all exact; every
> count, shape, chirality and hand in the table below equals the 50-digit survey; the chirality rule holds exactly on all 26 solids.
> First run: survey in 50-digit arithmetic (scripts/survey.py, data/survey.json, data/survey.log); controls: the three earlier
> exact studies reproduced (truncated icosahedron 60 + 120 achiral; rhombic dodecahedron 48, one chiral shape 24 + 24; pentagonal
> hexecontahedron S 180 achiral, L 60 + 60), and every Archimedean solid checked (corners on one sphere, one edge length). Each
> destination gets its own exact study when it is built into the app, one at a time. FINAL ok.

Construction (#126): the solid cut from its centre O into tetrahedra (O, F, a, b), F where the face touches the insphere, ab an edge of
that face; each cut at F, a, b by a third, O kept. A shape is the tetrahedron up to congruence with O kept; chiral if no reflection keeps it.

| Archimedean solid | pieces | shapes | | Catalan solid (dual) | pieces | shapes |
|---|---|---|---|---|---|---|
| truncated tetrahedron | 36 | 2 achiral (12 tri, 24 hex) | | triakis tetrahedron | 36 | 2: 12 achiral, 12 + 12 chiral |
| cuboctahedron | 48 | 2 achiral (24 tri, 24 sq) | | rhombic dodecahedron (done) | 48 | 1: 24 + 24 chiral |
| truncated cube | 72 | 2 achiral (24 tri, 48 oct) | | triakis octahedron | 72 | 2: 24 achiral, 24 + 24 chiral |
| truncated octahedron | 72 | 2 achiral (24 sq, 48 hex) | | tetrakis hexahedron | 72 | 2: 24 achiral, 24 + 24 chiral |
| rhombicuboctahedron | 96 | 2 achiral (24 tri, 72 sq) | | deltoidal icositetrahedron | 96 | 2: 48 achiral, 24 + 24 chiral |
| truncated cuboctahedron | 144 | 3 achiral (48 each: sq, hex, oct) | | disdyakis dodecahedron | 144 | 3, all chiral, 24 + 24 each |
| snub cube | 120 | 2 achiral (96 tri, 24 sq) | | pentagonal icositetrahedron | 120 | 2: 72 achiral, 24 + 24 chiral |
| icosidodecahedron | 120 | 2 achiral (60 tri, 60 pent) | | rhombic triacontahedron | 120 | 1: 60 + 60 chiral |
| truncated dodecahedron | 180 | 2 achiral (60 tri, 120 dec) | | triakis icosahedron | 180 | 2: 60 achiral, 60 + 60 chiral |
| truncated icosahedron (done) | 180 | 2 achiral (60 pent, 120 hex) | | pentakis dodecahedron | 180 | 2: 60 achiral, 60 + 60 chiral |
| rhombicosidodecahedron | 240 | 3 achiral (60 tri, 120 sq, 60 pent) | | deltoidal hexecontahedron | 240 | 2, both chiral, 60 + 60 each |
| truncated icosidodecahedron | 360 | 3 achiral (120 each: sq, hex, dec) | | disdyakis triacontahedron | 360 | 3, all chiral, 60 + 60 each |
| snub dodecahedron | 300 | 2 achiral (240 tri, 60 pent) | | pentagonal hexecontahedron (done) | 300 | 2: 180 achiral, 60 + 60 chiral |

Readings (exact on all 26 solids):
- An Archimedean solid gives one shape per kind of face, all achiral: its corners lie on one sphere, so every face of one kind sits at one
  distance from O, and each piece has the mirror through O, the face centre and the edge's midpoint. Even the chiral snubs give achiral pieces.
- The rule for every solid: a piece is achiral exactly when its edge's two ends lie at one distance from O. F is the foot of the
  perpendicular from O, so |Fa|² = |Oa|² − |OF|² (Pythagoras): equal distances from O give equal distances from F, and the plane through
  O, F and the edge's midpoint is then a mirror of the piece, whether or not it is a mirror of the face (the deltoidal icositetrahedron's
  long edges: no mirror of the kite, yet achiral pieces). The survey tested every odd exchange of F, a, b; in all 26 solids the achiral
  pieces are exactly these. So every Archimedean piece is achiral (all corners on one sphere), and a Catalan piece is chiral exactly when
  its edge joins corners of two different kinds (e.g. the rhombic dodecahedron's 3-fold to 4-fold corners: all 48 chiral).
- Every piece fills space (#126 Corollary 2): an achiral piece by congruent copies alone; a chiral one with its mirror twin.
- The pentakis dodecahedron here is the true Catalan solid; the GBFCK C60 solid is a pentakis dodecahedron in C60's proportions (a different solid).

Next: build the destinations one at a time, exact study + app entry (pieces under "Built from"), Archimedean solid with its Catalan dual,
in the table's order; 23 new destinations.

## Built into the app (11 Dec, NOT deployed)
krp-core branch heptahedra-families-built-up 67575fd (on the host copy; not pushed): src/polyhedra/family-hepta.js cuts the 23 solids from
the app's own corners as above (double precision, tolerance 1e-9 of the scale); unit test tests/unit/family-hepta.test.mjs checks every
destination's shapes, counts and hands against data/exact.json, plus the three controls; 3/3 pass. Full krp-core suite: 199 of 203 pass;
the 4 failures predate this change (same 4 with it set aside: the "right after the … heptahedra" order tests left by ec055be's go-live order).
App branch roof-hexagons-by-cube: one entry per destination, pieces under "Built from", gold like the other heptahedra; browser check
14/14 FINAL ok, screenshots APP-families-*-1112.png. Piece names are descriptive placeholders for DICTO's choice: Archimedean "(<face>)",
Catalan "(edge p–q)" by the corners' degrees, twins "(…, mirror twin)". Contact colours and edge marks (as the truncated icosahedron's) not
yet: one neutral tone per piece. Deploy needs DICTO's word and the krp-core push.
