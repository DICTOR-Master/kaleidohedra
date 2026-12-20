# The Hägg Sum: Palomar submission block (20 Dec 2026)

Status (delete at submission): OFFICIAL GATE PASSED 20 Dec 2026 (PalomarSubmission caa4979, mode full, default profile 16 cores / 28 GiB): status pass, con-ron accepted 21,372 declarations, NanoDa accepted, peak 13.17 GiB, execute 338 s; run on commit 70dbf5a, whose Lean files are identical to the submitted commit 347103e (since then README.md, CLAIMS.md, formalization.yaml, one script comment). Independent once-over (Claude Fable): READY WITH SMALL FIXES, all ten applied. palomar_check OK on 347103e.

```
Repository: https://github.com/DICTOR-Master/diamond-stacking-rules-lean
Commit (full hash): e6d75f958a7e5ddebec5dbb721449dc41d1e7a40
Branch: main
Comparator configuration path: comparator.json
Palomar ID: (blank)
Relationship: I am a responsible author/maintainer of the formalisation.

Title: The Hägg sum rule, the neighbour rule and the cell-contact rule for every stacking of diamond

Paper: DICTO, "The Hägg Sum: A Counting Rule for the Coordination Sequences of the Atoms and Their Cells in Every Stacking of Diamond", Paper #138, DICTO DOI: 10.5281/zenodo.25442871 (Theorems 1 to 4 and the Corollary).

Abstract (project.description in formalization.yaml): A c/h stacking of the tetrahedral (diamond-type) network is given by a sequence of Hägg signs, infinite in both directions; its atoms are explicit points of space, and two atoms are bonded when they are at the least distance, 3, apart. The development proves, for every stacking and every atom: the number of atoms of each layer at bond distance n (the Hägg sum rule), hence the count of an atom as cubic diamond's plus the products of the numbers of + and − signs up and down; when two atoms have equal counts at every distance (if and only if their running Hägg sums have equal absolute values at every prefix length, going up and going down, compared length by length, with the directions exchanged for a lower and an upper atom); which cells of the atoms touch, in the sense that some point is equally far from both atoms and strictly farther from every other (the neighbour rule); and that the atoms of each layer within n steps of the network of touching cells form a hexagon S(p, q), valid for every n from the first arrival on, where two numbers per layer (the first arrival d and the offset κ) give p + q = 2n − κ, and the signed Hägg potential difference between the two layers gives p − q; the number of atoms, T(p+q+1) + pq, uses both (the 3σ law). This formalises Theorems 1 to 4 and the Corollary of DICTO's paper The Hägg Sum (Paper #138).

Theorem names (13): as comparator.json (CellContact.three_sigma_layer; StackingGeometry.dist_sq, three_le_dist, layer_none, layer_first, layer_later, coordination_lower_any, coordination_upper_any, equal_counts_lower_any, equal_counts_upper_any, equal_counts_opposite_any, neighbour_rule, touch_ball_all).

Main statements (two of 13, verbatim from Challenge.lean):
theorem coordination_lower_any (e : ℤ → Bool) {a0 : ℤ × ℤ × ℤ} (ha0 : IsAtom e a0) (h0 : a0.1 % 2 = 0) {b0 : ℤ × ℤ × ℤ} (hb0 : IsAtom cubic b0) (g0 : b0.1 = a0.1) (n : ℕ) : (Shell e a0 n).ncard = (Shell cubic b0 n).ncard + Fu (seen e a0) (n / 2) + Fd (seen e a0) ((n + 1) / 2)
theorem equal_counts_lower_any (e e' : ℤ → Bool) {a0 a0' : ℤ × ℤ × ℤ} (ha0 : IsAtom e a0) (ha0' : IsAtom e' a0') (h0 : a0.1 % 2 = 0) (h0' : a0'.1 % 2 = 0) : (∀ n, (Shell e a0 n).ncard = (Shell e' a0' n).ncard) ↔ (∀ k, (wU (seen e a0) k).natAbs = (wU (seen e' a0') k).natAbs) ∧ (∀ k, (wD (seen e a0) k).natAbs = (wD (seen e' a0') k).natAbs)

Axioms: propext, Classical.choice, Quot.sound only (13 of 13 compared theorems). No sorry outside Challenge.lean; no native_decide. Challenge.lean (293 lines, 16,320 bytes): its definitions are copied unchanged from the library modules (same names, same texts).

Comment / notes for the reviewer: Scope: Theorems 1 to 4 and the Corollary of the paper, for every c/h stacking (any sequence of Hägg signs) and every atom, with the atoms as explicit points of space and bonds as the pairs at the least distance. Theorem 3 (which cells touch) is proved for every stacking: every point of space lies within a bounded distance of an atom, so only atoms in six nearby layers can shape a cell, and the sixteen local cases are settled by exact witness points and Farkas refutations (case files written by scripts/nr_cert.py, checked by norm_num and linarith). CellsTouch is the definition used (some point equally far from both atoms and strictly farther from every other); its equivalence with sharing a two-dimensional face is not proved. Not among the compared statements, but proved in the library modules of the repository: the summed count of Theorem 4, Proposition 5, and Corollary 2 in closed form with the A401417 statements (module HaggOEIS, for the layered network, not imported by Solution.lean). Open, as in Section 5 of the paper: the exact condition, in the letters of the stackings, for two cell-contact sequences to coincide. Credits: the Minkowski-sum mechanism and the hexagon count are Conway and Sloane's (1997, §4); Ryu Keonwoo (Lean proof on GitHub, user aircloud09, 18 December 2026) first proved in Lean the general formula of Corollary 2, and Sai Arun Gunuganti's note on 6H (Zenodo, 14 December 2026) used the height-slicing method; both independent of this work; Ryu's formalisation is listed under related_formalizations. The Lean code was written with Claude (Anthropic), as declared in formalization.yaml.
```
