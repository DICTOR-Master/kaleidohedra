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
- Two-sided words in Lean (4 Dec; jobs lean-twosided, lean-twosided-ctl FINAL ok): TwoSided.lean. A two-sided word is
  w : ℤ → Bool with axes M : ℤ → P, one letter for every plane s = 4m, m ∈ ℤ (so "every stacking" includes e.g. the
  bi-infinite Fibonacci word). G2 w M m (slab m, between s = 4(m - 1) and s = 4m): slab 1 stays; gUp n = turns at the h planes
  1..n (slab n + 1), gDn n = inverse turns at the h planes 0, -1, .., 1 - n (slab 1 - n). G2_succ: across EVERY plane m ∈ ℤ the
  motion changes by the turn about M m exactly when w m = h (the one-sided gZ_succ rule, now on all of ℤ). G2_extends: a
  two-sided word c at every plane m <= 0 has exactly the one-sided motions (the definitions agree). word_tiling2 (Theorem 2 (a)):
  cover, disjoint open pieces, rigid motions, for every two-sided word and any axes (from the general slab theorem).
  The window lemma (window, window_copy): for every K and every slab m >= 1 - K, G2 w M m p = Psi (gZ (uK w K) (MK M K) (m + K)
  (p + vK K)), where uK w K n = w (n - K) (the one-sided word read from plane -K on), vK K = (0, -2K, -2K) (the lattice vector
  VK K, s = 4K: the plane shift (0, 12, 12) of Reduction, K times, in unscaled coordinates), MK M K n = M (n - K) + vK K, and
  Psi y = G2 w M (1 - K) (y - vK K), a motion keeping squared distances and lowering s by 4K. So everything above the plane
  s = -4K of the two-sided tiling (not only a finite window) is ONE rigid copy of the part above s = 0 of the one-sided tiling
  of uK w K: piece by piece (pieceSet2 t = Psi '' pieceSet (t + VK K), faceIn2 likewise with plane m -> m + K), letter by
  letter (letter (uK w K) (m + K) = w m for m >= 1 - K), axes crossing bonds when those of w are (axesOK_K). Proof: induction
  over the slabs from 1 - K, the same rule at every plane on both sides, and turn (M + v) (p + v) = turn M p + v.
  Transfer: each one-sided statement is read in the window K = Kof j = max(0, 5 - j) around the layer j it speaks of (slabs
  >= j - 4 inside, plane j read at j + K >= 5). Bonded cores, shared corners, touching pieces lie within one layer of each
  other (sdist, offS_bound, pieceSet slabs), so every object a statement quantifies over is inside the window, and Psi keeps
  squared distances, dot products (facingR_map), contacts (touches_Psi) and images of sets. Proved for every two-sided word with
  crossing-bond axes (axesOK2): Theorem 2 (b), (c): four_bonds2, hexagons2, corners2, letters_across2, letters_inside2;
  Proposition 3: prop3_h2, prop3_c2; Proposition 4: ten_neighbours2, prop4_b2, prop4_c_local2, prop4_c_own_h2, prop4_c_own_c2,
  prop4_c_regular2 (the letters are now w at the planes j - 2 .. j + 1, no "planes <= 0 are c"). For Proposition 4 the contact
  network contactGraph2 is a new graph; good_nbrs2 (the model neighbours of a piece of layers j - 1 .. j + 1, read in the
  window of x: Rm2 x q = Psi (Rm (shP x) q)), coreP_inj2, piece_layer2, then prop4_counts2 is the one-sided proof word for word.
  Axioms (axioms_twosided.out, 16 theorems): propext, Classical.choice, Quot.sound; no sorry, no native_decide. Module built in
  10 s; full library build ok.
  Negative controls (negctl_twosided.py / .out; all seven fail, the unchanged copy compiles): layers below turned forward
  instead of back; the letter below read one plane off; the window's letters shifted by one; a window too small
  (Kof j = max(0, 1 - j)); h and c swapped across a plane; the far plane's side swapped in prop4_c_own_c2; whole triangles
  claimed at a c plane (prop3_h2 with w m = c).
- Palomar layout with two-sided words (4 Dec; job hepta127-twosided FINAL ok; prepared on the compute host, NOT submitted,
  nothing pushed): TwoSided vendored byte-identical (the entry's 15 modules checked byte-equal to those of the library build). Challenge defines gUp, gDn,
  G2, ptw2, cores2, verts2, axesOK2, pieceSet2, faceIn2, contactGraph2, counts2 and the window's uK, VK, vK, MK, Psi, and states
  17 new theorems: two_sided_rule (slab 1 fixed; the turn exactly at h across every plane m ∈ ℤ), two_sided_extends,
  window_copy, word_tiling2, four_bonds2, hexagons2, corners2, letters_across2, letters_inside2, prop3_h2, prop3_c2,
  ten_neighbours2, prop4_b2, prop4_c_local2, prop4_c_own_h2, prop4_c_own_c2, prop4_c_regular2. Solution bridges: gUp_eq,
  gDn_eq (as gw_eq), G2_eq, ptw2_eq, cores2_eq, verts2_eq, pieceSet2_eq, faceIn2_eq, contactGraph2_eq, counts2_eq, Psi_eq.
  42 theorems, each with axioms propext, Classical.choice, Quot.sound; comparator accepted by the con-ron (17044 declarations),
  NanoDa and Lean kernels; five changed Challenges rejected ("statement do not match": five bonds; (43, 18, 288) in prop4_b;
  the c partner face reversed in prop3_c; h and c swapped in letters_across2; slab 0 instead of slab 1 claimed fixed in
  two_sided_rule). entry_check.sh: the two older sed controls now change only the first (one-sided) occurrence, since the
  two-sided statements repeat those lines. Entry README (two-sided section, table rows, proof account, controls) and
  formalization.yaml (description, scope, fidelity (1): two-sided words now formalised, alignment row, review notes) updated.
  Summary: entry_check_twosided.out. Library: TwoSided.lean copied to the master library (lib/DictoStacking, not committed; its
  root file lists modules only up to ContactWalk plus TwoSided, which imports the rest).
- Still open in Lean: the shares of Proposition 3 as areas (measure); the number sequences (Section 6) beyond distance 2 /
  length 4; ten_contacts (Proposition 4 (a) as an explicit list of ten cores) for two-sided words (ten_neighbours2 states (a) as
  a graph count).
- Naming to fix at the next Lean touch (not changed now): Stacking.lean's docstring calls H0 "the regular DICTO Heptahedron";
  per the 2 Dec correction it is the regular (Conway-Torquato) heptahedron. The entry's Challenge/Solution already say so.

## Correction (2 Dec 2026)
The piece of this study is the regular heptahedron (regular tetrahedron, kept corner a vertex: edges at 60 degrees; Conway-Torquato), NOT the DICTO Heptahedron T of #126 (cut from the tetrahedron centre: edges at 109.47 degrees). Earlier text called it "T heptahedra"; corrected here, in the scripts comments and in #127. Found by the sound study (the T pair is the 109.47-degree rhombohedron).

## Palomar admissibility: checklist and work (4 Dec 2026, DICTO: "work on making the other two heptahedra papers admissible")
Read: PalomarPolicy (CONTRIBUTING sections 3-7, rubric.json, prompts 00-06, materiality.md), PalomarSubmission (SECURITY.md,
execution-profiles.json, toolchains.json, submission_contract.py), and the registered Loop Equality entry (formalization.yaml,
README, comparator.json, CI at 54ff4d2), whose automated review found no problems.
Checklist, mechanical: (M1) clean `lake build` + `scripts/verify-comparator.sh` (Lean kernel, NanoDa, con-ron) inside 330 min on
the 16-CPU / 32 GB runner (memory pressure threshold 95%); con-ron runs 16 workers, peak about 16 x largest declaration + 4-5 GB.
(M2) toolchain v4.35.0-rc2 or later; Challenge imports Mathlib only; module headers; files under 10,000 lines; no symlinks.
(M3) formalization.yaml passes Palomar's own parser (submission_contract.load_formalization_metadata) and the template validator
(v0.4, Apache-2.0, description <= 10,000 characters, no TEMPLATE values); humans only in authors/maintainers.
(M4) only propext, Classical.choice, Quot.sound; no sorry outside Challenge, no native_decide; README links
https://submit.palomar-registry.org/; LICENSE Apache-2.0.
Checklist, editorial: (E1) every compared theorem explained in plain words and matched to the paper's numbered results
(correspondence table); (E2) definitions explained (pieces, motions, contacts, counts), hypotheses stated (axesOK);
(E3) scope exact, what is not formalised listed; (E4) provenance: sources with relationships, Goldberg/Conway-Torquato/
Gabbrielli-Jiao-Torquato credited, AI involvement in automation, "with Claude (Anthropic)"; no novelty beyond the sources
checked; (E5) research interest stated affirmatively with an identified audience (notability below the floor = rejection);
(E6) a proof account that matches the Lean proof, computational parts named; (E7) classification codes plausible.
Work on #127 (entry repo initialised as git, local only, commit eac4cc0): README now has the known/new paragraph (Goldberg 1977,
1978 type 7-XVII; Conway-Torquato; Gabbrielli-Jiao-Torquato), exact scope (one-sided and two-sided words; axesOK; not
formalised: Proposition 3 areas and the 1/7, 6/7 shares, Section 6 sequences beyond the terms of Proposition 4, Theorem 5, the
computer checks), "Why it is of interest" (one shape for every stacking; the pieces' counts depend on the four nearest planes
while diamond's atoms see the same walks and loops in every stacking, #102 and the registered loop-equality-lean entry;
audience), sources checked, files, build and controls, authorship. formalization.yaml: description, sources (Goldberg 1977 and
1978, #102 v6, Jagodzinski), related_formalizations (loop-equality-lean at 2a70b4e, relationship other), MSC 52C23 and 05C30
added, scope and alignment for Proposition 4 (b), (c). Challenge.lean: module doc credits Goldberg (docstring only). CI
workflow as the registered entry's (build, comparator, docs with swap; 360/180 min). Gates: palomar_gate.sh (A: 16 CPUs,
32 GB; B: 4 CPUs, 16 GB), controls palomar_gate_controls.txt.
- Gate A (job hepta127-gateA FINAL ok; commit eac4cc0f28f2f88112932716c7b326f089e7b8da, fresh clone, CPUs 0-15, 32 GB cgroup):
  metadata ok (Palomar parser), README link ok, sources ok, no native_decide; clean build 572 s (largest process 14.6 GB,
  peak 15.3 GB); axioms 42 of 42 standard; comparator 363 s (con-ron 1 min 53 s, NanoDa 1 min 5 s, Lean kernel 2 min 12 s),
  "Your solution is okay!"; build + comparator 934 s = 15 min of the 330-min allowance; cgroup peak 21.7 GB (32 GB cap).
  Controls rejected by the comparator: four bonds -> five (four_bonds), 286 -> 288 (prop4_b), h and c swapped across a plane
  (letters_across2).
- Gate B (job hepta127-gateB, same commit, CPUs 16-19, 16 GB cgroup): build 727 s (largest process 14.6 GB), axioms 42 of 42;
  then con-ron was killed by the OOM killer inside the 16 GB cage (anon 15.2 GB, about 2 minutes after it started). So con-ron
  needs more than 15 GB on this export even with 4 CPUs; gate A (16 CPUs) peaked at 21.7 GB. Next: hepta127-conron measures
  con-ron on the whole export at --jobs=1 and --jobs=4 (30 GB cage) to see whether the memory is a base cost.
- hepta127-conron (FINAL ok): con-ron alone on the whole compared export (604 MB) accepts 17037 declarations with max RSS
  18.9 GB at --jobs=1 (4 min 45 s) and 18.9 GB at --jobs=4 (2 min 37 s). The memory is a base cost of the export, not of
  parallel workers: 16 GB (gate B's cap) is below it, 32 GB (Palomar's runner) leaves about 13 GB, as gate A's 21.7 GB peak
  shows. Gate B is therefore repeated at 4 CPUs with a 32 GB cap (timing on few CPUs), not at 16 GB.
- Gate B at 4 CPUs (job hepta127-gateB2 FINAL ok; same commit eac4cc0, fresh clone, CPUs 16-19, 32 GB cgroup): build 716 s,
  axioms 42 of 42, comparator 460 s (con-ron 2 min 40 s, NanoDa 1 min 18 s, Lean kernel 2 min 40 s), "Your solution is okay!";
  build + comparator 19 min; cgroup peak 21.5 GB.

## Proposition 3 areas as measures (22 Dec 2026)
Entry commit a9fc739 (64 compared theorems): prop3_shares_lo, prop3_shares_up (a pentagon face meets the faces across the plane
in the shares 1/7 and 6/7, both occurring, no other) and prop3_seven (a pentagon has the area of seven triangles), for every word;
planeArea = Lebesgue area in the coordinates (y, z) of the plane. Generator gen_area.py with header FaceArea.head (fan
triangulations, separating lines, decision trees; areas 126, 18, 108 in coordinates x6). Local gate hepta127-p3agate FINAL ok
(build 698 s, comparator 768 s, 64 of 64 axioms standard, 5 controls rejected incl. share 2/7, peak 22.2 GB). Official gate
palomar-gate-hepta127p3 (request hepta127v2p3): status pass, 1318 s, peak 13.96 GiB, con-ron and NanoDa accepted, FINAL ok.
