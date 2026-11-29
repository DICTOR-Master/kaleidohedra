# The three-corner-cut tetrahedron fills space (30 Nov 2026)

DICTO's shape (from his search conversation, 30 Nov; DICTO "no this is it i believe"): a regular tetrahedron of edge 3 with three of
its four corners cut at depth 1 (cut tetrahedra of edge 1): a heptahedron with 3 triangles, 3 pentagons, 1 hexagon, 10 vertices,
15 edges; equivalently the uniform truncated tetrahedron with one small tetrahedron put back.

RESULT (exact, scripts/tiling_exact.py, data/tiling_exact.out, FINAL ok): it fills space. Copies of H on the fcc lattice of cube
side 4 and copies of its point reflection through (2,2,2) (= H turned by a half-turn, since H has mirror planes) on the same
lattice: volume 8 each, two per fcc cell of volume 16; each piece separated by a face plane from all 340 neighbours checked.
This is the quarter-cubic honeycomb (truncated tetrahedra + tetrahedra, 1:1) with each small tetrahedron glued to one truncated
tetrahedron (a translation-invariant matching). Control: the truncated tetrahedron alone fails the volume test (23/3).

WHY ONE THIRD (Dehn invariant, by hand, to be written out in the paper): cutting regular tetrahedra of edge c from k corners of a
regular tetrahedron of edge e gives Dehn invariant (6e - 6kc) (x) arccos(1/3); arccos(1/3)/pi is irrational, so it vanishes only at
c = e/k. Space-fillers have Dehn invariant 0 (Debrunner 1980, to be opened), so k = 3 forces c = e/3, the shape here. k = 4 gives
e/4 = the truncated tetrahedron of Damasceno et al. (reported in DICTO's search conversation; source to be opened).
k = 2 (c = e/2), TESTED (scripts/k2_cover.py, data/k2_cover.out): the piece is the octahedron of the octahedron-tetrahedron honeycomb
with two corner tetrahedra on faces meeting at one vertex, a hexahedron (2 rhombi, 2 trapezoids, 2 triangles); the honeycomb's cells
group exactly into such pieces on a periodic block of side 4 (32 pieces, exact cover), so it fills space. Very likely known
(simple grouping of a classical honeycomb; Goldberg 1977 hexahedra to check). So k = 2, 3, 4 all fill space at c = e/k.

PRIOR ART (open): Goldberg, On the space-filling heptahedra, Geom. Dedicata 7 (1978) 175-184, doi 10.1007/BF00181630: not freely
available (Internet Archive: no copy; scholar.archive.org behind a browser check); DICTO to borrow/copy. Also Goldberg 1976
(10.1007/BF00150781), 1977 (10.1007/BF00181585). Until read: no claim of novelty.
Sources checked (30 Nov): Cromwell, Polyhedra (CUP 1997, archive.org polyhedra0000crom, read by DICTO, search "Goldberg"): Goldberg only
in Ch. 6 (his tristable deltahedra, Fig. 6.3, with Wunderlich's and Mason's models), nothing on space-filling heptahedra. MathWorld Heptahedron and Space-Filling Polyhedron pages (read by DICTO 30 Nov): no
space-filling heptahedra; Goldberg mentioned for his hexahedra only (so the search conversation's "16 of 34 heptahedron types" is
NOT confirmed from MathWorld; source unknown, not to be quoted). Springer: no preview of Goldberg 1978.
Grunbaum and Shephard, Tilings with congruent tiles, Bull. AMS 3 (1980) 951-973 (downloaded by DICTO 30 Nov; library copy
grunbaum-shephard-1980-tilings-congruent-tiles.pdf): cites Goldberg 1972-1979 incl. the heptahedra paper, gives NO list of
heptahedra, and says (p. 958, Problem (E)): Goldberg "has obtained many examples ... but there is no proof or claim that his lists
are complete". So even Goldberg 1978 could not show the shape is absent from all of space-filling literature; it could only show it
is (or is not) in his list.
NOTE for citing: the "Debrunner [1980]" in that survey is about tilings of higher-dimensional spaces by simplices; the Dehn-invariant
result for space-fillers is a different Debrunner 1980 paper (Zerlegungsgleichheit von Pflasterpolyedern mit Wuerfeln, Arch. Math.
35 (1980), to be opened before citing).

Figure: figures/heptahedron-spacefiller.png (scripts/render.py): (a) the piece, (b) 32 pieces pulled apart, (c) assembled.
