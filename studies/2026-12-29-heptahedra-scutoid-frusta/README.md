# The DICTO Heptahedra as Scutoid-Frusta; the fair dice; the print gap (29 Dec 2026)

PURPOSE: tie 2 of DICTO's loose ends (approved 29 Dec 2026, "yes to all six ties"). It joins three loose ends: the parked
frustum paper (Scutoid-Frusta, heptahedra as frusta), the parked printing of the Aequus Vacuus scutoids (0.5 mm gap), and
Cycles of Growth Part III, chapters 10 and 11. DICTO, 29 Dec: "maybe scutoid frusta too", "ties in with fair dice", "growth with
fair dice comes from how many multiple faces, the infinite series and the Japanese numbering system to accommodate the growth".
The ideas and the names (DICTO Heptahedra, Scutoid-Frusta, Aequus, the goroawase names) are DICTO's; computation and proofs with
Claude (Anthropic). Scutoid-Frusta are our geometric formalisation; they are not the biological scutoids of Gómez-Gálvez et al.
(2018), whom we credit.

> **Status box.** Study note, not published. Section 1 is proved (by hand, and checked in exact arithmetic for every piece
> named: 54 checks, FINAL ok). Section 2 is a table of facts read from stored, checked data (14 checks, FINAL ok); nothing in it
> is a new theorem. Section 3 is a status report; no file for printing was made. No prior-art search was made here (the frustum
> paper's own condition, "prior-art check first", is still open). Nothing proposed or submitted anywhere.

## Answer in short

1. **Yes, every one.** Every DICTO heptahedron (the T, C, O, D, I pieces of #126, the 11 piece shapes of the eight convex
   deltahedra, and the piece of any tetrahedron whatever) is a **convex Scutoid-Frustum of type SF 3-5-2.2**: ends a triangle and
   a pentagon, two Y-corners. It is one in exactly three ways: the ends are one of the three pentagons (a wall through the centre
   O) and the small triangle cut at the outer corner opposite that wall. The two ends are always **parallel**, with areas 1 : 7.
   No other pair of faces works; in particular the hexagon (the outer face, the skin) can never be an end.
2. **The fair dice.** No Aequus built so far is made of heptahedra, and none of the Scutoid-Frusta built round Aequi is of the
   heptahedron's type (40 stored cells, 0 kinds with ends 3 and 5). But every Aequus, cut from its centre as in #126, grows in
   whole shells of heptahedra, all of type SF 3-5-2.2: c (n + 1)² pieces in whole shell n, c = the number of cones (40 to 672 for
   the 1232 dice of the picker). Fairness plays no part in this. The Scutoid-Frusta round a die come one per face, so their
   layers hold N, N, N, ... pieces: no sequence. The names: one syllable for each digit of the die's number (table below).
3. **The print gap.** Still open as left on 28 Nov: the page's "0.5 mm" gap measures 0.434 mm in the median and 0.144 mm at the
   narrowest. It can be closed by a file (a corrected set of STL files with a measured-gap table); none was made here. The
   heptahedra have flat walls, so for them the problem does not arise.

## 1. Every DICTO heptahedron is a Scutoid-Frustum

Definition used (settled by DICTO, 25 Nov 2026; study 2026-11-24-scutoid-frusta-enumeration), convex tier: a convex polyhedron
with two disjoint faces chosen as its ends; three edges at every corner; every other face (a lateral face) shares an edge with at
least one end; a corner on neither end is a Y-corner, k their number. Ends need not be parallel. A type is the solid with its
chosen ends; mirror images are one type. The enumeration lists 45 types for end side counts n, m ≤ 8 and k ≤ 2. The convex
tier lies inside the general tier, so a convex Scutoid-Frustum is a Scutoid-Frustum.

The piece (#126, Section 2). T is a tetrahedron with corners O, X₁, X₂, X₃; O is kept; each Xᵢ is cut by the plane parallel to
the opposite face, a fraction cᵢ of the way along the edges from Xᵢ (the DICTO heptahedron: cᵢ = 1/3). Seven faces: three
triangles tᵢ (the cuts), three pentagons Pᵢ (Pᵢ lies in the wall O Xⱼ Xₖ opposite Xᵢ), one hexagon (the face X₁X₂X₃ cut at its
three corners).

**Theorem 1.** Let cᵢ > 0 and cᵢ + cⱼ < 1 for all i ≠ j. Then the piece is a convex Scutoid-Frustum for exactly three choices
of ends: the pentagon Pᵢ and the triangle tᵢ, i = 1, 2, 3. Each has n = 3, m = 5, k = 2 and is of type SF 3-5-2.2. In each,
the two ends are parallel. With cᵢ = 1/3 their areas are in the ratio 1 : 7.

*Proof.* Write points in barycentric coordinates (a₀, a₁, a₂, a₃) of T, a₀ belonging to O. The piece is
{a ≥ 0, a₁ ≤ 1 − c₁, a₂ ≤ 1 − c₂, a₃ ≤ 1 − c₃}: an intersection of half-spaces, so convex. Its corners are O; rᵢ on the edge
O Xᵢ (aᵢ = 1 − cᵢ); and eᵢⱼ on the edge XᵢXⱼ next to Xᵢ (aᵢ = 1 − cᵢ, aⱼ = cᵢ), six of them, all different because
cᵢ + cⱼ < 1. That is 10 corners, and each lies on exactly three of the seven planes (O on a₁ = a₂ = a₃ = 0; rᵢ on
aⱼ = aₖ = 0 and aᵢ = 1 − cᵢ; eᵢⱼ on a₀ = aₖ = 0 and aᵢ = 1 − cᵢ): three edges at every corner. The faces are
tᵢ = {rᵢ, eᵢⱼ, eᵢₖ}, Pᵢ = {O, rⱼ, rₖ, eⱼₖ, eₖⱼ} and the hexagon, the six eᵢⱼ.
Which faces are disjoint. The hexagon shares the edge eᵢⱼeᵢₖ with tᵢ and the edge eⱼₖeₖⱼ with Pᵢ: it touches all six other
faces, so it cannot be an end. Two pentagons share the edge O rₖ. tᵢ and Pⱼ (j ≠ i) share the edge rᵢeᵢₖ. The only disjoint
pairs are therefore (tᵢ, tⱼ) and (tᵢ, Pᵢ).
(tᵢ, tⱼ) fails: the third triangle tₖ shares no edge with either.
(tᵢ, Pᵢ) passes: the five lateral faces are the hexagon, Pⱼ, Pₖ, tⱼ, tₖ, and each shares an edge with Pᵢ.
The corners on neither end are eⱼᵢ and eₖᵢ: k = 2 (the points where the cuts tⱼ and tₖ stop, on the two edges that run up to Xᵢ).
The lateral faces have 6, 5, 5, 3, 3 sides. There are two types with n = 3, m = 5, k = 2; their lateral faces have sides
3 4 4 5 6 (SF 3-5-2.1) and 3 3 5 5 6 (SF 3-5-2.2). So the type is SF 3-5-2.2: read from the triangle end, two faces start
(tⱼ and tₖ), one face (the hexagon) apart. Proposition 1 of the enumeration study agrees: lateral faces (3 + 5 + 2)/2 = 5, of
which (3 + 5 − 2)/2 = 3 meet both ends (the hexagon, Pⱼ, Pₖ).
Parallel ends: tᵢ lies in the plane aᵢ = 1 − cᵢ and Pᵢ in the plane aᵢ = 0. Areas: tᵢ is the wall triangle O Xⱼ Xₖ scaled by
cᵢ, and Pᵢ is that wall triangle less two corners scaled by cⱼ and cₖ; at a third, 1/9 and 7/9 of the wall. ∎

So in each reading the heptahedron is a **frustum with two base corners cut**: the frustum of the pyramid with apex Xᵢ over the
wall O Xⱼ Xₖ, cut at a third from the apex (26/27 of T), less the two corners at Xⱼ and Xₖ (1/27 each): 24/27 = 8/9 of T, the
volume of #126. It is not a frustum in the classical sense (k = 0), because the two corner cuts stop between the ends.

Nothing in the proof uses the shape of T, so the theorem holds for every piece of #126 (its table of 39 pieces included), for the deltahedra
pieces, and for any centre. It holds for every cut with cᵢ + cⱼ < 1, not only for a third; the third is what makes the piece
fill space (#126 Proposition 4), not what makes it a Scutoid-Frustum.

**Piece by piece** (scripts/hepta_sf.py, results/hepta_sf.json; each piece built from its tetrahedron in exact coordinates,
convex hull taken, all 21 pairs of faces tried as ends, every reading named by a canonical code against the 45 stored types):

| Piece | pieces checked | convex, three edges at every corner | readings | type of each | ends parallel | readings that differ in shape |
|---|---|---|---|---|---|---|
| any tetrahedron (its own coordinates) | 1 | yes | 3 | SF 3-5-2.2 | yes | (depends on T) |
| #126 T, the tetrahedron's heptahedron | 4 | yes | 3 | SF 3-5-2.2 | yes | 1 |
| #126 C, the cube's | 24 | yes | 3 | SF 3-5-2.2 | yes | 2 |
| #126 O, the octahedron's | 8 | yes | 3 | SF 3-5-2.2 | yes | 1 |
| #126 D, the dodecahedron's | 60 | yes | 3 | SF 3-5-2.2 | yes | 2 |
| #126 I, the icosahedron's (Cleo-Icos) | 20 | yes | 3 | SF 3-5-2.2 | yes | 1 |
| triangular bipyramid J12 | 6 | yes | 3 | SF 3-5-2.2 | yes | 2 |
| pentagonal bipyramid J13 | 10 | yes | 3 | SF 3-5-2.2 | yes | 2 |
| snub disphenoid J84, shape 1 (8 faces) and shape 2 (4 faces) | 12 | yes | 3 | SF 3-5-2.2 | yes | 2 and 2 |
| triaugmented triangular prism J51, shape 1 (2 faces) and shape 2 (12 faces) | 14 | yes | 3 | SF 3-5-2.2 | yes | 1 and 2 |
| gyroelongated square bipyramid J17, shape 1 (8 faces) and shape 2 (8 faces) | 16 | yes | 3 | SF 3-5-2.2 | yes | 1 and 2 |
| deltahedra tetrahedron, octahedron, icosahedron (= #126 T, O, I) | 4, 8, 20 | yes | 3 | SF 3-5-2.2 | yes | 1 |

"Readings that differ in shape": the three readings are carried into one another by the symmetries of the piece. A piece over a
regular pyramid (three equal centre-to-corner distances and an equilateral face: T, O, I, J51 shape 1, J17 shape 1) has one
reading up to symmetry; every other piece here has one mirror plane and two: the end pair across the mirror, and the pair of
readings the mirror exchanges. The type is the same in all. Fields: ℚ for T, C, O; ℚ(√5) for D, I; the deltahedra in the fields
of study 2026-12-29-deltahedra-heptahedra.

**Cutting the corners of a tetrahedron one at a time** (same script; cuts at a third):

| corners cut | solid | readings as a convex Scutoid-Frustum |
|---|---|---|
| 0 | tetrahedron | none (no two faces are disjoint) |
| 1 | triangular frustum, 5 faces | SF 3-3-0, once (a frustum, k = 0) |
| 2 | 6 faces, 8 corners, sides 3 3 4 4 5 5 | SF 3-4-1 twice and SF 3-3-2 once: this is the smallest proper Scutoid-Frustum of the enumeration study |
| 3, O kept | the heptahedron | SF 3-5-2.2, three times |
| 4 | truncated tetrahedron | n = 3, m = 6, k = 3, four times (outside the 45-type table, which stops at k = 2) |

So the DICTO heptahedron is the smallest proper Scutoid-Frustum with one more corner cut.

**Proposition 2 (the layers).** In the space-filling of #126 (Corollary 2; coordinates s₁, s₂, s₃ along the steps
aᵢ = (2/3)(Xᵢ − O)) the pieces are H + n and H′ + n, n a whole-number triple, H = {0 ≤ sᵢ ≤ 1, s₁ + s₂ + s₃ ≤ 3/2}, H′ the other
half of the unit cell. For each i, the two ends of the i-th reading of H + n and of H′ + n lie in the planes sᵢ = nᵢ and
sᵢ = nᵢ + 1. So for each of the three directions the filling is a stack of layers nᵢ ≤ sᵢ ≤ nᵢ + 1, every layer filled by
Scutoid-Frusta that each reach from one face of the layer to the other, with a pentagon on one face and a triangle on the other
(H: pentagon below, triangle above; H′: the reverse).
*Proof.* The faces of H in the planes sᵢ = 0 and sᵢ = 1 are Pᵢ and tᵢ (Theorem 1 with sᵢ = (3/2)aᵢ); H′ is the point reflection
of H in the centre of the cell, which exchanges the two planes. ∎ (Checked exactly: the ends of the three readings of H and of
H′ are exactly their faces in the planes sᵢ = 0 and sᵢ = 1.)
The same holds inside each cone of a build round a solid (#126 Theorem 7: moved pieces and window pieces are the two halves of
the cells of one lattice in that cone). The layers are parallel to the cone's three walls; they are **not** the shells. The
shells run from the centre to the skin, and that direction is not a reading: the skin face is the hexagon, which touches every
other face (Theorem 1), and the centre end would be the single corner O.

**Space-filling type.** By #126 Corollary 2 the piece fills space with its point reflection, which is the piece itself or its
mirror image; mirror images are one type. So SF 3-5-2.2 joins the types of the 45 known to fill space alone (the enumeration
study lists SF 3-3-0, 4-4-0, 5-5-0, 6-6-0 and 4-4-2.3). The space-filling itself is not new: Goldberg (1978) for the halves of
a parallelepiped, Conway and Torquato (2006) for the regular piece, #126 for the family; new here is only the reading of these
pieces as Scutoid-Frusta, the count of readings, and the layers.

Controls (all as expected). Must pass: the 45 stored types re-read, ids as in the stored list, the codes written here pairwise
different; the five "same solid, other ends" groups of the enumeration study found again; triangular prism SF 3-3-0; cube
SF 4-4-0 three times; pentagonal prism SF 5-5-0 once and SF 4-4-2.3 five times (as in the enumeration study); the regular
dodecahedron n = m = 5, k = 10, six times; the piece built a second way, from its seven planes; cuts 1/4, 2/5, (1/2, 1/4, 1/4),
(1/10, 1/5, 3/5): SF 3-5-2.2 three times each. Must fail, and do: the hexagon as an end; two cut triangles as ends ("lateral
face meets no end"); the uncut tetrahedron; the three corners cut at a half (the cuts meet, corners with four edges); the
octahedron (four edges at every corner); the icosahedron (no pair of faces passes even without the three-edge rule).

## 2. The fair dice (Aequi): facts

Sources: #112 (the Aequi); study 2026-11-24-aequi-numberings (names, face lattices of the 1232 dice of the picker); study
2026-11-24-aequi-vacuus-scutoids (the Scutoid-Frusta built round dice). scripts/aequi_facts.py, results/aequi_facts.json.

**(a) Is any Aequus built from heptahedra, or from pieces of the heptahedron's type? No, not so far.** The Scutoid-Frusta of the
Aequus work are the pieces of the space between a die and a mould round it, or between a core and a die, one piece for each face
of the die; they are not pieces of the die. In the 40 stored cells (24 dice-in-mould cells of 8 dice, the layers from the C116
core to Minana No.377, the pentakis and fullerene cores) the ends have from 3 to 11 sides and 0 to 4 Y-corners; no kind has
ends 3 and 5 with two Y-corners, so none is of type SF 3-5-2.2, convex or not. The piece kinds with a triangle end are 3 → 3
(frusta) and 3 → 6 with three Y-corners (not convex).

**(b) Every Aequus grows by heptahedra.** #126 Theorem 7 needs only a convex solid cut from an inner point into tetrahedra. Cut
a die from its centre as #126 cuts the cube and the dodecahedron: a triangle face gives one tetrahedron, a face with s > 3 sides
gives s (centre, a point inside the face, two ends of an edge). Then the die has c cones, every piece is a heptahedron of type
SF 3-5-2.2 (Theorem 1), whole shell n holds c (n + 1)² pieces and the filled build of depth n holds c (n + 1)(n + 2)(2n + 3)/6.
Counts for the 1232 dice (whole numbers from the stored face lattices; V − E + N = 2 checked for every die):

| | value |
|---|---|
| faces N | 10 to 122 |
| dice with three edges at every corner | 1043 of 1232 (for these E = 3N − 6) |
| dice with at least one triangle face | 147 |
| cones c | 40 to 672; c = 2E when the die has no triangle face |

| die | N, V, E | cones c | pieces per whole shell, n = 0, 1, 2, 3, 4 |
|---|---|---|---|
| I (No.1), Aequus DI-32 | 32, 60, 90 | 180 | 180, 720, 1620, 2880, 4500 |
| Go (No.5), Aequus CO-14 | 14, 24, 36 | 72 | 72, 288, 648, 1152, 1800 |
| Mui (No.61), Aequus TRT-16 | 16, 28, 42 | 76 | 76, 304, 684, 1216, 1900 |
| Minana (No.377) | 60, 116, 174 | 348 | 348, 1392, 3132, 5568, 8700 |
| Inimini (No.1232) | 110, 216, 324 | 648 | 648, 2592, 5832, 10368, 16200 |

What this does and does not say. The growth uses convexity only; fairness is not used, and an unfair die with the same faces
grows with the same counts. The sequences are c times the squares and c times the square pyramidal numbers: the same form as
for the Platonic solids and deltahedra, with a new multiplier for each die; they were not searched in the OEIS here and nothing
is proposed. The corner counts follow from the 24 Dec formula c(9n² + 15n + 5)/2 + 2r (c cones, r rays; here r = V + the number
of faces that are not triangles), proved in study 2026-12-24-heptahedra-shell-distances; they were not recounted for dice here.
Not counted: how many different piece shapes each die needs. Obstacle: the shapes depend on the point chosen inside each face,
which #126 fixes only for regular faces (the Penta-die study took the mean of the face's corners), and the dice have 60-digit
depths, not closed forms, so equal shapes must come from the die's symmetry (orbits of face-and-edge pairs), not from comparing
lengths.

**(c) Does growth of an Aequus by its Scutoid-Frusta give sequences? Only constant ones.** Every construction of the Aequus study
gives one piece for each face of the die in each layer: the die in a mould, N pieces; the three nested layers from the C116 core
to Minana, 60, 60, 60; the Vacuus cut (the cones over the faces, cut off by the mould), N frusta of type SF s-s-0 where the
outer end is flat. Shell after shell this is N, N, N, ...; the running total is N times the number of layers.

**(d) The names and the count.** Rule (approved by DICTO 24 Nov 2026): the die's number read digit by digit in goroawase
syllables, 0 o/re/maru, 1 i/hi, 2 ni/fu, 3 mi/sa, 4 yo/shi, 5 go/ko, 6 mu/ro, 7 na, 8 ya/ha, 9 ku; the first reading, or the
second when the first would repeat the syllable just before. Facts (checked: the rule gives all 1232 stored names; for every
number from 1 to 1,000,000 the name has one syllable for each digit and no two numbers share a name):

| syllables | die numbers | how many numbers | dice named so far | letters | first and last name |
|---|---|---|---|---|---|
| 1 | 1 to 9 | 9 | 9 | 1 to 2 | I, Ku |
| 2 | 10 to 99 | 90 | 90 | 2 to 5 | Io, Kuku |
| 3 | 100 to 999 | 900 | 900 | 3 to 7 | Iore, Kukuku |
| 4 | 1000 to 9999 | 9000 | 233 (to Inimini, No.1232) | 4 to 10 | Ioreo, Kukukuku |
| 5 | 10,000 to 99,999 | 90,000 | 0 | 5 to 12 | Ioreore, Kukukukuku |
| 6 | 100,000 to 999,999 | 900,000 | 0 | 6 to 15 | Ioreoreo, Kukukukukuku |

- A die with number n has ⌊log₁₀ n⌋ + 1 syllables: one more syllable for every ten times more dice.
- The rule never produces "maru"; it uses 18 syllables. No one of them begins another, so a name splits into syllables in one
  way only, and the syllables of different digits are different: the number can always be read back from the name. Every
  whole number has a name, so the names never run out as the list of dice grows.
- 271 of the 1232 names use a second reading (a digit repeated).
- The names follow the die's number in the list, not its number of faces N.

## 3. Printing the Aequus Vacuus Scutoid-Frusta (0.5 mm gap): status

What exists: the Hollow-straw page of the app gives two files for the C116 core in Minana (No.377): the core, and the 60 straws,
in millimetres for a chosen die size, with a gap chosen from 0, 0.1, 0.2, 0.3, 0.5 mm. Each straw is built from its face polygon
at every frame of the transformation, shrunk by half the gap inside its own plane, the polygons then joined.
What was measured (28 Nov 2026, on the files the page writes): set 0.2 mm gives a true wall-to-wall gap of 0.172 mm in the
median, 0.123 mm at the 5% point, 0.055 mm at the narrowest; set 0.5 mm gives 0.434, 0.307 and 0.144 mm; about 30% of the wall
points lie below 0.8 of the set gap.
Why: the shrink is measured in the plane of the moving face, but the wall is swept slanting to that plane, so the distance
between two walls, measured square to the wall, is smaller wherever the wall slants.
What remains: (1) either shrink each side of each polygon by half the gap divided by the sine of the wall's slant at that side,
or keep the files and name the settings by their measured median; DICTO's choice, not made. (2) the print itself.
Can it be closed by a file? Item (1), yes: the two STL files (the core; the 60 straws) with the corrected shrink, with a table of
the measured gap (median, 5% point, narrowest) to show that the set value is reached; the page's own geometry and the 28 Nov
measurement are all it needs. Not made here: it changes the app's output, and the row was parked by DICTO ("app first"). Item (2)
cannot be closed by a file; the row's condition, a print run of Aequus dice, stays DICTO's.
The tie with Section 1: a heptahedron is convex with seven flat faces, so moving each face plane inward by half the gap gives
exactly the set gap between every two facing walls, and the shrunk piece is again of type SF 3-5-2.2 (a tetrahedron cut by
planes parallel to its faces, Theorem 1). The slant problem belongs to the swept walls of the straws only.

## For the frustum paper and for Part III, chapter 11

- Core of the frustum paper: Theorem 1 with its proof; the table of corner cuts (frustum, smallest proper Scutoid-Frustum,
  heptahedron, truncated tetrahedron); Proposition 2 (layers in three directions); SF 3-5-2.2 as a type that fills space alone,
  with the credits above.
- Part III, chapter 11: the same, stated for the pieces of the book. One point of the outline needs DICTO's eye: the outline
  says "growth as in the tissues where scutoids were first seen". What is proved here is different: the layers of Scutoid-Frusta
  lie across each cone, parallel to its walls, and the direction of growth (centre to skin) is not a Scutoid-Frustum reading of
  the piece.
- Part III, chapter 10: Section 2 (b) and (d) as they stand; (a) and (c) say what the fair dice do not give.

## Method and files

Exact arithmetic throughout Section 1: rational numbers and the number fields of study 2026-12-29-deltahedra-heptahedra
(scripts/field.py, solids.py, used unchanged); signs of non-zero field elements from a 60-digit evaluation as there. The
canonical code (corner, edge, face flags; mirror images and exchange of ends allowed) was written here and does not use the
enumeration study's own code; it reproduces that study's ids and groups. Section 2 uses whole numbers only.
Runs (compute host, single core): hepta_sf.py 11 s, 54 checks, FINAL ok; aequi_facts.py under a minute, 14 checks, FINAL ok.
- scripts/hepta_sf.py → results/hepta_sf.json (every piece, every control, every check).
- scripts/aequi_facts.py → results/aequi_facts.json (names table; N, V, E, cones, rays of all 1232 dice; kinds of all stored cells).
Both scripts read the sibling studies named above from the same studies folder.

Sources. #126 The DICTO Heptahedra (Section 2, Corollary 2, Propositions 3 and 4, Theorem 7); study
2026-11-24-scutoid-frusta-enumeration (definition, Proposition 1, the 45 types); study 2026-12-29-deltahedra-heptahedra;
#112 Fair Dice, The Aequi; studies 2026-11-24-aequi-numberings, 2026-11-24-aequi-vacuus-scutoids, 2026-12-05-penta-die-heptahedra,
2026-12-24-heptahedra-shell-distances; the Hollow-straw page of the app (its STL code, read only). L. Gómez-Gálvez et al., Nat.
Commun. 9, 2960 (2018), for the scutoid of biology (as read in the enumeration study; not re-read here). M. Goldberg (1978)
and J. H. Conway, S. Torquato (2006) as cited in #126 (not re-read here).

Not done. Prior-art search (whether cut tetrahedra or these space-fillers have been read as scutoids or prismatoids with
Y-corners before); the number of piece shapes of each Aequus (obstacle in 2 (b)); corner counts recounted for dice; OEIS
searches for the dice multipliers; unions of pieces read as Scutoid-Frusta (for example a piece with its window piece is a
parallelepiped, SF 4-4-0); the corrected STL files; any figure.
