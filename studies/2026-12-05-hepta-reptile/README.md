# Is a DICTO Heptahedron a rep-tile? (5 Dec 2026)
DICTO, 5 Dec: "when we built the first of our heptahedra, having the cut-off tetrahedral limbs created pits, and by filling those pits and
following that pattern the aperiodic tiling of solids began... so some similar creation which makes the steps follow on?!"; "from the
heptahedron's perspective the cut-off limbs and the remaining limb are the bumps and dips"; "1 ok start it now". With Claude (Anthropic).
Why: forcing a never-repeating stacking needs the steps to follow on across scales (a hierarchy, as Chair44's 8-chair Superchair); a
rep-tile heptahedron (k*H filled by k^3 copies) would be the direct route.
H = the regular tetrahedron (0,0,0), (3,3,0), (3,0,3), (0,3,3) cut at three corners by one third (the regular-tetrahedron piece is Conway and
Torquato's, PNAS 2006; DICTO's T heptahedron). Every DICTO Heptahedron is an affine image of H.
Search (scripts/hepta_reptile.py; jobs hrep, hrep2, hrep3, all FINAL ok): exact cover of kH by copies of H at sample points that never lie
on a face plane (all face normals are (+-1,+-1,+-1) with integer constants), so UNSAT is exact within the scope; any SAT model would be
checked exactly (disjoint interiors, volume sum).
Runs: 'affine' = translations and point reflections only (the motions that survive every affine map: the answer holds for all five DICTO
Heptahedra); 'cube' = the 48 orientations of the cube frame (regular piece only). Translations in steps of 1, 1/2, 1/3.
RESULT: k = 2 and k = 3, both runs, all three translation steps: UNSAT (12 cases; largest: k = 3, cube, step 1/3: 8882 placements,
46656 sample points). So no DICTO Heptahedron is a 2- or 3-rep-tile with copies placed by translations and point reflections on these
grids, and the regular one is not with cube-frame orientations on these grids. Scope: grids of step 1, 1/2, 1/3 in these coordinates;
k = 2, 3 only. Next (DICTO's thread): clusters of heptahedra that repeat at a larger scale; the pineapple / Scutoid-Frustum route.
Process note: hrep2's last case ran in pure-Python covering and was stopped; rerun vectorised as hrep3.
