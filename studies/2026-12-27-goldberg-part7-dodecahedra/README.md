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
