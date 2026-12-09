# DICTO · dictospheres.com — scenes for the roof-path cards (house three.js renderer, 2026-12-04-ekp-vacuus render3d.py; part helpers of
# 2026-12-08-lattice-cell-figures common.py). Exact corners from geom.solid at h = 1/φ; the paths and planes from logs/roofpaths.json.
# App colours only for the solids they stand for: dodecahedron violet (see-through), cube green (its edges), the inner icosahedron blue.
# The two path families are labels: gold (the 12 planes through a cube edge), brick (the 8 planes across a cube diagonal).
# Writes renders/html/paths.html and renders/html/sphere.html. With Claude (Anthropic).
import os, sys, json, itertools
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, HERE)
sys.path.insert(0, os.path.join(HERE, '..', '..', '2026-12-08-lattice-cell-figures', 'scripts'))
from common import poly_part, line_part, frame, write
from geom import solid, normal, PHI as PHI_MP
PHI = float(PHI_MP)
OUT = os.path.join(HERE, '..', 'renders', 'html'); os.makedirs(OUT, exist_ok=True)
VIOLET, GREEN, BLUE, GOLD, BRICK, INKL = '#8a5cc4', '#488e48', '#3a70cd', '#d6b46a', '#b8604f', '#efe6d2'
S = solid(1 / PHI_MP); V = np.array([[float(x) for x in v] for v in S['V']]); F = S['F']
res = json.load(open(os.path.join(HERE, '..', 'logs', 'roofpaths.json')))
TT = res['tt']
KIND = ['#d6b46a', '#7f93a8', '#c99e95', '#9c7448', '#8f8a80', '#6f9a8d', '#a87ca0', '#c8c39a', '#b8604f', '#e3d3b8']   # lattice-cell label palette, first ten
AX = []
for r in TT:
    n_ = np.array(r['normal'])
    if not any(abs(abs(n_ @ m) - 1) < 1e-9 for m in AX): AX.append(n_)
one0 = max((r for r in TT if r['cube_corners'] == 2), key=lambda r: np.array(r['normal']) @ (np.array([0.42, 0.55, 1.0]) / np.linalg.norm([0.42, 0.55, 1.0])))
AX.sort(key=lambda m: -abs(m @ np.array(one0['normal'])))          # the highlighted pair's axis first: gold
fam = lambda r: KIND[next(k for k, m in enumerate(AX) if abs(abs(np.array(r['normal']) @ m) - 1) < 1e-9)]   # colours label the 10 axes (pairs)
ok = True

def dodeca(alpha=0.16, rad=0.0022):
    p = poly_part(V * 0.992, F, VIOLET, alpha, rad, edge_col='#6a4a96'); return p   # drawn 0.8% small so the paths on its faces stay in view
def cube_edges(rad=0.0032):
    P = V[:8]; return {'v': P.round(6).tolist(), 't': [], 'c': [], 'a': 1.0, 'tubes': [[a, b, GREEN, None] for a, b in S['cube']], 'rad': rad, 'balls': []}
def loop(P, col, rad=0.006, closed=True, balls=False):
    P = np.asarray(P, float); n = len(P); E = [[i, (i + 1) % n, col, '#2b261e'] for i in range(n if closed else n - 1)]
    return {'v': P.round(6).tolist(), 't': [], 'c': [], 'a': 1.0, 'tubes': E, 'rad': rad, 'balls': [[i, col] for i in range(n)] if balls else []}
def disc(P, col, alpha=0.30):
    return poly_part(np.asarray(P, float), [list(range(len(P)))], col, alpha, 0.0, edges=False)

D3 = np.array([1, 1, 1]) / 3 ** 0.5
OBL = np.array([0.42, 0.55, 1.0]); OBL /= np.linalg.norm(OBL)
one = max((r for r in TT if r['cube_corners'] == 2), key=lambda r: np.array(r['normal']) @ OBL)
nA = np.array(one['normal']); two = next(r for r in TT if np.array(r['normal']) @ nA < -0.999999)
side = np.cross(nA, [0, 1, 0]); side /= np.linalg.norm(side); DP = np.cos(0.55) * nA + np.sin(0.55) * np.cross(side, nA); DP /= np.linalg.norm(DP)
sc = []
E0, d0 = frame(V, OBL, 1.06); EP, dP = frame(V, DP, 1.06)
PAIRCOL = fam(one)
sc.append({'E': EP, 'dir': dP, 'parts': [dodeca(), cube_edges()] + [disc(V[r['corners']], PAIRCOL, 0.42) for r in (one, two)] + [loop(V[r['corners']], PAIRCOL, 0.006, balls=True) for r in (one, two)]})
allp = [loop(V[r['corners']], fam(r), 0.0042) for r in TT]
sc.append({'E': E0, 'dir': d0, 'parts': [dodeca(0.12), cube_edges(0.0026)] + allp})
DA = nA + np.array([0, 1e-3, 0]); E1, d1 = frame(V, DA, 1.06)
sc.append({'E': E1, 'dir': d1, 'parts': [dodeca(0.12), cube_edges(0.0026)] + allp + [loop(V[r['corners']], PAIRCOL, 0.0075) for r in (one, two)]})
# the planes and their heart: translucent sections + the inner icosahedron (faces in the 20 planes)
a = 1 / PHI ** 2; ico = np.array([p for s1 in (1, -1) for s2 in (1, -1) for p in ([0, s1 * a, s2 * a * PHI], [s1 * a, s2 * a * PHI, 0], [s2 * a * PHI, 0, s1 * a])])
from scipy.spatial import ConvexHull
hull = ConvexHull(ico); IF = []
for t in hull.simplices:
    n_ = np.cross(ico[t[1]] - ico[t[0]], ico[t[2]] - ico[t[0]]); IF.append(list(t) if n_ @ ico[t].mean(0) > 0 else list(t[::-1]))
nd = sorted({round(abs(np.cross(ico[t[1]] - ico[t[0]], ico[t[2]] - ico[t[0]]) @ ico[t[0]]) / np.linalg.norm(np.cross(ico[t[1]] - ico[t[0]], ico[t[2]] - ico[t[0]])), 9) for t in hull.simplices})
ok &= nd == [round(1 / 3 ** 0.5, 9)] and len(IF) == 20
print('inner icosahedron: 20 faces at distance', nd)
discs = [disc(V[r['corners']], fam(r), 0.13) for r in TT]
sc.append({'E': E0, 'dir': d0, 'parts': [poly_part(ico, IF, BLUE, 1.0, 0.004, edge_col='#1f3f78'), dodeca(0.10, 0.0018)] + discs})
# the Vacuus-Solid (dodecahedron, 5 − 2√5): 60 wall triangles (edge + tip), coloured by the plane each lies in
tips = []
for f in F:
    c = V[f].mean(0); tips.append(c * (5 - 2 * 5 ** 0.5))
WV = list(V) + tips; WT, WC = [], []
for fi, f in enumerate(F):
    for k in range(5):
        a_, b_ = f[k], f[(k + 1) % 5]; T = [a_, b_, 20 + fi]
        n_ = np.cross(V[b_] - V[a_], tips[fi] - V[a_]); n_ /= np.linalg.norm(n_); d_ = n_ @ V[a_]
        r = [r for r in TT if abs(abs(np.array(r['normal']) @ n_) - 1) < 1e-9 and abs(abs(d_) - r['distance']) < 1e-9 and np.sign(np.array(r['normal']) @ n_) * d_ > 0]
        ok &= len(r) == 1
        WT.append(T); WC.append(fam(r[0]) if r else '#ff00ff')
WE = sorted({tuple(sorted((t[i], t[(i + 1) % 3]))) for t in WT for i in range(3)})
vac = {'v': np.round(WV, 6).tolist(), 't': WT, 'c': WC, 'a': 1.0, 'tubes': [[int(x), int(y), '#2b261e', None] for x, y in WE], 'rad': 0.0022, 'balls': []}
print('Vacuus-Solid walls: 60 triangles, each in one of the 20 planes:', ok)
sc.append({'E': E0, 'dir': d0, 'parts': [vac, cube_edges(0.003)]})
write(os.path.join(OUT, 'paths.html'), sc)
# Sphericus: the 20 small circles on the circumsphere √3
R = 3 ** 0.5
def sphere_mesh(n=48):
    P, T = [], []
    for i in range(n + 1):
        th = np.pi * i / n
        for j in range(2 * n): ph = np.pi * j / n; P.append([R * np.sin(th) * np.cos(ph), R * np.cos(th), R * np.sin(th) * np.sin(ph)])
    for i in range(n):
        for j in range(2 * n):
            a_, b_, c_, d_ = i * 2 * n + j, i * 2 * n + (j + 1) % (2 * n), (i + 1) * 2 * n + j, (i + 1) * 2 * n + (j + 1) % (2 * n)
            T += [[a_, c_, b_], [b_, c_, d_]]
    return {'v': np.round(P, 5).tolist(), 't': T, 'c': ['#e9dfc8'] * len(T), 'a': 0.10, 'tubes': [], 'rad': 0.0, 'balls': []}
circles = []
for r in TT:
    n_ = np.array(r['normal']); d_ = r['distance']; c = n_ * d_; rho = (R ** 2 - d_ ** 2) ** 0.5
    u = np.cross(n_, [0.3, 0.5, 0.8]); u /= np.linalg.norm(u); w = np.cross(n_, u)
    circles.append(loop([c + rho * (np.cos(t) * u + np.sin(t) * w) for t in np.linspace(0, 2 * np.pi, 160, endpoint=False)], fam(r), 0.0035))
corner_balls = {'v': V.round(6).tolist(), 't': [], 'c': [], 'a': 1.0, 'tubes': [], 'rad': 0.006, 'balls': [[i, '#efe6d2'] for i in range(20)]}
Es = R * 1.06                          # the sphere's outline: its radius, with a margin
ss = []
for dv in (OBL, nA + np.array([0, 1e-3, 0])):
    dv = dv / np.linalg.norm(dv); ss.append({'E': Es, 'dir': dv.tolist(), 'parts': [sphere_mesh(), dodeca(0.06, 0.0012)] + circles + [corner_balls]})
write(os.path.join(OUT, 'sphere.html'), ss)
print('FINAL ok' if ok else 'FINAL FAIL')
