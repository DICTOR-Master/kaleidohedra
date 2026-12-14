# #136 Lean entry: Palomar submission block (14 Dec 2026)

Status (delete at submission): NEW submission of the rebuilt entry, commit 05f7403 (101 theorems). palomar_check OK (claims audit included). official gate passed 14 Dec 2026 on a947b1c; abstract then scoped (one to one on rational points), commit 05f7403: OFFICIAL GATE PASSED again on 05f7403 (same Lean; status pass, con-ron + NanoDa accepted) — (PalomarSubmission e54accd, mode full, caged to the default runner, 16 cores / 28 GiB): status pass, stage complete; con-ron accepted 34569 declarations, NanoDa accepted; 409 s; peak 8.49 GiB. Warning only: Challenge above the preferred 32 KiB / 300-line review surface (670 lines, 28 KB; allowed, limit 1,000). READY: DICTO submits as a new submission, Palomar ID blank.
palomar_check.py must print OK on the final block + repository.

```
Repository: https://github.com/DICTOR-Master/dicto-heptahedra-networks-lean
Commit (full hash): 05f7403cb70e0b47b590d6593130bf0d514f0b23
Branch: main
Comparator configuration path: comparator.json
Palomar ID: (blank)
Relationship: I am a responsible author/maintainer of the formalisation.

Title: The DICTO Heptahedra networks: every wall of the Platonic parents decided, both twin movements classified, convex unions classified, the network's points and cells in six dimensions

Paper: DICTO, "The DICTO Heptahedra Networks: One Twin Lattice, the Shadow of a Lattice in Six Dimensions. Cuboctahedral and Icosahedral: Seams, Shells and Families", paper #136, Version 1, 14 December 2026, Theorems 1, 2, 2b, 3, 4 (the equivalence of a tie with one shared lattice, and the reshaped bipyramid), 5, Propositions 1, 2, 4 and the count in Proposition 3. DICTO DOI: 10.5281/zenodo.25179193. Licence CC BY-SA 4.0.

Abstract (project.description in formalization.yaml): Around a convex parent the DICTO Heptahedra fill the cones over its faces; in the frame of each cone the network is the cut cube grid (the #126 piece is the half-cube; every point of a cone lies in a piece), and a linear map sending a cone's corners to another's carries the grid across. Each parent is a closed surface of oriented triangles with one wall per edge, and every wall of the tetrahedron, octahedron, cube, rhombic dodecahedron, cuboctahedron, icosahedron and dodecahedron is decided: the lattice continues, or the wall is a seam both ways (an exact checker over a + b√5, proved sound, run by the kernel); along Fuller's jitterbug path from the cuboctahedron (every wall continues) every wall is a seam for every t > 1, the icosahedron included; moving the cube's face centres to (s, 0, 0), every wall is a seam for 1 < s < 2 and every wall continues at the rhombic dodecahedron (s = 2), the parents staying convex. Inside a sector the convex unions of pieces are exactly the single pieces and the boxes of whole cells; no plane of a sector is made of faces of whole pieces; shell s has (s + 1)(s + 2)/2 hexagons per cone. Across a wall the lattice continues exactly when the two sectors span one lattice, so a parent ties exactly when all its sectors do; a reshaped pentagonal bipyramid is convex with all fifteen walls continuing, each face a lattice basis. The icosahedron is cut out exactly by the planes of its twenty listed faces; its six corner vectors are independent over the whole numbers and each face lies on three different axes, so the icosahedral network is the image of the cubic lattice in six dimensions: every point is the projection of its lift; points of the cones over any two faces meet exactly when their lifts do, so cells meet in the projection of the meeting of their lifts; on points with rational frame coordinates the projection is one to one. This formalises Theorems 1, 2, 2b, 3 and 5, Propositions 1, 2 and 4, the count in Proposition 3, and Theorem 4 (the equivalence and the reshaped bipyramid; the list of smooth Fano polytopes is cited) of DICTO's paper #136.

Theorem names (101, namespace DictoHeptahedra.Networks): as comparator.json. CLAIMS.md maps every claim of the paper to the theorems that prove it, with its kind (classification, impossibility, construction, structure) and what is not formalised.

Main statements (three of 101, verbatim from Challenge.lean):
theorem jitterbug_classify {t : ℝ} (ht : 1 ≤ t) : (∀ w ∈ walls jitTris, Tie (jit t) w) ↔ t = 1
theorem convex_iff {S : Finset (Bool × (Fin 3 → ℤ))} (hS : S.Nonempty) : Convex ℝ (K S) ↔ S.card = 1 ∨ ∃ lo hi : Fin 3 → ℤ, (∀ i, lo i ≤ hi i) ∧ ∀ p : Bool × (Fin 3 → ℤ), p ∈ S ↔ ∀ i, lo i ≤ p.2 i ∧ p.2 i ≤ hi i
theorem cone_incidence {f g : List (Bool × Fin 6)} (hf : f ∈ faces) (hg : g ∈ faces) {u w : Fin 3 → ℝ} (hu : ∀ i, 0 ≤ u i) (hw : ∀ i, 0 ≤ w i) : placeR f u = placeR g w ↔ liftR f u = liftR g w

Axioms: propext, Classical.choice, Quot.sound only (101 of 101 compared theorems). No sorry outside Challenge.lean, no native_decide. Challenge.lean (670 lines, 28 KB): its definitions block is a verbatim copy of DictoHeptahedra/Statement.lean.

Comment / notes for the reviewer: Each parent is given by its corner coordinates and a list of oriented triangles, checked to be a closed surface; its walls are listed from the triangles, one per edge, and every wall is decided: by an exact checker over a + b√5 proved sound once (tetrahedron, octahedron, cube, rhombic dodecahedron, cuboctahedron, icosahedron, dodecahedron) and, for every t > 1 and every 1 < s < 2, by a signed permutation from a representative. Along both movements a tie across every wall and one shared lattice come exactly at one stage (t = 1, s = 2). The convex unions of pieces are classified in both directions. Theorem 4: the equivalence of a tie with one shared lattice is proved for any parent whose sectors are joined through walls; the step to the smooth Fano pattern and the list of smooth Fano 3-polytopes are cited. Theorem 5: real points of the cones over any two of the twenty faces coincide exactly when their lifts to six dimensions do, so cells meet exactly in the projection of the meeting of their lifts. Not formalised: the Euler characteristic of the shells (Proposition 3), the naming of the single lattices as face-centred and body-centred cubic, the wall counts of the non-Platonic deltahedra. Negative controls are refused (listed in README.md). The statements and proofs were written with an AI agent (Claude Code, Opus); written with Claude (Anthropic); no independent human line-by-line audit; the paper has not had human peer review.
```

INTERNAL (14 Dec 2026, evening; not for Palomar notes): automated review "Problems were identified", registration not offered.
Liked: the convex-union classification (Theorem 3). Judged too weak: the seam results (representative walls and two one-parameter
families: no obstruction or classification), and the six-dimensional statements (indexing of six vectors and the icosahedron's
faces/edges: no projection result for the heptahedral cells or their incidences). Their instruction: update the repository and submit
the corrected commit as a NEW submission (Palomar ID left blank), or withdraw to close this one.
