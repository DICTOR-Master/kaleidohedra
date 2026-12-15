# Part III Version 2: inclined prisms (draft text, 15 Dec 2026; DICTO: "continue with Goldberg until finished and ready for submission")
Source of every number: studies/2026-12-11-goldberg-part3-heptahedra/results/INCL-EXACT.md and logs there.

## Method (exact, whole families)
Squeeze model S = [[1, q], [q, r]], r > q² (every affine image up to similarity). For each target type 2-15 and each of the ten
labellings, the conditions become polynomials in (q, r, T) (squared lengths; side sums squared twice; angle conditions by the
imaginary part of a product of corner numbers). Eliminating q and r by resultants leaves a polynomial in the member parameter T
alone; only its real roots in the exact convex range can carry a tilt, and each is tested exactly over Q(T0) (Groebner basis
with s(r − q²) = 1); for type 2 (two conditions, two unknowns) the members between critical values are tested at one rational
member per interval. Every real tilt found is checked against the TRUE conditions (lengths and interior angles) at 60 digits,
and the new tilts once more from the published definition of the type (Mann, McLoud-Mann, Von Derau 2018; Rao 2017).

## Results (one-parameter families; convex ranges exact)
| family | convex range | type-2 tilts | types 3-15 |
| 7-III (e) | 0 < e < 1 | curves at e = 1/φ, 1/φ² (mirror pair) | type 5: one tilt at e = 1/φ, 1/φ²; else none |
| 7-VI (t) | 2 − √3 < |t| < 1 | glide lines at the type-2 members ±0.880081; curves at ±0.297701, ±0.331608, ±0.441582, ±0.747665 | at t = ±1/√3 (parallel sides, already type 1): untilted type 5; one tilt to type 10 (a square with a corner cut off); else none |
| 7-VII (t) | 0 < |t| < 0.485868 | glide lines at ±0.350864, ±0.459459; curves at ±0.308967, ±0.326413, ±0.341574, ±0.387766, ±(√2 − 1) | none |
| 7-VIII (t) | 0 < t < 1 | glide lines at 0.284938, 0.459459, 0.681250; curve at 0.928593 | none |
| 7-IX (w) | √5 − 2 < w < 1/φ (and its image under w -> −1/w) | curves at 0.348494, 0.483136 | at w = √2 − 1 (parallel sides): one tilt to types 5 and 6 (a cut 60° rhombus); else none |
(Types 3-15 rerun 16 Dec with the gap-fixed incl_famfast: unchanged.)

## Two-parameter families (16 Dec)
- 7-IV, type 2: open sets of members: no lean; on six member curves (degrees 3-4, mirror pairs) every member has a curve of
  type-2 leans of the new kind; on b1 = 1/2 the members are type 2 (glide line). Types 3, 5-15: exhaustive run pending (sampled:
  none). Own type 4: only the untilted shape (exhaustive).
- 7-V, type 2: open sets: no lean; eight member curves of the new kind; on b1² − b1 + 3b2² + 3b2 = 0 the members are type 2.
  NEW: the member (c1, c) = (5/4, −3/4) leaned at q = ±1/3, r = 7/3 is a type-4 pentagon (corners 90, 135, 108.43, 90, 116.57),
  no parallel sides. Types 3, 4, 6-15 exhaustive and own type 5: running.
- 7-II (four parameters): beyond the glide axes, not attempted.

## Method note for the paper (honesty)
The resultant method first dropped solutions inside common factors; found by a control (the 7-V type-4 lean) and fixed; all
one-parameter runs repeated with the fixed method. The two-parameter claims rest on Groebner elimination ideals (exhaustive), not
on sampling.

## Wording for the paper (to set once all jobs are in)
- New Proposition 5 (new space-filling inclinations): at the isolated members listed, a whole curve of leans (7-VI, 7-VII, 7-VIII,
  7-IX, 7-III) or a single lean (7-III type 5) makes P′ a tiling pentagon (type 2, resp. 5), so by Proposition 3 those inclined
  prisms fill space; these members are not type 2 themselves and have no parallel sides.
- Theorem (one-parameter families): for 7-III, 7-VI, 7-VII, 7-VIII (and 7-IX when complete), apart from the members listed, no
  lean makes P′ a tiling pentagon of any type 2-15; so for all other members the column route (Proposition 3) gives no inclined
  prism, and their inclined prisms stay open only through the two blocks named in Section 6 (non-column tilings; Rao's list).
- Open: 7-II off its glide axes (four parameters), 7-IV and 7-V (two parameters) as whole families.
