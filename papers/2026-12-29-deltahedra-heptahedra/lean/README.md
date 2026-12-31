# The DICTO Heptahedra of the Deltahedra (Lean 4 + Mathlib)

Author: DICTO. Draft entry of 31 December 2026, prepared for the Palomar registry; not submitted, no repository yet.

A Lean 4 / Mathlib formalisation of the counts of Theorem 2 and of the Dehn invariants of Propositions 5 and 6 of
DICTO's paper *The DICTO Heptahedra of the Deltahedra: Every Convex Deltahedron Fills Space Through Its Heptahedra*
(draft; paper number and DICTO DOI to be assigned).

**Known, new, and the question answered.** A convex deltahedron is cut from an inner point `O` into `F` tetrahedra, one
over each face, and each tetrahedron `O, X₁, X₂, X₃` into DICTO heptahedra: the tetrahedron with its three outer corners
cut off a third of the way along the edges (DICTO's paper #126). That the Dehn invariant is additive, scales with
length and is zero for a solid that tiles space is classical (Dehn 1901; Debrunner 1980); the non-vanishing for the
regular tetrahedron, octahedron and icosahedron is classical and machine-checked in DICTO's Dehn Canon. New here, and
machine-checked: how many pieces and corners a shell and a filled build of `n` layers have, for every `n` (the
corners from an inclusion and exclusion whose geometric hypotheses are stated), that every piece of every tetrahedron
has Dehn invariant zero while equal cuts at `c ≠ 1/3` do not, and that the triangular bipyramid J12 and the
triaugmented triangular prism J51 have Dehn invariants 2 and −3 times that of the regular tetrahedron of the same
edge, so that no similar copy of them fills space, and that the pentagonal bipyramid J13 (by its 10 face planes) has the
Dehn invariant of Table 2 of the paper, not zero (1 Jan 2027).

## The forty-four statements (`Challenge.lean`, namespace `DictoDeltahedra`)

| Paper | Lean | |
|---|---|---|
| Theorem 2 (a), (b): pieces of whole shell `n`: `F (n + 1)²`; of the filled build: `F (n + 1)(n + 2)(2n + 3)/6` | `shell_pieces_count`, `filled_pieces_count` | formalised |
| Proof of Theorem 2: corners in one closed cone, on one closed wall, on one ray (filled build; whole shell) | `corners_formula`, `card_wall1`–`card_wall3`, `card_ray1`–`card_ray3`; `card_shellCorners`, `card_wallS1`–`card_wallS3`, `card_rayS1`–`card_rayS3` | formalised, for the triples of the cone's frame |
| Proof of Theorem 2: inclusion and exclusion over cones, walls and rays | `sum_card_eq_sum_mult`, `incl_excl`, `corners_of_counts` | formalised, on finite sets |
| Theorem 2 (c), (d): corners of whole shell `n` (`n ≥ 1`, `n = 0`) and of the filled build | `shell_corners_count`, `shell0_corners_count`, `filled_corners_count`; arithmetic `*_corners_assembly` | formalised from stated hypotheses; the hypotheses by hand |
| Proposition 6 (a): every piece of every tetrahedron has Dehn invariant zero | `piece_dehn_zero` | formalised |
| Proposition 6 (d): equal cuts at `c` give `(1 − 3c) D(T)`, zero only at a third | `equal_cut_dehn`, `equal_cut_zero_iff` | formalised |
| Proposition 5, J12: two regular tetrahedra on a face, `D = 2 D(T) ≠ 0`, every similar copy | `bip_eq_union`, `dehnSet_bip`, `dehnSet_bip_ne_zero`, `bip_copy_ne_zero` | formalised |
| Proposition 5, tetrahedron, octahedron, icosahedron | `tetra_ne_zero`, `oct_ne_zero`, `ico_ne_zero` | formalised (Dehn Canon) |
| Proposition 5, J51: the solid bounded by its 14 face planes is a convex polytope; `D = (3/2) D(octahedron) = −3 D(T) ≠ 0`, every similar copy | `isPoly_J51`, `dehnSet_J51`, `dehnSet_J51_tetra`, `dehnSet_J51_ne_zero`, `J51_copy_ne_zero` | formalised |
| Proposition 5, J13: the solid bounded by its 10 face planes (the icosahedron's five faces round a corner and their mirror images) is a convex polytope; `D = 4 ⊗ (5 arccos((4√5 − 5)/15) + 10 arccos(−√5/3))` (edge 4) `≠ 0`, every similar copy | `isPoly_J13`, `dehnSet_J13`, `dehnSet_J13_ne_zero`, `J13_copy_ne_zero` | formalised (1 Jan 2027) |

The Dehn invariant is the Dehn Canon's `dehnSet`, defined from the set alone; its definitions (`ratPi`, `Angle`,
`DehnSpace`, `sol`, `IsPoly`, `tcone`, `linSpace`, `wedgeSet`, `wedgeAngle`, `theta`, `edgeAngle`, `dehnSet`,
`IsSimilarCopy`) are copied into the Challenge character for character, so the Dehn statements are statements about
sets. The solids are given by their face inequalities (`sol`); J51 with edge √2 by its 14 face planes in Cartesian
coordinates (`j51N`, `j51B`).

**By hand (not formalised).** The hypotheses of the corner theorems: that the corners of a build are the union of
the corner sets of its `F` closed cones, each in one-to-one correspondence with the triples counted in Lean, and
likewise for the closed walls and the rays; the local condition (a corner inside a cone lies in one cone, inside a
wall in two cones and one wall, on a ray other than `O` in as many cones as walls and one ray, `O` in all); and
`2E = 3F`, `F − E + V = 2`. This is the geometry of the cones of a convex solid with `O` inside, which the Lean does
not model. Also that the 14-plane solid of the Challenge is J51 with all edges equal: the library proves it equal to
the right triangular prism with edges √2 together with three half regular octahedra placed on its square faces by
isometries, corners on corners (`TriPrism.J51_eq_faces`, `Plain.J51Set_eq`, `pyrA_corners`–`pyrC_corners`); the
Challenge states only the face planes.

**By exact computation (not formalised).** The Dehn invariants of the snub disphenoid J84 and the gyroelongated square bipyramid J17 (the
obstacle: their coordinate fields, of degree 6 and 4, are outside the Dehn Canon's exact arithmetic in ℚ(√5), and their
angle sums do not reduce to the Dehn Canon's families of angles, so a new proof that `exp(2iS)` is not a root of unity
is needed); the shapes of the pieces (Lemma 3, Proposition 4, Table 1); Theorem 1 (c) for the eight
solids; the first terms of the sequences.

**Library-only bridges.** Kept in the library, not in the Challenge: the Dehn Canon's reading `dehnLocal` of a finite
union of convex polytopes and its union theorem `dehnLocal_iUnion` (paper #113), the bridge `dehnLocal_eq_dehnSet`
used to pass from the union of the four pieces of J51 to the convex solid, the frame form of the piece
(`DehnTable.dehnSet_dicto_heptahedron`), and the plain forms of `Plain` (the doubled face normals of J51, the
reflection of J12 written out).

## Files

- `Challenge.lean`: the definitions and the forty-four statements, every proof `sorry`; Mathlib only.
- `Solution.lean`: the Challenge word for word, with each proof transferred from the library.
- `DeltahedraHeptahedra/`: the library of this paper: `Counts` (the triples), `Assembly` (inclusion and exclusion),
  `PieceDehn` (the piece), `Bipyramid` (J12 and the regular solids), `J51` (J51 as the union of a prism and three half
  octahedra), `J51Hull` (the union is the convex solid bounded by the 14 face planes), `Plain` (the forms of the
  Challenge), `J13` (the pentagonal bipyramid by its 10 face planes; edge data from `../scripts/gen_j13_edges.py`,
  bound certificates from `../scripts/gen_j13_bound.py`), `Marks` (library only: Proposition 4 (ii), (iii) on the face lists
  of J84, J51, J17).
- `DehnCanon/`: DICTO's Dehn Canon (DICTOR-Master/dehn-canon-lean, PALOMAR-2026-11-20-000003; `Dehn10Edges`,
  `Dehn11Union` from its public commit 5839a82); `DehnTable/`: DICTO's Dehn table modules; `DictoHeptahedra/`: the
  Lean of paper #126 (DICTOR-Master/heptahedra-carbon-cages-lean, commit 91f9b8f), its Dehn Canon imports renamed.
- `comparator.json`, `SolutionAxioms.lean` (with `solution-axioms.log`), `Axioms.lean` (79 library theorems,
  `axioms.log`), `entry-check.sh` (`entry-check.log`), `controls.sh` (`controls.log`), `check.sh`
  (`check-part1.log` to `check-part3.log`).

Toolchain `leanprover/lean4:v4.35.0-rc2`, Mathlib `v4.35.0-rc2`. All forty-four theorems depend only on `propext`,
`Classical.choice` and `Quot.sound`. Neither `sorry` nor `native_decide` is used, and no axiom is declared.
`entry-check.sh` checks that Challenge and Solution agree apart from proofs, and four altered copies (a changed count, a
changed face of J51, a proof replaced by `sorry`, a changed statement) are each caught. Not yet done: a run of
`lake comparator` with Lean's kernel, NanoDa and con-ron, and the final review before submission.

## How it was made

DICTO posed the paper and directed the formalisation. The Lean code was written with Claude (Anthropic), as declared
in formalization.yaml.

## Sources

- M. Dehn, Ueber den Rauminhalt, Math. Ann. 55 (1901) 465–478. Cited only.
- B. Jessen, The algebra of polyhedra and the Dehn–Sydler theorem, Math. Scand. 22 (1968) 241–256. Cited only (the
  tensor form of the invariant).
- N. W. Johnson, Convex polyhedra with regular faces, Canad. J. Math. 18 (1966) 169–200. Cited only (the names J12,
  J51 and the rest).
- H. E. Debrunner, Über Zerlegungsgleichheit von Pflasterpolyedern mit Würfeln, Arch. Math. 35 (1980) 583–587. Cited
  only (a polyhedron that tiles space has Dehn invariant zero; not formalised here).
- DICTO, The DICTO Heptahedra: Every Tetrahedron Cut at Three Corners by a Third Fills Space (#126), DICTO DOI:
  10.5281/zenodo.24698637. The pieces; its Lean is vendored.
- DICTO, The Dehn Canon: Hilbert's Third Problem, Machine-Checked (#113), DICTO DOI: 10.5281/zenodo.24383552; Palomar
  entry PALOMAR-2026-11-20-000003. The definitions of the Dehn invariant and the union theorem.
