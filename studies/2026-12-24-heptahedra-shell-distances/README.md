# Heptahedra whole shells: distances, corners, faces (24 Dec 2026)

PURPOSE (24 Dec 2026): avenue 2 of the avenues map in studies/2026-12-21-heptahedra-whole-shells. DICTO, 23 Dec: "having
discovered this infinite growth of heptahedra, I feel duty bound to explore every possible avenue". New counts of the same
whole-shell growth of DICTO's heptahedra (#126 The DICTO Heptahedra, whole shell n as Theorems 7-8 and as the 21 Dec study),
for the five Platonic builds in the order D, I, C, T, O: (a) distinct distances from the centre among the corners of whole
shell n; (b) distinct corner positions; (c) faces per shell (free, partly shared, wholly shared within the shell) and the exposed
surface in exact form. With Claude (Anthropic).

Construction: the 21 Dec study's own (scripts/angle_seq_20dec.py and layer2.py copied unchanged; corners 2a + o of the build
pieces and 2m + (2,2,2) - o of the turned window pieces, as scripts/whole_shells.py there). Exact integer arithmetic in Z and
Z[sqrt5]. Job hsd-counts (plan with construction source; single core; FINAL ok): D n = 0..80, I 0..100, C 0..120, T and O 0..200.
Control that must pass: the angle terms recomputed from this run's corner sets equal the 21 Dec whole-shell terms at every shell.

## Results (details, proofs and term lists: results/distances.md)

- (b) corners: PROVED, exact on all terms: corners(n) = c(9n^2 + 15n + 5)/2 + 2r (n >= 1), 3c + r + 1 (n = 0); c = body pieces,
  r = rays. D 270n^2+450n+214, I 90n^2+150n+74, C 108n^2+180n+88, T 18n^2+30n+18, O 36n^2+60n+32.
- (c) faces: PROVED, exact on all terms: total 7c(n+1)^2; free c(4n^2+5n+4), partly shared 3cn(n+1), wholly shared 3c(2n+1).
  Exposed surface, edge 1: S(n) = (2/9)W(2n^2+2n+1) + (2/3)F(n+1)^2 (W inner wall area, F surface of the solid), e.g.
  C: (4 sqrt2/3)(2n^2+2n+1) + 4(n+1)^2; D: (35+13 sqrt5)/6 (2n^2+2n+1) + 2 sqrt(25+10 sqrt5)(n+1)^2.
- (a) distances: D 6, 18, 34, 55, 80, 110, ...; I 3, 8, 14, 20, 29, 40, ...; C 6, 18, 30, 48, 69, 90, ...; T 3, 6, 14, 16, 29, 29, ...;
  O 3, 8, 13, 18, 25, 33, ... No quasi-polynomial fits out of sample (fit 0..40, predict 41..: all fail).
  PROVED: dist_T(n) = dist_I(n) for every even n (both = distinct pairs (sum p_i^2, sum p_i) in one cone); for C, O, T, I the
  distances are values of binary norm forms per level and dist(n) is not a quasi-polynomial of any period (Landau/Bernays and
  divisor bound: o(n^2) yet >> n^(2-eps)). D: dist_D(n) = (9n^2 + 38n + 24 + [n odd])/4 - delta(n) with the first part proved
  (mirror orbits) and delta(n) small accidental coincidences in Z[sqrt5] (0 for n <= 6, at most 22 to n = 80): OPEN, obstacle
  named in results/distances.md.

FILES: scripts/shell_counts.py, formulas.py, dist_structure.py, angle_seq_20dec.py (copy), layer2.py (copy);
results/distances.md, counts.json, counts-run.log, formulas.json, formulas-run.log, dist_structure.json,
dist_structure-run.log, whole_shells_R1.json (copy of the 21 Dec terms, the control).
