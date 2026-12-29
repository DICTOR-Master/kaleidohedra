"""Goldberg 1979 Plate 2 (p. 493): the pictures of 14-VI and 14-VII against the rebuilt cells (29 Dec 2026).
Purpose: drawing first, second and independent test. Pose READ from the page: each picture is symmetric about a vertical line (the
cell's mirror plane stands upright on the page), the 7-face end is toward the viewer and a corner of the triangle points down the
page: so the view direction lies in the mirror plane and the pose is ONE angle, the tilt phi from the plan view
(page x = y, page down = x cos phi - z sin phi). Placement: scale and two offsets. Hidden edges are dashed on the page.
Rows (argument list), PANEL:MODEL:
  14-VI:fig3     the 14-VI member read from Fig. 3 (G, nu from out/fig3_member.npy): no shape quantity fitted here
  14-VI:free     14-VI with G, nu refitted on this picture (the family's own two quantities)
  14-VI:13III    wrong model (Part IV's 13-III, G, nu free)
  14-VI:14VII    wrong model (the 14-VII member line, G, nu free)
  14-VII:14VII   14-VII: D = (1 + 2G)/4 (the member where the middle prism section is gone), G, nu free
  14-VII:14VI    wrong model (regular 14-VI, G, nu free)
  14-VII:13III   wrong model (13-III)
Score: mean of (drawn ink -> nearest model edge, visible or hidden) and (visible model edge -> nearest ink), px at 300 dpi.
Both corner senses (corner or side toward the bottom of the page) and both ends toward the viewer are started."""
import sys, numpy as np
from PIL import Image, ImageDraw
from scipy.ndimage import distance_transform_edt as edt
from scipy.optimize import minimize
from g14model import F6, F7, F13, normals, edges
rows = sys.argv[1:] or ['14-VI:fig3', '14-VI:free', '14-VI:13III', '14-VI:14VII', '14-VII:14VII', '14-VII:14VI', '14-VII:13III']
PAN = {k: np.array(Image.open(f'out/crop_plate_{k.replace("-", "")}.png').convert('L')) < 128 for k in ('14-VI', '14-VII')}
BOXES = {'14-VI': (25, 28, 455, 390), '14-VII': (28, 22, 372, 375)}     # drawn extent x0, y0, x1, y1 (read off the gridded crop)
f6, f7, f13 = F6(), F7(), F13()
def mk(model, sh, flip):
    G, nu = sh
    if model == '14VI': return f6.true(0.75, G, nu, flip), f6.faces
    if model == '14VII': return f7.true((1 + 2 * G) / 4, G, nu, flip), f7.faces
    if model == '13III': return f13.true(0.75, G, nu, flip), f13.faces
SHB = {'14VI': [(0.02, 0.98), (0.2, 5)], '14VII': [(0.02, 0.98), (0.2, 5)], '13III': [(1.0001, 6), (0.1, 5)]}
SH0 = {'14VI': [(0.5, 1.0), (0.3, 1.5), (0.7, 0.7)], '14VII': [(0.5, 1.0), (0.3, 1.5), (0.7, 0.7)], '13III': [(2.0, 0.6), (1.3, 1.0)]}
def proj(P, faces, pose, sig):
    phi, s, cx, cy = pose; c, sn = np.cos(phi), np.sin(phi); x = sig * P[:, 0]
    q = np.c_[cx + s * P[:, 1], cy + s * (x * c - P[:, 2] * sn)]; N = normals(P, faces); vis = sig * N[:, 0] * sn + N[:, 2] * c > 1e-9
    E = edges(faces); V = [(q[a], q[b]) for (a, b), fs in E.items() if any(vis[f] for f in fs)]; Hd = [(q[a], q[b]) for (a, b), fs in E.items() if not any(vis[f] for f in fs)]
    return V, Hd, q
def raster(sg, shape):
    m = np.zeros(shape, bool)
    for a, b in sg:
        n = int(max(abs(b - a).max() * 2, 2)); t = np.linspace(0, 1, n)[:, None]; r = np.rint(a + t * (b - a)).astype(int)
        ok = (r[:, 0] >= 0) & (r[:, 0] < shape[1]) & (r[:, 1] >= 0) & (r[:, 1] < shape[0]); m[r[ok, 1], r[ok, 0]] = True
    return m
def score(D, DT, P, faces, pose, sig):
    V, Hd, q = proj(P, faces, pose, sig); mv = raster(V, D.shape); ma = mv | raster(Hd, D.shape)
    if not mv.any(): return 1e3
    return 0.5 * (edt(~ma)[D].mean() + DT[mv].mean())
def start(P, faces, phi, sig, box):
    V, Hd, q = proj(P, faces, (phi, 1.0, 0, 0), sig); w = np.ptp(q, 0); s = 0.5 * ((box[2] - box[0]) / w[0] + (box[3] - box[1]) / w[1])
    V, Hd, q = proj(P, faces, (phi, s, 0, 0), sig); mid = (q.max(0) + q.min(0)) / 2
    return np.array([phi, s, (box[0] + box[2]) / 2 - mid[0], (box[1] + box[3]) / 2 - mid[1]])
res = {}
for row in rows:
    pname, mname = row.split(':'); D = PAN[pname]; DT = edt(~D); box = BOXES[pname]
    fixed = None; model = mname
    if mname == 'fig3': g = np.load('out/fig3_member.npy'); fixed = (g[0], g[1]); model = '14VI'
    if mname == 'free': model = '14VI'
    best = None
    for flip in (1, -1):
        for sig in (1, -1):
            for phi0 in (0.35, 0.7, 1.05):
                for sh in ([fixed] if fixed else SH0[model]):
                    def f(y):
                        shp = fixed if fixed else tuple(y[:2])
                        if not fixed and any(not lo < v < hi for v, (lo, hi) in zip(shp, SHB[model])): return 1e3
                        pose = y if fixed else y[2:]
                        if not 0.0 <= pose[0] <= 1.57: return 1e3
                        P, fc = mk(model, shp, flip); return score(D, DT, P, fc, pose, sig)
                    P, fc = mk(model, sh, flip); p0 = start(P, fc, phi0, sig, box); y0 = p0 if fixed else np.r_[sh, p0]
                    o = minimize(f, y0, method='Powell', options=dict(xtol=1e-3, ftol=1e-5, maxiter=3000))
                    if best is None or o.fun < best[0]: best = (o.fun, o.x, flip, sig)
    v, y, flip, sig = best; shp = fixed if fixed else tuple(y[:2]); pose = y if fixed else y[2:]
    P, fc = mk(model, shp, flip); V, Hd, q = proj(P, fc, pose, sig)
    print(f'ROW {row}: {v:.2f} px; G {shp[0]:.4f}, nu {shp[1]:.4f}; tilt {np.degrees(pose[0]):.1f} deg, scale {pose[1]:.1f}; end {flip:+d}, corner sense {sig:+d}', flush=True)
    rgb = np.full(D.shape + (3,), 255, np.uint8); rgb[D] = [150, 150, 150]; big = Image.fromarray(rgb).resize((D.shape[1] * 3, D.shape[0] * 3), Image.NEAREST); d = ImageDraw.Draw(big)
    for a, b in Hd: d.line([tuple(3 * a + 1), tuple(3 * b + 1)], fill=(40, 90, 220), width=1)
    for a, b in V: d.line([tuple(3 * a + 1), tuple(3 * b + 1)], fill=(220, 30, 30), width=2)
    big.save(f'out/plate_{pname}_{mname}.png'); res[row] = v; np.save(f'out/plate_{pname}_{mname}.npy', np.r_[shp, pose, flip, sig])
print('SUMMARY ' + '; '.join(f'{k} {v:.2f}' for k, v in res.items()))
print('FINAL ok' if len(res) == len(rows) else 'FINAL FAIL')
