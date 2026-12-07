# Ice heptahedra (DICTO 7 Dec 2026: "a heptahedron based on the triakis truncated tetrahedron?!"). With Claude (Anthropic). Float.
# The oxygen cells of cubic ice (diamond network: Voronoi cell = triakis truncated tetrahedron) and hexagonal ice (lonsdaleite,
# ideal c/a = sqrt(8/3), u = 3/8), each split from its atom into tetrahedra (atom, face centroid, two neighbouring corners) and cut
# as in #126 (every piece fills space, #126 Corollary 2). Counts pieces and kinds (sorted edge lengths; mirror images together) and
# the kinds the two cells SHARE (what one piece set would need to build any stacking). Writes ../data/{diamond,lonsdaleite}.json.
import json, itertools, numpy as np
from scipy.spatial import HalfspaceIntersection
def cell(points, centre):
    P = np.array([p for p in points if 1e-9 < np.linalg.norm(p - centre) < 2.6])
    N = P - centre; d = (N * N).sum(1) / 2; nn = np.linalg.norm(N, axis=1); N = N / nn[:, None]; d = d / nn
    V = HalfspaceIntersection(np.c_[N, -d], np.zeros(3)).intersections
    U = []
    for p in V:
        if not any(np.linalg.norm(p - q) < 1e-7 for q in U): U.append(p)
    U = np.array(U); F = []
    for n, h in zip(N, d):
        on = [i for i, p in enumerate(U) if abs(n @ p - h) < 1e-7]
        if len(on) < 3: continue
        c = U[on].mean(0); u = U[on[0]] - c; u /= np.linalg.norm(u); w = np.cross(n, u)
        F.append(sorted(on, key=lambda i: np.arctan2((U[i] - c) @ w, (U[i] - c) @ u)))
    return U, F
R = range(-3, 4)
fcc = [np.array(v, float) for v in itertools.product(R, R, R) if sum(v) % 2 == 0]
dia = [p for p in fcc] + [p + 0.5 for p in fcc]                                    # diamond, cubic cell edge 2, bond √3/2
a = 1.0; c = a * (8 / 3) ** .5; A1, A2, A3 = np.array([a, 0, 0]), np.array([a / 2, a * 3 ** .5 / 2, 0]), np.array([0, 0, c])
base = [np.zeros(3), (A1 + A2) / 3 + A3 / 2]; base += [b + np.array([0, 0, 3 / 8 * c]) for b in base]
lon = [i * A1 + j * A2 + k * A3 + b for i in range(-4, 5) for j in range(-4, 5) for k in range(-3, 4) for b in base]
bond_d, bond_l = 3 ** .5 / 2, 3 / 8 * c
cells = {'diamond': (dia, np.zeros(3), bond_d), 'lonsdaleite': (lon, np.zeros(3), bond_l)}
sig = lambda t: tuple(np.round(sorted(np.linalg.norm(t[i] - t[j]) for i in range(4) for j in range(i + 1, 4)), 6))
K = {}; ok = True
for name, (pts, c0, bond) in cells.items():
    pts = [p / bond for p in pts]                                                   # scale: bond length 1 in both
    V, F = cell(pts, c0)
    T = [np.array([c0, V[f].mean(0), V[f[k]], V[f[(k + 1) % len(f)]]]) for f in F for k in range(len(f))]
    kinds = {}
    for t in T: kinds[sig(t)] = kinds.get(sig(t), 0) + 1
    E = sum(len(f) for f in F) // 2
    print(f'{name}: cell {len(V)} corners, {E} edges, {len(F)} faces (sizes {sorted(len(f) for f in F)}), Euler {len(V) - E + len(F)}; '
          f'{len(T)} heptahedra in {len(kinds)} kinds {sorted(kinds.values())}')
    ok = ok and len(V) - E + len(F) == 2
    K[name] = set(kinds); json.dump({'die': {'vertices': V.tolist(), 'faces': F}}, open(f'../data/{name}.json', 'w'))
sh = K['diamond'] & K['lonsdaleite']
print(f'kinds shared by the two cells: {len(sh)} (diamond {len(K["diamond"])}, lonsdaleite {len(K["lonsdaleite"])})')
print('FINAL ok' if ok else 'FINAL FAIL (Euler)')
