# The last loose step D′ ⊂ ID of the twelve-station golden cycle (10 Dec 2026)
DICTO (10 Dec): "is this step still loose" → yes (Vajrayana §2: the Cleo-star dodecahedron D′ = (2/3)·D sits loosely in ID); then "continue with jobs on compute machine", "penta-die". With Claude (Anthropic). Float (double precision, bisection to 1e-12); exact form to follow.

A solid S closes the step when, with common centre and axes, λmin (least scale holding D′) = λmax (largest scale inside ID); r = λmax/λmin. Stations: I, ID from stations.json (Dharma frame); D′ = 2 × face centres of I (Cleo star tips).

## Search (scripts/search.py, job dprime-id, FINAL ok; logs/search.txt)
- A. Dancing copies (20 roof truncated triangles through the centre, every angle 0–60° in 0.05°): no crossing.
- B. Wulff shapes (planes on 5-, 3-, 2-fold axes at 1, b, c): r 0.9472–1.3090; crossing cells 150 (a curve of closing members).
- C. Axis hulls (points on 5-, 3-, 2-fold axes at 1, b, c): r 0.9472–1.3090; crossing cells 107.
- Fixed: O, rTI do not close it.

## The closing members on the simplest edge (scripts/refine.py)
Both one-parameter families (only 5- and 3-fold) cross r = 1 at b = 0.838939048243, scale λ = 1.1135163644:
- Wulff 5+3: a truncated-icosahedron FORM (60 corners; 12 pentagons, 20 hexagons; not the Archimedean one). Contacts: all 20 corners of D′ on its faces AND all 60 of its corners on faces of ID: tight on both sides.
- Axis hull 5+3 (the dodecahedron–icosahedron hull family, the Metaxyhexecontahedron's family): a pentakis-dodecahedron FORM (32 corners, 60 triangles). Contacts: 20 corners of D′ on its faces; 12 of its corners on faces of ID.
The two appear at the same parameter and scale (likely polars of each other; to check). So D′ ⊂ ID is closed (float) — the third of the three loose steps, by a member of the same family that closed RT ⊂ I·φ³ (M, §3) and by its truncated-icosahedron partner.

## Penta-die families (DICTO: "penta-die") — job dprime-dice, FINAL ok (dice/logs/screen.txt, dice/data/screen.json)
The free-depth fair-dice screen of gap R14/L4 rerun with D′ and ID as the stations (dice/, stations O → D′, rTI → ID; 23 families, 200 values each; double precision, a locator only).
- Sign changes of t₁ − 1 (a fair die touching D′ and ID), screen level: Ih I20 + 60, RT30 + 60, I20 + RT30 + 60 on the arc D–I; Ih I20 + 60, RT30 + 60, I20 + RT30 + 60 on the arc I–RT; Th C6 + 12, O8 + 12, C6 + O8 + 12 on the pyritohedral arc; and the first family through Goi.
- The Penta-die's own family (Ih D12 + 60, arcs D–I, I–RT, D–RT) fits D′ ⊂ ID everywhere and never touches both: the Penta-die does not close this step.
- The old Goi control value (t₁ = 0.99707) belongs to O ⊂ rTI and does not apply here (stations changed); Goi itself gives t₁ = 0.8686 against D′ ⊂ ID.
- Not certified: certify.py with D′ and ID exact would pin each crossing (as on 4 Dec for O ⊂ rTI).

NEXT: exact b* and λ (Q(√5) or a quadratic over it), polarity of the two members, names (DICTO), and the dice result.

## The Keystone exactly, in the cycle's own frame (11 Dec; scripts/ks_station.py, data_keystone_exact.json; roadmap L1d.4)
Exact in Q(sqrt5) with fraction pairs (no floats in any decision). Planes: across the ten 3-fold axes through the 20 corners q of D′
(q·x <= |q|^2 = 1/2 + sqrt5/6, so D′ touches) and across the six 5-fold axes, the 12 corners p of I (p·x <= t5). The 5-fold constant
is in Q(sqrt5): t5 = |p||q|/b* = (3 + sqrt5)/8 = phi^2/4 (b* = sqrt((20 - 8 sqrt5)/3), Vajrayana #35 v5 §2; computed as the square
root in Q(sqrt5) of t5^2, checked by squaring). Result: 60 corners (each on its 3 planes, inside all 32, exact); D′ inside, all
20 corners of D′ on its faces; the Keystone inside ID, all 60 of its corners on ID's 32 faces. In Z[phi] its corners need
denominator 4, which divides the golden cycle's common scale 228: the Keystone is a station of the cycle like the others.
Independent run of scripts/exact_dprime.py (job keystone-exact, FINAL ok): b* minimal polynomial 9x^4 - 120x^2 + 80, lambda
minimal polynomial 80x^4 - 100x^2 + 1, both forms certified tight at 60 digits. Lean: DictoNesting/Cycle/St_ks.lean and
StepsKS.lean (scripts/keystone_lean.py), build running.
