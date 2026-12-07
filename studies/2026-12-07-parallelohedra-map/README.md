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

## Is the golden shear a copy of the Bain picture? (scripts/parallel.py, FINAL ok)
- Bain line (bct), Selling: c/a 1 -> (1,1,1,1,1,1) TO; 1.2 -> (0.389×2, 1×4) TO; √2 -> (0,0,1,1,1,1) RD; 1.6 -> (0, 0.28, 1×4) ED;
  2 -> (0, 1×5) ED; 2.5 -> (0, 0.471×4, 1) ED. DICTO FCC (0,0,1/φ,1/φ,1,1) and ED #16 (0,1/φ×3,1×2) are NOT on the Bain line and not
  a rescaled copy of it: the parallel is not one of proportions.
- **Exact structural parallel (zones):** the Bain ED's fifth zone (the 4-fold axis) is the SUM of two of the RD's directions
  (z ∝ g2 + g3, using g1 + g2 + g3 + g4 = 0); DICTO's skewed ED #16's fifth zone is E16 = g1 + g2, the sum of two of the skewed RD's
  directions (coefficients exactly 1, 1, 0). So ED #16 is built from DICTO FCC exactly as the Bain ED is built from the RD: add the sum of
  two zone directions as a fifth zone.
- ED #18's fifth zone is E18 = g2 + (1/φ) g3: not such a sum, consistent with its failing the direct tiling test with the shortest
  translations; settle with Kaleidohedra's lattice data.

## Stackings built from heptahedra, then sheared (scripts/sheared_hepta.py, FINAL ok)
Fact (exact, elementary): #126's cut points sit at 1/3 along edges, preserved by every linear map, so a linear image of a heptahedron tiling
is a tiling by DICTO heptahedra. Counts (192 heptahedra = 4 cells; kinds by apex-fixed corner matching, mirrors together):
| stacking | identity | Bain c/a 1.2 | Bain to bcc | golden shear (fcc -> DICTO FCC) |
|---|---|---|---|---|
| fcc ABC | 1 | 12 | 12 | 24 |
| hcp AB | 3 | 18 | 18 | 42 |
| ABAC | 3 | 21 | 21 | 48 |
DICTO's own skewed RD, cut directly: 48 heptahedra in 16 kinds (its cell is not the golden-shear image of the RD: the shear maps fcc's
neighbour vectors to its face translations, not the RD's zones to its zones).
Consequence: every lattice is a linear image of fcc, so EVERY lattice is tiled by DICTO heptahedra (images of the RD's 48): 1 kind at fcc,
12 along the Bain line, at most 24 in general (the RD's central symmetry pairs its 48 pieces, mirror images counted together); the golden
shear reaches the general 24. (To state exactly: the 24 bound and its attainment.)

## BCC (scripts/bcc_hepta.py, FINAL ok)
Cut from each lattice's own cell: fcc RD 48 heptahedra in 1 kind; **bcc truncated octahedron 72 in 2 kinds** (one from the squares, one
from the regular hexagons); simple cubic cube 24 in 1 kind. bcc reached instead as the Bain image of the RD tiling needs 12 kinds per
cell. So for bcc its own cell is far better: the three cubic lattices need 1, 2 and 1 kinds. Reading: the least number of heptahedron
kinds for a lattice comes from cutting its OWN cell; the "every lattice <= 24" bound (via images of the RD) is an upper bound, not the least.

## Census: DICTO heptahedra on every Bravais lattice (scripts/census.py, FINAL ok; cubic controls 1 / 2 / 1)
Each lattice with generic parameters in its class, cut from its own Voronoi cell:
| lattice | cell | heptahedra | kinds |
|---|---|---|---|
| triclinic P | truncated octahedron | 72 | 18 |
| monoclinic P | hexagonal prism | 36 | 9 |
| monoclinic C | truncated octahedron | 72 | 11 |
| orthorhombic P | box | 24 | 6 |
| orthorhombic C | hexagonal prism | 36 | 6 |
| orthorhombic I | truncated octahedron | 72 | 6 |
| orthorhombic F | truncated octahedron | 72 | 7 |
| tetragonal P | box | 24 | 3 |
| tetragonal I | truncated octahedron | 72 | 4 |
| trigonal R | RD type | 48 | 3 |
| hexagonal P | hexagonal prism | 36 | 3 |
| cubic P | cube | 24 | 1 |
| cubic I | truncated octahedron | 72 | 2 |
| cubic F | RD | 48 | 1 |
The most general lattice needs 18 kinds (72 pieces; the cell's central symmetry and each face's half-turn pair them in fours). Symmetry
lowers the count step by step down to 1 (fcc, simple cubic). The cell type for monoclinic P and the generic values are choices of
representative; special members of a class can need fewer kinds. To make exact: the bound 18 (72/4) for every lattice, with proof.

## 8 Dec belts check (scripts/belts.py, FINAL ok): DICTO FCC belts 6,6,6,6; ED16 and ED18 belts 6,6,6,6,4: all three are parallelohedra
(tile by translations; Venkov 1954 / McMullen 1980). ED18 no longer open (earlier failure: wrong choice of three translations).

8 Dec (DICTO: "a few proofs we can make more solid"): Theorem 2's counting step in Lean 4 + Mathlib, lean/Count.lean
(kinds_mul_card_le, pair_bound, total_bound; axioms propext, Classical.choice, Quot.sound) and negative control lean/NegCount.lean
(without freeness the bound is false; proved). Built in its own project sharing the #126 library's Mathlib. Geometry (freeness, kind
constant on orbits, sum of k = E) are hypotheses. Proposition 3 (shell build fills space) is #126 Theorem 7, already machine-checked there
for one cone (Shells.lean window_cover, cone containment; Corollary.lean disjointness).

8 Dec CORRECTION (exact recount; DICTO: "proofs more solid"):
- scripts/exact_dicto_fcc.py (FINAL ok): DICTO FCC cut directly needs 12 kinds (exact; face centres or feet, feet inside the faces), not
  16: the float 16 was rounding (7 digits) splitting equal values after a frame rotation (4-6 digits give 12). All 48 linear maps sending
  fcc's face translations onto DICTO FCC's give 12 kinds, not 24.
- sheared_hepta.py's "golden shear" and "Bain" columns are VOID: its frame change R was not the frame of its own stacking, so the
  "golden shear" did not map the stacking's fcc onto DICTO FCC's lattice (0 of 12 neighbours) and the "Bain c/a 1" image was not bcc
  (neighbour shells 2,4,4,2). scripts/exact_bain_images.py (FINAL ok; control: 8 and 6 neighbours): the Bain image of the cut RD needs 3
  kinds (c/a 1.2 and bcc), not 12. The hcp/ABAC shear columns (42, 48) are withdrawn.
- census.py counts are stable at 5 and 7 digits (no rotation); kept as float samples.
