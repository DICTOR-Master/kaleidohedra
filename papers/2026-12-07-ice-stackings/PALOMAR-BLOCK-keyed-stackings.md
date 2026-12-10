# Keyed stackings Lean entry (#133, #131): Palomar submission block (11 Dec 2026)

Status: ready, NOT pushed, NOT submitted. Commit 42bb1b1 on branch fable-wording of the local clone: a fast-forward of the
public main 5169fd6; the same tree as the gated commit (gate ks-gate4 FINAL ok, two Fable passes applied). Palomar check OK.
Submit as a NEW submission; Existing Palomar ID blank.

```
Repository: https://github.com/DICTOR-Master/dicto-keyed-stackings-lean
Commit (full hash): 42bb1b125a35feaa97d9859dd7f8f7c3bd242209
Branch: main
Comparator configuration path: comparator.json
Relationship: I am a responsible author/maintainer of the formalisation.

Title: Keyed cells force the stackings: ice and the close-packed metals

Papers: DICTO, "A Key for the Close-Packed Stackings", paper #133 (counts of Theorem 2; Theorem 6), DICTO DOI: 10.5281/zenodo.24973586; DICTO, "Four Cells Build Every Ice Stacking", paper #131, Version 2 (Section 5, Proposition 6, Theorem 7), DICTO DOI: 10.5281/zenodo.24962888.

Abstract (project.description in formalization.yaml):
The keyed cells of DICTO's papers #133 (rhombic and trapezo-rhombic dodecahedra, close-packed metals) and #131 (four oxygen cells, ice) are given by exact coordinates and marks. Proved in Lean: a motion of space carries one face onto another corner for corner exactly when it equals one of the motions listed by placementsBoth (census, with the copy on either side of the face); of these, the placements with the copy beyond the face number 1368 for the metal cells (936 tilting the layers) and 3696 for the ice cells, with the counts the key admits (432, none tilted; 1464); in any face-to-face packing by copies of the cells in which the key fits wherever a face lies on a face corner for corner, every face is covered by a copy placed by an admitted placement; and every such nonempty packing (in particular every keyed face-to-face tiling of space) is, up to one isometry, the cell complex of a stacking: every copy is the cell of a site, of the cell type of its layer letters, and every site's cell is exactly one copy. For ice this includes that 24 of the 48 placements the key admits on bare hexagons fail a triangle-overlap test and so cannot occur in a packing.

Theorem names (28, namespace KeyedStackings):
KeyedStackings.cells_corners_on_faces
KeyedStackings.metal_census
KeyedStackings.metal_counts_rd_rd
KeyedStackings.metal_counts_rd_trd
KeyedStackings.metal_counts_trd_rd
KeyedStackings.metal_counts_trd_trd
KeyedStackings.metal_contact
KeyedStackings.metal_tiling_is_stacking
KeyedStackings.ice_census
KeyedStackings.ice_counts_cc_cc
KeyedStackings.ice_counts_cc_hh
KeyedStackings.ice_counts_cc_hc
KeyedStackings.ice_counts_cc_ch
KeyedStackings.ice_counts_hh_cc
KeyedStackings.ice_counts_hh_hh
KeyedStackings.ice_counts_hh_hc
KeyedStackings.ice_counts_hh_ch
KeyedStackings.ice_counts_hc_cc
KeyedStackings.ice_counts_hc_hh
KeyedStackings.ice_counts_hc_hc
KeyedStackings.ice_counts_hc_ch
KeyedStackings.ice_counts_ch_cc
KeyedStackings.ice_counts_ch_hh
KeyedStackings.ice_counts_ch_hc
KeyedStackings.ice_counts_ch_ch
KeyedStackings.ice_eclipsed
KeyedStackings.ice_contact
KeyedStackings.ice_tiling_is_stacking

Main statement (verbatim from Challenge.lean):
theorem ice_tiling_is_stacking {ι : Type*} (τ : ι → Cell) (M : ι → Motion) (hτ : ∀ i, τ i ∈ iceCells)
    (hP : KeyedPacking τ M) (i0 : ι) :
    ∃ (Φ : Motion) (a : ℤ → ZMod 3), IsStacking a ∧
      (∀ i, ∃ j m n up, M i '' (τ i).set = Φ '' localCell (iceSites a) (25 / 24) (iceSite a j m n up).toE ∧
        τ i = iceCellOf (letter a j, letter a (if up then j + 1 else j - 1))) ∧
      ∀ j m n up, ∃! i, M i '' (τ i).set = Φ '' localCell (iceSites a) (25 / 24) (iceSite a j m n up).toE
(metal_tiling_is_stacking is the same for the close-packed cells rd, trd with local cells at squared distance 1.)

Axioms: propext, Classical.choice, Quot.sound only (28 of 28 compared theorems). No sorry outside Challenge.lean, no native_decide (finite checks by decide +kernel). The definitions block of Challenge.lean is a verbatim copy of KeyedStackings/Statement.lean, checked by scripts/compare_statements.py.

Comment / notes for the reviewer:
Formalises the census counts of Theorem 2 and Theorem 6 of #133 and Proposition 6 and Theorem 7 of #131 Version 2 (correspondence table in README.md). The cells are given by exact data (bisector half-spaces and their faces' corners, marks and classes); that they are the Voronoi cells of the stackings is the papers' input, and the conclusions use the local cell against the sites within squared distance 1 (metals) or 25/24 (ice). Motions are the Euclidean isometries written in the frame (x0, √3 x1, √(2/3) x2), reflections included, so copies may be mirror images and Φ may be improper. The main theorems are stated for nonempty keyed face-to-face packings (disjoint interiors, every face of every copy a face of another copy corner for corner, the key fitting there); covering of space is not assumed. The census theorems characterise the motions listed by placementsBoth f g (copies on either side of the face); the counts are lengths of the far-side lists allPlacements and allAdmitted. For ice, 24 of the 48 placements the key admits on bare hexagons fail the overlap test (excluded is true) and so cannot occur in a keyed packing; that they occur in no stacking is the papers' computation, not a theorem here. Only the direction "keyed packing implies stacking" is formalised; that every stacking occurs is not.
Toolchain leanprover/lean4:v4.35.0-rc2, Mathlib v4.35.0-rc2. Challenge.lean 847 lines (47,154 bytes); Palomar's source rules pass. Checked on a fresh clone with exactly this tree (git tree 56894d58dc294286), 6 cores, Mathlib from its prebuilt cache: build of the entry 180 s (largest process 7.1 GB, cgroup peak 24.3 GB), comparator 1055 s (con-ron, NanoDa and the Lean kernel accept; largest process 0.8 GB). Seven changed statements are rejected by the comparator (a stacking letter flipped in the metal theorem; the admitted-tilted metal count 0 changed to 1; the ice letters swapped; an ice count 480 changed to 481; the definition farSide weakened; a cell corner moved off its plane; the eclipsed count 24 changed to 23). Five Lean files that must fail do fail (NegCountIce, NegEclipsedNone, NegIceLetters, NegKeylessTilted, NegMetalLetter; checked on this commit, kept outside the repository). The statements and proofs were written with an AI agent (Claude Code, Opus); no independent human line-by-line audit; the papers have not had human peer review.
```
