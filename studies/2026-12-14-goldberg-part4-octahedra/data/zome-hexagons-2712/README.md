# Two Zome hexagon models, from photos

Read this first, then `models.json`. `left.obj` and `right.obj` are the same data as wireframes.

- `IMG_2844.jpeg`: left model, low front view
- `IMG_2845.jpeg`: left and right models, from above

## Coordinates

Unit: blue strut = 1, node centre to node centre. Hexagon in z = 0, centred on the origin,
x along the front and back blue edges, y front to back, z the hexagon normal.

Nodes: F/M/B = front/middle/back, L/R = left/right.
FL, FR = (-/+1/2, -sqrt3/2, 0); ML, MR = (-/+1, 0, 0); BL, BR = (-/+1/2, +sqrt3/2, 0).

All yellow struts run along d = (0, 2/3, sqrt5/3). This is NOT the hexagon normal: it is
arccos(sqrt5/3) = 41.81 degrees from it, and perpendicular to the front and back blue edges.

Lengths: y2 = sqrt3/2 = 0.8660; y1 = sqrt3/(2 phi) = 0.5352.

## Left model
- Regular hexagon, 6 blue.
- y2 from BL and BR along -d to BL_foot and BR_foot; one blue joins the feet (7 blue in all).
- y1 from ML and MR along -d. The far ends are OPEN: no node fitted. `ML_open` and `MR_open`
  in the data are where node centres would be, not real nodes.
- 8 real nodes. Standing on FL, FR and the two feet, the hexagon tilts 29.21 degrees to the table.

## Right model
- Regular hexagon, 6 blue, flat on the table.
- y1 from ML and MR along +d, each ending in a node (ML_top, MR_top).
- 8 nodes.

## How sure this is
- Read by eye: strut colours, connections, open ends.
- Fitted: node centres were picked by hand in the 2016 x 1512 photos and a camera was fitted to
  each candidate. RMS error was 2.6 px and 3.8 px (left, two photos) and 1.2 px (right).
  The next best yellow direction/length gave 15.8, 9.6 and 19.7 px.
- The two open struts are y1 by tip position; y2 would reach far beyond the visible tips.
- Exact values are the ideal Zome values the fit selected, not measurements.
- Blue is taken as b2 from the strut-to-ball proportion. If it is another size, every length
  scales together and the geometry is unchanged.
- The frame of each model is its own. How the two models relate or join is not recorded here.
- The red/blue model behind them, and the partial one at the left edge, are not modelled.
