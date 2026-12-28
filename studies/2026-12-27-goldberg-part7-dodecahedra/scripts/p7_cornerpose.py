"""Part VII (28 Dec 2026): CORNER POSE SOLVER for Goldberg's three-view drawings (generalises the 12-IX method: read the corners from
the views, pair them with the model's corners, solve the orientation; then the chamfer refinement of p7_views.fit takes over).
Why: the recovery test (p7_recover.py) showed that blind starts (fixed, standard, all-orientation sphere) recover 1 of 31 random
drawings; a pose must come from the drawing itself, not from lucky starts.
Steps. (1) Corners: skeleton of the dark pixels, traced into paths between junctions, each path simplified to a polyline
(skimage approximate_polygon), so every drawn corner (junction or bend) becomes a point and every drawn edge a link; corners
closer than MERGE px are merged; at a crossing of two straight lines (views overlap) the line is also followed straight through.
(2) Hypotheses: a drawn corner with two linked corners is paired with a model corner and two of its edge neighbours; the scaled
orthographic projection through three point pairs has a closed form with two answers (the mirror pair, z^2 = d - 2ic below); this is
tried as the top, the front and the side view in turn. (3) The views' known relation (p7_views.views: front = top tilted about its
horizontal image axis by e, same x; side = front turned about its vertical axis by psi, same y) leaves one angle per further view;
each angle is searched on a grid and the free offset is found by voting over drawn corners that share the known coordinate.
(4) Hypotheses are ranked by the number of drawn corners matched in all three views, then by the half-size chamfer score of
p7_views (the same score the fitter uses), and the best go to p7_views.fit (Powell, full size) as starts.
No renderer here: drawing and scoring are Panel6.raster / Panel.score. Use inside p7_recover.py (strategy 'corners'), or
p7_cornerpose.py PAGE.png PANEL MODEL (prints corners and the best fits; not to be used on a real panel before the recovery test
passes). With Claude (Anthropic)."""
import sys, os, numpy as np
if 'Panel6' not in globals() and os.path.exists('p7_fig6_fit.py') and not os.environ.get('CP_SINGLE'):
    _a = sys.argv; sys.argv = [_a[0], _a[1] if len(_a) > 1 else 'p6-06.png', 'none']
    _src = open('p7_fig6_fit.py').read(); exec(_src[:_src.index('res = {}; ok = True')]); sys.argv = _a
from scipy.spatial import cKDTree, ConvexHull
from PIL import Image, ImageDraw
from scipy.optimize import minimize
from scipy.ndimage import distance_transform_edt as edt
from scipy.ndimage import convolve, label
from scipy.spatial.transform import Rotation as Rot
from skimage.morphology import skeletonize
from skimage.measure import approximate_polygon
MERGE = float(os.environ.get('CP_MERGE', 6)); CTOL = float(os.environ.get('CP_TOL', 8))
NB8 = [(-1, -1), (-1, 0), (-1, 1), (0, -1), (0, 1), (1, -1), (1, 0), (1, 1)]

def extract_corners(D, simp=1.5):
    """Drawn corners (n x 2, image x, y) and links (set of index pairs) of a boolean panel."""
    sk = skeletonize(D); H, W = sk.shape
    nb = convolve(sk.astype(int), np.ones((3, 3), int), mode='constant') - 1; nb[~sk] = 0
    node = sk & (nb != 2)
    lab, nn = label(node, structure=np.ones((3, 3)))
    pts = []; links = []; seen = np.zeros_like(sk)
    cid = {}                                       # node label -> corner index
    for l in range(1, nn + 1):
        ys, xs = np.nonzero(lab == l); cid[l] = len(pts); pts.append((xs.mean(), ys.mean()))
    def walk(y, x, py, px):                        # from (py,px) step to (y,x), follow degree-2 pixels until a node pixel
        path = [(py, px)]
        while True:
            path.append((y, x)); seen[y, x] = True
            if node[y, x]: return path, lab[y, x]
            nxt = None
            for dy, dx in NB8:
                yy, xx = y + dy, x + dx
                if 0 <= yy < H and 0 <= xx < W and sk[yy, xx] and (yy, xx) != path[-2] and (not seen[yy, xx] or node[yy, xx]):
                    if (yy, xx) in path[-3:]: continue
                    nxt = (yy, xx); break
            if nxt is None: return path, 0
            y, x = nxt
    def addpath(path, a, b):                       # a, b corner indices (or None); bends become corners
        poly = approximate_polygon(np.array(path, float), simp)
        idx = [a]
        for q in poly[1:-1]: idx.append(len(pts)); pts.append((q[1], q[0]))
        idx.append(b)
        for i, j in zip(idx[:-1], idx[1:]):
            if i is not None and j is not None and i != j: links.append((i, j))
    ny, nx = np.nonzero(node)
    for y, x in zip(ny, nx):
        for dy, dx in NB8:
            yy, xx = y + dy, x + dx
            if 0 <= yy < H and 0 <= xx < W and sk[yy, xx] and not node[yy, xx] and not seen[yy, xx]:
                path, l2 = walk(yy, xx, y, x)
                b = cid[l2] if l2 else len(pts)
                if not l2: pts.append((path[-1][1], path[-1][0]))
                addpath(path, cid[lab[y, x]], b)
    # closed loops with no node at all (a view that is a single polygon)
    ly, lx = np.nonzero(sk & ~seen & ~node)
    for y, x in zip(ly, lx):
        if seen[y, x]: continue
        nbrs = [(y + dy, x + dx) for dy, dx in NB8 if 0 <= y + dy < H and 0 <= x + dx < W and sk[y + dy, x + dx]]
        if not nbrs: continue
        seen[y, x] = True; path, _ = walk(nbrs[0][0], nbrs[0][1], y, x); path.append((y, x))
        a = len(pts); pts.append((x, y)); addpath(path, a, a)
    pts = np.array(pts, float)
    # merge corners closer than MERGE (skeleton junctions split into near pairs)
    par = list(range(len(pts)))
    def f(i):
        while par[i] != i: par[i] = par[par[i]]; i = par[i]
        return i
    for i, j in cKDTree(pts).query_pairs(MERGE): par[f(i)] = f(j)
    roots = sorted({f(i) for i in range(len(pts))}); rid = {r: k for k, r in enumerate(roots)}
    C = np.array([pts[[i for i in range(len(pts)) if f(i) == r]].mean(0) for r in roots])
    L = {tuple(sorted((rid[f(i)], rid[f(j)]))) for i, j in links if rid[f(i)] != rid[f(j)]}
    # drop corners of degree 2 whose two links are straight on (skeleton staircase pixels), joining the links
    nb = {i: set() for i in range(len(C))}
    for i, j in L: nb[i].add(j); nb[j].add(i)
    cs = np.cos(np.radians(6.0)); changed = True
    while changed:
        changed = False
        for i in list(nb):
            if len(nb[i]) != 2: continue
            a, b = nb[i]; d1 = C[i] - C[a]; d2 = C[b] - C[i]
            if d1 @ d2 > cs * np.linalg.norm(d1) * np.linalg.norm(d2):
                nb[a].discard(i); nb[b].discard(i); nb[a].add(b); nb[b].add(a); del nb[i]; changed = True
    keep = sorted(i for i in nb if nb[i]); kid = {i: k for k, i in enumerate(keep)}
    L = {tuple(sorted((kid[i], kid[j]))) for i in keep for j in nb[i]}
    return C[keep], L

def neighbours(C, L, straight_deg=8.0):
    """Linked corners of each corner, plus the corner reached by going straight through a crossing (overlapping views)."""
    nb = {i: set() for i in range(len(C))}
    for i, j in L: nb[i].add(j); nb[j].add(i)
    ext = {i: set(v) for i, v in nb.items()}; cs = np.cos(np.radians(straight_deg))
    for i in nb:
        for j in nb[i]:
            if len(nb[j]) < 4: continue
            d = C[j] - C[i]; d /= np.linalg.norm(d) + 1e-12
            for k in nb[j]:
                if k == i: continue
                e = C[k] - C[j]; e /= np.linalg.norm(e) + 1e-12
                if d @ e > cs: ext[i].add(k)
    return ext

def model_graph(P):
    FL = facelist(P); N = np.array([n for n, f in FL]); E = set(); inc = np.zeros((len(FL), len(P)), bool)
    c0 = P.mean(0)
    for k, (n, f) in enumerate(FL):
        inc[k, f] = True; Q = P[f]; cq = Q.mean(0)
        a = Q[1] - Q[0] if len(Q) > 1 else np.array([1., 0, 0]); a = a - (a @ n) * n; a /= np.linalg.norm(a); b = np.cross(n, a)
        o = np.argsort(np.arctan2((Q - cq) @ b, (Q - cq) @ a)); idx = [f[i] for i in o]
        for i in range(len(idx)): E.add(tuple(sorted((idx[i], idx[(i + 1) % len(idx)]))))
    nb = {i: set() for i in range(len(P))}
    for i, j in E: nb[i].add(j); nb[j].add(i)
    return N, inc, nb

def pose3(A, B, q0, u, v):
    """Scaled orthographic poses M (2x3, rows s*Q0, s*Q1) with M a = u, M b = v, for model edge vectors A, B (K x 3); two answers each."""
    G11 = (A * A).sum(1); G12 = (A * B).sum(1); G22 = (B * B).sum(1); det = G11 * G22 - G12 ** 2
    n = np.cross(A, B); nn = np.linalg.norm(n, axis=1); ok = (nn > 1e-6) & (det > 1e-9)
    n = n / np.maximum(nn, 1e-12)[:, None]
    def inplane(x1, x2):
        al = (G22 * x1 - G12 * x2) / np.where(ok, det, 1); be = (G11 * x2 - G12 * x1) / np.where(ok, det, 1)
        return al[:, None] * A + be[:, None] * B
    p1 = inplane(u[0], v[0]); p2 = inplane(u[1], v[1])
    c = (p1 * p2).sum(1); d = (p2 * p2).sum(1) - (p1 * p1).sum(1)
    z = np.sqrt(d - 2j * c)                       # (g1 + i g2)^2 = d - 2ic  <=>  g1^2 - g2^2 = d, g1 g2 = -c
    out = []
    for sg in (1, -1):
        g1, g2 = sg * z.real, sg * z.imag
        m1 = p1 + g1[:, None] * n; m2 = p2 + g2[:, None] * n
        s = np.linalg.norm(m1, axis=1); s2 = np.linalg.norm(m2, axis=1)
        good = ok & (np.abs(s - s2) < 1e-6 * np.maximum(s, 1)) & (s > 1e-9)
        Q0 = m1 / np.maximum(s, 1e-12)[:, None]; Q1 = m2 / np.maximum(s, 1e-12)[:, None]
        out.append((Q0, Q1, np.cross(Q0, Q1), s, good))
    return out

def matched(X, tree, tol, excl=None):
    """Drawn corners matched by the points X within tol, not counting those already taken by another view (excl: bool mask)."""
    if len(X) == 0: return 0, tol, np.zeros(tree.n, bool)
    d, j = tree.query(X, distance_upper_bound=tol); f = np.isfinite(d)
    if excl is not None: f[f] = ~excl[j[f]]
    S = np.zeros(tree.n, bool); S[j[f]] = True; return int(S.sum()), (d[f].mean() if f.any() else tol), S

def vote(X, known, C, tree, tol, excl=None):
    """Coordinate `known` of X is fixed; find the offset of the other coordinate that matches most corners."""
    k = known; o = 1 - k
    i, j = np.nonzero(np.abs(X[:, None, k] - C[None, :, k]) < tol)
    if excl is not None: keep_ = ~excl[j]; i, j = i[keep_], j[keep_]
    if len(i) == 0: return 0, tol, 0.0, np.zeros(len(C), bool)
    off = np.sort(C[j, o] - X[i, o]); hi = np.searchsorted(off, off + tol); cnt = hi - np.arange(len(off))
    best = (0, tol, 0.0, np.zeros(len(C), bool))
    for st in np.argsort(-cnt)[:2]:
        ofs = off[st:hi[st]].mean(); Y = X.copy(); Y[:, o] += ofs
        m, md, S = matched(Y, tree, tol, excl)
        if (m, -md) > (best[0], -best[1]): best = (m, md, ofs, S)
    return best

def frames(kind, Q, a1, a2):
    """Top-view rotation R, tilt e, turn psi from the rotation Q of the view `kind` and the two free angles."""
    if kind == 'top': return Q, a1, a2
    if kind == 'front':
        e = a1; F0, F1, F2 = Q
        return np.array([F0, np.sin(e) * F1 - np.cos(e) * F2, np.cos(e) * F1 + np.sin(e) * F2]), e, a2
    psi = a2; S0, S1, S2 = Q; F = np.array([np.cos(psi) * S0 - np.sin(psi) * S2, S1, np.sin(psi) * S0 + np.cos(psi) * S2])
    return frames('front', F, a1, None)[0], a1, psi

def project(P, N, inc, Q):
    vis = inc[(N @ Q[2]) < -1e-9].any(0)
    return P[vis] @ Q[:2].T

EGRID = np.linspace(0.0, np.pi, 91); PGRID = np.linspace(-np.pi, np.pi, 180, endpoint=False)

def complete(P, N, inc, C, tree, kind, Q, s, t, tol, own):
    """Search the other two views' angles and offsets for one hypothesis; returns (matches, mean dist, x)."""
    if kind == 'top':
        R = Q; tx, ty = t; best = None
        for e in EGRID:
            F, _ = views(R, e, 0.0); X = s * project(P, N, inc, F); X[:, 0] += tx
            m, md, fy, S_ = vote(X, 0, C, tree, tol, own)
            if best is None or (m, -md) > (best[0], -best[1]): best = (m, md, e, fy, S_)
        m1, md1, e, fy, S1 = best; best = None; ex = own | S1
        for psi in PGRID:
            _, S = views(R, e, psi); X = s * project(P, N, inc, S); X[:, 1] += fy
            m, md, sx, _ = vote(X, 1, C, tree, tol, ex)
            if best is None or (m, -md) > (best[0], -best[1]): best = (m, md, psi, sx)
        m2, md2, psi, sx = best
        return m1 + m2, (md1 + md2) / 2, R, e, psi, (tx, ty, fy, sx)
    if kind == 'front':
        tx, fy = t; best = None
        for e in EGRID:
            R = frames('front', Q, e, None)[0]; X = s * project(P, N, inc, R); X[:, 0] += tx
            m, md, ty, S_ = vote(X, 0, C, tree, tol, own)
            if best is None or (m, -md) > (best[0], -best[1]): best = (m, md, e, ty, S_)
        m1, md1, e, ty, S1 = best; ex = own | S1; R = frames('front', Q, e, None)[0]; best = None
        for psi in PGRID:
            _, S = views(R, e, psi); X = s * project(P, N, inc, S); X[:, 1] += fy
            m, md, sx, _ = vote(X, 1, C, tree, tol, ex)
            if best is None or (m, -md) > (best[0], -best[1]): best = (m, md, psi, sx)
        m2, md2, psi, sx = best
        return m1 + m2, (md1 + md2) / 2, R, e, psi, (tx, ty, fy, sx)
    sx, fy = t; best = None                       # side: psi gives the front frame (same y), then e gives the top (same x)
    for psi in PGRID:
        S0, S1, S2 = Q; F = np.array([np.cos(psi) * S0 - np.sin(psi) * S2, S1, np.sin(psi) * S0 + np.cos(psi) * S2])
        X = s * project(P, N, inc, F); X[:, 1] += fy
        m, md, tx, S_ = vote(X, 1, C, tree, tol, own)
        if best is None or (m, -md) > (best[0], -best[1]): best = (m, md, psi, tx, F, S_)
    m1, md1, psi, tx, F, S1 = best; best = None; ex = own | S1
    for e in EGRID:
        R = frames('front', F, e, None)[0]; X = s * project(P, N, inc, R); X[:, 0] += tx
        m, md, ty, _ = vote(X, 0, C, tree, tol, ex)
        if best is None or (m, -md) > (best[0], -best[1]): best = (m, md, e, ty)
    m2, md2, e, ty = best; R = frames('front', F, e, None)[0]
    return m1 + m2, (md1 + md2) / 2, R, e, psi, (tx, ty, fy, sx)

def tox(R, e, psi, s, tx, ty, fy, sx):
    g_, b_, a_ = Rot.from_matrix(R).as_euler('ZYZ')
    return np.array([a_, b_, g_, e, psi, s, tx, ty, fy, sx, 0.0])

def corner_starts(pan, P, C=None, L=None, nhyp=None, nout=None, tol=None, smin=None, smax=None, log=None):
    """Pose starts (half-size chamfer score, x) for corner array P on panel pan, best first."""
    tol = tol or CTOL; nhyp = nhyp or int(os.environ.get('CP_NHYP', 60)); nout = nout or int(os.environ.get('CP_NOUT', 40))
    H_, W_ = pan.D.shape; smin = smin or W_ / 40.0; smax = smax or 1.5 * W_
    if C is None: C, L = extract_corners(pan.D)
    if len(C) < 3: return []
    tree = cKDTree(C); ext = neighbours(C, L); N, inc, mnb = model_graph(P)
    mt = [(i, j, k) for i in mnb for j in mnb[i] for k in mnb[i] if j < k]
    if not mt: return []
    I, J, K = (np.array(z) for z in zip(*mt)); A = P[J] - P[I]; B = P[K] - P[I]
    hyps = []; nC = len(C)
    for c in range(len(C)):
        for a in ext[c]:
            for b in ext[c]:
                if a == b: continue
                u = C[a] - C[c]; v = C[b] - C[c]
                if abs(u[0] * v[1] - u[1] * v[0]) < 0.05 * np.linalg.norm(u) * np.linalg.norm(v): continue
                for Q0, Q1, Q2, s, good in pose3(A, B, C[c], u, v):
                    hs = np.nonzero(good & (s > smin) & (s < smax))[0]
                    if not len(hs): continue
                    Qh = np.stack([Q0[hs], Q1[hs], Q2[hs]], 1); sh = s[hs]          # all hypotheses of this triple at once
                    th = C[c] - sh[:, None] * np.einsum('hij,hj->hi', Qh[:, :2], P[I[hs]])
                    vis = (inc.T.astype(float) @ ((N @ Qh[:, 2].T) < -1e-9).astype(float)) > 0      # V x h
                    X = sh[:, None, None] * np.einsum('hij,vj->hvi', Qh[:, :2], P) + th[:, None, :]
                    d, j = tree.query(X.reshape(-1, 2), distance_upper_bound=tol)
                    ok_ = np.isfinite(d) & vis.T.reshape(-1); hh = np.repeat(np.arange(len(hs)), len(P))
                    key = np.unique(hh[ok_] * nC + j[ok_]); m = np.bincount(key // nC, minlength=len(hs))
                    dsum = np.bincount(hh[ok_], d[ok_], minlength=len(hs)); dn = np.bincount(hh[ok_], minlength=len(hs))
                    md = np.where(dn > 0, dsum / np.maximum(dn, 1), tol)
                    for q in range(len(hs)): hyps.append((int(m[q]), -md[q], c, Qh[q], sh[q], th[q], None))
    hyps.sort(key=lambda z: (z[0], z[1]), reverse=True)
    uniq = []                                      # the same pose is found from many corner triples: keep one of each
    for hy in hyps:
        if len(uniq) >= nhyp: break
        if any(abs(hy[4] / u[4] - 1) < 0.05 and np.abs(hy[5] - u[5]).max() < tol and np.abs(hy[3] - u[3]).max() < 0.1 for u in uniq): continue
        uniq.append(hy)
    out = []
    for m0, nmd, c, Q, s, t, S0 in uniq:
        S0 = matched(s * project(P, N, inc, Q) + t, tree, tol)[2]
        for kind in ('top', 'front', 'side'):
            m, md, R, e, psi, (tx, ty, fy, sx) = complete(P, N, inc, C, tree, kind, Q, s, t, tol, S0)
            out.append((m0 + m, -(md - nmd) / 2, tox(R, e, psi, s, tx, ty, fy, sx)))
    out.sort(key=lambda z: (z[0], z[1]), reverse=True)
    res = []
    for m, nmd, x in out[:nout]:
        res.append((pan.score(P, x, half=True), x))
    res.sort(key=lambda z: z[0])
    if log: log(f'  corners {len(C)}, own-view hypotheses {len(hyps)}, best matches {out[0][0] if out else 0}, best half score {res[0][0] if res else -1:.2f}')
    return res

def corner_lsq(pan, C, mk, p, x, pb, tol=None):
    """Shape and pose together by least squares on corner distances (all three views): each drawn corner to the nearest drawn
    model corner, each seen model corner inside the panel to the nearest drawn corner; robust loss (soft L1, scale tol / 2).
    The same parameters as the fitter (shape, rotation, tilt, turn, scale, offsets); used only to bring a start closer."""
    from scipy.optimize import least_squares
    tol = tol or CTOL; tree = cKDTree(C); H_, W_ = pan.D.shape; npar = len(p); R0 = rotm(*x[:3])
    try: nv = len(mk(tuple(p)))
    except Exception: return p, x
    def unpack(z):
        R = Rot.from_rotvec(z[npar:npar + 3]).as_matrix(); return tuple(z[:npar]), R, z[npar + 3:]
    def res(z):
        pp, R, (e, psi, s, tx, ty, fy, sx) = unpack(z)
        try: P = mk(pp); FL = facelist(P)
        except Exception: return np.full(2 * len(C) + 3 * nv, 50.0)
        N = np.array([n for n, f in FL]); inc = np.zeros((len(FL), len(P)), bool)
        for k_, (n, f) in enumerate(FL): inc[k_, f] = True
        F, S = views(R, e, psi)
        Y = np.vstack([s * project(P, N, inc, R) + [tx, ty], s * project(P, N, inc, F) + [tx, fy], s * project(P, N, inc, S) + [sx, fy]])
        r1 = np.sqrt(((C[:, None, :] - Y[None]) ** 2).sum(2)).min(1) if len(Y) else np.full(len(C), 50.0)
        d2, _ = tree.query(Y); inside = (Y[:, 0] > 0) & (Y[:, 0] < W_) & (Y[:, 1] > 0) & (Y[:, 1] < H_)
        r2 = np.zeros(3 * nv); m = min(len(Y), 3 * nv); r2[:m] = (d2 * inside)[:m]
        return np.r_[r1, r2]
    z0 = np.r_[p, Rot.from_matrix(R0).as_rotvec(), x[3:10]]
    lo = np.r_[[l for l, h in pb], [-np.inf] * 10]; hi = np.r_[[h for l, h in pb], [np.inf] * 10]
    z0 = np.clip(z0, lo + 1e-6, hi - 1e-6)
    try: o = least_squares(res, z0, bounds=(lo, hi), loss='soft_l1', f_scale=tol / 2, max_nfev=int(os.environ.get('CP_LSQ_NFEV', 60)) * len(z0))
    except Exception: return p, x
    pp, R, rest = unpack(o.x)
    return pp, tox(R, *rest)

def corner_fit(pan, mk, ps, pb, keep=4, log=None):
    """Corner starts for every shape start; each start brought closer by corner least squares (shape and pose together); the best
    shapes found go round again (new corner starts for the moved shape); then p7_views.fit (Powell on the full-size chamfer, the
    fitter's own score) from the `keep` best (shape, pose) pairs. CP_NSHAPE=n adds n shape starts from a fixed Halton design over
    the parameter box (5%-95% of each range; the same for every drawing)."""
    C, L = extract_corners(pan.D); cand = []
    nref = int(os.environ.get('CP_NREF', 6)); rounds = int(os.environ.get('CP_ROUNDS', 3)); nsh = int(os.environ.get('CP_NSHAPE', 0))
    shapes = [tuple(p) for p in ps]
    if nsh:
        from scipy.stats import qmc
        lo = np.array([l for l, h in pb]); hi = np.array([h for l, h in pb])
        shapes += [tuple(lo + (0.05 + 0.9 * u) * (hi - lo)) for u in qmc.Halton(len(pb), scramble=False).random(nsh + 1)[1:]]
    def one(p, n):
        try: P = mk(p)
        except Exception: return []
        here = []
        for sc, x in corner_starts(pan, P, C, L)[:n]:
            here.append((sc, tuple(p), x))
            if os.environ.get('CP_LSQ', '1') == '1':
                p2, x2 = corner_lsq(pan, C, mk, p, x, pb)
                try: here.append((pan.score(mk(p2), x2, half=True), tuple(p2), x2))
                except Exception: pass
        return here
    done = set()
    for k_, p in enumerate(shapes): cand += one(p, nref if k_ < len(ps) else 2); done.add(p)
    for rnd in range(1, rounds):
        cand.sort(key=lambda z: z[0]); nxt = []
        for sc, p, x in cand:
            if p not in done and p not in nxt: nxt.append(p)
            if len(nxt) == 3: break
        for p in nxt: cand += one(p, nref); done.add(p)
        if log and cand: log(f'  shape round {rnd + 1}: best start {min(c[0] for c in cand):.2f} px at half size')
    cand.sort(key=lambda z: z[0]); best = None; npar = len(ps[0])
    if log and cand: log(f'  best start after corner least squares: {cand[0][0]:.2f} px at half size, shape {np.round(cand[0][1], 3)}')
    for sc, p, x in cand[:keep]:
        b, npar = fit(pan, mk, [p], [tuple(x)], pb, keep=1, log=log or (lambda m: None))
        if best is None or b.fun < best.fun: best = b
    return best, npar

# ---- single view (Part VI drawings: one parallel view each; 29 Dec scope addition) ----
# A single parallel view is a scaled orthographic projection: three corner pairs fix it (pose3), no view relation needed.
# Model: corners V (n x 3), edges E [(i, j)], and for opaque drawings the two faces' outward normals of each edge (EN, list of
# (n1, n2)); an edge is drawn when one of its faces looks back at the viewer (n . Q[2] < 0, the p7_views convention).
def edge_raster(shape, X, E, w=2):
    im = Image.new('L', (shape[1], shape[0]), 0); dr = ImageDraw.Draw(im)
    for i, j in E: dr.line([tuple(X[i]), tuple(X[j])], fill=255, width=w)
    return np.array(im) > 0
def chamfer(D, dtD, Rr):
    if Rr.sum() < 30: return 1e3
    return 0.5 * (dtD[Rr].mean() + edt(~Rr)[D].mean())
def seen_edges(E, EN, Q):
    if EN is None: return list(E)
    return [e for e, (n1, n2) in zip(E, EN) if min(n1 @ Q[2], n2 @ Q[2]) < -1e-9]
def sv_render(shape, V, E, EN, y):
    Q = Rot.from_rotvec(y[:3]).as_matrix(); X = np.exp(y[3]) * (V @ Q[:2].T) + y[4:6]
    return edge_raster(shape, X, seen_edges(E, EN, Q))
def single_view_starts(D, V, E, EN=None, C=None, L=None, nhyp=None, nout=None, tol=None):
    """Poses y = (rotation vector, log scale, tx, ty) of model (V, E) on drawing D, scored by chamfer (px), best first."""
    tol = tol or CTOL; nout = nout or int(os.environ.get('CP_NOUT', 40)); H_, W_ = D.shape
    if C is None: C, L = extract_corners(D)
    if len(C) < 3: return []
    tree = cKDTree(C); ext = neighbours(C, L); dtD = edt(~D)
    mnb = {i: set() for i in range(len(V))}
    for i, j in E: mnb[i].add(j); mnb[j].add(i)
    mt = [(i, j, k) for i in mnb for j in mnb[i] for k in mnb[i] if j < k]
    I, J, K = (np.array(z) for z in zip(*mt)); A = V[J] - V[I]; B = V[K] - V[I]
    diam = np.ptp(V, 0).max(); smin, smax = 0.2 * max(H_, W_) / diam, 3.0 * max(H_, W_) / diam
    hyps = []
    for c in range(len(C)):
        for a in ext[c]:
            for b in ext[c]:
                if a == b: continue
                u = C[a] - C[c]; v = C[b] - C[c]
                if abs(u[0] * v[1] - u[1] * v[0]) < 0.05 * np.linalg.norm(u) * np.linalg.norm(v): continue
                for Q0, Q1, Q2, s, good in pose3(A, B, C[c], u, v):
                    for h in np.nonzero(good & (s > smin) & (s < smax))[0]:
                        Q = np.array([Q0[h], Q1[h], Q2[h]]); t = C[c] - s[h] * (Q[:2] @ V[I[h]])
                        Es = seen_edges(E, EN, Q); vis = sorted({k for e in Es for k in e})
                        X = s[h] * (V[vis] @ Q[:2].T) + t
                        m, md, _ = matched(X, tree, tol)
                        inside = ((X > -tol) & (X < np.array([W_, H_]) + tol)).all(1).mean()
                        hyps.append((m * inside, -md, Q, s[h], t))
    hyps.sort(key=lambda z: (z[0], z[1]), reverse=True)
    out = []
    for m, nmd, Q, s, t in hyps[:nout]:
        y = np.r_[Rot.from_matrix(Q).as_rotvec(), np.log(s), t]
        out.append((chamfer(D, dtD, sv_render(D.shape, V, E, EN, y)), y))
    out.sort(key=lambda z: z[0]); return out
def single_view_fit(D, V, E, EN=None, starts=None, keep=4, maxiter=3000):
    """Corner starts (or given starts), then Powell on the full-size chamfer from the `keep` best. Returns (px, y)."""
    dtD = edt(~D); st = single_view_starts(D, V, E, EN) if starts is None else starts
    best = (1e3, None)
    for sc0, y0 in st[:keep]:
        o = minimize(lambda y: chamfer(D, dtD, sv_render(D.shape, V, E, EN, y)), y0, method='Powell',
                     options=dict(maxiter=maxiter, xtol=1e-3, ftol=1e-4))
        if o.fun < best[0]: best = (o.fun, o.x)
    return best

if __name__ == '__main__' and len(sys.argv) > 3 and 'single_view_fit' in globals() and not os.environ.get('CP_SINGLE') and os.path.basename(sys.argv[0]) == 'p7_cornerpose.py':
    name, mname = sys.argv[2], sys.argv[3]
    x0, y0, x1, y1 = (int(v * K) for v in BOX[name]); D = PAGE[y0:y1, x0:x1]; D = D[:D.shape[0] // 2 * 2, :D.shape[1] // 2 * 2]
    pan = Panel6(D, hidden=False); C, L = extract_corners(D); print(f'{name}: {len(C)} corners, {len(L)} links')
    mk, ps, pb = MODELS[mname]; best, npar = corner_fit(pan, mk, ps, pb, log=print)
    print(f'{name} with {mname}: {best.fun:.2f} px, params {np.round(best.x[:npar], 4)}')
