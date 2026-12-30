# Figures 1 and 2 of the draft "Half-cube, lattice ladder, dodecahedron and icosahedron heptahedra" (30 Dec 2026; with Claude (Anthropic)).
# Drawing only (floating point); every fact shown is proved exactly in the study scripts halfcube_two_groupings.py and fcc_bcc_one_piece.py.
# Element colours (DICTO square): O yellow (232,200,82), T red (205,62,40); grey glass = the other half or other pieces.
# usage: python3 fig_ladder.py OUTDIR LOGO.png
import sys, random
import numpy as np
import matplotlib; matplotlib.use('Agg')
import matplotlib.pyplot as plt
from mpl_toolkits.mplot3d.art3d import Poly3DCollection
from scipy.spatial import ConvexHull
from PIL import Image

OUT, LOGO = sys.argv[1], sys.argv[2]
YEL = np.array((232, 200, 82)) / 255; YEL2 = YEL * 0.72
RED = np.array((205, 62, 40)) / 255; RED2 = RED * 0.70
GREY = np.array((160, 160, 160)) / 255

QV = np.array([(0, 0, 0), (1, 0, 0), (0, 1, 0), (0, 0, 1)] +
              [p for p in [(1, .5, 0), (1, 0, .5), (.5, 1, 0), (0, 1, .5), (.5, 0, 1), (0, .5, 1)]], float)  # Q = unit cube cap x+y+z <= 3/2

def faces(V):
    V = np.asarray(V, float); h = ConvexHull(V); out = {}
    for s, eq in zip(h.simplices, h.equations):
        k = tuple(np.round(eq, 6)); out.setdefault(k, set()).update(s)
    F = []
    for k, idx in out.items():
        P = V[list(idx)]; c = P.mean(0); n = np.array(k[:3])
        e1 = P[0] - c; e1 /= np.linalg.norm(e1); e2 = np.cross(n, e1)
        F.append(P[np.argsort([np.arctan2(np.dot(p - c, e2), np.dot(p - c, e1)) for p in P])])
    return F

def draw(ax, V, col, alpha, lw=0.5, ec=(0.12, 0.12, 0.12)):
    ax.add_collection3d(Poly3DCollection(faces(V), facecolors=[(*col, alpha)], edgecolors=[ec], linewidths=lw))

def setup(ax, c, lim, elev=20, azim=35):
    ax.set_xlim(c[0] - lim, c[0] + lim); ax.set_ylim(c[1] - lim, c[1] + lim); ax.set_zlim(c[2] - lim, c[2] + lim)
    ax.set_box_aspect((1, 1, 1)); ax.set_axis_off(); ax.view_init(elev=elev, azim=azim)

def half(m, u, near):
    """half of the unit cube with min corner m, cut normal to the diagonal from corner m+u; near = the half holding corner m+u"""
    m = np.array(m, float); u = np.array(u); P = QV if near else 1 - QV
    return np.array([[m[k] + (p[k] if u[k] == 0 else 1 - p[k]) for k in range(3)] for p in P])

def logo(path):
    im = Image.open(path).convert('RGBA'); lg = Image.open(LOGO).convert('RGBA')
    s = int(im.size[1] * 0.085); lg = lg.resize((s, int(s * lg.size[1] / lg.size[0])))
    im.alpha_composite(lg, (im.size[0] - s - 12, im.size[1] - lg.size[1] - 12)); im.convert('RGB').save(path)

def cubes_wire(ax, ms):
    for m in ms:
        m = np.array(m, float)
        for a in range(3):
            for b in (0, 1):
                for c in (0, 1):
                    p = m.copy(); q = m.copy(); o = [k for k in range(3) if k != a]
                    p[o[0]] += b; p[o[1]] += c; q[o[0]] += b; q[o[1]] += c; q[a] += 1
                    ax.plot(*np.vstack([p, q]).T, color=(0.45, 0.45, 0.45), lw=0.5)

# ---------- Figure 1: the half-cube ----------
fig = plt.figure(figsize=(11, 10), dpi=120)
# (a) Q + its point reflection = the cube
ax = fig.add_subplot(2, 2, 1, projection='3d')
draw(ax, half((0, 0, 0), (0, 0, 0), True), YEL, 0.92); draw(ax, half((0, 0, 0), (0, 0, 0), False), GREY, 0.18)
setup(ax, (.5, .5, .5), 0.72); ax.set_title('the half-cube Q (yellow) and its point\nreflection (grey glass) make the cube', fontsize=12)
# (b) the 8 cubes of [-1,1]^3, each cut toward its bcc corners: the 8 halves at 0 make the truncated octahedron
ax = fig.add_subplot(2, 2, 2, projection='3d')
ms = [(a, b, c) for a in (-1, 0) for b in (-1, 0) for c in (-1, 0)]
for m in ms:
    u = tuple(int(x) % 2 for x in m)                     # the all-even corner m+u (here the origin)
    draw(ax, half(m, u, True), YEL if sum(m) % 2 == 0 else YEL2, 0.55, lw=0.45)
    draw(ax, half(m, u, False), GREY, 0.06, lw=0.25, ec=(0.5, 0.5, 0.5))
setup(ax, (0, 0, 0), 1.05); ax.set_title('8 cubes, each cut toward its two bcc\ncorners: the 8 halves at the centre make\nthe truncated octahedron', fontsize=12)
# (c) the second grouping: a 2x2x1 box of the truncated-octahedron tiling, 8 pieces
ax = fig.add_subplot(2, 2, 3, projection='3d')
ms = [(a, b, 0) for a in (0, 1) for b in (0, 1)]
for m in ms:
    u = tuple(int(x) % 2 for x in m)
    draw(ax, half(m, u, True), YEL, 0.6, lw=0.45); draw(ax, half(m, u, False), YEL2, 0.6, lw=0.45)
setup(ax, (1, 1, .5), 1.15); ax.set_title('second grouping of 8: the box\n[0,2] x [0,2] x [0,1] of the same tiling\n(4 cubes, 8 half-cubes)', fontsize=12)
# (d) free diagonals: each cube cut along any of its 4 diagonals (one choice drawn)
ax = fig.add_subplot(2, 2, 4, projection='3d'); random.seed(7)
ms = [(a, b, c) for a in (0, 1) for b in (0, 1) for c in (0, 1)]
for m in ms:
    u = (0, random.randint(0, 1), random.randint(0, 1))
    draw(ax, half(m, u, True), YEL, 0.55, lw=0.45); draw(ax, half(m, u, False), YEL2, 0.55, lw=0.45)
setup(ax, (1, 1, 1), 1.15); ax.set_title('free diagonals: each cube cut along any\nof its 4 body diagonals (one choice of\nthe uncountably many drawn)', fontsize=12)
plt.tight_layout(); p = f'{OUT}/fig1-halfcube.png'; plt.savefig(p, dpi=120, bbox_inches='tight', pad_inches=0.15); plt.close(); logo(p)

# ---------- Figure 2: the ladder Z^3 > B > F ----------
d = np.array([(1, 1, 1), (1, -1, -1), (-1, 1, -1), (-1, -1, 1)], float)
def thalf(i, near):
    M = np.array([d[j] for j in range(4) if j != i]).T     # columns d_j, j != i
    P = QV if near else 1 - QV
    return (M @ P.T).T
fig = plt.figure(figsize=(11, 10), dpi=120)
ax = fig.add_subplot(2, 2, 1, projection='3d')
draw(ax, half((0, 0, 0), (0, 0, 0), True), YEL, 0.92); draw(ax, half((0, 0, 0), (0, 0, 0), False), GREY, 0.18)
setup(ax, (.5, .5, .5), 0.72); ax.set_title('O: 2 pieces = the cube,\na primitive cell of Z$^3$ (sc)', fontsize=12)
ax = fig.add_subplot(2, 2, 2, projection='3d')
for s in [(a, b, c) for a in (1, -1) for b in (1, -1) for c in (1, -1)]:
    draw(ax, QV * np.array(s), YEL if np.prod(s) > 0 else YEL2, 0.6, lw=0.45)
setup(ax, (0, 0, 0), 1.0); ax.set_title('O: 8 pieces = the truncated octahedron,\nthe Voronoi cell of B (bcc)', fontsize=12)
ax = fig.add_subplot(2, 2, 3, projection='3d')
draw(ax, thalf(3, True), RED, 0.92); draw(ax, thalf(3, False), GREY, 0.18)
c4 = -d[3] / 2; setup(ax, c4, 1.3, elev=28, azim=-60); ax.set_title('T: 2 pieces = the 109.47$^\\circ$ rhombohedron\non d$_1$, d$_2$, d$_3$, a primitive cell of B (bcc)', fontsize=12)
ax = fig.add_subplot(2, 2, 4, projection='3d')
for i in range(4):
    draw(ax, thalf(i, True), RED, 0.55, lw=0.45); draw(ax, thalf(i, False), RED2, 0.55, lw=0.45)
setup(ax, (0, 0, 0), 2.0, elev=18, azim=20); ax.set_title('T: 8 pieces (4 rhombohedra, each halved)\n= the rhombic dodecahedron,\nthe Voronoi cell of F (fcc)', fontsize=12)
plt.tight_layout(); p = f'{OUT}/fig2-ladder.png'; plt.savefig(p, dpi=120, bbox_inches='tight', pad_inches=0.15); plt.close(); logo(p)
print('FINAL ok (figures written)')
