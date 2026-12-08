# Ice heptahedra (DICTO 7 Dec 2026: "a heptahedron based on the triakis truncated tetrahedron?!")

Context: stacking-disordered ice mixes cubic (diamond network) and hexagonal (lonsdaleite network) stacking; DICTO's aim "one
piece, any stacking" moved from close packing (RD / TRD) to tetrahedral networks. With Claude (Anthropic). Float.

scripts/ice_cells.py (FINAL ok; bonds checked: 4 neighbours at 1 in both):
- **Cubic ice (diamond):** oxygen cell = triakis truncated tetrahedron (16 corners, 30 edges, 4 hexagons + 12 triangles).
  #126 cut on its centre tetrahedra: **60 heptahedra in 3 kinds (12, 24, 24)**; each fills space by #126 Corollary 2.
- **Hexagonal ice (lonsdaleite, ideal):** oxygen cell 15 corners, 24 edges, 11 faces (7 triangles, 3 hexagons, one 9-gon across
  the c axis: the bisector of the vertical bond; checked: no false corners; 3 corners where 4 faces meet).
  48 heptahedra in 6 kinds (3, 6, 6, 6, 6, 21).
- **Shared kinds: 1.** So the two cells' heptahedra are not one common set: this decomposition does not give "one piece, any
  stacking" for ice. (Atoms at a cubic/hexagonal boundary in disordered ice have yet other cells: not computed.)
Shells of the cubic-ice heptahedra: job iceshells (3 shells, dodecahedron control).

## The hexagonal-ice cell IS DICTO's three-heptahedra solid (7 Dec)
DICTO recalled the 11-faced space-filler with a nine-gon (study 2026-12-03-three-piece-solid: 3 heptahedra of the triangular
bipyramid round one apex; 15 corners, 24 edges, 7 triangles + 3 regular hexagons + 1 nine-gon; fills space with 2 copies in
different orientations). scripts/same_shape.py (FINAL ok): same 15 corners; sorted corner-distance lists equal up to scale (max
difference 1e-7; scale 0.408248 = 1/√6 three-piece : ice cell). So, to float precision, **the three-heptahedra solid is the oxygen
(Voronoi) cell of ideal hexagonal ice / lonsdaleite**, which explains why it fills space with two orientations (the two atom sites
of the hexagonal net). To do before claims: exact congruence (corner matching, as in the congruence rule), and prior art for the
lonsdaleite Voronoi cell (likely described in crystallography: then the credit is: the cell is known; DICTO's construction of it
from three bipyramid heptahedra, and its link to #126, are his).

## EXACT (scripts/exact_same.py, sympy, FINAL ok)
The three-heptahedra solid (canonical: triangular bipyramid of edge 1, the three #126 pieces round one apex) and the oxygen Voronoi
cell of ideal lonsdaleite (a = 1, c = √(8/3), u = 3/8; every corner checked exactly inside all bisector planes) have 15 corners
each, and one similarity of scale exactly 2/3 maps all 15 corners of the cell onto the solid's, exactly. (The script's "faces 26"
line counts neighbours touching the cell at a corner as well as true faces; the face count is 11, from ice_cells.py.)
The map has determinant sign −1, but the solid has mirror planes (three-fold symmetric with mirrors), so no mirror claim is made.
**Result: DICTO's three-heptahedra solid IS the oxygen cell of ideal hexagonal ice (lonsdaleite), exactly.**
Credit (to settle with prior art): the cell is probably known in crystallography; the pieces are DICTO heptahedra (#126 cut), whose
general class is Goldberg's 7-XVI (1978); building the cell from three of them is DICTO's (study 2026-12-03).

## Shells (job iceshells, FINAL ok; dodecahedron control clean)
- Cubic-ice cell: shells 180, 360, 600 new (= 60 x 3, 6, 10); 1200 total; 0 overlapping pairs.
- Hexagonal: shells 144, 288, 480 new (= 48 x 3, 6, 10); 960 total.

## Every oxygen cell of stacking-disordered ice (step 1; scripts/ice_mixed.py, log data/ice_mixed.log, FINAL ok)
A 60-layer random cubic/hexagonal stacking (controls: pure ABC gives the triakis truncated tetrahedron, pure AB the 11-faced cell;
bonds checked) shows **exactly 4 oxygen cells**, each fixed by two letters: the atom's own layer (h or c) and the next layer on its
bonded side (46 contexts of width 5 seen, none ambiguous):
- c, c: 16 corners, 16 faces (12 triangles + 4 hexagons) = the triakis truncated tetrahedron (cubic ice).
- h, h: 15 corners, 11 faces (7 triangles, 3 hexagons, a nine-gon) = the hexagonal-ice cell = DICTO's three-heptahedra solid.
- h then c: 16 corners, 13 faces (9 triangles, 3 hexagons, a nine-gon): mixed cell.
- c then h: 15 corners, 14 faces (10 triangles, 4 hexagons): mixed cell.
The two mixed cells always occur together (wherever an h layer meets a c layer). Prior art for the mixed cells: to check.

## OEIS (steps 2-3)
Classical counts exist: A011768 (Barlow packings of exact period n; McLarnan 1981; Estevez-Rams et al. 2005), A114438, and
A011946-A011956 (by space group). A piece-defined count does not give a new sequence: the cells a periodic stacking uses are
{mixed pair} ∪ {h,h cell if 'hh' occurs} ∪ {c,c cell if 'cc' occurs}, so any such count is plain binary-word combinatorics of the
classical h/c sequences. Verdict: no new OEIS entry from this; the result is the 4-cell catalogue itself.

## Prior-art check (7 Dec 2026)
Sources checked: our library (ask-library: Blatov 2004 "Voronoi-Dirichlet polyhedra in crystal chemistry" catalogue entry, not read;
Keller et al. 2023 hexagonal Si/Ge polytypes p.3, stacking notation only); web: Wikipedia "Plesiohedron" (diamond -> triakis
truncated tetrahedron, listed); arXiv 1204.6555 (Voronoi tilings hidden in crystals, Example 24 lonsdaleite: cell shape not seen);
AFLOW prototype A_hP4_194_f (lonsdaleite structure only); Sabariego-Santos math/0608039 and Koch/Fischer (cubic groups only);
RSC PCCP 2015 stacking-disordered ice review; arXiv 2604.07160 (Josehedron, unrelated). Searches for the lonsdaleite Voronoi cell
with a nine-gon, and for Voronoi cells of mixed cubic/hexagonal stacking (ice, SiC polytypes): no explicit description found.
Verdict: the cubic-ice cell is classical (triakis truncated tetrahedron). The hexagonal-ice cell is very probably known in crystal
chemistry (Voronoi-Dirichlet polyhedra of atoms are catalogued, e.g. Blatov's work), but no source stating its form was found; the two
mixed cells were not found anywhere. Next free route: read Blatov 2004 and arXiv 1204.6555 Example 24. Until then, wording: "we found
no description of ...", never "new".
Read (text search on the compute host, no tokens on the paper body): arXiv 1204.6555 Example 24 is NOT the atom cell: its "Voronoi
cell" is a regular hexagonal prism of an auxiliary lattice, with the lonsdaleite atoms on its surface. So that source does not
describe our hexagonal-ice cell. Blatov 2004 (a book chapter/review) is a catalogue entry only, no free copy in the library.
Also checked (DICTO found it via CiNii): Hinuma & Katsura 2022, STAM Methods 2, 75-83 (CC BY), Delaunay tetrahedralization of ICSD structure types: open supplement lists wurtzite (ZnS 2H, the lonsdaleite topology) only as angle statistics; no Voronoi cells, no lonsdaleite/ice. Main PDF blocked to scripts. Not a description of our cells.

## The piece set for every ice stacking (scripts/ice_kinds.py, FINAL ok; float)
#126 cut on the centre tetrahedra of all four oxygen cells (kinds by sorted edge lengths, mirror images together):
- cubic-cubic cell: 60 heptahedra in 3 kinds; hexagonal-hexagonal: 48 in 6; hexagonal-then-cubic: 54 in 7; cubic-then-hexagonal: 54 in 4.
- **Union: 8 kinds of DICTO heptahedron build the oxygen cells of EVERY cubic/hexagonal ice stacking** (each kind fills space alone,
  #126 Corollary 2). One kind occurs in all four cells, two in three cells, five in two cells; the hexagonal cell's 6 kinds all
  recur in the mixed cells.
To do: exact kinds (sorted edge lengths can in rare cases merge two different tetrahedra: check by corner matching); whether a
keying of these 8 kinds allows exactly the legal stackings (the 'one piece, any stacking' question for ice).
Fewer kinds? (DICTO: "8 kinds is a lot"; scripts/ice_kinds2.py): with the face point at the foot of the perpendicular from the
atom (the bond midpoint, shared across the face) instead of the centroid, the union drops only from 8 to **7** (cells 3, 6, 6, 4).
The variety is intrinsic: the four cells have different faces. Lead: a different decomposition, the regular coordination tetrahedra
(each oxygen with its 4 bonded neighbours, regular in both ideal ice forms), where cubic and hexagonal ice share the same regular
tetrahedron and differ only in how the tetrahedra meet (staggered vs eclipsed) and in the gaps.

## Delaunay cells: the dual decomposition (scripts/ice_delaunay.py, ice_delaunay_shapes.py; FINAL ok; float)
Atoms on each empty sphere (centred at a Voronoi corner) form one Delaunay cell; co-spherical sets merged (no arbitrary splits).
Units: bond 0.6124, second-neighbour distance 1. **Only 4 Delaunay cells occur in any cubic/hexagonal stacking** (40-layer random
stacking adds none beyond the pure ones):
- regular tetrahedron of second neighbours (edge 1, volume √2/12 = 0.117851): cubic stacking only;
- a 6-corner cell with 8 triangles (edges bond and 1), volume also 0.117851: in BOTH cubic and hexagonal stacking (the shared cell);
- two trigonal prisms (2 triangles + 3 quadrilaterals): small (volume 0.10803, an edge 1.0206) and large (0.265165, the hexagonal
  channel), hexagonal stacking only.
So the dual side needs 4 cells, against 7-8 heptahedron kinds on the Voronoi side.
Heptahedra of the 4 Delaunay cells (scripts/ice_delaunay_hepta.py, FINAL ok): tetrahedron 4 pieces in 1 kind; shared 8-triangle cell
8 in 2; small prism 14 in 6 (its sphere centre lies outside: centroid used); large prism 14 in 3. **Union 12 kinds** (cubic stacking
alone: 3; hexagonal: 11). Cutting into heptahedra multiplies kinds on this side. Best heptahedron count so far stays 7 (Voronoi cells,
foot point). The settled small numbers are at the CELL level: 4 Voronoi cells, 4 Delaunay cells. Verdict: for ice, the friendly
pieces are the cells, not their heptahedra; the next question is keying the 4 cells so they assemble only legal stackings.

## Do the 4 oxygen cells key themselves? (DICTO: "but we already have the 4 oxygen cells"; scripts/ice_selfkey.py, FINAL ok)
Face level, 40-layer random stacking: 5 face shapes (three kinds of triangle, one hexagon, one nine-gon); 18 face contacts occur;
face shape alone would allow 25; **7 shape-allowed contacts never occur** (e.g. cubic-cubic | hexagonal-hexagonal on a hexagon;
mixed | mixed on a nine-gon or a triangle). The hexagon (the face across each bond) is the SAME on all four cells, so it cannot tell
stackings apart; the nine-gon occurs only on the two cells with a hexagonal layer. So the cells are only partly self-keying: the shapes
alone do not force legal stackings. Caveats: "never occurs" is from one 40-layer sample, and face matching ignores how a face is
turned (orientation could forbid some of the 7). Next: test orientation (corner matching across each contact); if still loose, a key
on the hexagon faces only (the one face shared by all four cells) is the minimal addition.

## Chair/boat puckering as a key (DICTO: "could we change the hexagon shape?"; scripts/ice_pucker.py, step 1, label level)
Measured conformation of every bond with a hexagon face (196 in a 40-layer random stacking): ALL staggered (chair). The eclipsed
(boat) bonds are exactly the vertical bonds whose face is the NINE-GON. So the nine-gon already is the boat key, and every hexagon is
a chair bond: a chair/boat label on hexagons separates nothing (still 7 shape-allowed illegal contacts, all on chair hexagons:
cc|hc, cc|hh, ch|hh, hc|hc, hc|hh, ...). (The script's final print crashed on a non-hexagon line after printing these; no data lost.)
What remains to distinguish illegal contacts on a chair hexagon is HOW the chair is turned relative to the rest of each cell (its
phase against the stacking axis): step 2, corner level. Alternative key: tilt or offset the chair by the layer letters it joins.

## Test 1, corner level (scripts/ice_edgeclose.py, FINAL ok)
Pairwise, orientation forbids nothing: the bond hexagons are regular (12 matchings) and convex cells on opposite sides of a face
never overlap. Edge closure: the four cells' dihedral angles are only 70.529°, 90°, 109.471°, 120°, 144.736° (the
tetrahedron-octahedron family). For each hexagon contact, in each of the 12 matchings, every hexagon edge must close to 360° with
1-3 catalogue dihedrals. Controls: all 5 legal contacts close. The 5 illegal hexagon contacts (cc|hc, cc|hh, ch|hh, hc|hc, hc|hh)
ALL can close too. (The other 2 of the 7, on a triangle and on a nine-gon, were not in this test.)
**Verdict: the natural cells are not self-keying.** Legal ice stacking needs a deliberate key on the chair hexagons (option 2:
tilt/offset each chair by the two layer letters it joins), or a keyed variant of the cells.

## Test 1 of the TRD lead: the junction sheets (scripts/ice_sheet.py, FINAL ok)
Horizontal faces of all cells in a 3 x 3 patch, grouped by height (the planes between layers):
- at every HEXAGONAL junction: nine-gons and triangles (one each per cell on each side) cover the WHOLE plane (share 1.000): the
  cells above and below meet on one complete flat sheet, a 2D tiling of nine-gons and triangles;
- at every CUBIC junction: horizontal hexagons cover only 0.750 of the plane: the cells interlock across it with slanted faces.
The random stacking shows exactly this at each of its junctions (h: full sheet; c: 0.75). So a hexagonal junction is a flat parting
plane of the cell tiling: everything above it rests on one sheet, as the twin plane of the TRD in hcp. Reading for the layer lock:
the stacking choice is made at flat sheets (h) or across interlocking surfaces (c); a key needs only to mark the two kinds of junction.

## The contact rule: keep and swap (scripts/ice_rule.py, FINAL ok: 0 of all bonds in a 40-layer random stacking violate it)
A cell's type is (own layer letter, next layer letter on its bonded side).
- Across a VERTICAL bond (the two atoms of one column; the horizontal face: nine-gon if the layer is h, hexagon if c): the cells
  KEEP the first letter: (x, y) | (x, z).
- Across a SIDEWAYS bond (upper atom of layer i to lower atom of layer i+1; a slanted chair hexagon): the letters SWAP: (x, y) | (y, x).
Seen: vertical cc|cc, cc|ch, ch|ch, hc|hc, hc|hh, hh|hh; sideways cc|cc, ch|hc, hh|hh. The rule forbids the illegal hexagon
contacts cc|hc, cc|hh, ch|hh outright; hc|hc and hc|hh are legal only across a vertical bond (nine-gon), never across a slanted hexagon.
**Minimal key:** horizontal faces already carry the first letter by shape (nine-gon = h, hexagon = c) once horizontal and slanted
hexagons are told apart; each slanted hexagon needs a two-part SWAP key, half for the own letter and half for the neighbour's, placed so
that the halves face each other crosswise on contact. (A "swap" in DICTO's sense: memory swaps-everywhere.)

## The swap key, checked over every contact (scripts/ice_key_check.py, FINAL ok; exact combinatorics)
Key on each slanted hexagon: bumps shaped by the cell's OWN letter on the far half, sockets shaped by its NEIGHBOUR letter on the near
half; no bumps on horizontal faces. Over all 10 cell pairs x 12 matchings: the key fits exactly the 3 legal sideways contacts
(cc|cc, ch|hc, hh|hh) and none of the 7 others. So the 4 keyed oxygen cells can assemble only the bonds of real ice stackings.
Next: build the keyed cells geometrically (bumps as small pyramids/sockets, volume-neutral) and render; then a growth test (random
legal assembly layer by layer) to confirm every assembly the keys allow is a real stacking.

## Step 3: every key-allowed assembly is a real stacking (proof sketch; facts used were verified above)
Bond graph (ice_rule.py, every bond checked): each atom has one vertical bond (to the other atom of its column, same layer) and three
sideways bonds; each lower atom of layer i+1 is bonded sideways to three upper atoms of layer i, and the upper atoms of a layer are
connected to each other through such shared lower atoms (the layer's bilayer network is connected).
1. Swap key on sideways bonds: a lower atom of layer i+1 of type (u, v) forces each of its three upper neighbours in layer i to be
   (v, u). By connectedness, ALL upper atoms of layer i have one type (x_i, x_{i+1}) and all lower atoms of layer i+1 the type
   (x_{i+1}, x_i): **the keys force layer coherence** (the whole layer chooses together, as real ice grows).
2. Keep rule on vertical bonds (nine-gon = h, hexagon = c): the lower and upper atoms of one column share their first letter, so
   layer i is consistently x_i.
3. So a key-allowed assembly is exactly a word x_1 x_2 x_3 ... in {h, c}, and every such word is the Hägg/Jagodzinski symbol of a
   close-packed (here: ice) stacking (the ABC sequence follows from the word up to its start).
**Proposition (to write exactly): the 4 keyed oxygen cells assemble into exactly the cubic/hexagonal ice stackings, every one of them
and nothing else.** Classical inputs to credit: the h/c (Jagodzinski) notation; DICTO's: the cells from his heptahedra, the keep/swap
reading, the key. To do for a paper: exact cells, the connectedness argument written out, the keyed solids rendered.

## Step 1: the four cells EXACT (scripts/exact_cells.py, sympy; every corner checked exactly inside every bisector)
(a = 1, ideal c/a = √(8/3).) cubic-cubic: 16 corners, 16 faces, volume √2/4. hexagonal-hexagonal: 15 corners, 11 faces, √2/4.
hexagonal-then-cubic: 16 corners, 13 faces (one nine-gon), **97√2/384**. cubic-then-hexagonal: 15 corners, 14 faces, **95√2/384**.
The two mixed cells differ from the pure volume by exactly ±√2/384 and always occur in pairs, so the density is unchanged: at every
stacking change, volume √2/384 passes from one cell to its partner. (An earlier run's check wrongly demanded four equal volumes.)

## Step 2 verified (scripts/ice_connect.py, FINAL ok): cubic, hexagonal and random junctions: every layer's upper atoms connected through
the next layer's lower atoms; 4 bonds per atom; each lower atom has 3 sideways bonds down. The layer-coherence step of the proof holds.

## Step 3: keyed cells rendered (scripts/render_keyed.py; figures/ice_cells_keyed.png). Bumps (own letter) and sockets (neighbour letter) on
the slanted hexagons, h tall red, c low blue; horizontal faces unkeyed. Drawn as pyramids; a manufactured version needs exact
volume-neutral key shapes. (The plot occasionally fails with a NaN axis error and is retried.)

## Step 4: prior art for the mixed cells (7 Dec 2026)
Searched: Voronoi cells at stacking faults / twin boundaries in diamond, wurtzite, zincblende polytypes; Voronoi-Dirichlet polyhedra of
ice Ih / Ic. Found related, not the cells: VoroTop (Lazar et al., arXiv 1804.04221: Voronoi topology to label fcc/hcp environments
and stacking faults in metals, not tetrahedral networks); arXiv 1805.02619 (second neighbour shell: cuboctahedron in ice Ic,
anticuboctahedron = Johnson J27 in ice Ih, a 120° turn of one tetrahedron: the classical fact behind our two pure cells' 12 triangles);
arXiv 2512.22194 (mathematical primer on ice); ar5iv 1307.4611 (coordination sequences). Verdict: no description found of the two
mixed oxygen cells (13 and 14 faces) or of the √2/384 volume exchange; wording stays "we found no description of". Credit at use: the
second-shell cuboctahedron / anticuboctahedron; VoroTop as the general method of reading environments from Voronoi topology.

## Heptahedra for all ice stackings (scripts/ice_kinds_keyed.py, FINAL ok; float, mirror images together; foot-point split)
Unkeyed: **7 kinds** of DICTO heptahedron (cells: 60, 48, 54, 54 pieces). Keyed (swap-key marks carried by the pieces on slanted
hexagons): **15 kinds** (cells: 6, 9, 9, 7 keyed kinds). So: 7 shapes build every ice stacking; with the key, 15 marked kinds build
exactly the real stackings and nothing else. To do: exact kinds by corner matching.

## Exact kinds (scripts/exact_kinds.py, FINAL ok; sympy; corner matching with the kept corner = the atom fixed, mirror images together)
**7 heptahedron shapes and 15 keyed kinds build every ice stacking, exactly** (cells: cc 3/6, ch 4/7, hc 6/9, hh 6/9). All squared
edge lengths rational (a = 1).

## Lean (lean/Stacking.lean; project on the compute host beside dicto-heptahedra, sharing its Mathlib v4.35.0-rc2 packages)
`DictoIce.labelling_is_word`: every labelling obeying KEEP (vertical bonds) and SWAP (sideways bonds), with each layer connected
through the next and every lower atom bonded down, is a word x : ℤ → Bool with upper atoms (x i, x (i+1)) and lower (x i, x (i−1)).
`DictoIce.word_is_labelling`: conversely every word gives such a labelling. lake build OK (739 jobs); no sorry; axioms: propext only.
Scope: the geometric inputs (bond graph, connectedness, cell faces, key fit) are hypotheses here, verified in the study scripts.
To do for Palomar-readiness: a negative control (drop SWAP -> a non-word labelling exists) and the comparator setup.
Negative control added: `DictoIce.keep_alone_not_enough` (KEEP alone admits non-word labellings: the swap key is needed); builds; propext only.

## CORRECTION (7 Dec, found while building the atom stars; scripts/foot_check.py)
The foot of the perpendicular from the atom lies OUTSIDE most faces of the ice cells (cc 12 of 16, hh 6 of 11, hc 9 of 13, ch 9 of 14), so
the foot-split pieces overlap (1.25-1.5 x the cell volume). The counts "7 shapes / 15 keyed kinds" (ice_kinds2.py foot branch,
ice_kinds_keyed.py, exact_kinds.py) are WITHDRAWN. Centroid split (always inside a convex face; tiles exactly, atom stars 8/9 checked):
**8 shapes, 16 keyed kinds** (ice_kinds_keyed_centroid.py, float). Exact corner-matching count to redo with the centroid split. The
lattice census (parallelohedra study) is unaffected: lattice Voronoi faces are centred on the foot. Atom stars: figures/atom_stars.png.

## Overnight job sicpoly (FINAL ok)
**Exact recount, centroid split (exact_kinds_centroid.py): 8 heptahedron shapes, 16 keyed kinds** (cells cc 3/6, ch 4/7, hc 7/10, hh 6/9):
the float values of the corrected Proposition 5 are exact.
SiC polytypes (sic_polytypes.py; cells used -> shapes / keyed kinds): 2H hh 6/9; 3C cc 3/6; 4H ch,hc 8/14; 6H cc,ch,hc 8/15; 8H 8/15;
15R (Zhdanov (32)3, letters hchcc x3) cc,ch,hc 8/15. The 21R row is WITHDRAWN: the word used contains 'hh', but real 21R is Zhdanov (34)3
(hccc hcc repeated, no hh); redo with the right word. Reading: every polytype with both letters but no 'hh' needs 8 shapes and 14-15 keyed
kinds; only stackings with an hh pair (2H, or faults) need the hexagonal cell.
SiC polytypes from Zhdanov symbols (scripts/sic_polytypes2.py, FINAL ok; controls 4H, 6H reproduce): 4H (22) ch,hc: 8 shapes / 14 keyed;
6H (33), 8H (44), 10H (55), 15R (32)3, 21R (34)3 [corrected], 27R (2223)3, 33R (3332)3: cc,ch,hc: 8 / 15; 9R (21)3 (a metal stacking,
Sm-type) ch,hc,hh: 8 / 15. Observation: a Zhdanov symbol with every number >= 2 has no 'hh' pair, so the hexagonal-pair cell (DICTO's
three-heptahedra solid) never occurs in the common SiC polytypes; it needs a 1 in the symbol (2H = (11), 9R = (21)3).

## 8 Dec 2026: referee fixes (paper revised; DICTO approved the fixes)
New exact machinery: scripts/exact_ice.py (rational coordinates (x, y/√3, z/√(2/3)): every atom and bisector rational, corners in Fractions;
exact_cell with a distance certificate 4R² < d²).
- **Theorem 1 exact by exhaustive enumeration** (scripts/exact_census.py, log data/exact_census.log, FINAL ok): window layers i-3..i+3, all
  atoms within 13c/8 (every left-out atom at least that far); largest R² = 41/96, 2R = 1.307 < 2.654, so the window suffices (negative
  control: window i-1..i+1 fails the certificate). Own layer A, bonded side B (half-turn symmetry); 32 words x 2 atoms = 64 cells, exact:
  4 classes by the two letters, each ONE exact corner set (lower atoms compared after z -> -z), classes differ; volumes as exact_cells.py.
  (Since 2R < 9c/8, layers i±3 cannot even contribute.)
- **Sheet coverage exact** (same script): mid-plane of every h layer covered exactly 1, every c layer exactly 3/4 (hexagons of side 1/2).
- **Key on the real geometry** (scripts/exact_key.py, log data/exact_key.log, FINAL ok). A 3+3 split by the horizontal plane through the
  hexagon centre is IMPOSSIBLE: that plane passes through two opposite corners. Every slanted hexagon has corners in pairs along the axis:
  2 level (opposite), 2 away from the cell's vertical bond (adjacent), 2 toward it (adjacent). Key: bumps (own letter) on the away pair,
  sockets (neighbour letter) on the toward pair, level corners bare. No 3-corner rule can work on the cubic cell: its mirror through a
  sideways bond swaps the level corners (checked), and the cc|cc bond midpoint is an inversion centre (checked), so a handed rule picks the
  same level corner on both sides. Checks: all 57 sideways bonds of a 32-layer random stacking (seed 2026): shared hexagon identical from
  both sides, key fits in the real contact; complete 12-matching check: fits exactly cc|cc, ch|hc, hh|hh, none of the other 7; negative
  control (bumps on the upper pair for every cell) fails on real contacts. ice_key_check.py (abstract) passed by construction: superseded.
- **Figure 2 redrawn** (scripts/render_keyed.py, now from the exact cells and this rule; FINAL ok).
- **Keyed kinds recounted for the new key** (scripts/exact_kinds_key2.py, log data/exact_kinds_key2.log, FINAL ok; control reproduces 8 shapes,
  60/48/54/54 pieces): 8 shapes, **16 keyed kinds** (per cell cc 7, hh 10, hc 11, ch 8; marks = unordered pair at the two face corners).
- Paper: Theorem 4 restated as the keep/swap rule on the layered bond graph (the Lean core); rigidity (every face-to-face assembly has that
  bond graph) stated OPEN with reasons (unkeyed horizontal faces, 60° turn of c hexagons, triangles unconstrained, edge closure);
  connectedness proved in text (honeycomb nets); Prop 3 -> Remark 3; Prop 5 = count only, with the 8/9 + stars wording (stars filled in
  DICTO's builds by further copies of the same heptahedra, sampled: study 2026-12-08-gap-pilot); "layer" defined once (vertical-bond pairs),
  §3 planes = mid-planes; c = two-layer repeat; physical hooks softened and cited (Malkin et al., Kuhs et al. 2012); Theorem 2 with both
  normalisations; reference list [1]-[13]; prior art: hh cell probably known, Blatov 2004 not consulted, only the mixed cells and √2/384 as
  "no description found". Draft PDF to the reading folder.

## 8 Dec 2026: five new figures for the paper (DICTO: "Four cells also needs more figs")
Scripts scripts/figs_v2_*.py (helpers in figs_v2_common.py, imported); each run on the compute host, logs data/figs_v2_*.log, all FINAL ok.
Figures in figures/ and the paper's figures/; paper figures renumbered in reading order (old Figure 2, the keyed cells, is now Figure 5).
- Figure 2, figs_v2_column.png (§1): one period of the stacking with letters hhcc repeated (positions ABABCACABCBC...), eight exact
  cells along one chain of bonds, coloured by type. Checks: each cell has Theorem 1's corners, face sizes, volume for its letters; all
  four types occur; consecutive cells share their bond face exactly.
- Figure 3, figs_v2_three.png (§2): the hh cell beside the three-heptahedra solid in the bipyramid, one orientation and scale (the exact
  similarity of exact_same.py, run inside; scale^2 = 4/9). Checks: the three pieces' hull = cell x 2/3, 15 corners, 7 + 3 + 1 faces.
- Figure 4, figs_v2_sheets.png (§3): mid-plane faces; h layer covered exactly 1 (one nine-gon + one triangle per lattice cell), c layer
  exactly 3/4 (regular hexagons of side 1/2, sides checked exactly).
- Figure 6, figs_v2_keepswap.png (§4-5): (a) bond graph in the vertical plane through A, B, C (28 atoms, 14 vertical bonds: keep holds,
  10 sideways bonds: swap holds; every drawn atom a real site, every bond 3c/8 exactly, inner atoms exactly one in-plane sideways bond);
  (b) the shared hexagon of the real ch | hc bond (layers 8|9), opened like a book: same six corners from both sides, bumps (away pair)
  meet sockets (toward pair) of the same letter, level corners bare.
- Figure 7, figs_v2_hepta.png (§6): the hc cell cut into 54 heptahedra (by shape; pulled apart by keyed kind; the cut-off corners =
  vertex stars). Asserted exactly: 60/48/54/54 pieces, shapes 3/6/7/4, keyed kinds cc 7, hh 10, hc 11, ch 8; 8 shapes, 16 keyed kinds;
  heptahedra fill 8/9 of every cell (cones sum to the cell volume; three cut-off corners per piece summed).
- Figure 5 (old Figure 2) caption reworded to the away/toward key (the drawing, for upper atoms, has away = upper pair: consistent).
- Naming (DICTO 8 Dec): "vertex stars" for the cut-off corners in the paper and on the cards; "the star law of #126" kept.
