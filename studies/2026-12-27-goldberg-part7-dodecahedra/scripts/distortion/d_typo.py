"""Part VII distortion check (31 Dec 2026), step 5: page-to-page x/y scale from the typeset body text (same type, same measure on every
page of the paper). Per page: full justified lines (width > 1200 px) found by the row profile; per line the left / right ink ends;
per glyph (connected component) its height. X index = median full-line width (the measure); Y indices = the modes of the glyph
heights for x-height letters and for ascender letters (sub-pixel by the mean of heights within +-1 px of the mode), and the line pitch.
If the copy had a different x/y scale on one page, its Y index / X index would differ from the other pages'. Rotated page 10 skipped."""
import sys, numpy as np
from PIL import Image
from scipy.ndimage import label, find_objects
def mode_mean(h, lo, hi):
    h = h[(h >= lo) & (h <= hi)]
    if len(h) < 20: return np.nan, 0
    v, c = np.unique(h, return_counts=True); m = v[np.argmax(c)]; s = h[np.abs(h - m) <= 1]; return s.mean(), len(s)
for pg in sys.argv[1:]:
    P = np.array(Image.open(pg).convert('L')) < 128
    if P.shape[0] < P.shape[1]: print(pg, 'landscape: skipped'); continue
    prof = P.sum(1) > 0; ll, n = label(prof); lines = []
    for k in range(1, n + 1):
        r = np.nonzero(ll == k)[0]
        if not (20 <= len(r) <= 60): continue
        cols = np.nonzero(P[r.min():r.max() + 1].any(0))[0]
        if cols.max() - cols.min() > 1200: lines.append((r.min(), r.max() + 1, cols.min(), cols.max()))
    if len(lines) < 3: print(pg, f'{len(lines)} full lines: skipped'); continue
    H = []; bases = []
    for a, b, c0, c1 in lines:
        S = P[a - 1:b + 1]; g, m = label(S, structure=np.ones((3, 3))); bot = []
        for sl in find_objects(g):
            H.append(sl[0].stop - sl[0].start); bot.append(sl[0].stop)
        bases.append(a - 1 + np.median(bot))
    H = np.array(H); W = np.array([l[3] - l[2] for l in lines]); left = np.median([l[2] for l in lines]); right = np.median([l[3] for l in lines])
    xh, nx = mode_mean(H, 15, 24); asc, na = mode_mean(H, 26, 36); bs = np.sort(bases); d = np.diff(bs); pitch = np.median(d[d < 70])
    print(f"{pg}: {len(lines)} full lines; measure (median width) {np.median(W):.0f} px (left {left:.0f}, right {right:.0f}); x-height {xh:.2f} px ({nx} glyphs), "
          f"ascender {asc:.2f} px ({na}); pitch {pitch:.2f} px | asc/measure x1000 {asc / np.median(W) * 1000:.3f}, xh/measure x1000 {xh / np.median(W) * 1000:.3f}", flush=True)
