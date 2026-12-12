# Figure: the 14-cap rim-node ball with grooves = the face boundaries (12 pentagons, 2 hexagons), front and back, sockets brown,
# closing caps pale, the two hexagon caps (13, 14) outlined; plus a flat map of the faces. With Claude (Anthropic).
import sys, numpy as np
src = open('ball14.py').read().split("NAMES += ['closing cap'] * 8")[0]
exec(src)
from scipy.spatial import SphericalVoronoi
sv = SphericalVoronoi(W, radius=1.0); sv.sort_vertices_of_regions()
def arc(a, b, k=30):
    om = np.arccos(np.clip(a @ b, -1, 1)); t = np.linspace(0, 1, k)
    return np.array([(np.sin((1 - s) * om) * a + np.sin(s * om) * b) / np.sin(om) for s in t])
edges = set()
for r in sv.regions:
    for i in range(len(r)): a, b = r[i], r[(i + 1) % len(r)]; edges.add((min(a, b), max(a, b)))
up = n(W[12] - W[13]) if abs(W[12] @ W[13]) < .99 else W[12]          # axis through the two hexagon caps
def frame(view):
    z = view; x = n(np.cross([0.0, 0.0, 1.0] if abs(z[2]) < .9 else [1.0, 0, 0], z)); y = np.cross(z, x); return x, y, z
fig = plt.figure(figsize=(16, 6.4))
for col, (vw, title) in enumerate([(n(W[0] + W[2] + W[4]), 'front (sockets side)'), (-n(W[0] + W[2] + W[4]), 'back')]):
    ax = fig.add_subplot(1, 3, col + 1); x, y, z = frame(vw)
    ax.add_patch(plt.Circle((0, 0), 1, fc='#f3efe6', ec='#555', lw=1))
    for a, b in edges:
        P = arc(sv.vertices[a], sv.vertices[b]); vis = P @ z > 0
        Q = np.c_[P @ x, P @ y]
        for seg in np.split(np.arange(len(P)), np.where(np.diff(vis.astype(int)) != 0)[0] + 1):
            if vis[seg[0]]: ax.plot(Q[seg, 0], Q[seg, 1], color='#222', lw=2.2, zorder=5)
    rho = np.arcsin(0.5 / 1.18)                      # angular radius of a cap (centre at 1.18 d, diameter d)
    for k, v in enumerate(W):
        e1 = n(np.cross(v, [0.3, 0.5, 0.8])); e2 = np.cross(v, e1)
        C = np.array([np.cos(rho) * v + np.sin(rho) * (np.cos(t) * e1 + np.sin(t) * e2) for t in np.linspace(0, 2 * np.pi, 121)])
        vis = C @ z > 0
        if not vis.any(): continue
        Q = np.c_[C @ x, C @ y]
        c = '#7a4a1e' if k < 6 else '#e8dfcc'
        if vis.all():
            ax.add_patch(plt.Polygon(Q, closed=True, fc=c, ec='#c0392b' if k >= 12 else '#333', lw=3 if k >= 12 else 1, alpha=.9, zorder=3))
        else:   # partly behind: draw the visible part closed along the outline
            idx = np.roll(np.arange(121), -int(np.argmin(vis)))
            Qv = Q[idx][vis[idx]]
            if len(Qv) > 2:
                ax.add_patch(plt.Polygon(Qv, closed=True, fc=c, ec='#333', lw=1, alpha=.9, zorder=3))
        if v @ z > 0.25:
            ax.text(v @ x, v @ y, str(k + 1), ha='center', va='center', fontsize=11, color='white' if k < 6 else 'black', weight='bold', zorder=4)
    ax.set_xlim(-1.15, 1.15); ax.set_ylim(-1.15, 1.15); ax.set_aspect('equal'); ax.axis('off'); ax.set_title(title)
ax = fig.add_subplot(1, 3, 3); ax.axis('off')
txt = ['Grooves for the 14-cap rim-node ball', '',
       'Each cap sits in the middle of its own face; the grooves are',
       'the face edges (points equally far from two caps).',
       '12 pentagons and 2 hexagons, as the 12 pentagons of the',
       'pit and centre hubs, with two hexagons added.', '',
       'Brown: the 6 socket caps (1 pit strut; 2, 4, 6 rim struts;',
       '3, 5 struts to the hexagon middles). Pale: closing caps.',
       'Red ring: caps 13 and 14, the two hexagons: they mark the',
       'axis of the ball for orientation.', '',
       '27 of the 36 groove segments run between caps that are tied;',
       '9 run between caps that are near but not tied.',
       'Caps 50.25 degrees apart at the closest.', '', 'With Claude (Anthropic). DICTO']
for i, t in enumerate(txt): ax.text(0, 1 - i * 0.06, t, fontsize=12 if i else 15, weight='bold' if i == 0 else 'normal', transform=ax.transAxes)
fig.savefig(sys.argv[1], dpi=140, bbox_inches='tight'); print('saved')
