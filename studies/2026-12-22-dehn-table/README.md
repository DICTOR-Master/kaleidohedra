# The Dehn table, and why the bridges of the Platonic mixes are necessary (22 Dec 2026)

**Purpose.** DICTO's decision 1a of 21 Dec 2026 (Concordance lead "Dehn table of every catalogued piece in one basis; bridge
pieces necessary in the Platonic mixes (#47, #106)?"): (A) the exact Dehn invariants of the catalogued pieces in ONE basis;
(B) a theorem that the bridge pieces of #47 and #106 are necessary, because their Dehn invariants must cancel those of the
dodecahedra and icosahedra.

**Known / new.** Known: Dehn (1901); the invariant and the basis angles are those of DICTO's Dehn Canon (Palomar
PALOMAR-2026-11-20-000003); #47 Corollary 1 and DICTO's platonic-fill entry (`platonic_mix`, PALOMAR-2026-11-26-000029) already
show by the local edge count of #44 that no tiling by Platonic solids and rational-angle pieces contains a dodecahedron or an
icosahedron. New here: the one-basis table of more than forty pieces with controls; the exact Dehn balance of every repeating unit of #47
and of all 127 mixes of #106, with and without the bridges; and a Lean form of the necessity with the quantitative budget the
bridges must meet.

## The basis

Every Dehn invariant is written D(P) = L_T ⊗ T + L_A ⊗ A + L_B ⊗ B in ℝ ⊗_ℚ (ℝ/ℚπ), with
T = arccos(1/3) (`tetDihedral`), A = arccos(1/√5) (`wordAlpha`; θ_D = π − A), B = arccos((3 − √5)/√(3(10 − 2√5))) (`wordBeta`;
θ_I ≡ A + 2B mod π). T, A, B are independent over ℚ modulo π (Dehn Canon `tet_word_angles_indep`, Lean). The coefficients L
are exact real numbers. Every dihedral angle of every piece below is found by PSLQ and then **certified exactly**: the
sine of the integer combination is shown to vanish by its minimal polynomial. The only angles outside span{π, T, A, B} are two
angles of the OG (below).

## Table A (exact; edge 1 unless stated; the invariant scales linearly with size)

| piece | L_T | L_A | L_B |
|---|---|---|---|
| tetrahedron T | 6 | 0 | 0 |
| octahedron O | −12 | 0 | 0 |
| cube C, rhombic dodecahedron, truncated octahedron, truncated cuboctahedron, truncated icosidodecahedron | 0 | 0 | 0 |
| dodecahedron D | 0 | −30 | 0 |
| icosahedron I | 0 | −30 | −60 |
| cuboctahedron | 12 | 0 | 0 |
| face pyramids (#44): of T (= Q of #47) / O / C / D / I (Cleo-Icos) | 3/2 / −3/2 / 0 / 0 / 0 | 0 / 0 / 0 / −5/2 / −3/2 | 0 / 0 / 0 / 0 / −3 |
| Euclid's roof (on the cube of edge φ) | 0 | −5 | 0 |
| X = cube(φ) − roof / Y = cube(φ) + roof / Dogstar S = cube(φ) − 6 roofs | 0 | 5 / −5 / 30 | 0 |
| P, half octahedron | −6 | 0 | 0 |
| Q′ = Q at size L = φ²/√2 | (9√2 + 3√10)/8 | 0 | 0 |
| Admiral Cap A (#47 scale) = two half caps | −(3√2 + √10)/2 | 5 | 10 |
| octahedron of edge L | −(9√2 + 3√10) | 0 | 0 |
| #106: cap (one shape) | (9√2 + 3√10)/8 | −15/4 | 0 |
| #106: corner tetrahedron, legs φ / legs φ/2 | −3(√2 + √10)/4 / −3(√2 + √10)/8 | 0 | 0 |
| #106: octant piece | 3(√2 + √10)/8 | 0 | 0 |
| #106: T of edge φ√2 / O of edge φ/√2 / CO of edge φ/√2 | 3(√2 + √10) / −3(√2 + √10) / 3(√2 + √10) | 0 | 0 |
| #106: RD pyramid, XR = cube(φ) − RD pyramid, RD cell | 0 | 0 | 0 |
| Karma (#22): icosahedron of edge 1/φ | 0 | 15 − 15√5 | 30 − 30√5 |
| Karma: CLEO / AXE / pentagonal pyramid | 0 | 3 / φ / −10 | (3√5 − 3)/2 / 6 / −15 |
| Antonius (#44), library frame | 0 | 12 | 24 |
| half Admiral Cap, library frame (icosahedron of edge 4) | −(3√2 + √10) | 10 | 20 |
| truncated tetrahedron, library frame | −12√2 | 0 | 0 |
| truncated icosahedron, library frame | 0 | 120 | 0 |
| truncated dodecahedron, library frame | 0 | 60√5 − 60 | 120√5 − 120 |
| icosidodecahedron, library frame | 0 | 240 | 240 |
| J63, library frame | 0 | 0 | −60 |
| OG / cut OG, library frame | 0 / 0 | 0 / −120 | 0 / 0 — plus N1, N2 parts (below) |

Forms like √(63 + 27√5)/4 in the log are the same numbers (e.g. = (9√2 + 3√10)/8 = (3/2)L). OG and cut OG need two further angles,
N1 = arccos(−(80 + 9√5)/109) and N2 (exact cosine in `results/dehn-table.log`): OG = (3240 + 360√5) ⊗ N1 + 4560(√15 − √3) ⊗ N2,
cut OG = −120 ⊗ A − 120 ⊗ N1 + 240(√15 − √3) ⊗ N2. **These two angles are already in Lean:** the Cancelling Packets entry's
`og_dehn`, `cutOG_dehn` (module Packets/OGDehn, with `og_dehn_ne_zero`, `cutOG_dehn_ne_zero`) give both invariants exactly in two-term
form, with `arccos(−cHex) ∉ ℚπ` (`hex_not_ratPi`). Exactly (`scripts/og_angles.py`, FINAL ok): N1 = arccos(−cKK) and
N2 = arccos(−cHex) (equal cosines, minimal polynomials), so OG here is `og_dehn` term for term (same frame); and
2·arccos(−cTP) + A + N1 = π exactly (exact sine zero, cosine −1), which turns `cutOG_dehn`'s 240 ⊗ arccos(−cTP) into
−120 ⊗ A − 120 ⊗ N1. Controls that must fail: cos N2 ≠ −cTP; arccos(−cTP) + A + N1 ∉ ℚπ. Still open: whether N1, N2 are
independent of T, A, B modulo π (PSLQ: no relation with coefficients up to 10⁶ at 80 digits). Obstacle: both cosines are
irrational in ℚ(√5), so the rational-squared-cosine criterion of Conway, Radin and Sadun, which gives the independence of T, A, B,
does not apply, and no Lean or exact tool here decides it. Library-frame pieces use the exact corners of the generated files of DICTO's Lean library (Packets,
FacePyr, PlatonicFill); the rest are built from exact coordinates in `scripts/dehn_table.py`. Full log: `results/dehn-table.log`,
machine-readable: `results/dehn-table.json`.

**Controls (24 exact, all pass):** cube, RD, truncated octahedron zero; octet 2T + O = 0; T = 6 ⊗ T, O = −12 ⊗ T, D = −30 ⊗ A;
the icosahedron agrees with the Dehn Canon's `dehnSet_ico_ab` (−120 A − 240 B at edge 4); T, O, D, I each equal to the sum of
their face pyramids; O = 2P; Euclid D = cube(φ) + 6 roofs; Y computed directly from its own edges = cube(φ) + roof; 6 Admiral
Caps (each two library half caps) = O_L − I; the #106 skins of T, O, CO (each D = solid + skin pieces); the Karma shell
D = I(1/φ) + 12 pentagonal pyramids + 30 AXE + 20 CLEO (also its volume); the sphere-unit skin D = I + 6 A + 8 caps; RD cell zero;
negative controls: D and I alone are not zero.

**Recheck of Table A (22 Dec, exact edge pass).** The first engine turned squared edge lengths into radicals with sympy's
`nsimplify`, which guesses a closed form from decimals; one guess was a wrong nested radical. The engine now never guesses
(`scripts/dehn_engine.py`): face structure verified exactly (face corners on the plane, all other corners strictly inside),
edge lengths as exact radicals of exact squared lengths, zero tested by minimal polynomial, a shorter form kept only when proved
equal by minimal polynomial. The whole table was recomputed (host job, FINAL ok) and compared row by row with the published one
(`scripts/table_a_recheck.py`, `results/dehn-table-published.json` = the table as first published, `results/table-a-recheck.log`):
**49 of 49 rows the same, exactly; no row changed.** Only display forms differ (e.g. Q′: √(63 + 27√5)/4 now printed as
(9√2 + 3√10)/8, equal by minimal polynomial). N1 and N2: equal exact cosines. Controls 32/32 pass in the new run; every unit with
its bridges is zero. The final ok line depends on all of these.

## Table B: the repeating units (exact)

The tilings are periodic (#106: the block of `one_world.py`, 2n × 2n cells × 3 layers for a mix of n solids, stacked) or stacks
of slabs each periodic along its planes (#47). For one repeating unit the Dehn invariants add up to zero (fundamental domain
scissors congruent to a parallelepiped, or to a prism over the plane cell for a slab).

| unit | with the bridges | the Platonic solids alone |
|---|---|---|
| #47 dodecahedron slab: D + S + 2X + 2Y | 0 | −30 ⊗ A |
| #47 octet slab, one layer: 4T + 4P (or 16Q + 4P without T) | 0 | 24 ⊗ T |
| #47 icosahedron slab, one (111) layer: I + 6A + 8Q′ | 0 | −30 ⊗ A − 60 ⊗ B |
| #106 one world, each of the 127 mixes | 0 (all 127) | A/B part nonzero exactly when D or I is in the mix |
| #106, mix D (block 2×2×3) | 0 | −60 ⊗ A |
| #106, mix I (Karma cells) | 0 | (30 − 30√5) ⊗ A + (60 − 60√5) ⊗ B |
| #106, all seven (block 14×14×3) | 0 | 42(√2 + √10) ⊗ T − (210 + 210√5) ⊗ A + (420 − 420√5) ⊗ B |

In words: the roofs carry −5 ⊗ A each, so the Dogstar (+30), X (+5) and Y (−5) together return exactly the +30 ⊗ A that each
dodecahedron takes; the Admiral Caps (+5 ⊗ A + 10 ⊗ B each, six per icosahedron) return exactly the icosahedron's
−30 ⊗ A − 60 ⊗ B; the face pyramids Q′ balance the T-part of the large octahedron.

## The necessity theorem (Lean, library module `DehnTable/Bridges.lean`, copy in `lean/`)

- `DehnTable.unit_without_bridges`: finitely many tiles, each a similar copy (any size, any position, mirror allowed) of the
  dodecahedron, icosahedron, tetrahedron or octahedron, or a piece of Dehn invariant zero (cubes, rhombic dodecahedra, any solid
  with rational dihedral angles); **if their Dehn invariants add up to zero, none of them is a dodecahedron or an icosahedron.**
- `DehnTable.bridges_alphaPart`: in any finite family of tiles with zero Dehn sum that contains a dodecahedron or an
  icosahedron, the other tiles carry a strictly positive A-reading (`alphaPart`): exactly 30(2√5 − 2)Σa_D + 120Σa_I in the
  canon's frames. This is the budget the bridges must meet; Table B shows the kits of #47 and #106 meet it exactly.
- `alphaPart`: the ℚ-linear reading L ⊗ A ↦ L, L ⊗ T ↦ 0, L ⊗ B ↦ 0 (exists by `tet_word_angles_indep`);
  `alphaPart_dod` = −30(2√5 − 2), `alphaPart_ico` = −120, tetrahedron and octahedron 0.
- Controls: `octet_control` (two tetrahedra and one octahedron of one edge sum to zero: the hypothesis can hold without D, I),
  `cube_control`, `dod_alphaPart_ne_zero` (negative control).
- Axioms: `propext`, `Classical.choice`, `Quot.sound` only (`results/lean-axioms.log`); no `sorry`, no `native_decide`.
  Built against the Dehn Canon modules of the library (identical to the registered entry), Lean v4.35.0-rc2, Mathlib v4.35.0-rc2.

**What is proved, exactly.** Lean: the implication "zero Dehn sum over the unit ⇒ no dodecahedron, no icosahedron" for tiles that
are Platonic copies or zero pieces, and the positive budget for the rest. Exact computation (certified angles, minimal
polynomials): Table A and Table B. The hypothesis `hsum` is now proved for periodic tilings and periodic slabs (next section).

## The fundamental-domain step in Lean (22 Dec, gap `hsum`; library module `DehnTable/Periodic.lean`, copy in `lean/`)

A `Frame` is three normals n_i and three edge vectors v_j with ⟪n_i, v_j⟫ = δ_ij; its cell is the parallelepiped
0 ≤ ⟪n_i, x⟫ ≤ 1 spanned by the v_j, its lattice the translations tr m = Σ m_j v_j (m ∈ ℤ³). Reused from the Dehn Canon, not
redone: additivity over dissections (`dehnSet_dissection`), invariance under rigid motions (`dehnSet_image`), scaling
(`dehnSet_smul_set`). The Cancelling Packets entry has no additivity statement per repeating unit (its tiling theorems, Packets/Tiling
`theorem4a`, `theorem4b`, use a local angle condition at the edges), so nothing there was reusable for this step.

- `Frame.dehnSet_cell`: **every parallelepiped has Dehn invariant zero.** The cell is cut into eight translates of the half-size
  cell, so D = 8 · (D/2) = 4D, hence D = 0. (No dihedral angle is computed; this replaces the angle pairing θ + (π − θ).)
- `dehn_sum_periodic`: finitely many convex tiles whose translates by a set M ∋ 0 of lattice vectors (closed under negation)
  have pairwise disjoint interiors and fill exactly the union of the translated cells: **Σ D(tiles) = 0.** Proof: each tile is
  cut by the cells, each piece moved back into the base cell by a lattice translation; the moved pieces dissect the cell
  (finitely many, since the tiles are bounded).
- `dehn_sum_space` (M = ℤ³; the translates fill space: the tilings of #106) and `dehn_sum_slab` (M = ℤ² × 0; the translates fill
  the slab 0 ≤ ⟪n_2, x⟫ ≤ 1: a slab with flat faces, periodic along its planes, i.e. each slab of #47; a stack of such slabs is
  handled slab by slab).
- `space_without_bridges`, `slab_without_bridges`: **the necessity theorem with no `hsum` hypothesis**: no periodic tiling of
  space, and no periodic slab, by similar copies of the Platonic solids and pieces of Dehn invariant zero contains a dodecahedron
  or an icosahedron. `periodic_bridges_alphaPart`: the bridge budget for every periodic tiling or slab.
- Controls: `stdFrame` (the unit cube is a frame), `cell_tiles_space` (the hypotheses can be met), `tetra_not_periodic`
  (negative: no copy of the regular tetrahedron tiles space by the translations of any lattice). Must fail
  (`lean/ControlsMustFail.lean`, `results/lean-controls-must-fail.log`, three errors as required): the space theorem without
  the covering hypothesis; the necessity theorem without the tile condition; the heptahedron statement with the cut moved.
- Axioms: `propext`, `Classical.choice`, `Quot.sound` only, every theorem (`results/lean-axioms-periodic.log`); no `sorry`.

**What remains of gap `hsum`.** (1) Applying the theorems to the three units of #47 (D + S + 2X + 2Y; 4T + 4P; I + 6A + 8Q′) and to
#106 needs, for each, the tiles as convex polytopes in Lean and a proof of the two tiling hypotheses (disjoint interiors of all
lattice translates, exact cover of the slab or of space). The pieces of #47 and their invariants are now in Lean (section "Table B in
Lean" below), and the balances are Lean statements; still open: the cover/disjointness over a lattice, a geometric certificate (facet data
plus a cell-by-cell check) that does not exist yet; the tiling facts stand on the papers' constructions and exact checks. (2) Non-periodic tilings:
Debrunner's theorem (a polytope that tiles space has Dehn invariant zero; Debrunner 1980, extended by Lagarias and Moews 1995) uses
an asymptotic averaging argument over large balls; it is not formalised. Not needed for the necessity: the local edge count of #44
(platonic-fill `platonic_mix`, Lean) covers every tiling, periodic or not; the Dehn route adds the budget the bridges must carry.
(3) Done 22 Dec: the roof, Y, X, S, the Admiral Cap, P, Q, Q′ and the three units of #47 in Lean (section "Table B in Lean").

## Table B in Lean (22 Dec; library modules `DehnTable/Kit47.lean`, `DehnTable/Kit47Units.lean`, copies in `lean/`)

The pieces are the exact solids of the #47 kit already in the library (`DictoNesting.Vol.Mix057`: every piece the hull of its
ℤ[φ] corners with a kernel-checked fan certificate). **No dihedral angle is computed**: every invariant comes from a dissection
(`dehnSet_dissection`) and the Dehn Canon's values for the dodecahedron, icosahedron, octahedron, tetrahedron and cube.

- Frames (exact matching of face planes): the kit's dodecahedron, icosahedron, octahedron and cube are the canon's, scaled
  (and for the dodecahedron turned by x ↔ y): `pdod_frame`, `pico_frame`, `pocta_frame`, `pcube_frame`; `dehn_dodeca`
  (−30 ⊗ A), `dehn_icosa` (−30 ⊗ A − 60 ⊗ B), `dehn_octaL` (octahedron of edge L: −6√2φ² ⊗ T = −(9√2 + 3√10) ⊗ T).
- `euclid_dissection`: **Euclid XIII.17 in Lean**: the dodecahedron (twice size) is the cube and six roofs, pairwise disjoint
  interiors. **`dehn_roof`: Euclid's roof has −5 ⊗ A.**
- **`dehn_Y`: Y = cube(φ) + roof (convex, `Y_dissection`) has −5 ⊗ A.**
- **`dehn_X`, `dehn_dogstar`**: X = cube(φ) − roof and the Dogstar S = cube(φ) − 6 roofs are not convex; for **every** dissection
  of them into convex polytopes (with the roofs filling the cube) the pieces add up to **5 ⊗ A** and **30 ⊗ A**.
- **`dehn_admiralCap`: the Admiral Cap (#47 scale, its two tetrahedra) has −√2φ² ⊗ T + 5 ⊗ A + 10 ⊗ B**
  (√2φ² = (3√2 + √10)/2, `sqrt2_gold_sq`), from `dehn_POcta_caps`: the octahedron is the icosahedron and six Admiral Caps
  (Table 2 of #44; the six caps are images of one under the kit's isometries).
- `dehn_halfOct`: **P (half octahedron, edge 2√2) has −12√2 ⊗ T** (cut `dehnSet_cut` and the mirror z ↦ −z);
  `tetra_dissection`, **`dehn_tetPyr`: Q (face pyramid of the tetrahedron of edge 2√2) has 3√2 ⊗ T**; `dehn_Q` (edge 1:
  3/2 ⊗ T); **`dehn_Qp`: Q′ (edge L = φ²/√2) has (3√2φ²/4) ⊗ T = (9√2 + 3√10)/8 ⊗ T.**
- **The three units of #47**: `octetSlab_balance` (4T + 4P = 0 and 16Q + 4P = 0); `dodSlab_balance` (D + S + 2X + 2Y = 0, for any
  convex dissections of S and of the two X: `IsSDissection`, `IsXDissection`); `icoSlab_balance` (I + 6A + 8Q′ = 0); also
  `octaL_Qp` (the octahedron of edge L and eight Q′).
- **The link to the necessity theorems**: `dodeca_similar`, `icosa_similar` (the kit's D and I are similar copies of the canon's, at
  scales φ/4 and 1/4, so tiles of `PlatonicOrZero`); **`dod_bridges_budget`, `ico_bridges_budget`**: the bridges of each unit carry
  the A-reading 30, exactly the budget 30(2√5 − 2)·(φ/4) = 30 resp. 120·(1/4) = 30 that `bridges_alphaPart` /
  `periodic_bridges_alphaPart` demand.
- Controls: `dodSlab_without_bridges_ne`, `icoSlab_without_bridges_ne` (the units without bridges are not zero),
  `icoSlab_without_Qp_ne` (I + 6A is the octahedron of edge L, not zero). Must fail (`lean/ControlsMustFailKit47.lean`,
  `results/lean-controls-must-fail-kit47.log`, five errors as required): roof with −4; Admiral Cap without its T part; octet slab
  with three P; icosahedron slab with six Q′; the dodecahedron alone zero.
- Axioms: `propext`, `Classical.choice`, `Quot.sound` only, all 31 theorems listed in `lean/AxiomsKit47.lean`
  (`results/lean-axioms-kit47.log`); no `sorry`, no `native_decide`.

**Not proved in Lean (open).** (a) The non-convex X and S are not built as Lean solids: the theorems hold for every convex
dissection, but no particular dissection is given. Obstacle: the kit has no exact convex pieces filling cube − roof (the obvious
cut, the cube by the roof's two slanted planes, gives pieces that are not in Mix057; their corners and fan certificates have to be
generated). (b) The tiling hypotheses of `dehn_sum_slab` for the three units (all lattice translates have disjoint interiors and
fill the slab): with them `dehn_sum_slab` gives the balances directly from the tiling, and `slab_without_bridges` the necessity
for #47 itself. Obstacle: a geometric certificate (facet data of every tile, the slab lattice, a cell-by-cell cover check) that does
not exist yet. (c) #106's 127 mixes: the cap, corner tetrahedra, octant piece and RD pyramid of #106 have no Lean solids.

## The DICTO Heptahedra (22 Dec, gap 2; library module `DehnTable/Heptahedra.lean`, script `scripts/heptahedra_rows.py`)

**Every DICTO heptahedron has Dehn invariant zero.** Lean: `Frame.dehnSet_centralHalf` (every half of a parallelepiped cut by
any plane through its centre has D = 0: the point reflection in the centre exchanges the halves, so 0 = D(cell) = 2 D(half));
`Frame.heptahedron_eq` (the half cut by Σ⟪n_i, x⟫ = 3/2 is exactly the tetrahedron with corner 0 and far corners (3/2)v_i, the
three far corners cut a third of the way along the edges: #126's piece, by its Proposition 3); `Frame.dehnSet_heptahedron`;
`exists_frame` (any three independent vectors are the edges of a frame); `dehnSet_dicto_heptahedron` (every DICTO heptahedron, of
any tetrahedron, in any position: D = 0). Negative control `uncut_tetra_control` (the canon's corner tetrahedron, uncut, is not
zero). Axioms standard. Goldberg (1978, class 7-XVI) for the halves of parallelepipeds.

Table A rows (exact, `results/heptahedra-rows.log`, `.json`): the 39 pieces of #126 (37 distinct pieces of the 5 Platonic, the 7
triangle-faced Catalan and the 11 non-snub Archimedean solids, with the regular piece and the oblate Penrose half), each rebuilt
from exact coordinates (each Archimedean solid checked: vertex count, equal edges, constant degree, Euler):

| pieces | L_T, L_A, L_B and every further angle |
|---|---|
| all 39 DICTO heptahedra (Platonic: T, O, I face pyramids, C and D face-centre splits; every face kind of the 11 non-snub Archimedean solids; the 7 triangle-faced Catalan face pyramids; regular piece; oblate Penrose half) | 0 |

Controls (all pass): piece + its point reflection in the centre is a parallelepiped (8 vertices, twice the volume) of exact Dehn
invariant zero, all 39; the uncut centre tetrahedra are nonzero for 38 of 39 (the cube's, whose angles are all rational multiples
of π, is zero); MUST FAIL: the same tetrahedra cut at a quarter instead of a third are nonzero for all 38 with nonzero uncut
tetrahedron. Most pieces have dihedral angles outside span{π, T, A, B}; the zero is certified edge by edge (every angle
related exactly to the piece's own new angles, the sum zero by its minimal polynomial), so it needs no independence claim.

## Leads (not done here)

- The tiling certificates of the units of #47 and #106 in Lean (see "What remains of gap hsum" and "Table B in Lean", open (a)–(c)).
- N1, N2 against T, A, B: an exact independence proof (open; obstacle above).

## Files

- `scripts/dehn_engine.py`: edges, exact lengths and certified angles of a convex polyhedron; the one-basis invariant.
- `scripts/dehn_table.py`: the pieces, the controls, the units of #47 and all 127 mixes of #106 (counted from the construction of
  `one_world.py`). Run: `python dehn_table.py` (sympy, mpmath, scipy; about two minutes on the compute host). FINAL ok.
- `scripts/extract_lib_corners.py` → `results/lib_corners.json`: exact corners of the library pieces.
- `scripts/heptahedra_rows.py` → `results/heptahedra-rows.log`, `.json`: the 39 heptahedra and their controls (host job, FINAL ok).
- `scripts/og_angles.py` → `results/og-angles.log`: N1, N2 against the Lean angles of Packets/OGDehn (FINAL ok).
- `lean/Bridges.lean` (= library `DehnTable/Bridges.lean`), `lean/Axioms.lean`.
- `lean/Periodic.lean`, `lean/Heptahedra.lean` (= library `DehnTable/Periodic.lean`, `DehnTable/Heptahedra.lean`),
  `lean/AxiomsPeriodic.lean`, `lean/ControlsMustFail.lean`.
- `lean/Kit47.lean`, `lean/Kit47Units.lean` (= library `DehnTable/Kit47.lean`, `DehnTable/Kit47Units.lean`), `lean/AxiomsKit47.lean`,
  `lean/ControlsMustFailKit47.lean`; logs `results/lean-axioms-kit47.log`, `results/lean-controls-must-fail-kit47.log`.
- `scripts/table_a_recheck.py` → `results/table-a-recheck.log`: the exact recheck of Table A against
  `results/dehn-table-published.json` (FINAL ok).

## Credits and sources

M. Dehn, Über den Rauminhalt, Math. Ann. 55 (1901). J.-P. Sydler (1965) for the converse (not used). P. Debrunner (1980) and J. C. Lagarias and D. Moews (1995, Discrete Comput. Geom. 13)
for the zero Dehn invariant of space-filling polytopes (background; the periodic case proved here in Lean). M. Goldberg (1978) for
the halves of parallelepipeds. Conway, Radin and Sadun
(1999) for the independence of angles with rational squared cosine. DICTO: the Dehn Canon (#113, PALOMAR-2026-11-20-000003), the
Cancelling Packets entry (PALOMAR-2026-11-26-000007), platonic-fill (PALOMAR-2026-11-26-000029), #22 (Karma), #42 (Dogstar
filling), #44 (face pyramids, Antonius, the edge count), #47 (the kit P, Q, Q′, A, S, X, Y; Admiral Caps), #106 (one world, the
skins); G. W. Hart for the Dogstar; Euclid XIII.17 for the roofs. DICTO: ideas, names, constructions and direction. Computation,
verification and drafting with Claude (Anthropic).
