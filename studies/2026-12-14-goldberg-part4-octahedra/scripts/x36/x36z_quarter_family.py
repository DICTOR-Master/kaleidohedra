"""8-XXXVI (27 Dec 2026): the quarter Q = 16-I with z >= 0, x >= y has exactly the face structure of the drawing read literally
(x36z_sugihara.py LITERAL: octagon (the edge-on cut), hexagon, 3 quadrilaterals, 4 triangles; 12 corners, 19 edges), but at Part
IV's member (truncation 1/3, cap 1/4) its corners miss the drawn ones by 14.5 px rms under the best parallel view of any affine
image. Here 16-I's truncation t and cap c vary (sixteen(t, c) of x36y_quarter_view.py); for each member Q is rebuilt exactly, its
corners are labelled onto the drawing through the edge graph (every drawn line off the edge-on cut an edge of Q), and the best
2x3 map + offset gives the rms. Usage: x36z_quarter_family.py; ROT=1 instead keeps 16-I (Part IV member) and turns the second cut about the 2-fold axis z: X cut by a x - b y >= 0 (a = b is the mirror x >= y); X has the axis, so both halves are congruent quarters of 16-I and fill space. With Claude (Anthropic)."""
import os, sys, math, itertools, io, contextlib
from fractions import Fraction as F
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__))
src = open(os.path.join(HERE, 'x36y_quarter_view.py')).read()
g = {'__name__': 'q'}
with contextlib.redirect_stdout(io.StringIO()):
    exec(compile(src, 'x36y', 'exec'), g)
sixteen, clip, info = g['sixteen'], g['clip'], g['info']
P2 = {'L': (700, 494), 'T1': (755, 437.5), 'T2': (857.5, 437.5), 'R': (914, 492.5), 'ML': (700, 551), 'A': (715, 551),
      'M1': (752.5, 551), 'M2': (860, 551), 'D': (897.5, 551), 'MR': (914, 551), 'H1': (752.5, 551), 'H2': (860, 551)}
LINES = [tuple(e.split('-')) for e in 'T1-T2 T1-L T2-R L-ML R-MR L-A L-M1 R-D R-M2 T1-H1 T2-H2 M1-M2'.split()]
names = list(P2); X = np.array([P2[n] for n in names], float)
def edges_of(V):
    import scipy.spatial as sp
    pts = np.array([[float(c) for c in v] for v in V]); h = sp.ConvexHull(pts); pl = {}
    for eq, s in zip(h.equations, h.simplices):
        k = tuple(np.round(eq / np.linalg.norm(eq[:3]), 7)); pl.setdefault(k, set()).update(s)
    Fc = list(pl.values()); return pts, {frozenset((a, b)) for f in Fc for a in f for b in f if a < b and sum(1 for q in Fc if a in q and b in q) >= 2}, Fc
def best_fit(V):
    pts, E, Fc = edges_of(V)
    if len(pts) != 12: return None, len(pts), len(Fc)
    adj = {i: {j for e in E if i in e for j in e if j != i} for i in range(12)}
    order = sorted(names, key=lambda n: -sum(n in e for e in LINES)); best = [1e9]
    def rec(k, m):
        if k == len(order):
            idx = [m[n] for n in names]; A = np.hstack([pts[idx], np.ones((12, 1))]); s, *_ = np.linalg.lstsq(A, X, rcond=None)
            best[0] = min(best[0], math.sqrt(((A @ s - X) ** 2).sum(1).mean())); return
        n = order[k]; used = set(m.values())
        for v in range(12):
            if v in used: continue
            if all(m[o] in adj[v] for a, b in LINES for o in ((b,) if a == n else (a,) if b == n else ()) if o in m):
                m[n] = v; rec(k + 1, m); del m[n]
    rec(0, {}); return best[0], 12, len(Fc)
def quarter(t, c):
    P = sixteen(t, c)
    V = clip(P, [((0, 0, -1), 0), ((-1, 1, 0), 0)])
    return V
rows = []
if os.environ.get('ROT'):
    for a, b in sorted({(F(p, q), F(1)) for q in range(1, 9) for p in range(1, 33) if F(p, q) <= 6} | {(F(1), F(p, q)) for q in range(1, 9) for p in range(1, 33) if F(p, q) < 1}, key=lambda t: float(t[0] / t[1])):
        V = clip(sixteen(F(1, 3), F(1, 4)), [((0, 0, -1), 0), ((-a, b, 0), 0)])
        r, nv, nf = best_fit(V); rows.append((r if r is not None else 1e9, str(a), str(b), nv, nf))
for t in ([] if os.environ.get('ROT') else  [F(k, 24) for k in range(2, 12)]):
    for c in [F(k, 16) for k in range(1, 16)]:
        try: V = quarter(t, c)
        except Exception as e: continue
        r, nv, nf = best_fit(V)
        rows.append((r if r is not None else 1e9, str(t), str(c), nv, nf))
rows.sort()
print('best members (rms px, ' + ('cut a x - b y >= 0: a, b' if os.environ.get('ROT') else 'truncation t, cap c') + ', corners, faces):')
for r in rows[:10]: print('  ', round(r[0], 1), r[1:])
print('reference (mirror cut a = b = 1, or Part IV member t = 1/3, c = 1/4):', [round(r[0], 1) for r in rows if (r[1], r[2]) in (('1', '1'), ('1/3', '1/4'))])
print('FINAL ok' if rows else 'FINAL FAIL')
