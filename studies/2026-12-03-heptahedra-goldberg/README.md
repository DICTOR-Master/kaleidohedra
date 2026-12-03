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
