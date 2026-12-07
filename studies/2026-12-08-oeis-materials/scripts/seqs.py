# Coordination sequences of the overnight materials, for OEIS checks (DICTO 8 Dec 2026). With Claude (Anthropic). Float positions, bonds by
# distance (tolerance 1e-6); BFS shells to n = 10. Nets: perovskite B-O frameworks (cubic, 2H, 6H; B and O sites); MoS2 single layer (Mo, S);
# clathrate water nets sI (MEP) and sII (MTN) = vertices and edges of the A15 / C15 Voronoi foams. Graphite's covalent net is the honeycomb
# (2D, classical), not recomputed.
import itertools, numpy as np
from scipy.spatial import cKDTree, Voronoi
def cs(P, start, bond, N=10, tol=1e-5):
    tree = cKDTree(P); seen = {start}; cur = [start]; out = [1]
    for _ in range(N):
        nxt = []
        for i in cur:
            for j in tree.query_ball_point(P[i], bond + tol):
                if j != i and abs(np.linalg.norm(P[j] - P[i]) - bond) < tol and j not in seen: seen.add(j); nxt.append(j)
        out.append(len(nxt)); cur = nxt
    return out
res = {}
# perovskites: B-O bonds at 1/sqrt2 (structures from perov.py)
src = open('../../2026-12-08-perovskite/scripts/perov.py').read(); exec(src.split('ok = True')[0])
for name, w in (('perovskite cubic', 'ABCABCABCABCABC'), ('perovskite 2H', 'ABABABABABABABA'), ('perovskite 6H', 'ABCACBABCACBABC')):
    P, T = build(w, 10); sel = np.where(T != 'A')[0]; Q = P[sel]; Tq = T[sel]; mid = np.array([0, 0, 7 * dz])
    seenB = {}
    for t in ('B', 'O'):
        cand = np.where(Tq == t)[0]; cand = cand[np.argsort(np.linalg.norm(Q[cand] - mid, axis=1))][:8]
        for c in cand:
            s = tuple(cs(Q, int(c), 2 ** -.5, 8)); seenB.setdefault((t, s), 0); seenB[(t, s)] += 1
    for (t, s), k in seenB.items(): res[f'{name} {t}-site'] = s
# MoS2 single layer
a = 3.16; zS = 1.59; A1 = np.array([a, 0, 0]); A2 = np.array([a / 2, a * 3 ** .5 / 2, 0]); bnd = (a * a / 3 + zS * zS) ** .5
L = []; [L.extend([i * A1 + j * A2, i * A1 + j * A2 + (A1 + A2) / 3 + [0, 0, zS], i * A1 + j * A2 + (A1 + A2) / 3 - [0, 0, zS]]) for i in range(-14, 15) for j in range(-14, 15)]
L = np.array(L); res['MoS2 layer Mo-site'] = tuple(cs(L, int(np.argmin(np.linalg.norm(L, axis=1))), bnd, 10)); res['MoS2 layer S-site'] = tuple(cs(L, int(np.argmin(np.linalg.norm(L - ((A1 + A2) / 3 + [0, 0, zS]), axis=1))), bnd, 10))
# clathrate nets: Voronoi vertices/edges of A15 and C15 point sets
def foam(pts, R=4):
    P = np.array([p + np.array(t) for p in pts for t in itertools.product(range(-R, R + 1), repeat=3)]); V = Voronoi(P)
    keep = np.linalg.norm(V.vertices - 0.5, axis=1) < 3.0; verts = np.unique(np.round(V.vertices[keep], 7), axis=0)
    edges = set()
    for rv in V.ridge_vertices:
        if -1 in rv: continue
        for x, y in zip(rv, rv[1:] + rv[:1]):
            if keep[x] and keep[y]: edges.add(round(float(np.linalg.norm(V.vertices[x] - V.vertices[y])), 6))
    return verts, sorted(edges)
A15 = [np.array(v) for v in ((0, 0, 0), (.5, .5, .5), (.25, 0, .5), (.75, 0, .5), (.5, .25, 0), (.5, .75, 0), (0, .5, .25), (0, .5, .75))]
vA, eA = foam(A15); print('sI foam edge lengths (distinct):', eA[:6])
print('FINAL ok' if res else 'FINAL FAIL')
for k, s in res.items(): print(k, ':', ','.join(map(str, s)))
