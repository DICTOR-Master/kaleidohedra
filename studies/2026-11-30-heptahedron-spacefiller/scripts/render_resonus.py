# Resonus of the pitted truncated icosahedron (30 Nov 2026; with Claude (Anthropic)), draft: the body see-through, and its 25
# Resonus planes as discs through the centre: 10 inherited from the icosahedron (parallel to the hexagons), 15 that are the
# icosahedron's Vacuus planes (parallel to the pit walls). Exact plane sets from resonus_vacuus.py.
import sys, itertools, numpy as np
import matplotlib; matplotlib.use('Agg'); import matplotlib.pyplot as plt
from mpl_toolkits.mplot3d.art3d import Poly3DCollection
from scipy.spatial import ConvexHull
OUT = sys.argv[1]
exec(open('layer2.py').read().split('def spawn')[0].replace('DEPTH = int(sys.argv[1]); ', ''))
tets = solids()['icosahedron']; I = np.array([v for v in {tuple(np.round(T[m], 9)) for T in tets for m in (1, 2, 3)}])
h = ConvexHull(I); res = {tuple(np.round(e[:3] * np.sign(e[np.argmax(np.abs(e[:3]) > 1e-9)]), 6)) for e in h.equations}
E = {tuple(sorted((a, b))) for s in h.simplices for a, b in itertools.combinations(s, 2) if abs(np.linalg.norm(I[a] - I[b]) - 3) < 1e-9}
def canon(n): n = n / np.linalg.norm(n); i = np.argmax(np.abs(n) > 1e-9); return tuple(np.round(n if n[i] > 0 else -n, 6))
vac = {canon(np.cross(I[a], I[b])) for a, b in E}; res = {canon(np.array(n)) for n in res}
assert len(res) == 10 and len(vac) == 15
faces = []
for T in tets:
    H = cut(T); hh = ConvexHull(H); g = {}
    for s, e in zip(hh.simplices, hh.equations):
        if abs(e[3]) > 1e-9: g.setdefault(tuple(np.round(e, 8)), set()).update(s)
    for e, vs in g.items():
        P = H[list(vs)]; c = P.mean(0); n = np.array(e[:3]); u = P[0] - c; u /= np.linalg.norm(u); w = np.cross(n, u)
        faces.append(P[np.argsort([np.arctan2((p - c) @ w, (p - c) @ u) for p in P])])
def disc(n, r=2.9, k=48):
    n = np.array(n); u = np.cross(n, [0.3, 0.5, 0.8]); u /= np.linalg.norm(u); w = np.cross(n, u)
    return [r * (np.cos(t) * u + np.sin(t) * w) for t in np.linspace(0, 2 * np.pi, k, endpoint=False)]
def circle(n, r=3.2, k=200):
    n = np.array(n); u = np.cross(n, [0.3, 0.5, 0.8]); u /= np.linalg.norm(u); w = np.cross(n, u)
    return np.array([r * (np.cos(t) * u + np.sin(t) * w) for t in np.linspace(0, 2 * np.pi, k)])
fig = plt.figure(figsize=(18, 7), dpi=150)
sets = [('(a) the body', [], []), ('(b) Sphericus of the icosahedron\'s 10 Resonus planes', res, []),
        ('(c) + the 15 Vacuus planes, now Resonus of the body', res, vac)]
for k, (title, A, B) in enumerate(sets):
    ax = fig.add_subplot(1, 3, k + 1, projection='3d'); ax.set_axis_off(); ax.view_init(elev=20, azim=-60)
    ax.add_collection3d(Poly3DCollection(faces, facecolor=(214/255, 160/255, 60/255, 0.85 if k == 0 else 0.25), edgecolor=(0.25, 0.2, 0.1, 0.8 if k == 0 else 0.25), linewidth=0.5))
    for n in A: c = circle(n); ax.plot(c[:, 0], c[:, 1], c[:, 2], color=(0.35, 0.38, 0.45), lw=1.6)
    for n in B: c = circle(n); ax.plot(c[:, 0], c[:, 1], c[:, 2], color=(0.08, 0.08, 0.08), lw=1.4, ls=(0, (5, 3)))
    ax.set_xlim(-3.2, 3.2); ax.set_ylim(-3.2, 3.2); ax.set_zlim(-3.2, 3.2); ax.set_box_aspect((1, 1, 1))
    ax.text2D(0.02, 0.02, title, transform=ax.transAxes, fontsize=12)
fig.suptitle('The cut turns the Vacuus into Resonus: grey = the icosahedron\'s Resonus (10), black dashed = its Vacuus (15), together the body\'s Resonus (25)', fontsize=13)
fig.savefig(OUT, bbox_inches='tight', facecolor='white'); print("FINAL ok")
