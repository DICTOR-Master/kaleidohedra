"""Part VII (28 Dec 2026): RECOVERY TEST of the three-view fitter (DICTO: "is our fitter making many more such mistakes?").
Five fitter faults were found today, four of them answers the search could not reach (squashed RD model, mirrored view frame,
tilt starts short of 0 and pi, one-signed 12-VIII cut, z-axis always upright). A "no match" only means something if the fitter can
find a drawing whose answer is known. So: draw a model ourselves with the fitter's own raster (Panel6.raster, same layout as Goldberg's
panels: top view, front below it, side beside it), at a RANDOM orientation (uniform over all rotations), random shape inside the
model's bounds, random tilt e, side turn psi = +-pi/2, small jitter of scale and offsets; then fit it with one start strategy exactly
as the real fits did (p7_views.fit: half-size ranking of all starts, Powell from the best few) and record the score.
Recovered = below 1.5 px (a perfect fit scores about 0; the raster is 2 px wide).
Strategies: fixed (p7_fixedpose: the cell's z-axis upright or upside down, four quarter turns, tilt pi/2), xstarts (fits 1-3 of
p7_fig6_fit), sphere (300 directions x 24 turns x 4 tilts). Control: a trial whose truth IS one of the starts must be recovered.
Use: p7_recover.py MODEL[,MODEL] STRATEGY[,STRATEGY] NTRIALS SEED. Honours JOB_DEADLINE (stops, prints PARTIAL). With Claude (Anthropic)."""
import sys, os, time, numpy as np
models = sys.argv[1].split(','); strategies = sys.argv[2].split(','); ntr = int(sys.argv[3]); seed = int(sys.argv[4])
sys.argv = [sys.argv[0], 'p6-06.png', 'none']
src = open('p7_fig6_fit.py').read(); exec(src[:src.index('res = {}; ok = True')])
from scipy.spatial.transform import Rotation as Rot
DEADLINE = float(os.environ.get('JOB_DEADLINE', 0)) or None
W_, H_ = 800, 900; KEEP = int(os.environ.get('KEEP', 4))
def fixed_starts(W, H):
    out = []
    for b in (0.0, np.pi):
        for sp in (0, np.pi / 2, np.pi, 3 * np.pi / 2):
            for psi0 in (np.pi / 2, -np.pi / 2):
                for sc in (W / 5.0, W / 8.0): out.append((sp, b, 0.0, np.pi / 2, psi0, sc, W * 0.3, H * 0.2, H * 0.68, W * 0.78, 0.0))
    return out
STRAT = {'fixed': fixed_starts, 'xstarts': xstarts, 'sphere': sphere_starts}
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
    return p, P, x
for name in models:
    mk, ps, pb = MODELS[name]
    for strat in strategies:
        XS = STRAT[strat](W_, H_)
        for k in range(ntr + 1):          # trial 0 = control: the truth is one of the strategy's own starts
            # do not start a trial the slowest so far would not finish (pilot p7rec_sphpilot: a 4-shape random trial ran past the cap)
            if DEADLINE and time.time() + SLOW.get((name, strat), 0) * (1 if k else 4) > DEADLINE: partial = True; break
            ctl = k == 0
            p, P, x = truth(mk, ps, pb, control_x=XS[int(rng.integers(len(XS)))] if ctl else None)
            pan = Panel6(Panel6(np.zeros((H_, W_), bool)).raster(P, x), hidden=False)
            t0 = time.time()
            best, npar = fit(pan, mk, [p] if ctl else ps, XS, pb, keep=KEEP, log=lambda m: None)
            ok = best.fun < 1.5; SLOW[(name, strat)] = max(SLOW.get((name, strat), 0), (time.time() - t0) / (1 if k else 4))
            res.append((name, strat, ctl, ok))
            print(f'TRIAL {name} {strat} {"control" if ctl else k}: truth params {np.round(p, 3)}, tilt {x[3]:.2f}: recovered {best.fun:.2f} px '
                  f'{"OK" if ok else "MISS"} ({time.time() - t0:.0f} s)', flush=True)
            print(f'BEST {name} {strat} trial {k}: {best.fun:.2f} px', flush=True)
print('SUMMARY')
for name in models:
    for strat in strategies:
        r = [o for n, s, c, o in res if n == name and s == strat and not c]; c = [o for n, s, cc, o in res if n == name and s == strat and cc]
        print(f'  {name:8s} {strat:8s}: control {"OK" if all(c) and c else "FAIL" if c else "-"}; random poses recovered {sum(r)} of {len(r)}')
ctl_ok = all(o for n, s, c, o in res if c) and any(c for n, s, c, o in res)
print('PARTIAL deadline reached' if partial else '', flush=True)
print('FINAL ok' if ctl_ok and not partial else 'FINAL FAIL' + (' (PARTIAL)' if partial else ' (a control trial was not recovered)'))
