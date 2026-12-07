# EKP cell as a fair die (DICTO 7 Dec 2026)

Question (DICTO): can the Euclid–Kepler–Pacioli cell (#8) be a fair die? Fairness as in #35: every face subtends the same solid
angle 4π/N from the centre. Script `scripts/ekp_fair.py` (double precision, brentq), run on the compute host.

| line (EKP orientation, pyritohedral) | faces | fair at |
|---|---|---|
| CONTROL cube at 1 + octahedron |x|+|y|+|z| <= mu | 14 | mu = 1.756582135945 (matches fair_line.py co = Lucky 7 to all printed digits) |
| dodecahedron at 1 + cube faces at mu | 18 (12 + 6) | mu = 0.962978964170, spread 1e-16 |
| dodecahedron at 1 + octahedron faces at mu (normal distance) | 20 (12 + 8) | mu = 0.974154205934, spread 7e-16 |

Both EKP lines have exactly one fair member with all faces present on mu in [0.5, 3]. Status: FLOAT ONLY. Before any claim:
exact values (high precision + minimal polynomial, as fair_line.py does), face shapes, and a prior-art check (fair d18/d20 designs).
With Claude (Anthropic).

## Our own catalogue first (DICTO: "what about our own catalogue")
Both dice are ALREADY in our catalogue: study 2026-11-18-fair-32-die, Part 6 (mixed lines, 18 Nov 2026).
- dodecahedron + cube (18 faces) = C∩D, mu_f 1.0384442830 (cube at 1) = 1/0.962978964170 here. Exact: minimal polynomial of mu
  degree 48 (Part 7, exact_cd.py).
- dodecahedron + octahedron (20 faces) = O∩D, mu_f 1.0265315223 = 1/0.974154205934 here. Exact: R/r = 8 - 3√5,
  mu² = (65 - 22√5)/15; theta = π/5.
New here is only the reading: these are the fair dice of the EKP cell (#8): the cell's dodecahedron with its own cube or octahedron
in Euclid's position. Job ekpexact (cross-check) left to finish; no new claim.

## Heptahedra on the two dice (DICTO 7 Dec: "heptahedra is exactly what I would like to tentatively explore")
#126 cut on the centre tetrahedra (centre, face centroid, two neighbouring corners); every piece fills space by #126 Corollary 2.
Link: fairness = every face's group of pieces subtends the same solid angle 4π/N at the shared kept corner (the centre).
scripts/ekp_dice_build.py (FINAL ok): d18 dodecahedron+cube: 32 corners, 48 edges, faces 4 and 6; 96 heptahedra in 6 kinds
(12, 12, 12, 12, 24, 24; mirror images counted together). d20 dodecahedron+octahedron: 36 corners, 54 edges, faces 3 and 7;
108 heptahedra in 4 kinds (12, 24, 24, 48). Shells: job ekpshells (3 shells per die, dodecahedron control), running.

Cross-check job ekpexact (FINAL ok, control Lucky 7 to 1e-141): d20 mu² root of 361x² − 390x + 45 (= catalogue (65 − 22√5)/15
after inverting the scale); d18 PSLQ returned a degree-12 relation with 9-digit coefficients at 140 digits: treated as SPURIOUS,
the catalogue's resultant computation gives degree 48 for mu (Part 7). R² (x² − 30x + 45) is only the dodecahedron's own corner radius.

## Gap (d) of the stellation cycle (DICTO 7 Dec: "concordance gaps for solids or stars to fill a position in a cycle")
Gap (d) (#42; studies/2026-11-25-stellation-cycle): a solid between D0 and the Sunstar's hull touching both, ideally at a phi-step.
scripts/gap_d_fit.py (float, D0 and Sunstar exactly as in that study's gaps.py): each fair die, scaled about the centre, fits for a
RANGE, so it touches only one side at a time:
- d18: D0 inside from 1.220764470 x D0's inradius (touching 12 non-cube corners); inside the hull up to 1.666666666 (= 5/3?) (8 die corners on the hull).
- d20: D0 inside from 1.291796068 x (touching the 8 cube corners); inside the hull up to 1.788854381 (= 4/√5?) (12 die corners on the hull).
No end is a phi-step (log_phi 0.41, 1.06, 0.53, 1.21). Answer: neither fair die closes gap (d). A die touching both needs one more
free parameter than a fair die of fixed shape has. The 5/3 and 4/√5 recognitions are float guesses, not checked.
Nested pair (DICTO: "one in and one out"; scripts/gap_d_pair.py, float): inner die touching D0, outer die touching the hull.
Inner d18 (1.6802) in outer d20 (2.4621): inner could grow to 1.9060, so room is left. Inner d20 (1.7780) in outer d18 (2.2940):
inner could grow to 1.8791, so room is left. Neither order makes the dice touch each other: the pair does not close gap (d).

## Reverse-engineering gap (d) (DICTO: "reverse engineer the gaps to seed the solid that is required")
scripts/gap_d_seed.py: every polyhedron from the cycle's plane directions under Th (orbits five-fold 12, three-fold 8 + 12,
two-fold 6 + 24), each orbit absent or at phi^k x its ladder base (D0 inradius, I0 inradius, midsphere phi), k = -1..3:
**0 polyhedra** hold D0 and sit inside the Sunstar's hull touching both. Positive control (gap_d_control.py, FINAL ok): the known
octahedron |x|+|y|+|z| <= 3 (off the ladder, 3/phi^2) passes the same tests. The k range is effectively complete: k <= -1 cuts into
D0 in every orbit, and k >= 2 puts the planes outside the hull (radius at most 3.32), so they act as absent.
**Result (float, scoped):** with the cycle's planes under Th at phi-step distances, gap (d) cannot be closed by one convex solid.
The fit needs the off-ladder factor 3 (as the octahedron shows). To release: exact containment in Q(sqrt5) and a check of the
k <= -1 / k >= 2 argument per orbit; scope excludes chiral T solids, other plane directions, and non-convex stars.

## Gap (d) by a Vacuus-Solid (DICTO: "maybe a Vacuus could fit")
scripts/gap_d_vacuus.py (definition #123 §3: tips c_f = lam n_f/d_f, pits to the tips, t* = deepest pits missing D0): 0 fits.
Diagnostic (gap_d_diag.py, FINAL ok): of 1023 phi-step hulls, 575 hold D0, 414 lie inside the Sunstar's hull, and **none touches the
hull**. So the obstruction is the OUTER side: no phi-step plane of the cycle meets the Sunstar's hull from inside. Pits (inner
freedom) cannot help; the inner side was never the problem. A shape that reaches outward (spikes: a Vacuus-Polaris or a stellation,
#123 §7) from a phi-step core is the natural next test.

## Shells (job ekpshells, 7 Dec, FINAL ok)
Both dice's heptahedra grow by DICTO's shell rule with NO collisions through shell 3 (regular dodecahedron control clean):
- d18: core 96; shells 288, 576, 960 new (= 96 x 3, 6, 10); 1920 total.
- d20: core 108; shells 324, 648, 1080 new (= 108 x 3, 6, 10); 2160 total.
Same triangular-number law as the dodecahedron (60 x) and the Penta-die (360 x).

## Gap (d), polar search and the root cause (DICTO: "polar reverse the dice and the Vacuus-Solids")
Polarity in the cycle's sphere (radius phi) turns phi-step planes into phi-step corners; the Vacuus-Solid's polar is the
Vacuus-Polaris (#123 §7). scripts/gap_d_polar.py: hulls of phi-step corners on the cycle's axes (7775 combinations): 767 inside the
Sunstar's hull, 498 of those hold D0, **0 touch the hull**.
Root cause (gap_d_axes.py): the Sunstar's hull crosses every axis of the cycle OFF the ladder, at (float recognitions, unchecked)
five-fold 1.527864046 (6 - 2√5?), three-fold (8) 5/3, three-fold (12) 4/√5, two-fold (6) 3/φ, two-fold (24) 1.888543820 x base;
its faces lie at 3/φ and 5/φ² x the plane bases, plus 12 faces (distance 2√2) in directions outside the cycle's 31.
So neither planes nor corners on the phi ladder can touch it: the Sunstar lives on a scale of 3 and 5, not of φ. This explains
why gap (d) needs the off-ladder octahedron (factor 3). Status: float, scoped (convex; cycle directions under Th; k = -1..3).

## The space itself: harmonics and sonar (DICTO: "maybe the space itself is an expression of something valuable"; "harmonic and spherical sonar")
scripts/gap_d_harmonic.py (FINAL ok; quadrature 160 x 320, volume agrees to 2e-5 relative): the space = hull(Sunstar) − D0,
volume 100.19 (hull 114.6667 [344/3?] − D0 14.4721), 87.4% of the hull.
Harmonic fingerprint of its angular mass, split into the icosahedral average (120 elements) and the rest (cubic, Th only):
apart from the constant term (l = 0, 98.6% of the power), the SHAPE of the space is ~91% cubic: cubic power at l = 4 (0.0049),
6 (0.0010), 8 (0.0059), 10, 12, 16; icosahedral only at l = 10, 12, 16 (0.0012 together). The strongest terms are l = 4 and 8,
which an icosahedral shape cannot have. Sonar (echo delay = thickness along each ray): thinnest 1.156 along the cube diagonals
(D0's cube corners, nearest the hull), thickest 1.824 towards (0.30, 0.30, −0.90). Figure figures/gap_d_harmonic.png.
Reading: the space between the φ ladder (D0) and the Sunstar is where cubic order meets icosahedral order; its shape is almost
entirely the cubic signal. Float; exact volume and the cubic share's exact form not yet derived.

## Cubic-icosahedral Vacuus (DICTO: "so a cubic icosahedral Vacuus perhaps")
The planes shared by cubic and icosahedral order are the 3 coordinate planes = one Pacioli triple (one of the icosahedron's 5
perpendicular mirror triples; study 2026-11-24-vacuus-build-renders, render pacioli15). They are the whole Vacuus of the octahedron
(every octahedron edge lies in one), and the only fit of gap (d), the octahedron |x|+|y|+|z| <= 3, has exactly this Vacuus; the
Sunstar keeps only these 3 of the 15 mirrors (stellation-cycle study). Reading (new; facts already exact): the fit for the space where
the two orders meet is the solid whose Vacuus is the meeting of their mirrors. Home: #8 beside the Pacioli paragraph, or the
stellation-cycle write-up (DICTO decides).

## The octant pieces (DICTO: "do the octants have a form? is it a kind of invisible void Vacuus?")
scripts/gap_d_octant.py (FINAL ok; a printed 'corner sets' flag was unconditional and has been removed: only the volume test is a check):
the three coordinate planes (Pacioli's planes = the octahedron's Vacuus) cut the space into 8 pieces of equal volume 12.524316
(x 8 = 100.194531 = the space). Equal volume is checked; congruence follows from Th (3-fold turn and coordinate reflections), not separately checked.
One piece: 13 outer faces on the Sunstar's hull (one triangle on the three-fold plane x+y+z = 5 (distance 5/√3), twelve quadrilaterals), 9
inner quadrilaterals facing D0, and 3 cut faces on the coordinate planes (each a pentagon outline minus a quadrilateral where D0
meets the plane). It is non-convex: a shell-like cap over one eighth of D0. Figure figures/gap_d_octant.png.
Reading: the cut faces carry no material: the octahedron's Vacuus planes divide the void into 8 equal rooms.

Names (DICTO 7 Dec 2026, settled): the space = **Frustruus (D0, Sunstar)**; its 8 parts cut by the octahedron's Vacuus planes = **Frustruus-Rooms**; 'sector' is kept for the 24 smallest symmetry pieces.

## Frustruus (D0, Sunstar), EXACT (job frustexact, scripts/frustruus_exact.py, FINAL ok; facets checked exactly against all points)
- Volumes: Sunstar hull 344/3; D0 10 + 2√5; **Frustruus 314/3 − 2√5** (= 100.19453); **Frustruus-Room 157/12 − √5/4** (= 12.52432).
- Where the hull crosses each cycle axis, as a multiple of the ladder base (exact; float guesses confirmed):
  five-fold 6 − 2√5 = 4/φ²; three-fold (8) 5/3; three-fold (12) 4/√5; two-fold (6) 3/φ; two-fold (24) 8√5 − 16 = 8/φ³.
  None is a power of φ: each carries an integer factor 4, 3 or 8, or a 5/3 or 4/√5. So the root cause of gap (d) is exact:
  the Sunstar's envelope sits on the cycle's axes at integer multiples of φ-steps, never on the φ ladder itself.

Names (DICTO, 7 Dec, settled): Frustruus (D0, Sunstar) is a **Cellular-Frustruus**; its parts are Frustruus-Rooms. (The open crystal-interface kind is the Network-Frustruus: study 2026-12-07-meteorite-interface.)
