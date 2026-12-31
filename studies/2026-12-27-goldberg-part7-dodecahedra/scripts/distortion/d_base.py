"""Part VII distortion check (31 Dec 2026), step 2b: typeset baselines by glyph bottoms (each glyph's lowest ink row against its
centre x; descenders and punctuation rejected by an iterated robust line fit), and justified margins (first / last ink x per full
line; indented first lines and short last lines left out). Independent of the drawings. Boxes as d_text.py."""
import sys, json, numpy as np
from PIL import Image
from scipy.ndimage import label, find_objects
exec(open('d_text.py').read().split('def sharp')[0].split('from scipy.ndimage import label')[1])   # BOX only
def rfit(x, y, thr=1.5):
    m = np.ones(len(x), bool)
    for _ in range(8):
        c = np.polyfit(x[m], y[m], 1); r = y - np.polyval(c, x); s = max(1.4826 * np.median(np.abs(r[m])), 0.35); m2 = np.abs(r) < thr * 2 * s
        if (m2 == m).all(): break
        m = m2
    c, cov = np.polyfit(x[m], y[m], 1, cov=True); r = y[m] - np.polyval(c, x[m])
    return c[0], np.sqrt(cov[0, 0]), m, r.std()
pg = sys.argv[1]; page = np.array(Image.open(pg).convert('L')) < 128; rec = []
from scipy.ndimage import label as lab_
for name, y0, y1, x0, x1 in BOX[pg]:
    B = page[y0:y1, x0:x1]; prof = B.sum(1) > 0; ll, n = lab_(prof); L = [(np.nonzero(ll == k)[0].min(), np.nonzero(ll == k)[0].max() + 1) for k in range(1, n + 1)]
    L = [(a, b) for a, b in L if b - a >= 12]; LL = []
    for a, b in L:
        S = B[max(a - 1, 0):b + 1]; g, m = label(S, structure=np.ones((3, 3))); bx, by = [], []
        for sl in find_objects(g):
            h = sl[0].stop - sl[0].start; w = sl[1].stop - sl[1].start
            if h < 8 or w < 3: continue                       # dots, commas, hyphens out
            bx.append((sl[1].start + sl[1].stop) / 2); by.append(sl[0].stop - 0.5)
        if len(bx) < 8: continue
        bx = np.array(bx) + x0; by = np.array(by) + y0 + max(a - 1, 0)
        k, se, used, sd = rfit(bx, by)
        rec.append(dict(page=pg, block=name, y=float(by[used].mean()), span=float(np.ptp(bx[used])), h=float(k), se=float(se), n=int(used.sum())))
        print(f"{pg} {name:7s} baseline y {by[used].mean():6.1f}  span {np.ptp(bx[used]):5.0f} px  h {k * 1e3:+6.2f} mrad (se {se * 1e3:.2f}; {used.sum()} of {len(bx)} glyphs, sd {sd:.2f} px)", flush=True)
        ys, xs = np.nonzero(S); LL.append((by[used].mean(), x0 + xs.min(), x0 + xs.max()))
    if name == 'body':
        LL = np.array(LL); full = LL[:, 2] > np.median(LL[:, 2]) - 30; left = full & (LL[:, 1] < np.median(LL[:, 1]) + 5)
        for side, sel, col in (('left', left, 1), ('right', full, 2)):
            k, se, used, sd = rfit(LL[sel, 0], LL[sel, col])
            print(f"{pg} body {side} margin: dx/dy {k * 1e3:+.2f} mrad (se {se * 1e3:.2f}), {used.sum()} lines over {np.ptp(LL[sel, 0]):.0f} px; x = {', '.join(f'{v:.0f}' for v in LL[sel, col])}", flush=True)
            rec.append(dict(page=pg, block='margin_' + side, v=float(k), se=float(se), n=int(used.sum())))
w = [(r['h'], r['se']) for r in rec if 'h' in r and r['span'] > 400]
if w:
    h = np.array(w); wt = 1 / np.maximum(h[:, 1], 2e-4) ** 2; m = (h[:, 0] * wt).sum() / wt.sum(); sc = h[:, 0].std(ddof=1) / np.sqrt(len(h)) if len(h) > 1 else h[0, 1]
    print(f"{pg} TEXT TURN: weighted mean baseline h {m * 1e3:+.2f} mrad = {np.degrees(m):+.3f} deg; line scatter sd {h[:, 0].std(ddof=1) * 1e3 if len(h) > 1 else 0:.2f} mrad, se of mean {max(sc, 1 / np.sqrt(wt.sum())) * 1e3:.2f} mrad ({len(h)} lines)", flush=True)
json.dump(rec, open(pg.replace('.png', '_base.json'), 'w'))
