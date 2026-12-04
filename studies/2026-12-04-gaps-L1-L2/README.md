# Leads L1 and L2 of the 4 December cross-check: the PHE as GP(3,0), and the dodecahedron body's contacts against C60's bond centres

DICTO (4 Dec 2026): "1 2 and 6 ok go ahead" (leads of studies/2026-12-04-crosscheck-week). With Claude (Anthropic).

Known: #39 says the DICTO PHE has the face counts of the Goldberg polyhedron GP(3,0) (12 pentagons, 80 hexagons); #126
Theorem 8 says the skins of the icosahedron build have the networks of GP(d+1, 0), skin 2 that of GP(3,0) (C180); #95 proves the
cut OG's 90 corners are the 90 bond centres of C60 (measured to 1e-10 there); #126 Theorem 8 says the 60 heptahedra of the
dodecahedron body meet in 90 whole pentagons, one per C60 bond. New here: L1, the PHE has exactly the graph of GP(3,0), the same
network as skin 2; L2, the contact pentagons are NOT at C60's bond centres: only the 30 across the dodecahedron's edges lie on bond
rays. Question answered: are these two coincidences of counts also coincidences of structure? L1 yes (graph), L2 no (points).

## L1. Verdict: CONFIRMED. The PHE's corner-edge graph is GP(3,0), isomorphic to #126's icosahedron skin 2.

Which graph is the cage: the PHE's own corner-edge graph (180 corners = atoms, 270 edges = bonds, cubic). Its dual
(face-adjacency, 92 nodes) is the geodesic triangulation, not the cage (the lead's wording "dual graph" is corrected here).

- PHE rebuilt exactly in Q(sqrt5): OG (#39's construction, exact_upward.py lines 15-31) and two exact UP steps (exact_cycle.step):
  180 corners, 270 edges, 92 faces = 12 pentagons + 80 hexagons, every corner of degree 3, Euler 2. Edges exact: two corners are
  joined iff they lie on two common exact faces.
- GP(3,0) built independently, purely combinatorially: the icosahedron's 20 triangles each cut into 9 (integer barycentric
  labels); GP(3,0) = the triangle-adjacency graph: 180 atoms, 270 bonds; triangulation corners of degree 5 (12) and 6 (80).
- networkx VF2++ (Juttner and Madarasi 2018) on the integer-labelled graphs:
  PHE ~ GP(3,0): True; #126 I skin 2 (#126's own skin_cages.skin_graph) ~ GP(3,0): True; PHE ~ I skin 2: True;
  PHE graph automorphisms: exactly 120; planar faces of the abstract PHE graph {5: 12, 6: 80}.
- Positive controls: GP(1,0) ~ I skin 0 and ~ the dodecahedron from coordinates; GP(2,0) ~ I skin 1; GP(1,1), the truncated
  icosahedron built exactly (corners (2u+v)/3, edges at squared length 4/9), ~ D skin 0. All True.
- Negative controls (all False, as required): the PHE graph after one degree-keeping edge switch ~ GP(3,0); the PHE's dual
  ~ GP(3,0); GP(2,0) ~ GP(3,0).

The direct isomorphism also checks #126 Theorem 8 for skin 2 without the uniqueness argument used there (the only icosahedral
fullerene with T = 9 is GP(3,0)).

## L2. Verdict: NOT CONFIRMED (closed with a negative answer). The contacts are not C60's bond centres up to similarity.

Frame: the standard icosahedron (0, +-1, +-phi); C60 its regular truncation; bond centres = its 90 edge midpoints, all at squared
radius 3/2 + sqrt5/2. The dodecahedron = the icosahedron's 20 face centroids (common centre and axes; C60's pentagons over the
dodecahedron's face centres, as the skin-0 network requires). #126's build (Theorem 7): tetrahedra (O, Fc, Va, Vb), steps
(2/3)X_i, body piece {0 <= s_i <= 1, s1+s2+s3 <= 3/2}; its face on each wall s_k = 0 is the pentagon (0,0), (1,0), (1,1/2), (1/2,1),
(0,1) in (s_i, s_j): area 7/8, area centroid (19/42, 19/42), corner average (1/2, 1/2).

- 90 contact pentagons, each shared exactly by 2 cones (exact corner sets): 30 across the dodecahedron's edges (wall O, Va, Vb),
  60 inside a face (wall O, Fc, V).
- Across-edge contacts: all 30 on the 30 hexagon-hexagon bond rays (the twofold axes), squared radius 1444/3969 + 5776 sqrt5/35721.
- In-face contacts: 0 of 60 on any bond ray. The exact cos^2 of the angle to the nearest bond ray is 17/27 + 22 sqrt5/135
  (not 1; about 4.43 degrees). Squared radius 3610/11907 + 7942 sqrt5/59535.
- The two kinds lie on two spheres: squared radius ratio in-face / across-edge = 3/2 - 3 sqrt5/10 (about 0.8292), while all 90 bond
  centres lie on one sphere. So no scale maps the contacts onto the bond centres: False for area centroids, False for corner
  averages, False in every coordinate permutation of C60 (the other icosahedral orientation on the same axes). Since every centre
  of a contact pentagon that respects its mirror symmetry lies on the line s_i = s_j, the ray test fails for any such choice.
- Positive controls: (i) #95 made exact: the cut OG (OG minus its 12 apexes; 90 corners, faces 60 triangles + 20 hexagons +
  12 pentagons) equals C60's bond centres exactly, scale lambda^2 = 1, in #39's frame (identity permutation): True. (ii) The 30
  across-edge contacts on the hexagon-hexagon bond rays: True.
- Negative control: one cut-OG corner moved by 1/1000 along x no longer matches: False, as required.

What remains true: the network (one contact per bond, #126 Theorem 8) is C60's; the positions are not #95's bond centres.
Not tested: whether the contacts sit at the bond midpoints of some other icosahedral C60 (for example one with atoms at the piece
centroids); that is a different question.

## Proposals (L1 only; L2 gives no link to add)

For #39, next version (one paragraph, where the PHE's face counts are stated): "The PHE is a Goldberg polyhedron GP(3,0) in the
full sense of its network: its corner-edge graph is isomorphic to GP(3,0) (C180), checked on the exact incidences against GP(3,0)
built from the icosahedron cut into nine triangles per face, with 120 graph automorphisms. Of its faces, the 12 pentagons and 20 of
the 80 hexagons are regular; the other 60 hexagons are not. The same network is the skin 2 of the icosahedron build of the DICTO
Heptahedra (#126, Theorem 8): 180 heptahedra, one per corner of the PHE."

For #126, next version (one paragraph, in Theorem 8's discussion): "For the icosahedron build, skin 2 is checked directly
isomorphic to GP(3,0) built from the subdivided icosahedron, not only by the uniqueness of the icosahedral fullerene with T = 9.
Its network is the corner-edge graph of DICTO's PHE (#39), an exact solid two antipedal steps above the Ogdoecontahedron, so the
180 heptahedra of skin 2 stand one for each corner of the PHE. The dodecahedron body's 90 contacts are C60's bonds as a network
only: the 30 across the dodecahedron's edges lie on the twofold axes with C60's hexagon-hexagon bond centres, but the 60 inside
the faces are off the pentagon-hexagon bond rays (cos^2 = 17/27 + 22 sqrt5/135) and on a smaller sphere, so they are not the
bond centres of #95."

Credits for these paragraphs: Goldberg (1937) for GP(h,k) (already cited in #39 and #126); networkx VF2++ (Juttner and
Madarasi 2018) for the isomorphism test; Kroto et al. (1985) for C60 (already in #95).

## Sources checked (crosscheck.py, terms GP(3,0), C180, bond centre, DICTO PHE, midpoints of the edges of a truncated icosahedron)
#39 (PHE, face counts of GP(3,0), refs Goldberg 1937 and the Goldberg polyhedron page); #95 (bond centres, Kroto et al. 1985);
#126 (C180 in Theorem 8); the Dictonary entries D46 (PHE) in all editions; the Concordance gap rows L1, L2 and strand 2 (cut OG at
the bond centres). The Dictonary's "C180's 80 hexagons, not a Goldberg polyhedron" is about the fractal surface of another entry
(fullerene_surface.py), not the PHE: no conflict.

## Files
scripts/common.py (exact OG, hull faces, icosahedron), scripts/l1_phe_gp30.py, scripts/l2_contacts_c60.py;
logs/l1_phe_gp30.out, logs/l2_contacts_c60.out (both FINAL ok); data/l1_phe_gp30.json (PHE exact corners and edges, results),
data/l2_contacts_c60.json. Run on the compute host as job gapsL12 (FINAL ok), 4 Dec 2026.
