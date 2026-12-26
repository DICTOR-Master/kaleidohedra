# #134 Part II — Version 2 synthesis checklist (26 Dec 2026)

Every demand on Version 1 text (RECHECK-LEDGER.md; DICTO's messages of 26 Dec), each with the fact it now rests on.
A line is ticked only when the paper text and the Lean README say the same thing.

## From the ledger "MISLEADING TEXT" list
1. 6-XIV "11 edges, not 12" blamed on the caption -> text/drawing swap: text names the triangle-cutting (12-edge) piece 6-XIII; drawings p102 draw 6-XIII with 11 edges, 6-XIV with 12; table prints 12 for both; one printed 12 is wrong under either naming. We follow the text. [abstract, intro, Fig 1 caption, Thm 2, Table 3 row, Fig 10, Sec 6, Sec 8, README]
2. Docstrings of goldberg6XIII / goldberg6XIV: done in Lean (both naming readings).
3. "6-XX-1 and 6-XX-2 cannot be rebuilt" -> both rebuilt from drawing + caption; Lean goldberg6XX1_fillsSpace, goldberg6XX2_fillsSpace, every member; direct copies goldberg6XX1_direct (achiral), goldberg6XX2_direct (proper motions). [abstract, intro, fence, Table 1, Sec 2 para, Fig 2, Thm 1, Table 2, Sec 5, Sec 6, Sec 8]
4. 6-XX-0 "¼ of square prism not reproduced" -> holds: 6-XX-0 is the end member a = H of 6-XX-1 (similarity ratio √2; Lean goldberg6XX0_eq_image, goldberg6XX0_map_dist). "Our reconstruction" -> "rebuilt from the drawing; Goldberg's family". [Table 1, Sec 2, Fig 1/4/6 captions, Thm 1, Table 2/4]
5. "six misstatements" rechecked against drawings: §4 symbols exchanged, §4 "face diagonals", §6 vertex list = slips that his own drawings correct; §3 (four cuts named, two drawn), §7 cap 1/3, §10 5-III stand.

## Table 3 rows
- 6-XIV row: as item 1. Class A (contradicts his drawings), not a caption misprint claim.
- §4 6-VI/6-X exchanged: slip in the text; drawings show his intent.
- §4 face diagonals: slip of one word; drawing shows the part with cube edges.
- §6: slip; drawing (about 8 corners) and caption (12 edges, 1/24) agree with the corrected part.
- §7, §10, §3: stand.
- Scope 6-VII/6-XIII: now exact and in Lean (cutPiece_*/rhombCut_*): for -1 < a < 0 six faces only at a = -1/2 (else at most seven; 9 V, 14 E); exactly six at a = -1/2, a = 0, a = -1 and for a > 0; the boundary a = 0, -1 (6 V, 10 E) was missed in v1. 6-XIII a single shape (proved).
- Scope 6-XVIII: stands.

## Lean steps since Version 1 (entry versions 2 and 3, released together with paper v2)
- Mirror members in Lean: goldberg6VIIIneg, 6-XI m<0, 6-XVIIneg, 6-III-1 k<0, 6-X arcs A/B/C, goldberg6IIIWide (k m >= X) + image statements.
- Prop 6 in Lean: ten chiral at representatives, 6-XVII every t, sixteen achiral for every member; 6-VIII a=1, 6-XIV a=-1/2.
- Thm 2 counts in Lean at representatives (goldberg_table, goldberg6XIV_edges, goldberg6III_cases, cubeDiagonalPart_faces, truncOctPart_edges); fractions (goldberg_fractions, halves, third, truncOctPart_not_fraction).
- Recheck: 6-XX-1, 6-XX-2, link, cut scope, hull links, six faces, direct 6-XX-1/6-XX-2. 104 compared statements.
- Still not in Lean: Dehn invariants; Prop 4; Corollary 5 congruence; chirality away from representatives.

## 6-XX-2 facts to state exactly
- S(k,h), k,h > 0; six faces, 6 V, 10 E as drawn; volume (2k+h)/4 = ¼ of the square prism 1 x 1 x (2k+h).
- Four copies (two of each hand) form a square prism with oblique ends turned 90° (a twist segment, as 6-IV); four standing copies do not form a flat-ended prism.
- Drawing fit (camera of 6-XX-1, corner L corrected): D free 0.84 px; D centred 10.48 px. The drawing places D off-centre; D is his least accurate corner (also in 6-XX-1).
- Not claimed: the level-base reading (agent's 3b-3d not rechecked).

## Figures
- Fig 1: add 6-XX-1, 6-XX-2 (28 pieces). Fig 2: replace schematic with exact 6-XX-1, 6-XX-2 beside crops of his drawings. Fig 10: show the swap (both drawings, both pieces). Fig 4/6 captions: drop "our reconstruction". Fig 12: caption already states ρ = 1/4 corrected; check wording.

## Fixed status
- Header: Version 2, date, commit of entry v3 (after gate), new DOI on release.
- Comparator sentence: Version 2 numbers only after the gate on the pushed commit.
