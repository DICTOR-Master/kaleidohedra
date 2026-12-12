# Render: the Cleo-Icos in Zome colours (DICTO 12 Dec, decision 2): left one piece, right the 20-piece cluster round one
# centre ball; struts red (5-fold) and blue (2-fold) of one size, balls white; part counts from zome_check.py. With Claude (Anthropic).
import itertools, sys, numpy as np, matplotlib
matplotlib.use('Agg')
import matplotlib.pyplot as plt
from mpl_toolkits.mplot3d.art3d import Poly3DCollection
src = open(__file__.replace('render_zome.py', 'zome_check.py')).read()
g = {}; exec(src[:src.index("O = np.zeros(3)")], g)
piece, colour, ico, p = g['piece'], g['colour'], g['ico'], g['p']
O = np.zeros(3)
faces = [v for v in itertools.combinations(ico, 3) if all(abs(np.linalg.norm(a - b) - 2) < 1e-9 for a, b in itertools.combinations(v, 2))]
RED, BLUE = '#c8322b', '#2b5fa8'
def corners(f):
    pts = [O]
    for i, x in enumerate(f):
        others = [O] + [f[j] for j in range(3) if j != i]
        pts += [x + (y - x) / 3 for y in others]
    return np.array(pts)
def draw(ax, fl, title, view=(18, 32)):
    segs = {}
    for f in fl:
        for a, b in piece(O, list(f)):
            c = colour(b - a); n = int(round(np.linalg.norm(b - a) / g['UNIT'][c] * 1.5))
            for k in range(n):
                s = a + (b - a) * k / n; t = a + (b - a) * (k + 1) / n
                segs[tuple(sorted((tuple(np.round(s, 6)), tuple(np.round(t, 6)))))] = c
    for (s, t), c in segs.items():
        ax.plot(*zip(s, t), color=RED if c == 'red' else BLUE, lw=2.4, solid_capstyle='round')
    balls = np.array(sorted({q for k in segs for q in k}))
    ax.scatter(*balls.T, s=34, c='white', edgecolors='#444444', linewidths=0.8, depthshade=False)
    from scipy.spatial import ConvexHull
    for f in fl:
        P = corners(list(f)); h = ConvexHull(P)
        ax.add_collection3d(Poly3DCollection([P[s] for s in h.simplices], facecolor='#d9c9a3', edgecolor='none', alpha=0.10))
    r = np.abs(balls).max(); ax.set_xlim(-r, r); ax.set_ylim(-r, r); ax.set_zlim(-r, r)
    ax.set_box_aspect((1, 1, 1)); ax.set_axis_off(); ax.view_init(*view)
    ax.set_title(title, fontsize=12)
fig = plt.figure(figsize=(14, 7.4))
ax1 = fig.add_subplot(1, 2, 1, projection='3d'); ax2 = fig.add_subplot(1, 2, 2, projection='3d')
draw(ax1, faces[:1], 'one Cleo-Icos heptahedron: 12 red, 6 blue, 13 balls', view=(-12, 150))
draw(ax2, faces, 'the 20 round one centre ball: 84 red, 90 blue, 85 balls')
fig.text(0.02, 0.03, 'Zometool, red and blue only, one strut size (r1 with b1, or r2 with b2). The three edges from the centre are '
         'two reds in a row. The 20 make the 3D shadow of a 600-cell vertex star. With Claude (Anthropic). DICTO', fontsize=9, color='#555555')
fig.savefig(sys.argv[1], dpi=150, bbox_inches='tight'); print('saved', sys.argv[1])
