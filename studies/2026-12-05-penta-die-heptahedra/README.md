# The Penta-die cut into DICTO Heptahedra (5 December 2026)

For DICTO, not for publication. Known: every tetrahedron with its three outer corners cut at a third (parallel to the
opposite faces, one corner kept) fills space (#126, Corollary 2, Lean); the regular case is Conway and Torquato's (PNAS
2006). New here: DICTO's construction of #126 applied to the Penta-die (DICTO's name; the first certified closing die of
O ⊂ rTI, #35, study 2026-12-04-gap-R14-L4). Question answered: into how many kinds of heptahedra does the Penta-die break,
and do they fill space? Answer: 360 tetrahedra of 4 kinds up to mirror (6 up to direct congruence); each gives a
heptahedron (3 triangles, 3 pentagons, 1 hexagon); all four fill space by #126; two are achiral, two are chiral and fill
space together with their mirror twins, which are themselves pieces of the Penta-die. Computation, checking and drafting
with Claude (Anthropic).

> **Status box.** Double precision on one representative member of the Penta-die (below); the counts, kinds and face
> types hold for every member of the certified bracket (the die's type is constant there and the kinds follow from its
> symmetry); the space filling is the theorem of #126, with a numeric control. No paper changed. Certified enclosures of
> the coordinates were not made (see Limits).

## Construction (#126, as for the dodecahedron)

From #126 and the app (hepta.js, `heptaTetrahedra('D')`, `heptaPiece`): cut the solid from its centre O into the
tetrahedra (O, F, a, b), F the centre of a face and ab one of its edges (a pentagon gives 5); cut the three outer corners
F, a, b by the planes parallel to the opposite faces a third of the way along the edges, keeping O. The piece has the
vertices O and (2/3)Xᵢ + (1/3)Xⱼ (j ≠ i), 3 triangles, 3 pentagons, 1 hexagon, and 8/9 of its tetrahedron's volume.

Face centre for the Penta-die: the mean of the face's five corners, as in hepta.js. For the 12 regular pentagons it is
the centre. Each of the 60 irregular pentagons has stabiliser of order 2 in Ih (the identity and one reflection; checked
for all 60); the mirror passes through one corner of the face and the midpoint of the opposite edge, and the corner mean
lies on it (checked for all 60), so the cut keeps the face's symmetry.

## The Penta-die used

Support number 1 on the 12 five-fold directions, `dep` on the 60 directions of the orbit of un((1 − s) D + s I),
D = (0, φ, 1), I = (1, φ², 0); s = (411/625 + 3289/5000)/2 and dep = 1.001814023056679, as in render_closing_die.py of the
gap study (the render DICTO named). Checked: 72 pentagons, 110 corners (80 of degree 3, 30 of degree 4), volume
4.403213684528, equal to the sum of the 360 tetrahedra.

Note on that member: dep = 1.001814023… is the certified fair depth at the bracket's left end s = 411/625, not at its
midpoint; at the midpoint the fair depth is 1.00179959, and the member used here is off fairness by at most 5.1·10⁻⁵ sr
per face. It lies in the box where the die's type is certified, so every count and kind below is the Penta-die's;
volumes and lengths are those of this member (they move in the fifth decimal across the bracket).

## Results

**Tetrahedra.** 360 = 72 × 5. Kinds with O fixed and the outer corners in any order:

| kind | where | tetrahedra | direct kinds | tetrahedron volume | heptahedron volume | heptahedron |
|---|---|---|---|---|---|---|
| R | the 12 regular faces (all 5 triangles alike) | 60 | 1 | 0.0121511140 | 0.0108009902 | achiral |
| S | irregular face: the triangle on the edge the mirror bisects | 60 | 1 | 0.0101476754 | 0.0090201559 | achiral |
| A | irregular face: the two triangles next to S | 120 = 60 A + 60 A′ | 2 | 0.0117908929 | 0.0104807937 | chiral |
| B | irregular face: the two triangles at the corner on the mirror | 120 = 60 B + 60 B′ | 2 | 0.0137531598 | 0.0122250309 | chiral |

So 4 kinds up to mirror (1 from the regular faces, 3 from the irregular), 6 up to direct congruence. Each heptahedron
volume is 8/9 of its tetrahedron's (to 1e-12).

Tetrahedra (O = (0, 0, 0) first; then F, a, b), dice frame:

| kind | F | a | b |
|---|---|---|---|
| R | (0, 0.850650808, 0.525731112) | (−0.162741830, 0.732889714, 0.716272565) | (0.162741830, 0.732889714, 0.716272565) |
| S | (0.231310431, 0.951458289, 0.213765422) | (0, 0.996211526, 0.290208923) | (0.263321812, 0.895631544, 0.452950753) |
| A | (0.231310431, 0.951458289, 0.213765422) | (0.263321812, 0.895631544, 0.452950753) | (0.526940973, 0.852608404, 0.325667431) |
| B | (0.231310431, 0.951458289, 0.213765422) | (0.526940973, 0.852608404, 0.325667431) | (0.366289372, 0.958958026, 0) |

The heptahedron's vertices are O and (2/3)Xᵢ + (1/3)Xⱼ; all ten, the faces and every face's edges and angles are in
`data/penta_die_heptahedra.json`. Each piece has exactly 7 planar faces: 3 triangles, 3 pentagons, 1 hexagon (checked).
The R piece is not similar to #126's dodecahedron piece: the Penta-die's regular pentagons are small (edge 0.3255 at
distance 1 from O, against edge 1 at distance 1.1135 for the dodecahedron), so it is a much longer needle; it is an
affine image of it, as every such piece is.

**Space filling.** #126, Corollary 2, as stated in the paper: "For every tetrahedron T with kept corner O, the piece H(T)
tiles space by translates of itself and of its point reflection. The point reflection is directly congruent to H(T) (by
a rotation) exactly when H(T) has a mirror plane; otherwise the tiling uses H(T) and its mirror image." The Lean theorem
`corollary2` (module Tiling of the #126 Lean entry) has as its only hypotheses that the edges X₁ − O, X₂ − O, X₃ − O are
linearly independent and span (that is, the tetrahedron is not flat); it covers every tetrahedron, with no condition on
its shape, and applies verbatim to all four kinds. Hence: R and S fill space with congruent copies (each has a mirror
plane); A and B fill space with copies of themselves and of their mirror twins A′ and B′ (the point reflection of a chiral
piece is its mirror image), and the twins are themselves pieces of the Penta-die. Whether A or B alone (direct copies
only) fills space is not tested here: open.

Numeric control: for every kind the #126 tiling (the piece and its point reflection through the centre of the
parallelepiped with edges (2/3)(Xᵢ − O), translated by its lattice, 2 × 13³ tiles) was rebuilt from the vertices, and
4000 random points in the piece's box were tested: every point away from tile boundaries lies in exactly one tile
(4000/4000 for each kind), and the piece plus its reflection has the cell's volume (to 1e-17). Negative control: cut at
2/5 instead of 1/3, 393 of 4000 points lie in no tile.

**Chirality** (tested, not assumed): a search for an improper isometry mapping each heptahedron (and each tetrahedron)
onto itself. R and S: found (the mirror through O, F and the midpoint of the edge ab, a mirror of the Penta-die): achiral.
A and B: none: chiral; A and A′ (B and B′) are exchanged by the face's mirror, so they are mirror images and not directly
congruent; their counts 60 + 60 were checked by orientation.

## Render

`figures/penta-die-heptahedra.png`: (a) the Penta-die's 360 heptahedra, one in each tetrahedron from the centre, pulled apart (front half drawn), slate
for R, tans for S, A, B, mirror twins darker; (b)-(e) the four heptahedron kinds alone, with count, faces, volume and
chirality. Exact geometry of the data file (double), solid faces, white background, DICTO mark; neutral tones only.

## Limits

- One representative member, double precision. The true closing member s* is located in a bracket, not given in closed
  form; certified enclosures of the coordinates would need the chained Krawczyk depth boxes of the gap study's
  certify.py, which were not stored; not made. The kinds R and S are achiral exactly (their mirror is a mirror of the
  die); the chirality of A and B and the separation of the four kinds are numeric (any two kinds differ in some edge length by at least 0.029, whatever the corner order).
- Face point: the corner mean. Any other point on the face's mirror (for instance the area centroid) gives the same
  counts, kinds and chirality pattern, with other lengths.

## Credits and sources

The construction and its theorem: DICTO, #126 The DICTO Heptahedra (Corollary 2, Lean `corollary2`, `cutTet_eq_half1`);
the regular piece: J. H. Conway and S. Torquato, PNAS 103 (2006) 10612-10617. The Penta-die: DICTO's name for the closing
die of study 2026-12-04-gap-R14-L4 (#35's loose step O ⊂ rTI). Renderer: render_cleo.py of study
2026-12-04-torus-sat-batch. Sources opened: paper #126 (HTML), its Lean modules Corollary, Halves, Tiling, the app's
hepta.js, the gap study's README, screen.py, render_closing_die.py and certify.json.

## Files

- `scripts/penta_hepta.py`: the die, stabilisers, tetrahedra, kinds, heptahedra, chirality, tiling control; ends `FINAL ok`.
- `scripts/render_penta_hepta.py`: the figure (args OUT.png LOGO.png RENDER_CLEO.py); ends `FINAL ok`.
- `data/penta_die_heptahedra.json`: die vertices and faces; per kind the tetrahedron, heptahedron vertices, faces, face
  shapes, volumes, chirality, tiling control.
- `scripts/render_assembled.py`: the two assembled / pulled-apart figures with their checks (args OUTDIR LOGO.png RENDER_CLEO.py); ends `FINAL ok`.
- `figures/penta-die-heptahedra.png`, `figures/penta-die-60-symmetry-heptahedra.png`, `figures/penta-die-360-heptahedra.png`.

Run from the study folder: `python3 scripts/penta_hepta.py`, then `python3 scripts/render_penta_hepta.py
figures/penta-die-heptahedra.png ../../papers/dicto-logo.png ../2026-12-04-torus-sat-batch/scripts/render_cleo.py`.

## The 60 identical symmetry heptahedra cannot fill space (5 Dec; DICTO: "I wonder if the sixty variety might still fill space")
scripts/sym_hepta.py (FINAL ok), data/symmetry_heptahedron.json. The symmetry heptahedron = the die cut by the cone from its centre over the
spherical triangle of two neighbouring five-fold axes and the three-fold axis between them (two of the 120 mirror pieces joined across a
mirror). Checks: 7 faces (2 triangles, 4 quadrilaterals, 1 hexagon), 60 x volume = die volume (4.40321368).
Its 14 edges carry 6 dihedral angles: 36, 75.738575, 90, 120, 155.2216, 158.222526 degrees. Edge-closure test (necessary for any tiling by
the piece and its mirror image, edge-to-edge or not): around each edge the angles of the pieces there must add to 360 degrees, or to 180
where the edge runs inside another piece's face. 36, 90, 120 close (e.g. 5 x 36 + 2 x 90). The edges of 75.74, 155.22 and 158.22 degrees close
in no way: the closest any combination of the piece's angles comes to 180 or 360 is 0.0389, 3.0398 and 0.0389 degrees.
Verdict: the symmetry heptahedron cannot fill space (with or without its mirror image). The 155.22-degree edge misses by over 3 degrees,
far beyond the double-precision error (about 1e-6 degrees) and the variation over the certified box; a fully certified statement needs
interval enclosures of the three angles (not yet done). The #126 heptahedra R, S, A, B above do fill space (Corollary 2).

## Renders: the die assembled and pulled apart (5 Dec)
`scripts/render_assembled.py` (FINAL ok); exact geometry of the two data files, renderer as above; pulled apart = each piece moved
outward by a fixed factor times its centroid (each piece lies in its own cone from the centre, so the moved pieces do not overlap).
- `figures/penta-die-60-symmetry-heptahedra.png`: (a) the 60 symmetry heptahedra assembled into the Penta-die, (b) pulled apart
  (0.9 x centroid). The 60 are the images of the one in `data/symmetry_heptahedron.json` under the 60 rotations of the icosahedral
  group (generated by the 5-fold turn about (0, phi, 1) and the 3-fold turn about (1, 1, 1); checked: 60 distinct rotations, each
  maps the die's vertices onto themselves). Checked: the 60 images are distinct, their volumes sum to the die's (4.403213684528,
  to 1e-12), and of 18839 random points of the die none lies inside two pieces and every one lies in some piece.
- `figures/penta-die-360-heptahedra.png`: (a) the 360 #126 heptahedra assembled, (b) pulled apart (1.1 x centroid), all 360 drawn,
  coloured by kind (slate R; tans S, A, B; twins A', B' darker). Their union is the die with 182 pits, 1/9 of its volume: at each of
  the 72 face points F the pyramid from the centre over that face shrunk by 1/3 toward F (the five cut F-corners; 1/27 of the die
  in all), and at each of the 110 corners v the die near v shrunk by 1/3 toward v, reaching in to (2/3)v (the cut a- and b-corners;
  2/27 in all). Checked: every piece 3 triangles, 3 pentagons, 1 hexagon; volumes sum to 8/9 of the die (to 1e-12); no random point
  inside two pieces; a point lies in no piece exactly when it lies in a pit (away from boundaries); shares 0.0375 and 0.0733 of the
  sample for face and corner pits (1/27 = 0.0370, 2/27 = 0.0741).
- `figures/penta-die-heptahedra.png` panel (a) now draws the heptahedra (it drew the tetrahedra before); caption and title say so.

## A first shell on the 360 #126 heptahedra (6 Dec; DICTO: "so with 360 heptahedra is it still not possible to fill up pits etc.?")
scripts/penta_shells.py (job pdshell1, FINAL ok). DICTO's shell rule (each piece makes copies moved by (2/3)(X - centre corner) for its
three cut corners X; duplicates removed). Control: the regular dodecahedron's 60 -> 180 new, no overlaps (matches the recorded shells).
Penta-die: 360 -> 1080 new pieces (3 per piece, none duplicated), 1440 in all, NO overlapping pairs (LP depth 0 for every near pair).
So the first shell fits without collisions although the pieces round each pit are of different kinds. Not yet checked: that the shell
fills the pits exactly (no gaps), and shells 2 and beyond.

## Flips fit (6 Dec; DICTO: "no opposite-placed heptahedra yet on the second skin, but I can see gaps where they might fit")
scripts/penta_flips.py (job pdflips, FINAL ok). Flip = a piece's point reflection through its parallelepiped centre (turned over onto its
own hexagon). Control: dodecahedron 60 flips, 0 overlaps. Penta-die: 360 flips, NO overlapping pairs with the body, with each other, or
with the 1080 shell-1 copies. Next: recipe 'body + flips + shell 1' on the app study branch; check that copies + flips fill shell 1 exactly.

Shell 2 (job pdshell3, 6 Dec): 2160 new, 3600 total, NO overlapping pairs (count = 360 x 6, as for the dodecahedron's 60 x 6). Shell 3 running.
Shell 3 (job pdshell3, FINAL ok): 3600 new, 7200 total, NO overlapping pairs. Counts so far 360, 1080, 2160, 3600 = 360 x 1, 3, 6, 10 (totals 360 x 1, 4, 10, 20), exactly 6 x the dodecahedron's. Not yet checked: exact filling (with the flips) and shells beyond 3.

## No gaps (6 Dec; DICTO: "shells filling fully on heptahedron Penta-die?")
scripts/penta_fill.py (FINAL ok; random points, double precision). Pieces: body + flips + shell-1 copies + their flips (2880). Of 6000
random points in each ball of radius 0.9, 1.0 and 1.1 (die inradius = 1, so 1.1 reaches past the die's surface and pits): every point lies
in exactly one piece: no gaps, no overlaps. Control: the regular dodecahedron (480 pieces), the same. So with the flips, the pits fill
completely and the filling continues past the die. Further out needs shell 2 with its flips (not yet tested); a sampling test, not a proof.

Flips through shell 3 (job pdfilmflips, 6 Dec, run for the film; FINAL ok): 7200 copies (body + shells 1-3) and their 7200 flips, 10,966,500 near pairs tested: NO overlapping pairs (dodecahedron control 0). So 14,400 pieces fit together through shell 3. Gap test beyond shell 1 still to do.

## What closes the outer surface with whole pieces (6 Dec; DICTO on the film: "why didn't it cap completely on the last cycle")
**Model (from #126).** In the cone of each tetrahedron (apex at the die centre, X1 the face point, X2, X3 two corners) put a_j = (2/3) X_j
and write a point as t1 a1 + t2 a2 + t3 a3 (all t_j >= 0 in its cone). A body piece is the unit cube [0,1]^3 cut to t1 + t2 + t3 <= 3/2
(its hexagon on that plane), its flip is the rest of the cube, and the shell-n copies (and flips) are the same cut cube moved to
m + [0,1]^3 with m >= 0, m1 + m2 + m3 = n. Because X1, X2, X3 lie in one face plane, the level s = t1 + t2 + t3 is the same on the die
scaled by 2s/3, on every face. So a copy of shell n spans the levels n to n + 3/2 and its flip n + 3/2 to n + 3; all hexagons of shell n
lie on the die scaled by (2n + 3)/3.

**No flat cap with whole pieces (proved, by the model).** Let L be the lowest level of a gap in a set of whole pieces. The pieces tile
without overlap, so every piece with points just below L is in the set. One of them always reaches level L + 1 or higher: with f the
fractional part of L, the copy whose cell starts at floor(L) (top floor(L) + 3/2) when 0 < f <= 1/2, the flip of the cell starting at
floor(L) - 1 (top floor(L) + 2) when f > 1/2, and the flip of the cell starting at L - 2 (top L + 1) when L is whole. So the highest
corner level U and L always differ by at least 1: no choice of whole pieces closes the surface between two levels closer than one
shell step.

**The best ending reaches that bound:** shells 0..n each with their flips, then the shell-(n+1) copies without flips. Then L = n + 2,
U = n + 3. For the film (n = 3): closed solid up to level 5 (the die scaled by 10/3); between levels 5 and 5.5 the shell-4 copies' hexagons
form a skin with small dents (in the continuum of many cells, the covered fraction at level 5 + v is 1 - v^2/2 for v up to 1/2,
the dents being cube corners that reach down to level 5 as points); above 5.5 only the tips of the shell-3 flips stand out (covered
fraction (1 - v)^2/2 at level 5 + v: 12.5% of the area at 5.5, tapering to points at level 6).
Ending b (shells 0-2 with flips + shell-3 copies) is the same shape one step smaller (L = 4, U = 5). The v1 film end (shells 0-3 with
flips, E0) has L = 4, U = 6: only half the area covered at level 5, the windows between the flips reaching down to level 4.

**Checked with the real pieces** (scripts/penta_cap.py, job pdcap, FINAL ok, log in `logs/pdcap.log`; random points, double precision):
- the shell-4 copies (5400) against every near piece of the ending (copies 0-4, flips 0-3; 3,803,580 near pairs, LP depth): 0 overlapping
  pairs; control dodecahedron 0.
- 20000 points per ending: in every case the real pieces' hull test agrees with the cell model at 100.00%, and no point lies in two
  pieces. Coverage by level band (Penta-die; dodecahedron control within 0.02 of it everywhere):

| ending | 4.00 | 4.50 | 5.00 | 5.25 | 5.50 | 5.75 | lowest gap level seen | highest corner |
|---|---|---|---|---|---|---|---|---|
| E0: shells 0-3 + flips (v1 film end) | 0.983 | 0.717 | 0.285 | 0.131 | 0.046 | 0.007 | 4.085 | 6 |
| Ea: E0 + shell-4 copies | 1.000 | 1.000 | 0.985 | 0.905 | 0.050 | 0.005 | 5.118 | 6 |
| Eb: shells 0-2 + flips + shell-3 copies | 0.985 | 0.042 | 0.000 | | | | 4.079 | 5 |

  (bands 0.25 wide, from the level shown; Eb's 4.00 and 4.50 bands play the parts of Ea's 5.00 and 5.50.)
- 3000 rays from the centre: Ea, the level where a ray first leaves the solid: 5% below 5.26, median 5.51 (the hexagon skin), 95% below
  5.61, maximum 5.95; E0: median 4.89, spread 4.02 to 5.99. No ray re-enters the solid after leaving it in any ending (the flips stand
  radially, no overhangs).

So the film ends with Ea: the shell-4 copies close the windows of shell 3; the skin is complete to level 5 and 90-98% complete to level
5.5; what stays open are point-deep dents between the shell-4 hexagons and the shell-3 flip tips standing half a level proud. A complete
closed cap with whole pieces does not exist; closing it flat would need cut pieces.

No gaps through shell 2 (job pdfill2, 6 Dec, FINAL ok): body + shells 1-2 + all flips (7200 pieces), 6000 random points in each ball of radius 1.2, 1.4, 1.6: every point in exactly one piece (dodecahedron control the same). Sampling, not a proof.

No gaps through shell 3 (job pdfill3, 7 Dec, FINAL ok): body + shells 1-3 + all flips (14,400 pieces), 6000 random points in each ball of radius 1.8, 2.0, 2.2: every point in exactly one piece (dodecahedron control the same). Sampling, not a proof.

Collision check through shell 3 (job pdshell5, 7 Dec): shells 1-3 clean (1080, 2160, 3600 new; 7200 total; 0 overlapping pairs); shells 4-5 running.
Shell 4 (job pdshell5, 7 Dec): 5400 new (= 360 x 15), 12600 total, 0 overlapping pairs. Shell 5 running.
Shell 5 (job pdshell5, 7 Dec, FINAL ok): 7560 new (= 360 x 21), 20160 total, 0 overlapping pairs: collision-free through shell 5 (counts 360 x 3, 6, 10, 15, 21).
