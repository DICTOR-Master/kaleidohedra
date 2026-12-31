"""Part VII distortion check (31 Dec 2026), step 6 PILOT: rescore existing best poses with ONE fixed affine map per page, measured from
the typeset text of that page (d_base.py baselines: turn t; d_centre.py centring axis: v, shear k = v + t), never fitted to a score.
The drawing is taken as A . (true drawing) about the panel centre, x' = a x + (k - t) y, y' = t x + y; the map is applied to the MODEL
raster (every model line, parent outlines included, goes through ImageDraw.line), so the drawing is not resampled. Own model and control
get the same map. Per row: score at the stored pose without map (must equal the stored score), with map; then one Powell pass (as
p7_remaining.py, same tolerances) from the stored pose, both without and with the map, so both sides get the same extra refinement.
Use: d_pilot.py PANEL:MODEL MAPSET [RESFILE] (MAPSET T = text map, B = text map + aspect from the drawings' depth test)."""
import sys, json, time, numpy as np
ROW, MS = sys.argv[1], sys.argv[2]; RESF = sys.argv[3] if len(sys.argv) > 3 and not sys.argv[3].startswith('--') else None; sys.argv = [sys.argv[0]]
SRC = open('p7_rescore_old6.py').read(); exec(SRC[:SRC.index('rows = ROWS')])
from PIL import ImageDraw
MAPS = {'pg-06.png': dict(t=-4.48e-3, k=+3.33e-3, a=1.023), 'pg-07.png': dict(t=-0.06e-3, k=-0.55e-3, a=0.983),
        'p8-08.png': dict(t=+0.64e-3, k=+1.64e-3, a=1.0), 'pg-09.png': dict(t=+0.19e-3, k=+3.72e-3, a=1.0)}
MAP = None; _line = ImageDraw.ImageDraw.line
def line(self, xy, *a, **kw):
    if MAP is not None:
        W, H = self.im.size; c = np.array([W / 2, H / 2]); xy = [tuple(c + MAP @ (np.array(p, float) - c)) for p in xy]
    return _line(self, xy, *a, **kw)
ImageDraw.ImageDraw.line = line
pname, mname = ROW.split(':'); page = PANELS[pname][0]; m = MAPS[page]; a = m['a'] if MS == 'B' else 1.0
A = np.array([[a, m['k'] - m['t']], [m['t'], 1.0]])
if MS == 'N': A = np.array([[1.0, -(m['k'] - m['t'])], [-m['t'], 1.0]])   # DIAGNOSTIC: the text map with both signs reversed (sign-convention check; never adopted)
d = json.load(open(RESF or f'res_{pname}_{mname}.json')); D, D0 = panel(pname); pan = PanelP(D, hidden=False)
pfn = PARENT.get(mname) if pname in PVIEWS else None; pan.pviews = PVIEWS.get(pname, ()) if pfn else ()
mk, ps, pb = FAM[mname]; n = len(pb); y0 = np.r_[d['shape'], d['pose']]
def f(y):
    if time.time() - T0 > float(__import__('os').environ.get('DL', 100)): raise TimeoutError
    if any(not (lo < v < hi) for v, (lo, hi) in zip(y[:n], pb)): return 1e3
    try: P = mk(tuple(y[:n]))
    except Exception: return 1e3
    pan.Q = pfn(y[:n]) if pfn else None; return pan.score(P, y[n:])
T0 = time.time(); out = {}
for tag, M in (('none', None), (MS, A)):
    MAP = M; s0 = f(y0); out[tag] = s0
print(f"PILOT {ROW} [{page}] map {MS}: t {m['t'] * 1e3:+.2f} mrad, k {m['k'] * 1e3:+.2f} mrad, a {a:.3f} | stored {d['score']:.3f} | at stored pose: no map {out['none']:.3f}, map {out[MS]:.3f} px", flush=True)
if len(sys.argv) >= 1 and '--refine' in open('/proc/self/cmdline').read():
    from scipy.optimize import minimize
    for tag, M in (('none', None), (MS, A)):
        if __import__('os').environ.get('ONLY', tag) != tag: continue
        MAP = M; T0 = time.time(); best = [f(y0), y0]
        def g(y):
            v = f(y)
            if v < best[0]: best[0] = v; best[1] = y
            return v
        try: o = minimize(g, y0, method='Powell', options=dict(maxiter=6000, xtol=1e-3, ftol=1e-4)); st = 'done'
        except TimeoutError: st = 'deadline'
        print(f"REFINE {ROW} map {tag}: {best[0]:.3f} px ({st}, {time.time() - T0:.0f} s)", flush=True)
