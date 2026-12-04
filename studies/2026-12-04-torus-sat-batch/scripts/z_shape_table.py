# Exact-to-print description of plan B's shapes (5 Dec 2026, with Claude (Anthropic)): corners in integer TRDP coordinates and
# true coordinates (hcp distance 1), every edge with its length and squared length, every face with its corners, and every edge's
# dihedral angle; for comparison with Goldberg's tables. True metric: rational Gram G on TRDP coordinates.
import sys, os, json, itertools, numpy as np
from fractions import Fraction as Fr
from scipy.spatial import ConvexHull
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__))); import kinds
spec = kinds.trdp()
A = np.array([[1, 0.5, 0], [0, 3 ** 0.5 / 2, 0], [0, 0, (2 / 3) ** 0.5]]) @ np.diag([1 / 3, 1 / 3, 1 / 4])
Q = [[Fr(1), Fr(1, 2), Fr(0)], [Fr(1, 2), Fr(1), Fr(0)], [Fr(0), Fr(0), Fr(2, 3)]]; Dg = [Fr(1, 3), Fr(1, 3), Fr(1, 4)]
G = [[Dg[i] * Q[i][j] * Dg[j] for j in range(3)] for i in range(3)]
d2 = lambda u: sum(u[i] * G[i][j] * u[j] for i in range(3) for j in range(3))
Zi = next(np.array(T, float) for T, l in zip(spec['templates'], spec['labels']) if l == 'Z'); c0 = (Zi @ A.T).mean(0); Ai = np.linalg.inv(A)
NAMES = ['(a) octahedron, 2 pyramids base to base', '(b) oblique prism, 2 pyramids (plan A)', '(c) hexahedron, 2 pyramids side to side',
         '(d) 8-faced solid, 3 pyramids', '(e) truncated prism, 3 pyramids (plan A)']
for k, cl in enumerate(json.load(open(sys.argv[1]))['classes']):
    pcs = [np.rint((np.array(V) + c0) @ Ai.T).astype(np.int64) for V in cl['pieces']]
    X = np.unique(np.vstack(pcs), axis=0); T = X.astype(float) @ A.T; h = ConvexHull(T); C = sorted(set(h.vertices))
    X = X[C]; T = T[C]; h = ConvexHull(T); fs = {}
    for eq, s in zip(h.equations, h.simplices): fs.setdefault(tuple(np.round(eq, 7)), set()).update(s)
    F = []
    for key, idx in fs.items():
        idx = list(idx); n = np.array(key[:3]); c = T[idx].mean(0); u = T[idx[0]] - c; w = np.cross(n, u)
        idx.sort(key=lambda i: np.arctan2((T[i] - c) @ w, (T[i] - c) @ u)); F.append((n, idx))
    E = {}
    for fi, (n, idx) in enumerate(F):
        for j in range(len(idx)): E.setdefault(frozenset((idx[j - 1], idx[j])), []).append(fi)
    print(f"\n{NAMES[k]}: {len(C)} corners, {len(E)} edges, {len(F)} faces {sorted(len(i) for _, i in F)}; volume = {cl['n']} x pyramid; Euler {len(C) - len(E) + len(F)}")
    lab = 'ABCDEFGHIJ'
    for i in range(len(C)): print(f"  {lab[i]} = TRDP {X[i].tolist()}  true {np.round(T[i], 6).tolist()}")
    for e, (f1, f2) in sorted(E.items(), key=lambda kv: sorted(kv[0])):
        a, b = sorted(e); s2 = d2([int(X[b][i] - X[a][i]) for i in range(3)])
        dih = 180 - np.degrees(np.arccos(np.clip(F[f1][0] @ F[f2][0], -1, 1)))
        print(f"  edge {lab[a]}{lab[b]}: length^2 = {s2} (length {float(s2) ** 0.5:.6f}), dihedral {dih:.4f} deg")
    print('  faces:', [''.join(lab[i] for i in idx) for _, idx in F])
