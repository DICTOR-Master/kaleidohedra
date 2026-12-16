# Exact test: inclined prisms 7-II to 7-IX, one member per type (15 Dec 2026)

Question: for one exact member of each Goldberg type (members of the Part III Lean entry), does any affine image other than a similarity give one of the fifteen convex pentagon tiling types?

Method (scripts/incl_exact.py): image P' = S·P with S = [[1,q],[q,r]], r > q² (every affine image up to similarity). Each type's conditions become polynomials in q, r (equal squared sides; squared side sums; Im(Π wᵢ^cᵢ)^k = 0 for angle sums). Exact lex Gröbner basis over Q or Q(√3), with s·(r − q²) − 1 added; real roots in r, then q; r > q² kept. Every surviving candidate is checked against the true conditions (lengths, angles) at 60 digits, which removes the solutions of the squared forms only. Type 1 (two parallel sides) is excluded by the exact check that the member has none.

| Goldberg type | Lean member | Result |
|---|---|---|
| 2 | t2(1, −1/2, 3, 1/2) | own glide squeezes found (positive control); also type 4 at q = 0, r = 1/4 (a glide-axis tilt, covered by Part III's type-2 proof) |
| 3 | t3, e = 1/3 | FINAL ok: no image of any type except itself unsqueezed |
| 4 | t4(2/3, −1/4) | FINAL ok |
| 5 | t5(9/10, −3/4) | FINAL ok |
| 6 | t6(1/2) | FINAL ok |
| 7 | t7(1/4) | FINAL ok |
| 8 | t8(1/2) | FINAL ok |
| 9 | t9P0(1/3) (type 10, James) | FINAL ok |

Controls: each member is found as its own type unsqueezed. Non-generic members met and replaced: t4(1/2, −1/5) (mirror-symmetric: a type-5 image exists), t4(3/5, −1/5), t5(1, −1) and t5(1, −3/4) (two parallel sides: type 1, so they fill space anyway).

Scope: exact for these eight members; it rests on the completeness of the fifteen types (Rao) and on the conditions as transcribed (types 8 and 10 checked against Schattschneider 1978 and Mann et al. 2018). The families as a whole stay open.

Log: results/incl_exact_2026-12-15.log.

## Whole 7-VIII family, target pentagon type 2 (15 Dec 2026, scripts/incl_family.py, incl_t2crit.py, incl_t2_0928check.py)

Parameter T symbolic (convex for 0 < T < 1). For type 2 the two conditions (c = e; B + D = π as Im(w_B w_D) = 0, which for a convex pentagon means exactly B + D = π) are exact, so every real solution with r > q² is a genuine tilt. Per labelling: resultant in q, critical T from the discriminant, leading coefficient, T-only factors and the boundary r = q² (the degenerate factor r − q² and the boundary factor q² + 1, no real points, removed); exact test at one rational T per interval: none in every interval of every labelling. Exact test at the critical values: T = √15/5: none.

FINDING: at T0 = the root ≈ 0.928593 of T⁶ + 11T⁴ + 35T² − 39, labelling (0, 2) (sides a = b = d = e ≈ 15.962, c ≈ 20.275; no parallel sides), the condition c = e divides the condition B + D = π exactly (gcd over Q(T0)), so every tilt with c = e is a type-2 pentagon: a one-parameter curve of real tilts with r > q² (for example q = −3, r ≈ 17.50691; true type-2 residual 1.6e-50 at 60 digits). The inclined prisms of this member along that curve fill space (columns over the type-2 tiling). All critical values, all ten labellings (incl_t2crit.py --atK):
- T ≈ 0.459459 (T⁴ + 14T² − 3), 0.681250 (T⁴ + 6T² − 3), 0.284938 (3T⁶ + 25T⁴ − 39T² + 3): the member itself is a type-2 pentagon in that labelling, and the shared factor (r + 1)(q + α(r − 1)) gives a line of tilts through the untilted shape (q = 0, r = 1): the glide-axis tilts, as for 7-II.
- T ≈ 0.928593 (T⁶ + 11T⁴ + 35T² − 39): the curve c = e above, not through the untilted shape (the member is not type 2 in that labelling): new.
- T = √15/5: none. T ≈ 0.518392 (T³ + T² + 5T − 3): only r = 1 with q² ∓ 1.15276q + 1 = 0, discriminant < 0: none.
RESULT (type-2 target, whole 7-VIII family, 0 < T < 1): a tilt making the pentagon type 2 exists only for the four members above: three that are themselves type 2 (glide lines) and T0 ≈ 0.928593 (a curve). Every other member has none.
Pentagon types 3 and 4 (incl_famfast.py, resultants q then r, eliminant in T): no member of the family in 0 < T < 1 admits a tilt of either type (agrees with the Groebner job on type 3).
Pentagon types 5-14 (log incl_famfast8_5to14_2026-12-15.log; shared factors tested by resultants): candidates only at T ≈ 0.459459 and 0.518392, each tested exactly over Q(T0): none; the shared factor r − 1 (types 7, 8, 9) is the untilted member, with nothing else; the type-8 "curve" at 0.459459 (labelling (1,0)) lies on r = −1 (all type-8 conditions share only r + 1 there), not a squeeze. So no member of the family admits a tilt of any of the types 3-14. Type 15 (necessary conditions a = c, a = e, b = 2a, E = 90°: the full angle conditions exceeded 16 GB): candidates only at T ≈ 0.518392, exact test none. RESULT for the whole 7-VIII family: every pentagon type 3-15 is excluded for every member; type 2 occurs only at the three type-2 members (glide lines) and at T0 ≈ 0.928593 (a curve).

## Families 7-VI and 7-VII, target pentagon type 2 (15 Dec 2026, incl_t2crit.py --fam 6/7 --atK; log incl_t2_fam67_2026-12-15.log)

Exact convex intervals: 7-VI for 0.267949 < |T| < 1; 7-VII for 0 < |T| < 0.485868 (both families symmetric under T -> -T).
7-VI, all ten labellings: no type-2 tilt at any sampled member between critical values. At critical values:
- glide lines through the untilted shape (the member is itself type 2): T ≈ ±0.880081 (root of T⁶ + 35T⁴ − 29T² + 1);
- curves of type-2 tilts NOT through the untilted shape (new kind, as 7-VIII's T0): T ≈ ±0.331608 (57T⁶ − 189T⁴ + 11T² + 1), ±0.441582 (17T⁶ − 45T⁴ + 3T² + 1), ±0.297701 (21T⁸ + 48T⁶ − 222T⁴ + 8T² + 1), ±0.747665 (29T⁴ − 18T² + 1);
- none at ±0.577350, and at ±0.459459, ±0.735210 only r = 1 with q² ± cq + 1, |c| < 2: no real tilt.
7-VII, all ten labellings (logs incl_t2_fam67, incl_t2_fam7b): glide lines at T ≈ ±0.350864 (T⁴ + 8T² − 1) and ±0.459459 (T⁴ + 14T² − 3); new-kind curves at T ≈ ±0.308967 (degree 12), ±0.326413 (degree 10), ±0.341574 (degree 14), ±0.387766 (degree 12), and at T = ±(√2 − 1), where the member has two parallel sides (type 1 already) and the two type-2 conditions share a quartic factor; none elsewhere. True-condition checks (positive T; T -> −T is the mirror): residuals 0 to 2.5e-60 for all six.
Earlier note, 7-VII labellings (0,0)-(0,2): glide line at T ≈ ±0.350864 (T⁴ + 8T² − 1); new-kind curve at T ≈ ±0.341574 (degree-14 minimal polynomial); none elsewhere sampled; (0,3)-(1,4) rerunning (job incl-t2-fam7b; the first run stopped on a root-finder failure in the real-point scan).
The new-kind curves recur: at isolated members of each family, the equal-sides condition c = e forces B + D = π along a whole curve of tilts. True-condition checks (incl_curvecheck.py: shared factor exact over Q(T0), real point with r > q² at 60-70 digits, actual lengths and interior angles; a clockwise tilted pentagon is reflected first, which keeps lengths, angles and labels): 7-VI T0 ≈ 0.331608 (0,1), 0.441582 (0,3), 0.297701 (1,0), 0.747665 (1,3), and −0.331608: residuals 0 to 2.5e-60; 7-VII T0 ≈ 0.341574 (0,2): 3.1e-61; 7-VIII T0 ≈ 0.928593 (0,2): 3.1e-61. All genuine: at each of these members a whole curve of inclinations has a type-2 cross-section, so those inclined prisms fill space.

## Families 7-VI and 7-VII, pentagon types 3-15 (15 Dec 2026, incl_famfast.py --fam 6/7; logs incl_famfast6/7_2026-12-15.log)

7-VII (0 < |T| < 0.485868): every candidate member (T ≈ ±0.319517, ±0.321336, ±0.350864, ±(√2 − 1)) tested exactly over Q(T0): none; shared factor r − 1 (types 7, 8, 9) is the untilted member only. So no member of 7-VII admits a tilt of any type 3-15; with the type-2 result above, 7-VII is settled.
7-VI (0.267949 < |T| < 1): candidates only at T ≈ ±0.735210 (none) and T = ±1/√3. The member T = 1/√3 (corners in Q(√3); it has parallel sides, so it is type 1 already) was tested per labelling over Q(√3) (incl_6root3.py) with the true conditions at 60 digits:
- type 5 (labellings (0,2), (1,2)): the untilted member IS type 5 (residuals 1e-60); no other tilt (exact: identity only);
- types 7, 8: none (the resultant 'finite' flag had no admissible real solution);
- type 10 (labellings (0,2), (1,2), mirror pair): ONE tilt, q = ∓(5√3 − 6)/13, r = (3 + 4√3)/13, true residual 1.2e-60. Independent check from Rao's definition (incl_6root3_rao10.py): interior angles 90, 90, 135, 135, 90, sides a = b = 14.9930, c = e = 7.4965 (c + e = a), d = 10.6017: A = 90, B + E = 180, 2D + E = 360, 2C + B = 360 exactly. The cross-section is a square with one corner cut off at half the side: a pentagon of type 10 that is also type 1.
- all other types: none. So in 7-VI the only tilts to types 3-15 are at T = ±1/√3 (the type-10 square-with-cut-corner); everything else is excluded.

## Family 7-III, target pentagon type 2 (15 Dec 2026, incl_t2crit.py --fam 3 --atK; log incl_t2_fam3_2026-12-15.log)

Worked on the rational affine image y -> y/√3 of the Lean t3 pentagon (allowed: the squeeze covers every affine image; the untilted solid is q = 0, r = √3 there). Convex for 0 < e < 1. No type-2 tilt at any member between critical values. Curves of type-2 tilts, NOT through the untilted point, at e = 1/φ = (√5 − 1)/2 (labelling (0,0)) and e = 1/φ² = (3 − √5)/2 (labelling (1,4)); the two members are mirror images (equal side lists). True-condition check (incl_curvecheck.py): q = −41/20, r = 9.14194 (r − q² = 4.94), residual 3.1e-61 for both. (A first run used a stale script copy that ignored --fam and repeated 7-VIII; discarded.)

## Family 7-III, pentagon types 3-15 (15 Dec 2026, incl_famfast.py --fam 3; logs incl_fam3 (types 3-15; its type-2 part was the stale 7-VIII copy, discarded) and incl_fam3r (types 3, 5 with every zero-dimensional case resolved: real tilts r > q², true conditions at 60 digits, untilted solid (q, r) = (0, √3) labelled))

- type 3: the members flagged (e = 1/2 and ten roots of shared-factor eliminants) have only the untilted solid, which is type 3 already;
- type 5: ONE tilt at e = 1/φ² (labelling (0,0)), and its mirror at e = 1/φ (labelling (1,4)): q = 0.292350554 (11q⁴ + 26q³ + 10q² − 2q − 1 = 0), r = 5.007601018 (11r⁴ − 12r³ − 290r² + 396r − 121 = 0), true residual 1.6e-61. Independent check from Rao's definition (incl_fam3_rao5.py): interior angles 60, 135.522, 82.239, 120, 142.239; a = b = c = 1.47341, d = e = 1.04186; a = b, d = e, A = 60, D = 120 to 2.7e-51. A generic type-5 pentagon (no parallel sides): this inclined prism fills space;
- the other two type-5 labellings at the same members: the polynomial consequences hold but the true angle is off by 60° (residual π/3): rejected;
- types 4, 6-15: none (candidates tested exactly; shared factor r − 1 has no member in range; note r − 1 is NOT the untilted solid in the rational image, whose point is r = √3).
RESULT for the whole 7-III family: type 2 at e = 1/φ, 1/φ² (curves); type 5 at the same two members (one tilt each); nothing else.

## Family 7-IX (James's pentagon, own type 10), target pentagon type 2 (15 Dec 2026, incl_t2crit.py --fam 9 --atK; log incl_t2_fam9_2026-12-15.log)

Convex on (−2 − √5, −φ) and (√5 − 2, 1/φ); the two intervals carry the same pentagons (w -> −1/w: each critical member pairs with one in the other interval, with identical results). Exact arithmetic over Q(w0) in the polynomial ring (incl_toK: coefficients reduced modulo the minimal polynomial; the first two runs crashed in sympy's expression conversion; controls on 7-VIII reproduce). No type-2 tilt at any member between critical values. Curves of type-2 tilts, not through the untilted shape:
- w ≈ 0.348494 (and −2.869487), root of w⁸ − 24w⁷ − 76w⁶ + 40w⁵ + 102w⁴ − 40w³ − 76w² + 24w + 1, labelling (0,0): true residual 3.1e-61 at q = −1/4, r = 0.673532;
- w ≈ 0.483136 (and −2.069812), root of 3w⁸ + 8w⁷ + 60w⁶ + 72w⁵ − 142w⁴ − 72w³ + 60w² − 8w + 3, labelling (1,1): true residual 3.1e-61 at q = −8/5, r = 6.505028.
At w = √2 − 1 (and −1 − √2): zero-dimensional, no admissible real tilt, or none. Curve check moved to exact field arithmetic too (control 7-VIII T0: 2.0e-59).

## Family 7-IX, pentagon types 3-15 (15 Dec 2026, incl_famfast.py --fam 9, seven type groups; partial)

Done: types 4, 5, 6, 11, 12, 13 (and the candidates of 7, 8, 9 seen so far: no admissible real solution, or none).
- At w = √2 − 1 (and −1 − √2): ONE tilt, q = 2 − √3, r = 1, makes the cross-section a pentagon of type 5 (labellings (0,4), (1,0)) AND type 6 (labellings (0,3), (1,4)); true residuals 1.6e-61, 3.1e-61; independent Rao checks (incl_fam9_rao56.py) 8e-51, 9e-50. The shape: interior angles 60, 120, 120, 120, 120, sides 2, 1, 1, 1, 2 (times 1.6158): a 60° rhombus of side 2 with one 120° corner cut off by a unit equilateral triangle; two pairs of parallel sides, so also type 1. Parallelism survives every affine map, so the untilted member w = √2 − 1 already has parallel sides: its prism filled space already; this tilt adds types 5 and 6, no new space-filling member (as 7-VI's T = 1/√3).
- other candidates (w ≈ −2.069, 0.483, −2.004, 0.499, −2.068, 0.484): none.

## Family 7-IV (two parameters b1, b2), grid pilot (15 Dec 2026, incl_grid.py 4 16; log incl_grid4_2026-12-15.log)
Convex region: 0 < b1 < 1, −1/2 < b2 < 0 (float map). Exact single-member tests (all types 2-15, all labellings, true conditions)
at the 49 convex members of the 1/16 grid: 42 none (untilted type 4 only). The other 7 all lie on b1 = 1/2, where the member is
mirror-symmetric about x = 1/2: there the two type-2 polynomials share the factor (r − 1)(r + 1); the line r = 1 (|q| < 1) passes
through the untilted shape and is all type 2 (true residuals 1e-51 at q = −9/10; incl_grid4_mirror.py): these members are type 2
themselves and the line is their glide line (Proposition 4), nothing new. A pilot only: the whole two-parameter family needs a
decomposition of the (b1, b2) region by the critical curves (next).

## Family 7-IV, type 2, whole family by cell decomposition (16 Dec 2026, incl_cad2.py 4)
Convex region decomposed by the critical curves of R = Res_q(f1, f2) and the convexity boundaries (8 curves per labelling, degree
<= 4). 2D cells (one rational member each, exact): no admissible real tilt anywhere. Critical lines b1 = const (exact over Q(c)):
none, except b1 = 1/2 (mirror-symmetric members, type 2 themselves: glide line). CURVE CELLS: along certain critical curves of
members (labellings (0,0), (0,1), (0,2) and their mirrors (1,2), (1,3), (1,4) under b1 -> 1 − b1), every member has a whole
curve of type-2 tilts NOT through the untilted shape (shared factor of degree 2 over Q(b2)); true residuals 2e-52 to 7e-51 at
sample points (e.g. b1 = 1/4, b2 = −0.220829: q = −57/20, r = 8.26784). So 7-IV has ONE-PARAMETER SUBFAMILIES of members whose
inclined prisms fill space along a curve of leans (two-parameter analogue of the isolated members of 7-III, 7-VI to 7-IX).
To do: name the curves (their equations h(b1, b2) = 0 and ranges), the 0D cells (crossings), labellings (0,3), (1,0) (no curve
cells), types 3-15 for 7-IV and 7-V.

## 7-IV and 7-V, type 2: the member curves named (16 Dec 2026, incl_cad2.py; logs incl_cadn4/5_2026-12-16.log, incl_cad5_2026-12-16.log)
Each curve cell lies on one critical curve h(b1, b2) = 0 of members; every member of that arc has a degree-2 curve of type-2 leans.
7-IV (b1, b2 of Lean t4Pts; mirror b1 -> 1 − b1 swaps the pairs), all NOT through the untilted shape (new kind):
  2b1²b2 + 2b1² − 3b1b2 − 3b1 + 2b2³ + b2² + b2 + 1 = 0  |  2b1²b2 + 2b1² − b1b2 − b1 + 2b2³ + b2² = 0
  2b1³ + b1²b2 − 3b1² + 2b1b2² − 2b1b2 + b1 + b2³ + b2² + b2 = 0  |  2b1³ − b1²b2 − 3b1² + 2b1b2² + b1 − b2³ − 3b2² = 0
  b1⁴ − 3b1³ + 2b1²b2² + 2b1² − 3b1b2² + b2⁴ + 2b2² + b2 = 0  |  b1⁴ − b1³ + 2b1²b2² − b1² − b1b2² + b1 + b2⁴ + b2² + b2 = 0
7-V (b1 = c1, b2 = c of the rational image, c2 = √3c; convex region unbounded, decomposition now covers it whole):
  type-2 members: b1² − b1 + 3b2² + 3b2 = 0 (curve THROUGH the untilted shape: the member is type 2, glide line; incl. c1 = 9/7, c = −6/7);
  no tilt: b1 + b2 = 0 and b1² − b1 + 3b2² + b2 = 0 at the tested points ("no admissible real solution");
  new kind on 8 curves (degrees 3-4): b1³ + 3b1²b2 − 2b1² + 3b1b2² − 2b1b2 + b1 + 9b2³ + 12b2² + 5b2, b1³ + 3b1²b2 − b1² + 3b1b2² − 2b1b2 + b1 + 9b2³ + 3b2² − b2 − 1,
  b1³ + b1²b2 − 2b1² + 3b1b2² + 2b1b2 + b1 + 3b2³ + 4b2² − b2, b1³ + b1²b2 − 2b1² + 3b1b2² + b1 + 3b2³ − 6b2² − 5b2 − 1,
  b1³ − b1²b2 − 2b1² + 3b1b2² + 2b1b2 + 2b1 − 3b2³ − 4b2² + 2b2, b1³ − b1²b2 − 3b1² + 3b1b2² + b1 − 3b2³ − 9b2² − 3b2,
  b1⁴ − 2b1³ + 6b1²b2² + 4b1²b2 + 2b1² − 6b1b2² − 6b1b2 − 2b1 + 9b2⁴ + 12b2³ − 2b2,
  b1⁴ − 2b1³ + 6b1²b2² + 4b1²b2 − 6b1b2² − 6b1b2 + b1 + 9b2⁴ + 12b2³ + 6b2² + 3b2 (each "= 0").
2D cells (open sets of members): no tilt at all, both families. Still to do: 0D cells (crossings of these curves), the arcs' convex
ranges stated exactly, types 3-15 for 7-IV and 7-V by the same decomposition.

## 7-IV, types 3 and 5-15, whole family (16 Dec 2026, incl_cad2_types.py 4; log incl_cadt4_2026-12-16.log)
For each type and labelling, q and r eliminated by resultants (factors shared between resultants kept as candidates): the members
where a lean can give that type lie on finitely many curves h(b1, b2) = 0 (degrees 1 to 18); type 15 by its necessary conditions
(a = c, a = e, b = 2a, E = 90°). Exact test at an ordinary member (2/3, −1/4): no lean, every type and labelling. Each candidate
curve meeting the convex region tested exactly at up to three members on it (rational b1, algebraic b2, Groebner over Q(b2), real
admissible solutions checked): none, all 120 (type, labelling) pairs. So for 7-IV no lean makes the pentagon of types 3, 5-15,
except possibly at isolated members (crossings of candidate curves, not yet tested). Own type 4: not yet done (the untilted shape
is always a solution; needs the famfast-style resolve).

## 7-IX (James's pentagon), types 3, 7, 8, 9, 10, 14, 15: done (16 Dec 2026; logs incl_f9t3_2026-12-16.log, incl_f9t_7-15_2026-12-16.log)
Every labelling, whole family (both convex w-intervals): candidates at w = √2 − 1 and its image −1 − √2 (types 7, 8, 9, 14, 15):
no admissible real solution or none; shared factor r − 1 (types 3, 7, 8, 9, 10: the lean line r = 1) with candidate members
w ≈ −3.489366, −3.400296, −2.414214, 0.286585, 0.294092, 0.414214 (type 3) and −3.069635, 0.325772 (types 7, 8, 9): none at each.
7-IX SETTLED for types 2-15: type 2 on the two curves at w ≈ 0.348494, 0.483136 (and images); types 5 and 6 at the single member
w = √2 − 1 (parallel sides, already type 1); nothing else.

## GAP FOUND AND FIXED in incl_famfast (16 Dec 2026) — all types 3-15 results for 7-III, 7-VI, 7-VII, 7-VIII, 7-IX to be RERUN
Found by a control: 7-V restricted to the candidate conic 3c1² − 10c1c − 10c1 − 9c² + 2c + 5 = 0 (family 51 in incl_family.py)
has an exact type-4 lean at (c1, c) = (5/4, −3/4) (q = ±1/3, r = 7/3; Groebner at the single member: (4q ∓ r ± 1, (r + 3)(3r − 7))),
but incl_famfast reported "finite T []". Two places dropped solutions: (1) in the shared-factor branch, the common factor gg of two
eliminated conditions was divided out and never followed; (2) in the main branch, factors in T alone of the gcd of two resultants
(members where both vanish for every r) were divided out and never made candidates. Both now followed (each q-factor of gg tested
against a condition it does not divide; T-only factors added to the candidates). The fix only adds candidates: every tilt found
before stays. After the fix the control finds the tilt (true residual 1.2e-60). Until the reruns finish, the "none" results for
types 3-15 in the sections above are NOT final. Type-2 results (incl_t2crit, a different method) are not affected.

## 7-V: a NEW space-filling inclination, type 4 (16 Dec 2026)
Member (c1, c) = (5/4, −3/4) of the rational image of Lean t5 (c2 = √3c), labellings (0,2) and (1,3): the lean q = ±1/3, r = 7/3
makes P′ a type-4 pentagon. Exact: Groebner at the member (4q ∓ r ± 1, (r + 3)(3r − 7)); TRUE residual 1.6e-61. Independent check
(incl_fam5_rao4.py, 50 digits): corners 90, 135, 108.434949, 90, 116.565051 (sum 540); the two right angles are not adjacent and
each sits between equal sides (1.054093 = 1.054093; 1.178511 = 1.178511): type 4 (Kershner; B = D = 90°, b = c, d = e). No two
adjacent angles add up to 180°: no parallel sides, so not already type 1. The exhaustive search (incl_cad2_points, Groebner
elimination ideal in (b1, b2)) finds exactly two members for this labelling, (5/4, −3/4) and (6/7, −3/7); the second satisfies the
polynomial conditions but not the true angle conditions (residual π/2): not a tilt.
NOTE: the earlier 7-IV/7-V types 3-15 "none" results (incl_cad2_types) tested three members per candidate curve: a SAMPLE, not
exhaustive (this member was hit by the sampling). Superseded by the exhaustive runs incl-pts4, incl-pts5 (running).

## Reruns with the gap-fixed incl_famfast (16 Dec 2026, log incl_fx_2026-12-16.log)
Done: 7-III, 7-VI, 7-VII, 7-VIII types 3-15; 7-IX types 3-10 (types 11-15 running). Results UNCHANGED: every tilt found before is
found again (7-III type 5 at e = 1/φ, 1/φ²; 7-VI type 10 at ±1/√3; 7-IX types 5, 6 at w = √2 − 1 and its image), and nothing new.
New candidate lines checked: "FOR EVERY T" with factors (q, r − 1) or (q, r² − 3) are the untilted shape (own type). Lines tagged
"curve" (7-VI types 5, 6 at ±1/√3; 7-VIII type 8 at T ≈ 0.459459, T⁴ + 14T² − 3) have the shared factor r + 1 only
(incl_curvecheck with target type, exact over Q(T0)): no real lean (r > q² fails). Aside: the 7-VIII member T ≈ 0.459459 is
equilateral (all five sides equal). Candidates the fix added for 7-IX type 5 (w ≈ −2.069229, −2.00403, 0.483272, 0.498994): none.
7-IX types 11-15 rerun with the gap-fixed script: nothing (no candidate gives an admissible real lean). With the reruns above,
7-III, 7-VI, 7-VII, 7-VIII and 7-IX are SETTLED for types 3-15 by the fixed method; the one-parameter results stand as listed.

## 7-IV, own type 4, exhaustive (16 Dec 2026, incl_cad2_points.py 4 4 with OWN=1; log incl_own4_2026-12-16.log)
Groebner elimination ideal in (b1, b2) of the type-4 conditions + s(r − q²)(r + 1) = 1 + u(q² + (r − 1)²) = 1 (the untilted shape
and the inadmissible r = −1 excluded). Labellings (0,4), (1,1) (the untilted labellings): no member at all. The other eight: a
zero-dimensional set of members (generators of degree 11-13), none of them in the convex region. So no member of 7-IV has a
lean other than the identity that keeps it type 4.

## 7-V: a SECOND new space-filling inclination, type 3 (16 Dec 2026, Singular exhaustive run incl-spts5)
Member (c1, c) = ((7 + √5)/8, −(3 + √5)/8) ≈ (1.154508, −0.654508), labellings (0,0) and (1,4): the lean q = ±(√3 − 1),
r = 3√3 − 2 makes P′ a type-3 pentagon (TRUE residual 3.1e-61). Independent check (incl_fam5_rao3.py, 50 digits): corners 120,
97.761244, 120, 120, 82.238756; the 120° corners are A, C, D with C, D adjacent; the two sides at A equal (1.239314), and the side
opposite A equals the sum of the other two (1.417927 = 0.541600 + 0.876327): type 3 (Kershner: A = C = D = 120°, a = b, d = c + e).
No adjacent angles add to 180°: no parallel sides. So 7-V has two isolated new space-filling inclinations: type 4 at (5/4, −3/4),
type 3 at this golden member.

## 7-V, types 3, 4, 6-15: EXHAUSTIVE (16 Dec 2026; Singular modStd elimination, incl-spts5 + rerun incl-spts5r; logs incl_spts5*_2026-12-16.log)
All 120 (type, labelling) pairs finished, none open. For each, the elimination ideal in (c1, c) of all conditions with
s(r − q²)(r + 1) = 1 is zero-dimensional or a curve with no convex member (factor c1 + c only); every real member in the convex
region tested exactly (Groebner over Q, Q(c) or Q(c1)) and against the TRUE conditions. Members with a lean of the type:
- type 4 at (5/4, −3/4) (labellings (0,2), (1,3)): NEW, see above;
- type 3 at ((7 + √5)/8, −(3 + √5)/8) (labellings (0,0), (1,4)): NEW, see above;
- type 10 at (1, −1/2): this member has parallel sides (already type 1; its untilted types are 5 and 6);
- polynomial solutions failing the true conditions (not tilts): (6/7, −3/7) for type 4 (residual π/2); five type-15 candidates
  from the necessary conditions (residuals 0.09 to 1.6);
- otherwise the untilted shape (members also of type 6), "none" or no admissible real solution.
So 7-V is SETTLED for types 3, 4, 6-15. Own type 5 (non-identity leans): running (incl-sown5).

## 7-IV: a NEW space-filling inclination, type 5 (16 Dec 2026, Singular exhaustive run incl-spts4)
Member (b1, b2) = (6/13, −4/13) of Lean t4Pts (labellings (0,0), (1,2); mirror member (7/13, −4/13)): the lean
q = 5(1 − r)/24, r = (25 + 312√3)/937 (the positive root of 937r² − 50r − 311; r ≈ 0.603415, q ≈ 0.082622)
makes P′ a type-5 pentagon (Groebner at the member: (24q + 5r − 5, 937r² − 50r − 311); TRUE residual 3.1e-61). Independent check
(incl_fam4_rao5.py, 50 digits): corners 60, 139.106605, 70.893395, 120, 150; the 60° and 120° corners are not adjacent; the sides
at the 60° corner are equal (0.460395) and so are the sides at the 120° corner (0.398714): type 5 (Kershner: A = 60°, D = 120°,
a = b, d = e). No adjacent angles add to 180°: no parallel sides.

## 7-IV, types 3 and 5–15: SETTLED (exhaustive elimination; incl-spts4 120/120 labellings + rerun incl-spts4r of the 4 type-5 labellings with algebraic b1, 16 Dec 2026)
Rerun result: the algebraic members (0.427519…, −1/3), (0.572480…, −1/3) have no real tilt ("none"); the members (0.4, −1/5), (0.6, −1/5)
give q = ±0.20463493, r = 1.5456931 with true residual 1.0472 (fails). Logs: incl_spts4_2026-12-16.log, incl_spts4r_2026-12-16.log.
SO, for 7-IV, the only tilts that make a pentagon of types 3, 5–15 are the type-5 tilt at (6/13, −4/13) and its mirror (7/13, −4/13)
(recorded above). With own type 4 (only the untilted shape) and type 2 (curves, no open sets), 7-IV is settled for every type
except the type-2 0D crossing cells (not yet tested).

## 7-IV and 7-V, type 2: the 0D cells (incl-0d, 16 Dec 2026, scripts/incl_cad2_0d.py, FINAL ok; log incl_0d_2026-12-16.log)
Every crossing of two critical curves, and every vertical-tangent or singular point of one (h = ∂h/∂b2 = 0), found exactly (lex basis,
exact real roots, b2 rational or a polynomial in b1); the points in the convex region tested exactly as members (incl_cad2.test_member).
7-IV: 4 convex 0D points, in labellings (0,0), (0,1), (1,2), (1,3) (mirror pairs (0.519269, −0.072786)/(0.480731, −0.072786) and
(0.565203, −0.359612)/(0.434797, −0.359612)); 7-V: 3 convex points, (1.102558, −0.780669), (1.146472, −0.855880), (1.208859, −0.616129).
Each is a vertical-tangent point of a member curve and carries the curve of new-kind type-2 leans already recorded (true residuals
1e-51). The four "OPEN" crossings at b1 = −0.2071 and 1.2071 (7-IV) lie outside the convex region 0 < b1 < 1 (printed before the
convexity filter): irrelevant. No other 0D point in the convex region.
SO type 2 is SETTLED for 7-IV and 7-V in every cell (2D: no tilt; 1D: the member curves; 0D: points of those curves).
With types 3–15 (exhaustive) and the own types: 7-IV is SETTLED for all types; 7-V for all types except own type 5 in labellings
(0,1), (0,3), (0,4) (incl-sown5r running).

## 7-V own type 5, labellings (0,1), (0,3), (0,4): rerun incl-sown5r (16 Dec 2026, TMO 21600 s, W = 3): all three TIMEOUT, OPEN
The Singular modStd elimination did not finish in 6 h for any of the three (log incl_sown5r_2026-12-16.log). The other three
labellings of own type 5 (incl-sown5) gave only the untilted shape or members failing the true check (residual 1.0472).
Note: on timeout the Singular children were left running (orphans, killed by hand after checking they were this job's); the driver
must kill the process group on timeout (fix before any rerun). Next method for these three: split the ideal (fix the labelling's
own-type condition first, or eliminate with a different block order), or sample-free resultant chains as in famfast.

## 7-V own type 5 (0,1), (0,3), (0,4): METHOD=slim (slimgb) OOM (16 Dec 2026, job incl-sown5-slim)
Killed by the 22 GB memory cap after 18 min (3 labellings in parallel, kernel oom-kill; log incl_sown5_slim_2026-12-16.log): no result,
still OPEN. METHOD=elim (Singular eliminate) runs on compute-host-2 (incl-sown5-elim). Next if that fails too: resultant chains (famfast style).

## 7-V own type 5 (0,1), (0,3), (0,4): METHOD=elim (Singular eliminate) TIMEOUT (16 Dec 2026, job incl-sown5-elim, compute-host-2)
All three labellings hit the 21 600 s limit inside the elimination (log incl_sown5_elim_2026-12-16.log); still OPEN. The 20 h
modStd run (incl-sown5-long) continues. Next method, as planned: resultant chains (scripts/incl_sown5_res.py): Res_q of pairs of the
four conditions, then Res_r of pairs, giving polynomials in (b1, b2) alone.
- Pilot (0,1), 3 resultants, 15 s: two polynomials in (b1, b2) of degrees (58, 58) and (50, 50) with constant gcd. So no curve of
  members carries a tilted type-5 squeeze in this labelling: at most finitely many (b1, b2), to be found and tested exactly.
- Control (0,2) (settled earlier: only the untilted shape or members failing the true check): the chain leaves nothing outside the
  fixed-r factors r² − 3 (the untilted value) and r² + 4r − 23, consistent with the earlier result.
Jobs incl-sown5-res (compute-host: (0,1) with 6 resultants) and incl-sown5-res-node ((0,3), (0,4)) running.

## 7-V own type 5 (0,1): candidates (16 Dec 2026, job incl-sown5-cand, FINAL; c01.out)
Eliminant e(b1) = Res_b2(h1, h2), degree 2356, 38 factors; 162 real roots; 181 common real (b1, b2) with b1 in (-1, 2); **32 convex** (several near-duplicates). Roots: python-flint isolation, Newton-polished; near-repeated fibre roots by companion-matrix eigenvalues. Next: member test of the 32 (incl-sown5-member, running): tilted solutions of all type-5 conditions + TRUE check, with the S = I control.

## 7-V own type 5 (0,3), (0,4): resultant chains, 6 pairs, CAP (16 Dec 2026, job incl-sown5-res-node, exit 124 after 3 h)
Both labellings: the gcd of the step-2 polynomials in (b1, b2) **stabilised at degrees (4, 4)** from the second r-resultant on, through 9 resultants ((0,3): r03.out; (0,4): r04.out). A non-constant common factor: a possible CURVE of members (unlike (0,1), gcd 1). The factor itself was not printed before the cap; rerun with 3 pairs to factor it (incl-sown5-res3, running). (0,1) member test: incl-sown5-member, running.

## 7-V own type 5 (0,1): member test (16 Dec 2026, job incl-sown5-member, FINAL ok; complete resultant solve)
29 distinct convex candidates after polishing (|h1|, |h2| < 1e-47). At each, all real solutions (q, r) of the four type-5 conditions from the exact Res_q of every pair (degrees 4-16 in r); control (a planted solution (3/10, 17/10) of the shifted system) found at all 29. **Tilted solutions: 0 at every candidate; members: 0.** Survey result (numerical, 75 digits): no tilted type-5 member in (0,1); to be certified exactly before any claim.

## 7-V own type 5 (0,3), (0,4): the common factor (16 Dec 2026, from h_03_01/02, h_04_01/02)
gcd = (b1² − 3b1 + 3b2² + 3b2 + 3)² for (0,3) and (b1² − b1 + 3b2² + 3b2 + 1)² for (0,4): sums of squares (b1 − 3/2)² + 3(b2 + 1/2)² and (b1 − 1/2)² + 3(b2 + 1/2)², real zeros only (3/2, −1/2) and (1/2, −1/2), both degenerate pentagons (three corners on a line). No curve of members. Quotients h/gcd: candidate search + member test running (incl-sown5-0304).

## 7-V own type 5 (0,3): candidates + member test (16 Dec 2026, job incl-sown5-0304, l03)
Quotient h/gcd: eliminant real roots 165; common real (b1, b2) with b1 in (-1, 2): 182; **25 convex**. Member test (complete resultant solve, planted-solution control found at all 25): **0 tilted solutions, 0 members** (survey, 75 digits). (0,4): 32 convex candidates, member test running.

## 7-V own type 5 (0,4): candidates + member test (16 Dec 2026, job incl-sown5-0304, l04)
Quotient h/gcd: eliminant real roots 195; common real (b1, b2) with b1 in (-1, 2): 188; **32 convex** (26 distinct after polishing). Member test: planted-solution control found at all 26; **0 tilted solutions, 0 members** (survey, 75 digits).

**7-V own type 5, all three remaining labellings (0,1), (0,3), (0,4): no tilted member (survey).** With types 3-15 and the other own types settled, 7-V is settled at survey level. Before Part III v2 states it: an exact/certified version (certified root isolation of the eliminant factors is already rigorous; still to certify: the convexity filter and the absence of a real tilted solution at each of the 29 + 25 + 26 candidates).

## 7-V own type 5: CERTIFIED (16 Dec 2026; scripts incl_sown5_certA.py, incl_sown5_certB.py; logs results/cert-sown5/)
Rigorous for all three labellings (0,1), (0,3), (0,4): no convex member of 7-V has a tilted image meeting the four type-5 conditions.
- Stage A (exact, python-flint, integers): F_0..F_3, R_ij = Res_q for pairs 01 02 03 12 13; A_ij squarefree, only r+1 removed (no root r >= 0);
  H1 = Res_r(A_01, A_02), H2 = Res_r(A_01, A_03) (agree with the survey's h files up to constant and power of G); G = 0 only at a
  degenerate pentagon (sum of squares, exact); l1, l2 factored over Z; every e_ij = Res_b2(f_i, g_j) nonzero and factored (products checked).
- Stage B (arb balls, 1000 bits): every real root of every e_ij isolated; segment -b1 < b2 < -b1/3 bisected, discarded only on proof
  (cross product negative, or f_i / g_j nonzero). No window in b1 (the convex region is unbounded in b1).
- Stage C (acb balls; exact at rational boxes): every root enclosure r of the base A_ij refuted (non-real, or another A_ij nonzero).

| | (0,1) | (0,3) | (0,4) |
|---|---|---|---|
| candidate boxes | 40 | 32 | 36 |
| proved not convex (exact boundary points) | 2 | 3 | 2 |
| certified convex | 38 | 29 | 34 |
| no real solution at all | 38 | 29 | 33 |
| only the untilted (q, r) = (0, sqrt 3) | 0 | 0 | 1, at (b1, b2) = (1, -2/3) (exact Groebner solve) |
| open | 0 | 0 | 0 |

Corrections to the survey: (1) the survey missed 9, 4, 8 convex candidates (six of the (0,1) ones have b1 > 2, outside its window); every
survey candidate lies in a certified box; all missed ones are refuted. (2) (0,4) is not "no real solution at all": the untilted shape
solves the conditions at the member (1, -2/3); "no TILTED member" holds for all three. Rerun PREC=600 identical (Fable); rerun of stage B
on 16 Dec by me: all three COMPLETE. Trusted: flint/Arb root isolation, resultants, factorisation (factor products checked; H1, H2 match
the sympy files). Part III v2 no longer held on this point.

## Inclined 7-II off the glide axes, target type 2 (16 Dec 2026; PLAN-inclined-7II-off-axis.md)
- Stage 2 sweep (incl_7II_stage2.py, results/incl_7II_sweep_3000_2026-12-16.log, FINAL ok): 3000 random exact convex members x 10
  labellings: 0 with a real admissible lean q != 0; planted control (P = S1 P', S0 = [[1, 3/10], [3/10, 17/10]]) found.
- Stage 2b/2c, four parameters symbolic (python-flint resultants; incl_7II_stage2b.py, 2c; logs): in every labelling every factor of
  Res_q(F1, F2) is (i) linear in r with common root q giving r - q^2 = 0 identically (S degenerate), (ii) r = -1 or r = 0 (not admissible),
  or (iii) quadratic in r with discriminant = -(positive constant) x (squares): non-real except on the zero sets of the squares. In the
  normal form's labelling (0,1) the conditions share q(r + 1) (the known leans along the axes, q = 0) and nothing else generically.
- Stage 2d (incl_7II_stage2d.py): the exceptional member sets (square factors, leading coefficients, parameter-only factors): 5 to 11 per
  labelling, most meeting the convex region; l = 0 and l = 1 are degenerate (two corners coincide). Stage 2e (one level down) running.
  Where one condition vanishes identically on such a set, the members checked so far have two parallel sides (b2 = a2(-2b1-3): sides
  1,2 and 3,4; b1 = (1-2l)/(l-1) and a2 = b2(l-1)/(l+1): sides 2,4; a2 = b2(2b1l-2b1+4l-3)/(2b1l+4l+1): sides 1,4 and 2,3), so type 1, covered by 7-I.

## Inclined 7-II off the glide axes, target type 2: NEW LEANS (Fable, 16 Dec 2026 night; scripts incl_7II_stage2f*.py, logs results/incl7II/stage2f_*)
Structure lemma (proof in incl_7II_stage2f.py): for a convex ccw pentagon ABCDE with u = C - B, v = E - D not parallel, M the linear map
swapping u and v: S(ABCDE) is type 2 iff G(u,u) = G(v,v) (G = S^T S) and M(A - B) = -t(C - D), t > 0; for convex P the sign is automatic.
So P (without parallel sides) leans to type 2 in labelling L iff Phi_L(P) = det(W, C - D) = 0, W = det(u, A-B) u + det(A-B, v) v, and then
the leans form the whole conic G(u,u) = G(v,v) in r > q^2 (a curve of leans). Checked against the polynomial conditions in all ten
labellings (F1 = +-(G(u,u) - G(v,v)); det(u,v) F2 = (r - q^2)(Su.Su) Phi_L mod F1, exact). Convex region (all ten corner-triple
determinants > 0) forces 0 < l < 1, a2 < b2, 2a2b1 + 3a2 + b2 > 0.
- (0,1) own labelling: q = 0 only (Proposition 4). (1,3), (1,4): no lean (factors not convex or parallel sides; l = 1/2 gives q = 0 only).
- (0,0), (0,2), (0,3), (0,4), (1,0), (1,1), (1,2): Phi_L has a factor (degree 5-7) meeting the convex region in a 3-dimensional set:
  NEW space-filling inclined 7-II prisms (by Proposition 3), exact rational members for each, e.g. (0,2): (a2, b1, b2, l) =
  (1/3, -3/5, 1, 2/3), q = 1/2, r = 3/8 + sqrt(305)/40 (rechecked by me: all ten determinants > 0, no parallel sides, type-2 polynomials
  0 exactly, true conditions 4e-62, P itself not type 2 in that labelling). Controls: own labelling reproduces q(r + 1); members give
  CURVE in the independent Groebner test; moved off the set they give nothing.
- Correction to earlier stages: convex() in incl_7II_stage2.py tests only consecutive turns (admits pentagrams); stage 2f uses all ten.
  The 3000-member sweep found nothing because these sets have measure zero.
- Meaning: pairs of type-2 pentagons related by an off-axis squeeze (P type 2 in its own labelling, SP type 2 in another).
- Open: closed description of each set in the convex region; stage 3 (targets 10-15) running.

## Inclined 7-II off the glide axes, targets 10-15 (16-17 Dec 2026 night; incl_7II_inverse.py, logs results/incl7II/inv_T.log)
The four-parameter elimination (stage 3) ran out of memory (killed); replaced by the INVERSE ROUTE: P type 2 with SP of type T <=> P' of
type T with S^-1 P' of type 2, decided by the type-2 lemma (Phi_L(P') = 0). Exact normal forms of types 10-15 built from the definitions
(one half-angle parameter t; types 14, 15 rigid), each checked by the TRUE type-T conditions at 60 digits (residuals <= 1e-59).
- Type 15: no lean (Phi_L nonzero at the shape in all ten labellings). Type 14: no lean (Phi_L nonzero in all ten).
- Type 10: roots in labellings (0,1) t = 0.48313557..., (1,0) t = 0.34849439...
- Type 12: roots in labelling (0,4) t = 0.73927616..., -1.35267448...
- Type 13: roots in (0,0) t = 0.53451114..., -1.87086841...; (1,0) t = 0.46490395..., -2.15098194...; (1,3) t = 0.52448203..., -1.90664302...
  At every root: P' convex (ten corner triples) without parallel sides, TRUE type-T residual <= 1e-59, and an explicit type-2 image
  (metric G = I + k w w^T) with TRUE type-2 residual <= 2e-59: NEW space-filling inclined 7-II prisms whose cross-section is of type 10,
  12 or 13. Roots with negative t may be the same shapes as positive ones (half-angle beyond pi/2): to sort in the exact proof.
- Type 11: running. Next: exact proof per root (exact factor of Phi, isolating interval, convexity certified), then Part III v2 text.
- EXACT CERTIFICATE (incl_7II_inverse_cert.py, logs results/incl7II/cert_T.log): every root above isolated by an exact rational interval
  of width < 1e-40 (sympy intervals on the exact factor of Phi_L), and on it, in 200-bit interval arithmetic: sides > 0, all ten corner
  triples of one sign (convex), no two sides parallel. The normal form satisfies the type-T conditions identically; Phi_L = 0 exactly;
  so by the type-2 lemma each is a lean. Since e^{ih} = (1+it)/(1-it), t and -1/t give the same pentagon: the negative roots repeat the
  positive ones. DISTINCT NEW LEANS (one pentagon each): type 10 lab (0,1) h = 2 atan 0.48313557, lab (1,0) h = 2 atan 0.34849439;
  type 12 lab (0,4) h = 72.9492673...°; type 13 lab (0,0) h = 56.25° EXACTLY (angles 112.5, 90, 112.5, 135, 90), lab (1,0) h = 49.8678...°,
  lab (1,3) h = 55.3524...°. Type 11: one root so far (lab (0,2), t = 0.7744383...), search running.
- TYPE 11 CERTIFIED (17 Dec, cert11_*.log): lab (0,2) and (0,4) the same pentagon, t0 = 0.774438324... (degree-16 factor),
  h = 75.5111463...°; lab (1,1) t0 = 0.754115611... (degree-24 factor), h = 74.0410327...°.
  SUMMARY, inclined 7-II off the glide axes: leans to type 2 (conic, Fable's lemma), to types 10 (2 shapes), 11 (2), 12 (1), 13 (3, one
  with h = 56.25° exactly); none to 1, 14, 15; types 3-9 by the inverse squeeze searches. All roots certified exactly.

## INDEPENDENT CROSS-CHECK, one-parameter families, target types 3-8 (17 Dec 2026; DICTO: the groups where no member qualified
"seemed dubious"; scripts incl_affine_xcheck2.py, logs results/affx/)
Second method: a lean to type T exists iff the member is an orientation-preserving affine image of a type-T pentagon, not a similarity
(any such map = rotation x squeeze); necessary condition: the five ear areas proportional (exact resultants), each candidate then tested
directly at 60 digits (map from three corners, the other two compared, det > 0, both convex, similarity excluded). Targets: the Lean
normal forms (3, 6, 7, 8) and the two-parameter forms of 4, 5 (the test is affine-invariant, so rational affine images serve).
Controls: 7-III type 5 at 1/phi, 1/phi^2 (recorded) found again, as squeezes.
RESULT for 7-III, 7-VI, 7-VII, 7-VIII, 7-IX x types 3-8 (all ten labellings): every recorded lean found again (7-III type 5;
7-IX types 5, 6 at w = -1 - sqrt2); nothing new for any family. Extra hits sorted: 7-VI type 6 lab (1,0) and 7-VIII type 8 lab (1,1)
are SIMILARITIES (the member is itself of that type: untilted); 7-VI type 5 at T = 1/sqrt3 (lab (0,3), (1,2)) is a real squeeze, BUT
that member has two pairs of parallel sides (exact: sides (0,2), (1,3)), as has 7-IX at -1 - sqrt2 (sides (0,3), (2,4)): their inclined
prisms fill space for every lean already (type 1), so nothing changes. DISCREPANCY noted: incl_famfast reported "no real lean" for
7-VI type 5 at +-1/sqrt3 (shared factor r + 1 only); the affine route finds one. Effect on the results: none (parallel-sided member);
effect on the method: incl_famfast's curve branch can miss leans at members with parallel sides — to look at before reusing it.
Types 9 and 10-15: running (type 9 has no positive control yet).
- Cross-check, types 9-14 (logs results/affx/affx_F.log, affx9_F.log): types 10-14, every family, all labellings: the only affine image
  is 7-VI type 10 at T = 1/sqrt3 (labellings (0,3), (1,2)), the recorded lean (a parallel-sided member); 7-IX against type 10 is
  "identically" in its own labelling (the untilted shape); nothing else. Type 9 (form from the definition; elimination fixed after a
  first run that produced nothing): no affine image in any family or labelling, as recorded. CAVEAT: the type-9 run has no positive
  control (no family is type 9, and no rational point of the type-9 curve with A > 90 deg was found to plant one). Type 15: the first
  run crashed on an unused line (fixed); rerunning.
- Cross-check, type 15 (logs results/affx/affx15_F.log; root finding made robust after a non-convergence): no affine image in any
  family or labelling, as recorded. CROSS-CHECK COMPLETE for types 3-15 x the five one-parameter families: it agrees with the
  records everywhere (type 9 without a positive control).
- Type-9 CONTROL (incl_affx9_control2.py): the planted type-9 control over Q(sqrt 28921) was too slow (killed); instead the constraint
  path that type 9 uses was run on type 10 written in the same layout (target P10(u), constraint v - u): it finds the recorded 7-VI
  type-10 lean at T = 1/sqrt3 in labellings (0,3), (1,2) (t = -1 - sqrt2, the same pentagon as t = sqrt2 - 1), FINAL ok. So the
  type-9 path finds planted solutions; with the type-9 form checked by the true conditions (11 samples), its "none" stands as the
  others do.

## INDEPENDENT CROSS-CHECK, two-parameter families 7-IV, 7-V (17 Dec 2026, scripts/incl_affine_xcheck3.py, job incl-affx3b FINAL ok; logs results/affx/affx3_F_T.log)
Method as for the one-parameter families (ear areas proportional; resultants to a polynomial in b1; every real candidate solved back and
tested directly at 60 digits; common curves followed, by substitution or by resultant with the curve, or shown degenerate or
inconsistent). Targets: types 3, 6, 7, 8, 10-15 (one-parameter or rigid normal forms), all ten labellings. Planted control (a 7-VI
member with one corner moved by b2) finds the recorded type-10 lean at (1/sqrt3, 0) as an isolated point.
- 7-V type 3: the recorded lean at ((7 + sqrt5)/8, -(3 + sqrt5)/8), labellings (0,0), (1,4): found again.
- 7-V type 10 at (1, -1/2): the recorded member with parallel sides; 7-V type 6 at (1, -1/2): the member itself (similarity judged in
  the TRUE coordinates; 7-V is computed in its rational image).
- 7-V type 3, curve c1 + c = 1 (labellings (0,1), (1,0)): convex members, but the conditions on it are inconsistent (Groebner basis [1]).
- 7-IV: curves b1^2 + b2^2 (degenerate) and b1^2 + b2^2 + b2 (followed): no lean. Everything else: no affine image.
AGREES with the exhaustive records for every type tested; nothing new. (Types 4, 5 for these families rest on the exhaustive runs.)
