# Archimedean stretches, first step: every Platonic and Archimedean solid stretched along every rotation axis (28 Dec 2026)

Concordance gap #49, "Archimedean stretches and caps; prior art for the five-fold stretch" (open). DICTO, 28 Dec 2026: "yes ... try the stretches".
With Claude (Anthropic). Status: first step done (stretches along symmetry axes, exact); caps not started; tiling leads only.

**Known / new.** Known: the construction (P plus a segment, the Minkowski sum) is classical, and its use as a design tool on Platonic and
Archimedean seeds is George Hart's *zonish polyhedra* (1998). Hart shows exactly one single-segment case: the icosidodecahedron plus one
zone along a five-fold axis, with the zone length equal to the edge, which he identifies as the Johnson solid J43. The four
regular-faced stretches are Johnson solids (J7, J15, J36, J43). The cube gives a box, a right hexagonal prism and a rhombic-dodecahedron-type
parallelohedron. The truncated octahedron along a 2-fold axis is the truncated octahedron with one zone lengthened (Fedorov). Of the 14 Platonic rows, 12 are stated in #49 itself.
Three Archimedean rows (truncated tetrahedron 2-fold, cuboctahedron 4-fold, truncated octahedron 4-fold) were found in the 12 Nov permutohedron study. New here: the complete exact
table of all 52 axis stretches of the 18 solids (35 equal-edged), with symmetry, face types and identity. **33 of the 39 Archimedean rows were not
found named or described in the sources checked.** They are all rows except CO 3-fold (J36), ID 5-fold (J43, Hart), TO 2-fold (lengthened zone) and the three rows of the 12 Nov study.
Also new as a statement here: every stretch has the Dehn invariant of its solid. That is surely classical (Minkowski additivity of degree-1 valuations) and
is proved below in a few lines.

## Question
#49 (The Polyhedral Stretching Theorem) proves that sliding an equal-edged solid P one edge-length e along a direction u gives a solid
S = hull(P ∪ (P + e·u)) with every edge e, unless u is parallel to an edge of P. It leaves open (Open question 1) which stretches of the
Archimedean solids are known and which are new, and (Open question 2) the prior art of the five-fold stretch. First step: every solid, every class
of rotation axis.

## Method (scripts/, all exact)
- `nf.py`: exact arithmetic in Q(g) = Q[x]/(m), m irreducible (checked by sympy): Q, Q(√2), Q(φ), Q(t) (tribonacci, snub cube),
  Q(ξ) with ξ³ − 2ξ = φ (degree 6, snub dodecahedron). Zero tests are exact. The sign of a nonzero element is evaluated at 90 digits with an explicit error bound and accepted only when certified.
- `geom.py`: the 18 solids from standard coordinates. The snub dodecahedron is the orbit under the 60 rotations of one exact point of Q(ξ),
  p = (1, ξ² − 1, 1 − 2ξ − 6ξ² − 2ξ³ + 2ξ⁴ + ξ⁵), found by `sd_find.py` (numeric root + PSLQ: proposes only). **Every solid is verified exactly:** one squared
  edge length, every face regular, expected counts, and full symmetry group order (48/24 octahedral, 24 tetrahedral, 120 icosahedral, 24 and 60 for the snubs).
  Exact convex hull: a float hull proposes faces. Each face is then verified exactly: its corners lie on the exact plane, all other points lie strictly inside, the polygon is strictly
  convex, the points in a face are inside it, every edge lies in exactly two faces with opposite orientation, and Euler holds.
- `stretch.py`: rotation axes come from the exact rotation matrices (axis = a column of R + Rᵀ − (tr R − 1)I). Classes are taken under the full symmetry
  group (rotations only for the snubs). For each class it computes S for u_q = q·a (a the exact axis vector, q rational near e/|a|). **Proposition 1:** the face structure of
  P + [0, λa] is the same for every λ > 0 (its normal fan is the common refinement of the fan of P and the fan of the segment, which does
  not depend on λ). So the exact face structure in the field is that of the equal-edged stretch λ = e/|a|, whose coordinates may need √3
  or √(φ + 2). A float hull at λ = e/|a| (90 digits) is compared as a cross-check (all 52 agree).
  Every edge of S is classified exactly: a translate of an edge of P (length e), a translate of the slide (e), or a slide merged with an edge
  of P parallel to u (2e). Every face is classified exactly: a translate of a face of P (n·u ≠ 0, regular), a face of P parallel to u widened by the slide, or a belt
  parallelogram (outline edge d of P) + slide. At slide e that parallelogram is a rhombus with cos² = (d·u)²/(|d|²|u|²) (exact), and a square iff d·u = 0.
- **Regular faces (exact criterion).** A face of P parallel to u becomes an (n+2)-gon (n+1 if one of its edges is parallel to u) whose edge
  directions are those of the n-gon plus ±u. In a regular (n+2)-gon consecutive directions turn by 2π/(n+2). The n-gon's turn by 2π/n, and
  inserting ±u splits at most two of the n gaps, so at least one gap of 2π/n is left. Such a face is never regular. Hence S is regular-faced iff no face
  and no edge of P is parallel to u and every outline edge is perpendicular to u. Then the outline is one planar polygon, and S is P cut there
  with a prism of height e inserted: an *elongation* in Johnson's sense. The script checks this criterion against the face list (assert).
- Symmetry kept: the elements g of Sym(P) with g·a = ±a, each checked exactly to map S onto itself (x ↦ gx, or gx + e·u when g·a = −a);
  Schoenflies name from the subgroup. Cross-check: the full symmetry group of S_e counted numerically. It equals the stabiliser in all 52 rows (no accidental symmetry).
- Identity: regular-faced stretches are matched against the app's 92 Johnson solids, Platonic, Archimedean, prisms and antiprisms (face counts,
  then sorted pairwise distances; the reference corners are floats). Prisms, boxes and zonohedra are detected exactly.
- `dehn_check.py`: the Dehn engine of studies/2026-12-22-dehn-table (copied unchanged to scripts/dehn_engine/) on nine stretches.
- `render.py`, `tables.py`: figures and tables from `results/stretches.json`.
- Runs: on the compute host, as short runs: `stretch.py` 22 s, about 125 MB; `dehn_check.py` 8 s; `sd_find.py` under 1 min. Logs: `results/stretch.log` (95/95 checks,
  FINAL ok), `results/dehn_check.log` (9/9, FINAL ok).

## Controls (all pass, exact)
- Cube along a 4-fold axis: the 1 × 1 × 2 box (2 squares kept, 4 side squares → 1 × 2 rectangles, 4 edges 2e).
- Octahedron along a 4-fold axis: J15 elongated square bipyramid (congruent to the reference).
- Dodecahedron along a 2-fold axis: DICTO's stretched dodecahedron F11: 8 pentagons, 4 hexagons, 2 rectangles (squares at slide e), 2 edges 2e.
- #49's own table reproduced: dodecahedron 5-fold 12 pentagons + 10 congruent rhombi (58.28°/121.72°, #49: 58°/122°); 3-fold 12 pentagons + 12 rhombi, six of them
  squares; icosahedron 5-fold 20 triangles + 10 rhombi, 3-fold 20 triangles + 6 rhombi, 2-fold not equal-edged; tetrahedron 3-fold = J7.
- Cross-check with the 12 Nov permutohedron study (B3, independent code): tetrahedron 2-fold = B3-16 (4 triangles, 4 rhombi 45/135, 8 corners), cuboctahedron
  4-fold = B3-49 (16 corners, 4 hexagons 90/135), truncated tetrahedron 2-fold = B3-87 (20 corners), truncated octahedron 4-fold = B3-110 (32 corners).
- Negative identity controls: the cuboctahedron 3-fold matches J35 by face counts but is NOT congruent to it (it is J36). The icosidodecahedron 5-fold matches J42 by counts
  but not by shape (it is J43).

## Results: all 52 stretches (slide = edge e; "squares" counts kept and belt squares together; "k-gon from" = a face of P along the slide, widened)

| solid | axis (ends) | faces of the stretch (edge e) | V | E | F | symmetry | all edges e | regular faces | identity | Dehn |
|---|---|---|---|---|---|---|---|---|---|---|
| tetrahedron | 3-fold (corner / triangle centre) | 4 triangles, 3 squares | 7 | 12 | 7 | C3v (6) | yes | yes | J7 elongated triangular pyramid | ≠ 0 |
| tetrahedron | 2-fold (edge midpoint / edge midpoint) | 4 triangles, 4 rhombi 45.00/135.00° | 8 | 14 | 8 | D2d (8) | yes | no |  | ≠ 0 |
| cube | 4-fold (square centre / square centre) | 2 squares, 4 × 4-gon from a square (2 sides 2e) | 8 | 12 | 6 | D4h (16) | no (4 of 2e) | no | box 1 × 1 × 2 | 0 |
| cube | 3-fold (corner / corner) | 6 squares, 6 rhombi 54.74/125.26° | 14 | 24 | 12 | D3d (12) | yes | no | parallelohedron, rhombic-dodecahedron type | 0 |
| cube | 2-fold (edge midpoint / edge midpoint) | 6 squares, 2 × 6-gon from a square | 12 | 18 | 8 | D2h (8) | yes | no | right prism over a 6-gon | 0 |
| octahedron | 4-fold (corner / corner) | 8 triangles, 4 squares | 10 | 20 | 12 | D4h (16) | yes | yes | J15 elongated square bipyramid | ≠ 0 |
| octahedron | 3-fold (triangle centre / triangle centre) | 8 triangles, 6 rhombi 35.26/144.74° | 12 | 24 | 14 | D3d (12) | yes | no |  | ≠ 0 |
| octahedron | 2-fold (edge midpoint / edge midpoint) | 4 triangles, 4 × 4-gon from a triangle (1 side 2e) | 8 | 14 | 8 | D2h (8) | no (2 of 2e) | no |  | ≠ 0 |
| dodecahedron | 5-fold (pentagon centre / pentagon centre) | 12 pentagons, 10 rhombi 58.28/121.72° | 30 | 50 | 22 | D5d (20) | yes | no |  | ≠ 0 |
| dodecahedron | 3-fold (corner / corner) | 6 squares, 12 pentagons, 6 rhombi 20.91/159.09° | 32 | 54 | 24 | D3d (12) | yes | no |  | ≠ 0 |
| dodecahedron | 2-fold (edge midpoint / edge midpoint) | 2 squares, 8 pentagons, 4 × 6-gon from a pentagon (1 side 2e) | 24 | 36 | 14 | D2h (8) | no (2 of 2e) | no | DICTO's F11 | ≠ 0 |
| icosahedron | 5-fold (corner / corner) | 20 triangles, 10 rhombi 31.72/148.28° | 22 | 50 | 30 | D5d (20) | yes | no |  | ≠ 0 |
| icosahedron | 3-fold (triangle centre / triangle centre) | 20 triangles, 6 rhombi 69.09/110.91° | 18 | 42 | 26 | D3d (12) | yes | no |  | ≠ 0 |
| icosahedron | 2-fold (edge midpoint / edge midpoint) | 16 triangles, 2 squares, 4 × 4-gon from a triangle (1 side 2e) | 16 | 36 | 22 | D2h (8) | no (2 of 2e) | no |  | ≠ 0 |
| truncated tetrahedron | 3-fold (triangle centre / hexagon centre) | 4 triangles, 3 squares, 4 hexagons, 6 rhombi 35.26/144.74° | 21 | 36 | 17 | C3v (6) | yes | no |  | ≠ 0 |
| truncated tetrahedron | 2-fold (edge midpoint / edge midpoint) | 4 triangles, 4 squares, 4 hexagons, 4 rhombi 45.00/135.00° | 20 | 34 | 16 | D2d (8) | yes | no |  | ≠ 0 |
| cuboctahedron | 4-fold (square centre / square centre) | 8 triangles, 2 squares, 4 × 6-gon from a square | 16 | 28 | 14 | D4h (16) | yes | no |  | ≠ 0 |
| cuboctahedron | 3-fold (triangle centre / triangle centre) | 8 triangles, 12 squares | 18 | 36 | 20 | D3d (12) | yes | yes | J36 elongated triangular gyrobicupola | ≠ 0 |
| cuboctahedron | 2-fold (corner / corner) | 4 triangles, 4 squares, 2 × 4-gon from a square (2 sides 2e), 4 × 4-gon from a triangle (1 side 2e) | 14 | 26 | 14 | D2h (8) | no (4 of 2e) | no |  | ≠ 0 |
| truncated cube | 4-fold (octagon centre / octagon centre) | 8 triangles, 2 octagons, 4 × 8-gon from an octagon (2 sides 2e) | 24 | 36 | 14 | D4h (16) | no (4 of 2e) | no |  | ≠ 0 |
| truncated cube | 3-fold (triangle centre / triangle centre) | 8 triangles, 6 squares, 6 octagons, 6 rhombi 54.74/125.26° | 36 | 60 | 26 | D3d (12) | yes | no |  | ≠ 0 |
| truncated cube | 2-fold (edge midpoint / edge midpoint) | 4 triangles, 2 squares, 4 octagons, 4 × 4-gon from a triangle (1 side 2e), 2 × 8-gon from an octagon (2 sides 2e) | 28 | 42 | 16 | D2h (8) | no (4 of 2e) | no |  | ≠ 0 |
| truncated octahedron | 4-fold (square centre / square centre) | 6 squares, 8 hexagons, 4 × 6-gon from a square | 32 | 48 | 18 | D4h (16) | yes | no |  | 0 |
| truncated octahedron | 3-fold (hexagon centre / hexagon centre) | 12 squares, 8 hexagons, 6 rhombi 35.26/144.74° | 36 | 60 | 26 | D3d (12) | yes | no |  | 0 |
| truncated octahedron | 2-fold (edge midpoint / edge midpoint) | 4 squares, 4 hexagons, 2 × 4-gon from a square (2 sides 2e), 4 × 6-gon from a hexagon (2 sides 2e) | 24 | 36 | 14 | D2h (8) | no (6 of 2e) | no | truncated octahedron with one zone lengthened (parallelohedron) | 0 |
| rhombicuboctahedron | 4-fold (square centre / square centre) | 8 triangles, 10 squares, 8 × 4-gon from a square (2 sides 2e) | 24 | 48 | 26 | D4h (16) | no (8 of 2e) | no |  | ≠ 0 |
| rhombicuboctahedron | 3-fold (triangle centre / triangle centre) | 8 triangles, 12 squares, 6 × 6-gon from a square | 30 | 54 | 26 | D3d (12) | yes | no |  | ≠ 0 |
| rhombicuboctahedron | 2-fold (square centre / square centre) | 4 triangles, 14 squares, 2 × 4-gon from a square (2 sides 2e), 4 × 4-gon from a triangle (1 side 2e), 2 × 6-gon from a square | 28 | 52 | 26 | D2h (8) | no (4 of 2e) | no |  | ≠ 0 |
| truncated cuboctahedron | 4-fold (octagon centre / octagon centre) | 8 squares, 8 hexagons, 2 octagons, 4 × 4-gon from a square (2 sides 2e), 4 × 8-gon from an octagon (2 sides 2e) | 48 | 72 | 26 | D4h (16) | no (8 of 2e) | no |  | 0 |
| truncated cuboctahedron | 3-fold (hexagon centre / hexagon centre) | 12 squares, 8 hexagons, 6 octagons, 6 × 6-gon from a square | 60 | 90 | 32 | D3d (12) | yes | no |  | 0 |
| truncated cuboctahedron | 2-fold (square centre / square centre) | 10 squares, 4 hexagons, 4 octagons, 2 × 4-gon from a square (2 sides 2e), 4 × 6-gon from a hexagon (2 sides 2e), 2 × 8-gon from an octagon (2 sides 2e) | 48 | 72 | 26 | D2h (8) | no (8 of 2e) | no |  | 0 |
| snub cube | 4-fold (square centre / square centre) | 32 triangles, 2 squares, 4 rhombi 47.51/132.49°, 4 × 6-gon from a square | 32 | 72 | 42 | D4 (8) | yes | no |  | ≠ 0 |
| snub cube | 3-fold (triangle centre / triangle centre) | 32 triangles, 6 squares, 6 rhombi 52.98/127.02°, 3 rhombi 7.23/172.77°, 3 rhombi 77.76/102.24° | 36 | 84 | 50 | D3 (6) | yes | no |  | ≠ 0 |
| snub cube | 2-fold (edge midpoint / edge midpoint) | 28 triangles, 4 squares, 2 rhombi 42.49/137.51°, 4 × 5-gon from a triangle, 2 × 6-gon from a square | 32 | 70 | 40 | D2 (4) | yes | no |  | ≠ 0 |
| icosidodecahedron | 5-fold (pentagon centre / pentagon centre) | 20 triangles, 10 squares, 12 pentagons | 40 | 80 | 42 | D5d (20) | yes | yes | J43 elongated pentagonal gyrobirotunda | ≠ 0 |
| icosidodecahedron | 3-fold (triangle centre / triangle centre) | 20 triangles, 12 pentagons, 12 rhombi 54.74/125.26° | 42 | 84 | 44 | D3d (12) | yes | no |  | ≠ 0 |
| icosidodecahedron | 2-fold (corner / corner) | 16 triangles, 8 pentagons, 4 × 4-gon from a triangle (1 side 2e), 4 × 6-gon from a pentagon (1 side 2e) | 34 | 64 | 32 | D2h (8) | no (4 of 2e) | no |  | ≠ 0 |
| truncated dodecahedron | 5-fold (decagon centre / decagon centre) | 20 triangles, 10 squares, 12 decagons, 10 rhombi 58.28/121.72° | 80 | 130 | 52 | D5d (20) | yes | no |  | ≠ 0 |
| truncated dodecahedron | 3-fold (triangle centre / triangle centre) | 20 triangles, 6 squares, 12 decagons, 6 rhombi 20.91/159.09°, 12 rhombi 54.74/125.26° | 84 | 138 | 56 | D3d (12) | yes | no |  | ≠ 0 |
| truncated dodecahedron | 2-fold (edge midpoint / edge midpoint) | 16 triangles, 2 squares, 8 decagons, 4 × 10-gon from a decagon (2 sides 2e), 4 × 4-gon from a triangle (1 side 2e) | 64 | 96 | 34 | D2h (8) | no (6 of 2e) | no |  | ≠ 0 |
| truncated icosahedron | 5-fold (pentagon centre / pentagon centre) | 10 squares, 12 pentagons, 20 hexagons, 10 rhombi 31.72/148.28° | 80 | 130 | 52 | D5d (20) | yes | no |  | ≠ 0 |
| truncated icosahedron | 3-fold (hexagon centre / hexagon centre) | 12 pentagons, 20 hexagons, 12 rhombi 54.74/125.26°, 6 rhombi 69.09/110.91° | 78 | 126 | 50 | D3d (12) | yes | no |  | ≠ 0 |
| truncated icosahedron | 2-fold (edge midpoint / edge midpoint) | 2 squares, 8 pentagons, 16 hexagons, 4 × 6-gon from a hexagon (2 sides 2e), 4 × 6-gon from a pentagon (1 side 2e) | 64 | 96 | 34 | D2h (8) | no (6 of 2e) | no |  | ≠ 0 |
| rhombicosidodecahedron | 5-fold (pentagon centre / pentagon centre) | 20 triangles, 20 squares, 12 pentagons, 10 × 6-gon from a square | 70 | 130 | 62 | D5d (20) | yes | no |  | ≠ 0 |
| rhombicosidodecahedron | 3-fold (triangle centre / triangle centre) | 20 triangles, 30 squares, 12 pentagons, 6 × 6-gon from a square | 72 | 138 | 68 | D3d (12) | yes | no |  | ≠ 0 |
| rhombicosidodecahedron | 2-fold (square centre / square centre) | 16 triangles, 26 squares, 8 pentagons, 4 × 4-gon from a square (2 sides 2e), 4 × 4-gon from a triangle (1 side 2e), 4 × 6-gon from a pentagon (1 side 2e) | 64 | 124 | 62 | D2h (8) | no (8 of 2e) | no |  | ≠ 0 |
| truncated icosidodecahedron | 5-fold (decagon centre / decagon centre) | 30 squares, 20 hexagons, 12 decagons, 10 × 6-gon from a square | 140 | 210 | 72 | D5d (20) | yes | no |  | 0 |
| truncated icosidodecahedron | 3-fold (hexagon centre / hexagon centre) | 30 squares, 20 hexagons, 12 decagons, 12 rhombi 54.74/125.26°, 6 × 6-gon from a square | 144 | 222 | 80 | D3d (12) | yes | no |  | 0 |
| truncated icosidodecahedron | 2-fold (square centre / square centre) | 26 squares, 16 hexagons, 8 decagons, 4 × 10-gon from a decagon (2 sides 2e), 4 × 4-gon from a square (2 sides 2e), 4 × 6-gon from a hexagon (2 sides 2e) | 120 | 180 | 62 | D2h (8) | no (12 of 2e) | no |  | 0 |
| snub dodecahedron | 5-fold (pentagon centre / pentagon centre) | 80 triangles, 12 pentagons, 10 rhombi 50.38/129.62°, 5 rhombi 73.16/106.84°, 5 rhombi 9.72/170.28° | 80 | 190 | 112 | D5 (10) | yes | no |  | ≠ 0 |
| snub dodecahedron | 3-fold (triangle centre / triangle centre) | 80 triangles, 12 pentagons, 3 rhombi 27.65/152.35°, 6 rhombi 32.75/147.25°, 3 rhombi 69.46/110.54°, 6 rhombi 77.13/102.87° | 78 | 186 | 110 | D3 (6) | yes | no |  | ≠ 0 |
| snub dodecahedron | 2-fold (edge midpoint / edge midpoint) | 76 triangles, 8 pentagons, 2 rhombi 41.44/138.56°, 2 rhombi 48.56/131.44°, 4 × 5-gon from a triangle, 4 × 7-gon from a pentagon | 72 | 166 | 96 | D2 (4) | yes | no |  | ≠ 0 |

(Angles are decimals of exact values; the exact cos² of every rhombus angle is in `results/stretches.json`, field `rhombus_cos2`.)

**Summary.**
- 52 axis stretches; **35 equal-edged**. The other 17 run along an edge direction: the 2-fold axis of every non-snub octahedral solid except the cube (6), the 2-fold axis of every non-snub
  icosahedral solid (7), and the 4-fold axis of the cube, truncated cube, rhombicuboctahedron and truncated cuboctahedron (4). In the snubs no rotation axis is parallel to an edge, so all six snub stretches are equal-edged.
- **Regular-faced: exactly 4**, all Johnson solids, none uniform: tetrahedron 3-fold = J7, octahedron 4-fold = J15, cuboctahedron 3-fold = J36
  (gyro, not J35), icosidodecahedron 5-fold = J43 (gyro, not J42). No other axis stretch has regular faces. A stretch with regular faces, equal edges
  and a non-convex shape cannot occur: S is a convex hull.
- Symmetry kept = the stabiliser of the axis in Sym(P) (D_nd, D_nh, C_nv; D_n for the snubs), and no more (numerical count).
- The five-fold rows (DICTO's open question 2) are all equal-edged with symmetry D5d (D5 for the snub). Dodecahedron: 12 pentagons, 10 congruent rhombi
  58.28°. Icosahedron: 20 triangles, 10 rhombi 31.72°. Icosidodecahedron: J43. Truncated dodecahedron: 12 decagons, 20 triangles, 10 squares, 10 rhombi 58.28°.
  Truncated icosahedron: 12 pentagons, 20 hexagons, 10 squares, 10 rhombi 31.72°. Rhombicosidodecahedron and truncated icosidodecahedron: no rhombi; ten squares lie along
  the slide and become hexagons. Snub dodecahedron: 80 triangles, 12 pentagons, 20 rhombi of three shapes.
- Halves and relatives (classical, by Johnson's definitions; not recomputed): J43 = J21 elongated pentagonal rotunda + J6 pentagonal rotunda; J42 is the
  same stretch of the pentagonal orthobirotunda J34, which is not Archimedean, so J42 is not an Archimedean stretch. Every "elongated" Johnson solid is the stretch of its base solid along the axis at slide e
  (Johnson's elongation = inserting a prism = this stretch when the cut polygon is perpendicular to u).

## Dehn invariant (screen; leads only)
**Proposition 2.** For every convex P and every segment s, D(P + s) = D(P). *Proof.* An edge d of P on the outline seen along u appears in
S twice, at both ends of its belt parallelogram, with dihedral angles α + β = θ_d (the parallelogram's plane splits the old dihedral angle): d ⊗ α + d ⊗ β = d ⊗ θ_d. The other edges of P keep their angles.
The new edges are translates of s, one per outline vertex, all of length |s|. Their dihedral angles are the angles of the outline polygon,
which sum to (k − 2)π, so they contribute |s| ⊗ (k − 2)π = 0. Edges of P parallel to u are lengthened, but their dihedral angle is the angle of the outline polygon at that
vertex: same count. ∎ (Equivalently: S = (P + s) ∪ oblique prisms over the lower faces, and prisms have Dehn invariant 0; or Minkowski additivity of
degree-1 translation-invariant valuations, McMullen; the Dehn invariant is such a valuation. Not claimed as new.)
Exact control: `dehn_check.py`, 9 stretches (J7, J36, tetrahedron 2-fold and cube 3-fold equal-edged; octahedron 3-fold, truncated tetrahedron 3-fold, truncated octahedron 4-fold, icosahedron and
dodecahedron 5-fold telescoped): D(S) = D(P) exactly in all 9.

So a stretch has Dehn invariant zero exactly when its solid does. Among the 18, these are the cube, truncated octahedron, truncated cuboctahedron and truncated icosidodecahedron (exact,
studies/2026-12-09-dehn-zero-census). Exact nonzero: T, O, CO, TT, D, I, TI, TD, ID (studies/2026-12-22-dehn-table, Table A), and TC = 12 ⊗ T, RCO = −12 ⊗ T
(edge 1; from cos 2θ = −1/3 resp. 1/3). Nonzero only numerically: RID, SC, SD (census, PSLQ). Dehn zero is necessary for a tiling by copies; it is not sufficient.
- Known tilers: cube 4-fold (box), cube 2-fold (right hexagonal prism), cube 3-fold (4-zone zonohedron, rhombic-dodecahedron type), truncated octahedron 2-fold (one zone of the
  truncated octahedron lengthened: still a parallelohedron, Fedorov). All tile by translations (classical).
- **LEADS (unresolved):** truncated octahedron 3-fold and 4-fold (Dehn zero; 26 and 18 faces, more than the 14 a parallelohedron can have, so no
  tiling by translations alone; tilings with turned copies untested). Truncated cuboctahedron 3-fold/4-fold/2-fold and truncated icosidodecahedron 3-fold/5-fold/2-fold (Dehn zero;
  the solids themselves fail the local edge-angle test, so the stretches' new angles should be tested next).

## Prior art (sources checked, 28 Dec 2026)
- Reference library, seven meaning searches (`results/ask-library.txt`): elongated Johnson solids; Minkowski sum with a segment; zonish
  polyhedra; elongated icosidodecahedron; stretched Archimedean solid along an axis; equilateral polyhedra with rhombic and regular faces; Dehn
  invariant and Minkowski sums. Hits: Johnson 1966 (elongation), Minkowski 1897, Taylor 1992 (zonohedra), Fedorov 1885 ch. 13, Grünbaum 2010, Torquato–Jiao 2009,
  the Dehn invariant papers in the library. None describes a single-segment stretch of an Archimedean solid.
- Web (6 searches, 2 pages read): **G. W. Hart, "Zonish Polyhedra", Mathematics and Design '98, San Sebastián (1998), p. 653**
  (georgehart.com/zonish/zonish.html) and Hart's Virtual Polyhedra page "Zonish polyhedra". The construction is "the Minkowski sum of the seed and a set of line
  segments". The one single-zone example is the icosidodecahedron plus one zone along a five-fold axis, zone length = edge length, "a Johnson solid,
  known as elongated pentagonal gyrobirotunda". The other examples use several zones (ID + 2, 3, 6, 10; CO + 4 three-fold; O + 3 four-fold = rhombicuboctahedron; T + 4; I + 10; D + 6, D + 10;
  snub dodecahedron + 6; decagonal prism + 10). Wikipedia J43 (the alternative name "elongated icosidodecahedron"). Erdahl–Grishukhin (arXiv
  1501.01212, faces of P + segment, already cited in #49). Searches for "elongated truncated icosahedron", "elongated rhombicosidodecahedron", the single
  five-fold dodecahedron stretch, and the truncated icosahedron or rhombicosidodecahedron plus a segment found nothing.
- Earlier: #49 Appendix C (library, 22 Oct) and the 12 Nov permutohedron study's PRIOR-ART.md.
- **Consequence for #49:** Hart 1998 is not cited in #49. It should be credited at #49's next version for the construction on Platonic/Archimedean seeds and for the
  icosidodecahedron five-fold stretch = J43. Hart's figures do not include the single five-fold stretch of the dodecahedron (only D + 6 and D + 10 zones),
  so #49's open question 2 stays as #49 states it: not found in the sources checked.

## Not done in this step (named obstacles)
- Caps (three and four caps on Archimedean solids): not started. The first step was the stretches.
- Directions other than rotation axes (e.g. mirror-plane directions, face diagonals of the cube for the icosahedral solids as in #49): not listed. Here the axis classes are
  finite; general directions give a continuum. Next: the finitely many face-structure types of #49's direction sphere per solid.
- Exact coordinates of the equal-edged stretch itself (λ = e/|a|) are not stored in the field. They need √3 or √(φ + 2). Proposition 1 makes the face structure exact
  without them; only the drawings and the numeric cross-checks use λ.
- Tiling of the Dehn-zero leads: not tested.

## Files
`scripts/` (nf.py, geom.py, sd_find.py, stretch.py, dehn_check.py, render.py, tables.py, dehn_engine/), `results/` (stretches.json: all 52 with exact
axis vectors, face lists, corners of S_e; stretch.log; dehn_check.*; sd_point.json; table.md; ask-library.txt; app_solids.json = reference corners copied from
studies/2026-12-09-dehn-zero-census), `figures/` (sheet-platonic, sheet-octahedral, sheet-icosahedral, regular-faced, five-fold), `summary/` (PDF source).
Run: `cd scripts; python sd_find.py; python stretch.py ../results; python dehn_check.py ../results; python render.py ../results ../figures; python tables.py ../results`.
