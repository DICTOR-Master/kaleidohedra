# Lattice-cell figures for "DICTO Heptahedra in Every Lattice Cell" (DICTO 8 Dec 2026: "every lattice cell needs several more figures")
With Claude (Anthropic). All computation and rendering on the compute host; house three.js renderer (2026-12-04-ekp-vacuus render3d.py),
shots.mjs (2026-11-21-amber-ammann; run via scripts/shots.sh with PLAYWRIGHT_DIR), card composer after ekp_compose_v4.py (scripts/compose.py).
Colours label kinds (or pieces, or orbits): a neutral label palette (scripts/common.py KIND: the house five extended to eighteen), not the
app's solid colours. Kind = Gram matrix of the three edge vectors from the kept corner up to simultaneous permutation (congruence fixing
that corner, mirror images together); float samples: rounded keys asserted equal to a tolerance clustering.

Run order: `python3 figN_*.py` (each ends FINAL ok), `./shots.sh fig1 fig2 fig3 fig4 fig5`, `python3 compose.py` (FINAL ok).
Cards in renders/cards/, copied to the paper's figures/.

| paper fig | script | card | shows | checks (all FINAL ok) |
|---|---|---|---|---|
| 1 | fig1_cut.py | lattice-cut-shells.png | one cone tetrahedron of fcc's RD; its heptahedron with the cut-off corners; heptahedron + flip; = the box; shells n = 0, 1, 2 | exact (Fractions, basis (2/3)(Tk − O)): cut corners = vertices of [0,1]^3 cut by x+y+z ≤ 3/2; flip = other half; volumes 1/2, 1/2 (= 8/9 of T); shells 1, 3, 6 boxes; the rendered heptahedron equals the exact cut |
| 2 | fig2_fedorov.py | lattice-fedorov-cut.png | the five Fedorov cells cut (census samples): TO triclinic P, ED tetragonal I c/a = 2 (gap pilot's make_cells sample), RD fcc, hexagonal prism monoclinic P, box orthorhombic P | pieces = sum of face sides (72, 56, 48, 36, 24); kinds = census table 18, 9, 6, 1 (ED: 3, not in the table, ≤ 14); RD recounted in Fractions: 1 kind |
| 3 | fig3_pair.py | lattice-face-pair.png | triclinic TO, largest hexagon pair: 12 pieces coloured by orbit of {1, R_v, −1, −R_v}; axis of R_v | action free (3 orbits of 4); kind constant on orbits; the 3 orbits are 3 different kinds (bound k/2 = 3 reached) |
| 5 | fig4_dicto_fcc.py | lattice-dicto-fcc.png | fcc RD and DICTO FCC cut (faces split at centres); 2×2×2 blocks of translates of #16 and #18 | exact in Q(√5) (exact_dicto_fcc.py's zonotopes and Gram key): RD 48/1, DICTO FCC 48/12; #16, #18 (float, place.py directions, faces built zone by zone): 12 faces, face translations integral in the chosen basis, covolume = volume, the 8 translates pairwise non-overlapping (t outside int 2P on every face normal) |
| 6 | fig5_fk.py | lattice-frank-kasper.png | the Mg cell of ideal C15 (dual of Z16), cut with faces split at the corner mean (as c15.py): oblique and along a three-fold axis | exact: corners snapped to fractions and verified on ≥ 3 bisector planes and inside all others; 16 faces (12 pentagons, 4 hexagons); 84 = 60 + 6·4 pieces; 4 kinds (exact Gram key) |

Finding (fig5_fk.py): the corner mean equals the area centroid only on the 4 hexagons of the C15 Mg cell, not on the 12 pentagons. The
paper's §5 says "split at their centroids", while the material scripts (c15, c14, a15, sigma, layered, perovskite) split at the corner mean;
noted in the paper's status box for DICTO to settle (text unchanged).
