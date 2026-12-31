"""Part VII (31 Dec 2026): Figure 14 (12-VI, Goldberg's Fig. 7 with the double bee-cell) redrawn at fine resolution from the SAVED
pict fit (resp_12-VI_vi.json, p7_pictorial.py, 1.88 px). Nothing is refitted and no fitted number is changed.
The old figure was the scoring raster itself (300 dpi, PIL lines width 2, NEAREST x2). Here the model's edges are taken as FLOAT
segments from the very draw() call raster3 makes (same frames, same visible-face rule, same edge list), and drawn as thin
antialiased red lines (supersampled x4, box-averaged) over the scan panel upsampled smoothly (Lanczos of the ink masks), at x4.
Coordinate convention (scoring frame): array index [y, x] is the scan pixel centred at (x, y); edt distances are between pixel
centres; the float segment coordinates are in this frame. PIL truncates a float coordinate to its pixel (width 1 lights pixel
floor(x), floor(y)); width 2 lights floor and floor + 1 for axis-parallel lines (centre floor + 0.5: within 0.5 px of the float
line, unbiased on average), while oblique width-2 lines shift by up to about 1 px depending on the drawing direction (measured below).
Checks: (1) score3 at the saved parameters reproduces the saved score; (2) the float segments replayed through PIL give raster3's
pixels exactly; (3) a centred geometric raster (pixel centres within 1 px of a float segment) against raster3: differing pixels and
their distance; the score and per-view chamfer with that centred raster (DIAGNOSTIC, no verdict from it); (4) per view, distance from
the red line to the drawn ink, and at the tops and bottoms of the top and front views the signed vertical offset between the model
edge and the ink stroke centre, for the float line and for raster3's pixels. Output p7-12VI-fit-overlay-fine.png (x4) and crops.
Use: p7_overlay_fine.py [OUT.png]. With Claude (Anthropic)."""
import sys, os, json, numpy as np
OUT = sys.argv[1] if len(sys.argv) > 1 else 'p7-12VI-fit-overlay-fine.png'
sys.argv = [sys.argv[0]]; sys.path.insert(0, os.getcwd())   # run with -I: the study's own modules (p7_strip, p4/) from the working folder
SRC6 = open('p7_rescore_old6.py').read(); exec(SRC6[:SRC6.index('rows = ROWS\n')])     # definitions of p7_rescore_old6 / p7_remaining
OBL = False
SRCP = open('p7_pictorial.py').read(); exec(SRCP[SRCP.index('def frames(x):'):SRCP.index("if MODE == 'check':")])   # frames, third_frame, raster3, score3
from PIL import Image, ImageDraw
from scipy.spatial import cKDTree
K, SS, LW = 4, 4, 0.8            # output x4; red lines supersampled x4; red line width 0.8 scan px
GREY, BLUE, RED = (150, 150, 150), (205, 205, 235), (220, 40, 40)
r = json.load(open('resp_12-VI_vi.json')); D, D0 = panel('12-VI'); dt = edt(~D); H, W = D.shape
P = vi(tuple(r['shape'])); x = np.array(r['pose']); q = np.array(r['third'])
sc = score3(D, dt, P, x, q)
print(f'SOURCE resp_12-VI_vi.json: saved {r["score"]:.4f} px; score3 now {sc:.4f} px; shape L {r["shape"][0]:.4f}, d {r["shape"][1]:.4f}; panel {W} x {H}', flush=True)
Rr = raster3(D, P, x, q)
class Rec:
    def __init__(s): s.L = []
    def line(s, pts, fill=None, width=None): s.L.append((*pts[0], *pts[1]))
R, F = frames(x); T = third_frame(F, q[0], q[1]); FL = facelist(P)
VIEWS = [('top', R, x[5], (x[6], x[7])), ('front', F, x[5], (x[6], x[8])), ('third', T, q[2], (q[3], q[4]))]
SEG = {}
for nm, M, s_, t in VIEWS:
    rc = Rec(); draw(rc, P, FL, M, s_, np.array(t), False, 2); SEG[nm] = np.array(rc.L, float)
    print(f'SEGMENTS {nm}: {len(SEG[nm])} visible edges', flush=True)
ALL = np.vstack(list(SEG.values()))
# (2) replay through PIL
im = Image.new('L', (W, H), 0); dr = ImageDraw.Draw(im)
for s4 in ALL: dr.line([tuple(s4[:2]), tuple(s4[2:])], fill=255, width=2)
Rp = np.array(im) > 0
print(f'CHECK replay: float segments through PIL width 2 vs raster3: {int((Rp != Rr).sum())} pixels differ (of {int(Rr.sum())})', flush=True)
def segdist(pts, S):              # exact distance from points (n, 2) to the nearest of segments S (m, 4), and the segment index
    a = S[:, :2][None]; b = S[:, 2:][None]; p = pts[:, None]; ab = b - a; L2 = (ab ** 2).sum(-1)
    t = np.clip(((p - a) * ab).sum(-1) / L2, 0, 1); d = np.linalg.norm(p - (a + t[..., None] * ab), axis=-1)
    return d.min(1), d.argmin(1)
yy, xx = np.mgrid[0:H, 0:W]; PC = np.c_[xx.ravel(), yy.ravel()].astype(float)
dseg = np.concatenate([segdist(PC[i:i + 20000], ALL)[0] for i in range(0, len(PC), 20000)]).reshape(H, W)
Rc = dseg <= 1.0                   # centred geometric raster, width 2
dif = Rc ^ Rr
print(f'CHECK centred raster (pixel centres within 1 px of the float line) vs raster3: {int((Rr & ~Rc).sum())} raster3-only, {int((Rc & ~Rr).sum())} centred-only '
      f'pixels; raster3-only pixel centres lie up to {dseg[Rr & ~Rc].max():.2f} px from the float line (mean {dseg[Rr & ~Rc].mean():.2f}); '
      f'raster3 pixels: mean {dseg[Rr].mean():.2f}, max {dseg[Rr].max():.2f} px from the float line; centred-only pixels to nearest raster3 pixel '
      f'up to {edt(~Rr)[Rc & ~Rr].max():.2f} px', flush=True)
# per-segment offset of raster3's pixels from the float line (signed perpendicular, interior pixels owned by the segment)
own = np.concatenate([segdist(PC[i:i + 20000], ALL)[1] for i in range(0, len(PC), 20000)]).reshape(H, W)
offs = []
for k, s4 in enumerate(ALL):
    a, b = s4[:2], s4[2:]; L = np.linalg.norm(b - a); u = (b - a) / L; n = np.array([-u[1], u[0]])
    m = Rr & (own == k); ys, xs = np.nonzero(m); p = np.c_[xs, ys] - a; s = p @ u; keep = (s > 3) & (s < L - 3)
    if keep.sum() > 5: o = (p[keep] @ n).mean(); offs.append((abs(o), o, k, np.degrees(np.arctan2(u[1], u[0]))))
offs.sort(reverse=True); ao = np.array([o[0] for o in offs])
print(f'RASTER3 BIAS: per-edge mean perpendicular offset of its pixels from the float line: mean |offset| {ao.mean():.2f} px, max {ao.max():.2f} px; '
      f'{int((ao > 0.5).sum())} of {len(ao)} edges over 0.5 px; largest: ' + ', '.join(f'{o[1]:+.2f} px (drawn at {o[3]:.0f} deg)' for o in offs[:5]), flush=True)
# (3) score and per-view chamfer with the centred raster (diagnostic)
vb = view_boxes(D)
def chamfer(Rx, m=None):
    m = np.ones_like(D) if m is None else m; d1 = edt(~Rx)[D & m]; d2 = dt[Rx & m]; return 0.5 * (d1.mean() + d2.mean())
print(f'DIAGNOSTIC score with the centred raster: {chamfer(Rc):.3f} px (raster3 {chamfer(Rr):.3f} px)', flush=True)
names = ('top', 'front', 'third'); boxm = {}
for nm, b in zip(names, vb):
    m = np.zeros_like(D); m[max(b[1] - 8, 0):b[3] + 9, max(b[0] - 8, 0):b[2] + 9] = True; boxm[nm] = m
    print(f'VIEW {nm} box {tuple(int(v) for v in b)}: chamfer raster3 {chamfer(Rr, m):.2f} px, centred raster {chamfer(Rc, m):.2f} px', flush=True)
# (4) distance from the red (float) line to the ink: samples every 0.25 px; ink as the union of its pixel squares (x8 NEAREST, exact)
D8 = np.kron(D, np.ones((8, 8), bool)); dt8 = edt(~D8) / 8.0
inkc = cKDTree(np.c_[np.nonzero(D)[1], np.nonzero(D)[0]].astype(float))
def samples(S, step=0.25):
    out = []
    for s4 in S:
        a, b = s4[:2], s4[2:]; n = max(int(np.linalg.norm(b - a) / step), 2); t = np.linspace(0, 1, n)[:, None]; out.append(a + t * (b - a))
    return np.vstack(out)
for nm in names:
    pts = samples(SEG[nm]); i8 = np.clip(np.floor((pts + 0.5) * 8).astype(int), 0, [W * 8 - 1, H * 8 - 1])
    dsq = dt8[i8[:, 1], i8[:, 0]]; dctr = inkc.query(pts)[0]
    ink = np.c_[np.nonzero(D & boxm[nm])[1], np.nonzero(D & boxm[nm])[0]].astype(float); dink = segdist(ink, SEG[nm])[0]
    print(f'FINE {nm}: red line to drawn ink (inside the stroke = 0): mean {dsq.mean():.2f} px, 95% {np.percentile(dsq, 95):.2f}, max {dsq.max():.2f}; '
          f'to nearest ink pixel centre mean {dctr.mean():.2f} px; ink pixel centres to red line mean {dink.mean():.2f} px (stroke half-width included)', flush=True)
# tops and bottoms of the top and front views: signed vertical offset, model edge minus ink stroke centre, along columns
def col_offsets(S, band, Rx=None):
    res = []
    for s4 in S:
        a, b = s4[:2], s4[2:]
        if abs(b[0] - a[0]) < abs(b[1] - a[1]): continue          # steep edges: tops and bottoms are the shallow edges
        x0, x1 = sorted((a[0], b[0]))
        for xc in np.arange(np.ceil(x0 + 3), x1 - 3):
            ym = a[1] + (xc - a[0]) * (b[1] - a[1]) / (b[0] - a[0])
            if not (band[0] <= ym <= band[1]): continue
            col = D[:, int(xc)]; ys = np.nonzero(col[max(int(ym) - 6, 0):int(ym) + 7])[0] + max(int(ym) - 6, 0)
            if len(ys) == 0: continue
            # the ink run nearest the model point
            runs = np.split(ys, np.nonzero(np.diff(ys) > 1)[0] + 1); run = min(runs, key=lambda rr: abs(rr.mean() - ym)); yi = run.mean()
            yr = np.nan
            if Rx is not None:
                rs = np.nonzero(Rx[max(int(ym) - 3, 0):int(ym) + 4, int(xc)])[0] + max(int(ym) - 3, 0)
                if len(rs): yr = rs.mean()
            res.append((ym - yi, yr - yi, len(run)))
    return np.array(res)
for nm, b in zip(names[:2], vb[:2]):
    h = b[3] - b[1]
    for part, band in (('top', (b[1] - 6, b[1] + 0.25 * h)), ('bottom', (b[3] - 0.25 * h, b[3] + 6))):
        o = col_offsets(SEG[nm], band, Rr)
        print(f'EDGES {nm} view, {part} quarter: {len(o)} columns; model minus ink stroke centre (px, + = model lower): float line mean {o[:, 0].mean():+.2f}, '
              f'|mean| {np.abs(o[:, 0]).mean():.2f}, max |{np.abs(o[:, 0]).max():.2f}|; raster3 pixels mean {np.nanmean(o[:, 1]):+.2f}, |mean| {np.nanmean(np.abs(o[:, 1])):.2f}; '
              f'ink stroke {o[:, 2].mean():.1f} px thick', flush=True)
    # extremes: model apex / lowest point vs the ink's top and bottom rows in the view's columns
    pts = np.r_[SEG[nm][:, :2], SEG[nm][:, 2:]]; ymin, ymax = pts[:, 1].min(), pts[:, 1].max()
    ys = np.nonzero(D[b[1] - 8:b[3] + 9, b[0]:b[2] + 1].any(1))[0] + b[1] - 8
    print(f'EXTREMES {nm} view: model top y {ymin:.2f}, bottom y {ymax:.2f}; ink rows {ys.min()} to {ys.max()} (stroke centres about {ys.min() + 1:.0f} and {ys.max() - 1:.0f})', flush=True)
# per edge of the top and front views: signed perpendicular offset of the red (float) line, and of raster3's pixels, from the ink
# stroke centre, measured along perpendicular profiles every 0.5 px over the edge's interior (8 px clear of each end, so junctions do
# not count): in each profile the pixels within 0.5 px along and 6 px across, the run nearest the line, its centroid. Edges that
# coincide in the view (top and bottom cap edges in the plan, edge-on lateral faces) are drawn by raster3 and here alike; listed once.
def profile_offset(M, a, u, nrm, L):
    yy_, xx_ = np.nonzero(M); p = np.c_[xx_, yy_].astype(float) - a; s = p @ u; t = p @ nrm
    near = (np.abs(t) <= 6) & (s > 7) & (s < L - 7); s, t = s[near], t[near]; out = []
    for sc_ in np.arange(8, L - 8, 0.5):
        tt = np.sort(t[np.abs(s - sc_) <= 0.5])
        if len(tt) == 0: continue
        runs = np.split(tt, np.nonzero(np.diff(tt) > 1.5)[0] + 1); run = min(runs, key=lambda rr: abs(rr.mean())); out.append(run.mean())
    return -np.mean(out) if len(out) > 5 else np.nan        # line minus centre, along nrm
for nm, b in zip(names[:2], vb[:2]):
    rows_ = {}; h = b[3] - b[1]
    for s4 in SEG[nm]:
        a, bb = s4[:2], s4[2:]; L = np.linalg.norm(bb - a)
        if L < 20: continue
        u = (bb - a) / L; nrm = np.array([-u[1], u[0]])
        if nrm[1] < -1e-9 or (abs(nrm[1]) <= 1e-9 and nrm[0] < 0): nrm = -nrm        # normal pointing down the page (or right)
        mid = (a + bb) / 2; key = (round(mid[0] / 3), round(mid[1] / 3), round(L / 3))
        if key in rows_: continue
        pos = 'top' if mid[1] < b[1] + 0.25 * h else 'bottom' if mid[1] > b[3] - 0.25 * h else 'middle'
        oi_ = profile_offset(D, a, u, nrm, L); or_ = oi_ - profile_offset(Rr, a, u, nrm, L)   # raster3 centre minus ink centre
        rows_[key] = (pos, mid, L, oi_, or_)
    rr_ = sorted(rows_.values(), key=lambda t: (t[1][1], t[1][0]))
    for pos, mid, L, o1, o2 in rr_:
        print(f'  EDGE {nm} {pos:6s} mid ({mid[0]:.0f}, {mid[1]:.0f}) {L:5.1f} px long: red line {o1:+.2f} px from the ink stroke centre, raster3 {o2:+.2f} px '
              f'(+ = below / right of the ink)', flush=True)
    for part in ('top', 'middle', 'bottom', 'all'):
        o1 = np.array([t[3] for t in rr_ if part in ('all', t[0])]); o2 = np.array([t[4] for t in rr_ if part in ('all', t[0])])
        print(f'EDGEMEAN {nm} {part}: {len(o1)} edges; |offset| red line mean {np.nanmean(np.abs(o1)):.2f}, max {np.nanmax(np.abs(o1)):.2f} px; '
              f'raster3 mean {np.nanmean(np.abs(o2)):.2f}, max {np.nanmax(np.abs(o2)):.2f} px', flush=True)
# ---- the figure: x4, ink by Lanczos, red lines supersampled ----
def up(mask):
    return np.clip(np.asarray(Image.fromarray((mask * 255).astype(np.uint8)).resize((W * K, H * K), Image.LANCZOS), float) / 255, 0, 1)[..., None]
img = np.full((H * K, W * K, 3), 255.0)
for mask, c in ((D0 & ~D, BLUE), (D, GREY)):
    a = up(mask); img = img * (1 - a) + np.array(c, float) * a
Z = K * SS; big = Image.new('L', (W * Z, H * Z), 0); dz = ImageDraw.Draw(big); wz = LW * Z
for s4 in ALL:
    p0 = (s4[:2] + 0.5) * Z - 0.5; p1 = (s4[2:] + 0.5) * Z - 0.5
    dz.line([tuple(p0), tuple(p1)], fill=255, width=int(round(wz)))
    for p in (p0, p1): dz.ellipse([p[0] - wz / 2, p[1] - wz / 2, p[0] + wz / 2, p[1] + wz / 2], fill=255)
a = np.asarray(big.resize((W * K, H * K), Image.BOX), float)[..., None] / 255
img = img * (1 - a) + np.array(RED, float) * a
out = Image.fromarray(np.round(img).astype(np.uint8)); out.save(OUT, optimize=True)
red_bb = np.nonzero(a[..., 0] > 0.02); print(f'SAVED {OUT}: {out.size[0]} x {out.size[1]}; red ink rows {red_bb[0].min()} to {red_bb[0].max()}, cols {red_bb[1].min()} to {red_bb[1].max()} (image {H * K} x {W * K})', flush=True)
for nm, b in zip(names[:2], vb[:2]):            # zoom crops of the tops and bottoms (x4 image, then x2 NEAREST for viewing only)
    for part, (y0, y1) in (('top', (b[1] - 12, b[1] + 45)), ('bottom', (b[3] - 45, b[3] + 12))):
        cr = out.crop((max(b[0] - 10, 0) * K, max(y0, 0) * K, min(b[2] + 12, W) * K, min(y1, H) * K)); cr.save(f'/tmp/p7fine_crop_{nm}_{part}.png')
print('FINAL ok', flush=True)
