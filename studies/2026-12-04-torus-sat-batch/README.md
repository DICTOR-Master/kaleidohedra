# Torus-SAT batch: #93's ten wedge combinations, the TRD pyramid control, and a three-periodic C + T + O (4 December 2026)

DICTO's decision 10 of 3 December, "1 2 and 6 ok go ahead" on 4 December. Gaps: L1 (#92/#93 row: the tilings not face to face,
#93's 7 + 3 combinations, the TRD centre pyramids) and R15 / L14 (#47's question of a C + T + O filling periodic in three directions)
of the 21 Nov gap study and of the Concordance gap check of 3 Dec (studies/2026-12-03-concordance-gaps, "One torus-SAT batch").
Work with Claude (Anthropic).

**Purpose.** Each case ends possible (a tiling, checked exactly), impossible in a stated scope, or open with its blocker. The aim was
to FIND tilings.

## Method
Exact torus SAT (one Boolean variable per placement on R^3 / Lambda; Kaplan's method), from studies/2026-11-21-rt-pyramids-sat
(tsat.py, geom.py copied unchanged). New here (scripts/msat.py): several piece kinds with their own exact volumes, every count vector
with sum n_l vol_l = vol(Lambda) solved in turn (exact cardinality per kind, guarded by a selector literal), lower bounds per kind,
extra translation steps (a finer grid than the vertex module), case hooks (kinds.py), and the ring Z[sqrt2] (ring.py) beside Z[phi].
A SAT model is a periodic tiling (no two interiors meet on the torus, checked exactly; volumes add up, asserted); every SAT model used
below was checked again by scripts/verify.py (independent integer separating-axis test over all pairs of copies and lattice translates,
exact volume sum, a shifted copy as negative control, and for R12 the wedge combination at every generic point of every edge).
UNSAT is a proof that no tiling exists in the stated scope only.

Fault found and fixed in the pilot: pysat's ITotalizer encodes only "at most"; the first pilot used it for "exactly" and could return
models with too few pieces (caught by the volume check: a C + T + O "SAT" with one piece). Replaced by guarded exact cardinality and an
assertion on the model volume; all instances below ran after the fix (the pilot models used here were re-verified independently).

## (a) #93, R12: which of the ten combinations of Table 1 occur (gap L1)
Piece: the centre pyramid R12 of the rhombic dodecahedron (corners (+-2,0,0) and (+-1,+-1,+-1) here; #93's units x 2). Wedges:
pi/3 at the base (rhombus) edges, pi/2 at the lateral edges to the 4-fold corners, 2pi/3 at the lateral edges to the 3-fold corners.
Combinations (counts of pi/3, pi/2, 2pi/3): round an edge E600, E320, E040, E401, E121, E202, E003; on a face F300, F020, F101.

SAT scope: class O (the 12 pyramids of one rhombic dodecahedron, translations only), translations in Z^3 (half of #93's unit; finer
than the vertex module, so pieces may slide), every period lattice of Z^3 with N = 3n/4 <= 24 pieces up to the cube group (729 lattices),
the combination required at a generic point of an edge of a piece at the origin (all sub-segments between crossing parameters, exact).

| combination | verdict | where (exact, verified) |
|---|---|---|
| E600, E040, E202 | occur | periodic tiling, 6 copies, lattice 2Z^3 (#93 units: the unit cube lattice): data/models/r12_E600_2.0.0_0.2.0_0.0.2.json |
| E003, E401, F300, F020, F101 | occur | periodic tiling, not face to face, 3 copies, lattice (2,0,0), (1,2,0), (0,1,1): data/models/r12_F300_2.0.0_1.2.0_0.1.1.json; figure RENDER-r12-F300.png |
| (also) E202, E600, F020, F101, F300 | occur | periodic tiling, 6 copies, lattice (2,0,0), (0,2,0), (0,1,2): r12_E600_2.0.0_0.2.0_0.1.2.json; RENDER-r12-E600.png |
| E320, E121 | occur, but not in class O | see below |

**E320 and E121.** (i) Impossible in class O, for every tiling (periodic or not), by edge directions: in class O every pi/2 edge lies
along a coordinate axis and every pi/3 and 2pi/3 edge along a body diagonal, so no line carries both. The SAT agrees: 1458 instances,
all UNSAT, already at the hook (no edge point admits the combination). (ii) Both occur in a tiling with pieces of two frames, by hand
from #93 Proposition 3 and checked exactly (scripts/halfspace_lines.py, log logs/tsb-half.log): in a Proposition 3 tiling the plane
x + y = k meets no tile (0 of 1296 tiles in the box); along it, each side carries z-lines with wedges 90 + 90 and lines along
(-1, 1, +-1) with 60 + 60 + 60 or 60 + 120 (both occur). Keep the tiles below the plane; above it put the tiles above the plane of a copy
of the same tiling turned about the plane's normal (by arccos(1/sqrt3), so that its z-line falls on a (-1, 1, 1) line) and translated
along the plane so the two lines coincide. Two half-space tilings along a common plane make a tiling. At generic points of that line
the wedges are 60 + 60 + 60 + 90 + 90 (E320) or 60 + 120 + 90 + 90 (E121). So **all ten combinations of #93 Table 1 occur**; eight in
periodic tilings with all pieces parallel, E320 and E121 only with turned pieces. Open: a tiling periodic in three directions showing
E320 or E121 (blocker: the turn by arccos(1/sqrt3) makes the two half-spaces' in-plane periods incommensurable in this construction;
a SAT needs a two-frame module).

The quarter-unit grid run (R12_SCALE=2) was stopped after part of its first level (646 instances, all UNSAT): redundant, since (i)
covers all class-O tilings.

## (a') TRD centre pyramids (the control of L1; #93 open point 2)
Pieces: the 12 centre pyramids of the trapezo-rhombic dodecahedron (Voronoi cell of an hcp atom, ideal ratio): 6 rhombus pyramids R
(congruent to R12) and 6 trapezoid pyramids Z, equal volume. Scope: the 24 orientations of the hexagonal close-packed frame, translations
in the vertex module (affine integer coordinates (3u, 3v, 4z); overlaps and volume ratios are affine invariants), every sublattice with
N <= 12 pieces up to the frame group, plus the hcp lattice (N = 24).

| case | verdict | model (verified) |
|---|---|---|
| control: hcp lattice, at least one Z | SAT (the TRD tiling) | models/trdp_control_hcp_3.0.0_0.3.0_0.0.8.json, 24 copies |
| Z alone (no R) | SAT: **the trapezoid pyramid fills space by itself** | models/trdp_Z_alone_3.0.0_1.1.0_0.0.4.json, 4 copies; RENDER-trd-Z-alone.png |
| a Z not in a whole TRD | SAT | models/trdp_Z_not_whole_3.0.0_2.2.0_1.1.2.json, 4 copies (all Z) |
Counts: Z alone 53 SAT / 190 UNSAT; Z not whole 98 SAT / 145 UNSAT (data/trdp_summary_N12.json). So the TRD's pyramids, like the
rhombic dodecahedron's (#93 Theorem C), do not rebuild their solid: the trapezoid pyramids can be arranged without any whole TRD.
Prior art for the trapezoid pyramid alone (searched 5 Dec 2026, DICTO "3 ok"): **not found in the sources checked.**
The piece (hcp neighbour distance 1): base an isosceles trapezoid with parallel sides 1/sqrt6 and 2/sqrt6, legs sqrt6/4; apex at the
TRD centre, height 1/2; side edges sqrt6/4 at the two ends of the short side, sqrt2/2 at the two ends of the long side; dihedral
angles 60 deg at all four base edges, 120 deg at the side edges from the short side, 90 deg at those from the long side (sum 44 pi/12).
Compared with every pyramid in Goldberg's tables of space-filling pentahedra, by edge lengths and by which base corners carry which
side edge (both unchanged by a mirror image, so the comparison holds for the piece and its mirror image):
- 5-II-0 (1972): legs equal forces all four side edges equal; ours has two lengths. No.
- 5-VIII-0 (1972): with equal legs the long-side corners carry sqrt2 x leg = 0.866 (ours 0.707); it also has a 45 deg dihedral. No.
- 5-IX, 5-X (1972): 45 deg dihedrals or a 90 deg base edge; ours has neither. No.
- 5-XIII-0, 5-XIV-0 (1974, sum 44 pi/12 like ours): the side edges equal to the legs sit at two DIAGONAL base corners; in ours they sit at
  the two ends of the short side. No.
- 5-VI-0, 5-III, 5-IV: rhombic or square base. No.
So the piece is not one of Goldberg's listed pentahedra. Goldberg says his list "may not be complete" (1972, p. 442; 1974, section 6).
Sources checked (library first, full text read where marked):
- Goldberg, The space-filling pentahedra, J. Combin. Theory A 13 (1972) 437-443: Tables II parts 1-2 and text READ (library cited/goldberg-1972-space-filling-pentahedra.pdf).
- Goldberg, The space-filling pentahedra II, J. Combin. Theory A 17 (1974) 375-378: Table II part 3 and text READ (library cited/goldberg-1974-space-filling-pentahedra-II.pdf).
- Goldberg, On the dodecahedral space-fillers (1981): passage on the trapezo-rhombic dodecahedron read; no pyramid dissection.
- Grunbaum and Shephard, Tilings with congruent tiles (1980): passage on Goldberg's pentahedra read (lists not claimed complete).
- Library full-text search of all 148 PDFs for trapezo-rhombic / trapezoid(al) pyramid / space-filling pentahedra: hits listed above only; also Goldberg 1976, 1977, 1978, 1979, 1981 (octahedra), 1982 (mentions of pentahedra only).
- Web (5 Dec): "trapezo-rhombic dodecahedron pyramid space-filling trapezoid pyramid"; "space-filling quadrilateral pyramid isosceles trapezoid base classification pentahedra". Pages seen as search summaries only: Wikipedia and MathWorld Trapezo-rhombic dodecahedron; Wolfram Demonstrations (TRD and hcp); Wikipedia Space-filling polyhedron, Pentahedron; MathWorld Space-Filling Pentahedron. None gives a pyramid dissection of the TRD or this pyramid as a space-filler.

## (b) #47: C + T + O periodic in three directions (gaps R15, L14)
Pieces: cube C, regular tetrahedron T, regular octahedron O, edge 1 (x 4 here). Scope (frame F1): the 48 signed permutations, each also
composed with the 45 degree turn about a coordinate axis (C 4, T 8, O 4 orientations); coordinates in Z[sqrt2]; translations in the
module M spanned by the vertex differences (rank 6, dense); apex classes of height h^2 <= R2 (distance in Z^6 to the span of Lambda);
period lattices spanned by three vectors of M of 6D norm^2 <= 24 with det = 64a + 32b sqrt2, a, b >= 1, a + 3b <= 10 (a cubes, b
octahedra, 2b tetrahedra per period: the counting map of #44 forces n_T = 2 n_O), up to the 48 signed permutations: 1593 lattices;
R2 = 4, 8, 12, 16. All three kinds required.

**RESULT: none in this scope.** All 6372 instances (1593 lattices x R2 = 4, 8, 12, 16) are UNSAT: 4208 after a full SAT run
(largest: 254 apex classes, 3936 placements, at most 124 s), 2164 because a required kind has no placement fitting the torus
(a piece meets its own translates). No instance hit the 600 s cap. Data: data/cto_summary_all.json (every instance: lattice, R2,
verdict, classes, placements, count vectors); logs/tsb-cto-part1.log (R2 = 4), logs/tsb-cto2.log (R2 = 8, 12, 16).
Positive controls of the same engine and frame (scripts/cto_controls.py, logs/cto_controls.log): the octet in the axis frame
(fcc lattice, 1 O + 2 T), the octet in the 45 degree frame, and the cube lattice are all found.
**Verdict: open.** No tiling of space by C, T and O of edge 1 (all three used, no connector) that is periodic in three directions,
has all pieces in frame F1, all reference corners in one coset of the vertex module, a period lattice in the list and apex classes of
height R2 <= 16. Blockers: (1) other frames: #47's slab construction needs the octet's (111) planes parallel to cube faces, a frame
with entries in Q(sqrt2, sqrt3) (rank-12 module), not covered; (2) larger lattices and heights; (3) no impossibility argument yet
(a slab stack is never three-periodic, #47 v3; this batch adds the scoped search for non-slab arrangements).

## Files
scripts/: msat.py (multi-kind torus SAT), kinds.py (R12, TRDP, CTO; hooks), ring.py (Z[sqrt2]), run.py (driver), cto_lattices.py,
verify.py (independent check), halfspace_lines.py, render_tiling.py + render_cleo.py (house renderer, copied), render_all.sh;
cto_controls.py, concordance_edit.py; tsat.py, geom.py copied unchanged. data/: instances.tar.xz (one JSON + log per instance:
r12/, r122/ = quarter grid, trdp/, cto/; 19 631 files), summaries (r12_summary_S1_N24.json, trdp_summary_N12.json,
cto_summary_all.json, cto_lat_n24_N10.json = the lattice list; *_N6 and *pilot* = pilot runs), models/ (the cited verified tilings
with their .verify.json). logs/: job logs. figures/: RENDER-*.png. Jobs: tsb-pilot, tsb-verify, tsb-r12, tsb-half, tsb-render,
tsb-cto (stopped after R2 = 4, see below), tsb-cto2.

## Leads
- E320 / E121 in a tiling periodic in three directions (two-frame module).
- Prior art: the trapezoid pyramid of the TRD alone; the 3-copy non-face-to-face R12 tiling.
- #93 open point 1 (a structure theorem) stays open; this batch answers which local combinations occur.
- C + T + O: a second frame (octet (111) planes on cube faces, Q(sqrt2, sqrt3)); or an impossibility proof for three-periodic tilings.
- Copies of the renders: ~/Documents/papers-to-read/RENDER-r12-F300.png, RENDER-r12-E600.png, RENDER-trd-Z-alone.png; report PDF
  TORUS-SAT-BATCH-2026-12-04.pdf (source papers/reports/2026-12-04-torus-sat-batch).

- 2026-12-04 23:35 attention check: tsb-cto (first run) hung after its pool crashed at 22:14 (ConnectionRefusedError) and was stopped; tsb-cto2 (from 22:14) carries the CTO batch on. In error, the check also killed 7 orphan-looking pool workers that belonged to tsb-r12 (started 22:08), which broke tsb-r12 during stage 2 (grid 1/4, at level N = 6). Stage 1 (grid 1/2, N <= 24) had completed in tsb-r12.log. Stage 2 is rerun in full as tsb-r12b (23:55).
- 2026-12-05 attention check: tsb-r12b (quarter-grid rerun) stopped as redundant, matching the study's decision; the edge-direction argument in (a) covers every tiling with parallel pieces. Its partial log (all UNSAT) is on the host only.
- 2026-12-05 (DICTO "render of trapezoid pyramid please"): figures/RENDER-trd-Z-piece.png by scripts/render_z_piece.py (job zrender3, FINAL ok): (a) the piece in its see-through TRD, (b) apex up, (c) from below with the trapezoid base; the script asserts the apex is the TRD centre and the base a planar trapezoid (exactly one pair of parallel sides). Copy in papers-to-read.

## Solids built from copies of the trapezoid pyramid (DICTO 5 Dec: "maybe forms other unknown shapes by construction"; plan A)
Script scripts/z_clusters.py (job zclust2, FINAL ok; data/z_clusters.json), descriptions scripts/z_describe.py, z_cross_section.py.
- The 4-copy tiling is **not face to face**: each piece shares two faces whole and touches neighbours on its other three faces only
  in part (297 partial faces on 99 inner pieces). The whole-face joins line the pieces up in **columns along the hcp c-axis**, each
  piece turned a half-turn against the next (about an axis across the column).
- Each column is a prism whose right-angle cross-section is an **equilateral triangle of side 1/sqrt3** (hcp distance 1); the tiling
  is the triangular-prism honeycomb with every column cut by slanted planes. The base trapezoid of each pyramid lies in a side face
  of the column; the apex lies on the opposite side edge.
- All 36 connected clusters of 2, 3, 4 pieces (one piece in the base period) fall into 3 congruence classes (exact isometries of the
  rational metric, mirror images included), all convex, 5 faces (2 triangles, 3 quadrilaterals), 6 corners, 9 edges:
  - 2 copies: an oblique triangular prism, end triangles isosceles (sqrt6/4, sqrt6/4, sqrt2/2), side edges 2/sqrt6, at 35.26 deg to the end normal.
  - 3 copies: a truncated triangular prism, parallel side edges 2/sqrt6, 3/sqrt6, 4/sqrt6, the two end triangles congruent and at
    arccos(1/3) to each other.
  - 4 copies: the oblique prism of the 2-copy class, twice as long.
  Each class tiles space (cut every column into consecutive blocks of that many pieces; every block of a size is congruent).
- Controls: the four base copies congruent to copy 0; a moved corner is not; the merged faces of each
  class enclose the summed volume with no holes.
- Against Goldberg 1974 section 4 (same setting: a prism of equilateral cross-section cut by planes into truncated prisms ABCDEF
  whose end triangles are congruent with DF = AB, DE = BC, EF = AC, copies placed by translation and a 120 deg turn): our pyramid
  (F = C) has its two cut triangles CAB, CDE congruent, but under none of the four labellings with A, D on one side edge does
  DF = AB, DE = BC, EF = AC hold (side edges sqrt6/4 vs sqrt2/2 differ). The two triangles match the other way round, and the column
  is stacked by HALF-TURNS about axes across it, not by Goldberg's 120 deg screw. CORRECTION (5 Dec, same day): an earlier line here
  said the column alternates the pyramid with its mirror image; the pyramid is mirror-symmetric (plane through the apex and the
  midpoints of the parallel sides), so that statement was empty; the 'direct/mirror' labels of the congruence test mean nothing for
  an achiral piece. Status: hand check on exact lengths; to be made a scripted exact check before any paper.
- New solids: none beyond prisms and a truncated prism in this tiling (plan A). Plan B (convex joins of copies outside this tiling,
  mirror images allowed) next.

## Plan B (DICTO 5 Dec "1 ok"): every convex solid from 2 or 3 copies joined along whole faces
Script scripts/z_glue.py (job zglue, FINAL ok; data/z_glue.json). Double-precision SCREEN (tolerance 1e-9); exact check of each
shape to follow before any claim. Every face pair of equal shape, every matching of corners, the pyramid and its mirror image
(the same piece: the pyramid is mirror-symmetric), interiors disjoint (separating-axis test); 14 two-copy and 304 three-copy joins.
Convex results, up to congruence: 5 shapes (all achiral).
- (a) 2 copies, base to base: 8 triangles, 6 corners (a trapezoid bipyramid, an octahedron). NEW here.
- (b) 2 copies: 5 faces, the oblique triangular prism of plan A.
- (c) 2 copies, side face to side face: 6 faces (2 triangles, 4 quadrilaterals), 7 corners. NEW here.
- (d) 3 copies: 8 faces (5 triangles, 2 quadrilaterals, 1 pentagon), 8 corners. NEW here.
- (e) 3 copies: 5 faces, the truncated prism of plan A.
Controls: plan A's prism found; a deliberately overlapping pair rejected. Render: figures/RENDER-trd-Z-glue.png (and plan A:
RENDER-trd-Z-clusters.png, neighbours in two tones). Open: do (a), (c), (d) fill space (torus SAT); exact coordinates; prior art
(Goldberg's octahedra 1981, hexahedra 1977) for (a), (c), (d).

## Do plan B's new shapes fill space? (DICTO 5 Dec "1 ok 2 ok 3 ok")
- EXACT coordinates (decision 3): all five shapes lie on the hcp grid, every corner an integer point of the TRDP coordinates
  (scripts/z_shapes_grid.py: distance from the grid below 1e-15 for every corner); so they are exact, and the torus search applies.
- Search (scripts/run_shapes.py, pilot job zshp-pilot2, FINAL ok): each shape one piece kind, 24 orientations of the hcp frame group,
  translations on the vertex module, every sublattice with N copies per period, N <= 4, up to the frame group; control: plan A's prism.
  - (c) the hexahedron (2 pyramids side to side; 2 triangles + 4 quadrilaterals, 7 corners): **fills space**, 2 copies per period,
    lattice (3,0,0), (1,1,0), (0,0,4). Model data/shapes/c_hexahedron_3.0.0_1.1.0_0.0.4.json.
  - (d) the 8-faced solid (3 pyramids; 5 triangles, 2 quadrilaterals, 1 pentagon, 8 corners): **fills space**, 4 copies per period,
    lattice (3,0,0), (3,3,0), (0,0,4). Model data/shapes/d_octahedron_pentagon_3.0.0_3.3.0_0.0.4.json.
  - (a) the octahedron (2 pyramids base to base, 8 triangles, a trapezoid bipyramid): **fills space**, 6 copies per period, lattice
    (3,0,0), (3,3,0), (0,0,4) (job zshp-oct, FINAL ok; none with N <= 5, 100 lattices). Model data/shapes/a_octahedron_3.0.0_3.3.0_0.0.4.json;
    independent check VERIFIED (944 pairs, 216 = 216, shifted copy fails with 18 overlaps).
  - Control: the prism found (SAT at N = 2).
- Independent exact check (verify.py, integer arithmetic only; job zshp-full, first part): both models VERIFIED (disjoint interiors
  over 176 and 428 pairs, volumes sum to the period exactly: 72 = 72 and 216 = 216 in units of 6 x volume); negative control
  (copy 0 shifted by one unit) FAILS as required (4 and 12 overlaps).
- Scope: orientations of the hcp frame only, translations on the grid. Prior art: to check against Goldberg, hexahedra (1977) and
  octahedra (1981), within Project Residual Goldberg.
- 2026-12-05 renders of the three verified tilings (DICTO "render the three tilings please"; job zrtil, FINAL ok): figures/RENDER-trd-Z-octahedron-tiling.png, -hexahedron-tiling.png, -eightfaced-tiling.png (render_tiling.py now reads the solids from data/shapes/templates.json); copies in papers-to-read.

## CREDIT CORRECTION (5 Dec, from Residual Goldberg step 2a, study 2026-12-05-residual-goldberg, exact check scripts/step2a_check.py)
- The hexahedron (c) is Goldberg's 6-II-0 (On the space-filling hexahedra, 1977, pp. 100 and 103): a truncated prism of rhombic
  section (60 deg rhombus of side 1/sqrt3) with a plane of symmetry and rhombic bases (side sqrt6/4), parallel edges 0, 1/sqrt6,
  1/sqrt6, 2/sqrt6. It is a known space-filler; our tiling confirms it, it is not new.
- The TRD trapezoid pyramid is exactly HALF of (c), cut by its mirror plane through the zero-length edge. So the pyramid's filling
  of space follows directly from Goldberg 1977. The pyramid itself is still not among his listed pentahedra (1972, 1974); every
  write-up must credit Goldberg 1977 for the filling. The earlier line "Prior art ... not found in the sources checked" stands only
  for the pyramid as a listed shape, not for its space-filling.
- The 8-faced solid (d) is a member of Goldberg's 8-XXIII construction (On the space-filling octahedra, 1981, p. 332: two 7-XXIX
  pieces joined at their bases), at cut points one third along the prism edges and equal heights; Goldberg gives no cut fraction, so
  (d) is a parameter value of his construction.
- The octahedron (a) of 8 triangles is in none of his held tables: his only all-triangle octahedron 8-V (1981, p. 329) is centrally
  symmetric in every member, and (a) is not. (a) remains the candidate new space-filler of this study, subject to the remaining
  sources (Schmitt 2016 dissertation, Danzer-Grunbaum-Shephard 1983) not yet read.

## Focused search: is the octahedron (a) known? (5 Dec, DICTO "do the focused octahedra search")
(a) = two TRD trapezoid pyramids base to base; 8 triangles, 6 corners all of degree 4 (the octahedron's combinatorial type); mirror-
symmetric, NOT centrally symmetric; tiles space, 6 copies per period (verified). Not found in any source checked:
- Goldberg, On the space-filling octahedra (1981), types 8-I to 8-XXXVI (library, read by the step 2a agent and re-searched here): his only
  all-triangle octahedron is 8-V, centrally symmetric in every member. 8-XXXVII and 8-XXXVIII are cited in his later papers but appear in no
  held paper (gap noted in study 2026-12-05-residual-goldberg); 8-XXXIX (F235, a different combinatorial type) is announced in the 1982
  decahedra paper.
- Goldberg 1980 (Some overlooked convex polyhedral space-fillers), 1982 enneahedra and decahedra: no all-triangle octahedron found in a
  text search; Grunbaum-Shephard 1980; Schmitt 2016 dissertation (no octahedra or pyramids at all).
- Web (5 Dec, standard search; snippets/pages seen): Wikipedia Octahedron, Space-filling polyhedron, Stereohedron; MathWorld Space-Filling
  Polyhedron (no octahedron of this kind), HandWiki Octahedron; queries: "space-filling octahedron eight triangular faces not centrally
  symmetric bipyramid tiles space"; "MathWorld Space-Filling Octahedron"; "quadrilateral bipyramid trapezoid base space-filler monohedral
  tiling octahedron Goldberg 8-V".
Context, to state at write-up: joining each Voronoi face to the two sites it separates (atom-face-atom bipyramids) partitions space for
any lattice; for hcp this gives two kinds of bipyramid, over the TRD's rhombi and over its trapezoids, so the trapezoid bipyramid alone
filling space is the new point, not the bipyramid itself. This standard construction must be credited (source to be found before any paper).
Status: candidate new space-filler, "not found in the sources checked"; open leads: Goldberg's 8-XXXVII/8-XXXVIII; a source for the
Voronoi-Delaunay bipyramid construction.
- Lead closed (5 Dec): Goldberg's 8-XXXVII and 8-XXXVIII. The published octahedra paper (Geom. Dedicata 10 (1981) 323-335, "the number of
  types is found to be at least 49"; "of the 257 possible types of octahedra, only 26 types have been found") ends at 8-XXXVI. The decahedra
  paper (Structural Topology 7 (1982) 39-44, read from the page images, p. 41) was written while the octahedra paper was "to appear" and adds
  8-XXXIX, F235, formula 143-36, "to supplement" it; the same formula as 8-VII-1 (15 edges), so not (a), which has 12 edges and all six
  corners of degree four. No held Goldberg paper (1972-1982, eleven papers) and no web source (5 Dec searches: "8-XXXVII" OR "8-XXXVIII";
  Goldberg's paper list) prints 8-XXXVII or 8-XXXVIII: they appear to be numbers reserved in his manuscript list and never published.
  So (a) remains not found in the sources checked.
- Source for the construction (5 Dec, first pass): joining each face of a cell decomposition to the two cell centres it separates gives the
  "diamond" cells of the discrete duality finite volume (DDFV) method, which partition the domain: F. Hermeline, A finite volume method for
  the approximation of diffusion operators on distorted meshes, J. Comput. Phys. 160 (2000) 481-499, doi:10.1006/jcph.2000.6466 (2D);
  F. Hermeline, ... 3D diffusion operators on general meshes, J. Comput. Phys. 228 (2009) 5763-5786, doi:10.1016/j.jcp.2009.05.002 (3D);
  restated in A. Bunge, M. Botsch, M. Alexa, The Diamond Laplace for Polygonal and Polyhedral Meshes, Comput. Graph. Forum 40 (2021) 217-230,
  doi:10.1111/cgf.14369 ("a diamond ... a dual edge together with its corresponding primal element", a face for volume meshes). Seen as search
  summaries only, NOT yet read; the exact definition (convex hull of face and the two centres) and the partition statement must be read in
  Hermeline 2009 or Bunge et al. 2021 before citing. A crystallographic or older geometric source (Voronoi/Delone era) may exist and would
  be the better credit; not found yet.
- Bunge, Botsch, Alexa 2021 now READ (sections 1, 3, 6.2; library cited/bunge-botsch-alexa-2021-diamond-laplace.pdf). Section 6.2, p. 8:
  "The canonical choice for a diamond in a volumetric mesh would be associated with a dual edge (l, r) with endpoints x_l, x_r. These two dual
  vertices, together with the primal vertices x_1, ..., x_n of the face f = *(l, r) that is dual to (l, r), define a region that is bounded by
  two triangle fans spanned by x_l or x_r and two neighboring vertices x_i, x_{i+1} of the face f ... (as done in [Her09])." With the Voronoi
  cells as the primal mesh and the sites as dual vertices, this region is exactly our bipyramid over a Voronoi face. Credit at write-up:
  Hermeline 2009 (J. Comput. Phys. 228, 5763-5786) for the construction, Bunge-Botsch-Alexa 2021 for the statement; the paper does not state
  in words that these diamonds partition space (it is the basis of the DDFV method; for a Voronoi tiling it holds when each site-to-site
  segment meets its face, true for the hcp TRD faces). Bunge et al. themselves subdivide each such face diamond into simplicial diamonds.

## Face-bipyramid screen, first case (DICTO 5 Dec "1 ok"; scripts/z_bipyramids.py + run_shapes.py, job zbipy, FINAL ok)
- TRD rhombus bipyramid (rhombus face joined to the two hcp sites it separates; Hermeline's diamond): fills space, 3 copies per period,
  lattice (3,0,0), (3,3,0), (1,1,2); independent check VERIFIED (414 pairs, 108 = 108, shifted copy fails with 14 overlaps).
  It is CENTRALLY SYMMETRIC, so it is very likely a member of Goldberg's 8-V family (1981) and the same local shape as the fcc rhombic
  diamond; treat as KNOWN until checked, not as new. Control: the trapezoid bipyramid found again (N = 6).
- So of the two TRD face bipyramids, the trapezoid one (not centrally symmetric) remains the candidate new space-filler.

## CORRECTION (5 Dec, evening; study 2026-12-05-goldberg-revisited, f710632d1): the trapezoid pyramid IS Goldberg's 5-II-0
The TRD trapezoid pyramid is exactly Goldberg's tabulated pentahedron 5-II-0 (The space-filling pentahedra, J. Combin. Theory A 13 (1972),
Table II, p. 439) with rhombus angle 120 deg: all ten squared corner distances match under an explicit corner map (checked in
scripts/pentahedra.py there). The earlier lines here saying it is "not in Goldberg's pentahedra tables" are WRONG: they compared with his
printed 5-II-0 row, which is misprinted (DE, EF, FD lengths and angles permuted; the printed row is not realisable). Credit at every use:
Goldberg 1972, 5-II-0 (and its doubling 6-II-0, 1977). Nothing about the pyramid's filling of space is ours; our tilings confirm his.

## Heptahedra from the trapezoid pyramid by cutting two corners: STOPPED (5 Dec, DICTO "1 ok": the base piece is Goldberg's 5-II-0, the normal channel exhausted)
scripts/cut_pyramid.py, jobs cutpyr-pilot and cutpyr-full. Control: the uncut pyramid found (4 copies per period). Results, periods on the original
grid, hcp frame orientations: cuts at 1/3: corners (1,2), (1,3), (3,4): no tiling at their first possible level (27 copies per period, 139 lattices
each); corners (0,1), (0,3), (1,4): first possible level 81, not reached. Cuts at 1/2: corners (0,1): no tiling up to 24 copies (45 lattices);
the other half-cuts not finished when stopped. Verdict: none of the tested two-corner-cut heptahedra tiles within this scope; one line for the
'unknowns' of Goldberg's Space-Fillers Revisited. No further tiling searches on Goldberg's pieces or their variants (DICTO 5 Dec).

## Against Goldberg's corrected octahedra (5 Dec; study 2026-12-05-goldberg-revisited, section "Octahedra (1981, 1982)")
- Trapezoid bipyramid (6 per period): not congruent or similar to any member of Goldberg's octahedra families (8-V members are all centrally
  symmetric; ours is not), and no octahedron in his tables has its combinatorial type (F300). Not found in the sources checked so far
  (Goldberg's octahedra, Federico's Table I, Hermeline / Bunge et al. for the bipyramid construction).
- Solid (d) = 8-XXIII with cut 1/3 and equal heights (whether his drawing uses 1/3 points is not decided by his text).
- TRD rhombus bipyramid = 8-V at t = 0 (two cube-centre pyramids; squared ratio 1/8).
