# DICTO · dictospheres.com — keyed stackings entry (DICTO 9 Dec 2026 "all ok go ahead"): exact data of the two close-packed cells
# (RD, TRD) in the common frame of the entry, and a replay of the Lean census algorithm (must give 1368 / 936 / 432 as exact_key.py).
# With Claude (Anthropic).
# Frame: real point (x, sqrt3 y, sqrt(2/3) z); metric G = diag(1, 3, 2/3). Positions A (0,0), B (1/2,1/6), C (1,1/3);
# lattice a1 = (1,0), a2 = (1/2,1/2); layer i at z = i. From cpx.py coordinates (u, v, k): x = u + v/2, y = v/2, z = k.
import sys, os, itertools, json
from fractions import Fraction as Fr
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), '../../2026-12-08-metal-additions/scripts'))
import cpx
G = (Fr(1), Fr(3), Fr(2, 3))
def tr(p): return (p[0] + p[1] / 2, p[1] / 2, p[2])
def gdot(p, q): return sum(G[i] * p[i] * q[i] for i in range(3))
def sub(p, q): return tuple(a - b for a, b in zip(p, q))
def add(p, q): return tuple(a + b for a, b in zip(p, q))
def cross(p, q): return (p[1] * q[2] - p[2] * q[1], p[2] * q[0] - p[0] * q[2], p[0] * q[1] - p[1] * q[0])
def dot(p, q): return sum(a * b for a, b in zip(p, q))
def mv(M, p): return tuple(sum(M[i][j] * p[j] for j in range(3)) for i in range(3))

def proto(kind):
    c = cpx.prototype(kind)
    corners = [tr(x) for x in c['corners']]
    faces = []
    for w, f in c['faces']:
        idx = [corners.index(tr(x)) for x in f]
        faces.append({'nu': tr(w), 'idx': idx})
    return corners, faces

def classify(kind, corners, faces):
    for d in faces:
        P = [corners[i] for i in d['idx']]
        if d['nu'][2] == 0:
            d['cls'] = 'rdIn' if kind == 'RD' else 'trdIn'
        else:
            d['cls'] = 'btw'
            ks = [abs(p[2]) for p in P]; d['dot'] = ks.index(max(ks)); assert ks.count(max(ks)) == 1
        if d['cls'] == 'rdIn':
            dk = [abs(P[(i + 1) % 4][2] - P[i][2]) for i in range(4)]; m = max(dk)
            d['edges'] = [i for i in range(4) if dk[i] == m]; assert len(d['edges']) == 2
    return faces

DATA = {}
for kind in ('RD', 'TRD'):
    C, F = proto(kind); F = classify(kind, C, F)
    # checks: each face lies on the bisector of 0 and nu; 0 strictly inside
    for d in F:
        nu = d['nu']
        assert all(2 * gdot(nu, C[i]) == gdot(nu, nu) for i in d['idx'])
        assert all(2 * gdot(nu, c) <= gdot(nu, nu) for c in C)
    DATA[kind] = (C, F)
    print(kind, len(C), 'corners', len(F), 'faces', [d['cls'] for d in F])
json.dump({k: {'corners': [[str(x) for x in c] for c in v[0]], 'faces': v[1]} for k, v in DATA.items()},
          open(os.path.join(os.path.dirname(os.path.abspath(__file__)), '../data/metal_cells.json'), 'w'), default=str, indent=0)
