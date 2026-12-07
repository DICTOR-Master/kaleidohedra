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

## CORRECTION (same day): the golden zonohedra are NOT lattice cells (scripts/unimodular.py, FINAL ok)
Classical test (a zonohedron tiles by translations only if its zone vectors are unimodular: all nonzero triple volumes equal). Controls:
RD and truncated octahedron unimodular. DICTO skewed RD and ED #16: triple volumes 0.5 and 0.809 (ratio φ): NOT unimodular; ED #18:
three values. So none is the Voronoi cell of a lattice, and the placements above ("golden-sheared fcc" for the skewed RD, ED #16's
Selling values) are WITHDRAWN: place.py's metric solver gave false positives, because translations built from golden vectors do not
form a discrete lattice and the solver did not check that no further lattice point cuts the cell. (The box results stand: the four
rhombus blocks are parallelepipeds, which tile by translations.) Consequence for the map: DICTO's golden zonohedra sit OUTSIDE
Fedorov's lattice cells; they fill space only in other ways (several orientations, or with partner blocks, as the DICTO FCC build does).
Next: confirm how the DICTO FCC build fills (orientations/partners) from the app recipe; that is the honest place of these solids.

## RESOLVED (same day): the correction above is itself WITHDRAWN (scripts/cover.py, reconcile.py; FINAL ok)
Direct tiling test (translates by the lattice of the cell's face translations; volume ratio; 3000-4000 random points):
- DICTO skewed RD (DICTO FCC): ratio 1.000000000, every point covered exactly once: **it tiles by translations**, as the app states
  (one linear map carries fcc's 12 neighbour vectors onto its face translations). So the placement stands: a golden-sheared fcc,
  Selling (1, 1, 0, 0, 1/φ, 1/φ). The relation among its directions is g4 = −φ g1 − φ g2 − g3.
- DICTO skewed ED #16: ratio 1, every point once: **tiles by translations**; its placement (Selling (0, 1, 1, 1/φ, 1/φ, 1/φ)) stands.
- DICTO skewed ED #18: inconclusive (my choice of three translations gave a sub-volume; the metric solver also found none). Kaleidohedra,
  DICTO's engine for shearing and searching lattices, catalogued it (TARGETS.md #18): check against its own lattice data next.
The "unimodular" criterion (equal triple volumes) was misapplied: the skewed RD tiles although its triple volumes differ (0.5, 0.809).
