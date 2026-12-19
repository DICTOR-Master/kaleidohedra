# The White Queen and the Red Queen: Palomar submission block (20 Dec 2026)

Status (delete at submission): OFFICIAL GATE PASSED 20 Dec 2026 on commit 30965e7, whose Lean files are identical to the submitted commit fbc3de0 (that commit changes README.md and CLAIMS.md only) (PalomarSubmission workflow, mode full, caged to the default runner, 16 cores / 28 GiB): status pass, stage complete; con-ron accepted 28,156 declarations (--verified), NanoDa accepted; 1 h 45 min (budget 5 h 30); peak 8.57 GiB. Challenge.lean 197 lines, 9,482 bytes (under the 300-line / 32 KiB review surface). Axioms of all 13 compared theorems propext, Classical.choice, Quot.sound. READY: DICTO submits as a new submission, Palomar ID blank.
palomar_check.py must print OK on the final block + repository.

```
Repository: https://github.com/DICTOR-Master/white-red-queens-lean
Commit (full hash): fbc3de0f2e582b81674520379d1ca75acf0cbb30
Branch: main
Comparator configuration path: comparator.json
Palomar ID: (blank)
Relationship: I am a responsible author/maintainer of the formalisation.

Title: The White Queen and the Red Queen: the 120-cell built from the cells of the 600-cell, with its edges, faces, cells and layers counted

Paper: DICTO, "The Red Queen 120-cell: Aristotle's five pyramids as the cores of the regular four-dimensional solids", paper #65, Section 2, DICTO DOI: 10.5281/zenodo.23716140. Background: DICTO, "The White Queen 600-cell: an Exact Atlas of the Slices and Shadows of the 600-cell, and its Fifteen Cleo Shells", DICTO DOI: 10.5281/zenodo.23690856. Licence CC BY-SA 4.0.

Abstract (project.description in formalization.yaml): The White Queen is the regular 600-cell, given by its 120 corners on the unit sphere in the standard coordinates; her cells are the sets of four corners pairwise at her edge 1/phi. The Red Queen is the set of the centres of those cells. From these readable definitions: the White Queen has 120 corners at least 1/phi apart and exactly 600 cells; the Red Queen has 600 corners at least 1/4 apart and 1200 edges of length 1/4; her faces are 720 regular pentagons of side 1/4, each in exactly two of her cells; her cells are 120 regular dodecahedra of edge 1/4, each centred on the ray to a corner of the White Queen. Along the corner (1, 0, 0, 0) the Red Queen stands in fifteen layers 20, 20, 30, 60, 60, 60, 20, 60, 20, 60, 60, 60, 30, 20, 20 and the White Queen in nine layers 1, 12, 20, 12, 30, 12, 20, 12, 1. The construction of the 120-cell as the polar of the 600-cell is classical; the entry formalizes DICTO's White Queen and Red Queen.

Theorem names (13, namespace Queens): as comparator.json (whiteQueen_card, whiteQueen_dist_ge, whiteCells_card, redQueen_card, redQueen_dist_ge, redQueen_edges, redFaces_card, redFace_pentagon, redFace_two_cells, redCells_card, redCell_dodecahedron, redQueen_layers, whiteQueen_layers). CLAIMS.md maps every claim to the theorems that prove it, and lists what is not formalised.

Main statements (two of 13, verbatim from Challenge.lean):
theorem whiteCells_card : whiteCells.card = 600
theorem redQueen_layers : corner0 ∈ whiteQueen ∧ ∃ h : Fin 15 → ℝ, StrictAnti h ∧ (∀ x ∈ redQueen, ∃ i, inner4 x corner0 = h i) ∧ ∀ i, (redQueen.filter fun x => inner4 x corner0 = h i).card = ![20, 20, 30, 60, 60, 60, 20, 60, 20, 60, 60, 60, 30, 20, 20] i
with whiteCells := (whiteQueen.powersetCard 4).filter (four corners pairwise at squared distance (1/φ)^2) and redQueen := whiteCells.image centroid.

Axioms: propext, Classical.choice, Quot.sound only (13 of 13 compared theorems). No sorry outside Challenge.lean; no native_decide. Challenge.lean (197 lines, 9,482 bytes): its definitions block is a verbatim copy of Queens/Statement.lean.

Comment / notes for the reviewer: Scope: Section 2 of DICTO's Red Queen paper, from the coordinates of the White Queen (8 + 16 + 96 points; the 96 are the even orderings, with every sign change, of (phi/2, 1/2, 1/(2 phi), 0)). The faces and cells of the Red Queen are defined by the construction (the centres of the cells round an edge, resp. a corner, of the White Queen); that they are exactly the faces of the convex hull is not formalised. Regularity is by distances: a pentagon has sides 1/4 and diagonals phi/4 in cyclic order; a cell is the image of the standard dodecahedron (sign changes of (1,1,1) and even orderings of (0, 1/phi, phi)) under a map scaling every distance by phi/8. The proofs reduce the real statements to exact lists over Z[phi] (DICTO's records 079 and 040) checked by kernel evaluation (decide +kernel), with a new check that every four corners pairwise at edge distance lie in one listed cell. The record's coordinates are the mirror image (odd orderings) of the standard convention; the bridge composes with the swap of the last two coordinates, which fixes the corner (1, 0, 0, 0). Controls: proved in Queens/Controls.lean, an odd ordering is not a corner; the least distances 1/phi and 1/4 are attained; a cell's centre is not the corner itself; and copies of Solution.lean with 600 -> 601 cells, 1200 -> 1201 edges, side 1/4 -> 1/5, two cells -> three, factor phi/8 -> phi/7, or two layers swapped (both layer theorems) are rejected. Checks: Lean 4 v4.35.0-rc2 with Mathlib; lake build; comparator with the three kernels (Lean, NanoDa, con-ron); every heavy kernel check is split into one-row declarations. The statements and proofs were written with an AI agent (Claude Code, Opus); no independent human line-by-line audit; the paper has not had human peer review.
```
