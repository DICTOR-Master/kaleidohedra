# The Heptahedron Slider and Euclid's roofs: checks, 3 Dec 2026

Branch `hepta-slider` of the app (Kaleidohedra repo). DICTO's ideas (3 Dec 2026):
1. "An app with a slider that changes the Platonic solids according to changing the heptahedron."
2. Euclid's roofs as a view in the Euclid–Kepler–Pacioli cell world (not in the slider world).

## What was built
- `src/app/hepta-slider-geometry.js`: the piece H(θ) at q = pieces round the edge O–X1 (cos θ = cos δ / (1 − cos δ), δ = 360°/q),
  built with krp-core `heptaPiece` (paper #126), scaled so that |XiXj| = 3 (hexagon regular, edge 1, at every θ; each stop's piece
  is the app's own DICTO Heptahedron T, O or I). Slider 0..1000: q = 2.3, 3, 4, 5, 5.104, 5.8 at 0, 200, 400, 600, 800, 1000, linear
  in between; snaps within 20 of a stop.
- `src/app/world-hepta-slider.js`: the world. Views: Round the centre (default), One piece, Fills space (16 pieces). Pull apart,
  Crystal (the block's point-reflected halves see-through), Play (loop).
- `src/app/euclid-roofs.js` + a new View "Euclid's roofs" in `src/app/world-roof-fold.js`.

## Unit checks (node, `tests/unit/hepta-slider.test.mjs`, `tests/unit/euclid-roofs.test.mjs`): 11 tests, all pass
- θ at the stops: arccos(−1/3), 90°, arccos(1/√5), 60° (to 1e-12); q_regular = 2π/arccos(1/3) = 5.1043.
- At q = 2.6, 3, 3.5, 4, 4.37, 4.9, 5, 5.05, 5.104, 5.5: the dihedral angle along O–X1, computed from the two face normals, equals
  360°/q (1e-9).
- The piece: 10 corners, faces 3 triangles + 3 pentagons + 1 hexagon; hexagon edges all 1; volume 8/9 of its tetrahedron.
- Stops T, O, I: every centre-to-face pyramid of the solid (krp-core `heptaTetrahedra`: 4, 8, 20) has the same Gram matrix as the
  slider's tetrahedron (corner matching); the pyramids' volumes add to the solid's volume (edge 3); the 4/8/20 pieces add to 8/9 of it.
  Negative control: the octahedron's pyramid does not match the icosahedron's.
- Between stops and at the regular piece: floor(q) pieces round the edge, consecutive pieces share a whole pentagon (same five
  corners), gap = 360° − floor(q)·δ (regular: 7.36°).
- Block: 16 pieces; volumes add to 8 parallelepipeds; 1500 random points of the 2×2×2 block each lie in a piece and in no two
  pieces' interiors, at every q tested.
- Euclid's roofs at h = 0, 0.2, 0.45, 1/φ, 0.8, 0.95, 1: the corners of cube + roofs are exactly DICTO's 20 vertices (±1,±1,±1) and
  cyclic (0, ±(1+h), ±(1−h²)); every face planar; the solid convex; 12 face planes (each roof side with the next roof's gable makes
  one pentagon). h = 1/φ: each vertex has exactly 3 neighbours at 2/φ (regular dodecahedron). h = 1: 14 vertices, 12 planes each
  holding 4 vertices (rhombic dodecahedron).

## Browser checks (Playwright, touch iPad 820×1180, on the compute host; `tests/browser/hepta-slider.mjs`): 62 checks, all pass, no page errors
- The card "The Heptahedron Slider" is in Polyhedraverse's DICTO Heptahedra family, first beside the heptahedra kits; it opens the world.
- Stops: q = 3 body 4 red pieces; q = 4 body 8 yellow; q = 5 body 20 blue; no gap at these; captions name the stop.
- Regular piece q = 5.1043: 5 neutral pieces + the gap; caption "Regular piece (Conway–Torquato) … · θ = 60.00° · gap 7.4°".
- In between, q = 3.500, 4.500, 5.052, 5.452: 3, 4, 5, 5 neutral pieces + the gap; gaps 51.4°, 40.0°, 3.7°, 29.9°.
- One piece: 7 faces (3,3,3,5,5,5,6) at every value tested; block: 16 pieces at every value tested.
- Link `?open=heptaslider:o:tiling` opens the octahedron's block (8 + 8).
- Euclid's roofs: in the View menu; the Piece menu hides; h = 0 "cube", h = 0.618 "dodecahedron (Euclid, Elements XIII.17)",
  h = 1 "rhombic dodecahedron (Kepler)", h = 0.309 no name; 6 roofs (24 sloped faces) on the 6-face glass cube each time; back to
  "As built" the build's controls return; `?open=roofFold:roofs` opens the view.

## Screenshots (this folder)
stop-{T,O,I}-{body,piece,tiling}.png, stop-I-body-apart.png, stop-regular-{body,tiling}.png,
between-q{3.50,4.50,5.05,5.45}-{body,tiling}.png, between-q4.50-piece.png, 00-family-card.png,
roofs-h0-cube.png, roofs-h0.618-dodecahedron.png, roofs-h1-rhombic.png, roofs-h0.309-between.png.
