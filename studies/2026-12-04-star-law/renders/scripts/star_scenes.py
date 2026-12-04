# DICTO · dictospheres.com — scenes for the star figure of #126 Version 3 (Section 8, Theorem 10; DICTO 4 Dec "1-6 ok", decision 3):
# three vertex stars of the star law, whole and pulled apart: the tetrahedral-octahedral honeycomb (48 corners: 24 from tetrahedra,
# 24 from octahedra), the cubic honeycomb (48 corners from 8 cubes) and the bitruncated cubic honeycomb of truncated octahedra
# (permutahedra; 24 corners from 4 cells). Geometry exact: the honeycombs, tetrahedra and stars of ../../scripts/star_law.py
# (Fractions), executed up to its checks. House three.js renderer (render3d.py and shots.mjs copied unchanged from the #126 v3
# Ogdoecontahedron renders, which copied them from the #118 v2 gold standard). Colours: element colours where a corner comes from a
# Platonic cell (tetrahedron red, octahedron yellow, cube green); neutral slate for the truncated octahedra. All three at the same
# scale: cells of equal edge length (the cubic coordinates scaled by sqrt 2). Checks (asserted, exact): corner counts 48, 48, 24;
# every wall through the point in exactly two corners, every outer face in one (solid star); each corner is the one-third copy
# (centre v) of its tetrahedron, and the star's volume is exactly 1/27 of the tetrahedra round v.  With Claude (Anthropic).
import os, sys, json, math
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__)); OUT = os.path.join(HERE, '..', 'html'); os.makedirs(OUT, exist_ok=True)
sys.path.insert(0, HERE)
from render3d import write
src = open(os.path.join(HERE, '..', '..', 'scripts', 'star_law.py')).read(); exec(src[:src.index('OK = True')])
RED, YEL, GRN, SLATE, EDGE = '#cd3e28', '#e8c852', '#488e48', '#7f93a8', '#2b261e'
def vol6(a, b, c, d):
    u, w, x = sub(b, a), sub(c, a), sub(d, a); return abs(dot(u, cross(w, x)))
CASES = [('tet-oct', V(0, 0, 0), 1.0), ('cubic', V(0, 0, 0), math.sqrt(2)), ('bitruncated cubic', V(0, 1, 2), 1.0)]
LOG, stars = [], []
for name, v, sc in CASES:
    cells = honeycomb(name); T = tets(cells, v, Fr(30)); C = star(T, v); solid, fins, P = check(C, v)
    St = [t for t in T if v in t[2]]
    assert solid and len(C) == len(St)
    big = sum(vol6(t[0], *t[2]) for t in St); small = sum(vol6(*pts) for pts, *_ in C)
    assert 27 * small == big, (name, small, big)
    for (pts, Z, others, fin), t in zip(C, St):                      # corner = v + (tetrahedron - v)/3, corner by corner
        assert pts[1:] == [add(v, tuple((w[i] - v[i]) / 3 for i in range(3))) for w in [t[0]] + others]
    corners = []
    for pts, Z, others, fin in C:
        cell = next(c for c in cells if avg(c) == Z)
        col = (RED if len(cell) == 4 else YEL) if name == 'tet-oct' else (GRN if name == 'cubic' else SLATE)
        corners.append((np.array([[float(x - y) * sc for x, y in zip(p, v)] for p in pts]), col))
    nT = sum(1 for _, c in corners if c == RED); nO = sum(1 for _, c in corners if c == YEL)
    kinds = f' (from tetrahedra {nT}, from octahedra {nO})' if name == 'tet-oct' else ''
    LOG.append(f'{name} vertex {tuple(map(str, v))}: {len(C)} corners{kinds}; solid {solid}; '
               f'star volume = 1/27 of the {len(St)} tetrahedra round v (exact); outer faces that are 1/3 Vacuus fins {fins}/{len(C)}')
    stars.append((name, corners, nT, nO))
assert [len(s[1]) for s in stars] == [48, 48, 24] and stars[0][2:] == (24, 24)
FACES = [[0, 1, 2], [0, 1, 3], [0, 2, 3], [1, 2, 3]]
def part(Q, col, rad=0.0042):
    return {'v': np.round(Q, 6).tolist(), 't': [[0, 2, 1], [0, 1, 3], [0, 3, 2], [1, 2, 3]], 'c': [col] * 4, 'a': 1.0,
            'tubes': [[a, b, EDGE, None] for a, b in ((0, 1), (0, 2), (0, 3), (1, 2), (1, 3), (2, 3))], 'rad': rad, 'balls': []}
DIR = np.array([0.30, 0.42, 0.86]); DIR /= np.linalg.norm(DIR)
def ext(parts, pad=1.08):
    x = np.cross([0, 1, 0], DIR); x /= np.linalg.norm(x); y = np.cross(DIR, x)
    pts = np.vstack([np.array(p['v']) for p in parts]); return float(max(np.abs(pts @ x).max(), np.abs(pts @ y).max()) * pad)
PULL = 0.9
whole = [[part(Q, c) for Q, c in s[1]] for s in stars]
pulled = [[part(Q + PULL * Q.mean(0), c) for Q, c in s[1]] for s in stars]
E1 = max(ext(p) for p in whole); E2 = max(ext(p) for p in pulled)
scenes = [{'E': E1, 'dir': DIR.tolist(), 'parts': p} for p in whole] + [{'E': E2, 'dir': DIR.tolist(), 'parts': p} for p in pulled]
LOG.append(f'camera direction {np.round(DIR, 4).tolist()}, up y; row 1 (whole) one scale, row 2 (each corner moved out by {PULL} x its centroid) one scale; cells of equal edge')
write(os.path.join(OUT, 'stars.html'), scenes)
json.dump({'corners': [len(s[1]) for s in stars], 'tet': stars[0][2], 'oct': stars[0][3]}, open(os.path.join(OUT, 'info.json'), 'w'))
fin = 'FINAL ok'
open(os.path.join(HERE, 'star_scenes.log'), 'w').write('\n'.join(LOG) + '\n' + fin + '\n'); print('\n'.join(LOG)); print(fin)
