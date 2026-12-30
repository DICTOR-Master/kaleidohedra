# Gap triage of the Concordance (study 2026-11-09)

**Conclusion.** 51 open items triaged (ranked: 8 open rows + 2 residuals of settled rows; loose: 35 open of 37, four of them merged with their ranked twins, 2 closed today and skipped; weak: 3 rows; ledger: 7 groups still OPEN, RUNNING or UNDECIDED). Counts: A 26, B 5, C 6, D 4, E 10. The ten best A-gaps fall into five boulders; four items are contradicted or answered by later results (loose 24, loose 26, weak 1, ranked 1 corrected today), and the ledger holds results from 4 Nov never read (entries 19, 23, 37, 38, 40).

**Status: DONE** (desk triage; no computation). DICTO's review of 9 Nov 2026 found the gaps not pushed to conclusion; this table is the plan to push them.

Sources: concordance.json (gaps.ranked, gaps.loose, gaps.weak, ledger entries 0–59 via ledger-digest.txt), the studies of 4–9 Nov named per row, papers/polar-line-outline, #80 and #45 abstracts. Data: gap-triage.json (built by build_triage.py).

Categories: **A** closable now with existing tools; **B** reduced to one named lemma; **C** needs a new idea from DICTO; **D** belongs to the one-piece aim; **E** not mathematics / housekeeping.

## Ranked plan: top 10 A-gaps by value/cost

1. **L29 #86** (B1, small) — Tower move: proof over whole stretches (exact at 402 weights). First step: take the break points as the walls; on each stretch check the move with λ symbolic (linear corners) at one interior point plus the walls.
2. **L28 #80, #81** (B1, medium) — Exact edges of the open windows (cube s 49/80–59/80; dodecahedron 87/80–99/80). First step: run the T chain with s as a symbol and find where the face structure of the third step changes; the window edges are among those roots.
3. **L22 #61** (B1, medium) — Swap Rule for s < 1/4 (pieces reaching two gaps). First step: extend the circuit list to pieces reaching two gaps at s = 1/6 and check the window ends as circuit lines.
4. **R3 #91, #76** (B3, medium) — #91 Lemma 6 (120-cell cell rule) exact, so that the 600 × 120 result becomes a theorem. First step: build the three #76 stations (μ = (9+√5)/12, (11+3√5)/20, (15+8√5)/38) exactly and verify Lemma 6 there; then state Lemma 6 in general as the remaining lemma.
5. **L25 #76** (B3, medium) — Exact atlas in Q(√5); proof of part (3). First step: rebuild the atlas stations exactly (they are #91's uniform stations, cross-link 3) and prove part (3) station by station.
6. **L0 #92, #93** (B4, medium) — Centre-pyramid leftovers: tilings not face to face (#93: 7 edge and 3 face combinations); TRD centre pyramids; octahedron pyramids conjecture. First step: finish the TRD control and prior art (small); run the 10 non-face-to-face combinations of #93 as SAT tests.
7. **L18 #53** (B2, medium) — Exact walks of three-kind networks (Observation 3 has its own row). First step: walls become lines S₀ = λ₁S_A + λ₂S_B in the weight plane; run the #57 census engine on one three-kind network (perovskite).
8. **L20 #55** (B2, medium) — Weight walks of σ, Z, C15 and other Frank–Kasper phases; 4D two-kind walks. First step: feed σ, Z, C15 site lists to the census engine; flips by the flip formula.
9. **R13 #35, #91, #34** (single, medium) — Closing solid for the loose step O ⊂ rTI (Vajrayana cycle); the 9/φ⁴ coincidence; a physical build. First step: test every #88/#91 golden-cut station S for O ⊂ S ⊂ rTI exactly and for tightness; 9/φ⁴ = #34's tightest cycle, cite rather than explain; the build goes to E.
10. **L36 #62** (B3, medium) — Six all-triangle 600-cell slices (28, 30, 32, 42, 48, 72 corners); equilateral forms of five patterns. First step: solve for the exact heights where every face is a triangle (incidence events on the height slider).

## Boulders

- **B1 Walls along the sliders, exactly**: One study: take each slider whose events are already located in floats, make the slider a symbol, and read the walls as determinant roots (Hopscotch incidence events). Closes #86 (whole stretches), #80/#81 window edges, #61 Swap Rule for s < 1/4. Gaps: L29, L28, L22.
- **B2 Weight walks with more kinds**: One engine run: the flip formula with two weights turns every wall into a line in the weight plane. Closes the three-kind walks of #53 and #56/#57 and the Frank–Kasper walks of #55. Gaps: L18, L21, L20.
- **B3 Exact golden 4D stations**: One set of exact Q(√5) builds of the #76/#91 stations serves #91 Lemma 6 at the stations, #76 part (3), #91's factor 2 and tilted slice, and the all-triangle 600-cell slices of #62. Gaps: R3, L25, L32, L36.
- **B4 Pyramid tilings by SAT**: One SAT batch on skewed tori: TRD pyramid control, #93's ten non-face-to-face combinations, #47's smallest face-to-face kit, and the RT pyramids (unread result first). Gaps: L0, L13, R8r.
- **B5 Censuses with prior art**: Desk censuses with the existing scripts plus a library check each: Star and Star Halo of the classical solids, Archimedean stretches, golden split in the other AXE networks. Gaps: R6, R12, R11.

## Questions for DICTO (category C)

- **L4 (#36)**: What counts as the golden fill of the 10.22% bcc leftover: golden rhombohedra only, or any pieces whose corners are golden?
- **L8 (#41)**: What makes a Hexa of the third level: Hexas built again from Hexas (at which scale), or a new kind of join?
- **L17 (#52)**: For the web of the keyed bond: should the keys appear as a second colour of bond in one network, or as their own network beside the Web of Bonds?
- **L26 (#78)**: When you match the TI Star's dodecahedra to the Red Queen's nine layers, do you mean layers by distance from the centre, one dodecahedron per layer?
- **L30 (#87)**: For a solid with no single centre, which point should the Vacuus be built around: the centre of mass, the centre of the largest ball inside, or a point you choose?
- **L34 (#90)**: Beyond the shadows, which picture do you want: golden and silver cuts mixed on one solid, or one higher-dimensional lattice that casts both?

## Contradicted or stale premises

- **R1 (#89, #91)**: CONTRADICTED and already corrected today (dual-sweeps): #89's golden rhombic cuts are not on the second dual sweeps; #91's theorem covers regular P only
- **R8r (#93, studies 2026-11-04-rt-pyramids)**: stale: a result exists unread
- **L0 (#92, #93)**: stale wording: three of its four items are settled
- **L5 (#36)**: possibly done: og-pentagons computed a Bull-horns adaptor for the cut (golden) OG
- **L10 (#43)**: stale wording: Conjecture 2 is proved
- **L18 (#53)**: stale wording: most of the row is proved
- **L24 (#74)**: CONTRADICTED: #102 proved it (Nagle 1966, Thorpe 1972 credited)
- **L26 (#78)**: CONTRADICTED in part: #80 shows 89 is a prime the number field allows, typical, not special (the "why 89" half is answered)
- **L32 (#91)**: premise to restate: dual-sweeps shows two-orbit solids live on a plane of cuts, not on one sweep line
- **W1 (#48↔#55, #89/#91↔#51/#53/#57, #43↔#80, #12↔#38a)**: CONTRADICTED in part: #43 Conjecture 2 ↔ #80 is proved (#43 v2 Theorem 4), no longer suggestive
- **Q8 (tetra-sweep census)**: stale RUNNING entry
- **Q26 (tetra-sweep)**: stale RUNNING entry
- **Q34 (Narcissus)**: stale RUNNING entry
- **Q38 (halves)**: stale RUNNING entry

## Every gap

| id | list | source | gap | status | cat | tool / lemma / question; first step | size | Hopscotch |
|---|---|---|---|---|---|---|---|---|
| R3 | ranked 3 | #91, #76 | #91 Lemma 6 (120-cell cell rule) exact, so that the 600 × 120 result becomes a theorem | open, untouched (cross-link found 4 Nov: #76 edge-equalising cuts = #91 uniform stations) | A | lemma: Lemma 6 for every μ (the general cell rule) stays a named lemma after the stations; tool: exact Q(√5) hull builds; #76 exact constructions; first step: build the three #76 stations (μ = (9+√5)/12, (11+3√5)/20, (15+8√5)/38) exactly and verify Lemma 6 there; then state Lemma 6 in general as the remaining lemma | medium | yes: sphere row, stations are walls of S(μ) = P ∩ μP* |
| R5 | ranked 5 = loose 23 | #66, #67, #84 | Hexagonality Law for the Laves big atom on every stacking (exact to 6 layers) | open, untouched; the big atom reads three layer types, so the one-layer law does not reach it | B | lemma: Three-layer Window Lemma: the big atom's neighbour counts are a linear function of the frequencies of c/h words of length 3, and the Swap-type combination of #84 makes them a line in h; tool: Window Law (#84) at g = 3; exact stackings to 6 layers; first step: write the big atom counts as a function of length-3 window frequencies on the 42 exact stackings and solve for the linear form | medium | partly: paraboloid row (weights), the law itself is a counting identity |
| R6 | ranked 6 | #80, census scripts | Star and Star Halo of all classical solids: a full map of known and new stars and halos | open, untouched | A | tool: star-cores census scripts + #80 exact gains; reference library for prior art; first step: run the census on the 5 Platonic, 13 Archimedean, 13 Catalan solids exactly; list each star and halo with its gain; then library check | medium | partly: the star chain is a growth slider with #80 gains as its eigenvalues |
| R9 | ranked 9 | #57, #93, studies 2026-11-04-trd | The TRD DICTOnode in a paper (TRD as the RD's h partner) | STUDIED (note The Turned Twin, read ok); clock positions of the turned node fixed today; paper not written | E | tool: writing; first step: draft the HexOct-volume chapter from the read-ok note and today's exact clock drawing | small | no |
| R11 | ranked 11 = loose 2 | #48 | Golden split in the other AXE networks (new convex pairs); printed keyed sets | open, untouched | A | tool: #48 method and its uniqueness theorem; exact Q(√5) builds; first step: list the AXE networks not treated in #48 and run the split at t = φ on each; printed sets go to the build list (E) | medium | partly: the golden split is a metric event (linear edge-ratio factor) on the t slider |
| R12 | ranked 12 = loose 14 | #49 | Archimedean stretches and caps; prior art for the five-fold stretch | open, untouched; the theorem covers every equal-edged solid, listing and prior art remain | A | tool: Polyhedral Stretching Theorem (#49) + reference library; first step: enumerate stretches of the 13 Archimedean solids by their axes; library check for the five-fold stretch (Johnson solids, near-misses) | medium | partly: a stretch is a scale slider |
| R13 | ranked 13 = loose 3 | #35, #91, #34 | Closing solid for the loose step O ⊂ rTI (Vajrayana cycle); the 9/φ⁴ coincidence; a physical build | open, untouched; ranked note: a golden-cut station of #91 may fit (unsure) | A | tool: #91 golden-cut station list + exact containment test (#43 t_min); first step: test every #88/#91 golden-cut station S for O ⊂ S ⊂ rTI exactly and for tightness; 9/φ⁴ = #34's tightest cycle, cite rather than explain; the build goes to E | medium | partly: containment constants are the sphere row (t_min) |
| R14 | ranked 14 | #89 §7, #93, #47 | Join the fill thread to the cuts and the sweep (#47 questions 1 and 3) | open; #47 question 1 ANSWERED 6 Nov (C + T + O without connectors); question 3 (periodic in three directions) open | E | tool: Concordance tagging; first step: tag #89 §7 and #93 as fill papers; the remaining #47 question goes with loose 13 | small | no |
| R8r | ranked 8 residual; ledger 19 | #93, studies 2026-11-04-rt-pyramids | Do the rhombic triacontahedron's centre pyramids tile space? (the one Dehn-zero isohedral case left) | UNDECIDED since 4 Nov; the overnight search result was never read | D | tool: SAT tiling test on skewed tori; aperiodic-monotile clue checklist; first step: read the 4 Nov overnight log; if alive, rerun as SAT exact cover on periodic boxes; a "no periodic, yes patches" answer makes it a monotile candidate | medium | no |
| R10r | ranked 10 residual = loose 18 | #53 | #53 Observation 3: a closed rule that reads the walk type off the sites | PARTIAL: Prop. D gives the type as the sign of τ_A + τ_B (one linear programme per like pair); midpoint rule for centrosymmetric pairs | B | lemma: Symmetry Rule: the sign of τ_A + τ_B is fixed by the site symmetry (hole type) of the like pair; tool: switch theorem, Prop. D, likebirth.py; first step: tabulate τ_A + τ_B against site symmetry on all twelve networks | small | yes: paraboloid row; step vs jump is exactly this sign |
| L0 | loose 0 | #92, #93 | Centre-pyramid leftovers: tilings not face to face (#93: 7 edge and 3 face combinations); TRD centre pyramids; octahedron pyramids conjecture | partly done: reversed neighbour SETTLED, #92 Table 2 complete, RD non-face-to-face SETTLED (uncountably many); TRD trapezoid pyramid tiles alone (SAT, 5 Nov), twisted control and prior art pending | A | lemma: octahedron pyramids: a sliding-edge lemma as #92 Cor. 9 (B part); tool: SAT tiling tests (skewed tori); exact contact polygons; first step: finish the TRD control and prior art (small); run the 10 non-face-to-face combinations of #93 as SAT tests | medium | no |
| L4 | loose 4 | #36 | Golden fill G′ of the bcc gap (10.22%) | paused | C | What counts as the golden fill of the 10.22% bcc leftover: golden rhombohedra only, or any pieces whose corners are golden? |  | no |
| L5 | loose 5 | #36 | Golden Bull-horns adaptor; rhombic division of the 72-piece gap; Cleo-Ico adapters; oblique layers at the seams | open | A | tool: hole_piece_cut.py (Voronoi cell minus pieces), exact Q(√5) builds; first step: check whether 2026-11-05-og-pentagons (Bull-horns adaptor for the cut OG, calibrated 0.111898) already is the golden adaptor; then the rhombic division of the 72-piece gap | medium | no |
| L6 | loose 6 | #30 | Fibonacci spine as a thinned cut-and-project chain; seams as model sets; off-plane core rings; other solids with five inscribed cubes | open | A | lemma: seams as model sets: a window lemma (B part); tool: approximant ladder (cut-and-project rungs), Fibonacci stacking spectrum; first step: project the spine from the approximant-ladder lattice and find the thinning window; five inscribed cubes: check the icosahedral solids of the library | medium | partly: the outline predicts aperiodic order = polar line at irrational slope |
| L7 | loose 7 | #40 | Space the DBT and OTT leave on mixed stackings; OG on aperiodic stackings with diffraction | open | A | tool: Fibonacci stacking spectrum (pure-point c/h word, exact amplitudes); exact stackings; first step: compute the leftover volume per layer type on the 42 exact stackings (linear in h if the window law holds), then the Fibonacci diffraction | medium | partly |
| L8 | loose 8 | #41 | Third level of Hexas; physical puzzle | queued | C | What makes a Hexa of the third level: Hexas built again from Hexas (at which scale), or a new kind of join? |  | no |
| L10 | loose 10 | #43 | Conjecture 1 (OG margin t_min(D_k) ≤ 3/φ²); shell 5 exact; the full flip | Conjecture 2 PROVED (#43 v2); Conjecture 1 REDUCED: exact for k ≤ 11, base r(D_12) exact; monotonicity of r is false | B | lemma: New-Face Lemma: every new face of D_j (j ≥ 13) stays at distance at least (φ²/3)·R(D_{j−1}) from the centre; tool: Lemma G (og-gnomon), exact Q(√5) builds; first step: prove the lemma for the five-fold faces first (the only ones that dip); shell 5 exact and the full flip are small exact builds (A) | large | partly: sphere row; invariant-polynomial certificates proved insufficient (cover 0.7947, need 0.92) |
| L11 | loose 11 | #43 | Shell ratios against Tsai clusters and virus capsids | queued | A | tool: reference library; first step: take published Tsai shell radii (Takakura et al.) and capsid T-number radii; compare with the exact #43 ratios | small | no |
| L12 | loose 12 | #45 | Conjecture 1: the symmetry axes give the largest width of the Reuleaux Platonic bodies | open; numerical evidence from 3000 directions | A | tool: stationary events (Hopscotch type 3) + spherical-design certificates; first step: write the width w(u) = h(u) + h(−u) piecewise on the fundamental triangle and list its critical points exactly; compare values | medium | partly: a stationary event of the width on the sphere |
| L13 | loose 13 | #47 | Smallest kit; face to face; periodic in three directions | open (C + T + O with no connector ANSWERED 6 Nov: yes, never face to face) | A | tool: SAT tiling tests on skewed tori; first step: SAT: fewest piece kinds that fill face to face, then a 3-periodic test on tori of growing size | medium | no |
| L15 | loose 15 | #50 | Catalogue of perfect points; which dissection fillers (Hill, Sommerville, Goldberg) the lattice moves reach | open | A | tool: switch theorem walls + Goldberg/Sommerville lists in the library; first step: list the perfect points as walls of the move sliders; match each filler of the three classical lists against the reached solids | medium | yes: perfect points are events on the move sliders |
| L16 | loose 16 | #51 | One solid per bond that fills space alone; printed Samson and Delilah | open | A | tool: Dehn screen (exact) + SAT tiling; first step: screen each bond's pieces for Dehn zero (O(t) is nonzero for t > 0 except the RD, 4 Nov); SAT only on the survivors; prints to E | small | no |
| L17 | loose 17 | #52 | Scale anomaly; web of the keyed bond | open | C | For the web of the keyed bond: should the keys appear as a second colour of bond in one network, or as their own network beside the Web of Bonds? |  | no |
| L18 | loose 18 | #53 | Exact walks of three-kind networks (Observation 3 has its own row) | Obs 1, 2, 4 PROVED; quadrilateral version of Obs 1 DISPROVED; the common reason is Theorem A; three-kind walks open | A | tool: switch theorem / flip formula with two weights; first step: walls become lines S₀ = λ₁S_A + λ₂S_B in the weight plane; run the #57 census engine on one three-kind network (perovskite) | medium | yes: paraboloid row, one determinant linear in each weight |
| L19 | loose 19 | #54 | A shorter run as a classical gnomon; capped cubes at other sizes | open | A | tool: exact hull builds; gnomon criterion (og-gnomon); first step: apply the gnomon criterion of og-gnomon to runs of length 1 and 2; cap cubes at sizes 2..6 exactly | small | no |
| L20 | loose 20 | #55 | Weight walks of σ, Z, C15 and other Frank–Kasper phases; 4D two-kind walks | partly queued | A | tool: #57 census engine + switch theorem; first step: feed σ, Z, C15 site lists to the census engine; flips by the flip formula | medium | yes: paraboloid row |
| L21 | loose 21 | #56, #57 | Self-keyed Blockhead; three-kind walk; keyed Chucky and Fang | open | A | tool: SAT tiling; the three-kind walk engine; first step: the three-kind walk joins the #53 three-kind walks; SAT for a key on the Blockhead faces that lets it fill only with itself | medium | partly (the walk) |
| L22 | loose 22 | #61 | Swap Rule for s < 1/4 (pieces reaching two gaps) | open; the splash proof covers s ≥ 1/4 | A | tool: splash-determinants circuit lines in (λ, s); first step: extend the circuit list to pieces reaching two gaps at s = 1/6 and check the window ends as circuit lines | medium | yes: the window ends are already verified as circuit lines |
| L24 | loose 24 | #74 | Loop Equality for all lengths | listed open | E | first step: mark CLOSED: proved for every length and every stacking in #102 (7 Nov) | small | no |
| L25 | loose 25 | #76 | Exact atlas in Q(√5); proof of part (3) | open | A | tool: exact Q(√5) hull builds; first step: rebuild the atlas stations exactly (they are #91's uniform stations, cross-link 3) and prove part (3) station by station | medium | yes: sphere row |
| L26 | loose 26 | #78 | Why the prime 89; matching the dodecahedra to the Red Queen's nine layers | open | C | When you match the TI Star's dodecahedra to the Red Queen's nine layers, do you mean layers by distance from the centre, one dodecahedron per layer? |  | no |
| L27 | loose 27 | #80 | Proof that Archimedean chains close in four steps; omnitruncates; the quasi-regular formula | open (the gains are exact solid by solid) | B | lemma: Two-Orbit Gain Lemma: on a solid with two face orbits the growth map acts linearly on the two depths, and its square is a scalar (period 2 or 4); tool: #80 exact gains; first step: write the growth map as a 2 × 2 matrix in the two depths and check M² = g·I on the closed cases; omnitruncates have three orbits, which is why they spread | medium | partly: the turn of a two-orbit line |
| L28 | loose 28 | #80, #81 | Exact edges of the open windows (cube s 49/80–59/80; dodecahedron 87/80–99/80) | open | A | tool: Hopscotch: events = determinant roots; exact chain with s symbolic; first step: run the T chain with s as a symbol and find where the face structure of the third step changes; the window edges are among those roots | medium | yes: incidence events on the s slider |
| L29 | loose 29 | #86 | Tower move: proof over whole stretches (exact at 402 weights) | open | A | tool: Hopscotch: between walls the face structure is constant and corners are linear in λ; first step: take the break points as the walls; on each stretch check the move with λ symbolic (linear corners) at one interior point plus the walls | small | yes: weight slider, walls already known |
| L30 | loose 30 | #87 | Vacuus: other centres for solids of low symmetry | open | C | For a solid with no single centre, which point should the Vacuus be built around: the centre of mass, the centre of the largest ball inside, or a point you choose? |  | no |
| L31 | loose 31 | #87 | Cardboard sheets for the other solids | queued | E | first step: build sheets from the existing nets | small | no |
| L32 | loose 32 | #91 | Off-base prism sections; exact stations of the tilted slice; TRD outside the cubic sweep; the factor 2 between 342 and 171 (Lemma 6 has its own row) | open | A | tool: exact Q(√5) builds; dual-sweeps two-orbit theorem; first step: factor 2: count orbits exactly (small); tilted-slice stations exactly; TRD: restate as a point of the two-depth plane (dual-sweeps) rather than of a sweep line | medium | yes: sphere row |
| L33 | loose 33 | #89, #91 | Sections of the ten Schläfli–Hess star polytopes | queued | A | tool: 4D section scripts (2026-11-03-4d-sections); first step: load the ten star polytopes (exact Q(√5) corners) and slice at the #89 heights | large | yes: height slider |
| L34 | loose 34 | #90 | Structure over Q(√2, √5) beyond natural projections | open | C | Beyond the shadows, which picture do you want: golden and silver cuts mixed on one solid, or one higher-dimensional lattice that casts both? |  | no |
| L35 | loose 35 | #8 | Database search for the 1b + 12j point set | open | E | first step: search the crystal databases (Wyckoff 1b + 12j, space group Pm3̄) by hand | small | no |
| L36 | loose 36 | #62 | Six all-triangle 600-cell slices (28, 30, 32, 42, 48, 72 corners); equilateral forms of five patterns | open | A | tool: 600-cell slice scripts; exact Q(√5) heights; first step: solve for the exact heights where every face is a triangle (incidence events on the height slider) | medium | yes: height slider, events are plane determinants |
| W0 | weak 0 | #84, #86, #83, #87, #90, #49, #50 | Concepts in one paper only (Window Law, tower move, knitting slice, Vacuus, field obstruction, stretching, lattice moves) | open | E | first step: tag each concept where it is used again (Window Law → Laves big atom; tower move → #86 stretches) | small | no |
| W1 | weak 1 | #48↔#55, #89/#91↔#51/#53/#57, #43↔#80, #12↔#38a | Cross-links still only suggestive | open | E | first step: drop #43 ↔ #80 (now a theorem); check #48 ↔ #55 at t = φ, φ², 2 exactly (A, small) | small | no |
| W2 | weak 2 | fill thread | Threads that share no paper: the fill thread is isolated | open | E | first step: same as the fill-thread row (tagging) | small | no |
| Q8 | ledger 8, 23, 27 | tetra-sweep census | Census rest: n = 4 (2,2,0,0), (3,1,0,0); n = 5 others; n = 8 golden approximants | RUNNING since 4 Nov (entry 23); results not read | E | first step: read the SAT census log and update the ledger | small | no |
| Q26 | ledger 26, 37 | tetra-sweep | Conjecture: a truncated tetrahedron minus corners tiles iff its Dehn invariant is zero; the golden real cuts | OPEN / RUNNING since 4 Nov | D | lemma: Uniform Mirror-Pair Lemma: every Dehn-zero cut vector has a piece + point-inverse tiling, continuous in the cuts; tool: SAT periodic test; first step: read entry 37's scan; a golden piece with no periodic tiling would be a monotile candidate | medium | no |
| Q34 | ledger 34, 40 | Narcissus | Two Narcissus glued on the hexagon with a 60° turn: what solid, does it tile; common dissection of Narcissus and the cube | OPEN; entry 40 RUNNING since 4 Nov | D | tool: library identification + SAT; first step: identify the glued solid (Goldberg tables); read common.log | small | no |
| Q38 | ledger 38 | halves | Halves (ortho/gyro) as a test on every family | RUNNING since 4 Nov | E | first step: read the census and log the result | small | no |
| Q52 | ledger 52, 55 | #43 | Conjecture 1 (see the #43 Conjecture 1 row) | UNDECIDED | B | lemma: New-Face Lemma (see the #43 Conjecture 1 row); first step: see the #43 Conjecture 1 row | large | partly |
| Q59 | ledger 59 | Hopscotch coverage | Events the coverage map leaves unexplained: CO ∩ μRD Dehn zero at 5/3; Ammann–Beenker wall circuits; yantra viewpoint events | open | A | tool: splash-determinants (metric factor type); Hopscotch row 1; first step: write 5/3 as the root of the Dehn coefficient (a metric linear factor, as the golden cuts); then the Ammann–Beenker walls as circuits | small | yes: this is the Hopscotch's own coverage list |
| Q1P | one-piece aim (ledger 49, 50, 56; study 2026-11-05) | one-piece aim | Route 3 (in-plane key, Socolar–Taylor setting) and route 4 (vertical-plane Ammann system) for a single RD/TRD-cross piece | OPEN; hat route and ABC waveform SETTLED (closed) 9 Nov | D | tool: SAT tiling tests with skewed tori; first step: route 4: straddling piece over two layers, SAT on skewed tori at the smallest period that the Ammann bars allow | large | partly: outline predicts aperiodic stacking = polar line at irrational slope (to verify) |

Skipped as settled: ranked 0 (published #92 v2); ranked 1 (SETTLED 9 Nov); ranked 2 (SETTLED 4 Nov); ranked 4 (PROVED 8 Nov); ranked 7 (SETTLED 4 Nov); ranked 8 (ANSWERED; RT residual kept as R8r); ranked 10 (PROVED; Obs 3 kept as R10r); loose 1 (#38a CLOSED); loose 9 (#42 CLOSED).

LEADS: (1) mark loose 24 CLOSED (#102) and drop the #43 ↔ #80 weak link in the next Concordance version; (2) read the five stale RUNNING/UNDECIDED logs before any new test; (3) boulder B1 is the cheapest first study.

## T4 TIE: BCC GAP AND THE LADDER (30 Dec)

**Purpose.** Tie T4 (Concordance candidate tie n = 12, approved by DICTO 30 Dec, "yes to all ties"): does the lattice
ladder Z³ ⊃ bcc ⊃ fcc of the draft "From Cube to C60" (Section 3; Lean `HeptahedraLadder/Lattice.lean`; study
2026-11-30-heptahedron-spacefiller, "FCC AND BCC, ONE PIECE STRETCHED") decide the parked golden fill G′ of the bcc gap
(loose 4, #36; Concordance parked row "golden fill G' of the bcc gap (10.22%)", unparked 29 Dec with DICTO's Q4 C)?

**Answer.** The two loose ends meet only in the lattice, and the lattice decides nothing about the fill. G′ repeats on the
bcc rung exactly (its period lattice is Λ = 2φ³·B, B the ladder's bcc lattice), so the O grouping (8 half-cubes = the
truncated octahedron, the cell of Λ) cuts each copy of the gap into 8 equal shares, and the T pair hull (a primitive cell
of Λ) into 2 halves. That follows from symmetry alone and says nothing about how to fill the gap. What does decide it is
not in the ladder: G′ has sharp edges of 36°, and no DICTO Heptahedron, no pair hull, no C60 Heptahedron and no
golden zonohedron except the oblate golden rhombohedron can sit along such an edge. So G′ is **not** a union of DICTO
Heptahedra or of their pair hulls, in any sizes, positions or orientations.

Exact in ℚ(φ) throughout (`scripts/t4_bcc_gap_ladder.py` → `results/t4_bcc_gap_ladder.txt`, `.json`; FINAL ok, 50 PASS,
0 FAIL, 12 s on the compute host). Floats only for the printed degrees.

### What the gap is

DICTO's Ogdoecontahedra (OG), packed body-centred cubic with each joined to eight neighbours hexagon to hexagon, leave
10.22% of space empty. G′ is the part of that leftover outside the OGs' golden envelopes: space minus the union of the
rhombic triacontahedra RT(3) circumscribing the OGs (paper #36, §6; re-derived exactly in study
2026-12-29-golden-fill-bcc-gap: 132 + 72φ unit volumes per copy, 10.2161% of space). Two joined envelopes overlap in an
oblate golden rhombohedron of edge 2. G′ is one connected region through the whole packing. Its walls lie in the 15 golden
planes (6 whole rhombi and 24 L-shaped hexagons per copy). It has 24 sharp edges per copy, the rims of the overlaps.
Rechecked here: each rim edge is a convex edge of G′ opening at exactly 36° (cos² = φ²/4, cos > 0; the gap's wedge there
is vertically opposite the overlap's own 36° edge). The midpoint of a rim edge lies inside one face of each of the two
envelopes, and the whole rim edge lies strictly outside the other 89 envelopes within 3 lattice steps (a separating face
for each, exact), and outside all envelopes farther away (exact coordinate bound).

### Results

| # | Statement | Verdict |
|---|---|---|
| 1 | Period lattice of G′ = Λ = 2φ³·B exactly, B = 2Z³ ∪ (2Z³ + (1,1,1)), the ladder's bcc rung (in the frame where the packing's cube axes are the coordinate axes). Translations must permute the 6 whole-rhombus walls per copy; only t ∈ Λ does | **PROVED** |
| 2 | O rung: the cell of Λ is the truncated octahedron = 8 half-cubes (O pieces) of edge 2φ³, volume 32φ⁹ = 672 + 1088φ. The point group of G′ at a centre contains Th (24), which is transitive on the 8 half-cubes, so each half-cube holds 1/8 of a copy, 33/2 + 9φ. The stabiliser of a half-cube in Th has order 3: the half-cube's diagonal mirrors are not symmetries of G′, so its share of G′ has symmetry C3, not C3v | **PROVED** (symmetry only) |
| 3 | T rung: the T pair hull on 2φ³·d₁, d₂, d₃ is a primitive cell of Λ (one copy). The centre reflection x ↦ −x − 2φ³d₄ is a symmetry of G′ and swaps its two T halves, so each holds half a copy. The fcc lattice F is a sublattice of B and plays no part in G′ beyond that | **PROVED** (symmetry only) |
| 4 | Walls against the ladder frame: of the 15 golden wall normals exactly 3 are rational in the ladder frame (the cube axes); every face of the O and T pieces built in that frame has a rational normal. Only the 6 whole rhombi per copy, 54 of 174 unit rhombi of wall (9/29), lie in planes a ladder piece in the ladder frame can use. The 24 L-hexagons never do. So G′ is no union of ladder pieces set in the ladder frame | **EXCLUDED** (in frame; superseded by 5) |
| 5 | G′ is not a union of convex pieces drawn from the five DICTO Heptahedra (D, I, C, T, O), their five pair hulls, the C60 Heptahedron, the prolate golden rhombohedron, the Bilinski rhombic dodecahedron, the rhombic icosahedron and the rhombic triacontahedron, in any mix, any sizes, any positions and orientations, face to face or not, periodic or not, with finitely many pieces in every bounded region | **EXCLUDED** (sharp-edge lemma below) |
| 6 | Golden zonohedra kit in any orientation: an exact fill must place an oblate golden rhombohedron along every sharp edge, its 36° edge covering each generic point of the gap's edge (every other kit angle is 72° or more, so no other sum makes 36°) | **PROVED** (a necessary condition) |
| 7 | An exact fill of G′ by the kit with oblates set out of the packing's frame (study 2026-12-29 covers the frame) | **OPEN**. Obstacle: item 6 only fixes the pieces along the sharp edges; with turned pieces the lift of 2026-12-29 §3 is not available, and the edge test is satisfied |
| 8 | The ladder decides the bcc gap | **EXCLUDED**: the ladder's statements are about lattices and Voronoi cells (index 4, B = 4F*, the two groupings). G′ meets them only through its period lattice (items 1–3), which repeats the meaning of "bcc packing". The obstruction (item 5) does not depend on the lattice at all |

Dihedral angles found (exact cos², degrees rounded):

| Piece | Dihedral angles (°) | Smallest |
|---|---|---|
| D piece / D pair hull | 58.28, 60, 72, 90, 108, 120, 121.72 / 60, 72, 108, 120 | 58.28 / 60 |
| I piece / I pair hull (= prolate golden rhombohedron) | 69.09, 72, 108, 110.91 / 72, 108 | 69.09 / 72 |
| C piece / C pair hull | 45, 60, 90, 120, 135 / 60, 90, 120 | 45 / 60 |
| T piece / T pair hull (109.47° rhombohedron) | 35.26, 60, 120, 144.74 / 60, 120 | **35.26** / 60 |
| O piece (half-cube) / O pair hull (cube) | 54.74, 90, 125.26 / 90 | 54.74 / 90 |
| C60 Heptahedron | 69.09, 72, 90, 142.62 | 69.09 |
| prolate / oblate golden rhombohedron | 72, 108 / 36, 144 | 72 / **36** |
| Bilinski rhombic dodecahedron; rhombic icosahedron; rhombic triacontahedron | 72, 108, 144; 108, 144; 144 | 72; 108; 144 |

The T piece has one angle below 36° (cos² = 2/3, 35.26°, between its hexagon and a rhombus face). It is not 36°, and
twice it exceeds 36° (cos 2θ = 1/3 < φ/2, exact), so no sum of angles from the list without the oblate makes 36°.

### The sharp-edge lemma

*Lemma.* Let a region R be cut into convex polyhedra, finitely many in every bounded part, and let e be an edge of R where
R opens at an angle α < 180°. At a point p of e that is a corner of no piece, every piece containing p has an edge along e,
and the dihedral angles of these pieces at e add up to α.

*Proof.* Only finitely many pieces meet a neighbourhood of e, so they have finitely many corners near e, and points p
that are no corner exist. Near p a convex piece containing p is a half-space (p inside a face) or a wedge (p inside an
edge). A half-space does not fit inside a wedge of angle α < 180°. A piece wedge with edge line ℓ through p, inside R's
wedge near p, contains ℓ, and the only line through p inside R's wedge is e, so ℓ = e. Small balls about p are covered by
these wedges without overlap, so their angles add to α. ∎

At the 36° edges of G′: a piece whose dihedral angles are all above 36°, or whose angles below 36° are each more than 18°
and none equal to 36°, can never touch a sharp edge, and a set of such pieces cannot fill G′. The script decides this
exactly for every piece in the table and for the mix of all of them without the oblate.

### Controls

- *Pass:* the angle test accepts the known dissections: every edge of the truncated octahedron (109.47°, 125.26°) is an O
  angle or a sum of two (= 8 O pieces); the rhombic dodecahedron's 120° is a T angle (= 8 T pieces); the cube's 90° is an
  O angle; the overlap's own 36° edge is an oblate angle; with the oblate added to the list the test passes.
- *Fail:* the exact sum test rejects 90° = 54.74° + 54.74° (cos 2θ = −1/3). Regular tetrahedron (cos = 1/3, 70.53°) by cubes:
  rejected, as is known independently.
- *Fail side of the symmetry:* the swap x ↔ y (a cube symmetry outside Th) does not keep the six five-fold axes, so the
  O shares of item 2 have symmetry C3, not C3v.
- *Tool checks:* RT(3) has 144° at all 60 edges; the half-cube has 54.74°, 90°, 125.26°; prolate 72°/108°, oblate 36°/144°;
  the I pair hull is the prolate golden rhombohedron (as the draft's Section 4); every piece has the face count it should.
- *Agreement with 2026-12-29:* for kit pieces set along the packing's axes, the class count there excludes all kit fills,
  the oblate included. The edge test here passes the oblate, so it is a necessary condition only. The two results agree
  where both apply.

### Prior art

Sources checked: the two studies and the draft named above, paper #36 as quoted in study 2026-12-29. No library or web
search was made in this tie. The edge-angle condition for dissections is elementary and is probably stated in the
classical dissection literature; its use on G′ and the angle table of the DICTO Heptahedra: not found in the sources
checked. No novelty is claimed before a search.

### Mistakes caught on the way

- The first coordinate bound for far envelopes used 6·SC; the nearest centre outside the 3-step box has a coordinate of
  at least 4·SC. Corrected to 4·SC and made exact.
- Edge lengths were first picked by floats; replaced by the exact squares (icosahedron 4, dodecahedron 4/φ²).
- The first rule ("every angle above 36°") left the T piece undecided (35.26°). The second rule, also exact (each angle
  below 36° more than 18°, none equal), settles it.

### Files

- `scripts/t4_bcc_gap_ladder.py` — the whole computation (self-contained; the frame and RT(3) as study 2026-12-29).
- `results/t4_bcc_gap_ladder.txt` — run log (50 PASS, 0 FAIL); `results/t4_bcc_gap_ladder.json` — the numbers and the
  angle table.

Papers, Concordance and app unchanged.
