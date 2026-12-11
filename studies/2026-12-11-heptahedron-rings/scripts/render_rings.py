# The simplest DICTO heptahedron (#126: a regular tetrahedron with three corners cut off by a third, the fourth corner kept),
# with PET-bottle-cap security rings laid as triangles on every face (DICTO 11 Dec 2026: "render only simplest type first,
# caps on all faces, scale of four security ring triangles at the face of the amputations"). Tetrahedron edge 3, ring
# triangle side 1/2: a cut face is 4 rings. Renderer: the z-buffer of studies/2026-10-31-hexoct-ring-build (build.py).
# Usage (compute host): LOGO=<dicto-logo.png> python3 render_rings.py <outdir>. With Claude (Anthropic).
import os, sys, math, numpy as np
import matplotlib; matplotlib.use('Agg'); import matplotlib.pyplot as plt
OUT = sys.argv[1]; os.makedirs(OUT, exist_ok=True); LOGO = os.environ.get('LOGO')
s = 3 / 2 ** 0.5
O, A, B, C = [np.array(v, float) * s for v in ((0, 0, 0), (1, 1, 0), (1, 0, 1), (0, 1, 1))]   # O kept; A, B, C cut
cen = (O + A + B + C) / 4
cut = {'A': A, 'B': B, 'C': C}
def keep(w):   # w: dict corner -> barycentric weight; outside every cut corner (weight of a cut corner < 2/3)
    return all(w.get(k, 0) < 2 / 3 - 1e-9 for k in 'ABC')
def face_rings(P, names, n=6):
    out = []
    for i in range(n):
        for j in range(n - i):
            tris = [((i, j), (i + 1, j), (i, j + 1))]
            if i + j < n - 1: tris.append(((i + 1, j), (i + 1, j + 1), (i, j + 1)))
            for T in tris:
                pts = [P[0] + (a / n) * (P[1] - P[0]) + (b / n) * (P[2] - P[0]) for a, b in T]
                ca = sum(a for a, b in T) / 3 / n; cb = sum(b for a, b in T) / 3 / n
                w = {names[0]: 1 - ca - cb, names[1]: ca, names[2]: cb}
                if keep(w): out.append(pts)
    return out
faces = []
for P, nm in (((O, A, B), 'OAB'), ((O, B, C), 'OBC'), ((O, C, A), 'OCA'), ((A, B, C), 'ABC')):
    faces.append((nm, face_rings(P, nm)))
for k, X in cut.items():   # cut faces: the triangle of points 1/3 of the way from X to the other three corners, side 1, 4 rings
    others = [Y for Y in (O, A, B, C) if Y is not X]
    P = [X + (Y - X) / 3 for Y in others]
    rings = []
    for T in (((0, 0), (1, 0), (0, 1)), ((1, 0), (2, 0), (1, 1)), ((0, 1), (1, 1), (0, 2)), ((1, 0), (1, 1), (0, 1))):
        rings.append([P[0] + (a / 2) * (P[1] - P[0]) + (b / 2) * (P[2] - P[0]) for a, b in T])
    faces.append(('cut ' + k, rings))
counts = {nm: len(r) for nm, r in faces}; total = sum(counts.values())
print('rings per face', counts, 'total', total)
assert total == 120 and all(len(r) == 28 for nm, r in faces[:3]) and len(faces[3][1]) == 24
# ---- render (z-buffer of hexoct-ring-build/build.py) ----
EDGE = '#1c1c1c'
def hex2rgb(h): h = h.lstrip('#'); return np.array([int(h[i:i + 2], 16) / 255 for i in (0, 2, 4)])
class View:
    def __init__(self, az, el):
        a, e = math.radians(az), math.radians(el)
        self.f = -np.array([math.cos(e) * math.cos(a), math.cos(e) * math.sin(a), math.sin(e)])
        self.r = np.cross(self.f, [0, 0, 1.0]); self.r /= np.linalg.norm(self.r); self.u = np.cross(self.r, self.f)
        L1 = -self.f * 0.55 + self.u * 0.65 - self.r * 0.45; self.L1 = L1 / np.linalg.norm(L1)
        L2 = -self.f * 0.6 + self.r * 0.7 - self.u * 0.2; self.L2 = L2 / np.linalg.norm(L2)
    def proj(self, P): P = np.atleast_2d(P); return np.c_[P @ self.r, P @ self.u, P @ self.f]
def render3d(tris, view, w, h, SS=3, pad=0.07, edge_px=2.6, ring_px=1.3):
    T3 = [(np.array(t), fi, ri, rgb, n) for t, fi, ri, rgb, n in tris if n @ view.f < -1e-9]
    allp = view.proj(np.vstack([t for t, *_ in tris])); lo, hi = allp[:, :2].min(0), allp[:, :2].max(0); c0 = (lo + hi) / 2
    scale = min(w * (1 - 2 * pad) / (hi[0] - lo[0]), h * (1 - 2 * pad) / (hi[1] - lo[1]))
    sw, sh = w * SS, h * SS
    zb = np.full((sh, sw), np.inf, np.float32); fb = np.full((sh, sw), -1, np.int32); rb = np.full((sh, sw), -1, np.int32)
    cols = [np.ones(3)]
    for k, (t, fi, ri, rgb, n) in enumerate(T3):
        kk = 0.56 + 0.40 * max(0.0, float(n @ view.L1)) + 0.14 * max(0.0, float(n @ view.L2)); cols.append(np.clip(rgb * kk, 0, 1))
        X = view.proj(t); X = np.c_[(X[:, 0] - c0[0]) * scale * SS + sw / 2, sh / 2 - (X[:, 1] - c0[1]) * scale * SS, X[:, 2]]
        a, b, c = X
        x0, x1 = int(max(0, math.floor(X[:, 0].min()))), int(min(sw - 1, math.ceil(X[:, 0].max())))
        y0, y1 = int(max(0, math.floor(X[:, 1].min()))), int(min(sh - 1, math.ceil(X[:, 1].max())))
        den = (b[1] - c[1]) * (a[0] - c[0]) + (c[0] - b[0]) * (a[1] - c[1])
        if x1 < x0 or y1 < y0 or abs(den) < 1e-12: continue
        XX, YY = np.meshgrid(np.arange(x0, x1 + 1) + 0.5, np.arange(y0, y1 + 1) + 0.5)
        l1 = ((b[1] - c[1]) * (XX - c[0]) + (c[0] - b[0]) * (YY - c[1])) / den
        l2 = ((c[1] - a[1]) * (XX - c[0]) + (a[0] - c[0]) * (YY - c[1])) / den
        l3 = 1 - l1 - l2; m = (l1 >= -1e-6) & (l2 >= -1e-6) & (l3 >= -1e-6)
        z = (l1 * a[2] + l2 * b[2] + l3 * c[2]).astype(np.float32)
        zs = zb[y0:y1 + 1, x0:x1 + 1]; m &= z < zs - 1e-5
        zs[m] = z[m]; fb[y0:y1 + 1, x0:x1 + 1][m] = fi; rb[y0:y1 + 1, x0:x1 + 1][m] = k + 1
    img = np.array(cols)[np.where(rb < 0, 0, rb)]
    def dil(e, px):
        r = max(1, int(round(px * SS / 2))); d = e.copy()
        for dy in range(-r, r + 1):
            for dx in range(-r, r + 1):
                if dx * dx + dy * dy <= r * r: d |= np.roll(np.roll(e, dy, 0), dx, 1)
        return d
    rid = np.array([-1] + [ri for t, fi, ri, rgb, n in T3])[np.where(rb < 0, 0, rb)]
    ef = np.zeros((sh, sw), bool); ef[:, 1:] |= fb[:, 1:] != fb[:, :-1]; ef[1:, :] |= fb[1:, :] != fb[:-1, :]
    er = np.zeros((sh, sw), bool); er[:, 1:] |= rid[:, 1:] != rid[:, :-1]; er[1:, :] |= rid[1:, :] != rid[:-1, :]
    img[dil(er, ring_px)] = img[dil(er, ring_px)] * 0.5
    img[dil(ef, edge_px)] = hex2rgb(EDGE)
    return img.reshape(h, SS, w, SS, 3).mean((1, 3))
GOLD, CUTC = hex2rgb('#d9a521'), hex2rgb('#f1d98a')
tris = []; rid = 0
for fi, (nm, rings) in enumerate(faces):
    n = np.cross(rings[0][1] - rings[0][0], rings[0][2] - rings[0][0]); n /= np.linalg.norm(n)
    if n @ (rings[0][0] - cen) < 0: n = -n
    for T in rings:
        tris.append((T, fi, rid, CUTC if nm.startswith('cut') else GOLD, n)); rid += 1
W = H = 1100
fig, axs = plt.subplots(1, 2, figsize=(12, 6.3), dpi=150)
for ax, (az, el, title) in zip(axs, ((215, -30, 'kept corner in front (three faces of 28 rings)'), (35, 28, 'base hexagon (24 rings) and the three cut faces (4 rings each, light)'))):
    ax.imshow(np.clip(render3d(tris, View(az, el), W, H), 0, 1), interpolation='lanczos'); ax.axis('off'); ax.set_title(title, fontsize=11)
fig.suptitle(f'Simplest DICTO heptahedron in security rings: {total} rings (28 + 28 + 28 on the faces at the kept corner, '
             f'24 on the base hexagon, 4 on each cut face)', fontsize=10)
if LOGO:
    lg = plt.imread(LOGO); ax2 = fig.add_axes([0.9, 0.02, 0.08, 0.08]); ax2.imshow(lg); ax2.axis('off')
fig.savefig(os.path.join(OUT, 'heptahedron-rings.png'), dpi=150, bbox_inches='tight')
print('FINAL ok' if total == 120 and os.path.exists(os.path.join(OUT, 'heptahedron-rings.png')) else 'FINAL FAIL')
