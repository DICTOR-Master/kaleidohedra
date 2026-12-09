# Dehn-zero sweep, part 1: the golden zonohedra, classified (DICTO 9 Dec 2026: "let's have some other Dehn zero examples that don't tile space"; then "so classify the golden zonohedra completely")

With Claude (Anthropic). Exact arithmetic in Q(√5) (scripts/q5.py); all runs on the compute host; every script ends with a conditional FINAL ok.

Known before this study: Dehn-zero solids that do not tile are plentiful (prisms, polycubes, the Dehn-zero tetrahedra of Chentouf–Sun,
arXiv:2312.01654); tiles have Dehn invariant zero (Debrunner 1980). New here: a COMPLETE classification inside one natural family, the
zonohedra on the five-fold axes of the icosahedron. Question answered: which of them have Dehn invariant zero, and which tile space.

## The family
Z(S, l) = the sum of the segments [−l_i v_i/2, l_i v_i/2] for i in S, where S is a set of at least 3 of the six five-fold axes
v = (0, 1, ±φ), (1, ±φ, 0), (±φ, 0, 1) and l_i > 0 (two generators on one axis add up, so this is every zonotope with generators on
five-fold axes). Equal lengths give Fedorov's four golden isozonohedra and their rhombohedra: the prolate and oblate golden rhombohedra (3
axes), Bilinski's dodecahedron (4), Fedorov's rhombic icosahedron (5), Kepler's rhombic triacontahedron (6). The rhombic enneacontahedron
is NOT in the family (its 10 zones are the three-fold axes).
Listed members: lengths 1 or φ, up to rotation, reflection and scale: 28 (3 axes: 6; 4 axes: 8; 5 axes: 7; 6 axes: 7). The theorem
holds for ALL positive lengths: dihedral angles depend only on the axes, and no proof below uses lengths.

## Theorem
Among the zonohedra whose generators lie on the six five-fold axes of the icosahedron (any number ≥ 3 of axes, any positive lengths):
(1) every one has Dehn invariant zero;
(2) those on 3 or 4 axes (golden parallelepipeds, Bilinski type) tile space by translations;
(3) those on 5 axes (rhombic icosahedron type) and on 6 axes (rhombic triacontahedron type) do not tile space by congruent copies (mirror
copies allowed, periodic or not).
So the Dehn-zero non-tilers of the family are exactly the members on 5 or 6 axes; on equal lengths: the rhombic icosahedron and the
rhombic triacontahedron.

### Proof
(0) No three of the six axes are coplanar (checked), so every face is a parallelogram on two axes and the belt of axis g has 2(k − 1) faces
(k = number of axes). Projected along a five-fold axis g, the other five axes fall on five lines at 36° to each other (the five-fold
rotation about g), so the belt of g projects to a polygon with edge directions among those lines and every dihedral angle at an edge
parallel to g is a multiple of 36° (checked exactly: cos² in Q(√5) and the sign, every edge of all 28 members).
(1) Every dihedral angle is a rational multiple of π, so D = Σ length ⊗ angle = 0. (Also classical: a zonotope dissects into
parallelepipeds.)
(2) A zonotope tiles by translates iff every belt has 4 or 6 faces (Venkov 1954, McMullen 1980). k = 3, 4: belts of 4, 6.
(3) k = 6: every belt is a decagon with all angles 144°. Round a generic point of an edge the other pieces fill 216° with lune tips
(angles of the piece) and 180° (a point inside a face); 216 is no sum of 144s and 180s, so no edge point exists: no tiling (the local
edge-angle count, Chentouf–Sun Prop. 2.3).
k = 5: each belt is an octagon with angles 144, 144, 144, 108 (twice): per piece, in every zone, 2 edges at 108° and 6 at 144°, all of
that zone's length. Then 360 − 108 = 252 = 108 + 144 and 360 − 144 = 216 = 108 + 108 are the only fillings (no 180), so every generic edge
point of a tiling is surrounded by exactly three pieces with angles 108, 108, 144, each with an edge on that line. Edge balance: let N(R)
be the number of pieces meeting the ball of radius R, d the diameter, a the sum of the zone lengths. The 144° edge points of pieces inside
B_R each carry two 108° tips of pieces meeting B_(R+d), and each 108° point carries one 144° tip, so 2a·N(R + d) ≥ 2 · 6a·N(R − d),
i.e. N(R + d) ≥ 6 N(R − d) for every R: exponential growth, against N(R) = O(R³). No tiling. ∎

Controls (through the same code): cube (6 faces, 90°, 24 heptahedra, 1 kind) and RD (12 faces, 120°, 48, 1) pass the local test and tile;
the RT reproduces study 2026-12-08-rt-pyramid (144° only; 120 heptahedra, 1 kind, 60 + 60); the three-axis members split into exactly two
line classes, prolate (angles 72, 108) and oblate (36, 144).

## Classification table (scripts/golden_zono.py, logs/golden_zono.log, data/golden_zonohedra.json; FINAL ok)
Axes a–f are the six five-fold axes in the order above; lengths along them. Dehn: zero for all 28 (every angle a multiple of 36°).
Heptahedral cut: coned from the centre, each face split at its centre, each cone cut as in #126 (pieces = 4 × faces); kinds by the
exact Gram matrix (mirror images together); every kind of every member is chiral, in equal numbers of both hands.

| # | member | axes | lengths | faces | dihedral angles | tiles? | proof | heptahedral cut (pieces, kinds) |
|---|---|---|---|---|---|---|---|---|
| 1 | prolate golden rhombohedron | a b c | 1 1 1 | 6 | 72, 108 | yes | translations (parallelepiped) | 24, 2 (12 + 12) |
| 2 | prolate type | a b c | 1 1 φ | 6 | 72, 108 | yes | translations | 24, 6 |
| 3 | prolate type | a b c | 1 φ φ | 6 | 72, 108 | yes | translations | 24, 6 |
| 4 | oblate golden rhombohedron | a b e | 1 1 1 | 6 | 36, 144 | yes | translations | 24, 2 |
| 5 | oblate type | a b e | 1 1 φ | 6 | 36, 144 | yes | translations | 24, 6 |
| 6 | oblate type | a b e | 1 φ φ | 6 | 36, 144 | yes | translations | 24, 6 |
| 7 | Bilinski's dodecahedron | a b c d | 1 1 1 1 | 12 | 72, 108, 144 | yes | translations (belts of 6) | 48, 6 |
| 8 | Bilinski type | a b c d | 1 1 1 φ | 12 | 72, 108, 144 | yes | translations | 48, 12 |
| 9 | Bilinski type | a b c d | 1 φ 1 1 | 12 | 72, 108, 144 | yes | translations | 48, 12 |
| 10 | Bilinski type | a b c d | 1 1 φ φ | 12 | 72, 108, 144 | yes | translations | 48, 6 |
| 11 | Bilinski type | a b c d | φ φ 1 1 | 12 | 72, 108, 144 | yes | translations | 48, 6 |
| 12 | Bilinski type | a b c d | 1 φ 1 φ | 12 | 72, 108, 144 | yes | translations | 48, 24 |
| 13 | Bilinski type | a b c d | 1 φ φ φ | 12 | 72, 108, 144 | yes | translations | 48, 12 |
| 14 | Bilinski type | a b c d | φ φ 1 φ | 12 | 72, 108, 144 | yes | translations | 48, 12 |
| 15 | rhombic icosahedron (Fedorov) | a b c d e | 1 1 1 1 1 | 20 | 108, 144 | NO | edge balance (1 : 3 vs 2 : 1) | 80, 4 (20 each, 10 + 10) |
| 16 | rhombic icosahedron type | a b c d e | 1 1 1 1 φ | 20 | 108, 144 | NO | edge balance | 80, 20 |
| 17 | rhombic icosahedron type | a b c d e | 1 1 1 φ φ | 20 | 108, 144 | NO | edge balance | 80, 20 |
| 18 | rhombic icosahedron type | a b c d e | 1 1 φ φ 1 | 20 | 108, 144 | NO | edge balance | 80, 20 |
| 19 | rhombic icosahedron type | a b c d e | 1 1 φ φ φ | 20 | 108, 144 | NO | edge balance | 80, 20 |
| 20 | rhombic icosahedron type | a b c d e | 1 φ φ 1 φ | 20 | 108, 144 | NO | edge balance | 80, 20 |
| 21 | rhombic icosahedron type | a b c d e | 1 φ φ φ φ | 20 | 108, 144 | NO | edge balance | 80, 20 |
| 22 | rhombic triacontahedron (Kepler) | a–f | 1 1 1 1 1 1 | 30 | 144 | NO | local test (216) | 120, 1 (60 + 60) |
| 23 | RT type | a–f | 1 1 1 1 1 φ | 30 | 144 | NO | local test | 120, 6 |
| 24 | RT type | a–f | 1 1 1 1 φ φ | 30 | 144 | NO | local test | 120, 15 |
| 25 | RT type | a–f | 1 1 1 φ φ φ | 30 | 144 | NO | local test | 120, 10 |
| 26 | RT type | a–f | 1 1 φ φ 1 φ | 30 | 144 | NO | local test | 120, 10 |
| 27 | RT type | a–f | 1 1 φ φ φ φ | 30 | 144 | NO | local test | 120, 15 |
| 28 | RT type | a–f | 1 φ φ φ φ φ | 30 | 144 | NO | local test | 120, 6 |

Heptahedral rescue of the non-tilers: each is built from #126 heptahedra (plus vertex stars, filled by the shell rule as in the RT study),
and each heptahedron fills space with its mirror image, its flip (#126, Corollary 2). Rhombic icosahedron: 80 heptahedra of 4 kinds, every kind chiral,
10 + 10 of each. RT types with φ lengths: 6, 10 or 15 kinds, all chiral.

## Prior art (searched 9 Dec 2026; library first, then web; "new" means only "not found in the sources checked")
Opened: Grünbaum, "The Bilinski dodecahedron and assorted parallelohedra, zonohedra, monohedra, isozonohedra and otherhedra" (2010, library
PDF): Fedorov's enumeration of the golden isozonohedra (T, F, B, Ho, Ha), zone deletion T → F → B → rhombohedra; B is a parallelohedron.
Hafner–Zitko, Visual Mathematics 4(2) 2002 (library saved copy): the two rhombohedra and Bilinski's dodecahedron "can fill the space"
(Fedorov parallelohedra); RT only an open aggregation. Wikipedia "Rhombic icosahedron", MathWorld "Rhombic Icosahedron": no dihedral angles,
no tiling statement. Chentouf–Sun arXiv:2312.01654 (local edge-angle test, Prop. 2.3; credited). Web searches (rhombic icosahedron
space-filling / does not tile / isometries): vZome packings of rhombic icosahedra with filler cells only.
Link-only (not opened): Shephard, "Space-filling zonotopes", Mathematika 21 (1974); McMullen, "Convex bodies which tile space by
translation", Mathematika 27 (1980); Coxeter 1962 (zonohedra by projective diagrams); Bilinski 1960 (Über die Rhombenisoeder).
Classical: not tiling by TRANSLATIONS for 5 and 6 axes (Venkov–McMullen; Fedorov's five parallelohedra); the RT does not tile (144°).
Not found in the sources checked: the statement that the rhombic icosahedron (and its unequal-length relatives) does not tile space by
congruent copies, the edge-balance proof, the complete classification of the five-fold-axis zonohedra by Dehn invariant and tiling, and
the heptahedral cuts.
Library fault found: papers/MANIFEST.json, entry Hafner-Zitko-2002, "why_it_matters" says the rhombic icosahedron fills space; the source
says the first three of its list (prolate and obtuse rhombohedra, Bilinski's dodecahedron) do. Not edited here (reported).

## Not done in this part (the rest of the sweep, queued)
Centre pyramids of the golden zonohedra; zonohedra mixing five-fold with three- or two-fold axes; DICTO's own solids (app registry,
Aequi, heptahedral-sphere pit pieces). No other Dehn-zero non-tilers are claimed here.

## Files
scripts: q5.py (Q(√5)), golden_zono.py (classification, controls), figs.py (scenes, house three.js renderer), shots.sh (Playwright frames),
compose.py (card); logs: golden_zono.log, figs.log, compose.log; data: golden_zonohedra.json (every member: axes, lengths, faces, zones,
angles, belts, local test, lengths per angle, verdict, proof, heptahedral kinds); renders/cards/golden-zonohedra.png (= Documents/
papers-to-read/RENDER-dehn-zero-nontilers-0912.png). Not committed (regenerated by the scripts): data/golden_zonohedra_geo.pkl,
renders/html, renders/shots.
Run order (compute host): golden_zono.py, figs.py, `PLAYWRIGHT_DIR=… ./shots.sh family`, compose.py.

## Paper (draft 3 of papers/2026-12-09-centre-pyramids, now "Which Golden Zonohedra Fill Space", 9 Dec 2026)
DICTO 9 Dec: draft 2's cube/RD centre-pyramid framing was a straw man; the paper is now theorem-led on this classification.
scripts/paper_checks.py (exact, Q(sqrt5); logs/paper_checks.log FINAL ok): the projection lemma (along any five-fold axis the other five
fall on five lines at 36 deg steps: cos^2 (3 ± sqrt5)/8, five pairs each), hence the belt angles for every k (k = 5: 144, 144, 144, 108 twice;
k = 6: all 144); the angle arithmetic 216 = 108 + 108 only, 252 = 108 + 144 only, 216 no sum of 144s and 180s; the ball-count constant
6^m > (m + 2)^3 first at m = 3. The rigorous edge count (paper, Theorem 1): generic edge points (countable exceptions), the local filling
lemma, sum_T len(A(T) ∩ B_R) = 2 sum_T len(B(T) ∩ B_R), giving N(R) >= 6 N(R - d), against volume.
scripts/paper_figs.py (scenes, logs/paper_figs.log FINAL ok: 40 edges, 10 at 108 and 30 at 144, every zone 2 + 6; 80 heptahedra, 4 kinds
of 20; data/paper_figs.json), shots via `PLAYWRIGHT_DIR=… ./shots.sh paper`, scripts/paper_compose.py (logs/paper_compose.log FINAL ok;
cards fig-family.png, fig-angles.png with the belt octagon drawn from exact coordinates and its angles asserted, fig-cut.png). Python on the
compute host: a venv with numpy and PIL. Card golden-zonohedra.png: wording corrected (a heptahedron fills space with its mirror image,
not alone).
Draft 4 (referee report, 9 Dec): paper_checks.py also checks the axis orbits (20 triples: two orbits of 10, a b c prolate, a b e oblate;
4- and 5-sets one orbit each). Credit correction found on reading Chentouf–Sun (arXiv:2312.01654) Section 2.3: their Proposition 2.11 /
Lemma 2.12 are the edge-length count by configurations (with linear programming); our edge balance is that method applied to the rhombic
icosahedron with explicit constants, credited so. The local edge observation is theirs after Sommerville 1922 (Section 2), not Prop. 2.3.
Dehn invariant zero of every zonohedron is classical (parallelepiped dissection; Wikipedia "Dehn invariant"). Heptahedron kinds are exact
congruence classes over all pieces (golden_zono.py hepta_cut), not orbit counts. Edge length of a generator: l·√(φ + 2).

## Draft 5 (9 Dec, DICTO on draft 4: "zonohedra too short not enough figures")
scripts/mixed_zono.py (logs/mixed_zono.log FINAL ok; data/mixed_zonohedra.json, data/mixed_geo.pkl): the open case of mixed axes. The 31
axes of the icosahedron (6 five-fold, 10 three-fold, 15 two-fold); per member: belts (exact), angles (cos^2 exact in Q(sqrt5), values as
certified arb balls, python-flint), translation test (belts 4/6), local test (near-misses kept, so conservative), edge balance in cone form
(paper Lemma 5: rational u with u.n_c <= 0, u.z_g >= 0, some > 0, verified exactly; excludes tilings for ALL lengths).
THEOREM 3 (paper): generators on j >= 2 five-fold axes plus ONE three- or two-fold axis h, any lengths: 41 choices up to rotation, 3 flat,
38 solids; tiles iff j <= 3, or j = 4 and h = meet of the plane of two of the five-fold axes with the plane of the other two (8
parallelograms + 4 hexagons, elongated-dodecahedron type): 23 tile; 15 do not (5 local test, 10 Lemma 5). Dehn zero (belt sums); angles
not rational multiples of pi, over all 38 solids exactly six: 31.72, 58.28, 63.43, 116.57, 121.72, 148.28 = beta, 90 - beta, 2 beta,
180 - 2 beta, 90 + beta, 180 - beta with tan beta = 1/phi (one argument: cos^2 2beta = 1/5); every angle is exactly p + s beta (p a multiple
of 18 or 30, |s| <= 2), so every kept configuration is an exact identity (checked). Controls: golden family = Theorem 1 (five axes u = (-1, 1)); cube, RD,
hexagonal prism, truncated octahedron, Bilinski, rhombohedra: local test passes, no u (negative control). Ten three-fold axes alone: 90
faces (rhombic enneacontahedron; no five-fold generator: draft 4's open line was wrong there, corrected).
BLOCKER beyond: all 2090 mixed sets of five axes: 4 flat, 272 T, 1497 L, 273 B, 44 OPEN (local test passes and for some lengths the tile's
edge-length vector lies in the configuration cone).
scripts/paper2_figs.py (scenes, checks: lattice |det| = volume exactly, RT pair gap 72, RI triple wedges 144 + 108 + 108, belts 4/6/8/10,
mirror pairs same Gram class other hand, cut corners 1/27 exactly), shots `PLAYWRIGHT_DIR=~/k-research ./shots.sh paper2`,
scripts/paper2_compose.py (cards fig-belts, fig-patches, fig-edges, fig-balance, fig-mirror, fig-rtcut, fig-mixed; section angles
measured and asserted), scripts/paper2_tables.py (Tables 2, 3; u re-verified). All FINAL ok. Run order: mixed_zono.py, paper2_figs.py,
shots, paper2_compose.py, paper2_tables.py. Draft PDF: papers-to-read/DRAFT-golden-zonohedra-0912-1343.pdf (16 pages).

## Draft 6 (9 Dec, independent referee on draft 5: Theorem 3 proved as stated)
Lemma 5 = Chentouf-Sun Corollary 2.13 (certificate form, stated for tetrahedra; via Lemma 2.12 and Farkas); ours: direct growth-count proof
for any polyhedron, edges classed by angle, one u for all lengths of a zonohedron. mixed_zono.py now: angles of all 38 solids (T members
too; control: no T member fails the local test or gets a u), exact p + s beta forms, exactness of kept configurations; census: of the 44
open, 14 certified by an exact Farkas dual (mu_c >= 0, l_g >= 1, sum mu n = sum l z; already for equal edge lengths), 30 float only.
paper2_figs.py: sections now EXACT in Q(sqrt5) (convex, through the edge point; the 144 section of Fig 4(d) is genuine, 10 corners);
corners scene view keeps all three cut corners clear. paper2_compose.py: section polygons checked inside their panel; Fig 10 heading.
paper2_tables.py: Table 3 row ids and belts; Table 4 (n_c, z_g for the 10 Lemma 5 rows).
