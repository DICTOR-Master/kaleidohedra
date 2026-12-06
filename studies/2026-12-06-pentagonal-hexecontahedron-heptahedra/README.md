# The pentagonal hexecontahedron cut into DICTO Heptahedra (6 December 2026)

For DICTO, not for publication. Known: every tetrahedron with its three outer corners cut at a third (parallel to the
opposite faces, one corner kept) fills space (#126, Corollary 2, Lean); the regular case is Conway and Torquato's (PNAS
2006); the pentagonal hexecontahedron is the Catalan solid dual to the snub dodecahedron (chiral, 60 congruent pentagons).
New here: DICTO's construction of #126 applied to the pentagonal hexecontahedron, the first of the Catalan heptahedra
(DICTO 6 Dec: family name "Catalan heptahedra (study)" approved; "a good test case", the hardest Catalan). Question
answered: into how many kinds of heptahedra does it break, which are chiral, how do they meet, and do the shell rule's
first shell and the flips fit without overlaps? Answer: 300 pieces of 2 kinds, not 3: S on the three short edges of each
face (180, achiral) and L on the two long edges (120 = 60 L + 60 L′, chiral, mirror twins); so 3 types counting mirror
twins, and 5 places in each face; 450 face contacts in 8 classes; shell 1 (900 pieces) and the 300 flips fit with no
overlaps. Computation, checking and drafting with Claude (Anthropic).

> **Status box.** Solid, faces, insphere points, the face mirror, kinds, every self-isometry of each piece (so the
> chirality), mirrors between places and volume ratios exact, in the field Q(ξ) (ξ the real root of x³ + 2x² − φ²; exact
> arithmetic modulo ξ's minimal polynomial over Q, degree 6, irreducible, checked); orbits, contacts, face counts and the
> overlap checks in double precision (LP depth over every near pair, with dodecahedron controls and a negative control);
> the space filling is the theorem of #126 with a numeric control. The expectation given at the start (3 kinds, 5 types)
> was tested and is not what the solid gives: the three short-edge pieces are one shape. No paper changed. App: the
> family "Catalan heptahedra (study)" on the app study branch (penta-die-heptahedra), right after the Archimedean
> heptahedra.

## The solid and its hand

The snub dodecahedron of the published coordinates (Wikipedia, "Snub dodecahedron"): the orbit of
p = (φ² − φ²ξ, −φ³ + φξ + 2φξ², ξ) under M1 (the turn by 2π/5 about (0, 1, φ)) and M2 (the cyclic shift, 2π/3 about
(1, 1, 1)); checked exactly: 60 corners on one sphere, 92 faces (80 triangles, 12 pentagons), all 150 edges of squared
length 4ξ²(1 − ξ). Its polar: the face planes v · X = |v|² (v a snub corner), so each face touches the insphere at F = v;
the 92 corners are the poles of the snub faces (exact). This is one hand of the pentagonal hexecontahedron; the other
hand is its mirror image (all coordinates negated), and its family of pieces is the mirror image of this one.

Every face, named A B C D E counter-clockwise seen from outside from its apex A (the corner where its two long edges
meet; a corner of degree 5): AB = EA long, BC = CD = DE short (exact; long/short = 1.749852566736). The face's mirror line
runs through A and the midpoint of CD: the reflection in the plane (O, A, mid CD) swaps B with E and C with D, exactly,
and the insphere point F lies on that line (exact; F is not the corner mean, they are 0.014227 apart at short edge 1).
The 60 rotations carry face 0 onto every face, corner by corner (one face up to rotation). The 12 apexes lie at one
distance from O and the 80 other corners at another (exact). **The hand, stated checkably**: in every face, the corner
on a three-fold axis is D (in the mirror hand it is C).

## Construction (#126, as for the Penta-die and the truncated icosahedron)

Cut from its centre O into the tetrahedra (O, F, a, b), F the insphere point of a face and ab one of its edges:
60 × 5 = 300. Each cut at F, a, b by the planes parallel to the opposite faces a third of the way along the edges,
keeping O: vertices O and (2/3)Xᵢ + (1/3)Xⱼ, 3 triangles, 3 pentagons, 1 hexagon, 8/9 of the tetrahedron's volume.

## Results (scripts/pdh_hepta.py, FINAL ok, log `logs/pdh_hepta.log`)

**Kinds.** Squared lengths (OF, Oa, Ob, Fa, Fb, ab), O fixed, outer corners in any order, compared exactly: exactly 2
kinds. B, C, D and E are all at one distance from O, and F is the foot of the perpendicular from O, so they are also all
at one distance from F: the triangles FBC, FCD, FDE are congruent isosceles triangles, and the three short-edge
tetrahedra are one shape.

| kind | where | count | squared OF, Oa, Ob, Fa, Fb, ab (short edge 1) | tetrahedron volume | heptahedron volume | chirality |
|---|---|---|---|---|---|---|
| S | the three short edges BC, CD, DE (places S1, S2, S3) | 180 = 3 × 60 | 12.24670, 13.19290, 13.19290, 0.94621, 0.94621, 1 | 0.4866627233 | 0.4325890874 | achiral |
| L | the two long edges AB (L) and EA (L′) | 120 = 60 L + 60 L′ | 12.24670, 14.50504, 13.19290, 2.25834, 0.94621, 3.06198 | 0.8515880156 | 0.7569671249 | chiral |

(Squared lengths at short edge 1, from the data file; the log gives them in the raw scale of the polar.)
Exact volume ratio V_L / V_S in Q(ξ) is in the log; 180 V_S and 120 V_L are 0.461559399757 and 0.538440600243 of the solid,
whose volume is 189.7898520674 at short edge 1 (inradius 3.4995278489). The 300 tetrahedra sum to the solid's volume (exact sum,
checked against the convex hull in double). Every piece: 7 faces, 3 triangles, 3 pentagons, 1 hexagon.

**Places.** Under the 60 rotations the 300 pieces form 5 orbits of 60, one per place: L (AB), S1 (BC), S2 (CD, the edge
the mirror line crosses), S3 (DE), L′ (EA). In every face the face mirror maps S2 onto itself, S1 onto S3 and L onto L′
(exact, all ten corners). The face mirror is a symmetry of the face only: the solid itself has no mirror.

**Chirality** (tested, not assumed, exact): a complete search over all permutations of each piece's ten corners that
keep every squared distance, with the orientation of each. S (in each of its three places): the identity and one
improper isometry, the mirror through O, F and the midpoint of ab: achiral. L and L′: the identity only, for the
heptahedron and for its tetrahedron: chiral; since L′ is the face mirror's image of L, L and L′ are mirror images and not
directly congruent. The app's unit test repeats the test by a search for improper symmetries (one for S, none for L and
L′) and checks that L reflected is a turned L′ while L is not.

**Space filling.** #126, Corollary 2, as stated in the paper: "For every tetrahedron T with kept corner O, the piece H(T)
tiles space by translates of itself and of its point reflection. The point reflection is directly congruent to H(T) (by
a rotation) exactly when H(T) has a mirror plane; otherwise the tiling uses H(T) and its mirror image." The Lean theorem
`corollary2` (module Tiling of the #126 Lean entry) needs only that the edges X₁ − O, X₂ − O, X₃ − O are linearly
independent and span (the tetrahedron is not flat). Hence S fills space with congruent copies of itself (it has a mirror
plane), and L fills space with copies of itself and of its mirror twin L′ (both of them pieces of the solid). Whether L
alone, with direct copies only, fills space is not tested here: open. Numeric control: for each kind, the piece and its
point reflection through the centre of the parallelepiped with edges (2/3)(Xᵢ − O), translated by its lattice
(2 × 13³ tiles): 4000/4000 random points in the piece's box in exactly one tile; negative control (cut 2/5): 335 (S) and
346 (L) points in no tile.

**Contacts in the assembled solid.** 450 face-to-face contacts, all pentagon on pentagon (300 round the faces, "spoke",
on the triangles (O, F, corner); 150 across the edges, on the triangles (O, a, b)). 8 classes up to the solid's 60
rotations (it has no other symmetry), each class one colour in the app:

| class | where | contacts |
|---|---|---|
| S1 on S1 | across a short edge BC; the two faces' BC meet there, on a two-fold axis | 30 |
| S1 on S2 | spoke at C | 60 |
| S1 on L | spoke at B | 60 |
| S2 on S3 | across a short edge (CD of one face on DE of the next) | 60 |
| S2 on S3 | spoke at D | 60 |
| S3 on L′ | spoke at E | 60 |
| L on L′ | spoke at the apex A | 60 |
| L on L′ | across a long edge (AB of one face on EA of the next) | 60 |

Open faces: the hexagons (on the surface) and the triangles (pit walls: one at the face point, two at corners). The edge
faces of S (in all three places) are mirror-symmetric pentagons (|Oa| = |Ob|, exact); the app's marks take this into
account (below).

## Shell 1 and the flips (jobs pdhshell1 and pdhflips, both FINAL ok; logs `logs/pdhshell1.log`, `logs/pdhflips.log`)

Adapted from ti_shells.py and ti_flips.py of studies/2026-12-06-truncated-icosahedron-heptahedra (shared code in
scripts/pdh_common.py). DICTO's shell rule (studies/2026-11-30-heptahedron-spacefiller, TWO SHELLS): each piece makes
copies moved by (2/3)(X − O) for its three cut corners X; duplicates removed. Flip: a piece's point reflection through
its parallelepiped centre (turned over onto its own hexagon); the flip of S is a turned S, the flip of L is an L′ and the
other way round.

- scripts/pdh_shells.py: control dodecahedron 60 → 180 new, 0 overlapping pairs (18150 near pairs). Pentagonal
  hexecontahedron: 300 → 900 new (3 per piece, none duplicated), 1200 in all, 402180 near pairs, NO overlapping pairs.
- scripts/pdh_flips.py: control dodecahedron 60 flips, 0 overlaps. Pentagonal hexecontahedron: 300 flips against the
  body, each other and the 900 shell-1 copies, 276360 near pairs, NO overlapping pairs. Negative control (each flip moved
  by a tenth of its parallelepiped edge a₁): 600 flip-body and 150 flip-flip overlaps found (worst depth 0.117).

So the recipes body + flips and body + flips + shell 1 are free of overlaps. Not checked here: that they fill the pits
exactly (no gaps), and shells beyond 1.

## In the app (study branch penta-die-heptahedra)

Family "Catalan heptahedra (study)" right after the Archimedean heptahedra: the pentagonal hexecontahedron itself, S in
its three places as three building pieces (S1, S2, S3: the same corners, coloured for their own contacts), L and its
mirror twin L′ as pieces of their own. True-contact colours and edge marks as the Penta-die's and the truncated
icosahedron's: one colour per contact class (8, none of the five solids' colours, none of the Penta-die's or the
truncated icosahedron's), the mark on the surface edge; on the S2-S3 edge contact (a mirror-symmetric pentagon on a
piece with a mirror) an edge from the centre instead, leaving the kept corner on S2's side and entering it on S3's, so
that S2 on S2 or S3 on S3 across it does not line up; S1 on S1 keeps the surface mark (it meets itself there). Checked in
the unit tests: every true contact lines up; every mirror placement across a contact face and every S in another S's
place fails unless it is the real neighbour; in face attach no other congruent fit has the same colour with its marks
lined up. Recipes: body (300), body + flips (600), body + flips + shell 1 (1500).

## Credits and sources

The construction and its theorem: DICTO, #126 The DICTO Heptahedra (Corollary 2, Lean `corollary2`); the regular piece:
J. H. Conway and S. Torquato, PNAS 103 (2006) 10612-10617; the shell rule and flips: DICTO (studies 2026-11-30 and
2026-12-05); the snub dodecahedron's coordinates (ξ, the point p, the turns M1 and M2): Wikipedia, "Snub dodecahedron",
section Cartesian coordinates (checked here, not assumed: all edges equal, as published). Sources opened: that page, the
#126 Lean module Tiling (statement of `corollary2`), the truncated icosahedron study's README and scripts, the Penta-die
study's README, the app's archimedean-hepta.js and archimedean-contacts.js.

## Files

- `scripts/pdh_common.py`: the exact field Q(ξ), the 60 rotations, the snub dodecahedron, the solid in double, the
  dodecahedron control, tetrahedra, the cut, flips, shell copies, LP depth.
- `scripts/pdh_hepta.py`: exact solid, faces, mirror, hand, kinds, self-isometries, volumes; orbits, contacts, classes;
  tiling control; writes `data/pdh_heptahedra.json`; ends `FINAL ok` only if every check passes.
- `scripts/pdh_shells.py [NS]`, `scripts/pdh_flips.py`: the overlap checks; each ends `FINAL ok` only with 0 overlaps
  and the controls passing.
- `logs/`: the three runs.

Run from the study folder with numpy, scipy and sympy: `python3 scripts/pdh_hepta.py`, `python3 scripts/pdh_shells.py 1`,
`python3 scripts/pdh_flips.py`.
