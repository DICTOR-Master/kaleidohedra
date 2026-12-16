"""DICTO 16 Dec 2026, EKP cubes into heptahedra, step 2: build the TURNED solids. Each Platonic solid of the EKP cell is halved by the
plane through the cube's centre perpendicular to a body diagonal (the hexagon of the two half-cube heptahedra); the lower half is turned
60 degrees about the diagonal (the h join) and joined to the upper half. Report for each: convex or not (hull volume = volume of the
union), faces by number of sides, corners, edges, whether all faces are regular, and the name when it is a known solid. Float, survey.
With Claude (Anthropic)."""
import itertools, numpy as np
from collections import Counter
from scipy.spatial import ConvexHull, HalfspaceIntersection
exec(open('ekp_halves.py').read().split('n = np.array')[0])
n = np.array([1, 1, 1]) / 3 ** .5
def half(V, sgn):
    H = np.r_[ConvexHull(V).equations, [np.r_[-sgn * n, 0]]]
    return HalfspaceIntersection(H, sgn * n * 1e-3).intersections
def rot(P, t):
    K = np.array([[0, -n[2], n[1]], [n[2], 0, -n[0]], [-n[1], n[0], 0]]); R = np.eye(3) + np.sin(t) * K + (1 - np.cos(t)) * K @ K
    return P @ R.T
def describe(P):
    P = np.unique(P.round(7), axis=0); h = ConvexHull(P); F = {}
    for sm, eq in zip(h.simplices, h.equations): F.setdefault(tuple(np.round(eq, 5)), set()).update(sm)
    faces = list(F.values()); fs = Counter(len(f) for f in faces)
    reg = True
    for f in faces:
        Q = P[sorted(f)]; c = Q.mean(0); r = np.linalg.norm(Q - c, axis=1)
        if r.max() - r.min() > 1e-5: reg = False
    E = {frozenset(e) for f in faces for e in itertools.combinations(f, 2) if sum(1 for g in faces if set(e) <= g) == 2}
    el = sorted({round(float(np.linalg.norm(P[a] - P[b])), 4) for a, b in map(tuple, E)})
    return h, fs, len(set(h.vertices)), len(E), reg, el
for name, V in S.items():
    V = np.array(V, float); up = half(V, 1); lo = half(V, -1)
    for label, t in (('rebuilt (c join)', 0.0), ('turned 60 degrees (h join)', np.pi / 3)):
        U = np.r_[up, rot(lo, t)]
        h, fs, nv, ne, reg, el = describe(U)
        vol = ConvexHull(up).volume + ConvexHull(lo).volume
        conv = abs(h.volume - vol) < 1e-6
        print(f'{name:13s} {label:28s}: {"convex" if conv else "NOT convex (hull larger)"}; faces {dict(sorted(fs.items()))} ({sum(fs.values())}), corners {nv}, edges {ne}; all faces regular {reg}; edge lengths {el}')
print('survey report (no claim)')
