# Goldberg's Space-Fillers Revisited, Part VII: the dodecahedra (study, started 27 Dec 2026)

Source: M. Goldberg, On the dodecahedral space-fillers, Geom. Dedicata 10 (1981) 79-89 (table p. 88, drawings Figs. 1-11).
Plan: rebuild each of the sixteen symbols 12-I to 12-X-0 exactly, match each to its drawing (Figs. 6-11) before any claim,
prove the space filling, then Lean. DICTO's brief of 23 Dec also asks (a) for five-fold or golden members, (b) our shell-angle
count on the rational dodecahedra (RD, TRD, elongated) as controls.

## Step 1: the table rows (p7_rowcheck.py, FINAL ok)
- 14 of 16 rows pass every check (12 faces; face sides = vertex degrees = 2 x edges; Euler).
- 12-I (pencil cube) prints vertices "2, 8" (two of degree 4, eight of degree 3): degree sum 32, but 20 edges need 40.
  Built exactly by Goldberg's construction (cube with square pyramids of height half the side on two opposite faces): 12 faces
  (4 squares, 8 triangles), 20 edges, and all ten corners of degree 4 (each cube corner meets three cube edges and one pyramid
  edge; the triangles slope at 45 degrees, so no face merges). His compressed and stretched members are affine images, same
  counts. Correct row: vertices 10, 0.
- 12-VII-0 prints vertices "2, 12": degree sum 44, but 24 edges need 48 (14 corners by Euler). The only split of 14 corners
  with sum 48 is 6, 8, the row of every other twelve-quadrilateral cell in the table.
  Built exactly (p7_vii0.py, FINAL ok) with the structure read from Fig. 7 (top view: parallelogram divided by the lines
  joining midpoints of opposite sides; lateral edges zero): cap faces planar exactly when the centre height is twice the
  midpoint height; four parallelograms tested, each 12 quadrilaterals, 24 edges, vertices 6, 8. Every member is an affine
  image of the rhombic dodecahedron (parallelogram = affine image of a square). Correct row: vertices 6, 8.
  Metric fit to Fig. 7 (p7_vii0_fit.py, FINAL ok, 27 Dec): the top view is orthographic (parallelogram sides 232 and 143 px,
  depth 127, shear 66, so about 62 degrees); the side view is orthographic along the horizontal sides and shows exactly the
  predicted hexagon with vertical sides 2h (drawn 71 px) and height 4h (140 px), so h = 35 px; its width 121 px against the
  top view's depth 127 (5%). The pictorial view is a parallel projection of that same member with hidden lines removed: mean
  edge distance 2.7 px over a 320 px drawing (control, the top view: 0.64 px). A general parallel projection absorbs any
  affine change of the solid, so this view confirms the structure and the parallel projection only; the metric evidence is the
  two orthographic views at one scale.
  Overlay figures/p7-12VII0-pictorial-fit.png. 12-VII-0 as drawn: a : d : s : h = 232 : 127 : 66 : 35.
- 12-VI (trapezo-rhombic dodecahedron) and 12-VI-0 (reduced) built exactly from the text (p7_vi.py, FINAL ok; RD control):
  rows as printed (24 edges, 6, 8; 21 edges, 9, 2). Drawing fit still to do.

## Step 2: the honeycomb cells (p7_honeycomb.py, FINAL ok)
- One exact construction from his text (pp. 80-82): prism over a parallelogram +-u +-v, caps of four quadrilaterals meeting over
  the point e = b u + a v where the upper layer's edges cross (centre, or eccentric for 12-III); ridge points at u + a v, -u + a v,
  b u + v, b u - v; each cap face planar exactly when z_apex + z_corner = 2 z_ridge; rises may differ at the two ends; H = 0 gives
  the -0 forms.
- Rows as printed: 12-II and 12-II-0 (rectangle), 12-III and 12-III-0 (rhomb, eccentric), 12-VII and 12-VII-0 (parallelogram):
  four hexagons and eight quadrilaterals, 28 edges, vertices 2, 16; or twelve quadrilaterals, 24 edges, 6, 8. Control 12-IV (RD).
- Drawing fits (Figs. 2, 6, 7) still to do for 12-II to 12-IV and 12-VII; 12-VII-0 done (step 1).

## Step 3: 12-VIII, one half of the truncated octahedron (p7_viii.py, p7_viii_member.py, FINAL ok)
- His text names no axis. Every plane through the centre containing a 4-fold, 3-fold or 2-fold axis, swept over rational
  directions about it, cut exactly: his row (one octagon, four hexagons, a pentagon, five quadrilaterals, a triangle; 30 edges;
  vertices 0, 20) arises only for planes through a 4-fold axis, for every plane strictly between the square face (t = 0: 10 faces)
  and the plane through the corners (2, 1, z) (t = 1/2: 11 faces). Planes through a 3-fold axis give 12 faces and 30 edges with a
  heptagon (another row); through a 2-fold axis never 12 faces. The half-turn about the 4-fold axis is a symmetry of the solid
  that exchanges the halves, so each member fills space (the argument of Parts III to VI).
- Drawing (Fig. 8, top view): the cut is a straight line through the octagon's centre at 30.8 deg to the long (hexagon-edge)
  sides, so 14.2 deg to a square face, t = 0.254: inside the range. Front and side views still to be fitted.

## Step 4: 12-IX, one third of 16-I (p7_ix.py, FINAL ok)
- 16-I exactly as in Part IV (exact_16i.py; four hexagons, twelve triangles). Three half-planes at 120 deg from the 3-fold axis
  (1,1,1) (through a cap apex and the opposite hexagon), at every breakpoint and between, each part a third by exact volume:
  his row (three hexagons, a pentagon, three quadrilaterals, five triangles; 25 edges; vertices 5, 10) for the open ranges of
  wedge positions around t = 1/6 and t = 2/3 (and t < -1); at the breakpoint t = 1/3 a 9-faced part, elsewhere 10-faced parts.
  The 3-fold rotation of 16-I carries the parts onto each other, so each fills space. Drawing fit (Fig. 9) still to do.

## Step 5: 12-V and 12-V-0 (p7_v.py, FINAL ok)
- 12-V from Part IV's exact rebuild of his Fig. 4 (exact_xx.py; its layer tiling proved exactly in exact_12v_tiling.py). 12-V-0:
  corners at z = 0 above and below (no lateral edges): twelve quadrilaterals, 24 edges, vertices 6, 8, as printed, at three
  members with c + g = 2 (equal and unequal caps). 12-V again 28 edges, 2, 16.

## Step 6: 12-X and 12-X-0 (p7_x.py, FINAL ok)
- From Fig. 11's top view (400 dpi): the corners joined to the inner point P form an equilateral triangle (sides 314, 309, 315 px;
  hexagon angles 118.5, 120.3, 120.3 deg there), and the other three corners are the reflections of P in its sides (within 3 px):
  Kershner's type-3 hexagon, P free; drawn P = barycentric (0.242, 0.502, 0.256), i.e. (1/4, 1/2, 1/4). Caps of three kites,
  planar exactly when z_O = 2 z_E - z_P; bottom the mirror image (as 12-VI). Exact in an affine frame (reflection in barycentric
  coordinates: (a, b, c) -> (a + c, b + c, -c)). Rows as printed: 12-X 24 edges, 6, 8; 12-X-0 (d = L) six quadrilaterals and six
  triangles, 21 edges, 9, 2; control P at the centre = affine 12-VI.
- Still to do: the layer tiling (the next layer's vertices at the points P and the triangle corners), the front/side fits, and
  Goldberg's second construction from four 7-XXIX.
- 12-X packing (p7_x_tiling.py, FINAL ok; argument, exact identities checked): (i) one layer: the type-3 tiling is generated by the
  120-degree turns about the triangle corners E; they carry cells to neighbours with equal heights (every E at L, every reflected
  corner at L - d), so lateral faces match. (ii) next layer: the half-turn about the horizontal line E_i E_j at height L swaps P and
  O_ij (heights L + d, L - d), maps the kite (P, E_i, O_ij, E_j) onto itself and the cell to the far side of that kite's plane.
  (iii) every kite gives the same next layer: sigma_23 o sigma_12 is the 120-degree turn about E2, a symmetry of the layer. So
  the layers stack face to face for every P (Goldberg's claim, here with its reason). Lean: to do.
- Goldberg's second construction ("four 7-XXIX or 7-XXIX-0, two pairs of opposite hand"), first test (p7_x_quarters.py,
  p7_x_quarter_affine.py): with P on a median, cutting by the mid-plane and the vertical mirror plane through E2, P, O31 gives
  quarters (two of each hand) of the right TYPES: 12-X quarter = 7 faces (5,4,4,4,4,4,3), 14 edges, 9 corners, the type of
  Part III's 7-XXIX-1; 12-X-0 quarter = (4,4,4,3,3,3,3), 12 edges, 7 corners, the type of Part III's 7-XXIX. But the 12-X-0
  quarter is NOT affinely Part III's pinwheel 7-XXIX for any median P (all 5040 bijections; only degenerate a = 0 or H = 0
  solutions). Open: either Goldberg splits 12-X another way, or his 7-XXIX family is wider than the pinwheel sixth we built in
  Part III. To check against his 1978 heptahedra text before anything is written. FINAL of p7_x_quarters stays FAIL (honest).

## Step 7: drawing fits for 12-VI, 12-VI-0 (Fig. 7) and 12-IX (Fig. 9)
- 12-VI / 12-VI-0 (p7_vi_fit.py, job p7vifit002, FINAL ok): Goldberg's front views are seen from slightly above (top cap drawn
  taller than bottom), so the front view is fitted as the top view tilted about its horizontal axis, same x and same scale.
  12-VI: top 1.22 px, front 2.39 px (L = 0.673, d = 0.506, hexagon radius 1); rhombic-dodecahedron control front 4.55 px.
  12-VI-0: top 1.44 px, front 2.73 px (L = d = 0.517); control 5.29 px. Overlay figures/p7-12VI-fit-overlay.png: top and front
  match line for line. The third (pictorial) view is NOT yet fitted: 5.9-7.9 px for the solids AND the controls, i.e. the
  free-projection search is failing there; no claim from that view.
- 12-IX (p7_ix_fit.py job p7ixfit001, then p7ix_sym.py): the 16-I outline fits the top view of Fig. 9 closely, but the third
  does not yet: best 6.61 px at t = 0.159 after trying all 24 placements of the third under the symmetries of 16-I (control
  quarter of the rhombic dodecahedron 18.4 px with the free search). Overlay figures/p7-12IX-fit-overlay.png: the outer
  boundary of the third matches, but Goldberg's interior lines (a horizontal edge at mid-height, a crease from the apex) are
  not ours. So 12-IX as built (a third of 16-I by 120-degree wedges) is NOT yet matched to Fig. 9: the drawn solid may be cut
  by different half-planes. Open; nothing claimed.
- 12-IX, third range t < -1 (p7ix_sym3.py): best 6.60 px at t = -2.25; no better. Goldberg's text (p. 83): "16-I is divided into
  three congruent parts by three half-planes through an axis making angles of 120 deg with each other" - our model exactly; any
  3-fold axis of the convex 16-I passes through its centre, so all placements were covered. Fig. 9's front view shows a small
  triangular face at the top of the third (apex on the axis); ours has none in the fitted view. Next: compare face lists of the
  drawn third (top + front views together) with ours, member by member.
- 12-IX joint top + front fit (p7ix_joint.py): with the view fixed by the 16-I outline (which fits 1-2 px), NO placement or t
  makes the front view fit (best 25.7 px). The drawn third is tall in the front view (590 px, nearly the whole 16-I) with a small
  triangle on top; Fig. 9 also has a third view to the right (cut off in our crop). So either the top view's orientation is not
  the one the outline fit chose, or the drawn solid is not our third. Open, nothing claimed; next: crop the whole figure (three
  views) and fit all three with the view free, before any statement about 12-IX's drawing.
- 12-IX, the whole of Fig. 9 (figures/goldberg-fig9-12IX-full.png: top, front and side views; the side view shows the third and,
  dashed, the rest of 16-I's outline). Observations (corners read by eye, +-5 px, to be measured properly): the top outline is
  close to 3-fold symmetric about the third's apex A (a 120-degree turn about A moves the corners 5-15 px), so the top view looks
  roughly along a 3-fold axis, as our outline fit found; the axis is vertical in the front and side views (front apex straight
  below A; the side view has a full-height vertical edge). [Corrected 28 Dec, see Step 10 and the recheck ledger: an earlier reading here gave the drawn sector at A as 98 degrees and concluded the drawing was not a third about the viewing axis. That was a misreading: the right boundary is the single edge from A to (647,465); the sector from A->B (135 deg) to A->F (14.8 deg) is 120.2 degrees, as a third about the viewing axis must be.]

## Step 8: 12-X-0 = four 7-XXIX, settled from Part V (p7_x_union.py, FINAL ok; data/p7_x_union.out)
- One connected study (DICTO 28 Dec): Goldberg's enneahedra paper (1982, 9-XXX) names the same solid "the 12-faced space-filler
  (66-92) made of four 7-XXIX (two opposite-hand)", and Part V (pinunions9.py) had found that union exactly: Part III's pinwheel
  7-XXIX in mirrored layers, pieces (0, 6, 54, 60), convex F12 E21 66-92.
- Here: its vertex-edge graph is that of our 12-X-0, and for every f tested (1/4, 1/3, 1/5, 2/5) the affine map fixed by the
  triangle corners sends it onto our 12-X-0 with P = (1 - 2f, f, f) (barycentric; the three answers are the three labellings of a
  median point); in the union's own metric the triangle is equilateral and the outer corners are the true reflections of P. So the
  union of four 7-XXIX with pinwheel parameter f IS 12-X-0 with P on a median at f; f = 1/3 puts P at the centre (an affine 12-VI-0),
  and f = 1/4 gives P = (1/4, 1/2, 1/4), exactly the point measured on Goldberg's Fig. 11. His drawing is of the model made from four
  7-XXIX with f = 1/4 (Part V used f = 1/4 too).
- This replaces Step 6's open point: the mirror-plane quarters (Step 6) are a different split and are not 7-XXIX; Goldberg's four
  pieces are the pinwheel pieces. Not yet: 12-X (with lateral edges) from four 7-XXIX-1, and P off the medians (not a union of 7-XXIX).

## Connection map: every Part VII shape and the earlier model it comes from (DICTO 28 Dec: one study; he only cut, joined
## and trimmed paper models he already had; connections make the proofs)
| Part VII | source model / sibling already built | space filling already proved in Lean (lemma, module) | status here |
|---|---|---|---|
| 12-II, 12-II-0, 12-III, 12-III-0, 12-VII, 12-VII-0 | honeycomb prisms; 12-II is the parent of Part IV 8-IX and Part V 9-X ("1/2 rectangular cell 12-II") | cell12* family (Part III HeptaCell, Part IV P4Cell12: cell12Image_fillsSpace for every affine image) | rows exact; 12-VII-0 matched to Fig. 7 |
| 12-V, 12-V-0 | trapezoidal cell; parent of Part IV 8-XX and Part VI 10-XX | Part IV P4Trap12V / P4Trap12VFam; Part V P5Trap12z | rows as printed |
| 12-VI, 12-VI-0 | double bee-cell / reduced trapezo-rhombic dodecahedron; parent of Part IV 8-VIII, Part VI 10-XII, 10-XIV, 10-XV, 10-XVI, 10-XVII | Part IV P4Bee (bee_fillsSpace, P4BeeFam); 12-VI-0 tiling in the Part VI entry | top and front matched (2.4, 2.7 px) |
| 12-VIII | half of the truncated octahedron by a central plane; siblings Part IV 8-XVIII, 8-XIX, 8-XXXI (sixths), Part VI 10-XVIII, 10-XIX | Part VI P6Halves p6_toHalf: EVERY central half of the truncated octahedron fills space | row needs 0 < t < 1/2 (exact); drawing t ~ 0.254 |
| 12-IX | third of 16-I by half-planes about a 3-fold axis; siblings Part V 9-VIII (the breakpoint third), Part IV 7-XXXVI, 8-XXXII (thirds of the quarter) | 16-I: cell16_fillsSpace (P4Cell16); thirds as for 9-VIII (P5VIII, fillsSpace_inter_of_cover) | rows exact; drawing not matched yet (three-view fit running) |
| 12-X-0 | union of four Part III pinwheel 7-XXIX (Part V's 66-92 union) | Part III Hepta7XXIX (pin3) + the grouping of the pinwheel layer | settled: P = (1-2f, f, f), f = 1/4 drawn |
| 12-X | union of four 7-XXIX-1? (test running) / general P: own layer argument (p7_x_tiling.py) | Hepta7XXIX pin3 f g if the union holds | rows exact |
Lean plan for Part VII: reuse these lemmas (fillsSpace_half, fillsSpace_inter_of_cover, the affine-image lemmas) rather than new tilings.
- 12-X (with lateral edges) = four 7-XXIX-1 (p7_x_union1.py, FINAL ok; data/p7_x_union1.out; the printout's label says "12-X-0
  members", a leftover of the copied script, since corrected: they are 12-X members): Part III's pinwheel 7-XXIX-1 (prism g = 1/2
  under the base) in mirrored layers, pieces (0, 6, 54, 60): convex, 14 corners, vertex-edge graph of our 12-X; affine map onto 12-X
  with P = (1 - 2f, f, f) and the outer corners at height h = 1/3 (E at 1), for f = 1/4, 1/3, 1/5, 2/5; true metric: triangle
  equilateral, true reflections. So Goldberg's "four 7-XXIX or 7-XXIX-0" is exact both ways: 12-X-0 from 7-XXIX, 12-X from the
  prism-extended 7-XXIX-1 (his "7-XXIX-0" in the 1981 text is our Part III 7-XXIX-1 naming question: to record in the ledger).

Step 9 (28 Dec, dbb job p7ixfit3b, FINAL FAIL kept): 12-IX fitted in all three views of Fig. 9 at once (front and side seen
from above, starts read from the drawing). Best 9.54 px, cap height c = 0.239 (Goldberg's 1/4 within the fit), view tilt
e = 0; 9-VIII control 16.9 px. Looking at the overlay (figures/p7-12IX-fit3-overlay.png): the OUTLINES of all three views
match closely; the misfit is inside: our third has edges the drawing does not (a vertical edge through the apex in the front
view, two diagonals in the top view) and lacks some it has. So the outline of Goldberg's 12-IX is our third of 16-I with cap
1/4, but the dividing planes are placed differently from ours. Next: fit the dividing-plane angle with the inner edges
weighted, and test the other position of the 120-degree planes (through the nine-faced part's edges vs. between them).

Step 10 (28 Dec; scripts/p7_ix_fit4.py, p7ix_corners.py, p7ix_cornerfit2.py, p7ix_cornerfit3.py): corner by corner.
Goldberg's corners were read from all three views of Fig. 9 (+-5 px) and matched across views (top x = front x, side position
= top y, front height = side height): 13 corners, consistent in all three views. They are the corners of our third, one for
one: the top view fits within 7 px at every corner. Findings: (a) the side view draws the vertical edge along the cutting axis
(apex to the hexagon's centre), the front view omits it (a drafting omission: an edge of the solid, neither drawn nor dashed);
(b) drawing only visible edges in the top view changes the area fit by 0.02 px (hidden edges were not the misfit); (c) in the
front view the heights miss by up to 20-25 px at one corner (the lower end of the vertical edge on the right) for every cap
height 0.22-0.40, also with a free vertical scale; rms 10.6 px at c = 1/4, 12.1 px at c = 1/3. So: the solid Goldberg drew
is our third (same corners, same top view), but his front view's heights do not fit an exact 16-I third to drawing accuracy.
FINAL FAIL kept for the drawing match; the identification of the drawn corners with ours is recorded as an observation.
Next: re-read the front corners at 600 dpi from the source scan before any further statement.

Step 11 (28 Dec; scripts/p7_fig6_fit.py, job p7fig6, FINAL FAIL kept): Fig. 6 (page 84 at 300 dpi), shared three-view fitter,
exact cells of p7_honeycomb.py, control = rhombic dodecahedron (12-IV panel: pencil cube). MATCH: 12-II 1.90 px (control 7.40;
rectangle 1 : 0.526, half-height 0.247, rises 0.387 and 0.477: unequal caps, as Goldberg allows), 12-II-0 1.60 px (control 6.63;
1 : 0.521, rises 0.454 and 0.304). Overlays figures/p7-fig6-12II-fit.png, p7-fig6-12II0-fit.png. No match: 12-I 5.76 px (the model
let the pyramid height run free; Goldberg's text fixes it at half the cube side, his family being compression along x = y = z),
12-III 6.28, 12-III-0 6.65 (top views fit; the front views are also turned about their vertical axis), 12-IV 7.16 (drawn down a
3-fold axis and stretched along it, Goldberg's own family; the model stretched along a 4-fold axis). Fit 2 (job p7fig6b) corrects
the three models/views.
Fit 2 (job p7fig6b; models corrected: exact pencil-cube family, RD stretched along x = y = z; the front view may also turn about its
vertical axis): 12-III MATCH 3.13 px (control 9.74; rhomb diagonals 1 : 0.536, half-height 0.225, rises 0.355 and 0.507, ridge point
offset (0.120, 0.100): a little eccentric, as Goldberg allows). Overlay figures/p7-fig6-12III-fit.png. Fit 3 (job p7fig6c; also starts
with the main axis turned 90 and 54.7 degrees): 12-III-0 MATCH 3.78 px (control 7.98) but weak: the overlay sits 10-15 px off in the
top view (figures/p7-fig6-12III0-fit.png); 12-I and 12-IV still at wrong poses (the half-size ranking never kept the right
orientations). Fit 4 (job p7fig6d): poses built directly (pencil axis along the image x axis; RD's stretched 3-fold axis toward the
viewer), only the spin searched.
Fit 5 (job p7fig6e; scripts/p7_fig6_fixed.py, top-view pose fixed as drawn): 12-I MATCH 1.92 px (control 5.22): Goldberg's pencil
cube compressed by 0.929 along x = y = z (his family; 1 = the plain pencil cube), front tilt 1.544 rad: in this view model an
elevation is a tilt near pi/2, so every earlier start (tilt 0-1.1) missed the plain orthographic panels. Overlay figures/p7-fig6-12I-fit.png
(all three views on the lines). 12-IV rerun with tilt starts near pi/2 (fit 6, job p7fig6f); Fig. 7 12-V, 12-V-0, 12-VII likewise
with poses fixed to the cell axes (scripts/p7_fixedpose.py, job p7fig7b; the searched-pose run p7fig7 stopped: 12-V 8.41 px, wrong pose).
Fig. 7 fixed-pose fits (scripts/p7_fixedpose.py): 12-V 4.41 px (control 7.40; over the 4 px bar: no match). Overlay
figures/p7-fig7-12V-fit.png: outline on the lines in all three views; the inner apex (where the four cap faces meet) is drawn nearer
the long parallel side than ours. Our 12-V is Part IV's rebuild with the apex at the trapezoid's circumcentre (equal cap slopes);
Goldberg's honeycomb text says the crossing point "need not be the center". Checked the same day: Part IV's derivation (exact_12v_tiling.py docstring) shows that in his
arrangement (layer 2 at right angles) the caps meet face to face only when layer 2's corners lie over layer 1's circumcentres, so
the apex must be the circumcentre. His top view measured by hand: parallel sides 205 and 95 px at distance 148 px, so c = 1.385,
g = 0.642, c + g = 2.03 (the tiling condition, to drawing accuracy), circumcentre 46 px below the long side; he draws the apex at
about 32 px. So the drawing's apex is about 14 px off the only tiling position in his arrangement: outline exact, one inner point
not (drawing accuracy, like 12-IX's front heights). Not a different member. 12-V-0, 12-VII running.
12-VII (job p7fig7_12VII): 3.08 px (control 6.60), MATCH by the rule but PARTIAL by eye (figures/p7-fig7-12VII-fit.png): top and
front on the lines (parallelogram u = (1, 0), v = (0.305, 0.491), half-height 0.187, rises 0.366 and 0.262); the side view is not
(red sits partly left of his, extra lines): his side view may look along another axis than the model's. Recorded as partial.
12-IX corner fit with Goldberg's 16-I family (scripts/p7ix_cornerfit4.py; 16-I compressed normal to a hexagonal face fills space,
Goldberg 1979 p. 491): compression by lam along each of the four hexagon normals, all else free: lam 1.016, 1.024, 1.001, 0.975,
rms 10.64, 10.76, 10.84, 10.41 px, worst 19-20 px. No member of his family draws as Fig. 9 better than the exact third. The
remainder (about 3% of the drawing, one corner) is drawing accuracy. 12-IX: same corners, same top view, front heights within 3%.
12-V-0 (job p7fig7_12V0): 3.58 px (control 7.34), MATCH by the rule, PARTIAL by eye (figures/p7-fig7-12V0-fit.png): top outline on
the lines, front and side close but not line for line; and the inner apex is drawn about a fifth of the height below the long side,
as in 12-V. The same offset in two separate drawings argues against a slip: 12-V REOPENED (his apex position may belong to another
layer arrangement than Part IV's, which forces the circumcentre). Measure: apex 32 px below the long side in 148 px (0.22 h);
circumcentre 0.31 h, centroid 0.44 h, diagonal crossing 0.68 h: none of these.
Sphere scan (DICTO 28 Dec "cylinders or spheres to rotate"; p7_fig6_fit.py option sphere: 300 Fibonacci directions x 24 spins x 4
tilts x 2 side turns, 12 best refined). Method control 12-II: found with no pose hint at 1.82 px (control 7.81; fit 1 1.90): the scan
finds a true match. 12-VII: 5.95 px (control 10.41), worse than the fixed-pose 3.08 (the scan holds the front-view turn at 0); the
partial 3.08 stands. 12-IV running.
12-IV sphere scan: 5.59 px (control 9.73), no match: top view on the lines (Y-hexagon, RD down a 3-fold axis, stretch 1.27); front
and side not: his front draws straight vertical edges and a straight band where an RD stretched along the 3-fold axis shows a zigzag
middle zone. Either his front view is turned (the scan holds phi = 0; fixed-pose fit 6 frees it, running) or the drawn 12-IV is
not that member. Open.

## Lean plan for the twelve-faced candidate (28 Dec; goes into the Part VII Lean entry)
Every central half of 12-II fills space, for every member and every plane through the centre (the atlas candidate 10020315-1(18),
the half by (3, -3, -2), is one case). Proof from the library (sources/goldberg-revisited-part5-lean): cell12_fillsSpace and
isCompact/convex_cell12 (P4Cell12), the point reflection isoR negI negI_ortho 0 (HexaPrisms), which keeps cell12 (its 18 corners
are closed under negation, as sigZ_cell12's case split) and is an involution; fillsSpace_half (HeptaHalf) with d = 0 and
hswap: inner n (-z) = -inner n z. New module name to check free first (ls on mirror and build host), then full lake build in the
entry's gate. The face structure (10, 7, 7, 5, 5, 5, 4, 3, 3, 3, 3, 3) stays an exact Python fact (newtypes_check.py).
12-IV fit 6 (job p7fig6f): hit its 1 h cap (exit 124) before finishing (24 spins x 8 refinements, model and control); covered by
fit 7 (8 spins), the sphere scan and the swept-RD fits (DICTO's Polyhedral Stretching Theorem #49: RD swept along a 3-fold axis,
20 faces; along a 4-fold axis = Fedorov's elongated dodecahedron, 12 faces, 4 hexagons; judged against the affine stretch's 5.59 px).
Fig. 8 (12-VIII): fixed-pose fit running (job p7fig8; model = truncated octahedron cut through the 4-fold axis, angle free; 20
corners, his row).
12-IV swept-RD fits (28 Dec, sphere scan, control stretched RD 9.73 px): RD swept along a 3-fold axis 6.15 px (sweep 0.67), worse
than the affine stretch (5.59 px); RD swept along a 4-fold axis (Fedorov's elongated dodecahedron) 10.14 px, worse than the
control. Neither is a match (FINAL FAIL both). The sweep's straight belt does not explain the front view; 12-IV stays "no match",
cause open (drawing or a different member). Note: both runs wrote the same overlay file, so only the later overlay survives.

### 12-IV model error found and fixed (28 Dec, from DICTO's "perfect hexagon version" question)
The "RD" of every 12-IV fit and of the controls in p7_fig6_fit.py was cell((1, 0), (0, 1), 0, 1, 1): the equal honeycomb cell, corners
(+-1, +-1, 0) and (0, 0, +-2), which is the rhombic dodecahedron squashed across its 4-fold axis by 1/sqrt 2 (true corners (+-sqrt 2,
+-sqrt 2, 0) in that frame). On it (1, 1, 1) is not a 3-fold axis (heights 4/6/4 corners), so the "stretch along a 3-fold axis" and
the "3-fold sweep" (20 faces) were not what they said. Superseded, not evidence: 12-IV fits 1 to 7, the 5.59 px sphere scan, both
sweep fits. The MATCH verdicts of other panels stand (the RD was only their comparator; read those control scores as "squashed RD").
Fixed: RDV = corners (+-1, +-1, +-1) and permutations of (+-2, 0, 0) (heights on (1, 1, 1): +-0.577, 1.155, 1.732). Checked on the
host: true RD 14 corners, 12 quadrilaterals; RDhex = true RD swept along its 3-fold axis = DICTO's "perfect hexagon version": a
regular hexagonal prism with three-rhomb caps, 14 corners, 12 quadrilaterals (the sweep only lengthens the six edges parallel to the
axis), his row exactly; RDsweep4 = Fedorov's elongated dodecahedron (4 hexagons, 8 rhombi). Running (sphere scan, own folders so the
overlays do not overwrite): p7rdtrue, p7rdhex, p7rdsw4, and p7trd_12IV (twisted RD = hcp Voronoi cell, built exactly; DICTO's
"rotated or twisted" question). Fit 7 stopped (squashed model).
Camera fit 12-V-0 (job p7cam_12V0; oblique shear per view + perspective, 7 extra terms): 3.60 px against 3.64 px orthographic at the same poses (gain 0.04 px). No gain: the drawing is a plain orthographic projection, and the camera does not explain the apex offset (margin rule: not adopted).
12-IV twisted RD (job p7trd_12IV, hcp Voronoi cell exact, stretch 1.38): 5.15 px (control 9.73), no match: front and side come near, but the fitted top view runs far below the drawn hexagon (overlay ov_trd_12-IV.png). Waiting: true RD, RDhex (DICTO's perfect hexagon version), true elongated dodecahedron.
Camera fit 12-V (job p7cam_12V): 3.29 px against 3.82 px orthographic. Margin rule: NOT adopted. The two drawings of one figure need one camera, but the fitted shears disagree (12-V: 0.03, -0.07, 0.10, -0.01, 0.18, -0.06; 12-V-0: 0.00, 0.02, -0.07, -0.18, 0.11, -0.38), and 12-V-0 gains nothing (0.04 px); the gain is 7 free terms absorbing local misfit, not a projection. Fig. 7 is orthographic; the apex offset stays (layer-arrangement check next, followups 28 Dec).
12-IV corrected fits (28 Dec, sphere scan, control 9.73 px), none a match: true RD stretched along its 3-fold axis 5.05 px (factor
0.78, a compression: DICTO's question answered on the true solid); RDhex (DICTO's perfect hexagon version, sweep 1.61) 7.51 px; true
elongated dodecahedron 7.51 px (sweep 0.23); twisted RD 5.15 px. Overlays: the run folders linked the old overlay file, so all three
wrote through one link; scores stand, pictures lost (rerender when a candidate is worth seeing; link only the page image next time).
12-IV verdict now: none of RD (true), its 3-fold stretch or compression, the 3-fold and 4-fold sweeps or the twisted RD fits all three
views; the top view (three rhombi about a 3-fold axis) fits the true RD; the front view does not. Open: a drawing inaccuracy in the
front/side views, or a member we have not built. No further freedom added (margin rule).
Fig. 8 fit 1 (job p7fig8): 18.48 px (control 22.97): front and side views on the lines, top view mirror-reversed (figures/p7-fig8-12VIII-fit1-mirror.png). Cause: the half of the truncated octahedron at a general angle is chiral and the fit allowed one sign of the angle only. Refit with both mirror forms running (p7fig8b).

### View-frame error found and fixed (28 Dec, from the Fig. 8 mirror top view)
p7_views.views() (and p7_ix_fit3/4) built the front frame F = [x, sin e y + cos e z, cos e y - sin e z]: determinant -1 for every e.
Projected positions were right, but the depth row had the wrong sign, so front and side views drew the faces seen from BEHIND
(mirror visibility) while the top view was correct. Symmetric solids could hide this by another pose; a chiral or lopsided solid
cannot fit all three views at once (12-VIII: front and side on the lines, top mirror-reversed, both mirror forms tried). Fixed: depth
row = x cross (image down); checked det R = det F = det S = +1 on random poses. Every Part VII drawing verdict that used views()
is reopened until rerun: 12-IV (all), 12-V and 12-V-0 apex offset, 12-VII side, 12-VIII, 12-IX fit3/4, and Fig. 6 (to confirm the
matches). Reruns running: p7v8 (12-VIII), p7v7 (12-V, 12-V-0, 12-VII), p7v4rd / p7v4hex / p7v4trd (12-IV). The corner fits of 12-IX
(cornerfit) use projected positions only and are not affected. Parts V and VI fit each view separately (p5/p6_drawfit): no
cross-view mismatch possible; their single-view frame checked from the code: screen right x screen up = d (toward the viewer), visible n.d > 0: proper, not mirrored; Parts V and VI stand.
12-IV after the frame fix (sphere scan, control 9.79 px): true RD 5.58 px (stretch 0.90; top on the lines, front too short for
the bottom band); RDhex (DICTO's perfect hexagon version) 6.85 px (sweep 2.60; top almost exactly on the lines, front outline on
the lines, side view left in a wrong minimum); twisted RD 7.24 px. The sphere scan never starts the tilt near 0 or pi, where a
front seen square to the 3-fold axis lies: refits with the top view locked down the 3-fold axis and fine tilt/turn grids running
(p7ax_hex, p7ax_rd; fewer freedoms, not more).

### 12-IV MATCHED (28 Dec): DICTO's "perfect hexagon version"
Axis-locked fit (p7ax_hex, fixed frame): the true rhombic dodecahedron swept along a 3-fold axis by 0.50 (its zone vectors have
length sqrt 3 = 1.73; one zone lengthened to about 2.24): 1.97 px against the control's 9.79 px, all three views line for line
(figures/p7-fig6-12IV-fit.png). Same search, true RD unswept-but-stretched: 7.71 px. Goldberg's own text agrees: "the regular rhombic
dodecahedron is a special case of 12-IV", and "the Bilinski rhombic dodecahedron ... is a special case of 12-II-0 and of 12-IV": his
12-IV is the type, the four-zone dodecahedron (twelve parallelograms, 24 edges, 6 four-valent and 8 three-valent corners), and he drew
a member with one zone longer: a hexagonal prism capped by three rhombi at each end, edges parallel to the long zone vertical in the
front view (the "straight vertical edges and band" that no stretch of the RD could give). Space-filling: a Minkowski sum of four
segments, no three coplanar, is a parallelohedron (Fedorov); it is the Kaleidohedra engine's four-zone cell (kaleido-lattice.js,
cellFillsSpace). The value 2.24 is a drawing measurement only (close to sqrt 5; no claim). Credit: the model is DICTO's suggestion.
Earlier 12-IV verdicts (all "no match") superseded: wrong solid (squashed RD), mirror view frame, and starts that never reached the
pose. The README's "Control 12-IV (RD)" for other panels means the squashed RD.
Fig. 8 after the frame fix (p7v8): 18.50 px (control 21.36), unchanged: front and side on the lines, top flipped top-to-bottom, both mirror forms allowed. Hypothesis: Goldberg's upper view is the view from BELOW (first-angle layout), which symmetric solids cannot reveal. Test running: BELOW=1 (top frame turned 180 deg about its horizontal axis), job p7v8below. If it matches, every lopsided panel (12-V, 12-V-0, 12-VII, 12-IX) is refitted the same way.
Fig. 7 after the frame fix (p7v7): 12-V 3.50 px (was 4.41; control 7.38), 12-V-0 3.61 px (control 7.78), 12-VII 3.11 px (control 7.65). By eye unchanged in substance: 12-V still draws the apex nearer the long side than the model (top view), 12-VII's side view still off (top and front on the lines). Verdicts stay partial; the view-from-below test (Fig. 8) is next for these lopsided panels.

First- or third-angle: which fits can it touch? (28 Dec, DICTO: "did any other past jobs fail due to first angle view mismatch";
scripts/p7_centre.py, dbb job p7centre, FINAL ok, controls cube yes / tetrahedron no). For a solid with a centre of symmetry the
view from below is the view from above turned a half turn, which every fitter already tries, so the drawing convention cannot change
its fit. Centrally symmetric at every start: 12-I, 12-II, 12-II-0, 12-IV (and RDhex, the matched member), 12-VII. Not centrally
symmetric: 12-V, 12-V-0, 12-VIII, TRD; 12-III and 12-III-0 only when their offset parameters are non-zero (they are symmetric at
offset 0). 12-IX (a third of 16-I) has no centre. So: the 12-IV and 12-I matches stand under either convention; 12-VII's side-view
misfit is NOT explained by the convention; the candidates are 12-V, 12-V-0, 12-VIII, 12-IX (whose cross-view corner pairing assumed
the side view seen from the right) and 12-III/12-III-0 if their fitted offsets are non-zero. Earlier Parts: almost all single views;
13-I (Part V) was settled by exact face rows, not views. Refits with BELOW=1 follow the 12-VIII test (p7v8below3).

12-VIII, the view-from-below test (dbb job p7v8below3, FINAL FAIL kept): with the upper view read as seen from below (BELOW=1),
12-VIII scores 20.31 px against the RD control's 18.34 px: worse than the from-above reading (18.50 px). The first-angle hypothesis
FAILS on the panel that suggested it; it is not used for the other panels. The overlay shows the real misfit: Goldberg's top view is
the WHOLE octagon outline with the cut as a diagonal line, our model's top view a half-octagon (the cut plane seen edge-on).

12-VIII, which axis (scripts/p7_viii_axes.py, host, FINAL ok): Goldberg (1981): "a plane cut through an axis of the 14-faced
truncated octahedron"; his row, faces by sides 8,7,6,5,4,3 = 1,0,4,1,5,1, 30 edges (column order checked on 12-VII and 12-VII-0,
whose printed edge counts it reproduces). Planes through the centre containing the 4-fold axis give exactly his row at 426 of 720
angles; through a 3-fold or a 2-fold axis never. So 12-VIII is the half by a plane through a 4-fold axis, as modelled. The misfit was in
the poses: the fixed-pose starts stand the cell's z-axis upright, and the cut plane contained z, so the top view could only ever be
a half-octagon. Goldberg stands a 4-fold axis NOT in the cut plane upright. Refit with VIII_UP=x (plane through the x-axis): pilot
p7v8xpilot running.

## Lean entry draft (28 Dec)
Folder goldberg-revisited-part7-lean on the build host (library = Part IV entry with the unpushed 8-XXX commit, plus Part VI's
P6Bee0.lean copied unchanged). 15 theorems, every one compiled file by file, no sorry, axioms propext/Classical.choice/Quot.sound;
full lake build and comparator not yet run. Proved for every member of the stated families: honeycomb cells over every
parallelogram with centred caps (equal caps H >= 0, so the -0 forms, and every linear image; unequal caps H > 0), every central
half of the equal-caps cells; 12-IV as drawn (RD with one zone lengthened by any lam > 0) and as the type (every zonotope of
g1, g2, g3, a g1 + b g2 + c g3, a, b, c > 0: translation tiling by 2(e_i + w), new proof P7Zono); 12-V equal caps; 12-VI and
12-VI-0 with every linear image; 12-VIII every plane through the 4-fold axis; 12-IX every wedge at 120 deg about the 3-fold axis.
Not reached: eccentric cap crossings, -0 forms with unequal caps, 12-V unequal caps and 12-V-0, 12-X/12-X-0 (mirrored-layer
pinwheel tiling + grouping lemma + union-hull certificate needed), 12-I not taken up; face counts and drawing identification
stay exact Python facts.

## Fitter recovery test (28 Dec): can the fitter find a drawing whose answer is known?

`scripts/p7_recover.py` draws a model at a random orientation with random shape parameters (Panel6 raster,
800×900, jitter), then fits it blind. Trial 0 of each row is a control whose true pose is one of the starts.
Recovered = under 1.5 px. Job p7rec_fx (seed 11), stopped at its deadline (PARTIAL, by design).

| model | start strategy | control | random orientations recovered |
|---|---|---|---|
| 12-VIII | fixed poses | 0.00 px | 0 of 3 (8.6, 17.0, 6.6 px) |
| 12-VIII | standard starts | 0.00 px | 1 of 3 (0.41; 16.2, 14.2 px) |
| RDhex (12-IV) | fixed poses | 0.00 px | 0 of 3 (4.1, 9.1, 6.7 px) |
| RDhex (12-IV) | standard starts | 0.00 px | 0 of 3 (4.2, 20.2, 11.0 px) |
| 12-V | fixed poses | 0.00 px | 0 of 3 (14.2, 20.0, 23.3 px) |
| 12-V | standard starts | 0.00 px | 0 of 3 (19.7, 21.7, 17.9 px) |
| 12-VII | fixed poses | 0.00 px | 0 of 3 (16.5, 13.8, 17.1 px) |
| 12-VII | standard starts | 0.00 px | 0 of 3 (15.0, 10.1, 16.6 px) |
| 12-I | fixed poses | 0.00 px | 0 of 1 (13.4 px) |

Every control was recovered exactly, so the test itself works. At an unknown orientation the fixed-pose and
standard starts find the true solid 1 time in 25. **Consequence:** a Part VII "no match" reached with these
strategies is no evidence against Goldberg's solid; it shows only that the orientation was not found. The
verdicts for 12-V, 12-V-0, 12-VII, 12-VIII, 12-IX, 12-III and 12-III-0 are reopened as UNDECIDED (not
failed). The matches stand: their overlays agree line for line, which a wrong solid cannot do. Refits will
solve the pose from Goldberg's corners paired across his three views (the method that worked for 12-IX),
not from blind starts.

All-orientation search (sphere strategy, job p7rec_sph, seed 13, p7_recover_v2.py):

| model | control | random orientations recovered |
|---|---|---|
| 12-VIII | 0.00 px | 0 of 2 (4.0, 5.1 px) |
| RDhex (12-IV) | 0.00 px | 0 of 2 (3.7, 5.6 px) |
| 12-V | 0.00 px | 0 of 2 (5.8, 1.7 px) |

No random drawing is recovered, but every miss is 1.7 to 5.8 px against 4 to 23 px for the other two
strategies: the sphere search reaches the right neighbourhood and its final refinement stops short. So no
strategy we have recovers an unknown orientation (1 of 31 in all); the verdicts above stay UNDECIDED.

## Corner pose solver (28 Dec): the pose read from the drawing, not from lucky starts (scripts/p7_cornerpose.py)

The 12-IX method made general. (1) Corners: skeleton of the ink, traced between junctions, each stretch simplified to a polyline,
so every drawn corner (junction or bend) is a point and every drawn edge a link (near corners merged; at a crossing of two views'
lines the line is followed straight through). On synthetic panels every seen model corner lies within 6 px of a found corner
(median 1.5 px). (2) A drawn corner with two linked corners, paired with a model corner and two of its edge neighbours, fixes a
scaled orthographic view in closed form (two answers, the mirror pair), tried as the top, the front and the side view. (3) The
views' known relation (front = top tilted by e with the same x; side = front turned by psi with the same y) leaves one angle per
further view: grid search, the offset by voting over corners that share the known coordinate; each drawn corner may be claimed by
one view only (without this rule the best "pose" laid two views on one drawing). (4) Starts ranked by corners matched, then by the
fitter's half-size chamfer; least squares on corner distances moves shape and pose together; the best shapes go round again; then
p7_views.fit (Powell on the full-size chamfer) as before. Recovery threshold unchanged (1.5 px); no parameter added to the model. Corner stage about 7 s per shape on the host.

Recovery test: p7_recover.py strategy `corners` (same trials, controls, SUMMARY/FINAL; DRAWN:FITTED pairs are wrong-model trials
that must stay at or above 1.5 px). Pilots on the host, 28 Dec (each line one trial; pilots used KEEP=2):

| model | shape parameters | control | random drawings |
|---|---|---|---|
| 12-VIII | 1 | 0.00 px | 2 of 2 reached 0.46 and 0.57 px (refinement cut by the 5-min pilot cap before the TRIAL line) |
| RDhex (12-IV) | 1 | 0.00 px | 3 of 4 (0.53, 0.81, 0.12; one miss 8.5 px in the first version, recovered 0.81 after the least squares step) |
| 12-V | 5 | 0.00 px (corner solver alone 0.36 px) | 0 of 4 (21-28 px) |
| 12-VII | 5 | not run | 0 of 4 (9.4-22 px) |
| wrong model: 12-VIII drawing, RDhex fitted | | | best start 11.9 px, first refinement 17.2 px (pilot cap reached before the TRIAL line) |
| wrong model: RDhex drawing, 12-VIII fitted | | | best start 12.9 px at half size (pilot cap reached during refinement) |

Reading: with the true shape the corner solver finds the pose of every drawing tried (12-V: 0.67 px at half size, before any
refinement); for one-parameter models it recovers random drawings that the blind strategies missed (they recovered 1 of 31). For
the five-parameter models 12-V and 12-VII it does NOT: when the shape starts are far from the drawn shape, no pose hypothesis
matches more than about half the corners, and neither the corner least squares, three shape rounds, nor 24 extra shape starts
from a fixed Halton design (best start 14 px) close the gap. Obstacle named: the shape search for five-parameter models. A
"no match" for 12-V, 12-V-0 or 12-VII therefore stays UNDECIDED. Next step for them: reconstruct the drawn corners in 3D from
the views (top x = front x, front height = side height, as read by hand for 12-IX) and fit the shape to the 3D corners.
Also found: the synthetic panels of p7_recover.py (scale W/6, model up to 5.6 units across) overlap and run off the 800 x 900
panel, unlike Goldberg's separated views; kept as they are so that the strategies stay comparable.

## 3D corner method (28 Dec): the drawn solid read in 3D first (scripts/p7_corner3d.py, strategy `c3d`)

The corner pose solver failed on 12-V and 12-VII because it pairs drawn corners with a START shape. This method does what was done by
hand for 12-IX and lets the shape in only through an affine relaxation. (1) Corners and links as in p7_cornerpose. (2) For a corner
drawn in all three views the views' relation gives one exact linear equation, cos e cos psi xt - sin psi yt + sin e sin psi yf -
cos e xs + K = 0; voting over all candidate triples (top x = front x, front y = side y, within 4 px) on a 1-degree grid finds e, psi
and K; the triples it accepts (one-to-one, each corner in one view only) are 3D corners. Hidden, merged or line-end corners are not
forced into triples; every other drawn corner stays a single-view corner of its view. (3) Correspondence: four 3D corners spanning a
tetrahedron are paired with every ordered 4-tuple of model corners; each pairing fixes an affine map of a shape start, which predicts
every model corner in every view and is scored by the drawn corners it explains (tetrahedra drawn at random, fixed seed: one false
triple spoils every tetrahedron containing it). (4) The best maps are ranked by a linear least-squares fit (affine shape, exact views'
relation) and then fitted with the model itself (shape, rotation, scale, offsets, e, psi) on the paired corners; (5) the starts go
to the same p7_views.fit refinement. No model parameter added; recovery threshold 1.5 px as before.

Test drawings: the old synthetic layout (scale W/6, views overlapping and running off the panel; Step "Corner pose solver") leaves
most corners off the page (12-V seed 31: 6 of 18 corners in all three views), so no 3D reading is possible there and Goldberg's
panels never look like that. `LAYOUT=sep` in p7_recover.py draws the three views apart and wholly inside the 800 x 900 panel, as in
Goldberg's figures (scale from the views' extents, random gaps); default unchanged, so earlier rows stay comparable.

Pilots on the host, 28 Dec, LAYOUT=sep, 5-minute cap each (KEEP=2 unless noted; each line one trial):

| row | result |
|---|---|
| 12-V seed 31 | recovered 0.20 px (3D start 0.52 px at half size) |
| 12-V seed 32 | recovered 1.22 px (3D start 1.12 px; refinement stopped 5 degrees off in tilt: a narrow pass) |
| 12-VII seed 31 | recovered 0.20 px (shape found equal to the truth) |
| 12-VII seed 32 (KEEP=1) | MISS 2.17 px: right view and corners (3D start 1.37 px), but the one refined start traded height against top rise; the second start (1.69 px) brackets the truth from the other side and is refined only in a full run (KEEP=4) |
| control 12-V (KEEP=1) | 0.00 px OK; the 3D method alone 17.8 px, because control drawings use the old overlapping layout |
| wrong model 12-V drawing, 12-VII fitted (KEEP=1) | 8.08 px REJECTED |
| wrong model 12-VII drawing, 12-V fitted (KEEP=1) | 9.91 px REJECTED |

Before two fixes the 12-V seed 32 and 12-VII seed 32 trials missed (13.5 and 7.0 px): false triples in the chosen tetrahedron (fix:
random tetrahedra, triple corners scored as single corners) and the true views' hypothesis ranked second by one triple (fix: the best
two hypotheses kept, C3_NH=2). Recovered shapes may be another description of the same solid (cell turned over: T and B, k and k'
exchanged; 12-VII: the parallelogram's other side taken as u): for the seed-31 recoveries the sorted corner distances agree with the
truth's after scaling to 0.5 % (12-V) and 1.2 % (12-VII) of the largest. Reading: the obstacle named in the previous section (shape
search for five-parameter models) is removed in these pilots: 4 of 5 random drawings recovered, both wrong models rejected, control
passes. No claim until the full runs; trials with e near pi/2 (front view almost the top view) carry little depth in the triples and
are expected to be the hard cases.

### Three-view corner recovery (job p7rec_cn1, 28 Dec, seed 51, 6 trials per row): FINAL ok
| row | result |
|---|---|
| 12-VIII corners | control 0.00 px; random poses 6 of 6 (0.01-0.43 px) |
| RDhex corners | control 0.00 px; random poses 6 of 6 (0.15-0.93 px) |
| RDhex drawn, 12-VIII fitted | rejected 6 of 6 (15.1-19.7 px) |
| 12-VIII drawn, RDhex fitted | rejected 6 of 6 (17.0-29.5 px) |
The corner method is cleared for the one-parameter cells; real refit of 12-VIII (VIII_UP=x) and 12-IV next (script being written).

### Real panels with the corner method: pilots (28 Dec; scripts/p7_realcorner.py)
Panels cut as in p7_fig6_fit.py; the Fig. 8 panel reduced to 300 dpi (538 x 616 px, any-ink pooling) like the Fig. 6 panels
(at 600 dpi the corner stage alone ran past the 5-min pilot cap). Score = fitter's chamfer (px) and % of the drawing's ink extent.
Pilots, 5-min cap each, overlays results/realcorner/pilot-*.png (drawing grey, model red). Pilot settings: KEEP=1; the 12-VIII and
wrong-model rows also CP_NREF=2, CP_ROUNDS=1 (the full run uses the recovery test's settings: KEEP=4, CP defaults).

| panel : model | pilot settings | score |
|---|---|---|
| 12-I : 12-I (positive control; earlier fixed-pose fit 1.92 px) | KEEP=1 | 1.82 px (0.44 %) |
| 12-IV : RDhex | KEEP=1 | 2.02 px (0.36 %), sweep 0.497 |
| 12-VIII : 12-VIII, VIII_UP=x | reduced | 5.97 px (1.15 %) |
| 12-VIII : 12-VIII, default axis | reduced | 5.95 px (1.14 %), same pose and shape as VIII_UP=x |
| 12-VIII : RDhex (wrong model) | reduced | 10.18 px (1.95 %) |
| 12-IV : 12-VIII, VIII_UP=x (wrong model) | reduced | 12.47 px (2.24 %) |

Pilot numbers only; full run pending (no verdict). With free orientation the two 12-VIII axis options are the same solid turned, so
they can differ only through the search.

## Real-panel corner refit, full run (p7realc1, 28 Dec 2026)

Same settings as the corner recovery test (KEEP=4). All six rows ran; overlays in results/realcorner/rc_*.png (grey = Goldberg's drawing, red = fitted model).

| Panel : model | Fit | Share of drawing | By eye |
|---|---|---|---|
| 12-I : 12-I (positive control) | 1.82 px | 0.44 % | line for line |
| 12-IV : RDhex | 2.00 px | 0.36 % | all three views on the lines, including the band in the front view |
| 12-VIII : 12-VIII (axis x) | 5.97 px | 1.15 % | front and side views on the lines; top view off |
| 12-VIII : 12-VIII (axis z) | 5.83 px | 1.12 % | same pose as axis x |
| 12-VIII : RDhex (wrong model) | 10.46 px | 2.01 % | off |
| 12-IV : 12-VIII (wrong model) | 9.38 px | 1.68 % | off |

Verdicts (drawing first, by eye and score, the control as yardstick):
- 12-IV: MATCHED. Fit 2.00 px against the control's 1.82 px; the wrong model is 7.38 px worse.
- 12-VIII: front and side views MATCHED; top view NOT MATCHED. Goldberg's top view shows a long line across the face and an outline the model's top view does not have. Open: whether his top view is drawn from a different direction, or the model differs there. No claim beyond the two matched views.
- The 1.5 px recovery threshold is not met even by the positive control on real panels (pen width and scan); real panels are judged against the control, not the synthetic threshold.

## 3D corner recovery, full run (p7rec_c3d1, 28-29 Dec 2026)

LAYOUT=sep, KEEP=4, six random poses per row. FINAL ok.

| Row | Result |
|---|---|
| 12-V (five shape parameters) | control 0.00 px; random poses recovered 4 of 6 (0.28-0.40 px; misses 7.25, 12.29 px) |
| 12-VII (five shape parameters) | control 0.00 px; random poses recovered 5 of 6 (0.10-0.32 px; miss 5.85 px) |
| 12-V drawing, 12-VII model (wrong) | rejected 6 of 6 (2.64-6.30 px) |
| 12-VII drawing, 12-V model (wrong) | rejected 6 of 6 (4.82-10.84 px) |

Reading: no wrong model ever passed, so a match on a real panel is evidence; misses happen (3 of 12), so a failed fit alone is not evidence of mismatch (stays UNDECIDED unless repeated from fresh starts). Before the real refit: confirm Goldberg's 12-V and 12-VII panels show the three views apart (LAYOUT=sep).

## Real-panel 3D corner refit of 12-V and 12-VII: pilots (29 Dec; scripts/p7_realc3d.py), full run pending
Panels cut as in p7_fig6_fit.py (Fig. 7, p7-07.png, K = 2.083; identical to box7_12-V.png and box7_12-VII.png; no ink on the cut
edges). Fresh start i: views' hypotheses of ranks 2i+1, 2i+2 (and mirrors), tetrahedra seed i, Halton shape starts scrambled with seed
i; start 0 = the recovery test's c3d. Pilot settings: KEEP=1, one start per pilot, 5-min cap (the full run uses KEEP=4). Overlays
results/realc3d/pilot-rc3_PANEL_MODEL_sN.png (drawing grey, model red).

| panel : model | start | score | time |
|---|---|---|---|
| 12-V : 12-V | 0 / 1 / 2 / 3 | 10.68 / 10.67 / 8.55 / 3.49 px (2.54 / 2.53 / 2.03 / 0.83 %) | 265 / 194 / 197 / 167 s |
| 12-VII : 12-VII | 0 / 1 / 2 / 3 | 9.44 / 10.16 / 11.48 / 8.81 px (2.48 / 2.67 / 3.01 / 2.31 %) | 107 / 113 / 105 / 124 s |
| 12-V : 12-VII (wrong model) | 1 | 12.02 px (2.86 %) | 115 s |
| 12-VII : 12-V (wrong model) | 1 | 11.49 px (3.02 %) | 203 s |
| 12-I : 12-I (positive control, corner path) | - | 1.82 px (0.44 %) | 83 s |

Views' vote on the real panels (all starts): 12-V 57 corners, 437 candidate triples, best hypotheses 11, 10, 10, 9 ... accepted
triples; 12-VII 53 corners, 300 triples, 10, 10, 9, 9 .... Numbers only; full run pending.

## Real-panel 3D corner fit, full run (p7realc3d1, 29 Dec 2026)

Six fresh starts per row (hypothesis ranks cycled, same for wrong models), KEEP=4. FINAL FAIL: the 12-VII wrong-model control was not worse than its own model.

| Panel : model | Best of 6 | Spread (median) | By eye |
|---|---|---|---|
| 12-V : 12-V | 3.49 px (0.83 %) | 10.51 px | outline on the lines in all three views; inner edges a few px off (top-view kink, side-view upper edges) |
| 12-V : 12-VII (wrong) | 6.71 px (1.59 %) | 9.66 px | |
| 12-VII : 12-VII | 8.81 px (2.31 %) | 9.66 px | pose not found: model nowhere near the drawing |
| 12-VII : 12-V (wrong) | 8.00 px (2.10 %) | 9.09 px | |
| 12-I : 12-I (positive control) | 1.82 px (0.44 %) | | line for line |

Verdicts:
- 12-V: CLOSE, not matched. The own model beats the wrong one by 3.2 px and the outline follows Goldberg's drawing, but at 3.49 px against the control's 1.82 px the inner edges do not sit on his lines. UNDECIDED between a drawing inaccuracy and a fit stuck near the answer.
- 12-VII: no fit found (pose search failed on the real panel; own and wrong models both 8-9 px). UNDECIDED; method obstacle, no evidence about the drawing.
Obstacle on real panels: the vote for the view tilt and turn is weak (11 vs 10 triples), and projection and base lines add ink.

## Projection lines removed from the panels: pilots (29 Dec; scripts/p7_strip.py), full run pending
One input-cleaning step, the same for every panel (controls included), applied before corner extraction and scoring in p7_realc3d.py
and p7_realcorner.py (STRIP=1, the default; STRIP=0 gives the runs before 29 Dec). No model or fit setting changed. Rule (p7_strip.py
docstring): views = closed outlines filled (gaps up to ~6 px bridged) and opened with a 7-px disk; ink more than 10 px from a view
is removed, with the rest of its skeleton branch up to the junction where the line meets a view; ink joined to the panel edge is never
removed (no panel here has ink on its edge). Before/after masks results/strip/mask-PANEL.png (black kept, red removed, blue = kept
corner tips); pilot overlays results/strip/pilot-*.png (drawing after the step grey, model red); lines in results/strip/pilots.log.

| panel | ink removed | corners before / after |
|---|---|---|
| 12-I | 626 of 8822 px | 41 / 33 |
| 12-IV | 997 of 15993 px | 58 / 49 |
| 12-V | 1187 of 10229 px | 57 / 50 |
| 12-VII | 799 of 9520 px | 53 / 46 |
| 12-VIII (Fig. 8 at 300 dpi) | 1794 of 9674 px | 74 / 52 |

On 12-VIII the removed ink also includes the broken octagon outline around the top view (not a projection line; it is not a closed
outline, so the rule removes it like the projection lines). Every edge of the three drawn views is kept on all five panels (masks).

Recovery drawings: on all 26 synthetic drawings of p7rec_c3d1 (seed 61, LAYOUT=sep, both controls included; fits skipped) the step
removes 0 px (results/strip/noop-recovery-drawings.log), so the recovery results stand unchanged with the step on.

Pilots, 5-min cap each, run side by side (times longer than alone). 12-I: KEEP=4 (full setting, one deterministic run). 12-IV: KEEP=1.
12-VIII: KEEP=1, CP_NREF=2, CP_ROUNDS=1. 12-V and 12-VII: KEEP=1, one start per pilot (full run: KEEP=4, six starts). Start numbers
are ranks of the views' hypotheses, which are new after the step, so start i is not the same pose as before. Scores in px.

| panel : model | before (same pilot setting) | with the step |
|---|---|---|
| 12-I : 12-I (positive control) | 1.82 | 0.73 |
| 12-IV : RDhex | 2.02 | 1.13 |
| 12-VIII : 12-VIII, axis x | 5.97 | 1.62 |
| 12-V : 12-V, starts 0 / 1 / 2 / 3 | 10.68 / 10.67 / 8.55 / 3.49 | 1.78 / 13.67 / 15.77 / 13.01 |
| 12-V : 12-VII (wrong), starts 0 / 1 | - / 12.02 | 7.39 / 12.02 |
| 12-VII : 12-VII, starts 0 / 1 / 2 / 3 | 9.44 / 10.16 / 11.48 / 8.81 | 8.43 / 7.65 / 10.07 / 9.22 |
| 12-VII : 12-V (wrong), starts 0 / 1 | - / 11.49 | cut by the 5-min cap / 7.67 |

Numbers only; full run pending (no verdict).

## Stripped corner-path run p7realc2 (29 Dec)

Same corner-path fitter, drawing ink passed through p7_strip.py first (KEEP=4 starts). Overlays in results/strip/full/.

| Fit | Score | Reading |
|---|---|---|
| 12-I own model (positive control) | 0.73 px | matched (earlier 1.82 px unstripped) |
| 12-IV own model (RDhex) | 1.07 px | matched (earlier 2.00 px unstripped) |
| 12-IV against wrong model 12-VIII | 8.06 px | rejected (+6.98 px) |
| 12-VIII own model, x / z | 1.57 / 1.51 px | NOT evidence: the strip step also removes 12-VIII's broken octagon outline |
| 12-VIII against wrong model RDhex | 9.35 px | NOT evidence, same reason |

Verdict: 12-IV matched more tightly on stripped ink, with its wrong-model control failing; 12-VIII stays judged on unstripped ink only (front and side matched, top view open, p7realc1).

## Stripped 3-D corner fit p7realc3d2 (29 Dec)

Corner-path 3-D fitter on stripped ink (KEEP=4, NSTART=6). Overlays in results/strip/c3d2/.
- 12-V own model 1.78 px against wrong model 12-VII 6.93 px (+5.16). Overlay by eye: the outline of all three views lies on Goldberg's ink, but the inner edges do not (top view: the V of inner edges sits lower; side view: the inner ridge lines are displaced). The score is carried by the outline. Verdict: CLOSE, not matched (as p7realc3d1, now tighter).
- 12-VII own 7.65 px against wrong 12-V 7.31 px: wrong NOT worse. UNDECIDED.
- Positive control 12-I 0.73 px.
Job FINAL FAIL on the 12-VII control, correctly. Next for 12-V: the inner edges point at a different member or a different inner construction; fit the inner-edge positions as their own parameters only if one parameter explains all of them (no margin stacking).

## 12-V and 12-VII drawings (29 Dec, Fable)

Purpose: say exactly which inner edges of Fig. 7's 12-V are off, test whether ONE quantity explains all of them (no margin
stacking), and settle 12-VII, whose pose the earlier jobs never found. Scripts: scripts/p7_v_inner.py, p7_v_fig4.py, p7_vii_pose.py
(all reuse p7_fig6_fit.py, p7_views.py, p7_cornerpose.py, p7_strip.py unchanged; same stripped panels, same score, same Powell
refinement). Overlays (drawing grey, model red, twice panel size) and logs: results/inner/. Every run FINAL ok, each under 3 minutes.

**The pose, read from the page.** Both panels are the plain three views: top = plan from above, front = true elevation seen along the
plan's vertical, side = that elevation turned 90 degrees (plan x = front x, front heights = side heights, side width = plan depth,
checked corner by corner). Started there, the text's 12-V gives 1.66 px (p7realc3d2: 1.78) and 12-VII gives 0.80 px.

### 12-V (text's cell: c, T, B, k, k'; apex over the circumcentre, equal slopes)

Misfits of the text's cell on Fig. 7, corner by corner (drawn minus model, panel px; 37 drawn corners, all snapped to extracted ones):

| where | what is off | size |
|---|---|---|
| top view, apex A | drawn nearer the long side C B; the two ridges A D, A F swing with it (84 and 79 degrees to the legs, text 90) | 14 px (9 % of the plan height) |
| side view, top and bottom apex | drawn nearer the long side, as in the top view | 16 px and 22 px |
| side view, ridge point F (top), F (bottom) | drawn lower: the line G F B is almost straight (F 6 px above the corners; model 28 px) | 17 px, 7 px |
| front view, ridge points D, F (top and bottom) | drawn lower (16 px above the corners; model 28 px) | 5 to 9 px |
| side view, E on the long side | drawn higher | 10 px |
| outline corners, all views | on the lines | mean 3.9 px, max 7.9 px |

Inner corners: mean 7.3 px, max 24.7 px, 13 of 21 over 4 px. Two separate things: the APEX PLACE and the RIDGE-POINT HEIGHTS.

One quantity at a time (each family reduces to the text's cell exactly, checked; each started from the refined text cell too):

| model | score | new quantity | inner corners over 4 px | what it leaves |
|---|---|---|---|---|
| text's cell | 1.66 px | - | 13 of 21 (max 24.7) | above |
| + apex place a (apex moved along the axis, faces straight from corner to apex) | 1.27 px | a = +0.207 (15.6 px towards the long side) | 11 of 21 (max 16.1) | top view now on the lines; side-view F 16 px, front D, F 5 to 8 px, bottom apex 10 px |
| + ridge height d (D, F at d of the apex rise, faces flat, both caps) | 1.35 px | d = 0.36 | 8 of 21 (max 21.0) | front D, F on the lines; apex 11 px (top), 13 and 21 px (side), side-view F 11 px |
| + ridge height d, bottom cap 1 - d (the members of that family that tile) | 1.61 px | d = 0.47 | 13 of 21 (max 23.6) | everything |
| wrong model 12-VII | 7.04 px (read pose), 6.93 px (p7realc3d2) | | | |

No single quantity explains all the inner-edge misfits: NOT EXPLAINED, none adopted. The model stays the text's cell.

Why not, from Goldberg's own pages (p7_v_fig4.py, plain arithmetic on corners read off the 300-dpi pages):
- Fig. 4 (p. 82), his lettered drawing of this cell, agrees with the text and with our cell in plan: apex A 3 px (0.9 % of the
  height) from the circumcentre of the drawn trapezoid, |AC| / |AH| = 0.98, ridges 88.5 and 89.4 degrees to the legs, D and F at
  0.50 of the legs; the side view puts the apex at the same depth (0.30). Fig. 7's panel is a smaller redrawing with the apex
  14 px (9.3 %) off, |AC| / |AH| = 0.86: it contradicts his sentence "A is equidistant from B, C, H and G" and his own Fig. 4.
  The apex place a = 0.207 is also not a place the layers allow (the upper layer's corner must sit at the distance g from the
  long side, the circumcentre: lattice argument, Part IV).
- 12-V-0's top view in Fig. 7 is the same plan as 12-V's, corner for corner within about 3 px (by eye at twice size): one
  drawing used twice, not two independent witnesses.
- The ridge points are drawn low in BOTH figures: D, F at 0.34 of the apex rise in Fig. 4 (front and side agree) and 0.30 in
  Fig. 7's front view, against 1/2 for equal slopes. But the drawn faces are then not flat: in Fig. 4, D lies 28 to 43 px (7 to
  11 % of the plan height) off the plane through the other three corners of its own faces C E A D and H J A D; in Fig. 7, 19 to
  23 px by the side view's heights. And Fig. 7's own views disagree: F stands 16 px above the corners in the front view, 6 px in
  the side view. No flat-faced solid projects to these inner lines, so no member and no added quantity can match them.

**Verdict 12-V: CLOSE.** Outline of all three views matched (1.66 px; wrong model 7.04 px); named misfits: apex place (14 to 22 px,
Fig. 7 only; Fig. 4 has it right) and ridge-point heights (5 to 17 px, both figures). Both are in the drawing, shown from his own
text, Fig. 4 and views; neither is explained by a quantity of the solid. Not claimed as matched. Overlays results/inner/
inner_12-V_base.png, _apex.png, _ridge.png, _ridget.png.

### 12-VII (p7_fig6_fit.para: a, B, H, rt, rb; centred)

| fit, read pose | score | corners |
|---|---|---|
| 12-VII own model | 0.80 px | 35 drawn corners, mean 3.9 px, max 13.0 px |
| 12-VII with equal caps rt = rb (Goldberg: "the top and bottom caps must be the same"), one quantity fewer | 0.81 px | mean 3.8 px, max 12.9 px |
| wrong model 12-V on this panel | 5.78 px (read pose), 7.31 px (p7realc3d2) | mean 17.9 px, max 64.6 px |
| pen-width yardstick 12-I | 0.73 px | |

Shape: u = (1, 0), v = (0.274, 0.507), half-height 0.220, rises 0.277 and 0.275 (equal within 1 %); scale 90.9 px. By eye
(results/inner/pose_12-VII_para.png): every drawn edge of the three views has its model edge on it. Named remainder: the slanted
inner line of the top view and the apex in the front view are drawn 6 to 12 px left of the model's centred apex (the side view's
apex is centred); no quantity added for it.

**Verdict 12-VII: MATCHED** (0.80 px, at the pen-width level; wrong model +4.98 px). The UNDECIDED of p7realc3d1 and p7realc3d2 was
our pose search, not the drawing: the 3D corner starts never held the plain pose that a corner-by-corner reading gives at once.

Siblings (one study): no model changed, so Part IV 8-XX and Part VI 10-XX (children of 12-V) and the 12-II / 12-III / 12-VII-0 cells
stand as they were. 12-V-0 not refitted here (same plan as 12-V; same reading expected, not claimed).

## REMAINING DRAWINGS BY THE PLAIN THREE VIEWS (30 Dec)

Purpose: refit every Part VII drawing still UNDECIDED (draft status box item 1, README above: 12-III, 12-III-0, 12-V-0, 12-VII-0,
12-VIII, 12-IX, 12-X, 12-X-0) with the pose read from the page as on 29 Dec: top = plan, front = true elevation seen along the
plan's vertical, side = that elevation turned 90 degrees. Script scripts/p7_remaining.py (reuses p7_fig6_fit.py, p7_views.py,
p7_strip.py, p7_honeycomb.py unchanged; same Panel6 score, same start rule as p7_vii_pose.py: main axis upright, spins about it,
both side senses, also upside down; Powell twice on the best 6 starts). Pages rendered at 300 dpi from the source PDF (pages 84 and
85 identical to the earlier p6-06 / p7-07). Every host call under 110 s, the row's state carried to the next call. Overlays (grey =
drawing, red = model, light blue = ink removed as projection lines; twice panel size) and logs: results/inner/rem_PANEL_MODEL.png / .log.
Method check: 12-VII rerun with this script gives 0.80 px (29 Dec: 0.80 px). Fixed rule: matched <= 1.5 px and >= 1.5 px better than
the control, line for line; close <= 2.5 px and >= 0.5 px better, outline on his lines; otherwise not matched. Pen-width yardstick
12-I 0.73 px. No quantity added to any model; every control is a solid never congruent to the own model.

Input: the strip step (p7_strip.py) on Figs. 6, 7 and 11 (masks checked by eye: only the projection lines go). On Figs. 8 and 9 it
removed drawn edges of the solid on these crops (12-VIII: the two edges at the left corner of the front view; 12-IX: the lower half
of the top view), because the projection line runs into a view corner without a junction. There it is not used: the two projection
lines of each figure are erased along segments read from gridded panels (ink within 4 px, the last 6 px at each end kept), page 86
read at 600 dpi and pooled to 300 dpi as in p7_realcorner.py, view boxes read by hand. Goldberg draws the PARENT's outline with the
part (Fig. 8 top view: the whole truncated octahedron, the removed half broken; Fig. 9 top and side views: 16-I, the rest broken or
dashed), so on these two panels the model draws the parent's outline too (fixed by the model: truncated octahedron; 16-I with the
model's own cap c), and so does each control (same parent).

| row | own model (parameters it already had) | own | control (wrong model) | control | margin | verdict |
|---|---|---|---|---|---|---|
| 12-III | rhomb cell: B 0.558, H 0.229, rises 0.535 / 0.309, ridge point offset (-0.080, -0.040) | 0.95 px | 12-V cell | 5.37 px | +4.42 | MATCHED |
| 12-III-0 | rhomb cell, H = 0: B 0.550, rises 0.489 / 0.300, offset (0.041, 0.066) | 0.69 px | 12-V-0 | 4.46 px | +3.77 | MATCHED |
| 12-V-0 | text's trapezoid cell, T = B = 0: c 1.392, k 0.271, k' 0.261 | 2.07 px | 12-VII-0 | 6.89 px | +4.82 | CLOSE |
| 12-VII-0 | parallelogram cell, H = 0: v = (0.254, 0.510), rises 0.270 / 0.305 | 1.08 px | 12-V-0 | 5.37 px | +4.29 | MATCHED |
| 12-VIII | truncated octahedron halved through the upright 4-fold axis: plane at 0.255 rad (14.6 deg; Step 3 read 14.2 deg) | 1.49 px | half by a plane through a 3-fold axis (another row) | 3.59 px | +2.10 | MATCHED |
| 12-IX | third of 16-I: t 0.575, cap c 0.227 | 3.03 px | 9-VIII third (breakpoint, 9 faces) | 9.41 px | +6.38 | NOT MATCHED |
| 12-X | type-3 prism, bottom cap the mirror image: P = (0.253, 0.238, 0.509), L 0.471, d 0.283 | 3.88 px | RDhex (hexagonal prism, three-rhomb caps) | 9.14 px | +5.26 | NOT MATCHED |
| 12-X-0 | no drawing in the paper (Fig. 11 is 12-X, "the most general case"; Fig. 10 a layer of 12-X; the table on p. 88 has no pictures) | - | - | - | - | NO DRAWING |

Per view (own model): 12-III top 0.80, front 1.20, side 0.75 px; 12-III-0 0.57, 0.90, 0.54; 12-V-0 0.92, 2.30, 3.42; 12-VII-0 0.84,
1.19, 1.27; 12-VIII 0.86, 1.36, 2.39; 12-IX 1.07, 3.97, 2.17; 12-X 0.85, 6.55, 3.35.

Named misfits (overlays looked at, one by one):
- 12-III: every edge of the three views on his lines except the right flank of the front view, drawn 5 to 8 px right of the model
  over its whole length (the drawn front is a little wider on the right than the plan allows), and one upper ridge of the side view
  (5 px). MATCHED.
- 12-III-0: line for line; the bottom corner of the front view drawn about 6 px lower. MATCHED.
- 12-V-0: the plan's outline on the lines; the apex drawn nearer the long side (about 14 px), as in 12-V (the same plan drawn twice,
  29 Dec); front view: inner ridge lines 5 to 11 px off; side view: the inner lines off by up to 21 px (the drawn ridge from the apex
  runs to another place), lower outline 8 to 14 px off. Outline on his lines, inner edges not: CLOSE, as 12-V.
- 12-VII-0: line for line; the plan's upper left corner drawn 6 to 9 px right of the model (his parallelogram less sheared there),
  front lower edges 5 to 8 px. MATCHED. (Step 1 above had read the front as a general parallel projection, 2.7 px: it is the plain
  elevation; see the recheck ledger.)
- 12-VIII: the top view (with the truncated octahedron's outline) and the front view line for line, except the front's top edge
  drawn about 6 px higher; side view: the dashed hidden edges are not drawn by the model (no model draws hidden edges; the dashes lie up to
  53 px from any model edge), and its top edge is about 7 px higher. MATCHED, at 1.49 px against a 1.5 px bar: a narrow pass, with the hand-read
  input cleaning stated above.
- 12-IX: the top view line for line (1.07 px, with the 16-I outline). Front and side views: the apex drawn about 20 px (1.7 % of the
  panel height) higher than the exact third with the fitted cap; the front's lower right corner region (the model shows a short corner edge
  pair there, up to 38 px from any drawn line); the side view's lower right (16-I outline) off by up to 40 px; the dashed hidden
  edges of the front view are not drawn by the model. Same finding as Step 10 (front heights 20 to 25 px off at one corner), now with
  the pose read from the page. NOT MATCHED by the rule. The mirror form of the third was not run: the top view, which fixes the
  hand, is already line for line.
- 12-X: the top view line for line (P = (1/4, 1/4, 1/2) up to labelling, as Step 6 measured); the bottom cap is not: in his front
  view the bottom cap's corners lie 70 to 80 px apart in height where the top cap's lie 130 to 150 px apart, and the side view the
  same. His text on this family (p. 86): "The two end caps of a prism may have the same height, or they may have different heights."
  Our model (p7_x.py) has the mirror-image bottom only. DIAGNOSTIC, NOT a verdict (that would add a quantity to the model as built):
  12-X with the bottom cap's own height gives 1.83 px (top 0.80, front 3.70, side 1.05; top d 0.163, bottom 0.310: the fit turned the
  solid over); every line of all three views is then on his lines except one: the lateral edge at the near corner of the hexagon,
  a visible edge, is not drawn in his front view (a drafting omission, as 12-IX's axis edge, Step 10; it alone costs about 394 px of
  model edge up to 80 px from ink). Control 9.14 px. With the unequal caps adopted, 12-X would be CLOSE (1.83 px, +7.31), held from
  matched only by the omitted edge.

Siblings (one study rule): no model changed, so Part IV 8-XX and Part VI 10-XX (children of 12-V), the honeycomb cells 12-II / 12-III /
12-VII and their -0 forms, the 12-VIII halves (Part IV 8-XVIII, 8-XIX, 8-XXXI; Part VI 10-XVIII, 10-XIX) and the 16-I thirds (Part V
9-VIII; Part IV 7-XXXVI, 8-XXXII) stand as they were. If DICTO adopts unequal caps for 12-X (Goldberg's text): 12-X has no child in
Parts IV or VI (Part VI cites only 12-X-0 as a source); its other connections are Part III's 7-XXIX-1 (four of them make 12-X, Step 8)
and the 12-X layer argument (p7_x_tiling.py), both written for the mirror-image bottom and to be rechecked for unequal caps.

FINAL (conditional on DICTO's read of the overlays): 12-III, 12-III-0, 12-VII-0, 12-VIII MATCHED; 12-V-0 CLOSE; 12-IX NOT MATCHED
(top view matched; front and side heights off); 12-X NOT MATCHED with the model as built (CLOSE at 1.83 px if Goldberg's unequal caps
are adopted, his decision); 12-X-0 NO DRAWING. No row is UNDECIDED any more.

## OLD SIX ROWS UNDER THE FIXED RULE (30 Dec)

Purpose: put the six oldest drawing verdicts of Table 2 (12-I, 12-II, 12-II-0, 12-IV of Fig. 6, p. 84; 12-VI, 12-VI-0 of Fig. 7,
p. 85), accepted on 27-28 Dec "where the overlay agrees line for line" with p7_fig6_fit.py, p7_fig6_fixed.py, p7_vi_fit.py,
p7_fixedpose.py and the axis-locked 12-IV fit, under the one standard of the section above. Script scripts/p7_rescore_old6.py: it
runs p7_remaining.py unchanged (same Panel6 score, same strip step, same starts with the main axis upright, spins, both side senses,
upside down; Powell twice on the best 6 starts; same named-misfit listing) and only adds the six panels (Fig. 6 boxes of
p7_fig6_fit.py; Fig. 7 boxes read from page 85 at 300 dpi), models and controls. Every host call under 110 s (state carried between
calls), new folder on the host. Overlays (grey = drawing, red = model, light blue = ink removed as projection lines; twice panel size)
and logs: results/inner/rescore_PANEL_MODEL.png / .log. Strip counts equal the 29 Dec table (12-I 626 of 8822 px, 12-IV 997 of 15993
px); masks looked at for all six panels: only the projection lines go, every edge of the three views kept.
Method check: 12-VII rerun with p7_remaining.py in the new folder gives 0.80 px (29 and 30 Dec: 0.80 px; rescore_12-VII_para.log).

No compression, stretch or other quantity is added. Parameters per model, all already in the model as built:
- 12-I: Goldberg's pencil cube (cube with square pyramids of height half the side on two opposite faces), NO parameter. His text, p. 79:
  "A compression or an expansion along the direction of the line x = y = z will deform all the cells in the same way. Hence, the
  pencil cube is a member of an infinite family of such space-fillers. See Figures 1 and 6." The family member was run beside it as a
  diagnostic (pencilxc).
- 12-II rectangle cell (B, H, rt, rb), 12-II-0 the same with H = 0 (as 12-III / 12-III-0 in the section above).
- 12-IV: the rhombic dodecahedron with one zone lengthened (RDhex, sweep s; s = 0 the regular one). Goldberg p. 83: "the regular
  rhombic dodecahedron is a special case of 12-IV"; s is the member's own quantity. The regular RD (no parameter) run for reference.
- 12-VI double bee-cell (regular hexagon, L, d; p7_vi_fit.py's solid), 12-VI-0 with d = L.

Controls (never congruent to the own model): 12-I the 12-II rectangle cell (28 edges against 20); 12-II the 12-V cell and 12-II-0 the
12-V-0 cell (as 12-III / 12-III-0); 12-IV the 12-VI bee cell (lateral faces trapezoids, RDhex's parallelograms); 12-VI and 12-VI-0
RDhex (bottom cap half-turned against the bee cell's mirror image; as 12-VIII / 12-X).

| row | own model (parameters it already had) | own | control (wrong model) | control | margin | old verdict | new verdict |
|---|---|---|---|---|---|---|---|
| 12-I | pencil cube, no parameter | 0.79 px | 12-II rectangle cell | 6.32 px | +5.53 | match (1.92 px, compressed 0.929) | MATCHED |
| 12-II | rectangle cell: B 0.512, H 0.248, rises 0.313 / 0.492 | 0.68 px | 12-V cell | 7.34 px | +6.66 | match (1.90 px) | MATCHED |
| 12-II-0 | rectangle cell, H = 0: B 0.516, rises 0.464 / 0.276 | 0.62 px | 12-V-0 | 7.20 px | +6.58 | match (1.60 px) | MATCHED |
| 12-IV | RD with one zone lengthened: sweep 0.503 (zone sqrt 3 = 1.73 to 2.23) | 1.07 px | 12-VI bee cell | 2.75 px | +1.68 | match (1.97 px) | MATCHED |
| 12-VI | bee cell: L 0.651, d 0.482 | 2.33 px | RDhex | 3.31 px | +0.98 | match, top and front (1.22, 2.39 px) | CLOSE |
| 12-VI-0 | reduced bee cell: L = d = 0.483 | 2.61 px | RDhex | 4.12 px | +1.51 | match, top and front (1.44, 2.73 px) | NOT MATCHED |

Per view (own model): 12-I top 0.95, front 0.80, side 0.61 px; 12-II 0.75, 0.65, 0.62; 12-II-0 0.53, 0.61, 0.76; 12-IV 0.79, 1.33,
1.03; 12-VI 0.46, 0.88, 5.20; 12-VI-0 0.34, 2.38, 4.76.

References and diagnostics (no verdict from them):
- 12-I with his family's compression free (p. 79): 0.80 px at lam = 1.024 (a 2.4 % expansion, not the old 0.929 compression); no
  better than the plain cube. The drawn 12-I is the plain pencil cube.
- 12-IV as the regular rhombic dodecahedron (s = 0): 4.47 px (front and side bands not drawn by it). The lengthened zone is in the drawing.
- 12-VI and 12-VI-0 with the third view dropped (drawing and model blanked right of the front view; models vins, vi0ns, RDhexns):
  12-VI 0.40 px (top 0.43, front 0.38; L 0.673, d 0.500) against RDhex 1.82 px, margin +1.42; 12-VI-0 0.40 px (top 0.35, front 0.45;
  L = d = 0.517) against RDhex 2.40 px, margin +2.00. Both overlays line for line in top and front; the front views are seen from
  about 17-19 degrees above (tilt 0.30-0.33 rad), as the 27 Dec fit found. Under the fixed rule with two views these would be CLOSE
  (12-VI: margin under 1.5) and MATCHED (12-VI-0); recorded only, since the standard scores all three views.

Named misfits (overlays looked at, one by one):
- 12-I: line for line in all three views; the plan's lower edge and the front's left pyramid edge drawn up to 5-6 px off. MATCHED.
- 12-II: line for line; one stretch of the plan's middle line 5 px off. MATCHED.
- 12-II-0: line for line; the side view's middle ridge and the plan's middle line up to 6 px off. MATCHED.
- 12-IV: top and side views line for line; front view line for line except its top outline (the upper cap's far edges), drawn about
  8 px higher than the model over 570 px, and the lowest left edge (up to 8 px). MATCHED, margin +1.68 over a 1.5 px bar.
- 12-VI: top and front views line for line (0.46, 0.88 px). The third view is not the side elevation: Goldberg draws it as a pictorial
  view from another direction (the best pose turns it only 23 degrees from the front, and still its left part, about 500 px of model
  edge, lies up to 29 px from his lines). The control fails there alike (5.56 px) and in its bottom cap (front up to 31 px off). CLOSE.
- 12-VI-0: top view line for line (0.34 px); the joint pose tilts the front to suit the pictorial third view, so the front's top apex
  is drawn about 10-12 px higher than the model and the inner crossing lines up to 9 px off (front 2.38 px); third view 4.76 px,
  model edges up to 35 px from his lines. NOT MATCHED by the rule (2.61 px > 2.5).

Why the verdicts of 12-VI and 12-VI-0 change: the 27 Dec fit (p7_vi_fit.py) scored the top and front views only, with the front fitted
separately as the top view tilted, and left the third view out ("not fitted", Table 2 caption). Under the one standard all three
views are scored together in one pose, and Goldberg's third views of these two drawings are pictorial, not the plain side
elevation; no plain-three-view pose reproduces them, for the own model and the control alike. The solids are unchanged and their top
and front views still agree line for line (diagnostic above); what is lost is the claim that the whole drawing matches. 12-I, 12-II,
12-II-0 and 12-IV keep their verdicts at tighter scores (0.62-1.07 px against 1.60-1.97 px), and the compression of 12-I is no longer
used: it was not carrying the match (the free family member is no better).

Siblings (one study rule): no solid changed. 12-VI and 12-VI-0 are parents of Part IV 8-VIII and Part VI 10-XII, 10-XIV, 10-XV, 10-XVI,
10-XVII; neither paper cites a drawing verdict of 12-VI or 12-VI-0 (checked by text search of both paper.html files), so nothing
there changes. In the Part VII draft the 12-VI / 12-VI-0 drawing words (abstract "line for line" list, Table 1 "drawing matches (top,
front)", Table 2 rows and caption, Figure 5 caption, Figure 6 colours) and the 12-I row's compression are DICTO's to apply.

FINAL (conditional on DICTO's read of the overlays): 12-I, 12-II, 12-II-0, 12-IV MATCHED; 12-VI CLOSE; 12-VI-0 NOT MATCHED (top and
front line for line; the pictorial third view is what fails the rule).

## PICTORIAL THIRD VIEWS (30 Dec)

Purpose: Goldberg's third views of 12-VI and 12-VI-0 (Fig. 7, p. 85) are pictorial views from another direction, not side elevations
(section above). Score them as what they are, a parallel projection from their own viewing direction; the viewing direction is pose,
not a quantity of the solid. Script scripts/p7_pictorial.py (execs p7_rescore_old6.py's definitions, hence p7_remaining.py's, unchanged;
same panels, strip step, Panel score, named-misfit listing, overlay colours). New files only, in the host folder of the rescore. Every
host call under 110 s. Overlays and logs: results/inner/pict_PANEL_MODEL.png (grey drawing, red model, light blue removed projection
lines; twice panel size), pict_2angle.log, pict_fairplay.log, pictns.log, pict_roll_diag.log, pict_obl_diag.log.

Method, the same for every own model and every control: (1) top and front views alone (drawing and model blanked right of the front
view; the *ns rows of p7_rescore_old6.py for 12-VI / 12-VI-0, the same stage in p7_pictorial.py ns for 12-V / 12-VII): the solid's
own quantities and the plan / front pose are read there. (2) Those LOCKED; the third view alone fitted as an orthographic view with a
free viewing direction (turn psi about the front's vertical image axis, then tilt eta about the turned view's horizontal axis; the
projected vertical stays vertical), its own scale and its own offset (5 numbers; eta = 0, same scale, same height = the plain side
view). Starts: psi on 24 steps, eta on 13 steps in [-1.2, 1.2]; Powell twice on the best 6. (3) All three views scored together on the
full panel. Method check (p7_pictorial.py check): the third view drawn through the new raster at the plain side pose of each rescore
result gives that result to 0.001 px (12-VI 2.332, 12-VI-0 2.610, 12-VII 0.801, RDhex on 12-VI 3.315 and 12-VI-0 4.123).
Two calls reached the deadline while still scoring starts (before any state is saved; Timeout tracebacks in pict_roll_diag.log and
pictns.log); those rows were simply run again from the beginning in the next call. Every number below is from a complete row (RESULT).

| row | own: locked from top + front | own, 3 views | control (RDhex), 3 views | margin | per view (own) | verdict |
|---|---|---|---|---|---|---|
| 12-VI | bee cell L 0.673, d 0.500 (0.40 px); third view: turn -18.7 deg, tilt 8.4 deg, scale 0.927 of the plan's | 1.88 px | 2.99 px | +1.11 | top 0.43, front 0.38, third 4.63 | CLOSE |
| 12-VI-0 | reduced bee cell L = d = 0.517 (0.40 px); third view: turn -15.9 deg, tilt 6.0 deg, scale 0.895 | 1.44 px | 3.08 px | +1.64 | top 0.35, front 0.45, third 3.61 | CLOSE (score at the matched level; third view not line for line) |

Controls (same freedom, overlays looked at): RDhex on 12-VI, locked from its top + front fit (1.82 px; sweep 0.287), third view
5.26 px, front 3.07 px (bottom cap off); on 12-VI-0 (2.40 px; sweep 0.012) third view 4.60 px, front 4.10 px. Both clearly off in front
and third views.

Named misfits (overlays looked at, one by one):
- 12-VI: top and front line for line. Third view: right and upper outline on his lines; the left part not: model edge with no drawn line
  at mid-height left, 172 px long, up to 32 px off; drawn lines with no model edge at the lower middle (419 px, up to 14 px; the bottom
  rhomb's edges), upper middle (194 px, up to 17 px) and lower left (174 px, up to 18 px). Read on the page (3x crop of page 85, by
  eye): Goldberg does not draw the long lateral edge at the near left corner of this view; without it the region left of the middle
  short edge is one region with six corners, and every face of the double bee-cell has four, so an edge is left out (as 12-X's front
  view, 30 Dec). Also by eye: the drawn third view is 177 px wide with its long lateral edge 127 px, ratio 0.72, while for this solid
  the ratio of long lateral edge (2L) to width across opposite corners (2) is at most L = 0.673 in any orthographic view with upright
  axis: the third view's heights are drawn at least 6 % taller than the top and front views allow. CLOSE (1.88 px, margin +1.11).
- 12-VI-0: top and front line for line. Third view: model edge with no drawn line at mid-height left, 130 px, up to 25 px off; drawn
  lines with no model edge lower middle (243 px, up to 14 px), upper middle (193 px, up to 16 px), lower left (94 px, up to 23 px).
  The same omitted long lateral edge at the near left corner (the region there has four corners: two lateral triangles of the reduced
  cell with their shared edge not drawn). The score 1.44 px with margin +1.64 meets the numbers of MATCHED, but the overlay is not line
  for line in the third view; by the rule (matched needs line for line) and the drawing-first standard (as 12-V at 1.27 to 1.66 px,
  29 Dec) it is CLOSE, not matched.

Diagnostics, no verdict from them (own model and controls alike; README of record only):
- With an image-plane turn of the third view added (ROLL=1; the full orthographic view: direction and its turn on the page): 12-VI 1.54
  px (third 3.44), RDhex 2.90; 12-VI-0 1.24 px (third 2.95), RDhex 2.94. The overlays (pict_12-VI_vir.png, pict_12-VI-0_vi0r.png) put
  the outline on his lines by turning the solid on the page so that its axis is no longer upright, while the inner lines cross his
  (12-VI-0: the model's diagonal where his inner Y is; 12-VI: the lower part off by up to 31 px). His lateral edges are upright on the
  page, so this is not a reading of his drawing. Not adopted.
- Oblique projection along v = F2 + a F0 + b F1 onto the front's picture plane (OBL=1; cavalier / cabinet type): 12-VI 1.98 px (third
  4.95), RDhex 3.06; 12-VI-0 1.50 px (third 3.80), RDhex 3.09. No better than the orthographic view. Not adopted.

Fair-play check (the same freedom on the neighbours whose third views are elevations; same two stages, own and control):
| row | top + front alone (own; control) | 3 views with the pictorial freedom (own; control; margin) | third view found | plain three-view verdict | with the freedom |
|---|---|---|---|---|---|
| 12-V | trap 1.23 px; para (12-VII cell) 8.07 px | 1.64 px; 7.48 px; +5.84 | turn 89.8 deg, tilt -1.9 deg, scale 0.992 | CLOSE (1.66 px, control 7.04; 29 Dec) | CLOSE (1.64 > 1.5; inner lines off as before: overlay pict_12-V_trap.png) |
| 12-VII | para 0.80 px; trap (12-V cell) 4.70 px | 0.91 px; 4.69 px; +3.78 | turn -90.5 deg, tilt 0.0 deg, scale 0.993 | MATCHED (0.80 px, control 5.78) | MATCHED (line for line: pict_12-VII_para.png) |
The freedom finds the plain side elevation again on both and changes neither verdict. Nothing to report against the change.

Siblings (one study rule): no solid and no quantity changed; 12-VI and 12-VI-0 are parents of Part IV 8-VIII and Part VI 10-XII,
10-XIV to 10-XVII, whose papers cite no drawing verdict of them (section above). Figure 6 of the Part VII draft (fig_p7_figs.py
verdict map) shows 12-VI and 12-VI-0 pink, "drawing close".

FINAL (conditional on DICTO's read of the overlays): 12-VI CLOSE (1.88 px, control 2.99); 12-VI-0 CLOSE (1.44 px, control 3.08; matched
by the numbers, not line for line in the pictorial third view). Fair play: 12-V CLOSE and 12-VII MATCHED unchanged.

Final drawing verdicts, all 16 rows (one method, the fixed rule): MATCHED 9 (12-I, 12-II, 12-II-0, 12-III, 12-III-0, 12-IV, 12-VII,
12-VII-0, 12-VIII); CLOSE 4 (12-V, 12-V-0, 12-VI, 12-VI-0); NOT MATCHED 2 (12-IX, 12-X; 12-X's unequal caps held for DICTO); NO
DRAWING 1 (12-X-0).

## Lean v2 branch: local comparator (31 Dec)
Branch v2-twelve-x of the Part VII Lean entry at 459fe6e (12-X and 12-X-0 on the median: union of four fills space for
0 < f <= 1/2, 12-X also for 0 < d < L; face data for 0 < f < 1/2; f = 0 open; 27 compared theorems). Full lake build
(9090 jobs) and the local comparator with all three kernels: job p7v2cmp2, FINAL ok (con-ron accepted 49725
declarations; nanoda and the Lean default kernel accept). The earlier run p7v2cmp1 on 774ddf7 was stopped as superseded.
Main stays e7b10ab (passed the Palomar gate). The Palomar gate for v2 waits on DICTO (it is a version submission).

## Photocopy distortion check (31 Dec, DICTO's question)
Source: one bilevel scan per page at 300 dpi. Measured from typeset text only (Goldberg's drafted rules scatter 4-11 mrad):
turn <= 0.6 mrad on pp. 85-87 (p. 84 header -2.5 mrad; its caption is a separately pasted block at -5.5 mrad), shear <= 3.7 mrad,
no curvature or keystone, x/y scale 1 within +-1.5 % (three-view depth test 1.001 +- 0.015 over 12 panels). Pilot: one fixed map per
page from the text, applied to solid and control alike, scoring unchanged: own fits get worse on pp. 84, 86, 87 and are unchanged on
p. 85 (12-II 0.684 -> 0.753, 12-IV 1.074 -> 1.307, 12-VII 0.801 -> 0.801, 12-VIII 1.493 -> 1.517, 12-X 3.876 -> 4.032); two panels of
one page want opposite corrections, so the remaining misfit is Goldberg's drafting, not copying. No refit. Scripts: scripts/distortion/.
Fragile verdict to tell DICTO: 12-VIII MATCHED at 1.493 px against the 1.5 px bar (margin 0.007 px).

## 12-VI third view as a LEVEL view (31 Dec, DICTO: "the top and bottom point of goldbergs two projections match, our red ones do not")
Goldberg's third view spans the front view's rows exactly, so it looks horizontally. p7_pictorial_level.py fits it that way (shape and
top/front pose locked; tilt 0; front view's vertical scale and height). Own model (double bee-cell) vs control (12-IV form, RDhex):
level (turn, offset) 2.456 vs 3.296 px; skew (+ width scale; DICTO's "perhaps his view is also skewed") 2.092 vs 3.061 (turn −15.7°,
k 0.872); shear (+ vertical shear of receding lines) 2.064 vs 2.983 (shear 0.011, unused). Verdict unchanged: close (rule of 30 Dec).
Turn scan (p7_level_scan.py): broad minimum −10° to −25°; larger turns worse (−30° 2.56, −40° 3.11, −50° 3.83 px with skew).
The left part stays off: Goldberg's vertical left edge with a pointed top is given by no level view of the double bee-cell.
Figure 14 now shows the skew fit (p7_overlay_fine_level.py; replay 0 px differ). Results: results/level/.
