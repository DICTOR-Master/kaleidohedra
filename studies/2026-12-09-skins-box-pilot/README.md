# One octet course round a large empty core (pilot, 9 Dec 2026)

DICTO, 9 Dec 2026: "new forward plan for heptahedra, and scutoid-frusta is to build as empty shells/skins"; "my pet bottle
realization is that I want to build short span skins that build larger structures perhaps using octet or similar"; "the skin
structure is one layer around a large empty core space (the building or vessel)"; "so theorise a 4 metre across structure including
skin and vessel mostly empty". His build: struts are 500 ml PET bottles, each with an extra neck friction-fitted to its base (a
double-ended unit, 26 cm); nodes are clusters of 12 caps tied with zip ties ("I always use 12 cap nodes however few meet"), shaped as a
rhombic dodecahedron with the bottles at its faces; node centre to node centre 31 cm.

**Known:** the octet truss (tetrahedra and octahedra, all struts one length) is Buckminster Fuller's (US 2,986,241, filed 1956,
issued 1961); his Fig. 9 (sheet 5) already shows octet-truss slabs turning convex and concave corners. The rhombic dodecahedron is
the cell of the same (fcc) lattice (Kepler, 1611). The #126 cut (every tetrahedron cut at three corners by a third) is credited in
#126 to Conway and Torquato (PNAS 2006) for the regular case.
**New here (exact, scripts below):** for vessels whose faces are lattice planes of the octet, one course of the octet closes round
the empty core exactly, the number of kinds of every part stays fixed as the vessel grows, and no transition pieces are needed at
edges or corners; with counts for DICTO's 4 m vessel at his built scale.
**Question answered:** can one octet course of short identical units enclose a large empty box or vessel with a bounded number of
unit kinds? Yes, if every face of the vessel is an octet lattice plane. The unit kinds are fixed in number, not merely bounded,
for every size checked.

## Goal and pass condition

Find whether ONE octet-course skin (tetrahedra + octahedra between an inner and an outer surface, cut into short-span units: DICTO
Heptahedra, and Scutoid-Frusta where inner and outer patterns differ) can enclose a LARGE empty core (cube box of inner side n cube
periods, n = 2..8; then DICTO's truncated-octahedron vessel) with a BOUNDED number of unit kinds as the size grows. Pass: exact
closure (the units fill exactly the region between inner and outer surface, interiors disjoint), empty core exact, kinds by exact
congruence (with a mirror test), kinds counted for each size. **Result: PASS for every vessel below.**

## Method (exact)

Octet: nodes are integer points with even coordinate sum (fcc); strut = nearest-neighbour edge (length sqrt2 in these units, = a
= 0.31 m built). Each cell is cut from its centre into centre pyramids (#126): a tetrahedron into 4, an octahedron into 8; every
unit cube holds exactly 8 of them. Vessel = P(c, p, q) = {|x_i - c_i| <= p, |+-(x-c)_1 +-(x-c)_2 +-(x-c)_3| <= q} (a cube box
has no q); skin = P(c, p, q) minus the open inner P(c, p-1, q-2): one course (one (100) layer of spacing a/sqrt2, one (111) layer
of spacing a sqrt(2/3)).

- **Closure** (vessels.py): no plane of the outer or inner vessel cuts any centre pyramid (checked on every pyramid; integer
  arithmetic at scale 6), so the skin is exactly a union of whole pyramids; their volume equals outer minus inner volume, computed
  independently twice (exact halfspace polytope volume, and inclusion-exclusion). The empty core is exactly the inner polytope.
- **Units.** A: each pyramid's #126 heptahedron (three outer corners cut at one third, centre corner kept) plus the node pieces (all
  cut corners round one node). B: nodes, struts, panels (pyramid faces on the inner or outer surface, merged per cell). C: hubs =
  A's node pieces, struts = the middle third of each edge (a/3), panels cut at the hubs.
- **Kinds** by exact congruence: canonical form under the octet's point group (48 maps), then a general exact test (an orthogonal
  map from a matched triple of vectors, checked on every point and, for node pieces and cells, on every sub-tetrahedron); mirror
  images count as one kind; chirality by an improper self-map. Panels by a complete polygon key (cyclic edge lengths and angles).
- **Sectors:** each unit is labelled face / edge / corner by how many of the vessel's face directions it touches (1 / 2 / 3+).
  Counting runs over whole skins (cheap integer work, 18 s for all 28 vessels); closure is shown on every pyramid.
- **Scutoid-Frustum test:** a heptahedron with a face on the outer surface AND a face on the inner surface (true boundary faces).

Controls (all scripts end in a conditional FINAL ok): period volume (64 unit cubes, volume 64); a full interior node piece has 48
corners and volume 2/9; tetrahedron and octahedron heptahedra are told apart (negative); both are achiral; a scalene tetrahedron is
chiral (negative). Negative closure controls: a truncated octahedron of odd face edge centred on a node (31,680 cut pyramids), a
cuboctahedron centred on an octahedron centre (3,376), a cube box shifted by half a layer (3,584).

## Results: kinds by size (vessels.py, logs/vessels.out, FINAL ok)

| vessel | sizes | heptahedron kinds | node-piece kinds (face/edge/corner; all) | cell kinds | vertex-star kinds | panel shapes | Scutoid-Frusta |
|---|---|---|---|---|---|---|---|
| cube box, inner side n periods | n = 2..8 (node- or octahedron-centred) | 2 | 1 / 3 / 2; 4 | 5 | 4 | 3 (square a, half-square, quarter-square at outer corners) | 0 |
| truncated octahedron, face edge t struts | t = 4..8 | 2 | 2 / 6 / 6; 8 | 3 (tetrahedron, octahedron, half-octahedron) | 7 | 2 (equilateral triangle a, square a) | 0 |
| cuboctahedron, face edge t | t = 3..10 (t = 2: 4 node kinds) | 2 | 2 / 4 / 5; 6 | 3 | 6 | 2 | 0 |

Every count is the same for every size: faces repeat, edges grow by translation, corners are fixed. All parts are achiral. The two
heptahedron kinds are those of the regular tetrahedron and of the octahedron (largest span sqrt70/12 a = 0.216 m and a/sqrt2 =
0.219 m). The node pieces are cuboctahedra with a pit in each face (each face's pyramid to the cell centre is missing), cut by the
skin surfaces.

**Which orientation suits a box:** (100). A cube's faces are (100) planes of the octet, and a (100) slab is one layer of
tetrahedra and half-octahedra (the square-on-offset-square double grid). A (111) slab (whole tetrahedra and octahedra, triangle
grids) cannot face a cube: two (111) planes meet at 70.53 or 109.47 degrees (cos = +-1/3), never 90. The truncated octahedron uses
both: hexagons are (111) slabs, squares are (100) slabs.

**Scutoid-Frusta:** none needed. No heptahedron in any vessel has faces on both the inner and the outer surface, and the change of
pattern at edges and corners (e.g. the truncated octahedron's inner squares have edge 4 struts, outer 5) is taken up by the octet's
own cells. Scutoid-Frusta become necessary only where the surface is not a lattice plane (the round vessel, next step).

**Parity rule found:** a regular truncated octahedron of face edge t struts is octet-native only when centred on a node for even t
and on an octahedron centre for odd t (the hexagon planes must hold nodes); the cuboctahedron only when centred on a node.

## DICTO's vessel: truncated octahedron, face edge 5 struts (main case), a = 0.31 m (report.py, caps.py, FINAL ok)

Scale: node layer spacing 0.219 m on squares, 0.253 m on hexagons. DICTO's built octahedron (flat to flat) and tetrahedron (height)
both measure about 0.33 m = 0.253 + 2 x 0.04 m, so the node reaches h = 0.04 m beyond a node centre; the built course is 0.333 m on
hexagons and 0.299 m on squares. Minimum skin allowance 0.40 m (bottle unit end to end) is reported as a second inner envelope.

| | t = 4 | **t = 5** | t = 6 |
|---|---|---|---|
| outer across squares / hexagons (node centres, m) | 3.51 / 3.04 | **4.38 / 3.80** | 5.26 / 4.56 |
| inner clear across squares / hexagons, built (m) | 2.99 / 2.45 | **3.87 / 3.21** | 4.74 / 3.97 |
| inner clear with 0.40 m allowance (m) | 2.79 / 2.32 | **3.66 / 3.08** | 4.54 / 3.84 |
| empty fraction, node-centre envelopes (exact) | 919/1536 = 0.598 | **401/600 = 0.668** | 3721/5184 = 0.718 |
| empty fraction, built (inner clear / built outer) | 0.506 | **0.586** | 0.644 |
| empty fraction, 0.40 m allowance | 0.424 | **0.512** | 0.578 |
| outer area (node centres, m^2) | 41.2 | **64.4** | 92.7 |
| bottle units (= 500 ml bottles = extra necks) | 3,636 | **5,856** | 8,604 |
| twelve-cap nodes | 830 | **1,334** | 1,958 |
| caps (12 per node) / used / free | 9,960 / 7,272 / 2,688 | **16,008 / 11,712 / 4,296** | 23,496 / 17,208 / 6,288 |
| free caps pointing outward / inward (attachment points) | 1,788 / 900 | **2,712 / 1,584** | 3,828 / 2,460 |
| zip ties (24 per node, one per cap-to-cap contact) | 19,920 | **32,016** | 46,992 |
| panels outer (triangles + squares) / inner | 768 + 96 / 584 + 54 | **1,200 + 150 / 968 + 96** | 1,728 + 216 / 1,448 + 150 |
| cells: tetrahedra / octahedra / half-octahedra | 824 / 336 / 150 | **1,328 / 540 / 246** | 1,952 / 792 / 366 |
| heptahedra (tetrahedron + octahedron kinds) | 6,584 | **10,616 (5,312 + 5,304)** | 15,608 |
| PET volume (bottles x 0.5 l) | 1,818 l | **2,928 l** | 4,302 l |
| bottle-body share of the built skin volume (65 mm x 0.26 m cylinders, upper estimate) | 0.27 | **0.27** | 0.27 |
| Maxwell count b - (3j - 6) | 1,152 | **1,860** | 2,736 |

Nodes of t = 5 by caps used: 11 (72), 10 (72), 9 (872), 8 (150), 7 (144), 6 (24). Every strut direction at every node is one of the
12 nearest-neighbour directions (checked for all 10 vertex-star kinds in all vessels): **the whole vessel needs one node kind (the
12-cap node) and one strut (the 26 cm unit at 31 cm centres)**; the 7 vertex stars differ only in which caps are left free
(report.json lists the free caps of each). The cube box (n = 8, 3.95 m across, 6,948 units, 1,742 nodes) has nodes using 12, 11, 8
and 5 caps and 192 free caps lying along the surface; the cuboctahedron t = 10 (4.38 m across the squares) needs 7,596 units and
1,814 nodes.

### Comparison of the alternatives on the same skin (t = 5)

| | A: cells cut into heptahedra | B: frame + panels (bottles, 12-cap nodes) | C: big hubs + short struts | geodesic sphere, radius 2 m, f = 8 (Fuller) |
|---|---|---|---|---|
| unit kinds | 2 heptahedra + 8 node pieces | 1 bottle unit, 1 node (7 cap patterns), 2 panel shapes | 8 hubs, 1 strut (a/3), 2 cut panels (hexagon, octagon) | 20 strut lengths, at least 10 hub angle sets, single layer |
| bounded as size grows | yes (fixed) | yes (fixed) | yes (fixed) | no: 9 lengths at f = 6, 20 at f = 8, 30 at f = 10 |
| parts | 11,950 solids | 5,856 units + 1,334 nodes (+ 2,414 panels) | 1,334 hubs + 5,856 struts + 2,414 panels | 1,920 struts, 642 nodes (one layer) |
| parts per m^2 of outer surface | 186 | 112 frame only; 149 with panels | 149 | 51 struts and nodes on the 50.3 m^2 sphere (one layer) |
| span | 0.22 m solid pieces | 0.26 m bottle | 0.10 m strut, hubs 0.21 m across | 0.24-0.33 m |
| edges and corners | same 2 heptahedra; node pieces vary | same unit; nodes leave caps free | hubs vary | every node custom |
| PET build | not a PET build: solid units (moulds or casting) | DICTO's build as it is | needs hubs a third of the strut length | custom lengths per strut |

Geodesic row: class-I geodesic icosahedron (Buckminster Fuller's geodesic subdivision) of radius 2 m; frequency 8 has mean strut
0.300 m, nearest 0.31 m (geodesic.py, 50-digit arithmetic, lengths equal within 1e-30 counted once; a numerical count of algebraic
lengths). The coordinating session's earlier figure of 28 lengths at frequency 10 is 30 here.

**Recommendation: B**, the frame of identical 26 cm bottle units joined at identical 12-cap rhombic-dodecahedron nodes, on an
octet-native vessel (the truncated octahedron of face edge 5 for 4 m). Reason: it is the only alternative with ONE strut and ONE node
for any size, it is DICTO's build unchanged, and it has the fewest parts per square metre of the three; edges and corners need no
special part (only free caps). A's heptahedra are the solid reading of the same skin (2 kinds) for models and dies, not for the PET
build; C only shortens the struts to a third. No combination (D) beats B: B already has the minimum of one strut and one node kind.

**Joints (plain remark, no analysis):** for a pin-jointed frame, Maxwell's rule (1864) needs at least 3j - 6 struts for j nodes; every
vessel here exceeds it by a wide margin (t = 5: 5,856 struts against 3,996), as expected for the octet. DICTO's 12-cap nodes are
self-bracing and act as rigid joints, which stiffens the edge and corner nodes that use only 6 or 7 caps. The alternative that
gains most is B, the one with slender struts and real joints (A is solid; C's hubs are already large). Maxwell's count is necessary,
not sufficient; the exact test is in the Rigidity section below (B is rigid).

### Node fit (hubs.py, FINAL ok)

Exact lemma (proof in the script): two strut ends, round of diameter D, starting at distance d from the node centre on axes at angle
theta, are clear of each other exactly when D <= 2 d tan(theta/2). Every node kind in every vessel has strut pairs at 60 degrees
(and 90, 120, 180). With the bottle-unit ends at d = 25 mm: the limit at 60 degrees is 50/sqrt3 = 28.87 mm, so caps of 22 mm and
25 mm clear at every node (least reach 11 sqrt3 = 19.05 mm and 25 sqrt3/2 = 21.65 mm); a 30 mm cap would not. The 65 mm bodies of
two bottles at 60 degrees are clear when both start at least 65 sqrt3/2 = 56.29 mm from the node centre, i.e. 31.3 mm of neck and
shoulder beyond the unit end: inside the 26 cm unit, at its shoulders. (The plain axis separation 2 d sin(theta/2) = 25 mm at 60
degrees is a stricter, sufficient-only test.)

Rhombic-dodecahedron node: taking the node's reach h = 4 cm (from the 0.33 m measurements) as the distance to its 3-fold vertices
gives inradius 4 sqrt6/3 = 3.27 cm, faces 6.53 cm apart, 3-fold vertices 8.0 cm apart, 4-fold vertices 9.24 cm apart (DICTO's "8-9
cm across"), edge 4.0 cm. The inscribed circle of each rhombic face has diameter 8 sqrt2/3 = 3.77 cm, so 22 and 25 mm caps fit. The
incircle diameter equals the 60-degree clearance limit at the face distance (an identity). The unit ends at 2.5 cm lie 0.77 cm inside
the node's faces.

**Assumptions for DICTO to confirm:** cap about 22 mm across (range 20-25); neck and shoulder of the 500 ml bottle at least 31 mm
before the 65 mm body; the reading of "8-9 cm across" as vertex to vertex of the node; the inner clear envelope as node centres
minus 4 cm. A radial strut (none of A, B, C uses one) would set the skin depth directly.

## Prior art (sources checked)

- Fuller, R. B., Synergetic building construction, US 2,986,241 (filed 7 Feb 1956, issued 30 May 1961), library copy
  history/Fuller-1961-US2986241-Synergetic-building-construction.pdf: OPENED, sheet 5 (Fig. 9) viewed: octet-truss slabs turning
  convex and concave corners. The text pages are scanned images and were not read in full here.
- Fuller, Building construction (geodesic dome), US 2,682,235 (1954), in the library: not opened this session (geodesic row
  credits the subdivision only).
- Conway and Torquato, PNAS 103 (2006): credited through #126 and study 2026-11-30-heptahedron-spacefiller; not reopened.
- Kepler, Strena seu de nive sexangula (1611), rhombic dodecahedron: not opened (credit for the shape only).
- Maxwell, On the calculation of the equilibrium and stiffness of frames, Phil. Mag. 27 (1864): not opened (rule stated as known).
- Library hits not opened: Kabai, Golden Octet Truss demonstration (papers/kabai-demonstrations); Fuller and Applewhite,
  Synergetics (link-only); Loeb, Space Structures (link-only); Williams, Natural Structure (link-only).
- NOT checked (no free source opened in this pilot): MERO and Unistrut double-layer space frames; double-layer geodesic domes; any
  treatment of the edge and corner problem of an octet skin round a box beyond Fuller's Fig. 9. No novelty is claimed for the
  closure fact itself; Fuller's figure shows it is part of his construction. The exact counts and kinds are ours.
- Scutoid-Frusta: our geometric formalisation; not the biological scutoids of Gomez-Galvez et al. (2018), whom we credit.

## Files

scripts/octet.py (geometry, congruence), vessels.py (closure, units, kinds; logs/vessels.out, vessels.json), report.py (built-scale
numbers; logs/report.json), caps.py (12-cap nodes; logs/caps.json), hubs.py (node fit, RD node; logs/hubs.json), geodesic.py
(comparison; logs/geodesic.json), render.py + compose.py (card renders/skins-pilot.png, house three.js renderer and shots.mjs).
Run in that order.

## Next step

A round vessel on an icosahedral / Goldberg core: there the surface is not a lattice plane, the inner and outer patterns differ, and
Scutoid-Frusta are the natural transition pieces; count their kinds against the geodesic row above. (The rigidity test of the B
frame that was to come first is done: Rigidity section below.)

With Claude (Anthropic).

## 9 Dec: DICTO measured the caps: 32 mm across
With caps 32 mm across, the earlier reach (strut ends 25 mm from the node centre) would clash at 60° (limit 2·25·tan 30° = 28.87 mm). In DICTO's build the caps sit ON the rhombic-dodecahedron node's faces, at the inradius 4√6/3 = 32.7 mm from the centre (node 8.0 / 9.24 cm across the 3-fold / 4-fold vertices): limit 2·32.7·tan 30° = 37.7 mm, so 32 mm caps clear by about 6 mm; each cap fits its face (face incircle 8√2/3 = 37.7 mm). The 0.77 cm "gap" flagged above is the cap itself: the node's faces are the caps. Node fit: closed.

## Rigidity (9 Dec; rigidity.py, rigidity_e.py; logs/rigidity.out, rigidity_e.out, FINAL ok)

**Known:** Maxwell (1864): a pin-jointed frame of j nodes needs at least 3j - 6 struts to be rigid; Calladine (1978), as stated in
Guest and Hutchinson (2003): s - m = b - 3j + 6 (s self-stresses, m flexes). Cauchy (1813), Dehn (1916), Alexandrov (1950): a convex
polyhedron with triangulated faces is rigid when every node is a true corner; a node inside a flat face can move out of the plane.
The octet truss is rigid in the bulk (stretching-dominated; Deshpande, Fleck and Ashby 2001). **New here (exact):** alternative B is
infinitesimally rigid as a pin-jointed frame for every vessel of the pilot, every strut of DICTO's vessels can be lost singly without
loss of rigidity, and alternative E (DICTO's single-bottle skin) has exactly one flex per node inside a flat face.
**Question answered:** is B rigid, and what does E need to be rigid?

**Method.** Rigidity matrix: one row per strut ij, p_i - p_j in the columns of node i, p_j - p_i in those of node j; nodes are the
integer fcc points of vessels.py (strut sqrt2; rigidity does not depend on the scale). Rank computed exactly over the integers (= over
Q; FLINT fmpz_mat) and again modulo 2^61 - 1 and 10^9 + 7. Rank mod p <= rank over Q <= 3j - 6, so rank mod p = 3j - 6 alone is an
exact certificate of rigidity; both agree everywhere. Flexes = 3j - 6 - rank, self-stresses = b - rank. Square panels as rigid plates:
a rigid body (6 unknowns) pinned at the square's 4 nodes. Single-strut redundancy: a strut in the support of a self-stress mod p has
its row in the span of the others mod p, so the frame without it keeps rank mod p = 3j - 6 and stays rigid over Q (exact; no
probability). Controls: octahedron of 12 struts rigid, 0 self-stresses; cube frame of 12 struts 6 flexes; cube with one diagonal per
face (18 struts) rigid; cube with 6 (also 5) square plates rigid; square pyramid (the half-octahedron) 1 flex; per vessel, a negative
control (one outer node left with 2 struts) gives exactly 1 flex.

### B: the frame (bottle units = bars, 12-cap nodes = pin joints)

| vessel | nodes j | struts b | rank (Q = mod p) = 3j - 6 | flexes | self-stresses (= Maxwell excess) | open squares out / in | each surface alone: flexes out / in |
|---|---|---|---|---|---|---|---|
| truncated octahedron t = 4 | 830 | 3,636 | 2,484 | **0** | 1,152 | 96 / 54 | 392 / 270 |
| **truncated octahedron t = 5 (DICTO's 4.4 m)** | **1,334** | **5,856** | **3,996** | **0** | **1,860** | **150 / 96** | **638 / 480** |
| truncated octahedron t = 6 | 1,958 | 8,604 | 5,868 | **0** | 2,736 | 216 / 150 | 944 / 750 |
| truncated octahedron t = 7, 8 | 2,702; 3,566 | 11,880; 15,684 | 8,100; 10,692 | **0** | 3,780; 4,992 | 294 / 216; 384 / 294 | 1,310 / 1,080; 1,736 / 1,470 |
| cuboctahedron t = 2 .. 10 | 54 .. 1,814 | 204 .. 7,596 | = 3j - 6 | **0** | 48 .. 2,160 | t = 10: 600 / 486 | t = 10: 888 / 710 |
| cube box n = 2 .. 8, node- and octahedron-centred | 158 .. 1,742 | 612 .. 6,948 | = 3j - 6 | **0** | 144 .. 1,728 | n = 8: 870 / 672 (node) | n = 8: 966 / 768 (node) |

All 28 vessels are rigid; per-size rows are in logs/rigidity.json. **Answer: B is rigid, pin-jointed, with no bracing.** No diagonal
is needed in any square: every open square (the base of a half-octahedron on the surface, a square pyramid with 1 flex by itself) is
held by the struts of the course round it. Square panels as rigid plates leave it rigid (computed for TO t = 4, 5, 6, CO t = 3, 5,
box n = 2, 4; for the rest it follows, since a plate pinned at 4 nodes of a rigid frame is held) and add only self-stresses.
**Redundancy:** for TO t = 4, 5, 6 every strut lies in a self-stress, so the frame stays rigid after the loss of any one bottle unit
(checked directly on one strut over Q as well). B has 1,860 self-stresses at t = 5: in principle 1,860 struts could go before the count
reaches Maxwell's 3j - 6 = 3,996 (which ones is not settled here).
**Where the rigidity comes from:** each surface alone (outer or inner net of triangles and squares, without the struts between)
flexes heavily: every node inside a flat face can move out of its plane, and every square shears (TO t = 5: 638 flexes outer, 480
inner; mod p values, upper bounds on the flexes, exact over Q at t = 5). The struts between the two surfaces remove all of them.
Fuller's octet truss is rigid in the bulk; a single course of it is already rigid as a closed vessel.

**Rigid nodes (DICTO's 12-cap nodes).** Model: the caps grip the bottle necks so that the struts at a node cannot turn against each
other (welded joints, struts stiff in bending). For welded joints every connected frame has no mechanism at all, so the model says
nothing new for B, which is already rigid with pin joints: the 12-cap nodes add stiffness (bending of the units resists loads
together with their tension and compression) and margin, not rigidity. This model is fair only as far as the friction fit of the
extra neck and the zip ties hold moment; it is not tested here.

### E: the single-bottle skin (one triangulated surface, struts along it, 12-cap nodes; DICTO, 9 Dec)

Octet-native single surfaces with no squares are exactly the polytopes bounded by {111} planes: the regular octahedron (n struts
per edge), the tetrahedron, and the truncated tetrahedra between them (a {111} plane cannot cut an octahedron's corner: all 8 {111}
directions are already its faces). For a closed triangulated surface b = 3j - 6 (Euler), so flexes = self-stresses.

| E surface | nodes | struts | flexes (pin-jointed) | nodes inside faces / on edges / corners |
|---|---|---|---|---|
| octahedron n = 1, 2 | 6, 18 | 12, 48 | **0** | 0 / 0, 12 / 6 |
| octahedron n = 3 .. 8 | 38 .. 258 | 108 .. 768 | 8, 24, 48, 80, 120, 168 | = the flexes / 12(n-1) / 6 |
| **octahedron n = 9 (3.95 m tip to tip at 0.31 m)** | **326** | **972** | **224** | **224 / 96 / 6** |
| truncated tetrahedron edge 2, 4, 6 | 58, 226, 506 | 168, 672, 1,512 | 28, 160, 404 | = the flexes / 18, 54, 90 / 12 |
| tetrahedron edge 6; truncated tetrahedron a = 6, b = 8 | 74; 190 | 216; 564 | 40; 124 | = the flexes |

The octahedron counts check DICTO's: 4n^2 + 2 = 326 nodes, 12n^2 = 972 struts at n = 9. **E is not rigid: exactly one flex per
node inside a flat face** (4(n-1)(n-2) for the octahedron), out of the face's plane; nodes on the polyhedron's edges and corners
carry none. Holding each face-interior node out of plane (1 strut each to a fixed support) makes every E surface rigid, so these
motions are all the flexes. Proof of the lower bound: a flat triangulated region with j nodes, B of them on its rim, has b = 3j - 3 - B
struts and in-plane rank at most 2j - 3, so at least j - B = I self-stresses (one per interior node); self-stresses of a part are
self-stresses of the whole, and flexes = self-stresses on a closed surface. The flexes are first-order only: a face node pushed out
of the plane stretches its struts at second order, so a pin-jointed face carries a load across it only by sagging, like a drum skin.

**(a) Rigid nodes.** With welded joints (the 12-cap node holding the struts at fixed angles) a flat triangulated plate has no
mechanism; its face-interior nodes are then held across the face only by the bending of the bottle units and the moment grip of
the caps, a much softer path than the tension and compression that hold B. So rigid nodes remove E's flexes as mechanisms, but
the faces stay bending-stiff only (stiffness not computed: it depends on the neck fit and the ties).
**(b) Folding with octet struts.** Tetrahedral bumps keep one strut length, but a bump that keeps the face's struts adds 1 node and
3 struts and so leaves b = 3j - 6; since struts never remove a self-stress, **outward bumps on every face triangle leave all 224
flexes** (computed: n = 4: 24, n = 9: 224, with 80 / 360 bumps). Inward tetrahedra are different: the inward apexes are shared, they
are the nodes of the octet course's inner layer. Results at n = 9 (n = 4 in brackets):

| E (octahedron n = 9) plus | extra nodes | extra struts | flexes |
|---|---|---|---|
| outward bumps on every triangle (360) | 360 | 1,080 | 224 |
| inward tetrahedra only (inner nodes, 3 struts per tetrahedron; 288) | 198 | 864 | 80 (n = 4: 0, +18 nodes, +144 struts) |
| **inward tetrahedra + inner struts in one direction (146)** | **198** | **1,010** | **0** |
| the full B course on the same octahedron | 198 | 1,356 | 0 (762 self-stresses) |
| (bound) any additions of k nodes and m struts | k | m >= 3k + 224 | needed for 0 |
| (with fixed supports) one strut per face-interior node | 0 | 224 | 0 |

**Least found:** E at n = 9 becomes rigid with an inner node layer (198 nodes) carrying the inward tetrahedra plus inner struts along
one direction only: +1,010 struts (1,982 in all), against +1,356 for the full B course. That is a second layer, not a fold: no
single-surface fold that keeps the faces' struts can help (the proof above), and a fold that removes them would have to replace
each flat {111} face by a pleated surface with no flat interior node; pleats of two {111} families have a {110} or {100} mean plane,
not {111}, so they do not close an octahedron. Folded single surfaces on {110} or {100} faces are not explored here.

### Comparison (4 m class, 0.31 m struts, 12-cap nodes)

| | B: one octet course (TO t = 5) | E: single surface (octahedron n = 9) | E made rigid (inner nodes, tetrahedra, 1 strut direction) |
|---|---|---|---|
| nodes / struts | 1,334 / 5,856 | 326 / 972 | 524 / 1,982 |
| flexes, pin-jointed | 0 | 224 (one per face node) | 0 |
| self-stresses | 1,860 | 224 | 416 |
| with rigid nodes | rigid; nodes add stiffness | no mechanism; faces held by bending only | rigid |
| any single strut lost | still rigid (checked t = 4, 5, 6) | (not checked) | (not checked) |

**Prior art (sources checked):** Guest and Hutchinson, On the determinacy of repetitive structures, J. Mech. Phys. Solids 51 (2003)
383-391, author copy OPENED (Maxwell's rule, Calladine's s - m = b - 3j + 6; 2D examples; nothing on octet slabs); filed in the
reference library (papers/). Deshpande, Fleck and Ashby, Effective properties of the octet-truss lattice material, JMPS 49 (2001):
link only, not opened (the bulk statement is credited to it). Hutchinson and Fleck, The structural performance of the periodic truss,
JMPS 54 (2006): seen only in a search snippet (a statically determinate double-layer grid derived from the octet truss), not opened.
Maxwell 1864, Cauchy 1813, Dehn 1916, Alexandrov 1950, Calladine 1978: not opened (rules stated as known). Reference library INDEX
searched for rigidity: no source on finite octet-truss slabs or shells. No claim is made that the rigidity of an octet slab or
vessel is new; the exact counts are ours.

**Files:** scripts/rigidity_frame.py (B frame from the exact skin), rigidity.py (B; logs/rigidity.out, rigidity.json, 27 min on the
compute host), rigidity_e.py (E; logs/rigidity_e.out, rigidity_e.json). Both logs print their FINAL line with its control list on
the same line; the scripts now print the control list first and FINAL ok on its own line.
