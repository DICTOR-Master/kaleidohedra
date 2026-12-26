"""Part V drawing recheck (27 Dec 2026): fit each rebuilt enneahedron to Goldberg's drawing (1982, pp. 300-305, scanned at
300 dpi) by searching the viewing direction. For a parallel view along each of N directions (Fibonacci sphere, both senses)
and 24 in-plane turns, our projected edges are scaled and centred onto the ink of his drawing (bounding boxes), and scored by
the mean distance in pixels from our edges to his ink and from his ink to our edges (symmetric chamfer). Reported: the best
direction, its score, and the score of the same piece's best fit to every other drawing on the page (a piece should fit its
own drawing best). Pieces: p5_drawcheck.py (exact, checked there). Usage: p5_drawfit.py PAGE.png CROPS LEANDIR CHALLENGE OUTDIR
CROPS = sym:x0:y0:x1:y1,... in the page's pixels. With Claude (Anthropic)."""
import sys, os, io, contextlib
PAGE, CROPS, LEAN, CHAL, OUTD = sys.argv[1:6]
HERE = os.path.dirname(os.path.abspath(__file__))
src = open(os.path.join(HERE, 'p5_drawcheck.py')).read(); src = src[:src.index("if os.environ.get('ONLY'):")]
G = {'__name__': 'dc', '__file__': os.path.join(HERE, 'p5_drawcheck.py')}
sys.argv = [sys.argv[0], OUTD, LEAN, CHAL]
with contextlib.redirect_stdout(io.StringIO()): exec(compile(src, 'p5_drawcheck.py', 'exec'), G)
import numpy as np
from PIL import Image, ImageDraw
from scipy.ndimage import distance_transform_edt
coords, edges, PIECES, allok = G['coords'], G['edges'], G['PIECES'], G['allok']
page = np.array(Image.open(PAGE).convert('L')) < 128
crops = {}
for c in CROPS.split(','):
    s, *b = c.split(':'); x0, y0, x1, y1 = map(int, b); ink = page[y0:y1, x0:x1]
    ys, xs = np.nonzero(ink); ink = ink[ys.min():ys.max() + 1, xs.min():xs.max() + 1]
    crops[s] = (ink, distance_transform_edt(~ink), np.argwhere(ink)[:, ::-1].astype(float))
def fib(n):
    i = np.arange(n) + 0.5; phi = np.arccos(1 - 2 * i / n); th = np.pi * (1 + 5 ** 0.5) * i
    return np.stack([np.cos(th) * np.sin(phi), np.sin(th) * np.sin(phi), np.cos(phi)], 1)
AFFINE = bool(os.environ.get('AFFINE')); CAND = []
DIRS = fib(int(os.environ.get('NDIR', 1000)))
if os.environ.get('SIDE'):     # views within 25 degrees of the plane z = 0 (side views of a prism with axis z)
    DIRS = DIRS[np.abs(DIRS[:, 2]) < np.sin(np.radians(25))]
TURNS = np.radians(np.arange(0, 360, 15))
def basis(d):
    up = np.array([0, 0, 1.0]) if abs(d[2]) < 0.9 else np.array([0, 1.0, 0])
    x = np.cross(up, d); x /= np.linalg.norm(x); y = np.cross(d, x); return x, y
STRETCH = float(os.environ.get('STRETCH', 1))     # drawing only: scale the third coordinate (prism axis) before projecting
def samples(sym, k=24):
    P, V, H = coords(sym); P = P * np.array([1, 1, STRETCH]); E = edges(V, H); t = np.linspace(0, 1, k)[:, None]
    return np.concatenate([P[i] * (1 - t) + P[j] * t for i, j, f in E]), P
# parents drawn with the piece (his drawings show them): edges added to the fit when WITHPARENT=1
GG = G['G']; GC = GG['G']; hullH, polyF = G['hullH'], G['polyF']
def _par(sym):
    if sym == '9-XIX': H = GC['Ht']
    elif sym == '9-XX': H = GC['H16']
    elif sym in ('9-XXII', '9-XXII-1'): H = hullH(GG['lean_pts']('P5Join.lean', 'p5union0' if sym == '9-XXII' else 'p5union1', hull=True))
    elif sym == '9-XXX': H = GG['_HU']
    elif sym == '9-XXVIII': return PIECES['9-XXIII'][:2]
    elif sym == '9-XXIX': return PIECES['9-XXIV'][:2]
    else: return None
    V = polyF(H); return V, hullH(V)
PARENTS = {s: _par(s) for s in PIECES} if os.environ.get('WITHPARENT') else {}
_coords0 = coords
def coords(sym):          # the piece, and its parent's edges appended (same frame), as one edge set for fitting
    P, V, H = _coords0(sym)
    if not PARENTS.get(sym): return P, V, H
    Vp, Hp = PARENTS[sym]; Vf, Hf, frame, hsq = PIECES[sym]; r3 = 3 ** 0.5; hh = float(hsq) ** 0.5
    Pp = np.array([[float(p[0]) + float(p[1]) / 2, r3 / 2 * float(p[1]), float(p[2])] if frame else [float(p[0]), float(p[1]), float(p[2]) * hh] for p in Vp])
    return np.vstack([P, Pp]), (V, Vp), (H, Hp)
_edges0 = edges
def edges(V, H):
    if isinstance(V, tuple):
        n = len(V[0]); return _edges0(V[0], H[0]) + [(i + n, j + n, f) for i, j, f in _edges0(V[1], H[1])]
    return _edges0(V, H)
def fit(sym, crop, keep=False):
    S, P = samples(sym); ink, dt, inkpts = crop; h, w = ink.shape
    sub = inkpts[np.linspace(0, len(inkpts) - 1, min(400, len(inkpts))).astype(int)]
    best = (1e9, None)
    for d in DIRS:
        bx, by = basis(d); s2 = np.stack([S @ bx, -(S @ by)], 1); p2 = np.stack([P @ bx, -(P @ by)], 1)
        for a in TURNS:
            R = np.array([[np.cos(a), -np.sin(a)], [np.sin(a), np.cos(a)]]); q = p2 @ R.T; sq = s2 @ R.T
            lo, hi = q.min(0), q.max(0); sc = min((w - 1) / max(hi[0] - lo[0], 1e-9), (h - 1) / max(hi[1] - lo[1], 1e-9))
            ext = (hi - lo) * sc; off = (np.array([w - 1, h - 1]) - ext) / 2 - lo * sc
            z = sq * sc + off; zi = np.clip(np.rint(z).astype(int), 0, [w - 1, h - 1])
            a1 = dt[zi[:, 1], zi[:, 0]].mean()
            # ink -> our edges: distance to the nearest sample point (coarse)
            dd = np.sqrt(((sub[:, None, :] - z[None, ::3, :]) ** 2).sum(2)).min(1).mean()
            sc_ = (a1 + dd) / 2 / max(w, h) * 100    # percent of the drawing's size
            if sc_ < best[0]: best = (sc_, (d, a, sc, off))
            if AFFINE: CAND.append((sc_, d, a, sc, off))
    return best
def refine(sym, crop, K=15, it=30):
    """ICP: z (our projected samples) -> nearest ink pixel; least-squares affine map; repeat. Score as in fit."""
    S, P = samples(sym); ink, dt, inkpts = crop; h, w = ink.shape
    from scipy.ndimage import distance_transform_edt as edt
    _, ind = edt(~ink, return_indices=True)
    sub = inkpts[np.linspace(0, len(inkpts) - 1, min(400, len(inkpts))).astype(int)]
    best = (1e9, None)
    for sc0, d, a, sc, off in sorted(CAND, key=lambda c: c[0])[:K]:
        bx, by = basis(d); R = np.array([[np.cos(a), -np.sin(a)], [np.sin(a), np.cos(a)]])
        z0 = np.stack([S @ bx, -(S @ by)], 1) @ R.T; A = np.eye(2) * sc; b = off.copy()
        for _ in range(it):
            z = z0 @ A.T + b; zi = np.clip(np.rint(z).astype(int), 0, [w - 1, h - 1])
            tgt = np.stack([ind[1][zi[:, 1], zi[:, 0]], ind[0][zi[:, 1], zi[:, 0]]], 1).astype(float)
            # ink -> ours: pull from ink points to their nearest sample too
            nn = np.sqrt(((sub[:, None, :] - z[None, :, :]) ** 2).sum(2)).argmin(1)
            X = np.vstack([z0, z0[nn]]); Y = np.vstack([tgt, sub])
            M = np.hstack([X, np.ones((len(X), 1))]); sol = np.linalg.lstsq(M, Y, rcond=None)[0]; A, b = sol[:2].T, sol[2]
        z = z0 @ A.T + b; zi = np.clip(np.rint(z).astype(int), 0, [w - 1, h - 1])
        out = ((z < -4) | (z > np.array([w + 3, h + 3]))).any(axis=1).mean()
        if out > 0.05: continue                                           # fell off the drawing (3 px margin)
        sc_ = (dt[zi[:, 1], zi[:, 0]].mean() + np.sqrt(((sub[:, None, :] - z[None, ::3, :]) ** 2).sum(2)).min(1).mean()) / 2 / max(w, h) * 100
        sv = np.linalg.svd(A, compute_uv=False)
        if sc_ < best[0]: best = (sc_, (d, A @ R, b, sv[1] / sv[0]))      # the turn R folded into the map (render_aff applies no turn)
    return best
def render_aff(sym, crop, prm, path):
    ink = crop[0]; d, A, b, _ = prm; bx, by = basis(d)
    P0, V, H = coords(sym); E = edges(V, H); q = np.stack([P0 @ bx, -(P0 @ by)], 1) @ A.T + b
    im = Image.fromarray(np.where(ink, 160, 255).astype(np.uint8)).convert('RGB'); dr = ImageDraw.Draw(im)
    for i, j, f in E: dr.line([tuple(q[i]), tuple(q[j])], fill=(200, 0, 0), width=2)
    im.save(path)
def render(sym, crop, prm, path):
    S, P = samples(sym); ink = crop[0]; d, a, sc, off = prm; bx, by = basis(d)
    R = np.array([[np.cos(a), -np.sin(a)], [np.sin(a), np.cos(a)]])
    P0, V, H = coords(sym); P0 = P0 * np.array([1, 1, STRETCH]); E = edges(V, H); q = np.stack([P0 @ bx, -(P0 @ by)], 1) @ R.T * sc + off
    im = Image.fromarray(np.where(ink, 160, 255).astype(np.uint8)).convert('RGB'); dr = ImageDraw.Draw(im)
    for i, j, f in E: dr.line([tuple(q[i]), tuple(q[j])], fill=(200, 0, 0), width=2)
    im.save(path)
os.makedirs(OUTD, exist_ok=True)
own = {}
for sym in crops:
    sc_, prm = fit(sym, crops[sym]); own[sym] = sc_
    others = {o: round(fit(sym, crops[o])[0], 2) for o in crops if o != sym} if os.environ.get('CROSS') else {}
    print(sym, 'own drawing: score %.2f' % sc_, 'direction', np.round(prm[0], 3), 'turn %d' % round(np.degrees(prm[1])), ('others ' + str(others)) if others else '', flush=True)
    render(sym, crops[sym], prm, os.path.join(OUTD, f'fit-{sym}.png'))
    if AFFINE:
        CAND.clear(); fit(sym, crops[sym]); sa, pa = refine(sym, crops[sym])
        if pa is not None:
            print(sym, '  affine refinement: score %.2f' % sa, 'axis ratio of the map %.2f' % pa[3], flush=True)
            render_aff(sym, crops[sym], pa, os.path.join(OUTD, f'fitaff-{sym}.png'))
print('FINAL ok' if allok and own else 'FINAL FAIL')
