# DICTO's dodecahedral node (12 caps on the faces of a dodecahedron: ports along the 12 five-fold directions), one bottle
# length. For each of the 8 convex deltahedra (edges all equal; rigid, so the shape is fixed): at every corner, turn the
# node to its best position and assign each edge to a port; the bend = angle between a bottle and its port. Reports the
# smallest possible largest bend per deltahedron (minimax over rotation and assignment). DICTO 13 Dec. With Claude (Anthropic).
import itertools, json, numpy as np
from scipy.spatial import ConvexHull
from scipy.optimize import minimize, least_squares
from scipy.spatial.transform import Rotation as Rot
g = (1 + 5 ** .5) / 2
P = np.array([v for a in (1, -1) for b in (g, -g) for v in ((0, a, b), (a, b, 0), (b, 0, a))], float)
P /= np.linalg.norm(P, axis=1)[:, None]; assert len(P) == 12
def hull_edges(X):
    h = ConvexHull(X); E = set()
    for s in h.simplices:
        for i, j in itertools.combinations(sorted(s), 2): E.add((i, j))
    E = {e for e in E if abs(np.linalg.norm(X[e[0]] - X[e[1]]) - 1) < 1e-6}
    return sorted(E)
def solids():
    S = {}
    t = np.array([(1, 1, 1), (1, -1, -1), (-1, 1, -1), (-1, -1, 1)], float) / 8 ** .5; S['tetrahedron'] = t
    S['triangular bipyramid'] = np.vstack([t, [2 * t[1:].mean(0) - t[0]]])
    S['octahedron'] = np.array([v for i in range(3) for s in (1, -1) for v in [np.eye(3)[i] * s / 2 ** .5]])
    R5 = 1 / (2 * np.sin(np.pi / 5)); h5 = (1 - R5 ** 2) ** .5
    S['pentagonal bipyramid'] = np.array([(R5 * np.cos(2 * np.pi * k / 5), R5 * np.sin(2 * np.pi * k / 5), 0) for k in range(5)] + [(0, 0, h5), (0, 0, -h5)])
    tri = [(np.cos(2 * np.pi * k / 3) / 3 ** .5, np.sin(2 * np.pi * k / 3) / 3 ** .5) for k in range(3)]
    pr = [(x, y, z) for z in (.5, -.5) for x, y in tri]
    ap = [tuple(np.array([x, y, 0]) / np.hypot(x, y) * (np.hypot(x, y) * np.cos(np.pi / 3) * 0 + 1 / (2 * 3 ** .5) + .5 ** .5)) for x, y in [(-a, -b) for a, b in tri]]
    S['triaugmented triangular prism'] = np.array(pr + ap)
    r = .5 ** .5; h = (.5 ** .5) ** .5
    sa = [(r * np.cos(np.pi / 2 * k), r * np.sin(np.pi / 2 * k), h / 2) for k in range(4)] + [(r * np.cos(np.pi / 2 * k + np.pi / 4), r * np.sin(np.pi / 2 * k + np.pi / 4), -h / 2) for k in range(4)]
    S['gyroelongated square bipyramid'] = np.array(sa + [(0, 0, h / 2 + r), (0, 0, -h / 2 - r)])
    S['icosahedron'] = P * (1 / np.linalg.norm(P[0] - P[1])) if abs(np.dot(P[0], P[1]) - 5 ** -.5) < 1e-9 else None
    rng = np.random.default_rng(1)
    for _ in range(4000):                                   # snub disphenoid: solve edges = 1 on hull combinatorics
        X = rng.normal(size=(8, 3)); h_ = ConvexHull(X)
        E = sorted({tuple(sorted(e)) for s in h_.simplices for e in itertools.combinations(s, 2)})
        if sorted(np.bincount(np.array(E).ravel())) != [4, 4, 4, 4, 5, 5, 5, 5]: continue
        f = lambda x: [np.linalg.norm(x.reshape(8, 3)[i] - x.reshape(8, 3)[j]) - 1 for i, j in E]
        sol = least_squares(f, X.ravel(), xtol=1e-15, ftol=1e-15, gtol=1e-15)
        Y = sol.x.reshape(8, 3)
        if max(abs(np.array(f(sol.x)))) < 1e-11 and len(hull_edges(Y)) == 18: S['snub disphenoid'] = Y; break
    return S
def corner_bend(dirs):
    best = (9, None)
    k = len(dirs)
    for perm in itertools.permutations(range(12), k):
        if perm[0] != 0: break
        A, B = dirs, P[list(perm)]
        H = A.T @ B; U, _, Vt = np.linalg.svd(H); d = np.sign(np.linalg.det(Vt.T @ U.T))
        Rm = Vt.T @ np.diag([1, 1, d]) @ U.T
        m = np.degrees(np.arccos(np.clip(np.sum((A @ Rm.T) * B, 1), -1, 1))).max()
        cand.append((m, perm))
    return best
out = {}
for name, X in solids().items():
    X = X - X.mean(0); E = hull_edges(X)
    deg = np.bincount(np.array(E).ravel()); assert len(E) == 3 * len(X) - 6, (name, len(E))
    worst = 0; per = []
    for v in range(len(X)):
        nb = [j for e in E for j in e if v in e and j != v]
        dirs = np.array([(X[j] - X[v]) / np.linalg.norm(X[j] - X[v]) for j in nb])
        cand = []
        globals()['cand'] = cand; corner_bend(dirs)
        cand.sort(key=lambda c: c[0]); bv = 99
        for m0, perm in cand[:30]:
            B = P[list(perm)]
            def f(rv): return np.degrees(np.arccos(np.clip(np.sum((dirs @ Rot.from_rotvec(rv).as_matrix().T) * B, 1), -1, 1))).max()
            H = dirs.T @ B; U, _, Vt = np.linalg.svd(H); d = np.sign(np.linalg.det(Vt.T @ U.T)); Rm = Vt.T @ np.diag([1, 1, d]) @ U.T
            r0 = Rot.from_matrix(Rm).as_rotvec()
            res = minimize(f, r0, method='Nelder-Mead', options={'xatol': 1e-10, 'fatol': 1e-10, 'maxiter': 20000})
            bv = min(bv, res.fun, m0)
        per.append(round(float(bv), 2)); worst = max(worst, bv)
    out[name] = {'corners': len(X), 'edges': len(E), 'degrees': sorted(set(deg.tolist())), 'largest bend (deg)': round(float(worst), 2), 'bend per corner': per}
    print(f"{name:32s} corners {len(X):2d}  largest bend {worst:6.2f} deg   per corner {sorted(set(per))}", flush=True)
json.dump(out, open('deltahedra_bend.json', 'w'), indent=1)
ok = len(out) == 8 and abs(out['icosahedron']['largest bend (deg)'] - 5.15) < 0.01
print('FINAL ok' if ok else 'FINAL FAIL (not all eight built, or icosahedron control off)')
