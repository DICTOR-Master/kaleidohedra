# Which of #62's deltahedra are Vacuus-Solids or Vacuus-Polares? (4 December 2026)

DICTO · study for paper #62 (Shadows of the Fourth Dimension) and paper #123 (Building Out the Centre of the Vacuus).
The question is **DICTO's** (4 Dec 2026): "could the deltahedra in 62 be vacuus?"

> **Status box.** Study note, not published. Exact in Q(√5) for every solid built here; Slice-48 on its 60-digit
> rational coordinates (margins below). Job `deltavac`, FINAL ok, log `logs/deltahedra_vacuus.log`, data `data/results.json`.
> DICTO held #62 v2 for this result (4 Dec): the paragraph below, shortened, is now in the #62 v2 draft, §5 (after the
> excavated/augmented dodecahedron paragraph), with Wenninger and #123 in the references; Vacuus-Polaris not mentioned there
> (a negative result). Awaiting his re-read.

**Answer.** One of them is: the excavated dodecahedron is the Vacuus-Solid (dodecahedron, 5 − 2√5), exactly (this
member was already identified in #123, where it is credited to Wenninger, model 28). The augmented dodecahedron, the
12-dented icosahedron, Shadow-17 and Slice-48 are not Vacuus-Solids, and none of the five is a Vacuus-Polaris. The convex
variants TBP-5 and OCT-16 have no pits.

## Definitions used (quoted, not invented)

- **Vacuus** (#87, #110, #120; restated in #123 §2): "For a polyhedron P with a centre O inside, the Vacuus is the set of
  planes through O and an edge of P." As a built object (#87): one fin (triangle from O to an edge) per edge and one strut
  per corner.
- **Vacuus-Solid** (#123 §3): "Let P have O = 0 inside, faces f with outward unit normals n_f and distances d_f. … For
  λ > 0 put the core corner c_f = λ n_f/d_f on the axis of face f, and sink into each face the pyramid with that face as
  base and c_f as tip. … write t = λ / min_f d_f², so that t runs from 0 (every tip at O: the Vacuus) to 1 (the first pits
  close: the solid). Each pit wall is the triangle from an edge of P to a tip … The member at size t is the
  Vacuus-Solid (P, t): P less the pits."
- **Vacuus-Polaris** (#123 §7): "Take the polar reciprocal of a Vacuus-Solid in the unit sphere: one corner for each
  distinct wall plane, its pole. … the polar twin is P* with its corners pushed out along its own edges."

## The test (scripts/deltahedra_vacuus.py)

For a solid D with hull P (exact hull: floats propose faces, every face checked exactly):

| check | condition for D = Vacuus-Solid (P, t) |
|---|---|
| VS1 | every corner of D is a corner of P or strictly inside P |
| VS2 | as many inside corners as P has faces (one tip per face) |
| VS3 | parity: a corner v of P has 2·deg_P(v) edges in D (its edges of P, plus one wall edge per face at v) |
| VS4 | every face of P is replaced by exactly the triangles (edge of the face, one tip), and these are all of D's triangles |
| VS5 | every tip on its face's axis through O |
| VS6 | one λ = \|tip − O\| · d_f for all faces; then t = λ / min d_f² |

O = centroid of P's corners (the symmetry centre of every solid here); in addition the script tests whether the face axes
through the tips meet in any one point at all (any centre).

Vacuus-Polaris test: if D is a Vacuus-Polaris, its polar about O is a Vacuus-Solid, so the poles of D's distinct face planes
must pass VS1 and VS2; and (the law of #123 §7) every corner of D must lie on an edge line of the kernel K (the polar of the
hull of those poles, = P*), outside that edge.

## Results

| solid of #62 (equal edges checked exactly) | hull | corners on hull / inside | Vacuus-Solid? | Vacuus-Polaris? |
|---|---|---|---|---|
| **excavated dodecahedron** (32, 60) | dodecahedron | 20 / 12 | **yes: t = 5 − 2√5** (VS1–VS6 all hold, λ one value, axes meet at O) | no: its 20 distinct face planes have poles forming a dodecahedron with nothing inside (0 inside, 12 needed); its 12 tips are corners of the kernel icosahedron, not pushed out |
| augmented dodecahedron (32, 60) | 32 corners, 60 triangles (a triakis icosahedron's pattern) | 32 / 0 | no: no corner inside, so no pit (VS2); its 12 tips (5 edges each) lie on the hull (VS3) | no: its 60 face planes all lie at one distance from the centre (pole norm² 315/121 − 120√5/121), so its polar has 60 corners on the hull and none inside; no corner lies outside an edge of its kernel |
| 12-dented icosahedron (42, 80) | icosidodecahedron | 30 / 12 | no: only the 12 pentagons are pitted; the 20 triangles of the hull stay whole (VS2: 12 tips, 32 faces; VS4: 60 of 80 triangles are pit walls) | no: 80 poles, 60 on the hull (32 faces), 20 inside (VS2 fails); none of its corners on a kernel edge line |
| Shadow-17 (17, 30) | 17 corners, 30 triangles | 17 / 0 | no: no corner inside; it is its hull less five notches along the five folded edges, not less pits | no: 10 of its 30 poles lie on the hull but are not corners (P1) |
| Slice-48 (48, 92) | 24 corners, 32 faces (20 triangles, 12 quadrilaterals) | 24 / 24 | no: all 24 hull corners have 5 edges (odd, VS3); no hull face has a pit (VS4) | no: 92 poles, 12 on the hull (8 faces), 80 inside (P2) |
| TBP-5, OCT-16 | convex | all / 0 | no pits: only their plain Vacuus (t = 0) applies; a member with t < 1 has a pit in every face | no (their polars are convex, nothing inside) |

Exact values:
- Excavated dodecahedron: the equal-edged pit has depth h/r = 2√5 − 4 of the face distance, so the tip is at
  t = 1 − (2√5 − 4) = **5 − 2√5** ≈ 0.528 (found by the test, matching #123 Theorem 1 and the partial-Vacuus study);
  its 60 walls lie in 20 planes (the face planes of an icosahedron).
- 12-dented icosahedron (near miss): its 12 pentagonal pits are exactly those of the Vacuus-Solid (icosidodecahedron, t)
  at t = (√5 − 1)/2 = 1/φ (λ = 1/2 + 3√5/10 at edge 1; the pentagons are the nearer faces, so they set t); the same member
  also pits the 20 triangles, which the 12-dented icosahedron leaves whole. A whole triangle would need λ = d_tri² = 7/6 + √5/2.
- Augmented dodecahedron (near miss to a Vacuus-Polaris): its tips stand at height 2√5 − 3 ≈ 1.472 in units of the
  dodecahedron's face distance, on none of the dodecahedron's edge lines; the Vacuus-Polaris (icosahedron, 3√5 − 6), the small
  stellated dodecahedron, has its tips where those edge lines meet, at height √5 ≈ 2.236 (#123 §7; reproduced as a control).
- Slice-48 (rational coordinates given to about 60 digits; every sign decided exactly on them): smallest nonzero deciding
  quantity 0.0047 (Vacuus-Solid test) and 0.0022 (Polaris test); largest quantity read as zero 4·10⁻⁵⁹ (threshold 10⁻⁴⁰).
  The degree argument (VS3) needs only the pattern and which corners are on the hull.

## Controls (all pass; FINAL ok requires every one)

- Positive: the excavated dodecahedron, built only from the equal-edge condition, gives t = 5 − 2√5.
- Positive: the icosahedron with 20 triangular pits at depth 3√5 − 6 gives t = 3√5 − 6 and walls in 12 planes
  (Poinsot's great dodecahedron, #123).
- Positive (Polaris): the polar of that member (12 poles of its wall planes; face planes the polar planes of its 32 corners)
  passes the Polaris test: polar with 12 corners on the hull and 20 inside (20 hull faces), all 12 corners on the kernel
  dodecahedron's edge lines outside the edges, at height √5 (height² = 5): the small stellated dodecahedron.
- Negative: one pit of the excavated dodecahedron 10 % deeper fails (λ takes two values, 1 and 9/10).
- Negative: one tip moved sideways, depth kept, fails (tip off its axis; the axes no longer meet in a point).
- Negative: the dented icosahedron with one pit at a wrong depth (4/5 of the right one) fails (λ two values).
- Depth sensitivity: the dodecahedron with all pits at t = 1/2 is read as t = 1/2 exactly, and its edges are unequal: the
  test reads the actual depth, and only the equal-edged depth is 5 − 2√5.

## Proposed paragraph for #62's next version (the draft carries a shortened form in §5)

> The excavated dodecahedron belongs to a family of DICTO's paper #123. Take a dodecahedron and sink into each face a
> pentagonal pyramid whose tip lies on the face's axis, at a fraction t of the face's distance from the centre: t = 0 gives
> the Vacuus (the planes through the centre and the edges), t = 1 the dodecahedron. DICTO calls these solids
> Vacuus-Solids, and the member at size t Vacuus-Solid (dodecahedron, t). With every edge equal the tips lie at
> t = 5 − 2√5, the special size of #123 at which all the pit walls lie in the face planes of an icosahedron: the excavated
> dodecahedron of this section, Wenninger's model 28 [Wenninger 1971], is Vacuus-Solid (dodecahedron, 5 − 2√5) (exact in
> ℚ(√5)). The other equal-edged forms are not in the family. In a Vacuus-Solid each face of the hull becomes one pit, so
> every corner on the hull has an even number of edges; the augmented dodecahedron and Shadow-17 have all their corners on
> the hull, and Slice-48 has 24, all with five edges; the 12-dented icosahedron has pits only in the twelve pentagons of its
> hull, an icosidodecahedron, and leaves its twenty triangles whole. None of the five is a Vacuus-Polaris, the polar twin of a
> Vacuus-Solid (#123, §7). The convex variants TBP-5 and OCT-16 have no pits.

Reference to add: M. J. Wenninger, *Polyhedron Models*, Cambridge University Press, 1971, model 28. #123: DICTO DOI
10.5281/zenodo.24587124.

## LEADS

1. The 12-dented icosahedron's pits are those of Vacuus-Solid (icosidodecahedron, 1/φ) on the pentagons only. A family
   with pits in one kind of face only (a partial member) is not defined in #123; DICTO to say whether it is wanted.
2. Can a Vacuus-Polaris be a deltahedron at all? A first reading (not proved here): its face dual to a tip has as many
   corners as that face of P has sides, and its face dual to a corner v of P has between deg v and 2 deg v corners, so all
   faces of P triangles and all corners of degree 3 with walls flat across every edge would be needed: a tetrahedron; for
   the regular tetrahedron the walls are flat across an edge only at t = 0 (worked by hand, to be checked by script).
3. Slice-48 rests on 60-digit coordinates of a numerically solved form; an exact algebraic form would make its two
   negative answers exact rather than certified by margins (the degree argument is already exact).

Sources checked: #62 v2 draft source (papers/4d-shadows/paper.html, §4–§6 and Table 1); #123 v3 (§2, §3, §7, Theorem 1);
study 2026-10-27-4d-shadows (scripts render.py, render_card62.py, shadow17_j11.py for the constructions; data
form_V48_full_36.json for Slice-48; q5.py reused for exact Q(√5) arithmetic); study 2026-11-25-partial-vacuus README.
No figure: the one identification found (the excavated dodecahedron) is not new, it is already drawn in #123 Figure 1.
