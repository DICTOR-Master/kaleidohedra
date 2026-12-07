# DICTO's early golden zonohedra on the map of Fedorov's parallelohedra (DICTO 7 Dec 2026: "long RDs, skewed RDs, skewed hexagonal
# prisms"; "there were rhombi pairs as well"; "which formed both the RDs and the prisms; half skewed RDs may form similar TOs")

With Claude (Anthropic). Float. scripts/place.py (controls pass: RD 2 Selling zeros, TO 0, regular hexagonal prism 2).
Zones ported from the app (dicto-fcc.js): DICTO_DIRECTIONS (4 golden blue lines, angles 60,60,60,72,72,72), skewed EDs #16/#18.
- **DICTO skewed RD (DICTO FCC):** RD type; it IS the Voronoi cell of its lattice in a suitable metric; Selling parameters
  (1, 1, 0, 0, 1/φ, 1/φ): an fcc lattice sheared so that one pair of its parameters is golden. A golden-sheared fcc.
- **DICTO skewed ED #16:** elongated-dodecahedron type (one zero); Selling (0, 1, 1, 1/φ, 1/φ, 1/φ).
- **DICTO skewed ED #18** and three of the four rhombus blocks: the metric solver returned none. NOT a result: every parallelepiped
  is an affine image of a cube and so a Voronoi cell in some metric, so the solver is at fault (it takes one null vector when the
  solution space has more dimensions, and that one need not be positive definite); the one block it did solve gives 5 zeros, also
  suspect for a box (3 expected). To fix: search the whole solution space for a positive-definite metric; check Selling on boxes.
DICTO's notes to follow: the rhombus pairs formed both the RDs and the (skewed) hexagonal prisms; half skewed RDs may assemble into
truncated-octahedron-like cells (the Hemi reading, as on the Bain path).
