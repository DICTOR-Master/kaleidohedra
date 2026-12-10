# Render: DICTO's twice-truncated dodecahedron with its four regular-hexagon central plates (DICTO 10 Dec 2026: "render it with
# the four plates"). Solid translucent so the plates show; each plate its own neutral colour. With Claude (Anthropic).
exec(open('scripts/plates.py').read().split("print(\"central planes through an edge:\"")[0])
import matplotlib; matplotlib.use("Agg"); import matplotlib.pyplot as plt
from mpl_toolkits.mplot3d.art3d import Poly3DCollection
def section2(n):
    Q = section(n); keep = [Q[0]]
    for q in Q[1:]:
        if np.linalg.norm(q - keep[-1]) > 1e-7: keep.append(q)
    if np.linalg.norm(keep[0] - keep[-1]) < 1e-7: keep.pop()
    return np.array(keep)
axes = {}
for v in V:
    u = v / np.linalg.norm(v); u *= np.sign(u[np.argmax(np.abs(u) > 1e-9)]); axes[tuple(np.round(u, 7))] = u
hexes = []
for u in axes.values():
    Q = section2(u)
    if len(Q) == 6: hexes.append((u, Q))
assert len(hexes) == 4, len(hexes)
faces = []
for key, vs in F.items():
    vs = list(vs); c = S[vs].mean(0); n = np.array(key[:3]); uu = S[vs[0]] - c; uu /= np.linalg.norm(uu); w = np.cross(n, uu)
    vs.sort(key=lambda i: np.arctan2((S[i] - c) @ w, (S[i] - c) @ uu)); faces.append((n, S[vs]))
FC = {3: "#d9b44a", 4: "#c86a8a", 5: "#7a5cc8"}
PC = ["#2f6fb0", "#3a9a6a", "#d07a2a", "#8a8a8a"]
# the cut-axis plate first (grey would hide); order so the cut axis plate is blue
hexes.sort(key=lambda h: -abs(h[0] @ ax))
Lt = np.array([.35, .45, .82]); Lt /= np.linalg.norm(Lt)
fig = plt.figure(figsize=(20, 9.6), facecolor="white")
zt = ax; xt = np.cross(zt, [1, 0, 0]); xt /= np.linalg.norm(xt); yt = np.cross(zt, xt); R = np.array([xt, yt, zt])
names = ["across the cut axis (parallel to the triangles)", "across a neighbour axis", "across a neighbour axis", "across a neighbour axis"]
def panel(rect, show, el, az, title):
    ax3 = fig.add_axes(rect, projection="3d"); ax3.set_box_aspect((1, 1, 1)); ax3.axis("off"); ax3.view_init(elev=el, azim=az)
    r = 1.4
    for f in (ax3.set_xlim, ax3.set_ylim, ax3.set_zlim): f(-r, r)
    polys = []; cols = []; ec = []; lw = []
    for n, Q in faces:
        k = .5 + .5 * max(0, (R @ n) @ Lt); c = np.array(matplotlib.colors.to_rgb(FC[len(Q)])); polys.append(Q @ R.T); cols.append((*np.clip(c * k, 0, 1), .14)); ec.append((.15, .12, .1, .8)); lw.append(.8)
    for i in show:
        polys.append(hexes[i][1] @ R.T); cols.append((*matplotlib.colors.to_rgb(PC[i]), .75)); ec.append((.05, .05, .05, 1)); lw.append(1.6)
    ax3.add_collection3d(Poly3DCollection(polys, facecolors=cols, edgecolors=ec, linewidths=lw))
    fig.text(rect[0] + rect[2] / 2, rect[1] + rect[3] + .005, title, ha="center", fontsize=11.5, color="#333")
panel([0.0, .18, .36, .68], [0, 1, 2, 3], 14, 30, "all four plates")
for i in range(4):
    panel([.36 + (i % 2) * .32, .52 - (i // 2) * .4, .32, .36], [i], 14, 30 + 25 * i, f"plate {i + 1}: " + names[i])
fig.text(.5, .965, "The twice-truncated dodecahedron and its four regular-hexagon plates (cut axis vertical)", ha="center", fontsize=15, fontweight="bold", color="#222")
fig.text(.5, .045, "A dodecahedron (edge 1) cut at two opposite corners through their neighbours: 6 pentagons (violet), 6 quadrilaterals 1, 1, 1, φ (rose), 2 triangles of side φ (gold, top and bottom).", ha="center", fontsize=11, color="#444")
fig.text(.5, .018, "Exactly four of its ten central plates across three-fold axes are regular hexagons (side φ²/2): blue across the cut axis; green, orange and grey across the axes through the cut corners' neighbours.", ha="center", fontsize=11, color="#444")
fig.text(.997, .003, "DICTO · dictospheres.com", ha="right", fontsize=9, color="#888")
fig.savefig("twice-truncated-plates.png", dpi=110); print("ok")
