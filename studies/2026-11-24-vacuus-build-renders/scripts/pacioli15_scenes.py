# DICTO · dictospheres.com — scenes for the figure of the icosahedron's fifteen golden rectangles (DICTO 7 Dec 2026; for #8 next
# version): one rectangle in each of the 15 mirror planes, two opposite edges as its short sides (2 x 2 phi at edge 2), together
# all 30 edges, in 5 mutually perpendicular triples. Facts exact in pacioli15_exact.py (FINAL ok); re-asserted here in floats.
# House three.js renderer (render3d.py of study 2026-12-04-ekp-vacuus, unchanged). Colours: the icosahedron in its app colour
# (blue #3a70cd); the five triples in the house neutral label palette (KIND of the scutoid stand-in compose.py): labels only.
# Scenes: 0 the coordinate triple in the see-through icosahedron; 1 all fifteen; 2-6 each triple alone.  With Claude (Anthropic).
import os, sys, itertools
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__)); OUT = os.path.join(HERE, '..', 'renders', 'pacioli15'); os.makedirs(OUT, exist_ok=True)
sys.path.insert(0, os.path.join(HERE, '..', '..', '2026-12-04-ekp-vacuus', 'renders', 'scripts'))
from render3d import write
phi = (1 + 5 ** .5) / 2
I = np.array([p for a in (1, -1) for b in (1, -1) for p in ((0, a, b * phi), (b * phi, 0, a), (a, b * phi, 0))], float)
E = [(i, j) for i, j in itertools.combinations(range(12), 2) if abs(np.linalg.norm(I[i] - I[j]) - 2) < 1e-9]
assert len(E) == 30
opp = lambda i: int(np.argmin(np.linalg.norm(I + I[i], axis=1)))
rects, seen = [], set()
for i, j in E:
    key = frozenset((i, j, opp(i), opp(j)))
    if key in seen: continue
    seen.add(key); rects.append([i, j, opp(i), opp(j)])            # cyclic order i, j, -i, -j
assert len(rects) == 15
cover = {e: 0 for e in E}
for r in rects:
    P = I[r]; s = sorted(np.linalg.norm(P[k] - P[(k + 1) % 4]) for k in range(4))
    assert np.allclose(s, [2, 2, 2 * phi, 2 * phi]), s                 # golden rectangle 2 x 2 phi
    assert abs(np.linalg.det(P[:3])) < 1e-9                           # through the centre
    for a, b in ((r[0], r[1]), (r[2], r[3])): cover[tuple(sorted((a, b)))] += 1
assert all(v == 1 for v in cover.values())                             # every edge is the short side of exactly one rectangle
nrm = [np.cross(I[r[1]] - I[r[0]], I[r[2]] - I[r[0]]) for r in rects]; nrm = [n / np.linalg.norm(n) for n in nrm]
trip, used = [], set()
for a in range(15):
    if a in used: continue
    t = [a] + [b for b in range(15) if b != a and abs(nrm[a] @ nrm[b]) < 1e-9]
    assert len(t) == 3; trip.append(t); used |= set(t)
assert len(trip) == 5 and len(used) == 15
coord = next(k for k, t in enumerate(trip) if all(max(abs(nrm[x])) > 1 - 1e-9 for x in t))
trip.insert(0, trip.pop(coord))                                        # the coordinate triple first
KIND = ['#d6b46a', '#9c7448', '#7f93a8', '#c99e95', '#8f8a80']
BLU, EDGE = '#3a70cd', '#2b261e'
V = np.round(I, 9).tolist()
def plates(idx, col):
    t, c, tb = [], [], []
    for x in idx:
        r = rects[x]; t += [[r[0], r[1], r[2]], [r[0], r[2], r[3]]]; c += [col[x]] * 2
        tb += [[r[k], r[(k + 1) % 4], EDGE, None] for k in range(4)]
    return {'v': V, 't': t, 'c': c, 'a': 1.0, 'tubes': tb, 'rad': 0.0035, 'balls': []}
col = {x: KIND[k] for k, t in enumerate(trip) for x in t}
FI = [list(f) for f in itertools.combinations(range(12), 3) if all(tuple(sorted(p)) in cover for p in itertools.combinations(f, 2))]
assert len(FI) == 20
ico_glass = {'v': V, 't': FI, 'c': [BLU] * 20, 'a': 0.16, 'tubes': [[a, b, BLU, None] for a, b in E], 'rad': 0.003, 'balls': []}
ico_edges = {'v': V, 't': [], 'c': [], 'a': 1.0, 'tubes': [[a, b, BLU, None] for a, b in E], 'rad': 0.003, 'balls': []}
DIR = np.array([0.30, 0.45, 0.84]); DIR /= np.linalg.norm(DIR); Ecam = 1.12 * np.linalg.norm(I[0])
scenes = [{'E': Ecam, 'dir': DIR.tolist(), 'parts': [plates(trip[0], col), ico_glass]},
          {'E': Ecam, 'dir': DIR.tolist(), 'parts': [plates(range(15), col), ico_edges]}]
scenes += [{'E': Ecam, 'dir': DIR.tolist(), 'parts': [plates(t, col), ico_edges]} for t in trip]
write(os.path.join(OUT, 'pacioli15.html'), scenes)
print('rectangles 15, edges covered 30, triples 5, scenes', len(scenes))
print('FINAL ok' if len(scenes) == 7 and os.path.exists(os.path.join(OUT, 'pacioli15.html')) else 'FINAL FAIL')
