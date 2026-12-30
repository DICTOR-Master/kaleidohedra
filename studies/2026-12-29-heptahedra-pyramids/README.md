# Heptahedra pyramids and octahedra: OEIS check (29 Dec 2026)

Brief: BRIEF-from-chat.md (DICTO's Claude chat, 29 Dec). Candidates only; nothing to be proposed or submitted without DICTO.
OEIS JSON search (scripts/pyr_oeis.py; 8 terms from n = 1 and terms 2-7; control A000330 found), 29 Dec:

| Sequence | OEIS |
|---|---|
| triangular pyramid, corners / copper sites | no hits |
| square pyramid, corners / copper sites | no hits |
| octahedron, copper sites | no hits |
| octahedron, solids 2, 12, 38, 88, ... | A035597 (points of L1 norm 3 in Z^n): same values, other meaning |
| octahedron, corners 14, 55, 140, ... | A100157 (structured rhombic dodecahedral numbers, vertex structure 9) and A000330 bisected |
| octahedron from its own centre 8, 40, 112, 240, ... (8 x A000330) | no hits |

Overlap with #126 (whole shells, its Theorem 7; studies/2026-12-21-heptahedra-whole-shells): the triangular pyramid's rule (U at
every point of layer k, D at every point except the bottom layer) is #126's cone rule: moved pieces at a + b + c = k, turned window
pieces at a + b + c = k - 1. Its counts are #126's per-cone counts (layer sums (k+1)^2, totals A000330); the octahedron grown from
its own centre is #126's octahedron build (8 x A000330). Geometric identity of the chat's coordinates with #126's cone not yet checked.
Independent recount (scripts/recount_indep.py, 29 Dec; written from the brief's definitions, not its script: corners cut a third
along the edges, U = point reflection of D through its hexagon centre, exact x3 coordinates): solids, corners and copper sites of
all three bodies for n = 1..14 agree with the fitted formulas (42 rows, FINAL ok; the chat's terms were to n = 9). The reflection
definition of U agrees with the brief's "signs reversed at o + (2,2,2)" (hexagon centre o + (1,1,1)).
Done on 29 Dec (next section): proofs of all the formulas; the identity of the triangular pyramid with #126's cone.

## Proofs (29 Dec)
PURPOSE: prove the fitted formulas for every n and settle the two identity questions. Written proofs: PROOFS.md.
- Proved for every n ≥ 1 (PROOFS.md Sections 3 to 5), all nine counts: solids (triangular P(n) = A000330, square 2P(n) = A006331,
  octahedron 2 Oct(n) = twice A005900), corners (triangular (4n³+27n²+23n+6)/6, square (4n³+21n²+14n+3)/3, octahedron
  (n+1)(2n+1)(4n+3)/3 = P(2n+1)), copper sites (triangular (4n³+27n²+41n+6)/6, square (8n³+57n²+49n+6)/6, octahedron
  (n+1)(8n²+19n+3)/3). Method: with q = (P − (1,1,1))/2 the tips and cut corners are doubled lattice points and the hexagon
  corners and long-edge sites are midpoints of lattice edges; corners = |X| + |H|, sites = corners + |Λ \ H|, each an explicit set.
  The OEIS entries met (A000330, A006331, A005900, A035597, A100157) belong to their authors.
- Octahedron corners = P(2n+1) (Section 6): no matching of corners with the solids of the triangular pyramid of 2n + 1 layers
  was found. Proved: for n ≥ 2 no matching can commute with the three-fold turn (fixed points: at most n/3 + 3 corners against at
  least (4n+1)/3 solids). The two totals split into the same two numbers 8P(n) and (n+1)(2n+1), as totals of parts only. The
  equality rests on the two formula proofs.
- Triangular pyramid = one cone of #126 (Section 7): YES. The similarity φ(P) = ((5,5,5) − P)/2 takes the brief's U at
  o = (−4i−4j, −4i−4m, −4j−4m) onto H(T₀) + i a₁ + j a₂ + m a₃ and D at o onto H′(T₀) + i a₁ + j a₂ + m a₃, with
  T₀ = (0,0,0), (3,3,0), (3,0,3), (0,3,3) the regular tetrahedron of #126's Theorem 1, aᵢ = (2/3)Xᵢ. So U is the moved piece, D the
  turned (window) piece, layer k is shell k, and "D except in the bottom layer" is "the window pieces of shells 1..n−1": the
  pyramid of n layers is the filled build of depth n − 1 in the cone of T₀ (#126 Theorem 7). The cones of #126's five Platonic
  builds are affine images of it (their centre tetrahedra are not regular), so the three triangular counts hold for one cone of
  each of them.
- Lean (PROOFS.md Section 8; lean-pilot/TriPyramid.lean, SquarePyramid.lean, Octahedron.lean; local only, nothing pushed to any
  Lean repository or to Palomar): all nine formulas proved for every n as cardinalities of explicit finite sets of triples of
  natural numbers (theorems solids_formula, corners_formula, sites_formula in each file, corners_eq_pyramidal for the octahedron;
  axioms propext, Classical.choice, Quot.sound; no sorry, no native_decide). Outside Lean, checked exactly by
  scripts/lean_frame_checks.py (n = 1..12): the lists of corners and sites written in the Lean files are the brief's solids in a
  whole-number frame, and the position sets are the brief's. The files are scratch files compiled one by one against an existing
  Mathlib build (lean-pilot/check.sh); they are not a Palomar entry (no lake project, no statement comparison, no comparator run).
- Checks: scripts/proof_checks.py (every set named in the proofs compared, as sets, with the geometry, n = 1..14: FINAL ok);
  scripts/lean_frame_checks.py (n = 1..12: FINAL ok); lean-pilot/check.sh (the three files compile without errors; first terms
  from the Lean definitions = the brief's terms for n = 1..4; six controls, one coefficient changed in each corner and site
  statement, all rejected: FINAL ok). Logs: results/proof-checks.log, results/lean-frame-checks.log, results/lean-check.log.
- Not done, by design: nothing submitted or proposed (candidates only); no Palomar packaging of the Lean files.

## Crystal parallels (29 Dec)
PURPOSE: test DICTO's three ideas of 29 Dec 2026 exactly: "copper atoms seem to match the pyramidal arrangement of heptahedra, are
there any other parallels for the different platonic heptahedra"; "doesn't octahedron match the four-sided pyramid reading of the
copper atoms but grown in a different way"; "try to find real world equivalence for cube and octahedron". The ideas are DICTO's;
checks with Claude (Anthropic). Script scripts/crystal_parallels.py, log results/crystal-parallels.log (FINAL ok, 92 of 92 checks,
seconds). Exact arithmetic (whole numbers, fractions, ℚ(√5)); the one numerical comparison is with the measured Bergman structure.
"Site" = corner of a piece or the midpoint of one of its three long edges (the brief's copper sites).

Sources read. Structure data: Mehl, Hicks, Toher, Levy, Hanson, Hart, Curtarolo, The AFLOW Library of Crystallographic Prototypes:
Part 1, Comput. Mater. Sci. 136 (2017) S1–S828, arXiv:1607.02532: entries Cu2Mg cubic Laves C15 (A2B_cF24_227_d_a), α-ReO3 D0₉
(A3B_cP4_221_d_a), cubic perovskite E2₁ (AB3C_cP5_221_a_c_b), Cu3Au L1₂, CuTi3 L6₀, CaCuO2, high-pressure H3S (A3B_cI8_229_b_a),
Bergman Mg32(Al,Zn)49 (AB32C48_cI162_204_a_2efg_2gh); the index of Part 4 (Eckert et al., arXiv:2401.06875) for the labels of space
groups 123, 221, 229. The originals AFLOW cites were not read: Friauf, J. Am. Chem. Soc. 49 (1927) 3107 (MgCu2); Meisel, Z. Anorg.
Allg. Chem. 207 (1932) 121 (ReO3); Bergman, Waugh, Pauling, Acta Cryst. 10 (1957) 254. Mackay shells (20 distorted close-packed
tetrahedra, shell k = triangular lattice on the faces of an icosahedron, 10k² + 2 sites, totals 1, 13, 55, 147, 309) as defined in
Canestrari, Nelli, Ferrando, arXiv:2406.07137, who cite Mackay, Acta Cryst. 15 (1962) 916 (not read).
Obstacles: aflow.org did not answer (the arXiv papers were used; Parts 2, 3, 5 were not read, Part 3 is too large to fetch);
spglib is not installed on the compute host, so the symmetry groups were found by hand: every lattice isometry is listed exactly,
those that keep the point set are kept, and the group is named from its point group, its lattice type and its site symmetries.
Controls of that finder: the AFLOW positions of C15, ReO3, perovskite, CuTi3 and body-centred cubic come back as Fd-3m, Pm-3m, Pm-3m,
P4/mmm, Im-3m with the right site symmetries; C15 with one Cu moved is rejected.

One fact behind everything (#126 Proposition 3): in the frame of its own steps a₁, a₂, a₃ every piece is half of the unit cell, so in
the tiling of #126 Corollary 2 the sites are the lattice points (tips and cut corners) and the midpoints of the lattice edges along
a₁, a₂, a₃ (hexagon corners and long-edge sites): four sites to a cell, two to a heptahedron, for all five solids. Only the shape of
the cell differs. A closed piece holds exactly 13 sites, its own.

(a) T heptahedra and MgCu2: YES, exactly. The translation x = (P − (1,1,1))/8 (brief coordinates P, x in units of the cubic cell a;
no turn needed) takes the brief's copper sites onto the Cu positions 16d and the centres of the uncut tetrahedra onto the Mg
positions 8a of C15 (Fd-3m, No. 227, AFLOW origin: Mg (1/8,1/8,1/8), Cu (1/2,1/2,1/2)), both at once; 48 maps do it, the point group
order. a = 8 brief units, so the short edge is a√2/4, the Cu–Cu distance. All 10 corners of every solid are Cu, none is anything
else; the 3 long-edge sites are Cu; they are corners of the neighbouring solids. The C15 Cu positions in a closed solid are exactly
its 13 sites; exactly one Mg lies in it, strictly inside, with its 12 Cu neighbours (every site but the tip) at a√11/8. A primitive
cell holds 2 heptahedra, 2 Mg, 4 Cu: one heptahedron per formula unit MgCu2. Controls rejected: Mg on 8b (the centre of the small
limb tetrahedron), Cu on 16c, all points of the fine face-centred lattice; AFLOW C15 hidden by an isometry is found again.
The division into heptahedra (which limb is kept) has only the symmetry R-3m; the sites have the full Fd-3m. This is the regular
piece of the brief (#126 Theorem 1); #126's "tetrahedron's heptahedron" (centre to face) is a different, flatter piece: its sites
are the body-centred cubic points and the midpoints of three of the four diagonal bonds, R-3m, no cubic structure.

(b) DICTO's octahedron question: #126's octahedron build is NOT an affine image of an octahedron of T heptahedra; the two agree in
count (8, 40, 112, 240 = 8 × A000330) and cone by cone, and the copper sites do go over. Exactly:
- One affine map A (φ of PROOFS Section 7, then the coordinates s of the steps aᵢ = 2fᵢ) sends the whole MgCu2 arrangement onto the
  unit cubes, each cut across the same diagonal (1,1,1): the tiling of the octahedron's heptahedra of #126 Corollary 2. It sends the
  copper sites onto the cube corners and edge midpoints. So DICTO's reading holds in this form: the octahedron's heptahedra carry
  the same sites as the copper reading, stretched along one body diagonal (cell angle 60° to 90°), and #126's build grows them
  differently: it turns the cut with the cone.
- Of the 8 P(n) pieces of #126's octahedron build exactly 2 P(n) are pieces of that one tiling: the cones + + + and − − − (two opposite
  triangular pyramids, apex to apex, of the MgCu2 arrangement). The other six cones are cut across the other three diagonals.
- Obstruction 1: an affine map sends tips to tips. In the MgCu2 arrangement a point is the tip of at most 2 solids; in #126's build 8
  pieces have their tip at the centre. So no part of the MgCu2 arrangement is an affine image of the build.
- Obstruction 2 (any octahedron of regular pieces grown from its centre): the eight cones of the build fill all directions; eight
  regular corners have solid angle 8(3 arccos(1/3) − π) < 4π, because arccos(1/3) < π/2. A linear map making the cone + + + regular
  makes only + + + and − − − regular. Eight regular pyramids, one in each octant, do exist without overlaps and have the chat's count
  8 P(n), but they leave the six axis directions open and belong to four different MgCu2 arrangements: equal in count only.
- The octahedron the chat counted (2 Oct(n) = 2, 12, 38, ...) is a region of the one MgCu2 arrangement: a third, different body.

(c) Octahedron and cube.
Octahedron, sites: the same point set as α-ReO3 (D0₉, Pm-3m, No. 221), literally AFLOW's positions: tips and cut corners on 1a
(0,0,0) (Re), hexagon corners and long-edge sites on 3d (1/2,0,0) (O); cell edge = a third of the octahedron's diagonal. AFLOW lists
Cu3N, WO3, UO3 with this structure (read as A3B, Cu3N has its copper on 3d, the hexagon corners). With the hexagon centres (cube
centres, 1b) added: the same point set as cubic perovskite CaTiO3 (E2₁) after the origin shift (1/2,1/2,1/2): Ti = tips and cut
corners, O = hexagon corners and long-edge sites, Ca = hexagon centres; one turned pair of heptahedra per formula unit. The centres of
the uncut tetrahedra (the Mg of the T case) do not fit: with them only R-3m is left. Rejected controls: Cu3Au, CsCl.
The same site set belongs to all three fillings: the tiling of Corollary 2 (as a tiling R-3m, No. 166), the tiling by bodies, and
#126's build (depths 0 to 3: all sites in this one periodic set). Tiling by bodies (truncated octahedra, 8 pieces each, body-centred
cubic, cell 2 cube edges): Im-3m, No. 229, with every site of one kind only: tips 2a, cut corners 6b, hexagon corners 12d,
long-edge sites 12e (x = 1/4). Tips + cut corners are AFLOW's high-pressure H3S positions (S 2a, H 6b: same point set); tips +
hexagon corners are the positions 2a + 12d of the AFLOW label for high-pressure cubic CaH6 (AB6_cI14_229_a_d, from the index of
Part 4; neither position has a free parameter; the entry itself was not read).
Cube, sites: a₁ = (1,0,0), a₂ = (1,1,1), a₃ = (1,1,−1) in thirds of the cube edge; the lattice is primitive tetragonal with
c = a₁ (length 1) and a = a₂ − a₁, a₃ − a₁ (length √2); space group P4/mmm, No. 123; sites 1a (0,0,0) (tips and cut corners),
1b (0,0,1/2) (midpoints along a₁), 2e (0,1/2,1/2) (midpoints along a₂, a₃); hexagon centres on 1d (1/2,1/2,1/2). This is the ReO3
arrangement pressed along one fourfold axis to c/a = 1/√2 exactly (the "Re" place falls on the a₁ midpoints): same symmetry type as a
tetragonal ReO3, NOT the same point set as any structure found. Rejected: CuTi3, CaCuO2 (with and without the hexagon centres); none
of the 21 AFLOW labels of space group 123 in the Part 4 index has these positions (nearest: AB2C2_tP5_123_b_e_ac, one more site).
As a tiling the cube's Corollary 2 tiling has C2/m. #126's cube build is not one crystal: its 24 cones carry three different
periodic site sets, 8 cones each, one per fourfold axis (three domains); all its sites are whole-number points, body centres or
edge midpoints of the grid of a third of the cube edge.
Table (sites of the Corollary 2 tiling | the tiling itself): T regular Fd-3m | R-3m; T of #126 R-3m | R-3m; O Pm-3m | R-3m;
C P4/mmm | C2/m; I R-3m | R-3m; D Cmmm | C2/m.

(d) Dodecahedron and icosahedron. Proved before (studies/2026-12-23-heptahedra-carbon-cages, #126 Theorem 8): the skins are the
Goldberg cages GP(n+1, n+1) (D) and GP(n+1, 0) (I).
Icosahedron, verified here: the tips and cut corners of the filled build of depth d are exactly the Mackay icosahedron of d + 1
shells (13, 55, 147 sites for d = 0, 1, 2) plus the 20·d(d+1)/2 face points of the next shell; skin n stands on Mackay shell n + 1
(10(n+1)² + 2 sites): its 20(n+1)² pieces sit one on each triangle of the shell, three cut corners on three neighbouring sites
(n = 0..3). The Mackay shell is the triangulation dual to the cage of the skin. The whole site set is not a Mackay icosahedron: the
body's 85 sites hold 25 of the 55 sites of the Mackay icosahedron of half spacing and miss its 30 edge sites.
Bergman cluster (AFLOW parameters, numerical): shells 12, 20, 12, 60 at radii 1 : 1.81 : 1.98 : 2.66–3.03. The icosahedron body
has 12, 12, 60 at 1 : 2 : 2.606 and nothing where Bergman has its 20: same shell types in part, not the same point set. The
dodecahedron body (12, 20, 12, 20, 60, 60, 60 at 1 : 1.258 : 2 : 2.517 : ...) matches neither cluster. Its skin's cut corners number
30k² + 2 (k = 1, 2, 3), the count 10T + 2 of the class (k, k) that Canestrari et al. call Bergman-type, but they lie on the flat
faces of a dodecahedron: a match of network and count, not of positions. Quasicrystals: the link already in #126 Section 7 (the
I piece (DICTO Icosahedron Heptahedron) is half the prolate golden rhombohedron of the Ammann–Kramer–Neri tiling) stands; nothing further was verified.
Not done: no search of structure databases beyond the AFLOW papers named; nothing proposed or published.
