# DICTO · dictospheres.com — the partial Vacuus of the cell's dodecahedron, for #8 (DICTO 8 Dec 2026: "2", "that's what I was
# expecting to see new"). Each face dug in as a pentagonal pit whose tip lies on the face's axis at a fraction t of the face's distance
# from the centre (#123's Vacuus-Solid (dodecahedron, t); study 2026-11-25-partial-vacuus): t = 1 the dodecahedron; the three special
# depths, where every pit wall lies in a face plane of one solid (sqrt5/3: deltoidal hexecontahedron; 5 - 2 sqrt5: icosahedron, the
# excavated dodecahedron, whose tips are the cell's icosahedron corners; (10 - 3 sqrt5)/11: triakis icosahedron); t = 0 the Vacuus
# (the fins from the centre to every edge). Asserted here (floats, from the exact-derived geometry.json): at t = 5 - 2 sqrt5 the 12 tips
# are the 12 icosahedron corners and all 90 edges are equal. House renderer (render3d.py). With Claude (Anthropic).
import os, sys, json
import numpy as np
from scipy.spatial import ConvexHull
HERE = os.path.dirname(os.path.abspath(__file__)); OUT = os.path.join(HERE, '..', 'html'); os.makedirs(OUT, exist_ok=True)
sys.path.insert(0, HERE)
from render3d import write
G = json.load(open(os.path.join(HERE, '..', '..', 'data', 'geometry.json')))
D, I = np.array(G['D']), np.array(G['I'])
VIO, BLU, EDGE = '#8a5cc4', '#3a70cd', '#2b261e'
r5 = 5 ** 0.5
T = [('1', 1.0), ('√5/3', r5 / 3), ('5 − 2√5', 5 - 2 * r5), ('(10 − 3√5)/11', (10 - 3 * r5) / 11), ('0', 0.0)]
h = ConvexHull(D); faces = {}
for s, eq in zip(h.simplices, h.equations): faces.setdefault(tuple(np.round(eq, 7)), set()).update(s)
F = []
for k, vs in faces.items():
    vs = list(vs); c = D[vs].mean(0); n = np.array(k[:3]); u = D[vs[0]] - c; u /= np.linalg.norm(u); w = np.cross(n, u)
    F.append((c, [vs[i] for i in np.argsort([np.arctan2((D[v] - c) @ w, (D[v] - c) @ u) for v in vs])]))
assert len(F) == 12 and all(len(f) == 5 for _, f in F)
def pits(t):
    P = [p for p in D]; tris = []; E = set()
    for c, f in F:
        if t == 1.0:
            tris += [[f[0], f[i], f[i + 1]] for i in (1, 2, 3)]; E |= {tuple(sorted((f[i], f[(i + 1) % 5]))) for i in range(5)}; continue
        P.append(t * c); a = len(P) - 1
        for i in range(5):
            tris.append([f[i], f[(i + 1) % 5], a]); E |= {tuple(sorted((f[i], f[(i + 1) % 5]))), (min(f[i], a), max(f[i], a))}
    P = np.array(P)
    out = []
    for tr in tris:                                                     # orient faces outward from the hull centre side of each pit
        A, B, C = P[tr]; n = np.cross(B - A, C - A)
        out.append(tr if n @ ((A + B + C) / 3) > 0 or t == 0.0 else [tr[0], tr[2], tr[1]])
    return P, out, sorted(E)
P, X, E = pits(5 - 2 * r5)
tips = P[20:]
assert all(np.min(np.linalg.norm(I - q, axis=1)) < 1e-9 for q in tips)                    # tips = the cell's icosahedron corners
assert len(E) == 90 and len({round(float(np.linalg.norm(P[a] - P[b])), 9) for a, b in E}) == 1   # 90 equal edges
def mesh(P, tris, col, alpha, edges, rad=0.0045):
    return {'v': np.round(P, 9).tolist(), 't': [[int(i) for i in t] for t in tris], 'c': [col] * len(tris), 'a': alpha,
            'tubes': [[int(a), int(b), EDGE, None] for a, b in edges], 'rad': rad, 'balls': []}
DIR = np.array([0.36, 0.30, 0.88]); DIR /= np.linalg.norm(DIR)
x = np.cross([0, 1, 0], DIR); x /= np.linalg.norm(x); y = np.cross(DIR, x)
E0 = float(max(np.abs(D @ x).max(), np.abs(D @ y).max()) * 1.10)
scenes = []
for lab, t in T:
    P, X, E = pits(t)
    parts = [mesh(P, X, VIO, 0.32 if t == 0.0 else 1.0, E)]
    scenes.append({'E': E0, 'dir': DIR.tolist(), 'parts': parts})
write(os.path.join(OUT, 'partial_vacuus.html'), scenes)
print('scenes', len(scenes), '; t = 5 - 2 sqrt5: tips = icosahedron corners, 90 equal edges')
print('FINAL ok' if len(scenes) == 5 else 'FINAL FAIL')
