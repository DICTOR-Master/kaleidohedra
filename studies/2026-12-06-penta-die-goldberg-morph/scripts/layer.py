#!/usr/bin/env python3
"""The layer of 72 cells between the Penta-die and GP(2,1): 60 Scutoid-Frusta and 12 frusta (6 Dec 2026). With Claude (Anthropic).

Construction: the surfaces of the morph (data/morph_samples.json formulas, rebuilt here) stacked radially,
level k = 0..K (K = 10): the solid P(t_k), t_k = k/K, scaled by r_k = 1 + 0.6 t_k. Level 0 is the Penta-die (r = 1), level K
the canonical GP(2,1) scaled by 1.6. Every level carries the same 140 corner labels (GP(2,1) corner triples); on the
Penta-die the two corners of each new edge coincide. Cell i (one per face) is bounded by its face on level 0 (inner end),
its face on level K (outer end) and, for each side a-b of the face, the strip of quadrilaterals a_k b_k b_k+1 a_k+1, each
split into four triangles from its centre (the mean of its corners: a geometric rule, so the same split for both cells
sharing the strip and the same in every image under the symmetry, so the cells fit together exactly as a complex of triangles). Triangles of zero area
(where the new edge has length 0 on the Penta-die) are dropped.
Checks: each level lies strictly inside the next; each cell's boundary is a closed oriented surface (every edge in exactly
two triangles, opposite directions); cell volumes positive and summing to vol(outer) - vol(inner); 4000 random points of
the layer each lie in exactly one cell (winding numbers by solid angle; a numerical control); counts: inner end 5 corners
and outer end 6 for the 60 Scutoid-Frusta, 5 and 5 for the 12 frusta; contacts along edges 180 on the inner surface, 210 on
the outer, the 30 new ones each between two cells that met only at a point (a degree-4 corner of the die) on the inner surface.
-> data/scutoid_frusta_layer.json
"""
import sys, json, numpy as np
sys.path.insert(0, 'scripts')
from common import *
ok = True
def check(cond, msg):
    global ok
    ok &= bool(cond); print(('  ok   ' if cond else '  FAIL ') + msg)
M = json.load(open('data/morph_samples.json'))
p0, p1 = np.array(M['params_at']['t0']), np.array(M['params_at']['t1'])
T21 = [tuple(x) for x in M['corner_triples_plus']]; F21 = M['faces_plus']
K, THICK = 10, 0.6
levels = []
for k in range(K + 1):
    t = k / K; p = p0 + t * (p1 - p0); N = normals(p[0], p[1]); H = np.r_[p[2] * np.ones(12), p[3] * np.ones(60)]
    r = 1 + THICK * t
    levels.append(dict(t=t, r=r, N=N, H=r * H, X=np.array([r * vertex(N, H, tr) for tr in T21])))
inside = all(((levels[k]['X'] @ levels[k + 1]['N'].T) < levels[k + 1]['H'][None, :] - 1e-6).all() for k in range(K))
check(inside, f'each of the {K + 1} levels lies strictly inside the next')
def tri_area(a, b, c): return np.linalg.norm(np.cross(b - a, c - a)) / 2
cells = []
for i, f in enumerate(F21):
    n = len(f); tris = []
    X0, XK = levels[0]['X'], levels[K]['X']
    # ends (fan triangulation; drop zero-area)
    for k in range(1, n - 1):
        a, b, c = XK[f[0]], XK[f[k]], XK[f[k + 1]]; tris.append((a, b, c, 'outer'))
    inner = [f[0]]
    for v in f[1:]:
        if np.linalg.norm(X0[v] - X0[inner[-1]]) > 1e-12: inner.append(v)
    if np.linalg.norm(X0[inner[-1]] - X0[inner[0]]) < 1e-12: inner.pop()
    for k in range(1, len(inner) - 1):
        a, b, c = X0[inner[0]], X0[inner[k]], X0[inner[k + 1]]; tris.append((a, c, b, 'inner'))
    for s in range(n):
        a, b = f[s], f[(s + 1) % n]; side = f'side{s}'
        for k in range(K):
            A0, B0, A1, B1 = levels[k]['X'][a], levels[k]['X'][b], levels[k + 1]['X'][a], levels[k + 1]['X'][b]
            Q = (A0 + B0 + A1 + B1) / 4                                       # centre of the quadrilateral
            cand = [(A0, B0, Q), (B0, B1, Q), (B1, A1, Q), (A1, A0, Q)]
            for tr in cand:
                if tri_area(*tr) > 1e-14: tris.append((*tr, side))
    cells.append(dict(face=i, inner=len(inner), outer=n, tris=tris))
# closed oriented surfaces
def key(p): return tuple(np.round(p, 9))
closed = True
for c in cells:
    E = {}
    for a, b, cc, _ in c['tris']:
        for x, y in ((a, b), (b, cc), (cc, a)):
            E[(key(x), key(y))] = E.get((key(x), key(y)), 0) + 1
    closed &= all(v == 1 and E.get((y, x), 0) == 1 for (x, y), v in E.items())
check(closed, 'every cell boundary is closed and consistently oriented (each edge twice, opposite directions)')
vol = lambda tris: sum(np.linalg.det(np.array([a, b, cc])) / 6 for a, b, cc, _ in tris)
for c in cells: c['volume'] = vol(c['tris'])
from scipy.spatial import ConvexHull
vin, vout = ConvexHull(levels[0]['X']).volume, ConvexHull(levels[K]['X']).volume
tot = sum(c['volume'] for c in cells)
check(min(c['volume'] for c in cells) > 0 and abs(tot - (vout - vin)) < 1e-10,
      f'cell volumes positive; sum {tot:.12f} = vol(outer) - vol(inner) = {vout - vin:.12f}')
# winding-number control
rng = np.random.default_rng(6)
def in_poly(P, N, H): return (P @ N.T <= H[None, :]).all(1)
pts = []
while len(pts) < 4000:
    q = rng.uniform(-1.9, 1.9, (20000, 3))
    m = in_poly(q, levels[K]['N'], levels[K]['H']) & ~in_poly(q, levels[0]['N'], levels[0]['H'] + 1e-9)
    pts += list(q[m])
pts = np.array(pts[:4000])
def winding(P, tris):
    A = np.array([t[0] for t in tris])[None] - P[:, None]; B = np.array([t[1] for t in tris])[None] - P[:, None]; C = np.array([t[2] for t in tris])[None] - P[:, None]
    a, b, c = (np.linalg.norm(Z, axis=2) for Z in (A, B, C))
    num = np.einsum('pti,pti->pt', A, np.cross(B, C))
    den = a * b * c + np.einsum('pti,pti->pt', A, B) * c + np.einsum('pti,pti->pt', B, C) * a + np.einsum('pti,pti->pt', C, A) * b
    return (2 * np.arctan2(num, den)).sum(1) / (4 * np.pi)
W = np.array([winding(pts, c['tris']) for c in cells])
cnt = (np.abs(W - 1) < 1e-6).sum(0); zero = (np.abs(W) < 1e-6).sum(0)
check((cnt == 1).all() and (zero == 71).all(), 'all 4000 random points of the layer lie in exactly one cell (winding 1 in one, 0 in the other 71)')
nSF = sum(1 for c in cells if (c['inner'], c['outer']) == (5, 6)); nF = sum(1 for c in cells if (c['inner'], c['outer']) == (5, 5))
check(nSF == 60 and nF == 12 and all((c['inner'], c['outer']) == (5, 5) for c in cells[:12]),
      '60 Scutoid-Frusta (pentagon on the Penta-die, hexagon on GP(2,1)) and 12 frusta (pentagon to pentagon: the regular faces)')
def contacts(X, F):
    E = {}
    for i, f in enumerate(F):
        g = [v for k, v in enumerate(f) if np.linalg.norm(X[v] - X[f[k - 1]]) > 1e-12]
        for k in range(len(g)):
            E.setdefault(frozenset((key(X[g[k]]), key(X[g[(k + 1) % len(g)]]))), set()).add(i)
    return {frozenset(s) for s in E.values()}
ci, co = contacts(levels[0]['X'], F21), contacts(levels[K]['X'], F21)
new = co - ci
check(len(ci) == 180 and len(co) == 210 and len(new) == 30 and ci < co,
      'cells in contact along an edge: 180 pairs on the Penta-die, 210 on GP(2,1); the 30 new pairs are the opposite pairs at the 30 degree-4 corners')
# twist of the frusta: angle between the inner and outer pentagon corners about the axis
ax = PENT[0]; f = F21[0]
def ang(P):
    e1 = un(np.cross(ax, [0.3, 0.1, 0.9])); e2 = np.cross(ax, e1)
    return np.degrees(np.arctan2(P @ e2, P @ e1))
tw = (ang(levels[K]['X'][f[0]]) - ang(levels[0]['X'][f[0]]) + 180) % 360 - 180
tw5 = (tw + 36) % 72 - 36
print(f'  frusta: outer pentagon turned {tw5:+.6f} degrees against the inner one about the five-fold axis (each of the 12 alike)')
SFv = cells[12]['volume']; Fv = cells[0]['volume']
check(np.ptp([c['volume'] for c in cells[12:]]) < 1e-12 and np.ptp([c['volume'] for c in cells[:12]]) < 1e-12,
      f'volumes: every Scutoid-Frustum {SFv:.10f}, every frustum {Fv:.10f} (the 60 alike, the 12 alike)')
out = dict(note='Layer between the Penta-die (r = 1) and the canonical GP(2,1) scaled by 1.6: morph surfaces at t = k/10 stacked radially (r = 1 + 0.6 t). '
                'Each cell: triangles (a, b, c, part), part = inner, outer, or sideN (strip along side N of the hexagon/pentagon). Cells 0-11 frusta, 12-71 Scutoid-Frusta.',
           K=K, thickness=THICK, frustum_twist_deg=float(tw5), volume_scutoid_frustum=SFv, volume_frustum=Fv,
           cells=[dict(face=c['face'], inner_corners=c['inner'], outer_corners=c['outer'], volume=c['volume'],
                       triangles=[[np.round(a, 10).tolist(), np.round(b, 10).tolist(), np.round(cc, 10).tolist(), s] for a, b, cc, s in c['tris']]) for c in cells])
json.dump(out, open('data/scutoid_frusta_layer.json', 'w'))
print('FINAL ok' if ok else 'FINAL FAIL')
