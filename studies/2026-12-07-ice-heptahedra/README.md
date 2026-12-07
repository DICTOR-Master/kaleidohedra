# Ice heptahedra (DICTO 7 Dec 2026: "a heptahedron based on the triakis truncated tetrahedron?!")

Context: stacking-disordered ice mixes cubic (diamond network) and hexagonal (lonsdaleite network) stacking; DICTO's aim "one
piece, any stacking" moved from close packing (RD / TRD) to tetrahedral networks. With Claude (Anthropic). Float.

scripts/ice_cells.py (FINAL ok; bonds checked: 4 neighbours at 1 in both):
- **Cubic ice (diamond):** oxygen cell = triakis truncated tetrahedron (16 corners, 30 edges, 4 hexagons + 12 triangles).
  #126 cut on its centre tetrahedra: **60 heptahedra in 3 kinds (12, 24, 24)**; each fills space by #126 Corollary 2.
- **Hexagonal ice (lonsdaleite, ideal):** oxygen cell 15 corners, 24 edges, 11 faces (7 triangles, 3 hexagons, one 9-gon across
  the c axis: the bisector of the vertical bond; checked: no false corners; 3 corners where 4 faces meet).
  48 heptahedra in 6 kinds (3, 6, 6, 6, 6, 21).
- **Shared kinds: 1.** So the two cells' heptahedra are not one common set: this decomposition does not give "one piece, any
  stacking" for ice. (Atoms at a cubic/hexagonal boundary in disordered ice have yet other cells: not computed.)
Shells of the cubic-ice heptahedra: job iceshells (3 shells, dodecahedron control).

## The hexagonal-ice cell IS DICTO's three-heptahedra solid (7 Dec)
DICTO recalled the 11-faced space-filler with a nine-gon (study 2026-12-03-three-piece-solid: 3 heptahedra of the triangular
bipyramid round one apex; 15 corners, 24 edges, 7 triangles + 3 regular hexagons + 1 nine-gon; fills space with 2 copies in
different orientations). scripts/same_shape.py (FINAL ok): same 15 corners; sorted corner-distance lists equal up to scale (max
difference 1e-7; scale 0.408248 = 1/√6 three-piece : ice cell). So, to float precision, **the three-heptahedra solid is the oxygen
(Voronoi) cell of ideal hexagonal ice / lonsdaleite**, which explains why it fills space with two orientations (the two atom sites
of the hexagonal net). To do before claims: exact congruence (corner matching, as in the congruence rule), and prior art for the
lonsdaleite Voronoi cell (likely described in crystallography: then the credit is: the cell is known; DICTO's construction of it
from three bipyramid heptahedra, and its link to #126, are his).

## EXACT (scripts/exact_same.py, sympy, FINAL ok)
The three-heptahedra solid (canonical: triangular bipyramid of edge 1, the three #126 pieces round one apex) and the oxygen Voronoi
cell of ideal lonsdaleite (a = 1, c = √(8/3), u = 3/8; every corner checked exactly inside all bisector planes) have 15 corners
each, and one similarity of scale exactly 2/3 maps all 15 corners of the cell onto the solid's, exactly. (The script's "faces 26"
line counts neighbours touching the cell at a corner as well as true faces; the face count is 11, from ice_cells.py.)
The map has determinant sign −1, but the solid has mirror planes (three-fold symmetric with mirrors), so no mirror claim is made.
**Result: DICTO's three-heptahedra solid IS the oxygen cell of ideal hexagonal ice (lonsdaleite), exactly.**
Credit (to settle with prior art): the cell is probably known in crystallography; the pieces are DICTO heptahedra (#126 cut), whose
general class is Goldberg's 7-XVI (1978); building the cell from three of them is DICTO's (study 2026-12-03).

## Shells (job iceshells, FINAL ok; dodecahedron control clean)
- Cubic-ice cell: shells 180, 360, 600 new (= 60 x 3, 6, 10); 1200 total; 0 overlapping pairs.
- Hexagonal: shells 144, 288, 480 new (= 48 x 3, 6, 10); 960 total.
