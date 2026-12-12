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
