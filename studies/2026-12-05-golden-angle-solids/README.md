# The golden angle built into the RD, dodecahedron and icosahedron (5 Dec 2026)
DICTO's pineapple thread, 5 Dec: "maybe there is a clue in the similarity and differences to a real pineapple and our heptahedral
approximation of one"; "the RD, dodecahedron and icosahedron all bear a resemblance to a pineapple"; "build a golden angle into their
construction"; "take them off the fcc" (= off the close-packed grid, his answer A). With Claude (Anthropic).

Picture (double precision, to judge by eye; not a claim): figures/RENDER-golden-angle-solids.png, scripts/render_golden.py (job golden2).
- Row 1: the RD = zonohedron of the 4 body diagonals; golden-angle zonohedra with 4, 6, 13 directions v_k on the upper half of a
  Fibonacci sphere (azimuth k x golden angle, z_k = 1 - (2k+1)/(2n)); rhombi coloured by the lower index of their pair of directions,
  so the crossing belts read like a pineapple's crossing spirals at 13.
- Row 2: the icosahedron and dodecahedron; the hull of 12 golden-angle points on the sphere (an irregular icosahedron-like solid);
  the polar of 89 golden-angle points: faces surround the points like fruitlets, mostly hexagons with 5- and 7-sided defects.
Prior art (one search, 5 Dec): golden angle and Fibonacci sphere lattices are standard (Swinbank-Purser / Gonzalez arXiv:0912.4540;
Smith College phyllotaxis pages); no source on zonohedra built from golden-angle directions was found in that search (more searching due).

## Slider: stepping off the fcc track (DICTO 5 Dec "1 ok 2 ok 3 ok"; scripts/golden_slider.py, job gslide, FINAL ok; data/golden_slider.*)
Double precision; event values by a scan in steps of 1/2000 and bisection (to be made exact before any claim).
- RD -> golden-angle zonohedron (4 directions; turn 90 deg -> golden angle, heights equal -> Fibonacci): t = 0 reproduces the RD exactly
  (check passed). Twelve rhombi all the way, with ONE event: at t = 0.453518350114 directions 0, 1, 3 become coplanar (two rhombi pass
  through a hexagon and come out rearranged). Picture: the solid looks nearly flat in the middle of the path from this view.
- Icosahedron -> 12 golden-angle points (corners matched by height order, moved along great circles): 31 triangulation flips between
  t = 0.179 and 1. This corner matching does NOT keep the icosahedron's relations (its five-fold layers break at once); a path that
  keeps them (twist each ring of five step by step, layers 1-5-5-1 kept until the end) is the next step. The dodecahedron's path is the
  polar: its faces pass through 3- to 7-sided shapes.
Prior art (extended search 5 Dec): no source on zonohedra from golden-angle directions found; related and to credit: G. W. Hart,
"zonohedrification" (a zonohedron from the vertex directions of a polyhedron; georgehart.com), which is the construction applied here to a
golden-angle point set; rhombic tilings in phyllotaxis: arXiv:1701.01361 ("Rhombic Tilings and Primordia Fronts of Phyllotaxis"), to read.

## Pineapple / seashell shells (DICTO 5 Dec: "a Fibonacci type object like a simple shell, then a heptahedron that fills it and goes beyond it"; "A, with pineapple or seashell logic")
- First attempt (scripts/pineapple_shells.py, jobs pshell, pshell2) FAILED as a construction and is not shown: the tangent planes of a
  cylinder are all parallel to its axis (every "fruitlet" a vertical strip), and the convex hull of points on a cylinder joins points far
  apart along it (a cylinder is flat lengthways). Neither gives the pineapple's nearest-neighbour pattern.
- Correct tool: on the unrolled cylinder the points k (turn k x golden angle, rise k h) form a lattice; its shortest steps m1 < m2 and
  m1 + m2 are the spiral counts, and its triangles (k, k+m1, k+m1+m2), (k, k+m2, k+m1+m2) give the flat-faced skin (all congruent within a shell).
- Spiral counts (one exact-enough scan of m < 2000, double precision): rise h = 0.1, radius 1, phi, phi^2, phi^3, phi^4:
  (5,8,13), (5,8,13), (8,13,21), (8,13,21), (13,21,34). So at fixed rise the counts step up one Fibonacci number each time the radius
  grows by phi^2 (the counts grow like the square root of the radius). Seashell logic: shells at radii in ratio phi^2 each add one step.
- Design reading: between two shells with the same counts the pieces over each fruitlet are prisms/frusta that continue one another;
  where the counts step up the triangulation flips, so pieces change neighbours: Scutoid-Frusta. Fruitlets with five neighbours appear
  only at such steps, and a five-sided frustum (5 sides + top + bottom) is a heptahedron.

## A single chain of one piece on a helix (DICTO 5 Dec: "a DNA chain with Scutoid-Frusta, how would we start"; "A first")
scripts/helix_chain.py (jobs helix and foreground scans; data/helix_chain*.json/png). Double precision; design pictures.
Piece = Voronoi cell of the helix points p_k (radius 1, turn a, rise h per step) capped outside by the plane at distance 1.6 across the
radial direction of p_k; the screw carries each piece onto the next (all congruent, flat faces, one twisted column).
- Turn 36 deg (B-DNA), rise 0.34: 19 faces, neighbours +-1 ... +-9 (long thin wedges, the 10-step near-repeat shows); rise 1: 13 faces.
- Golden angle: the neighbours are FIBONACCI steps, and the face count falls through them as the rise grows:
  rise 0.10: +-1,2,3,5,8 (11 faces); 0.24: +-1,2,3,5 (9); 0.58 to 1.5: +-1,2,3 (7 faces: a HEPTAHEDRON); 1.5+: +-1,2 (5).
- Scutoid character (different neighbours near the axis and far out): yes at rise 0.34 (9 faces; +-1 lost on the outer part); the
  heptahedral range shows the same neighbours throughout in this test (a twisted heptahedral piece, not a scutoid; my inner/outer split by
  the helix radius is crude above rise 1.2 and is not used there).

## Heptahedron and scutoid at once? (DICTO 5 Dec "1 ok"; scripts/helix_scutoid_scan.py, job hscan, FINAL ok; data/helix_scutoid_scan.json)
Scutoid test (replacing the crude one): slice the piece by cylinders of radius rho around the axis; scutoid iff the set of neighbours met by
the slice changes with rho (the apical/basal sense of scutoids in tubes). Scan: rise 0.30-1.60, cap distance 1.15-3.0, cap tilt 0-50 deg.
- 798 of 2106 pieces are heptahedra, and ALL 798 are scutoids by this test: near the axis the piece meets only p_{+-1}, further out
  p_{+-2} and p_{+-3}, outermost p_{+-2}, p_{+-3} (e.g. rise 0.6, cap 1.3, no tilt: sets [+-1], [+-1,+-2], [+-1,+-2,+-3], [+-2,+-3]).
  So the golden-angle chain piece with neighbours +-1, +-2, +-3 and one outer cap is a heptahedral scutoid WEDGE (it runs into the axis).
- Impossibility (with both ends): the half-turn about the line through the axis and p_0 maps the helix to itself (p_k <-> p_{-k}) and
  fixes p_0's caps (planes across that line), so p_0's piece has a face toward p_k exactly when it has one toward p_{-k}; the side faces
  come in pairs and their number is even. (CORRECTED 5 Dec: an earlier line argued by a shift of -k, which is not valid for pieces capped
  separately; the half-turn argument is.) A piece with an inner and an outer cap (a true Scutoid-Frustum of a
  hollow chain) therefore has an EVEN number of faces: never 7 in this family (helix Voronoi cells capped by planes moved by the screw).
  A heptahedral Scutoid-Frustum needs a family that breaks the +-k pairing (e.g. two strands, or caps not carried by the screw).

## Double chain (DICTO 5 Dec "2 ok"; scripts/double_chain_scan.py, job dchain, FINAL ok; data/double_chain_scan.json)
Strand B = strand A turned by an offset d and lifted by a fraction of a step; both golden angle; pieces capped inside (r_in) and outside (R).
The second strand breaks the half-turn pairing, so odd counts become possible with both caps.
- 1144 pieces scanned; face counts 7 (20), 8 (403), 9 (500), 10 (199), 11-13 (22).
- All 20 seven-faced pieces are scutoids by the slice test: HEPTAHEDRAL SCUTOID-FRUSTA WITH BOTH CAPS EXIST in the double chain, e.g.
  rise 1.2, offset 180 deg, strand B lifted half a step, r_in 0.5, R 1.3: sides toward A1, B-1, B-2, B1, B2 (plus inner and outer cap).
- Note: pieces are capped separately, so the chain is a string of beads with small gaps between caps, not a filled tube.

## Pairs, as the dodecahedron's 120 orthoschemes (DICTO 5 Dec: "an analogue to the 120 tetrahedra where the dodecahedron has a pair"; "A first")
scripts/piece_pairs.py (data/piece_pairs.*). Symmetry group of each piece found by matching corner triples (double precision).
- Single golden helix, rise 0.6, outer cap (the heptahedral scutoid wedge): symmetry order 2, a half-turn (the helix's own half-turn
  through the piece). Cut by a plane through that axis, it splits into TWO CONGRUENT HALVES, each again a heptahedron (7 + 7 faces);
  the halves are direct copies swapped by the half-turn (not mirror images, unlike the orthoscheme pairs).
- Golden double chain, rise 1.2, both caps (the heptahedral Scutoid-Frustum): symmetry order 1, no symmetry, so no pair: this piece is
  already the smallest unit, the analogue of a single orthoscheme.
- Mirror double chain (DICTO "1 ok"): strand B = the mirror image of strand A (same points turned the other way, A_0 = B_0 shared): the
  piece on the mirror plane has 10 faces and symmetry order 4 (two mirrors, one half-turn); cut by its mirror plane it splits into a
  MIRROR PAIR OF HEPTAHEDRA (7 + 7 faces), the exact analogue of the orthoscheme pairs (rise 0.6 and 1.0, caps 0.5 and 1.3).

## Fibonacci chains that close (DICTO "2 ok"; scripts/fib_closing.py, data/fib_closing.json)
Turn 2 pi F(n-2)/F(n): 8/21, 13/34, 21/55, 34/89, 55/144, 89/233; rise 0.6, cap 1.3. Each chain closes after F(n) steps (21 ... 233 pieces
per period, each piece a pair of heptahedral halves: 2 F(n) halves, as the dodecahedron's 60 tetrahedra make 120 orthoschemes).
Every one has the golden piece's heptahedral form (neighbours +-1, +-2, +-3), and the pieces converge to the golden piece: largest corner
distance 0.0238, 0.00875, 0.00339, 0.00129, 0.00049, 0.00019 (each step about phi^2 = 2.618 times smaller: ratios 2.72, 2.58, 2.63, 2.61, 2.62).

## Cost of a mismatch between two cube faces (DICTO 5 Dec "scutoids as the pieces ... grow chaotically if two cubes don't line up"; scripts/cube_mismatch.py, data/cube_mismatch.json)
Periodic face, hexagonal pattern of 8 x 8 cells; each top cell joined to its partner on the bottom face; cell pattern at depth t = periodic
Voronoi diagram of the interpolated seeds (Voronoi tube model, Gomez-Galvez et al. 2018, between flat faces); a neighbour swap (scutoid
event) = a Delaunay edge appearing or disappearing. Control passed: rigid shifts cost 0 swaps.
- Rigid shift (any): 0 swaps; the pieces only lean. Two cubes offset by a plain slide need NO scutoids.
- Shear (top row slides j columns against the bottom row, the face's repeat kept): j = 1, 2, 3: 8, 16, 24 swaps (= 8 j: one swap per row
  per column of slide); j = 4 (half the width): 60 swaps (the straight-line joining is no longer the cheap one there).
- First run of the counter was WRONG (cells relabelled when they crossed the repeat boundary, so even shifts showed swaps); fixed by
  tracking unwrapped positions before any result was used.
Picture data/cube_mismatch.png is a rough neighbour-web drawing (edges spill over the panels); a proper render is still to do.

## Pineapple layers (DICTO 5 Dec: "focus on the pineapple layers"; scripts/pineapple_layers.py, data/pineapple_layers.*)
Double precision (closed form for the swap radii: rho = h sqrt((b^2 - a^2)/(d_a^2 - d_b^2)) where steps a and b tie). Rise h = 0.1.
- Swap radii (three shortest steps change): 0.537 (2,3,5 -> 3,5,8), 1.420, 3.705, 9.712, 25.41, 66.55, 174.2 (34,55,89 -> 55,89,144);
  ratios 2.642, 2.609, 2.6215, 2.6167, 2.6185, 2.6178 -> phi^2 = 2.6180.
- Self-similarity: the fruitlet cell at swap n+1, divided by phi and MIRRORED, matches the cell at swap n; relative mismatch 2.0%, 0.75%,
  0.29%, 0.11%, 0.042%, 0.016% (shrinking by about phi^2 per layer); without the mirror it does not match (mismatch about 47%).
- So, in the limit, each layer's Scutoid-Frustum is the previous one mirrored, scaled by phi across the surface (unrolled) and by phi^2 in
  depth: one recurring piece up to this rule. Reason (to be written exactly): the golden angle's Fibonacci steps satisfy
  d_{F(n+1)} ~ -d_{F(n)} / phi, so v_{F(n+1)} at radius phi^2 rho ~ phi * mirror(v_{F(n)} at rho).
- Prior art to check before any claim: the self-similarity of golden cylinder lattices is classical phyllotaxis theory (van Iterson 1907;
  Coxeter on Fibonacci phyllotaxis); the Scutoid-Frustum pieces and the layer rule in 3D are what this study adds, if not found there.
- Picture: data/pineapple_layer.png (sections of the cell through one layer, and the piece as stacked sections). Near the swap radii the
  hexagon has two very short sides (it passes through a rectangle at the swap itself).
- Larger patterns (job mism, mism16; data/cube_mismatch_{8,12,16,16_fine}.json): rigid shifts 0 swaps on every pattern (control).
  Shear by j columns: 8x8: 8, 16, 24 (j < 4); 12x12: 12, 24, 36, 48, 60 (j < 6): exactly n j (one swap per row per column).
  16x16: 16, 31, 48, 63, 78, 96, 112 (j < 8): n j at j = 1, 3, 6, 7 but one or two short at j = 2, 4, 5; UNCHANGED with five times finer
  depth steps (2000), so not a counting-step artefact. Likely cause: several cells on one circle at the same depth (a degenerate event,
  counted here as its net change of neighbours, which is smaller than a sequence of single swaps). Next: count with a tiny generic
  perturbation, and decide which count the paper states. At half-width: 60, 130, 242 (the straight joining is no longer the cheap one).
- Nudged (job mismj; every seed moved by a generic 1e-5 of the spacing, so no two swaps share a depth; data/cube_mismatch_{12,16}_nudged.json):
  12x12: 12, 24, 36, 48, 60; 16x16: 16, 32, 48, 64, 80, 96, 112 for j = 1 .. n/2 - 1. LAW (numerical, all patterns tested): a shear by j
  columns costs exactly n j single neighbour swaps (one per row per column of slide) below half-width; the 16x16 shortfalls (31, 63, 78) were
  simultaneous swaps counted as net changes. Rigid shifts: 0. At half-width the cost jumps (nudged: 140 on 12x12, 249 on 16x16).
  To prove exactly for 'Scutoid-Frusta: What a Mismatch Costs'.

## The swap law, proved (5 Dec; DICTO "prove the n x j swap law exactly")
Setting: n cells per row, m rows, hexagonal pattern on the repeating face; the bottom pattern = the top one sheared so the top row slides
j columns (x' = x + j (dx / Hc) y). At depth t row r has slid t j r / m columns, so EVERY pair of neighbouring rows is offset by the same
s(t) = t j / m columns, except at the seam where the top row meets the repeat of the bottom row: there the offset is the whole slide t j.
(1) Inside: the hexagonal rows keep their neighbours while the extra offset s stays below half a column; for all t <= 1 exactly when
    j < m/2. So no swap happens away from the seam: the pieces only lean (and a rigid shift, which never changes any offset, costs 0).
(2) At the seam the pairing of the n cells of the top row with the n cells above them (the repeat of row 0) moves on by one column each time
    the seam offset t j passes a half-column, at t j = 1/2, 3/2, ..., j - 1/2: j times as t runs from 0 to 1; each time each of the n cells
    exchanges one neighbour for the next.
THEOREM (to be written formally): for j < m/2 the layer needs exactly n j single neighbour swaps (one per cell of a row per column of slide),
all along the seam; the count depends on the row length n and NOT on the number of rows m. At j = m/2 the inner offset reaches half a column
exactly at the bottom face (every cell on a tie: the count there is degenerate); for j > m/2 the inside re-pairs too and the count grows.
Prediction tested (nudged, foreground run): 12 columns x 8 rows: 12, 24, 36 for j = 1, 2, 3, then a jump at j = 4 = m/2 (91);
8 columns x 12 rows: 8, 16, 24, 32 for j = 1..4. Both as predicted (n j below m/2; jump at m/2, set by the ROWS).
