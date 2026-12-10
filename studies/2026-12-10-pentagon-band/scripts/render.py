# Renders DICTO's build, straight (DICTO 10 Dec: "yes" to the render; "and another version; two equilateral triangles made by
# blunting the three pentagons on each side, now become six rhombi, and three hexagons and three squares"). With Claude (Anthropic).
# A: two regular three-pentagon caps (mirror images) + 3 squares; the forced skew hexagons appear as triangles of the hull.
# B: the same with each cap blunted through its three high corners (an equilateral triangle; the pentagons become quadrilaterals).
import numpy as np, itertools
exec(open('scripts/fit.py').read().split("# the band:")[0])
from scipy.spatial import ConvexHull
import matplotlib; matplotlib.use("Agg"); import matplotlib.pyplot as plt
from mpl_toolkits.mplot3d.art3d import Poly3DCollection
apex = plan(top[None, :])[0]
cap = plan(R); z0 = cap[:, 2].min(); cap[:, 2] -= z0; apex[2] -= z0
topc = cap + [0, 0, .5]; apx = apex + [0, 0, .5]
botc = topc * [1, 1, -1]; apb = apx * [1, 1, -1]
A = np.vstack([topc, botc, apx[None], apb[None]]); B = np.vstack([topc, botc])
def facets(P):
    h = ConvexHull(P); F = {}
    for eq, s in zip(h.equations, h.simplices): F.setdefault(tuple(np.round(eq, 7)), set()).update(s)
    out = []
    for key, vs in F.items():
        n = np.array(key[:3]); vs = list(vs); c = P[vs].mean(0); u = P[vs[0]] - c; u /= np.linalg.norm(u); w = np.cross(n, u)
        vs.sort(key=lambda i: np.arctan2((P[i] - c) @ w, (P[i] - c) @ u)); out.append((n, P[vs]))
    return out
def describe(name, P):
    F = facets(P); kinds = {}
    for n, Q in F:
        s = tuple(sorted(np.round([np.linalg.norm(Q[i] - Q[(i + 1) % len(Q)]) for i in range(len(Q))], 4)))
        kinds.setdefault((len(Q), s), 0); kinds[(len(Q), s)] += 1
    print(f"{name}: {len(P)} corners, {len(F)} faces")
    for (k, s), c in sorted(kinds.items()): print(f"   {c} x {k}-gon, sides {list(s)}")
    return F
FA = describe("A (straight, pentagon caps)", A); FB = describe("B (blunted caps)", B)
Lt = np.array([.35, .45, .82]); Lt /= np.linalg.norm(Lt)
COL = {3: "#e8b04a", 4: "#4a9a6a", 5: "#7a5cc8", 6: "#3f78c8"}
def col(Q):
    k = len(Q); s = [np.linalg.norm(Q[i] - Q[(i + 1) % k]) for i in range(k)]
    if k == 4 and max(s) - min(s) < 1e-6: return "#4a9a6a"          # square
    if k == 4 and abs(sorted(s)[0] - sorted(s)[1]) < 1e-6 and abs(sorted(s)[2] - sorted(s)[3]) < 1e-6: return "#5aa0d8"  # golden rectangle 1 x phi
    if k == 4: return "#c86a8a"                                      # blunted pentagon (1, 1, 1, phi)
    if k == 3 and max(s) - min(s) < 1e-6 and s[0] > 1.2: return "#e8d070"  # the blunting triangle
    return COL.get(k, "#cccccc")
fig = plt.figure(figsize=(16, 8.6), facecolor="white")
for j, (name, F, P) in enumerate((("A: straight — skew hexagons become triangles", FA, A), ("B: blunted caps", FB, B))):
    for v, (el, az) in enumerate(((18, 30), (70, 30))):
        ax = fig.add_axes([j * .5 + v * .25, .12, .25, .76], projection="3d"); ax.set_box_aspect((1, 1, 1)); ax.axis("off"); ax.view_init(elev=el, azim=az)
        r = np.abs(P).max() * .8
        for f in (ax.set_xlim, ax.set_ylim, ax.set_zlim): f(-r, r)
        polys = [Q for n, Q in F]; cols = []
        for n, Q in F:
            k = .45 + .55 * max(0, n @ Lt); c = np.array(matplotlib.colors.to_rgb(col(Q))); cols.append(tuple(np.clip(c * k, 0, 1)))
        ax.add_collection3d(Poly3DCollection(polys, facecolors=cols, edgecolors="#222", linewidths=.7))
    fig.text(j * .5 + .25, .93, name, ha="center", fontsize=14, fontweight="bold", color="#222")
fig.text(.5, .06, "Pentagons violet, squares green; each skew hexagon = a 1 × φ golden rectangle (blue) + two pentagon-corner triangles 1, 1, φ (gold). B: blunting triangle (side φ) pale gold, blunted pentagons (1, 1, 1, φ) rose.", ha="center", fontsize=10.5, color="#444")
fig.text(.5, .03, "A: 6 regular pentagons, 3 squares, 3 golden rectangles, 6 triangles (18 faces, convex). B: 2 triangles, 6 blunted pentagons, 3 squares, 3 golden rectangles, 6 triangles (20 faces, convex).", ha="center", fontsize=10.5, color="#444")
fig.text(.997, .005, "DICTO · dictospheres.com", ha="right", fontsize=9, color="#888")
fig.savefig("pentagon-band.png", dpi=120); print("ok")
