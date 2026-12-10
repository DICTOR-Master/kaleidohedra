# A (cube + 4 roofs: the dodecahedron with two opposite roofs removed) and B (cube minus 4 roof hollows) filling space in a
# checkerboard of columns (DICTO 10 Dec 2026: "show the render of them paired filling space"). With Claude (Anthropic).
import numpy as np, itertools
from scipy.spatial import ConvexHull, HalfspaceIntersection
import matplotlib; matplotlib.use("Agg"); import matplotlib.pyplot as plt
from mpl_toolkits.mplot3d.art3d import Poly3DCollection
p = (1 + 5 ** .5) / 2
V = [np.array(v, float) for v in itertools.product((-1, 1), repeat=3)]
for a in (-1, 1):
    for b in (-1, 1): V += [np.array(v, float) for v in ((0, a / p, b * p), (a / p, b * p, 0), (b * p, 0, a / p))]
V = np.array(V); eqD = np.unique(np.round(ConvexHull(V).equations, 12), axis=0)      # cube (+-1)^3
def faces_of(H):
    P = np.unique(np.round(HalfspaceIntersection(H, np.zeros(3) if np.all(H[:, 3] < 0) else H_int(H)).intersections, 10), axis=0)
    h = ConvexHull(P); F = {}
    for eq, s in zip(h.equations, h.simplices): F.setdefault(tuple(np.round(eq, 8)), set()).update(s)
    out = []
    for key, vs in F.items():
        vs = list(vs); n = np.array(key[:3]); c = P[vs].mean(0); u = P[vs[0]] - c; u /= np.linalg.norm(u); w = np.cross(n, u)
        vs.sort(key=lambda i: np.arctan2((P[i] - c) @ w, (P[i] - c) @ u)); out.append((n, key[3], P[vs]))
    return out
def H_int(H):
    from scipy.optimize import linprog
    A = np.hstack([H[:, :3], np.linalg.norm(H[:, :3], axis=1)[:, None]]); r = linprog([0, 0, 0, -1], A_ub=A, b_ub=-H[:, 3], bounds=[(None, None)] * 3 + [(0, None)]); return r.x[:3]
# A: D cut by the two x-faces of the cube
A = faces_of(np.vstack([eqD, [1, 0, 0, -1], [-1, 0, 0, -1]]))
# B: cube; its +-y, +-z faces replaced by the inward roofs of its neighbours (each roof's slanted faces, translated)
def roof_faces(i, s):
    e = np.zeros(4); e[i] = -s; e[3] = 1.0
    return [(n, d, Q) for n, d, Q in faces_of(np.vstack([eqD, e])) if not (abs(abs(n[i]) - 1) < 1e-9)]   # drop the base square
B = [(np.array([1.0, 0, 0]), 0, np.array([[1, -1, -1], [1, 1, -1], [1, 1, 1], [1, -1, 1]], float)),
     (np.array([-1.0, 0, 0]), 0, np.array([[-1, -1, -1], [-1, -1, 1], [-1, 1, 1], [-1, 1, -1]], float))]
for i in (1, 2):
    for s in (1, -1):
        t = np.zeros(3); t[i] = 2 * s
        for n, d, Q in roof_faces(i, -s): B.append((-n, d, Q + t))              # neighbour's roof, seen from inside B: normal flips
COLA = {5: "#7a5cc8", 3: "#d9b44a", 4: "#c86a8a"}
def colA(n, Q):
    if len(Q) == 4 and abs(abs(n[0]) - 1) < 1e-9: return "#4a9a6a"
    return COLA.get(len(Q), "#999")
Lt = np.array([.35, -.5, .8]); Lt /= np.linalg.norm(Lt)
def add(polys, cols, faces, off, kind):
    for n, d, Q in faces:
        k = .45 + .55 * max(0, n @ Lt)
        c = np.array(matplotlib.colors.to_rgb(colA(n, Q) if kind == "A" else ("#b8b8b0" if abs(abs(n[0]) - 1) < 1e-9 else "#e8e2d0")))
        polys.append(Q + off); cols.append(tuple(np.clip(c * k, 0, 1)))
fig = plt.figure(figsize=(20, 9.2), facecolor="white")
def panel(rect, gap, title, cells):
    a3 = fig.add_axes(rect, projection="3d"); a3.set_box_aspect((1, 1, 1)); a3.axis("off"); a3.view_init(elev=22, azim=-58)
    polys = []; cols = []
    for (xi, yi, zi) in cells:
        off = np.array([xi, yi, zi], float) * 2 * gap
        add(polys, cols, A if (yi + zi) % 2 == 0 else B, off, "A" if (yi + zi) % 2 == 0 else "B")
    P = np.vstack(polys); lo, hi = P.min(0), P.max(0); c = (lo + hi) / 2; r = (hi - lo).max() / 2 * 1.02
    for f, k in ((a3.set_xlim, 0), (a3.set_ylim, 1), (a3.set_zlim, 2)): f(c[k] - r, c[k] + r)
    a3.add_collection3d(Poly3DCollection(polys, facecolors=cols, edgecolors="#2a221a", linewidths=.5))
    fig.text(rect[0] + rect[2] / 2, rect[1] + rect[3] + .01, title, ha="center", fontsize=12.5, color="#333")
panel([0.0, .14, .34, .7], 1.0, "one A beside one B: A's roof fills B's hollow", [(0, 0, 0), (0, 1, 0)])
panel([.33, .14, .34, .7], 1.45, "a block pulled apart: columns of A (bare squares along the column) and B, checkerboard", [(x, y, z) for x in range(2) for y in range(2) for z in range(2)])
panel([.66, .14, .34, .7], 1.0, "the same block put together: no gaps", [(x, y, z) for x in range(2) for y in range(2) for z in range(2)])
fig.text(.5, .955, "Two partial dodecahedra filling space: cube + 4 roofs (A) and cube − 4 roof hollows (B)", ha="center", fontsize=15, fontweight="bold", color="#222")
fig.text(.5, .07, "A: pentagons violet, low triangles gold, four-sided faces rose, bare squares green. B: bare squares grey, roof-shaped hollows cream.", ha="center", fontsize=11, color="#444")
fig.text(.5, .043, "Columns run along the bare squares (square to square); A and B columns alternate like a checkerboard. Every cube of the grid is whole: each roof moves from a B-cube into its A-neighbour.", ha="center", fontsize=11, color="#444")
fig.text(.997, .004, "DICTO · dictospheres.com", ha="right", fontsize=9, color="#888")
fig.savefig("pair-fill.png", dpi=110); print("ok", len(A), "A faces", len(B), "B faces")
