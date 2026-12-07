# Cut the 4 Delaunay cells of ice into DICTO heptahedra and count kinds (DICTO 7 Dec 2026). With Claude (Anthropic). Float.
# Each cell is coned from its empty-sphere centre (canonical) when that centre is strictly inside, else from the cell's centroid;
# triangle faces give one tetrahedron each, quadrilaterals are split at their centroid; #126 cut keeps the cone's apex.
# Kinds by sorted edge lengths (mirror images together). Union over the four cells; and the same with the centroid apex for comparison.
import itertools, numpy as np
from scipy.spatial import cKDTree, ConvexHull
exec(open('ice_delaunay.py').read().split("random.seed(7); seq")[0])
def delaunay_cells(seq, layers):
    P, lab = build(seq); tree = cKDTree(P); idx = {l: j for j, l in enumerate(lab)}; out = {}
    for i in layers:
        for k in (0, 1):
            j = idx[(i, k, 0, 0)]; ctr = P[j]
            Q = P[np.linalg.norm(P - ctr, axis=1) < 2.4]; Q = Q[np.linalg.norm(Q - ctr, axis=1) > 1e-9] - ctr
            nn = np.linalg.norm(Q, axis=1); N = Q / nn[:, None]; d = nn / 2
            for v in HalfspaceIntersection(np.c_[N, -d], np.zeros(3)).intersections + ctr:
                r = np.linalg.norm(P[j] - v); on = [t for t in tree.query_ball_point(v, r + 1e-6) if abs(np.linalg.norm(P[t] - v) - r) < 1e-6]
                C = P[on]; sig = tuple(np.round(sorted(np.linalg.norm(a - b) for a, b in itertools.combinations(C, 2)), 5))
                if sig not in out: out[sig] = (C - v, np.zeros(3))          # coordinates centred on the empty-sphere centre
    return out
cells = {}
for sq, L in ((list('ABC' * 8), range(8, 12)), (list('AB' * 12), range(8, 12))): cells.update(delaunay_cells(sq, L))
sig = lambda t: tuple(np.round(sorted(np.linalg.norm(t[i] - t[j]) for i in range(4) for j in range(i + 1, 4)), 5))
def faces(C):
    H = ConvexHull(C); fs = {}
    for eq, s in zip(np.round(H.equations, 6), H.simplices): fs.setdefault(tuple(eq), set()).update(s)
    out = []
    for eq, f in fs.items():
        f = list(f); n = np.array(eq[:3]); c = C[f].mean(0); u = C[f[0]] - c; u /= np.linalg.norm(u); w = np.cross(n, u)
        out.append((n, -eq[3], C[sorted(f, key=lambda i: np.arctan2((C[i] - c) @ w, (C[i] - c) @ u))]))
    return out
for mode in ('sphere centre', 'centroid'):
    U = {}; rows = []
    for s, (C, o) in cells.items():
        F = faces(C); apex = o if mode == 'sphere centre' else C.mean(0)
        inside = all(n @ apex < h - 1e-9 for n, h, _ in F)
        if not inside: apex = C.mean(0)
        T = []
        for n, h, f in F:
            if len(f) == 3: T.append(np.array([apex, f[0], f[1], f[2]]))
            else:
                fc = f.mean(0)
                for k in range(len(f)): T.append(np.array([apex, fc, f[k], f[(k + 1) % len(f)]]))
        ks = {}
        for t in T: ks[sig(t)] = ks.get(sig(t), 0) + 1
        for kk in ks: U.setdefault(kk, set()).add(len(C))
        rows.append(f'{len(C)} corners, faces {sorted(len(f) for _, _, f in F)}: {len(T)} heptahedra in {len(ks)} kinds {sorted(ks.values())}' + ('' if inside else ' (sphere centre not inside: centroid used)'))
    print(f'[{mode}]'); [print('  ' + r) for r in rows]; print(f'  UNION: {len(U)} kinds')
print('FINAL ok' if len(cells) == 4 else f'FINAL FAIL ({len(cells)} cells)')
