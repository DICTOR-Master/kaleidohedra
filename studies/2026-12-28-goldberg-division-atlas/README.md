# The Goldberg Concordance (DICTO's name, 28 Dec 2026), with the division atlas

DICTO 28 Dec 2026: Goldberg's constructions do not exist in isolation: he worked only from paper models he already had (cutting,
joining, trimming), so all his papers are one connected study; what is solved should settle what is open, connections make the proofs,
and "if all divisions of parent solids are known there is probably little else to find". A new final paper on Goldberg will connect
his constructions and proofs across all his papers, built from a concordance of Goldberg that we also use to work through his papers.
Sources: Goldberg's Parts I-VII as in each Part's study; the 1979 rows from M. Goldberg, Convex polyhedral space-fillers of more than
twelve faces, Geom. Dedicata 8 (1979) 491-500, doi:10.1007/BF00183263.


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

## Division completeness (Fable, 29 Dec)
Fable area 1. Purpose: replace the atlas search for the two richest parents (truncated octahedron 14-I; 16-I) by a complete,
proved list, and settle 8-XXXVI. Scripts scripts/dc_*.py, outputs results/division-completeness/. Result in one line: the
atlas list is NOT complete (it holds 35 of 163 pairs for the truncated octahedron and 13 of 73 for 16-I); the complete list is
given here, every printed row with a formula is found in it except 8-XXXVI, whose formula 2024-28 occurs at no fraction.

**The definition (runner).** fractions9.py (the engine atlas.py runs): "Each candidate division is by planes (or half-planes)
through the centre, so the parts are the sign regions ... A division counts only if every part is carried onto the first by an
exact symmetry of the parent (signed permutation matrices about the corner centroid, or the named rotation)." The README phrase
is "divisions by the parent's own symmetries". Two exact readings, used below:
- STRICT: the parent P is cut into k convex parts with disjoint interiors, and a subgroup K of the symmetry group G of P permutes
  the parts transitively. (G = Oh, order 48, for the truncated octahedron; G = Td, order 24, for 16-I.)
- RUNNER (weaker): k convex parts, each the image of the first under some element of G (the images need not form a group orbit).
The runner additionally assumes central planes; that is proved here, not assumed (Lemma 1). The two readings differ as divisions
(example: the four quarter-wedges about a 4-bar axis, each halved through its 2-fold axis with the choices (+,+,-,+): every
eighth is an image of the first, no subgroup permutes them). The theorem is proved for STRICT at every k and for RUNNER at
k = 2, 3, 4 (which covers every printed row of these parents except the twelfths 8-XXXII, 6-XIII, 6-XIV, 7-XXXVI, sixths and
eighths of the truncated octahedron; those rows are FOUND, so only the negative verdict needs the reading, and 8-XXXVI is a
quarter). Restriction in both: CONVEX parts (every Goldberg piece is convex).

**Theorem.** Let P be the truncated octahedron or 16-I and G its symmetry group. Every STRICT division of P into k >= 2 convex
parts has as part P ∩ C, where C is, up to G, a cone of one of the classes H, L-A, L-B, L-C, F1, F2, F3, D below; the
combinatorial types (Goldberg formulas) of all parts are the 163 (fraction, formula) pairs of results/division-completeness/
dc_formulas_TO.out (k = 2, 3, 4, 6, 8, 12, 16, 24, 48: 14, 4, 43, 56, 14, 19, 1, 11, 1 pairs) and the 73 pairs of
dc_formulas_P16.out (k = 2, 3, 4, 6, 8, 12, 24: 4, 4, 46, 2, 5, 11, 1 pairs). For k = 2, 3, 4 the same holds under RUNNER.

**Proof outline.**
- Lemma 1 (cuts are central planes). Every element of G fixes the centre c, and c lies in some part, so (parts being images of
  one another under G) c lies in every part. A convex part A containing c has, with every point x, the segment cx; two parts
  with disjoint interiors that both contain c are therefore separated by a plane through c, and A = P ∩ C with C the convex
  polyhedral cone at c spanned by A. The cones tile space, and a symmetry that carries part to part carries cone to cone. So a
  STRICT division is the same thing as a tiling of the sphere by convex spherical polygons, permuted transitively by K <= G
  (a K-isohedral tiling), where hemispheres and lunes count as polygons.
- Lemma 2 (Euler count). For a K-isohedral tiling with tile stabiliser S, counting vertices (degree d_i >= 3, stabiliser order
  s_i, one term per K-orbit), edges and tiles in V - E + F = 2 gives  sum_i (d_i/2 - 1)/s_i = 1/|S| - 2/|K|.  Each orbit of
  vertices with trivial stabiliser contributes at least 1/2, so there is at most ONE vertex orbit that is not pinned to a
  rotation axis of K, and it is of one of three kinds: F1 a generic point (degree 3, S trivial), F2 a point on a mirror (degree
  4, S trivial), F3 a point on a mirror (degree 3, S a reflection). All other vertices are rotation-axis points of K: finitely
  many positions.
- Lemma 3 (two-corner tiles). A tiling by congruent lunes either has all lunes at one pair of poles, or is two hemispheres each
  cut into two lunes with the poles turned (k = 4). No vertices: hemispheres.
- The classes. H: half-space whose normal n is reversed by a symmetry (Oh: every n, two parameters; Td: n perpendicular to a
  coordinate axis, one parameter). L-A: k equal wedges about an axis a on which some symmetry acts as a rotation of order k >= 3
  of the plane a-perp, turned by any angle (Oh: k = 4, and k = 3, 6 about a 3-fold axis; Td: k = 4 about a coordinate axis by
  the 4-bar operation, k = 3). L-B: wedges whose two walls are each a mirror or hold a 2-fold axis perpendicular to the wedge
  axis (finitely many; machine list; the one continuous case, perpendicular walls where the 2-fold axis in one wall is the
  normal of the other, is L-C). L-C: quarter {n.x >= 0, m.x >= 0}, n along a 2-fold rotation axis that a symmetry
  reverses, m any direction perpendicular to n (the "twisted" quarters, e.g. 8-XXXIII). F1: for the rotation groups with three
  classes of axes (D2, D3, D4, T, O, and their conjugates in G) the tile is the hexagon (a, s_ab p, b, s_bc p, c, s_ca p) on a
  Coxeter triangle abc of the group and a free point p of the closed triangle (both mirror-image triangles; they are not
  equivalent when the group is D3 in Oh or D2 in Td); for the 4-bar group S4 the quarters with tile the triangle (p, s p, s^2 p)
  about the axis, p any point; for S6 the sixths with tile the kite (N, p, -R^2 p, R p). F2: eighths under C4h and D2d, twelfths
  under D3d, twenty-fourths under Th, p on a mirror (one parameter). F3: sixths under D3d (kites, two kinds of half-meridian),
  twelfths under Th (the pyritohedral pentagons), quarters under D2d (inside the S4 family). D: every corner on a rotation axis
  of K (finite; exhaustive machine search over all subgroups).
- From cones to formulas. For a family with parameter p the combinatorial type of P ∩ C(p) is determined by the signs of
  n_j(p).v (wall normals against the vertices v of P) and of det(q_i(p), v, w) (cone edges against the edges vw of P). For the
  H, L, F2, F3 and tripod families these are linear forms in p, so the types are the cells of an arrangement of lines (great
  circles); for S4 and S6 they are lines and conics. The script takes one exact sample point in every cell of every dimension
  (vertices, edge pieces, faces), rational or in one quadratic field, and reads the formula there.
- RUNNER at k = 2, 3, 4. k = 2: two convex cones tiling space are complementary half-spaces. k = 3: Euler's count leaves only
  three lunes at common poles, congruent, hence equal wedges; the carrying symmetry fixes the axis and acts on it as a rotation
  of order 3: class L-A or L-B. k = 4: with V <= 4 vertices of degree >= 3 the tilings by 4 congruent convex tiles are four
  wedges at common poles, the twisted hemispheres of Lemma 3, or four congruent triangles (a disphenoid fan). Wedges: a
  symmetry carrying a wedge to its neighbour acts on the plane across the axis as a quarter turn (L-A) or as the reflection in
  the shared wall (both walls reflective: L-B or L-C). Twisted hemispheres: the symmetry carrying a quarter to the other
  quarter of its hemisphere is the 2-fold rotation about n (L-C) or a mirror with normal m; in Oh every mirror normal is a
  2-fold axis (L-C with the roles of n and m exchanged), in Td n is then a coordinate axis (L-C) or a mirror normal (L-B).
  Disphenoid fan: each side length occurs on two edges that share no triangle, so opposite edges are equal and the four
  corners form a disphenoid; its own symmetry group H (D2 for scalene tiles, D2d for isosceles, Td for equilateral) permutes
  the tiles transitively and contains every isometry of one tile, so each carrying symmetry lies in H, and together they
  generate a subgroup of G that permutes the four tiles: the division is STRICT (class D or F1). In every case the first cone
  is a cone of the STRICT list.

**Certificate (exact; integers, rationals, one quadratic field per sample; floats only as a prefilter for polygon areas, every
kept candidate retested exactly).** Run on the compute host from scripts/, each well under 5 minutes, under 200 MB:
- `python3 dc_classify.py Td dc_discrete_Td.json` (2 s) and `... Oh dc_discrete_Oh.json` (40 s): subgroups (Td: 30 in 11
  classes; Oh: 98 in 33), class D by exhaustive search (Td: 7 cones; Oh: 12), L-B wedges (Td: 6; Oh: 9), and every family
  tested at interior, edge and end members by the exact tiling test (one test point in every sector at every vertex of the
  arrangement of all walls of all images; each must lie in exactly one image). FINAL ok both.
- `python3 dc_formulas.py P16 dc_discrete_Td.json dc_targets.json ../results/atlas/16-I.out dc_list_P16.json` (12 s) and the
  same for `TO ... 14-I.out` (18 s): all cells of all families, formulas, exact volume check (every listed part has exactly
  1/k of the parent's volume: 73 of 73, 163 of 163), comparison with atlas run 1 and with the printed rows. FINAL ok both.
- `python3 dc_crosscheck.py TO|P16 list.json <Part V fractions9.py>`: every listed part with rational walls rebuilt by the
  Part IV/V engine (its own vertex enumeration and formula code): 158 of 158 and 68 of 68 agree in formula and volume; 5 + 5
  parts with walls in a quadratic field are not rebuilt (the engine is rational only).
- Control, not part of the proof: `DC_EXTRA=40 python3 dc_random.py Oh dc_list_TO.json` and `DC_EXTRA=60 ... Td
  dc_list_P16.json`: brute force over all convex polygons with 3 to 5 corners among K.p and the axis points of K, for every
  subgroup class and 9172 + 2256 sample points p (270 s and 35 s); 8590 + 2668 tilings found, every one with its pair already
  in the list. The control can fail:
  with four known pairs removed from the list it reports them (with 40 extra points; with the 8 base points alone it does not,
  so this is a sampling control only).
- History of one fault, caught by the certificate: the first family list took the Coxeter triangles in one orientation only;
  the comparison with atlas run 1 showed 4 atlas sixths missing (110233-1(14), 111205-1(14), 2133-2(10), 2151-1(12)). Both
  orientations, the full half-meridians of the F2 families and the second F3 D3d family were added; after that all 35 and all
  13 atlas pairs are in the list.

**Atlas run 1 against the complete list.** All atlas pairs are in the list (35 and 13). Not in the atlas: 128 pairs for the
truncated octahedron and 60 for 16-I, because atlas.py tries only halves (normals with entries -3..3), two-plane quarters,
three-plane sixths, halved thirds and thirds on a grid: it has no eighths, twelfths, 16ths, 24ths, 48ths, no four-cone fans
(class D), no twisted quarters with a general turn, and none of the two-parameter families S4, S6 and the tripods. Divisions of
16-I that Goldberg prints and the atlas misses: 9-VI (333-38, the four-cone fan on three cube diagonals), 8-XXXIII (224-36,
twisted quarter), 8-XXXII (143-36, twelfth).

**Printed rows.** Truncated octahedron: 8-XVIII, 8-XIX, 8-XXXI, 8-XXVII, 9-IV, 9-V, 9-XIX, 10-XVIII, 10-XIX, 10-XXII, 10-XXVI,
12-VIII all found at their fraction; 6-XII, 7-XXI, 7-XXII, 7-XXII-0 have no printed formula in our files (candidates by face
and edge count are listed in the output). 16-I: 8-XXXII, 8-XXXIII, 8-XXXIV, 9-VI, 9-VIII, 9-XX, 12-IX found at their fraction;
6-XIII, 6-XIV, 7-XXXVI no printed formula held (the concordance text gives 7-XXXVI as "13 edges, 52-36", which is not a
possible pair: 13 edges and 7 faces need 8 vertices; the list has 52-26 with 13 edges at 1/12). "Found" means the formula
(combinatorial type) occurs at that fraction; metric identity with Goldberg's member is the drawing-first check of each paper,
not claimed here. Further printed symbols whose formula occurs in the lists are marked in the outputs (e.g. 9-IX, 9-X, 8-XV
at 1/4 of the truncated octahedron; 9-XXI, 9-XXX, 10-VI for 16-I); these are formula coincidences to be checked, not claims.

**8-XXXVI (2024-28; "1/4 of the 16-faced space-filler; 1/2 of the 11-faced space-filler").**
- Theorem A. No division of 16-I into congruent convex parts permuted by a subgroup of its symmetry group, at any fraction, has
  a part of type 2024-28. No division of 16-I into 2, 3 or 4 convex parts that are images of one another under symmetries of
  16-I (the runner's test) has a part of type 2024-28. (The eight-faced quarters are exactly 26-133, 125-44, 224-36, 404-28.)
- Theorem B (second reading). Every half of 16-I by its symmetries is the half by a plane with normal (0, 1, t), 0 <= t <= 1,
  up to symmetry; its types are 2036-66 (0 <= t < 1/3), 1127-155 (t = 1/3), 110227-6(10) (1/3 < t < 1), 11207-58 (t = 1).
  Every isometry of every such half is a symmetry of 16-I fixing the normal (scripts/dc_halves11.py: exact at the special
  values; on the open intervals the vertices are rational functions of t and the script counts, by Sturm sequences, the values
  of t at which a combinatorial automorphism not coming from 16-I preserves all distances: none). A halving of such a half by
  one of its own symmetries g is therefore by a plane through the centre of 16-I (g is a mirror of 16-I, or the 2-fold rotation
  about the normal), and the part is a quarter of class L-B or L-C, already in the list. So 8-XXXVI is not a half, by its own
  symmetries, of any 11-faced half of 16-I by its symmetries.
- Verdict: 8-XXXVI is provably not a part of 16-I by any such cut. If the printed row is right, the piece is cut by a plane
  that is not a symmetry cut of 16-I or of its half (or the parts are not all congruent by symmetries of the parent), or the
  printed formula is at fault; that is a drawing question for Part IV, outside this proof.

**Not proved, with the obstacle.**
1. RUNNER reading for k >= 5 (parts that are images of the first but not one orbit of a subgroup). Obstacle: it needs the
   classification of ALL tilings of the sphere by k congruent convex tiles, not only the isohedral ones, and that is not known in
   general (known: triangles, Davies 1967 and Ueno-Agaoka 2002; partial results for quadrangles and pentagons).
2. Non-convex parts: outside Lemma 1.
3. (Closed 29 Dec by the machine enumeration, section "Division completeness: machine enumeration (sphere cells, 29 Dec)"
   below.) The enumeration of the families with a free vertex orbit was a hand derivation from Lemma 2. It is now done by
   machine for every subgroup and every position of the free point; the result is the same list.
4. Not in Lean. The proof is on paper with an exact computer certificate. A Lean version would need spherical tilings and the
   Euler count; no such library exists in ours yet.

**Credits.** Isohedral tilings of the sphere and their enumeration by symmetry group: B. Grünbaum and G. C. Shephard, Spherical
tilings with transitivity properties (in The Geometric Vein, Springer 1981). Counting orbits against the Euler characteristic
of the quotient: the orbifold method of W. Thurston and J. H. Conway. Fundamental domains of the reflection and rotation groups
(Möbius, Coxeter triangles): H. S. M. Coxeter, Regular Polytopes. Monohedral triangle tilings of the sphere: H. L. Davies
(1967); Y. Ueno and Y. Agaoka (2002). The families met here are known isohedral types (trapezohedra, disphenoid, pyritohedral
pentagons, tetartoid and pentagonal icositetrahedron types of the tripod family); nothing about them is claimed as new. What
is new here is their intersection with the two Goldberg parents and the resulting complete lists. Engine and formula
conventions: Parts IV and V (fractions9.py). With Claude (Anthropic).

## Area 2: the 1979 printing faults (Fable, 29 Dec)
scripts/fa_lib.py, fa2_1979.py -> results/fable-areas/fa2_1979.out (FINAL ok, exact rationals); pictures fa2_render.py ->
fa2_render.png (floats, pictures only). The two-layer construction is rebuilt exactly: lattice coordinates (u, v), form
u^2 + uv + v^2, layer distance d with d^2 rational; a cell is the hexagon prism between the bisector surfaces of its layer and the
layers above and below. Shifts: Fejes Toth = half a lattice step, bee = a hexagon corner.
- Controls that pass: bee/bee = 12-VI's row (12 quadrilaterals, 24 edges, corners 6 of degree four, 8 of degree three); Fejes Toth
  with parallel ridges = 14-IV's row (8 hexagons, 6 quadrilaterals, 36 edges, 24 corners of degree three). Control that fails as it
  must: a wrong row. Volume of every cell = hexagon area x layer distance, in all seven stackings; every cell of a period is
  congruent to the first; the rows do not depend on the layer distance (three distances).
- 14-V (crossed ridges, four shift pairs): faces 6 hexagons, 4 pentagons, 4 quadrilaterals (as printed and as his text), 36 edges,
  24 corners of degree three. TRUE ROW: 36 edges, vertices 0,0,0,24. The printed 32 edges and 20 corners satisfy Euler's formula
  but not the edge count from the faces (6x6 + 4x5 + 4x4 = 72 = 2 x 36). 14-V is chiral (four proper symmetries, none improper);
  the stacking that alternates two ridge directions uses both hands, the stacking that turns through three ridge directions uses
  one hand.
- 14-V-0 (all six prism edges zero, d = 1/2 of the lattice step): 4 hexagons, 6 quadrilaterals, 4 triangles; 30 edges; 18 corners
  (6 of degree four, 12 of degree three). The lateral faces go from 5,5,5,5,6,6 to 3,3,3,3,4,4: four pentagons become triangles
  and two hexagons become quadrilaterals (his text says "the six pentagons become triangles").
- 13-II (bee end and Fejes Toth end; six combinations, all congruent): 2 hexagons, 4 pentagons, 7 quadrilaterals (= his text);
  30 edges; 19 corners (3 of degree four, 16 of degree three); one mirror. TRUE ROW: faces 0,0,2,4,7,0; 30 edges; vertices 0,0,3,16.
  The printed row (2, 6, 5; 31 edges; 0,0,0,10) is wrong in the faces, the edges and the vertices.
- 13-II-0 (d^2 = 7/24: three prism edges zero): 2 hexagons, 9 quadrilaterals, 2 triangles; 27 edges; 16 corners (6 of degree
  four, 10 of degree three); lateral faces 4,4,5,5,5,5 -> 3,3,4,4,4,4 as his text says.
- 13-IV (half of 14-IV): 14-IV is centrally symmetric. Central planes through no corner: 128 classes; those that cut ten faces
  give three types of 13-faced halves, all with 33 edges and 22 corners of degree three. Goldberg's Fig. 8 plane (vertical,
  through the prism axis, leaving the hexagon about a quarter of a side from a corner) gives face sizes
  10, 7, 7, 6, 6, 5, 5, 4, 4, 3, 3, 3, 3: this IS the printed eight-entry row 1,0,0,2,2,2,2,4 read as decagons down to triangles.
  The printed row is RIGHT; only the table heading (six columns) is too short. The two halves are congruent by the half-turn
  about the axis. Planes through the axis that cut ten faces give only this type.
- Drawings (300 dpi crops of Plates 1, 2 and Fig. 8 against fa2_render.png, by eye): 14-IV, 14-V (front face a pentagon), 13-II
  (Fejes Toth end up, bee end down), 13-IV plan and front view agree in structure; our 13-IV side view is seen from the other side.
- Corrected here: the 28 Dec line above "printed 32 edges, 20 corners, which fit 14-V-0's faces" is false (14-V-0 has 30 edges and
  18 corners).
- Not done: Lean count lemmas for these rows (not attempted in this session). No obstacle is known: the counts do not change
  under an affine map, so the face-data generator of Parts IV and VI can take the cells in the rational lattice coordinates used
  here; it needs one generated file per solid and a build. The counts above are exact (Python Fractions), not kernel-checked.

## Area 6: the chipless 10-faced union of Part III Fig. 11 (Fable, 29 Dec)
scripts/fa6_chipless.py -> results/fable-areas/fa6_chipless.out; fa6_angles.py -> fa6_angles.out (both FINAL ok). The search of
Part III was rebuilt from scratch, exactly: three pentagon prisms (types 2, 9, 3), the chipped half (8 faces at every slope
tested) and the chipless heptahedron, the convex unions U of the chipless heptahedron with its image in one face.
- Nine 10-faced convex unions exist: type 2 at slopes 5/2, 3, 13/4, 15/4 and type 9 at slopes 9/16, 5/8, 3/4, 7/8, 15/16; none
  for type 2 at 5/4, 7/4, 2 and none for type 3. In each the two parts are NOT congruent by the map used (a mirror in the wall
  composed with an affine flip); U has no symmetry but the identity and is not centrally symmetric.
- Edge test (proved: at an inner point of an edge of a tile in a tiling, the dihedral angles around the edge add up to pi or
  2 pi; so every dihedral angle of a space-filler is a term of such a sum of its own dihedral angles). Angles to 50 digits,
  candidate sums checked exactly. Controls pass (the three prisms, three chipped halves); controls fail as they must (regular
  tetrahedron, regular octahedron).
- RESULT: all nine 10-faced unions have a dihedral angle that no sum completes. NONE OF THE NINE FILLS SPACE.
- Chipless heptahedra themselves: 18 of the 30 built fail the same test (all six of type 3; type 2: one chip at slopes 2, 5/2, 3,
  13/4, 15/4, the other at 5/2, 13/4, 15/4; type 9: one at 9/16, the other at 5/8, 3/4, 7/8). The other 12 are not decided by
  this test (every angle can be completed; a tiling would still have to be found or excluded by another argument).
- Scope: proved for the nine members listed. For the whole family: on an interval of slopes where the structure is constant the
  angles are analytic in the slope, so a failure at one slope is a failure at all but countably many slopes of that interval;
  the exceptional slopes are not listed.

## Area 7a: pentagon prisms of types 2 to 5 (Fable, 29 Dec)
scripts/fa7a_pentagons.py -> results/fable-areas/fa7a_pentagons.out (all types, unions of at most 16 tiles) and
fa7a_pentagons_60.out (types 2 and 5, at most 60 tiles); FINAL ok. Exact (rationals; type 3 and 5 in Q(sqrt 3)). Each tiling is
verified first (no overlaps; cell area = orientations x pentagon area); the search lists EVERY convex union of tiles containing
one tile (closure under convex hull), and asks for a parallelogram or a centrally symmetric hexagon.
- Type 3: GROUPS, every member. Three copies about the 120-degree corner make a REGULAR hexagon (proof: B + E = 180 degrees and
  d = c + e make the three outer sides straight). So 7-III and its parts root at Fedorov's hexagonal prism.
- Type 4: GROUPS, every member. Four copies (quarter turns about the two right-angle corners) make a centrally symmetric hexagon
  with sides a + b, c + d, e. So 7-IV roots at Fedorov's hexagonal prism.
- Type 2 with c = e: GROUPS (four copies make a centrally symmetric hexagon, two ways).
- Type 2, generic member (c not e): the only convex union of up to 60 tiles is the single tile. Type 5, generic member: the same.
  Hand argument for the standard tiling of each: a convex union of two or more tiles forces, corner by corner, infinitely many
  tiles (type 2: vertex figures (A,B,D), (C,E on a side), (C,C,E,E); type 5: a tile forces the six-tile flower at A and the
  three-tile group at C, and so on). So in its standard tiling a generic type 2 or type 5 prism is no part of a parallelohedron:
  its root is its own plane tiling.
- Control: type 1 groups with two tiles (as 28 Dec).
- Corrected here: the 28 Dec float lead "types 3, 4: no union" (pentaroot.py) is false; types 3 and 4 group for every member.
  Cause not traced (its convexity test rejects unions with collinear corners: suspected, not shown).
- Not proved: (i) other tilings by the same generic type 2 or type 5 pentagon (needs the list of all tilings by that pentagon);
  (ii) special members of types 2 and 5 other than c = e; (iii) unions of prisms with non-parallel axes; (iv) types 6 to 9
  (7-VI to 7-IX): their tilings were not built here.

## Area 4: 12-X with P off the medians (Fable, 29 Dec)
scripts/fa4_12x.py -> results/fable-areas/fa4_12x.out (FINAL ok).
- Theorem (every inner point P, every 0 < d <= L). The cell is {x in the type 3 hexagon E1 O12 E2 O23 E3 O31, |z| <= L + d m(x)},
  m(x) = min over k of w_k(x)/p_k (w the barycentric coordinates of the triangle, p those of P). Proof: the layer group (120
  degree turns about the lattice points E) leaves m unchanged; for the reflection s in a triangle side, m(x) + m(s x) = 0 on each
  kite, hence everywhere; so the layer {|z| <= L + d m} and its image by the half-turn about a line E1E2 at height L fit exactly,
  with period 4L. Volume = 2L x hexagon area.
- Certificate: the kite identity and the volume, symbolic (sympy), True; five exact members (one on the medians as control, three
  off, one 12-X-0): printed rows (12 quadrilaterals, 24 edges, 6 and 8; reduced 6 quadrilaterals + 6 triangles, 21 edges, 9 and 2),
  18 touching cells (6 in the layer, 6 above, 6 below), none with a common inner point. Control that must fail (outer corners a
  quarter too high): fails.
- Not done: (i) Lean. Obstacle: the library has no lemma for a layer bounded by a group-invariant cap function with real
  parameters; tiling_of_cells needs one rational cell. A member-by-member Lean proof is an instance of tiling_of_cells; the
  theorem for every P needs the new lemma (plan in the area 3 section). (ii) "Not a union of 7-XXIX off the medians" is used as
  context from Part VII; it is not proved here as a theorem.

## Area 5: the eleven open Part VI symbols (Fable, 29 Dec)
scripts/fa5_open10.py -> results/fable-areas/fa5_open10.out (FINAL ok); picture fa5_render.py -> fa5_render.png. Every printed
formula of the eleven was looked up in the COMPLETE division lists of the truncated octahedron and 16-I (area 1) and in the atlas
runs of the ten parents.
| symbol | formula, edges | Goldberg's derivation | result |
|---|---|---|---|
| 10-I | 28-161, 16 | Koch 10/8-2 | in no list. Open: Koch's tables are not on file |
| 10-III | 46-72, 17 | two 7-XIV or 7-XVIII | in no list. A join; its parent (7-XIV: the double rhombic dodecahedron) is in the concordance; the join itself not built |
| 10-IV | 64-145, 18 | two opposite-hand 7-XXVII | in no list; join not built |
| 10-V | 64-226, 18 | two opposite-hand 7-XIV | in no list; join not built |
| 10-VI | 244-56, 19 | two opposite-hand 7-XIII | FOUND as a division: 1/6 of 16-I (see below) |
| 10-VII | 244-137, 19 | Koch 10/11-2 | in no list; Koch's tables not on file |
| 10-VIII | 244-137, 19 | two opposite-hand 7-XIII | in no list; join not built |
| 10-IX | (10)0-48, 20 | Koch 10/12-1 | in no list; Koch's tables not on file |
| 10-X | 541-3(10), 21 (row impossible; reading 541-2(12), 22) | half of the cluster of four 7-XXIX | half of 13-I (Part VI, 28 Dec); no division of the truncated octahedron or 16-I |
| 10-XXIII | 10144-48, 20 | half of the cluster of four 7-XXVII | in no list; the cluster (74-74) is not a parent in the concordance |
| 10-XXIV | 11251-(15), 23 (row impossible) | part of the 18-faced Loeckenhoff-Hellner filler | in no list; that parent is not in the concordance |
- 10-VI: 16-I cut by the four planes through its centre and the cube diagonals around one coordinate axis (the cone over a cube
  face) gives six parts carried onto one another by symmetries of 16-I; each has 10 faces, 19 edges, formula 244-56 = the printed
  row of 10-VI. Each part is halved by a mirror of 16-I into two mirror-image twelfths of formula 52-26 (7 faces, 13 edges): the
  formula of 7-XIII, and "two opposite-hand" as Goldberg says. So a space-filler with 10-VI's row is 1/6 of 16-I, and it fills
  space by the division rule.
  Drawing (Structural Topology 7, p. 42, against fa5_render.png, by eye): both are a shallow boat with one long edge across the
  top and the point below; the faces were not matched one by one. NOT established: that this sixth is a member of Goldberg's
  metric family "two 7-XIII" (7-XIII is 1/3 of the skewed double bee-cell; the twelfth of 16-I is 7-XXXVI in the concordance,
  with the same formula). Status: row and structure matched; identity with his solid open until 7-XIII and 7-XXXVI are compared.
- Count: of the eleven, 1 found as a division (10-VI), 1 already a half of 13-I (10-X), 9 not divisions of any parent searched:
  3 need Koch's tables, 4 are joins not yet built (10-III, 10-IV, 10-V, 10-VIII), 2 need parents not in the concordance.

## Area 7: the to-check root steps, one lemma each (Fable, 29 Dec)
scripts/fa7_roots.py -> results/fable-areas/fa7_roots.out; fa7_hexagons.py -> fa7_hexagons.out; fa7a_pentagons.py (area 7a);
all FINAL ok, exact. Steps entered in scripts/lineage.py; results/lineage.out and goldberg-concordance.json regenerated.
Before: 68 symbols ended at "to check". After: 36.
Settled:
- Lemma S1. Sommerville's tetrahedron No. 1 = 1/24 of the rhombic dodecahedron: its 24 images about one corner have no common
  inner points and their union is the rhombic dodecahedron (12 rhombs, 24 edges, corners 6 + 8; no overlap with its 18 nearest
  translates; volume = lattice cell). Control that fails: the Hill tetrahedron (its images make the cube). Roots 5-V, 5-VI-1,
  5-VI-0, 5-VII, 5-X at Fedorov's rhombic dodecahedron (the steps 5-V = 1/2 of No. 1 and special 5-IV = two No. 1 are Part I's).
- Lemma V1. 8-V (the stretched square bipyramid) = 1/6 of the rhombic dodecahedron stretched along a threefold axis, for every
  stretch: the bipyramid of Part IV is four No. 1 tetrahedra around a long edge; six bipyramids about a lattice point make the
  rhombic dodecahedron; the stretch commutes with the six symmetries used, so the six stretched pieces stay congruent. Checked
  at stretches 1, 1/2, 2, 7/3. Control that fails: a stretch along a fourfold axis (pieces not congruent). Roots 8-V, 8-XXIX.
- Lemma C1. The cube's centre pyramid: six make the cube. Roots 5-IX.
- Pentagon prisms (area 7a): type 3 (7-III, 7-III-s, 7-III-s-0) and type 4 (7-IV, 7-IV-s, 13-I, 13-I-0, 14-VIII) root at
  Fedorov's hexagonal prism; type 1 (7-I, 7-I-s) as on 28 Dec. Type 2 (7-II) and type 5 (7-V), generic member in the standard
  tiling: root = their own plane tiling (no convex union of up to 60 tiles but the tile itself).
- Hexagon prisms: type 1 (8-I) and type 2 (8-II), generic member: the only convex union of up to 40 tiles is the single tile
  (tilings verified; control: a centrally symmetric member reports itself). Root = their own plane tiling; the centrally
  symmetric members are Fedorov hexagonal prisms.
- By name only (no check needed): parallelepiped (5-I), rhombohedron (5-III, 5-IV), trapezoidal prism (5-VIII), the triangular
  prism of 5-XII (5-XII, 5-XIII, 5-XIV, 6-XV) end at Fedorov's parallelepiped by steps already in the table.
Still to check (36 symbols), each with its obstacle:
- ten-of-diamonds (8-X, 8-XI, 9-VII, 10-II, 10-XXV, 7-XXIII, 7-XXIV): no convex pair by a point reflection or a mirror in a face
  (28 Dec); unions of three or more copies in its tiling not searched (needs the three-dimensional form of the union search).
- pentagon prisms of types 6 to 9 (7-VI to 7-IX, 7-IX-s, 7-IX-s-0): tilings not built in area 7a.
- symmetric type 2 pentagon (7-II-s, 7-II-s-0) and symmetric hexagons (8-I-s, 8-I-s-0, 8-II-s, 8-II-s-0): a symmetric member is
  special and may group; the members were not read off the Part III and IV builds.
- rows that do not state the pentagon type (7-X, 7-X-0, 8-XXVIII, 6-XVIII).
- double rhombic dodecahedron, double rhombic honeycomb, diamond-seven (7-XIV, 7-XIV-0, 7-XXV, 7-XXVI, 6-XX), double triangular
  pyramid (6-XVI, 6-XVII), space-filling octahedron of 1977 (6-XI), capped quadrilateral prism (7-XXXIV-1, 7-XXXIV-2), doubly
  truncated rhombic prism (5-II-1, 5-II-0), symmetric tetrahedron of the first family (5-XI): the parent solids were not rebuilt
  from Goldberg's text in this area; each needs its source read and one exact build before a lemma can be stated.
Limits of the "own plane tiling" roots: one generic member each, the standard tiling, unions of prisms with parallel axes.

## Area 3: one Lean entry for the connections: pilot and plan (Fable, 29 Dec; entry NOT built)
Pilot (lean/Area3Pilot.lean, compiled against the built Part VII library in 32 s, axioms propext, Classical.choice, Quot.sound):
13-V as an instance of fillsSpace_half: `pilot13V = cell16 ∩ {(0,1,-2)·z ≤ 0}`, proof three lines from cell16_fillsSpace and the
half-turn c16HX. That the half has Goldberg's row is build13v.py (exact Python), not Lean.
Lemmas in the library (names as they stand): fillsSpace_half (HeptaHalf), fillsSpace_half_frame (P4HexPrisms),
fillsSpace_of_split and fillsSpace_of_split2, fillsSpace_inter_of_cover and fillsSpace_frame_inter_of_cover (Hepta7XXII),
fillsSpace_image, fillsSpace_conj, fillsSpace_image_of_conj, fillsSpace_slice, tiling_of_cells. Parents proved: truncOct,
cell16, cell16Half, cell16Quarter, goldberg13I, goldberg13III, the heptahedra and octahedra of Parts III and IV.
Instances, in order of cost:
| symbol | lemma | parent theorem | symmetry / data | new work |
|---|---|---|---|---|
| 13-V | fillsSpace_half | cell16_fillsSpace | c16HX, normal (0,1,-2) | done in the pilot |
| 12-VIII | fillsSpace_half | truncOct_fillsSpace | point reflection, the Part VII plane | one new lemma "central half": Q = -Q gives every central half; then one line |
| 10-XXII, 10-XXVI | the same central-half lemma | truncOct_fillsSpace | their planes | one line each |
| 12-IX | fillsSpace_of_split, n = 3 | cell16_fillsSpace | threefold turn of 16-I, wedge of Part VII | the wedge as an intersection of two half-spaces; cover and overlap by linarith |
| 10-VI (sixth of 16-I) | fillsSpace_inter_of_cover | cell16_fillsSpace | the six cube-face cones | six cones, as the sixths of Part IV |
| 10-XVIII, 10-XIX, 8-XVIII, 8-XIX, 8-XXXI, 8-XXVII, 6-XII | fillsSpace_inter_of_cover | truncOct_fillsSpace | cones of the area 1 list | cone normals from dc_formulas_TO.out |
| 12-X, 12-X-0 on the medians | fillsSpace_of_split read backwards is not available: needs a UNION lemma | goldberg7XXIX1_fillsSpace | four pieces about the axis | new lemma: if the tiles of a tiling group into congruent convex clusters, the cluster fills space (the pinwheel files of Part IV prove single cases) |
| 12-X, 12-X-0, every P | tiling_of_cells per member, or a new layer lemma | none | area 4 proof | new lemma: layer between graphs of a group-invariant function f and its negative; the proof of area 4 line by line |
| 14-IV, 14-V, 13-II and reduced forms | tiling_of_cells in the hexagonal frame (fillsSpace_conj) | none | exact cells of area 2 | generator of the cell certificate in the hexagonal frame; then 13-IV by the central-half lemma |
| 13-IV | central-half lemma | 14-IV | Fig. 8 plane | after 14-IV |
| 14-VI, 14-VII, 14-VIII, 13-I-0, 13-III-0 | as Parts IV and V (two-layer cells) | goldberg13I, goldberg13III | | restate from the existing certificates |
Order: central-half lemma; 12-VIII, 10-XXII, 10-XXVI, 13-V; 12-IX and the cone parts; hexagonal-frame cells (14-IV first);
the union lemma; the layer lemma last. Every step is a file of the existing kind; none needs a build over the usual gate.
Dependency graph for the paper: parent theorem -> lemma -> symbol, read off the table above and the root chains of
goldberg-concordance.json.

## Area 3 Lean: built (29 Dec)
Purpose: the connections of the concordance ("1/k of a parent") as Lean theorems, each an instance of one of a few lemmas, on
top of the built Part VII library. Files lean/Area3*.lean (new files; no file of the published entries is changed). Compiled
on the compute host file by file against the built library with scripts/area3_compile.sh (no lake build; longest file about 130 s).
Every theorem below: axioms propext, Classical.choice, Quot.sound; no sorry. Rows (faces, edges, formula, 1/k of the volume)
of every piece as typed in Lean: scripts/area3_rows.py -> results/area3_rows.out, exact, FINAL ok (not Lean).

**Lemmas (lean/Area3Lemmas.lean).**
| theorem | statement |
|---|---|
| fillsSpace_centralHalf | Q fills space, compact, convex, symmetric in the point c (z in Q gives 2c - z in Q): the half of Q on one side of any plane through c fills space. (fillsSpace_half with the point reflection.) |
| fillsSpace_centralHalf0 | the same for c = 0: Q = -Q gives every central half. |
| fillsSpace_orbitCone | orbit-cone lemma. Q fills space; isometries t_0..t_n fixing the origin map Q onto itself and map the distinct points u_0..u_n among themselves, with t_j(u_0) = u_j. Then Q cut by the cone {z : u_k.z <= u_0.z for all k} fills space. One lemma for thirds, quarters, sixths, 24ths: cover and disjointness are proved once (the cones are the regions nearest to each u_j; two of them are separated by the plane (u_k - u_j).z = 0). |
| isTiling_union, fillsSpace_cellUnion | union lemma. If the tiles of a tiling by P are grouped by a bijection into clusters h_a(K), K the union of finitely many placed copies of P, and K is convex, the clusters tile; second form: for a lattice tiling whose fundamental cluster is convex, the cluster fills space. |
| inner_isoR0, image_eq_of_inv | helpers: matrix isometries fixing 0 keep the inner product; an isometry mapping Q into Q with an inverse doing so maps Q onto Q. |
| fillsSpace_centralHalf_frame (Area3Cell14.lean) | central-half lemma in a frame: E linear, E(P) fills space, P = -P: E of every central half of P fills space. |

**Instances.** Parent theorems truncOct_fillsSpace (14-I) and cell16_fillsSpace (16-I) of the library.
| symbol | theorem (file) | statement | lemma | row checked (area3_rows.py) |
|---|---|---|---|---|
| all central halves of 14-I | area3_truncOct_centralHalf (Area3Instances) | truncOct cut by n.z <= 0 fills space, every n != 0 | central-half | |
| 12-VIII | area3_12VIII (Area3Instances); also the library's goldberg12VIII_fillsSpace (every t) | n = (0, 1, 3) | central-half | 104151-(20), 30 edges |
| 10-XXII | area3_10XXII (Area3Instances) | n = (1, 2, 2) | central-half | 3250-(16), 24 edges |
| 10-XXVI | area3_10XXVI (Area3Instances) | n = (0, 0, 1) | central-half | 104014-(16), 24 edges |
| halves of 16-I through a 2-fold axis | area3_cell16_axisHalf (Area3Instances) | cell16 cut by n.z <= 0, every n != 0 perpendicular to the x-axis | fillsSpace_half, half-turn c16HX | |
| 13-V | area3_13V (Area3Instances) | n = (0, 1, -2) | the line above | 110227-6(10), 27 edges |
| thirds of 14-I and of 16-I about (1,1,1), any turn | area3_truncOct_third, area3_cell16_third (Area3Instances) | Q cut by the 120 degree wedge p7cone a b c, a + b + c = 0 | p7_third of Part VII (fillsSpace_inter_of_cover) | |
| 10-XIX | area3_10XIX (Area3Instances) | the third y >= z, y >= x of 14-I | the line above | 1630-(16), 24 edges |
| 12-IX | area3_12IX, area3_12IX_eq (Area3Instances) | the third of 16-I of Part VII, every t; equal to the library's goldberg12IX t | the line above | 3135-5(10), 25 edges (t = 1/6) |
| 10-XVIII | area3_10XVIII, orbitCone_a3u4 (Area3Instances) | the quarter of 14-I in the cone x + y <= 0, x <= z, y <= z (on the rays (-1,-1,-1), (-1,1,1), (1,-1,1)); group: the half-turns about the three coordinate axes | orbit-cone, n = 4 | 1630-(16), 24 edges |
| 10-VI | area3_10VI, orbitCone_a3u6 (Area3Instances) | the sixth of 16-I over the cube face x = -1 (|y| <= -x, |z| <= -x); six rotations of the tetrahedral group | orbit-cone, n = 6 | 244-56, 19 edges |
| 6-XII | area3_6XII, orbitCone_vtx24, goldberg6XII_subset (Area3XII) | the 24th of 14-I nearest to the corner (0,1,2) (sector |x| <= y <= z) fills space; the eight-corner solid goldberg6XII of Part II lies in it | orbit-cone, n = 24 (rotation table checked on integers by decide) | 60-8, 6 faces, 12 edges; corners equal to those of goldberg6XII |
| 8-XVIII, 8-XIX, 8-XXVII, 8-XXXI | area3_8XVIII, area3_8XIX, area3_8XXVII, area3_8XXXI (Area3Instances) | truncOct cut by the cones of Part IV: the library theorems restated with the parent visible | fillsSpace_inter_of_cover (Part IV) | 1214-28 (16), 440-(12) (18), 341-1(10) (17), 161-28 (16) |
| 14-IV | c14Cert_check, cell14IV_image, area3_14IV (Area3Cell14) | the double Fejes Toth cell with parallel ridges, in lattice coordinates (u, v, w), tiles by its lattice of translations (certificate of Part I, one placed copy); every linear image fills space; the true cell hexF(cell14IV), lattice step 1, layer distance 1 | Cert.tiles_conj | 8 hexagons, 6 quadrilaterals, 36 edges, 24 corners of degree 3; corners = cell of fa2_1979.py |
| 13-IV | cell14IV_neg, area3_14IV_centralHalf, area3_13IV (Area3Cell14) | 14-IV is symmetric in its centre; every central half of every linear image fills space; 13-IV = the half by the plane 7u + 5v = 0 of Fig. 8 | central-half in a frame | faces 10,7,7,6,6,5,5,4,4,3,3,3,3; 33 edges; 22 corners |
| 14-V, 14-V-0 | area3_14V, area3_14V_image, area3_14V0_image (Area3Layers14V) | crossed ridges (top shift a1/2, bottom shift a2/2); stacking = the cell, its point reflection, a lattice of translations; every linear image fills space; 14-V-0 is the frame cell at d^2 = 1/4 | Cert.tiles_conj, two placed copies | 14-V: 6 hexagons, 4 pentagons, 4 quadrilaterals, 36 edges, 24 corners (the true row of area 2); 14-V-0: 4, 6, 4 triangles; 30 edges; 18 corners |
| 13-II, 13-II-0 | area3_13II, area3_13II_image, area3_13II0_image (Area3Layers13II) | bee end and Fejes Toth end; same stacking; 13-II-0 at d^2 = 7/24 | Cert.tiles_conj, two placed copies | 13-II: 2 hexagons, 4 pentagons, 7 quadrilaterals, 30 edges, 19 corners (the true row of area 2); 13-II-0: 2, 9, 2 triangles; 27 edges; 16 corners |
| 12-X, P off the medians | c12xCert_check, area3_12X (Area3Cell12Xa, b, c) | the member P = (1/5, 1/3, 7/15), L = 3, d = 1/2 of area 4's cell, placed with the layer normal along (1, 1, 1): triangle E1 = 0, E2 = (1, -1, 0), E3 = (1, 0, -1); it fills space by six placed copies (the cell, its two 120 degree turns about E1, and their images by the half-turn about the line E1E2 at height L) and the lattice (1, -2, 1), (2, -1, -1), 4L(1, 1, 1) | Cert.fillsSpace (certificate of Part I on the solid itself; check assembled row by row, Cert.check_of_rows) | 12 quadrilaterals, 24 edges, corners 6 of degree 4 and 8 of degree 3; corners = area 4's cell (area3_gen_12x.py) |
| 12-X-0, P off the medians | c12x0Cert_check, area3_12X0 (Area3Cell12X0a, b, c) | the reduced member, same P, d = L = 3/2 | the same | 6 quadrilaterals, 6 triangles, 21 edges, 11 corners |
| 12-X, P on a median | c12xmCert_check, area3_12Xmed (Area3Cell12Xmeda, b, c) | P = (1/4, 1/2, 1/4), L = 2, d = 1 (the union of four 7-XXIX-1), by the same certificate: a control of the method on a known case | the same | 12 quadrilaterals, 24 edges |

**Controls.** lean/Area3Controls.lean (proved): cell16_not_central (16-I is not symmetric in its centre, so the central-half
lemma cannot be used on it); wrongNormal_13V (for the normal (1, 1, -2) the half-turn does not exchange the sides: the swap
hypothesis fails); wrongPoint_10XVIII (one of the four points moved off its axis: the half-turns no longer permute them).
lean/Area3ControlFail.lean applies the lemmas in these three cases and is rejected by Lean with three errors, as it must be.
lean/Area3Cell12XControl.lean (proved): c12xBad_row0_fails, the certificate of 12-X with the half-turn taken at height L + 1/2: the
separation check fails. area3_rows.py: seven wrong cuts give rows that differ from the printed ones.

**How to rebuild.** scripts/area3_gen_xii.py, area3_gen_14iv.py, area3_gen_layers.py, area3_gen_12x.py write Area3XII.lean,
Area3Cell14.lean, Area3Layers14V.lean, Area3Layers13II.lean and the nine Area3Cell12X*.lean (the certificates come from
gencert_core.py of Part III; each generator also checks its data in Python, exactly: no two placed copies overlap, volumes add
up to the lattice cell; area3_gen_12x.py on the compute host, 6 s, output results/area3_gen_12x.out).
scripts/area3_compile.sh <file> compiles one file against the built library; order Area3Lemmas, Area3Instances, Area3XII,
Area3Controls, Area3Cell14, Area3Layers14V, Area3Layers13II, then for each of Area3Cell12X, Area3Cell12X0, Area3Cell12Xmed
the parts a, b, c, and Area3Cell12XControl. Times: 3 s, 4 s, 25 s, 4 s, 16 s, 65 s, 44 s; the 12-X parts 50 to 100 s each
(about 11 minutes for the nine), the control 40 s. The 12-X check in one piece (decide +kernel on the whole certificate, six
placed copies) did not go through the kernel; split into the small checks and the six separation rows it does. For an entry
the files go into the library folder as modules (`module` / `public import` / `@[expose] public section` headers as in the
other files) and one `lake build` of those targets is needed; that build has not been run.

**Second pass (29 Dec): 12-X for every inner point, sixths, volumes, rows in Lean.** All axioms: propext, Classical.choice,
Quot.sound; no sorry.
| item | theorems (file) | statement | how |
|---|---|---|---|
| 12-X, every P, every d | cellX_isTiling, area3_12X_family (Area3XFam, Area3XFamVol, Area3XFamTiling) | for every inner point P = a E2 + b E3 of the triangle (0 < a, 0 < b, a + b < 1), every L > 0 and every 0 <= d <= L, the cell cellX a b L d (the hull of its 14 corners E_i +- L N, O_ij +- (L - d) N, P +- (L + d) N; layer normal N = (1, 1, 1), E1 = 0, E2 = (1, -1, 0), E3 = (1, 0, -1)) fills space: six copies (the cell, its two turns about the axis through E1, and the three followed by the half-turn about the line E1E2 at height L) and the lattice (1, -2, 1), (2, -1, -1), 4L(1, 1, 1) | tiling_of_cells of Part II (the method of Part III's 7-XXIX with symbolic parameters): (i) 36 reductions of a pair of copies to the pair (cell, one copy); (ii) the cell against every other copy: layers two apart and far translates by fixed planes, the 48 near copies by a plane each (36 fixed lattice planes, 6 side planes and 6 face planes of the cell); (iii) the volume from below by 18 tetrahedra (153 separations), equal to a sixth of the lattice cell. Every inequality is a polynomial inequality in (a, b, L, d), proved by linarith from products of the constraints; the products are found by a linear programme in the generator |
| 12-X-0, every P | area3_12X0_family (Area3XFamTiling) | the same with d = L | corollary |
| rows of 12-X and 12-X-0 in Lean | cellX_faceData, cellX0_faceData (Area3XFamRow) | FaceData of Part IV for every inner point: 12-X (0 < d < L) has 14 corners, 12 faces, 24 edges, all faces quadrilaterals, 6 corners on 4 faces and 8 on 3; 12-X-0 has 11 corners, 12 faces, 21 edges, 6 quadrilaterals and 6 triangles, 9 corners on 4 faces and 2 on 3 | faceData_of_slack (Part IV) with symbolic slacks |
| sixths about (1, 1, 1), any turn | area3_truncOct_sixth (Area3Sixths) | for every direction u = (s, t, -s-t), not zero, the part of the truncated octahedron nearest to u among its six images under S6 (a wedge of 60 degrees about the axis, turned by any angle) fills space | orbit-cone lemma with a symbolic point |
| volumes | volume_half, volume_orbitCone (Area3Sixths) | a half cut off by a plane that a symmetry of Q reverses has half the volume of Q; an orbit cone of n + 1 points has 1/(n+1) | measure of a finite union with null overlaps |
| 1/k of the volume, pieces | area3_truncOct_centralHalf_volume (12-VIII, 10-XXII, 10-XXVI and every central half), area3_cell16_axisHalf_volume (13-V), area3_10XVIII_volume (1/4), area3_10VI_volume (1/6), area3_truncOct_sixth_volume (1/6), area3_6XII_volume (1/24; Area3XIIVolume) | k times the volume of the piece = the volume of the parent | the two lemmas |
| 13-III-0 | area3_13III0 (Area3Cell13III0) | Part V's theorem goldberg13III_fillsSpaceZ restated; P5Cell13z.lean of the Part V library, copied unchanged, compiles against the Part VII library (80 s) | restatement |

Checks of the data (scripts/area3_12xfam_check.py -> results/area3_12xfam_check.out, exact, FINAL ok): the corners of cellX equal
the corners of area 4's cell (fa4_12x.py) for the three certified members and 200 random rational (P, L, d); control: with the
half-turn lowered to height L - 1/4 the generator finds no separating plane for the copy above the cell. The generator
(scripts/area3_gen_12xfam.py with area3_12xfam_lib.py and the three area3_12xfam_*.lean text parts; compute host, 60 s) reports
"certificates not found: 0". Compile times: Area3XFam 48 s, Area3XFamVol 15 s, Area3XFamTiling 7 s, Area3XFamRow 130 s,
Area3Sixths 6 s, Area3XIIVolume 3 s. The layer lemma as a separate general statement (a layer between the graphs of m and -m)
was not needed and is not written: the family is proved directly.


### Third pass (29 Dec): rows, 1/3 volumes; union instance STOPPED PART WAY

Done, compiled on the compute host (each file one `lean` run under 5 minutes, exit 0, axioms propext, Classical.choice,
Quot.sound; no sorry):

| Item | Theorems, file | Statement |
|---|---|---|
| 1/3 volumes | p7cone_eq_orbitCone, area3_truncOct_third_volume, area3_cell16_third_volume, area3_10XIX_volume, area3_12IX_volume (Area3Thirds.lean) | the wedge of Part VII with a + b + c = 0 is the orbit cone of the three turns of (0, b, b + c); every third of the truncated octahedron and of 16-I about (1, 1, 1) has exactly a third of the volume; 10-XIX; 12-IX for every t |
| Rows of the cut pieces | area3_N_hull, area3_N_row for N = 12VIII, 10XXII, 10XXVI, 13V, 10XIX, 12IX, 10XVIII, 10VI, 6XII (Area3RowN.lean, one generated file each) | the piece equals the hull of its listed corners (the parent cut one plane at a time, hull_cut of Part IV), and Octahedra.FaceData: corners, faces, edges, faces by corners, corners by faces, equal to the printed row. 12-IX: the member t = 1/6 only |
| Rows of the certificate cells | area3_N_row_frame, area3_N_row for N = 14IV, 13IV, 14V, 14V0, 13II, 13II0 (Area3RowN.lean) | the same for the cell in the frame of the layers and for its image by hexF |
| 6-XII | area3_6XII_eq (Area3Row6XII.lean) | truncOct ∩ orbitCone vtx24 = goldberg6XII (Part II's eight corners): closes item 3 below |
| Control | Area3RowControlFail.lean | the 6-XII row with 13 edges: rejected (decide proves it false) |

Generator scripts/area3_gen_rows.py (run on the compute host; results/area3_gen_rows.out, FINAL ok: 15 rows equal to the
printed rows). The rows of 8-XVIII, 8-XIX, 8-XXVII, 8-XXXI are already in the Part IV library (fd_goldberg8XVIII and
siblings). Area3XII.lean: my rotZ renamed rotZ24 (it clashed with HexaWedge.rotZ of the library); recompiled.

Union instance (12-X on a median = four 7-XXIX-1): NOT FINISHED, stopped on instruction (budget), 29 Dec.
- Finding: the library's tiling pin3_isTiling (turns only) has no four tiles with a convex union (searched on the compute
  host, three members). The four pieces of Part VII (p7_x_union1.py: pieces 0, 6, 54, 60, two pairs of opposite hand) are
  P, its mirror image in the base plane z = -1 - g, its mirror image in the side wall x - √3 y = 1, and both. They belong
  to a second tiling, the six pieces of the prism reflected in the five walls of the prism, which is not in the library.
- Written, not yet compiled through: scripts/area3_gen_union.py, area3_union_lib.py, area3_union_tiling.lean (they write
  Area3Union.lean: the mirror tiling `utiling`, 72 maps and a lattice, by tiling_of_cells; cells of the wall arrangement;
  canonical form of the 72 maps, tables exact, FINAL ok). First compile gave three errors, corrected in the text; the
  second compile timed out at the 285 s limit (exit 124) with no error shown; likely slow step uMap_canon (72 maps x 3 coordinates in one tactic call), to be split. Area3Union.lean is not in lean/ for that reason.
- Next step: (1) compile Area3Union.lean (`area3_compile.sh Area3Union`) and repair until `utiling` passes; (2) second
  file: K = ⋃ j, uTau g j '' pin3 f g; hull H of the 14 corners (five roof corners of P, two more of ρP, and their mirror
  images; the eight base corners are midpoints); K ⊆ H by corners; H ⊆ K: H meets every other tile in a null set (tiles in
  other cells by the levels 0 ≤ l0, l1 ≤ 1 and two layers; the 20 other tiles of the four prisms by sep_null with the
  images under uTau of Part III's planes of pin3_int_0_k, c = 0 to be checked), and an open part of H outside the closed
  set K would have positive volume; (3) isTiling_union with e the regrouping ((k, c), x), j ↦ (((k, c), j), x), hg by rfl.
  No mathematical obstacle is known.


(Items 1, 3 and 4 of the list below: 1 and 3 are closed by the third pass above; 4 is in the state described there.)

**Left, with the obstacle.**
1. Rows in Lean for the other pieces (faces and edges of the halves, thirds, quarter, sixths, 24th, and of the certificate
   cells 14-IV, 13-IV, 14-V, 13-II). In Lean now: the complete rows of 12-X and 12-X-0 (every P) and the 1/k volumes listed
   above. Not in Lean: faces and edges of the others (exact Python, area3_rows.py), and the 1/3 volume of the thirds 10-XIX
   and 12-IX (p7_third of Part VII is not an orbit cone). Obstacle, not mathematical: each cut piece is typed as "parent cut
   by half-spaces"; FaceData needs it as the hull of its corners, i.e. one more generated file per piece (the cut hull by
   convexHull_inter_halfSpace of Part IV, then the slack table). Not done.
2. Drawing match. Outside this task; the theorems keep the names area3_..., and scripts/concordance.py does not pick them up.
3. 6-XII: equality of goldberg6XII (eight corners) with the 24th. Proved: inclusion (goldberg6XII_subset), the 1/24 volume,
   and, in Python, equal corner sets. The other inclusion needs the truncated octahedron by its 14 inequalities; not done.
   Part II's HexaXII.lean cannot be imported together with Parts III to VII (HexaClam.lean and HeptaHalf.lean both declare
   GoldbergRevisited.fillsSpace_half).
4. The union-lemma instance (12-X on a median as four 7-XXIX-1). The fact itself (12-X on a median fills space, every member)
   is now a case of area3_12X_family. The instance of isTiling_union is not built. What exists: the explicit tiling of
   7-XXIX-1 (pin3_isTiling of Part III: 12 copies and a lattice, so the family is not only existential) and the union lemma.
   Obstacle: the lemma needs the union of the four pieces to be convex, i.e. equal to the hull of the 14 corners; "hull inside
   the union" is a covering statement with symbolic (f, g) in the root-3 coordinates of Part III, which needs a second
   separation proof of the size of the one above (the hull against every other pinwheel piece). Not mathematical; not done.
5. 14-VI and 14-VII: (updated 29 Dec) rebuilt exactly as Dirichlet regions of the 13-III honeycomb (study
   2026-12-29-goldberg-14-VI-VII: 14-VI at D = 3/4, G < 1; 14-VII on D = 1/4 + G/2); 14-VI drawing MATCHED (Fig. 3), 14-VII
   undecided. Left: their Lean certificates.
6. 14-VIII, 13-I-0, 13-I: (updated 29 Dec, Lean (29 Dec 2026): scratch branch, not yet in a Palomar entry) the five regions of
   the 13-I Dirichlet family are PROVED for every 0 < a < 1/2, h > 0 (c13_region1 to c13_region5: face counts, face rows,
   corner degrees; hull of symbolic corners), with controls. 14-VIII: the region t < D < 1/4 + t^2 has its row and the face
   kinds of his text (r3_rhombs, r3_kites, r3_equal_incline); NOT established: congruence or affine equivalence with his
   drawing (fit B79 not made); the earlier two-layer rebuild does not match his text (vertical kites, unequal inclinations).
   Detail: goldberg-revisited README, Part V block.
7. 14-V, 14-V-0, 13-II, 13-II-0 over every layer distance: proved for one layer distance each with all linear images; the
   family is not one theorem because Cert needs rational corners. The symbolic method used for 12-X would apply (parameters:
   the layer distance); not done.
8. The other printed parts of 14-I and 16-I (9-IV, 9-V, 9-XIX, 7-XXI, 7-XXII; 8-XXXII to 9-XX) are not restated here.
With Claude (Anthropic).

## Division completeness: machine enumeration (sphere cells, 29 Dec)
DICTO, 29 Dec 2026: the parked item "machine enumeration of the one-free-orbit families per subgroup" unparked. Purpose:
replace the one hand step of the completeness proof (which families F1, F2, F3 exist; obstacle 3 above) by an enumeration
that a machine carries out for every subgroup and every position of the free point. Result in one line: **the lists stand
exactly, 163 pairs for the truncated octahedron and 73 for 16-I; the hand step missed nothing and added nothing.** One gap
in the earlier certificate was found and closed (the S6 family at the equator; no pair changes).

**Known / new.** Known: isohedral tilings of the sphere and their types (Grünbaum and Shephard 1981); the Euler count per
orbit (orbifold method, Thurston, Conway); arrangements of great circles and their cells (classical). New here: the
enumeration by symbols for all 33 + 11 subgroup classes with the realisation regions computed exactly, and with it the
confirmation of the two lists. Nothing about the tilings themselves is claimed as new.

**The routine (scripts/sphere_cells.py; the same file serves the Archimedean stretch study).** Input: great circles
n_i . x = 0 with exact normals. Output: every cell of the arrangement, of every dimension (open cells, arcs, vertices),
with its sign vector and one exact sample point, and the orbits of the cells under a group that permutes the circles.
Method: three independent circles cut the sphere into 8 triangles; each further circle splits the convex cells it
crosses; every vertex is +-(n_i x n_j) brought to a canonical multiple, so numbers do not grow. Built-in controls: all
sign vectors different, no zero sign in an open cell, exactly one in an arc, Euler V - E + F = 2. It can also work inside
one convex region (used below to refine a cell).

**Step 1, the symbols (scripts/dc_symbols.py).** For a subgroup K and a kind of free point p (stabiliser trivial, or p
on one mirror of K; every mirror of K taken separately) a symbol is the cyclic list of all map vertices on the boundary
of one tile, written as labels: axis points of K and cosets g.p. Conditions read from the labels alone: 3 to 5 places
(Euler); the tile stabiliser S is the set of elements carrying the list to itself; the number of tiles at each vertex is
an integer of at least 3; the Euler equation of Lemma 2; every edge is shared with a second tile g.T, g outside S,
reversed for a rotation and in the same sense for an improper element. The three kinds of Lemma 2 (free point: 3 places,
S trivial; point on a mirror: 2 places with S trivial, or 3 places with |S| = 2) are re-derived by the script from the
Euler inequality. Every sequence admitted by the Euler equation is tried: 74,073 for Td, 1,740,580 for Oh.
Candidates: **34 symbols for Td, 281 for Oh** (up to K, rotation and reversal).
**Step 2, where a symbol is realised (scripts/dc_cells.py).**
- A symbol is VALID at p if its corner points form a convex polygon in the given order (straight corners allowed, at
  least three true corners). This depends only on the signs of the determinants D_ijk(p) of triples of corner points.
- Lemma (covering). On a connected set of positions of one kind on which a symbol stays valid, the K-images of the tile
  fill the sphere everywhere or nowhere. Proof: the abstract tiles glued by the symbol map to the sphere, each tile onto
  its polygon; neighbours lie on opposite sides of a shared edge, so the map is a covering branched at most at the
  vertices; its degree and the angle sum at each vertex are integers that vary continuously, hence constant.
- So the question is decided on each cell of the arrangement of: the mirror circles of K; the great circles that are
  linear factors of the D_ijk (each D_ijk is factored over Q); two circles through each special point (every axis point
  of K, the zero lines of semidefinite quadratic factors, rational zeros on a mirror, points where two corners coincide
  or are opposite). Factors that are indefinite conics (they occur for T and O) or have irrational zeros on a mirror
  (Th, the golden ratio) are certified to keep one sign on the cell by an exact sufficient test; a cell where this failed
  would be printed as OPEN. **No cell is open** in any of the 44 classes.
- At the exact sample of every cell: valid or not, then the exact tiling test of dc_lib.py.
- Inside every cell where a symbol tiles, the arrangement is refined by the forms that fix the part of the parent (walls
  against parent corners, cone edges against parent edges): great circles in open cells; points along arcs, rational or
  in one quadratic field; for the two groups with conic walls (S4, S6) the exact line-and-conic chart of dc_quad.py, one
  hemisphere at a time, after the script has checked that the symbol tiles on every cell of that hemisphere. The formula
  is read at one exact sample of every refined cell, and every new pair is checked to have exactly 1/k of the parent's
  volume.

**Results (results/division-completeness/dc_symbols_*.out, dc_cells_TO.out, dc_cells_P16.out; FINAL ok both).**

| parent | group | candidate symbols | realised | pairs from the free-orbit families | list rebuilt with the machine families |
|---|---|---|---|---|---|
| truncated octahedron | Oh, 98 subgroups in 33 classes | 281 | 145 | 131 (1/4: 34, 1/6: 55, 1/8: 14, 1/12: 19, 1/24: 9) | 163 = the list |
| 16-I | Td, 30 subgroups in 11 classes | 34 | 30 | 51 (1/4: 38, 1/8: 4, 1/12: 9) | 73 = the list |

Groups whose symbols are realised, with the hand class they reproduce: D2 (both classes in Oh), D3, D4, T, O (F1 tripods,
both mirror-image triangles); S4, S6 (F1); C4h, D2d (both classes), D3d, Th with p on a mirror (F2); D3d, Th, D2d with p on
a mirror and |S| = 2 (F3). Candidate symbols that are never realised: all 18 of the two D2h classes, all 35 of D4h, the
generic-point symbols of C4h, D2d and D3d, one of the two mirror symbols of C4h, 4 of the 12 of D4, 48 of the 96 of O,
12 of the 48 of Th. The hand list has none of them; the machine excludes them by the exact tiling test on every cell.
The four sixths that the first hand list had missed (110233-1(14), 111205-1(14), 2133-2(10), 2151-1(12); the orientation
fault) are found by the machine.

**Against the hand list.** Machine pairs not in the list: none. Pairs of the hand families F1, F2, F3 (free corner off the
axes: 130 and 51) not found by the machine: none. List entries tagged F1/F2/F3 (117 and 47): all found. Hand family members
with the free corner on a rotation axis (8 and 3 pairs) are of class D or reflective wedges, as they must be.
**One gap closed.** The chart used for the S6 family (p = N + x e1 + y e2) cannot reach the positions of p at right angles
to the 3-fold axis. There the kite (N, p, -R^2 p, R p) has a straight corner and is the triangle (N, p, R p); it tiles
(machine: 4 arcs and 4 vertices of the equator per symbol). These members were not sampled by dc_formulas.py. Their
formulas are all in the list; one of them (1/6, 161-28) was in the list only through another family.

**Controls.** Pass: both parents FINAL ok; no open cell; every new pair has exact volume 1/k. Must fail, and do:
with the class T left out (`... 0 999 27`) 8 hand pairs are reported missing and the rebuilt list has 156 pairs, not 163;
with S4 left out for 16-I the rebuilt list has 49, not 73 (dc_cells_TO_control.out, dc_cells_P16_control.out).
The brute-force sampling control dc_random.py of the earlier section stays as an independent check.

**Run** (compute host, from scripts/, each under 2 minutes): `python3 dc_symbols.py Td|Oh symbols.json` (1 s, 11 s);
`python3 dc_cells.py Td symbols_Td.json dc_list_P16.json dc_discrete_Td.json out.json` (30 s) and the same for Oh with
dc_list_TO.json, dc_discrete_Oh.json (86 s). Needs sympy (factoring only).

**Scope, and what is still not machine-enumerated (obstacles named).**
1. Tiles with fewer than three corners (half-spaces and wedges, classes H, L-A, L-B, L-C) are outside this enumeration;
   they rest on Lemma 3 as before. Obstacle: a wedge has two opposite corners, so the convex-polygon test does not apply;
   a separate symbol calculus for lunes is needed. Class D (no free orbit) was already a machine search.
2. The covering lemma and conditions (n) to (g) are proved on paper, not in Lean.
3. Obstacles 1, 2 and 4 of the section above are unchanged (runner reading for k >= 5, non-convex parts, Lean).

**Credits.** As in the section above; arrangements of great circles: classical (Grünbaum, Arrangements and Spreads, 1972).
With Claude (Anthropic).

## Division completeness for the other eight parents, and the new-types census (29 Dec)
DICTO, 29 Dec 2026: "have we done every cut of Goldberg in every combination... have we found many new solids unmentioned by
Goldberg in this manner, but perhaps discovered by others". Purpose: (A) the complete list of divisions for the eight atlas
parents that had only the atlas search; (B) a count, by face number, of the part types Goldberg did not print, with a
prior-art check. Result in one line: **the eight lists are complete under the STRICT reading (179 pairs in all); over the ten
parents there are 337 different combinatorial types of parts, of which 246 are not printed by Goldberg in the rows we hold;
no later source we could read lists any of them; Koch 1973 and Engel 1981 could not be read, so "found by others" stays open.**

**Known / new.** Known: the method (isohedral tilings of the sphere, Grünbaum and Shephard 1981; orbit count, Thurston,
Conway; the theorem and its proof are those of the two sections above, unchanged). New here: the same routine run for the
eight further parents, the type of every part by an exact canonical code, and the census. Every part is a congruent part of a
space-filler, so it fills space; that is all that is claimed of a "new" type.

**Scope (say so).** Each parent is ONE exact member of its family, the member the atlas used (scripts/dc_parents.json,
written from the Part V engine): pencil cube (corners (+-1, +-1, +-1), (0, 0, +-2)), symmetric hexagonal prism
hexprismH(1, 1/2, 1/2, 2), ten-of-diamonds, 12-II = cell12H(1, 3/2, 1/2, 1/3, 1), 12-II-0 (same with L = 0), 12-V = trapH(2, 2),
12-V-0 = trapH(0, 0), and the 11-faced half of 16-I by a coordinate plane (type 2036-66). Another member of a family can have
another list. Reading: STRICT (k convex congruent parts permuted transitively by a subgroup of the parent's symmetry group);
central planes by Lemma 1. The full isometry group of each member was computed independently (all maps fixing the centre that
permute the corners) and equals its group of signed permutations: orders 16, 8, 8, 8, 8, 4, 4, 4.
Classes H, L-A, L-B, L-C (half-spaces and wedges) rest on the hand Lemma 3, as before; every listed cone of these classes
is certified by the exact tiling test. Classes D and F are machine enumerations (every subgroup class; sphere_cells.py).
One addition to the routine: with the inversion in the group every central plane halves, and the halves are read at one
sample in every cell of the arrangement of the great circles v-perp (v a corner), on the whole sphere.

**(A) The lists (scripts/dc_parents.py; results/division-completeness/dcp_<parent>.out and .json; FINAL ok for all).**

| parent (one member) | group, order | volume | subgroups / classes | pairs (fraction, formula) | types | by fraction |
|---|---|---|---|---|---|---|
| 11-faced half of 16-I | C2v, 4 | 32 | 5 / 5 | 7 | 7 | 1/2: 6, 1/4: 1 |
| pencil cube | D4h, 16 | 32/3 | 35 / 27 | 35 | 37 | 1/2: 7, 1/4: 18, 1/8: 9, 1/16: 1 |
| symmetric hexagonal prism | D2h, 8 | 6 | 16 / 16 | 26 | 26 | 1/2: 10, 1/4: 15, 1/8: 1 |
| ten-of-diamonds | D2d, 8 | 4/3 | 10 / 8 | 41 | 47 | 1/2: 6, 1/4: 30, 1/8: 5 |
| 12-II | D2h, 8 | 17 | 16 / 16 | 33 | 36 | 1/2: 19, 1/4: 13, 1/8: 1 |
| 12-II-0 | D2h, 8 | 5 | 16 / 16 | 22 | 22 | 1/2: 11, 1/4: 10, 1/8: 1 |
| 12-V | C2v, 4 | 58/3 | 5 / 5 | 9 | 9 | 1/2: 8, 1/4: 1 |
| 12-V-0 | C2v, 4 | 10/3 | 5 / 5 | 6 | 6 | 1/2: 5, 1/4: 1 |

Volumes are exact, in the units of dc_parents.json; every listed part has exactly 1/k of it. The pairs, each with its class,
the subgroup classes that carry it and the printed rows with the same formula, are in the .out files (section COMPLETE LIST).
Against atlas run 1: every atlas pair is in the list (6, 15, 16, 9, 20, 13, 5, 5); the lists add 1, 20, 10, 32, 13, 9, 4, 1.
Printed rows of these parents with a formula: all found at their fraction for these members (8-XII, 8-XXXV, 9-II, 9-II-0,
10-XIII; 8-IV, 9-III; 8-X, 8-XI, 9-VII; 8-IX, 9-X, 9-X-1, 10-XXI; 9-X-2; 8-XX, 9-XI-1, 9-XI-2, 10-XX; 9-XI-0; 9-XX), except
8-XXXVI (2024-28), which occurs at no fraction of the 11-faced half, as Theorem B above says. 8-X and 8-XI (quarters of the
ten-of-diamonds), which atlas run 1 did not reach, are found. The four seven-faced pencil-cube rows without a printed formula
are found as Federico types: 7-XXXII (F18) at 1/2, 7-XXXIII (F22) and 7-XXXV (F40) at 1/4, 7-XXXIV (F36) at 1/8.

**Controls.** Pass: FINAL ok for the eight; no open cell; exact volumes; every atlas pair found; the hand families F1-F3
give nothing outside the lists; brute force over polygons on sample orbits (40 to 2188 orbits per parent) finds no tiling
outside the lists; one example of every type rebuilt by the Part IV/V engine agrees in formula and volume (190 of 190, none
with irrational walls). Regression: the same script on the truncated octahedron and on 16-I gives exactly the recorded lists
(163 and 73 pairs; 183 and 75 types). Must fail, and do (a subgroup class not allowed to carry a division): 11-faced half
without C2: 3 not 7; pencil cube without D2 (class 11): 32 not 35, without D4: 32; hexagonal prism without the inversion
class: 24 not 26, without D2: 17; ten-of-diamonds without D2: 30 not 41, without S4: 33; 12-II without the inversion class:
22 not 33; 12-II-0: 17 not 22; 12-V without C2: 3 not 9; 12-V-0: 3 not 6.

**(B) Census (scripts/dc_census.py; results/division-completeness/census.out, census.json; FINAL ok).** A type is the
combinatorial type of a part: the canonical code of its edge graph with its embedding, mirror images identified (exact).
Compared with Goldberg by structure where we hold the structure, by formula otherwise: 5 faces (both types are his); 6 faces
(the rebuilt rows of the 5 Dec study); 7 faces (Federico number, read exactly from Federico 1975 Table I by faces,
vertices, automorphisms and spanning trees, against Goldberg's sixteen numbers); 8 faces (rebuilt rows by the same four
invariants, the other rows by printed formula); 9 to 12 faces (printed formulas of Parts V to VII); 13 and more (1979 table
with the corrected rows).

| faces | types | Goldberg's type | formula printed, type not decided | new, formula printed | new formula | NEW |
|---|---|---|---|---|---|---|
| 5 | 2 | 2 | 0 | 0 | 0 | 0 |
| 6 | 6 | 6 | 0 | 0 | 0 | 0 |
| 7 | 19 | 15 | 0 | 1 | 3 | 4 |
| 8 | 47 | 16 | 7 | 7 | 17 | 24 |
| 9 | 78 | 0 | 26 | 0 | 52 | 52 |
| 10 | 95 | 0 | 15 | 0 | 80 | 80 |
| 11 | 61 | 0 | 0 | 0 | 61 | 61 |
| 12 | 23 | 0 | 2 | 0 | 21 | 21 |
| 13 | 6 | 0 | 2 | 0 | 4 | 4 |
| all | 337 | 39 | 52 | 8 | 238 | 246 |

As different formulas the new ones number 3, 18, 35, 61, 50, 21, 4 for 7 to 13 faces. 65 of the 246 occur only in the eight
parents of part (A) (7 faces: 1; 8: 10; 9: 21; 10: 21; 11: 10; 12: 2). What "NEW" means, exactly: not printed by Goldberg in
the rows we hold. Cautions: (1) "formula printed, type not decided" (52 types) are counted as NOT new although two types can
share a formula; for 9 faces and more we hold Goldberg's formulas, not his structures. (2) 15 new formulas have the face
vector of a printed row with another vertex vector (marked "near" in census.out): a special member or a misprint is possible;
each is a drawing question. (3) Goldberg had no table for 11 faces, so all 61 are new by default. (4) One member per parent.
- Seven faces: parts of Federico types F14, F15, F25, F26, which are not among Goldberg's sixteen. F15 occurs widely (1/8 of
  the truncated octahedron, 1/6 and 1/8 of 16-I, 1/4 of the hexagonal prism, 1/8 of the ten-of-diamonds, 1/4 of the 11-faced
  half). F25 (1/24 of the truncated octahedron, 1/12 of 16-I) is the number Goldberg PRINTED for 7-XXVI, whose rebuild is F22
  (table traps S2); so F25 may be his after all, a drawing question for Part III.
- Twelve faces: 21 new formulas. From the eight parents: the half of 12-II (10020315-1(18), 29 edges, the candidate of
  28 Dec) and a half of 12-II-0 (10000434-3(14), 27 edges: one decagon, four pentagons, three quadrilaterals, four
  triangles). The other 19 are quarters of 16-I (12) and halves, quarters and sixths of the truncated octahedron (7).
  12-VIII and 12-IX are found as printed.
- 8-XXX: the list has 1331-(12) (quarter of the hexagonal prism, eighth of the truncated octahedron), the formula the table
  traps study gives as the possible correction of the printed 3113-(12); status of that row unchanged.

**Prior art (sources read 29 Dec; library first: only Koch 1973 as a link, Federico 1975, and the facet-number papers of
Bochis, Sabariego and Santos, which give bounds and no type lists).**
- E. Schulte, Combinatorial Space Tiling (arXiv 1005.3836; read in full). A survey of combinatorial tilings; no list of
  space-fillers by face number, Goldberg not cited; cites Engel's 38-faced examples. Lists none of our types.
- W. Ghang, Z. Martin, S. Waruhiu, Surface-area-minimizing n-hedral tiles (arXiv 1305.1590; read in full). Its candidates for
  n = 8, 12, 13 are Goldberg's own (8-VI, 12-VIII, 13-IV); competitors named: rhombic and elongated dodecahedron, 13-I,
  13-II. No tile outside Goldberg's lists, none with a decagon.
- MathWorld, Space-Filling Polyhedron (page read). Names the classical fillers and Goldberg's counts ("16 of the 34"
  heptahedra; pre-1980 counts 16 dodecahedra, 4 thirteen-hedra); Engel's 172 with 17 to 38 faces. None of our types.
- M. Bernhard, The Josehedron (arXiv 2604.07160; abstract page). A new 12-faced plesiohedron with 4 triangles and 8
  quadrilaterals, 12 corners, 22 edges. Not one of our 12-faced types (none has only triangles and quadrilaterals).
- O. Delgado-Friedrichs and M. O'Keeffe, Isohedral simple tilings (Acta Cryst. A61, 2005; abstract through a search record):
  no isohedral simple tiling has a tile with fewer than 14 faces, so that catalogue holds none of our types (all have at
  most 13 faces).
- Wikipedia, Plesiohedron (page read): no counts by face number, none of our types.
- NOT REACHED: E. Koch, Z. Kristallogr. 138 (1973) 196-215 (117 types of Dirichlet cells of cubic orbits, up to 23 faces, by
  a secondary source) and P. Engel, Z. Kristallogr. 154 (1981) 199-215: publisher pages refuse or show the abstract only.
  These are the likeliest places for parts of the truncated octahedron and of 16-I under cubic groups to have appeared.
  B. Schmitt's thesis (2016) not opened.
- Two web searches (a convex 12-faced space-filler with a decagonal face; space-filling heptahedra beyond Goldberg's 16
  types): nothing found.
Verdict per type, for all 242 new types with at most 12 faces and both 12-faced candidates of the eight parents: NOT FOUND in
the sources read; NOT CLEARED, because Koch 1973 and Engel 1981 are unread. No type is claimed as a discovery; each stays a
CANDIDATE "not printed by Goldberg". Credits due if found there: Koch, Engel.
Correction of the 28 Dec note above: arXiv 1005.3836 is by Egon Schulte, not by Deza and Dutour Sikirić (ledger).

**Not proved, obstacles named.** (1) Other members of each parent family: the lists are for one member; a family-wide list
needs the parameters as symbols in the cell arrangement. (2) RUNNER reading for k >= 5, non-convex parts, Lean: as in the
sections above. (3) Type identity with Goldberg for 9 faces and more: needs his solids rebuilt with their codes (the Part V
to VII galleries hold them; not done here). (4) Prior art: Koch 1973, Engel 1981 to be read from a library copy.

**Run** (compute host, from scripts/): `python3 dc_parents.py "<parent>" outdir path/to/fractions9.py` (0.4 s to 11 s for
the eight; 34 s for 16-I, 119 s for the truncated octahedron); `python3 dc_census.py outdir census.json` (1 s). One change to
an earlier script: dc_quad.py now skips a curve that is zero at the axis point only (a multiple of x^2 + y^2; met first at the
pencil cube, whose apex lies on the axis); the two recorded lists are unchanged by it (regression above).
**Credits.** As in the two sections above; P. J. Federico, Polyhedra with 4 to 8 faces (1975), for the type numbers.
With Claude (Anthropic).

## Two-way link with the DICTO Concordance (29 Dec)
goldberg-concordance.json (this folder) is the symbol-by-symbol Goldberg record; the DICTO Concordance
(papers/dicto-concordance/concordance.json, section lean.goldberg_concordance) points here, and its parked rows,
loose ends and book homes for Goldberg point to symbols here. Rule from 29 Dec: every Goldberg result is entered in both at
the same commit (symbol row here: lean, note; Concordance: parked/loose-end/next_versions as it applies).

## Drawing sweep (29 Dec)

Purpose (DICTO 29 Dec, "do the drawing sweep"): a recorded drawing verdict for every Goldberg symbol that has a drawing, so that
the concordance field `drawing` is complete and the app's drawing mark is true only where earned. Rule applied (FIRM): MATCHED
needs an overlay against Goldberg's drawing with a px score that beats a wrong-model control AND the overlay looked at; pose read
off the page before any pose search; no margin stacking; exact models only. Full record per symbol: drawing-sweep.json (source of
every drawing, where the exact model is, earlier comparisons, verdict and the line it rests on, batch). Scripts (all run on the
compute host): scripts/dsweep_inventory.py (steps 1-2), dsweep_models.py (one model file, 168 exact models: Parts II-IV from the
app's build file, Part V from p5_drawfit's loader, Part VI from p6_drawfit's loader), dsweep_fit.py (single view: our model AND a
wrong model on the same crop, Part VII's corner pose solver as Part VI's p6_recover1 uses it, rigid model, overlays),
dsweep_crops.py (crop boxes for one-drawing-per-row table pages, checked on a montage), dsweep_b6.sh, dsweep_b5.sh (batches).

**Step 1, inventory (concordance rows; counts by dsweep_inventory.py).**

| Part | rows | drawn | no drawing | drawing unknown | verdict recorded | needs fit | model not in models.json | model not located |
|---|---|---|---|---|---|---|---|---|
| I (pentahedra) | 19 | 19 | 0 | 0 | 0 | 19 | 19 | 0 |
| II (hexahedra) | 26 | 26 | 0 | 0 | 0 | 26 | 0 | 0 |
| III (heptahedra) | 57 | 38 | 18 | 1 | 0 | 38 | 1 | 1 |
| IV (octahedra) | 51 | 51 | 0 | 0 | 0 | 51 | 12 | 11 |
| V (enneahedra) + Koch rows | 37 | 37 | 0 | 0 | 0 | 37 | 0 | 0 |
| VI (decahedra) | 16 | 16 | 0 | 0 | 6 | 10 | 1 | 0 |
| VII (dodecahedra) | 16 | 16 | 0 | 0 | 4 | 12 | 12 | 0 |
| 1979 (13+ faces) | 16 | 16 | 0 | 0 | 1 | 15 | 15 | 0 |

"Model not in models.json": the exact model is held elsewhere (Part I README table, Part VII fitters, 1979 builds, atlas
fa5_open10.py for 10-VI); "not located": 8-II-s, 8-II-s-0, 8-III-s, 8-III-s-0, 8-XIV, 8-XV, 8-XVII, 8-XX, 8-XXVII, 8-XXVII-0,
8-XXVIII (Part IV builds exist in its study and Lean entry, but not in the app's build file or a fitter-ready form) and 7-XVIII.
Drawn but not concordance rows (in drawing-sweep.json): 6-XX-1, 6-XX-2, 8-XXXVI, 9-XIII to 9-XVI, 10-X, 10-XI.
Drawing unknown: 7-XXXVI (a list line of the 1981 octahedra paper, p. 326).

**Earlier comparisons that are NOT verdicts under the rule** (kept as history in drawing-sweep.json): Parts I-IV once-overs by
eye (ledger, 26 Dec; Part I: "labelled edges and faces match", no overlay, score or control); Part V's 41 and Part VI's first
fits (p6_drawfit grid search, overlays read but no wrong model, and the search failed its recovery test, 0.9-2.6 px off known
answers); Part VII fits made with views() before the frame fix or with a view missing (12-II, 12-II-0, 12-III, 12-III-0,
12-VI, 12-VI-0, 12-VII-0, 12-VIII, 12-IX).

**Step 2, verdicts in the concordance.** Kept as found: 12-I, 12-IV, 12-VII, 14-VI matched (14-VI entered by the coordinator,
commit 8b262ca5e); 12-V close; 10-XIV, 10-XV, 10-XVII, 10-XX not matched. Entered now (20), each from a record:
- 10-XII not matched: same type 1036-64, but over all six labellings the best parallel projection of our member leaves 14.7 %
  rms (ledger, "Part VI: every rebuilt decahedron compared"). 10-XVI not matched: his top line divides 1 : 4 : 1, every edge-on
  affine image of a regular hexagon divides 1 : 2 : 1, so no view of any affine image of our member draws as his (same entry).
  Both are statements about our member: same type, other proportions.
- no drawing (18): 7-I to 7-IX, 7-I-s, 7-II-s, 7-III-s, 7-IV-s, 7-IX-s, 7-II-s-0, 7-III-s-0, 7-IX-s-0, 7-XVIII-0 (ledger,
  "Part III drawing once-over").
Every other drawn symbol stays null: a fit is still needed. Part I in particular: no drawing match was ever made beyond letter
labels and faces by eye, so none of the 19 has an earned drawing mark.

**Step 3, batches (pilots 29 Dec, foreground, each under 30 s).**
- B6, Part VI (16 rows on pp. 42-44, crops p6_drawcrops.py; wrong model = a sibling, same parent where there is one):
  pilot 10-XIII with parent 2.33 px vs wrong 10-XVIII 5.56 px, overlay: outline on the lines but the model's cut edges are not in
  the drawing (no match claimed); 10-XIX with parent 3.30 vs 3.75 px (the shared parent dominates; the inner cut decides).
  READY: `bash ~/scratch/dsweep/studies/2026-12-28-goldberg-division-atlas/scripts/dsweep_b6.sh`.
- B5, Part V (41 rows): HELD. Pilot 9-VII 3.29 px vs wrong 9-VIII 4.45 px, overlay not line for line; 9-IV pose not found (its
  drawing shows the dashed truncated octahedron, which the model file does not hold). Obstacle: parents for the in-parent
  drawings (p5_inparent.py) and the pose read from the page. dsweep_b5.sh is written for after that.
- B4, Part IV: HELD. Crops work (p. 331: 7 blobs, 7 symbols, montage checked); pilots 8-XIII (3.50 vs 3.65 px) and 8-XVIII (4.06
  vs 4.87 px) both at wrong poses by eye. Obstacle: pose search on axis views (8-XIII is a plan along the 4-fold axis); next =
  pose read from the page, as for 12-VII.
- B1-B3 (Parts I-III), B7 (Part VII: read-pose three-view fitter p7_vii_pose.py has view boxes for 12-V and 12-VII only), B79
  (1979 plates; 14-VII Plate 2 running in the coordinator's queue): not piloted; prerequisites as above (crops, read poses,
  view boxes, models into models.json).

### Batch B6 (Part VI) result, 29 Dec (job dsweepb6; results/dsweep_b6/)
15 drawings fitted (own exact piece against a sibling with the same parent). Every overlay looked at (montage-own.png).
No new MATCHED.
- 10-XXII CLOSE: 1.37 px vs 4.94; outline and every visible inner line lie on his lines; his dashed back edges at the bottom are
  not tested (the model draws visible edges only).
- 10-XXVI CLOSE: 1.63 px vs 5.57; outline and square face on his lines; the two lower side corners miss by a few px.
- Fit failed (wrong pose, own worse than or near the wrong model; no verdict): 10-XIV, 10-XV, 10-XVII, 10-XXIII, 10-XXV,
  10-XVIII, 10-XIX, 10-XX, 10-XXI, 10-II. These need the pose read from the page, as for 12-VII.
- 10-XIII: outline on his lines, our cut edges absent from his drawing: unchanged (null). 10-XII, 10-XVI stay not matched.

#### B6 recheck with the pose read from the page, 29 Dec (scripts/dsweep_readpose.py, dsweep_readpose_rows.json, dsweep_invariants.py; overlays results/dsweep_rp/)
Purpose (coordinator, 29 Dec): the ten B6 rows fitted at a wrong pose, and the two CLOSE rows, refitted from the pose read off
Goldberg's drawing, as for 12-VII. Method: corners read by hand from 3x gridded enlargements (page px); each model's pose solved
from those corners alone (closed-form three-corner views over every assignment, refined by nearest-corner robust least squares;
recovery test on synthetic views 12 of 12, max 0.9-2.8 px with 1 px noise), then the sweep's own chamfer score from that pose,
rigid model, no shape freedom. Control: a sibling with the same parent (10-XIV now against 10-XII, 10-XVII against 10-XV and
10-XVI; B6 had used siblings of another parent), given both the read poses and the automatic starts (the better reported).
Where a fit fails, a parallel-projection invariant (ratio of parallel segments; any oblique view and any affine image of the
solid keep it) decides NOT MATCHED. Goldberg's drawings are true to a few px (even 10-XXVI, surely our solid, leaves corners 9-16
px off), so hand-corner counts are not used as evidence. Every overlay listed was looked at. Scores: own px vs wrong px.

| row | verdict | own vs wrong (px) | what decides |
|---|---|---|---|
| 10-II | NOT MATCHED | 4.17 vs 5.90 (10-XXV) | EF : AD = 1/2 ours, 0.274 drawn; GH : BC = 1/2 ours, 0.769 drawn; his top face not a parallelogram (21 px). No member with our 4-fold rotoreflection gives both |
| 10-XV | NOT MATCHED | 6.39 vs 6.06 (10-XVII) | parent double bee-cell: cap height : long lateral edge = 1/4 ours; drawn 0.284 and 0.274 (top, bottom cap) |
| 10-XVII | NOT MATCHED | no read pose (best 7 of 13 corners within 10 px) | same parent: 1/4 ours, drawn 0.305 and 0.289 |
| 10-XVIII | NOT MATCHED | 3.35 vs 4.33 (10-XXVI) | rectangle long edge : parallel segment of the two hexagon centres beside it = 1/2 for any affine image of the truncated octahedron; drawn 0.38, 0.31-0.36, 0.28-0.34 |
| 10-XXII | CLOSE | 1.33 vs 4.98 (10-XXVI) | all solid lines line for line; dashed back edges tested (B6's "not tested" was wrong: flag p draws all edges): one dashed edge 5-9 px beside ours, its foot 12 px along the outline |
| 10-XXVI | CLOSE | 1.60 vs 5.63 (10-XXII) | two lower side corners and the right corner 9-16 px off; his dashed lower-left edge not in our member |
| 10-XXV | CLOSE | 2.28 vs 2.27 (10-II) | outline, cut octagon and near verticals on his lines; hidden corners (+-3/4, 0, 1/2) 10-12 px inside ours, corner (0, 1/2, 0) 10 px off; no score margin (10-II also draws his dashed apex stubs) |
| 10-XX | UNDECIDED | 2.44 vs 4.45 (10-XXVI), 5.48 (10-XXI) | his lower inner line not drawn by our member, an extra horizontal line drawn; no invariant found (no member shares its parent) |
| 10-XXI | UNDECIDED | 2.95 vs 5.82 (10-XX) | parent outline on his lines, his long diagonal cut is not: our cut corners 17-37 px from his in every read pose; no invariant found |
| 10-XIV | UNDECIDED | 5.09 vs 5.00 (10-XII) | no read pose fits; likely the drawn parent's proportions (proved for 10-XII, 10-XV, 10-XVI, 10-XVII), not proved here |
| 10-XIX | UNDECIDED | 3.58 vs 3.68 (10-XVIII) | the dashed truncated-octahedron outline is not on its lines; obstacle: read the parent's dashed corners and take the pose on the parent alone |
| 10-XXIII | UNDECIDED | 5.47 vs 5.46 (10-XII) | his dashed parent is a double bee-cell outline, not our recorded parent (1/2 of four 7-XXVII); the drawn parent must be identified first |

No MATCHED. 10-XIV and 10-XX were "not matched" from p6refit1 (overlay only); now UNDECIDED, since no invariant was found.
Pattern: the bee-cell drawings (10-XII, 10-XVI proved; 10-XV, 10-XVII proved here, with taller caps; likely 10-XIV, 10-XXIII) draw
the parent with other proportions than our cells. One parameter (cap height : prism length) might explain them all; not tested (the pieces would have to
be rebuilt in a stretched parent, a different member). Crops: 10-XXV box extended to y 783 (the B6 box cut off the lower dashed
apex); 10-XXI: the connector line to the next figure on p. 44 masked.

#### One cap parameter for the bee-cell drawings, 29 Dec (scripts/capfam_theory.py, capfam_drawn.py, capfam_fit.py; results/capfam/)
Purpose (coordinator, 29 Dec): test ONE shared parameter, c = cap height : long lateral edge (apex above the tops of the long
lateral edges, over the long lateral edge; both are parallel to the axis, so c is kept by every parallel view of every affine
image), against Goldberg's Part VI bee-cell drawings 10-XII, 10-XIV, 10-XV, 10-XVI, 10-XVII, 10-XXIII. Ours: c = 1/4. Rule: a new
freedom only if one parameter explains several drawings and beats the control. Result: **the family exists, but it explains no
drawing**; no verdict improves, and 10-XIV moves from UNDECIDED to NOT MATCHED by an invariant.

**Step 1, theory (exact; capfam_theory.py, results/capfam/capfam_theory.out, FINAL ok).**
- *Family.* Let hcp be stretched along its axis (Part IV frame, metric I + mu J, J the all-ones matrix; stretch k = sqrt(1 + 3 mu)).
  Its Voronoi cell is the intersection of the 12 neighbour half-spaces, a double bee-cell DB(c) with **c = 1 / (4 (1 + 3 mu))**:
  hexagon footprint fixed, long lateral edges +-1, short +-(1 - 2c), apexes +-(1 + 2c) (s units). For 0 < c < 1/2 it is (12)0-68;
  at c = 1/2 the short edges shrink to points and it is the reduced cell 66-92, i.e. Goldberg's **12-VI-0**; for c > 1/2 the point
  straight above cuts a new face (c = 11/20: 606-68). Proof that the 12 planes suffice, for every c in (0, 1/2] (unit in-plane
  spacing, layer spacing e, c = 1/(6 e^2), footprint radius r = 1/sqrt 3, so e >= r): a corner v lies in the half-space of a
  point q at height m e iff |v_xy|^2 - dist(v_xy, layer m)^2 <= (m e)^2 - 2 v_z m e; for m = 0 and m = +-1 this is the
  in-layer hexagon and the cap planes (equality at the hexagon corners); for m = +-2 the left side is 0 at every corner and the
  right side is 2 e^2 > 0 (hexagon corners, v_z <= e/2) or 2 (e^2 - r^2) >= 0 (apex); for |m| >= 3 the right side is at least
  3 (2 e^2 - r^2) > r^2 >= the left side. Checked exactly at c = 1/20, 1/8, 1/5, 1/4, 2/7, 3/10, 2/5, 9/20, 1/2 against every
  hcp point of a box (no other bisector cuts), with c read back off the corners. A Voronoi cell of a point set whose isometry
  group is transitive fills space, so **every DB(c), 0 < c <= 1/2, and every affine image of it, fills space**; c = 1/4 is ideal
  hcp (Part IV's P4Bee), c = 1/2 is 12-VI-0 (Part VI's rbee, gen_bee0.py).
- *Pieces.* DB(c) keeps its 12 symmetries (D3h) for every c, so every half by a plane through a 2-fold axis or by a mirror fills
  space. All critical planes through each 2-fold axis (through each corner) and one between each two, plus both mirrors, at
  each c above: for **every 0 < c < 1/2**: 10-XV 1072-48 (plane through the 2-fold axis and a short-edge corner), 10-XVII 1153-48
  (through the 2-fold axis and a long-edge corner), 10-XVI 1090-3(10) (horizontal mirror; also the generic plane of the pencil),
  8-VIII 1052-28 (vertical mirror), and 100343-3(12). **Only at c = 1/2**: 10-XII 1036-64 (horizontal mirror) and 10-XIV
  1054-56 (planes between the critical ones); no c < 1/2 gives either type. So **10-XII and 10-XIV force c = 1/2**: their parent
  12-VI-0 has no freedom in c. **10-XXIII** (10144-48) is a half of DB(c) at no c tested (its recorded parent is four 7-XXVII,
  74-74). Hence no single c can carry all six drawings: 10-XV, 10-XVI, 10-XVII need c < 1/2, 10-XII, 10-XIV need c = 1/2.

**Step 2, the drawings (capfam_drawn.py, results/capfam/capfam_drawn.out, FINAL ok).** Corners re-read by hand on 4x gridded
enlargements (results/capfam/grid-*.png; grid 10 page px), labelled from the drawn edges. Model in an affine frame of DB(c),
checked exactly against the Voronoi construction and the exact 10-XV / 10-XVII cut corners (one affine map carries all corners,
c = 1/10, 1/4, 3/10, 2/5). Invariants of DB(c) in every parallel view of every affine image, and what his drawings give:
- **P (no c): each cap face is a parallelogram, A + S - P - Q = 0** (apex A, sides P, Q, far corner S). Drawn: 10-XV 25, 39, 30,
  30 px; 10-XVII 23, 38, 27, 32 px (all four cap faces, caps about 55 px tall and 170 px wide); the parent drawn with 10-XIV 32 px;
  with 10-XXIII 29, 32 px. His far corners (and the short lateral edges under them) sit 20-40 px inside the place every parallel
  view puts them (on the lines of the long edges, in his views with the apex over the middle long edge). Reading error 1-2 px.
- **K: cap height : long edge = c.** 10-XV 0.312 (top), 0.275 (bottom); 10-XVII 0.327, 0.295 (the recheck's readings: 0.284,
  0.274, 0.305, 0.289); parent with 10-XIV 0.421 (12-VI-0 forces 1/2); with 10-XXIII 0.409.
- **H: short edge : long edge = 1 - 2c.** 10-XV gives c = 0.332, 0.359; 10-XVII 0.343, 0.336.
- **X: where the cut meets an edge.** 10-XV meets edge R at t = c from the top and edge L at 1 - c: drawn c = 0.260, 0.313.
  10-XVII meets the cap edges M -> S at p = 1/(1 + 2c) from M (top and bottom alike, by the half-turn): drawn c = 0.109 (top),
  0.275 (bottom).
So within one drawing the invariants ask for c from 0.11 to 0.36, and the parallelogram test fails for every c.
- **Labelled affine fit** (all read corners, a general parallel view of a general affine image per drawing, 8 numbers, plus c):
  10-XV best c = 0.318 (rms 13.5 px; at c = 1/4: 16.3 px); 10-XVII best c = 0.340 (12.7 px; 16.8 px); **shared c = 0.328**
  (13.2 px; at 1/4: 16.6 px). Spread of the best c: 1.5 px corner noise sd 0.003 / 0.004 / 0.002; leave one corner out 0.308-0.325 /
  0.335-0.348 / 0.323-0.333. The spread is small because the fit is decided by the 12-22 px misfits, not by reading error: at the
  shared c, residuals of 12-22 px remain at 17 of the 28 corners (the far corners, the long-edge ends, the cut corners).
- **Control** (capfam_fit.py; robust unlabelled affine fit, same treatment; paired within 6 px of 13 hand corners / chamfer px of
  all edges against the ink): 10-XV own 8/13, 8.28 px at c = 0.328 and 8/13, 9.47 px at 1/4; siblings 10-XVII 9/13, 7.75 and
  10-XVI 8/13, 7.95 (c = 0.328). 10-XVII own 8/13, 6.47 (0.328) and 7.53 (1/4); siblings 10-XV 7.96, 10-XVI 7.85 (0.328). The
  shared c does not beat the sibling for 10-XV and beats it by 1.4 px for 10-XVII; CLOSE rows of the sweep score 1.3-2.3 px.
- **Overlays looked at** (results/capfam/cd-10-XV-c0.3275.png, cd-10-XV-c0.2500.png, cd-10-XVII-c0.3275.png,
  cd-10-XVII-c0.2500.png): at both c the fitted model's long edges fall between his long and short edges, his short edges and far
  corners lie inside the model's, the cut lines cross at other heights; not line for line at either c.

**Step 3, verdicts.**

| row | verdict | what decides |
|---|---|---|
| 10-XV | NOT MATCHED (unchanged) | P fails by 25-39 px at all four cap faces for every c; invariants K, H, X give c = 0.26-0.36; shared c 0.328 leaves 13.5 px rms, loses to sibling 10-XVII (7.75 vs 8.28 px) |
| 10-XVII | NOT MATCHED (unchanged) | P fails by 23-38 px for every c; X gives c = 0.11 (top) and 0.275 (bottom), which the half-turn makes equal; shared c leaves 12.7 px rms |
| 10-XVI | NOT MATCHED (unchanged) | its cut is the horizontal mirror, whose hexagon is the footprint for every c: the 1 : 4 : 1 against 1 : 2 : 1 test (ledger, 27 Dec) does not depend on c |
| 10-XII | NOT MATCHED (unchanged) | 1036-64 exists only at c = 1/2 (12-VI-0); c is not free, so the family cannot change the 14.7 % rms result |
| 10-XIV | NOT MATCHED (was UNDECIDED) | parent 12-VI-0 forces c = 1/2: drawn K = 0.421, and P fails by 32 px on the drawn parent; no parallel view of any affine image of our solid draws his parent |
| 10-XXIII | UNDECIDED (unchanged) | 10144-48 is a half of DB(c) at no c; the drawn parent is no DB(c) either (P fails by 29-32 px); its recorded parent 74-74 still to be compared |

**Conclusion.** The family is real (every 0 < c <= 1/2 fills space, with the pieces as Goldberg states for c < 1/2, and 12-VI-0
as its end member c = 1/2), but the drawings are not views of any member: their cap faces are not parallelograms, a defect no
choice of c removes, and the cap heights he drew scatter (0.28-0.33 for 12-VI, 0.42 for 12-VI-0, 0.41 for 10-XXIII's parent).
The taller caps of the recheck are part of the same freehand distortion, not a different member. No new member set is claimed
for any drawing; the family is recorded as a concordance note on 8-VIII, 10-XII, 10-XIV, 10-XV, 10-XVI, 10-XVII (not as a name).

## T1 TIE: DIVISION COMPLETENESS (30 Dec)
Tie T1, approved by DICTO 30 Dec ("yes to all ties"). Purpose: close the three parked parts of division completeness
(sections "Division completeness (Fable, 29 Dec)" and "... machine enumeration (sphere cells, 29 Dec)"): (a) the RUNNER
reading for k >= 5; (b) machine enumeration of the classes with fewer than three corners (H, L-A, L-B, L-C), which rested on
Lemma 3 by hand; (c) Lean. Scripts scripts/dc_lunes.py, scripts/dc_runner_axes.py; Lean lean/T1Division.lean; outputs
results/t1-tie/. Exact arithmetic throughout (integers, rationals; floats only as an area prefilter in dc_runner_axes.py).

**Verdicts.** (b) PROVED (machine, both parents; with Lemma 3 corrected). (a) OPEN, narrowed: RUNNER proved for every cone
with fewer than three corners at every k, and for every tile whose corners all lie on rotation axes of G at every k; the
rest (polygon tiles with a corner on a mirror or a free corner, k >= 5) stays open, obstacle below. (c) Lemma 1 (central
cuts, in full with the cover argument) and Lemma 2 (Euler count, with the one-free-orbit corollary) PROVED in Lean; the family list and Theorems A and B on
8-XXXVI OPEN in Lean, obstacle below. The two lists stand: 163 pairs for the truncated octahedron, 73 for 16-I.

**Known / new.** Known: isohedral tilings of the sphere (Grünbaum and Shephard 1981), finite subgroups of O(2), orbit
counting against the Euler characteristic (orbifold method, Thurston, Conway), separation of convex sets (Hahn-Banach; Lean:
Mathlib's geometric_hahn_banach_open_open). Not found in the sources checked: the corrected form of Lemma 3 as used here,
the stratification of lines by their stabiliser, the abstract O(2) runner model, and the resulting machine lists for the
two Goldberg parents. Nothing about the tilings themselves is claimed.

**Correction: Lemma 3 was misstated (recorded in RECHECK-LEDGER).** The 29 Dec text says "a tiling by congruent lunes either
has all lunes at one pair of poles, or is two hemispheres each cut into two lunes with the poles turned (k = 4)". The "k = 4"
holds only under STRICT: six lunes of 60 degrees, three in each of two complementary hemispheres with the two pencils turned,
tile the sphere. Every earlier use of Lemma 3 is under STRICT or at k = 4 (RUNNER k <= 4), so no conclusion changes.
Lemma 3' (used here). Let k >= 3 congruent lunes (angle 2 pi / k < pi) tile the sphere. Then either all have the same poles
+-a (a PENCIL), or k is even and the tiling is two complementary closed hemispheres H, H', each tiled by k/2 lunes with
common poles, +-a for H and +-b for H', a and b on the common boundary circle, b != +-a (TWISTED).
Proof. Take a pole a of a lune. The tiles at a have a corner there (angle 2 pi / k) or hold a inside a side (angle pi); with
c tiles of the first kind and e of the second, c (2 pi / k) + e pi = 2 pi and c >= 1, so e <= 1. A tile with a corner at a
is a lune with poles +-a. If e = 0, c = k: a pencil. If e = 1, the k/2 lunes with poles +-a fill the angle pi at a, hence a
closed hemisphere H bounded by a great circle through +-a; the other k/2 lunes tile H'. A lune inside a closed hemisphere has
its poles on the boundary circle, so a pole b of a lune in H' lies on it. A tile of H' holding b inside a side would have
that side on a great circle through b inside H', that is on the boundary circle, and would cover the whole half-disc of H'
at b, overlapping the lune with pole b; so every tile of H' at b has a corner at b, and these k/2 lunes with poles +-b cover
H'. If b = +-a, it is a pencil. QED. Under STRICT, an element of K carrying a lune of H to another lune of H carries the
pencil at +-a to itself, so it keeps H; the stabiliser of H acts on the half-circle of directions at a inside H by the
identity or the reflection, and transitivity on k/2 lunes gives k/2 <= 2: a twisted STRICT tiling has k = 4.

**(b) The machine enumeration (scripts/dc_lunes.py).** For G = Oh (truncated octahedron) and Td (16-I), exhaustive:
- (H) a hemisphere {n.x >= 0} is K-isohedral (2 tiles) iff some h in K reverses n and K keeps the line n; the region of
  normals is the union over h in G of the (-1)-eigenspaces E_-(h) (K = <h> suffices), computed from the matrices. Oh: every
  normal (the inversion); Td: the three planes perpendicular to the coordinate axes (as the hand class H).
- (P) pencils: lines a are cut into strata on which Stab_G(line a) is constant (the special subspaces E_+(g), E_-(g),
  g != +-1, give 9 circles and 13 lines for each group; every circle cut at every special point). On a stratum the image
  Gamma of the stabiliser in O(a-perp) is C_r or D_r. Isohedral partitions of a circle into k >= 3 equal arcs under a finite
  subgroup of O(2) are free (Gamma' = C_k, any turn) or have every wall at a reflection-fixed direction; this lemma is
  checked in the abstract model (108 partitions). Free wedges need a rotation of order k on a-perp (isolated lines a: L-A);
  reflective wedges have walls span(a, u), u fixed by a reflection of Gamma, and every candidate is tested by the exact
  tiling test under every subgroup of Stab_G(line a). On an open arc of a circle c-perp the reflective walls are the plane
  c-perp and span(a, c) (normals c and a x c, linear in a): quarter families.
- (T) twisted quarters Q = {n.x >= 0, m.x >= 0}: an element r keeping the upper hemisphere and swapping its quarters has r n
  = n, r m = -m, so r is the half-turn about n (n a 2-fold axis, m free on the circle n-perp, cut at every special
  direction) or the mirror with normal m (then a reverser h with h m != +-m exists only at isolated n). Tested exactly under
  K = <r, h> for every reverser h.
- Every sampled member (one exact sample per cell of the forms that govern the part, dc_families.samples) is re-tested by the
  exact tiling test before its part is recorded; every part has exactly 1/k of the parent's volume.

| parent | strata of lines (orbits) | image groups on a-perp | machine pairs (< 3 corners) | list rebuilt from machine parts only |
|---|---|---|---|---|
| truncated octahedron (Oh) | 9 circles, 13 lines; 3 open arcs up to G | D2, D4, D6 | 35 (1/2: 14, 1/3: 4, 1/4: 11, 1/6: 4, 1/8: 1, 1/12: 1) | 163 = the list |
| 16-I (Td) | 9 circles, 13 lines; 5 open arcs up to G | D1, D3, D4 | 19 (1/2: 4, 1/3: 4, 1/4: 9, 1/6: 1, 1/8: 1) | 73 = the list |

"List rebuilt from machine parts only" = these pairs + the machine F pairs of dc_cells.py + the class D polygons of
dc_classify.py (both machine searches): equal to the list, nothing missing, nothing extra. Machine pairs not in the list: none.
List pairs tagged H or L not found: none. Reflective wedges of dc_classify.py not found: none. Sampled members 894 and 234,
none failing its tiling test. So the hand step of Lemma 3 is replaced: the classes with fewer than three corners are now a
machine enumeration resting only on Lemma 3' above (proved) and the exact tiling test.
**Controls.** Pass: FINAL ok both (results/t1-tie/lunes_TO.out, lunes_P16.out). Must fail, and do: twisted quarters left
out, 16-I: 4 pairs missing, rebuilt list 69 not 73 (control noT); pencil arcs and twisted both left out, truncated
octahedron: 4 pairs missing (noPT; either alone is covered by the other in Oh: noP, noT pass there, recorded); free-turn
wedges left out: 5 and 4 pairs missing (noA); runner model with cyclic subgroups only: 68 runner solutions reported not
strict (cyc). Files results/t1-tie/lunes_*_control_*.out.

**(a) RUNNER: what is proved now.**
- Corner lemma. In a RUNNER tiling of the sphere by convex polygons (tiles g_i T, g_i in G), every corner t of T lies on a
  rotation axis of G, or on a mirror of G, or is G-equivalent to another corner of T. Proof: at a vertex v the tiles with a
  corner there are g T with g t_a = v; if v has trivial stabiliser in G, then for each corner t_a at most one g has g t_a = v,
  so at most one tile per corner of T in the orbit G v; a corner needs at least two tiles at its vertex (angle < pi), so a
  second corner of T lies in G v. A nontrivial stabiliser of a point is a rotation group about it or a reflection.
- Cones with fewer than three corners, every k (dc_lunes.py, part (R)). Hemispheres: trivially STRICT. Pencils: every tile
  carries the poles +-a to +-a, so lies in Stab_G(line a); in the abstract model (Gamma = C_r or D_r, r = 1, 2, 3, 4, 6, arcs
  of 1/k, positions solved exactly) every runner pencil has a subgroup Gamma' whose orbit of the first arc is the whole
  partition (78 solutions, all strict); K = the preimage of Gamma' is a subgroup of G carrying the lunes transitively. Twisted
  with k/2 >= 3 lunes per hemisphere: the half-pencil model gives the same (all strict). Twisted with k = 4: checked in G
  itself: every configuration where a runner twisted tiling exists (412 for Oh, 112 for Td) has a quarter cone that tiles
  under some subgroup (STRICT). So for these cones RUNNER = STRICT, at every k.
- Tiles with every corner on a rotation axis of G, every k (scripts/dc_runner_axes.py): every convex polygon with 3 to 5
  corners among the 26 (14) axis points of G (5 suffice: a monohedral tiling has fewer than 6 corners per tile on average) of
  area 4 pi / k is tested for every subset of its G-images that tiles (exact cover of one test point per sector at every
  vertex of the arrangement of all walls). Truncated octahedron: 116 polygons up to G, 25 of the right area, 20 with RUNNER
  tilings, all 20 STRICT cones, pairs all in the list. 16-I: 22, 17, 9, all 9 STRICT, all in the list. Two eighths of 16-I
  have 50 or more runner tilings by their images (the search stops at 50); their cones are STRICT all the same. Control (must fail, does):
  with the STRICT test switched off every runner tiling is reported unexplained (runner_axes_*_control_nogroup.out).
- With the 29 Dec proof (RUNNER at k = 2, 3, 4), the RUNNER reading is now settled for every part with at most two corners,
  for every part with all corners on rotation axes, and for every part at k <= 4.

**(a) OPEN, with the obstacle.** RUNNER for k >= 5 when the tile has a corner on a mirror (one parameter) or a free corner
paired with a G-image of itself (two parameters; up to two such pairs on a pentagon). Obstacle: unlike the STRICT case, the
covering lemma does not apply (which images form the tiling is not fixed by a group), so tilability is not constant on cells
of a line arrangement: it is cut out by angle and area equations (algebraic in the corner coordinates, through products of
unit complex numbers) on a parameter space of up to four dimensions. Closing it needs either a cylindrical decomposition of
those sets or a classification of monohedral convex tilings of the sphere restricted to tiles whose images lie in G (known
for triangles in general: Davies 1967, Ueno and Agaoka 2002; not for quadrangles and pentagons). Sampling cannot replace it:
runner-only tilings, if any, sit on lower-dimensional sets that random samples miss. Non-convex parts: outside, as before.

**(c) Lean (lean/T1Division.lean; new module, compiled against the built Part VII library, no lake build; results/t1-tie/
lean_compile_2026-12-30.txt; axioms of every theorem: propext, Classical.choice, Quot.sound).**
- GoldbergRevisited.T1.central_separation: two convex sets with non-empty, disjoint interiors that both contain c lie on the
  two sides of a hyperplane through c (Lemma 1, core).
- GoldbergRevisited.T1.centre_mem_part, parts_separated_by_central_plane: parts that are images of one convex part under
  isometries fixing the centre all contain it, and any two with disjoint interiors are separated by a plane through it.
- GoldbergRevisited.T1.orbit_sum_identity, euler_orbit_count: V - E + F = 2 with V = sum |K|/s_i, 2E = sum d_i |K|/s_i,
  F = |K|/|S| gives sum (d_i/2 - 1)/s_i = 1/|S| - 2/|K| (Lemma 2).
- GoldbergRevisited.T1.one_free_orbit: with every degree >= 3, each orbit on a rotation axis, on a mirror (stabiliser 2) or
  free (stabiliser 1), and a mirror orbit of odd degree forcing 2 | |S|: at most one orbit off the axes, and it is F1
  (free, degree 3, |S| = 1), F2 (mirror, degree 4, |S| = 1) or F3 (mirror, degree 3, |S| = 2). This is the step that
  dc_symbols.py takes as given.
- GoldbergRevisited.T1.parity_hypothesis_needed (control): without the parity hypothesis the corollary fails (two mirror
  orbits of degree 3, |S| = 1, |K| = 4 satisfy the Euler identity). The parity fact itself: a reflection fixing a vertex of
  odd degree fixes one of the tiles there (proved here in text, a hypothesis in Lean).
- Added 30 Dec (cover argument, item 1 of the earlier OPEN list, now PROVED): GoldbergRevisited.T1.central_separation_strict
  (as central_separation, with f c < f on the interior of the second part); part_eq_parent_inter_cone: if a convex parent P
  is the union of countably many closed parts A j with non-empty interiors, and f i j <= f i j c on A i, f i j c < f i j on
  the interior of A j, then A i = P ∩ {x : f i j x <= f i j c for all j != i} (step "contains": the right side K is convex
  and contains A i, so K is the closure of its interior; a point of the interior of K outside the closed A i has an open
  neighbourhood in K missing A i, covered by the closed parts, so by Baire it meets the interior of some A j, j != i, where
  f i j > f i j c: contradiction); parts_are_parent_cut_by_cones: for a convex parent split into closed convex parts with
  non-empty, pairwise disjoint interiors, all containing c (for instance images of one part under symmetries fixing c,
  centre_mem_part), there are non-zero f i j with every part = parent cut by the cone {f i j <= f i j c, j != i} at c
  (polyhedral for finitely many parts). This is Lemma 1 in full. Axioms: propext, Classical.choice, Quot.sound.
- OPEN in Lean, obstacles: (1) closed 30 Dec, see the item above;
  (2) the counts V, E, F of a K-isohedral map and Euler's formula
  for maps on the sphere (Mathlib has no Euler formula for planar or spherical maps); (3) Lemma 3', the covering lemma, the
  symbol enumeration and the family list (no spherical polygons or tilings in our library; the list would need kernel
  certificates for every cell of every family); (4) Theorems A and B on 8-XXXVI rest on (2)-(3) and
  on the face formulas of cut parts, for which there is no Lean lemma yet (the Part IV obstacle "corners of hull(S) cut by a
  plane").

**Run** (compute host, from scripts/, each well under a minute): `python3 dc_lunes.py TO dc_list_TO.json dc_discrete_Oh.json
dc_cells_TO.json out.json [noP|noT|noPT|noA|cyc]` (9 s), the same with P16, Td (1 s); `python3 dc_runner_axes.py TO|P16
dc_list_*.json out.json [nogroup]` (8 s, 0.4 s). Lean: one foreground `lean` run per file (T1Division.lean 7 s).
**Credits.** As in the sections above; Lemma 3' corrects our own Lemma 3. Davies (1967) and Ueno and Agaoka (2002) for the
triangle classification named in the obstacle. With Claude (Anthropic).

## T2 TIE: DRAWING SWEEP PARTS IV AND V (30 Dec)
Tie T2, approved by DICTO 30 Dec ("yes to all ties"). Purpose: the held batches B4 (Part IV, Goldberg 1981 Geom. Dedicata 11,
table pp. 329-335) and B5 (Part V, Goldberg 1982 enneahedra, pp. 300-305), with one fitter and one method, each fit against
a wrong-model control, under the rule of "Drawing sweep (29 Dec)" (drawing first; no margin stacking; exact models only).
Scripts: scripts/dsweep_global.py (the fitter), dsweep_t2_models.py (model file with the Part V parents), dsweep_t2_rows.py
(crop boxes, controls). Results: results/t2_dsweep/ (t2_results_all.json = every row with numbers and verdict; logs t2_b4.log,
t2_b5.log, t2_rerun.log, t2_recover.log; crop montages c07-c13; overlays g-ROW-own-SYM.png and g-ROW-wrong-SYM.png, grey =
Goldberg's ink, red = model). Fitter time on the compute host (8 cores): B5 6.0 min, B4 7.2 min, rerun of two rows 2 min.

**Why the 29 Dec pilots failed, and the method change.** (1) The pose: dsweep_fit.py starts from corner triples found on
the ink; on axis views (8-XIII, a plan along the 4-fold axis, top and bottom corners coincide) and on crowded in-parent
drawings no triple gives the drawn pose, so the fit landed at wrong poses (8-XIII, 8-XVIII, 9-VII by eye). (2) The parents:
9-IV and the other p. 301 drawings show the parent dashed, and the model file held no parent for them. Fixes, with NO new
freedom of the model (still rigid: rotation, one scale, offset):
- Global pose search instead of corner starts: every view direction of a Fibonacci grid on the whole sphere (1000, about 6.4
  deg apart) plus the model's face normals, edge and corner directions (both senses), each turned in the image plane in 8 deg
  steps; scale and offset from the ink's bounding box; each start scored by a sampled symmetric chamfer, the 60 best re-scored
  with the sweep's exact chamfer, the 4 best distinct ones refined by Powell on it (as dsweep_readpose.refine). The control
  gets the same search. Recovery test (synthetic views of random Part IV/V models at random poses, 1 px corner jitter): 6 of 6
  at the final settings (scores 0.12-0.31 px, worst corner 1.8-2.7 px), 4 of 4 at the denser first settings.
- Parents: 9-III, 9-IV, 9-V, 9-VI, 9-VII, 9-XII, 9-XII-0 take piece and parent from p5_inparent.py (exact, one frame; each
  piece's row as Goldberg prints it, inside its parent, congruent with the models.json piece: all FINAL ok). Every model with
  a parent is fitted in both readings (piece alone; piece plus the parent's hull edges), the better reported; the control is
  then chosen with a parent too and gets both readings, so the readings cannot favour our model.
- Rows: one per (drawing, symbol); one drawing may stand for several symbols (p. 329: one prism for 8-I, 8-II, 8-III; 8-I-s with
  8-II-s, 8-III-s; 8-I-1 with 8-I-2; p. 330: 8-VII-1, -2, -3). Control, fixed before any fit: the model of the next drawing in
  batch order, first with a model (and a parent, if ours has one). After the first run the rule gained one clause: never a
  model congruent with ours. Two pairs are one solid in the model file: 8-XVI and 8-XVIII (Goldberg gives both as F117, 1214-28,
  1/6 of the truncated octahedron, p. 331) and 9-I-3 and 9-II. Their two rows were refitted against the next control (8-XIX,
  9-II-0). The first-run numbers (8-XVI 1.12 vs 1.12, 9-I-3 3.13 vs 3.13) were void.
- Verdict rule, fixed before the full run: MATCHED = own <= 1.5 px, margin >= 1.5 px and the overlay line for line; CLOSE =
  own <= 2.5 px, margin >= 0.5 px, outline on his lines (named misfits allowed, as 10-XXVI with corners 9-16 px off); NOT
  MATCHED otherwise. This includes overlays that show the numbers passing at a pose that is not a view of his drawing.

**Pilot (foreground, 2.4 min, 8 rows).** Controls of the method: 10-XXII, known CLOSE (read pose 1.33 vs 4.98 px): global
search 1.32 vs 4.89 px, the same pose with no hand corners. 10-II, known NOT MATCHED (invariant): 3.73 vs 3.69 px, no margin.
Batch rows: 8-XIII 2.78 vs 3.17 (29 Dec: 3.50 vs 3.65), 8-XVIII 1.88 vs 3.35 (29 Dec: 4.06 vs 4.87, wrong pose), 8-XXI 2.83 vs
2.85; 9-IV 1.69 vs 2.31 (29 Dec: no pose), 9-VII 1.00 vs 2.93 (29 Dec: 3.29 vs 4.45), 9-XXI 0.86 vs 2.62. Passed: the two
controls come out as known, and the failed pilot rows now reach his pose.

**Counts.**

| batch | symbols | fitted | matched | close | not matched | not fitted |
|---|---|---|---|---|---|---|
| B4 (Part IV) | 51 | 50 | 2 | 9 | 39 | 1: 8-I-1-0 has no drawing of its own on pp. 329-335 (the twelve rows first left without a model were fitted in the follow-up below) |
| B5 (Part V) | 37 | 37 | 1 | 9 | 27 | 0 |

**Per drawing** (own px vs control px; p = the parent reading won; every MATCHED and CLOSE overlay and every not-matched
overlay inside the close numbers was looked at):

| row | verdict | own | control | margin | what decides |
|---|---|---|---|---|---|
| 8-V | MATCHED | 0.84 | 8-VI 3.25 | +2.41 | every solid and dashed line on his lines |
| 8-XXXV | MATCHED | 0.62 p | 8-I-s 4.44 | +3.83 | main view: outline, square and diagonal on his lines |
| 8-II | CLOSE | 1.58 | 8-I-s 2.71 | +1.13 | outline on his lines, right side 3-5 px off; his middle line not drawn by the model |
| 8-I-1 | CLOSE | 2.46 p | 8-IV 4.07 | +1.61 | long edges on his lines; left truncation 5-8 px off |
| 8-IV | CLOSE | 2.27 p | 8-VII-1 3.27 | +1.00 | outline near his; lower outline and inner dashed lines 3-6 px off |
| 8-XII | CLOSE | 1.10 p | 8-XIII 2.51 | +1.40 | outline and diagonals on his lines; one left cut line offset |
| 8-XVI | CLOSE | 1.12 p | 8-XIX 2.39 | +1.26 | parent and cut on his lines; margin below 1.5 |
| 8-XVIII | CLOSE | 1.88 | 8-XIX 3.35 | +1.46 | the same solid as 8-XVI; outline narrower, lower corners 5-8 px off |
| 8-XXIX | CLOSE | 2.38 p | 8-XXXI 4.52 | +2.14 | outline on his lines; his dashed right-hand edges not on the model |
| 8-XXXIV | CLOSE | 1.62 | 8-XXXV 3.66 | +2.04 | outline on his lines; inner top triangle 5-8 px off |
| 8-I, 8-III | NOT MATCHED | 3.80, 3.93 | 8-I-s 2.71 | -1.09, -1.22 | above 2.5 px; on the same drawing 8-II fits at 1.58 |
| 8-I-2 | NOT MATCHED | 2.88 p | 8-IV 4.07 | +1.18 | above 2.5 px |
| 8-I-s, 8-I-s-0 | NOT MATCHED | 3.25 p, 4.16 p | 8-I-s-0 3.32, 8-I-1 2.42 | +0.07, -1.74 | above 2.5 px |
| 8-VI, 8-VI-0 | NOT MATCHED | 3.26, 3.35 | 8-VI-0 5.95, 8-VII-1 2.38 | +2.69, -0.97 | above 2.5 px |
| 8-VII-1, -2, -3 | NOT MATCHED | 2.63 p, 3.38 p, 3.79 p | 8-VIII 3.18 | +0.55, -0.20, -0.61 | above 2.5 px |
| 8-VIII, 8-IX, 8-X, 8-XI | NOT MATCHED | 3.82 p, 4.23, 3.38 p, 4.58 p | 8-IX 3.53, 8-X 3.65, 8-XI 3.92, 8-XII 3.44 | -0.28, -0.57, +0.54, -1.14 | above 2.5 px |
| 8-XIII | NOT MATCHED | 2.78 p | 8-XVI 3.17 | +0.39 | above 2.5 px; overlay: the plan's diagonals are not his |
| 8-XIX | NOT MATCHED | 3.53 | 8-XXIV 3.43 | -0.09 | above 2.5 px |
| 8-XXI, 8-XXI-1, 8-XXII, 8-XXII-1, 8-XXIII, 8-XXIII-1 | NOT MATCHED | 2.83, 3.22, 3.84, 4.05, 3.40, 3.61 | next join row 2.85, 4.01, 3.80, 4.20, 3.45, 4.48 | +0.02, +0.79, -0.04, +0.15, +0.06, +0.87 | above 2.5 px |
| 8-XXIV, 8-XXV, 8-XXVI | NOT MATCHED | 4.19 p, 4.89 p, 3.55 p | 8-XXV 4.04, 8-XXVI 5.90, 8-XXIX 5.55 | -0.15, +1.02, +2.01 | above 2.5 px |
| 8-XXXI, 8-XXXII, 8-XXXIII | NOT MATCHED | 4.39 p, 4.32 p, 3.28 p | 8-XXXII 3.78, 8-XXXIII 4.10, 8-XXXIV 3.27 | -0.62, -0.22, -0.01 | above 2.5 px |
| 9-XXIII | MATCHED | 1.01 | 9-XXIV 3.00 | +1.99 | outline and every inner line on his lines |
| 9-VII | CLOSE | 1.00 p | 9-XII 2.93 | +1.93 | parent on his lines; the piece's cut lines 3-5 px beside his |
| 9-XXI | CLOSE | 0.86 | 9-XXI-1 2.62 | +1.76 | outline on his lines; hidden inner edges 2-4 px beside his |
| 9-XXI-1 | CLOSE | 1.01 | 9-XXII 3.87 | +2.87 | outline on his lines; dashed inner edges 3-5 px beside his |
| 9-XXII | CLOSE | 1.17 p | 9-XXII-1 2.71 | +1.54 | outline on his lines; right side and several inner lines 2-4 px beside his |
| 9-VIII | CLOSE | 1.45 | 9-IX 2.89 | +1.44 | top and axis on his lines; lower side corners 5-8 px off |
| 9-V | CLOSE | 1.41 p | 9-VI 2.22 | +0.81 | parent on his lines; the cut band near his, not line for line |
| 9-IV | CLOSE | 1.69 p | 9-V 2.31 | +0.62 | parent on his lines; the piece's hidden edges 5-10 px off |
| 9-X-2 | CLOSE | 1.15 | 9-XI-1 2.41 | +1.27 | outline and ridge on his lines; right end a few px off |
| 9-XXV | CLOSE | 1.78 | 9-XXVI 2.77 | +1.00 | outline on his lines; inner lines near the apex not on his |
| 9-III | NOT MATCHED | 2.05 p | 9-IV 3.00 | +0.95 | numbers within CLOSE; overlay: cut diagonal and right side 8-10 px off, not a view of his drawing |
| 9-VI | NOT MATCHED | 2.01 p | 9-VII 3.17 | +1.15 | numbers within CLOSE; overlay: many of his lines with no model line |
| 9-XVIII | NOT MATCHED | 2.04 | 9-XIX 2.69 | +0.65 | numbers within CLOSE; overlay: wrong view, lines elsewhere |
| 9-XX | NOT MATCHED | 2.49 p | 9-XXII 3.32 | +0.83 | numbers within CLOSE; overlay: the piece's lines off his |
| 9-XXVIII | NOT MATCHED | 1.61 p | 9-XXIX 4.67 | +3.06 | numbers within CLOSE; overlay: his inclined cut line is not in the model, which draws a horizontal line he does not |
| 9-XI-0, 9-XII-0, 9-XIX, 9-XVII, 9-XXIV | NOT MATCHED | 1.42, 2.18 p, 2.32 p, 2.32, 1.85 | 9-XII 1.80, 9-XIX 2.46, 9-XX 2.13, 9-XVIII 2.30, 9-XXV 1.98 | +0.38, +0.28, -0.18, -0.02, +0.13 | fits within 2.5 px but no margin over the control: the drawing does not single out our member |
| 9-I-1, 9-I-2, 9-I-3 | NOT MATCHED | 5.13, 3.90, 3.13 | 9-I-2 2.91, 9-I-3 5.54, 9-II-0 2.64 | -2.22, +1.63, -0.49 | above 2.5 px |
| 9-II, 9-II-0 | NOT MATCHED | 2.85, 2.62 | 9-II-0 2.60, 9-III 2.52 | -0.25, -0.10 | above 2.5 px |
| 9-IX, 9-IX-0, 9-X, 9-X-1 | NOT MATCHED | 3.27, 3.05, 3.32, 2.74 | 9-IX-0 2.99, 9-X 2.20, 9-X-1 3.01, 9-X-2 3.22 | -0.28, -0.85, -0.31, +0.48 | above 2.5 px |
| 9-XI-1, 9-XI-2, 9-XII | NOT MATCHED | 3.20, 2.88, 2.95 | 9-XI-2 2.80, 9-XI-0 3.08, 9-XII-0 3.17 | -0.40, +0.20, +0.23 | above 2.5 px |
| 9-XXII-1, 9-XXVI, 9-XXVII | NOT MATCHED | 2.82, 3.00, 2.61 | 9-XXVIII 2.57, 9-XXVII 3.53, 9-XXVIII 2.82 | -0.26, +0.53, +0.21 | above 2.5 px |
| 9-XXIX, 9-XXX | NOT MATCHED | 6.07 p, 3.74 p | 9-XXX 5.43, 9-III 4.05 | -0.64, +0.31 | above 2.5 px |

**Verdict changes.** Every one of these 75 rows was null (fit still needed) in drawing-sweep.json; none had an earlier
verdict, so no verdict is reversed. 8-XXVII stays NOT MATCHED from the 30 Dec family fit (not refitted here: no model in the
fitter file; refitted in the follow-up below, still NOT MATCHED). Against the 29 Dec pilots: 8-XVIII and 9-VII (wrong poses) and 9-IV (no pose) are now CLOSE; 8-XIII is NOT MATCHED.

**What NOT MATCHED says here.** No rigid view of our member at the build file's example values (the member drawn in the app)
draws his figure within 2.5 px with a margin over the control. For rows built as families with free values ('sliders' in
the build file: 8-I-1, 8-V, 8-VII-1, -2, -3, 8-IX, 8-XIII, 8-XXIV, 8-XXXII, 8-XXXIII), another member might fit; no member was
fitted per drawing (no margin stacking). A family fit needs one value that explains several drawings and beats the control,
as in the Part VI cap test. The single-view chamfer is coarse where Goldberg drew freehand: on the Part VI drawings, true views
leave corners 9-16 px off. So a NOT MATCHED from numbers alone (above 2.5 px) is weaker than one from an invariant.

**Left.** (1) 8-I-1-0: no drawing of its own was found in the table. (2) The 10 family rows above, if a family fit is wanted.
(Items left on first writing, the twelve unmodelled B4 rows, the 9-XXVIII and 9-XXIX crops and 9-I-3 against 9-II, are closed in
the follow-up below.)

### T2 follow-up (30 Dec): the twelve unmodelled B4 rows, 9-I-3 against 9-II, the 9-XXVIII and 9-XXIX crops
Coordinator, 30 Dec (no incomplete agent work). Same fitter, settings, verdict rule and control rule. No family fits.

**(1) The twelve B4 rows without a fitter model.** The models come from scripts/dsweep_t2_models_iv.py: each piece is the
exact member that the Part IV gallery (fig_p4_gallery.py) draws and checks. The script repeats the check, 8 faces plus
Goldberg's printed edge count and formula, and every row passes (FINAL ok). 8-XXVII is the drawn reading, the hexagonal sixth
of the 30 Dec family fit: 7-XXIX at the example value f = 1/4 of exact_xxvii0.py, cut by the regular hexagonal prism of
inradius 1/2 (341-1(10), as printed); f was not fitted. Its parents are the triangular prism and the hexagonal prism, both drawn
dashed. The fitter now accepts more than one parent (key Qs); nothing else changed. Other parents come from each
construction: the hexagonal prism of the -s halves, the square honeycomb cell for 8-XV and 8-XVII, the cell 12-V for 8-XX, the
pentagonal prism for 8-XXVIII and the hexagonal prism for 8-XXX. Every piece lies inside its parents. 8-XIV and 8-XXVII-0 have no
parent. Controls follow the control rule on the enlarged model file (dsweep_t2_rows.py, results/t2_dsweep/t2_rows_b.json).
The 38 rows fitted first keep the controls they were fitted with. Fitter time 3.5 min (t2_b4new.log).

| row | verdict | own | control | margin | what decides |
|---|---|---|---|---|---|
| 8-XVII | CLOSE | 2.01 p | 8-XVIII 4.47 | +2.46 | parent outline and the cut diagonal on his lines; left inner edges 3-5 px beside his |
| 8-XXVII-0 | NOT MATCHED | 2.24 | 8-XXVIII 3.31 | +1.07 | numbers within CLOSE; overlay: not a view of his drawing (model lines run past his; his inner lines have no model line) |
| 8-XV | NOT MATCHED | 2.35 p | 8-XVI 2.60 | +0.25 | fits within 2.5 px but no margin over the control (same square honeycomb parent) |
| 8-XXVII | NOT MATCHED | 5.88 p | 8-XXVIII 8.26 | +2.39 | above 2.5 px; agrees with the 30 Dec family fit (not matched in proportion) |
| 8-XXX | NOT MATCHED | 3.86 p | 8-XXXI 6.54 | +2.68 | above 2.5 px (built from his drawing, z9 = -3/4, at L = 3) |
| 8-XXVIII | NOT MATCHED | 4.28 p | 8-XXIX 4.93 | +0.66 | above 2.5 px |
| 8-XIV | NOT MATCHED | 4.13 | 8-XV 3.87 | -0.25 | above 2.5 px |
| 8-XX | NOT MATCHED | 5.30 | 8-XXIV 5.09 | -0.21 | above 2.5 px |
| 8-II-s, 8-III-s | NOT MATCHED | 3.62 p, 3.56 p | 8-I-s-0 3.32 | -0.30, -0.25 | above 2.5 px |
| 8-II-s-0, 8-III-s-0 | NOT MATCHED | 5.10 p, 7.06 p | 8-I-1 2.42 | -2.68, -4.64 | above 2.5 px |

B4 is now complete except 8-I-1-0 (no drawing): 50 of 51 fitted, 2 matched, 9 close, 39 not matched. 8-XXVII is confirmed NOT
MATCHED (now also by the sweep).

**(2) 9-I-3 against 9-II.** Goldberg's rows (1982, pp. 300-301):
- 9-I-3: "Deformed capped half-cube, 16 edges, 54-54, 1/6 of deformed 4-cube star-cluster".
- 9-II: "Capped quadrilateral prism, 16 edges, 54-54, 1/2 of 12-faced deformed pencil cube".

Same edge count and same formula; two constructions. Ours (enneahedra_cat.py, both rows checked against his formula):
- 9-I-3 = the box [-1,1]^2 x [0,1] with the apex (0,0,2), the centre of the central cube.
- 9-II = the half z <= 0 of the pencil cube (cube [-1,1]^3 with apexes (0,0,+-2)), that is, the box [-1,1]^2 x [-1,0] with the
  apex (0,0,-2).

These are congruent (a half-turn), so the two models are rightly one solid at these members. This is a case of his remark on
p. 300: "sometimes a particular shape can be derived by different methods". His two drawings are of the same shape too (a
square prism capped by a pyramid, the same two views). Nothing to rebuild; both verdicts stand (NOT MATCHED, 3.13 and 2.85 px).
The two families can part under their deformations, but no deformed member was fitted (no margin stacking).

**(3) The 9-XXVIII and 9-XXIX crops.** P. 305 at 200 dpi was read. Each of these two rows has ONE drawing, the piece inside its
dashed parent, unlike the Koch rows above it (two views each). The p5_drawcrops boxes (690-1002 x 870-987 and 685-1082 x
1050-1262) hold exactly that drawing and nothing else. Nothing to recrop or refit; both verdicts stand.

**Credits.** Pose solver, chamfer score and crops as in "Drawing sweep (29 Dec)" (Part VII's p7_cornerpose; Part VI's crops
and read-pose refinement); Fibonacci sphere grid (standard). With Claude (Anthropic).
