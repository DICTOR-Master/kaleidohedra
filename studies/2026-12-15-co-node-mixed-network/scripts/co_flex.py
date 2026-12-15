# DICTO 15 Dec 2026: "the CO node can build all three" (regular dodecahedra, tetrahedra, RDs as cells of a mixed network).
# CO node: caps on the 14 faces of a cuboctahedron, ports along 6 axes and 8 body diagonals; one bottle length.
# For each solid (edges all equal): at every corner turn the node to its best position and assign each edge to a port; flex =
# angle between bottle and port. Reports the smallest possible largest flex (minimax over rotation and assignment; numerical,
# Kabsch on all assignments then minimax refinement). With Claude (Anthropic).
import itertools, json, numpy as np
from scipy.spatial import ConvexHull
from scipy.optimize import minimize
from scipy.spatial.transform import Rotation as Rot
g = (1 + 5 ** .5) / 2
PORTS = np.array([s * np.eye(3)[i] for i in range(3) for s in (1, -1)] + [np.array(v) / 3 ** .5 for v in itertools.product((1, -1), repeat=3)])
def edges(X):
    h = ConvexHull(X); E = {tuple(sorted(e)) for s in h.simplices for e in itertools.combinations(s, 2)}
    L = min(np.linalg.norm(X[i] - X[j]) for i, j in E)
    return sorted(e for e in E if abs(np.linalg.norm(X[e[0]] - X[e[1]]) - L) < 1e-6 * L)
def solids():
    S = {'tetrahedron': np.array([(1, 1, 1), (1, -1, -1), (-1, 1, -1), (-1, -1, 1)], float),
         'cube': np.array(list(itertools.product((1, -1), repeat=3)), float),
         'octahedron': np.array([s * np.eye(3)[i] for i in range(3) for s in (1, -1)]),
         'rhombic dodecahedron': np.array(list(itertools.product((1, -1), repeat=3)) + [2 * s * np.eye(3)[i] for i in range(3) for s in (1, -1)], float),
         'cuboctahedron': np.array([v for v in itertools.product((1, -1, 0), repeat=3) if sorted(map(abs, v)) == [0, 1, 1]], float),
         'icosahedron': np.array([v for a in (1, -1) for b in (g, -g) for v in ((0, a, b), (a, b, 0), (b, 0, a))], float),
         'regular dodecahedron': np.array(list(itertools.product((1, -1), repeat=3)) + [v for a in (1 / g, -1 / g) for b in (g, -g) for v in ((0, a, b), (a, b, 0), (b, 0, a))], float)}
    return S
def corner_flex(dirs):
    k = len(dirs); best = (180, None)
    for first in (0, 6):                                   # node symmetry: first bottle on an axis port or on a diagonal port
        for rest in itertools.permutations([i for i in range(14) if i != first], k - 1):
            B = PORTS[[first, *rest]]
            U, _, Vt = np.linalg.svd(dirs.T @ B); d = np.sign(np.linalg.det(Vt.T @ U.T))
            R = Vt.T @ np.diag([1, 1, d]) @ U.T
            m = np.degrees(np.arccos(np.clip(np.sum((dirs @ R.T) * B, 1), -1, 1))).max()
            if m < best[0] + 1e-9: best = min(best, (m, (first, *rest), R), key=lambda t: t[0])
    m0, perm, R0 = best; B = PORTS[list(perm)]
    f = lambda rv: np.degrees(np.arccos(np.clip(np.sum((dirs @ (Rot.from_rotvec(rv).as_matrix() @ R0).T) * B, 1), -1, 1))).max()
    res = min((minimize(f, x0, method='Nelder-Mead', options=dict(xatol=1e-11, fatol=1e-11, maxiter=20000)) for x0 in [np.zeros(3)] + [np.random.default_rng(i).normal(scale=.05, size=3) for i in range(6)]), key=lambda r: r.fun)
    return min(m0, res.fun), [('axis' if p < 6 else 'diag') for p in perm]
if __name__ == '__main__':
    out = {}
    for name, X in solids().items():
        E = edges(X); worst = 0; kinds = {}
        for v in range(len(X)):
            nb = [j for e in E for j in e if v in e and j != v]
            dirs = np.array([(X[j] - X[v]) / np.linalg.norm(X[j] - X[v]) for j in nb])
            fl, used = corner_flex(dirs); worst = max(worst, fl)
            kinds.setdefault(len(nb), set()).add((round(fl, 4), tuple(sorted(used))))
        out[name] = dict(largest_flex_deg=round(worst, 4), corners={k: sorted(v) for k, v in kinds.items()})
        print(f'{name:22s} largest flex {worst:8.4f} deg   per corner degree: { {k: sorted(v) for k, v in kinds.items()} }', flush=True)
    json.dump(out, open('../data_co_flex.json', 'w'), indent=1, default=str)
