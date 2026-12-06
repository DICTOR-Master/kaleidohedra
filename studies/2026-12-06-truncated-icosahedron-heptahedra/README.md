# The truncated icosahedron cut into DICTO Heptahedra (6 December 2026)

For DICTO, not for publication. Known: every tetrahedron with its three outer corners cut at a third (parallel to the
opposite faces, one corner kept) fills space (#126, Corollary 2, Lean); the regular case is Conway and Torquato's (PNAS
2006). New here: DICTO's construction of #126 applied to the truncated icosahedron, the first of the Archimedean
heptahedra (DICTO 6 Dec: "Can we start to build a truncated icosahedron on the research branch ... it may become the
first of several constructions in its group"; family name "Archimedean heptahedra" approved by DICTO). Question
answered: into how many kinds of heptahedra does the truncated icosahedron break, are they chiral, how do they meet, and
do the shell rule's first shell and the flips fit without overlaps? Answer: 180 pieces of 2 kinds (60 from the pentagons,
120 from the hexagons), both achiral, both filling space by #126; 270 face contacts in 4 classes; shell 1 (540 pieces) and
the 180 flips fit with no overlaps. Computation, checking and drafting with Claude (Anthropic).

> **Status box.** Kinds, counts, mirrors and volumes exact (sympy, in Q(√5)); group orbits, contacts, face counts and the
> overlap checks in double precision (LP depth over every near pair, with dodecahedron controls and a negative control);
> the space filling is the theorem of #126 with a numeric control. No paper changed. App: the family "Archimedean
> heptahedra (study)" on the app study branch (penta-die-heptahedra), right after the Penta-die heptahedra.

## Construction (#126, as for the Penta-die)

The truncated icosahedron with edge 1: corners the even permutations of (0, ±1, ±3φ), (±1, ±(2 + φ), ±2φ),
(±φ, ±2, ±(2φ + 1)), halved; 12 regular pentagons, 20 regular hexagons, 90 edges (60 pentagon-hexagon, 30
hexagon-hexagon). Cut from its centre O into the tetrahedra (O, F, a, b), F the mean of a face's corners (its centre) and
ab one of its edges: 12 × 5 + 20 × 6 = 180. Each cut at F, a, b by the planes parallel to the opposite faces a third of
the way along the edges, keeping O: vertices O and (2/3)Xᵢ + (1/3)Xⱼ, 3 triangles, 3 pentagons, 1 hexagon, 8/9 of the
tetrahedron's volume.

## Results (scripts/ti_hepta.py, FINAL ok, log `logs/ti_hepta.log`)

Exact checks: 60 corners, all at R² = 29/8 + 9√5/8; every face regular (every edge exactly 1, planar, corners on a circle
round the corner mean).

**Kinds.** Squared lengths (OF, Oa, Ob, Fa, Fb, ab), O fixed, outer corners in any order; exactly 2 kinds:

| kind | where | count | OF² | Oa² = Ob² | Fa² = Fb² | ab² | tetrahedron volume | heptahedron volume |
|---|---|---|---|---|---|---|---|---|
| P | the 12 pentagons | 60 | 25/8 + 41√5/40 | 29/8 + 9√5/8 | 1/2 + √5/10 | 1 | 7/48 + 13√5/240 | 7/54 + 13√5/270 = 0.237292161880 |
| H | the 20 hexagons | 120 | 21/8 + 9√5/8 | 29/8 + 9√5/8 | 1 | 1 | 3/16 + √5/16 | 1/6 + √5/18 = 0.290892665417 |

60 V_P + 120 V_H = (125 + 43√5)/4, the solid's volume, exactly. Every piece: 7 faces, 3 triangles, 3 pentagons, 1 hexagon.

**H lies in two places.** 60 over a pentagon-hexagon edge, 60 over a hexagon-hexagon edge: one shape (the tetrahedra
have equal edge lengths), two orbits of the symmetry group. The 180 pieces form 3 orbits of 60 under Ih (and the same 3
under its 60 rotations): P, H on a pentagon edge, H on a hexagon edge.

**Chirality** (tested, not assumed). For every one of the 180 pieces, the reflection in the plane through O, F and the
midpoint of ab maps the heptahedron onto itself, exactly: each piece has a mirror, so both kinds are achiral. Each of
these 180 planes is also a mirror of the truncated icosahedron (exact). In the app's unit test the same is found by a
search for improper symmetries (found for P and H; none for the Penta-die's chiral piece A, the control).

**Space filling.** #126, Corollary 2, as stated in the paper: "For every tetrahedron T with kept corner O, the piece H(T)
tiles space by translates of itself and of its point reflection. The point reflection is directly congruent to H(T) (by
a rotation) exactly when H(T) has a mirror plane; otherwise the tiling uses H(T) and its mirror image." The Lean theorem
`corollary2` (module Tiling of the #126 Lean entry) needs only that the edges X₁ − O, X₂ − O, X₃ − O are linearly
independent and span (the tetrahedron is not flat). Hence P and H each fill space with congruent copies of themselves
(each has a mirror plane). Numeric control: for each kind, the piece and its point reflection through the centre of the
parallelepiped with edges (2/3)(Xᵢ − O), translated by its lattice (2 × 7³ tiles): 4000/4000 random points in the
piece's box in exactly one tile; negative control (cut 2/5): 374 (P) and 311 (H) points in no tile.

**Contacts in the assembled solid.** 270 face-to-face contacts, all pentagon on pentagon:

| class | pieces | where | contacts |
|---|---|---|---|
| P on P | two pieces of one pentagon | spoke (O, F, corner) | 60 |
| P on H | H over a pentagon-hexagon edge | edge (O, a, b) | 60 |
| H on H | the two places of H round a hexagon | spoke | 120 (60 + 60 up to rotations: mirror images) |
| H on H | both over a hexagon-hexagon edge | edge | 30 |

4 classes up to Ih, 5 up to its rotations. Open faces: the hexagons (on the surface) and the triangles (pit walls: one at
the face point, two at corners).

## Shell 1 and the flips (jobs tishell1 and tiflips, both FINAL ok; logs `logs/tishell1.log`, `logs/tiflips.log`)

Adapted from penta_shells.py and penta_flips.py of studies/2026-12-05-penta-die-heptahedra (shared code in
scripts/ti_common.py). DICTO's shell rule (studies/2026-11-30-heptahedron-spacefiller, TWO SHELLS): each piece makes
copies moved by (2/3)(X − O) for its three cut corners X; duplicates removed. Flip: a piece's point reflection through
its parallelepiped centre (turned over onto its own hexagon).

- scripts/ti_shells.py: control dodecahedron 60 → 180 new, 0 overlapping pairs (18150 near pairs). Truncated
  icosahedron: 180 → 540 new (3 per piece, none duplicated), 720 in all, 149370 near pairs, NO overlapping pairs.
- scripts/ti_flips.py: control dodecahedron 60 flips, 0 overlaps. Truncated icosahedron: 180 flips against the body,
  each other and the 540 shell-1 copies, 101670 near pairs, NO overlapping pairs. Negative control (each flip moved by a
  tenth of its parallelepiped edge a₁): 360 flip-body and 90 flip-flip overlaps found (worst depth 0.078).

So the recipes body + flips and body + flips + shell 1 are free of overlaps. Not checked here: that they fill the pits
exactly (no gaps; the Penta-die's random-point test penta_fill.py could be adapted), and shells beyond 1.

## In the app (study branch penta-die-heptahedra)

Family "Archimedean heptahedra (study)" right after the Penta-die heptahedra: the truncated icosahedron, P, and H in its
two places as two building pieces (HP, HH: the same corners, coloured for their own contacts). True-contact colours and
edge marks as the Penta-die's: one colour per contact class up to rotations (5, none of the five solids' colours, none of
the Penta-die's), the mark on the surface edge, and on the symmetric edge face of P and HP an edge from the centre (so P
on P or HP on HP across it does not line up). Recipes: body (180), body + flips (360), body + flips + shell 1 (900).

## Credits and sources

The construction and its theorem: DICTO, #126 The DICTO Heptahedra (Corollary 2, Lean `corollary2`); the regular piece:
J. H. Conway and S. Torquato, PNAS 103 (2006) 10612-10617; the shell rule and flips: DICTO (studies 2026-11-30 and
2026-12-05). Sources opened: the #126 Lean module Tiling (statement of `corollary2`), the Penta-die study's README and
scripts penta_shells.py and penta_flips.py, the heptahedron spacefiller study's README (TWO SHELLS), the app's hepta.js
and penta-die-hepta.js.

## Files

- `scripts/ti_common.py`: the solid, the dodecahedron control, tetrahedra, the cut, flips, shell copies, LP depth.
- `scripts/ti_hepta.py`: exact kinds, mirrors, volumes; orbits, contacts, classes; tiling control; writes
  `data/ti_heptahedra.json`; ends `FINAL ok` only if every check passes.
- `scripts/ti_shells.py [NS]`, `scripts/ti_flips.py`: the overlap checks; each ends `FINAL ok` only with 0 overlaps and
  the controls passing.
- `logs/`: the three runs.

Run from the study folder with numpy, scipy and sympy: `python3 scripts/ti_hepta.py`, `python3 scripts/ti_shells.py 1`,
`python3 scripts/ti_flips.py`.
