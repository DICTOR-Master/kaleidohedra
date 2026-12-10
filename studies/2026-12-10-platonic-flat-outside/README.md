# Version 2 of the Platonic #126 bodies: pits filled, flat outside (10 Dec 2026)
DICTO (10 Dec): "do we need gaps in heptahedra for the platonic solids, you made the one for spheres without gaps" → "yes build version 2 for all five". With Claude (Anthropic). Float; scripts/flat.py (FINAL ok), scripts/flat_render.py.

The #126 cut leaves pits wherever cut corners meet (parent corners; for C and D also face centres). Version 2 fills each pit with its corner STAR (the union of the cut corners X + (T − X)/3 at that point), so the outside is the solid itself. Heptahedra + stars = the solid (volume remainder < 1e-13).

| solid | DICTO heptahedra | stars (kinds) | stars convex | dihedral angles of the stars | stars made of heptahedra? |
| tetrahedron | 4 | 4 (1) | NO (a small tetrahedron with a notch) | 70.53° (arccos 1/3) | no: Dehn ≠ 0 |
| octahedron | 8 | 6 (1) | yes | 54.74°, 109.47° (= 2 × 54.74°) | no: Dehn ≠ 0 |
| cube | 24 | 14 (6 face, 8 corner) | yes | 45°, 90°, 120° | OPEN: Dehn = 0 |
| icosahedron | 20 | 12 (1) | yes | 69.09°, 138.19° (= 2×), 144° | no: Dehn ≠ 0 (heptahedral-sphere study, f = 1) |
| dodecahedron | 60 | 32 (12 face, 20 corner) | yes | 58.28°, 120° / 90°, 116.57° (= 2 × 58.28°), 120°, 144° | no: Dehn ≠ 0 |

Dehn argument: every DICTO heptahedron has Dehn invariant 0 (#126 Prop. 4), so a union of heptahedra has D = 0. In each star of T, O, I, D the irrational angles are one angle θ (θ/π irrational: cos θ = 1/3, 1/√3, −√5/3 halves, or the β-family with tan β = 1/φ) and its doubles, so D = (Σ positive lengths) ⊗ θ ≠ 0: no star of those four is a union of heptahedra (float angles; the irrationality is classical/argued in the zonohedra paper). Cube stars have all angles rational multiples of π: the question stays open.

App: option "flat outside" for the #126 Platonic bodies (stars in cream) — on the live list; deploy only on DICTO's word.

## Are the cube's stars made of heptahedra? (DICTO 10 Dec: "test if cube stars are made of heptahedra")
Exact volumes (cube edge 2): tetrahedron (O, F, A, B) 1/3; DICTO heptahedron 8/27; cut corner 1/81; face star (4 corners) 4/81 = (1/6) heptahedron; corner star (6 corners) 2/27 = (1/4) heptahedron.
1. Infinite: YES. #126 Proposition 5 (fractal dissection): each cut corner is a self-similar union of the solid's own heptahedra at scales 3^−k (plus a dust of volume 0), so every star (of any parent) is an infinite union of heptahedra.
2. Finite, the cube's own heptahedra at the rule's scales 3^−k (any positions, mirror images allowed): NO, exact by volume. Such a union has volume (8/27)·Σ n_k 27^−k, whose ratio to the heptahedron has a power-of-3 denominator; the stars need 1/6 and 1/4 (factors 2): impossible.
3. Finite, heptahedra at other scales (e.g. 6 copies scaled by 6^(−1/3) for a face star): volume and Dehn invariant allow it; geometric fit OPEN.
4. Other scales, edge test (scripts/cube_edges.py): the cube heptahedron's dihedral angles are 45° (×1), 60° (×2), 90° (×7), 120° (×4), 135° (×1); the face star's 45° (×4), 120° (×4); the corner star's 90° (×6), 120° (×3). Every star edge angle is a sum of heptahedron angles (45 = 45; 90 = 90 or 45 + 45; 120 = 120 or 60 + 60), so no angle forbids a dissection at any scale. Constraint for a search: the heptahedron has a single 45° edge, so each 45° edge of the face star is lined by heptahedra placed with that edge on it. Status: OPEN; next would be an exact placement search, N copies at s = (1/(6N))^(1/3) (face star), N up to ~12.
PARKED (DICTO 10 Dec: "it's a moot point as the cube builds itself at any scale without heptahedra"): no placement search; the cube divides into smaller cubes at any scale, so the question has no practical use.
Renders: RENDER-platonic-flat-outside-1012.png (five solids, pitted and filled), RENDER-platonic-pit-stars-1012.png (the seven star kinds with the Dehn verdicts). For: the paper/book that closes the question (DICTO to choose the home).

## Version 2 corrected: pits filled to the HULL (DICTO 10 Dec: "these are smooth platonic solids though")
The star fill above (fill S) gives back the smooth parent solid, which needs no heptahedra. The heptahedral sphere used fill H: fill the pits only up to the convex hull of the heptahedra. Same here (scripts/hullfill.py, FINAL ok; heptahedra + pit pieces = hull, remainder < 1e-13; render RENDER-platonic-hull-fill-1012.png, scripts/hullfill_render.py):

| solid | heptahedra | hull (corners, faces) | pit pieces (kinds) | pits, share of volume |
| dodecahedron | 60 | 60, 32 | 32 (12 + 20) | 9.94% |
| icosahedron | 20 | 60, 32 (truncated icosahedron, #126 §3) | 12 (1): 6 corners, 6 faces | 5.29% |
| cube | 24 | 24, 14 | 14 (6 + 8) | 6.49% |
| tetrahedron | 4 | 16, 16 | none: the body is already convex | 0 |
| octahedron | 8 | 24, 14 | none: the body is already convex | 0 |
Fill H is the version for the app option (now.md item 10(e)); the star-fill card is kept as the first draft.

## Infinite expansion: no pits, heptahedra only (DICTO 10 Dec: "but how about infinite expansion" → "yes put it in the study")
Answer to the first question ("do we need gaps in heptahedra for the platonic solids"): for a finite piece, yes (the pits above); in infinite expansion, no. This is #126 Theorem 7 (cone part machine-checked: disjoint11/12/22, half1/2_shift_cone, window_cover, module Shells):
- In the cone of each tetrahedron (O, X1, X2, X3), with steps a_i = (2/3)(X_i − O), a growth piece H(T) + Σ n_i a_i and a window piece H′(T) + Σ n_i a_i together make the parallelepiped at n; these parallelepipeds (n_i ≥ 0) tile the cone, and the cones of the solid's tetrahedra tile space. So the build grown for ever with its windows filled fills all space, with no gaps and no extra pieces.
- Every pit, the central body's included, is filled in the limit by window pieces. A window piece is a heptahedron of the same solid: translated for C, O, D, I (centrally symmetric), turned through its centre for T (Theorem 7(d)).
- Pits exist only at a stopped stage: the filled build of depth d contains the solid scaled by 2(d+1)/3 (Theorem 7(c)) and its outer layer is dented.
- The octahedron, the cube's dual: X_i = the unit points on the axes, a_i = (2/3)e_i, so each parallelepiped is a cube of edge 2/3 with corners on (2/3)ℤ³, cut into its two halves (each an octahedron heptahedron, #126 Proposition 3). Its infinite expansion is the ordinary cube grid, every cube in two halves: the cube grid grown from the cube's dual. Its body (8 pieces) is already convex: the truncated octahedron.
So the flat-outside version (hull fill) is needed only for a finite build that must stop with a flat outside, and only for D, I and C built from its own pieces (T and O bodies are convex; a cube can also be made pit-free as two octahedron heptahedra).

## Exact (scripts/hullfill_exact.py; DICTO 10 Dec: "make the pit counts exact")
Exact arithmetic (sympy, radicals only; every pit corner solved exactly as the meeting point of three exact planes; check body + pits = hull exactly). Cube edge 2, octahedron and tetrahedron as in flat.py.
| solid | solid | body (8/9) | hull | pit pieces | pit volumes | pits / hull |
| cube | 8 | 64/9 | 616/81 | 14 | 6 × 4/81 (face centres: 5 corners, 5 faces) + 8 × 2/81 (corners: tetrahedra, 4 corners) | 5/77 (body/hull = 72/77 as in #126) |
| tetrahedron | 8/3 | 64/27 | 64/27 | 0 | none | 0 |
| octahedron | 4/3 | 32/27 | 32/27 | 0 | none | 0 |
Correction to the float table: the cube's corner pit piece is a tetrahedron (4 corners, 4 faces), not 7/7 (the float union counted points on edges).
Icosahedron and dodecahedron: job hullfill-exact (plan ~/dicto-alerts/plans/hullfill-exact.plan).

## DICTO 10 Dec on the filled renders: "someone forgot what the shape of the cube should be"
Right: the hull of the cube's 24 heptahedra is a truncated cube (6 octagons with sides 2/3 and 2√2/3, 8 triangles; corners at the permutations of (±1, ±1, ±1/3)), so the hull fill gives a cube with its corners sliced off, not the cube. Only the corner stars (not heptahedra) restore the corners. Decision: no "flat outside" app option; the clean cubes are two octahedron heptahedra (Prop. 3) and the cube grid (infinite expansion). For #126 next version: one line that filling a stopped build to its hull truncates the solid.

## Correction (DICTO 10 Dec: "is that what you do drop something when you fail to complete?!")
The app option is NOT dropped. The completed version 2 is the STAR FILL (first section): heptahedra (8/9) + corner stars (1/9) = the solid itself, outside exactly the cube / dodecahedron / ..., for all five; exact by #126 (each cut corner 1/27 of its tetrahedron). The hull fill is kept only as a record of what it gives (a truncated cube for C). App option (e) = star fill.

## The question closed (DICTO 10 Dec: "I wanted to cover all bases and make sure a simpler full solid version wasn't possible and it isn't")
No finite set of DICTO heptahedra (any sizes, any number) makes the full tetrahedron, octahedron, icosahedron or dodecahedron: every heptahedron has Dehn invariant 0 (#126 Prop. 4), and of the Platonic solids only the cube has Dehn invariant 0 (classical; Dehn 1901 for the tetrahedron). The cube is made whole by two octahedron heptahedra (#126 Prop. 3). So the star fill is the only way to the full solid for the other four.

## Exact, icosahedron and dodecahedron (scripts/hullfill_q5.py, Q(√5) as pairs of fractions; FINAL ok)
The sympy run (job hullfill-exact) finished the icosahedron and hit its cap on the dodecahedron (radical simplification too slow); the plan's fallback, exact arithmetic in Q(√5) as pairs of fractions, reproduces the cube and the icosahedron exactly (control) and finishes the dodecahedron.
| solid | solid volume | hull | pit pieces | pit volumes | pits / hull |
| icosahedron | 10 + 10√5/3 | 250/27 + 86√5/27 | 12 | 12 × (5/162 + √5/54) (6 corners, 6 faces) | (8√5 − 1)/319 ≈ 5.2942% |
| dodecahedron | 10 + 2√5 | 250/27 + 182√5/81 | 32 | 12 × (5/162 + √5/162) (face centres: 6 corners, 6 faces) + 20 × 8√5/405 (corners: 7 corners, 10 faces) | (288√5 − 151)/4961 ≈ 9.9373% |
Body + pits = hull exactly for all five. Correction to the float table: the dodecahedron's corner pit piece has 7 corners (not 9).
