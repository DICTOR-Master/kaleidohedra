# Cross-check of the week: this week's results against every earlier DICTO paper (4 Dec 2026)

DICTO 4 Dec: "we need to be doing this kind of thing with the concordance ... backtracking and crosschecking when new discoveries
happen" -> "1 ok" (a full cross-check of the week). Rule: backtrack and cross-check (memory note of 4 Dec). With Claude (Anthropic).

Purpose: find every earlier statement (#1-#125, the books, the Concordance gaps) that this week's results confirm, contradict, or
repeat, so that nothing is claimed twice, no credit is missed and no earlier statement stays wrong.
Pass condition: every hit judged; every promising link checked exactly or left as a LEAD with its check named.

Method. For each result its objects and names were listed and searched with papers/dicto-concordance/crosscheck.py (Concordance
papers, concepts, names, gaps, strands and the text of every released paper): heptahedr, truncated tetrahedron, rhombohedron,
parallelepiped, Goldberg, fullerene, C60, cage, vertex star, Voronoi, Delaunay, cuboctahedr, orthobicupola, J27, trapezo(-rhombic),
rhombic dodecahedron, chamfered cube, Möbius, Cleo-Icos, Antonius, golden rhombohedron, bipyramid, hendecahedr, 11-faced, nonagon,
hexagonality, Tacitus, silence, sonar, Steinhardt/Q4/bond-orientational, degree 3, Vacuus, fin, strut, excavated, dented, pit, skin,
permutahedron/permutohedron, truncated octahedron, quarter-cubic, octet, tetrahedral-octahedral, Conway, Torquato, pyrochlore, Dehn,
1/27, 8/9, one third, corner cut, rhombic triacontahedron, cube pyramid, rock salt, triakis truncated tetrahedron, diamond, star,
gyrat, Kepler, carbon, graphene, Caspar, pentakis, roof, pyramid cut, hemi, piece-moving (about 1900 hit lines; the raw lists were
kept in the session scratchpad only). Hits in this week's own papers (#126, #127) and in the translated dictionaries were set aside.
The promising hits were read in the earlier paper itself (exact statement), then checked: by hand where the argument is short, and
by one exact job (below).

Exact job xcheck-week (scripts/crosscheck_exact.py, compute host, Fractions and sympy; logs/crosscheck_exact.out): 26 of 26
checks, FINAL ok. Controls: rock salt at weight 0 gives unit cubes (positive); at weight 1 the Na cell is the rhombic dodecahedron
and the Cl cell a point (negative for the Hemi RD hull); a tip at the wrong weight 1/3 is not the cell centre (negative); Q4 against
the decimals printed in #94 (positive).

Already running separately, not repeated here: #62's deltahedra against the Vacuus-Solids (study 2026-12-04-deltahedra-vacuus).

## A. CONTRADICTION (an earlier statement now seen to be wrong)

X1. #123 (Building Out the Centre of the Vacuus, v3), abstract, Section 3 and the Concordance name entry "Vacuus-Solid": "t runs
from 0 (the Vacuus) to 1 (the first pits close: the solid)"; "from the Vacuus (t = 0) to the solid (t = 1)". With #123's own
definition (tip c_f = lambda n_f / d_f, t = lambda / min d_f^2) this holds only when every face is equally far from O (Platonic and
Catalan solids). For the cuboctahedron, which #123's Figure 1 shows, Vacuus-Solid (cuboctahedron, 1) still has its 8 triangle pits
open (tip at s = 3/4 of the face distance) and has 9/10 of the volume (checks B3, B5). The family reaches the solid only at
t = max d^2 / min d^2 = 4/3 for the cuboctahedron. Results of #123 are unchanged (Theorem 1 is stated in the depth s). Fix at #123's
next version: "t = 1: the nearest faces close; the solid itself only when all faces are equally far from O".

## B. CREDIT NEEDED (a result of this week already in an earlier DICTO paper, or resting on one that is not cited)

C1. Book Two (Space-Fillers and Lattice Moves), new Chapter 3, Section 4 (study 2026-12-04-hemi-rd-to): DICTO's fourteen Hemi RDs
close into the chamfered cube Z (6 squares, 12 elongated hexagons, volume 15), the build fills Z except six cube pyramids, Z with unit
cubes at L + (2,0,0) fills space: this is already published, exactly, in The Permutohedron Paradigm (Book Seven, DICTO DOI
10.5281/zenodo.24239020), Chapter 5: Theorem 5.1 (hull and dents), Corollary 5.2 (not a permutohedron), Theorem 5.3 (the tiling,
487 separated pairs, same lattice L) and Remark 5.4 (Z does not tile by translations, Venkov-McMullen). The outline's Section 4 and the
study README name neither. New in the 4 Dec study, beside these: each outer half is the near half of a face-neighbour RD of Kepler's
tiling; on one rhombus a half fits in exactly 5 ways and only DICTO's keeps the cut faces on the hull; Z does not fill space by
congruent copies with any motions (dihedral count, which extends Remark 5.4 from translations to all motions); the dents' 24 walls are
the halves' 24 triangles. Action: Section 4 states Theorems 5.1/5.3 as told in the Paradigm (retold, with its DOI) and only the four
items above as new.

C2. The same tiling is a member of a family DICTO's papers already computed: it is the rock-salt power diagram of #53 (The Global Web
of Bonds) at weight lambda = 1/2 (Na-Cl distance 1, lambda = w_Na - w_Cl): the Na cell is Z/2 and the Cl cell the cube of side 1/2
(checks A1-A4, exact). #53 Table 2 gives rock salt's range (-1, 1) with Na-Na (hexagon) bonds exactly on (0, 1]; #55 (David and
Goliath) Table 1 lists the equilateral member at lambda = +-(4 - 2sqrt3) ("rock salt's equilateral chamfered cubes with cubes"; also in
the Bonds book before its Corollary 4). Neither the Paradigm Chapter 5 nor the Book Two outline cites #53/#55. Action: cite #53 (and
#55, Table 1) at Theorem 5.3 in the Paradigm's next version and in Book Two Chapter 3 Section 4: "Z with cubes is the rock-salt power
diagram at lambda = 1/2, one member of the chamfered-cube family of #53".

C3. #126 next version (Proposition 10, the vertex stars) and #127 v2 step 1 (study 2026-12-03-to-turn: T and O heptahedra in every
close-packed stacking, one star shape at every c atom and one at every h atom): these cells are exactly the T and O pyramids of #92
(Aristotle's Pyramid in Layers). #92 Main theorem: the face-to-face tilings by T and O are exactly the close-packed (Barlow) stackings,
one straight (c) or twisted (h) choice per layer; #92 Lemma 4: every corner has exactly one of two stars, the straight star of the
octet (neighbours on a cuboctahedron) or the twisted star (neighbours on a triangular orthobicupola, mirror-symmetric in one flat
hexagon). The to-turn study cites only the classical gyrated honeycomb. With #92 the to-turn statement holds for every face-to-face
T/O tiling (all are stackings), and "exactly two star shapes" is #92 Lemma 4 for every tiling, not only the four words run. Action:
cite #92 Main theorem and Lemma 4 at point of use; use #92's words straight/twisted beside c/h.

C4. #127 v2 step 0 (study 2026-12-03-trd-twist, "Classical: the TRD is the RD with its lower half turned 60 deg"): stated in #98
(Narcissus and Covenant) Section 4 ("the trapezo-rhombic dodecahedron is made of the very same half: ... one turned by 60 deg, the TRD",
crediting Coxeter), with "among the classical solids only the cuboctahedron (to J27) and the RD (to the TRD) turn convexly". The c->h
star turn realises both of #98's convex turns at once (tips: cuboctahedron -> J27; dents: RD -> TRD; to-turn study, exact). Action:
cite #98 Section 4 in #127 v2 wherever the twist is used.

C5. The stars' sound (to-turn study: silence, sonar): #94 (The Silent Golden Station) Section 4 already reads the c/h word ball by
ball from the neighbour shell, Q4 = 0.191 at every straight ball and 0.097 at every twisted one. Exact here: Q4^2 = 7/192 (c) and
49/5184 (h), i.e. 0.19094 and 0.09722 (check C1). New in the to-turn study is the degree-3 statement (c silent, h loud: Q3^2 = 0 and
5/864, check C2). The sonar image is DICTO's from #109 (Silent Running; Alicia in Wonderland, Chapter 9). Action: any paper text on
the stars' sound cites #94 Section 4 for the c/h fingerprint and #109 for the sonar image; prior art for the hcp Q3 to be checked
before "new" (lead L12).

## C. CONFIRMED LINKS (exact)

K1. The vertex stars are Vacuus-Solids. At an atom of the tetrahedral-octahedral honeycomb (neighbours at distance R), every cell
centre round it (= Voronoi vertex) is #123's pit tip of the neighbour hull P at one weight lambda = R^2/2, so t = 1: the c star is one
third of Vacuus-Solid (cuboctahedron, 1) and the h star one third of Vacuus-Solid (triangular orthobicupola J27, 1), square pits flat,
triangle pits at depth s = 3/4; volume 3sqrt2/2 = 9/10 of P at R = 1, /27 = sqrt2/18 as in the to-turn study (checks B0-B6). By hand:
the 48 pyramids round the atom are the 8 tetrahedra less their pits over the opposite triangles and the 6 half-octahedra over the
squares, i.e. P less the triangle pits. Goes to: #126 next version (Proposition 10 (2) read as Vacuus-Solid) and #123 next version
(two members at t = 1 that are vertex stars; with X1).
K2. DICTO's 2 December cube build (study 2026-12-02-hepta-axis-rule): its hull {|x|+|y| <= 3, |x_i| <= 5/2} (volume 53) is three times
the rock-salt Na cell at lambda = 2/3 (check A8): a second chamfered cube of #53's family. Book Two Chapter 3 Sections 3 and 4 then
show two members of one family (lambda = 2/3 and 1/2). Goes to: Book Two Chapter 3 (one sentence, citing #53).
K3. Tacitus and the stars. J27's face normals (= the h star's dent directions) are silent exactly in degrees 1 and 2 (Tacitus study
table; check C3: Q3 = 0.0995). The pattern of all three star sets (c silent in 1, 2, 3, 5, 7, ...; h only in 1, 2) is the Tacitus
study's Theorem 2(a) with n = 3: turning a 3-fold cap keeps every silence of degree below 3; the octahedral symmetry of the c star
forces 1, 2, 3, 5, 7, 9, 11 (Theorem 1). Both are study results (2026-11-25-tacitus, 2026-12-03-to-turn), not yet in a paper. Goes to:
whichever paper first publishes the stars' sound (cite Tacitus Theorem 2(a) as the reason).
K4. Hexagonality Law and Window Law. One vertex star per atom, of the atom's own letter: the share of h stars is the hexagonality h
(#66's law, window g = 1). #127 Proposition 4 (a piece's values fixed by the letters of the four nearest planes) with #84's theorem
(g = 4): every mean contact value over a stacking is linear in the shares of the c/h words of length 4 (and not in general a line in h).
Goes to: #127 v2, one sentence citing #84.
K5. The 120 Möbius cones of the dodeca-Cleo study are the (2, 3, 5) Möbius triangles of #43 Kyushindo Cores / The Golden Cycle
(sides 20.905, 31.717, 37.377 deg). In #65's polar pair (120-cell: dodecahedron in 12 pentagonal pyramids; 600-cell core: 20 Cleo-Icos)
a pentagonal pyramid is 10 cones and a Cleo-Icos 6; volumes at the common midradius 5/6 + sqrt5/6 (5 D tetrahedra) and 1/2 + sqrt5/6,
D tetrahedron 1/6 + sqrt5/30, ratio Cleo-Icos : D tetrahedron (5 + sqrt5)/2 (check D1, by hand too). Consistent; nothing to change.
Goes to: the dodeca-Cleo write-up only (cite #43 for the triangle), no change to #65.
K6. Concordance gap row "the TRD heptahedra are numerical only; their prior art is unchecked" (loose, 3 Dec): the shape counts 36 + 6 + 6
are now exact (study 2026-12-03-trd-twist); prior art still open. Row status updated.
K7. Consistent, nothing to change: #126's body = 8/9 of its solid and the stars' 1/9 (same homothety); the Pyramid Cut slider stops T,
O, I and #44's theorem (at cut 1/3 every Platonic centre tetrahedron fills space alone; uncut, only the cube's pyramid does);
#127's contrast with #102 (diamond's closed walks equal for every stacking) is already cited there; #127 released text does not carry
the withdrawn 3 Dec claim (T-T bipyramid = the six-heptahedra body).

## D. LEADS (plausible, not checked here; each with its exact check)

L1. #39 PHE (and the name entry "upward step from the Ogdoecontahedron ... face counts of GP(3,0)") vs #126 Theorem 8: the icosahedron
build's skin 2 has the graph of GP(3,0) (C180). Check: graph isomorphism of the PHE's face-adjacency (dual) graph with the skin-2 bond
network (nauty or networkx on exact incidences).
L2. #95 / Ogdoecontahedron: the cut OG's corners sit at the 90 bond centres of C60; #126 Theorem 8: the dodecahedron body's pentagon
contacts are the 90 bonds of C60. Check: are the contact centroids on the 90 bond-centre rays (exact, Q(sqrt5))?
L3. #124 uses the Goldberg cores C60, C80, C140; #126 builds C140 = GP(2,1) from 140 heptahedra. Cross-reference only.
L4. #87 cites Constantino and de Souza (1998), a paper model of the sp3 carbon atom from the tetrahedron's four centre pyramids;
#126's tetrahedron body (four T heptahedra round the centre) and DICTO's "carbons and tetrahedra are closely connected". Check the
source before any credit line in #126 Theorem 8's discussion.
L5. #57 Chucky (19 corners, 13 faces, one nonagon, an ABAC octahedral-hole piece) vs #127 Theorem 5 (11 faces, one nine-gon): a near
miss, different solids; list it among #127's sources checked ("our own nonagon piece Chucky is 13-faced").
L6. Goldberg 1981 builds the reduced trapezo-rhombic dodecahedron 12-VI-0 from four heptahedra 7-XXIX (study
2026-12-03-goldberg-prior-art); the TRD twist's 12 new band pieces: check their Federico type against 7-XXIX and Goldberg's table.
L7. #98 Figure 3 caption: "Put on straight: gold meets gold (TRD); turned 60 deg: gold meets purple (RD)", while #98 Section 4 says
"put back straight, the halves make the RD; one turned by 60 deg, the TRD". The colours agree with the text (matching = TRD); the word
"straight" is used in opposite senses. Check Figure 3 by eye; at the next version write "flipped over the seam, no turn: ... (TRD)".
L8. Naming: #126 Proposition 10's "stars" are not DICTO's Star of #78 (face pyramids turned outward; Concordance concept "Star and
Star Halo"). Keep the classical "vertex star" (as #92 Lemma 4 and #126 already use) and never the bare word in a paper.
L9. Two different halves of the RD: the Hemi RD of the Paradigm and Book Two (cut across a 2-fold axis, elongated hexagon) and #98's
half (cut across a 3-fold axis, regular hexagon, the TRD's half, used in the TRD twist). Book Two must name the cut each time.
L10. #127 keeps the pyrochlore property in every stacking (each small-tetrahedron corner in exactly two); #102 Corollary 2 and #60
treat the pyrochlore network of every stacking. Check that #127's small tetrahedra are exactly #102's pyrochlore network (sites and
corner-sharing), stacking by stacking, before citing.
L11. Euclid's roofs (app, #8 world): at h = 1/phi the regular dodecahedron (Euclid XIII.17), at h = 1 Kepler's RD = cube + 6 pyramids
(Book Two Chapter 3 Section 3). The Concordance's weak link #48 <-> #55 ("one pyritohedral family at t = phi, phi^2, 2"): check whether
the roof height h maps to that t.
L12. Prior art for the hcp neighbour shell's degree-3 harmonic (Q3^2 = 5/864, Q3 = 0.0761) in the bond-orientational literature
(Steinhardt, Nelson and Ronchetti 1983 and later): check before calling the degree-3 c/h distinction new.
L13. Concordance gap rows #50 (which dissection fillers, Hill, Sommerville, Goldberg, the lattice moves reach) and #92/#93 (TRD centre
pyramids): the DICTO Heptahedra are Goldberg's 7-XVI/7-XVII (half parallelepipeds, study 2026-11-30 Goldberg 1978); Book Two Chapter 4
(One Move Each) could take them as a test of #50's moves. Check: the move that halves a parallelepiped through its centre.

## Counts
Contradictions 1 (X1); credits needed 5 (C1-C5); confirmed links 7 (K1-K7); leads 13 (L1-L13). Known and separate: #62 deltahedra.

## Files
scripts/crosscheck_exact.py (the job), logs/crosscheck_exact.out (26 of 26, FINAL ok). Report for DICTO:
papers/reports/2026-12-04-crosscheck (CROSSCHECK-2026-12-04.pdf). Concordance: errata (X1), next_versions (#123, #126, #127,
book-space-fillers, book-permutohedron-paradigm), waiting rows (K1-K4), gap rows (leads), loose row of 3 Dec on the TRD heptahedra.
