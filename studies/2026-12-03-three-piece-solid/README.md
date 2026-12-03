# The three-heptahedra solid: exact form, and it fills space (3 December 2026)

DICTO asked (3 Dec): "can this solid build anything?" The solid: the only convex union of three heptahedra found by the
three-piece search of 1 Dec (studies/2026-11-30-heptahedron-spacefiller, mix_n.py, render_three.py). Work with Claude (Anthropic).

## 1. Exact form (scripts/exact_coords.py, exact_solid.py, exact_check.py; sympy, no floats)
The solid is the three heptahedra of the **triangular bipyramid** (two regular tetrahedra glued on a face; edge 1) that lie round
one apex N, left in place. Each piece is the cone from the bipyramid's centre O (the centroid of the shared face) to one face, its
three face corners cut at 1/3 (#126 Corollary 2: each piece fills space). Equivalently: the upper regular tetrahedron of the
bipyramid, coned from the centre of its base face into three pieces, each trimmed.
- 15 corners, 24 edges, 11 faces: 7 triangles (1 equilateral, 6 right), 3 regular hexagons, 1 nine-gon (in the base plane).
- Volume 2√2/27 = 3 × 2√2/81 (the hull's volume equals the sum of the pieces': a convex union, exact).
- Dihedral angles, exact cosines −√6/3, −1/2, −1/3, 0, 1/3: 144.74°, 120°, 109.47°, 90°, 70.53° (tetrahedron–octahedron family).
- The numeric coordinates of 1 Dec agree with this exact solid to 9e-8 (distance profiles).

## 2. The bipyramid
By construction two copies glued nine-gon to nine-gon are the bipyramid's six heptahedra (its body): the lower half is the mirror
image in the base plane, which is a turned copy because the solid has vertical mirror planes.

## 3. It fills space (exact torus SAT, scripts/tsat.py + geom.py copied from studies/2026-11-21-rt-pyramids-sat; kinds3.py, run3.py)
Coordinates ×9 (integers). Orientations: the 48 signed permutation matrices (8 distinct for the solid); translations in the fcc
module spanned by the vertex differences. Torus 6·module (det 3456): **SAT with 2 copies**, solved in 15.7 s (data/pilot_three_6.json).
- Independent exact check (scripts/verify_tiling.py, integer separating-axis test over all pairs of copies and lattice translates
  within reach): 458 pairs, 0 overlaps, 2 × 1728 = 3456 = det of the period lattice: **a periodic tiling of space by the solid**.
- Negative control: the same model with one copy shifted by one unit: 8 overlaps, FAILED (data/control_shifted.json).
- Positive control: one heptahedron (HEPTA, 24 orientations), same torus: SAT with 6 copies, verified.
- The two copies are in different orientations (not point reflections); neighbours share 6 corners (hexagon contacts); the
  nine-gon is not glued nine-gon to nine-gon in this tiling.

## 4. Running
dbb job body-torus: does the bipyramid body (BODY kind, two copies on the nine-gon) tile? Tori 12³ and three 12·12·6 shapes,
3 h each. (Pilot: 6·6·12 has no room for a placement; 12³ undecided at 200 s.)

## Leads
- Draw the tiling (which faces meet which); is it face to face?
- Prior art: the solid is a trimmed regular tetrahedron; search before any claim of novelty.
