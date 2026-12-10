# #134 Lean entry: Palomar submission block (11 Dec 2026)

Status: ready, NOT pushed, NOT submitted. Commit 8e8c96d on branch comment-wording of the entry (a fast-forward of the public
main); push to main and the submission are DICTO's word. Gate on this exact commit (job gb2-fixgate2, 11 Dec 2026, fresh clone):
FINAL ok (details below the block). Submit as a NEW submission; leave the existing Palomar ID blank.

```
Repository: https://github.com/DICTOR-Master/goldberg-revisited-part2-lean
Commit (full hash): 8e8c96d4533ce54c02da754d2adab48074e98963
Branch: main
Comparator configuration path: comparator.json
Relationship: I am a responsible author/maintainer of the formalisation.

Title: Goldberg's space-filling hexahedra: twenty-six pieces, twenty-five from his 1977 table (one, 6-XX-0, reconstructed) and 6-XXI (1980), fill space, every member of each family

Paper: DICTO, "Goldberg's Space-Fillers Revisited: Knowns and Unknowns. Part II: The Hexahedra", paper #134, Version 1, 9 December 2026, Theorem 1, DICTO DOI: 10.5281/zenodo.24992921 (all versions: 10.5281/zenodo.24992920). Licence CC BY-SA 4.0. Part I: paper #129, DICTO DOI: 10.5281/zenodo.24885696, Palomar PALOMAR-2026-12-06-000062.

Abstract (project.description in formalization.yaml):
Michael Goldberg's table of the known convex space-filling hexahedra (1977) has twenty-eight symbols, most of them families with free parameters, and he added 6-XXI in 1980. Twenty-six distinct pieces, 6-XXI among them, are rebuilt exactly from his constructions (6-XX-0, for which his text gives no construction, is a reconstruction and is marked as such; 6-XX-1 and 6-XX-2 cannot be rebuilt from the text and are not included; the twenty-eighth symbol, 6-XX-0-s, is the same piece as 6-XX: of the twenty-eight, twenty-five are rebuilt, 6-XX-0-s is 6-XX, and 6-XX-1 and 6-XX-2 are not included). For each of the twenty-six, and for every value of its parameters in the stated ranges, the hexahedron, defined as the convex hull of its corners, fills Euclidean 3-space in a strict sense: it is a compact convex body with non-empty interior, and countably many isometric copies cover space, have pairwise disjoint interiors and are locally finite. Routes: exact tiling certificates evaluated in the kernel for one rational member, carried to every member by linear maps that commute with the linear parts of the motions; truncated prisms over any polygon and parallelepipeds; a lattice covering argument with real symbolic data for prisms over centrally symmetric hexagons; a volume route for pieces cut from a space-filler through a symmetry axis (symmetric copies in the sectors of the cutting planes, with enough volume); and a half lemma for pieces cut off by a plane that an involutive symmetry of the parent reverses. The definitions and library of DICTO's Part I entry (paper #129, the pentahedra) are carried over unchanged. This formalises Theorem 1 of DICTO's paper #134.

Theorem names (26, namespace GoldbergRevisited.Hexahedra):
GoldbergRevisited.Hexahedra.goldberg6I_fillsSpace
GoldbergRevisited.Hexahedra.goldberg6II1_fillsSpace
GoldbergRevisited.Hexahedra.goldberg6II0_fillsSpace
GoldbergRevisited.Hexahedra.goldberg6III1_fillsSpace
GoldbergRevisited.Hexahedra.goldberg6III0_fillsSpace
GoldbergRevisited.Hexahedra.goldberg6IV1_fillsSpace
GoldbergRevisited.Hexahedra.goldberg6IV0_fillsSpace
GoldbergRevisited.Hexahedra.goldberg6V1_fillsSpace
GoldbergRevisited.Hexahedra.goldberg6V0_fillsSpace
GoldbergRevisited.Hexahedra.goldberg6VI_fillsSpace
GoldbergRevisited.Hexahedra.goldberg6VII_fillsSpace
GoldbergRevisited.Hexahedra.goldberg6VIII_fillsSpace
GoldbergRevisited.Hexahedra.goldberg6IX_fillsSpace
GoldbergRevisited.Hexahedra.goldberg6X_fillsSpace
GoldbergRevisited.Hexahedra.goldberg6XI_fillsSpace
GoldbergRevisited.Hexahedra.goldberg6XII_fillsSpace
GoldbergRevisited.Hexahedra.goldberg6XIII_fillsSpace
GoldbergRevisited.Hexahedra.goldberg6XIV_fillsSpace
GoldbergRevisited.Hexahedra.goldberg6XV_fillsSpace
GoldbergRevisited.Hexahedra.goldberg6XVI_fillsSpace
GoldbergRevisited.Hexahedra.goldberg6XVII_fillsSpace
GoldbergRevisited.Hexahedra.goldberg6XVIII_fillsSpace
GoldbergRevisited.Hexahedra.goldberg6XIX_fillsSpace
GoldbergRevisited.Hexahedra.goldberg6XX_fillsSpace
GoldbergRevisited.Hexahedra.goldberg6XX0_fillsSpace
GoldbergRevisited.Hexahedra.goldberg6XXI_fillsSpace

Main statements (two of 26, verbatim from Challenge.lean):
theorem goldberg6X_fillsSpace (r s a : ℝ) (h1 : r ≠ s) (h2 : r + 2 * s ≠ 0) (ha0 : -1 / 2 < a) (ha1 : a < 1) :
    FillsSpace (goldberg6X r s a)
theorem goldberg6XV_fillsSpace (a h ζ : ℝ) (ha : 0 < a) (hh : 0 < h) (hζ : 2 * a + h < ζ) :
    FillsSpace (goldberg6XV a h ζ)
with FillsSpace P := ∃ (ι : Type) (g : ι → Space ≃ᵃⁱ[ℝ] Space), IsTiling P g (Part I's definition, unchanged: convex body, countable, cover, pairwise disjoint interiors, locally finite).

Axioms: propext, Classical.choice, Quot.sound only (26 of 26 compared theorems; 78 of 78 Part II results in the library). No sorry outside Challenge.lean, no native_decide (certificates by decide +kernel). The definitions block of Challenge.lean is a verbatim copy of GoldbergRevisited/Statement.lean (Part I's block, then the 26 Part II piece definitions), checked by scripts/compare_statements.py; comparator.json lists no definition names (standard axioms, NanoDa on).

Comment / notes for the reviewer:
Formalises Theorem 1 of DICTO, "Goldberg's Space-Fillers Revisited: Knowns and Unknowns. Part II: The Hexahedra", paper #134, Version 1, 9 December 2026, DICTO DOI: 10.5281/zenodo.24992921; the ranges and routes are the paper's Table 2, and README.md has the correspondence table. Pieces are convex hulls of explicit corners in Goldberg's free parameters (one representative per similarity class). Every construction is Goldberg's (1976, 1977, 1980) except 6-XX-0, our reconstruction (6-XX stretched along its right-angle edge), marked in the statement's docstring; 6-XX-1 and 6-XX-2 have no construction in the text and are not stated; the table's twenty-eighth symbol, 6-XX-0-s, is the same piece as 6-XX. 6-XIV: the first cutting half-plane is from d = (1, −1 − a, a) in the parent rhombohedron's edge basis, before the swap of y and z (in the final coordinates it passes through the corner (3/2, a + 1/2, −a − 1/2)). Scope, stated plainly: FillsSpace allows reflections (6-XIII is proved as the mirror image of a 6-VII piece); the direct-copy statement of the paper (Proposition 6) is not formalised. 6-VIII is stated for a > 0, 6-XI for 0 ≤ m < 1, 6-XVII for t > 0: the other members are mirror images, argued in the paper, not stated. The cuts k ≥ X/m of 6-III, Goldberg's fractions and edge counts, the corrections of his table and text, the sixteen-faced solid as printed and the Dehn invariants are not formalised. The library carries Part I's modules unchanged (Part I's comparison still passes).
Toolchain leanprover/lean4:v4.35.0-rc2, Mathlib v4.35.0-rc2. Challenge.lean 454 lines (24,751 bytes); Palomar's source rules pass. Checked on a fresh clone of this commit with 16 cores and a 60 GB memory cap, Mathlib from its prebuilt cache: build of the entry 261 s (largest process 12.8 GB, cgroup peak 23.2 GB; the two heaviest modules are Part I's Penta5VII and Penta5VI0), comparator 437 s (con-ron accepts; NanoDa and the Lean kernel accept; "Your solution is okay!"; largest process 0.9 GB). Two changed statements are rejected by the comparator: the 6-XI hypothesis m < 1 changed to m < 2 ("theorem statement do not match") and a corner of the definition goldberg6VI moved ("Const does not match ... GoldbergRevisited.goldberg6VI"). Six expected-fail Lean files fail (the hexagon-lattice integer lemma with its hypothesis 0 ≤ a false; pr_disjoint for overlapping slabs; the 6-VI certificate with a corner moved outside the cube; the body-centred cubic bisecting-plane inequality at a point outside the truncated octahedron; the 6-XII sector inequality outside the sector; the commutation check of the diag(1, λ, 1) transfer for a quarter-turn about the z-axis). The statements and proofs were written with an AI agent (Claude Code, Opus); no independent human line-by-line audit; the paper has not had human peer review.
```

Gate record (11 Dec 2026, logs on the compute host). Job gb2-fixgate2 on a fresh clone of 8e8c96d: metadata, README link and
Palomar source rules pass (Challenge 454 lines); build 261 s (8981 jobs), largest process 12,826,764 KB, cgroup peak after build
23,191 MB; axioms 26 of 26 standard; comparator 437 s (con-ron, NanoDa and the Lean kernel accept; largest process 883,004 KB;
cgroup peak over the run 44,675 MB); the two changed statements rejected (96 s, 46 s); compare_statements.py FINAL ok; no sorry
outside Challenge.lean; six expected-fail files fail; clone clean. FINAL ok.
