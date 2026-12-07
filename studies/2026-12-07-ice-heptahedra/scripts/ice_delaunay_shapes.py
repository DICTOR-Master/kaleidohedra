# Identify the 4 Delaunay cells of ice stackings (ice_delaunay.py): face sizes, edge lengths, empty-sphere radius, where they occur.
# With Claude (Anthropic). Float.
import itertools, numpy as np
from scipy.spatial import cKDTree, ConvexHull
exec(open('ice_delaunay.py').read().split("random.seed(7); seq")[0])
def shapes(seq, layers):
    P, lab = build(seq); tree = cKDTree(P); idx = {l: j for j, l in enumerate(lab)}; out = {}
    for i in layers:
        for k in (0, 1):
            j = idx[(i, k, 0, 0)]; ctr = P[j]
            Q = P[np.linalg.norm(P - ctr, axis=1) < 2.4]; Q = Q[np.linalg.norm(Q - ctr, axis=1) > 1e-9] - ctr
            nn = np.linalg.norm(Q, axis=1); N = Q / nn[:, None]; d = nn / 2
            for v in HalfspaceIntersection(np.c_[N, -d], np.zeros(3)).intersections + ctr:
                r = np.linalg.norm(P[j] - v); on = [t for t in tree.query_ball_point(v, r + 1e-6) if abs(np.linalg.norm(P[t] - v) - r) < 1e-6]
                C = P[on]; sig = tuple(np.round(sorted(np.linalg.norm(a - b) for a, b in itertools.combinations(C, 2)), 5))
                if sig in out: continue
                H = ConvexHull(C); fs = {}
                for eq, s in zip(np.round(H.equations, 6), H.simplices): fs.setdefault(tuple(eq), set()).update(s)
                E = sorted(set(np.round([np.linalg.norm(C[a] - C[b]) for f in fs.values() for a, b in itertools.combinations(sorted(f), 2)
                                         if sum(1 for g in fs.values() if a in g and b in g) >= 2], 4)))
                out[sig] = dict(corners=len(C), faces=sorted(len(f) for f in fs.values()), edge_lengths=E, radius=round(r, 5), volume=round(H.volume, 6))
    return out
for name, sq, L in (('cubic', list('ABC' * 8), range(8, 12)), ('hexagonal', list('AB' * 12), range(8, 12))):
    for s, d in shapes(sq, L).items(): print(name, d)
print('FINAL ok' if True and len(shapes(list('ABC' * 8), range(8, 10))) == 2 else 'FINAL FAIL')
