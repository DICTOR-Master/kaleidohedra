# The three-heptahedra solid: exact form, and it fills space (3 December 2026)

DICTO asked (3 Dec): "can this solid build anything?" The solid: the only convex union of three heptahedra found by the
three-piece search of 1 Dec (studies/2026-11-30-heptahedron-spacefiller, mix_n.py, render_three.py). Work with Claude (Anthropic).

## 1. Exact form (scripts/exact_coords.py, exact_solid.py, exact_check.py; sympy, no floats)
The solid is the three heptahedra of the **triangular bipyramid** (two regular tetrahedra glued on a face; edge 1) that lie round
one apex N, left in place. Each piece is the cone from the bipyramid's centre O (the centroid of the shared face) to one face, its
three face corners cut at 1/3 (#126 Corollary 2: each piece fills space). Equivalently: the upper regular tetrahedron of the
bipyramid, coned from the centre of its base face into three pieces, each trimmed.
- 15 corners, 24 edges, 11 faces: 7 triangles (1 equilateral, 6 right), 3 regular hexagons, 1 nine-gon (in the base plane).
- Volume 2√2/27 = 3 × 2√2/81 (the hull's volume equals the sum of the pieces': a convex union, exact).
- Dihedral angles, exact cosines −√6/3, −1/2, −1/3, 0, 1/3: 144.74°, 120°, 109.47°, 90°, 70.53° (tetrahedron–octahedron family).
- The numeric coordinates of 1 Dec agree with this exact solid to 9e-8 (distance profiles).

## 2. The bipyramid
By construction two copies glued nine-gon to nine-gon are the bipyramid's six heptahedra (its body): the lower half is the mirror
image in the base plane, which is a turned copy because the solid has vertical mirror planes.

## 3. It fills space (exact torus SAT, scripts/tsat.py + geom.py copied from studies/2026-11-21-rt-pyramids-sat; kinds3.py, run3.py)
Coordinates ×9 (integers). Orientations: the 48 signed permutation matrices (8 distinct for the solid); translations in the fcc
module spanned by the vertex differences. Torus 6·module (det 3456): **SAT with 2 copies**, solved in 15.7 s (data/pilot_three_6.json).
- Independent exact check (scripts/verify_tiling.py, integer separating-axis test over all pairs of copies and lattice translates
  within reach): 458 pairs, 0 overlaps, 2 × 1728 = 3456 = det of the period lattice: **a periodic tiling of space by the solid**.
- Negative control: the same model with one copy shifted by one unit: 8 overlaps, FAILED (data/control_shifted.json).
- Positive control: one heptahedron (HEPTA, 24 orientations), same torus: SAT with 6 copies, verified.
- The two copies are in different orientations (not point reflections); neighbours share 6 corners (hexagon contacts); the
  nine-gon is not glued nine-gon to nine-gon in this tiling.

## 4. Does the bipyramid body tile? (dbb job body-torus, 3 Dec, FINAL ok)
BODY kind = two copies glued on the nine-gon = the triangular bipyramid's six heptahedra. Exact torus SAT (tsat.py), the 8
orientations of the plan, translations in the fcc module; control THREE on 6³ re-verified in the same job.
| period lattice | copies N | usable templates | verdict |
|---|---|---|---|
| 12·12·6 | 4 | 4 of 8 | UNSAT (234 s) |
| 12·6·12 | 4 | 4 of 8 | UNSAT |
| 6·12·12 | 4 | 4 of 8 | UNSAT |
| 12·12·12 | 8 | | undecided (3 h cap) |
(Pilot: 6·6·12 has no room for a placement.) Scope of UNSAT: no tiling with that period lattice, those orientations and
translations; not a proof that the body does not fill space. Status: **open** (blocker: larger or other period lattices;
12³ undecided). Data: data/body_*.json, logs/body_*.log.

## 5. Prior art (3 Dec)
Checked: Goldberg 1976, 1977, 1978, 1979, 1980, 1981 (dodecahedra, octahedra), 1982 (decahedra, enneahedra) in the library (no
11-faced space-filler; his 1980 "Type 11" is a Rice pentagon); Grünbaum–Shephard 1980 (no hendecahedron hits); Inchbald 1996
(steelpillow.com, the four space-filling hendecahedra: 0 or 4 triangles, 0 or 1 hexagon, no nine-gon); Wikipedia "Hendecahedron";
web searches for 11-faced space-fillers with a nonagon face and for three-piece dissections of the regular tetrahedron. Not found.
"Not found" is limited to these sources.

## 6. Drawing
scripts/tiling_patch.py: 166 copies nearest the centre (83 of each orientation), shown in the rotatable page ("The tiling").

## Leads
- Is the tiling face to face? Which faces meet which (hexagon contacts seen; the nine-gon's neighbours)?
- Sources not reached: Inchbald's 1996 Mathematical Gazette paper itself; Wells; Koch.

## Identified (7 Dec 2026, study 2026-12-07-ice-heptahedra)
To float precision this solid is congruent (up to scale 1/√6) to the oxygen Voronoi cell of ideal hexagonal ice / lonsdaleite
(same 15 corners, equal sorted distance lists to 1e-7). Exact corner matching and a prior-art check for that cell are next.

## Lean (22 Dec 2026): Theorem 5 proved in the #127 entry
Entry heptahedron-diamond-stackings-lean, commit 04be090 (59 compared theorems): three_solid_eq, three_solid_convex,
hepta_disjoint, three_solid_hull, three_solid_extreme, face data, edge_count, three_tiling, two_orientations, shift_control;
standard axioms. Generator scripts/gen_lean_theorem5.py (exact rationals: cover tree of the fundamental parallelepiped, 14
leaves; triangulation tree, 15 leaves; extreme corners). Local gate hepta127-t5gate FINAL ok: build 774 s, comparator 705 s
(con-ron, NanoDa, Lean kernel accept), cgroup peak 27.8 GB, 3 controls rejected.
Official gate palomar-gate-hepta127t5 (request hepta127v2t5, commit 04be090): status pass, 1283 s, peak 14.95 GiB, con-ron and NanoDa accepted, FINAL ok.

Volume (22 Dec 2026), entry commit 3a4baf0 (61 compared theorems): three_solid_volume (1728 in the ×9 model) and
three_solid_volume_unit (2√2/27 at edge 1). Generator scripts/gen_vol.py with template scripts/ThreeVol.tmpl (reads the
triangulation tree of ThreeGen.lean; 14 tetrahedra, determinants 864, 864, 432, 144, 432, 864, 864, 1728, 1728, 432, 144, 432,
864, 576, total 10368 = 6 · 1728; an integer separating plane for every ordered pair). Tetrahedron volume |det|/6 copied from
the library (DehnCanon vol_corner, DictoNesting volume_tetP) into the entry's VolTet.
Official gate palomar-gate-hepta127vo (request hepta127v2vo, commit 3a4baf0): status pass, 1279 s, peak 14.66 GiB, con-ron and NanoDa accepted, FINAL ok. Local gate hepta127-volgate FINAL ok (build 681 s, comparator 706 s, 61 of 61 axioms standard, 4 controls rejected).
