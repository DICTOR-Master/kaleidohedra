# Heptahedra angle sequence on whole shells (21 Dec 2026)

PURPOSE: correct DICTO's heptahedra angle sequence. The 20 Dec terms (studies/2026-12-20-heptahedra-angle-sequence) counted the
shells of the five Platonic heptahedra builds WITHOUT the turned window pieces. DICTO decided on 21 Dec (decision 1a) that the
sequence counts WHOLE shells, exactly as his paper #126 "The DICTO Heptahedra" defines them. Nothing had been published from the old
terms. This is the step before #126 Version 5, the Palomar entry and the OEIS.

## Definition (whole shell n, as #126)
#126 (abstract): "moved outward by one rule, the pieces cover the body's pits and grow in shells whose windows the same pieces,
turned, fill exactly". Its Theorem 7 and Theorem 8 say which turned pieces belong to which shell, so there is no choice to make:
in the cone of a body tetrahedron T = (O, X1, X2, X3), with steps a_i = (2/3)(X_i - O), shell d is the pieces
H(T) + n1 a1 + n2 a2 + n3 a3, n_i >= 0, n1 + n2 + n3 = d (Theorem 7(a)); the windows are filled by the pieces
H'(T) + Σ m_i a_i, where H'(T) is the point reflection of H(T) in the centre of its parallelepiped (Proposition 3), and those with
m1 + m2 + m3 = d - 1 are "the window pieces that come in with shell d" (Theorem 7(b): "d(d+1)/2 new bodies with shell d"); Theorem 8
names the union "skin d (shell d together with the window pieces that come in with shell d: the filled shell of Theorem 7(b))".
So WHOLE SHELL n = the pieces moved by (2/3)(aX1 + bX2 + cX3), a + b + c = n (as layer2.py), PLUS the turned pieces moved by
(2/3)(aX1 + bX2 + cX3), a + b + c = n - 1; whole shell 0 = the body. (n + 1)^2 pieces per body piece (#126's square shells).
"Turned": for D, I, C, O (centrally symmetric) H'(T) is a translated piece of the same solid, H(-T) moved; for T it is the piece
turned through its centre (Theorem 7(d); both checked exactly below). Nodes, axis and angle as reading R1 of the 20 Dec study:
the nodes are all corners of the pieces of whole shell n; the angle of a node is the direction of its projection on the plane
through the centre perpendicular to the axis; the term is the number of distinct rays; nodes on the axis are left out. Axes:
D (φ, 0, 1/φ); I (φ, 0, 1); C and T (1, 1, 1); O (1, 0, 0).

## Method (exact)
scripts/whole_shells.py (reuses the 20 Dec exact geometry, scripts/angle_seq_20dec.py and scripts/layer2.py, copied unchanged).
Coordinates exact in Z or Z[sqrt 5]; in the basis X1, X2, X3 of a cone, 3x = 2s: build corner 2n + o, window corner 2m + (2,2,2) - o,
o the ten corner offsets of the piece. Job hws-exact (FINAL ok; logs results/check-run.log, results/angles-run.log).

## Checks (filled build to depth 3 = body + whole shells 1, 2, 3; results/check_depth3.json; pilot at depth 1: check_depth1.json)
- Pieces per whole shell = (d+1)^2 x body pieces, all five solids. D 1800, I 600, C 720, T 120, O 240 pieces in all.
- No overlaps: EVERY pair of pieces of the filled build (all shells and the body together, so also each whole shell's own pairs)
  has an exact separating plane (face normals and edge-edge cross products, verified in Z[sqrt 5]; candidate pairs after a
  bounding-box filter with margin 1e-6 of the size, far above float error): 0 overlapping pairs for all five solids.
  The body tetrahedra (the cones) are pairwise separated exactly as well.
- No gap, as #126 Theorem 7(c) claims ("the filled build contains the solid scaled by 2(d+1)/3"): (i) in every cone, cell by cell
  in s-coordinates, the region s >= 0, sum s <= 4 is covered by the half cells present (both halves where needed, the build half where
  sum f <= 1 suffices); (ii) 1500 exact integer sample points in the solid scaled by 8/3, each inside some piece (exact half-space
  tests): 0 uncovered, all five solids.
- Turned piece: for D, I, C, O the window piece H'(T) equals H(-T) translated (exact corner sets: Theorem 7(d)); T is not centrally
  symmetric, its window piece is the piece turned through its centre.
- Controls (must fail, and do, all five solids): one window piece of whole shell 1 moved by a1/2 overlaps another piece; the same
  piece removed leaves cells uncovered and its own centre in no piece.
- Regression: the build-only count recomputed in the same run equals the 20 Dec terms at every shell, all five solids.

## Results (reading R1, whole shells; results/whole_shells_R1.json)
Computed exactly: D whole shells 0..80, I 0..100, C 0..120, T and O 0..200 (the whole job took minutes; D could go further).
New (first 21 terms) | old 20 Dec terms are in that study:
- D: 162, 648, 1596, 2844, 4788, 7176, 9624, 12936, 16692, 20652, 25284, 30456, 35580, 41892, 48228, 54864, 61968, 70116, 78048, 86904, 96096
- I: 50, 160, 380, 680, 1140, 1700, 2280, 3100, 3980, 4900, 6020, 7220, 8440, 9940, 11480, 13060, 14740, 16660, 18480, 20660, 22860
- C: 36, 96, 192, 300, 456, 636, 828, 1080, 1356, 1620, 1944, 2316, 2700, 3096, 3588, 3972, 4476, 5076, 5568, 6180, 6816  (= old, all 121)
- T: 9, 24, 48, 72, 114, 162, 186, 252, 330, 378, 462, 558, 612, 720, 858, 924, 1038, 1212, 1260, 1428, 1632  (old from n = 4 on: 108, 150, ...)
- O: 12, 32, 56, 88, 128, 184, 216, 296, 368, 432, 520, 616, 688, 824, 944, 1056, 1152, 1320, 1416, 1608, 1776  (= old, all 201)
D and I change from shell 1 (D 648 vs 516, I 160 vs 140), T from shell 4; C and O do not change at any computed shell.
Divisibility (gcd of all terms): D 6, I 10, C 12, T 3, O 4 (as before). a(n)/n^2 at the last shell: D 230.33, I 54.69, C 14.96,
T 3.48, O 3.72.

## Formula forms (scripts/formula_forms.py, results/formula_forms.json, FINAL ok; checks term by term, no node built)
- O, C: the 20 Dec formulas fO, fC (proved in Lean for the build-only terms) equal ALL new terms (O 201, C 121). Why for O: in an axis
  cone the window corners give reduced pairs already present (sum 2n+1 with one odd entry: p + q odd <= 2n+3, or even pairs <= n;
  all-even sum 2n+4 with entries >= 2: p + q <= n+1). Proved in Lean for whole shells (22 Dec, below).
- T (fits all 201 terms; not proved): a(n) = 3 (1 + Psi(n) + Sum phi[n+2..2n | m even, m = 2n or 2n+4 (mod 6)]); the old formula
  had only m = 2n (mod 6). The new class comes from the window corners of sum 2n+1 in the cone opposite the axis corner. The old
  formula fails at 197 of 201 new terms (control).
- I (fits all 101 terms; not proved): a(0) = 50; for n >= 1,
  a(n) = 10 (floor(9n^2/2) + 2n + 4 - 2[3 | n] + Sum phi[3..n+1] + Sum phi[n+2..2n+3 | m odd]); the axis-cone totient part is the old
  one, the middle cones' part (the quadratic) changes. Found as a quadratic quasi-polynomial of period 6 fitted on the first half
  and holding on all 100 terms n >= 1; changing the constant by 10 fails at 100 of 101 (control).
- D: as on 20 Dec, no closed form: new - 12 Psi(n) fits no quadratic quasi-polynomial of period 1..12 (best: 43 misses of 80).

## OEIS (scripts/oeis_search.py; results/oeis_search.json, oeis_search_extra.json; 21 Dec, terms only)
88 searches, 8 terms each, of the five whole-shell sequences: windows from term 1 and from term 3, offset 0 (from whole shell 0) and
offset 1 (from whole shell 1), raw, divided by each of 3, 4, 6, 12, 60 that divides the terms sent (and the icosahedron by 10), and the
first differences. Result: NO match for any search. Positive control: 1, 4, 9, ..., 64 returns its entries (A000290 ...), so a
match would show. (C and O equal the 20 Dec terms, which were also searched then without a match.)

## Pilots PDF
results/pilot.pdf (scripts/fig_pilot.py), placed in the reading folder as UNFINISHED-heptahedra-whole-shells-pilot-2112-0750.pdf
(open at the time: the T and I formulas were fitted; since 22 Dec O, C and T are proved in Lean for every whole shell, I remains open).
Old and new terms n = 0..12 side by side; one picture per solid of whole shell 1 (moved pieces in the element colour, the turned
window pieces in a darker shade of it, drawn key). The window pieces reach further out than the moved pieces (#126: to the solid
scaled by (2d+4)/3, the build to (2d+3)/3), so they show as the darker points on the surface.

FILES: scripts/whole_shells.py, formula_forms.py, oeis_search.py, fig_pilot.py, angle_seq_20dec.py (copy), layer2.py (copy);
results/check_depth3.json, check_depth1.json, check-run.log, whole_shells_R1.json, angles-run.log, old_R1.json, formula_forms.json,
oeis_search.json, oeis_search_extra.json, oeis_summary.txt, pilot.pdf.

## Lean (22 Dec 2026): entry heptahedra-angle-shells-lean on whole shells
The entry's definition is now the whole shell of this study: `wholeShellNodes B n = shellNodes B n ∪ windowNodes B n`, the
window corners being (2/3)(T1 + T2 + T3) − Y + (2/3)(a T1 + b T2 + c T3), a + b + c = n − 1, Y a corner of the piece (3x = 2m +
(2,2,2) − o, as scripts/whole_shells.py). Entry commit 50fd3c8 (local only, no public repository: needs DICTO's OK); library
commit 9825601 (lib/HeptaAngles/Whole, HeptaFormula/Whole, HeptaGnomon/Whole, Blocks, WTerms, WholeMain).
- PROVED (axioms propext, Classical.choice, Quot.sound only): octahedron_formula, cube_formula (every whole shell; same formulas
  and terms as before), tetrahedron_formula (every whole shell; the new class m ≡ 2n + 4 mod 6 of the fitted form above, which is
  now a theorem), dodecahedron_terms (whole shells 0..13 = the terms above), icosahedron_terms (whole shells 0..12), plus the
  icosahedron opening and face_planes. Build (term modules one at a time), statement comparison, validate-formalization, scan
  (no sorry/native_decide/axiom), comparator CON_RON_JOBS=1: con-ron, NanoDa and the Lean kernel accept (job hwhole-full,
  21 Dec, FINAL ok; Lean files byte-identical to the commit; 22 Dec: build, axioms, scan, validation rerun on the commit, ok);
  palomar_check OK.
- Controls (12, all as expected): old term in place of the whole-shell term rejected (I shell 1: 140 for 160; D shell 1: 516 for
  648, also in dodecahedron_terms; T shell 4: 108 for 114); term changed by one rejected (O shell 3, an I region at shell 5, last
  term of icosahedron_terms); tetrahedron formula without the class 2n + 4 rejected; 114 claimed with the fillers of the body
  tetrahedron opposite the axis corner left out rejected (that count, 108, is accepted).
- I formula for every whole shell: checked first that the fitted form was fitted on the WHOLE-shell terms (whole_R1; 101 of 101,
  no refit). Proof attempted, NOT done; obstacle: the ten middle cones are not plane lattices, so the tetrahedron/cube method does
  not apply. Needed: (a) two middle nodes share an angle only on one ray from O or in a mirror plane through the axis, nodes of
  different cones only on a shared wall (an irrationality argument in Z[phi], per cone pair; holds for any integer triples, so
  the 20 Dec analysis carries over to whole shells, not in Lean); (b) the number of distinct directions of the whole-shell triples
  of one middle cone for every n (levels 2n..2n+4; interior triples (9n^2 - 3n + 2)/2; proportional pairs only for primitive
  sums 3 and 4, the -2[3 | n]); (c) the axis cones: fillers add no direction, then the existing sector count. In the roadmap's
  open blocks.
- OEIS: DICTO allows OEIS only for the one-piece centre sets of #126; these angle sequences are not those, so they are not
  OEIS candidates under that rule.
- 22 Dec, later: DICTO approved the public repository. Source line changed to #126 Version 4 (DICTO DOI 10.5281/zenodo.24830778:
  the pieces, shells and window fillers, Theorems 7-8; the counts are new in the entry); commit
  75daa0d8520064cecb9227fcfa13bcc16439ee20 pushed (fast-forward from e8863a5), repository public. Official Palomar gate (job
  palomar-gate-hashells1, default runner 16 cores / 28 GiB): FAIL, stage resource-exhausted, oom-kill in lake build after 381 s
  (peak 27.44 GiB): Palomar's lake builds the heavy term modules side by side (WTerms.D13 alone 24.5 GB, I12 19.8 GB), and
  con-ron needs about 35 GB on the largest declarations. Fix needed before submission: chain the term modules (each importing the
  previous, so they build one at a time) and split the heaviest region declarations (region_split) until each fits well
  under 28 GiB in the build and in con-ron; then rerun the gate. Not submitted.
- 22 Dec, evening: memory fix. A region piece of D13 needed 18.4 GB however small the region, because every node of every
  live tetrahedron was built in one kernel check. New module HeptaGnomon.Parts (wregion_of_parts): for each live tetrahedron
  the coefficient triples of its nodes in the region are stated as a list and checked on their own (partOK), and the count is
  decided on the keys of the listed nodes alone; the 27 term modules were regenerated this way (same theorem names,
  statements and terms) and chained, so they build one at a time. Job hsplit-full FINAL ok: build peak 12.0 GB (D13), axioms
  standard, scan clean, 12 controls as expected; comparator with con-ron (one job, 2 h 44 min, 17.7 GB), NanoDa (8.7 GB) and
  the Lean kernel (9.2 GB): okay. Entry commit 9f11946bdabc340be3e705b2388f3da3a01051e9 pushed; library 82d7acf.
- Official Palomar gate on commit 9f11946bdabc340be3e705b2388f3da3a01051e9 (request_id hashells3gat, PalomarSubmission
  caa4979, default runner 16 cores / 28 GiB / 19800 s): PASS, stage complete, 14414 s, peak 12.46 GiB; con-ron accepted
  (35796 declarations, --verified), NanoDa accepted. (Run hashells2gat was stopped by a machine-wide out-of-memory event
  from other jobs, not by its own limits.) Not submitted: paste block given to DICTO.
- 23 Dec: text fixes only (README and formalization.yaml wording; no Lean file changed), commit
  4a4b18259651001e1de95be20edf0b1ccc94fd0f. Official Palomar gate (request_id hashells4tx1, PalomarSubmission caa4979, default
  runner 16 cores / 28 GiB / 19800 s): PASS, stage complete, 14189 s, peak 11.73 GiB; con-ron accepted (35796 declarations,
  --verified); NanoDa advisory only (capacity; Palomar: not a rejection). Not submitted: paste block given to DICTO.

- Job dod-r6hagg-2312 (23 Dec 2026, FINAL ok): DICTO's Hägg parallel for the dodecahedron merges, results/dodecahedron-formula-2312.md, Round 6.
- Job dod-r7forms-2312 (23 Dec 2026, FINAL ok): quadratic forms, duality and face-centre tests (DICTO), results/dodecahedron-formula-2312.md, Round 7.

## Avenues map (DICTO, 23 Dec 2026: "having discovered this infinite growth of heptahedra, I feel duty bound to explore every possible avenue")
Order decided 23 Dec (1a 2a). Each avenue ends in a result or a named obstacle.
- [running] Dodecahedron angles: rounds 1–14 (Ford's method, gap test); OEIS worksheet after.
- 1. Lean: the proved results made permanent: icosahedron formula, half-shell law, dodecahedron bounds and golden pairs (angle-shells version 2, in progress); then L(n) (Theorem 11.1), the pyritohedron bound G(n) (Theorem 12.3), the conic and wall families (Theorems 12.1, 12.2).
- 2. Other counts of the same growth: distinct distances from the centre per shell; distinct corner positions; faces and surface per shell.
- 3. Other bodies: the cuboctahedron and rhombic dodecahedron builds of #126; Archimedean and Catalan solids; the tetrahedra of the tetrahedra paper.
- 4. The carbon-cage link (DICTO 1a, 23 Dec: after the Lean step): FIRST prove the dodecahedron build network = the Goldberg–Coxeter series of C60 (C60, C240, C540, C960, 60(n+1)^2) for EVERY skin n, in Lean as far as it goes (#126 checks skins 0–3); the icosahedron build likewise with C20 (C20, C80, C180, C320); then compare with fullerene growth series.
- 5. 4D: the same growth on the 120-cell and 600-cell (DICTO's Alice and Red Queen slices).
- 6. DICTO's subdivision view: shrinking pieces inside a fixed dodecahedron; volume and contact counts as new sequences.
- 7. A paper gathering the angle sequences (reference for the OEIS entries).
