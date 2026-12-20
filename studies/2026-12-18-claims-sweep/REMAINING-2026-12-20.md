# Remaining corrected versions after the claims sweep (20 Dec 2026)

Sorted from batch*.txt, triage-*.txt, CORRECTIONS.md (to the end of "## 20 Dec: record 051 TI Star layer fills") and released-zenodo-2026-12-18.tsv. Read only; nothing was computed.

Done and skipped (20 papers): records 041 #66, 044 #69, 042 #67, 043 #68, 046 #71, 047 #72, 048 #73, 057 #47, 060 #99, 054 #96, 078 #77, 058 #97, 059 #98, 079 #89, 055 Golden Bodhi Pyrochlore, 024 A Fibonacci Spine, 049 #74, 051 #78, 031 #50, and 080 = #90 Golden on the Octahedron (Version 3 released 19 Dec, 10.5281/zenodo.25397107; it fixed both kind-A findings and put Theorem 2 in Lean). For a later #90 version only, CORRECTIONS 19 Dec notes two things: the field-witness sentence should say "two squared distances between corners in ratio φ²", and it can cite GoldenMinpoly.

Not counted here: records with no triage lines. These are the books 061/062/064, records 086–105 (read in batch6a/6b, never triaged) and 106+ (never read).

Rule used: a record is (a) only if every line is W and is already labelled honestly. Any X line, any W line that still needs changing, or any F/E/L claim that is not labelled makes it (b). Lean status: done = every F/L line of the record is proved in Lean (CORRECTIONS.md); near-done = one named item is left; partly; not started; not needed = wording or published data only.

Line codes in the sections: LEAN = proved, cite the module/theorem; X = plain error, the fix; WORDING = change the text as given; RELABEL = the claim stays, but the text must say exactly what supports it (the sweep's kind and support are quoted); KEEP = already labelled, no change. Locations are quoted from the triage line.

| record | paper | (a)/(b) | Lean status | fixes (short) |
|---|---|---|---|---|
| 003 | #38a Kepler–Poinsot–UP Cycle | (b) | partly: GoldenNumbers (Table 3 only); shells, volumes not started | relabel shell fills, volumes, star ratios as exact computation; cite GoldenNumbers for Table 3, Dehn4Words for CLEO/AXE |
| 004 | #24 The Bodhi Seed | (b) | partly: GoldenNumbers (`rt_gap`, `rt_gap_share`); kits, nests not started | exact gap form (Lean); drop "though these do not tile it"; relabel nests, kits, symmetry, 6° claim, minimality |
| 005 | #22 The Chain of Karma | (b) | partly: Grp11 (+ Dehn4Words, Dehn5Fuji, Dehn5Angles in the library); the two shells as dissections not done | X: φ²·AXE CAN be rebuilt once J2 is in the kit (Sydler) — restate abstract/§3; cite Grp11 volumes, counts, share; relabel shells, octet fill |
| 006 | #14 The DICTO-Star | (b) | partly: Group 3 angles (`dicto_star_closure`, `dicto_star_edges`; work copies, to merge into the library) | cite Lean for the 360° closure; J63 third angle is pentagon–pentagon 63.43°; relabel face/overlap claims; abstract as §4 ("studied, not claimed") |
| 007 | #13 The DICTO Dodeca-13 | (b) | partly: Group 3 angles (`axes_cos_le`, `axes_eps_attained`, `wedge_lt_eps`) | X §5: 10.81° → 37.38° (= ε), conclusion stands; relabel gap fill, volumes, lattice claims; uniqueness reason |
| 008 | #18 The DICTO Hexa | (b) | partly: Grp12 (Jewel volumes); Hexa items not done | 22.24° is the angle of wall EDGES off the nearest two-fold axis (walls contain one); cite Grp12 volumes; relabel Hexa claims |
| 009 | #34a The DICTO Hecatogdoecontahedron | (b) | near-done: Grp7 (all but the midsphere-touch line) + Cycle/Steps | cite Grp7; wording "no corner of O lies in the interior of H: 90 on H's faces, 12 outside"; relabel midsphere touch |
| 010 | #35a The DICTO Metaxyhexecontahedron | (b) | partly: Grp7 + Vol/Metaxy0, Cycle/Steps; dissections and polar step not done | X Table 1 edge lengths swapped; X midsphere line; cite Grp7, Metaxy0; relabel dissections, 0.812, polar step |
| 011 | #35b The DICTO Palintriacontahedron | (b) | partly: Grp7 + Vol/Palin0; k-family and turns not done | X edge lengths swapped; X midsphere line → 2 + 2√5/3; cite Grp7, Palin0; relabel k-family, nests |
| 012 | #17 Kagome Hulls | (b) | partly: Grp5 (lattice counts); §4 Dodeca-13 overlap claims not done | cite Grp5; 0.7656 → exact 3/4; rule "n corners ↔ n neighbours" an observation; relabel §4 overlap/lattice claims |
| 013 | #23 Spheres of Dharma | (b) | not started: — | relabel every dissection/fill claim (237 pieces, cage, frusta, halves, cubes, octahedra) as exact/float computation; "of the forms tried" |
| 014 | #25 DICTO Spheroid-13 RD | (b) | near-done: Grp5 (lattice claims); Voronoi face count not done; rest is numerical by nature | cite Grp5 for the 183/8 sublattices and short vectors; label SQP block, Voronoi, roundness, kit checks numerical; "roundest tile" = conjecture or drop |
| 015 | #26 DICTO ATOM-13×13 | (b) | partly: Grp5 (tilings, unimodular maps, Jewel 13); contact distances, closures not done | cite Grp5; say neighbour coordinates read off float geometry; seven blocks overlap-free = 20,000 samples; relabel distances, closures |
| 016 | #28 The DICTO Truncated-Icosahedral Hecatodihedron | (b) | near-done: Grp7 (+ St_h, Vol/H, PolarPairs/HO); Shield-apex identification not named | cite Grp7 for faces, distances, dihedrals, volume (189√5 − 365)/4; exact values replace app decimals |
| 017 | #27 Capturing the In-betweens | (b) | not started: — (existing library: St_h, Vol/H for stage 7) | relabel stage closures, counts, fused volumes as exact/float computation; cite St_h/Vol/H for stage 7; novelty "in the catalogues checked" |
| 018 | #19 AXE, CLEO and FUJI | (b) | partly: Dehn5Angles (library) + Grp11 (t1′, `fuji_no_dissection`) | X §5 as 005 (with J2 φ²·AXE can be cut); cite Dehn5Angles in place of "120 digits"; cite fuji_no_dissection; relabel shells, Hasu, Corona; FUJI "new" limited |
| 019 | #20 The FUJI Family | (b) | partly: Group 3 angles + Grp11; §5.3, §5.5, §5.7 glue not done | cite Group 3 non-tiling theorems and Grp11 Dehn/volume results; relabel dissections (sampling), wheels; "regular tetrahedron" a choice |
| 020 | #33 Double Vision | (b) | not started: — | relabel nests, scale window, cone cuts, Interlock sets, 23 kinds (float-cleaned corners) as exact/float computation |
| 021 | #32 Inverted Shells | (b) | partly: GoldenNumbers (φ⁹, tight ratio); shells and nests not done | cite GoldenNumbers for φ⁹ and the tight ratio; relabel shells, nests, stars, locks; "evenly" defined; "of the five non-chiral pairs" |
| 022 | #34 Progenitors | (b) | partly: Grp7 + GoldenNumbers (+ Cycle/Steps, PolarPairs, StepsKS, CycleDS) | cite Grp7/GoldenNumbers; "O and D cross" not proved — D′ lies inside O in the cycle frame: say which D, state sizes; 8,742 cycles = exact search |
| 023 | #29 Theaetetus | (b) | partly: Grp11 (+ Aristotle44); 185-piece star, rigidity, hollow, dissections not done | cite Grp11 exact coordinates/volumes; keep "sampled" for rigidity; relabel 185-piece star, 33-solid dissection, Kion, stories |
| 025 | #31a The DICTO OCD Stella | (b) | partly: Grp12 (+ CcOcdStella0); hull C, seed gauges, §3 crystals not done | X: copies do NOT meet face to face at the 8 joints (meet in a hexagon, turned 180°); cite Grp12 fill, faces, Th; relabel hull C, seed, §3 |
| 026 | #38 Universal PiTet | (b) | partly: Chains/Icosidodeca (library) + Grp7 ((ii), (iv)); shells (iii) and §5 stages not done | X abstract "every claim checked exactly" (except §7 float search); cite Lean for (i), (ii), (iv); relabel (iii), §5 stages |
| 027 | #40 The DICTO OG Family on Every Stacking | (b) | partly: Grp12 (+ CcOtt0, CcDbt0, Rec074 for OG); stacking maps, caps not done | cite Grp12 shares, Table 1, tips; DBT keeps only the (1,1,1) axis (note in Table 1); align Jewel symmetry "exact" with 028; relabel stacking maps, caps |
| 028 | #41 The DICTO Jewel | (b) | partly: Grp5 (lattices) + Grp12 (Jewel volumes, at cube edge 2); windows, symmetry, odd-cell dissection not done | cite Grp5 lattice counts (name the group: 2, 1, 9 pyritohedral, 6 full cube) and Grp12 volumes; symmetry "exact" in both 027 and 028; relabel the rest |
| 029 | #42 The DICTO Sunstar | (b) | partly: Grp12 (Dogstar) + Frustruus132; one-rhombus contact, 63 cells not done | cite Grp12 (roofs, stella, no-touch, volume); "at most one in six" unsupported: drop or relabel; relabel the rest |
| 030 | #49 The Polyhedral Stretching Theorem | (b) | partly: Grp12 (slide); general theorem, other solids not done | cite Grp12 for Fig. 4 angles and the void φ³ + ½; relabel face counts, general slide lemma, impossibility ("not found in the search") |
| 032 | #55 David and Goliath | (b) | not started: — (library: CubicPairings93 `volume_pair`) | "proved exactly here" → "checked by exact computation (exact_pairs.py)"; cite CubicPairings93 and own papers; relabel power-cell claims |
| 033 | #56 Sonsam and Lahdeli | (b) | not started: — (library: CcLahdeli0, CcDelilah0) | "Proof" = exact census: say so; relabel stops, counts, keyings; cite CcLahdeli0 |
| 034 | #54 One Turn Is a Gnomon | (b) | partly: Grp7 + Group 3 (`wallPole_angle`) + GoldenNumbers (tan² 72°); Table 4 dissections, Prop. 1–2 not done | cite Grp7 volumes (compare Table 2), ε, tan² 72°; Prop. 2(i) "checked at 60 digits", drop "exact"; relabel Table 4, windows |
| 035 | #58 From the Octet to Every Stacking (survey) | (b) | not needed: — (survey; wording only) | cite each "Precisely (#NN)"; label app play as such; Pauling limits: say exact radius-ratio identity or relabel |
| 036 | #60 DICTO Janus c/h Pyrochlore | (b) | not started: — | "Proof" = engine run (384/384): say so; "at 12 weights"; name the four stackings; give exact rationals for 0.346 etc.; restrict 2H claim |
| 037 | #61 The Swap Rule | (b) | not started: — | X Thm 2: "the bound ¼ is exact" unsupported → "fails at s = 1/5"; write domination arguments and the four range cases; "tested spacings, ≤ 6 layers" |
| 038 | #64 The Swap Rule in Crystals | (b) | not started: — | X abstract/§8/title: "every stacking" → "every stacking of up to six layers"; relabel per-family claims |
| 039 | #63 The White Queen 600-cell | (b) | not started: — | "a complete, proved atlas" → "a complete atlas, enumerated by exact computation"; "projected volumes add up exactly"; relabel counts |
| 040 | #65 The Red Queen 120-cell | (b) | partly: Rec040 (§2); §3 shadows, §5 spike, §6 atlas and polars not done | §2 "checked exactly (13/13)" → "proved in Lean (Rec040)"; layers by height along one cell axis; Main theorem "checked exactly (10 cases)"; relabel §6 |
| 045 | #70 Real Materials II | (b) | not needed: — (published data; wording only) | X abstract: "in silicon mainly through the farther term, in germanium through the nearest" |
| 050 | #85 Eccentric Pieces | (b) | not started: — | X Table 5: "volumes add up exactly" → "to 10⁻¹⁴" (float); Thm (d) bounds "numerically"; "in the 44 runs"; relabel run results |
| 052 | #44 Aristotle's Pyramid | (b) | done: Aristotle44 (library) + Grp51 | cite Aristotle44 and Grp51 (antiprism, octahedron = I + 6 roofs, densities "per cell") |
| 053 | #31 The DICTO Ogdoecontahedron | (b) | partly: Grp7 + Rec071 (symmetry) + Grp5 (five cubes); §5 networks, §6 searches not done | X one corner count (three- vs six-fold); X ball name → truncated icosahedron; cite Grp7/Rec071/Grp5; relabel networks, flips, quasicrystal claims |
| 056 | #37a The DICTO Ogdoecontahedron on the Gyrated Octet | (b) | partly: Grp51 (DBT, OTT); §2 joint hexagon, §3, §5, §6 packing, §7 density, §8 not done | X "the OG, a pyritohedral solid" → icosahedral (Rec071); cite Grp51 for DBT/OTT; relabel kits, packings, twins |
| 063 | #95 Pentagons for the Kites | (b) | partly: Rec063 (Thm 1, Thm 2, §4 offsets, Bull-horns third); kits, families, packing not done | cite Rec063 for Thm 1, exact volumes, Thm 2 (all n, integrality), offsets, one-third; "best found (299 local searches)"; "in this family (computed)" |
| 066 | #101 Held by Shape Alone | (b) | done: Rec066 (exact ℤ[φ] Farkas certificates) | cite Rec066 (exact certificates, not float LP); scope "21 interior caps and 3 icosahedra tested (outer ring not)"; first-order, one piece at a time |
| 071 | #39 The DICTO OG Family: Four Steps Up and Four Down | (b) | partly: Rec071 (+ CoreCyc Cc*0); T(P(S)) = S, KRE→PHE, PHE→TPP, Prop 1–2, shell tilings not done | cite Rec071 (hull = listed corners/faces, full Ih symmetry, face kinds, roundness); X Prop 1(a) Q6 ≠ 0 numerical; "does not cycle within four steps"; relabel T(P(S)), shells |
| 073 | #84 The Window Law | (b) | partly: Rec073 (§4 window-1/2 rows); window-3/4 shells, clusters of L, §5, §6 not done | §4 rows "proved for every stacking (Lean)"; X 41/38 primitive words; X "29 rows" count; X delete "except 2H"; strings "each counted once"; relabel window-3/4, §5, §6 |
| 074 | #37 The DICTO Ogdoecontahedron on the Octet Truss | (b) | partly: Rec074 (+ Rec063); kit fillings, genus, mirror parts not done | X chamber: 230 = 162 outer + 60 inner + 8 full RDs; cite Rec074 for volumes, keys, chirality, offsets, envelopes, tetartoid; fillings "verified by computer (exact/float)", not "proved"; keyed W (dropped) section |
| 075 | #86 The HexOct Family | (b) | partly: Rec075 (power-cell framework, λ = −1/8 for hcp/fcc); 3/8 brick, member B/D, 42-stacking cover not done | X 402 → 401 weights (Abstract, Thm (ii), §7, methods); 1/96 break points = exact rational check (brk96.py), write the derivation; λ = −1/8 "proved for hcp and fcc (Lean)"; "at the 16 weights searched" |
| 076 | #94 The Silent Golden Station | (b) | partly: Rec076 (Thms A–E, Prop 4, Q6 zeros); Prop 3 volumes, face census, Meyer step not formalised | X (E) "or" → "and" (two cuts, name each); X K8 sums 24×; X dodecahedron Q6 0.369; X T(t) zero 0.773; X Prop 3(a) "fitted"; write/cite proof of (E); cite Rec076 throughout |
| 077 | #100 The Dehn Test Picks the Lone Tilers | (b) | partly: Rec077 + RecZ (+ Dehn7CubeOct, Dehn7Gold); Thm 1.1 on [2,3], Thm 1.2 for μ > 4/3, Q-values, Thm 2.4 certificates not done | X Table 2.2 corners 7/10/10/12…; X B3 reason (26 faces > 14); X "11 beyond the uniform one + n = 8", 12 distinct vectors; mirror pair: exact overlap witness; cite Rec077; SAT results labelled |
| 081 | #79 Star Cores of DICTO's Solids | (b) | partly: Rec081 (periods of all 32 library shapes); no-core certificates, polar-spike fill, E items not done | X "octahedral" → "cube-type scale t²/3"; X 0.2–4 % → 0.07–4.4 %; X point 20 group names (11 + 7 + 1 = 19); cite Rec081 periods; hull fills exact (Python), not float64 |
| 082 | #75 HexOct: Two Tiles for Every Stacking | (b) | partly: Rec082 (binary counter, §5 reach, flat/interlock at −7/24 for every stacking); main theorem not attempted | main theorem "an exact computer-algebra proof"; cite Rec082 (Cor. (ii) and reach for every stacking; binary counter); sampled contact facts: "at the weights sampled", Rule 110 conditional |

## 003 #38a Kepler–Poinsot–UP Cycle  (b)

Lean: partly. GoldenNumbers (Table 3 only); shells, volumes not started.

1. §2 Table 2 caption: "each shell filled core→hull exactly, no overlap, remainder 0". RELABEL: say exactly what the support is. Triage [F]: M: DISS (six piece kinds, icosahedral orbits)
2. §2 Table 2: "exact volumes of the six piece kinds". RELABEL: say exactly what the support is (sweep: EXACT-COMPUTED; exact_kp.py, "All exact in ℚ(√5)"; labelled: no). Triage [F]: S: FAN per kind (checked here: 12 spires × (5/3 + 3√5/4) = (√5 − 1)·D(φ) as stated)
3. Abstract, Table 1: "small stellated dodecahedron = √5 × core; 12 spires = (√5 − 1)·D1 (great star 3×)". RELABEL: say exactly what the support is (sweep: EXACT-COMPUTED; exact_kp.py; labelled: no). Triage [F]: S: FAN of star pieces, then one ℤ[φ] identity
4. Abstract, Table 1: "spires φ² and φ × face radius; hull steps ×φ then ×φ²". RELABEL: say exactly what the support is (sweep: EXACT-COMPUTED; "All exact in ℚ(√5)"; no derivation shown; labelled: no). Triage [F]: S: squared ratios from explicit coordinates, ring identities in ℚ(√5)
5. §2, Table 3: "golden reciprocity: inward pyramids at 1/φ², 1/φ; (h/r)² = φ⁻⁴, φ⁻²; products exactly 1". LEAN: cite GoldenNumbers `reciprocal_pairs`, `phi_inv_*` (φ^±4, φ^±2 as a + b√5, products 1). The pyramid heights themselves: say exact computation (exact_reciprocal.py).
6. Abstract, §2: "first-shell pieces are CLEO, cap and AXE". Cite DehnCanon/Dehn4Words `cleo_isTetraData`, `axe_isTetraData` for CLEO and AXE; say that matching this paper's pieces to them, and the cap, rest on exact computation.
7. §3: "perspective corrections ×0.94, ×1.03; 2.9×, 2.1× squatter". KEEP: already labelled in the paper (pinhole-model numerics, already marked float; keep the label).

## 004 #24 The Bodhi Seed  (b)

Lean: partly. GoldenNumbers (`rt_gap`, `rt_gap_share`); kits, nests not started.

1. §1, Abstract: "of 5 forms × 3 axis families only I and RT close at golden sizes". RELABEL: "found by program search (scripts/seeding.py)"; state the arithmetic.
2. §2, Abstract: "RT(φ²) holds 12 RT(1) + RT(1/φ) touching, no overlap". RELABEL: say exactly what the support is (sweep: OBSERVED+FLOAT; hand build in Polyhedraverse; export matches "to six decimals"; labelled: no). Triage [F]: S: ZP insideB for 13 copies, shared face planes as separating planes
3. §2: "each copy touches five others face to face, 30 contacts; centre spacing = 2 × inradius". RELABEL: say exactly what the support is (sweep: FLOAT; decimal values; exported build; labelled: no). Triage [F]: S: exact centres; squared spacing identity (12·5/2 = 30 checked)
4. §2, Abstract: "volumes 220.907161, 147.728810, 2.906170; gap 31.8%". LEAN: cite GoldenNumbers `rt_gap`, `rt_gap_share`: gap (3√5 − 1)·RT(1), share 31√5 − 69 ≈ 31.8%; give these exact forms next to the decimals (the volume ratio is φ⁶; the paper's decimals are right).
5. §3, Abstract: "the twelve enclose exactly a rhombic hexecontahedron RH(1)". RELABEL: say exactly what the support is (sweep: OBSERVED; asserted; no stated support; labelled: no). Triage [F]: S: ZP plane matching: RH's 60 face planes are outer face planes of the twelve
6. §3: "inner pocket = 60 Vajras; union not convex, so no three-fold inner piece". RELABEL: say exactly what the support is (sweep: OBSERVED; asserted; labelled: no). Triage [F]: S: exact non-convexity witness (two points of the union, midpoint outside)
7. Abstract: "gap = 80 prolate + 20 oblate rhombohedra by volume, "though these do not tile it"". WORDING: the volume identity is exact computation (say so); drop "though these do not tile it" (no support).
8. §5, Abstract: "both kits fill the gap exactly, no overlapping pairs (float separating axes, sampling)". RELABEL: say exactly what the support is (sweep: FLOAT; separating axes; volume equal to the gap to 6×10⁻¹⁴; 236,269 and 235,529 random points; labelled: no). Triage [F]: M: DISS with icosahedral orbits
9. §5, Abstract: "copies of a type congruent; each kit invariant under the 120 symmetries". RELABEL: say exactly what the support is (sweep: UNCLEAR; listed checks; arithmetic not stated; labelled: no). Triage [F]: S: GRAM + the 120 matrices in ℤ[φ] permuting the piece list (decide)
10. Abstract, §4 table: "every corner exact; every dihedral a multiple of 6°". RELABEL: say exactly what the support is (sweep: OBSERVED; asserted; labelled: no). Triage [F]: M: Packets/Exact.lean edge data from ℤ[φ] codes; match each dihedral cosine to cos(k·6°) by its minimal polynomial
11. §4 table: "piece volumes (Vajra φ²O/6, Crown Jewel (7φ − 3)O/2, Diadem O/3, B2 (3 + 5φ)O/6, B3 O/(3φ)) and face/corner counts". RELABEL: say exactly what the support is (sweep: OBSERVED; stated with decimals; no derivation; labelled: no). Triage [F]: S: FAN per piece
12. §4: "three types minimal; at least two since the gap has two pockets". WORDING: minimality is an exact-cover search (say so and state the arithmetic); write the one-line two-pocket argument for "at least two".
13. §2, Abstract: "hand build matches export "to six decimals"". WORDING: say: built by hand, coordinates agree to 6 decimals; the exact statement is the line above (RT(φ²) holds 13)

## 005 #22 The Chain of Karma  (b)

Lean: partly. Grp11 (+ Dehn4Words, Dehn5Fuji, Dehn5Angles in the library); the two shells as dissections not done.

1. §1, Abstract "We show": "D(1) = I(1/φ) + 12 J2 + 30 AXE + 20 CLEO and I(φ²) = D(1) + 12 J11 + 30 AXE + 20 FUJI exactly". RELABEL: "checked by exact computation" (the shells are not yet dissection-certified); AXE, CLEO, FUJI corners are exact in Dehn4Words/Dehn5Fuji.
2. Abstract, §4: "piece shapes: AXE edges; FUJI height 1/√3, cube corner at apex; base angles α and δ". Cite Dehn5Fuji `fuji_dist_one`, `fuji_dist_gold`, `apex_form` (edges); FUJI apex proved in Grp11. Height 1/√3 and the cube corner: relabel as exact computation.
3. Abstract, §3: "every dihedral of the kit is an integer combination of α and δ mod 180° (PSLQ)". Cite Dehn5Angles `word_angle_relation`, `word_angle_sum`, `wordBeta_eq_gamma_add_eps` for AXE, CLEO, FUJI (paper's α, δ = canon γ, ε). J2, J11, I, D dihedrals: relabel as PSLQ (numerical).
4. Abstract, §3: "φ²·AXE, φ²·FUJI, φ²·CLEO not rebuildable from the edge-1 kit (Dehn)". X (CORRECTIONS 20 Dec, Grp11): "φ²·AXE cannot be rebuilt from the edge-1 kit" is false once J2 is in the kit: φ²·AXE has the Dehn invariant (`phi2_axe_eq_kitWord`) and volume (`volume_phi2_axe_kit`; J2 volume (5 + √5)/24 classical) of 5 AXE + 3 CLEO + FUJI + 2 J2, so by Sydler it is scissors congruent to that kit. True and proved: no cut into the seed's own pieces (icosahedra, AXE, CLEO, FUJI) for φ²·AXE, φ²·CLEO, φ²·FUJI (`phi2_no_dissection`); φ²·CLEO and φ²·FUJI match no whole-number kit with J2, J11 (`phi2_cleo_no_nat_kit`, `phi2_fuji_no_nat_kit`). Restate the abstract and §3 that way.
5. §3: "φ²·AXE has the volume of 9 AXE + 2 FUJI + 2 CLEO". LEAN (Grp11): vol φ²·AXE = 9 AXE + 2 FUJI + 2 CLEO; cite.
6. §2, Abstract: "chain steps 1-3 built (113, 1,569, 20,497 pieces), volume φ⁶ⁿ I(1) to 3·10⁻⁹". LEAN (Grp11): chain counts 13ⁿ, 3 : 1 : 1, totals 113, 1569, 20497, gaps 100(13ⁿ − 1)/12; cite. The volume line "to 3·10⁻⁹" stays a float check of the built chain, or goes once the shells are proved.
7. §4: "FUJI = cube corner + three CLEO-volume pieces; also 12 right-angled pieces sloping at 41.81° and 37.38°". RELABEL the dissection as exact computation; give the slopes exactly: γ = arccos(√5/3) and ε (Dehn5Angles).
8. §6: "halves exchangeable at every scale". WORDING: rests on 013 (Spheres of Dharma); cite it; becomes F with 013's half-split line
9. §7: "small icosahedron = 600-cell's first shell; 13 centres = centre vertex + 12 neighbours × φ²". RELABEL: say exactly what the support is (sweep: EXACT-COMPUTED; cell600_match.py; labelled: partly ("we do not claim the Lotus seed is a projection")). Triage [F]: S: finite point-set equality in ℚ(√5) (600-cell corners as in DehnHadwiger/DH11Cell600Defs.lean)
10. §7: "fullerene chain surface 60 triangles + 20 truncated triangles, "face pattern of C60"; not Goldberg". RELABEL: say exactly what the support is (sweep: UNCLEAR; fullerene_surface.py; arithmetic not stated; labelled: no). Triage [F/W]: counts F (S, FAN); say which pattern of C60 is meant (C60 has 12 pentagons, 20 hexagons): W
11. §8: "roofed icosahedra in octet octahedra + capped icosahedra in tetrahedra fill space exactly". RELABEL: say exactly what the support is (sweep: OBSERVED; asserted; no support; labelled: no). Triage [F]: M: DISS of one octahedron and one tetrahedron in ℤ[φ]; the octet tiling itself is classical
12. Point to check (§9 "Proved: the shells, the exact fits and the counts"): "no written proof in the paper". WORDING: §9 "Proved": cite Grp11 / Dehn library for what is proved; "checked by exact computation" for the shells and fits.
13. (from CORRECTIONS.md) Share of the gap: proved 70 − 31√5 (Grp11): give it exactly where the paper gives the decimal.

## 006 #14 The DICTO-Star  (b)

Lean: partly. Group 3 angles (`dicto_star_closure`, `dicto_star_edges`; work copies, to merge into the library).

1. Abstract, §2: "at each of 60 edges the three dihedrals sum to exactly 360°". LEAN (Group 3): cite `dicto_star_closure` (ID π − ε, D π − α, J63 π − β; sum 2π). Wording: J63's third angle kind is pentagon–pentagon 63.43°, not a second pentagon–triangle angle.
2. Abstract, §2: "D's face is exactly a J63 pentagon; every corner closed; 33 pieces meet only in whole faces". Partly LEAN: `dicto_star_edges` (which face kinds meet at each edge). "Exactly a J63 pentagon", corner closure and whole-face contacts: relabel as exact computation (krp-core; state the arithmetic).
3. Abstract, §6: "33 pieces do not overlap; whole icosahedra do". RELABEL: say exactly what the support is (sweep: UNCLEAR; separating-axes check; arithmetic not stated; labelled: no). Triage [F]: S: separating planes per orbit pair; overlap witness = one exact interior point of both
4. Abstract, §3: "J63 = icosahedron minus exactly the three overlapping pyramids". RELABEL: say exactly what the support is (sweep: OBSERVED; asserted, plus the overlap check; labelled: no). Triage [F]: S: ZP: J63 face solid = icosahedron ∩ three half-spaces
5. §1, §4: "search showed it is forced: an ID edge closes only with D and J63". RELABEL: say exactly what the support is (sweep: UNCLEAR; Kaleidohedra search; no detail; labelled: §4 yes ("Studied, not claimed"); §1 no). Triage [F/W]: F, M: finite angle enumeration over regular-faced solids' exact dihedral cosines; now W in §1: "a computer search found" (as §4 already says)
6. Abstract, §4: "does not continue into a space-filling; 26% labyrinth; centres 4.97980 apart; no lattice of stars". WORDING: studied, not claimed (§4 says so): make the abstract say the same
7. §4: "245-piece shell gaps 0.0067-0.263, 76.2% of hull". WORDING: numerical report; label float
8. Point to check (krp-core scripts, exact or float unstated): "360° closure, no overlap rest on krp-core". WORDING: state the arithmetic; the closure is F, S (line 1), the no-overlap F, S (line 3)

## 007 #13 The DICTO Dodeca-13  (b)

Lean: partly. Group 3 angles (`axes_cos_le`, `axes_eps_attained`, `wedge_lt_eps`).

1. Abstract: "the 13-dodecahedron cluster is unique (outer = mirror image of centre)". WORDING: write the one-line reason (face-to-face across each face fixes the copy); "unique" needs that rule stated
2. Abstract: "12 outer never overlap; touch only along the centre's 30 edges". RELABEL: say exactly what the support is (sweep: UNCLEAR; separating-axes checks; arithmetic not stated; labelled: no). Triage [F]: S: ZP separating planes for neighbouring outer pairs (one orbit)
3. Abstract, §2: "gaps filled exactly by 30 wedges + 20 needles; one closed solid, no inner gap". RELABEL: say exactly what the support is (sweep: UNCLEAR; checks: "every gap face accounted for", no overlap; no written proof; labelled: no). Triage [F]: M: DISS
4. Abstract, §2: "wedge φ³/20, needle (45 − 19√5)/600; outside 72 pentagons, 60 trapezoids, 20 triangles". RELABEL: say exactly what the support is (sweep: EXACT-COMPUTED; checks: "exact volumes", "the 72 pentagons"; labelled: no). Triage [F]: S volumes (FAN); M for the outer face count of the non-convex union
5. §3, Abstract: "finned units lift straight out". RELABEL: say exactly what the support is (sweep: UNCLEAR; the splitting is argued from the mirror and three-fold symmetry; the lifting is only asserted; labelled: no). Triage [F]: S: for each unit a direction d with every contact normal n·d ≥ 0 (exact signs)
6. §4 Hull: "hull TI topology; hexagon edges 1 and √((27 + 7√5)/10); volume 142.955; 74.19%". RELABEL: say exactly what the support is (sweep: EXACT-COMPUTED/FLOAT; data files; decimals; labelled: no). Triage [F]: S: FAN on the hull; give the exact volume in place of 142.955
7. Abstract, §4: "densest translation packing bcc, density 0.7154 (54,406 lattices)". RELABEL: say exactly what the support is (sweep: FLOAT; search of 54,406 lattices "checked independently"; labelled: no). Triage [E/W]: rigorous lattice optimisation is E; now W: "best of 54,406 lattices tried"
8. §4: "cluster + grown fins fills space by bcc translations; fins exact". RELABEL: say exactly what the support is (sweep: OBSERVED; asserted; labelled: no). Triage [F]: M: lattice tiling certificate (cell volume = lattice determinant, finitely many neighbour separations), as GET/Tiling.lean does for its parallelohedron
9. §4: "outer dodecahedron turns 36° and moves 0.262866". RELABEL: say exactly what the support is (sweep: FLOAT; decimal; labelled: no). Triage [F]: S: exact shift in ℚ(√5) in place of the decimal
10. §4: "at most 3 corner-sharing neighbours, no lattice; only face-to-face repeat a column". RELABEL: say exactly what the support is (sweep: OBSERVED; cites Kaleidohedra finding #17 only; labelled: no). Triage [F]: M: finite overlap matrix over the 12 axes, max clique and lattice triples by decide (same data as 012 lines 9-11); now W: cite as computer finding
11. §4: "second shell ≤ 68%, saturates at 162 per cell (67.35%)". KEEP: already labelled in the paper (marked "studied, not claimed": keep).
12. §5: "Mosseri-Sadoc tile planes meet at ≥ 10.81°, so the 10.3048° wedge cannot be built". X (CORRECTIONS 19 Dec): planes normal to the five- and three-fold axes meet at 37.38° (= ε) at the least, not 10.81° (`axes_cos_le`, `axes_eps_attained`); the conclusion stands: the 10.3048° wedge (cos 11/(5√5)) is narrower (`wedge_lt_eps`). Fix the number and cite.
13. Point to check (as 006): "exact gap filling rests on krp-core". WORDING: state the arithmetic; F, M via DISS (line 3)

## 008 #18 The DICTO Hexa  (b)

Lean: partly. Grp12 (Jewel volumes); Hexa items not done.

1. §1: "Jewel = cube + 2/3 of each roof, volume exactly 12; 12 windows, 48 triangles". LEAN (Grp12): Jewel volume 12 (cube edge 2), roof (1 + √5)/3, D ∩ stella (√5 − 1)/3, carved roof 2/3; cite. 12 windows, 48 triangles: relabel as exact computation (jewel_exact.py).
2. Abstract, §1: "Jewels and stellas fill space 3:1". RELABEL: say exactly what the support is (sweep: OBSERVED; cites DICTO's own earlier record only; labelled: no). Triage [W→F]: cite 028 §2; F, M there (DISS of the odd cell)
3. Abstract, §2: "eight Jewels form a cube of edge 4 with 24 roofs, volume 80, overlap 16". RELABEL: say exactly what the support is (sweep: EXACT-COMPUTED; checks-hexa.txt exact volumes; labelled: no). Triage [F]: S: FAN volumes; overlap by inclusion-exclusion of exact pieces
4. Abstract, §2: "no shear makes eight Jewels meet face to face as a cube". WORDING: only a sketch; state precisely (which maps), then F, M
5. Abstract, §3: "Hexas mate only window to window". RELABEL: say exactly what the support is (sweep: UNCLEAR; design-study mating scan; arithmetic not stated; labelled: no). Triage [E]: exact re-run of the mating scan; define "mate" first
6. Abstract, §3: "gap at FCC spacing 4 is one solid, the Hexa-Key (48); Hexas + Hexa-Keys fill space 5:3". RELABEL: say exactly what the support is (sweep: OBSERVED/EXACT-COMPUTED; volume 48 checked exactly; the space-filling has no stated check; labelled: no). Triage [F]: M: lattice tiling certificate (as 007 bcc line); volume 48 already exact
7. §4: "splits A, B without overlap; trimmed Jewel 8; face to face". RELABEL: say exactly what the support is (sweep: EXACT-COMPUTED; checks ("every parts view adding up"); labelled: no). Triage [F]: S: small DISS
8. §5: "rhombohedral cluster 36 windows, Key sealed, volume 688; diamond cluster 556". RELABEL: say exactly what the support is (sweep: EXACT-COMPUTED; checks exact volumes; labelled: no). Triage [F]: S: FAN volumes, window count by decide
9. §5: "every Jewel in exactly two Hexas impossible; diamond network with stellas fills (sampling)". RELABEL: say exactly what the support is (sweep: FLOAT; design study, "overlap by sampling"; labelled: no). Triage [E]: exact overlap recheck of the design study
10. §5: "nothing turns; only a hanging piece turns (180°, one flip)". RELABEL: say exactly what the support is (sweep: UNCLEAR; design-study turning table; labelled: no). Triage [E]: exact re-run of the turning table
11. §6: "Jewel walls 22.24° off every icosahedral two-fold axis". X (CORRECTIONS 20 Dec, Grp12): 22.24° (cos = φ²/(2√2)) is the angle of the 48 wall EDGES off the nearest two-fold axis; the wall planes contain a two-fold axis, so "walls 22.24° off every axis" is wrong. Restate and give the exact cosine.

## 009 #34a The DICTO Hecatogdoecontahedron  (b)

Lean: near-done. Grp7 (all but the midsphere-touch line) + Cycle/Steps.

1. §1: "O's 90 corners = TI's 90 edge midpoints; no corner of H inside O or of O inside H". LEAN (Grp7): 90 corners = TI edge midpoints; cite. WORDING (CORRECTIONS): "no corner of O lies in the interior of H: 90 on H's faces, 12 outside".
2. Abstract, Table 1: "182 faces/182 corners; core H∩O = rTI (90 corners on midsphere); hull = rhombic enneacontahedron". LEAN (Grp7): O polar of H, face kinds and counts, core rTI, hull jtI; with DictoNesting/Vol/H.lean, Vol/O.lean; cite.
3. §1: "TI's midsphere touches H's 90 rhombi and triangles". RELABEL: say exactly what the support is (sweep: UNCLEAR; asserted; presumably from the parent paper's computation; labelled: no). Triage [F]: S: ZP touch (plane distance = midradius, touch point inside the face)
4. §2: "rTI and jtI are stations of the golden cycle". LEAN (already in the library): cite DictoNesting/Cycle/Steps.lean `rti_subset_ti`, `ti_subset_h`, `h_subset_jti`, `jti_subset_rt` (`theorem h_subset_jti : cornerSolid hP ⊆ cornerSolid jtiP`); cite it

## 010 #35a The DICTO Metaxyhexecontahedron  (b)

Lean: partly. Grp7 + Vol/Metaxy0, Cycle/Steps; dissections and polar step not done.

1. Abstract, §1 Table 1: "32 corners, 90 edges, 60 congruent isosceles triangles; radii; insphere; no midsphere; volume 410/27 + 550√5/81". LEAN (Grp7): radii, 90 edges, 60 congruent faces, insphere, no midsphere; volume Vol/Metaxy0 `volume_unit`; cite. X: Table 1 edge lengths swapped: five-to-three edges (60) squared 14/9 + 2√5/27, three-to-three (30) 94/81 + 14√5/27. X: midsphere line "2 + 20√5/27" wrong: edge-line distances² are 577/327 + 86√5/109 and 161/81 + 8√5/9 (which edge kind each belongs to: numerical only, say so).
2. §2: "no convex icosahedral solid touches both neighbours". KEEP: already labelled in the paper (float table, marked: keep).
3. §2: "RT reaches only 0.812 of the way". RELABEL: say exactly what the support is (sweep: FLOAT; decimal; labelled: no). Triage [F/W]: exact ratio from ZP (S), or label float
4. Abstract, §2: "12 five-fold corners are RT's; 20 three-fold corners on face centres of I·φ³". Cite Cycle/Steps `rt_m_contacts`, `m_ip3_contacts`; "are M's corners" and "face centres": relabel as exact computation.
5. Abstract, §2: "RT→M = 30 pieces of one kind; M→I·φ³ = 60 of one kind; M takes 0.356". Partly LEAN (Grp7): ico/dodeca edge 9/φ⁴, M share (12959 − 2753√5)/19118 ≈ 0.356; cite. The 30- and 60-piece shells: relabel as exact computation.
6. §2: "polar closes the matching step of the polar-reversed cycle". RELABEL: say exactly what the support is (sweep: OBSERVED; metaxy_dual.py named; no result shown; labelled: no). Triage [F]: S: polar_eq for M as in DictoNesting/PolarPairs/HO.lean, plus ZP nesting
7. §3: "9/φ⁴ is the exact gain of the tightest progenitor cycle". WORDING: cite 022 §2; 9/φ⁴ = (63 − 27√5)/2 = (3/φ²)², no power of φ, is in GoldenNumbers; the least scales are in Grp7.

## 011 #35b The DICTO Palintriacontahedron  (b)

Lean: partly. Grp7 + Vol/Palin0; k-family and turns not done.

1. Abstract, §1 Table 1: "32 corners, 60 triangles each half an RD rhombus (cos² 1/9, 1/3, 1/3); 90 edges". LEAN: Vol/Palin0 fan (60 faces, 32 corners); Grp7 face angles cos² 1/9, 1/3, 1/3; cite. X: edge lengths swapped: five-to-three (60) squared 5/3, three-to-three (30) 20/9.
2. §1: "hull of I and k·D has edge ratio φ/k; X at k = φ√5/3, ratio 3/√5". RELABEL: say exactly what the support is (sweep: EXACT-COMPUTED; stated, no derivation; exact script; labelled: no). Triage [F]: S for X; M for the statement in k (parametric)
3. Table 1: "squared edges 20/9, 5/3; radii; insphere 7/4 + 3√5/4; no midsphere; volume 50/3 + 50√5/9". LEAN: Vol/Palin0 `volume_unit` (50/3 + 50√5/9); Grp7 insphere 7/4 + 3√5/4, no midsphere, edge ratio² 9/5; cite. X: midsphere line "25/12 + 2√5/3" should be 2 + 2√5/3 (35/18 + 5√5/6 is correct).
4. Abstract, §2: "RT's 32 axes with the reciprocal radius ratio (RT turned inside out)". RELABEL: say exactly what the support is. Triage [F]: S: show the radius identity
5. §2: "X lies inside the next turn's D′". RELABEL: say exactly what the support is (sweep: FLOAT; float observation; labelled: yes ("float observations")). Triage [F]: S: ZP insideB
6. §2: "99.46% of X inside the next Cleo star (20,000 samples)". KEEP: already labelled in the paper (exact volume of X ∩ Cleo star (non-convex) is E; now marked float: keep).
7. §2: "icosahedron's first stellation tips at 3/√5 × face distance". RELABEL: say exactly what the support is. Triage [F]: S: ring identity

## 012 #17 Kagome Hulls  (b)

Lean: partly. Grp5 (lattice counts); §4 Dodeca-13 overlap claims not done.

1. §1: "Jewel volume 12, 12 windows, 48 triangles". WORDING: cite 028 (the Jewel volume 12 is now in Lean, Grp12).
2. §1: "Jewels on even cells + stellas on odd cells fill space 3:1". RELABEL: say exactly what the support is (sweep: OBSERVED; asserted; no proof here; labelled: no). Triage [W→F]: cite 028 §2 (F, M there)
3. Abstract, §2: "any two clusters share ≤ 1 piece; each shared piece in exactly two clusters". LEAN (Grp5): multiplicities ≤ 2, shares ≤ 1 cell; cite.
4. Table, §2: "rhombohedral hull a perfect Kagome net; ¼ of odd cells sealed; 8⅓ Jewels". LEAN (Grp5): rhombo8 perfect double cover, rd33 covers, exact histograms (octa6 3/4 and 1/4); cite. WORDING: 0.7656 is a finite-window measure, the exact share is 3/4; "8⅓ Jewels" rests on volumes not proved here.
5. Table, §2: "piece counts, anchor lattices, neighbour numbers 8, 12, 12, 8, 14, 6". LEAN (Grp5): neighbour counts 6, 8, 12, 12, 8, 14; cite.
6. Abstract, §3: "rule: n hull corners ↔ n neighbours". WORDING: "n hull corners ↔ n neighbours" is an observation in six cases.
7. §4: "Dodeca-13 clusters sharing one outer dodecahedron meet only across opposite faces, shift 4 × inradius". RELABEL: say exactly what the support is (sweep: OBSERVED; asserted; figures; labelled: no). Triage [F]: S: finite exact case split (12 choices)
8. §4: "adjacent five-fold axes (63.43°) always overlap; 116.57° never". RELABEL: say exactly what the support is (sweep: OBSERVED; asserted; figures 8–9; labelled: no). Triage [F]: S: ZP overlap witness and separating plane
9. Abstract, §4: "at most 3 corner-sharing neighbours (20 such sets)". RELABEL: say exactly what the support is (sweep: OBSERVED; asserted; labelled: no). Triage [F]: M: exact pairwise overlap matrix, max clique by decide
10. Abstract, §4: "no lattice: every lattice of three five-fold shifts overlaps; only the chain repeats". RELABEL: say exactly what the support is (sweep: OBSERVED; asserted; no proof or method given; labelled: no). Triage [F]: M: finite list of shift triples, overlap witness each
11. §4: "face to face only a column of mirror images (spacing 6 × inradius)". RELABEL: say exactly what the support is (sweep: OBSERVED; asserted; labelled: no). Triage [F]: M: same method
12. §4: "densest stacking bcc 0.71537; gap one connected labyrinth". RELABEL: say exactly what the support is (sweep: FLOAT; decimal value; no method given; labelled: no). Triage [E/W]: as 007: W now ("best found")

## 013 #23 Spheres of Dharma  (b)

Lean: not started. —.

1. Abstract, Checks: "237 pieces pairwise free of overlap, inside I(φ²), volume to 1e-12". RELABEL: say exactly what the support is (sweep: FLOAT; separating-axis test, sod_overlap.py; labelled: partly ("checked", not proved)). Triage [F]: M: DISS with icosahedral orbits (few kinds)
2. §2: "TI(1/φ) holds D with corners on hexagon centres; gap = 12 twisted pentagonal frusta + 30 t1". RELABEL: say exactly what the support is (sweep: FLOAT; six-decimal volumes (5.388544 …); labelled: no). Triage [F]: M: ZP touch + DISS
3. §3: "cage + 12 + 20 caps + 60 wedges fill RT exactly (6-decimal sum)". RELABEL: say exactly what the support is (sweep: FLOAT; six-decimal volume sum; labelled: no). Triage [F]: M: DISS
4. §4: "30 edge + 20 face pieces close RT → I φ²; 12 pyramids + 20 frusta fill inside ID". RELABEL: say exactly what the support is (sweep: FLOAT; six-decimal volumes; labelled: no). Triage [F]: M: DISS
5. Abstract, Checks: "RT edge exactly ½√(45 − 18√5)". RELABEL: say exactly what the support is. Triage [F]: S: squared edge in ℚ(√5)
6. §5: "each half fills its side exactly (volumes only), so the four combinations are exact". RELABEL: say exactly what the support is (sweep: FLOAT; volume equality only; labelled: partly ("volumes checked")). Triage [F]: M: half-space split per structure (every piece insideB one closed half) + DISS
7. Abstract, §5: "only the Lotus seed branches; the Dharma grows concentrically". WORDING: descriptive; say so
8. §6: "the five inscribed cubes have all 60 edges in the seams". RELABEL: say exactly what the support is (sweep: OBSERVED; asserted; labelled: no). Triage [F]: S: each cube edge in a face plane shared by two pieces (exact incidence)
9. §6: "five octahedra hold the icosahedron, each corner on an edge of every octahedron". RELABEL: say exactly what the support is (sweep: OBSERVED; asserted; position credited to Pacioli; labelled: no). Triage [F]: S: exact incidence (Pacioli's position, credited)
10. §6: "octahedral variant ("suggesting")". KEEP: already labelled in the paper (already hedged).
11. Abstract: "RT is the only other form found to branch". WORDING: say "of the forms tried" and list them

## 014 #25 DICTO Spheroid-13 RD  (b)

Lean: near-done. Grp5 (lattice claims); Voronoi face count not done; rest is numerical by nature.

1. Abstract, §1, §7: "of 183 index-13 sublattices exactly 8 work; turns of one arrangement; no handed forms". LEAN (Grp5): 183 index-13 sublattices, 8 tile, the 24 rotations act transitively, point group order 6, lattice = kernel of x + 3y + 9z mod 13; cite.
2. §1: "shortest vectors 6 of √10, 2 of √12, 6 of √14; point group order 6". LEAN (Grp5): paper basis covolume 26, short vectors 6/2/6 at 10/12/14, point group order 6; cite.
3. Abstract, §2 table: "minimum-surface block values (SQP, five starts)". WORDING: numerical optimum: "the roundest block found"
4. Abstract, §3: "block has the order-6 symmetry, so three piece shapes". WORDING: numerical output; say "the optimiser returned"
5. Abstract, §2: "Voronoi cell is the roundest convex tile with these translations". WORDING: no support: call it a conjecture or drop
6. §2: "Voronoi cell 14 faces; surface 46.7464; roundness 0.748". RELABEL: say exactly what the support is (sweep: FLOAT; numerical; labelled: no). Triage [F/W]: 14 faces F, S (integer Gram); surface and roundness are decimals: W
7. §3 table: "piece volumes, surfaces, edge and dihedral ranges". WORDING: numerical design data: label it
8. Abstract, §5, §7: "each block meets 14 others across 84 faces (54/12/18); centres never meet; one network". WORDING: checked on the numerical block: say so (F only if the block is made exact)
9. §2, §7: "faces flat to 10⁻¹³". WORDING: design condition met numerically
10. Abstract, §4: "free centre gains ≤ 0.01; centre not a Fedorov parallelohedron; corners within 1% of a sphere". WORDING: numerical; label
11. §7: "every kit placement to 10⁻⁴; every kit builds". WORDING: app check; label

## 015 #26 DICTO ATOM-13×13  (b)

Lean: partly. Grp5 (tilings, unimodular maps, Jewel 13); contact distances, closures not done.

1. §1 table: "contact types and distances (1.5388, 2.2270, 2.2882 …)". RELABEL: say exactly what the support is (sweep: OBSERVED; asserted; decimals; labelled: no). Triage [F/W]: exact distances in ℚ(√5) or ℚ(√2): F, S; else label decimals
2. §1: "30 contacts follow the icosahedron's edges; 24 follow the cuboctahedron's". RELABEL: say exactly what the support is (sweep: OBSERVED; asserted; labelled: no). Triage [F]: S: contact graph equality, decide
3. §1: "TO 13 "4 + 5 + 4", two open windows". WORDING: figure description
4. Abstract, §5: "24 kits checked piece by piece, buildable (10⁻⁴, flatness 1.5·10⁻⁵ to 10⁻¹³)". WORDING: app check: say so
5. Abstract, §2: "Icosa-13 and Bodhi seed close exactly into a φ²-larger copy". RELABEL: say exactly what the support is (sweep: FLOAT; hull ratio "exactly 1"; Bodhi from five-place coordinates (220.9069 vs 220.9070); labelled: partly (notes the five-place digits)). Triage [F]: S: ZP; for Bodhi use 004's exact RT(φ²) line instead of five-place data
6. §2 table: "kit volumes and hull ratios (0.742 …)". RELABEL: say exactly what the support is (sweep: FLOAT; numerical; labelled: no). Triage [W/F]: golden ones exact by FAN (S); others label numerical
7. Abstract, §3, §5: "every periodic block fills by translation: 13 points distinct modulo 8 of 183 sublattices". LEAN (Grp5): 8 index-13 tilings for each block; cite.
8. §3, §5: "seven blocks free of overlap (20,000 samples)". WORDING: "seven blocks overlap-free (20,000 samples)" is empirical: say so.
9. Abstract, §3: "the seven periodic thirteens are one tiling (explicit integer matrix); Jewels on FCC". LEAN (Grp5): unimodular maps (the explicit integer matrix); cite.
10. §3: "Jewel 13 blocks cover the Stella-Jewel sites the same way". LEAN (Grp5): Jewel 13 tiles; cite.
11. (from CORRECTIONS.md) WORDING (Grp5 note): integer neighbour coordinates were read off float geometry: say so.

## 016 #28 The DICTO Truncated-Icosahedral Hecatodihedron  (b)

Lean: near-done. Grp7 (+ St_h, Vol/H, PolarPairs/HO); Shield-apex identification not named.

1. Abstract, §2: "convex; 102 faces (12 regular pentagons, 30 rhombi, 60 isosceles triangles), 80 corners, 180 edges; one height makes triangle pairs coplanar". LEAN (Grp7): 12 regular pentagons, 30 rhombi, 60 isosceles triangles, 180 edges; with St_h and Vol/H `fan`; cite.
2. Abstract, §3: "20 Shield apices = canonical pentakis dodecahedron's 3-fold corners; face planes = jtI's 90 + 12 pentagon planes". LEAN (Grp7): face planes = jtI's 90 + TI's 12; cite. Shield apices = pentakis 3-fold corners: not named in Grp7, relabel as exact computation.
3. Abstract, §2-3: "90 rhombi and triangles on the midsphere (1.5); pentagons at 1.4384, no insphere". LEAN (Grp7): face distances 3/2 and √((43 − φ)/20), no insphere; cite.
4. Abstract, §4: "polar = Ogdoecontahedron; self-dual compound 182/182; hull jtI; core rTI". Cite PolarPairs/HO `polar_eq` and OH; core rTI and hull jtI are proved for the same compound (record 009, Grp7).
5. Abstract, §2: "only two edge angles, 159.45° and 163.53° (app shape)". LEAN (Grp7): the two dihedral angles exactly; give the exact cosines.
6. §2 table: "rhombus sides 0.65097, angles, radii, volume 14.4042 (app shape)". LEAN (Grp7): volume (189√5 − 365)/4; WORDING: exact values replace the app-shape decimals.

## 017 #27 Capturing the In-betweens  (b)

Lean: not started. — (existing library: St_h, Vol/H for stage 7).

1. Abstract, §4.1: "I + 20 CLEO = great stellated dodecahedron (10⁻⁴)". RELABEL: say exactly what the support is (sweep: FLOAT; identify.py, tolerance 10⁻⁴; labelled: yes ("checked ... 10⁻⁴")). Triage [F]: S: ZP: each CLEO is one spike (corner-set equality)
2. Abstract, §4.2: "+ 30 AXE = excavated dodecahedron, all 32 corners kept; volume = D − 12 J2". RELABEL: say exactly what the support is (sweep: FLOAT; identify.py, 10⁻⁴; labelled: yes). Triage [F]: S: ZP + FAN identity
3. §4.3: "Dodecahedral Chain stage 4 closes the regular dodecahedron". RELABEL: say exactly what the support is (sweep: FLOAT; identify.py, 10⁻⁴; labelled: yes). Triage [F]: S: ZP
4. §4.4: "Samsara stage 2 = excavated D at 1/φ, stage 4 = great stellated D at φ²". RELABEL: say exactly what the support is. Triage [W→F]: say whether it was among the 25 checks; F, S as lines 1-2
5. Abstract, §4.5: "centre + 60 Vajra (fine) = rhombic hexecontahedron". RELABEL: say exactly what the support is (sweep: FLOAT; identify.py, 10⁻⁴; labelled: yes). Triage [F]: S: ZP
6. Abstract, §4.6: "stage 7 convex, 102 faces, rhombi/triangles tangent at 1.5, pentagons at 1.4384". RELABEL: say exactly what the support is (sweep: FLOAT; identify.py, 10⁻⁴ (exact only in 016); labelled: yes). Triage [L-partial]: = h: DictoNesting/Cycle/St_h.lean, Vol/H.lean (102 faces, 80 corners); tangency F, S (016 line 3)
7. §2 Table 1: "stage counts Dharma 11/107 (8)/5,569; Lotus 6/7 (2)/124; Bodhi 6/10 (2)/363". RELABEL: say exactly what the support is. Triage [E]: exact recount with an exact convexity test
8. §2: "fused volume = sum of pieces in every case". RELABEL: say exactly what the support is. Triage [E]: exact recomputation (thousands of cases); say exact or float now
9. §3 Table 2: "dihedrals, volumes, symmetries of the 21 pieces". RELABEL: say exactly what the support is (sweep: FLOAT; pieces_analysis.py; labelled: no). Triage [F]: S: Packets/Exact edge data and FAN; decimals as derived values
10. §3: "every Bodhi piece dihedral a multiple of 6°". RELABEL: say exactly what the support is (sweep: OBSERVED; rests on DICTO's own Bodhi pieces study; labelled: no). Triage [F]: M: as 004 (same pieces)
11. §3: "Cleo-low has the shape of t3 at half size". RELABEL: say exactly what the support is (sweep: OBSERVED; asserted; edge lengths in the table; labelled: no). Triage [F]: S: GRAM
12. §4.7: "stage 10 inward-pyramid apices are the Shields' apices". RELABEL: say exactly what the support is (sweep: OBSERVED; asserted; labelled: no). Triage [F]: S: point equality in ℚ(√5)
13. §4.8: "45 convex partial stages with 36 face patterns (17 to 86 faces)". RELABEL: say exactly what the support is. Triage [E]: exact re-enumeration
14. §4.8: "each a new convex form between two classical ones". WORDING: novelty wording: "not found in the catalogues checked"

## 018 #19 AXE, CLEO and FUJI  (b)

Lean: partly. Dehn5Angles (library) + Grp11 (t1′, `fuji_no_dissection`).

1. Abstract, §3: "I(φ²) = 12 I(1) + I(1/φ) + 60 AXE + 20 FUJI + 20 CLEO, no overlaps, volume (235 + 105√5)/12". RELABEL: say exactly what the support is. Triage [F]: M: DISS on the DehnCanon corner data; volume identity checked here (φ⁶·(15 + 5√5)/12 = (235 + 105√5)/12)
2. §2: "FUJI's apex at a corner of the inner dodecahedron". RELABEL: say exactly what the support is (sweep: OBSERVED; asserted; labelled: no). Triage [F]: S: exact point membership
3. §3: "each of the 20 large faces = three icosahedron faces + one FUJI base". RELABEL: say exactly what the support is (sweep: OBSERVED; asserted; labelled: no). Triage [F]: S: coplanarity + 2D exact tiling of the triangle
4. §3, Fig. 5: "Hasu 21 parts, 45 faces; 12 Hasu + centre = Lotus seed; each lifts out along its axis". RELABEL: say exactly what the support is (sweep: OBSERVED; figure caption; labelled: no). Triage [F]: S: FAN counts; lifting as 007 (sign test)
5. §2: "angle relations 63.43° = π − α − 2δ, 79.19° = α + δ, 116.57° = α + 2δ, 142.62° = π − δ ("120 digits")". LEAN: cite Dehn5Angles `wordBeta_eq_gamma_add_eps`, `wordAlpha_add_wordBeta`, `word_angle_sum` (paper's α, δ = canon γ, ε); replace "to 120 digits" by the Lean reference.
6. §6: "Dehn table: FUJI ≠ 3 AXE + CLEO + t1 (proof with checked inputs)". LEAN (Grp11): t1′ built exactly, Dehn invariant and volume (√5 − 2)/12; vol FUJI = 3 AXE + CLEO + t1′ but the Dehn invariants differ, so FUJI is not that union (`fuji_no_dissection`); cite.
7. §4: "D(1) = I(1/φ) + 12 J2 + 30 AXE + 20 CLEO, built through the star solids". RELABEL: say exactly what the support is (sweep: FLOAT; rests on In-betweens (10⁻⁴ checks); volumes add up; labelled: no). Triage [F]: M: = 005 line 1
8. §5: "Lotus substitution fills φ⁴, φ⁶, … exactly; 113, 1,569, 20,497 pieces". RELABEL: say exactly what the support is (sweep: OBSERVED; rests on DICTO's own Chain of Karma; labelled: no). Triage [F]: S given line 1: induction by scaling
9. §5: "enlarged pieces cannot be cut back (Dehn)". X (as 005, CORRECTIONS 20 Dec): with J2 in the kit φ²·AXE CAN be rebuilt (Sydler; `phi2_axe_eq_kitWord`, `volume_phi2_axe_kit`). True: no cut into the seed's own pieces (`phi2_no_dissection`); φ²·CLEO, φ²·FUJI match no whole-number kit with J2, J11 (`phi2_cleo_no_nat_kit`, `phi2_fuji_no_nat_kit`). Restate §5.
10. §5: "Stella-Corona closed, whole-face contacts, volume (120 + 47√5)/3; "first periodic network in this work"". RELABEL: say exactly what the support is (sweep: OBSERVED; rests on DICTO's own network study; labelled: no). Triage [F/W]: F, M: ZP + lattice tiling certificate; "first … in this work" W (self-reference)
11. §6: "search over six tiles at four scales finds other mixes with FUJI's volume and Dehn invariant". RELABEL: say exactly what the support is (sweep: EXACT-COMPUTED; program search (these are then ruled out by a written argument); labelled: no). Triage [F]: S: small integer linear search over the two Dehn coordinates + volume, by decide
12. §6: "CLEO fits inside FUJI and grows to 1.023". RELABEL: say exactly what the support is (sweep: FLOAT; numerical; labelled: no). Triage [F/W]: exact largest scale is a small LP in ℚ(√5) (S); else label float
13. Abstract, §2, §6: "FUJI "is new", "a genuinely new piece"". WORDING: limit to what the proof covers (MS tiles at FUJI's scale or larger)

## 019 #20 The FUJI Family  (b)

Lean: partly. Group 3 angles + Grp11; §5.3, §5.5, §5.7 glue not done.

1. §5.2: "t = 1/2 truncated tetrahedron's hexagons have sides 2 : 1". LEAN (Grp11): hexagon sides 2 : 1 at t = 1/2; cite.
2. §5.3: "the two truncated tetrahedra share one hexagon, twins in Damasceno's family". RELABEL: say exactly what the support is (sweep: OBSERVED; asserted (the tiling for every r has a written Wythoff argument); labelled: no). Triage [W/F]: cite Damasceno; the shared hexagon F, S
3. §5.5: "four wheels: blunted corners keep hub and crossings clear (any r > 0)". RELABEL: say exactly what the support is (sweep: OBSERVED; figure; labelled: no). Triage [F]: S: one-parameter polynomial inequality
4. §5.5: "five octagonal wheels impossible: the one simple arrangement of five great circles". RELABEL: say exactly what the support is. Triage [F/W]: cite the classification of simple arrangements of 5 great circles (W now); exact angle comparison 65.53°, 114.47° vs 122.25° F, S
5. §5.5: "twenty CLEOs cover about 29% of directions". WORDING: approximate value: keep "about", say computed numerically
6. §5.6: "twenty Cleo-Icos alone do not fill space (no 72°/180° combination makes 360°; 69.09°)". LEAN (Group 3): `no_tiling_cleoIcos`; with Packets/Lemma2 `localAngleCondition_of_tiling`; cite.
7. §5.7: "Cleo-Icos Dehn invariant nonzero; Antonius's = −2 × Cleo-Icos's". LEAN (Grp11): Cleo-Icos Dehn invariant −3·(4⊗β) ≠ 0, Antonius = −2 times it; cite.
8. §5.7: "octahedron = 20 Cleo-Icos + 12 half caps (φ²/24, φ/24, φ⁶/6); = 8 Cleo-Icos + 12 kite pyramids (sampling)". Partly LEAN (Grp11): octahedron volume sum 20φ²/24 + 12φ/24 = φ⁶/6; cite. The dissections themselves (and the 8 + 12 kite version, sampling): relabel.
9. §5.7: "Cleo-Icos + half caps cannot fill space: π, arccos(−√5/3), arccos(1/√3) rationally independent". LEAN (Group 3): `no_tiling_cleo_halfcap_antonius` (no tile is a half cap; every tile may be any of the three), `pi_gamma_halftet_indep`; half-cap angles 54.74°, 110.91°, 109.47°, 41.81°, Antonius 110.91°, 108°; cite.
10. §5.7: "space needs a piece with tetrahedral angles, the tetrahedron, giving back the octet". WORDING: the need is argued; "the regular tetrahedron" is a choice, not forced: reword

## 020 #33 Double Vision  (b)

Lean: not started. —.

1. §1: "Hecatodihedron and 3·I: neither contains the other (float)". RELABEL: say exactly what the support is (sweep: FLOAT; "(float check)"; labelled: yes). Triage [F]: S: ZP insideB = false both ways (St_h, St_ico data, rescaled)
2. §2: "RT → D layer holds about 93% of the turn". RELABEL: say exactly what the support is (sweep: FLOAT; "(float)"; labelled: yes). Triage [F/W]: exact ratio from FAN (S), or keep "(float)"
3. §2: "five of the reversed turn's seven stations lie inside the original I". RELABEL: say exactly what the support is (sweep: OBSERVED; no support stated; labelled: no). Triage [F]: S: ZP insideB
4. §2: "reversed icosahedron is exactly 3·I". RELABEL: say exactly what the support is (sweep: EXACT-COMPUTED; "checked in ℚ(√5)", middle_icosa_3I.py; labelled: no). Triage [F]: S: ZP corner equality (polar scaling as in DictoNesting/PolarPairs/IcoDp.lean)
5. §2: "icosahedron scalable only within [(45√5 − 99)/2, 1 + 2√5/5]". RELABEL: say exactly what the support is (sweep: EXACT-COMPUTED; polar form of the exact bend range in Inverted Shells §4 (own computation); labelled: no). Triage [F]: S: two ZP touching limits (least/greatest scale = min/max of plane-to-corner ratios)
6. §3: "cone cut gives 174 pieces in one turn". RELABEL: say exactly what the support is (sweep: EXACT-COMPUTED; cone-cut script; labelled: no). Triage [E]: exact recount (or F, M by orbits)
7. §3: "every original piece = sum of its parts; every layer remainder 0". RELABEL: say exactly what the support is (sweep: EXACT-COMPUTED; exact corners from three planes; float points dropped by a rank test; labelled: no). Triage [E]: hundreds of pieces: exact recomputation; Lean only F, H
8. Abstract, §4: "Interlock set 1: 536 pieces of 12 kinds per turn". RELABEL: say exactly what the support is (sweep: EXACT-COMPUTED; exact volumes and symmetry orbits agree; labelled: no). Triage [F]: H: DISS by 12 orbit representatives; E is the practical route
9. Abstract, §5: "Interlock set 2: 502 pieces of 11 kinds". RELABEL: say exactly what the support is (sweep: EXACT-COMPUTED; same method; labelled: no). Triage [F]: H: as above
10. Tables 1-2 caption: "corner and face counts from cleaned float corners". RELABEL: say exactly what the support is (sweep: FLOAT; "from the cleaned float corners"; labelled: yes). Triage [F]: S: recount from exact corners (FAN per kind, 23 kinds)
11. Tables 1-2: "exact volume of each of the 23 kinds". RELABEL: say exactly what the support is (sweep: EXACT-COMPUTED; ℚ(√5) computation; labelled: no). Triage [F]: M: 23 FAN certificates
12. §5: "middle setting: 30 roofs, 20 pyramids, 20 tetrahedra each inside one reversed piece". RELABEL: say exactly what the support is (sweep: EXACT-COMPUTED; interlock computation; labelled: no). Triage [F]: S: ZP insideB per kind
13. §6: "60 H→RT tetrahedra pass through whole (I1·10 = I2·9)". RELABEL: say exactly what the support is (sweep: EXACT-COMPUTED; tables; labelled: no). Triage [F]: S: GRAM
14. §6: "I1·11 and I2·10: equal volume (1 + √5)/576, different shapes (5, 4 corners)". RELABEL: say exactly what the support is (sweep: EXACT-COMPUTED; exact volume; corner counts from float corners; labelled: no). Triage [F]: S: FAN
15. Table 3: "piece counts per layer". RELABEL: say exactly what the support is. Triage [F]: S given the orbit data of 020 lines 8-9

## 021 #32 Inverted Shells  (b)

Lean: partly. GoldenNumbers (φ⁹, tight ratio); shells and nests not done.

1. §1, Table 1: "no skin closes; about a third covered twice; coverages (4000 directions)". KEEP: already labelled in the paper (float, marked; exact coverage would be E).
2. §1: "flipped pieces rest on the inner solid and never cut it". RELABEL: say exactly what the support is (sweep: FLOAT; flip test (float); labelled: yes (the table is float)). Triage [F]: S: ZP insideB per orbit
3. §1: "outer D exactly φ³ × inner; volume closes at 38 + 17√5 = φ⁹". LEAN (GoldenNumbers): φ⁹ = 38 + 17√5; cite. "Outer D exactly φ³ × inner": relabel as exact computation.
4. §2: "Ogdoecontahedron: 20 regular hexagons, 60 kites, 102 corners, 180 edges". RELABEL: say exactly what the support is (sweep: OBSERVED; stated; deferred to the companion paper; labelled: no). Triage [L-partial]: DictoNesting/Vol/O.lean fan certificate (80 faces, 102 corners; Euler gives 180 edges); hexagon regularity and kites F, S
5. §3 table: "one kind per layer (12, 12, 20, 60, 20, 30), exact volumes, remainder 0". RELABEL: say exactly what the support is (sweep: EXACT-COMPUTED; exact corners and sums; kinds by symmetry orbit; labelled: no). Triage [F]: M: DISS by orbits
6. §4: "RT could grow ×1.894, inner D ×1.232 (float)". RELABEL: say exactly what the support is (sweep: FLOAT; "(float)"; labelled: yes). Triage [F]: S: exact touching scales (ZP min ratios)
7. §4: "tightening factors 11/18 + 5√5/18 and 5 − 2√5; tight nest one kind per layer". RELABEL: say exactly what the support is (sweep: EXACT-COMPUTED; exact computation; labelled: no). Triage [F]: M: ZP + DISS
8. §4: "inradii step evenly (0.495 … 0.898); outer layer falls from 25.2 to 1.9". WORDING: decimals; "evenly" undefined: say what is meant
9. §4: "tight cycle ratio 1.8146, squared (49815 − 22275√5)/2, not a power of φ". LEAN (GoldenNumbers): `tight_ratio_ne_zpow`, `tight_ratio_root_ne_zpow` (the ratio and its square are no power of φ); cite.
10. §5: "great icosahedron does not fit; great dodecahedron and small stellated D float between two sizes". RELABEL: say exactly what the support is. Triage [F]: S: exact interval ends by ZP
11. §5: "great stellated dodecahedron fits at exactly one size; points on D's corners, valleys on I's". RELABEL: say exactly what the support is (sweep: EXACT-COMPUTED; "checked this exactly"; written ratio reason 3φ³/√5; labelled: no (partly argued in writing)). Triage [F]: S: ZP
12. §5: "60 tetrahedra (188/3 − 28√5) + 60 pentagonal pyramids (112/3 − 248√5/15), remainder 0". RELABEL: say exactly what the support is (sweep: EXACT-COMPUTED; exact computation; labelled: no). Triage [F]: M: FAN + DISS
13. §6: "none of the four stars fits the inner gap". RELABEL: say exactly what the support is (sweep: OBSERVED; no method stated; labelled: no). Triage [F]: S: ZP witnesses
14. §6: "the Hecatodihedron fits the inner gap, floats ×1.232". RELABEL: say exactly what the support is. Triage [F]: S: exact range by ZP
15. §6: "no icosahedral Archimedean-Catalan pair locks". RELABEL: say exactly what the support is (sweep: EXACT-COMPUTED; five non-chiral pairs tested; snub pair not tested; labelled: yes (limited to the pairs tested)). Triage [F/W]: five non-chiral pairs F, M (ZP); the snub pair is outside ℚ(√5): say "of the five non-chiral pairs" (W)
16. §6: "disdyakis triacontahedron in truncated icosidodecahedron: scales 9 − 3√5, 2/15, play √5·φ³/9; decagons in ID's pentagons". RELABEL: say exactly what the support is (sweep: EXACT-COMPUTED; "Exactly"; labelled: no). Triage [F]: S: ZP
17. §6: "layers cut into 12 + 120 + 50 caps of two kinds, remainder 0". RELABEL: say exactly what the support is (sweep: EXACT-COMPUTED; exact computation; labelled: no). Triage [F]: M: DISS
18. §6: "nearest pair to a lock: play 62/123 + 137√5/615 ≈ 1.00218". RELABEL: say exactly what the support is (sweep: EXACT-COMPUTED; exact computation; labelled: no). Triage [F]: S: ring arithmetic from the exact scales
19. §7: "15 golden rectangles of I·φ³ clear the nest; smallest I around D not enough". RELABEL: say exactly what the support is (sweep: OBSERVED; no method stated (polar_golden_rect.py); labelled: no). Triage [F]: S: ZP
20. §10: "the 60 tetrahedra are exactly φ² × Hafner's volume". RELABEL: say exactly what the support is (sweep: EXACT-COMPUTED; "checked in ℚ(√5)"; labelled: no). Triage [F]: S: ring identity with Hafner's published value

## 022 #34 Progenitors  (b)

Lean: partly. Grp7 + GoldenNumbers (+ Cycle/Steps, PolarPairs, StepsKS, CycleDS).

1. §2: "H ⊂ s·O (s = 81/8 − 27√5/8, 20 touch); O ⊂ t·H (t = (170 + 2√5)/361, 12 touch); s·t ≈ 1.246 not a power of φ". LEAN (Grp7): least s = 81/8 − 27√5/8, least t = (170 + 2√5)/361 at the stated sizes; (GoldenNumbers) s·t = (3375 − 1107√5)/722, no power of φ; cite.
2. §2: "none of six quartet orders closes on a power of φ; tightest gains exactly 9/φ⁴". LEAN (GoldenNumbers): 9/φ⁴ = (63 − 27√5)/2 = (3/φ²)², no power of φ; cite. "None of the six orders closes on a power of φ": relabel as exact computation.
3. Abstract, §2: "all 8,742 tight cycles never return on a power of φ". RELABEL: say exactly what the support is (sweep: EXACT-COMPUTED; exhaustive program search, exact; labelled: no). Triage [E]: exhaustive exact search (Lean H, not worth it)
4. §3, Table 1: "nine-station cycle nests exactly with the listed contacts; closure φ⁹". Cite Cycle/Steps (`id_subset_o`, contact counts as in Table 1); LEAN (Grp7): loose nests, vol(Iφ³) = φ⁹ vol I; cite.
5. §3: "O and D cross". CORRECT (CORRECTIONS 20 Dec, Grp7): "O and D cross" is NOT proved: in the cycle frame D′ lies inside O. Say which D is meant (the Dharma's) and state the sizes.
6. §3: "Hecatogdoecontahedron 182/182, self-dual". RELABEL: say exactly what the support is (sweep: OBSERVED; stated; refers to #28 Version 2; labelled: no). Triage [L-partial]: DictoNesting/PolarPairs/HO.lean, OH.lean (`polar_eq`) give the compound's self-polarity up to scale; counts from Vol/H.lean, Vol/O.lean
7. §4: "Antiprism sweep of 840 Conway forms matches neither H nor O". WORDING: outside-software search; report as such
8. §5: "twelve-station cycle closes the loose steps (deferred)". RELABEL: say exactly what the support is. Triage [L-partial]: DictoNesting/Cycle/StepsKS.lean `dp_ks_id` (Keystone closes D′ ⊂ ID), DictoNesting/CycleDS.lean (Dancing Sun closes O ⊂ rTI), Cycle/Steps.lean `rt_subset_m`, `m_subset_ip3`; the Cleo star (not convex) is not in Lean

## 023 #29 Theaetetus  (b)

Lean: partly. Grp11 (+ Aristotle44); 185-piece star, rigidity, hollow, dissections not done.

1. §1: "DICTO-ICOSA star: 185 regular-faced pieces, no overlaps (no method)". RELABEL: say exactly what the support is (sweep: OBSERVED; stated, no method; labelled: no). Triage [F]: M: DISS by orbits
2. §1: "32 inward pyramids never overlap (496 pairs, separating axes, exact)". RELABEL: say exactly what the support is (sweep: EXACT-COMPUTED; "checked that hollow exactly"; labelled: no). Triage [F]: S: separating-plane certificates per orbit pair
3. §1, Abstract: "edge-2/√5 core loose; first touch at 13.7°, 14.3°, 13.45°, 13.5°". WORDING: numerical rotation test: label
4. §2: "Cleo-Icos meet each other only at shell corners and the core only at points (10⁻¹⁶)". RELABEL: say exactly what the support is (sweep: FLOAT; "Measured"; labelled: no). Triage [F]: S: ZP touch certificates
5. §2, Abstract: "held so, the core cannot turn or shift (sampled)". RELABEL: say exactly what the support is (sweep: FLOAT; sampled: 303 directions, turns of 0.5–2°, shifts of 0.001; labelled: no). Triage [F]: M: first-order rigidity: exact rank of the contact constraint matrix in ℚ(√5); now W: "no motion found in 303 sampled directions"
6. §2: "forty Cleo-Icos each locked by neighbours (1,200 samples)". RELABEL: say exactly what the support is (sweep: FLOAT; 0 free motions in 1,200 sampled shifts and turns; labelled: no). Triage [F]: M: same rigidity method
7. §2: "two icosahedra leave exactly 5 + 2√5 of the hollow empty". RELABEL: say exactly what the support is (sweep: EXACT-COMPUTED; exact value; method unstated; labelled: no). Triage [F]: S: FAN
8. §2: "Aetos side edges 0.951057 = the Cleo-Ico's". LEAN (Grp11): the inward pyramid has the Cleo-Ico's edges; Sphen, Sphenion, Aetos edges exact; cite.
9. §3: "no two of 33 solids overlap; points covered once; 60 contacts whole faces". RELABEL: say exactly what the support is (sweep: FLOAT; point sampling; volumes exact; labelled: no). Triage [F]: M: DISS (volumes already exact)
10. §3: "Cleo-Ico : Sphen : Sphenion = 3 : 2 : 1; antiprism = 4 Cleo-Icos; Aetos = √5 Cleo-Icos". LEAN: Aristotle44 `antonius_eq`; Grp11 volumes 3 : 2 : 1, antiprism = 4 Cleo-Icos, Aetos = √5 Cleo-Icos; cite.
11. §3: "Sphen and Sphenion are not AXE, CLEO, FUJI, J2 or MS tiles; symmetric groupings all dented". RELABEL: say exactly what the support is (sweep: OBSERVED; stated; labelled: no). Triage [F]: S: edge length 1/√3 is not in ℚ(√5) (decides the first part); dents by exact non-convexity witnesses (S)
12. §4: "ratio 1 is a new first step vs Dharma's φ²/2". WORDING: comparison only
13. §4: "search of every face-sharing pair for convex unions found three". RELABEL: say exactly what the support is (sweep: EXACT-COMPUTED; program search (cleo_heca.py); labelled: no). Triage [F]: S: union of two convex pieces is convex iff hull volume = sum (FAN on the hull)
14. §5: "every fused kind of the 82-piece fusion has a dent". RELABEL: say exactly what the support is (sweep: OBSERVED; stated; labelled: no). Triage [F]: S: one exact non-convexity witness per kind
15. §5: "Kion: 10 corners, 7 faces". RELABEL: say exactly what the support is. Triage [F]: S: FAN
16. Abstract, §5-6: "both stories (215, 102 pieces) sum to 3350 − 1486√5, remainder 0; hollow 15/2 + 17√5/6". Partly LEAN (Grp11): vol ID = I + 12 Aetos + 20 antiprisms; cite. The two story sums and the hollow: relabel as exact computation.
17. §5: "corner cone = Cleo-Ico + Kion = 1/2 + √5/10". RELABEL: say exactly what the support is (sweep: EXACT-COMPUTED; exact computation; labelled: no). Triage [F]: S
18. §5: "no one-to-one pairing of pieces with faces found". KEEP: already labelled in the paper (already marked).
19. (from CORRECTIONS.md) LEAN (Grp11): shell plane at twice the core inradius; exact coordinates replace the paper's floats.

## 025 #31a The DICTO OCD Stella  (b)

Lean: partly. Grp12 (+ CcOcdStella0); hull C, seed gauges, §3 crystals not done.

1. §1: "hull C: 72 corners, 30 hexagons, 20 triangles, volume (−18880 + 9760√5)/2187". RELABEL: say exactly what the support is (sweep: EXACT-COMPUTED; exact computation; labelled: no). Triage [F]: S: FAN (vol_fan.py)
2. §1: "C is Conway t3jD". RELABEL: say exactly what the support is (sweep: EXACT-COMPUTED; Antiprism run; labelled: no). Triage [F]: S: combinatorial isomorphism, decide (or W: cite the Antiprism run)
3. Table 1: "S: 48 corners, 50 faces (6/24/12/8), volume (−4064 + 2240√5)/729". Cite CoreCyc/Vol/CcOcdStella0 `volume_eq`; LEAN (Grp12): 6 hexagons + 24 quads + 20 triangles (8 joints); cite.
4. Abstract, Table 1: "fills 151/2 − 267√5/8 ≈ 87.12%; copies meet face to face at all 8 joints". LEAN (Grp12): fill 151/2 − 267√5/8 ≈ 0.8712; cite. X (CORRECTIONS 20 Dec, `ocd_joints`): "copies meet face to face across all 8 joints" (Abstract, Table 1) is false; write "copies meet across all 8 joints in a common wall (each joint triangle meets its neighbour's, turned 180°, in a hexagon)".
5. Table 1: "pyritohedral, 24 symmetries". LEAN (Grp12): exactly the 24 Th symmetries, centrosymmetric, mirror = 60° turn; cite.
6. §2: "seed: 30 pairs at gauge 1, 36 at φ; closes at φ²; gap −69 + 31√5". RELABEL: say exactly what the support is (sweep: EXACT-COMPUTED; exact plus the Minkowski argument; labelled: no). Triage [F]: S: ZP + FAN
7. Table 2: "space groups Im-3, Fd-3, Fm-3; sites of symmetry 23 (spglib, float)". WORDING: float symmetry finder on exact data; F, S if wanted (generators as matrices)
8. §3: "icosahedra face to face: 84.60%; gap in four kinds of convex piece; 58.2%". RELABEL: say exactly what the support is (sweep: EXACT-COMPUTED; exact computation; labelled: no). Triage [F]: M: DISS
9. §3: "octahedron 9/8 of a cell; tips 1/48; notch 392/2187 − 88√5/1215; fills 96.33%, 91.72%". RELABEL: say exactly what the support is (sweep: EXACT-COMPUTED; stella_octa_exact.py; parity step argued in writing; labelled: no). Triage [F]: S: FAN + ring arithmetic
10. §3 Atom 13: "distance 1.56743, gap 0.31, fill 49.82% … (float)". KEEP: already labelled in the paper (marked).

## 026 #38 Universal PiTet  (b)

Lean: partly. Chains/Icosidodeca (library) + Grp7 ((ii), (iv)); shells (iii) and §5 stages not done.

1. §2 Proposition (i): "T(ID) = RT, T(RT) = GTI, T(GTI) = FPD, T(FPD) = (10/φ⁴)·ID exactly". LEAN (already in the library): cite DictoNesting/Chains/Icosidodeca.lean `step0`-`step3` (`theorem step0 : growth (zcorn VolIcosidodeca0.sP) = (ev (2, 0) / ((1 : ℕ) : ℝ)) • sol …`) and `gain_eq` (gain 35 − 15√5 = 10/φ⁴); caveat in the header: that every listed point is a true corner was checked in Python
2. §2 Proposition (ii): "each solid lies inside the next". LEAN (Grp7): (ii) nests with contacts; cite.
3. §2 (iii), Table 2: "each shell filled by one piece per face, one or two congruence classes, exact volumes". RELABEL: say exactly what the support is (sweep: EXACT-COMPUTED; exact_shells.py; 60 exact rotations; labelled: no). Triage [F]: M: DISS by face cones; GRAM
4. §2 (iv): "the chain is self-polar about radius² 15 − 5√5". LEAN (Grp7): (iv) reciprocation in radius² 15 − 5√5 as exact polar equalities; with PolarPairs/IdRt, RtId; cite.
5. §1, Table 2 caption: "in every shell each face where two pieces meet is a triangle". RELABEL: say exactly what the support is (sweep: OBSERVED; DICTO's observation, stated; labelled: no). Triage [F]: S: from the DISS data
6. Table 1: "GTI = icosahedron cut at 1/(2 + φ) of each edge (sides 1 : φ); FPD flatter than the Catalan pentakis". RELABEL: say exactly what the support is (sweep: EXACT-COMPUTED; exact solids implied; labelled: no). Triage [L-partial]: DictoNesting/Sweep.lean `corner_cut_eq_sweep` (corner cut at fraction x = station of the sweep); the value x = 1/(2 + φ) and the FPD comparison F, S
7. §5 stage 1: "Cleo star: 82 pieces fill D′, no overlap". RELABEL: say exactly what the support is (sweep: EXACT-COMPUTED; exact_inner.py; labelled: no). Triage [F]: M: DISS
8. §5 stage 2: "tightest ID around D′: D′'s corners at triangle centres; 12 frusta (145 + 37√5)/648". RELABEL: say exactly what the support is (sweep: EXACT-COMPUTED; exact_inner.py; labelled: no). Triage [F]: S: ZP touch + FAN (not the cycle's ID: Cycle/Steps.lean `dp_id_contacts = 0` is a larger ID)
9. §5 stage 3: "92-piece cut, no overlap; five-sided Vajra convex, 55/108 + 5√5/36". RELABEL: say exactly what the support is (sweep: EXACT-COMPUTED; exact_inner.py; labelled: no). Triage [F]: M: DISS
10. §5: "three-sided pyramid is not CLEO (about 2.17 against φ²)". RELABEL: say exactly what the support is (sweep: FLOAT; "corner-by-corner shape test", decimals; labelled: no). Triage [F]: S: exact edge-ratio comparison
11. §5: "OG fits exactly between ID and RT; pieces, volumes, no overlap". RELABEL: say exactly what the support is (sweep: EXACT-COMPUTED; exact_inner.py; labelled: no). Triage [F]: M: ZP + DISS
12. §7 vs Abstract: "twelve OGs packed freely show no symmetry "(float search)", while the abstract says "Every claim is checked exactly"". X: fix the abstract: "every claim except the float packing search of §7 is checked exactly"
13. §7: "the OG rule gives KRE, PHE, TPP, DPHP, nesting only as far as TPP". RELABEL: say exactly what the support is (sweep: OBSERVED; stated; "to be reported separately"; labelled: yes). Triage [L-partial]: the four solids are certified exact solids in DictoNesting/CoreCyc/Kre.lean, Phe.lean, Tpp.lean, Dphp.lean (core cycles of #81); the nesting limit F, S
14. §2 "prove" / "proved exactly" (sweep note): "proof is the exact computer check". WORDING: (i), (ii), (iv) cite Lean (Chains/Icosidodeca, Grp7); (iii) "checked by exact computation".

## 027 #40 The DICTO OG Family on Every Stacking  (b)

Lean: partly. Grp12 (+ CcOtt0, CcDbt0, Rec074 for OG); stacking maps, caps not done.

1. §1: "any word layer by layer; layer k at x + y + z = 2kR; octahedron above octahedron at h planes". RELABEL: say exactly what the support is (sweep: EXACT-COMPUTED; polytype_exact.py, rational maps; c and h steps also checked by hand; labelled: no). Triage [F]: M: rational maps per letter; reuse the turn-at-h-plane scheme of DictoStacking/Stacking.lean and Compose.lean (built there for the heptahedron's diamond stackings, not for the OG family)
2. Table 1: "OG, OTT, DBT, envelope: centrosymmetric, 120° turn, no layer mirror, mirror = 60° turn, inside octahedron/layer". LEAN (Grp12): Table 1 exact for OG, OTT, RT; cite. CORRECT: the DBT keeps ONLY the (1,1,1) three-fold axis: add the note in Table 1. Check the "inside octahedron/layer" entries against Grp12 (the DBT leaves the octahedron; the envelope leaves the layer).
3. Table 1: "OCD Stella symmetry (float)". LEAN: the OCD Stella's symmetry is proved for record 025 (Grp12: exactly the 24 Th symmetries); cite in place of the float check.
4. Abstract, Table 1: "shares of space OG 1025/114 − 145√5/38, OTT 176/3 − 26√5, DBT 493/6 − 73√5/2". LEAN (Grp12): shares OTT 176/3 − 26√5, DBT 493/6 − 73√5/2; OG from Rec074 ((1025 − 435√5)/114); cite.
5. §3: "DBT stays in its layer, so it fits every stacking; no overlap cc, ch, hc, hh". RELABEL: say exactly what the support is (sweep: EXACT-COMPUTED; fit rule (proved) plus exact overlap test of its hypothesis; labelled: no). Triage [F]: S: ZP DBT ⊂ slab; the fit rule is proved in writing
6. Abstract, §3: "envelope overlaps at an h plane by exactly (−88 + 40√5)/81, the two tips". LEAN (Grp12): envelope ∩ its h-mirror = 2 corner volumes; cite.
7. §3: "OG's caps congruent up to hand (4 left, 4 right)". RELABEL: say exactly what the support is (sweep: OBSERVED; "whose symmetry makes", stated; labelled: no). Triage [F]: S: GRAM with a reflection
8. §6: "Jewel centrosymmetric, three-fold axes, no layer mirror (float)". X: F, S exact (028's data); and align with 028, which calls the same check exact (see 028 line 5)

## 028 #41 The DICTO Jewel  (b)

Lean: partly. Grp5 (lattices) + Grp12 (Jewel volumes, at cube edge 2); windows, symmetry, odd-cell dissection not done.

1. §1: "roof (1 + √5)/192; stella removes (√5 − 1)/192; carved roof 1/96; Jewel 3/16". Partly LEAN: Grp12 (record 008) proves roof (1 + √5)/3, D ∩ stella (√5 − 1)/3, carved roof 2/3, Jewel 12 at cube edge 2; this paper's values are these ÷ 64: cite with the scale stated.
2. §1: "each carved roof = four tetrahedra (in roof, miss stella, meet in faces, sum 1/96)". RELABEL: say exactly what the support is (sweep: EXACT-COMPUTED; "proved exactly" by script; labelled: no). Triage [F]: S: DISS of 4 pieces
3. Abstract, §1: "38 corners, 60 faces (12 windows in D planes, 48 triangles)". RELABEL: say exactly what the support is (sweep: EXACT-COMPUTED; exact; Euler check; labelled: no). Triage [F]: S: FAN (Euler: 38 − 96 + 60 = 2 checked)
4. §1: "windows are thick Penrose rhombi: side 1/(2φ), diagonal 1/2, 108°/72°". RELABEL: say exactly what the support is (sweep: EXACT-COMPUTED; exact cosine; labelled: no). Triage [F]: S: exact lengths and cos 72° = (√5 − 1)/4
5. §1: "symmetry order 24, pyritohedral, no diagonal mirror or four-fold turn". X: F, S: decide on matrices; X (label): 027 §6 calls this same check "float" and 028 "exact": make both say exact (jewel_exact.py)
6. §2: "odd cell = stella + six carved roofs meeting only in faces, so Jewels and stellas tile 3 : 1". RELABEL: say exactly what the support is (sweep: EXACT-COMPUTED; exact intersection volume 0 and sums; assembly argued; labelled: no). Triage [F]: M: DISS of the odd cell (7 pieces) + the written checkerboard argument
7. §3: "face-neighbour Jewels share exactly one window; two apart share none". RELABEL: say exactly what the support is (sweep: EXACT-COMPUTED; cluster_exact.py; labelled: no). Triage [F]: S: ZP intersection certificates
8. §3: "face counts 228, 288, 396". LEAN (Grp5): face counts 228, 288, 396 (relying on 60 faces per Jewel, geometric); cite.
9. §3: "Jewel-Tetras on all-even cells use every Jewel once". RELABEL: say exactly what the support is (sweep: OBSERVED; stated; labelled: no). Triage [F]: S: integer residue check
10. Abstract, §3: "Jewel-Octa tiles with loose stellas on exactly 12 lattices of index 12, one up to symmetry". LEAN (Grp5): Jewel-Octa lattices of index 12, one class; cite.
11. §3 table: "lattice tilings 4, 12, 25 (2, 1, 9 up to symmetry)". LEAN (Grp5): 4, 12, 25 lattices (index 8, 12, 16), stabilisers 12, 24, 6, classes 2, 1, 9 under the pyritohedral group (6 under the full cube group): cite and name the group.
12. §3: "Jewel-Rhombi meet on 18 windows; stella sealed". RELABEL: say exactly what the support is (sweep: EXACT-COMPUTED; cluster_exact.py plus short reason; labelled: no). Triage [F]: S: ZP
13. §4: "Hexa 5/4, Hexa-Key 3/4 (8 stellas + 12 double roofs); 24 recesses = roofs; 5 : 3". RELABEL: say exactly what the support is (sweep: EXACT-COMPUTED; jewel_exact.py; labelled: no). Triage [F]: S: FAN + ZP
14. §4: "each Hexa meets 12 neighbours on exactly two whole windows; no roofs overlap". RELABEL: say exactly what the support is (sweep: EXACT-COMPUTED; jewel_exact.py; labelled: no). Triage [F]: S: ZP
15. §5: "(111) twin left about 4% uncovered, 4% twice". KEEP: already labelled in the paper (marked).
16. §6: "48 window edges on Lalvani's 15 two-fold axes, the other 48 not (float)". RELABEL: say exactly what the support is (sweep: FLOAT; lalvani_edges.py, "float"; labelled: yes). Triage [F]: S: parallelism = zero cross product in ℤ[φ], decide

## 029 #42 The DICTO Sunstar  (b)

Lean: partly. Grp12 (Dogstar) + Frustruus132; one-rhombus contact, 63 cells not done.

1. §1 Dogstar: "six roofs entering an odd cell meet only in faces (intersection volume 0)". LEAN (Grp12): roofs entering an odd cell meet only in faces; cite.
2. §1: "core's 12 planes give 63 cells; Dogstar = core + 12 pyramids + 24 of 30 wedges + 8 of 20 spikes". RELABEL: say exactly what the support is (sweep: EXACT; exact script; labelled: no). Triage [F]: M: exact sign vectors of the stellation arrangement, decide
3. §1: "Dogstar lies wholly inside its cube's stella octangula". LEAN (Grp12): the Dogstar lies inside its stella; cite.
4. §2: "six Dogstars of the 1/φ³ Sunstar inside the great star; 24 tips on its surface; tight at exactly 1/φ³". RELABEL: say exactly what the support is (sweep: EXACT; exact script, plus a star-shaped argument "checked for all 63"; labelled: no). Triage [F]: M: ZP over the 63 cells
5. §3: "neighbouring dodecahedra touch on exactly one thick rhombus, 108° at the ridge point". RELABEL: "meet in exactly one rhombus" is exact computation (Grp12 proves neighbouring dodecahedra do not overlap; the one-rhombus statement is not done).
6. §3: "dodecahedra two cells apart along an axis do not touch (no support)". LEAN (Grp12): dodecahedra two apart do not touch; cite.
7. §3: "Sunstar-Octa meets on 12 rhombi; Sunstar-Rhombi on 18". RELABEL: say exactly what the support is (sweep: EXACT; sunstar_clusters.py; labelled: no). Triage [F]: S: ZP
8. §3: "cluster tilings on 4, 12, 25 lattices (cites [2])". RELABEL: say exactly what the support is. Triage [W→F]: cite 028 (F, S there)
9. §3: "octet pattern; pyrochlore network of Sunstar-Tetras (analogy)". WORDING: say "by analogy with the Jewel"; F, S if checked
10. §3: "at most one Dogstar in six inside a Sunstar-Octa (no support)". RELABEL: say exactly what the support is (sweep: OBSERVED; none stated; labelled: no). Triage [F]: S: finite residue/overlap check; until then W
11. §4: "24 roofs pairwise without overlap; Key's double roofs share a base; each Hexa meets 12 on two rhombi". RELABEL: say exactly what the support is (sweep: EXACT; "checked in full", exact; labelled: no). Triage [F]: S: ZP
12. §5: "lattices share cells and roofs; D minus six tips = Jewel; tip (√5 − 1)/192 inside the neighbour's stella". LEAN: Frustruus132 `d0_volume`; Grp12 Dogstar volume 6 − 2√5 = (3 − √5)/32 at the unit; cite. "D minus six tips = Jewel" and the tip: relabel.
13. Point to check 10: ""at most one in six" and "two cells apart do not touch" unsupported". "Two cells apart do not touch": LEAN (Grp12), cite. "At most one in six": no support: drop or relabel.

## 030 #49 The Polyhedral Stretching Theorem  (b)

Lean: partly. Grp12 (slide); general theorem, other solids not done.

1. §2: "belt had 10 or 12 rhombi (2,000 directions)". KEEP: already labelled in the paper (sample result, marked).
2. §3 table: "face counts per special direction (body diagonal, five-fold …)". RELABEL: say exactly what the support is (sweep: FLOAT; sweep_theorem.py, numpy; labelled: no). Triage [F]: S: faces of D + [0, t]u = faces of D plus one parallelogram per silhouette edge; exact silhouette in ℤ[φ], decide
3. §4 Fig. 4: "face-diagonal rhombus angles 45/135, 55/125, 69/111". LEAN (Grp12): 12 pentagons + 10 parallelograms with angles 45°/55.1°/69.3° in counts 2/4/4 (confirms Fig. 4); give exact cosines; cite.
4. §4: "for any slide length the faces keep their kinds". RELABEL: say exactly what the support is (sweep: OBSERVED; asserted; labelled: no). Triage [F]: S on paper (Minkowski sum with a segment: face lattice constant for t > 0); Lean M
5. §5 Corollary: "three caps 12/15/2 (29 faces); four caps 12/18/4 (34)". RELABEL: say exactly what the support is (sweep: FLOAT; caps34.py, numpy; labelled: no). Triage [F]: S: exact coordinates, FAN counts
6. App. A: "triangle/tetrahedron edges not parallel to D's edges (needed for the corollary)". RELABEL: say exactly what the support is (sweep: OBSERVED; asserted; labelled: no). Triage [F]: S: nonzero cross products in ℤ[φ], decide
7. §5: "a turned two-cap belt cannot become triangles (best band off by 0.336)". RELABEL: say exactly what the support is (sweep: FLOAT; gyro_caps.py, numpy; labelled: no). Triage [F]: M: state the parameter space, exact optimum; now W: "not found in the search"
8. §6: "stretched/capped tetrahedron and octahedron give cuboctahedron, truncated tetrahedron, J7, J3, J15; cube gives box, hexagonal prism, zonohedron". RELABEL: say exactly what the support is (sweep: FLOAT; identify.py, numpy; labelled: no). Triage [F]: S: exact corner matching
9. §6 table: "icosahedron family face counts". RELABEL: say exactly what the support is. Triage [F]: S: as line 2
10. App. B: "void between two dodecahedra: volume φ³ + ½, no overlap". LEAN (Grp12): 22-plane solid = hull of D0 and D0 + u, volume 20 + 8√5, void 4√5 = (2/φ)³(φ³ + ½) (confirms φ³ + ½ at edge 1); cite.
11. §7, App. B: "nets lie flat, no faces overlapping". RELABEL: say exactly what the support is (sweep: FLOAT; nets.py, numpy; labelled: no). Triage [F/W]: 2D exact polygon separation (S) or say "checked numerically"
12. §7: "telescoping model extends to about 2.7 edges". WORDING: physical model
13. Point to check 8: "face counts, identifications and "It cannot" rest on numpy only". RELABEL: say exactly what the support is. Triage [F]: S for counts and identifications, M for the impossibility; relabel now

## 032 #55 David and Goliath  (b)

Lean: not started. — (library: CubicPairings93 `volume_pair`).

1. §3 Main theorem (i)-(iii): "power cells at λ = 3/4: Goliath (20 faces, 12 corners of degree 5, volume 7/2) and David (1/6); 2 + 6 per cell; David meets only Goliaths". RELABEL: say exactly what the support is (sweep: EXACT; exact rational computation; a written containment-plus-volume argument reduces the theorem to it; labelled: no). Triage [F]: S: rational Laguerre-cell inequalities of the A15 sites, rational FAN + insideB; the written containment-plus-volume reduction stays
2. §3: "λ = 3/4 is a flip (Cr-Cr bonds die, Si-Si born); not a switch point". RELABEL: say exactly what the support is (sweep: EXACT; census of #53, own paper; labelled: no). Triage [W/F]: cite #53 (own); bond distances are rational inequalities (F, S)
3. §4 Cor. 1: "12 Cr nearest Si(1,1,1) are Goliath + (1,1,1); David + (1,1,1) an empty Cr4 tetrahedron". RELABEL: say exactly what the support is (sweep: EXACT; exact_pairs.txt; labelled: no). Triage [F]: S: rational distances, decide
4. Table 1, §5 rock salt: "at 4 − 2√3: 6 squares, 12 hexagons, 32 corners, 48 edges, edges 2√3 − 3, volumes 137 − 78√3, 78√3 − 135". RELABEL: say exactly what the support is (sweep: EXACT; exact_pairs.py in ℚ(√3); called "proved exactly here"; labelled: no). Triage [F]: S: ℤ[√3] FAN (Packets/Exact.lean ℤ[√d]); counts satisfy Euler (checked)
5. §5 zinc blende: "λ = 1: capped regular octahedron + regular tetrahedron; edges 2√2, √3; volumes 40/3, 8/3". RELABEL: say exactly what the support is (sweep: EXACT; exact_pairs.py; "proved exactly here"; labelled: no). Triage [F]: S: exact coordinates, FAN
6. §5: "rock salt pair = RD honeycomb with four-valent corners cut to cubes at the equal-edge cut". RELABEL: say exactly what the support is (sweep: OBSERVED; asserted; labelled: no). Triage [F]: S: exact cell equality
7. §5: "each cap is a quarter of a regular tetrahedron cut from its centre; re-glued octet". RELABEL: say exactly what the support is (sweep: OBSERVED; asserted; labelled: no). Triage [F]: S: exact DISS
8. Table 1: "Weaire-Phelan, octet, CsCl rows "exact in [1, 2]"". Cite DictoNesting/CubicPairings93 `volume_pair` for the CsCl row; cite own papers for the WP and octet rows.
9. Point to check 5: "rock salt and zinc blende rows "proved exactly here" with exact_pairs.py only; two bare descriptions". WORDING: "proved exactly here" → "checked by exact computation (exact_pairs.py)"; describe the two bare rows.

## 033 #56 Sonsam and Lahdeli  (b)

Lean: not started. — (library: CcLahdeli0, CcDelilah0).

1. §3 Theorem: "twinned walk stops at −1/8, 5/24, 3/8 with the stated pieces, counts, volumes; "no stop is missed"". RELABEL: say exactly what the support is (sweep: EXACT; census engine (exact, sympy); only irreducibility is argued in writing; labelled: no). Triage [F]: M: pieces S each (rational FAN); "no stop missed": certify the cell complex constant on each open λ-interval (parametric rational Farkas certificates, Farkas5 pattern)
2. §3: "cubic octet walk has no stop between octet and cubes". RELABEL: say exactly what the support is (sweep: EXACT; census engine; labelled: no). Triage [F]: M: same method
3. §3: "bonds per piece at each stop". RELABEL: say exactly what the support is. Triage [F]: S: rational distances, decide
4. §4 Counts: "Sonsam 19/30/13, Lahdeli 12/18/8, Ian Dury 16/27/13, Blockhead 10/18/10". RELABEL: say exactly what the support is (sweep: EXACT; census data plus Euler check; labelled: no). Triage [L-partial]: Lahdeli: DictoNesting/ZT/CoreCyc/Vol/CcLahdeli0.lean (certified exact solid, 8 faces, 12 corners, in the cubic field of DictoZT/ZT.lean, at the equal-volume point); the other three F, S (all four satisfy Euler, checked)
5. §4: "Ian Dury has only cube-family angles (35.26°, 54.74°, 90°, 120°, 135°)". RELABEL: say exactly what the support is (sweep: UNCLEAR; none stated; labelled: no). Triage [F]: S: rational normals, exact cosines
6. §4: "Sonsam's 9-gon on a mirror plane; Lahdeli = Delilah's twin; each twinned piece has a mirrored cubic twin". RELABEL: say exactly what the support is (sweep: OBSERVED; asserted; labelled: no). Triage [F]: S: mirror matrices on rational data; Delilah certified in DictoNesting/C2/CoreCyc (CcDelilah0: 8 faces, 6 corners)
7. §1: "ratio search: rock salt, zinc blende same two shapes throughout; Laves classical; only twinned octet new". RELABEL: say exactly what the support is (sweep: OBSERVED; search described, arithmetic not stated; labelled: no). Triage [E]: exact parametric re-run (or F, M per family as line 1)
8. §5: "three keyings pass; K volumes floats". WORDING: marked
9. §5: "smaller keys same shapes, larger make knife edges". KEEP: already labelled in the paper (descriptive).
10. §6: "Sunstar as rock salt's keyed switch point: app solids agree to 10⁻⁷". RELABEL: say exactly what the support is (sweep: FLOAT; float comparison (the keying lemma is written); labelled: yes (tolerance given)). Triage [F]: S: exact comparison (cube ± roofs exact in ℤ[φ])
11. §7: "at λ = 3/8 Blockheads touch only Blockheads (no source)". RELABEL: say exactly what the support is (sweep: UNCLEAR; no source stated; labelled: no). Triage [F]: S: finite rational check
12. Point to check 7 (033 part): ""Proof" is a census run ("no stop is missed")". WORDING: say "by exact census"; F, M line 1

## 034 #54 One Turn Is a Gnomon  (b)

Lean: partly. Grp7 + Group 3 (`wallPole_angle`) + GoldenNumbers (tan² 72°); Table 4 dissections, Prop. 1–2 not done.

1. §2 Table 2: "rTI and jtI volumes; volumes grow strictly". LEAN (Grp7): volumes strictly grow along the 11-step chain; rTI −15/2 + 73√5/8 ≈ 12.904, jtI −3465/38 + 900√5/19 ≈ 14.734; cite and compare with Table 2.
2. §3 Thm A(i): "Cleo star, RT, M pairwise not similar; only I and I·φ³ similar". RELABEL: say exactly what the support is (sweep: EXACT; exact corner-matching test; labelled: yes ("computer-verified in exact arithmetic")). Triage [L-partial]: RT and M already differ in face count: DictoNesting/Vol/Rt.lean (30 faces, 32 corners) vs Vol/Metaxy0.lean (60 faces, 32 corners); Cleo star (not convex) F, S
3. Table 4: "pieces of a kind congruent; face counts; parts; sums to the layer; none regular". RELABEL: say exactly what the support is (sweep: EXACT; exact [S3]; floats propose the matchings; labelled: no). Triage [F]: M: DISS by orbits + GRAM
4. Table 4: "nearest classical forms (G4 ~ J9 …)". WORDING: descriptive
5. §3: "no piece kind similar to another step's kind or a station". RELABEL: say exactly what the support is (sweep: EXACT; exact [S3]; labelled: no). Triage [F]: S: exact similarity invariants (sorted squared edge ratios)
6. Corollary A: "Cleo = 2I, RT = 81I/φ², M = φ⁸I; ten neat ratios; four golden steps". LEAN (Grp7): vol RT = (81/φ²) vol I, vol M = φ⁸ vol I; cite. "Cleo = 2I": relabel.
7. Prop. 1: "23 windows, 11 single-point windows, Dharma D fits nowhere; stations invariant under 120 symmetries". RELABEL: say exactly what the support is (sweep: EXACT; float hull proposes facets, checked exactly; labelled: no (labelled exact)). Triage [F]: M: exact windows by ZP scale bounds; symmetry by decide
8. Prop. 1 proof: "Cleo star in each face cone is exactly conv(0, F, tipF)". RELABEL: say exactly what the support is (sweep: OBSERVED; asserted; labelled: no). Triage [F]: S: ZP
9. Prop. 2(i) proof: "six surviving heights: "tested at 60 digits", no closing triple (point to check 1)". RELABEL: say exactly what the support is (sweep: FLOAT; 60-digit numerics (the root isolation is exact); labelled: no; the proposition is labelled "exact"). Triage [F]: M: exact sign certificates for algebraic numbers (root isolation by rational bounds, as DictoZT/ZT.lean `root_mem`); until then W: "checked at 60 digits", drop "exact"
10. Prop. 2(ii): "golden polars' apex edges close in no combination (nearest miss 0.51°)". RELABEL: say exactly what the support is (sweep: UNCLEAR; decimal angles; whether the decision is exact is not said; labelled: no). Triage [F]: S: finite integer combinations; rigorous interval or exact cosine signs; until then W
11. Thm B(iv): "dent poles ≈ 37.38° from the hexagon direction". LEAN (Group 3): `wallPole_angle` = ε exactly (wall poles are five-fold axes, |p|² = 10 − 2√5 = (4 sin 36°)²; hexagon pole 2√3/φ²); cite.
12. §5: "Tricap placement: corners on the Unborn and the cube; dents inside the icosahedron, pairwise apart". RELABEL: say exactly what the support is (sweep: EXACT; exact [S2]; labelled: no). Triage [F]: S: ZP (the Unborn is exact in DictoNesting/GoldenSplit48.lean)
13. Remarks: "Tricap polar edges in ratio 1 : tan 72°". LEAN (GoldenNumbers): tan² 72° = 5 + 2√5; cite.

## 035 #58 From the Octet to Every Stacking (survey)  (b)

Lean: not needed. — (survey; wording only).

1. throughout: "every "Precisely (#NN)" statement (#47-#57)". WORDING: survey: cite each; no Lean for #47-#57 yet
2. §1: "Polyhedraverse: a slightly irregular truncated octahedron still filled space". WORDING: app play: say so
3. §1: "gaps filled with bi- and tridiminished icosahedra". WORDING: app play
4. §2: "ball-touching range ends exactly at Pauling's limits". RELABEL: say exactly what the support is. Triage [F/W]: exact radius-ratio identities (F, S); not in any "Precisely" box: W now (point to check 9)

## 036 #60 DICTO Janus c/h Pyrochlore  (b)

Lean: not started. —.

1. §2a Locality: "every corner within squared distance 11/32 of its site". RELABEL: say exactly what the support is (sweep: EXACT; #57 engine (rational arithmetic); labelled: no). Triage [F]: S: rational, per piece type, decide
2. §2a: "a layer symmetry carries every piece and half onto its pure counterpart 384/384; congruent at 12 weights 768/768". RELABEL: say exactly what the support is (sweep: EXACT; engine; this is the whole "Proof"; labelled: no). Triage [F]: M: rational checks; for all weights a piecewise argument in λ (as 033 line 1); now W: "at 12 weights"
3. §4: "3C stops ±3/8, ±1/4; holes 23√2/96; 2H stop list". RELABEL: say exactly what the support is (sweep: EXACT; engine; labelled: no). Triage [F]: M: walk events as 033
4. §4: "regular pyrochlore tetrahedra are exact pieces only on cubic layers". WORDING: general claim from the 2H run: restrict to "on 2H" or prove (F, M by locality)
5. §2: "4H Janus volumes 0.346, 0.325; 0.339 cubic, 0.332 hexagonal (float division)". RELABEL: say exactly what the support is (sweep: UNCLEAR; decimals; halves.py is "float division"; labelled: no). Triage [F]: S: give the exact rationals
6. §3: "every corner in exactly two tetrahedra (checked 3C, 2H, 4H, 6H)". RELABEL: say exactly what the support is (sweep: EXACT; checked for 3C, 2H, 4H, 6H only; labelled: yes (names the four)). Triage [F]: M: locality window (a corner sees finitely many layers) + 2ᵏ letter cases by decide, as NeighbourRule/Window.lean does for c/h diamond; now W: name the four
7. §3: "the two empty holes are exactly the network's open spaces". WORDING: define or drop
8. Point to check 7 (036 part): ""Proof" = engine run (384/384); general "every corner" from four stackings". WORDING: lines 2 and 6

## 037 #61 The Swap Rule  (b)

Lean: not started. —.

1. §3 Theorem / §5: "s ≥ ½: every piece = pure lower half + pure upper half (1070 Farkas certificates; domination arguments not given)". RELABEL: say exactly what the support is (sweep: EXACT; 1070 Farkas certificates. "Lateral and vertical domination arguments reduce the outside holes to finite lists": not given; labelled: no). Triage [F/W]: F, H: port the rational Farkas certificates (Farkas5 `zfarkas` pattern) and formalise the reduction; W now: write the lateral and vertical domination arguments (point to check 4)
2. §3: "weight range contains the whole cubic walk for s ≥ ½ and every stacking's for s ≥ 1". RELABEL: say exactly what the support is (sweep: OBSERVED; asserted; labelled: no). Triage [F]: S: inequality between the bisector bounds; write it
3. Cor. 2: "s ≥ 1 far halves equal (38 certificates); ½ ≤ s < 1 the c far half is a proper part (interior points, concave cutting function)". RELABEL: say exactly what the support is (sweep: EXACT; certificates; labelled: no). Triage [F]: M: certificates + explicit points
4. Cor. 3: "octahedral volumes exactly 4 : 5 : 6 on 5/24 < λ < 3/8". RELABEL: say exactly what the support is (sweep: UNCLEAR; reasoning given only "near the end of the walk"; labelled: no). Triage [F/W]: F, M: piecewise-polynomial volumes in λ, identity on each piece; W now: argued only near the end of the walk
5. §4 map: "Swap Rule at every spacing tested (15/16 to ¼), stackings ≤ 6 layers". WORDING: say "at the tested spacings, up to six layers" (partly said)
6. Fig. 1: "Ganesha part volumes 0.058005, 0.196269". RELABEL: say exactly what the support is (sweep: FLOAT; decimals; labelled: no). Triage [F]: S: exact values
7. §5 Sharpness: "halves fail at s = 2/5 and above U(s); 4992/4992". RELABEL: say exactly what the support is (sweep: EXACT; engine; labelled: no). Triage [F]: S: one explicit exact counterexample each
8. Thm 2: "¼ ≤ s < ½: V = A(t) + B(t′) (1706 certificates); "the bound ¼ is exact"". X: certificates F, H; X: failure shown only at s = 1/5, so "the bound ¼ is exact" is unsupported: say "fails at s = 1/5" or prove failure for all s < ¼ (F, M)
9. §5 Range: "bounds λ₋ and U from bisector sums, four cases, symbolic, not shown". WORDING: write the four cases (then F, S)

## 038 #64 The Swap Rule in Crystals  (b)

Lean: not started. —.

1. §3 Theorem: "four families, stackings ≤ 6 layers: volume fixed by 4 layers (6 for Laves foot); Swap Rule 299/299". RELABEL: say exactly what the support is (sweep: EXACT; exact walks; locality "0 clashes" over the finite set only; labelled: no). Triage [F]: M: finite set of words, rational certificates, decide
2. Thm (2): "rock salt, CdI₂: rule of halves in full". RELABEL: say exactly what the support is (sweep: EXACT; polynomial comparison; labelled: no). Triage [F]: M: polynomial comparison per piece
3. Thm (3): "zinc blende: balls 40, second atoms 34 of 43 windows keep halves; 4 of 43 holes fixed mixtures". RELABEL: say exactly what the support is (sweep: EXACT; exact; labelled: no). Triage [F]: M
4. Thm (4): "Laves −11/32 < λ < 17/96: every Laves stacking cut into the same pieces (≤ 6 layers)". RELABEL: say exactly what the support is (sweep: EXACT; exact, ≤ 6 layers; labelled: no). Triage [F]: M; "every" only with the locality lemma of line 5
5. §2, §5: "Laves network on every stacking: icosahedral neighbourhoods, squared distances ¼, 11/32, 3/8, next ≥ 31/96; MgCu₂, MgZn₂". RELABEL: say exactly what the support is (sweep: EXACT; "checked exactly", up to six layers; labelled: no). Triage [F]: M: locality window (neighbours within a bounded distance fixed by finitely many letters) + cases by decide, as NeighbourRule/Window.lean and StackingGeometry.lean do for the c/h diamond stackings
6. Abstract, §8, title: ""prove, exactly, that the Swap Rule holds … on every stacking"; theorem covers ≤ 6 layers". X: fix: "on every stacking of up to six layers" (or prove the locality lemma, line 5) (point to check 2)
7. §4: "the Swap Rule outlasts the halves because each volume is a sum of one share per layer". WORDING: label as explanation, not proof

## 039 #63 The White Queen 600-cell  (b)

Lean: not started. —.

1. §3: "62 patterns (9/17/21/15); largest slices 132/142/144/144 vertices; V/E/F appendix (float hulls, exact face checks)". RELABEL: say exactly what the support is (sweep: EXACT; float hulls with exact face checks; the one-pattern-per-gap lemma is written; labelled: no). Triage [F]: H: one FAN certificate per slice (62, ℤ[φ]); the one-pattern-per-gap lemma is written
2. §4 Theorem: "exactly twelve of the 62 slice patterns are all triangles". RELABEL: say exactly what the support is (sweep: EXACT; enumeration only; labelled: no). Triage [F]: M given the slice certificates: face sizes by decide (point to check 6)
3. §3: "1636 four-sided faces, 46 squares, 104 kites with 104 symmetric cells". RELABEL: say exactly what the support is (sweep: EXACT; "checked exactly"; labelled: no). Triage [F]: M: same data
4. §5: "shadow counts (42/80; 52, 60 + 20; 56, 84 + 12; 44, 72 + 6)". RELABEL: say exactly what the support is (sweep: EXACT; exact modules; labelled: no). Triage [F]: M: projected hulls in ℤ[φ]
5. §6 Halves: "front cells fill the shadow exactly once (projected volumes add up)". RELABEL: say exactly what the support is (sweep: EXACT; projected volumes add up, exact; labelled: no). Triage [F/W]: volume equality does not exclude overlap: add pairwise separation (F, H); W now: "projected volumes add up exactly" (point to check 6)
6. §6 table: "front/back/side-on counts; front piece kinds 7/22/33/20". RELABEL: say exactly what the support is (sweep: EXACT; exact; labelled: no). Triage [F]: M
7. §6 turnings: "14 moments, 20 patterns; 300/298/294 front cells; accounts for every view". RELABEL: say exactly what the support is (sweep: EXACT; exact ℚ(√5); labelled: no). Triage [F]: M
8. §6 Cleo shells: "15 shells; each shell's cells share six edge lengths in perspective". RELABEL: say exactly what the support is (sweep: EXACT; exact; labelled: no). Triage [F]: M: exact perspective images in ℚ(√5)
9. §6 RCP: "16 face-step shells 1, 4, 12, …, 1". RELABEL: say exactly what the support is (sweep: EXACT; schlegel_shells.py; labelled: no). Triage [F]: S: breadth-first layers of the 600 cells' adjacency graph, decide (600-cell data as DehnHadwiger/DH11Cell600Defs.lean)
10. §6: ""in 31 layers of height from a cell" (no support)". RELABEL: say exactly what the support is (sweep: OBSERVED; none stated; labelled: no). Triage [F]: S: distinct heights of the corners along a cell axis, decide
11. §7: "Fallen Humpty non-convex, dihedrals 81.75°-243.20° (from #62)". RELABEL: say exactly what the support is (sweep: UNCLEAR; from #62 data; arithmetic not stated; labelled: no). Triage [F]: S: exact normals; a reflex edge as non-convexity witness
12. Conclusion: ""a complete, proved atlas"". WORDING: say "a complete atlas, enumerated by exact computation" until the F lines are done (point to check 6)

## 040 #65 The Red Queen 120-cell  (b)

Lean: partly. Rec040 (§2); §3 shadows, §5 spike, §6 atlas and polars not done.

1. §2: "120-cell from the White Queen: corners = her 600 cell centres; 1200 edges, 720 pentagons, 120 dodecahedra". LEAN (Rec040): `rq_corners`, `rq_edge_iff`, `rq_degree`, `rq_edges`, `rq_pentagon`, `rq_pentagon_inj`, `rq_cell`, `rq_cell_inj`; WORDING: "checked exactly (13 of 13 checks)" → "proved in Lean (Rec040)".
2. §2 Layers: "600 corners in fifteen layers 20,20,30,60,... = Cleo shells". LEAN (Rec040): `rq_corner_layers`; cite, and say the layers are grouped by height along one White Queen corner (the axis of one cell).
3. §2: "120 cells in nine layers, each one kind in the perspective view". WORDING: the counts 1, 12, 20, 12, 30, 12, 20, 12, 1 are now proved (`rq_cell_layers`); "each one kind in the perspective view" stays a description of Fig. 1.
4. §2: "the two cores exchange one for one". WORDING: say how the pairing is read (from the drawing); not a theorem
5. §2 How it closes: "perspective pieces close with no gaps or overlaps, slightly bent". WORDING: true of any Schlegel-type projection of a polytope's boundary; say so and cite, not "we see"
6. §2: "3 dodecahedra fill 349.7°, gap 10.3°; 5 tetrahedra leave 7.36°". WORDING: classical; add exact forms: 2π − 3(π − arctan 2) and 2π − 5 arccos(1/3)
7. §3 Main theorem (p3a-1): "five pyramids are perspective cores; shadow edge² ratios 3/8, 1/2, 3/4, (5+√5)/8, (9+3√5)/8". RELABEL: say exactly what the support is (sweep: EXACT-COMPUTED; "Proof": exact build and projection, "All ten cases agree exactly (10 of 10)"; labelled: no (called Theorem and Proof)). Triage [F, M]: explicit ℚ(√5) 4D coordinates, central projection is a rational map; ten cases by decide +kernel with the DictoNesting ℤ[φ] tools (Basic, Generic). Until then: "checked exactly (10 cases)", not "Proof"
8. §5: "{5/2,5,3}: spike side edge exactly φ × base edge; twelve spikes cast the dodecahedron pyramids". RELABEL: say exactly what the support is (sweep: EXACT-COMPUTED; "checked exactly"; labelled: partly (says "checked")). Triage [F, S]: squared distances of explicit ℤ[φ] points, decide
9. §6 (p3a-1): "one pattern per gap, so the slice list is complete". WORDING: the lemma (section type constant between consecutive vertex heights) is classical convex geometry: state and cite it; then one cut per gap suffices and the three sample heights are a control
10. §6 Atlas: "124 slice patterns (31,45,33,15) with face and vertex ranges". RELABEL: say exactly what the support is (sweep: EXACT-COMPUTED; exact slicing in Q(√5) plus 17 atlas checks; labelled: no). Triage [E]: exact slicing in ℚ(√5) at one height per gap, archived output; Lean would be H
11. §6: "cell-first slices pass through rhombicosidodecahedron, TI, TD, icosidodecahedron; dodecahedra her only all-pentagon slices". RELABEL: say exactly what the support is (sweep: EXACT-COMPUTED; exact slices; labelled: no). Triage [E]: same exact slicing run
12. §6 Shadows: "four shadows, each filled exactly once by front cells and once by back cells". RELABEL: say exactly what the support is (sweep: EXACT-COMPUTED; "exact volume"; labelled: no). Triage [E]: exact projected-cell volume sums plus exact overlap test in ℚ(√5)
13. §6: "each shadow is the polar of the White Queen's middle slice (and conversely)". RELABEL: say exactly what the support is (sweep: EXACT-COMPUTED; among the 17 checks; labelled: no). Triage [F, M]: DictoNesting/Polar.lean `polar_eq_smul` with fan certificates of both 3D solids, as in PolarPairs/*
14. §6: "every non-pentagon face is a side-on cell seen flat". WORDING: observation from the projection; say so
15. p3a-2: "#66 labels #65's pyramids "proved" but #65's support is exact computation". No change here: the fix belonged to #66, released as v3.
16. (from CORRECTIONS.md) WORDING (CORRECTIONS 20 Dec): regularity stated as congruence (all distances, factor 2 − φ).

## 045 #70 Real Materials II  (b)

Lean: not needed. — (published data; wording only).

1. §3: "entropy about 90% of the law's form (55:6, Mau-Huse)". KEEP: already labelled in the paper (ratio of published numbers; already "form only").
2. §4 table: "nearest shares 0.78, 0.39, 0.70; margin changes per GPa". KEEP: already labelled in the paper (first-order fit to published data; already marked).
3. §4: "Si margin over 6H closes near 8 GPa, Ge 24-50 GPa". KEEP: already labelled in the paper (first order; already marked).
4. Abstract (p3a-8): "Si and Ge tilt "mainly through the farther term"". X: true for Si (nearest share 0.39) only; Ge 0.70: "in silicon mainly through the farther term, in germanium through the nearest"

## 050 #85 Eccentric Pieces  (b)

Lean: not started. —.

1. §4 Thm (d) (p3b-4): "at t=φ, α=α′: open at step three iff δ ≤ 128.17°, every step iff δ ≤ 112.20°". WORDING: bounds are bisection roots (10⁻¹⁰) and monotonicity is proved for step two only: "numerically, the bounds are ..."; Lean would need monotone trig inequalities (H)
2. §4: "cut-back stops two spikes where β=0; faces through e then coplanar". RELABEL: say exactly what the support is (sweep: OBSERVED; asserted, no argument; labelled: no). Triage [F, S]: at β = 0 the faces are coplanar by definition of β; write the two-line argument
3. Abstract/§5: "δmin ≤ 120° sorts growth; 120° separates exactly". WORDING: already partly marked; "in the 44 runs", drop "exactly"
4. §5 Table 2: "full spikes at step 2 in 14 shapes, none in 30; open-for-ever split". RELABEL: say exactly what the support is (sweep: FLOAT; runs; open-for-ever bound proved only for α=α′; labelled: no). Triage [E]: rerun the valley test in exact ℚ(√5)/algebraic arithmetic
5. §2 Table 1: "dihedral angles to 0.01°; edge counts by δ". RELABEL: say exactly what the support is (sweep: FLOAT; valley_law.py, float64, δ checked to 10⁻⁹; labelled: no). Triage [E]: exact cosines for the seven pieces (could be F, S per piece)
6. §1, §8: "pieces keep growing because of sharp edges; symmetry plays no part". WORDING: "in our runs"; theorem covers valleys only
7. §6 Lahdeli: "36 step-two spikes full, ×2.31; exactly 12 full at step three". RELABEL: say exactly what the support is. Triage [E]: exact rerun of the valley run
8. §6 Samson/Triskelion (p3b-5): "at 4×90° = 360° full spikes just touch; Samson keeps all 24; Triskelion +39%". RELABEL: say exactly what the support is (sweep: FLOAT; float64 test at an exact touching case; labelled: no). Triage [E]: exact touching case must be decided in exact arithmetic, not float64 separating axes
9. §6 Chucky (p3b-5): "15 valleys of exactly 120° take both spikes (β2=0); 42 of 60; +44%". RELABEL: say exactly what the support is (sweep: FLOAT; float64 run at an exact β=0 boundary; labelled: no). Triage [E]: β2 = 0 boundary: exact recheck
10. §6 Wedge, Fang: "Wedge grows most after Kagemusha; Fang 12 full, +37%". RELABEL: say exactly what the support is (sweep: FLOAT; valley runs; labelled: no). Triage [E]: exact rerun
11. §6 Kagemusha: "edge classes, β2 = +15.25°, −11.91°, β3 = −48.19°; 60%/93%". RELABEL: say exactly what the support is. Triage [E]: exact angles and volumes
12. §6 Kagemusha: "grows most of all at t=φ (×1.79)". WORDING: "of the pieces run"
13. §6 notches: "both pieces outside the solid, clear of every other piece". RELABEL: say exactly what the support is (sweep: FLOAT; kagemusha_variants.py, float64; labelled: no). Triage [E]: exact separation test
14. Table 5 (p3b-5): "every surface Euler characteristic 2; volumes add up exactly". X: float64 runs: "to 10⁻¹⁴"; Euler characteristic can be rechecked exactly (E)
15. §6-8 (p3b-5): "Kuwagata at t=2 stops (×1.000000000); reaches a finished form". WORDING: "step three adds nothing within 10⁻⁹"; stopping for ever not shown
16. Table 5: "Maedate grows most at t=2, keeps growing; Kuwagata largest at φ". WORDING: "over three steps"
17. Table 6: "sloping bases needed at 31 valleys, usable at one; no convex piece stops". RELABEL: say exactly what the support is (sweep: FLOAT; sloping_six.py; volumes to 10⁻¹⁴; labelled: no). Triage [E]: exact rerun; "no convex piece stops" is then a finite-run statement (W)

## 052 #44 Aristotle's Pyramid  (b)

Lean: done. Aristotle44 (library) + Grp51.

1. §3 Cor. 3 (p3b-11): "Antonius exactly 4 × Cleo-Icos; rhombohedron 6 ×". LEAN: Aristotle44 `antonius_eq`, `rhombo_eq`; Grp51 `antonius_antiprism` (trigonal antiprism); cite.
2. §5 Table 2: "icosahedron + 6 roofs = octahedron; icosahedral octet density (175 − 75√5)/12". LEAN (Grp51): icosahedron + 6 roofs = octahedron (cite Mix057.octa_decomp); density (175 − 75√5)/12 per cell (octet lattice a classical input); cite.
3. §5 Table 2: "dodecahedra with Dogstars take (5+√5)/8". LEAN: Frustruus132 `d0_volume`; Grp51 density (5 + √5)/8 per cell (cube lattice a classical input); cite.
4. §4 (p3b-11): ""every statement above is proved"". WORDING: "every statement proved" holds with these citations; write the densities "per cell".

## 053 #31 The DICTO Ogdoecontahedron  (b)

Lean: partly. Grp7 + Rec071 (symmetry) + Grp5 (five cubes); §5 networks, §6 searches not done.

1. §1: "reversed chain dodecahedron ⊂ ... ⊂ dodecahedron φ³; all classical except OG". RELABEL: say exactly what the support is (sweep: EXACT-COMPUTED; reciprocated "exactly in ℚ(√5)" (polar.py); labelled: no). Triage [L-partial]: DictoNesting/Cycle/Steps.lean (fourteen-station cycle, each step as solids with contact counts) and PolarPairs/HO.lean `polar_eq`: "polar stH = (ev (2, -1) / 38988) • stO" (o = the OG); with Polar.lean `polar_anti` the reversed chain follows; missing: the composed statement (F, S)
2. §1: "turning each layer's pieces over closes no layer". RELABEL: say exactly what the support is (sweep: UNCLEAR; companion paper; flip.py; arithmetic not stated; labelled: no). Triage [E]: exact flip.py run
3. §2: "80 faces, 102 corners, 180 edges; two edge lengths; kite angles; 90 corners on radius 2/3". LEAN (Grp7): 20 regular hexagons + 60 kites, valences 12/30/60, 180 edges, radii; cite (with St_o, CcOgdoecontahedron0).
4. §2: "volume (−1000 + 1240√5)/1539; no insphere, no midsphere; convex, centrally symmetric, full icosahedral symmetry". LEAN: volume (1240√5 − 1000)/1539, face distances (no insphere), edge distances (no midsphere), central symmetry (Grp7, CcOgdoecontahedron0 `volume_eq`); full icosahedral symmetry (Rec071: 60 exact rotations `rot_bij` and inversion `neg_maps`); cite.
5. §2: "two dihedral angles (float) 156.20°, 156.72°". LEAN (Grp7): the two dihedrals 156.20°, 156.72° exactly; give the exact cosines and cite.
6. Abstract, §2: "OG = pentakis dodecahedron with 20 corners cut at TI's hexagon planes". RELABEL: say exactly what the support is (sweep: EXACT-COMPUTED; exact coordinates; Hecatodihedron paper v2; labelled: no). Triage [F, S]: faceSolid equality in ℤ[φ] (Basic/Hull)
7. §3: "90 corners on the icosidodecahedron's sphere, 30 its own; hexagons hold its triangles; kites in pentakis faces". RELABEL: say exactly what the support is (sweep: EXACT-COMPUTED; exact ℚ(√5); labelled: no). Triage [F, S]: exact squared norms and plane membership, decide
8. §4: "face arrangement is the dual of L0(D)". RELABEL: say exactly what the support is (sweep: EXACT-COMPUTED; exact isomorphism search with controls; Antiprism itself not run; labelled: no). Triage [E]: exact graph isomorphism; Lean possible (decide on an explicit bijection, M)
9. §5 (p3b-10): "diamond network: no overlap, only full-hexagon joints". RELABEL: say exactly what the support is (sweep: EXACT-COMPUTED; exact test on 60 sites (1,770 pairs), then said of the whole network; labelled: no). Triage [F, M]: translation invariance reduces to a finite neighbour set; exact separation certificates (DictoStacking pattern); now "checked on 60 sites"
10. §5: "second network fits with no overlap, touches only on hexagons; bcc with 8 neighbours". RELABEL: say exactly what the support is (sweep: OBSERVED; no test stated; labelled: no). Triage [E]: no test stated; run the exact test
11. Abstract, §5: "bcc packing fills (9225 − 3915√5)/608". The volume is in Lean (Grp7); the bcc density is that volume ÷ the bcc cell: state the arithmetic.
12. §5: "denser lattice packing 0.789260, 12 neighbours". WORDING: already "not proved densest": "best found"
13. §6: "lift scale 171; perpendicular radius 116; fits after nine inflations". RELABEL: say exactly what the support is (sweep: UNCLEAR; bridge.py; arithmetic not stated; labelled: no). Triage [E]: exact bridge.py rerun
14. §6: "60 corners at 16.47° vs Bergman 20.08°, Tsai 17.78°". WORDING: numerical comparison suffices; give exact cosine
15. §6: "no corner angle from golden-rhombus or Penrose angles with ≤ 6 tiles". RELABEL: say exactly what the support is (sweep: UNCLEAR; search; arithmetic not stated; labelled: no). Triage [E]: finite search with exact angle arithmetic
16. §6 (p3b-9): "so neither a patch nor a cluster of the canonical quasicrystal". WORDING: "of the lattice and window tested"; reconcile with "fits after nine inflations"
17. §6: "20 hexagon directions contain exactly five inscribed cubes". LEAN (Grp5, record 024): exactly five cubes among the 20 hexagon directions (exact ℤ[φ]); cite.
18. §8: "one cut per five-fold corner gives rectified TI; 90 corners = TI edge midpoints". LEAN (Grp7, record 009): the OG's 90 corners = TI edge midpoints; cite. "One cut per five-fold corner gives rectified TI": relabel.
19. Abstract/§2 (p3b-9): "20 corners "three-fold" vs "six-fold"". X (point 9): the same 20 corners are "20 three-fold corners" in the Abstract and "20 six-fold corners" in §2: use one name in both places.
20. p3b-8: "OG "full icosahedral symmetry" (053) vs "pyritohedral" (056)". No change here: 053's "full icosahedral" is right (Rec071 proves it); the fix is in 056.
21. §8 (p3b-12): "forbidden ball name". X (point 12): §8 uses the forbidden ball name: write "truncated icosahedron".

## 056 #37a The DICTO Ogdoecontahedron on the Gyrated Octet  (b)

Lean: partly. Grp51 (DBT, OTT); §2 joint hexagon, §3, §5, §6 packing, §7 density, §8 not done.

1. §2: "joint hexagon (7 − 3√5)/2 of the face; twin = OG turned 60°; wedge cosine (7 − 36√5)/109". RELABEL: say exactly what the support is (sweep: EXACT-COMPUTED; check.py, twin.py, exact; labelled: no). Triage [F, S]: ℤ[φ] areas and normals, decide
2. §2 (p3b-8): ""the OG, a pyritohedral solid, has no mirror plane perpendicular to a three-fold axis"". X: "the OG, a pyritohedral solid, has no mirror plane perpendicular to a three-fold axis" → "the OG has no mirror plane perpendicular to a three-fold axis" (true of Ih too); the OG is icosahedral (Rec071 `rot_bij`, `neg_maps`); the octet keeps only its pyritohedral subgroup.
3. §3: "caps (277 − 79√5)/1539, chiral 4+4; twin cap mirror-symmetric (554 − 158√5)/1539". RELABEL: say exactly what the support is (sweep: EXACT-COMPUTED; kit.py, hand.py, exact; labelled: no). Triage [F, S]: VolZ volumes; chirality by exact symmetry test
4. §4: "octet middle piece fails at a twin layer; stars no longer face". KEEP: already labelled in the paper (float, marked).
5. §4: "Mg one solid, mirror-symmetric, overlaps nothing". RELABEL: say exactly what the support is (sweep: FLOAT; float check against 43 pieces; labelled: yes). Triage [E]: exact overlap test against the 43 pieces
6. Abstract, §4 (p3b-10): "Penrose-core kit fills every stacking with three added shapes". RELABEL: say exactly what the support is (sweep: EXACT-COMPUTED; exact sums for three stackings round one layer, then generalised; labelled: partly (one-solid check is float)). Triage [F, M]: local-window argument as DictoStacking/Stacking.lean `turned_cover`/`turned_disjoint` + three window checks; now "checked on three stackings"
7. §5: "OCD Stella fills 77.44% of the octahedron; joint triangle 2× hexagon; twin = Stella turned 60°". RELABEL: say exactly what the support is (sweep: EXACT-COMPUTED; stella_twin_exact.py; labelled: no). Triage [L-partial]: CoreCyc/Vol/CcOcdStella0.lean `volume_eq` proves the volume of a scaled OCD Stella; missing: scale identification, octahedron ratio, twin (F, S)
8. §5: "envelope corners poke 0.0909; twin envelopes overlap ≈ 0.0175". KEEP: already labelled in the paper (float, marked).
9. §5, Abstract: "Jewel packing does not twin; Jewel solid twins like the OG". RELABEL: say exactly what the support is (sweep: FLOAT; ray-parity sampling; float check; labelled: yes). Triage [E]: exact rerun of ray-parity sampling as exact volume
10. §6: "DBT 30 corners, 60 edges, 32 faces; volume; D3d; 36 OG corners touch". LEAN (Grp51): DBT = triacontahedron cut by x + y + z = ±2φ; 30 corners, 32 faces, 60 edges, face kinds, volume, full symmetry group D3d (12) (the step "an isometry fixing the centre is linear" is stated, not formalised); cite. 36 OG corners touching: relabel.
11. §6 (p3b-10): "no DBT overlaps another; DBTs fill 55.02%". RELABEL: say exactly what the support is (sweep: EXACT-COMPUTED; exact separating planes for 56 neighbours; labelled: no). Triage [F, M]: periodic packing: finite neighbour bound + exact separating planes (56 neighbours now)
12. §7: "OTT 24 corners, 38 faces; volume; Th; true twin; 52.89%". LEAN (Grp51): OTT = triacontahedron ∩ octahedron; 24 corners, 38 faces, volume, Th (24); cite. Twin and 52.89%: relabel.
13. §7: "OTT face triangle has the Stella joint triangle's corners". RELABEL: say exactly what the support is (sweep: FLOAT; float check; labelled: yes). Triage [F, S]: exact point equality
14. §7: "size sweep touching at φ²/3; 48 corners; 62.44%". KEEP: already labelled in the paper (float, marked).
15. §7: "lattice packings 0.906282 (OTT), 0.828621 (DBT)". KEEP: already labelled in the paper (lower bounds, marked).
16. §8: "each solid plus one fill shape fills space; one shape throughout". RELABEL: say exactly what the support is (sweep: EXACT-COMPUTED; exact volumes and isometries for the 6, 6 and 8 pieces round the central solid; labelled: partly (one-solid check is float)). Triage [F, M]: exact isometries of the pieces round the centre (S) + periodic fill (M)
17. §8: "F2, F3 left and right; piece has no mirror symmetry". RELABEL: say exactly what the support is (sweep: FLOAT; float check; labelled: yes). Triage [F, S]: exact symmetry test
18. (from CORRECTIONS.md) LEAN (Grp51): five-fold corners lie on the octahedron edges; cite.

## 063 #95 Pentagons for the Kites  (b)

Lean: partly. Rec063 (Thm 1, Thm 2, §4 offsets, Bull-horns third); kits, families, packing not done.

1. §2 Thm 1: "cut removes only the 12 off-sphere corners; stars become regular pentagons; the 90 corners are the edge midpoints of a regular truncated icosahedron". LEAN (Rec063): `cutOG_eq_og_inter`, tips = the 12 off-sphere corners, `penta_regular` (side 2/9, diagonal 2φ/9), `cog_corner_eq_ti_mid` / `mu_bij` (90 corners = (√5 − 1)·rotZ(edge midpoints) of the regular TI, edge 4/(9φ) at paper scale); Theorem 1 may stay a theorem, cite.
2. §2: "98.35% volume; triangle side 0.2379; angles 55.7/62.2; edge ratio 1.07047". LEAN/exact (Rec063): vol cut OG (584√5 − 480)/729, vol OG (1240√5 − 1000)/1539, ratio (1963 − 7√5)/1980 ≈ 0.983509; edge ratio √3/φ; triangle legs √3(√5 − 1)/9 ≈ 0.2379 (apex/base cosines exact, not separately in Lean: say so); give the exact forms.
3. §2: "all-equal-edge version: Ih, flat faces, hexagon angles 124.72/115.28, two spheres ratio 1.0058 (residual 1e-6)". KEEP: already labelled in the paper (Certified existence of the solution of the polynomial system in a small box by KRAW (YantraCert route). Planarity and the angles then follow inside the box. Already marked numerical, so the wording is fine until then.).
4. §2: ""Regular hexagons and equilateral triangles never occur together here"". RELABEL: say exactly what the support is (sweep: OBSERVED; asserted; labelled: no). Triage [F-M]: The impossibility is an inconsistent algebraic system on the one-parameter OG cut family. Prove it by an exact elimination (resultant) checked by `linear_combination`. Until then, W: "do not occur together in this family (computed)".
5. Thm 2 proof: ""Neither angle equals any k*pi/n" (n <= 30)". LEAN (Rec063): `tp_not_kpi_div_n`, `hex_not_kpi_div_n` (for ALL n); replace the "n ≤ 30" proof by the integrality method and cite.
6. §2; abstract: ""best density 0.776244"; 12 neighbours (10 hexagons, 2 triangles)". WORDING: Local search plus a coefficient bound of 4 is not an optimality proof. Write "best lattice packing found (299 local searches)". The abstract must not say "best". E if ever wanted: a certified global lattice-packing search in the style of Betke-Henk.
7. §3: "chiral one-parameter family with truncated-triangle hexagons; convex at least to 0.114/0.343 (faces flat to 1e-9)". KEEP: already labelled in the paper (Exact parametrisation: solve the planarity conditions symbolically in the parameter, then check convexity by exact sign conditions at the end values. Afterwards F-M with KRAW along the family. Already marked numerical.).
8. §3: "triangles become scalene, so truncated-triangle hexagons and equilateral triangles never occur together". WORDING: "In the family as computed". Follows once the exact parametrisation (line above) exists.
9. §4: "octet kit closes with four shapes and one mirror pair; volumes; no overlap; corner piece achiral (Manifold float booleans)". KEEP: already labelled in the paper (Exact polyhedral booleans in Q(sqrt5), with exact volumes and separating planes. Afterwards F-H (a tiling proof in the style of GET/Tiling). Already marked float.).
10. §4: "pentagons turned 36 deg, 0.206 apart, offset sideways 0.350". LEAN (Rec063): pentagons point-reflected through the edge midpoint (half turn ≡ 36° mod 72°); g² = (290 − 122√5)/405, w² = (10 − 2√5)/45; `offset_eq_tipRadius`; cite (also for 074 §3).
11. §4 gyrated octet: "twin connector 0.015495 is its own mirror; 168/171 connectors; twin pieces 0.07707, 0.4059; no overlap". RELABEL: say exactly what the support is (sweep: UNCLEAR; "a direct test", method not restated; labelled: no). Triage [E]: Rerun the "direct test" in exact arithmetic (mirror congruence, volumes by VOLZ, separating planes) and name the method in the paper.
12. §4 gyrated octet: ""Any stacking of octet and twin layers closes with seven shapes, ten with mirrors"". RELABEL: say exactly what the support is (sweep: UNCLEAR; tests on four- and five-layer stacks; labelled: no). Triage [F-M]: A locality (window) argument: each piece depends only on the letters of the adjacent layers, and the finite context list is checked exactly (the pattern of DictoStacking.TwoSided `window` and ContactCount `vals_eq`). Until then, W: "on all four- and five-layer stackings tested".
13. §4 Bull-horns: "adaptor volume 0.118230 "exactly one third of a copy's gap"; one solid; fills with two shapes 76.16/23.84". LEAN (Rec063): `adaptor_third` (exactly one third of a copy's gap), value (992 − 328√5)/2187 ≈ 0.118230; cite. The bite decomposition is an exact Python check only: say so. The two-shape filling: relabel.
14. §4 pyrochlore: "each copy inside its TO, touches 8 hexagons; 75.43%; rings 2.2898, squares 1.7914; four shapes fill (Manifold)". KEEP: already labelled in the paper (Exact booleans and volumes. Already marked float.).
15. §4 pyrochlore: "thin twisted hexagonal connector at each joint makes every join face to face". RELABEL: say exactly what the support is (sweep: OBSERVED; asserted; no check or volume; labelled: no). Triage [E]: No check and no volume is given. Compute the connector exactly and reconcile it with "Four shapes fill space" (a connector is a fifth shape unless it is part of one of the four). Until then, W.
16. point 3: "hexagons as truncated triangles "possible only in a chiral family"". WORDING: The impossibility is argued with all mirrors kept, and the family was found numerically under the 60 rotations. Write "with full Ih symmetry impossible; under the rotation group alone we found a chiral family (numerical)". Qualify the novelty table and "(3) a new kind of joint" with "in the sources checked".

## 066 #101 Held by Shape Alone  (b)

Lean: done. Rec066 (exact ℤ[φ] Farkas certificates).

1. Prop 2: "every interior Admiral Cap and icosahedron locked against small slides/twists; 18 pyramids locked, 4 free (LP)". LEAN (Rec066): 21/21 interior caps, 3/3 icosahedra, 18 face pyramids locked (`locked_of_chk`, exact ℤ[φ] Farkas certificates); 4 free (p012, p042, p050, p057) by exact exit motions; cite. WORDING: "each of the 21 interior caps and 3 icosahedra tested (outer ring not tested)"; exact certificates, not float LP.
2. §3; §4: "slides alone = slides with twists; calibration: Dyskin's 21 blocks locked, every cube free". LEAN (Rec066): every locked piece also slide-locked, every free one free by a pure slide; calibration Dyskin 21/21 locked, 12/12 cubes free; cite.
3. §3; abstract: ""holds itself together by shape alone, apart from a skin of face pyramids"". WORDING: The test is first order and moves one piece at a time. Write "every tested piece is locked against first-order motions of that piece alone". Collective motions and second order are not tested.
4. Fig. 3 caption: "all 18 locked face pyramids lie inside the layer". WORDING: A figure observation. Fine once Prop 2 has certificates; otherwise "in the tested patch".
5. (from CORRECTIONS.md) WORDING (CORRECTIONS): contact polygons are computed exactly in Python, not in Lean: say so; the cube calibration layer was rebuilt (original script not saved).

## 071 #39 The DICTO OG Family: Four Steps Up and Four Down  (b)

Lean: partly. Rec071 (+ CoreCyc Cc*0); T(P(S)) = S, KRE→PHE, PHE→TPP, Prop 1–2, shell tilings not done.

1. Abstract, §1-3, Tables 1-2: ""All eight are proved exactly in Q(sqrt5)": corner/face/edge counts, face kinds, volumes". LEAN (Rec071): `X.hull_eq`, `X.corners_eq` (listed corners and faces are exactly the hull's; closes the Python gap); volumes in CoreCyc Cc*0 `volume_eq`; cite. State the scale back to the paper's units (e.g. Lean kite value = 57 × paper).
2. §1, Abstract: "each of the eight has "the full icosahedral symmetry"". LEAN (Rec071): the 60 ℤ[φ] rotations form a group (`rot_mul`, `rot_inv`, `rot_inj`), each solid maps to itself (`X.rot_bij`) and is centrally symmetric (`X.neg_maps`): FULL icosahedral symmetry holds; method sentence: "the 60 exact rotations and the central inversion (Lean)".
3. §1: "T undoes P on all four downward steps: T(P(S)) = S exactly". RELABEL: say exactly what the support is (sweep: EXACT-COMPUTED; exact_downward.py; labelled: yes). Triage [F-M]: The pedal step is TURN (`footR`, `hull_feet_eq`: hull of the feet of the perpendiculars is a certified solid). The antipedal T is the polar dual operation (DictoNesting/Polar.lean `polar_sol_z`, `polar_eq_smul`). Chain the certified solids CcX0 to show T(P(S)) = S by `sol_smul_eq`-style matching.
4. §1: "planes at the OG's 12 five-fold corners touch the KRE only there; KRE has 90 faces; P(KRE) is the hull of the other 90 corners, not the OG". LEAN (Rec071): the 12 five-fold OG planes touch the KRE at one corner each; T(OG) = (2φ − 2)·KRE; cite. P(KRE) as the hull of the other 90 corners: relabel.
5. §2: "KRE: 30 rhombi side^2 29/18 - sqrt5/2; 60 kites, second side^2 (1505 + 315 sqrt5)/6498". LEAN (Rec071): KRE 30 rhombi side² 29/18 − √5/2, 60 kites (1505 + 315√5)/6498 (Lean value = 57 × paper's scale); cite.
6. §2: "PHE: 12 pentagons and 20 hexagons regular, 60 hexagons not". LEAN (Rec071): PHE 12 + 20 regular, 60 not; pentagon side² 35/18 − 5√5/6, hexagon 1/27; cite.
7. §2: "DPHP decagons: ten equal sides, two alternating angles, not regular". LEAN (Rec071): DPHP decagons ten equal sides, alternating chords; cite.
8. §3: "every triangle in the family is isosceles; the regular faces are those in the tables". LEAN (Rec071): all triangles isosceles, none equilateral; regular faces exactly as tabled; TPH pentagon side² (4014 + 378√5)/109²; cite.
9. §3: "first downward step brings prime 109 into denominators, second brings 41". RELABEL: say exactly what the support is (sweep: EXACT-COMPUTED; exact coordinates; labelled: no). Triage [F-S]: State it as "the reduced coordinates have denominator divisible by 109 (resp. 41)", then `decide` on the exact rational/Z[phi] coordinates. Low value; W is acceptable: "in our exact coordinates the denominators acquire 109, then 41".
10. §4, Table 3: "six pairs nest; one piece per face fills each shell; pieces sum to the gap with remainder 0; congruent faces give congruent pieces". RELABEL: say exactly what the support is (sweep: EXACT-COMPUTED; exact scripts; labelled: no). Triage [F-M]: Volume sum: S by VOLZ (piece volumes plus inner = outer, an identity in Z[phi]). Nesting: corner-in-solid checks. A true shell tiling (disjoint interiors plus cover) is M, by separating planes and the volume argument.
11. §4: "60 TPP corners outside the DPHP, exactly these give no DPHP face (152 faces); 60 of the TQH's 140 feet outside their faces". LEAN (Rec071): exactly 60 TPP corners outside the DPHP, the other 152 give its 152 faces, T(TPP) = DPHP up to scale; 60 of 140 TQH feet outside, = the TQP corners outside the TQH; cite.
12. Table 3: "outlying corners stand out by up to 0.0185 (TPP), 0.0058 (TQP)". WORDING: Label these as decimals of exact distances. Low value for Lean.
13. §2, §4: "DPHP is the roundest (radii within 0.56%, OG 4.28%, TPP 5.13%)". LEAN (Rec071, Round.lean): DPHP 0.558% < TQH 0.929% < PHE 2.237% < TQHD 3.374% < OG 4.280% < KRE = TPH 4.845% < TPP 5.131% < TQP 5.358%; cite.
14. Abstract, §4: ""The family does not cycle"". WORDING: Abstract: "does not cycle within the four steps computed", as the body says (point 13).
15. Prop 1(a): "W6-hat = +-0.16975 for all nine, needing Q6 != 0 (Q6 >= 0.032, float)". RELABEL: say exactly what the support is (sweep: FLOAT; Q6 ≥ 0.032, float only; labelled: no (part (a) is labelled "Exact")). Triage [F-S]: Q6 != 0 by HARM. The corners are not on one sphere, so use certified rational bounds on sqrt(|v_i|^2 |v_j|^2); the margin 0.032 is large. X for now (point 11): part (a) is labelled "Exact" but rests on a float. Mark the Q6 != 0 step as numerical until done.
16. Prop 1(b): "sign pattern - - + + - - + + + (four corner type, five face type)". KEEP: already labelled in the paper (W6 needs Wigner 3j sums. With exact Q(sqrt5) inner products and certified bounds this is feasible but heavier than Q6. Already marked float.).
17. Prop 1(c): "KRE quietest (Q10 0.0103, Q12 0.0038 ...); TQP smallest Q6 0.032". KEEP: already labelled in the paper (Numerical comparison, marked as such. Only the orderings would need F-M (HARM with bounds).).
18. Prop 2: "the eight non-OG solids have nonzero Dehn invariant (PSLQ screen)". KEEP: already labelled in the paper (DEHN gives the Dehn invariant from the set (Dehn10Edges `dehnSet_eq_edge_sum`). Each solid then needs its edge classes and a Q-linear functional on the angle factor that kills all but one class (method of Dehn5Pairs `lengthPart`, Dehn8Indep). The dihedral cosines are in Q(sqrt5) with many distinct values, so the independence step is the hard part. Per solid M, all eight H. Already marked as a screen. Keep "screen" wording in Prop 2's title.).
19. §6 (V2): "fingerprints and Dehn invariants of the other eight "appear in no source"". WORDING: "We found none in the sources checked."

## 073 #84 The Window Law  (b)

Lean: partly. Rec073 (§4 window-1/2 rows); window-3/4 shells, clusters of L, §5, §6 not done.

1. §4 model: "each c/h word gives exactly one perovskite; the A pattern never doubles the period (555 stackings)". LEAN (Rec073): `hole_count`, `valid_iff`, `exists_valid`, `valid_periodic` (the A pattern has the period of the letters, never doubles it); WORDING: "proved for every stacking (Lean)" instead of "on all 555 stackings".
2. §4 Result: "16 of 36 counts lines in h, 9 planes in (h, phh), 11 need windows 3-6; none outside the Window Law". RELABEL: say exactly what the support is (sweep: EXACT-COMPUTED; exact fits over 555 stackings; labelled: no). Triage [F-H]: Each count as an exact window-g statement: the count per site depends only on g letters, checked by a finite letter-pattern table (pattern of DictoStacking/ContactCount `vals_eq`, NeighbourRule local cases), then averaged. All 36: H. Until then, W: "fitted exactly on 555 stackings".
3. §4 table: "A neighbours of B = 8 - 2h (8, 7, 7, 6 per gap)". LEAN (Rec073): `ab_gap` (A neighbours of B 8 − [k h] − [k+1 h]; mean 8 − 2h); cite.
4. §4 table: "B-B at r^2 = 2/3, 2, 14/3: 2h, 6 - 6h, 12h". LEAN (Rec073): B–B window-1 shells r² = 2/3, 2, 14/3 (2h, 6 − 6h, 12h); cite.
5. §4 table: "B with 0/1/2 shared faces; strings h - phh; single octahedra 1 - 2h + phh". LEAN (Rec073): B with 0/1/2 shared faces (1 − 2h + phh, 2h − 2phh, phh); strings h − phh; cite, and write "(each string counted once)".
6. §4 table: "B-B at r^2 = 8/3, 4, 20/3, 8: 2phh, 12 - 6phh, 12phh, 6 - 6phh". LEAN (Rec073): window-2 shells r² = 8/3, 4, 20/3, 8 (2phh, 12 − 6phh, 12phh, 6 − 6phh); cite.
7. §4 table: "r^2 = 6, 22/3, 10, 34/3 need window 3; 32/3, 12 window 4; clusters of L octahedra need window L+1". RELABEL: keep "exact on 555" for the window-3/4 shells and clusters of L (not proved). The cluster count 1 − h is proved (Rec073, 2H included: 0).
8. §4 table: "constants: edge-sharing 0; X has 8 X + 4 A; A has 12 X for every stacking". LEAN (Rec073): `no_edge_sharing`, `x_nbrs` (8 X + 4 A), `a_nbrs` (12 X, no A): "every stacking" holds outright; cite.
9. §5: "topology of 18 real phases; chi, Mg17Al12, Mg23Al30, Mg21Zn25 not TCP (float Delaunay, then integer checks)". KEEP: already labelled in the paper (Exact periodic Delaunay with rational coordinates, or exact empty-sphere certificates for the float triangulation. Already marked.).
10. §5: "layered families: every count by kind is window 2, none needs more; every window-2 count fails the Swap Rule". RELABEL: say exactly what the support is (sweep: EXACT-COMPUTED; exact on 62 + 119; labelled: no). Triage [F-M]: Window-2 locality by STACK-style local tables on the Frank-Kasper layer words. "None needs more" (a lower bound on the window) by two explicit stackings that agree on window 1 and differ. Until then, W: "on 62 + 119 structures".
11. §5: "every window-2 count carries the pattern +1, -2, +1". KEEP: already labelled in the paper (Already "observed". Keep.).
12. §5: "22 Z/L patterns agree on all 119 census keys; no census count sees cubic vs hexagonal Laves slab". RELABEL: say exactly what the support is (sweep: EXACT-COMPUTED; computed families only; labelled: partly ("new as stated; elementary")). Triage [E]: Computed families only. Write "on the 119 computed structures", or prove it as a window statement (F-M).
13. §5: "sum Z14(sigma - 4) + 2 sum Z12(6 - sigma) = 8 N15". KEEP: already labelled in the paper ("Observed on 199 structures, not explained" is the honest wording already used. Keep it out of the theorem list.).
14. §5: "census matrix of 199 structures has rank 8 (four further relations)". RELABEL: say exactly what the support is (sweep: EXACT-COMPUTED; relations2.txt; labelled: no). Triage [F-S]: Rank of an explicit integer matrix: a nonzero 8x8 minor plus 4 explicit kernel vectors, by `decide`/`norm_num`.
15. §6 1D: "of 747 words, 157 on the lower edge, 590 above; 47 balanced = the approximants". RELABEL: say exactly what the support is (sweep: EXACT-COMPUTED; enumeration; labelled: no). Triage [F-S]: Finite enumeration of words, by `decide`. Define "approximant" precisely.
16. §6 1D: "F_{n-2}/F_n lies on the window-g line exactly when g < F_{n+2} (checked g <= 300)". RELABEL: say exactly what the support is (sweep: EXACT-COMPUTED; "checked for g ≤ 300"; labelled: yes). Triage [F-M]: Sturmian-word combinatorics: the window-g factor complexity of the Fibonacci approximant. A general proof is feasible (Fibonacci material in LoopEquality/Fibonacci.lean). Until then, W: "checked for g <= 300".
17. §6 AB: "six star laws and "no other star occurs" on 2/3 <= t <= 3/4 (42 approximants + Pell to 99/140)". RELABEL: say exactly what the support is (sweep: EXACT-COMPUTED; exact on 42 approximants plus the Pell ones up to 99/140; labelled: yes). Triage [F-H]: A cut-and-project acceptance-domain argument for the Ammann-Beenker family. W now: "on the 42 approximants and the Pell ones up to 99/140".
18. §6 AB: "9 edge kinds are lines on the chamber; counts do not depend on the strip offset". RELABEL: say exactly what the support is (sweep: EXACT-COMPUTED; computed; labelled: no). Triage [F-H]: As above. W now: "on the computed approximants".
19. §6 AB: "outside the chamber X = 2(3a - 2b)^2 or (4a - 3b)^2 with shift kappa (exact on 246)". RELABEL: say exactly what the support is (sweep: EXACT-COMPUTED; "exact on all 246", 1722 counts; labelled: yes). Triage [F-H]: As above. W now: "on all 246 approximants computed".
20. §6 AB: "forbidden star grows quadratically "because its acceptance domain is born at a point"". WORDING: An explanation, not proved. Write "we expect this is because ...".
21. §6 AB: "on 229 of 240 random planes moving the strip changes the counts". KEEP: already labelled in the paper (A random-sample statistic, correctly a computation. Keep, labelled.).
22. §6 3D: "prolate 4(p^3 + 3p^2 q + q^3), oblate 4(p^3 + 3pq^2 - q^3); prolate share F_{3k+2}/F_{3k+3}". RELABEL: say exactly what the support is (sweep: EXACT-COMPUTED; "all nine computed"; labelled: yes). Triage [F-M]: The share follows from the tile formulas by a Fibonacci identity (F-S). The tile formulas themselves need the 3D cut-and-project count (H). W now: "all nine computed cases".
23. point 15: ""All 62 words = primitive words up to length 7 + 30 random" leaves 32 primitive; the count of primitive S/T words up to rotation is 41 (38 up to turning over)". X: Recount and correct the decomposition of the 62. The sweep's count is 41/38. Settle it with a 10-line exact enumeration.
24. point 16: "Fig. 1 cites "the 29 site-count rows" of [9]; text names 13 + 3 = 16". X: Give the right number, or list the rows.
25. point 17: "cluster proof says 1 - h holds "except 2H", table says exact on all 555". X: 2H gives 0 = 1 − h, so delete "except 2H" (Rec073 proves the cluster count with 2H included).

## 074 #37 The DICTO Ogdoecontahedron on the Octet Truss  (b)

Lean: partly. Rec074 (+ Rec063); kit fillings, genus, mirror parts not done.

1. §1: "OG's 8 joint hexagons on |x|+|y|+|z| = 2phi/3; every corner inside or on it, 48 on it". LEAN (Rec074): OG inside its octahedron, 48 surface corners, 8 joint hexagons on the faces; cite.
2. §1: "volumes of OG, caps, cell; plain kit fills space; OGs take 45.886%". LEAN (Rec074): oct (64 + 32√5)/81, tet (16 + 8√5)/81, cap (1108 − 316√5)/4617, OG share (1025 − 435√5)/114 ≈ 0.45886; cite. Plain-kit filling: "verified by computer (exact)".
3. §2: "key base corners at golden-section points; each key inside its tetrahedron; side faces half golden rhombi; four keys never meet". LEAN (Rec074): keys (1 corner beyond, 3 golden base corners), inside the tetrahedron, disjoint, side face = half envelope rhombus; cite.
4. §2, Table 1: "golden-key octet fills space ("exact, proved": Fable engine + 4,000,000 sample points)". WORDING: "verified by computer (exact / float)", not "proved".
5. §2: "dented tetrahedron chiral (12 rotations, no reflection); T- the mirror of T+". LEAN (Rec074): dented T+ chiral (exactly the 12 rotations keep the keys; all 24 keep the base corners as a set); cite. "T− is the mirror of T+": computed, not proved: say so.
6. §3: "sideways offset of facing stars = tip radius 0.350487 "exactly"; half turn 36 deg; c2 in line with an inner corner". LEAN (Rec074, with Rec063 `offset_eq_tipRadius`): facing stars point-reflected, offset = tip radius, inner kite corner in line; cite.
7. §3: "along the axis c2 is 0.0943 nearer". LEAN (Rec074): axial gap √((12170 − 5378√5)/16245) ≈ 0.0942895; give the exact form.
8. §3: "c1 to c2 is exactly the long diagonal of a thick Penrose rhombus of edge (tip radius)/phi; smaller rhombi reach one tip of each star". LEAN (Rec074): Penrose long diagonal (spokes equal at 72°); cite. "Smaller rhombi reach one tip of each star": computed, say so.
9. §3: "H within its 2 octahedra and 2 tetrahedra; hulls disjoint; three cores pairwise disjoint; flanking cores a mirror pair; core volumes". RELABEL: computed (exact), not proved.
10. §3, Table 1: "Penrose-core octet and keyless seven-shape kit fill space ("exact, proved")". WORDING: "verified by computer (exact / float)", not "proved".
11. §3: "each merge made the pieces less chunky". KEEP: already labelled in the paper (Already marked float.).
12. §4: "envelopes never overlap (closest 0.0827); fill 90 - 40 sqrt5; phi^-2 cuboctahedron 1/3 of an envelope, shares a rhombus face with each". LEAN (Rec074): envelopes disjoint over the whole lattice, fill 90 − 40√5 = 10/φ⁶, φ⁻² cuboctahedron one third, shares whole rhombus faces; cite. "Closest 0.0827": computed, say so.
13. §4: "G: 44/72/30, face kinds, dihedrals 90/108/216, symmetry exactly T; envelope + G fill ("proved")". WORDING: G counts, symmetry and the envelope + G filling: "verified by computer (exact / float)", not "proved".
14. §4: "tetartoid: 12 congruent pentagons, symmetry T, volume". LEAN (Rec074): tetartoid 12 congruent pentagons, symmetry exactly T, edges 12/12/6, volume (−146 + 66√5)/27; cite.
15. §4: "envelope touches all 12 RD faces at golden-section points; adaptor = 2G, centrosymmetric, opens into two identical halves". LEAN (Rec074): envelope touches each RD face at one five-fold point; adaptor (352 − 144√5)/27 = 2G; cite. "Opens into two identical halves": computed, say so.
16. Table 1: "two-shape golden octet (envelope + adaptor half) fills space". WORDING: status column "verified by computer (exact)", not "proved"; make labels consistent.
17. §4: "envelope touches each octahedron edge at one point only, so the wedges cannot be made". LEAN (Rec074): the envelope meets each octahedron edge at the golden point only; cite. "Cannot be made" → "would have zero thickness at that point".
18. §5: "W achiral (m-3); envelope + W fill ("proved")". WORDING: "verified by computer (exact / float)", not "proved".
19. §5: "WOG genus 0, m-3, 132 faces, 120 imprint faces = one whole OG surface; sockets >= 0.18980 apart; OG + WOG fill". WORDING: filling "verified by computer"; genus from meshes: "checked on meshes".
20. §1, §5: "pieces are "one solid", "genus 0" (manifold3d meshes)". WORDING: "checked on meshes" (one solid, genus 0).
21. §5: "sharpest edges 86.9/75.4/77.4 deg; psi values; Wstar "the chunkiest glue found"". WORDING: Already float (§1 says so). Make the abstract and §5 match.
22. §5: "Wstar contains 97.7% of the middle piece". WORDING: 97.7 % is a float value: give the method.
23. §5: "Wstar contains exactly all three Penrose cores; 2/m; 32 faces; OG + Wstar fill ("proved")". WORDING: "verified by computer (exact / float)", not "proved".
24. §5: "the 8 flat W-W faces pair up, none with itself, bipartite pairing". LEAN (Rec074): face pairing complete and bipartite for every symmetry; cite.
25. §5: "one kite per face is the most that fits at the star's own scale". WORDING: A design observation. Write "we found room for one kite per face".
26. §5: "keyed W: one solid genus 0; bump fills dent exactly; fills space (6,000,000 points); no W slides out (600 directions)". WORDING: Sampled float tests: write so. (Memory: KEYED W DROPPED is a standing decision. Check whether this section should stay in a later version, rather than certify it.)
27. Abstract: ""twelve copies lock round one OG"". WORDING: Rests on 600 sampled directions. Abstract: "in 600 sampled directions no copy can slide out" (point 18).
28. §6: "chamber of 230 cells: 162 outer, 60 inner". X (CORRECTIONS 20 Dec): "230 cells: 162 outer (inward adaptor half only), 60 lining the hollow (outward half only), and 8 between them kept as full rhombic dodecahedra" (radii 2.4, 5.4; 5 ≤ a² + b² + c² ≤ 25).
29. (from CORRECTIONS.md) LEAN (Rec074): keyed volumes as sums of piece volumes (69.50 %, 15.25 %); cite where the paper gives them.

## 075 #86 The HexOct Family  (b)

Lean: partly. Rec075 (power-cell framework, λ = −1/8 for hcp/fcc); 3/8 brick, member B/D, 42-stacking cover not done.

1. Thm (ii): "shifted c-tile is one solid joined along faces, no pinch, at all 402 weights". X: 401 distinct weights, not 402 (λ = 1/10 is already on the grid): fix in the Abstract, Theorem (ii), §7 and the methods note. The join on each sub-interval: exact rational check (brk96.py), not Lean: say so.
2. Thm (ii): "every break point of the walk is a multiple of 1/96". RELABEL: exact rational check (brk96.py, 160 sub-intervals, 0 problems; c-tile and h-tile over −11/24 ≤ λ ≤ 3/8), not Lean; write the derivation in the paper (now unsupported).
3. Thm (iii), §5: "at lambda = 3/8 both tiles convex: brick of two cubes; twisted cube 12 faces, 11 corners, 21 edges". RELABEL: say exactly what the support is (sweep: EXACT-COMPUTED; merged faces are facets of the hull; face counts match; labelled: no (called "exact")). Triage [F-S]: Rational coordinates. Convexity: the union equals a certified `sol` (each face plane leaves all corners on one side), with corner and face counts from the fan certificate (VOLZ pattern with rational data).
4. §3: "0 overlaps in the 42 stackings of period 2-6, each member". RELABEL: say exactly what the support is (sweep: EXACT-COMPUTED; exact separating planes and volumes; labelled: yes). Triage [F-M]: The exact separating planes already exist, so emit them and check them in Lean by `decide`. Per member and stacking this is S; the whole set is M.
5. §3: "at the 12 drawn weights the joining face lies in a plane through the ball and contains a ball-neighbour edge". WORDING: "At the 12 weights drawn."
6. §4: ""the best choice was always the tower shift of the theorem"". WORDING: Float ranking at 16 weights: "at the 16 weights searched, ranked by float areas and hull ratios".
7. §4: "the c-tile was joined at every weight". WORDING: "At every weight searched (16)". The theorem's claim is in Thm (ii).
8. §4 table: "hull ratios 0.800, 0.735, 0.783, 0.745, 0.778". WORDING: Already float, per the methods note.
9. §4: "face counts per member; "only the ends give convex tiles"". RELABEL: say exactly what the support is (sweep: EXACT-COMPUTED; 16 search weights; labelled: no). Triage [F-M]: Face counts at fixed weights: S. "Only the ends" for all lambda: non-convexity on each open sub-interval, by an explicit reflex edge whose sign condition is linear in lambda. W now: "at the 16 weights searched" (point 3).
10. §4: "least contact area below 1e-4 near -3/8, -11/24, 3/8; "these are not thin necks"". RELABEL: say exactly what the support is (sweep: FLOAT; float areas on the dense grid; labelled: no). Triage [E]: Exact contact area as a piecewise-quadratic function of lambda on each sub-interval, then its minimum exactly. "Not thin necks" needs a definition. W now.
11. §4 table: "member D's h-tile a regular hexagonal prism; member B a regular octahedron plus two regular tetrahedra". RELABEL: say exactly what the support is (sweep: OBSERVED; asserted; labelled: no). Triage [F-S]: Explicit rational/sqrt coordinates at the member's lambda; equal edges and right angles.
12. §6: "at -1/3, 1/10, 1/4 the whole octahedral piece takes 3 shapes, so only the Rule of Halves gives two layer tiles". RELABEL: say exactly what the support is (sweep: EXACT-COMPUTED; exact over words covering all contexts; labelled: no). Triage [F-M]: A finite context list (words covering all contexts) checked exactly at fixed rational lambda: the window pattern of DictoStacking.
13. §6: "at lambda = -1/8 every piece is a regular tetrahedron or octahedron, whatever the stacking". LEAN (Rec075): at λ = −1/8 each piece is a regular octahedron (edge 1, vol √2/3) or regular tetrahedron (edge 1), for hcp and fcc; WORDING: "whatever the stacking" → "proved for hcp and fcc (Lean); other stackings by exact computation".
14. §6: "whole-octahedra tile depends only on the layer letter (42 stackings)". RELABEL: say exactly what the support is (sweep: EXACT-COMPUTED; "checked exactly over all 42 stackings"; labelled: yes). Triage [F-M]: Locality / window lemma (DictoStacking.TwoSided `window`). Until then, W: "checked on all 42 stackings of period 2-6".
15. point 3: "title "at every weight", Abstract "We show ... joins the towers along a face"". WORDING: Part (ii) is a finite-grid check whose coverage rests on the 1/96 claim. Either prove the 1/96 claim and the sub-interval argument (lines above), or say "at every grid weight (401)".

## 076 #94 The Silent Golden Station  (b)

Lean: partly. Rec076 (Thms A–E, Prop 4, Q6 zeros); Prop 3 volumes, face census, Meyer step not formalised.

1. Thm (B): "Q_l != 0 for the other even l <= 16 at Icosaxes (l = 6, 10, 12, 16)". LEAN (Rec076): icosaxes sums vanish for l = 2, 4, 8, 14, not for 6, 10, 12, 16 (exact ℤ[√5]); cite.
2. Thm (D): "Q4 = 0 at exactly one point on CO cap muRD; uniqueness on (4/3, 2) from a 2000-point grid". LEAN (Rec076): CO ∩ μRD silent (ΣK4 = 0) iff μ = 1 + √((6√30 − 31)/17) ≈ 1.33105; 26 planes give CO ∩ μRD; replace the 2000-point grid by this, cite.
3. (D) proof: "for 1 < mu < 4/3 the corners are the 24 + 8 stated; 6 squares + 12 hexagons ("computed face census")". LEAN (Rec076): corner regimes 32/48/24/48/12; cite. The face census 6 squares + 12 hexagons is not formalised: say "computed".
4. (D) proof: "from mu = 3/2 on, Q4 stays at 0.1909 "to four decimals"". LEAN (Rec076): mean K4/r⁴ = −1/10 (the CO's) on [3/2, 2] since a + b = 1: this answers the open question; cite.
5. Thm (E): "Q4 = 0 on T cap mu(-T) exactly at the root 0.5538 of 9mu^4 - 52mu^3 + 30mu^2 - 4mu + 1 and at 1/mu; neither the golden cut nor 3/5". LEAN (Rec076): tetra sweep silent iff μ = μ₁ = 1 + 2√(√10 − 3) or 1/μ₁, neither golden nor 3/5; add the written proof and cite (§8 "Proved here (A)–(E)" then holds).
6. Thm (E) statement: ""mu = (3 + 2 sqrt5)/11 or (phi + 2)/(3phi + 2)"". X (confirmed, Rec076): (3 + 2√5)/11 and 5 − 2√5 are two different cuts (mirrors of t = 1/φ² and 1/(φ + 2)): "or" → "and", name each.
7. (C) proof: "b^8 - 28b^6 + 70b^4 - 28b^2 + 9 has no root in (0, 1); Q8 stays above 0.155". LEAN (Rec076): b⁸ − 28b⁶ + 70b⁴ − 28b² + 9 > 0 on [0, 1]; ΣK4 = 0 iff μ = φ, ΣK8 = 0 iff φ or (√13 − 1)/2; cite. "Q8 stays above 0.155" stays numerical: say so.
8. (C) proof, point 7: "K8 sums written 6(...) for (1, a, 0) and 3(...) for (1, 1, b)". X (confirmed): the K8 sums are 24 × (four quadratics), not 6× or 3×; zeros unchanged.
9. §1: "K8 is harmonic (checked with sympy)". LEAN (Rec076): K4, K6, K8 harmonic; cite in place of "checked with sympy".
10. §3: "Q6 vanishes at a^2 = (17 - sqrt273)/4 (mu about 1.345) and at mu about 2.424, near Unborn Axes and the truncated cube but at neither". LEAN (Rec076): Q6 zeros μa = 1 + √((17 − √273)/4), μb = 2 + √(5 − ∛112) (closed form new), neither Unborn Axes nor truncated cube; cite.
11. point 8: "table gives the dodecahedron's Q6 as 0.368; the exact value is 0.36851, which rounds to 0.369 (071 prints 0.3685)". X (confirmed): dodecahedron Q6 = √11/9 ≈ 0.36851: print 0.369 (or 0.3685).
12. §4: "on ABCBACB, Q4 = 0.191 straight / 0.097 twisted; extends to any network node". WORDING: "Checked on all seven letters, float". "Any network node" needs a locality argument (F-M); until then restrict it.
13. Prop 3(a): "piecewise cubic volumes on CO cap muRD; max f about 15.387 at the root of 12mu^3 - 36mu^2 + 43 (fitted to 1e-9)". X (point 9): "Computation and proof" overstates a float fit: write "fitted from exact hulls; exact formulas to be proved" (max 15.387 stays numerical).
14. Prop 3(b): "IQ largest at mu about 1.5227, IQ about 0.8525". KEEP: already labelled in the paper (Already "(b) is numerical".).
15. Prop 4: "Q8(O(t)) zeros near 0.095, 0.205, "nowhere else", "never together with Q4"; T(t) never silent in degree 4; Q6 zeros near 0.560, 0.774". LEAN (Rec076): Prop 4 Delian walk: Q4 only at t = 1/9; two Q8 zeros 0.0952, 0.2043; never together; T(t) never Q4-silent; Q6(T) zeros 0.5602, 0.7731; cite in place of "on the study's grid"; print 0.773, not ~0.774.
16. (from CORRECTIONS.md) WORDING: the Meyer step ΣK_l = 0 ⇒ Q_l = 0 is classical, not formalised: say so.
17. (from CORRECTIONS.md) X (minor): T(t) Q6 zero 0.773 (0.77313), not "~0.774" (Prop 4).

## 077 #100 The Dehn Test Picks the Lone Tilers  (b)

Lean: partly. Rec077 + RecZ (+ Dehn7CubeOct, Dehn7Gold); Thm 1.1 on [2,3], Thm 1.2 for μ > 4/3, Q-values, Thm 2.4 certificates not done.

1. Thm 2.4 / Abstract: "all twelve Dehn-zero integer truncations n <= 5 and (5,3,0,0) at n = 8 tile space, two pieces per period (SAT exact cover)". RELABEL: SAT exact cover (finite computation, not yet a Lean certificate): say so.
2. Thm 2.4: "no torus with one piece per period is tiled; smallest period holds two pieces". RELABEL: say exactly what the support is (sweep: EXACT-COMPUTED; SAT unsatisfiable at index N = number of octahedra; labelled: yes). Triage [E]: The SAT UNSAT answers need proof certificates (DRAT/LRAT from CaDiCaL, checked by a verified checker such as cake_lpr), or an exhaustive enumeration small enough for `decide` (index-N sublattices times placements). Until then, W: "the solver found no tiling with one piece per period".
3. Table 2.1 caption: "patches of radius 7.2 to 12 close for every n <= 5 piece". RELABEL: say exactly what the support is (sweep: EXACT-COMPUTED; SAT patch test; labelled: no). Triage [E]: Same as above (SAT patch test). W: "the SAT patch test closes".
4. Thm 2.4 proof; Fig. 4: "real-polytope tilings: no overlap among 18,489 nearby pairs; 15,512 random points each covered once". KEEP: already labelled in the paper (A second, sampled check, already labelled. The F-M certificate above supersedes it.).
5. §7 after Conj 2.5: "uniform mirror-pair rule fails for the golden cut (phi-1, phi-2, 0, 0) at w = 0 (436 overlaps, 388 of 4000 points uncovered)". EXACT (Rec077): the failure is now exact: P overlaps its translate P + L(−1, 1, 0) (interior point ((−12,11),(−5,4),(1,3))/7); replace the sampled numbers by this witness, and correct any sentence saying the mirror pair works.
6. Prop 2.6: "golden Dehn-zero cut vectors are exactly the seven of Table 2.2". LEAN (Rec077): golden Dehn-zero cuts are exactly the seven; cite.
7. Table 2.2 / §8: "six of the seven have small approximants that tile; piece 1 has three in a row". KEEP: already labelled in the paper (Already "evidence, not a result".).
8. §8: "none of the seven is harmonically silent: Q3, Q4, Q6, Q8 all nonzero". RELABEL: say exactly what the support is (sweep: UNCLEAR; golden-harmonic.json; labelled: no). Triage [F-S]: HARM with certified square-root bounds (the corners are on several spheres). Now W: name golden-harmonic.json as a float computation.
9. Remark §4: "V^2/A^3 largest exactly at the octahedron; Mahler volume 4(mu^3 - 9mu^2 + 27mu - 11)/(3mu), max at mu* = (11 - sqrt33)/4, about 11.3723". LEAN (Rec077): Mahler maximum (17 + √33)/2 only at μ* = (11 − √33)/4; roundness maximum only at t = 1/2 (the formulas taken as given: say they come from the tetra-sweep computation); cite.
10. §3 after Thm 1.2: "B3 permutohedron's "hexagons are not centrally symmetric, so it is not a parallelohedron"". X (confirmed, Rec077): B3's hexagons ARE centrally symmetric (regular); B3 is not a parallelohedron because it has 26 faces (6 octagons, 8 regular hexagons, 12 rectangles; 48 corners, 72 edges) and a parallelohedron has at most 14 (Fedorov).
11. §3: "turned on its three-fold axis it stays Dehn-zero and still fails the angle count". RELABEL: say exactly what the support is (sweep: OBSERVED; asserted; deferred to the HexOct book; labelled: no). Triage [F-S]: Dehn zero: the turned solid's normals are a rotation of the same set, so DehnCanon/Dehn2Motion `dehnSet_image` applies. The angle count is the same integer argument as Thm 1.2(c). Or W: cite the HexOct book.
12. point 1: "Table 2.2 caption "Piece 1 has 11 corners ... the others have 12"". X (confirmed, Rec077): Table 2.2 caption: piece 1 has 7 corners, pieces 2–3 10, pieces 4–7 12 (faces 6, 7, 7, 8, 8, 8, 8; edges 11, 15, 15, 18, 18, 18, 18; all convex).
13. point 7: ""twelve tilings beyond the uniform one, and the thirteenth at n = 8"". X (confirmed): 11 beyond the uniform case plus n = 8; 12 distinct cut vectors (row 1 = row 5); (1,1,0,0) was tiled earlier.
14. point 8: "Prop 1.3 "This solid tiles space alone" relies on Thm 2.4 + beta-tin literature". WORDING: Cite the published tiling (Gabbrielli-Jiao-Torquato 2012; Damasceno-Engel-Glotzer 2012) as the proof. The case (1,1,1,1) also falls under the F-M certificate above.
15. (not flagged; for grouping): "Thm 1.1 D(S(mu)) = 24 sqrt2 (3 - 2mu) (x) beta etc.". LEAN (Rec077): Thm 1.1 for 1 < μ < 2: Dehn = 24√2(3 − 2μ) ⊗ arccos(1/√3), zero iff μ = 3/2; with Dehn7CubeOct `dehnSet_co`; cite. [2, 3] and the endpoints: relabel.
16. (not flagged; for grouping): "Thm 1.2(a) D(CO cap muRD) = 0 for 1 <= mu <= 4/3". LEAN (Rec077): Thm 1.2(a): μ ≤ 4/3 gives Dehn 0; with Dehn7Gold `dehnSet_crFamily`; cite. μ > 4/3 and B3 at 5/3: relabel.

## 081 #79 Star Cores of DICTO's Solids  (b)

Lean: partly. Rec081 (periods of all 32 library shapes); no-core certificates, polar-spike fill, E items not done.

1. Table 1, §4, Abstract: "under the centre rule only 22 of 48 fill (A, B), 12 in C, 14 in D; t = 2 gives the same groups". RELABEL: say exactly what the support is (sweep: UNCLEAR; star_core.py; arithmetic not stated; labelled: no). Triage [E]: An exact rerun of star_core.py in Q(sqrt5) (the shapes are dataset solids with exact data), stating the arithmetic. The positive cases can later become F-M with the polar-spike entry.
2. §5, Table 2, Abstract: "sloping bases: no two pieces overlap in 24 runs; for OCD Stella, DBT, OTT pieces fill the hull of the tips exactly (float64 SAT)". RELABEL as exact computer check (Python, ℚ(√5)): OCD Stella, DBT, OTT fill the hull exactly (volumes equal, pieces inside, all pairs separated: 29,403 / 11,628 / 14,535 pairs); fix the Abstract's "float64".
3. §5: "Queens' slices close into a solid "0.2 to 4 per cent less in volume" than the hull". X (confirmed): the deficit range is 0.07 % (Alice) to 4.4 % (Walrus), exact in ℚ(√5), the same at t = φ and 2: "0.07 to 4.4 per cent".
4. §6: "all 29 shapes whose cores keep forming settle into period two (2 at once, 22 after one turn, 5 after two); the other 19 reach no core (proof left to Paper B)". LEAN (Rec081): periods of the core chain for all 32 library shapes (X_{e+2} = s·X_e; s = (5 + 2√5)/15 for the 21 Ih shapes, 1/3 OCD Stella/OTT/Lahdeli, 1/9 Alice/White Rabbit/Triskelion/Samson, DBT (17 − 5√5)/82); count reconciliation: the library holds all 29 paper shapes, entry turns 2/22/5 match (no change). The 19 no-core shapes: not certified per shape: keep "proof left to Paper B".
5. §6: "two-turn scale t^2 cos^2 theta: t^2 (5 + 2 sqrt5)/15, t^2/3, t^2/9". LEAN (CoreCycle `core_core`, CoreCyclePlatonic `c_sq`, Rec081 `chain_step`/`<Shape>.period`); cite. X (confirmed): "octahedral" for OCD Stella (Th), OTT (Th), Lahdeli (D3d) is wrong: write "cube-type scale t²/3".
6. §7: "valley rule: all 100 runs end with no clash, all but one reach step 3". RELABEL: say exactly what the support is (sweep: UNCLEAR; star_valley.py; arithmetic not stated; labelled: no). Triage [E]: An exact rerun of star_valley.py, stating the arithmetic.
7. §7, Abstract: "the symmetric shapes freeze into finished stars: 16 at t = phi, 27 at t = 2, under 0.1% volume added at step 3". WORDING: Three steps only. Abstract: "appear to freeze (under 0.1% added at step 3)". Exact stationarity is not decided.
8. §7, Table 3: "growth factors (Lahdeli x3.08, ...), Halo volumes, T-chain "period 4", "open (8 steps)"". WORDING: Label the numbers as float and say which are exact. The T-chain period claims are E (exact chain run) or F-M via DictoNesting/Chains (exact growth-rule chains already exist for 17 solids).
9. point 15: "main proof: "a two-line calculation shows the orientation is the sign of rho^2 - d^2"; final covering step only stated". RELABEL: say exactly what the support is. Triage [F-M]: Write the two lines (a 2D determinant: S). In Lean the whole polar-spike fill theorem is a convex-geometry statement for every convex solid and rho > R (corner pyramids plus edge tetrahedra plus spikes tile the hull of the tips): M, building on DictoNesting/Polar.lean `polar` and the fan machinery. Paper now: add the calculation and the covering argument.
10. point 20: ""seven Queens' slices at the second turn" includes Jubjub and Red King, not among the nine named in §5". X (confirmed): no core at turn 2 for exactly Mad Hatter, March Hare, Jubjub, Haigha, Hatta, Red King, Walrus: write "five of the nine Queens' slices (Mad Hatter, March Hare, Haigha, Hatta, Walrus), Jubjub and the Red King"; turn counts 11 + 7 + 1 (Tweedledee) = 19.

## 082 #75 HexOct: Two Tiles for Every Stacking  (b)

Lean: partly. Rec082 (binary counter, §5 reach, flat/interlock at −7/24 for every stacking); main theorem not attempted.

1. Main Thm, §4: "for every stacking and every lambda in [-11/24, 3/8] one motion carries each layer tile onto the c-tile or the h-tile (computer algebra on 32 contexts)". WORDING: "an exact computer-algebra proof (32 contexts)", not "We prove, exactly" without qualification (Lean: main theorem not attempted).
2. Cor (ii): "flat for lambda <= -7/24, interlocking above; -7/24 in all 32 contexts, no other crossing". LEAN (Rec082): flat iff λ ≤ −7/24, interlock above, touch at −7/24, for EVERY stacking (192 windows cover all): Cor. (ii) holds for every stacking, not only 32 contexts; cite.
3. §8 facts (i)-(iii): "four axis neighbours, face area >= 0.28; one tile above and below when flat; four to six when interlocking (sampled)". KEEP: already labelled in the paper (Exact contact polygons per context as functions of lambda (rational data), then exact areas. Already "sampled, not exact".).
4. §8 clock; Abstract: "every tile touches the layers below and above at exactly three positions in every stacking (192 of 192 cases)". WORDING: 32 contexts x 6 sampled weights, sampled contacts. Abstract: "at the six weights sampled". E for the exact version (as above).
5. Table 2: "contact areas 0.013 to 0.50". KEEP: already labelled in the paper (Already sampled.).
6. §8, Fig. 3: "four keyed tiles: exhaustive search of 3x8, 4x16, 5x20 windows found exactly one filling (binary counter)". LEAN (Rec082): keyed tiles = binary counter: every W × n window has exactly one valid filling (rows read i + 1 mod 2^W); cite.
7. §8: "when flat, the same four tiles can count up the stack, one number per layer". WORDING: No run reported. Write "we expect ..." or show one window (then F-S as above).
8. §8 "Keys on the joints alone": "such tiles accept exactly the strings a finite machine can recognise; cannot count without bound or compute". WORDING: Give the standard argument (finite tile set on a 1D column = finite automaton), and restrict it to the flat range, where each column is a string (point 16). Interlocking tiles touch 4-6 tiles above and below. F-M later.
9. §8: "Wang computation and undecidability hold for HexOct-K layers at every weight of the walk". WORDING: Rests on fact (i), sampled at five weights. Write "at the five weights sampled", or prove fact (i) exactly (E, then F-M).
10. §8, Abstract: "tiles run any elementary cellular automaton; with Rule 110 the stack is a universal computer". WORDING: Conditional on the sampled contacts. Write "if the contact facts hold at every weight, ..." and cite Cook (2004) for Rule 110.
11. §5: "at lambda = 1/10 the tetrahedral pieces reach a full layer up and down". LEAN (Rec082): at λ = 1/10 the tetrahedral pieces reach exactly the neighbouring ball centres, for every stacking; cite.

## Counts

- (a) no change needed: 0
- (b) version needed: 51
- of (b), Lean done: 2 (052, 066); near-done (one item left): 3 (009, 014, 016); partly: 34; not started: 10; not needed (wording/data only): 2 (035, 045)
- (b) records with a plain error or a false statement to correct (X, or CORRECT in 022): 005, 007, 008, 010, 011, 018, 022, 025, 026, 027, 028, 037, 038, 045, 050, 053, 056, 071, 073, 074, 075, 076, 077, 081 (24). The other 27 need only Lean citations, relabels and wording.
