# Delaunay cells of ice stackings (DICTO 7 Dec 2026: "a polyhedron friendly to all ice types"; the dual picture of Hinuma & Katsura
# 2022). With Claude (Anthropic). Float. Each Voronoi corner of an oxygen cell is the centre of an empty sphere; the atoms ON that sphere
# form one Delaunay cell (co-spherical sets merged, so nothing is split arbitrarily). Cells are classified by sorted corner distances.
# Reports: the distinct Delaunay cells in pure cubic, pure hexagonal and the 60-layer random stacking, their corner counts, and the
# union over all stackings (the candidate piece set before cutting).
import itertools, numpy as np
from scipy.spatial import cKDTree
exec(open('ice_mixed.py').read().split('random.seed(7)')[0])
def cells_of(seq, layers):
    P, lab = build(seq); tree = cKDTree(P); idx = {l: j for j, l in enumerate(lab)}; found = {}
    for i in layers:
        for k in (0, 1):
            j = idx[(i, k, 0, 0)]; ctr = P[j]
            Q = P[np.linalg.norm(P - ctr, axis=1) < 2.4]; Q = Q[np.linalg.norm(Q - ctr, axis=1) > 1e-9] - ctr
            nn = np.linalg.norm(Q, axis=1); N = Q / nn[:, None]; d = nn / 2
            V = HalfspaceIntersection(np.c_[N, -d], np.zeros(3)).intersections + ctr
            for v in V:
                r = np.linalg.norm(P[j] - v); on = tree.query_ball_point(v, r + 1e-6)
                on = [t for t in on if abs(np.linalg.norm(P[t] - v) - r) < 1e-6]
                C = P[on]; sig = tuple(np.round(sorted(np.linalg.norm(a - b) for a, b in itertools.combinations(C, 2)), 5))
                found.setdefault(sig, len(on))
    return found
random.seed(7); seq = ['A', 'B']
while len(seq) < 40: seq.append(random.choice([x for x in 'ABC' if x != seq[-1]]))
res = {'cubic': cells_of(list('ABC' * 8), range(8, 14)), 'hexagonal': cells_of(list('AB' * 12), range(8, 14)), 'random': cells_of(seq, range(6, 34))}
for k, v in res.items(): print(f'{k}: {len(v)} distinct Delaunay cells, corner counts {sorted(v.values())}')
U = {}
for v in res.values(): U.update(v)
print(f'UNION over all stackings: {len(U)} distinct Delaunay cells, corner counts {sorted(U.values())}')
shared = set(res['cubic']) & set(res['hexagonal']); print(f'shared by pure cubic and pure hexagonal: {len(shared)}', sorted(U[s] for s in shared))
print('FINAL ok' if all(len(v) > 0 for v in res.values()) else 'FINAL FAIL')
