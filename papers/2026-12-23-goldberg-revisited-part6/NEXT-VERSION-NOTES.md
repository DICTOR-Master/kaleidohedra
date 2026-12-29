# #141: for the next version (nothing released from this note)

## 1. Correction: 10-XXIII fills space (30 Dec 2026)

**What is wrong.** Sections 4.4 and 6 (and the row of Table 1) record the tiling of the eleven-faced cluster 74-74 of four 7-XXVII as open, and list 10-XXIII as without a machine-checked proof. Part V [6] had already proved that the cluster fills space: Lean `p5union0_fillsSpace` (P5Join.lean, certificate `p5u0Cert`: the eight symmetries of the central prism, lattice (2, −2, 0), (2, 2, 0), (0, 0, 4)); at f = 1/4 the corners of our cluster are exactly Part V's p5union0 (`p5u0Corners`). 10-XXIII is a half of that cluster through its axis. Sources: study 2026-12-23-goldberg-part6-decahedra, README sections "29 Dec 2026: 10-XXIII fills space" and "30 Dec 2026: 10-XXIII drawing (74-74 compared) and 8-XXXIX"; scripts/x23_halves.py (results/x23_halves.out, exact, FINAL ok); scripts/x23_drawinv.py (results/x23_drawinv.out, exact, FINAL ok). RECHECK-LEDGER entry of 29 Dec.

The quotes below are exact from paper.html (draft v2 of 28 Dec), HTML included.

**(a) Table 1, row 10-XXIII, column "Here".**
Old: `rebuilt (4.4); tiling open`
New: `exact (4.4); Lean (Part V entry version 2, pending)`

**(b) Section 4.4, after "the half-turn exchanges them."**
Old: `Whether the cluster fills space is open here: it joins copies of 7-XXVII of both hands, so it is not four tiles of Part III's tiling of 7-XXVII, and the searches of Section 6 found no tiling of it. Goldberg's table counts 10-XXIII as a space-filler; we have not confirmed it.`
New: `The cluster fills space, as Part V [6, §4.9] proves: at <i>f</i> = ¼ it is Part V's union of four eighths, whose tiling is checked by the kernel (<code>p5union0_fillsSpace</code>); for every 0 &lt; <i>f</i> &lt; ½, the eight pieces of Part III's tiling of the cube (quarter-turns about <i>z</i>, half-turns about <i>x</i>), reflected in the faces of the cube, tile space, and grouping each tile with its images in the two cube faces that its motion carries <i>x</i> = 1, <i>z</i> = −1 to partitions that tiling into copies of the cluster. The cluster has the mirrors <i>x</i> = 1, <i>z</i> = −1 and the half-turn (2 − <i>x</i>, <i>y</i>, −2 − <i>z</i>) about its axis {<i>x</i> = 1, <i>z</i> = −1}. Seen along the axis its corners lie only in the directions of the planes with normals (1, 0, −1), (1, 0, 0), (1, 0, 1), (0, 0, 1), so these are the only critical planes, and one plane in each open sector gives the complete list of halves through the axis (x23_halves.py, exact, at <i>f</i> = 1/8, 1/6, 1/4, 1/3, 3/8): normal (1, 0, 0): 125-44 (two 7-XXVII); (0, 0, 1): 135-54, 9-XXI; (1, 0, ±1): 143-36, Goldberg's 8-XXXIX; (<i>a</i>, 0, <i>b</i>) with 0 &lt; |<i>b</i>| &lt; |<i>a</i>|: 153-46, 9-XXII; 0 &lt; |<i>a</i>| &lt; |<i>b</i>|: 10144-48, 10-XXIII, with ten faces (one heptagon, one pentagon, four quadrilaterals, four triangles), 20 edges and twelve corners, half the volume of the cluster. The half-turn carries the cluster onto itself and turns the normal of every such plane over, so each half fills space (Section 3). In Lean, the half <i>x</i> − 2<i>z</i> ≤ 3 at <i>f</i> = ¼ by <code>fillsSpace_half</code>, as for 9-XXII in Part V: <code>goldberg10XXIII_fillsSpace</code> (Part V entry version 2, pending). <i>Drawing</i>: not matched. Goldberg's figure is a view of the cluster near its axis (the two apexes on one vertical, his two Y junctions at the corners (1, 1, 0) and (1, 1, −2)), but drawn with other proportions: the two edges parallel to the axis and the segment between those two corners are ½ of the apex span for every <i>f</i>, and every parallel view keeps that ratio; drawn 0.593, 0.537, 0.571 (x23_drawinv.py, exact). His cluster has lower caps, as in the bee-cell drawings 10-XII to 10-XVII; its best fit (3.68 px) has no margin over the halves 9-XXII (3.73 px) and 8-XXXIX (3.88 px) fitted in the same way.`

**(c) Section 6, Known (1) and (2).**
Old: `fourteen fill space, in Lean for every plane of their families (Theorem 1); 10-XI, a half of 13-I, fills space (Lean, one member of 13-I); 10-XXIII waits for a tiling of its parent. (2) The parent 12-VI-0 fills space (Proposition 2), and the cluster of four 7-XXVII is rebuilt.`
New: `fourteen fill space, in Lean for every plane of their families (Theorem 1); 10-XI, a half of 13-I, fills space (Lean, one member of 13-I); 10-XXIII, a half of the cluster of four 7-XXVII, fills space (Section 4.4; Lean at one member, Part V entry version 2, pending). (2) The parent 12-VI-0 fills space (Proposition 2), and the cluster of four 7-XXVII is rebuilt and fills space (Part V [6]).`

**(d) Section 6, Unknown: the whole paragraph that begins**
Old: `<p><i>10-XXIII</i> is a half of 74-74, the cluster of four 7-XXVII, which we rebuild exactly; its tiling is not proved. Searched (cluster_lattice.py, cluster_search2.py, exact): ` … ` Tilings that mix both hands otherwise were not searched.</p>`
New: delete the paragraph (10-XXIII is no longer unknown; its tiling is in Section 4.4). The searches (a) to (c) stay true but searched for a tiling that Part V had already given; they are not kept.

**(e) Section 6, last line.**
Old: `<p><i>Machine-checked proofs</i>: 10-XXIII (no tiling of its parent known here). <i>Completeness</i> of the list: open, and not addressed.</p>`
New: `<p><i>Completeness</i> of the list: open, and not addressed.</p>`

**(f) Theorem 1, proof: the same cluster, stated wrongly.** The proof lists the cluster among the parents that fill space although the theorem does not name 10-XXIII and Section 4.4 calls the tiling open; and Part III's tiling of 7-XXVII has one hand, so the cluster is not "placed as in its tiling".
Old: `and the cluster of four 7-XXVII as a union of four copies of 7-XXVII placed as in its tiling [4].`
New: `and the cluster of four 7-XXVII by Part V [6, §4.9] (Section 4.4).`
To decide at the version (DICTO): whether 10-XXIII joins Theorem 1 (statement: "The decahedra 10-II, 10-XII to 10-XXII, 10-XXV and 10-XXVI" → add "10-XXIII (at one member in Lean)") or stays as a proposition after Section 4.4, as 10-XI is to be decided. Whichever is chosen, these follow it: the abstract ("Fourteen of them are the ten-of-diamonds or a half, third or quarter of a solid that fills space"), Contributions item 1 ("fourteen decahedra of the 1982 table shown to fill space"), the paragraph before the Contributions list, and the gallery caption.

**Lean.** `goldberg10XXIII_fillsSpace` and `goldberg8XXXIX_fillsSpace` are in version 2 of the Part V entry (branch v2-halves, commit 2654431, not public yet; full build and comparator pending). Cite by that entry once it is public; until then "(Part V entry version 2, pending)".
