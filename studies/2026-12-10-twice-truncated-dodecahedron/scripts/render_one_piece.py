# One piece: cube + roofs on +x, +y, +z and its own inverted roofs (hollows) on -x, -y, -z; copies by translation on the cube grid
# fill space (DICTO 10 Dec 2026: "maybe this one needs its own inverted roofs"). With Claude (Anthropic).
exec(open('scripts/render_pair_fill.py').read().split("COLA = ")[0])
from scipy.optimize import linprog
def roof_all(i, s):
    e = np.zeros(4); e[i] = -s; e[3] = 1.0; return faces_of(np.vstack([eqD, e]))
piece = []
for i in range(3):
    for n, d, Q in roof_all(i, 1):
        if abs(abs(n[i]) - 1) < 1e-9: continue                       # drop the base: the roof sits on the face +x_i
        piece.append((n, Q, "roof"))
    t = np.zeros(3); t[i] = -2
    for n, d, Q in roof_all(i, 1):
        if abs(abs(n[i]) - 1) < 1e-9: continue
        piece.append((-n, Q + t, "hollow"))                            # the same roof moved to the opposite side, as a hollow
Lt = np.array([.35, -.5, .8]); Lt /= np.linalg.norm(Lt)
CC = {"roof": "#7a5cc8", "hollow": "#e8d8a8"}
fig = plt.figure(figsize=(20, 9), facecolor="white")
def panel(rect, gap, title, cells, el=24, az=-55):
    a3 = fig.add_axes(rect, projection="3d"); a3.set_box_aspect((1, 1, 1)); a3.axis("off"); a3.view_init(elev=el, azim=az)
    polys = []; cols = []
    for cell in cells:
        off = np.array(cell, float) * 2 * gap
        for n, Q, kind in piece:
            k = .45 + .55 * max(0, n @ Lt); c = np.array(matplotlib.colors.to_rgb(CC[kind])); polys.append(Q + off); cols.append(tuple(np.clip(c * k, 0, 1)))
    P = np.vstack(polys); lo, hi = P.min(0), P.max(0); c = (lo + hi) / 2; r = (hi - lo).max() / 2 * 1.02
    for f, k in ((a3.set_xlim, 0), (a3.set_ylim, 1), (a3.set_zlim, 2)): f(c[k] - r, c[k] + r)
    a3.add_collection3d(Poly3DCollection(polys, facecolors=cols, edgecolors="#2a221a", linewidths=.5))
    fig.text(rect[0] + rect[2] / 2, rect[1] + rect[3] + .01, title, ha="center", fontsize=12.5, color="#333")
panel([0.0, .14, .33, .7], 1.0, "the piece: roofs on three faces", [(0, 0, 0)], 24, -55)
panel([.33, .14, .33, .7], 1.0, "turned: its own inverted roofs on the other three", [(0, 0, 0)], -30, 125)
panel([.66, .14, .34, .7], 1.4, "copies by translation, pulled apart: each roof meets the next hollow", [(x, y, z) for x in range(2) for y in range(2) for z in range(2)])
fig.text(.5, .955, "One piece that fills space: a cube with three Euclid roofs and its own three inverted roofs", ha="center", fontsize=15, fontweight="bold", color="#222")
fig.text(.5, .07, "Roofs (violet) on the +x, +y, +z faces; the same roofs as hollows (cream) in the −x, −y, −z faces. Copies on the cube grid fill space: each roof slides into the next cube's hollow.", ha="center", fontsize=11, color="#444")
fig.text(.5, .043, "Volume = the cube; Dehn invariant 0 (each roof matched by its own hollow). The four-roof solid cannot do this alone: four roofs out, at most two hollows in.", ha="center", fontsize=11, color="#444")
fig.text(.997, .004, "DICTO · dictospheres.com", ha="right", fontsize=9, color="#888")
fig.savefig("one-piece-roofs.png", dpi=110); print("ok", len(piece), "faces")
