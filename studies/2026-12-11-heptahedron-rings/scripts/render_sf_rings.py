# DICTO 16 Dec 2026: "yes render the 108-ring scutoid frustum". The hexagon-to-pentagon Scutoid-Frustum found by
# studies/2026-12-16-coordseq-coincidences sf_rings.py (offsets p = (0,2,6,6), q = (4,6,2,6)): every face lies in one of the
# heptahedron's own four plane directions (the stella octangula planes), corners on the lattice, so every face tiles by whole
# security-ring triangles (lattice edge = ring side). Ends: hexagon (30 rings) and the parallel pentagon (23); sides: two pentagons
# (15 each), three quadrilaterals (8 each), one triangle (1 ring) whose apex is the scutoid corner (Y) partway down. 108 rings.
# Renderer and style as render_rings.py (the 120-ring heptahedron). Usage (compute host): LOGO=<dicto-logo.png> python3
# render_sf_rings.py <outdir>. With Claude (Anthropic).
import os, sys, math, itertools, numpy as np
import matplotlib; matplotlib.use('Agg'); import matplotlib.pyplot as plt
OUT = sys.argv[1]; os.makedirs(OUT, exist_ok=True); LOGO = os.environ.get('LOGO')
N = [(1, 1, 1), (1, -1, -1), (-1, 1, -1), (-1, -1, 1)]; p = (0, 2, 6, 6); q = (4, 6, 2, 6)
planes = [(np.array(n, float), p[i]) for i, n in enumerate(N)] + [(-np.array(n, float), q[i]) for i, n in enumerate(N)]
V = set()
for a, b, c in itertools.combinations(planes, 3):
    M = np.array([a[0], b[0], c[0]])
    if abs(np.linalg.det(M)) < 1e-9: continue
    x = np.linalg.solve(M, [a[1], b[1], c[1]])
    if all(n @ x <= d + 1e-9 for n, d in planes): V.add(tuple(np.round(x).astype(int)))
V = np.array(sorted(V), float); cen = V.mean(0)
def poly(n, d):
    on = V[[abs(n @ v - d) < 1e-6 for v in V]]
    if len(on) < 3: return None
    c = on.mean(0); u = on[0] - c; u /= np.linalg.norm(u); w = np.cross(n / np.linalg.norm(n), u)
    return on[np.argsort(np.arctan2((on - c) @ w, (on - c) @ u))]
def inside(P, x, n):
    for i in range(len(P)):
        if np.cross(P[(i + 1) % len(P)] - P[i], x - P[i]) @ n < -1e-9: return False
    return True
faces = []
for n, d in planes:
    P = poly(n, d)
    if P is None: continue
    if np.cross(P[1] - P[0], P[2] - P[0]) @ n < 0: P = P[::-1]
    vecs = [np.array(v, float) for v in {tuple(s) for s in itertools.product((-1, 0, 1), repeat=3)} if sum(abs(x) for x in v) == 2 and abs(np.dot(v, n)) < 1e-9]
    u = vecs[0]; v = next(w for w in vecs if abs(u @ w - 1) < 1e-9)          # 60 degrees apart, length sqrt2
    o = P[0]; rings = []
    for a in range(-12, 13):
        for b in range(-12, 13):
            x = o + a * u + b * v
            for T in ((x, x + u, x + v), (x + u, x + u + v, x + v)):
                if inside(P, sum(T) / 3, n): rings.append([np.array(t) for t in T])
    kind = {6: 'hexagon end', 5: 'pentagon', 4: 'quadrilateral', 3: 'triangle'}[len(P)]
    if len(P) == 5 and tuple(n) == (-1.0, -1.0, -1.0): kind = 'pentagon end'
    faces.append((kind, rings))
counts = sorted((len(r), k) for k, r in faces); total = sum(len(r) for k, r in faces)
print('rings per face', counts, 'total', total)
assert total == 108 and sorted(len(r) for k, r in faces) == [1, 8, 8, 8, 15, 15, 23, 30]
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
GOLD, SIDE, YC = hex2rgb('#d9a521'), hex2rgb('#f1d98a'), hex2rgb('#c8505a')
tris = []; rid = 0
for fi, (nm, rings) in enumerate(faces):
    n = np.cross(rings[0][1] - rings[0][0], rings[0][2] - rings[0][0]); n /= np.linalg.norm(n)
    if n @ (rings[0][0] - cen) < 0: n = -n
    col = GOLD if 'end' in nm else (YC if nm == 'triangle' else SIDE)
    for T in rings:
        tris.append((T, fi, rid, col, n)); rid += 1
# turn the solid so its axis (1,1,1) (hexagon end up) is vertical in the picture
ax_ = np.array([1, 1, 1.]) / 3 ** .5; e1 = np.array([1, -1, 0.]) / 2 ** .5; e2 = np.cross(ax_, e1); Rm = np.array([e1, e2, ax_])
tris = [([Rm @ t for t in T], fi, r_, col, Rm @ n) for T, fi, r_, col, n in tris]
tri_dir = Rm @ (np.array([1, 1, -1.]) / 3 ** .5); az0 = math.degrees(math.atan2(tri_dir[1], tri_dir[0]))
W = H = 1100
fig, axs = plt.subplots(1, 2, figsize=(12, 6.6), dpi=150)
for ax, (az, el, title) in zip(axs, ((az0, 22, 'side with the one-ring triangle (red);\nits lower corner is the scutoid corner'),
                                     (az0 + 180, -28, 'opposite side, seen from below:\npentagon end (gold, 23 rings)'))):
    ax.imshow(np.clip(render3d(tris, View(az, el), W, H), 0, 1), interpolation='lanczos'); ax.axis('off'); ax.set_title(title, fontsize=9)
fig.suptitle(f'Scutoid-Frustum, hexagon to pentagon, in security rings: {total} rings\nhexagon end on top (gold, 30), pentagon end below (gold, 23); sides: two pentagons 15 + 15, three quadrilaterals 8 + 8 + 8 (light), one triangle 1 (red)', fontsize=9.5)
if LOGO:
    lg = plt.imread(LOGO); ax2 = fig.add_axes([0.9, 0.02, 0.08, 0.08]); ax2.imshow(lg); ax2.axis('off')
fig.savefig(os.path.join(OUT, 'scutoid-frustum-rings.png'), dpi=150, bbox_inches='tight')
print('FINAL ok' if total == 108 and os.path.exists(os.path.join(OUT, 'scutoid-frustum-rings.png')) else 'FINAL FAIL')
