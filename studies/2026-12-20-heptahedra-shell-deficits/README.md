# Shell deficits of the DICTO Heptahedra clusters (3D pilot, 20 Dec 2026)

> **SUPERSEDED 21 Dec 2026 (DICTO decision 1a):** the shells here leave out #126's turned window fillers (Theorems 7(b), 8: "skin d ... the filled shell"). Terms, counts and worksheets from this study are NOT DICTO's construction and must not be used or submitted. Whole-shell recompute: studies/2026-12-21-heptahedra-whole-shells.


PURPOSE: the 3D reading of DICTO's OEIS idea (20 Dec: "an oeis sequence based on a 2d reading of the angles of my DICTO Heptahedron
how each shell of each platonic solid adds up to 360 degrees starting from the core outwards and including the pits/ spikes";
"counting upwards a few degrees at a time getting infinitely smaller divisions"; after the 2D face-ring pilot
(studies/2026-12-20-heptahedra-face-rings) he agreed "yes do the 3d trial too"). The 3D form of "adds up to 360°" is Descartes'
theorem: at every corner of a closed polyhedral surface the deficit is 360° minus the sum of the face angles there, and the deficits
add to 360° × Euler characteristic = 720° × (1 − tunnels). A pilot for DICTO to see the data and choose the terms; not a submission.

METHOD: clusters exactly as in studies/2026-11-30-heptahedron-spacefiller (layer2.py / shells_deep.py): a piece is the tetrahedron
(centre corner O) with its three other corners cut at a third of each edge; shell n+1 = for every piece of shell n and each cut corner
X, a copy moved by (2/3)(X − O), duplicates removed. Counts per shell (n+1)(n+2)/2 × body, as in that study. Coordinates exact in
Q(√5) (uniform scale, irrelevant to angles). The outer surface of body + shells 1..n (n = 0..7) is found without mesh booleans:
every piece face is grouped by its exact plane; faces of opposite orientation cancel (identical polygons at once, partial overlaps by
exact convex clipping); T-junctions are inserted; half-edges are paired; at each vertex the cycle of face corners is followed and
coplanar neighbours merged, so a corner is a point neither inside a flat region nor inside a straight edge. Each corner gets the
deficit (spike > 0, pit < 0, flat = 0) and a shape (convex: all its edges are ridges; dimple: all are valleys; else saddle).
Shell pieces touch earlier pieces partly along faces and partly only along edges (non-manifold edges, D n = 7: 10080 half-edges).
Two readings: CLOSED (the union as a closed set: pieces touching along an edge stay joined; main table) and OPENED (those edge
contacts opened). Exact forms: each face angle is a rational number of degrees or ± arccos √c, c in Q(√5); integer relations
between these were found by PSLQ at 40 digits and checked to 1e-30; all are complement / half / double-angle identities
(D: arccos √(1/2 − √5/6) = 90° − α/2, arccos √(2/3 − 2√5/15) = 90° − β; I: arccos √(1/2 − √5/10) = 90° − α/2;
C: arccos √(2/3) = 90° − α, arccos(1/3) = 180° − 2α; T: arccos(1/3) = 2α). Bases: D α = arccos √(5/9) = 41.8103°,
β = arccos √(1/3 + 2√5/15) = 37.3774°; I α = arccos √(1/5) = 63.4349°; C α = arccos √(1/3) = 54.7356°;
T α = arccos √(2/3) = 35.2644°; O none (all angles whole degrees).
Scripts: scripts/shell_deficits.py (clusters, surface, corners), scripts/check_log.py (control), scripts/post.py (exact forms,
summary), scripts/check_tunnels.py, scripts/fig_deficits.py (page). Results: results/deficits_<solid>.json, results/table.json,
results/summary.txt (every ring, both readings, every deficit value with count and exact form), results/run.log.
Page: figures/heptahedra-shell-deficits-pilot-2012-0606.pdf. Job hsd-deficits7 (dbbjob), FINAL ok.

CHECKS (all 80 surfaces, FINAL ok): total deficit = 360° × χ (error below 1e-31; exact because each polygon's angles add to
180° × (sides − 2)); every half-edge paired; every vertex cycle closed; one outer surface in every ring, no inner cavities;
core solid angles add to 4π.

CORE: N pieces meet at the centre, each with solid angle 4π/N (= 720°/N in the deficit measure): D 60 → 12°, I 20 → 36°,
C 24 → 30°, T 4 → 180°, O 8 → 90°.

RESULTS (closed reading; ring n = 0..7: corners; spikes/pits; distinct deficits; tunnels)
- D: corners 212, 932, 2402, 4862, 8552, 13712, 20582, 29402; pits 120 → 27000; distinct 5, 13, 16, 16, ...; smallest |deficit|
  2.7547° = 2β − 72° throughout. Values: −486.87 (= −720° + 2α + 4β), −368.57, −252, −216, −210.49, −201.62, −146.75, −113.81, −36,
  −30.19 (= α − 72°), 2.75, 135.74 (= 360° − 6β), 150.95 (= 360° − 5α), 201.62, 210.49, 243.43.
- I: corners 72, 312, 802, 1622, 2852, 4572, 6862, 9802; distinct 2, 6, 9, 9, ...; smallest 3.4349° = α − 60°. Values −366.87,
  −339.39, −240, −123.43, −106.26, 3.43, 42.83 (= 360° − 5α), 106.26, 169.70.
- C: corners 62, 302, 818, 1706, 3062, 4982, 7562, 10898; distinct 4, 12, 15, 15, ...; smallest 19.4712° = 2α − 90°.
- T: corners 16, 64, 162, 326, 572, 916, 1374, 1962; distinct 2, 6, 8, 8, ...; smallest 31.5863° = 6α − 180°.
- O: corners 24, 96, 256, 536, 968, 1584, 2416, 3496; distinct 1, 3, 6, 6, ...; values −420, −240, −180, −150, 30, 90 (degrees).
- Tunnels (closed) = N·n(n+1)(4n+5)/12 in all 40 rings (D 0, 90, 390, 1020, 2100, 3750, 6090, 9240); opened reading: the same
  numbers one shell later (check_tunnels.py). Observed fit, not proved.

DICTO's "infinitely smaller divisions": NOT seen. The list of deficit values is complete by n = 2 (closed; n = 3 opened) for every
solid and the smallest |deficit| is the body's. Counts of corners and tunnels grow (cubically); the values do not refine.
SURPRISES: (1) the deficit is intrinsic: dimples (pits by shape) have POSITIVE deficits, and every negative-deficit corner is a
saddle; the D, I and C surfaces have no convex corner at all in the closed reading. (2) Shells touch the inner pieces along whole
edges, making many tunnels: genus N·n(n+1)(4n+5)/12. (3) The 2D face rings broke into islands; in 3D the cluster is always one
connected surface.
OPEN (for DICTO): which term (corner counts, spike/pit counts, distinct values, tunnels); closed or opened reading.
