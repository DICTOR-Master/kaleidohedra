"""Part VI (28 Dec 2026): drawing check for 10-X and 10-XI. The exact 13-I (a = 1/6, h^2 = 1/20) seen along its 2-fold axis
(direction (1, -1, 0)), as in Goldberg's 1982 drawings of 10-X and 10-XI: horizontal = (x + y - 1/2)/sqrt2, vertical = z (real
metric), the kept half solid (hidden edges dashed), the other half's outline dashed, the cut plane through the axis.
Halves at slope s = q/p of the plane p(x + y - 1/2) + q z = 0 (z in units of h). Usage: draw13_ten.py [tilt_deg a_num a_den h2_num h2_den]; output results/draw13_ten[-args].png.
With Claude (Anthropic)."""
import os, sys, math
from fractions import Fraction as Fr
K = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..'))
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'results', 'draw13_ten' + ('-' + '-'.join(sys.argv[1:]) if len(sys.argv) > 1 else '') + '.png')
P5 = os.path.join(K, '2026-12-23-goldberg-part5-enneahedra', 'scripts')
__file__ = os.path.join(P5, 'attempt13b.py'); HERE = P5
src = open(os.path.join(P5, 'attempt13b.py')).read(); exec(src[:src.index('seen = {}')])
src = open(os.path.join(P5, 'check13b.py')).read(); exec(src[src.index('def cellVH'):src.index('ok = True')])
import matplotlib; matplotlib.use('Agg'); import matplotlib.pyplot as plt
A_, H2_ = (Fr(int(sys.argv[2]), int(sys.argv[3])), Fr(int(sys.argv[4]), int(sys.argv[5]))) if len(sys.argv) > 5 else (Fr(1, 6), Fr(1, 20)); h = math.sqrt(float(H2_))
V, Hh = cellVH((A_, Fr(1, 2) - A_, 0), A_, H2_)
def clean(act):
    W = polyF(act); act = [nd for nd in act if sum(1 for v in W if dot(nd[0], v) == nd[1]) >= 3]; return polyF(act), act
def edges(W, act):
    E = []
    for i in range(len(W)):
        for j in range(i + 1, len(W)):
            com = [nd for nd in act if dot(nd[0], W[i]) == nd[1] and dot(nd[0], W[j]) == nd[1]]
            if len(com) >= 2:
                # an edge iff no third corner lies on the line segment's two planes beyond: check the two planes meet only along W[i]W[j]
                E.append((i, j, com))
    return E
T = math.radians(float(sys.argv[1]) if len(sys.argv) > 1 else 15)
def R(v): return (float(v[0]), float(v[1]), float(v[2]) * h)
eU, eW, eZ = (1 / math.sqrt(2), 1 / math.sqrt(2), 0.0), (1 / math.sqrt(2), -1 / math.sqrt(2), 0.0), (0.0, 0.0, 1.0)
d = tuple(math.cos(T) * eW[k] - math.sin(T) * eU[k] for k in range(3))          # towards the viewer
up0 = tuple(-x for x in eU); ud = sum(up0[k] * d[k] for k in range(3)); up = tuple(up0[k] - ud * d[k] for k in range(3))
nu = math.sqrt(sum(x * x for x in up)); up = tuple(x / nu for x in up)
def P(v):
    r = R(v); return (sum(r[k] * eZ[k] for k in range(3)), sum(r[k] * up[k] for k in range(3)))
def visible(n): return n[0] * d[0] + n[1] * d[1] + float(n[2]) / h * d[2] > 0
CASES = [(Fr(-1), 'slope -1 (plane through two rhomb corners)'), (Fr(-73, 100), 'slope -73/100'), (Fr(-3, 2), 'slope -3/2')]
fig, axs = plt.subplots(1, len(CASES), figsize=(5 * len(CASES), 6))
for ax, (s, title) in zip(axs, CASES):
    n = (Fr(1), Fr(1), s); W, act = clean(Hh + [(n, Fr(1, 2))]); sg = sig(W, act)
    for (i, j, com) in edges(V, Hh):
        a, b = P(V[i]), P(V[j]); ax.plot([a[0], b[0]], [a[1], b[1]], color='0.7', lw=1, ls=(0, (4, 3)))
    for (i, j, com) in edges(W, act):
        vis = any(visible(nd[0]) for nd in com)
        a, b = P(W[i]), P(W[j]); ax.plot([a[0], b[0]], [a[1], b[1]], color='k', lw=1.6 if vis else 1.0, ls='-' if vis else (0, (5, 3)))
    ax.set_title(f'{title}\nkept half {sg}', fontsize=9); ax.set_aspect('equal'); ax.axis('off')
fig.suptitle(f'cell {sig(V, Hh)} at a = {A_}, h^2 = {H2_}, seen along its 2-fold axis (tilt {math.degrees(T):.0f} deg); kept half black (hidden dashed), other half grey', fontsize=10)
plt.savefig(OUT, dpi=110, bbox_inches='tight'); print('wrote', OUT)
