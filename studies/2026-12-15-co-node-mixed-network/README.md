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
