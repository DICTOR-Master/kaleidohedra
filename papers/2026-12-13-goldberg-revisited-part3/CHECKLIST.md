# Part III (heptahedra) draft, 13 Dec 2026: claims to sources

Study: studies/2026-12-11-goldberg-part3-heptahedra (README, lean/, scripts/, data/). Lean: compute host, goldberg-hepta, branch part3-dev, last commit 287c14f.

| Claim in paper | Source |
|---|---|
| 56 symbols, 35 classes, "34 possible types ... only 16" | Goldberg 1978 p. 175, table pp. 176-180; data/table.json |
| Every class proved, theorem names (Table 1) | README status block "Proved so far" (56 of 56) and the LEAN entries; module axiom checks |
| 7-I right or inclined | README Point 4 (translations and half-turns lift) |
| Type 2 not edge-to-edge, normal form, 4 motions | README 7-II PILOT, 7-II LOCAL STRUCTURE |
| Types 6/7/8 rational, pgg constants a, q | README LEAN 7-VI / 7-VII / 7-VIII |
| Tile-transitive pentagons = types 1-5 | Mann et al. arXiv:1510.01186 s.1 (read 12 Dec) |
| Two-pentagon blocks for 6-8, James = type 10 | Mann et al. Table 3 (read 12 Dec) |
| James pentagon formulas AB, CD, BC, range | scripts/t9_exact.py, t9_cell.py (FINAL ok) |
| D=1.2: 213 blocks, 4 tilings, no recurrence at 1.1, 1.6; D=2.0: 2 | jobs p3-t9a, p3-t9b; scripts/t9_check.py |
| Generic angle sums | README 7-IX item 2 |
| 160-tile patch at D=1.37, 1.15; 6 per cell, 1/3 mirrored, p2, 3 classes | t9_grow.py, t9_lattice.py (FINAL ok) |
| 674 contacts, 190 corners on sides, cell = 6 tiles, 9 members | t9_exact.py, t9_cell.py |
| Proof details: scale factor, 34 charts, 30 sides (4 split), ratios s, 1-s, rdet = 3 FAN | gen_t9.py, Hepta7IX.template, lean/Hepta7IX.lean |
| Three-length members and roots | t9_cell.py output; README item 6 |
| DICTO's dodecahedron remark | his words 13 Dec (memory user-pet-bottle-dodecahedra-three-lengths; README item 5) |
| Halves: 10/7/15, 9/7/14, 12/8/18 | t2s_edges.py, t3s_edges.py, t9s_edges.py (FINAL ok) |
| Only symmetric James pentagon | Hepta7IXs.lean docstring; README LEAN 7-IX-s |
| 7-XXVI misprint, 7-XI-0, F23 "13" | README Points to settle (5 Dec study findings 3, 5) |
| 7-XVIII sentence p. 181, the 1981 cell | README 7-XVIII |
| Convex ranges (float) | README 7-VI, 7-VII, 7-VIII entries; Hepta7IX docstring |
| Later Goldberg papers, volumes/pages, "at least" counts | PDFs in Downloads, first pages (read 13 Dec) |
| Inclined: column proposition | proof in paper §4.8 (by hand; not Lean) |
| Inclined 7-II along/across glide axis | lean/Hepta7IIi.lean, host ba7b650, axioms standard, honesty clean |
| Inclined survey numbers (6 type-2 members, 62-67 on axes; 120 members types 3-9, 0 type-2; 16 own type only identity) | scripts/incl_pilot.py, incl_survey.py runs 13 Dec (FINAL ok) |
| Special members with parallel sides | angle conditions by hand (README Inclined item 5) |
| Part I/II DOIs | Part II paper.html meta and references |

## To do before release
0. Rao 2017 (arXiv:1708.00274): abstract seen 13 Dec; read the paper before release.
1. Open Gardner (Sci. Am., July 1975) and Schattschneider (Math. Mag. 51, 1978) for James's tiling; replace ref [10].
2. Reinhardt 1918 is cited via [7]; keep "as cited".
3. Section 5 row-by-row table from the 5 Dec study.
4. Renders of the 56 pieces; Contributions close (HOUSE-STYLE).
5. Palomar entry and public Lean repository at one commit with the paper.

## Prior art searches
As Parts I and II, plus: Mann et al. 2015; Wikipedia "Pentagonal tiling" (13 Dec). No machine-checked proof of Goldberg's heptahedra found.
