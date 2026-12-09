# DICTO · dictospheres.com — scenes for the PARALLEL version (v2) of the Frustruus (cube, dodecahedron) card (DICTO 9 Dec 2026: "fix them
# now as parallel version"). The original figs.py / card stay unchanged; this file reuses figs.py's helpers (its source up to the first
# scene), the house three.js renderer and the exact data of this study (qs.py, logs/cells-cubes.json, logs/depth-cubes.json).
# App colours only for the solids: dodecahedron violet, cube green; everything else a neutral label palette. With Claude (Anthropic).
# Scenes (renders/html/frustruus-v2.html):
#   0  tension (a): what the dodecahedron SHARES with the cube: the 4 three-fold axes, the 3 shared mirror planes (faint discs), the cube
#   1  tension (b): ICOSAHEDRAL-ONLY: the 6 five-fold axes (checked exactly to pass through the 12 pentagon centres), the 12 other mirrors
#   2–6 the roof slider at h = 0, 1/4, 1/φ, 4/5, 1, each roof cut into its 4 rooms (two tones), cube edges green, one common scale
#   7  k = 0: one representative part of each kind (30 C2v, 60 Cs, 12 C5v), large, side by side;  8  the whole k = 0 layer (thumbnail)
#   9  k = 1: one representative of each kind (120 C1, 60 Cs);                                      10 the whole k = 1 layer (thumbnail)
# Also writes logs/figs-v2.json (label positions of the representatives, part kinds with their exact volumes and counts).
import os, sys, json, re
import numpy as np
from scipy.spatial import ConvexHull, HalfspaceIntersection
from scipy.optimize import linprog
HERE = os.path.dirname(os.path.abspath(__file__))
_src = open(os.path.join(HERE, 'figs.py')).read()
exec(_src[:_src.index('sc = []')])            # figs.py helpers: dodeca(), cube_edges(), merged(), colours, D, V, FD, CE, imports
_s1 = _src[_src.index('def slider_pts'):_src.index('row = []')]
exec(_s1)                                       # slider_pts(h), hull_faces(P)
from common import pca_dir
OUT = os.path.join(HERE, '..', 'renders', 'html'); LOG = os.path.join(HERE, '..', 'logs')
sc = []; ok = True; info = {}
VIEW = np.array([0.42, 0.55, 1.0]); VIEW /= np.linalg.norm(VIEW)
XS = np.cross([0, 1, 0], VIEW); XS /= np.linalg.norm(XS); YS = np.cross(VIEW, XS)      # screen right / up (as frame() and the camera)

# ---------------------------------------------------------------- symmetry elements of the dodecahedron (exact), as in figs.py scene 2
G = group_Ih()
def dkey(n):
    f = next(x for x in n if x != 0); return key(tuple(x / f for x in n))
mir, ax3, ax5 = {}, {}, {}
I3 = tuple(tuple(ONE if i == j else ZERO for j in range(3)) for i in range(3))
for M in G:
    tr = mat_tr(M)
    if mat_det(M) == -1 and tr == 1:
        A = [[I3[i][j] - M[i][j] for j in range(3)] for i in range(3)]
        n = next(tuple(A[i][j] for i in range(3)) for j in range(3) if any(A[i][j] != 0 for i in range(3))); mir.setdefault(dkey(n), n)
    if mat_det(M) == 1 and tr in (QS(0), PHI):
        A = [[M[i][j] + M[j][i] - (tr - 1) * I3[i][j] for j in range(3)] for i in range(3)]
        n = next(tuple(A[i][j] for i in range(3)) for j in range(3) if any(A[i][j] != 0 for i in range(3)))
        (ax3 if tr == QS(0) else ax5).setdefault(dkey(n), n)
is_coord = lambda n: sum(x != 0 for x in n) == 1
is_diag = lambda n: all(x != 0 for x in n) and len({abs(x) for x in n}) == 1
ok &= len(mir) == 15 and len(ax3) == 10 and len(ax5) == 6
# control: the six five-fold axes are exactly the lines through opposite pentagon centres (exact cross products in Q(√5)); the four
# shared three-fold axes are the cube diagonals through cube corners; the 3 shared mirrors are the coordinate planes
FC = [c for c, _, _ in dodeca_faces()]
hit = [sum(all(x == 0 for x in cross(n, c)) for c in FC) for n in ax5.values()]
ok5 = hit == [2] * 6 and sum(hit) == 12
ok3 = sum(is_diag(n) for n in ax3.values()) == 4 and all(any(all(x == 0 for x in cross(n, v)) for v in CUBE0) for n in ax3.values() if is_diag(n))
okm = sum(is_coord(n) for n in mir.values()) == 3
print('five-fold axes through pentagon centres (each axis 2 centres, 12 in all):', ok5, '| shared 3-fold = cube diagonals:', ok3,
      '| shared mirrors = 3 coordinate planes:', okm)
ok &= ok5 and ok3 and okm

def section(n, d=ZERO):
    a, b = split(D, 'x', n, d); return [fl(p) for p in [P for pid, P in a.faces if pid == 'x'][0]]
def loop(P, col, rad):
    P = np.asarray(P); m = len(P); return {'v': P.round(6).tolist(), 't': [], 'c': [], 'a': 1.0, 'tubes': [[i, (i + 1) % m, col, None] for i in range(m)], 'rad': rad, 'balls': []}
def disc(P, col, a):
    return poly_part(np.asarray(P), [list(range(len(P)))], col, a, 0.0, edges=False)
def rod(n, col, L=2.25, rad=0.0065):
    u = np.array(fl(n)); u /= np.linalg.norm(u)
    return {'v': [(-u * L).tolist(), (u * L).tolist()], 't': [], 'c': [], 'a': 1.0, 'tubes': [[0, 1, col, None]], 'rad': rad, 'balls': []}
CUBE_F = [[0, 1, 3, 2], [4, 6, 7, 5], [0, 4, 5, 1], [2, 3, 7, 6], [0, 2, 6, 4], [1, 5, 7, 3]]
E2, d2 = frame(V * 1.3, VIEW, 1.06)
# ---- 0: shared with the cube
pa = [dodeca(0.06, 0.0016), poly_part(V[:8], CUBE_F, GREEN, 0.30, 0.0045, edge_col=GREEN)]
for n in mir.values():
    if is_coord(n): P = section(n); pa += [disc(P, SHARED, 0.16), loop(P, SHARED, 0.0026)]
pa += [rod(n, SHARED) for n in ax3.values() if is_diag(n)]
sc.append({'E': E2, 'dir': d2, 'parts': pa})
# ---- 1: icosahedral-only
pb = [dodeca(0.06, 0.0016)]
for n in mir.values():
    if not is_coord(n): P = section(n); pb += [disc(P, ICO, 0.045), loop(P, ICO, 0.0016)]
pb += [rod(n, ICO) for n in ax5.values()]
sc.append({'E': E2, 'dir': d2, 'parts': pb})

# ---------------------------------------------------------------- 2–6: the roof slider, roofs cut into rooms
VIOLET2 = '#b49ae0'                              # lighter tone of the dodecahedron's violet: the alternate rooms at h = 1/φ
def rooms(h):
    """the 24 rooms (roof ∩ octant) of the hull at roof height h, as float face polygons; and their total volume"""
    P = slider_pts(h); H = ConvexHull(P); out = []; vol = 0.0
    for k in range(3):
        for s in (1, -1):
            for s1 in (1, -1):
                for s2 in (1, -1):
                    o = [i for i in range(3) if i != k]; ex = []
                    e = np.zeros(4); e[k] = -s; e[3] = 1; ex.append(e)                   # s x_k ≥ 1
                    for i, si in zip(o, (s1, s2)):
                        e = np.zeros(4); e[i] = -si; ex.append(e)                         # si x_i ≥ 0
                    HS = np.vstack([H.equations, ex]); A, b = HS[:, :3], HS[:, 3]
                    r = linprog([0, 0, 0, -1], A_ub=np.hstack([A, np.linalg.norm(A, axis=1)[:, None]]), b_ub=-b,
                                bounds=[(None, None)] * 3 + [(0, None)])
                    if r.x[3] < 1e-7: continue
                    Q = HalfspaceIntersection(HS, r.x[:3]).intersections; Q = np.unique(np.round(Q, 10), axis=0)
                    vol += ConvexHull(Q).volume
                    Qp, F = hull_faces(Q); out.append(((k, s, s1, s2), [[Qp[i] for i in f] for f in F]))
    return out, vol
HS_ = [(0.0, 'h = 0'), (0.25, 'h = 1/4'), (float(1 / RG.PHI), 'h = 1/φ'), (0.8, 'h = 4/5'), (1.0, 'h = 1')]
Es, ds = frame(slider_pts(1.0), VIEW, 1.20)
for hv, lab in HS_:
    if hv == 0:
        parts = [poly_part(V[:8], CUBE_F, GREEN, 0.55, 0.006, edge_col=GREEN)]; nr = 0
    else:
        R, vol = rooms(hv); nr = len(R)
        want = 4 * hv * (3 - hv * hv); ok &= nr == 24 and abs(vol - want) < 1e-9
        print(f'{lab}: {nr} rooms, roof volume {vol:.12f} = 4h(3 − h²) {want:.12f}')
        gold = abs(hv - float(1 / RG.PHI)) < 1e-12; tones = (VIOLET, VIOLET2) if gold else tuple(ROOM)
        parts = [merged([F], tones[int((s1 > 0) == (s2 > 0))], np.zeros(3), 1.0, 0.0022) for (k, s, s1, s2), F in R]
        parts.append(cube_edges(0.0085))
    sc.append({'E': Es, 'dir': ds, 'parts': parts})

# ---------------------------------------------------------------- 7–10: layers k = 0, 1: one representative per part kind + thumbnail
cl = json.load(open(os.path.join(LOG, 'cells-cubes.json'))); dj = json.load(open(os.path.join(LOG, 'depth-cubes.json')))
def qs_float(s):
    s = s.replace('−', '-').replace(' ', ''); m = re.fullmatch(r'([+-]?[\d/]+)?(?:([+-]?[\d/]*)√5)?', s)
    fr = lambda t: (lambda p: float(p[0]) / float(p[1]) if len(p) == 2 else float(p[0]))(t.split('/'))
    a = fr(m.group(1)) if m.group(1) else 0.0
    b = m.group(2); b = 0.0 if b is None else (1.0 if b in ('', '+') else -1.0 if b == '-' else fr(b))
    return a + b * 5 ** 0.5
SHADE = {0: ['#efe5d3', '#c2ab84', '#8c7a5d'], 1: ['#dcbab2', '#a8736b']}   # tones of the layer colours #e3d3b8 / #c99e95 (labels)
for k in (0, 1):
    grp = {}
    for c in cl:
        if c['k'] == k: grp.setdefault(c['part'], []).append(c['faces'])
    pv = {p: sum(ConvexHull(np.unique(np.round(np.vstack([np.array(P) for P in F]), 9), axis=0)).volume for F in cs) for p, cs in grp.items()}
    kinds = [kd for kd in dj['layers'][k]['part_kinds']]
    lab = {}
    for i, kd in enumerate(kinds):
        v = qs_float(kd['volume']); mem = [p for p in grp if abs(pv[p] - v) < 1e-9]
        ok &= len(mem) == kd['count']
        for p in mem: lab[p] = i
        print(f'k = {k}: kind {i}: {kd["count"]} × {kd["volume"]} [{kd["stabiliser"]}] — {len(mem)} parts of that volume found')
    ok &= len(lab) == len(grp)
    cen = {p: np.mean([np.mean(np.array(P), 0) for F in cs for P in F], 0) for p, cs in grp.items()}
    # representatives: per kind the part nearest the viewer; each turned rigidly (a rotation, no scaling) so that it is seen along
    # its own oblique principal-axis view (thin + 0.8 middle + 0.6 long axis), seen from the inner side (the side facing the cubes; from outside the k = 0 parts show only their flat face on the dodecahedron), longest axis across; same scale
    reps = [max((p for p in grp if lab[p] == i), key=lambda p: cen[p] @ VIEW) for i in range(len(kinds))]
    def turn(p):
        Q = np.vstack([np.array(P) for F in grp[p] for P in F]) - cen[p]; _, _, Vt = np.linalg.svd(Q, full_matrices=False); d = Vt[2] + 0.8 * Vt[1] + 0.6 * Vt[0]; d /= np.linalg.norm(d); d = d if d @ cen[p] < 0 else -d
        x = Vt[0] - (Vt[0] @ d) * d; x /= np.linalg.norm(x); y = np.cross(d, x)
        Rm = np.outer(XS, x) + np.outer(YS, y) + np.outer(VIEW, d); assert abs(np.linalg.det(Rm) - 1) < 1e-9
        return Rm
    Rot = [turn(p) for p in reps]
    pts = [(np.vstack([np.array(P) for F in grp[p] for P in F]) - cen[p]) @ Rot[i].T for i, p in enumerate(reps)]
    wid = [np.ptp(q @ XS) for q in pts]; gap = 0.30 * max(wid); xs = []; x = 0.0
    for w in wid: xs.append(x + w / 2); x += w + gap
    xs = np.array(xs) - (x - gap) / 2
    big = []; allp = []
    for i, p in enumerate(reps):
        cs = [[[(np.array(q) - cen[p]) @ Rot[i].T for q in P] for P in F] for F in grp[p]]
        big.append(merged(cs, SHADE[k][i], xs[i] * XS, 1.0, 0.0022)); allp.append(pts[i] + xs[i] * XS)
    allp = np.vstack(allp); Eb, db = frame(allp, VIEW, 1.06)
    sc.append({'E': Eb, 'dir': db, 'parts': big})
    lowest = [float(((pts[i] + xs[i] * XS) @ YS).min()) for i in range(len(reps))]
    info[f'k{k}'] = {'E': Eb, 'x': [float(v) for v in xs], 'ybottom': lowest, 'ytop': [float(((pts[i] + xs[i] * XS) @ YS).max()) for i in range(len(reps))],
                     'kinds': [{'count': kd['count'], 'stab': kd['stabiliser'].split(' ')[0], 'volume': kd['volume']} for kd in kinds],
                     'shade': SHADE[k][:len(kinds)]}
    th = [merged(cs, SHADE[k][lab[p]], cen[p] * 0.42) for p, cs in grp.items()]
    Et, dt = frame(V * 1.45, VIEW, 1.04)
    sc.append({'E': Et, 'dir': dt, 'parts': th})
os.makedirs(OUT, exist_ok=True)
write(os.path.join(OUT, 'frustruus-v2.html'), sc)
json.dump(info, open(os.path.join(LOG, 'figs-v2.json'), 'w'), indent=1, ensure_ascii=False)
print('scenes', len(sc)); print('FINAL ok' if ok and len(sc) == 11 else 'FINAL FAIL')
