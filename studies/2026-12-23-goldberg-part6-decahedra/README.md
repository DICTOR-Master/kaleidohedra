# Goldberg Revisited, Part VI: the decahedra (study, 23 Dec 2026)

Paper: papers/2026-12-23-goldberg-revisited-part6. Source: M. Goldberg, On the space-filling decahedra, Structural Topology 7 (1982) 39-44.
Exact rational arithmetic throughout. With Claude (Anthropic).

| script | what it checks |
|---|---|
| scripts/p6_final.py | consolidated check: the 15 rebuilt symbols, every printed edge count and formula, volume shares, hexagon borders; Figure 1 (results/p6_final.out) |
| scripts/exact_cuts.py | truncated-octahedron and pencil-cube cuts (10-XIII, 10-XVIII, 10-XIX ranges, 10-XXII, 10-XXVI) |
| scripts/exact_halves.py | halves of 12-II, 12-V, 12-VI-0, the ten-of-diamonds |
| scripts/bee_halves.py | halves of the double bee-cell 12-VI (10-XV, 10-XVI, 10-XVII; results/bee_halves.out) |
| scripts/fusion.py, fusion_grid.py, fusion_grid2.py | whole-face joins of two heptahedra (7-XIII, 7-XIII-0, 7-XIV, 7-XIV-0, 7-XVII, 7-XXVII, 7-XXVII-1, 7-XXIX, 7-XXIX-1) |
| scripts/clusters.py | clusters of four 7-XXVII / 7-XXIX / 7-XXIX-1 and their halves (10-XXIII, 10-XII, 10-XIV) |
| scripts/gen_bee0.py | generates the Lean module P6Bee0 (12-VI-0 tiling, 10-XII, 10-XIV) from Part IV's gen_bee.py |
| lean/ | P6Halves.lean, the entry composer make_entry6.py, statement check compare6.py, printed rows rows6.py, check script p6check.sh |
Reruns 23 Dec (conditional FINAL lines): bee_halves, fusion, fusion_grid, fusion_grid2 all FINAL ok (results/*.out).
Round 2 (23 Dec):
| script | purpose and outcome |
|---|---|
| scripts/tod_vs_7XIII.py | 10-II as two 7-XIII: the count (eight triangles, at least six whole in the pieces, 7-XIII has two) rules it out for every member; the mirror halves of the ten-of-diamonds are 16-123, 7-XIII-0 is 16-42, no metric match |
| scripts/fusion_t18.py | 7-XVIII (Part III construction): 108 members, 540 convex unions of two copies, all nine-faced; no 10-III |
| scripts/cluster_lattice.py | 74-74 inside the Lean pinwheel tiling of 7-XXVII: no convex union of four tiles is 74-74 (the cluster uses both hands, the tiling one), so the existing certificate does not give 10-XXIII |
| scripts/fig_parents6.py | Figure 2, the eight parents with exact formulas |
| lean/gen_facedata6.py | P6FaceData.lean: face data of 10-II (8 corners, 10 faces, 16 edges, 28-404) for goldberg10II_faces |
Round 3 (23 Dec):
| script | purpose and outcome |
|---|---|
| scripts/cluster_search2.py | tilings of 74-74: none by translates (four triangular faces); no 74-74 among edge-connected 4-tile sets of the pinwheel tiling T1; T2 (point reflection) is not a tiling |
| lean/P6Cut.lean, lean/gen_cuts6.py, lean/FilledByDef.lean | hull_cut lemma; PCerts (#134 v3 HexaFill) of 7 parents and 16 cut pieces; face data of 13 cut pieces and 12-VI-0 (all equal to Goldberg's printed rows) |

## 28 Dec 2026: 10-X and 10-XI from the rebuilt 13-I

Parent: 13-I and 13-I-0 as rebuilt exactly in Part V on 25 Dec (Part V study, thirteen-I/README.md; attempt13b.py, check13b.py).
Goldberg 1982, p. 40: "If a space-filler has an axis of symmetry, then a plane cut containing this axis will divide the polyhedron
into two congruent parts. Sometimes this can be done in several ways ... Examples ... 10-X, 10-XI"; table p. 43: both "1/2 of 13-I".
His two drawings show the whole 13-I seen along an axis, the kept half solid, the other half dashed, the cut as a line through the centre.

| script | purpose and outcome |
|---|---|
| scripts/halves13_ten.py | (results/halves13_ten.out, FINAL ok) at 13-I a = 1/6, h^2 = 1/20; a = 1/8, h^2 = 1/40; a = 1/5, h^2 = 1/40 and 13-I-0 a = 1/8, h^2 = 1/4; a = 1/5, h^2 = 1/10: the cell's symmetries among the 16 signed permutations of (x+y, x-y, z) about the centroid are exactly the two mirrors and the half-turn about their common axis (x + y = 1/2, z = 0); no inversion, so only planes through that axis (and the two mirrors) halve the cell by a symmetry. Every plane x + y + s z = 1/2 (z in units of h): halves computed at every critical slope (a corner on the plane) and between each two, so the list of types is complete; at every test slope the half-turn carries one half exactly onto the other, volume 1/4 each. Controls: the mirrors give Part V's recorded 9-XVI 630-(14), 9-XV 10512-(14) (13-I) and 9-XIV 513-2(10), 9-XIII 10413-1(12) (13-I-0); the central plane perpendicular to the axis is not a halving (must fail; fails). |
| scripts/halves13_ten.py grid a | (results/halves13_grid.out) 13 members with the 13-I row (a = 1/10, 1/7, 1/6, 1/5, 2/9; h^2 = 1/100, 1/20, 1/10): the same sequence of types at every member |
| scripts/draw13_ten.py | renders along the axis (results/draw13_ten-15-*.png): 13-I halves at s = -1, -73/100, -3/2 (a = 1/6, h^2 = 1/20 and 1/10) and 13-I-0 (a = 1/8, h^2 = 1/4) |
| scripts/drawratio13_ten.py | (results/drawratio13_ten.out, FINAL ok) the drawn cut located on the solid by an invariant of parallel projection |
| lean/P6C13Cut.lean, P6C13a.lean, P6C13b.lean, P5TetRow.lean | Lean (copies of the modules in the host folder ~/lean/gp6-tenX, see below) |

**The halves of 13-I through its 2-fold axis** (s >= 0; s < 0 gives the mirror images; c = the critical slope of the plane
through the corners at height h next to the rhomb, 41/100 at a = 1/6, h^2 = 1/20):
s = 0 vertical mirror 9-XVI 630-(14) E21; 0 < s < 7/40: 721-1(14) E23; 7/40 and c: 622-2(12) E22; between: 12413-1(16) E26 (11 faces);
**c < s < 1: 640-1(14) E23**; **s = 1 (plane through two opposite rhomb corners): 541-2(12) E22**; s > 1: 10712-1(16) E26 (11 faces);
s = infinity, horizontal mirror: 9-XV 10512-(14). 13-I-0: 361-3(10) E21 (s = 1), 442-3(10) E21, 460-2(12) E22 (ten faces),
11423-2(14), 10532-2(14) (eleven).

**10-XI: found.** Goldberg's row 640-1(14), 23 edges, is the half of 13-I by every plane through the 2-fold axis strictly between
the plane through two opposite rhomb corners (s = 1) and the next critical plane (s = c); at every member tested. Drawing: in his
10-XI drawing the cut meets the outline edge from the rhomb corner C to the next outline corner N at P with CP/CN = 0.40
(300 dpi page: C (2192, 27), P (2227, 63), N (2279, 117); P on the line CN to 0.1 px). Parallel projection keeps that ratio
whatever the view and the height h; on the solid, C-N is an edge and t = 0.40 gives s = -116/175 at a = 1/6, h^2 = 1/20
(-0.61 to -0.71 over nine members), inside the 640-1(14) interval. The renders agree line for line in structure (the vertical
line from the rhomb corner to the centre, the horizontal line from the side to the centre, the whole top rhomb kept). A chamfer
fit with a free affine map did not tell the slopes apart (1.2 to 1.6 % for every slope) and was dropped; the ratio test replaces it.

**10-X: a stated reading, not a claim.** The printed row 541-3(10), 21 edges, is not a polyhedron (Section 5.1). His 10-X
drawing shows the same 13-I with the cut ending exactly at the rhomb corner C (t = 0): the plane through two opposite rhomb
corners, s = -1 (equivalently +1), at every member. That half is **541-2(12), 22 edges**: his face formula 541 exactly, with
22 edges, the number his face formula counts, and 14 corners (two of degree four); the printed edge count 21 and vertex formula
3(10) agree with each other (13 corners) but not with his face formula. Our reading: 10-X is this half, and the edge count and vertex formula are
misprinted. The repairs listed in Section 5.1 (face formulas 361, 442, 523 with 3(10), 21 edges) do not occur among the halves of
13-I; 361-3(10) and 442-3(10) are halves of 13-I-0 through its axis, but 13-I-0 seen along the axis has a different outline from
his drawing (render draw13_ten-15-1-8-1-4.png: a large quadrilateral on top instead of the small rhomb), and his table says 13-I.

**Lean (host folder ~/lean/gp6-tenX, a copy of the Part VI repo at 4bf4217 = GitHub; not committed, not pushed).**
Each file compiled with `lake env lean -o ... -i ...` in that folder, in order, exit 0: P5TetRow (8 s), P6C13Cut (50 s; one
unused-tactic warning), P6C13a (2 min 13 s), P6C13b (1 min 57 s). `#print axioms`: propext, Classical.choice, Quot.sound only.
* `P5TetRow`: unchanged copy of Part V's module (the split checks of a certificate); only a lane import dropped.
* `P6C13Cut`: `goldberg13I` (Part V's corners, a = 1/6, h^2 = 1/20), the half-turn `p6c13Ht`, `p6c13Half s`,
  `p6c13_halfAxis_of : FillsSpace goldberg13I → ∀ s, FillsSpace (p6c13Half s)` (fillsSpace_half), `goldberg10XI := p6c13Half (-73/100)`,
  `goldberg10XRead := p6c13Half (-1)`.
* `P6C13a`, `P6C13b`: Part V's certificate `p5c13Cert` and its split check, unchanged, giving `goldberg13I_fillsSpace`; then
  `p6c13_halfAxis : ∀ s : ℝ, FillsSpace (p6c13Half s)`, `goldberg10XI_fillsSpace`, `goldberg10XRead_fillsSpace`.
Members covered: the one member a = 1/6, h^2 = 1/20 (where the Part V certificate fixes the cell), every plane through the axis,
so every 10-XI slope at that member and the 10-X reading. Not covered in Lean: other members (they need their own certificates),
the face data of the halves (formulas from the exact scripts only), the scaling to the real metric (stated in the docstring: all
motions act on z by z -> ±z + c, so they stay isometries after z -> h z). Not yet in the root import GoldbergRevisited.lean, the
statement files or the entry.

## Single-view recovery test (28 Dec; scripts/p6_recover1.py): was p6_drawfit's search reliable?

Four drawings were left "not matched" by p6_drawfit.py (10-XIV, 10-XV, 10-XVII with parents dashed; 10-XX opaque). p6_recover1.py
draws a p6_final piece ourselves the way p6_drawfit draws it (parallel view, turn, PARENT / VISIBLE edges, 2 px lines, cropped to
the ink, 200-320 px) at a random direction and turn, then recovers it on the same drawing with (a) p6_drawfit's own search, code
unchanged, and (b) the corner pose solver of Part VII (scripts/p7_cornerpose.py, single_view_fit: pose from three corner pairs in
closed form, then Powell on the chamfer). Both answers scored alike (px); recovered = below 1.5 px. Pilots on the host, 28 Dec:

| drawing | control (search / corners) | random views: search | random views: corners |
|---|---|---|---|
| 10-XIV + parent | 0.25 / 0.00 px | 1.59, 2.55 px (0 of 2) | 0.02, 0.06 px (2 of 2) |
| 10-XV + parent | 0.18 / 0.03 px | 0.92 px (1 of 1) | 0.15 px (1 of 1) |
| 10-XVII + parent | 0.34 / 0.04 px | 1.51 px (0 of 1) | 0.11 px (1 of 1) |
| 10-XX opaque | 0.17 / 0.09 px | 2.28, 2.19 px (0 of 2) | 0.10, 0.12 px (2 of 2) |
| wrong model 10-XVII drawn, 10-XIV fitted | | 3.02 px REJECTED | 2.59 px REJECTED |
| wrong model 10-XIV drawn, 10-XVII fitted | | 6.78 px REJECTED | 6.79 px REJECTED |

Reading: the corner solver recovered every random view (6 of 6, at most 0.15 px) and both wrong models stay above 1.5 px. The
search lands 0.9-2.6 px from an exact answer (its own score 0.8-1.6 %): its direction grid is too coarse to tell a right solid at a
slightly wrong view from a wrong solid. So its "not matched" for the four drawings is not reliable evidence; they are UNDECIDED
until refitted with the corners (the full recovery run first, then the refits).

### Single-view recovery, opaque drawing (job p6rec1o, 28 Dec, seed 62, VISIBLE=1): FINAL ok
| drawing | control | random views: old search | random views: corners | wrong model 10-XXVI |
|---|---|---|---|---|
| 10-XX | search 0.10 px, corners 0.17 px | 0 of 6 (1.7-5.4 px) | 6 of 6 (0.00-0.18 px) | rejected 6 of 6 by both (6.8-15.8 px) |

### Single-view recovery, dashed parents (job p6rec1v, 28 Dec, seed 61, PARENT=1): FINAL ok
| drawing | random views: old search | random views: corners | wrong model |
|---|---|---|---|
| 10-XIV + parent | 1 of 6 | 6 of 6 | 10-XVII drawing fitted with 10-XIV: rejected 6 of 6 by both |
| 10-XV + parent | 3 of 6 | 6 of 6 | |
| 10-XVII + parent | 1 of 6 | 6 of 6 | 10-XIV drawing fitted with 10-XVII: rejected 6 of 6 by both |
Controls exact for both methods. With p6rec1o (10-XX, corners 6 of 6, search 0 of 6): the corner solver is cleared for the four real
drawings; the old search's "not matched" stays no evidence either way until the refit.

### Real drawings refitted with the corner solver (job p6refit1 + control pilot, 28 Dec): FINAL ok
Page g10m-5-5, overlays in results/refit/ (red = our exact piece at the fitted view, grey = Goldberg's drawing), each read by eye.
| drawing | corner fit | overlay |
|---|---|---|
| 10-XIX (CONTROL, already agrees) | 3.28 px = 1.76 % | red follows every grey edge, dashed parent included |
| 10-XIV (PARENT) | 5.57 px = 2.26 % | red covers only the lower block; the upper grey edges and diagonals have no red partner |
| 10-XV (PARENT) | 7.04 px = 2.35 % | outline and inner edges disagree |
| 10-XVII (PARENT) | 8.04 px = 2.65 % | outline and inner edges disagree |
| 10-XX (VISIBLE) | 4.17 px = 2.98 % | the grey inner edges have no red partner |
Verdict: the four stay NOT MATCHED, now by a method that recovers known answers (single-view tests 24 of 24) and matches the
real control on the same page. No new freedom added (no-margin-stacking rule).

## 29 Dec 2026: 10-XXIII fills space

**Goldberg's words** (1982, p. 44, caption, read from the page image g10m-6-6): "10-XXIII. 10144-48, 20 edges, 1/2 of 11-faced
cluster of four 7-XXVII (two opposite-hand). (20 arêtes, 1/2 d'un assemblage à onze faces fait de quatre 7-XXVII, deux
enantiamorphes)." Text p. 41: "Four 7-XXVII (two-opposite-hand) can be combined by joining lateral faces and bases to produce an
eleven-faced space-filler, 74-74. This polyhedron has an axis of symmetry. One class of plane cuts through this axis divides it into
two congruent nine-faced space-fillers. Another family of cutting planes produces eight-faced space-fillers, 143-36, not previously
reported, now designated as 8-XXXIX, F 235 ... Still another family divides it into two-congruent space-fillers shown as 10-XXIII
(10 144-48)." Figure: a hexagonal outline; the lower part drawn solid (the kept half), the upper part dashed (the other half), the
cut a straight line across the middle; inside the solid part a V of two edges from the lowest corner.

**Rebuilt** (scripts/x23_halves.py, results/x23_halves.out, FINAL ok; exact). Part III's pinwheel eighth P = pin f of the cube
[-1,1]^3 (corners (1-2f, 1, -1), (1, 2f-1, -1), (0, 0, 0), (1, 1, 0), (1, 1-2f, 1), (1, 1, -1), (0, 0, -1)), its mirror images in
the cube faces x = 1 and z = -1 and in both: the union has volume 4 vol P (convex), 11 faces, 20 edges, 74-74, at f = 1/8, 1/6,
1/4, 1/3, 3/8 (at f = 1/2 the eighth has six faces: control). At f = 1/4 its corners are exactly Part V's p5union0
(P5Join.lean p5u0Corners). Its symmetries: the mirrors x = 1, z = -1 and the half-turn (2 - x, y, -2 - z) about the axis
{x = 1, z = -1}. Seen from the axis, the corners lie only in the four directions of the planes with normals (1, 0, -1), (1, 0, 0),
(1, 0, 1), (0, 0, 1), so these are the only critical planes, and one plane per open sector gives the complete list of halves:
normal (1, 0, 0): 125-44 (two 7-XXVII); (0, 0, 1): 135-54 = 9-XXI; (1, 0, +-1): 143-36 = Goldberg's 8-XXXIX; (a, 0, b) with
0 < |b| < |a|: 153-46 = 9-XXII; **0 < |a| < |b|: 10144-48 = 10-XXIII**, 10 faces (one heptagon, one pentagon, four quadrilaterals,
four triangles), 20 edges, 12 corners (four of degree four), volume half of the cluster, at every member tested. Example: x - 2z <= 3
at f = 1/4, corners (0, 0, -3/2), (0, 0, 0), (1/3, 2/3, -4/3), (1/2, 1, -1), (3/5, 1, -6/5), (1, -1/2, -1), (1, 1/2, 1), (1, 1, 0),
(7/5, 1, -4/5), (5/3, 2/3, -2/3), (2, 0, -1/2), (2, 0, 0). Goldberg's row agrees cell by cell; the half-turn exchanges the halves.

**Fills space: proved.** (1) Lean, at f = 1/4: p5union0_fillsSpace (Part V, P5Join.lean, certificate p5u0Cert checked by
decide +kernel: the eight symmetries of the central prism, lattice (2, -2, 0), (2, 2, 0), (0, 0, 4)); the half-turn p5u0S carries
p5union0 onto itself and turns the normal (1, 0, -2) over, so fillsSpace_half gives the half x - 2z <= 3, exactly as
goldberg9XXII_fillsSpace does for 2x - z <= 3. The five-line theorem goldberg10XXIII_fillsSpace is not written or built here
(no Lean builds in this step). (2) Every 0 < f < 1/2, by hand: the eight pieces of Part III's tiling T1 (quarter turns about z,
half-turns about x) tile the cube (x23_halves.py, exact; Lean Hepta7XXVII for every f); reflected in the cube faces, the cubes and
their pieces tile space; the tiles are g w P with w in the reflection group W and g in T1's eight motions, each tile once, and
g normalizes W, so grouping each tile with its images in the two cube faces that g carries x = 1, z = -1 to partitions the
tiling into copies of g(74-74). Hence 74-74 fills space and each half through its axis does.
**What went wrong before:** Section 4.4 and Section 6 of the paper (#141) and the rows cluster_lattice.py, cluster_search2.py above
record the tiling of 74-74 as open; Part V had proved it on 23 Dec (RECHECK-LEDGER, 29 Dec). The paper needs a new version.
**World:** kaleidohedra goldberg-world, scripts/goldberg_rest.py entry 10-XXIII (corners from Lean p5u0Corners and the plane
x - 2z = 3; certificate from gen_p5_join.py's copies, exact, passes; controls 9-XXII's plane, the diagonal plane and a translated
second half all fail), src/app/goldberg-data-parts.js regenerated (commit 946c83d5d, not pushed).
**Drawing:** still UNDECIDED (no overlay made in this step). The hexagonal outline is what 74-74 shows seen near its axis
direction y (its projection on the xz-plane is the hexagon (-1, +-1), (0, +-2), (1, +-1) about the axis); not a verdict.

## 30 Dec 2026: 10-XXIII drawing (74-74 compared) and 8-XXXIX
**10-XXIII drawing: NOT MATCHED.** atlas scripts/dsweep_famfit.py (dsweep_readpose.py's machinery; box and 15 hand corners as
dsweep_readpose_rows.json row 10-XXIII; pose read on the parent's corners per f, then Powell, plus dsweep_fit's automatic starts for
every model alike). Members: f = 1/8, 1/6, 1/4, 1/3, 3/8, 9/20 and planes (a, 0, b) with |a/b| = 1/8 ... 7/8, both signs (row 10144-48
checked for each); controls on the same f grid: 9-XXII's half (|b/a| = 1/8 ... 7/8, 153-46) and 8-XXXIX's half (diagonal planes,
143-36); parent drawn in all. Best: own 3.68 px (f = 1/4, plane (-1/4, 0, 1)); 9-XXII 3.73 px (f = 9/20); 8-XXXIX 3.88 px
(f = 9/20). No margin. Overlays looked at (atlas results/famfit/x23-*.png): the hexagonal outline lies near his, his straight cut
and upper corners do not lie on ours (hand corners up to 32 px off). Invariant (scripts/x23_drawinv.py, results/x23_drawinv.out,
exact, FINAL ok): for every f the apexes of 74-74 are (1, 1 - 2f, 1), (1, 1 - 2f, -3) on one line parallel to z, and its two edges
parallel to z and the segment between the corners (1, 1, 0), (1, 1, -2) (his two Y junctions) are 1/2 of the apex span; any plane
through the axis keeps the parent, and ratios of parallel segments are kept by every parallel view and every affine map. Drawn:
0.593, 0.537, 0.571 (8.5, 16.5, 21.6 px longer than ours): his cluster has lower caps (cap : lateral edge 0.42 drawn, 1/2 ours), as
in the bee-cell drawings 10-XII to 10-XVII. His figure is a near-axis view of 74-74 (apexes on one vertical, Y junctions at those two
corners), drawn with other proportions.

**8-XXXIX** (143-36; p. 41: "Another family of cutting planes produces eight-faced space-fillers, 143-36, not previously
reported, now designated as 8-XXXIX, F 235, to supplement (Goldberg; to appear (b))"). The half of 74-74 by a diagonal plane through
its axis, normal (1, 0, +-1): x23_halves.py lists it (critical planes) and checks that the half-turn (2 - x, y, -2 - z) exchanges
the halves; dsweep_famfit.py rebuilt it at f = 1/8 ... 9/20, F8 E15 143-36 each time. Fills space by the half-turn argument of
9-XXII and 10-XXIII (74-74 fills space: p5union0_fillsSpace at f = 1/4, the reflection argument above for every f;
fillsSpace_half). Lean: none (as goldberg9XXII_fillsSpace; not written). Drawing: no figure found (pp. 39-44 read: the figures are
the decahedra; the paper "to appear (b)" is not in the library). Concordance row added (atlas goldberg-concordance.json, after
8-XXX; siblings of 9-XXII and 10-XXIII now list it).
**DICTO Concordance** (papers/dicto-concordance/concordance.json, gaps.waiting, 30 Dec): row 246 = 8-XXXIX, row 247 = 10-XXIII,
each pointing back to this README and to its atlas row.
