# The roof-and-hollow piece alone, clearer (DICTO 10 Dec 2026: "can't see the one piece"): large, lit from both sides, four views.
# First draft kept (RENDER-one-piece-roofs-1012.png). With Claude (Anthropic).
exec(open('scripts/render_one_piece.py').read().split("Lt = np.array")[0])
Lt = np.array([.35, -.5, .8]); Lt /= np.linalg.norm(Lt)
CC = {"roof": "#8a6ad8", "hollow": "#e0c070"}
fig = plt.figure(figsize=(20, 8.4), facecolor="white")
views = [(32, 45, "roofs side: looking from +x, +y, +z"), (-32, 225, "hollows side: looking from −x, −y, −z"), (12, 135, "half and half"), (12, -45, "half and half, other way")]
for j, (el, az, title) in enumerate(views):
    a3 = fig.add_axes([j / 4, .12, .25, .76], projection="3d"); a3.set_box_aspect((1, 1, 1)); a3.axis("off"); a3.view_init(elev=el, azim=az)
    for f in (a3.set_xlim, a3.set_ylim, a3.set_zlim): f(-1.6, 1.6)
    polys = []; cols = []
    for n, Q, kind in piece:
        k = .5 + .5 * abs(n @ Lt); c = np.array(matplotlib.colors.to_rgb(CC[kind])); polys.append(Q); cols.append(tuple(np.clip(c * k, 0, 1)))
    a3.add_collection3d(Poly3DCollection(polys, facecolors=cols, edgecolors="#1e1a16", linewidths=1.2))
    fig.text(j / 4 + .125, .9, title, ha="center", fontsize=12.5, color="#333")
fig.text(.5, .955, "The roof-and-hollow piece: a cube with three Euclid roofs and its own three inverted roofs", ha="center", fontsize=15, fontweight="bold", color="#222")
fig.text(.5, .06, "Violet: the three roofs standing out of the +x, +y, +z faces. Gold: the same three roofs sunk as hollows into the −x, −y, −z faces.", ha="center", fontsize=11.5, color="#444")
fig.text(.5, .032, "Copies moved along the cube grid (no turning) fill space: every roof slides into the hollow of the next cube.", ha="center", fontsize=11.5, color="#444")
fig.text(.997, .004, "DICTO · dictospheres.com", ha="right", fontsize=9, color="#888")
fig.savefig("one-piece-roofs-v2.png", dpi=110); print("ok")
