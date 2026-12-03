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
  only tetrahedron–tetrahedron and octahedron–octahedron (T–T, O–O). Each T–T pair is a triangular bipyramid, cut as two tetrahedra (4 + 4
  heptahedra); CORRECTION 4 Dec: this is NOT the six-heptahedra bipyramid body of #127 Theorem 5 (cut from the bipyramid's centre),
  as first stated here and in chat on 3 Dec.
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

## The stars (3 Dec, DICTO: "render the two stars", "are they like vacuus", "atomic permutahedron type", "silence ... sonar")
Rotatable render: data/stars.json (export_stars.py). All checks exact unless marked.
- Each star is one solid: 48 corners round the atom, star-shaped about it; volume √2/18 (edge 1) = 9/10 of its hull (by hand).
- VACUUS (star_vacuus.py, FINAL ok): every inner wall through the atom is shared by exactly two corners; the 48 outer faces are each
  in one corner and are exactly the one-third copies (centre the atom) of the Vacuus fins (cell centre, edge opposite the atom) of
  the 14 cells round it; all 48 such fins occur. So each star's surface is a one-third Vacuus of its neighbourhood.
- ATOMIC (star_atomic.py, FINAL ok): 27 corner points = the atom + its 12 neighbours / 3 (tips: cuboctahedron for c, triangular
  orthobicupola for h) + the 14 vertices of its Voronoi cell / 3 (dents: rhombic dodecahedron for c, trapezo-rhombic dodecahedron
  for h). Negative: c and h dent sets differ.
- SILENCE (silence_sonar.py, 50-digit, FINAL ok; Tacitus working definition of 25 Nov; degrees 1-12):
  c star: faces (area-weighted normals), tips and dents all silent in degrees 1, 2, 3, 5, 7, 9, 11; loud from degree 4.
  h star: all three silent in degrees 1, 2 only; loud from degree 3.
  So degree 3 hears the letter: c is silent there, h is not. (Odd degrees vanish for c by its centre of symmetry; degree 2 vanishes
  for both: classical for the 12-neighbour shells of fcc and ideal hcp.) Control: cube normals silent 1-3, loud 4.
- SONAR (numerical, 1° grid; figures/star-sonar.png): one echo per ray; echoes from 0.2048 (deepest dent, a tetrahedron centre / 3
  = 0.2041) to 1/3 (tips). The lower hemispheres of c and h echo identically (control); the upper hemispheres differ by up to 0.082:
  the same echo pattern turned 60°. The echo map's own spectrum: c first heard at degree 4, h already at degree 3 (numerical).
- TILING ALONE (star_tile.py, exact; job star-tile): scope = copies in the 2 orientations of the hexagonal frame's symmetries,
  translations in the module of the star's vertices, every period lattice by Hermite normal form. Controls: RD lattice tiling found
  at N = 1 (positive); cuboctahedron none at N = 1 (217 lattices) and N = 2 (1085 lattices) (negative).
  N = 1 (one copy per period, all 4550 period lattices, complete): NO lattice tiling, for the c star and for the h star.
  N = 2 (two copies per period, all 20150 period lattices of index 72, complete): NO tiling, for the c star and for the h star
  (about 2.9 h each). The h job's own "FINAL FAIL" line only reflects that the RD control was run in the c job, not in the h job
  (logs/star_tile_c.out, logs/star_tile_h.out).
  So in this scope neither star fills space alone with one or two copies per period. Not a proof that no tiling exists (larger
  periods, other orientations and non-module translations are outside the scope).
