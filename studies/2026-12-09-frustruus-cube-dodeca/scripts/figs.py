# DICTO · dictospheres.com — scenes for the Frustruus (cube, dodecahedron) card (house three.js renderer, 2026-12-04-ekp-vacuus render3d.py;
# part helpers of 2026-12-08-lattice-cell-figures common.py). App colours only for the solids they stand for: dodecahedron violet
# (see-through), cube green. Rooms, layers and plane kinds are labels: neutral palette. With Claude (Anthropic).
# Scenes: 0 the six roofs as Frustruus parts, cut into 24 rooms; 1 the roof slider at h = 1/4, 1/φ, 1; 2 the tension map;
# 3–8 the five-cube depth layers k = 0 … 5, parts pulled apart from the centre. Writes renders/html/frustruus.html.
import os, sys, json
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, HERE)
sys.path.insert(0, os.path.join(HERE, '..', '..', '2026-12-08-lattice-cell-figures', 'scripts'))
sys.path.insert(0, os.path.join(HERE, '..', '..', '2026-12-09-roof-paths', 'scripts'))
from common import poly_part, frame, write
from qs import *
import geom as RG
OUT = os.path.join(HERE, '..', 'renders', 'html'); os.makedirs(OUT, exist_ok=True)
VIOLET, VIOLET_E, GREEN, INK = '#8a5cc4', '#6a4a96', '#488e48', '#2b261e'
ROOM = ['#d6b46a', '#9c7448']                                     # two neutral tones, alternating rooms
LAYER = ['#e3d3b8', '#c99e95', '#d6b46a', '#9c7448', '#7f93a8', '#5f6f86']   # k = 0 … 5, neutral label palette
SHARED, ICO = '#d08a5c', '#7f93a8'                                 # tension map: shared with the cube / icosahedral-only
ok = True

D, DF = dodeca_cell(); V = np.array([fl(v) for v in DODECA_V])
FD = [[DODECA_V.index(p) for p in P] for _, P in D.faces]
def dodeca(alpha=0.12, rad=0.0018, scale=1.0, shift=(0, 0, 0)):
    return poly_part(V * scale + np.array(shift), FD, VIOLET, alpha, rad, edge_col=VIOLET_E)
CE = [(i, j) for i in range(8) for j in range(i + 1, 8) if abs(np.linalg.norm(V[i] - V[j]) - 2) < 1e-9]
def cube_edges(rad=0.003, shift=(0, 0, 0)):
    return {'v': (V[:8] + np.array(shift)).round(6).tolist(), 't': [], 'c': [], 'a': 1.0, 'tubes': [[a, b, GREEN, None] for a, b in CE], 'rad': rad, 'balls': []}

def merged(cells, col, shift, alpha=1.0, rad=0.0025):
    """cells (lists of float face polygons) as one solid: faces shared inside the group dropped; edges drawn only between faces of
    different planes (so the mirror cuts inside a flat face stay invisible)."""
    cnt = {}
    for F in cells:
        for P in F: cnt[frozenset(tuple(np.round(p, 7)) for p in P)] = cnt.get(frozenset(tuple(np.round(p, 7)) for p in P), 0) + 1
    pts, idx, tris, emap = [], {}, [], {}
    C0 = np.mean([p for F in cells for P in F for p in P], 0)
    def vid(p):
        k = tuple(np.round(p, 7))
        if k not in idx: idx[k] = len(pts); pts.append(np.array(p) + shift)
        return idx[k]
    for F in cells:
        for P in F:
            if cnt[frozenset(tuple(np.round(p, 7)) for p in P)] > 1: continue
            P = np.array(P); n = np.cross(P[1] - P[0], P[2] - P[0]); n /= np.linalg.norm(n)
            if n @ (P.mean(0) - C0) < 0: n = -n
            pk = tuple(np.round(n, 5)) + (round(float(n @ P[0]), 5),)
            ids = [vid(p) for p in P]
            for a, b in zip(ids[1:-1], ids[2:]): tris.append([ids[0], a, b])
            for i in range(len(ids)):
                e = tuple(sorted((ids[i], ids[(i + 1) % len(ids)]))); emap.setdefault(e, []).append(pk)
    E = [e for e, ns in emap.items() if len(set(ns)) > 1]
    return {'v': np.round(pts, 6).tolist(), 't': tris, 'c': [col] * len(tris), 'a': alpha, 'tubes': [[a, b, INK, None] for a, b in E], 'rad': rad, 'balls': []}

sc = []
VIEW = np.array([0.42, 0.55, 1.0]); VIEW /= np.linalg.norm(VIEW)
# ---- 0: the six roofs (Frustruus parts) cut by the three shared mirrors into 24 rooms; pulled out along their axes
cubeP = [(('C', k, s), tuple(QS(s) if i == k else ZERO for i in range(3)), ONE) for k in range(3) for s in (1, -1)]
mirP = [(('M', k), tuple(ONE if i == k else ZERO for i in range(3)), ZERO) for k in range(3)]
cells = arrangement([D], cubeP + mirP)
parts = []
for c in cells:
    hs = dict(c.hs)
    out = [pid for pid, sd in c.hs if pid[0] == 'C' and sd > 0]
    if not out: continue
    k, s = out[0][1], out[0][2]; cen = np.array(fl(c.centroid_pt()))
    o = [i for i in range(3) if i != k]; tone = ROOM[int((cen[o[0]] > 0) == (cen[o[1]] > 0))]
    sh = np.zeros(3); sh[k] = 0.42 * s
    parts.append(merged([[[fl(p) for p in P] for _, P in c.faces]], tone, sh))
ok &= len(parts) == 24
inner = poly_part(V[:8], [[0, 1, 3, 2], [4, 6, 7, 5], [0, 4, 5, 1], [2, 3, 7, 6], [0, 2, 6, 4], [1, 5, 7, 3]], GREEN, 0.55, 0.003, edge_col='#2f6a2f')
allp = np.vstack([V * 1.25])
E0, d0 = frame(allp, VIEW, 1.12)
sc.append({'E': E0, 'dir': d0, 'parts': [inner] + parts})
# ---- 1: the roof slider: h = 1/4, 1/φ, 1 (only 1/φ is the regular dodecahedron, violet; the others neutral)
def slider_pts(h):
    P = [[x, y, z] for x in (1, -1) for y in (1, -1) for z in (1, -1)]
    for k in range(3):
        for s in (1, -1):
            for a in (1 - h * h, -(1 - h * h)):
                p = [0.0, 0.0, 0.0]; p[k] = s * (1 + h); p[(k + 1) % 3] = a; P.append(p)
    return np.unique(np.round(P, 12), axis=0)
def hull_faces(P):
    """convex hull with coplanar triangles merged into polygons (corners in order)"""
    from scipy.spatial import ConvexHull
    H = ConvexHull(P); planes = {}
    for eq in H.equations:
        planes.setdefault(tuple(np.round(eq, 9)), eq)
    F = []
    for eq in planes.values():
        on = [i for i in range(len(P)) if abs(P[i] @ eq[:3] + eq[3]) < 1e-9]
        c = P[on].mean(0); u = P[on[0]] - c; u /= np.linalg.norm(u); w = np.cross(eq[:3], u)
        on.sort(key=lambda i: np.arctan2((P[i] - c) @ w, (P[i] - c) @ u)); F.append(on)
    return P, F
row = []
for hv, dx in ((RG.mp.mpf(1) / 4, -4.6), (1 / RG.PHI, 0.0), (RG.mp.mpf(1), 4.6)):
    P, FF = hull_faces(slider_pts(float(hv))); sh = np.array([dx, 0, 0])
    col, ecol = (VIOLET, VIOLET_E) if abs(float(hv) - float(1 / RG.PHI)) < 1e-12 else ('#d6b46a', INK)
    row.append(poly_part(P + sh, FF, col, 0.45, 0.004, edge_col=ecol)); row.append(cube_edges(0.0045, sh))
DS = np.array([0.18, 0.32, 1.0]); DS /= np.linalg.norm(DS)
sc.append({'E': 7.0, 'dir': DS.tolist(), 'parts': row})
# ---- 2: the tension map: shared planes as discs (3 coordinate mirrors, 4 central hexagons ⟂ cube diagonals), icosahedral-only planes
#          as outlines (12 mirrors, 6 central hexagons), the axes as rods: 4 shared three-fold, 6 five-fold (icosahedral-only)
def section(n, d):
    a, b = split(D, 'x', n, d); return [fl(p) for p in [P for pid, P in a.faces if pid == 'x'][0]]
G = group_Ih()
def dk(n):
    f = next(x for x in n if x != 0); return key(tuple(x / f for x in n))
mir = {}; ax3 = {}; ax5 = {}
I3 = tuple(tuple(ONE if i == j else ZERO for j in range(3)) for i in range(3))
for M in G:
    tr = mat_tr(M)
    if mat_det(M) == -1 and tr == 1:
        A = [[I3[i][j] - M[i][j] for j in range(3)] for i in range(3)]
        n = next(tuple(A[i][j] for i in range(3)) for j in range(3) if any(A[i][j] != 0 for i in range(3))); mir.setdefault(dk(n), n)
    if mat_det(M) == 1 and tr in (QS(0), PHI):
        A = [[M[i][j] + M[j][i] - (tr - 1) * I3[i][j] for j in range(3)] for i in range(3)]
        n = next(tuple(A[i][j] for i in range(3)) for j in range(3) if any(A[i][j] != 0 for i in range(3)))
        (ax3 if tr == QS(0) else ax5).setdefault(dk(n), n)
def is_coord(n): return sum(x != 0 for x in n) == 1
def is_diag(n): return all(x != 0 for x in n) and len({abs(x) for x in n}) == 1
tp = [dodeca(0.07, 0.0015), cube_edges(0.0032)]
def loop(P, col, rad):
    P = np.asarray(P); m = len(P); return {'v': P.round(6).tolist(), 't': [], 'c': [], 'a': 1.0, 'tubes': [[i, (i + 1) % m, col, None] for i in range(m)], 'rad': rad, 'balls': []}
def disc(P, col, a):
    P = np.asarray(P); return poly_part(P, [list(range(len(P)))], col, a, 0.0, edges=False)
for n in mir.values():
    P = section(n, ZERO)
    if is_coord(n): tp += [disc(P, SHARED, 0.42), loop(P, SHARED, 0.0035)]
    else: tp.append(loop(P, ICO, 0.0022))
for n in ax3.values():
    P = section(n, ZERO); u = np.array(fl(n)); u /= np.linalg.norm(u)
    if is_diag(n):
        tp += [disc(P, SHARED, 0.34), loop(P, SHARED, 0.0035),
               {'v': [(-u * 2.25).tolist(), (u * 2.25).tolist()], 't': [], 'c': [], 'a': 1.0, 'tubes': [[0, 1, SHARED, None]], 'rad': 0.005, 'balls': []}]
    else: tp.append(loop(P, ICO, 0.0022))
for n in ax5.values():
    u = np.array(fl(n)); u /= np.linalg.norm(u)
    tp.append({'v': [(-u * 2.25).tolist(), (u * 2.25).tolist()], 't': [], 'c': [], 'a': 1.0, 'tubes': [[0, 1, ICO, None]], 'rad': 0.005, 'balls': []})
ok &= len(mir) == 15 and len(ax3) == 10 and len(ax5) == 6
E2, d2 = frame(V * 1.3, VIEW, 1.08)
sc.append({'E': E2, 'dir': d2, 'parts': tp})
# ---- 3–8: the five-cube depth layers, parts pulled apart from the centre
cl = json.load(open(os.path.join(HERE, '..', 'logs', 'cells-cubes.json')))
for k in range(6):
    grp = {}
    for c in cl:
        if c['k'] == k: grp.setdefault(c['part'], []).append(c['faces'])
    ps = []
    for pid, cs in grp.items():
        cen = np.mean([np.mean(np.array(P), 0) for F in cs for P in F], 0)
        ps.append(merged(cs, LAYER[k], cen * (0.42 if len(grp) > 1 else 0.0)))
    Ek, dk_ = frame(V * (1.45 if k < 5 else 1.0), VIEW, 1.08)
    sc.append({'E': Ek, 'dir': dk_, 'parts': ps + ([dodeca(0.05, 0.0012)] if k == 5 else [])})
    print(f'layer k = {k}: {len(grp)} parts drawn')
write(os.path.join(OUT, 'frustruus.html'), sc)
print('scenes', len(sc)); print('FINAL ok' if ok and len(sc) == 9 else 'FINAL FAIL')
