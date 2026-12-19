# Corrections register (DICTO 18 Dec 2026: "start working towards rectifying")

Each released paper with a finding from the sweep gets one new version that fixes all of its findings at once.
Order: oldest first. Each new version is shown as a DRAFT PDF in the reading folder; DICTO's "read ok" releases it
(zen_newversion.py), never before. Every new version carries one permanent "Version N corrects ..." line.

Each new version fixes all of that paper's findings, kinds A and B, so no paper needs two new versions.

DICTO 18 Dec: "use as opportunity to get everything lean and palomar ready as appropriate". So before a paper's corrected
version is drafted, each flagged claim is triaged (triage-*.txt): L already proved in the Lean library (cite it), F feasible
in Lean with standard axioms (prove it, library first, then a Palomar entry by topic, simplest first), E exact computation
only (recompute exactly on the host), W wording only, X plain error. The corrected version then cites the Lean proofs.
Group 1 (stacking words) is proved: library module StackingWords (18 Dec, standard axioms; the Hexagonality Law and its
converse, two kinds, faults; polytypes of 2-8 layers complete; LPSO and fault counts; Fibonacci share 1/φ² and the four
approximants; ANNNI Proposition of #68; lithium bound of #72). At release, attach StackingWords.lean (with a lakefile and
the Mathlib version) to each new version that cites it. The Focus v3 and Fibonacci v3 now cite it (reading folder, 1812-2045).

DICTO 18 Dec "1a 2a": a corrected paper is released once its own claims are settled, citing the Lean module; its Palomar
entry may follow later. The entry groups (smallest first) are shown to DICTO before any Lean work starts.

Two kinds of finding:
- **A, plain errors:** a wrong number, sign, count or name, or a sentence its own paper contradicts. Fix the text.
- **B, claim beyond support:** "proved" where the support is a computer check, float run or finite list.
  Fix: prove it (Lean where possible, PROVE BEFORE POSTING), or else say exactly what the support is.

## Kind A (first pass)

| rec | paper | finding | fix | status |
|---|---|---|---|---|
| 041 | #66 The Focus | cosine sign; plus kind B: two-kinds hypothesis, ≤6-layer limit, "proved" label, §6 clause | all fixed in v3 | DRAFT in reading folder 18 Dec |
| 044 | #69 Fibonacci stacking | closing "once, twice or three times"; plus kind B: Hexagonality Law stated for every piece (abstract, §1) | both fixed in v3 | DRAFT in reading folder 18 Dec |
| 046 | #71 Real Materials III | 15% × 1/4 written 3.7% | NOT AN ERROR: the paper quotes Abe et al., who print Mg96.3(Zn,Y)3.7 (rounded so the composition sums to 100) | no version needed |
| 048 | #73 Real Materials V | "same distance as cobalt and iron": different measures | state both measures | to do |
| 051 | TI Star | "1/φ³" left in 8 places after the v3 core correction | (10 − √5)/19 throughout: checked 18 Dec that the star chain's S2 is the (10 − √5)/19 solid (pentagon edge / hexagon–hexagon edge = √5), for s = φ and s = 2; kind B: fills and inclusions are float | waiting on decision: exact recompute first |
| 053 | Ogdoecontahedron | corners "three-fold" vs "six-fold"; forbidden ball name | one count; truncated icosahedron | to do |
| 058/059 | Narcissus papers | disagree on Goldberg type/citation; "heptahedron" with ten faces; Fig. 3 caption reversed | align | to do |
| 060 | Plato's Five in the Octet | O ⊃ C both classical (§2) and new (§5) | drop the "new" claim | to do |
| 063 | Pentagons for the Kites | forbidden ball name (3 places) | truncated icosahedron | to do |
| 075 | HexOct Family | 402 weights; λ = 1/10 counted twice | 401 | to do |
| 076 | Silent Golden Station | (C) constants 6 and 3 should both be 24; (E) listed proved, no proof; "or" joins two different numbers | fix constants; prove (E) or relabel; fix the number | to do |
| 077 | Dehn Test | corner counts (7, 10, 10, then 12); hexagons are centrally symmetric (reason false); eleven beyond the uniform one | fix all three | to do |
| 079 | All Five Golden Pairs | minimal polynomial is 4z⁴ + 8z³ − 18z² + 8z − 1 for x; ℚ(√5) sentence contradicted by Thm B; header/footer version mismatch | fix | to do |
| 080 | Golden on the Octahedron | "any dimension" overstates Main Thm (b); header/footer mismatch; check 1/φ² in Table 2 | fix | to do |
| 081 | Star Cores | "0.2 to 4 per cent" vs table 0.07–4.4 | 0.07 to 4.4 | to do |
| books | Quanta I/II and translations | "rigorously verified"; 79 vs 89 papers; Au–Yb "about 2%" | fix in the next edition | to do |

## Kind B
Listed in the four sweep PDFs (records 3–82). Second pass, paper by paper, after kind A.

## Found by the triage (18 Dec)
- Library (private, in no Palomar entry and cited by no paper): every `scale_eq` in DictoNesting/CoreCyc/*.lean states
  `x = x` (checked: TiStarCore line 139, and the module README calls it "the scale over the period"). Replace each with a real
  statement (hull scale after two turns equals the stated number) before any paper cites it.
- 081 Star Cores: CoreCyc has 30 shapes entering at turns 0/1/2 as 5/21/4; the paper says 29 shapes, 2/22/5. Reconcile.
- 080 Table 2 "1 + 1/φ": not an error (the source has the superscript; text extraction lost it).
- 053 vs 056 symmetry: 053 (icosahedral) is right, 056's "pyritohedral" is the error; confirm with an exact symmetry check.

## Group 1 corrections drafted (18 Dec, reading folder 1812-2056; Lean module StackingWords)
| rec | paper | new version | what changes |
|---|---|---|---|
| 041 | #66 The Focus | v3 | cosine sign; two-kinds hypothesis; ≤6-layer limit; "proved" label; §6 clause; Lean law |
| 044 | #69 Fibonacci stacking | v3 | approximant repeats; law scope; Lean (i)-(iii), approximants |
| 042 | #67 Random stackings | v4 | abstract scope (Swap Rule); Lean run_law, run_fault, faults, polytypes 7-8 |
| 043 | #68 Real polytypes | v3 | J2/J1 numbers in abstract; Lean Proposition |
| 046 | #71 Real Materials III | v2 | 3.7% = authors' rounding; "in our fit"; Lean LPSO, iron 10H |
| 047 | #72 Real Materials IV | v2 | how the BaRuO3 line was fitted; written + Lean proof of lithium bound |
| 048 | #73 Real Materials V | v2 | % of what; diamond in one measure; "in these materials"; #74 followed; letters_across cited |

## Released 18 Dec (DICTO read ok)
- #69 Fibonacci v3: 10.5281/zenodo.25381824 (StackingWords attached)
- #72 Real Materials IV v2: 10.5281/zenodo.25382144 (StackingWords attached)
- #73 Real Materials V v2: 10.5281/zenodo.25382176 (cites the published entry heptahedron-diamond-stackings-lean)
- #68 Real Polytypes v2: 10.5281/zenodo.25382280 (renumbered: the October Version 2 was held, never released; StackingWords attached; study zip cleaned of a private folder name)
- #67 Random Stackings: read ok given on the draft numbered v4, but the October v3 was never released, so the draft was renumbered Version 3 (carrying the figure fix); waiting for DICTO's ok on the renumbered copy.
- #71 Real Materials III v2: redrafted 2120 with the written + Lean proof of the 6 − 3h edge count (DICTO: "make watertight").
- #67 v3 released: 10.5281/zenodo.25382603 (study zip cleaned of machine names)
- #71 v2 released: 10.5281/zenodo.25382634

## Group 2 (golden numbers), Lean module GoldenNumbers (18 Dec, library b3d8a5e; standard axioms; controls pass and fail)
- #3 Table 3: φ^±4, φ^±2 as a + b√5, products 1 (`reciprocal_pairs`, `phi_inv_*`).
- #4: exact gap (3√5 − 1)·RT(1), share 31√5 − 69 ≈ 31.8% (`rt_gap`, `rt_gap_share`). Note: the volume ratio is φ⁶, not φ⁹ as the triage line said; the paper's decimals are right. Wording: give the exact forms; drop "though these do not tile it" (no support).
- #21: φ⁹ = 38 + 17√5; tight ratio and its square no power of φ (`tight_ratio_ne_zpow`, `tight_ratio_root_ne_zpow`).
- #22: s·t = (3375 − 1107√5)/722, no power of φ; 9/φ⁴ = (63 − 27√5)/2 = (3/φ²)², no power of φ. "None of the six orders" and "8,742 cycles": exact computation (E), not in Lean.
- #34: tan² 72° = 5 + 2√5.
- #79/#80: t = 1/(1 + √2φ), 1/(1 + √2/φ) are roots of z⁴ − 8z³ + 4z − 1; the cut x = (1 − t)/2 is a root of 4z⁴ + 8z³ − 18z² + 8z − 1 (#79 §9 correction). Not yet in Lean: irreducibility (degree 4), 080 rank-6 modules, field witness.
- Papers wait for their other groups before a new version (one version per paper): #3 (7, 14), #4 (14), #21 (14), #22 (7), #34 (3, 7), #79 (8); #80 needs the rest of its group-2 items (irreducibility, rank 6, field witness).
- MISSED in #67 v3 / #69 v3: the 12 Nov Laves foot-atom erratum (study 2026-11-12-laves-three-layer-swap). v4 drafts of both made 18 Dec; make_version.py now refuses a spec while an erratum note names the paper and is not listed in errata_done. Attach the Laves study to both v4 at release.

## 18 Dec, late
- #66 The Focus v3 RELEASED (25383815), with figures, Laves solution, Lean StackingWords; study zip cleaned (the v2 zip on Zenodo still carries machine paths, as does Fibonacci v3's: cleaned copies go with the new versions).
- #67 v4 and #69 v4: read ok; Zenodo refuses uploads near 3 MB tonight (HTTP 500); a retry loop publishes both.
- #90 v3: DICTO 1b ("get perfect"): Theorem 2 fully in Lean (GoldenModules: rank 6, phi^3/phi^6 and no smaller power, cubes no lambda but integers; controls fail as they must). New draft placed 1812-2217; release on read ok.

## 19 Dec
- #67 v4 (25383906) and #69 v4 (25384615) PUBLISHED 18 Dec 22:19 after the Zenodo outage.
- #90 v3 RELEASED (25397107) on DICTO's read ok of box item 7 (Theorem 2 in Lean): PDF + golden-numbers-lean.zip (GoldenNumbers, GoldenModules; identical to the library at 56022f4).

## Group 3 (angles), Lean (19 Dec; standard axioms; controls fail as they must; work copies on the render machine, to merge into the library)
- 006 DICTO-Star: `dicto_star_closure` (ID π − ε, D π − α, J63 π − β read from exact solids; sum 2π) and `dicto_star_edges` (which face kinds). J63's third angle kind is pentagon–pentagon 63.43° (not a second pentagon–triangle angle).
- 019 FUJI Family §5.6/5.7: `no_tiling_cleoIcos`; `no_tiling_cleo_halfcap_antonius` (no tile is a half cap, every tile may be any of the three); `pi_gamma_halftet_indep`. Half cap angles 54.74°, 110.91°, 109.47°, 41.81°; Antonius 110.91°, 108°.
- 051 TI Star: Theorem 4 (a), (b) of #117 extended with the truncated tetrahedron (`theorem4a_copies_tt`, `theorem4b_copies_tt`): no tile is a TI in any tiling by TI, TT and the other listed pieces.
- 034 One Turn Is a Gnomon, Thm B(iv): `wallPole_angle` = ε exactly (wall poles are five-fold axes, |p|² = 10 − 2√5 = (4 sin 36°)²; hexagon pole 2√3/φ²).
- 007 Dodeca-13 §5: KIND A ERROR: planes normal to the five- and three-fold axes meet at 37.38° (= ε) at the least, not 10.81° (`axes_cos_le`, `axes_eps_attained`); the conclusion stands (`wedge_lt_eps`: the 10.3048° wedge, cos 11/(5√5), is narrower).
- 054 Reading the Voids Thm 1: OG Dehn invariants, in progress.
- 018: already in Lean (Dehn5Angles); cite.
- 057 Every Mix (agent, 19 Dec; host ~/lean/nest-057 DictoNesting/Vol/Mix057.lean, standard axioms): all Table 1 volumes proved (roof, X, Y, S = dogstar φ/2, A = cap φ/12, P √2/6, Q √2/48, Q′ φ⁶/96; cube, D, I, large octahedron); A, S, X not convex and P, Q, Q′, Y convex proved; `octa_decomp` (I + 12 cap tetrahedra = octahedron). Appendix A connector table recomputed exactly: all 31 rows agree. Text fixes: Table 1 "checked against direct computation" was partly circular (volumes.py) -> cite Lean; Corollary 1 notation differs from the Lean (state the Lean's basis or cite theorem names); the positive half (cube alone, octet) is not in Lean -> octet/cube tiling agent running (~/lean/pf-057); D + S rests on Hart / #42 (cite); Lemma 2 one-line proof to add; header "(Theorem 2, new)" -> "new within the sources checked". PlatonicFill axioms checked standard.

## 19 Dec (cont.): 054, 099 Lean and drafts
- 054 Reading the Voids Thm 1: PROVED in Lean (library 4ef801a, Packets/OGDehn: og_dehn, cutOG_dehn, og_dehn_ne_zero, cutOG_dehn_ne_zero, similar copies, paper scale; three angles not rational multiples of π by integrality, 2p = −28/109, 276/109, 6916/11881). Standard axioms, rechecked. Paper's edge data: no errors. v4 draft: Thm 1 last step replaced; "Exact certificates" → floating-point Manifold booleans; densest lattice = best of 299 local searches (densest-300.log); "never mapped" qualified.
- 099 Plato's Five in the Octet: 12 Lean modules, 344 theorems, standard axioms (library 34eeb55). Kind A errors found: seats on 5/3 = 15 not 16 (exact); Dodeca-13 outer octahedra all twelve turned by arctan(1/2), none parallel; Thm 3(c) proved only on rungs 1/1–21/13; dual cube listed as new though classical; U ⊃ T needs triangle centres; "disjoint"/"clear of every cap" → meet in boundaries / at tips. 600-cell open share exact 14.1399%. v3 draft placed.

## 19 Dec: released (DICTO "read ok")
- #47 Every Mix of the Platonic Solids Fills Space, Version 4: Zenodo 25417618 (PDF, study zip cea1e4a, platonic-mixes-lean.zip).
- #99 Plato's Five in the Octet, Version 3: Zenodo 25417636 (PDF, platos-five-lean.zip).
- #96 Reading the Voids, Version 4: Zenodo 25417664 (PDF, reading-the-voids-lean.zip).

## 19 Dec (night): 058 Narcissus Keyed, 059 Narcissus and Covenant: Lean + exact
- Lean: library 54e8f11, DictoNesting/Narc058/{Narcissus,Twisted,Covenant,Hepta}.lean, 256 theorems, standard axioms (rechecked, every theorem); controls fail as they must. Generators and exact checks scripts/p058 (gen.py, leanw.py, exact058.py).
- Proved: Narcissus faces/corners/edges, volume √2/4, dihedrals 90/120/135 with counts, regular hexagon, three mirrors, 120° turn, no 60° symmetry; twisted cube (straight join) 11 corners, 6 squares + 6 triangles, √2/2; Covenant (turned join) convex, centrally symmetric, 14 corners, = [0,6]³ + [0,1](2,2,2), six face-to-face translations of length 1 generating fcc (Gram, covolume 432 = vol); Mahler 34/3 about the corner centroid; heptahedron halves √2/8, mirror images (no improper symmetry).
- Exact: layer has exactly two placements (C3v of index 2); each copy has 10 face-to-face neighbours (SS, TT, ST, TS, six random words); TTTT hexagon pairs are Covenant translates on an fcc lattice (not the ball lattice); Kari reversal holds for every column (K = −1, 1/3 only); Culik all-zero layer correct; λ-saturation identical corner sets at 7 values; Thm (c) 32/32 five-layer contexts at λ = 3/8, 2/5 (locality not proved); cut/shadow 27/32 and 3/4; turned B3 permutohedron cannot tile; Narcissus + RD half convex both ways.
- KIND A errors: (1) 059 Thm (d)/§5 Dehn lines hold only on −1/8 ≤ λ ≤ 5/24 (h) and −1/8 ≤ λ ≤ 3/8 (c); exact piecewise forms with cut-offs at −11/24, −3/8 and zero beyond 5/24, 3/8 (exact at every 48th, not between). (2) 059 §4 "only CO and RD turn convexly": false, icosidodecahedron 36° → J34, rhombicuboctahedron 45° → J37. (3) 059 §3 Covenant faces: six are squares, six are non-rhombic parallelograms (1/√2, 1/√6). (4) 059 §2 Mahler 34/3 only about the corner centroid; standard (Santaló) product ≈ 11.0787 (cubic irrational); drop "rational affine image". (5) 059 §4 text vs Fig. 3 caption: text reversed (caption right: straight = TRD, turned 60° = RD). (6) 058 §5 explanation of the four passing TTT words wrong (STSTTT, TSSTTT, TSTTTS, TTSTTT; TSTTTS's run touches neither end; SSSTTT fails).
- Wording: 058 keys = labels (no key solid built); 48/64 = SAT on finite blocks with float contacts (log), the 16 failures all contain TTT; 60° turn = 180° up to the 120° symmetry; 059 Thm (c) "checked over all 32 five-layer contexts at λ = 3/8, 2/5; every stacking if each tile depends only on its five-layer context"; saturation "checked exactly at …"; sheared cells are affine images.
- Next: draft 058 v-next and 059 v-next correction versions citing Narc058.

## 19 Dec (night): record 080 = paper #90 (not #80): remaining golden items in Lean
- Library lib/GoldenMinpoly.lean (namespace Rec080), 47 theorems, standard axioms (rechecked every theorem); 9 controls fail as they must.
- minpoly_tG/tL = X⁴ − 8X³ + 4X − 1, irreducible_pT; minpoly_xG/xL, irreducible_pX (4X⁴ + 8X³ − 18X² + 8X − 1); aeval_xG_pT_ne (x is NOT a root of the t quartic: the #89 (record 079) §9 polynomial is wrong, correction cites this).
- Field witness: distField_eq, eight_cuts_distField (distance field = ℚ(√5) for all eight non-cube cuts, any scale), witnesses *_phi_sq_ratio (two corner squared distances in ratio φ²). Wording at #90's next version: "two squared distances between corners in ratio φ²", not "the two side lengths of a golden face". Cube half of Main Thm (a) (ℚ(√2, √5)) still prose + degree lemmas.
- Rank 6 already in GoldenModules (#90 v3, released). No #90 claim false; #90 v4 not needed for these alone (cite at next version).

## 19 Dec (night): record 063 = paper #95 Pentagons for the Kites: Lean (library c18246b, lib/Rec063; 44 headline theorems, standard axioms, rechecked logs; 14 controls fail)
- Theorem 1 proved: cutOG_eq_og_inter (19·cutOG = OG ∩ 12 tip half-spaces; other 80 faces shared), tips = the 12 off-sphere corners, the other 90 on radius 2/3, penta_regular (side 2/9, diagonal 2φ/9), cog_corner_eq_ti_mid / mu_bij (the 90 corners = (√5−1)·rotZ(edge midpoints) of the library's regular TI, TI edge 4/(9φ) at paper scale; rotZ only a frame turn).
- Exact: vol cut OG (584√5 − 480)/729, vol OG (1240√5 − 1000)/1539, ratio (1963 − 7√5)/1980 ≈ 0.983509; edge ratio √3/φ = sin60°/sin54°; triangle legs √3(√5−1)/9 ≈ 0.2379 (apex cos (9 − √5)/12, base cos² (3 + √5)/24; not separately in Lean).
- Thm 2: angles not kπ/n for ALL n (tp_not_kpi_div_n, hex_not_kpi_div_n from OGAngles). Replace the "n ≤ 30" proof by the integrality method.
- §4: pentagons point-reflected through the edge midpoint (half turn ≡ 36° mod 72°); g² = (290 − 122√5)/405, w² = (10 − 2√5)/45; offset_eq_tipRadius (also cite in #074 §3).
- Bull-horns: adaptor_third (exactly one third of a copy's gap), value (992 − 328√5)/2187 ≈ 0.118230; the bite decomposition (bite = cell ∩ copy, no other copy meets, separated) checked exactly in Python only: say so.
- No claim false. Wording per the list above at #95's next version.

## 19 Dec (night): record 066 Held by Shape Alone: Lean (library lib/Rec066, 185 theorems, standard axioms rechecked; 79 controls rejected)
- Exact Q(φ) coordinates (vertices (a+bφ)/8; JSON within 2e-9), exact contact polygons; locking by exact Z[φ] Farkas certificates checked by the kernel (Rec066.locked_of_chk); free pieces by exact exit motions (checked against every face corner, not only detected contacts).
- Proved: 21/21 interior caps, 3/3 icosahedra, 18 face pyramids locked; 4 free (p012, p042, p050, p057; three down −(1,1,1), one up, as Fig. 3); every locked piece also slide-locked, every free one free by a pure slide; calibration Dyskin 21/21 locked, 12/12 cubes free (cube layer rebuilt, original script not saved).
- No claim false. Wording: "each of the 21 interior caps and 3 icosahedra tested (outer ring not tested)"; exact certificates, not float LP; "every tested piece is locked against first-order motions of that piece alone, neighbours fixed; collective and second-order motions not tested"; contact polygons computed exactly in Python, not in Lean.

## 19 Dec (night): record 073 The Window Law, §4: Lean (library lib/Rec073, 79 theorems, standard axioms rechecked; 15 controls)
- Proved for EVERY stacking: hole_count/valid_iff/exists_valid/valid_periodic (A place o_k = o_0 + φ(L_0) + φ(L_k): the A pattern has the period of the letters, never doubles it); ab_gap (A neighbours of B 8 − [k h] − [k+1 h]; mean 8 − 2h); x_nbrs (8 X + 4 A), a_nbrs (12 X, no A); no_edge_sharing; B–B window-1 shells r² = 2/3, 2, 14/3 (2h, 6 − 6h, 12h); window-2 shells r² = 8/3, 4, 20/3, 8 (2phh, 12 − 6phh, 12phh, 6 − 6phh); face/corner partners; B with 0/1/2 shared faces (1 − 2h + phh, 2h − 2phh, phh); strings h − phh (each counted once); clusters 1 − h (2H included: 0).
- No claim false. Wording: those rows "proved for every stacking (Lean)" instead of "exact on all 555 stackings"; point 17 delete "except 2H"; strings "(each string counted once)". Keep "exact on 555" for window-3/4 shells, clusters of L, empty holes, tetrahedral holes, §4 tally (not done).

## 19 Dec (night): record 071, the eight solids of the OG family: Lean (library f190eba, lib/Rec071, 127 theorems, standard axioms rechecked; 16 controls fail; host jobs rec071-s3/s4/s5 FINAL ok, s and s2 killed for memory then split)
- Symmetry: 60 Z[φ] rotations form a group (rot_mul, rot_inv, rot_inj), each solid mapped to itself (X.rot_bij) and centrally symmetric (X.neg_maps): FULL icosahedral symmetry holds. Proof-method sentence: "the 60 exact rotations and the central inversion (Lean)".
- X.hull_eq, X.corners_eq: listed corners and faces are exactly the hull's (closes the Python gap of CoreCyc for these nine).
- KRE 30 rhombi side² 29/18 − √5/2, 60 kites Kt (1505 + 315√5)/6498 (Lean = 57 × paper); PHE 12 + 20 regular, 60 not, pentagon side² 35/18 − 5√5/6, hexagon 1/27; DPHP decagons ten equal sides, alternating chords; all triangles isosceles, none equilateral; regular faces exactly as tabled; TPH pentagon side² (4014 + 378√5)/109².
- Planes/feet: the 12 five-fold OG planes touch the KRE at one corner each; T(OG) = (2φ − 2)·KRE; exactly 60 TPP corners outside the DPHP, the other 152 give its 152 faces, T(TPP) = DPHP up to scale; 60 of 140 TQH feet outside, = the TQP corners outside the TQH.
- Roundness exact: DPHP 0.558% < TQH 0.929% < PHE 2.237% < TQHD 3.374% < OG 4.280% < KRE = TPH 4.845% < TPP 5.131% < TQP 5.358% (exact ratios in the agent report, copied in lib/Rec071/Round.lean).
- No claim false. Still open for 071: T(P(S)) = S downward, KRE→PHE and PHE→TPP steps, Prop 1 (W6/Q6), Prop 2 (Dehn), shell tilings.

## 19-20 Dec (night): record 074 OG on the Octet Truss: Lean (library lib/Rec074, 106 theorems, standard axioms rechecked; controls fail)
- Proved: 87 OG inside its octahedron, 48 surface corners, 8 joint hexagons on the faces; 88 exact volumes (oct (64+32√5)/81, tet (16+8√5)/81, cap (1108−316√5)/4617, OG share of space (1025−435√5)/114 ≈ 0.45886); 89 keys (1 corner beyond, 3 golden base corners), inside the tetrahedron, disjoint, side face = half envelope rhombus; 91 dented T+ chiral (exactly the 12 rotations keep the keys; all 24 keep the base corners as a set); 92 facing stars point-reflected, offset = tip radius (with Rec063), inner kite corner in line; 93 axial gap √((12170−5378√5)/16245) ≈ 0.0942895; 94 Penrose long diagonal (spokes equal at 72°); 98 envelopes disjoint over the whole lattice, fill 90 − 40√5 = 10/φ⁶, cuboctahedron one third, shares whole rhombus faces; 100 tetartoid 12 congruent pentagons, symmetry exactly T, edges 12/12/6, volume (−146+66√5)/27; 101 envelope touches each RD face at one five-fold point, adaptor (352−144√5)/27 = 2G; 103 envelope meets each octahedron edge at the golden point; 110 face pairing complete and bipartite for every symmetry; keyed volumes as sums of piece volumes (69.50 %, 15.25 %).
- KIND A (X 114): the shell has 230 cells: 162 outer, 60 inner, 0 both and 8 NEITHER (full rhombic dodecahedra); radii 2.4, 5.4 = 5 ≤ a²+b²+c² ≤ 25. Corrected: "230 cells: 162 outer (inward adaptor half only), 60 lining the hollow (outward half only), and 8 between them kept as full rhombic dodecahedra."
- Computed, not proved (wording): 91 mirror part (keyed T− = mirror of dented T+), 94 smaller rhombi, 95, 98 closest distance 0.0827, 101 halves, 106 genus (mesh check), 108 97.7 % (float), F-M kit fillings 90, 96, 99, 102, 104, 105, 109: "verified by computer (exact / float)".

## 20 Dec (night): records 077 (paper #100 Dehn tilers) and 075 (paper #86 HexOct family): Lean (library lib/Rec077 + lib/RecZ, 180 theorems; lib/Rec075, 166 theorems; standard axioms rechecked; controls fail)
- 077 proved: Prop 2.6 golden cuts = exactly the seven; the seven pieces convex with corners 7,10,10,12,12,12,12 / faces 6,7,7,8,8,8,8 / edges 11,15,15,18,18,18,18; B3 26 faces (6 octagons, 8 regular hexagons, 12 rectangles), 48 corners, 72 edges; Mahler maximum (17+√33)/2 only at μ* = (11−√33)/4, roundness max only at t = 1/2 (formulas taken as given); Thm 1.1 for 1 < μ < 2: Dehn = 24√2(3−2μ) ⊗ arccos(1/√3), zero iff μ = 3/2; Thm 1.2(a) μ ≤ 4/3 Dehn 0.
- 077 KIND A: (X1) Table 2.2 caption: piece 1 has 7 corners, pieces 2–3 10, pieces 4–7 12. (X2) §3: B3's hexagons ARE centrally symmetric (regular); B3 is not a parallelohedron because it has 26 faces (Fedorov: ≤ 14). (X3) §9: 11 beyond the uniform case plus n = 8; 12 distinct cut vectors (row 1 = row 5). (Mirror) "mirror pair works" is false: P overlaps its translate P + L(−1,1,0) (interior point ((−12,11),(−5,4),(1,3))/7).
- 077 not done: Thm 1.1 on [2,3] and endpoints, Thm 1.2 for μ > 4/3, B3 at 5/3, Q3–Q8 nonzero, turned permutohedron (statement ambiguous), Thm 2.4 cover certificates.
- 075 KIND A: the grid has 401 weights, not 402 (1/10 is already on it): Abstract, Theorem (ii), §7, methods note.
- 075 proved: power-cell framework (exact site test, cell ⊆ solid and solid ⊆ cell certificates); at λ = −1/8 each piece is a regular octahedron (edge 1, vol √2/3) or regular tetrahedron (edge 1), for hcp and fcc. Wording "whatever the stacking" → "proved for hcp and fcc (Lean); other stackings by exact computation". Break points multiples of 1/96: exact rational check (brk96.py, 160 sub-intervals, 0 problems; c-tile and h-tile over −11/24 ≤ λ ≤ 3/8), not Lean.
- 075 not done: 3/8 brick + twisted cube (link to Narc058.TE), member D hexagonal prism, member B tiles, 42-stacking no-gap/no-overlap (tiles = unions of pieces, need cover certificates).

## 20 Dec (night): record 076 = paper #94 The Silent Golden Station: Lean (library lib/Rec076, 48 headline theorems, standard axioms rechecked; 16 controls fail)
- Proved: 130 icosaxes sums vanish for l = 2, 4, 8, 14, not for 6, 10, 12, 16 (exact ℤ[√5]); 131 CO∩μRD silent (ΣK4 = 0) iff μ = 1 + √((6√30 − 31)/17) ≈ 1.33105, 26 planes give CO∩μRD; 132 corner regimes 32/48/24/48/12 (face census 6 squares + 12 hexagons not formalised); 133 mean K4/r⁴ = −1/10 (the CO's) on [3/2, 2] since a + b = 1 (answers the open question); 134 tetra sweep silent iff μ = μ₁ = 1 + 2√(√10 − 3) or 1/μ₁, neither golden nor 3/5; 136 b⁸ − 28b⁶ + 70b⁴ − 28b² + 9 > 0 on [0, 1]; ΣK4 = 0 iff μ = φ, ΣK8 = 0 iff φ or (√13 − 1)/2; 138 K4, K6, K8 harmonic; 139 Q6 zeros μa = 1 + √((17 − √273)/4), μb = 2 + √(5 − ∛112) (closed form new), neither Unborn Axes nor truncated cube; 144 Prop 4 Delian walk (Q4 only at t = 1/9; two Q8 zeros 0.0952, 0.2043; never together; T(t) never Q4-silent; Q6(T) zeros 0.5602, 0.7731).
- Confirmed X: 135 (3 + 2√5)/11 and 5 − 2√5 are two different cuts (mirrors of t = 1/φ² and 1/(φ + 2)): "or" → "and", name each; 137 K8 sums are 24 × (four quadratics), not 6× or 3×; 140 dodecahedron Q6 = √11/9 ≈ 0.36851: print 0.369 (or 0.3685), not 0.368.
- Also: T(t) Q6 zero 0.773 (0.77313), not "~0.774". Wording: the Meyer step ΣK_l = 0 ⇒ Q_l = 0 is classical, not formalised; Prop 3 volumes (max 15.387) and "Q8 stays above 0.155" stay numerical.

## 20 Dec (night): records 078 (paper #77 Face to Face) and 079 (paper #89 Golden Cuts beyond Plato): Lean (library lib/Rec078 43 theorems, lib/Rec079 66; standard axioms rechecked; controls fail)
- 078 proved: Table 1 exact (apex cosines 1/3, −1/3, 0, √5/3, 1/√5; side/base 3/4, 3/8, 1/2, (5+√5)/8; base and side dihedrals); §4 J13 edges all 1, equator r² = (5+√5)/10, apex height (5−√5)/10, volume (5+√5)/12. Not done: edge-star count 26/20.
- 078 X confirmed (wording): Table 2 caption "repeat those of Chapter 3 exactly" is wrong (17 pieces / 772 solids vs 21 entries, 0/0/1): drop "exactly" or state the relation; Conclusion must restore "or these three together".
- 079 proved: Main Theorem (b), (c) and Icosaxes: 120-cell (600 corners, exact ℤ[φ]) sections at depths exactly 1/φ², 1/φ, 1/2 by an all-pairs check; matchings with one squared-distance factor (4−2φ, 2+3φ, 29+45φ; Icosaxes 3−√5); ID volumes 13/2 + 97√5/30 and 395/54 + 17√5/6; Theorem 3 Catalan part: no golden cut on the five kis solids nor the two deltoidal or two disdyakis solids. Cited standard facts: section = hull of corners and edge crossings; uniform scaling bijection = similarity.
- 079 KIND A / X confirmed: (1) point 21 corner counts (60, 60, 12, 12) in the listed order, pairs (1,770, 1,770, 66, 66); (2) hook "every slice is a tetrahedron with its corners cut off" true only for 0 < h < 1 (h ≥ 1 uncut tetrahedron, h = 0 octahedron); (3) §9 "everything in ℚ(√5)" false (rectified tesseract rational, golden cube depths involve √2): restrict; (4) §9 minimal polynomial: cite GoldenMinpoly (minpoly_xG, irreducible_pX, aeval_xG_pT_ne); (5) header says version 1 / DOI 23917932 on the Version 2 page: use 10.5281/zenodo.24091298 (or concept 23917931) and "version 2".
- 079 not done: §5 rhombic volumes (fields beyond ℚ(√5)), Theorem A Gröbner, Theorem B set identity.

## 20 Dec (night): records 081 (Star Cores) and 082 (HexOct): Lean (library lib/Rec081 139 theorems, lib/Rec082 319; standard axioms rechecked; controls fail)
- 082 proved: §8 keyed tiles = binary counter, every W×n window exactly one valid filling (rows read i+1 mod 2^W); §5 reach at λ = 1/10 (tetrahedral pieces reach exactly the neighbouring ball centres), flat iff λ ≤ −7/24, interlock above, touch at −7/24, for EVERY stacking (192 windows cover all). Wording: "We prove, exactly" may cite Lean; Cor. (ii) and the reach claim hold for every stacking, not only 32 contexts. F-H main theorem not attempted.
- 081 proved: periods of the core chain for all 32 library shapes (X_{e+2} = s·X_e; s = (5+2√5)/15 for the 21 Ih shapes, 1/3 OCD Stella/OTT/Lahdeli, 1/9 Alice/White Rabbit/Triskelion/Samson, DBT (17−5√5)/82); edge sign lemma. Count reconciliation: library holds all 29 paper shapes (Samson C2/CoreCyc, Lahdeli ZT/CoreCyc); entry turns 2/22/5 match.
- 081 KIND A / X confirmed: (1) "octahedral" label for OCD (Th), OTT (Th), Lahdeli (D3d) wrong: "cube-type scale t²/3"; (2) §5 deficit range is 0.07 % (Alice) to 4.4 % (Walrus), exact in ℚ(√5), same at t = φ and 2: "0.07 to 4.4 per cent"; (3) point 20: no core at turn 2 for exactly Mad Hatter, March Hare, Jubjub, Haigha, Hatta, Red King, Walrus: "five of the nine Queens' slices (Mad Hatter, March Hare, Haigha, Hatta, Walrus), Jubjub and the Red King"; turn counts 11 + 7 + 1 (Tweedledee) = 19.
- 081 exact (Python, ℚ(√5)), not Lean: OCD Stella, DBT, OTT fill the hull exactly (volumes equal, pieces inside, all pairs separated: 29,403 / 11,628 / 14,535 pairs); cite as exact computer check. Not done: certificates for the 19 no-core shapes, E items.

## 20 Dec (night): entry group 7, exact ℤ[φ] solids: Lean (library lib/Grp7, 118 theorems, standard axioms; 48 controls fail)
- Vacuous CoreCyc scale_eq: true replacements exist (Rec081 chain_step, coreOf_smul, <Shape>.period). FOLLOW-UP: delete the 33 old `scale_eq` theorems from lib/DictoNesting/**/CoreCyc (private, cited by no paper) and point their docstrings to Rec081. For 051 Prop 5 cite Rec081.TiStarCore.period ((1/3)·W₂ = ((5+2√5)/15)·W₀).
- 009 proved (O polar of H, 90 corners = TI edge midpoints, face kinds and counts, core rTI, hull jtI). Wording: "no corner of O lies in the interior of H: 90 on H's faces, 12 outside".
- 010 proved (radii, 90 edges, 60 congruent faces, insphere, no midsphere, ico/dodeca edge 9/φ⁴, M share (12959 − 2753√5)/19118 ≈ 0.356). KIND A: (1) Table 1 edge lengths swapped: five-to-three edges (60) squared 14/9 + 2√5/27, three-to-three (30) 94/81 + 14√5/27; (2) midsphere line "2 + 20√5/27" wrong: edge-line distances² 577/327 + 86√5/109 and 161/81 + 8√5/9 (which edge kind each belongs to: numerical only).
- 011 proved (face angles cos² 1/9, 1/3, 1/3; insphere 7/4 + 3√5/4; no midsphere; edge ratio² 9/5). KIND A: (1) edge lengths swapped: five-to-three (60) squared 5/3, three-to-three (30) 20/9; (2) midsphere line "25/12 + 2√5/3" should be 2 + 2√5/3 (35/18 + 5√5/6 correct).
- 016 proved (12 regular pentagons, 30 rhombi, 60 isosceles triangles, 180 edges, two dihedral angles, face distances 3/2 and √((43 − φ)/20), no insphere, planes = jtI's 90 + TI's 12, volume (189√5 − 365)/4). Wording: exact values replace app decimals.
- 022 proved (least s = 81/8 − 27√5/8, least t = (170 + 2√5)/361 at the stated sizes; loose nests; vol(Iφ³) = φ⁹ vol I). "O and D cross" NOT proved: in the cycle frame D′ lies inside O; the paper must say which D (the Dharma's). State the sizes.
- 026 proved (ii) nests with contacts, (iv) reciprocation in radius² 15 − 5√5 as exact polar equalities. (i) already in library.
- 034 proved: volumes strictly grow along the 11-step chain; vol RT = (81/φ²) vol I, vol M = φ⁸ vol I; rTI −15/2 + 73√5/8 ≈ 12.904, jtI −3465/38 + 900√5/19 ≈ 14.734 (compare with Table 2 at the version).
- 053 proved, no error: 20 regular hexagons + 60 kites, valences 12/30/60, 180 edges, radii, face distances (no insphere), edge distances (no midsphere), two dihedrals 156.20°, 156.72°, central symmetry, volume (1240√5 − 1000)/1539.
- Not started: 051 S items, 052, 055, 056.

## 20 Dec: entry group 5, lattice counts (records 012, 014, 015, 024, 028): Lean (library lib/Grp5, 190 theorems, standard axioms rechecked; 17 controls)
- 012 Kagome Hulls: multiplicities ≤ 2, shares ≤ 1 cell, neighbour counts 6, 8, 12, 12, 8, 14; rhombo8 perfect double cover, rd33 covers; exact histograms (octa6 3/4 and 1/4). Wording: 0.7656 is a finite-window measure, exact 3/4; "n corners ↔ n neighbours" an observation; 8⅓ Jewels rests on volumes not proved here.
- 014 Spheroid-13: 183 index-13 sublattices, 8 tile, the 24 rotations act transitively, point group order 6, lattice = kernel of x + 3y + 9z mod 13, paper basis covolume 26, short vectors 6/2/6 at 10/12/14. Voronoi, SQP, roundness numerical.
- 015 ATOM-13×13: 8 index-13 tilings for each block, unimodular maps, Jewel 13 tiles. Wording: integer neighbour coordinates read off float geometry; seven blocks overlap-free (20,000 samples) empirical.
- 024 Fibonacci spine: five cubes among the 20 directions (exact ℤ[φ]); W² = 64/81 + 128√5/405, t_c² = 8/9 + 8√5/45; chain with |h| < 45: 53 points, 33 L + 19 S, L = φS, Fibonacci factor; the paper's "54 points, 33 long, 20 short" holds only with the script's cutoff |h| < 45.37 (extra point (27, −16)). Wording: say which cutoff. Departures: exactly four points, none with |h| < 12.81. State the assumption (hexagon directions = 20 three-fold axes). Not in Lean: removed copies = window points (overlap geometry, cite script).
- 028 DICTO Jewel: 4, 12, 25 lattices (index 8, 12, 16), stabilisers 12, 24, 6, classes 2, 1, 9 under the pyritohedral group (6 under the full cube group: name the group), face counts 228, 288, 396 (rely on 60 faces per Jewel, geometric).
- No claim false.

## 20 Dec: record 040 = #65 The Red Queen 120-cell, §2: Lean (library lib/Rec040, 31 theorems, standard axioms; 10 controls)
- Proved, nothing false: 600 corners = the White Queen's cell centres (rq_corners); 1200 edges, joined iff cells share a triangle (rq_edge_iff, rq_degree, rq_edges); 720 regular pentagons each in exactly two cells (wq_edges, rq_pentagon, rq_pentagon_inj); 120 cells, regular dodecahedra (rq_cell, rq_cell_inj); fifteen corner layers 20, 20, 30, 60, 60, 60, 20, 60, 20, 60, 60, 60, 30, 20, 20 = the Cleo shells (rq_corner_layers); nine cell layers 1, 12, 20, 12, 30, 12, 20, 12, 1 (rq_cell_layers).
- Wording: "checked exactly (13 of 13 checks)" → "proved in Lean (Rec040)"; regularity as congruence (all distances, factor 2 − φ); say the layers are grouped by height along one White Queen corner (the axis of one cell). Not in this group: §3 shadow ratios, §5 spike = φ × base, §6 atlas and polars.

## 20 Dec: records 051, 052, 056 (055 not started): Lean (library lib/Grp51, 571 theorems, standard axioms rechecked; 27 controls)
- 051 TI Star: all S items proved: Theorem (a) at s = 2 and φ (K corners = 32 tips, 60 faces a, b, b), Table 2 volumes exact, Props 2-5 (polar chain, star chain = growth chain for all s > 0, gain_inv), Kepler hulls, Table 1 pyramids. No false claim. Wording: Table 2 caption "recognised, not proved" → proved; Prop 3: ITI lies INSIDE D* at s = 2 and crosses it at s = φ, DTI crosses I* for both; Table 1 closed forms: pentagonal pyramid (35 + 13√5)/48, hexagonal 3√(14 + 6√5)/8 = (9 + 3√5)/8. Not done: layer fills as tilings (Theorem (b)/(c)), Prop 5(d).
- 052 Aristotle's Pyramid: Antonius a trigonal antiprism (antonius_antiprism); icosahedron + 6 roofs = octahedron (cite Mix057.octa_decomp); densities (175 − 75√5)/12 and (5 + √5)/8 per cell (octet / cube lattice classical inputs). Wording: "every statement proved" holds with these citations; densities "per cell".
- 056 OG in the gyrated octet: DBT = triacontahedron cut by x + y + z = ±2φ, OTT = triacontahedron ∩ octahedron; corners 30/24, faces 32/38, edges 60/60, face kinds, volumes, full symmetry groups D3d (12) and Th (24) (the last step, isometry fixing the centre linear, stated not formalised); five-fold corners on the octahedron edges. Not done: §2 joint hexagon and "pyritohedral" fix, §3, §5, §6 (36 contacts, 55.02%), §7 (52.89%), §8.
- 055 Golden Bodhi pyrochlore: not started (pieces must be rebuilt exactly).

## 20 Dec: entry group 11 (records 005, 018, 019, 023): Lean (library lib/Grp11, 152 theorems, standard axioms rechecked; 20 controls)
- 005 Chain of Karma, KIND A: "φ²·AXE cannot be rebuilt from the edge-1 kit" (abstract, §3; also 018 §5) is false once J2 is in the kit: φ²·AXE has the Dehn invariant (phi2_axe_eq_kitWord) and volume (volume_phi2_axe_kit; J2 volume (5 + √5)/24 taken as the classical value) of 5 AXE + 3 CLEO + FUJI + 2 J2, so by Sydler it is scissors congruent to that kit. True: no cut into the seed's own pieces (icosahedra, AXE, CLEO, FUJI) for φ²·AXE, φ²·CLEO, φ²·FUJI (phi2_no_dissection); φ²·CLEO and φ²·FUJI match no whole-number kit with J2, J11 (phi2_cleo_no_nat_kit, phi2_fuji_no_nat_kit). Proved: vol φ²·AXE = 9 AXE + 2 FUJI + 2 CLEO, piece volumes as sets, chain counts 13ⁿ, 3:1:1, gaps 100(13ⁿ − 1)/12, totals 113, 1569, 20497, share 70 − 31√5, FUJI apex. Wording: as the report gives (seed pieces only by Dehn; with J2 φ²·AXE can be cut, by Sydler).
- 018: t1′ built exactly, Dehn invariant and volume (√5 − 2)/12; vol FUJI = 3 AXE + CLEO + t1′ but the Dehn invariants differ, so FUJI is not that union (fuji_no_dissection). Not done: CLEO inside FUJI grows to 1.023 (label float); "FUJI is new" wording. §5 same change as 005.
- 019: Cleo-Icos Dehn invariant −3·(4⊗β) ≠ 0, Antonius = −2 times it; octahedron volume sum 20φ²/24 + 12φ/24 = φ⁶/6 (dissection itself not done); §5.2 hexagon sides 2:1 at t = 1/2. Not done: §5.3, §5.5, §5.6, §5.7 glue.
- 023 Theaetetus: exact coordinates built (the paper gave floats); shell plane at twice the core inradius; inward pyramid has the Cleo-Ico's edges; Sphen, Sphenion, Aetos edges; volumes 3 : 2 : 1; antiprism = 4 Cleo-Icos; Aetos = √5 Cleo-Icos; vol ID = I + 12 Aetos + 20 antiprisms. Not done: 185-piece star, contacts and rigidity (keep "sampled"), the hollow, 33-solid dissection as sets, Kion as a set, fusions.

## 20 Dec: entry group 10 (records 046, 049): Lean (library lib/Grp10, 101 theorems, standard axioms rechecked; 13 controls)
- 046 (#71 Real Materials III): nothing left; v2 already cites StackingWords edge_pairs, hex_10H/18R/14H/24R, lpso_hexagonality, iron_10H_eq_mg_10H. The rest is decimal / published data.
- 049 (#74 Spin Ice and Kagome Magnets), all proved for every atom of every stacking, nothing false: 12 hexagons per atom, boats 18 n_h and chairs 24N − 18 n_h per period, i.e. 3h/2 and 2 − 3h/2 (boat_sum, chair_sum; chair = centrosymmetric); 24 octagons per atom, 3 per tetrahedron (eight_loops); shells between cubic and hexagonal for every stacking, atom and n (shell_between), 4H kinds 24, 42, 66 and 25, 44, 67; hexagonal excess ≤ 4.8% (2/42 at n = 4) for n ≤ 6 (all-n bound not done); Mn₃X: "no two X touch" = Rec073 model, 8 Mn + 4 X, each Mn a corner of 2 Mn-only octahedral holes, 2 + 6 triangles. Wording: "counted on 3C, 2H, 4H, 6H, 9R" → "proved for every stacking (Lean)" (§2, §4, abstract); define chair; §3 "4H in between, up to 5%" → the shell_between statement and ≤ 4.8% for n ≤ 6; cite loop_count_eq. Theorem 2 (kagome planes) not in Lean.

## 20 Dec: entry group 12 (records 008, 025, 027, 029, 030; 031 not done): Lean (library lib/Grp12, 368 theorems, standard axioms rechecked; 25 controls)
- 025 OCD Stella, KIND A: "copies meet face to face across all 8 joints" (abstract, Table 1) is false: the neighbour's joint triangle is the same triangle turned 180° in the common hexagonal wall; no corner coincides, the two overlap in a hexagon (ocd_joints; control c025_face_to_face fails). Wording: "copies meet across all 8 joints in a common wall (each joint triangle meets its neighbour's, turned 180°, in a hexagon)". Proved: fill 151/2 − 267√5/8 ≈ 0.8712, 6 hexagons + 24 quads + 20 triangles (8 joints), exactly the 24 Th symmetries, centrosymmetric, mirror = 60° turn. Not done: hull C, seed gauges, §3 crystals.
- 008 Jewel: volume 12, roof (1 + √5)/3, D ∩ stella (√5 − 1)/3, carved roof 2/3 (cube edge 2). Wording: 22.24° (cos = φ²/(2√2)) is the angle of the 48 wall EDGES off the nearest two-fold axis; the wall planes contain a two-fold axis, so "walls 22.24° off every axis" is wrong. Hexa items not done.
- 029 Dogstar: volume 6 − 2√5 = (3 − √5)/32 at the unit, inside its stella, roofs meet only in faces; neighbouring dodecahedra do not overlap, two apart do not touch. Not done: "meet in exactly one rhombus".
- 027 OG family: shares exact (OTT 176/3 − 26√5, DBT 493/6 − 73√5/2, OG Rec074); Table 1 exact for OG, OTT, RT; DBT keeps ONLY the (1,1,1) three-fold axis (note in Table 1); DBT leaves the octahedron, envelope leaves the layer; envelope ∩ its h-mirror = 2 corner volumes. Not done: caps congruent up to hand.
- 030 slide: 22-plane solid = hull of D0 and D0 + u, volume 20 + 8√5, void 4√5 = (2/φ)³(φ³ + ½) (confirms φ³ + ½ at edge 1), 12 pentagons + 10 parallelograms with angles 45°/55.1°/69.3° in counts 2/4/4 (confirms Fig. 4). Not done: the general stretching theorem, other Platonic solids.
- 031: not done (F7 volumes, cosines, Bain 2 + 2√2 needs ℤ[√2]).

## 20 Dec: correction drafts placed
- 059 = #98 Narcissus and Covenant v2: narcissus-covenant-v2-correction-2012-0559.pdf (papers/2026-11-04-hexoct-narcissus/v2). Theorem (d) lower lines found exactly 20 Dec: h s = 36(λ + 11/24) on [−11/24, −1/8], c s = 0 on [−11/24, −3/8] and 48(λ + 3/8) on [−3/8, −1/8] (exact at every 1/48).
- 058 = #97 Narcissus Keyed v2: narcissus-keyed-v2-correction-2012-0603.pdf (papers/2026-11-05-keyed-narcissus/v2).
- Both wait for the exact 7-XXIX / 66-92 proof (agent running) and the Narc058 zip; release needs DICTO's read ok.

## 20 Dec: records 055 and 031: Lean (library lib/Grp55, 344 theorems, standard axioms rechecked; 26 controls)
- 055 KIND A (count): §6 "48 convex edges of G′ at 36°": 8 overlaps × 6 rim edges = 48 per ENVELOPE; each overlap is shared by 2 copies, so a copy's cell holds 24 (48 half-edges). Wording: "its 24 convex edges per cell (48 per envelope) all open at 36° (exact)"; drop "(float)". Angle proved exactly (cos = −φ/2).
- 055 proved: GBPC volume (−44 + 20√5)/2187, 4 corners, edges, ratio, = central pyramid of the great icosahedron (scale 2/(9φ²)), 24 congruent; slab thickness (−8 + 4√5)/9 = 2 h_oblate(e); Bull-horns volume (18728 − 6296√5)/41553, a third of the gap, centrally symmetric, mirror y = 0 (not done: one solid, without holes); crossing zone 12 corners, 10 quadrilaterals, 2 golden rhombi on five-fold axes (drop "(float)"); Bodhi faces perpendicular to the 15 two-fold axes. Wording: the GBPC is similar, ratio 1/3, to the envelope's three-fold corner.
- 031 proved: F7 volumes φ² + 2 and φ³ + ½; exact angles (60, 60, 36, 36 / 36, 36, 72, 72 / cos² 5/8 and (7 − 3√5)/16; decimals 37.76°, 82.24° not proved); nonparallel, no three coplanar, free lines; two-fold axes; faces (F7a, F7b), every edge 1; Bain ED volume 2 + 2√2, faces. Not done: C2h symmetry, tiling; "why exactly two members" needs a written argument.
- 079 = #89 Golden Cuts beyond Plato v3: golden-cuts-beyond-plato-v3-correction-2012-0606.pdf.
- 055 = Golden Bodhi Pyrochlore v5: golden-bodhi-pyrochlore-v5-correction-2012-0611.pdf.
- 078 = #77 Face to Face v3: face-to-face-v3-correction-2012-0617.pdf (Chapter 3 caption, three-together restored, J13 exact, Lean).
- 20 Dec: Narcissus halves EXACT (lib DictoNesting/Narc058/SixHalves, 107 theorems, standard axioms, 46 controls): six halves (7-XXIX) fill the right triangular prism under D3 about the half-layer corner, cuts at thirds; twisted cube = four halves (two rotated, two mirrored) = 66-92. #97/#98 v2 drafts updated: narcissus-keyed-v2-correction-2012-0619.pdf, narcissus-covenant-v2-correction-2012-0619.pdf (earlier drafts removed). Chirality of the half: exact integer check outside Lean; F42 cited from Federico Table I.
- 024 = A Fibonacci Spine v5: fibonacci-spine-v5-correction-2012-0620.pdf
- 049 = #74 Spin Ice and Kagome Magnets v3: spin-ice-kagome-v3-correction-2012-0624.pdf
- 051 = #78 TI Star v4: ti-star-v4-correction-2012-0629.pdf (open: Lean cover of the layer fills, Theorem (b), (c), Prop 5(d))

## 20 Dec: record 031 (#50 One Move Each) main theorem: Lean (library lib/Grp31, 252 theorems, standard axioms; 15 controls, refuted)
- Proved: Table 1 solids (Bain RD, hexagonal ED, classical ED, Bilinski, 60° rhombohedron; Bain ED z, F1) tile by translation, exact volumes, full isometry groups (D4h, D2h, D4h, D2h, D3d; C2h); classical gluings; TO = Z(6 zones), single deletions = regular-hexagon ED, perpendicular pairs = Bain RD, 60° pairs = hexagonal prism, stretch zone deletion = Bain RD; perfect point; F7a/F7b tile, C2h, volumes; Prop 3(a) (γ = π/5, α = β = π/3) and 3(c) (all 15 pairs; two gluings; the other 14 sign placements overlap); 13|24 stretch leaves ℚ(√5).
- No kind A. Wording: §3 "a hexagonal prism" → oblique hexagonal prism (2 regular hexagons, 4 rhombi of 60°, 2 squares; C2h, volume 3√2/2); §5 "in two ways" + "and in no other placement of the four parallelepipeds"; §4 "this is why F7 has exactly two members" → field + axis argument (13|24 stretch tiles but leaves ℚ(√5)); §7 status: corners, volumes, symmetry groups, tilings, congruences now "Proved (Lean)". Not done: Theorem 2, Prop 3(b) (proved in writing), "exactly two" among all dissections.

## 20 Dec: record 051 TI Star layer fills: Lean (library lib/TiStar, 21 main theorems, standard axioms; 18 controls fail)
- Proved for s = 2 and s = φ: Theorem (b) K(s) = TI*(s) ∪ 150 pieces, (c) s·TI = K(s) ∪ 150 pieces, Prop 5(d) hull of C's tips = C* ∪ 150 pieces; pairwise disjoint interiors, none meeting the inner solid; vol TI* = s·vol TI, vol C* = s·vol C. Nothing false; "double precision, covering not proved" wording replaced in the v4 draft.
