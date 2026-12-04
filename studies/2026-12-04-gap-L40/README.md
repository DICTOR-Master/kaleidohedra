# Gap L40: #108 Observation 4 (the second Vacuus), exact (4 December 2026)

For DICTO, not for publication. Concordance gap L40 (home #108 The Atlas of the Chains), main priority (V SF A), DICTO 4 Dec:
"4 6 and 8 ok go ahead". Computed on the compute host through the job runner (job gapL40, log `logs/gapL40.log`, last line
`FINAL ok`). Computation, checking and drafting with Claude (Anthropic).

> **Status box.** Verdict: **closed, by exact computation.** Observation 4 holds exactly once it says *mirror of the
> polytope*; read with *mirror of the generating group* (its own wording) it omits two cases. No paper or Concordance text
> other than row L40 was changed.

## The definitions used (DICTO's, quoted)

- #120 §2.1 (from #110 §2, which widens #87): "Let X be a convex polytope in ℝ^d and O a point in its interior … The ridges of
  X are its faces of dimension d − 2: edges when d = 3, two-faces when d = 4. Each ridge f spans with O exactly one hyperplane
  through O, its plate … The Vacuus of (X, O) is the set of plates, each with the ridges on it." And: "A mirror of X is a
  hyperplane through O whose reflection maps X onto itself."
- #108 §5, Observation 4 (the second Vacuus), as published: "A central slice that is not a mirror of the group yet carries
  three or more faces occurs in only these: the cuboctahedron (4 hexagons) and the icosidodecahedron (6 decagons), the
  quasi-regular great polygons; and, in four dimensions, only the runcinated 5-cell and the 4D permutohedron, whose five such
  slices are the five DICTO 1:2 Truncated Octahedra at the heart of #105. The B4 polytopes that showed such slices are the
  24-cell, the rectified 24-cell and the truncated 24-cell in disguise, whose slices are F4 mirrors: the scan detects hidden
  symmetry. The F4 and H4 families have none: the Queens' Vacuus is exactly their 60 mirrors."
- Scope (#108 §1): the seven chain groups A3, B3, H3, A4, B4, F4, H4, every seed of zeros and ones (labels λ_i = α_i · x on
  unit simple roots; Wythoff's construction): 21 polyhedra and 60 four-dimensional polytopes, centre O = the common fixed
  point.

## Result (exact)

**Proposition (exact computation over the 81 polytopes).** Call a plate *second* if it carries three or more ridges and is
not a mirror of the generating group W. Second plates occur in exactly ten of the 81 rows:

| group, seed | polytope | plates | on mirrors of W | second plates | ridges on each | mirrors of the polytope | corners on each / edges crossed |
|---|---|---|---|---|---|---|---|
| A3 (0, 1, 0) | octahedron | 3 | 0 | 3 | 4 | 3 of 3 | 4 / 0 |
| A3 (1, 0, 1) | cuboctahedron | 4 | 0 | 4 | 6 | 0 of 4 | 6 / 0 |
| A3 (1, 1, 1) | truncated octahedron | 15 | 0 | 3 | 4 | 3 of 3 | 8 / 0 |
| B3 (0, 1, 0) | cuboctahedron | 4 | 0 | 4 | 6 | 0 of 4 | 6 / 0 |
| H3 (0, 1, 0) | icosidodecahedron | 6 | 0 | 6 | 10 | 0 of 6 | 10 / 0 |
| A4 (1, 0, 0, 1) | runcinated 5-cell | 5 | 0 | 5 | 14 | 0 of 5 | 12 / 0 |
| A4 (1, 1, 1, 1) | 4D permutohedron | 65 | 0 | 5 | 6 | 0 of 5 | 24 / 0 |
| B4 (0, 0, 1, 0) | rectified 16-cell (= 24-cell) | 12 | 4 | 8 | 8 | 8 of 8 | 12 / 0 |
| B4 (0, 1, 0, 1) | cantellated 16-cell (= rectified 24-cell) | 84 | 4 | 8 | 8 | 8 of 8 | 24 / 0 |
| B4 (0, 1, 1, 1) | cantitruncated 16-cell (= truncated 24-cell) | 84 | 4 | 8 | 8 | 8 of 8 | 48 / 0 |

Hence, exactly:
1. **A plate off every mirror of the polytope itself carries at most two ridges**, in all 81 polytopes except four: the
   cuboctahedron (4 plates of 6 edges), the icosidodecahedron (6 of 10), the runcinated 5-cell (5 of 14 two-faces) and the
   4D permutohedron (5 of 6 two-faces). This is Observation 4, exact, with "mirror of the polytope" in place of "mirror of the
   group".
2. The other six rows have second plates only because the generating group is smaller than the polytope's symmetry: the A3
   octahedron and A3 truncated octahedron (their 3 plates are B3 mirrors) and the three B4 rows (their 8 plates are F4
   mirrors). Every such plate passes the exact reflection test. #108 names the three B4 rows; **it omits the two A3 rows**.
3. **F4 and H4: no second plate** (every plate carrying three or more ridges is a mirror of W). The 600-cell (H4 (0, 0, 0, 1))
   and the 120-cell (H4 (1, 0, 0, 0)) have exactly 60 plates, the 60 mirrors of H4.
4. The phrase "whose five such slices are the five DICTO 1:2 Truncated Octahedra" belongs to the 4D permutohedron only (its 5
   second plates each hold 24 corners and cross no edge, #105 Theorem 2). The runcinated 5-cell's 5 second plates each hold 12
   corners and cross no edge; their shape was not computed here.

Every count is exact; nothing here is floating point.

## Method (the plate method of #120)

`scripts/obs4.py`. Arithmetic in ℚ(√2) (B3, B4, F4) or ℚ(√5) (A3, A4, H3, H4) with Python fractions; signs exact.
- Coordinates in the basis of unit simple roots with the bilinear form B_ij = −cos(π/m_ij); reflections s_i v = v − 2B(α_i, v)α_i.
  Seed x with B(α_i, x) = λ_i; corners = orbit of x (generator permutations).
- Facets: every facet normal of an orbit polytope is the image of a fundamental weight (its normal fan is refined by the Coxeter
  fan: inside one chamber the maximising corner does not change; Humphreys, *Reflection Groups and Coxeter Groups*, 1990). So the facets are the images of the faces exposed by
  each ω_k whose affine dimension is d − 1 (exact rank).
- Ridges: intersections of two facets through the seed corner with affine dimension d − 2, and their images; each ridge checked
  to lie in exactly two facets.
- Plate of each ridge by #120 Theorem 2 (the pencil lemma, a standard fact): normal h₂u₁ − h₁u₂ from its two facets
  u_i · y = h_i; checked to vanish on every corner of the ridge (all 81 polytopes: true).
- Mirror of W: the plate's normal is parallel to a root (the roots are the orbit of the simple roots). Mirror of the polytope:
  the reflection in the plate maps the corner set onto itself, tested corner by corner (#120's definition; #120 Theorem 7 is
  the same statement read from the facets).

## Controls

- Positive: corners and ridges equal the floating-point Atlas of 11 Nov (study 2026-11-11-orbit-polytopes, data/atlas_*.json)
  for all 81; the second-plate list equals that study's float list (README §Second Vacuus) in every row, including the two A3
  rows the paper omitted; the 4D permutohedron has 65 plates (#105; #120 Theorem 3; A402191); the truncated octahedron 15; the H3
  and H4 permutohedra 90 and 8520 (#120 §8, item 4); 600-cell and 120-cell 60 plates, all H4 mirrors; three W-mirror plates per
  polytope pass the reflection test.
- Negative: in every polytope one plate's normal, perturbed by 1/7 in one coordinate, fails the reflection test.
- Verdict script `scripts/verify_obs4.py` (all of the above; `FINAL ok`).

## Credits and sources

Wythoff's construction (Wythoff 1918; Coxeter, *Regular Polytopes*, 1973); Coxeter groups, roots and the Coxeter fan
(Coxeter 1934; Humphreys 1990); the pencil lemma and the mirror law as stated in #120 (Theorems 2 and 7); the quasi-regular
great polygons (cuboctahedron, icosidodecahedron; classical). The second Vacuus as a notion and the scan are DICTO's (#108;
study 2026-11-11-orbit-polytopes). Concordance cross-check (`crosscheck.py "second vacuus" "observation 4" "runcinated"`): the same objects appear in #87 (the
cuboctahedron's 4 hexagon discs), #105 (the heart of the 4D permutohedron; it repeats the 4D half of Observation 4), #107
(the Queens' Vacuus = 60 mirrors), #110 and the Queens book (the runcinated 5-cell's "five plates of 14 faces are the off-mirror
slices found by #108"), #120 (the plate method), Collected Works #44 and the Platonic and Permutohedron Paradigm books (which
quote Observation 4). One link was checked exactly here: the Permutohedron Paradigm book says the runcinated 5-cell "shares
these five" plates with the 4D permutohedron; **true**: in one frame the 5 second plates of A4 (1, 0, 0, 1) and of A4
(1, 1, 1, 1) are the same 5 hyperplanes (exact comparison of the plate normals). Where #105, #110 and the books restate
Observation 4, their wording should be checked against the Proposition below at their next versions (not checked line by
line here).

## Proposal for #108 Version 2 (not written into the paper)

Replace Observation 4 by: "**Proposition 4 (the second Vacuus; exact).** Among the 21 polyhedra and 60 four-dimensional
polytopes of the seven chains, a plate that is not a mirror of the polytope carries at most two ridges, except in four: the
cuboctahedron (4 plates of 6 edges) and the icosidodecahedron (6 plates of 10 edges), the quasi-regular great polygons, and
the runcinated 5-cell (5 plates of 14 two-faces) and the 4D permutohedron (5 plates of 6 two-faces; these are the five DICTO
1:2 Truncated Octahedra at the heart of #105). Measured against the generating group instead, five more polytopes show such
plates, all mirrors of a larger symmetry: the octahedron and the truncated octahedron as A3 polytopes (B3 mirrors) and the
24-cell, rectified 24-cell and truncated 24-cell as B4 polytopes (F4 mirrors). F4 and H4 have none: the Queens' Vacuus is
exactly their 60 mirrors. Exact computation in ℚ(√2) and ℚ(√5) with the pencil lemma (#120, Theorem 2)." And in §7 (Checks):
Observation 4 is now exact (study 2026-12-04-gap-L40).

## Files

- `scripts/obs4.py` (the exact scan), `scripts/verify_obs4.py` (verdict), `scripts/run_all.sh` (the job).
- `data/obs4.json` (all 81 rows: corners, facets, ridges, plates, plate histogram, second plates, mirror tests, slices),
  `data/observation4.md` (the table above), `data/float-atlas/` (the 11 Nov float Atlas, for the comparison).
- `logs/gapL40.log`.
