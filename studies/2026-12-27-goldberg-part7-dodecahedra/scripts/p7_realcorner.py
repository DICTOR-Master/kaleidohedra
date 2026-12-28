"""Part VII (28 Dec 2026): REAL-panel refit with the corner method (p7_cornerpose.corner_fit), the strategy that passed the recovery
test p7rec_cn1 (12-VIII 6/6, RDhex 6/6 random poses, wrong models rejected 12/12). Each of Goldberg's panels is cut from the page
exactly as p7_fig6_fit.py does (BOX x K, even size), wrapped in Panel6 (hidden=False), and fitted with corner_fit with the same
settings as the recovery test (CP_* defaults, KEEP=4): corners extracted from the panel, corner starts and corner least squares,
then p7_views.fit (Powell on the full-size chamfer). Score = the fitter's chamfer score in px; also given as % of the drawing size
(= largest side of the ink's bounding box in the panel). Recovery threshold of the test: 1.5 px (the raster is 2 px wide).
Rows PANEL:MODEL[:UP]; UP = x sets VIII_UP=x for the 12-VIII model (Goldberg stands a 4-fold axis NOT in the cut plane upright;
README "which axis"), z = default (cut plane through the upright z-axis).
Default rows (in run order): 12-VIII:12-VIII:x and, last, 12-VIII:12-VIII:z (own model, both axes), 12-IV:RDhex (own model: the matched member, DICTO's
perfect hexagon version), wrong-model controls 12-VIII:RDhex and 12-IV:12-VIII:x, positive control 12-I:12-I (Fig. 6, earlier MATCH
1.92 px with the fixed-pose fitter, fit 5; one shape parameter like the cells the corner test cleared).
Pages: Fig. 6 = p6-06.png (300 dpi, K = 2.036); Fig. 8 = p8-08.png (600 dpi, K = 5700 / 900), path from P8 (default ../v8b/p8-08.png).
The Fig. 8 panel is reduced to 300 dpi (S8 = 2, any-ink pooling) so that all panels are drawn at one scale (538 x 616 px, like the
Fig. 6 panels and below the test's 800 x 900); at 600 dpi (1076 x 1234 px, 137 corners) the corner stage alone ran past a 5-min pilot.
Overlay per row: rc_PANEL_MODEL[_UP].png (drawing grey, fitted exact model red).
Use: p7_realcorner.py [ROWS]. Honours JOB_DEADLINE (a row is not started if the slowest row so far would not finish; PARTIAL).
No verdicts here: the script prints scores and the control comparisons only.
STRIP (29 Dec; default 1): Goldberg's projection and base lines are removed from every panel before corner extraction and scoring
(p7_strip.strip, one rule for all panels, controls included); the before/after mask is saved as strip_PANEL.png (kept black,
removed red) and the row's overlay gets the suffix _strip. STRIP=0 reproduces the runs before 29 Dec. With Claude (Anthropic)."""
import sys, os, time, numpy as np
rows = (sys.argv[1] if len(sys.argv) > 1 else
        '12-VIII:12-VIII:x,12-IV:RDhex,12-I:12-I,12-VIII:RDhex,12-IV:12-VIII:x,12-VIII:12-VIII:z').split(',')
sys.argv = [sys.argv[0], 'p6-06.png', 'none']
src = open('p7_fig6_fit.py').read(); exec(src[:src.index('res = {}; ok = True')])
AXIS = False; PHI = False
exec(open('p7_cornerpose.py').read())
from PIL import Image
KEEP = int(os.environ.get('KEEP', 4)); DEADLINE = float(os.environ.get('JOB_DEADLINE', 0)) or None
STRIP = os.environ.get('STRIP', '1') != '0'
from p7_strip import strip, overlay as overlay_strip
P8 = os.environ.get('P8', '../v8b/p8-08.png'); S8 = int(os.environ.get('S8', 2))
PAGES = {}
def page(path):
    if path not in PAGES: PAGES[path] = np.array(Image.open(path).convert('L')) < 128
    return PAGES[path]
BOX6 = {'12-I': (130, 255, 375, 435), '12-II': (510, 235, 745, 440), '12-II-0': (145, 590, 375, 775),
        '12-III': (535, 570, 765, 770), '12-III-0': (135, 940, 365, 1120), '12-IV': (530, 860, 790, 1150)}
def panel(name):                      # same cut as p7_fig6_fit.py
    if name == '12-VIII': pg, k, box = page(P8), 5700 / 900, (205, 105, 375, 300)
    else: pg, k, box = page('p6-06.png'), 2.036, BOX6[name]
    x0, y0, x1, y1 = (int(v * k) for v in box); D = pg[y0:y1, x0:x1]
    f = S8 if name == '12-VIII' else 1
    if f > 1:                         # 600 dpi -> 300 dpi (as Fig. 6): a pixel is ink when any of its f x f source pixels is
        H, W = D.shape[0] // f * f, D.shape[1] // f * f; D = D[:H, :W].reshape(H // f, f, W // f, f).any(axis=(1, 3))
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
res = {}; slow = 0.0; partial = False
for row in rows:
    parts = row.split(':'); pname, mname = parts[0], parts[1]; up = parts[2] if len(parts) > 2 else ''
    if DEADLINE and time.time() + slow > DEADLINE: partial = True; print(f'SKIP {row}: deadline', flush=True); continue
    if up == 'x': os.environ['VIII_UP'] = 'x'
    else: os.environ.pop('VIII_UP', None)
    D = panel(pname); pan = Panel6(D, hidden=False); H_, W_ = D.shape
    ys, xs = np.nonzero(D); size = max(np.ptp(xs), np.ptp(ys)) + 1
    C, L = extract_corners(D)
    print(f'ROW {row}: panel {W_} x {H_} px, ink {D.mean() * 100:.1f} %, drawing size {size} px, {len(C)} corners, {len(L)} links', flush=True)
    mk, ps, pb = MODELS[mname]; t0 = time.time()
    best, npar = corner_fit(pan, mk, ps, pb, keep=KEEP, log=lambda m: print(f'PROGRESS {row} ' + m.strip(), flush=True))
    dt = time.time() - t0; slow = max(slow, dt)
    pp = tuple(best.x[:npar]); x = best.x[npar:]
    res[row] = best.fun
    tag = f'rc_{pname}_{mname}' + (f'_{up}' if up else '') + ('_strip' if STRIP else '') + '.png'
    overlay_grey(pan, mk(pp), x, tag)
    print(f'SCORE {row}: {best.fun:.2f} px = {100 * best.fun / size:.2f} % of drawing size; {"under" if best.fun < 1.5 else "at or above"} '
          f'1.5 px; params {np.round(pp, 4)}, tilt {x[3]:.3f}, turn {x[4]:.3f}, scale {x[5]:.1f}; overlay {tag} ({dt:.0f} s)', flush=True)
print('SUMMARY')
for r, v in res.items(): print(f'  {r:22s} {v:6.2f} px')
def cmp(wrong, own):
    if wrong in res and own in res:
        print(f'  wrong-model control {wrong}: {res[wrong]:.2f} px against own {own}: {res[own]:.2f} px '
              f'(difference {res[wrong] - res[own]:+.2f} px; wrong {"at or above" if res[wrong] >= 1.5 else "UNDER"} 1.5 px)')
cmp('12-VIII:RDhex', '12-VIII:12-VIII:x'); cmp('12-VIII:RDhex', '12-VIII:12-VIII:z'); cmp('12-IV:12-VIII:x', '12-IV:RDhex')
if '12-I:12-I' in res:
    print(f'  positive control 12-I:12-I: {res["12-I:12-I"]:.2f} px (earlier fixed-pose fitter, fit 5: 1.92 px; '
          f'{"under" if res["12-I:12-I"] < 1.5 else "at or above"} 1.5 px)')
print('PARTIAL deadline reached' if partial else 'COMPLETE all rows run', flush=True)
