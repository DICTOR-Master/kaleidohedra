# Lean note: The DICTO Heptahedra of the Deltahedra (31 December 2026)

Lake project (Lean 4 / Mathlib, toolchain v4.35.0-rc2). Build module by module: `lake build DeltahedraHeptahedra.Assembly`
`DeltahedraHeptahedra.PieceDehn` `DeltahedraHeptahedra.Bipyramid` `DeltahedraHeptahedra.J51` `DeltahedraHeptahedra.J51Hull`
`DeltahedraHeptahedra.Plain` `Challenge` `Solution` (`step.sh` builds the vendored modules one at a time);
axioms: `lake env lean Axioms.lean` (axioms.log: 79 library theorems, `propext`, `Classical.choice`, `Quot.sound` only; no
`sorry`, no axiom declared); controls: `controls.sh` (controls.log, c1-c13) and `check.sh` (check-part1..3.log, 29 Dec).
Palomar entry layout (31 Dec, draft, not submitted): `Challenge.lean` (44 statements since 1 Jan 2027, Mathlib only, the Dehn Canon's
definitions of `dehnSet` copied), `Solution.lean`, `comparator.json`, `SolutionAxioms.lean` (solution-axioms.log: 44 of 44
standard), `entry-check.sh` (entry-check.log: Challenge = Solution apart from proofs; controls e1-e4), `README.md`,
`formalization.yaml`. Not yet run: `lake comparator` (the project shares a Mathlib build through a link, which the
comparator's sandbox refuses), the final review.

| Paper claim | Lean name | Status |
|---|---|---|
| Thm 2 (a) pieces of whole shell n: F(n+1)², f(n+1)² per shape | `DeltaHepta.shell_pieces_count` | formalised |
| Thm 2 (b) pieces of the filled build: F(n+1)(n+2)(2n+3)/6 (ℚ) | `DeltaHepta.filled_pieces_count` | formalised |
| cone, wall, ray counts c, w, r (filled build; whole shell) | `HeptaPyr.corners_formula`, `card_wall1..3`, `card_ray1..3`, `card_shellCorners`, `card_wallS1..3`, `card_rayS1..3` | formalised (triples of the frame) |
| inclusion-exclusion F c − E w + V r − [O corner], F − E + V = 2 | `sum_card_eq_sum_mult`, `incl_excl`, `corners_of_counts` | formalised on finite sets; cover and local condition are hypotheses |
| Thm 2 (c) corners of whole shell n (n ≥ 1; n = 0) | `shell_corners_count`, `shell0_corners_count` | formalised from the hypotheses; hypotheses by hand |
| Thm 2 (d) corners of the filled build | `filled_corners_count` | formalised from the hypotheses; hypotheses by hand |
| arithmetic of the assembly, F = 2k | `filled_corners_assembly`, `shell_corners_assembly`, `shell0_corners_assembly` | formalised |
| Prop 6 (a) every piece of every tetrahedron: Dehn invariant 0 | `DeltaHepta.piece_dehn_zero`, `DehnTable.dehnSet_dicto_heptahedron` | formalised |
| Prop 6 (d) equal cuts: (1 − 3c) D(T); zero only at 1/3 | `equal_cut_dehn`, `equal_cut_zero_iff` | formalised |
| Prop 5, J12: two regular tetrahedra on a face; D = 2 D(T) ≠ 0 | `Bipyramid.bip_eq_union`, `dehnSet_bip`, `dehnSet_bip_ne_zero`, `bip_copy_ne_zero` | formalised |
| Prop 5, tetrahedron, octahedron, icosahedron | `Bipyramid.tetra_ne_zero`, `oct_ne_zero`, `ico_ne_zero` | formalised (Dehn Canon) |
| Prop 5, J51: the prism with equal edges has D = 0 (half a parallelepiped cut through its centre); J51 = prism + three half-octahedra with disjoint interiors; D(J51) = (3/2) D(octahedron) = −3 D(regular tetrahedron of the same edge) ≠ 0, every size and position | `TriPrism.dehnSet_prism`, `dehnSet_H`, `pyrA_corners`..`pyrC_corners`, `piece_disj`, `dehnLocal_J51`, `dehnLocal_J51_tetra`, `dehnLocal_J51_ne_zero`, `J51_copy_ne_zero` | formalised (invariant of the union, `dehnLocal`, Dehn Canon paper #113's union theorem) |
| Prop 5, J51 is the convex solid bounded by its 14 face planes; D(J51) as `dehnSet` of that convex polytope | `TriPrism.Qc_other`, `mem_J51H`, `J51H_sub`, `J51_eq_faces`, `isPoly_J51`, `convex_J51`, `dehnSet_J51`, `dehnSet_J51_tetra`, `dehnSet_J51_ne_zero`, `dehnSet_J51_copy_ne_zero`; plain forms `Plain.J51Set_eq` and the rest | formalised (bridge `dehnLocal_eq_dehnSet` of the Dehn Canon, module `Dehn11Union`) |
| Prop 5, J13 (1 Jan 2027): the solid of its 10 face planes (icosahedron cap + mirror image, edge 4), IsEdgeData, D = 40 ⊗ (ε − γ) = 4 ⊗ (5 arccos((4√5−5)/15) + 10 arccos(−√5/3)), ε − γ = 2π − 2α − 3β ∉ πℚ; Challenge `isPoly_J13`, `dehnSet_J13`, `dehnSet_J13_ne_zero`, `J13_copy_ne_zero` | `J13.j13_isEdgeData`, `arccos_girdle`, `dehnSet_J13`, `dehnSet_J13_table`, `wordEps_sub_wordGamma_not_ratPi`, `dehnSet_J13_ne_zero`, `J13_copy_ne_zero` | formalised |
| Prop 5, J84, J17 | none | by hand / exact computer algebra; obstacle: coordinate fields ℚ(√q) (degree 6), ℚ(2^(1/4)) (degree 4) outside the ℚ(√5) certificate generator; angle sums not in the Dehn Canon's families, a new non-root-of-unity proof needed |
| Prop 4 (ii), (iii) for J84, J51, J17, on the study's face lists | `Marks.j84_no_odd_marking` .. `j17_no_odd_marking`, `j84_no_three_marking` .. `j17_no_three_marking` | formalised (library only); face lists = solids, Lemma 3 (a), case (i) by hand |
| Lemma 3, Prop 4 (i) and assembly, Table 1, Thm 1 (c) | none | by hand / exact computer algebra |

By hand: the corners of a build are the union of the F closed cones' corner sets, each in bijection with the Lean triples,
walls and rays likewise; local condition (inside a cone: 1 cone; inside a wall: 2 cones, 1 wall; on a ray other than O: as
many cones as walls, 1 ray; O in all); 2E = 3F and F − E + V = 2.

Vendored, with credit: `DictoHeptahedra/` = #126's Lean (DICTOR-Master/heptahedra-carbon-cages-lean, commit 91f9b8f; Halves,
Corollary, Tiling, Stars, DehnCut; only the imports `DictoHeptahedra.Canon.*` renamed to `DehnCanon.*`); `DehnCanon/` = the
Dehn Canon (DICTOR-Master/dehn-canon-lean, PALOMAR-2026-11-20-000003); `DehnTable/` = DICTO's Dehn table modules (Bridges,
Periodic, Heptahedra). `DehnCanon/Dehn10Edges.lean`, `Dehn11Union.lean` from the public Dehn Canon (commit 5839a82). `DeltahedraHeptahedra/Counts.lean` = the study file DeltahedraCounts.lean of 29 Dec (comments reworded,
#print lines moved to Axioms.lean). With Claude (Anthropic).

- 31 Dec 2026: local comparator run (real package folders) on the entry at k-research 3646e3354: "Your solution is okay"; Lean kernel, NanoDa and con-ron accept. Official Palomar gate waits for a public repository.
- 1 Jan 2027: J13 (module J13, 4 Challenge statements added: 44) and Marks; lake build J13, Marks, Challenge, Solution; axioms.log 79 of 79 standard, solution-axioms.log 44 of 44; entry check: Challenge = Solution, counts, scan, axioms, e4 ok (e1–e3 not re-run, statements unchanged); the comparator not re-run.
