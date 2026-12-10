# The dodecahedron with two opposite roofs removed (DICTO 10 Dec 2026: "four pentagons, two squares and four low isosceles
# triangles" + "yes it has the four quads, render it"). Flat faces, four views. With Claude (Anthropic).
import numpy as np, itertools
from scipy.spatial import ConvexHull, HalfspaceIntersection
import matplotlib; matplotlib.use("Agg"); import matplotlib.pyplot as plt
from mpl_toolkits.mplot3d.art3d import Poly3DCollection
p = (1 + 5 ** .5) / 2
V = [np.array(v, float) for v in itertools.product((-1, 1), repeat=3)]
for a in (-1, 1):
    for b in (-1, 1): V += [np.array(v, float) for v in ((0, a / p, b * p), (a / p, b * p, 0), (b * p, 0, a / p))]
V = np.array(V) * (p / 2)                       # edge 1; the inside cube has edge phi, faces at x = +-phi/2
eqD = np.unique(np.round(ConvexHull(V).equations, 12), axis=0)
H = np.vstack([eqD, [1, 0, 0, -p / 2], [-1, 0, 0, -p / 2]])
P = np.unique(np.round(HalfspaceIntersection(H, np.zeros(3)).intersections, 10), axis=0); h = ConvexHull(P); F = {}
for eq, s in zip(h.equations, h.simplices): F.setdefault(tuple(np.round(eq, 8)), set()).update(s)
faces = []
for key, vs in F.items():
    vs = list(vs); n = np.array(key[:3]); c = P[vs].mean(0); u = P[vs[0]] - c; u /= np.linalg.norm(u); w = np.cross(n, u)
    vs.sort(key=lambda i: np.arctan2((P[i] - c) @ w, (P[i] - c) @ u)); faces.append((n, P[vs]))
def colour(Q):
    k = len(Q); s = [np.linalg.norm(Q[i] - Q[(i + 1) % k]) for i in range(k)]
    if k == 5: return "#7a5cc8"                                  # regular pentagon
    if k == 3: return "#d9b44a"                                  # low isosceles triangle 1, 1, phi
    if max(s) - min(s) < 1e-6: return "#4a9a6a"                  # square (side phi)
    return "#c86a8a"                                             # quadrilateral 1, 1, 1, phi
cnt = {}
for n, Q in faces: cnt[colour(Q)] = cnt.get(colour(Q), 0) + 1
print("faces:", cnt, "corners", len(P))
# turn so the two squares face left and right (x axis), view with z up
Lt = np.array([.3, -.4, .87]); Lt /= np.linalg.norm(Lt)
fig = plt.figure(figsize=(20, 8.2), facecolor="white")
views = [(10, 0, "onto a square"), (10, 90, "side: squares left and right"), (35, 45, "three-quarter"), (80, 20, "from above")]
for j, (el, az, title) in enumerate(views):
    a3 = fig.add_axes([j / 4, .1, .25, .78], projection="3d"); a3.set_box_aspect((1, 1, 1)); a3.axis("off"); a3.view_init(elev=el, azim=az)
    for f in (a3.set_xlim, a3.set_ylim, a3.set_zlim): f(-1.2, 1.2)
    polys = []; cols = []
    for n, Q in faces:
        k = .42 + .58 * max(0, n @ Lt); c = np.array(matplotlib.colors.to_rgb(colour(Q))); polys.append(Q); cols.append(tuple(np.clip(c * k, 0, 1)))
    a3.add_collection3d(Poly3DCollection(polys, facecolors=cols, edgecolors="#1e1a16", linewidths=1.1))
    fig.text(j / 4 + .125, .9, title, ha="center", fontsize=12, color="#333")
fig.text(.5, .955, "The dodecahedron with two opposite roofs removed", ha="center", fontsize=15, fontweight="bold", color="#222")
fig.text(.5, .055, "4 regular pentagons (violet) · 2 squares of side φ (green, faces of the inside cube) · 4 low isosceles triangles 1, 1, φ (gold) · 4 four-sided faces 1, 1, 1, φ (rose).", ha="center", fontsize=11, color="#444")
fig.text(.5, .028, "16 corners, 14 faces. Euclid: dodecahedron = cube + 6 roofs, so this solid carries 2/3 of the dodecahedron's Dehn invariant and does not fill space alone.", ha="center", fontsize=11, color="#444")
fig.text(.997, .004, "DICTO · dictospheres.com", ha="right", fontsize=9, color="#888")
fig.savefig("two-roofs-removed.png", dpi=110); print("ok")
