# Perovskite polytypes (DICTO pipeline stage 4). With Claude (Anthropic). Float. TENTATIVE (see the count check below).
scripts/perov.py: close-packed AO3 layers (A on a 2 x 2 pattern, offset per layer chosen to give all-O octahedral holes), B in every
all-O octahedral hole. FINAL ok for the B check (every B has 6 O at 1/√2). Results (cells and DICTO heptahedra kinds by site):
- cubic (c, BaTiO3): A 12 faces, 1 kind; B 6 faces (cube), 1 kind; O 14 faces, 4 kinds; altogether 4 kinds.
- 2H (h, BaNiO3, face-sharing chains): A 12 faces, 3 kinds; B 8 faces, 4 kinds; O 14 faces, 10 kinds; altogether 11.
- 6H (33), hexagonal BaTiO3: two A sites (12 faces, 3 and 1 kinds), two B sites (6 faces, 1 kind: corner-sharing; 7 faces, 4 kinds: at the
  face-sharing pairs), two O sites (4 and 10 kinds); altogether 11. Again the cells record the stacking (c-type vs h-type sites).
OPEN CHECK: counts in a ball near the centre gave A 32, B 33, O 132 (O : A about 4, expected 3). Not yet explained (sampling at the ball's
edge, or a fault in the A pattern): verify the A : B : O = 1 : 1 : 3 ratio per layer exactly before using these numbers.
