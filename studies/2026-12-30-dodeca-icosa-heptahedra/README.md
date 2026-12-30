# Dodecahedron and icosahedron DICTO Heptahedra: is there a common link like the cube-octahedron one? (30 Dec 2026)

PURPOSE. DICTO, 30 Dec 2026 ("yes start the dodecahedron icosahedron study now"): for the cube, octahedron and truncated
octahedron there is one link. The octahedron's DICTO Heptahedron is half a cube. Eight of them make the truncated octahedron.
The cube filling and the truncated-octahedron filling use the same pieces, grouped in twos or in eights. Is there a link of
the same kind for the dodecahedron (D) and icosahedron (I) heptahedra? Questions 1-5 come from the coordinator's brief.
Question 6 adds DICTO's "maybe the perfected C60 is the common link" and his clarification (e), "made of one type of
heptahedra". Each question gets PROVED, EXCLUDED or OPEN (with the obstacle named). The C/O case is the control throughout.

KNOWN (background, not redone): study 2026-11-30-heptahedron-spacefiller. Term: a DICTO Heptahedron is a centre tetrahedron of a
Platonic solid with its three outer corners cut at 1/3 parallel to the opposite faces, centre corner kept. LEAN M2a: each piece
is half of the parallelepiped on (2/3)(X_i - O); its point reflection is the other half. HULLS: I = half the prolate golden
rhombohedron; D = half a parallelepiped 1.3764, 1.7321, 1.7321 / 37.38, 37.38, 41.81 deg. Golden zonohedra (rank 20 etc.).
Pitted truncated icosahedron (20 I pieces). ICOSAHEDRON HULL = canonical C60. DODECAHEDRON HULL: 32 faces on the C60
directions, depth ratio 0.868 (matched exactly here: 0.868362). Dehn notes. 3D Penrose tiling by halves. The half-cube
two-groupings section (written the same day by another agent in that README) is the C/O model.

NEW HERE (exact, Q(sqrt5), scripts/dodeca_icosa.py on the compute host, results/dodeca_icosa.out: 71 PASS, FINAL ok, 31 s):
the D-parallelepiped axes and its exact relation to the I parallelepiped; where the D cell can and cannot be a zonotopal cell;
the exact hulls and pits of the D, I, C, O bodies; the 32-direction family and where each hull sits in it; the impossibility
of the two groupings at once for D, I (and for C), with O as the only case that works; a one-type flat heptahedron filling the
truncated icosahedron (the canonical C60), with three other candidates counted and excluded.

Coordinates: icosahedron vertices = cyclic permutations of (0, +-1, +-phi). Dodecahedron vertices = (+-1, +-1, +-1) and cyclic
(0, +-phi, +-1/phi), so each dodecahedron face faces an icosahedron vertex (dual alignment, checked). Octahedron +-e_i;
cube (+-1, +-1, +-1).

> **Name (DICTO decision 1a, 30 Dec 2026):** the flat C60 piece is the **C60 Heptahedron**; its earlier name was Cleo-IcosF, his name from earlier the same day (this README uses the new name since the naming decisions of 30 Dec).

## Q1. The D parallelepiped

PROVED. The tetrahedron is O, C (face centre), v, v' (adjacent vertices of that face). Example:
C = (-(5+3sqrt5)/10, 0, -(5+sqrt5)/10), v = (-phi, -1/phi, 0), v' = (-phi, 1/phi, 0). Edges of the parallelepiped =
(2/3)C, (2/3)v, (2/3)v'. |C|^2 = (5+2sqrt5)/5 = r^2, |v|^2 = |v'|^2 = 3 = R^2. Angles exactly: cos^2(C,v) = cos^2(C,v') =
(5+2sqrt5)/15 (37.3774 deg), cos^2(v,v') = 5/9 (41.8103 deg).
- Axes: C lies on a FIVE-FOLD axis (an icosahedron vertex direction). v and v' lie on THREE-FOLD axes (icosahedron face
  centres). There are no two-fold edges.
- Similar to a golden rhombohedron: EXCLUDED (unequal edges, r != R). Affinely related: trivially yes, as every
  parallelepiped is. The useful form is the exact linear relation in Q5 below.
- Zonohedral cell (fine zonotopal tilings, where every cell is the parallelepiped on three generators): EXCLUDED in every
  golden zonohedron, checked over all 42 subsets of 3 to 6 five-fold axes (prolate rhombohedron, Bilinski, rhombic icosahedron,
  triacontahedron). Also excluded in Kepler's rhombic dodecahedron (4 three-fold axes of an inscribed cube), in the zonohedron
  on the 10 three-fold axes (90 faces, the rhombic enneacontahedron: MathWorld, "the equilateral zonohedron constructed from
  the 10 diameters of the dodecahedron"), in the one on the 15 two-fold axes, and in the 5+2-fold and 3+2-fold mixes. Reason:
  a D cell needs one five-fold and two three-fold generators at length ratio r : R. It does occur in the 16-vector zonohedron
  on the dodecahedron's own 6 face-centre vectors (length r) and 10 vertex vectors (length R): exactly 30 D cells, so
  60 D pieces, among 500 cells. With the five-fold vectors at any other length, there are none. So the D cell belongs to a
  mixed five-fold/three-fold star, not to the golden (five-fold) one.

## Q2. Sixty D pieces round the centre, compared with twenty I pieces

PROVED (hull exact: every piece vertex satisfies the 32 planes, and every vertex of that polytope is a piece vertex).
- D body hull = the dodecahedron with each vertex cut off by the plane through the 1/3 points of its three edges. That is
  12 decagons + 20 equilateral triangles, 60 vertices, 90 edges. The decagon sides alternate a/3 (the middle thirds of the
  30 edges) and phi a/3 (the 60 triangle sides). This is NOT the Archimedean truncated dodecahedron, which would need the cut
  at 1/(2+phi) = 0.2764 of the edge, not 1/3. It is "the truncated dodecahedron cut at 1/3", non-uniform.
- D pits (exact, dodecahedron edge 2/phi): 12 face-centre pits, each a pentagonal pyramid with apex 2C/3 (depth r/3) under a
  pentagonal hole of 1/3 size, volume (5+sqrt5)/162 each. 20 vertex pits under the hull triangles (tip 2v/3, depth 0.4303),
  volume 8sqrt5/405 each, open also through three triangular notches in the neighbouring decagons. Hull (250/27 +
  182sqrt5/81) = body (80/9 + 16sqrt5/9) + pits, exactly; body/hull = 0.9006.
- I body hull = the Archimedean truncated icosahedron (the vertex set equals the standard one, scaled). There are 12
  pentagonal pits of volume (5+3sqrt5)/162 at the vertices, and the 20 hexagons are full. Body/hull = 0.9471.
- CONTROL: O body = the truncated octahedron itself (body = hull, pit volume 0). C body hull = the cube cut at the 1/3 points
  of its edges (6 octagons + 8 triangles, sides 2/3 and 2sqrt2/3 alternating, not Archimedean), with 6 face-centre pits
  (4/81) and 8 vertex pits (2/81).
- Duality: EXCLUDED as polar duals. The D hull and the I hull both have 32 faces and 60 vertices, and duals would swap the
  two counts. The control is the same: the C hull and O hull have 14 faces and 24 vertices each, not duals either. The
  correspondence is that of the parents. The D body is the face-parent body (pitted, non-uniform 1/3 truncation of the
  parent), like C. The I body is the vertex-parent body (Archimedean truncation), like O. The D face-centre pits and the
  I vertex pits lie on the same 12 five-fold axes.

## Q3. The same pieces grouped two ways in one filling

EXCLUDED for D and I (also for C); it works only for O. Statement: there is no tiling of space, periodic or not, by D pieces
(with any other tiles) in which every D piece lies both in a 60-piece cluster round its uncut corner and in a parallelepiped
made of it and one other convex tile. The same holds for I with 20-piece clusters.
Proof.
(i) LEMMA (exact, all four pieces): if P u Q = a parallelepiped R with P, Q convex and interiors disjoint, then P = R cap
   (a half-space). P has 7 faces, so it keeps all 6 faces of R, which come in 3 parallel pairs. Each piece has exactly 3
   parallel pairs (pentagon_i || triangle_i), and its hexagon is parallel to no face (checked). So the cut face is the
   hexagon and R = the M2a hull. The partner is therefore the point reflection -P + t' (a congruent piece) with its uncut
   corner at O + t, where t = (2/3)(A + B + C).
(ii) That partner lies in a cluster centred at its own uncut corner. So the set of cluster centres is closed under adding
   every t of the body, and opposite faces give -t. It therefore contains a translate of the Z-module spanned by the t's.
(iii) Rank of that module over Q (exact): D 6, I 6 (C 3, O 3). A finitely generated subgroup of R^3 of rank > 3 is not
   discrete. So two clusters would have centres closer than twice the radius of a ball round the centre that each cluster
   contains. Their interiors would overlap, a contradiction.
CONTROL O: the module is the bcc lattice, covolume 32/27 = the body volume, density exactly 1. That is the truncated
octahedron tiling, in which the half cubes pair into cubes across the hexagons (the half-cube section of the 30 Nov study).
C: rank 3, but the module is (2/3)Z^3 with covolume 8/27 against a body volume of 64/9, density 24 > 1, so it is impossible.
The Dehn invariant cannot decide this: every piece and every cluster has Dehn invariant 0. The rank argument does decide it.
The lemma also covers partners such as the oblate half or I pieces: any convex partner is forced to be the M2a half.

## Q4. One piece doing for D and I what the half-cube does for C and O

EXCLUDED, within three-corner-cut tetrahedra assembled round their common uncut corner.
- A piece that is half a golden rhombohedron has, by the lemma, its three edges along five-fold axes at equal length,
  pairwise at cos = +1/sqrt5 (prolate) or -1/sqrt5 (oblate). Round a common corner the tetrahedra cover a sphere by
  equilateral spherical triangles with angles exactly 72 deg (prolate) or 144 deg (oblate), checked exactly
  (cos^2 = (3-sqrt5)/8 and (3+sqrt5)/8). A vertex lying inside another triangle's edge would need 180 = 72a + 144b,
  which is impossible, so the covering is edge-to-edge. Edge lengths differ (63.4 vs 116.6 deg), so the two kinds cannot
  mix. 360/144 is not an integer, so oblate alone is impossible. Prolate alone, five at a vertex, gives only the
  icosahedron's 20 face cones. So the only such cluster is the I body. No golden half builds the D body (whose cones span
  five-fold + three-fold axes).
- For I there is a split. The I piece is half the golden rhombohedron and 1/20 of the PITTED truncated icosahedron. The C60
  Heptahedron (the flat face-cone piece of Q6(e)) is 1/20 of the truncated icosahedron itself. It has NO parallel faces (exact), so it is not half
  of any parallelepiped. In the O case one piece does both jobs because the octahedron's axes are orthogonal: the 1/3 cut
  parallel to the opposite face and the cut perpendicular to the axis are the same plane. For I they differ (Q6(e)).

## Q5. Duality between the D and I parallelepipeds

PROVED, exactly. Take the I edges X1, X2, X3 (icosahedron face) and X4 (the vertex across edge X1X2). Then X3 + X4 = c(X1 +
X2) with c = 1/phi, and
  C = lambda X1, v = mu (X1 + X2 + X3), v' = mu (X1 + X2 + X4) = mu (phi X1 + phi X2 - X3),
  lambda = (5+sqrt5)/10, mu = (3-sqrt5)/2 = 1/phi^2,  det(C,v,v') = -lambda mu^2 (2 + c) det(X1,X2,X3), |ratio| = (5-sqrt5)/10.
So the D parallelepiped is spanned by one edge of a prolate golden rhombohedron and the long body diagonals (the three-fold
axes, normal to the I pieces' hexagons) of the two prolate rhombohedra sharing the face X1X2. CONTROL: the C piece is exactly
(F, X1+X2+X3, X1+X2+X4) on octahedron vertices, with c = 0 (X3 + X4 = 0). Same formula, so C : O = D : I through one rule.

## Q6. DICTO: "maybe the perfected C60 is the common link"

Family: the solids with 12 face planes on the five-fold axes and 20 on the three-fold axes (the C60 directions). Each member is
fixed by the support ratio rho = (five-fold plane distance)/(three-fold plane distance). Exact rho^2:
dodecahedron (5+2sqrt5)/15 = 0.631 < D HULL 0.754053 (rho 0.868362) < icosidodecahedron (15-3sqrt5)/10 = 0.829 <
TRUNCATED ICOSAHEDRON (65-22sqrt5)/15 = 1.054 (rho 1.026532) < icosahedron 15-6sqrt5 = 1.584. Below the icosidodecahedron the
members are decagons + triangles; above it they are pentagons + hexagons (C60 type), checked at each point.
- (a) The D hull has the 32 C60 face directions, but it lies on the truncated-DODECAHEDRON side of the icosidodecahedron
  (decagons + triangles). It is NOT a C60-type solid, and not canonical (its edges lie at two distances from the centre). The
  I hull is the Archimedean truncated icosahedron. It is canonical (all 90 edges tangent to one sphere, checked), so it is the
  "perfected" C60.
- (b) No C60 member has 32 planes that both bodies touch, EXCLUDED: touching all 32 planes fixes rho, and the two rhos
  differ. Scaled so the three-fold planes match, the D body lies inside the truncated icosahedron and touches only the 20
  hexagon planes. Scaled so the five-fold planes match, it sticks out through the hexagon planes.
- (c) The same hull at one scale: EXCLUDED, for the same reason (all 32 planes are facets of both hulls, so equal hulls would
  need equal rho).
- (d) CONTROL: same pattern. Cube 1/3 < C HULL 27/49 < cuboctahedron 3/4 < TRUNCATED OCTAHEDRON = O body 4/3 < octahedron 3.
  The C hull has the 14 directions of the truncated octahedron, but it is a truncated-cube type (octagons + triangles).
- (e) ONE TYPE OF HEPTAHEDRON FILLS THE C60, FLAT: PROVED. Piece (the C60 Heptahedron) = the truncated icosahedron cut by the three planes
  (O, X_i, X_j) of an icosahedron face cone, that is, centre + 1 hexagon + three fifths of pentagons. It is exactly 7 faces:
  3 triangles (the pentagon fifths), 3 pentagons (the lateral planes, each through O, two pentagon centres and a hex-hex
  edge), 1 hexagon. It has 10 vertices, the face vector of the DICTO Heptahedra. 20 copies fill the truncated icosahedron
  exactly: 20 x (25/54 + 43sqrt5/270) = 250/27 + 86sqrt5/27. They are direct copies with no mirror images: the piece has the
  three mirrors of its face (checked), and the 60 rotations act transitively on the 20 faces. The I piece has no pits (DICTO 30 Dec: its three corners are cut by triangles, which
  give the hexagon; the pits belong to the 20-piece body). The C60 Heptahedron (this flat piece) contains the I piece; the difference per piece is 3/5 of one of the body's pentagonal pits. Equivalently, it is the
  icosahedron's face tetrahedron with each outer corner cut by the plane through the 1/3 points of the two outer edges, but
  PERPENDICULAR to the axis (it meets OX at t = (2 + 1/sqrt5)/3 = 0.8157) instead of parallel to the opposite face (t = 2/3).
  The same holds for other C60-type members (checked at pentagon depth x 97/100 and x 103/100: still 7 faces, 20 fill).
  CONTROL: on the octahedron the same rule returns the O piece itself (TO cap octant, same 10 vertices): the two cut rules
  coincide there.
  Other candidates checked (exact): the 60-piece vertex cone (centre + 1/5 pentagon + two 1/6 hexagons) has 6 faces, all
  quadrilaterals (the coordinator's hand count is right); its 120 halves have 5 faces; the D-type cone in the truncated
  icosahedron (over one five-fold and two adjacent three-fold axes, 60 pieces) has 6. On the D side the flat piece of the
  D hull (D hull cap the cone (C, v, v'), 60 pieces) has 6 faces, and so does the C-hull control. So the one-type flat heptahedron
  (the C60 Heptahedron) exists only on the I (vertex-parent) side, as on the O side.
  Not decided here: whether this flat piece (the C60 Heptahedron) fills space alone. Its Dehn invariant is 1/20 of the truncated icosahedron's,
  which is nonzero only on the numerical PSLQ evidence of the 30 Nov study. The obstacle is the Q-independence of the two
  dihedral angles and pi.

## Answer to DICTO's question in one paragraph

The cube/octahedron link splits into two different facts for D and I. (1) Parallelepipeds: the D piece's cell is spanned by
one golden edge and two golden long diagonals (Q5), exactly as the C piece's cell is spanned by one cube edge and two cube body
diagonals. (2) Bodies and C60: the I side carries the canonical C60. Twenty I pieces have it as hull, and twenty C60 Heptahedra (flat face-cone
heptahedra of one type) fill it exactly (Q6(e)), as the 8 half cubes fill the truncated octahedron. The D side lies on the
truncated-dodecahedron side of the same 32-direction family. What does NOT carry over is the "same pieces grouped two ways in one
filling": impossible for D and I (rank 6 module, Q3), possible only because the octahedron's lattice is a lattice (even C fails).

## Figures (looked at before these lines)

figures/dodeca-icosa-heptahedra.png (scripts/render_dodeca_icosa.py, see-through, D violet, I blue, DICTO mark). Seen: the
60 D pieces with their decagon/triangle hull and the dark pits at face centres and vertices; the 20 I pieces with the
truncated-icosahedron hull and 12 light pentagonal pits, hexagons full; one C60 Heptahedron among 20 glass ones filling
the truncated icosahedron; the D parallelepiped (thin, angles about 40 deg, hexagonal cut visible) and the prolate golden
rhombohedron each as piece + grey reflection; the I piece inside the C60 Heptahedron, the three small grey corner wedges being the
pit fifths.

## FLAT C60 PIECE: RENDER AND SPACE TEST (30 Dec, DICTO "I would like to see a render and we should test whether the C60 heptahedra fills space"; "does it still fill space infinitely in shells?")

Names (DICTO, 30 Dec). Cleo-Icos = the TETRAHEDRON (centre + one icosahedron face). The DICTO Icosahedron Heptahedron = the
Cleo-Icos with its three outer corners cut parallel to the opposite faces at t = 2/3 (the I piece of this README). The C60 Heptahedron (earlier Cleo-IcosF) = the
flat C60 piece of Q6(e): the truncated icosahedron cut by the cone from its centre over one icosahedron face, which is the same
Cleo-Icos with its three corners cut square to their axes at t = (2 + 1/sqrt5)/3 = 0.8157. It has 3 triangles, 3 pentagons and
1 hexagon, with 10 corners, and 20 direct copies fill the canonical C60. The pits belong to the 20-piece body of DICTO Icosahedron
Heptahedra (at the 12 five-fold vertices), not to any piece. The C60 Heptahedron closes them: its 20 copies have no pits.

RENDER (scripts/render_flat_c60.py on the compute host, results/render_flat_c60.out; figures/cleo-icosf-render.png; see-through
glass, icosahedron blue (58,112,205), the DICTO mark tinted in that blue; each panel drawn alone, cropped to its object and scaled
to fill its cell; no panel touches its canvas edge (checked in the script). figcheck.mjs checks HTML/PDF pages, so it does not apply
to a PNG. Looked at before these lines.) What each panel shows:
(a) The C60 Heptahedron alone from two views, the visible faces labelled. From outside: the hexagon, two of the triangles and a pentagon.
From the centre side: the pentagons meeting at the centre. (b) The C60 Heptahedron solid among the other 19 as faint glass, filling the
C60. (c) The 20 pieces pulled apart from the centre. (d) Both cut from the Cleo-Icos tetrahedron, at one scale, in a side view along
one corner axis (dashed: centre to corner X), with the cut triangles dark. Left: the DICTO Icosahedron Heptahedron, its cut
slanting through t = 2/3. Right: the C60 Heptahedron, its cut square to the axis at t = 0.816. (e) The two 20-piece bodies at an angle,
with the C60 outline in black. Left: 20 DICTO Icosahedron Heptahedra, the corner-cut triangles dark and sunk below the outline at
the 12 five-fold vertices (the pits). Right: 20 C60 Heptahedra, flush with the outline (the C60 itself).

SPACE TEST (scripts/flat_c60_dehn.py on the compute host, results/flat_c60_dehn.out: 17 PASS, FINAL ok, 3 s after the geometry).
It is exact: the geometry is in Q(sqrt5) from dodeca_icosa.py; the angles are tested in sympy by minimal polynomials. A dihedral
angle theta is a rational multiple of pi iff e^{i theta} is a root of unity, iff its minimal polynomial is cyclotomic. No floating
point enters any decision.
(A) DEHN INVARIANT: NON-ZERO, so the C60 Heptahedron is EXCLUDED as a space-filler.
- Its 15 edges, with the TI edge a (a^2 = 4/9 in these coordinates):
  - 3 hexagon-triangle edges: length a, the full TI hexagon-pentagon angle theta1 (cos^2 = (5 + 2sqrt5)/15, 142.62 deg).
  - 3 hexagon-pentagon edges: length a, theta2/2, where theta2 = the TI hexagon-hexagon angle = the icosahedron's dihedral angle
    (cos = -sqrt5/3, 138.19 deg). The mirror plane through the centre halves it.
  - 6 triangle-pentagon edges (pentagon centre to corner): pi/2.
  - 3 pentagon-pentagon edges (centre to pentagon centre): 2pi/5, five pieces round each five-fold axis.
  The last two kinds are rational multiples of pi, so they drop out.
- Basis: the Dehn Canon's two word angles, alpha = arccos(1/sqrt5) (wordAlpha) and beta = arccos((3 - sqrt5)/sqrt(3(10 - 2sqrt5)))
  (wordBeta). Exactly (cos and sin both checked): theta1 = alpha + beta (the Canon's eps kind) and theta2 = 2pi - alpha - 2beta (the
  icosa kind). Hence 2 theta1 + theta2 = 2pi + alpha, and e^{i(2 theta1 + theta2)} = (1 + 2i)/sqrt5, checked.
- D(C60 Heptahedron) = a (x) (3 theta1 + (3/2) theta2) = (3/2) a (x) (2 theta1 + theta2) = (3/2) a (x) alpha  (mod Q pi).
- alpha is not a rational multiple of pi: 2 cos alpha = 2/sqrt5 has minimal polynomial x^2 - 4/5. That is not in Z[x], so 2 cos alpha
  is not an algebraic integer, and by Niven / Dehn 1901 alpha is not in Q pi. The root-of-unity test agrees. In Lean this is
  wordAlpha_not_ratPi (dicto-geometry-lean, lib/DehnCanon/Dehn4Words.lean). A tensor a (x) [alpha] with a != 0 and [alpha] != 0 in
  R/Q pi is non-zero (tensor over Q of two non-zero vectors), so D != 0.
- Cross-check: D(TI) = a (x) (60 theta1 + 30 theta2) = 30 a (x) alpha = 20 D(C60 Heptahedron), as it must be, since 20 congruent copies
  fill the TI. This also closes the obstacle left open in Q6(e): the TI's Dehn invariant is non-zero exactly, no longer only on the
  PSLQ evidence of the 30 Nov study. The two TI angles are not independent modulo pi: 2 theta1 + theta2 = alpha (mod pi).
- Theorem used: a polytope that tiles space by congruent copies (mirror images allowed, periodic or not) has Dehn invariant zero
  (Debrunner 1980). The periodic case is said to be in Lean as periodicTiling_dehnSet in the Part II entry. A grep of
  dicto-geometry-lean did not find that name, so it is not cited here as checked.
- Controls, by the same code. The O piece (half cube) has Dehn 0: its non-rational angles 54.74 and 125.26 deg pair to pi on the
  equal-length hexagon edges, and it tiles. The DICTO Icosahedron Heptahedron (I piece) has Dehn 0: 69.09 + 110.91 = pi on its
  hexagon edges, as recorded in this study (half the prolate golden rhombohedron, which tiles). The C and D pieces have Dehn 0. The
  truncated icosahedron has Dehn 30 a (x) alpha != 0.
(B) TILING SEARCH: NOT RUN, because (A) excludes every tiling. No lattice, periodic or non-periodic tiling of space by congruent
copies of the C60 Heptahedron exists.
SHELLS (DICTO: "does it still fill space infinitely in shells?"): NO.
- (i) The shell rule of the 30 Nov study does not carry over. That rule moves copies by (2/3)(X - centre) for the three cut corners
  X, and within each sector the growth is the brick tiling, where a piece and its point reflection make one parallelepiped cell.
  This needs the piece to be half of a parallelepiped. The C60 Heptahedron has no parallel faces (exact, Q4), so it is half of no
  parallelepiped, and the rule's pairing cannot occur.
- (ii) More strongly, since D(C60 Heptahedron) != 0 it fills space in NO way at all, shells included: infinite shell growth round the
  C60 core would be a tiling of space by congruent copies, which Debrunner's theorem forbids. Only finite clusters remain, such
  as the 20-piece C60 core itself.
- (iii) Not needed: the question is decided.
- Contrast: the DICTO Icosahedron Heptahedron (Dehn 0) grows in shells 1, 3, 6, 10 x the body. Its corner cut at 2/3 (cut fractions
  summing to 1) is what makes its Dehn invariant vanish (#126 Proposition 4, dehn_cut). The C60 Heptahedron's square cut closes the pits of
  the body but brings back a non-zero Dehn invariant, so its C60 is a closed body and cannot be grown into space.

## FLAT HEPTAHEDRA FOR ALL FIVE (30 Dec, DICTO "so are there flat equivalent heptahedra for the Platonic solids too?")

NAMING (DICTO decision 1a, 30 Dec, applied afterwards; the text below keeps its original wording): the pieces are named by the solid they fill plus their face count: Truncated-Tetrahedron Heptahedron (T), DICTO Octahedron Heptahedron (O, also called the Truncated-Octahedron Heptahedron), C60 Heptahedron (I, also called the Truncated-Icosahedron Heptahedron), Third-Truncated-Cube Enneahedron (C, 9 faces), Third-Truncated-Dodecahedron Hendecahedron (D, 11 faces); the construction is "the n-piece flat dissection of <solid>" (short "the flat <solid> body"), the family "the flat dissections"; C and D bodies are "the cube/dodecahedron truncated at one third".

PURPOSE. The C60 Heptahedron (the flat I piece of Q6(e), DICTO's name, decision 1a) is the icosahedron's face cone with its
three outer corners cut square to their axes. Does the same rule give flat pieces for D, C, T and O, and do they fill space?
The flat T, O, C and D pieces are described here, not named. I is the control (it reproduces the recorded values).

KNOWN (not redone): the C60 Heptahedron and its Dehn invariant (section above); the DICTO Heptahedra (30 Nov study, Lean M2a).
Dehn invariants of the unit-edge Archimedean solids: Conway, Radin and Sadun 1999, Table 3 (used below as an independent check).

METHOD. scripts/flat_five.py on the compute host, results/flat_five.out: 85 PASS, 0 FAIL, FINAL ok, 39 s. Exact: coordinates in
Q(sqrt2) (T, O, C) or Q(sqrt5) (I, D) with an exact field class; vertices from all triples of bounding planes; angles tested
in sympy (theta is a rational multiple of pi iff e^{i theta} is a root of unity iff its minimal polynomial is cyclotomic). No
floating point enters any decision. Coordinates as in this README (T: (1,1,1) and its three even sign changes).

THE RULE. Face cone = centre O + one face X_1 ... X_k (k = 3, 4, 5). Each outer corner X is cut by the plane square to OX
through the points at 1/3 of the two outer edges from X. This plane is exactly the plane that truncates the Platonic solid
at X at depth 1/3, so (PROVED, same vertex set checked) the flat piece = (solid truncated at 1/3) cap (face cone). Hence
n copies (n = 4, 8, 6, 20, 12) fill the truncated solid flush, with no pits and no gaps, because the n face cones tile the
solid (volume check exact for every case). The copies are direct (the rotations act transitively on the faces; the piece
keeps the face's mirrors). The cut meets OX at t = 1 - x(1 - cos gamma), gamma = angle X_i O X_{i+1}.

1. THE FLAT PIECES (exact, all PASS).
- Combinatorics, every solid: k triangles (the corner cuts), k pentagons (the lateral planes O X_i X_{i+1}, each with two
  corners cut), one 2k-gon (the face, corners cut); 3k + 1 vertices, 5k edges. So:
  - T, O, I (k = 3): 7 faces (3 triangles, 3 pentagons, 1 hexagon), 10 vertices, 15 edges: heptahedra, the face vector of
    the DICTO Heptahedra.
  - C (k = 4): 9 faces (4 triangles, 4 pentagons, 1 octagon), 13 vertices, 20 edges: an enneahedron, NOT a heptahedron.
  - D (k = 5): 11 faces (5 triangles, 5 pentagons, 1 decagon), 16 vertices, 25 edges: a hendecahedron, NOT a heptahedron.
- Cut depth on OX: T 5/9 (cos gamma = -1/3); O 2/3 (0); C 7/9 (1/3); I (2 + 1/sqrt5)/3 = 0.8157 (1/sqrt5); D (6 + sqrt5)/9 =
  0.9151 (sqrt5/3).
- Bodies at 1/3: T the truncated tetrahedron, O the truncated octahedron, I the truncated icosahedron: all Archimedean (one
  edge length, checked). C: the cube cut at 1/3, edges a/3 and a sqrt2/3, irregular octagons, not Archimedean. D: the
  dodecahedron cut at 1/3, edges a/3 and a phi/3, irregular decagons, not Archimedean.
- Volumes (exact, n x piece = body): T 4 x 46/81 = 184/81; O 8 x 4/27 = 32/27; C 6 x 308/243 = 616/81;
  I 20 x (25/54 + 43sqrt5/270) (as recorded); D 12 x (125/162 + 91sqrt5/486).
- In the (O, face centre, v, v') cone that the C and D DICTO Heptahedra use, the same cut gives 1/4 (C) or 1/5 (D) of the
  flat piece: 6 faces (2 triangles, 2 quadrilaterals, 2 pentagons), not a heptahedron either.

2. ARCHIMEDEAN DEPTH, C AND D. Cut square to the axis at edge fraction x = 1/(2 + sqrt2) = 1 - sqrt2/2 (C) and x = 1/(2 + phi)
= (5 - sqrt5)/10 (D), the depths that make the 2k-gon regular (checked: 1 - 2x = sqrt2 x, resp. phi x). The pieces have the
same faces as at 1/3 (C: 4 triangles, 4 pentagons, 1 regular octagon, 13 vertices; D: 5 triangles, 5 pentagons, 1 regular
decagon, 16 vertices), cut depth on OX (1 + sqrt2)/3 = 0.8047 (C) and (5 + 4sqrt5)/15 = 0.9296 (D). 6 and 12 copies fill the
Archimedean truncated cube and truncated dodecahedron flush (same checks). Still 9 and 11 faces, so still not heptahedra.

3. O COINCIDES, AND ONLY O (PROVED). The flat O piece and the DICTO Octahedron Heptahedron have the same 10 vertices (checked);
with its point reflection in (1/3, 1/3, 1/3) it makes the cube [0, 2/3]^3: it is the half cube. Why only O: both cut planes
contain the two 1/3 points of the outer edges X_iX_j and X_iX_k, so they are the same plane iff they also meet OX_i at the same
place. The DICTO cut (parallel to the opposite face O X_j X_k) meets OX_i at t = 2/3; the flat cut at t = (2 + cos gamma)/3.
These agree iff cos gamma = 0, i.e. iff the corner axis OX_i is perpendicular to OX_j and OX_k, i.e. iff the opposite-face normal
X_j x X_k is parallel to the corner axis. Among the three-sided face cones this holds only for the octahedron (cos gamma = 0;
T -1/3, I 1/sqrt5, checked: axis not parallel to the normal). For C and D the face cone is a 4- or 5-sided pyramid and the
DICTO Heptahedron lives in a different tetrahedron (O, face centre, v, v'), so there is nothing to coincide with.

4. SPACE FILLING (exact Dehn invariants; a = edge of the Platonic solid; angles mod Q pi).
Every flat piece has four kinds of edge: the triangle-pentagon edges (pi/2) and the lateral O-to-axis edges (2 pi/q: 2pi/3 for
T, C, D; pi/2 for O; 2pi/5 for I) drop out. Left: k middle face edges (length a(1 - 2x), half the solid's dihedral angle,
since the lateral plane is a mirror) and k corner-cut edges in the face (pi - rho, rho = angle between a vertex axis and an
adjacent face axis). So D(piece) = k [a(1 - 2x) (x) delta/2 - c (x) rho], c = corner-cut edge.
- T: D = -(1/2) a (x) arccos(1/3) != 0. EXCLUDED. (delta = rho = arccos(1/3).)
- O: D = 0 (delta/2 = rho = arccos(1/sqrt3) on equal edges a/3). It is the half cube, which tiles space (cube lattice, piece +
  point reflection per cell). FILLS SPACE.
- C at 1/3: D = (2 sqrt2/3) a (x) arccos(1/3) != 0. EXCLUDED. (delta/2 = pi/4 drops; rho = arccos(1/sqrt3) = -(1/2)arccos(1/3)
  mod pi.)
- C Archimedean: D = (2 sqrt2 - 2) a (x) arccos(1/3) != 0. EXCLUDED.
- I (control): D = (1/2) a (x) arccos(1/sqrt5) = (3/2) a_TI (x) arccos(1/sqrt5), as recorded above. EXCLUDED.
- D at 1/3: lengths a/3 and a phi/3 are Q-independent. With alpha = arccos(1/sqrt5), delta_I = arccos(-sqrt5/3):
  D = -(5/12) a (x) (alpha + delta_I) + (5 sqrt5/12) a (x) (alpha - delta_I). If both brackets were in Q pi, so would 2 alpha be;
  it is not, so D != 0. EXCLUDED.
- D Archimedean: D = -(sqrt5/2) a (x) arccos(-sqrt5/3) != 0. EXCLUDED.
- The angles are not rational multiples of pi: 2cos has minimal polynomial 3x - 2 (arccos(1/3)), 5x^2 - 4 (arccos(1/sqrt5)),
  9x^2 - 20 (arccos(-sqrt5/3)); none is monic in Z[x], so 2cos is not an algebraic integer (Niven; Dehn 1901). The root-of-unity
  test agrees for each. A tensor b (x) A with b != 0 and A != 0 in R/Q pi is non-zero; for D at 1/3 the Q-independence of 1
  and sqrt5 splits D into two such tensors.
- Each closed form is checked exactly against the edge-by-edge sum (the difference has every length component in Q pi).
- Cross-check, all seven cases PASS: n x D(piece) = D(truncated solid), as it must be since n congruent copies fill it.
  Independent check against Conway-Radin-Sadun 1999 Table 3 (unit edge): our values give truncated tetrahedron : truncated cube
  = -6 : 12 times arccos(1/3), theirs 12<3>_2 : -24<3>_2 with <3>_2 = arctan sqrt2 = -(1/2)arccos(1/3) mod pi: the same; truncated
  dodecahedron -30 (x) delta_I = -60<3>_5 (their <3>_5 = (1/2)arctan(sqrt5/2)), the same; truncated octahedron 0, the same.
- Theorem used: a polytope that tiles space by congruent copies has Dehn invariant zero (Debrunner 1980). So the flat T, C (both
  depths), I and D (both depths) pieces tile space in no way, periodic or not, shells included. Only the flat O piece fills space.
- CONTROLS: the five DICTO Heptahedra (D, I, C, T, O), built by the same code: 7 faces, 10 vertices, Dehn 0, three parallel
  face pairs each (PASS).

5. THE 30 NOV SHELL RULE. It needs piece + point reflection = parallelepiped, so three pairs of parallel faces. Exact count of
parallel face pairs: flat O 3 (each corner triangle parallel to the opposite lateral pentagon); flat T, C (both depths), I, D
(both depths) 0. So only the flat O piece meets the rule, as the half cube. (The 9- and 11-faced pieces could not be halves of a
parallelepiped anyway.) Together with 4: the flat rule gives a flush Archimedean body for T, O, I, a flush body for C and D at
either depth, but space filling only for O, where it gives back the DICTO Octahedron Heptahedron.

TABLE.

| solid | flat piece faces | body (n copies, flush) | Archimedean? | Dehn | fills space? | shell rule? |
|---|---|---|---|---|---|---|
| D, x = 1/3 | 11: 5 tri, 5 pent, 1 decagon | 12 -> dodecahedron cut at 1/3 | no | -(5/12)a(x)(alpha+delta_I) + (5sqrt5/12)a(x)(alpha-delta_I) != 0 | no | no (0 pairs) |
| D, Archimedean x | 11: 5 tri, 5 pent, 1 regular decagon | 12 -> truncated dodecahedron | yes | -(sqrt5/2) a (x) arccos(-sqrt5/3) != 0 | no | no (0) |
| I (C60 Heptahedron) | 7: 3 tri, 3 pent, 1 hexagon | 20 -> truncated icosahedron | yes | (1/2) a (x) arccos(1/sqrt5) != 0 | no | no (0) |
| C, x = 1/3 | 9: 4 tri, 4 pent, 1 octagon | 6 -> cube cut at 1/3 | no | (2sqrt2/3) a (x) arccos(1/3) != 0 | no | no (0) |
| C, Archimedean x | 9: 4 tri, 4 pent, 1 regular octagon | 6 -> truncated cube | yes | (2sqrt2 - 2) a (x) arccos(1/3) != 0 | no | no (0) |
| T | 7: 3 tri, 3 pent, 1 hexagon | 4 -> truncated tetrahedron | yes | -(1/2) a (x) arccos(1/3) != 0 | no | no (0) |
| O (= DICTO Octahedron Heptahedron) | 7: 3 tri, 3 pent, 1 hexagon | 8 -> truncated octahedron | yes | 0 | yes (half cube) | yes (3 pairs) |

ANSWER. Yes for T and O, in part: the same square cut gives flat heptahedra for T and O as for I, each filling its Archimedean
truncated solid flush (4 and 8 copies). For C and D the face has 4 or 5 corners, so the flat pieces have 9 and 11 faces, not 7;
they fill the 1/3-truncated cube and dodecahedron (not Archimedean) or, cut at the Archimedean depth, the truncated cube and
truncated dodecahedron. Only the flat O piece fills space: it is the DICTO Octahedron Heptahedron itself (the half cube), because
only for O is the corner axis perpendicular to the other two. Every other flat piece has a non-zero Dehn invariant.

FIGURE (scripts/render_flat_five.py on the compute host, results/render_flat_five.out; figures/flat-five-pieces.png; see-through,
element colours D violet, I blue, C green, T red, O yellow; DICTO mark in D violet; no panel touches its canvas edge, checked).
Looked at before these lines. Top row, D I C T O: each piece alone, face axis vertical, the centre dot at the bottom; the
corner triangles show at the rim, the pentagons run down to the centre (five for D, four for C, three for I, T, O). T and O are
squat (cuts at t = 5/9 and 2/3), D and I tall and pointed (0.915, 0.816). Bottom row: each piece solid in its body as faint
glass: decagons and triangles (D), pentagons and hexagons (I), octagons and triangles (C), hexagons and triangles (T),
hexagons and squares (O).

PRIOR ART. Library (ask-library, two queries on centre-cone dissections of truncated Platonic solids and Dehn invariants; a
third call was spent on a mistyped help flag): Conway-Radin-Sadun 1999 (Dehn invariants of the Archimedean solids, used above);
Duval 2022 (symmetric pyramids with trivial Dehn invariant); Chentouf-Sun 2023 (Dehn-zero tetrahedra); Senechal 1981,
Goldberg 1974, Sommerville 1922 (space-filling tetrahedra); Kabai (demonstrations). The dissection of the truncated Platonic
solids into n flat face-cone pieces with corners cut square to the axes: not found in the sources checked. Credit: the half
cube and the truncated octahedron (Goldberg 1978; Steinhaus lead), Debrunner 1980, Dehn 1901, Niven.

### PRIOR ART: FLAT PIECES (30 Dec)

NAMING (DICTO decision 1a, 30 Dec, applied afterwards; the text below keeps its original wording): names as in the note at the top of "FLAT HEPTAHEDRA FOR ALL FIVE" (Truncated-Tetrahedron Heptahedron, DICTO Octahedron Heptahedron, C60 Heptahedron, Third-Truncated-Cube Enneahedron, Third-Truncated-Dodecahedron Hendecahedron; "the flat dissections").

PURPOSE. DICTO, 30 Dec: "the flat five seem like some of the shapes may be not found?!" A fuller search than the paragraph
above (which had two library queries): 8 library queries, 6 web searches, the Goldberg papers read in the library, and a grep of
DICTO's own papers. Absence from these sources is not a claim that a shape is new.

VERDICTS.

| shape | verdict | where |
|---|---|---|
| O, flat piece = half cube; 8 fill the truncated octahedron | KNOWN | Goldberg 1978, 7-XVII "ungulated triangular pyramid, 1/2 of rhombohedron" (library PDF, p. 178); eight half cubes make the truncated octahedron: #126 text line 49 cites it as known [4]; 1/8 of the truncated octahedron cut by the three coordinate planes |
| T, 7 faces; 4 fill the truncated tetrahedron | NOT FOUND IN THE SOURCES CHECKED | nearest: #126 l.49 (the four T DICTO Heptahedra make the triakis truncated tetrahedron, with bumps; a different cut, t = 2/3, not 5/9); #78 Prop. 1 (the truncated tetrahedron's whole hexagonal pyramid, radial cuts, 7 faces but 6 triangles + 1 hexagon) |
| I, C60 Heptahedron; 20 fill the truncated icosahedron | NOT FOUND IN THE SOURCES CHECKED | nearest: #78 (TI Star) Prop. 1, text line 32: the TI's hexagonal pyramid = the Cleo-Icos with its corners cut off by planes through the centre (not square to the axis); the C60 Heptahedron is that pyramid plus three fifths of pentagonal pyramids. #126 l.49: twenty I DICTO Heptahedra make the pitted truncated icosahedron. One lead NOT resolved: Kabai and Berczi, "Polyhedra Assembled from 20 Parts" (Wolfram Demonstrations, Sept 2007): 20 congruent parts build the rhombic triacontahedron "and other polyhedra with icosahedral symmetry"; the page is drawn by script and its snapshots could not be read here, so whether the truncated icosahedron is among them is unchecked |
| C at 1/3, 9 faces; 6 fill the cube cut at 1/3 | NOT FOUND IN THE SOURCES CHECKED | Goldberg 1982 (space-filling enneahedra 9-I to 9-VIII) lists only space fillers; this piece has Dehn != 0, so it cannot be there, and none of his descriptions is it |
| C at the Archimedean depth; 6 fill the truncated cube | NOT FOUND IN THE SOURCES CHECKED | Wikipedia "Truncated cube" gives only the cube + 6 square cupolae + 8 tetrahedra dissection |
| D at 1/3, 11 faces; 12 fill the dodecahedron cut at 1/3 | NOT FOUND IN THE SOURCES CHECKED | — |
| D at the Archimedean depth; 12 fill the truncated dodecahedron | NOT FOUND IN THE SOURCES CHECKED | — |
| Dehn invariants of the flat T, C (both), I, D (both) pieces, all != 0, so none fills space | NOT FOUND IN THE SOURCES CHECKED | the inputs are KNOWN: Dehn invariants of the Archimedean solids (Conway-Radin-Sadun 1999, Table 3; Wikipedia "Dehn invariant"); Debrunner 1980. #117 (Dehn packets) and its blueprint treat whole centre pyramids against the truncated icosahedron and dodecahedron, not these pieces. The flat O piece's Dehn = 0 and its tiling are KNOWN (Goldberg 1978) |

The whole face pyramids of the Platonic solids (#44) and of the truncated icosahedron and truncated tetrahedron (#78) are in
DICTO's earlier papers; the flat pieces are cut differently (square to the corner axes), so they are not those pieces.

SOURCES CHECKED.
- Library (ask-library, 8 calls: one spent on a help flag, 7 queries): "pyramids from the centre over each face dissect an
  Archimedean solid into congruent pieces"; "truncated tetrahedron dissected into four congruent pieces"; "truncated icosahedron
  C60 dissected into twenty congruent pieces"; "truncated cube dissected into six pieces from the centre over the octagons";
  "truncated dodecahedron dissected into twelve pieces decagon pyramids"; "Goldberg space-filling heptahedra and convex polyhedra
  that fill space"; "face pyramids of Archimedean solids volume and Dehn invariant". Returned: Torquato-Jiao 2009 (dense packings
  of the Platonic and Archimedean solids); Koca et al. 2020 (Mosseri-Sadoc tiles; icosahedral tilings); Al-Siyabi-Koca-Koca 2020;
  Kepler 1619 p. 271 and p. 89; Pacioli 1509; Durer 1525 p. 158; Boole Stott 1900; Frettloh 2011; Koskinen 2011; Kramer 1982
  (link only); Richter-Gebert 2026 ("An almost trivial observation about the icosahedron"); "Space-filling tetrahedra",
  "Three infinite families of tetrahedral space-fillers", "Which tetrahedra fill space?"; Goldberg 1937; Grunbaum 2010;
  Lagarias-Zong 2012; Duval 2022 (symmetric pyramids, trivial Dehn invariant); Dehn invariants of the Bricard octahedra;
  Conway-Radin-Sadun 1999 pp. 8, 14; Hynd 2023; Fedorov 1885 ch. 13 (notes); Wikipedia "Goldberg polyhedron", "Rhombic
  dodecahedron", "Tetrahedral-octahedral honeycomb". None gives any of the flat pieces.
- Goldberg's papers in the library, text searched for truncated solids, centres and pyramids: 1976 (several new space-filling
  polyhedra), 1978 (heptahedra; table read, 7-XVII and 7-XXI, 7-XXII "of truncated octahedron"), 1979 (more than twelve
  faces), 1980 (overlooked space fillers), 1982 (enneahedra, 9-III to 9-VIII read). Only space fillers appear in them, so of the
  flat pieces only O could, and does (7-XVII).
- Web (6 searches): truncated tetrahedron into four congruent pieces; polyhedral cone dissection of the truncated icosahedron
  into 20; Wolfram Demonstrations truncated octahedron into eight / Steinhaus; truncated cube into six; truncated dodecahedron
  into twelve; Dehn invariants of the truncated solids. Pages returned: Wikipedia "Truncated tetrahedron", "Truncated cube",
  "Truncated octahedron", "Truncated dodecahedron", "Truncated icosahedron", "Dehn invariant", "Space-filling polyhedron";
  MathWorld "Truncated icosahedron", "Truncated dodecahedron", "Space-filling polyhedron", "Polyhedron dissection"; Wolfram
  Demonstrations: "Dividing a Regular Tetrahedron into Four Congruent Pieces", "Dissection of Four Rhombic Dodecahedra into a
  Truncated Tetrahedron and a Tetrahedron", "Dissection of Two Truncated Octahedra into a Cube" (Paterson 1988, Hanegraaf),
  "Dissecting a Truncated Octahedron to a Rectangular Solid", "Dissection of a Truncated Octahedron into Hexagonal Skew Prisms
  and Parallelepipeds", "Space-Filling Polyhedra Based on a Truncated Octahedron", "Polyhedra Assembled from 20 Parts" (Kabai,
  Berczi 2007; the lead above), "Sixty Truncated Icosahedra", "Dissection of Truncated Icosidodecahedron"; Hill / Sydler /
  Schobi tetrahedral dissections (arXiv 0710.3857). None gives the flat pieces; no web source names Steinhaus for the eight
  half cubes (the attribution stays to secondary sources, as before).
- DICTO's papers (grep of all 373 paper HTML files in papers/, tag-stripped): #44 Aristotle's Pyramid (whole face pyramids,
  text lines 19, 25); #28 Hecatodihedron (tih/: pyramids raised on the TI's hexagons, outwards); #78 TI Star (spiked-ti/, Prop.
  1, line 32); #126 DICTO Heptahedra (line 49, the bodies; Section 6, Archimedean pieces by the (O, face centre, v, v') rule);
  #130 Heptahedra Lattices (truncated octahedron cells only); centre pyramids paper (2026-12-09, line 335, truncated octahedron
  as a test cell only); heptahedra counts paper (2026-12-24: no truncated solid); #117 Dehn packets and its blueprint. The
  draft From Cube to C60 (2026-12-30-heptahedra-ladder, unpublished, the paper this study feeds) has the C60 Heptahedron; it
  is not an earlier paper.

## Sources checked

Library (ask-library, three queries): Grunbaum 2010 (Bilinski dodecahedron, zonohedra); Senechal 2004 (golden rhombohedra,
zone removal from the triacontahedron); Taylor 1992 (zonohedra); Hafner 2007 and Hafner-Zitko (dissections into golden
rhombohedra); Al-Siyabi-Koca-Koca 2020 (icosahedral polyhedra, Danzer ABCK); Kabai (cluster demonstrations); Messer 1995;
Kepler 1619. kaleidohedra docs/SOURCES.md: Coxeter (Regular Polytopes; Fifty-Nine Icosahedra), Kramer-Neri 1984, Kramer 1982,
Danzer 1989, Hart (zonohedrification), Senechal. Web (2 searches): MathWorld "Rhombic enneacontahedron" (the zonohedron on the 10
dodecahedron diameters, 90 faces); George Hart's zonohedra pages; Wikipedia "Truncated icosahedron" (1/3 truncation). No
source found stating the flat 20-piece heptahedral dissection of the truncated icosahedron, the D-cell relation of Q5, or the
rank argument of Q3. That absence is NOT a novelty claim (two searches only). Credit: the golden rhombohedra and their
zonohedra (Ammann; Kramer-Neri; Bilinski 1960; Coxeter), the half cube and the truncated octahedron (Goldberg 1978 7-XVII; the
Steinhaus lead), the regular three-corner-cut piece (Conway-Torquato 2006). The discreteness fact (a discrete subgroup of R^n
is free of rank <= n) is standard.

With Claude (Anthropic).

**Kabai–Bérczi lead resolved (30 Dec, source notebook downloaded by DICTO; read as text).** "Polyhedra Assembled from 20 Parts" (Wolfram Demonstrations, 2007): each part is the polyhedron with corners 0, A = (1/φ, 1, 0), C = (−1/φ, 1, 0), H = (0, 1/φ, 1) and T (on a radius slider, default 1.0704), faces ATC, CTH, ATH, 0AH, 0CH, 0AC: 5 corners, 6 triangles. Twenty round the centre give the rhombic triacontahedron and other icosahedral solids, including Spikey. Not the C60 Heptahedron, and the truncated icosahedron is not among them (its surface has 60 corners, hexagons and pentagons). Verdict for the flat I piece stays: not found in the sources checked.

## T3 TIE: CORNER-CUT FAMILY (30 Dec)

PURPOSE. Tie T3 (DICTO 30 Dec, "yes to all ties"; Concordance candidate_ties n = 11): which members of the corner-cut family
between the DICTO cut (t = 2/3, #126) and the flat cut (t = t_square; section "FLAT HEPTAHEDRA FOR ALL FIVE") have Dehn
invariant zero, and which of those fill space? T and I first, then C and D.

KNOWN (not redone): Dehn = 0 at the DICTO end for all five (#126 Proposition 4, dehn_cut); at the square end non-zero for T, I, C,
D, and O constant (section "FLAT HEPTAHEDRA FOR ALL FIVE"). Theorems used: Debrunner 1980 (a tile of space has Dehn invariant
0); Mann 1965, Theorem 1 (also Conway-Jones 1976): in a vanishing sum of k roots of unity with rational coefficients and no
vanishing proper sub-sum, every ratio of two terms is an m-th root of unity, m = product of the primes <= k; Niven / Kronecker
(a root of unity of order n has degree phi(n)); Besicovitch 1940 and its Kummer-theory form (square roots of numbers in
distinct square classes are linearly independent over the base field). The family for T and I is the one of the tie
(the cut plane turns about the line through the two 1/3 points; t runs from 2/3 to t_square). For C and D it is the app's
(kaleidohedra branch corner-cut-2026-12-30, src/app/hepta-slider-geometry.js, cutPlanes, read with git show): slider c in
[0, 1], v-cut through A = v + (v' - v)/3, S = v + sigma(F - v), C = t v with t and sigma linear in c, F-cut parallel to
O v v' at depth (1 - c)/3.

METHOD. Four scripts on the compute host (scripts/, results/), every decision exact or by a certified finite check:
t3_cornercut_TI.py (20 PASS, FINAL ok, 57 s), t3_mann_TI.py (9 PASS, 0 s), t3_caseB_TI.py 5000 (13 PASS, 72 s),
t3_cornercut_CD.py 2000 40 (31 PASS, 26 s). Pilot runs first (seconds each).

1. T AND I: THE DEHN INVARIANT AS AN EXPLICIT FUNCTION OF t (PROVED).
- Combinatorics constant on the whole family: 10 corners, 15 edges, 3 triangles, 3 pentagons, 1 hexagon (the piece built from
  its 7 half-spaces at t = 2/3, t_square and two inner values, each exactly; the corner pieces cut off grow or shrink monotonically
  between the two ends, where they are disjoint).
- Edges: 3 middle thirds of the outer edges (length e/3, half the solid's dihedral angle delta/2); 3 cut edges in the face
  (length e/3, angle alpha(t)); 6 cut edges in the lateral faces (length m(t), angle beta(t)); 3 edges O C_i (angle 2pi/q:
  rational). Hence, with psi = alpha + delta/2 and e the solid's edge,
      D(t) = e (x) psi(t) + 6 m(t) (x) beta(t)      (mod Q pi).
- The two moving angles are tied by the spherical triangle at a 1/3 point (face angle 120 deg):
      cos beta = -(cos alpha cos(delta/2) + (1/2) sin alpha sin(delta/2)).
- T (coordinates of the README, e = 2 sqrt2, delta = arccos(1/3)): cos alpha = sqrt2 (1 - 2t)/sqrt(9t^2 - 10t + 3),
  cos beta = sqrt3 (9t - 5)/(6 sqrt(9t^2 - 10t + 3)), m^2 = (27t^2 - 30t + 11)/9; cos beta = -((1/2) cos psi + (sqrt2/2) sin psi).
  psi runs from 144.74 deg (t = 5/9) to 180 deg (t = 2/3); beta from 90 to 60 deg.
- I (e = 2, delta = arccos(-sqrt5/3)): with N = (15 + 3 sqrt5)t^2 - (22 + 6 sqrt5)t + 9 + 3 sqrt5,
  cos alpha = sqrt2 (1 - 2t)/sqrt N, cos beta = (3 sqrt30 t - 2 sqrt30 - sqrt6)/(6 sqrt N),
  m^2 = ((45 + 9 sqrt5)t^2 - (66 + 18 sqrt5)t + 29 + 9 sqrt5)/18; cos beta = -(((1 - sqrt5)/4) cos psi + (1/2) sin psi).
  psi runs from 180 deg (t = 2/3) to 211.72 deg (t = t_square; the script prints arccos(cos psi) = 148.28); beta from 108 to 90 deg.
- Checks: the edge-by-edge list of the piece built from half-spaces equals the formula's list at four values of t per solid;
  both ends reproduce the recorded values (DICTO end psi = pi, beta = pi - 2pi/q; square end beta = pi/2, exact).

2. THE REDUCTION (PROVED). If m/e is irrational, D = 0 iff psi and beta are both in Q pi (CASE A). If m/e = r is rational,
D = e (x) (psi + 6 r beta), zero iff psi + 6 r beta is in Q pi (CASE B). (e and m Q-independent: a tensor sum over a Q-basis of
lengths vanishes iff every angle coefficient is in Q pi.)

3. CASE A, ALL t (PROVED): only the DICTO end. With x = e^{i psi}, y = e^{i beta} the angle relation is a sum of 8 roots-of-unity
terms with rational coefficients (T: 2y + 2/y + x - z8 x - z8^3 x + 1/x + z8/x + z8^3/x = 0; I: 2y + 2/y - z5 x - z5^-1 x -
z5/x - z5^-1/x - i x + i/x = 0). Every solution splits the terms into vanishing blocks; Mann bounds the ratios inside each
block. All 715 set partitions without singletons: 346 (T) and 317 (I) force x and y to be L-th roots of unity (L = 3360, 1680),
the rest give no one-parameter family (block sums tested exactly modulo the cyclotomic polynomial). All L-th roots x were then
tested, hits confirmed exactly. Solutions: 8 for each solid; inside the family only (psi, beta) = (pi, pi/3) for T and
(pi, 3pi/5) for I, the DICTO end. Control: the same partition test reports the family y = x of 2y + 2/y - 2x - 2/x = 0 (must
be found, is).

4. CASE B (PROVED for every r = m/e with denominator <= 5000; OPEN beyond). m^2 = A (t - t_sq)^2 + m_sq^2 (vertex exactly at the
square end), so r runs over (1/sqrt27, 1/sqrt24) for T and (0.28355, 0.31702) for I, both ends irrational, and each r gives
one t. For every rational r there with denominator <= 5000 (88,718 for T, 254,372 for I, 343,090 members in all) psi + 6 r beta
is not in Q pi: e^{i(v psi + u beta)} (6r = u/v) lies in a field of degree <= 2^10, so a root of unity there has order n with
phi(n) <= 1024, n <= 2.1 million; w = (v psi + u beta)/(2 pi) to 60 digits has no convergent with such a denominator within
10^-40. Controls: 3/7 found rational; sqrt2 - 1 and arccos(1/3)/(2 pi) not; psi(DICTO end)/(2 pi) = 1/2 found.
OBSTACLE for the rest: for each rational r the condition is one equation between psi and beta at an algebraic t whose degree does
not grow with r, but r ranges over infinitely many rationals; no finiteness theorem for that set was found or proved here.

5. C (the app's family is the T/I picture). For C, sigma_sq = 1/3 exactly, so the cut turns about the fixed line A S, which is
perpendicular to the mirror plane O F v: the angle at S C is pi/2 for every c, |AS| = |v'F|/3 is fixed, and the tetrahedron's
own angles (90, 60, 60, 90, 90, 45 deg) are all rational. So (PROVED)
      D_C(c) = -2 [ |AS| (x) phi_AS(c) + |CA|(c) (x) phi_CA(c) ],
  cos phi_AS = sqrt2 c / sqrt(3c^2 - 6c + 9), cos phi_CA = (sqrt3/2)(1 - c)/sqrt(c^2 - 2c + 3), |AS|^2 = 2/9,
  |CA|^2 = (c^2 - 2c + 9)/27 (cube edge 2), cos phi_CA = -(sqrt2/2) cos phi_AS + (1/2) sin phi_AS (spherical triangle at A).
  At c = 1 (by hand from these values): -2 (sqrt2/3) (x) arccos(1/sqrt3) = (sqrt2/3) (x) arccos(1/3), one quarter of the flat C
  piece's recorded value (2 sqrt2/3) a (x) arccos(1/3) at a = 2.
- CASE A (both angles in Q pi), all c, by Mann as in 3 (L = 3360): only the DICTO end (phi_AS, phi_CA) = (pi/2, pi/3). PROVED.
- CASE B (|CA|/|AS| = r rational, r^2 in (4/3, 3/2)): D != 0 for all 85,218 such r with denominator <= 2000. PROVED for these;
  OPEN beyond, same obstacle as 4.
- Every piece checked exactly at c = 0, 1/4, 1/2, 3/4, 1: 7 faces (6 at c = 1), volume = tetrahedron - K_F - 2 K_v exactly
  (the three cut corners are disjoint).

6. D (the app's family has no fixed line: sigma_sq = (5 - sqrt5)/12 < 1/3, so A S moves).
- EXPLICIT (PROVED): D_D(c) = (c/3)|vv'| (x) theta - 2 sum over the cut edges AS, SC, CA of K_v of l(c) (x) phi(c), theta =
  58.28 deg (half the dodecahedron's dihedral angle); the other tetrahedron angles (72, 60, 60, 90, 90 deg) are rational. The
  three lengths squared are quadratics in c over Q(sqrt5) and each cos phi is N(c)/sqrt(R(c)) with N, R polynomials over Q(sqrt5);
  all printed in results/t3_cornercut_CD.out and checked against the exact construction.
- RATIONAL c (PROVED): D != 0 for every rational c in (0, 1] with denominator <= 40 (490 values): lengths split into square
  classes of Q(sqrt5) (linearly independent), each class's Q-components give one angle combination, and one of them is not in
  Q pi (degree bound 2^10, convergents as in 4). Controls: c = 0 gives D = 0, c = 1 gives D != 0. The same test on C agrees.
- OPEN for irrational c. OBSTACLE: three moving lengths and three moving angles, tied only through the curve c -> plane; a
  complete answer needs a classification of three simultaneous trigonometric conditions along that curve, not done.

7. O: the family is one point (t_square = 2/3), the half cube; it fills space (known).

ANSWER.
| solid | Dehn-zero members found | proved | open |
|---|---|---|---|
| T | t = 2/3 only (the DICTO Heptahedron) | every member with psi, beta in Q pi; every member with m/e rational of denominator <= 5000 | members with m/e rational of larger denominator |
| I | t = 2/3 only | the same (88,718 + 254,372 rational ratios decided) | the same |
| C | c = 0 only | Case A for all c; Case B for denominators <= 2000; every rational c with denominator <= 40 | Case B, larger denominators |
| D | c = 0 only | every rational c with denominator <= 40 | irrational c |
| O | the single member (half cube) | known | none |
Which fill space: the only Dehn-zero members found are the DICTO ends, which fill space (#126, half of a parallelepiped). Every
other member decided here has D != 0 and so tiles space in no way (Debrunner 1980), shells included.

LINK WITH THE CAPS (tie T3, item 2): no cap solid is a member of a corner-cut family. The members have 7 faces (6 at the C and D
square ends); the eight undecided cap solids have 8 to 14 faces (caps.json V/E/F), so none is combinatorially a member. The common
thread is the mechanism of Dehn zero: here the homothetic corner cut (dehn_cut), there Minkowski additivity D(P + K) = D(P) + D(K).

PRIOR ART. Library (ask-library, 2 queries: "one-parameter family of tetrahedra truncated at the corners Dehn invariant zero";
"Dehn invariant of a family of polyhedra as a function of a parameter, rational multiples of pi, vanishing sums of roots of
unity"): Dehn invariant zero tetrahedra; Dehn invariants of the Bricard octahedra; Duval 2022 (symmetric pyramids with trivial
Dehn invariant); Dehn invariant of flexible polyhedra; Ptolemy coordinates and the Dehn invariant; Conway-Radin-Sadun 1999
pp. 8, 9, 14; Papadopolos-Ogievetsky 1999. The corner-cut families and the results above: not found in the sources checked.
Credit for the methods: Mann 1965, Conway-Jones 1976, Niven, Debrunner 1980, Besicovitch 1940.

With Claude (Anthropic).

## CORNER-CUT FAMILY: CLOSING THE CASES (30 Dec)

PURPOSE. Follow-up to tie T3 (section "T3 TIE: CORNER-CUT FAMILY"): close the open cases, so that for every member of each
corner-cut family either D = 0 only at the DICTO end is proved, or the remaining obstacle is named exactly.

KNOWN (not redone): the explicit Dehn invariants, the reduction to Case A / Case B, Case A for T, I, C (Mann), Case B to
denominator 5000 (T, I) and 2000 (C), D at rational c to denominator 40 (section T3 TIE). Theorems used: Kronecker (an algebraic
integer all of whose conjugates have modulus 1 is a root of unity); in a CM field complex conjugation commutes with every
embedding; ideal norms are multiplicative. The idea of reading angles through prime-ideal factorisations of e^{i theta} is the
one Conway, Radin and Sadun 1999 use for angles with rational squared trigonometric functions (credit for the method).

METHOD. scripts/t3_close_caseB.py on the compute host, results/t3_close_caseB.out: 18 PASS, 0 FAIL, FINAL ok, 1 s. Exact
(modular arithmetic and integer inequalities); 50-digit numbers only to check that the closed forms below equal the recorded
cos formulas at sample members (3 per solid).

1. CLOSED FORMS IN CASE B (checked against the recorded formulas). Write r = p/q in lowest terms.
- T: E = 27p^2 - q^2 > 0, t = (5 + 2 sqrt2 sqrt(E)/q)/9; e^{i alpha} = w/|w|, w = sqrt2(1 - 2t) + i(1 - t); e^{i beta} = gamma/|gamma|,
  gamma = sqrt(E) + 3pi; |gamma|^2 = 36p^2 - q^2.
- I: Delta0 = 18(5 + sqrt5)p^2 - (6 + 2 sqrt5)q^2, t = ((11 + 3 sqrt5) - 2 sqrt(Delta0)/q)/(3(5 + sqrt5)); w = (1 - 2t) + i phi^2 (1 - t);
  gamma = -sqrt(Delta0)/phi + 6 i phi p; |gamma phi|^2 = 4 phi^2 (36p^2 - q^2) (the same 36p^2 - q^2 as T).
- C: c = 1 - sqrt(6p^2 - 8q^2)/q; e^{i phi_AS} = w/|w|, w = sqrt2 c + i(3 - c); e^{i phi_CA} = gamma/|gamma|, gamma = sqrt(6p^2 - 8q^2) + i sqrt2 p.
So X = e^{2i psi} (w/conj(w) times e^{i delta}) and Y = e^{2i beta} = gamma/conj(gamma) lie in K = Q(i, sqrt2, sqrt E) (T),
Q(i, sqrt5, sqrt Delta0) (I), Q(i, sqrt2, sqrt(6p^2 - 8q^2)) (C): degree <= 8, and CM (the real radicands are totally positive;
for I, Delta0 and its conjugate are both > 0 on the family's range).

2. CASE B FOR ALL r (PROVED, T, I, C). D = 0 iff Z = X^q' Y^p' is a root of unity (p'/q' = 6p/q in lowest terms for T, I;
p/q for C). Then q' v_P(X) + p' v_P(Y) = 0 at every prime P of K, so q' divides v_P(Y).
- If Y is not a root of unity it is not a unit (Kronecker, CM), so some P has P^q' dividing gamma or its conjugate, hence
  2^q' <= |N_{K/Q}(gamma)|. Bounds: T (36p^2 - q^2)^4 < (q^2/2)^4; I (16 (36p^2 - q^2)^2)^2 < 256 (2.62 q^2)^4; C (8(p^2 - q^2))^4 <
  (4q^2)^4; and q' >= q/6 (T, I), q' = q (C). This fails for q >= 389 (T), 514 (I), 55 (C).
- If Y is a root of unity then so is X, so both angles are in Q pi: Case A, whose only member is the DICTO end, where r is
  irrational. So no member with q at or above those bounds has D = 0.
- Below the bounds, each member is certified exactly: reduce modulo a prime l = 1 mod 240 holding every square root needed,
  for both signs of the parameter's root, and check Z^240 != 1 mod l (every root of unity in K has order dividing 240). All 534
  (T), 2681 (I) and 63 (C) members certified. This is independent of the 60-digit check of section T3 TIE, which covers the
  same members and agrees.
- CONTROLS: planted X = Y = i (a root of unity) is never certified; the T DICTO end (X = 1, Y = e^{2 pi i/3}) is not certified;
  a known non-zero member (T, r = 9/46) is certified.

3. D, TRANSCENDENTAL c (PROVED). The corner K_v has vertices v, A (fixed), S = v + sigma(F - v), C = t v with sigma, t linear in c,
sigma in [sigma_sq, 1/3] > 0 and t <= t_sq < 1, so its volume sigma(t - 1) det(v' - v, F - v, v)/3 never vanishes: its lengths and
dihedral angles are real-analytic on (0, 1), and e^{i phi}, the lengths and e^{i theta} are algebraic over Qbar(c). D(c0) = 0
means finitely many Q-linear relations among the four lengths and finitely many equations prod e^{i n phi} = root of unity. An
element of a finite extension of Qbar(c) that vanishes at a transcendental c0 vanishes identically (its minimal polynomial's
constant term, a polynomial over Qbar, would vanish at c0). So the same relations hold on all of (0, 1), and D(c) = 0 there,
contradicting D(1/2) != 0 (section T3 TIE). Hence D != 0 at every transcendental c. (This uses the T3 TIE formula for D_D,
built from three disjoint cut corners on the whole family.)

4. D, ALGEBRAIC IRRATIONAL c: OPEN. OBSTACLE: the method of 2 needs one free rational ratio and a CM field of bounded degree.
For D, c of degree d gives a field of degree growing with d, not CM when c has non-real conjugates, and up to four lengths
whose Q-relations can take several shapes (rank 1: three rational length ratios, two conditions on c; rank 2 to 4: two or
more multiplicative conditions on the curve c -> (e^{2i phi_AS}, e^{2i phi_SC}, e^{2i phi_CA})). The natural tool for rank >= 2
is the finiteness of points of a curve in a torus on algebraic subgroups of codimension >= 2 (Maurin 2008; Bombieri, Masser,
Zannier), which gives finiteness but not the points; it was not applied here. Rank 1 is a rational-points problem on the
curve of two rational length ratios. Neither was done.

5. LEAN (not started). Case B needs Kronecker (in Mathlib, as the theorem that an algebraic integer whose conjugates all have
norm 1 is a root of unity), ideal norms and the closed forms: moderate. Case A needs Mann's theorem on vanishing sums of roots
of unity, which is not in Mathlib: that is the main cost of formalising T and I, and it should be scoped before any build.

ANSWER.
| solid | result |
|---|---|
| T | PROVED for all members: D = 0 only at t = 2/3 (the DICTO Heptahedron) |
| I | PROVED for all members: D = 0 only at t = 2/3 |
| C | PROVED for all members: D = 0 only at c = 0 |
| D | D = 0 at c = 0; D != 0 at every rational c with denominator <= 40 and every transcendental c; OPEN for algebraic irrational c and for rational c of denominator > 40 |
| O | one member (the half cube), known |

PRIOR ART. Library (ask-library, 1 query: multiplicatively dependent algebraic numbers on a curve, Kronecker in CM fields,
unlikely intersections, Dehn invariant in a one-parameter family): Conway-Radin-Sadun 1999 (the ideal-factorisation method,
credited above); Cuitun Coronado 2022; Cresson-Viu-Sos 2019; Singer 1938 (not relevant). The closure of the corner-cut
families: not found in the sources checked.

FINAL: T, I, C closed (D = 0 only at the DICTO end), conditional on Case A of section T3 TIE (Mann) and the T3 TIE formulas; D
open for algebraic irrational c and for rational c with denominator > 40.

With Claude (Anthropic).
