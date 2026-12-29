"""Part VII (29 Dec 2026): Goldberg's 12-VII drawing (Fig. 7, p. 85) fitted from the pose READ from the drawing.
Purpose: jobs p7realc3d1 and p7realc3d2 never found the pose of 12-VII (own model 7.65 px, wrong model 7.31 px: UNDECIDED, a
method obstacle). Read corner by corner (29 Dec), the three views are the plain ones: top = plan from above (parallelogram, the
four cap faces meeting over its middle), front = true elevation seen along the plan's vertical, side = that elevation turned 90
degrees (checked on the page: plan x = front x, front heights = side heights, side width = plan depth). The same pose p7_v_inner.py
found for 12-V. This script starts every model in that pose (prism axis upright; spin 0, 90, 180, 270 degrees about it; scale and
offsets set from the drawn views' boxes; both side-view senses) and refines with the fitter's own score and Powell, twice.
No model quantity is added: 'para' is p7_fig6_fit.para (a, B, H, rt, rb), 'parasym' the same with rt = rb (Goldberg: "the top and
bottom caps must be the same"), 'trap' is the text's 12-V (wrong model here; own model on the 12-V panel).
Rows PANEL:MODEL, e.g. 12-VII:para 12-VII:parasym 12-VII:trap 12-V:para. Corner table as p7_v_inner.py (12-VII corners read by
hand from 4x gridded crops, snapped to extracted corners within 5 px). Prints verdict numbers only; FINAL ok = rows ran.
Env STRIP (default 1), SPINS (default 0,1,2,3). With Claude (Anthropic)."""
import sys, os, time, numpy as np
rows = sys.argv[1:] or ['12-VII:para']
sys.argv = [sys.argv[0], 'p6-06.png', 'none']
src = open('p7_fig6_fit.py').read(); exec(src[:src.index('res = {}; ok = True')])
exec(open('p7_cornerpose.py').read())
from PIL import Image
from scipy.optimize import minimize
from p7_strip import strip
STRIP = os.environ.get('STRIP', '1') != '0'; SPINS = [int(v) for v in os.environ.get('SPINS', '0,1,2,3').split(',')]
BOXES = {'12-V': (148, 262, 362, 447), '12-VII': (178, 878, 372, 1032)}
# drawn view boxes (x0, y0, x1, y1) in panel px, from the corner readings: top, front, side
VB = {'12-VII': ((12, 18, 243, 109), (12, 175, 247, 313), (296, 175, 389, 315)), '12-V': ((16, 13, 222, 163), (16, 217, 227, 372), (281, 216, 430, 372))}
HAND = {'12-VII': [('top', 'TL', 62, 18), ('top', 'TR', 243, 18), ('top', 'BR', 193, 109), ('top', 'BL', 12, 108), ('top', 'ML', 37, 65), ('top', 'MR', 218, 65),
                   ('top', 'MT', 145, 19), ('top', 'MB', 97, 108), ('top', 'A', 120, 65),
                   ('front', 'A', 119, 175), ('front', 'ML', 37, 200), ('front', 'MR', 218, 200), ('front', 'MB', 100, 202), ('front', 'BL', 12, 228),
                   ('front', 'BR', 197, 228), ('front', 'TR', 247, 235), ('front', 'BL-', 12, 270), ('front', 'BR-', 197, 268), ('front', 'TR-', 247, 262),
                   ('front', 'ML-', 35, 292), ('front', 'MR-', 218, 290), ('front', 'MB-', 100, 292), ('front', 'A-', 120, 313),
                   ('side', 'A', 341, 175), ('side', 'ML', 296, 205), ('side', 'MR', 389, 205), ('side', 'CL', 296, 228), ('side', 'CR', 389, 232),
                   ('side', 'M', 341, 200), ('side', 'CL-', 296, 265), ('side', 'CR-', 389, 262), ('side', 'M-', 341, 288), ('side', 'ML-', 296, 292),
                   ('side', 'MR-', 389, 292), ('side', 'A-', 341, 315)], '12-V': []}
PARA = MODELS['12-VII']; TRAP = MODELS['12-V']
FAM = {'para': (para, [(0.276, 0.5, 0.2, 0.27, 0.27)] + PARA[1], PARA[2]),
       'parasym': (lambda p: para((p[0], p[1], p[2], p[3], p[3])), [(0.276, 0.5, 0.2, 0.27), (0.5, 0.6, 0.3, 0.4), (0.3, 0.5, 0.2, 0.3)], PARA[2][:4]),
       'trap': (trap, [(1.38, 0.30, 0.35, 0.33, 0.23)] + TRAP[1], TRAP[2])}
PAGE7 = np.array(Image.open('p7-07.png').convert('L')) < 128
def panel(name):
    x0, y0, x1, y1 = (int(v * 2.083) for v in BOXES[name]); D = PAGE7[y0:y1, x0:x1]; D = D[:D.shape[0] // 2 * 2, :D.shape[1] // 2 * 2]
    if STRIP: D, info = strip(D); print(f'STRIP {name}: {info["removed"]} of {info["ink"]} ink px removed', flush=True)
    return D
def project(P, x):
    R = rotm(*x[0:3]); F, S = views(R, x[3], x[4]); s_ = x[5]
    return {'top': s_ * P @ R[:2].T + [x[6], x[7]], 'front': s_ * P @ F[:2].T + [x[6], x[8]], 'side': s_ * P @ S[:2].T + [x[9], x[8]]}
def start(P, spin, psi, vb):       # prism axis upright, seen from above; scale from the plan's box, offsets from the three boxes
    x = np.array([spin * np.pi / 2, np.pi, np.pi, 0.0, psi, 1.0, 0, 0, 0, 0]); pr = project(P, x)
    w = np.ptp(pr['top'], 0); s_ = 0.5 * ((vb[0][2] - vb[0][0]) / w[0] + (vb[0][3] - vb[0][1]) / w[1]); x[5] = s_; pr = project(P, x)
    mid = lambda a: (a.max(0) + a.min(0)) / 2; ctr = lambda b: np.array([(b[0] + b[2]) / 2, (b[1] + b[3]) / 2])
    x[6], x[7] = ctr(vb[0]) - mid(pr['top']); x[8] = (ctr(vb[1]) - mid(pr['front']))[1]; x[9] = (ctr(vb[2]) - mid(pr['side']))[0]
    return x
res = {}
for row in rows:
    pname, mname = row.split(':'); D = panel(pname); pan = Panel6(D, hidden=False); C_, L_ = extract_corners(D); C_ = np.array(C_)
    mk, ps, pb = FAM[mname]; n = len(pb); best = None; t0 = time.time()
    def f(y):
        if any(not (lo < v < hi) for v, (lo, hi) in zip(y[:n], pb)): return 1e3
        try: P = mk(tuple(y[:n]))
        except Exception: return 1e3
        return pan.score(P, y[n:])
    cand = []
    for p in ps:
        P = mk(tuple(p))
        for spin in SPINS:
            for psi in (np.pi / 2, -np.pi / 2):
                y0_ = np.r_[p, start(P, spin, psi, VB[pname])]; cand.append((f(y0_), y0_))
    cand.sort(key=lambda t: t[0])
    print(f'ROW {row}: {len(cand)} starts in the read pose, start scores {cand[0][0]:.2f} to {cand[-1][0]:.2f} px; refining the best {min(6, len(cand))}', flush=True)
    for v0, y0_ in cand[:6]:
        o = minimize(f, y0_, method='Powell', options=dict(maxiter=6000, xtol=1e-3, ftol=1e-4))
        o = minimize(f, o.x, method='Powell', options=dict(maxiter=6000, xtol=1e-3, ftol=1e-4))
        print(f'PROGRESS {row}: start {v0:.2f} -> {o.fun:.2f} px', flush=True)
        if best is None or o.fun < best.fun: best = o; print(f'BEST {row}: {o.fun:.2f} px, shape {np.round(o.x[:n], 4)}', flush=True)
    P = mk(tuple(best.x[:n])); x = best.x[n:]
    print(f'MODEL {row}: {best.fun:.2f} px; shape {np.round(best.x[:n], 4)}; spin {x[0]:.3f}, tilt {x[3]:.3f}, turn {x[4]:.3f}, scale {x[5]:.1f}; '
          f'{len(P)} corners, faces {sorted((len(f_) for _, f_ in facelist(P)), reverse=True)} ({time.time() - t0:.0f} s)', flush=True)
    pr = project(P, x); rr = []
    for v, nm, hx, hy in HAND[pname]:
        dd = np.hypot(C_[:, 0] - hx, C_[:, 1] - hy); i = dd.argmin(); q = C_[i] if dd[i] <= 5 else np.array([hx, hy], float)
        dv = q - pr[v]; j = np.hypot(dv[:, 0], dv[:, 1]).argmin(); rr.append(np.hypot(*dv[j]))
        print(f'    {v:5s} {nm:3s} drawn ({q[0]:6.1f}, {q[1]:6.1f})  drawn - model ({dv[j, 0]:+6.1f}, {dv[j, 1]:+6.1f})  {rr[-1]:5.1f} px')
    if rr: rr = np.array(rr); print(f'CORNERS {row}: {len(rr)} drawn corners, mean {rr.mean():.1f} px, max {rr.max():.1f} px, {(rr > 4).sum()} over 4 px', flush=True)
    Rr = pan.raster(P, x); im = np.full(D.shape + (3,), 255, np.uint8); im[D] = [150, 150, 150]; im[Rr] = [220, 40, 40]
    Image.fromarray(im).resize((D.shape[1] * 2, D.shape[0] * 2), Image.NEAREST).save(f'pose_{pname}_{mname}.png'); res[row] = best.fun
print('SUMMARY (pen-width yardstick 12-I: 0.73 px)')
for r, v in res.items(): print(f'  {r:16s} {v:5.2f} px')
print('FINAL ok' if len(res) == len(rows) else 'FINAL FAIL', flush=True)
