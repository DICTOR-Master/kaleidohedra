"""Drawing sweep, T2 tie (30 Dec 2026): Parts IV and V (batches B4, B5) with ONE fitter and ONE method; also run on Part VI
controls. Purpose: the B4 and B5 pilots of 29 Dec failed for two reasons (atlas README, "Drawing sweep", step 3): (1) the
automatic corner starts of dsweep_fit.py (Part VII's corner pose solver) did not reach the drawn pose, most of all on axis
views (8-XIII is a plan along the 4-fold axis: corners of top and bottom coincide, so corner triples give no start); (2) Part V
drawings that show the parent dashed (9-IV and the other p. 301 rows) were fitted without the parent, which the model file
did not hold. Fixes, without any new freedom of the model:
(1) GLOBAL POSE SEARCH instead of corner starts. The pose is the same rigid scaled orthographic view as in dsweep_fit
    (rotation, one scale, offset; no affine or shape freedom). Starts: every view direction of a Fibonacci grid on the whole
    sphere (GP_ND, default 1000, about 6.4 deg apart) plus the model's own special directions (face normals, edge directions,
    corner directions, both senses), each turned in the image plane in steps of GP_DPSI deg (default 8); scale and offset
    from the bounding box of the ink (the crop is trimmed to the ink). Every start is scored by a sampled symmetric chamfer
    (mean px model->ink from 10 points per edge, ink->model from up to 300 ink points); the GP_TOP best are re-scored with
    the sweep's exact score (dsweep_fit/p7_cornerpose chamfer on the rendered edges), and the GP_NREF best distinct ones
    are refined by Powell on that score, exactly as dsweep_readpose.refine. The search is the same for the control.
(2) PARENTS. Part V pieces drawn inside their parent on p. 301 (9-III, 9-IV, 9-V, 9-VI, 9-VII, 9-XII, 9-XII-0) take piece and
    parent from p5_inparent.py (exact, one frame; congruence of the piece with models.json is checked, sorted squared
    distances); Parts IV-V pieces with a parent in the model file are fitted in BOTH readings (piece alone; piece plus the
    parent's hull edges) and the better is reported. The same two readings are given to the control, which is therefore
    chosen with a parent too (rule below), so the readings cannot favour our model.
Rows (dsweep_t2_rows.json): one row per (drawing, symbol); a drawing that stands for several symbols (8-I, 8-II, 8-III) gives one
row per symbol. Control (fixed before any fit): the model of the next drawing on the same page (last -> first), skipping
symbols without a model and, if our model has a parent, symbols without one; the wrong model gets the same search and readings.
Output per row: own px, wrong px, margin, readings, overlays OUT/g-DRAW-SYM.png (grey = Goldberg's ink, red = model). No verdict
is printed. Verdict rule (README, fixed before the full run): MATCHED = own <= 1.5 px, margin >= 1.5 px and the overlay line for
line; CLOSE = own <= 2.5 px, margin >= 0.5 px, outline on his lines; otherwise NOT MATCHED.
Modes: dsweep_global.py ROWS.json OUT [ROW ...]   (rows by name; default all; NPROC worker processes, default 8)
       dsweep_global.py --recover MODELS.json N    (recovery test: N synthetic views of random models at random poses).
Run from ~/scratch/dsweep on the compute host. JOB_DEADLINE (unix time): rows not started print SKIP and FINAL is PARTIAL.
With Claude (Anthropic)."""
import sys, os, json, time
os.environ.setdefault('OMP_NUM_THREADS', '1'); os.environ.setdefault('OPENBLAS_NUM_THREADS', '1')
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__))
ARGS = sys.argv[1:]
src = open(os.path.join(HERE, 'dsweep_fit.py')).read()
_argv = sys.argv
PAGE0 = os.path.expanduser('~/scratch/p6draw/g10m-5-5.png')
sys.argv = [sys.argv[0], os.environ.get('GP_MODELS', 'models_t2.json') if ARGS[0] != '--recover' else ARGS[1], PAGE0, '', 'out_t2']
exec(src[:src.index('nrow = 0')])     # hull_edges, model loading (M), chamfer, sv_render, edge_raster, edt, Rot, Image
sys.argv = _argv
from scipy.optimize import minimize
ND = int(os.environ.get('GP_ND', 1000)); DPSI = float(os.environ.get('GP_DPSI', 8)); TOP = int(os.environ.get('GP_TOP', 60))
NREF = int(os.environ.get('GP_NREF', 4)); NINK = int(os.environ.get('GP_NINK', 300))
DEADLINE = float(os.environ.get('JOB_DEADLINE', 0)) or None

def fib(n):
    i = np.arange(n) + 0.5; z = 1 - 2 * i / n; r = np.sqrt(1 - z * z); t = np.pi * (1 + 5 ** .5) * i
    return np.c_[r * np.cos(t), r * np.sin(t), z]

def special_dirs(V, E):
    from scipy.spatial import ConvexHull
    h = ConvexHull(V); D = [eq[:3] for eq in h.equations] + [V[j] - V[i] for i, j in E] + list(V - V.mean(0))
    D = np.array([d / np.linalg.norm(d) for d in D if np.linalg.norm(d) > 1e-9])
    D = np.vstack([D, -D]); keep = []
    for d in D:
        if all(abs(d @ k - 1) > 1e-6 for k in keep): keep.append(d)
    return np.array(keep)

def frames(D):
    """Rotation matrices (rows e1, e2, d) for each direction d and each in-plane angle: (n, 3, 3)."""
    out = []
    psis = np.radians(np.arange(0, 360, DPSI))
    for d in D:
        a = np.array([1.0, 0, 0]) if abs(d[0]) < 0.9 else np.array([0, 1.0, 0])
        e1 = np.cross(a, d); e1 /= np.linalg.norm(e1); e2 = np.cross(d, e1)
        for p in psis:
            c, s = np.cos(p), np.sin(p); out.append(np.array([c * e1 + s * e2, -s * e1 + c * e2, d]))
    return np.array(out)

def to_y(Q, s, t):
    if np.linalg.det(Q) < 0: Q = Q.copy(); Q[1] *= -1   # never happens with frames(); kept as a guard
    return np.r_[Rot.from_matrix(Q).as_rotvec(), np.log(s), t]

def seg_dist(P, A, B):
    """P (m,2), A,B (b,E,2) -> min over E of point-segment distance, (b,m)."""
    AB = B - A; L2 = (AB ** 2).sum(-1) + 1e-12                                   # (b,E)
    AP = P[None, :, None, :] - A[:, None, :, :]                                  # (b,m,E,2)
    t = np.clip((AP * AB[:, None]).sum(-1) / L2[:, None], 0, 1)
    d = AP - t[..., None] * AB[:, None]
    return np.sqrt((d ** 2).sum(-1)).min(-1)

def global_fit(ink, V, E, EN=None, log=None):
    """Best rigid view of (V, E) on the ink: (px, y). Global start grid, sampled score, exact score, Powell refinement."""
    H_, W_ = ink.shape; dtD = edt(~ink); ys, xs = np.nonzero(ink)
    rng = np.random.default_rng(0); sel = rng.choice(len(ys), min(NINK, len(ys)), replace=False)
    Pink = np.c_[xs[sel], ys[sel]].astype(float)
    D = np.vstack([fib(ND), special_dirs(V, E)]); Qs = frames(D)
    ii = np.array([e[0] for e in E]); jj = np.array([e[1] for e in E]); tt = np.linspace(0, 1, 10)
    cands = []
    for c in range(0, len(Qs), 1500):
        Q = Qs[c:c + 1500]; X = np.einsum('nk,bjk->bnj', V, Q[:, :2])           # (b,n,2)
        lo = X.min(1); hi = X.max(1); w = np.maximum(hi - lo, 1e-9)
        s = np.sqrt(((W_ - 1) * (H_ - 1)) / (w[:, 0] * w[:, 1]))
        s = np.where(np.isfinite(s) & (s > 0), s, (max(W_, H_) - 1) / w.max(1))
        # degenerate (flat) views: fit the longer side
        flat = (w.min(1) / w.max(1)) < 0.05; s[flat] = ((max(W_, H_) - 1) / w.max(1))[flat]
        t = np.array([(W_ - 1) / 2, (H_ - 1) / 2]) - s[:, None] * (lo + hi) / 2
        Xs = s[:, None, None] * X + t[:, None]
        A = Xs[:, ii]; B = Xs[:, jj]
        S = A[:, :, None] + (B - A)[:, :, None] * tt[None, None, :, None]       # (b,E,10,2)
        S = S.reshape(len(Q), -1, 2); xi = np.clip(np.rint(S[..., 0]).astype(int), 0, W_ - 1); yi = np.clip(np.rint(S[..., 1]).astype(int), 0, H_ - 1)
        out = np.maximum(np.maximum(-S[..., 0], S[..., 0] - (W_ - 1)), np.maximum(-S[..., 1], S[..., 1] - (H_ - 1))).clip(0)
        a = (dtD[yi, xi] + out).mean(1)
        b = np.concatenate([seg_dist(Pink, A[k:k + 100], B[k:k + 100]) for k in range(0, len(Q), 100)]).mean(1)
        sc = 0.5 * (a + b)
        for k in np.argsort(sc)[:TOP]: cands.append((sc[k], Q[k], s[k], t[k]))
    cands.sort(key=lambda z: z[0]); cands = cands[:TOP]
    f = lambda y: chamfer(ink, dtD, sv_render(ink.shape, V, E, EN, y))
    ex = sorted(((f(to_y(Q, s, t)), to_y(Q, s, t)) for _, Q, s, t in cands), key=lambda z: z[0])
    starts = []
    for sc, y in ex:
        R = sv_render(ink.shape, V, E, EN, y)
        if all((R ^ R2).sum() > 0.3 * max(R.sum(), 1) for _, _, R2 in starts): starts.append((sc, y, R))
        if len(starts) >= NREF: break
    best = (1e3, None)
    for sc, y, _ in starts:
        o = minimize(f, y, method='Powell', options=dict(maxiter=3000, xtol=1e-3, ftol=1e-4))
        if log: log(f'      start {sc:.2f} -> {o.fun:.2f} px')
        if o.fun < best[0]: best = (o.fun, o.x)
    return best

def members(sym, parent):
    """(V centred, E, EN=None) for the piece, with the parent's hull edges if parent; None if there is no parent."""
    m = M[sym]
    Qs = m.get("Qs") or ([m["Q"]] if m.get("Q") else [])   # Qs: several drawn parents (8-XXVII: triangular and hexagonal prism)
    if parent and not Qs: return None
    P = np.array(m["P"], float); E, _ = hull_edges(P)
    if parent:
        for Q in Qs:
            Q = np.array(Q, float); E2, _ = hull_edges(Q, len(P)); P = np.vstack([P, Q]); E = E + E2
    return P - P.mean(0), E, None

def best_reading(ink, sym, log):
    res = []
    for par in (False, True):
        mm = members(sym, par)
        if mm is None: continue
        px, y = global_fit(ink, *mm, log=log); res.append((px, par, y, mm))
        log(f'    {sym} {"piece + parent" if par else "piece alone"}: {px:.2f} px')
    return min(res, key=lambda z: z[0])

def ovl(ink, mm, y, path):
    V, E, EN = mm; Rr = sv_render(ink.shape, V, E, EN, y)
    im = np.stack([np.where(ink, 160, 255)] * 3, -1).astype(np.uint8); im[Rr] = [200, 0, 0]
    Image.fromarray(im).resize((ink.shape[1] * 2, ink.shape[0] * 2), Image.NEAREST).save(path)

PAGES = {}
def load_ink(r):
    pg = os.path.expanduser(r['page'])
    if pg not in PAGES: PAGES[pg] = np.array(Image.open(pg).convert('L')) < 128
    x0, y0, x1, y1 = r['box']; ink = PAGES[pg][y0:y1, x0:x1].copy()
    for a0, b0, a1, b1 in r.get('mask', []): ink[b0 - y0:b1 - y0, a0 - x0:a1 - x0] = False
    ys, xs = np.nonzero(ink); return ink[ys.min():ys.max() + 1, xs.min():xs.max() + 1]

def run_row(args):
    name, r, OUT = args
    if DEADLINE and time.time() > DEADLINE: return name, None, [f'SKIP {name}: deadline']
    lines = []; log = lines.append; t0 = time.time(); ink = load_ink(r); res = {}
    for tag in ('own', 'wrong'):
        px, par, y, mm = best_reading(ink, r[tag], log); res[tag] = (px, par)
        ovl(ink, mm, y, os.path.join(OUT, f'g-{name}-{tag}-{r[tag]}.png'))
    (po, pa), (pw, pb) = res['own'], res['wrong']
    lines.append(f'ROW {name} [{r["batch"]}] ({ink.shape[1]}x{ink.shape[0]} px): own {r["own"]} {po:.2f} px '
                 f'({"with parent" if pa else "piece alone"}); wrong {r["wrong"]} {pw:.2f} px ({"with parent" if pb else "piece alone"}); '
                 f'margin {pw - po:+.2f} px ({time.time() - t0:.0f} s)')
    return name, dict(own=r['own'], wrong=r['wrong'], own_px=round(po, 3), wrong_px=round(pw, 3), own_parent=pa, wrong_parent=pb,
                      margin=round(pw - po, 3), batch=r['batch'], drawing=r.get('drawing', name)), lines

def recover(n):
    """Synthetic views: a model at a random rotation and scale, all edges drawn 2 px, 1 px jitter of the corners; the search
    must bring the score back to the floor (below 1 px) and the pose within a few px at every corner (or a symmetric copy)."""
    rng = np.random.default_rng(1); syms = [s for s in sorted(M) if s[:2] in ('8-', '9-')]; ok = 0
    for k in range(n):
        sym = syms[rng.integers(len(syms))]; par = bool(M[sym].get('Q')) and rng.random() < 0.5
        V, E, EN = members(sym, par); Q = Rot.random(random_state=int(rng.integers(1e9))).as_matrix()
        s = 120 / np.ptp(V @ Q[:2].T, 0).max(); X = s * (V @ Q[:2].T); X = X - X.min(0) + 4 + rng.normal(0, 1, X.shape)
        shape = (int(X[:, 1].max()) + 6, int(X[:, 0].max()) + 6); ink = edge_raster(shape, X, E)
        px, y = global_fit(ink, V, E)
        Xr = np.exp(y[3]) * (V @ Rot.from_rotvec(y[:3]).as_matrix()[:2].T) + y[4:6]
        dmax = np.linalg.norm(X[:, None] - Xr[None], axis=2).min(1).max()
        good = px < 1.0 and dmax < 4; ok += good
        print(f'RECOVER {k} {sym}{" +parent" if par else ""}: score {px:.2f} px, worst corner {dmax:.1f} px {"ok" if good else "MISSED"}', flush=True)
    print(f'RECOVERED {ok}/{n}'); print('FINAL ok' if ok == n else 'FINAL FAIL')

if __name__ == '__main__':
    if ARGS[0] == '--recover':
        recover(int(ARGS[2])); sys.exit()
    ROWS = json.load(open(ARGS[0])); OUT = ARGS[1]; os.makedirs(OUT, exist_ok=True)
    names = ARGS[2:] or [k for k in ROWS if not k.startswith('_')]
    from multiprocessing import Pool
    done = {}; partial = False
    with Pool(int(os.environ.get('NPROC', 8))) as pool:
        for name, rec, lines in pool.imap_unordered(run_row, [(n, ROWS[n], OUT) for n in names]):
            print('\n'.join(lines), flush=True)
            if rec is None: partial = True; continue
            done[name] = rec; print(f'BEST {name}: own {rec["own_px"]:.2f} wrong {rec["wrong_px"]:.2f}', flush=True)
    json.dump(done, open(os.path.join(OUT, 'results.json'), 'w'), indent=1)
    if partial: print('PARTIAL deadline reached')
    print('FINAL ok' if len(done) == len(names) else 'FINAL FAIL' + (' (PARTIAL)' if partial else ''))
