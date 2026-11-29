# First Vacuus render of the pitted truncated icosahedron (30 Nov 2026, DICTO "can you do an initial render of the icosahedra";
# with Claude (Anthropic)). DICTO's Vacuus (#120): the plates through the centre and each edge of a solid. Body = the twenty
# Cleo-Icos heptahedra; outer faces = piece faces not through the centre O (hexagons and pit walls); each plate = triangle (O, a, b)
# for a surface edge ab. Matplotlib see-through draft (not the house renderer).
import sys, itertools, numpy as np
import matplotlib; matplotlib.use('Agg'); import matplotlib.pyplot as plt
from mpl_toolkits.mplot3d.art3d import Poly3DCollection
from scipy.spatial import ConvexHull
OUT = sys.argv[1]
P = (1 + 5 ** 0.5) / 2
I = []
for s1 in (1, -1):
    for s2 in (1, -1): I += [(0, s1, s2 * P), (s1, s2 * P, 0), (s2 * P, 0, s1)]
I = np.array(I, float) * 1.5
tri = [c for c in itertools.combinations(range(12), 3) if all(abs(np.linalg.norm(I[a] - I[b]) - 3) < 1e-9 for a, b in itertools.combinations(c, 2))]
O = np.zeros(3); faces_out = []
for t in tri:
    T = [O] + [I[k] for k in t]
    H = np.array([O] + [2 / 3 * T[x] + 1 / 3 * T[y] for x in (1, 2, 3) for y in range(4) if y != x])
    h = ConvexHull(H)
    groups = {}
    for s, eq in zip(h.simplices, h.equations):
        groups.setdefault(tuple(np.round(eq, 9)), set()).update(s)
    for eq, vs in groups.items():
        if abs(eq[3]) < 1e-9: continue                     # plane through O: inner face
        pts = H[list(vs)]; c = pts.mean(0); n = np.array(eq[:3])
        u = pts[0] - c; u /= np.linalg.norm(u); w = np.cross(n, u)
        pts = pts[np.argsort([np.arctan2(np.dot(p - c, w), np.dot(p - c, u)) for p in pts])]
        faces_out.append(pts)
edges = {}
for F in faces_out:
    for a, b in zip(F, np.roll(F, -1, 0)):
        k = tuple(sorted([tuple(np.round(a, 7)), tuple(np.round(b, 7))])); edges[k] = (a, b)
plates = [np.array([O, a, b]) for a, b in edges.values()]
fig = plt.figure(figsize=(16, 8), dpi=150)
for k, show_body in enumerate((True, False)):
    ax = fig.add_subplot(1, 2, k + 1, projection='3d'); ax.set_axis_off(); ax.view_init(elev=18, azim=-62)
    if show_body: ax.add_collection3d(Poly3DCollection(faces_out, facecolor=(214/255, 160/255, 60/255, 0.10), edgecolor=(0.35, 0.28, 0.15, 0.8), linewidth=0.6))
    ax.add_collection3d(Poly3DCollection(plates, facecolor=(0.47, 0.52, 0.59, 0.07), edgecolor=(0.30, 0.34, 0.40, 0.35), linewidth=0.3))
    r = 3.0; ax.set_xlim(-r, r); ax.set_ylim(-r, r); ax.set_zlim(-r, r); ax.set_box_aspect((1, 1, 1))
    ax.set_title(['(a) the pitted truncated icosahedron (see-through) with its Vacuus', '(b) the Vacuus alone'][k], fontsize=13)
fig.suptitle(f'Vacuus of the twenty Cleo-Icos heptahedra: {len(plates)} plates through the centre and each edge (first draft)', fontsize=14)
fig.savefig(OUT, bbox_inches='tight', facecolor='white')
print(f"{len(faces_out)} outer faces, {len(plates)} edges/plates;", "FINAL ok" if len(faces_out) == 20 * 4 and len(plates) == 90 + 60 else "FINAL CHECK (counts differ from 80 faces, 150 edges)")
