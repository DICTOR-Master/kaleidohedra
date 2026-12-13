# Deltahedra on DICTO's dodecahedral node (13 Dec 2026)
DICTO: "my one remaining piece builds some deltahedra including icosahedron and tetrahedron ... that's the dodecahedral
sphere"; "I may have stressed some constructions... I know it can't do octahedra at least"; "twelve ports with a pentagonal
network". Node: 12 caps on the faces of a dodecahedron, ports along the 12 five-fold directions (63.43 / 116.57 / 180 deg
apart); one bottle length. A triangle needs 60 deg at a corner, so every deltahedron needs some bend.
scripts/deltahedra_bend.py: for each convex deltahedron (rigid, edges 1), at every corner the node turned to its best
position and every edge assigned to a port; least largest bend (bottle vs port). Numerical minimax (Kabsch on all
assignments, best 30 refined); not yet certified exact. data/deltahedra_bend.json.
| deltahedron | largest bend |
| tetrahedron | 2.11 |  triangular bipyramid | 3.55 |  pentagonal bipyramid | 5.15 |  icosahedron | 5.15 (= 63.43 - 58.28, exact) |
| octahedron | 13.28 |  gyroelongated square bipyramid | 13.28 |  triaugmented triangular prism | 14.70 |  snub disphenoid | 17.45 |
Pattern: every four-edged corner needs >= 13.28 deg; the four deltahedra with only 3- and 5-edged corners (tetrahedron,
triangular bipyramid, pentagonal bipyramid, icosahedron) build with at most 5.15 deg. Agrees with DICTO's builds.
Next: certify the four-edged corner bound exactly; non-convex deltahedra if he wants.
DICTO 13 Dec: "the octahedron can be made by the RD" (his octet RD node: the octahedron's 4-edged corners are 4 octet directions, 60/90 deg, exact, no bend). Next possibility: mixed nodes (RD at 4-edged corners, dodecahedral at 3- and 5-edged) for the other three deltahedra.
