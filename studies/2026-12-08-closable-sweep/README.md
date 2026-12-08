# Closable sweep: every Concordance gap marked "closable now" (8 December 2026)

For DICTO, not for publication. Source list: studies/2026-12-03-concordance-gaps/REPORT.md §2 ("Closable now"). Firm rule (DICTO, 8 Dec):
closable gaps are closed without asking. Each item was first checked against later work; only the open ones were computed. All
computation on the compute host, exact (Q(√5) by `scripts/q5.py`, rationals, sympy); every script ends with a conditional FINAL ok
(logs in `logs/`). No paper was edited: results route to next versions (Concordance `gaps.waiting`). Computation, checking and drafting
with Claude (Anthropic).

## Outcomes (one line each)

| item | outcome | goes to |
|---|---|---|
| R12 / L3 (#48 golden split in the other AXE networks) | **proved** (exact): in the Lotus seed of DICTO's 63-piece build (dodecahedron + 12 J11 + 30 AXE + 20 FUJI) the golden split at 1/φ makes every J11 and FUJI convex, and the golden point is the only cut point that can (#48 Theorem 2 for this cluster); in the Lotus seed (113 pieces) and in the crown star with pentagram crowns the AXE whose 1/φ-edge faces lie on CLEOs must be cut at 1/φ² (the golden point counted from the 1/φ edge), the others at 1/φ: then every padded piece is convex; the cubic network's third filling has no convex set (Lotus Jewel Axes dented, #48 Thm 3) | #48 next version |
| R14 / L4 (exact λ test on free-depth Aequi) | **found already closed** (studies/2026-12-04-gap-R14-L4, FINAL ok: 8 certified closing dice; the Penta-die) | #35 next version |
| R15 / L14 + L1 (torus SAT batch) | **found already done** (studies/2026-12-04-torus-sat-batch): L1 closed; R15 / L14 searched with none found in frame F1, and the blockers recorded there stand (Q(√2, √3) frame of #47's slabs, larger periods, no impossibility proof): **NOT closable now** beyond that | #93, #47 next versions (already in waiting) |
| ID × TWIN | **proved impossible** (exact, Q(√5)): the icosidodecahedron's two golden-or-regular cuts are not Galois twins: σ(1/3) = 1/3 is the Lesser cut itself, σ(1/2 − √5/10) = 1/2 + √5/10 > 1/2 over-cuts; grid cell reads "none" | The Golden Ladder next version (twin rule) |
| CO × 4D | **proved** (exact, classical) **with a correction**: the 24-cell's central section perpendicular to a CELL CENTRE is the cuboctahedron; perpendicular to a CORNER it is the rhombic dodecahedron (the 21 Nov float note said "corner") | #91 next version (classical credit sentence) |
| Cube × CH (one sourced sentence) | **found already closed**: #86 §5 with #57: at λ = 3/8 every tetrahedral hole nearest a c layer of any close-packed stacking holds a cube of edge 1/√2 (every c layer a layer of two-cube bricks); re-checked exactly | Concordance grid cell only (no paper change) |
| L6 (#36) | **NOT closable after all**: "a rhombic division of the 72-piece gap" has no definition (which division counts is DICTO's word); the Cleo-Ico adapters collide tip to tip (2026-10-16-ocd-pyrochlore steps 11, 15) and the fix (alternate ones, or flattened tips) is a design choice; the Bull-horns adaptor is in #95 | waits for DICTO's definition |
| L8 (#40) | **NOT closable after all**: the fill pieces of [3] are Voronoi regions of sites (bipyramid centres in the gyrated octet, tetrahedron centres in the octet); a mixed stacking needs a site rule at each plane (the natural one: bipyramid at h, tetrahedron centre at c) before the exact build; the share of space is already stacking-independent (#40); the diffraction of a Fibonacci stacking is pure point (Baake–Grimm, cited in #40), intensities would be float | waits for the site rule (then a medium exact build) |
| L12 (#43) | **NOT closable after all** as a computation: a reading task (published Tsai-cluster and capsid shell radii, e.g. Fujita–Takano–Yamamoto–Tsai 2013 already cited in #43), kept only if one line links it to #43's theorem (Occam) | reading queue |
| L16 (#50) | **proved**: (2) no tetrahedron of Hill, Sommerville or Goldberg (or any filler without a centre of symmetry) is ever reached by Kaleidohedra's moves, which give parallelohedra (Minkowski); (1) the catalogue of perfect points: exactly 9 parallelohedra have every face regular or a 60° rhombus (list below) | #50 next version |
| L21 (#55) | **NOT closable after all**: σ (tP30) and Z (hP7) have free coordinates (refined floats in the AFLOW sources) with no exact ideal values in hand, and a two-kind walk needs the kind split (CN12 against CN ≥ 14, as for A15 and C15) fixed; C15 is already walked (#53) | waits for ideal coordinates (medium job) |
| L31 (J84–J90 exact) | **found already closed** (studies/2026-12-04-gap-L31, FINAL ok; J84–J90 exact since 24 Nov; centre lemma proved) | #87 next version; per-solid table #120 next version |
| L34 (#89 star-polytope sections) | **proved impossible within the exact scope**: no section of any of the ten Schläfli–Hess polytopes in the icosahedral direction (1,0,0,0), at any height, has the corner set of any of the seven golden cuts with 60 corners; the eighth (Greater Golden Cut Great Icosahedron, x = 1/φ²) has its 60 cut points coinciding in threes at a dodecahedron's 20 corners, which some sections share only as the scaled vertex figure or a supporting cell (faces regular {q}, not its 20 golden hexagons); no central A3 section is a Golden Cut Cube (field obstruction) | #89 next version |
| L39 (#105 Lead 2) | **proved**: for an even number of values no coordinate slice is a Vacuus slice; the even heart is made of the pair slices p_i + p_j = n + 1 (ridges (m−1, 2, m−1)); the m pair slices of a perfect matching cross in the type-B permutohedron of 1/2, 3/2, …, m − 1/2 | #105 next version |
| L40 (#108 Obs. 4) | **found already closed and published** (#108 Version 2, 4 Dec, 10.5281/zenodo.24833567) | done |

## Details

**R12 / L3** (`scripts/r12_golden_split.py`, `logs/r12_golden_split.log`, `logs/r12_results.json`). Every AXE network in DICTO's data
was split by #48's rule, exactly: each AXE coned from a point p(t) = m1 + t(m2 − m1) of its axis (m1 the midpoint of its unit edge
opposite the 1/φ edge, m2 the midpoint of the 1/φ edge), each pyramid given to the piece across its face; a padded piece is convex when
the volume of the union equals that of its convex hull (both exact). Uniqueness as in #48 Theorem 2, generalised: a face that a
long-side neighbour X and a short-side neighbour Y share carries no pyramid, so p must lie in its plane; the polytope of compatible cut
points is computed exactly for each kind of AXE.
- Control (#48's simple cubic network, 27 cells): Icosaxes and Unborn Axes convex at 1/φ; the compatible set is the golden point
  alone; at t = 4/5 not convex (as #48 Table 1). PASS.
- **Lotus seed in DICTO's 63-piece build** (dodecahedron + 12 J11 + 30 AXE + 20 FUJI): each AXE has its unit faces on two J11 and its
  1/φ-edge faces on two FUJI. At the golden point every padded J11 (Diminaxes, DICTO 8 Dec) (J11 + 5 pyramids: 16 corners, 16 faces = 10 triangles + 6 pentagons,
  volume 15/16 + 23√5/48) and every padded FUJI (Fujiaxes, DICTO 8 Dec) (FUJI + 3 pyramids: 10 corners, 7 faces = 3 triangles + 3 pentagons + 1 hexagon,
  volume 11/48 + √5/16) is convex; the dodecahedron is untouched. For every AXE the shared J11–FUJI faces have rank 3 and meet in the
  golden point: it is the only cut point, anywhere in the AXE, for which both can be convex. So DICTO's Lotus seed becomes 33 convex
  pieces: 1 dodecahedron, 12 padded J11 (Diminaxes, DICTO 8 Dec), 20 padded FUJI (Fujiaxes, DICTO 8 Dec). (Names of the two new pieces are DICTO's choice.)
- **Lotus seed** (12 icosahedra + small centre + 60 AXE + 20 FUJI + 20 CLEO): two kinds of AXE, 30 with their 1/φ-edge faces on FUJIs,
  30 on CLEOs. The FUJI-side AXE are forced to the golden point (compatible set = one point). At the golden point everywhere the 12
  outer icosahedra are not convex (98.4% of hull). With the CLEO-side AXE cut at **1/φ²** every padded piece is convex: 12 outer
  icosahedra (+10 pyramids), 20 FUJI (+3), 20 CLEO (+3). Along the axis of the CLEO-side AXE every other tested point (0, 1/4,
  1/φ² ∓ 10⁻⁶, 1/2, 1/φ, 3/4, 1) fails, exactly; a proof of uniqueness along the whole axis is not done (blocker: the failure comes
  from reflex edges between pyramids of different AXE, not from a free face, so #48's linear argument does not apply directly).
- **Crown star with pentagram crowns** (working label; icosidodecahedron + 20 icosahedra + 12 J2 + 120 AXE + 60 CLEO + 12 small J2):
  every AXE has its 1/φ-edge faces on CLEOs (60 of them have one such face on the star's surface, whose pyramid stays unowned). All
  AXE cut at **1/φ²**: every padded J2 (+5), icosahedron (+9) and CLEO (+3) is convex; the other tested points fail (same scope as above).
- Pattern: the cut is at the golden point 1/φ when the 1/φ-edge faces lie on an Unborn or a FUJI, and at 1/φ², the golden point counted
  from the other end, when they lie on a CLEO.
- Cubic network, third filling (Lotus Jewel + 8 Tricaps + Unborn + AXE): the padded Lotus Jewel is the Lotus Jewel Axes, dented
  (#48 Theorem 3), so no split makes every piece convex. The Mace networks (crown stars joined, with Kepler cores and spikes) were
  not run (their AXE sit as in the crown star; the new neighbours are the Kepler cores and spikes): next step if wanted.

**ID × TWIN** (`scripts/id_twin.py`). Built exactly: cutting every corner of the icosidodecahedron (edge 1) at depth x = 1/2 − √5/10
gives regular decagons and golden hexagons (Greater), at x = 1/3 regular hexagons and golden decagons (Lesser). The only automorphism
of Q(√5) fixes 1/3 and sends 1/2 − √5/10 to 1/2 + √5/10 > 1/2 (over-cut). No twin. Controls: icosahedron no twin, cube twin (√2, √5 → −).

**CO × 4D** (`scripts/co_4d.py`). 24-cell with corners (±1, ±1, 0, 0): central section ⟂ corner (1,1,0,0) = rhombic dodecahedron
(14 corners, radii² 3/2 and 2, 12 rhombi); ⟂ cell centres (1,0,0,0) and (1,1,1,1) = cuboctahedron (12 corners, circumradius = edge,
8 + 6 faces). Controls: tesseract and 16-cell corner-first (octahedra), 24-cell edge direction (26 corners) fail; the cuboctahedron
passes. Classical (Coxeter, Regular Polytopes; Boole Stott's sections). The Concordance RD row (4D "91 (classical)") is the corner-first
section; the CO cell should read "91 (classical, cell-first)".

**Cube × CH** (`scripts/cube_ch.py`). The sentence: *Cubes sit on every close-packed stacking: at the end of the Rule of Halves walk,
λ = 3/8, every tetrahedral hole nearest a c layer holds a cube of edge 1/√2 and every c layer is a layer of two-cube bricks (#86 §5,
with #57).* Exact re-check: tetrahedral power cell at λ = 3/8 a cube of edge 1/√2, octahedral cell a point; λ = 1/3 control: 16 corners.

**L16** (`scripts/l16_perfect_points.py`). Perfect parallelohedra (equal edges, every face a square, a 60° rhombus or a regular hexagon):
the 60° rhombohedron (6 rhombi); a parallelepiped with 4 rhombi + 2 squares; the right 60°-rhombic prism (2 rhombi + 4 squares); the
cube; an oblique hexagonal prism (2 regular hexagons + 4 rhombi + 2 squares); the regular hexagonal prism; the Bain rhombic
dodecahedron (8 rhombi + 4 squares, 14 corners); the regular-hexagon elongated dodecahedron (4 hexagons + 4 squares + 4 rhombi, 18
corners); the truncated octahedron (8 regular hexagons + 6 squares). Method: the edge lines meet at 60° or 90°, so they are lines of
A3, A2 + A1 or A1³; every spanning subset tested for McMullen's unimodularity (exact Gram determinants) and for octagons. Which settings
of the three moves reach each of the nine is the next small step (four are in #50 already).

**L34** (`scripts/l34_star_sections.py`, `scripts/l34_cubes.py`, `scripts/h4.py`). Between consecutive corner heights each crossing point
is A + hB over Q(√5); a match λT forces each crossing point onto a target ray, a linear equation in h, so all candidate heights are
finite and exact; every candidate and every corner height is verified by building the whole section. Intervals where every chord
passes through one corner are handled by the scale equations. Positive controls reproduce #89's seven float hits on the convex
120-cell's chord classes exactly (h/edge 1.713525, 2.256231, 2.841641; 3.217140, 3.327051, 2.990712) and find one more the float grid
missed (Lesser Golden Cut Great Icosahedron at a corner height, h/edge = φ/2). Golden Cut Cubes: each has squared-distance ratios
outside Q(√5) (e.g. (5 + √2 + √5 + √10)/2), while every central A3 section of these corner sets has its ratios in Q(√5).

**L39** (`scripts/l39_even_heart.py`). (A) A coordinate slice is a Vacuus slice only for ridges (a, 1, a), so only for odd n; checked
n = 3..12. (B) The pair slices come from ridges (m−1, 2, m−1); the crossing of the m pair slices of a perfect matching is the fixed set
of the involution x_k ↦ n + 1 − x_π(k), which preserves the permutohedron, so it equals the projection (P + ρP)/2, whose support
function is that of the type-B permutohedron of 1/2, …, m − 1/2 (checked against all n! permutations, n = 4, 6, 8; the wrong values
1, …, m fail). n = 4: an octagon (the three pair slices are the truncated octahedron's three central octagons); n = 6: the
omnitruncated cube of (1, 3, 5)/2, edges 1 and √2. A single pair slice holds no crossing edge, so its section is the hull of the
permutations with p_i + p_j = n + 1. (C) The coordinate sections (not Vacuus slices) still follow Lemma 2a with c = m + 1/2 and nest
down to the regular hexagon of 1, c, n (checked n = 4..20).
