# The Vacuus family and the 120 wedges inside the Euclid–Kepler–Pacioli cell (4 December 2026)

DICTO · study for paper #8 (The Euclid–Kepler–Pacioli Cell) and paper #123 (Building Out the Centre of the Vacuus).
The question is **DICTO's** (4 Dec 2026): "the vacuus in the ekp sounds intriguing". With Claude (Anthropic).

> **Status box.** Study note, not published. Exact in Q(√5) throughout (scripts/ekp_vacuus.py, job `ekpvac`, FINAL ok,
> 38 of 38 checks and controls; log `logs/ekp_vacuus.log`, data `data/results.json`, `data/geometry.json`). Render
> `renders/ekp-vacuus.png` (job `ekpvac-render`, FINAL ok). The proposed paragraph for #8 is here only, not in the paper
> (#8 v3 is being gated separately; placement is DICTO's decision).

**Answer.** Yes, the Vacuus family is in the cell, exactly. (1) The EKP icosahedron is in the dual position to the EKP
dodecahedron, and the two are polar reciprocals in the cube's inscribed sphere (radius 1 = half the cube edge, exact).
(2) The EKP dodecahedron with its twelve pits ending at the twelve icosahedron nodes is the Vacuus-Solid
(dodecahedron, 5 − 2√5), the excavated dodecahedron. (3) Its polar twin in that sphere, the Vacuus-Polaris
(dodecahedron, 5 − 2√5), is the EKP's great stellated dodecahedron, triangle for triangle. (4) The EKP network is then the
Vacuus-Polares of the even cells with the cores of the odd cells' Vacuus-Solids, every core corner a Polaris tip.

## Definitions used (quoted, not invented)

- **Vacuus** (#87, #110, #120; restated in #123 §2): "For a polyhedron P with a centre O inside, the Vacuus is the set of
  planes through O and an edge of P." As a built object (#87): one fin (triangle from O to an edge) per edge and one strut
  per corner.
- **Vacuus-Solid** (#123 §3): "Let P have O = 0 inside, faces f with outward unit normals n_f and distances d_f. … For
  λ > 0 put the core corner c_f = λ n_f/d_f on the axis of face f, and sink into each face the pyramid with that face as
  base and c_f as tip. … write t = λ / min_f d_f², so that t runs from 0 (every tip at O: the Vacuus) to 1 (the first pits
  close: the solid). Each pit wall is the triangle from an edge of P to a tip … The member at size t is the
  Vacuus-Solid (P, t): P less the pits."
- **Vacuus-Polaris** (#123 §7): "Take the polar reciprocal of a Vacuus-Solid in the unit sphere: one corner for each
  distinct wall plane, its pole. … the polar twin is P* with its corners pushed out along its own edges. … In two members
  several extended edges meet at single points on the face axes of P*, so the twin is a spiked P*."
- The tests VS1–VS6 and the Polaris test are those of study 2026-12-04-deltahedra-vacuus (imported unchanged).

EKP cell (#8, cube edge 2): dodecahedron D = cube corners (±1, ±1, ±1) and roof vertices (0, ±1/φ, ±φ) cyclic, edge 2/φ;
icosahedron I = (0, ±1/φ, ±1/φ²) cyclic, edge 2/φ²; octahedron on the cube-face centres; stella = two tetrahedra on alternate
cube corners; GSD = #8's `solids.star` (60 triangles). #8's own data file was read and every coordinate matched to the exact
points (checks "data").

## A. Dual position and the 120 wedges

| check | result (exact) |
|---|---|
| A1 dual position | every I corner on a D face axis (12 ↔ 12), every D corner on an I face axis (20 ↔ 20), the 30 edge midpoints on common 2-fold axes, each D edge at right angles to the I edge on its axis: **yes** |
| polarity | D and I are polar reciprocals in the sphere ρ² = **1** (the cube's insphere); R_I² = 5 − 2√5, r_D² = 1 + 2√5/5 |
| A2–A4 wedges | the 120 Möbius cones (I corner, I face centre, I edge midpoint) cut **both** centre pieces: each D centre tetrahedron = 2 wedge pieces (across the 5–2 mirror), each Cleo-Icos = 6 (three pairs across the 3–2 mirror); all 120 D pieces equal and fill D, all 120 I pieces equal and fill I |
| volumes at #8's sizes | V_D = 10 + 2√5, V_I = 70/3 − 10√5; D tetrahedron 1/6 + √5/30, Cleo-Icos 7/6 − √5/2 |
| ratio | **Cleo-Icos : D tetrahedron = (25 − 11√5)/2 = √5/φ⁵ ≈ 0.2016**; per wedge (I part : D part) = (25 − 11√5)/6 = V_I/V_D ≈ 0.0672 (per wedge D 1/12 + √5/60, I 7/36 − √5/12) |

(At the common midradius the dodeca-Cleo study found (5 + √5)/2 = φ√5; the EKP icosahedron is that one scaled by 1/φ², so
the ratio is φ√5/φ⁶ = √5/φ⁵: consistent.)

The other solids of the cell against the 120 icosahedral wedges and the 48 octahedral wedges (4-fold, 3-fold, 2-fold):

| centre pieces (centre + face) | union of the 120? | union of the 48? |
|---|---|---|
| dodecahedron (12) | yes, 10 each | no (24 of 48 cut) |
| icosahedron (20) | yes, 6 each | no (all 48 cut) |
| **octahedron (8)** | **yes, 15 each** | **yes, 6 each** |
| cube (6) | no (48 of 120 cut) | yes, 8 each |
| each stella tetrahedron (4) | no (36 of 120 cut) | yes, 12 each |

- The common symmetry is m-3 (Pm-3's point group): exactly 24 of the cube's 48 symmetries keep I, the same 24 keep D (A8).
  The 15 icosahedral and 9 octahedral mirrors share exactly the 3 coordinate planes; every one of the 120 icosahedral wedges
  is crossed by a diagonal octahedral mirror (x = ±y, …) and every one of the 48 octahedral wedges by a non-coordinate
  icosahedral mirror, so neither system refines the other. The octant (one Cleo-Oct cone, bounded by the shared mirrors) is
  the common unit: 15 icosahedral wedges = 6 octahedral wedges = 3 m-3 domains.
- So the octahedron is the one solid of the chain whose centre pieces are cut from both systems. Eight of the icosahedron's
  faces lie in the octahedron's face planes (A10; #8 §4), so in 8 octants the Cleo-Icos (6 wedges) sits inside the Cleo-Oct
  (15 wedges) under the same face plane: Cleo-Oct 1/6, Cleo-Icos 7/6 − √5/2, difference √5/2 − 1.

## B. The great stellated dodecahedron and the Vacuus family

| check | result (exact) |
|---|---|
| B1 Vacuus-Solid | D with the 12 pentagonal pits to the 12 I nodes on its face axes: VS1–VS6 all hold, one λ = 1, **t = 5 − 2√5** (R_I = (5 − 2√5)·r_D, B9) |
| B1b, B1c | all 90 edges equal 2/φ (Wenninger's excavated dodecahedron, model 28); its 60 walls lie in the 20 face planes of I, its own core |
| B2 | one sphere, ρ = 1, makes D and I each other's polars |
| B3 | the poles (ρ = 1) of the 20 distinct wall planes are exactly the 20 corners of D = the GSD's 20 tips |
| B3b, B3c | each twin corner lies on 3 extended edges of I (= P*), outside the edges; height 3 × I's face distance (#123 §7) |
| **B4** | **the twin read as a spiked P* (I with the pyramid from each face to the pole on its axis) is #8's GSD, all 60 triangles** |
| B5 | the Polaris test of the deltahedra study passes on the twin (32 poles of its face planes: 20 on the hull, 12 inside; corners on kernel edge lines) |
| B6 | V_GSD = 70 − 30√5 ≈ 2.918 (#8), = 3 V_I exactly (each spike = 2 Cleo-Icos); V_excavated = 30 − 10√5 = 3φ² V_I; per wedge 7/12 − √5/4 and 1/4 − √5/12 |
| B7 | the GSD region itself is **not** a Vacuus-Solid of any P: its hull is D and its 12 inside corners are one per face (VS1, VS2 hold), but its 20 hull corners have 3 edges, not 6 (VS3), and no hull face is pitted (VS4) |
| B8 (reading) | read only by its own 12 surface planes, the GSD region fails the Polaris test (12 poles, none inside); the small stellated dodecahedron region fails it the same way (control), so that is not #123 §7's reading: §7's twin is the reciprocal of the Vacuus-Solid (corners = poles of wall planes), drawn as the spiked P* |
| B9 | the EKP "dodecahedron less the icosahedron" is not in the family: I lies strictly inside D (a cavity, not pits); the cube with roofs is D itself (t = 1, no pits) |

So, by #123's definitions: the EKP's GSD is the Vacuus-Polaris (dodecahedron, 5 − 2√5), the polar twin of the cell's own
excavated dodecahedron, the polarity being the cube's insphere. The GSD is not itself a Vacuus-Solid.

What is known and what is not new here: the excavated dodecahedron (Coxeter, Du Val, Flather and Petrie 1938, E f1 g1;
Wenninger 1971, model 28); that it has the same 32 corners as the great stellated dodecahedron (DICTO's own Dodecahedral
Chain, the Golden Cycle book §4.2 ("Classical and new solids among the in-betweens") and book-queens / #109, credited there to Coxeter et al. 1938 and Wenninger 1971);
that the excavated dodecahedron is Vacuus-Solid (dodecahedron, 5 − 2√5) and that its twin's corners are the GSD's corners
(#123 Theorem 1 and §7); the height 3 (concordance gap #33, the GSD's spike ratio). New in this study: in the EKP cell the
pits end exactly at the cell's icosahedron nodes, the polarity that exchanges the Vacuus-Solid and its twin is the cube's
insphere, and the twin as a solid (the spiked P*) is the GSD triangle for triangle; and the network statement C.

## C. The EKP network in Vacuus terms

- C1 each of the 12 roof tips of an even-cell GSD is a corner of exactly one icosahedron, in a face-neighbouring (odd) cell;
- C2 each of its 8 cube-corner tips is shared by exactly 4 even-cell GSDs (tip to tip);
- C3 every corner of an odd-cell icosahedron is a tip of exactly one even-cell GSD.

Each odd-cell icosahedron is the core of its own cell's Vacuus-Solid (dodecahedron, 5 − 2√5) (B1, by translation). So the EKP
network (#8 §5 (b)) is: **the Vacuus-Polares (dodecahedron, 5 − 2√5) of the even cells together with the cores of the odd
cells' Vacuus-Solids, each core corner a Polaris tip of exactly one face neighbour, and the Polares meeting four at every cube
corner.** (No overlap is #8's separating-axis result, not redone here. The odd cells' full Vacuus-Solids would overlap the
stars, as #8's dodecahedra do: only their cores take part.)

## Controls (all pass; FINAL ok requires every one)

- Positive: the great dodecahedron = Vacuus-Solid (icosahedron, 3√5 − 6), walls in 12 planes.
- Positive: its twin passes the Polaris test and its 12 corners are the small stellated dodecahedron's tips, built
  independently as the meeting points of the five neighbouring face planes of the kernel dodecahedron (stellation).
- Positive: the ordinary member Vacuus-Solid (EKP dodecahedron, 1/2): 60 wall planes, 60 twin corners, each on exactly one
  extended icosahedron edge, no spikes (the law of #123 §7, without meeting).
- Negative: GSD with all tips 10 % further out: no tip on an icosahedron edge line, so it is no twin of any Vacuus-Solid of
  the dodecahedron (a twin corner is the pole of a wall plane through a D edge, hence on the polar line of that edge = an I
  edge line). One tip moved: that tip leaves every edge line (19 of 20 stay).
- Negative: one EKP pit 10 % deeper: not a Vacuus-Solid (λ takes two values).
- Reading control: the surface-planes reading rejects both the GSD and the small stellated dodecahedron regions (B8).

## Render

`renders/ekp-vacuus.png` (house three.js renderer, render3d.py and shots.mjs as in the #118 v2 gold standard; card as in study
2026-12-04-star-law; geometry from data/geometry.json, written by the exact script and re-asserted in the scene script):
(a) Vacuus-Solid (dodecahedron, 5 − 2√5) in the cell, violet, the cube's edges green; (b) its Vacuus-Polaris, the great
stellated dodecahedron, blue (the icosahedron with 20 spikes); (c) both on the same 32 nodes, the solid see-through.

## Proposed paragraph for #8's next version (DICTO decides placement)

> **The Vacuus in the cell.** The cell's icosahedron sits in the dual position to its dodecahedron, each icosahedron corner
> on a dodecahedron face axis, and the two are polar reciprocals in the cube's inscribed sphere (radius 1). Sink into each
> face of the dodecahedron the pentagonal pyramid that ends at the icosahedron node on its axis: the result, with all 90
> edges 2/φ, is the excavated dodecahedron (Wenninger's model 28; the E f1 g1 stellation of the icosahedron, Coxeter et al.
> 1938), which DICTO's paper #123 places in the Vacuus family as Vacuus-Solid (dodecahedron, 5 − 2√5), the member whose
> pit walls lie in the face planes of its core, here the cell's own icosahedron. Its polar reciprocal in the same sphere,
> the Vacuus-Polaris of #123 (§7), is the icosahedron with its corners pushed out along its edges until three extended
> edges meet over every face, at the dodecahedron's twenty corners: triangle for triangle, Kepler's great stellated
> dodecahedron of Fig. 1. That the two stars share the same 32 corners is known; the cell adds that the polarity which
> exchanges them is the cube's own insphere. In the network of §5 (b), every star is therefore the Vacuus-Polaris of its
> even cell and every icosahedron the core of its odd cell's Vacuus-Solid: each of a star's twelve roof tips is a corner of
> one face neighbour's core, and its eight cube-corner tips are shared four stars at a time. (Exact in ℚ(√5); study
> 2026-12-04-ekp-vacuus.)

Optional second paragraph (the wedges, if wanted): "The 120 wedges of icosahedral symmetry cut the centre pieces of both
solids: a centre tetrahedron of the dodecahedron is two of them and a Cleo-Icos six, so at the cell's sizes Cleo-Icos :
centre tetrahedron = √5/φ⁵ = (25 − 11√5)/2. The octahedron's eight centre pieces are unions of 15 of these wedges and of 6 of
the 48 octahedral ones; the cube's and the tetrahedra's are unions of the 48 only."

References to add if used: M. J. Wenninger, *Polyhedron Models*, Cambridge University Press, 1971, model 28; H. S. M.
Coxeter, P. Du Val, H. T. Flather, J. F. Petrie, *The Fifty-Nine Icosahedra*, University of Toronto Studies, 1938; #123:
DICTO DOI 10.5281/zenodo.24587124.

## Crosscheck (concordance crosscheck.py on: great stellated dodecahedron, Kepler-Poinsot, stellation, pyritohedral, EKP, excavated dodecahedron, Vacuus-Polaris)

Credits needed / links found:
- **#109 (book-queens) and the Golden Cycle book (§4.1–4.2, the Lotus seed in-betweens; listed in #44 Collected)**: GSD = I + 20 CLEO, excavated
  dodecahedron = + 30 AXE, "on the same 32 corners" (Coxeter et al. 1938; Wenninger 1971). The shared 32 corners are therefore
  not new; cite them. Volume cross-check: the Inner Eye (excavated dodecahedron) 5φ/2 at dodecahedron edge 1 scales to
  30 − 10√5 at edge 2/φ, as here.
- **#123 §7**: the twin's corners at height 3 are the GSD's corners (stated there); this study adds the solid identification
  (spiked P* = GSD, triangle for triangle) and the EKP polarity.
- **#38a**: the nesting I ⊂ GSD ⊂ D is the EKP cell nesting (concordance strand link); no conflict.
- **Concordance gap (#33, "factor 3")**: 3 = the GSD's spike ratio; the height 3 here is the same number; nothing closes.
- **#62**: Vacuus-Solid identification of the excavated dodecahedron (deltahedra study); consistent.
- Pyritohedral hits (#39, #48, #55, #81, #105, #112, Koca et al.) concern other solids; no credit needed here beyond #8's own.
- Not checked: whether "V_GSD = 3 × its inner icosahedron" appears in the literature in formula form (it follows from the
  standard volume formulas; no claim is made).

## LEADS

1. The other Vacuus-Solids of the cell's solids at the EKP's own nodes: does any member of the cube, octahedron or
   tetrahedra have its pit tips on EKP nodes (pyritohedral cores)? Check: for each face axis of those solids, list the nodes
   on it and test VS1–VS6.
2. The Cayley/Schlegel reading of #123 Proposition 3 in the cell: D with core I is the ikadoe drawing; its 64 cells (12 pits,
   30 edge wedges, 20 corner pyramids, the core) all have corners on EKP nodes. Check volumes per cell type at the EKP sizes.

Sources checked: #8 v3 draft (papers/ekp/paper.html) and its data file data/ekp-cell.json; #123 v3 (§2, §3, §7, Theorem 1);
studies 2026-12-04-deltahedra-vacuus (tests reused), 2026-12-04-dodeca-cleo (wedge pairing), 2026-12-04-crosscheck-week (K5);
concordance crosscheck output (above); book-queens and the Golden Cycle book text (32 corners).

## New renders for #8 (DICTO 7 Dec 2026; made 8 Dec)
renders/scripts/ekp_scenes_v4.py (asserts the 90 equal edges, the 32 shared nodes, R_I^2 = 5 - 2 sqrt5 < 1, C1 for one star and its six
face neighbours, C2 at the centre of a 2 x 2 x 2 block; log ekp_scenes_v4.log FINAL ok), shots renders/shots/ekp4, cards by
ekp_compose_v4.py (FINAL ok):
- renders/ekp-polar-pair.png: the Vacuus-Solid see-through with the icosahedron core; the Vacuus-Solid and the Vacuus-Polaris (GSD) each
  with the cube's insphere (radius 1). Used as Fig. 8 of the #8 draft of 8 Dec.
- renders/ekp-network.png: one GSD (even cell) with the icosahedra of its six face neighbours; a 2 x 2 x 2 block, stars see-through on the
  even cells, icosahedra on the odd cells (part C above). Used as Fig. 9 of the #8 draft of 8 Dec.
The proposed paragraph above is in the #8 draft (§5) since 4 Dec.
