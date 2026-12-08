# #130 Lean companion repository (8 Dec 2026, after the referee report): NOT FOR SUBMISSION

Status: **companion repository of paper #130, not for submission to Palomar** (decision after the referee report,
approved by DICTO 8 Dec 2026). It keeps the Palomar layout and passes the same checks, so the record below says what was
checked. The commit is the LOCAL commit of the prepared repository (one commit, branch main); confirm it after pushing
(the hash stays the same if the repository is pushed as is). It replaces the earlier local commit d3d40c7 (never
pushed). The paper's header line still reads "commit LEANCOMMIT, fixed" until the push.

```
Repository: https://github.com/DICTOR-Master/dicto-lattice-cells-lean
Commit (full hash): 4c34f39632df534fe13ec04bbb457a0e649ba2d0
Branch: main
Role: companion repository of the paper; not a Palomar submission.

Title: Heptahedra in lattice cells: the counting step of the bound at most half the cell's edges

Paper: DICTO, "DICTO Heptahedra in Every Lattice Cell", paper #130, Version 1, 8 December 2026, the counting step of the proof of Theorem 2, DICTO DOI: 10.5281/zenodo.24962887 (all versions: 10.5281/zenodo.24962886). Licence CC BY-SA 4.0.

Abstract (project.description in formalization.yaml):
A function constant on the orbits of a free action of a finite group G on a finite set X takes at most |X|/|G| values (the standard orbit-counting argument). With |G| = 4 and 2k pieces this leaves at most k/2 kinds; for the whole cell, with one kind map on the disjoint union of the face pairs' pieces and the k adding up to the number E of edges, at most E/2 kinds. This is the counting step of Theorem 2 of DICTO's paper #130; only the use of the lemma for Theorem 2 is the paper's. The freeness of the action of {1, R_v, -1, -R_v} on the pieces of a face pair and the constancy of kind on orbits are hypotheses; the geometry is not formalised.

Theorem names (4, namespace DictoLattice):
DictoLattice.kinds_mul_card_le
DictoLattice.pair_bound
DictoLattice.total_bound
DictoLattice.global_bound
Proved controls (Controls.lean, not compared): DictoLattice.kinds_bound_needs_free, DictoLattice.kinds_bound_needs_inv.

Axioms: propext, Classical.choice, Quot.sound only. No sorry outside Challenge.lean, no native_decide, no definitions.

Notes:
Scope: freeness (hfree) and constancy of kind on orbits (hinv) are hypotheses, as are the group orders, the numbers of pieces, the sum of the k (hE) and, in global_bound, that the cell's pieces are the disjoint union of the face pairs' pieces. Not formalised: the Voronoi cell, the cones and the cut of paper #126, the centrally symmetric face pairs, that R_v and -1 act freely on the pair's pieces and that pieces in one orbit are congruent; hence Theorem 2 itself and its values for the five cell types. The counting lemma is standard; no novelty is claimed for it. total_bound is the summation step only.
Toolchain leanprover/lean4:v4.35.0-rc2, Mathlib v4.35.0-rc2. Challenge.lean 68 lines (4,163 bytes). Fresh clone, 16 cores, 32 GB cap, Mathlib from its prebuilt cache: build 7 s, comparator 23 s (con-ron 4,320 declarations, NanoDa and the Lean kernel accept), cgroup peak 2.2 GB. Three changed statements rejected by the comparator (group order 4 -> 2 in pair_bound; <= -> < in kinds_mul_card_le; 2k -> 3k pieces in global_bound); five expected-fail controls fail (no hfree, no hinv, group of order two, weakened per-pair bound, 3k pieces in global_bound). Written with an AI agent (Claude Code, Opus); no independent human line-by-line audit.
```

Gate record (job icelat-gateA2, 8 Dec 2026, fresh clone of 4c34f39, log on the compute host): metadata passes Palomar's
parser; README link ok; sources ok; Palomar source rules FINAL ok (Challenge 68 lines); no native_decide; build 6.7 s;
axioms 4 of 4 standard; comparator 22.6 s, three kernels accept; cgroup peak 2,166 MB; 3 comparator controls rejected;
`compare_statements.py` FINAL ok; 5 expected-fail controls fail; clone clean; GATE-FINAL ok for this repository.
