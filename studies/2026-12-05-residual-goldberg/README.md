# PROJECT RESIDUAL GOLDBERG — step 1: the map

DICTO, 5 Dec 2026: "run analysis of how Goldberg worked and his methods to create a kind of concordance, where we can perhaps
find gaps where our calculations could find answers" (reprocessing an old gold-mine slag heap with modern methods).

**Purpose.** A concordance of Michael Goldberg's space-filler papers (1972-1982): for each paper, the class covered, every
method he used, the parameters of his families, the listed polyhedra, and every place he says his list is incomplete or a
method could be continued. Then a ranked list of GAPS where an exact computer test (exact congruence, torus SAT tiling search,
Dehn invariant) could settle a question he left open. **Step 1 only:** reading and extracting text; no searches or computations
were run. Pass condition: every Goldberg space-filler paper accounted for (held / not held), each held paper's methods and
open remarks recorded with page numbers, gaps ranked with the tool that tests each.

Folder: `studies/2026-12-05-residual-goldberg/` (this README; `figures/` holds the four page images relied on).

---

## 1. Sources checked (5 Dec 2026)

Library first (reference library `kaleidohedra-references`, subfolders `cited/` and `papers/`; text by `pdftotext -layout`,
image-only tables rendered with `pdftoppm` and read on screen).

| # | Source | Held | How read |
|---|---|---|---|
| G72 | M. Goldberg, The space-filling pentahedra, J. Combin. Theory A 13 (1972) 437-443 (`cited/goldberg-1972-space-filling-pentahedra.pdf`) | yes | **READ** in full: text + Table I + Table II parts 1-2 (page images, `figures/goldberg1972-tableII-part1.png`, `-part2.png`) |
| G74a | M. Goldberg, Three infinite families of tetrahedral space-fillers, J. Combin. Theory A 16 (1974) 348-354, doi:10.1016/0097-3165(74)90058-2 | **no** (link only in `papers/MANIFEST.json`; ScienceDirect page refused automated fetch, HTTP 403) | known only through G74b §2 and later citations |
| G74b | M. Goldberg, The space-filling pentahedra II, J. Combin. Theory A 17 (1974) 375-378 (`cited/goldberg-1974-space-filling-pentahedra-II.pdf`) | yes | **READ** in full: text + Table II part 3 (`figures/goldberg1974-tableII-part3.png`) |
| G76 | M. Goldberg, Several new space-filling polyhedra, Geom. Dedicata 5 (1976) 517-523 | yes | **READ** in full (text); Fig. 6 drawings skimmed |
| G77 | M. Goldberg, On the space-filling hexahedra, Geom. Dedicata 6 (1977) 99-108 | yes | **READ** text and table captions in full; table drawings not viewed (captions come through the text layer; a few fractions are lost in the text layer and are taken from §§3-9) |
| G78 | M. Goldberg, On the space-filling heptahedra, Geom. Dedicata 7 (1978) 175-184 | yes | **READ** text and captions in full; drawings not viewed |
| G79 | M. Goldberg, Convex polyhedral space-fillers of more than twelve faces, Geom. Dedicata 8 (1979) 491-500 | yes | **READ** text + face/vertex table; plates skimmed |
| G80 | M. Goldberg, Some overlooked convex polyhedral space-fillers, Geom. Dedicata 9 (1980) 375-379 | yes | **READ** in full |
| G81d | M. Goldberg, On the dodecahedral space-fillers, Geom. Dedicata 10 (1981) 79-89 | yes | **READ** text + table; figures skimmed |
| G81o | M. Goldberg, On the space-filling octahedra, Geom. Dedicata 10 (1981) 323-335 | yes | **READ** text and captions in full; drawings not viewed |
| G82e | M. Goldberg, On the space-filling enneahedra, Geom. Dedicata 12 (1982) 297-306 | yes | **READ** text and captions in full; drawings not viewed |
| G82d | M. Goldberg, On the space-filling decahedra, Structural Topology 7 (1982) 39-44 (English and French; image scan, two identical copies in `cited/` and `papers/`; free copy UPC, hdl 2099/990) | yes | **READ** English column of all six pages from page images (`figures/goldberg1982-decahedra-p41-english.png` = p. 41) |
| G80a | M. Goldberg, A mathematical autobiography, Structural Topology 4 (1980) 57-60 | **no** in library (listed in `cited/MANIFEST.json`, file absent); free copy at the Structural Topology on-line archive (UPC), OCR file `ST4/st4-11-a7-ocr.pdf` | skimmed (OCR): space-filler series = his papers 48, 50, 53, 60, 61, 62, 64, 65, 66, 67; rectifiable tetrahedra 23, 42, 54 |
| G37 | M. Goldberg, A class of multi-symmetric polyhedra, Tohoku Math. J. 43 (1937) 104-108 | yes | skimmed: the Goldberg polyhedra, not space-fillers; outside this map |
| GS80 | B. Grünbaum and G. C. Shephard, Tilings with congruent tiles, Bull. Amer. Math. Soc. (N.S.) 3 (1980) 951-973 (`cited/grunbaum-shephard-1980-tilings-with-congruent-tiles.pdf`) | yes | passage on Goldberg read (PDF p. 9): pentagonal-pyramid question |
| F75 | P. J. Federico, Polyhedra with 4 to 8 faces, Geom. Dedicata 3 (1975) 468-481 (pages as Goldberg cites them) (`papers/Federico-1975-...`) | yes | not read (needed for the combinatorial-type gaps, step 2) |
| T04 | Study `studies/2026-12-04-torus-sat-batch` (README §(a') and plan A/B) | — | READ: the trapezoid-pyramid data point and its comparison with Goldberg's tables |

Not held, cited by Goldberg and needed for some gaps: E. Koch, dissertation, Marburg 1972 (Dirichlet regions of cubic lattice
complexes); E. Koch and W. Fischer, Z. Kristallogr. 135 (1972) 73-92; D. G. Wood, Space Enclosure Systems (Ohio State,
1968/1973); R. E. Williams, Handbook of Structures (1968); A. Andreini 1905; Löckenhoff and Hellner 1971.

DICTO's papers that cite Goldberg's space-filler series (grep of `papers/**/paper.html`): pentahedra — 2026-11-19-dehn-canon,
book-space-fillers; tetrahedral families — dicto-studies-outline, dicto-concordance, 2026-11-02-hexoct-family; G76 —
2026-11-10-one-world, 2026-12-02-hepta-diamond-stacking, book-platonic, book-space-fillers; G77 — hexoct-family,
hepta-diamond-stacking, 2026-11-30-dicto-heptahedra; G78 — hexoct-family, 2026-11-05-keyed-narcissus, book-laws-of-stacking,
hepta-diamond-stacking, 2026-11-04-hexoct-narcissus, dicto-heptahedra; G79, G80, G81d, G81o, G82e — hepta-diamond-stacking;
G82d — keyed-narcissus, book-laws-of-stacking, hepta-diamond-stacking, hexoct-narcissus (Narcissus has the type 10-XII).

Web, 5 Dec 2026 (search summaries unless marked): "Michael Goldberg space-filling polyhedra bibliography Structural Topology";
"Structural Topology Goldberg Mathematical Autobiography upcommons"; "Michael Goldberg 1983 OR 1984 space-filling polyhedra ...
eleven faces"; "space-filling pentagonal pyramid stereohedron tiling exists Grünbaum Shephard open problem solved". Opened: the
Structural Topology archive index and the ST4 contents (OCR). Seen as summaries only: Wikipedia (Space-filling polyhedron,
Stereohedron, Ten-of-diamonds decahedron, Hendecahedron), MathWorld (Space-filling pentahedron / hexahedron / polyhedron),
Inchbald 1996 Five space-filling polyhedra (Math. Gazette), a 2026 SeqFan thread on a space-filling n-hedron sequence. No later
Goldberg space-filler paper (after 1982) was found; none of 11 faces exists in his series.

**Held vs not held.** Held: G72, G74b, G76, G77, G78, G79, G80, G81d, G81o, G82e, G82d (11 papers, all of his space-filler
series except one). Not held: G74a (three tetrahedral families; Elsevier's open archive for this journal may give a free copy,
to be fetched by hand), G80a (free on the UPC archive; worth adding to the library: it has his full numbered bibliography).

---

## 2. Per-paper concordance

Symbols are Goldberg's: n-R-k, n = faces, R = Roman type number, k = 1 general, 0 = a length reduced to zero, s = half of a
symmetric prism. Σ = sum of dihedral angles, n (or p) = number of copies filling a rhombohedron (G72) or a triangular prism (G74b).

### G72 Pentahedra (READ)
- Class: 4 and 5 faces. Table I: the four Sommerville tetrahedra (edges and dihedrals, plus "1/4 of No. 1").
- Methods (§2, p. 438): prisms on plane-filling polygons; "If any of these can be subdivided into congruent polyhedral pieces, then
  each of these pieces is also a space-filler. This is the method used by Andreini and by Wood." Reducing a variable length to
  zero (p. 441: "In cases 5-II-1, 5-VI-1, and 5-VIII-1, a variable length can be reduced to zero, giving the pyramids 5-II-0,
  5-VI-0, and 5-VIII-0"); joining two tetrahedra and cutting through apex and altitude (5-IX, 5-X); worked example Fig. 1:
  isosceles-trapezoid prism, cut AB at angle theta through the plan centre -> two hexahedra, then cut CD through the diagonal of
  the square end view -> four pentahedra 5-VIII-1. Dehn (§4): angle sums; each listed piece fills a rhombohedron (n copies).
- Listed (Table II parts 1-2): 5-I triangular prism (three angles and a length; Σ 48π/12; n 2); 5-II-1 truncated prism, 1/2 of
  doubly truncated rhombic prism (two angles and a length; lateral edges u+2a, u+a, u); 5-II-0 trapezoidal pyramid (two angles;
  parallel sides 2a and a); 5-III rhombic pyramid (one angle; 44π/12; 6); 5-IV rhombic pyramid, 1/3 of rhombohedron (one angle;
  44π/12; 3); 5-V truncated prism, 1/2 of regular sphenoid (none; 46π/12; 6); 5-VI-1 truncated prism, 1/2 of 5-V (one angle;
  47π/12; 12); 5-VI-0 rhombic pyramid (none; 44π/12; 12); 5-VII truncated prism, 1/2 of 5-V (none; 50π/12; 12); 5-VIII-1 truncated
  prism, 1/4 of trapezoidal prism (one angle and one length; 48π/12; 8); 5-VIII-0 trapezoidal pyramid (one angle; 8); 5-IX
  trapezoidal pyramid, 1/2 of special 5-III (one angle; 43π/12; 12); 5-X trapezoidal pyramid, 1/2 of special 5-IV (one angle;
  44π/12; 6).
- Open remarks: p. 442 "The list of pentahedral space-fillers in Table II may not be complete. In view of the past history of this
  problem, a claim of completeness is untenable without a thorough analysis, or an exhaustive study." p. 442 (Dehn) "This condition
  might be invoked to exclude some polyhedra from the list of space-fillers, but it is of no help in finding the satisfactory
  space-fillers."

### G74a Three tetrahedral families (NOT HELD)
Known from G74b §2: family 1 = tetrahedron AD'C'D, three of which form a triangular prism, with a two-fold axis X-X (Fig. 1 of
G74b gives b^2 = e^2 + a^2, c^2 = e^2 + 4a^2); a cut through X-X containing edge AD' gives family 2, containing DC' gives family 3.

### G74b Pentahedra II (READ)
- Methods: (§2) cut a symmetric tetrahedron of family 1 through its axis, not through an edge -> 5-XI (two halves); (§3)
  augmentation: lengthen AD' by h and pass parallel edges through B and C -> 5-XII (a tetrahedron plus a triangular prism),
  then cut through its axis Y-Y crossing BE', CF' -> 5-XIII-1; a cut missing BE', CF' gives two hexahedra (later 6-XV);
  (§4) "a more general space-filling pentahedron": equilateral prism of edge e, plane section ABC with a, b arbitrary, point F on
  C's edge at distance f, plane FDE with DF = AB = a, DE = BC = b, EF = AC = c; "The second pentahedron is obtained by a translation
  and a rotation of 120° about the axis of the prism" (p. 378).
- Listed (Table II part 3): 5-XI truncated pyramid (two angles; Σ 52π/12 − α; p 1); 5-XII truncated prism (one angle and a length;
  48π/12; 3); 5-XIII-1 truncated prism, 1/2 of 5-XII (two angles and a length; 48π/12; 6); 5-XIII-0 trapezoidal pyramid (two
  angles; 44π/12; 6); 5-XIV-1 truncated prism (three lengths; lateral dihedrals all π/3; 48π/12; 3); 5-XIV-0 trapezoidal pyramid
  (f = 0; two lengths; 44π/12; 3).
- Open remarks: p. 378 §4 "because of the lack of symmetry of 5-XIV-1, it cannot be further divided into congruent pentahedra by
  cutting planes as in the case of 5-XII." §5 "The different types of pentahedra listed in Table II are not mutually exclusive."
  §6 "It is still not known whether all the space-filling pentahedra have been found. An analytic method seems to be needed to
  exhaust the possibilities or to show that no others exist." §6 continuation: "a square prism ... can be cut into four congruent
  hexahedral truncated prisms by the method of Section 4. Similarly, a space-filling prism whose normal section is a regular
  hexagon can be divided into six congruent octahedral truncated prisms. These octahedra can be taken in pairs or in triplets to
  form other space-filling octahedra. In special cases, other space-filling prisms that are based on plane-filling polygons, can
  undergo division into congruent space-filling polyhedra."

### G76 Several new (READ)
- Methods: fission (as before) and **fusion** (p. 519: "to the technique of making space-fillers by fission can be added the
  technique of making space-fillers by fusion"): two Sommerville No. 4 fused -> the clam (6-face double pyramid); clam cut by its
  mirror CD -> kite pyramid (5 faces, "seems to be new"); clam cut by any plane through its axis -> infinite 6-face family;
  ten-of-diamonds (No. 1 + four No. 4; also four clams; found independently by M. A. Liscano, student of D. G. Wood); its halves and
  quarters by planes through the axis or midway between the diamonds (octagon-ten, 7-, 8-, 9-faced pieces); diamond-seven (No. 1 +
  two No. 4) and its halves (5 and 6 faces).
- Open remark: p. 523 "Both this seven-faced space-filler and the ten-of-diamonds are only special cases of an infinite family of
  topologically similar polyhedral space-fillers." (family not given)

### G77 Hexahedra (READ text)
- Methods (§2): plane-filler prisms; congruent division of known fillers; "Another method, which seems to have been overlooked, is
  the production of new space-fillers by the addition of two or more known space-fillers." §3: halving rectangle/rhombus prisms;
  the **90° twist** of a square prism ("rotated about its axis through an angle of 90° while it advances along the axis a fixed
  distance") -> 6-IV (one segment), 6-V (two); shortest edge to zero -> 6-IV-0, 6-V-0. §4: cube and rhombohedron divided by three
  120° half-planes (6-VI), by the centre plane plus half-planes (6-VII, 6-VIII), 12 edge parts (6-IX), 4 parts (6-X); halving prisms
  on the isosceles right pentagon (6-XVIII) and isosceles triangle (6-XIX). §5 octahedral double pyramid in 4 (6-XI). §6 truncated
  octahedron in 24 (6-XII). §7 16-faced filler into 4 heptahedra then 3 parts (6-XIII, 6-XIV). §8 5-XII halved (6-XV). §9 two No. 4
  -> 6-XVI; halved -> 6-XVII; halved through the short edges -> **5-XV** (new pentahedron). §10 combinations (6-XX; 6-VII + 6-VIII =
  5-IV; 6-XIII + 6-XIV = 5-III).
- Listed: 6-I, 6-II-1, 6-II-0, 6-III-1, 6-III-0, 6-IV-1, 6-IV-0, 6-V-1, 6-V-0, 6-VI ... 6-XIX, 6-XX, 6-XX-1, 6-XX-2, 6-XX-0, 6-XX-0-s.
- Open remarks: p. 99 "There are seven varieties of general convex hexahedra [5]. Six of these are found among the space-filling
  hexahedra. The seventh, the pentagonal pyramid, is not represented among the space-filling hexahedra." p. 99 "Furthermore, it is
  not known if the list is complete." p. 107 §11 "There is no assurance that the list of space-filling hexahedra is complete. ...
  There are examples of space-filling n-hedra up to n = 16, with the puzzling exception of n = 15. There is no proof that n may not
  exceed 16." Inconsistency: §3 names 6-III-1, 6-III-2, 6-III-3, 6-III-4; the table has 6-III-1 and 6-III-0.

### G78 Heptahedra (READ text)
- Methods (§2): **two-layer honeycomb cells** ("By the use of two layers, one shifted from the other and corrugating their
  interface"); joining two honeycomb cells at congruent bases; subdivision of symmetric cells. §4: pentagonal prisms (Kershner types
  1-8, James type 9) and their halves through a symmetry axis (7-I-s, 7-II-s, 7-III-s, 7-IV-s, 7-IX-s; through two vertices ->
  -s-0); centre plane of a parallelepiped cutting all six faces (7-XVI); hexagonal prism halves (7-XI). §5: 12-face double bee-cell
  into 3 (7-XIII); unsymmetric rhombic dodecahedron by two skew planes into 4 (7-XVIII); crossed square-honeycomb pair halved
  (7-XIX); rectangular honeycomb cell halved (7-XX); truncated octahedron into 12 (7-XXI) and 8 (7-XXII); ten-of-diamonds into 4
  (7-XXIII) and 2 (7-XXIV); diamond-seven and augmented diamond-seven (prism inserted) and halves (7-XIV, 7-XXV, 7-XXVI); square,
  hexagonal, triangular prisms into 8, 12, 6 by 16 triangles through the centre (7-XXVII, 7-XXVIII, 7-XXIX; cube case found by Bruce
  McPherson, student of Wood) and with an added prism (-1); trimmed inclined equilateral prism (7-XXX) and its half (7-XXXI); pencil
  cube halves and quarters (7-XXXII to 7-XXXV); Stein's 7-cube and 13-cube crosses into capped prisms, then halves/quarters
  (7-XXXIV-1, -2). Federico numbers given.
- Open remarks: p. 176 "Furthermore, it is not known if the list is complete." p. 181 "Of the 34 possible types of heptahedra, only
  16 types have been found among the space-fillers." p. 183 (7-XXX) "Other planes through this axis will produce an infinite family of
  six-faced space-fillers and an infinite family of eight-faced space-fillers." p. 183 (pencil cube) "These space-filling parts may
  have 7, 8, 9 or 10 faces." p. 183 (crosses) "The number of faces of each part may be 5, 6, 7 or 8."

### G79 More than twelve faces (READ)
- Methods: Critchlow's 16-face filler and its stretch; affine images of lattice tilings; two-layer prism honeycombs with shifted
  layers (14-IV, 14-V, 14-VI "not previously reported", 13-III "not previously reported"); removing/inserting a prism slab (14-VII);
  equally inclined planes on a Type-4 pentagon prism (14-VIII, 13-I, 13-I-0); bee-cell + Fejes Tóth cell (13-II); reducing prismatic
  edges to zero (14-V-0, 13-II-0, 13-III-0); halving (13-IV of 14-IV, 13-V of 16-I).
- Listed: 16-I; 14-I to 14-VIII (14-V-0); 13-I to 13-V (13-I-0, 13-II-0, 13-III-0).
- Open remarks: p. 491 "No one has found a 15-faced space-filler, nor has anyone proved its non-existence."

### G80 Overlooked (READ)
- Methods: subdivision of a non-convex space-filler (seven-cube cluster, bow-tie layers, compressible along the 3-fold axis) by three
  120° half-planes -> 6-XXI (frusta of rhombic pyramids); deformed pencil cube halved -> 7-XXXII as an infinite family (G78 had a
  special case); prisms on Marjorie Rice's pentagon types 10-13 -> 7-XXXVII, 7-XXXVIII, 7-XXXIX, 7-XL.
- Open remark: p. 379 "However, the determination of all the plane-filling pentagons is still an open problem."

### G81d Dodecahedra (READ)
- Methods: p. 79 "The most fruitful method, however, is the generation of space-fillers by obtaining honeycomb cells as
  modifications of layers of space-filling prisms." Pencil cube (alternate cubes exploded), rhombic dodecahedron, square /
  rectangular / rhombic / parallelogram honeycomb cells with equal or alternating corrugation heights and eccentric placement (12-III
  "whose faces are all different"); trapezoidal honeycomb cell 12-V ("not found in the previous literature"), deformable along 45°;
  double bee-cell = trapezo-rhombic dodecahedron 12-VI; Type-3 hexagon cells 12-X; reducing lateral edges (-0); dissection (12-VIII =
  1/2 of 14-I; 12-IX = 1/3 of 16-I).
- Listed: 12-I, 12-II, 12-II-0, 12-III, 12-III-0, 12-IV, 12-V, 12-V-0, 12-VI, 12-VI-0, 12-VII, 12-VII-0, 12-VIII, 12-IX, 12-X, 12-X-0.
- Open remark: p. 89 "There may be others; there is no proof of completeness." (no dissection of 12-VI into pyramids is made)

### G81o Octahedra (READ text)
- Methods: hexagon prisms types 1-3 and halves (-s, -s-0); **60° screw** of the regular hexagonal prism (one, two, three segments:
  8-I-1, 8-I-2, 8-I-s) and -0 cases; ungulated hexagonal prism (8-IV); deformed equilateral octahedron (8-V, one parameter); gabled
  rhombohedron by corrugating both faces of a slab (8-VI, 8-VI-0); fragmentation of capped cubes, 16-I, double bee-cell, rectangular
  honeycomb, ten-of-diamonds and the long list 8-XII to 8-XXXVI (§5); fusion of two prism slabs (8-VI-0) and of two 7-XXVII / XXVIII
  / XXIX of different heights (8-XXI to 8-XXIII, with inserted prism -1); slicing (8-XXIV to 8-XXVII-0). New 7-XXXVI (1/3 of the
  nine-faced quarter of 16-I) is assigned here.
- Open remarks: abstract "The number of types is found to be at least 49." p. 328 "Of the 257 possible types of octahedra, only 26
  types have been found among the space-fillers." p. 328 "Furthermore, it is not known if the list is complete."

### G82e Enneahedra (READ text)
- Methods: fragmentation (capped cubes of three crosses, pencil cube, symmetric hexagonal prism, 14-I, 16-I, ten-of-diamonds, 13-III,
  12-II, 12-V, 12-III, 13-I, 12-X-0); fusion (two 8-XXVII; mirror-image pairs of 7-XXVII in a checkerboard layer -> 9-XXI);
  **computer-derived Dirichlet regions** from Koch's dissertation (9/8-1, 9/8-2, 9/10-1, 9/10-2, 9/12-2 -> 9-XXIII to 9-XXVII) and
  their halves (9-XXVIII, 9-XXIX). Polyhedron formulas; Brückner numbers.
- Listed: 9-I-1, 9-I-2, 9-I-3, 9-II, 9-II-0, 9-III ... 9-XXX (with -0, -1, -2 variants).
- Open remarks: p. 297 "A general method for obtaining all the solutions of Hilbert's problem has not yet been devised." p. 297
  "But there are other qualifying polyhedra which fill space only by employing overlapping faces." p. 299 "Planes cutting fewer faces
  produce new space-fillers of seven and eight faces." p. 300 "Of the 2,606 possible types of nine-faced polyhedra, only 31 have been
  found among the space-fillers." p. 300 "Furthermore, it is not believed that the list is complete." Slip: p. 299 names the fusion of
  two 8-XXVII-0 "9-XIX"; the table calls it 9-XVIII (9-XIX is 1/6 of 14-I).

### G82d Decahedra (READ, page images)
- Methods: halving by planes through an axis (10-X ... 10-XXVI); multiple-axis half-planes (10-XIX, 10-XXIV); explosion of 14-I into 4
  (10-XVIII); halving the ten-of-diamonds midway (10-XXV); fusion of opposite-hand pairs of 7-XIII, 7-XIV, 7-XVII, 7-XVIII, 7-XXIX;
  clusters of four 7-XXVII (11 faces, 74-74), four 7-XXIX (12 faces, 66-92), four 7-XXIX-1 (12 faces, (12)-68) cut through their axes;
  1/6 of the 18-face Löckenhoff-Hellner filler (10-XXIV); Koch's ten-face Dirichlet regions. New 8-XXXIX (F235) announced.
- Open remarks: p. 40 "Of the eleven types of ten-faced polyhedra listed in the Koch dissertation, only one of them is not listed here
  because it requires both right-hand and left-hand forms to fill three-space." p. 41 "Similar divisions of the space-fillers described
  in (Koch & Fisher 1972) should produce new space-fillers." p. 42 "Since there are over 30 000 different combinatorial types of
  ten-faced polyhedra, there should be many more space-fillers among them that are yet to be found."
- Abstract: "The number of types is found to be at least 26."

Symbol bookkeeping: 7-XXXVI is assigned in G81o; 8-XXXVII and 8-XXXVIII appear in none of the held papers; 8-XXXIX appears only in G82d.

---

## 3. Methods table (re-runnable form)

| Method | Exact recipe | Where | Starting solids he used |
|---|---|---|---|
| M1 Prism on a plane-filler | right or inclined prism over a convex paver | G72, G77, G78, G80, G81o | triangles, quadrilaterals, hexagon types 1-3, pentagon types 1-13 |
| M2 Fission (congruent dissection) | cut a known filler into k directly congruent pieces | all | cube, rhombohedron, RD, 14-I, 16-I, prisms, ten-of-diamonds, honeycomb cells, Koch regions |
| M2a Halving through a 2-fold axis | any plane containing the axis; family by its angle; the face count depends on which faces it cuts | G74b, G76-G82d | symmetric tetrahedra, 5-XII, clam, diamond-seven, ten-of-diamonds, cells |
| M2b Half-planes at 120° (or 90°) through a 3-fold (4-fold) axis | | G77, G80, G82e | cube, rhombohedron, 16-I, 13-III, seven-cube cluster, capped cubes |
| M2c Explosion from the centre | centre to faces (pyramids) or to edges | G72, G77, G82d | cube (6 pyramids), 14-I (24 and 4 pieces), Sommerville No. 1 (four No. 4) — **only where all pieces are congruent** |
| M2d Centre plane of a centrally symmetric filler | | G78, G82e | parallelepipeds (7-XVI), pencil cube, symmetric hexagonal prism |
| M3 Screw (twist) division of a prism | fixed cut plane; prism turned 360°/m and advanced d each step; one segment or j adjacent segments | G74b §4 (m = 3), G77 §3 (m = 4), G81o §2 (m = 6) | equilateral triangular, square, regular hexagonal prism |
| M4 Augmentation | lengthen parallel edges by h (insert a prism slab) | G74b §3, G78 (7-XIV, -1 types), G81o (-1 types) | family-1 tetrahedron, diamond-seven, 7-XXVII/XXVIII/XXIX, 8-XXI-XXIII |
| M5 Reduce a length to zero | shortest lateral edge -> 0 (edge removed: "-0") | all | truncated prisms, honeycomb cells |
| M6 Fusion | join two (identical, different, or opposite-hand) fillers along matching faces of a common tiling | G76, G77 §10, G81o §6, G82e §3, G82d | Sommerville No. 1, 2, 4; 7-XIII, XIV, XVII, XVIII, XXVII, XXIX; prism slabs |
| M7 Two-layer honeycomb cell | layer of prisms; second layer shifted; corrugate the interface with equal slopes; equal or alternating heights; eccentric placement | G78, G79, G81d | square, rectangle, rhombus, parallelogram, trapezoid, regular and Type-3 hexagon, triangle, Type-4 pentagon |
| M8 Gabling a slab | corrugate both faces of a slab of rhombohedra in crossing directions | G81o | rhombohedra |
| M9 Affine / axial deformation | stretch along a direction all copies share (one orientation, or orientations equally inclined to it) | G79, G80, G81d, G81o, G82e | 14-I, pencil cube, equilateral octahedron, capped cubes, seven-cube cluster |
| M10 Non-convex parents | dissect a non-convex space-filler into convex congruent parts | G78, G80, G81o, G82e | Stein's 7- and 13-cube crosses, half-cube cross, seven-cube cluster |
| M11 Computer-derived Dirichlet regions | take Koch's regions that need only directly congruent copies, then halve | G82e, G82d | Koch 1972 (cubic lattice complexes) |
| M12 Dehn screen | angle sums vs rational multiples of π (necessary condition only) | G72 §4 | pentahedra |

His stated convention: a tile must fill space with directly congruent copies only where he says so (G82e p. 297; G82d p. 40 drops
the one Koch decahedron that needs both hands); elsewhere (G72 Table I, fusion of opposite-hand pairs) mirror images enter.

---

## 4. GAPS (ranked by how directly an exact test settles them)

Each gap is a question Goldberg's method did not reach or he did not tabulate; "not tabulated" is checked against his LATER
papers in this series (all held except G74a). Nothing below is claimed new: later literature (after 1982) is not checked in this
step except where named.

**Worked example (the template for gap 1 and gap 2).** The trapezoid pyramid of the trapezo-rhombic dodecahedron (12-VI): apex at
the centre, base an isosceles trapezoid with parallel sides 1/sqrt6 and 2/sqrt6, legs sqrt6/4, height 1/2 (hcp distance 1), fills
space by itself (study 2026-12-04-torus-sat-batch, torus SAT, 4 copies per period, exact model). Its tiling: columns of an
equilateral triangular prism (cross-section side 1/sqrt3), every column cut by slanted planes, consecutive pieces related by
half-turns about axes across the column. By edge lengths and by which base corners carry which side edges it is none of 5-II-0,
5-VIII-0, 5-IX, 5-X, 5-XIII-0, 5-XIV-0, 5-VI-0, 5-III, 5-IV (comparison in that study; 5-XV of G77 is a half of the double pyramid
6-XVI and is still to be compared). Goldberg's G74b §4 cuts the same prism but matches the cut triangles by DF = AB, DE = BC,
EF = AC and stacks by a 120° screw; the pyramid's triangles match the other way round. Why his method missed it: (i) he exploded a
solid from its centre only when all pieces were congruent (M2c), and the TRD's 6 rhombus and 6 trapezoid pyramids are not; (ii) his
prism-cutting (M3) used only screws, never half-turns about axes across the prism.

1. **Face pyramids of non-isohedral cells, each tested alone** (M2c without the congruence requirement). For each of Goldberg's
   cells with a natural centre (12-I to 12-X, 14-I to 14-VIII, 13-I to 13-V, 9-faced capped cubes, bee-cell, pencil cube, 16-I),
   take each congruence class of centre-to-face pyramid and ask whether it tiles alone. Tool: exact pyramid coordinates + torus SAT
   (as in 2026-12-04), then exact congruence against Goldberg's tables. Cells with pentagonal faces (the nine-faced capped-cube cell
   of G81d p. 80 with four pentagons; 13-I, 13-II, 14-V) give **pentagonal pyramids**: G77 p. 99 says the pentagonal pyramid "is not
   represented among the space-filling hexahedra", and Grünbaum and Shephard 1980 (PDF p. 9) say "it appears to be unknown whether
   there exists any stereohedron which is a pentagonal pyramid". A SAT model would settle a named open question by construction.
   (Status after 1980 to be checked first: Schmitt's survey and later stereohedron literature.)
2. **Half-turn version of the prism cut (G74b §4).** Truncated triangular prisms of equilateral section whose two cut triangles are
   congruent by a correspondence that swaps two lateral edges (half-turn about an axis across the prism), columns stacked by
   half-turns; the TRD trapezoid pyramid is a member with a cut through a lateral-edge point (F = C). Derive the parameter family,
   then test (a) membership of each member in 5-XII / 5-XIII / 5-XIV by exact congruence, (b) the column tiling exactly. The same
   for the square and regular hexagonal prisms (G74b §6, G77 6-IV/6-V, G81o 8-I-1/8-I-2 use only screws). First direct check: the
   3-copy truncated prism of 2026-12-04 plan A (parallel edges 2/sqrt6, 3/sqrt6, 4/sqrt6, congruent end triangles) against 5-XIV-1
   and 5-XII by exact congruence.
3. **Families Goldberg named but never tabulated.** (a) G78 p. 183, halves of 7-XXX through its axis: "an infinite family of six-faced
   space-fillers and an infinite family of eight-faced space-fillers" — absent from G80 (hexahedra supplement) and from G81o's list.
   (b) G82e p. 299, halves of 9-XXIII and 9-XXIV cutting fewer faces: "new space-fillers of seven and eight faces" — published after
   G81o; not tabulated. (c) G78 p. 183, 5- and 6-faced parts of the capped cubes of the crosses — after G72/G74b/G77; not tabulated
   (compare with 5-III/5-IX by exact congruence). (d) G76 p. 523 "an infinite family of topologically similar" space-fillers
   containing the diamond-seven and the ten-of-diamonds — never written down. (e) the 11-faced fillers (G82d: four 7-XXVII, 74-74;
   G81o: halves of 16-I): Goldberg has no 11-face paper. Tool: exact construction (each piece is a filler by construction), then
   exact congruence to dedupe against all his lists; Dehn invariant as a cross-check.
4. **Dehn invariant of every tabulated family** (M12 done with angle sums only). Compute the exact Dehn invariant as a function of
   the parameters for 5-I to 5-XV and the screw/halving families; verify his Σ column (Table II gives Σ = 52π/12 − α for 5-XI and an
   α-dependent Σ for 5-II-0, where G72 p. 442 says "one must use the more general linear form"); use the invariant as the screen for
   every candidate in gaps 1-3. Tool: Dehn invariant (exact).
5. **Koch and Koch-Fischer Dirichlet regions, divided by Goldberg's rules.** G82d p. 41: "Similar divisions of the space-fillers
   described in (Koch & Fisher 1972) should produce new space-fillers." Also the Koch decahedron needing both hands (G82d p. 40) and
   the 17- and 18-face plesiohedra (Löckenhoff-Hellner). Tool: exact Voronoi cells of the point sets (recomputed, not copied), axis
   halving, exact congruence. Blocker: Koch 1972 and Koch-Fischer 1972 not held.
6. **Paver updates since Goldberg.** Prisms on pentagon types 14 (Stein 1985) and 15 (Mann, McLoud and Von Derau 2015) are
   space-fillers by construction (later literature, not read here); G78 halves (-s, -s-0) exist only for types 1, 2, 3, 4, 9; G80 gives
   types 10-13 as prisms only. Which members of types 5-8 and 10-15 have a mirror line or a 2-fold axis, giving halves? Also M7 (two-layer
   corrugated cells) applied to pavers he did not use (pentagon types other than 4; general Type-1 and Type-2 hexagons). Tool: exact
   construction; torus SAT only to confirm cells.
7. **Combinatorial-type coverage.** Heptahedra 16 of 34 types found (G78 p. 181), octahedra 26 of 257 (G81o p. 328), enneahedra 31 of
   2606 (G82e p. 300), decahedra "many more ... yet to be found" (G82d p. 42), n = 15 open (G79 p. 491). Tool: torus SAT can certify
   a found member of a missing type but cannot exclude a type; rank low except where gap 1 produces candidates.
8. **Housekeeping** (no search needed): 6-III-1..4 vs 6-III-1/-0 (G77), 9-XIX duplicate (G82e), 7-XXXVI's home (G81o), 8-XXXVII /
   8-XXXVIII missing, 8-XXXIX (G82d). Needed before any concordance of symbols with DICTO's pieces.

---

## 5. LEADS
- Fetch the two missing items by free legal routes: G74a (Elsevier open archive of J. Combin. Theory A, by hand) and G80a (UPC
  Structural Topology archive); add both to the library.
- Step 2 starting point: gap 2's first check (3-copy truncated prism vs 5-XIV-1, exact congruence) and the 5-XV comparison for the
  TRD pyramid; both are hand-sized.
- Gap 1 batch plan: list the cells, their centres and pyramid classes; pilot with the 12-V and 12-II cells (closest to 12-VI).
- Literature check before any claim on the pentagonal pyramid: Schmitt (2016) survey and the stereohedron literature since 1980.
- Record each settled gap in the Concordance with Goldberg's symbol as the cross-reference.

---

## Step 2a: our solids against Goldberg's tables; the pentagonal pyramid literature (5 Dec 2026)

**Purpose.** Decision 3: say for each of the three new space-fillers of study 2026-12-04-torus-sat-batch (plan B shapes
(a), (c), (d); corners in its `data/shapes/shape_table.txt`, hcp distance 1) whether it is congruent or similar to a polyhedron
in Goldberg's tables. Decision 2 (literature part): the status of the space-filling pentagonal pyramid after 1980, and the cells
whose centre-to-pentagon pyramids can be put to the torus search. Pass condition: every verdict checkable from the stated
combinatorial type, Goldberg's own definition of the class, and an exact corner-by-corner (or invariant) comparison.
Exact checks: `scripts/step2a_check.py` (integer and rational arithmetic only; run `python3 -I step2a_check.py`).
Combinatorial types: Federico numbers by the number of spanning trees (Federico 1975, Table I, column "Complexity": "the number
of spanning trees of the graph") and the automorphism-group order.

### Verdicts

| shape | type (Federico) | verdict |
|---|---|---|
| (a) octahedron, 8 triangles, 6 corners all of degree 4 | F300 (complexity 384, automorphisms 48) | **not in any held table** |
| (c) hexahedron, 2 triangles + 4 quadrilaterals, 7 corners | F8, 42-16 (complexity 224, automorphisms 4) | **Goldberg 6-II-0** (1977), the member with 60° rhombic section |
| (d) octahedron, 5 triangles + 2 quadrilaterals + 1 pentagon, 8 corners | F271, 125-44 (complexity 1122, automorphisms 2) | **Goldberg 8-XXIII construction** (1981), member with cut fraction 1/3 and equal heights; see the caveat |

**(a) Not in Goldberg's tables.** Among all of Goldberg's tabulated octahedra (G81o table; G82d adds only 8-XXXIX, F235) the
only one with face formula 8 (eight triangles) is 8-V, "Deformed equilateral octahedron, F300, 12 edges, 8-60" (G81o p. 329).
By its construction (G81o §3, pp. 324-325) 8-V is two square pyramids of a cube (centre to face) joined at the square, then
"deformed in the same way by an expansion or a compression along the line x = y = z": a linear image of a centrally symmetric
octahedron, hence centrally symmetric for every value of the parameter (a similarity is also linear). In (a) the midpoints of the
three pairs of opposite corners are three different points (A+F, B+E, C+D differ; script), so (a) is not centrally symmetric and
is no member of 8-V, nor similar to one. The half of 8-V (8-XXIX, F191) and all other octahedra have other types. G76 (eight-faced
fragments of the octagon-ten) and G78 p. 183 (an "infinite family of eight-faced space-fillers" from 7-XXX) are tabulated, where
at all, in G81o (8-X, 8-XI) or not at all (the 7-XXX family has no table entry to compare with; its pieces come from a hexagonal
prism and contain parts of its faces, not an all-triangle octahedron, by the description).

**(c) Goldberg's 6-II-0.** Goldberg's class (G77 §3, p. 103): "Every truncated prism of rhombic section with a plane of symmetry
and with rhombic bases is a space-filler, and is shown as 6-II. Two of these can be joined at congruent bases to make an inclined
prism." 6-II-0 (G77 p. 100): "Truncated rhombic prism, 11 edges, 1/2 of rhombic prism" (figure `figures/goldberg1977-p100-6-II.png`:
the two bases meet in a point on the hidden edge). Checks on (c) (script): its three parallel edges BC, DE, FG and the corner A
are the lateral edges (lengths 1/sqrt6, 1/sqrt6, 2/sqrt6 and 0); the normal section is a rhombus of side 1/sqrt3 with angle
120° at A; both bases GEAC and BADF are rhombi of side sqrt6/4; it has two mirror planes (Z -> -Z, and the plane through A and FG).
So (c) satisfies every condition of the class, with one lateral edge reduced to zero (11 edges): **6-II-0 with rhombus angle 60°,
the vanishing edge at an obtuse corner, lateral edges 0, a, a, 2a (a = 1/sqrt6) along the short diagonal**, up to scale. The
other 11-edge hexahedra are excluded by dihedral angles: (c) has only 60° and 120°, while 6-III-0 (rectangular section), 6-IV-0
and 6-V-0 (square section), 6-VIII (half-planes at 120° meeting a centre plane at 90°) and 6-XX-1 (isosceles right triangle
section) all have a 90° dihedral. Control: the half-turn about the line CE (in the base GEAC) carries a copy onto the base, and
the pair has all four lateral edges 2/sqrt6 with parallel bases, i.e. an inclined rhombic prism, as Goldberg says.

**Consequence for the trapezoid pyramid (corrects the scope of a claim in 2026-12-04).** The TRD trapezoid pyramid is the half of
(c) cut by the mirror plane through A, F, G (apex A, base BCGF). So the pyramid is **one half of Goldberg's 6-II-0 by a mirror
plane** (his method M2a), and its space-filling follows from G77 at once; the two halves are mirror images and each is achiral,
so they are congruent. The pyramid itself is still not one of his tabulated pentahedra: G72's 5-II-1/5-II-0 is the half of a
doubly truncated rhombic prism whose end triangles are placed differently (Table II part 1: dihedrals gamma, pi - gamma at AB, BC
but pi - gamma, gamma at DE, EF, and DE = b, FD = c; in the pyramid the two ends carry the same dihedrals, 60° and 120°, and the
cut edges have equal lengths in matching places), and the other pentahedra were excluded in 2026-12-04 (a'). The statement there
"Prior art for the trapezoid pyramid alone: not found" stays true for the piece as a listed polyhedron, but its filling property
is a direct consequence of Goldberg 1977 and must be credited to that construction in any write-up. The same halving of every
6-II-0 (any rhombus angle) gives a one-parameter family of space-filling trapezoid pyramids not in his tables.

**(d) Goldberg's 8-XXIII construction.** By type, (d) is F271; Goldberg's F271 entries are 8-XXI, 8-XXII, 8-XXIII (G81o p. 332:
"join of two 7-XXVII / 7-XXVIII / 7-XXIX of different heights"; figure `figures/goldberg1981o-p332-8-XXI-XXIII.png`), and
F265 (8-XXXIV) has the same face and vertex formulas but another graph (complexity 1008, Federico p. 480,
`figures/federico1975-p480-F261-F271.png`).
- *The construction, read from G78.* 7-XXVII (G78 p. 182): "A square prism can be divided into eight congruent heptahedra by 16
  triangles which have a common vertex at the center of the prism. These triangles pass through midpoints or one-fourth points of the
  edges of the prism. Four triangles have a common vertex at the center of one square face, and four other triangles have a common
  vertex at the center of the opposite square"; 7-XXIX is "a similar division of the equilateral triangle prism into six congruent
  heptahedra" (`figures/goldberg1978-p179-7-XXIX.png`). Fitting the cube drawing of 7-XXVII (its edge ticks mark quarter points)
  gives the piece at a bottom corner c: corners c; the point at fraction f of the bottom edge c->c1; the point at fraction 1 - f
  of the bottom edge c->c2; the bottom-face centre B; the prism centre O; the midpoint m of the lateral edge at c; and the point
  at fraction f of the top edge above c->c2 (square: f = 1/4). The bottom-face centre carries a pinwheel of n triangles O, B,
  (point at fraction f). Its 7 faces: three prism-face parts, two pinwheel triangles, the triangle O, q2, X and the quadrilateral
  q1, O, q2, m, which is planar for every f (the midpoint of q1 q2 lies on the line m O). Our check (not in Goldberg): for the
  triangle, square and hexagon prisms the piece is convex with exactly 1/(2n) of the prism volume for every 0 < f < 1/2, and the
  faces match between neighbours, so the division works for every such f and every height. The 7 corners of the 7-XXIX drawing
  and the degree-4 corner X seen there match this piece (read by eye from the drawing, not a scripted check).
- *The join.* The only face of a 7-XXIX piece independent of the prism height is the base quadrilateral c, q1, B, X; joining two
  pieces there (one reflected) merges coplanar faces into: triangle m1 q1 m2, pentagon m1 q2' X q2'' m2 (in a side plane of the
  column), the two vertical triangles O1 q1 O2 and O1 X O2 (meeting along the column axis), and quadrilaterals q1 O1 q2' m1,
  q1 O2 q2'' m2 and triangles O1 q2' X, O2 q2'' X: 5 triangles, 2 quadrilaterals, 1 pentagon, 8 corners, F271, as Goldberg states.
- *Corner-by-corner match (script, exact).* With column edge BC (dihedral 60°), triangle side s = sqrt3 (the distance from line
  BC to line DE is 1 = s/sqrt3), f = 1/3 and h1 = h2 = 1/(2 sqrt6): q1 = A, X = H, m1, m2 = C, B, O1, O2 = E, D, q2', q2'' = G, F.
  The column axis is DE (dihedral 120°, the angle between consecutive pinwheel triangles); the join plane is Z = 0, the mirror
  plane of (d). All eight corners coincide, so (d) is congruent to this member (not merely similar).
- *Caveat (stated, not hidden).* (i) Goldberg gives no cut fraction for the triangular prism; "similar division" to 7-XXVII with its
  "midpoints or one-fourth points" may mean f = 1/4. A fit of his 7-XXIX drawing gives f about 0.28 (the 7-XXVII drawing, known
  f = 1/4, fits 0.29), so the drawing does not decide between 1/4 and 1/3. (ii) His caption says "of different heights"; ours are
  equal. In G82e p. 299 he writes for the analogous fusion of two 8-XXVII "of the same height or of different heights", so equal heights belong to
  his construction. **Verdict: (d) is a parameter value (f = 1/3, h1 = h2) of Goldberg's 8-XXIII construction; it is his drawn
  instance only if his 7-XXIX uses one-third points.** It is not new as a space-filler of a known construction.

Known non-Goldberg space-fillers: none of (a), (c), (d) appears in Grünbaum-Shephard 1980, in Wikipedia "Space-filling
polyhedron" (READ 5 Dec 2026) or in MathWorld "Space-Filling Hexahedron" (READ 5 Dec 2026; it shows no pentagonal pyramid and none
of our shapes). So (a) remains the only one of the three not found in the sources checked.

### The space-filling pentagonal pyramid: status

- Goldberg 1977, p. 99: "There are seven varieties of general convex hexahedra [5]. Six of these are found among the space-filling
  hexahedra. The seventh, the pentagonal pyramid, is not represented among the space-filling hexahedra."
- Grünbaum and Shephard 1980, p. 959 (READ): "However, it appears to be unknown whether there exists any stereohedron which is a
  pentagonal pyramid. It is not even known whether there is any (locally finite) tiling of E3 in which each tile is a pentagonal
  pyramid, without any requirement of congruence!" (Their "stereohedron" is an isohedral convex polyhedron, p. 953; the question
  for monohedral, not necessarily isohedral, tilings is equally open in their text.)
- **The weaker question (no congruence) is settled:** E. Schulte, Tiling three-space by combinatorially equivalent convex
  polytopes, Proc. London Math. Soc. (3) 49 (1984) 128-140: for every convex 3-polytope there is a locally finite tiling of E3 by
  polytopes combinatorially equivalent to it (not face to face in general). Seen through the abstract-level statements in
  Schulte's survey (arXiv:1005.3836, READ: "in ordinary space E3 every convex polyhedron is a combinatorial space-filler") and in
  Harriss, Schattschneider and Senechal, Tilings, Handbook of Discrete and Computational Geometry, 3rd ed. (2017), ch. 3 (READ,
  preliminary version): "in E3, every convex 3-polytope is the combinatorial prototile of a monotypic tiling [Sch84a]". The
  face-to-face version for simplicial polytopes: Grünbaum, Mani-Levitska and Shephard, J. London Math. Soc. (2) 29 (1984) 181-191
  (does not cover the pentagonal pyramid, which is not simplicial). Schulte 1984 itself: publisher page refused (HTTP 403), not read.
- **The congruent question (a pentagonal pyramid filling space with congruent copies) : no settlement found** after 1980 in the
  sources checked, which say nothing on it (Schulte 2010 survey, Handbook ch. 3 2017, MathWorld, Wikipedia, arXiv full search).
  Not reached: M. Schmitt, On Space Groups and Dirichlet-Voronoi Stereohedra, dissertation, FU Berlin 2016,
  doi:10.17169/refubium-14374 (the "Schmitt survey"; the author is Moritz Schmitt, not Peter Schmitt; repository page behind a
  bot check, not read); Danzer, Grünbaum and Shephard, Does every type of polyhedron tile three-space?, Structural Topology 8 (1983)
  3-14 (not found on line in this session; the Structural Topology archive should hold it).
  Status line: **open as far as checked (Grünbaum-Shephard 1980 p. 959; no later settlement found); the non-congruent version was
  answered by Schulte 1984.**

A direct route found while reading (an idea, to be tested, not a result): a hexagonal pyramid whose base is centrally symmetric and
whose apex lies over the base centre has a 2-fold axis; any plane through the axis that cuts two opposite base edges divides it
into **two congruent pentagonal pyramids** (Goldberg's M2a). So any space-filling hexagonal pyramid of that kind gives a
space-filling pentagonal pyramid. The hexagonal pyramid does not appear among Goldberg's 16 heptahedron types (G78: no hexagonal
pyramid in the table).

### Candidate cells for the torus search (ranked)

Exactness note: a Voronoi cell of points with rational coordinates has rational corners, so every Voronoi candidate below is exact
in a cubic integer frame; the generator lies inside its own cell, so all centre pyramids exist. Face counts and pyramid classes
below are a double-precision SCREEN (scipy Voronoi on 5 x 5 x 5 cells, corners rationalised with error below 1e-16); recompute
exactly before use. Our search tool currently works in the hcp frame; the cubic candidates need a cubic frame.

1. **A15 (Cr3Si / beta-W type, Pm-3n), site 2a, Voronoi cell = the pyritohedral dodecahedron of the Weaire-Phelan structure
   (planar-faced version): 12 pentagons, one pyramid class of 12.** Points 2a (0,0,0), (1/2,1/2,1/2); 6c (1/4,0,1/2) and the
   five like it; corner denominators 16, 24, 32. Source of positions: the standard A15 structure; the foam: D. Weaire and R. Phelan,
   Phil. Mag. Lett. 69 (1994) 107-110 (cited, not opened here). Single class: the cleanest test.
2. **Halves of the truncated octahedron's hexagonal pyramids** (centre of 14-I to a regular hexagon, cut through the axis and two
   opposite edge midpoints): two congruent pentagonal pyramids by construction; corners rational (truncated octahedron corners are
   the permutations of (0, ±1, ±2)). Also the hexagonal-prism centre pyramids halved the same way (exact in an affine frame).
3. **C15 (MgCu2, Fd-3m), site 8a, Voronoi cell Z16: 12 pentagons + 4 hexagons, one pentagonal-pyramid class of 12.** Points 8a
   (1/8,1/8,1/8), (7/8,3/8,3/8) + F; 16d (1/2,1/2,1/2), (1/4,3/4,0), (3/4,0,1/4), (0,1/4,3/4) + F; denominators 48, 80, 96.
4. **Goldberg's nine-faced capped cube cell** (G81d p. 80: "four rhombs, four pentagons and a square"): one class of 4 pentagonal
   pyramids for any apex on the 4-fold axis, a one-parameter family; rational for a rational corrugation height. Exact coordinates
   to be built from his recipe (layer of cubes, second layer shifted by half a cube, interface corrugated).
5. **A15 site 6c, Voronoi cell (Weaire-Phelan tetrakaidecahedron, planar version): 12 pentagons + 2 hexagons, two classes (8 + 4).**
6. **C15 site 16d, Voronoi cell Z12: 12 pentagons, two classes (6 + 6).**
7. Prisms on Goldberg's pentagon pavers (7-I to 7-XL; pentagon types 1-15): centre to pentagonal end face; infinite families,
   exact for rational pentagons; apex inside.
8. Goldberg's 13-I, 13-II, 14-V (G79): cells with pentagonal faces; coordinates to be built from his recipes (not extracted here).
9. Sigma (P4_2/mnm, 30 sites) and Z (Zr4Al3 type, P6/mmm, 7 sites) Frank-Kasper phases: their site coordinates have free
   parameters (sigma x, z; Z the 4h height), so an exact cell needs an agreed ideal choice; lowest rank.

### Sources checked (5 Dec 2026)
READ (library, page images at 240-500 dpi where tables are drawings): Goldberg 1977 pp. 99-107 (text, table p. 100-103, figure
of 6-II); Goldberg 1981 octahedra pp. 323-335 (text and all table captions; drawings p. 332); Goldberg 1978 pp. 175-184 (text of
§§4-5, table p. 179 drawings of 7-XXV to 7-XXX); Goldberg 1972 Table II part 1 (5-II rows); Federico 1975 Table I (rows 4-10, 252-301,
column definitions p. 481) and Fig. 3 p. 480 (diagrams 253-276); Grünbaum-Shephard 1980 pp. 953, 959. Skimmed (grep of text):
Goldberg 1976 §§3-4, 1979, 1980, 1981 dodecahedra p. 80, 1982 enneahedra p. 299.
Web, 5 Dec 2026, queries: "tiling space with pentagonal pyramids stereohedron solved"; "Peter Schmitt survey space-filling
polyhedra open problems pentagonal pyramid"; "Tiling three-dimensional space with polyhedral tiles of a given isomorphism type
Schulte 1984"; "Schmitt 2016 space-filling polyhedra Dirichlet stereohedra ..."; "pentagonal pyramid space-filler OR stereohedron
..."; "mathoverflow tile space congruent pentagonal pyramids"; "Grünbaum Mani-Levitska Shephard 1984 pyramid ..."; "Danzer Grünbaum
Shephard Does every type of polyhedron tile three-space ..."; arXiv API abstract search "pentagonal pyramid" (3 hits, none on
tiling); OEIS search "space-filling hexahedra" (no hit). READ: Schulte arXiv:1005.3836 (ar5iv text), Handbook DCG ch. 3 (2017
preliminary PDF), Wikipedia Plesiohedron and Space-filling polyhedron, MathWorld Space-Filling Hexahedron, SeqFan thread "The
space-filling n-hedron sequence" (E. Pegg, R. Houston, April 2026: counts compiled from Schmitt 2016; no pentagonal pyramid
mentioned). Refused or blocked: Schulte 1984 (Wiley, 403), Grünbaum-Mani-Levitska-Shephard 1984 (BORIS, bot check), Schmitt 2016
(Refubium, bot check).

### LEADS
- Credit line for any write-up of the trapezoid pyramid: its filling follows from Goldberg's 6-II-0 (1977) by halving; route this to
  the 2026-12-04 study and to the paper that uses it before the draft reaches DICTO.
- Fetch by hand (free): Schmitt 2016 dissertation (Refubium), Danzer-Grünbaum-Shephard 1983 (Structural Topology archive),
  Grünbaum-Mani-Levitska-Shephard 1984 (BORIS open copy); check each for the pentagonal pyramid.
- Torus search pilot: candidate 1 (A15 2a pyramid) and candidate 2 (half of the truncated-octahedron hexagonal pyramid) in a cubic
  frame, with the cube's square pyramid as positive control.
- Settle the 7-XXIX fraction question by reading a higher-resolution scan or the figure in another copy of G78.

## Goldberg 1974, Three infinite families of tetrahedral space-fillers: now READ (5 Dec; copy from DICTO, Elsevier open archive, kept outside the library repository; library link entry)
J. Combin. Theory A 16 (1974) 348-354. Table I: the five tetrahedra known in 1972 (Sommerville Nos. 1-4 = Baumgartner T1, T2, T3 and Hill's types;
Baumgartner's T2 is not in Sommerville). Section 3: a right prism of equilateral cross-section (edge e) with points A..F at heights
0, a, ..., 5a on the three edges in turn; the inclined prism ABCDEF splits into three congruent tetrahedra ABCD, BCDE, CDEF (first family,
b^2 = e^2 + a^2, c^2 = e^2 + 4a^2, a/e free); halving through BC and the midpoint of AD gives the second family, through AD and the midpoint
of BC the third (Table II; the third satisfies Dehn's condition only through a non-trivial linear form). p. 352: Sommerville "seemed to think"
the prisms need mirror pairs to bundle; Goldberg: "identical inclined triangular prisms can be assembled into infinitely long prismatic
fibers ... even when the triangular prisms (and their components) are directly congruent" (Fig. 4, double layers adjoined "in an infinity of
ways, by relative sliding and rotation"). p. 354: "No other tetrahedral space-fillers are known, but a proof of their non-existence is not available."
Bearing on our work: the same equilateral-prism column as the TRD trapezoid-pyramid tiling (cross-section side 1/sqrt3, hcp distance 1),
with points stepped along the edges; Goldberg's fibres stack by translation and screw, our column by half-turns (study 2026-12-04-torus-sat-batch).
Gap noted: the free "sliding and rotation" of double layers (p. 352) gives uncountably many tilings, a natural source of non-periodic tilings by
one tetrahedron; to be compared with the bridge aim (periodic vs aperiodic).

## Narcissus against Goldberg's 10-XII (5 Dec, DICTO "Narcissus is Goldberg's"; "1 ok")
- Combinatorial type matches 10-XII (1982 decahedra; checked 5 Nov). Goldberg's construction (1982, p. 41): 10-XII = 7-XXIX joined at its
  lateral face with its mirror image; 7-XXIX = 1/6 of an equilateral triangular prism (1978, p. 179: "Doubly truncated quadrilateral prism,
  F42, 12 edges"; the division is shown only as a drawing, no fraction given).
- Narcissus splits by its mirror plane through a mid corner into two mirror heptahedra with 7 faces (4 triangles, 3 quadrilaterals) and
  12 edges, volume sqrt2/8 each: the structure of 10-XII.
- Volume coincidence checked and REJECTED as a decomposition: three Narcissi have the volume of the equilateral prism of side sqrt3 and height
  sqrt(2/3), but Narcissus does not fit inside that prism (its hexagon's corners reach radius 1/sqrt3, beyond the prism's inradius 1/2).
- So the metric identity of Narcissus with Goldberg's drawn 10-XII is still OPEN: it needs the exact division of the triangular prism into
  six 7-XXIX (to be reconstructed from his drawing and the analogous 7-XXVII, 1/8 of a square prism, McPherson's division).

## CORRECTION (5 Dec, evening): the TRD trapezoid pyramid = Goldberg's 5-II-0 (1972) at rhombus angle 120 deg
Step 2a and the "worked example" gap above excluded it by reading the printed 5-II-0 cells, which are misprinted (study
2026-12-05-goldberg-revisited: the construction gives DE (c, gamma), EF (c, pi - gamma), FD (b, pi/2) where the table prints DE (b, pi - gamma),
EF (c, gamma), FD (c, pi/2)). With the corrected row it matches exactly. So it is NOT a gap in Goldberg's tables; the half-turn-stacking
"gap" built on it must be re-examined before it is listed.

## Order (DICTO 10 Dec 2026: "we will do goldberg in order and treat narcissus accordingly")
Goldberg Revisited goes part by part in Goldberg's order; the Narcissus = 10-XII question (metric identity; 7-XXIX as one sixth of the triangular prism) is settled in the part covering 7-XXIX and 10-XII, not ahead of it.
