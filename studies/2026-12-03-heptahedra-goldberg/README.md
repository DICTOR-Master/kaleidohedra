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
