# TO-pyrochlore network (DICTO's proposal, 14 Dec 2026)

DICTO: "It occurred to me that there is possibly a TO-pyrochlore network, as well as a combined super Octet made of the two."
With Claude (Anthropic).

Possible (scripts/to_pyrochlore.py, exact integers, FINAL ok): his five-TO cluster (one truncated octahedron, four satellites
through alternate hexagons) continued, each satellite taking the opposite alternate set, gives a network in which every TO meets
four others through hexagons, tetrahedrally (a diamond net of TOs); the centres of the shared hexagons form a pyrochlore lattice:
the four hexagons round each TO are the corners of one regular tetrahedron, and every hexagon belongs to two of them (corner
sharing). The TO honeycomb holds two such networks, interpenetrating, joined to each other by squares and the remaining hexagons.
Known and used: the pyrochlore points are the midpoints of the bonds of a diamond net (spinel: diamond A sites, pyrochlore B sites).

Super octet "made of the two": definition awaited from DICTO.

## Reading 2 (DICTO: "2 and or something else"): TO frame and pyrochlore frame on one octet grid, laid together

scripts/super_octet.py (exact integers, one octet strut): the TO honeycomb frame alone has 4 struts at every node (also when only
the TOs of one diamond net are kept: every TO edge is shared by three TOs, one of them always in the net). Adding a pyrochlore of
octet struts gives nodes of 4, 6 and 8 struts, never the 12 of the octet truss: at the strut's own scale the union is not an octet
truss. Adding the pyrochlore of the hexagon centres (each edge two struts, straight through a middle node) gives 2, 4 and 6.
Open: an octet truss at a LARGER scale inside the union; needs DICTO's choice of which points are its nodes.

## The hexagon reading (DICTO: "the scale seeming similar for the hexagon basis of the TO and the known pyrochlore network")

The TO's hexagons and the pyrochlore's hexagonal rings are the same size (side one octet strut) and lie in the same four
orientations. scripts/hex_match.py (exact, every placement of the TO on the octet grid): a TO can lie with at most ONE of its
eight hexagons on a pyrochlore hexagon. Half the placements of the TO honeycomb achieve this for every TO at once: each TO then
shares one hexagon, 9 of its 36 edges and 12 of its 24 corners with the pyrochlore; the other half share nothing.

## Paper plan (DICTO 14 Dec: "a paper on TO-Pyrochlore... reason before code"; "starting off with the node realization of three shared networks")
Arc: one octet node realizes the three networks (octet, pyrochlore, TO; 2026-12-13-octet-node-structures) -> TO honeycomb = four
diamond nets of hexagon links, its hexagons = four pyrochlores, the five-TO cluster as unit -> hexagon match (at most one per TO)
and the super octet (impossible at strut scale, open larger).

## Prior art: sources checked (14 Dec, web search snippets; each to be opened before citing)
- Pyrochlore points = midpoints of diamond bonds; pyrochlore = line graph (medial lattice) of diamond: arXiv 1108.3792 (kagome/
  diamond generalisations), arXiv 2310.17607. Spinel picture classical. -> credit, not ours.
- Diamond sites lie on a bcc grid (all-even / all-odd coordinates in units a/4): standard. -> credit.
- TO honeycomb (bitruncated cubic) = Voronoi of bcc; its hexagons carry the Petrie-Coxeter skew polyhedron {6,4|4} (muoctahedron;
  Coxeter 1937; arXiv 1610.03168 says it consists of the hexagons of the TO tessellation). Nearest known structure: to compare with
  our four-diamond / four-pyrochlore split before any claim.
- Eppstein, "Isometric diamond subgraphs" (Graph Drawing 2009): to open (diamond subgraphs of lattices).
- Space-frame connectors (US 4,869,041; 5,448,868; 4,711,062; 4,792,319): octet only; none builds pyrochlore and TO with one node.
NOT FOUND: the TO honeycomb split into four diamond nets by hexagon links with its hexagon centres as four pyrochlores; a TO-pyrochlore
network; one node building octet + pyrochlore + TO.

## Cube and RD equivalents (DICTO 14 Dec: "maybe there is a cubic/RD equivalent of pyrochlore")
scripts/cube_rd_analogue.py, exact, FINAL ok; controls (cubes without alternation; wrong pyrochlore basis) FAIL.
- CUBE: cubes linked through the three faces round one corner (alternating corners by parity, as the TO's alternate hexagons)
  form flat layers (x+y+z = 2k, 2k+1); each layer is the honeycomb net, and the shared-face centres form a kagome (two triangles
  per point). The cube gives the flat version: honeycomb -> kagome, as the TO gives diamond -> pyrochlore.
- RD: no four RD faces point to a regular tetrahedron, so no diamond net through faces. Instead the RD cells THEMSELVES form the
  pyrochlore: RDs on the pyrochlore points share 6 of their 12 faces and form corner-sharing regular tetrahedra, each RD in two; the
  other half of the RDs is a second pyrochlore; together all RDs (spinel 16c + 16d, to cite). As the TO honeycomb = two TO-pyrochlore
  networks. This is the octet node's pyrochlore (6 of 12 ports) drawn as cells.

## Points 2-3 exact, and the comparison with Petrie's {6,4|4} (scripts/four_diamonds.py, FINAL ok; control by first coordinate FAILs)
Hexagon links join A-B, C-D, A-D, B-C only; each pairing is a diamond net; every TO in exactly two, its eight hexagons 4 + 4; every
hexagon in exactly one pairing; each pairing's hexagon centres form a pyrochlore. Every TO corner carries 4 hexagons, one from each of
the four pairings.
Source read (arXiv 1610.03168, Schulte & Williams 2016, Sec. 5.4): {6,4|4} = regular hexagons, four at each vertex; no mention of
truncated octahedra, diamond or pyrochlore. Polytope Wiki (Muoctahedron): "Its faces are the hexagonal faces of the bitruncated cubic
honeycomb." Discovered by J. F. Petrie (1926); Coxeter, Proc. London Math. Soc. 43 (1937) 33-62 (to open). So: our split = the faces
of {6,4|4} in four classes (four pyrochlores), one class of each at every vertex. Credit Petrie/Coxeter for the surface.

## Figures (14 Dec, DICTO: "nice gold standard fig/renders for this study")
figures/FIG-topy-unit.png, FIG-topy-network.png, FIG-topy-four.png, FIG-topy-cube-rd.png; truncated octet (14 Dec): FIG-topy-octet-hex.png, FIG-topy-octet-tri.png (scripts/fig_octet_scenes.py, exact; checks: every red tetrahedron regular, 4 links per cell, cage = 6 large + 4 small tetrahedra). Scenes exact (scripts/fig_scenes.py),
rendered in Blender Cycles (scripts/fig_blender.py, 1400 px, 96 samples), laid out in the #43 style with the DICTO mark
(scripts/fig_compose.py). Colours: regular tetrahedra red (the agreed tetrahedron colour); TO, RD, cube sand/slate and the four
hexagon classes and kagome triangles neutral labels (said in the captions). One edge thickness throughout each panel.
The corner panel is viewed down the corner's own axis (the four hexagon centres repeat by a quarter turn and flip about it).

## Pyrochlore heptahedra in the icosahedral network, reading 2: by cells (DICTO 14 Dec: "now wondering if pyrochlore heptahedra could form icosahedral networks"; "2 first and then 1")
Exact, three steps, each with a failing control:
1. scripts/hepta_contacts.py: inside a cone the heptahedra touch exactly as the fcc lattice: 6 by face patches (offsets +-e_i,
   triangle in pentagon) and 6 by edges (+-(e_i - e_j)); no corner-only contacts. (Control: cut at |n| + 5/2 FAILs.)
2. scripts/hepta_pyro_cone.py: inside a cone exactly 8 selections (unions of classes n mod 2) are pyrochlores: 4 complementary
   pairs; each pair splits all the cone's heptahedra into two pyrochlores (as the RDs). In each tetrahedron of heptahedra one piece
   meets three by faces, or the contacts mix faces and edges.
3. scripts/hepta_pyro_net2.py (L = 5, 1120 heptahedra): every axis O-X has the frame vector (2/3)X in all its cones, so across a wall
   both cones use the same wall coordinates: pieces facing each other touch face to face (the wall glues two mirror-image halves).
   Spot check of 12 cross-cone pairs by exact geometry (cuboctahedral network, rationals): 0 mismatches. The contact graph is the same
   for the cuboctahedral and icosahedral networks. A heptahedron touches 12 others inside a cone, 14 on a wall, 16 on an axis, 18 at the
   centre. Exhaustive search over the 8^20 cone choices: NO choice makes the whole network a pyrochlore, also not when the
   heptahedra within 2 steps of the centre are excused; failures at walls and axes far out. (Control: the same search on the inside
   heptahedra only finds solutions.)
Answer: possible inside every cone (two pyrochlores per cone); impossible across the walls, in the cuboctahedral and the icosahedral
network alike, because each wall is a mirror twin in which the facing heptahedra touch by whole faces (14 contacts, not 12).

## Reading 1: by faces, the heptahedra's hexagons (scripts/hepta_hexagons.py, exact, FINAL ok; control at height |n| + 1 FAILs)
Each hexagon lies in its layer plane y0 + y1 + y2 = |n| + 3/2, so hexagons meet only within a layer: for offsets +-(e_i - e_j), at
one corner; every corner is shared by exactly two hexagons; each hexagon meets 6; three meet mutually, four never. So each layer
of a cone is the trihexagonal (kagome) tiling, the triangles being sections of the neighbouring pieces: the flat version, as with
the cubes. No tetrahedra of hexagons, so no pyrochlore from the hexagons alone. On a wall the hexagon meets the wall in a whole
edge, and the facing hexagon of the next cone has the same edge (same wall coordinates): across walls hexagons share edges, the
mirror twin again.
(DICTO: results go in the TO-pyrochlore paper, 14 Dec.)

## Kagome as icosahedra? (DICTO 14 Dec: "so they can form a kagome network as Icosahedra?") scripts/hepta_kagome_shell.py, exact, FINAL ok; control (cut at k+1) FAILs
Each layer shell k of the network: in every one of the 20 cones the layer plane is tiled exactly by hexagons (the heptahedra's cut
faces) and triangles (sections of the neighbouring pieces), and every edge inside a cone has a hexagon on one side and a triangle on
the other: the kagome rule. On the 30 walls the two cones are mirror images (same wall coordinates): a hexagon faces a hexagon and a
triangle faces a triangle, so the rule breaks along every wall edge (mirror seams). At each of the 12 axis points five triangles meet,
as at an icosahedron corner. Shell totals (k = 2..5): hexagons 120, 200, 300, 420; triangles 260, 420, 620, 860; wall edges breaking the
rule 210, 270, 330, 390. (The hexagon/triangle totals agree with Paper 1's shell surfaces, 120/260 and 200/420.)
Answer: an icosahedral kagome in 20 sectors joined by mirror seams; a true kagome on the whole shell, no.

## The icosahedra (DICTO 14 Dec: "I was also looking for the elusive connection of Icosahedra") scripts/c15_icosahedra.py, exact
Known and credited: the C15 Laves phase MgCu2 (Laves; Frank & Kasper, Acta Cryst. 1958/1959): Mg on a diamond net, Cu on a pyrochlore
(16d), every Cu at the centre of an icosahedron of 6 Cu + 6 Mg; the simplest Frank-Kasper phase, filling space with tetrahedra
(icosahedral order, Frank 1952). In the TO honeycomb (exact): Mg = centres of the TOs of one diamond net (AB), Cu = centres of the
hexagons of the complementary pairing (CD); the AB hexagons are the bond midpoints (16c). Every CD hexagon centre has its 6 nearest
CD hexagon centres (squared distance 8) and 6 nearest AB TO centres (11) at the corners of an icosahedron (hull: 20 triangles, 5 at
each corner; next neighbours at 24 and 27); 8 : 11 = the ideal C15 ratio. Control: with the AB hexagons (16c) the 12 nearest do not
make an icosahedron (8 faces).
So the TO-pyrochlore holds the icosahedra: two of its four diamond / pyrochlore pairings together are MgCu2. Prior art to search:
whether this placement in the TO honeycomb is stated (Frank-Kasper / Laves literature, bcc Voronoi).

## The icosahedra as cells (DICTO 14 Dec: "how could they be cut to be actual cells, and what structure would the complementary cells be to fill space") scripts/c15_cells.py, exact
Cut by nearness (Voronoi) of the C15 points in the TO honeycomb: the cell round each CD hexagon centre (centre of an icosahedron) is a
12-faced cell of 12 pentagons (the icosahedron's dual, a distorted pentagonal dodecahedron, Frank-Kasper Z12), volume 14267/720; the
complementary cell round each AB TO centre has 16 faces, 12 pentagons + 4 hexagons (Z16), volume 8773/360; 2 Z12 + 1 Z16 = 64 = the
volume per AB site: they fill space exactly. Control: the same cut with the AB hexagon centres (16c) gives other cells. Known and
credited: Frank & Kasper (the Z12/Z16 cells of C15). To search before citing: C15 as a foam beside Kelvin's TO foam and
Weaire-Phelan (A15).

## Prior art for the icosahedra / cells (searched 14 Dec)
- Eppstein, Sullivan, Üngör, "Tiling space and slabs with acute tetrahedra", arXiv cs/0302027 (READ, p. 11): "the C15 structure arises
  from the diamond lattice by adding selected circumcenters"; A15 = BCC lattice + circumcentres of the black Delaunay tetrahedra;
  Fig. 12 the Voronoi cells of A15, Z, C15. -> credit: C15 from a diamond plus added points is theirs (and Frank-Kasper's); ours is the
  reading inside the TO honeycomb: diamond = one diamond net of TO centres, added points = hexagon centres of the complementary pairing.
- Frank & Kasper (1958-59); Laves; Voronoi indices Z12 (0,0,0,0,12,0), Z16 (0,0,0,0,12,4): arXiv 2103.09514 (LaCA) - to cite the originals.
- Foams: Kusner & Sullivan, Forma 11 (1996) 233-242 (C15 foam costs more than Kelvin's; to open); "Quasicrystalline three-dimensional
  foams" arXiv 1610.09286 (Kelvin, Weaire-Phelan, C15 foams from weighted Voronoi of BCC, A15, C15; to open); Kraynik's
  "Friauf-Laves" foam (report only).
NOT FOUND: C15 located in the TO (Kelvin) honeycomb as TO centres of one diamond net + hexagon centres of the complementary pairing.

## Point 4 proved by a complete check (hex_match.py)
Both the TO honeycomb and the pyrochlore are invariant under the cube's symmetries about a common point, so only translations matter.
A TO corner (doubled coordinates perms(0, +-2, +-4) + t) can be a pyrochlore point (all-odd coordinates) only if t is all-odd; the
pyrochlore repeats with period 8 in each coordinate, so t in {1,3,5,7}^3 = 64 cases cover every placement. hex_match.py tests all 64:
32 give exactly one TO hexagon on a pyrochlore ring for every TO, 32 give none. Hence: at most one, and the honeycomb placement with
exactly one per TO exists. (Lean: a decidable statement over the 64 cases, to formalise with points 2-3.)

## Node figure (14 Dec): figures/FIG-topy-node.png (scripts/fig_node_scene.py from the 13 Dec block data; job topy-node FINAL ok)
Three nodes (ports used read from interior nodes of the exact block: octet 12, pyrochlore 6, TO 4) and the block with one ruling cell
per region: octahedron yellow + tetrahedron red; truncated tetrahedron neutral + its four tetrahedra red; TO sand; region struts in
neutral label colours, faded, one strut size. Replaces the 13 Dec blue/orange/green version for the paper (colour rule 14 Dec).

## Framing settled (DICTO 14 Dec: "it just seems like TOs connecting in regular way"; "I want pushback not 180 degree change")
In the full honeycomb nothing connects differently: the four-way split and C15 are READINGS of Kelvin's honeycomb (credited parts).
DICTO's TO-pyrochlore network is HALF the honeycomb (the TOs of one diamond, A u B): inside it TOs meet only through hexagons, four
each, tetrahedrally, never through squares (square neighbours are A-C, B-D: a square step changes the coordinate sum by 2 and keeps
parity); its squares and its other four hexagons open onto the space of its twin (C u D), the same network shifted. Built alone it is a
different structure from the honeycomb (a frame, not a honeycomb); the five-TO cluster is its unit. Square links of the honeycomb form
two simple cubic grids (A u C, B u D), each threading both halves.

## OEIS (scripts/counts_oeis.py, exact BFS from the honeycomb alone)
TOs of the network at n hexagon steps 1, 4, 12, 24, 42, 64, 92, ... = A008253 (diamond); shared hexagons at n steps through the
network 1, 6, 18, 48, 78, 126, 182, ... = A299268 ("crs", the pyrochlore); TOs of the honeycomb at n face steps 1, 14, 50, 110, 194, ...
= A005914; heptahedra kagome shells: hexagons 10n(n+1) = A163761, triangles per cone = A002061 (whole shell 20 x A002061, not in OEIS,
a plain multiple). No new sequence; the agreement is independent evidence for the reading (diamond, pyrochlore). Not lonsdaleite:
A008264 is 1, 4, 12, 25, 44, ... (parts at the 4th term). OEIS comment on A299268 possible once the paper has a DOI (DICTO writes).

## Truncated tetrahedra at TO corners (DICTO 14 Dec: "can they share any kind of tip combination" -> corners; "a possible shared
## pyrochlore network"). scripts/tt_corners.py, tt_shared.py: exact (integer planes, rational vertices); control TT at centre overlaps.
Equal edges. 256 placements with a TT corner on a TO corner: 80 overlap, 80 face, 48 edge, 48 corner only (2 per TO corner, mirror
images, which overlap each other). Around one lone TO all 24 corners can carry a corner-only TT at once (maximum cliques: 24, 64 ways);
the TTs then touch each other (24 face, 8 edge, 12 corner contacts). Inside the TO-pyrochlore network (the TO and its 4 linked TOs):
24 of the 48 avoid the linked TOs; at most 12 together (4096 ways); each of those meets a linked TO face to face (hexagon), so it is
corner-shared with one TO and face-shared with the next. Octet truncated at a third: TT + TO + cuboctahedra at the nodes = cantic
cubic honeycomb (classical); at a half: octahedra + cuboctahedra (rectified cubic, classical).

## Resin pockets of the five-TO cluster (DICTO 14 Dec: "resin fill to see what shape would be sharing the corners"; "compute five TO
## resin pockets"). scripts/resin_pockets.py, exact; FINAL ok (volumes add up exactly; no overlap; resin connected by sampling).
Resin = convex hull of the cluster minus the five TOs. Hull: 8 hexagons + 6 squares (a large truncated-octahedron shape), volume
6464/3 (TO = 256, doubled coordinates). Resin volume 2624/3 (41/12 TO), ONE connected piece. Split as the honeycomb splits it (the
other TOs of Kelvin's honeycomb cut by the hull): 10 convex pieces, one on each free face of the centre TO:
- 6 on its squares: 8 faces (full TO square toward the centre; 2 full regular hexagons against two outer TOs; 2 half-hexagon trapezoids;
  on the shell a 3x1 rectangle and 2 trapezoids 1,2,1,3), 12 corners, volume 96 = 3/8 TO;
- 4 on its free hexagons: 8 faces (full hexagon toward the centre; 3 full squares against the three outer TOs; 3 half-hexagon trapezoids;
  on the shell a truncated triangle, sides 1,2,1,2,1,2), 12 corners, volume 224/3 = 7/24 TO.
6 x 96 + 4 x 224/3 = 2624/3. The pieces meet each other on the half-hexagons.

## Does the five-TO block fill space? (DICTO 14 Dec: "check that"). scripts/hull_tiles.py, exact; FINAL ok.
Block = convex hull of the cluster: 4 regular hexagons (the outer TOs' far faces), 4 uneven hexagons (truncated triangles, sides
1,2,1,2,1,2, over the centre TO's free hexagons), 6 rectangles 3x1; edge angles exactly the TO's. (1) Shifted copies only: NO (not
centrally symmetric; Minkowski / Venkov-McMullen). (2) Copies on the honeycomb grid, shifted and/or inverted (the two orientations the
cube's symmetries give): NO; no copy can cover the space just outside any of the 4 uneven hexagons, so not even one surround exists.
Control: a single TO finds its surround of 14 (Kelvin's honeycomb). Not covered: copies off the honeycomb grid or at other angles.

## TO and TT in the truncated octet (DICTO 14 Dec: "the COs dont count as anything like pyrochlore or kagome when connecting TO and
## ... TT network?"). scripts/tt_to_net.py, exact; FINAL ok (repeat filled exactly; no overlaps; control: a wrong split fails).
Contacts per cell: TO: 8 hexagons to TTs, 6 squares to COs, 12 edges to TOs (never a TO face). TT: 4 hexagons to TOs, 4 triangles
to COs, 6 edges to TTs. CO: 6 squares to TOs, 8 triangles to TTs; COs never touch each other. TO-TT through hexagons splits by the TT's
orientation (up/down) into two diamonds, each TO in both (4+4), hexagon centres = a pyrochlore for each (the same pattern as Kelvin's
honeycomb, Theorem 1); CO-TT through triangles: the same, triangle centres two pyrochlores. Around every TT: 4 TOs and 4 COs on the
alternate corners of a cube. TO+TT arrangement = fluorite (TOs Ca on fcc, TTs F on the tetrahedral holes): classical; the split is a reading.
CORRECTION + DICTO's observation (14 Dec, "theres a co in the pyrochlore"; scripts/co_in_pyro.py, exact): both pyrochlores here are
BREATHING pyrochlores (corner-sharing regular tetrahedra of two sizes, alternating; term: Okamoto, Nilsen, Attfield, Hiroi, Phys.
Rev. Lett. 110, 097203 (2013)), not the uniform one of Kelvin's honeycomb. Hexagon pyrochlore (TO-TTup): tetrahedra round a TO edge^2
32, round a TTup edge^2 8 (edge ratio 2). Triangle pyrochlore (CO-TTup): round a CO 128/9, round a TTup 200/9 (ratio 5/4). DICTO is
right: every CO sits at the exact centre of a void of the hexagon pyrochlore (12 points at equal distance, a truncated-tetrahedron
cage: 4 small triangles + 6 long edges), the TTdowns in the other voids; in the triangle pyrochlore the TOs and TTdowns fill the voids.
So the third cell kind sits in the cages of each split's pyrochlore.

## THE ANDREINI CLASSIFICATION (DICTO 14 Dec: "is there potentially somewhere new we could apply this reading" -> 28 -> "make it so!")
PURPOSE: for each of the 28 convex uniform honeycombs (Grünbaum 1994 numbering G1-G28; Johnson 1991; list from the Wikipedia article
"Convex uniform honeycomb", saved in andreini/ with date), and each kind of face, decide exactly whether the cells linked through
those faces split into diamond nets (each cell's faces of that kind in sets of four, tetrahedrally), the face centres then forming
pyrochlores - possibility AND impossibility.
METHOD: (1) exact cells for all 28 (Wythoff with rational seeds of the right combinatorial type for the 13 cubic-family forms; layered
constructions for the 11 prismatic and 5 non-Wythoffian forms; affine images keep every face adjacency); fill certified by volume per
repeat. (2) Link graph per face class (cell kinds + polygon). (3) Splits: cells sorted into classes modulo the doubled translation
lattice; exhaustive search for selections of edge classes giving every chosen cell degree 4; each candidate tested as a diamond
(labelled quotient graph = diamond's, and coordination sequence A008253). Scope stated in the result: splits periodic under the
doubled lattice. CONTROLS: Kelvin (G28 bitruncated) and the truncated octet (G10 cantic) must find their known splits; the cubic
honeycomb (G22) must find none. Prismatic forms: every lateral link stays in one layer (planar), every end link is a vertical chain:
the search must confirm no diamond.

## DICTO's proposal (14 Dec): duals have equal bearing ("in any question or situation the dual has equal bearing on the resolution...
## demonstrating their intrinsic link"). In this classification: cells linked through faces = the edge skeleton of the DUAL honeycomb
(dual vertex per cell, dual edge through each face); every split found is a diamond in the dual's frame. Table rows will name the
dual (Conway's catoptric tessellations). Earlier instances: octet node = rhombic dodecahedron (dual of the cuboctahedron); the TO-
pyrochlore network and its twin filling its voids.

### Andreini progress (14 Dec, afternoon)
- build_cache.py: all 13 Wythoff honeycombs built and certified (census, face pairing, exact fill per repeat).
- split2.py (tetrahedral links, diamond PROVED by one tetrahedron T or -T at every cell; exact cover): controls pass - cubic none;
  Kelvin hexagons 4 diamonds (squares none); truncated octet TO-TT hexagons 2, CO-TT triangles 2. New: rectified cubic CO-O triangles
  4 diamonds, each cell in two (Kelvin's pattern).
- PRISMATIC (11, Grünbaum list incl. the cubic): NO split, proof: every cell an upright prism in horizontal layers, every link vertical
  or horizontal; a regular tetrahedron's four vectors have mutual dot -r^2/3 (nonzero), so none can be vertical (a vertical one forces
  the others to have a vertical component yet not be vertical), and four horizontal vectors are coplanar. Exact, for every face kind.
- Remaining: the 5 non-Wythoff (G2 gyrated alternated cubic: lonsdaleite expected; G3, G4 elongated; G12 gyrated triangular prismatic;
  G15 gyroelongated triangular prismatic: check layering before applying the prism argument).
- Count check (14 Dec, 16:00): 28 = 13 Wythoff + 10 prismatic (cubic counted once) + 5 gyrated/elongated. G12 gyrated triangular
  prismatic is all upright prisms in layers: the prismatic proof applies unchanged (every link vertical or horizontal). So 24 of 28
  settled; remaining 4: G2 gyrated alternated cubic, G3/G4 elongated and gyroelongated alternated cubic, G15 gyroelongated triangular
  prismatic (layering to check). split.py (first version, superseded by split2.py) deleted.
- layers.py (14 Dec, evening): tetrahedra + octahedra from close-packed layers, exact (Gram metric, rational coordinates). Octet (ABC)
  as control and G2 (AB) both certified (census T, O; faces paired; repeat volume = det; O = 4 T).
- split2.py: cells now visited breadth-first over shared links (same exhaustive search; the sorted order blew up in the layer frame,
  72 cells per doubled repeat). Controls unchanged (G1 2 diamonds, G10 as before); octet in the layer frame = G1 exactly (192 link
  classes, 2 diamonds, all links shared): builder confirmed.
- G2 gyrated alternated cubic: NO split by any single face kind (O-O, O-T, T-T: no cell has 4 such links on a regular tetrahedron).
  The lonsdaleite expectation was wrong for single-kind links: across each gyrated plane a tetrahedron trades one O neighbour for a
  T, an octahedron two T for two O. 25 of 28 settled; remaining G3, G4 (elongated: prism layers), G15 (gyroelongated triangular).
- CLASSIFICATION COMPLETE, 28 of 28 (14 Dec, evening):
  G15 gyroelongated triangular prismatic (triangular prisms + cubes): every cell an upright prism in horizontal layers (gyration
  shifts layers only): prismatic proof, no split.
  G3 elongated / G4 gyroelongated alternated cubic: one-layer octet slab between prism layers (source: each prism meets a
  tetrahedron at one end, an octahedron at the other). By single face kind: prism-prism (squares) 3 links, prism-T and prism-O
  (triangles) at most 2 each; T-O: a slab tetrahedron has 3 octahedron links; a slab octahedron keeps 6 of its 8 face directions
  and slab_check.py (exact) finds no regular tetrahedron among them (control: full octet octahedron gives exactly the 2
  alternating sets). No split.
  RESULT (CORRECTED 14 Dec, evening; the first RESULT line wrongly named only 4): diamond splits occur in 12 of the 13 Wythoff
  honeycombs (every one but the cubic G22) and in none of the other 15. In all 12 the split runs through faces normal to the
  3-fold axes (triangles or hexagons): G1, G5, G6, G7, G8, G9, G10, G20, G21, G25, G27, G28. LAW (holds on all 28 rows): a uniform
  honeycomb has a diamond split by one face kind iff it has cubic symmetry with cells meeting across faces on the body diagonals.
  Next: the 28-row table with each dual named; the law stated and checked against every row.

### Sources check, idea 1: close-packed (Frank-Kasper) structures (14 Dec, DICTO "start that sources check")
Checked: own studies (2026-10-28-halves-physics: Laves stackings exact; 2026-12-05-residual-goldberg: C15 Z16 cell exact;
2026-10-16-ocd-pyrochlore prior art: Frank-Kasper disclination models); web: Wikipedia Laves phase / MgCu2; Giesselmann et al.
2023 (Z. anorg. allg. Chem., Laves superstructures); Hynninen/van Blaaderen-group colloidal C15 (ACS Nano 2017, "diamond of
large spheres + pyrochlore of small"); Nature Commun. 2023 clathrate hydrates <-> Frank-Kasper duals; Chen et al. 2022 Angew.
(A15 rod network, dual of Weaire-Phelan); AFLOW C14 prototype; kagome-sublattice database (arXiv 2103.06187).
KNOWN (credit, not ours): C15 MgCu2: Mg on cubic diamond, Cu on pyrochlore; C14 MgZn2: Mg lonsdaleite-like; C36 mixed. So the
Laves predictions are textbook. NOT FOUND: a complete pass over the Frank-Kasper types asking which carry a diamond split by
one face kind of their cells (our definition). Expected outcome: C15 and its intergrowths only (C14 lonsdaleite, A15 chains):
mostly confirmation. Verdict: low novelty; at most a short credited section in the TO-pyrochlore paper.
- CROSS-PROOF in n dimensions (DICTO 14 Dec "more cross-proofs ... 4D or even 6D"): hyper_diag.py, exhaustive exact search for
  n+1 hypercube diagonals {+-1}^n with pairwise dot -1 (regular simplex = the diamond's tetrahedral node), n = 3..8. FOUND n = 3, 7;
  none n = 4, 5, 6, 8. Both predictions agree on every n: PARITY (dot = n mod 2: even n impossible) and HADAMARD (exists iff a
  Hadamard matrix of order n+1 exists; n = 5 is the case parity allows but none exists). Classical link (regular simplices in the
  cube <-> Hadamard matrices) to credit, not ours. CONSEQUENCE: a body-diagonal diamond split is impossible in 4D and 6D; any 4D/6D
  diamond analogue must use other link directions (e.g. the A_n hyperdiamond). Ties to #136 (icosahedral network = 6D cubic
  lattice image): its 6D lattice cannot carry a body-diagonal split.
- LEAN (andreini/HyperDiag.lean, 14 Dec; compiled 9.8 s; standard axioms only): dot_parity (all n), no_dot_neg_one_even (all even
  n: 4D, 6D, ... impossible), flip_dot (sign-flip invariance), no_simplex_five (the 10 normalised candidates in 5D: no 5 pairwise
  dot -1), simplex_three, simplex_seven (Sylvester order 8). Negative control HyperDiagNeg.lean (the same impossibility claimed in
  3D) is refused: "decide proved that the proposition ... is false". Bridge CLOSED: no_simplex_dim5, for ALL +-1 vectors
  (normalise by flip_dot, the others have entry sum -1 so lie in the ten, injective, so 5 of them pairwise -1: refused); 6.9 s,
  standard axioms. So in Lean: body-diagonal diamond nodes impossible in every even dimension and in dimension 5; exist in 3 and 7.
- OEIS candidate (DICTO 14 Dec "no theorized oeis ideas?!"): a(n) = largest set of +-1 vectors of length n with pairwise dot -1
  (largest body-diagonal 'diamond node'). diag_seq.py exact, n = 1..9: 2, 1, 4, 1, 2, 1, 8, 1, 2. PROOF of the pattern:
  even n: 1 (parity, Lean no_dot_neg_one_even); n = 4k+1: 2 (normalise first to all ones; the others have 2k+1 entries -1;
  two of them have dot 4|overlap| - 4k - 3 = 1 mod 4, never -1); n = 4k+3: n+1 iff a Hadamard matrix of order n+1 exists
  (every order up to 664 is known; Hadamard conjecture beyond). n = 9 computed a = 2 as predicted (independent check).
  OEIS: term searches match only unrelated A356166 (gcd), A266073 (Rule 3 automaton); keyword searches find the COUNT of
  inscribed regular simplices, A124505 / A108973 (ours: 2 at n=3, 480 at n=7: AGREE, cross-check, not ours). The maximum-size
  sequence itself: not found. Not drafted: OEIS entries only on DICTO's decision.
- LEAN, full law of the sequence (14 Dec, evening): card_le (any n: at most n+1 vectors; |sum|^2 = m(n+1-m) >= 0),
  no_triple_four_k_one (n = 4k+1: no three; per coordinate the three products sum to 3 or -1, both 3 mod 4), with
  no_dot_neg_one_even (even n: no two) and the witnesses (3D, 7D). Standard axioms only. Negative controls HyperDiagNeg2.lean
  (no-three claimed for 4k+3; bound tightened to m <= n): both refused (omega; mod_cast). So a(n) = 1 (even), 2 (4k+1),
  <= n+1 with equality at 3 and 7, all in Lean; equality for general 4k+3 = Hadamard existence (not formalised).
- DECIDED (DICTO 14 Dec, "you seem to be advising both"): ONE home. The n-dimensional Lean theorems (HyperDiag.lean) go into
  #137's Lean entry with the honeycomb classification (no separate entry, no new repo). Main theorem = ours (classification +
  n-dimensional diamond-node law); classical lemmas credited inside (parity; odd distances; n+1 bound; Schoenberg/Hadamard).
  OEIS entry links #137.
- SOURCES CHECK, item 2 (7D), 14 Dec: hyperdiamonds exist in EVERY dimension d (d+1 bond vectors at cos -1/d; Z^n split by
  parity, odd half shifted; 8D hyperdiamond = E8, Conway-Sloane; arXiv 0907.3774, 0812.0332; cp4space 'Diamonds' 2018;
  Baez week247; Nebe lattice catalogue E7*). Ours differs: bonds ALONG THE CUBE'S DIAGONALS, possible only for Hadamard orders.
  In 7D our 8 vectors = the binary simplex code [7,3,4] (8 words pairwise at distance 4 = (7+1)/2), dual of the Hamming code,
  whose Construction A gives the E7 family (MacWilliams-Sloane; Conway-Sloane): KNOWN territory, credit. Verdict: no 7D
  honeycomb build now; one credited paragraph in #137 ("in 7D the nodes are the simplex code / E7 family").
