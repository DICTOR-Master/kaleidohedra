# Yangma solids (from DICTO's yangma kit, 31 Dec 2026): exact evaluation

The yangma is Liu Hui's third of the cube, corners (0,0,0) (1,0,0) (0,1,0) (1,1,0) (0,0,1). DICTO's kit lists 19 convex
face-to-face unions of up to seven yangmas. Exact rechecks (Fractions, sympy, the field Q(sqrt2, sqrt3)); scripts in scripts/.

| Claim | Status |
|---|---|
| 4-4 (affine octahedron, volume 4/3) cannot fill space, any isometries, mirrors allowed | new, exact: corner (0,1,0), 309 states, 0 completions (xcorner.py) |
| 5-1 cannot fill space | new, exact: corner (0,1,1), 53 states, 0 completions |
| 2-0, 2-2, 2-3 fill space but have no face-to-face tiling | new, exact: one vertex star each (xcorner_f2f.py); tilings exact (tilecheck.py) |
| six pair tilings (e.g. 2 x 4-1 + 1 x 4-4, lattice (1,0,0),(0,1,2),(0,0,4)) | new, exact (tilecheck.py) |
| all 21 single-solid tilings of the kit | exact (tilecheck.py) |
| face-to-face impossible for 4-0, 4-1, 5-0, 7-0, 7-1; "not on the cubic grid" results; 4-4 with 5-1 | numerical only (kit), not rechecked |
| the list of 19 is complete | not checked |

Goldberg identifications (exact similarity, Groebner): 1-0 = 5-IV at the cube; 2-1 = 8-V at t = 1/3; 2-3 = 5-IX (a = 1);
2-4 = 6-IX; 4-2 = 7-XXXIV at t = 0; 4-3 = 5-III; 6-2 = 6-VI; 7-0 = 7-XXXIV-1 at t = 0; 3-0, 6-0 boxes. 4-4 has 8-V's type and is
an affine image of it but is similar to no member (edge classes 2,2,4,4 against 8-V's 4,2,6). 2-0, 2-2, 4-0, 4-1, 5-0, 5-1, 7-1
not in his tables; 6-1 not yet compared with 8-XIV, 8-XXI-1, 8-XXII-1, 8-XXIII-1.

Controls: corners of known fillers (4-3 all; 2-1, 1-0, 2-3, 3-0 those that finished) are never refuted; the face-to-face search
surrounds every corner of 2-1, 2-4, 4-3.

Prior art: no study of convex yangma unions or 4-4 found in the sources checked (OpenAlex citations of Akiyama-Seong 2015,
OpenAlex "yangma", the tetrapak study's search table, web searches, MathWorld). To read: two 1973 titles, "The yangma and the
rhombic dodecahedron" and "The Cube Dissected into Three Yangma".

Open before a paper: 6-1 against 8-XIV and 8-XXI-1; t = 0 allowed in the 7-XXXIV families?; completeness of the 19; the 1973 papers.
Lean (proposed): tilings of 2-0, 2-2, 2-3 (small); no face-to-face tiling for 2-3, 2-0, 2-2 (small to medium, tetrapak-five
Rigid/Tree carry over); pair tiling (small); 4-4 does not fill space (large: needs a corner-cover lemma and Q(sqrt2, sqrt3) placements).
Placement recommended: a new paper, the yangma companion to The Five-Tetrapak Solid (awaits DICTO).
