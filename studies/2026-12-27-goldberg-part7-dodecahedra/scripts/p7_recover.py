"""Part VII (28 Dec 2026): RECOVERY TEST of the three-view fitter (DICTO: "is our fitter making many more such mistakes?").
Five fitter faults were found today, four of them answers the search could not reach (squashed RD model, mirrored view frame,
tilt starts short of 0 and pi, one-signed 12-VIII cut, z-axis always upright). A "no match" only means something if the fitter can
find a drawing whose answer is known. So: draw a model ourselves with the fitter's own raster (Panel6.raster, same layout as Goldberg's
panels: top view, front below it, side beside it), at a RANDOM orientation (uniform over all rotations), random shape inside the
model's bounds, random tilt e, side turn psi = +-pi/2, small jitter of scale and offsets; then fit it with one start strategy exactly
as the real fits did (p7_views.fit: half-size ranking of all starts, Powell from the best few) and record the score.
Recovered = below 1.5 px (a perfect fit scores about 0; the raster is 2 px wide).
Strategies: fixed (p7_fixedpose: the cell's z-axis upright or upside down, four quarter turns, tilt pi/2), xstarts (fits 1-3 of
p7_fig6_fit), sphere (300 directions x 24 turns x 4 tilts), corners (p7_cornerpose: the pose solved from the drawn corners paired with
the model's across the three views, then the same p7_views.fit refinement). Control: a trial whose truth IS one of the starts must be
recovered (corners: the true shape and pose are added to the corner starts; the line also says whether the corner solver alone got it).
c3d (p7_corner3d: the drawn corners reconstructed in 3D from the three views, paired with the model's corners through an affine
relaxation of the shape, shape and pose fitted to the paired corners, then the same p7_views.fit refinement; control as for corners). LAYOUT=sep draws the three views apart and wholly
inside the panel, as in Goldberg's figures (scale from the views' extents); default: the old fixed layout (views may overlap or run off).
Wrong-model control: MODEL written DRAWN:FITTED (e.g. RDhex:12-VIII) draws with one model and fits with another; every such trial must
stay at or above 1.5 px (REJECTED), else FINAL FAIL.
STRIP=1 (29 Dec) applies the real panels' projection-line step p7_strip.strip to each synthetic drawing and prints the ink removed
(must be 0: rendered drawings have no projection lines). Use: p7_recover.py MODEL[,MODEL] STRATEGY[,STRATEGY] NTRIALS SEED. Honours JOB_DEADLINE (stops, prints PARTIAL). With Claude (Anthropic)."""
import sys, os, time, numpy as np
models = sys.argv[1].split(','); strategies = sys.argv[2].split(','); ntr = int(sys.argv[3]); seed = int(sys.argv[4])
sys.argv = [sys.argv[0], 'p6-06.png', 'none']
src = open('p7_fig6_fit.py').read(); exec(src[:src.index('res = {}; ok = True')])
from scipy.spatial.transform import Rotation as Rot
DEADLINE = float(os.environ.get('JOB_DEADLINE', 0)) or None
W_, H_ = 800, 900; KEEP = int(os.environ.get('KEEP', 4))
STRIP = os.environ.get('STRIP') == '1'   # 29 Dec: apply p7_strip to the synthetic drawing (check that it is a no-op there)
if STRIP: from p7_strip import strip, overlay as overlay_strip
FIRST = int(os.environ.get('FIRST', 0))   # pilots only: FIRST=1 skips the control trial (then FINAL cannot be ok)
def fixed_starts(W, H):
    out = []
    for b in (0.0, np.pi):
        for sp in (0, np.pi / 2, np.pi, 3 * np.pi / 2):
            for psi0 in (np.pi / 2, -np.pi / 2):
                for sc in (W / 5.0, W / 8.0): out.append((sp, b, 0.0, np.pi / 2, psi0, sc, W * 0.3, H * 0.2, H * 0.68, W * 0.78, 0.0))
    return out
STRAT = {'fixed': fixed_starts, 'xstarts': xstarts, 'sphere': sphere_starts, 'corners': None, 'c3d': None}
if 'corners' in strategies or 'c3d' in strategies: exec(open('p7_cornerpose.py').read())
if 'c3d' in strategies: exec(open('p7_corner3d.py').read())
globals()['AXIS'] = os.environ.get('AXIS') == '1'; globals()['PHI'] = False
rng = np.random.default_rng(seed); res = []; partial = False; SLOW = {}
def truth(mk, ps, pb, control_x=None):
    for _ in range(50):
        p = tuple(rng.uniform(lo + 0.15 * (hi - lo), hi - 0.15 * (hi - lo)) for lo, hi in pb)
        try: P = mk(p)
        except Exception: continue
        if len(P) >= 4: break
    if control_x is not None: return p, P, np.array(control_x, float)
    g, b, a = Rot.random(random_state=int(rng.integers(1 << 30))).as_euler('ZYZ')
    x = np.array([a, b, g, rng.uniform(0.2, np.pi - 0.2), rng.choice([np.pi / 2, -np.pi / 2]), W_ / 6.0 * rng.uniform(0.85, 1.15),
                  W_ * 0.3 + rng.uniform(-10, 10), H_ * 0.2 + rng.uniform(-10, 10), H_ * 0.68 + rng.uniform(-10, 10), W_ * 0.78 + rng.uniform(-10, 10), 0.0])
    if os.environ.get('LAYOUT') == 'sep':   # Goldberg's layout: three separate views, all inside the panel (scale from the extents)
        R = rotm(*x[:3]); F, S = views(R, x[3], x[4])
        xt, yt, yf, xs = P @ R[0], P @ R[1], P @ F[1], P @ S[0]; m = 30.0
        wt, ws, ht, hf = np.ptp(xt), np.ptp(xs), np.ptp(yt), np.ptp(yf)
        s = rng.uniform(0.8, 1.0) * min((W_ - 3 * m) / (wt + ws), (H_ - 3 * m) / (ht + hf))
        gx = W_ - 2 * m - s * (wt + ws); gy = H_ - 2 * m - s * (ht + hf); ux, uy = rng.uniform(0.3, 0.7, 2)
        x[5] = s; x[6] = m + gx * (1 - ux) / 2 - s * xt.min(); x[7] = m + gy * (1 - uy) / 2 - s * yt.min()
        x[8] = m + gy * (1 - uy) / 2 + uy * gy + s * ht - s * yf.min(); x[9] = m + gx * (1 - ux) / 2 + ux * gx + s * wt - s * xs.min()
    return p, P, x
for name in models:
    dname, fname = (name.split(':') + [name])[:2]; wrong = dname != fname
    mk, ps, pb = MODELS[dname]; fmk, fps, fpb = MODELS[fname]
    for strat in strategies:
        XS = STRAT[strat](W_, H_) if STRAT[strat] else sphere_starts(W_, H_, 60, 12)   # corners: control poses drawn from the sphere grid
        for k in range(max(1 if wrong else 0, FIRST), ntr + 1):    # trial 0 = control: the truth is one of the strategy's own starts
            # do not start a trial the slowest so far would not finish (pilot p7rec_sphpilot: a 4-shape random trial ran past the cap)
            if DEADLINE and time.time() + SLOW.get((name, strat), 0) * (1 if k else 4) > DEADLINE: partial = True; break
            ctl = k == 0
            p, P, x = truth(mk, ps, pb, control_x=XS[int(rng.integers(len(XS)))] if ctl else None)
            Dsyn = Panel6(np.zeros((H_, W_), bool)).raster(P, x)
            if STRIP:   # the real panels' projection-line step (p7_strip); a rendered drawing has no projection lines: must remove nothing
                Ks, si = strip(Dsyn); print(f'STRIP trial {k}: {si["removed"]} of {si["ink"]} ink px removed ({si["views"]} view regions)', flush=True)
                if si['removed']: overlay_strip(Dsyn, Ks, f'strip_rec_{name.replace(":", "_")}_{k}.png')
                Dsyn = Ks
            pan = Panel6(Dsyn, hidden=False)
            t0 = time.time(); note = ''
            if strat == 'c3d':
                if ctl:
                    st = c3_starts(pan, fmk, fps, fpb); alone = st[0][0] if st else 1e3
                    best, npar = fit(pan, fmk, [p], [tuple(z) for _, _, z in st[:KEEP - 1]] + [tuple(x)], fpb, keep=KEEP, log=lambda m: None)
                    note = f' [3D corner method alone: best start {alone:.2f} px at half size]'
                else:
                    best, npar = c3_fit(pan, fmk, fps, fpb, keep=KEEP, log=lambda m: print('PROGRESS ' + m.strip(), flush=True))
            elif strat == 'corners':
                if ctl:
                    st = corner_starts(pan, P); alone = st[0][0] if st else 1e3
                    best, npar = fit(pan, fmk, [p], [tuple(z) for _, z in st[:KEEP - 1]] + [tuple(x)], fpb, keep=KEEP, log=lambda m: None)
                    note = f' [corner solver alone: best start {alone:.2f} px at half size]'
                else:
                    best, npar = corner_fit(pan, fmk, fps, fpb, keep=KEEP, log=lambda m: print('PROGRESS ' + m.strip(), flush=True))
            else:
                best, npar = fit(pan, fmk, [p] if ctl else fps, XS, fpb, keep=KEEP, log=lambda m: print('PROGRESS ' + m.strip(), flush=True))
            ok = best.fun < 1.5; SLOW[(name, strat)] = max(SLOW.get((name, strat), 0), (time.time() - t0) / (1 if k else 4))
            res.append((name, strat, ctl, ok))
            verdict = ('WRONG MODEL FITS' if ok else 'REJECTED') if wrong else ('OK' if ok else 'MISS')
            print(f'TRIAL {name} {strat} {"control" if ctl else k}: truth params {np.round(p, 3)}, tilt {x[3]:.2f}: recovered {best.fun:.2f} px '
                  f'{verdict} ({time.time() - t0:.0f} s){note}', flush=True)
            print(f'BEST {name} {strat} trial {k}: {best.fun:.2f} px', flush=True)
print('SUMMARY')
for name in models:
    for strat in strategies:
        r = [o for n, s, c, o in res if n == name and s == strat and not c]; c = [o for n, s, cc, o in res if n == name and s == strat and cc]
        if ':' in name and name.split(':')[0] != name.split(':')[1]:
            print(f'  {name:8s} {strat:8s}: wrong model, rejected {len(r) - sum(r)} of {len(r)}'); continue
        print(f'  {name:8s} {strat:8s}: control {"OK" if all(c) and c else "FAIL" if c else "-"}; random poses recovered {sum(r)} of {len(r)}')
isw = lambda n: ':' in n and n.split(':')[0] != n.split(':')[1]
wrong_ok = not any(o for n, s, c, o in res if isw(n))
ctl_ok = all(o for n, s, c, o in res if c) and any(c for n, s, c, o in res) and wrong_ok
print('PARTIAL deadline reached' if partial else '', flush=True)
print('FINAL ok' if ctl_ok and not partial else 'FINAL FAIL' + (' (PARTIAL)' if partial else ' (a wrong model came under 1.5 px)' if not wrong_ok else ' (a control trial was not recovered)'))
