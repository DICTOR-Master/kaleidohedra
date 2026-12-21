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
cut OG = −120 ⊗ A − 120 ⊗ N1 + 240(√15 − √3) ⊗ N2. Their independence from π, T, A, B is numerical only (PSLQ, 80 digits,
coefficients up to 10⁶). Library-frame pieces use the exact corners of the generated files of DICTO's Lean library (Packets,
FacePyr, PlatonicFill); the rest are built from exact coordinates in `scripts/dehn_table.py`. Full log: `results/dehn-table.log`,
machine-readable: `results/dehn-table.json`.

**Controls (24 exact, all pass):** cube, RD, truncated octahedron zero; octet 2T + O = 0; T = 6 ⊗ T, O = −12 ⊗ T, D = −30 ⊗ A;
the icosahedron agrees with the Dehn Canon's `dehnSet_ico_ab` (−120 A − 240 B at edge 4); T, O, D, I each equal to the sum of
their face pyramids; O = 2P; Euclid D = cube(φ) + 6 roofs; Y computed directly from its own edges = cube(φ) + roof; 6 Admiral
Caps (each two library half caps) = O_L − I; the #106 skins of T, O, CO (each D = solid + skin pieces); the Karma shell
D = I(1/φ) + 12 pentagonal pyramids + 30 AXE + 20 CLEO (also its volume); the sphere-unit skin D = I + 6 A + 8 caps; RD cell zero;
negative controls: D and I alone are not zero.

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
polynomials): Table A and Table B. **Not formalised:** the classical step that the tiles of one repeating unit of a periodic
tiling (or of a periodic slab with flat faces) have zero Dehn sum; it enters Lean as the hypothesis `hsum`. The Dehn route
covers periodic tilings and slab stacks; the local edge count of #44 (platonic-fill `platonic_mix`, Lean) covers every tiling,
periodic or not, so the necessity of a connector is now proved both ways; the Dehn route adds how much the bridges must carry.

## Leads (not done here)

- The DICTO Heptahedra (exact data in the library's `DictoHeptahedra`, but in combinatorial form) are not yet in the table.
- OG's two extra angles N1, N2: certify independence (or a relation) against π, T, A, B and the Packets entry's angles
  arccos(1/√6), arctan φ.
- Formalise the fundamental-domain step (hypothesis `hsum`) and the Dehn invariants of the roof and the Admiral Cap in Lean, to
  close Table B in Lean.

## Files

- `scripts/dehn_engine.py`: edges, exact lengths and certified angles of a convex polyhedron; the one-basis invariant.
- `scripts/dehn_table.py`: the pieces, the controls, the units of #47 and all 127 mixes of #106 (counted from the construction of
  `one_world.py`). Run: `python dehn_table.py` (sympy, mpmath, scipy; about two minutes on the compute host). FINAL ok.
- `scripts/extract_lib_corners.py` → `results/lib_corners.json`: exact corners of the library pieces.
- `lean/Bridges.lean` (= library `DehnTable/Bridges.lean`), `lean/Axioms.lean`.

## Credits and sources

M. Dehn, Über den Rauminhalt, Math. Ann. 55 (1901). J.-P. Sydler (1965) for the converse (not used). Conway, Radin and Sadun
(1999) for the independence of angles with rational squared cosine. DICTO: the Dehn Canon (#113, PALOMAR-2026-11-20-000003), the
Cancelling Packets entry (PALOMAR-2026-11-26-000007), platonic-fill (PALOMAR-2026-11-26-000029), #22 (Karma), #42 (Dogstar
filling), #44 (face pyramids, Antonius, the edge count), #47 (the kit P, Q, Q′, A, S, X, Y; Admiral Caps), #106 (one world, the
skins); G. W. Hart for the Dogstar; Euclid XIII.17 for the roofs. DICTO: ideas, names, constructions and direction. Computation,
verification and drafting with Claude (Anthropic).
