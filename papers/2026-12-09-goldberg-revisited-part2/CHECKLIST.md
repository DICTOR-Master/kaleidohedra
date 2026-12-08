# Part II (hexahedra): credit / crosscheck / scope checklist (internal, 9 Dec 2026)

Paper: *Goldberg's Space-Fillers Revisited: Knowns and Unknowns. Part II: The Hexahedra* (DICTO's title; subtitle proposed).
Folder `papers/2026-12-09-goldberg-revisited-part2/`. Model: Part I (#129), `papers/2026-12-06-goldberg-revisited-part1/`.
Sources: study `studies/2026-12-05-goldberg-revisited/` (README "Hexahedra" section, LEAN.md "Part II" sections,
data/hexahedra.json, data/hexahedra-run.log, scripts/hexahedra.py); local Lean entry on the compute host
(`goldberg-hexa-entry`, commits 8a9da89, 728016e, 9e3de34; Challenge.lean read for every statement and definition).

## 1. Every claim and its source

| Claim in the paper | Source (checked) |
|---|---|
| 28 symbols of the 1977 table, captions, edges, fractions | Goldberg 1977 pp. 100-103 (library PDF, text layer + page images; key cells at 600 dpi) |
| Constructions §§3-10, quotes (p. 99 methods, Euler rule, Steiner types; §11 "no assurance") | 1977 text, pdftotext of the library copy, sentences of Table 3 seen on 600 dpi page images (pp. 104, 105, 106) |
| 6-XXI, "frustums of rhombic pyramids", seven-cube cluster, bow-tie layers | Goldberg 1980 pp. 375-377 |
| Clam, its halves, 5-XV "seems to be new", diamond-seven | Goldberg 1976 §§2-5 |
| 26 rebuilt, 108 checks, 106 agree, 2 differ (6-XIV edges and its V = E - 4) | data/hexahedra.json recounted 9 Dec (edges 26, V 26, six faces 26, fraction 23, name 7) |
| 6-X caption = "1/3 of cube" (MATCH) | 600 dpi render of p. 101 (pdftoppm -r 600), denominator a clear 3; 6-VI's 4 on the same page for comparison. Study script, data, README corrected in this commit |
| Text misstatements (6) and scope (2) | run log CHECK lines 317-330 (study) |
| 16-faced with rho = 1/3: volume 73/9, D != 0 (lengths 4 sqrt66/3, 6 sqrt2; ratio^2 44/27; cos 2T1 = -239/289) | run log line 327; argument re-derived in the paper |
| seven-faced part = half of rhombohedron (-1,1,1),(1,-1,1),(1,1,-1); (6-XIII)+(6-XIV) = special 5-IV | run log lines 328-329; Lean `goldberg6XIII_eq` |
| TRD hexahedron = 6-II-0 (p, q, s = sqrt3/6, 1/2, sqrt2/2) | run log line 316 (_extra_checks); Part I Corollary 3 parameters |
| Theorem 1 ranges, routes, theorem names | Challenge.lean of the local entry; LEAN.md Part II tables |
| 78/78 axioms, no sorry/native_decide, comparator 3 kernels, con-ron 45,977 decls, negative copy (6-XI m<2) rejected | LEAN.md "milestone 2 (second part)" (gate job hexa-gate2) |
| Mirror reductions (6-VIII a<-1 -> -1-a; 6-X arc between mirrors through (2,-1,-1), (1,1,-2); 6-XI m -> -m; 6-XVII t -> -t) | derived for this draft: coordinate swaps are symmetries of the rhombohedron (r,s,s) cyclic; x -> -x of the clam; y -> -y of the double pyramid. Not in Lean (stated so) |
| Chirality (10 chiral), certificates, Dehn zero | data/hexahedra.json `certificate.achiral`, `dehn` |
| 16-faced cell = triakis truncated tetrahedron, diamond Voronoi cell | web (Wikipedia, seen 9 Dec); study exact equality with the Voronoi cell |

## 2. Discrepancies, classified

Copy: Springer scans (bilevel CCITT, 240 ppi for 1976/1977, 300 ppi for 1980; `pdfimages -list`), the only copy held.
Table 3 rows: 6-XIV "12 edges" B (clear, p. 102 seen); 6-III symbols A; 6-VI/6-X symbols A; four-part "face diagonals" B;
6-XII vertex list B; cap height 1/3 B; "5-III" for 5-IV B; scope: 6-VII/6-XIII singular, 6-XVIII one plane.
Not a discrepancy: 6-X "1/3" (first misread). The OCR text layer gives "½" for 6-X: the text layer is not used for cells.

## 3. Prior art (9 Dec searches, summaries)

1. "Goldberg "space-filling hexahedra" 1977 correction OR error OR erratum": MaRDI record, MathWorld, Springer record of 1980 (author misspelt "Gollberg" in metadata). No erratum.
2. "space-filling hexahedra formal proof Lean OR Coq OR Isabelle ...": AFP Cube_Dissection, arXiv 1706.10269, Keller (Lean 3), MathWorld, Wikipedia. Nothing on Goldberg's hexahedra.
3. "Goldberg 16-faced space-filler truncated tetrahedron caps diamond Voronoi cell height": Wikipedia triakis truncated tetrahedron (+ honeycomb). No cap-height statement found.
Part I's 6 Dec searches cited. Result: "we found no earlier ..." (never "first").

## 4. Concordance crosscheck (crosscheck.py hexahedr, 6-II-0, trapezo-rhombic, 16-faced, seven-cube, clam, Sommerville, diamond-seven, truncated octahedron, goldberg)

- #129 (Part I): 5-II-1 = half of 6-II-1; TRD trapezoid pyramid = 5-II-0 -> Corollary 5 here. Cited.
- HexOct book (TRD centre pyramids): cited at Corollary 5.
- #115: covering argument; cited at point of use (via Part I).
- #113 Dehn Canon, #126, #127: not needed beyond the prior-art line (Occam).
- No other earlier paper treats Goldberg's hexahedra.
- To record at release: Theorem 1, Theorem 2, Propositions 3, 4, 6, Corollary 5.

## 5. Scope list

| Item | Home | In Part II? |
|---|---|---|
| 26 rebuilt hexahedra, Theorem 1 | Part II | yes |
| 6-XX-0 (ours) | Part II, marked | yes (status box decision a) |
| 6-XX-1, 6-XX-2 | not reconstructable | Unknowns only |
| table/text corrections | Part II | yes |
| 16-faced solid as printed (Prop 4) | Part II | yes (decision b) |
| TRD hexahedron = 6-II-0 | Part II | yes, Corollary (decision c) |
| 5-XV, diamond-seven, clam as such | Part I/III objects | parents only, one line |
| heptahedra, octahedra slices | Parts III-IV | out |

## 6. Fix-before-read

Banned phrases (print.mjs BAN), no machine names or paths, one credit line, × for multiplication, figcheck, status box
holds every draft item. Figure: `figures/RENDER-goldberg-26-hexahedra.png`, made on the compute host with the study's
`scripts/render_pentahedra.py` (PREFIX=6-, EXPECT=26) from data/hexahedra.json with labels = Goldberg's name (caption up
to the first comma; 6-XX-0 "(our reconstruction)"; 6-XXI "Frustum of a rhombic pyramid (1980)"); looked at: 26 panels.
