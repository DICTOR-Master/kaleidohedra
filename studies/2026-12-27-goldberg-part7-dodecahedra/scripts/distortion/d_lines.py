"""Part VII distortion check (31 Dec 2026), step 1: straight ruled lines on the scanned figure pages (300 dpi native scan).
Finds long near-horizontal and near-vertical ink lines (frame rules, projection lines, upright drawn edges), fits each by
column/row centroids (robust), prints slope (px per px), length, place and the quadratic sagitta. No solid is fitted.
Sign: horizontal slope h = dy/dx (y down; h > 0 = right end lower = image turned clockwise). Vertical slope v = dx/dy (v > 0 =
lower end to the right). Rigid turn by t (clockwise): h = t, v = -t. Shear x' = x + k y: h = 0, v = k. So k = v + h."""
import sys, json, numpy as np
from PIL import Image
from scipy.ndimage import binary_opening, binary_dilation, label, find_objects
L = int(sys.argv[2]) if len(sys.argv) > 2 else 150
def fitline(xs, ys):            # robust: y = a + b x, then quadratic; xs is the running coordinate
    m = np.ones(len(xs), bool)
    for _ in range(4):
        A = np.c_[np.ones(m.sum()), xs[m]]; c, *_ = np.linalg.lstsq(A, ys[m], rcond=None)
        r = ys - (c[0] + c[1] * xs); s = max(1.4826 * np.median(np.abs(r[m])), 0.25); m = np.abs(r) < 3 * s
    A = np.c_[np.ones(m.sum()), xs[m]]; c, res, *_ = np.linalg.lstsq(A, ys[m], rcond=None)
    r = ys[m] - A @ c; n = m.sum(); sig = np.sqrt((r ** 2).sum() / max(n - 2, 1))
    xm = xs[m]; se = sig / np.sqrt(((xm - xm.mean()) ** 2).sum())
    q = np.polyfit(xm - xm.mean(), ys[m], 2); half = (xm.max() - xm.min()) / 2; sag = q[0] * half ** 2   # sagitta at mid, px
    return c[1], se, sig, n, sag
def lines(ink, horiz):
    I = ink if horiz else ink.T
    core = binary_opening(binary_dilation(I, structure=np.ones((5, 1))), structure=np.ones((1, L)))
    lab, n = label(core, structure=np.ones((3, 3))); out = []
    for k, sl in enumerate(find_objects(lab), 1):
        ys_, xs_ = sl
        if xs_.stop - xs_.start < L: continue
        comp = lab[sl] == k; band = binary_dilation(comp, structure=np.ones((5, 1))) & I[sl]
        cx, cy = [], []
        for j in range(band.shape[1]):
            r = np.nonzero(band[:, j])[0]
            if 0 < len(r) <= 8: cx.append(j + xs_.start); cy.append(r.mean() + ys_.start)
        if len(cx) < L * 0.6: continue
        b, se, sig, nn, sag = fitline(np.array(cx, float), np.array(cy, float))
        out.append(dict(slope=float(b), se=float(se), rms=float(sig), n=int(nn), x0=int(xs_.start), x1=int(xs_.stop), y=float(np.mean(cy)), sag=float(sag)))
    return out
pg = sys.argv[1]; ink = np.array(Image.open(pg).convert('L')) < 128
res = {'H': lines(ink, True), 'V': lines(ink, False)}
for kind in ('H', 'V'):
    for d in sorted(res[kind], key=lambda d: -(d['x1'] - d['x0'])):
        a, b = (d['x0'], d['x1'])
        where = f"x {a}-{b}, y {d['y']:.0f}" if kind == 'H' else f"y {a}-{b}, x {d['y']:.0f}"
        print(f"{pg} {kind} len {b - a:5d}  {where:28s} slope {d['slope'] * 1e3:+7.3f} mrad (se {d['se'] * 1e3:.3f}) rms {d['rms']:.2f} px  sagitta {d['sag']:+.2f} px", flush=True)
json.dump(res, open(pg.replace('.png', '_lines.json'), 'w'))
