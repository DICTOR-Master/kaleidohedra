"""Part VII distortion check (31 Dec 2026), step 2c: the page's vertical direction from typeset CENTRING. The running-head title,
the centred figure captions and the justified body lines are all set on one axis (the centre of the measure); their x-centres against
y give that axis' direction v = dx/dy (turn t: v = -t; shear k: v = k). The page number of the running head is left out (largest
gap in the header). Boxes as d_text.py."""
import sys, json, numpy as np
from PIL import Image
from scipy.ndimage import label as lab_
exec(open('d_text.py').read().split('def sharp')[0].split('from scipy.ndimage import label')[1])   # BOX only
pg = sys.argv[1]; page = np.array(Image.open(pg).convert('L')) < 128; pts = []
for name, y0, y1, x0, x1 in BOX[pg]:
    B = page[y0:y1, x0:x1]; prof = B.sum(1) > 0; ll, n = lab_(prof)
    for k in range(1, n + 1):
        r = np.nonzero(ll == k)[0]
        if len(r) < 12: continue
        cols = np.nonzero(B[r.min():r.max() + 1].any(0))[0] + x0
        if name == 'header':     # drop the page number: split at the largest gap, keep the wider part
            g = np.diff(cols); i = int(np.argmax(g)); parts = [cols[:i + 1], cols[i + 1:]]; cols = max(parts, key=lambda c: c.max() - c.min())
        a, b = cols.min(), cols.max(); pts.append((name, y0 + (r.min() + r.max()) / 2, a, b, (a + b) / 2, b - a))
W = np.median([p[5] for p in pts if p[0] == 'body']) if any(p[0] == 'body' for p in pts) else None
use = [p for p in pts if p[0] != 'body' or p[5] > W - 30]
for p in pts: print(f"{pg} {p[0]:7s} y {p[1]:6.0f}  x {p[2]:5d}-{p[3]:5d}  centre {p[4]:7.1f}  width {p[5]:5d}{'' if p in use else '  (short line: not used)'}", flush=True)
y = np.array([p[1] for p in use]); c = np.array([p[4] for p in use])
if len(use) >= 2:
    if len(use) > 2: q, cov = np.polyfit(y, c, 1, cov=True); se = np.sqrt(cov[0, 0])
    else: q = np.polyfit(y, c, 1); se = float('nan')
    print(f"{pg} CENTRE AXIS: v = dx/dy {q[0] * 1e3:+.2f} mrad (se {se * 1e3:.2f}) from {len(use)} lines over {np.ptp(y):.0f} px; residuals {np.round(c - np.polyval(q, y), 1).tolist()}", flush=True)
