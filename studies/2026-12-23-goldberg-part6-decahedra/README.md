# Goldberg Revisited, Part VI: the decahedra (study, 23 Dec 2026)

Paper: papers/2026-12-23-goldberg-revisited-part6. Source: M. Goldberg, On the space-filling decahedra, Structural Topology 7 (1982) 39-44.
Exact rational arithmetic throughout. With Claude (Anthropic).

| script | what it checks |
|---|---|
| scripts/p6_final.py | consolidated check: the 15 rebuilt symbols, every printed edge count and formula, volume shares, hexagon borders; Figure 1 (results/p6_final.out) |
| scripts/exact_cuts.py | truncated-octahedron and pencil-cube cuts (10-XIII, 10-XVIII, 10-XIX ranges, 10-XXII, 10-XXVI) |
| scripts/exact_halves.py | halves of 12-II, 12-V, 12-VI-0, the ten-of-diamonds |
| scripts/bee_halves.py | halves of the double bee-cell 12-VI (10-XV, 10-XVI, 10-XVII; results/bee_halves.out) |
| scripts/fusion.py, fusion_grid.py, fusion_grid2.py | whole-face joins of two heptahedra (7-XIII, 7-XIII-0, 7-XIV, 7-XIV-0, 7-XVII, 7-XXVII, 7-XXVII-1, 7-XXIX, 7-XXIX-1) |
| scripts/clusters.py | clusters of four 7-XXVII / 7-XXIX / 7-XXIX-1 and their halves (10-XXIII, 10-XII, 10-XIV) |
| scripts/gen_bee0.py | generates the Lean module P6Bee0 (12-VI-0 tiling, 10-XII, 10-XIV) from Part IV's gen_bee.py |
| lean/ | P6Halves.lean, the entry composer make_entry6.py, statement check compare6.py, printed rows rows6.py, check script p6check.sh |
Reruns 23 Dec (conditional FINAL lines): bee_halves, fusion, fusion_grid, fusion_grid2 all FINAL ok (results/*.out).
Round 2 (23 Dec):
| script | purpose and outcome |
|---|---|
| scripts/tod_vs_7XIII.py | 10-II as two 7-XIII: the count (eight triangles, at least six whole in the pieces, 7-XIII has two) rules it out for every member; the mirror halves of the ten-of-diamonds are 16-123, 7-XIII-0 is 16-42, no metric match |
| scripts/fusion_t18.py | 7-XVIII (Part III construction): 108 members, 540 convex unions of two copies, all nine-faced; no 10-III |
| scripts/cluster_lattice.py | 74-74 inside the Lean pinwheel tiling of 7-XXVII: no convex union of four tiles is 74-74 (the cluster uses both hands, the tiling one), so the existing certificate does not give 10-XXIII |
| scripts/fig_parents6.py | Figure 2, the eight parents with exact formulas |
| lean/gen_facedata6.py | P6FaceData.lean: face data of 10-II (8 corners, 10 faces, 16 edges, 28-404) for goldberg10II_faces |
Round 3 (23 Dec):
| script | purpose and outcome |
|---|---|
| scripts/cluster_search2.py | tilings of 74-74: none by translates (four triangular faces); no 74-74 among edge-connected 4-tile sets of the pinwheel tiling T1; T2 (point reflection) is not a tiling |
| lean/P6Cut.lean, lean/gen_cuts6.py, lean/FilledByDef.lean | hull_cut lemma; PCerts (#134 v3 HexaFill) of 7 parents and 16 cut pieces; face data of 13 cut pieces and 12-VI-0 (all equal to Goldberg's printed rows) |
