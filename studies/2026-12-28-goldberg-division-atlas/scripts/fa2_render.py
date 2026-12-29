"""Fable area 2: pictures of the exact builds of fa2_1979.py for the comparison with Goldberg's Plates 1, 2 and Fig. 8
(drawing first). Floats only here (projection for a picture); nothing is claimed from this file. With Claude (Anthropic)."""
import numpy as np, matplotlib; matplotlib.use('Agg'); import matplotlib.pyplot as plt
src = open('fa2_1979.py').read(); exec(src[:src.index('ok = True')])
def cart(p, d): return np.array([float(p[0]) + float(p[1]) / 2, float(p[1]) * 3 ** .5 / 2, float(p[2]) / d])
def draw(ax, P, d, view, title, up=(0, 0, 1)):
    view = np.array(view, float); view /= np.linalg.norm(view); up = np.array(up, float)
    ex = np.cross(up, view); ex /= np.linalg.norm(ex); ey = np.cross(view, ex)
    X = {p: cart(p, d) for p in P.V}; c = np.mean(list(X.values()), axis=0)
    front = []
    for f in P.faces:
        pts = np.array([X[p] for p in f]); n = None
        for i in range(1, len(pts)):
            for j in range(i + 1, len(pts)):
                n = np.cross(pts[i] - pts[0], pts[j] - pts[0])
                if np.linalg.norm(n) > 1e-9: break
            if n is not None and np.linalg.norm(n) > 1e-9: break
        if n @ (pts[0] - c) < 0: n = -n
        front.append(n @ view > 1e-9)
    for p, q in P.E:
        fs = P.vf[p] & P.vf[q]; vis = any(front[i] for i in fs)
        a, b = X[p], X[q]; ax.plot([a @ ex, b @ ex], [a @ ey, b @ ey], 'k-' if vis else 'k--', lw=1.6 if vis else 0.8)
    ax.set_aspect('equal'); ax.axis('off'); ax.set_title(title, fontsize=9)
dl = Fr(9, 4); d = 1.5
fig, A = plt.subplots(2, 3, figsize=(13, 9))
v = (1.0, 0.33, 0.45)
draw(A[0][0], cell(H2['a1'], H2['a1'], dl), d, v, 'our 14-IV (Plate 1)')
draw(A[0][1], cell(H2['a1'], H2['a2'], dl), d, v, 'our 14-V, top a1 / bottom a2 (Plate 1)')
draw(A[0][2], cell(H2['a1'], BEE['b+'], dl), d, v, 'our 13-II, Fejes Toth end up (Plate 2)')
C = cell(H2['a1'], H2['a1'], Fr(1)); n = (-7, -2, 0)   # the mirror image (u, v) -> (-u - v, v) of the half with normal (7, 5, 0): the hand of his plan view
Hf = Poly(list(C.planes) + [(Fr(n[0]), Fr(n[1]), Fr(n[2]), Fr(0))])
draw(A[1][0], Hf, 1.0, (0, 0, 1), 'our 13-IV, plan (Fig. 8 top)', up=(-1, 0, 0))
draw(A[1][1], Hf, 1.0, (1, 0, 0), 'our 13-IV, front (Fig. 8 left)')
draw(A[1][2], Hf, 1.0, (0, -1, 0), 'our 13-IV, side (Fig. 8 right)')
plt.tight_layout(); plt.savefig('fa2_render.png', dpi=80)
