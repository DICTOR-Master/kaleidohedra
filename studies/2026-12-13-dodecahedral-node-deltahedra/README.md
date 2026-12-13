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
DICTO 13 Dec: "the dodecahedron can be made by the cuboctahedron" (cuboctahedral node, 14 ports): each dodecahedron corner on 3 mutually tetrahedral diagonal ports (109.47 vs 108 deg); bend per bottle arccos(1/3) - arccos(sqrt((1+2cos108)/3)) = 70.53 - 69.09 = 1.43 deg (symmetric fit; exact formula, numerical check to add). No zero-bend version: a pentagon (flat or skew) cannot have all angles 109.47 (sum 547 > 540).
DICTO 13 Dec: "I wonder if any network is possible with the 5.2 degrees of bend?" YES: pyrochlore (corner-sharing tetrahedra) at 2.11 deg: node star = two triangles inverse through the node; the 12 ports are centrally symmetric, so the rotation fitting one triple (2.11) fits the inverse triple with antipodal ports; 6 of 12 ports used. Candidate at 5.15: icosahedra sharing corners (inverse through the shared corner; rings of 5 round opposite ports; 10 of 12 ports), periodic on three adjacent corner directions: overlap check next.
Corner-sharing icosahedra network CHECKED (scripts/ico_network.py, 13 Dec): lattice Z(2a)+Z(2b)+Z(2c) (a,b,c corners of one face), 48 lattice neighbours within 4R tested by separating axes: 0 overlapping, 6 touching (the 6 shared corners). So a 3D network: every icosahedron shares 6 corners, bend 5.15 deg, shared nodes use 10 of 12 ports. (Floating-point SAT with 1e-9 tolerance; exact certification to add.)
DICTO 13 Dec: "the nodes do not flex atm, the bottles do" -> every 'bend' here = the flex each bottle takes at each end (straight line node to node vs port). His design idea: stronger nodes with a little flexibility; flex ladder (dodecahedral node): 2.1 tetra/pyrochlore, 3.6 tri bipyramid, 5.2 icosahedron/pent bipyramid/icosahedra network, 13.3 octahedron family, 17.5 all eight. Asked him how much his bottles take.
