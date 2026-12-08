# DICTO · dictospheres.com — Figure: one Frank-Kasper cell cut into DICTO heptahedra: the Mg cell of ideal C15 MgCu2 (the Friauf
# polyhedron, dual of the Frank-Kasper Z16: 12 pentagons + 4 hexagons), from study 2026-12-08-laves c15.py. Centre cones, each face split
# at the mean of its corners (as c15.py), each cone cut as in #126. EXACT: the ideal C15 sites are rational, so the cell's corners are
# rational; the float corners are snapped to fractions and each is verified exactly to lie on at least three bisector planes and inside
# all others; kinds by the exact Gram key: 84 = 60 + 6h pieces (h = 4) in 4 kinds (c15.py's float count). Also reported: whether the
# corner mean of each face equals its area centroid. Writes renders/html/fig5.html: 0 the cut cell; 1 the same seen along a three-fold axis (onto a hexagon).
# With Claude (Anthropic).
import os
from fractions import Fraction as Fr
import numpy as np
from common import *

OUT = os.path.join(HERE, '..', 'renders', 'html'); os.makedirs(OUT, exist_ok=True)
here = os.getcwd(); os.chdir(os.path.join(STUDIES, '2026-12-08-laves', 'scripts'))
g = {}; exec(open('c15.py').read().split('allk = set()')[0], g); os.chdir(here)
x0 = g['Mg'][1]; Fs = g['cell'](x0); P = g['P']
NB = [q - x0 for q in P if 1e-9 < np.linalg.norm(q - x0) < 1.0]
fr = lambda v: tuple(Fr(float(t)).limit_denominator(4096) for t in v)
NBq = [fr(n) for n in NB]; assert all(np.allclose(np.array(q, float), n, atol=1e-12) for q, n in zip(NBq, NB))
dot = lambda a, b: sum(x * y for x, y in zip(a, b))
def exact_corner(p):
    q = fr(p); on = sum(dot(n, q) == dot(n, n) / 2 for n in NBq); inside = all(dot(n, q) <= dot(n, n) / 2 for n in NBq)
    assert np.allclose(np.array(q, float), p, atol=1e-9); return q, on >= 3 and inside
Fq = []; ok_corners = True
for f in Fs:
    qs = []
    for p in f: q, good = exact_corner(p); qs.append(q); ok_corners &= good
    Fq.append(qs)
sizes = sorted(len(f) for f in Fq); h = sizes.count(6)
T, K = [], []
O = (Fr(0),) * 3
for qs in Fq:
    S = tuple(sum(c) / len(qs) for c in zip(*qs))
    for k in range(len(qs)):
        A, B = qs[k], qs[(k + 1) % len(qs)]; K.append(gram_key(O, S, A, B, nd=None))
        T.append((np.zeros(3), np.array(S, float), np.array(A, float), np.array(B, float)))
order = sorted(set(K)); lab = [order.index(q) for q in K]; nk = len(order)
def area_centroid(f):
    f = np.array(f, float); c0 = f.mean(0); A = 0; C = np.zeros(3)
    for k in range(len(f)):
        a = np.linalg.norm(np.cross(f[k] - c0, f[(k + 1) % len(f)] - c0)) / 2; A += a; C += a * (c0 + f[k] + f[(k + 1) % len(f)]) / 3
    return C / A
same = sum(np.allclose(area_centroid(f), np.array(f, float).mean(0), atol=1e-12) for f in Fq)
print(f'Mg cell of ideal C15: {len(Fq)} faces ({sizes.count(5)} pentagons, {h} hexagons); corners exact: {ok_corners}; '
      f'{len(T)} pieces = 60 + 6h = {60 + 6 * h}; {nk} kinds (exact); corner mean = area centroid on {same}/{len(Fq)} faces')
R = max(np.linalg.norm(t[2]) for t in T); scenes = []
hexn = next(np.array([float(c) for c in np.mean(np.array(f, dtype=object), axis=0)]) for f in Fq if len(f) == 6)
for pull, shrink, DIR in ((0.03, 0.95, [0.38, 0.47, 0.80]), (0.03, 0.95, (hexn / np.linalg.norm(hexn) + np.array([0, 1e-3, 0])).tolist())):
    parts = [hepta_part(t, KIND[l], shift=pull * R * t[1] / np.linalg.norm(t[1]), shrink=shrink, rad=0.0030) for t, l in zip(T, lab)]
    E, d = frame(np.vstack([np.array(p['v']) for p in parts]), DIR, 1.05); scenes.append({'E': E, 'dir': d, 'parts': parts})
write(os.path.join(OUT, 'fig5.html'), scenes)
ok = ok_corners and len(Fq) == 16 and sizes.count(5) == 12 and h == 4 and len(T) == 84 == sum(sizes) and nk == 4
print('FINAL ok' if ok else 'FINAL FAIL')
