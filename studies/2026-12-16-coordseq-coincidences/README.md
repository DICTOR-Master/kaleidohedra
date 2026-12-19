# Coordination-sequence coincidences between polytypes (DICTO 16 Dec 2026: "Do we know why the 8H and 4H are the same, are there
# other similar instances?")
Pilot (scripts/coinc.py, period <= 8, n <= 40, results/coinc_p8_n40_2026-12-16.txt): 15 polytypes, 53 distinct sequences, 11 shared by
atoms of two or more DIFFERENT polytypes. Examples: 4H h = 8H middle c (A403005); lonsdaleite (2H) = 4H c = c atoms of 6- and 8-layer
types (A008264 family); 6H-type ABABAC h = ABACBC c; several 8-layer coincidences. So the 8H/4H equality is not isolated.
Why: not known to us yet (equal to n = 40-200 only, not proved). To check first: O'Keeffe 1991 (Chem. Mater. 3, 332-335), which
characterizes SiC polytype sites by coordination sequences and may state such coincidences. Job coinc-p12 (period <= 12, n = 60) running.
Prior art found 16 Dec (not opened, Springer): a Russian paper computing Θ series of SiC polytypes, whose expansions give the
coordination sequences of the nonequivalent sites and relate them to local site symmetry: https://link.springer.com/article/10.1134/1.1130748
(to identify authors/year and read if a free copy exists). O'Keeffe 1991 itself: no free copy found yet.

## Why? First tests (16 Dec, DICTO: "can we test why with our app models?")
- scripts/profile.py: the 4H hexagonal atom and the 8H middle-cubic atom have the SAME number of atoms in EVERY atomic layer at every
  distance n <= 30 (lower atom vs lower atom, upper vs upper; lower vs upper equal after reflection). So the equality is slab by slab,
  not a cancellation between layers, although the stackings differ from the 3rd bilayer out (4H up: c h c h ..., 8H up: c h c c c h).
- scripts/layer_rule.py (period <= 8, n <= 16): the count in layer j is fixed by the h/c word of the bilayers between, and the start
  bilayer's own label and the end bilayer's label do not matter; at n <= 16 many inner words give the same column.
- scripts/nearest_h.py (period <= 9, n <= 40): the distances to the nearest hexagonal bilayer above and below are NECESSARY (no
  sequence occurs with two different distance pairs) but NOT sufficient (17 distance pairs carry more than one sequence). So farther
  hexagonal layers matter, in a coarser way than the full word. Rule not found yet. Both 4H-h and 8H-middle-c atoms have their nearest
  hexagonal bilayers at distance 2 above and below and are not hexagonal-adjacent themselves.
Render (DICTO 16 Dec: 'render both atoms shell by shell'): renders/shells.html, figures/shells-two-atoms.png, reading folder shells-two-atoms-1612-1044.pdf; shells n <= 6 coloured by distance, with atoms-per-layer tables (identical).
Survey period <= 12, n <= 60 (job coinc-p12, FINAL ok; results/coinc_p12_n60_2026-12-16.txt): 102 polytypes, 905 distinct sequences,
124 shared by atoms of two or more different polytypes. Controls reappear (4H h = 8H middle c; lonsdaleite family).
Heptahedra test (DICTO idea): pilot on 4H done (results/hepta_contacts_pilot_4H_2026-12-16.txt): in #127's one-piece tiling the hexagon
contacts reproduce the atom sequences (control passes); the full contact network (10 contacts per piece) has two sequences in 4H,
1,10,38,91,178,... at the pieces whose atoms are hexagonal-layer (A403005) and 1,10,39,99,188,... at the others. 8H: job hepta-contacts.

## Shell SHAPES (DICTO 16 Dec, confirmed: shell counts across stackings -> parent structures of the Platonic solids)
scripts/shell_solids.py places the atoms (bond 1; rise 1/3 and run sqrt(8)/3 for the oblique bonds) and gives each shell its hull.
Pilot (2H, 3C, 4H; n <= 4; results/shell_solids_pilot_2026-12-16.txt; float, no claim yet):
- shell 1 is always the regular tetrahedron; shell 2 (12 atoms) is the CUBOCTAHEDRON at an atom of a c layer and the TRIANGULAR
  ORTHOBICUPOLA at an atom of an h layer (10 and 8 of the 18 atom kinds): the letter h/c is the shape of shell 2.
- regular octahedra (edge = layer spacing) first appear among the atoms of shells 0..3; regular tetrahedra throughout.
- the coincidence pair 4H h / 8H middle c: equal COUNTS in every layer, but equal SHAPES only up to shell 3 (lower atom) and shell 2
  (upper atom). The coincidence is combinatorial, not a congruence of neighbourhoods: input for the rule paper.
Next: cubes (edge = layer spacing x sqrt2) among the atoms; every coincidence of the period <= 8 survey: first shell where shapes differ.

## DICTO 16 Dec: "cubes can form when two heptahedra meet at hexagons?!" (scripts/hexpairs.py, float pilot, RAD 4)
In #127's one-piece tilings, every pair of pieces sharing a whole hexagon (a bond): 3C 536 pairs, all convex, each an 8-faced solid with
12 corners, 18 edges, faces 2 triangles + 6 pentagons, all corners of degree 3 (602-(12)) - not a cube; 2H 277 such + 107 not convex;
4H 335 + 53 not convex (the non-convex pairs at the eclipsed h planes). Pieces share 1-4 hexagons, so these pairs do not tile on their
own. Cubes from two heptahedra joined at the hexagon belong to the half-cube heptahedron (#136, piece = half cube, cell = cube).
602-(12) is not in Goldberg's octahedra table (Part IV note).

## Stacked heptahedra, full result (job hepta-contacts, FINAL ok; results/hepta_contacts_4H_8H_2026-12-16.txt)
4H (545 pieces, 24 kinds) and 8H (929 pieces, 48 kinds), exact contacts, rules consistent and closed. The hexagon contacts give the atom
sequences in both (control). The pieces whose atoms carry A403005 (1,4,12,24,42,66,96,...): FULL contact network
4H: 1, 10, 38, 91, 178, 298, 452, 636, 854, 1099, 1376
8H middle c: 1, 10, 33, 78, 153, 253, 384, 546, 739, 962, 1213
All 144 atom-equal pairs: contact sequences DIFFERENT. The heptahedra see the difference that the atoms' bond counts hide (with the
shell shapes above: the coincidence is in the bond graph only).

## Cubes among the atoms (DICTO 16 Dec: "certain types of diamond and rare ices have cubic crystals"; scripts/atom_cubes.py, float pilot)
Cubes whose 8 corners are atoms: only of edge a = 4/sqrt3 bonds (the cell of cubic diamond / ice Ic oxygens). 3C: 8 cubes at every atom
(2 with the body diagonal on the stacking axis) - control. 2H (ice Ih, lonsdaleite), 4H (chch) and 9R (hhc): NONE. Every stacking with
two neighbouring c letters has cubes; the count at an atom (0..8) followed the five letters around its bilayer in every case seen
(e.g. ccccc 8, cccch 7, hccch 6, chccc 4, hcchc 3, cchcc at an h atom 2, hhchh 0). So the cubic cells sit exactly in the cubic
(c-c) stretches of a stacking, as in stacking-disordered ice. Full test (period <= 10): job cubes-rule.
Full test (job cubes-rule, FINAL ok; results/cubes_rule_p10_2026-12-16.txt): all stackings of period <= 10, 64 windows (5 letters x
lower/upper): no conflicts; cubes exactly where 'cc' occurs in the window; lower and upper atoms always equal. The table fits ONE
formula (checked on all 64 windows, 0 mismatches): with letters l(k-2) .. l(k+2) around the atom's bilayer k,
   cubes at the atom = 3 [l(k-1) l(k) = cc] + 3 [l(k) l(k+1) = cc] + [l(k-2) l(k-1) = cc] + [l(k+1) l(k+2) = cc].
3C: 3 + 3 + 1 + 1 = 8. Every neighbouring cc pair is a cubic stretch; it puts 3 cubes at each atom of its two bilayers and 1 at each
atom of the two bilayers beside them. Next: exact proof (the cube's corners lie in 4 consecutive bilayers; which corners need which
letters), then Lean like #127.
Correction to the shape survey: its first full run counted repeated words (ABAB = AB) as different stackings; rerun with primitive
words only (job shape-vs-count).
Why (scripts/cube_layers.py on 3C): every cube's 8 corners are atoms of one kind (all lower or all upper) in FOUR consecutive bilayers,
1 + 3 + 3 + 1, so a body diagonal is always across the layers. Four consecutive close-packed layers make such a cube iff they run
A B C A (three steps the same way round), i.e. iff the two middle layers are both c. An atom is the end corner of the cube over
bilayers k..k+3 (needs l(k+1) l(k+2) = cc) and of the one over k-3..k (needs l(k-2) l(k-1) = cc), and a middle corner of 3 cubes over
k-1..k+2 (needs l(k) l(k+1) = cc) and 3 over k-2..k+1 (needs l(k-1) l(k) = cc): this is the 1 + 3 + 3 + 1 formula. To write exactly
(and that no cube has another orientation) before any claim.

## CORRECTION (16 Dec 2026): the hexagon-pair test above joined the CORES, not the pieces
hexpairs.py took field 'C' (the core, a truncated tetrahedron with 4 hexagons), so its "8-faced solid 602-(12)" is two cores fused at a
hexagon, not two heptahedra. Redone with the pieces' own hexagonal faces (scripts/hexface_pairs.py): every hexagon shared by two
heptahedra joins them by POINT REFLECTION into a parallelepiped (8 corners, 6 faces): 3C 131 of 131; 2H and 4H 97 of 97 (51 in the
first orientation, 46 turned). Each heptahedron has one hexagon, so these pairs pair off the pieces: H + its point reflection =
parallelepiped (Part III, Lean M2a). In 3C its 6 face normals are of type (+-1,+-1,+-1): its face planes are 6 of the 8 face planes of
the stella octangula (DICTO's question), the missing pair parallel to the hexagon. With edges along (0,1,1), (1,0,1), (1,1,0) this is the
60-degree rhombohedron, the primitive cell of the fcc lattice: one regular octahedron + two regular tetrahedra (to confirm on the piece
coordinates exactly before any claim).
Heptahedra in the atom cubes (scripts/hepta_cubes.py, 3C pilot, 6 cubes): no whole piece inside a cube; 31-33 pieces cut by each cube,
the same fractions every time (0.0104 x3, 0.0417 x6, 0.0521 x6, 0.0703 x4, 0.1693 x3, 0.2109, 0.4792 x3, 0.5208 x3, 0.8437 x3, 0.875);
cover 1.0000 (control). The atom cubes are not unions of the #127 pieces.

## DICTO 16 Dec: "if we make cubes of the EKP into heptahedra, can they carry or rebuild the platonic solids?" (scripts/ekp_halves.py)
Cut each EKP cube through its centre perpendicular to a body diagonal: two half-cube heptahedra. The body diagonal is a 3-fold axis of
all five solids as placed in the cube (cube; tetrahedron on alternate corners; octahedron on face centres; Euclid's dodecahedron;
pyritohedral icosahedron), so each solid is halved into two congruent halves, one carried by each heptahedron.
- c join (point reflection, as in the cube): all five rebuilt.
- h join (turned 60 degrees, the eclipsed join of the stackings): the central sections are a regular hexagon (cube, octahedron,
  dodecahedron) and an equal-sided 12-gon (icosahedron), all unchanged by the 60 degree turn: their halves still meet face to face,
  giving turned ("gyro") solids, as the cuboctahedron becomes the orthobicupola. The tetrahedron's section is a triangle, NOT unchanged:
  its halves no longer match. Float survey; next: build the turned solids, convexity and faces, exactly.

## CORRECTION 2 (16 Dec 2026): the shell-shape pilot compared the wrong 4H atom
shell_solids.py's pair used ABAC bilayer 0, a c atom (counts 1,4,12,25,...), not the A403005 atom. The true pair, 4H h atom (bilayer 1
or 3) and 8H middle c atom (bilayer 3 or 7 of ABACBABC = chccchcc): equal counts in every layer, shapes equal at shell 1 ONLY - from
shell 2 on they differ (orthobicupola at the h atom, cuboctahedron at the c atom). The conclusion stands more strongly: the coincidence
is in the counts alone. Survey (job shape-vs-count, primitive words, period <= 8, n <= 8; results/shape_vs_count_p8_n8_2026-12-16.txt):
15 stackings, 190 atoms; cross-stacking pairs with equal counts to n = 8, first shell where shapes differ: 2 (432 pairs: an h atom with
a c atom), 5 (152), 6 (96), same to n = 8 (40, atoms whose surroundings agree beyond the reach).
EKP step 2 (scripts/ekp_gyro.py): the turned solids built. Rebuilt (c join): all five exact (control). Turned 60 degrees (h join): all
four whose halves still meet face to face (cube, octahedron, dodecahedron, icosahedron) give NON-CONVEX solids (the convex hull of the
union is larger than the union), and the tetrahedron too. Unlike the cuboctahedron, whose turned form (triangular orthobicupola) stays
convex, the Platonic halves turned on the hexagon plane fold inward: the turned solids are twisted, notched forms, not new convex solids.

## DICTO 16 Dec: chair/boat and the atom's own cell
- "is it to do with chair and boat atoms": yes: a c boundary = staggered bond, chair rings; h boundary = eclipsed bond, boat rings. The
  "nearest h" result = nearest boat rings. Test: do the numbers of chair and boat rings at each distance fix the shell counts?
- "another geometric structure subtly different to our heptahedrons ... more accurate": the atom's Voronoi cell: in cubic diamond the
  truncated tetrahedron with four shallow caps (16 faces, Goldberg's 16-I, "fundamental domain of the diamond crystal"); hexagon
  contacts = bonds, so hexagon-contact shells = atom shells by construction; the h-boundary cell is the changed (turned-cap) variant.
  DICTO: "sounds like what im trying to build with heptahedra". Tests: build the cells per stacking (control: hexagon contacts = bonds),
  full contact sequences 4H vs 8H, and 16-I = four T-heptahedra exactly.
- EXACT (scripts/cell_from_T.py, results/cell_from_T_2026-12-16.txt, FINAL ok): the Voronoi cell of an atom of cubic diamond (16
  corners, 16 faces: 4 hexagons facing the bonds + 12 triangles facing the second neighbours, volume 8 = Goldberg's 16-I) is exactly the
  union of four DICTO T-heptahedra (volume 2 each) meeting at the atom. Prior art to check (diamond Voronoi cell = triakis truncated
  tetrahedron is classical; the four-piece split: Conway-Torquato piece, credit). Next: the cells of the other stackings (the h-boundary
  cell), hexagon contacts = bonds (control), full contact sequences 4H vs 8H; can the h cell be built from heptahedra?
- Hand-over search (job handover, results/handover_2026-12-16.txt): seeded samples of valid hand-overs of the small tetrahedra
  (4H: 61 evaluated; 8H: counted then sampled): the A403005 pieces reach 202 different contact sequences in 4H and 244 in 8H, and
  NONE is common. Within this search no hand-over makes the 4H and 8H pieces' contacts equal. Bounded (samples, RAD 6): not a proof
  of impossibility. This supports the change of model: the atom's own cell (four T-heptahedra in cubic diamond, exact) instead of
  single heptahedra.

## Survey of every stacking of period ≤ 6 (job hepta-survey, survey report, no claim; results/hepta_survey_p6_2026-12-16.txt)
DICTO 16 Dec: "progress on heptahedra parallel counts with atoms?". All 22 primitive c/h words of length ≤ 6; for each #127 heptahedron
kind its atom sequence and full contact sequence to n = 8 (RAD 6, KMAX 8). Controls pass: every word's rules consistent and closed,
the hexagon rule consistent; c (cccc) gives one contact sequence for every piece, 1, 10, 33, 72, 127, 198, … (as #127).
- **Atom-equal never means contact-equal:** 176 pairs of pieces in different stackings have equal atom sequences; none of them has
  equal contact sequences (0). So the heptahedra's contact counts separate what the atom counts merge (to n = 8).
- **Contact-equal across stackings:** only four sequences, each shared by pieces of chhhh and chhhhh (e.g. 1, 10, 43, 102, 197, …),
  to n = 8 only; whether they part further out is open.

## Atom counts with the atom cell itself (job atomcell-counts, survey with floating Voronoi, no claim; results/atomcell_counts_p6_2026-12-16.txt)
DICTO 16 Dec: "atom counts using the new 16-sided shape?". scripts/atomcell_counts.py: for all 23 c/h words of period ≤ 6 (a word and
its reverse counted apart: cchchh and cchhch are one structure turned over), the Voronoi cell of every kind of atom, and two counts to
n = 8: through the faces on the bonds, and through every face. Control passes: in c the cell is the 16-I (12 triangles + 4 hexagons)
and the bond faces give the atom sequence A008253.
- **Only four cell shapes occur:** the 16-I (12 triangles, 4 hexagons; c); 14 faces (10 triangles, 4 hexagons); 11 faces (7 triangles,
  3 hexagons and one 9-gon on the bond along the stacking axis, in h, where the neighbours are eclipsed); 13 faces (9 triangles, 3
  hexagons, one 9-gon).
- **The bond faces reproduce the atom counts** in every stacking (e.g. h: 1, 4, 12, 25, 44, 67, 96, 130, 170).
- **Through every face the cells tell apart what the atom counts merge:** 164 pairs of atoms in different stackings have equal atom
  counts; only 2 of them have equal cell counts, and both are the same structure turned over (cchchh / cchhch). c: 1, 16, 66, 156, 286,
  456, 666, 916, 1206.
Next: the four cells exactly (as cell_from_T.py did for the 16-I), and whether heptahedra build the 11-, 13- and 14-faced cells.

## The atom cells, exact (job atomcell-exact, FINAL ok; results/atomcell_exact_p6_2026-12-16.txt)
scripts/atomcell_exact.py: the Voronoi cells in Fractions (frame (u, v√3, w√6), rational dot products), all 23 words of period ≤ 6,
212 cells. **Exactly the four shapes of the survey and no other:** the 16-I (12 triangles, 4 hexagons; 52 atoms), 11 faces (7 triangles,
3 hexagons, a 9-gon; 52), 14 faces (10 triangles, 4 hexagons; 54), 13 faces (9 triangles, 3 hexagons, a 9-gon; 54); every cell has 4
bond faces. Controls: the c cell is the 16-I; in every word the cells of one period fill its volume (the c- and h-type cells of mixed
stackings differ in volume; only their mean is the volume per atom).

**Render (16 Dec, DICTO "render the four heptahedra forming the 16 sided solid"):** figures/atom-cell-four-heptahedra.png (scripts/render_atom_cell.py, FINAL ok: pieces 2 each, cell 8, 12 triangles + 4 hexagons, each piece 7 faces).

**ALREADY PUBLISHED (found 16 Dec evening, my failure to check our own papers first):** the four cells, their dependence on two letters, their faces, corners and volumes are Theorem 1 of #131 (Four Cells Build Every Ice Stacking, 8 Dec, v2 9 Dec; ice oxygens = the diamond network). This job REPRODUCES #131 Theorem 1 independently; not new.

## The h atom cell IS the three-heptahedra solid (= #131 Theorem 2, reproduced) (scripts/hcell_vs_three.py, results/hcell_vs_three_2026-12-16.txt, FINAL ok)
DICTO 16 Dec: "similar to the three heptahedra solid we used in stackings". Exact: the 11-faced atom cell of an h atom (word h; 7
triangles, 3 hexagons, a nine-gon, 15 corners) is congruent to the three-heptahedra solid of #127 Theorem 5 (the three heptahedra of
the triangular bipyramid round one apex) scaled by 3/2: a bijection of the 15 corners preserving all 105 squared distances
(rational in the frame (u, v√3, w√6)), volume ratio 8/27. Scale: the solid's tetrahedron has edge 3/2 in units of the layer spacing,
the same tetrahedron as the four T-heptahedra of the c cell (16-I). So, at one scale: **c atom = a regular tetrahedron coned from its
centre into four heptahedra; h atom (pure h) = a regular tetrahedron coned from the centre of one face into three heptahedra.**
Prior art to check (the lonsdaleite Voronoi cell itself is classical; the heptahedra description is #127's piece). Next: the 13- and
14-faced cells of mixed stackings in the same terms.

**ALREADY PUBLISHED:** this is Theorem 2 of #131 (hexagonal-ice cell similar to the three-heptahedra solid, ratio 2/3, all 15 corners, exact_same.py there). Reproduced independently; not new.

## All four atom cells from heptahedra (scripts/cells_from_corners.py, results/cells_from_corners_2026-12-16.txt, FINAL ok)
DICTO 16 Dec: "get on with finding a suitable heptahedra construction for the other two ... reverse engineer them ... how and where
to attach". Every atom's cell lies in its bond tetrahedron (the four planes bisecting its bonds, the same for every atom); the
neighbours further out trim its four corners. The corner N on the axis (opposite the vertical bond) is trimmed by the stacking on one
side, the other three corners by the stacking on the other side; c and h trim differently, so 2 × 2 = 4 cells:
| cell | coned from | pieces | N corner |
|---|---|---|---|
| 16-I (12 tri, 4 hex) | centre C | 4 T-heptahedra | three triangles (cut at 1/3 of the wall edge N–C) |
| 11 (7 tri, 3 hex, nine-gon) | O, centre of the face opposite N | 3 bipyramid heptahedra (#127 Th. 5) | flat: one equilateral triangle |
| 14 (10 tri, 4 hex) | C | 4 heptahedra: the bottom one a T-heptahedron, the three at N cut flat (4/9 of N–C) | flat |
| 13 (9 tri, 3 hex, nine-gon) | O | 3 heptahedra, N corner cut as in c (1/4 of N–O) | three triangles |
Every piece keeps 7 faces (hexagon, 3 cut triangles, 3 walls). Exact: each union convex, congruent to the Voronoi cell by a corner
bijection preserving all squared distances (cells of words c, h, ch layer 0, ch layer 1). Equivalently: 14-cell = 16-I minus the small
triangular pyramid on the N corner; 13-cell = 11-cell plus it (volume difference 0.003683 = the pyramid, checks the survey volumes).
Render of the h cell: figures/atom-cell-h-three-heptahedra.png (scripts/render_hcell.py, FINAL ok). DICTO decision 16 Dec: the cells
result goes in the rule paper.

Render of the 13- and 14-faced cells: figures/atom-cells-13-14-heptahedra.png (scripts/render_mixed_cells.py, FINAL ok: faces as the Voronoi cells, the N-corner pyramid volume 2/81 = 16-I minus 14 = 13 minus 11, every piece 7 faces).

**Against #131 (published):** #131 Theorem 1 has the four cells and Theorem 2 the h cell = three-heptahedra solid; #131 says the other cells are not made of heptahedra by coning the CELL from its centre with #126 cuts (8/9 filled). New here (to be checked against prior art, Conway-Torquato [#127 ref 7] in particular for the 16-I = four T-heptahedra): every cell is a union of heptahedra coned from the BOND TETRAHEDRON (from the atom or from the vertical-bond midpoint), the two letters of #131 Theorem 1 deciding the N corner and the other three corners. Honest scope: in the 14- and 13-faced cells the pieces at N are heptahedra but NOT #126 pieces (their N corner is cut at 4/9 resp. 1/4 of the wall edge, not at a third); whether those pieces fill space alone is open.

## The heptahedra of all cells over a whole stacking (scripts/cellpieces_tiling.py; DICTO decision 2, 16 Dec)
Pilot (words c, h, 3 shells): every cell's pieces have 7 faces and fill it exactly; the tiling of space by all the pieces is FACE-TO-FACE (1792 + 1344 contacts, all whole faces of both pieces, 0 partial, 0 overlaps). Full job cellpieces-tiling (all 23 words to period 6, 7 shells; FINAL ok, results/cellpieces_tiling_p6_s7_2026-12-16.log): every word's piece tiling is FACE-TO-FACE (0 partial contacts, 0 overlaps, controls pass). Piece contact sequences to 7 shells: 89 distinct; 13 shared by different words: 9 by the mirror pair cchchh / cchhch (one crystal, as for the cell counts), and 4 by pairs of different crystals, ccccch / cccch (2), cccchh / ccchh (1), cchh / cchhhh (1). These 4 agree only as far as computed (7 shells); whether they part later is not tested.

## Cell-contact counts, exact (job cellcontact-counts, FINAL ok; results/cellcontact_counts_p6_K10_2026-12-16.txt) — NOTES
DICTO 16 Dec: "probably at least notes". Atoms joined when their Voronoi cells share a face; shells to n = 10; all 23 words to period 6,
212 atom kinds. Controls: bond faces alone give the atom counts (c: 1, 4, 12, 24, 42, 64, … A008253); c's cells as the survey.
- c: 1, 16, 66, 156, 286, 456, 666, 916, 1206, 1536, 1906 (fits 20n² − 10n + 6 for n ≥ 1 to n = 10; not proved). h: 1, 11, 41, 95,
  173, 275, 401, … Neither in the OEIS (searched 16 Dec).
- 106 distinct sequences. **Shared between different words: only the pair cchchh / cchhch** (12 sequences), which are one word read
  backwards (cchchh reversed is hhchcc, a rotation of cchhch): the mirror z ↦ −z carries one crystal onto the other, so they are the same
  crystal and must agree. So, to period 6 and 10 shells, **the cell-contact counts tell every two different stackings apart**, where the
  atom counts merge 164 pairs of atom kinds. Bounded (period ≤ 6, n ≤ 10): not a proof. This does not yet give the rule for WHEN atom
  counts agree.

## THE SPLIT RULE (16 Dec 2026; DICTO "yes test it on the 164 pairs"; scripts/layer_rule2.py, rule_split_pairs.py)
Reasoning first: each crossing of a bilayer moves the reachable sites by a small triangle pointing one of two ways; an h turns the way,
a c keeps it. Distance across several crossings combines the crossings' triangles in a way that does not depend on their ORDER (an
infimal convolution of the triangle gauges), so the count in a far layer should depend only on HOW MANY crossings point each way.
- Per layer (layer_rule2.py, period ≤ 8, n ≤ 30, |j| ≤ 12): the number of atoms in atomic layer j at each distance depends only on
  (j, the atom's side, and the unordered split {a, b} of the crossings between the start and end bilayers into the two ways). Key (l):
  116 keys, 0 inconsistent, and no column carried by two splits (the split is also NECESSARY). Order-free counts of h (key (e)) or of
  ways taken from the start letter (keys (i)-(k)) fail (28 inconsistent): what matters is the split of the WAYS, the start and end
  labels do not.
- Whole counts (rule_split_pairs.py): an atom's PROFILE = its split for every layer within reach. Atom counts equal ⇔ profiles equal up
  to the mirror z ↦ −z (which swaps the side and reverses the layers): period ≤ 6, n ≤ 8: 84 pairs = 84; n ≤ 40: 80 = 80; period ≤ 8,
  n ≤ 40: 476 = 476; both differences 0. (The 164 of the hepta survey count the same coincidences over c/h words up to rotation only, so
  mirror pairs twice.) Full test period ≤ 12, n = 60: job rule-split. Bounded, not proved; the proof idea is the order-free combination
  above. DICTO 16 Dec: then to Fable to review and formalize.
- Chair/boat reading of the split rule (DICTO 16 Dec "boat and chair?"): a c boundary is staggered (chair rings across it) and keeps the
  way; an h boundary is eclipsed (boat rings) and turns it. The test asked above ("do the numbers of chair and boat rings fix the counts?")
  is answered NO by key (e) (number of h = number of boat boundaries: 28 inconsistent); what fixes the counts is how many crossings point
  each way, i.e. the parity of boats passed so far at each crossing: two boats in a row turn the way back.
- The 4H / 8H pair (DICTO 16 Dec: "the 8H that was the same as 4H h"): same atom counts (A403005), DIFFERENT cell-contact counts
  (exact, 10 shells): 4H hexagonal atom (word ch, layer 1) 1, 13, 51, 124, 227, 361, 525, 724, 953, 1213, 1503; 8H middle cubic atom
  (word ccch, layer 1) 1, 16, 63, 142, 263, 424, 612, 832, 1103, 1414, 1743. A third atom with the same atom counts (word ccchch,
  layer 1): 1, 16, 63, 142, 254, 394, 577, 800, 1049, 1334, 1652. None of the three in the OEIS (searched 16 Dec). So the cell contacts
  give the 8H atom its own sequence. Candidate for an entry only on DICTO's word.

## Heptahedra tiling of every stacking, full (job cellpieces-tiling, FINAL ok; results/cellpieces_tiling_p6_K7_2026-12-16.txt)
All 23 words to period 6, 7 shells: every cell's pieces 7-faced and filling it exactly; **the tiling by all the cells' heptahedra is
FACE-TO-FACE in every stacking** (0 partial contacts, 0 overlaps). 89 distinct piece contact sequences; shared by different words: 13,
of which 9 are the mirror pair cchchh/cchhch and 4 are NOT mirror pairs (cccch/ccccch 2, ccchh/cccchh 1, cchh/cchhhh 1) at 7 shells —
the piece contacts separate less than the cell contacts (which separate every non-mirror pair to 10 shells); whether these 4 part
further out is open.

DICTO 16 Dec: the sequence families go into the rule paper as notes first (its table); OEIS entries only later, on his word.

## PRIOR ART for the rule paper (DICTO 16 Dec: "a rule paper and maybe some references along these lines first")
Sources checked 16 Dec (web search, standard/extended; one full text read):
1. **Conway & Sloane, Low-dimensional lattices VII: Coordination sequences, Proc. R. Soc. Lond. A 453 (1997) 2369–2389, §4 (READ,
   neilsloane.com/doc/Me220.pdf).** For Barlow (close-packed SPHERE) packings: the n-th crystal ball is a stack of hexagons H(a_i, b_i);
   from each layer to the next exactly one of a_i, b_i drops by 1 (fcc: always the same one; hcp: alternately), and
   S(n) = fcc(n) + a_{−n} b_{−n} + a_n b_n (eq. 4.3). **This is the mechanism of our split rule** (which side drops = our "way"; the
   layer count depends on the pair (a_i, b_i) = our split), for the sphere packings. Their Theorem 4.1 (fcc least, hcp greatest; O'Keeffe's
   conjecture 1995). OUR rule is the analogue for the tetrahedral (diamond-type) networks of the stackings, with the coincidence criterion
   (counts equal ⇔ split profiles equal up to the mirror); whether this is stated anywhere for the tetrahedral nets: not found yet.
   Their §5 asks for coordination sequences of VORONOI GRAPHS (cells sharing a face) — our cell-contact counts are exactly that, for the
   stackings' networks.
2. O'Keeffe, Topological and geometrical characterization of sites in silicon carbide polytypes, Chem. Mater. 3 (1991) 332–335 (title
   and venue confirmed; full text not available to us): characterizes SiC polytype sites, probably by coordination sequences.
3. Differences in the atomic environment of nonequivalent sites in SiC-polytype structures, Phys. Solid State 41 (1999) 160–163,
   doi 10.1134/1.1130748 (abstract only): Θ series → coordination sequences of the nonequivalent sites of the main SiC polytypes, related
   to their local symmetry. Authors to name from the record; may contain coincidences.
4. Grosse-Kunstleve, Brunner & Sloane, Algebraic description of coordination sequences and exact topological densities for zeolites,
   Acta Cryst. A 52 (1996) (neilsloane.com/doc/ac96cs): methods for periodic nets.
5. DICTO's own: #131 (the four cells, h cell = three-heptahedra solid; keep-and-swap), #127, #126, #102 (closed walks equal to diamond's),
   OEIS A403005 (4H hexagonal atoms).
Consequence: the rule paper credits Conway–Sloane for the mechanism; its claims are the tetrahedral version, the coincidence criterion,
the Voronoi-graph (cell-contact) sequences and the heptahedra.

**Full test (job rule-split, results/rule_split_p12_n60_2026-12-16.txt):** period ≤ 12 (102 stackings, 2130 atom kinds), n ≤ 60: 10222 pairs with equal atom counts = 10222 pairs with equal split profiles (up to the mirror); both differences 0. Bounded, not proved.

## PROOF of the split rule (16 Dec; papers/plan-rule-paper/proof-theorem1.html)
Walk sets are Minkowski sums of the crossings' triangles (order-free), nested by T + (−T) ∋ 0, so W_n(t) = S(a + m, b + m) with |S(p, q)| = T_{p+q+1} + pq (Conway–Sloane P(a, b)): count in layer t = T_{s+1} + ab at first reach, then 3(s + 2m). Corollary S(n) = D(n) + a⁺b⁺ + a⁻b⁻ (D = cubic diamond A008253), the tetrahedral form of Conway–Sloane (4.3). Checked: scripts/split_formula_check.py, period ≤ 8, n ≤ 40, 190 atom kinds, 0 mismatches for both. The way = Hägg's sign (1943). Open: Lemma 2 reference/proof; "only if" of Theorem 2.

**Theorem 2 proved (16 Dec, both directions):** S(2k) − D(2k) and S(2k − 1) − D(2k − 1) interleave the up and down products, so the counts determine each side's product (k² − w_k²)/4 and so |w_k| (w = running sum of Hägg signs). Equal counts ⇔ equal **Hägg counts** (DICTO's name, 16 Dec: the unordered number of + and − among the crossings between two layers) at every layer, up to the mirror. Coincidences = stretches of the sign sequence between balance points turned over.
- Hägg-era search (16 Dec, DICTO's intuition that an older form of the rule exists; web searches standard/extended, sources checked):
  IUCr nomenclature report (Acta Cryst. A40, 1984) and teaching pamphlets (Hägg 1943 ±, Zhdanov 1945, Jagodzinski 1949, Ramsdell
  1947); Krishna & Pandey, Close-Packed Structures (IUCr pamphlet 5); ChemTexts 11:2 (2025) review "Periodic arrangements of closely
  packed spheres" (read: Hägg/Zhdanov/Pauling h/c tables, no coordination sequences); PRB 35, 557 (MD lattice sums, abstract only);
  arXiv 1706.07852, 1407.7159 (Hägg spins, pair correlations). **No statement of neighbour counts by the numbers of + and − found.**
  Note: the review attributes the h/c letters also to Pauling. Next if wanted: Verma & Krishna, Polymorphism and Polytypism in Crystals
  (1966); Zhdanov's own papers (1945); O'Keeffe 1991 (not accessible).
- DICTO's screenshots (16 Dec): C. E. Ryan et al., "Silicon carbide polytypes" chapter in a 1960s AFCRL volume (running head
  "Non-stoichiometry and phase relations", pp. 178-179). §2 Polymorphism and polytypism; §3 Close-packed structures and nomenclature
  (cites Verma & Krishna 1966, Chap. 4). Key line: "Since polytypes differ geometrically only in third- and higher-nearest-neighbor
  spacing, all of them have very nearly the same energy"; earlier view: alpha polytypes linked to third-nearest-neighbour energy
  differences. = the energy (interaction) tradition; no shell counts by Hägg signs in these pages. Consistent with the rule: atom
  counts first differ at n = 3 (first shell reaching two slanted crossings of opposite sign).

## Cell contacts beside atom counts (16 Dec, period ≤ 8, K = 10; results/cellcontact_counts_p8_K10_2026-12-16.txt, FINAL ok)
470 distinct cell-contact sequences. 84 atom-count classes containing more than one stacking: all 84 split by the cell contacts. Shared cell-contact sequences: 136, of which 134 mirror (reversed word); 2 not: cccchhh = ccchchh = ccchhch and ccccchhh = ccchcchh = ccchhcch (to shell 10; extend). Shown to DICTO as DRAFT-cell-contacts-beside-atom-counts-1612.pdf before rule-paper text.
- Shell 20 (results/cellcontact_coinc_K20_2026-12-16.txt, FINAL ok): both non-mirror cell coincidences HOLD to shell 20: cccchhh 5↓ = cccchhh 6↑ = ccchchh 5↑ = ccchhch 5↓; ccccchhh 1↑ = ccccchhh 7↓ = ccchcchh 7↑ = ccchhcch 7↓. A rule for the cell contacts is still to find.

## THE CELL-CONTACT RULE (Fable, 16 Dec 2026; checked by me: cc_rule.py on both data files, FINAL ok, 0 mismatches)
Cell neighbours (cc_nbrs.py, read off the exact cells by 5-letter window): 6 in-layer, the 4 bonds; letter c: lower atom of bilayer k
touches 3 lower atoms of k+1 and upper of k-1 touches 3 upper of k ("c-steps"); letter h: upper of j-1 touches the one atom straight above
in j+1 ("h-step"). Sizes: in-layer 2, slanted bond / c-step 1, vertical bond / h-step 0. Layer t within n steps = hexagon S(P, M) with
P + M = sigma_n(t) (largest walk size), P - M = w(t) (signed Hägg crossings): Count(n) = sum_t [F(sigma_n, w) - F(sigma_{n-1}, w)],
F(s, w) = T_{s+1} + (s^2 - w^2)/4. "3 sigma law": sigma_n(t) = 2n - kappa(t) once reached (verified, period <= 11, n <= 36; unproved).
Same Minkowski mechanism as the Hägg count rule. Tests: p8/K10 944 kinds 0 mismatches; K20 90 kinds 0 mismatches. Invariant = per-layer
(arrival, kappa, |w|) ~ the whole environment up to mirror: 472 classes, 470 sequences; the 8 extra pairs = the two known coincidences.
Coincidences (formula, period <= 11, n <= 36; results/cc_rule_search_p11_n36): 30 non-mirror; all are reversals of a letter block lying
OPPOSITE the atom in the period (seen at equal distance above and below); 23 of 30 are c^k hh <-> hh c^k. Converse (period <= 10, n <= 30,
results/cc_rule_reverse_p10_n30): non-opposite reversals keep the count 0 / 33,854; opposite 26 / 4,878 (mirror cases not yet removed).
OPEN: exact condition + proof of the cancellation; proofs of the neighbour rule (all stackings) and of the 3 sigma law; Lean.
- Census period <= 13, n <= 36 (node, results/cc_rule_search_p13_n36_2026-12-16.txt): 1,377 words, 32,444 atom kinds; 3-sigma law holds for all; 16,083 distinct sequences for 16,222 environments up to mirror; 137 classes with more than one environment. Period <= 16 running.
- Census period <= 16 (node, results/cc_rule_search_p16_n36_2026-12-16.txt): 8,800 words, 260,972 atom kinds; 3-sigma law holds for all; 129,364 sequences for 130,486 environments up to mirror; 1,092 coincidence classes.

## CELL-CONTACT RULE PROVED (Fable, 16 Dec 2026 evening; every run repeated by me on the compute host, FINAL ok each; Lean build ok)
- **Neighbour rule** (cc_nbr_proof.py, exact Fractions): every cell's candidates lie within bilayers k-3..k+3, so 192 window cases x 2 atoms
  = 384 exact Voronoi cells (largest corner distance^2 41/96 < 9/16, so the cells are true); face neighbours = the network in all 384.
  Refinement: the neighbours depend on letters k-1, k, k+1 only (3-letter window, not 5); totals 16, 14, 13 or 11.
- **Walk sets and count** (paper proof + Lean lib/CellContact.lean, imports HaggCount, no sorry, axioms propext/choice/Quot.sound):
  layer t within n steps = S(Tri, negTri; p, q), p - q = w(t) - w(t0) (w a potential), p + q = sigma_n(t) (largest size, by Lemma 1);
  count T_{s+1} + pq (ball_eq, ball_card, ball_four_card, ball_cases, shell_card). The network is a Lean definition (Bond); that it is the
  network of touching cells is the computation above. cc_model_check.py (point sets from the Lean network, no formula): p8/K10 944 kinds,
  K20 90 kinds, 0 mismatches.
- **3 sigma law PROVED** (paper + finite table, cc_sigma_law.py): with cost 2 - size, layer t is reached iff n >= d(t), and
  sigma_n(t) = 2n - kappa(t) for all n >= d(t) (a fewest-step walk can be chosen of least cost). Certificate (d, kappa) built bilayer by
  bilayer; the normalised states form a 10-state, 20-transition table, all conditions hold; control 4,096 window/start pairs = two
  shortest-path searches, 0 mismatches. Lean: sigma_law (certificate => law) and ball_of_certificate; the existence of the certificate
  for every stacking is NOT in Lean (a hypothesis there).
- **Corollary** (analogue of Theorem 1): Count(n) = sum_{d(t)=n} [T_{s+1} + (s^2 - w^2)/4] at s = 2n - kappa(t) + sum_{d(t)<n} 3(2n - kappa(t)).
- **Coincidences (still open):** B(n) = (3n^2+3n+1) N(n) - 3n K(n) + Q(n)/4 (N layers reached, K sum kappa, Q sum 3kappa(kappa-2) - w^2):
  equal per-arrival sums suffice; not necessary (period <= 13: 142 equal-sequence pairs, 63 with equal sums, 79 without). The per-layer
  list (d, kappa, |w|) separates all 16,222 environments. The exact condition (reversal of a block opposite the atom) stays conjecture.

## 18 Dec 2026: two host builds, read and recorded
- **lib-hagg-rename** (FINAL ok): the library module HaggCount is renamed HaggSum (DICTO 18 Dec, "1 a"); the library host build
  completed (8961 jobs); `coordination_lower_any` still depends only on propext, Classical.choice, Quot.sound.
- **hagg-oeis** (FINAL ok): new module HaggOEIS in diamond-stacking-rules-lean (commits a88651b, e7b0f1d). Proved:
  cubic diamond in closed form, 4D(n) = 10n^2 + 8 - 2(n mod 2) (n >= 1); every atom of every stacking in closed form,
  4S(n) = 12n^2 - 3(L^2+R^2) + 8 - w_L^2 - v_R^2 (Ryu Keonwoo's formula, from Theorem 1); A401417's conjectured
  generating function and order-14 recurrence (`a401417_gf`, `a401417_rec`, first 15 terms by `a401417_val`).
  Axioms of every named theorem: propext, Classical.choice, Quot.sound. Written into the rule paper as Corollary 2.

## Checked jobs recorded 20 Dec 2026
- rule-indep3d (FINAL ok): the Hägg sum rule (Theorem 1 and the Corollary) against a plain breadth-first count on atoms built in 3D from exact integer coordinates, bonds from distances alone (no layer model): 0 mismatches; control (every Hägg sum replaced by s, the cubic value) differs for 184 of 184 non-cubic atoms.
- rule-rename (FINAL ok): module HaggCount renamed HaggSum (DICTO 18 Dec), docstrings reworded; the rule-paper Lean entry builds unchanged, Solution theorems on standard axioms only.
- ryu-lean (FINAL ok): Ryu Keonwoo's public Lean proof (aircloud09/a403005 @945b256: general coordination formula for every diamond-type stacking; A403005 recurrence; A403291, A403317, A403318 formulas) builds, standard axioms only (propext, Classical.choice, Quot.sound).
