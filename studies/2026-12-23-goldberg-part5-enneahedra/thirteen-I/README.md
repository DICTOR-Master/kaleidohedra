# 13-I from Goldberg's top views (DICTO's idea, 24 Dec 2026)

DICTO: the top views look like the 4D projections in Kaleidohedra; build the first cell(s) and shear the lattice until all sides fit the image.

Source: M. Goldberg, Geometriae Dedicata 8 (1979), pp. 496-497, Figs. 5 (14-VIII), 6 (13-I), 7 (13-I-0); 300 ppi page scans.

Step 1 (done): line junctions of the upper (unhatched) layer, in scan pixels of the figure crops: `junctions.json` (Fig 6: 35, Fig 7: 29). Hatched lower-layer cells are masked (`junc.py`); `junc_fig6.png` shows the result.
Rethink: the earlier attempt (attempt13.py) searched Dirichlet cells and finds 14-VIII but never 13-I; Goldberg builds 13-I as a prism over the type-4 pentagon cut by equally inclined planes through four of the five edges of each pentagonal face, which need not be a Dirichlet cell.
Next: step 2, the cut-prism family (pentagon shape, uncut edge, tilt, height); step 3, the lattice with shear (layer offset); step 4, fit the projected top view to the junctions; then exact values, fill test, Lean.

Step 2a (25 Dec): labelled junctions (`lab6.png`). In the upper layer of Fig. 6 each cell shows an inner pentagon with spokes to the outline: (21, 26, 29, 28, 27), (28, 29, 31, 32, 30), (3, 8, 11, 12, 7), (5, 9, 16, 15, 10), (15, 16, 20, 25, 19). Measured on the scan (degrees; sides in scan pixels): angles about 134 (apex), 90, 113, 113, 90 (the right angles next to the apex), sides about 84 (apex sides), 126 (long sides), 56 (base); the pentagons pair across their base edges (28-29, 15-16), apexes up and down alternately, a p4g-like pattern. Angle sum 540 within 0.2 degrees. Not the Cairo pentagon (120, 120, 90, 120, 90) in top view; whether the inner pentagon is the horizontal truncation face (true shape) or a projection is the next question for the model.
