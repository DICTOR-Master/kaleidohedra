"""Second fit of Plate 1 (14-II, 14-III) with a general PARALLEL projection (any linear map of space to the page plus an offset:
8 pose numbers), started from the orthographic fit of g23fit.py. Under a general linear projection every linear image of a cell
draws the same, so only the cell's affine shape is tested: 14III and its controls with c alone (k dropped), 14II with s alone (nu
dropped). Purpose: Goldberg's plates may be oblique (drafting) projections, not orthographic views; this tests whether the hidden
(dashed) edges then fall on the model as well. Usage: g23aff.py PANEL:MODEL [exact shape or --noop] [restarts]. With Claude (Anthropic)."""
import sys, numpy as np
from fractions import Fraction as Fr
from scipy.optimize import minimize
sys.argv = sys.argv[:2] + ['--noop'] if len(sys.argv) == 2 else sys.argv
row = sys.argv[1]; pname, mname = row.split(':')
FIXA = None if sys.argv[2] == '--noop' else tuple(float(Fr(x)) for x in sys.argv[2].split(','))
import g23model as GM
from PIL import Image, ImageDraw
from scipy.ndimage import distance_transform_edt as edt
D = np.array(Image.open(f'out/crop_plate_{pname}.png').convert('L')) < 128; DT = edt(~D)
CFG = {'14IIa': (('14II', Fr(1), Fr(1, 4)), lambda m, sh: m.corners(1.0, sh[0]), [(-0.95, 0.95)], 1),
       '14IIIs': (('14III', Fr(1, 6), Fr(0)), lambda m, sh: m.corners(sh[0]), [(0.01, 0.3333)], 1),
       '14IIIgs': (('14IIIg', Fr(1, 10), Fr(0)), lambda m, sh: m.corners(sh[0]), [(0.005, 0.16)], 1),
       '14IIIhs': (('14III', Fr(1, 2), Fr(0)), lambda m, sh: m.corners(sh[0]), [(0.334, 3)], 1),
       '14Iaff': (('14II', Fr(1), Fr(0)), lambda m, sh: m.corners(1.0, 0.0), [], 0),
       '14Ibct': (('14II', Fr(1), Fr(0)), lambda m, sh: m.corners(sh[0], 0.0), [(0.15, 1.99)], 1)}
ref, corners, bounds, nsh = CFG[mname]; mod = GM.Model(*ref); fc = mod.faces; E = GM.edges(fc)
o0 = np.load(f'out/fit_{pname}_{mname}.npy'); shp0 = o0[1:-6]; pose0 = o0[-6:]
def frame_true(P): return GM.true(mod.kind, P, 1.0)      # frame -> a fixed true picture; the general projection absorbs any linear map
def ortho_rows(pose, kz):
    psi, phi, rho, s, cx, cy = pose
    r = np.array([np.cos(psi), np.sin(psi), 0]); h = np.array([np.sin(psi), -np.cos(psi), 0]); w = np.cos(phi) * h + np.array([0, 0, np.sin(phi)])
    u = np.cross(w, r); cr, sr = np.cos(rho), np.sin(rho); A = s * np.array([cr * r + sr * u, sr * r - cr * u])   # page y down
    A = A @ np.diag([1, 1, kz]); return np.r_[A.ravel(), cx, cy]
def proj(P, y, sgn):
    A = y[:6].reshape(2, 3); q = P @ A.T + y[6:8]; w = sgn * np.cross(A[0], A[1])
    vis = GM.normals(P, fc) @ w > 1e-9
    V = [(q[a], q[b]) for (a, b), fs in E.items() if any(vis[f] for f in fs)]; Hd = [(q[a], q[b]) for (a, b), fs in E.items() if not any(vis[f] for f in fs)]
    return V, Hd
def raster(sg):
    m = np.zeros(D.shape, bool)
    for a, b in sg:
        n = int(max(abs(b - a).max() * 2, 2)); t = np.linspace(0, 1, n)[:, None]; rr = np.rint(a + t * (b - a)).astype(int)
        ok = (rr[:, 0] >= 0) & (rr[:, 0] < D.shape[1]) & (rr[:, 1] >= 0) & (rr[:, 1] < D.shape[0]); m[rr[ok, 1], rr[ok, 0]] = True
    return m
def score(P, y, sgn):
    V, Hd = proj(P, y, sgn); mv = raster(V); ma = mv | raster(Hd)
    return 1e3 if not mv.any() else 0.5 * (edt(~ma)[D].mean() + DT[mv].mean())
# starting pose: the orthographic one, with that fit's axial scale folded into the matrix
if mname in ('14IIIs', '14IIIgs', '14IIIhs'): kz = o0[2]; sh = [shp0[0]]
elif mname == '14IIa': kz = o0[2]; sh = [shp0[0]]
elif mname == '14Iaff': kz = o0[1]; sh = []
else: kz = np.sqrt(shp0[0]); sh = [shp0[0]]
if FIXA: sh = list(FIXA)
y0 = np.r_[sh, ortho_rows(pose0, kz)]; best = None
SC = np.r_[[0.01] * nsh, [0.03 * np.abs(y0[nsh:nsh + 6]).max()] * 6, [2.0, 2.0]]   # Powell's first steps: about 1 px on the page
rng = np.random.default_rng(1); NR = int(sys.argv[3]) if len(sys.argv) > 3 else 3
for sgn in (1, -1):
    def f(y):
        if FIXA and np.any(y[:nsh] != np.array(FIXA)): return 1e3
        if any(not lo < v < hi for v, (lo, hi) in zip(y[:nsh], bounds)): return 1e3
        P = corners(mod, y[:nsh]); return 1e3 if P is None else score(frame_true(P), y[nsh:], sgn)
    ys = y0.copy(); fs = f(ys)
    for trial in range(NR):          # restarts from the best so far, shaken by a few px (the score is pixel-quantized)
        st = ys if trial == 0 else ys + rng.normal(0, 1, len(ys)) * SC * 3 * (np.arange(len(ys)) >= (nsh if FIXA else 0))
        o = minimize(f, st, method='Powell', options=dict(xtol=1e-4, ftol=1e-6, maxiter=8000, direc=np.diag(SC)))
        if o.fun < fs: ys, fs = o.x, o.fun
    print('  sense %+d: %.3f' % (sgn, fs), flush=True)
    if best is None or fs < best[0]: best = (fs, ys, sgn)
v, y, sgn = best; P = frame_true(corners(mod, y[:nsh])); V, Hd = proj(P, y[nsh:], sgn)
A = y[nsh:nsh + 6].reshape(2, 3); sv = np.linalg.svd(A, compute_uv=False)
print(f'ROW {row} parallel: {v:.3f} px; shape {np.round(y[:nsh], 4)}; singular values of the projection {np.round(sv, 1)}', flush=True)
rgb = np.full(D.shape + (3,), 255, np.uint8); rgb[D] = [150, 150, 150]; big = Image.fromarray(rgb).resize((D.shape[1] * 3, D.shape[0] * 3), Image.NEAREST); d = ImageDraw.Draw(big)
for a, b in Hd: d.line([tuple(3 * a + 1), tuple(3 * b + 1)], fill=(40, 90, 220), width=1)
for a, b in V: d.line([tuple(3 * a + 1), tuple(3 * b + 1)], fill=(220, 30, 30), width=2)
tag = mname + ('_exact' if FIXA else '')
big.save(f'out/aff_{pname}_{tag}.png'); np.save(f'out/aff_{pname}_{tag}.npy', np.r_[v, y]); print('FINAL ok' if v < 1e3 else 'FINAL FAIL (no valid member reached)')
