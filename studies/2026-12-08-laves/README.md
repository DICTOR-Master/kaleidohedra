# Laves phases (DICTO queue 7 Dec 2026, item 2). With Claude (Anthropic). Float.
scripts/c15.py (FINAL ok; ideal C15 MgCu2 checked: Mg-Mg a√3/4, Cu-Cu a√2/4, Mg-Cu a√11/8; 8 Mg + 16 Cu per cubic cell):
- Mg cell = the Friauf polyhedron (Frank-Kasper Z16): 16 faces, 12 pentagons + 4 hexagons; 84 DICTO heptahedra in 4 kinds.
- Cu cell = the icosahedral Frank-Kasper cell (Z12): 12 pentagons; 60 heptahedra in 6 kinds.
- C15 altogether: 8 heptahedron kinds (centroid split; mirror images together).
(The plain Voronoi cells of the ideal points already have the Frank-Kasper face counts.)
Next: C14 (MgZn2, h stacking) and C36 (MgNi2, hc): which cells change with the stacking, as for ice (expect mixed cells at the h/c
junctions) and the heptahedron count per Laves polytype; then the Frank-Kasper link to the GBFCK metals lead (icosahedral order in metals).

## C14 (MgZn2) cells (scripts/c14.py, FINAL ok; distances = C15's): Mg 4f Friauf Z16 (84 heptahedra, 13 kinds); Zn 2a Z12 (60, 11 kinds);
Zn 6h Z12 (60, 15 kinds); C14 altogether 28 kinds (C15: 8): same Frank-Kasper faces, lower symmetry, more kinds.
## Coordination sequences (OEIS check, 8 Dec): c15_cs.py and c14_cs.py (FINAL ok; coordination 16 / 12) reproduce EXISTING entries exactly:
C15 Mg A009931, Cu A009930; C14 Mg A009939, Zn2 A009938, Zn1 A009937 (the 1990s crystal series). Not new; a validation of the method.
New OEIS candidates more likely among longer SiC polytypes (8H, 10H, 15R, 21R sites; continue DICTO's 4H/6H series, one or two at a time).
