"""8-XXXVI built from the drawing (27 Dec 2026): lift the drawn points to 3D. Each corner keeps its drawn position (1981 p. 335,
200 dpi page px, as in x36z_prism_read.py) and gets a depth z. Under a parallel view, z -> s z + b y + c gives an affine image
of the same solid, so z(M1) = z(L) = 0 and z(T1) = +-1 (or 0) are fixed. The drawing is mirror symmetric within 2 px, so mirror
corners share a depth. Free: z(ML), z(A), z(H1) on a grid (H1, H2 = the hidden corners at the ends of the dashed T1-M1, T2-M2).
For each lift: the convex hull; it MATCHES if its edges off the middle line (the edge-on cut y = 551, where any edges are hidden
from view) are exactly the drawn lines there, solid lines visible and dashed lines hidden (viewer at +z). Corner sets: all 12
points, without A, D, and without ML, MR. Reported: the codes of all matching lifts. Usage: x36z_lift.py. With Claude (Anthropic)."""
import itertools, os, sys
import numpy as np
from scipy.spatial import ConvexHull
from collections import Counter
P2 = {'L': (700, 494), 'T1': (755, 437.5), 'T2': (857.5, 437.5), 'R': (914, 492.5), 'ML': (700, 551), 'A': (715, 551),
      'M1': (752.5, 551), 'M2': (860, 551), 'D': (897.5, 551), 'MR': (914, 551), 'H1': (752.5, 551), 'H2': (860, 551)}
MIR = {'L': 'R', 'T1': 'T2', 'ML': 'MR', 'A': 'D', 'M1': 'M2', 'H1': 'H2'}
SOLID = {frozenset(e.split('-')) for e in 'T1-T2 T1-L T2-R L-ML R-MR L-A L-M1 R-D R-M2'.split()}
DASH = {frozenset(e.split('-')) for e in 'T1-H1 T2-H2'.split()}
MID = {'ML', 'A', 'M1', 'M2', 'D', 'MR', 'H1', 'H2'}
def code(F, E, n):
    fs = Counter(len(f) for f in F); dg = Counter()
    for e in E: dg.update(e)
    fmt = lambda C: ''.join(str(C[k]) if C[k] < 10 else f'({C[k]})' for k in range(max(C), 2, -1))
    return f'{fmt(fs)}-{fmt(Counter(dg.values()))}'
def hull(names, z):
    X = np.array([[P2[n][0], P2[n][1], z[n]] for n in names], float)
    h = ConvexHull(X); pl = {}
    for eq, s in zip(h.equations, h.simplices):
        k = tuple(np.round(eq / np.linalg.norm(eq[:3]), 6)); pl.setdefault(k, [set(), eq]); pl[k][0].update(s)
    F = [v[0] for v in pl.values()]; N = [v[1] for v in pl.values()]
    E = {frozenset((names[a], names[b])) for f in F for a in f for b in f if a < b and sum(1 for g in F if a in g and b in g) >= 2}
    vis = {e: any(N[k][2] > 1e-9 for k, f in enumerate(F) if {names[i] for i in f} >= e) for e in E}
    return F, E, vis, len(set().union(*F)) == len(names)
grid = np.round(np.arange(-3, 3.01, 0.25), 3)
found = Counter(); examples = {}; tried = 0
for drop in ((), ('A', 'D'), ('ML', 'MR')):
    names = [n for n in P2 if n not in drop]
    for sgn in (1, -1, 0):
        for zml, za, zh in itertools.product(grid, grid, grid):
            z = {'M1': 0.0, 'L': 0.0, 'T1': float(sgn), 'ML': zml, 'A': za, 'H1': zh}
            z.update({MIR[k]: v for k, v in list(z.items())})
            if any(abs(z['M1'] - z['H1']) < 1e-9 for _ in [0]): continue
            tried += 1
            try: F, E, vis, allc = hull(names, z)
            except Exception: continue
            if not allc: continue
            off = {e for e in E if not e <= MID}
            want = {e for e in SOLID | DASH if e <= set(names)}
            if off != want: continue
            if not all(vis[e] for e in SOLID if e in E) or any(vis[e] for e in DASH if e in E): continue
            c = code(F, E, len(names)); key = (drop, c, len(names), len(E), len(F)); found[key] += 1
            examples.setdefault(key, dict(z))
for k, v in sorted(found.items(), key=lambda t: -t[1]):
    print(f'dropped {k[0] or "none"}: {k[2]} corners, {k[3]} edges, {k[4]} faces, code {k[1]}: {v} lifts; e.g. depths {examples[k]}')
print('2024-28 among them:', any(k[1] == '2024-28' for k in found))
print('FINAL ok' if tried > 0 else 'FINAL FAIL: no lift tried')   # ok = the search ran; matches (or none) printed above
