"""Part VII (28 Dec 2026), Fig. 6 fit 5 for 12-I and 12-IV: the top-view orientation fixed as the drawing shows it (12-I: pencil axis
along the image x axis, a square face toward the viewer, spin 0 or 45 deg; 12-IV: the stretched 3-fold axis exactly toward the viewer,
spin over 0..120 deg in 5 deg steps), only stretch, tilt e, turn phi, side turn psi, scale and offsets fitted (Powell from every
spin). Same scoring and control as p7_fig6_fit.py. FINAL ok when both fit under 4 px and beat their control. With Claude (Anthropic)."""
import sys, numpy as np
sys.argv = [sys.argv[0], sys.argv[1] if len(sys.argv) > 1 else 'p6-06.png', 'none']
src = open('p7_fig6_fit.py').read(); exec(src[:src.index('res = {}; ok = True')])
from scipy.optimize import minimize
def eul(M): g_, b_, a_ = Rot.from_matrix(M).as_euler('ZYZ'); return a_, b_, g_
def pose(name, sp):
    if name == '12-I':
        c_, s_ = np.cos(sp), np.sin(sp); return np.array([[0, 0, 1], [c_, s_, 0], [-s_, c_, 0]], float)
    z = np.ones(3) / np.sqrt(3); x0 = np.array([1, -1, 0]) / np.sqrt(2); y0 = np.cross(z, x0)
    x = np.cos(sp) * x0 + np.sin(sp) * y0; return np.array([x, np.cross(z, x), z])
E0S = (np.pi / 2, 1.25)   # fit 6: the front view is an elevation (tilt near pi/2, found on 12-I)
ok = True
for name, mk, lam0, spins, ctl in [
                                   ('12-IV', rd, 1.3, list(np.arange(0, 2 * np.pi / 3, np.pi / 36)), ('12-I', pencil, 1.0))]:
    x0_, y0_, x1_, y1_ = (int(v * K) for v in BOX[name]); D = PAGE[y0_:y1_, x0_:x1_]; D = D[:D.shape[0] // 2 * 2, :D.shape[1] // 2 * 2]
    pan = Panel6(D, hidden=False); H_, W_ = D.shape
    def run(model, lam_start):
        best = None
        for sp in spins:
            a_, b_, g_ = eul(pose(name, sp))
            def f(y):
                lam, e, phi, psi, s_, tx, ty, fy, sx = y
                if not (0.2 < lam < 3): return 1e3
                return pan.score(model((lam,)), (a_, b_, g_, e, psi, s_, tx, ty, fy, sx, phi))
            for e0 in E0S:
                for psi0 in (np.pi / 2, -np.pi / 2):
                    for sc in (W_ / 5.0, W_ / 8.0):
                        y0 = np.array([lam_start, e0, 0.0, psi0, sc, W_ * 0.3, H_ * 0.2, H_ * 0.68, W_ * 0.78])
                        o = minimize(f, y0, method='Powell', options=dict(maxiter=4000, xtol=1e-3, ftol=1e-4))
                        if best is None or o.fun < best[0]: best = (o.fun, sp, o.x)
        return best
    b = run(mk, lam0); c = run(ctl[1], ctl[2])
    good = b[0] < 4 and b[0] < c[0]; ok &= good
    print(f'{name}: fixed pose, spin {np.degrees(b[1]):.0f} deg, stretch {b[2][0]:.4f}, tilt {b[2][1]:.3f}, turn {b[2][2]:.3f}: {b[0]:.2f} px; control {c[0]:.2f} px  {"MATCH" if good else "no match"}', flush=True)
    a_, b_, g_ = eul(pose(name, b[1])); lam, e, phi, psi, s_, tx, ty, fy, sx = b[2]
    overlay(pan, mk((lam,)), (a_, b_, g_, e, psi, s_, tx, ty, fy, sx, phi), f'ov_fig6fixed6_{name}.png')
print('FINAL ok' if ok else 'FINAL FAIL')
