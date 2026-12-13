# One octet node, three structures: octet, pyrochlore, truncated octahedra (13 Dec 2026)

DICTO 13 Dec 2026: "is it classical knowledge that octet RD nodes can form octet and pyrochlore structures... and Truncated
octahedra too?" ... "it seems worth doing a paper on whoever else is creditable". With Claude (Anthropic).

## Facts checked by me (coordinates; to be made exact in a script)
- Pyrochlore corners = half the points of an fcc lattice (16 per cubic cell a^3 vs 32 for fcc of spacing a/2); its edges =
  fcc nearest-neighbour bonds (both a sqrt2/4). So pyrochlore is a sub-frame of the octet truss: 6 of 12 ports per node.
- Truncated octahedron (corners: permutations of (0, +-1, +-2)): every edge along a face diagonal = an octet direction;
  corners on an fcc lattice: 3 of 12 ports per node.
- Octet: all 12 ports (RD face normals = the 12 fcc neighbour directions).

## Prior art: sources checked (quick search 13 Dec, snippets only; each to be opened before citing)
- Octet truss: Fuller, US 2,986,241 (1961); A. G. Bell tetrahedral frames (early 1900s); MathWorld "Octet Truss";
  grunch.net/synergetics/octet.html.
- Anne Tyng and L. Kahn, City Tower (octet; Bell, Fuller): arXiv 2508.08561.
- Octet space frame connector: US 4,869,041. Space structures from two nodal polyhedra: US 5,448,868.
  Non-regular polyhedral nodes: US 5,505,035. Modeling kits: US 4,701,131 (Hildebrandt, Pelletier), US 4,686,800, US 3,921,360.
  Octahedral building truss: US 3,354,591.
- RD as a node for the isotropic vector matrix (12 struts): hobbyist 3D-print listing (myminifactory 92806).
- Zometool node (small rhombicosidodecahedron): different directions (not octet).
- Pyrochlore: spinel B sites (Anderson 1956, to open); pyrochlore as the simplest isostatic 3D frame (6 bars per hinge) and
  topological mechanical metamaterials: arXiv 1707.01504, 1606.00301 (kagome planes in the tetrahedra faces),
  PRL 117, 068001 (2016), par.nsf.gov 10282549, arXiv 2409.02607 (fully polarized isostatic pyrochlore, 2024 preprint).
- Truncated octahedron: Kelvin 1887 (bcc Voronoi cell), to open.
NOT FOUND so far: a source naming one octet (RD) node kit that builds octet, pyrochlore and truncated-octahedron frames.

## Next
1. Open each source; full prior-art search (Fuller Synergetics 420.xx on IVM sub-frames, Tyng 1950s papers, Pearce
   "Structure in Nature is a Strategy for Design" 1978, Williams "The Geometrical Foundation of Natural Structure" 1979,
   space-frame node literature).
2. Exact script: which sub-frames of the octet truss one RD node builds (ports used per node), incl. pyrochlore and TO.
3. Home: asked DICTO where it goes (own paper or a chapter).

## Exact checks (13 Dec)
- Octet (RD-face) node, one strut (octet step, length sqrt2): scripts/mixed_block.py: block octet | pyrochlore | truncated
  octahedra (honeycomb placed at shift (0,0,2) to share 13 border nodes with the pyrochlore): 659 nodes, 2368 struts, all on
  the octet grid, every strut one octet strut, ONE connected structure; interior ports 12 | 6 | 4; borders 8-10 and 4-6. FINAL ok.
- Cuboctahedral-face node (DICTO: "ON THE FACES ... the dual of the RD face sphere"; 14 ports = 6 axes + 8 body diagonals),
  bcc grid, TWO struts: axis (length 2) and diagonal (length sqrt3, ratio 0.866): scripts/mixed_block_bcc.py: block cubes |
  RD honeycomb | tetrahedral (bcc tetrahedral honeycomb, 4 diagonal + 2 axis edges per tetrahedron): 416 nodes, 1512 struts,
  all on the bcc grid, ONE connected structure; interior (axis, diagonal) ports: cubes (6, 0); RD honeycomb (0, 4) and (0, 8);
  tetrahedral (6, 8) = all 14 (fewer at the box faces). FINAL ok.

## Pyrochlore = truncated tetrahedra sharing tetrahedra (DICTO 13 Dec)
DICTO: "as it's single bottle length for pyrochlore they share the tetrahedral tips"; "its basically truncated tetrahedra
sharing tetrahedra - a pyrochlore network". Classical: tetrahedra sharing corners (pyrochlore) with truncated tetrahedra in
the spaces = the quarter-cubic honeycomb (Andreini 1905; to open). Every truncated-tetrahedron edge is a tetrahedron edge, so
the orange pyrochlore region of mixed_block.py IS this frame, one bottle length. Heptahedra version: four tetrahedron
heptahedra round a centre make the T body of the 30 Nov study (close to a truncated tetrahedron, with small triangular
bumps), so in the heptahedra network the bumps meet the shared tetrahedra: to check exactly.
DICTO 13 Dec (his octet version): "it is regular hexagons and tetrahedra cut at thirds; the edge length is three bottles and
four nodes when it becomes a full tetrahedron". So: regular tetrahedron, edge 3 bottles (4 nodes), cut at thirds: all four
corners = the Archimedean truncated tetrahedron (flat, regular hexagons, edges 1 bottle; no bumps); three corners = his
heptahedron (one tip kept: 1 regular hexagon, 3 pentagons, 3 triangles); the corners = tetrahedra of edge 1 bottle. Truncated
tetrahedra + small tetrahedra fill space (Conway & Torquato, PNAS 2006, credited at first use; quarter-cubic honeycomb) = his
pyrochlore network; one bottle length; every corner and third point on the octet grid. (The low corner points found 13 Dec
belong to the tetrahedron's centre-pyramid piece, not to his regular-tetrahedron piece.)
DICTO 13 Dec: "simultaneously creating heptahedra connections and a pyrochlore network". Exact reason: heptahedron = truncated
tetrahedron + one of its corner tetrahedra. In the network each truncated tetrahedron meets 4 small tetrahedra (its 4
triangles), each small tetrahedron meets 4 truncated tetrahedra (its 4 faces), equal numbers: a 4-regular bipartite contact
graph, so a perfect matching exists (Konig) and the frame regroups into a space filling by heptahedra (Conway-Torquato 2006).
Same bottles, same nodes; only the grouping changes; many groupings (count to be checked exactly).
Renders (dbb job node-blocks, 13 Dec, FINAL ok): renders/RENDER-octet-node-three-frames-1312.png (octet blue | pyrochlore orange | truncated octahedra green), renders/RENDER-cuboctahedral-node-three-frames-1312.png (cubes blue | RD honeycomb orange | tetrahedral green).

DICTO 13 Dec: "you could also have mixed networks of RD plus Tet or plus cube etc." (mixed networks inside one region, not
only region by region: to be set out after he confirms). Also: "my one remaining piece builds some deltahedra including
icosahedron and tetrahedron ... that's the dodecahedral sphere" (the dodecahedral-node piece builds deltahedra: next study).
Bold-cell render (DICTO 13 Dec "a bold figure in the middle of each coloured patch showing the ruling structure"): renders/RENDER-octet-node-three-frames-bold-cells-1312.png: octahedron + tetrahedron (blue), truncated tetrahedron + 4 corner tetrahedra (orange, centre (2.5,4.5,4.5)), truncated octahedron (green, centre (11,2,4)); frame thin and see-through.
v3 (same strut/node sizes, DICTO's 'intruders' remark): renders/block-octet-bold-cells-v3-1312.png: orange and green cells clear, blue cell lost in the dense octet; v4 moves it to the front face (running).
v4 placed as RENDER-octet-node-three-frames-bold-cells-v2-1312.png: same sizes everywhere; blue octahedron + tetrahedron on the front face of the octet region (centre (-4,1,4), apex (-3,0,5)), visible but small (the octet's ruling cell is the smallest).
