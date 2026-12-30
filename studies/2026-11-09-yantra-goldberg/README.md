# Hexagram (Ṣaṭkoṇa) network on the smallest sphere: study 2026-11-09

**Conclusion: on the icosidodecahedron, the 20 triangles + their 60°-turned copies give 20 hexagrams on the Cleo-sphere circles
(20.9052°); the turned tips sit 5 round each pentagon centre (16.4722° from it) and close up as 12 pentagrams: one network.**
Status: picture + float checks (FINAL ok); exact values not yet derived.

DICTO asked (9 Nov) whether the known hexagonal yantra can make a network of a Goldberg sphere, as small as possible, maybe an
icosidodecahedron. Construction and pictures with Claude (Anthropic). The bare star-in-every-face pattern on polyhedra is known
(Hankin's polygons-in-contact method; Kaplan's Islamic star patterns on polyhedra); the Cleo-circle hexagram reading is ours.

- Red (up): the ID triangles; their sides lie on the ID's 6 great circles (the 6 decagons, classical).
- Blue (turned 60°): 30 great circles, each carrying two antipodal arcs.
- Violet (pentagrams through the turned tips): 30 more great circles, none shared with the blue ones. Total 66.
- Figure: figures/id-hexagram-network.png (A hexagrams only, B with pentagrams). Scripts: scripts/id_hexagram_net.py, gc_check.py.

LEADS: exact tip distance (16.4722°) and pentagram size in Q(√5); next sizes = Goldberg GP(1,1) (truncated icosahedron, 20 hexagons),
GP(2,0) (dual of the 81 sphere); which turn angle (not 60°) makes blue and violet share great circles (one continuous line network).

## Cleo sphere: do yantra lines run on as great circles? (DICTO 9 Nov, seen in Mandalaspheres)
scripts/cleo_lines.py, data/cleo-lines.log. Every yantra line is a great circle (gnomonic). Antipodal yantras share all their circles
(trivial, excluded). Scale λ = yantra size / Cleo incircle (app: λ = 1, top to a face corner).
- At the app's own scale λ = 1 the **t3 sides run on EXACTLY** into neighbouring yantras' t3 sides (16 pairs, 0.0000°): DICTO's
  observation is exact for t3. (Top-to-edge orientation: the t7 sides do the same.)
- Every other line family lines up only at its own scale (corner orientation): t1 base 0.548, t6 sides 0.678, t8 sides 0.725,
  t2 base 0.858, t5 sides 0.980, t2 sides 1.068, t3 sides again 1.411, t3 base 1.434, t4 sides 1.613 …; never two families at one scale
  except single cross pairs (t2 side / t9 base at 1.068, t4 side / t8 at 1.613). So one scale cannot make the whole network continuous;
  the 20-yantra layout carries one continuous family at a time. Paused for #43 (DICTO); next idea queued: diamond yantras (two Cleo-Icos).

## T5 TIE: 20-YANTRA AND THE C60 HEPTAHEDRON (30 Dec)
Tie T5 (DICTO 30 Dec, "yes to all ties"). Question: does the 20-yantra layout match the arrangement of the 20 C60 Heptahedra
(studies/2026-12-30-dodeca-icosa-heptahedra), so that the yantra's regions read off the pieces' outer faces or their cut lines
on the sphere; and do diamond yantras (two Cleo-Icos sharing a face) match pairs of C60 Heptahedra across a hexagon-hexagon
edge? scripts/t5_yantra_c60.py, results/t5_yantra_c60.out: 23 PASS, 0 FAIL, FINAL ok, 1.6 s on the compute host. Part A is
exact in Q(√5). Part B uses the DICTO Yantra GF1 from its stored 40-digit values (all 23 conditions re-checked, residual
4e-41). Every coincidence is below 1e-35 and every exclusion is a gap above 6e-4, so no decision depends on the precision.

The 20-yantra layout (Cleo sphere, #103 §11): one yantra in the inscribed circle of each face of the spherical icosahedron,
on the base of each of the twenty Cleo-Icos, top at a face corner (app). The circles have tan ρ = 1/φ² and touch at the 30
edge midpoints. "Diamond yantras (two Cleo-Icos)" has no recorded definition. Here it is read as two neighbouring Cleo-Icos
sharing a face, with their two yantras.

Results.
1. One piece under each yantra: PROVED, and it is not special to the C60 Heptahedron. Each C60 Heptahedron is a face cone
   (a Cleo-Icos cut by the C60), so the 20 pieces stand one under each yantra. Exact: the yantra's circle is the incircle of
   the piece's hexagon. All six hexagon sides touch it (distance² 1/3, tan² ρ = 1/φ⁴). The bottom point is the midpoint of
   the hex-hex side, where the neighbour's circle touches. The top point is the midpoint of the hex-pent side next to the
   top corner. CONTROL (pass): the DICTO Icosahedron Heptahedron's corner cut passes through the same TI points, so it draws
   exactly the same lines on the sphere. The match therefore belongs to the Cleo-Icos face cones (already found as skin 0,
   study 2026-12-29-close-packing-surfaces §5), not to the C60 piece's flat corners.
2. Yantra regions read off the pieces' outer faces or cut lines: EXCLUDED.
   (a) In its own face a piece draws six lines on the sphere: 3 icosahedron edges (its lateral planes) and 3 cut sides. All
       six touch the circle. Every yantra side is a segment with both ends in the closed disc, so its line cuts through the
       circle (largest distance from the centre 0.4683, t9 base, against 0.5). Hence no yantra line lies on any of the six.
       This proof holds for every admissible yantra, not only GF1.
   (b) Across the whole sphere, no yantra great circle is one of the 45 great circles of the C60 Heptahedra' edges (15
       mirror planes carry the hex-hex edges and lateral faces, 30 carry the hex-pent edges). Smallest sine: 0.0155 with the
       top at a corner, 0.0213 with the top at an edge.
   (c) No yantra line passes through a TI vertex, a pentagon centre or a hexagon centre. The only exact incidences are two.
       The t3 legs pass through the bottom point (with the top at an edge: the t7 legs through the top point). The nine
       parallel bases meet at their common point at infinity, which is the two-fold axis 90° to the side. Nearest miss: t5
       legs and a hex-hex midpoint, sine 6.7e-4.
   (d) The yantra's triangles reach the hexagon's boundary only at the top and the bottom. The t3 and t7 corners lie on the
       circle at 69.60° and 111.62° from the top, not at the contacts at 60° and 120°. With the top at a corner, the only
       pentagon fifth the yantra touches is the one at the top corner, and only at one point.
3. Diamonds match pairs of C60 Heptahedra: PROVED. There are 30 diamonds. In each, the two pieces share exactly one face,
   the lateral pentagon (centre, two pentagon centres, the hex-hex edge). They lie on opposite sides of it, and the
   half-turn about the edge midpoint swaps them. Pieces over faces that are not neighbours share at most the edge from the
   centre to a pentagon centre. When both yantras of a diamond have their bottoms on the shared edge, exactly the t3 legs
   run on, through that hex-hex edge midpoint (CONTROL, pass). The next closest pair of lines has sine 0.0146.
   CONTROL (fail): at scale 0.98 the bottom leaves the midpoint (sine 0.0067) and no lines coincide (closest 0.0080).
   Each yantra's bottom touches one side, so the diamonds whose t3 lines run on form a matching. At most 10 hold at once,
   one perfect matching of the 20 pieces across hex-hex edges. There are 36 such layouts (the perfect matchings of the
   dodecahedron graph, which agrees with the known count). Up to all 120 symmetries they fall into 2 classes (orbits 6 and
   30). Under the 60 rotations there are 3 classes (6, 15, 15: the 30 split into a mirror pair). The app's orientation has
   8 such diamonds (16 coincident line pairs, 9 Nov).
4. OPEN: a single yantra drawn on a whole diamond (the 60-120 rhombus of two faces). This needs DICTO's definition of a
   diamond yantra, which is not recorded. Until then the row stays parked under its own trigger.

In short: the two meet only through the face cones. The yantra sits inside the C60 Heptahedron's hexagon, touching it at
the top and bottom, and a diamond is a pair of pieces sharing a lateral pentagon, with the t3 legs running on through the
hex-hex midpoint. No yantra region or line is drawn by the pieces' faces or cuts, and nothing on the sphere tells the
C60 Heptahedron from the DICTO Icosahedron Heptahedron. No figure was made, because no region link was found to show.
