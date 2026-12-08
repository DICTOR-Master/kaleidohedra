# Centre pyramids: Proposition 2 and the figures of the draft "Dehn Zero, Yet No Tiling, Until the Heptahedral Cut" (DICTO 9 Dec 2026)

With Claude (Anthropic). All runs on the compute host.

- scripts/dihedrals.py (logs/dihedrals.log, FINAL ok): for the 5 Platonic and 13 Catalan solids, cos theta = 1/(2R^2) - 1 with R the
  dual's circumradius at edge 1 (classical closed forms, each checked against an independent numerical construction to 1e-9; snubs by a
  vertex orbit of the chiral group solved for equal edges); the minimal polynomial of 2 cos theta computed exactly (resultants for the
  snubs); theta in Q pi iff 2 cos theta is an algebraic integer with all conjugates in [-2, 2] (Kronecker). Only the cube (y), the RD
  (y + 1) and the RT (y^2 + y - 1) pass. Controls: arccos(1/3) irrational, 2 cos(2 pi/7) rational.
- scripts/figs.py (logs/figs.log, FINAL ok): figures 1-3 (house renderer via the lattice-cell figures' common.py); checks: face and cone
  counts, cone volumes = exact solid volumes (1, 16, 20 phi^3), hands 12 + 12 (cube, achiral), 24 + 24 (RD), 60 + 60 (RT), all pieces
  congruent or mirror images, the flip of the RT piece is the other hand.
- scripts/shots.sh (house shots.mjs), scripts/compose.py (logs/compose.log): cards in renders/cards/, copied to the paper's figures/.
