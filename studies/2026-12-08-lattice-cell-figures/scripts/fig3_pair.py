# DICTO · dictospheres.com — Figure: Theorem 2's proof on one pair of opposite faces. The triclinic truncated octahedron (census.py's
# sample, float), its largest hexagon pair F_v, F_-v, the 2k = 12 pieces of their two cones, coloured by orbit of the group
# {1, R_v, -1, -R_v} (R_v the half-turn about the line through 0 and v/2): the action is checked to be free (orbits of 4) and the
# kind (Gram key) constant on each orbit; here the k/2 = 3 orbits are 3 different kinds (the bound is reached). The axis of R_v drawn.
# Writes renders/html/fig3.html: 0 the two cones in the see-through cell, pulled apart along the axis; 1 F_v's cone seen along +v;
# 2 F_-v's cone seen along -v. With Claude (Anthropic).
import os
import numpy as np
from common import *

OUT = os.path.join(HERE, '..', 'renders', 'html'); os.makedirs(OUT, exist_ok=True)
g = census_env(); B = g['conv'](g['a'], g['b'], g['c'], 77.3, 84.1, 69.7) @ g['C']['P'][0]; B = B / np.cbrt(abs(np.linalg.det(B)))
F = g['lattice_cell'](B); T = face_cones(F)
hexes = [i for i, (s, f) in enumerate(F) if len(f) == 6]; iv = max(hexes, key=lambda i: np.linalg.norm(F[i][0]))
s = F[iv][0]; im = next(i for i, (t, f) in enumerate(F) if np.allclose(t, -s)); k = len(F[iv][1])
pair = [t for t in T if np.allclose(t[1], s) or np.allclose(t[1], -s)]
u = s / np.linalg.norm(s); Rv = 2 * np.outer(u, u) - np.eye(3)
G = {'1': np.eye(3), 'R_v': Rv, '-1': -np.eye(3), '-R_v': -Rv}
def match(t):                                                       # the piece with the same foot and the same two corners (any order)
    d = [np.linalg.norm(t[1] - q[1]) + min(np.linalg.norm(t[2] - q[2]) + np.linalg.norm(t[3] - q[3]), np.linalg.norm(t[2] - q[3]) + np.linalg.norm(t[3] - q[2])) for q in pair]
    j = int(np.argmin(d)); assert d[j] < 1e-7; return j   # cell corners are rounded to 1e-9
def img(M, t): return match((t[0], M @ t[1], M @ t[2], M @ t[3]))
orb = []; seen = set(); free = True
for i, t in enumerate(pair):
    if i in seen: continue
    o = [img(M, t) for M in G.values()]; free &= len(set(o)) == 4; orb.append(o); seen |= set(o)
keys = [gram_key(*t[:4]) for t in pair]
const = all(len({keys[j] for j in o}) == 1 for o in orb); distinct = len({keys[o[0]] for o in orb}) == len(orb)
lab = [next(n for n, o in enumerate(orb) if j in o) for j in range(len(pair))]
print(f'pair of {k}-gons: {len(pair)} pieces, {len(orb)} orbits of sizes {[len(set(o)) for o in orb]}; free: {free}; kind constant on orbits: {const}; orbits of different kinds: {distinct}')
COL = [KIND[0], KIND[1], KIND[2]]
R = max(np.linalg.norm(p) for _, f in F for p in f); pull = 0.05 * R
parts = [hepta_part(t, COL[l], shift=pull * np.sign(t[1] @ u) * u, shrink=0.96, rad=0.0032) for t, l in zip(pair, lab)]
cell = cell_part(F, rad=0.0022); cell.update(t=[], c=[]); cell['tubes'] = [[a_, b_, '#8f8a80', None] for a_, b_, _, _ in cell['tubes']]   # the cell as edges only
ax = line_part(-(np.linalg.norm(s) + pull + 0.55 * R) * u, (np.linalg.norm(s) + pull + 0.55 * R) * u, '#3a3226', 0.0045)
ax['tubes'][0][3] = '#efe6d2'
side = np.cross(u, [0.3, 1, 0.2]); side /= np.linalg.norm(side)
from scipy.spatial import ConvexHull
CV = np.vstack([f for _, f in F])
def area(d):                                                               # view: the cell at its fullest, the axis at 55-70 degrees to the view
    x = np.cross([0, 1, 0], d); x /= np.linalg.norm(x); y = np.cross(d, x); return ConvexHull(np.c_[CV @ x, CV @ y]).volume
cand = [np.array([np.cos(t) * np.sin(p), np.cos(p), np.sin(t) * np.sin(p)]) for t in np.linspace(0, 2 * np.pi, 90, endpoint=False) for p in np.linspace(0.3, 1.3, 21)]
D0 = max([d for d in cand if 0.34 < abs(d @ u) < 0.57], key=area)
P0 = np.vstack([np.array(p['v']) for p in parts + [ax, cell]]); E0, d0 = frame(P0, D0, 1.04)
scenes = [{'E': E0, 'dir': d0, 'parts': [cell] + parts + [ax]}]
for sg in (1, -1):
    ps = [hepta_part(t, COL[l], shrink=0.96, rad=0.0032) for t, l in zip(pair, lab) if np.sign(t[1] @ u) == sg]
    dv = sg * u + 1e-3 * side; Pp = np.vstack([np.array(p['v']) for p in ps]); c = Pp.mean(0)
    ps = [{**p, 'v': (np.array(p['v']) - c).round(6).tolist()} for p in ps]
    dot = {'v': [list(map(float, sg * s - c))], 't': [], 'c': [], 'a': 1.0, 'tubes': [], 'rad': 0.006, 'balls': [[0, '#3a3226']]}
    Ex, d = frame(np.array([q for p in ps for q in p['v']]), dv, 1.10); scenes.append({'E': Ex, 'dir': d, 'parts': ps + [dot]})
write(os.path.join(OUT, 'fig3.html'), scenes)
ok = free and const and len(pair) == 2 * k and len(orb) == k // 2 and all(sorted(lab).count(n) == 4 for n in range(len(orb)))
print('FINAL ok' if ok else 'FINAL FAIL')
