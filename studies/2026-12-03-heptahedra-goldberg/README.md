# DICTO Heptahedra skins and Goldberg polyhedra, the icosahedral carbon cages (3 Dec 2026)
DICTO: "check the GP(d,d) correspondence"; "carbons and tetrahedra are closely connected"; idea: "make specific sets of heptahedra to
model Goldberg polyhedra". With Claude (Anthropic).

## Result (skin_cages.py/.out, FINAL ok)
Skin d: shell d together with the window pieces that come in with shell d (the filled shell of #126 Theorem 7(b)). Join two pieces
of one skin when a pentagon face of one and a pentagon face of the other overlap in positive area (a pentagon contact; derived in the
affine unit-cube picture of #126 Theorem 7, exact; window pieces across a cone wall touch only along small triangles, not bonds).
Then the network of skin d has the graph of a carbon cage (Cn: the icosahedral cage with n atoms):
- dodecahedron build: skin d corresponds to the Goldberg polyhedron GP(d+1, d+1): C60, C240, C540, C960 (d = 0..3);
- icosahedron build: skin d corresponds to GP(d+1, 0): C20, C80, C180, C320.
Checks: 3 bonds at every piece; planar with exactly 12 pentagons, the rest hexagons (D: 20, 110, 260, 470; I: 0, 30, 80, 150);
120 graph automorphisms (counted to d = 3 for I and to d = 2 for D; not counted for D at d = 3); d = 0 network isomorphic to the graph of
C60 / C20 built independently from coordinates; for these T = h^2 + hk + k^2 the icosahedral class (h, k) is unique, so the network has
the graph of GP(d+1, d+1) / GP(d+1, 0).
Why: in each cone a skin is a triangle cut into (d+1)^2 small triangles (pieces = up, windows = down); the bond network is the dual of
that subdivision of the pentakis dodecahedron (D) / icosahedron (I), which is the Goldberg-Coxeter construction.
Credit: Goldberg polyhedra (M. Goldberg 1937), Caspar-Klug / Coxeter; carbon onions (OEIS A063497, T. P. Martin, Phys. Rep. 273, 1996).

## Walks (skin_walks.py/.out, FINAL ok)
Closed walks along bonds from a piece correspond to closed walks along the bonds of the cage. Body (skin 0): every piece hears the same
(1 profile; C60 and C20 are vertex-transitive). Skins 1 to 3, by closed walks up to length 12: D 3, 5, 5 kinds; I 2, 3, 5; pieces first
differ at length 5 (the pentagons). Graphene: closed walks of one honeycomb atom counted independently on a patch (atom 30 bonds from the
edge): 0, 3, 0, 15, 0, 93, 0, 639, 0, 4653, 0, 35169 (= the expected list). D skin 3: the largest profile, 600 of the 960 pieces, is
graphene's up to length 12; these are exactly the pieces 4 to 6 bonds from the nearest pentagon piece (all others at most 3). Also D skin
2: 180 of 540; I skin 3: 20 of 320 (each 4 bonds from a pentagon). FINAL ok requires the honeycomb list and the D skin 3 result.

## Geometric control (geom_check.py/.out, FINAL ok)
Real pieces in true coordinates, every face contact clipped: dodecahedron skins 0, 1 and icosahedron skins 0, 1. Pentagon-on-pentagon
contacts are exactly the model's bonds (D: 90, 360; I: 30, 120); the only other contacts are window triangles on triangles across
cone walls (D skin 1: 90; I skin 1: 30). Smallest positive area 0.08; zeros below 1e-16.

## Chiral cages and the permutahedron (chiral_sets.py/.out, FINAL ok)
Every Goldberg cage GP(h, k), chiral ones included, from one set of heptahedra: lay the class (h, k) triangular lattice on the
icosahedron, project to the sphere, take the convex hull (checked: 10T + 2 corners, 20T triangles, 12 corners of degree 5, the rest 6),
cut it from the centre. The body's bond network has the graph of GP(h, k); skin d that of GP((d+1)h, (d+1)k).
| set | heptahedra | shapes | body | skin 1 |
|---|---|---|---|---|
| (1,1) | 60 | 1 (isosceles, mirror plane) | C60 | C240 = GP(2,2) |
| (2,0) | 80 | 2: 20 + 60, both with a mirror plane | C80 | C320 = GP(4,0) |
| (2,1) chiral | 140 | 3: 20 + 60 + 60; 2 with a mirror plane, 1 handed | C140, 60 symmetries, none reversing orientation | C560 = GP(4,2) |
| (3,1) chiral | 260 | 5: 20 + 4x60; 3 with a mirror plane, 2 handed | C260, 60 symmetries, none reversing | C1040 = GP(6,2) |
| (3,2) chiral | 380 | 7: 20 + 6x60; 3 with a mirror plane, 4 handed | C380, 60 symmetries, none reversing (goldberg_scenes.py) | C1520 = GP(6,4) |
Body and skin 1 columns: the cage whose graph the network has. Shapes = classes of piece up to rotation. Mirror test (chiral_sets.handedness):
a class has a mirror plane exactly when its signature read clockwise equals its signature read counterclockwise; agrees with the triangle
(equilateral or isosceles: mirror plane; scalene: handed). In the (2,0), (2,1), (3,1), (3,2) sets the 20 pieces are equilateral. No handed class has its mirror
image in the set. Chiral sets: (T + 2)/3 shapes here.
Permutahedron (DICTO: "a kind of permutahedron connection again"): the cube build's body network (24 pieces: centre, face centre,
edge) has the graph of the truncated octahedron, the permutahedron of order 4 (isomorphic to the graph of the permutations of
(1,2,3,4)); its skins' networks are octahedral cages with 6 squares and 44, 104 hexagons (96, 216 pieces).

## Renders for #126 v2 Figures 7 to 10 (renders/, FINAL ok in renders/scripts/goldberg_scenes.log)
Pipeline: `goldberg_scenes.py` (scenes; geometry from skin_cages.py, geom_check.py, chiral_sets.py, executed from their files) ->
`shots.mjs` (1600 px) -> `goldberg_compose.py` (cards; numbers read from html/info.json). render3d.py, shots.mjs copied unchanged from
the Amber-Ammann study. Colours (DICTO 3 Dec, "make them make sense simply overall"): each build in its solid's app colour (dodecahedron
violet, octahedron yellow, cube green; the (2,0), (2,1), (3,1), (3,2) sets rose grey, slate, taupe, sage: neutrals; the icosahedron build,
blue, is checked but no longer drawn), window pieces paler, bonds one light neutral; each Goldberg
polyhedron's 12 pentagons in the colour of its pieces, hexagons light grey.
Every statement in the four figures and captions, and the check behind it (all asserts in goldberg_scenes.py unless named):
1. Skins 0, 1, 2 of the dodecahedron build: 60 (60 + 0 window), 240 (180 + 60), 540 (360 + 180) pieces; 90, 360, 810 bonds; faces
   12 pentagons + 20, 110, 260 hexagons; GP(1,1), GP(2,2), GP(3,3): node/edge/face counts asserted; correspondence with GP: skin_cages.py.
2. Every drawn bond passes through exactly one positive-area contact, pentagon on pentagon (clipped): asserted for every bond of every
   panel (build()); that these are all the pentagon contacts: geom_check.py (skins 0, 1 of D and I) and, for the octahedron, all pairs here.
3. Network panels: pieces drawn shrunk about their centres (factor 0.42), every piece and every bond drawn (DICTO 3 Dec: whole
   panels); the first panel of each Figure 8/9 row shows the set whole, unshrunk. Camera per row (per column in Figure 7) exactly along
   one five-fold axis, up y: the pentagon on that axis projects to the panel centre in every panel (computed offsets 0.00 px, logged).
4. Goldberg polyhedra drawn as the polar of the geodesic triangulation: faces flat (asserted x . p = 1); face counts equal to the bond
   network's (asserted); 12 pentagons on the same five-fold axes as the skin's (asserted); scaled to the mean radius of the piece centres
   (logged: 1.1909, 2.1135, 3.0985; C80 0.7532; C140 0.7728); drawn in the same view and fitting the pieces panel's frame (asserted).
   They are not drawn on the piece centres (the captions say orientation and scale only). Every corner marked by a dot in the row
   colour; N corners = N heptahedra asserted for every cage panel (60, 240, 540; 80, 140; 260, 380).
5. Pentagons coloured like the pieces: every pentagon of the bond network is ringed by five full pieces, no window piece (asserted,
   ring_check, for every skin with a polyhedron panel); every piece of a row has the row colour, window pieces the same hue paler.
6. Icosahedron build: skins 0 and 1 checked (C20, C80) but not drawn; Figure 8 row 1 is the geodesic (2,0) set (item 7).
7. Sets of classes (2,0), (2,1), (3,1), (3,2) (Figures 8, 9), all asserted in goldberg_scenes.py (chiral_row): hull has 10T + 2
   corners, 20T triangles, 12 of degree 5, the rest 6; shapes up to rotation, each tested for a mirror plane and, if handed, for its
   mirror image in the set (chiral_sets.handedness); 3 bonds at every piece, bonds = 3n/2; 12 pentagons + 10T - 10 hexagons;
   automorphisms of the plane network counted on its embedding, keeping + reversing orientation (flag method; controls run and asserted
   in goldberg_scenes.py: cube graph 24 + 24, dodecahedron graph 60 + 60): (2,0) 80 heptahedra, 2 shapes 20+60 (both with a mirror
   plane), 120 bonds, 12 + 30 faces, 60 + 60; (2,1) 140 heptahedra, 3 shapes 20+60+60 (2 with a mirror plane, 1 handed), 210 bonds,
   12 + 60 faces, 60 + 0; (3,1) 260, 5 shapes 20+4x60 (3 with a mirror plane, 2 handed), 390 bonds, 12 + 120 faces, 60 + 0;
   (3,2) 380, 7 shapes 20+6x60 (3 with a mirror plane, 4 handed), 570 bonds, 12 + 180 faces, 60 + 0; no handed shape has its mirror
   image in its set. Each Goldberg polyhedron drawn as the polar of the same triangulation (faces flat, not regular; mean piece-centre
   radius 0.7532, 0.7728, 0.7852, 0.7899).
8. Octahedron build: 8 heptahedra, 7 faces each (half-cubes), hull corners = the 24 vertices of the truncated octahedron (permutations of
   (0, ±1, ±2)), volumes add to 32 = its volume (asserted); bond network 8 pieces, 12 bonds, degree 3, its bonds exactly the pentagon
   contacts of the real pieces (all pairs clipped, no other contact of positive area), isomorphic to the cube graph (asserted).
9. Cube build: 24 pieces, 36 bonds, faces 6 squares + 8 hexagons (asserted); network isomorphic to the graph of the permutahedron of
   order 4, the truncated octahedron: chiral_sets.py.
10. Figure 10 (the cube build's network corresponds to the octahedron build's body, and the octahedron build's network to the cube;
    DICTO 3 Dec, "yes do both"; "oblique view for the cube"): left panel (octahedron body) camera down the 4-fold axis z tilted 6 deg
    about the horizontal axis (direction (0, sin 6, cos 6), up y), as before; middle (octahedron build's network, graph of the cube) and
    right (cube build's network) panels one camera 22 deg off the 4-fold axis z (azimuth 30 deg from y towards x; logged, angle
    asserted), up y, so that the cube and the square ring read as solid; each panel framed by its own extent, all three cells the same
    size on the card.

## Lean (Theorem 8 core, milestone M1; 3 Dec)
Lean 4 / Mathlib (v4.35.0-rc2), module `lean/Skins.lean` (library namespace `DictoHeptahedraProof`, on top of the #126 modules
Halves, Corollary, Shells, Tiling), with a Palomar-ready layout: `lean/Challenge.lean` (statements, `sorry`), `lean/Solution.lean`,
`lean/comparator.json` (24 theorems: the 7 of the #126 v1 entry and 17 new), `lean/formalization.yaml`, `lean/ENTRY-README.md`.
Not submitted to Palomar and not in a public repository. With Claude (Anthropic).
Contact of positive area (`areaContact`): three points not on a line in the intersection (for these convex pieces and faces the same
as an overlap of positive area; no area measure is used). Cone coordinates `coordMap o a b c x = o + x0 a + x1 b + x2 c`.
Proved (no sorry; `#print axioms`: propext, Classical.choice, Quot.sound only, for all 24 compared theorems and the 17 library ones):
- `areaContact_image_iff`: contacts of positive area are kept both ways by the affine coordinate map (edges independent);
  `coordMap_piece`, `coordMap_window`: the piece at n and the window piece at m are `half1`, `half2` moved by the lattice vector.
- Unit-cube contact lemma, in the whole lattice tiling: `pent_contact_iff` (a pentagon face of the piece at n and a pentagon face of
  the window piece at m overlap in positive area exactly when m = n - e_k); `pent_overlap` (the overlap is the hexagon
  1/2 <= sum t <= 3/2 on the plane x_k = n_k); `contact_in_pentagons` (it is the whole contact of the two pieces);
  `pent_piece_piece`, `pent_window_window` (two different pieces, or window pieces, never have overlapping pentagon faces).
- One cone: `skin_piece_window`; `section_eq` (the section of a member of skin d by the plane sum x = d + 1 is its up triangle,
  for a piece, or its down triangle, for a window piece); `skin_sections_cover` and `sections_no_overlap` (these triangles cover
  the triangle x >= 0, sum x = d + 1, without overlap: its cut into (d+1)^2); `skin_network` and `skin_network_real` (for two
  different members of skin d, a pentagon contact, and also any contact of positive area, happens exactly when their triangles
  share a side): the bond network of skin d in a cone is the dual graph of that subdivision.
- A wall between two cones (neighbour over the same two steps a, b, third step alpha a + beta b - gamma c, gamma > 0):
  `wall_piece_piece` (two pieces meet in positive area exactly when both sit on the wall in the same wall cell, and then their
  pentagon faces on the wall overlap); `wall_window_window` (two window pieces on the wall in the same wall cell meet in positive
  area, inside a triangle face; no pentagon face of a window piece takes part in any contact across the wall);
  `wall_piece_window` (a piece and a window piece of the two cones never meet in positive area).
Controls (all as expected): `lean/negative-controls/` each fails to compile: NegSkinsPent (window piece at n + e_k), NegSkinsLevel
(sections at sum x = d + 2), NegSkinsWall (gamma >= 0 allowed: fails at the step y2 = 0); the comparator (Lean kernel, NanoDa,
con-ron) accepts the Solution and rejects a Challenge with n + e_k in `pent_contact_iff`. Clean `lake build`, source rules
script, metadata parse, FINAL ok.
Agrees with the Python record above (skin_cages.py, geom_check.py); nothing false found. The Lean adds that the pentagon lemma holds
in the whole lattice tiling and that inside a skin every contact of positive area is a pentagon contact.
Left (not formalised): the gluing of all cones over a triangulated surface into one network (that cones without a common wall
meet at most along a ray is the paper's hypothesis); the identification of the dual of the subdivided triangulation with the
Goldberg polyhedron (Goldberg 1937; Caspar and Klug 1962; Coxeter 1971); M2 lattice refinement; M3 per-class certificates; M4
octahedron body and swap graphs; Steinitz (cited, out of scope).

## Lean, M1b: the whole build, the two builds from coordinates, counts, C20/C80/C60/C240 (3 Dec)
New modules (copies in `lean/`): `Glue.lean` (gluing the cones), `ZPhi.lean` (exact `ℤ[φ]`), `BuildData.lean` (generated by
`lean/scripts/gen_builds.py`), `Builds.lean`, `GPGraphs.lean`, `IsoDefs.lean`, `IsoData.lean` (found by
`lean/scripts/iso_find.py` from lists printed by `lean/scripts/Dump.lean`), `Iso.lean`. The entry compares 39 theorems
(24 before, 15 new). No sorry. All 39 use only axioms among propext, Classical.choice, Quot.sound (`ico_surface` and
`dod_surface` use propext only). The comparator (Lean kernel, NanoDa, con-ron) accepts the Solution. Not submitted, not public.
- `ClosedFan` is the cone-adjacency hypothesis: independent steps; across each wall a partner cone sharing two steps, with its
  third step strictly on the other side; any two non-partner cones separated by a linear form that vanishes at most along one
  edge ray.
- `global_network`: for any closed fan, two different members of skin d have a bond (pentagon contact) exactly when their
  small triangles share a side. So the bond network of skin d is the dual graph of the surface cut into (d+1)^2 triangles per
  face.
- `ico_closedFan`, `dod_closedFan`: the hypothesis is proved from exact coordinates for both builds, for any positive placement
  of the corners along their directions (so the true builds are included). Kernel-checked certificates in `ℤ[φ]`:
  - a determinant per cone;
  - per wall, Cramer coefficients with `Δ > 0`, `G > 0`;
  - for every other ordered pair, a separating plane through the centre (cross product of two corner directions, or a
    direction). There are 320 such pairs for I and 3360 for D.
- `ico_surface`, `dod_surface` check that the data are the 20 faces of the icosahedron and the 60 triangles (face centre, edge)
  of the pentakis dodecahedron.
- `ico_network`, `dod_network`: the global statement for the two builds.
- Counts:
  - `ico_pieces`, `dod_pieces`: skin d has 20(d+1)^2 and 60(d+1)^2 members.
  - `ico_bonds`, `dod_bonds`: every member has exactly three bonds (`nbr_spec` lists them); there are 30(d+1)^2 and 90(d+1)^2
    bonds, for every d.
- `ico_skin0_C20`, `ico_skin1_C80`, `dod_skin0_C60`, `dod_skin1_C240`: graph isomorphisms of the bond graph with GP(1,0),
  GP(2,0), GP(1,1), GP(2,2).
  - These Goldberg graphs are built in Lean independently of the heptahedra: the dodecahedron and truncated icosahedron from
    exact coordinates (edges at the edge length), and the chamfer of each, with faces from exact outer normals.
  - The chamfer is the Goldberg–Coxeter operation GC(2,0) (Dutour Sikirić and Deza 2004). That is cited, not formalised.
  - Each isomorphism is a permutation found by search (networkx) and checked by the kernel (`isoOk`, `iso_of_check`).
- Controls: the three M1 controls, plus three new ones, all fail as expected:
  - NegFan: the icosahedron data with corner 0 reversed fails the certificate check.
  - NegIso: the C240 certificate composed with a transposition fails.
  - NegGlue: the global statement with all contacts of positive area in place of pentagon contacts is not proved.
    Window pieces of neighbouring cones meet along small triangles, as the Python record says.
- The comparator rejects a Challenge with `20 * (d + 2) ^ 2` in `ico_pieces`.
- Not formalised:
  - GP identification for d >= 2; the M1 Lean (`Skins.lean`) already proves the cut of one triangle into (d+1)^2.
  - The lattice refinement (M2), M3, M4.
  - The cube and octahedron builds.
  - Steinitz (cited).

## Lean, skins 2 and 3 and M4 (4 Dec)
Entry: 55 compared theorems, no sorry. All 55 use only axioms among propext, Classical.choice, Quot.sound. The comparator
(Lean kernel, NanoDa, con-ron) accepts the Solution. Not submitted, not public.

Skins 2 and 3 (`GCOps.lean`, `Iso.lean`, `IsoData.lean`, `FaceData.lean`):
- `ico_skin2_C180`, `ico_skin3_C320`, `dod_skin2_C540`, `dod_skin3_C960`: the bond graph of skin d is isomorphic to C180, C320
  (GP(3,0), GP(4,0)) and C540, C960 (GP(3,3), GP(4,4)). Together with skins 0 and 1, this matches the range checked in Python.
- Member numbering now works for every d (`tileList`, `tileCode` follow `skinTile`). The skin 0 and 1 certificates were
  regenerated for it.
- The Goldberg graphs are built independently, with no reference to the heptahedra:
  - start from the dodecahedron and the truncated icosahedron (coordinates, as before);
  - chamfer: C80, C240, C320 = chamfer of C80, C960 = chamfer of C240;
  - leapfrog: C180 = leapfrog of C60, C540 = leapfrog of C180.
  - Both operations act on a plane graph given with its faces.
  - Every stage is a table checked against its definition by the kernel (`pg*_eq`). Each is cubic with 12 pentagons, the rest
    hexagons (Python check).
  - Cited, not formalised: the chamfer and the leapfrog are the Goldberg–Coxeter operations GC(2,0) and GC(1,1), and they
    multiply the class as Eisenstein integers (Dutour Sikirić and Deza 2004). So (1,1)·(1,1) = class (3,0) and
    (3,0)·(1,1) = (3,3).
- Each isomorphism is a permutation found by networkx and checked by the kernel.
- Cost on 2 cores (CPUs 22-23) of the host:
  - clean `lake build`: 4 min 40 s, peak 16.6 GB (from `Iso.lean`: 2 min 40 s);
  - comparator with three kernels: 11 min 10 s, peak 0.84 GB.
  - Within the Palomar limits (32 GB; 330 min verify), so d = 3 was kept.

M4 (`OctBody.lean`, `OcData.lean` from `scripts/gen_oc.py`, `OcIsoData.lean` from `scripts/iso_find3.py`, `OcBuilds.lean`):
- `octBody`: the 8 half cubes of the octahedron with vertices ±3e_i form exactly the truncated octahedron
  |x_i| <= 2, |x0|+|x1|+|x2| <= 3.
- `octBody_disjoint`: two of the half cubes meet only on a coordinate plane.
- The octahedron build (8 cones) and the cube build (24 cones, tetrakis hexahedron) are closed fans from exact coordinates:
  `oct_closedFan`, `cub_closedFan`, `oct_surface`, `cub_surface`.
  - Certificate format: separation certificates may now also be a sum of two directions (`sepF0`, `v > w`). The octahedron
    needs it, for example the plane (0,1,1) between two faces sharing one vertex. The I and D data are unchanged.
- `oct_network`, `cub_network`: the global network theorem for these two builds.
- `oct_bonds`, `cub_bonds`: 8(d+1)^2 and 24(d+1)^2 members, three bonds each, 12(d+1)^2 and 36(d+1)^2 bonds.
- The swap (Figure 10), both graphs from coordinates:
  - `oct_skin0_Q3`: the octahedron build's body has the bond network of the cube;
  - `cub_skin0_truncOct`: the cube build's body has the network of the truncated octahedron, the permutohedron of order 4.
- Python on the Lean-printed networks:
  - octahedron skin 1: 6 squares + 12 hexagons;
  - cube skin 1: 6 squares + 44 hexagons, as in the paper.

M2 (lattice refinement) is not done. Without a formal definition of the class of a sphere triangulation, the statement "class
(h,k) cut into (d+1)^2 gives ((d+1)h,(d+1)k)" reduces to scaling a lattice vector. The real content is the definition: the
12 degree-5 vertices on the triangular-lattice net. That is open, and needs its own milestone.

## Lean, M3: every class (h, k), chiral classes (4 Dec)
New modules (copies in `lean/`):
- `Builds2.lean`: closed fans from a convexity certificate.
- `GPNet.lean`: GP(h,k) from the lattice net.
- `ClassData.lean`: generated by `scripts/gen_cls.py`.
- `ClassIsoData.lean`: generated by `scripts/iso_find4.py` from `scripts/Dump4.lean`.
- `ClassBuilds.lean`.

The sets (as in chiral_sets.py, re-implemented exactly):
- the class-(h,k) lattice points on the icosahedron are exact (T·P = U A + S B + R C in Z[phi]);
- cones from the centre are taken over the triangles of the convex hull of their projections to the sphere;
- the hull is found with scipy and then checked exactly by the kernel;
- classes (1,1), (2,0), (2,1), (3,1), (3,2): 60, 80, 140, 260, 380 heptahedra.

Proved for each class, `c11_*` to `c32_*`:
- `closedFan`: a closed fan, by `closedFan_of_convex`. Positions m_v D_v (integer m_v of about 10^6/|D_v|); every face plane has
  c_t > 0 and all other corners strictly inside. The separating form for any non-partner pair is c_{t'} n_t - c_t n_{t'}
  (gauge argument). Incidence lists show that non-partners share at most one corner. This replaces N^2 separation tables.
- `network`: the global network theorem.
- `bonds`: N(d+1)^2 members, three bonds each.
- `body_GP`: the body's bond network is isomorphic to `gpNet h k`. This is GP(h,k) as the dual of the class-(h,k) geodesic
  triangulation, computed in Lean from the triangular-lattice net on the icosahedron (Goldberg 1937; Caspar–Klug; Coxeter).
  - It is a definition. No Goldberg–Coxeter operation is cited.
  - In Python it is cubic, with 12 pentagons and 10T-10 hexagons.
  - A graph isomorphism does not distinguish GP(h,k) from GP(k,h).
- So the chiral classes give C140, C260, C380.

All 20 theorems use exactly propext, Classical.choice and Quot.sound.

Cost and the Palomar entry:
- The class certificates take 8 min, with a 21.7 GB peak (one Lean process), in the library build.
- With them in the compared entry (75 theorems), the comparator's con-ron replay was killed by the OOM killer: job memory peak
  43.9 GB after 35 min, above Palomar's 32 GB.
- So the class theorems are proved in the library but not compared. The entry compares 55 theorems:
  - clean build 11 min 20 s, largest single process 21.7 GB;
  - comparator 11 min 01 s, three kernels accept;
  - whole job peak 30.1 GB (systemd scope; this includes the build's parallel processes, so the comparator's own peak is not
    separated).
- Next step: run the comparator alone in its own memory-capped scope to get its peak. Then cut the kernel cost of the class
  certificates (smaller multipliers, a per-face incidence check instead of per-vertex pairs) or put M3 in a second entry.

## Lean, slimmer certificates and the Palomar measurement (4 Dec, in progress)
- The checks can now be split into blocks of 20 items, each its own declaration, combined by `all_range_of_blocks`:
  `isoT`, `chkCoreT`, `chkConvT`, `chkIncT`, `chkIncV`.
- `ClassBuilds.lean` now uses these blocks.
- Smallest convexity multipliers that pass the exact check: 100 for classes (1,1), (2,0), (2,1); 300 for (3,1); 1000 for
  (3,2). These replace 10^6.
- Library build on 2 cores: largest single process now 16.5 GB (`Iso.lean`), down from 21.7 GB.
- Entry: still 55 compared theorems (local entry commit 1061c82). Build, axioms and the controls pass.
- Open problem, the 75-theorem variant (`scripts/Challenge75-draft.lean`, `scripts/Solution75-draft.lean`): the Solution
  cannot yet bridge `gpNet` to the library. Elaborating `rfl : netTris = DictoHeptahedraProof.netTris` (at function level)
  times out, just as the earlier kernel `decide` on the equality did.
- Queued: the Palomar-style measurement `scripts/palomar55.sh`. It runs a fresh clone of the entry with a clean build and the
  three-kernel comparator in one 32 GB cgroup on CPUs 0-15. It starts when l20-palomar3 ends; its log is
  `hepta126-palomar55.log`.

## Palomar admissibility (4 Dec 2026)
- hepta126-palomar55 (fresh clone of the entry at 1061c82, 55 theorems, 16 CPUs, 32 GB cgroup): clean `lake build` 501 s,
  cgroup peak after the build 16.7 GB (largest process 16.5 GB); the comparator was then killed by the kernel OOM killer inside
  its own 32 GB cgroup about a minute after it started (con-ron runs first, 16 workers): the entry as it stands does NOT fit
  Palomar's 16-CPU / 32 GB runner. Next: hepta126-decl measures each kernel-decided declaration alone in con-ron
  (--jobs=1), to split those over about 1.6 GB (rule from the length-20 work: peak about 16 x largest + 4-5 GB).
- hepta126-decl (FINAL ok; con-ron alone, --jobs=1, per declaration, 12 GB cage): isoD3_check killed at 12 GB, dod_check 11.6 GB,
  isoD2_check 7.7, pg540_eq 7.7, pg960_eq 5.5, isoD1_check 3.9, isoI3_check 2.9, cub_check 1.6, tiPoly_ok 1.4, isoD0_check 1.3,
  ico_check 1.15, pg60_eq 1.1, isoI2_check 1.0; the rest below 1 GB.
- split_certs.py (statements unchanged): dod_check from 12 blocks of 5 cones; isoD1, isoI3, isoD3 from blocks of 40 members,
  isoD2 from blocks of 45; pg540_eq and pg960_eq from n, nb and faces, the lists entry-blockwise (list_eq_of_blocks,
  pg_eq_of_parts). hepta126-split (build in the measurement clone 486 s, largest process 11.9 GB; all 55 theorems on standard
  axioms, the four *_surface theorems on propext alone, which the old exact-match check miscounted): dod blocks 1.15 GB each,
  iso blocks at most 1.22 GB, but pg blocks of 60 entries grow with the index to 2.4 GB (each entry recomputes face offsets).
  Next: pg blocks of 20 entries.
- hepta126-split2 (FINAL ok; pg blocks of 20 entries): incremental build 262 s; 55 of 55 theorems on standard axioms (or
  propext alone); 131 pg declarations alone in con-ron: largest block 1.27 GB (pg960 faces, last block); pg960_eq with its
  whole closure 1.30 GB at --jobs=1 (con-ron frees between declarations, so the blocks do not add up). Heaviest declarations
  of the closure now: blocks near 1.15-1.3 GB, cub_check 1.6 GB, tiPoly_ok 1.4 GB.
- Entry commit 663e06f (local): split certificates copied from the measurement clone, README (known/new with Goldberg 1977 and
  1978, interest, sources checked, files, build and controls, authorship; Proposition 9 numbering; M3 scope; closed fans for
  all four builds), formalization.yaml (Goldberg sources, description, scope), Challenge module doc (version 2 DOI, Theorem 8,
  Goldberg), CI workflow. Gates: hepta126-gateA (16 CPUs, 32 GB, controls palomar_gate_controls.txt), then hepta126-gateB
  (4 CPUs, 32 GB). M3 stays library-only (gpNet bridge open; con-ron 43.9 GB earlier).
- Gate A (job hepta126-gateA FINAL ok; commit 663e06f3ddcfb3943bb63108c2ddc6f3c968e0b9, fresh clone, CPUs 0-15, 32 GB cgroup):
  metadata ok (Palomar parser), README link ok, sources ok, no native_decide; clean build 508 s (largest process 11.9 GB);
  axioms: 55 of 55 within propext, Classical.choice, Quot.sound (four *_surface theorems on propext alone); comparator 504 s
  (con-ron 1 min 32 s, NanoDa 1 min 24 s, Lean kernel 5 min 8 s), "Your solution is okay!"; build + comparator 1012 s =
  16 min of the 330-min allowance; cgroup peak 23.6 GB (32 GB cap). Before the split the same measurement was OOM-killed.
  The controls file had not been copied to the host, so the controls ran separately (hepta126-controls); the gate script
  now fails when its controls file is missing.
- hepta126-controls (commit 663e06f, in the gate A clone): the comparator rejects all three changed statements (n + e_k in
  pent_contact_iff, (d + 2)² in ico_pieces, skin 2 in dod_skin3_C960), 26-27 s each. Its final line reads FAIL only because the
  source check, rerun in the reused clone, saw the gate's own scratch file .gate.ax.lean (absent in a fresh clone).
- Gate B at 4 CPUs (job hepta126-gateB FINAL ok; commit 663e06f, fresh clone, CPUs 16-19, 32 GB cgroup): build 622 s (largest
  process 11.9 GB), axioms 55 of 55, comparator 707 s (con-ron 3 min 44 s, NanoDa 1 min 38 s, Lean kernel 6 min 2 s),
  "Your solution is okay!"; build + comparator 22 min; cgroup peak 10.3 GB (so it would also pass a 16 GB cap).

## #126 Version 3: Theorem 10 (the star law) added to the entry (4 Dec)
- Entry commit 060f8f7 (local): module `Stars` and 8 new compared theorems (63 in all): `cornerAt_eq_third`, `tetra_eq_cut_union`,
  `volume_cornerAt`, `volume_cutTet`, `fcc_star_cover`, `fcc_star_disjoint`, `fcc_star_walls`, `fcc_star_card` (record in
  studies/2026-12-04-star-law/README.md). README, formalization.yaml (source = all-versions DOI until Version 3 has its own), Challenge
  module doc. Mirror copies in `lean/` updated (Challenge, Solution, comparator.json, formalization.yaml, ENTRY-README.md, Stars.lean).
- palomar_gate_controls.txt: two new comparator controls (`9 *` in `volume_cornerAt`, `card = 1` in `fcc_star_walls`).
- Gate A (job hepta126-gateA3 FINAL ok; commit 060f8f77652f2efa1035fa6aecd04733ff53207b, fresh clone, CPUs 0-15, 32 GB cgroup):
  metadata ok (Palomar parser), README link ok, sources ok, no native_decide; clean build 515 s (largest process 11.9 GB); axioms
  63 of 63 within propext, Classical.choice, Quot.sound (four *_surface on propext alone); comparator 623 s (con-ron 1 min 38 s,
  NanoDa 1 min 32 s, Lean kernel 6 min 41 s), "Your solution is okay!"; build + comparator 1138 s = 18 min of 330; cgroup peak
  23.7 GB (32 GB cap). Controls: all five changed Challenge statements rejected (38-39 s each). Gate B not rerun.
- 4 Dec: #126 Version 3 released (10.5281/zenodo.24822634). Lean entry source set to it (commit f8a5d25, on 44b45a5; statements unchanged). Gate A on f8a5d25 (job hepta126-gateA4; fresh clone, 16 CPUs, 32 GB): build 509 s, comparator 627 s (three kernels accept), 18 min, peak 24.3 GB, 63 of 63 standard axioms, five controls rejected, FINAL ok. Public repository https://github.com/DICTOR-Master/heptahedra-carbon-cages-lean (main = f8a5d25). Not submitted (after #127 clears review). Submission data in PALOMAR-SUBMISSION-SUMMARY.md.
- 4 Dec: Palomar refused the submission of f8a5d25 (run 47337351234): Challenge.lean 1,180 lines, over the 1,000-line hard cap. Commit 8ea5c38b4af5ad353a7bcece45fb498cfd8342c6 removes its blank lines only (937 lines; statements and comparator list unchanged; palomar_source_check.py FINAL ok). Gate A on 8ea5c38 (job hepta126-gateA5; fresh clone, 16 CPUs, 32 GB): build 827 s, comparator 1008 s (three kernels accept), 30 min, peak 22.3 GB, 63 of 63 standard axioms, five controls rejected, FINAL ok. Public main = 8ea5c38. Not resubmitted (DICTO submits).
