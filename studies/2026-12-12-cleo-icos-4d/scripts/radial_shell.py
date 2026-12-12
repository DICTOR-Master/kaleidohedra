# Radial growth of the Cleo-Icos body (DICTO 12 Dec: "a larger outer shell could be created as the angles are constant, its
# just projected lines from a common center"; "yes pilot"). The shell between the 20-piece body B and k B (scaled about the
# centre O), cut by the planes through O that bound the pieces, for k = 2 and k = φ: its pieces (one cone from O per outer face
# of each piece, between the face and k times the face), their face counts, kinds and volumes; controls: they add up to
# (k^3 - 1) vol B; the pits of k B are the pits of B scaled by k. Float pilot. With Claude (Anthropic).
import itertools, numpy as np
from scipy.spatial import ConvexHull
p = (1 + 5 ** .5) / 2
ico = [np.array(v, float) for a in (1, -1) for b in (1, -1) for v in ((0, a, b * p), (a, b * p, 0), (b * p, 0, a))]
faces = [f for f in itertools.combinations(range(12), 3) if all(abs(np.linalg.norm(ico[a] - ico[b]) - 2) < 1e-9 for a, b in itertools.combinations(f, 2))]
O = np.zeros(3)
def piece(f):
    X = [ico[i] for i in f]; pts = [O]
    for i, x in enumerate(X):
        for y in [O] + [X[j] for j in range(3) if j != i]: pts.append(x + (y - x) / 3)
    return np.array(pts)
def facets(P):
    h = ConvexHull(P); out = {}
    for s, e in zip(h.simplices, h.equations): out.setdefault(tuple(np.round(e, 8)), set()).update(s)
    return [(np.array(k[:3]), k[3], P[sorted(v)]) for k, v in out.items()]
vB = sum(ConvexHull(piece(f)).volume for f in faces)
for name, k in (('2', 2.0), ('φ', p)):
    parts = []
    for f in faces:
        for n, d, F in facets(piece(f)):
            if abs(d) < 1e-9: continue                      # faces through O: radial, no shell piece
            parts.append(np.vstack([F, k * F]))
    vols = [ConvexHull(P).volume for P in parts]
    kinds = {}
    for P in parts:
        h = ConvexHull(P); nf = len({tuple(np.round(e, 8)) for e in h.equations}); key = (len(P), nf, round(h.volume, 9))
        kinds[key] = kinds.get(key, 0) + 1
    print(f'k = {name}: {len(parts)} shell pieces; volume {sum(vols):.9f} vs (k^3 - 1) vol B = {(k ** 3 - 1) * vB:.9f}')
    for (nc, nf, v), c in sorted(kinds.items()): print(f'   {c} pieces: {nc} corners, {nf} faces, volume {v:.6f}')
# the five triangle frusta round a pit join into one cup (cone from O over the pentagonal pit, between pit and k pit)
print('pits: the triangle faces cut off at the corners are the pit walls; their 60 frusta make 12 pentagonal cup-frusta, one per pit;')
print('the hexagon faces give 20 hexagonal frusta (two hexagons and six trapezoids: 8 faces).')
