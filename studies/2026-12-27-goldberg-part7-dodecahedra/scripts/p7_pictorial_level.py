"""Part VII (31 Dec 2026, DICTO): "the top and bottom point of goldbergs two projections match, our red ones do not ... the camera
angle he has chosen is not precisely matched by our view ... perhaps his view is also skewed". In Fig. 7 the third view of 12-VI
spans the same rows as the front view (top and bottom on the same lines). That holds exactly when the third view looks HORIZONTALLY
(no tilt) at the same vertical scale, i.e. it is an elevation from another horizontal direction. The p7_pictorial.py fit left tilt,
scale and height offset free (eta 0.146 rad, s3 / s 0.93), so its top and bottom miss his.
Fits here (shape and plan / front pose LOCKED from the ns result, as in p7_pictorial.py; own model and control alike):
  level  third view = horizontal elevation: free turn psi about the vertical and horizontal offset ox; tilt 0, vertical scale and
         height offset = the front view's (2 parameters).
  shear  skew plus a vertical shear c: image y = vertical + c * depth (the depth of the third view; cabinet-type receding slope),
         heights of points at depth 0 kept (4 parameters: psi, k, c, ox). DICTO 31 Dec: "yes to try both".
  skew   level, plus DICTO's skew: a horizontal oblique (picture plane vertical, projection direction horizontal but not normal to
         it), which for parallel projection is the level view with its own horizontal scale k (3 parameters: psi, k, ox).
Score: the same score3 (mean symmetric chamfer, all three views). Verdict rule as p7_pictorial.py. Starts: psi on 48 steps, k 1.
Use: p7_pictorial_level.py level|skew PANEL:MODEL [...]. With Claude (Anthropic)."""
import sys, os, json, time, numpy as np
MODE = sys.argv[1]; MYROWS = sys.argv[2:]; sys.argv = [sys.argv[0]]; sys.path.insert(0, os.getcwd())
SRC6 = open('p7_rescore_old6.py').read(); exec(SRC6[:SRC6.index('rows = ROWS\n')])
OBL = False
SRCP = open('p7_pictorial.py').read(); exec(SRCP[SRCP.index('def frames(x):'):SRCP.index("if MODE == 'check':")])
from PIL import Image, ImageDraw
from scipy.optimize import minimize
def raster_lv(D, P, x, psi, k, ox, c=0.0):
    R, F = frames(x); T = third_frame(F, psi, 0.0); T = np.array([k * T[0], T[1] + c * T[2], T[2]]); FL = facelist(P)
    im = Image.new('L', (D.shape[1], D.shape[0]), 0); dr = ImageDraw.Draw(im)
    draw(dr, P, FL, R, x[5], np.array([x[6], x[7]]), False, 2)
    draw(dr, P, FL, F, x[5], np.array([x[6], x[8]]), False, 2)
    draw(dr, P, FL, T, x[5], np.array([ox, x[8]]), False, 2)
    return np.array(im) > 0
for row in MYROWS:
    pname, mname = row.split(':'); r = json.load(open(f'res_{pname}_{mname}ns.json')); D, D0 = panel(pname); dt = edt(~D); vb = view_boxes(D)
    mk = FAM[mname][0]; P = mk(tuple(r['shape'])); x = np.array(r['pose']); b = vb[2]; cx = (b[0] + b[2]) / 2
    def sc(psi, k, ox, c=0.0):
        if not (0.3 < k < 3) or abs(c) > 1.5: return 1e3
        Rr = raster_lv(D, P, x, psi, k, ox, c)
        return 1e3 if Rr.sum() < 30 else 0.5 * (dt[Rr].mean() + edt(~Rr)[D].mean())
    def centre_ox(psi, k):                      # offset putting the third view's horizontal middle on the drawn box middle
        R, F = frames(x); T = third_frame(F, psi, 0.0); pr = k * x[5] * P @ T[0]; return cx - (pr.max() + pr.min()) / 2
    starts = sorted((sc(p, 1.0, centre_ox(p, 1.0)), p) for p in np.linspace(-np.pi, np.pi, 48, endpoint=False))[:4]
    best = None
    for _, p in starts:
        if MODE == 'level':
            o = minimize(lambda v: sc(v[0], 1.0, v[1]), [p, centre_ox(p, 1.0)], method='Powell', options=dict(xtol=1e-3, ftol=1e-4))
            res = (o.fun, o.x[0], 1.0, o.x[1], 0.0)
        elif MODE == 'skew':
            o = minimize(lambda v: sc(v[0], v[1], v[2]), [p, 1.0, centre_ox(p, 1.0)], method='Powell', options=dict(xtol=1e-3, ftol=1e-4))
            res = (o.fun, o.x[0], o.x[1], o.x[2], 0.0)
        else:
            o = minimize(lambda v: sc(v[0], v[1], v[2], v[3]), [p, 1.0, centre_ox(p, 1.0), 0.0], method='Powell', options=dict(xtol=1e-3, ftol=1e-4))
            res = (o.fun, o.x[0], o.x[1], o.x[2], o.x[3])
        if best is None or res[0] < best[0]: best = res
    fun, psi, k, ox, c = best
    print(f'RESULT {row} {MODE}: {fun:.3f} px all three views; psi {np.degrees(psi):.1f} deg, horizontal scale k {k:.3f}, vertical shear c {c:.3f}, ox {ox:.1f} (tilt 0, heights = front view)', flush=True)
    Rr = raster_lv(D, P, x, psi, k, ox, c); im = np.full(D.shape + (3,), 255, np.uint8); im[D0 & ~D] = [205, 205, 235]; im[D] = [150, 150, 150]; im[Rr] = [220, 40, 40]
    Image.fromarray(im).resize((D.shape[1] * 2, D.shape[0] * 2), Image.NEAREST).save(f'lvl_{pname}_{mname}_{MODE}.png')
    json.dump({'row': row, 'mode': MODE, 'score': float(fun), 'shape': r['shape'], 'pose': [float(v) for v in x], 'psi': float(psi), 'k': float(k), 'c': float(c), 'ox': float(ox)}, open(f'lvl_{pname}_{mname}_{MODE}.json', 'w'))
