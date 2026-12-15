# Five DICTO Heptahedra in one solid (DICTO 16 Dec 2026)
Question (DICTO): "is it possible to build a shape using all five DICTO Heptahedra and only those five?" Sense chosen by DICTO:
a closed solid (sense 2), sizes free; only if impossible, fixed sizes.

## Step 1: faces up to similarity (scripts/faces_similar.py, 16 Dec, FINAL ok; floats, margins large; exact check to follow)
Each piece has 7 faces (3 triangles, 3 pentagons, 1 hexagon); over the five pieces 17 face shapes up to similarity. ONLY ONE is
shared between different kinds: the regular hexagon (outer face) of the I, O and T heptahedra. The D and C heptahedra have no
face similar to any face of another kind (their hexagons are not regular: D 126, 108, 126, 126, 108, 126; C 135, 90, 135, ...).
Consequence: if pieces must meet WHOLE FACE TO WHOLE FACE, a D piece can touch only D pieces and a C piece only C pieces, at any
sizes; so no connected solid of that kind contains all five. Fixed sizes only remove matches. Dihedral angles per piece listed in
the log (D: 58.28, 60, 72, 90, 108, 120, 121.72; I: 69.09, 72, 108, 110.91; C: 45, 60, 90, 120, 135; T: 35.26, 60, 120, 144.74;
O: 54.74, 90, 125.26).
Open: the sense with PARTIAL face contact (a face lying against part of a larger face, as bricks do), which is trivially possible
for a loose cluster; a meaningful version needs a further condition (e.g. a convex result, or every face of the outside flat).
