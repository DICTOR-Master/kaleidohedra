# DICTO · dictospheres.com — scenes for the skins pilot render (house three.js renderer render3d.py of 2026-12-04-ekp-vacuus, unchanged;
# mesh helpers and neutral label palette of 2026-12-08-lattice-cell-figures). Main case: the truncated-octahedron vessel, face edge
# 5 struts (TO-t5, 4.38 m across the squares at a = 0.31 m). Scene 0: the frame (struts) with see-through outer panels, one eighth cut
# away to show the empty core. Scene 1: the same eighth as solid units — A's heptahedra and node pieces — pulled apart round one
# corner of the vessel. Scene 2: the cube box n = 8 frame, same cut-away. Geometry from vessels.py (exact); floats only for drawing.
# With Claude (Anthropic).
import os, sys, itertools, importlib.util
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__)); STUDY = os.path.join(HERE, '..'); STUDIES = os.path.join(STUDY, '..')
spec = importlib.util.spec_from_file_location('lcf', os.path.join(STUDIES, '2026-12-08-lattice-cell-figures', 'scripts', 'common.py'))
lcf = importlib.util.module_from_spec(spec); spec.loader.exec_module(lcf)
from octet import *
OUT = os.path.join(STUDY, 'renders', 'html'); os.makedirs(OUT, exist_ok=True)
KIND = lcf.KIND; COL_T, COL_O, COL_N = KIND[0], KIND[2], KIND[1]
DIRV = np.array([0.62, 0.45, 0.64]); DIRV /= np.linalg.norm(DIRV)


def hull_faces(P):
    P = np.asarray(P, float); F = []; seen = set()
    for i, j, k in itertools.combinations(range(len(P)), 3):
        n = np.cross(P[j] - P[i], P[k] - P[i]); nn = np.linalg.norm(n)
        if nn < 1e-9: continue
        n /= nn; d = (P - P[i]) @ n
        if (d > 1e-9).any() and (d < -1e-9).any(): continue
        if (d > 1e-9).any(): n, d = -n, -d
        on = tuple(sorted(np.where(abs(d) < 1e-9)[0]))
        if on in seen: continue
        seen.add(on); c = P[list(on)].mean(0); u = P[on[0]] - c; w = np.cross(n, u)
        F.append(sorted(on, key=lambda t: np.arctan2((P[t] - c) @ w, (P[t] - c) @ u)))
    return F


def union_mesh(tets):
    """Boundary triangles of a union of small tetrahedra (faces not shared by two of them)."""
    cnt = {}
    for t in tets:
        for tri in itertools.combinations(t, 3): cnt[tuple(sorted(tri))] = cnt.get(tuple(sorted(tri)), 0) + 1
    tris = [tr for tr, c in cnt.items() if c == 1]
    V = sorted({v for tr in tris for v in tr}); ix = {v: i for i, v in enumerate(V)}
    cen = np.mean([np.array(v, float) for t in tets for v in t], 0)
    F = []
    for tr in tris:
        a, b, c = (np.array(v, float) for v in tr)
        f = [ix[v] for v in tr]
        if np.cross(b - a, c - a) @ (a - cen) < 0: f = [f[0], f[2], f[1]]
        F.append(f)
    return np.array(V, float) / S, F


def frame_part(skin, outer, inner, cen, keep, rad):
    struts = set()
    for pyr in skin:
        for a, b in itertools.combinations(pyr[2], 2): struts.add((min(a, b), max(a, b)))
    struts = [s for s in struts if keep(np.array(s[0], float) / S) and keep(np.array(s[1], float) / S)]
    V = sorted({v for s in struts for v in s}); ix = {v: i for i, v in enumerate(V)}
    part = {'v': (np.array(V, float) / S).round(6).tolist(), 't': [], 'c': [], 'a': 1.0,
            'tubes': [[ix[a], ix[b], '#3a332a', None] for a, b in struts], 'rad': rad, 'balls': []}
    # see-through outer panels (pyramid faces on the outer planes)
    pv, pt = [], []
    for pyr in skin:
        V4 = [pyr[1]] + list(pyr[2])
        for tri in itertools.combinations(V4, 3):
            if any(all(dot(n, X) == S * b for X in tri) for n, b in outer):
                P3 = np.array(tri, float) / S
                if not all(keep(x) for x in P3): continue
                k = len(pv); pv += P3.tolist(); pt.append([k, k + 1, k + 2])
    glass = {'v': np.round(pv, 6).tolist(), 't': pt, 'c': ['#cfc6b4'] * len(pt), 'a': 0.30, 'tubes': [], 'rad': rad, 'balls': []}
    return [part, glass], len(struts)


def scene(parts, pad=1.05):
    PP = np.vstack([np.array(p['v']) for p in parts if p['v']]); m = (PP.max(0) + PP.min(0)) / 2
    for p in parts:
        if p['v']: p['v'] = (np.array(p['v']) - m).round(6).tolist()
    PP = PP - m; E, d = lcf.frame(PP, DIRV, pad); return {'E': E, 'dir': d, 'parts': parts}


scenes = []
for name, c, p, q in [('TO-t5', (1, 0, 0), 10, 15), ('box-node-n8', (0, 0, 0), 9, None)]:
    outer, inner = vessel(c, p, q); skin, ncut = classify(pyramids(c, p), outer, inner); assert ncut == 0
    cc = np.array(c, float)
    cut = lambda x: not ((x - cc) > 0.01).all()                     # cut away the eighth x, y, z > centre
    parts, ns = frame_part(skin, outer, inner, cc, cut, 0.0016)
    print(name, 'struts drawn', ns)
    scenes.append(scene(parts))
    if name == 'TO-t5':
        # the pulled-apart corner sector: units with centroid within distance 3.2 of the vessel vertex (c + (0, 5, 10)) direction
        vtx = cc + np.array([0.0, 5.0, 10.0]); sel = []
        for pyr in skin:
            g = (np.array(pyr[1], float) + sum(np.array(v, float) for v in pyr[2])) / 4 / S
            if np.linalg.norm(g - vtx) < 3.2: sel.append(pyr)
        hp = []
        sc = np.mean([(np.array(pyr[1], float) + sum(np.array(v, float) for v in pyr[2])) / 4 / S for pyr in sel], 0)
        for pyr in sel:
            V = np.array(heptahedron(pyr), float) / S; F = hull_faces(V)
            g = V.mean(0); V = V + 0.55 * (g - sc)
            hp.append(lcf.poly_part(V, F, COL_T if pyr[0] == 'T' else COL_O, 1.0, 0.0012))
        corners, full = {}, {}
        for pyr in skin:
            for X in pyr[2]: full.setdefault(X, []).append(pyr)
        sset = set(sel)
        for X, pl in full.items():                     # whole node pieces only: every skin pyramid at X is in the sector
            if all(pp in sset for pp in pl): corners[X] = [corner(pp, X) for pp in pl]
        nparts = 0
        for X, tets in corners.items():
            V, F = union_mesh(tets); g = np.array(X, float) / S; V = V + 0.55 * (g - sc)
            hp.append(lcf.poly_part(V, F, COL_N, 1.0, 0.0012, edges=False)); nparts += 1
        print('sector heptahedra', len(sel), 'node pieces', nparts)
        scenes.append(scene(hp))
# scene 3: one vessel corner (TO-t5) at true size: nodes as rhombic dodecahedra (inradius 4 sqrt6 / 3 cm, hubs.py) with the bottle
# units leaving the face centres: 22 mm caps/necks from 25 mm to 56.3 mm from the node centre (the 60-degree body clearance, hubs.py),
# then the 65 mm body; coordinates in metres. The neck/shoulder length is DICTO's to confirm.
c = (1, 0, 0); outer, inner = vessel(c, 10, 15); skin, _ = classify(pyramids(c, 10), outer, inner)
u = 0.31 / np.sqrt(2); rin = 4 * np.sqrt(6) / 3 / 100; vtx = np.array(c, float) + np.array([0.0, 5.0, 10.0])
struts = set()
for pyr in skin:
    for a_, b_ in itertools.combinations(pyr[2], 2): struts.add((min(a_, b_), max(a_, b_)))
near = lambda X: np.linalg.norm(np.array(X, float) / S - vtx) < 2.3
struts = [(a_, b_) for a_, b_ in struts if near(a_) and near(b_)]
nodes = sorted({v for s_ in struts for v in s_})
RDV = np.array([p_ for p_ in itertools.product((-1, 1), repeat=3)] + [tuple(2 * sg if i == j else 0 for j in range(3)) for i in range(3) for sg in (1, -1)], float)
RDF = hull_faces(RDV); kk = rin / np.sqrt(2)
parts3 = []
for X in nodes:
    P = (np.array(X, float) / S - vtx) * u + RDV * kk
    parts3.append(lcf.poly_part(P, RDF, KIND[3], 1.0, 0.0006))
bv, bt, nv, nt = [], [], [], []
for a_, b_ in struts:
    A = (np.array(a_, float) / S - vtx) * u; B = (np.array(b_, float) / S - vtx) * u; e = (B - A) / np.linalg.norm(B - A)
    k = len(bv); bv += [(A + 0.0563 * e).tolist(), (B - 0.0563 * e).tolist()]; bt.append([k, k + 1, '#b9c9c4', None])
    k = len(nv); nv += [(A + 0.025 * e).tolist(), (A + 0.0563 * e).tolist(), (B - 0.0563 * e).tolist(), (B - 0.025 * e).tolist()]
    nt += [[k, k + 1, '#6f8a9c', None], [k + 2, k + 3, '#6f8a9c', None]]
bott = {'v': np.round(bv, 6).tolist(), 't': [], 'c': [], 'a': 1.0, 'tubes': bt, 'rad': 0.0, 'balls': []}
neck = {'v': np.round(nv, 6).tolist(), 't': [], 'c': [], 'a': 1.0, 'tubes': nt, 'rad': 0.0, 'balls': []}
sc3 = scene(parts3 + [bott, neck]); bott['rad'] = 0.0325 / sc3['E']; neck['rad'] = 0.011 / sc3['E']
print('corner close-up: nodes', len(nodes), 'bottle units', len(struts), 'E', sc3['E'])
scenes.append(sc3)
lcf.write(os.path.join(OUT, 'skins.html'), scenes)
print('FINAL ok' if len(scenes) == 4 else 'FINAL FAIL')
