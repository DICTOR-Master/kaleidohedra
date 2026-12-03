# DICTO Heptahedra skins and Goldberg's carbon cages (3 Dec 2026)
DICTO: "check the GP(d,d) correspondence"; "carbons and tetrahedra are closely connected"; idea: "make specific sets of heptahedra to
model Goldberg polyhedra". With Claude (Anthropic).

## Result (skin_cages.py/.out, FINAL ok)
Join two pieces of one finished skin when they meet along a PENTAGON face (positive-area contacts derived in the affine unit-cube
picture of #126 Theorem 7, exact; window pieces meeting across a cone wall touch only along small triangles, not counted as bonds).
Then the network of skin d is a carbon cage:
- dodecahedron build: skin d = Goldberg polyhedron GP(d+1, d+1): C60, C240, C540, C960 (d = 0..3);
- icosahedron build: skin d = GP(d+1, 0): C20, C80, C180, C320.
Checks: 3 bonds at every piece; planar with exactly 12 pentagons, the rest hexagons (D: 20, 110, 260, 470; I: 0, 30, 80, 150);
120 graph automorphisms (d <= 2; not counted at d = 3); d = 0 isomorphic to C60 / C20 built independently from coordinates; for these
T = h^2 + hk + k^2 the icosahedral class (h, k) is unique, so the cage is GP(d+1, d+1) / GP(d+1, 0).
Why: in each cone a skin is a triangle cut into (d+1)^2 small triangles (pieces = up, windows = down); the bond network is the dual of
that subdivision of the pentakis dodecahedron (D) / icosahedron (I), which is the Goldberg-Coxeter construction.
Credit: Goldberg polyhedra (M. Goldberg 1937), Caspar-Klug / Coxeter; carbon onions (OEIS A063497, T. P. Martin, Phys. Rep. 273, 1996).

## Walks (skin_walks.py/.out)
Closed walks along bonds from a piece = closed walks of an atom of the cage. Body (skin 0): every piece hears the same (1 profile;
C60 and C20 are vertex-transitive). Larger skins: 3-5 profiles; pieces first differ at length 5 (the pentagons); far from the 12
pentagons pieces hear graphene (D skin 3: 600 of 960 alike up to length 12).

## Not yet done
- A geometric control of the contact model (exact clipping on the real D pieces, skin 1).
- DICTO's idea: heptahedron sets for every GP(h, k), including the chiral ones (h != k, k != 0): D gives (n, n), I gives (n, 0).

## Geometric control (geom_check.py/.out, FINAL ok)
Real pieces in true coordinates, every face contact clipped: dodecahedron skins 0, 1 and icosahedron skins 0, 1. Pentagon-on-pentagon
contacts are exactly the model's bonds (D: 90, 360; I: 30, 120); the only other contacts are window triangles on triangles across
cone walls (D skin 1: 90; I skin 1: 30). Smallest positive area 0.08; zeros below 1e-16.

## Chiral cages and the permutahedron (chiral_sets.py/.out, FINAL ok)
Every Goldberg cage GP(h, k), chiral ones included, from one set of heptahedra: lay the class (h, k) triangular lattice on the
icosahedron, project to the sphere, take the convex hull (checked: its triangles are that geodesic triangulation, 12 corners of
degree 5), cut it from the centre. The body's bond network is GP(h, k); skin d gives GP((d+1)h, (d+1)k).
| set | heptahedra | shapes | body | skin 1 |
|---|---|---|---|---|
| (1,1) | 60 | 1 | C60 | C240 = GP(2,2) |
| (2,0) | 80 | 2 | C80 | C320 = GP(4,0) |
| (2,1) chiral | 140 | 3 (one hand) | C140, 60 symmetries (rotations only) | C560 = GP(4,2) |
| (3,1) chiral | 260 | 5 | C260, 60 symmetries | C1040 = GP(6,2) |
| (3,2) chiral | 380 | 7 | C380 | C1520 = GP(6,4) |
Shapes = classes of piece up to rotation (the same up to mirror: each chiral set is of one hand). Chiral sets: (T + 2)/3 shapes here.
Permutahedron (DICTO: "a kind of permutahedron connection again"): the cube build's body network (24 pieces: centre, face centre,
edge) is the truncated octahedron = the permutahedron of order 4 (isomorphic to the graph of the permutations of (1,2,3,4)); its
skins are the octahedral cages with 6 squares and 44, 104 hexagons (96, 216 pieces).

## Renders for #126 v2 Figures 7 to 10 (renders/, FINAL ok in renders/scripts/goldberg_scenes.log)
Pipeline: `goldberg_scenes.py` (scenes; geometry from skin_cages.py, geom_check.py, chiral_sets.py, executed from their files) ->
`shots.mjs` (1600 px) -> `goldberg_compose.py` (cards; numbers read from html/info.json). render3d.py, shots.mjs copied unchanged from
the Amber-Ammann study. Colours (DICTO 3 Dec, "make them make sense simply overall"): each build in its solid's app colour (dodecahedron
violet, icosahedron blue, octahedron yellow, cube green; the (2,1), (3,1), (3,2) sets slate, taupe, sage: neutrals), window pieces paler, bonds one light neutral; each Goldberg
polyhedron's 12 pentagons in the colour of its pieces, hexagons light grey.
Every statement in the four figures and captions, and the check behind it (all asserts in goldberg_scenes.py unless named):
1. Skins 0, 1, 2 of the dodecahedron build: 60 (60 + 0 window), 240 (180 + 60), 540 (360 + 180) pieces; 90, 360, 810 bonds; faces
   12 pentagons + 20, 110, 260 hexagons; GP(1,1), GP(2,2), GP(3,3): node/edge/face counts asserted; identification with GP: skin_cages.py.
2. Every drawn bond passes through exactly one positive-area contact, pentagon on pentagon (clipped): asserted for every bond of every
   panel (build()); that these are all the pentagon contacts: geom_check.py (skins 0, 1 of D and I) and, for the octahedron, all pairs here.
3. Network panels: pieces drawn shrunk about their centres (factor 0.42), every piece and every bond drawn (DICTO 3 Dec: whole
   panels); the first panel of each Figure 8/9 row shows the set whole, unshrunk. Camera per row (per column in Figure 7) exactly along
   one five-fold axis, up y: the pentagon on that axis projects to the panel centre in every panel (computed offsets 0.00 px, logged).
4. Goldberg polyhedra drawn as the polar of the geodesic triangulation: faces flat (asserted x . p = 1); face counts equal to the bond
   network's (asserted); 12 pentagons on the same five-fold axes as the skin's (asserted); scaled to the mean radius of the piece centres
   (logged: 1.1909, 2.1135, 3.0985; C80 2.2135; C140 0.7728); drawn in the same view and fitting the pieces panel's frame (asserted).
   They are not drawn on the piece centres (the captions say orientation and scale only). Every corner marked by a dot in the row
   colour; N corners = N heptahedra asserted for every cage panel (60, 240, 540; 80, 140; 260, 380).
5. Pentagons coloured like the pieces: every pentagon of the bond network is ringed by five full pieces, no window piece (asserted,
   ring_check, for every skin with a polyhedron panel); every piece of a row has the row colour, window pieces the same hue paler.
6. Icosahedron build: skins 0 and 1 checked (C20, C80) but not drawn; Figure 8 row 1 is the geodesic (2,0) set (item 7).
7. Chiral sets (Figures 8, 9), all asserted in goldberg_scenes.py (chiral_row): hull = the geodesic triangulation (10T + 2 corners, 20T
   triangles, 12 of degree 5); shapes up to rotation = up to mirror, every triangle counterclockwise (one hand); 3 bonds at every
   piece, bonds = 3n/2; 12 pentagons + 10T - 10 hexagons; automorphisms of the plane network counted on its embedding (flag method,
   controls: cube 24 + 24, dodecahedron 60 + 60): (2,0) 80 heptahedra, 2 shapes 20+60 (each its own mirror image), 120 bonds,
   12 + 30 faces, 60 + 60 (achiral); (2,1) 140 heptahedra, 3 shapes 20+60+60, 210 bonds, 12 + 60 faces, 60 + 0;
   (3,1) 260, 5 shapes 20+4x60, 390 bonds, 12 + 120 faces, 60 + 0; (3,2) 380, 7 shapes 20+6x60, 570 bonds, 12 + 180 faces, 60 + 0
   (rotations only). Each Goldberg polyhedron = polar of the same triangulation (mean piece-centre radius 0.7728, 0.7852, 0.7899).
8. Octahedron build: 8 heptahedra, 7 faces each (half-cubes), hull corners = the 24 vertices of the truncated octahedron (permutations of
   (0, ±1, ±2)), volumes add to 32 = its volume (asserted); bond network 8 pieces, 12 bonds, degree 3, = every pentagon contact of the
   real pieces (all pairs clipped, no other contact of positive area), isomorphic to the cube graph (asserted).
9. Cube build: 24 pieces, 36 bonds, faces 6 squares + 8 hexagons (asserted); isomorphic to the permutahedron of order 4 = truncated
   octahedron: chiral_sets.py.
10. Figure 10 (the octahedron and cube builds swap; DICTO 3 Dec, "yes do both"): one camera for all three panels, down the 4-fold axis z tilted 6 deg about
    the horizontal axis (direction (0, sin 6, cos 6), up y), no turn in the picture; each panel framed by its own extent like every
    other panel. The two builds share their axes (green square-ring pieces at the same angle round the 4-fold axis as the yellow
    square's corners, 35.5 deg mod 90, measured earlier), so the yellow square face on z and the green 4-piece ring round z sit at the
    centre with their corners up, down, left and right; the octahedron network's square (the cube face round z, pieces in the octants)
    sits at the centre with its corners on the diagonals.
