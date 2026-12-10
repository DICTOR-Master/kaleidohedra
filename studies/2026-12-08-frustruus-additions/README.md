# Frustruus: three additions (DICTO 8 Dec 2026: "needs more substance before releasing"; "go ahead with three frustruus additions")

With Claude (Anthropic). Paper: papers/2026-12-07-frustruus. All runs on the compute host, each under 5 minutes (pilots were the runs);
logs in logs/, data in data/. Every script ends with a conditional FINAL ok whose controls must pass and fail as stated in its header.
Exact arithmetic in Q(√5) (q5.py of 2026-11-25-stellation-cycle); convex hulls proposed in floats, every facet recomputed and checked exactly.

Names (DICTO, settled 7 Dec): Frustruus (P, Q) = the whole space between an inner solid P and an outer Q; Cellular-Frustruus (nested solids),
Network-Frustruus (crystal interfaces); Frustruus-Room = a part cut by the mirror planes both keep; sector = smallest symmetry piece.
Here also: "parts" = connected parts of the open Frustruus (plain description, no new name).

## 1. Cellular-Frustruus law across whole cycles

Scripts: dump_cycle12.py (stations of #35 from study 2026-10-16-progenitors, unchanged code) → cycle12.py; stell.py; stell2.py; rooms.py.

**Theorem (parts law, proved).** P ⊂ Q star-shaped from a common centre O, boundaries polyhedral with no face plane through O. The open
Frustruus {x : r_P(x̂) < |x| < r_Q(x̂)} is homeomorphic to U × (0, 1), U = directions where r_P < r_Q. So its connected parts are the
components of the sphere minus the contact directions: one connected shell when the stations are loose or touch only at points; it falls
apart exactly when the contact set contains closed curves. All stations below are star-shaped from O (convex ones trivially; stellations
because along a ray the set of planes passed only grows and each membership rule is closed under subsets; the Cleo star because each
spike lies in the cone over its face). The Sunstar is handled by cells directly.

Golden cycle (cycle12.py FINAL ok; controls: layers RT→M and M→I·φ³ equal gap-pieces-exact; the eleven Frustrua sum to (φ⁹ − 1) vol I;
ID ⊂ D′ reported not inside):

| pair | Frustruus volume | tight? contact | parts | rooms |
|---|---|---|---|---|
| I ⊂ Cleo star | −5/12 + 5√5/12 (= vol I; ratio 2) | edges of I | 20 | 120 |
| Cleo ⊂ D′ | 35/18 − 17√5/54 | 20 tips at D′ corners | 1 | 120 |
| D′ ⊂ ID | 365/144 + 487√5/432 | LOOSE (gap 1/(2√3)) | 1 | 120 |
| ID ⊂ O | 625/912 + 289√5/912 | 30 corners, 60 edges, 20 faces | 12 | 120 |
| O ⊂ rTI | −5395/456 + 1633√5/228 | LOOSE | 1 | 120 |
| rTI ⊂ TI | −5/4 + 5√5/8 | 90 corners, 180 edges, 32 faces | 60 | 120 |
| TI ⊂ H | −165/2 + 75√5/2 | 60 corners, 90 edges, 12 faces | 20 | 120 |
| H ⊂ jtI | 5/76 + 9√5/76 | 80 corners, 180 edges, 90 faces | 12 | 120 |
| jtI ⊂ RT | −1665/38 + 765√5/38 | 80 corners, 120 edges, 30 faces | 12 | 120 |
| RT ⊂ M | 1765/12 − 745√5/12 | 12 corners | 1 | 120 |
| M ⊂ I·φ³ | 15/2 + 10√5/3 (vol ratio φ) | 20 corners | 1 | 120 |

Stellation cycle (stell.py FINAL ok: level counts 1, 12, 30, 20; hulls of sSD, GD = I1 and of gSD = D3; cell volumes of D0, I1, D3 equal
the hull volumes; GD tested against I0 fails). D0 = (±1,±1,±1) frame, edge 2/φ.

| pair | Frustruus | vol ratio | parts (cells) | part volume | contact |
|---|---|---|---|---|---|
| D0 ⊂ sSD | 8√5 | √5 | 12 pyramids (level 1) | 2√5/3 | edges of D0 |
| sSD ⊂ GD | 20 | φ | 30 wedges (level 2) | 2/3 | yes |
| GD ⊂ I1 | 20/3 + 20√5/3 | φ³/3 | 20 dents (level 3) | 2φ/3 | yes |
| I1 ⊂ gSD | 220/3 + 100√5/3 | 3 | 20 spikes (8 cells each) | 2φ⁵/3 | yes |
| gSD ⊂ D3 | 440 + 196√5 | φ⁵/√5 | 1 shell | – | 20 tips |
| D0 ⊂ I1 (Karma) | 80/3 + 44√5/3 | | 1 | | LOOSE |
| I1 ⊂ D3 (Karma) | 1540/3 + 688√5/3 | | 1 | | LOOSE |
| I0 ⊂ GI (stell2.py) | 180 + 248√5/3 | | 1 | | LOOSE |
| GI ⊂ I3 | 1420/3 + 632√5/3 | | 1 | | 12 tips |
| D_{−3} ⊂ Dogstar | 216 − 96√5 | | 1 | | 12 points |
| Dogstar ⊂ cube cell | 2 + 2√5 (six roofs, joined face to face) | | 1 | | 8 corners |
| D0 ⊂ Sunstar | 36 − 12√5 (six Dogstars) | | 6 | 6 − 2√5 | roof surfaces |
| Sunstar ⊂ hull | 206/3 + 10√5 | | 1 | | yes |

The ratios of the dodecahedral turn are √5, φ, φ³/3, 3, φ⁵/√5: √5 and 3 cancel in pairs and the turn closes on φ·φ³·φ⁵ = φ⁹.
Rooms (rooms.py FINAL ok; sector pilot = one chamber of the common mirrors; chamber volume × chambers = Frustruus volume in every pair;
negative control: a non-common Ih mirror splits the (D0, hull) octant room into unequal halves): every Ih pair has exactly 120 rooms =
sectors; Dogstar pairs 8 rooms (3 sectors each, Th); D0 ⊂ Sunstar 24 rooms; Sunstar ⊂ hull 8; D0 ⊂ hull 8 (Theorem 1 of the draft).
Observed in both cycles (not a general theorem): every split Frustruus is one orbit of congruent parts.

## 2. Network-Frustruus, exact

Room kinds = orbits of interface atoms under the interface's symmetry group (two atoms have congruent full environments iff a symmetry
maps one to the other).

**Proposition (incommensurate = endless rooms, proved).** With no common translation, each kind holds at most |point group| atoms (≤ 12
twisted bilayer, 2 NW, 1 KS), so a patch of n interface atoms holds at least n/12 (n/2, n) kinds: this is the growth seen in
nw_interface.py (11, 25, 49) and tbg.py (169, 511, 1033).

(b) Twisted bilayer (tbg_exact.py FINAL ok; controls: N = classical count for all 33 coprime (m, r) with m ≤ 8, r ≤ 6; θ = 0 (AA)
gives 1 kind; float environments agree at (m, r) = (1, 1), (2, 1), (1, 3), (2, 3)). **Theorem (corrected 8 Dec after review): for a
commensurate twist about an atom, room kinds K = (N + 8)/6 when 3 ∤ r (family D3) and K = (N + 8)/12 when 3 | r (family D6: a hexagon
centre of A lies over one of B, and the 60° and 180° turns about it keep both layers).** r = 1: K = 2m² + 2m + 2 (6, 14, 26, 42, …);
3 | r: (1,3) 3, (2,3) 5, (1,6) 7, (4,3) 11, (5,3) 15, (5,6) 23, (7,3) 25, (7,6) 35, (8,3) 31. The first version missed the sixfold turn
(it gave 6, 10, 14, 22, … for these, and 2 for θ = 0); the script now adds every turn about a common hexagon centre (order 6) or common
bond midpoint (order 2) and finds them exactly when 3 | r. Proof: ζ = u·α/ᾱ (u a sixth root of unity), C = αL, N(α) ≡ 1 (mod 3), one
fixed class per sublattice under the 120° turn; Burnside gives (N/2 + 4)/3, and with the sixfold turns (60°, 180° fix no atom)
(N/2 + 4)/6; in-plane half turns pair the layers. Classical, credited: N and the angle (Lopes dos Santos, Peres, Castro Neto 2007, 2012,
arXiv:1202.1088, opened); Shallcross et al.; the D3/D6 families (Mele 2010, sublattice-exchange odd/even). No count of room kinds found
in the sources checked.

(a) Meteorite iron (meteor_exact.py FINAL ok; controls: identical nets → one-atom period; brute-force orbit count agrees; sheared bcc net
loses the mirror). Misfit = the largest |principal stretch − 1| of the strain put on the bcc net. a_f = 3.59 Å, a_b = 2.866 Å are assumed
model inputs; they only choose the approximants.
NW keeps the mirror x → −x (nets and stacking offsets checked) only for rectangular approximants:

| NW rectangular | period (fcc + bcc atoms) | room kinds |
|---|---|---|
| < 4%: 7:6 by 9:10, centred | 63 + 60 | 36 + 35 = 71 |
| < 2%: 8:7 by 10:11, centred | 80 + 77 | 45 + 44 = 89 |
| < 1%: 9:8 by 11:12, centred | 99 + 96 | 55 + 54 = 109 |
| < 0.5%: 9:8 by 12:13 | 216 + 208 | 120 + 117 = 237 |
| < 0.2%: 26:23 by 12:13, centred | 312 + 299 | 162 + 156 = 318 |

General 2×2 approximants (no point operation survives: kinds = atoms per period): NW 11+10 (< 4%), 77+74, 96+93, 97+93 (< 0.5%);
KS 11+10 (< 4%), 64+62 (< 2%), 82+79 (< 1%), 131+126 (< 0.5%). (The 7 Dec study measured misfit on the fcc side; at 1% it found 94+90.)
Known physics (credit, not claimed): coincidence-site and O-lattice theory (Ranganathan 1966; Bollmann 1970), CSL approximants of
irrational orientations (Ranganathan, Srivastava, Lord 2006), quasiperiodic interfaces (Xiong, Zou, Zhang, Jiang 2026), misfit
dislocations (Frank and van der Merwe 1949; Matthews).

## 3. Can the rooms be filled?

dehn_lib.py, dehn.py (FINAL ok), fill_test.py (FINAL ok). Dehn invariant D = Σ length ⊗ angle (Dehn 1901), exact over K = Q(√5):
angles with tan θ ∈ K by valuation vectors in Q(i) and Q(√−5) (z² = N1·N2; norm-one elements without valuations are roots of unity);
other angles by square class of −tan²θ (Kummer: different classes are independent mod π), relations inside a class found by PSLQ and
verified exactly in K(√−tan²θ); lengths by square class of K. Controls: D(cube) = 0, D(#126 regular heptahedron) = 0, D(regular
tetrahedron) ≠ 0, Σ D(golden Frustrua) = D(I·φ³) − D(I).

**Results (proved).**
- Every Frustruus of sections 1 (golden 11, stellation 7, great icosahedron 2, Dogstar 2, Sunstar 3) has D ≠ 0; its rooms are
  congruent or mirror images, so each room has D = D(F)/rooms ≠ 0. **No Frustruus-Room is a finite union without overlaps of DICTO
  heptahedra** (any tetrahedra, any sizes, with their point-reflected partners, the window pieces of #126 Theorem 7: all have D = 0 by
  #126 Prop. 4), nor of polyhedra each of which tiles space by congruent copies (D = 0: Debrunner 1980, Lagarias–Moews 1995, as stated in
  the Wikipedia article Dehn invariant, opened 8 Dec).
- The eight golden pairs from ID ⊂ O to M ⊂ I·φ³ have a part of D in angle classes that no two of the cycle's 31 plane normals make
  (new classes, or new primes 109, 2081 in the tan ∈ K class). **No finite mix of pieces whose faces lie in the 31 planes** (Vacuus-Solids
  and Hybrid-Vacuus stars of the icosahedral solids, Kepler–Poinsot stars, stellation cells), any sizes and placements, fills their rooms.
- Single kinds, any size (D(R) = n s D(P), vol R = n s³ vol P): the excavated dodecahedron (Vacuus-Solid (D, 5 − 2√5)), the great
  dodecahedron (Vacuus-Solid (I, 3√5 − 6)) and #62's 12-dented icosahedron (Hybrid-Vacuus (ID, 1/φ; pentagons)) fill no room and no
  part of any pair (support, ratio or n² test fails). Positive control: the D0 ⊂ sSD part against its own pyramid passes with n = 1.
- **Open:** mixes of several kinds of 31-plane pieces in the pairs whose D lies inside the 31-plane classes (I ⊂ Cleo, Cleo ⊂ D′, D′ ⊂ ID,
  the stellation and Sunstar pairs). Blocker: the Dehn conditions can be met by mixtures; a finite search over piece kinds and counts,
  or a constructive dissection, is needed.
- What does fill them: their own cells (stellation pyramids, wedges, dents, spikes; the 12 inward pyramids and 30 valley tetrahedra of
  Cleo ⊂ D′, and the 30 and 60 pieces of RT ⊂ M and M ⊂ I·φ³ in #35), and the six Dogstars for D0 ⊂ Sunstar.

## Figures
fig_cells.py → renders/html/figA, figB (house renderer render3d.py), fig_network.py (PIL, 2D), shots.sh (house shots.mjs, Playwright on
the host), compose.py → renders/cards/frustruus-golden-parts.png, frustruus-stellation-parts.png, frustruus-network-rooms.png. Each
script checks the drawn part / kind counts against the computed ones.

## Review (8 Dec): all findings applied in the paper (Theorem 4 split by 3 | r; Theorem 2 'contact separates the sphere';
Frustruus (D0, Sunstar) kept as the whole, the Sunstar dividing it; ten cases; third stellation layer = dent + spike; lattice constants
as model inputs; Theorem 5/6 wording; Dehn proof criteria; single-kind ratios compared at 100 digits; GI winding numbers float).

## Sources checked
Reference library (2026-11-03-reference-library): Dehn 1901; Debrunner 1980; Conway, Radin, Sadun 1999; Coxeter et al., The Fifty-Nine
Icosahedra; Ranganathan, Srivastava, Lord 2006; Xiong et al. 2026. Web (8 Dec): search on symmetry-inequivalent atoms of commensurate
twisted bilayers (Mele 2010 arXiv:1001.5190; Universal symmetries in twisted moiré materials, arXiv:2505.19485; Symmetry preservation in
commensurate twisted bilayers, arXiv:2502.03106): N and the D3/D6 Wyckoff analysis found, the count K not found. Studies:
2026-12-07-ekp-fair-die, 2026-12-07-meteorite-interface, 2026-12-08-twisted-bilayer, 2026-11-25-stellation-cycle, 2026-10-16-progenitors,
2026-12-07-hybrid-vacuus-table; papers #35 (progenitors-2), #126.

## Survey for Lean L2.3 (11 Dec 2026)
scripts/survey_l23.py (job l23-survey4; data/survey_l23.json, survey_l23.txt): angle classes of every edge of both solids of each of
the ten convex golden shells. I ⊂ D′ and D′ ⊂ ID use only angles with tan θ ∈ K (the valuation classes). Each of the other eight has a
nonzero part in a class with tan²θ not a square class of K, and each such class holds ONE angle per shell: cos²θ = 51/109 + 18√5/109
(ID ⊂ O, O ⊂ rTI, rTI ⊂ TI), 43/72 + √5/8 (TI ⊂ H, H ⊂ jtI, jtI ⊂ RT), 289/324 (H ⊂ jtI, jtI ⊂ RT), 17362121/21652805 +
1427256√5/21652805 (RT ⊂ M, M ⊂ I·φ³). These eight are proved in Lean by isolating that one angle (field argument, no valuations).
