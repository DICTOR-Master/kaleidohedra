# Fourteen-station audit of the twelve-station claims (12 Dec 2026)

Why: the golden cycle now has fourteen stations (the Keystone KS between D′ and ID, study 2026-12-10-loose-step-dprime-id;
the Dancing Sun DS between OG and rTI, study 2026-12-09-pacioli-hexagons). Papers written for the twelve-station cycle
state results that must be re-verified before their wording changes (decision 3 of 12 Dec). With Claude (Anthropic).
All data in the cycle's own frame (stations-exact.json = Dharma frame; KS from data_keystone_exact.json; DS rebuilt exactly
from the construction of loose_step_exact.py, corners in Q(sqrt2, sqrt3, sqrt5)).

## 1. #54 Theorem A (i): exactly one similar pair (scripts/audit14.py, data/audit14.txt)
Corner counts: I 12, D′ 20, ID 30, OG 102, rTI 90, TI 60, H 80, jtI 92, RT 32, M 32, I·φ³ 12, Cleo star 32 (#54), KS 60,
DS 92. The new stations share their counts with TI (KS, 60) and jtI (DS, 92); every other new pair differs in corner count.
- KS / TI, exact in Q(sqrt5): R²/d²min (circumradius over least corner distance, from the centre): TI 29/8 + 9√5/8,
  KS 45 + 20√5. Different, so not similar.
- DS / jtI: ratios of the three distinct squared corner norms: DS 1.05251897854542, 12/11 = 1.0909090909...;
  jtI 1.04315789254373, 1.0992453278328. Different (minimal polynomial of each difference is not x), so not similar.
- So Theorem A (i)-(v) hold for the fourteen-station cycle: exactly one similar pair, I and I·φ³; the whole turn (now
  thirteen steps) is a classical gnomon and nothing shorter is.

## 2. TI Star: the spike tips touch no station at golden scales
Against KS·φ^k and DS·φ^k, k = −2..4: no tip on the boundary, none at a corner, no station corner on the spike hull;
the smallest margin is 0.038 (KS·φ², tips). Float screen at 1e-9, the standard of the original claim (spiked-ti
scripts/contacts.py). Note: the original screen counted a tip "on a face" when it lies on an extended face plane; here
some tips lie on extended face planes of KS (k = 0) and DS (k = −2, 0, 1) but outside the solid, which is no contact; the
boundary test (signed distance 0) is the right one and finds none. The statement holds with fourteen stations.

## 3. #54 Proposition 1 (the windows S_j ⊂ s·X ⊂ S_j+1): rerun (scripts/gnomon14.py, data/gnomon14.txt)
Job gnomon14b, FINAL ok (13 nestings S_j ⊂ S_j+1 hold; 13 convex solids × 13 gaps). Exact in Q(sqrt5) wherever DS takes
no part; the three DS windows at 70 digits (exact forms still to identify).
- **24 windows** (12 stations: 23). **Every one is now a single scale at which s·X touches both neighbours**: the thin
  shells and wide windows are gone, because both split steps are tight (D′ touches KS, OG touches DS).
- Gone (13): the one-step gnomons D′ ⊂ s·D′ ⊂ ID and OG ⊂ s·OG ⊂ rTI; every window in the old gaps D′·φ³ → ID·φ³ and
  OG·φ³ → rTI·φ³ (including 2·M to φ²·M and ID·s, s in [1 + √5, φ³)).
- Kept (10, same gap and value): φ·ID and φ·OG between M and I·φ³; (φ³/3)·rTI, (φ³/3)·TI between M and I·φ³;
  (φ³/3)·RT between I·φ³ and the Cleo star·φ³ (star test); (3/2 − √5/6)·jtI between RT and M; H, jtI, RT at
  11/18 + 5√5/18 between M and I·φ³; rTI between ID·φ³ and OG·φ³.
- New (14), exact values: in the gap D′·φ³ → KS·φ³ (each twice its value between M and I·φ³): ID and OG at 1 + √5,
  rTI and TI at 4/3 + 2√5/3 = 2φ³/3, H, jtI, RT at 11/9 + 5√5/9, M at exactly 2, DS at 2.8240453183 (= 2φ³/3 to 70
  digits); in KS·φ³ → ID·φ³: rTI and TI at 31/19 + 14√5/19; between M and I·φ³: KS at 1 + √5/2 = φ³/2, DS at
  1.4120226592 (= φ³/3 to 70 digits); between RT and M: DS at 1.2811529494 (closed form not identified yet).
- Shortest gnomon: 2 steps (jtI between RT and M; RT between M and I·φ³); no one-step gnomon remains.
- Theorem A (the cycle's own stations as they are: only the whole turn is a gnomon) is unchanged; Proposition 1's
  numbers and its sentence "down to a single step (D′ and OG in thin shells)" change.

## 4. Frustruus of the two Keystone steps (scripts/frust_ks.py, exact Q(sqrt5), FINAL ok)
The method of study 2026-12-08-frustruus-additions (cycle12.py, frust_lib) on the new pairs; the published row D′ ⊂ ID
(LOOSE, 365/144 + 487√5/432) splits into two tight rows:
| pair | Frustruus volume | share of outer | tight? contact | parts |
|---|---|---|---|---|
| D′ ⊂ KS | 305/144 − 53√5/432 (≈ 1.843723) | 0.4481 | tight: 20 corners of D′ on 20 faces of KS | 1 |
| KS ⊂ ID | 5/12 + 5√5/4 (≈ 3.211752) | 0.4384 | tight: 60 corners of KS on the 12 pentagons of ID (60 contact edges, 12 contact faces: KS's pentagons lie in ID's) | 1 |
Controls: the two add up exactly to the published D′ ⊂ ID value; cycle12.json and the Keystone data share one frame; ID ⊂ KS
(wrong order) reports inside False. The two Dancing Sun steps follow in section 5.

## 5. The Dancing Sun at 70 digits (scripts/ds_exact.py, job dsexact, FINAL ok)
Corners exact in Q(sqrt2, sqrt3, sqrt5); volumes and incidences evaluated at 70 digits (exact simplification over that field
was too slow); closed forms by integer relation (mpmath findpoly, degree <= 8), each polynomial factored by hand into a
quadratic over Q (or its square). These are 70-digit identifications, not yet exact proofs.
- vol DS = (45 + 15√5)/8 (root of 16x² − 180x + 225): in Q(sqrt5) although its corners are not.
- OG ⊂ DS: Frustruus (295 − 20√5)/228 (≈ 1.097713), 0.1118 of DS; tight: 30 corners of OG on 30 faces of DS; parts 1.
- DS ⊂ rTI: Frustruus (−105 + 58√5)/8 (≈ 3.086493), 0.2392 of rTI; tight: 20 corners of DS on 20 faces of rTI; parts 1.
- Control: the two add up exactly (as written) to the published O ⊂ rTI Frustruus −5395/456 + 1633√5/228.
- Windows: DS between M and I·φ³ at φ³/3 (polynomial (9x² − 12x − 1)², the value of rTI and TI); between D′·φ³ and KS·φ³
  at 2φ³/3; between RT and M at (−15 + 9√5)/4 ≈ 1.2811529494 (polynomial (4x² + 30x − 45)²).

## 6. The Dancing Sun EXACTLY (python-flint; scripts/q235.py, ds_exact2.py, gnomon14x.py; jobs FINAL ok)
q235.py: exact arithmetic in Q(sqrt2, sqrt3, sqrt5) (8 rational coordinates, FLINT fmpq; inverse via the Galois
conjugates; signs by Arb balls with proved error bounds). With it every Dancing Sun number of section 5 is now exact:
- DS corners exact (scale √6/2 + √30/6, as in the 9 Dec study); every facet checked exactly planar and supporting.
- vol DS = 45/8 + 15√5/8 exactly; vol rTI − vol OG = the published O ⊂ rTI Frustruus exactly (control).
- OG ⊂ DS = 295/228 − 5√5/57, DS ⊂ rTI = −105/8 + 29√5/4 exactly (= the section 5 closed forms); contacts exact: 30
  corners of OG on 30 faces of DS, 20 corners of DS on 20 faces of rTI; one part each.
- #54 Proposition 1 rerun with DS exact (gnomon14x.py): the same 24 windows; the three DS windows are exact single
  touching scales: −15/4 + 9√5/4 (RT → M), 2/3 + √5/3 = φ³/3 (M → I·φ³), 4/3 + 2√5/3 = 2φ³/3 (D′·φ³ → KS·φ³).
So the whole fourteen-station audit is exact; nothing rests on numerical identification.

## 7. #132 Theorems 5 and 6 for the new rows (scripts/dehn_ks.py, exact Q(sqrt5), FINAL ok)
- D(D′ ⊂ KS) ≠ 0 and D(KS ⊂ ID) ≠ 0 (classes G(1,5,2), G(1,5,3), G(5,3,1), G(5,3,2)); they add up to the published
  D(D′ ⊂ ID) (control); D(cube) = 0 (control). So Theorem 5 (no space-filler fills a room) holds for both Keystone rows.
- Theorem 6 (no solids with faces in the 31 icosahedral planes): no class outside the 31-plane classes, for both rows as
  for the published D′ ⊂ ID; so Theorem 6 does not reach them (as before for that step).
- Dancing Sun rows: D(OG ⊂ DS) + D(DS ⊂ rTI) = the published D(O ⊂ rTI) ≠ 0, so at least one is nonzero; each alone needs
  Dehn invariants with angles of Q(sqrt2, sqrt3, sqrt5) (the library is Q(sqrt5) only): open. Rooms: the Dancing Sun is
  chiral (rotations only), so its pairs share no mirror with OG or rTI and each Frustruus is one room (not 120).

## 8. The step pieces of the four new steps (scripts/pieces14.py, method of [S3]; FINAL ok)
Labels (DICTO 12 Dec): G3′, G3″, G5′, G5″, with a face letter where a step adds two kinds. Each step's pieces add up exactly
to its volume.
- G3′ (D′ → KS): 12 pieces over D′'s pentagons, 15 corners (5 triangles, 7 pentagons), 4 edge lengths; one part; added
  65/72 + 431√5/360 times vol I.
- G3″ (KS → ID): 20 pieces over KS's hexagons, 9 corners (4 triangles, 3 quadrilaterals, 1 hexagon), 4 edge lengths (KS's
  pentagons lie in ID's faces and get no piece); added 4 + √5 times vol I.
- G5′ (OG → DS): G5′q, 60 over OG's quadrilaterals (10 corners); G5′h, 20 over OG's hexagons (22 corners); added
  39/76 + 55√5/76 times vol I (exact in Q(sqrt2, sqrt3, sqrt5); the sum lies in Q(sqrt5)).
- G5″ (DS → rTI): G5″p, 30 over DS's parallelograms (11 corners); G5″q, 60 over its other quadrilaterals (14 corners);
  added 111/8 − 141√5/40 times vol I. (DS is chiral, so its pieces come in one hand.)
