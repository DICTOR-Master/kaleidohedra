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
