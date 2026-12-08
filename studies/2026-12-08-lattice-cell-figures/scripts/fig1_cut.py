# DICTO · dictospheres.com — Figure: the #126 cut and the shell build (Proposition 3). One cone tetrahedron T = (O, T1, T2, T3) of the
# rhombic dodecahedron of fcc (exact: O the cell centre, T1 the centre of a rhombus face, T2, T3 two adjacent corners of that face);
# its heptahedron (corners T1, T2, T3 cut at a third, O kept); in the basis b_k = (2/3)(T_k - O) the heptahedron is the unit box cut by
# x + y + z <= 3/2 and its flip (point reflection in the box centre) the other half; the shells: boxes at the non-negative integer points
# (here i + j + k <= 2) fill the cone over T. Exact checks (Fractions, in the basis b_k): the cut points are the corners of
# [0,1]^3 cut by x + y + z <= 3/2; the flip's corners are 1 - those; heptahedron and flip each have volume 1/2 of the box (8/9 of T);
# shell n holds (n+1)(n+2)/2 boxes. Writes renders/html/fig1.html: 0 T with its heptahedron and cut corners; 1 heptahedron and flip
# pulled apart; 2 together = the box; 3 the shells n = 0, 1, 2 in the cone. With Claude (Anthropic).
import os, itertools
from fractions import Fraction as Fr
import numpy as np
from scipy.spatial import ConvexHull
from common import *

OUT = os.path.join(HERE, '..', 'renders', 'html'); os.makedirs(OUT, exist_ok=True)
SAND, SLATE, CREAM, ROSE, GREY = KIND[0], KIND[1], '#e9dfc8', KIND[2], KIND[4]
# --- exact check in the basis b_k (O = 0, T_k = (3/2) e_k)
h = Fr(3, 2); Te = [[Fr(0)] * 3] + [[h if i == k else Fr(0) for i in range(3)] for k in range(3)]
tt = lambda P, Q: [p + (q - p) / 3 for p, q in zip(P, Q)]
O_, A_, B_, C_ = Te
cut = [O_, tt(A_, O_), tt(B_, O_), tt(C_, O_), tt(A_, B_), tt(B_, A_), tt(B_, C_), tt(C_, B_), tt(C_, A_), tt(A_, C_)]
box_cut = {p for p in itertools.product((Fr(0), Fr(1)), repeat=3) if sum(p) <= h}     # corners of [0,1]^3 cut by x + y + z <= 3/2
for p in itertools.product((Fr(0), Fr(1)), repeat=3):                                    # and where the plane x + y + z = 3/2 crosses its edges
    for k in range(3):
        if p[k] == 0:
            q = list(p); q[k] = Fr(1); s0, s1 = sum(p), sum(q)
            if s0 < h < s1: lam = (h - s0) / (s1 - s0); box_cut.add(tuple(x + lam * (y - x) for x, y in zip(p, q)))
ok1 = {tuple(p) for p in cut} == box_cut and len(set(map(tuple, cut))) == 10
flip = [[1 - x for x in p] for p in cut]; ok2 = all(sum(p) >= h for p in flip) and all(sum(p) <= h for p in cut)
vol = lambda P: ConvexHull(np.array(P, float)).volume
ok3 = abs(vol(cut) - 0.5) < 1e-12 and abs(vol(flip) - 0.5) < 1e-12 and abs(vol(cut) / vol(Te) - 8 / 9) < 1e-12
shells = {n: [p for p in itertools.product(range(n + 1), repeat=3) if sum(p) == n] for n in range(3)}
ok4 = all(len(shells[n]) == (n + 1) * (n + 2) // 2 for n in shells)
print('cut corners = unit box cut by x+y+z <= 3/2:', ok1, '| flip = other half:', ok2, '| volumes 1/2, 1/2, 8/9 of T:', ok3, '| shells 1, 3, 6:', ok4)
# --- the tetrahedron in space
O = np.zeros(3); T1, T2, T3 = np.array([.5, .5, 0]), np.array([1., 0, 0]), np.array([.5, .5, .5]); T = (O, T1, T2, T3)   # fcc's RD: centre, rhombus centre, two corners
bas = np.array([T1, T2, T3]).T * (2 / 3); X = lambda p: bas @ np.asarray(p, float)          # basis coordinates -> space
V, Fh = hepta(*T); ok5 = np.allclose(V, [X(p) for p in cut])
Vf = 2 * X([.5, .5, .5]) - V                                               # the flip: point reflection in the box centre
tetF = [[1, 2, 3], [0, 2, 1], [0, 3, 2], [0, 1, 3]]
def tet_part(P, col, alpha, rad=0.0030): return poly_part(np.array(P), tetF, col, alpha, rad)
corners = [[T1, V[1], V[4], V[9]], [T2, V[2], V[5], V[6]], [T3, V[3], V[7], V[8]]]
def hep(Vx, col, alpha=1.0, rad=0.0035): return poly_part(Vx, Fh, col, alpha, rad)
def proj_area(d):                                                          # view chosen to show the box at its fullest (largest outline)
    d = d / np.linalg.norm(d); x = np.cross([0, 1, 0], d); x /= np.linalg.norm(x); y = np.cross(d, x)
    Q = np.array([X(p) for p in itertools.product((0, 1), repeat=3)]); return ConvexHull(np.c_[Q @ x, Q @ y]).volume
cand = [np.array([np.cos(t) * np.sin(p), np.cos(p), np.sin(t) * np.sin(p)]) for t in np.linspace(0, 2 * np.pi, 72, endpoint=False) for p in np.linspace(0.35, 1.25, 19)]
DIR = max(cand, key=proj_area); DIR = DIR / np.linalg.norm(DIR)
scenes = []
P0 = np.array([O, T1, T2, T3]); E0, d0 = frame(P0 - P0.mean(0), DIR, 1.12); c0 = P0.mean(0)
sh = lambda part, c: {**part, 'v': (np.array(part['v']) - c).round(6).tolist()}
scenes.append({'E': E0, 'dir': d0, 'parts': [sh(hep(V, SAND), c0)] + [sh(tet_part(q, ROSE, 0.55), c0) for q in corners] + [sh(tet_part([O, T1, T2, T3], CREAM, 0.14, 0.0022), c0)]})
cb = X([.5, .5, .5]); u = cb / np.linalg.norm(cb); gap = 0.18 * np.linalg.norm(bas.sum(1))
p1 = [sh(hep(V - gap * u, SAND), cb), sh(hep(Vf + gap * u, SLATE), cb)]
boxV = np.array([X(p) for p in itertools.product((0, 1), repeat=3)]); boxF = [[0, 1, 3, 2], [4, 6, 7, 5], [0, 4, 5, 1], [2, 3, 7, 6], [0, 2, 6, 4], [1, 5, 7, 3]]
E1, d1 = frame(np.vstack([np.array(q['v']) for q in p1]), DIR, 1.12)
scenes.append({'E': E1, 'dir': d1, 'parts': p1})
scenes.append({'E': E1, 'dir': d1, 'parts': [sh(hep(V, SAND), cb), sh(hep(Vf, SLATE), cb)]})
parts = []
for n, pts in shells.items():
    for p in pts:
        t = X(p); parts += [hep(V + t, SAND), hep(Vf + t, SLATE)]
cone = [line_part(O, X([3.4, 0, 0]), '#efe6d2', 0.0028), line_part(O, X([0, 3.4, 0]), '#efe6d2', 0.0028), line_part(O, X([0, 0, 3.4]), '#efe6d2', 0.0028)]
P3 = np.vstack([np.array(q['v']) for q in parts]); c3 = X([1.4, 1.4, 1.4]) * 0.75
E3, d3 = frame(P3 - c3, DIR, 1.06)
scenes.append({'E': E3, 'dir': d3, 'parts': [sh(q, c3) for q in parts]})
write(os.path.join(OUT, 'fig1.html'), scenes)
print('heptahedron of T matches the exact cut in the basis:', ok5, '| pieces in the shell panel:', len(parts), '(10 boxes x 2)')
print('FINAL ok' if ok1 and ok2 and ok3 and ok4 and ok5 and len(parts) == 20 else 'FINAL FAIL')
