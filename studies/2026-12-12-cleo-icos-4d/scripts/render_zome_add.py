# Build sheet: three Cleo-Icos heptahedra round one centre ball in Zometool (DICTO 12 Dec: "ok three pieces then"; his kits:
# 24 red per size). The three pieces round one icosahedron corner that need the fewest struts (zome_check.py search: 24 red,
# 16 blue, 25 balls, one size). Balls numbered piece by piece; shared struts drawn once. With Claude (Anthropic).
import itertools, sys, numpy as np, matplotlib
matplotlib.use('Agg')
import matplotlib.pyplot as plt
src = open(__file__.replace('render_zome_add.py', 'zome_check.py')).read()
g = {}; exec(src[:src.index("O = np.zeros(3)")], g)
piece, colour, ico, UNIT = g['piece'], g['colour'], g['ico'], g['UNIT']
O = np.zeros(3)
faces = [v for v in itertools.combinations(ico, 3) if all(abs(np.linalg.norm(a - b) - 2) < 1e-9 for a, b in itertools.combinations(v, 2))]
def segs_of(f):
    out = []
    for a, b in piece(O, list(f)):
        c = colour(b - a); n = int(round(np.linalg.norm(b - a) / UNIT[c] * 1.5))
        for k in range(n):
            s = (a + (b - a) * k / n) * 1.0; t = (a + (b - a) * (k + 1) / n) * 1.0
            out.append((tuple(np.round(s, 6)), tuple(np.round(t, 6)), c))
    return out
best = None
for S in itertools.combinations(range(20), 3):
    segs = {}
    for i in S:
        for s, t, c in segs_of(faces[i]): segs[tuple(sorted((s, t)))] = c
    red = sum(1 for c in segs.values() if c == 'red'); blue = len(segs) - red
    balls = {p for k in segs for p in k}
    if red <= 24 and (best is None or (red, blue) < best[1:3]): best = (S, red, blue, len(balls), segs)
S, red, blue, nballs, segs = best
print('three pieces', S, red, 'red', blue, 'blue', nballs, 'balls')
# number balls piece by piece (centre first)
order = [tuple(np.round(O, 6))]
for i in S:
    for s, t, c in segs_of(faces[i]):
        for q in (s, t):
            if q not in order: order.append(q)
num = {q: n + 1 for n, q in enumerate(order)}
piece_balls = []
seen = {order[0]}
for i in S:
    nb = []
    for s, t, c in segs_of(faces[i]):
        for q in (s, t):
            if q not in seen: seen.add(q); nb.append(num[q])
    piece_balls.append(sorted(set(nb)))
RED, BLUE = '#c8322b', '#2b5fa8'; SHADE = ['#f2e6c9', '#dfe9f3', '#e7f0dc']
fig = plt.figure(figsize=(14, 7.6))
ax = fig.add_axes([0.0, 0.03, 0.58, 0.94], projection='3d')
from mpl_toolkits.mplot3d.art3d import Poly3DCollection
from scipy.spatial import ConvexHull
for k, i in enumerate(S):
    P = np.array(sorted({q for s, t, c in segs_of(faces[i]) for q in (s, t)}))
    h = ConvexHull(P); ax.add_collection3d(Poly3DCollection([P[x] for x in h.simplices], facecolor=SHADE[k], edgecolor='none', alpha=0.35))
first = {tuple(sorted((a, b))) for a, b, c in segs_of(faces[S[0]])}
new = {k: c for k, c in segs.items() if k not in first}
for (s_, t_), c in segs.items():
    if (s_, t_) in first: ax.plot(*zip(s_, t_), color='#bbbbbb', lw=2.2, solid_capstyle='round')
    else: ax.plot(*zip(s_, t_), color=RED if c == 'red' else BLUE, lw=3.8, solid_capstyle='round')
nred = sum(1 for c in new.values() if c == 'red'); nblue = len(new) - nred
B = np.array(order)
built = {q for a, b, c in segs_of(faces[S[0]]) for q in (a, b)}
for q in order:
    ax.scatter(*np.array(q).reshape(3, 1), s=90, c='#e6e6e6' if q in built else 'white', edgecolors='#999999' if q in built else '#222222', linewidths=1.1, depthshade=False)
cen = B.mean(0)
for q, n in num.items():
    if q in built and n != 1: continue
    off = (np.array(q) - cen); off = off / (np.linalg.norm(off) + 1e-9) * 0.28
    ax.text(q[0] + off[0], q[1] + off[1], q[2] + off[2], str(n), fontsize=9.5, weight='bold', color='#111111', zorder=10,
            bbox=dict(boxstyle='round,pad=0.12', fc='white', ec='#999999', lw=0.5, alpha=0.9))
c = B.mean(0); span = np.ptp(B, axis=0).max() * 0.6
ax.set_xlim(c[0] - span, c[0] + span); ax.set_ylim(c[1] - span, c[1] + span); ax.set_zlim(c[2] - span, c[2] + span)
ax.set_box_aspect((1, 1, 1)); ax.set_axis_off()
d = np.array(faces[S[0]]).mean(0) + np.array(faces[S[1]]).mean(0) + np.array(faces[S[2]]).mean(0)
az = np.degrees(np.arctan2(d[1], d[0])); el = np.degrees(np.arcsin(d[2] / np.linalg.norm(d)))
ax.view_init(el * 0.6 + 10, az + 20)
t = fig.add_axes([0.6, 0.03, 0.4, 0.94]); t.axis('off')
L = [('From your one piece to three', 15, 'bold'),
     ('Grey: the piece you have built (centre ball 1).', 11, 'normal'),
     (f'Colour: what to add: {nred} red, {nblue} blue, {len(order) - len(built)} balls,', 11, 'normal'),
     ('   the same size as your piece.', 11, 'normal'), ('', 8, 'normal'),
     (f'Piece 2 (blue tint): balls {piece_balls[1][0]}-{piece_balls[1][-1]}.', 11, 'normal'),
     (f'Piece 3 (green tint): balls {piece_balls[2][0]}-{piece_balls[2][-1]}.', 11, 'normal'), ('', 8, 'normal'),
     ('Each new piece shares with what is built: two centre lines', 11, 'normal'),
     ('   (two reds each), the blue between their ends, and one red', 11, 'normal'),
     ('   of each corner triangle there. It adds 6 red, 5 blue, 6 balls.', 11, 'normal'),
     ('From the centre: a new line of two reds; at its end a small', 11, 'normal'),
     ('   triangle (2 red, 1 blue); then the blues that join the', 11, 'normal'),
     ('   triangles. Red: pentagonal holes; blue: rectangular.', 11, 'normal'), ('', 8, 'normal'),
     ('Totals for the three: 24 red, 16 blue, 25 balls of one size.', 11, 'normal'),
     ('With Claude (Anthropic). DICTO', 9, 'normal')]
y = 0.97
for s, size, wgt in L:
    t.text(0.0, y, s, fontsize=size, weight=wgt, color='#222222', va='top'); y -= 0.04 if s else 0.018
fig.savefig(sys.argv[1], dpi=150, bbox_inches='tight'); print('saved')
