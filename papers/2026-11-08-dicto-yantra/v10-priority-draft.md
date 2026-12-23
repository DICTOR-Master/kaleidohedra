# #103 Version 10: draft text for §14 (earlier proposed yantras), not yet placed

Draft only, 23 Dec 2026. paper.html is not edited. Facts only: each figure is described by what it meets and what it breaks.

## Paragraph

**Earlier proposed yantras, and the conditions they meet.** Table 2a lists the yantras proposed before this paper that our
model reproduces, with the two angles of DICTO's rhombus O-E-T-E (§3): the angle at O is 2 atan u, the angle at T is
2 atan v. The figure is a rhombus exactly when u = v, which is Kulaichev's condition (a). Huet's classical yantra [1, 2] meets
Huet's conditions. It is a kite, so it does not meet (a), and in the three-decimal values P, Q, R, S = 0.332, 0.537, 0.602,
0.835 that Chiodo gives, the corners of t1 and t9 lie inside the circle and the centre of the circle is not the incentre of
the innermost triangle, so (b), (c) and (d) do not hold either. Kaivalyāśrama's grid (P, Q, R, S = 17, 27, 30, 42 out of 48)
puts the corners of t1 outside the circle, so it is not admissible. Kavi Mahesh's yantra (2023) uses rational heights; 16 of
its 18 marmas are exact and two miss by 0.02% of the diameter, so Huet's conditions hold only approximately. The yantra of
Kulaichev, Rao and Pustynski [4, 5, 6] meets Huet's conditions, (a), (b), (c), (d) and admissibility; it is the only figure
that does (Theorem 14), and it has 45 odd regions (41 triangles) and 28 sandhis, not the traditional 43 and 24
(Proposition 11). The golden-ratio constructions of Bolton and Macleod [20] and of Fonseca [21] meet the concurrencies only
nearly (Chiodo [2], pp. 381 and 386, n. 15), so they are outside the model, and no angles are given for them. DICTO's
rhombus yantra Rh345 (§3) takes u = v = 3/4 exactly, the rhombus with diagonals 3 : 4: it meets Huet's conditions, (a), (b),
(c) and admissibility exactly, misses (d) by 2.36·10⁻⁵ of the diameter, and has 45 odd regions (41 triangles) and 28
sandhis. The DICTO Yantra meets Huet's conditions, (b), (c), (d) and admissibility, and the Cleo-Antonius condition
uv = 2/φ³ in place of (a); it has 43 odd regions, all triangles, 18 marmas and 24 sandhis (Proposition 11, Theorem 15).

**Equal great triangles with the traditional form (DICTO's question of 23 December 2026).** DICTO's question: is there
another figure with equal great triangles that does not have the two extra small triangles? There is a whole family of them.
Take a rhombus u = v with Huet's conditions, (b), (c) and admissibility, and put c = u². For c_lo < c < c* (Proposition 17)
the figure has the traditional form, and (d) then fixes nothing, so it does not hold. For c > c*, beyond the threshold,
there are 45 odd regions. In the rhombus family, (d) holds only at Kulaichev's slope u = 0.7504385…, which lies above the
window. So, given Huet's conditions, (b), (c) and admissibility, equal great triangles together with (d) rule out the
traditional form (Theorem 14 with Proposition 11). Equal great triangles without (d) do not: the rhombi of Table 2b have the
traditional form. In them the incentre of the innermost triangle lies above the centre of the circle, by the amount shown.
In a scan of 21 values from c = 0.35 to c = 0.55 that offset shrinks steadily as c grows. Its limit at the end of the
window, c → c*, is 2.48·10⁻⁴ of the diameter, and no rhombus inside the window comes closer. At c* itself, t4's leg passes
through the corner touch (5,5,6) (Proposition 17).

## Table 2a. Earlier proposed yantras

| Yantra | u | v | angle at O | angle at T | kite or rhombus | condition broken |
|---|---|---|---|---|---|---|
| Huet classical [1, 2] (Chiodo's values) | 0.81310 | 0.70499 | 78.23° | 70.37° | kite | (a); (b), (c), (d) in the three-decimal values (t1 corner power −0.0327, t9 −0.0835, incentre offset −0.0210) |
| Kaivalyāśrama grid (17, 27, 30, 42 / 48) | 0.77460 | 0.74053 | 75.52° | 73.04° | kite | admissibility (t1's corners outside the circle, power +0.031); (a); (c), (d) |
| Kavi Mahesh (2023) | 0.81650 | 0.70711 | 78.46° | 70.53° | kite | Huet's conditions exactly (2 of 18 marmas miss by 0.02% of the diameter); (a) |
| Kulaichev–Rao–Pustynski [4, 5, 6] | 0.7504385 | 0.7504385 | 73.77° | 73.77° | rhombus | traditional form (45 odd regions, 41 triangles, 28 sandhis) |
| Bolton–Macleod (1977) [20], Fonseca (1986) [21] | n/a | n/a | n/a | n/a | n/a | concurrencies only nearly exact |
| DICTO's Rh345 (§3), u = v = 3/4 exactly | 0.75 | 0.75 | 73.74° | 73.74° | rhombus | (d) by 2.36·10⁻⁵; traditional form (45, 41 triangles, 28 sandhis) |
| The DICTO Yantra (Theorem 15) | 0.6793186 | 0.6950140 | 68.38° | 69.60° | kite | (a) (replaced by uv = 2/φ³) |

Angles are 2 atan u and 2 atan v. The DICTO Yantra's v is 2/(φ³u). Sources and numbers: rhombus.py and rhombus-data.txt (§3);
the Huet and Kaivalyāśrama residuals are from study 2026-12-23-yantra-v4-five, r2_published.py; Kavi Mahesh from §14.

## Table 2b. DICTO's further rhombus options: equal great triangles (a) with the traditional form

Every row has Huet's conditions, (a) (u = v), (b), (c) and admissibility. Offset (d) is the depth of the incentre of the
innermost triangle minus 1/2. It is negative, so the incentre lies above the centre (diameter 1). Counts: odd regions
(triangles), marmas, sandhis.

| Rhombus | u = v | c = u² | angle at O and T | counts | offset (d) | status of the counts |
|---|---|---|---|---|---|---|
| golden rhombus, diagonals 1 : φ (§3) | 1/φ = 0.618034 | 0.381966 | 63.43° | 43 (43), 18, 24 | −1.663·10⁻² | computed (60 digits) |
| 3 : 5 | 0.6 | 0.36 | 61.93° | 43 (43), 18, 24 | −1.995·10⁻² | computed |
| 2 : 3 | 0.666667 | 0.444444 | 67.38° | 43 (43), 18, 24 | −8.514·10⁻³ | computed |
| golden-product rhombus, u = v = √(2/φ³) = √(2√5 − 4); it meets both (a) and uv = 2/φ³ | 0.687121 | 0.472136 | 68.99° | 43 (43), 18, 24 | −5.692·10⁻³ | certified (study 2026-11-20-yantra-traditional-interval, cert4) |
| 7 : 10 | 0.7 | 0.49 | 69.98° | 43 (43), 18, 24 | −4.150·10⁻³ | certified (same study, cert4) |
| stella rhombus (§9.5), u = v = 1/√2 | 0.707107 | 0.5 | 70.53° | 43 (43), 18, 24 | −3.382·10⁻³ | computed |
| the limit at the end of the window, c → c* = 0.5565108… | → 0.745997 | → 0.556511 | → 73.45° | 43 (43), 18, 24 just below c* | → −2.48·10⁻⁴ | computed (u = √c* − 10⁻⁶: −2.4805·10⁻⁴) |
| for comparison: Rh345, u = v = 3/4 | 0.75 | 0.5625 | 73.74° | 45 (41), 18, 28 | −2.356·10⁻⁵ | certified (Proposition 11) |
| for comparison: Kulaichev's yantra | 0.7504385 | 0.5631580 | 73.77° | 45 (41), 18, 28 | 0 ((d) holds) | certified (Proposition 11) |

The scan (study 2026-12-23-yantra-v4-five, r1_rhombi.py, 80 digits): each value of u has exactly one admissible member. The
counts are 43 (43), 18, 24 at every scanned c from 0.35 to 0.55 and at u = √c* − 10⁻⁴ and √c* − 10⁻⁶, and 45 (41), 18, 28 at
u = √c* + 10⁻⁶. Offsets: −2.152·10⁻² at c = 0.35, −1.407·10⁻² at c = 0.40, −7.906·10⁻³ at c = 0.45, −3.382·10⁻³ at c = 0.50,
−5.131·10⁻⁴ at c = 0.55. The 60°/120° rhombus (u = 1/√3, c = 1/3) lies below c_lo, and its form is not certified here.
