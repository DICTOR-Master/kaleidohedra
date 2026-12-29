"""Drawing sweep, Part VI read-pose fit (29 Dec 2026). Purpose: the ten B6 rows whose single-view fit landed at a wrong pose
(10-II, 10-XIV, 10-XV, 10-XVII, 10-XVIII, 10-XIX, 10-XX, 10-XXI, 10-XXIII, 10-XXV) and the two CLOSE rows (10-XXII, 10-XXVI),
fitted from the pose READ off Goldberg's drawing, as 12-VII was (p7_vii_pose.py), instead of from automatically found corners.
Method. 1) Corners read by hand from 3x gridded enlargements of the page (page px, dsweep_readpose_rows.json; first five =
anchors). 2) Each model's pose is solved from those hand corners alone, on its own corners (piece, plus parent where the parent
is drawn, flag p, all in the one parent frame): every triple of model corners against every triple of anchors gives a scaled
orthographic view in closed form (both depth senses); the best by count within 2 TOL are refined by nearest-corner robust least
squares (icp_rigid). Recovery test (dsweep_readpose_recover.py): 12 of 12 synthetic views. 3) From each read pose (the best
few distinct ones: the parent's symmetry leaves several), Powell on the sweep's own score (symmetric chamfer, px,
dsweep_fit / p7_cornerpose sv_render), rigid model: rotation, one scale, offset. No shape freedom, no affine freedom.
affine_count (RP_AFFINE=1) prints how many hand corners any oblique parallel view could place: a diagnostic, not evidence.
Control: the wrong model (a sibling, same parent where there is one) gets the same treatment AND dsweep_fit's automatic-start fit
(the better of the two is reported), so it is never handicapped. Also printed: 'piece-on-ink' = mean px from the model piece's
own edges (parent edges left out) to the ink; it shows whether the cut lines are on his lines. No verdict is printed.
Usage (compute host, from ~/scratch/dsweep): dsweep_readpose.py ROW [ROW ...]; overlays to out_rp/. With Claude (Anthropic)."""
import sys, os, json, itertools, time
import numpy as np
from PIL import Image
from scipy.optimize import least_squares, minimize
from scipy.spatial.transform import Rotation as Rot
rows = sys.argv[1:]
HERE = os.path.dirname(os.path.abspath(__file__))
src = open(os.path.join(HERE, 'dsweep_fit.py')).read()
sys.argv = [sys.argv[0], 'models.json', os.path.expanduser('~/scratch/p6draw/g10m-5-5.png'), '', 'out_rp']
exec(src[:src.index('nrow = 0')])
TOL = float(os.environ.get('RP_TOL', 6)); NPOSE = int(os.environ.get('RP_NPOSE', 6))
PAGES = {p: np.array(Image.open(os.path.expanduser(f'~/scratch/p6draw/g10m-{p}-{p}.png')).convert('L')) < 128 for p in (4, 5, 6)}
# Rows (crop box, models, flags, hand corners, masks): dsweep_readpose_rows.json.
ROWS = {k: v for k, v in json.load(open(os.path.join(HERE, 'dsweep_readpose_rows.json'))).items() if not k.startswith('_')}

def closed3(V3, h3):
    """All scaled orthographic views taking model points V3 (3x3) to image points h3 (3x2): list of (Q 3x3, s, t)."""
    A = np.stack([V3[1] - V3[0], V3[2] - V3[0]], 1); b = np.stack([h3[1] - h3[0], h3[2] - h3[0]], 0)  # 3x2, 2x2
    G = A.T @ A
    if abs(np.linalg.det(G)) < 1e-9: return []
    n = np.cross(A[:, 0], A[:, 1]); n /= np.linalg.norm(n)
    u = [A @ np.linalg.solve(G, b[:, i]) for i in range(2)]
    c = -u[0] @ u[1]; d = u[1] @ u[1] - u[0] @ u[0]; z = (d + np.sqrt(d * d + 4 * c * c)) / 2
    out = []
    for sg in (1, -1):
        l1 = sg * np.sqrt(max(z, 0)); l2 = c / l1 if abs(l1) > 1e-12 else sg * np.sqrt(max(-d, 0))
        r1 = u[0] + l1 * n; r2 = u[1] + l2 * n; s = np.linalg.norm(r1)
        if s < 1e-9: continue
        e1 = r1 / s; e2 = r2 - (r2 @ e1) * e1; e2 /= np.linalg.norm(e2); Q = np.array([e1, e2, np.cross(e1, e2)])
        out.append((Q, s, h3[0] - s * (Q[:2] @ V3[0])))
    return out

def proj(V, y):
    Q = Rot.from_rotvec(y[:3]).as_matrix(); return np.exp(y[3]) * (V @ Q[:2].T) + y[4:6]

def icp_rigid(V, H, y, rounds=6):
    """From pose y: pair each hand corner with its nearest model corner (within 2 TOL), robust least squares (soft L1), repeat."""
    for _ in range(rounds):
        dd = np.linalg.norm(H[:, None] - proj(V, y)[None], axis=2); j = dd.argmin(1); ok = dd.min(1) < 2 * TOL
        if ok.sum() < 4: break
        y = least_squares(lambda z: (proj(V[j[ok]], z) - H[ok]).ravel(), y, loss='soft_l1', f_scale=TOL / 2).x
    return y

def read_pose(V, H, wh):
    """Poses of model corners V on hand corners H (crop px), best first: (count within TOL, mean px of those, y).
    Every triple of model corners against every triple of the first five hand corners (closed form, both depth senses);
    the 400 best by count within 2 TOL are refined by icp_rigid (hand corners are read to a few px, Goldberg's
    drawings are true to a few px, so an exact three-point pose is only a start)."""
    cands = []; anchors = list(itertools.combinations(range(min(int(os.environ.get('RP_NANCH', 5)), len(H))), 3))
    n = len(V)
    for a in anchors:
        h3 = H[list(a)]
        for t3 in itertools.permutations(range(n), 3):
            for Q, s, t in closed3(V[list(t3)], h3):
                X = s * (V @ Q[:2].T) + t
                if (X < -3 * TOL).any() or (X > np.array(wh) + 3 * TOL).any(): continue   # the whole model inside the crop (3 TOL slack)
                d = np.linalg.norm(H[:, None] - X[None], axis=2).min(1)
                cands.append(((d < 2 * TOL).sum(), d[d < 2 * TOL].mean() if (d < 2 * TOL).any() else 99, Q, s, t))
    cands.sort(key=lambda c: (-c[0], c[1])); out = []
    for m, md, Q, s, t in cands[:400]:
        y = icp_rigid(V, H, np.r_[Rot.from_matrix(Q).as_rotvec(), np.log(s), t])
        d = np.linalg.norm(H[:, None] - proj(V, y)[None], axis=2).min(1)
        rec = ((d < TOL).sum(), float(d[d < TOL].mean()) if (d < TOL).any() else 99.0, y)
        # distinct = some corner lands > 2 px elsewhere (same labels). Symmetric copies of the parent are KEPT: they draw
        # the parent alike but place the piece differently, so each is tried for each model.
        if all(np.abs(proj(V, y) - proj(V, o[2])).max() > 2 for o in out):
            out.append(rec)
    out.sort(key=lambda c: (-c[0], c[1])); return out[:3 * NPOSE]

def affine_count(V, H, na=5):
    """Necessary condition, not a fit: the most hand corners that ANY parallel view (oblique too: a general affine map R^3 -> R^2,
    8 numbers) of corners V can place within TOL px. Starts: every assignment of 4 of the first `na` hand corners to 4 model
    corners (exact solve); the 300 best by count within 2 TOL refined by nearest-corner pairing and linear least squares."""
    n = len(V); keep = []
    T = np.array(list(itertools.permutations(range(n), 4)))
    Vh = np.c_[V, np.ones(n)]
    for a in itertools.combinations(range(min(na, len(H))), 4):
        h4 = H[list(a)]
        for c in range(0, len(T), 10000):
            t = T[c:c + 10000]; A = Vh[t]                               # (m,4,4)
            ok = np.abs(np.linalg.det(A)) > 1e-6
            if not ok.any(): continue
            Mx = np.linalg.solve(A[ok], np.broadcast_to(h4, (ok.sum(), 4, 2)))   # (m,4,2): [V 1] @ Mx = h
            X = np.einsum('nk,mkd->mnd', Vh, Mx)                        # (m,n,2)
            d = np.sqrt(((H[None, :, None, :] - X[:, None, :, :]) ** 2).sum(-1)).min(2)   # (m,len(H))
            cnt = (d < 2 * TOL).sum(1); top = np.argsort(-cnt)[:30]
            keep += [(int(cnt[i]), Mx[i]) for i in top]
    keep.sort(key=lambda z: -z[0]); best = 0
    for _, Mx in keep[:300]:
        for _ in range(6):
            dd = np.linalg.norm(H[:, None] - (Vh @ Mx)[None], axis=2); j = dd.argmin(1); ok = dd.min(1) < 2 * TOL
            if ok.sum() < 5: break
            Mx = np.linalg.lstsq(Vh[j[ok]], H[ok], rcond=None)[0]
        d = np.linalg.norm(H[:, None] - (Vh @ Mx)[None], axis=2).min(1); best = max(best, int((d < TOL).sum()))
    return best, None

def members(sym, flags):
    P = np.array(M[sym]['P'], float); E, EN = hull_edges(P); nP = len(P); EP = list(E)
    if 'p' in flags:
        Q = np.array(M[sym]['Q'], float); E2, EN2 = hull_edges(Q, nP); P = np.vstack([P, Q]); E += E2; EN += EN2
    return P, E, (EN if 'v' in flags else None), EP

def refine(ink, V, E, EN, y0):
    dtD = edt(~ink); f = lambda y: chamfer(ink, dtD, sv_render(ink.shape, V, E, EN, y))
    o = minimize(f, y0, method='Powell', options=dict(maxiter=3000, xtol=1e-3, ftol=1e-4))
    return f(y0), o.fun, o.x

def on_ink(ink, V, EP, y):
    Rr = edge_raster(ink.shape, proj(V, y), EP); return float(edt(~ink)[Rr].mean()) if Rr.any() else 99.0

def overlay(ink, V, E, EN, y, path, H=None):
    Rr = sv_render(ink.shape, V, E, EN, y)
    im = np.stack([np.where(ink, 160, 255)] * 3, -1).astype(np.uint8); im[Rr] = [200, 0, 0]
    if H is not None:
        for x_, y_ in H.astype(int):
            im[max(0, y_ - 2):y_ + 3, max(0, x_ - 2):x_ + 3] = [0, 120, 255]
    Image.fromarray(im).resize((ink.shape[1] * 3, ink.shape[0] * 3), Image.NEAREST).save(path)

os.makedirs('out_rp', exist_ok=True); res = {}
for row in rows:
    R = ROWS[row]; x0, y0_, x1, y1 = R['box']; ink = PAGES[R['page']][y0_:y1, x0:x1].copy(); H = np.array(R['hand'], float) - [x0, y0_]
    for a0, b0, a1, b1 in R.get('mask', []): ink[b0 - y0_:b1 - y0_, a0 - x0:a1 - x0] = False
    wh = (ink.shape[1], ink.shape[0]); fl = R['flags']; t0 = time.time(); out = {}
    Qo = np.array(M[R['own']]['Q'], float); Qw = np.array(M[R['wrong']]['Q'], float)
    rows_ = lambda Q: sorted(map(tuple, np.round(Q, 9))); same = rows_(Qo) == rows_(Qw)
    print(f'  {row}: wrong model {R["wrong"]} {"shares" if same else "does NOT share"} the parent of {R["own"]}', flush=True)
    # each model's pose is read on its own drawn corners: piece corners, plus the parent's where the parent is drawn (flag p),
    # all in the one raw parent frame
    poses = {t: read_pose(np.unique(np.round(members(R[t], fl)[0], 9), axis=0), H, wh) for t in ('own', 'wrong')}
    if os.environ.get('RP_AFFINE', '1') == '1':
        for t in ('own', 'wrong'):
            c, d = affine_count(np.unique(np.round(members(R[t], fl)[0], 9), axis=0), H)
            print(f'  {row} {t} {R[t]}: best ORTHOGRAPHIC view places {poses[t][0][0] if poses[t] else 0}/{len(H)} hand corners within '
                  f'{TOL:.0f} px; best of ANY parallel view (oblique too, affine) places {c}/{len(H)}', flush=True)
    for tag in ('own', 'wrong'):
        sym = R[tag]; V, E, EN, EP = members(sym, fl); best = None
        for k, (m, md, y) in enumerate(poses[tag][:NPOSE]):
            s0, s1, y1_ = refine(ink, V, E, EN, y)
            ang = np.degrees((Rot.from_rotvec(y1_[:3]) * Rot.from_rotvec(y[:3]).inv()).magnitude())
            print(f'  {row} {tag} {sym} read pose {k}: {m}/{len(H)} hand corners within {TOL:.0f} px (mean {md:.2f}); '
                  f'chamfer at read pose {s0:.2f} -> refined {s1:.2f} px (turned {ang:.1f} deg)', flush=True)
            if best is None or s1 < best[0]: best = (s1, y1_, k, m, s0, ang)
        out[tag] = best
        if best:
            overlay(ink, V, E, EN, best[1], f'out_rp/rp-{row}-{tag}-{sym}.png', H)
            d = np.linalg.norm(H[:, None] - proj(V, best[1])[None], axis=2).min(1)
            print(f'  {row} {tag} hand corner -> nearest model corner after refining (px): {np.round(d, 1).tolist()}', flush=True)
    if out['own'] is None or out['wrong'] is None:
        print(f'ROW {row}: no read pose found (own {out["own"] is not None}, wrong {out["wrong"] is not None})', flush=True); continue
    po = on_ink(ink, *members(R['own'], fl)[:1], members(R['own'], fl)[3], out['own'][1])
    pw = on_ink(ink, *members(R['wrong'], fl)[:1], members(R['wrong'], fl)[3], out['wrong'][1])
    # the wrong model's automatic-start fit (dsweep_fit's own fit, same crop, same flags), so the control is never handicapped
    a, ya, _, _ = fit(ink, R['wrong'], 'p' in fl, 'v' in fl); w = min(out['wrong'][0], a)
    if a < out['wrong'][0]:
        Va, Ea, ENa, _ = members(R['wrong'], fl); Va = Va - Va.mean(0)   # dsweep_fit centres its model
        overlay(ink, Va, Ea, ENa, ya, f'out_rp/rp-{row}-wrongauto-{R["wrong"]}.png')
    print(f'ROW {row}: own {R["own"]} {out["own"][0]:.2f} px (read pose {out["own"][2]}, {out["own"][3]}/{len(H)} corners, '
          f'turned {out["own"][5]:.1f} deg), piece-on-ink {po:.2f}; wrong {R["wrong"]} read-pose {out["wrong"][0]:.2f}'
          f', automatic starts {a:.2f} -> {w:.2f} px, piece-on-ink {pw:.2f}; margin {w - out["own"][0]:+.2f} px '
          f'({time.time() - t0:.0f} s)', flush=True)
    res[row] = (out['own'][0], w)
print('FINAL ok' if len(res) == len(rows) else 'FINAL FAIL')
