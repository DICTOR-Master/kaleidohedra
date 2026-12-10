# DICTO's octet heptahedron (10 Dec 2026)
DICTO: "I have a section of octet built from pet bottles and I only just realized it is a heptahedron (different kind) but still interesting it is two octahedra and three tetrahedra joined into one piece"; "it is two heptahedral arrangements joined with an extra tetrahedron added in alignment so two sides joining three triangles now have four triangles". With Claude (Anthropic).

**Found (scripts/octet_pieces.py, exact lattice enumeration; control: octahedron + tetrahedron on a face gives 7 faces, 3 rhombi + 4 triangles).** Of the 24 face-connected pieces of 2 octahedra + 3 tetrahedra in the octet (up to symmetry), exactly ONE has 7 faces, and it is DICTO's: faces of 1, 1, 2, 3, 3, 4, 4 unit triangles. It is convex (scripts/describe.py, edge 1): 8 corners, 7 faces, 13 edges, volume 11 unit tetrahedra = 11√2/12:
- 2 equilateral triangles (side 1);
- 1 rhombus (side 1, two triangles);
- 2 trapezoids (sides 1, 1, 1, 2; three triangles);
- 2 parallelograms (sides 2, 1; four triangles) — DICTO's "two sides ... now have four triangles".

**Does it fill space alone? No (exact, classical).** Its Dehn invariant is 2·D(octahedron) + 3·D(tetrahedron) = 2·12 ℓ⊗(π − α) + 3·6 ℓ⊗α = −6 ℓ⊗α ≠ 0 (α = arccos 1/3, α/π irrational), and a polyhedron that fills space alone has Dehn invariant 0 (Debrunner 1980). Equivalently: the octet has twice as many tetrahedra as octahedra; the piece has 2 : 3.
**Lead:** the piece with one more tetrahedron (2 octahedra + 4 tetrahedra, the octet's own 1 : 2 ratio) has Dehn invariant 0. Whether piece + tetrahedron fills space (and how it sits in the octet layers; link to study 2026-12-10-hexoct-heptahedra) is the next check.
