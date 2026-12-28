# The Goldberg Concordance (DICTO's name, 28 Dec 2026), with the division atlas

DICTO 28 Dec 2026: Goldberg's constructions do not exist in isolation: he worked only from paper models he already had (cutting,
joining, trimming), so all his papers are one connected study; what is solved should settle what is open, connections make the proofs,
and "if all divisions of parent solids are known there is probably little else to find". A new final paper on Goldberg will connect
his constructions and proofs across all his papers, built from a concordance of Goldberg that we also use to work through his papers.

- goldberg-concordance.json (scripts/concordance.py): one record per symbol: part, construction, parent and fraction, printed row,
  Lean space-filling theorem (by name), siblings (same parent). First version: 194 symbols, 76 with a parsed parent, 110 printed rows,
  109 Lean theorems by name. To fill: Parts II-III parents, the 1979 paper (13+ faces), drawing-fit status, the parent records'
  own links (e.g. "rectangular cell 12-II" -> 12-II).
- scripts/atlas.py, run_atlas.sh (job atlas001): every division of each parent known to Part V's exact engine (halves, quarters,
  sixths, thirds), matched against every printed row (scripts/targets.py: 122 rows, 8- to 12-).

## The 1979 paper (more than twelve faces): rows and connections (28 Dec)
- Table read from the page image (300 dpi), arithmetic of every row (scripts/rows1979.py, results/rows1979.out): 13 rows pass;
  14-V fails (its faces, 6 hexagons, 4 pentagons, 4 quadrilaterals as the text says, need 36 edges and 24 corners; printed 32 edges,
  20 corners, which fit 14-V-0's faces); 13-II fails (vertices printed 0,0,0,10 where 31 edges and 13 faces need 20 corners of
  degree sum 62); 13-IV's face row is printed with eight entries (1,0,0,2,2,2,2,4) under six columns. To settle by building them.
- Connections (his text): 16-I and 14-I built (Parts II, IV); 13-I, 13-I-0 built in Part V ("developed in the same manner as
  14-VIII", the Type 4 pentagon prism: so 14-VIII follows from Part V's two-layer reading); 13-III, 13-III-0 built in Part IV ("similar
  to 14-VI", triangular honeycomb: so 14-VI and 14-VII follow from Part IV's construction); 13-V = half of 16-I by a plane through the
  midpoints of two opposite long edges (atlas: 16-I halves); 13-IV = half of 14-IV (double Fejes Toth cell); 13-II = bee-cell joined
  with a Fejes Toth cell (one end of 12-VI's caps, one end of 14-IV's); 14-II asymmetric truncated octahedron; 14-III trigonal
  orthotetrakaidecahedron (modified triangular prism); 14-V = 14-IV with crossed ridges.
- 13-V BUILT (scripts/build13v.py, results/build13v.out, FINAL ok): 16-I cut by the plane through the x-axis (the midpoints
  (+-3,0,0) of two opposite hexagon-hexagon edges) with normal (0, 1, -2): halves congruent by a symmetry of 16-I, part
  F13 E27 110227-6(10) = Goldberg's row (an octagon, a heptagon, two pentagons, two quadrilaterals, seven triangles; 6, 10; 27).
  Other planes through that axis give 11-faced halves (1127-155, 2036-66, 11207-58). Proof by connection: the Part III/V lemma
  fillsSpace_half with cell16_fillsSpace (Part IV) and the half-turn (x, -y, -z), exactly as cell16HalfHalf_fillsSpace (Part V).

## Areas for Fable studies (DICTO 28 Dec: "locate areas for Fable studies in the concordance"). Fable is held until the 29 Dec
## reset; each is a discrete, completable task with a checkable end, ranked by what it unlocks.
1. Completeness of the divisions of the richest parents (truncated octahedron: 12 Goldberg pieces; 16-I: 8 with 12-IX and 13-V):
   a proof that the atlas list of divisions by the parent's own symmetries (halves, thirds, quarters, sixths, twelfths) is
   complete, so every printed row of those parents is either found or provably not a division. Settles 8-XXXVI (2024-28, not a
   part of 16-I by any such cut?) as a theorem, not a search.
2. The 1979 printing faults: build 14-V, 14-V-0, 13-II, 13-II-0, 13-IV from Goldberg's text (14-IV with crossed ridges; bee-cell
   joined with a Fejes Toth cell; half of 14-IV) and decide the true rows of 14-V (edges 32 vs 36), 13-II (vertices 0,0,0,10) and
   13-IV (eight face entries). Kernel-checkable counts, like Part VI's 10-X and 10-XXIV.
3. One Lean entry for the connections: every "part of" and "union of" in the concordance as an instance of the existing lemmas
   (fillsSpace_half, fillsSpace_inter_of_cover, the affine-image lemmas, the pinwheel unions), giving 12-VIII, 12-IX, 12-X, 12-X-0,
   13-V, 13-IV and the 1979 halves at little cost; a graph of the proof dependencies is itself the final paper's backbone.
4. 12-X for P off the medians: not a union of 7-XXIX; the layer argument (p7_x_tiling.py) as a Lean proof for every P.
5. The eleven open Part VI symbols (three Koch regions, five joins of two heptahedra, two parents not defined in the sources):
   which of them are divisions or joins of parents now in the concordance.
6. The chipless 10-faced union (Part III Fig. 11, DICTO 27 Dec): does it fill space?
Not for Fable: drawing fits (12-IX, Fig. 6 panels) stay with the host searches.

## One construction for 12-VI, 13-II, 14-IV, 14-V, 13-IV (scripts/twolayer.py, half14iv.py; results/twolayer_half14iv.out)
Goldberg's "two layers of hexagonal prisms" (1979 Figs. 1, 4; 1981 12-VI): the next layer is shifted by s; the interface is an
L-periodic surface, planar on each region of the overlay of the two hexagon tilings, concave over the lower hexagons and convex over
the upper ones; found by a linear programme (FLOATS, one generic member each: not yet exact, not yet matched to his plates).
- control, s at a hexagon corner: three-rhomb bee-cell caps; double cell 12 quadrilaterals, 24 edges, vertices 6, 8 = 12-VI's row.
- s = half a lattice step: four-region Fejes Toth caps; double cell (mirror ends) 8 hexagons, 6 quadrilaterals, 36 edges, 24 corners
  of degree 3 = Goldberg's 14-IV row.
- crossed ridges (bottom cap turned 60 deg): 6 hexagons, 4 pentagons, 4 quadrilaterals = his 14-V faces and text, with 36 edges and
  24 corners of degree 3: the printed 32 edges and 20 corners do not belong to these faces (they fit 14-V-0's faces).
- bee-cell top, Fejes Toth bottom (13-II): 2 hexagons, 4 pentagons, 7 quadrilaterals = his TEXT ("seven quadrilaterals, four
  pentagons and two hexagons"), 30 edges, 19 corners (16 of degree 3, 3 of degree 4); the table row (faces 2, 6, 5; 31 edges;
  vertices 0,0,0,10) agrees neither with his text nor with itself.
- 13-IV: among the congruent central halves of 14-IV, exactly one type has 13 faces and 33 edges: a decagon, two heptagons, two
  hexagons, two pentagons, two quadrilaterals, four triangles; 22 corners of degree 3. So the eight-entry row 1,0,0,2,2,2,2,4 is
  RIGHT: it counts decagons, nonagons, octagons, ... triangles (the column heading 8,7,6,5,4,3 is too short for this row).
To do before any claim in a paper: exact rational members, his plates (Figs. 1, 8; Plates 1-2) matched, 14-V-0 and 13-II-0.

## Roots: every chain ends at a perfect space-filler (DICTO 28 Dec; scripts/lineage.py, results/lineage.out)
DICTO: "Goldberg space-fillers can only have all the perfect space-fillers as parents"; perfect = "any and all": Fedorov's five
parallelohedra first, also regular-faced fillers and Voronoi cells of regular point sets. Each parent solid gets one step towards a
root, with its operation and source. First pass over the 76 symbols with a parsed parent: 38 end at the parallelepiped (cube tiling,
prism layers, pinwheels, crosses), 13 at the hexagonal prism, 12 at the truncated octahedron, 7 at the diamond Voronoi cell 16-I,
1 at the rhombic dodecahedron; 5 not yet traced: the ten-of-diamonds (8-X, 8-XI, 9-VII; no convex pair of it by a point reflection
or mirror in a face), 8-V (stretched bipyramid; 8-XXIX) and the type-2 hexagon prism (8-II-s). No chain yet ends at the elongated
dodecahedron. Second pass (Goldberg's own captions for 6- and 7-, joins parsed): 147 symbols with a parent; 123 traced to a root (72
parallelepiped, 22 hexagonal prism, 18 truncated octahedron, 10 diamond cell 16-I, 1 rhombic dodecahedron), 24 to check, 48 still
without a parsed parent (the prisms themselves, Koch regions, honeycomb cells, two-layer cells, slices). Steps marked "to check":
the PENTAGON PRISMS (which pentagons group into a centrally symmetric hexagon, i.e. a prism that is a Fedorov hexagonal prism), the
ten-of-diamonds, 8-V, the type-2 hexagon, Goldberg's space-filling octahedron (1977), 5-XII (Part I), the double triangular pyramid
(Sommerville tetrahedra), the capped quadrilateral prism, the double rhombic dodecahedron and diamond-seven (which join).
Fable area 7 (added): every to-check step above as one lemma each (a grouping into a parallelohedron, or a proof that none exists).

Third pass (every symbol given a first step; 1979 symbols added): 218 symbols. Traced to a root: 92 parallelepiped, 31 hexagonal
prism, 21 truncated octahedron, 12 diamond cell 16-I, 7 Koch's cubic-orbit Voronoi regions, 1 rhombic dodecahedron (164). To check:
50, of which 24 are pentagon prisms (one question: which plane-filling pentagons group into a centrally symmetric hexagon), 7 the
ten-of-diamonds family, 6 the type-1 and type-2 hexagon prisms, 3 the double rhombic dodecahedron, then single items. Not traced:
12-I, 12-IV (constructions to read from Fig. 6). Still no chain ends at the elongated dodecahedron.

## Does Goldberg ever divide a solid that does not fill space? (DICTO 28 Dec)
Searched: the five source texts on file (1976, 1979, 1981 dodecahedra, 1981 octahedra, 1982 enneahedra) and every caption of
Parts I-III. No division of a non-filling Platonic, Archimedean or Catalan solid. Non-fillers appear twice, and both times he goes
back to a filler instead: (1) 1981 octahedra s.3: "The regular octahedron is not a space-filler" (Minkowski's 18/19); his
equilateral octahedron is two pyramids of the exploded cube tiling, i.e. a regrouping of the cube (root: parallelepiped), then
stretched along x = y = z. (2) The regular tetrahedron is not cut but REBUILT: corners of 1/3 edge removed and replaced by caps of
1/4 height give 16-I (diamond cell), which he then divides. The only Catalan solid he cuts is the rhombic dodecahedron, a filler.
Consistent with DICTO's principle that every parent is a perfect space-filler.

## Pentagon prisms: which are parts of a Fedorov prism? (scripts/pentaroot.py, results/pentaroot.out; float, a lead)
A right prism over a tiling pentagon is a part of a Fedorov prism when copies of the pentagon, one per translation class,
make a convex centrally symmetric hexagon or parallelogram.
- Type 1 (A + B + C = 2 pi): YES, exactly, for every member. A + B + C = 2 pi makes EA parallel to CD, so D + E = pi; the
  half-turn about the midpoint of DE gives a copy whose union with the pentagon is the hexagon A B C A' B' C' (the corners at
  D and E become straight, angle D + E = pi), centrally symmetric by construction and convex because its angles are the
  pentagon's own. Root: hexagonal prism. (Search control: found in 6 of 6 random members.)
- Types 2, 3, 4, 5 (4, 3, 4, 6 copies per cell): NO such union among all connected unions of one cell (6 random members
  each) or of two cells (types 3, 4), in their isohedral tilings. So these prisms are not (so far) parts of a Fedorov solid:
  their own parent is the prism over a plane tiling, which fills space by a crystallographic group, not by translations.
  Open: a proof for all unions and all tilings (Fable area 7a), or a special member that groups (e.g. the symmetric ones).

## Division atlas, first full run (dbb job atlas001, FINAL ok; results/atlas/*.out)
Ten parents (truncated octahedron 14-I, 16-I, its 11-faced half, pencil cube, symmetric hexagonal prism, ten-of-diamonds,
12-II, 12-II-0, 12-V, 12-V-0), every central half, quarter, third and sixth found by the Part V engine (exact, congruent parts,
so every part fills space). Matched to printed rows: 48 symbols. Printed rows reached by NO division of these parents: 8-V,
8-X, 8-XVII, 8-XXIV to 8-XXVI, 8-XXVIII, 8-XXIX, 8-XXXVI, 9-VI, 9-IX, 9-IX-0, 9-XI-2, 9-XVII, 9-XVIII, 9-XXI, 9-XXI-1, 9-XXII,
9-XXII-1, 9-XXX, 10-I to 10-XI, 10-XXIII, 10-XXIV, and the 12-faced cells (which are parents, not parts). Most of these are
joins, prisms or slices (their own construction, not a division), as the Concordance says; the ones whose Goldberg parent IS
among the ten and still are not reached (8-XXXVI, 9-VI) point at divisions beyond the engine's planes (Fable area 1).
NEW (no printed row) with a face number Goldberg tabulated: 29 combinatorial types (7 octahedra, 8 enneahedra, 13 decahedra,
1 dodecahedron), e.g. 1/4 of the truncated octahedron by the planes y = 0, z = 0 (F8 E18 4004-(12)) and 1/2 of 16-I by the
plane z = 0 (F11). Status: CANDIDATES. Before any claim: (1) check each against the Parts IV-VI galleries and their
"not in Goldberg" notes (a type there may be printed under a member with different edge counts); (2) exact rebuild and
congruence of the parts re-verified in Lean-ready form; (3) drawing-first: none has a Goldberg drawing, so they are ours.
F11 types (21) have no Goldberg table to compare with.
Check (1), first pass (28 Dec, string search of the 29 formulas in the Parts III-VI and table-traps studies): 21 were already
met in those studies' own searches; 8 appear nowhere before: 10020315-1(18) (12-faced, half of 12-II by (3,-3,-2)),
2161-2(12), 3151-1(14) (halves of 12-II), 2341-1(14) (half of 12-V), 1531-1(14) (third of the truncated octahedron),
145-145, 325-56 (thirds of 16-I), 424-48 (quarter of 16-I). These eight go first to exact rebuild and drawing.

DICTO's observation (28 Dec 2026): one reason Goldberg did not apply heptahedra (divisions) to the non-space-filling Platonic
solids was his general disinterest in them. Evidence beside it: within the space-filler series a non-filler has no place in a
census of convex space-fillers by face count, and he admits one only after turning it into a filler (the equilateral octahedron
regrouped from cubes; the tetrahedron rebuilt into 16-I). Outside the series he worked on the icosahedron's family (Goldberg 1937,
the Goldberg polyhedra). Wording for any paper (DICTO decided 28 Dec): present it as evidence, "the non-fillers had no place in his census", not a claim about his motives.

## The eight first-seen types: independent exact check (28 Dec; scripts/newtypes_check.py -> results/newtypes_check.out, FINAL ok)
Fresh code (only the parents' face planes taken from the engine): each part rebuilt from the parent's half-spaces and the cut,
corners by exact triple-plane intersection, faces, edges, V - E + F = 2; every part of each division rebuilt: equal volumes summing to
the parent's, equal sorted squared-distance lists (congruent up to isometry, mirror images included). All eight agree with the engine:
10020315-1(18) (F12, half of 12-II by (3,-3,-2): faces 10, 7, 7, 5, 5, 5, 4, 3, 3, 3, 3, 3), 2161-2(12) and 3151-1(14) (F10, halves of
12-II), 2341-1(14) (F10, half of 12-V), 1531-1(14) (F10, third of 14-I), 145-145, 325-56 (F10, thirds of 16-I), 424-48 (F10, quarter
of 16-I). Being congruent parts of a space-filler, each fills space. The twelve-faced one is a CANDIDATE dodecahedral space-filler not
among Goldberg's 1981 rows 12-I to 12-X (formula differs from every printed 12- row); prior-art check (later literature) before any
claim; it belongs to Part VII. The 12-II and 12-V parents are one exact member of each family (12-II: cell12H(1, 3/2, 1/2, 1/3, 1)).
Prior-art search 1 (28 Dec, one standard web search, "convex space-filling dodecahedra enumeration ... after Goldberg 1981"):
found only Goldberg 1981 itself (MaRDI record), MathWorld's Space-Filling Polyhedron page (Goldberg's lists "not claimed to be
complete"; pre-1980 papers sixteen dodecahedra) and neighbours (stereohedra, surface-area-minimizing n-hedral tiles, arXiv
1305.1590). No later enumeration of dodecahedral space-fillers found. Still to check: Engel's stereohedra catalogues, arXiv
1305.1590's lists. The 12-faced half of 12-II stays a CANDIDATE.
Prior-art search 2 (28 Dec, standard: "space-filling dodecahedron with a decagonal face convex tile twelve faces"): nothing; results
were the Bilinski dodecahedron, the truncated dodecahedron (hyperbolic honeycomb), the ten-of-diamonds and Deza-Dutour Sikirić's
Combinatorial Space Tiling (arXiv 1005.3836: to read for 12-faced tiles). Candidate status unchanged.

## Caption scan (28 Dec; DICTO's retrospective question)
Neighbouring symbols with identical caption wording (the 6-XX-2 pattern, a caption carried from the line above): 19 pairs, none a
carry-over. Each Part IV/V pair is a different division of one parent, built and proved (8-X/8-XI, 8-XV to 8-XVII, 8-XVIII/8-XIX,
8-XXXIII/8-XXXIV, 9-IV/9-V); 6-XIII/6-XIV is the known text/drawing swap (ledger lines 19-21); the rest are generic group labels.
Two data faults in this concordance fixed: 7-VI to 7-IX held certificate data in place of a caption (now Goldberg 1978's: pentagonal
prisms over tiling pentagons of types 6-8, R. B. Kershner, and type 9, Richard E. James III), and 12-I's stale "right prism?" (now
the pencil cube, matched to Fig. 6). Lineage unchanged (pentagon prisms over types 6-9 stay TO CHECK with types 2-5: parent = prism
over a plane tiling).

## Goldberg's protocols (DICTO's question, 28 Dec: "he must have a system or protocols that ensure such outcomes")
Read from his own texts across Parts I-VII; each move carries its own guarantee of space filling:
1. Congruent division by the parent's symmetries (halves by central planes, thirds about a 3-fold axis, quarters, sixths): congruent
   parts of a tile tile. His "1/n of X" captions; our atlas engine makes this move exhaustive per parent.
2. Prisms (right or inclined) over plane tilings: tiling x line (7-I to 7-IX on the nine tiling pentagons, Kershner, James; hexagon types).
3. Reshaped layer interfaces: "superimpose another layer ... the interface between the layers is corrugated" (honeycomb cells
   12-II to 12-VII; caps of different heights with alternating layers): a shared surface, gain above = loss below.
4. Cut and paste between neighbours by the tiling's symmetry: "explode this cube into six square pyramids ... attach these to the
   adjacent cubes" (pencil cube; RD from the cube checkerboard; 16-I's caps).
5. Families and limits: "a compression or an expansion along x = y = z will deform all the cells in the same way" (affine images
   tile); lengths to zero give the -0 forms, truncations the -s forms.
6. Joins of neighbouring cells or pieces across a face when the union is convex.
What he lacked is a completeness test (type numbers name methods; lists not claimed complete). The Concordance adds it: the atlas
(move 1 exhaustive), the lineage (moves 2-6 traced to a root), the recheck. Proposed opening for the final connecting paper.
Prior-art search 3 (28 Dec): Ghang, Martin, Waruhiu, Surface-area-minimizing n-hedral tiles (arXiv 1305.1590, 2013) read: its
12-faced tiles are Goldberg's 12-VIII (half truncated octahedron, their conjectured minimizer), the rhombic dodecahedron and the
elongated dodecahedron; no decagonal face. It reports (Sec. 2, citing Wells pp. 234-235) that Engel's 1980 tiles have 17 to 38
faces, so Engel's catalogue holds no 12-faced tile. Remaining: Grünbaum-Shephard and Wells (pre-1980 lists), later finds
("more polyhedral tiles have been found subsequently", unnamed there). Candidate status unchanged.
