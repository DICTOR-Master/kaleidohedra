# DICTO's built piece (10 Dec 2026: "render it as I built it"): the cube (edge phi) with Euclid's roofs out on four faces and the
# other two roofs folded in. Coplanar outward faces merged (the roof pairs that form pentagons). Flat faces, four views. With Claude (Anthropic).
exec(open('scripts/four_out_two_in.py').read().split("knife = 0")[0])
from scipy.spatial import ConvexHull as CH
# merge outward faces that lie in one plane, face the same way and share an edge
groups = []
for n, Q, lab in faces:
    u = n / np.linalg.norm(n); d = float(u @ Q[0])
    for g in groups:
        if np.allclose(g["u"], u, atol=1e-6) and abs(g["d"] - d) < 1e-6 and any(np.allclose(q, r, atol=1e-7) for q in Q for r in g["P"]):
            g["P"] = np.vstack([g["P"], Q]); g["lab"].add(lab); break
    else: groups.append({"u": u, "d": d, "P": Q.copy(), "lab": {lab}})
polys = []
for g in groups:
    P = np.unique(np.round(g["P"], 9), axis=0); u = g["u"]; c = P.mean(0); a = P[0] - c; a /= np.linalg.norm(a); b = np.cross(u, a)
    xy = np.array([[(q - c) @ a, (q - c) @ b] for q in P]); h = CH(xy); V = P[h.vertices]
    keep = [k for k in range(len(V)) if np.linalg.norm(np.cross(V[k] - V[k - 1], V[(k + 1) % len(V)] - V[k])) > 1e-9]
    polys.append((u, V[keep], "hollow" if any(l.startswith("hollow") for l in g["lab"]) else "out"))
from collections import Counter
print("faces:", Counter((k, len(V)) for u, V, k in polys))
def colour(V, kind):
    if kind == "hollow": return "#e0b850"
    return {5: "#7a5cc8", 3: "#c86a8a", 4: "#c86a8a"}.get(len(V), "#9a7ad8")
Lt = np.array([.35, -.5, .8]); Lt /= np.linalg.norm(Lt)
fig = plt.figure(figsize=(20, 8.4), facecolor="white")
views = [(8, 0, "onto a folded-in roof (along the bare axis)"), (12, 90, "side: the two hollows left and right"), (30, 35, "three-quarter"), (70, 20, "from above")]
for j, (el, az, title) in enumerate(views):
    a3 = fig.add_axes([j / 4, .12, .25, .76], projection="3d"); a3.set_box_aspect((1, 1, 1)); a3.axis("off"); a3.view_init(elev=el, azim=az)
    for f in (a3.set_xlim, a3.set_ylim, a3.set_zlim): f(-1.7, 1.7)
    P_ = []; C_ = []
    for u, V, k in polys:
        s = .5 + .5 * abs(u @ Lt); c = np.array(matplotlib.colors.to_rgb(colour(V, k))); P_.append(V); C_.append(tuple(np.clip(c * s, 0, 1)))
    a3.add_collection3d(Poly3DCollection(P_, facecolors=C_, edgecolors="#1e1a16", linewidths=1.2))
    fig.text(j / 4 + .125, .9, title, ha="center", fontsize=12, color="#333")
fig.text(.5, .955, "DICTO's piece: a cube with Euclid's roofs out on four faces and the other two folded in", ha="center", fontsize=15, fontweight="bold", color="#222")
fig.text(.5, .06, "Violet: pentagons where two outward roofs meet flat; rose: the outward roof faces next to a folded-in roof; gold: the two folded-in roofs (hollows in opposite faces).", ha="center", fontsize=11, color="#444")
fig.text(.5, .032, "No knife edges: the two hollows are on opposite faces. Built by DICTO, 10 Dec 2026.", ha="center", fontsize=11, color="#444")
fig.text(.997, .004, "DICTO · dictospheres.com", ha="right", fontsize=9, color="#888")
fig.savefig("built-four-out-two-in.png", dpi=110); print("ok")
