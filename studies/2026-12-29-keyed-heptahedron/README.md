# Tie 8: the regular heptahedron of #127 as a keyed piece (29 Dec 2026)

DICTO 29 Dec, "tie 8 yes". The tie joins four parked rows of the concordance (exact keying of the RD bridge, 12 Nov; the keying
search, 12 Nov; the Fullerene-Amber Cell as keyed piece, 21 Nov; the search capped by the 48-state bound, 4 Dec; all four wait
for "a new hopeful keyed piece") with #127 (One Piece in Every Diamond Stacking) and the aim "one piece, any stacking".
With Claude (Anthropic). Exact arithmetic throughout (fractions and integers); every run under one minute on the compute host.

**Known.** The piece (Goldberg 1977/1978, 7-XVII: half a rhombohedron; Conway and Torquato 2006: a truncated tetrahedron with a
small tetrahedron glued on) and its regular tiling; that one piece fills every cubic/hexagonal stacking of diamond (#127); that a
rule which sees only finitely many layers cannot force a non-periodic stacking word (aim note, 5 Nov; Radin-Schulman, cited
5 Dec); the chair mechanism (Tsiokos) with Kamenetsky's frame marking and Theorem A; the RD bridge and the 48-state bound (12 Nov).
**New here.** Keys on this one piece: what they can force and what they cannot, per stacking class, with proofs; its states per
site against the bound; the bridge read with this piece as carrier.

## Verdicts

| question | verdict | kind |
|---|---|---|
| 1a cubic stacking forced by one keyed heptahedron | **possible**: a key of 7 bumps and 7 dents has the regular tiling of #127 as its only tiling | proved (Theorem 1) |
| 1a hexagonal stacking forced | **possible**: a key whose only tiling is #127's own all-h tiling (60 degree turn at every plane, proper copies only); also keys for the turn of 180 degrees and for the mirrored turns | proved (Theorem 2, computed table) |
| 1a a mixed periodic word forced (hc, hcc, ...) | **impossible** for every key whose tiling has all pieces alike (Theorem 3) and for every layer-pinned key (Theorem 2); **not decided** beyond those two classes | proved in the classes; obstacle named below |
| 1a a non-periodic word forced (Fibonacci) | **impossible** for every layer-pinned key and for every key whose layers repeat in their own plane (Theorem 4); **not decided** in general: this is the hopeful-piece question itself | proved in the classes; obstacle named below |
| 1b every stacking and nothing else | **possible** in this sense: a key whose tilings are exactly one per c/h word (cores = every diamond stacking, each once). **Impossible** for layer-pinned keys in #127's own sense (a turn of +60 degrees at every h plane and nothing else): the smallest achievable family that contains #127's allows all six turns | proved (Theorem 2, computed table) |
| is it the hopeful keyed piece | **no evidence, and no in the classes settled**: every layer-pinned key admits a periodic tiling. The four rows stay parked | Theorems 2 and 4 |
| 2 states per site against the 48-state bound | **not exceeded.** Per piece 6 with the tiling pinned, 24 if the glued corner is left free (RD: 48). Per RD volume (two pieces): 36 independent states. Free corners give more only as coupled choices (at most 576; torus averages 146 and 116), which no site-by-site recipe can use | exact counts |
| 3 exact keying of the RD bridge with this piece | **applies as a marked set, not as one piece.** The regular tiling is the sheared cube lattice cut in halves, so the chair marking goes over directly: 56 marked heptahedra carry what 7 marked RDs carry, and are strongly aperiodic by Kamenetsky's Theorem A (all layers c). One keyed heptahedron would need 168 states per position and has 6. Exact (bump) keying of the 56: not run, plan below | exact count; transfer argument |

Status: SETTLED for the classes named; the general forcing question stays OPEN (two named obstacles). Nothing here unparks a row.

## Terms, as the earlier studies set them

- **Keyed** (12 Nov, rd-bridge and hopeful-piece): small pyramids on the faces, bumps and dents; two pieces fit when every bump
  sits in a dent of the same class. All copies congruent; mirror copies allowed (as for Chair44) unless stated.
- **Hopeful piece** (12 Nov): one piece whose shape alone, keys included, admits a filling of space and no periodic one.
- **48-state capacity bound** (12 Nov): a keyed RD on its lattice has at most 48 states per site (its 24 turns and their mirror
  images), so no marking that needs more states per site can be relabelled onto one keyed RD site by site.
- **The piece** H: the tetrahedron (0,0,0), (0,3,3), (3,0,3), (3,3,0) with its three outer corners cut at 1/3; 1 hexagon X,
  3 pentagons Q1..Q3, 3 triangles T1..T3; symmetry C3v (6). H = core (truncated tetrahedron) + one corner tetrahedron, so each
  pentagon is a hexagon part (hexQi) and a triangle part (triQi): **10 sub-faces**, and H touches 10 pieces in the regular tiling,
  one per sub-face (computed). The stacking planes of #127 are s = x - y - z = 4m; H touches them with Q1 (top) and T1 (bottom).
- Keyed W is not used anywhere here (dropped for good, 24 Oct).

## The model, and where the proofs stand

A mark is a small scalene triple of labelled points on a sub-face with a sign (bump or dent). Two pieces fit along a contact when
every mark of one meets the same labelled triple of the other with the opposite sign. A scalene triple carries its own frame, so
one mated mark fixes the neighbour completely. Tilings are tilings of space by congruent copies of the plain piece (any tiling,
not only lattice ones) in which all marks mate. Theorems 1 to 4 are proved in this model. Lemma 3 says when solid pyramids behave
like such marks; it is a hand proof and is not machine checked.

**Lemma 1 (odd turns cannot be keyed).** If a neighbour is the image of the piece under a motion that maps the contact patch to
itself with odd order (the mirror image in the contact plane: order 1; a third of a turn: order 3), the patch can carry no mark.
Proof: a bump at p needs a dent of the neighbour at p, so the piece has a dent at the preimage of p; going round the orbit the
signs alternate, and an odd orbit returns to p with the wrong sign. Computed controls (piece_contacts.py): mirror contact, no
key; order-3 contact, no key; order-6 contact, key exists.

**Lemma 2 (pinning).** If every one of the 10 sub-faces carries a mark and every mark has exactly one mate on the piece, then
the piece has at most one tiling up to a motion, and in it a group of motions carries any piece to any other. Proof: a mated
mark fixes the neighbour; so the 10 neighbours of a piece are fixed, then theirs, and so on through a connected arrangement
that already fills space.

**Lemma 3 (solid keys act as marks; hand proof).** Let every bump be a small pyramid with a scalene base, all face angles and
crease angles of all bumps different, the dents their exact complements, and let pi, arccos(1/3) and the crease angles be
linearly independent over the rationals (true for all but countably many heights). Then in any tiling by congruent copies each
bump sits in a dent of its own class, edge on edge. Proof sketch: at a general point of a bump crease with inner angle pi - e
the other pieces must fill pi + e; the angles on offer are arccos(1/3), pi - arccos(1/3), pi, and pi -+ the crease angles of
bumps and dents; by independence the only sum is the one dent crease pi + e. So one piece lies along the whole crease with a
dent crease of the same class; a shift along the crease would push that piece into the bump's owner or leave a second bump
overlapping it, and the scalene facets exclude the reversed position. Control: for the plain piece the same count FAILS, because
its two dihedral angles add to exactly 180 degrees (cos = +1/3 and -1/3, computed): unlike the RD (120 + 120 + 120 only, 12 Nov)
the plain heptahedron has no registration of its own, which is why its planes slide.

## Theorem 1: cubic forced (scripts/piece_contacts.py, results/piece_contacts.*)

In the regular tiling (H + L and 4 - H + L, L spanned by (2,2,0), (2,0,2), (0,2,2)) the 10 contacts of H are: X on X and hexQi
on hexQi of the point-reflected copy (4 contacts; each motion is a half-turn of its patch, order 2), Ti on triQi of a translate
and triQi on Ti of a translate (6 contacts). No contact motion has odd order on its patch, so each can be keyed (Lemma 1).
The closure "a mark forces its mate" from one seed on X, on each hexQi and on each Ti ends with **7 bumps and 7 dents**, at least
one mark on each of the 10 sub-faces, and exactly one mate for every mark (computed, both for point-reflected pairs and for
pairs related by a half-turn, which needs no mirror copies). By Lemma 2 the keyed piece K_reg tiles space in exactly one way,
the regular tiling; its cores are cubic diamond.

## Theorem 2: layer-pinned keys (scripts/stacking_keys.py, results/stacking_keys_i.*, stacking_keys_C2.*)

Class R: the 7 sub-faces inside a layer (X, hexQ2, hexQ3, T2, T3, triQ2, triQ3) carry the pinned key of Theorem 1; the three
stacking sub-faces (hexQ1, triQ1, T1) carry any marks. The in-layer contacts connect the whole layer (computed), so every piece
forces its layer; two layers with disjoint interiors are parallel slabs; so **every tiling is a stack of congruent keyed layers**
and is described by the placement of each layer on the one below. The layer maps to itself by the motion that swaps the two
pieces of a brick, so its top and bottom carry the same marks: no layer can tell "up" from "down".

Placements are named R^k (turn by 60k degrees about a bond axis; k odd = h, k even = c, computed) and R^k m (the mirror-image
keyed layer in the plain position of turn 60k). For a key, the allowed placements are found over ALL motions of the plane, not
only these 12 (a mated scalene mark fixes the motion); in every case found they are among the 12.

Result of the closure search (for each demanded set: add the forced marks until closed or contradictory), two designs
(i: the two pieces of a brick are point reflections; C2: they are half-turns of each other, proper copies only):

| | design i | design C2 |
|---|---|---|
| single placements with no key at all (contradiction) | R1, R3, R5 (the pure turns of 60, 180, 300) | R1m, R3m, R5m |
| single placements forced by a key (one tiling) | R0; R0m, R2m, R4m (all c); R1m, R3m, R5m (all h) | R0, R2, R4 (all c); R0m; R1, R3, R5 (all h) |
| R2 or R4 demanded alone | forces {R0, R2, R4} | each alone |
| achievable allowed sets | 22 | 22 |
| sets with both letters and one tiling per word | {R0,R1m} {R0,R3m} {R0,R5m} {R0m,R3m} {R1m,R4m} {R2m,R5m} | {R0,R3} {R0m,R1} {R0m,R3} {R0m,R5} {R1,R4} {R2,R5} |
| sets whose plain tilings are exactly #127's family | none | none |
| smallest set containing #127's family | {R0,R1m,R2,R3m,R4,R5m} | {R0,R1,...,R5}: all six turns |

Consequences, all proved by the table and the stack structure:
- The set of tilings of a layer-pinned key is A^Z for its allowed set A (each plane chooses freely): the stacking words are
  all-c, all-h, or **every** word. No layer-pinned key forces a word with both letters, periodic or not.
- **Hexagonal forced:** design C2 with A = {R1} has one tiling, the all-h tiling of #127 (turn of 60 degrees at every plane,
  period 6 layers, cores = hexagonal diamond); A = {R3} gives the all-h tiling in which each layer is the mirror image of the
  one below. Design i cannot key a pure turn (Lemma 1: the contact motion has order 3 or 1 on the plane) and forces all-h with
  mirror-image layers instead (R1m, R3m, R5m).
- **Every stacking, each once:** e.g. design C2 with A = {R0, R3} (12 stacking marks with a seed on each stacking sub-face),
  proper copies only: its tilings are in one-to-one correspondence with the c/h words; the cores are exactly the diamond
  stackings along one axis. The piece arrangement is #127's with the turn at successive h planes alternating (+180, -180).
- **#127's own family and nothing else:** not achievable in class R. Allowing "turn 0" and "turn +60" forces the turns of 120
  to 300 as well (the allowed set is a coset of the symmetry group of the mark pattern).
- Every layer-pinned key has a periodic tiling (take one placement at every plane; it has finite order). **No hopeful piece in
  class R.**
- Controls (same code): the key's own placement mates; the same layer slid by (1/7, 1/7, 0) does not; a placement outside the
  set does not; with no stacking marks a slid layer mates (the plain plane is free, as #127 Proposition 1).
- Why 22: the allowed set times a fixed motion is the set of sign-reversing symmetries of the mark pattern, a coset in the
  12-element group of the plane's hexagon pattern. The search did not assume this; it agrees with it.

## Theorem 3: a tiling with all pieces alike has a constant word

Let a layer tiling (free planes s = 4m, layers as in #127, any turns) have a symmetry group that carries every piece to every
other, and let its word have both letters (so the h planes fix the stacking direction, and the planes no piece crosses are
exactly s = 4m: a symmetry maps layers to layers). Take a piece a and the piece b that shares its hexagon; they lie in one layer, a with its pentagon in the top plane, b
with its pentagon in the bottom plane. A symmetry taking a to b keeps the layer and cannot keep its two planes (a pentagon would
go to a triangle), so it swaps them and reverses the word about this layer. This holds at every layer, so w(m+1) = w(m) for
all m, against the two letters. Hence a fully pinned key (Lemma 2: all pieces alike) forces only all-c or all-h; forcing hc or hcc needs pieces in at
least two different roles.

## Theorem 4: layers that repeat in their plane give a periodic tiling

If a keyed heptahedron has a layer tiling in which all keyed layers share a rank-2 lattice of translations, it has a tiling
periodic in three directions. Proof: up to motions that keep that lattice there are finitely many keyed layers; two layers
m < m' are therefore images of each other under such a motion f; repeating the block between them by the powers of f gives a
valid tiling (fit is kept by motions and each layer touches only its two neighbours); f acts on the lattice with finite order,
so a power of f is a translation. This is the known one-dimensional obstruction (aim note 5 Nov; Radin-Schulman), written for
these layers. So a hopeful keyed heptahedron must force layers that do not repeat in their own plane.

## What else the plain piece tiles (scripts/dimers.py, results/dimers.*)

With the cores fixed on cubic diamond, a tiling by the plain piece is a choice, for every core, of one of its four corner
tetrahedra, each tetrahedron taken once: a perfect matching of the core-tetrahedron graph, which is two diamond networks (the
dimer coverings of diamond, a standard model). Any core with any of its four corners is a congruent copy of H (24 placements per
core, computed). Exact counts of coverings of one network on the torus of n x n x n lattice cells: n = 2: 272; n = 3: 7 515 136
(tilings on the torus: the squares, 73 984 and 56 477 269 098 496). The regular tiling is frozen (an alternating path moves
one way along the lattice and never closes; 0 closed paths up to 16 edges), while 18 809 of the first 20 000 coverings at n = 3
contain a ring of three pieces that can be regrouped on its own. So "nothing else" is a large demand: the plain piece has
uncountably many tilings on the cubic cores alone, beside the slides and turns of #127; the pinned keys remove all of them.
Not checked: whether Conway-Torquato or Gabbrielli-Jiao-Torquato state the corner choice; no priority is claimed.

## Question 2: states per site

| count | RD (12 Nov) | regular heptahedron |
|---|---|---|
| placements of the keyed piece on its site, tiling pinned | 48 (24 turns, mirror images) | 6 (3 without mirror copies) |
| same, corner left free (cores fixed) | - | 24 (12) |
| per RD volume = two heptahedra, independent | 48 | 36 |
| per RD volume, corners free | - | at most 576; exact torus averages (2.0152 x 6)^2 = 146 at n = 2, (1.7975 x 6)^2 = 116 at n = 3, coupled by the matching |
| needed by the markings of 12 Nov | CELLFRAME 288, FRAME+EFR (certified) 2160 | the same; per cube 168 (below) |

The bound was about states a site can take independently of its neighbours (a radius-0 recipe). On that count the heptahedron
has fewer than the RD (36 against 48 for equal volume). The corner freedom passes 48 only as choices tied to the neighbours,
and even its raw ceiling 576 is below the 2160 of the certified marking. **The capped search does not resume on this ground.**
The torus averages are finite counts, not a limit.

## Question 3: the RD bridge with this piece (scripts/bridge_hepta.py, results/bridge_hepta.*)

The regular tiling is the lattice of fcc primitive rhombohedra, each cut in two heptahedra through its centre (Goldberg): the
affine image of the cube lattice, stretched along one body diagonal. So a cube of a chair tiling is one rhombohedron = two
heptahedra, and cube faces are rhombohedron faces (each rhombus = a pentagon of one half and a triangle of the other). Unlike
12 Nov no edge RDs are needed: neighbouring cubes meet directly.
- States of a cube in the certified hierarchical tilings: 168 = 7 cells x 24 chair frames (levels 3 and 4, stable).
- Marked RDs for this information: 7 (the RD's 24 turns absorb the frame; control, as 12 Nov). **Marked heptahedra: 56**
  (the heptahedron tiling keeps only the 6 turns that fix the stretched diagonal; the same for each of the four diagonals).
- With the pair rules "only cube pairs that occur": a neighbour inside the chair is forced and keeps the frame (computed), so
  cubes group into whole chairs; the face contacts of chairs seen through cube pairs are the 30 of the hierarchical language,
  inside the certified 44. With the pinned key of Theorem 1 on all 56 (it fixes the regular tiling), every tiling by the 56
  marked heptahedra is a tiling by whole marked chairs with contacts in P*, hence uniquely hierarchical by Kamenetsky's
  Theorem A: strongly aperiodic, as marks with pair rules. All layers stay c; the stacking aim is not touched (as 12 Nov).
- One keyed heptahedron: 168 states are needed at each position; the pinned piece has 6 (24 with a free corner). Not one piece.
- Not done: the 56 as bump shapes with fit = allowed (the exact keying of 12 Nov: split the mark classes until no extra fit is
  left). 12 Nov needed 281 types for its 90; the count for the 56 is unknown.
Credit: mechanism Tsiokos (arXiv 2609.19214); frame marking, certified assignment, Theorem A and the vendored code Kamenetsky
(arXiv 2610.00916), used unchanged from studies/2026-11-12-rd-bridge/scripts/vendor; the sheared copy itself is not claimed.

## Not decided, with the obstacle

1. **A mixed periodic word (hc, hcc) forced by one keyed heptahedron.** Needs a rigid keyed layer whose two sides differ, so
   pieces in two roles (Theorem 3), so marks with more than one mate (Lemma 2). Obstacle: with bump-and-dent keys a contact of
   order 6 on its patch (the only way the two pieces of a brick can differ in role) has three mates, not one (computed control),
   so the layer is no longer pinned by its hexagons; whether the other six in-layer contacts can pin it is a finite search over
   the 36 x 36 role pairs and the mark classes, with a filling test per candidate. Not run.
2. **A non-periodic word forced (the hopeful piece).** By Theorem 4 the key must force layers that never repeat in their plane,
   with 6 states per pinned position (36 per cell of the layer) and rules that come from bump-and-dent fits only. No such rule
   set is known; nothing here supplies one. This is the parked keying search itself.
3. **Lemma 3** is a hand proof. Theorems 1 to 4 do not use it (marking model); it is what turns the marks into solid keys.
4. **#127's own family as the exact set of tilings** for keys outside class R: not decided.

## If DICTO wants item 1 run (a job for the queue, not started)

Purpose: decide whether any key forces hc. Input: the contact motions of results/piece_contacts.json. Steps: (a) for each
pair of roles of the two pieces of a brick (36 x 36 up to the layer's 4 symmetries), close the in-layer marks as in
stacking_keys.py and keep the pairs whose layer has no second filling on tori up to index 8 (SAT, as hunt.py of 12 Nov);
(b) for the survivors, the two-sided version of the placement table of Theorem 2 (top-top, bottom-bottom, top-bottom);
(c) a word is forced when the table leaves one path. Pilot first on the symmetric layers, where the answer is known (table
above). Stop rule: all role pairs done or the deadline, with the best line so far.

## Files

- scripts/geom.py (exact geometry), piece_contacts.py, stacking_keys.py (argument i or C2), dimers.py, bridge_hepta.py
  (argument: the vendor directory of studies/2026-11-12-rd-bridge/scripts).
- results/: piece_contacts.json/.log (FINAL ok), stacking_keys_i.json/.log and stacking_keys_C2.json/.log (FINAL ok; the keys
  with their mark coordinates are in the json), dimers.json/.log (FINAL ok), bridge_hepta.json/.log (FINAL ok).
- Faults found and fixed on the way: a point-in-face test without the coplanarity check; a ring count that took paths round
  the torus for rings (the control "regular tiling has none" caught it); seed marks of two sub-faces landing on each other.

Sources checked: #127 paper and study (2026-12-02-hepta-diamond-stacking); studies 2026-11-12-rd-bridge, 2026-11-12-hopeful-piece,
2026-11-21-amber-keyed, 2026-12-04-star-law, 2026-12-05 (heptahedron-spacefiller, PIT KEY AND FORCING), 2026-12-07-metal-stacking-key,
2026-12-09-keyed-stackings-entry; aim note one piece, any stacking. Not opened: Conway-Torquato 2006, Gabbrielli-Jiao-Torquato 2012,
Goldberg 1977/1978 (cited as #127 cites them).
