# Goldberg prior-art pass for #86, #55, #97/#98 (and #126/#127)

3 December 2026. Approved by DICTO ("yup"). Read-only toward the papers: no paper edited.
Proposed lines below are for each paper's next version, on DICTO's word.

## Purpose
Close the "Goldberg not read" gaps in four released papers by reading Goldberg's
space-filler series in the private reference library, and check every Goldberg
type number, formula and construction the papers already cite.

## Sources read (private study copies, reference library on the library host; not copied)
Text PDFs read with pdftotext; the 1982 decahedra paper is a scan and was read page by page
as rendered images (rendered images deleted after reading).

| Paper | Read |
|---|---|
| Goldberg, Several new space-filling polyhedra, Geom. Dedicata 5 (1976) 517-523 | searched |
| Goldberg, On the space-filling hexahedra, Geom. Dedicata 6 (1977) 99-108 | Section 4 read |
| Goldberg, On the space-filling heptahedra, Geom. Dedicata 7 (1978) 175-184 | table pp. 178-179 (images), Sections 3-5 in full |
| Goldberg, Convex polyhedral space-fillers of more than twelve faces, Geom. Dedicata 8 (1979) 491-500 | table and text searched |
| Goldberg, Some overlooked convex polyhedral space-fillers, Geom. Dedicata 9 (1980) 375-379 | read |
| Goldberg, On the dodecahedral space-fillers, Geom. Dedicata 10 (1981) 79-89 | read in full, Figs. 6, 7, 11 viewed |
| Goldberg, On the space-filling octahedra, Geom. Dedicata 10 (1981) 323-335 | Section 7 read, searched |
| Goldberg, On the space-filling decahedra, Structural Topology 7 (1982) 39-44 | all six pages read |
| Goldberg, On the space-filling enneahedra, Geom. Dedicata 12 (1982) 297-306 | searched, entries 9-XXX etc. read |
| Goldberg, A class of multi-symmetric polyhedra, Tohoku Math. J. 43 (1937) 104-108 | searched (no space-filling) |
| Federico, Polyhedra with 4 to 8 faces, Geom. Dedicata 3 (1975) 469-481 | Table I and column definitions |

Not in the library, not read: Goldberg 1972/1974 (pentahedra; three infinite families of
tetrahedral space-fillers, J. Combin. Theory A 16), Sinogowitz, Wells, Koch 1972.

Goldberg's notation: face formula = counts of faces read right to left (triangles, quadrilaterals,
pentagons, ...); vertex formula = counts of vertices by degree, right to left (degree 3, 4, ...);
polyhedron formula = face formula-vertex formula (1982 decahedra p. 40).

## Q1. #86 The HexOct Family: are the HexOct solids in Goldberg's lists?
Goldberg lists convex space-fillers only. Members B, C, E and the c-tile of D are non-convex
(hull ratios below 1 in #86's table), so they are outside every Goldberg list; checked, not
applicable. The convex solids are the brick (A, c), the twisted cube (A, h) and the regular
hexagonal prism (D, h).

- Twisted cube (12 faces: 6 squares, 6 triangles; 11 corners: 9 of degree 4, 2 of degree 3;
  21 edges). Polyhedron formula 66-92. FOUND.
  - Goldberg 1981 dodecahedra, table p. 88: 12-VI-0 "Reduced trapezo-rhombic dodecahedron",
    faces (0,0,0,0,6,6), vertices (9,2), 21 edges; same counts for 12-X-0 "Reduced modified
    Type 3 hexagonal prism". Construction (pp. 82, 89): the double bee-cell
    (trapezo-rhombic dodecahedron, 12-VI) from a layer of hexagonal prisms capped by three
    rhombi, the caps turned 60° from each other, with lateral edges shortened until some
    vanish. The twisted cube is exactly this: its projection is a regular hexagon, three
    lateral edges are vertical (heights -1/2 to 1/2) and three have length zero (the
    corners at height 0), and the rhombi are squares (cube-corner caps). Fig. 7 (p. 85),
    12-VI-0, viewed: top view a hexagon split into three rhombi, as the twisted cube.
  - Goldberg 1981 dodecahedra p. 87: 12-X and 12-X-0 "can be made also by combining four
    seven-faced space-fillers 7-XXIX or 7-XXIX-0 (two pairs of opposite hand)".
  - Goldberg 1982 enneahedra p. 305, entry 9-XXX: "1/2 of 12-faced space-filler (66-92) made
    of four 7-XXIX (two opposite-hand)".
  - Goldberg 1982 decahedra p. 41: four heptahedra "(two opposite-hand)" joined at lateral
    faces and bases give the twelve-faced space-filler 66-92 (printed there as "7-XXXIX",
    evidently 7-XXIX given the two papers above).
  - Check here (float, twisted_cube_type.py): two copies of Narcissus joined on their
    hexagons straight give a convex solid with 11 corners at heights -1, -1/2, 0, 1/2, 1,
    6 triangles + 6 quadrilaterals, 21 edges, volume twice Narcissus. With Q3 below (the
    Narcissus halves are 7-XXIX), the twisted cube is four 7-XXIX, two of each hand:
    Goldberg's 66-92.
  - Verdict: the twisted cube is a special case of Goldberg's 12-VI-0 (1981), and is his
    66-92 made of four 7-XXIX. Not new as a space-filler. #86's statement that it is not a
    parallelohedron stays true.
- Brick of two cubes: a rectangular parallelepiped, Goldberg 1977 6-I (quadrilateral prism);
  classical. Regular hexagonal prism: Goldberg 1981 octahedra 8-I/8-II/8-III (hexagonal
  prisms; F54 "the most common type"); classical.
- What remains unfound in Goldberg: the layer statement (every close-packed stacking is a
  string of bricks and twisted cubes) and the HexOct family itself; Goldberg's papers have
  no layer stackings of two tiles.

Proposed line for #86 next version (replaces "Goldberg's lists ... were not read" and the
"twisted cube was not found" clause):
> The twisted cube is known as a space-filler: it is a special case of Goldberg's reduced
> trapezo-rhombic dodecahedron 12-VI-0 (polyhedron formula 66-92) [Go81], which he also
> builds from four heptahedra 7-XXIX [Go81, p. 87; Go82e, 9-XXX]; new here is the layer
> statement, that every close-packed stacking is a string of bricks and twisted cubes.

## Q2. #55 David and Goliath: does Goldberg state the icosahedron-plus-tetrahedron decomposition?
Checked, not found. Every Goldberg paper read is on single-shape (monohedral) convex
space-fillers; none treats tilings by two shapes. The largest face count listed is 16
(16-I, 1979 table); no 20-faced polyhedron, no icosahedron, no A15/Cr3Si, Frank-Kasper,
Weaire-Phelan or Jessen appears in any of the ten Goldberg papers searched (words searched:
icosa, twenty, 20-, A15, Weaire, Jessen, Frank, Kasper, crystal, disphenoid). The tetrahedra
papers (1972, 1974) are not in the library; David alone is a tetragonal disphenoid with
opposite edges 1 and four edges sqrt(3/2), not Sommerville No. 1 (opposite edges 2, four sqrt 3,
as described in Goldberg 1976 p. 517), so no Goldberg tetrahedron identification was made.
Sinogowitz and Wells are not in the library.

Proposed line for #55 next version (replaces "the works of Sinogowitz, Wells and Goldberg
were not reached"):
> Goldberg's series on convex space-fillers (1976-1982) treats single shapes only and lists
> none with more than 16 faces; it does not contain this tiling. The works of Sinogowitz and
> Wells were not reached.

## Q3. #97 and #98 Narcissus: Goldberg's 10-XII and 7-XXIX
Narcissus: 10 faces (1 hexagon, 3 quadrilaterals, 6 triangles), 10 corners (4 of degree 3:
the alternate hexagon corners over the lower corners and the apex; 6 of degree 4), 18 edges.

| Statement in #97/#98 | Goldberg | Verdict |
|---|---|---|
| formula 1036-64 | 10-XII: "1036-64, 18 edges" (1982 decahedra p. 43) | agrees |
| hexagon ringed by six triangles | 10-XII "hexagon bordered by 3,3,3,3,3,3" (p. 43; text p. 42) | agrees |
| 10-XII is Goldberg's space-filler type [Go82] | 10-XII listed as a space-filler (p. 43) | agrees |
| 10-XII built by joining two opposite-hand 7-XXIX at lateral faces | "join of two opposite-hand 7-XXIX at lateral faces" (p. 43); construction in prism layers with opposite-hand divisions in adjacent prisms (p. 41) | agrees; the construction is in the 1982 decahedra paper, not in 1978 |
| 10-XIII is half of the pencil cube, same formula, hexagon ringed by triangles and quadrilaterals | 10-XIII: "1036-64, 18 edges, 1/2 of pencil cube 12-I, hexagon bordered by 3,4,3,3,4,3" (p. 43; text p. 42) | agrees |
| 7-XXIX: "one of eight heptahedra cut from a regular triangular prism, Goldberg 1978" | 1978 table p. 179: "7-XXIX, Doubly truncated quadrilateral prism, F42, 12 edges, 1/6 of equilateral triangular prism"; text p. 182: "a division of the equilateral triangle prism into six congruent heptahedra is shown as 7-XXIX" | CORRECT VALUE: SIX, not eight. The "eight" is Goldberg's own wording in the 1982 decahedra paper (p. 41, "can be cut into eight seven-faced space-fillers, shown as 7-XXIX and 7-XXIX-1"), which #98 followed; the 1978 paper says six, twice |
| "[Go78]" for building 10-XII (as quoted in the brief) | #98 attaches "Goldberg 1978" to 7-XXIX only, which is right; 10-XII's construction is [Go82] | agrees as written in #98 |

#98's open point, now answered: "Whether these halves are his 7-XXIX ... needs the 1978
paper". Checks (float; narcissus_half_7xxix.py, narcissus_half_f42.py, output in
checks-output.txt):
- Combinatorial: a half of Narcissus (cut on a mirror plane) has 7 faces (4 triangles,
  3 quadrilaterals), 7 corners (3 of degree 4, 4 of degree 3), 12 edges, and its graph has
  386 spanning trees. Federico Table I: heptahedra 39-42 share faces 34 and vertices 34, with
  complexities 361, 392, 377, 386; so the half is F42, the type Goldberg gives for 7-XXIX.
- Metric: six directly congruent copies of the half (images under the rotation group D3
  about the half's corner at half-layer height) fill, with no overlap and no gap, a right
  prism on an equilateral triangle of side sqrt 3 and height one layer sqrt(2/3); all six meet
  at the prism's centre; the mirror cut of Narcissus lies in a lateral wall of the prism. This
  is Goldberg's description of 7-XXIX (one sixth of an equilateral triangular prism, divided
  by planes through its centre), and Narcissus is then the join of two opposite-hand halves
  across a lateral wall, exactly his 10-XII construction. Goldberg's figure of 7-XXIX (p. 179)
  was compared by eye only; its cut points are not legible enough to confirm the exact
  positions (in Narcissus's division the cuts meet the top edges of the prism at thirds).
- These checks are floating point; the numbers are simple (thirds, sqrt(2/3)) and must be made
  exact before the line below is released.

Proposed line for #98 next version (replaces "one of eight heptahedra ... needs the 1978
paper, which is not freely available and not yet read"):
> (7-XXIX: one of six congruent heptahedra cut from an equilateral triangular prism through
> its centre [Go78, pp. 179, 182].) Narcissus is metrically a member of this class: each half
> cut on a mirror plane is of Federico type F42, and six of them fill a right prism on an
> equilateral triangle of side sqrt 3 and height one layer, meeting at its centre.

Proposed line for #97 next version (after "is Goldberg's space-filler 10-XII [Go82]"):
> ; its halves on a mirror plane are Goldberg's heptahedra 7-XXIX, one sixth of an equilateral
> triangular prism [Go78], and the twisted cube, two Narcissus joined straight, is his 66-92,
> a special case of 12-VI-0 [Go81].

## Also: bearing on #126 / #127 beyond #126 v2's credits
#126 v2 credits Goldberg 1977 Section 4 and 1978 7-XVI/7-XVII. Additional points found:
1. Wording of 7-XVI. Goldberg 1978 p. 181 says "A rhombohedron (a rhombic prism, which may
   be a rectangular parallelepiped or a cube) has a center of symmetry. A plane through this
   center ... If it cuts all six faces, then two congruent heptahedra are formed, shown as
   7-XVI"; the table (p. 178) calls 7-XVI "1/2 of symmetric quadrilateral prism". #126's
   "parallelepiped" is a fair reading of "symmetric quadrilateral prism" but is not his word;
   for exactness the credit could quote his terms. 7-XVII: "Ungulated triangular pyramid,
   F12, 15 edges, 1/2 of rhombohedron" (p. 178): agrees with #126 and #127. Both are
   Federico type F12 (see note below).
2. Further division (Goldberg 1977 p. 104): the half-rhombohedron with three-fold symmetry
   (the regular-tetrahedron piece of #127, 7-XVII) is divided by three half-planes at 120°
   through its axis into three congruent hexahedra, 6-VII (cutting the small triangles next
   to the hexagon) or 6-VIII (not cutting them), both infinite classes. Not credited in #126 or
   #127; it bears on #126's dissections (Proposition 5) only as a related known division.
3. A second route from a tetrahedron to a space-filling heptahedron (Goldberg 1978 p. 183,
   7-XXX): an inclined triangular prism of equilateral normal section is divided into three
   congruent space-filling tetrahedra; trimming the three lateral edges to make a regular
   hexagonal prism adds three faces to each tetrahedron, giving heptahedra 7-XXX. These are
   tetrahedra cut at three edges, not at three corners, so they are not DICTO Heptahedra;
   worth one line in #126's known/new paragraph as the nearest other "tetrahedron plus three
   cuts" space-filler, if DICTO wants it (Occam: only if it sharpens what is new).
4. Nothing in the series on layers, turns or stackings of these heptahedra: #127's "no
   layers, turns or stackings" for [6], [7] stands, and also holds for 1976, 1979-1982.

Note to item 1: Federico Table I lists F12 as face formula 1303 (read right to left:
3 triangles, 0 quadrilaterals, 3 pentagons, 1 hexagon), vertex formula (10) (ten vertices of
degree 3), hence 15 edges. This is the type of the half of a parallelepiped cut through its
centre across all six faces, consistent with #126.

## Files
- narcissus_half_7xxix.py: search for a D3 arrangement of six Narcissus halves; tiling check.
- narcissus_half_f42.py: spanning-tree count of the half's graph (386 = Federico F42).
- twisted_cube_type.py: two Narcissus joined straight and turned; corners, faces, edges.
- checks-output.txt: output of the three checks.

## LEADS
- Make the Narcissus-half/7-XXIX and twisted-cube/12-VI-0 checks exact (rational + sqrt 2,
  sqrt 3 arithmetic) before any release line uses them.
- Goldberg 1974 (tetrahedral families) and 1972 (pentahedra) are not in the library; David
  of #55 alone has not been compared with Goldberg's tetrahedra.
- The twisted cube's half by a plane through its axis: Goldberg 1982 decahedra p. 41 says it
  is 10-XX, but the table (p. 43) gives 10-XX as "1/2 of 12-V"; one of the two is a slip in
  Goldberg; check against #86's geometry if #86 ever uses halves.
