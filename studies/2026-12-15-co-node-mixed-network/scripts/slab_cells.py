# Cells of the (111) slab network (DICTO 15 Dec "render the slabs with the three-roof layer"): checkerboard of cubes (edge 2,
# black centres 2b, i+j+k even); whites R (hollow, inward roofs) where h = (1,1,1).w <= 0, P (six pyramids) where h > 0.
# Black cell = cube + caps: dodecahedron (h <= -2), three-roof cell (h = 0), RD (h >= 2). Writes cells.json: each cell as a list
# of convex pieces (vertex lists) and its kind. Box: |b_i| <= N. With Claude (Anthropic).
import itertools, json, sys, numpy as np
g = (1 + 5 ** .5) / 2
N = int(sys.argv[1]) if len(sys.argv) > 1 else 3
DOD = [np.array(p) for a in (1, -1) for b in (g, -g) for p in ((0, a / g, b), (a / g, b, 0), (b, 0, a / g))]
CUBE = [np.array(v, float) for v in itertools.product((1, -1), repeat=3)]
def face(ax, s): return [v for v in CUBE if v[ax] == s]
def roof(ax, s): return face(ax, s) + [p for p in DOD if np.isclose(p[ax], s * g)]
def pyr(ax, s): return face(ax, s) + [s * 2 * np.eye(3)[ax]]
cells = []
for b in itertools.product(range(-N, N + 1), repeat=3):
    if sum(b) % 2: continue
    h = sum(b)
    if abs(h) > 2 * N - 1: continue
    c = 2 * np.array(b, float); caps = []
    for ax in range(3):
        for s in (1, -1):
            w = np.array(b) + s * np.eye(3, dtype=int)[ax]
            caps.append(('R' if w.sum() <= 0 else 'P', ax, s))
    nR = sum(k == 'R' for k, _, _ in caps)
    kind = {6: 'dodecahedron', 0: 'RD', 3: 'three-roof'}.get(nR, f'{nR}-roof')
    rset = [roof(ax, s) for k, ax, s in caps if k == 'R']; pset = [pyr(ax, s) for k, ax, s in caps if k == 'P']
    pieces = []
    if rset: pieces.append([list(map(float, v + c)) for v in CUBE + [p for q in rset for p in q]])     # cube + roofs: convex
    if pset: pieces.append([list(map(float, v + c)) for v in CUBE + [p for q in pset for p in q]])     # cube + pyramids: convex
    cells.append(dict(kind=kind, centre=list(c), h=h, pieces=pieces))
from collections import Counter
print(Counter(x['kind'] for x in cells))
json.dump(cells, open('cells.json', 'w'))
