# Metal stacking key: six additions (DICTO 8 Dec 2026: "metal needs much more substance and research"; all six points approved)

With Claude (Anthropic). Paper: papers/2026-12-07-metal-stacking-key (second draft). Parent study 2026-12-07-metal-stacking-key (floats;
corrections noted at its end). All runs on the compute host, each under 5 minutes; logs in logs/. Every script ends with a conditional
FINAL ok whose controls must pass and fail as stated in its header. Exact arithmetic: rational coordinates (u, v, k) of
u·a1 + v·a2 + k·h·z with metric G(t) = [[1, 1/2, 0], [1/2, 1, 0], [0, 0, 2t/3]], t = s² (stretch along the axis changes only G) — cpx.py.

| point | script | outcome |
|---|---|---|
| 1 exact cells | exact_cells.py | RD, TRD: 14 corners, 24 edges, 12 faces, R² = 1/2, volume √2/2; rhombus side² 3/8, diagonals² 1/2, 1; trapezoid sides² 1/6, 3/8, 3/8, 2/3; window check; pole corner unique and OBTUSE |
| 1, 2, 6 placements | exact_key.py [t] | ideal: 1368 placements, 936 tilted, 432 untilted = real (96 true contacts all found); tilted = 576 in-plane/between + 288 between half-turns + 72 RD in-plane diagonal mirrors. Keys (tilted left): none 936, E 360, P 288, Dp 648, D 72, E+D 72, **P+D 0 (faithful)**; control "dot meets dot" rejects all real between contacts |
| 2 arrow (review) | exact_key.py | arrow (axis projected into every face, arrows agree): 144 tilted kept (all between-layer), rejects the 216 axis-reversing real placements, still realises every real contact; arrow + dot faithful. The second draft's claim that a single arrow does all three jobs is withdrawn |
| 2 every stretch | exact_stretch.py | 720 matchings valid for all t; 288 tilted identically in t, all between half-turns; exceptional t = 1 and t = 4 only (s = 2: between faces squares, 864 tilted, exact_key.py 4: dot still faithful); dot alone faithful for every s ≠ 1 (also exact_key.py 6/5) |
| 2 linear maps | (proof in paper, Theorem 5) | no invertible linear map removes the half-turn: (M^T M)^-1 z cannot be ⟂ to the three independent upper-face normals |
| 3 real metals | metal_words.py | hcp h, fcc c, dhcp ABAC hc, Sm ABABCBCAC / ABCBCACAB both hhc, Li/Na 9R ABCBCACAB hhc; intrinsic hh, extrinsic hch, twin h; Mines Albi extrinsic example reads hcch (control) |
| 4 heptahedra | exact_hepta.py | ideal (corner mean): RD 48 / 1 shape / 4 keyed; TRD 48 / 3 / 5; both letters 3 shapes / 7 keyed; trapezoids at area centroid: TRD 4 shapes. Generic stretch (Gram entries as polynomials in t): RD 4, TRD 5, together 6 shapes (7 at area centroid), 7 keyed; the only stretch where shapes coincide is t = 1 (both splits) |
| 5 Bain, NW, KS | exact_bain.py | λ = 1/2 bcc (8 at 3/2, 6 at 2); carried RD reaches 8 + 4 (not the TO, 24 corners 14 faces); layer Gram det 1 + 2λ; in-plane step (1/(2λ+1), 2/(2λ+1)); stretches √2 r, 2r/√3 (ratio √(3/2)); NW–KS turn 5.2644°, cos = (1+√6)/(2√3); NW never has a 2D common period |
| 6 rigidity | exact_key.py + proof (paper Theorem 6) | PROVED for face-to-face tilings of space with a faithful key; finite clusters with holes may put two patches of a layer over different positions |
| Lean | lean/Stacking.lean (project ~/lean/dicto-metal, module DictoMetal.Stacking), scripts/lean_check.sh | assembly_is_stacking, stacking_is_assembly, tri_connected, keep_iff_word, next_position, stacking_of_word (ice-entry construction), controls needs_inplane_keep, needs_step, no_keep_mixed, dot_fits_iff, dot_kills_half_turn; standard axioms only |
| Lean entry (review) | lean/entry/, lean/gate/ (host ~/lean/metal-stacking-entry, commit aa0c078, not pushed) | gate A (logs/metal_gateA.log): Palomar metadata, source rules, clean build, 12 of 12 theorems standard axioms, three kernels accept, 5 comparator controls rejected, compare_statements ok, 5 expected-fail copies fail, git clean: FINAL ok |
| figures | figs.py, shots.sh (PLAYWRIGHT_DIR), compose.py | renders/cards/metal-{keyed-cells,placements,words,heptahedra,bain}.png, copied to the paper's figures/ |

Sources opened (library ~/kaleidohedra-references/cited, entries added 8 Dec, committed there locally): Riffe–Christensen 2024 (arXiv copy),
Koumatos–Muehlemann 2016 (arXiv copy), Wikipedia Periodic table (crystal structure), Stacking fault, Cobalt (saved); Föll script 5.4.1,
Cambridge annealing twins, Mines Albi (links). Opened, not used: Wikipedia Close-packing of equal spheres, Crystal twinning; Föll 5.3.3;
arXiv cond-mat/0308580.
