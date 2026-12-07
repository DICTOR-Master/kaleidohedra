# A key for the close-packed (metal) stackings (DICTO 7 Dec 2026: "yes let's go"; the ice keep/swap method turned on DICTO's RD/TRD aim)

With Claude (Anthropic). Float. scripts/cp_faces.py (FINAL ok), 40-layer random stacking:
- cells: c layer -> rhombic dodecahedron (RD), h layer -> trapezo-rhombic dodecahedron (TRD) (classical);
- two face shapes only: the RHOMBUS (every RD face; the six between-layer faces of the TRD) and the TRAPEZOID (the TRD's six in-plane faces);
- contacts seen: RD|RD (rhombus), RD|TRD between layers (rhombus), TRD|TRD between layers (rhombus), TRD|TRD in-plane (trapezoid).
  At the level of cell type and face shape nothing extra is allowed (4 = 4). The gap is ORIENTATION: an RD has no preferred layer
  direction (its 12 rhombi are all alike), so its in-plane rhombus can meet a TRD's between-layer rhombus, tilting the layers.
Proposed minimal key (to verify): mark the RD's six equatorial (in-plane) rhombi. Then (1) marked faces meet only marked faces, so an RD's
in-plane neighbours are RDs on the same plane and every RD shares one layer direction; (2) TRD in-plane faces are trapezoids, so h layers
stay whole; (3) between layers the faces are unmarked rhombi, free, so any layer may follow any other, and each cell's upper and lower
rhombi fix the next layer's position (RD: turned = cubic; TRD: mirrored = hexagonal). Expected theorem, the metal version of the ice
result: the equator-marked RD and the TRD assemble exactly the close-packed stackings. Next: the 12-matching/edge-closure check with the
marks, as for ice; the Lean core is the same kind of statement (layers uniform, letters free).
