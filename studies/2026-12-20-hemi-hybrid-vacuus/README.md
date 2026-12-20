# Hybrid-Vacuus lines on the quasiregular hulls; the hemipolyhedra as their t = 0 members (20 Dec 2026)

Question (DICTO 20 Dec, after the tetrahemihexahedron render: "hybrid vacuus?", then "now having two members could we reverse
engineer further members"): which hulls and face kinds give a Hybrid-Vacuus whose t = 0 member (each dug face replaced by the cone
from the centre) closes into whole central polygons, as the tetrahedron-hemihexahedron does?

Rule found by reasoning, checked here exactly: the walls at t = 0 are the triangles (O, a, b) over the edges of the dug faces; they
form whole central polygons exactly when (i) every edge borders one dug and one kept face, and (ii) the plane through O and any edge
meets the hull in one polygon whose sides are all hull edges (an equator). The convex quasiregular hulls have both.

scripts/hemi_lines.py (exact in Q(sqrt5), sympy; floats only to list the hull faces). FINAL ok.

| hull | dug | kept | central polygons | t = 0 member (classical name) | equal-edge stop |
|---|---|---|---|---|---|
| octahedron | 4 alternate triangles | the other 4 | 3 squares | tetrahemihexahedron (Badoureau 1881) | none (edge > circumradius) |
| cuboctahedron | 6 squares | 8 triangles | 4 hexagons | octahemioctahedron | t = 0 itself (circumradius = edge) |
| cuboctahedron | 8 triangles | 6 squares | 4 hexagons | cubohemioctahedron | t = 0 itself |
| icosidodecahedron | 12 pentagons | 20 triangles | 6 decagons | small icosihemidodecahedron | t = 1/φ: #62's 12-dented icosahedron |
| icosidodecahedron | 20 triangles | 12 pentagons | 6 decagons | small dodecahemidodecahedron | t = 1 + (√10 − 3√2)/2 ≈ 0.45982 |

Every row: all edges alternate (True), every central plane is a whole equator (True), every edge is a pit wall exactly once (True).
Pit apex at depth t: t·c_F (c_F the face centre; t = 1 flat, t = 0 the centre), the convention of the Vacuus-Solids.
Controls: #62's value t = 1/φ comes out exactly (pass); the truncated octahedron (not quasiregular) fails the equator test on 36 of
36 edges (must fail, does).

Credits: the uniform hemipolyhedra and their names: Badoureau 1881; Coxeter, Longuet-Higgins and Miller 1954. Hybrid-Vacuus is
DICTO's term (4 Dec 2026); the reading of the hemipolyhedra as t = 0 Hybrid-Vacuus members, and the line joining #62 to the small
icosihemidodecahedron, we have not seen stated (no search made yet).

Not checked yet: that the pits fit (meet only at shared corners) for every 0 < t < 1; the four hemipolyhedra on non-convex hulls
(star faces); that the five rows are all (the three convex quasiregular solids are classical).

## Lean (21 Dec 2026; job hemi-lean FINAL ok; sources in lean/, built on the compute host, Mathlib, toolchain v4.35.0-rc2)
Numbers exact in Z[sqrt d] (pairs of integers, `Q.val` into ℝ with add/mul/injectivity/sign lemmas); checks by `decide +kernel`.
47 theorems: no sorry, no native_decide, no axiom declaration; axioms at most propext, Classical.choice, Quot.sound.
- (A) Possibility, each of the five rows: `X_member` (faces valid: coplanar, supporting, convex cyclic order, every side once each way;
  alternation; every central plane through an edge holds exactly one polygon of hull edges; each edge a wall of exactly one dug face
  and a side of exactly one central polygon; face counts 4+3, 8+4, 6+4, 20+6, 12+6). `X_stopCert` + `stop_*`: the equal-edge
  stops exactly (none; t = 0; t = 0; t = 1/φ; t = 1 + (√10 − 3√2)/2), both nonzero stops in (0, 1).
- (B) Impossibility: `alternation_forces_even` (general); `uniformTable_even/odd`, `prism_degree`, `antiprism_degree` (arithmetic on
  the CITED vertex-configuration table); `rco_not_planes`, `rid_not_planes` (the small rhombicuboctahedron and rhombicosidodecahedron
  alternate, D/K proved, but fail the central-polygon test); `antiprism_no_equator`: every n ≥ 4, every height h > 0.
- Controls: truncated octahedron fails (in build); n = 3 antiprism (the octahedron) passes, so n ≥ 4 is needed (in build); five
  control files fail to compile as required (C1–C5).
Cited, not formalised: closed surface ⇒ all faces; the fan from O fills each central polygon; the identification with the named
hemipolyhedra; the uniform table (Coxeter, Longuet-Higgins, Miller 1954); the antiprism edge set; the expansion of |t c_F − v|².
Next (DICTO 20 Dec, 2b): prior-art search, then the Hybrid-Vacuus paper (1a).

## The c and h stars are Hybrid-Vacuus (21 Dec; DICTO: "we built some stars ... similar to cuboctahedra and rotated CO")
Study 2026-12-03-to-turn (renders: data/stars.json rotatable; study 2026-12-04-star-law renders/stars.png, left): the star at a
c atom has tips = the 12 neighbours / 3 (cuboctahedron) and dents = its Voronoi corners / 3. The 6 octahedron centres / 3 lie ON the
square faces (flat: squares whole); the 8 tetrahedron centres / 3 are pit apexes at t = 3/4 of the way out to the triangle centres
(sonar there: deepest echo 0.2041 = tetrahedron centre / 3, against 0.2722 for the triangle face at 1/3 scale; ratio 3/4).
So c star = (1/3) Hybrid-Vacuus (cuboctahedron, 3/4; triangles): on the same line as the cubohemioctahedron (t = 0).
h star = (1/3) Hybrid-Vacuus (triangular orthobicupola J27, 3/4; triangles): hull not uniform, and at J27's six equator corners two
triangles share an edge, so this line has no whole-wall t = 0 member. To confirm in the paper's exact check.
