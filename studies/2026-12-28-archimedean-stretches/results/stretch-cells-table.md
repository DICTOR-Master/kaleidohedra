## Cells of the direction sphere, all 18 solids

| solid | face planes (great circles) | cells: vertices, arcs, open | up to symmetry: vertices, arcs, open | face-count types | cells holding the axes (order: cell) | not equal-edged (orbits) | regular-faced members |
|---|---|---|---|---|---|---|---|
| tetrahedron | 4 | 12, 24, 14 | 1, 1, 2 | 4 | 3-fold: open, 2-fold: open | 1 | 3-fold axis |
| cube | 3 | 6, 12, 8 | 1, 1, 1 | 3 | 4-fold: vertex, 3-fold: open, 2-fold: arc | 1 | none |
| octahedron | 4 | 12, 24, 14 | 1, 1, 2 | 4 | 4-fold: open, 3-fold: open, 2-fold: vertex | 1 | 4-fold axis |
| dodecahedron | 6 | 30, 60, 32 | 1, 1, 2 | 4 | 5-fold: open, 3-fold: open, 2-fold: vertex | 1 | none |
| icosahedron | 10 | 90, 180, 92 | 2, 2, 3 | 7 | 5-fold: open, 3-fold: open, 2-fold: vertex | 1 | none |
| truncated tetrahedron | 4 | 12, 24, 14 | 1, 1, 2 | 4 | 3-fold: open, 2-fold: open | 1 | none |
| cuboctahedron | 7 | 18, 48, 32 | 2, 2, 2 | 6 | 4-fold: vertex, 3-fold: open, 2-fold: vertex | 1 | 3-fold axis |
| truncated cube | 7 | 18, 48, 32 | 2, 2, 2 | 6 | 4-fold: vertex, 3-fold: open, 2-fold: vertex | 2 | none |
| truncated octahedron | 7 | 18, 48, 32 | 2, 2, 2 | 5 | 4-fold: vertex, 3-fold: open, 2-fold: vertex | 1 | none |
| rhombicuboctahedron | 13 | 50, 144, 96 | 4, 5, 2 | 9 | 4-fold: vertex, 3-fold: vertex, 2-fold: vertex | 2 | none |
| truncated cuboctahedron | 13 | 50, 144, 96 | 4, 5, 2 | 8 | 4-fold: vertex, 3-fold: vertex, 2-fold: vertex | 2 | none |
| snub cube | 31 | 762, 1608, 848 | 22, 36, 22 | 22 | 4-fold: vertex, 3-fold: open, 2-fold: vertex | 3 | none |
| icosidodecahedron | 16 | 90, 240, 152 | 2, 3, 4 | 8 | 5-fold: open, 3-fold: open, 2-fold: vertex | 1 | 5-fold axis |
| truncated dodecahedron | 16 | 90, 240, 152 | 2, 3, 4 | 8 | 5-fold: open, 3-fold: open, 2-fold: vertex | 1 | none |
| truncated icosahedron | 16 | 90, 240, 152 | 2, 3, 4 | 6 | 5-fold: open, 3-fold: open, 2-fold: vertex | 1 | none |
| rhombicosidodecahedron | 31 | 242, 720, 480 | 6, 9, 4 | 15 | 5-fold: vertex, 3-fold: vertex, 2-fold: vertex | 1 | none |
| truncated icosidodecahedron | 31 | 242, 720, 480 | 6, 9, 4 | 10 | 5-fold: vertex, 3-fold: vertex, 2-fold: vertex | 1 | none |
| snub dodecahedron | 76 | 5550, 11160, 5612 | 55, 94, 57 | 38 | 5-fold: open, 3-fold: open, 2-fold: vertex | 3 | none |

Totals: 417 cell orbits (116 vertices, 180 arcs, 121 open); 167 face-count types summed over the solids; exact hull agrees with the sign rule in 417 of 417; axis rows of stretches.json recovered 52 of 52 (axes at a vertex: 28, on an arc: 1, in an open cell: 23); regular-faced members: 4; cell orbits that are not equal-edged: 25.

## Every cell orbit of the smaller solids and of the four Dehn-zero solids

**tetrahedron**

| cell | cells in orbit | kept faces | widened faces | belt parallelograms | edges 2e | V | E | F | axes |
|---|---|---|---|---|---|---|---|---|---|
| open | 8 | 4 triangles | - | 3 | 0 | 7 | 12 | 7 | 3-fold |
| open | 6 | 4 triangles | - | 4 | 0 | 8 | 14 | 8 | 2-fold |
| arc | 24 | 3 triangles | 1 x 3-gon to 5-gon | 2 | 0 | 7 | 11 | 6 | - |
| vertex | 12 | 2 triangles | 2 x 3-gon to 4-gon | 1 | 1 | 6 | 9 | 5 | - |

**cube**

| cell | cells in orbit | kept faces | widened faces | belt parallelograms | edges 2e | V | E | F | axes | zones | belts | space filling |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| open | 8 | 6 squares | - | 6 | 0 | 14 | 24 | 12 | 3-fold | 4 | 6 x 4 | tiles by translations (parallelohedron) |
| arc | 12 | 4 squares | 2 x 4-gon to 6-gon | 2 | 0 | 12 | 18 | 8 | 2-fold | 4 | 4 x 3, 6 x 1 | tiles by translations (parallelohedron) |
| vertex | 6 | 2 squares | 4 x 4-gon to 4-gon | 0 | 4 | 8 | 12 | 6 | 4-fold | 3 | 4 x 3 | tiles by translations (parallelohedron) |

**octahedron**

| cell | cells in orbit | kept faces | widened faces | belt parallelograms | edges 2e | V | E | F | axes |
|---|---|---|---|---|---|---|---|---|---|
| open | 6 | 8 triangles | - | 4 | 0 | 10 | 20 | 12 | 4-fold |
| open | 8 | 8 triangles | - | 6 | 0 | 12 | 24 | 14 | 3-fold |
| arc | 24 | 6 triangles | 2 x 3-gon to 5-gon | 2 | 0 | 10 | 18 | 10 | - |
| vertex | 12 | 4 triangles | 4 x 3-gon to 4-gon | 0 | 2 | 8 | 14 | 8 | 2-fold |

**dodecahedron**

| cell | cells in orbit | kept faces | widened faces | belt parallelograms | edges 2e | V | E | F | axes |
|---|---|---|---|---|---|---|---|---|---|
| open | 12 | 12 pentagons | - | 10 | 0 | 30 | 50 | 22 | 5-fold |
| open | 20 | 12 pentagons | - | 12 | 0 | 32 | 54 | 24 | 3-fold |
| arc | 60 | 10 pentagons | 2 x 5-gon to 7-gon | 6 | 0 | 28 | 44 | 18 | - |
| vertex | 30 | 8 pentagons | 4 x 5-gon to 6-gon | 2 | 2 | 24 | 36 | 14 | 2-fold |

**icosahedron**

| cell | cells in orbit | kept faces | widened faces | belt parallelograms | edges 2e | V | E | F | axes |
|---|---|---|---|---|---|---|---|---|---|
| open | 20 | 20 triangles | - | 6 | 0 | 18 | 42 | 26 | 3-fold |
| open | 60 | 20 triangles | - | 8 | 0 | 20 | 46 | 28 | - |
| open | 12 | 20 triangles | - | 10 | 0 | 22 | 50 | 30 | 5-fold |
| arc | 120 | 18 triangles | 2 x 3-gon to 5-gon | 4 | 0 | 18 | 40 | 24 | - |
| arc | 60 | 18 triangles | 2 x 3-gon to 5-gon | 6 | 0 | 20 | 44 | 26 | - |
| vertex | 60 | 16 triangles | 4 x 3-gon to 5-gon | 2 | 0 | 18 | 38 | 22 | - |
| vertex | 30 | 16 triangles | 4 x 3-gon to 4-gon | 2 | 2 | 16 | 36 | 22 | 2-fold |

**truncated tetrahedron**

| cell | cells in orbit | kept faces | widened faces | belt parallelograms | edges 2e | V | E | F | axes |
|---|---|---|---|---|---|---|---|---|---|
| open | 6 | 4 triangles, 4 hexagons | - | 8 | 0 | 20 | 34 | 16 | 2-fold |
| open | 8 | 4 triangles, 4 hexagons | - | 9 | 0 | 21 | 36 | 17 | 3-fold |
| arc | 24 | 3 triangles, 3 hexagons | 1 x 3-gon to 5-gon, 1 x 6-gon to 8-gon | 4 | 0 | 18 | 28 | 12 | - |
| vertex | 12 | 2 triangles, 2 hexagons | 2 x 3-gon to 4-gon, 2 x 6-gon to 6-gon | 1 | 3 | 14 | 21 | 9 | - |

**cuboctahedron**

| cell | cells in orbit | kept faces | widened faces | belt parallelograms | edges 2e | V | E | F | axes |
|---|---|---|---|---|---|---|---|---|---|
| open | 8 | 8 triangles, 6 squares | - | 6 | 0 | 18 | 36 | 20 | 3-fold |
| open | 24 | 8 triangles, 6 squares | - | 8 | 0 | 20 | 40 | 22 | - |
| arc | 24 | 8 triangles, 4 squares | 2 x 4-gon to 6-gon | 4 | 0 | 18 | 34 | 18 | - |
| arc | 24 | 6 triangles, 6 squares | 2 x 3-gon to 5-gon | 4 | 0 | 18 | 34 | 18 | - |
| vertex | 12 | 4 triangles, 4 squares | 4 x 3-gon to 4-gon, 2 x 4-gon to 4-gon | 0 | 4 | 14 | 26 | 14 | 2-fold |
| vertex | 6 | 8 triangles, 2 squares | 4 x 4-gon to 6-gon | 0 | 0 | 16 | 28 | 14 | 4-fold |

**truncated cube**

| cell | cells in orbit | kept faces | widened faces | belt parallelograms | edges 2e | V | E | F | axes |
|---|---|---|---|---|---|---|---|---|---|
| open | 8 | 8 triangles, 6 octagons | - | 12 | 0 | 36 | 60 | 26 | 3-fold |
| open | 24 | 8 triangles, 6 octagons | - | 14 | 0 | 38 | 64 | 28 | - |
| arc | 24 | 8 triangles, 4 octagons | 2 x 8-gon to 10-gon | 6 | 0 | 32 | 50 | 20 | - |
| arc | 24 | 6 triangles, 6 octagons | 2 x 3-gon to 5-gon | 10 | 0 | 36 | 58 | 24 | - |
| vertex | 6 | 8 triangles, 2 octagons | 4 x 8-gon to 8-gon | 0 | 4 | 24 | 36 | 14 | 4-fold |
| vertex | 12 | 4 triangles, 4 octagons | 4 x 3-gon to 4-gon, 2 x 8-gon to 8-gon | 2 | 4 | 28 | 42 | 16 | 2-fold |

**truncated octahedron**

| cell | cells in orbit | kept faces | widened faces | belt parallelograms | edges 2e | V | E | F | axes | zones | belts | space filling |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| open | 24 | 6 squares, 8 hexagons | - | 12 | 0 | 36 | 60 | 26 | - | 7 | 8 x 6, 12 x 1 | no tiling in any arrangement for almost every direction of the cell (edge of 169.97 deg has no completion) |
| open | 8 | 6 squares, 8 hexagons | - | 12 | 0 | 36 | 60 | 26 | 3-fold | 7 | 8 x 6, 12 x 1 | no tiling in any arrangement for almost every direction of the cell (edge of 160.53 deg has no completion) |
| arc | 24 | 6 squares, 6 hexagons | 2 x 6-gon to 8-gon | 6 | 0 | 32 | 50 | 20 | - | 7 | 6 x 3, 8 x 4 | no tiling in any arrangement for almost every direction of the cell (edge of 154.76 deg has no completion) |
| arc | 24 | 4 squares, 8 hexagons | 2 x 4-gon to 6-gon | 8 | 0 | 34 | 54 | 22 | - | 7 | 6 x 2, 8 x 4, 10 x 1 | no tiling in any arrangement for almost every direction of the cell (edge of 164.21 deg has no completion) |
| vertex | 12 | 4 squares, 4 hexagons | 2 x 4-gon to 4-gon, 4 x 6-gon to 6-gon | 0 | 6 | 24 | 36 | 14 | 2-fold | 6 | 6 x 6 | tiles by translations (parallelohedron) |
| vertex | 6 | 2 squares, 8 hexagons | 4 x 4-gon to 6-gon | 4 | 0 | 32 | 48 | 18 | 4-fold | 7 | 6 x 4, 8 x 3 | no tiling in any arrangement (exact, this direction) (edge of 144.74 deg has no completion) |

**rhombicuboctahedron**

| cell | cells in orbit | kept faces | widened faces | belt parallelograms | edges 2e | V | E | F | axes |
|---|---|---|---|---|---|---|---|---|---|
| open | 48 | 8 triangles, 18 squares | - | 10 | 0 | 34 | 68 | 36 | - |
| open | 48 | 8 triangles, 18 squares | - | 12 | 0 | 36 | 72 | 38 | - |
| arc | 24 | 8 triangles, 16 squares | 2 x 4-gon to 6-gon | 6 | 0 | 32 | 62 | 32 | - |
| arc | 24 | 8 triangles, 16 squares | 2 x 4-gon to 6-gon | 6 | 0 | 32 | 62 | 32 | - |
| arc | 48 | 6 triangles, 18 squares | 2 x 3-gon to 5-gon | 8 | 0 | 34 | 66 | 34 | - |
| arc | 24 | 8 triangles, 16 squares | 2 x 4-gon to 6-gon | 8 | 0 | 34 | 66 | 34 | - |
| arc | 24 | 8 triangles, 16 squares | 2 x 4-gon to 6-gon | 8 | 0 | 34 | 66 | 34 | - |
| vertex | 12 | 4 triangles, 14 squares | 4 x 3-gon to 4-gon, 2 x 4-gon to 4-gon, 2 x 4-gon to 6-gon | 0 | 4 | 28 | 52 | 26 | 2-fold |
| vertex | 6 | 8 triangles, 10 squares | 8 x 4-gon to 4-gon | 0 | 8 | 24 | 48 | 26 | 4-fold |
| vertex | 8 | 8 triangles, 12 squares | 6 x 4-gon to 6-gon | 0 | 0 | 30 | 54 | 26 | 3-fold |
| vertex | 24 | 6 triangles, 16 squares | 2 x 3-gon to 5-gon, 2 x 4-gon to 6-gon | 4 | 0 | 32 | 60 | 30 | - |

**truncated cuboctahedron**

| cell | cells in orbit | kept faces | widened faces | belt parallelograms | edges 2e | V | E | F | axes | zones | belts | space filling |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| open | 48 | 12 squares, 8 hexagons, 6 octagons | - | 18 | 0 | 66 | 108 | 44 | - | 10 | 10 x 9, 18 x 1 | no tiling in any arrangement for almost every direction of the cell (edge of 174.81 deg has no completion) |
| open | 48 | 12 squares, 8 hexagons, 6 octagons | - | 18 | 0 | 66 | 108 | 44 | - | 10 | 10 x 9, 18 x 1 | no tiling in any arrangement for almost every direction of the cell (edge of 172.97 deg has no completion) |
| arc | 24 | 12 squares, 8 hexagons, 4 octagons | 2 x 8-gon to 10-gon | 10 | 0 | 60 | 94 | 36 | - | 10 | 8 x 4, 10 x 5, 12 x 1 | no tiling in any arrangement for almost every direction of the cell (edge of 164.21 deg has no completion) |
| arc | 48 | 12 squares, 6 hexagons, 6 octagons | 2 x 6-gon to 8-gon | 12 | 0 | 62 | 98 | 38 | - | 10 | 8 x 3, 10 x 6, 14 x 1 | no tiling in any arrangement for almost every direction of the cell (edge of 171.87 deg has no completion) |
| arc | 24 | 10 squares, 8 hexagons, 6 octagons | 2 x 4-gon to 6-gon | 14 | 0 | 64 | 102 | 40 | - | 10 | 8 x 2, 10 x 7, 16 x 1 | no tiling in any arrangement for almost every direction of the cell (edge of 168.58 deg has no completion) |
| arc | 24 | 10 squares, 8 hexagons, 6 octagons | 2 x 4-gon to 6-gon | 14 | 0 | 64 | 102 | 40 | - | 10 | 8 x 2, 10 x 7, 16 x 1 | no tiling in any arrangement for almost every direction of the cell (edge of 171.87 deg has no completion) |
| arc | 24 | 10 squares, 8 hexagons, 6 octagons | 2 x 4-gon to 6-gon | 14 | 0 | 64 | 102 | 40 | - | 10 | 8 x 2, 10 x 7, 16 x 1 | no tiling in any arrangement for almost every direction of the cell (edge of 168.58 deg has no completion) |
| vertex | 12 | 10 squares, 4 hexagons, 4 octagons | 2 x 4-gon to 4-gon, 4 x 6-gon to 6-gon, 2 x 8-gon to 8-gon | 0 | 8 | 48 | 72 | 26 | 2-fold | 9 | 8 x 9 | no tiling in any arrangement (exact, this direction) (edge of 144.74 deg has no completion) |
| vertex | 6 | 8 squares, 8 hexagons, 2 octagons | 4 x 4-gon to 4-gon, 4 x 8-gon to 8-gon | 0 | 8 | 48 | 72 | 26 | 4-fold | 9 | 8 x 9 | no tiling in any arrangement (exact, this direction) (edge of 144.74 deg has no completion) |
| vertex | 8 | 6 squares, 8 hexagons, 6 octagons | 6 x 4-gon to 6-gon | 6 | 0 | 60 | 90 | 32 | 3-fold | 10 | 8 x 6, 10 x 3, 12 x 1 | no tiling in any arrangement (exact, this direction) (edge of 160.53 deg has no completion) |
| vertex | 24 | 10 squares, 6 hexagons, 6 octagons | 2 x 4-gon to 6-gon, 2 x 6-gon to 8-gon | 8 | 0 | 60 | 92 | 34 | - | 10 | 8 x 5, 10 x 4, 12 x 1 | no tiling in any arrangement (exact, this direction) (edge of 161.57 deg has no completion) |

**icosidodecahedron**

| cell | cells in orbit | kept faces | widened faces | belt parallelograms | edges 2e | V | E | F | axes |
|---|---|---|---|---|---|---|---|---|---|
| open | 12 | 20 triangles, 12 pentagons | - | 10 | 0 | 40 | 80 | 42 | 5-fold |
| open | 60 | 20 triangles, 12 pentagons | - | 12 | 0 | 42 | 84 | 44 | - |
| open | 20 | 20 triangles, 12 pentagons | - | 12 | 0 | 42 | 84 | 44 | 3-fold |
| open | 60 | 20 triangles, 12 pentagons | - | 14 | 0 | 44 | 88 | 46 | - |
| arc | 60 | 18 triangles, 12 pentagons | 2 x 3-gon to 5-gon | 8 | 0 | 40 | 78 | 40 | - |
| arc | 60 | 20 triangles, 10 pentagons | 2 x 5-gon to 7-gon | 8 | 0 | 40 | 78 | 40 | - |
| arc | 120 | 18 triangles, 12 pentagons | 2 x 3-gon to 5-gon | 10 | 0 | 42 | 82 | 42 | - |
| vertex | 30 | 16 triangles, 8 pentagons | 4 x 3-gon to 4-gon, 4 x 5-gon to 6-gon | 0 | 4 | 34 | 64 | 32 | 2-fold |
| vertex | 60 | 16 triangles, 12 pentagons | 4 x 3-gon to 5-gon | 6 | 0 | 40 | 76 | 38 | - |

**truncated dodecahedron**

| cell | cells in orbit | kept faces | widened faces | belt parallelograms | edges 2e | V | E | F | axes |
|---|---|---|---|---|---|---|---|---|---|
| open | 12 | 20 triangles, 12 decagons | - | 20 | 0 | 80 | 130 | 52 | 5-fold |
| open | 60 | 20 triangles, 12 decagons | - | 22 | 0 | 82 | 134 | 54 | - |
| open | 60 | 20 triangles, 12 decagons | - | 24 | 0 | 84 | 138 | 56 | - |
| open | 20 | 20 triangles, 12 decagons | - | 24 | 0 | 84 | 138 | 56 | 3-fold |
| arc | 60 | 20 triangles, 10 decagons | 2 x 10-gon to 12-gon | 14 | 0 | 76 | 120 | 46 | - |
| arc | 60 | 18 triangles, 12 decagons | 2 x 3-gon to 5-gon | 18 | 0 | 80 | 128 | 50 | - |
| arc | 120 | 18 triangles, 12 decagons | 2 x 3-gon to 5-gon | 20 | 0 | 82 | 132 | 52 | - |
| vertex | 30 | 16 triangles, 8 decagons | 4 x 3-gon to 4-gon, 4 x 10-gon to 10-gon | 2 | 6 | 64 | 96 | 34 | 2-fold |
| vertex | 60 | 16 triangles, 12 decagons | 4 x 3-gon to 5-gon | 16 | 0 | 80 | 126 | 48 | - |

**truncated icosahedron**

| cell | cells in orbit | kept faces | widened faces | belt parallelograms | edges 2e | V | E | F | axes |
|---|---|---|---|---|---|---|---|---|---|
| open | 20 | 12 pentagons, 20 hexagons | - | 18 | 0 | 78 | 126 | 50 | 3-fold |
| open | 60 | 12 pentagons, 20 hexagons | - | 20 | 0 | 80 | 130 | 52 | - |
| open | 60 | 12 pentagons, 20 hexagons | - | 20 | 0 | 80 | 130 | 52 | - |
| open | 12 | 12 pentagons, 20 hexagons | - | 20 | 0 | 80 | 130 | 52 | 5-fold |
| arc | 60 | 10 pentagons, 20 hexagons | 2 x 5-gon to 7-gon | 14 | 0 | 76 | 120 | 46 | - |
| arc | 120 | 12 pentagons, 18 hexagons | 2 x 6-gon to 8-gon | 14 | 0 | 76 | 120 | 46 | - |
| arc | 60 | 12 pentagons, 18 hexagons | 2 x 6-gon to 8-gon | 14 | 0 | 76 | 120 | 46 | - |
| vertex | 30 | 8 pentagons, 16 hexagons | 4 x 5-gon to 6-gon, 4 x 6-gon to 6-gon | 2 | 6 | 64 | 96 | 34 | 2-fold |
| vertex | 60 | 12 pentagons, 16 hexagons | 4 x 6-gon to 8-gon | 8 | 0 | 72 | 110 | 40 | - |

**truncated icosidodecahedron**

| cell | cells in orbit | kept faces | widened faces | belt parallelograms | edges 2e | V | E | F | axes | zones | belts | space filling |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| open | 120 | 30 squares, 20 hexagons, 12 decagons | - | 30 | 0 | 150 | 240 | 92 | - | 16 | 14 x 15, 30 x 1 | no tiling in any arrangement for almost every direction of the cell (edge of 177.80 deg has no completion) |
| open | 120 | 30 squares, 20 hexagons, 12 decagons | - | 30 | 0 | 150 | 240 | 92 | - | 16 | 14 x 15, 30 x 1 | no tiling in any arrangement for almost every direction of the cell (edge of 179.00 deg has no completion) |
| open | 120 | 30 squares, 20 hexagons, 12 decagons | - | 30 | 0 | 150 | 240 | 92 | - | 16 | 14 x 15, 30 x 1 | no tiling in any arrangement for almost every direction of the cell (edge of 176.88 deg has no completion) |
| open | 120 | 30 squares, 20 hexagons, 12 decagons | - | 30 | 0 | 150 | 240 | 92 | - | 16 | 14 x 15, 30 x 1 | no tiling in any arrangement for almost every direction of the cell (edge of 177.27 deg has no completion) |
| arc | 120 | 30 squares, 20 hexagons, 10 decagons | 2 x 10-gon to 12-gon | 20 | 0 | 142 | 222 | 82 | - | 16 | 12 x 5, 14 x 10, 22 x 1 | no tiling in any arrangement for almost every direction of the cell (edge of 177.07 deg has no completion) |
| arc | 120 | 30 squares, 18 hexagons, 12 decagons | 2 x 6-gon to 8-gon | 24 | 0 | 146 | 230 | 86 | - | 16 | 12 x 3, 14 x 12, 26 x 1 | no tiling in any arrangement for almost every direction of the cell (edge of 174.55 deg has no completion) |
| arc | 120 | 30 squares, 18 hexagons, 12 decagons | 2 x 6-gon to 8-gon | 24 | 0 | 146 | 230 | 86 | - | 16 | 12 x 3, 14 x 12, 26 x 1 | no tiling in any arrangement for almost every direction of the cell (edge of 176.31 deg has no completion) |
| arc | 60 | 28 squares, 20 hexagons, 12 decagons | 2 x 4-gon to 6-gon | 26 | 0 | 148 | 234 | 88 | - | 16 | 12 x 2, 14 x 13, 28 x 1 | no tiling in any arrangement for almost every direction of the cell (edge of 176.97 deg has no completion) |
| arc | 60 | 28 squares, 20 hexagons, 12 decagons | 2 x 4-gon to 6-gon | 26 | 0 | 148 | 234 | 88 | - | 16 | 12 x 2, 14 x 13, 28 x 1 | no tiling in any arrangement for almost every direction of the cell (edge of 178.23 deg has no completion) |
| arc | 60 | 28 squares, 20 hexagons, 12 decagons | 2 x 4-gon to 6-gon | 26 | 0 | 148 | 234 | 88 | - | 16 | 12 x 2, 14 x 13, 28 x 1 | no tiling in any arrangement for almost every direction of the cell (edge of 178.84 deg has no completion) |
| arc | 60 | 28 squares, 20 hexagons, 12 decagons | 2 x 4-gon to 6-gon | 26 | 0 | 148 | 234 | 88 | - | 16 | 12 x 2, 14 x 13, 28 x 1 | no tiling in any arrangement for almost every direction of the cell (edge of 174.55 deg has no completion) |
| arc | 60 | 28 squares, 20 hexagons, 12 decagons | 2 x 4-gon to 6-gon | 26 | 0 | 148 | 234 | 88 | - | 16 | 12 x 2, 14 x 13, 28 x 1 | no tiling in any arrangement for almost every direction of the cell (edge of 175.63 deg has no completion) |
| arc | 60 | 28 squares, 20 hexagons, 12 decagons | 2 x 4-gon to 6-gon | 26 | 0 | 148 | 234 | 88 | - | 16 | 12 x 2, 14 x 13, 28 x 1 | no tiling in any arrangement for almost every direction of the cell (edge of 175.63 deg has no completion) |
| vertex | 30 | 26 squares, 16 hexagons, 8 decagons | 4 x 4-gon to 4-gon, 4 x 6-gon to 6-gon, 4 x 10-gon to 10-gon | 0 | 12 | 120 | 180 | 62 | 2-fold | 15 | 12 x 15 | no tiling in any arrangement (exact, this direction) (edge of 159.09 deg has no completion) |
| vertex | 12 | 20 squares, 20 hexagons, 12 decagons | 10 x 4-gon to 6-gon | 10 | 0 | 140 | 210 | 72 | 5-fold | 16 | 12 x 10, 14 x 5, 20 x 1 | no tiling in any arrangement (exact, this direction) (edge of 169.19 deg has no completion) |
| vertex | 60 | 28 squares, 16 hexagons, 12 decagons | 2 x 4-gon to 6-gon, 4 x 6-gon to 8-gon | 14 | 0 | 140 | 214 | 76 | - | 16 | 12 x 8, 14 x 7, 20 x 1 | no tiling in any arrangement (exact, this direction) (edge of 171.70 deg has no completion) |
| vertex | 60 | 28 squares, 20 hexagons, 10 decagons | 2 x 4-gon to 6-gon, 2 x 10-gon to 12-gon | 16 | 0 | 140 | 216 | 78 | - | 16 | 12 x 7, 14 x 8, 20 x 1 | no tiling in any arrangement (exact, this direction) (edge of 170.31 deg has no completion) |
| vertex | 20 | 24 squares, 20 hexagons, 12 decagons | 6 x 4-gon to 6-gon | 18 | 0 | 144 | 222 | 80 | 3-fold | 16 | 12 x 6, 14 x 9, 24 x 1 | no tiling in any arrangement (exact, this direction) (edge of 172.24 deg has no completion) |
| vertex | 60 | 28 squares, 18 hexagons, 12 decagons | 2 x 4-gon to 6-gon, 2 x 6-gon to 8-gon | 20 | 0 | 144 | 224 | 82 | - | 16 | 12 x 5, 14 x 10, 24 x 1 | no tiling in any arrangement (exact, this direction) (edge of 172.57 deg has no completion) |

