"""DICTO 16 Dec 2026: "build the shells from pieces". The shadow of the 600-cell seen from a vertex is filled, without overlap, by the
orthogonal projections of its cells facing that vertex (the upper half of its boundary): a classical fact for convex polytopes,
checked here by volume. We list the projected cells (tetrahedra) layer by layer, their shapes up to congruence, and which shells
(slices) their corners lie on. The innermost 20 are the cells around the vertex: centre + an icosahedron face = the Cleo-Icos cells.
With Claude (Anthropic)."""
import itertools, numpy as np
from collections import defaultdict, Counter
from scipy.spatial import ConvexHull
from sympy.combinatorics import Permutation
phi = (1 + 5 ** .5) / 2; h = .5
V = set()
for i in range(4):
    for s in (1, -1): v = [0.0] * 4; v[i] = s; V.add(tuple(v))
for sg in itertools.product((h, -h), repeat=4): V.add(tuple(sg))
base = (phi / 2, h, 1 / (2 * phi), 0.0)
for p in itertools.permutations(range(4)):
    if not Permutation(list(p)).is_even: continue
    for sg in itertools.product((1, -1), repeat=3):
        v = [0.0] * 4; vals = [base[0] * sg[0], base[1] * sg[1], base[2] * sg[2], 0.0]
        for k in range(4): v[p[k]] = vals[k]
        V.add(tuple(round(x, 12) + 0.0 for x in v))
V = np.array(sorted(V)); assert len(V) == 120
e = 1 / phi
A = np.abs(np.linalg.norm(V[:, None] - V[None], axis=2) - e) < 1e-9
cells = [c for c in itertools.combinations(range(120), 4) if all(A[a, b] for a, b in itertools.combinations(c, 2))]
assert len(cells) == 600, len(cells)
up = [c for c in cells if V[list(c)][:, 3].mean() > 1e-9]
eq = [c for c in cells if abs(V[list(c)][:, 3].mean()) <= 1e-9]
print(f'600 cells; facing the vertex (centroid w > 0): {len(up)}; on the equator: {len(eq)}')
W = sorted({round(x, 9) for x in V[:, 3]}, reverse=True)
def lay(x): return W.index(round(x, 9))
def tvol(P): return abs(np.linalg.det(P[1:] - P[0])) / 6
vol = 0; groups = defaultdict(list)
for c in up:
    P = V[list(c)][:, :3]; vol += tvol(P)
    key = tuple(sorted(lay(V[i, 3]) for i in c))
    d = tuple(sorted(np.round([np.linalg.norm(P[a] - P[b]) for a, b in itertools.combinations(range(4), 2)], 6)))
    groups[key].append((round(tvol(P), 6), d))
hull = ConvexHull(V[:, :3]).volume
print(f'sum of projected volumes {vol:.6f}; shadow (icosidodecahedron) volume {hull:.6f}: {"TILING (volumes equal)" if abs(vol - hull) < 1e-9 else "MISMATCH"}')
names = {0: 'apex', 1: 'I (12)', 2: 'D (20)', 3: 'I* (12)', 4: 'ID (30)'}
for key in sorted(groups):
    G = groups[key]; shapes = Counter(G)
    print(f'  corners on slices {[names.get(k, k) for k in key]}: {len(G)} cells, {len(shapes)} shape(s): ' + '; '.join(f'{n} x vol {s[0]}' for s, n in shapes.items()))
print('FINAL ok' if len(cells) == 600 and abs(vol - hull) < 1e-9 else 'FINAL FAIL')
