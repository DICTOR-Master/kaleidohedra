# C60 GBFCK-Heptahedron (earlier "C60 (proportions) - Pentakis heptahedron") (6 December 2026)

For DICTO, not for publication. Known: every tetrahedron with its three outer corners cut at a third (parallel to the
opposite faces, one corner kept) fills space (#126, Corollary 2, Lean); the regular dodecahedron's 60 heptahedra as atoms
give bond ratio 6-5 / 6-6 = 3 − φ (studies/2026-12-06-atomic-correlation), far from real C60 (about 1.45 / 1.39); that
study found by bisection, in double precision, that a pentakis dodecahedron with apex a = 1.324781 × the dodecahedron's
inradius gives the real ratio. New here: the apex in closed form, t = a / inradius = (3 − φ) · 139/145, and the solid, its
one piece, its contacts and its builds checked exactly in Q(√5); the first of DICTO's Fullerene heptahedra (DICTO 6 Dec:
family "Fullerene heptahedra (study)", piece name "C60 (proportions) - Pentakis heptahedron"; now the C60 GBFCK-Heptahedron, DICTO decision 9a of 30 Dec). Question answered: how many
kinds of piece, is it chiral, how do the pieces meet, and do the flips and the shell rule's first shell fit without
overlaps? Answer: 60 pieces, 1 kind, achiral; 90 contacts in 2 classes, exactly one per C60 bond (60 6-5 bonds round the
faces, 30 6-6 bonds across the dodecahedron edges); the 60 flips and the 180 pieces of shell 1 fit with no overlaps.
Computation, checking and drafting with Claude (Anthropic).

> **Status box.** Apex, solid, convexity, kinds, every self-isometry of the piece (so its chirality), volumes and bond
> lengths exact in Q(√5) (rational a + b√5, exact signs); the bisection of the earlier study repeated to 1e-13 with exact
> comparisons and checked against the closed form; orbits, contacts and the overlap checks in double precision (LP depth
> over every near pair, with dodecahedron controls and a negative control); the space filling is the theorem of #126 with a
> numeric control. The bond ratio 1.45 / 1.39 is the rounded experimental ratio chosen in the earlier study; a is exact
> for that chosen ratio. No paper changed. App: the family "Fullerene heptahedra (study)" on the app study branch
> (penta-die-heptahedra), right after the Catalan heptahedra; names are working names by DICTO's choice.

## The solid

The dodecahedron as in the atomic-correlation study: corners (±1, ±1, ±1) and the cyclic (0, ±1/φ, ±φ), scaled by φ/2 to
edge 1 (the app's scale); inradius² = (25 + 11√5)/40 (exact), inradius 1.113516364412. Each face gets the apex A = t c,
c the face centre, so A is at distance a = t × inradius from the centre O. The pentakis dodecahedron: the 20 corners, the
12 apexes, 60 triangles (A, v_i, v_i+1).

## The apex, exactly (scripts/c60_hepta.py, FINAL ok, log `logs/c60_hepta.log`)

Atoms at the centres of the 60 heptahedra's hexagon faces. The hexagon's six corners are (2/3) X_i + (1/3) X_j for the outer
corners X_i, X_j of the tetrahedron (O, A, a, b), so its centre is the centroid (A + a + b)/3 of the outer triangle. Then:

- a 6-5 bond (two pieces of one face, sharing the corner v_i+1) is (v_i − v_i+2)/3: A cancels, so the 6-5 bond does not
  depend on t (squared length 1/6 + √5/18: a pentagon diagonal over 3);
- a 6-6 bond (pieces of two faces across their common edge ab) is (A_f − A_g)/3 = t (c_f − c_g)/3: t times its value at t = 1;
- at t = 1 (the dodecahedron itself) the squared ratio is exactly (3 − φ)², so the ratio is 3 − φ (the earlier study had it
  "to 1e-4, not proved"; it is exact).

Hence 6-5 / 6-6 = (3 − φ) / t, and the real C60 ratio 145/139 is reached exactly at

**t = (3 − φ) · 139/145 = 139/58 − (139/290)√5 = 1.324781210784584**, a = 1.475165557474 (dodecahedron edge 1).

Checked: exact (145/139)² for the squared ratio at this t; the earlier formula bisected again (43 steps, exact comparisons in
Q(√5) at rational t) gives the interval [1.324781210784579, 1.324781210784636], containing the closed form (difference
2.4e-14). Equal bonds (ratio 1) exactly at t = 3 − φ; there, neighbouring triangles across each dodecahedron edge are
coplanar (exact): the solid becomes the rhombic triacontahedron. At t = 1.324781 the solid is convex (the neighbouring apex
lies strictly inside each triangle's plane, exact sign; hull check: 32 corners, 60 triangles). Edges: the dodecahedron edges
1 and the apex edges 0.924335943579 (squared 20053/33640 + (19429/168200)√5).

## The pieces

Cut from O into the 60 tetrahedra (O, A, a, b), A the apex of a face and ab one of its dodecahedron edges; each cut at A, a, b
by a third (#126), O kept: 10 corners, 3 triangles, 3 pentagons, 1 hexagon, 8/9 of the tetrahedron.

- **One kind** (squared lengths, centre fixed, outer corners in any order, exact), one place: the 60 pieces are one orbit of
  the 60 rotations, each fixed only by the identity.
- **Achiral**, tested: a complete search over all permutations of the piece's ten corners keeping every squared distance
  (exact) finds the identity and exactly one improper isometry, for the heptahedron and for its tetrahedron. It is the mirror
  through O, A and the midpoint of ab (|Oa| = |Ob|, |Aa| = |Ab|, exact), and this plane is a mirror of the dodecahedron (it
  holds the five-fold axis through A and the two-fold axis through the midpoint of ab), so the piece is achiral for every apex
  height, not only at this one (the reflection maps the piece and the dodecahedron onto themselves, exact).
- **Volumes** (dodecahedron edge 1): solid 10.151956015043 (the 60 exact tetrahedron volumes against the convex hull);
  tetrahedron 0.169199266917, heptahedron 0.150399348371 (8/9, checked on the hull).
- **Space filling**: #126 Corollary 2 (Lean `corollary2`): the piece tiles space by translates of itself and of its point
  reflection, and since it has a mirror plane the point reflection is a turned copy: it fills space with congruent copies.
  Numeric control: 4000/4000 random points in exactly one tile; negative control (cut 2/5): 297 points in no tile.

## Contacts: one per bond

90 face-to-face contacts, all pentagon on pentagon: 60 round the faces (on the triangles (O, A, v)), 30 across the
dodecahedron edges (on the triangles (O, a, b)). Two classes up to the 60 rotations, and the same two up to all 120
symmetries. Every contact joins two atoms at a bond: the 60 round the faces are exactly the 6-5 bonds (length 0.539344662917)
and the 30 across the edges exactly the 6-6 bonds (0.517026952727), ratio 1.043165467627 = 145/139; every atom has three
bonds (two 6-5, one 6-6), the 6-5 bonds close into 12 five-rings, one per dodecahedron face, and Euler leaves 20 more
faces: the C60 cage. The spoke face (O, A, a) and the edge face (O, a, b) are not congruent (|OA| ≠ |Oa|, exact), and each
contact plane is a mirror of the solid, so a piece placed across a contact face is always the real neighbour (the app's
test confirms: no other congruent fit has the same colour with its marks lined up).

| class | where | contacts | bond |
|---|---|---|---|
| K on K, round a face | the triangle (O, A, corner) | 60 | 6-5 |
| K on K, across an edge | the triangle (O, a, b) | 30 | 6-6 |

## Shell 1 and the flips (jobs c60shell1 and c60flips, both FINAL ok; logs `logs/c60shell1.log`, `logs/c60flips.log`)

Adapted from pdh_shells.py and pdh_flips.py of studies/2026-12-06-pentagonal-hexecontahedron-heptahedra (shared code in
scripts/c60_common.py). Shell rule (studies/2026-11-30-heptahedron-spacefiller): each piece makes copies moved by
(2/3)(X − O) for its three cut corners X; duplicates removed. Flip: a piece's point reflection through its parallelepiped
centre (turned over onto its own hexagon); the piece is achiral, so its flip is a turned copy of itself.

- scripts/c60_shells.py: control dodecahedron (t = 1) 60 → 180 new, 0 overlapping pairs (18150 near pairs). The pentakis:
  60 → 180 new (3 per piece, none duplicated), 240 in all, 14730 near pairs, NO overlapping pairs.
- scripts/c60_flips.py: control dodecahedron 60 flips, 0 overlaps. The pentakis: 60 flips against the body, each other and
  the 180 shell-1 copies, 10770 near pairs, NO overlapping pairs. Negative control (each flip moved by a tenth of its
  parallelepiped edge a₁): 120 flip-body and 30 flip-flip overlaps found.

So the recipes body + flips and body + flips + shell 1 are free of overlaps. Not checked here: that they fill the pits
exactly (no gaps), and shells beyond 1.

## In the app (study branch penta-die-heptahedra)

New family "Fullerene heptahedra (study)" (symbol ⏣) right after the Catalan heptahedra; module fullerene-hepta.js with one
entry per cage (C60 now; C80, C140 and others can be added as entries). Shapes: "Pentakis dodecahedron, C60 proportions" (the
solid, a neutral tone) and "C60 (proportions) - Pentakis heptahedron" (the piece; now the C60 GBFCK-Heptahedron), names in seven languages, "C60" and
"Pentakis" kept as they are. True-contact colours (two, a neutral palette: sienna for the 6-5 contacts, slate blue-grey for
the 6-6; none of the five solids' colours, none used by the other study families) and edge marks on the surface edge.
Recipes: body (60), body + flips (120), body + flips + shell 1 (300). In the free build (DICTO 6 Dec, for all four study
families): the hexagon to hexagon flip is a true contact (the flip kind, corners point-reflected through the hexagon centre),
and Best fits offers only placements of the verified build (relative poses of neighbouring pieces in body + flips + shell 1;
true contacts and flips first), so look-alikes on the hexagon and pieces over the pits the wrong way up are no longer offered.
Unit tests: krp-core fullerene-hepta.test.mjs and
fullerene-contacts.test.mjs, hepta-flip-contact.test.mjs, app fullerene-kits.test.mjs, hepta-flip-attach.test.mjs.

## Render

`RENDER-c60-proportioned-pentakis.png` (in the reading folder) (scripts/render_c60.py, log `logs/render_c60.log`): (a)
the 60 pieces assembled, neutral tones, hexagon faces lighter; (b) the cage they carry, same view and scale, atoms as small
spheres at the hexagon centres, the 60 6-5 bonds and the 30 6-6 bonds as rods in two tones. Exact geometry (doubles of
the exact corners); renderer from studies/2026-12-04-torus-sat-batch/scripts/render_cleo.py.

## Credits and sources

The construction and its theorem: DICTO, #126 The DICTO Heptahedra (Corollary 2, Lean `corollary2`); the regular piece:
J. H. Conway and S. Torquato, PNAS 103 (2006) 10612-10617; the idea of copying the atomic dimensions, the pentakis build and
the first numerical apex: DICTO, studies/2026-12-06-atomic-correlation (last two sections); the shell rule and flips: DICTO
(studies 2026-11-30 and 2026-12-05); the bond lengths 1.45 and 1.39 Å as used in that study. Sources opened: that study's
README, the pentagonal-hexecontahedron study's README and scripts, the app's catalan-hepta.js and catalan-contacts.js.

## Files

- `scripts/c60_common.py`: the exact field Q(√5), the dodecahedron and the pentakis dodecahedron (exact), tetrahedra, the
  cut; in double: tetrahedra, the cut, flips, shell copies, LP depth.
- `scripts/c60_hepta.py`: apex (bisection and closed form), solid, convexity, kinds, self-isometries, volumes, orbits,
  contacts, classes, the cage, tiling control; writes `data/c60_heptahedra.json`; ends `FINAL ok` only if every check passes.
- `scripts/c60_shells.py [NS]`, `scripts/c60_flips.py`: the overlap checks; each ends `FINAL ok` only with 0 overlaps and
  the controls passing.
- `scripts/render_c60.py OUT.png LOGO.png`: the render.
- `scripts/c60_final.py`: the closing check: `FINAL ok` only if every log above ends `FINAL ok` and the data file agrees
  (log `logs/c60_final.log`).

Run from the study folder with numpy and scipy (and Pillow for the render): `python3 scripts/c60_hepta.py`,
`python3 scripts/c60_shells.py 1`, `python3 scripts/c60_flips.py`, `python3 scripts/c60_final.py`.
