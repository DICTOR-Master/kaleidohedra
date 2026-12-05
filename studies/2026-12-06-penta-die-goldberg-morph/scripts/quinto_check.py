#!/usr/bin/env python3
"""The Penta-die's map is the quinto-dodecahedron qD = t5oD (Hart's extended Conway notation; Wikipedia "Conway polyhedron
notation": qD = t5deD, the deltoidal hexecontahedron with its 12 degree-5 corners truncated), and GP(2,1) is wD = t5gD
(the pentagonal hexecontahedron with its degree-5 corners truncated). 6 Dec 2026. With Claude (Anthropic).
Check: build t5oD from the dodecahedron map (kites F, m_i-1, c_i, m_i on face centre F, edge midpoints m, corners c; the face
centre truncated into x_i on F-m_i), and test orientation-preserving map isomorphism with the Penta-die (map rebuilt as in
combinatorics.py). Counts v + 3e = 110, 6e = 180, f + 2e = 72 (quinto) against v + 4e = 140, 7e = 210, f + 2e = 72 (whirl).
Usage (from the study folder): scripts/quinto_check.py
"""
import sys, numpy as np
from scipy.spatial import HalfspaceIntersection
sys.path.insert(0, 'scripts')
from common import *
def polytope(N, H):
    hs = HalfspaceIntersection(np.hstack([N, -H[:, None]]), np.zeros(3)); V = []
    for p in hs.intersections:
        if not any(np.linalg.norm(p - q) < 1e-9 for q in V): V.append(p)
    V = np.array(V); F = []
    for i in range(len(N)):
        on = [v for v in range(len(V)) if abs(V[v] @ N[i] - H[i]) < 1e-9]
        c = V[on].mean(0); e1 = un(V[on[0]] - c); e2 = np.cross(N[i], e1)
        F.append([on[j] for j in np.argsort([np.arctan2((V[v] - c) @ e2, (V[v] - c) @ e1) for v in on])])
    return V, F
_, DF = polytope(PENT, np.ones(12))                       # the dodecahedron map
assert len(DF) == 12 and all(len(f) == 5 for f in DF)
Q = []
for i, f in enumerate(DF):
    n = len(f); m = lambda k: ('m', frozenset((f[k % n], f[(k + 1) % n]))); x = lambda k: ('x', i, k % n)
    Q.append([x(k) for k in range(n)])
    for k in range(n):
        Q.append([m(k - 1), ('c', f[k]), m(k), x(k), x(k - 1)])
ids = {}
QF = [[ids.setdefault(v, len(ids)) for v in f] for f in Q]
E = {frozenset((f[k], f[(k + 1) % len(f)])) for f in QF for k in range(len(f))}
print(f't5oD (quinto-dodecahedron) from the dodecahedron map: {len(QF)} faces, {len(ids)} corners, {len(E)} edges')
_, DIE = polytope(normals(THETA_DIE, 0), np.r_[np.ones(12), DEP * np.ones(60)])
iso = len(map_isos(QF, DIE, first_only=True)) > 0
ok = (len(QF), len(ids), len(E)) == (72, 110, 180) and iso
print('oriented map isomorphism t5oD = qD -> Penta-die:', iso)
print('FINAL ok' if ok else 'FINAL FAIL')
