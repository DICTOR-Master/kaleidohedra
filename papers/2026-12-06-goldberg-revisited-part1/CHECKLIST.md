# Part I (pentahedra): credit / crosscheck / scope checklist (internal, 6 Dec 2026)

Paper: *Goldberg's Space-Fillers Revisited: Knowns and Unknowns. Part I: The Pentahedra* (DICTO's title). Folder
`papers/2026-12-06-goldberg-revisited-part1/`. Sources: study `studies/2026-12-05-goldberg-revisited/` (README pentahedra
section, LEAN.md all sections, data/pentahedra.json, data/run.log, figures/), step-1 map `studies/2026-12-05-residual-goldberg/`.

## 1. Every claim and its source

| Claim in the paper | Source (checked) |
|---|---|
| Table II parts 1-2 (13 entries), names, n, Σ, independent variables | Goldberg 1972, pp. 439-440 (scan, read on page images at 600 dpi) |
| Table II part 3 (6 entries), p column cut off at the right edge | Goldberg 1974, p. 376 (scan) |
| Constructions of every entry (cuts, halves, explosion, screw) | Goldberg 1972 pp. 438-441, Fig. 1 p. 441; 1974 §§2-4 pp. 375-378, Figs. 1-3 |
| "may not be complete ... a claim of completeness is untenable" | Goldberg 1972 p. 442 |
| "It is still not known whether all the space-filling pentahedra have been found" | Goldberg 1974 p. 378 (§6) |
| "not mutually exclusive" | Goldberg 1974 p. 378 (§5) |
| 5-V is half of Sommerville's No. 1 | Goldberg 1972 Table I and Table II (name); Sommerville 1923 itself not held (link only) |
| Family-1 tetrahedron (b² = e² + a², c² = e² + 4a²) | Goldberg 1974 Fig. 1 p. 376; Goldberg 1974a (tetrahedral families) pp. 348-354 |
| Two combinatorial types of convex pentahedra | Federico 1975 Table I (pentahedra rows; page images in study figures) |
| 19/19 rebuilt; 334 printed cells: 309 agree, 25 differ (9 entries); 4 cells not printed (5-IV apex lengths); Σ 18/19 agree; certificates 19/19; Dehn 19/19 zero; direct copies | data/pentahedra.json (recounted 6 Dec: n_match/n_differ per entry sum to 309/25), data/run.log `FINAL ok` |
| Note: the study README intro says "342 cells"; 342 = 19 × 18 table positions, of which 334 printed and compared, 4 not printed, 4 empty positions (5-III, 5-IV rows have 8 edges). Paper uses 334. | recount |
| Lean: IsConvexBody / IsTiling / FillsSpace definitions word for word | LEAN.md "A stricter definition" |
| 28 Challenge theorems (19 entries + instances + lattice forms), 80 `#print axioms` all standard, no sorry outside Challenge, no native_decide | LEAN.md (last two sections) |
| Split lemma, clipping lemma, truncated-prism lemmas, prism certificate, conjugation (`Cert.tiles_conj`) | LEAN.md |
| Negative controls (12 expected-fail files) | LEAN.md |
| Comparator: entry accepted by Lean kernel, NanoDa, con-ron (44,876 declarations); negative copy rejected | LEAN.md "Palomar comparator" (gate job 6 Dec); kernel names from verify-comparator.sh |
| Covering argument (volume over a fundamental domain, null complement, open, empty) | DICTO #115 (Grünbaum k = 10), credited at point of use |
| Debrunner: tiles have Dehn invariant zero | Debrunner 1980 (link only, not reopened); as quoted in DICTO #113 |
| Niven's theorem; Dehn 1902; separating-axis test | standard; credited at point of use |
| TRD trapezoid pyramid = 5-II-0 at rhombus angle 120° | README finding 13 + Lean `trdTrapezoidPyramid_congruent` |
| TRD's twelve centre pyramids (six trapezoid pyramids) described earlier | DICTO, HexOct book (Laws of Stacking), §"Its centre pyramids" |
| Cube's face pyramid fills space alone | Goldberg 1972 p. 441; DICTO #44 Main theorem |

## 2. Every discrepancy, classified (DICTO 6 Dec: misprint or faulty facsimile?)

Copy used: the publisher's scan of both papers (Elsevier, J. Combin. Theory A), bilevel CCITT images at 300 ppi
(`pdfimages -list`), the only copy held. Rendered at 600 dpi on the compute host (pdftoppm -r 600, rotated); since the
images are 300 ppi bilevel, 600 dpi adds no detail beyond the native scan. Cells cropped and looked at:
5-VI-1 and 5-VI-0 length rows, 5-VIII-1 rows (p. 440); 5-I, 5-II, 5-III rows (p. 439) and 5-XII (1974 p. 376) read on the
1800 px page images in the study (all characters clear). **Second copy: none found.** Not held / not reached: Edmonds 2007
(tetrahedra only: does not restate Table II, seen as summary), Schmitt 2016 (dissertation; repository behind a bot check
on 5 Dec, not retried), Federico 1975 (combinatorial types only: no metric cells, cannot confirm a cell value). MathWorld
"Space-Filling Pentahedron" (summary only) gives no cell values.

Classes: (A) contradicts Goldberg's own printed values (internal); (B) impossible by exact computation from his own
construction; (C) single cell where the character itself is in doubt in our copy.

| # | Entry, page | Cell | Printed (our copy) | Computed | Derivation | Class | Character | Paper says |
|---|---|---|---|---|---|---|---|---|
| 1 | 5-I, p. 439 | CA angle | β | γ | parallel bases: CA + FD = π, FD printed π − γ; with β his own row adds to 4π + β − γ, not his printed Σ 48π/12 | A | clear β | misprint |
| 2 | 5-II-1, p. 439 | DE angle | π − γ | γ | printed angles AB+DE, BC+EF, CA+FD all = π force parallel end planes, then AD = BE = CF, against his AD = u + 2a, CF = u | A | clear | misprint |
| 3 | 5-II-1 | EF angle | γ | π − γ | same | A | clear | misprint |
| 4 | 5-II-1 | DE length | b | c | half-turn A↔D, B↔E, C↔F of the construction: DE = AB = c | B | clear | misprint |
| 5 | 5-II-1 | FD length | c | b | FD = CA = b (same half-turn) | B | clear | misprint |
| 6-9 | 5-II-0, p. 439 | DE, EF angles; DE, FD lengths | as 2-5 | as 2-5 | as 2-5 (AD = 2a ≠ CF = 0) | A, A, B, B | clear | misprint |
| 10 | 5-III, p. 439 | BC angle | π/4 − α | π/4 + α | mirror of the construction through E, A, C: AB = DA, BC = CD (his row has EB = ED) | B | clear | misprint |
| 11 | 5-III | DA angle | π/4 + α | π/4 − α | same | B | clear | misprint |
| 12 | 5-VI-1, p. 440 | DE length | √3/2 | √(a² + 1/2) | 2-fold axis through D swaps E, F; coordinates, a = his parameter (BE = 1/2 + a) | B | clear | misprint |
| 13 | 5-VI-1 | EF length | 1 | √(1 + 4a²) | coordinates | B | clear | misprint (printed value holds only at a = 0) |
| 14 | 5-VI-1 | FD length | √2/2 | √(a² + 1/2) | DE = FD | B | clear | misprint |
| 15 | 5-VI-0, p. 440 | AB length | "3/2" (no radical) | √3/2 | coordinates | C | radical absent in our copy | discrepancy, not certain: reading √3/2 agrees |
| 16 | 5-VI-0 | CA length | "3/2" | √3/2 | coordinates | C | radical absent | not certain: √3/2 agrees |
| 17 | 5-VI-0 | EF length | "2" | √2 | coordinates | C | radical absent | not certain: √2 agrees |
| 18 | 5-VI-0 | DE length | "6/2" | √3/2 | coordinates; DE = FD by the 2-fold axis | B | digit 6 clear; neither 6/2 nor √6/2 agrees | misprint |
| 19 | 5-VI-0 | FD length | "6/2" | √3/2 | same | B | same | misprint |
| 20 | 5-VIII-1, p. 440 | AB angle | π/2 | θ (= β − π/4) | Fig. 1 construction: ABC in the leg plane | B | clear | misprint |
| 21 | 5-VIII-1 | FD angle | π/2 | π − θ | DEF in the vertical cut | B | clear | misprint |
| 22-23 | 5-VIII-0, p. 440 | AB, FD angles | π/2, π/2 | θ, π − θ | as 20-21 | B | clear | misprint |
| 24 | 5-XII, 1974 p. 376 | DE length | b | c | half-turn about Y-Y: A↔D, B↔F, C↔E, DE ↔ CA = c | B | clear | misprint |
| 25 | 5-XII | EF length | c | b | EF ↔ CB = b | B | clear | misprint |

Counts: **A 5, B 17, C 3** (total 25). Called misprints in the paper: 22 (A 5 + B 17, all with clear print). Not called
misprints: 3 (the 5-VI-0 cells without radicals). Note on 5-VIII: with α read as π − θ, the printed angle row is the
computed row with B↔C and E↔F exchanged, while the printed length row fits the figure's labelling; the study's count (2 cells
per entry) uses his CA cell to fix α = π/2.

Other items (not among the 25 cells): 5-VIII-0 Σ printed 48π/12, computed 45π/12 (his own row adds to 45π/12): A, clear.
Text 1972 p. 441 "trapezoid base of 5-II-0 can be made into a square": B (base sides 2a : a always). Text p. 441 "rhombic base
of 5-VI can be made into a square": B (5-VI-0 has no parameter; base a parallelogram √3/2, 1, √3/2, 1). Text p. 442 "except
for 5-III and 5-II-0": A (his 5-III Σ is 44π/12). Name "Rhombic pyramid" for 5-VI-0: B. 1974 p. 376 column p cut off at the
right edge in our copy: a copy defect, not a discrepancy; 5-XI's p not legible (construction gives 6; step-1 map's "p 1" not
supported). 5-VIII-0 AD, BE printed u + a, u + 2a with u = 0: consistent, not counted.

## 3. Prior art: "Goldberg's pentahedra machine-checked"; tables re-examined

Searches 6 Dec 2026 (web, search summaries unless marked):
1. "formalization space-filling polyhedra tiling Lean OR Coq OR Isabelle proof": no formal proof of a space-filling polyhedron
   result found other than: arXiv 2610.12392 (tiling 3-space by translates of one polycube is undecidable, Lean 4, Mathlib,
   lean-wang); Keller's conjecture in Lean 4 (ITP 2026, LIPIcs 382 paper 26); Coq polyhedra libraries (arXiv 1706.10269
   simplex-method polyhedra; Allamigeon-Katz-Strub 2020 face lattice). None treats Goldberg's or any pentahedral space-filler.
2. "Goldberg space-filling pentahedra table errors OR corrections OR misprint": no erratum or correction found (OpenAlex
   records of both DOIs; MathWorld Space-Filling Pentahedron; MaRDI portal record; SeqFan thread "The space-filling
   n-hedron sequence", April 2026).
3. "Mathlib tiling definitions Joseph Myers": Myers' discrete tiling definitions (Mathlib PR #33523, Zulip January 2026;
   `Mathlib.Combinatorics.Tiling.Tile`, discrete setting); continuous (metric) tilings not yet in Mathlib. Our `IsTiling` is
   our own definition.
4. "space-filling tetrahedra Hill Sommerville machine-checked OR computer-verified OR formal verification": none found
   (MathWorld Space-Filling Tetrahedron; Wikipedia Hill tetrahedron; Wolfram Demonstrations Space-Filling Tetrahedra; arXiv
   1709.04139, 1305.1590).
5. "Edmonds 2007 Sommerville's missing tetrahedra": Edmonds, Discrete Comput. Geom. 37 (2007), doi:10.1007/s00454-006-1293-4
   re-examined Sommerville's tetrahedra list (a re-examination of a classical space-filler table, tetrahedra; not read, summary
   only). Cited as the nearest kind of earlier re-examination.
6. "Goldberg pentahedra space-filler catalogue revisited verified computer Dehn invariant": nothing (MathWorld pages;
   arXiv 2312.01282 on Dehn-invariant-zero tetrahedra, summary).
Library (reference library, `cited/` and `papers/`): Goldberg 1972, 1974 (READ in full); Goldberg 1976-1982 series (held;
read in the study slices); Grünbaum-Shephard 1980 (READ pp. 953, 959); Harriss-Schattschneider-Senechal 2017 Handbook ch. 3
(READ in the step-1 map); Schulte 2010 survey arXiv:1005.3836 (READ in the step-1 map); Federico 1975 (Table I READ);
Hales 2005 (packing, not tiling; not relevant). Link only, not read: Sommerville 1922/23, 1924; Senechal 1981; Debrunner 1980.
DICTO's own earlier machine-checked space-fillers (found elsewhere = our earlier papers; cited, not re-announced): #115
(GET A/B tiles by translation, Lean), #122 (Platonic solids, non-tiling, Lean, Palomar), #126 (heptahedra fill space, Lean,
Palomar), #127 (diamond stackings, Lean, Palomar).
**Result: we found no earlier machine-checked proof that Goldberg's pentahedra fill space, and no published correction of his
Table II, in the sources checked.** Paper says "we found no earlier ..." with this list, never "first".

## 4. Concordance crosscheck (crosscheck.py "goldberg" "pentahedr" "trapezoid pyramid" "square pyramid" "centre pyramid" "sommerville" "truncated prism")

- #44 Aristotle's Pyramid (concept DOI 10.5281/zenodo.23529497): the cube's face pyramid fills space alone = 5-III at r, s = 1, 0
  (Lean `goldberg5III_one_zero`). Cite at that instance. Route: #44 next version could note the cube pyramid is Goldberg's
  5-III member (1972 p. 441) — decision for DICTO.
- HexOct book (Laws of Stacking; concept DOI 10.5281/zenodo.23731359), §"Its centre pyramids": the TRD's six trapezoid
  pyramids. Part I proves it is Goldberg's 5-II-0 at rhombus angle 120° (corrected row). Route: credit line to 5-II-0 in the
  book's next version and in the 2026-12-04 study write-up — decision for DICTO.
- #115 Grünbaum k = 10: covering method reused in `Cert.tiles`; credited at point of use.
- #113 Dehn Canon: Dehn background; quoted for Debrunner's statement. Not otherwise used (Occam).
- #92/#93 (tetrahedron/octahedron, cube/RD centre pyramids): no Part I object beyond the cube pyramid; not cited.
- #126 heptahedra: cites Goldberg 1977/1978 (hexa/heptahedra) — later parts, not Part I.
- Concordance gap "#50 which dissection fillers (Hill, Sommerville, Goldberg) the moves reach": not addressed here.
- To record in concordance.json at release: Part I results (Theorem 1, the corrections, the TRD identification).

## 5. Scope list (Part I = Table II pentahedra only)

| Item in the draft | Home | In Part I? |
|---|---|---|
| 19 entries 5-I ... 5-XIV-0, Theorem 1 (Lean, every member) | Part I | yes |
| Corrections to Table II (25 cells, Σ 5-VIII-0, text claims) | Part I | yes |
| Exact certificates, direct copies, Dehn zero (19 representatives) | Part I | yes |
| Lean framework (certificates, conjugation, split, clip, truncated prisms) | Part I (used by its proofs) | yes, as method |
| Cube's face pyramid (instance of 5-III) | Part I (instance in Lean); earlier #44 | yes, one line with credit |
| TRD trapezoid pyramid = 5-II-0 (120°) | Part I (Lean instance) | yes, Corollary with credit to Goldberg |
| Goldberg's later pentahedra 5-XV (1977 p. 106) and the five-faced half of the diamond-seven (1976 p. 523) | hexahedra slice data; not in Table II | one fence sentence in Unknowns only |
| Hexahedra, heptahedra, octahedra slices (study) | Parts II-IV | **out** (no results; one plan sentence) |
| Pentagonal-pyramid question, torus SAT search, half-turn-stacking gap | other projects | **out** |
| TRD hexahedron = 6-II-0 | Part II | **out** |
| Narcissus = 10-XII | other paper | **out** |

## 6. Fix-before-read checks (to run before the PDF goes to the reading folder)

Banned phrases (print.mjs BAN + grep "asked", "question", "DICTO proposed" in running text); stale-claim pass ("will",
"next", "not yet", "in progress"); no machine names/paths; figcheck; status box holds every draft item; one credit line.
