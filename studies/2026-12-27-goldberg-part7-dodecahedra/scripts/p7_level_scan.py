"""Part VII (31 Dec 2026, DICTO "our view needs to rotate more"): score of the level third view (tilt 0, heights = front view) of
12-VI against the turn psi, with the horizontal offset ox (and, in skew, the horizontal scale k) refitted at each psi. Shows whether
a larger turn is a separate minimum that the fit missed. Use: p7_level_scan.py PANEL:MODEL level|skew PSI0 PSI1 STEP [render psi ...]."""
import sys, os, numpy as np
row, mode, a, b_, st = sys.argv[1], sys.argv[2], *map(float, sys.argv[3:6]); REND = [float(v) for v in sys.argv[7:]] if len(sys.argv) > 6 and sys.argv[6] == 'render' else []
sys.argv = [sys.argv[0], 'level']
SRCL = open('p7_pictorial_level.py').read(); exec(SRCL[:SRCL.index('for row in MYROWS:')])
pname, mname = row.split(':'); r = json.load(open(f'res_{pname}_{mname}ns.json')); D, D0 = panel(pname); dt = edt(~D); vb = view_boxes(D)
P = FAM[mname][0](tuple(r['shape'])); x = np.array(r['pose']); bx = vb[2]; cx = (bx[0] + bx[2]) / 2
def sc(psi, k, ox):
    if not (0.3 < k < 3): return 1e3
    Rr = raster_lv(D, P, x, psi, k, ox); return 1e3 if Rr.sum() < 30 else 0.5 * (dt[Rr].mean() + edt(~Rr)[D].mean())
def c_ox(psi, k):
    R, F = frames(x); T = third_frame(F, psi, 0.0); pr = k * x[5] * P @ T[0]; return cx - (pr.max() + pr.min()) / 2
def fit(psi):
    if mode == 'level':
        o = minimize(lambda v: sc(psi, 1.0, v[0]), [c_ox(psi, 1.0)], method='Powell', options=dict(xtol=1e-2, ftol=1e-3)); return o.fun, 1.0, o.x[0]
    o = minimize(lambda v: sc(psi, v[0], v[1]), [1.0, c_ox(psi, 1.0)], method='Powell', options=dict(xtol=1e-2, ftol=1e-3)); return o.fun, o.x[0], o.x[1]
for d in (REND or np.arange(a, b_ + 1e-9, st)):
    f, k, ox = fit(np.radians(d)); print(f'PSI {d:7.1f} deg: {f:.3f} px  k {k:.3f}  ox {ox:.1f}', flush=True)
    if REND:
        Rr = raster_lv(D, P, x, np.radians(d), k, ox); im = np.full(D.shape + (3,), 255, np.uint8); im[D0 & ~D] = [205, 205, 235]; im[D] = [150, 150, 150]; im[Rr] = [220, 40, 40]
        Image.fromarray(im[240:, 220:]).resize(((D.shape[1] - 220) * 2, (D.shape[0] - 240) * 2), Image.NEAREST).save(f'scan_{pname}_{mname}_{mode}_{d:+.0f}.png')
