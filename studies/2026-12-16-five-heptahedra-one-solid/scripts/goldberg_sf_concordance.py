"""DICTO 16 Dec 2026: "there must be a lot of crossover from Goldberg work". Concordance: which of the 56 Goldberg heptahedra classes of
Part III (#135; data/gallery56.json, one exact member each) are Scutoid-Frusta, and of which of the seven heptahedral types
(studies/2026-11-24-scutoid-frusta-enumeration/data/type_list.csv). A class is a convex Scutoid-Frustum when it is simple (three edges
at each corner) and has two disjoint faces (ends) such that every other face shares an edge with one of them. Type = (n, m, k) and the
lateral face sides. With Claude (Anthropic)."""
import json, itertools, csv, sys, numpy as np, sympy as sp
from scipy.spatial import ConvexHull
G56 = json.load(open(sys.argv[1])); TL = list(csv.DictReader(open(sys.argv[2])))
TYPES = {}
for t in TL:
    if t['faces'] == '7': TYPES.setdefault((int(t['small_end']), int(t['large_end']), int(t['Y']), tuple(sorted(map(int, t['lateral_face_sides'].split())))), []).append(t['id'])
def faces_of(V):
    h = ConvexHull(V); F = {}
    for sm, eq in zip(h.simplices, h.equations): F.setdefault(tuple(np.round(eq / np.linalg.norm(eq[:3]), 7)), set()).update(sm)
    return [sorted(f) for f in F.values()]
rows = []
for name, e in G56.items():
    P = e['certificate_data']['pieces'][0]
    M = np.array([[float(sp.sympify(x)) for x in row] for row in e['metric_G']])
    L = np.linalg.cholesky(M).T
    V = np.array([[float(sp.sympify(x)) for x in p] for p in P]) @ L.T
    F = faces_of(V); nf = len(F)
    edges = {frozenset(x) for f in F for x in itertools.combinations(f, 2) if sum(1 for g in F if set(x) <= set(g)) == 2}
    deg = {v: sum(1 for ed in edges if v in ed) for v in range(len(V))}
    simple = all(d == 3 for d in deg.values())
    found = set()
    if nf == 7:
        for i, j in itertools.combinations(range(nf), 2):
            if set(F[i]) & set(F[j]): continue
            ok = all(any(len(set(F[k]) & set(F[x])) >= 2 for x in (i, j)) for k in range(nf) if k not in (i, j))
            if ok:
                n, m = sorted((len(F[i]), len(F[j]))); kY = len(V) - len(F[i]) - len(F[j])
                lat = tuple(sorted(len(F[k]) for k in range(nf) if k not in (i, j)))
                found.add('/'.join(TYPES.get((n, m, kY, lat), [f'unlisted {n}-{m}-{kY} {lat}'])))
    rows.append((name, nf, len(V), simple, sorted(found)))
    print(f'{name:12s} faces {nf} vertices {len(V):2d} simple {str(simple):5s} Scutoid-Frustum types: {", ".join(sorted(found)) or "-"}', flush=True)
sf = [r for r in rows if r[3] and r[4]]
print(f'{len(rows)} classes; convex Scutoid-Frusta (simple, with ends): {len(sf)}')
from collections import Counter
print('by type:', Counter(t for r in sf for t in r[4]))
print('FINAL ok' if len(rows) == 56 else 'FINAL FAIL')
