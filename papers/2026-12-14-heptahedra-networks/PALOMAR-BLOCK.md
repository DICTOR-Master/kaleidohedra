# #136 Lean entry: Palomar submission block (14 Dec 2026)

Status (delete at submission): paper #136 Version 1 published 14 Dec (10.5281/zenodo.25179193; its meta line cites 06ada86). Submission commit 713392f: the same Lean files as e369a1d and 06ada86, only the abstract in formalization.yaml brought to the full scope. Full comparator on e369a1d (job heptanet-props, 14 Dec): "Your solution is okay!", the con-ron, NanoDa and Lean kernels accept; negative controls rejected (a seam claimed at the rhombic dodecahedron, s = 2; the half-cube with its cutting plane at x + y + z <= 2). Before submission: repository CI green on 713392f.
SUBMITTED by DICTO 14 Dec 2026; Palomar VERIFICATION SUCCESS 14 Dec (editorial steps follow) (Palomar id to record when assigned). OFFICIAL GATE PASSED (14 Dec 2026, DICTO's rule: Palomar's own submission workflow, PalomarSubmission at its current pinned release, mode full, run on our machine caged to Palomar's default runner, 16 cores / 28 GiB): status pass, stage complete; con-ron (--jobs=2) accepted 34146 declarations, NanoDa accepted; 354 s; peak 8.14 GiB; Palomar gate step passed (control with a failed step refused). Warning only: Challenge above the preferred 32 KiB / 300-line review surface (365 lines; allowed, limit 1,000). READY: DICTO submits.
palomar_check.py must print OK on the final block + repository.

```
Repository: https://github.com/DICTOR-Master/dicto-heptahedra-networks-lean
Commit (full hash): 713392fee9824263ee527b03695cc117b6b6d8fa
Branch: main
Comparator configuration path: comparator.json
Relationship: I am a responsible author/maintainer of the formalisation.

Title: The DICTO Heptahedra networks: seams of the Platonic parents, two twin lattices (jitterbug; cube to rhombic dodecahedron), families as boxes, the six-dimensional lift

Paper: DICTO, "The DICTO Heptahedra Networks: One Twin Lattice, the Shadow of a Lattice in Six Dimensions. Cuboctahedral and Icosahedral: Seams, Shells and Families", paper #136, Version 1, 14 December 2026, Theorems 1, 2, 2b, 3, 5, Propositions 1, 2, 4, the count in Proposition 3, the construction and convexity in Theorem 4, DICTO DOI: 10.5281/zenodo.25179193. Licence CC BY-SA 4.0. The DICTO Heptahedra: paper #126, DICTO DOI: 10.5281/zenodo.24698637.

Abstract (project.description in formalization.yaml): Around a convex parent the DICTO Heptahedra fill the cones over its faces; in the frame of each cone the network is the cut cube grid (the #126 piece is the half-cube; every point of a cone lies in a piece), and a linear map sending a cone's corners to another's carries the grid across. Across every wall of the five Platonic parents and the cuboctahedron, the lattice is shown to continue or to break (a seam) by a whole-number test; along Fuller's jitterbug path from the cuboctahedron (every wall continues) every wall is a seam for every t > 1, the icosahedron included; moving the cube's face centres to (s, 0, 0), every wall is a seam for 1 < s < 2 and every wall continues at the rhombic dodecahedron (s = 2), the parents staying convex. Inside a sector a convex union of at least two pieces is a box of whole cells; no plane of a sector is made of faces of whole pieces; shell s has (s + 1)(s + 2)/2 hexagons per cone. A reshaped pentagonal bipyramid is convex with all fifteen walls continuing, each face a lattice basis. The icosahedron is cut out exactly by the planes of its twenty listed faces; its six corner vectors are independent over the whole numbers and each face lies on three different axes, so the icosahedral network is the image of the cubic lattice in six dimensions. This formalises Theorems 1, 2, 2b, 3 and 5, Propositions 1, 2 and 4, the count in Proposition 3, and the construction and convexity in Theorem 4 of DICTO's paper #136.

Theorem names (68, namespace DictoHeptahedra.Networks): as comparator.json (tetrahedron_same ... ico_faces_on).

Main statements (three of 68, verbatim from Challenge.lean):
theorem jitterbug_square_seam {t : ℝ} (ht : 1 < t) : Seam ![0, 1, t] ![0, -1, t] ![t, 0, 1] ![-t, 0, 1]
theorem cube_rd_edge_seam {s : ℝ} (h1 : 1 < s) (h2 : s < 2) : Seam ![1, 1, 1] ![1, 1, -1] ![s, 0, 0] ![0, s, 0]
theorem piece_is_halfcube : convexHull ℝ (Set.range cutCorner) = {x | ∀ i, halfN i ⬝ᵥ x ≤ halfO i}
with Seam X Y Z Z' := ¬ ∃ i j k : ℤ, Z' = (i : ℝ) • X + (j : ℝ) • Y + (k : ℝ) • Z.

Axioms: propext, Classical.choice, Quot.sound only (68 of 68 compared theorems). No sorry outside Challenge.lean, no native_decide. Challenge.lean (365 lines): its definitions block is a verbatim copy of DictoHeptahedra/Statement.lean, in one module.

Comment / notes for the reviewer: Scope: one wall per kind is proved; the other walls of a kind are images under the parent's symmetry group (paper). The families are stated in the frame of one cone; same_fan and wall_agree carry the grid to any cone. Theorem 4 is formalised for the reshaped pentagonal bipyramid; the bound on corners and the classification of smooth Fano 3-polytopes are cited. Not formalised: the Euler characteristic of the shells (Proposition 3), and the wall counts of the non-Platonic deltahedra (exact computer algebra in the paper's study). Checks: lake build; the comparator with the three kernels accepts all 68 theorems; copies with a seam claimed at the rhombic dodecahedron (s = 2) and with the half-cube's cutting plane at x + y + z <= 2 are rejected. The statements and proofs were written with an AI agent (Claude Code, Opus); no independent human line-by-line audit; the paper has not had human peer review.
```

INTERNAL (14 Dec 2026, evening; not for Palomar notes): automated review "Problems were identified", registration not offered.
Liked: the convex-union classification (Theorem 3). Judged too weak: the seam results (representative walls and two one-parameter
families: no obstruction or classification), and the six-dimensional statements (indexing of six vectors and the icosahedron's
faces/edges: no projection result for the heptahedral cells or their incidences). Their instruction: update the repository and submit
the corrected commit as a NEW submission (Palomar ID left blank), or withdraw to close this one.
