# Bain-path slider frames (DICTO 7 Dec 2026): plain cell, Hybrid-Vacuus (the 8 odd hexagons excavated: each hexagon's pit is the pyramid
# from the face to a tip on its axis at half the face distance; definition #123 §3, here applied to one face kind only), and a hybrid star
# (spikes on the four-sided faces: pyramids outward to a tip at 1.6 x the face distance). Columns c/a = 1 (bcc), 1.15, 1.30, sqrt2 (fcc).
# With Claude (Anthropic). Float. Faces are classed by the neighbour they face (body-centre neighbour = the hexagons, blue; axial neighbour = four-sided faces, sand), so the same faces stay marked when the hexagons fold into rhombi at the fcc end.
import itertools, numpy as np
exec(open('bain_cells.py').read().split('def describe')[0].replace('def cell(r):', 'def cell_raw(r):'))
from scipy.spatial import HalfspaceIntersection
def faces(r):
    a = (2 / r) ** (1 / 3); c = r * a; pts = []
    for i, j, k in itertools.product(range(-2, 3), repeat=3):
        pts.append(np.array([i * a, j * a, k * c])); pts.append(np.array([(i + .5) * a, (j + .5) * a, (k + .5) * c]))
    P = np.array([p for p in pts if np.linalg.norm(p) > 1e-9]); nn = np.linalg.norm(P, axis=1); N = P / nn[:, None]; d = nn / 2
    V = HalfspaceIntersection(np.c_[N, -d], np.zeros(3)).intersections; U = np.unique(np.round(V, 9), axis=0); F = []
    for q, (n, h) in enumerate(zip(N, d)):
        body = abs(abs(P[q][0]) % a - a / 2) < 1e-9                       # faces toward body-centre neighbours (the hexagons)
        on = U[np.abs(U @ n - h) < 1e-8]
        if len(on) < 3: continue
        cc = on.mean(0); u = on[0] - cc; u /= np.linalg.norm(u); w = np.cross(n, u)
        F.append((n, h, on[np.argsort(np.arctan2((on - cc) @ w, (on - cc) @ u))], body))
    return F
BLUE, SAND, GREY = (0.45, 0.62, 0.85, 0.95), (0.86, 0.80, 0.66, 0.95), (0.75, 0.75, 0.75, 0.95)
def build(r, mode):
    out = []
    for n, h, f, body in faces(r):
        col = BLUE if body else SAND
        if mode == 'vac' and body:
            tip = n * h * 0.5
            for k in range(len(f)): out.append((np.array([f[k], f[(k + 1) % len(f)], tip]), BLUE))
        elif mode == 'star' and not body:
            tip = n * h * 1.6
            for k in range(len(f)): out.append((np.array([f[k], f[(k + 1) % len(f)], tip]), SAND))
        else: out.append((f, col))
    return out
import matplotlib; matplotlib.use('Agg'); import matplotlib.pyplot as plt
from mpl_toolkits.mplot3d.art3d import Poly3DCollection
R = [1.0, 1.15, 1.30, 2 ** .5]; rows = [('plain cell', 'plain'), ('Hybrid-Vacuus: hexagons excavated', 'vac'), ('hybrid star: spikes on four-sided faces', 'star')]
fig = plt.figure(figsize=(15, 11))
for i, (rt, mode) in enumerate(rows):
    for j, r in enumerate(R):
        ax = fig.add_subplot(3, 4, 4 * i + j + 1, projection='3d'); B = build(r, mode)
        ax.add_collection3d(Poly3DCollection([p for p, _ in B], facecolors=[c for _, c in B], edgecolor=(0.2, 0.2, 0.2), lw=0.35))
        lim = 1.25; ax.set_xlim(-lim, lim); ax.set_ylim(-lim, lim); ax.set_zlim(-lim, lim); ax.set_box_aspect((1, 1, 1)); ax.view_init(18, 32); ax.set_axis_off()
        if i == 0: ax.set_title(f'c/a = {r:.3f}' + (' (bcc)' if r == 1 else ' (fcc)' if r > 1.414 else ''), fontsize=10)
        if j == 0: ax.text2D(-0.05, 0.5, rt, transform=ax.transAxes, rotation=90, va='center', fontsize=9)
fig.suptitle('The Bain path: truncated octahedron (bcc) to rhombic dodecahedron (fcc), with odd hexagons between  ·  DICTO', fontsize=11)
fig.savefig('../figures/bain_path.png', dpi=100, bbox_inches='tight'); print('FINAL ok' if len(faces(1.0)) == 14 and len(faces(2 ** .5)) == 12 else 'FINAL FAIL')
