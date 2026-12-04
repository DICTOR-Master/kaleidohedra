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

## Lean (4 Dec, for #126 Version 3, Theorem 10)
Module `lean/Stars.lean` (library namespace `DictoHeptahedraProof`; in the #126 entry as `DictoHeptahedra/Stars.lean`, local entry
commit 060f8f7, 63 compared theorems; not public, not submitted). With Claude (Anthropic). Proved, no sorry, standard axioms only:
- `cornerAt_eq_third`: in any real vector space the corner cut at v (barycentric coordinate at v at least 2/3) is the image of the
  tetrahedron under the homothety of centre v, ratio 1/3; `tetra_eq_cut_union`: tetrahedron = heptahedron (`cutTet`) and its three
  cut corners.
- `volume_cornerAt`: 27 · μ(corner) = μ(tetrahedron) for any Haar measure in dimension 3; `volume_cutTet`: 9 · vol(heptahedron) =
  8 · vol(tetrahedron) for every tetrahedron of R^3 (standard simplex: corners disjoint, overlaps in the planes m_i = 2/3 of volume
  zero; then a linear map).
- The tetrahedral-octahedral vertex star (atom 0, neighbours (±6, ±6, 0), …; corners indexed by coordinate m, signs s, kind o):
  `fcc_star_cover` (the 48 corners cover |x0| + |x1| + |x2| ≤ 2), `fcc_star_disjoint` (open cones disjoint: a point names its corner
  by its signs, its largest coordinate and the kind), `fcc_star_walls` (each wall through the atom in exactly two corners; kernel
  computation in 18 blocks `walls_m*_*_w*`), `fcc_star_card` (48).
- Negative controls (`lean/negative-controls`, each fails to compile, job hepta126-stars5): cover claimed out to 3; disjointness for
  closed cones; a corner cut at a half taken for the one-third homothety; walls counted with one corner removed.
- Build and checks (jobs hepta126-stars5 to stars7, FINAL ok): entry build ok; `#print axioms` of the 8 new compared theorems:
  propext, Classical.choice, Quot.sound; con-ron alone per decided declaration: the walls theorem as one `decide` took 6.1 GB, so it
  was split into 18 blocks of 0.40-0.43 GB each; `fcc_star_cover` 0.16 GB, `fcc_star_card` 0.10 GB.
- Comparator controls added to studies/2026-12-03-heptahedra-goldberg/palomar_gate_controls.txt: `9 *` for `27 *` in
  `volume_cornerAt`; one corner per wall in `fcc_star_walls`. Gate A on 060f8f7: FINAL ok (63 of 63 axioms standard, three kernels
  accept, 18 min, cgroup peak 23.7 GB, five comparator controls rejected; Goldberg study README).
Not formalised: part (b) of Theorem 10 for other honeycombs and points (the paper's proof through the triangulation of space), (d)
(Vacuus fins) and (e) (Voronoi corners); these rest on the proof and on the exact checks above.

## Figure 16 of #126 Version 3 and prior art (4 Dec; DICTO "1-6 ok", decisions 3 and 4)
renders/: `scripts/star_scenes.py` (exact geometry from scripts/star_law.py; asserted: 48, 48, 24 corners, solid stars, each corner
the one-third copy of its tetrahedron, star volume = 1/27 of the tetrahedra round v, exactly; log scripts/star_scenes.log, FINAL ok)
-> `shots.mjs` (house renderer, 1600 px, print host) -> `scripts/star_compose.py` (card, #118 v2 style) -> `stars.png` (#126 v3
Figure 16): the vertex stars of the tetrahedral-octahedral (24 + 24 corners, red/yellow), cubic (48, green) and bitruncated cubic
(24, slate) honeycombs, whole and pulled apart, cells of equal edge. Prior-art search for Theorem 10: prior-art.md (sources checked,
verdict). Referee note (Fable, 4 Dec): the Lean doc's "144 inner walls" are 144 corner faces through the atom = 72 walls (each in two
corners); to be corrected at the next entry commit. With Claude (Anthropic).

## Proposition 10 (4 Dec, DICTO "8-10 ok", decision 8)
The star law is now Proposition 10 of #126 (each part elementary, as the known/new paragraph says). Entry commit 44b45a5 (local,
not public, not submitted): "Theorem 10" made "Proposition 10" in README, formalization.yaml and the Challenge, Solution and Stars
doc comments, and the Stars module doc now says 144 faces through the atom, three per corner, making 72 walls (the referee note
above, closed); statements unchanged; lake build of Stars, Challenge and Solution ok. Mirrors: lean/Stars.lean here, and
study 2026-12-03-heptahedra-goldberg/lean; lean/entry_docs.py updated to match. With Claude (Anthropic).
