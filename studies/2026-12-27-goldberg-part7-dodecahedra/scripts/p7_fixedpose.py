"""Part VII (28 Dec 2026): fixed-pose fits for the plain orthographic panels. Goldberg draws these cells with the prism axis vertical
in the top view and the front view an elevation, which in p7_views' view model is a tilt e near pi/2 (found on 12-I: e = 1.544).
The top-view orientation is fixed to the cell's own axes, with spin 0, 90, 180, 270 deg and upside-down; the shape parameters,
e (from pi/2), phi, psi, scale and offsets are fitted by Powell from every pose. Same scoring and control (the stretched RD) as
p7_fig6_fit.py. Use: p7_fixedpose.py PAGE.png PANEL[,PANEL]. FINAL ok when every panel fits under 4 px and beats the control.
With Claude (Anthropic)."""
import sys, numpy as np
page = sys.argv[1]; panels = sys.argv[2].split(','); sys.argv = [sys.argv[0], page, 'none']
src = open('p7_fig6_fit.py').read(); exec(src[:src.index('res = {}; ok = True')])
from scipy.optimize import minimize
def poses():
    for b in (0.0, np.pi):
        for sp in (0, np.pi / 2, np.pi, 3 * np.pi / 2): yield (sp, b, 0.0)
def fitpose(pan, mk, ps, pb, W_, H_):
    best = None; npar = len(ps[0])
    for ang in poses():
        for p0 in ps:
            def f(y):
                p = y[:npar]
                if any(not (lo < v < hi) for v, (lo, hi) in zip(p, pb)): return 1e3
                try: P = mk(tuple(p))
                except Exception: return 1e3
                e, phi, psi, s_, tx, ty, fy, sx = y[npar:]
                return pan.score(P, (*ang, e, psi, s_, tx, ty, fy, sx, phi))
            for psi0 in (np.pi / 2, -np.pi / 2):
                for sc in (W_ / 5.0, W_ / 8.0):
                    y0 = np.r_[p0, np.pi / 2, 0.0, psi0, sc, W_ * 0.3, H_ * 0.2, H_ * 0.68, W_ * 0.78]
                    if f(y0) > 50: continue
                    o = minimize(f, y0, method='Powell', options=dict(maxiter=6000, xtol=1e-3, ftol=1e-4))
                    if best is None or o.fun < best[0]: best = (o.fun, ang, o.x)
    return best, npar
ok = True
for name in panels:
    x0_, y0_, x1_, y1_ = (int(v * K) for v in BOX[name]); D = PAGE[y0_:y1_, x0_:x1_]; D = D[:D.shape[0] // 2 * 2, :D.shape[1] // 2 * 2]
    pan = Panel6(D, hidden=False); H_, W_ = D.shape
    mk, ps, pb = MODELS[name]; b, npar = fitpose(pan, mk, ps, pb, W_, H_)
    cm, cps, cpb = MODELS['12-IV']; c, _ = fitpose(pan, cm, cps, cpb, W_, H_)
    good = b[0] < 4 and b[0] < c[0]; ok &= good
    print(f'{name}: pose {np.round(b[1], 3)}, params {np.round(b[2][:npar], 4)}, tilt {b[2][npar]:.3f}, turn {b[2][npar+1]:.3f}: {b[0]:.2f} px; control {c[0]:.2f} px  {"MATCH" if good else "no match"}', flush=True)
    e, phi, psi, s_, tx, ty, fy, sx = b[2][npar:]
    overlay(pan, mk(tuple(b[2][:npar])), (*b[1], e, psi, s_, tx, ty, fy, sx, phi), f'ov_fixed_{name}.png')
print('FINAL ok' if ok else 'FINAL FAIL')
