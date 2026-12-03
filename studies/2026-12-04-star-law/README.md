# The star law: cut corners gather into solid stars in every honeycomb (3–4 Dec 2026)
DICTO 3 Dec ("ok go ahead with both"): decision 1 = is the star a general law; decision 2 = marked stars forcing a stacking.
With Claude (Anthropic). scripts/star_law.py, logs/star_law.out (job star-law, FINAL ok). Exact (Fractions).

Rule (the DICTO Heptahedra cut, #126): each cell of a face-to-face honeycomb is cut into tetrahedra from its centre Z: (Z, face) for
a triangle, (Z, F, a, b) per edge ab of a larger face with centre F; each keeps Z and loses its three outer corners at 1/3. The
corners cut at one point v (a vertex or a face centre) gather into the STAR at v.

| honeycomb | point | corners | solid | surface = 1/3 Vacuus fins | corner points = v + 1/3 of | centres = Voronoi vertices of v |
|---|---|---|---|---|---|---|
| tetrahedral-octahedral | vertex | 48 | yes | 48/48 | 14 cell centres, 12 vertices | yes (RD) |
| cubic | vertex | 48 | yes | 0/48 | 8 centres, 12 face centres, 6 vertices | yes (cube) |
| cubic | face centre | 8 | yes | 8/8 | 2 centres, 4 vertices | – |
| bitruncated cubic (permutahedra) | vertex | 24 | yes | 0/24 | 4 centres, 6 face centres, 4 vertices | yes |
| bitruncated cubic | square centre | 8 | yes | 8/8 | 2 centres, 4 vertices | – |
| bitruncated cubic | hexagon centre | 12 | yes | 12/12 | 2 centres, 6 vertices | – |
| rhombic dodecahedral | 3-fold vertex | 24 | yes | 0/24 | 4 centres, 6 face centres, 4 vertices | no |
| rhombic dodecahedral | 4-fold vertex | 48 | yes | 0/48 | 6 centres, 12 face centres, 8 vertices | no |
| rhombic dodecahedral | rhombus centre | 8 | yes | 8/8 | 2 centres, 4 vertices | – |
Controls: the tetrahedral-octahedral line reproduces 3 Dec (positive); one tetrahedron removed -> not solid (negative).

LAW (checked in these 9 cases; general argument: the tetrahedra meeting v surround it, and the cut is a homothety):
(1) In every honeycomb the corners at each vertex and each face centre form one solid star, the one-third copy (centre v) of the
    tetrahedra round v; together with the heptahedra they fill space.
(2) Its surface is one-third Vacuus fins exactly where every tetrahedron at v has its other two outer points on a cell edge: at
    every face centre, and at the vertices of triangle-faced cells (the tetrahedral-octahedral stars). At the vertices of cells with
    larger faces the surface is one-third copies of the walls (centre, face centre, vertex) instead.
(3) The star's corners are v and the thirds of the cell centres, face centres and vertices round it. At a vertex the cell centres
    are its Voronoi vertices when the cells are the Delaunay cells of the vertices (tetrahedral-octahedral, cubic, bitruncated
    cubic); not for the rhombic dodecahedral honeycomb.
So "atomic" holds for the close-packed (and cubic, bcc-permutahedron) frames; "Vacuus" holds for triangle-faced cells and for
every face-centre star.

## Decision 2: marked stars forcing a stacking (desk analysis, no run)
- The T and O heptahedra are indifferent to the stacking (3 Dec), so a forcing key would sit on the stars.
- Known obstruction (aim note 11-05): a rule that sees only a finite number of neighbouring layers cannot force an aperiodic word;
  any such rule also allows a periodic stacking (a finite graph of layer states has a cycle). Marks on stars that are the same
  across each layer are exactly such a rule. So letter-level star marks cannot force Fibonacci (impossible, by that argument).
- Marks that vary within a layer reduce to the keyed-site problem of 11-12/13 (one marked piece per close-packed site; the star
  has 48 corners, the same 48 states per site as the keyed RD, so the capacity bound of 12 Nov applies). That search is paused by
  DICTO until a hopeful piece or new mathematics; the stars are neither (they sit on the same sites with the same states).
- Outcome: marked stars are not a new route. Correction to my 3 Dec estimate ("the most direct route yet"): it was overstated.
