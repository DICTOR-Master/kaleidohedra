# Face rings of the DICTO Heptahedra clusters (pilot, 20 Dec 2026)

> **SUPERSEDED 21 Dec 2026 (DICTO decision 1a):** the shells here leave out #126's turned window fillers (Theorems 7(b), 8: "skin d ... the filled shell"). Terms, counts and worksheets from this study are NOT DICTO's construction and must not be used or submitted. Whole-shell recompute: studies/2026-12-21-heptahedra-whole-shells.


PURPOSE: a pilot picture for DICTO's OEIS idea (20 Dec: "an oeis sequence based on a 2d reading of the angles of my DICTO
Heptahedron how each shell of each platonic solid adds up to 360 degrees starting from the core outwards and including the pits/
spikes"; reading A: "through a face each ring going outwards that is different is part of the sequence"; added: "counting upwards
a few degrees at a time getting infinitely smaller divisions"). Not a sequence submission: for DICTO to confirm the reading.

METHOD: clusters exactly as in studies/2026-11-30-heptahedron-spacefiller (scripts/layer2.py copied unchanged; shell rule of
shells_deep.py). One plane through the centre parallel to a face of the solid. Ring n = outer outline of the part of the section of
(body + shells 1..n) that holds the core; corners with interior angles; spike = convex corner (left turn), pit = reflex (right turn).
n = 0..7. Scripts: scripts/face_rings.py (sections, union, corners, exact labels, checks), scripts/analyse.py (islands inside/outside),
scripts/fig_rings.py (page + exact turn sums). Results: results/rings.json, results/summary.txt, results/run.log.
Page: figures/heptahedra-face-rings-pilot-2012-0540.pdf.

CHECKS (all rings, FINAL ok): union area = sum of the piece-section areas (pieces have disjoint interiors; guards the GEOS fault);
3000 random points per ring tested against the 3D pieces agree with the 2D union (section of the union = union of the sections);
every outline corner lies on a vertex of a piece section; every angle identified exactly; turns add to exactly 360° in every ring.
Exact forms: D, C, T, O angles are whole degrees. I: with beta = arccos sqrt((23+3 sqrt5)/32) = 15.5225°, all angles are
k·60° ± beta or k·60° ± beta/2 (proved: arccos sqrt((23-3 sqrt5)/32) = 60° - beta, arccos sqrt((9-3 sqrt5)/16) = 60° + beta/2).

RESULTS (ring n: corners / spikes / pits)
- D: 0-1: 10/10/0 (all turns +36°); 2-7: 50/30/20 (turns -90°×20, +36°×10, +90°×20). Differs only at 0 and 2: the core part
  stops growing at shell 2; outer shells appear only as separate islands (up to 129 at n = 7).
- I: 24/18/6, 52/36/16, 51/38/13, 60/42/18, 72/48/24, 116/70/46, 144/84/60, 204/118/86; every ring differs; turns from
  ±15.52°, ±44.48°, +67.76°, ±112.24°, -120°, -135.52°; many windows (up to 62) inside the ring.
- C: 16(n+1) corners, spikes 8n+12, pits 8n+4; turns -135°, -90°, +45°, +90°, +135°; every ring differs (counts grow by 16).
- T: 9/9/0, then 15/9/6 (n = 1-3), 39/29/10 (n = 4), 51/27/24 (n = 5-7). Differs at 0, 1, 4, 5.
- O: 6/6/0 (n = 0-1), 30/18/12 (2-3), 54/30/24 (4-5), 78/42/36 (6-7): changes every second shell, +24 corners each time.

DICTO's "infinitely smaller divisions": NOT seen. The number of turns grows (I, C, T, O), but the turns come from a fixed finite
set per solid; the smallest turn stays D 36°, I 15.52° (44.48° at n = 3, 5), C 45°, T 30° or 120°, O 60°, through n = 7.
SURPRISE: the section of a cluster is not a set of closed nested rings: the shells meet the plane in many separate islands
(the windows of the shells), and for D, T, O the core part grows only every few shells or not at all.
OPEN (for DICTO): what the term is (corners, spikes/pits, or turn angles); whether islands should count; another plane.

## Pilot 2: angles round a corner axis (20 Dec 2026)
DICTO: "so the first part of the DICTO icosahedron sequence should be 0, 72, 144, 216, 288, 360"; "my cut was from counting round the
beams of my model at the very centre closest to central nodes, just select the most logical to reflect that kind of count".
METHOD: axis from the centre through one corner of the solid (I 5-fold, O 4-fold, D C T 3-fold); nodes = piece corners, beams =
piece edges; azimuth round the axis from the body node nearest the axis on the corner's side. Rings: (c) the beams at the centre
grouped by angle from the axis (cones), (b) nodes by distance from the centre (r²), (a) nodes by shell 0..7.
Scripts: scripts/beam_angles.py (job hfr-beams7, FINAL ok), scripts/fig_beams.py. Results: results/beams.json, results/beams-run.log.
Page: figures/heptahedra-beam-angles-pilot-2012-0557.pdf.
CHECKS: every ring's angle set is invariant under the corner rotation; centre-beam azimuths recomputed at 50 digits; the
icosahedron test (first cone of centre beams = 0, 72, 144, 216, 288) true. Numerical lesson: the axis must come from the unrounded
corner (a 1e-9-rounded axis tilts and breaks symmetry at shell 4+).
RESULTS
- I: (c) cone 63.43° (the five corners next to the axis corner): 0, 72, 144, 216, 288 (closing at 360) = DICTO's count; next cone
  116.57°: 36, 108, 180, 252, 324; then the opposite corner on the axis. (b) first sphere: all ten at multiples of 36°; then 50, 20,
  10, 50, ... angles. (a) shells: 50, 140, 300, 500, 820, 1200, 1560, 2120 angles; smallest gap 1.795° -> 0.00495°; sets not nested.
- D: (c) cones 0, 120, 240 / 60, 180, 300 (face-centre and corner beams), 6-angle cones at k·120° ± α, α = arctan √(27-12√5)
  = 22.24°. (a) 162 ... 8136 angles; smallest gap 0.254° -> 0.00028° (not every shell); not nested.
- C: (c) 0, 120, 240 / 60, 180, 300. (a) 36 ... 1080 angles; gap 8.21° -> 0.0647°, shrinking every shell; each shell holds the previous.
- T: (c) one cone: 0, 120, 240. (a) 9 (0, 30, 90, 120, 150, 210, 240, 270, 330), 24, 48, 72, 108, 150, 174, 240; gap 30° -> 0.293°;
  nested for shells 1-3 only.
- O: (c) 0, 90, 180, 270. (a) 12 (0, 90, ... ± arctan(1/2)), 32, 56, 88, 128, 184, 216, 296; gap 26.57° -> 0.40°; always nested.
DIVISIONS: by shell the divisions do get finer outwards for all five (smallest gap shrinks; every shell for I, C, T, O); the sets
refine (each holds the previous) for C and O always, T for shells 1-3, never for I and D. By distance (b) they do not: spheres
alternate between coarse sets (e.g. I 36°, 18°) and fine ones.
