# #131 Lean entry: Palomar submission block (8 Dec 2026, after the referee report)

Status: prepared, not submitted. The commit below is the LOCAL commit of the prepared entry repository (one commit,
branch main); confirm it after pushing to the public repository (the hash stays the same if the repository is pushed as
is). It replaces the earlier local commit 4d32464 (never pushed): the entry now works on the concrete bond graph of
every stacking, as the referee report asked. The paper's header line still reads "commit LEANCOMMIT, fixed" until the
push.

Gate A on this exact commit (jobs icelat-gateA2 and ice-ctl-rerun2, 8 Dec 2026, fresh clone, 16 CPUs, 32 GB cgroup):
all checks pass (details below the block).

```
Repository: https://github.com/DICTOR-Master/dicto-ice-stacking-lean
Commit (full hash): d83aeb7e885bf0244d368a7e24085df4608d0d45
Branch: main
Comparator configuration path: comparator.json
Relationship: I am a responsible author/maintainer of the formalisation.

Title: Ice stackings: on the bond graph of any stacking, the keep-and-swap labellings are exactly the words in h and c

Paper: DICTO, "Four Cells Build Every Ice Stacking", paper #131, Version 1, 8 December 2026, Theorem 4 (keep and swap on the bond graph) and Proposition 4(a) in an abstract form, DICTO DOI: 10.5281/zenodo.24962889 (all versions: 10.5281/zenodo.24962888). Licence CC BY-SA 4.0.

Abstract (project.description in formalization.yaml):
Label every atom of the bond graph of an ice stacking by an ordered pair of letters h/c. On the bond graph of any stacking (sites of the triangular lattice, each upper atom bonded to the three nearest lower sites of the next layer, which lies one position forward or back), the labellings in which the two atoms of every vertical bond share their first letter (keep) and the two atoms of every sideways bond carry swapped pairs (swap) are exactly those given by a word x in h and c: upper atoms of layer i labelled (x i, x (i+1)), lower atoms (x i, x (i-1)); the word is unique. Every word is the letter word of exactly one stacking (positions in ZMod 3) with any two different first positions. Neither rule alone forces a word, and neither property of the graph used (connected layers, a bond down from every lower atom) can be dropped. On an abstract slanted hexagon the key's marks fit, over the twelve matchings, exactly the pairs of cell types (x, y), (y, x). This formalises Theorem 4 of DICTO's paper #131 and an abstract form of its Proposition 4(a).

Theorem names (12, namespace DictoIce):
DictoIce.labelling_is_word
DictoIce.word_is_labelling
DictoIce.bond_cover
DictoIce.bond_connected
DictoIce.keep_swap_iff_word
DictoIce.stacking_of_word
DictoIce.letter_eq_dir_change
DictoIce.keep_alone_not_enough
DictoIce.swap_alone_not_enough
DictoIce.needs_hconn
DictoIce.needs_hcov
DictoIce.key_fits_iff

Main statement (verbatim from Challenge.lean):
theorem keep_swap_iff_word (σ : ℤ → Bool) (τU τL : ℤ → ℤ × ℤ → Bool × Bool) :
    ((∀ i p, (τL i p).1 = (τU i p).1) ∧ (∀ i u l, bond σ i u l → τL (i + 1) l = (τU i u).swap)) ↔
      ∃! x : ℤ → Bool, ∀ i p, τU i p = (x i, x (i + 1)) ∧ τL i p = (x i, x (i - 1))
with
def bond (σ : ℤ → Bool) (i : ℤ) (u l : ℤ × ℤ) : Prop :=
  if σ i then l = u ∨ l = u + (1, 0) ∨ l = u + (0, 1) else l = u ∨ l = u - (1, 0) ∨ l = u - (0, 1)

Axioms: propext, Classical.choice, Quot.sound only (six theorems use propext alone or propext and Quot.sound). No sorry outside Challenge.lean, no native_decide (finite checks by decide). Definitions (8): bond, IsStacking, letter, dir, Mark, marks, fits, matching; the definitions block of Challenge.lean is repeated verbatim in Solution.lean (checked by scripts/compare_statements.py).

Comment / notes for the reviewer:
Formalises Theorem 4 of DICTO, "Four Cells Build Every Ice Stacking", paper #131, Version 1, 8 December 2026, DICTO DOI: 10.5281/zenodo.24962889, on the bond graph of every stacking. Sites are points of the triangular lattice in coordinates Z x Z; sigma i says whether layer i + 1 lies one position forward or back; bond sigma i u l: the upper atom of layer i over u is bonded sideways to the lower atom of layer i + 1 over l, one of its three nearest sites (the paper's Section 5). keep_swap_iff_word: for every sigma, a labelling obeys keep and swap exactly when it is a word labelling, and the word is unique; it rests on the abstract lemma labelling_is_word (any layered bond graph, hypotheses hconn and hcov), its converse word_is_labelling, and bond_cover, bond_connected (the concrete graph satisfies hcov and hconn). stacking_of_word: for every word and every first positions a0 /= a1 in ZMod 3 there is exactly one stacking (consecutive positions different) with letter word x (letter h when the layers below and above are in the same position); letter_eq_dir_change: h exactly when the step direction changes, linking positions to sigma. Proved necessity controls: keep_alone_not_enough, swap_alone_not_enough (on the bond graph), needs_hconn, needs_hcov (neither hypothesis of the abstract lemma can be dropped). key_fits_iff: on an abstract slanted hexagon (corners level, away, away, level, toward, toward; bumps of the own letter away, sockets of the neighbour letter toward), over the twelve matchings (rotations and reflections), types (x, y) and (x', y') fit for some matching exactly when (x', y') = (y, x).
Scope, stated plainly: the bond graph is the combinatorial one of the paper; that it is the bond graph of the real crystal is not derived from coordinates. In key_fits_iff the hexagon's corner order and its twelve matchings are a modelling assumption; the exact cell and hexagon geometry behind Proposition 4 is not formalised. Not formalised: the four oxygen cells (Theorem 1), the similarity with the three-heptahedra solid (Theorem 2), the heptahedron counts (Proposition 5). Open in the paper and not stated: whether every face-to-face assembly of the keyed cells has a layered bond graph (rigidity).
Toolchain leanprover/lean4:v4.35.0-rc2, Mathlib v4.35.0-rc2. Challenge.lean 172 lines (10,250 bytes); Palomar's source rules pass. Checked on a fresh clone of this commit with 16 cores and a 32 GB memory cap, Mathlib from its prebuilt cache: build of the entry 6 s, comparator 26 s (con-ron accepts, 9,099 declarations; NanoDa and the Lean kernel accept; "Your solution is okay!"), cgroup peak 1.5 GB (largest process 2.9 GB resident). Five changed statements are rejected by the comparator: the lower pair of labelling_is_word; the unique word of keep_swap_iff_word weakened to some word; the letter flipped in stacking_of_word; (y, x) replaced by (x, y) in key_fits_iff (all "theorem statement do not match"); and the definition of bond with the site u itself removed ("Const does not match ... DictoIce.bond"). Seven expected-fail controls: the original proofs fail for the changed lower pair, without hcov, without hconn, for the converse with swap replaced by a copy, for bond with two neighbours, for the flipped letter, and for the key with (x, y). The statements and proofs were written with an AI agent (Claude Code, Opus); no independent human line-by-line audit; the paper has not had human peer review.
```

Gate record (8 Dec 2026, logs on the compute host). Job icelat-gateA2 on a fresh clone of d83aeb7: metadata passes
Palomar's parser; README submission link ok; sources ok; Palomar source rules FINAL ok (Challenge 172 lines); no
native_decide; build 6.5 s; axioms 12 of 12 standard; comparator 25.8 s, con-ron (9,099 declarations), NanoDa and the
Lean kernel accept; build + comparator 32 s of the 330-min allowance; cgroup peak 1,544 MB; `compare_statements.py`
FINAL ok (12 theorems, 8 definitions); 7 expected-fail controls fail; clone clean. Four of the five comparator controls
were rejected there; the first control's text matched twice in Challenge.lean and did not run. Job ice-ctl-rerun2 (same
clone, same commit, control text anchored): all five comparator controls rejected, FINAL ok. (Between them,
ice-ctl-rerun also rejected all five but ended FINAL FAIL, because the first run's scratch file `.gate.ax.lean` in the
reused clone failed the Lean source rules; the gate script now removes its scratch files before a controls-only rerun.)
The GitHub workflow runs once the repository is pushed (not yet run).
