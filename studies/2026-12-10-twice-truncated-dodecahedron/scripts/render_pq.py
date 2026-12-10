# DICTO's piece P (4 roofs out on +-y, +-z; 2 folded in on +-x) and its partner Q (DICTO 10 Dec 2026: "four in two out": roofs out
# on +-x, folded in on +-y, +-z), and the two filling space as a 3-D checkerboard (every neighbour of a P is a Q). With Claude (Anthropic).
exec(open('scripts/render_one_piece.py').read().split("piece = []")[0])
from scipy.spatial import ConvexHull as CH
def roof(i, s):
    e = np.zeros(4); e[i] = -s; e[3] = 1.0
    return [(n, Q) for n, d, Q in faces_of(np.vstack([eqD, e])) if not abs(abs(n[i]) - 1) < 1e-9]
def piece_of(out_axes, in_axes):
    F = []
    for i in out_axes:
        for s in (1, -1): F += [(n, Q, "out") for n, Q in roof(i, s)]
    for i in in_axes:
        for s in (1, -1):
            M = np.ones(3); M[i] = -1; t = np.zeros(3); t[i] = 2 * s
            F += [(-(n * M), Q * M + t, "in") for n, Q in roof(i, s)]
    # merge coplanar outward faces sharing an edge (roof pairs forming pentagons)
    groups = []
    for n, Q, k in F:
        u = n / np.linalg.norm(n); d = float(u @ Q[0])
        for g in groups:
            if g["k"] == k and np.allclose(g["u"], u, atol=1e-6) and abs(g["d"] - d) < 1e-6 and any(np.allclose(q, r, atol=1e-7) for q in Q for r in g["P"]):
                g["P"] = np.vstack([g["P"], Q]); break
        else: groups.append({"u": u, "d": d, "P": Q.copy(), "k": k})
    out = []
    for g in groups:
        P = np.unique(np.round(g["P"], 9), axis=0); u = g["u"]; c = P.mean(0); a = P[0] - c; a /= np.linalg.norm(a); b = np.cross(u, a)
        h = CH(np.array([[(q - c) @ a, (q - c) @ b] for q in P])); V = P[h.vertices]
        keep = [k for k in range(len(V)) if np.linalg.norm(np.cross(V[k] - V[k - 1], V[(k + 1) % len(V)] - V[k])) > 1e-9]
        out.append((u, V[keep], g["k"]))
    return out
P_ = piece_of((1, 2), (0,)); Q_ = piece_of((0,), (1, 2))
COLP = {"out": "#7a5cc8", "in": "#e0b850"}; COLQ = {"out": "#4a9a8a", "in": "#d8d0b8"}
Lt = np.array([.35, -.5, .8]); Lt /= np.linalg.norm(Lt)
fig = plt.figure(figsize=(20, 9), facecolor="white")
def panel(rect, gap, title, cells, el=22, az=-55):
    a3 = fig.add_axes(rect, projection="3d"); a3.set_box_aspect((1, 1, 1)); a3.axis("off"); a3.view_init(elev=el, azim=az)
    polys = []; cols = []
    for cell in cells:
        off = np.array(cell, float) * 2 * gap; isP = sum(cell) % 2 == 0
        for u, V, k in (P_ if isP else Q_):
            s = .5 + .5 * abs(u @ Lt); c = np.array(matplotlib.colors.to_rgb((COLP if isP else COLQ)[k])); polys.append(V + off); cols.append(tuple(np.clip(c * s, 0, 1)))
    A = np.vstack(polys); lo, hi = A.min(0), A.max(0); c = (lo + hi) / 2; r = (hi - lo).max() / 2 * 1.02
    for f, k in ((a3.set_xlim, 0), (a3.set_ylim, 1), (a3.set_zlim, 2)): f(c[k] - r, c[k] + r)
    a3.add_collection3d(Poly3DCollection(polys, facecolors=cols, edgecolors="#1e1a16", linewidths=.6))
    fig.text(rect[0] + rect[2] / 2, rect[1] + rect[3] + .01, title, ha="center", fontsize=12.5, color="#333")
panel([0.0, .5, .25, .38], 1.0, "P: DICTO's piece (4 out, 2 in)", [(0, 0, 0)], 22, -55)
panel([0.0, .1, .25, .38], 1.0, "Q: the partner (2 out, 4 in)", [(1, 0, 0)], 22, -55)
panel([.25, .12, .38, .74], 1.4, "a block pulled apart: P and Q alternate in all three directions", [(x, y, z) for x in range(2) for y in range(2) for z in range(2)])
panel([.62, .12, .38, .74], 1.0, "put together: no gaps", [(x, y, z) for x in range(2) for y in range(2) for z in range(2)])
fig.text(.5, .955, "DICTO's piece and its partner fill space: Euclid's roofs out on four faces, or on two", ha="center", fontsize=15, fontweight="bold", color="#222")
fig.text(.5, .055, "P: roofs out violet, folded-in roofs gold. Q: roofs out teal, folded-in roofs pale. Every neighbour of a P is a Q: each roof of a P sits in a Q-hollow, each roof of a Q in a P-hollow.", ha="center", fontsize=11, color="#444")
fig.text(.5, .028, "Q's four hollows meet two by two along four cube edges, wall to wall in one plane (zero thickness there); P has none.", ha="center", fontsize=11, color="#444")
fig.text(.997, .004, "DICTO · dictospheres.com", ha="right", fontsize=9, color="#888")
fig.savefig("pq-fill.png", dpi=110); print("ok", len(P_), len(Q_))
