# Cleo-Icos and the 600-cell (12 Dec 2026)
DICTO 12 Dec: "perhaps heptahedra could build the surface of the 120-cell or 600-cell anyway ... so a fold wouldn't be needed";
"start pilots, I like the Cleo-Icos idea" (Scutoid-Frusta 4D cells on the back burner). With Claude (Anthropic).
The cells of a regular 4D polytope are flat; the curvature is only in the gluing (5 regular tetrahedra round an edge leave
7.3561 degrees in flat 3D; none in the 600-cell). So pieces that fill each cell, matching across faces, fill the surface.

## P3: the DICTO Heptahedra T, O, I are shadows of 4D vertex stars (scripts/pilot_stars.py, data/pilot_stars.txt, FINAL ok)
The regular polytopes with tetrahedral cells {3,3,q} (q = 3, 4, 5: 5-cell, 16-cell, 600-cell) have as vertex links the
tetrahedron, octahedron and icosahedron. Exactly (sympy, Q(sqrt5)): the neighbours of a vertex v lie in one hyperplane; the
orthogonal projection along v onto it sends v to the centre of the link and each regular cell (v, a, b, c) of the star to the
centre tetrahedron (centre, a, b, c) of the link solid. The projection is affine, so cutting the three outer corners at 1/3
commutes with it. Hence: **the regular tetrahedron cut at three corners by 1/3 (Conway and Torquato's heptahedron), placed
in every cell of the vertex star with v kept, has as its shadow the DICTO Heptahedron of the link solid**: 4 pieces of the
5-cell -> T, 8 of the 16-cell -> O, 20 of the 600-cell -> I, the Cleo-Icos (checked against the Cleo-Icos itself up to
similarity: scale φ). The three heptahedra on triangular faces are one 4D piece seen from the three polytopes with
tetrahedral cells: regular in 4D, squashed in the shadow, and with gaps (7.36 degrees round each edge for 20) if laid flat
unsquashed. (D and C come from pentagon and square faces and are not of this kind.)

## P1: the whole surface from cut pieces, one kept corner per cell
Every cell can keep one corner and lose the other three (at 1/3): the surface is then 600 cut pieces plus 1800 small corner
tetrahedra (edge 1/3 of the cell edge) gathered round the vertices. The neat version, every chosen vertex keeping its
whole star (30 stars of 20 = 30 Cleo-Icos clusters in 4D), needs an exact cover of the 600 cells by vertex stars:
- 600-cell: NONE (Algorithm X, exhaustive). No set of vertices has exactly one in every cell.
- 16-cell: yes, two antipodal vertices (16 cells = 2 stars of 8: the surface = 16 O-type cut pieces + small corners).
- 5-cell: none (5 cells, stars of 4; control).
So the 16-cell's surface is two whole O stars; the 600-cell's can be built from cut pieces only with partial stars.

NEXT (pilots): how many kept-corner assignments give the most whole Cleo-Icos stars (largest packing of disjoint vertex
stars, i.e. vertices pairwise not sharing a cell); whether the small corner tetrahedra can be merged with neighbouring pieces
into heptahedra; the 120-cell (dodecahedral cells, link tetrahedron: its stars give T-type shadows of a different piece).

## Whole stars (scripts/max_stars.py, FINAL ok)
The most whole vertex stars the 600-cell holds (vertices pairwise not in a cell = not adjacent; exact maximum independent
set, networkx): 24, covering 480 of the 600 cells; the 24 vertices are those of an inscribed 24-cell (mutual distances 1,
√2, √3, 2). 120 cells are left for partial stars.

## Zometool (scripts/zome_check.py; DICTO 12 Dec: "is there a build recipe we can make for zome tool for heptahedra?")
Only the Cleo-Icos (I) is standard Zome: every edge is red (5-fold) or blue (2-fold), and with the icosahedron of edge
3 blue struts (radius 3 red struts of the same size) every edge is 1 or 2 struts of one size. One piece: 12 red, 6 blue,
13 balls (the three edges from the centre are 2 red in a row). The 20-piece cluster round one centre: 84 red, 90 blue,
85 balls. T, O and C have edges off the red/yellow/blue directions (need green struts); D has edges in no Zome direction.

## Decision 1: heptahedra only on the 600-cell surface? (DICTO "yes to all 123", 12 Dec)
- With one kept corner per cell, no: a cell holds one cut piece and three separate corner tetrahedra, and pieces cannot
  cross cells (the cells lie in different hyperplanes). Inside one cell, putting k corners back gives 7 - k faces (6, 5, 4),
  never a second heptahedron.
- Filling a cell with smaller cut pieces: scripts/cell_fill.py (exact, FINAL ok) tests the space tiling of study
  2026-11-30-heptahedron-spacefiller. No regular tetrahedron of edge 3, 6, 9 or 12 (piece edge 3), in the piece's
  orientation or the reflected one, at any integer position, is an exact union of its tiles (some tile always crosses the
  boundary). So that tiling gives no heptahedra-only cell; other arrangements of the piece remain untested.

## Decision 2: render (scripts/render_zome.py)
RENDER-cleo-icos-zome-1212.png (first) and -v2-1212.png (single piece turned to show it in 3D), reading folder: one piece and
the 20-piece cluster in Zome colours with part counts.

## Decision 3: 7-XVIII, 7-XVIII-0 stay open (Goldberg's "unsymmetric dodecahedron" not specified in the held table pages).

## Decision 2 (DICTO "yes to all 123", 12 Dec): the cells outside the 24 whole stars (scripts/leftover.py, FINAL ok)
With the 24 whole Cleo-Icos stars on the inscribed 24-cell (480 cells), the other 120 cells use exactly the 96 vertices
outside the 24-cell (5 left cells at each) and fall into **24 clusters of 5: a central tetrahedron with a tetrahedron on
each of its four faces** (face graph: 24 components of 5 cells and 4 shared faces; 24 cells of degree 4, 96 of degree 1).
Control: 2 x 96 faces shared among them + 288 shared with star cells = 4 x 120. So the 600-cell's surface is exactly
24 Cleo-Icos stars (20 cells each) + 24 five-tetrahedron clusters (24 x 20 + 24 x 5 = 600). (The snub 24-cell is what
remains when the 24 stars are removed; its 120 tetrahedra are these clusters.) In heptahedra: every cell can carry one cut
piece; the stars keep their centre corner; how the clusters keep corners (centre cell and its four caps) is the next
choice to make.

## Prior art for the twenty-heptahedra sphere (12 Dec, two web searches; DICTO "has anyone built a twenty heptahedra sphere before")
Adds to the 30 Nov check (study 2026-11-30-heptahedron-spacefiller, README "PRIOR ART"). Not found stated: twenty
three-corner-cut tetrahedra round one point (the pitted truncated icosahedron), nor any build of it. Known and related:
the face pattern (20 hexagons, 12 pentagons: the truncated icosahedron; here the pentagons are pits); the 20-tetrahedron
icosahedral cluster with its gaps for regular tetrahedra (Wolfram Demonstrations "Twenty Tetrahedra in Icosahedral Cluster";
the "20G" ball of the Elser–Sloane quasicrystal, arXiv 1311.3994, arXiv 1702.06824); Conway and Torquato's icosahedral packing of
regular tetrahedra (20 per cell, PNAS 2006, PMC1502280); dense packings of truncated tetrahedra (Jiao and Torquato,
arXiv 1107.2300); the Mackay icosahedron; icosahedral twins of truncated tetrahedra by seeded growth (RSC Nanoscale Horiz. 2022).
Searches cannot show that nobody has built it; they show it is not stated in these places.

## Pit drop larger than exact (scripts/pit_drop.py, float pilot; DICTO 12 Dec "pilot")
Cleo-Icos growth: each of the 12 pentagonal pits is filled by the 5 pieces round its axis moved out by (2/3)V. With the drop
k (2/3)V: k = 1 (control): no overlap, pits exactly full. k > 1: still no overlap anywhere (the pit stars only move apart);
gaps open of two kinds:
- in each pit, a pentagonal cup under the lifted star (the pit is shallow: depth about 0.28 for |V| = 1.90, so already at
  k = 1.1 about 83% of the pit, 0.060 of 0.072, is empty; at k = 1.25 the star clears the pit entirely);
- CORRECTED by scripts/pit_net.py (face contacts with positive shared area): the stars of different pits never touch in
  the exact 80-piece growth (0 contacts; the first pilot's "330 contacts between pits" came from a faulty contact test, so its
  "slabs between neighbouring stars" are withdrawn). The exact growth has 150 face contacts: 60 body-star, 60 within a star,
  30 body-body. Lifting the stars opens exactly the 60 body-star contacts, all by the same thickness 1.0787 (k - 1) (the lift
  times the cosine of the pit wall's angle to the axis); the other 90 only slide; none closes.
So a larger drop gives 12 separate pentagonal cups, one per pit, each a shell of five equal plates of uniform thickness
(for small lifts), and each star floats in its own cup. They do not join into a net (the stars never touched), so this is
not a Vacuus-like net of the whole shell. Compensation is simple: one pentagonal cup spacer (five equal plates) per pit
restores every contact. For a large lift (k about 1.25 and above) the star leaves the pit entirely (first pilot).

## Radial growth (scripts/radial_shell.py, float pilot; DICTO 12 Dec "projected lines from a common center", "yes pilot")
The shell between the 20-piece body B and k B (scaled about the centre), cut by the planes through the centre that bound the
pieces: each outer face of each piece gives one frustum (the cone from the centre over the face, between the face and k times
it). For k = 2 and k = φ: 80 pieces, adding up exactly to (k^3 - 1) vol B (control):
- 20 hexagonal frusta (12 corners, 8 faces: two hexagons and six trapezoids), over the hexagons;
- 60 triangular frusta (6 corners, 5 faces), over the pit walls; the five round a pit join into one pentagonal cup-frustum,
  so the pits of k B are those of B scaled by k (they carry over at any k).
Per original piece: one hexagonal frustum and three triangular frusta. Every shell of a run in ratio k repeats the same
shapes, k times larger: concentric skins round the centre at any k, as DICTO expected; the price is that the shell pieces
are frusta, not the heptahedron itself.

## Grooves for the 14-cap rim-node ball (13 Dec 2026)
DICTO asked for a groove pattern to orient the user, as the other DICTOspheres carry the RD diamonds, the cuboctahedron squares
and truncated triangles, and 12 pentagons. DECIDED (DICTO 13 Dec: "faces"): the grooves are the face edges of the caps (each cap
in the middle of its own face, edges = points equally far from two caps): 12 pentagons + 2 hexagons (closing caps 13, 14 = the
hexagons, an axis for orientation). scripts/ball14_grooves.py (exact count, FINAL ok: 36 edges, 27 of them between tied caps,
9 between near but untied caps), ball14_grooves_fig.py, renders/RENDER-rim-node-14cap-grooves-1312.png (caps as true spherical
circles, angular radius 25.1 deg). The alternative (grooves along the 27 tie lines, 15 faces) was not chosen.
DICTO 13 Dec: the redraw of the earlier hub figures (RENDER-pet-hubs-1212/-v2) is not wanted ("dont bother"); the 14-cap ball with face grooves stands.
Net (13 Dec, DICTO asked for a net of how the 14 caps connect): scripts/ball14_net.py, renders/RENDER-rim-node-14cap-net-1312.png; stereographic from cap 13; the 27 ties have rim-to-rim gaps 0.1 to 9.9 deg: 12 touching (0.1 to 2.4 deg) and 15 bridging (5.4 to 9.9 deg), no gaps between. v2 (DICTO 13 Dec): touching ties green, bridging ties orange, renders/RENDER-rim-node-14cap-net-v2-1312.png.
FOLDING NET (13 Dec, DICTO: a net folds into the construction, all caps the same size; colours high visibility): scripts/ball14_foldnet.py unfolds the 14-face solid (cap planes tangent at 1.18 d), 13 folds, no overlaps (separating axes); 13 ties across folds drawn as bars, 14 across cut edges lettered A-N; renders/RENDER-rim-node-14cap-foldnet-1312.png. The stereographic 'net' images are projections, not nets.
foldnet v2 (DICTO 13 Dec): hexagon caps 13 and 14 tied to ALL SIX neighbours (12 ties, all bridging/orange); 32 ties in all; cut-edge tie bars run from the cap rim to the edge.
foldnet v3 (DICTO 13 Dec: 'the ties dont need to connect, I just need to see the points they touch'): bars and letters removed; one dot per neighbour on each cap rim, square to the shared edge (true direction); for him to read clock positions.
Fifths/sixths test (13 Dec, DICTO 'yes please do'; TEST ONLY, design unchanged): scripts/ball14_regular.py (random starts: none valid), ball14_regular_local.py (from the 12 Dec placement, no-overlap hard): best largest departure per cap 1:36.0 (forced exactly: sockets 2, 6 fixed 216 deg apart round cap 1 with only cap 14 between, mirror => 108/108), 2,6:37.6, 3,5:24.7, 7,8:18.2, 4:3.7, 9,10:6.4, 11,12:6.1, 13:2.3, 14:5.3; closest caps 50.14 deg. Saved W_regular.npy on host /tmp/tb.
