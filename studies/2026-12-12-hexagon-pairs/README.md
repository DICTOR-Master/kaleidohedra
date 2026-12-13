# Two heptahedra sharing a hexagon, one point up, one point down (12 Dec 2026)

DICTO 12 Dec 2026: "an interesting new way to connect the heptahedra ... connect one into a pit and one adjacent point up";
clarified: "2 adjacent heptahedra sharing a hexagon of contact, one point up, one point down". With Claude (Anthropic).

Pilot scripts/hex_pairs.py (float, tolerance 1e-9; data/hex_pairs.json; FINAL ok). For each of the five DICTO Heptahedra
(edge-3 solids, pieces from layer2.py of study 2026-11-30-heptahedron-spacefiller): every congruent copy that covers the
whole hexagon from the other side, classed up to the piece's own symmetry. Every piece gives EXACTLY TWO pairs:

1. TWISTED pair (the copy is the point reflection through the hexagon centre; for T, O, I pieces = turned 60 deg about the
   axis, so each triangle face sits over a pentagon face). Convex and centrally symmetric; at all six hexagon edges the two
   dihedral angles add up to 180 deg, so the faces run on flat: the pair is a parallelepiped. This is #126 Corollary 2
   (piece + its point reflection = parallelepiped; translates of it fill space: the brick tiling), and the flip of the
   shell-growth rule (pit key study, 5 Dec).
2. MIRROR pair (the copy is the mirror image in the hexagon plane; point straight over point, triangle over triangle).
   Not convex; hull / union = 1.041667 (float; 25/24 to be checked exactly) for all five. Dihedral sums at the six hexagon
   edges (180 = flat, above 180 = a notch):
   - tetrahedron piece: 289.47 / 70.53 alternating (three notches, three sharp ridges);
   - octahedron piece: 250.53 / 109.47 alternating;
   - icosahedron piece: 221.81 / 138.19 alternating;
   - cube piece: four flat, one 270, one 90; dodecahedron piece: four flat, one 243.43, one 116.57.
   Never in the brick tiling (there every hexagon contact is the twisted one). Whether mirror pairs fill space, alone or with
   other pieces: OPEN (next pilot).

## DICTO's pair as built (photos IMG_2812, IMG_2813; "they share six balls")
The pilot above read "hexagon" as the outer hexagon face; DICTO's Zome pair is a different contact. Traced from the photo
and confirmed by DICTO (six shared balls): the two pieces touch PENTAGON TO PENTAGON in one plane, offset, one point up and
one point down. The six balls of the hexagon of contact: the two long-edge tips (corners of both pieces); the two hexagon
corners of each piece, sitting at the middle balls of the other piece's long edges. The contact region is each pentagon
with its point corner cut off at the halfway points of its long edges.
Exact check scripts/pent_pair.py (Q(sqrt5), data/pent_pair.txt, FINAL ok), all five pieces: piece 2 = piece 1 turned
through m = (X + Y)/3, the midpoint of the two tips (point reflection); the six balls as stated; the pieces lie on opposite
sides of the pentagon plane (no overlap); 2(m - c) = -(2/3)Z, a step of the brick lattice L, so this contact occurs in the
brick tiling of #126 and in the shell growth (the neighbour across a pentagon). Control: turned through the hexagon centre
instead (the brick pair), the six-ball contact is absent (5 of 5).

## The six-ball pair as ONE piece fills space (DICTO 12 Dec: "if that was one piece could it fill space")
Yes, by translations alone. Proof (exact, from #126 Corollary 2): the brick tiling is {P + l, (2c - P) + l : l in L}
(P the piece, c its hexagon centre, L the lattice of the shell moves (2/3)X, (2/3)Y, (2/3)Z). The six-ball pair is
Q = P u (2m - P) = P u ((2c - P) - (2/3)Z) (pent_pair.py). Since -(2/3)Z is in L, the translates Q + L contain every P + l
and every (2c - P) + l exactly once: Q + L IS the brick tiling, regrouped. So Q tiles space by the lattice L, for all five
heptahedra. Same for the other two pentagons (shifts -(2/3)X, -(2/3)Y): each piece has three six-ball pairs, besides the
brick pair (shift 0), and all four tile by L. Q is not convex (a lattice tile that is not a parallelohedron).

## The trimmed pair (DICTO 12 Dec: "if the two sticking out tetrahedra are removed so all faces are irregular pentagons")
Each piece's point cut off through the middle balls of its three long edges: each piece becomes the tetrahedron cut at all
four corners at 1/3; the two share a whole hexagon (the old hexagon of contact), turned through its centre m.
- Shape (scripts/trimmed_pair.py, float pilot, FINAL ok; the reasons are exact): CONVEX and centrally symmetric, with
  8 faces: 6 pentagons and 2 triangles, 12 corners, for all five pieces. Exact reason: at each edge of the shared hexagon
  the face of one piece and the face of the other are parallel planes through that edge (a corner-cut triangle is parallel
  to the opposite face of the tetrahedron, and the turn keeps planes parallel), so they lie in one plane; each hexagon +
  triangle merges into a pentagon (two straight angles). The 2 triangles left are the far corner cuts (at Z), one per piece:
  not all faces are pentagons.
- By translations alone: NO, for all five. A convex solid that tiles by translations has centrally symmetric faces
  (Minkowski); a pentagon is not.
- With turns allowed: the Dehn invariant. The removed points are copies of the centre tetrahedron T at 1/3 size, so
  D(trimmed pair) = D(pair) - 2 D(T)/3 = -2 D(T)/3 (the pair tiles, so D(pair) = 0). A space-filler has Dehn invariant 0
  (Debrunner 1980). D(T) is nonzero for the dodecahedron, icosahedron, tetrahedron and octahedron pieces: in each, every
  dihedral angle of T is a rational multiple of pi except the one at the three outer edges (half the solid's dihedral
  angle delta, with cos^2 delta = 1/5 for the dodecahedron, 5/9 for the icosahedron, 1/9 for the tetrahedron; for the octahedron
  the angle itself is arccos(1/sqrt3), cos^2 = 1/3), which is not (cos^2 of a rational multiple of pi, when rational, is 0, 1/4, 1/2, 3/4 or 1). So for D, I, T, O: the trimmed pair
  fills space in NO way. For the cube piece T is Sommerville's No. 2 (it tiles), D(T) = 0: not excluded; whether the trimmed
  cube pair fills space with turns is OPEN (next pilot).

## The points moved to the far ends: a parallelepiped (DICTO 12 Dec: "if you put them back at the now truncated ends it becomes a parallelepiped", "with six diamond faces")
Yes, a parallelepiped (scripts/points_moved.py, float with corners merged by distance, FINAL ok; the reason is exact): the
point cut off at O is a copy of the missing corner at Z moved by (2/3)Z (both are T shrunk to 1/3, about O and about Z), so
the two points slide onto the two far triangles. The result is T cut at O, X, Y with Z kept, joined to its turn through the
centre of its hexagon: #126 Corollary 2 for the same tetrahedron with Z as the kept corner. Six faces, convex, volume
(16/9) T = the cell of the brick lattice; its corners are the box on the edges (2/3)(O - Z), (2/3)(X - Z), (2/3)(Y - Z).
Diamonds (rhombi): one pair of the three pairs of faces, for the icosahedron, tetrahedron and octahedron pieces (the pair
spanned by the two equal edges (2/3)(X - Z), (2/3)(Y - Z): a 60/120 rhombus); none for the dodecahedron and cube pieces.
Icosahedron piece (DICTO's build): edges 2, 2 and 3 sin 72 * 2/3 = 1.90211 (edge 3 solid), angles 60, 58.28, 58.28 deg: the
other four faces are close to diamonds (sides 2 and 1.902) but not exactly.
(Fault met and fixed: corners merged by rounding left near-duplicates and gave 8 faces for D and I; now merged by distance,
also in trimmed_pair.py.)

## Both pairs in one model (DICTO 13 Dec, from his PET-bottle model of the six-ball pair)
DICTO: resting on a side with the points horizontal and opposite, "the central up and down axis could become two heptahedra
hexagon to hexagon with just the addition of two tetrahedral caps". Yes, from the two exact results above: six-ball pair Q =
trimmed pair + the 2 points (at O); trimmed pair + 2 caps on the far triangles (at Z) = the parallelepiped = two heptahedra
(T cut at O, X, Y, corner Z kept) hexagon to hexagon. So Q + the 2 caps = the vertical hexagon-to-hexagon pair (the brick
cell) with the 2 horizontal points still on: both pairs share the trimmed core. Each cap = T at 1/3 size (same as a point).
The vertical heptahedra keep an outer corner (Z), not the centre corner: for D, I, T, O pieces they are not congruent to the
DICTO Heptahedron of that solid (cube: to be checked).
DICTO 13 Dec: his PET-bottle pair model is built on the octet RD sphere (octahedron or tetrahedron piece; asked which), not the Cleo-Icos. Octahedron piece: kept centre corner = three right angles; the vertical pieces keep an outer corner (face angles 45, 45, 60): not congruent.
