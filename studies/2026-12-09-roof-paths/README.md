# Roof paths: the twenty truncated triangles of Euclid's roofed cube (DICTO 9 Dec 2026)

With Claude (Anthropic). DICTO's observation (9 Dec 2026): "with a Euclid roof construction there are nearly great circles formed that
would join lines of irregular hexagons ... start with any cube edge and follow in a straight path across the form of the dodecahedron";
then "the same starting with the short edges", "add long edges to short and short to long; all are kind of great circles that are
truncated triangles / irregular hexagons", "they are planes or sphericus", "they don't pass through the centre", "the planes are
parallel pairs either side of the centre of the dodecahedron", "they only use vertices; it is a very simple compute".

Solid: k-mix `src/app/euclid-roofs.js` (cube corners (±1, ±1, ±1), roof points = cyclic permutations of (0, ±(1 + h), ±(1 − h²));
h = 1/φ the regular dodecahedron, cube edge 2, edge 2/φ, circumradius √3). Long edges = the cube's edges (pentagon diagonals, length 2);
short edges = the dodecahedron's edges (6 ridges + 24 slants, length 2/φ at h = 1/φ).

## Result (h = 1/φ, exact in ℚ(√5); `layers.py`, `exact.py`)

- Along each of the 10 three-fold axes the 20 corners lie in layers 1, 3, 6, 6, 3, 1 (heights ±√3, ±√15/3, ±√3/3). The two
  six-corner layers are parallel planes at distance √3/3 on either side of the centre (one third of the circumradius √3).
- Each six-corner layer is a **truncated triangle**: all six angles 120°, sides alternating 2/φ (a dodecahedron edge, squared 6 − 2√5)
  and 2 (a pentagon diagonal). Long to short and short to long, as DICTO saw.
- 10 pairs, 20 planes, 20 truncated triangles. The 60 long sides are the 60 pentagon diagonals, once each: 12 of them are the edges of
  Euclid's cube (each cube edge is a long side of exactly one truncated triangle), the other 48 are edges of the other four cubes of the
  dodecahedron. Each of the 30 short edges is a side of exactly two. Against Euclid's cube the 20 fall into 12 (through 2 cube corners:
  one cube edge, one ridge, two slants and two other diagonals as sides) and 8 (across the cube's 4 diagonals: 3 cube corners, 3 roof
  points; 3 slants and 3 other diagonals).
- Control: the 3-corner layers are equilateral triangles of side 2; the five-fold axes give layers 5, 5, 5, 5 and the two-fold axes
  2, 4, 2, 4, 2, 4, 2: no other truncated triangle (`layers.py`). `plates.py` checks every plane through three corners: at h = 1/φ only
  these 20 cut truncated triangles.
- Not great circles: each plane cuts the circumsphere in a **small circle** of angular radius arccos(1/3) ≈ 70.53° (19.47° short of a
  great circle — DICTO's "nearly great circles").

## The network (Sphericus of the 20 planes; `roofpaths.py`, `layers.py`)

- Every corner lies on 6 of the 20 planes; 60 pairs of planes share one corner, 120 share two (30 along a common edge, 90 two corners not
  joined by an edge); the 10 parallel pairs share none.
- All 180 non-parallel pairs meet within the solid (30 along a shared edge on the surface, 150 through the interior).
- Small circles: each non-parallel pair meets twice (360 crossings), at 80 points: the 20 corners (6 circles each; crossing angles
  15.52°, 44.48°, 60°, 75.52°) and 60 further points (2 circles each, crossing at arccos(1/4) ≈ 75.52°).
- None of the 20 planes is parallel to a face of the roofed cube (dodecahedron), the cube or the rhombic dodecahedron; the 8 across the
  cube's diagonals are parallel to the faces of the octahedron. So they are not a shifted Resonus of those solids.

## The heart and the pits (`exact.py` part B)

- The slabs between the 10 pairs meet in a **regular icosahedron** of edge 2/φ² (inradius √3/3): the 20 planes are its face planes. It
  takes (25 − 11√5)/6 ≈ 0.0672 of the dodecahedron's volume (dodecahedron 10 + 2√5, icosahedron 70/3 − 10√5).
- Vacuus test (DICTO's definition of the Vacuus-Solid (P, t), #123: each face dug as a pit with its tip on the face's axis at fraction t
  of the face's distance; walls through one edge and the tip). Each plane meets the axes of the two faces at each of its short sides at
  t = 5 − 2√5 (≈ 0.528) and t = −√5. All 60 walls of the **Vacuus-Solid (dodecahedron, 5 − 2√5)** lie in the 20 planes, three walls per
  plane, every (face, edge) wall exactly once; its 12 pit tips are the 12 corners of the icosahedron heart (distance √(5 − 2√5)). The
  pits take 2√5 − 4 ≈ 0.472 of the dodecahedron. This solid, a dodecahedron with pentagonal pits whose walls lie in the face planes of an
  icosahedron, matches the known **excavated dodecahedron**, a stellation of the icosahedron (H. S. M. Coxeter, P. Du Val, H. T. Flather,
  J. F. Petrie, *The Fifty-Nine Icosahedra*, 1938; M. Wenninger, *Polyhedron Models*, 1971, model 28) — identified from its description;
  depth to be compared with those sources before any public use. Not a Vacuus in DICTO's sense (his Vacuus plates pass through the
  centre); against Euclid's cube the 12 cube-edge planes are walls with tip at t = 1/φ on the cube face axes, but only for 2 of each
  face's 4 edges (the two edges under the gables of that face's roof, perpendicular to its ridge), so they are not the walls of a Vacuus-Solid of the cube.
- The layer planes are also the classical vertex layers of the dodecahedron along a three-fold axis; nothing here is new as geometry of
  the regular dodecahedron. What is DICTO's is seeing them in the roof construction as long–short paths.

## Along the roof slider h (`exact.py` part C, `roofpaths.py` part 4)

- The six-corner sets are coplanar **only at h = 1/φ** (every 4-point determinant is a multiple of h² + h − 1). Off 1/φ the 8 cube-
  diagonal sets split onto two levels: three cube corners at height 1 and three roof points at h + h² along the diagonal (defect
  |1 − h − h²|/(2√3)); the 12 cube-edge sets are skew likewise (defect sampled in `logs/roofpaths.log`).
- Still, across each cube diagonal a plane cuts a truncated triangle for **every** h: the plane through the three roof points
  (level h + h², h ≤ 1/φ; sides² 2(h + 1)²(h² − h + 1)²/(h² + h + 1) and 2(h + 1)²(h² − h − 1)²/(h² + h + 1)) and the plane through the three
  cube corners (level 1, h ≥ 1/φ; sides² 8h²/(h² + h + 1) and 8/(h² + h + 1)). At h = 0 the first is central (the cube's regular hexagon);
  at h = 1/φ both are the six-corner layer. These 8 planes bound an octahedron |x| + |y| + |z| ≤ min(h + h², 1).

## Also computed (earlier asks of the same day; data in the logs)

- Straightest continuation (unfolding; through a corner: half the total angle on each side, the rule of K. Polthier and M. Schmies,
  *Straightest geodesics on polyhedral surfaces*, 1998). From a short edge (ridge): the section by the coordinate plane containing it —
  a mirror of the roofs for every h, so a closed straightest path on a great circle (4 corners, hexagon: 2 ridges + 4 crossings) for
  every h checked (1/4, 1/2, 1/φ, 3/4, 9/10). From a long edge at h = 1/φ: closes after 26 pieces through corners 0, 1, 11, 17, 19
  (each passed twice), 18.43° from its best central plane; at h = 1/2 closes after 53 pieces; at h = 1/4, 3/4, 9/10 not closed within
  600 pieces. The truncated triangles are not straightest paths: at each of their corners they turn 18° from straight on the surface.
- Most-straight edge paths (`edgepaths.py`): with long and short edges only, the shortest closed path at h = 1/φ is a skew hexagon
  (cube edge, two slants over a gable, cube edge, two slants), not a plane section.

## Run order (each script ends FINAL ok with a control)

`layers.py` (the simple vertex-layer computation) · `exact.py` · `tt.py` · `plates.py` · `edgepaths.py` · `roofpaths.py` · `figs.py` ·
`PLAYWRIGHT_DIR=… ./shots.sh paths sphere` · `compose.py`. Library: `geom.py` (solid, unfolding tracer, deviation).
Cards: `renders/cards/roof-paths.png` (one pair, all 20, along the pair's axis), `renders/cards/roof-paths-sphericus.png` (small circles,
heart, pit walls). Colours: dodecahedron violet, cube green, icosahedron blue (app colours of those solids); path, circle and wall colours
label the ten axes (neutral palette).

## 9 Dec: the two sets of hexagons (DICTO: "hexagons that go through the centre and hexagons that don't; ones tied to vertices and ones that aren't")
Exact (Q(√5), cube edge 2): scripts/hexplanes.py, centralhex.py, axis_sections.py.
- Tied to vertices, off-centre: the 20 six-vertex planes are the only planes through 6 corners; all are truncated triangles (above). No central plane holds 6 corners.
- Through the centre and 4 corners (+2 edge points): 45 hexagons: 15 mirror planes (two opposite dodecahedron edges; angles 121.72°, 116.57°; other sides (5+√5)/2 squared) and 30 planes with two opposite pentagon diagonals (angles 113.61°, 132.79°; other sides (7−√5)/2 squared). Irregular hexagons.
- Through the centre and NO corner: the central section across each three-fold axis is a REGULAR hexagon, side φ (squared (3+√5)/2), all angles 120°; 10 of them. Along each three-fold axis: truncated triangle (−√3/3), regular hexagon (0), truncated triangle (+√3/3) — the truncated triangle evening out into the regular hexagon, as in the permutohedron (truncated octahedron) and the cube's central hexagon across a diagonal (DICTO's observation of the likeness).

## 9 Dec: Pacioli-style solids from the truncated triangle (DICTO: "not build the dodecahedron ... build other solids"; "in the same way that more of Pacioli's rectangles form an icosahedron through repetition and rotation")
Copies of the roof truncated triangle (sides 2 and 2/φ alternating, 120°), all through the centre, normal on a 3-fold axis, repeated by a rotation group; hull of the corners. FLOAT FIRST LOOK (1° scan of the in-plane angle; to be made exact):
- T or O, special angle A: 4 copies, 24 corners, 32 triangles + 6 squares (snub cube pattern, chiral), 3 edge lengths.
- T, special angle B: 4 copies, 24 corners, 6 squares + 8 hexagons (truncated octahedron pattern), 3 edge lengths.
- O, special angle B: 8 copies, 48 corners, 12 squares + 8 hexagons + 6 octagons (truncated cuboctahedron pattern), 3 edge lengths.
- I, special angle: 90 corners, 60 triangles + 12 pentagons + 20 hexagons (to identify).
Generic angles: only triangulated hulls; the solids appear at single configurations. Also found: smallest set of truncated triangles touching all 20 dodecahedron corners = 5 (120 sets); no set short of all 20 uses every corner equally.
Next: exact special angles (Q(√5)), exact face counts, copies coloured renders; then DICTO's read.

## CORRECTION (9 Dec): no "five-fold hexagon"
scripts/axis_sections.py used (0, 1, φ) as a five-fold axis; for this dodecahedron (cube vertices + (0, ±1/φ, ±φ) and cyclic) the five-fold axes are (0, ±φ, ±1) and cyclic. Along (0, φ, 1) the corners lie in layers 5, 5, 5, 5 (heights ±0.3249, ±1.3764 for cube edge 2), so the central section perpendicular to a five-fold axis crosses 10 edges: a decagon, not a hexagon. The "irregular hexagon across a five-fold axis" (sides² 16/5 and (13+5√5)/10) above is withdrawn: its plane is perpendicular to (0, 1, φ), which is not a symmetry axis of this solid. The three-fold (regular hexagon, side φ) and two-fold (mirror hexagon) sections stand. (Found by the Frustruus study, 2026-12-09-frustruus-cube-dodeca.)

## 9 Dec: axles — Partial Vacuus with the lines in structural form (DICTO: "partial vacuus could use the lines in structural form"; "see how the constructions build most logically")
Proposal: 10 rods on the three-fold axes, each carrying three plates (truncated triangle at ±√3/3, regular hexagon through the centre). Check (scripts/axles.py, float): whole plates collide — tt/tt: 30 share an edge, 150 cross, 10 parallel; hex/tt: 180 cross, 20 parallel; hex/hex: all 45 cross (common centre). So whole plates do not build. What builds: each truncated-triangle plate trimmed to its 3 pit-wall triangles of the excavated dodecahedron (Vacuus-Solid (dodecahedron, 5 − 2√5), DICTO's Partial Vacuus), which meet only along edges; the central hexagons only slotted (as physical Pacioli models). Render RENDER-axles-first-look-0912.png (whole plates, first look). Next: trimmed form (rods + 60 wall triangles), rod-wall contact check.

## 9 Dec: the trimmed form and its fins (DICTO: "render the trimmed version"; "I felt like the sunken lines were partitions for smaller structures of fins")
scripts/axles_trim.py, scripts/fins.py (float, closed forms matched to 9 digits):
- Trimmed: the 60 pit walls of the excavated dodecahedron (Vacuus-Solid (dodecahedron, 5 − 2√5); pit depth 2√5 − 4 of the inradius), 3 walls in each of the 20 truncated-triangle planes; no two walls cross. The walls are EQUILATERAL triangles of side 2/φ (the dodecahedron's edge): the classical excavated dodecahedron (60 equilateral faces, a stellation of the icosahedron).
- Rods: the 10 three-fold rods meet the walls only at the 20 dodecahedron corners (120 contacts = 20 × 6 walls); none passes through a wall, edge or pit apex.
- Fins (DICTO's partition): from the centre to all 90 edges (30 outer, 60 sunken). Rooms: 60 congruent tetrahedra (centre, pit apex, two corners), one kind, each with a mirror; volume (3 − √5)/6 each, 30 − 10√5 in all = (10 + 2√5) − (12√5 − 20).
Renders: RENDER-axles-trimmed-0912.png, RENDER-partial-vacuus-fins-0912.png.
