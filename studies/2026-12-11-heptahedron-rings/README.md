# The simplest DICTO heptahedron in security rings (11 December 2026)

DICTO 11 Dec 2026: "render only simplest type first, caps on all faces, scale of four security ring triangles at the face of the
amputations". The heptahedron of #126 from a regular tetrahedron (edge 3; three corners cut off by a third, the fourth kept), with
a PET-bottle-cap security ring laid as a triangle of side 1/2 over every face, so each cut face is 4 rings.

Counts (scripts/render_rings.py, checked in the script): the three faces at the kept corner 28 rings each (a triangle of side 3
less two corner triangles of side 1: 36 − 8), the base hexagon 24 (36 − 12), the three cut faces 4 each: **120 rings**.

Render: figures/heptahedron-rings.png (z-buffer renderer of studies/2026-10-31-hexoct-ring-build; gold faces, cut faces light,
ring sides drawn thin). Copy in the reading folder: RENDER-heptahedron-rings-1112.png. Ties not drawn (to confirm with DICTO:
B1NR three points per ring, or two per shared side as in the HexOct ring build).
With Claude (Anthropic).

## The five Platonic solids (DICTO 11 Dec: "more interested in the platonic solids initially", option 2)
Every DICTO heptahedron is an affine image of the regular one, so the heptahedra of the five #126 Platonic bodies (cone from the
centre over each face, squares and pentagons split at their centres) take the same 120-ring layout; only the ring shapes change.
Ring sides against the mean side s, and ring angles (scripts/platonic_rings.py, float; platonic-rings.json per face):
dodecahedron 0.76–1.26 s, 37°–90°; icosahedron 0.98–1.03 s, 58°–63° (almost no strain); cube 0.65–1.29 s, 35°–90°;
tetrahedron 0.77–1.26 s, 35°–109°; octahedron 0.84–1.19 s, 45°–90°. Renders: figures/platonic-rings-b1nr.png, -six.png.

## Scutoid-Frustum, hexagon to pentagon, in rings (DICTO 16 Dec 2026: built the heptahedron from B1NR; "yes render the 108-ring
## scutoid frustum")
Found by studies/2026-12-16-coordseq-coincidences sf_rings.py: in the heptahedron's own lattice (faces in the four tetrahedron plane
directions = the stella octangula planes, corners on the lattice, so every face tiles by whole ring triangles), the only
hexagon-to-pentagon Scutoid-Frustum with offsets 0..6: ends hexagon 30 rings and parallel pentagon 23; sides two pentagons 15 + 15,
three quadrilaterals 8 + 8 + 8, one triangle 1 whose lower corner is the scutoid corner; 12 corners, three edges at each: 108 rings
(the heptahedron: 120). Render scripts/render_sf_rings.py (counts asserted in the script), figures/scutoid-frustum-rings.png. Ties not
drawn.

## Tetrahedral star: TO core + four heptahedra (DICTO 16 Dec 2026: "what would a tetrahedral star of 4 heptahedra and TO core look like")
scripts/render_tet_star.py (exact checks in Fractions, then render figures/tetrahedral-star-TO-heptahedra.png). TO corners = permutations
of (0, +-1, +-2); a heptahedron of the same edge on each of four alternate hexagons, restored corner outward. Two settings, 60 degrees apart:
A (flush): all 12 heptahedron pentagons lie in the planes of the TO's other four hexagons; the star (volume 64 = TO 32 + 4 x 8) fills a
regular tetrahedron of edge 6 TO edges (volume 72) except a groove along each of the six edges (floor = a TO square, walls = two
heptahedron triangles); the six grooves together = 8 = exactly one heptahedron. Corners sharp (the restored corners).
B (turned 60 degrees): no faces flush: an open four-armed star (same volume 64).
Could stars interlock (DICTO 16 Dec)? scripts/star_tiling.py (results-star-tiling-2026-12-16.txt): stars at every point of 4Z^3, all
alike, would match in volume (64 per point = two TO cells; each cell at 4Z^3 + (2,2,2) receives four heptahedra) but the four
heptahedra entering a cell OVERLAP (settings A and B). Reason: each heptahedron runs from the cell's hexagon to the centre of the
opposite hexagon, so it passes through the cell's centre: a cell holds at most one, leaving 3/4 of it empty. So no tiling with the
star cores on the TO frame. Not excluded: tilings off that frame; the angles do not forbid it (dihedral angles of star A: 70.53
corner edges, 109.47 triangle/big face, 125.26 groove floor/big face, reflex 234.74 groove floor/triangle; 125.26 + 234.74 = 360 and
70.53 + 109.47 = 180, so a groove floor edge can take another star's reflex edge).
Interlock search, TO-core stars (job star-interlock, scripts/star_interlock.py; control: TO alone finds exactly the bcc lattice):
periods in Z^3, all 10,795 lattices with one star per period and all 43,435 with two (second same way up or turned over, every integer
offset): NO tiling for star A or star B (192 resp. 96 lattices pack one star; none takes a second).

## Tetrahedral star with a TT core (DICTO 16 Dec: "I meant a TT core from the beginning ... four limbs ... tetrahedral star ... regular
## tetrahedron"; "TO" was a typo for TT)
scripts/render_tt_star.py (results-tt-star-2026-12-16.txt, figures/tetrahedral-star-TT-heptahedra.png): TT core (corners permutations
of (3,1,1), even minus signs, edge 2 sqrt2, volume 184/3), a heptahedron of the same edge (volume 64) on each of its four hexagons.
Setting 1 (limb mirrors the core): open four-armed star. Setting 2 (limb turned 60 degrees): all 12 limb pentagons flush with the core's
4 triangles; the star (952/3) fills a regular tetrahedron of edge 5 core edges (1000/3) except a V-groove along each edge (together 16).
Space-filling, by the Dehn invariant (additive; alpha = arccos 1/3; s = TT edge): D(heptahedron) = D(TT) + D(corner tetrahedron)
= -6s (x) alpha + 6s (x) alpha = 0, so D(TO star) = 0 (no obstruction; but the search above found no tiling); D(TT star) = D(TT) =
-6s (x) alpha != 0, so the TT star CANNOT fill space alone in any arrangement (Debrunner). It can only with a partner that cancels:
one small regular tetrahedron of the core's edge per star (D = +6s (x) alpha): star + tetrahedron = 952/3 + 8/3 = 320. That is the
pyrochlore idea (tetrahedra filling the gaps of truncated tetrahedra, as in the quarter cubic honeycomb): search next.
- DICTO "the star then becomes a tetrahedron star no?": EXACT (scripts/tt_star_grooves.py, FINAL ok): the six V-grooves of the
  setting-2 TT star are exactly six small regular tetrahedra of the core's edge (8/3 each); filling all six completes the regular
  tetrahedron of edge 5 core edges (952/3 + 16 = 1000/3). But that whole tetrahedron cannot fill space (Dehn invariant = that of a
  regular tetrahedron, not zero). Filling exactly ONE groove makes the invariant zero (core -6s + one tetrahedron +6s): the
  tetrahedron with five grooves is the candidate one-piece space-filler; the search with separate tetrahedra (job ttstar-pair) covers
  the same balance.
- Breathing pyrochlore 5 : 1 (DICTO 16 Dec "breathing pyrochlore again perhaps"; "yes render it"): scripts/render_breathing.py,
  figures/star-pyrochlore.png (DICTO named it "Star Pyrochlore", 16 Dec), FINAL ok: TT stars (large tetrahedra, edge 5 core edges, grooved) at the A sites of a diamond
  net with bonds 6b, small tetrahedra (edge 1 core edge) at the B sites; every star corner shared with exactly one small tetrahedron;
  no overlaps (13 stars + 28 small tetrahedra drawn). Open framework (pyrochlore cages empty). Links to the 14 Dec breathing
  pyrochlores of the truncated octet (studies/2026-12-14-to-pyrochlore: ratios 2 and 5/4).
- Star Pyrochlore cages (DICTO 16 Dec "an interesting fill could go in connected voids / cages"; scripts/star_pyro_cages.py, exact
  volumes + overlap LP on a patch of 115 pieces, FINAL ok): the cages are two truncated tetrahedra whose hexagons have sides alternating
  5 and 1 core edges (truncated triangles): LARGE cage around the empty sites A + 6b = tetrahedron of edge 22 cut at 10 (its triangles
  are star faces, edge 10), volume 2216; SMALL cage around A - 12b = tetrahedron of edge 14 cut at 2 (its triangles are small-tetrahedron
  faces), volume 904. Per repeat: star with grooves filled 1000/3 + small tetrahedron 8/3 + 2216 + 904 = 3456 exactly; no overlaps: the
  four kinds TILE space. With the grooves open, grooves and cages form the connected voids.
  DICTO "small tetrahedral star?!": a small cage with small tetrahedra on its four triangles is a small tetrahedral star (TT core +
  four tetrahedron limbs); but each small tetrahedron faces four small cages and there is one per cage, so as a partition each small
  cage takes one (open: whether groove-fillers complete the other three limbs).
  Render (DICTO "render it with the cages"): scripts/render_star_pyro_cages.py, figures/star-pyrochlore-cages.png (one star + four
  small tetrahedra + the four large cages see-through; one small cage see-through with its four small tetrahedra).
- DICTO "do we have the complementary shape a TO?!" (for the TO-core star): its six grooves are not tetrahedra but WEDGES: 2 <= x <= 3,
  |y-z| <= 3-x, |y+z| <= x-1 for the groove over the TO square x = 2: square floor (side sqrt2), two trapezoids flush with the big
  faces (sides sqrt2 and 2 sqrt2), two triangles (the limbs' triangles), ridge = a stretch of the big edge, 2 sqrt2 long; volume 4/3
  each (integral of 2(3-x)(x-1)); six fill the hull: 64 + 8 = 72. No TO arises: pyrochlore cages are always truncated tetrahedra
  (triangles + hexagons, no squares), and a large truncated tetrahedron is not a union of TOs (its faces lie in tetrahedron planes, a
  TO's squares do not).
- Two Star Pyrochlores (DICTO 16 Dec "two star pyrochlores?!"): scripts/render_to_star_pyro.py, figures/two-star-pyrochlores.png,
  FINAL ok: the TO-core star (regular tetrahedron of edge 6 TO edges, wedge grooves) with small tetrahedra of one TO edge, corner to
  corner on a diamond net with bonds 7/2 n: breathing 6 : 1 (13 stars + 28 small tetrahedra, shared corners exact, no overlaps), beside
  the TT one (5 : 1).

**Cleo-Icos star (16 Dec): CLOSED by DICTO** ("both the TO and TT worked so wasn't needed"). Kept only the fact checked: a solid of Cleo-Icos pyramids alone has nonzero Dehn invariant and cannot fill space alone.
- **TT STARS + SMALL TETRAHEDRA FILL SPACE (16 Dec 2026, EXACT).** Job ttstar-pair (sample points): setting 1 no tiling (334,645
  lattices of covolume 640); setting 2: 6 lattices with a tiling by two stars (one turned over) + two small tetrahedra per period. Exact
  check scripts/star_pair_exact.py (results-ttstar-exact-2026-12-16.txt, FINAL ok): all 6 exact: volumes 2 x 952/3 + 2 x 8/3 = 640 =
  covolume, and no two convex pieces overlap over ALL lattice vectors in the box (separating axes, Fractions); negative control (one
  tetrahedron moved) overlaps. Tiling 1: period HNF (8,4,0,20,12,4), star turned over at (2,6,2), tetrahedra at (6,6,2) and (4,0,0)
  (turned over). Render scripts/render_tt_tiling.py, figures/tt-star-tiling.png. The 6 lattices: congruence classes not yet sorted
  (likely related by the cube's symmetries). Dehn invariants cancel as planned (2 x -6s + 2 x 6s).
- **Sorted and identified (16 Dec, DICTO "sort the six first"; "is it known or possibly ours?").** scripts/star_pair_classes.py: the 6
  tilings are ONE tiling (each maps onto every other by a rotation; 8 symmetries fixing a star; negative control not congruent).
  scripts/star_pair_decompose.py (FINAL ok): each limb = a truncated tetrahedron of the core's size + its apex tetrahedron (exact), so a
  star = 5 TT + 4 small tetrahedra; per period 10 TT + 10 small tetrahedra; every interior TT shares all four hexagons with TTs, all
  STAGGERED (point reflection through the hexagon's centre; no eclipsed contact). That is the quarter cubic honeycomb (Föppl 1914; the
  all-c member of the heptahedra stacking family). So: the filling of space is KNOWN; what is new is the grouping of the quarter cubic
  honeycomb into congruent TT-core stars (two orientations) plus loose small tetrahedra.

## The grooves in the tiling (DICTO 16 Dec: are the stars Vacuus-like, tetrahedra carved along their edges? scripts/tt_groove_fill.py, FINAL ok)
Each TT star is the regular tetrahedron (volume 1000/3) less six grooves, each a small regular tetrahedron of volume 8/3 (tt_star_grooves.py).
In the tiling the six grooves of a star are filled thus: 2 are exactly small tetrahedra of the tiling (same corners); each of the other 4 lies
wholly inside one limb of a neighbouring star the RIGHT WAY UP (exact facet test), not at that limb's corners. The turned-over stars
fill none of them. So the right-way-up stars interlock through each other's grooves; the turned-over stars and the other small
tetrahedra fill what lies outside the stars' tetrahedra.

## Name and prior art (16 Dec 2026)
DICTO named the form: **Sulcus-Solid (tetrahedron, 1/5)** = regular tetrahedron of edge 5 (small-tetrahedron edges) with six small
regular tetrahedra cut out along its edges; = 5 truncated tetrahedra + 4 tetrahedra (5 x 184/3 + 4 x 8/3 = 952/3 = 1000/3 - 6 x 8/3).
Sulcus-Solids = solids grooved along their edges (edge twin of Vacuus-Solids). Prior-art search (web, standard + extended): quarter
cubic honeycomb pages (Wikipedia; Föppl 1914 cited there), triakis truncated tetrahedron and its honeycomb (TT with four low pyramids,
not this), truncated tetrahedron pages (MathWorld, Wikipedia), the space-filling truncated tetrahedron (Damasceno, Engel, Glotzer 2012),
Vismath edge-truncation article (edges cut by a cube, a different construction), inside-out dissections (arXiv 2411.06584): no name found
for this 5 TT + 4 T cluster or for a tetrahedron grooved along its edges. Not searched: Wenninger, Holden, the polytope wikis' cluster
lists in full.
