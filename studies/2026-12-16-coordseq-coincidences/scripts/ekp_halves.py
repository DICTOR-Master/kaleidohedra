"""DICTO 16 Dec 2026: "if we make cubes of the EKP into heptahedra, can they carry or rebuild the platonic solids in possible
constructions?" The cube cut through its centre perpendicular to a body diagonal gives two half-cube heptahedra (#136 pieces). The
Platonic solids placed in the cube as in the EKP cell (cube; tetrahedron on alternate corners; octahedron on face centres; Euclid's
dodecahedron on the 8 corners + roof ridges; icosahedron in the pyritohedral position) all have the body diagonal as a 3-fold axis, so
the cut halves each of them into two congruent halves (point reflection), one in each heptahedron. Joined back by point reflection
(c join) every solid is rebuilt. Joined turned 60 degrees (the eclipsed h join of the stackings): is the solid's central section
(in the hexagon plane) unchanged by the 60 degree turn, so that the halves still meet face to face? Float, survey. With Claude (Anthropic)."""
import numpy as np, itertools
from scipy.spatial import ConvexHull, HalfspaceIntersection
phi = (1 + 5 ** .5) / 2
cyc = lambda pts: [p for v in pts for p in (v, (v[1], v[2], v[0]), (v[2], v[0], v[1]))]
S = {'cube': list(itertools.product((1, -1), repeat=3)),
     'tetrahedron': [(1, 1, 1), (1, -1, -1), (-1, 1, -1), (-1, -1, 1)],
     'octahedron': [tuple(s * (i == j) for j in range(3)) for i in range(3) for s in (1, -1)],
     'dodecahedron': list(itertools.product((1, -1), repeat=3)) + cyc([(0, a / phi, b * phi) for a in (1, -1) for b in (1, -1)]),
     'icosahedron': cyc([(0, a / phi, b) for a in (1, -1) for b in (1, -1)])}   # edge 2/phi, vertices on the cube's faces, pyritohedral
n = np.array([1, 1, 1]) / 3 ** .5
e1 = np.array([1, -1, 0]) / 2 ** .5; e2 = np.cross(n, e1)
def section(V):
    V = np.array(V, float); H = ConvexHull(V).equations
    pts = []
    for a, b in itertools.combinations(range(len(V)), 2):    # edges crossing the plane: all pairs, then hull in 2D
        da, db = V[a] @ n, V[b] @ n
        if da * db < 0: pts.append(V[a] + (V[b] - V[a]) * da / (da - db))
        elif abs(da) < 1e-12: pts.append(V[a])
    P = np.array([[p @ e1, p @ e2] for p in pts]); h = ConvexHull(P); Q = P[h.vertices]
    return Q
R60 = np.array([[np.cos(np.pi / 3), -np.sin(np.pi / 3)], [np.sin(np.pi / 3), np.cos(np.pi / 3)]])
for name, V in S.items():
    Q = section(V); Qr = Q @ R60.T
    inv = all(np.min(np.linalg.norm(Q - q, axis=1)) < 1e-9 for q in Qr)
    print(f'{name:13s} central section: {len(Q)}-gon, side lengths {sorted(set(np.round(np.linalg.norm(Q - np.roll(Q, 1, 0), axis=1), 4)))}; unchanged by the 60 degree turn: {inv}')
