# Build sheet: one Cleo-Icos heptahedron in Zometool (DICTO 12 Dec: "zome-tool renders just one to get me started").
# Same size throughout (e.g. r1 and b1). Balls numbered in build order; struts red (pentagonal holes) and blue (rectangular
# holes). With Claude (Anthropic).
import itertools, sys, numpy as np, matplotlib
matplotlib.use('Agg')
import matplotlib.pyplot as plt
p = (1 + 5 ** .5) / 2
ico = [np.array(v, float) for a in (1, -1) for b in (1, -1) for v in ((0, a, b * p), (a, b * p, 0), (b * p, 0, a))]
f = [v for v in itertools.combinations(ico, 3) if all(abs(np.linalg.norm(x - y) - 2) < 1e-9 for x, y in itertools.combinations(v, 2))][0]
X = [x * 1.5 for x in f]             # icosahedron edge 3 struts: one strut = 1 unit of blue
O = np.zeros(3)
balls = [O]                                           # 1: centre
mids = [x / 3 for x in X]; balls += mids               # 2-4: middle of the two-red radial edges
tips = [2 * x / 3 for x in X]; balls += tips           # 5-7: end of the radial edges (one corner of each cut triangle)
cut = {}
for i in range(3):
    for j in range(3):
        if i != j: cut[(i, j)] = X[i] + (X[j] - X[i]) / 3
order = [(0, 1), (0, 2), (1, 0), (1, 2), (2, 0), (2, 1)]
balls += [cut[k] for k in order]                       # 8-13: the other corners of the cut triangles
RED, BLUE = '#c8322b', '#2b5fa8'
struts = []
for i in range(3): struts += [(O, mids[i], RED, 1), (mids[i], tips[i], RED, 1)]
for i in range(3):
    j, k = [m for m in range(3) if m != i]
    struts += [(tips[i], cut[(i, j)], RED, 2), (tips[i], cut[(i, k)], RED, 2), (cut[(i, j)], cut[(i, k)], BLUE, 2)]
for i, j in ((0, 1), (0, 2), (1, 2)): struts.append((cut[(i, j)], cut[(j, i)], BLUE, 3))
nr = sum(1 for s in struts if s[2] == RED); nb = sum(1 for s in struts if s[2] == BLUE)
assert (nr, nb, len(balls)) == (12, 6, 13), (nr, nb, len(balls))
fig = plt.figure(figsize=(13, 7.2))
ax = fig.add_axes([0.0, 0.05, 0.6, 0.9], projection='3d')
for a, b, c, step in struts:
    ax.plot(*zip(a, b), color=c, lw=4 if step == 1 else 3, solid_capstyle='round', alpha=1.0 if step < 3 else 0.9)
B = np.array(balls)
ax.scatter(*B.T, s=180, c='white', edgecolors='#333333', linewidths=1.2, depthshade=False)
for n, q in enumerate(balls, 1):
    ax.text(*(q + np.array([0.12, 0.12, 0.12])), str(n), fontsize=11, weight='bold', color='#222222')
r = np.abs(B).max(); ax.set_xlim(-0.2 * r, r); ax.set_ylim(-0.2 * r, r); ax.set_zlim(-0.2 * r, r)
c = B.mean(0); span = np.ptp(B, axis=0).max() * 0.62
ax.set_xlim(c[0] - span, c[0] + span); ax.set_ylim(c[1] - span, c[1] + span); ax.set_zlim(c[2] - span, c[2] + span)
ax.set_box_aspect((1, 1, 1)); ax.set_axis_off(); ax.view_init(20, 125)
t = fig.add_axes([0.6, 0.05, 0.4, 0.9]); t.axis('off')
lines = [('One Cleo-Icos heptahedron in Zometool', 15, 'bold'),
         ('Parts: 13 balls, 12 red, 6 blue, all one size (e.g. r1, b1).', 11, 'normal'),
         ('Red go into the pentagonal holes, blue into the rectangular ones.', 11, 'normal'), ('', 8, 'normal'),
         ('Step 1. Ball 1 is the centre (the kept corner). Push three', 11, 'normal'),
         ('   reds into it, 1 to 2, 1 to 3, 1 to 4, then a second red', 11, 'normal'),
         ('   straight on: 2 to 5, 3 to 6, 4 to 7 (two reds in a row).', 11, 'normal'),
         ('   The three red lines must be 5-fold neighbours: the ball', 11, 'normal'),
         ('   shows three pentagonal holes round one triangle hole.', 11, 'normal'), ('', 8, 'normal'),
         ('Step 2. At each end ball 5, 6, 7 make a small triangle:', 11, 'normal'),
         ('   two reds out from it and one blue across their ends', 11, 'normal'),
         ('   (balls 8-13). These are the three cut corners.', 11, 'normal'), ('', 8, 'normal'),
         ('Step 3. Three blues join the triangles: 8-10, 9-12, 11-13.', 11, 'normal'),
         ('   These are the middle thirds of the big face edges.', 11, 'normal'), ('', 8, 'normal'),
         ('Check: 7 faces (3 small triangles, 3 five-sided, 1 hexagon', 11, 'normal'),
         ('   opposite the centre). It fills space; 20 round one ball', 11, 'normal'),
         ('   make the shadow of a 600-cell vertex star.', 11, 'normal'), ('', 8, 'normal'),
         ('With your kits (24 red per size): up to 3 pieces round one', 11, 'normal'),
         ('   centre at one size (24 red, 16 blue, 25 balls).', 11, 'normal'),
         ('With Claude (Anthropic). DICTO', 9, 'normal')]
y = 0.97
for s, size, wgt in lines:
    t.text(0.0, y, s, fontsize=size, weight=wgt, color='#222222' if wgt == 'bold' else '#333333', va='top'); y -= 0.038 if s else 0.018
fig.savefig(sys.argv[1], dpi=150, bbox_inches='tight'); print('saved', sys.argv[1], nr, nb, len(balls))
