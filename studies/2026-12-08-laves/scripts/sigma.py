# Frank-Kasper sigma phase (CrFe type, P4_2/mnm, 30 atoms per cell) (DICTO pipeline extension, 8 Dec 2026). With Claude (Anthropic). Float.
# Site parameters (approximate literature values for sigma-CrFe; to cite exactly before use): 2a (0,0,0); 4f x = 0.3981; 8i (0.4632, 0.1316, 0);
# 8i (0.7376, 0.0653, 0); 8j (0.1823, 0.1823, 0.2524); c/a = 0.5176. GATE: site counts 2, 4, 8, 8, 8 and Voronoi face counts (Frank-Kasper
# coordination) 12, 15, 14, 12, 14; only then heptahedra kinds per site.
import itertools, numpy as np
from scipy.spatial import HalfspaceIntersection
ops = [lambda x, y, z: (x, y, z), lambda x, y, z: (-x, -y, z), lambda x, y, z: (-y + .5, x + .5, z + .5), lambda x, y, z: (y + .5, -x + .5, z + .5),
       lambda x, y, z: (-x + .5, y + .5, -z + .5), lambda x, y, z: (x + .5, -y + .5, -z + .5), lambda x, y, z: (y, x, -z), lambda x, y, z: (-y, -x, -z)]
ops = ops + [lambda x, y, z, f=f: tuple(-v for v in f(x, y, z)) for f in ops]
sites = {'2a': (0, 0, 0), '4f': (.3981, .3981, 0), '8i(1)': (.4632, .1316, 0), '8i(2)': (.7376, .0653, 0), '8j': (.1823, .1823, .2524)}
ca = .5176; M = np.diag([1, 1, ca])
orb = {}
for nm, p in sites.items():
    pts = []
    for f in ops:
        q = np.mod(np.array(f(*p), float), 1.0); q[np.abs(q - 1) < 1e-6] = 0
        if not any(np.allclose(q, r, atol=1e-6) for r in pts): pts.append(q)
    orb[nm] = pts
counts = {k: len(v) for k, v in orb.items()}; print('site counts:', counts)
allp = [(nm, p) for nm, v in orb.items() for p in v]
P = np.array([(p + np.array(t)) @ M for nm, p in allp for t in itertools.product(range(-2, 3), repeat=3)])
def cell(x):
    Q = P[(np.linalg.norm(P - x, axis=1) < 1.0) & (np.linalg.norm(P - x, axis=1) > 1e-9)] - x; nn = np.linalg.norm(Q, axis=1); N = Q / nn[:, None]; d = nn / 2
    V = HalfspaceIntersection(np.c_[N, -d], np.zeros(3)).intersections; U = np.unique(np.round(V, 9), axis=0); F = []
    for n, h in zip(N, d):
        on = U[np.abs(U @ n - h) < 1e-8]
        if len(on) < 3: continue
        c = on.mean(0); u = on[0] - c; u /= np.linalg.norm(u); w = np.cross(n, u); F.append(on[np.argsort(np.arctan2((on - c) @ w, (on - c) @ u))])
    return F
def kind(t):
    D = {(i, j): np.linalg.norm(t[i] - t[j]) ** 2 for i in range(4) for j in range(4) if i != j}
    return min(tuple(round(D[(o[i], o[j])], 6) for i in range(4) for j in range(i + 1, 4)) for o in [(0,) + p for p in itertools.permutations((1, 2, 3))])
want = {'2a': 12, '4f': 15, '8i(1)': 14, '8i(2)': 12, '8j': 14}; gate = counts == {'2a': 2, '4f': 4, '8i(1)': 8, '8i(2)': 8, '8j': 8}; allk = set()
for nm in sites:
    F = cell(orb[nm][0] @ M); sz = sorted(len(f) for f in F); gate &= len(F) == want[nm]
    T = [np.array([np.zeros(3), f.mean(0), f[k], f[(k + 1) % len(f)]]) for f in F for k in range(len(f))]; ks = {kind(t) for t in T}; allk |= ks
    print(f'{nm}: {len(F)} faces (FK expects {want[nm]}) {dict((s, sz.count(s)) for s in sorted(set(sz)))}; {len(T)} heptahedra in {len(ks)} kinds')
print(f'sigma altogether: {len(allk)} kinds'); print('FINAL ok' if gate else 'FINAL FAIL (gate: counts or Frank-Kasper faces)')
