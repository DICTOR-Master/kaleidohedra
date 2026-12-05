# The Penta-die with stars of rhombi (6 December 2026)

For DICTO, not for publication. Known: the Penta-die (DICTO's name; the first certified closing die of O ⊂ rTI, #35,
study 2026-12-04-gap-R14-L4) has 12 regular pentagons at distance 1 (edge L0 = 0.3254836599 on the representative
member) and 60 irregular pentagons, five round each regular one like the points of a star. New here: DICTO's question
whether the 60 irregular pentagons can be replaced by smaller rhombi forming the stars, at the same scale, golden if
possible. Answer: **no, and the reason does not depend on the scale.** No convex solid with rotational icosahedral
symmetry has 12 regular pentagons and all its other faces rhombi (or even parallelograms), at any size and any turn of
the pentagons (Theorem below). The nearest real relative at the Penta-die's scale needs squares on the pentagon edges and
triangles on the three-fold axes; it has 30 golden rhombi (figures). Computation, checking and drafting with Claude
(Anthropic).

> **Status box.** Steps 1 and 2 are exact (sympy, Q(√5)). Step 5 is a certified computation: a grid with a stated
> covering radius and margin, plus an exact computation in Q(√5) next to the one place where the margin goes to 0.
> Steps 3 and 4 are short proofs written here, not formalised. The near-miss solid is computed in double precision; its
> description (Minkowski sum, face kinds) is exact. No literature search was run for the theorem (see Sources). No paper
> changed.

## The question, in DICTO's words

"12 regular pentagons, stars fill all the irregular ones"; "fairness would not be an option but instead seeking a scale
equivalent". So: keep the Penta-die's 12 regular pentagons exactly (distance 1, edge L0, as placed), no fairness
condition, and fill the rest of the surface with rhombi arranged as five-pointed stars round each pentagon, as the 60
kites of the OG (DICTO's Ogdoecontahedron) form stars round its five-fold corners. Golden rhombi (diagonals in the ratio
φ) if possible.

## Theorem

Let T be a convex polyhedron whose symmetry group contains the 60 rotations of the icosahedron, with 12 regular pentagons
as faces (they then sit on the five-fold axes) and at least one other face. Then not all other faces of T are
parallelograms. In particular no such T has only rhombi, golden or not, besides its pentagons.

The proof splits by the turn of the pentagons. A strip of parallelograms leaving a pentagon edge (Step 0) must end on
another pentagon edge parallel to it. That is possible only in two turns of the pentagon: the Penta-die's own (Step 1)
and the turn by 36° (Steps 3 to 5). For any other turn the strip cannot end at all (Step 2).

### Step 0: strips

In a parallelogram, opposite edges are parallel and equal. Start at a pentagon edge e and cross into the face on its
other side. If that face is a parallelogram, cross it to its opposite edge (parallel to e, same length), and repeat. This
chain of faces is a *strip*. It can end only at a face that is not a parallelogram, which here is a pentagon, entered
through an edge parallel to e. (This is the zone of classical zonohedron theory, cut open at the pentagons.)

**Gauss image.** Each face of T gives a point on the unit sphere (its outer normal), and each edge an arc between the
points of its two faces, on the great circle perpendicular to the edge. Distinct edges have arcs that meet only at their
ends. Every face of the strip contains an edge parallel to e, so all its normals lie on the great circle perpendicular to
e. The arcs of the shared edges continue in one direction round that circle: the two edges of a parallelogram are on
opposite sides of it, so the path goes straight on. So the strip covers a continuous arc of that circle. The arc starts
at the pentagon's normal and runs in the direction the edge faces, and it ends at the normal of the pentagon where the
strip ends.

### Step 1: the Penta-die's pentagons (exact, `obstruction.py`)

Each edge of a Penta-die pentagon is parallel to a two-fold axis A and faces toward a three-fold axis. The mirror through
the pentagon's axis and the edge midpoint runs from the five-fold to the three-fold axis (the D–I arc of the gap-R14-L4
study, where the 60 irregular faces lie). The great circle perpendicular to A holds, going out from the pentagon's normal
in the direction its edge faces:

| angle from the pentagon | 0 | 37.38° | 58.28° | 79.19° | 116.57° |
|---|---|---|---|---|---|
| axis | 5-fold (start) | **3-fold** | 2-fold | 3-fold | 5-fold (first possible end) |

(cos² 37.38° = 1/3 + 2√5/15, exact.) So the strip's arc covers the three-fold direction t. Two cases:
- *t is the normal of a strip face.* The rotation by 120° about t maps T to itself, so it maps that face to itself. A
  parallelogram has no three-fold symmetry.
- *t lies inside the arc of a strip edge.* The rotation maps that edge to an edge whose arc also contains t. Distinct
  arcs do not share interior points, so the edge is mapped to itself. A segment mapped to itself by a rotation of order 3
  lies on the axis, and then its arc lies on the circle perpendicular to t, which does not contain t.

Both cases are impossible, so no strip can leave a Penta-die pentagon edge. The same argument rules out a pentagon meeting
another pentagon across an edge (that edge's arc also crosses t). Numeric control: all 60 pentagon edges of the Penta-die
data are parallel to a two-fold axis to 1e-12, and the first axis each one meets on its circle is a three-fold axis at
37.3774°.

In words: the strip of rhombi leaving each pentagon edge has to cross the three-fold axis that edge faces. Three such
strips arrive there from three pentagons, and no rhombus has three-fold symmetry. The three-fold figure shows this place:
three of the Penta-die's star points meet at a corner on the three-fold axis.

### Step 2: any other turn (exact)

A strip from an edge parallel to a direction a ends on a pentagon edge parallel to a. Its pentagon's axis is then
perpendicular to a, as is the first pentagon's, so a is perpendicular to two five-fold axes. Every such direction is a
two-fold axis (checked over all pairs). The five two-fold axes perpendicular to a five-fold axis are 36° apart, and a
pentagon's five edge directions are also 36° apart, so its edges are all parallel to two-fold axes in exactly two turns
mod 72°. These are the Penta-die's (edges facing the three-fold axes) and the turn by 36° (edges facing the two-fold axes,
as in the regular dodecahedron). In any other turn no strip can end at all.

### Step 3: the turned pentagons, belts removed

Now take the turned pentagons, edges facing the two-fold axes. Besides strips, the parallelograms can form *belts*:
closed rings whose shared edges are all one vector w. Each belt is a Minkowski summand. Write h for the support function
of T, and h_w(n) = max(0, n·w). The belt's faces and edges cover the whole great circle perpendicular to w, so h − h_w is
again linear on each vertex cone of T. Across the arc of an edge, the jump in its gradient is that edge's vector. On the
belt's arcs, subtracting h_w cancels the jump w; elsewhere it changes nothing. So h − h_w is convex: it is the support
function of a convex T', and T = T' + [0, w]. Removing every belt in turn leaves T0 with T = T0 + Z, where Z is the
zonotope of the belt vectors, a set the rotations permute.

T0 has only pentagons and strips. All its edges are parallel to two-fold axes (the pentagon edge directions), so all its
Gauss arcs lie on the 15 mirror circles. Its parallelogram faces would sit where two mirror circles cross, at a 2-, 3- or
5-fold point. A 3-fold point is impossible by Step 1's argument, and 5-fold points are taken by the pentagons. At a
2-fold point B, two of the four arcs would run along the mirror that reaches a three-fold axis after 20.9°, which is again
impossible. So T0 has no parallelograms. Its arcs join neighbouring pentagons through the two-fold points, and T0 is the
regular dodecahedron D with the pentagons' edge.

### Step 4: what the rhombus condition adds

Some strip crosses each belt: the belt splits the surface into two caps, each containing a pentagon (every open
hemisphere contains a five-fold direction), and the strips link all 12 pentagons. The face where they cross has sides
|e| and |w|, so for rhombi every belt vector has the pentagon edge as its length. The rhombus shapes are then fixed by
angles: a strip-by-belt rhombus is golden exactly when its two edge directions meet at 63.43° (the angle between
neighbouring five-fold axes), and strips alone (two-fold directions at 36°, 60°, 72° or 90°) never give golden rhombi.

### Step 5: every belt set makes a non-parallelogram face (certified, `certify.py`)

Take any belt vector w and a two-fold axis A. The orbit of w contains v and R_A v (R_A the half turn about A), and the
zonotope has a face perpendicular to v × R_A v = 2(v·A)(v × A), which lies on the circle perpendicular to A. D's two
edges parallel to A have their arcs on that circle, centred on the two-fold points ±B and 31.72° long on each side
(arctan 1/φ). If the face normal lands on such an arc, the face of T = D + Z there is an edge (or, at an end, a pentagon)
of D plus a face of Z. That is not a parallelogram: a hexagon or more, or a stretched pentagon. Reflections are not
assumed: the half turns are rotations.

The certificate shows that every belt direction lands at least one such normal on an arc:
- (a) Directions off the 15 mirror circles: a grid of 61,206 points with covering radius 0.81°. At every point some
  (rotation, axis) pair lands at least 1.62° inside an arc, which is the bound needed. The worst point is still 10.8°
  inside.
- (b) Directions on a mirror circle (one circle up to symmetry): a scan with 0.02° steps, leaving out the pairs that
  degenerate along the whole circle. Everything is covered except 0.042° on either side of the circle's two-fold point.
- (c) That last gap is done exactly. The landing condition is a quadratic form in (cos ε, sin ε) with coefficients in
  Q(√5). It vanishes at ε = 0, and exact pairs cover 0 < ε < 90° and −90° < ε < 0.
- The three axis directions are excluded exactly. A two-fold belt's circle passes through four pentagon normals, so it
  stretches them. Five-fold belts and three-fold belts both put a zonotope face on the two-fold point B, the middle of
  D's arc.

Controls (`minkowski.py`, all as predicted): D + RT has 30 hexagons, D + Z10 has 30 hexagons, and D + (a generic chiral
60-vector orbit) has 300 hexagons.

Steps 1 to 5 prove the Theorem. ∎

## What this says about the brief's natural layout

The layout 12 pentagons + 60 rhombi on mirror arcs + 30 rhombi on the two-fold axes counts correctly (F 102, E 210,
V 110: Euler 2). It is excluded by Step 1, and two of its premises need correcting:
- A quadrilateral with the two mirrors of a two-fold axis can be a rectangle (mirrors through edge midpoints), not only a
  rhombus.
- With mirrors, the face across a pentagon edge is mapped to itself by the mirror bisecting that edge, which swaps the
  edge's ends. A rhombus with such a mirror is a square. So with full symmetry no golden rhombus can touch a pentagon
  edge. A one-mirror rhombus has its mirror along a diagonal and meets the pentagon only at a corner.

Counting unknowns against conditions (h60, h30, the arc direction) is therefore moot: no layout of any size survives.

## The nearest real relative (`minkowski.py`, figures)

Allow, besides parallelograms, faces centred on the three-fold axes, keeping the Penta-die's turn. Steps 3 and 4 then
give T = ID + Z, with ID the icosidodecahedron whose edge is the pentagon edge. Its pentagons sit exactly as the
Penta-die's, with edges facing the three-fold axes. The distance-to-edge ratio of the pentagons is then
r_ID + S/2, where S = Σ|w·n5| over the belt axes:

| T0 | no belts | 6 five-fold (S = 1+√5) | 10 three-fold (S = 4.911) | 6 + 10 | any 30- or 60-axis orbit |
|---|---|---|---|---|---|
| D, r_D = 1.11352 | 1.11352 | 2.73155 | 3.56913 | 5.18717 | ≥ 7.99543 |
| ID, r_ID = √(1 + 2/√5) = 1.37638 | 1.37638 | **2.99442** | 3.83200 | 5.45003 | ≥ 8.25829 |

The bound for 30- and 60-axis orbits is 5 × 2.75276, where 2.75276 = √(4 + 8√5/5) is the inradius of the rhombic
triacontahedron made from the six unit five-fold segments.

The Penta-die's ratio is 1/L0 = 3.07235. It is in no cell of the table, so even with triangles allowed the Penta-die's
exact scale is not reached (under the assumption stated below). The nearest is **ID + RT** (the rhombic triacontahedron, all edges equal). Scaled to put its
pentagons at distance 1, its edge is 0.3339549 instead of 0.3254837 (2.6% longer). Its faces are 12 regular pentagons,
60 squares (on the pentagon edges; with mirrors these must be squares), 30 golden rhombi (the triacontahedron's own
faces, on the two-fold axes) and 20 equilateral triangles (on the three-fold axes). F 122, E 240, V 120; every corner
has 4 faces. It is not a star solid: the squares make a ring round each pentagon. It is shown here to make the obstruction
visible, not proposed as an answer. (ID + Z10 gives 60 hexagons and is no help.)

## Possible / impossible / open

- **Impossible (proved).** The Penta-die's pentagons with stars of rhombi, golden or not: impossible with rotational
  icosahedral symmetry, at any scale and any turn of the pentagons, and even with parallelograms in place of rhombi.
- **Impossible at the Penta-die's scale (argued, not fully proved).** The same even when faces on the three-fold axes are
  allowed. The argument carries Steps 3 and 4 over to ID and assumes that the faces on the three-fold axes have edges
  parallel to two-fold axes, as ID's triangles do. The nearest member, ID + RT, is 2.6% off in edge length and has squares, not
  golden rhombi, on the pentagon edges.
- **Possible.** ID + RT: 12 regular pentagons, 60 squares, 30 golden rhombi, 20 triangles (computed; exact description
  above).
- **Open (not studied).** Solids without the full rotation group (for example five-fold or three-fold symmetry only). Our
  argument needs the three-fold rotations (Step 1) and the two-fold half turns (Step 5).

## Leads

1. A star of golden rhombi needs a belt direction at 63.43° to a pentagon edge direction, and only chiral (rotation-only)
   solids allow a rhombus on a pentagon edge. The theorem closes this route for an all-rhombus surface. With triangles
   at the three-fold axes, ID + Z for a chiral orbit would be the place to look, but only at a far smaller pentagon size
   (ratio ≥ 8.26, against the Penta-die's 3.07). Whether its faces are all parallelograms was not checked.
2. The OG analogy works at a vertex, not at a pentagon: five kites (or rhombi) can meet at a five-fold corner, as in the
   rhombic triacontahedron and hexecontahedron. Replacing the corner by a regular pentagon is what the theorem rules out
   for rhombi.

## Files

- `scripts/obstruction.py`: Steps 1 and 2 exact, the size table, and the numeric check on the Penta-die data. Output
  `data/obstruction.json` and `data/obstruction.log`. FINAL ok.
- `scripts/minkowski.py`: ID + RT, ID + Z10 and the controls D + RT, D + Z10, D + Z60. Output `data/minkowski.json` (the
  near-miss solid, scaled to pentagon distance 1, with faces by kind) and `data/minkowski.log`. FINAL ok.
- `scripts/certify.py`: Step 5 certificate. Output `data/certify.log`. FINAL ok.
- `scripts/render_stars.py`: figures `figures/penta-die-stars-{fivefold,threefold,general}.png`. Both solids are at the
  same scale, slate for the regular pentagons, sand for the Penta-die's irregular pentagons and the squares, deeper sand
  for the golden rhombi, light grey for the triangles. Renderer from the study 2026-12-04-torus-sat-batch
  (render_cleo.py).

Run from `data/` (scripts take the Penta-die JSON of the study 2026-12-05-penta-die-heptahedra as argument where needed).

## Credits

- Penta-die, OG (Ogdoecontahedron): DICTO.
- Rhombic triacontahedron: J. Kepler (*Strena seu de nive sexangula*, 1611; *Harmonices Mundi*, 1619).
- Rhombic hexecontahedron: H. Unkelbach (1940).
- Icosidodecahedron and regular dodecahedron: classical (Archimedes; Euclid).
- Zones, zonohedra and the Gauss image of a polytope: classical (Fedorov; see Coxeter, *Regular Polytopes*, §2.8;
  Grünbaum, *Convex Polytopes*).
- Adding zones to a polyhedron by Minkowski sum ("zonish polyhedra"): G. W. Hart. ID + RT is an instance of his
  construction. Whether it appears in his lists was not checked.

## Sources checked

None online. The classical solids and methods are credited from standard knowledge. Not searched: whether the Theorem
(no icosahedral solid with regular pentagons and parallelograms only) is in the literature. It would be the first thing to
check before any public use.
