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

## Full check of the key (scripts/key_check.py, FINAL ok)
1. Equator mark alone (RD's six in-plane rhombi): of 576 placements on unmarked between-layer rhombi, **288 tilt the layer**: not enough.
2. Add a second mark: on every between-layer rhombus, a dot at the corner nearest the cell's pole axis; rule (b) "a dot meets the
   opposite, undotted acute corner": **0 tilted placements left**, and untilted placements kept for every cell pair (RD|RD, RD|TRD,
   TRD|RD, TRD|TRD: 72 each). Rule (a) "dot meets dot" removes every placement: wrong rule.
So the minimal metal key is: RD equator marked (in-plane faces meet only marked faces; TRD in-plane faces are trapezoids anyway) and a
pole dot on every between-layer rhombus, dot to undotted corner. With it, layers stay flat and whole, any layer may follow any other,
and each cell's upper/lower faces place the next layer (turned = c, mirrored = h). Remaining for the theorem: the layer-coherence and
words argument as for ice (Lean: layers uniform, letters free), and edge closure with the marks.
Transitional lattices: the marks are points and faces, so a linear map carries the keyed tiling to a keyed sheared tiling: the key works
throughout the transitional territory (Bain line, golden shear) for the sheared close-packed stackings.

## Tune the lattice instead? (DICTO: "can we not just tune the stacking to the lattice"; scripts/tune.py, FINAL ok; no marks at all)
| stretch along the stacking axis | tilted placements | untilted kept (RD|RD, RD|TRD, TRD|RD, TRD|TRD) |
|---|---|---|
| s = 1 (ideal) | 936 | 144, 72, 72, 144 |
| s = 0.95, 1.05, 1.10 | 288 | 144, 72, 72, 144 |
Any stretch makes in-plane and between-layer faces different shapes: **tuning replaces the equator mark** (936 -> 288, the same 288
left as with the equator mark alone). The remaining 288 come from the half-turn of each between-layer face, and **no linear tuning can
remove them**: every linear image of a rhombus is a parallelogram, which keeps its half-turn. So exactly one mark is needed in every
tuned lattice: the pole dot (dot to undotted corner). Reading: the lattice can be tuned to the stacking for the layer direction, and
real hexagonal metals are already off the ideal ratio (Mg c/a 1.624, Zn 1.856, ideal 1.633); the up/down sense of each between-layer
face must be carried by a mark (or a non-linear deformation of the faces).

## Lean (lean/Metal.lean, in the DictoIce project): DictoMetal.layers_uniform (in-plane keep + connected layers -> every layer one letter),
word_is_labelling (letters free), no_keep_mixed (negative control). See build line in the session log; parent draft and ice checklist next.

## Stage 2: close-packed metal polytypes (scripts/metal_polytypes.py, FINAL ok; RD control 1 kind)
RD (c layer): 48 heptahedra, 1 kind. TRD (h layer): 48 heptahedra, 3 kinds, one of them the RD's. So EVERY close-packed metal stacking
needs at most 3 kinds of DICTO heptahedron: fcc (Cu, Al, Ni) 1; hcp (Mg, Zn, Ti) 3; dhcp (La, Pr, Nd; (22)) 3; 9R (Sm; (21)3) 3; Co mixed 3.
(Compare ice / SiC tetrahedral networks: 8 shapes; Laves C15 8, C14 28.)

## Superseded (8 Dec 2026): see study 2026-12-08-metal-additions (exact)
Corrections found by the exact recheck: the pole dot sits on an OBTUSE corner (|k| = 3/4), not an acute one; the equator colour alone leaves
360 tilted placements (288 between-layer half-turns + 72 diagonal mirrors on the RD's in-plane rhombi; key_check.py looked at unmarked faces
only); equator colour + dot at the ideal ratio is NOT faithful (72 tilted remain); the faithful ideal-ratio key is edge pair + dot; in a
lattice stretched along its axis the dot alone is faithful for every s ≠ 1 (exceptional s = 2 included). "Real hexagonal metals supply the
tuning" withdrawn: a stretched tiling is not the Voronoi tiling of a non-ideal hcp lattice.
