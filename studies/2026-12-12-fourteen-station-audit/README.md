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
Running (job audit14).

## 4. Frustruus of the two Keystone steps (scripts/frust_ks.py, exact Q(sqrt5), FINAL ok)
The method of study 2026-12-08-frustruus-additions (cycle12.py, frust_lib) on the new pairs; the published row D′ ⊂ ID
(LOOSE, 365/144 + 487√5/432) splits into two tight rows:
| pair | Frustruus volume | share of outer | tight? contact | parts |
|---|---|---|---|---|
| D′ ⊂ KS | 305/144 − 53√5/432 (≈ 1.843723) | 0.4481 | tight: 20 corners of D′ on 20 faces of KS | 1 |
| KS ⊂ ID | 5/12 + 5√5/4 (≈ 3.211752) | 0.4384 | tight: 60 corners of KS on the 12 pentagons of ID (60 contact edges, 12 contact faces: KS's pentagons lie in ID's) | 1 |
Controls: the two add up exactly to the published D′ ⊂ ID value; cycle12.json and the Keystone data share one frame; ID ⊂ KS
(wrong order) reports inside False. The two Dancing Sun steps (OG ⊂ DS, DS ⊂ rTI) need the library in Q(sqrt2, sqrt3, sqrt5).
