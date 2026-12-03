# The regular heptahedra and every diamond stacking (DICTO 2 Dec 2026)

DICTO: "it sounds like there may be a proper heptahedra and diamond stacking" → "paper" (a new paper, his choice) → "run necessary
to write it" + "app simulation for heptahedra" (Stackings World, his choice). With Claude (Anthropic).

## Construction
Regular tiling of the regular heptahedron (Conway–Torquato piece): H = tetrahedron (0,0,0),(3,3,0),(3,0,3),(0,3,3) with its three outer
corners cut at 1/3; tiling H + L and 4 − H + L, L the fcc lattice (2,2,0),(2,0,2),(0,2,2). Cores (truncated tetrahedra) on diamond
(quarter-cubic honeycomb, classical). Layer planes P_m: x − y − z = 4m, one per diamond double layer (spacing 4/√3).
For a word w (one letter per plane): at each h plane turn everything above by 60° about the diamond bond along the plane's normal.
The 60° turn about (1,−1,−1) is a rational matrix (entries in sixths), so every check is exact (Fractions).

## Results (every_word.py, exact; run on the compute host)
- Every plane P_m is free (no piece crosses it), so every turn, by any angle, still fills space (each half fills its half-space).
- every_word_all.out: 9 layers, radius 12, 1140 pieces: **all 256 words of 8 letters** pass: every inner core has 4 bonds, bonded
  cores share a whole hexagon, the letter of every bond across P_m is w_m (eclipsed = h, staggered = c), bonds inside a layer are c,
  pyrochlore kept (each small-tetrahedron corner in exactly 2). FINAL ok.
- every_word_long.out: 16 layers, radius 13, 2453 pieces: all c, all h, hc, hcc, Fibonacci (15 letters): all pass. FINAL ok.
  (First try failed: lattice range too small for 16 layers; the all-c control caught it; range now scales with the box.)
- Controls: all c = regular tiling (positive); upper half slid by (1,1,0) within the plane breaks the bonds (negative).

## Faces in a layer plane (plane_faces.py / .out; found in the pilot; DICTO asked "why pentagons, is that properly fitting")
Pentagon area = 7 triangle areas. Share of a face's area met across the plane:
- c layer: a triangle lies on part of one pentagon; a pentagon meets one triangle (1/7) + one pentagon (6/7).
- h layer: **a triangle meets one triangle whole**; a pentagon meets two pentagons (6/7 + 1/7).
- Hexagons always meet whole hexagons (the bond). Shares add to 1: the plane is closed from both sides.
- So the tiling is never face to face at pentagons (already so in the regular tiling); the letter shows at the triangles.
  Paper wording: "fills space, hexagon to hexagon", not "face to face".

## Open for the paper
- written proof for all words (free planes + rigid turn + one h and one c plane checked; the runs are the check).
- prior art: Conway–Torquato tilings, quarter-cubic honeycomb, diamond polytypes; list every source checked.
- each site hears its letter: studies/2026-12-02-heptahedra-trd-and-stacking (sites_walks).

## Contact network: sequences (contacts.py / contacts.out, exact; DICTO "yes add the sequences section to the paper")
Two pieces are joined when they touch along a positive area. Contacts found two ways (exact coplanar clipping; points on each face
located in the neighbour) agree on every inner piece; the neighbour rule taken from the box is consistent and closed, and counts are
made on the infinite tiling. Pipeline check: hexagon contacts alone give the diamond shells 1, 4, 12, 24, 42, 64, 92. FINAL ok.
- Every piece touches 10 pieces in every stacking (1 by its hexagon, the rest by triangles and pentagons).
- Regular tiling (all c): coordination 1, 10, 33, 72, 127, 198, 285, 388, 507, 642, 793, 960, 1143, 1342, 1557;
  closed walks 1, 0, 10, 18, 334, 1260, 16966, 90342, 1048894, 6818760, 72589000, 534911520, 5403643390, 43203679116, 423061803874.
- All h: coordination 1, 10, 43, 107, 202, 331, ...; closed walks 1, 0, 10, 18, 286, 1350, 13528, ...
- **A piece hears its letter at once**: in every word tested the coordination differs from the regular tiling's at shell 2 and the
  closed walks at length 3 or 4 (pieces with an h plane next to them). Contrast: diamond's closed walks are the same for every
  stacking (#102, Loop Equality). In hc and hcc the pieces split into two (hc) or three (hcc) sequences by their surroundings.
- OEIS searched 2 Dec 2026 (control: 1,4,12,24,42,64,92 finds A008253 diamond): 1,10,33,72,127,198,285,388 / 10,18,334,1260,16966,90342 /
  1,10,43,107,202,331,489: No results.
- To do before any OEIS text: a second independent count of the closed walks (transfer matrix over the periodic rule).

## Every stacking (every_stacking.py / .out; DICTO 2 Dec: "I conjecture that there are further stackings that we can prove for")
Locality: counts to network distance 2 (closed walks to length 4) involve pieces within s-distance 2D = 10 (D = 5, the largest
change of s along a contact, exact); their arrangement is fixed up to a rigid motion by the letters of the planes in that range
(Theorem 2: layers move rigidly). So the 7 planes j-4 .. j+2 around a layer decide everything; all 2^7 = 128 patterns were built
exactly (padding outside the window with c and with h: identical results for every pattern, the locality control). FINAL ok.
Results, for EVERY stacking (any word, periodic or not):
- every piece touches exactly 10 pieces;
- only six value sets (contacts, shell 2, closed walks 3, 4) occur: (10,33,18,334) regular, (10,34,18,332), (10,38,16,316),
  (10,38,20,302), (10,39,16,314), (10,43,18,286);
- a piece's values depend only on the letters of the four nearest planes (its own two and one beyond each side);
- own two planes include an h: never regular (shell 2 is 38, 39 or 43); own two planes c: regular, or 34 when the plane beyond
  on one side is h (one of the two kinds of piece of the layer); every piece is regular exactly when those four planes are c.
So DICTO's conjecture holds: Proposition 4 extends from the four computed stackings to every stacking.

## Second, independent count (walks_box.py / .out; DICTO "continue with independent counts")
No neighbour rule: one exact box of 8207 pieces per stacking (17 layers, radius 23), contacts by exact clipping, plain BFS and
walk counting only at centres whose whole reach is complete. All c and all h: shells to n = 6 and closed walks to n = 10 equal
contacts.out at both centres; a rim piece falls short (negative control). FINAL ok. The OEIS precondition "two independent counts"
holds for these terms (shells n <= 6, closed walks n <= 10); longer terms rest on the rule method alone.

## Lean (lean/DictoStacking; built on the compute host, Mathlib v4.35.0-rc2)
- Stacking.lean: Proposition 1 (free_planes, _f3, _f4, no_free_plane_f1), the 60 degree turn (rot: keeps s, keeps lengths, order 6),
  Theorem 2 (a) in general (turned_cover, turned_disjoint) and for every one-sided word and any axes (word_tiling). No sorry; axioms
  propext, Classical.choice, Quot.sound.
- Bonds.lean (2 Dec, job lean-bonds FINAL ok): Theorem 2 (b), bonds, at one c plane and one h plane, coordinates scaled by 6:
  sq108 (the 32 vectors of bond length), bonds_c / bonds_h (at every core a bond-length vector reaches a core iff it is one of four
  listed by s mod 24 and side), four, across (bonds cross the plane only along (6,-6,-6)), letters (staggered at c, eclipsed at h,
  and not the other), turned_iff (the remainder description of the turned cores = the 60 degree turn). Same three axioms.
- Technique note for the library: integer scaling + remainders turns "is a core" into Presburger arithmetic; omega proves it for all
  integers once the cases are split by kind of core first (splitting by everything at once timed out).
- Next: whole shared hexagons and corners in pairs (Theorem 2 (b), (c)); Proposition 3; the reduction (every plane of every word is
  one of the two checked cases).
- Hexagons.lean (2 Dec, job lean-hexagons FINAL ok): Theorem 2 (b), (c) at one h plane, scale 6. hexagons_h: across every bond
  the 6 vertices of the two cores facing each other coincide (whole shared hexagon, also across the turned plane). corners_h:
  every small-tetrahedron corner is a corner of exactly one other small tetrahedron (partner exists; among all cores whose small
  tetrahedron could have that corner only these two do). Found on the way: next to the plane (H cores at s = -9, turned HI cores
  at s = 9) some corners pair ACROSS the plane, farther out as in diamond; the first table (near cores only) was caught by Lean.
  Axioms: propext, Classical.choice, Quot.sound. Technique: kind of core and near/far split FIRST; membership in an if-defined
  list turned into plain conditions by a lemma (mem_Sm), since split_ifs does not split inside a membership.
- Reduction.lean (2 Dec): axis_free (any two crossing bonds give the same turned tiling: the axes differ by 12(i, j, i-j), the turned
  points by 12(j, j-i, i), a translation of the regular tiling), inThM_std / any_axis (so the bond and hexagon theorems hold for any
  crossing bond as axis), plane_shift ((0,12,12) keeps the regular cores and lowers s by 24: every plane to the next). Standard
  axioms. Technique: when omega times out on many unknowns, give it the algebra (shift lemmas proved by ring), then omega on few.
- Compose.lean (3 Dec, DICTO "go ahead with the composition step"; jobs lean-compose, lean-compose-ctl, lean-compose2 FINAL ok):
  Theorem 2 (b), (c) for EVERY one-sided word whose axes are diamond bonds crossing their planes (axesOK). composition: around
  every plane s = 4m the two layers of the word's tiling are exactly the frame images (a motion keeping squared distances, of
  integer points scaled 1/6) of a window of the reference inTh: across s = 0 (turned) for h, across s = -24 (regular on both
  sides) for c. Then, in real coordinates of the word's tiling: four_bonds (every core has exactly four cores at distance sqrt 3),
  hexagons (across every bond the six facing core vertices of the two ends are the same points), corners (every small-tetrahedron
  corner is a corner of exactly one other piece), letters_across (other neighbours of the two ends of a bond across a plane:
  squared distances 25/3 or 49/3 at h = eclipsed, 11 or 19 at c = staggered), letters_inside (bonds inside a layer: 11 or 19,
  every word), piece_offsets (the offset tables are the core vertices at thirds of the tetrahedron's edges and the small
  tetrahedron's corners O, Xi/3; all lie in the piece). Axioms: propext, Classical.choice, Quot.sound only.
  Method: each core is read from its NEAR plane (distance 3/2 in s), where all its bonds and shared corners lie in that plane's
  two layers; the neighbour across a layer's other plane is reached because the motions are affine (gw_diff) and a turn about a
  line along (1,-1,-1) keeps displacements along it (dl_axis).
  Negative controls (negctl_compose.py, all fail as they must; the unchanged copy compiles): letters swapped, five bonds,
  h window for every plane, unpaired corner, hexagon of four, inside-layer bonds eclipsed, axes not crossing bonds.
  Palomar layout prepared (not submitted, nothing pushed) on the compute host in a new folder hepta127-entry: Challenge/Solution,
  16 theorems (Proposition 1, the turn, Theorem 2 (a), (b), (c), piece_offsets), namespace HeptaStacking; entry_check.sh builds
  it, runs the comparator and a comparator negative control. Job hepta127-entry2 FINAL ok: build, all 16 theorems standard
  axioms, comparator accepted by the Lean, NanoDa and con-ron kernels; Challenge with five bonds rejected ("statement do not
  match"). Technique: Solution needs bridge lemmas (gw_eq, gZ_eq, ptw_eq, cores_eq, verts_eq) because a structurally recursive
  definition does not unfold on a variable, so the copy and the library's gw are not unified by plain unfolding; the packages
  must be hard-linked copies, since the comparator sandbox does not follow symlinks out of the entry folder.
  Library: Compose.lean copied to the master library (lib/DictoStacking), vendored into the entry byte-identical.
- Proposition 4 (a) in Lean (4 Dec; coordinator: "Proposition 4 BEFORE Proposition 3"; jobs hepta-p4rule, lean-cgeom, lean-cref,
  lean-crule, lean-cten FINAL ok). Contact = three common points not on a line (two convex pieces: a common region of positive
  area). prop4_rule.py (exact): per class of reference core, the candidates whose pieces can reach it and a certificate for each;
  every piece has 7 contacts in its layer and 2 + 1 (H) or 1 + 2 (HI) across its planes = 10 for all four letter pairs, agreeing
  with every_stacking.py. ContactGeom: the definitions, the line certificate, frames keep contacts, piece boxes, plane-lattice
  invariance. ContactRef (gen_contactref.py; 198 certificates, re-checked by Lean): the rule of 12 classes (in-layer at h and c
  windows, across h and c planes from below and above; across h from below is derived from above, by symmetry of touching, to
  avoid a 15625-case enumeration). ContactRule: the pieces of every word are frame images of reference pieces (pieceSet_ref);
  group: one group of contacts read from a class rule. ContactTen: ten_contacts, every piece of every word (crossing-bond axes)
  touches exactly ten pieces, listed by their cores. Standard axioms only. Negative controls: negctl_contacts.py (nine contacts,
  six in a layer, h read as c, a non-touching neighbour declared touching).
- Proposition 4 (b), (c), step 1 in Lean (4 Dec; job lean-cwalk, lean-cwalk-ctl FINAL ok): ContactWalk.lean. dl_add, dl_sq (the
  displacement part of each layer's motion is linear and keeps lengths), dl_succ (across the plane s = 4m it changes by the 60
  degree turn exactly when the letter is h), contacts_explicit (the ten contacts of every piece = its core + dl (layer) of the
  in-layer and top-plane rule vectors, + dl (layer - 1) of the bottom-plane rule vectors). Standard axioms. Negative controls
  (negctl_walk1.py): turn at c instead of h; bottom contacts read in the top frame; both fail.
- Proposition 4 (b), (c), step 2 in Lean (4 Dec; jobs lean-cball, lean-cball-ctl FINAL ok): ContactBall.lean, the integer model
  of the contacts near a piece. A model point p (integer, x6) stands for core0 + dl (j - 2) (p / 6), one frame for everything
  (layer j - 2). kindOf, layOf read the kind and layer of the piece at p from s(p); mN gives its model neighbours: p + rotZ^e of
  the RA, RB rule vectors (e = number of h planes among j - 2 .. layer - 1, `ex`) and of the RC vectors (one plane fewer).
  contacts_exist (new, needed for counting): at every rule vector of contacts_explicit there IS a piece (checked by decide at the
  base point of each of the 12 classes, moved by the plane lattice); contacts_explicit alone said only which pieces touch.
  dl_iter: dl (j - 2 + n) = dl (j - 2) after ex turns. transfer: a piece of layer j - 1, j or j + 1 at a model point has kind and
  layer read from it, its touching pieces are exactly the pieces at its model neighbours, and every model neighbour is a piece;
  the letters enter only for the planes j - 2 .. j + 1. Axioms (axioms_ball.out): propext, Classical.choice, Quot.sound.
  Negative controls (negctl_ball.py / .out, all fail as they must; unchanged copy compiles): bottom contacts in the top frame,
  top letter taken from the plane below, turn count shifted by one plane, kind read with the wrong remainder.
  Note on ten_contacts (Proposition 4 (a) as stated in the entry): it lists the ten cores and says a piece touches exactly when
  its core is in the list; that every listed core is a piece is contacts_exist (now proved), so "exactly ten" holds.
- Proposition 4 (b), (c), step 3 in Lean (4 Dec; jobs lean-ccount, lean-ccount-ctl FINAL ok): ContactCount.lean. The contact
  network is a Mathlib SimpleGraph on the pieces (contactGraph: Adj = different and touching), locally finite (nbrs_finite).
  Walk counts in any locally finite graph: card_fwl_succ (W(n+1)(u, v) = sum over the neighbours w of u of W(n)(w, v)), and
  closed walks of length 4 written with the neighbour lists of the end and of its neighbours only (card_fwl_four, swap_count).
  prop4_counts: for every word (crossing-bond axes) and every piece x of layer j, x has 10 neighbours, and (ncard of the pieces at
  SimpleGraph.dist 2; ncard of the closed walks of length 3; of length 4) = vals of the letters of the planes j-2, j-1, j, j+1
  and the kind of x. vals_eq: vals is the explicit table tbl (decide +kernel over 16 patterns x 2 kinds; 1 min, 12.6 GB).
  From the table: vals_six (only the six sets), six_occur, vals_own_h, vals_own_c, vals_side, vals_regular; on the tiling:
  ten_neighbours, prop4_b, prop4_c_local (two pieces of the same kind, in any two stackings, with the same four letters, have the
  same counts), prop4_c_own_h, prop4_c_own_c, prop4_c_regular. Axioms (axioms_count.out, 14 theorems): propext,
  Classical.choice, Quot.sound only; no sorry, no native_decide.
  The table (letters of planes j-2, j-1, j, j+1; then H piece / HI piece), exact, and it agrees pattern by pattern with
  every_stacking.out (an independent check: Python box counts vs the Lean model):
    cccc 33/33 · ccch 34/33 · hccc 33/34 · hcch 34/34 (all (33;18,334) or (34;18,332))
    cchc 38,20,302 / 38,16,316 · cchh same · hchc 38,20,302 / 39,16,314 · hchh same
    chcc 38,16,316 / 38,20,302 · chch 39,16,314 / 38,20,302 · hhcc 38,16,316 / 38,20,302 · hhch 39,16,314 / 38,20,302
    chh*, hhh* 43,18,286 for both kinds
  New detail found by Lean (sharper than the paper's (c)): with both own planes c, an H piece has (34; 18, 332) exactly when the
  plane above (j + 1) is h, an HI piece exactly when the plane below (j - 2) is h (vals_side, prop4_c_own_c).
  Negative controls (negctl_count.py / .out, all fail; unchanged copy compiles): a wrong value in the six sets, the bottom-plane
  letter dropped from the statement, one table entry wrong, the far plane's side swapped, the length-3 model reading the wrong
  list.
- Palomar layout with Proposition 4 (b), (c) (4 Dec; job hepta127-p4bc FINAL ok; prepared on the compute host, NOT submitted,
  nothing pushed): ContactWalk, ContactBall, ContactCount vendored into the entry byte-identical to the master library;
  Challenge/Solution + 6 theorems (ten_neighbours, prop4_b, prop4_c_local, prop4_c_own_h, prop4_c_own_c, prop4_c_regular; the
  Challenge defines Piece, contactGraph and counts with Mathlib's SimpleGraph.dist and Walk, no model definitions), 23 theorems
  in all, each with axioms propext, Classical.choice, Quot.sound; comparator accepted by the con-ron, NanoDa and Lean kernels
  (con-ron: 16677 declarations); two changed Challenges rejected ("statement do not match": five bonds; (43, 18, 288) in the six
  sets of prop4_b). entry_check.sh now runs both negative controls. Bridge in Solution: contactGraph_eq (SimpleGraph.ext and
  pieceSet_eq), counts_eq (rewrite the graph, then rfl). Summary: entry_check_p4bc.out.
- Proposition 3 in Lean, step A: the reference windows (4 Dec; coordinator "Proposition 3 next"; jobs lean-face, lean-face-ctl
  FINAL ok). gen_faceshare.py (exact, Fractions) writes FaceShare.lean from gen_faceshare_head/tail.lean; Lean re-checks every
  certificate by decide +kernel. A face in the plane s = c (h: s = 0, c: s = -24, coordinates x6) is emb c '' Poly (faceH c e),
  faceH the piece's seven half-spaces restricted to the plane in coordinates (y, z) (face_set, mem_face). vcert: certified
  vertex cycle (vertices in the polygon, consecutive vertices on a common edge line, strictly convex turns); shoe: shoelace area
  of the cycle (the (y, z) projection scales all areas in the plane by one constant, so shares are true area shares). The 8
  faces (below and above, H and HI, h and c): pentagons of shoelace area x2 252 and triangles of 36 (ratio 7, as stated). The
  partners across the plane are the contact rules RB, RC (exactly the touching pieces, ContactRef). The 12 intersections
  Poly (faceH c e ++ faceH c e') (Poly_append: the intersection of the faces) have certified cycles and shares: h: pentagon
  1/7 + 6/7 (two pentagons), triangle 1 (one triangle), from both sides; c: pentagon 1/7 (triangle) + 6/7 (pentagon), triangle 1
  (one pentagon), from both sides; every face's shares sum to 1 (gen_faceshare.out). Set claims by Farkas certificates
  (subCheck, subCheck_sound): h_triangles_whole (the triangles of the two sides are the same set, both sides),
  c_triangle_in_pentagon (both sides). Axioms (axioms_face.out): propext, Classical.choice, Quot.sound. Negative controls
  (negctl_face.py / .out): share 2/7, pentagon claimed inside the triangle, an extra vertex, the pentagon's two partners
  swapped, pentagon called a triangle; all fail. A first control (partner of the HI triangle moved to (6, -6, -6)) compiled: that
  point is not a core, and the half-planes of a fake piece there contain the triangle. So the share theorems speak only of
  the listed partner pairs; that these are exactly the pieces touching across the plane is ContactRef's (clsB, clsC).
- Proposition 3 in Lean, step B: every word (4 Dec; jobs lean-faceword, hepta127-p3 FINAL ok). FaceWord.lean. faceIn w M t k m
  = the points of the piece (t, k) of the word's tiling in the plane x - y - z = 4m; face3 c e = the points of the reference
  piece e in the plane s = c (= emb c '' Poly (faceH c e), face3_emb). f2_frameR (s of a frame image = s / 6 + 4 lift);
  faceIn_ref (the face of a piece = frameR m '' its reference face, c = 24 (m - lift)); face3_shift (plane-lattice shift: a core
  moved by d with s(d) = 0 and the same shape moves its face by d); class_lo, class_up (every reference label of a piece below /
  above the plane is a plane-lattice translate of one of the 8 FaceShare labels, baseLo, baseUp). faces_top, faces_bot: for every
  word (crossing-bond axes) and every piece of layer m (m + 1), its face in the plane s = 4m is frameR m '' ((. + d) '' F), F the
  reference face of its class, and the touching pieces across the plane correspond exactly to the rule vectors RB (RC), each
  with face frameR m '' ((. + d) '' F'), F' the reference partner face, under the SAME map (so the share theorems of FaceShare,
  shoelace areas in the plane coordinates, carry over: a translation in the plane and a similarity scale all areas alike).
  prop3_h (letter h): the face of an HI piece of layer m in its top plane EQUALS the face of each piece touching it across the
  plane, and the face of an H piece of layer m + 1 in its bottom plane equals that of each piece touching it across the plane;
  such a piece exists. prop3_c (letter c): the same with "lies inside". (h_lo / h_up / c_lo / c_up lemmas; ref_h_lo etc. are
  step A's h_triangles_whole, c_triangle_in_pentagon in face3 form.) Axioms (axioms_faceword.out, 6 theorems): propext,
  Classical.choice, Quot.sound. Negative controls (negctl_faceword.py / .out, all fail; unchanged copy compiles): c triangle
  claimed equal to the pentagon, h partner (6, -6, -6), h pentagon claimed whole, top partners read with the bottom rule RC,
  faceIn at the plane 4m - 4.
  Not in Lean: area as a measure. The shares are shoelace areas of certified vertex cycles (step A) moved by one explicit map
  (faces_top/bot); that the shoelace value is the 2-dimensional measure of the polygon is not proved.
- Palomar layout with Proposition 3 (4 Dec; job hepta127-p3 FINAL ok; prepared on the compute host, NOT submitted, nothing
  pushed): FaceShare and FaceWord vendored byte-identical; Challenge defines faceIn (from pieceSet and f2 only) and states prop3_h,
  prop3_c (set statements; the shares are not in the entry); Solution bridges with faceIn_eq. 25 theorems, each with axioms
  propext, Classical.choice, Quot.sound; comparator accepted by the con-ron (16771 declarations), NanoDa and Lean kernels; three
  changed Challenges rejected ("statement do not match": five bonds; (43, 18, 288) in prop4_b; at a c plane the partner's face
  inside the triangle in prop3_c). Entry README and formalization.yaml updated (they had still listed Proposition 4 (b), (c) as
  not formalised). Summary: entry_check_p3.out.
- Still open in Lean: the shares of Proposition 3 as areas (measure); two-sided words (Lean words are one-sided: planes s = 4n,
  n <= 0, are c); the number sequences (Section 6) beyond distance 2 / length 4.
- Naming to fix at the next Lean touch (not changed now): Stacking.lean's docstring calls H0 "the regular DICTO Heptahedron";
  per the 2 Dec correction it is the regular (Conway-Torquato) heptahedron. The entry's Challenge/Solution already say so.

## Correction (2 Dec 2026)
The piece of this study is the regular heptahedron (regular tetrahedron, kept corner a vertex: edges at 60 degrees; Conway-Torquato), NOT the DICTO Heptahedron T of #126 (cut from the tetrahedron centre: edges at 109.47 degrees). Earlier text called it "T heptahedra"; corrected here, in the scripts comments and in #127. Found by the sound study (the T pair is the 109.47-degree rhombohedron).
