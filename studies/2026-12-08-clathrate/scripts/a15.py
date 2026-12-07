# Clathrate hydrate sI cages = Voronoi cells of the A15 (Cr3Si) structure (the Weaire-Phelan foam; classical). DICTO pipeline stage 5.
# With Claude (Anthropic). Float. A15: Si 2a (0,0,0), (1/2,1/2,1/2); Cr 6c (1/4,0,1/2), (3/4,0,1/2), (1/2,1/4,0), (1/2,3/4,0), (0,1/2,1/4),
# (0,1/2,3/4). Expected cells: Si 12 pentagons (the 5^12 cage), Cr 12 pentagons + 2 hexagons (the 5^12 6^2 cage). DICTO heptahedra kinds.
# sII cages = C15 cells (study 2026-12-08-laves: 8 kinds).
import itertools, numpy as np
from scipy.spatial import HalfspaceIntersection
Si = [np.array(v) for v in ((0, 0, 0), (.5, .5, .5))]
Cr = [np.array(v) for v in ((.25, 0, .5), (.75, 0, .5), (.5, .25, 0), (.5, .75, 0), (0, .5, .25), (0, .5, .75))]
P = np.array([p + np.array(t) for p in Si + Cr for t in itertools.product(range(-2, 3), repeat=3)])
def cell(x):
    Q = P[(np.linalg.norm(P - x, axis=1) < 1.2) & (np.linalg.norm(P - x, axis=1) > 1e-9)] - x; nn = np.linalg.norm(Q, axis=1); N = Q / nn[:, None]; d = nn / 2
    V = HalfspaceIntersection(np.c_[N, -d], np.zeros(3)).intersections; U = np.unique(np.round(V, 9), axis=0); F = []
    for n, h in zip(N, d):
        on = U[np.abs(U @ n - h) < 1e-8]
        if len(on) < 3: continue
        c = on.mean(0); u = on[0] - c; u /= np.linalg.norm(u); w = np.cross(n, u); F.append(on[np.argsort(np.arctan2((on - c) @ w, (on - c) @ u))])
    return F
def kind(t):
    D = {(i, j): np.linalg.norm(t[i] - t[j]) ** 2 for i in range(4) for j in range(4) if i != j}
    return min(tuple(round(D[(o[i], o[j])], 7) for i in range(4) for j in range(i + 1, 4)) for o in [(0,) + p for p in itertools.permutations((1, 2, 3))])
allk = set(); ok = True
for name, x, want in (('Si (5^12 cage)', Si[0], {5: 12}), ('Cr (5^12 6^2 cage)', Cr[0], {5: 12, 6: 2})):
    F = cell(x); sz = sorted(len(f) for f in F); got = {s: sz.count(s) for s in set(sz)}; ok &= got == want
    T = [np.array([np.zeros(3), f.mean(0), f[k], f[(k + 1) % len(f)]]) for f in F for k in range(len(f))]; ks = {kind(t) for t in T}; allk |= ks
    print(f'{name}: faces {got} (expected {want}); {len(T)} heptahedra in {len(ks)} kinds')
print(f'sI (A15) cages altogether: {len(allk)} heptahedron kinds')
print('FINAL ok' if ok else 'FINAL FAIL (cage faces)')
