# The truncated icosahedron and a skin to the truncated octahedron (DICTO's idea, 14 Dec 2026)

DICTO (14 Dec 2026): "joining scutoid-frusta to the hexagons of the truncated icosahedrons to effect a transformation to a
space filling structure... reason before code"; reading A chosen ("a lets try it"): a skin of pieces on the truncated
icosahedron (TI) whose outside is a truncated octahedron (TO, Kelvin's cell, which fills space body-centred cubically).
With Claude (Anthropic).

Known: the TO fills space (bcc); the TI does not; the densest lattice packing of the TI (Betke and Henk; density about
0.785) is denser than the packing below, so this packing is not the densest. Whether the face-to-face bcc packing below is
in the literature: not yet checked.

> **Status box.** Step 1 exact (sympy over Q(√5), scripts/ti_to_exact.py, FINAL ok). Figure: one cell (Blender, display
> only: the glass TO drawn 0.2% larger so the flush hexagons do not flicker). No paper changed.

## Step 1 (exact): the TI in TO(k), TO(k) = {|x|,|y|,|z| ≤ 2k, |x|+|y|+|z| ≤ 3k}

TI with edge 2, corners the even permutations of (0, ±1, ±3φ), (±1, ±(2+φ), ±2φ), (±φ, ±2, ±(2φ+1)); in this frame it
shares the pyritohedral symmetry (order 24) with the TO. Its 32 faces fall into three orbits: 8 hexagons on the body
diagonals (H8), the other 12 hexagons (H12, in pairs across the 6 edges on the coordinate axes), and the 12 pentagons.

1. The smallest TO(k) holding the TI is k = φ² = (3 + √5)/2. There the 8 H8 hexagons lie exactly in the TO's 8 hexagon
   faces (48 corners in the planes); the TI hexagon is turned by 22.24° in the TO hexagon (edges 2 and φ²√2).
2. In the bcc packing of these cells, the TI of the neighbour across a TO hexagon has the same hexagon: every ball meets
   eight others face to face on its eight gold hexagons. Across the squares neighbouring balls are 3 − √5 apart.
3. Volumes: V(TO) = 288 + 128√5, V(TI) = 250 + 86√5, so the skin per cell is 38 + 42√5 (about 131.91); the balls fill
   0.7703 of space.
4. Radial cones from the centre: each H8 cone ends inside one TO hexagon (zero-thickness piece); the cones over the
   pentagons and the H12 hexagons each reach hexagon and square faces of the TO (bent outer ends).

So at the smallest size the skin is needed only on the 12 H12 hexagons and the 12 pentagons: the 8 H8 hexagons are already
the contacts.

## Next (step 2)
Cut the skin (38 + 42√5 per cell) into one piece per H12 hexagon and per pentagon, outer faces flat on the TO (rings
round the gold hexagons and the squares), check exact flatness and volumes, and find where neighbours change from the
inner to the outer side (the Scutoid-Frusta). Larger sizes k > φ² give a thicker skin with pieces on all 20 hexagons.
