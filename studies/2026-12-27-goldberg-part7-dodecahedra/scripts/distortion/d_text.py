"""Part VII distortion check (31 Dec 2026), step 2: typeset text on the scanned figure pages (independent of the drawings).
Per text line: baseline direction h (dy/dx, profile-sharpness method on the line's ink, rows) and stem direction v (dx/dy, the
same method on columns over the line: upright Roman stems); per page, the left and right margins of justified body text (x of the
first / last ink per line against y, robust line). Sign convention as d_lines.py: turn t gives h = t, v = -t; shear k = v + h."""
import sys, json, numpy as np
from PIL import Image
from scipy.ndimage import label
BOX = {'pg-06.png': [('header', 270, 345, 200, 1700), ('caption', 2450, 2525, 300, 1550)],
       'pg-07.png': [('header', 270, 350, 300, 1700), ('caption', 2315, 2390, 300, 1550)],
       'pg-08.png': [('header', 270, 345, 200, 1700), ('cap8', 930, 990, 200, 1700), ('cap9', 2195, 2255, 200, 1700), ('body', 2262, 2665, 200, 1720)],
       'pg-09.png': [('header', 270, 350, 300, 1700), ('cap10', 1200, 1255, 200, 1700), ('body', 1352, 1740, 200, 1720), ('cap11', 2615, 2675, 200, 1700)]}
def sharp(c, w, a, bins):      # sum of squares of the histogram of c - a*w
    h, _ = np.histogram(c - a * w, bins=bins); return (h.astype(float) ** 2).sum()
def best_angle(c, w, rng=0.03, step=2e-4):
    lo, hi = c.min() - rng * np.abs(w).max() - 2, c.max() + rng * np.abs(w).max() + 2; bins = np.arange(lo, hi + 1, 1.0)
    A = np.arange(-rng, rng + step / 2, step); S = np.array([sharp(c, w, a, bins) for a in A]); i = int(np.argmax(S))
    if 0 < i < len(A) - 1:     # parabolic peak
        y0, y1, y2 = S[i - 1], S[i], S[i + 1]; d = 0.5 * (y0 - y2) / (y0 - 2 * y1 + y2) if (y0 - 2 * y1 + y2) != 0 else 0; return A[i] + d * step
    return A[i]
def textlines(ink):            # split a box into text lines by the row profile
    prof = ink.sum(1) > 0; lab, n = label(prof); out = []
    for k in range(1, n + 1):
        r = np.nonzero(lab == k)[0]
        if len(r) >= 12: out.append((r.min(), r.max() + 1))
    return out
def robust(y, x):
    m = np.ones(len(y), bool)
    for _ in range(5):
        c = np.polyfit(y[m], x[m], 1); r = x - np.polyval(c, y); s = max(1.4826 * np.median(np.abs(r[m])), 0.5); m = np.abs(r) < 2.5 * s
    c, cov = np.polyfit(y[m], x[m], 1, cov=True) if m.sum() > 3 else (np.polyfit(y[m], x[m], 1), np.zeros((2, 2)))
    return c[0], np.sqrt(cov[0, 0]), m
pg = sys.argv[1]; page = np.array(Image.open(pg).convert('L')) < 128; rec = []
for name, y0, y1, x0, x1 in BOX[pg]:
    B = page[y0:y1, x0:x1]; L = textlines(B); lefts = []; rights = []
    for a, b in L:
        S = B[a:b]; ys, xs = np.nonzero(S)
        if len(xs) < 200: continue
        h = best_angle(ys.astype(float), xs.astype(float) - xs.mean())                       # baseline / x-height rows
        v = best_angle(xs.astype(float), ys.astype(float) - ys.mean(), rng=0.12, step=5e-4)  # stems (dx/dy)
        hl = best_angle(ys[xs < np.median(xs)].astype(float), xs[xs < np.median(xs)] - xs.mean()); hr = best_angle(ys[xs >= np.median(xs)].astype(float), xs[xs >= np.median(xs)] - xs.mean())
        rec.append(dict(page=pg, block=name, y=float(y0 + (a + b) / 2), width=int(np.ptp(xs)), h=float(h), v=float(v), hl=float(hl), hr=float(hr)))
        print(f"{pg} {name:7s} line y {y0 + (a + b) / 2:6.0f} width {np.ptp(xs):5d}  baseline h {h * 1e3:+7.3f} mrad (halves {hl * 1e3:+.2f}, {hr * 1e3:+.2f})  stems v {v * 1e3:+7.2f} mrad", flush=True)
        lefts.append((y0 + (a + b) / 2, x0 + xs.min())); rights.append((y0 + (a + b) / 2, x0 + xs.max()))
    if name == 'body' and len(lefts) > 4:
        for side, P in (('left', lefts), ('right', rights)):
            P = np.array(P, float); k, se, m = robust(P[:, 0], P[:, 1])
            print(f"{pg} body {side} margin: slope dx/dy {k * 1e3:+.3f} mrad (se {se * 1e3:.3f}), {m.sum()} of {len(P)} lines used; x = {', '.join(f'{v:.0f}' for v in P[:, 1])}", flush=True)
            rec.append(dict(page=pg, block='margin_' + side, slope=float(k), se=float(se), used=int(m.sum())))
json.dump(rec, open(pg.replace('.png', '_text.json'), 'w'))
