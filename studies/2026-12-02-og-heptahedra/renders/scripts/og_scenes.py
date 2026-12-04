# DICTO · dictospheres.com — scenes for the Ogdoecontahedron figure of #126 Version 3 (Section 6): the solid, its body of 360
# heptahedra (centre, face centre, two ends of an edge; three outer corners cut at a third), and the body pulled apart face by face.
# House three.js renderer (render3d.py and shots.mjs copied unchanged from the #126 v2 Goldberg renders, which copied them from the
# Amber-Ammann study, the #118 v2 gold standard). Geometry: og.json (app shape DICTO_SC_OGDOECONTAHEDRON) as in og_pieces.py.
# Colours: the Ogdoecontahedron is not a Platonic solid, so neutrals: the solid sand; hexagon pieces slate, kite pieces taupe.
# Checks (asserted): 80 faces (20 hexagons, 60 kites), 360 pieces (120 from hexagons, 240 from kites), every piece has 7 faces
# (3 triangles, 3 pentagons, 1 hexagon) and 10 corners, body volume = 8/9 of the solid (to 1e-9).  With Claude (Anthropic).
import os, sys, json, math, collections
import numpy as np
from scipy.spatial import ConvexHull
H = os.path.dirname(os.path.abspath(__file__)); OUT = os.path.join(H, '..', 'html'); os.makedirs(OUT, exist_ok=True)
sys.path.insert(0, H)
from render3d import write
D = json.load(open(os.path.join(H, '..', '..', 'og.json'))); V = np.array(D['vertices'], float); F = D['faces']
O = V.mean(0); assert np.allclose(O, 0, atol=1e-9)
SAND, SLATE, TAUPE, EDGE = '#d9c7a1', '#7f93a8', '#8f7f6e', '#2b261e'
assert len(F) == 80 and collections.Counter(len(f) for f in F) == {6: 20, 4: 60}
unit = lambda v: np.asarray(v, float) / np.linalg.norm(v)

def poly_faces(P):
    """convex polytope of points P: faces as ordered corner lists (coplanar hull triangles merged)"""
    h = ConvexHull(P); groups = collections.OrderedDict()
    for s, eq in zip(h.simplices, h.equations):
        k = tuple(np.round(eq, 7)); groups.setdefault(k, set()).update(int(i) for i in s)
    faces = []
    for eq, ids in groups.items():
        n = np.array(eq[:3]); ids = list(ids); c = P[ids].mean(0)
        u = unit(P[ids[0]] - c); w = np.cross(n, u)
        ids.sort(key=lambda i: math.atan2((P[i] - c) @ w, (P[i] - c) @ u)); faces.append(ids)
    return faces, h.volume

def part(P, faces, col, rad=0.0032, alpha=1.0):
    tris, E = [], set()
    for f in faces:
        for a, b in zip(f[1:-1], f[2:]): tris.append([f[0], a, b])
        for a, b in zip(f, f[1:] + f[:1]): E.add((min(a, b), max(a, b)))
    return {'v': np.round(P, 6).tolist(), 't': tris, 'c': [col] * len(tris), 'a': alpha,
            'tubes': [[a, b, EDGE, None] for a, b in sorted(E)], 'rad': rad, 'balls': []}

BARY = [(0, 0, 0), (2/3, 0, 0), (0, 2/3, 0), (0, 0, 2/3), (2/3, 1/3, 0), (1/3, 2/3, 0), (2/3, 0, 1/3), (1/3, 0, 2/3), (0, 2/3, 1/3), (0, 1/3, 2/3)]
def hepta(A, B, C):
    return np.array([O + l1 * (A - O) + l2 * (B - O) + l3 * (C - O) for l1, l2, l3 in BARY])

pieces = []                                                   # (corners, faces, colour, face centre)
for f in F:
    P = V[f]; fc = P.mean(0); col = SLATE if len(f) == 6 else TAUPE
    for i in range(len(f)):
        Q = hepta(fc, P[i], P[(i + 1) % len(f)]); fs, vol = poly_faces(Q)
        assert len(Q) == 10 and sorted(len(x) for x in fs) == [3, 3, 3, 5, 5, 5, 6]
        pieces.append((Q, fs, col, fc, vol))
assert len(pieces) == 360 and sum(p[2] == SLATE for p in pieces) == 120
ogf, ogvol = poly_faces(V)
body = sum(p[4] for p in pieces); assert abs(body - 8 / 9 * ogvol) < 1e-9, (body, ogvol)
LOG = [f'Ogdoecontahedron: 80 faces (20 hexagons, 60 kites), volume {ogvol:.9f}; body 360 pieces (120 + 240), volume {body:.9f} = 8/9 of the solid',
       'every piece: 10 corners, 7 faces (3 triangles, 3 pentagons, 1 hexagon)']
DIR = unit((0.30, 0.42, 0.86))
def ext(parts, pad=1.06):
    x = np.cross([0, 1, 0], DIR); x /= np.linalg.norm(x); y = np.cross(DIR, x)
    pts = np.vstack([np.array(p['v']) for p in parts]); return float(max(np.abs(pts @ x).max(), np.abs(pts @ y).max()) * pad)
# the solid: hexagons and kites in one colour (the figure's subject), merged hull faces
solid = part(V, [f for f in F], SAND, rad=0.0030)
bodyparts = [part(Q, fs, col) for Q, fs, col, fc, _ in pieces]
PULL = 0.55
pulled = [part(Q + PULL * fc, fs, col, rad=0.0026) for Q, fs, col, fc, _ in pieces]
E1 = max(ext([solid]), ext(bodyparts))
scenes = [{'E': E1, 'dir': DIR.tolist(), 'parts': [solid]}, {'E': E1, 'dir': DIR.tolist(), 'parts': bodyparts},
          {'E': ext(pulled), 'dir': DIR.tolist(), 'parts': pulled}]
LOG.append(f'camera direction {np.round(DIR, 4).tolist()}, up y; panels 1 and 2 at the same scale; panel 3 pulled apart by {PULL} x face centre')
write(os.path.join(OUT, 'og.html'), scenes)
json.dump({'pieces': 360, 'hex': 120, 'kite': 240}, open(os.path.join(OUT, 'info.json'), 'w'))
ok = len(pieces) == 360 and abs(body - 8 / 9 * ogvol) < 1e-9 and os.path.exists(os.path.join(OUT, 'og.html'))
fin = 'FINAL ok' if ok else 'FINAL FAIL'
open(os.path.join(H, 'og_scenes.log'), 'w').write('\n'.join(LOG) + '\n' + fin + '\n'); print('\n'.join(LOG)); print(fin)
