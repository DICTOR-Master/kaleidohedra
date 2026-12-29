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
