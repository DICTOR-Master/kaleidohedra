# #131 Lean entry: Palomar submission block (8 Dec 2026)

Status: prepared, not submitted. The commit below is the LOCAL commit of the prepared entry
repository (one commit, branch main); confirm it after pushing to the public repository (the hash stays the same if the repository
is pushed as is). The paper's header line still reads "commit LEANCOMMIT, fixed" until the push.

Gate A on this exact commit (job icelat-gateA, 8 Dec 2026, fresh clone, 16 CPUs, 32 GB cgroup): FINAL ok.

```
Repository: https://github.com/DICTOR-Master/dicto-ice-stacking-lean
Commit (full hash): 4d32464d3c99d3cece3ac5465e1df9d62dfa612c
Branch: main
Comparator configuration path: comparator.json
Relationship: I am a responsible author/maintainer of the formalisation.

Title: Ice stackings: the keep-and-swap rule on the bond graph of a stacking gives exactly the words in h and c

Paper: DICTO, "Four Cells Build Every Ice Stacking", paper #131, Version 1, 8 December 2026, Theorem 4 (keep and swap on the bond graph), DICTO DOI: 10.5281/zenodo.24962889 (all versions: 10.5281/zenodo.24962888). Licence CC BY-SA 4.0.

Abstract (project.description in formalization.yaml):
Label every atom of the layered bond graph of an ice stacking by an ordered pair of letters h/c. The labellings in which the two atoms of every vertical bond share their first letter (keep) and the two atoms of every sideways bond carry swapped pairs (swap) are exactly those given by a word x in h and c: upper atoms of layer i labelled (x i, x (i+1)), lower atoms (x i, x (i-1)). The bond graph is a hypothesis: the sideways relation, the connectedness of each layer's upper atoms through shared lower atoms of the next layer, and a sideways bond down from every lower atom. Conversely every word gives such a labelling, and keep alone does not force a word. This formalises the combinatorial core of Theorem 4 of DICTO's paper #131.

Theorem names (3, namespace DictoIce):
DictoIce.labelling_is_word
DictoIce.word_is_labelling
DictoIce.keep_alone_not_enough

Axioms: all three theorems depend on propext only (permitted: propext, Quot.sound, Classical.choice). No sorry outside Challenge.lean, no native_decide, no definitions (the statements use Mathlib only).

Comment / notes for the reviewer:
Formalises the combinatorial core of Theorem 4 of DICTO, "Four Cells Build Every Ice Stacking", paper #131, Version 1, 8 December 2026, DICTO DOI: 10.5281/zenodo.24962889. Layers are indexed by Z and columns by an arbitrary type P; each column of a layer has a lower and an upper atom joined by a vertical bond; S i u l says the upper atom of layer i in column u is bonded sideways to the lower atom of layer i + 1 in column l. labelling_is_word: every labelling obeying keep (hv) and swap (hs) is a word x : Z -> Bool, upper atoms (x i, x (i + 1)), lower atoms (x i, x (i - 1)). word_is_labelling: every word gives a keep-and-swap labelling, for any S. keep_alone_not_enough: keep alone admits a labelling that is not a word (two columns, no sideways bonds).
Scope, stated plainly: the entry presupposes the layered bond graph. The sideways relation S, the connectedness of each layer's upper atoms through shared lower atoms of the next layer (hconn) and a sideways bond down from every lower atom (hcov) are hypotheses; nothing about ice geometry is derived in Lean (the paper shows these properties for the honeycomb nets of ice). Not formalised: the four oxygen cells (Theorem 1), the similarity with the three-heptahedra solid (Theorem 2), the key and its fit to the real contacts (Proposition 4), the heptahedron counts (Proposition 5), that every word is realised by a stacking, and the link from the keyed cells to the labels. Open in the paper and not stated: whether every face-to-face assembly of the keyed cells has a layered bond graph (rigidity).
Toolchain leanprover/lean4:v4.35.0-rc2, Mathlib v4.35.0-rc2. Challenge.lean 62 lines (3,376 bytes); Palomar's source rules pass. Checked on a fresh clone of this commit with 16 cores and a 32 GB memory cap, Mathlib from its prebuilt cache: build of the entry 6 s, comparator 19 s (con-ron accepts, 723 declarations; NanoDa and the Lean kernel accept; "Your solution is okay!"), cgroup peak 1.5 GB (largest process 2.9 GB resident). Three changed statements are rejected by the comparator ("theorem statement do not match": lower pair of labelling_is_word changed to (x i, x (i + 1)); swap replaced by a copy in word_is_labelling; the negation dropped in keep_alone_not_enough). Four expected-fail controls: the original proof fails for the changed lower pair, without hcov, without hconn, and for the converse with swap replaced by a copy. The statements were written with an AI agent (Claude Code, Opus); no independent human line-by-line audit; the paper has not had human peer review.
```

Gate record (job icelat-gateA, 8 Dec 2026, log on the compute host): metadata passes Palomar's parser; README
submission link ok; sources ok; Palomar source rules FINAL ok (Challenge 62 lines); no native_decide; build 6.1 s;
axioms 3 of 3 standard (propext only); comparator 18.7 s, con-ron, NanoDa and the Lean kernel accept; build +
comparator 25 s of the 330-min allowance; cgroup peak 1,487 MB; 3 comparator controls rejected;
`compare_statements.py` FINAL ok; 4 expected-fail controls fail; clone clean. The GitHub workflow runs once the
repository is pushed (not yet run).
