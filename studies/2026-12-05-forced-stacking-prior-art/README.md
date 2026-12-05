# Forced stackings: Chair44 and the prior art on one tile forcing a stacking word

DICTO · study 2026-12-05-forced-stacking-prior-art · 5 December 2026

> **Status box.** Literature study for aim 3 (one piece, any stacking). Reading only: no computation was run. Page numbers are the printed page numbers of the copies named in "Sources checked". Correction to carry into the aim memory: Tsiokos claims more than "finite parts Lean-checked". He claims the whole of Theorem 1.2 is kernel-checked in Lean, apart from 21 named `native_decide` compiler hooks (Part 1).

What is known: since September 2026, three-dimensional space has a claimed strongly aperiodic monotile, Chair44 (Tsiokos). Its mechanism is a forced 2-adic hierarchy of chair supertiles, with no layers. The older 3D single tiles are layered, but in the wrong way for DICTO's aim. The Schmitt–Conway–Danzer biprism forces periodic layers stacked with a constant irrational twist. The Socolar–Taylor 3D tile forces non-periodic layers stacked periodically. In the plane, a word in the row direction can be forced. The 11 Jeandel–Rao Wang tiles force the sequence of row types to be exactly a Sturmian word (golden slope), and general theorems (Durand–Romashchenko–Shen; Aubrun–Sablik) give, for any computable Sturmian word, a finite tile set that forces it as the sequence of line labels. What is new here: these results set side by side by what each one forces, and a verdict on what is still open. The question answered: has anyone shown one tile, or a small set of geometric tiles, every tiling of which is layered with a forced non-periodic stacking word (Fibonacci or Sturmian c/h)? In the sources checked, no.

## Part 1: the Chair44 record

**Dates.** Tsiokos, arXiv:2609.19214v1, 16 Sep 2026 (title page: "revision 2; mathematical baseline commit d90313a717"). Flicker, arXiv:2609.23783v2, 29 Sep 2026 (dated 30 Sep 2026 in the text). Goodman-Strauss, arXiv:2609.24779v2, 27 Oct 2026 (v1 came out the same day as Flicker v1; Flicker, p. 5, "Note added"). Kamenetsky, arXiv:2610.00916v1, 1 Oct 2026 (dated 30 Sep 2026).

**The tile.** The carrier is the 3D chair: a 2×2×2 block of unit cubes with one corner cube removed (7 cubes, volume 7). It has 24 exposed unit panels, three of them inside the notch. Each panel carries eight tiny square pyramids, either bumps or matching dents. Tsiokos (p. 10, Section 2.1): "Chair44 is this chair with eight small bumps or dents on each exposed unit square." Every feature has a square base of side 1/50, and its signed height is a/10000 with |a| from 1 to 12 (pp. 10–11, Section 2.3; 192 features in all). The heights come from twelve independent signed groups, forced by the equations a_u = −a_v of the contacts the substitution needs (p. 11, Section 2.4). The solid has rational vertices, is a closed 3-ball, and has no self-isometry except the identity (p. 12). The chair carrier is Lee and Moody's 3D chair (Discrete Comput. Geom. 25 (2001)). Bare, the carrier also tiles periodically (Flicker p. 1, citing Stein 1990 and Schmerl 1994).

**Simpler equivalent markings.** Flicker (p. 2) gives three colours of arrow, black/white along the square edges and blue on the diagonal: "A square may meet another square only if their arrows align, and if the meeting introduces black-to-white or blue-to-blue." These rules force the same local and global configurations as the pyramids (p. 2; his footnote 28 records that v1 had wrongly called them inequivalent). Colours alone, with no arrows ("Chair611": 611 pair contacts and 49 one-shells, some with mirror images), already force the same infinite tilings (p. 3: "three face colours alone suffice to force the aperiodic tilings"). Goodman-Strauss (p. 7) uses red/green/blue markings, red meeting green and blue meeting blue, the same cyclic order at each of the seven corners and at the socket. Following Flicker, he notes that the blue markings are redundant (p. 7, footnote 5).

**What is proved (as claimed).**
- Tsiokos, Theorem 1.1 (p. 4): "The solid Q of Figure 1 is a strongly aperiodic monotile of R3: Q admits tilings of R3 by congruent copies, and no such tiling has a symmetry of infinite order."
- Theorem 1.2 (pp. 4–5): every tiling T has Per(T) = {0} and |Sym(T)| ≤ 24, every tiling is homochiral, and "in every tiling T each tile lies in a unique infinite hierarchy of 2^n-scaled chair supertiles in registered poses".
- **Reflections allowed:** "Isometries include reflections. No face-to-face, lattice, common-orientation, connected-contact-graph or local-finiteness hypothesis is imposed" (p. 4). Registration (every tile in one of 24 proper cubic frames at an integer position) and local finiteness are proved, not assumed (pp. 5–6). One explicit tiling has symmetry group of order 8, and others have trivial symmetry (p. 4). In the finer taxonomy of Coulbois–Gajardo–Guillon–Lutfalla the tile is therefore "mildly aperiodic and not strongly aperiodic" (p. 4).
- Fault surfaces, where a tile sits at a corner of its supertile at every level, are not excluded (p. 5).
- **Strong versus weak.** The strong form means that no tiling has an infinite cyclic symmetry, so no translation and no screw. This is the point that separates Chair44 from the Schmitt–Conway–Danzer biprism (Tsiokos p. 4; Goodman-Strauss p. 2).
- Goodman-Strauss states it with rotations only: "We allow rotations but do not permit reflected copies" (p. 2). He adds that by inspection a tile never fits its mirror image, "so it does not matter whether or not we allow the tiles to be reflected" (p. 7). His Theorem (p. 8) reads: "The tile of Figure 2, a redrawing of the Chair44 monotile [14], is a strongly aperiodic monotile."
- **How.** The proof is Berger-style. Every tile lies in a unique Superchair of 8 tiles, and the Superchair's markings obey the same rules as the tile's. The hierarchy is therefore forced at every level, and a period would have to halve at every level, so it is zero (Flicker p. 2; Goodman-Strauss pp. 7–8).
- **The counts, found by Tsiokos and reproduced twice.** 2388 lattice-registered pair poses, 44 legal (30 occur in hierarchical tilings), 33 one-shell enclosures, 15 live, each forcing one complete supertile. Sources: Tsiokos p. 7; Flicker p. 3; Kamenetsky Theorem A and Table 1, pp. 6–8. Kamenetsky derived his counts from a "full-frame" marking without using either published rule.
- Kamenetsky, Theorem B (p. 8): among the 3^7 = 2187 homochiral frame assignments whose central child is a translate, exactly three (one up to conjugation) are coarsening-closed with |P*| ≤ 300: "the Chair44 marking is forced by self-similarity" (p. 3).
- Kamenetsky's 4D case is open (Problem 9.1). His Theorem A assumes lattice registration as a hypothesis of the model (p. 10).
- **Nature of the order.** The tilings are limit-periodic with 2-adic internal space: "there is no underlying irrational number in Chair Tilings, in contrast to quasicrystals or the 2D aperiodic monotiles" (Flicker p. 4).

**Proof status.**
- **Not refereed.** "Until the development and this manuscript have been refereed we present the theorem as a proof submission" (Tsiokos p. 5).
- **Lean.** Tsiokos states that the finite enumerations, the 19 written geometric lemmas and the logical assembly are Lean 4 theorems, "kernel-checked modulo the named compiler hooks" (p. 7). Each `native_decide` adds one trusted compiler hook, and 21 are listed in the axiom output of Section C (p. 52). Four formal proofs argue differently from the written ones (p. 31).
- **Review.** The paper reports two adversarial review rounds, both by AI agents, and a third pending as of 2026-09-10 (pp. 32, 47–48). A SAT torus search (all full-rank sublattices of index ≤ 40: 43,981 instances UNSAT) is given as "evidence, not proof" (pp. 32–33).
- **Tag pending.** The release tag paper-v1 and the licensing were "pending owner actions" (p. 32).
- **Provenance.** The solid was found by an OpenAI model given the author's Six Birds framework. The Lean work was implemented by OpenAI Codex agents, and the text was "largely written by Claude Fable 5.1 (Anthropic)" (pp. 47–48).
- **Flicker on Lean** (p. 2): "We verified that the Lean code reports success". His footnote 14 adds: "This does not mean the proof is correct. Craig Kaplan points out that there are known exploitable bugs in Lean."
- **Goodman-Strauss's critique** (p. 1): the paper and formalization "are not in a form that is readily usable to anyone who wants to understand or check it … the formal repository is not in normal form … much of the text is misleading or poorly organized … there is so much irrelevant puff to push through." He gives a human Berger-style proof instead (pp. 5–8; "No LLMs were used in the preparation of this paper", p. 8).
- **Summary of status.** Accepted in substance by Goodman-Strauss and Flicker. Combinatorial counts reproduced independently by Flicker and Kamenetsky. Human proof by Goodman-Strauss. Not refereed. The Lean claim rests on the native_decide trust hooks.

**Prior 3D work they cite.**
- **Schmitt–Conway–Danzer biprism.** Tsiokos (p. 3): "admits, with reflections forbidden, only non-periodic tilings: its tilings are periodic layers stacked with a twist, and it admits a tiling whose symmetry group contains a screw motion; with reflections allowed it admits a periodic tiling." Danzer, Aperiodic '94 (1995) pp. 11–17; Schmitt 1988 (unpublished); Senechal 1995 §7.2; Radin 2021.
- **Socolar–Taylor 3D tile.** Its tilings form "corrugated slabs of the limit-periodic pattern that stack periodically in the direction orthogonal to the nonperiodic tiling plane" (Socolar–Taylor 2011, p. 31; quoted by Tsiokos p. 3).
- **Fletcher 2010.** Turned Culik–Kari's 21 Wang cubes into one cube with an atlas rule, not a shape rule (Tsiokos p. 3).
- **Goodman-Strauss 1999.** An aperiodic pair in E^n for all n ≥ 3 (Kamenetsky p. 1).
- **Greenfeld–Tao 2024.** A translational monotile in very high dimension. Goodman-Strauss (p. 1) also cites a fall-2026 OpenAI preprint claiming a weakly aperiodic translational monotile in dimension 3. Not opened here.

## Part 2: prior art on forced stackings

The items are sorted by what is forced.

**A. A screw with irrational angle: periodic layers, constant twist.**
- **What is forced.** The Schmitt–Conway–Danzer biprism (Schmitt 1988; Conway; Danzer 1995). Socolar–Taylor 2012, p. 3: "To fill space, one is forced to construct 2D periodic layers of tiles sharing triangular faces … The layers are then stacked such that each is rotated by an angle φ with respect to the one below it, where φ is the acute angle of the rhombic base." Bumps and nicks lock adjacent layers.
- **Status.** Weakly aperiodic: there is a screw symmetry, and a periodic tiling once reflections are allowed (Tsiokos p. 3).
- **How the layers are read.** Socolar and Taylor call the structure "heterogeneously periodic": every tile lies in a 2D lattice of in-plane translations and in a screw orbit (p. 5).
- **Fit to the aim.** The forced "stacking" is a constant rotation, not a discrete word. It escapes the 1D obstruction through a continuous parameter, the angle, which close-packed c/h stacking does not have (study 2026-11-05-one-piece-any-stacking, point 2: hexagon seams allow only 0/60/120°).

**B. Non-periodic layers, periodic stacking: the reverse of the aim.**
- **What is forced.** The Socolar–Taylor 3D tile: limit-periodic layers, stacked periodically (Socolar–Taylor 2011 p. 31; Wikipedia "Einstein problem": "periodic in one direction, and so it is only weakly aperiodic").
- **Same pattern elsewhere.** Decagonal quasicrystals are periodic stackings of quasiperiodic layers (Socolar–Taylor 2012 p. 5).

**C. A hierarchy in all three directions, with no layering.**
- **What is forced.** Chair44 forces the 2-adic chair hierarchy (Part 1).
- **Fit to the aim.** No stacking direction is singled out and no irrational number occurs. The ST 3D tile and Chair44 both force hierarchies (B, C), and neither forces a stacking word.

**D. A forced Sturmian sequence of row types, in the plane: the closest match found.**
- **What is forced.** Jeandel–Rao, *An aperiodic set of 11 Wang tiles*, Adv. Comb. 2021:1. Every tiling splits into rows of two kinds, the two sub-transducers. Proposition 5 and Corollaries 1–2 (pp. 26–27), with the word u over {a, b} built by u_{n+2} = u_n u_{n−1} u_n:
  - For the derived set T_D: "Biinfinite words u ∈ {a,b}^Z, s.t T_u which represents a valid tiling of the plane, are exactly the sturmian words of slope 1/φ."
  - For the 11 tiles: "The set of biinfinite words u ∈ {0,1}^Z s.t T_u which represents a valid tiling of the plane are exactly the sturmian words of slope 1/(φ+2)."
- **Plain reading.** 11 square tiles with coloured edges force the sequence of row types to be exactly a golden Sturmian word. This is the 2D analogue of a forced Fibonacci c/h stacking.
- **Limits.** Wang tiles: translations only, colour matching, 11 tiles, not one shape. The rows are not periodic: the set is aperiodic, so no tiling has any period. Labbé (DCG 65 (2021)) gives the full substitutive structure.
- **Rows in DICTO's own work.** The Kari–Culik sets force a non-periodic sequence of row multipliers (×2, ×2/3). DICTO's 17-piece keyed Narcissus construction already uses this (study 2026-11-05, Step 3; "17 … is the floor of the Kari architecture"). It forces a non-periodic family of words, not one Sturmian word.

**E. Line spacings, not rows: Sturmian sequences carried by bars.**
- **Penrose / Ammann bars.** The bars join into five families of parallel lines. In each family the gaps take two values L and S in a "musical sequence" given by differences of ⌊nτ + c⌋, a Sturmian word (Grünbaum–Shephard §10.6, as summarised in Akiyama–Hamada–Ito 2026b p. 2 and in Fernique–Porrier 2024).
- **Smith Turtle.** One tile, from the hat family, forces Ammann bars in three directions, with two gap values in each, forming a "Sturmian lattice" (Akiyama–Araki; Akiyama–Hamada–Ito 2026b, p. 2–3).
- **Akiyama–Hamada–Ito main theorem** (2026b, p. 3): "For every quadratic irrational slope α there is an aperiodic tile set all of whose tilings carry a Sturmian lattice of slope α, up to Galois conjugacy". No substitution or hierarchy is needed.
- **Fit to the aim.** A single 2D tile does force Sturmian spacings, but the strips between bars are not periodic layers, and the structure is not a stacking of identical-type layers.

**F. General existence theorems: any computable stacking word, but with huge alphabets.**
- **The theorem.** Durand–Romashchenko–Shen 2010, Theorem 1.1 (p. 3): "For every effectively closed 1D subshift S in alphabet A there exists an alphabet A′, a finite 2D subshift S′ in alphabet A′, and a mapping d : A′ → A such that the image of S′ under d … is S̄." Here S̄ is S "copied vertically": every line has one constant label, and the word across the lines is in S. The same result was proved independently by Aubrun–Sablik 2013, and in 3D earlier by Hochman 2009.
- **Applied to the aim.** The Fibonacci (golden Sturmian) shift is effectively closed. So a finite set of Wang tiles exists, in 2D and hence in 3D, whose every tiling, after relabelling, has each layer constant c or h with the layer word Fibonacci-Sturmian.
- **Limits.** The tile sets come from computation-simulating constructions and are astronomically large. They have no geometry, and their in-layer content is not periodic.
- **Planar slopes.** Fernique–Sablik give weak coloured local rules for exactly the computable planar slopes (abstract checked only).

**G. Local rules and their limits (quasicrystal theory).**
- **Levitov 1988** (CMP 119, 627–666; abstract checked): defines strong and weak local rules, and proves weak local rules for almost all 2D quasicrystals based on quadratic irrationalities and for the 3D icosahedral one. Burkov 1988 (CMP 119, 667–675) proves no weak local rules for the planar 8-fold tiling.
- **One dimension.** Finite-range rules force nothing non-periodic. Yi–Canright 1995, p. 2: Radin and Schulman showed "any nondegenerate ground state is periodic, and … there always exists at least one periodic ground state", with period at most k^r. Van Enter–Koivusalo–Miękisz 2019 (p. 2): "one-dimensional systems without periodic ground-state configurations require infinite-range interactions". They build Sturmian (Fibonacci) ground states only with infinite-range two-body terms.
- **Fit to the aim.** This is the physics form of the 1D obstruction already on the aim (memory: "rules that only see a finite number of neighbouring layers can never force aperiodicity").

**H. Polytypes (crystallography).**
- **Finite-range stacking models.** Yi–Canright 1995 (Ising models of close-packed stacking) find either periodic ground states or degenerate disordered mixtures of a short-period structure and its partners. They report no forced quasiperiodic stacking.
- **ANNNI.** The model gives a devil's staircase of periodic phases, with irrational phases only on a Cantor set of parameters (van Enter et al. p. 2 on the frustrated two-body models).
- **Fibonacci polytypes.** Fibonacci stacking of close-packed layers is studied as a structure (Farkas-Jahnke, IUCr abstract, library link entry, not reopened today). No local rule forcing it was found.

## Verdict

- **Possible in principle, for many tiles.** A finite tile set whose every tiling is layered with a forced Sturmian (for example Fibonacci) layer word exists (F: Durand–Romashchenko–Shen Thm 1.1, Aubrun–Sablik 2013). In 2D it is achieved explicitly with 11 Wang tiles (D: Jeandel–Rao Cor. 2, p. 27).
- **Impossible, exact scope.**
  - If every layer is in-plane periodic with finitely many layer types, a periodic stacking always exists. This is the 1D subshift of finite type / Radin–Schulman argument (G; DICTO's 1D obstruction).
  - So a piece that forces a Fibonacci c/h word must either carry non-periodic in-plane content in every layer (as in D and F) or use a continuous twist (A). The twist is closed for the close-packed hexagon seam (study 2026-11-05).
- **Open (blocker: no single-shape realisation of a row-forcing set).** No source checked gives one tile, or a small set of geometric tiles, every tiling of which is layered with a forced non-periodic stacking word.
  - The 3D single tiles force a twist (SCD), a periodic stacking of non-periodic layers (Socolar–Taylor), or a layer-free hierarchy (Chair44).
  - The 2D single tiles force Sturmian bar spacings (Turtle) but not layered rows.
  - So "one close-packed (RD/TRD) piece whose every tiling is a c/h stacking with a forced Fibonacci (Sturmian) word" is open. Its 2D analogue is open too: one shape whose tilings are rows with a forced Sturmian row-type word.
- **Classification.** If the layers carry non-periodic in-plane content, as they must, such a tiling can have no translation at all, so a solution would be strongly aperiodic, not merely weakly. It would differ from Chair44 in having a forced irrational (Pisot, golden) stacking order instead of a 2-adic hierarchy (Flicker p. 4).

## Sources checked (5 December 2026)

READ (full text or all relevant sections):
- I. Tsiokos, A strongly aperiodic monotile in three dimensions, arXiv:2609.19214v1 (library gaps/). Read: Sections 1–2, 1.4, 8.1, acknowledgements, AI use, references. Skimmed: Sections 3–7 and the appendices.
- C. Goodman-Strauss, Notes on a strongly aperiodic monotile in E^3, arXiv:2609.24779v2 (library gaps/). Whole text.
- F. Flicker, Matching rules for a three-dimensional strongly aperiodic monotile, arXiv:2609.23783v2 (library gaps/). Whole text.
- D. Kamenetsky, Towards strongly aperiodic monotiles in higher dimensions, arXiv:2610.00916v1 (library gaps/). Whole text.
- J. E. S. Socolar, J. M. Taylor, Forcing nonperiodicity with a single tile, Math. Intelligencer 34 (2012); arXiv:1009.1419. Pp. 1–6.
- E. Jeandel, M. Rao, An aperiodic set of 11 Wang tiles, Adv. Comb. 2021:1; arXiv:1506.06492v4. Pp. 6, 21–27.
- B. Durand, A. Romashchenko, A. Shen, 1D effectively closed subshifts and 2D tilings, JAC 2010; arXiv:1012.1329. Pp. 1–3.
- S. Akiyama, T. Hamada, K. Ito, Revisiting Ammann bars: new aperiodic tile sets, arXiv:2607.14693v2 (2026b). Pp. 1–3.
- J. Yi, G. S. Canright, Possible disordered ground states for close-packed polytypes, arXiv:cond-mat/9503036. Abstract and introduction.
- A. van Enter, H. Koivusalo, J. Miękisz, Sturmian ground states in classical lattice-gas models, arXiv:1906.12103. Abstract and introduction.

Skimmed (abstract, or grep of the full text):
- Socolar–Taylor 2011, arXiv:1003.4279 (the 3D passage, p. 31).
- Aubrun–Sablik 2013, arXiv:1602.06095 (abstract, Theorem 3.1 statement).
- Akiyama–Hamada–Ito, Sturmian lattices and aperiodic tile sets, arXiv:2506.19362v5 (abstract).
- Fernique–Porrier 2024, arXiv:2205.13973v6 (introduction).
- Labbé 2021, arXiv:1808.07768 (abstract).
- Levitov 1988 (abstract, Springer).
- Burkov 1988 (as described by search results; not opened).
- Fernique–Sablik, arXiv:1603.09485 and 1208.2759 (abstracts via search).
- Wikipedia "Einstein problem" and "Penrose tiling" (no stacking content).

Library: all six MANIFEST.json files were grepped for stacking, polytype, Fibonacci, Sturmian, layer, weakly aperiodic, Schmitt, Conway, Danzer, Socolar, Taylor, einstein, monotile, local/matching rule, biprism and Levitov. The library already held van Enter 2019, Yi–Canright, Mau–Huse, Farkas-Jahnke, Akiyama–Hamada–Ito (both, as links) and the monotile cluster in expansion/. It did not hold Socolar–Taylor, Jeandel–Rao, DRS, Aubrun–Sablik, Levitov, Burkov, Danzer 1995, Senechal 1995, Fletcher or Lee–Moody.

Web queries (5 Dec 2026):
- "Jeandel Rao 11 Wang tiles horizontal strips … Fibonacci"
- "Aubrun Sablik simulation of effective subshifts …"
- "Levitov local rules for quasicrystals 1988"
- "single tile forces Fibonacci stacking of periodic layers aperiodic monotile three dimensions" (extended)
- "MathOverflow aperiodic tiling forced non-periodic stacking of periodic layers" (no MathOverflow thread found)
- "local interactions force quasiperiodic Fibonacci stacking polytype ground state"
- "Ammann bars … Fibonacci"
- "Fernique Sablik weak colored local rules"
- "aperiodic monotile Sturmian rows single tile forced row sequence"

Not reached (no free route found or not tried):
- Senechal, Quasicrystals and Geometry (1995) §7.2, and Baake–Grimm, Aperiodic Order vol. 1 (2013). Both are link entries only. The SCD account above is taken from Socolar–Taylor 2012 and Tsiokos.
- Danzer 1995 (Aperiodic '94).
- The OpenAI 2026 translational-tile preprint.

## LEADS

1. **Shape for a row-forcing set.** Read Jeandel–Rao in full and Labbé 2021 for the geometry of the two row kinds. The 2D question is whether the 11-tile row forcing can be carried by one shape: the Socolar–Taylor or Smith route, with edge features and a reflection. This would be the first single-shape forced Sturmian row word, the 2D model of the aim.
2. **Turtle bars as a stacking.** Akiyama–Hamada–Ito's Sturmian lattice: the Turtle already forces Sturmian spacing in three directions. Ask whether a close-packed piece built from the kite grid can force one family of bars to be layer boundaries. This was the 11-08 "hat route", now with a precise target.
3. **Fold the keys into one piece.** Chair44 shows that 3D lets a single solid carry rich rules with no extra hypotheses (registration proved from the shape). DICTO's own 17-piece Kari construction (study 2026-11-05) is the starting point for the count. The aim's open step stays "fold the row-forcing keys into one piece", and keying stays paused unless DICTO brings a new piece or new mathematics. Jeandel–Rao's 11 tiles, against Kari's 14, may count as "new applicable mathematics", since 11 < 14. For DICTO's decision.
4. **Cite in any paper on aim 3.** Jeandel–Rao (Corollary 2) and DRS/Aubrun–Sablik for the possibility, Radin–Schulman via Yi–Canright for the 1D impossibility, and SCD, Socolar–Taylor and Chair44 for the three 3D mechanisms.
5. **Memory correction.** Update aim-one-piece-any-stacking.md: Chair44's Lean claim covers the whole theorem modulo 21 native_decide hooks, not refereed. Goodman-Strauss's v2 critique, 27 Oct 2026.
