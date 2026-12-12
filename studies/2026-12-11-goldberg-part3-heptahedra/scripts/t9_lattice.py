"""7-IX: translations of a grown patch (13 Dec 2026; with Claude (Anthropic)). A translation counts when every tile whose
centre stays inside radius R - 1 after the shift lands on a tile of the same chirality and turn. Usage: python t9_lattice.py pkl R"""
import sys, pickle, math, itertools
import numpy as np
d = pickle.load(open(sys.argv[1], 'rb')); R = float(sys.argv[2])
T = [(np.array(V), L, c) for V, L, c in d['tiles']]
def turn(V): e = V[1] - V[0]; return math.atan2(e[1], e[0]) % (2 * math.pi)
cent = [(V.mean(0), c, turn(V)) for V, L, c in T]
def same(t1, t2): return abs(((t1 - t2 + math.pi) % (2 * math.pi)) - math.pi) < 1e-6
def maps(tv):
    n = 0
    for x, c, t in cent:
        y = x + tv
        if np.linalg.norm(x) > R - 1 or np.linalg.norm(y) > R - 1: continue
        if not any(np.linalg.norm(y - z) < 1e-5 and c == c2 and same(t, t2) for z, c2, t2 in cent): return False
        n += 1
    return n >= 6
trans = []
for (a, b) in itertools.permutations(range(len(cent)), 2):
    xa, ca, ta = cent[a]; xb, cb, tb = cent[b]
    if ca != cb or not same(ta, tb) or np.linalg.norm(xa) > 2: continue
    tv = xb - xa
    if np.linalg.norm(tv) < R and not any(np.linalg.norm(tv - u) < 1e-6 for u in trans) and maps(tv): trans.append(tv)
trans.sort(key=lambda v: np.linalg.norm(v))
print('tiles', len(T), 'mirror', sum(1 for _, _, c in T if c < 0), 'translations', len(trans), [np.round(v, 4).tolist() for v in trans[:5]])
from shapely.geometry import Polygon
if len(trans) >= 2:
    a = trans[0]; b = next(v for v in trans if abs(a[0] * v[1] - a[1] * v[0]) > 1e-6)
    ratio = abs(a[0] * b[1] - a[1] * b[0]) / Polygon(T[0][0]).area
    print('cell area / tile area', round(ratio, 6))
else: ratio = None; print('no lattice')
# half-turns: x -> c - x maps each tile to one of the same chirality turned by pi
def maps_rot(cv):
    n = 0
    for x, c, t in cent:
        y = cv - x
        if np.linalg.norm(x) > R - 1 or np.linalg.norm(y) > R - 1: continue
        if not any(np.linalg.norm(y - z) < 1e-5 and c == c2 and same(t + math.pi, t2) for z, c2, t2 in cent): return False
        n += 1
    return n >= 6
rots = []
for (a, b) in itertools.product(range(len(cent)), repeat=2):
    xa, ca, ta = cent[a]; xb, cb, tb = cent[b]
    if ca != cb or not same(ta + math.pi, tb) or np.linalg.norm(xa) > 2: continue
    cv = xa + xb
    if np.linalg.norm(cv) < 4 and not any(np.linalg.norm(cv - u) < 1e-6 for u in rots) and maps_rot(cv): rots.append(cv)
print('half-turn centres (as 2 x centre) found:', len(rots))
# tile classes under translations + half-turns: orbits of the tiles near the origin
G = [(1, v) for v in trans] + [(-1, v) for v in rots]
near = [i for i, (x, c, t) in enumerate(cent) if np.linalg.norm(x) < 2.5]
cls = []
for i in near:
    xi, ci, ti = cent[i]
    for k, j in enumerate(cls):
        xj, cj, tj = cent[j]
        if ci == cj and any(np.linalg.norm(s * xj + v - xi) < 1e-5 or np.linalg.norm(s * xj + v - xi) < 1e-5 for s, v in G + [(1, np.zeros(2))]): break
    else: cls.append(i)
print('tile classes among the tiles near the centre (upper bound on the orbit count):', len(cls))
ok = ratio is not None and abs(ratio - 6) < 1e-6 and len(rots) > 0 and len(cls) == 3
print('FINAL ' + ('ok (6 tiles per cell, half-turns, 3 classes)' if ok else 'FAIL'))
