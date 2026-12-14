# The 28 convex uniform honeycombs: diamond splits by one face kind (DICTO, 14 Dec 2026; with Claude (Anthropic))

Split = the cells linked through one kind of face share out into diamond networks (every cell in a split has 4 links to the
corners of a regular tetrahedron; proved diamond by one tetrahedron T or -T at every cell; exact). Dual names: Conway et al.,
The Symmetries of Things (2008), ch. 21, via the Wikipedia list (source file in this folder) and the Wikipedia honeycomb pages.
LAW column: does the honeycomb have cubic symmetry with cells meeting across faces on the body diagonals (triangles/hexagons
normal to the 3-fold axes)? The law says: split <=> LAW yes. It holds on all 28 rows.

| # | Honeycomb | Cells | Dual (Conway) | Split: face kind, diamonds | LAW | Agrees |
|---|---|---|---|---|---|---|
| G22 | cubic | cube | cubille (self-dual) | none | no (squares only) | yes |
| G7 | rectified cubic | octahedron, cuboctahedron | oblate octahedrille | CO-O triangles, 4 | yes | yes |
| G8 | truncated cubic | octahedron, truncated cube | pyramidille | O-tC triangles, 4 | yes | yes |
| G9 | cantellated cubic | rhombicuboctahedron, cuboctahedron, cube | quarter oblate octahedrille | CO-rCO triangles, 4 | yes | yes |
| G25 | cantitruncated cubic | truncated cuboctahedron, truncated octahedron, cube | triangular pyramidille | tCO-TO hexagons, 4 | yes | yes |
| G20 | runcitruncated cubic | truncated cube, rhombicuboctahedron, octagonal prism, cube | square quarter pyramidille | rCO-tC triangles, 4 | yes | yes |
| G28 | bitruncated cubic (Kelvin) | truncated octahedron | oblate tetrahedrille | TO-TO hexagons, 4 | yes | yes |
| G27 | omnitruncated cubic | truncated cuboctahedron, octagonal prism | eighth pyramidille | tCO-tCO hexagons, 4 | yes | yes |
| G1 | alternated cubic (octet) | tetrahedron, octahedron | dodecahedrille | O-T triangles, 2 | yes | yes |
| G10 | cantic cubic (truncated octet) | truncated tetrahedron, truncated octahedron, cuboctahedron | half oblate octahedrille | CO-TT triangles, 2; TO-TT hexagons, 2 | yes | yes |
| G5 | runcic cubic | tetrahedron, rhombicuboctahedron, cube | quarter cubille | rCO-T triangles, 2 | yes | yes |
| G21 | runcicantic cubic | truncated tetrahedron, truncated cuboctahedron, truncated cube | half pyramidille | tC-TT triangles, 2; tCO-TT hexagons, 2 | yes | yes |
| G6 | quarter cubic | tetrahedron, truncated tetrahedron | oblate cubille | T-TT triangles (3 selections, 2 diamonds); TT-TT hexagons, 1 | yes | yes |
| P1-P10 | the 10 prismatic stacks (triangular, hexagonal, trihexagonal, truncated hexagonal, rhombitrihexagonal, snub hexagonal, truncated trihexagonal, elongated triangular, snub square, truncated square prismatic) | upright prisms in layers | prismatic duals | none (proof: every link vertical or horizontal; a regular tetrahedron has no vertical edge-vector and is not planar) | no | yes |
| G12 | gyrated triangular prismatic | triangular prism | - | none (prism proof) | no | yes |
| G15 | gyroelongated triangular prismatic | triangular prism, cube | - | none (prism proof) | no | yes |
| G2 | gyrated alternated cubic | tetrahedron, octahedron | - | none (layers.py + split2.py, exact) | no (hexagonal symmetry) | yes |
| G3 | elongated alternated cubic | tetrahedron, octahedron, triangular prism | - | none (slab argument, slab_check.py) | no | yes |
| G4 | gyroelongated alternated cubic | tetrahedron, octahedron, triangular prism | - | none (slab argument, slab_check.py) | no | yes |

Count: 13 Wythoff (12 split, cubic none) + 10 prismatic + 5 gyrated/elongated = 28. Split in 12 of 28.
In n dimensions (hyper_diag.py, HyperDiag.lean): body-diagonal diamond nodes exist only where a Hadamard matrix of order n+1
exists (3, 7, 11, ...): impossible in 4D, 5D, 6D.

## Breathing ratio of each split (andreini/breathing.py, exact with sqrt 2, true uniform cells; FINAL ok; 14 Dec, DICTO "yes make it so")
Each split's face centres form a pyrochlore; its tetrahedra alternate in size by the ratio of the two cells' centre-to-face distances.
| Honeycomb | Cells and face | Ratio | Pyrochlore |
|---|---|---|---|
| G28 Kelvin | TO-TO hexagons | 1 | uniform |
| G27 omnitruncated cubic | tCO-tCO hexagons | 1 | uniform |
| G6 quarter cubic | TT-TT hexagons | 1 | uniform |
| G7 rectified cubic | CO-O triangles | 2 | breathing |
| G1 octet | O-T triangles | 2 | breathing |
| G10 truncated octet | TO-TT hexagons | 2 | breathing |
| G10 truncated octet | TT-CO triangles | 5/4 | breathing |
| G6 quarter cubic | TT-T triangles | 5 | breathing |
| G8 truncated cubic | tC-O triangles | 2 + 3√2/2 = 4.121 | breathing |
| G9 cantellated cubic | rCO-CO triangles | 1/2 + 3√2/4 = 1.561 | breathing |
| G25 cantitruncated cubic | tCO-TO hexagons | 1 + √2/2 = 1.707 | breathing |
| G20 runcitruncated cubic | tC-rCO triangles | (5 + 3√2)/7 = 1.320 | breathing |
| G5 runcic cubic | rCO-T triangles | 2 + 3√2 = 6.243 | breathing |
| G21 runcicantic cubic | tCO-TT hexagons | 2 + √2 = 3.414 | breathing |
| G21 runcicantic cubic | tC-TT triangles | (4 + 3√2)/5 = 1.649 | breathing |
Uniform exactly when the two cells are the same kind (3 of 15; the "same kind gives 1" half is automatic, the other half holds by
the values). Rational ratios only in the honeycombs without √2 in their cells: 2, 2, 2, 5/4, 5. Control: the truncated octet computed
directly from its cells (co_in_pyro.py) gives 2 and 5/4, agreeing. Sources checked 14 Dec: Okamoto et al. PRL 110, 097203 (2013)
(term); arXiv 2502.14089 (breathing pyrochlores in spinels); spinel polyhedral views; patent US 4723382 (TT/CO/TO space filling, no
pyrochlore): none states honeycomb face centres as breathing pyrochlores. NOT FOUND so far (not a claim of priority).
