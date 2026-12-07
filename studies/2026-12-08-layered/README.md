# Layered stackings (DICTO pipeline stage 3). With Claude (Anthropic). Float.
scripts/graphite.py (FINAL ok; every atom has its 3 in-plane bonds at 1.42 A; interlayer 3.35 A): each atom's cell and its DICTO heptahedra.
- Bernal graphite (AB): the two atom sites differ: the atom over an atom (11 faces: 6 triangles, 2 hexagons, 3 octagons; 54 pieces, 6 kinds)
  and the atom over a hexagon centre (15 faces: 6 triangles, 6 quadrilaterals, 3 octagons; 66 pieces, 6 kinds); 7 kinds altogether.
- Rhombohedral graphite (ABC): both sites alike, 13 faces (6 triangles, 3 quadrilaterals, 1 hexagon, 3 octagons), 60 pieces, 7 kinds.
- AA stacking: each cell a triangular prism (2 triangles, 3 quadrilaterals), 18 pieces, 6 kinds.
As in ice and metals, the cell records the stacking; here the layers are far apart, so the cells are flat and octagons appear.
Next: hBN (AA', alternating atoms), MoS2 2H/3R; then perovskite polytypes (stage 4), clathrate hydrates (stage 5).

## MoS2 (scripts/mos2.py, FINAL ok: each Mo has its 6 S at the bond length, trigonal prism)
2H (AbA BaB) and 3R (AbA BcB CaC): the same face counts at every site (Mo 12 faces: 6 triangles + 6 pentagons; each S 13 faces: 1 triangle,
9 quadrilaterals, 3 pentagons), but different heptahedra: 2H 11 kinds, 3R 13 kinds altogether (the cells' shapes differ though their face
counts agree: the stacking shows in the proportions, not the face numbers).
hBN (AA', B over N): geometrically the same point arrangement as AA (species ignored): triangular-prism cells, 6 kinds (as graphite AA).
