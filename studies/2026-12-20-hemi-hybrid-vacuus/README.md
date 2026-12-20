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
