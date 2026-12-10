# The twice-truncated dodecahedron as an opaque solid with flat faces, from several sides, so DICTO can compare it with his build
# (DICTO 10 Dec 2026: "show with flat external planes too so I can easily check it is the same form"). With Claude (Anthropic).
exec(open('scripts/render.py').read().split('fig = plt.figure(')[0])
fig = plt.figure(figsize=(20, 8.2), facecolor="white")
zt = ax; xt = np.cross(zt, [1, 0, 0]); xt /= np.linalg.norm(xt); yt = np.cross(zt, xt); R = np.array([xt, yt, zt])
Lt2 = np.array([.3, -.4, .87]); Lt2 /= np.linalg.norm(Lt2)
views = [(8, 20, "side: triangles top and bottom"), (90, 0, "from above: onto a triangle"), (35, 50, "three-quarter"), (-25, 110, "from below, turned")]
for j, (el, az, title) in enumerate(views):
    a3 = fig.add_axes([j / 4, .1, .25, .78], projection="3d"); a3.set_box_aspect((1, 1, 1)); a3.axis("off"); a3.view_init(elev=el, azim=az)
    r = 1.25
    for f in (a3.set_xlim, a3.set_ylim, a3.set_zlim): f(-r, r)
    polys = []; cols = []
    for n, Q in faces:
        k = .42 + .58 * max(0, (R @ n) @ Lt2); c = np.array(matplotlib.colors.to_rgb(FC[len(Q)])); polys.append(Q @ R.T); cols.append(tuple(np.clip(c * k, 0, 1)))
    a3.add_collection3d(Poly3DCollection(polys, facecolors=cols, edgecolors="#1e1a16", linewidths=1.1))
    fig.text(j / 4 + .125, .9, title, ha="center", fontsize=12, color="#333")
fig.text(.5, .955, "The twice-truncated dodecahedron, flat faces", ha="center", fontsize=15, fontweight="bold", color="#222")
fig.text(.5, .055, "6 regular pentagons (violet, the middle band) · 6 four-sided faces with sides 1, 1, 1, φ (rose, round each cut) · 2 equilateral triangles of side φ (gold, top and bottom).", ha="center", fontsize=11, color="#444")
fig.text(.5, .028, "18 corners, 30 edges, 14 faces; the triangles' sides are pentagon diagonals (edges of the inscribed cubes).", ha="center", fontsize=11, color="#444")
fig.text(.997, .004, "DICTO · dictospheres.com", ha="right", fontsize=9, color="#888")
fig.savefig("twice-truncated-solid.png", dpi=110); print("ok")
