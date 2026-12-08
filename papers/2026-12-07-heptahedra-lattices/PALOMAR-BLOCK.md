# #130 Lean entry: Palomar submission block (8 Dec 2026)

Status: prepared, not submitted. The commit below is the LOCAL commit of the prepared entry
repository (one commit, branch main); confirm it after pushing to the public repository (the hash stays the same if the repository
is pushed as is). The paper's header line still reads "commit LEANCOMMIT, fixed" until the push.

Gate A on this exact commit (job icelat-gateA, 8 Dec 2026, fresh clone, 16 CPUs, 32 GB cgroup): FINAL ok.

```
Repository: https://github.com/DICTOR-Master/dicto-lattice-cells-lean
Commit (full hash): d3d40c7370ba9cd982b59dc4543b2fe3279cf426
Branch: main
Comparator configuration path: comparator.json
Relationship: I am a responsible author/maintainer of the formalisation.

Title: Heptahedra in lattice cells: the counting step of the bound at most half the cell's edges

Paper: DICTO, "DICTO Heptahedra in Every Lattice Cell", paper #130, Version 1, 8 December 2026, Theorem 2 (the counting step of its proof), DICTO DOI: 10.5281/zenodo.24962887 (all versions: 10.5281/zenodo.24962886). Licence CC BY-SA 4.0.

Abstract (project.description in formalization.yaml):
A function constant on the orbits of a free action of a finite group G on a finite set X takes at most |X|/|G| values. With |G| = 4 and 2k pieces this leaves at most k/2 kinds; summed over the face pairs, whose k add up to the number E of edges, at most E/2 kinds. This is the counting step of Theorem 2 of DICTO's paper #130: a lattice's Voronoi cell, coned from its centre, its faces split at their centres and each cone cut as in paper #126, gives at most half as many kinds of heptahedron as the cell has edges. The freeness of the action of {1, R_v, -1, -R_v} on the pieces of a face pair and the constancy of kind on orbits are hypotheses; the geometry is not formalised.

Theorem names (3, namespace DictoLattice):
DictoLattice.kinds_mul_card_le
DictoLattice.pair_bound
DictoLattice.total_bound

Axioms: propext, Classical.choice, Quot.sound only. No sorry outside Challenge.lean, no native_decide, no definitions (the statements use Mathlib only).

Comment / notes for the reviewer:
Formalises the counting step of the proof of Theorem 2 of DICTO, "DICTO Heptahedra in Every Lattice Cell", paper #130, Version 1, 8 December 2026, DICTO DOI: 10.5281/zenodo.24962887. kinds_mul_card_le: for a free action of a finite group G on a finite set X and a map f constant on orbits, (number of values of f) x |G| <= |X| (one representative per value; (value, g) maps injectively to g applied to the representative). pair_bound: with |G| = 4 and |X| = 2k, 2 x (number of kinds) <= k. total_bound: if each face pair i has 2 kinds_i <= k_i and the k_i sum to E, then 2 x (sum of kinds_i) <= E.
Scope, stated plainly: freeness (hfree) and constancy of kind on orbits (hinv) are hypotheses, as are the group order, the number of pieces, the per-pair bounds and the sum of the k (hE). Not formalised: the Voronoi cell, the cones and the cut of paper #126, the centrally symmetric face pairs, that R_v and -1 are isometries fixing the kept corner and act freely on the pair's pieces, that pieces in one orbit are congruent; hence Theorem 2 itself and its values for the five cell types (18, 14, 12, 9, 6). total_bound is the summation step only (Finset.sum_le_sum); kinds_mul_card_le carries the content. Controls.lean (built with the entry, not compared) proves that the statement of kinds_mul_card_le with hfree removed is false (kinds_bound_needs_free), and keeps the study's control neg_without_free.
Toolchain leanprover/lean4:v4.35.0-rc2, Mathlib v4.35.0-rc2. Challenge.lean 54 lines (3,018 bytes); Palomar's source rules pass. Checked on a fresh clone of this commit with 16 cores and a 32 GB memory cap, Mathlib from its prebuilt cache: build of the entry 6 s, comparator 21 s (con-ron accepts, 4,060 declarations; NanoDa and the Lean kernel accept; "Your solution is okay!"), cgroup peak 2.1 GB (largest process 2.9 GB resident). Three changed statements are rejected by the comparator ("theorem statement do not match": group order 4 -> 2 in pair_bound; <= -> < in kinds_mul_card_le; per-pair bound weakened to kinds i <= k i in total_bound). Four expected-fail controls: the original proof fails without hfree, without hinv, for a group of order two, and for the weakened per-pair bound. The statements were written with an AI agent (Claude Code, Opus); no independent human line-by-line audit; the paper has not had human peer review.
```

Gate record (job icelat-gateA, 8 Dec 2026, log on the compute host): metadata passes Palomar's parser; README
submission link ok; sources ok; Palomar source rules FINAL ok (Challenge 54 lines); no native_decide; build 6.3 s;
axioms 3 of 3 standard; comparator 21.4 s, con-ron, NanoDa and the Lean kernel accept; build + comparator 27 s of the
330-min allowance; cgroup peak 2,139 MB; 3 comparator controls rejected; `compare_statements.py` FINAL ok; 4
expected-fail controls fail; clone clean. The GitHub workflow runs once the repository is pushed (not yet run).
