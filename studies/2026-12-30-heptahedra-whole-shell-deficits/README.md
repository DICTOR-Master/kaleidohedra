# Shell deficits of the DICTO Heptahedra on WHOLE shells (3D pilot, 30 Dec 2026)

PURPOSE: the 3D pilot of DICTO's angle idea, redone on whole shells. His words, 20 Dec: "an oeis sequence based on a 2d reading of the
angles of my DICTO Heptahedron how each shell of each platonic solid adds up to 360 degrees starting from the core outwards and
including the pits/ spikes"; "counting upwards a few degrees at a time getting infinitely smaller divisions". The 20 Dec pilot
(studies/2026-12-20-heptahedra-shell-deficits) was superseded on 21 Dec (DICTO decision 1a) because its shells left out #126's turned
window fillers (#126 Theorems 7(b), 8: "skin d ... the filled shell"). On 30 Dec he asked whether the pilot had gone out (it had
not). Question: on whole shells, do new deficit values keep appearing shell after shell ("infinitely smaller divisions"), or does
the list close? Which counts per shell are candidate sequences? A pilot page for DICTO to choose terms; no OEIS search or submission.

METHOD: whole shells as in studies/2026-12-21-heptahedra-whole-shells (#126 Theorems 7, 8): whole shell n = the pieces H(T) moved by
(2/3)(a T1 + b T2 + c T3), a + b + c = n, plus the turned pieces H'(T) moved by (2/3)(a T1 + b T2 + c T3), a + b + c = n − 1, where
H'(T) is the point reflection of H(T) in (1/3)(T1 + T2 + T3), i.e. H(−T) moved by (2/3)(T1 + T2 + T3); whole shell 0 = the body;
(n + 1)² N pieces in whole shell n (N = 60, 20, 24, 4, 8). For D, I, C, O, −T is again a body tetrahedron; for T the four turned
pieces are new shapes. The outer surface of body + whole shells 1..n, its corners, deficits (360° minus the face angles), shapes
(convex / dimple / saddle by fold kinds), both readings (closed: pieces touching along an edge kept joined; opened: those contacts
opened), components and tunnels are computed by the 20 Dec pilot's code, copied unchanged (scripts/shell_deficits_20dec.py; every
function before its main()): exact Q(√5) plane grouping, exact convex clipping of opposite faces, T-junctions, half-edge pairing,
vertex cycles, coplanar merging. Exact forms of the deficits: face angles rational degrees or ± arccos √c, c in Q(√5); relations
between them by PSLQ at 40 digits, checked to 1e-30 (scripts/post.py, as the 20 Dec post.py). Candidate formulas: the exact quadratic
through n = 0, 1, 2, tested on every further computed shell.
Computed: D whole shells 0..7, I and C 0..9, T and O 0..12; each ring computed from scratch; each call under 110 s on 8 cores
(D n = 7: 12240 pieces, 45 s).
Scripts: scripts/whole_deficits.py (pieces of whole shells, rings; mode build = control), scripts/check_control.py,
scripts/post.py (exact forms, checks, sequences), scripts/fig_whole_deficits.py (page, from the 20 Dec fig_deficits.py),
scripts/shell_deficits_20dec.py (the pilot's surface code, unchanged).
Results: results/ring_whole_<solid>_<n>.json (one ring each), results/mesh_whole_<solid>_<n>.json (n ≤ 2, page),
results/summary.txt (every ring, both readings, every deficit value with count, shapes and exact form), results/table.json,
results/sequences.json, results/run.log, results/post.log; control: results/ring_build_<solid>_<n>.json, results/control-run.log,
results/control_build_20dec.json, results/control-check.log.
Page: figures/heptahedra-whole-shell-deficits-pilot-3012-2104.pdf (reading folder: UNFINISHED-heptahedra-whole-shell-deficits-pilot-3012-2104.pdf).

CHECKS (post.py FINAL ok; check_control.py FINAL ok):
- Pieces per whole shell = (n + 1)² N, no piece repeated, all five solids, every ring.
- Turned piece: for every body tetrahedron the window piece at m = 0 has exactly the corner set of the point reflection of H(T) in
  (1/3)(T1 + T2 + T3) (exact, Q(√5)).
- Descartes, exact, every ring and both readings (108 ring readings): the total of the exact deficit forms, reduced in the PSLQ basis,
  is exactly 360° × χ = 720° × (1 − tunnels) (rational part 720°, every basis coefficient 0); the integer count
  360·V − 180·Σ(sides − 2) over all vertex copies equals 360·χ; mpmath total within 1e-33 of 720°.
- Every half-edge paired; every vertex cycle closed; exactly one surface, outer, in every ring; no inner cavity; core solid angles add
  to 4π (12°, 36°, 30°, 180°, 90° per piece in the 720° measure).
- Control: the 20 Dec shells (build pieces only), recomputed with the same script in mode build, n = 0..4, all five solids, both
  readings: pieces, corners, spikes, pits, flat, convex, dimple, saddle, χ, components, non-manifold half-edges, every distinct deficit
  value and its count equal the 20 Dec results (D corners 212, 932, 2402, 4862, 8552; tunnels 0, 90, 390, 1020, 2100). So the whole-shell
  differences come from the window pieces, not from the code.

RESULTS (closed reading; the opened reading gives the same surface in every ring: with the windows filled there is no edge where
pieces of the surface meet along an edge only, 0 non-manifold half-edges).
"Infinitely smaller divisions": NOT seen on whole shells either. For every solid the list of deficit values is complete at n = 1
and is the same list at every later shell computed (no value new, none gone, up to n = 7 for D, 9 for I and C, 12 for T and O).
The smallest |deficit| is the body's for D, I, C (2.7547° = 2β − 72°, 3.4349° = α − 60°, 19.4712° = 2α − 90°) and for O (30°); for T a
smaller value comes in at n = 1 (21.0576° = 4α − 120°, a pit) and stays the smallest. What grows is the number of corners, not the
fineness of the angles. Whole shells close the 20 Dec windows: 0 tunnels in every ring (20 Dec, without the window pieces:
N·n(n+1)(4n+5)/12 tunnels).
Deficit values (all of them; exact; α, β as in the 20 Dec pilot):
- D (10; α = arccos √(5/9), β = arccos √(1/3 + 2√5/15)): −216°, −252° + α + 2β (−135.4349°), −36°, −72° + α (−30.1897°), −72° + 2β (2.7547°),
  360° − 6β (135.7358°), 360° − 5α (150.9484°), 360° − 2α − 2β (201.6246°), 360° − 4β (210.4905°), 360° − α − 2β (243.4349°).
- I (5; α = arccos √(1/5)): −240° + 2α (−113.1301°), α − 60° (3.4349°), 360° − 5α (42.8253°), 360° − 4α (106.2602°), 360° − 3α (169.6952°).
- C (9; α = arccos √(1/3)): −180°, −90°, 90° − 2α (−19.4712°), 2α − 90° (19.4712°), 360° − 6α (31.5863°), 8α − 360° (77.8849°), 2α (109.4712°),
  360° − 4α (141.0576°), 180°.
- T (4; α = arccos √(2/3)): 8α − 360° (−77.8849°), 120° − 4α (−21.0576°), 6α − 180° (31.5863°), 120° − 2α (49.4712°).
- O (3): −60°, 30°, 90°.
Every pit (deficit < 0) is a saddle; dimples have positive deficits (as on 20 Dec). Counts per value grow by vertex / edge / face of
the scaled solid (e.g. D at n ≥ 1: 360° − 6β ×20 and 360° − 5α ×12 fixed; −36°, −72° + α, −72° + 2β ×60(n + 1); 360° − 4β ×30n;
360° − 2α − 2β ×60n; −216° ×30n(n + 1); −252° + α + 2β ×60n(n + 1); 360° − α − 2β ×60n²): observed, not proved.
Candidate sequences per whole shell n (body + whole shells 1..n). Each formula is the quadratic through n = 0, 1, 2 and holds at every
further shell computed (D n = 3..7, I and C 3..9, T and O 3..12): FIT, NOT PROVED.
- corners: D 212, 722, 1532, 2642, 4052, 5762, 7772, 10082 = 150n² + 360n + 212; I 72, 242, 512, 882, 1352, ... = 50n² + 120n + 72;
  C 62, 242, 542, 962, 1502, ... = 60n² + 120n + 62; T 16, 50, 104, 178, 272, ... = 10n² + 24n + 16; O 24, 80, 176, 312, 488, ... = 20n² + 36n + 24.
  (Leading term (5/2)N n² for all five.)
- spikes (deficit > 0): D 92, 302, 632, 1082, ... = 60n² + 150n + 92; I 72, 182, 332, 522, ... = 20n² + 90n + 72; C 38, 122, 254, 434, ... =
  24n² + 60n + 38; T 16, 32, 56, 88, ... = 4n² + 12n + 16; O 24, 56, 104, 168, ... = 8n² + 24n + 24.
- pits (deficit < 0): D 120, 420, 900, 1560, ... = 30(n + 1)(3n + 4); I 0, 60, 180, 360, ... = 30n(n + 1); C 24, 120, 288, 528, ... =
  12(n + 1)(3n + 2); T 0, 18, 48, 90, ... = 6n(n + 2); O 0, 24, 72, 144, ... = 12n(n + 1).
- tunnels: 0 at every shell computed, all five solids, both readings (observed, not proved for all n).
- distinct deficit values: D 5, then 10; I 2, then 5; C 4, then 9; T 2, then 4; O 1, then 3 (constant from n = 1 at every shell computed).
- also (results/sequences.json): convex D 30n(n + 1), I 10n(n + 1), C 12n(n + 1), T 2n² + 14n + 16, O 4n² + 28n + 24; dimple D 30n² + 60n + 32,
  I 10n² + 20n + 12, C 12n² + 24n + 14, T 2n(n − 1), O 4n(n − 1); saddle D 90(n + 1)(n + 2), I 30(n + 1)(n + 2), C 12(n + 1)(3n + 4),
  T 6n(n + 2), O 12n(n + 1) (for T and O every pit is a saddle and every saddle a pit).

OPEN (for DICTO):
1. Which terms for the pilot: (a) corners per whole shell, (b) spikes, (c) pits, (d) the distinct deficit values with their exact forms
   (a finite list per solid, not a growing sequence), (e) tunnels (0 on whole shells: no sequence). Closed and opened readings agree,
   so no choice of reading is needed.
2. Proof of the quadratic formulas, the closing of the value list and 0 tunnels for every n: not done. Named obstacle: a locality
   argument. In each body cone the outer pieces of whole shell n (build pieces with a + b + c = n, window pieces with a + b + c = n − 1)
   are carried to each other by the steps (2/3)(Ti − Tj), and each corner of the surface depends only on pieces a bounded distance
   away; so every corner is one of finitely many local types (inside a cone face region, along a wall between two cones, at a cone
   axis), counted by vertex, edge and face of the scaled solid, which makes each count a quadratic in n from some n0 on and fixes the
   value list. Needed: that argument written out with an explicit n0 (then the computed shells settle the polynomials), or a Lean
   statement of it.

FINAL (conditional): FINAL ok as a pilot (all checks pass; the value list closes at n = 1 in every computed shell); the per-shell
formulas are fits, not proved, until OPEN 2 is done.
