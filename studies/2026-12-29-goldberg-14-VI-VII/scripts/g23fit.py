"""Goldberg 1979 Plate 1 (p. 492): the pictures of 14-II and 14-III against the rebuilt cells (29 Dec 2026). Drawing first.
Pose: orthographic view, the cell's axis (4-fold for 14-II, 3-fold for 14-III) near the page vertical, as read from the page;
pose = azimuth psi about the axis, tilt phi (viewer above), in-page turn rho, scale, two offsets. Shape quantities: the family's own
(14II: c, s; 14Ibct: c; 14Iaff: nu; 14III: c; 14IIIg: c; 14IIIs and the controls 14IIIgs (rhombohedral, 14 faces, c < 1/6), 14IIIhs (hcp at c > 1/3: no end triangles): c and the axial scale k of the
true picture, the linear image along the 3-fold axis, under which the tiling stays a tiling). Hidden edges are dashed on the page.
Score: mean of (drawn ink -> nearest model edge, visible or hidden) and (visible model edge -> nearest ink), px at 300 dpi.
Usage: g23fit.py PANEL:MODEL [exact shape]  (PANEL 14II, 14III, or 14I: the regular truncated octahedron of the same plate, to
calibrate the plate's own drawing accuracy). Writes out/fit_PANEL_MODEL.png (red visible, blue hidden) and .npy.
With Claude (Anthropic)."""
import sys, time, numpy as np
from fractions import Fraction as Fr
from PIL import Image, ImageDraw
from scipy.ndimage import distance_transform_edt as edt
from scipy.optimize import minimize
import g23model as GM
row = sys.argv[1]; pname, mname = row.split(':')
D = np.array(Image.open(f'out/crop_plate_{pname}.png').convert('L')) < 128; DT = edt(~D)
BOX = {'14II': (52, 86, 284, 424), '14III': (38, 38, 337, 524), '14I': (52, 45, 308, 310)}[pname]
REF = {'14II': ('14II', Fr(1), Fr(1, 4)), '14Ibct': ('14II', Fr(1), Fr(0)), '14Iaff': ('14II', Fr(1), Fr(0)), '14IIa': ('14II', Fr(1), Fr(1, 4)), '14IIf': ('14II', Fr(1), Fr(1, 4)),
       '14III': ('14III', Fr(1, 6), Fr(0)), '14IIIg': ('14IIIg', Fr(1, 6), Fr(0)),
       '14IIIs': ('14III', Fr(1, 6), Fr(0)), '14IIIgs': ('14IIIg', Fr(1, 10), Fr(0)), '14IIIhs': ('14III', Fr(1, 2), Fr(0))}[mname]
mod = GM.Model(*REF); print('reference row', mod.fr, flush=True)
SH = {'14II': ([(1.0, 0.3), (1.0, -0.3), (0.6, 0.4), (1.5, -0.4)], [(0.15, 4), (-0.95, 0.95)]),
      '14Ibct': ([(1.0,), (0.6,), (1.6,)], [(0.15, 1.99)]),
      '14Iaff': ([(1.0,), (0.7,), (1.4,)], [(0.3, 3)]),
      '14IIa': ([(0.3, 1.0), (-0.3, 1.0), (0.5, 1.4), (-0.5, 1.4)], [(-0.95, 0.95), (0.3, 3)]),
      '14IIf': ([(1.8, -0.67, 1.0), (1.0, -0.4, 1.3), (1.0, 0.4, 1.3), (0.6, -0.5, 1.6)], [(0.15, 4), (-0.95, 0.95), (0.3, 3)]),
      '14III': ([(0.15,), (0.25,), (0.06,)], [(0.01, 0.3333)]),
      '14IIIg': ([(0.15,), (0.3,), (0.6,)], [(0.01, 3)]),
      '14IIIs': ([(0.15, 1.0), (0.25, 1.0), (0.06, 1.0), (0.15, 0.6), (0.25, 0.6)], [(0.01, 0.3333), (0.1, 3)]),
      '14IIIgs': ([(0.1, 1.0), (0.05, 1.0), (0.13, 1.0), (0.1, 0.6), (0.05, 0.6)], [(0.005, 0.16), (0.1, 3)]),
      '14IIIhs': ([(0.5, 1.0), (0.4, 1.0), (0.8, 1.0), (0.5, 0.6), (0.4, 0.6)], [(0.334, 3), (0.1, 3)])}[mname]
def solid(sh):
    if mname == '14II': P = mod.corners(sh[0], sh[1]); c = sh[0]
    elif mname == '14Ibct': P = mod.corners(sh[0], 0.0); c = sh[0]
    elif mname == '14Iaff': P = mod.corners(1.0, 0.0); c = sh[0] ** 2
    elif mname == '14IIa': P = mod.corners(1.0, sh[0]); c = sh[1] ** 2     # bcc metric, asymmetry s, then the axial stretch nu
    elif mname == '14IIf': P = mod.corners(sh[0], sh[1]); c = sh[0] * sh[2] ** 2   # exploratory only: (c, s) and a further axial stretch
    elif mname in ('14IIIs', '14IIIgs', '14IIIhs'):   # frame cell at c, true picture with the axis (frame w) scaled by k: a linear image, still a tile
        P = mod.corners(sh[0]); return None if P is None else GM.true(mod.kind, P, sh[1] ** 2)
    else: P = mod.corners(sh[0]); c = sh[0]
    return None if P is None else GM.true(mod.kind, P, c)
fc = mod.faces; E = GM.edges(fc)
def proj(P, pose):
    psi, phi, rho, s, cx, cy = pose
    r = np.array([np.cos(psi), np.sin(psi), 0]); h = np.array([np.sin(psi), -np.cos(psi), 0]); w = np.cos(phi) * h + np.array([0, 0, np.sin(phi)])
    u = np.cross(w, r); x, y = P @ r, -(P @ u); cr, sr = np.cos(rho), np.sin(rho)
    q = np.c_[cx + s * (cr * x - sr * y), cy + s * (sr * x + cr * y)]
    vis = GM.normals(P, fc) @ w > 1e-9
    V = [(q[a], q[b]) for (a, b), fs in E.items() if any(vis[f] for f in fs)]; Hd = [(q[a], q[b]) for (a, b), fs in E.items() if not any(vis[f] for f in fs)]
    return V, Hd, q
def raster(sg, shape):
    m = np.zeros(shape, bool)
    for a, b in sg:
        n = int(max(abs(b - a).max() * 2, 2)); t = np.linspace(0, 1, n)[:, None]; rr = np.rint(a + t * (b - a)).astype(int)
        ok = (rr[:, 0] >= 0) & (rr[:, 0] < shape[1]) & (rr[:, 1] >= 0) & (rr[:, 1] < shape[0]); m[rr[ok, 1], rr[ok, 0]] = True
    return m
def score(P, pose):
    V, Hd, q = proj(P, pose); mv = raster(V, D.shape); ma = mv | raster(Hd, D.shape)
    if not mv.any(): return 1e3
    return 0.5 * (edt(~ma)[D].mean() + DT[mv].mean())
def place(P, psi, phi):
    V, Hd, q = proj(P, (psi, phi, 0, 1, 0, 0)); wd = np.ptp(q, 0); s = 0.5 * ((BOX[2] - BOX[0]) / wd[0] + (BOX[3] - BOX[1]) / wd[1])
    V, Hd, q = proj(P, (psi, phi, 0, s, 0, 0)); mid = (q.max(0) + q.min(0)) / 2
    return np.array([psi, phi, 0, s, (BOX[0] + BOX[2]) / 2 - mid[0], (BOX[1] + BOX[3]) / 2 - mid[1]])
FIX = tuple(float(Fr(x)) for x in sys.argv[2].split(",")) if len(sys.argv) > 2 else None   # an exact member: pose only
if FIX: SH = ([FIX], SH[1]); mname_out = mname + "_exact"
else: mname_out = mname
t0 = time.time(); per = np.pi / 2 if pname in ('14II', '14I') else 2 * np.pi / 3
cands = []
for sh in SH[0]:
    P = solid(sh)
    for psi in np.linspace(0, 2 * per, 24, endpoint=False):   # two periods: the 3-fold cell is not centrally symmetric in view
        for phi in (0.1, 0.25, 0.45, 0.7):
            p0 = place(P, psi, phi); cands.append((score(P, p0), sh, p0))
cands.sort(key=lambda t: t[0]); print('coarse best', [round(c[0], 2) for c in cands[:6]], '%.0f s' % (time.time() - t0), flush=True)
nsh = len(SH[0][0]); best = None
for v0, sh, p0 in cands[:4]:
    def f(y):
        shp = FIX if FIX else y[:nsh]
        if any(not lo < v < hi for v, (lo, hi) in zip(shp, SH[1])): return 1e3
        if not -0.2 <= y[nsh + 1] <= 1.4: return 1e3
        if FIX and np.any(y[:nsh] != np.array(FIX)): return 1e3
        P = solid(shp)
        return 1e3 if P is None else score(P, y[nsh:])
    o = minimize(f, np.r_[sh, p0], method='Powell', options=dict(xtol=1e-3, ftol=1e-5, maxiter=4000))
    print('  start %.2f -> %.3f' % (v0, o.fun), np.round(o.x, 4), '%.0f s' % (time.time() - t0), flush=True)
    if best is None or o.fun < best[0]: best = (o.fun, o.x)
v, y = best; shp, pose = (np.array(FIX) if FIX else y[:nsh]), y[nsh:]; P = solid(shp); V, Hd, q = proj(P, pose)
print(f'ROW {row}: {v:.3f} px; shape {np.round(shp, 4)}; psi {np.degrees(pose[0]):.1f} phi {np.degrees(pose[1]):.1f} rho {np.degrees(pose[2]):.1f} deg, scale {pose[3]:.1f}', flush=True)
rgb = np.full(D.shape + (3,), 255, np.uint8); rgb[D] = [150, 150, 150]; big = Image.fromarray(rgb).resize((D.shape[1] * 3, D.shape[0] * 3), Image.NEAREST); d = ImageDraw.Draw(big)
for a, b in Hd: d.line([tuple(3 * a + 1), tuple(3 * b + 1)], fill=(40, 90, 220), width=1)
for a, b in V: d.line([tuple(3 * a + 1), tuple(3 * b + 1)], fill=(220, 30, 30), width=2)
big.save(f'out/fit_{pname}_{mname_out}.png'); np.save(f'out/fit_{pname}_{mname_out}.npy', np.r_[v, shp, pose])
print('FINAL ok' if v < 1e3 else 'FINAL FAIL (no valid member reached)')
