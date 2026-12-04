# #127 release changes: the referee's findings (4 December 2026)

DICTO: "read ok", "maybe a fable final check". The check found the points below; each change is only what the finding names.
Draft PDF rebuilt: papers-to-read/12-DRAFT-127-one-piece-every-diamond-stacking.pdf. Numbering is the referee's.

## A1. Section 3, the index of the construction (checked against Lean `G2_succ` in lean/DictoStacking/TwoSided.lean: `G2 w M (m + 1) = if w m then (turn (M m)).trans (G2 w M m) else G2 w M m`, slab 1 = `0 ≤ s ≤ 4` fixed; and every_word.py's header: "for each plane P_m with letter h, turn everything above P_m")
- Construction. BEFORE: "Move layer m by g_m, where g_m = g_{m−1} if w_m = c and g_m = g_{m−1} R_m if w_m = h; in words, …"
  AFTER: "Move layer m (the slab 4m − 4 ≤ s ≤ 4m, below the plane s = 4m) by g_m, where g_1 is the identity, g_{m+1} = g_m R_m if w_m = h and g_{m+1} = g_m if w_m = c; in words, …"
  (The anchor "g_1 is the identity" is the Lean's: slab 1 stays where it is.)
- Proof of Theorem 2. BEFORE: "this pair is the pair of the regular tiling when w_{m+1} = c, and the regular pair with the upper layer turned by R_{m+1} when w_{m+1} = h."
  AFTER: "this pair is the pair of the regular tiling when w_m = c, and the regular pair with the upper layer turned by R_m when w_m = h."
- Checked, unchanged: Theorem 2 (b) (plane s = 4m eclipsed exactly when w_m = h); "layers m and m + 1" at the plane s = 4m; the bond levels 4m ∓ 3/2 and core levels 4m − 5/2, 4m − 3/2; Proposition 4's "own two planes" (planes m − 1, m of layer m) and the seven-plane window; Figure 1's caption (no index; colour = letter of the plane below, as render_figures.py does: layer m takes the letter of plane m − 1).

## A2. Conclusion
- BEFORE: "and whether the other four DICTO Heptahedra have free planes of their own."
  AFTER: "and whether the five DICTO Heptahedra have free planes of their own."

## A3. Section 7 and Contributions (5): the search scope (search record: studies/2026-11-30-heptahedron-spacefiller/README.md, 1 Dec: 36675 placements, table 61, "Numerical (floating point, rechecked)"). Theorem 5's statement unchanged.
- Hook. BEFORE: "A search of every way of doing it found exactly one, and that one fills space by itself."
  AFTER: "A numerical search of 36,675 such placements found one, and it fills space by itself."
- Text. BEFORE: "A search of 1 December over 36,675 face-to-face placements of three pieces found exactly one convex union."
  AFTER: "A numerical search of 1 December (floating point, rechecked) of 36,675 face-to-face placements of three pieces drawn from a table of 61 heptahedra found one convex union. The solid and its tiling are exact (Theorem 5); we do not claim that it is the only one."
- Contributions (5). BEFORE: "The one convex union of three heptahedra of the triangular bipyramid: an 11-faced solid that fills space (Theorem 5)."
  AFTER: "A convex union of three heptahedra of the triangular bipyramid, found by a numerical search of 36,675 placements: an 11-faced solid that fills space (Theorem 5)."

## B1. "by closed walks" (as in the abstract and Section 5)
- Introduction (4). BEFORE: "where diamond's own network does not: only six sets …"
  AFTER: "where diamond's own network does not by closed walks: only six sets …"
- Conclusion. BEFORE: "where diamond's atoms cannot (Proposition 4)."
  AFTER: "where diamond's atoms cannot by closed walks (Proposition 4)."

## B2. Proposition 4 (c)
- BEFORE: "(c) which set a piece has is decided by the letters of the four planes nearest it, its own two and the next one on each side."
  AFTER: "(c) which set a piece has is decided by the kind of piece (H or H′) and the letters of the four planes nearest it, its own two and the next one on each side (Table 1)."

## B3. Table 1 (new, Section 5, after the proof of Proposition 4)
- 16 patterns of the four nearest planes (plane below, own two, plane above) × the two kinds → the value set, copied from the study README's table (Lean `tbl`, `vals_eq`), which agrees pattern by pattern with every_stacking.out (sets over the middle layer). Caption: "Table 1. Proposition 4 (b), (c): the counts (pieces at distance 2; closed walks of lengths 3, 4) at a piece, by the letters of the four planes nearest it (lowest first: the plane below, its own two planes, the plane above) and its kind. The regular set is (33; 18, 334); every piece touches 10 pieces."
- Proof, cited. BEFORE: "The table of results gives (a)–(c) (every_stacking.py, FINAL ok)."
  AFTER: "The table of results gives (a)–(c) (every_stacking.py, FINAL ok); split by the kind of piece it is Table 1, which the Lean proof computes in the kernel and which agrees pattern by pattern with that table."

## B4. Proposition 3: what the entry holds (entry README: "the entry proves the set statements …; in the library the shares are shoelace areas of certified vertex cycles, not measures")
- Heading. BEFORE: "(the letter at the triangles; machine-checked, the shares by exact computation)"
  AFTER: "(the letter at the triangles; the set statements machine-checked in the Palomar entry, the shares 1/7 and 6/7 as exact shoelace areas in the Lean library)"
- Status box (3). BEFORE: "Proposition 3 as set statements (whole triangles at h, a triangle inside a pentagon at c), the shares 1/7 and 6/7 as exact shoelace areas of certified polygons (not as a measure);"
  AFTER: "Proposition 3: the set statements (whole triangles at h, a triangle inside a pentagon at c) in the entry; the shares 1/7 and 6/7 as exact shoelace areas of certified polygons in the Lean library (FaceShare), not in the entry and not as a measure;"

## B5. Section 6 and Contributions (4)
- Section 6, added after "(walks_box.py, FINAL ok; a piece near the rim falls short, as a control).":
  "So the two independent counts agree to n = 6 (pieces at distance n) and n = 10 (closed walks); the later terms rest on the rule method alone."
- Contributions (4). BEFORE: "and four new number sequences, counted two independent ways (Section 6)."
  AFTER: "and four new number sequences, whose terms to n = 6 (pieces at distance n) and n = 10 (closed walks) were counted two independent ways (Section 6)."

## B6. Introduction: Theorem 5 in "New" and the Contributions line
- New, added as (5) after "(Section 6)": "(5) three heptahedra of the triangular bipyramid, pieces of the #126 kind (cut from the bipyramid's centre), not the regular piece, make a convex 11-faced solid that fills space by itself (Theorem 5)."
- BEFORE: "Contributions: … Proposition 4 and the sequences (Sections 5, 6)."
  AFTER: "Contributions: … Proposition 4 and the sequences (Sections 5, 6), Theorem 5 (Section 7)."

## B7. Proof of Proposition 1: the vertex list (every_word.py's Hv: O and (2X_c + X_d)/3, d ≠ c, d = 0 giving 2X_c/3)
- BEFORE: "The vertices of H are O and the points (2Xᵢ + Xⱼ)/3; … (the least, −4, at (2X₃ + Xⱼ)/3 for j ≠ 3)."
  AFTER: "The vertices of H are O, the points 2Xᵢ/3 and the points (2Xᵢ + Xⱼ)/3 for i ≠ j (10 vertices); … (the least, −4, at 2X₃/3 and (2X₃ + Xⱼ)/3 for j ≠ 3)."
  (Bound kept: s(2X₃/3) = −4.)

## B8. Section 2, second paragraph: deleted
- DELETED: "Built outward from a solid's centre, skin by skin, by pit filling, the pieces fill space solidly as they go: after d skins every parallelepiped of a piece and its flip up to level d − 1 is complete, so a build is 100% filled inside its last skin, and only that skin leaves pits, which the next cycle fills (DICTO; [2], Theorem 7)."

## B9. Credit line (meta block)
- BEFORE: "DICTO: the proposal (a proper heptahedra and diamond stacking), the DICTO Heptahedra, the axis rule and the building by turns, the proposals to build the TRD and to ask whether every site hears the same. Proofs, computations and drafting with Claude (Anthropic)."
  AFTER: "DICTO proposed a proper heptahedra and diamond stacking, the axis rule and the building by turns, the question whether every site hears the same, and the question whether the three-heptahedra solid builds anything (Theorem 5). Proofs, computations and drafting with Claude (Anthropic)."
  (The last item is DICTO's question of 3 Dec, "can this solid build anything?", study 2026-12-03-three-piece-solid.)

## B10. Section 8 and references
- Goldberg's span. BEFORE: "Goldberg's papers on space-filling polyhedra of 6 to 16 faces, 1976–1982 [6, 7, 9]"
  AFTER: "… 1976–1982 [6, 7, 9, 11]"; new reference
  "[11] M. Goldberg, Several new space-filling polyhedra, Geom. Dedicata 5 (1976) 517–523; On the dodecahedral space-fillers, Geom. Dedicata 10 (1981) 79–89; On the space-filling octahedra, Geom. Dedicata 10 (1981) 323–335; On the space-filling decahedra, Structural Topology 7 (1982) 39–44; On the space-filling enneahedra, Geom. Dedicata 12 (1982) 297–306."
  (From studies/2026-12-03-goldberg-prior-art "Sources read"; "6 to 16 faces": the largest listed is 16-I, 1979.)
- [2]. BEFORE: "Paper #126, Version 1, 1 December 2026, DICTO DOI: 10.5281/zenodo.24698638."
  AFTER: "Paper #126, Version 2, 3 December 2026, DICTO DOI: 10.5281/zenodo.24769694."
  (Checked in the released Version 2 (commit e72d02413): Theorem 1 "the regular piece" and Corollary 2 "every tetrahedron" as cited; Theorem 7 is no longer cited after B8.)
- The SAT search (no published paper holds the RT pyramids SAT; the Concordance points to the study only), reworded:
  BEFORE: "the exact SAT search used for the triacontahedron's pyramids (one Boolean variable per placement; orientations from the cube group) finds a tiling by two copies."
  AFTER: "an exact SAT search (one Boolean variable per placement; orientations from the cube group; the code of DICTO's study of the triacontahedron's pyramids, k-research studies/2026-11-21-rt-pyramids-sat) finds a tiling by two copies."

## B11. Theorem 5 (b): the coordinates (three-piece-solid scripts/kinds3.py: corners 9·(1,1,1), 9·(1,−1,−1), 9·(−1,1,−1), 9·(−1,−1,1))
- BEFORE: "(b) With the coordinates scaled by 9 every corner is an integer point; on the torus …"
  AFTER: "(b) In the integer model, the bipyramid of edge 2√2 (one of its tetrahedra with corners (1, 1, 1), (1, −1, −1), (−1, 1, −1), (−1, −1, 1)) scaled by 9 (edge 18√2), every corner is an integer point and the solid has volume 1728 (= 2√2/27 × (18√2)³). On the torus …"
  (Edge-1 results unchanged: volume 2√2/27, pieces 2√2/81; 1728 = 2√2/27 × 11664√2, so 2 × 1728 = 3456 as stated.)

## C (small ones)
- Meta line. BEFORE: "… studies/2026-12-02-hepta-diamond-stacking (fixed commit at release) · Part of …"
  AFTER: "… studies/2026-12-02-hepta-diamond-stacking · Part of …"; status box adds "(9) The scripts link in the meta line gets a fixed commit at release."
- Figure 1 cited. BEFORE: "one for each word, among them" AFTER: "one for each word (Figure 1), among them"
- Figure 2 cited. BEFORE: "they meet whole exactly in the h planes." AFTER: "they meet whole exactly in the h planes (Figure 2)."
- [5]. BEFORE: "DICTO, The Hexagonality Law and the Fibonacci Stacking, DICTO DOI: …"
  AFTER: "DICTO, The Hexagonality Law and the Fibonacci Stacking, Paper #69, Version 2, 28 October 2026, DICTO DOI: …"
- Core hexagons. BEFORE: "two cores bonded when they share a hexagon." AFTER: "two cores bonded when they share a hexagon face of the core."
  (Only this defining sentence; the other uses of "hexagon" are the bond's whole shared hexagon or the piece's one hexagon face and read correctly.)

## Grep after the changes
"DICTO asked", "in plain words", "every way": none. "The one": none (Figure 1's caption keeps "the one regular heptahedron", meaning the single piece). "DICTO Heptahedra": the Introduction ("the five DICTO Heptahedra there") and the Conclusion ("the five DICTO Heptahedra"), both #126's five; "DICTO Heptahedron T" in the Introduction and status box (1); [2]'s title.
