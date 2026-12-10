# Render the four opposing pairs of truncated-triangle plates (sides 1 and phi) in the twice-truncated dodecahedron. With Claude (Anthropic).
exec(open('scripts/render.py').read().split('fig = plt.figure(')[0])
exec(open('scripts/tt_planes.py').read().split("count(V, \"CONTROL")[0].split("exec(open('scripts/plates.py')")[1].split("\n", 1)[1])
ax_ = np.ones(3) / 3 ** .5
found = []
axes_ = {}
for v in V:
    u = v / np.linalg.norm(v); u *= np.sign(u[np.argmax(np.abs(u) > 1e-9)]); axes_[tuple(np.round(u, 7))] = u
for u in axes_.values():
    hs = np.round(S @ u, 7)
    for hv in sorted(set(hs)):
        L = S[hs == hv]
        if len(L) != 6: continue
        c = L.mean(0); a = L[0] - c; a /= np.linalg.norm(a); b = np.cross(u, a)
        L = L[np.argsort([np.arctan2((q - c) @ b, (q - c) @ a) for q in L])]
        s = [np.linalg.norm(L[i] - L[(i + 1) % 6]) for i in range(6)]
        if max(s) - min(s) > .5: found.append((u, L))
assert len(found) == 8, len(found)
ordered = sorted({tuple(np.round(f[0], 6)) for f in found}, key=lambda k: -abs(np.array(k) @ ax_))
fig = plt.figure(figsize=(20, 9.6), facecolor="white")
zt = ax_; xt = np.cross(zt, [1, 0, 0]); xt /= np.linalg.norm(xt); yt = np.cross(zt, xt); R = np.array([xt, yt, zt])
def panel(rect, show, el, az, title):
    a3 = fig.add_axes(rect, projection="3d"); a3.set_box_aspect((1, 1, 1)); a3.axis("off"); a3.view_init(elev=el, azim=az)
    for f in (a3.set_xlim, a3.set_ylim, a3.set_zlim): f(-1.3, 1.3)
    polys = []; cols = []; ec = []; lw = []
    for n, Q in faces:
        k = .5 + .5 * max(0, (R @ n) @ Lt); c = np.array(matplotlib.colors.to_rgb(FC[len(Q)])); polys.append(Q @ R.T); cols.append((*np.clip(c * k, 0, 1), .13)); ec.append((.15, .12, .1, .8)); lw.append(.8)
    for u, L in found:
        i = ordered.index(tuple(np.round(u, 6)))
        if i in show: polys.append(L @ R.T); cols.append((*matplotlib.colors.to_rgb(PC[i]), .72)); ec.append((.05, .05, .05, 1)); lw.append(1.6)
    a3.add_collection3d(Poly3DCollection(polys, facecolors=cols, edgecolors=ec, linewidths=lw))
    fig.text(rect[0] + rect[2] / 2, rect[1] + rect[3] + .005, title, ha="center", fontsize=11.5, color="#333")
panel([0.0, .18, .36, .68], [0, 1, 2, 3], 14, 30, "all four pairs")
nm = ["pair 1: across the cut axis (parallel to the triangles)", "pair 2: across a neighbour axis", "pair 3: across a neighbour axis", "pair 4: across a neighbour axis"]
for i in range(4): panel([.36 + (i % 2) * .32, .52 - (i // 2) * .4, .32, .36], [i], 14, 30 + 25 * i, nm[i])
fig.text(.5, .965, "The twice-truncated dodecahedron: its four pairs of truncated-triangle plates (cut axis vertical)", ha="center", fontsize=15, fontweight="bold", color="#222")
fig.text(.5, .045, "Each plate passes through six corners of the solid; a truncated triangle with sides alternating 1 (an edge) and φ (a pentagon diagonal), all angles 120°.", ha="center", fontsize=11, color="#444")
fig.text(.5, .018, "Exactly four opposing pairs: blue across the cut axis; green, orange, grey across the axes through the cut corners' neighbours (the dodecahedron has ten pairs; the two cuts remove six).", ha="center", fontsize=11, color="#444")
fig.text(.997, .003, "DICTO · dictospheres.com", ha="right", fontsize=9, color="#888")
fig.savefig("twice-truncated-tt-plates.png", dpi=110); print("ok")
