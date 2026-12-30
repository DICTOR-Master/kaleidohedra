# The three-corner-cut tetrahedron fills space (30 Nov 2026)

KNOWN (found 30 Nov after DICTO's question on the pyrochlore link): J. H. Conway and S. Torquato, Packing, tiling, and covering with
tetrahedra, PNAS 103 (2006) 10612-10617 (open: PMC1502280), Covering Problem section: the truncated tetrahedra of the primitive
Welsh tessellation are tetrahedra of edge 3e with small tetrahedra of edge e removed, volume 23v; "the object of volume 24v
obtained by replacing just one of them exactly tiles space" = this shape (one small tetrahedron put back; 24v = 8 here). Stated in
one sentence there, no figure, name or proof; used for their covering density 9/8. FULL CREDIT to Conway and Torquato. Also:
Gabbrielli, Jiao, Torquato, PRE 86 (2012) 041141: the quarter-cubic honeycomb = the cristobalite (crs) tiling; Conway-Torquato
truncated-tetrahedron packing density 23/24, each truncated tetrahedron with its tetrahedral hole.
OURS (as far as these sources show): the exact check and renders; the Dehn-invariant ratio theorem (c = e/k forced for k cut
corners, so e/3 is the only possibility for three); the k = 2, 3, 4 family all filling space; the pyrochlore reading (checked:
every vertex in exactly two small tetrahedra, scripts in study); the 'only from tetrahedra' answer to Aristotle (#122).

DICTO's shape (from his search conversation, 30 Nov; DICTO "no this is it i believe"): a regular tetrahedron of edge 3 with three of
its four corners cut at depth 1 (cut tetrahedra of edge 1): a heptahedron with 3 triangles, 3 pentagons, 1 hexagon, 10 vertices,
15 edges; equivalently the uniform truncated tetrahedron with one small tetrahedron put back.

RESULT (exact, scripts/tiling_exact.py, data/tiling_exact.out, FINAL ok): it fills space. Copies of H on the fcc lattice of cube
side 4 and copies of its point reflection through (2,2,2) (= H turned by a half-turn, since H has mirror planes) on the same
lattice: volume 8 each, two per fcc cell of volume 16; each piece separated by a face plane from all 340 neighbours checked.
This is the quarter-cubic honeycomb (truncated tetrahedra + tetrahedra, 1:1) with each small tetrahedron glued to one truncated
tetrahedron (a translation-invariant matching). Control: the truncated tetrahedron alone fails the volume test (23/3).

WHY ONE THIRD (Dehn invariant, by hand, to be written out in the paper): cutting regular tetrahedra of edge c from k corners of a
regular tetrahedron of edge e gives Dehn invariant (6e - 6kc) (x) arccos(1/3); arccos(1/3)/pi is irrational, so it vanishes only at
c = e/k. Space-fillers have Dehn invariant 0 (Debrunner 1980, to be opened), so k = 3 forces c = e/3, the shape here. k = 4 gives
e/4 = the truncated tetrahedron of Damasceno et al. (reported in DICTO's search conversation; source to be opened).
k = 2 (c = e/2), TESTED (scripts/k2_cover.py, data/k2_cover.out): the piece is the octahedron of the octahedron-tetrahedron honeycomb
with two corner tetrahedra on faces meeting at one vertex, a hexahedron (2 rhombi, 2 trapezoids, 2 triangles); the honeycomb's cells
group exactly into such pieces on a periodic block of side 4 (32 pieces, exact cover), so it fills space. Very likely known
(simple grouping of a classical honeycomb; Goldberg 1977 hexahedra to check). So k = 2, 3, 4 all fill space at c = e/k.

PRIOR ART (open): Goldberg, On the space-filling heptahedra, Geom. Dedicata 7 (1978) 175-184, doi 10.1007/BF00181630: not freely
available (Internet Archive: no copy; scholar.archive.org behind a browser check); DICTO to borrow/copy. Also Goldberg 1976
(10.1007/BF00150781), 1977 (10.1007/BF00181585). Until read: no claim of novelty. (Superseded: the shape is in Conway-Torquato 2006, see top.)
Sources checked (30 Nov): Cromwell, Polyhedra (CUP 1997, archive.org polyhedra0000crom, read by DICTO, search "Goldberg"): Goldberg only
in Ch. 6 (his tristable deltahedra, Fig. 6.3, with Wunderlich's and Mason's models), nothing on space-filling heptahedra. MathWorld Heptahedron and Space-Filling Polyhedron pages (read by DICTO 30 Nov): no
space-filling heptahedra; Goldberg mentioned for his hexahedra only (so the search conversation's "16 of 34 heptahedron types" is
NOT confirmed from MathWorld; source unknown, not to be quoted). Springer: no preview of Goldberg 1978.
Grunbaum and Shephard, Tilings with congruent tiles, Bull. AMS 3 (1980) 951-973 (downloaded by DICTO 30 Nov; library copy
grunbaum-shephard-1980-tilings-congruent-tiles.pdf): cites Goldberg 1972-1979 incl. the heptahedra paper, gives NO list of
heptahedra, and says (p. 958, Problem (E)): Goldberg "has obtained many examples ... but there is no proof or claim that his lists
are complete". So even Goldberg 1978 could not show the shape is absent from all of space-filling literature; it could only show it
is (or is not) in his list.
NOTE for citing: the "Debrunner [1980]" in that survey is about tilings of higher-dimensional spaces by simplices; the Dehn-invariant
result for space-fillers is a different Debrunner 1980 paper (Zerlegungsgleichheit von Pflasterpolyedern mit Wuerfeln, Arch. Math.
35 (1980), to be opened before citing).

Figure: figures/heptahedron-spacefiller.png (scripts/render.py): (a) the piece, (b) 32 pieces pulled apart, (c) assembled.

CLEO-ICOS VERSION (DICTO 30 Nov "is it possible that a heptahedron based on cleo icosa could also fill space"; "its a
longer one that can fill the icosahedron with 20"): the Cleo-Icos (#29) = the pyramid from the centre of an icosahedron of
edge 1 to a face (face edge 1, edges from the centre = circumradius sin(2pi/5); 20 fill the icosahedron). Its three face
corners cut at one third (parallel to the opposite faces), centre corner kept: a heptahedron (3 triangles, 3 pentagons,
1 hexagon) of volume phi^2 at scale 3, with the Cleo-Icos's three mirror planes. IT FILLS SPACE: the affine map sending the
regular tetrahedron (0,0,0),(3,3,0),(3,0,3),(0,3,3) to the Cleo-Icos (centre, face corners) at scale 3 carries the exactly
checked tiling of tiling_exact.py (translations and point reflections) to a tiling by this piece and its point reflection,
which is congruent to it by a rotation (mirror symmetry). In general every tetrahedron gives such a filling (affine image);
Dehn: cutting corners parallel to the opposite faces at fractions c1..ck leaves (1 - sum c) times the tetrahedron's Dehn
invariant, zero iff sum c = 1 (Cleo-Icos: centre edges at 72 deg = 2pi/5 drop out; face edges at half the icosahedron's
dihedral angle). Figure: figures/cleo-icos-heptahedron.png (scripts/render_cleo.py; panel (a) the piece inside its
Cleo-Icos as glass). The general affine statement is likely known (it follows at once from Conway-Torquato's case): no
novelty claim before a check.
DICTO 30 Nov: "It is a slightly unusual modern tetrahedron so may not have been scoped." Sources checked for the general
affine statement and the Cleo-Icos case (30 Nov, one web search): arXiv 2312.01654 (tetrahedra tiling problem: Hill family,
a new family, <= 40 sporadic tetrahedra); MathWorld Space-Filling Tetrahedron (Sommerville 1922, four tetrahedra; Edmonds);
Gabbrielli-Jiao-Torquato 2012; plus the earlier list (Conway-Torquato 2006, Grunbaum-Shephard 1980, MathWorld, Cromwell).
None states the three-corner cut for a general tetrahedron or the Cleo-Icos case. Framing for #122: credited regular case
(Conway-Torquato); "every tetrahedron, by an affine map" stated as a corollary "not found stated" (no novelty claim);
DICTO's Cleo-Icos instance with its exact tiling and renders.
DICTO 30 Nov: the tetrahedron itself 'was well known in classical times' (the icosahedron as 20 pyramids from its centre). Naming for #122: Cleo-Icos (DICTO's name) = the classical centre-to-face pyramid of the icosahedron, stated at first use; what may not have been scoped is its three-corner cut filling space.
DICTO 30 Nov: 'it is the tetrahedron of aristotles time' — restated to him: the near-regular tetrahedron (face edge 1, centre edges 0.951) that 20 of fill the icosahedron, the near miss behind Aristotle's claim (20 REGULAR tetrahedra round a point almost close up: Conway-Torquato 2006, Lagarias-Zong 2012); its three-corner cut fills space. Story for #122 next version (Aristotle paper). CONFIRMED by DICTO 30 Nov ("yes").
SOURCE (opened 30 Nov, library copy Lagarias-Zong-2012-Mysteries-packing-regular-tetrahedra.pdf, Notices AMS 59 (2012)
1540-1549, p. 1541): Thomas Bradwardine (c. 1290-1349), Geometria Speculativa, "stated that there are differing opinions
whether the assertion of Averroes that twelve tetrahedra fill space is correct, that others assert that twenty regular
tetrahedra (locally) fill space. He observed that a regular icosahedron can be subdivided around its centroid into twenty
congruent tetrahedra. But he could not decide if the tetrahedra in this subdivision were regular tetrahedra." These twenty
are the Cleo-Icos. Lagarias-Zong (Fig. 5 and text): twenty regular tetrahedra can touch at a point without overlap, with small
gaps (the centroid-vertex distance is shorter than the edge). For #122: Bradwardine's tetrahedron, three corners cut at a
third, fills space. Conway-Torquato 2006 also give "Twenty regular tetrahedra about a shared vertex. The gaps amount to 1.54
steradians" (read 30 Nov).
DICTO's READING (30 Nov, his words tidied): 'a possible reading of that is that Bradwardine perhaps was wondering whether in Aristotle's time Cleo-Icos were thought of as regular tetrahedra.' For #122: present as DICTO's reading, next to the source's own words; the source says only that others asserted twenty regular tetrahedra fill space locally and that Bradwardine could not decide whether the icosahedron's twenty were regular.
30 Nov: DICTO's notes goldberg-7-XXIV.md (copy: sources/goldberg-7-XXIV-AI-summary-unverified.md; its own header: an
AI-generated summary, not verified against Goldberg 1978). Read in full. It describes Goldberg's Type 7-XXIV as 6 triangles +
1 trapezoid, 6 vertices, 11 edges (half of the ten-of-diamonds decahedron): NOT our shape (3 triangles, 3 pentagons, 1
hexagon; 10 vertices, 15 edges). Its section 3 has two errors we can show: a three-corner cut gives 3 triangles (not 4),
3 pentagons and 1 hexagon; and "such heptahedra only fill space when derived from Sommerville or Hill tetrahedra" is
contradicted by Conway-Torquato 2006 and our exact check (regular tetrahedron), and by the affine argument (every
tetrahedron). So it does not settle whether Goldberg's list contains our shape; Goldberg 1978 stays unread.
Checked against Wikipedia "Ten-of-diamonds decahedron" (read 30 Nov, revision of 22 June 2026): CONFIRMED there: Goldberg
1978 (Geom. Dedicata 7(2) 175-184) names the half-model "triply truncated quadrilateral prism", type 7-XXIV, 24th in his list
of space-filling heptahedra, 6 vertices, 11 edges, 7 faces (6 triangles, 1 trapezoid); the decahedron is Goldberg 1982's
10-II; the 6-X hexahedron. NOT on the page: the integer coordinates, "list of 56", any link to truncated tetrahedra, and
section 3 of the notes (where the two errors are). So the 7-XXIV facts are faithful; the truncated-tetrahedron framing and
section 3 are the distorted part.
30 Nov: DICTO's second notes (sources/goldberg-graph-A-novelty-check-AI-unverified.md; AI-generated, his own header flags
the wrong face count, the self-contradicting Sommerville list, and uncited catalog claims). Read in full. Not usable as
evidence about Goldberg's list ("Graph A" as defined does not fit our 3 triangles + 3 pentagons + 1 hexagon; "Types
7-XLIX to 7-LII" and the "two recipes" are uncited). Usable only as a criterion we already meet by proof: our parent
tetrahedra (regular; Cleo-Icos) do not fill space alone (Dehn invariant not zero), and the three cuts are what cancel it;
our exact check rules out voids (volume + pairwise disjointness). The regular case remains Conway-Torquato's.
DICTO 30 Nov (his idea, open): twenty heptahedra round the icosahedron centre = truncated icosahedron with 12 shallow pentagonal pits; 'maybe some combination of outward pentagonal pyramids and excavated might combine'. First facts (icosahedron edge 3): bump (outer cap) height 0.5257, pit depth 0.4253 = R/(3 sqrt5); ratio sqrt5 - 1, so a bump does not fit a pit; D(bump)+D(pit) = D(double pyramid) = (5/3) D(Cleo-Icos), not zero. Open: is any mix (a bumps, b pits) of Dehn invariant zero beyond the plain pitted solid (exact Dehn computation, cheap) and does any such body tile.
BUMPS AND PITS, Dehn (30 Nov, DICTO "cleo-icos bumps and pits dehn next"). Body = 20 heptahedra round the centre; at each of the
12 vertices one of: pit (nothing added), flat (inner pyramid filled: truncated-icosahedron vertex), full (inner + outer: the
icosahedron's tip). A cap without its pit filled would seal a void, so these are the only solid choices. Icosahedron edge 3,
all edge lengths rational where the angle is not a rational multiple of pi; delta = icosahedron dihedral (138.19 deg),
theta = hexagon-pentagon dihedral of the truncated icosahedron (142.62 deg). Exactly: D(full vertex) = 5 corners = (5/3) D(Cleo-
Icos) = 1 (x) 7.5 delta; D(flat) = D(truncated icosahedron)/12 = 1 (x) (5 theta + 2.5 delta). So with a flat and b full vertices:
D = 1 (x) (5a theta + (2.5a + 7.5b) delta). Zero iff 5a theta + (2.5a+7.5b) delta is a rational multiple of pi. PSLQ (80 digits):
no integer relation among theta, delta, pi with coefficients up to 10^8 (numerical, NOT a proof). So, on that evidence, only the
all-pits body (a = b = 0) has Dehn invariant zero; every mix of pits with flat or full vertices does not, and cannot tile.
Exact step still open: Q-independence of theta, delta, pi (delta/pi irrational is classical).
FIVE IN EACH PIT (30 Nov, DICTO "how groups of five heptahedra sunk into those pits would look"). Fact (scripts/sink5.py, LP +
hull volumes, FINAL ok): the pit at vertex V is the translate by (2/3)V of the tip at the centre of the five Cleo-Icos round the
radius OV (pit walls are parallel to the faces through O, since each corner was cut parallel to its opposite face). So the five
heptahedra round OV, moved out by (2/3)V, fill the pit exactly with their uncut tips (pit volume 0.243920915 = filled), with no
overlap among the five, with the pitted body, or between groups at neighbouring or next-but-one vertices: all twelve pits
filled at once, 20 + 60 heptahedra (render figures/five-in-each-pit.png, scripts/render_sunk.py). Each group's outer face again
carries a pit (the group is the pitted body's own five-piece fan), so the growth repeats: a candidate icosahedral growth rule.
Gaps remain between groups (seen in the render). Open: what the gaps are; whether repeating fills space or gives a
quasicrystal-like cluster (link to the 600-cell core of 20 Cleo-Icos).
PRIOR ART (30 Nov, two web searches; DICTO "prior art"). Not found stated: the icosahedron body (a truncated icosahedron with 12 pentagonal pits), five heptahedra
filling each pit, the 80-piece growth. Related, credited if used: excavated dodecahedron (pentagonal pits in a dodecahedron) and
excavated icosahedron (Wikipedia; our #123 family); Mackay icosahedron (55-atom cluster, growth continuing the fcc packing of the
twenty strained tetrahedra of the icosahedron; Doye thesis notes, doye.chem.ox.ac.uk); hard truncated tetrahedra forming
icosahedral twins by seeded growth (a dodecahedral super-cluster of 100 TTs; PMC9712591 / RSC Nanoscale Horiz. 2022 d1nh00599e).
The Mackay growth is the nearest idea (icosahedral shells from near-regular tetrahedra); a direct comparison is open. Not checked:
Goldberg 1978, crystallographic cluster literature (Bergman, Frank-Kasper) in depth.
GAPS (30 Nov, DICTO 'is there empty space between the layers'; scripts/gaps80.py): yes. Over each of the 20 hexagons of the body there is an empty well, open to the outside straight above the hexagon centre (empty to distance 4 along the normal), and partly roofed: of 304 outward rays over one face, 151 pass through empty space and then hit a piece further out (the three groups at the face's corners overhang the hexagon's edges). No sealed cavity found on these rays (not a full connectivity proof). Convex hull 269.094 vs pieces 209.443 (includes outer concavities). Open: the exact shape of the well; whether one piece (heptahedron, Cleo-Icos, or a small tetrahedron) fills it.
X-RAY (30 Nov, DICTO 'x ray or resonant, 3D wave scan'): scripts/xray80.py, figures/xray-80.png: six slices along Resonus planes (parallel to one face) through the well over a hexagon. Seen: below the face, three wedge-shaped slots between the body and the groups, opening to the outside; at the face, the hexagon ringed by the groups with the same three slots; above it a Y-shaped empty channel that narrows to a central triangle (still open at 1.30 above). The well = central triangular shaft + three side slots, all open to the outside.
DODECAHEDRON ANALOGUE (30 Nov, DICTO "try a similar set of operations on a dodecahedron"). Piece: the centre-to-face pentagonal
pyramid of the dodecahedron (12 fill it), each of its 5 base corners cut by a plane parallel to the plane through the centre and
the corner's two neighbours (so each removed corner is a similar copy of t_v = (O, v, v-, v+), scale c_v). Angles (dodecahedron
with vertices (+-1,+-1,+-1) etc.; 60 digits): base edges alpha/2 = 58.28 deg; lateral 120 deg (drops); in t_v the diagonal edge
beta = alpha/2 + pi/4 (PSLQ relation [4,0,-4,-1]), the edges O v+- gamma = 37.76 deg. Lengths s = sqrt5 - 1, diagonal 2, R = sqrt3.
Dehn: D(pyramid) = 5(sqrt5 - 1) (x) alpha/2; D(t_v) = 2 sqrt5 (x) alpha/2 + 2 sqrt3 (x) gamma (the rational-length parts cancel).
Splitting R over a Q-basis containing 1, sqrt5, sqrt3: the rational component of D(cut piece) is -5 (x) alpha/2 whatever the
c_v, and alpha/pi is irrational (classical: the dodecahedron's Dehn invariant is not zero). So this analogue NEVER has Dehn
invariant zero and cannot tile, for any cut sizes (exact, given the one numerically found relation for beta, which is exact:
to verify symbolically). The icosahedron case works because its pieces are tetrahedra, whose corners are similar copies.
Next idea (open): dodecahedron pieces that are tetrahedra (its 60 or 120 tetrahedral pieces) with the same corner cut.
DODECAHEDRON BY TETRAHEDRA (30 Nov, DICTO 'try it now with the tetrahedra'): general fact: ANY tetrahedron with three corners cut at 1/3 (parallel to the opposite faces) has Dehn invariant (1-1)D(T) = 0 and tiles space (affine image of the exact regular tiling; uses the piece and its point reflection, congruent when the piece has a mirror). The dodecahedron's 60 tetrahedra (centre, face centre, face edge) have a mirror (through O, C and the edge midpoint) and are cut at C, v, v' (centre corner kept): 60 congruent space-filling heptahedra assembling round the centre to a pitted dodecahedron-like body (pits at the 12 face centres and 20 vertices). Render figures/dodecahedron-60-heptahedra.png (scripts/render_dodeca.py). The 120 orthoschemes also work (tiling with mirror images). Open: the pits' shapes, sunk groups as for the icosahedron.
DODECAHEDRON PITS FILLED (30 Nov, DICTO 'try filling the pits'; scripts/sink_dodeca.py, FINAL ok): the same rule works: at each outer corner X the pieces containing X, moved out by (2/3)X, fill the pit exactly with their uncut tips. Face-centre pits: 5 pieces, volume 0.150751416 = filled; vertex pits: 6 pieces, 0.180901699 = filled; no overlap with the body, within a group, or between groups at nearby corners. All 32 pits at once: 60 + 60 + 120 = 240 heptahedra (figures/dodecahedron-pits-filled.png; slate = face-centre groups, light grey = vertex groups). Why it is general: removed corners at X are X + (T - X)/3, a 1/3 copy of the star of X; its empty part is the star's tip cone at O moved by (2/3)X (cuts parallel to the faces through O). Likely true for any star-shaped body cut into tetrahedra from a centre: to state and prove. Gaps between groups: smaller than for the icosahedron (to X-ray).
PRIOR ART, dodecahedron + general cut (30 Nov, two web searches). Not found stated: three-corner cut of an arbitrary tetrahedron tiling space; the 60-piece dodecahedron body; pits filled by the body's own pieces. Related, to open before any claim: Wolfram Demonstrations 'Clusters of 60 Polyhedra' and 'Building on an Icosahedron' (60-piece clusters; tetrahedra filling a concave 60-faced polyhedron up to the dodecahedron); Jiao-Torquato arXiv 1107.2300 (truncated tetrahedra, density 207/208; slightly smaller truncation fills space, all four corners); arXiv 2403.04494 (trigonometry of partially truncated tetrahedra, not tilings); Kent Nature 462 (2009) tetrahedra packings; endo-dodecahedron with the dodecahedron (Wikipedia).
OCTAHEDRON (30 Nov, DICTO 'if you truncated the pyramids of an octahedron whether something similar could be achieved'; scripts/octa_pits.py, FINAL ok): the 8 centre-to-face pyramids are tetrahedra; three face corners cut at 1/3 -> 8 congruent space-filling heptahedra. Round the centre they make a TRUNCATED OCTAHEDRON (regular hexagons, edge 1 at octahedron edge 3) with a square-pyramid pit in each of its 6 squares (4 pieces meet at each octahedron vertex). Pits filled exactly by the 4 pieces moved out by (2/3)X (volume 0.235702260 = filled), no overlaps, all 6 at once: 8 + 24 heptahedra (figures/octahedron-pits.png). Link to DICTO's RD hemis -> irregular-hexagon TOs (his remark the same day): here the TO appears directly, pitted. Open: the pitted TO tiles? (TO tiles; pits need partners).
TETRAHEDRON AND CUBE (30 Nov, DICTO 'the tetrahedron and the cube are worth trying too'; scripts/tc_pits.py, FINAL ok). Tetrahedron: 4 centre pyramids, cut -> the tetrahedron body, a truncated tetrahedron, not the Archimedean one (DICTO correction 1 Dec; edge 1 at tetrahedron edge 3) with a triangular pit at each corner (3 pieces); pits filled exactly (0.088388348), 4 + 12 heptahedra. Cube: 24 tetrahedra (centre, face centre, edge), cut -> pits at the 6 face centres (4 pieces, 0.166666667 = filled) and 8 vertices (6 pieces, 0.250000000 = filled); 24 + 24 + 48 heptahedra; no overlaps anywhere. With the octahedron (pitted truncated octahedron), icosahedron (pitted truncated icosahedron) and dodecahedron: all five Platonic solids (D I C T O) give space-filling heptahedra whose pits are filled by the solid's own pieces moved out by (2/3)X. Figure figures/tetrahedron-cube-pits.png.
DICTO 30 Nov (method settled): 'my ideas as executed by you have worked consistently across the board ... if it ain't broke don't fix it; perhaps exploring different ways from Tuesday might bear different fruits.' STANDARD: centre pyramids (split through the face centre where they are not tetrahedra), three outer corners cut at 1/3, pits filled by the pieces moved out by (2/3)X. Variants (diagonal splits etc.) only as Tuesday explorations, labelled as such.
VACUUS DRAFT (30 Nov, DICTO 'initial render of the icosahedra'): scripts/vacuus_pitted.py, figures/vacuus-pitted-ti-draft.png (matplotlib see-through draft). Vacuus per #120 (plates through the centre and each edge): 150 plates = 90 edges of the truncated icosahedron (30 hexagon-hexagon + 60 rim) + 60 pit edges (5 per pit, from the pit tip). 80 outer faces (20 hexagons + 60 pit walls). To redo Tuesday in the house standard (solid faces, crisp edges, no haze), framed larger.
DICTO 30 Nov: 'Every Platonic solid has been translated, by the operation, into a hexagonally faced construction.' Why: each piece's outer face is the triangle opposite the centre, cut at its three corners by 1/3 = a hexagon. Regular hexagons for T, O, I (equilateral faces: truncated tetrahedron, octahedron, icosahedron); IRREGULAR hexagons for C and D (isosceles triangles face centre-edge: 4 per cube face, 5 per dodecahedron face, coplanar) — cf. DICTO's irregular-hexagon TOs.
DICTO 30 Nov (framing for #122 next version): 'this is another way to read Aristotle's the tetrahedron fills space!' Pledge: Aristotle, regular tetrahedra fill space (false; #122 proves it in Lean). Turn: Bradwardine's twenty (the Cleo-Icos), not regular, do not fill either. Prestige: ANY tetrahedron with three corners cut at a third does fill space, and every Platonic solid breaks down into such pieces, its pits refilled by the same pieces. Credit: the regular cut piece, Conway-Torquato 2006.
TWO SHELLS (30 Nov, DICTO 'one more level of shell render of platonic solids'; scripts/layer2.py FINAL ok, render_layer2.py): rule applied to every piece: for each cut corner X of a piece (relative to its centre corner) a copy moved by (2/3)(X - centre); duplicates removed. Counts body + shell 1 + shell 2: D 60+180+360, I 20+60+120, C 24+72+144, T 4+12+24, O 8+24+48 (shell 1 = 3x body, shell 2 = 6x body). NO overlaps anywhere (LP). NOT yet checked: that shell 2 fills shell 1's pits exactly (only non-overlap). Seen: the shells grow along directions (tetrahedron a flat triangular slab, octahedron elongated), not as round shells. Figure figures/two-shells-platonic.png.
THREE SHELLS (30 Nov, DICTO 'They are exactly their core shapes - one more shell/hull please'; layer2.py depth 3 FINAL ok for all five; figures/three-shells-platonic.png). Shells = 1, 3, 6, 10 x body (triangular numbers); totals 1, 4, 10, 20 x body (tetrahedral numbers): D 60/180/360/600, I 20/60/120/200, C 24/72/144/240, T 4/12/24/40, O 8/24/48/80. No overlaps anywhere. DICTO's observation: the clusters keep their core shapes (to check exactly: hull of n shells = core shape scaled). Tetrahedral totals suggest each cluster is a growing scaled copy (volume ~ n^3). OEIS: the shell counts are body x triangular numbers (likely not new); check the exact claim first.
NAME (DICTO 30 Nov): 'These are literally the DICTO Heptahedrons!' (his correction 30 Nov: Heptahedra) — the five pieces (D, I, C, T, O; the I piece is the DICTO Icosahedron Heptahedron, cut from the Cleo-Icos; names 30 Dec).
NAME corrected (DICTO 30 Nov): 'DICTO Heptahedra' (singular DICTO Heptahedron).
LEAN PLAN, PILOT 1 (30 Nov, DICTO "start now in small ways on compute machines"; scripts/lean_pilot_labels.py, FINAL ok).
Method for M1 (the regular DICTO Heptahedron piece tiles R^3): every face of both pieces (H0 and its point reflection HI0)
has normal (+-1,+-1,+-1), and the piece containing a point is a function of the four slab labels floor(f_i/2),
f = (x+y+z, x-y-z, -x+y-z, -x-y+z): 4000 random points, 0 uncovered, 0 in two pieces, 0 label clashes (388 labels).
So in Lean: piece = halfspace intersection with these forms (Challenge, geometric); proof = cover + disjoint interiors via the
integer labels (periodic mod the fcc lattice -> a finite table, decide +kernel). Next (M1 step 2): the label table mod the
lattice and its exact check in Python, then the Lean skeleton in its own new module (ls first, no clobber).
LEAN M1 STEP 2 (30 Nov; scripts/lean_table_exact.py, FINAL ok; integers and fractions only). (A) every face of H0 and HI0 lies
on a plane f_i = even constant; (B) a label cell is non-empty iff a+b+c+d in {-3,-2,-1}; (C) fcc translations shift labels by
(2,0,0,-2), (2,0,-2,0), (2,-2,0,0), so 24 label classes (b,c,d in {0,1}); (D) each of the 24 cells lies in exactly one piece
(12 in H0-copies, 12 in HI0-copies). Hence the tiling: disjoint interiors, closures cover R^3. NEGATIVE CONTROL (all four corners
cut, the uniform truncated tetrahedron): FINAL FAIL as required. This finite table is the Lean certificate: next the Lean
skeleton (new module; Challenge: piece as 7 halfspaces, statement "the copies tile R^3"; Solution: labels + decide +kernel).
LEAN M1 DONE (30 Nov; project the Lean project dicto-heptahedra on the build host, commit 6e64587; mirror lean/Regular.lean).
KEY FACT (found writing it): in u = -x+y+z, v = x-y+z, w = x+y-z the regular DICTO Heptahedron is the cube 0 <= u,v,w <= 4 cut
by u+v+w <= 6: HALF A CUBE CUT THROUGH ITS CENTRE BY THE HEXAGONAL PLANE (3 triangles at the far corners, 3 pentagons, 1 hexagon);
its point reflection is the other half; the fcc lattice becomes 4Z^3. So every DICTO Heptahedron is an affine image of half a
cube (all tetrahedra are affine images of each other). Lean: H0, HI0 as seven half-spaces; HI0_eq_reflect; cover (every point in a
translate of H0 or HI0 by fcc); disjoint (interiors of different pieces disjoint); fcc_u, eq_of_window. Axioms: propext,
Classical.choice, Quot.sound only; no sorry, no native_decide. NEGATIVE CONTROL: H0 with f1 <= 5 instead of 6: cover fails to
compile (errors). Check the half-cube description against the literature before any claim (it may be how Conway-Torquato's
piece is usually seen). Next: M2 affine (any tetrahedron), M3 the five, Palomar entry layout (Challenge/Solution/comparator).
FACES MEETING (30 Nov, DICTO 'could any sides of the five heptahedra meet with each other'; scripts/face_match.py): all five solids at edge 3: 17 distinct face shapes; only ONE shared between different pieces: the regular hexagon of side 1 (outer face) of the T, O and I heptahedra. So T, O, I pieces can meet hexagon to hexagon (cf. the cantic cubic honeycomb of truncated tetrahedra, truncated octahedra and cuboctahedra). With each solid scaled freely, more matches may exist (similar faces): open. Whether mixed assemblies tile: open (dihedral angles to check).
MIXED T + O (30 Nov, DICTO 'investigate immediately and cheaply'; argument, no compute). Take the classical tetrahedral-
octahedral honeycomb (edge 3); cut every cell into its centre pyramids (4 per tetrahedron = T-pyramids, 8 per octahedron =
O-pyramids); cut each pyramid's three outer corners at 1/3. Every point lies in one pyramid, and there either in its DICTO
Heptahedron or in one corner; the corners at a honeycomb vertex X together are X + (star(X) - X)/3, a one-third copy of the
union of the pyramids containing X (24 T- and 24 O-pyramids: a cuboctahedron of edge 1 dented by the scaled pyramids missing X).
So: a TILING of space by T-heptahedra, O-heptahedra and these scaled stars, in which T and O heptahedra meet hexagon to hexagon
(the tetrahedron and octahedron sharing a face: both pyramids on it have that face cut at its corners as outer face). Exact by
construction. Angles agree: half tetrahedral + half octahedral dihedral = 90 deg (70.53 + 109.47 = 180). I-heptahedra: no
honeycomb of icosahedra, and their angle (half of arccos(-sqrt5/3)) is independent of pi and the T/O angles, so at any edge
the I angles must pair among I pieces (base + cut = 180 deg); mixed I tilings not excluded, none constructed. Open: replace the
scaled stars by heptahedra (pit filling as in the shells) to get T + O heptahedra only.
REVERSE BRIDGE (30 Nov, DICTO 'break down golden Penrose or other aperiodic tiles into heptahedra to make the bridge go the other
way'; argument from the Lean M1 coordinates, exact). In u, v, w the regular DICTO Heptahedron is half the cube [0,4]^3 cut by
u+v+w <= 6, and it is also the corner tetrahedron u, v, w >= 0, u+v+w <= 6 (legs 6) with its three far corners cut at 1/3. Every
parallelepiped is an affine image of the cube, so EVERY parallelepiped, cut through its centre by the plane parallel to the three
vertices next to a corner, splits into two congruent halves (point reflection), each a tetrahedron (that corner's three edges
extended to 1.5 times) with three corners cut at 1/3: a DICTO-type heptahedron. Applied to the two golden rhombohedra
(Ammann-Kramer-Neri 3D Penrose tiling, cut along their three-fold axis): every 3D Penrose tiling becomes a tiling by two
heptahedron shapes (half prolate, half oblate). Honest scope: aperiodicity needs the matching rules (the half-pieces alone can
also tile periodically, as every such heptahedron does). To render and to check the literature (rhombohedra cut by central
hexagonal planes).
GOLDEN RHOMBOHEDRA RENDER (30 Nov; scripts/render_golden.py FINAL ok: prolate (cos +1/sqrt5) and oblate (cos -1/sqrt5), each half 10 vertices, equal half volumes; figures/golden-rhombohedra-halves.png). First render; Tuesday: add the whole rhombohedron as glass and a patch of 3D Penrose tiling cut into halves.
HEPTAHEDRA TILING APERIODICALLY (30 Nov, DICTO "so we have heptahedra that can tile aperiodically, not make aperiodic tiles periodic
again"). scripts/penrose_hepta.py (FINAL ok): an icosahedral (3D Penrose, Ammann-Kramer-Neri) tiling by cut-and-project from
Z^6 (de Bruijn / Kramer-Neri dual method; generic offset); 643 prolate + 398 oblate golden rhombohedra (ratio 1.616, near phi);
each cut through its centre into two congruent heptahedra (3 triangles, 3 pentagons, 1 hexagon); no overlaps (LP) and a ball of
radius 4 covered exactly once (1559/1559 sample points). So two heptahedron shapes (half-prolate, half-oblate) tile space
NON-PERIODICALLY (the tiling has icosahedral order, no translation symmetry). Honest scope: forcing aperiodicity (every tiling by
these pieces non-periodic) needs matching rules, as for the rhombohedra themselves; each piece alone can also tile periodically.
Figures: golden-heptahedra.png (each piece in its rhombohedron and in its tetrahedron), penrose-heptahedra.png (243 pieces).
Credit: the icosahedral tiling and its rhombohedra (Ammann; Kramer-Neri 1984; Levine-Steinhardt; de Bruijn's method).
APERIODIC MONOTILE QUESTION (30 Nov, DICTO "wondering whether there is the possibility of the monotile that can tile space
aperiodically hiding in here"). IMPOSSIBLE (proved, exact scope): no unmodified three-corner-cut tetrahedron is an aperiodic
monotile: each is a half parallelepiped (Goldberg's 7-XVI) and tiles periodically (Lean M1 + affine map). POSSIBLE / OPEN: a keyed or decorated heptahedron
forcing ICOSAHEDRAL order. Blocker: matching rules for the two-piece set first (half-prolate, half-oblate; Ammann-type decorations
carried to the halves), then whether one keyed piece can play both roles. Prior art (one web search, 30 Nov): 3D strongly aperiodic
monotile claimed Sept 2026, "Chair44" (Tsiokos, arXiv 2609.19214: a seven-cube chair with square-pyramid features, tilings with
finite symmetry groups), matching rules follow-up arXiv 2609.23783; weakly aperiodic: Schmitt-Conway-Danzer biprism (screw axis),
3D Socolar-Taylor. Not checked by us; an icosahedral-order monotile would be a different kind (theirs is cubic-based). AIM 3 (one piece).
DICTO 30 Nov: 'a stretched chair for stretched cubes' (affine image of Chair44 built from rhombohedra). Obstruction found: a stretch keeps a tiling a tiling, but turns rotated copies into NON-congruent shapes (rotations do not commute with a stretch); only translations and point reflections (-I) survive. Our heptahedron tilings use only those, so they stretch; Chair44 tilings use rotations, so a stretched Chair44 is not a monotile. Open variant: a chair-like keyed cluster whose forcing uses only translations and point reflections (then it would stretch to golden shape).
NARROW TARGET (DICTO 30 Nov 'let's try it as scope is narrow'): a keyed piece T whose tilings use only translates of T and of -T (point reflection), all non-periodic. Assessment: = a translational tiling by the pair {T, -T}; the single-tile translational case is the periodic tiling conjecture (true in the plane: Bhattacharya; false in some high dimension: Greenfeld-Tao; open in 3D as far as I know — TO VERIFY). So the target is a famous open problem, not a quick search. Lever we have: our pieces are already of exactly this kind (translations + point reflections), with a clean label/cell structure (Lean M1). First narrow test: decorate the half-cube on the cube grid (keys on its faces) and search exhaustively for keyings that admit tilings but no periodic one in small periods (SAT, token-free on the build host).
KEYED SEARCH STOPPED (DICTO 30 Nov: 'haven't got much confidence in these computing muscle power projects, as they are only as good as set up'). Pilot showed the weakness: with an 8^3 box, 3 of 6 random keyings 'flagged' — flags were artefacts of a weak set-up (small box, axis tori only), not candidates. No claim made. The target stays an open problem (periodic tiling conjecture, 3D, with point reflection); any return needs a proof idea first, not a search.
LEAN M2a (30 Nov, DICTO 'can we prove the patch split in Lean?'; lean/Halves.lean, build-host commit ef416be): for any corner o and edges a, b, c (any real vector space): par_eq_union (the parallelepiped = half1 ∪ half2, cut s+t+r = 3/2), half1 stated as the tetrahedron o, o+3/2 a, o+3/2 b, o+3/2 c with its three far corners cut at 1/3; half2_eq_refl (half2 = point reflection of half1 through the centre); halves_disjoint (independent edges: no point strictly on both sides). Standard axioms only. NEGATIVE CONTROL: cut moved to s+t+r <= 1: par_eq_union fails (errors). Scope: the existence of the 3D Penrose tiling itself is not formalised (taken as given); with it, every Penrose tiling refines to a tiling by two heptahedra.
PRIOR ART, PENROSE IN LEAN (30 Nov, two web searches). No formalisation of Penrose tilings (2D or 3D), cut-and-project, or de
Bruijn's grid method found in Lean, Isabelle or Coq. Active related Lean work (credit, coordinate before overlapping): Joseph Myers,
AperiodicMonotilesLean (staging repo for the hat/spectre papers; Jan 2026 Zulip: definitions and API proposed for Mathlib,
Mathlib.Combinatorics.Tiling); Dec 2025 Zulip: Delone sets and early aperiodic order theory being formalised for Mathlib (a first
PR open, ~3000 lines of tiling code unsubmitted); an equilateral-triangle tiling paper formalised in Lean 4 (arXiv 1812.07014).
Our niche: 3D (and 4D) polyhedral tilings with exact proofs (DICTO Heptahedra M1, M2a; Dehn Canon; 600-cell work). Not verified
beyond search; to check Mathlib's tiling definitions before writing our own (reuse, do not duplicate). Community rule stands: no
AI-drafted text to Lean community venues.
HULLS, TWO PIECES (30 Nov, DICTO "start with hulls idea"; scripts/hulls_pairs.py FINAL ok). Each DICTO Heptahedron is exactly half
of the parallelepiped on (2/3)(X_i - O) (Lean M2a), so piece + point reflection = a parallelepiped hull (space-filling). The hulls:
  O: a CUBE (edges equal, 90 deg): the octahedron's DICTO Heptahedron is half a cube.
  I: the PROLATE GOLDEN RHOMBOHEDRON (equal edges, 63.435 deg = arccos(1/sqrt5); exact: centre-to-vertex vectors of an icosahedron
     face): THE DICTO ICOSAHEDRON HEPTAHEDRON (I PIECE) IS HALF OF THE 3D PENROSE PROLATE TILE. The gold pieces of penrose-heptahedra.png are
     I pieces (edge of the rhombohedron = (2/3) R of the icosahedron).
  T: the rhombohedron with 109.471 deg (the body-centred-cubic primitive cell).
  C: parallelepiped, edges 1, sqrt3, sqrt3 (cube edge 3 units scaled), angles 54.74, 54.74, 70.53 deg.
  D: parallelepiped, edges 1.3764, 1.7321, 1.7321, angles 37.38, 37.38, 41.81 deg.
The oblate golden half (116.565 deg) = the same cut of the tetrahedron on the centre and three icosahedron vertices pairwise
non-adjacent (a face of the great icosahedron): a second icosahedral piece, partner of the I piece.
BIGGER HULLS (30 Nov, DICTO "head on up the ranks of the bigger hulls"; scripts/zono_hulls.py FINAL ok, render_zono.py,
figures/zonohedral-hulls.png). A zonohedron is tiled by parallelepipeds (one per triple of its vectors, standard fine zonotopal
tiling); each parallelepiped = two heptahedra (Lean M2a). Exact (volume equal to the zonohedron's, no overlaps by LP):
  Kepler's rhombic dodecahedron (space-filler) = 4 rhombohedra of 109.47 deg (the T piece's pair hull) = 8 T pieces;
  Bilinski's golden rhombic dodecahedron (space-filler) = 2 prolate + 2 oblate golden rhombohedra = 4 I pieces
    + 4 oblate golden halves;
  rhombic triacontahedron = 10 + 10 = 20 I pieces + 20 oblate golden halves.
Ranks so far: 2 pieces (parallelepiped: cube from O, prolate golden from I, 109.47 rhombohedron from T); 8 pieces (Kepler and
Bilinski dodecahedra, both space-fillers); 40 pieces (triacontahedron). Next ranks: rhombic icosahedron (5+5), Kepler-RD clusters
into the truncated octahedron?, the 3D Penrose 'ranks' by inflation. Credit: the classical dissections of these zonohedra into
rhombohedra (Kepler; Bilinski 1960; Coxeter).
RANK 20 (30 Nov): rhombic icosahedron = 5 prolate + 5 oblate golden rhombohedra = 10 I pieces + 10 oblate golden halves (exact, zono_hulls.py). Golden zonohedra on n of the 6 five-fold axes: 2 C(n,3) heptahedra = 2, 8, 20, 40 for n = 3..6 (2 x the tetrahedral numbers 1, 4, 10, 20, the same numbers as the shell totals). The triacontahedron (n = 6) is the largest golden zonohedron; beyond it the ranks need repeated directions or the Penrose inflation.
CORRECTION (30 Nov; scripts/pit_or_bump.py). The tetrahedron and octahedron bodies are NOT pitted: the inner tip of each corner
region lies exactly on the flat face, and each body is convex: 4 T pieces = the tetrahedron body, a TRUNCATED TETRAHEDRON, not the Archimedean one (DICTO correction 1 Dec) (volume
2.828427 = hull), 8 O pieces = the TRUNCATED OCTAHEDRON (11.313708 = hull). Earlier lines here calling them "pitted" and
"square-pyramid pits" are wrong; for T and O the moved groups sit as caps on the flat triangles/squares (the cover checks stand as
cover statements). Pitted (tip inside the hull): icosahedron, dodecahedron, cube bodies. Captions of octahedron-pits.png and
tetrahedron-cube-pits.png corrected and re-rendered.
LEAD (another AI's answer pasted by DICTO, unverified): the cube cut through its centre perpendicular to a main diagonal (regular
hexagon section) into two halves, eight of which assemble into a truncated octahedron, is classical (H. Steinhaus, Mathematical
Snapshots; Matematicas Visuales page). Consistent with the line above (O-heptahedron = half cube). Credit at point of use after
checking the edition/page. Same answer: icosahedron-golden rhombohedra dissections studied by Hafner, Kabai, Coxeter (to check for
the I piece = half prolate rhombohedron statement).
DICTO 30 Nov (framing for the paper): 'I think it's natural that we find classical figures within our overall structure... this is how a higher law settles local issues.' Classical figures (Steinhaus half-cube/TO, Kepler and Bilinski dodecahedra, triacontahedron, regular heptahedron (Conway and Torquato, 2006), Ammann rhombohedra) appear as instances of the one law (three corners at 1/3); AIM 2 (geometry gives laws).
DICTO 30 Nov: 'this is like the splash-bowl pattern I ask you to look for to uncover larger laws in operation' (his Splash Rules idea, open-work 2026-10-27: pictures of computed values hide simple rules, halves, thirds). Here the simple numbers that surfaced: the third (cut fraction, forced by Dehn: 1 - sum c = 0), 2/3 (the outward move), 1, 3, 6, 10 (shells) and 1, 4, 10, 20 (totals), 2 C(n,3) (golden zonohedra), phi (Penrose ratio 1.616), depth 0 for T and O vs R/(3 sqrt5) for I. Link to studies/2026-10-27-splash-rules.
VACUUS -> RESONUS LAW (30 Nov, DICTO 'renders of larger structures as Vacuus, and even perhaps Resonus'; scripts/resonus_vacuus.py FINAL ok, exact plane sets): for all five, the body's Resonus = the solid's Resonus + ALL the solid's Vacuus planes: D 6+15=21, I 10+15=25, C 3+6=9, T 4+6=10, O 4+3=7. Reason: each corner is cut parallel to the opposite face of its centre tetrahedron, a plane through the centre and an edge (a Vacuus plate). Every shell keeps the core's face directions (shells_deep.py), so all the larger structures have this Resonus. Figure resonus-from-vacuus.png (Sphericus great circles: grey = solid Resonus, black dashed = Vacuus become Resonus).
COLOUR CONVENTION (DICTO 30 Nov 'depict the different heptahedra in their element colours'): from now on each DICTO Heptahedron in its solid's element colour (DICTO square): D violet (138,92,196), I blue (58,112,205), C green (72,142,72), T red (205,62,40), O yellow (232,200,82); other pieces (oblate halves, abstract planes) in neutral greys. First figure: five-dicto-heptahedra.png (scripts/render_five.py). Earlier gold/slate figures to be recoloured at the paper.
STACKINGS QUESTION (30 Nov, DICTO "do they form the diamond and pyrochlore networks of every stacking"; scripts/layer_plane.py).
Cubic case: yes, classically (quarter-cubic honeycomb: truncated-tetrahedron centres on the diamond network, the small tetrahedra
corner-sharing = pyrochlore; credit to that honeycomb). Free planes in the regular heptahedron tiling (random exact points):
the hexagon planes x+y+z = 2 mod 4 are NOT free (about 1/4 of each crossed by pieces); the cube-face planes of the u, v, w grid,
x-y-z = 0 mod 4 and likewise -x+y-z, -x-y+z, ARE free (0/4000 crossed): three {111}-type families along which the tiling splits.
Above a free plane the half-tiling can be turned or shifted and still tiles (pieces need not meet face to face), so the piece
tiles space in infinitely many ways, layer by layer. OPEN: whether the turns that make the c/h stacking letters carry the
diamond -> stacking network and pyrochlore -> its stacked versions (#102). Next test: one hcp-type turn, then the networks.
SEVEN SHELLS (30 Nov, job hepta-shells7, shells_deep.py): T, O, C, I to shell 7: every shell n = (n+1)(n+2)/2 x body exactly (I: 60, 120, 200, 300, 420, 560, 720), overlaps 0 (largest 3e-14, rounding), every hull has the core's face directions; D running. Totals after n shells = body x C(n+3,3) (tetrahedral numbers): I 700 at 4, 2400 at 7. Supports an unbounded growth (not a proof; proof = the shell lemma, Tuesday). Render figures/shells-4-7.png (element colours, alternate shells lighter).
DICTO 30 Nov: the shell renders 'look just like my sculptures made of bottle caps'; 'the way I construct with caps this way would be inside surface out so the zip ties in the hexagon positions can be as tight as possible without distorting caps' — the same order as the shell growth (core, then shells outward), ties at the hexagons.
DICTO 30 Nov: 'I would construct these as shells, not solid' — sculpture = a single shell of the growth, hollow inside.
SINGLE SHELL (30 Nov, for the site; scripts/render_single_shell.py, figures/single-shell.png): the icosahedron family's shell 3 alone (200 pieces), whole and cut open. CORRECTION: a single shell is NOT closed: it has small triangular windows right through it (the gaps x-rayed earlier); only the next shell covers them. Said wrongly in chat on 30 Nov ('each shell is a complete closed layer').
D to shell 7 (job FINAL ok): 180, 360, 600, 900, 1260, 1680, 2160 = (n+1)(n+2)/2 x 60, no overlaps, hulls keep the core's directions; all five solids hold to 7 shells. Render figures/shells-4-dodecahedron.png (1260 pieces).
DODECAHEDRON HULL -> AEQUI PILOT (30 Nov, DICTO "start a pilot for the dodecahedron: a suitable Aequus or Goldberg to match one of
its hulls and gaps"; scripts/dodeca_match_pilot.py, dodeca_hull_planes.py). The hull of the dodecahedron cluster (0..3 shells) has
32 faces: 12 facing the dodecahedron's faces + 20 facing its vertices = the face directions of C60 (Goldberg GP(1,1)). 14 Aequi
have 32 faces, among them Kuo #90 (the C60 <-> Kuo #90 hollow-straw pair, proved exact for the canonical C60). CORRECTION: the
hulls are not exact scaled copies (depth ratio 0.868 at 0 shells, 0.818 at 3); only the face directions are kept.
PLUGS (DICTO "we need plugs in the hull holes for the straws to attach to"; scripts/plugs.py FINAL ok): the hull lies inside the
dodecahedron = body + all cut corners, so plug at corner X = the corners cut at X, trimmed by the hull. 32 plugs (one per pit and
per hull face): 12 face-centre plugs of volume 0.150751 (the whole corner union, inside the hull) and 20 vertex plugs of 0.149071
(trimmed); body + plugs = hull exactly (43.416408 + 4.790441 = 48.206849), no overlap. Body + plugs = a solid with a flat face
under every hull face, for the straws. hs_general.py / hs_exact.py: CORE=FILE:<planes.json> option added (existing names unchanged).
DICTO 30 Nov: plugs 'could cap an adjacent face too' — option: extend each plug into a thin cap over its whole hull face (the 12 face-direction hull faces are mostly the pieces' flat hexagons with the pit at the centre), so each straw starts from one complete face. Decide after the hull -> Kuo #90 pilot (job hsx-dodeca-hull).
EXCHANGE RENDER (30 Nov, DICTO 'can we have a render of the exchange'; scripts/render_exchange.py, figures/exchange-dodeca-hull-kuo90.png): hull (12 decagons + 20 triangles) -> Kuo #90 (12 pentagons + 20 hexagons) at lam 0, 0.4, 0.7167 (first frame after the 24 simultaneous swaps at 0.7097), 1; faces coloured as on the app. With the corner-lifetime fix the exact check passes (A)-(D), 24 swaps (job hsx-dodeca-hull2; control C60 -> Kuo #90 still FINAL ok); open issue: simultaneous events. Render note: page-data vertices are rounded to 6 decimals, so faces must be snapped back onto their planes before drawing (else the renderer splits them).
ICOSAHEDRON HULL (30 Nov, DICTO 'next icosahedron please', 'maybe a Goldberg instead'): the hull of the icosahedron DICTO-Heptahedra body (0 shells) = the Archimedean truncated icosahedron = the canonical C60 (Goldberg GP(1,1)): its hollow-straw shell into Kuo #90 equals the canonical C60's to 12 digits (4.546754987910). So the icosahedron heptahedra build the Goldberg C60 exactly; hull -> C60 needs no exchange. Hull -> Kuo #90: exact FINAL ok (job hsx-icos-hull: (A)-(D), 6 swaps = the 6 needed). Render figures/exchange-icos-hull-kuo90.png (render_exchange2.py).
Exchange render redone (DICTO 'render no good, three identical C60s and a Kuo'): stages at lam 0, 1/3, 2/3, 1, each scaled to the same size so the change of shape shows, not the growth.
ICOSAHEDRAL HULL -> Kuo #90 (30 Nov, DICTO 'we want an icosahedral hull to start ... the icosahedral hull has different heights/depths to resolve'; job hsx-icos-hull3): core = hull of the icosahedron cluster at 3 shells (icosahedral: 20 large hexagon-direction faces, 12 small deep pentagons, depth ratio 0.847). EXACT FINAL ok: (A)-(D), 6 swaps = the 6 needed, all late at lam = 0.972219835792 (C60 swaps at 0.1514): the straws even out the depths over almost the whole growth, then swap. Straws 4.760705 vs shell 4.760721. Render figures/exchange-icos3-hull-kuo90.png (stages 0, 0.5, 0.9667, 1, equal size). The 0-shell icosahedral hull = C60 = the 28 Nov result (no new content).
HEPTAHEDRA NETWORK OF A STACKING (30 Nov, DICTO "where do the heptahedra fit in with Dictonic bonds, hexagonality, network walks"
+ "Fibonacci too?"; scripts/hepta_network_walks.py FINAL ok, N = 5 layers torus, walks to length 10). Every close-packed stacking =
tetrahedra + octahedra; their face pyramids (= T and O DICTO Heptahedra before the cut) joined across shared faces form a 4-REGULAR
network (verified exactly 4 for ABC, AB, ABCB and a 14-layer Fibonacci stretch ABACBCACBABCAC). NO Loop Equality here: walk counts
depend on the stacking: non-backtracking closed walks differ from length 5 (base pyramids) / 7 (side), closed walks from 8 / 10,
for AB, ABCB and Fibonacci against ABC. Contrast: the diamond-type network of #102 is stacking-blind to loops up to length 16 and
first sees the c/h letters at 18 (Theorem 5(b), now Lean-proved). The heptahedra network reads hexagonality at length 5: likely the
face-sharing tetrahedra pairs of h layers (never in c). LEAD: a short-range law of the form of Theorem 5(b) (counts = cubic value
minus terms in local c/h letters) for this network; to test by tabulating the counts against the local letters. Earlier model run
discarded (octahedra built with too many faces: degrees 9/10 -> fixed to the true 8 faces).
CATALAN 7 (30 Nov, DICTO 'apply the heptahedron logic to Archimedean and Catalan', 'start now cheaply', 'renders as we go'; scripts/catalan7.py FINAL ok, render_catalan7.py, figures/catalan7-bodies.png): the 7 triangle-faced Catalans (polars of the truncated tetrahedron, truncated octahedron, truncated cube, truncated cuboctahedron, truncated icosahedron, truncated dodecahedron, truncated icosidodecahedron; Archimedean vertex sets checked: counts and uniform edges): each built from ONE heptahedron (12, 24, 24, 48, 60, 60, 120 pieces); all bodies pitted; every pit filled exactly by the pieces moved out by (2/3)X, no overlap; hull faces 32, 62, 62, 134, 152, 152, 332.
ARCHIMEDEAN (30 Nov; scripts/archimedean11.py, render_arch.py): pyramids split through face centres; first six: truncated tetrahedron 36 heptahedra of 2 shapes, truncated octahedron 72/2, truncated cube 72/2, truncated cuboctahedron 144/3, truncated icosahedron 180/2, truncated dodecahedron 180/2; all bodies pitted; every pit filled exactly (FINAL lines True); hull faces 32, 38, 62, 74, 92, 152. Render figures/archimedean6-bodies.png. Remaining five running (job arch5).
ARCHIMEDEAN, remaining five (job arch5 FINAL ok): cuboctahedron 48 heptahedra of 2 shapes, icosidodecahedron 120/2, rhombicuboctahedron 96/2 (both square orbits give the same piece), rhombicosidodecahedron 240/3, truncated icosidodecahedron 360/3; all pitted, all pits filled exactly; hull faces 38, 92, 98, 242, 182. RULE (all 11 non-snub): heptahedron shapes = kinds of face. Each shape tiles space alone (three-corner-cut tetrahedron; the (O, C, v, v') pieces are mirror-symmetric, congruent copies only); mixed tilings: shells job shells-ac running. Render figures/archimedean5-bodies.png. Snubs (chiral) not yet done.
PIECE TABLE (30 Nov, DICTO 'are any of the heptahedra shared across shapes or groups? ... a table of the pieces'; scripts/piece_table.py, piece_table_pdf.py; data/piece_table.json; reading folder DICTO-HEPTAHEDRA-PIECE-TABLE.pdf): 37 (solid, face kind) rows over Platonic (5), Catalan (7 triangle-faced), Archimedean (11 non-snub); 36 DISTINCT pieces up to scale (mirror images counted as one); ONE shared: the octahedron piece = the cuboctahedron square-face piece (the half cube). The rhombicuboctahedron's two square orbits give one piece (72 in its body).
PIECE TABLE v2 (30 Nov, DICTO 'so we have a table of how many possibly new heptahedra'): + the 3D Penrose halves (prolate, oblate) + the regular-tetrahedron piece; status column. 38 distinct pieces up to scale; shared: octahedron = cuboctahedron square (the half cube, known: Steinhaus) and icosahedron (I piece) = Penrose prolate half; known: the regular heptahedron (Conway and Torquato, 2006) and the half cube; POSSIBLY NEW (not found stated): 36 of 38. Credit checks still open (Goldberg 1978, Wolfram demos).
Status wording (DICTO 'they all appear to be new in the specific context'): all 38 new in this role; two SHAPES known and credited (regular piece, Conway-Torquato; half cube, Steinhaus).
18-SOLID SHELLS (job shells-ac FINAL ok): 7 Catalan + 11 Archimedean to 3 shells: counts (d+1)(d+2)/2 x body exactly, no overlaps, mixed-shape Archimedean shells included.
CORRECTIONS FROM THE REFEREE PANEL (1 Dec; verified on the build host). (1) The TETRAHEDRON body is NOT the Archimedean truncated
tetrahedron: volume 2.828427 (= its hull) vs 2.710576; hull 16 vertices; the inner tips 2X/3 are hull vertices: low triangular
BUMPS (height R/9) on the triangles; a convex "triakis truncated tetrahedron" (referee: possibly the Voronoi cell of diamond; to
check). Cause: pit_or_bump.py counted a tip ON the hull as flat, but a bump tip is a hull vertex. The 30 Nov "CORRECTION" line was
right for O (flat, exact truncated octahedron, 11.313708) and WRONG for T. Catalan/Archimedean classifications (all "pit", tip
strictly inside) unaffected. (2) The octahedron piece and the cuboctahedron square-face piece are the SAME tetrahedron with a
DIFFERENT corner kept (right angles at the cut corner F, not at O): different heptahedra. piece_table.py's key ignored the kept
corner. Corrected: 39 distinct pieces, ONE shared (I piece = Penrose prolate half).

## 1 Dec: tetrahedron body = diamond Voronoi cell; fill percentages

- Referee lead checked (`scripts/diamond_vor.py`): the tetrahedron body (four cut face pyramids) has the same face counts (12 triangles,
  4 hexagons), vertex radii (12 at 0.957427 R, 4 at R) and volume/R^3 (1.539601) as the Voronoi cell of diamond, the triakis truncated
  tetrahedron (a known space-filler). Invariant match, numerical; credit needed in #126.
- DICTO: "how much space do these fill in their hull forms" (`scripts/fill_pct.py`, numerical). Every body is 8/9 of its solid (each
  corner cut removes 1/27 of a piece). Body / convex hull: D 90.063%, I 94.706%, C 93.506% (= 72/77 exactly), T 100%, O 100%;
  Catalan 89.897-94.953%; Archimedean 88.969-91.139%. Full list in the script output.
- DICTO: "the 3-shell hulls too" (`scripts/fill_shells.py [DMAX names...]`, numerical). Build = body + shells 1..d (1+3+6+10 = 20 bodies at
  d = 3). Fill of the convex hull at d = 0, 1, 2, 3: all 23 solids fall together, d1 76.8-78.7%, d2 70.0-70.6%, d3 65.85-66.12% (T and O
  identical at every depth). Deeper (T, C, D): d7 58.62-58.66%. Trend towards about one half: the pieces grow as the tetrahedral numbers
  (d+1)(d+2)(d+3)/6 bodies, the hull roughly as the solid scaled by 1 + 2d/3, ratio (1/6)(8/9)/(8/27) = 1/2. Heuristic, not proved;
  the missing half is the triangular windows between shells.
- DICTO: "can we try filling in the spaces as they are built? can it be done with the same pieces?" and "if these windows alone were
  filled how much is left inside the hulls?" (`scripts/fill_windows.py SOLID D [inv] [order]`; voxel pilot, grid 1/8 unit, jittered;
  numerical). Candidates = the body's own pieces in their own orientations (T: also turned through the centre, -T, a rotated copy, as
  the two cell kinds of diamond), moved by the module of growth steps 2/3 (X - O); greedy from the centre, no overlap allowed.
  Bodies added to fill the windows, and hull share left uncovered (all of it at the hull edge unless noted):
    T (with -T): d1 +1 (2.53% left), d2 +4 (2.12%), d3 +10 (1.70%), d4 +20 (1.40%); without -T nothing fits (d2: 0 pieces).
    O: d1 +1 (2.31%), d2 +4 (1.93%), d3 +10 (1.55%), d4 +20 (1.27%).
    C: d1 +1 (3.79%), d2 +4 (2.54%), d3 +8 only (8.20%; 2.35% of the hull scaled by 0.8 stays open; three placing orders give the
       same result, so no allowed candidate fits those holes).
  Pattern (T, O; C to d2): windows take Te(d) = 1, 4, 10, 20 bodies; build + windows = 5, 14, 30, 55 bodies, the square pyramidal
  numbers: filled shell d holds (d+1)^2 bodies = triangular (d+1)(d+2)/2 grown + triangular d(d+1)/2 in the windows. Not proved.
  Open: C at d3 (a wider candidate set: other rotations of the piece?); D and I (growth module has rank 6: needs a bounded search).
- DICTO: "try the dodecahedron and icosahedron windows too" (`scripts/fill_windows_any.py SOLID D RES combo`; grid (2 RES)^3, voxel test
  plus an LP overlap check of every placed piece; numerical). Growth steps of D and I span a rank-6 module, so candidates come from a
  bounded search around placed pieces. One growth step alone places nothing (D, I at d1: 0 pieces). With the sums of a piece's own
  three steps allowed (these reach its Proposition 3 partner, the piece turned, which with it makes the rhombohedron) both fill:
    I: d1 +1 body (nothing open inside 0.8 of the hull), d2 +4, d3 +10 (0.005% open inside 0.9);
    D: d1 +1, d2 +4 (0.07% open inside 0.9). Control: O d2 +4 again, same as the lattice pilot. No overlaps, no LP rejections.
  So D, I follow the same 1, 4, 10 pattern as T and O (square pyramidal totals). C at d3 still open: this coarse grid reads the cube
  build 3.5% high (faces on grid planes), so its d3 result (+4) is not reliable; the lattice pilot gave +8 with holes.
- DICTO: "fix the cube at 3 shells". The stall was a fault of the pilot, not the geometry: the voxel box was the hull + 2 units, so
  candidates poking slightly past it were rejected as off-grid before being tested. Found with an ILP version (`scripts/fill_cube_ilp.py`:
  all candidates chosen together, exact LP overlap cuts; with pieces allowed past the hull exactly 240 chosen pieces = 10 bodies have
  their centroid inside). Box widened (hull + 5 units) in `fill_windows.py` (same guard in `fill_windows_any.py`); greedy rerun:
  C d3 +10 bodies, 98.119% of the hull covered, nothing open inside 0.9. So all five Platonic solids follow 1, 4, 10 (D to d2).
- Renders of the filled shells (`scripts/render_filled.py`, figures/filled-shells-*.png; D at d2, others d3): build | build + window
  pieces (grey) | cut-away (far half). CORRECTION to the fill percentages above: the window pieces fill the windows but their kept
  corners stick out past the build hull (by 1/9 of its inradius for I, C, T, O; 14.3% for D). The ~98% figures were coverage of the OLD
  build hull. The filled build fills its OWN convex hull: D 71.75% (d2), I 81.95%, C 77.36%, T 84.11%, O 84.11% (d3). Numerical.
- DICTO: "do the spikes interfere with the next layer or do they fill around" (`scripts/spikes_next.py`, exact-in-floats LP overlap).
  Window pieces of shell d against the new pieces of shell d+1: no clash for any of the five (T, O, C, I: d2 -> d3; D: d1 -> d2;
  deepest overlap <= 3e-9, i.e. touching only). Every window piece of d is again a window piece at d+1 (16/16 T, 32/32 O, 96/96 C,
  80/80 I, 60/60 D): the spikes fit around the next shell, and the fill only adds, never moves. So window filling can run shell by
  shell as the build grows.
- 18 Catalan/Archimedean window fills + renders: compute job fill18. Pilot: triakis tetrahedron needs the turned pieces
  (-T; the solid is not centrally symmetric), then d2 +4 bodies, nothing open inside 0.8.
- 1 Dec: EXACT (scripts/exact_pits.py, Q(sqrt5), separating planes verified exactly): pits and shells to 3, all five Platonic solids, 0 overlapping pairs (D: 68910 near pairs at d3), counts exact; control (move 1/2) fails with 48 overlapping pairs.
- 1 Dec (Fable review item 2): the golden-rhombohedron halves were cut at a fixed corner, often off the three-fold axis (Penrose patch: 395 prolate and 361 oblate off-axis), giving four shapes. Fixed (scripts/axis_corner.py; penrose_hepta.py, zono_hulls.py): every tile cut at its three-fold corner; now exactly two shapes everywhere (keys = Cleo-Icos and oblate half of the piece table); Penrose: 638 pieces near the centre, no overlaps, 1559 sample points covered once; zonohedra: 2 shapes each, volumes exact, no overlaps. Figures re-rendered (Cleo-Icos in the icosahedron blue).
- 1 Dec (Fable review): Conjectures 8.3-8.5 proved by the cone argument (now Theorem 7 of #126). Lean: Corollary.lean (Corollary 2: cutTet_eq_half1, corollary2_cover, disjoint11/12/22; negative control cut 3/5) and Shells.lean (half1/half2_shift_cone, window_cover; negative control bound d+2); standard axioms; Lean repo commits ad7af51 and the Shells commit.
- 1 Dec: job fill18 stopped on DICTO's word (Theorem 7 proves the window filling for every solid). Done before the stop: 12 of 18 Catalan/Archimedean solids at d2, all +4 bodies, nothing open inside 0.8 of the hull; renders for those in fr_*.png on the compute host.
- 1 Dec: #126 v1 published (10.5281/zenodo.24698638). Lean: Tiling.lean (corollary2 assembled: cover + disjoint topological interiors; interior points satisfy the strict inequalities). Palomar entry: github.com/DICTOR-Master/dicto-heptahedra-lean, main 1e74124 (7 compared theorems: par_eq_union, half2_eq_refl, cutTet_eq_half1, half1/half2_shift_cone, window_cover, corollary2); preflight in a clean copy FINAL ok (clean build, source rules, standard axioms, comparator with three kernels 'Your solution is okay!'; negative control Challenge cut 3/5 rejected 'Const does not match ... cutTet'). Lesson: symlinked .lake/packages break the sandboxed comparator ('already exists'); use real (hard-linked) package copies.
- 1 Dec: DICTO submitted the entry (1e74124) to Palomar; report awaited.
- 1 Dec: SNUBS (DICTO "why aren't snub Archimedean solids included ... add the snubs"; scripts/snubs.py, render_snubs.py). Vertices as
  the orbit of one point under O / I with all edges equal (least squares): snub cube 24 vertices, 32 triangles + 6 squares; snub
  dodecahedron 60 vertices, 80 triangles + 12 pentagons; both chiral. Pieces: 2 shapes each (all triangle pyramids congruent, since
  every face is regular and all vertices on one sphere; my earlier guess of 3 was wrong), all four with a mirror plane (achiral
  pieces; the chirality is in the arrangement), none in the earlier table: table now 43 distinct pieces (one shared). Snub cube 56
  pieces, body fills 91.43% of its hull; snub dodecahedron 140, 89.75%. Shell 1 exact counts, no overlaps (LP); shells to 3 as job
  snubs-shells. Theorem 7 covers both. Colours restored on DICTO's word ("restore color figs"): render_arch.py back to the face
  palette (triangle gold, square slate, pentagon brown, ...); figures snubs-bodies.png, archimedean6-bodies.png.
- 1 Dec: HALF-CUBE COMBINATIONS (DICTO "could the heptahedra combinations generate new classes of solids ... proceed with half cube
  combinations"; scripts/halfcube_convex.py). Every piece is an affine half cube, so convex unions of whole and half cubes (each
  cube whole or halved by one of its 4 hexagonal centre planes) give, stretched, a family for each piece. Faces of such a union lie
  on grid planes and centre planes, so it is an integer box cut by diagonal halfspaces at centre-plane values; exactness tested per
  cube on 216 jittered sample points, classified up to the 48 cube symmetries. Pilot, boxes up to 2: 8 shapes: the half cube
  (1 half cube), the cube (2), a quarter of the truncated octahedron (2; 4 triangles + 4 hexagons, not uniform: edges 1/2, 1/sqrt2),
  the half truncated octahedron (4; 4 triangles, 1 square, 4 hexagons, 1 octagon; cut through the centre across a 4-fold axis), the
  truncated octahedron (8), and the boxes 1x1x2, 1x2x2, 2x2x2. Numerical (sampling), vertices exact. Next: boxes up to 3-4 need a
  pruned search (the plain product grows as 8^8 per box).
- 1 Dec: THE OTHER SIX CATALANS (DICTO "yes add the other 6 Catalans"; scripts/catalan6.py, job catalan6, render_catalan13.py):
  polars of the cuboctahedron, icosidodecahedron, rhombicuboctahedron, rhombicosidodecahedron and the two snubs; faces split through
  the insphere contact point. Rhombic dodecahedron 48 pieces, 1 shape (no mirror plane); rhombic triacontahedron 120, 1 (no mirror);
  deltoidal icositetrahedron 96, 2 (one with, one without a mirror plane); deltoidal hexecontahedron 240, 2 (neither); pentagonal
  icositetrahedron 120, 2; pentagonal hexecontahedron 300, 2 (one with, one without). Bodies fill 89.3-91.7% of their hulls. Shell
  1 exact counts, no overlaps (largest LP depth 2.7e-11) for all six. 10 new pieces: the table now has 53 distinct pieces from 31
  solids + Penrose halves + the regular piece, one shared. Pieces without a mirror plane tile with their mirror images (Corollary 2).
  Figure catalan13-bodies.png (all 13 Catalan solids, colour by face kind).
- 1 Dec: B1NR RINGS ON THE BODIES (DICTO "an interesting connection with my B1NR work ... the ring build first"; render_rings.py).
  Exact by construction: neighbouring hexagons of a body share the middle third of a solid edge, so the midpoint of the shared
  hexagon edge is the solid's edge midpoint = a vertex of its rectification. One ring per hexagon (its inscribed circle) passes
  through its 3 tie points, and neighbouring rings touch there: icosahedron body (20 I pieces) = 20 rings tied at the
  30 vertices of the icosidodecahedron (his ID ring build), the pentagonal gaps over the 12 pentagonal pits; octahedron body = 8
  rings at the 12 cuboctahedron vertices, square gaps over the 6 squares. Hexagon side 1: tie points 3/2 apart = the ID edge.
  DICTO: "they all just miss the extra long remaining limb of the heptahedra" (the rings and caps carry the outer cut face only;
  the long limb to the kept corner at the centre is what a hollow ring/cap shell leaves out). To discuss: what physical part
  could be the limb (a bottle neck?).
- 1 Dec: HALF-CUBE SEARCH, boxes up to 4 (job halfcube, scripts/halfcube_search.py, 475 s): 24 convex unions of whole and half
  cubes up to symmetry: 20 boxes and the 4 shapes of the pilot (half cube; quarter, half and whole truncated octahedron). Nothing new
  beyond 2x2x2: a slanted face must cut every cube it crosses through its centre, which only small shapes allow. So one cube grid
  gives no new convex classes.
- 1 Dec: MIXING PIECES OF DIFFERENT SOLIDS (DICTO "try mixing pieces from different solids"; scripts/mix_pieces.py; piece_reps.pkl
  from piece_table.py): faces of the 53 pieces matched up to scale and reflection (1234 face matchings between pieces of different
  solids), piece B scaled and glued on the other side, union kept if convex. Exactly one convex two-piece solid: the triakis
  tetrahedron piece + the tetrahedron piece (mirror image) on a pentagon: 4 triangles + 4 hexagons, 12 vertices, not uniform
  (shortest distances 0.189, 0.192, 0.208, ...; dihedral angles 35.3 to 144.7 degrees), so a new irregular truncated-tetrahedron-type
  solid, Dehn invariant zero (sum of two zero ones). Whether it tiles space: open. The other 1231 gluings are non-convex.
- 1 Dec: THE MIXED SOLID, TILING TEST (scripts/tile_mixed.py) AND RENDER (render_mixed.py, figures/mixed-solid.png). Not a
  parallelohedron (not centrally symmetric), so no tiling by translations alone; of the 14 ways to glue two copies face to face
  (either handedness) none is even convex, so no tiling by translates of a convex pair. Whether it tiles with several orientations:
  open (Dehn invariant zero, so not excluded). It is a thin wedge-like solid.
- 1 Dec: Palomar (DICTO's paste): Challenge renderability check passed; automated review did not complete on the first try and will be retried by Palomar (their side; no action).
- 1 Dec: GOLDBERG 1974 CROSS-CHECK (DICTO "run crosscheck"; scripts/goldberg_check.py, the second compute host). Source read in full (DICTO's
  download): M. Goldberg, Three infinite families of tetrahedral space-fillers, J. Combin. Theory A 16 (1974) 348-354: Table I
  (p. 350) the five space-filling tetrahedra then known (Sommerville No. 1-4, Baumgartner T2), Table II and Fig. 2-3 (pp. 351-353)
  three one-parameter families from an inclined triangular prism cut into three congruent tetrahedra; p. 354 "No other tetrahedral
  space-fillers are known". Nothing on corner cuts or heptahedra: no conflict with Corollary 2 (every tetrahedron cut at three
  corners tiles, while whole tetrahedra tile only in these special cases). Controls passed (families rebuilt from his
  construction give his Table II lengths and his special cases). Of our 61 source tetrahedra (53 + 8 from the deltahedra), 2 are
  on his lists: the cube's (face-centre split) and the rhombic dodecahedron's (insphere-point split), both Sommerville No. 2
  (1/24 of a cube). The other 59 are not. For #126 v2: one background line citing Goldberg 1974 (and Sommerville 1923) for whole
  tetrahedral space-fillers. Goldberg 1978 (space-filling heptahedra, Geom. Dedicata 7) still unread (closed access).
- 1 Dec: NEW SHAPES, ALL THREE ROUTES (DICTO "yes go ahead with all three"; scripts/mix_n.py job mixn on the second compute host, 6952 s;
  recheck_shapes.py; render_three.py, figures/three-piece-solid.png). (2) 8 new heptahedra from the five deltahedra not in the
  table (triangular and pentagonal bipyramids 1 each; gyroelongated square bipyramid, triaugmented triangular prism, snub
  disphenoid 2 each): table 61. (3) Two-piece unions over all 61 (same solid allowed): 2042 gluings, 76 convex, 39 classes by
  raw count; RECHECKED with robust faces (vertices merged at 1e-7 x diameter, coplanar faces grouped, straight-angle vertices
  dropped, Euler check): 35 parallelepipeds (piece + point reflection, Corollary 2); the two "7-face" pentakis-dodecahedron and
  triakis-icosahedron results were artefacts (a near-duplicate vertex; rebuilt they are parallelepipeds, raw Euler 7); the mixed
  solid confirmed (4 triangles + 4 hexagons, 12 vertices, Euler 2); the octahedron pair is a solid of the same face type, not
  the Archimedean truncated tetrahedron (right isosceles triangles; 2 regular and 2 irregular hexagons). (1) Three-piece unions:
  36675 placements from 762 two-piece states, ONE convex solid: three triangular-bipyramid pieces around a 3-fold axis, 11 faces
  (1 equilateral triangle, 6 right triangles 90/54.74/35.26, 3 regular hexagons, 1 nine-gon with angles 150, 120, 150 three
  times), 15 vertices, 24 edges, Euler 2. Four-piece stage not run (no three-piece state within the deficit bound). Numerical
  (floating point, rechecked); to make exact before any claim; prior-art check of the 11-face solid still to do.
1 Dec: HALF-CUBE 5x5x5 (job halfcube5, the second compute host, FINAL ok, 24194 s): boxes with longest side 5 add 15 shapes, every one the box itself (8 vertices, 6 four-sided faces); no new convex union of whole and half cubes at size 5.

## Prior art: Goldberg (checked 2 Dec 2026, DICTO's notes DICTO's download (a Markdown copy) = AI summaries, leads only)
- READ: M. Goldberg, On the Space-filling Decahedra, Structural Topology #7 (1982) 39-44 (open scan, www-iri.upc.es/.../st7-06-a3.pdf).
  It cites Goldberg 1978, On the Space-Filling Heptahedra, Geom. Dedicata 7 (1978) 175-184 (NOT read: not free). His heptahedra are
  numbered by construction up to at least 7-XXXIX (types = methods, not exclusive shapes); constructions named: a regular triangular
  prism cut into eight heptahedra (7-XXIX, 7-XXIX-1), and 7-XXI from the truncated octahedron. No tetrahedron with three corners cut.
- READ: MathWorld, Space-Filling Polyhedron (updated 1 Dec 2026): "Of the 34 heptahedra, 16 are space-fillers, which can fill space
  in at least 56 distinct ways" (no citation; the 1978 paper not in its references); no three-corner-cut tetrahedron.
- HANDLE for the 1978 paper: our pieces in Goldberg's notation are polyhedron formula 1303-(10) (faces: 1 hexagon, 3 pentagons,
  0 quadrilaterals, 3 triangles; vertices: 10 of degree 3). Look for 1303-(10) or a heptahedron derived from a tetrahedron.
- Credit status: unchanged ("not found in the sources checked; Goldberg's catalogue not read"); add these two to the sources list
  of #126 v2 and #127.

## Goldberg 1978 READ (2 Dec 2026, DICTO's copy via DICTO's downloads, Geom. Dedicata 7 (1978) 175-184)
- Section 4 (p.181): "A rhombohedron (a rhombic prism, which may be a rectangular parallelepiped or a cube) has a center of
  symmetry. A plane through this center divides the rhombohedron into two congruent space-fillers. If the plane cuts only
  four faces, then congruent hexahedra are formed. If it cuts all six faces, then two congruent heptahedra are formed."
- Table p.178: 7-XVI "Ungulated symmetric quadrilateral prism, F12, 15 edges, 1/2 of symmetric quadrilateral prism";
  7-XVII "Ungulated triangular pyramid, F12, 15 edges, 1/2 of rhombohedron" (drawing: a triangular pyramid with corners cut
  = our piece's look). Federico number F12, 15 edges, 10 vertices = our pieces.
- p.176: "it is not known if the list is complete"; p.181: "Of the 34 possible types of heptahedra, only 16 types have been
  found among the space-fillers."
- CONSEQUENCE: the half-parallelepiped heptahedron (our method and our five pieces as a type) is Goldberg's 7-XVI/7-XVII.
  Credit at point of use in #126 v2 and #127. Ours remain: one piece per Platonic solid (the D I C T O choices), the growth/
  skins, the stackings, OG, sound.
- Federico 1975 READ (Table I): heptahedron No. 12 = faces 1303, vertices (10), symmetry 6 = Goldberg's F12 (7-XVI, 7-XVII)
  = our pieces' combinatorial type, confirmed. Goldberg 1980 adds heptahedra 7-XXXII, 7-XXXVII to 7-XL (none of type F12 by a
  new method). All filed in the private library (commit 1598c69).

4 Dec: FIGURE 15 OF #126 VERSION 3 (DICTO "8-10 ok", decision 10): scripts/render_penrose.py sets the title line in the largest size up to 34 that fits the card (32; it was cut at the right edge); the same 243 pieces and colours, re-rendered from the saved pieces of penrose_hepta.py; figures/penrose-heptahedra.png replaced. With Claude (Anthropic).

PIT KEY AND FORCING (5 Dec 2026; DICTO: "what goes wrong for the dodecahedron is when pointed-side connections happen outside of pits ...
is there any key we can apply to pits-alone circumstances"; "yes" to checking where the points sit in the periodic tiling vs the shells).
Reasoning from the recorded shell rule (TWO SHELLS above: copies moved by (2/3)(X - centre) for the cut corners X) and #126 Corollary 2:
- The shell moves (2/3)(X - O), X = the three cut corners, span a lattice L with cell volume (16/9) T (T = the tetrahedron's volume); the
  piece has volume (8/9) T, so piece + its point reflection (the rule's flip at the hexagon) = one cell of L: the brick tiling of #126.
- So inside each of the body's orientation sectors, shell growth is exactly the periodic brick tiling (translates alone fill half, which is
  the recorded windows; the flips fill the other half). Points sit in pits the same way in both: a pit-only key does not separate them.
- Impossibility (standard compactness argument): the shells contain arbitrarily large patches of the periodic tiling (sector interiors grow
  without bound), so every local key or matching rule that allows the shells also allows the periodic tiling. No key on these pieces can
  force the shells and forbid periodicity. Scope: keys that are local (any fixed size), for the five DICTO heptahedra and their shell rule.
- What a forcer would need: a growth whose every large region is non-periodic (orientation changing everywhere, not only at the seams
  between sectors). Not checked: whether neighbouring sectors (translates + flips) close exactly along their seams.

## HALF-CUBE, TWO GROUPINGS (30 Dec 2026, DICTO's question of 30 Dec on the half-cube heptahedron)
Q = the cube [0,1]^3 cut by x+y+z = 3/2 (through the centre, normal to a body diagonal; the section is a regular hexagon); Q = the
half x+y+z <= 3/2: 10 vertices; 3 triangles, 3 pentagons, 1 hexagon. Exact, Fractions only: scripts/halfcube_two_groupings.py,
run on the compute host, data/halfcube_two_groupings.out (FINAL ok, 101 s).
ALREADY HERE BEFORE TODAY (not redone, only rechecked): LEAN M1 KEY FACT (every DICTO Heptahedron is an affine half cube);
LEAN M2a (lean/Halves.lean: parallelepiped = half1 u half2, half2 = point reflection); HULLS, TWO PIECES (octahedron piece + its
point reflection = a cube); CORRECTION 30 Nov (8 O-heptahedra = the truncated octahedron, flat, volume 11.313708); HALF-CUBE
COMBINATIONS / SEARCH (1 Dec: the quarter, half and whole truncated octahedron as unions of half cubes, floating point); the
Steinhaus lead (unverified) and Goldberg 1978 (7-XVI / 7-XVII). NEW TODAY: exact checks of (1)-(4) below, the symmetry and
chirality of Q, the face-to-face classification, and a second grouping into congruent clusters of 8.
(1) Q against the octahedron's DICTO Heptahedron (the study's own construction: octa_pits.py / layer2.py, octahedron edge 3,
    vertices (+-a,0,0).., a = 3/sqrt2; kept exact as rational multiples of a). PROVED UP TO SCALE: the study piece in the positive
    octant is {x,y,z >= 0, x+y+z <= a, each <= 2a/3} = sqrt2 * Q exactly (each of the 8 pieces = sqrt2 * s.Q, s its octant's
    signs). So Q is SIMILAR (ratio 1 : sqrt2), not congruent at the study's size; congruent for the octahedron of edge 3/sqrt2
    (circumradius 3/2), where the piece IS Q (map: the identity). "Half a cube" in HULLS stands: half the cube of edge sqrt2.
(2) PROVED. TO = [-1,1]^3 cap {|x|+|y|+|z| <= 3/2}: 24 vertices = the permutations of (+-1, +-1/2, 0); faces 6 squares + 8 hexagons;
    36 edges, all of length 1/sqrt2. TO cap each closed octant = the mirror image s.Q, so TO = the union of the 8 mirror images of Q
    (interiors disjoint, by octants). The study's 8-piece octahedron body, scaled by 1/sqrt2, = these 8 pieces piece by piece:
    the 30 Nov "O = exact truncated octahedron" confirmed exactly (it was floating point before).
(3) PROVED. TO = the Voronoi cell of the bcc lattice L = 2Z^3 u (2Z^3+(1,1,1)): each of the 14 planes bisects 0 and (+-2,0,0) or
    (+-1,+-1,+-1), and every TO vertex is at least as near 0 as to each of the 14 lattice points with |q|^2 <= 4 R^2 = 5 (the only
    candidates), so the L-translates tile space. Every unit cube has exactly one corner in 2Z^3 and one in 2Z^3+(1,1,1), and they
    are opposite (each coordinate has one even and one odd value; the all-even and all-odd choices are complementary; checked on
    64 cubes). On the box {-2..1}^3 of cubes: the 128 full-dimensional pieces cube cap TO_p (p in L) are exactly the 128 halves
    of the cubes cut by the hexagonal plane between the two lattice corners, half by half; every other cube cap TO_p is flat.
(4) Symmetry and chirality of Q: PROVED. The origin is Q's only vertex where three pentagons meet, so every symmetry fixes it and
    permutes its three neighbours (the only vertices with faces 5,5,3): the symmetries are the 6 coordinate permutations, all of
    which keep Q. Group C3v, order 6: the 3-fold axis along (1,1,1) and the three mirrors x=y, y=z, z=x. Q is ACHIRAL. Each of the
    8 halves of a cube (4 diagonals x 2 sides) is R(Q)+t with det R = +1: all copies are DIRECTLY congruent.
    Free diagonals: cutting each cube of the cube tiling along any one of its 4 body diagonals, independently, gives a tiling by
    directly congruent copies of Q: 4^(Z^3) choices, uncountably many tilings. Also uncountably many up to congruence (argument,
    not computed): in each such tiling the tile covering a piece's hexagon is its cube partner, so the cube grid is recovered from
    the tiling; a congruence between two of them preserves the grid, and the grid's symmetry group is countable.
    Face-to-face: PROVED, exactly 4 of the choices are face-to-face, the TO tiling and its translates by (1,0,0), (0,1,0), (0,0,1)
    (all congruent). Reason: a cube's cut meets each of its faces in a segment that cuts off the face corner opposite (in that
    face) to the diagonal's endpoint on it; across a shared square the two triangles must coincide, so both diagonals end at the
    same corner of the square; along face-adjacency this forces the diagonal endpoints to be one of the 4 sets
    (2Z^3+a) u (2Z^3+a+(1,1,1)), a in {0,1}^3 (mod (1,1,1)); conversely those are face-to-face (cube edges with an endpoint in the
    set are cut in none of their 4 cubes, the other edges at the midpoint in all 4). Exact checks: on a 2x2x1 box all 256 choices,
    pairwise test "intersection = a face of both": exactly 4 pass, the 4 bcc patterns; the TO tiling's cuts on 3x3x3 (54 pieces)
    pass; CONTROL: the centre cube's diagonal changed: fails. Every other free-diagonal tiling is NOT face-to-face.
    Groupings: the TO grouping is ONE grouping into congruent clusters of 8, not the only one. In the TO tiling the 2x2x1 boxes
    [2i+k,2i+k+2] x [2j+k,2j+k+2] x [k,k+1] (4 cubes = 8 pieces) are translates of one dissected box by symmetries of the tiling
    (2Z^3 and (1,1,1)); checked exactly on 45 boxes. A TO cluster exists at a lattice point only where the 8 cubes round it are all
    cut on diagonals through it, so in a general free-diagonal tiling the TO grouping is absent.
PRIOR ART (sources checked, 30 Dec):
- Goldberg 1978 (Geom. Dedicata 7, 175-184; library PDF, text read today): Section 4: "A rhombohedron (a rhombic prism, which may be
  a rectangular parallelepiped or a cube) has a center of symmetry. A plane through this center divides the rhombohedron into two
  congruent space-fillers. ... If it cuts all six faces, then two congruent heptahedra are formed, shown as 7-XVI." Table:
  7-XVII "Ungulated triangular pyramid, F12, 15 edges, 1/2 of rhombohedron". Q is the cube case of 7-XVII (plane normal to the
  3-fold axis; Part III's Lean goldberg7XVII_fillsSpace, normal a+b+e, covers it) and a member of 7-XVI. So the piece and its
  2-per-cube tiling are Goldberg's (at the latest; see Steinhaus). Goldberg does not give the 8-per-TO grouping: his TO pieces
  are 7-XXI (1/12) and 7-XXII, 7-XXII-0 (parts by other planes).
- Goldberg Revisited Part III (ours, papers/2026-12-13-goldberg-revisited-part3): Table 1 row "7-XVI, 7-XVII halves of
  parallelepipeds, of the rhombohedron"; Figure 6 draws 7-XVII at r = 3, s = 1, not the cube; the cube case is not named.
- Steinhaus, Mathematical Snapshots (cube cut by the central hexagonal plane; eight halves make a truncated octahedron): NOT read;
  known only second-hand via the Matematicas Visuales page "Hexagonal Section of a Cube" (lists Steinhaus as reference, states
  the eight-halves-to-TO assembly) and MathWorld "Cube" (cites Steinhaus 1999 p. 170 for the hexagonal section). Edition, page
  and first year still to check; if confirmed, the 8-per-TO grouping is at least Steinhaus's (first edition 1938).
- Wikipedia "Truncated octahedron" (search summary only): a hinged dissection (attributed to Loeb) of eight half-cubes folding
  into a TO or a cube. Not read.
- Library (ask-library, 3 queries; manifest grep for Steinhaus, Torquato, Delgado, Goldberg): no Steinhaus, no Delgado-Friedrichs;
  Fedorov 1885 ch. 13 (parallelohedra of order n by dividing a parallelohedron; no half-cube statement found); Gabbrielli-Jiao-
  Torquato 2012 and Goldberg 1976: grep for cube/TO/hexagonal-section passages gave nothing on this piece.
- Conway-Torquato 2006 (PNAS 103, 10612): web search found nothing on half cubes; the study's earlier credit for the regular
  piece is unchanged and not rechecked today. Conway-Jiao-Torquato 2011 (SOURCES.md): tetrahedra and octahedra, not this piece.
- Delgado-Friedrichs: not found in the library or the searches; not checked further.
- Web: 3 searches (Steinhaus / half-cube TO; bitruncated cubic honeycomb with cut cubes and uncountably many tilings; Conway-
  Torquato). Nothing found stating the free-diagonal family, its face-to-face classification, or the second grouping; these are
  elementary and may well be folklore: say "not found in the sources checked", not "new".
MISTAKES OF OURS FOUND: (a) the piece table's v2 "half cube, known: Steinhaus" credit should name Goldberg 1978 (7-XVII, with "or a
cube" in his own text) as the space-filler source, Steinhaus only once read; (b) "the octahedron's DICTO Heptahedron is half a cube"
is right up to scale only (cube edge sqrt2 at octahedron edge 3); no claim of congruence with the unit half cube should be made.
Papers, app and names unchanged (DICTO weighing).

## FCC AND BCC, ONE PIECE STRETCHED (30 Dec 2026, DICTO "the heptahedra is a common link between fcc and bcc"; "yes check and add section")
Exact, integers, Fractions and a + b sqrt5 only: scripts/fcc_bcc_one_piece.py, run on the compute host, data/fcc_bcc_one_piece.out
(FINAL ok, 3.6 s).
ALREADY IN OUR PAPERS (cited, not redone). #130 (DICTO DOI 10.5281/zenodo.24962887): cones each lattice's Voronoi cell from its
centre to its faces, faces split at their centres, each cone cut as in #126: fcc rhombic dodecahedron 48 pieces of 1 kind, bcc
truncated octahedron 2 kinds; Section 3 follows the Bain line (body-centred tetragonal, c/a = 1 bcc to sqrt2 fcc; the cell stays a
truncated octahedron up to sqrt2, where it becomes the rhombic dodecahedron). #136 (DICTO DOI 10.5281/zenodo.25179192), Theorem 2b:
the rhombic dodecahedron as a parent, coned over its 24 triangles, has one lattice of points in all 24 sectors, the bcc lattice
generated by (1,1,1), (1,1,-1), (1,-1,1); Theorem 2: the cuboctahedron's sectors share the fcc lattice. In this study: BIGGER HULLS
(30 Nov; 8 T-heptahedra = Kepler's rhombic dodecahedron, by the zonotope tiling) and HALF-CUBE, TWO GROUPINGS (30 Dec; 8 half cubes
= the truncated octahedron = bcc Voronoi cell). NOTE: the fcc lattice of LEAN M1 is the lattice of the regular piece H; T (the
tetrahedron's DICTO Heptahedron) is a different piece and is the one used here.
NEW HERE: the eight-piece groupings around corners, not #130's coning; how the two tilings by T compare; one statement for O and T
in one frame; that no single affine map joins them.
Frame: d1..d4 = (1,1,1), (1,-1,-1), (-1,1,-1), (-1,-1,1); B = Z-span of the d's = 2Z^3 u (2Z^3+(1,1,1)) (bcc; the same set as L of
30 Dec); F = {x in 2Z^3 : x1+x2+x3 = 0 mod 4} (fcc); RD = {|x_a +- x_b| <= 2} (vertices (+-2,0,0).., (+-1,+-1,+-1)); R_i = the
rhombohedron on the d_j, j != i, corner 0, far corner -d_i (edges at 109.47 deg); its halves cut by sum t = 3/2, normal to d_i.
(1) PROVED: RD = Voronoi cell of F (12 faces bisect 0 and (+-2,+-2,0)..; every vertex checked against all 18 F points with
    |q|^2 <= 4R^2 = 16). PROVED: RD = the 8 halves of R_1..R_4 (inside RD, 28 pairs interior-disjoint by exact separating planes,
    volume 8 x 2 = 16); each half = sqrt2 x the study's T piece (Gram of the d's = 2 x Gram of T's hull edges). Piece positions:
    for each i, the half at corner 0 (the RD centre) and the half at corner -d_i (a 3-valent RD vertex); the 8 lists of vertices are
    in the data file. So RD + F, each RD cut so, is a tiling by T pieces.
    FALSE as asked ("the RD translates give the same piece set as the T tiling"): the native T tiling (R_4 + B, every R_4 halved;
    only translates and point reflections, the analogue of LEAN M1) has every hexagon normal to d4; the RD tiling uses hexagons
    normal to all four d_i. Exact test: of the 4 candidate translates RD + c (mod B, an RD vertex at a piece vertex), none is a
    union of native pieces; CONTROL: the RD tiling's own pieces pass the same test at c = 0. So for T the cell grouping is a
    DIFFERENT tiling from the hull tiling. (For O on 30 Dec the TO grouping was also not the parallel-diagonal cube tiling but one
    of the free-diagonal ones; for T there is no free choice: only the short diagonal of the 109.47 deg rhombohedron gives T.)
(2) PROVED: R_4 is a primitive cell of B (edges a basis, volume 4 = covolume of B). B = 4 F*: the dual basis of (2,2,0), (2,0,2),
    (0,2,2) times 4 is (1,1,-1), (1,-1,1), (-1,1,1), a basis of B (unimodular change); equally F = 4 B*. So the T hull lattice is
    the reciprocal of the RD's lattice, scaled by 4 (the classical fcc/bcc reciprocity, here met by the pieces).
(3) ONE FORM, PROVED (this frame): Z^3 > B > F, each of index 4.
      O: hull (cube) = primitive cell of Z^3 (sc);  8 O pieces = truncated octahedron = Voronoi cell of B (bcc).
      T: hull (R_4)  = primitive cell of B (bcc);    8 T pieces = rhombic dodecahedron = Voronoi cell of F (fcc).
    The bcc lattice B is at once O's Voronoi lattice and T's hull lattice. The duality of (2) does not carry over to O: Z^3 is
    no multiple of B* = F/4 (6 shortest vectors against 12). The mechanisms differ: O's 8 pieces meet at one kept corner (the
    octahedron body); T's 8 are 4 hulls of a zonotope (4 vectors, every triple a congruent hull). C, I, D: NO ANALOGUE found.
    Zonotope route, exhaustive: no fourth vector makes all four triples congruent to the C, I or D hull (O: none either; T: the
    RD, a Voronoi cell). Corner route: the C, I, D bodies are pitted (CORRECTION 30 Nov), non-convex, so no Voronoi cell; T's own
    body is the truncated tetrahedron (4 pieces), not a parallelohedron. Other groupings of 8 not searched.
(4) FALSE: no affine map takes the O grouping to the T grouping. The truncated octahedron has 14 faces, the rhombic dodecahedron 12;
    and no linear map takes the pair (Z^3, B) onto (B, F), since Z^3/B = (Z/2)^2 and B/F = Z/4. Each half of the job has its map:
    A (e_k -> d_k, the LEAN M1-type map) takes the cube to R_4, Q to a T piece and Z^3 to B, but of the truncated octahedron's
    8 pieces only s = +-(1,1,1) go to T pieces (the other 6 go to other halves of the rhombohedra), and A(B) contains (1,1,-1),
    not in F. The Bain map M = [[1,1,0],[1,-1,0],[0,0,2]] (M^T M = diag(2,2,4): sqrt2 times a rotation-reflection times the
    stretch sqrt2 along z, c/a from 1 to sqrt2) takes B onto F exactly: at the level of the Voronoi lattices the step bcc -> fcc IS
    #130's Bain line; but M(Z^3) is not B and M(truncated octahedron) keeps 14 faces: the pieces do not follow the stretch (along
    #130's line the Voronoi cell changes type only at c/a = sqrt2).
(5) AGAINST #130 (exact): each O piece Q is the union of 9 of #130's centre cones of the bcc truncated octahedron (the 6 over the
    octant's hexagon, 3 over square quarters; inside Q, interior-disjoint, total volume 1/2); #130's pieces are those cones with
    corners cut off, so the 8-piece grouping is coarser at the level of cones but a different cut. No T piece is a union of #130's
    cones of the rhombic dodecahedron: its hexagon lies inside the open cell on a plane missing the centre. #136 Theorem 2b
    already ties the rhombic dodecahedron to the bcc lattice B (its sectors' points); here the same B returns as T's hull lattice
    (the hull edges are the RD's centre-to-3-valent-corner vectors).
PRIOR ART (sources checked, 30 Dec): rhombic dodecahedron = fcc Voronoi cell, truncated octahedron = bcc Voronoi cell: classical
(Fedorov 1885, parallelohedra, library chapter 13; Voronoi 1908; Wikipedia "Rhombic dodecahedron": Brillouin zone of bcc, Voronoi
cell of fcc packing; Wikipedia "Truncated octahedron", library PDF: plesiohedron, Loeb's hinged half-cubes). fcc/bcc reciprocity:
textbook. Bain 1924 (via #130 [Ba24]). Rhombic dodecahedron = 4 rhombohedra of 109.47 deg: documented (Wikipedia, per one web
search; Wolfram Demonstrations "Rhombic Dodecahedron Made of Four Rhombohedra", Kabai, page not readable); KEPLER ATTRIBUTION NOT
CONFIRMED (no source found linking him to this dissection; Wikipedia names Kepler only for Strena 1611 and the bees). Wolfram
Demonstrations "Four Dividable Rhombohedra" (source notebook, read via a summary only, author not seen): the four rhombohedra
form a rhombic dodecahedron, each divided into two equal parts ALONG SIX TRIANGLES (not a plane), the inner halves a 24-faced
space-filler: a different cut from ours. Half cube: Goldberg 1978 7-XVII (as 30 Dec); Steinhaus unread. Library: ask-library 4
queries (RD into rhombohedra; RD/TO Voronoi; fcc reciprocal; eight half cubes), Wikipedia RD entry link-only. Web: 1 search, 3
fetches. NOT FOUND IN THE SOURCES CHECKED: the eight-T-piece rhombic dodecahedron with planar hexagonal cuts as a grouping of a
T tiling, its difference from the hull tiling, the chain statement of (3) with the pieces, the impossibility of (4).
Papers, app and names unchanged.
