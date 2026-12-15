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

## One common piece for all five solids? (DICTO 16 Dec: "finding a common heptahedra that could make all five shapes, but
sounds impossible") — IMPOSSIBLE, by Dehn's invariant (argument, no compute)
Dehn invariant D(P) = Σ over edges length ⊗ dihedral angle, in R ⊗ (R/πQ); additive under dissection, D(λP) = λD(P), mirror images
equal. If one polyhedron P (copies at any sizes, mirrors allowed) dissects the cube, then 0 = D(cube) = Σ λ_i D(P), and since the
pieces' D are all multiples of D(P) the same sum argument gives D(P)... precisely: D(cube) = (Σ λ_i) D(P) with Σ λ_i > 0, so
D(P) = 0; then D(tetrahedron) = (Σ μ_j) D(P) = 0, false (the regular tetrahedron's dihedral arccos(1/3) is not a rational multiple
of π: Dehn 1901). So no single piece, of any shape, builds both the cube and the tetrahedron (nor the octahedron, icosahedron or
dodecahedron, whose Dehn invariants are also non-zero). This is the classical answer to Hilbert's third problem (Dehn 1901;
space-fillers have D = 0: Debrunner 1980). Each DICTO Heptahedron fills space, so has D = 0: that is why 60 of them make a PITTED
dodecahedron and never the solid itself.
Open, not excluded by Dehn: one common piece for the five PITTED bodies (their invariants are zero).
