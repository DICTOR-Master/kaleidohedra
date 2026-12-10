# DICTO's octet heptahedron (10 Dec 2026)
DICTO: "I have a section of octet built from pet bottles and I only just realized it is a heptahedron (different kind) but still interesting it is two octahedra and three tetrahedra joined into one piece"; "it is two heptahedral arrangements joined with an extra tetrahedron added in alignment so two sides joining three triangles now have four triangles". With Claude (Anthropic).

**Found (scripts/octet_pieces.py, exact lattice enumeration; control: octahedron + tetrahedron on a face gives 7 faces, 3 rhombi + 4 triangles).** Of the 24 face-connected pieces of 2 octahedra + 3 tetrahedra in the octet (up to symmetry), exactly ONE has 7 faces, and it is DICTO's: faces of 1, 1, 2, 3, 3, 4, 4 unit triangles. It is convex (scripts/describe.py, edge 1): 8 corners, 7 faces, 13 edges, volume 11 unit tetrahedra = 11√2/12:
- 2 equilateral triangles (side 1);
- 1 rhombus (side 1, two triangles);
- 2 trapezoids (sides 1, 1, 1, 2; three triangles);
- 2 parallelograms (sides 2, 1; four triangles) — DICTO's "two sides ... now have four triangles".

**Does it fill space alone? No (exact, classical).** Its Dehn invariant is 2·D(octahedron) + 3·D(tetrahedron) = 2·12 ℓ⊗(π − α) + 3·6 ℓ⊗α = −6 ℓ⊗α ≠ 0 (α = arccos 1/3, α/π irrational), and a polyhedron that fills space alone has Dehn invariant 0 (Debrunner 1980). Equivalently: the octet has twice as many tetrahedra as octahedra; the piece has 2 : 3.
**Lead:** the piece with one more tetrahedron (2 octahedra + 4 tetrahedra, the octet's own 1 : 2 ratio) has Dehn invariant 0. Whether piece + tetrahedron fills space (and how it sits in the octet layers; link to study 2026-12-10-hexoct-heptahedra) is the next check.

## DICTO's reading, confirmed (scripts/octet_small.py: faces of every face-connected join of ≤ 2 octahedra and ≤ 4 tetrahedra)
DICTO (10 Dec): "no a normal octet pair only has four sides but sticking an extra tetrahedron on makes seven for one or two such arrangements".
- 1 O + 1 T (one "heptahedral arrangement"): 7 faces, convex (3 rhombi + 4 triangles).
- 2 O + 2 T (the octet pair, two arrangements): 8 faces, convex: four trapezoids (3 triangles each) + 4 triangles — the "four sides".
- 2 O + 3 T (the pair + the extra tetrahedron in line): 7 faces, convex: two trapezoids become parallelograms of four triangles — DICTO's piece.
Other convex joins in the range: 1 O + 2 T (6 faces, two kinds incl. the rhombohedron), 1 O + 3 T (5, the frustum), 1 O + 4 T (4, the tetrahedron of edge 2), 2 O + 4 T (6, two kinds).

## Standing (DICTO 10 Dec: "it must fill space, but it is only derivative?!")
Piece + tetrahedron (2 O + 4 T, the octet's mix; a convex 2 O + 4 T join is a parallelepiped) fills space because the octet does: derivative. Decision: recorded curiosity only (unique convex 7-faced 2 O + 3 T join; not a space-filler alone, Dehn); no paper, no further runs unless it appears in the HexOct layer work.
