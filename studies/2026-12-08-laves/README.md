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

## Sigma phase (CrFe type) (scripts/sigma.py, FINAL ok: GATE passed, site counts 2/4/8/8/8 and Frank-Kasper faces 12/15/14/12/14)
2a Z12 (12 pentagons) 60 heptahedra, 9 kinds; 4f **Z15** (12 pentagons + 3 hexagons) 78, 21 kinds; 8i(1) Z14 72, 31 kinds; 8i(2) Z12 60,
32 kinds; 8j Z14 72, 38 kinds; 75 kinds altogether. (Site parameters approximate literature values, to cite exactly; with real, non-ideal
parameters the kind counts are large and not minimal: they reflect low symmetry, not a design.)
All four Frank-Kasper cells now covered (Z12, Z14 from A15/sigma, Z15 from sigma, Z16 from Laves). Simple law: a Frank-Kasper cell Z(12 + h)
has 12 pentagons and h hexagons, so it splits into 60 + 6h DICTO heptahedra: Z12 60, Z14 72, Z15 78, Z16 84.
