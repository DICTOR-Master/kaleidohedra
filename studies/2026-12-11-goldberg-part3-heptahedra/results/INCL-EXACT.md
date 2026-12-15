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
