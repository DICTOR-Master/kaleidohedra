# #103 Version 4 of the Yantra Lean entry: DICTO's five theorems (study 2026-12-23)

DICTO, 23 Dec 2026, chose the five theorems: (1) the full classical set is impossible; (2) Kulaichev's yantra does not
have the traditional form; (3) the DICTO Yantra meets everything, the traditional form included; (4) it is unique
(Theorem 15); (5) equal great triangles rule out the traditional form (strong form without (d) to be tried). DICTO's further
question (credit DICTO): "is there not maybe one more option, another equal triangles set that doesn't cut small triangles?"
Entry: kulaichev-yantra-lean, branch v4-five from 621c336.

## 1. The rhombus question and the strong theorem 5 (r1_rhombi.py; computed at 80 digits, counts in decimal mode at 60 digits)

**The strong theorem 5 is false.** For every scanned c = u² in the window (c_lo, c*) of Proposition 17, the rhombus
u = v with Huet's conditions, (b), (c) and admissibility exists (one admissible member per u), and it has the traditional
form 43 (43 triangles), 18 marmas, 24 sandhis. It misses only (d). At u = √(2/φ³) (the golden-product rhombus, which
meets both (a) and uv = 2/φ³) and at u = 7/10, these counts are certified (study 2026-11-20-yantra-traditional-interval,
cert4). So equal great triangles without (d) do not rule out the traditional form. Theorem 5 holds only with (d), and
then it is the same statement as theorem 1.

The (d) offset is the incentre depth of the innermost triangle minus 1/2. It is negative, so the incentre lies above the
centre, and it shrinks steadily as c grows: −2.152e-2 (c = 0.35), −1.663e-2 (1/φ), −8.514e-3 (u = 2/3), −5.692e-3
(golden product), −4.150e-3 (7/10), −3.382e-3 (1/√2), −5.131e-4 (c = 0.55). As c → c*, it tends to −2.48e-4
(u = √c* − 1e-6: −2.4805e-4). No traditional rhombus misses (d) by less than about 2.48e-4. Just above c*, the form is
45 (41), 18, 28. Rh345 misses (d) by −2.356e-5, and Kulaichev's yantra by 0 to 3e-22. Full log: r1.log on the compute
host. The facts also went into the paper draft (§14 table 2b).

## 2. Earlier yantras (r2_published.py)

Huet classical (Chiodo's 3-decimal values): t1 corner power −0.0327, t9 −0.0835, incentre offset −0.0210. It is admissible.
Kaivalyāśrama grid: t1 power +0.0306 (outside the circle), t9 −0.0453, offset +0.0062. It is not admissible.
Draft table: papers/2026-11-08-dicto-yantra/v10-priority-draft.md.

## 3. Lean (g1_kraw.py, g2_sandhi.py; modules YantraCert/V4)

- 18 unknowns (b0..b8, w0..w8). The apexes are fixed by Huet's conditions. There are 18 polynomial equations (K: (a)'s
  equal heights; D: the Cleo-Antonius product, √5 as variable 99 enclosed to 1e-60). Each system has a Krawczyk
  certificate on the box of 40-decimal centres ± 1e-30, checked on rationals by `decide +kernel` (CheckK: 29 s,
  5.7 GB). Max M 5.9e-11 (K) and 6.1e-12 (D); max |F(c)| bound 2e-41 and 4e-41.
- Sandhi certificates: K has 28 certified crossings and D has 24. The four extra crossings of K are t4's two legs with
  t5's base and with t5's legs (sides 10, 11 with 12, 13, 14). That is the threshold crossing of Proposition 17.

## 4. The twelve compared theorems (branch v4-five; Challenge 312 lines, 20,380 bytes)

| DICTO's theorem | Lean | status |
|---|---|---|
| 1 full classical set impossible | `no_classical_traditional` | proved |
| 2 Kulaichev's yantra not traditional | `kulaichev_not_traditional` (28 certified sandhis, so not 24) | proved |
| 3 DICTO Yantra meets everything | `dicto_exists` (Huet, (b), (c), (d) unsquared, uv = 2/φ³, admissibility) | proved without the traditional form |
| 4 uniqueness | `dicto_near` (unique in the exact box ± 1e-30), `dicto_near_admissible` | proved in the box; global uniqueness not formalised |
| 5 equal great triangles exclude the traditional form | `equal_great_not_traditional` (with (d)) | proved; the strong form without (d) is false (section 1) |

Obstacles, named exactly:
- Theorem 3, traditional form. (i) The odd-region count (43, all triangles) needs the faces of a planar segment arrangement
  (a Jordan-type theory of polygonal regions), which Mathlib does not have. (ii) The exact counts of 18 marmas and
  24 sandhis need upper bounds. Every one of the other 327 pairs of sides must be shown disjoint, meeting at a corner, or
  meeting at a marma. The marma pairs meet through the exact concurrency equations, which a sign certificate on a box
  cannot decide; they need a symbolic link from equations 2..13 to the point set. The lower bound alone (24 certified
  crossings) does not give equality.
- Theorem 4, global. The admissible range is unbounded in the slopes. New corner charts are needed as u → 0 and v → 0,
  and √5 enters the system. The global census of study 2026-11-15 does not cover the Cleo-Antonius system.

Blind pre-score of `dicto_unique` (a fresh reviewer who saw only the statement and its docstring): BORDERLINE, notability 2/5.
The wording is honest, but it reads as an equation count, and the constant may read as tuned because its link to the
traditional form lies outside the theorem. As DICTO decided, the theorem was built anyway, with the condition stated
openly as his.

Axioms of all twelve theorems: propext, Classical.choice, Quot.sound. No sorry and no native_decide.

Controls (controls/): C1 the sandhi bound used for "not 28"; C2 one of Kulaichev's extra sandhis claimed on the DICTO box;
C3 the K Krawczyk check with the b4 centre moved by 1e-25; C4 the DICTO Yantra claimed to meet (a); C5 the extra crossings
removed while still claiming 28. All five fail. C2b and C3b prove the negations of the C2 and C3 checks by
`decide +kernel`, so those checks are decided false, not merely stuck.
