# Goldberg Revisited, Part III: the heptahedra (7-I to 7-XXXV) — study, step 1

For DICTO, not for publication. 11 December 2026. Source: M. Goldberg, *On the space-filling heptahedra*, Geom. Dedicata 7
(1978) 175–184 (received 9 Nov 1976), read page by page from the page images (OCR checked by eye; e.g. "~r" is π).
Order of work (DICTO 10 Dec): Goldberg in his own order; Part III after the Lean roadmap L1–L5 (done 11 Dec). Computation,
checking and drafting with Claude (Anthropic).

> **Status box.** Step 1 DONE: the table transcribed (data/table.json): 56 symbols (35 classes 7-I … 7-XXXV and their
> variants -s, -s-0, -0, -1, -2), each with Federico number, edges and Goldberg's derivation. Constructions are in the text
> (Sections 4–5) for all but the prisms 7-I … 7-IX (the pentagon types of Kershner and James).
> Step 3 begun (Lean, on the Part II library, branch part3-dev of a copy of the Part II entry): lean/HeptaHalf.lean
> `fillsSpace_half` (a half of a space-filler by a plane whose sides a symmetry of it exchanges fills space);
> lean/Hepta7XVI.lean `goldberg7XVI_fillsSpace`: every half of every parallelepiped by every plane through its centre
> fills space (7-XVI; 7-XVII, the half of a rhombohedron, is a member); axioms propext, Classical.choice, Quot.sound.
> lean/HeptaHex.lean (built, axioms propext, Classical.choice, Quot.sound): the hexagonal prism over every hexagon with a centre and a mirror fills space; its halves by
> every plane through either 2-fold axis fill space: 7-XI, 7-XII, 7-XII-0; and the halves of the house prism of 6-XVIII by
> every plane through its axis: 7-X (and 7-I-s for that pentagon). Exact pieces (face and edge counts) match the table:
> 7-XI 7/15 (faces 6,6,4,4,4,3,3), 7-XII 7/15 (5,5,4,4,4,4,4), 7-XII-0 7/13, 7-X 7/15 (5,5,5,4,4,4,3)
> (scripts/hexpieces.py, exact rationals; the 7-X slopes are in the 5 Dec study). lean/Hepta7XVI.lean now also has
> `goldberg7XVII_fillsSpace` (the centre plane normal to a + b + e). Proved so far: 7-X, 7-XI, 7-XII, 7-XII-0, 7-XVI, 7-XVII.
> lean/HeptaCell.lean: the rectangular honeycomb cell (prism |x| ≤ a, |y| ≤ b, 0 ≤ z ≤ L under the rhombic cap
> z + h(|x|/a + |y|/b) ≤ L + 2h; all a, b, h > 0, L ≥ 0) fills space: with its point reflection it tiles by the lattice
> (2a,0,0), (0,2b,0), (a,b,2L+2h) (six slabs; every non-zero lattice vector moves one slab by its width; volume
> ≥ 4ab(L+h) from the prism and six cap tetrahedra). Every plane through its axis halves it into space-fillers;
> 7-XX (L > 0) and 7-XX-0 (L = 0) are the halves by x = 0 (scripts/cellpieces.py: 7/15 with faces 5,5,4,4,4,4,4;
> 7/13 with faces 5,4,4,4,3,3,3). Proved so far: 7-X, 7-XI, 7-XII, 7-XII-0, 7-XVI, 7-XVII, 7-XX, 7-XX-0.
> lean/Hepta7X0.lean: 7-X-0 (our reconstruction, as in the 5 Dec study, but on a rational pentagon): the half of the right
> prism of height 2u over (-s,0), (s,0), (2s,t), (0,3t), (-2s,t) (symmetric Kershner type 1, sides AB ∥ CD, walls not
> parallel) by the plane through its 2-fold axis and the corners (-s,0,0), (s,0,2u): 9 corners, 14 edges, faces 3
> pentagons + 1 quadrilateral + 3 triangles (scripts/splayed.py). Fills space for all s, t, u > 0: a tiling certificate
> at s = t = u = 1 (scripts/gen7X0.py; 4 copies, lattice det 28, reach 1, 20 normals, 7 tetrahedra; decide +kernel)
> carried by diag(s, t, u). Before any Palomar use this decide +kernel certificate must pass palomar_kcheck.sh.
> lean/Hepta7I.lean (built, axioms propext, Classical.choice, Quot.sound): 7-I, the prism (right or inclined) over
> every Kershner type-1 pentagon (= every convex pentagon with two parallel sides), for all parameters. The pentagon and
> its half-turn about the midpoint of the side between the parallel sides form a centrally symmetric hexagon; the
> prism and its point reflection fill the hexagonal prism, which tiles by its lattice (HexData.fillsSpace, the 6-I
> pattern of Part II). Volume by three triangular prisms fanned from one corner.
> lean/Hepta7Is.lean (built, standard axioms): 7-I-s. A symmetric type-1 pentagon is either a house (walls parallel;
> 7-I-s = goldberg7X at shallow slopes, HeptaHex) or splayed (a wall parallel to the opposite roof side:
> (-a,0), (a,0), (p,q), (0,r), (-p,q) with (p-a) r = q (2p-a)). The splayed prism with lateral (dx, 0, L) is a
> goldberg7I, and the half-turn about its centre line along the mirror halves it by every plane through that line
> (goldberg7Is_fillsSpace, every slope m; steep planes give the 7-X kind on this pentagon, 7-X-0 among them).
> Inclination is across the mirror line only: no isometry exchanges the ends of a symmetric prism inclined along it.
> lean/Hepta7XV.lean (built, standard axioms): 7-XV (L > 0) and 7-XV-0 (L = 0), our reconstruction as in the 5 Dec
> study: the half x <= 0 of the rhombic honeycomb cell (prism over the rhombus (±A,0), (0,±B), capped through the
> edge midpoints), for all A, B, h > 0, L >= 0. The rhombic cell is the image of the square cell of HeptaCell under a
> linear map; that tiling uses only I and -I, which commute with every linear map, so it carries over (tiles_map;
> HeptaCell now exposes cell_isTiling). The mirror x = 0 halves it.
> lean/Hepta7XXI.lean, lean/Hepta7XXIII.lean (built, standard axioms; decide +kernel certificates, so the three-kernel
> gate applies before Palomar): the four single shapes. 7-XXI (1/12 of the truncated octahedron, cone x >= y, x >= z,
> y + z >= 0; 12 tetrahedral rotations, BCC lattice) and 7-XXII-0 (1/8 of it, t = 1/2); 7-XXIV (half of the
> ten-of-diamonds through its axis) and 7-XXIII (the part z <= 1/2 of 7-XXIV), motions read off the 5 Dec ten-of-diamonds
> tiling (scripts/gen_td.py). Corners and certificates exact (scripts/gen7XXI.py, gencert_core.py); 7-XXIII's check is
> split by rows (24 copies).
> lean/Hepta7XIV0.lean (built, standard axioms; decide +kernel certificate): 7-XIV-0, the diamond-seven. Its half y >= 0
> is Part II's 6-XX and the eight 6-XX copies pair up under y -> -y, so four diamond-sevens tile by the same BCC lattice
> (scripts/gen_ds.py). 7-XXV for every t (indeed every plane through the axis): the half-turn about the z-axis.
> lean/Hepta7XXII.lean (built, standard axioms): 7-XXII for every t. New general lemma fillsSpace_inter_of_cover: a
> piece Q ∩ C of a filler Q fills space when symmetries of Q carry C onto sets that cover and have disjoint interiors.
> Here Q is the truncated octahedron (one-copy BCC certificate) and C the wedge z >= 0 between (1, t) and (-t, 1); its 8
> images are the quadrants of (t x - y, x + t y) above z = 0 and of (t x + y, x - t y) below (scripts/gen7XXII.py).
> lean/Hepta7XXXII.lean (built, standard axioms): 7-XXXII for every lam > 0: the half x + y <= 0 of the pencil cube,
> certified with copies under +- permutation matrices only (each pencil cube = the half and its point reflection;
> scripts/gen_pencil.py), so the stretch along (1,1,1) (circulant) carries it to every lam. 7-XXXIII: every plane through
> the axis (1,1,0) (half-turn (x,y,z) -> (y,x,-z)), member lam = 1. 7-XXXV: single shape, certificate (24 copies).
> lean/Hepta7XXXIV.lean (built, standard axioms): 7-XXXIV, 7-XXXIV-1, 7-XXXIV-2 for every t: the capped square prism
> CP(L), L = 1 (half pencil cube), 2 and 4 (arms of Stein's 7-cube and 13-cube crosses), each with its own certificate
> (scripts/gen_cp.py; the 13-cube cross lattice in a reduced basis), quartered by the planes through the axis in the
> directions (1, t), (-t, 1) (quarter-turns, quadrants of (t x - y, x + t y); fillsSpace_inter_of_cover).
> lean/Hepta7XIX.lean (built, standard axioms; no certificate): 7-XIX for every a > 0, g1, g2 >= 0. The crossed gabled
> cell (square prism |x|, |y| <= 1, |z| <= a; top ridge (±1, 0, a + g1), bottom ridge (0, ±1, -a - g2)) and its half-turn
> (x, y, z) -> (x, 1 - y, 2a + g1 - z) tile by the lattice (2,0,0), (0,2,0), (1,1,4a + g1 + g2): every two pieces are
> separated by a coordinate plane or a gable plane (case table by the lattice coordinates; gab_ineq), and the volume
> 8a + 2g1 + 2g2 (prism and two gable prisms) is half the covolume. The half-turn about the z-axis halves the cell by
> every plane through the axis; 7-XIX is the plane x + y = 0 through two opposite lateral edges (10 corners).
> lean/Hepta7XIV.lean (built, standard axioms; no certificate): 7-XIV and 7-XXVI for every g >= 0. The augmented
> diamond-seven (halves y <= 0, y >= 0 of the diamond-seven moved apart by g, the triangular prism between; 8 corners,
> 7 faces) and four copies tile with the diamond-seven lattice stretched along y by 1 + g: every copy of the
> diamond-seven tiling is cut by a plane y = l and every motion fixes the y-direction, so copy k moves by g l. Every two
> pieces are separated by a plane with normal independent of g (coordinate planes for far lattice vectors, 40 listed
> planes for near ones; scripts/gen_aug.py generates and checks the table); volume 1 + g (five tetrahedra on the
> corners) is a quarter of the covolume. The half-turn about the z-axis halves it by every plane through the axis
> (7-XXVI, all t; Goldberg's |t| < 2/g is the five-face range).
> lean/Hepta7XXVII.lean (built, standard axioms; no certificate): 7-XXVII and 7-XXVII-1 for every 0 <= f <= 1/2, g >= 0,
> H > 0. The square prism [-1,1]^2 x [-H-g, H+g] is cut through its centre into 8 pieces (the pinwheel of the square at
> fraction f carried to the centre, its quarter-turns, their half-turns about the x-axis; g = the quadrilateral prism
> under the base). Far lattice translates: coordinate planes (one box lemma); the 28 pairs inside a prism: planes
> through the centre with normals polynomial in f (scripts/gen_pin.py); volume 1 + g from seven cone tetrahedra; height
> H by the stretch along z, which commutes with the 8 motions. The division holds exactly for 0 < f <= 1/2 (f = 1/2
> drops a face); the proof covers 0 <= f <= 1/2.
> lean/Hepta7IV.lean (built, standard axioms; no certificate): 7-IV (right prisms) and 7-IV-s. Normal form A = 0,
> C = (1, 0), B = (b1, b2), D = (1 + b2, 1 - b1), E = (-b2, b1) (area 1/2); convex exactly on the triangle b2 <= 0,
> b1 + b2 >= 0, b1 - b2 <= 1; the proof takes b1 + b2 > 0 and b1 - b2 < 1 strictly (genuine pentagons; the excluded
> edges are the corners E or D straightened). Four quarter-turns about A and the lattice (1,-1,0), (1,1,0), (0,0,h);
> all 76 near pairs separated by planes with normals polynomial in b (scripts/gen_t4.py); volume h/2 from three
> triangular prisms. Every C != 0 by the rotation-dilation (t4C_fillsSpace). 7-IV-s: b1 = 1/2, every plane through
> the 2-fold axis x = 1/2, z = h/2. Inclined prisms not covered (point 4).
> lean/Hepta7XXVIII.lean (built, standard axioms; no certificate): 7-XXVIII and 7-XXVIII-1 for every 0 <= f <= 1/2,
> g >= 0, H > 0: the pinwheel division of the regular hexagonal prism into 12 (rotations by 60 degrees, half-turns about
> the x-axis), in Euclidean coordinates with sq3 = Real.sqrt 3 exact (sq3 * sq3 = 3; no oblique frame, no rounding).
> Far translates: the three slabs of the hexagon; 66 internal pairs by planes through the centre (scripts/gen_pin6.py);
> volume from seven cone tetrahedra; every height by the stretch along z. This is the first of the sqrt 3 group.
> lean/Hepta7XXIX.lean (built, standard axioms; no certificate): 7-XXIX and 7-XXIX-1 for every 0 <= f <= 1/2,
> g >= 0, H > 0: the same pinwheel recipe on the equilateral triangular prism (6 pieces: rotations by 120 degrees,
> half-turns about the x-axis; corners match the 5 Dec construction). The triangular prisms tile in two orientations:
> 12 motions, the second six followed by the half-turn about the vertical line through an edge midpoint; the two prisms
> make a rhombic prism, a cell of the lattice of 7-XXVIII. Far translates by the rhombic slabs; 66 pairs by generated
> planes (scripts/gen_pin3.py); seven cone tetrahedra; every height by the stretch along z.
> lean/Hepta7XXX.lean (built, standard axioms; no certificate): 7-XXX and 7-XXXI for every a > 0: Goldberg's screw
> tetrahedron (0,0,0), (1,0,a), (0,1,2a), (0,0,3a) (frame at 60 degrees) cut by the regular hexagonal column (corners
> of the triangle cut at 1/3), corners computed exactly from the 5 Dec half-spaces (10 each) and carried to Euclidean
> coordinates with sq3. The screw (120 degrees about the column axis, up a) gives 3 pieces per period, lattice
> (0, -sq3/3, 0), (1/2, -sq3/6, 0), (0, 0, 3a). 7-XXXI: the half by the plane through the 2-fold axis and the opposite
> edge, 6 pieces per period. Far translates by the hexagon slabs and |x2| >= 2; the translates by (0, 0, +-3a) and the
> pairs in one period by generated planes (scripts/gen_xxx.py, 21 and 87 cases); eight cone tetrahedra each.
> lean/bee/ (Hepta7XIII base, 36 pair modules Hepta7XIIIpkl, tiling Hepta7XIIIT; built, standard axioms): 7-XIII and
> 7-XIII-0 (t = H) for every 0 < u <= H, 0 < t <= H: the regular hexagonal prism (sq3 exact) with bee caps of slopes u
> above and t below (turned 60 degrees), cut into thirds by half-planes through the axis; 6 pieces per lattice cell
> (rotations by 120 degrees and the half-turn about x = 1/2, z = H), lattice (3/2, sq3/2, 0), (0, sq3, 0), (2, 0, 2H).
> Far translates by the box of the two cells; 462 near cases, one lemma each (scripts/gen_bee.py); each pair assembled
> by bounding x to a 7x3x3 box and interval_cases (a single omega over the 22-way case split timed out); six cone
> tetrahedra. One module overran the 60 GB job cage, so the proof is split into 38 modules.
> lean/Hepta7III.lean (built, standard axioms): 7-III, right prisms on the type-3 pentagon in normal form (CD = 1,
> BC = 1 - e, DE = e, 0 < e < 1, A = 0; sq3 exact) for every height h: three rotations by 120 degrees about A, lattice
> (I - R)(C - A), (I - R)(D - A) (independent of e); the cluster lies within lattice coordinates 2/3, so far translates
> are cut off by the dual slabs and the 78 near cases by lateral face planes (scripts/gen_t3.py); nine cone tetrahedra.
> lean/Hepta7IIIC.lean (built, standard axioms): t3C_fillsSpace, every type-3 pentagon (A = 0, turned and scaled by any
> (c1, c2) != 0) by the rotation-dilation about A, as t4C for 7-IV. Inclined prisms not covered (point 4).
> lean/Hepta7IIIs.lean (built, standard axioms): goldberg7IIIs_fillsSpace, the right prism on the type-3 pentagon
> with BC = DE (e = 1/2), height h, cut by any plane through the half-turn axis (slope m, every m): the half-turn
> about that axis swaps the two halves and maps the prism to itself (t3Half_fillsSpace). Shapes of the half
> (scripts/t3s_edges.py, exact, slopes k h/12 for |k| <= 30, data/t3s_edges.txt, FINAL ok): slopes +-2h/3 (plane
> through B, E) and +-h (through C, D) give 9 corners, 7 faces, 14 edges, the 7-III-s-0 form; slopes strictly
> between 2h/3 and h in size give 12 corners, 8 faces, 18 edges (not a heptahedron); every other slope gives 10
> corners, 7 faces, 15 edges, the 7-III-s form.
> lean/t5/ (Hepta7V base, 36 pair modules Hepta7Vpkl, tiling Hepta7VT; built, standard axioms): goldberg7V_fillsSpace,
> the right prism of every height h on every convex type-5 pentagon in normal form (A = 0, E = (1, 0), B = R(-60) E,
> C = (c1, c2) free under the three convexity conditions hB, hE, hD): the six rotations by 60 degrees about A, lattice
> (I - R120) C and its turn by 60 degrees (scripts/gen_t5.py). Volume by the fan of the pentagon from A, each triangular
> prism cut into three tetrahedra: every sign is h times a sum of the convexity conditions (scripts/gen_t5_vol.py, exact,
> FINAL ok).
> Proved so far: 7-I, 7-I-s, 7-II, 7-II-s, 7-II-s-0, 7-III, 7-III-s, 7-III-s-0, 7-IV, 7-IV-s, 7-V, 7-VI, 7-VII, 7-VIII, 7-X, 7-X-0, 7-XI, 7-XII, 7-XII-0, 7-XIII, 7-XIII-0, 7-XIV, 7-XIV-0, 7-XV, 7-XV-0, 7-XVI,
> 7-XVII, 7-XVIII, 7-XVIII-0, 7-XIX, 7-XX, 7-XX-0, 7-XXI, 7-XXII, 7-XXII-0, 7-XXIII, 7-XXIV, 7-XXV, 7-XXVI, 7-XXVII, 7-XXVII-1, 7-XXVIII,
> 7-XXVIII-1, 7-XXIX, 7-XXIX-1, 7-XXX, 7-XXXI, 7-XXXII, 7-XXXIII, 7-XXXIV, 7-XXXIV-1, 7-XXXIV-2, 7-XXXV (56 of the 56 symbols; 7-II, 7-IV, 7-VI, 7-VII,
> 7-VIII, 7-IX for right prisms).
> Still open: the pentagonal prism 7-IX (James's pentagon). 13 Dec: p3-t9a (member D = 1.2 rad, 213 blocks, FINAL ok)
> found 4 three-block tilings; scripts/t9_check.py shows none recurs at D = 1.1 or 1.6 (special to the sample, not a
> family tiling). The search did not find James's own (family-wide) tiling, so it is not a negative control: next, build
> James's tiling exactly (credited to him) as the route to 7-IX and as a control for the search; p3-t9b (D = 2.0) running.
> 13 Dec, float: scripts/t9_grow.py (patch growth, partial side contact, mirrors allowed) + t9_lattice.py find at D = 1.37 and
> D = 1.15 a periodic tiling with 6 tiles per cell (a third mirrored), half-turns (p2), 3 tile classes: matches the published
> description of James's tiling (3-isohedral, 6-tile unit, p2). The block search missed it: its blocks glue whole sides only.
> Members D > pi/2 are mirrors of pi - D. Next: exact cell as functions of D, then the generator to Lean.
> LEAN 7-IX-s, 7-IX-s-0 (13 Dec, built, standard axioms, honesty ok): lean/Hepta7IXs.lean goldberg7IXs_fillsSpace. The only
> symmetric James pentagon is the square with one corner cut off (E = A = D = pi/2, B = C = 3pi/4, AB = CD = EA/2); it is
> the splayed type-1 pentagon of Hepta7Is (a = 1/2, p = 1, q = 1/2, r = 3/2), so every half by a plane through its 2-fold
> axis fills space. Shapes exact (scripts/t9s_edges.py): 10/7/15 general slopes, 9/7/14 at m = +-1/2, +-1 (height 1).
> LEAN 7-VI (13 Dec, built, standard axioms, honesty scan ok): lean/Hepta7VI.lean goldberg7VI_fillsSpace (scripts/gen_t6.py,
> Hepta7VI.template). The type-6 family is rational in w = e^{iC}: EA = 1, AB = -conj(w)^2, DE = conj(w), and the closure
> gives c v = (conj(w)^2 - conj(w) - 1)/(1 - conj(w)) for BC (scripts/t6_explore.py; convex for 0.268 < t < 1 in a float
> scan). The 4-of-5 type-6 result above was a labelling artefact: the block (0, 3, 0) (Q's AB on P's DE) and (0, 0, 3) are
> the same block with P and Q swapped, and its glide tiling is in all five members (pieces relabelled, same corner pairs).
> Group pgg (t6_frame.py, exact, FINAL ok): glide P D -> P C, half-turn about the midpoint of AB; a = 4t (t^4 + 18t^2 + 1),
> q = -(t^2 + 1)(t^4 + 34t^2 + 1); eight pentagons per cell; edge-to-edge. Member t = 1/2 checked.
> LEAN 7-VIII (12 Dec, built, standard axioms, honesty scan ok): lean/Hepta7VIII.lean goldberg7VIII_fillsSpace (scripts/gen_t8.py,
> Hepta7VIII.template). Type 8 is rational in t as type 7 (only mu^2 enters); convex exactly for 0 < t < 1 (float scan
> |t| <= 10, scripts/t8_explore.py; P(-t) is the mirror of P(t), exact). Block (data/t_block_type8.txt): Q the mirror copy
> with its CD on P's BC; group pgg again (t8_frame.py, exact, FINAL ok): g (x, y) = (x + a, -y), h (x, y) = (-x, 2q - y),
> a = 12 (t^2 + 1), q = 16 t, coordinates divided by t^2 + 3; eight pentagons per cell; edge-to-edge, stars of 3 or 4.
> Member t = 1/2 checked.
> LEAN 7-VII (12 Dec, built, standard axioms, honesty scan ok): lean/Hepta7VII.lean goldberg7VII_fillsSpace, generated by
> scripts/gen_t7.py from Hepta7VII.template. The type-7 pentagon is rational in t (E depends on e q, quadratic in q, so the
> root cancels); in the frame of its block-2 tiling (scripts/t7_frame.py, data/t7_frame.txt, exact, FINAL ok) the corners
> are polynomials of degree <= 7, the group is pgg: g (x, y) = (x + a, -y), h (x, y) = (-x, 2q - y), a = -2 (t^2 + 1)^3,
> q = 8 t (t^2 - 1)^2, lattice (2a, 0), (0, 4q), eight pentagons (P, Q = turn of P by w, under id, g, h, hg) per cell.
> Edge-to-edge; stars of 3 or 4 copies at the 10 corners of P and Q (scripts/t7_star.py: same at t = 0.1, 0.25, 0.4).
> Convex members exactly 0 < t < 0.4858 (anticlockwise; t < 0 gives their mirror images; scripts/t7_cover.py, float scan
> of [-50, 50]); the theorem takes ConvexPos5 at t, member t = 1/4 checked. Sides EA = AB = BC = CD proved (t7_sides).
> Generic: lean/PentaCover.lean penta_chart (corner and side charts give a ball round every point of a convex pentagon).
> LEAN 7-II (12 Dec, built, standard axioms, honesty scan ok): lean/Hepta7II.lean goldberg7II_fillsSpace, the right prism of
> every height over every convex type-2 pentagon in normal form (four parameters, 0 < l < 1, ConvexPos5), by local charts
> (int_chart, edge_chart, corner charts, line_chart on the line B C D' where C and F meet off the corners) and the volume
> bound (prism5_volume_le); member a2 = 1, b1 = -1/2, b2 = 3, l = 1/2 shows the hypotheses are met. Generic modules:
> lean/PlaneChart.lean, PentaChart.lean, PrismVolume.lean (reusable for 7-VI to 7-IX); exact cone data scripts/t2_exact.py.
> lean/Hepta7IIs.lean t2Half_fillsSpace (every symmetric member, any reflection mapping corners to corners, every plane
> through the 2-fold axis) and goldberg7IIs_fillsSpace (the member a2 = 3/8, b1 = -1/4, b2 = 5/8, l = 1/2: right angles
> at C, E, four equal sides, mirror y = x + 5/8; every slope k, every H). Shapes (scripts/t2s_edges.py, exact, FINAL ok):
> 10/7/15 (7-II-s) at general slopes, 9/7/14 (7-II-s-0) at four slopes, 12/8/18 (octahedron) between.
> 
> 7-XVIII (12 Dec). Source: Goldberg 1978, sec. 5 (p. 181): "An unsymmetric rhombic dodecahedral space-filler can be
> divided by two skew planes through the axis into four congruent heptahedra, shown as 7-XVIII and 7-XVIII-0." (The
> earlier note here missed this sentence.) The solid itself comes from Goldberg 1981, Geom. Dedicata 10, 79-89
> (sources/goldberg-1981-dodecahedral): honeycomb cells, rhombic prisms whose ends are corrugated interfaces between
> layers. Reading tested: rhombus |x|/p+|y|/q <= 1 (p != q), corners at z = +-H/2; top: apex H/2+a, side midpoints
> H/2+u on one pair of opposite sides and H/2+v on the other (u + v = a, u, v > 0); bottom: the top turned over by
> the half-turn about the x-axis (midpoint values swap). For u != v its only symmetries are the half-turns about x, y,
> z: no plane of symmetry ("unsymmetric"); the planes x = 0, y = 0 through the axis and the lateral edges are not
> symmetry planes ("skew"); they cut it into 4 directly congruent quarters with 8 corners, 7 faces, 13 edges (H > 0;
> Goldberg's 7-XVIII: F18, 13 edges) and 6, 7, 11 (H = 0; 7-XVIII-0: F44, 11 edges). It fills space: layers by
> (p,q,0), (p,-q,0), each next layer the mirror image moved by (p,0,H+a); interface heights match at every grid point,
> the unmirrored layer fails; volumes add up. Controls: u = v gives mirrors (the symmetric cell, 7-XIV's family);
> the square gains mirrors x = +-y. scripts/t18_pilot.py, data/t18_pilot.txt, exact, FINAL ok.
> LEAN (12 Dec, built, standard axioms, honesty scan ok): lean/t18/ (Hepta7XVIII base, 4 pair modules, Hepta7XVIIIT:
> t18_isTiling, the normalised cell p = q = a = 1, every H >= 0, 0 < u < 1, two cells per lattice cell, 106 near pairs by
> generated planes, volume 2H + 2 as four quarters of 6 tetrahedra; scripts/gen_t18.py); lean/HeptaStretch.lean
> isTiling_conj (a linear map commuting with the motions carries a tiling to a tiling; here diag(p, q, a), all motions
> being sign matrices with translations); lean/Hepta7XVIIIQ.lean goldberg7XVIII_fillsSpace (every p, q, a > 0, H >= 0,
> 0 < u < a; the cell's 18 corners explicit, the quarter x, y >= 0, fillsSpace_inter_of_cover with the half-turns about
> the z-axis and the x- and y-axes at height H/2) and goldberg7XVIII0_fillsSpace (H = 0). Checked by dbb job p3-7xviii4 (12 Dec 22:59, FINAL ok: all modules built, the three axiom lines standard; read 13 Dec).
> The data note "Goldberg's unsymmetric dodecahedron" (Downloads, 12 Dec) is superseded: its tristable dodecahedron
> (non-convex, triangles) and pyritohedron are not this solid; its lead to the 1981 paper was right.
> Next: the prisms 7-II to 7-IX (types 2-9: their generic tilings have 3, 4, 6 or 8 copies per lattice cell, so no
> hexagon of two copies does it; each needs its own cell argument).
> 7-II PILOT (12 Dec; scripts/t2_explore.py, t2_normal.py; float, FINAL ok): the type-2 tiling ("A + B + D = 2 pi; a = d",
> i.e. C + E = pi, EA = CD) is NOT edge-to-edge (a C and an E meet on the straight edge of a third tile), which is why the
> edge-pairing search found nothing generic. Searching the corner A + B + D = 2 pi instead (both cyclic orders, each neighbour
> turned or mirrored): exactly one arrangement tiles every generic member (10 of 10): the tile across AB is the half-turn about
> the midpoint of AB; the tile across EA is the glide reflection gamma with gamma(D) = A, gamma(C) = E. Normal form for Lean
> (polynomial): gamma(x, y) = (x + 1, -y); A = (0, a2), D = (-1, -a2); C = B + lam (D' - B) with D' = gamma^-1(D) = (-2, a2)
> (C on the segment B D': this IS the condition C + E = pi); E = gamma(C); free a2, b1, b2, 0 < lam < 1 (four, as the type).
> Group: 4 motions per cell (id, gamma, sigma, sigma gamma; sigma gamma is the glide (x, y) -> (b1 - 1 - x, y + a2 + b2) with a
> vertical axis), lattice (2, 0), (0, 2(a2 + b2)); cell = 4 pentagons; tiling grown to radius 8 for 8 random members.
> Fault met (fixed, guarded): shapely 2.2 (GEOS) reported a full-tile intersection for two tiles sharing an edge whose endpoints
> differ by 1e-16; overlap is now decided by the separating-line test for convex polygons (sat_overlap); an earlier 'model 1
> fails on 40%' reading was this fault. Next: gen_t2.py (from gen_t5.py), four parameters; near pairs that share an edge line
> are separated by that line using only the convexity hypotheses.
> 7-II BLOCKER (12 Dec; scripts/t2_pairs.py, t2_extent.py, float): the near/far method of 7-III to 7-V needs the cluster of
> copies to stay within a fixed box of lattice coordinates over the whole family. For type 2 it does not: over 20,000 convex
> members the 4-copy cluster reaches 8.47 lattice steps (when a2 + b2 is small the lattice step 2(a2 + b2) is short while the
> pentagon stays long), and even typical members have 140 to 780 near pairs, of which only 28 share an edge line. So 7-II
> needs a different proof structure. Proposed: a BAND lemma: the glide copies gamma^k(P) share whole edges (gamma(P)'s DC lies
> on P's AE) and form a band between two periodic zigzag lines; prove the band is exactly that region, then that the
> half-turn and the lattice translates of the band fill the plane. Reusable for the other glide types (7, 8, 9).
> 7-II BAND PILOT (12 Dec, DICTO "yes to all 123"; scripts/t2_band.py, float, 300 members): (a) the shared edge lines all
> face one way along the glide axis: 300 of 300. (b) strict order (each shared line has all earlier tiles on one side, all later
> on the other): 271 of 300; (c) a vertical line meets each band in one interval and different bands apart: 270 of 300. The
> failures are the bent and sliver members (angles 160 to 178 degrees): consecutive shared lines cross, so a single line no
> longer orders the band. Finding: the family is non-compact in shape, and near its degenerate members a tile spans
> unboundedly many symmetry translates (cell area 4 x area(P) with the diameter unbounded), so ANY proof that checks pairs of
> copies must check unboundedly many; the band lemma alone does not escape this. What does: the combinatorics are the same for
> every member (one isohedral tiling type), so the right tool is Poincare's polygon theorem in its Euclidean form (a polygon
> with side pairings whose corner cycles close up, angle sums 2 pi, generates a discrete group and tiles the plane by its
> images). For type 2 the polygon is the pentagon with the straight point where C and E meet marked as a corner of angle pi.
> The same theorem would serve types 6 to 9 and the other isohedral prisms.
> 7-VI TO 7-IX PILOT (12 Dec, decision 2; scripts/t69_explore.py, t_lib.py, t_control.py; float): each of types 6, 7, 8, 9
> (Goldberg's conditions, sides a = EA ... e = DE) is a one-parameter family; members solved from the conditions. Search: every
> corner set of 3 or 4 whose angles add up to 2 pi for all members (type 6: ABD, AEE, BCCD, CCEE; 7: ADD, BBC, ACEE; 8: AAB, CDD,
> BCEE; 9: ABB, BCE, CCD, AADD, ADEE, EEEE), every arrangement, alone and in pairs: NO tile-transitive tiling for any of them.
> Control: the same method finds type 5 from A x 6 + C x 3. This agrees with the classification of tile-transitive (isohedral)
> pentagon tilings: a convex pentagon with a tile-transitive tiling is of types 1 to 5 (K. Reinhardt; the 24 isohedral pentagon
> tilings of Grunbaum and Shephard use only these types), as stated in C. Mann, J. McLoud-Mann, D. Von Derau, Convex pentagons
> that admit i-block transitive tilings, arXiv:1510.01186 (2015), section 1 (checked 12 Dec; local copy
> sources/mann-2015-iblock). Their Table 3 (exhaustive computer search) lists types 6, 7, 8 and 9 among the pentagons with
> 2-block transitive tilings (2-blocks with n = 10 nodes; their Figure 3 is a type 7 tiling by 2-blocks). So for 7-VI to 7-IX
> the cell is a block of two pentagons whose copies tile transitively: the search starts from 2-tile blocks, which fits the
> Lean cell framework (2k copies per lattice cell). Sources checked: arXiv:1510.01186 v1; Heesch and Kienzle (1963) is their
> reference [5] for the general classification of tile shapes, not the pentagon result (my earlier recall was wrong there).
> NUMBERING: Goldberg's "Type 9" (7-IX: E = pi/2, A = pi - D, B = (pi + D)/2, C = pi - D/2; e = a = d + b, R. E. James) is
> James's pentagon, type 10 in the current numbering (Mann et al. credit type 10 to R. James; their type 9 is M. Rice's
> 2E + B = 2D + C = 2 pi, not in Goldberg's table). Their Table 3 has type 10 only with n = 17, 18 nodes, i.e. 3-blocks.
> So: 7-VI, 7-VII, 7-VIII from 2-tile blocks (n = 10); 7-IX from 3-tile blocks. Goldberg's types 6-8 = current 6-8.
> BLOCK SEARCH (12 Dec; scripts/t_block.py; float): two copies glued along equal full sides; the block boundary covered by
> paired arcs (half-turn, mirror, direct or opposite motion), the pairing motions grown with the separating-line overlap test
> and a covered disc. Controls: type 5 (k = 1) and type 1 (k = 1) found. Job p3-blk2, one member of each family: type 6
> 196 tiling pairings (6 blocks), type 7 24 (4 blocks), type 8 12 (3 blocks). Next: p3-blk3, the pairings that tile for all
> five members tried; then exact coordinates and Lean.
> p3-blk3 compared tilings across members by boundary node numbers, which shift between members (no common tiling found:
> not a result). p3-blk4 keys each tiling by the block gluing and, for every pairing motion, which pentagon corners go onto
> which (member-independent): type 5 control 1 in both members; type 7: 2 tilings in all five members (data/t_block_type7.txt);
> type 8: 1 in all five (data/t_block_type8.txt); type 6: 4 to 11 per member, none in all five (p3-blk5 counts members per
> tiling). Float; members are sampled, so these are candidates for the exact construction, not yet a family-wide result.
> Type 6 (p3-blk5, p3-blk6, scripts/t_block_subset.py): no tiling in all five, and none contained (corner pairs as
> subsets) in a tiling of every member; two blocks each tile in 4 of 5 members: P glued to a copy along side 3 (DE) against
> side 0 (AB) in members 0-3, against side 4 (EA) in members 0, 1, 3, 4; together they cover all five. Member 2 missing the
> second while 1 and 3 have it looks like a search miss (node candidates), not a split of the family: to settle exactly.
> 7-VII motions (job p3-t7x, scripts/t7_extract.py, data/t7_extract.txt; float, 3 members): both common blocks glue a
> direct copy onto P's side AB (its side BC, or its side CD). Their pairing motions are only half-turns and glide
> reflections (no translations as generators, no rotations other than half-turns), as for Kershner's type-7 tiling (pgg).
> Block AB-CD: two half-turns about the midpoints of two boundary arcs and one glide pair; the glide axis angle and the
> centres move with the member. Next: exact form with the pentagon given by points (a = b = c = d = 1, the two angle
> conditions as polynomial identities on unit vectors), each motion fixed by the corners it matches, checked symbolically.
> EXACT PAIRINGS (job p3-t7z, data/t7_pairings.txt; Q = the glued copy; same in both members): block 1 (Q's BC on P's AB):
> half-turns about the midpoints of P's BC and P's EA; one glide taking P's side DE onto Q's side DE (D to D, E to E);
> a direct motion taking P's CD onto the arc Q A - P B; a glide taking the arc P A - Q D onto Q E - Q A. Block 2 (Q's CD
> on P's AB): direct motion P B C onto Q A B; glide P C D onto P E A; glide P D E onto P A - Q D E (in three pieces at
> distance 1, one motion); half-turns about the midpoints of Q's EA and of Q B - P B. Every motion is fixed by block
> corners, so it is exact in the pentagon's corners. This is Poincare's setting (decision 1): a polygon with paired arcs;
> the tiling follows from the pairing identities plus the angle sums at the corner cycles, which here are the type-7
> conditions 2B + C = 2D + A = 2 pi. Next: the pairing identities and corner cycles exactly (sympy, family parameter).
> EXACT PILOT (scripts/t7_exact.py, data/t7_exact.txt, FINAL ok): the whole type-7 family as A = 0, B = 1, C = 1 + w,
> D = C - conj(w), E = D + e conj(w) q (w = c + i s, q = cp + i sp unit; EA = -q^2), modulo the ideal <c^2 + s^2 - 1,
> cp^2 + sp^2 - 1, c (sp - s cp) - s^2 sp> (Groebner basis; e = -2 (s (sp - s cp) + c s sp)). Exact for the family: closure;
> the block-2 copy Q (Q C = P B, Q D = P A, a turn by w); the half-turn h1 (P B <-> Q B, P C <-> Q A, one centre); the
> glide g (P A -> P D, P E -> P C, Q D -> P D, Q E -> P E). Controls fail as they must (closure with +q^2; g with P A -> P C).
> The third motion is the half-turn about the midpoint of Q E, Q A.
> CORNER CYCLES (scripts/t7_cycles.py, data/t7_cycles.txt, FINAL ok): the pairing motions join the block's boundary nodes
> into cycles; every cycle's angle sum is 2 pi, exactly as a consequence of A + B + C + D + E = 3 pi, 2B + C = 2 pi,
> 2D + A = 2 pi (linear algebra), and in floats on three members. Block 1: 2B + C; A + 2D; A + C + 2E; two cycles of
> nodes inside sides (pi + pi). Block 2: 2B + C; A + 2D; A + C + 2E (4 nodes); two of pi + pi. (A + C + 2E = 2 pi follows:
> 6 pi - (2B + C) - (A + 2D).) With the exact pairing identities, block 2 meets Poincare's conditions for the whole family.
> Lean route: Poincare's polygon theorem (decision 1) + these identities.
> Block 1 exact too (same script): Q1 = turn by -conj(w) about B (Q1 B = P B, Q1 C = P A); its motions with two point
> pairs each have equal lengths for the family (P C, P D -> P B, Q1 A; glide P D, P E -> Q1 D, Q1 E; glide P A, Q1 D ->
> Q1 E, Q1 A); control fails. Two point pairs only fix the motion: that the whole arc (with corners between) goes along
> is checked in floats so far; block 2's glide and half-turn are checked on four points each.
> POINCARE IN LEAN, DESIGN (decision 1; 12 Dec): the classical proof. Glue copies g F (g in the group generated by the
> pairings) along paired arcs into a space E; the developing map E -> R^2 is a covering because the cycle conditions make
> the copies close up once round every corner; R^2 is simply connected, so the covering is a homeomorphism, i.e. the copies
> tile. Mathlib (this project's copy) already has: IsCoveringMap; lifting for simply connected sources
> (Topology/Homotopy/Lifting.lean: existsUnique_continuousMap_lifts [SimplyConnectedSpace A], monodromyPerm_injective);
> SimplyConnectedSpace.ofContractible; contractibility of convex sets (Analysis/Convex/Contractible.lean). Steps, each a
> milestone: (1) covering of a simply connected, locally path-connected space by a connected space is injective (from
> the lifting lemma); (2) polygon with paired arcs as data, the glued space E and its map; (3) E connected (generated
> group); (4) local covering at inner points, arc points (two copies), corners (cycle condition: angles 2 pi); (5) the
> tiling statement in the form tiling_of_cells / IsTiling uses, so 7-II, 7-VI, 7-VII, 7-VIII plug in. Step (4) at corners
> is the heart; (2) quotient topology is the main cost. Start: (1), alone and small.
> STEP 1 DONE (12 Dec): lean/Poincare.lean covering_injective_of_simplyConnected: a covering map p : E -> X with X
> simply connected and locally path-connected and E connected is injective (lift id to a section s; s o p = id by unique
> lifting). Built, axioms propext, Classical.choice, Quot.sound; honesty scan ok. Next: step 2 (polygon with paired arcs).
> SHORTER ROUTE (12 Dec): lean/PoincareCover.lean tiling_of_cover: finitely many compact convex copies repeated by a
> lattice that COVER space, with volumes adding up to at most the cell volume, form a tiling (null overlaps follow:
> null_inter_of_tsum_le, lattice_null_of_cover; then tiling_of_cells). Built, standard axioms, honesty scan ok. So the
> Poincare argument only has to give coverage; disjointness (the covering-space part, steps 1-2) is no longer needed.
> For 7-VII: the volume side is one identity still to check (8 copies of the pentagon per lattice cell of the pgg group);
> coverage is the main remaining part.
> COVERAGE PLAN: union of the copies closed (locally finite, as in lattice_cover) and open (each point has a covered
> disc: inside a copy; across an arc the paired neighbour; at a corner the cycle's copies, which near the corner are cones).
> cones3_cover (PoincareCover.lean, built, standard axioms): three cones whose edge directions turn positively, each by
> less than pi, cover the plane (Cramer + the identity cr(u1,u2) u0 + cr(u2,u0) u1 + cr(u0,u1) u2 = 0). Cycles of 2
> (pi + pi, half-planes) and of 4 (merge two cones when their union is convex) reduce to this. Next: a convex polygon
> equals its corner cone near the corner; then the open-closed argument.
> M1 DONE (12 Dec; lean/PolyLocal.lean, built, standard axioms): corner_cover (cones round a point that cover all
> directions, each with its corner triangle in a set Q_j: a whole ball round the point lies in the union; the ball's
> radius comes from Cramer's rule and |cr2 d v| <= 2 |d| |v|), cones4_cover, mem_hull3. M2a DONE (PoincareCover.lean):
> lattice_union_univ_of_open (lattice copies of compact pieces whose union contains a ball round each of its points fill
> space: closed by local finiteness, open, space connected) and tiling_of_local_cover (with the volume bound: a tiling).
> So 7-II, 7-VII etc. need only LOCAL charts: for each point of the base copies, a ball covered by nearby copies; the
> copies at a corner or edge are the same for every member, so no bound over the family is needed.
> Simplification noted for the charts: a family of directions D_i with a vanishing combination sum mu_i D_i = 0
> (mu_i >= 0, not all 0) is covered by the cones (D_i, D_i+1): otherwise all cr2(D_i, d) have one strict sign. For a
> point x of P the weights are those of x in P (any point, no half-plane description needed); for a corner cycle
> they come from the Plucker identity; for an edge point from its position on the edge. PROVED 12 Dec: PolyLocal.lean
> cones_cover_of_balanced (any n; built, standard axioms).
> 7-II LOCAL STRUCTURE (12 Dec; scripts/t2_local.py, t2_line.py, float): neighbours (s = half-turn about the midpoint of
> AB, g = glide, G = g^-1): corner A: P(A), g(D), s(B); corner B: P(B), s(A), sg(D); corner D: P(D), G(A), Gs(B); across
> AB: s; across CD: G (its EA); across EA: g (its CD). The line through B, C, D' = G(D) carries P's BC and G(P)'s DE;
> the far side carries sg(P)'s DE and sgg(P)'s BC covering EXACTLY the segment B..D' (400 of 400 members), with its break
> point F at |BF| = |DE|, while this side breaks at C, |BC| from B. C before F and F before C both occur (203 / 197);
> so the charts on that line split by the sign of |BC| - |DE| (and C = F when they are equal). The same holds on the
> line through E, D and its image (corner E: P(E), g(C) and a far copy whose edge holds E).
> Point 4 (open): Goldberg lists 7-I to 7-IX as "right or inclined". For a right prism a plane tiling lifts to columns.
> For an inclined prism (lateral E with a horizontal part e) a copy under a plane motion with linear part R has lateral
> R E, so the columns lift only motions with R e = e (with z kept) or R e = -e (with z reversed: a half-turn or point
> reflection in space). Translations and half-turns always lift (that is how 7-I is proved for every E); glides lift
> only for e along or across their axis; 90-, 120- and 60-degree rotations never lift. Kershner's tilings of types 3 (p3),
> 4 (p4) and 5 (p6), and of types 2, 7, 8, 9 (glides, for general e), therefore give no tiling of the inclined prism;
> whether those inclined prisms fill space at all is not settled here.

## 7-IX: the search and the discovery (13 Dec 2026; for the Part III paper)

Goldberg's 7-IX is the right prism over R. E. James's pentagon (1975; Kershner type 10 today): `E = π/2`, `A = π - D`,
`B = (π + D)/2`, `C = π - D/2`, `EA = DE = AB + CD`. Its tiling is James's; the work here is how it was reached and checked.
Sources checked (13 Dec): Goldberg, heptahedra paper (Geom. Dedicata 7, 1978): 7-IX by James's angle conditions only, no
figure; its Section 4 cites "Schattschneider [6]" = D. Schattschneider, 'General Paving Pattern of Richard James III', private
communication. Goldberg, dodecahedral space-fillers: no pentagon tilings (only Kershner type-3 hexagons, 12-X). Printed
figure of James's tiling, to verify before citing: M. Gardner, Scientific American, July 1975; D. Schattschneider, 'Tiling the
plane with congruent pentagons', Math. Mag. 51 (1978). Credit: James (via Gardner, Schattschneider), not Goldberg.

1. **Block search, whole sides (no family tiling).** `t_block.py` / `t9_search.py` glue 3 pentagons along whole sides and
   pair the block's boundary. Member `D = 1.2`: 213 blocks, 4 tilings (dbb job p3-t9a, FINAL ok); none recurs at `D = 1.1`
   or `1.6` (`t9_check.py`), so they belong to that member only (float; not taken further). James's tiling is not among
   them: it needs partial side contact.
2. **Why partial sides.** Counting angles (each tile has one `B` and one `C`; the generic angle sums are `B + C + E`,
   `2B + A`, `2C + D`, `A + D (+ side)`, `4E`, `2E + A + D`) and `EA = AB + CD` force corners that meet partway along a side.
3. **Patch growth (the tiling found).** `t9_grow.py`: depth-first growth round a seed, a corner may lie inside another
   tile's side, vertex sums limited to the generic sums, mirror images allowed. Without mirror images no patch grows; with
   them a 160-tile patch grows at `D = 1.37` and at `D = 1.15`. `t9_lattice.py` (FINAL ok at both): a lattice with 6 tiles
   per cell, a third of them mirror images, half-turns (group p2), 3 tile classes. This is the published description of
   James's tiling (3-isohedral, 6-tile unit, p2), recovered without using his figure.
4. **The range.** Members with `D > π/2` are the mirror images of `π - D` (`AB` and `CD` swap).
5. **Three edge lengths: the link to dodecahedra** (DICTO 13 Dec: "I have created dodecahedra based on regular ones with pet
   bottles and three was the maximum edge length posible without changing angles"; "pentagons can have more edge lengths but
   you cant build dodecahedra with them"). The James pentagon has four side lengths in general (`EA = DE`, `AB`, `BC`, `CD`);
   three only at `D = π/2` (`1, 1/2, √2/2`; its halves are 7-IX-s, 7-IX-s-0, proved) and at the mirror pair
   `D ≈ 76.76°, 103.24°` (`BC = CD` or `BC = AB`; `1, 0.67403, 0.32597`, float; exact values next). No member has two.
   So only these members are candidates for dodecahedra built with James-pentagon faces.

6. **Exact (13 Dec).** `t9_exact.py` (FINAL ok): with `w = tan(D/4)`, `AB = (1 - 4w - w²)/(w² - 2w - 1)`,
   `CD = 2(w² + w - 1)/(w² - 2w - 1)`, `BC = (w⁴ + 8w³ + 2w² - 8w + 1)/((w² + 1)(w² - 2w - 1))`; all 160 tiles of the grown patch
   placed exactly (turns `a·90° + b·D/2`, six kinds: four direct, two mirrored); 674 corner contacts and 190 corners on sides
   are identities in `w`. `t9_cell.py` (FINAL ok): exact lattice `e1, e2` (in the output), `|cell| = 6 |tile|` exactly, 6 tiles
   per cell; the exact cell tested at 9 members across the whole range: no overlap, window fully covered. Range: all sides
   positive exactly for `√5 - 2 < w < (√5 - 1)/2`, i.e. `53.13° < D < 126.87°`. Three-length members exactly:
   `BC = CD` at the root of `w³ - 5w² - 7w + 3` (`D = 76.764199°`), `BC = AB` at the root of `w³ + 6w² + w - 2`
   (`D = 103.235801°`). 


7. **Lean (13 Dec).** `lean/Hepta7IX.lean` `goldberg7IX_fillsSpace` (built, standard axioms, honesty scan ok; host 287c14f):
   for every `w` with `0 < w² + 4w - 1`, `0 < 1 - w - w²` and the pentagon convex, the right prism of every height fills
   space; `t9_member` at `w = 1/3`; `t9_sides` (right angle at `E`, `EA = DE`, `EA = AB + CD`, `A + D = π`). New library
   `lean/PentaStrip.lean`: `strip_chart`, `side_split` (charts for tilings that are not edge-to-edge). Generator
   `scripts/gen_t9.py` + `Hepta7IX.template`: six pieces (two mirrored) moved by the lattice, 34 charts (30 corners, 4
   junctions), 30 side lemmas; every positivity fact as `cr2 · den = num · T` (ring) with `num`, `den` products of
   `w² + 4w - 1`, `1 - w - w²`, `1 + 2w - w²`, `w² + 1`, `w`.
8. **Second block search** (p3-t9b, member `D = 2.0`, FINAL ok): 2 three-block tilings with whole-side gluing; not checked
   on other members (the `D = 1.2` ones were special to their member); not needed for 7-IX.

## Inclined prisms (13 Dec 2026; DICTO: "try settling inclined forms of pentagonal prisms, our own constructions")

Goldberg lists 7-I to 7-IX as "right or inclined" and gives no construction for the inclined ones; the constructions here are ours.

1. **Column construction (proposition, proof in the paper).** The inclined prism Π over P with lateral vector v is stacked by
   translates along v into a full column over P', the projection of P along v onto the plane normal to v. A motion g of that
   plane, extended by the identity along v, carries Π to a set filling the column over g(P'). So **Π fills space whenever P'
   tiles the plane.** P' is P squeezed by cos θ along the lean direction (θ the angle of lean); up to similarity every
   affine image of P occurs. Which inclined prisms fill space by columns is thus: which affine images of P tile.
2. **7-I:** two parallel sides survive every affine map, so every P' is type 1 again: every inclined 7-I (already proved).
3. **7-II, Lean** (`lean/Hepta7IIi.lean`, host ba7b650, built, standard axioms, honesty scan clean): `goldberg7IIi_along`,
   `goldberg7IIi_across`: every inclined prism over every convex type-2 pentagon (normal form of Hepta7II) whose lateral edges
   lean along the glide axis, (κH, 0, H), or across it, (0, κH, H), fills space, every κ, every H. Proof: the shear
   (x, y, z) -> (x + κ1 z, y + κ2 z, z) commutes with a motion of linear part diag(s1, s2, s3) iff s1 = s3 (for κ1 ≠ 0) and
   s2 = s3 (for κ2 ≠ 0); the motions of the 7-II tiling that reverse x (or y) are composed with the flip z -> H - z, which maps
   the right prism to itself (same copies, `t2cellS_image`); conjugating by the shear (`isTiling_conj`) gives the tiling.
4. **Survey (float; scripts/incl_pilot.py, incl_survey.py, FINAL ok):** for each member, every squeeze (direction φ, factor λ)
   and all 10 labellings, solve for P' of type 2 (two conditions, two unknowns) and of the member's own type.
   Type 2 (6 random members, glide frame): all solutions lie on the squeezes along or across the glide axis (62 to 67 per member,
   a curve), none off them. Types 3 to 9: 120 members (20 each of types 3, 4, 5; 15 each of 6, 7, 8, 9), no squeeze gives
   type 2; 16 members tested for their own type: only λ = 1 (the right prism). Types 6, 7, 8: the 2-block tilings contain a
   turn or mirror P -> Q besides the pgg motions, so the shear does not commute with them (my first expectation, that the
   pgg frame gives inclined 7-VI to 7-VIII as for 7-II, was wrong; the survey shows it).
5. **Special members:** a member of types 3 to 9 with two parallel sides (an adjacent angle pair adding to π) is type 1 as
   well, so its inclined prisms fill space in every direction by 7-I: type 3 with B or E = 60°; type 4 with a third right
   angle at B, D or E; James's pentagon only at D = 90° (the square with a corner cut off).
6. **Prior art (13 Dec, DICTO "prior art?", "library search too").** The column construction is Goldberg's: 1974, Three
   infinite families, p. 350: "every triangular prism, either right or inclined" fills space; "identical inclined triangular
   prisms can be assembled into infinitely long prismatic fibers, and these fibers can be bundled tightly together to fill
   three-space" (correcting Sommerville). Credited at Proposition 3. Greenfeld and Lev, J. Funct. Anal. 271 (2016) 2808-2821:
   a cylinder tiles by translations iff its base does (translations only). Rao, arXiv:1708.00274 (abstract seen). Our library:
   Part II proved the house-pentagon prism inclined along its base edge (HexaStatement, lateral (dx, 0, L)); Concordance and
   BAG-OF-TRICKS have no other inclined-prism result. Web: Wikipedia space-filling polyhedron (right prisms only).
7. **Status.** Possible (proved): every inclined 7-I; inclined 7-II leaning along or across the glide axis; inclined prisms of
   the special members of 5. Open: every other inclined 7-II to 7-IX. Blockers: (a) no theorem that a tiling of space by a
   prism must consist of columns; (b) the column construction fails only if P' tiles in no way, which needs the classification
   of convex pentagons that tile (M. Rao 2017, computer-assisted, as the source to check) and an exact search over all fifteen
   types, not only type 2 and the member's own type.

## Points to settle

Step 2 (exact constructions) was done in the study of 5 Dec 2026 (`studies/2026-12-05-goldberg-revisited`, "Heptahedra"
section): 47 pieces rebuilt exactly, every printed cell compared, an exact tiling certificate and Dehn invariant for each.
Its findings settle two of the points first listed here:

1. Federico types, "only 16 types" against 17 printed numbers: settled there (finding 3). The caption of 7-XXVI is a misprint
   (F22 with 14 edges, not F25 with 15); with it corrected the table has exactly 16 types, as the text says.
2. Open: "the 13 space-fillers of this type [F23]"; the table has 17 symbols with F23 (7-I … 7-IX, the five -s, 7-XII, 7-XX,
   7-XXI). Not addressed in the 5 Dec study.
3. 7-XI-0, named in the text, has no table row and no construction: settled there (finding 5). Only the plane through a top
   edge and the opposite bottom edge gives a heptahedron; recomputed here on two exact parameter sets (other planes through
   that axis: 8 faces).

## Plan (small steps, as Parts I and II)

1. Transcription (done).
2. Exact construction of each class in Goldberg's free parameters (as Part II: a convex hull of corners), with face count,
   edges, combinatorial type, and a check that the stated number of copies rebuilds the stated parent solid.
3. Lean, class by class, reusing the Part I/II library (`FillsSpace`): first the prisms 7-I … 7-IX (a prism over a plane tiler
   fills space), then the halvings and quarterings of solids already proved to fill space in Parts I and II.
4. Draft, scope check, his read.
> RESUME POINT (12 Dec, end of session): lean/PrismLift.lean (M2b: prism_mem, prism_proj; points of the prism over a
> polygon = polygon point x height in [0, H]) WRITTEN, NOT YET BUILT: next step copy to the host GoldbergRevisited/,
> pilot-build (timeout 280), fix, scan, axioms, commit. Then M2c: assemble 7-II (planar group words s, g, G and lattice;
> U3 invariance by composition identities; charts from t2_local / t2_line: corners A, B, D, E, C, the far break point F
> with the case split on |BC| - |DE|, edge points), using cones_cover_of_balanced, corner_cover, tiling_of_local_cover.

## Full comparator on the Palomar entry (job p3-entry-comp3, 13 Dec 2026)

Comparator with the three kernels (con-ron run with --jobs=1), 18:06-19:39 JST, about 46 GB available: "Your solution is okay!",
all three kernels accept the 54 theorems, exit 0. Negative control (7-I hypothesis |s| <= 1/2 changed to |s| <= 1): rejected
("theorem statement do not match"). Lean files identical in the public entry commits d466b3b, 89ffaa2 and 5356964 (14 Dec: docs only).

### Palomar entry measurements (moved from PALOMAR-BLOCK.md status, 14 Dec)
Status (DRAFT, delete at submission): entry commit c1d0ee6 (statement copies in Statement.lean, one module); public repository goldberg-revisited-part3-lean at d466b3b (the same Lean files; README and formalization.yaml added; test/DefEqCheck.lean left out). Build ok, DefEqCheck 0 errors,
three kernels FINAL ok (54 theorems, standard axioms; NanoDa 2490 s peak 18.6 GB, con-ron 3080 s peak 36.1 GB). Full comparator (13 Dec, job p3-entry-comp3, clean clone of c1d0ee6, con-ron run single-threaded locally with --jobs=1 because the all-core run exceeded the 60 GB cage): "Your solution is okay!": statements match, con-ron, NanoDa and the Lean kernel accept, exit 0; 18:06 to 19:39 JST (about 1 h 33 min), about 46 GB available throughout.
Negative control (13 Dec, job p3-negctl, on c1d0ee6): goldberg7I hypothesis |s| <= 1/2 changed to |s| <= 1 -> comparator "Challenge and solution theorem statement do not match: 'GoldbergRevisited.Heptahedra.goldberg7I_fillsSpace'", exit 1 (rejected, as it must be; the job's own grep looked for "does not match" and so printed FINAL FAIL).
- 14 Dec: official Palomar workflow on 770969e stopped at the 1,000-line Challenge cap (fixed in 381b1c2). The 36.1 GB con-ron peak above is with ONE worker (KJOBS=1, job p3-entry-k); Palomar runs 2 workers on a 28 GiB-minimum runner, so its con-ron will run out of memory and con-leche decides.

## Job ledger (read 16 Dec 2026, alerts cleared)
- p3-modmem, p3-asyncmem, p3-splitmem (14 Dec): Lean memory measurements for the Palomar CI (Hepta7XXI split 690 s, 10.5 GB; 7-XXIII async off 514 s, 11.4 GB); led to the CI memory fixes in submission commit 770969e. p3-lanes-build ok.
- p3-cage28 failed (HexaClam.lean:79 type mismatch), fixed: p3-cage28b build ok.
- palomar-gate-p3 failed (lake oom-kill, exit 137); palomar-gate-p3b FINAL ok (limits ok, nanoda kernel accepted); Part III then submitted.
- incl-type8 (15 members, float: no tilted squeeze tiles), incl-exact-all (types 2-9, one Lean member each, open cases []): recorded in results/INCL-EXACT.md; incl-all15 (float survey) ended with a control FAIL and is superseded by the exact runs.
