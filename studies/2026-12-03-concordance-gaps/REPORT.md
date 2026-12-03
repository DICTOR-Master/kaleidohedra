# Concordance gaps since 21 November: closed, closable now, still open (3 December 2026)

For DICTO, not for publication. Read-only study (no paper or concordance.json changed; reading only). Sources: studies/2026-11-21-gap-study (REPORT.md, data/verdicts.json), concordance.json v2.4, open-work 21 Nov–3 Dec, studies dated 21 Nov onward, papers #117–#126 and the #127 draft. Rule: *closed* only when a released paper or a checked study (FINAL ok) settles it; *closed in part* when one part is settled; *closable now* when a method in hand applies; *open* otherwise. Computation, reading and drafting with Claude (Anthropic).

## 1. Counts (the 53 gaps open or closable on 21 Nov)

| | Closed | Closed in part | Closable now | Open | Total |
|---|---|---|---|---|---|
| Ranked (7) | 3 (R4, R7, R11) | 0 | 3 (R12, R14, R15) | 1 (R9) | 7 |
| Grid (G12 + 6 "?") | 2 (RT×TWIN, RT×DEHN) | 0 | 3 (CO×4D, ID×TWIN, Cube×CH) | 2 (G12, CO×NEST) | 7 |
| Loose (39) | 4 (L13, L20, L29, L36) | 9 (L17, L19, L26, L28, L33, L37, L43, L44, L48) | 13 | 13 | 39 |
| **Total** | **9** | **9** | **19** | **16** | **53** |

15 of the 18 closed / closed-in-part rows were settled on 21 Nov by the follow-up batches (A, B, C, RT SAT, Normaliz, FLINT). Since 22 Nov the Vacuus, Aequi and heptahedra work closed parts of L31, L44 and gave methods for six more rows; most of it opened new gaps (Section 4).

**Closed but not yet in a paper:** R4 + L33 (#91 Lemma 6), R7 (Star Cores v3), L26 (#76 correction, below), L29 (#80, #81), L36 (#8), L37 (#62), L17 (#51; v2 released 28 Nov without it), L4 (#35), twin rule with RD/RT (Golden Ladder v9), ID/CO pyramids (#44), L44 (#112 v2 draft); and from before: L15 (#49 v2), L30 (#86), L41, L42 (#104, #105, #108).

**Concordance stale:** L13, L17, L20, L26, L29, L36, L37 still "open"; R4, R7, R11 closures unrecorded; grid cells as on 21 Nov; #117–#127 not entered.

### Evidence for the #76 correction
studies/2026-11-21-normaliz-queens/README.md §4C (lines 160–176), Normaliz 3.11 + e-antic over Q(√5); logs/atlas76.log ends "checks failing: 0 … FINAL ok".

| stage | slices v·e·f·c | total |
|---|---|---|
| truncated 600-cell | 29·85·103·72 | 289 |
| rectified 600-cell | 17·37·49·33 | 136 |
| bitruncated | 43·135·175·125 | 478 |
| rectified 120-cell | 21·49·65·45 | 180 |
| truncated 120-cell | 33·87·117·81 | 318 |

Total 1401, not 1402. Table 2 wrong in two cells (float-atlas artefacts): rectified 600-cell edge-first **37 not 39** (a corner height counted three times); truncated 600-cell cell-first **72 not 71 slices, 63 not 62 patterns** (central slice missing: 240 corners, 408 edges, 170 faces). Net −1. Part (2) confirmed (62, 124); part (3) confirmed with exact shadows, proof still missing.

## 2. Status by gap (short)
- **Closed:** R4 (#91 Lemma 6 for every μ), R7 (Stars/Star Halos of all 26 Archimedean + Catalan, exact), R11 (#53 v4 Prop. G), RT×TWIN, RT×DEHN, L13 (#45 v3 Theorem 2), L20 (#54 v3), L29 (cube window (3/5, 3/4); dodecahedron (s*, 5/4)), L36 (1b + 12j in AFLOW).
- **Closed in part:** L17, L19, L26, L28 (four-step closing false in general for cube/dodecahedron), L33, L37, L43, L44 (Vacuus of all 1232 Aequi; Theorem B existence), L48.
- **Closable now:** R12/L3 (golden split other AXE nets), R14/L4 (exact λ test on free-depth Aequi), R15/L14 + L1 (torus SAT batch), ID×TWIN, CO×4D (exact check, classical), Cube×CH (one sourced sentence), L6, L8, L12, L16, L21, L31 (J84–J90 exact), L34, L39, L40 (#108 Obs. 4 with the #120 method).
- **Open:** R9/G12 (RT pyramids; 21 Nov SAT ruled out single-frame and 112 periodic instances), CO×NEST (his definition), L5, L7, L9, L11, L18, L22, L23/L38, L27, L35, L45, L46, L47.

## 3. Top 10 next closures
1. Write closed results into papers, #76 v3 correction first; then #91, #80/#81, #62, #35, #8, #51, Star Cores v3, Golden Ladder v9, #44. Small each.
2. Concordance v2.5: statuses, grid cells, #117–#127, new gaps. Small.
3. #126 Theorem 8: prior-art check, then Lean at fixed d. Small, then medium.
4. #127 completion: Lean for every word, second count beyond n = 10, exact TRD heptahedra. Small–medium.
5. One torus-SAT batch: #93's 10 non-face-to-face cases + TRD pyramid control (L1), #47 three-periodic C + T + O (R15, L14). Medium.
6. L40 #108 Observation 4 with the #120 method. Medium (main priority).
7. L31 J84–J90 exact; why both centres agree. Small (main priority).
8. L34 + rest of L33 with Normaliz. Medium.
9. ID × TWIN, then the twin rule as a theorem (Golden Ladder v9). Small.
10. G12 RT pyramids: 17-frame torus SAT, exact edge-to-edge search. Large.
After: L28 (Archimedean chains), L16 (Goldberg fillers vs #50's moves), L26 part (3) proof.

## 4. New gaps from recent work
1. #126 Theorem 8 and Propositions 4–6 not in Lean (queued M1–M4).
2. #126 Theorem 8 prior art (heptahedral route) not searched; Hafner–Budin unread.
3. #127: Lean for every word; second count; forcing a stacking by marks (aim "one piece"); free planes of the other four heptahedra.
4. TRD heptahedra numerical; prior art unchecked.
5. RT special Vacuus-Solid (Dehn zero): fills space? open.
6. #117 non-periodic case (Lagarias–Moews unread).
7. #118 converse of the seam obstruction.
8. Vacuus-Solids as 4D shadows: general proof.
9. Loop Equality law at 20 (proved; entry in progress).
10. Straight-skeleton resin division: 50 digits, not exact.
Rows added after 21 Nov (R16–R19, L49–L79): open; L59, L60 advanced; L66–L68 wait for DICTO's word.
