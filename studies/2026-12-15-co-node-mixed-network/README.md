# Mixed network of regular dodecahedra, tetrahedra and RDs on the CO node (15 Dec 2026)
DICTO 15 Dec: "2 seems interesting incorporating the dodecahedra in a mixed network with tetrahedra and RDs"; chosen: dodecahedra
as CELLS; "the CO node can build all three". CO node = his cuboctahedral sphere: caps on the 14 faces, ports along 6 axes and
8 body diagonals; one bottle length. With Claude (Anthropic).

## Step 1: flex table of the CO node (scripts/co_flex.py; numerical minimax over node rotation and port assignment)
| cell | largest bottle flex | ports used at a corner |
| cube | 0 | axis, axis, axis |
| rhombic dodecahedron | 0 | 3-corners: 3 diagonals; 4-corners: 4 diagonals |
| regular dodecahedron | 1.43 deg | 3 diagonals (a tetrahedral triple; 108 vs 109.47 deg) |
| regular tetrahedron | 6.09 deg | axis, diagonal, diagonal |
| octahedron, cuboctahedron | 9.74 deg | (agrees with the 13 Dec reading 9.74) |
| icosahedron | 15.58 deg | |
Agrees with DICTO: the three cells he names are the CO node's own (RD exact, dodecahedron 1.4, tetrahedron 6.1), the
octahedron is not (it is the RD/octet node's). Observation: a dodecahedron corner and an RD 3-corner use the SAME port triple
(three diagonals), so one node can serve both.

DICTO 15 Dec: "tetrahedrons only work as skeletal single structures with the CO node". So the network's built cells are
regular dodecahedra and RDs; a tetrahedron is a lone frame only (not joined into the network).

## Step 2: dodecahedron and RD at one CO node (scripts/d_rd_meet.py, flex limit 6 deg)
Node turned to the dodecahedron's corner (ports: one tetrahedral triple of diagonals). The RD fits in exactly ONE way: its
3-corner on the opposite triple (the inverse directions), no flex, sharing only the node (no bottle, no face). So in a frame the
dodecahedra and RDs meet corner to corner, each node joining one of each, back to back.

## Euclid roofs in the RD network (DICTO 15 Dec: "maybe we can doa Euclid roof into RDs network"; scripts/roof_rd_net.py)
The RD honeycomb is a checkerboard of cubes: black cube + six pyramids (a sixth of each white neighbour) = RD. Euclid's roof
in place of each pyramid: black cube + six roofs = the regular dodecahedron (Euclid XIII.17); each white cube keeps the cube
minus six INWARD roofs. Checked: the six inward roofs of a white cube lie inside it and have disjoint interiors (0 of 15 pairs
overlap; reason: on each cube edge the two roof faces of a dodecahedron pentagon are coplanar, so turned inward they meet flat);
dodecahedra on all black cubes of a 5x5x5 block: 0 of 354 nearby pairs overlap. Exact volumes (cube edge 2): roof (1 + √5)/3,
dodecahedron 10 + 2√5 (= the known value for edge 2/φ), hollow white cube 6 − 2√5; sum 16 = two cubes. So: regular dodecahedra
on the black cubes + hollow cubes (cube minus six inward roofs, non-convex, twelve inward pentagon pieces) fill space, the
Euclid-roof form of the RD honeycomb. Prior art: to search (likely known as a figure; not yet looked up). Name of the hollow cube:
DICTO's (his Hollow-Roof Cube is the cube minus ONE roof).
Mixing (not yet built): each white cube is split either into six pyramids (giving pyramid caps: RD side) or kept hollow with
six inward roofs (giving roof caps: dodecahedron side); a black cell is its cube plus its six caps, so pure RDs and pure
dodecahedra sit where all six white neighbours agree, cells with mixed caps (Roofed-Cube-like) in between.
