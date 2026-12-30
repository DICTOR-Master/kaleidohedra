"""Part VII (30 Dec 2026): the remaining drawings of Goldberg's 1981 paper fitted from the pose READ from the page, as 12-VII and
12-V were (p7_vii_pose.py, 29 Dec): every figure is the plain three views (top = plan from above, front = true elevation seen along
the plan's vertical, side = that elevation turned 90 degrees). Rows still UNDECIDED: 12-III, 12-III-0 (Fig. 6, p. 84), 12-V-0,
12-VII-0 (Fig. 7, p. 85), 12-VIII (Fig. 8, p. 86), 12-IX (Fig. 9, p. 86), 12-X (Fig. 11, p. 87). 12-X-0 has no drawing in the paper
(Fig. 11 is 12-X, "the most general case"; Fig. 10 is a layer of 12-X; the table on p. 88 has no pictures).
Same fitter, score and refinement as p7_vii_pose.py: p7_fig6_fit.Panel6 (chamfer, px, hidden lines not drawn), p7_strip.strip on
the panel, starts with the main axis upright (spins about it, both side-view senses, also turned upside down), scale and offsets
from the drawn views' boxes, Powell twice on shape + pose. Only the parameters each model already has; no quantity added:
  rhomb (12-III: B, H, rt, rb, b, a), rhomb0 (12-III-0: H = 0), trap0 (12-V-0: c, k, k'; T = B = 0), para0 (12-VII-0: a, B, rt, rb;
  H = 0), half (12-VIII: plane through the upright 4-fold axis, angle), third (12-IX: 16-I cap c and wedge place t, p7_ix_fit3.py;
  3-fold axis upright; thirdm its mirror image), hexX (12-X: P barycentric (a, b) in the equilateral triangle of the E corners,
  outer corners the reflections of P, E at height L, P at L + d, outer corners at L - d, bottom the mirror image; p7_x.py in its
  true metric). Wrong-model controls (never congruent to the own model): trap (12-V) for 12-III, trap0 for 12-III-0 and 12-VII-0,
  para0 for 12-V-0, RDhex (hexagonal prism with three-rhomb caps, axis upright) for 12-VIII and 12-X, third9 (the 9-faced breakpoint
  third of 16-I, Part V 9-VIII) for 12-IX.
Pages rendered from the source PDF at 300 dpi (pg-NN.png; pg-06 / pg-07 identical to p6-06 / p7-07 of the earlier jobs).
Each host call stays under DEADLINE seconds (default 95): the row's state is kept in st_ROW.npz and the next call goes on from it;
a row is done when its last start is refined (line RESULT). Use: p7_remaining.py PANEL:MODEL [...]. Env SPINS (starts about the
axis), KEEP (starts refined, default 6), DEADLINE. Verdict rule (fixed, 30 Dec): matched <= 1.5 px and >= 1.5 px better than the
control, line for line; close <= 2.5 px and >= 0.5 px better, outline on his lines; else not matched. Pen-width yardstick 12-I 0.73 px.
With Claude (Anthropic)."""
import sys, os, time, json, numpy as np
rows = sys.argv[1:]
sys.argv = [sys.argv[0], 'p6-06.png', 'none']
src = open('p7_fig6_fit.py').read(); exec(src[:src.index('res = {}; ok = True')])
from PIL import Image
from scipy.optimize import minimize
from scipy.ndimage import distance_transform_edt as edt, binary_opening, label
from scipy.spatial import ConvexHull, HalfspaceIntersection
from p7_strip import strip, filled, _disk
T_START = time.time(); DEADLINE = float(os.environ.get('DEADLINE', 95)); KEEP = int(os.environ.get('KEEP', 6))
# panels: page, box (x0, y0, x1, y1) in 300-dpi page px, drawings only (labels and captions excluded)
PANELS = {'12-III': ('pg-06.png', tuple(int(v * 2.036) for v in (535, 570, 765, 770))),
          '12-III-0': ('pg-06.png', tuple(int(v * 2.036) for v in (135, 940, 365, 1120))),
          '12-V-0': ('pg-07.png', tuple(int(v * 2.083) for v in (528, 268, 742, 432))),
          '12-VII-0': ('pg-07.png', (1118, 1826, 1512, 2126)),
          '12-VIII': ('p8-08.png', (695, 385, 1165, 925)),   # page 86 at 600 dpi, reduced to 300 dpi with any-ink pooling (as p7_realcorner.py)
          '12-IX': ('p8-08.png', (425, 1005, 1440, 2195)),
          '12-X': ('pg-09.png', (555, 1785, 1295, 2530)),
          '12-VII': ('pg-07.png', tuple(int(v * 2.083) for v in (178, 878, 372, 1032)))}   # method check: 0.80 px on 29 Dec
# ---- models (all from the earlier scripts; float corners) ----
def upright(P, axis):          # rotate so that 'axis' is the model z axis (the axis stood upright in the plan)
    z = np.array(axis, float); z /= np.linalg.norm(z); a = np.cross(z, [0, 0, 1.0]); s = np.linalg.norm(a); c = z[2]
    if s < 1e-12: return P if c > 0 else P * [1, -1, -1]
    a /= s; K = np.array([[0, -a[2], a[1]], [a[2], 0, -a[0]], [-a[1], a[0], 0]]); M = np.eye(3) + s * K + (1 - c) * K @ K
    return P @ M.T
T4 = np.array([(3, 3, 3), (3, -3, -3), (-3, 3, -3), (-3, -3, 3)], float)
def V16(c):                    # 16-I with cap height c (p7_ix_fit3.py)
    pts = []
    for i, a in enumerate(T4):
        for j, b in enumerate(T4):
            if i != j: pts.append(a + (b - a) / 3)
        pts.append(a * (5 + 4 * c) / 9)
    return np.array(pts)
def eqs(P):
    out = []
    for e in ConvexHull(P).equations:
        if not any(np.allclose(e, m, atol=1e-9) for m in out): out.append(e)
    return np.array(out)
cax = np.array([1, 1, 1.0]) / np.sqrt(3); u3 = np.array([1, -1, 0.0]); w3 = np.array([1, 1, -2.0]); rot3 = lambda v: np.array([v[1], v[2], v[0]])
def third(t, c, dirn=None):    # one third of 16-I by half-planes at 120 deg about the 3-fold axis (p7_ix_fit3.py, unchanged)
    V = V16(c); d = dirn if dirn is not None else u3 + t * w3; d2 = rot3(d); n1 = np.cross(cax, d); n2 = np.cross(d2, cax)
    if n1 @ d2 < 0: n1, n2 = -n1, -n2
    H = np.vstack([eqs(V), [np.r_[-n1, 0], np.r_[-n2, 0]]])
    ip = (d / np.linalg.norm(d) + d2 / np.linalg.norm(d2)) * 0.6 + cax * 0.1
    P = HalfspaceIntersection(H, ip).intersections; return P[ConvexHull(P).vertices]
def hexX(p):                   # 12-X (p7_x.py) in its true metric: E equilateral, outer corners O = reflections of P in E's sides
    a, b, L, d = p
    if not (a > 0.01 and b > 0.01 and a + b < 0.99 and L > d > 0.005): raise ValueError('outside the family')
    E = np.array([(0, 0), (1, 0), (0.5, np.sqrt(3) / 2)]); P = a * E[0] + b * E[1] + (1 - a - b) * E[2]
    def refl(q, A, B):
        t = B - A; t = t / np.linalg.norm(t); r = q - A; return A + 2 * (r @ t) * t - r
    O = [refl(P, E[0], E[1]), refl(P, E[1], E[2]), refl(P, E[2], E[0])]; pts = []
    for s in (1, -1): pts += [(*e, s * L) for e in E] + [(*o, s * (L - d)) for o in O] + [(*P, s * (L + d))]
    Q = np.array(pts); return Q - Q.mean(0)
def hexXu(p):                  # DIAGNOSTIC ONLY, not the model (no verdict from it): 12-X with the bottom cap's own height db, as
    a, b, L, d, db = p          # Goldberg's text allows for this family (p. 86: "The two end caps of a prism may have the same height,
    hexX((a, b, L, d))          # or they may have different heights"); db = d is hexX. (hexX call: the same family checks)
    if not (L > db > 0.005): raise ValueError('outside the family')
    E = np.array([(0, 0), (1, 0), (0.5, np.sqrt(3) / 2)]); P = a * E[0] + b * E[1] + (1 - a - b) * E[2]
    def refl(q, A, B):
        t = B - A; t = t / np.linalg.norm(t); r = q - A; return A + 2 * (r @ t) * t - r
    O = [refl(P, E[0], E[1]), refl(P, E[1], E[2]), refl(P, E[2], E[0])]; pts = []
    for s, dd in ((1, d), (-1, db)): pts += [(*e, s * L) for e in E] + [(*o, s * (L - dd)) for o in O] + [(*P, s * (L + dd))]
    Q = np.array(pts); return Q - Q.mean(0)
RDH = MODELS['RDhex'][0]
FAM = {   # name: (make, shape starts, bounds)
    'rhomb': MODELS['12-III'],
    'rhomb0': MODELS['12-III-0'],
    'trap': MODELS['12-V'],
    'trap0': MODELS['12-V-0'],
    'para0': (lambda p: para((p[0], p[1], 0, p[2], p[3])), [(0.276, 0.5, 0.27, 0.27), (0.3, 0.55, 0.35, 0.35), (0.5, 0.6, 0.4, 0.4)],
              [(-1, 1), (0.1, 2), (0.05, 2), (0.05, 2)]),
    'half': (halfto, [(0.25,), (-0.25,), (0.4,), (-0.4,), (0.1,), (-0.1,)], [(-np.pi / 4 + 0.01, np.pi / 4 - 0.01)]),
    'third': (lambda p: upright(third(p[0], p[1]), cax), [(t, c) for t in (0.16, 0.6) for c in (0.25, 1 / 3)], [(-0.95, 0.95), (0.15, 0.45)]),
    'thirdm': (lambda p: upright(third(p[0], p[1]) * [-1, 1, 1], [-1, 1, 1]), [(t, c) for t in (0.16, 0.6) for c in (0.25, 1 / 3)], [(-0.95, 0.95), (0.15, 0.45)]),
    'third9': (lambda p: upright(third(0, p[0], dirn=np.array([4 / 3, -2 / 3, -2 / 3])), cax), [(0.25,), (1 / 3,)], [(0.15, 0.45)]),
    'hexX': (hexX, [(0.25, 0.5, 1.0, 0.5), (1 / 3, 1 / 3, 1.0, 0.5), (0.25, 0.25, 0.8, 0.3), (0.5, 0.25, 1.2, 0.6)], [(0.01, 0.98), (0.01, 0.98), (0.02, 5), (0.005, 5)]),
    'RDhex': (lambda p: upright(RDH(p), (1, 1, 1)), [(0.5,), (1.0,), (1.6,)], [(0.01, 4)]),
    'para': (para, [(0.276, 0.5, 0.2, 0.27, 0.27)] + MODELS['12-VII'][1], MODELS['12-VII'][2])}
TOV = np.array([p for q in [(0, 1, 2), (0, -1, 2), (0, 1, -2), (0, -1, -2)] for p in set(__import__('itertools').permutations(q))], float)
def half3(p):                  # control for 12-VIII: the truncated octahedron halved by a plane through a 3-fold axis (another row:
    e1 = np.array([1, -1, 0]) / np.sqrt(2); e2 = np.array([1, 1, -2]) / np.sqrt(6); n = np.cos(p[0]) * e1 + np.sin(p[0]) * e2   # 12 faces with a heptagon, Step 3)
    H = [((sx, 0, 0), 2) for sx in (1, -1)] + [((0, sy, 0), 2) for sy in (1, -1)] + [((0, 0, sz), 2) for sz in (1, -1)]
    H += [((a, b, c), 3) for a in (1, -1) for b in (1, -1) for c in (1, -1)] + [(tuple(n), 0.0)]
    return hpoly(H)
FAM['hexXu'] = (hexXu, [(0.25, 0.24, 0.47, 0.28, 0.15), (0.25, 0.24, 0.47, 0.28, 0.28), (0.25, 0.5, 1.0, 0.5, 0.25)], [(0.01, 0.98), (0.01, 0.98), (0.02, 5), (0.005, 5), (0.005, 5)])   # diagnostic only
FAM['half3'] = (half3, [(0.3,), (-0.3,), (0.9,), (-0.9,), (1.4,), (-1.4,)], [(-np.pi / 2 + 0.01, np.pi / 2 - 0.01)])
# Goldberg draws the PARENT's outline with the part in Figs. 8 (top view: the truncated octahedron, the removed half broken) and 9 (top
# and side views: 16-I, the rest broken or dashed). The model draws that outline too (convex outline of the parent in the same view);
# the parent is fixed by the model (truncated octahedron; 16-I with the model's own cap c): no quantity added. Controls get the same.
PARENT = {'half': lambda p: TOV, 'half3': lambda p: TOV, 'third': lambda p: upright(V16(p[1]), cax),
          'thirdm': lambda p: upright(V16(p[1]) * [-1, 1, 1], [-1, 1, 1]), 'third9': lambda p: upright(V16(p[0]), cax)}
PVIEWS = {'12-VIII': ('top',), '12-IX': ('top', 'side')}
# Figs. 8 and 9: p7_strip removes drawn edges of the solid on these panels (12-VIII: the front view's left corner edges; 12-IX: the
# lower half of the top view; checked by eye on the masks, 30 Dec), because the projection lines run into view corners without a
# junction. There the strip is NOT used; the two projection lines are erased instead along segments read by hand from the gridded
# panels (ink within 4 px of the segment, the 6 px at each end kept), and the view boxes are read by hand (the solid's own views).
ERASE = {'12-VIII': [((10, 172), (10, 408)), ((168, 527), (343, 528))], '12-IX': [((70, 455), (70, 1068)), ((358, 1169), (523, 1169))]}
VBH = {'12-VIII': ((10, 70, 222, 247), (8, 298, 222, 530), (276, 298, 448, 530)), '12-IX': ((72, 280, 466, 483), (68, 727, 467, 1172), (527, 730, 727, 1170))}
class PanelP(Panel6):
    Q = None; pviews = ()
    def raster(self, P, x, half=False):
        im = super().raster(P, x, half)
        if self.Q is None or not self.pviews: return im
        k = 0.5 if half else 1.0; R = rotm(*x[0:3]); F, S = views(R, x[3], x[4]); s_ = x[5]
        img = Image.fromarray((im * 255).astype(np.uint8)); dr = ImageDraw.Draw(img)
        for v in self.pviews:
            M, t = (R, (x[6], x[7])) if v == 'top' else (S, (x[9], x[8]))
            pr = (s_ * self.Q @ M[:2].T + t) * k; hv = ConvexHull(pr).vertices
            dr.line([tuple(pr[i]) for i in hv] + [tuple(pr[hv[0]])], fill=255, width=1 if half else 2)
        return np.array(img) > 0
NSPIN ={'12-VII': 4, '12-III': 4, '12-III-0': 4, '12-V-0': 4, '12-VII-0': 4, '12-VIII': 8, '12-IX': 12, '12-X': 12}
# ---- panel, view boxes, pose ----
def panel(name):
    pg, (x0, y0, x1, y1) = PANELS[name]; PAGE_ = np.array(Image.open(pg).convert('L')) < 128
    if pg == 'p8-08.png':          # 600 dpi: 2 x 2 any-ink pooling to 300 dpi (thin print gaps closed as on the 300-dpi panels)
        PAGE_ = PAGE_[:PAGE_.shape[0] // 2 * 2, :PAGE_.shape[1] // 2 * 2]; PAGE_ = PAGE_[0::2, 0::2] | PAGE_[1::2, 0::2] | PAGE_[0::2, 1::2] | PAGE_[1::2, 1::2]
    D = PAGE_[y0:y1, x0:x1]; D = D[:D.shape[0] // 2 * 2, :D.shape[1] // 2 * 2]; D0 = D.copy()
    if name in ERASE:
        yy, xx = np.mgrid[0:D.shape[0], 0:D.shape[1]]; cut = np.zeros_like(D)
        for (ax, ay), (bx_, by_) in ERASE[name]:
            a = np.array([ax, ay], float); b = np.array([bx_, by_], float); L = np.linalg.norm(b - a); t_ = (b - a) / L
            s = (xx - ax) * t_[0] + (yy - ay) * t_[1]; dpar = np.abs(-(xx - ax) * t_[1] + (yy - ay) * t_[0])
            cut |= (dpar <= 4) & (s >= 6) & (s <= L - 6)
        D = D & ~cut; print(f'ERASE {name}: {int((D0 & cut).sum())} of {int(D0.sum())} ink px removed (projection lines, by hand); panel {D.shape[1]} x {D.shape[0]}', flush=True)
        return D, D0
    D, info = strip(D); print(f'STRIP {name}: {info["removed"]} of {info["ink"]} ink px removed; panel {D.shape[1]} x {D.shape[0]}', flush=True)
    return D, D0
def view_boxes(D):             # the three drawn views = the three largest solid regions of the filled ink (p7_strip rule)
    core = binary_opening(filled(D), structure=_disk(3)); lab, n = label(core, structure=np.ones((3, 3)))
    sz = np.bincount(lab.ravel())[1:]; big = np.argsort(sz)[::-1][:3] + 1; bx = []
    for k in big:
        ys, xs = np.nonzero(lab == k); bx.append((xs.min(), ys.min(), xs.max(), ys.max()))
    bx.sort(key=lambda b: b[1]); top = bx[0]; lo = sorted(bx[1:], key=lambda b: b[0])
    return top, lo[0], lo[1]
def project(P, x):
    R = rotm(*x[0:3]); F, S = views(R, x[3], x[4]); s_ = x[5]
    return {'top': s_ * P @ R[:2].T + [x[6], x[7]], 'front': s_ * P @ F[:2].T + [x[6], x[8]], 'side': s_ * P @ S[:2].T + [x[9], x[8]]}
def start(P, spin, psi, vb, beta=np.pi):   # p7_vii_pose.start (beta = pi: axis upright seen from above; 0: upside down); scale from the plan, offsets from the boxes
    x = np.array([spin, beta, np.pi, 0.0, psi, 1.0, 0, 0, 0, 0]); pr = project(P, x)
    w = np.ptp(pr['top'], 0); s_ = 0.5 * ((vb[0][2] - vb[0][0]) / max(w[0], 1e-6) + (vb[0][3] - vb[0][1]) / max(w[1], 1e-6))
    x[5] = s_; pr = project(P, x)
    mid = lambda a: (a.max(0) + a.min(0)) / 2; ctr = lambda b: np.array([(b[0] + b[2]) / 2, (b[1] + b[3]) / 2])
    x[6], x[7] = ctr(vb[0]) - mid(pr['top']); x[8] = (ctr(vb[1]) - mid(pr['front']))[1]; x[9] = (ctr(vb[2]) - mid(pr['side']))[0]
    return x
class Timeout(Exception): pass
def misfits(D, Rr, vb, tag):   # named misfits: ink > 4 px from the model, model edge > 4 px from ink, by view and place in the view
    out = []; names = ('top', 'front', 'side')
    def where(cx, cy):
        best = None
        for nm, b in zip(names, vb):
            dx = max(b[0] - cx, 0, cx - b[2]); dy = max(b[1] - cy, 0, cy - b[3]); dd = np.hypot(dx, dy)
            if best is None or dd < best[0]: best = (dd, nm, b)
        _, nm, b = best; fx = (cx - b[0]) / max(b[2] - b[0], 1); fy = (cy - b[1]) / max(b[3] - b[1], 1)
        h = 'left' if fx < 0.33 else 'right' if fx > 0.67 else 'middle'; v = 'upper' if fy < 0.33 else 'lower' if fy > 0.67 else 'mid-height'
        return nm, f'{v} {h}'
    for what, A, B in (('drawn line with no model edge', D, Rr), ('model edge with no drawn line', Rr, D)):
        dB = edt(~B); far = A & (dB > 4); lab, n = label(far, structure=np.ones((3, 3)))
        for k in range(1, n + 1):
            ys, xs = np.nonzero(lab == k)
            if len(xs) < 20: continue
            nm, pl = where(xs.mean(), ys.mean()); out.append((len(xs) * dB[ys, xs].max(), what, nm, pl, len(xs), dB[ys, xs].max(), xs.mean(), ys.mean()))
    out.sort(reverse=True)
    for sc, what, nm, pl, npx, mx, cx, cy in out[:10]:
        print(f'  MISFIT {tag}: {what}: {nm} view, {pl}, {npx} px long, up to {mx:.1f} px off (at {cx:.0f}, {cy:.0f})', flush=True)
    for nm, b in zip(names, vb):      # per-view chamfer inside each view's box (+8 px)
        m = np.zeros_like(D); m[max(b[1] - 8, 0):b[3] + 9, max(b[0] - 8, 0):b[2] + 9] = True
        d1 = edt(~Rr)[D & m]; d2 = edt(~D)[Rr & m]
        if len(d1) and len(d2): print(f'  VIEW {tag}: {nm} {0.5 * (d1.mean() + d2.mean()):.2f} px', flush=True)
    return out
for row in rows:
    pname, mname = row.split(':'); stf = f'st_{pname}_{mname}.npz'
    if os.path.exists(f'res_{pname}_{mname}.json'): print(f'ROW {row}: done before (res file); skipped', flush=True); continue
    D, D0 = panel(pname); pan = PanelP(D, hidden=False); vb = VBH[pname] if pname in VBH else view_boxes(D)
    pfn = PARENT.get(mname) if pname in PVIEWS else None; pan.pviews = PVIEWS.get(pname, ()) if pfn else ()
    print(f'BOXES {pname}: top {vb[0]}, front {vb[1]}, side {vb[2]}', flush=True)
    mk, ps, pb = FAM[mname]; n = len(pb)
    track = {'f': np.inf, 'y': None}
    def f(y):
        if time.time() - T_START > DEADLINE: raise Timeout()
        if any(not (lo < v < hi) for v, (lo, hi) in zip(y[:n], pb)): return 1e3
        try: P = mk(tuple(y[:n]))
        except Exception: return 1e3
        pan.Q = pfn(y[:n]) if pfn else None; v = pan.score(P, y[n:])
        if v < track['f']: track['f'] = v; track['y'] = np.array(y)
        return v
    if os.path.exists(stf):
        S_ = np.load(stf); cand = list(S_['cand']); done = list(S_['done']); i0 = int(S_['i0']); print(f'ROW {row}: resumed at start {i0} of {len(cand)}', flush=True)
    else:
        cand = []; NS = int(os.environ.get('SPINS', NSPIN[pname]))
        for p in ps:
            try: P = mk(tuple(p))
            except Exception: continue
            for beta in (np.pi, 0.0):          # axis up, and the solid turned upside down (a half turn of the pose)
                for k in range(NS):
                    for psi in (np.pi / 2, -np.pi / 2):
                        y0_ = np.r_[p, start(P, 2 * np.pi * k / NS, psi, vb, beta)]; cand.append((f(y0_), y0_))
        cand.sort(key=lambda t: t[0]); print(f'ROW {row}: {len(cand)} starts in the read pose, start scores {cand[0][0]:.2f} to {cand[-1][0]:.2f} px; refining the best {min(KEEP, len(cand))} ({time.time() - T_START:.0f} s)', flush=True)
        cand = [c[1] for c in cand[:KEEP]]; done = [np.r_[1e3, c] for c in cand]; i0 = 0
    while i0 < len(cand):
        y = cand[i0]; track['f'] = np.inf; track['y'] = None
        try:
            o = minimize(f, y, method='Powell', options=dict(maxiter=6000, xtol=1e-3, ftol=1e-4))
            o = minimize(f, o.x, method='Powell', options=dict(maxiter=6000, xtol=1e-3, ftol=1e-4))
            done[i0] = np.r_[o.fun, o.x]; print(f'PROGRESS {row}: start {i0} -> {o.fun:.2f} px ({time.time() - T_START:.0f} s)', flush=True); i0 += 1
        except Timeout:
            if track['y'] is not None: cand[i0] = track['y']
            np.savez(stf, cand=np.array(cand), done=np.array(done), i0=i0)
            print(f'PARTIAL {row}: deadline at start {i0} (best so far there {track["f"]:.2f} px); state saved, run again', flush=True); break
    if i0 < len(cand): continue
    k = int(np.argmin([d[0] for d in done])); fun = done[k][0]; yb = done[k][1:]
    P = mk(tuple(yb[:n])); x = yb[n:]
    print(f'MODEL {row}: {fun:.2f} px; shape {np.round(yb[:n], 4)}; rot {np.round(x[0:3], 3)}, tilt {x[3]:.3f}, turn {x[4]:.3f}, scale {x[5]:.1f}; '
          f'{len(P)} corners, faces {sorted((len(f_) for _, f_ in facelist(P)), reverse=True)}', flush=True)
    pan.Q = pfn(yb[:n]) if pfn else None; Rr = pan.raster(P, x); mf = misfits(D, Rr, vb, row)
    im = np.full(D.shape + (3,), 255, np.uint8); im[D0 & ~D] = [205, 205, 235]; im[D] = [150, 150, 150]; im[Rr] = [220, 40, 40]
    Image.fromarray(im).resize((D.shape[1] * 2, D.shape[0] * 2), Image.NEAREST).save(f'rem_{pname}_{mname}.png')
    json.dump({'row': row, 'score': float(fun), 'shape': [float(v) for v in yb[:n]], 'pose': [float(v) for v in x], 'all': [float(d[0]) for d in done]},
              open(f'res_{pname}_{mname}.json', 'w'))
    print(f'RESULT {row}: {fun:.2f} px (refined starts: {", ".join(f"{d[0]:.2f}" for d in done)})', flush=True)
print('FINAL ok' if all(os.path.exists(f'res_{r.split(":")[0]}_{r.split(":")[1]}.json') for r in rows) else 'FINAL PARTIAL (run again to continue)', flush=True)
