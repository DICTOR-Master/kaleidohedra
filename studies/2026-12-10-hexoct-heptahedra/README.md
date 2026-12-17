# HexOct and the DICTO heptahedra (10 Dec 2026)
DICTO: "btw HexOct and Heptahedra seem to overlap in some ways discuss and reason before code" → (after the discussion) "now as a small study alongside L1". With Claude (Anthropic).

**Known / new / question.** HexOct (#75, #86): every close-packed stacking is a string of two layer tiles (c, h) cut by the Rule of Halves (#57) at a weight λ; at λ = 3/8 the c-tile is a brick of two cubes and the h-tile the twisted cube (study 2026-11-02-hexoct-connected). DICTO heptahedra (#126, #127, #130, #133): the octahedron's heptahedron is half a cube cut by the hexagon plane at right angles to the body diagonal; #127 builds every diamond stacking by turning layers. Question: are these two cuts of one layer law? Q1 c-tile = octahedron heptahedra? Q2 twisted cube = two octahedron heptahedra turned? Q3 #133's close-packed heptahedra tiling = HexOct at some λ? Q4 a λ where the tiles are unions of #130's RD / TRD heptahedra?

## Q1, Q2 pilot (scripts/q12.py, float from the exact HexOct tiles of tiles.py; sphere distance 1, layer spacing √(2/3))
- **Q1 YES (pilot).** At λ = 3/8 each c-tile piece (the tetrahedral piece of #57) is a cube of edge 1/√2 with its body diagonal exactly along the stacking axis (|cos| = 1.000000); corners at heights −0.8165, −0.4082, 0, 0.4082 (1 + 3 + 3 + 1), three on the layer plane. So each cube is the pair hull of the octahedron heptahedron (#126 Prop. 3): two octahedron heptahedra cut by the horizontal hexagon plane through the cube's centre (at the tetrahedral hole's height, ±1/4 layer). The c-tile = four octahedron heptahedra.
- **Q2 NO (pilot).** Each h-tile piece is a 10-faced solid (6 triangles, 3 quadrilaterals, 1 hexagon; 10 corners; volume √2/4, the cube's) spanning exactly one layer spacing, its hexagon in the layer plane; the twisted cube is two of them glued hexagon to hexagon (11 corners, heights 1 + 3 + 3 + 3 + 1). It is not made of octahedron heptahedra, and its pieces are not DICTO heptahedra (7 faces). So the cubic side of HexOct is heptahedral, the hexagonal side is not, at λ = 3/8.
Next: exact Q1 (coordinates in ℚ(√2, √3)); describe the h-piece exactly (is it the cube with its top corner, 1/6 of the cube, turned and moved?); then Q3 and Q4.

## Q1 exact, and what the h piece is (scripts/hpiece.py, scripts/q1_exact.py; FINAL ok; rational squared distances (du + dv/2)² + ¾dv² + ⅔dz²)
- **Q1 exact:** both c-tile pieces at λ = 3/8 are cubes, edge² = 1/2, body diagonal vertical (the top and bottom corners have the same (u, v)). Each cube = two octahedron heptahedra (#126 Prop. 3), cut by the horizontal hexagon at the cube's centre (z = ±1/4 layer).
- **The h piece = the same cube squared off at the layer plane (exact):** its corners are the cube's corners with z ≥ 0 plus the three ring corners at z = 1/2 dropped vertically to z = 0. The cube's one corner below the layer (a corner tetrahedron, 1/6 of the cube) is gone; the three vertical walls down to the layer add 1/6 back, so the base is a hexagon in the layer plane and the volume is the cube's. The twisted cube = two such pieces, mirror images in the layer plane (exact).
- So at λ = 3/8 both HexOct tiles come from one cube: c = two cubes (= four octahedron heptahedra); h = two squared-off cubes, mirrored. The cubic side is heptahedral; the hexagonal side is the cube squared off at the layer, not heptahedral.
Next: Q3 (#133's close-packed heptahedra tiling against HexOct), Q4 (the RD / TRD heptahedra of #130 against a weight of the walk).

## Q3 (from the papers' own data)
#133's heptahedra are those of the BALL cells (study 2026-12-07-metal-stacking-key): RD (c layer) 48 heptahedra, 1 kind; TRD (h layer) 48, 3 kinds (one the RD's) — at most 3 kinds for every metal stacking. HexOct's pieces are GAP-centred (at λ = 3/8 each cube sits round a tetrahedral hole, balls and octahedral holes at alternate corners). Two different partitions of one stacking; not the same tiling at any weight.
Link (exact as geometry): the λ = 3/8 cube is the pair hull of an octahedron heptahedron whose octahedron sits on a ball with corners 3/2 × the octahedral-hole distance (not packing sites); the c layers at λ = 3/8 are that octahedron's infinite expansion (the cube grid in halves), anchored on the balls. Whether this is meaningful or a coincidence of scale: DICTO's judgement.
Q4 OPEN: is each HexOct cube a union of ball-cell heptahedra and window pieces? Expectation no (the cube round a tetrahedral hole contains that hole's whole pit star), not yet checked.

## Q5 (18 Dec 2026) HexOct pieces and atom counts (DICTO: "did you ever try HexOct pieces with atom counts to see if they matched")
scripts/q5_counts.py, results/q5_counts_pilot_2026-12-18.txt (PILOT, lambda = 3/8 only, n <= 7; adjacency = a shared face of
positive area, exact). Not tried before 18 Dec.
- **Pieces.** At 3/8 the octahedral pieces vanish; the pieces are the c cubes and the h squared-off cubes. In cubic stacking the
  cubes meet 6 each and count outward 1, 6, 18, 38, 66, 102, 146, 198: the simple cubic lattice (the cube grid). In hcp the h pieces
  meet 10 each: 1, 10, 33, 73, 128, 199, 285, 388. Neither is the atom count of the diamond stackings (1, 4, 12, 24, ...; 1, 4, 12, 25,
  ...) nor the atomic-cell contact count (1, 16, 66, ...; 1, 11, 41, ...).
- **Whole tiles (one per ball).** h tiles (the twisted cube, 12 faces): 1, 12, 44, 96, 170, 264, 380, 516 = the hcp sphere-packing
  sequence exactly. c tiles (the brick of two cubes, 10 faces): 1, 10, 34, 74, 130, 202, 290, 394 = 8n^2 + 2 (n >= 1), NOT the fcc
  sequence 1, 12, 42, 92, ...: the c tiles meet 10 tiles, the balls 12. 4H: c tile 1, 10, 40, 92, 166, ...; h tile 1, 12, 42, 96, 170, ...
  6H: h tile 1, 12, 42, 92, 168, ...; c tiles 1, 10, 37, 88, 161, ....
- So at 3/8: no match with atom counts or cell contacts; the h tiles follow the balls, the c tiles do not. (First run had the
  engine's pieces at arbitrary lattice translates, so tiles fell apart; fixed by taking each piece's translate nearest its ball.)
  Open: other weights (the octahedral pieces return); whether tile counts obey a Hägg-sum-type rule layer by layer.
