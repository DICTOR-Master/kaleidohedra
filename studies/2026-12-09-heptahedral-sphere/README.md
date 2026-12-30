# The heptahedral sphere (DICTO 9 Dec 2026: "would be a useful neutral piece", "generic base piece perhaps")

With Claude (Anthropic). All computation and rendering on the compute host.

**Known, new, question.** Geodesic polyhedra are classical: Buckminster Fuller's geodesic domes; the triangulation of the icosahedron
behind them is the one Goldberg and Caspar and Klug dualise into cages (cited in #126). The cut is #126's: cone each triangle from the centre O,
keep O, cut the three outer corners at a third; the cut corners gather into vertex stars (#126 Proposition 10); #126 Section 3 already shows that
the icosahedron's 20 pieces make the truncated icosahedron with a shallow pentagonal pit at each pentagon. New here: the same cut on the
class-I geodesic icosahedra of frequency f = 2, 3, 4, with the pits filled so that the outside is flat: piece and kind counts, chirality, and how
round the result is. Question: which frequency makes the best neutral base piece (few kinds, near-spherical, flat outside)?

## Construction and the choice of filler

P_f: each face of the icosahedron (0, ±1, ±φ) (cyclic) cut into f² triangles, the points (iA + jB + kC)/f pushed out to the circumsphere
(radius R). 20f² cone tetrahedra, 20f² heptahedra; 10f² + 2 vertices.

Two ways to give the outside flat faces were built and checked; both add one filler per vertex and **the same number of extra kinds** (one per
vertex orbit of I_h):

- **H (pit fill), chosen.** Fill only the pits, #126's dents of the body below its convex hull. Each pit piece is the convex hull of
  2X/3 and the ring (2X + B_i)/3 (X a vertex, B_i its neighbours): a pentagonal pyramid at the 12 five-fold vertices; at six-fold vertices a
  hexagonal pyramid (planar ring, f = 3 face centres) or a hexagonal-ring piece with a roof of 2 quadrilaterals (f = 2), 4 triangles or
  3 triangles + 1 quadrilateral (f = 4). Outside = hull of the body. Rounder than S at every f.
- **S (star fill).** Put back the whole star at each vertex (convex, 2k triangles); the outside is P_f itself.
- **Shell-rule copies do not give a flat outside.** #126 Proposition 6 covers each pit with the pieces at that corner moved by (2/3)(X − O),
  but by #126 Theorem 7(c) moved pieces reach out to the solid scaled by 5/3: they stand out past the hull.
- **Impossible (f = 1): the stars are not unions of heptahedra.** Every DICTO heptahedron has Dehn invariant 0 (#126 Proposition 4), so the
  body has D = 0 and the 12 congruent stars carry D(icosahedron) = 30 ℓ ⊗ θ, θ = arccos(−√5/3). If θ were a rational multiple of π, 2cos θ
  = −2√5/3 would be an algebraic integer; it is not, so D ≠ 0 and no finite set of heptahedra (of any shapes) fills a star. Open: the same
  question for the pit pieces (needs the Dehn invariant of the truncated icosahedron) and for f ≥ 2.

## Results (logs/sphere.log, logs/exact.log; both FINAL ok)

| f | pieces (heptahedra + pit pieces) | heptahedron kinds | pit kinds | kinds | chirality | outside (H) | r/R H | r/R S | sphericity H / S | body / hull |
|---|---|---|---|---|---|---|---|---|---|---|
| 1 | 32 = 20 + 12 | 1 (20) | 1 (12, 5-ring) | **2** | all have a mirror plane | truncated icosahedron: 20 hexagons, 12 pentagons | **0.9150** | 0.7947 | 0.967 / 0.939 | (320 − 8√5)/319 = 94.71% |
| 2 | 122 = 80 + 42 | 2 (20, 60) | 2 (12, 30) | 4 | all have a mirror plane | 80 hexagons, 12 pentagons, 60 quadrilaterals | 0.9668 | 0.9342 | 0.992 / 0.984 | 90.39% |
| 3 | 272 = 180 + 92 | 2 (120, 60) | 3 (12, 60, 20) | 5 | all have a mirror plane | 200 hexagons, 12 pentagons, 240 triangles | 0.9850 | 0.9716 | 0.997 / 0.993 | 89.60% |
| 4 | 482 = 320 + 162 | 5 (20, 60, 60 + 60 mirror, 60, 60) | 4 (12, 60, 30, 60) | 9 (10 hands) | one heptahedron kind handed, both hands present (60 + 60); all others mirror plane | 320 hexagons, 12 pentagons, 120 quadrilaterals, 360 triangles | 0.9893 | 0.9822 | 0.998 / 0.996 | 89.31% |

r/R = inradius / circumradius of the outside. With S the kinds and pieces are the same (stars in place of pit pieces).
f = 3: two different face orbits (60 + 60) give one heptahedron kind, exactly: both triangles are isosceles with legs from the face centre to an
edge point and a base between two edge points (2/3 of an icosahedron edge before the push, and all edge points have the same norm).

**Recommended base piece: f = 1 with the pits filled**: 20 icosahedron heptahedra (#126's I piece, the DICTO Icosahedron Heptahedron) + 12 pentagonal pyramids
(apex 2X/3, depth R/(3√5)). It has the fewest kinds (2), every piece has a mirror plane, and its outside is the Archimedean truncated
icosahedron: regular hexagons and pentagons with one edge length, so other builds can meet it face to face. r/R = 0.915 (the icosahedron with its stars put back: 0.795). When roundness matters more than few kinds:
f = 3 with the pits filled (5 kinds, all with a mirror plane, r/R = 0.985; only 2 heptahedron kinds because of the coincidence above).
f = 4 adds a handed kind and 9 kinds for little gain (0.989).

## Checks

- sphere.py (50-digit mpmath; FINAL ok): controls of the kind and hand tests (cube 24 pieces 1 kind achiral; RD 48 pieces 1 kind chiral, as
  rt_hepta_kinds.py / rt_hepta_chirality.py); kind keys constant on face orbits of I_h; each kind's transposition test agrees with the
  presence of a reflection of I_h fixing the face; star and pit invariants constant on vertex orbits; every vertex on a mirror of I_h; each
  heptahedron = 8/9 of its tetrahedron, each star = 1/27 of its tetrahedra; S: heptahedra + stars = vol P_f, P_f has exactly 20f² faces;
  H: heptahedra + pit pieces = vol of the hull of the body, every hull face planar at 50 digits, each pit piece's faces through 2X/3 are exactly the k
  body walls; negative controls: pit pieces taken with the tip X break the volume sum, the body alone is not its hull. f = 1 against #126:
  20 pieces, 1 kind with a mirror plane, hull = truncated icosahedron (20 hexagons, 12 pentagons, one edge length), pit depth R/(3√5)
  (to 10⁻⁴⁰), body 94.71% of its hull.
- exact.py (sympy, Q(√5) and square roots; FINAL ok): for f = 1..4, on one representative per orbit, kinds (equal Gram matrices under some
  ordering, or a nonzero difference by minimal polynomial for every ordering) and chirality decided exactly and equal to sphere.py; stars and
  pit pieces of different vertex orbits not congruent (exact); closed forms: f = 1 S r/R = √(75 + 30√5)/15, f = 1 H r/R =
  (√30 + 21√6)√(29 + 9√5)/436, body/hull = (320 − 8√5)/319; f = 2 S closed form in exact.log. f = 3, 4 roundness and all volumes: 50-digit / float.
- figs.py (FINAL ok): every scene has 30f² + 2 pieces and every kind; compose.py (FINAL ok).

## Files

Run order: `python3 sphere.py`, `python3 exact.py`, `python3 figs.py`, `PLAYWRIGHT_DIR=… ./shots.sh f1 f2 f3 f4 cmp`, `python3 compose.py`.
Cards (renders/cards/): sphere-f1.png … sphere-f4.png (whole, see-through, pulled apart by kind, one piece of each kind; fill H), and
sphere-compare.png (f = 1..4 with the pits filled, and f = 1 with the stars put back; same scale). Colours label kinds (neutral palette, not
app colours). Not committed (regenerated by the scripts): renders/data, renders/html, renders/shots. No app changes (after DICTO sees it).
