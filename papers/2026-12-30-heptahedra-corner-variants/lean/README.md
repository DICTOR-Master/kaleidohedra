# DICTO Heptahedra Grown from a Corner (Lean 4 + Mathlib)

Author: DICTO. Draft entry of 31 December 2026, prepared for the Palomar registry; not submitted, no repository yet.

A Lean 4 / Mathlib formalisation of Theorem 1, Corollary 2, the counts, the fifteen sets, Propositions 3, 5 and 6,
Check 4, the search of Section 5 and the body's 8/9 of DICTO's paper *DICTO Heptahedra Grown from a Corner: the
Corner Variants of the Five Platonic Solids* (draft of 30 December 2026; paper number and DICTO DOI to be assigned).

**Known, new, and the question answered.** A DICTO Heptahedron is a tetrahedron `A, X₁, X₂, X₃` with its three outer
corners cut off at a third, the corner `A` kept. In DICTO's paper #126 the tetrahedra run from the centre of a Platonic
solid to its faces, and #126 proves (machine-checked in its Lean for one cone) that the pieces grow without overlap,
that turned pieces fill the windows, and that the filled build of depth `d` contains the solid scaled by `2(d + 1)/3`.
Coning a convex polytope from a vertex over the facets not containing it gives a subdivision (the first step of the
pulling triangulations; De Loera, Rambau and Santos, as stated by Manecke, Sanyal and So and by Winter). The piece of
the regular tetrahedron and its tiling are Conway and Torquato's (2006). The question: does the growth work from any
common apex, in particular from a corner, an edge midpoint or a face centre of a Platonic solid, and which pieces
arise? New here, and machine-checked: growth from any common apex whose cones have disjoint interiors (Theorem 1);
every point of a bounded convex polytope is such an apex for any triangulation of the faces not containing it, under
the hypotheses listed in the table (Corollary 2; the coning in any dimension); the fifteen sets of the five solids from exact face data, with their cone
numbers, piece counts and Check 4; the numbers of kinds of cone (Propositions 3 and 5, the table of Section 4); the
1163 cones of Section 5 in exactly 223 shapes up to similarity apex to apex with mirror images apart and 142 with
mirror images together, exactly one occurring in two solids (the regular cone, Proposition 6); and the body as 8/9 of
the solid.

## The 88 statements (`Challenge.lean`, namespace `DictoCornerVariants`)

| Paper | Lean | |
|---|---|---|
| Step 3 and Corollary 2, the coning: a bounded polytope `{x : ℓ f x ≤ h f}` (no ray from a point stays in it), any point `A` of it, simplices covering each face not containing `A` (any dimension): the simplices from `A` lie in it and cover it; with relative interiors of one face disjoint (`hrel`) and no simplex of a face on another face not containing `A` (`hnot`), their cones have disjoint interiors; a simplex with affinely independent corners gives a cone with independent edges | `tet_subset_poly`, `coning_cover`, `coning_eq_union`, `coning_disjoint`, `cone_indep` | formalised |
| Theorem 1 (a): for cones with independent steps and disjoint interiors, the open parts of two different pieces never meet; every piece has a nonempty open part, inside its cone | `growth_disjoint`, `pieceOpen_nonempty`, `piece_open_scone` | formalised |
| Theorem 1 (b): Step 4 on the closed region `s + t + r ≤ d + 1`; for `p` in the tetrahedron of cone `k` and `0 ≤ μ ≤ 2(d + 1)/3`, `A + μ(p − A)` lies in a piece of cone `k` of whole shell at most `d` | `window_cover_closed`, `growth_cover` | formalised |
| Corollary 2 with the conclusions of Theorem 1 (hypotheses: the polytope bounded, `A` in it, triangles on the faces not containing `A` covering them, relative interiors disjoint, corners affinely independent, each cone spanning the space, each face a facet) | `corollary2` | formalised |
| Theorem 1 (c) and the tables: `(d + 1)(d + 2)/2` moved and `d(d + 1)/2` turned pieces per cone in whole shell `d`; `(d + 1)² N` pieces in whole shell `d`; `N (d + 1)(d + 2)(2d + 3)/6` in the filled build; 30N, 5N, N; the cone numbers and the rows of the tables | `mem_layer`, `card_layer`, `card_tlayer`, `mem_shellSet`, `card_shellSet`, `mem_buildSet`, `card_buildSet`, `card_build3`, `card_build1`, `card_body`, `cone_table`, `shell_table`, `build3_table` | formalised |
| Sections 3 and 4: for the corner, edge-midpoint and face-centre sets of T, C, O, D, I, the conclusions of Corollary 2 and Theorem 1 (`Cor2`: the cones dissect the solid, disjoint interiors, none flat, no overlap of pieces, the cover of the scaled solid), and the cone numbers 1, 12, 4, 45, 15; 2, 16, 6, 50, 18; 3, 20, 7, 55, 19 | `SolidX.corner_set`, `SolidX.edge_set`, `SolidX.face_set`, `SolidX.corner_card`, `SolidX.edge_card`, `SolidX.face_card` (X = T, C, O, D, I) | formalised, for the solids given as data |
| Proposition 3, the table of Section 4, Proposition 5: the numbers of classes of cones under congruence apex to apex, mirror images apart and together; the number is determined; congruent cones (by any affine map) give congruent pieces | `prop3`, `table4`, `prop5`, `classes_unique`, `cutTet_map` | formalised, as classes of cones |
| Check 4 at depth 3 for the fifteen sets: no overlap, the solid scaled by 8/3 covered, 30N pieces | `check4_T_corner`, …, `check4_I_face` (fifteen) | formalised |
| Proposition 6: a distance-keeping map takes the octahedron's cone from a face centre over the opposite face onto the tetrahedron's corner cone, apex to apex, and piece onto piece; both cones regular of edge √2 | `prop6`, `octa_cone_regular`, `octa_face_centre`, `tetra_regular` | formalised, in the coordinates of the proof |
| Section 5: 10, 216, 25, 840, 72 cones (1163); exactly 223 classes up to similarity apex to apex with mirror images apart, 142 together; in both counts exactly one shape occurs in two solids, the regular cone `regCone` (all six squared edges 8), met by the octahedron's face centre | `screen_cones`, `screen_count`, `screen_count_unique`, `shared_apart`, `shared_together`, `no_other_shared`, `reg_OT`, `regCone_regular` | formalised |
| The body is 8/9 of the solid, for every set with the conclusions of Corollary 2, and for the fifteen sets | `body_volume`, `body_fifteen` | formalised |

**Definitions.** All are stated in the Challenge. A piece is indexed by its cone, whether it is moved or turned, and its
lattice vector (`Piece ι := ι × Bool × (ℕ × ℕ × ℕ)`); the moved piece is #126's half `half1` of the parallelepiped on the
steps `aᵢ = (2/3)(Xᵢ − A)`, translated by `Σ nᵢ aᵢ`, the turned piece the half `half2` translated the same way
(`pieceSet`). The interior of a cone is read in coordinates (all cone coordinates positive, `scone`), the open part of a
piece likewise (`pieceOpen`), as in #126's Lean. The five solids are given as data: face normals `N` and heights `H`
in exact ℚ(√5) coordinates (T: (1, 1, 1), (1, −1, −1), (−1, 1, −1), (−1, −1, 1); C: (±1, ±1, ±1); O: ±eᵢ; D: (±1, ±1, ±1)
and the cyclic (0, ±φ, ±1/φ); I: the cyclic (0, ±1, ±φ)), points `Pt` (corners, face centres, one edge midpoint), the
incidence table `Z`, the corners `fv` of each face in cyclic order and the face centres `cf`. The cones of a set are
those over the faces not containing the apex (`Z f a` false): the faces of T, O, I whole (`triX`), the squares and
pentagons of C, D split at their centres into triangles over their edges, #126's split (`fanX`). The table `Z` is
checked by the set theorems themselves: a far face left out would break the cover, and a face through the apex would
give a flat cone; the cones of Section 5 use the same tables, with the centre as a fourth apex over every face. Kinds are classes of
cones under `ACong` (an orthogonal matrix) or `PCong` (a rotation), apex to apex, in some order of the base; shapes of
Section 5 are classes under `SSim` or `PSim` (an orthogonal matrix, or a rotation, times a scale). The body is the union
of the pieces keeping the apex, one per cone (`body`, from #126's `cutTet`).

**By hand (not formalised).** (1) That the interiors in coordinates are the topological interiors, for cones with
independent edges spanning space. (2) The symmetry reduction: the apex is one corner, one edge midpoint at it, one face
centre at it; any other corner, edge or face is the image under a symmetry of the solid, which carries the set onto
the set. (3) The converse step of Proposition 3, pieces to cones: a piece fixes its tetrahedron and its apex (#126,
proof of Corollary 2), so kinds of piece are exactly classes of cones; one direction, congruent cones give congruent
pieces, is `cutTet_map`. The same holds for the shapes of Section 5. (4) The centre's one kind for every solid in
Proposition 5 (#126's symmetry argument). (5) Proposition 6 for coordinates other than those of its proof (any two
regular tetrahedra of one edge are congruent). (6) That the data are the regular solids named, with `Pt 0` a corner and
the other apexes an edge midpoint and a face centre at it: read from the coordinates, not a compared statement; the
compared statements hold for the data as given.

**By computation (not formalised).** None of the paper's results is left to computation alone: every count of the paper
(cone numbers, piece counts, kinds, the 223 and 142 shapes, the one shared shape) is proved in Lean. The paper's scripts
(`kinds_exact.py`, `exact_screens.py`, Check 4 by cells and exact points) remain as an independent computation, not part
of this entry.

## Proof account

The coning (module `Coning`) is the gauge argument: for `x ≠ A` in the polytope, the face maximising
`ℓ f (x − A) / (h f − ℓ f A)` among the faces not containing `A` is where the ray from `A` through `x` leaves it
(`coning_cover`); two cones over simplices of one face meet the face in points of both relative interiors, and over
two different faces the two gauges would each be strictly smaller than the other (`coning_disjoint`); `cone_indep` reads
the face's linear form on a vanishing combination. Theorem 1 (module `Growth`) assembles #126's one-cone lemmas over all
cones: pieces stay in their cone (`half1_shift_cone`, `half2_shift_cone`), inside one cone no two overlap (`disjoint11`,
`disjoint12`, `disjoint22`), the open part of a piece lies in the interior of its cone (`piece_open_scone`), so pieces of
different cones are kept apart by the disjoint cone interiors (`growth_disjoint`); Step 4 on the closed region adds the
case `Σ nᵢ = d + 1` (`corner_case`) to #126's `window_cover`, and the far face is `Σ sᵢ = 3/2`, which gives the scale
`2(d + 1)/3` (`growth_cover`). Corollary 2 (`Corollary2`) combines the coning with Theorem 1; `not_on_two_faces`
derives `hnot` from `hspan` and `hfacet`. The counts (`Counts`) are counts of finite sets of lattice vectors. For the
fifteen sets (`SetData`, `Solid*`), `fan_set` and `tri_set` reduce every hypothesis of Corollary 2 (with `hnot` in place
of `hspan`, `hfacet`: `corollary2'`) to facts checked from the coordinates in ℚ(√5): each listed point on exactly the
face planes the table says and strictly inside the others, `Σ N f = 0`, the neighbour sums, a non-zero determinant at
each edge, the face centres as averages; and to combinatorial facts on the tables checked by `decide`; #126's face
split is a triangulation of the face by the coning lemma inside the face (`local_fan`, `fan_cover`, `fan_disjoint`). The
kinds (`Kinds`, `K*`, `Kinds15`) are certified by an exact orthogonal matrix and an order of the base from every cone to
its class representative, and for every two representatives an invariant that differs (`sinv`, a symmetric function of
the squared edges kept by every congruence; for mirror images `chi`, kept by rotations). Check 4 (`Check4`) follows from
the fifteen sets and the counts. Proposition 6 (`Shared`) writes the map `g` and checks the distances. Section 5
(`Screen`, `Scr*`, `ScreenVals`, `ScreenCount`) certifies for every cone a similarity onto its class representative from
proportional squared edges and the sign of the determinant (`psim_of_pairs`, `ssim_of_pairs`, `det_pos`), and separates
the representatives by scale-free invariants of the squared edges (`kinv`, `jinv`) whose values strictly increase along
the lists; `memA_shared`, `memT_shared` (by `decide`) find the one class meeting two solids. The body (`Body`): the
cones cover the solid and meet in sets of volume zero (`tet_inter_null`), and each piece keeps 8/9 of its tetrahedron
by #126's `volume_cutTet`. The module `Plain` passes between the library's structure `Piece` and the Challenge's triple,
writes `regCone` in coordinates, and states the one shared shape without the list of representatives.

**Library only, not compared.** The certificates and lemmas named in the proof account (among them `fan_set`, `tri_set`,
`local_fan`, `fan_cover`, `fan_disjoint`, `not_on_two_faces`, `corner_case`, the kind and shape certificates,
`body_eq_pieces`: the body is the set of pieces of whole shell 0) are proved in the build and used in the proofs; only
the 88 statements of `Challenge.lean` are compared.

## Files

- `Challenge.lean`: the definitions and the 88 statements, every proof `sorry`; Mathlib only.
- `Solution.lean`: the Challenge word for word, each proof taken from the library (`by exact …`).
- `CornerVariants/`: the library of this paper (modules listed in `LEAN-NOTE.md`; `Plain` for the forms of the
  Challenge). The data modules `Solid*`, `K*`, `Scr*`, `ScreenVals`, `ScreenCount` are written by the scripts in `gen/`
  (exact ℚ(√5) arithmetic); every fact in them is checked by Lean, the scripts only write the certificates.
- `DictoHeptahedra/`: `Halves`, `Corollary`, `Shells`, `Stars` of the Lean of DICTO's paper #126.
- `comparator.json`, `SolutionAxioms.lean` (`solution-axioms.log`), `Axioms.lean` (265 theorems and lemmas of the library,
  `axioms.log`; those of `Plain` are reached through `SolutionAxioms.lean`), `entry-check.sh` (`entry-check.log`), `controls.sh` (`controls.log`), `LEAN-NOTE.md` (each claim of
  the paper, its Lean name and its status).

## Build and check

```text
lake exe cache get
lake build
./entry-check.sh
```

Toolchain `leanprover/lean4:v4.35.0-rc2`, Mathlib `v4.35.0-rc2`. All 88 theorems depend only on `propext`,
`Classical.choice` and `Quot.sound` (`cone_table` on `propext` alone). Neither `sorry` nor `native_decide` is used, and no
axiom is declared. `entry-check.sh` checks that Challenge and Solution agree apart from proofs, that `comparator.json`
lists exactly the Challenge's theorems, and four altered copies (a changed count, the dodecahedron's face centres
swapped, a proof replaced by `sorry`, a changed statement) are each caught. `controls.sh`: 27 changed library statements,
each rejected, and three unchanged copies accepted. Not yet done: a run of `lake comparator` with Lean's kernel, NanoDa
and con-ron.

## Credit

`DictoHeptahedra/Halves.lean`, `Corollary.lean`, `Shells.lean`, `Stars.lean` are the modules of the same names of the
Lean of DICTO's paper #126 (repository DICTOR-Master/heptahedra-carbon-cages-lean, commit 91f9b8f, Palomar entry
PALOMAR-2026-12-04-000069), changed only in their headers (`module`, `public import`, `@[expose] public section` replaced
by plain `import`) and their namespace (`DictoHeptahedraProof` → `DictoHeptahedra`); every definition and proof is
unchanged. They give the one-cone lemmas for any tetrahedron cone, which this entry applies over all cones from any
apex, and `volume_cutTet`. The definitions `pt`, `half1`, `half2`, `latv`, `open1`, `open2`, `cutTet` of the Challenge
are copied from them.

## How it was made

DICTO posed the paper and directed the formalisation. The Lean code was written with Claude (Anthropic), as declared
in formalization.yaml. The paper has not had human peer review; no independent human line-by-line audit of the Lean code
has been made.

## Sources

- DICTO, The DICTO Heptahedra (#126), DICTO DOI: 10.5281/zenodo.24698637. The pieces, the growth from the centre, the
  face split; its Lean is vendored (see Credit).
- J. H. Conway, S. Torquato, Packing, tiling, and covering with tetrahedra, PNAS 103 (2006) 10612–10617, doi:10.1073/pnas.0601389103. Cited
  only (the regular tetrahedron cut at three corners by a third).
- J. A. De Loera, J. Rambau, F. Santos, Triangulations: Structures for Algorithms and Applications, Springer, 2010. Cited
  only, as stated in the next two (coning from a vertex gives a subdivision).
- S. Manecke, R. Sanyal, J. So, S-hypersimplices, pulling triangulations, and monotone paths, arXiv:1812.07491v2 (2019),
  Section 3. Cited only.
- M. Winter, A relation between Mahler volume and flag number for convex polytopes, arXiv:2610.09990 (2026), Section 2.
  Cited only.
- M. Goldberg, On the space-filling heptahedra, Geom. Dedicata 7 (1978) 175–184, doi:10.1007/BF00181630. Cited only
  (class 7-XVI).

## Licence

Apache-2.0 (`LICENSE`). The paper is CC BY-SA 4.0.
