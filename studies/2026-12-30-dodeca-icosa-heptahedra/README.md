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

> **Name (DICTO decision 1a, 30 Dec 2026):** the flat C60 piece is the **C60 Heptahedron**; earlier sections call it Cleo-IcosF, his name from earlier the same day.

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
- For I there is a split. The I piece is half the golden rhombohedron and 1/20 of the PITTED truncated icosahedron. The flat
  face-cone piece of Q6(e) is 1/20 of the truncated icosahedron itself. It has NO parallel faces (exact), so it is not half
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
- (e) ONE TYPE OF HEPTAHEDRON FILLS THE C60, FLAT: PROVED. Piece = the truncated icosahedron cut by the three planes
  (O, X_i, X_j) of an icosahedron face cone, that is, centre + 1 hexagon + three fifths of pentagons. It is exactly 7 faces:
  3 triangles (the pentagon fifths), 3 pentagons (the lateral planes, each through O, two pentagon centres and a hex-hex
  edge), 1 hexagon. It has 10 vertices, the face vector of the DICTO Heptahedra. 20 copies fill the truncated icosahedron
  exactly: 20 x (25/54 + 43sqrt5/270) = 250/27 + 86sqrt5/27. They are direct copies with no mirror images: the piece has the
  three mirrors of its face (checked), and the 60 rotations act transitively on the 20 faces. The I piece has no pits (DICTO 30 Dec: its three corners are cut by triangles, which
  give the hexagon; the pits belong to the 20-piece body). The flat piece contains the I piece; the difference per piece is 3/5 of one of the body's pentagonal pits. Equivalently, it is the
  icosahedron's face tetrahedron with each outer corner cut by the plane through the 1/3 points of the two outer edges, but
  PERPENDICULAR to the axis (it meets OX at t = (2 + 1/sqrt5)/3 = 0.8157) instead of parallel to the opposite face (t = 2/3).
  The same holds for other C60-type members (checked at pentagon depth x 97/100 and x 103/100: still 7 faces, 20 fill).
  CONTROL: on the octahedron the same rule returns the O piece itself (TO cap octant, same 10 vertices): the two cut rules
  coincide there.
  Other candidates checked (exact): the 60-piece vertex cone (centre + 1/5 pentagon + two 1/6 hexagons) has 6 faces, all
  quadrilaterals (the coordinator's hand count is right); its 120 halves have 5 faces; the D-type cone in the truncated
  icosahedron (over one five-fold and two adjacent three-fold axes, 60 pieces) has 6. On the D side the flat piece of the
  D hull (D hull cap the cone (C, v, v'), 60 pieces) has 6 faces, and so does the C-hull control. So the one-type flat
  heptahedron exists only on the I (vertex-parent) side, as on the O side.
  Not decided here: whether this flat piece fills space alone. Its Dehn invariant is 1/20 of the truncated icosahedron's,
  which is nonzero only on the numerical PSLQ evidence of the 30 Nov study. The obstacle is the Q-independence of the two
  dihedral angles and pi.

## Answer to DICTO's question in one paragraph

The cube/octahedron link splits into two different facts for D and I. (1) Parallelepipeds: the D piece's cell is spanned by
one golden edge and two golden long diagonals (Q5), exactly as the C piece's cell is spanned by one cube edge and two cube body
diagonals. (2) Bodies and C60: the I side carries the canonical C60. Twenty I pieces have it as hull, and twenty flat face-cone
heptahedra of one type fill it exactly (Q6(e)), as the 8 half cubes fill the truncated octahedron. The D side lies on the
truncated-dodecahedron side of the same 32-direction family. What does NOT carry over is the "same pieces grouped two ways in one
filling": impossible for D and I (rank 6 module, Q3), possible only because the octahedron's lattice is a lattice (even C fails).

## Figures (looked at before these lines)

figures/dodeca-icosa-heptahedra.png (scripts/render_dodeca_icosa.py, see-through, D violet, I blue, DICTO mark). Seen: the
60 D pieces with their decagon/triangle hull and the dark pits at face centres and vertices; the 20 I pieces with the
truncated-icosahedron hull and 12 light pentagonal pits, hexagons full; one flat face-cone piece among 20 glass ones filling
the truncated icosahedron; the D parallelepiped (thin, angles about 40 deg, hexagonal cut visible) and the prolate golden
rhombohedron each as piece + grey reflection; the I piece inside the flat piece, the three small grey corner wedges being the
pit fifths.

## FLAT C60 PIECE: RENDER AND SPACE TEST (30 Dec, DICTO "I would like to see a render and we should test whether the C60 heptahedra fills space"; "does it still fill space infinitely in shells?")

Names (DICTO, 30 Dec). Cleo-Icos = the TETRAHEDRON (centre + one icosahedron face). The DICTO Icosahedron Heptahedron = the
Cleo-Icos with its three outer corners cut parallel to the opposite faces at t = 2/3 (the I piece of this README). Cleo-IcosF = the
flat C60 piece of Q6(e): the truncated icosahedron cut by the cone from its centre over one icosahedron face, which is the same
Cleo-Icos with its three corners cut square to their axes at t = (2 + 1/sqrt5)/3 = 0.8157. It has 3 triangles, 3 pentagons and
1 hexagon, with 10 corners, and 20 direct copies fill the canonical C60. The pits belong to the 20-piece body of DICTO Icosahedron
Heptahedra (at the 12 five-fold vertices), not to any piece. Cleo-IcosF closes them: its 20 copies have no pits.

RENDER (scripts/render_flat_c60.py on the compute host, results/render_flat_c60.out; figures/cleo-icosf-render.png; see-through
glass, icosahedron blue (58,112,205), the DICTO mark tinted in that blue; each panel drawn alone, cropped to its object and scaled
to fill its cell; no panel touches its canvas edge (checked in the script). figcheck.mjs checks HTML/PDF pages, so it does not apply
to a PNG. Looked at before these lines.) What each panel shows:
(a) Cleo-IcosF alone from two views, the visible faces labelled. From outside: the hexagon, two of the triangles and a pentagon.
From the centre side: the pentagons meeting at the centre. (b) Cleo-IcosF solid among the other 19 as faint glass, filling the
C60. (c) The 20 pieces pulled apart from the centre. (d) Both cut from the Cleo-Icos tetrahedron, at one scale, in a side view along
one corner axis (dashed: centre to corner X), with the cut triangles dark. Left: the DICTO Icosahedron Heptahedron, its cut
slanting through t = 2/3. Right: Cleo-IcosF, its cut square to the axis at t = 0.816. (e) The two 20-piece bodies at an angle,
with the C60 outline in black. Left: 20 DICTO Icosahedron Heptahedra, the corner-cut triangles dark and sunk below the outline at
the 12 five-fold vertices (the pits). Right: 20 Cleo-IcosF, flush with the outline (the C60 itself).

SPACE TEST (scripts/flat_c60_dehn.py on the compute host, results/flat_c60_dehn.out: 17 PASS, FINAL ok, 3 s after the geometry).
It is exact: the geometry is in Q(sqrt5) from dodeca_icosa.py; the angles are tested in sympy by minimal polynomials. A dihedral
angle theta is a rational multiple of pi iff e^{i theta} is a root of unity, iff its minimal polynomial is cyclotomic. No floating
point enters any decision.
(A) DEHN INVARIANT: NON-ZERO, so Cleo-IcosF is EXCLUDED as a space-filler.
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
- D(Cleo-IcosF) = a (x) (3 theta1 + (3/2) theta2) = (3/2) a (x) (2 theta1 + theta2) = (3/2) a (x) alpha  (mod Q pi).
- alpha is not a rational multiple of pi: 2 cos alpha = 2/sqrt5 has minimal polynomial x^2 - 4/5. That is not in Z[x], so 2 cos alpha
  is not an algebraic integer, and by Niven / Dehn 1901 alpha is not in Q pi. The root-of-unity test agrees. In Lean this is
  wordAlpha_not_ratPi (dicto-geometry-lean, lib/DehnCanon/Dehn4Words.lean). A tensor a (x) [alpha] with a != 0 and [alpha] != 0 in
  R/Q pi is non-zero (tensor over Q of two non-zero vectors), so D != 0.
- Cross-check: D(TI) = a (x) (60 theta1 + 30 theta2) = 30 a (x) alpha = 20 D(Cleo-IcosF), as it must be, since 20 congruent copies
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
copies of Cleo-IcosF exists.
SHELLS (DICTO: "does it still fill space infinitely in shells?"): NO.
- (i) The shell rule of the 30 Nov study does not carry over. That rule moves copies by (2/3)(X - centre) for the three cut corners
  X, and within each sector the growth is the brick tiling, where a piece and its point reflection make one parallelepiped cell.
  This needs the piece to be half of a parallelepiped. Cleo-IcosF has no parallel faces (exact, Q4), so it is half of no
  parallelepiped, and the rule's pairing cannot occur.
- (ii) More strongly, since D(Cleo-IcosF) != 0 it fills space in NO way at all, shells included: infinite shell growth round the
  C60 core would be a tiling of space by congruent copies, which Debrunner's theorem forbids. Only finite clusters remain, such
  as the 20-piece C60 core itself.
- (iii) Not needed: the question is decided.
- Contrast: the DICTO Icosahedron Heptahedron (Dehn 0) grows in shells 1, 3, 6, 10 x the body. Its corner cut at 2/3 (cut fractions
  summing to 1) is what makes its Dehn invariant vanish (#126 Proposition 4, dehn_cut). Cleo-IcosF's square cut closes the pits of
  the body but brings back a non-zero Dehn invariant, so its C60 is a closed body and cannot be grown into space.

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
