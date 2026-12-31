"""Part VII distortion check (31 Dec 2026), step 3: the rules of the three-view layout, which hold for ANY solid drawn in plain three
views (top = plan, front = elevation seen along the plan's vertical, side = that elevation turned 90 deg):
  top width = front width, left and right ends aligned vertically   (x of top vs front: shift = (k - t) * dy for shear k, turn t)
  front height = side height, top and bottom ends aligned            (y of front vs side: shift = t * dx)
  top height (depth, measured vertically) = side width (the same depth, measured horizontally): ratio side.w / top.h = x/y scale.
Panels cut, stripped and boxed exactly as p7_remaining.py / p7_rescore_old6.py (definitions exec'd unchanged). Extents = ink of the
stripped panel inside each view box (+3 px). No solid is fitted. Use: d_ortho.py [PANEL ...]."""
import sys, json, numpy as np
ARGS = sys.argv[1:]; sys.argv = [sys.argv[0]]
SRC = open('p7_rescore_old6.py').read(); exec(SRC[:SRC.index('rows = ROWS')])
PANELS['12-V'] = ('pg-07.png', tuple(int(v * 2.083) for v in (148, 262, 362, 447)))
ALL = ['12-I', '12-II', '12-II-0', '12-III', '12-III-0', '12-IV', '12-V', '12-V-0', '12-VI', '12-VI-0', '12-VII', '12-VII-0', '12-VIII', '12-IX', '12-X']
out = {}
for name in (ARGS or ALL):
    rows = []; D, D0 = panel(name); vb = VBH[name] if name in VBH else view_boxes(D); ext = []
    for b in vb:
        m = np.zeros_like(D); m[max(b[1] - 3, 0):b[3] + 4, max(b[0] - 3, 0):b[2] + 4] = True; ys, xs = np.nonzero(D & m)
        ext.append((xs.min(), ys.min(), xs.max(), ys.max()))
    T, F, S = [np.array(e, float) for e in ext]
    tw, th = T[2] - T[0], T[3] - T[1]; fw, fh = F[2] - F[0], F[3] - F[1]; sw, sh = S[2] - S[0], S[3] - S[1]
    dy_tf = (F[1] + F[3]) / 2 - (T[1] + T[3]) / 2; dx_fs = (S[0] + S[2]) / 2 - (F[0] + F[2]) / 2
    r = dict(top=T.tolist(), front=F.tolist(), side=S.tolist(), tw=tw, fw=fw, fh=fh, sh=sh, th=th, sw=sw,
             dL=F[0] - T[0], dR=F[2] - T[2], dT=S[1] - F[1], dB=S[3] - F[3], dy_tf=dy_tf, dx_fs=dx_fs, off=PANELS[name][1][:2], page=PANELS[name][0])
    out[name] = r
    print(f"{name:8s} {r['page']}: top {tw:.0f} x {th:.0f}, front {fw:.0f} x {fh:.0f}, side {sw:.0f} x {sh:.0f} | top-front x: left {r['dL']:+.0f}, right {r['dR']:+.0f} "
          f"(views {dy_tf:.0f} px apart) | front-side y: top {r['dT']:+.0f}, bottom {r['dB']:+.0f} ({dx_fs:.0f} px apart) | widths f/t {fw / tw:.4f}, heights s/f {sh / fh:.4f}, depth side.w/top.h {sw / th:.4f}", flush=True)
json.dump(out, open('ortho.json', 'w'), default=float)
