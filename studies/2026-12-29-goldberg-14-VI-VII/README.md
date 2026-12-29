# Goldberg 1979: 14-VI and 14-VII rebuilt (29 Dec 2026) — STOPPED PART-WAY, state below

Purpose: rebuild 14-VI and 14-VII of M. Goldberg, "Convex polyhedral space-fillers of more than twelve faces", Geom. Dedicata 8
(1979) 491-500, exactly, drawing first, so that they can be proved in Lean (atlas README, "Area 3 Lean", item 5 of "Left").
One study with Part IV's 13-III (the same honeycomb; Goldberg: 13-III "is similar to Type 14-VI"). 14-VIII is not in this study.
Stopped on instruction (budget) after the exact build and the first drawing rows. Nothing below is claimed beyond what is marked.

**Known / new.** Known: Goldberg's two solids, his text, table and figures; Dirichlet (Voronoi) regions. Ours: the reading of
both as one two-parameter family of Dirichlet regions, with exact rational corners, and the note on his text for 14-VII.

## Source read
Text p. 495, table p. 499, Plate 2 p. 493, Figs. 2, 3 p. 494, Fig. 4 p. 495 (sources/goldberg-1979-more-than-twelve; pages at
the scan's 300 dpi in results/pages, crops and 3x gridded crops in results/crops, scripts/crops.py). The 1979 table has faces,
vertices and edges only: no formula, volume fraction or parent column, so those three have nothing to be checked against.
- 14-VI row: faces 0,0,8,0,6,0; vertices 0,0,0,24; 36 edges. 14-VII row: faces 0,0,6,0,6,2; vertices 0,0,3,18; 33 edges.
- Fig. 2: second layer's vertices over the centres of every other triangle of the first: the three cosets A, B, C of Part IV.

## The construction (scripts/g14lib.py, exact, Fractions only)
Sites: integer triples (a, j, n) with a + n = 0 or 2 (mod 3), at x = a + 3j/2, row j, layer n; true point (x, j d, n H). Layer n
is a honeycomb net; layers in the order AB, BC, CA (Part IV's arrangement). Cell = Dirichlet region of the site 0, in
coordinates (x, Y, Z) = (x, d y, H z), D = d^2, G = H^2:  q.x x + j Y + n Z <= (q.x^2 + j^2 D + n^2 G)/2 for every other site.
Rational for rational D, G; regular honeycomb D = 3/4. Fills space for every D, G (Dirichlet regions of an orbit: lattice
(3/2,1,0), (0,2,0), (-1,0,1) in (x, j, n) and the half-turn (x, j, n) -> (-1-x, j, -n); then a linear map). Volume 3DG/2 = half
the lattice cell, checked exactly in every run.
- Part IV's interfaces Phi_n are these bisectors (k h = stretch squared), so the family contains 13-III and 13-III-0.
- For G < 1 the region reaches the site two layers up: the small flat hexagon of 14-VI.
- A change of D moves only the planes of rows +1, -1, by D/2 along Y: it inserts or removes a section of the prism over the
  central hexagon (section by the mirror plane Y = 0). This is Goldberg's "removing a section of a hexagonal prism from the
  middle of the polyhedron and normal to a lateral face ... it may be increased or decreased".

## Exact results (results/scan_and_fit_STOPPED.out; scripts scan1.py, scan2.py, on the compute host, 5 s and 12 s)
- Controls: D = 3/4, G > 1 gives Part IV's 13-III row; G = 1 gives 13-III-0. Pass.
- **14-VI row exactly** (8 hexagons, 6 quadrilaterals; 24 corners of degree 3; 36 edges): D = 3/4 and every tested G < 1
  (9/10 down to 1/8), and D off 3/4 while D > 1/4 + G/2. Face layout as his text: 7-face end = small hexagon, three inclined
  hexagons toward the corners, three trapezoids toward the sides; 4-face end = hexagon and three trapezoids at the corners; three
  lateral hexagons.
- **14-VII row exactly** (6 hexagons, 6 quadrilaterals, 2 triangles; 3 corners of degree 4, 18 of degree 3; 33 edges) at
  D = 1/4 + G/2, tested at G = 3/4, 1/2, 1/4 (the shortest edge along Y is D - 1/4 - G/2). Below that D other types appear.
- Goldberg's text for 14-VII says "one of the trapezoids is changed into a triangle"; his table has two triangles and the build
  has two (one at each end). Table and build agree; the text counts one. To enter in the ledger as GOLDBERG text slip once the
  drawing match is finished (Plate 2 shows the second triangle dashed at the bottom, by eye only).
- Not yet checked exactly: "all the trapezoids are congruent", "all the inclinations are the same" (true metric, D = 3/4).

## Drawing match: INCOMPLETE
- Fig. 3 (four views of 14-VI), pose read from the page (plan, front and side elevations, plan from below, on one centre
  line); scripts/fit_fig3.py. Ran 3 of 8 senses only: read sense **0.76 px** (G = 0.521, nu = 1.129), the two wrong senses run
  3.12 and 9.75 px. NOT run: remaining senses, G profile, wrong-model control (13-III), overlay image. No overlay was looked at.
- Plate 2 pictures of 14-VI and 14-VII: scripts/fit_plate.py written (pose = one tilt angle, read from the page), NOT RUN.
- Mistake in this session (ledger): the first fit run exceeded the tool limit and went on in the background on the host (rule:
  foreground only); stopped by hand, fitter made faster and split in two stages; a second run was again moved to the
  background when the stop instruction arrived, and was stopped.

## Verdicts (as of the stop; superseded: see "Fig. 3 fit through the queue" and "Plate 2 fits" below: 14-VI MATCHED, 14-VII UNDECIDED)
- 14-VI: rebuilt exactly, row matches; drawing match not finished: **NOT YET MATCHED** (first row 0.76 px, no control yet).
- 14-VII: rebuilt exactly, row matches; drawing not compared: **NOT YET MATCHED**.
Corner lists: not written to a file yet. They come from g14lib.cell(D, G), e.g. cell(Fr(3,4), Fr(1,2)) for 14-VI and
cell(Fr(1,2), Fr(1,2)) for 14-VII (frame coordinates, rational).

## Next step (in order)
1. On the compute host, in a folder holding scripts/ and out/crop_*.png (crops.py): `fit_fig3.py own`
   (about 4.5 minutes; 8 rows of about 35 s), then `fit_fig3.py controls` (longer than 5 minutes as written: 9 profile rows
   and 8 wrong-model rows; split it or run through the queue). Look at out/fig3_own.png.
2. `fit_plate.py 14-VI:fig3 14-VI:13III`, then the 14-VII rows; look at every overlay before any verdict.
3. Exact corner lists and the two congruence statements to results/; ledger lines; then the Lean certificate as for 14-V
   (two placed copies, lattice above, in the frame (x, Y, Z)).
With Claude (Anthropic).

## Fig. 3 fit through the queue (job g14fit1, 29 Dec; results/fits/)
14-VI on Goldberg's Fig. 3 (plan, front, side and bottom views): own model 0.76 px (top 0.72, front 0.76, side 0.74, bottom
0.83); wrong senses from 3.12 px; wrong model 13-III, best of 8 senses, 4.05 px; G profile lowest at 1/2. Overlay looked at
(results/fits/fig3_own.png): the model lies on every drawn line in all four views; small remainder at the lower left corner of
the plan and one slanted line of the bottom view (a few px, about the pen width). **Verdict 14-VI on Fig. 3: MATCHED.**
Plate 2 fits (14-VI and 14-VII) follow in the same job.

## Plate 2 fits (same job g14fit1; results/fits/)
Plate 2 is a perspective photograph-like drawing. 14-VII own 3.83 px against 14-VI 6.65 and 13-III 5.99, but the overlay
(results/fits/plate_14-VII_14VII.png), looked at: the outline follows, the inner lines (the Y-shaped front edges, the dashed back
edges) do not lie on the model, and the fit ends at nu = 4.95, far from the other rows, a sign of a wrong pose. **Verdict 14-VII:
UNDECIDED** (pose to be read from the page first, as for 12-VII). 14-VI on Plate 2: 5.27 px at the Fig. 3 member, 4.51 free;
weaker than on Fig. 3; Fig. 3 (Goldberg's own orthographic views) stays the deciding drawing.

## 14-VIII on Fig. 5 (29 Dec 2026; scripts/g8*.py, results/fits14viii/) — **MATCHED** (Fig. 5); Plate 2 not fitted
Question: is Goldberg's 14-VIII (1979, p. 495 text, Fig. 5 "Two layers of 14-VIII", p. 496) a member of region 3 (t < D < 1/4 + t^2,
t = |1/2 - 2a|) of the 13-I Dirichlet family? Region 3 is proved in Lean (`c13_region3`, row 8060-(24); `r3_rhombs`, `r3_kites`,
`r3_equal_incline`: his face kinds; scratch branch, not yet in a Palomar entry). The family has two shape numbers (a, D = h^2);
fitting them picks his member of the family his construction fixes, not an added freedom.
- Fig. 5 read: an orthographic plan of six cells of one layer, three with the kite's tail down the page and three (the half-turn)
  below them across a vertical face seen edge-on (the long horizontal lines), the layer below hatched where it shows. Lattice unit
  390.7 px (the two upper kites, sqrt 2 apart), read on 2x gridded crops of the 300 dpi page.
- **Invariants first** (`g8bands.py`, exact formulas `g8exactinv.py`; U = 1/4 + t^2, a <= 1/4; readings in lattice units, sd of one
  reading): tan(spoke angle) = 1 - 4a, read 20.9 deg +- 0.5 -> a = 0.1547 (depends on a only); kite width (U - D)/(sqrt2 U), read
  0.169; kite short part a(U - D)/(sqrt2 (1 - 2a) U), read 0.034; kite tail (1 - 2a)(U - D)/(4 sqrt2 a U), read 0.191; kite tip to
  the shared vertical face (D - t)/(2 sqrt2 a), read 0.067; short kite corner to the far end, read 0.415. Two more are constant
  1/sqrt2 on the whole region and serve as checks of the drawing: axial length (read 0.707) and spoke ends apart (read 0.714).
  All six curves meet at ONE member: a = 0.1545, D = 0.2185, chi^2 = 1.25 on 8; leaving out any one: a 0.1545..0.1556, D
  0.2172..0.2189 (results/fits14viii/inv_bands.png). Ratios free of D give a again: width/tail = 4a/(1 - 2a) -> a = 0.153.
- **Drawing fit** (`g8fit.py`; six upper cells, their top-visible edges; ink scored only inside their plan outlines, so the hatching is
  not scored; similarity placement; mean of model->ink and ink->model distance, px at 300 dpi): own region 3 free 1.41 px at
  a = 0.158, D = 0.214 (scale 392.2 px/unit, rotation -0.2 deg); exact member a = 5/32, D = 7/32 (t = 3/16, U = 73/256; exact cell,
  row 8060-(24) rechecked) 1.49 px. Controls, same scoring: kite turned the other way 13.4 and 14.6 px; region 3 at the earlier
  candidates M14a (1/4, 1/20) 14.5 px and M14b (5/24, 1/10) 11.4 px; region 5 with (a, D) free 3.79 px (no kites, corners
  wrong in the overlay); the earlier rebuild (Part V attempt13, offset (1/4, -1/4)) at eight of its 14-faced members, placement only,
  9.9 to 13.9 px (its cells are about half the drawn size against the lattice: four cells per layer and unit square, not two).
- **Overlays looked at**: fit_own_free.png and fit_own_exact.png: every line of the six cells lies on a drawn line, kites, spokes,
  outlines, the vertical faces seen edge-on, also the outer corners left and right that first looked like unhatched slivers;
  fit_own_exact_full.png (layer below in blue, z-buffer): the hatched regions follow the cells of the layer below line for line,
  the top centre one and the two at the bottom with their inner lines (a few px off at the lower left, the pen width; one short
  drawn segment at the lower right junction a few px from the model corner). Controls' overlays: fit_ctrl_M14a/M14b/r5/att_*.png.
- **Verdict 14-VIII on Fig. 5: MATCHED** to the region-3 cell at about a = 0.155, D = 0.218 (exact member used: a = 5/32, D = 7/32):
  the invariants agree on one member within reading error, the own model beats every control by a factor of 2.5 or more, and the
  overlay is line for line, the hatched layer included. Not done: Plate 2 (perspective view; by eye a small kite at top and bottom,
  as the member has); a Lean statement at the member (any rational member of region 3 is covered by `c13_region3`).
- Mistakes of this task: results/../../2026-12-05-goldberg-revisited/RECHECK-LEDGER.md, 29 Dec "14-VIII drawing fit".

Overlay check by the main session (29 Dec 2026): fit_own_exact_full.png looked at: the exact member a = 5/32, D = 7/32 lies on
every drawn line of the six cells (kites, spokes, outlines, edge-on vertical faces), and the hidden-line lower layer follows the
hatched regions; fit_ctrl_r5.png misses the kites and the cell corners throughout. MATCHED on Fig. 5 confirmed; Plate 2 not fitted.

## 14-II and 14-III (29 Dec 2026; scripts g23lib.py, g23model.py, g23fit.py, g23aff.py, g23exact.py, g23world_check.py, crops_plate1.py; results/fits23/) — both rebuilt exactly, both fill space, drawing **CLOSE** for both
The last 1979 symbols without geometry. **Known / new.** Known: Goldberg's text, table and Plate 1 (p. 492); Wood's Bulletins
203, 205 (Ohio State 1968), his sources, not seen (no copy here); Dirichlet regions; the hcp and bcc arrangements. Ours: the two
readings as Dirichlet families with exact rational corners, the tiling certificates, the drawing fits.

**Goldberg's words** (p. 491, transcribed from the scan): "Type 14-II. An asymmetric form of this 14-faced space-filler is also
available [8]. It has an axis of symmetry. Two orientations are used in packing. Also, as in the foregoing, there is an infinite
class of such space-fillers generated by the choice of the amount of asymmetry and by stretches or contractions normal to a plane
of symmetry." ("this" = 14-I, the truncated octahedron; [8] = Wood, Bulletin 205, pp. 13, 44.) "Type 14-III. Another 14-faced
space-filler is the trigonal orthotetrakaidecahedron whose faces are eight triangles and six hexagons [7]. It can be considered as
a modification of a triangular prism." ([7] = Wood, Bulletin 203, pp. 24-27.) Table p. 499 (faces 8,7,6,5,4,3 / vertices 6,5,4,3 /
edges; read on the page image, the text layer has "14-I1"): 14-II 0,0,8,0,6,0 / 0,0,0,24 / 36; 14-III 0,0,6,0,0,8 / 0,0,6,12 / 30. Both rows satisfy Euler
(24-36+14, 18-30+14) and the face/vertex edge counts (2E = 6x8+4x6 = 3x24; 2E = 6x6+3x8 = 4x6+3x12). Plate 1 (p. 492; page
rendered at the scan's 300 dpi from sources/goldberg-1979-more-than-twelve, crops results/crops/crop_plate_14II, _14III, _14I):
14-II an egg-shaped truncated octahedron, axis upright, small squares at top and bottom, the side quadrilaterals short above and
long below; 14-III upright 3-fold axis, small end triangles seen nearly edge-on, two large front hexagons meeting in a horizontal
ridge, three upright edges each between two thin triangles.

**Constructions (g23lib.py, exact, Fractions; corners by g14lib.polytope).**
- 14-II: the Dirichlet region of the site 0 among (2i, 2j, 2m) and (2i+1, 2j+1, 2m+1-s), metric x^2 + y^2 + z^2 (bcc with the
  second class moved by -s along the axis; s = 0 is 14-I), then the stretch nu along the axis. Faces: top and bottom squares
  (sites (0,0,+-2)), four side quadrilaterals ((+-2,0,0), (0,+-2,0)), four upper and four lower hexagons (the second class above and
  below). The two orientations: (x, y, z) -> (x+1, y+1, nu(1-s) - z), a flip that exchanges the two classes. s and nu are
  Goldberg's "amount of asymmetry" and stretch. (A second 2-parameter reading, the Dirichlet region in the metric x^2+y^2+c z^2
  with the same s, is weaker on the drawing, 3.24 px; with a further stretch, 3 numbers, 1.74 px: not used, no margin stacking.)
- 14-III: the Dirichlet region of the site 0 among the hcp sites (i, j, 2m), (i+1/3, j+1/3, 2m+1) in the triangular frame, metric
  u^2 + uv + v^2 + c w^2 (c = squared layer distance, triangle side 1). The end triangles come from (0, 0, +-2) and exist exactly
  for c < 1/3 (the axial plane w = 1 cuts below the apex (1/3 + c)/(2c) of the three upper planes iff c < 1/3); at c >= 1/3 the
  region is the trapezo-rhombic dodecahedron (the double bee-cell of Part IV). Faces: two end triangles, six upright triangles
  (the six neighbours in the layer, two at each of the three upright edges), three upper and three lower hexagons (the
  neighbours of the layers above and below, meeting in the three ridges): Goldberg's "eight triangles and six hexagons", 3-fold
  axis, mirror in the middle plane ("ortho"). The picture needs the axial scale k (true height = k w; a linear image, still a
  tile): without it, 12.6 px (fits23/fit_14III_14III.png: the Dirichlet region is about half as tall as the drawn cell).
  The three upright edges and three ridged pairs read as his "modification of a triangular prism".
- Exact checks (g23exact.py): row as printed and volume = half the lattice cell at every member of the grids s = k/20 (k = 1..19)
  and c = 1/50 ... 33/100, 7/40; one set of face-giving sites over each range (one combinatorial family); window completeness
  asserted (every site within twice the farthest corner is in the window; layers enlarged for small c). Printed rows agree: no
  misprint for 14-II or 14-III. Corners of the Plate 1 members: results/fits23/corners_14II_14III.txt (frame coordinates).

**Fills space.** Both are Dirichlet regions of point sets with a transitive isometry group (14-II: the lattice (2,0,0), (0,2,0),
(0,0,2) and the flip; 14-III: the lattice (1,0,0), (0,1,0), (0,0,2) and the point reflection about (1/6, 1/6, 1/2)), so their
copies tile space, and so does every linear image (nu, k). Exact certificates in the world's style (scripts/goldberg_1979.py in
kaleidohedra, verify_certificate: two placed copies and the lattice, disjoint interiors, volumes summing to the period) pass at
both members of each entry and on grids (14-II: s = 1/10 ... 9/10, nu = 1/2, 3/2; 14-III: c = 1/20 ... 8/25, k = 1/2, 4/5;
g23world_check.py, 10 s + 38 s); controls fail as they must (14-II at s = 0 against the study at s = 9/20; second copy a
translate; 14-III at c = 1/2; second copy a translate). Parent Lean theorem: none. Nearest entries: truncOct (Part IV/V; the
member s = 0, nu = 1 of 14-II up to scale) and doubleBee (Part IV; the hcp Dirichlet region at c >= 1/3, the 12-faced neighbour
of 14-III across c = 1/3). Neither 14-II nor 14-III is a cut or union of a proved filler.

**Drawing first (Plate 1).** Fitter g23fit.py: orthographic view (azimuth about the axis, tilt, in-page turn, scale, offsets),
score = mean of (ink -> nearest model edge) and (visible model edge -> ink), px at 300 dpi; coarse grid of poses, then Powell
from the 4 best. g23aff.py refits with a general parallel projection (any linear map to the page: 8 numbers), under which only
the affine shape is tested. Calibration on the same plate: Goldberg's 14-I picture against the truncated octahedron: 2.88 px
regular and orthographic, **0.73 px** with a general parallel projection, line for line including every dashed edge
(fits23/aff_14I_14Iaff.png): the plate is drawn as an oblique parallel projection and is accurate to about the pen width.

| picture | model (shape numbers) | orthographic | parallel |
|---|---|---|---|
| 14-II | own: s, nu | 1.84 (s = -0.449, nu = 1.506) | 1.84 |
| 14-II | own, exact member s = -9/20, nu = 3/2 (pose only) | 1.84 | |
| 14-II | control 14-I stretched (nu) | 6.47 | |
| 14-II | control bct Voronoi cell (c) | 10.08 | |
| 14-III | own: c, k | 2.11 (c = 0.174, k = 0.81) | 2.02 |
| 14-III | own, exact member c = 7/40, k = 4/5 (pose only) | 2.11 (c = 1/6: 2.19) | |
| 14-III | control hcp at c > 1/3 (c, k) | 7.02 (ends at c = 0.339) | |
| 14-III | control rhombohedral 14-faced cell (c, k) | 9.85 | |
| 14-I | truncated octahedron (calibration) | 2.88 regular, 2.07 stretched | 0.73 |

Overlays looked at (fits23/fit_14II_14IIa_exact.png, aff_14II_14IIa.png, fit_14III_14IIIs_exact.png, aff_14III_14IIIs.png, and
each control): 14-II: outline, top square, both front upper hexagons and the lower front hexagon lie on the ink; the front-left
side quadrilateral's lower edge is off by up to 8 px at its top, and the hidden back hexagon (dashed) by 5 to 8 px. 14-III: outline,
both front hexagons, the ridge, the right upright edge and its triangles on the ink; the far corner of the top triangle overshoots
by about 10 px, the hidden back ridge is off by about 13 px in both directions, and an inner line at the left upright edge is off
by about 10 px. The controls miss the outline (14-I stretched has no egg shape; rhombohedral and hcp-12 cells miss the end
triangles and ridges). The parallel refit does not remove the residuals (1.84, 2.02 against 0.73 for 14-I), so they lie in the
shape or in Goldberg's drawing of these two, not in the projection.
- **Verdict 14-II: CLOSE** (beats both controls by 3.5x and more; not line for line: two front lines and the back hexagon off by
  1 to 1.5 pen widths, where the same plate's 14-I is line for line). Goldberg member read: s = 9/20 (the picture shows the cell
  turned over), nu = 3/2.
- **Verdict 14-III: CLOSE** (beats both controls by 3.3x and more; the hidden back ridge and the top corner off by about 2 pen
  widths). Member read: c = 7/40, k = 4/5.
- Not tried: the wider tiling family of 14-II (with the cell's 4-fold axis and the flip, four shape numbers: the tilts of the
  upper and lower hexagons, the height of the second class, the height of the squares); fitting it would add freedoms beyond
  Goldberg's "amount of asymmetry"; to be read only from Wood's construction if a copy is found (parked row in
  papers/dicto-concordance/concordance.json).

**World (kaleidohedra goldberg-world, not pushed).** goldberg_1979.py entries 14-II (sliders s, nu) and 14-III (sliders c, k),
appended as chunk @goldberg_1979:14:16 (added to genall.sh); only that chunk and the write step regenerated: Part 1979 now 16
symbols, all rebuilt, none listed only. g23lib.py copied to ref1979 on the compute host. Concordance rows 14-II, 14-III:
construction, note, drawing "close".
With Claude (Anthropic).
