# Part III Lean entry: Palomar submission block (DRAFT, 13 Dec 2026)

Status (DRAFT, delete at submission): entry commit c1d0ee6 (statement copies in Statement.lean, one module); public repository goldberg-revisited-part3-lean at d466b3b (the same Lean files; README and formalization.yaml added; test/DefEqCheck.lean left out). Build ok, DefEqCheck 0 errors,
three kernels FINAL ok (54 theorems, standard axioms; NanoDa 2490 s peak 18.6 GB, con-ron 3080 s peak 36.1 GB). Full comparator (13 Dec, job p3-entry-comp3, clean clone of c1d0ee6, con-ron run single-threaded locally with --jobs=1 because the all-core run exceeded the 60 GB cage): "Your solution is okay!": statements match, con-ron, NanoDa and the Lean kernel accept, exit 0; 18:06 to 19:39 JST (about 1 h 33 min), about 46 GB available throughout.
Negative control (13 Dec, job p3-negctl, on c1d0ee6): goldberg7I hypothesis |s| <= 1/2 changed to |s| <= 1 -> comparator "Challenge and solution theorem statement do not match: 'GoldbergRevisited.Heptahedra.goldberg7I_fillsSpace'", exit 1 (rejected, as it must be; the job's own grep looked for "does not match" and so printed FINAL FAIL).
TO FILL before submission: paper Version 1 published (DOI 10.5281/zenodo.25150972 reserved; paper #135); release commit d466b3b; abstract and notes. Waiting: the added figures DICTO asked for (13 Dec), then release.
palomar_check.py must print OK on the final block + repository.

```
Repository: https://github.com/DICTOR-Master/goldberg-revisited-part3-lean   [TO CREATE]
Commit (full hash): [release commit]
Branch: main
Comparator configuration path: comparator.json
Relationship: I am a responsible author/maintainer of the formalisation.

Title: Goldberg's space-filling heptahedra: every class of his 1978 table fills space, for all parameters in the stated ranges

Paper: DICTO, "Goldberg's Space-Fillers Revisited: Knowns and Unknowns. Part III: The Heptahedra", paper #[number], Version 1, [date], Theorem 1, DICTO DOI: [DOI]. Licence CC BY-SA 4.0. Part I: paper #129, DICTO DOI: 10.5281/zenodo.24885696, Palomar PALOMAR-2026-12-06-000062. Part II: paper #134, DICTO DOI: 10.5281/zenodo.24992921.

Abstract (project.description in formalization.yaml): [to write from the paper's abstract after "Part III read ok"; facts: Goldberg's 1978 table of space-filling heptahedra, 56 symbols in 35 classes; every class proved for every member of its family in the stated ranges; right prisms over the pentagons of types 2, 6, 7, 8, 9 by a covering method from local charts (tilings not edge-to-edge included); James's pentagon tiling exact for the whole family; halves 7-II-s, 7-III-s, 7-IV-s, 7-IX-s; inclined 7-II leaning along or across its glide axis; FillsSpace = Part II's strict definition, unchanged.]

Theorem names (54, namespace GoldbergRevisited.Heptahedra): as comparator.json (goldberg7I_fillsSpace ... goldberg7XXXV_fillsSpace, with goldberg7IIi_along, goldberg7IIi_across, t3C_fillsSpace, t4C_fillsSpace).

Main statements (two of 54, verbatim from Challenge.lean):
theorem goldberg7IX_fillsSpace {w H : ℝ} (hH : 0 < H) (hw1 : 0 < w ^ 2 + 4 * w - 1) (hw2 : 0 < 1 - w - w ^ 2) (hc : ConvexPos5 (t9P0A w) (t9P0B w) (t9P0C w) (t9P0D w) (t9P0E w)) : FillsSpace (goldberg7IX w H)
theorem goldberg7XXXV_fillsSpace : FillsSpace goldberg7XXXV
with FillsSpace P := ∃ (ι : Type) (g : ι → Space ≃ᵃⁱ[ℝ] Space), IsTiling P g (Part I's definition, unchanged).

Axioms: propext, Classical.choice, Quot.sound only (54 of 54 compared theorems). No sorry outside Challenge.lean. The definitions block of Challenge.lean (1567 lines, 66,283 bytes) is a verbatim copy of GoldbergRevisited/Statement.lean (Parts I and II, then the Part III definitions in namespace Heptahedra), in one module, checked by scripts/compare_statements.py; test/DefEqCheck.lean checks each copy against the library original.

Comment / notes for the reviewer: [to write after "Part III read ok": scope (right prisms for 7-II to 7-IX; inclined 7-II along/across; other inclined prisms open; completeness of the list not decided), controls (comparator negative controls; expected-fail files), checking times and memory (kernel replays need about 37 GB for con-ron), and the AI line: "The statements and proofs were written with an AI agent (Claude Code, Opus); no independent human line-by-line audit; the paper has not had human peer review."]
```
