# 13-I from Goldberg's top views (DICTO's idea, 24 Dec 2026)

DICTO: the top views look like the 4D projections in Kaleidohedra; build the first cell(s) and shear the lattice until all sides fit the image.

Source: M. Goldberg, Geometriae Dedicata 8 (1979), pp. 496-497, Figs. 5 (14-VIII), 6 (13-I), 7 (13-I-0); 300 ppi page scans.

Step 1 (done): line junctions of the upper (unhatched) layer, in scan pixels of the figure crops: `junctions.json` (Fig 6: 35, Fig 7: 29). Hatched lower-layer cells are masked (`junc.py`); `junc_fig6.png` shows the result.
Rethink: the earlier attempt (attempt13.py) searched Dirichlet cells and finds 14-VIII but never 13-I; Goldberg builds 13-I as a prism over the type-4 pentagon cut by equally inclined planes through four of the five edges of each pentagonal face, which need not be a Dirichlet cell.
Next: step 2, the cut-prism family (pentagon shape, uncut edge, tilt, height); step 3, the lattice with shear (layer offset); step 4, fit the projected top view to the junctions; then exact values, fill test, Lean.

Step 2a (25 Dec): labelled junctions (`lab6.png`). In the upper layer of Fig. 6 each cell shows an inner pentagon with spokes to the outline: (21, 26, 29, 28, 27), (28, 29, 31, 32, 30), (3, 8, 11, 12, 7), (5, 9, 16, 15, 10), (15, 16, 20, 25, 19). Measured on the scan (degrees; sides in scan pixels): angles about 134 (apex), 90, 113, 113, 90 (the right angles next to the apex), sides about 84 (apex sides), 126 (long sides), 56 (base); the pentagons pair across their base edges (28-29, 15-16), apexes up and down alternately, a p4g-like pattern. Angle sum 540 within 0.2 degrees. Not the Cairo pentagon (120, 120, 90, 120, 90) in top view; whether the inner pentagon is the horizontal truncation face (true shape) or a projection is the next question for the model.

Step 2b (25 Dec): the cell family (`cell_family.py`). P = symmetric type-4 pentagon (apex C, right angles at B and D next
to it, four equal sides s, base EA; apex angle alpha free, Cairo = 120 deg). By symmetry the uncut edge is the base.
Truncating the roof of four equally inclined planes leaves a top face = P with the four cut edges moved in by
delta = t / tan(tilt): same angles, other sides. Fit to the measured inner pentagons of Fig. 6 (apex sides 84.5, long sides
125.8, base 56.6 px; two free numbers, three measurements): alpha = 133.5 deg, delta = 0.312 s, predicted sides 84.5, 125.4,
56.3 px (error 0.7 px). So the inner pentagon is the truncation face, the uncut edge is the base, and Goldberg's pentagon is
not the Cairo pentagon. Not a nice value found yet (base = s would be alpha = 131.41). Next: the outer pentagon (spoke ends)
gives s and the tilt; then the second layer's offset (the shear) from the hatched cells; then exact values and the fill test.

Step 2c (25 Dec): from the two outer corners 22 and 23 alone (as B and D of P), with alpha = 133.5 deg and delta = 0.312 s
from step 2b, the predicted top face lands on the five measured inner corners within 1.1 to 5.0 px (s = 151.2 px; the
drawing is mirrored relative to the model frame). The outer base corners fall on the line of the inner base edge
(y = 548 px), as an uncut base requires. So the prism pentagon of 13-I is fixed in the drawing up to the exact apex angle.

Face count check (25 Dec): the model gives Goldberg's 13 faces: two truncation faces (his two isosceles pentagons; the
measured inner pentagons are symmetric), eight roof faces over the four cut edges at top and bottom (his eight skew
pentagons), the vertical face over the uncut base edge, which runs through both roofs (his one hexagon; it is the face
that becomes a quadrilateral in 13-I-0), and two rhombic strips of the lateral faces (his two rhombs; for 14-VIII four
survive, and the steeper tilt of 13-I removes two). The outer pentagon has the four equal sides of type 4, the inner one
does not (84 : 126), so the roofs slope inward from the prism's edges, as modelled.
The hatched lower-layer outlines (`hatched.json`) are unions of partly hidden cells and do not give single cells; the
centre of the upper hatched pair lies on the mirror line of the central upper cell (x = 580 px against 582), so the
layer shift is along the mirror line. Next (the shear): the roof faces of a lower cell must lie in the planes of the
bottom roof faces of the upper cells, which ties the shift along the mirror line to the gap between layers times
cot(tilt); then the 13-face condition fixes the tilt range, Fig. 7 fixes the tilt of 13-I-0, and the cell is made exact.

Step 3, reasoning so far (25 Dec, before any search):
- With vertical lateral faces over the five edges of P and roofs that slope inward from the top and bottom edges, every
  lateral face stays a full rectangle: no rhombs. So Goldberg's "rhombic parts of four of the lateral faces are retained"
  rules out a plain prism-plus-roofs cell.
- The rhombs appear when the roof plane through one edge also cuts the neighbouring lateral faces: a plane through the
  top edge of e_j that falls on the far side of e_j crosses the lateral face of the neighbouring edge e_i along a slanted
  line from their shared corner; top and bottom planes from both ends then cut the rectangle of e_i to a rhomb-like
  quadrilateral, and with a steeper tilt two such faces vanish (13-I, against four kept in 14-VIII). The face over the
  uncut base keeps its full height in the middle and loses its four corners: a hexagon, as Goldberg says.
- Two layers then fit together only if the roof planes of a lower cell are the bottom roof planes of upper cells, which
  ties the layer shift along the mirror line to the gap between layers times cot(tilt).
Next: a direct search over (tilt, height, truncation height, shift along the mirror line, slope side of the roof
planes), the cell as an intersection of half-spaces (5 lateral, 4 + 4 roof, 2 truncation), its copies under the p4g
group of the type-4 tiling and the layer translation, tested exactly for a tiling (cover and disjoint interiors) and
for Goldberg's face count (2 rhombs, 2 isosceles pentagons, 8 skew pentagons, 1 hexagon, 32 edges); Fig. 7 then picks
13-I-0. Run on the host from my queue.

Step 3a result (25 Dec, `search13.py`): a single cell built from its own planes only (5 lateral planes, optionally moved
out by c; 4 + 4 roof planes through its own top and bottom edges, either slope; two truncations), over a grid of
tilt, height, c, truncation and slope side (1,120 cells), never has Goldberg's formula (13 faces, 32 edges, 21 vertices;
1 hexagon, 10 pentagons, 2 quadrilaterals). The commonest 13-faced results are 13 F 25 E (4 triangles, 8 quadrilaterals,
1 hexagon) and 13 F 29 E.
Why a column model cannot work: if each cell were a vertical column over its pentagon, bounded above and below by roofs,
the interface between layers would have to equal the lower cell's roof over P and the upper cell's inverted roof over the
shifted P' at the same points; two piecewise-linear roofs with different crease lines cannot agree on an open set. So
in 13-I the boundary between layers is not a function over either tiling: the roof planes of one layer must cut the
lateral faces of the next (which is where the rhombs come from), and the cell has to be found together with its
neighbours: the cell bounded by its own lateral and roof planes AND by the roof planes of the overlapping cells of the
next layer (shifted along the mirror line). That joint search is the next step.

Step 3b (25 Dec, `shift13.py`): the p4g tiling of P built by reflection in the base and quarter turns about B and D.
Layer-shift condition: each of the four cut edges e_i of P and an edge of the shifted upper tiling, parallel and on the
opposite side, at the same inward distance w (so one roof plane carries both). Solved for (shift, w) over all edge choices,
apex angle 128..140 deg. Solutions with the shift on the mirror line exist at every angle (e.g. 135 deg: w = 1 - 1/sqrt2
and sqrt2 - 1). Comparison with the drawing: the offset fitted from the inner pentagon, delta(alpha) (0.311 at 133,
0.3165 at 134, error 0.7 px), crosses one shift branch w(alpha) (0.357 at 133, 0.325 at 134) near alpha = 134.2 deg,
where the drawing fit is still within about 1.3 px. HYPOTHESIS ONLY, not shown: the inner pentagon is where the next
layer's cell edges meet the roof (delta = w). Test next: build the two-layer cell at alpha = 134.2 and check Goldberg's
face formula and the fill exactly.

DICTO (25 Dec), reading Figs 6/7: the shaded parts are the second layer showing through (captions: "Two layers of 13-I");
"I would think they interlock like a lattice". Applied to the test: the two layers interlock roof into hollow (each
roof face of one layer lies in a roof plane of the other, the step-3b condition), and the whole stack repeats by
translations: the square lattice of the p4g pentagon tiling plus one layer vector (the shift along the mirror line and
the layer height). Within a layer the cells come in four orientations (quarter turns, and the mirror in the base), so
the repeating block is a group of cells, not one cell. The fill test is therefore: the cell, its p4g images, and their
translates by that 3D lattice; cover and disjoint interiors, exactly. Shaded-region boundaries in Fig 6 = second target.

DICTO (25 Dec): "convex and concave". This CORRECTS the step-3a argument. The interface between layers is one surface z = f(x,y).
Over a lower cell's pentagon P, f is that cell's top, a concave function (the cell is convex); over an upper cell's
pentagon P', f is that cell's bottom, a convex function. On each overlap P ∩ P' f is both, so affine: the interface is
planar on every region of the overlay of the two tilings, with RIDGES (concave creases) along the upper tiling's edges
(they cross lower cells) and VALLEYS (convex creases) along the lower tiling's edges (they cross upper cells). Step 3a
wrongly allowed only roof planes through the cell's own edges; the column model is possible, and the cell's top has one
face per upper cell it overlaps. Goldberg's count fits: 13 = 3 lateral faces (2 rhombs + 1 hexagon; two lateral faces
vanish) + 5 top + 5 bottom (1 isosceles pentagon + 4 skew pentagons each), so each cell overlaps 5 cells of the next layer,
one centrally (the inner pentagon of the drawing would be the top face over it). Next: for the p4g tiling and a shift on
the mirror line, the overlay; solve for a surface affine on each overlay region, ridged/valleyed as above, invariant
under the tiling's symmetries shifted; then the cells and the exact fill. (Step 3b's single-plane condition is a special
case to recheck against this.)

DICTO (25 Dec): "a bit like our HexOct cells". Yes: the same layer principle. A hexagonal prism layer shifted by a third
under the next overlaps three cells of it, so its top is three faces (ridges along the upper layer's edges): the rhombic
dodecahedron's three-rhomb cap, and our HexOct c and h tiles stack layer on layer the same way (cf. Goldberg's own 14-IV,
"two layers of hexagonal prisms"). 13-I is the pentagon version: p4g pentagon layers, each cell overlapping five of the
next. CONTROL for the overlay solver: run it first on the hexagon tiling with the third shift; it must return the
rhombic dodecahedron (3 + 3 cap rhombs, 6 side faces), then the trapezo-rhombic case; only then the pentagon tiling.

CONTROL PASSED (25 Dec, `overlay.py`, `rdcheck.py`): hexagon tiling, next layer shifted to a vertex. The solver finds 3
vertex classes and a ONE-parameter family (equality-solution dimension 1), strict ridges and valleys (margin > 0):
heights 0 at the lower cell's centre, -d at the vertices that are not upper-cell centres, -2d at the upper-cell
centres (equal drops). Built as a column with the layer below at (-v, -H), d = 1/sqrt8, H = sqrt2 (hexagon circumradius 1):
12 faces, all four-sided, 14 vertices, volume 3.674235 = the rhombic dodecahedron's volume at this scale, face normals
those of the rhombic dodecahedron seen down a 3-fold axis. Other d give its axial stretches. (A first run of the check
script had the two vertex classes swapped and gave 13 faces; the face count caught it.) The trapezo-rhombic case is not
a translation stack (alternate layers mirrored) and needs the mirror version of the solver; not run.
NEXT: the same solver on the p4g pentagon tiling with the shift along the mirror line.

Step 4a (25 Dec, `pent_overlay.py`, apex 134 deg): p4g pentagon tiling, square translation lattice (side 2.604 s,
cell area 6.779 s^2 = 4 pentagons), next layer shifted along the mirror line by vy in {-1.45 .. +1.1}. At every shift
tried a convex/concave interface exists (strict margin) with a 2-parameter family of heights. So existence alone does
not pick the shift. Missing condition: congruence. The solver imposes only the translations, so the four orientations
of cell in a layer may come out different. Next: impose that the p4g symmetries (with the layer shift) carry the
interface to itself, so all cells are congruent; then build the cells, count faces against 13 = 3 + 5 + 5 and compare
with the drawing; the Penta-die pentagon comparison is noted in followups.

Step 4b (25 Dec, `congruent.py`): the p4g tiling (apex 134 deg) has all eight orientations among its symmetries (30
found near the origin). A stack symmetry (g, z -> z) needs Rv - v in the lattice; (g, z -> K - z) needs Rv + v in it.
With the shift v = (0, y) along the mirror line: y = +-1.841 s (half the lattice diagonal, i.e. the shift by half a
lattice step) gives 60 stack symmetries reaching all eight orientations, so every cell is congruent (isohedral stack);
y = 0.92 s reaches only four. So congruence picks the shift: half a lattice step along the mirror line. (The base
mirror with the z-flip works at every shift; the quarter turns need the half step.) Next: impose the symmetry
equalities in the overlay LP at y = 1.841, build the cell, count faces against 13 = 3 + 5 + 5, compare with Fig. 6.

Steps 4c-4f (25 Dec; apex 134 deg throughout; column model: vertical lateral faces over P, top and bottom from the
interface surface):
- 4c (`step4c.py`): with the whole-stack symmetries at the half step on the mirror line, the heights are fixed up to
  scale, but P meets only two or three cells of the next layer (7 break points); faces 11 to 17 for any layer height.
  Not 13-I.
- 4d (`step4d.py`): weaker condition, each cell congruent to P's cell (directly, or with a z-flip), whole-stack symmetry
  not required. The break points must match, which forces (R - I)v or (R + I)v into the lattice for each tile's
  symmetry R. On the mirror line that leaves only 0 and +-h; with the diagonal mirrors of the p4g tiling it allows whole
  lines v = (u, +-u + kh) (h = half lattice diagonal = 1.841 s). The shift is diagonal, not along P's mirror line
  (the earlier reading from the hatched centres was too coarse). Five cells of the next layer over P: on the segment
  u in [1.22, 1.31] (translation stack only; the ABAB stack gives none).
- 4e (`step4e.py`): on that segment congruent cells exist (2-parameter family, strict ridges and valleys), but the cells
  are 15 to 19 faces with 25 vertices: the lateral faces keep vertical edges and come out as heptagons and octagons.
- 4f (`step4f.py`): Goldberg's lateral faces (2 rhombs, the hexagon over the base, two faces gone) need top = bottom at
  every corner of P (no vertical edges). With that condition the system is INFEASIBLE along the whole segment at 134 deg,
  with or without the two vanishing faces.
Reading: at the drawing's apex angle the column model with these congruences does not give 13-I. Open: (i) the apex
angle is only from the drawing (+-1 deg); the no-vertical-edge condition may fix it; (ii) Goldberg's cells may not be
columns (lateral faces not vertical); (iii) the model has not been tested on 14-VIII, from which Goldberg derives 13-I.
NEXT (control before more search): run the same model on 14-VIII (Cairo prisms, Fig. 5; Goldberg's count 14 faces) and
on Goldberg's own 14-IV (hexagonal prisms, Fig. 1). If they come out, scan the apex angle for 13-I; if not, the model
is wrong and (ii) is the way.

Goldberg's own words for 14-VIII (1979 p. 495), re-read 25 Dec: "Equally inclined planes are passed through four of
the five edges of each of the pentagonal faces of the prism. The produced pyramids are truncated. Rhombic parts of four
of the lateral faces of the prism are retained. The remaining faces consist of two quadrilateral kites and eight
hexagons." So 14 = 4 rhombs (lateral) + 2 x (4 hexagons + 1 kite) (top and bottom): the lateral face over the uncut
edge is absent in 14-VIII, and every top face lies in one of the cell's OWN planes (four through its top edges, plus
the truncation). With DICTO's convex/concave reading this means: each own roof plane through e_i is also a bottom face
of the upper cell over P ∩ Q_i, i.e. one plane carries an edge of each layer (the step-3b condition), and the
truncation face is shared with the central upper cell's bottom truncation. 13-I: 3 lateral (2 rhombs + the vertical
hexagon) + 2 x 5. The 14-VIII control (`ctl14.py`, apex 120 = Cairo) is running.

Own-planes check (25 Dec, `ownplanes.py`): a cell bounded only by its prism's lateral planes, its own roof planes
(top uncut edge and bottom uncut edge each any of the five) and two truncations never has 14 faces at apex 120 (no
14-VIII) and at 134 gives 13 faces only as 13F/26-27E/15-16V, never Goldberg's 13-I (32 E, 21 V). So in both shapes
the cells must be cut by planes of the neighbouring layer: the general overlay model (the 14-VIII control running) is
the right frame, and Goldberg's "rhombic parts of the lateral faces" are the parts of the vertical faces left between
the two interfaces.

14-VIII control, partial (25 Dec, `ctl14.py`, apex 120 = Cairo; congruent cells, diagonal shifts v = (u, u)): for
u in [-0.71, -0.61] the generic cell has 13 faces, 32 edges, 21 vertices (Goldberg's counts for 13-I) but with 4
quadrilaterals, 6 pentagons, 3 hexagons (13-I: 2, 10, 1): a different 13-faced cell. Also 14-faced cells (14F/35E/23V
and 14F/33E/21V), not yet 14-VIII's 14F/36E/24V (6 quadrilaterals, 8 hexagons). Run continuing.

## 14-VIII control (ctl14.py, alpha 120°) — result, 25 Dec 2026

Finished 06:07. The full shift scan found no 14F/36E/24V cell and no cell with faces {4:6, 6:8}.
Most frequent cells: 13F/32E/21V {4:4, 5:6, 6:3} (32,127 samples); 14F/35E/23V {3:2, 4:3, 5:2, 6:7} (31,475); several 15F/38E/25V types with triangles, heptagons and octagons.
Conclusion: the column (two-layer overlay) model does not reproduce Goldberg's 14-VIII, so it cannot be trusted for 13-I. The model itself has to change before an apex-angle scan is meaningful.
(The waiter looped after the run ended because `pgrep -f ctl14.py` matched its own command line; stopped.)

## DICTO's shear, step 1 (25 Dec 2026): the open-sided cell

DICTO: "my idea was shearing the others till the face matched the top view". Figs 5 (14-VIII) and 6 (13-I) show the
same layout of cells with the hatched patches in the same places: 13-I is drawn as a deformed 14-VIII (the small inner
kite grows into the large inner pentagon), and the outlines in Fig. 5 reach beyond the prism pentagon, which no
column model allows.
`open14.py`: one cell from its own planes, with the lateral planes now OPTIONAL. Result: Goldberg's exact 13-I face list
(13 F, 32 E, 21 V; 2 quadrilaterals, 10 pentagons, 1 hexagon) for lateral planes over the uncut edge and its two
neighbours only (none over the two edges meeting it from the other side), roofs rising inward through the four cut
edges, two truncations; generic over wide ranges of prism height, slope and truncation, at apex 120 and 133.5.
For the symmetric pentagon: uncut base AE, lateral planes AE (the hexagon), BA and ED (the two rhombs); no planes over
the apex edges CB and DC, so the cell runs out past them. 14-VIII's list (6 quadrilaterals, 8 hexagons) never comes out
of own planes alone (with four lateral planes the roof faces are quadrilaterals): 14-VIII needs its neighbours' planes.
Step 2, `fill13.py`, running: does that cell fill space? Copies = the four p4g tile classes, each at its own height,
plus the sheared lattice (a1, z1), (a2, z2), (v, H), H from the volume (vol = area(P) H). Objective = sum of LP overlap
depths of neighbouring copies; zero = tiling. Controls: prism columns with sheared lattice and offsets give 0; the
13-I cell with no shear overlaps (depth 0.124); sideways-shifted layers with offsets overlap. Differential evolution,
10 variables, apex 133.5 then 120.

## DICTO's shear, step 2 (25 Dec 2026): what the top views say

Fill test, free parameters (`fill13.py run`): no tiling. Two runs at 133.5 ended at relative overlap 0.79 and 0.88, with
the slope and truncation at their upper bounds; the first, unscaled runs had slid to a flat slab. Two of the four tile
classes settled near half a layer.
Reading Fig. 6 again (`fig6`, junctions): every unhatched (upper) pentagon has its apex up or down; the five measured
inner pentagons give apex angles 131.3 to 136.6 (sums 540 within 0.1). The upper layer consists of the upright pentagons
only, paired across their bases (horizontal hexagons); the hatched lower layer shows the sideways pairs. So each layer
holds half of the p4g tiling and the cells of the other layer fill its gaps (DICTO's "interlock like a lattice",
"convex and concave"): in 3D a quarter turn with a rise of half a layer. The central cell's outline reaches beyond the
apex of its pentagon and runs on along the neighbouring edge: the open-sided cell, not a column.
`fill13.py screw`, running: upright tiles at height 0, sideways tiles at height g H (one free g), sheared lattice,
cell free over wider ranges.
DICTO: "build the real piece, put it into the position of the top view and then shear it to match the other top views
and the body should follow". `fit_tv.py`, running: chamfer fit of the cell's top view (edges of the upward faces,
all upright copies) to the unhatched ink of Fig. 6, over apex angle, hp/t, tau/t and a full affine map of the plane
(shear and stretch); a similarity-only fit for comparison. Start (133.5, 0.26, 0.312, scale 151.2 px): 9.2 px mean.

## 25 Dec 2026: 13-I rebuilt; 9-XIII to 9-XVI found

DICTO's reading of the top views (Goldberg 1979, Figs 6 and 7): each drawn layer holds one orientation class of the pentagons,
so the layers interlock. Model (`scripts/attempt13b.py`): the p4g orbit of (a, 1/2 - a); rotation classes 0, 2 at heights 2kh,
classes 1, 3 at heights (2k+1)h (a quarter turn about a 4-fold centre raises by h, a 4_2 screw); cells = Dirichlet cells, exact.
All cells are images of one under the screw, so they are congruent and fill space.

- 13-I, Goldberg's row F13 E32 1(10)20-1(20), at a = 1/6, h^2 = 1/20 (and for every a tried at small h): `scripts/check13b.py`,
  FINAL ok: screw images exact, volume h/2, faces 2 rhombs + 2 isosceles pentagons + 8 skew pentagons + 1 hexagon (his words).
- 13-I-0, row F13 E30 850-3(16), at a = 1/8, h^2 = 1/4 and a = 1/5, h^2 = 1/10 (a transition, as he says); 14-VIII (F14 E36 8060-(24))
  lies in the same family at larger h.
- Halves (`scripts/halves13b.py`, `results/halves13b.out`), each pair congruent, volume 1/4:
  13-I by the vertical mirror -> 630-(14), 21 edges = **9-XVI**; by the horizontal mirror -> 10512-(14), 21 edges = **9-XV**;
  13-I-0 by the vertical mirror -> 513-2(10), 19 edges = **9-XIV**; by the horizontal mirror -> 10413-1(12), 20 edges = **9-XIII**.
  Goldberg 1982: each is divided "into two congruent parts in two ways". All four printed rows match.
- Still to do for Part V: Brueckner check (9-XVI against 9-IV, both No. 33), exact fill of the halves (each half + its mirror
  image is the cell), Lean statements, figures. The column/screw-fill tests (fill13.py) are superseded.
