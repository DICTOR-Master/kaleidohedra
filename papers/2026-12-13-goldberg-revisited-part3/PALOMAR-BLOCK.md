# Part III Lean entry: Palomar submission block (14 Dec 2026)

Status (delete at submission): submission commit 5ff8747 (59 theorems: the five convex members added; CLAIMS.md; all modules in lanes, full build 1.9 h in the 28 GiB / 16-core cage). palomar_check OK. OFFICIAL GATE PASSED 15 Dec 2026 on 5ff8747 (PalomarSubmission e54accd, mode full, caged to the default runner, 16 cores / 28 GiB): status pass, stage complete; con-ron accepted 57074 declarations, NanoDa accepted; 8964 s (budget 19800); peak 16.80 GiB. Warning only: Challenge above the preferred 32 KiB / 300-line review surface (931 lines; limit 1,000). READY: DICTO submits as a new submission, Palomar ID blank.
palomar_check.py must print OK on the final block + repository.

```
Repository: https://github.com/DICTOR-Master/goldberg-revisited-part3-lean
Commit (full hash): 5ff8747b0367510f163a6c8c4b92b245ea045ff7
Branch: main
Comparator configuration path: comparator.json
Palomar ID: (blank)
Relationship: I am a responsible author/maintainer of the formalisation.

Title: Goldberg's space-filling heptahedra: every class of his 1978 table fills space, for all parameters in the stated ranges

Paper: DICTO, "Goldberg's Space-Fillers Revisited: Knowns and Unknowns. Part III: The Heptahedra", paper #135, Version 1, 14 December 2026, Theorem 1, DICTO DOI: 10.5281/zenodo.25150972. Licence CC BY-SA 4.0. Part I: paper #129, DICTO DOI: 10.5281/zenodo.24885696, Palomar PALOMAR-2026-12-06-000062. Part II: paper #134, DICTO DOI: 10.5281/zenodo.24992921, Palomar PALOMAR-2026-12-12-000015 v1.

Abstract (project.description in formalization.yaml): Michael Goldberg's table of the known convex space-filling heptahedra (1978) has fifty-six symbols in thirty-five classes, 7-I to 7-XXXV, most of them infinite families. Every one is rebuilt exactly (7-X-0, 7-XV and 7-XV-0, for which his text gives no construction, are reconstructions, marked as such) and, for every member of every family in the stated ranges, the heptahedron fills Euclidean 3-space in a strict sense: it is a compact convex body with non-empty interior, and countably many isometric copies cover space, have pairwise disjoint interiors and are locally finite. The pentagonal prisms 7-II to 7-IX are proved as right prisms (7-I right or inclined; inclined 7-II leaning along or across the glide axis of its tiling). Routes: the tiling certificates, prism, covering, volume and half routes of Parts I and II; for the prisms over the pentagons of types 2 and 6 to 9, whose tilings are not tile-transitive and in two cases not edge-to-edge, a covering argument from local charts at the corners and sides of finitely many pentagons; James's tiling of his pentagon made exact in one parameter over the whole family. The definitions and library of DICTO's Part I entry (PALOMAR-2026-12-06-000062) and Part II entry (PALOMAR-2026-12-12-000015 v1) are carried over unchanged. This formalises Theorem 1 of DICTO's paper #135.

Theorem names (59, namespace GoldbergRevisited.Heptahedra): as comparator.json (goldberg7I_fillsSpace ... goldberg7XXXV_fillsSpace, with goldberg7IIi_along, goldberg7IIi_across, t3C_fillsSpace, t4C_fillsSpace, and t2_member, t6_member, t7_member, t8_member, t9_member: a convex member of each normal form, so the convexity hypotheses are satisfiable). CLAIMS.md maps every claim of the paper to the theorems that prove it, and lists what is not formalised.

Main statements (two of 59, verbatim from Challenge.lean):
theorem goldberg7IX_fillsSpace {w H : ℝ} (hH : 0 < H) (hw1 : 0 < w ^ 2 + 4 * w - 1) (hw2 : 0 < 1 - w - w ^ 2) (hc : ConvexPos5 (t9P0A w) (t9P0B w) (t9P0C w) (t9P0D w) (t9P0E w)) : FillsSpace (goldberg7IX w H)
theorem goldberg7XXXV_fillsSpace : FillsSpace goldberg7XXXV
with FillsSpace P := ∃ (ι : Type) (g : ι → Space ≃ᵃⁱ[ℝ] Space), IsTiling P g (Part I's definition, unchanged).

Axioms: propext, Classical.choice, Quot.sound only (59 of 59 compared theorems). No sorry outside Challenge.lean. Challenge.lean (931 lines, 49,063 bytes): its definitions block is, line for line in its code, a copy of GoldbergRevisited/Statement.lean (Parts I and II, then the Part III definitions in namespace Heptahedra), in one module, checked by scripts/compare_statements.py.

Comment / notes for the reviewer: Scope: Theorem 1 of paper #135 for all 56 symbols of Goldberg's 1978 table; the pentagonal prisms 7-II to 7-IX as right prisms (types 2 and 6 to 9 in the normal forms of Section 4 of the paper, under the convexity of the pentagon; types 3 and 4 in every position and size), 7-I right or inclined, inclined 7-II leaning along or across the glide axis; the other inclined prisms are open, and the completeness of the list is not decided. 7-X-0, 7-XV and 7-XV-0 are our reconstructions (no construction in the text). FillsSpace allows reflections. Checks: lake build; the comparator with the three kernels (Lean, NanoDa, con-ron); a copy with the 7-I hypothesis |s| <= 1/2 changed to |s| <= 1 is rejected (theorem statements do not match). The statements and proofs were written with an AI agent (Claude Code, Opus); no independent human line-by-line audit; the paper has not had human peer review.
```


# Second submission block (19 Dec 2026), commit d1b0552, 60 theorems. Submitted by DICTO 19 Dec 2026 (new submission, Palomar ID blank). palomar_check OK.

```
Repository: https://github.com/DICTOR-Master/goldberg-revisited-part3-lean
Commit (full hash): d1b0552a4ee60c6c889ebe449d8019314bd8e122
Branch: main
Comparator configuration path: comparator.json
Palomar ID: (blank)
Relationship: I am a responsible author/maintainer of the formalisation.

Comment / notes for the reviewer: Theorem 1 of DICTO's paper #135 (DICTO DOI: 10.5281/zenodo.25150972): every class of Goldberg's 1978 table of convex space-filling heptahedra, 7-I to 7-XXXV, fills space for all parameters in the stated ranges; 60 theorems, namespace GoldbergRevisited.Heptahedra. Scope: 7-III and 7-IV are proved for every planar rotation and scaling of the pentagon (c1 + i c2 nonzero), about its corner at the origin with the prism bases horizontal; every other placement is an isometric image. 7-II-s is proved for every base symmetric under a reflection of the plane (goldberg7IIs_symmetric), not only the normal form. 7-X: with delta = L/(2m) - dx/2, the unshifted prism needs m w > L/2; the shifted one 0 < |delta| < w; delta = 0 gives six faces and |delta| > w gives 7-I-s. 7-X-0, 7-XV and 7-XV-0 are our reconstructions (no construction in Goldberg's text), named as such in the opening of README and formalization.yaml. For the prisms over pentagons of types 6 to 8, t = tan(C/2), cot(B/2), cot(A/2) respectively, with the side and angle relations stated in README and checked exactly by scripts/pentagon_relations.py. Pentagonal prisms 7-II to 7-IX as right prisms (7-I right or inclined; inclined 7-II along or across the glide axis); other inclined prisms open; completeness of the list not decided. FillsSpace allows reflections. Checks: Lean 4 v4.35.0-rc2 with Mathlib; axioms propext, Classical.choice, Quot.sound only; Challenge.lean 933 lines; scripts/compare_statements.py; comparator with the three kernels (Lean, NanoDa, con-ron); a copy with the 7-I hypothesis |s| <= 1/2 changed to |s| <= 1 is rejected. The statements and proofs were written with an AI agent (Claude Code, Opus); no independent human line-by-line audit; the paper has not had human peer review.
```

Official gate 20 Dec 2026 (PalomarSubmission workflow, mode full, run by us on commit d1b0552, the submitted commit): status pass, stage complete; peak 17.56 GiB (cap 28); 2 h 41 min (budget 5 h 30); kernels con-ron (57,075 declarations) and nanoda accepted; FINAL ok. Warning only: Challenge 933 lines / 49.8 KB above the preferred 300-line review surface.

# Third block (20 Dec 2026): automated review wording, commit 38c2922 (README, formalization.yaml, CLAIMS.md only; Lean files identical to d1b0552, which passed the official gate). palomar_check below.

```
Repository: https://github.com/DICTOR-Master/goldberg-revisited-part3-lean
Commit (full hash): 38c29226f11a1382858b223c5c00ad25d4228f53
Branch: main
Comparator configuration path: comparator.json
Palomar ID: (as the registry shows for this entry; blank if none)
Relationship: I am a responsible author/maintainer of the formalisation.

Abstract (project.description in formalization.yaml): Michael Goldberg's table of the known convex space-filling heptahedra (1978) has fifty-six symbols in thirty-five classes, 7-I to 7-XXXV, most of them infinite families. Every one is rebuilt exactly (7-X-0, 7-XV and 7-XV-0, for which his text gives no construction, are reconstructions, marked as such) and, for every member of every family in the stated ranges, the heptahedron fills Euclidean 3-space in a strict sense: it is a compact convex body with non-empty interior, and countably many isometric copies cover space, have pairwise disjoint interiors and are locally finite. The pentagonal prisms 7-II to 7-IX are proved as right prisms (7-I right or inclined; inclined 7-II leaning along or across the glide axis of its tiling). Routes: the tiling certificates, prism, covering, volume and half routes of Parts I and II; for the prisms over the pentagons of types 2 and 6 to 9, whose tilings are not tile-transitive and in two cases not edge-to-edge, a covering argument from local charts at the corners and sides of finitely many pentagons; James's tiling of his pentagon made exact in one parameter w, for √5 − 2 < w < (√5 − 1)/2 with the pentagon convex. The definitions and library of DICTO's Part I entry (PALOMAR-2026-12-06-000062) and Part II entry (PALOMAR-2026-12-12-000015 v1) are carried over unchanged. This formalises Theorem 1 of DICTO's paper #135.

Comment / notes for the reviewer: Theorem 1 of DICTO's paper #135 (DICTO DOI: 10.5281/zenodo.25150972): every class of Goldberg's 1978 table of convex space-filling heptahedra, 7-I to 7-XXXV, fills space for all parameters in the stated ranges; 60 theorems, namespace GoldbergRevisited.Heptahedra. Scope: 7-III and 7-IV are proved for every planar rotation and scaling of the pentagon (c1 + i c2 nonzero), about its corner at the origin with the prism bases horizontal; every other placement is an isometric image. 7-II-s is proved, beyond the fixed symmetric member of goldberg7IIs_fillsSpace, for every strictly convex symmetric base of the type-2 normal form with 0 < l < 1 and a reflection mapping its corners to its corners (goldberg7IIs_symmetric). 7-IX is proved for √5 − 2 < w < (√5 − 1)/2 (hw1, hw2) with the pentagon convex. The Part I (PALOMAR-2026-12-06-000062) and Part II (PALOMAR-2026-12-12-000015 v1) entries are both listed in related_formalizations. 7-X: with delta = L/(2m) - dx/2, the unshifted prism needs m w > L/2; the shifted one 0 < |delta| < w; delta = 0 gives six faces and |delta| > w gives 7-I-s. 7-X-0, 7-XV and 7-XV-0 are our reconstructions (no construction in Goldberg's text), named as such in the opening of README and formalization.yaml. For the prisms over pentagons of types 6 to 8, t = tan(C/2), cot(B/2), cot(A/2) respectively, with the side and angle relations stated in README and checked exactly by scripts/pentagon_relations.py. Pentagonal prisms 7-II to 7-IX as right prisms (7-I right or inclined; inclined 7-II along or across the glide axis); other inclined prisms open; completeness of the list not decided. FillsSpace allows reflections. Checks: Lean 4 v4.35.0-rc2 with Mathlib; axioms propext, Classical.choice, Quot.sound only; Challenge.lean 933 lines; scripts/compare_statements.py; comparator with the three kernels (Lean, NanoDa, con-ron); a copy with the 7-I hypothesis |s| <= 1/2 changed to |s| <= 1 is rejected. The statements and proofs were written with an AI agent (Claude Code, Opus); no independent human line-by-line audit; the paper has not had human peer review.
```