# Archimedean stretches, first step: every Platonic and Archimedean solid stretched along every rotation axis (28 Dec 2026)

Concordance gap #49, "Archimedean stretches and caps; prior art for the five-fold stretch" (open). DICTO, 28 Dec 2026: "yes ... try the stretches".
With Claude (Anthropic). Status: stretches along symmetry axes done (28 Dec, exact); caps in symmetric positions done and the Dehn-zero stretches tested for space-filling (29 Dec, exact; two sections near the end). 29 Dec evening: general directions settled exactly by the angle bound (Lemma 3), one-parameter cap families (17 of 18 solids), tiling tests of the cap leads, snub caps' Dehn invariant proved nonzero, chamfered tetrahedron identity proved by corners, cap figures; draft UNFINISHED-archimedean-stretches-and-caps-3012-0934.pdf (two open items, section "Not done").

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
S twice, at both ends of its belt parallelogram, with dihedral angles α + β = π + θ_d (corrected 29 Dec evening; first written α + β = θ_d, see RECHECK-LEDGER): d ⊗ α + d ⊗ β = d ⊗ θ_d, because d ⊗ π = 0. The other edges of P keep their angles.
The new edges are translates of s, one per outline vertex, all of length |s|. Their dihedral angles are the angles of the outline polygon,
which sum to (k − 2)π, so they contribute |s| ⊗ (k − 2)π = 0. Edges of P parallel to u are lengthened, but their dihedral angle is the angle of the outline polygon at that
vertex: same count. ∎ (Equivalently: S = (P + s) ∪ oblique prisms over the lower faces, and prisms have Dehn invariant 0; or Minkowski additivity of
degree-1 translation-invariant valuations, McMullen; the Dehn invariant is such a valuation. Not claimed as new.)
Exact control: `dehn_check.py`, 9 stretches (J7, J36, tetrahedron 2-fold and cube 3-fold equal-edged; octahedron 3-fold, truncated tetrahedron 3-fold, truncated octahedron 4-fold, icosahedron and
dodecahedron 5-fold telescoped): D(S) = D(P) exactly in all 9.

So a stretch has Dehn invariant zero exactly when its solid does. Among the 18, these are the cube, truncated octahedron, truncated cuboctahedron and truncated icosidodecahedron (exact,
studies/2026-12-09-dehn-zero-census). Exact nonzero: T, O, CO, TT, D, I, TI, TD, ID (studies/2026-12-22-dehn-table, Table A), and TC = 12 ⊗ T, RCO = −12 ⊗ T
(edge 1; from cos 2θ = −1/3 resp. 1/3). Nonzero only numerically: SC, SD (census, PSLQ); RID is exact since 29 Dec (−60 ⊗ A − 60 ⊗ B, `caps_dehn.py`). Dehn zero is necessary for a tiling by copies; it is not sufficient.
- Known tilers: cube 4-fold (box), cube 2-fold (right hexagonal prism), cube 3-fold (4-zone zonohedron, rhombic-dodecahedron type), truncated octahedron 2-fold (one zone of the
  truncated octahedron lengthened: still a parallelohedron, Fedorov). All tile by translations (classical).
- **LEADS (settled 29 Dec, see "Tiling tests of the Dehn-zero stretches": none of the eight fills space in any arrangement):** truncated octahedron 3-fold and 4-fold (Dehn zero; 26 and 18 faces, more than the 14 a parallelohedron can have, so no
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

## Caps (29 Dec)

DICTO, 29 Dec 2026: caps unparked. #49's open question 1 asks which caps of the Archimedean solids are known and which are new.

**Known / new.** Known: the construction is the Minkowski sum P ⊕ K with K a regular triangle or tetrahedron (classical); #49 §5 gives the dodecahedron
(29 and 34 faces) and names the Platonic cases J3, cuboctahedron and truncated tetrahedron. "Tetrahedron + its reflected copy = cuboctahedron" is on MathWorld
(Cuboctahedron). The cube with four caps is the equilateral chamfered tetrahedron (MathWorld, Chamfered Tetrahedron: 4 triangles, 6 equilateral hexagons).
Sums of Wythoff solids of one reflection group are classical (weight polytopes: P(λ + μ) = P(λ) + P(μ)); the identity "truncated tetrahedron + reflected
tetrahedron = truncated octahedron" found below is a case of it, and was not found stated in the sources checked. New here: the exact table of all 114 cap
solids of the 13 Archimedean solids in symmetric positions (39 equal-edged, 1 regular-faced, 21 with Dehn invariant zero), with the 46 of the Platonic solids.
**113 of the 114 Archimedean rows were not found named or described in the sources checked** (the exception is the truncated octahedron).

**Definition used (#49 §5, quoted).** "Instead of sliding along a line, put a dodecahedron at each corner of a triangle or a tetrahedron and wrap them
together." Corollary: "Wrapping dodecahedra placed at the corners of an equilateral triangle or a regular tetrahedron of side 1, in the directions of
neighbouring cubes of Euclid's lattice, at distance 1, gives solids with every edge 1 ..." So: n caps on a solid P of edge e is
S = hull(P + k₁, …, P + kₙ) = P ⊕ K, K the equilateral triangle (three caps) or regular tetrahedron (four caps) of side e with corners kᵢ. #49 leaves the
position of K free (cube directions for the dodecahedron; "turned the other way", "turned against its base" for the tetrahedron).

**Which positions (classes by symmetry).** A position of K is listed when the symmetries of P that keep K (up to a shift) leave only finitely many
positions with that symmetry: the kept group has two elements with different axes (rotation axis or mirror normal). For the triangle (symmetry D3h) such a
group contains D3, C3v or C2v; for the tetrahedron (Td) it contains D2, C3v or C2v. So every such position is one of:
- triangle ⊥ a 3-fold axis of P with its corners on 2-fold axes (D3) or in mirror planes (C3v); triangle in a mirror plane of P with one corner on a 2-fold
  axis of that plane (C2v);
- tetrahedron with its three 2-fold axes on three perpendicular 2-fold axes of P (D2 or more: the inscribed position, and that position turned 45° about a
  4-fold axis); with one 3-fold axis on a 3-fold axis of P and mirror planes shared (C3v); with one 2-fold axis on a 2-fold axis of P and both mirror planes
  through it shared (C2v).

`caps.py` builds all of these over every axis and mirror of P, and takes classes under the full symmetry group of P. Counts (also derived by hand from the
subgroups, and checked): tetrahedral solids 4 + 4 (triangle + tetrahedron), octahedral 6 + 4, icosahedral 4 + 4, snub cube 2 + 2, snub dodecahedron 2 + 2.
#49's own position (K inscribed in the cube of the three perpendicular 2-fold axes, or one face of that tetrahedron) is added for every solid. For the
tetrahedral and octahedral solids it is one of the symmetric positions. For the icosahedral solids and the snubs its triangle keeps only C3 and is **not**
fixed by symmetry; these 10 rows (8 Archimedean) are marked. Positions with less symmetry form continuous families and are not listed (see "Not done").

**Method (exact; scripts `nfext.py`, `caps.py`, `caps_merge.py`, `caps_dehn.py`).**
- K has exact corners in the field of P or a quadratic extension by √2, √3 or √6 (`nfext.py`: the extension as a simple field with its minimal
  polynomial from exact linear algebra, irreducibility checked; fields up to degree 6). Each K is checked exactly to be regular.
- **Proposition 1′.** The face structure of P ⊕ λK is the same for every λ > 0 (normal fan = common refinement of the fans of P and K). So the exact hull
  for a rational λ near e/side(K) gives the face structure of the true caps; a float hull at the true size is a cross-check (160/160 agree).
- Every face is read exactly as F_P(n) + F_K(n): a face of P, a cap triangle, a parallelogram edge + edge (a rhombus at the true size, cos² exact; a
  square iff perpendicular), or a face of one widened by an edge or a face of the other. Every edge is an edge of P (e), an edge of K (e) or both merged
  (2e). S is equal-edged iff it has no merged edge.
- Regular faces are decided exactly at the true size without leaving the field: a face is regular iff no side is merged and all turning cosines agree;
  a cosine between an edge of P and an edge of K is compared by its exact square (d·k)²/(e²s²) and sign.
- Symmetry kept: the elements of Sym(P) that keep K, exact. The full symmetry of the true solid is counted numerically.
- Identity: regular-faced results against the app's 124 reference solids (92 Johnson, Platonic, Archimedean, prisms, antiprisms), as for the stretches.
- Runs on the compute host, short runs: `caps.py` about 3 min in all (two runs), `caps_merge.py` seconds, `caps_dehn.py` 52 s.
  Logs: `results/caps.log` (17/17, FINAL ok), `results/caps/*.log` (one per solid, FINAL ok), `results/caps_dehn.log` (16/16, FINAL ok).

**Controls (all behave as they must).**
- #49 reproduced: tetrahedron with three caps on a triangle turned against its base = J3; with four caps on the tetrahedron turned the other way =
  cuboctahedron; octahedron with four caps = truncated tetrahedron; dodecahedron in the cube position: 12 pentagons, 15 rhombi, 2 triangles (29 faces) and
  12 pentagons, 18 rhombi, 4 triangles (34 faces), every edge e; icosahedron with three and four caps in the cube position: every edge e (Figure 6).
- Must fail, and do: the tetrahedron with the triangle turned the same way as its base is rejected as J3 (one face of side 2e); a cap triangle of side
  3e/2 is rejected (edge lengths e and 1.5e); the J3 triangle turned by a rational (3, 4, 5) rotation is rejected as a symmetric position (kept group C1); a
  triangle that is not equilateral is refused; the cuboctahedron has the face counts of J27 but is not congruent to it.

**Results.** Full table: `results/caps-table.md` (114 Archimedean and 46 Platonic rows: position, kept symmetry, faces, V, E, F, edges, regular faces,
identity, Dehn); all data with corners and faces: `results/caps.json`. Per solid:

| solid | three caps: classes | equal-edged | four caps: classes | equal-edged | regular-faced | Dehn zero | faces (min–max) |
|---|---|---|---|---|---|---|---|
| truncated tetrahedron | 4 | 0 | 4 | 1 | 1 (truncated octahedron) | 4 (all four caps) | 8–20 |
| cuboctahedron | 6 | 3 | 4 | 1 | 0 | 0 | 14–26 |
| truncated cube | 6 | 1 | 4 | 0 | 0 | 0 | 14–32 |
| truncated octahedron | 6 | 3 | 4 | 1 | 0 | 6 (all three caps) | 14–34 |
| rhombicuboctahedron | 6 | 1 | 4 | 1 | 0 | 0 | 26–38 |
| truncated cuboctahedron | 6 | 1 | 4 | 0 | 0 | 6 (all three caps) | 26–46 |
| snub cube | 3 | 3 | 2 | 2 | 0 | 0 (numerical only) | 38–58 |
| icosidodecahedron | 5 | 2 | 4 | 1 | 0 | 0 | 32–48 |
| truncated dodecahedron | 5 | 2 | 4 | 1 | 0 | 0 | 35–65 |
| truncated icosahedron | 5 | 2 | 4 | 1 | 0 | 0 | 35–57 |
| rhombicosidodecahedron | 5 | 2 | 4 | 1 | 0 | 0 | 62–90 |
| truncated icosidodecahedron | 5 | 2 | 4 | 1 | 0 | 5 (all three caps) | 62–102 |
| snub dodecahedron | 4 | 4 | 2 | 2 | 0 | 0 (numerical only) | 107–122 |
| **13 Archimedean solids** | **66** | **26** | **48** | **13** | **1** | **21** | |
| tetrahedron | 4 | 2 | 4 | 2 | 2 (J3, cuboctahedron) | 0 | 4–14 |
| cube | 6 | 4 | 4 | 2 | 0 | 6 (all three caps) | 8–19 |
| octahedron | 6 | 3 | 4 | 2 | 1 (truncated tetrahedron) | 0 | 8–20 |
| dodecahedron | 5 | 2 | 4 | 1 | 0 | 0 | 17–34 |
| icosahedron | 5 | 2 | 4 | 2 | 0 | 0 | 23–35 |
| **5 Platonic solids** | **26** | **13** | **20** | **9** | **3** | **6** | |

**Summary.**
- 114 cap solids on the Archimedean solids (66 with three caps, 48 with four), 106 in positions fixed by symmetry and 8 in #49's cube position;
  **39 equal-edged** (26 + 13). The other 75 have an edge of K along an edge of P.
- **Regular-faced: exactly 1 of 114.** The truncated tetrahedron with four caps at the corners of a tetrahedron turned the other way (the caps point at the
  hexagon faces) is the **truncated octahedron**: 6 squares, 8 hexagons, every edge e; its full symmetry (order 48) is larger than the kept group Td (24),
  the only such row. No cap solid of an Archimedean solid is a Johnson solid. Among the Platonic rows the regular-faced ones are the three #49 already
  names (J3, cuboctahedron, truncated tetrahedron).
- Kept symmetry of the 114: C2v 42, C3v 29, D3 14, Td 7, T 8, D2d 5, D2 1, C3 8 (the rows not fixed by symmetry).
- Other identities (not regular-faced): the cube with four caps in the inscribed position is the equilateral chamfered tetrahedron (4 triangles, 6
  equilateral hexagons; matched by face counts, Td and equal edges; corners compared exactly 29 Dec evening, section "Chamfered tetrahedron"). The tetrahedron with four caps turned the same way is
  the tetrahedron of edge 2e. The truncated tetrahedron with four caps turned the same way as the tetrahedron it was cut from (corners towards the triangles) is the
  tetrahedron of edge 4e with its four corners of edge e cut off (4 triangles, 4 hexagons with sides 2e, e, 2e, e, 2e, e). The cube with three caps in a mirror plane ⊥ a 4-fold axis is a right prism of
  height e over a hexagon (corner on a 4-fold axis) or a heptagon (corner on a 2-fold axis).

**Dehn invariant.** **Proposition 3.** For convex P and K (K may be flat), D(P ⊕ K) = D(P) + D(K). *Proof.* The normal arc of an edge d of P (the great-circle
arc of outward normals, of length π − θ_d) is cut by the normal fan of K into m pieces. Each piece is the normal arc of one edge of P ⊕ K parallel to d, of
length |d|, or |d| + |k| where the piece is shared with the normal arc of a parallel edge k of K. The pieces have exterior angles summing to π − θ_d, so their
dihedral angles sum to mπ − (π − θ_d) ≡ θ_d modulo π. The same holds for the edges of K, and a shared piece splits linearly:
(|d| + |k|) ⊗ α = |d| ⊗ α + |k| ⊗ α. Every edge of P ⊕ K arises this way. For a flat triangle each edge has a half-circle of normals, dihedral angle 0, so D(K) = 0. ∎
(Again Minkowski additivity of a degree-1 valuation, McMullen; not claimed as new. Proposition 2 is the case K = a segment.)
- **Three caps:** D = D(P). Zero exactly for the cube, truncated octahedron, truncated cuboctahedron and truncated icosidodecahedron in every position
  (6 + 6 + 6 + 5 rows), nonzero for the others.
- **Four caps:** D = D(P) + 6e ⊗ T, T = arccos(1/3). With the Dehn table (edge 1: tetrahedron 6, octahedron −12, cuboctahedron 12, truncated tetrahedron −6,
  truncated cube 12, rhombicuboctahedron −12 on T; the icosahedral solids on A and B) this is zero iff D(P) = −6e ⊗ T: **the truncated tetrahedron alone,
  in all four positions.** One of them is the truncated octahedron; the other three are new Dehn-zero solids.
- Exact for every row except the two snubs. The rhombicosidodecahedron, numerical only in the stretch step, is now exact: D = −60 ⊗ A − 60 ⊗ B at edge 1
  (`caps_dehn.py`, all angle relations certified), so nonzero. Snub cube and snub dodecahedron: no rational relation between π and the sum of the dihedral
  angles, or that sum plus 6T, with coefficients up to 10⁶ at 80 digits: nonzero numerically only (exact proof since 29 Dec evening: section "Snub caps: Dehn invariant nonzero").
- Exact engine controls (`caps_dehn.py`, corners of S only, true size): D(S) = D(P) + D(K) in 13 of 13 cases: cuboctahedron, truncated tetrahedron, all four
  truncated-tetrahedron four-caps (each exactly 0), cube and truncated octahedron with three caps (0) and four caps (12 and 6√2 on T), dodecahedron with
  three caps in #49's position (= D(dodecahedron)), icosahedron with four caps. Must be nonzero, and is: the truncated tetrahedron plus a tetrahedron of
  side 3e/2 (6√2 ⊗ T at edge 2√2).
- **Screen of the 27 Dehn-zero cap solids** (edge-angle test of the next section; necessary for any tiling by congruent copies): 17 fail, so they fill
  space in no arrangement: all 6 three-caps of the truncated cuboctahedron, all 5 of the truncated icosidodecahedron, 5 of the 6 of the truncated octahedron,
  and the truncated tetrahedron with four caps in the C3v position with the corner towards a triangle. **10 pass:** the truncated octahedron (known space-filler: must
  pass, does), and 9 leads: the six three-caps of the cube, the truncated octahedron with three caps ⊥ a 3-fold axis with corners in mirror planes (14
  faces), and the truncated tetrahedron with four caps turned the same way (the cut tetrahedron above) and in the C3v position with the corner towards a hexagon (14 faces).
  None of the 9 is centrally symmetric, so none tiles by translations alone (Venkov–McMullen); with turned copies: tested 29 Dec evening (section "Tiling tests of the cap leads"): row 8 excluded, eight open.

**Prior art (sources checked, 29 Dec 2026).** Reference library, four meaning searches (`results/ask-library-caps.txt`: Minkowski sum of a polyhedron and a
regular tetrahedron; and an equilateral triangle; truncated octahedron as a sum of truncated tetrahedron and tetrahedron; equilateral chamfered
tetrahedron): no hit describes a cap solid. The 28 Dec searches and #49's Appendix C stand. Web, five searches: MathWorld "Cuboctahedron" (the Minkowski sum
of a regular tetrahedron and its reflection is a cuboctahedron); MathWorld "Chamfered Tetrahedron" (equilateral form); Wikipedia (cube + truncated
octahedron = truncated cuboctahedron); Backman–Castillo, arXiv 2608.22541 (polytopal bases; abstract read, no cap identity). These are read from the search
results except the arXiv abstract; Hart–Picciotto's sums of tetrahedra (#49 [6]) did not come up. No source found describes the sum of an Archimedean solid with a triangle or a tetrahedron as a family, or the truncated
octahedron as truncated tetrahedron + tetrahedron. Since the constructions are simple they may exist unnamed; the 113 rows are presented on that understanding.
**Consequence for #49:** at its next version, credit MathWorld for tetrahedron + reflected tetrahedron = cuboctahedron, and answer open question 1 with this table.

## Tiling tests of the Dehn-zero stretches (29 Dec)

DICTO, 29 Dec 2026: tiling tests unparked. The 12 stretches with Dehn invariant zero (cube, truncated octahedron, truncated cuboctahedron, truncated
icosidodecahedron; 3 axes each). **All 12 are settled: 4 fill space by translations (lattice given), 8 fill space in no arrangement at all.**

**Known / new.** Known: the three theorems used (below); the four tilers (box, hexagonal prism, the rhombic-dodecahedron-type zonohedron, the truncated
octahedron with a lengthened zone: Fedorov's parallelohedra with unequal zones). New here: the eight negative verdicts, each a two-line exact check; they are
elementary consequences of the edge-angle condition and are not claimed beyond that.

**Method (`tiling.py`, exact).**
1. **Translations.** Venkov 1954 and McMullen 1980 (Convex bodies which tile space by translation, Mathematika 27; in the reference library): a convex
   polytope tiles space by translations iff it is centrally symmetric, its faces are centrally symmetric, and every belt (the faces with an edge parallel
   to a given edge) has 4 or 6 faces; it then tiles by a lattice, face to face. (For lattice tilings of 3-space the conditions go back to Minkowski 1897;
   the five types are Fedorov's.) All three conditions are checked exactly. They depend only on the face structure, so they hold or fail for every slide
   length (Proposition 1). This settles translations completely: where a belt has 8 or more faces there is no tiling by translations, lattice or not.
2. **The lattice, where the answer is yes**, at the true slide e (field extended by √2 or √3). The lattice is generated by the face vectors
   t_f = 2 (centre of face f − centre of S). Exact checks: a basis of three face vectors with |det| = volume of S; every face vector an integer combination;
   every face is the opposite face moved by t_f; a face plane of S separates S from S + t for all 728 lattice vectors t ≠ 0 with coefficients up to 4 (longer
   ones cannot reach S: norm bound); 1331 rational points of a box are each inside a translate (exact point tests). No overlap for every lattice vector
   together with volume = det proves the tiling; the point tests are a second check.
3. **Any arrangement of congruent copies** (turned, mirrored, not face to face): the **edge-angle test.** Take a point x on an edge of one tile, not a corner
   of any tile and not on an edge of another tile in a different direction (all but finitely many points of the edge). The tiles meeting x are wedges along
   that edge, or one half-space (x inside a face). So the dihedral angle θ of every edge must satisfy θ + (a sum of dihedral angles of the solid, repeats
   allowed) = 2π, or = π. If one dihedral angle has no such completion, no tiling by congruent copies exists. Dihedral angles do not depend on the slide
   length (the face normals do not), so they are exact in the field of P (cos² exact; evaluated at 60 digits). All multisets are searched; a miss by more than
   10⁻⁹ in floats is a proof that the sum is not 2π or π. The test is necessary only: passing proves nothing.

**Results** (`results/tiling.json`, `results/tiling.log`: 20/20, FINAL ok, 11 s).

| stretch | faces | belts | parallelohedron | dihedral angles (°) | angles with no completion | verdict |
|---|---|---|---|---|---|---|
| cube 4-fold (box) | 6 | 4, 4, 4 | yes | 90 | none | **tiles by translations** |
| cube 3-fold | 12 | 6, 6, 6, 6 | yes | 90, 120, 135 | none | **tiles by translations** |
| cube 2-fold (hexagonal prism) | 8 | 4, 4, 4, 6 | yes | 90, 135 | none | **tiles by translations** |
| truncated octahedron 4-fold | 18 | 6, 6, 6, 6, 8, 8, 8 | no | 109.47, 125.26, 135, 144.74 | 135, 144.74 | **no tiling in any arrangement** |
| truncated octahedron 3-fold | 26 | 8 × 6, 12 | no | 109.47, 125.26, 144.74, 150, 160.53 | 144.74, 150, 160.53 | **no tiling in any arrangement** |
| truncated octahedron 2-fold | 14 | 6 × 6 | yes | 109.47, 125.26 | none | **tiles by translations** |
| truncated cuboctahedron 4-fold | 26 | 8 × 9 | no | 125.26, 135, 144.74 | all | **no tiling in any arrangement** |
| truncated cuboctahedron 3-fold | 32 | 8 × 6, 10 × 3, 12 | no | 125.26, 135, 144.74, 150, 160.53 | all | **no tiling in any arrangement** |
| truncated cuboctahedron 2-fold | 26 | 8 × 9 | no | 125.26, 135, 144.74 | all | **no tiling in any arrangement** |
| truncated icosidodecahedron 5-fold | 72 | 12 × 10, 14 × 5, 20 | no | 142.62, 148.28, 153.43, 159.09, 162, 169.19 | all | **no tiling in any arrangement** |
| truncated icosidodecahedron 3-fold | 80 | 12 × 6, 14 × 9, 24 | no | 142.62, 148.28, 155.91, 157.76, 159.09, 166.72, 169.19, 172.24 | all | **no tiling in any arrangement** |
| truncated icosidodecahedron 2-fold | 62 | 12 × 15 | no | 142.62, 148.28, 159.09 | all | **no tiling in any arrangement** |

("8 × 6" = six belts of 8 faces. All 12 are centrally symmetric with centrally symmetric faces; only the belts decide.)

Why the eight fail, by hand: every dihedral angle of these solids is above 109°, so an edge can only be shared by three wedges (θ + θ′ + θ″ = 360°; two
wedges give at most 345°, four at least 437°, and beside a face θ + θ′ = 180° would need θ′ < 71°). For the truncated octahedron stretches the new belt edges have 135° or 144.74° (4-fold),
144.74°, 150° or 160.53° (3-fold), and no two of the available angles add to 225°, 215.26°, 210° or 199.47°. So the two leads of the stretch step (truncated
octahedron 3-fold and 4-fold) are closed: they do not fill space, with or without turned copies.

**The four lattices** (exact; coordinates of `geom.py`, cube corners (±1, ±1, ±1) with e = 2, truncated octahedron corners the permutations of (0, ±1, ±2) with e = √2):

| stretch | slide vector | lattice basis | volume = det |
|---|---|---|---|
| cube 4-fold | (2, 0, 0) | (4, 0, 0), (0, 2, 0), (0, 0, 2) | 16 |
| cube 3-fold | (2/√3)(1, 1, 1) | (2/√3, 2/√3, 2 + 2/√3), (−2, 0, 2), (0, −2, 2) | 8 + 8√3 |
| cube 2-fold | (0, √2, √2) | (2, 0, 0), (0, 2 + √2, √2), (0, √2, 2 + √2) | 8 + 8√2 |
| truncated octahedron 2-fold | (0, 1, 1) | (−2, 2, −2), (0, 5, 1), (−4, 0, 0) | 48 |

(Signs of basis vectors as in `tiling.json`, up to ±. Each basis vector is a face vector; the tiling is face to face.)

**Controls.** Must pass, and do: the cube and the truncated octahedron themselves are parallelohedra and pass the edge-angle test; every stretch that is a
parallelohedron passes the edge-angle test; the four classical tilers get an exact lattice. Must fail, and do: the truncated cuboctahedron and truncated
icosidodecahedron themselves (belts of 8; of 12; every dihedral angle without completion), which do not fill space alone.

## Not done (named obstacles; updated 30 Dec)
- **Caps in three-parameter positions** (K turned freely). Obstacle: the walls in the rotation space of K are quadric surfaces; listing face
  structures needs an exact cell decomposition of an arrangement of real quadrics in projective 3-space (cylindrical algebraic decomposition or a
  sweep), not written. Done instead: the one-parameter families (K turned about one axis, section "Caps turned about an axis"), and space filling
  for the truncated octahedron, truncated cuboctahedron and truncated icosidodecahedron in EVERY position (section "Angle bound"). Open: tiling of
  the cube's three caps and the truncated tetrahedron's four caps off the symmetric positions (Dehn-zero in every position).
- **Seven Dehn-zero cap leads undecided** (caps.json rows 9, 10, 11, 12, 13, 53, 75; row 8 is excluded, row 50 fills space since 30 Dec). Obstacle: no
  general method decides whether one polyhedron tiles space; edge configurations, length balance, prism sections and Lemma 3 do not decide them.
  > Superseded for rows 13 and 53 (30 Dec, later): both DO NOT FILL SPACE, see "ROWS 13, 53 (AND 10, 11) BY FORCED PATCHES (30 Dec)" below. Rows 10, 11 stay OPEN.
  > Superseded for rows 10, 11 (30 Dec, later): row 11 DOES NOT FILL SPACE; row 10 stays OPEN, narrowed; see "ROWS 10, 11: THE PRISM CAPS (30 Dec)" below.
- Exact coordinates of the equal-edged stretch itself (λ = e/|a|) are not stored for all 52 rows. Proposition 1 makes the face structure exact without
  them; `tiling.py` builds them exactly (field extended by √2 or √3) for the four tilers.
- Closed 29 Dec evening: general directions (no exceptional set left), snub caps' Dehn invariant (exact proof), chamfered tetrahedron (exact corners),
  cap figures.
- Closed 30 Dec: hull cross-checks of every arc class of all 18 solids, 1003/1003 (`results/families/SUMMARY.log`). Snub dodecahedron 313/313:
  families 2, 3, 10 (84 checks) in counts mode (exact hull; V, E, F and 2e edges compared; face description skipped), the other 229 in full mode,
  like the other 17 solids. The exact_hull step was corrected on the way (a near-flat pair of faces had been merged by a float step, then refused
  by the exact test; RECHECK-LEDGER 30 Dec); the earlier results reproduce with the corrected step.

## General directions (sphere cells, 29 Dec)

DICTO, 29 Dec 2026: the parked item "Archimedean stretches in general directions" unparked. Purpose: list, for each of the 18 solids, every face
structure a stretch S = hull(P ∪ (P + e·u)) can have, for u anywhere on the sphere of directions, and say which stretches of the four Dehn-zero solids
can fill space.

**Known / new.** Known: the normal fan of a Minkowski sum is the common refinement of the fans of the summands (classical; Ziegler, Lectures on
Polytopes, Prop. 7.12); so the face structure of P + [0, e·u] changes only when u becomes parallel to a face plane of P. Parallelohedra: Venkov 1954,
McMullen 1980; the five types: Fedorov. The stretches of the cube are the classical cuboid, hexagonal prism and rhombic dodecahedron type. New here:
the exact list of cells for all 18 solids (417 classes), the face structure of each, the proof that no regular-faced stretch exists outside the axes,
and the space-filling verdicts for the truncated octahedron, truncated cuboctahedron and truncated icosidodecahedron in general directions. The lists
were not found in the sources checked (reference library query in results; MathWorld and Wikipedia pages of the solids as on 28 Dec).

**The routine (scripts/sphere_cells.py; the same file serves the Goldberg division atlas).** Input: great circles n·x = 0 with exact normals. Output:
every cell of the arrangement (open cells, arcs, vertices) with its sign vector and one exact sample point, and the classes of the cells under a group
permuting the circles. Controls built in: all sign vectors different, Euler V − E + F = 2. Signs are exact in the number field of the solid
(a float value decides only when it is far from zero by a proved margin; otherwise the field decides).

**Sign rule (proved, and checked against the exact hull in every class).** Let s_f = sign(n_f · u) for each face f of P. Then S keeps every face of P;
a face in whose plane u lies is widened from an n-gon to an
(n + 2 − z)-gon, z = number of its edges parallel to u; every edge whose two faces have opposite signs gives a belt parallelogram; an edge whose two
faces both have sign 0 (u parallel to the edge) becomes an edge of length 2e; corners: each corner of P counts once if all its faces have signs of
one kind (≥ 0 or ≤ 0) and twice otherwise. Proof: Proposition 1 applied to the refinement of the normal fan by the great circle u⊥. So the face
structure is constant on each cell of the arrangement of the face-plane circles {u : n_f · u = 0}, and u and −u give the same solid.

**Counts (scripts/stretch_cells.py; results/stretch-cells-table.md, stretch_cells.json, stretch_cells.log).** Classes are taken under the symmetry
group of the solid together with u → −u (the two snubs: rotations only).

| solid | circles | cells: vertices, arcs, open | classes: vertices, arcs, open | face-count types |
|---|---|---|---|---|
| tetrahedron | 4 | 12, 24, 14 | 1, 1, 2 | 4 |
| cube | 3 | 6, 12, 8 | 1, 1, 1 | 3 |
| octahedron | 4 | 12, 24, 14 | 1, 1, 2 | 4 |
| dodecahedron | 6 | 30, 60, 32 | 1, 1, 2 | 4 |
| icosahedron | 10 | 90, 180, 92 | 2, 2, 3 | 7 |
| truncated tetrahedron | 4 | 12, 24, 14 | 1, 1, 2 | 4 |
| cuboctahedron | 7 | 18, 48, 32 | 2, 2, 2 | 6 |
| truncated cube | 7 | 18, 48, 32 | 2, 2, 2 | 6 |
| truncated octahedron | 7 | 18, 48, 32 | 2, 2, 2 | 5 |
| rhombicuboctahedron | 13 | 50, 144, 96 | 4, 5, 2 | 9 |
| truncated cuboctahedron | 13 | 50, 144, 96 | 4, 5, 2 | 8 |
| snub cube | 31 | 762, 1608, 848 | 22, 36, 22 | 22 |
| icosidodecahedron | 16 | 90, 240, 152 | 2, 3, 4 | 8 |
| truncated dodecahedron | 16 | 90, 240, 152 | 2, 3, 4 | 8 |
| truncated icosahedron | 16 | 90, 240, 152 | 2, 3, 4 | 6 |
| rhombicosidodecahedron | 31 | 242, 720, 480 | 6, 9, 4 | 15 |
| truncated icosidodecahedron | 31 | 242, 720, 480 | 6, 9, 4 | 10 |
| snub dodecahedron | 76 | 5550, 11160, 5612 | 55, 94, 57 | 38 |

Total: **417 classes of cells (116 vertices, 180 arcs, 121 open)**. "Face-count types" counts different lists (kept, widened, belt, long edges, V, E,
F) within a solid; it is not a count up to combinatorial isomorphism (two classes with equal lists may still differ; not tested).

**Where the 52 axis stretches sit.** Of the 52 axes, 28 are vertices of the arrangement, 1 lies on an arc (the 2-fold axis of the cube) and 23 lie
inside open cells. So an axis stretch is often only
the most symmetric member of an open cell, with the same face structure as its neighbours; and 88 vertex classes are not axes.

**Equal edges and regular faces.** Every stretch by e of a solid of edge e has all edges e, except in the 25 classes where u is parallel to an edge
(those edges become 2e). A stretch is regular-faced only if every belt parallelogram is a square and every widened face regular: u perpendicular to
every edge of the outline. The script solves this exactly in each class. Result: **the only regular-faced stretches are the four on axes already
listed (tetrahedron 3-fold = J7, octahedron 4-fold = J15, cuboctahedron 3-fold = J36, icosidodecahedron 5-fold = J43); none in a general direction.**

**Dehn invariant and space filling.** By Proposition 2 the Dehn invariant does not change, so only the cube, truncated octahedron, truncated
cuboctahedron and truncated icosidodecahedron can give space-fillers. Translations: Venkov's conditions (central symmetry of solid and faces, belts
of 4 or 6), exact, at the sample of each class; every class that fails has a belt of 8 or more faces, which is read from the face structure alone, so it
fails on the whole cell. Any arrangement:
the edge-angle test of the tiling section (every edge must be surrounded by dihedral angles of the solid summing to 2π, or π at a face).
- **Cube: every stretch in every direction is a parallelohedron** (3 classes: cuboid at the 4-fold axes; hexagonal prism for u in a face plane;
  the rhombic dodecahedron type, 12 faces, for all other u).
- **Truncated octahedron:** u parallel to an edge (the 2-fold axis, 12 directions): the elongated truncated octahedron, a parallelohedron, as
  found on 28 Dec. Every other direction (4-fold axis, both arc classes, both open classes): not a parallelohedron (a belt of 8 or more) and no
  tiling in any arrangement, exactly, by Lemma 3 (b) (section "Angle bound", below).
- **Truncated cuboctahedron:** no class is a parallelohedron; every direction excluded exactly (Lemma 3 (a); the 4 vertex classes also by the
  edge-angle test).
- **Truncated icosidodecahedron:** no class is a parallelohedron; every direction excluded exactly (Lemma 3 (a); the 6 vertex classes also by the
  edge-angle test).

Superseded 29 Dec evening (RECHECK-LEDGER): the sphere-cell script first gave the arc and open classes as excluded "for almost every direction"
(angle relations tested at three exact points of each cell, exceptional set of measure zero left open). Lemma 3 removes the exceptional set: the
verdicts above hold on whole cells. The script's own per-sample verdicts remain in stretch_cells.log as a numerical cross-check.

**Controls.** Pass: the exact hull (corners in the number field, face planes, counts) agrees with the sign rule in 417 of 417 classes; the 52 rows
of stretches.json are recovered at the cells that hold the axes (52 of 52); cube = three classical solids. Must fail, and does: comparing each
axis with the next row of stretches.json gives no match (except the rows whose counts are truly equal, counted and expected by the script).
The parallelohedron test passes the elongated truncated octahedron and rejects its neighbours.

**Caps in general positions: how the routine extends (not done).** For a cap solid P ⊕ R·K (K triangle or tetrahedron, R a rotation) the face
structure changes when an edge of R·K becomes parallel to a face plane of P or an edge of P to a face plane of R·K: n_f · R k = 0 or
(R m) · a = 0. With R written by a unit quaternion these are quadratic forms in four variables: the walls are quadric surfaces in the
3-dimensional rotation space, not great circles. The sphere routine splits convex cells by linear forms and does not apply. What is needed:
(1) a cell decomposition of an arrangement of real quadrics in projective 3-space (cylindrical algebraic decomposition, or a sweep), exact;
(2) one sample per cell and the same sign rule, which carries over (signs of n_f · R k and (R m) · a decide the faces). One-parameter families
(K turned about one fixed axis): done 29 Dec evening, section "Caps turned about an axis" below; the walls are roots of quadratics in tan(θ/2).
Not straightforward in three parameters, so not done; the row stays parked with this as its unpark step.

**Run** (compute host, from scripts/; each call under 3 minutes): `python stretch_cells.py ../results T C O D I TT CO TC TO RCO TCO SC ID TD TI RID
TID` (2 min); `python stretch_cells.py ../results SD:0/6` ... `SD:5/6`, then `SD:merge/6` (the snub dodecahedron in six parts);
`python stretch_cells_table.py ../results`.

**Credits.** Stretch: #49. Fan of a Minkowski sum: classical (Ziegler). Parallelohedra: Fedorov, Venkov, McMullen. Dehn invariant under stretching:
Proposition 2 (Sydler, Jessen for the converse). With Claude (Anthropic).

## Angle bound (Lemma 3, 29 Dec evening)

**Lemma 3.** If at every corner of P the face normals have pairwise non-negative dot products, put θ*(P) = π − (largest angle between two face
normals at one corner). Then every dihedral angle of P + K, for EVERY convex K (segment, triangle, tetrahedron, any position and size), is ≥ θ*(P);
and if the normal arc of an edge d of P is cut by the fan of K, P + K has an edge parallel to d with angle ≥ (π + θ_d)/2. Proof in
`scripts/angle_lemma.py` (docstring) and the paper. **Corollary:** if θ* > π/2 exactly three wedges meet at every edge of a tiling; (a) θ* > 2π/3:
no tiling for any K; (b) θ* > 3π/5 and an arc cut: no tiling. Values (exact): truncated cuboctahedron 125.26°, truncated icosidodecahedron 142.62°
(case a), truncated octahedron 109.47° (case b); cube 90°, truncated tetrahedron (hypothesis fails): not applicable.
Results (`results/angle_lemma.log/.json`, 6/6, FINAL ok): no stretch and no cap solid of TCO or TID fills space, in any direction or position; TO
stretches: the uncut directions are exactly the 6 edge directions (elongated TO, parallelohedron), all other directions excluded; TO three caps in
every position: 24 triangles with all edge directions on the 9 lines n_f × n_g, 1 class = caps.json row 75; all other positions excluded.
Cross-check: 1087 stored angles ≥ θ*, 0 exceptions.

## Caps turned about an axis (one-parameter families, 29 Dec evening)

`scripts/families.py` (docstring = method): K with one of its axes on a rotation axis a of P, turned through θ. Kinds tri3, tri2±, tet3±, tet2.
Every n · R(θ)v = A + B cos θ + C sin θ/|a| (exact); walls = roots of (A − B)|a|²τ² + 2Cτ + (A + B), τ = tan(θ/2)/|a|; genuine walls only; face
structure from the overlay of the two normal fans (F = faces of P + unmerged faces of K + crossings; V = 2 − F + E); signs at 100 digits, every value
below 10^-40 decided exactly (identical zero, exact gcd with the wall quadratic, or the exact value at the rational sample; at θ = π the value A − B
exactly). Classes under the symmetries of P keeping the line of a and the turns of K. Regular-faced members in arcs: exact linear solve (rank ≤ 1:
the quadratic in τ). Summary (`results/families/SUMMARY.log`): 17 solids, 200 families, 8354 arcs, 8354 walls, 690 arc classes, 820 wall classes;
regular-faced only the cuboctahedron (T arcs), truncated tetrahedron (O walls), truncated octahedron (TT walls). Controls: every stored cap position of
the 17 solids (154) lies in a family with equal V, E, F and 2e count, 154/154; exact hull at the sample of every arc class on T C O TT CO TC TO RCO
TCO: 190/190. Queued (`scripts/queue_families.sh`): SD families (field degree up to 24; family 2 needs dps=200 and > 165 s) and the hull checks of
SC D I ID TD TI RID TID. **Update 30 Dec (queue done):** SD's 12 families ran (archfam4; 2451 arcs, 313 arc / 311 wall classes, field degree ≤ 24,
controls 6/6, no hull checks). `families_summary.py` now also reads the part files `<ABBR>.hulls-<i>-<j>.json` (a family checked in both places is an
error): new totals 18 solids, 212 families, 10805 arcs, 1003 arc classes, 1131 wall classes, hull checks **690/690** (190 + SC 128, D 30, I 33, ID 50,
TD 56, TI 52, RID 72, TID 79 = 500; control: the family lines of the 44 part logs (108 lines) sum to the same 500/500; SD 0/0, open in "Not done"). Run: `python families.py ../results T C O TT CO TC TO hulls=99`, `... RCO TCO hulls=99`, `... SC hulls=0`, `... D I ID hulls=0`,
`... TD TI hulls=0`, `... RID TID hulls=0`; `python families_summary.py ../results`.
**Update 30 Dec (SD hull checks, sdhull1; tool fault fixed):** sdhull1 checked 9 of SD's 12 families, 229/229 (summary total 919/919). Families 2
and 3 (field degree 24) passed 20000 s without ending; family 10 (tet3+ on a 2-fold axis, degree 24) stopped in `geom.exact_hull` with "face corner
off its exact plane". **Cause:** arc class 15 (θ −105.2294°..−105.0000°, sample τ = −167/512, θ = −105.0620°, exact in the field). At that sample two
faces meet at a dihedral angle within about 10⁻⁶ of 180° (the sample is 0.062° from the wall at −105°, and the offset grows with the square of that
distance). The old exact_hull grouped float facets by their float normal rounded to 6 digits and took as corners every point within 10⁻⁶ of the
float plane. It merged the two faces into one proposed face (a corner lies 3.3 × 10⁻⁷ off the plane, measured at 200 digits), and the exact test
refused it, as it should. No float or rounded sample was involved. The other 48 classes have no such near-merge (a 200-digit scan of the float proposal at every sample).
**Fix (`geom.exact_hull`, 30 Dec):** no tolerance decides anything now. Each float hull triangle proposes the exact plane through its three corners;
the face's corners are the points with exact value zero; every other point must be strictly inside. Signs are first certified from the points'
numerical values with nf's error bound (10⁻⁸⁵ per term, accepted above 10⁶ × bound, the rule of `nf.El.sign`); a value not certified that way is
computed exactly in the field (exact zero test). In degree 24 the hull took more than 65 s in the old code (unfinished when the profile stopped) and takes about 10 s now. **Second cost found:** after the hull, `caps.cap`
classifies faces, dihedral angles and symmetry with field divisions, about 10 min per degree-24 sample. That, not the families, made families 2 and 3 run so long (profile of
their first class: the field embedding of the symmetry group alone about 90 s, then one `turn` with a field division per face side, about 1 s each). New option `hullmode=counts`
(`families.py`; `caps.cap(counts_only=True)`): the same exact hull and exact edge classification, compared with the rule on the same V, E, F and 2e
edges, without the face types, dihedrals and symmetry, which the check does not compare: 5 to 12 s per degree-24 sample. **Controls:** stretch.py rerun with the new
exact_hull: stretch.log identical, stretches.json identical except the listing order of faces (same faces, same orientation, 52/52 rows);
SD families 4 (full and counts), 8 (counts), 9 (counts) rerun: logs identical to the stored ones (times aside). **Pilot** (counts mode, the stored
samples from SD.json, foreground calls of 160 s, `/tmp` diagnostic scripts, not study results): family 10 49/49 including class 15 (V 94, E 219,
F 127, no 2e edge, as the rule says), family 3 18/18, family 2 17/17. **Queued** (`scripts/queue_sd_hulls.sh`, not run by an agent): families 2, 3 and
10 with `hullmode=counts` through families.py itself (about 15 to 20 min each, mostly the family runs of SD.log: 724, 470, 450 s); expected total
1003/1003, of which 84 checks in counts mode. **Done 30 Dec:** families 2, 3, 10 17/17, 18/18, 49/49 (FINAL ok); total 1003/1003.

## Tiling tests of the cap leads (29 Dec evening)

> Superseded for rows 10, 11 (30 Dec, later): row 11 DOES NOT FILL SPACE; row 10 stays OPEN, narrowed; see "ROWS 10, 11: THE PRISM CAPS (30 Dec)" below.

`scripts/tiling_leads.py` (`results/tiling_leads.log/.json`, configurations exact 28/28, FINAL ok): edge configurations (each proved by minimal
polynomials of ∏(cos θ + i sin θ)^n), length balance (weights w_c ≥ 0 with Σ w_c n_(a,c) = L_a; necessary, from counting edge length in a large
ball), prism sections (all axes parallel ⇒ plane tiling by the base; Reinhardt 1918 types 1–3, complete by Bollobás 1963; Niven 1978 for ≥ 7 sides;
the labelling of the Reinhardt test checked on the regular hexagon and the hexagon 2,1,1,2,1,1). `scripts/tile_search_tetoct.py`
(`results/tile_search_tetoct.log/.json`): row 50 = 16 + 4 tetrahedra and 10 octahedra of the tetrahedral-octahedral honeycomb; honeycomb placements
= translates of it and of its point reflection; period index 20p; exact cover over the period lattices of index 20 (1085) and 40 (4805): none reported, **withdrawn 30 Dec** (the lattice enumeration had wrong off-diagonal ranges and missed lattices; with them corrected, 6 lattices of index 20 carry a tiling; section "Prior art: row 50").

| caps.json row | solid | verdict |
|---|---|---|
| 8 | cube, 3 caps, D3, 18/33/17 | **fills space in no arrangement** (length balance infeasible: 30e of non-right-angled edges each need a right angle, 15e; a tile has 3e) |
| 9 | cube, 3 caps, C3v (#49), 15/24/11 | open (all tests pass) |
| 10 | cube, 3 caps, C2v, right prism over the hexagon 2,1,1,1,1,1 / 90,90,150,120,120,150 | open; tilings with all axes parallel excluded (the hexagon is of no Reinhardt type) |
| 11 | cube, 3 caps, C2v, right prism over an equilateral heptagon | open; tilings with all axes parallel excluded (Niven) |
| 12 | cube, 3 caps, C2v, 16/26/12 | open |
| 13 | cube, 3 caps, C2v, 14/24/12 | open |
| 50 | truncated tetrahedron, 4 caps, Td, 12/18/8 | **fills space** (convex): periodic tiling by 3 copies and 3 point-reflected copies per period of index 60, confirmed by an independent exact check (section "Row 50 fills space"); **known**: the space-filling truncated tetrahedron of Damasceno, Engel, Glotzer 2012, whose tiling has index 20 (section "Prior art: row 50") |
| 53 | truncated tetrahedron, 4 caps, C3v, 18/30/14 | open |
| 75 | truncated octahedron, 3 caps, C3v, 24/36/14 | open; only configuration 109.47 + 2 × 125.26 at every edge (Lemma 3) |

The earlier note "row 10's hexagon satisfies Reinhardt type 2 under one convention" is withdrawn: in the Grünbaum–Shephard labelling (corner A
between sides a = FA and b = AB, fixed by type 3: A = C = E = 120°, a = b, c = d, e = f) no labelling fits any type (RECHECK-LEDGER).

## Row 50 fills space: independent check (30 Dec)

`tile_search_tetoct.py ../results 3` found one tiling at index 60 (`results/tile_search_tetoct.log/.json`). `scripts/check_tiling_row50.py`
(`results/check_tiling_row50.log/.json`, FINAL ok, compute host, seconds) checks it without importing any study script, in exact rationals.
- U built from the definition quoted in section "Caps" ("S = hull(P + k₁, …, P + kₙ) = P ⊕ K, K the … regular tetrahedron (four caps) of side e"): P = the
  truncated tetrahedron of `geom.py` (permutations of (3, 1, 1), even number of minus signs), K = caps.json row 50's tetrahedron (1,1,1), (1,−1,−1),
  (−1,1,−1), (−1,−1,1); own exact hull; its corners equal caps.json row 50's corners.
- **U is convex** (a hull by definition; every face plane has all corners on one side): 12 corners (permutations of (4, 2, 2) with an even number of
  minus signs, e = 2√2), 18 edges, 8 faces: 4 equilateral triangles of side e and 4 hexagons with sides 2e, e, 2e, e, 2e, e; volume 160 = 60
  tetrahedra of edge e (the tetrahedron of edge 4e with its four corners of edge e cut off).
- The search's reference copy (its inequalities) is exactly −U/2 + (2, 2, 2) (honeycomb edge √2), so congruent to U. U is achiral: −U is a rotation of U
  (a quarter turn about the x axis, (x, y, z) ↦ (x, z, −y), then the shift (−4, −4, 0), in the search's frame), so the three "−1" pieces are mirror images and also proper motions of U.
- Period lattice: FCC basis (1,1,0), (1,0,1), (0,1,1), columns (10,0,0), (1,2,0), (1,1,3), i.e. periods (10,10,0), (3,1,2), (2,4,4), det −120, index 60.
  Each of the 6 copies (signs +, −, +, −, +, − at (0,0,0), (3,2,1), (5,5,2), (5,6,1), (7,9,2), (10,11,3)) contains exactly 30 honeycomb cells of total volume
  20 = vol(U) (so each copy is a union of cells); reduced mod the lattice, the 180 cells hit all 120 tetrahedron classes and 60 octahedron classes of
  R³/L exactly once. **Verdict: exact periodic tiling of space by congruent copies of the convex solid U; confirmed.**
- Controls, must fail and do: piece 2 shifted by (1, 1, 0) (166 classes hit, 14 missed, some twice); index 40 with the first four pieces and third column
  (1, 1, 2) (81 classes hit, 39 missed).
- Prior art: see section "Prior art: row 50" (known since 2012).

## Prior art: row 50 (30 Dec)

**Verdict: known.** U is the space-filling truncated tetrahedron ("STT") of **P. F. Damasceno, M. Engel, S. C. Glotzer, "Crystalline
assemblies and densest packings of a family of truncated tetrahedra and the role of directional entropic forces", ACS Nano 6 (2012)
609-614, doi:10.1021/nn204012y, arXiv:1109.1323** (truncation t = 1/2; "the STT is a previously unrecognized space-filling polyhedron";
centroids on β-tin, space group I4₁/amd, two tiles per period). The row 50 result is a rediscovery; the credit is theirs.
- **Same solid, exactly** (`scripts/check_stt_damasceno.py`, `results/check_stt_damasceno.log`, compute host, Fractions, FINAL ok): the
  twelve corners of their Table S1 (arXiv version, p. 17) are, as a set, the corners of U (permutations of (4, 2, 2), even number of minus
  signs): identical coordinates, no motion or scaling needed. Their tiling (lattice b₁ = (6, −2, −4), b₂ = (−2, −6, 4), b₃ = (−6, 2, −4);
  particle 1 at (2, 1, 1); particle 2 at (−2, −1, −1) turned a quarter turn about x) is an exact tiling: halved and shifted onto the
  honeycomb, the two copies (one U, one −U + (2, 1, 1)) are unions of 30 cells each and hit all 40 tetrahedron and 20 octahedron classes
  of R³/L once (index 20). Controls fail: particle 2 not turned (44 classes hit, 16 missed); shifted by (1, 1, 0) (50 hit, 10 missed).
- **Also known as a union of honeycomb cells:** R. Gabbrielli, Y. Jiao, S. Torquato, "Families of tessellations of space by elementary
  polyhedra via retessellations of face-centered-cubic and related tilings", Phys. Rev. E 86 (2012) 041141, Sec. V and Fig. 15: the
  β-tin tiling's "irregular truncated tetrahedron is obtained by chopping the four corners of a regular tetrahedron with edge length
  1/4 of that of the original", "each truncated tetrahedron contains 20 tetrahedra and 10 octahedra" (our 16 + 4 and 10).
- **MathWorld, "Truncated Tetrahedron"** (web search result text, page not opened): removing corner tetrahedra of edge 1 from a
  tetrahedron of edge 4 "gives a nonuniform truncation that is a space-filling polyhedron". Wikipedia "Truncated tetrahedron" says a
  slightly smaller truncation than the Archimedean one fills space.
- **Already in our own library and studies:** the library entry for Damasceno et al. (filed 14 Oct, FUJI family study) says "one member
  is a new space-filling polyhedron"; studies/2026-10-14-fuji-family (README lines 55-58, paper section 5.2) and
  studies/2026-12-11-heptahedron-rings (README line 121) cite the STT. The stretches study did not check before calling row 50 a lead
  (RECHECK-LEDGER, 30 Dec).
- **Search bug found by this check:** tile_search_tetoct.py reported no tiling at index 20 or 40, yet the 2012 tiling has index 20.
  Cause: `hnfs` enumerated the off-diagonal entries of the period basis with the ranges d < b, e < c, f < c instead of d < a, e < a,
  f < b. The count (1085 at index 20) is the same, but some lattices are repeated and others missed. With the ranges corrected
  (`results/tile_search_tetoct_hnffix.log/.json`, index 20 only, 10 s), 6 of the 1085 lattices of index 20 carry a tiling (one U and one
  −U per period). The index-60 tiling and its independent check stand; only the "none at index 20, 40" statements were wrong. The script
  itself is not yet changed (index 40 and 60 reruns exceed one 160 s call).
- **Goldberg 1981 (Part IV octahedra), by face-vertex row:** U's row is 4004-(12) (4 hexagons, 4 triangles; 12 corners of degree 3). No
  row of Goldberg's table has it (the (12) rows are 2060, 2222, 440, 1412, 11213, 3113). Exact comparison with every rebuilt Goldberg solid
  in goldberg-builds.json (`scripts/prior_art_row50.py`, `results/prior_art_row50.log`, sympy, compute host; sliders families at two
  members each; face sizes, corner degrees and the scaled distance multiset): no rebuilt solid has U's face-vertex type, so none is
  congruent or similar (FINAL ok). Not rebuilt, compared by printed row only: 8-II-s, 8-III-s and their -0, 8-XIV, 8-XV, 8-XVII, 8-XX,
  8-XXVII, 8-XXVII-0, 8-XXVIII, 8-XXX, 8-XXXVI: none is 4004-(12). Goldberg's paper does not contain the STT (Damasceno et al. cite it as
  ref. 27, "missed in previous searches").
- **Related known solids:** the Archimedean truncated tetrahedron (edge-3 tetrahedron, edge-1 corners) does not tile alone; its densest
  known packing has density 207/208 (Damasceno-Engel-Glotzer 2012; Y. Jiao, S. Torquato, J. Chem. Phys. 135 (2011) 151101); with regular
  tetrahedra it tiles (Conway-Jiao-Torquato, PNAS 108 (2011) 11009, link only; Gabbrielli-Jiao-Torquato 2012 "TT" tiling). Its
  plesiohedron with tetrahedra shared out is Föppl's 16-faced space-filler (triakis truncated tetrahedron; Grünbaum-Shephard 1980,
  Fig. 8). Jiao and Torquato 2011 argue that truncated tetrahedra cannot tile because the dihedral angle arccos(1/3) does not divide 2π;
  the STT has the same dihedral angles and tiles, so that argument holds only for face-to-face arrangements (not ours to settle here).
- **Sources checked.** Reference library first: six meaning searches (`results/ask-library-row50.txt`); full texts read or grepped:
  Damasceno-Engel-Glotzer 2012, Gabbrielli-Jiao-Torquato 2012, Grünbaum-Shephard 1980, Federico 1975, Torquato-Jiao 2009 (two
  versions), Dutour Sikirić-Schürmann-Vallentin 2008; library entries without a file (link only, not read): Conway-Jiao-Torquato 2011,
  M. W. Schmitt (dissertation, FU Berlin), E. Koch (Wirkungsbereichspolyeder), Delgado Friedrichs-Deza-Dutour Sikirić and Dutour
  Sikirić-Delgado-Friedrichs-Deza (space fullerenes), Grünbaum-Shephard "Tilings and Patterns". Goldberg 1981 via the Part IV README table
  and the concordance. Web (standard mode, 2 searches): MathWorld Truncated Tetrahedron, Wikipedia Truncated tetrahedron, arXiv 1109.1323,
  arXiv 1107.2300 (Jiao-Torquato), PRE 86 041141 accepted version.

## Prior art: the open cap leads (30 Dec)

The seven leads of "Not done" (caps.json rows 9, 10, 11, 12, 13, 53, 75) given the row-50 check. **No lead was found known.** Each lead was
rebuilt from its definition S = P ⊕ K (`scripts/prior_art_leads.py`, compute host, exact: P in geom.py's frame, K from caps.json
scaled to side e; every caps.json face checked planar and supporting, every point P_i + K_j inside). Each was then compared with every
solid of the same face-vertex row: incidence-graph isomorphism, then similarity (an isomorphism scaling all squared distances by one
factor; mirror images included). Candidates were every rebuilt Goldberg solid in goldberg-builds.json (`results/prior_art_leads_builds.log`)
and the exact cells of our other Goldberg studies (`results/prior_art_leads_extras.log`): atlas parents, the 16 Area3Row Lean cells,
14-II, 14-VI, 14-VIII, 8-XX, the Part VII honeycomb cells, 12-X/12-VI, the rhombic and trapezo-rhombic dodecahedra. Both logs FINAL ok.
Controls: a turned, mirrored and scaled copy of each lead is found similar, and a stretched copy is not (7/7). The 12-X membership
test accepts two Euclidean members and rejects an affine one. Exact symmetry orders: rows 9, 53, 75 have 6 (C3v); rows 10 to 13 have 4 (C2v).
None of the seven is centrally symmetric.

| row | lead | face-vertex row | verdict |
|---|---|---|---|
| 9 | cube, 3 caps, C3v (#49): 2 triangles, 3 hexagons, 6 squares | 3062-3(12), F11 | **not found.** Goldberg has no 11-faced table, and no rebuilt Goldberg solid or atlas parent has this row. In k-research the row occurs only as a half of a truncated-octahedron third that is not a sixth (Part V `sixth19`): a search piece, not a known solid. |
| 10 | cube, 3 caps, C2v: right prism of height e over the hexagon H (2,1,1,1,1,1 / 90,90,150,120,120,150) | 2060-(12) | **not found.** The row is shared with Goldberg's 8-I, 8-II, 8-III, 8-I-s, 8-II-s, 8-III-s, 8-I-1, 8-I-2, 8-IX, 8-XX and the symmetric hexagonal prism. All 15 members built are combinatorially isomorphic to row 10 and none is similar. **Whole families:** a solid congruent to row 10 is a right prism whose six edges joining the two hexagons are parallel, with cross-section H. (i) 8-I to 8-III are right prisms, and the -s, -1, -2 forms are truncated prisms (Part IV `exact_hexprisms.py`, `exact_i_slices.py`). Their cross-section across the lateral edges is a hexagon of Reinhardt type 1 to 3 (regular for 8-I-1, 8-I-2), and H is of no Reinhardt type (section "Tiling tests of the cap leads"). (ii) 8-IX: the joining edges run along (1, 0, −p) three times and (1, 0, p′) three times, with p, p′ > 0, so they are never all parallel. (iii) 8-XX: the top joining edges on y = 1 and y = −1 have slopes −kc and −kg with c > g, so they are not parallel. At the members built, the largest parallel class of 8-IX and 8-XX has 4 edges. |
| 11 | cube, 3 caps, C2v: right prism over an equilateral heptagon | 20070-(14), F9 | **not found.** No Goldberg enneahedron has the row (9-rows of the concordance), and no rebuilt solid has it. |
| 12 | cube, 3 caps, C2v: 5 squares, 1 hexagon, 2 pentagons, 4 rhombi | 1290-4(12) | **not found.** No Goldberg dodecahedron (12-I to 12-X-0) has the row, and no rebuilt solid has it. |
| 13 | cube, 3 caps, C2v: 4 squares, 2 rectangles e × 2e, 4 rhombi, 2 trapezoids | (12)0-68 | **not found.** The row is shared with 12-II-0, 12-III-0, 12-IV, 12-V-0, 12-VI, 12-VII-0 and 12-X. Row 13 has the trapezo-rhombic combinatorial type. It is not combinatorially isomorphic to the rhombic-dodecahedron-type cells: 12-II-0 (two builds), 12-III-0 (two), 12-V-0, 12-VII-0 (every member an affine RD, Part VII) and 12-IV. It is combinatorially isomorphic to 12-VI, 12-X and the trapezo-rhombic dodecahedron. **Exact test over the whole Euclidean 12-X family** (every P, L, d; 12-VI is P at the centre): no incidence isomorphism gives seven parallel top-bottom pairs with a mid-plane mirror, an equilateral E-triangle and O = reflections of P. So row 13 is no member. |
| 53 | truncated tetrahedron, 4 caps, C3v, corner towards a hexagon | 4064-6(12), F14 | **not found.** This is the row of Goldberg's 14-V-0 (1979; Area3Row14V0.lean). The two are **not combinatorially isomorphic**, so row 53 is no member of 14-V-0's combinatorial type. No other candidate has the row. |
| 75 | truncated octahedron, 3 caps, C3v (#49) | 8060-(24) | **not found in the sources checked; one possible source not compared** (below). The row is shared with 14-I, 14-II, 14-IV, 14-VI and 14-VIII. All built members are combinatorially isomorphic to row 75 and none is similar. Row 75 has the truncated octahedron's normal fan: its 14 faces form 7 antiparallel pairs. **Whole families:** 14-I (a parallelohedron) and 14-IV (its tiling certificate uses translations only, Lean `c14_linR`) are centrally symmetric (Minkowski–Venkov; checked exactly on the stored members), and row 75 is not. 14-II: none of the 8 diagonal neighbours (±1, ±1, ±1 − s) has an antiparallel partner for 0 < s < 1, so at most 3 pairs (3 at three members); it also has a 4-fold axis for every s, c. 14-VI: 4 pairs at three members. In the Dirichlet frame, antiparallelism depends only on the face-generating sites, so the count holds wherever the face set is the same. 14-VIII (region 3 of the 13-I family, one face set on the open region): an exact count over every a gives 2 pairs, and 7 only at a = 1/4. There the site set is centrally symmetric about the site, so the cell is centrally symmetric (exact at two members). |

- **Possible prior art not compared (row 75):** M. E. Rosa, M. A. Fortes, "New types of space-filling polyhedra with fourteen faces",
  Acta Cryst. A 42 (1986) 282-286, doi:10.1107/S0108767386099300. The abstract (Crossref) describes polyhedra "topologically isomorphic to the
  truncated octahedron", with two per lattice point related by a rotation and "compatible with a range of convex shapes", from staggered
  packings of hexagonal prisms. Row 75 has that topology. Obstacle: the full text is not free (the IUCr page returned 403; no paid papers),
  and it is not in the library. Until it is read, row 75 stays "not found in the sources checked", not "new".
- **Our own studies:** k-research was searched for each lead's description and face-vertex row. Only #49's Platonic caps appear (dual sweeps,
  permutohedron study), plus the row-9 search piece above. None of the seven leads has been met before.
- **Sources checked.** Reference library first: nine meaning searches (`results/ask-library-leads.txt`) and a text search of all 7730
  library passages for heptagonal prism, stereohedra, tetrakaidecahedra/tetradecahedra and Minkowski sums with a cube. No hit describes
  a lead; the passages name only Delone–Sandakova 1961, Bochiş–Santos 2002 and Schmitt 2016 (stereohedra, link entries) and Fedorov 1885. Goldberg:
  goldberg-builds.json (196 symbols), goldberg-concordance.json printed rows (5 to 16 faces, including the 1979 13-, 14- and 16-rows), Part IV
  `exact_xx.py`, Part VII `p7_honeycomb.py` and `p7_x.py`, study 2026-12-29-goldberg-14-VI-VII (`g14lib`, `g23lib`, `g8lib`), division-atlas
  `dc_parents.json` and Area3Row Lean cells. Web, standard mode, 12 searches (rows 9, 53, 75 two each; 10, 11, 12, 13 one each; the cube and
  truncated-tetrahedron sum queries also serve rows 10 to 13 and 53). Results read: Wikipedia "Space-filling polyhedron", "Trapezo-rhombic
  dodecahedron", "Truncated tetrahedron", "Truncated octahedron", "Heptagonal prism", "Tetradecahedron"; MathWorld "Rhombo-Hexagonal Dodecahedron"
  (the elongated dodecahedron, another row); Crossref record of Rosa–Fortes 1986. None describes a lead.

## Snub caps: Dehn invariant nonzero (exact, 29 Dec evening)

`scripts/snub_dehn.py` (`results/snub_dehn.log/.json`, 6/6, FINAL ok). All edges e, so D = e ⊗ γ (γ = sum of dihedral angles, + 6 arccos(1/3) for four
caps); D = 0 iff γ ∈ Qπ. z = e^{iγ} lies in a field of degree ≤ B = d·4^m (·2 for four caps); a primitive n-th root of unity has degree φ(n), so
φ(n) ≤ B, n ≤ 2B²; every such n checked at 150 digits. Snub cube: B = 48 (3 caps, 101 orders, least distance 0.0085059 at n = 104), B = 96 (4 caps,
194 orders, 0.0026528 at n = 32). Snub dodecahedron: B = 96 (194 orders, 0.0052368 at n = 280), B = 192 (383 orders, 0.0033149 at n = 366). Controls:
cube hit at n = 1; truncated octahedron sum/2π = 12.

## Chamfered tetrahedron (exact, 29 Dec evening)

`scripts/chamfer.py` (`results/chamfer.log/.json`, FINAL ok): cube (±1,±1,±1) + inscribed tetrahedron of side 2 (V 16, E 24, F 10, 4 triangles + 6
hexagons, squared edges 4) against the cube [−h, h]³ with alternate corners cut at depth c = √2, h = 1 + √2/2 (both parities): 24 signed
permutations map one onto the other exactly. Control: c = 1 not congruent.

## Figures of the caps (29 Dec evening)

`scripts/render_caps.py ../results ../figures`: caps-platonic (46), caps-octahedral (63), caps-icosahedral (51), caps-leads (the nine leads, two views).
Drawn from the floating corners of the exact hulls in caps.json; no claim rests on them.

## Files
`scripts/` (nf.py, geom.py, sd_find.py, stretch.py, dehn_check.py, render.py, tables.py, dehn_engine/), `results/` (stretches.json: all 52 with exact
axis vectors, face lists, corners of S_e; stretch.log; dehn_check.*; sd_point.json; table.md; ask-library.txt; app_solids.json = reference corners copied from
studies/2026-12-09-dehn-zero-census), `figures/` (sheet-platonic, sheet-octahedral, sheet-icosahedral, regular-faced, five-fold), `summary/` (PDF source).
29 Dec (sphere cells): `scripts/` sphere_cells.py, stretch_cells.py, stretch_cells_table.py; `results/` stretch_cells.json, stretch-cells-table.md, stretch_cells.log, ask-library-cells.txt.
29 Dec: `scripts/` nfext.py, caps.py, caps_merge.py, caps_dehn.py, tiling.py; `results/` caps.json (all 160 cap solids with position, corners, faces,
dihedral angles), caps-table.md, caps.log, caps/ (one log per solid, CTRL = controls), caps_dehn.log/.json, tiling.json, tiling.log, ask-library-caps.txt.
Run 29 Dec: `cd scripts; python caps.py ../results T C O D I TT CO TC TO RCO TCO SC ID TD TI RID TID SD CTRL; python caps_merge.py ../results;
python caps_dehn.py ../results; python tiling.py ../results` (caps.py writes one json per solid to results/caps/, merged into caps.json; the per-solid json are not kept).
Run: `cd scripts; python sd_find.py; python stretch.py ../results; python dehn_check.py ../results; python render.py ../results ../figures; python tables.py ../results`.
29 Dec evening: `scripts/` angle_lemma.py, families.py, families_summary.py, queue_families.sh (queue job, not run here), tiling_leads.py,
tile_search_tetoct.py, snub_dehn.py, chamfer.py, render_caps.py; `results/` angle_lemma.*, families/ (one json + log per solid, SUMMARY.*; SD.log is
the partial first run, two families, until the queue job replaces it), tiling_leads.*, tile_search_tetoct.*, snub_dehn.*, chamfer.*; 30 Dec: `scripts/check_tiling_row50.py`, `results/check_tiling_row50.log/.json`; `scripts/queue_sd_hulls.sh` (queue job, not run here; geom.py, caps.py, families.py changed, see "Caps turned about an axis"); `figures/` and
`summary/figures/` caps-platonic, caps-octahedral, caps-icosahedral, caps-leads; `summary/` UNFINISHED-archimedean-stretches-and-caps-3012-0215.pdf.
Run (compute host, scripts/): `python angle_lemma.py ../results; python snub_dehn.py ../results; python chamfer.py ../results;
python tiling_leads.py ../results; python tile_search_tetoct.py ../results 3; python check_tiling_row50.py ../results; python render_caps.py ../results ../figures` (families: see its section).
30 Dec (tie T3): `scripts/t3_isohedral_search.py`, `results/t3_isohedral_search.log`. Run (compute host, scripts/): `T3_TIME=100 python t3_isohedral_search.py ../results 9 10 11 12 13 53 75 50`. Row 75 follow-up: `scripts/t3_row75.py`, `results/t3_row75.log`; run (compute host, scripts/, 26 s): `python t3_row75.py ../results`.

## T3 TIE: CAPS DECIDED (30 Dec)

PURPOSE. Tie T3 (DICTO 30 Dec, "yes to all ties"; Concordance candidate_ties n = 11), item 2: decide the Dehn-zero cap solids
parked as undecided for space filling (Concordance .parked.rows: "eight Dehn-zero cap solids undecided ... rows 9-13, 50 and 53,
75"), possibility and impossibility.

STATUS AT THE START. Row 50 is NOT a result of this tie: it was decided earlier on 30 Dec, before T3 began (section "Row 50
fills space": exact periodic tiling, confirmed independently; known since Damasceno-Engel-Glotzer 2012). Seven remained for T3: rows 9-13 (cube, three caps), 53 (truncated tetrahedron,
four caps, C3v, corner towards a hexagon), 75 (truncated octahedron, three caps, C3v). Every necessary test of 29 Dec passes for
them (edge configurations, length balance, prism sections, Lemma 3).

METHOD (`scripts/t3_isohedral_search.py`, compute host, 7 s in all; log `results/t3_isohedral_search.log`, FINAL ok). A complete
search of one class of tilings, by Delone's method with Poincare's polyhedron theorem: ISOHEDRAL, FACE-TO-FACE tilings in which
the tile S is a fundamental domain. Such a tiling is exactly a face pairing: for each face f an isometry g_f (proper or improper,
mirror copies allowed) with g_f(S) beyond f and g_f mapping a face f* onto f by a congruence of polygons, g_{f*} = g_f^-1, such
that every edge cycle closes (angles add to 2 pi/m, the cycle map fixes the edge, is proper and has order dividing m). All pairings
are enumerated by backtracking (every traceable edge cycle checked at once; partial angle sums above 2 pi cut). Also every
stabiliser generated by mirrors of S (one mirror, or two at pi/k): then S cut by those mirrors tiles in the same class with its cut
faces paired by the mirrors, and the same search runs on it with those pairings forced. Floats (tolerance 1e-7, data to 12 digits)
only steer the search; the class is finite and was searched to the end for every solid (no time limit reached).
- CONTROLS, must find and do: cube, truncated octahedron, half cube (DICTO Octahedron Heptahedron), regular hexagonal prism,
  rhombic dodecahedron, regular triangular prism. Must find none and do (search complete): regular tetrahedron, regular
  octahedron, caps.json row 8 (fills space in no way, by length balance).
- RESULT: rows 9, 10, 11, 12, 13, 53, 75: NO tiling in the class, search complete (trivial stabiliser: 6212, 2552, 8764, 2032,
  624, 260, 13680 nodes; then 6, 3, 3, 3, 3, 6, 6 mirror stabilisers, none).
- LIMIT OF THE CLASS, found by the run: row 50, which fills space, also has no tiling in this class. So the class misses tilings
  of these cap solids that exist; the negative result above excludes only isohedral face-to-face tilings with trivial or
  mirror-generated stabiliser, and is weak evidence about tilings in general.

VERDICTS.
| row | solid | verdict |
|---|---|---|
| 9 | cube, three caps, C3v (#49), 15/24/11 | OPEN; isohedral face-to-face tilings (trivial or mirror stabiliser) EXCLUDED |
| 10 | cube, three caps, C2v, prism over the hexagon 2,1,1,1,1,1 | OPEN; the same class EXCLUDED; tilings with all axes parallel excluded (29 Dec) |
| 11 | cube, three caps, C2v, prism over an equilateral heptagon | OPEN; the same class EXCLUDED; all axes parallel excluded (29 Dec) |
| 12 | cube, three caps, C2v, 16/26/12 | OPEN; the same class EXCLUDED |
| 13 | cube, three caps, C2v, 14/24/12 | OPEN; the same class EXCLUDED |
| 50 | truncated tetrahedron, four caps, Td | not decided by T3: FILLS SPACE was settled before this tie began (section "Row 50 fills space"; known, Damasceno-Engel-Glotzer 2012) |
| 53 | truncated tetrahedron, four caps, C3v, 18/30/14 | OPEN; the same class EXCLUDED |
| 75 | truncated octahedron, three caps, C3v, 24/36/14 | DOES NOT FILL SPACE, PROVED (follow-up section "T3 TIE: ROW 75 DECIDED") |

> Superseded for rows 13 and 53 (30 Dec, later): both DO NOT FILL SPACE, see "ROWS 13, 53 (AND 10, 11) BY FORCED PATCHES (30 Dec)" below. Rows 10, 11 stay OPEN.
> Superseded for rows 10, 11 (30 Dec, later): row 11 DOES NOT FILL SPACE; row 10 stays OPEN, narrowed; see "ROWS 10, 11: THE PRISM CAPS (30 Dec)" below.

OBSTACLE for rows 9-13 and 53 (row 75: see the follow-up section below). The tilings outside the class are: non-face-to-face tilings (a face covered by parts of several faces, as
the merged 2e edges of these solids invite), tilings with two or more tile orbits, and stabilisers containing rotations. Each
needs a neighbour (corona) enumeration with sliding contacts, which is not written. (Row 75 was finished from Lemma 3; next section.)

LINK WITH ITEM 1 (corner-cut family, studies/2026-12-30-dodeca-icosa-heptahedra, section "T3 TIE: CORNER-CUT FAMILY"): no cap
solid is a member of a corner-cut family (members have 7 faces, or 6 at the C and D square ends; the cap solids 8 to 14).

PRIOR ART. Library (ask-library, 2 queries: "isohedral face-to-face tiling search face pairing Poincare polyhedron theorem
Delone"; "Minkowski sum of a cube and an equilateral triangle tiles space"): Tetrahedra tiling problem; packing, tiling and
covering with tetrahedra; ABCK icosahedral tilings; Gabbrielli-Jiao-Torquato 2012; undecidability of tiling 3D by translates of a
polycube; multiple tilings in 3D; Garber 2019. Tilings by these seven solids: not found in the sources checked. Credit for the
method: Poincare's polyhedron theorem; Delone's enumeration of isohedral tilings by face pairings.

With Claude (Anthropic).

## T3 TIE: ROW 75 DECIDED (30 Dec)

PURPOSE. Finish the row 75 lead left open above (DICTO's rule: no incomplete agent work). VERDICT: row 75 (truncated octahedron,
three caps, C3v, 24/36/14) DOES NOT FILL SPACE, in any way (any number of tile orbits, mirror copies allowed). PROVED: an exact
local obstruction; the general corona enumeration was not needed.

THE SOLID. S = TO + Delta (Minkowski sum), TO = conv(permutations of (0, +-1, +-2)) (edge e = sqrt 2), Delta the triangle
(-2/3,1/3,1/3), (1/3,1/3,-2/3), (1/3,-2/3,1/3), whose sides are parallel to edges of TO. S has the 14 normals of TO, the same
combinatorics (24/36/14) and the same dihedral angles: 109.47 (hexagon/hexagon, 12 edges) and 125.26 (hexagon/square,
24 edges); 9 edges have length 2e. Faces: T+ and T- (normals +-(1,1,1)): hexagons with sides 2e, e, 2e, e, 2e, e; P (normals
(1,1,-1) etc.): regular hexagons, side e; N (normals (1,-1,-1) etc.): hexagons with two opposite sides 2e; R (normals e_i):
2e x e rectangles; Q (normals -e_i): squares, side e. Checked exactly congruent to caps.json row 75 (all 276 corner distances).

PROOF (`scripts/t3_row75.py`, compute host, 26 s, log `results/t3_row75.log`, 17 PASS, FINAL ok).
1. Lemma 3 (29 Dec, `scripts/angle_lemma.py`): every edge of a tiling by S is 109.47 + 125.26 + 125.26, three tiles.
2. Face to face: an edge of one tile inside a face of another would carry 180 + 109.47 or 180 + 125.26, leaving less than
   109.47 for the rest. So each face of S is exactly one face of exactly one neighbour.
3. Candidates: across face f of S lies a copy gS + t whose congruent face lies on f, normals opposite. All such g (proper and
   improper) are enumerated exactly (rational matrices). Filter (E): along each edge of f the two dihedral angles are not both
   109.47 (step 1). Filter (O): the copy has no interior point in common with S. An overlap is removed only with an exact
   rational point inside both solids (floating LP proposes the point; Fractions check every strict inequality).
4. Rules: across each T face and each N face exactly ONE candidate remains (T: S -+ (2,2,2); N: a point reflection of S). Rules
   are invariant under isometries, so they hold at every tile of any tiling.
5. Forced patch: applying the rules outward from S forces 82 tiles (centres within two diameters of S); no two overlap.
6. Obstruction: across each of the 9 other faces of S (3 P, 3 R, 3 Q) every candidate (3, 2 and 4 of them) shares an exact
   interior point with a forced tile. One such face already suffices: the neighbour across it cannot exist, so no tiling
   contains S.
CONTROLS (same pipeline, must tile and do): the truncated octahedron (the rules force all 14 neighbours, which is exactly the
bcc tiling; nothing excluded); TO + segment (1,-1,0) (a zonotope on the same six directions, a parallelohedron with the same
normals, angles and 2e edges; 6 rules, nothing excluded, the lattice neighbour survives across every face). No known non-tiler
with this normal fan was available as a negative control; the exclusion itself rests only on the exact interior points printed
in the log, each checkable by hand.

ROW 75 VERDICT. Does not fill space, PROVED (impossibility). The other cap rows of T3 (9-13, 53) stay OPEN as above. Prior art:
tilings by this solid, or a proof that it does not tile, not found in the sources checked (library queries above).

> Superseded for rows 13 and 53 (30 Dec, later): both DO NOT FILL SPACE, see "ROWS 13, 53 (AND 10, 11) BY FORCED PATCHES (30 Dec)" below. Rows 10, 11 stay OPEN.
> Superseded for rows 10, 11 (30 Dec, later): row 11 DOES NOT FILL SPACE; row 10 stays OPEN, narrowed; see "ROWS 10, 11: THE PRISM CAPS (30 Dec)" below.

With Claude (Anthropic).

## CAPS 9-13, 53 BY FORCED NEIGHBOURS (30 Dec)

> Superseded for row 9 (30 Dec, later): row 9 DOES NOT FILL SPACE, see "ROW 9 BY COLUMNS (30 Dec)" below. Rows 10, 11, 13, 53 stay OPEN.
> Superseded for rows 13 and 53 (30 Dec, later): both DO NOT FILL SPACE, see "ROWS 13, 53 (AND 10, 11) BY FORCED PATCHES (30 Dec)" below. Rows 10, 11 stay OPEN.
> Superseded for rows 10, 11 (30 Dec, later): row 11 DOES NOT FILL SPACE; row 10 stays OPEN, narrowed; see "ROWS 10, 11: THE PRISM CAPS (30 Dec)" below.

PURPOSE. Try the exact local method that decided row 75 on the six Dehn-zero cap leads still open: rows 9-13 (cube, three caps)
and 53 (truncated tetrahedron, four caps, C3v). Controls: row 50 (fills space, known) must not be excluded; row 8 (fills space in
no arrangement, 29 Dec) must be excluded; and two tilers whose faces are all anchors (below), the truncated octahedron and the
rhombic dodecahedron, must keep a neighbour across every face.

VERDICTS.
| row | solid | verdict |
|---|---|---|
| 9 | cube, three caps, C3v (#49) | OPEN. Forced: across each triangle exactly one neighbour, the translate by the cube edge along the 3-fold axis (columns S + k(1,1,1)); the other 9 faces have a 90° edge |
| 10 | cube, three caps, C2v, prism over the hexagon 2,1,1,1,1,1 | OPEN. No anchor face (every face has a 90° edge) |
| 11 | cube, three caps, C2v, prism over an equilateral heptagon | OPEN. No anchor face |
| 12 | cube, three caps, C2v, 16/26/12 | **DOES NOT FILL SPACE, PROVED** (obstruction below) |
| 13 | cube, three caps, C2v, 14/24/12 | OPEN. Forced: one neighbour across each of the 6 anchor faces; the forced patch (45 tiles) has no overlap; the other 6 faces have a 90° edge |
| 53 | truncated tetrahedron, four caps, C3v | OPEN. Across each of the 3 anchor squares 3 candidates; an exhaustive search finds a consistent patch (33 tiles); the other faces have 70.53° or 109.47° edges |

ANGLES AND CONFIGURATIONS (exact; `results/t3_caps_forced.log`). Dihedral angles by exact cos² and sign; every multiset with sum
360° (an edge in no face) or 180° (the edge inside a face of another tile), proved by minimal polynomials:
- row 9: 90 (12 edges), 125.26 (3), 135 (6), 144.74 (3); 360 = 90+135+135 = 90+125.26+144.74 = 4×90; 180 = face + 2×90.
- row 10: 90 (14), 120 (2), 150 (2); 360 = 3×120 = 90+120+150 = 4×90; 180 = face + 2×90.
- row 11: 90 (15), 105 (2), 135 (2), 165 (2); 360 = 90+135+135 = 90+105+165 = 4×90; 180 = face + 2×90.
- row 12: 90 (8), 98.21 (2), 112.21 (4), 130.89 (4), 135 (4), 157.79 (4); 360 = 98.21+2×130.89 = 90+2×135 = 90+112.21+157.79 = 4×90; 180 = face + 2×90.
- row 13: 90 (6), 116.57 (4), 126.87 (2), 129.23 (4), 135 (4), 140.77 (4); 360 = 2×116.57+126.87 = 90+2×135 = 90+129.23+140.77 = 4×90; 180 = face + 2×90.
- row 53: 70.53 (3), 109.47 (12), 125.26 (9), 141.06 (3), 164.21 (3); 360 = 109.47+2×125.26 = 2×109.47+141.06 = 70.53+125.26+164.21 = 2×70.53+2×109.47; 180 = face + 70.53 + 109.47.
- controls: row 50: 70.53, 109.47; 360 = 2×70.53+2×109.47; 180 = face + 70.53 + 109.47. Row 8: 90, 116.57, 129.23, 135, 140.77, 153.43;
  360 = 90+2×135 = 90+129.23+140.77 = 90+116.57+153.43 = 4×90; 180 = face + 2×90.
**Correction to 29 Dec (`tiling_leads.py`):** its bound on the number of copies of an angle, int(2π/θ) at 60 digits, fell one short
when θ divides 2π exactly, so 4×90 (rows 8-13) and 3×120 (row 10) were missing from its lists. No verdict changes: in row 8 every
non-right edge still needs one right angle per two units of length (4×90 only uses more right angles), so its length balance stays
infeasible; rows 9-13 stay feasible. (RECHECK-LEDGER, 30 Dec.)

FACE TO FACE IS NOT FORCED for any of the six leads, nor for row 50: each has an angle that occurs in a 180° configuration (90° for
the cube rows, 70.53° and 109.47° for rows 50 and 53), so an edge of one tile may run inside a face of another. The row 75 method
is therefore extended only where it stays exact, by anchor faces:

METHOD (`scripts/t3_caps_forced.py`, `scripts/mq.py`; compute host, 233 s, 31 PASS, 0 FAIL, FINAL ok).
1. Edge lemma (as for row 75): at a generic point of an edge line of a tiling every tile there has an edge along the line or a face
   containing it; the angles sum to 360°, or to 180° beside such a face. An angle class is FACE-CAPABLE if it occurs in a 180°
   configuration. A face of S is an ANCHOR if none of its edges is face-capable.
2. (A1) No face of another tile reaches across an edge of an anchor face f (it would put that edge inside a face), so every face
   touching f from the other side lies inside f, and these faces cover f with disjoint interiors. A touching face that is itself an
   anchor contains f by the same argument, so equals f.
3. (A2) Faces that can lie inside f: area and minimal width at most those of f (exact), anchors only if congruent to f. Every
   multiset of them whose areas add up to the area of f is listed (floats propose, minimal polynomials prove). If every such
   multiset is a single face congruent to f, f is covered by exactly one face of one neighbour X = gS + t, which lies exactly on f:
   all such g (proper and improper) are enumerated exactly. Otherwise f is reported not resolved.
4. (E) Along each edge of f the angles of S and X occur together in one 360° configuration. (O) X has no interior point in common
   with S (an overlap only with an exact rational point inside both; floats only propose the point).
5. (R) A unique candidate is a RULE, valid at every tile (isometry invariant); the rules give a forced patch; candidates meeting a
   forced tile (exact point) are removed, which may give new rules, until nothing changes. (C) one candidate per remaining anchor
   face, chosen jointly, pairwise without overlap. (D) where candidates remain, an exhaustive depth-first search: every tile within
   two diameters of S needs, across each anchor face, one of that face's candidates, already placed or overlapping no placed tile.
6. Exclusion: an anchor face with no candidate, two forced tiles overlapping, or (D) finding no consistent patch.
Exact arithmetic: corners in Q, Q(√2), Q(√3), Q(√6) or Q(√2, √3) as the solid needs (mq.py: sign of a + b√p decided by
recursion on the primes); each solid's corners equal caps.json corners_float, V/E/F equal caps.json.

ROW 12 DOES NOT FILL SPACE (proof; checkable by hand from the log). Face 11 of S is the cube face x = 1 itself (the triangle K has
one corner on the +x axis), a square of side e whose four edges all have dihedral angle 112.21° (cos² 1/7). 112.21° is not
face-capable, so face 11 is an anchor. The only 360° configuration containing 112.21° is 90 + 112.21 + 157.79, with one 112.21°.
- Faces that could lie inside face 11: the squares 1, 2, 4, 6 (the other cube faces, side e) and face 11 itself; the four rhombi
  (69.30°) are anchors not congruent to a square, so they cannot touch face 11 (step 2). By area and width (exact) no other face fits, and the only exact area
  decomposition is one square: face 11 is covered by exactly one of these squares, lying exactly on it.
- Each of the squares 1, 2, 4, 6 has a 135° edge (edge angles 157.79, 135, 90, 90), and 135° + 112.21° is in no configuration;
  face 11 has four 112.21° edges, and two 112.21° are in no configuration. So all 40 placements fail (E): no tile can lie across
  face 11 of S, and S does not tile space in any arrangement (any number of orbits, mirror copies allowed).

CONTROLS (all pass).
- Truncated octahedron and rhombic dodecahedron (every face an anchor; both tile): one candidate across every face (the lattice
  neighbour), forced patches of 113 and 141 tiles, nothing excluded.
- Row 8 (must be excluded; is): its triangles (three 140.77° edges) must be covered by one congruent triangle (area), and two
  140.77° are in no configuration, so every placement fails (E); likewise every placement across the anchor faces 5, 6, 14 (rhombi, edges 129.23, 135, 129.23, 135) fails (E). A second proof of 29 Dec's
  verdict, independent of the length balance.
- Row 50 (fills space; must not be excluded; is not): it has no anchor face, so the method forces nothing. This control shows the
  method does not exclude a tiler; it cannot show that the method would find row 50's tiling, which is not face to face here.

OBSTACLE for rows 9, 10, 11, 13, 53 (the exact step where the method stops): step 2 needs an anchor face, and propagation needs
anchor faces on the forced tiles. Every face of row 10 and row 11, and every non-anchor face of rows 9, 13 and 53, has a
face-capable edge (90°; for row 53 70.53° or 109.47°). Across such a face a neighbour's face may reach over the edge and stop
anywhere: its contact with S is a partial face contact with continuous parameters (a shift along the edge line, and in the face
plane a shift and a turn), so the neighbours are not a finite list. What would finish them: a corona enumeration with sliding
contacts, i.e. for each face the exact set of positions, as intervals of the shift, allowed by the configurations along its edges
and by non-overlap with the forced tiles; not written. Rows 10 and 11 also keep the 29 Dec result (no tiling with all axes
parallel) and all rows the T3 result (no isohedral face-to-face tiling with trivial or mirror stabiliser).

PRIOR ART. Library and web checks of the T3 sections stand (tilings by these solids, or proofs that they do not tile: not found in
the sources checked). The anchor-face argument is the face-matching step of corona (Heesch-type) enumerations and of Delone's
method, here made exact; it is not claimed as new.

FILES. `scripts/t3_caps_forced.py`, `scripts/mq.py`; `results/t3_caps_forced.log`, `results/t3_caps_forced.json`. Run (compute host,
scripts/, 233 s): `python t3_caps_forced.py ../results`.

With Claude (Anthropic).

## ROW 9 BY COLUMNS (30 Dec)

PURPOSE. Decide row 9 (cube, three caps, C3v, #49; Dehn invariant zero), left OPEN by the forced-neighbour section above, by
reducing to the column of tiles that its two triangles force. Exact arithmetic throughout (Q(√2)); floats only propose
interior points, which are then checked exactly.

**VERDICT: row 9 DOES NOT FILL SPACE (proved; any number of orbits, mirror copies allowed).**

THE SOLID. S = Q + K with Q = [-1,1]³ (edge e = 2) and K the triangle with corners (√2/3)(-2,1,1), (√2/3)(1,1,-2), (√2/3)(1,-2,1):
side 2 = e, in the plane x+y+z = 0, sides along face diagonals of the cube. 15 corners, 24 edges, 11 faces: triangles 9 (on
x+y+z = 3) and 3 (on x+y+z = -3), hexagons 10, 5, 4 (normals x, y, z), squares 0, 6, 8 (normals -x, -y, -z) and squares 1, 2, 7
(normals -(1,1,0)/√2 and its turns). All edges have length 2. Volume 14 + 12√2 (exact).

1. THE COLUMN. Across each triangle the only neighbour is the translate by t = (2,2,2) (section above), so every tile lies in a
column C = ∪_k (S + k t). Exactly (`results/t3_row9_columns.log`, step 1):
- consecutive tiles meet only in a neck: face 9 of S equals face 3 of S + t (the triangle K + (1,1,1)); S lies in the slab
  -3 ≤ x+y+z ≤ 3 and touches its two planes only in these triangles;
- the cross-section at height x+y+z = c (local height a = c mod 6 in [-3, 3]) is P_a + K, P_a the cube's slice: a point at
  a = ±3, a triangle like K for 1 ≤ a ≤ 3, a hexagon for |a| ≤ 1, a triangle like -K for -3 ≤ a ≤ -1. So the column is a
  chain of beads pinched to the triangle K at every neck; every section is a hexagon or triangle with sides along the three
  directions of K;
- C is NOT convex: at each of the three neck edges the column's angle is 125.26° + 144.74° = 270°, a 90° groove outside
  (outer faces 10 of S and 7 of S + t, normals perpendicular; likewise 4/1 and 5/2); an exact witness pair of corners of S and
  S + t has its midpoint outside C;
- no lateral face is parallel to the axis (every face normal has a non-zero component along (1,1,1)): the column's side is a
  saw-tooth of tilted faces, not a prism.

2. NEIGHBOURS ACROSS THE SQUARES 1, 2, 7 ARE FORCED (new step; `scripts/t3_row9_columns.py`, step 2).
A square 1, 2, 7 has edge angles 135, 90, 135, 144.74; only the 90° class is face-capable (it alone occurs in "face + 2 × 90").
LEMMA (semi-anchor). Let f be such a square, E1, E2 its 135° edges (opposite), E3 its 144.74° edge. Then f is covered from the
other side by exactly one face, a square of side 2 lying exactly on f.
Proof. (a) At a generic point of an open E1, E2 or E3 no face of another tile has the point in its relative interior (that edge
would lie inside a face: 180° = 135° + 45° or 144.74° + 35.26°, and 90° is the smallest angle). So the faces covering f near such
a point have an edge on that line and lie on the side of f. (b) At the corner c = E1 ∩ E3 the covering faces stay in the
quadrant of f (a face reaching outside would put points of open E1 or E3 into its relative interior), so their corners at c add
to 90°: one face has a 90° corner at c with its sides along E1 and E3. (c) The triangles are anchor faces: they cannot meet f
(step A1 above; also they have no 90° corner). Each hexagon's sides at a 90° corner have length 2 and end at a 135° corner
(exact): placed at c, it reaches the line of E2 and then contains points of open E2 in its interior, which (a) forbids. So the
face at c is a square of side 2 (all squares of S have side 2) with sides along E1 and E3: it is f.
CANDIDATES. Every isometry (proper or improper) putting one of the six squares of a copy of S exactly on f, outward normals
opposite: 48 per face. Kept if along the 144.74° edge the copy has 90° (125.26° + 144.74° are already there, from the column),
along the other edges the two angles occur together in a configuration, and the copy shares no interior point with S ± t,
S ± 2t: 3 survive per face. One is the aligned copy of -S (its square 1 on f, axis reversed); two are tilted improper copies (a
cube square on f, axis turned to (-√2, 0, -1) or its mirror, i.e. columns crossing at an angle).
COLUMNS CANNOT CROSS. The column rule holds at every tile, so a tilted neighbour Y brings its whole column Y + k g(t). For all six
tilted candidates the tile Y + g(t) shares an exact interior point with S - t (step 3a). They are removed. Across each square
1, 2, 7 the neighbour is therefore forced: the aligned copy of -S. Consequence: all columns of a tiling would be parallel, and
the columns would alternate between C and -C across the squares.

3. THE FORCED PATCH. Rules for faces 3, 9 (column) and 1, 2, 7 (step 2) applied from S outward give, exactly, the tiles
S + Mz (z in Z³, z₁+z₂+z₃ ≡ 0 mod 3) and -S + Mz (sum ≡ 1), with Mz = 2z + √2 (z - ((z₁+z₂+z₃)/3)(1,1,1)): every forced tile
with centre within 10 is one of these, and every one of these with |Mz| < 10 is forced (116 tiles; 327 forced tiles within
radius 14 generated).

4. THE HOLE (the obstruction). The sites with sum ≡ 2 carry no forced tile. For z₀ = (-1, 0, 0) the cube H = Q + Mz₀,
Mz₀ = (-2 - 2√2/3, √2/3, √2/3), is enclosed: each of its six faces lies inside a face of a forced tile (S + M(0,0,0), -S + M(-2,0,0),
S + M(-1,1,0), -S + M(-1,-1,0), S + M(-1,0,1), -S + M(-1,0,-1)) lying on the far side of that face (exact containment of the four
corners; exact side test of all tile corners). A tile Z meeting the interior of H cannot leave H: crossing a face of H at a point
of its relative interior would overlap the forced tile behind that face. So Z ⊂ H, impossible since vol S = 14 + 12√2 > 8 = vol H.
No tile covers the interior of H: S does not tile space. ∎
(The argument uses only: the edge lemma and configurations of the T3 sections, the column rule, the semi-anchor lemma, the exact
candidate and clash checks, and the exact enclosure. No assumption on orbits, chirality or face-to-face contact elsewhere.)

5. CONTROLS (all pass).
- The forced arrangement is consistent: S, -S and the cube TOGETHER tile space (the "near-tiling": S + Mz, -S + Mz, Q + Mz by
  z₁+z₂+z₃ mod 3), checked exactly: volume 2(14 + 12√2) + 8 = 36 + 24√2 = 3 det M per period cell of M{sum ≡ 0 mod 3}, and each of
  the three representative tiles is separated from every tile within centre distance 12 by an exact plane (948 pairs; 12 exceeds
  twice the diameter). So the rules of step 2 do not over-constrain: the forced neighbours are those of a genuine tiling, and
  the only failure is that a hole of exactly one cube is left at every third site. (This near-tiling is the Minkowski-sum
  pattern of the cube lattice with the tiling of the plane by K and -K.)
- The cube (the three-cap at cap size zero, Q + 0·K; its column, cubes along a body diagonal, tiles space): every edge 90°,
  every class face-capable, no anchor and no semi-anchor face: the method forces nothing and does not exclude it.
- Row 8 (fills space in no arrangement, 29 Dec, by the length balance): excluded by the same face step (no neighbour across its
  anchor faces), as before.

ANSWERS TO THE THREE QUESTIONS. (1) C is a non-convex, infinite chain of beads with triangular necks K and 90° grooves; its
side is a saw-tooth of faces tilted to the axis. (2) Columns must be parallel: a column at an angle across a square 1, 2, 7
meets the column of S (exact point); parallel columns are forced to alternate C, -C with fixed relative slides (no free slide is
left: the square contact is rigid). (3) Columns of C do not fill space: the forced parallel arrangement leaves an enclosed cube
hole (step 4).

PRIOR ART. The face-matching and enclosed-cavity steps are those of corona (Heesch-type) enumerations and of Delone's method,
made exact here; not claimed as new. The near-tiling by S, -S and cubes is a Minkowski-sum (mixed-subdivision) pattern, not
claimed as new. A tiling by this solid, or a proof that it does not tile: not found in the sources checked for the T3 sections.

FILES. `scripts/t3_row9_columns.py` (reuses `scripts/t3_caps_forced.py`, `scripts/mq.py`); `results/t3_row9_columns.log`,
`results/t3_row9_columns.json`. Run (compute host, scripts/, 27 s, 33 PASS, 0 FAIL): `python t3_row9_columns.py ../results all`.

FINAL: row 9 DOES NOT FILL SPACE — conditional on the edge lemma and the exact configuration list of the T3 sections (reused, not
re-derived here) and on the exact checks of `results/t3_row9_columns.log` (FINAL ok). Row 9 thus joins row 12 as excluded; rows
10, 11, 13, 53 stay OPEN as stated above.

> Superseded for rows 13 and 53 (30 Dec, later): both DO NOT FILL SPACE, see "ROWS 13, 53 (AND 10, 11) BY FORCED PATCHES (30 Dec)" below. Rows 10, 11 stay OPEN.
> Superseded for rows 10, 11 (30 Dec, later): row 11 DOES NOT FILL SPACE; row 10 stays OPEN, narrowed; see "ROWS 10, 11: THE PRISM CAPS (30 Dec)" below.

With Claude (Anthropic).

## ROWS 13, 53 (AND 10, 11) BY FORCED PATCHES (30 Dec)

> Superseded for rows 10, 11 (30 Dec, later): row 11 DOES NOT FILL SPACE; row 10 stays OPEN, narrowed; see "ROWS 10, 11: THE PRISM CAPS (30 Dec)" below.

PURPOSE. Try the row 9 steps (forced neighbours, a new face lemma, propagation, an obstruction) on the cap leads still open after
"ROW 9 BY COLUMNS": rows 13 and 53, then 10 and 11. Exact arithmetic decides everything (mq.py numbers; sympy for the recheck);
floats only propose interior points and pre-select pairs of edges or faces to test (a pre-selection can skip a test, never cause
an exclusion).

**VERDICTS.**
| row | solid | verdict |
|---|---|---|
| 13 | cube, three caps, C2v, 14/24/12 | **DOES NOT FILL SPACE, PROVED** (any number of orbits, mirror copies allowed): no tile can lie at corner 0 of face 7 |
| 53 | truncated tetrahedron, four caps, C3v, 18/30/14 | **DOES NOT FILL SPACE, PROVED** (same scope): the neighbour across anchor square 2 and the neighbour at corner 0 of face 0 cannot both exist; all 3 × 2 choices checked |
| 10 | cube, three caps, C2v, prism over the hexagon 2,1,1,1,1,1 | OPEN, at step (a): nothing is forced (below) |
| 11 | cube, three caps, C2v, prism over an equilateral heptagon | OPEN, at step (a): nothing is forced (below) |

METHOD (`scripts/t3_rows_forced.py`; reuses `t3_caps_forced.py` and `mq.py`).
1. Edge lemma and configuration lists of the T3 sections, reused: at a generic point of an edge line of a tiling the angles there
   sum to 360°, or to 180° beside the face of another tile; a class is FACE-CAPABLE if it occurs in a 180° configuration.
2. Anchor faces (no face-capable edge), steps (A1), (A2) of "CAPS 9-13, 53 BY FORCED NEIGHBOURS", reused: across an anchor face
   lies exactly one face of one neighbour, from a finite exact list.
3. CORNER LEMMA (new; it contains the row 9 semi-anchor lemma, which used it at the corners of squares 1, 2, 7). Let c be a corner
   of a face f of S, of angle α, at which neither edge E1, E2 of f is face-capable, and suppose every face of S that can touch f has
   all its corners ≥ α. Then exactly one face of another tile touches f near c; it has a corner at c of angle α with its two sides
   along E1 and E2.
   Proof. (a) At a generic point of open E1 or E2 no face of another tile has that point in its relative interior (the edge would
   lie inside a face; its class is in no 180° configuration). (b) A touching face containing c in its relative interior, or in the
   relative interior of one of its sides, would contain points of open E1 or E2 in its relative interior: the open half-disc it
   has at c meets the wedge of f (α < 180°) only if one of the rays E1, E2 enters it. So c is a corner of every touching face that
   contains it; such a corner cannot cross the ray E1 or E2 (its interior would contain points of open E1 or E2), so these corners
   lie in the wedge of f and, since the touching faces cover f near c, they fill it with disjoint interiors. Each is ≥ α: there is
   exactly one, of angle α, filling the wedge. (c) An anchor face of another tile touching f contains f (A1); this is excluded
   exactly where f is wider or larger than every anchor face. ∎
   The neighbour at c is then one of finitely many rigid placements: a touchable face of a copy, a corner of it of angle α, its two
   sides on the rays E1, E2 (two ways), outward normals opposite, proper or improper. All are enumerated exactly.
4. CONTACT CHECK (exact) for two tiles with disjoint interiors: (i) an edge of one lying in a face plane of the other and meeting the
   open face must be face-capable; (ii) collinear edges sharing a segment must occur together in one configuration (360°, or 180°
   with a face). Every candidate is filtered by overlap (exact interior point) and the contact check with S.
5. FIRST CORONA. In a tiling, S has one neighbour from each obligation's list (anchor faces, and corners where the corner lemma
   applies), and these neighbours are pairwise compatible (no exact common interior point, contact check passed; one tile may serve
   two obligations). All joint choices are searched exhaustively; if none exists, S lies in no tiling. The smallest unsatisfiable set
   of obligations is printed with the exact reason for each pair, and every pair is confirmed again by an independent recheck
   (sympy, separate code: dihedral angles recomputed from face normals, collinear overlap, a sample point strictly inside a face, or
   the interior point re-tested against both tiles).
6. Where the first corona is consistent (the controls): exhaustive search (D) of a patch in which every tile within the radius
   meets every obligation.
Steps (b) propagation and (c) a hole were not needed: for rows 13 and 53 the obstruction appears already in the first corona, as
forced overlaps and contact failures. Step (a) was done with the corner lemma; the earlier forced patches (45 tiles for row 13; 33
tiles for row 53) used anchor faces only, which is why they were consistent.

ROW 13 DOES NOT FILL SPACE (log `results/t3_rows_forced-13-row.log`, recheck `-13-recheck.log`). S = Q + K, Q = [-1,1]³ (e = 2),
a = √6/3. Face 7 is the square z = 1 + a, -1 ≤ x ≤ 1, -1 + a ≤ y ≤ 1 + a; its edges x = ±1 have angle 129.23°, its edge y = 1 + a
90°, its edge y = -1 + a 135° (shared with the trapezoid face 4, an anchor). Only 90° is face-capable (configurations 90 + 135 +
135, 90 + 129.23 + 140.77, 2 × 116.57 + 126.87, 4 × 90, face + 2 × 90).
- Corner c = (1, -1 + a, 1 + a) of face 7 has edges 129.23° and 135°: the corner lemma applies (the touchable faces are the six
  rectangles 0, 1, 2, 7, 8, 11, all corners 90°; the rhombi and trapezoids are anchors narrower than face 7). 48 placements, 2
  distinct survivors, both mirror copies with their square face 0 exactly on face 7: x ↦ (-y, z, x) + (-√6/6, √6/2, 3 + a) and
  x ↦ (z, y, x) + (√6/6, √6/2, 3 + a).
- Across anchor face 4 the neighbour is forced (unique; previous section): X4 = S + (0, -2, 2). X4 has 129.23° edges on the
  vertical lines x = ±1, y = -1 + a, for 1 + a ≤ z ≤ 3 + a (images of the edges x = ±1 of face 8).
- Each survivor has a 135° edge on one of these two lines, 1 + a ≤ z ≤ 5 + a. The common segment carries 129.23° and 135°, which
  are in no configuration (135° occurs only in 90 + 135 + 135, 129.23° only in 90 + 129.23 + 140.77). So no tile can lie at
  corner c of face 7 beside X4: S tiles nothing. ∎ (Independent recheck: both pairs CONFIRMED.)

ROW 53 DOES NOT FILL SPACE (log `results/t3_rows_forced-53-row.log`, recheck `-53-recheck.log`; all coordinates rational).
S = P + K, P the truncated tetrahedron (permutations of (3,1,1), even number of minus signs; e = 2√2). Face-capable: 70.53° and
109.47° (the only 180° configuration is face + 70.53 + 109.47).
- Face 0 is a trapezoid (sides 2e, e, e, e; normal ∝ (-5, 1, 1)); its long side has 141.06°, its legs 125.26°, its short side
  109.47°. Its base corner 0 (60°) has edges 141.06° and 125.26°: the corner lemma applies (touchable faces: triangles of side e
  and 2e, trapezoids, hexagons, all corners ≥ 60°; the anchor squares are narrower). 36 placements, 2 distinct survivors: a proper
  copy with a unit triangle (face 5) at the corner, translation (-70/9, -10/9, 20/9); or a mirror copy with its big triangle
  (face 12, side 2e) covering face 0 and overhanging its short side, translation (-64/9, 2/9, 2/9).
- Across anchor square 2: the 3 candidates of the previous section, all mirror copies with translation (-16/3, -16/3, 8/3).
- All 6 pairs are incompatible: 4 share an exact interior point (e.g. candidate 0 of square 2 and the big-triangle copy:
  (-16/3, -4/3, 5/3)); in the other 2 a 141.06° edge, resp. a 125.26° edge, of the square-2 neighbour lies in the plane of a
  hexagon of the big-triangle copy and crosses its interior (e.g. the edge (-8, -2, 4)-(-4, -2, 0) runs from a corner of that
  hexagon into it: its direction (1, 0, -1) = (1/3)(4, 1, 1) + (1/3)(-1, -1, -4), the hexagon's sides there having directions (4, 1, 1) and
  (-1, -1, -4)).
  So S has no compatible pair of neighbours there: S tiles nothing. ∎ (Independent recheck: all 6 pairs CONFIRMED.)
- The earlier exhaustive anchor-only search (27 joint choices, consistent 33-tile patch) is not contradicted: it did not use the
  corner obligations.

ROWS 10 AND 11 STAY OPEN (logs `-10-row.log`, `-11-row.log`). Both are right prisms (cube rows with K in a face plane). They have no
anchor face (every face has a 90° edge) and no corner at which both edges are non-face-capable: their non-face-capable edges are the
lateral edges at the polygon's non-right angles (row 10: 120°, 150°; row 11: 105°, 135°, 165°), parallel to the axis, never two at
one corner of a face (row 10 faces 5, 6, 7 and row 11 faces 0, 1, 4, 5, 7 have two OPPOSITE such edges, the others at most one).
So steps (a) and (b) force nothing. The exact step where the method stops: across a lateral face, a neighbour's face has an edge on
the axis line E1 (and E2), but may slide along it; the neighbours form one-parameter families, and deciding them needs a corona
enumeration with sliding contacts (intervals of the slide allowed by the configurations and by non-overlap), not written. Known
partial results stand: no tiling with all axes parallel (29 Dec), no isohedral face-to-face tiling with trivial or mirror
stabiliser (T3).

CONTROLS (all pass).
- Truncated octahedron, rhombic dodecahedron (tile; every face an anchor): first corona consistent; exhaustive search within half a
  diameter finds consistent patches (15 and 13 tiles); nothing excluded (`-TO-row.log`, `-RD-row.log`).
- Elongated dodecahedron (tiles; positive control for the CORNER LEMMA, which applies at the 8 hexagon tips, angle 109.47°, edges
  120°): one candidate per tip, 2 per anchor rhombus; first corona consistent; consistent patch of 37 tiles (`-x-ED.log`).
- Row 50 (fills space; not face to face): no anchor face and no corner lemma, nothing forced, not excluded (`-50-row.log`). Its
  known tiling (section "Row 50 fills space", index 60) passes the overlap and contact checks for all 132 pairs of nearby tiles,
  among them 96 partial face contacts; density check 6 vol S = |det| of the period lattice = 960 (`-x-tiling50.log`). So the contact
  check accepts a genuine non-face-to-face tiling.
- Row 8 (fills space in no arrangement): excluded (anchor face 3 has no candidate) (`-8-row.log`). Row 12: excluded (anchor face 11)
  (`-12-row.log`).
- Row 9 (does not fill space, previous section): also excluded by the first corona, smallest unsatisfiable set: triangle 3 and the
  corner neighbours of faces 0, 1, 2 (`-9-row.log`). A second, local proof, consistent with "ROW 9 BY COLUMNS".
- Note (RECHECK): the first version of the independent recheck did not confirm the two row 53 contact pairs; its point-in-face test
  ignored that a mirror image reverses the order of a face's corners. Fixed (orientation taken from the face itself); all pairs then
  confirmed. The main check was not affected (it takes the orientation from each polygon).

PRIOR ART. The corner step is the face-matching step of corona (Heesch-type) enumerations and of Delone's method, made exact; not
claimed as new. Tilings by these solids, or proofs that they do not tile: not found in the sources checked for the T3 sections.

FILES. `scripts/t3_rows_forced.py`; `results/t3_rows_forced-{13,53,8,9,10,11,12,50,TO,RD}-row.log`,
`results/t3_rows_forced-{13,53}-recheck.log`, `results/t3_rows_forced-x-ED.log`, `results/t3_rows_forced-x-tiling50.log` (all FINAL ok).
Run (compute host, scripts/, each call under 110 s): `python t3_rows_forced.py ../results row R` for R in 13 53 8 9 10 11 12 50;
`python t3_rows_forced.py ../results recheck R` for R in 13 53; `RAD=1/2 python t3_rows_forced.py ../results row TO` (and RD);
`RAD=1/2 python t3_rows_forced.py ../results ED x`; `python t3_rows_forced.py ../results tiling50 x`.

FINAL: rows 13 and 53 DO NOT FILL SPACE — conditional on the edge lemma and the exact configuration lists of the T3 sections, the
anchor steps (A1), (A2) of "CAPS 9-13, 53 BY FORCED NEIGHBOURS" (reused, not re-derived here), the corner lemma above, and the exact
checks of the logs listed (all FINAL ok, every pair of both certificates confirmed by the independent recheck). Rows 10 and 11 stay
OPEN (nothing is forced: no anchor face, no corner with two non-face-capable edges; sliding contacts not enumerated).

With Claude (Anthropic).

## ROWS 10, 11: THE PRISM CAPS (30 Dec)

PURPOSE. Decide caps.json rows 10 and 11, the cube with three caps in a mirror plane perpendicular to a 4-fold axis. Both are right
prisms of height e (cube Q plus a flat triangle K in the plane z = 0: (square + K) × [-e/2, e/2]), both Dehn zero, and the forced-neighbour
and forced-patch methods force nothing for them (sections above). Script `scripts/prism_caps.py` (exact: sympy algebraic numbers, zero iff
the minimal polynomial is x); log `results/prism_caps.log`, `results/prism_caps.json`; compute host, under 110 s, 39 PASS, 0 FAIL, FINAL ok.

**VERDICTS.**
| row | solid | verdict |
|---|---|---|
| 10 | cube, three caps, C2v: right prism over the hexagon 2,1,1,1,1,1 / 90,90,150,120,120,150 (K corner on the 4-fold axis) | **OPEN, narrowed.** The hexagon does not tile the plane (Reinhardt, checked exactly, and a local proof), so no tiling has all axes parallel. Proved: in any tiling, almost every point (density 1) of every 150° edge has a copy with a PERPENDICULAR axis in its edge configuration; tilings in which these do not occur are excluded |
| 11 | cube, three caps, C2v: right prism over the equilateral heptagon (K corner on a 2-fold axis) | **DOES NOT FILL SPACE, PROVED** (any number of orbits, any orientations, mirror copies allowed): a length count in a large ball (below) |

THE BASES (exact; cube [-1,1]³, e = 2; corners of each prism = caps.json corners_float, V/E/F = 12/18/8 and 14/21/9).
- Row 10: K has a corner (2√3/3, 0) on the 4-fold axis x (through the centre of the face x = 1). Base hexagon, counter-clockwise:
  (-1-√3/3, -2) 90°, (1-√3/3, -2) 150°, (1+2√3/3, -1) 120°, (1+2√3/3, 1) 120°, (1-√3/3, 2) 150°, (-1-√3/3, 2) 90°; sides e, e, e, e, e, 2e
  (the 2e side joins the two right angles; it is a square side merged with the triangle side parallel to it). It is a rectangle e × 2e
  plus half a regular hexagon of side e. Opposite sides: one parallel pair (2e and e), two non-parallel pairs of equal length.
- Row 11: K has a corner (√6/3, √6/3) on the 2-fold axis x = y (towards the midpoint of an edge of the cube). Base heptagon, all sides e,
  angles in cyclic order 135, 135, 105, 165, 90, 165, 105 (the 90° corner (1+√6/3, 1+√6/3) on the diagonal). No side of K is parallel to a
  side of the square, so nothing merges.
- Every angle is proved exactly (the next side is the previous one turned by the exterior angle). Note: caps.json "hows" reads "one corner
  on a 2-fold axis" for both rows; that is the 2-fold axis of the kept group C2v. For row 10 it is the cube's 4-fold axis
  (corners_point_at: "square centre"), for row 11 a 2-fold axis of the cube ("edge midpoint").

CONFIGURATIONS (exact; all angles are whole degrees). Dihedral angles: 90° at the base edges and at the lateral edges over right angles,
the polygon's angles at the other lateral edges.
- Row 10: 360 = 4×90 = 3×120 = 90+120+150; 180 = face + 2×90. Row 11: 360 = 4×90 = 90+105+165 = 90+135+135; 180 = face + 2×90.
- So only 90° is face-capable. Every non-right edge is a lateral edge, and at a generic point of it there are exactly three tiles, each with
  an edge along the line: two non-right lateral edges (their tiles have axes parallel to the line) and, except in 3×120, one 90° edge.
  That 90° edge is either a lateral edge (PARALLEL partner) or a base edge of a tile whose axis is perpendicular to the line
  (PERPENDICULAR partner, W).

THE PLANE.
- Row 10 hexagon: Reinhardt's types 1-3 (Reinhardt 1918; complete for convex hexagons by Bollobás 1963), all 12 labellings, Grünbaum-
  Shephard labelling, exact: none. Independent of labelling: no pair of opposite sides is both parallel and equal (type 1), and no three
  alternate angles are 120° (type 3; the alternate triples are 90, 120, 150). Controls: the regular hexagon satisfies types 1, 2, 3; a
  centrally symmetric hexagon satisfies type 1. Second, local proof: in a tiling of the plane, each tile has two 150° corners, each at a
  vertex 90+120+150; the two 120° and two 90° corners per tile are then all used there (counting), so no corner lies inside another
  tile's side. Across the 2e side, the neighbour at a right-angle end has a 120° or 150° corner there, and every side at such a corner is
  e, so it has a corner at the midpoint of the 2e side, a point inside a side: contradiction. So the hexagon tiles nothing.
- Row 11 heptagon: no convex polygon with 7 or more sides tiles the plane (Niven 1978, Amer. Math. Monthly 85, 785-792; the classical
  statement goes back to Reinhardt 1918). The count below, done in the plane, gives it again for this heptagon.
- So in both rows a tiling with all axes parallel is impossible (a plane across the axes would be tiled by the base). The question is
  tilings with axes in several directions.

LEMMA W (exact chord check). Let a non-right lateral edge L of a tile T lie on a line l, and let W be a perpendicular partner at a generic
point p of L. W's two faces at l lie on the two half-planes it shares with the other two tiles; one of them is W's base face B_W (a copy of
the base, with a side s along l covering p). Say it lies on the half-plane h shared with a tile T' whose face F on h is a lateral face of
width d, with far lateral edge M at distance d from l. Chord check (script, all sides s of the base, exact): at distance d = e from l, the
chord of the base covers the whole of s, and e is less than the width. So the point of M at the height of p lies in the relative interior
of B_W, and M must be face-capable: **M is a 90° edge, and at that height M lies in the configuration face + 90 + 90.** The faces with a 90°
far edge are: row 10 only the face from a 150° edge to a 90° edge; row 11 only the face from a 165° edge to the 90° edge (both of width e).
So W occurs only at 90+120+150 (row 10) and 90+105+165 (row 11), with B_W against the 150° (165°) tile's face towards its right angle.

ROW 11 DOES NOT FILL SPACE (proof). In a ball of radius ρ with N tiles, boundary effects are O(ρ²) and N grows like ρ³. Per tile, lateral
lengths in units of e: 90°: 1, 105°: 2, 135°: 2, 165°: 2.
- Each line 90+135+135 carries two 135° edges and a 90°, which by Lemma W is a lateral 90° edge (a perpendicular partner would need a
  face with far edge 90° at a 135° corner; there is none). Length of such lines: N (= 2N/2), so they use N of lateral 90° edge.
- Each line 90+105+165 carries one 105° edge: total length 2N = u + λ_W, u with a parallel partner (using lateral 90° edge), λ_W with W.
- By Lemma W, each W point forces the point at the same height of the 165° tile's own lateral 90° edge into face + 90 + 90. A tile has two
  165° edges, both linked to its single 90° edge, so these forced points have length at least λ_W / 2.
- A point of a lateral 90° edge has one configuration, so N + u + λ_W/2 ≤ N + O(ρ²) (the supply). Hence u + λ_W = O(ρ²), but u + λ_W = 2N.
  Contradiction for large ρ. ∎ (Any orientations and mirror copies; no periodicity assumed.)

ROW 10, NARROWED (proof of the reduction; not a decision). Per tile: lateral 90°: 2, 120°: 2, 150°: 2.
- Every 150° point lies on a line 90+120+150 (one 150° per line): λ_P + λ_W = 2N (parallel partner, perpendicular partner). Such lines use
  2N of 120° edge, all of it: 3×120 has density 0.
- Lemma W: each W point forces the point at the same height of the 150° tile's own lateral 90° edge (the one at the end of its face of width
  e) into face + 90 + 90. The two 150° edges of a tile are linked to different 90° edges: forced length ≥ λ_W, injectively.
- LONG-FACE LEMMA. At a parallel-type point, the partner T has its 90° lateral edge on l, and its 2e × e face (over the 2e side) lies on a
  half-plane shared with the 120° or 150° tile. That tile's face there has width e (every side at a 120° or 150° corner is e), so its far
  edge crosses the interior of T's 2e face and must be 90°: it is the 150° tile Y, and Y's 90° edge at that height is in face + 90 + 90,
  although Y's 150° edge at that height has a parallel partner (not W). These points are disjoint from the forced ones and have length ≥ λ_P.
- Supply: λ_P + λ_W + λ_P ≤ 2N + O(ρ²), so λ_P = O(ρ²). **In any tiling, density-almost every 150° and 120° edge point has a perpendicular
  partner** whose base face covers the 150° tile's face towards its right angle, and 3×120 has density 0.
- What is not done (the exact gap): excluding (or building) a tiling in which density-almost every 150° line has a perpendicular partner.
  The local arrangement is consistent as far as followed by hand: the tile T° with the 120° edge then has its face over the side 120-150
  against T*'s face (collinear far edges 120 and 150), and its face over the side 120-120 against W's lateral face (W's thickness e equals
  that width), and its other 120° edge again carries the same W as a perpendicular partner. A finite exact case analysis of the positions
  of B_W along l (which side s of the hexagon lies on l, and the slide of s against T*'s edge), continued to T*'s 2e face, is what would
  settle it; not written.


ROW 10: THE CASE ANALYSIS (30 Dec, later; checks [7] of `prism_caps.log`). Followed as far as it stays exact; **no verdict reached.**
- (R1) EXACT TIGHTNESS. If row 10 tiles space, it has a tiling in which the density-0 sets above are EMPTY (at generic points): take a
  translation-invariant probability measure on the closure of the translates of a tiling (compact; Krylov-Bogolyubov). Every tiling
  there obeys the same count, λ_P(ball of radius ρ) ≤ Cρ², so the expected λ_P in a unit cube is at most C'/ρ for every ρ, hence 0,
  and almost every tiling in the support has no parallel-type point; likewise no 3×120. Configurations are constant on open pieces of
  edge, so "length 0" means "none". In such a tiling, at every generic height: (E1) every 150° and 120° point has a perpendicular
  partner W; (E2) every lateral 90° point lies in face + 90 + 90, the face being the base face of its own 150° edge's partner; (E3)
  every BC and FA face (from a 150° edge to a 90° edge) is covered by base faces of perpendicular copies; (E4) every CD and EF face
  (from a 150° to a 120° edge) lies against a CD or EF face of a parallel copy, far edges collinear (120 with 150); (E5) every DE
  face (between the 120° edges) is covered by a lateral face of the partner W.
- (R2) CORNER LEMMA (pointwise). Let s be the side of B_W on the 150° edge line l of T*. A corner of B_W of angle θ at an inner point of
  T*'s edge is a right angle: just beyond it, the copy beside T*'s face on l has a face in the same plane whose corner there is at most
  180 − θ (it must miss B_W), and every face angle of the prism is at least 90 (local finiteness gives that copy).
- (R3) s is the side AB (2e) or DE (e): if it is BC or FA, W's face over s (lying on the 120° copy's DE face) breaks E3; if CD or EF,
  it breaks E4.
- (R4) ONE PARTNER per 150° edge: s = DE has 120° corners, so by R2 its range equals T*'s edge; if s = AB ends inside T*'s edge, the next
  partner is again an AB copy sitting on it, and W's FA face would lie on that copy's lateral face (breaks E3).
- (R5) s = DE: W, the 120° copy T° (its DE face exactly on W's DE face) and T* have the same height range; the y-copies U, U' at W's two
  120° edges have exactly W's thickness range; W's far side AB lies at 1 + √3/2 from l and the copies under W's sides BC and FA are
  z-copies Z, Z' (E3). At W's far right-angle edge (B, on Z's top face) the third copy G is: not a y-copy (E2 would need Z's top face
  to reach 1 + √3/2 + 1, it reaches at most 1 + √3); not a z-copy with its DE face on W's AB face (then the 150° copy Q at G's 120°
  edge overlaps T*: the point (9/10, 1) is inside both bases and the height ranges overlap by at least e/2). Left open: G a z-copy
  with its AB face on W's AB face, or an x-copy (base face on W's AB face).
- (R6) At T*'s right-angle edge M the third copy V is never a z-copy (E2 would force W to have vertical sides at distances 0 and 2e
  from l, i.e. s = BC or FA, against R3); it is an x- or y-copy.
- Not done (the exact gap, narrower than before): the branches left after R1-R6. These are s = AB (W's AB face carries one or two
  stacked DE faces; slides of the stacked copies within W's range), and for s = DE the two branches for G and the corresponding ones
  for V at T*'s right-angle edges. Each branch is a finite list of placements with one or two continuous slides. Whether they close
  needs a program that enumerates placements with sliding contacts (intervals of the slides), as the T3 sections named; not written.
THE GENERAL QUESTION (can a right prism over a convex polygon that does not tile the plane fill space?). Not settled in general here; row
11 shows it cannot for its heptagon, by the edge lemma alone, and row 10 is the case left. Sources: the local sources (Goldberg 1976-1982,
Mann 2015, Mann-McLoud-Von Derau 2018) contain no such statement. Web, 2 searches: Greenfeld-Lev (cited in arXiv 1602.08854) show that
a cylinder I × Σ tiles by TRANSLATIONS iff Σ does; this does not cover copies turned to other axes, which is exactly the case here. A
statement for congruent copies in any orientation: not found in the sources checked. The counting is the length balance of 29 Dec
("Tiling tests of the cap leads"), refined by the direction of the partner edge and Lemma W; not claimed as a new method.

CONTROLS (all pass, exact).
- Cube (square base, all 90°): no non-right class, so nothing is excluded; columns of the square lattice tile.
- Regular hexagonal prism (height e): Reinhardt type 3; lattice t_k = v_k + v_(k+1) with |det| = area; at 120° only 3×120 (no 90° needed),
  so the count accepts it.
- Regular pentagonal prism: 108° is in no configuration (360 or 180), so it fills space in no arrangement (excluded, as it must be).
- Positive control for the count with 90° partners: the prism over the centrally symmetric hexagon (1,0), (3,0), (3,2), (2,3), (0,3), (0,1)
  (angles 135, 90, 135, 135, 90, 135; tiles by translations, |det| = area = 8): the 135° lines need 2 of lateral 90° per tile, the supply
  is 2: accepted.

FILES. `scripts/prism_caps.py`; `results/prism_caps.log`, `results/prism_caps.json`. Run (compute host, scripts/, under 110 s):
`python prism_caps.py ../results`.

FINAL: row 11 DOES NOT FILL SPACE, conditional on the edge lemma of the T3 sections, the exact configuration list and angles above, Lemma W
with its exact chord check, and the length count (all checks of `prism_caps.log` PASS, FINAL ok). Row 10 stays OPEN: its hexagon does not
tile the plane (Reinhardt-Bollobás, checked exactly, and the local proof), so tilings with all axes parallel are excluded, and in any tiling
density-almost every 150° edge point has a perpendicular partner; the case analysis (R1-R6, "Row 10: the case analysis") makes this exact and closes some branches, but tilings of that kind are neither excluded nor found.

With Claude (Anthropic).
