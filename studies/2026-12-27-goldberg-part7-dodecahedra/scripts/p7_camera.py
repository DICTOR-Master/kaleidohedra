"""Part VII (28 Dec 2026), DICTO: "a camera perspective alignment too, as drawings may change projection and perspective". The
fixed-pose fit (p7_fixedpose.py) with each view generalised from orthographic to (a) OBLIQUE parallel projection: a point at depth
w along the view direction is drawn shifted by w (ox, oy) (cavalier/cabinet drawings: the plane through the centre keeps its true
shape, raised points slide), and (b) PERSPECTIVE: a camera at distance d (in units of the solid) from the centre, image scaled by
d / (d - w). Fitted per view: ox, oy (top, front, side) and one 1/d for all views (1/d = 0 is parallel). Use: p7_camera.py PAGE
PANEL[,PANEL] [oblique|persp|both]. Prints the orthographic fit beside it (same poses), so the gain is read directly. With Claude
(Anthropic)."""
import sys, numpy as np
page = sys.argv[1]; panels = sys.argv[2].split(','); mode = sys.argv[3] if len(sys.argv) > 3 else 'both'
sys.argv = [sys.argv[0], page, 'none']
src = open('p7_fig6_fit.py').read(); exec(src[:src.index('res = {}; ok = True')])
from scipy.optimize import minimize
def draw_cam(dr, P, FL, R, s, t2, w, ob, inv_d):
    depth = P @ R[2]; sc = 1.0 / np.maximum(1 - inv_d * depth, 0.2)          # perspective: viewer on the -R[2] side at distance d
    Q = (P @ R[:2].T) * sc[:, None] + np.outer(depth, ob)                    # oblique shift by depth
    seen = set()
    for n, f in FL:
        if not (n @ R[2] < -1e-9): continue                                   # visible faces only (as the parallel model)
        idx = list(f); cq = P[idx].mean(0); ex = P[idx] - cq; o = np.argsort(np.arctan2(ex @ R[1], ex @ R[0])); idx = [idx[i] for i in o]
        for i in range(len(idx)):
            e = tuple(sorted((idx[i], idx[(i + 1) % len(idx)])))
            if e in seen: continue
            seen.add(e); dr.line([tuple(s * Q[e[0]] + t2), tuple(s * Q[e[1]] + t2)], fill=255, width=w)
class PanelCam(Panel):
    def raster(self, P, x, half=False):
        ang, e, psi, s_, tx, ty, fy, sx, phi = x[0:3], x[3], x[4], x[5], x[6], x[7], x[8], x[9], x[10]
        ob = np.array(x[11:17]).reshape(3, 2); inv_d = x[17]
        k = 0.5 if half else 1.0; D = self.Dh if half else self.D
        R = rotm(*ang); F, S = views(R, e, psi)
        F2 = np.array([np.cos(phi) * F[0] + np.sin(phi) * F[2], F[1], -np.sin(phi) * F[0] + np.cos(phi) * F[2]])
        S = np.array([np.cos(psi) * F2[0] + np.sin(psi) * F2[2], F2[1], -np.sin(psi) * F2[0] + np.cos(psi) * F2[2]])
        FL = facelist(P); im = Image.new('L', (D.shape[1], D.shape[0]), 0); dr = ImageDraw.Draw(im); w = 1 if half else 2
        for M, t2, o in ((R, (tx, ty), ob[0]), (F2, (tx, fy), ob[1]), (S, (sx, fy), ob[2])):
            draw_cam(dr, P, FL, M, s_ * k, np.array(t2) * k, w, o, inv_d)
        return np.array(im) > 0
def poses():
    for b in (0.0, np.pi):
        for sp in (0, np.pi / 2, np.pi, 3 * np.pi / 2): yield (sp, b, 0.0)
FREE_OB = mode in ('oblique', 'both'); FREE_D = mode in ('persp', 'both')
def fitcam(pan, mk, ps, pb, W_, H_, cam):
    best = None; npar = len(ps[0])
    for ang in poses():
        for p0 in ps:
            def f(y):
                p = y[:npar]
                if any(not (lo < v < hi) for v, (lo, hi) in zip(p, pb)): return 1e3
                try: P = mk(tuple(p))
                except Exception: return 1e3
                e, phi, psi, s_, tx, ty, fy, sx = y[npar:npar + 8]; rest = y[npar + 8:]
                ob = rest[:6] if (cam and FREE_OB) else np.zeros(6)
                inv_d = (rest[6] if FREE_OB else rest[0]) if (cam and FREE_D) else 0.0
                if not (0 <= inv_d < 0.5) or np.any(np.abs(ob) > 1.5): return 1e3
                return pan.score(P, (*ang, e, psi, s_, tx, ty, fy, sx, phi, *ob, inv_d))
            for psi0 in (np.pi / 2, -np.pi / 2):
                for e0 in (np.pi / 2, 2.9):
                    y0 = np.r_[p0, e0, 0.0, psi0, W_ / 6.0, W_ * 0.3, H_ * 0.2, H_ * 0.68, W_ * 0.78]
                    if cam: y0 = np.r_[y0, np.zeros(6) if FREE_OB else [], [0.02] if FREE_D else []]
                    if f(y0) > 50: continue
                    o = minimize(f, y0, method='Powell', options=dict(maxiter=8000, xtol=1e-3, ftol=1e-4))
                    if best is None or o.fun < best[0]: best = (o.fun, ang, o.x)
    return best, npar
for name in panels:
    x0_, y0_, x1_, y1_ = (int(v * K) for v in BOX[name]); D = PAGE[y0_:y1_, x0_:x1_]; D = D[:D.shape[0] // 2 * 2, :D.shape[1] // 2 * 2]
    pan = PanelCam(D, hidden=False); H_, W_ = D.shape; mk, ps, pb = MODELS[name]
    b0, npar = fitcam(pan, mk, ps, pb, W_, H_, False); b1, _ = fitcam(pan, mk, ps, pb, W_, H_, True)
    print(f'{name}: orthographic {b0[0]:.2f} px; {mode} {b1[0]:.2f} px; params {np.round(b1[2][:npar], 4)}; camera terms {np.round(b1[2][npar + 8:], 3)}', flush=True)
    y = b1[2]; rest = y[npar + 8:]; ob = rest[:6] if FREE_OB else np.zeros(6); inv_d = (rest[6] if FREE_OB else rest[0]) if FREE_D else 0.0
    e, phi, psi, s_, tx, ty, fy, sx = y[npar:npar + 8]
    Rr = pan.raster(mk(tuple(y[:npar])), (*b1[1], e, psi, s_, tx, ty, fy, sx, phi, *ob, inv_d))
    im = np.stack([~pan.D * 255] * 3, -1).astype(np.uint8); im[Rr] = [220, 40, 40]; Image.fromarray(im).save(f'ov_cam_{name}.png')
