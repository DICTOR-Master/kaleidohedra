# Close-Packed Stackings: Keyed Assemblies Are Exactly the Stackings, in Lean

A Lean 4 / Mathlib formalisation of the **combinatorial core of Theorem 6 of DICTO's paper** *A Key for the
Close-Packed Stackings* (draft of 8 December 2026; the DICTO DOI is added at release), with the link between letter words
and stackings and an abstract form of the paper's dot rule.

Repository: <https://github.com/DICTOR-Master/dicto-metal-stacking-lean>.

**Known, new, and the question answered.** In a close-packed stacking (fcc, hcp and every mixture, a word in the letters
h and c after Jagodzinski) the cell of an atom is the rhombic dodecahedron in a c layer and the trapezo-rhombic
dodecahedron in an h layer (classical). The paper finds the least marks on these two cells that forbid every face-to-face
placement tilting the layers, and proves that with such a key every face-to-face tiling of space by the two cells is a
close-packed stacking, every word occurring. New here: a machine-checked proof of the combinatorial step: **an assembly
in which in-plane neighbours share their position, every layer above is over a different position, and every cell fits
the positions below and above it, is a close-packed stacking with every cell the cell of its layer's letter**; and every
word in h and c is the letter word of exactly one stacking for each choice of two different first positions. Question
answered: do these local conditions admit exactly the stackings? Yes.

Author and maintainer: DICTO. The statements and proofs were written with an AI agent (Claude Code, Opus); see
`formalization.yaml`, section `automation`.

## The result

```lean
def tri (p q : ℤ × ℤ) : Prop :=
  q = p + (1, 0) ∨ q = p + (-1, 0) ∨ q = p + (0, 1) ∨ q = p + (0, -1) ∨ q = p + (1, -1) ∨ q = p + (-1, 1)

theorem assembly_is_stacking (pos : ℤ → ℤ × ℤ → ZMod 3) (τ : ℤ → ℤ × ℤ → Bool)
    (hpos : ∀ i p q, tri p q → pos i p = pos i q)
    (hstep : ∀ i p, pos (i + 1) p ≠ pos i p)
    (htype : ∀ i p, τ i p = decide (pos (i - 1) p = pos (i + 1) p)) :
    ∃ a : ℤ → ZMod 3, IsStacking a ∧ (∀ i p, pos i p = a i) ∧ ∀ i p, τ i p = letter a i

theorem stacking_of_word (x : ℤ → Bool) (a0 a1 : ZMod 3) (h01 : a0 ≠ a1) :
    ∃! a : ℤ → ZMod 3, IsStacking a ∧ a 0 = a0 ∧ a 1 = a1 ∧ ∀ i, letter a i = x i
```

Layers are indexed by `ℤ`; the sites of a layer are the points of the triangular lattice, coordinates `ℤ × ℤ`, with the six
in-plane neighbours (`tri`). `pos i p : ZMod 3` is the position (A, B, C) of the cell at site `p` of layer `i`; `τ i p` its
cell (`true` = h, trapezo-rhombic dodecahedron; `false` = c, rhombic dodecahedron). A stacking is a sequence of positions
with consecutive layers different (`IsStacking`); `letter a i` is h exactly when the layers below and above lie over the
same position.

12 compared theorems (namespace `DictoMetal`):

| Lean | Statement |
|---|---|
| `assembly_is_stacking` | the three local conditions force a close-packed stacking, every cell the cell of its layer's letter |
| `stacking_is_assembly` | every stacking satisfies the three conditions |
| `layers_uniform` | abstract lemma: a labelling constant across a connected adjacency is constant on each layer |
| `tri_connected` | the triangular lattice is connected through in-plane neighbours |
| `keep_iff_word` | a labelling of the sites that agrees across in-plane neighbours is exactly one given by a word (one value per layer), the word unique |
| `next_position` | the letter decides the next position: h repeats the layer below, c takes the third |
| `stacking_of_word` | every word is the letter word of exactly one stacking for each choice of two different first positions |
| `needs_inplane_keep`, `needs_step` | drop `hpos`, or drop `hstep`, and an assembly that is not a stacking exists |
| `no_keep_mixed` | abstract control: without the in-plane condition a layer can mix values |
| `dot_fits_iff`, `dot_kills_half_turn` | on an abstract rhombus the dot admits exactly two of the four matchings, never a matching with its half-turn |

## Correspondence with the paper

| Paper | Lean (`Challenge.lean`) |
|---|---|
| Theorem 6, step (2): in-plane faces join translates; layers complete | `hpos`, `tri_connected`, `layers_uniform`, `keep_iff_word` |
| Theorem 6, step (3): between-layer faces; RD turned, TRD mirrored | `hstep`, `htype`, `next_position` |
| Theorem 6, step (4): the assembly is a stacking; every word occurs | `assembly_is_stacking`, `stacking_is_assembly`, `stacking_of_word` |
| Theorem 6, controls | `needs_inplane_keep`, `needs_step`, `no_keep_mixed` |
| Section 3, the dot rule | `dot_fits_iff`, `dot_kills_half_turn` (abstract rhombus) |

## What is assumed and what is not formalised

The model presupposes the paper's steps (1)-(2): that in a face-to-face tiling by the keyed cells every contact is a real
placement, so that the cells carry one axis, one layer per height and one triangular lattice of sites in each layer.
These, and the geometric facts behind `hpos`, `hstep` and `htype`, are proved in the paper by exact computation (the
placement census, Theorem 2, and the key, Corollary 3 and Theorem 4) and enter here as hypotheses. The dot lemmas work
on an abstract rhombus: the corner order (0 the dotted pole corner, obtuse; 2 the obtuse corner opposite) and the four
matchings that keep obtuse corners on obtuse corners are a modelling assumption. Not formalised: the cells, the census,
the stretched lattice, the linear-map argument, the metal stackings, the heptahedron counts and the Bain path.

## Proof account

`Solution.lean` repeats the definitions block of `Challenge.lean` verbatim, restates each theorem word for word, and
proves it; the proofs are short and need no separate library.

* `tri_connected`: steps along `(±1, 0)` and `(0, ±1)` by integer induction reach every site.
* `layers_uniform`, `keep_iff_word`, `assembly_is_stacking`: induction along the connecting path; the positions of a
  layer are those of its site `0`.
* `next_position`, and the finite facts about `ZMod 3` used by `stacking_of_word`, by `decide`.
* `stacking_of_word`: the positions are built forward and backward from `a0, a1` (h: the position before last; c: the
  third position, `-p - q`) and are unique by the same recursion; the construction is that of the ice entry.
* The controls: one site of layer 0 shifted (`needs_inplane_keep`), all layers over one position (`needs_step`).

## Why it is of interest

* **Local conditions that make whole layers choose together.** Three conditions between neighbouring cells force a
  close-packed stacking, and the controls show that none of the two structural ones can be dropped.
* **Words and stackings, both ways.** Every word in h and c, every start: exactly one stacking.
* **The dot as a finite statement.** The single mark that the paper shows no linear deformation can replace admits exactly
  the matchings of real contacts on an abstract rhombus.

## Literature and sources checked

H. Jagodzinski, Acta Crystallographica 2 (1949) 201–207 (the h/c notation); G. S. Zhdanov, Doklady Akademii Nauk SSSR
48 (1945), and L. S. Ramsdell, American Mineralogist 32 (1947) 64–82 (numerical symbols), as cited in the paper; the
paper's own references for the metal stackings; DICTO's ice entry, <https://github.com/DICTOR-Master/dicto-ice-stacking-lean>,
whose construction of stackings from words is reused. We found no earlier formalisation of close-packed stacking words in
the sources checked; no separate search was made.

## Files

- `Challenge.lean`: the statement surface (definitions and statements, every proof `sorry`), 12 compared theorems;
  read this first.
- `Solution.lean`: the same definitions and statements with proofs.
- `comparator.json`: the 12 compared theorems and the permitted axioms.
- `formalization.yaml`: metadata (v0.4).
- `scripts/`: `check-lean-sources.py`, `verify-comparator.sh`, `validate-formalization.rb` (Palomar template),
  `compare_statements.py` (every Challenge theorem stated word for word in Solution up to its `:= by`, the names those
  of `comparator.json`, and the definitions block of Challenge copied verbatim, in one piece, into Solution).

## Build and check

```text
lake exe cache get
lake build
python3 scripts/check-lean-sources.py
python3 scripts/compare_statements.py Challenge.lean Solution.lean comparator.json
./scripts/verify-comparator.sh
```

Toolchain `leanprover/lean4:v4.35.0-rc2`, Mathlib `v4.35.0-rc2`. `scripts/verify-comparator.sh` runs the toolchain's
`lake comparator` with Lean's kernel and the independent kernels NanoDa and con-ron. Axioms: `propext`,
`Classical.choice`, `Quot.sound` only (several theorems use a subset); no `sorry` outside `Challenge.lean`, no
`native_decide` (the finite checks use `decide`).

Controls. Proved inside the entry: `needs_inplane_keep`, `needs_step`, `no_keep_mixed`. Changed claims fail: copies of
the entry with a statement changed in `Challenge.lean` are rejected by the comparator ("theorem statement do not match"),
and the original proofs do not prove changed statements.

Submission, when the author decides: <https://submit.palomar-registry.org/>.

## Authorship

DICTO: the questions and directions of the paper. The h/c notation is Jagodzinski's. The computations and proofs, the
Lean statements and proofs, and drafting were done with Claude (Anthropic); see `formalization.yaml`, section
`automation`. The paper has not had human peer review; no independent human line-by-line audit of the Lean code has
been made.

## Licence

Apache-2.0 (`LICENSE`). The paper is CC BY-SA 4.0.
