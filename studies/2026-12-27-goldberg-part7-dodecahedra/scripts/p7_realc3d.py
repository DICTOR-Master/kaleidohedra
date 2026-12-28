"""Part VII (29 Dec 2026): REAL-panel refit of 12-V and 12-VII with the 3D corner method (p7_corner3d.c3_fit, strategy c3d), the
strategy of the recovery test p7rec_c3d1 (LAYOUT=sep, KEEP=4: 12-V 4/6, 12-VII 5/6 random drawings recovered; wrong models rejected
12/12). Goldberg's 12-V and 12-VII panels (Fig. 7, page 85, p7-07.png at 300 dpi) show three separate views joined by projection
lines (checked by eye), i.e. the LAYOUT=sep case. Panels cut exactly as p7_fig6_fit.py does (BOX x K, K = 2.083, even size),
wrapped in Panel6 (hidden=False).
Fresh starts: the recovery misses (3 of 12) mean one failed start is no evidence, so each c3d row is run NSTART times. Start 0 is the
recovery test's c3d exactly (the best C3_NH = 2 views' hypotheses and their depth mirrors, tetrahedra drawn with seed 0,
unscrambled Halton shape starts). Start i > 0 takes the NEXT C3_NH views' hypotheses (ranks 2i+1, 2i+2 and their mirrors), draws
the tetrahedra with seed i and scrambles the Halton shape starts with seed i (p7_corner3d.py is read unchanged; only these three
choices are swapped in here). Why the hypotheses move on: on the real panels the views' vote is weak (pilot 29 Dec: 12-V best 11
accepted triples against 9 at tilt near 0 or pi with turn near pi/2, the tilt range of the earlier Fig. 7 fits; 12-VII 10 against
9), so new seeds alone would refit the same two hypotheses. Nothing else changes: no model parameter, no setting, the same p7_views.fit refinement. Reported: every start, best of N and
the spread (min, median, max).
Rows PANEL:MODEL. Default: 12-V:12-V, 12-VII:12-VII (own models), wrong-model controls 12-V:12-VII and 12-VII:12-V, positive control
12-I:12-I (Fig. 6, p6-06.png, K = 2.036) through the existing corner path (p7_cornerpose.corner_fit, as p7_realcorner.py; one run,
the path is deterministic; full run p7realc1 gave 1.82 px, the yardstick for real panels).
Score = the fitter's chamfer in px and % of the drawing size (largest side of the ink's bounding box in the panel).
FINAL ok only from the real controls: each wrong model's best worse than the own model's best on the same panel, and the positive
control at or under CTL_MAX px (default 2.0: the corner refit's control 1.82 px and the 12-IV match 2.00 px it was judged against).
No verdicts on 12-V or 12-VII here. Overlay per row: rc3_PANEL_MODEL.png (drawing grey, best fitted exact model red).
Use: p7_realc3d.py [ROWS]. Env: NSTART (default 4), KEEP (default 4), CTL_MAX, C3_* as p7_corner3d. Honours JOB_DEADLINE: a start is
not begun if the slowest start so far would not finish before it (then PARTIAL; FINAL cannot be ok).
STRIP (29 Dec; default 1): Goldberg's projection and base lines are removed from every panel before corner extraction and scoring
(p7_strip.strip, one rule for all panels, controls included); the before/after mask is saved as strip_PANEL.png (kept black,
removed red) and the row's overlay gets the suffix _strip. STRIP=0 reproduces the runs before 29 Dec. With Claude (Anthropic)."""
import sys, os, time, numpy as np
rows = (sys.argv[1] if len(sys.argv) > 1 else '12-V:12-V,12-VII:12-VII,12-V:12-VII,12-VII:12-V,12-I:12-I').split(',')
sys.argv = [sys.argv[0], 'p6-06.png', 'none']
src = open('p7_fig6_fit.py').read(); exec(src[:src.index('res = {}; ok = True')])
AXIS = False; PHI = False
exec(open('p7_cornerpose.py').read())
C3_SEED = 0; C3_NHB = int(os.environ.get('C3_NH', 2))
_c3 = open('p7_corner3d.py').read()
for a, b in (('np.random.default_rng(0)', 'np.random.default_rng(C3_SEED)'),
             ('qmc.Halton(len(pb), scramble=False)', 'qmc.Halton(len(pb), scramble=C3_SEED > 0, seed=C3_SEED)'),
             ('hy = c3_views(C, T); out = []', 'hy = c3_views(C, T, nh=C3_NHB * (C3_SEED + 1))[2 * C3_NHB * C3_SEED:]; out = []')):
    assert _c3.count(a) == 1, a; _c3 = _c3.replace(a, b)
exec(_c3)
from PIL import Image
KEEP = int(os.environ.get('KEEP', 4)); NSTART = int(os.environ.get('NSTART', 4)); CTL_MAX = float(os.environ.get('CTL_MAX', 2.0))
START0 = int(os.environ.get('START0', 0))   # pilots only: first start index (a pilot can run one later start alone)
DEADLINE = float(os.environ.get('JOB_DEADLINE', 0)) or None
STRIP = os.environ.get('STRIP', '1') != '0'
from p7_strip import strip, overlay as overlay_strip
PAGES = {}
def page(path):
    if path not in PAGES: PAGES[path] = np.array(Image.open(path).convert('L')) < 128
    return PAGES[path]
BOXES = {'12-I': ('p6-06.png', 2.036, (130, 255, 375, 435)),           # p7_fig6_fit.py BOX (Fig. 6) and BOX for p7-07 (Fig. 7)
         '12-V': ('p7-07.png', 2.083, (148, 262, 362, 447)), '12-VII': ('p7-07.png', 2.083, (178, 878, 372, 1032))}
def panel(name):
    pg, k, box = BOXES[name]; x0, y0, x1, y1 = (int(v * k) for v in box); D = page(pg)[y0:y1, x0:x1]
    D = D[:D.shape[0] // 2 * 2, :D.shape[1] // 2 * 2]
    if STRIP:
        K, info = strip(D); overlay_strip(D, K, f'strip_{name}.png')
        print(f'STRIP {name}: {info["removed"]} of {info["ink"]} ink px removed ({info["far"]} away from the views, {info["connector"]} on '
              f'connector branches up to the views; {info["branches"]} branches; {info["views"]} view regions); mask strip_{name}.png', flush=True)
        D = K
    return D
def overlay_grey(pan, P, x, path):
    Rr = pan.raster(P, x); im = np.full(pan.D.shape + (3,), 255, np.uint8); im[pan.D] = [150, 150, 150]; im[Rr] = [220, 40, 40]
    Image.fromarray(im).save(path)
res = {}; allsc = {}; slow = 0.0; partial = False
for row in rows:
    pname, mname = row.split(':')
    D = panel(pname); pan = Panel6(D, hidden=False); H_, W_ = D.shape
    ys, xs = np.nonzero(D); size = max(np.ptp(xs), np.ptp(ys)) + 1
    C, L = extract_corners(D)
    print(f'ROW {row}: panel {W_} x {H_} px, ink {D.mean() * 100:.1f} %, drawing size {size} px, {len(C)} corners, {len(L)} links', flush=True)
    mk, ps, pb = MODELS[mname]; corner = pname == '12-I'
    best = None; scores = []
    for i in range(1) if corner else range(START0, START0 + NSTART):
        if DEADLINE and time.time() + slow > DEADLINE: partial = True; print(f'SKIP {row} start {i}: deadline', flush=True); continue
        C3_SEED = i; t0 = time.time(); lg = lambda m: print(f'PROGRESS {row} s{i} ' + m.strip(), flush=True)
        b, npar = corner_fit(pan, mk, ps, pb, keep=KEEP, log=lg) if corner else c3_fit(pan, mk, ps, pb, keep=KEEP, log=lg)
        dt = time.time() - t0; slow = max(slow, dt); scores.append(b.fun)
        print(f'START {row} {i}: {b.fun:.2f} px = {100 * b.fun / size:.2f} %; params {np.round(b.x[:npar], 4)}, tilt {b.x[npar + 3]:.3f}, '
              f'turn {b.x[npar + 4]:.3f}, scale {b.x[npar + 5]:.1f} ({dt:.0f} s)', flush=True)
        if best is None or b.fun < best.fun: best = b
    if best is None: continue
    res[row] = best.fun; allsc[row] = scores; pp = tuple(best.x[:npar]); x = best.x[npar:]
    tag = f'rc3_{pname}_{mname}' + ('_strip' if STRIP else '') + '.png'; overlay_grey(pan, mk(pp), x, tag)
    print(f'SCORE {row}: best of {len(scores)} {best.fun:.2f} px = {100 * best.fun / size:.2f} % of drawing size; spread min '
          f'{min(scores):.2f} / median {np.median(scores):.2f} / max {max(scores):.2f} px; params {np.round(pp, 4)}, tilt {x[3]:.3f}, '
          f'turn {x[4]:.3f}, scale {x[5]:.1f}; overlay {tag}', flush=True)
print('SUMMARY')
for r, v in res.items(): print(f'  {r:14s} best {v:6.2f} px over {len(allsc[r])} start(s): ' + ' '.join(f'{s:.2f}' for s in allsc[r]))
ok = True
for wrong, own in (('12-V:12-VII', '12-V:12-V'), ('12-VII:12-V', '12-VII:12-VII')):
    if wrong in res and own in res:
        w = res[wrong] > res[own]; ok &= w
        print(f'  wrong-model control {wrong}: {res[wrong]:.2f} px against own {own}: {res[own]:.2f} px '
              f'(difference {res[wrong] - res[own]:+.2f} px; wrong {"worse" if w else "NOT WORSE"})')
    else: ok = False; print(f'  wrong-model control {wrong} against {own}: not run')
if '12-I:12-I' in res:
    c = res['12-I:12-I'] <= CTL_MAX; ok &= c
    print(f'  positive control 12-I:12-I: {res["12-I:12-I"]:.2f} px (yardstick 1.82 px, full run p7realc1; '
          f'{"at or under" if c else "ABOVE"} {CTL_MAX:.2f} px)')
else: ok = False; print('  positive control 12-I:12-I: not run')
print('PARTIAL deadline reached' if partial else 'COMPLETE all rows run', flush=True)
print('FINAL ok' if ok and not partial else 'FINAL FAIL' + (' (PARTIAL)' if partial else ' (a real control failed or was not run)'), flush=True)
