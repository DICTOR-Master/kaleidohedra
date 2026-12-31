"""Part VII distortion check (31 Dec 2026), step 4: the projection (connector) lines of every panel, i.e. exactly the ink that
p7_remaining.py removes before scoring (p7_strip on Figs. 6, 7, 11; the hand-read ERASE segments on Figs. 8, 9). Goldberg draws them
with a straightedge, horizontal (front to side) and vertical (top to front), independent of the solid. Each straight piece is fitted
as in d_lines.py (column / row centroids, robust line); slopes in page px (Fig. 8/9 panels are at 300 dpi after pooling: slopes
are scale-free). Also the frame rules of Figs. 6, 7 (d_lines.py) are listed by the caller. Use: d_proj.py [PANEL ...]."""
import sys, json, numpy as np
ARGS = sys.argv[1:]; sys.argv = [sys.argv[0]]
SRC = open('p7_rescore_old6.py').read(); exec(SRC[:SRC.index('rows = ROWS')])
PANELS['12-V'] = ('pg-07.png', tuple(int(v * 2.083) for v in (148, 262, 362, 447)))
from scipy.ndimage import binary_opening, binary_dilation, label, find_objects
dl = open('d_lines.py').read(); exec(dl[dl.index('def fitline'):dl.index('def lines')])
def pieces(M, horiz, Lmin=40):
    I = M if horiz else M.T
    core = binary_opening(binary_dilation(I, structure=np.ones((3, 1))), structure=np.ones((1, Lmin)))
    lab, n = label(core, structure=np.ones((3, 3))); out = []
    for k, sl in enumerate(find_objects(lab), 1):
        ys_, xs_ = sl
        if xs_.stop - xs_.start < Lmin: continue
        comp = lab == k; band = binary_dilation(comp, structure=np.ones((5, 1))) & I; cx, cy = [], []
        for j in range(xs_.start, xs_.stop):
            r = np.nonzero(band[:, j])[0]
            if 0 < len(r) <= 8: cx.append(j); cy.append(r.mean())
        if len(cx) < Lmin * 0.6: continue
        b, se, sig, nn, sag = fitline(np.array(cx, float), np.array(cy, float))
        out.append(dict(slope=float(b), se=float(se), rms=float(sig), len=int(xs_.stop - xs_.start), at=float(np.mean(cy))))
    return out
ALL = ['12-I', '12-II', '12-II-0', '12-III', '12-III-0', '12-IV', '12-V', '12-V-0', '12-VI', '12-VI-0', '12-VII', '12-VII-0', '12-VIII', '12-IX', '12-X']
res = {}
for name in (ARGS or ALL):
    D, D0 = panel(name); R = D0 & ~D; res[name] = {'page': PANELS[name][0], 'H': pieces(R, True), 'V': pieces(R, False)}
    for kind in ('H', 'V'):
        for d in res[name][kind]:
            print(f"{name:8s} {PANELS[name][0]} {kind} len {d['len']:4d} at {d['at']:6.1f}  slope {d['slope'] * 1e3:+7.2f} mrad (se {d['se'] * 1e3:.2f}, rms {d['rms']:.2f} px)", flush=True)
json.dump(res, open('proj.json', 'w'))
