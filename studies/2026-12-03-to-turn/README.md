# T and O DICTO Heptahedra connect and turn: every close-packed stacking (3 Dec 2026)
DICTO 3 Dec: T and O "connecting and being able to turn", hexagonality (#127 v2 step 1). With Claude (Anthropic).
Script scripts/to_turn.py, log logs/to_turn.out (job to-turn, FINAL ok). Exact: points (u/3 e1 + v/3 e2 + z√(2/3) e3), Fractions.

Construction (30 Nov argument, studies/2026-11-30-heptahedron-spacefiller "MIXED T + O"): the tetrahedra and octahedra between
consecutive close-packed layers, each cut into its centre pyramids, each pyramid's three outer corners cut at 1/3 = T and O DICTO
Heptahedra; the cut corners at each atom make a one-third star (48 corners: 24 from T, 24 from O pyramids).

Checked exactly for the words ccccc, hhhhh, chchc, chcchchcc (region of horizontal radius 3 edges):
- Honeycomb: every core edge in exactly 2 tetrahedra + 2 octahedra (angles 2·70.53° + 2·109.47° = 360°), every core face in 2
  cells, every core atom in 8 tetrahedra + 6 octahedra. No heptahedron crosses a layer plane (each lies in one cell).
- Contacts across a layer plane: at every c plane only tetrahedron–octahedron, so T meets O hexagon to hexagon; at every h plane
  only tetrahedron–tetrahedron and octahedron–octahedron (T–T, O–O). Each T–T pair is a triangular bipyramid, so the bipyramid
  body of #127 Theorem 5 appears at every h plane.
- The turn: the upper half turned 60° about the vertical axis through an atom of the middle layer is exactly the stacking with
  that one letter flipped (c ↔ h), and every heptahedron is kept whole (those below unmoved, those above turned): 2012–3344
  heptahedra in the region, all matched.
- Stars: exactly one star shape at every c atom and one at every h atom; the h star is the c star with its upper half turned 60°.
  (c star: one-third copy of the pyramids round an fcc atom, cuboctahedral; h star: round an hcp atom, triangular orthobicupola.)
- Controls: 120° turn changes nothing (positive); upper half shifted by e1/3 is not a honeycomb (171 bad edges; negative).
So T and O heptahedra with the two stars build every close-packed stacking, and turning one layer 60° changes only the stars on
that plane. Contrast step 0 (studies/2026-12-03-trd-twist): RD heptahedra lose 12 pieces at the turning plane; here none.
Scope: finite region, four words, one turn each; every word follows by turning one plane at a time (each turn local): argument.

LEADS: (1) the c and h stars vs the RD and TRD (the stars are dented one-third copies of the cuboctahedron / orthobicupola
neighbourhoods; RD/TRD are the Voronoi cells); (2) Lean: the turn at one plane, as #127 module Reduction; (3) prior art: the
gyrated tetrahedral-octahedral honeycomb is classical (Conway et al., Grünbaum); the cut pieces and stars are the new part.
