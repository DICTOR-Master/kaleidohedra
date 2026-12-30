# Deltahedra through their heptahedra: pieces, Dehn invariants, shells, counts (29 Dec 2026)

PURPOSE: test two ideas of DICTO (29 Dec 2026) on the eight convex deltahedra. His words: "is it so that many non Dehn
invariant zero shapes could be made to expand and fill space through their heptahedra" and "there may be some new sequences for
deltahedra such as double ended tetrahedra etc". The ideas are DICTO's; computation and proofs with Claude (Anthropic).
Nothing here is proposed or submitted; sequence candidates only.

Construction: #126 The DICTO Heptahedra, unchanged (its Theorems 7 and 8, Proposition 4, Corollary 2): the solid is cut from a
centre O into one tetrahedron T = (O, X1, X2, X3) per triangular face; the piece H(T) is T with its three outer corners cut at a
third; pieces move by the steps (2/3)(Xi - O); whole shell n = the moved pieces with n1 + n2 + n3 = n together with the turned
window pieces H'(T) at m1 + m2 + m3 = n - 1 (H' = the point reflection of H in the centre of its parallelepiped).
The eight solids: tetrahedron, triangular bipyramid (J12, the double-ended tetrahedron), octahedron, pentagonal bipyramid (J13),
snub disphenoid (J84), triaugmented triangular prism (J51), gyroelongated square bipyramid (J17), icosahedron. That these are all
the convex deltahedra: Freudenthal and van der Waerden (1947); the J numbers and names: Johnson (1966). The tetrahedron,
octahedron and icosahedron are the controls: they are #126's own builds and had to come out as before (they did, below).

## Answer in short

1. YES to the first idea, for all eight and beyond: every piece has Dehn invariant exactly 0 whatever the solid, while all eight
   solids have Dehn invariant not zero (proved exactly), so none of the eight fills space by itself; their builds fill all of
   space, not only a cone region. This is #126 Proposition 4 and Theorem 7 applied; the new part is the eight exact Dehn
   invariants, the piece shapes, and the checks.
2. One tile is enough for five of them (tetrahedron, both bipyramids, octahedron, icosahedron); the other three need two shapes,
   and no other choice of centre can reduce that to one (proved). Every piece of all eight has a mirror plane: no left and right
   forms anywhere, and every window is filled by the cone's own piece, turned.
3. The piece and corner counts depend only on the number of faces F (proved formulas); the piece counts are known sequences
   (F n^2), the corner counts and the distance counts are not in the OEIS.

## 1. The builds, centre, piece shapes

Centre: for each of the eight solids the symmetry group fixes exactly one point, the centroid of the vertices; that point is O
(checked exactly: the centroids of all vertex orbits coincide). It lies strictly inside. For the three solids whose faces are
not all alike the cones differ, as listed.
Lemma (shape of a piece). The tip of H(T) is its only corner where three pentagons meet, and the three edges from it have lengths
(2/3)|O Xi|; the face X1 X2 X3 is equilateral. So two pieces are congruent exactly when their triples of centre-to-corner
distances agree, and a piece has a mirror plane exactly when two of its three distances are equal (the plane through O, the third
corner and the midpoint of the opposite side). A piece with three different distances would be handed.

| Solid | V, E, F | symmetry (order) | face orbits | piece shapes | faces per shape | centre-to-corner distance^2 / edge^2 per shape |
|---|---|---|---|---|---|---|
| tetrahedron (control) | 4, 6, 4 | Td (24) | 4 | 1 | 4 | (3/8, 3/8, 3/8) |
| triangular bipyramid J12 | 5, 9, 6 | D3h (12) | 6 | 1 | 6 | (1/3, 1/3, 2/3): two girdle corners, one apex |
| octahedron (control) | 6, 12, 8 | Oh (48) | 8 | 1 | 8 | (1/2, 1/2, 1/2) |
| pentagonal bipyramid J13 | 7, 15, 10 | D5h (20) | 10 | 1 | 10 | ((5+√5)/10, (5+√5)/10, (5−√5)/10): two girdle corners, one apex |
| snub disphenoid J84 | 8, 18, 12 | D2d (8) | 8 + 4 | 2 | 8 and 4 | (a, a, b) and (a, b, b), a = 0.457744..., b = 0.864547... |
| triaugmented triangular prism J51 | 9, 21, 14 | D3h (12) | 2 + 6 + 6 | 2 | 2 and 12 | (7/12, 7/12, 7/12) and (7/12, 7/12, 7/12 + √6/6) |
| gyroelongated square bipyramid J17 | 10, 24, 16 | D4d (16) | 8 + 8 | 2 | 8 and 8 | (c, c, c) and (c, c, c + 2^(1/4)/2), c = 1/2 + √2/8 |
| icosahedron (control) | 12, 30, 20 | Ih (120) | 20 | 1 | 20 | ((5+√5)/8, three times) |

(Snub disphenoid: a = (2 − q)/4 and b = (1 + s²)/4 with q the positive root of 2x³ + 11x² + 4x − 1 and s² = (1 − q)/(2q).)
- Bipyramids: all faces are equivalent (one face orbit), so one tile; it is not a regular pyramid (apex and girdle lie at different
  distances from O) but it has a mirror plane.
- J51: three face orbits but only two shapes: the 6 + 6 faces of the three added pyramids give the same piece.
- All 11 shapes have a mirror plane (in each, two distances are equal). Mirror forms: none.
- Any centre (proved; the count of shapes cannot be reduced): if one cone shape, mirror images allowed, served a whole solid from
  some inner point, the distances from that point would mark the vertices so that every face shows the same marks: all equal (a
  circumscribed sphere), or exactly one odd corner in every face, or three different marks in every face. J84, J51 and J17 have no
  circumscribed sphere and no such marking (all markings listed by machine: 0 and 0 for each). So these three need two shapes from
  ANY centre. (For the bipyramids the marking "apex odd" is the one realised by O.)
- Earlier count, agreed: the 1 Dec note in studies/2026-11-30-heptahedron-spacefiller lists 8 heptahedra from the five deltahedra
  that are not Platonic (1, 1, 2, 2, 2).

## 2. Dehn invariants

Solids. All edges have one length l, so D(solid) = l ⊗ S with S the sum of the dihedral angles over the edges, and D = 0
exactly when S is a rational multiple of π, that is when exp(2iS) is a root of unity. exp(2iS) was formed exactly in the solid's
coordinate field with i adjoined (degree d over ℚ) and all powers k with φ(k) ≤ d were tested: none is 1. Second proof for each:
2cos(2S) has a minimal polynomial with leading coefficient other than ±1, so it is not an algebraic integer.
α = arccos(1/3).

| Solid | S (sum of dihedral angles over the edges), exact | modulo πℚ | D |
|---|---|---|---|
| tetrahedron | 6 arccos(1/3) | 6α | ≠ 0 |
| triangular bipyramid J12 | 6 arccos(1/3) + 3 arccos(−7/9) | 12α | ≠ 0 |
| octahedron | 12 arccos(−1/3) | −12α | ≠ 0 |
| pentagonal bipyramid J13 | 5 arccos((4√5 − 5)/15) + 10 arccos(−√5/3) | not reduced | ≠ 0 |
| snub disphenoid J84 | 6 arccos((4q − 1)/3) + 8 arccos(−3q − 2q²/3) + 4 arccos(−(1 + 11q + 2q²)/3) | not reduced | ≠ 0 |
| triaugmented triangular prism J51 | 12 arccos(−1/3) + 6 arccos(−√6/3) + 3 arccos(−1/6 − √6/3) | −18α | ≠ 0 |
| gyroelongated square bipyramid J17 | 8 arccos(−1/3) + 8 arccos((1 − 2√2)/3) + 8 arccos((1 − 2·2^(1/4) − √2)/3) | no whole multiple kα, \|k\| ≤ 30 | ≠ 0 |
| icosahedron | 30 arccos(−√5/3) | not reduced | ≠ 0 |

(Angles in degrees: 70.529; 70.529 and 141.058; 109.471; 74.755 and 138.190; 96.198, 121.743, 166.441; 109.471, 144.736, 169.471;
109.471, 127.552, 158.572; 138.190.)
So none of the eight is a space-filler by itself: a polyhedron that tiles space has Dehn invariant zero (Debrunner, as cited in
#126 [5]). Combinations can be zero: octahedron + 2 tetrahedra (the classical honeycomb; control, passes), and by the table
D(J12) = 2 D(T) = −D(O), D(J51) = −3 D(T) for equal edges. Zero is necessary for filling space, not sufficient.
Controls: cube and triangular prism give a root of unity (Dehn 0, pass); octahedron + 1 tetrahedron does not (must fail, fails).

Pieces. D(H(T)) = 0 for every tetrahedron T (#126 Proposition 4: the three corners cut off are copies of T at scale 1/3, and the
Dehn invariant is additive and scales with length, so D(H) = D(T) − 3 · D(T)/3; also Proposition 3: H and its point reflection
make a parallelepiped). Checked exactly here for each of the 11 shapes, from the piece's own corners: its 15 edges fall into
classes of parallel edges with dihedral angles θ or π − θ, the lengths in a class are rational multiples of one length, and the
signed sum of those multiples is 0 in every class (3 to 6 classes per shape). Controls that fail as they must: the corners cut at
a quarter (sums ±1/3, ±1/2), the uncut tetrahedron (sums ±1).
Consequences. (i) All pieces of all eight builds have Dehn invariant 0, so does every body (the F pieces round O) and every
filled build. (ii) The Dehn invariant of the solid sits wholly in the 3F corners that are cut off: they are copies of the cones
at scale 1/3, three per cone, and 3 · (1/3) Σ D(T) = Σ D(T) = D(solid). (iii) In the five one-tile solids every cone has
D(T) = D(solid)/F ≠ 0, so by #126 Proposition 4 equal cuts must be a third. For the two-shape solids only the sum
F1 D(T1) + F2 D(T2) = D(solid) ≠ 0 is known, so at least one of the two cones has D ≠ 0; which, was not decided (it needs the
rational independence of the edge length and the centre-to-corner distances; outside the question, since the pieces are 0 anyway).

## 3. Do the shells close?

YES for all eight, with no obstruction. Proof: #126 Theorem 7 needs only a convex solid cut from an inner point (its remark:
"convexity is used only for the disjointness of the cones"); the hypotheses were checked exactly for each solid (convex, all
vertices on the hull, O strictly inside every face plane). In each cone the moved pieces and the turned window pieces are the two
halves of the cells of one lattice, so the windows of every shell are filled exactly, with no overlap, at every depth.
Which piece fills the window: H'(T), the point reflection of H(T). Since every one of the 11 shapes has a mirror plane, H'(T) is
H(T) itself turned (#126 Corollary 2): a half-turn about the line through the centre of the parallelepiped parallel to the side
of the face that joins the two corners at equal distance. So each cone's windows are filled by that cone's own piece. For the
octahedron and the icosahedron (centrally symmetric) it is also a translate of the opposite cone's piece (#126 Theorem 7(d)); the
other six solids are not centrally symmetric (checked).
Neighbouring cones: on every wall the two cones show exactly the same faces (pentagons of the moved pieces, small triangles of the
window pieces), for the filled build of depths 0 to 6 and for each whole shell 0 to 6 alone, all walls of all eight solids
(checked by exact corner sets; control: a neighbour without its window pieces does not match from depth 1). So the fill is face to
face across the walls, as in #126 Theorem 8, whose statement (skin n has the network of the dual of the surface with each
triangle cut into (n + 1)² triangles) therefore holds for all eight; the networks themselves were not rebuilt here.

## 4. Counts and the OEIS

All counts below depend only on F (with E = 3F/2, V = F/2 + 2), not on the solid's shape.
Proved formulas (n = whole shell, or depth of the filled build; n ≥ 0 unless said):
- pieces of whole shell n: F (n + 1)²; by shape: (faces of that shape) × (n + 1)² (#126 Theorem 7(b));
- pieces of the filled build of depth n: F (n + 1)(n + 2)(2n + 3)/6;
- corners of whole shell n: F (9n² + 15n + 7)/2 + 4 for n ≥ 1, and 7F/2 + 3 for n = 0 (the 24 Dec formula
  c(9n² + 15n + 5)/2 + 2r of studies/2026-12-24-heptahedra-shell-distances, proved there for any number c of cones and r of rays;
  here c = F, r = V);
- corners of the filled build of depth n: F (8n³ + 51n² + 85n + 42)/12 + 2n + 3. Proof: with corners written as whole-number
  triples u (point O + Σ (ui/3)(Xi − O)), the corners in one closed cone number c(n) = (4n³ + 39n² + 89n + 60)/6 (pyramids study,
  PROOFS.md, its pyramid of n + 1 layers); on one closed wall they are the points (even, even) with half-sum ≤ n + 1 and the points
  (2a + 2, 2b + 1), (2a + 1, 2b + 2) with a + b ≤ n, the window corners adding none: w(n) = (n + 2)(3n + 5)/2; on one ray
  0, 2, ..., 2n + 2: n + 2 points. A corner inside a cone lies in one cone, inside a wall in two cones and one wall, on a ray in as
  many cones as walls and in one ray, and O in F cones, E walls and V rays (F − E + V = 2), so the total is
  F c(n) − E w(n) + V (n + 2) − 1.

| Solid (F) | pieces per whole shell | pieces, filled build | corners per whole shell | corners, filled build |
|---|---|---|---|---|
| tetrahedron (4) | 4, 16, 36, 64, 100, 144 | 4, 20, 56, 120, 220, 364 | 17, 66, 150, 270, 426, 618 | 17, 67, 167, 333, 581, 927 |
| triangular bipyramid (6) | 6, 24, 54, 96, 150, 216 | 6, 30, 84, 180, 330, 546 | 24, 97, 223, 403, 637, 925 | 24, 98, 247, 495, 866, 1384 |
| octahedron (8) | 8, 32, 72, 128, 200, 288 | 8, 40, 112, 240, 440, 728 | 31, 128, 296, 536, 848, 1232 | 31, 129, 327, 657, 1151, 1841 |
| pentagonal bipyramid (10) | 10, 40, 90, 160, 250, 360 | 10, 50, 140, 300, 550, 910 | 38, 159, 369, 669, 1059, 1539 | 38, 160, 407, 819, 1436, 2298 |
| snub disphenoid (12) | 12, 48, 108, 192, 300, 432 | 12, 60, 168, 360, 660, 1092 | 45, 190, 442, 802, 1270, 1846 | 45, 191, 487, 981, 1721, 2755 |
| triaugmented triangular prism (14) | 14, 56, 126, 224, 350, 504 | 14, 70, 196, 420, 770, 1274 | 52, 221, 515, 935, 1481, 2153 | 52, 222, 567, 1143, 2006, 3212 |
| gyroelongated square bipyramid (16) | 16, 64, 144, 256, 400, 576 | 16, 80, 224, 480, 880, 1456 | 59, 252, 588, 1068, 1692, 2460 | 59, 253, 647, 1305, 2291, 3669 |
| icosahedron (20) | 20, 80, 180, 320, 500, 720 | 20, 100, 280, 600, 1100, 1820 | 73, 314, 734, 1334, 2114, 3074 | 73, 315, 807, 1629, 2861, 4583 |

By shape, per whole shell: J84 8(n+1)² and 4(n+1)²; J51 2(n+1)² and 12(n+1)²; J17 8(n+1)² and 8(n+1)².
Counted to n = 40 for all eight (all terms in results/counts.json); every term equals its formula.
Independent recount: the corners were also built as points in exact coordinates in each solid's own number field and counted as
points (whole shells and filled builds 0 to 8): equal. Controls against stored earlier terms (results/compare-earlier.log): the
tetrahedron, octahedron and icosahedron recomputed here give the 24 Dec pieces and corners at whole shells 0 to 40 and the 24 Dec
distinct distances at whole shells 0 to 24; #126's totals 120, 240, 600 pieces to depth 3 and the skins 20, 80, 180, 320.
Controls that fail as they must: the corner formula with one ray more; shells without the window pieces (differ from n = 1).

Distinct distances from O among the corners of whole shell n (the 24 Dec count, here for the five new solids; these do depend on
the solid; exact in the number fields; n = 0..24 in results/geometry.json; no formula sought):
- triangular bipyramid: 6, 15, 27, 37, 57, 84, 100, 131, 166, 182, 229, 282, ...
- pentagonal bipyramid: 6, 18, 34, 55, 80, 110, 144, 183, 226, 274, 326, 383, ...
- snub disphenoid: 7, 25, 50, 84, 127, 184, 240, 311, 393, 479, 574, 684, ...
- triaugmented triangular prism: 6, 20, 39, 63, 94, 127, 170, 219, 264, 329, 395, 448, ...
- gyroelongated square bipyramid: 6, 20, 39, 63, 94, 132, 170, 219, 276, 329, 395, 473, ...
Observed, not explained: the pentagonal bipyramid's terms equal the 24 Dec dodecahedron terms for n = 0..6 and at 17 of the first
25 shells; J51 and J17 differ only at n = 5, 8, 11, 14, 17, 20, 23 of the first 25.

OEIS (scripts/oeis_search.py, 29 Dec 2026; JSON search by terms, two searches per sequence: 8 terms from n = 0 and terms 1 to 7;
84 searches, no errors; positive control 1, 4, 9, ... returns A000290; results/oeis_search.json, oeis_summary.txt):

| Sequence | F = 4 | 6 | 8 | 10 | 12 | 14 | 16 | 20 |
|---|---|---|---|---|---|---|---|---|
| pieces per whole shell, F n² | A016742 | A033581 | A139098 | A033583 | A135453 | A144555 | A016802 | A195322 |
| pieces, filled build, F × A000330 | A002492 | A055112 | no hits | no hits | A300758 | no hits | no hits | A188050 |
| corners per whole shell | no hits | no hits | no hits | no hits | no hits | no hits | no hits | no hits |
| corners, filled build | no hits | no hits | no hits | no hits | no hits | no hits | no hits | no hits |
| distinct distances per whole shell | no hits | no hits | no hits | no hits | no hits | no hits | no hits | no hits |

Also 2(n+1)² (J51's end pieces): A001105. The entries found (same values, other meanings: multiples of the squares and of the
square pyramidal numbers) belong to their authors. A188050 (a(n) = A016755(n) − A001845(n)) has the icosahedron's running totals
20, 100, 280, 600, ...: same values, other meaning. The octahedron's 8, 40, 112, 240 was already "no hits" in the pyramids study.
For the double-ended tetrahedron the new sequences are therefore: corners per whole shell 24, 97, 223, 403, 637, 925, ...
(27n² + 45n + 25 for n ≥ 1), corners of the filled build 24, 98, 247, 495, 866, 1384, ... ((8n³ + 51n² + 89n + 48)/2), and the
distance count above; its piece counts 6n² and n(n + 1)(2n + 1) are in the OEIS. Candidates only.

Re-search, 30 December 2026 (results/oeis_recheck_2026-12-30.txt; same JSON search by terms, generic user agent, 1 s between
queries): for each of the five Johnson deltahedra the corners per whole shell, the corners of the filled build and the distinct
distances per whole shell, each searched twice (8 terms from n = 0, terms 1 to 7): 30 searches, all no hits; positive control
1, 4, 9, ... returns A000290 first. Nothing prepared for submission.

## 5. Does the growth fill all space?

YES, all of space, for all eight, as for the Platonic builds. The cones from O over the faces of a convex solid with O inside
cover space and overlap only in walls; by #126 Theorem 7(c) the filled build of depth n contains the solid scaled by 2(n + 1)/3
about O; these scaled solids exhaust space. Checked here: the hypotheses, exactly (section 3); in one cone, that every test point
with s1 + s2 + s3 < n + 1 lies in exactly one piece of the filled build for n = 0..3 (1060 points; control with the bound n + 2
fails); the wall matching of section 3. The builds are not lattice tilings: each cone carries its own lattice.
So DICTO's first idea holds in this form: a solid with Dehn invariant not zero cannot fill space, but cut from an inner point
into heptahedra it always grows into a filling of space, because the cut at a third throws the whole Dehn invariant into the
corners that are removed (#126 Proposition 4 and Theorem 7; stated there for every convex solid, with the Ogdoecontahedron as
its example).

## Method and files

Exact arithmetic throughout: each solid in its own real number field (ℚ(√2); ℚ(√5, √(10 + 2√5)); ℚ(√q), q³ root as above, degree
6; ℚ(√2, √3); ℚ(2^(1/4)); ℚ(√5)), elements as rational vectors in a monomial basis, equality exact, signs of non-zero elements
from a 60-digit evaluation; each field checked to be a field (an element with irreducible characteristic polynomial of full
degree). The snub disphenoid's standard coordinates (recalled from the Wikipedia article "Snub disphenoid", not re-read on
29 Dec) were verified here exactly: 18 equal edges, 12 triangles, convex; √((1 − q)/2) = q²/2 + 9q/4 + 1/4 lies in ℚ(q), which
brings the field down from degree 12 to 6. No floating-point result is used in any statement; the decimals shown are for reading.
Runs (compute host, single core): geometry.py 10 s, 133 checks, FINAL ok; counts.py 30 s, 88 checks, FINAL ok;
compare_earlier.py FINAL ok. oeis_search.py only sends the searches.
- scripts/field.py (number fields, roots-of-unity test), solids.py (coordinates), geometry.py (hull, symmetry, centre, shapes,
  any-centre markings, Dehn invariants of solids and pieces, exact-coordinate corner recount, distances), counts.py (pieces,
  corners, formulas, wall matching, cone cover), compare_earlier.py, oeis_search.py.
- results/geometry.json, geometry.log, counts.json, counts.log, compare-earlier.log, oeis_search.json, oeis_summary.txt.

Sources. H. Freudenthal, B. L. van der Waerden, Over een bewering van Euclides, Simon Stevin 25 (1947) 115–121 (the eight convex
deltahedra); N. W. Johnson, Convex polyhedra with regular faces, Canad. J. Math. 18 (1966) 169–200 (names and numbers J12, J13,
J17, J51, J84): both cited for the classification and the names, not read. Dehn invariant and Debrunner's theorem as in #126
(its reference [5]). #126 The DICTO Heptahedra and the studies named above for the construction, the corner formula and the
cone count. OEIS entries as numbered.

Not done: the Dehn invariant of the single cones of J84, J51, J17 (section 2 (iii)); the skin networks of Theorem 8 rebuilt for
the five new solids; angle sequences round an axis (the count of the 21 Dec study) for the new solids; formulas for the distance
counts; any figure. Nothing proposed to the OEIS.

## Lean (30 December 2026)

The Lean of the paper is a lake project of its own in the paper's folder (papers/2026-12-29-deltahedra-heptahedra/lean; built on
the compute host against an existing Mathlib build, v4.35.0-rc2): the four count formulas and the inclusion-exclusion step as
a theorem about finite sets (DeltahedraHeptahedra/Counts.lean, Assembly.lean), the Dehn invariant zero of the piece of every
tetrahedron and the equal-cut statement, from #126's `dehn_cut` (PieceDehn.lean), and the Dehn invariant of the triangular
bipyramid, twice that of the regular tetrahedron and not zero, with the three Platonic deltahedra from the Dehn Canon
(Bipyramid.lean), and the Dehn invariant of the triaugmented triangular prism, -3 times that of the regular tetrahedron of
the same edge and not zero at any size and position: a right triangular prism with equal edges (invariant zero, half a
parallelepiped cut through its centre) and three half-octahedra, summed by the Dehn Canon union theorem (J51.lean).
axioms.log: 48 theorems, standard axioms only; controls.log: ten changed statements, all rejected.
Rerun 30 December 2026 on the compute host: geometry.py 133 checks and counts.py 88 checks, FINAL ok; results/geometry.json and
results/counts.json byte-identical to the stored ones.
