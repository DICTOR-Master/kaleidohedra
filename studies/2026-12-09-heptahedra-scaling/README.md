# Heptahedra as a scaling medium (DICTO 9 Dec 2026: "is the heptahedra potentially a useful tool as a scaling medium for non uniform shapes" → "yes queue it after the sphere")

With Claude (Anthropic). All computation and rendering on the compute host.

**Known, new, question.** Known: #126 Theorem 7 (shells and windows; cone part machine-checked in Lean) and #130 Proposition 3 (the
shell build over every cone of a convex cell fills space) hold for *any* convex solid coned from an interior point O; #126 checked them
on the Platonic, Catalan and Archimedean solids. New here: the same build on an irregular solid with no symmetry, read as a scaling
medium: what scale factors it gives, how close its outline stays to the scaled solid, how many kinds it costs, and how it behaves under
a linear map. Question: can the heptahedra act as a discrete, gap-free scaling medium for an irregular shape?

## Set-up

- **Rock:** the convex hull of 18 random integer points in the ellipsoid with semi-axes 11, 8, 6 (numpy `default_rng(20261209)`; one point lies
  inside a face and is not a corner): 14 corners, 24 triangles, volume 1247/3, volume centroid O = (−77/1247, 20209/9976, −1919/4988).
  Inradius from O 2.105, farthest corner 10.121 (a flat, elongated rock).
- **Cut:** every face split at the mean of its corners (as #130), so 72 cones (O, A, B, C), A the face point; each cone cut as in #126 (corner O kept).
- **Shell rule** (#126 Thm 7): in a cone, with steps a_k = (2/3)(X_k − O), the pieces are H(T) + n₁a₁ + n₂a₂ + n₃a₃ (shell d: n₁ + n₂ + n₃ = d);
  window pieces H′(T) (the point reflection of H(T) in the centre of its box) at n₁ + n₂ + n₃ ≤ d − 1.
- **Controls** (where #126 has the answers): the regular tetrahedron (faces not split: #126's T piece, 4 cones) and the cube (face centres: 24 cones).
- **Gauge:** g(x) = max over faces of the solid of n·(x − O)/h, so g = λ on the boundary of λS (S scaled by λ about O). In a cone,
  g = (2/3)(s₁ + s₂ + s₃) for x = O + Σ sₖaₖ.

## What scaling means here (derived from Theorem 7, then checked)

In each cone the outer face of T is the plane Σs = 3/2, and Σs = c is the outer face of the solid scaled by 2c/3. **All cones use the same O,
so the level sets are the whole solid scaled about O, however irregular it is**: shape is kept exactly; only size changes.

- The build of depth d lies inside **λ_d S with λ_d = (2d + 3)/3 = 1 + 2d/3**, and touches every face of it (the hexagons of shell d lie on
  Σs = d + 3/2). Steps of 2/3 per shell: λ = 1, 5/3, 7/3, 3, …
- With the windows filled, the build contains 2(d + 1)/3 · S and lies in (2d + 4)/3 · S (#126 Thm 7(c)): λ_d ± 1/3.
- **Only these factors.** The only piece faces parallel to an outer face are the hexagons (Σt = 3/2 in a box), which lie on Σs ∈ ℤ + 1/2. So
  a flat outer face of any union of whole pieces placed by the shell rule is at gauge (2m + 3)/3: the factors 1, 5/3, 7/3, 3, … and no
  others. Continuous scaling is impossible in this medium (exact scope: whole pieces at shell-rule positions).

## Results (logs/scaling.log, logs/scaling_results.json; FINAL ok)

**(a) Gaps and overlaps, representative sectors, depth 3 with the windows (exact).** Separating-axis test in integers on every pair of
pieces whose boxes meet; 300 random rational points per cone (s = k/997, never on a box wall) of gauge ≤ 2(d + 1)/3 = 8/3, counted in every
piece of the sector.

| sector | cones | pieces | pairs tested | overlapping | points | in exactly one piece |
|---|---|---|---|---|---|---|
| vertex (0, 7, 0), degree 7 (all its cones) | 14 | 420 | 6387 | 0 | 4200 | 4200 |
| face 5 (the face farthest from that vertex) | 3 | 90 | 1500 | 0 | 900 | 900 |
| longest edge (−7, −3, −2)–(7, −2, −3), both faces | 6 | 180 | 4047 | 0 | 1800 | 1800 |

Negative controls: steps 1/2 instead of 2/3 (depth 1, vertex sector): 84 overlapping pairs; points up to Σs = d + 2 (depth 2): 927 of 2800 in no piece.
Controls: tetrahedron 90 pieces / 948 pairs, cube 180 / 1296, both 0 overlaps, every point in one piece.

**(b) Kinds per shell (exact Gram test; hand by the transposition test; second invariant: the 45 squared distances among the 10 corners).**

| | shell 0 | shell 1 | shell 2 | shell 3 | windows | build + windows, up to direct congruence |
|---|---|---|---|---|---|---|
| rock: pieces | 72 | 216 | 432 | 720 | 72, 216, 432 (shells 1–3) | |
| rock: kinds | 72 (all handed) | 72 | 72 | 72 | 72 | **144** |
| tetrahedron | 1 (mirror plane) | 1 | 1 | 1 | 1 | 1 |
| cube | 1 (mirror plane) | 1 | 1 | 1 | 1 | 1 |

Every shell is a set of translates of the body's pieces, so **shells add no kinds**; the window pieces are the point reflections, the same
kinds with mirror images together, the other hand when the piece is handed (all 72 rock pieces are). An irregular shape costs one kind per
cone triangle (72 here, 144 counting hands). The squared-distance invariant gives the same classes. (Wording point for #126 Thm 7(d):
for a solid that is not centrally symmetric, H′(T) is H(T) *point-reflected*; it is a turned copy only when H(T) is achiral, as for the regular
tetrahedron's piece.)

**(c) The outline.** Gauges exact; hull of the build exact (qhull facets verified in integers against every build corner); Hausdorff distance float.

| depth d | λ_d | build max gauge | windows gauge | hull of build (exact) | λ_d³ vol S − hull | Hausdorff(hull, λ_d S) | ÷ λ_d r_in | ÷ λ_d R | build / hull | filled / own hull |
|---|---|---|---|---|---|---|---|---|---|---|
| 0 | 1 | 1 | — | 199075/486 | 2939/486 | 0.9155 | 0.435 | 0.090 | 0.902 | 0.902 |
| 1 | 5/3 | 5/3 | 1 … 2 | 932311/486 | 2939/486 | 0.9155 | 0.261 | 0.054 | 0.770 | 0.646 |
| 2 | 7/3 | 7/3 | 1 … 8/3 | 2563387/486 | 2939/486 | 0.9155 | 0.187 | 0.039 | 0.701 | 0.701 |
| 3 | 3 | 3 | 1 … 10/3 | 5451439/486 | 2939/486 | 0.9155 | 0.145 | 0.030 | 0.659 | 0.746 |

(Hausdorff: between the facet-plane lower bound 0.91534 and the least-squares value 0.91583, at every depth.)

- **Flat outside = λ_d S less vertex tips that never grow.** The hull of the build is the scaled rock with a tip cut at each corner; the tips
  are the same at every depth (missing volume exactly 2939/486 = 1.455% of vol S at d = 0, 1, 2, 3), so the absolute error is constant
  (0.9155) and the relative error falls as 1/λ_d (0.435 → 0.145 of the inradius by depth 3; 0.090 → 0.030 of the circumradius).
- **The flat exterior is filled exactly by:** the H pieces of every shell, the windows of levels ≤ d − 2, the windows of level d − 1 less a
  1/27 tip (−T/3) that stands out, the T/3 corners of the level d + 1 boxes (shallow pits, 1/3 in gauge, over every face), less the vertex tips
  (per cone: (d−1)d(d+1)/6 · 16/9 + d(d+1)/2 · (16/9 − 1/27) + (d+1)(d+2)/2 · 8/9 + (d+2)(d+3)/2 · 1/27 = λ_d³, exact for d = 0..3).
  At each vertex the pit piece is the body's pit piece translated by (2d/3)(X − O): the pit fill of the heptahedral sphere study
  (2026-12-09-heptahedral-sphere, fill H) carried to every depth, plus face pits and cut windows. These fillers are not heptahedra.
- **Without the windows the build is porous to the body.** The window pieces join through small triangles: a path from inside the window
  of box 0 (just above the body's hexagon, gauge 1) out past λ₃S crosses no build piece (exact segment test, all three solids). So the
  unfilled build's outer boundary reaches down to the original surface (window gauge 1 … (2d + 4)/3); with the windows filled the build is
  solid inside, but the window tips stand out by up to 1/3 in gauge.
- Controls against #126: filled builds at three shells fill their own hulls 0.8411 (T; #126 84.1%) and 0.7736 (C; #126 77.4%); unfilled
  builds after 1, 2, 3 shells: T 0.787, 0.706, 0.661; C 0.776, 0.702, 0.660 (#126: about 78%, 70%, 66%). The rock gives 0.770, 0.701, 0.659.

**(d) Linear maps (exact).** Shear (x + y/2 + z/3, y, z) and stretch (5x/2, y, 3z/5). For all three solids: the centroid maps to the centroid,
and the build of depth 3 with its windows of L(S) equals L(build of S) piece for piece (rock: 2160 pieces). Affine kinds are kept (each piece
goes to its image). Congruence kinds:

| | before | shear | stretch |
|---|---|---|---|
| rock | 72 (144 with hands) | 72 (144) | 72 (144) |
| cube | 1, mirror plane | 12, all handed (24 with hands) | 6, all with a mirror plane |
| tetrahedron | 1, mirror plane | 4, all handed (8 with windows) | 1, handed (2 with windows) |

So a non-uniform (anisotropic) scaling of a shape is not done by the same pieces: it is done by the mapped pieces, and a symmetric shape
then needs more kinds (the cube's one kind becomes 12).

## Outcome

**Where heptahedra work as a scaling medium (exact).** For any convex shape and interior O, irregular or not: every shell is made of
translates of the body's own pieces (no new kinds after the body), the build is free of overlaps and, with its windows filled, of gaps
(checked exactly on three sectors of the rock to depth 3; proved in #126 Thm 7 / #130 Prop. 3); it is the shape scaled by **1 + 2d/3**
about O exactly up to a boundary layer of fixed size: the hull is the scaled shape less vertex tips that never grow (rock: 2939/486 of volume,
Hausdorff 0.9155 at every depth), so the relative error falls as 3/(2d + 3). The whole construction commutes with every linear map.

**Where they do not.** (1) Only the factors 1, 5/3, 7/3, 3, … (steps of 2/3, about O only): no continuous scaling with whole pieces.
(2) Kinds: an irregular shape costs one kind per cone triangle (rock: 72, 144 with the handed window pieces); the medium is cheap only for
symmetric shapes. (3) Non-uniform scaling needs the mapped pieces, with more kinds for symmetric shapes (cube 1 → 12 under a shear).
(4) The outside is not flat: the unfilled build is pitted and porous down to the body; the filled build has window tips standing out and
pits 1/3 deep in gauge; a flat outside needs non-heptahedral fillers (face pits T/3, cut windows, vertex pit pieces), and the vertex tips
are never filled.

## Files

Run order (compute host): `python3 scaling.py` (37 s; DMAX=1 for a pilot), `python3 figs.py`, `PLAYWRIGHT_DIR=… ./shots.sh rock affine`,
`python3 compose.py`. Each ends with a conditional FINAL ok. Cards (renders/cards/): scaling-rock.png (the rock, its 72 heptahedra, depths
1–3 see-through with the scaled outline as lines; depths at one scale), scaling-affine.png (depth 3 of the rock, its shear and its stretch
at one scale; one vertex sector at depth 3 with the windows filled). Colours label shells and window pieces (neutral palette, not app
colours). Not committed (regenerated by the scripts): renders/data, renders/html, renders/shots. No app changes.
