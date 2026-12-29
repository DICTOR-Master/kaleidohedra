"""Part VII (29 Dec 2026): the inner edges of Goldberg's 12-V drawing (Fig. 7, p. 85), one quantity at a time.
Purpose: job p7realc3d2 put the text's 12-V on the OUTLINE of all three views (1.78 px) but not on the inner edges. This script
names the misfit corner by corner and tests whether ONE added quantity explains all of it (no margin stacking: a quantity is
accepted only if it brings every inner corner onto the drawing; otherwise "not explained").
Models (all on the same stripped panel, the same Panel6 score and the same Powell refinement as every Part VII fit):
  base    the text's cell (p7_fig6_fit.trap = Part IV exact_xx.cell): c, T, B, k, k'; apex A over the circumcentre of the trapezoid,
          four cap faces of equal slope, so the ridge points D, F (mid-legs) stand at exactly half the apex rise.
  apex    base + a: the apex moved along the axis by a (towards the long side for a > 0), each face still rising straight from
          its corner to the apex (gradient along A' - K, all four meeting over A'); top and bottom caps share a. a = 0 is base.
  ridge   base + d: the ridge points D, F at the fraction d of the apex rise (d = 1/2 is base), faces kept planar (E and J
          follow from d), both caps the same d (as drawn). This is the hinge freedom of the layer interface.
  ridget  as ridge, bottom cap 1 - d: the members of that family that tile (the interface seen from the cell below is d,
          from the cell above 1 - d).
Start pose read from the drawing (plan from above, front a true elevation seen from the short side, side view turned 90 degrees),
and the best line of p7realc3d2. Each model: Powell from each start, then once more from its result; the one-quantity models
also start from the refined base with the new quantity neutral, so they can only equal or beat it.
Corner table: drawn corners read from the panel by hand (snapped to p7_cornerpose.extract_corners within 5 px) against the
nearest projected model corner, per view; inner corners = A, D, F, E, J and their bottom twins.
Controls: base refit must reproduce p7realc3d2 (1.78 px); wrong model 12-VII on this panel scored 6.93 px there; pen-width
yardstick 12-I 0.73 px. FINAL ok = the script ran and base reproduced; verdicts are printed, not asserted.
Use: p7_v_inner.py [MODELS]  (default base,apex,ridge,ridget). Env STRIP (default 1). With Claude (Anthropic)."""
import sys, os, time, numpy as np
which = (sys.argv[1] if len(sys.argv) > 1 else 'base,apex,ridge,ridget').split(',')
sys.argv = [sys.argv[0], 'p6-06.png', 'none']
src = open('p7_fig6_fit.py').read(); exec(src[:src.index('res = {}; ok = True')])
exec(open('p7_cornerpose.py').read())
from PIL import Image
from scipy.optimize import minimize
from p7_strip import strip
STRIP = os.environ.get('STRIP', '1') != '0'
def frame(c):
    g = 2 - c; K = [np.array(v, float) for v in ((-c, 1), (c, 1), (g, -1), (-g, -1))]      # C, B, G, H
    H = [((0, 1, 0), 1.0), ((0, -1, 0), 1.0), ((2, -(c - g), 0), 2.0), ((-2, -(c - g), 0), 2.0)]
    return g, K, np.array([0.0, c - 1]), c * c + g * g, H
def trap_apex(p):
    c, T, B, k, kk, a = p; g, K, A, R2, H = frame(c); A = A + np.array([0.0, a])
    for Kp in K:
        w = A - Kp; w = w * R2 / (w @ w); kd = w @ Kp
        H.append(((-k * w[0], -k * w[1], 1), T - k * kd)); H.append(((-kk * w[0], -kk * w[1], -1), B - kk * kd))
    return hpoly(H)
def trap_ridge(p, tiling=False):
    c, T, B, k, kk, d = p; g, K, A, R2, H = frame(c); M = [(K[0] + K[3]) / 2, (K[1] + K[2]) / 2, (K[1] + K[2]) / 2, (K[0] + K[3]) / 2]
    for Kp, Mp in zip(K, M):
        for sgn, h, dd, lat in ((1, k * R2, d, T), (-1, kk * R2, (1 - d) if tiling else d, B)):
            gv = np.linalg.solve(np.array([A - Kp, Mp - Kp]), np.array([h, dd * h]))
            H.append(((-gv[0], -gv[1], sgn), lat - gv @ Kp))
    return hpoly(H)
PB = [(1.01, 1.99), (0.01, 3), (0.01, 3), (0.05, 2), (0.05, 2)]
FAM = {'base': (trap, PB, []), 'apex': (trap_apex, PB + [(-0.6, 0.6)], [0.0, 0.2]),
       'ridge': (trap_ridge, PB + [(0.05, 0.95)], [0.5, 0.3]), 'ridget': (lambda p: trap_ridge(p, True), PB + [(0.05, 0.95)], [0.5, 0.3])}
def same(P, Q): return len(P) == len(Q) and all(np.abs(Q - v).sum(1).min() < 1e-7 for v in P)
t = (1.4, 0.3, 0.4, 0.3, 0.25)
assert same(trap(t), trap_apex(t + (0.0,))) and same(trap(t), trap_ridge(t + (0.5,))) and same(trap(t), trap_ridge(t + (0.5,), True)), 'families do not reduce to the text model'
print('CHECK the three one-quantity families reduce to the text model at a = 0, d = 1/2: ok', flush=True)
page = np.array(Image.open('p7-07.png').convert('L')) < 128; K_ = 2.083
x0, y0, x1, y1 = (int(v * K_) for v in (148, 262, 362, 447)); D = page[y0:y1, x0:x1]; D = D[:D.shape[0] // 2 * 2, :D.shape[1] // 2 * 2]
if STRIP: D, info = strip(D); print(f'STRIP 12-V: {info["removed"]} of {info["ink"]} ink px removed', flush=True)
pan = Panel6(D, hidden=False); C_, L_ = extract_corners(D); C_ = np.array(C_)
# drawn corners, panel px, read from 4x gridded crops (29 Dec); view, name, x, y
HAND = [('top', 'C', 16, 13), ('top', 'B', 222, 13), ('top', 'H', 74, 163), ('top', 'G', 167, 163), ('top', 'E', 120, 13), ('top', 'J', 121, 163),
        ('top', 'A', 119, 44), ('top', 'D', 44, 85), ('top', 'F', 194, 91),
        ('front', 'A', 121, 217), ('front', 'D', 44, 258), ('front', 'F', 198, 258), ('front', 'J', 121, 266), ('front', 'C', 17, 271),
        ('front', 'H', 76, 274), ('front', 'G', 170, 274), ('front', 'B', 227, 272), ('front', 'C-', 17, 333), ('front', 'H-', 76, 330),
        ('front', 'G-', 170, 328), ('front', 'B-', 227, 332), ('front', 'J-', 124, 337), ('front', 'D-', 44, 342), ('front', 'F-', 200, 341),
        ('front', 'A-', 123, 372),
        ('side', 'A', 399, 216), ('side', 'E', 430, 222), ('side', 'F', 355, 268), ('side', 'J', 281, 268), ('side', 'G', 281, 273),
        ('side', 'B', 430, 273), ('side', 'G-', 281, 332), ('side', 'B-', 430, 330), ('side', 'J-', 281, 340), ('side', 'F-', 357, 339),
        ('side', 'E-', 430, 365), ('side', 'A-', 406, 372)]
DR = []
for v, n, x, y in HAND:
    dd = np.hypot(C_[:, 0] - x, C_[:, 1] - y); i = dd.argmin(); q = C_[i] if dd[i] <= 5 else np.array([x, y], float)
    DR.append((v, n, q[0], q[1], dd[i] <= 5))
print(f'DRAWN {len(DR)} corners read by hand, {sum(d[4] for d in DR)} snapped to extracted corners (within 5 px)', flush=True)
INNER = {'A', 'D', 'F', 'E', 'J', 'A-', 'D-', 'F-', 'E-', 'J-'}
def project(P, x):
    ang, e, psi, s_, tx, ty, fy, sx = x[0:3], x[3], x[4], x[5], x[6], x[7], x[8], x[9]
    R = rotm(*ang); F, S = views(R, e, psi)
    return {'top': s_ * P @ R[:2].T + [tx, ty], 'front': s_ * P @ F[:2].T + [tx, fy], 'side': s_ * P @ S[:2].T + [sx, fy]}
def table(P, x, show=True):
    pr = project(P, x); out = []
    for v, n, qx, qy, sn in DR:
        dv = pr[v] - [qx, qy]; i = np.hypot(dv[:, 0], dv[:, 1]).argmin(); out.append((v, n, qx, qy, -dv[i, 0], -dv[i, 1], np.hypot(*dv[i])))
    if show:
        for v, n, qx, qy, ex, ey, r in out:
            print(f'    {v:5s} {n:3s} drawn ({qx:6.1f}, {qy:6.1f})  drawn - model ({ex:+6.1f}, {ey:+6.1f})  {r:5.1f} px{"  INNER" if n in INNER else ""}')
    inn = np.array([o[6] for o in out if o[1] in INNER]); outr = np.array([o[6] for o in out if o[1] not in INNER])
    return inn, outr
def overlay_grey(P, x, path):
    Rr = pan.raster(P, x); im = np.full(pan.D.shape + (3,), 255, np.uint8); im[pan.D] = [150, 150, 150]; im[Rr] = [220, 40, 40]
    Image.fromarray(im).resize((pan.D.shape[1] * 2, pan.D.shape[0] * 2), Image.NEAREST).save(path)
def refine(mk, pb, y0):
    n = len(pb)
    def f(y):
        if any(not (lo < v < hi) for v, (lo, hi) in zip(y[:n], pb)): return 1e3
        try: P = mk(tuple(y[:n]))
        except Exception: return 1e3
        return pan.score(P, y[n:])
    o = minimize(f, y0, method='Powell', options=dict(maxiter=6000, xtol=1e-3, ftol=1e-4))
    o = minimize(f, o.x, method='Powell', options=dict(maxiter=6000, xtol=1e-3, ftol=1e-4))
    return o
def pose(s_, T, e=0.0, psi=np.pi / 2): return [0.0, np.pi, np.pi, e, psi, s_, 119.5, 13 + s_, 273 + s_ * T, 430 - s_]
STARTS = [np.r_[(1.38, 0.40, 0.40, 0.33, 0.23), pose(75.0, 0.40)],                                  # read from the drawing
          np.r_[(1.3843, 0.2686, 0.3489, 0.3456, 0.2393), pose(75.8, 0.2686, -0.046, 1.594)]]     # p7realc3d2's best line
res = {}; basebest = None
for name in which:
    mk, pb, extra = FAM[name]; n = len(pb); best = None; t0 = time.time()
    ys = [np.r_[s[:5], [v], s[5:]] if extra else s for s in STARTS for v in (extra[1:] or [0])]
    if extra and basebest is not None: ys += [np.r_[basebest[:5], [v], basebest[5:]] for v in extra]
    for y0_ in ys:
        o = refine(mk, pb, y0_)
        print(f'PROGRESS {name}: start {mk.__name__ if hasattr(mk, "__name__") else name} {np.round(y0_[:n], 3)} -> {o.fun:.2f} px', flush=True)
        if best is None or o.fun < best.fun: best = o; print(f'BEST {name}: {o.fun:.2f} px, shape {np.round(o.x[:n], 4)}', flush=True)
    if name == 'base': basebest = best.x
    P = mk(tuple(best.x[:n])); x = best.x[n:]
    print(f'MODEL {name}: {best.fun:.2f} px; shape {np.round(best.x[:n], 4)}; tilt {x[3]:.3f}, turn {x[4]:.3f}, scale {x[5]:.1f}; '
          f'{len(P)} corners, faces {sorted((len(f) for _, f in facelist(P)), reverse=True)} ({time.time() - t0:.0f} s)', flush=True)
    inn, outr = table(P, x)
    print(f'CORNERS {name}: inner mean {inn.mean():.1f} px, max {inn.max():.1f} px ({(inn > 4).sum()} of {len(inn)} over 4 px); '
          f'outline mean {outr.mean():.1f} px, max {outr.max():.1f} px', flush=True)
    overlay_grey(P, x, f'inner_12-V_{name}.png'); res[name] = (best.fun, inn, outr, best.x[:n])
print('SUMMARY 12-V inner edges (wrong model 12-VII on this panel: 6.93 px, p7realc3d2; pen-width yardstick 12-I: 0.73 px)')
for name, (sc, inn, outr, sh) in res.items():
    extra = '' if name == 'base' else f'; new quantity {sh[5]:+.3f}; inner corners over 4 px {(inn > 4).sum()} of {len(inn)} -> {"EXPLAINS" if inn.max() <= 4 else "NOT EXPLAINED"}'
    print(f'  {name:7s} {sc:5.2f} px; inner mean {inn.mean():4.1f} max {inn.max():4.1f} px; outline mean {outr.mean():4.1f} max {outr.max():4.1f} px{extra}')
ok = 'base' in res and res['base'][0] < 2.5
print('FINAL ok' if ok else 'FINAL FAIL (base did not reproduce p7realc3d2)', flush=True)
