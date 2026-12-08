# Gap B: the centre pyramid of the rhombic triacontahedron (Concordance G12 / R9; DICTO 8 Dec 2026, "1 and 3 go ahead")

With Claude (Anthropic). Exact arithmetic in Z[φ] (geom.py of study 2026-11-21-rt-pyramids-sat). All runs on the compute host; the 61-seed
search ran as the watched job rt-e2e17 (logs/rt-e2e17.log, FINAL ok). Representative sectors only: one piece, its edges and the wedges
round them; no shells.

Known before this study: the RT pyramid (apex at the RT centre, base a golden rhombus face) has Dehn invariant zero (RT dihedral 4π/5;
Dehn 1901; zero Dehn invariant is necessary for a tiling, Debrunner 1980), so Dehn does not forbid a tiling. Study 2026-11-21 found no
edge-to-edge tiling with all pieces parallel to one RT (class O) and no periodic tiling in 35 lattices (112 instances); its planned next step
was an exact edge-to-edge search over the 17 frames reached by one "swapped-end" move (report 2026-12-03, Top 10 item 10).

## Outcome: PROVED IMPOSSIBLE. The RT centre pyramid does not tile space.
Scope: every tiling of space by congruent copies (mirror copies allowed), periodic or not; edge to edge is NOT assumed (it is forced).

### Theorem
There is no tiling of space by congruent copies of the centre pyramid of the rhombic triacontahedron.

### Proof
(1) Angles. The dihedral angles are 72° at the four base edges, 72° at the two lateral edges to 5-fold corners and 120° at the two lateral
edges to 3-fold corners (exact, scripts/rt_lemma.py). Take a generic point x of an edge e of a piece p (on no vertex of any piece). On a
small sphere round x the pieces at x appear as lunes (x on an edge: tips at the two ends of that edge's direction, angle = dihedral) or
hemispheres (x inside a face). Round the tip u of p's lune the rest, 288° or 240°, is filled by other lune tips at u (72° or 120° each) and
by regions with u inside a boundary arc (180° each). 288 = 72a + 120b + 180c and 240 = 72a + 120b + 180c have only the solutions
(4, 0, 0) and (0, 2, 0). So no generic edge point lies inside a face of another piece, and every piece at x has an edge on the line of e.

(2) Edge to edge is forced. Let f be a face of p at e = [X, Y] and q the piece in the wedge beside f near X: q has an edge on line XY and a face
g in the plane of f, on the same side of the line. If q's edge ran past X, the other edge of f at X would enter the inside of g; if it
stopped at a point Z inside e, the other edge of g at Z would enter the inside of f. Both put an edge point inside a face, excluded by (1).
So q has the edge [X, Y] exactly.

(3) Face to face. g and f leave X in the same direction (else the edge at the smaller angle enters the inside of the other face, (1)), and
likewise at Y. A triangle and a rhombus cannot (rhombus angles at the ends of a side add to 180°, triangle angles to less), and two copies of
the same triangle, or of the same rhombus, with the same side and the same directions at both ends coincide. So g = f: the tiling is face to
face.

(4) The side triangle is scalene (squared edges 12 + 16φ, 12 + 12φ, 8 + 4φ in the units of the script), so the piece across a side face
matches its corners one way only: its apex is p's apex and it is the mirror image of p in that face. Every side plane is a mirror plane of
the RT (checked exactly), so the neighbour is another pyramid of the same RT. The 30 pyramids of an RT are joined through their side
triangles (checked), so every apex in the tiling carries a whole RT, and the tiling is a tiling of space by translates of one RT. At a generic
point of an RT edge that needs 360 = 144 + 144a + 180b, which has no solution. ∎

### Checks (scripts/rt_lemma.py, logs/rt_lemma.log, FINAL ok)
Exact: the three dihedral classes (4cos² = 2 − φ for 72°, 1 with the sign for 120°); the angle arithmetic; the scalene side triangle; every
side plane a mirror of the RT's 32 corners; connectivity of the 30 pyramids through side triangles; 144 + 144a + 180b ≠ 360.
Controls (must hold): the cube centre pyramid (angles 45°, 120°) and the RD centre pyramid (60°, 90°, 120°), which DO tile space, fail
step (1) (180 = 4 × 45 = 3 × 60 = 2 × 90), so the argument does not apply to them; the angle routine gives the regular tetrahedron's
cos = 1/3.

### Independent search (consistent with the theorem)
scripts/rt_e2e.py: exact edge-to-edge depth-first search over frames, branching on the requirement with fewest candidates; frames = class O, the
17 frames one swapped-end move away (class O and the half-turns about the 6 five-fold and 10 three-fold axes: modulo I_h these are the 36° and
60° turns), or the 197 frames within two moves (5910 pieces up to translation). Watched job rt-e2e17 (scripts/run_rt.py):
- controls: cube pyramids (1 frame and 5 frames) and RD pyramids alive to 60 pieces; RT class O dies (62 nodes, deepest patch 61), reproducing
  Result 1 of 2026-11-21 with independent code;
- 17 frames, 61 seeds (one class-O piece; all 30 pieces of one 5-fold frame and of one 3-fold frame: every frame of the set is conjugate under
  I_h to one of these): all 61 die (seed 0: 40 nodes, deepest patch 34; the others 62 nodes); swapped-end neighbours are offered at the seed
  (frames 1, 2, 5, 6, 7, 8); the two swapped-end branches the search tries (frames 8 and 1) each die at once on a base edge of the seed's side
  triangle (no candidate), as steps (2)-(3) predict;
- 197 frames (two moves), seed 0: dies (38 nodes, deepest patch 34; logs/e2e-RT-d2-seed0-tree.log).
The search tree (logs/e2e-RT-17-seed0-tree.log) shows the mechanism of the proof: with the RT-mate across the 3-fold side, the whole RT is
forced (one candidate per step) and then dies outside; with a swapped-end piece the next requirement has no candidate.

## Credit and prior art
The RT (Kepler), the Dehn invariant (Dehn 1901) and Debrunner's necessary condition (1980) are classical; the local angle count at an edge is
a standard tool. Prior art for this particular non-tiling statement was NOT searched in this run: to do before any paper text (sources to
list as checked).

## Concordance
G12 / R9 (ranked row "Dehn counts ...", RT open): closed as impossible; destination #93 next version / Centre Pyramids line (gaps.waiting).

## Files
scripts/rt_lemma.py (exact facts of the proof, controls), scripts/rt_e2e.py (exact frame search), scripts/run_rt.py (watched driver);
logs/rt_lemma.log, logs/rt-e2e17.log, logs/e2e-RT-17-seed0-tree.log, logs/e2e-RT-d2-seed0-tree.log; data/*.json (per-run verdicts and
deepest patches).

## 9 Dec: the RT cut into DICTO heptahedra (DICTO: "can heptahedral division help it tile space")
scripts/rt_hepta_kinds.py (exact, Q(sqrt5); log logs/rt_hepta_kinds.log, FINAL ok; controls cube 6/24/1 and RD 12/48/1): the RT, coned from
its centre with each rhombus split at its centre and each cone cut as in #126, gives 120 heptahedra, ALL ONE KIND (mirror images together).
That heptahedron fills space on its own (#126 main theorem). So the RT is built from 120 copies of one space-filling heptahedron (plus its
vertex stars, 1/9 of the volume, filled by the shell rule), although neither the RT nor its centre pyramid tiles space (the theorem
above): the obstruction is the pieces' angles, not volume or Dehn invariant (zero for both). #126 builds the RT by a different route
(10 prolate + 10 oblate golden rhombohedra halved, 20 + 20 pieces); the centre cut is not in #126. Goes with the non-tiling theorem.

## Prior art (searched 9 Dec 2026; library first, then web)
Library: Debrunner 1980 (tiles have Dehn invariant zero), Lagarias-Moews 1995 (Polytopes that fill R^n and scissors congruence), Sydler.
Web (opened): A. A. Chentouf, Y. Sun, "Tetrahedra tiling problem", arXiv:2312.01654 (2023): among the rational tetrahedra of
Kedlaya-Kolpakov-Poonen-Rubinstein ("Space vectors forming rational angles", arXiv:2011.14232, 2020) the Hill family tiles, exactly one
member of the new family tiles, at most 40 sporadic ones tile; corollary: the converse of Debrunner's theorem is false (Dehn-zero
tetrahedra that do not tile). Their Prop. 2.3 is the same local edge-angle argument used here (no dihedral combination equal to pi =>
no edge point inside a face): credit it. Not found anywhere: the RT centre pyramid (not a tetrahedron) and the fact that it does not
tile; the centre cut of the RT into 120 heptahedra of one kind. Wikipedia "Space-filling polyhedron" notes Dehn-zero non-tilers exist
(polycubes); MathWorld: Dehn zero necessary, not sufficient.

## 9 Dec: chirality of the single pieces (scripts/rt_hepta_chirality.py, exact; log FINAL ok)
Controls: the cube's piece is achiral (#126), the RD's piece is chiral (the app has its mirror twin). The RT's heptahedron is CHIRAL:
the RT is built from 60 left- and 60 right-handed copies of one heptahedron (one shape, two hands). Consistent with the tiling: #126's
space-filling uses each heptahedron with its flip, the point reflection in its box centre, which in 3D is a mirror image; so the tiling of a
chiral piece uses both hands too. Wording for the paper: "one heptahedron, in both hands".
