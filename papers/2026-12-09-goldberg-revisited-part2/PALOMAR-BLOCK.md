# #134 Lean entry: Palomar submission block (11 Dec 2026)

Status: ready, NOT pushed, NOT submitted. Commit 0b01a80 on branch comment-wording of the entry clone (a fast-forward of
the public main). Wording corrected after the automated review and two independent Fable passes; code unchanged. Gate on
this exact commit (job gb2-fixgate5, fresh clone): FINAL ok. Palomar check OK. Submit as a NEW submission; Existing
Palomar ID blank.

```
Repository: https://github.com/DICTOR-Master/goldberg-revisited-part2-lean
Commit (full hash): 0b01a801b014425aec2f1cf6448c8ecabd5d97a7
Branch: main
Comparator configuration path: comparator.json
Relationship: I am a responsible author/maintainer of the formalisation.

Title: Goldberg's space-filling hexahedra: twenty-six entries, twenty-five from his 1977 table (one, 6-XX-0, reconstructed) and 6-XXI (1980), fill space, for all parameters in the stated ranges

Paper: DICTO, "Goldberg's Space-Fillers Revisited: Knowns and Unknowns. Part II: The Hexahedra", paper #134, Version 1, 9 December 2026, Theorem 1, DICTO DOI: 10.5281/zenodo.24992921 (all versions: 10.5281/zenodo.24992920). Licence CC BY-SA 4.0. Part I: paper #129, DICTO DOI: 10.5281/zenodo.24885696, Palomar PALOMAR-2026-12-06-000062.

Abstract (project.description in formalization.yaml):
Michael Goldberg's table of the known convex space-filling hexahedra (1977) has twenty-eight symbols, most of them families with free parameters, and he added 6-XXI in 1980. Twenty-six entries (single tiles and parameterized families), 6-XXI among them, are rebuilt exactly from his constructions (6-XX-0, for which his text gives no construction, is a reconstruction and is marked as such; at unit stretch it is 6-XX itself; 6-XX-1 and 6-XX-2 cannot be rebuilt from the text and are not included; the twenty-eighth symbol, 6-XX-0-s, is the same piece as 6-XX: of the twenty-eight, twenty-five are rebuilt, 6-XX-0-s is 6-XX, and 6-XX-1 and 6-XX-2 are not included). For each of the twenty-six, and for every value of its parameters in the stated ranges, the hexahedron, defined as the convex hull of its corners, fills Euclidean 3-space in a strict sense: it is a compact convex body with non-empty interior, and countably many isometric copies cover space, have pairwise disjoint interiors and are locally finite. Routes: exact tiling certificates evaluated in the kernel for one rational member, carried to every member by linear maps that commute with the linear parts of the motions; truncated prisms over any polygon and parallelepipeds; a lattice covering argument with real symbolic data for prisms over centrally symmetric hexagons; a volume route for pieces cut from a space-filler through a symmetry axis (symmetric copies in the sectors of the cutting planes, with enough volume); and a half lemma for pieces cut off by a plane that an involutive symmetry of the parent reverses. The definitions and library of DICTO's Part I entry (paper #129, the pentahedra) are carried over unchanged. This formalises Theorem 1 of DICTO's paper #134.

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
Formalises Theorem 1 of DICTO, "Goldberg's Space-Fillers Revisited: Knowns and Unknowns. Part II: The Hexahedra", paper #134, Version 1, 9 December 2026, DICTO DOI: 10.5281/zenodo.24992921; the ranges and routes are the paper's Table 2, and README.md has the correspondence table. Each entry is the convex hull of explicit corners in Goldberg's free parameters, a parameterized realization of its family (different parameter values can give similar pieces, e.g. (p, q, s) and (2p, 2q, s) in 6-II-0). Every construction is Goldberg's (1976, 1977, 1980) except 6-XX-0, our reconstruction (6-XX scaled by λ > 0 along its right-angle edge; λ = 1 is 6-XX itself), marked in the statement's docstring; 6-XX-1 and 6-XX-2 have no construction in the text and are not stated; the table's twenty-eighth symbol, 6-XX-0-s, is the same piece as 6-XX. 6-XIV: the first cutting half-plane is from d = (−1, 1 + a, −a) in the parent rhombohedron's edge basis, before the swap of y and z (in the final coordinates it passes through the corner (3/2, a + 1/2, −a − 1/2)). Scope, stated plainly: each theorem holds for all parameters in its stated range (its hypotheses). FillsSpace allows reflections (6-XIII is proved as the mirror image of a 6-VII piece); the direct-copy statement of the paper (Proposition 6) is not formalised. Not stated: the members reached only by the paper's mirror arguments (6-VIII with a < −1, 6-XI with m < 0, 6-XVII with t < 0); also, not discussed in the paper: 6-III-1 with k < 0 (mirror images), the 6-X cuts in the other arcs between mirror planes (mirror images), and the 6-XV cuts meeting the line of CF below C (ζ < 2a), which also halve 5-XII into hexahedra. The entries are not claimed pairwise distinct (6-XX-0 at λ = 1 is 6-XX; 6-XI at m = 0 is congruent to 6-IX; 6-XIII and 6-XIV are mirror images of members of 6-VII and 6-VIII). The cuts k ≥ X/m of 6-III, Goldberg's fractions and edge counts, the corrections of his table and text, the sixteen-faced solid as printed and the Dehn invariants are not formalised. The library carries Part I's modules unchanged (Part I's comparison still passes).
Toolchain leanprover/lean4:v4.35.0-rc2, Mathlib v4.35.0-rc2. Challenge.lean 458 lines (25,209 bytes); Palomar's source rules pass. Checked on a fresh clone of this commit with 16 cores and a 60 GB memory cap, Mathlib from its prebuilt cache: build of the entry 254 s (largest process 12.8 GB, cgroup peak 20.8 GB; the two heaviest modules are Part I's Penta5VII and Penta5VI0), comparator 435 s (con-ron accepts; NanoDa and the Lean kernel accept; "Your solution is okay!"; largest process 0.9 GB). Controls in the library (proved in the build) are listed in README.md. Outside the repository, on this commit: two changed statements are rejected by the comparator: the 6-XI hypothesis m < 1 changed to m < 2 ("theorem statement do not match") and a corner of the definition goldberg6VI moved ("Const does not match ... GoldbergRevisited.goldberg6VI"). Six expected-fail Lean files fail (the hexagon-lattice integer lemma with its hypothesis 0 ≤ a false; pr_disjoint for overlapping slabs; the 6-VI certificate with a corner moved outside the cube; the body-centred cubic bisecting-plane inequality at a point outside the truncated octahedron; the 6-XII sector inequality outside the sector; the commutation check of the diag(1, λ, 1) transfer for a quarter-turn about the z-axis). The statements and proofs were written with an AI agent (Claude Code, Opus); no independent human line-by-line audit; the paper has not had human peer review.
```
