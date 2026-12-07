# Laves phase C15 (MgCu2), ideal geometry (DICTO 7 Dec 2026 queue item 2). With Claude (Anthropic). Float.
# Mg on a diamond network: (0,0,0), (1/4,1/4,1/4) + fcc; Cu in corner-sharing tetrahedra centred at (1/2,1/2,1/2) + fcc, corners at offsets
# (1/8)(1,1,1), (1/8)(1,-1,-1), (1/8)(-1,1,-1), (1/8)(-1,-1,1). Checks: distances Mg-Mg a*sqrt3/4, Cu-Cu a*sqrt2/4, Mg-Cu a*sqrt11/8, counts
# 8 Mg + 16 Cu per cubic cell. Then each atom's Voronoi cell (faces), and its DICTO heptahedra (centroid split): pieces and kinds.
import itertools, numpy as np
from scipy.spatial import HalfspaceIntersection, ConvexHull
F = [np.array(v, float) / 2 for v in ((0, 0, 0), (0, 1, 1), (1, 0, 1), (1, 1, 0))]
Mg = [f + s for f in F for s in (np.zeros(3), np.full(3, .25))]
Cu = [f + np.full(3, .5) + o / 8 for f in F for o in map(np.array, ((1, 1, 1), (1, -1, -1), (-1, 1, -1), (-1, -1, 1)))]
def tile(P, R=2): return np.array([p + np.array(t) for p in P for t in itertools.product(range(-R, R + 1), repeat=3)])
A, B = tile(Mg), tile(Cu); P = np.vstack([A, B]); lab = ['Mg'] * len(A) + ['Cu'] * len(B)
def nn(x, Q): d = np.linalg.norm(Q - x, axis=1); return d[d > 1e-9].min()
ok = abs(nn(Mg[0], A) - 3 ** .5 / 4) < 1e-9 and abs(nn(Cu[0], B) - 2 ** .5 / 4) < 1e-9 and abs(nn(Mg[1], B) - 11 ** .5 / 8) < 1e-9
print('distances Mg-Mg, Cu-Cu, Mg-Cu as for ideal C15:', ok, '| per cell: Mg', len(Mg), 'Cu', len(Cu))
def cell(x):
    Q = P[(np.linalg.norm(P - x, axis=1) < 1.0) & (np.linalg.norm(P - x, axis=1) > 1e-9)] - x; nn_ = np.linalg.norm(Q, axis=1); N = Q / nn_[:, None]; d = nn_ / 2
    V = HalfspaceIntersection(np.c_[N, -d], np.zeros(3)).intersections; U = np.unique(np.round(V, 9), axis=0); Fs = []
    for n, h in zip(N, d):
        on = U[np.abs(U @ n - h) < 1e-8]
        if len(on) < 3: continue
        c = on.mean(0); u = on[0] - c; u /= np.linalg.norm(u); w = np.cross(n, u); Fs.append(on[np.argsort(np.arctan2((on - c) @ w, (on - c) @ u))])
    return Fs
def kind(t):
    D = {(i, j): np.linalg.norm(t[i] - t[j]) ** 2 for i in range(4) for j in range(4) if i != j}
    return min(tuple(round(D[(o[i], o[j])], 7) for i in range(4) for j in range(i + 1, 4)) for o in [(0,) + p for p in itertools.permutations((1, 2, 3))])
allk = set()
for name, x in (('Mg', Mg[1]), ('Cu', Cu[0])):
    Fs = cell(x); T = [np.array([np.zeros(3), f.mean(0), f[k], f[(k + 1) % len(f)]]) for f in Fs for k in range(len(f))]
    ks = {kind(t) for t in T}; allk |= ks
    sizes = sorted(len(f) for f in Fs); print(f'{name} cell: {len(Fs)} faces {dict((s, sizes.count(s)) for s in sorted(set(sizes)))}; {len(T)} heptahedra in {len(ks)} kinds')
print(f'C15 altogether: {len(allk)} heptahedron kinds')
print('FINAL ok' if ok else 'FINAL FAIL (geometry check)')
