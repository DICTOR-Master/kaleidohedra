"""Part VII (28 Dec 2026): 3D CORNER RECONSTRUCTION for Goldberg's three-view drawings (strategy 'c3d' of p7_recover.py).
Why: the corner pose solver (p7_cornerpose.py) recovers one-parameter models, but not the five-parameter cells 12-V and 12-VII: it
pairs drawn corners with corners of a START shape, and when the start shape is far from the drawn one no pose matches enough corners.
This method reads the drawn solid in 3D first (as was done by hand for 12-IX, README Step 10) and brings in the model's shape only
through an affine relaxation, so the correspondence no longer needs a start shape close to the drawn one.
Steps. (1) Corners and links of the drawing: p7_cornerpose.extract_corners. (2) The views' known relation (p7_views.views: front =
top tilted about x by e, same image x; side = front turned about the vertical by psi, same image y) gives, for a corner seen in all
three views, top (xt, yt), front (xt, yf), side (xs, yf), and ONE linear relation between them,
    cos e cos psi xt - sin psi yt + sin e sin psi yf - cos e xs + K = 0          (exact, derived from p7_views.views),
so (e, psi, K) are found by voting over all candidate triples (top x = front x, front y = side y, within C3_TOL px) on a 1-degree
grid, then refined by least squares on the triples accepted one-to-one (each drawn corner used once, in one view only). Corners
hidden in a view, merged or at line ends are simply not in a triple. The best C3_NH hypotheses and their depth mirrors are kept.
(3) Each accepted triple gives a 3D corner (top-view frame, pixel units; depth from the front and side rows by least squares); every
other drawn corner is a single-view corner of the view whose part of the drawing it lies in (T-junctions dropped).
(4) Correspondence: four 3D corners spanning a tetrahedron are paired with every ordered 4-tuple of model corners; each pairing fixes
an affine map of a shape start onto them (the shape relaxed to an affine image of the start; proper, bounded anisotropy) which
predicts every model corner in every view; it is scored by the drawn corners it explains. Tetrahedra are drawn at random (fixed seed),
since a false triple spoils any tetrahedron that contains it. The best pairings are completed by nearest predicted corners.
(5) Each completed map is ranked by a linear least-squares fit (affine shape, exact view relation, best over the shape starts); the
best go to the exact model: shape, rotation, scale, offsets, e and psi by least squares on the paired corners in their views.
(6) The resulting (shape, pose) starts are ranked by the fitter's half-size chamfer and handed to p7_views.fit as before.
No parameter is added to any model; the same 1.5 px recovery threshold. hpoly is replaced by a version that returns the same corners
deduplicated and in a fixed order (sorted by the set of planes through each corner), so that corner k is the same corner for every
shape. With Claude (Anthropic)."""
import os, numpy as np, itertools
from scipy.spatial import cKDTree
from scipy.optimize import least_squares
TOL3 = float(os.environ.get('C3_TOL', 4.0))

_hpoly_orig = hpoly
def hpoly(H):              # same solid as p7_fig6_fit.hpoly; corners deduplicated, ordered by the planes through them
    V = _hpoly_orig(H)
    A = np.array([[float(v) for v in n] for n, d in H]); b = np.array([float(d) for n, d in H])
    sc = max(1.0, np.abs(V).max()); act = np.abs(V @ A.T - b) < 1e-7 * sc
    keys = {}
    for v, a in zip(V, act):
        k = tuple(np.nonzero(a)[0]); keys.setdefault(k, v)
    # corners where 4+ planes meet can be split by qhull into near copies with different 3-plane keys: merge by position
    out = []
    for k in sorted(keys):
        v = keys[k]
        if not any(np.abs(v - w).max() < 1e-7 * sc for w in out): out.append(v)
    return np.array(out)

def c3_triples(C, tol=TOL3):
    """Candidate (t, f, s) index triples: |xt - xf| < tol, |yf - ys| < tol, three different corners."""
    T = []
    for f in range(len(C)):
        ts = np.nonzero(np.abs(C[:, 0] - C[f, 0]) < tol)[0]; ss = np.nonzero(np.abs(C[:, 1] - C[f, 1]) < tol)[0]
        for t in ts:
            if t == f: continue
            for s in ss:
                if s != f and s != t: T.append((t, f, s))
    return np.array(T, int).reshape(-1, 3)

def _nvec(e, psi):
    return np.stack(np.broadcast_arrays(np.cos(e) * np.cos(psi), -np.sin(psi), np.sin(e) * np.sin(psi), -np.cos(e)), -1)

def c3_accept(C, T, e, psi, K, tol=TOL3):
    """One-to-one triples consistent with (e, psi, K): smallest residual first, each corner in one role only."""
    v = np.c_[C[T[:, 0], 0], C[T[:, 0], 1], C[T[:, 1], 1], C[T[:, 2], 0]]; n = _nvec(e, psi)
    r = np.abs(v @ n + K) / np.linalg.norm(n); ok = np.nonzero(r < tol)[0]; used = set(); acc = []
    for i in ok[np.argsort(r[ok])]:
        t, f, s = T[i]
        if t in used or f in used or s in used: continue
        used.update((t, f, s)); acc.append(i)
    return np.array(acc, int)

def c3_views(C, T, tol=TOL3, nh=None):
    """(count, e, psi, K, accepted triple rows) hypotheses, best first; each hypothesis and its depth mirror (pi - e, -psi)."""
    nh = nh or int(os.environ.get('C3_NH', 2))
    if len(T) < 4: return []
    v = np.c_[C[T[:, 0], 0], C[T[:, 0], 1], C[T[:, 1], 1], C[T[:, 2], 0]]
    EG = np.radians(np.arange(0, 181)); PG = np.radians(np.arange(-180, 180)); cells = []
    for i0 in range(0, len(EG), 15):
        e = EG[i0:i0 + 15, None]; n = _nvec(e, PG[None, :]); nn = np.linalg.norm(n, axis=-1)
        r = (n @ v.T) / nn[..., None]                                   # E x P x M, residual up to the offset K
        # no depth in the relation when the side view is the front view again (sin psi ~ 0) or n ~ 0: such cells are not used
        bad = ((nn < 0.5) | (np.abs(np.sin(PG))[None, :] < 0.2)).ravel(); r[bad.reshape(r.shape[:2])] = 0.0
        for sh in (0.0, 0.5):
            b = np.floor(r / (2 * tol) + sh).astype(np.int64); bmin = b.min(); b -= bmin; nb = int(b.max()) + 1
            g = np.arange(r.shape[0] * r.shape[1]).reshape(r.shape[:2])[..., None]
            cnt = np.bincount((g * nb + b).ravel(), minlength=g.size * nb).reshape(-1, nb)
            top = cnt.max(1); arg = cnt.argmax(1); top[bad] = 0
            for gi in np.argsort(-top)[:40]:
                ie, ip = divmod(gi, len(PG)); K = -((arg[gi] + bmin - sh + 0.5) * 2 * tol) * nn[ie, ip]
                cells.append((int(top[gi]), float(EG[i0 + ie]), float(PG[ip]), float(K)))
    cells.sort(key=lambda z: -z[0]); hyps = []
    for _, e, psi, K in cells[:200]:
        acc = c3_accept(C, T, e, psi, K, tol)
        if len(acc) < 4: continue
        def res(z):
            n = _nvec(z[0], z[1]); return (v[acc] @ n + z[2]) / np.linalg.norm(n)
        z = least_squares(res, [e, psi, K], loss='soft_l1', f_scale=tol / 2).x
        acc = c3_accept(C, T, z[0], z[1], z[2], tol)
        hyps.append((len(acc), z[0], (z[1] + np.pi) % (2 * np.pi) - np.pi, z[2], acc))
    hyps.sort(key=lambda h: -h[0]); out = []
    for h in hyps:
        if any(abs(h[1] - o[1]) < 0.05 and abs(np.angle(np.exp(1j * (h[2] - o[2])))) < 0.05 for o in out): continue
        out.append(h)
        mz = (h[0], np.pi - h[1], (-h[2] + np.pi) % (2 * np.pi) - np.pi, -h[3], h[4])     # same relation, depth reversed
        out.append(mz)
        if len(out) >= 2 * nh: break
    return out

def c3_points(C, T, acc, e, psi):
    """3D corners (top-view frame, px; depth up to a constant) of the accepted triples."""
    t, f, s = T[acc].T; A = 0.5 * (C[t, 0] + C[f, 0]); B = C[t, 1]
    c1 = C[f, 1] - np.sin(e) * B; c2 = C[s, 0] - np.cos(psi) * A + np.sin(psi) * np.cos(e) * B; sg = np.sin(psi) * np.sin(e); n = len(acc)
    M = np.zeros((2 * n, n + 1)); rhs = np.r_[c1, c2]
    M[np.arange(n), np.arange(n)] = np.cos(e); M[n + np.arange(n), np.arange(n)] = sg; M[n:, n] = -1.0
    z = np.linalg.lstsq(M, rhs, rcond=None)[0]
    return np.c_[A, B, z[:n]]

def c3_tjunctions(C, L, deg=5.0):
    """Drop T-junctions (a line ending where it passes behind a face): a corner of degree 3 with two links straight on is replaced by
    one link between those two; the stub is dropped. Returns the new link set and the dropped corners."""
    nb = {i: set() for i in range(len(C))}
    for i, j in L: nb[i].add(j); nb[j].add(i)
    cs = np.cos(np.radians(deg)); drop = set()
    for i in range(len(C)):
        if len(nb[i]) != 3: continue
        for a, b in itertools.combinations(nb[i], 2):
            d1 = C[i] - C[a]; d2 = C[b] - C[i]
            if d1 @ d2 > cs * np.linalg.norm(d1) * np.linalg.norm(d2):
                (c,) = nb[i] - {a, b}
                for w in (a, b, c): nb[w].discard(i)
                nb[a].add(b); nb[b].add(a); nb[i] = set(); drop.add(i); break
    return {tuple(sorted((i, j))) for i in nb for j in nb[i]}, drop

def c3_nodes(C, L, T, acc):
    """Unified corner graph of the three views. Nodes: one per accepted triple (the same corner in all three views) and one per
    other drawn corner, labelled with its view (the connected component of the drawing holding that view's triple corners; a
    corner in no such component is left out). Edges: the drawn links. Returns (nodes [(kind, {view: corner})], edges set)."""
    L2, drop = c3_tjunctions(C, L)
    par = list(range(len(C)))
    def f(i):
        while par[i] != i: par[i] = par[par[i]]; i = par[i]
        return i
    for i, j in L2: par[f(i)] = f(j)
    role = {}
    for k, a in enumerate(acc):
        for v in range(3): role[T[a][v]] = (k, v)
    compview = {}
    for c, (k, v) in role.items(): compview.setdefault(f(c), []).append(v)
    compview = {r: max(set(vs), key=vs.count) for r, vs in compview.items()}
    nodes = [('3', {v: T[a][v] for v in range(3)}) for a in acc]; cn = {}
    for c, (k, v) in role.items(): cn[c] = k
    for c in range(len(C)):
        if c in role or c in drop or f(c) not in compview: continue
        cn[c] = len(nodes); nodes.append(('1', {compview[f(c)]: c}))
    E = {tuple(sorted((cn[i], cn[j]))) for i, j in L2 if i in cn and j in cn and cn[i] != cn[j]}
    return nodes, E

def c3_corr(nodes, Y, C, SP, e, psi, tol=None):
    """Corner correspondence by exhaustive matching. Four triple corners spanning the largest tetrahedron are paired with every
    ordered 4-tuple of model corners; each pairing fixes an affine map of each shape start onto the 3D corners (the shape relaxed to
    an affine image: proper, singular values within a factor C3_ANISO); the map predicts every model corner in 3D and in each view
    and is scored by the drawn corners it explains: every drawn corner outside the tetrahedron, triple corners included, counts 1
    when a predicted model corner lies within tol of it in its own view (so a false triple costs nothing more than its corners). C3_NSUB tetrahedra are tried (random among the not-too-flat ones, fixed seed), each with the first C3_NSCREEN shape
    starts. Returns maps node -> model corner, best first."""
    tol = tol or 3 * TOL3; nT = len(Y); n0 = len(SP[0]) if SP else 0
    if nT < 4 or not n0: return []
    aniso = float(os.environ.get('C3_ANISO', 4.0)); ntop = int(os.environ.get('C3_NTOP', 60))
    ce, se, cp, sp = np.cos(e), np.sin(e), np.cos(psi), np.sin(psi)
    F1f = np.array([0, se, ce]); S0f = np.array([cp, -sp * ce, sp * se])
    tri = [u for u in range(len(nodes)) if nodes[u][0] == '3']
    yf = np.array([C[nodes[u][1][1]][1] for u in tri]); xs = np.array([C[nodes[u][1][2]][0] for u in tri])
    kf = np.median(yf - Y @ F1f); ks = np.median(xs - Y @ S0f)
    VW = [(np.array([[1, 0, 0], [0, 1, 0]], float), np.zeros(2)), (np.array([[1, 0, 0], F1f]), np.array([0, kf])),
          (np.array([S0f, F1f]), np.array([ks, kf]))]
    subs = list(itertools.combinations(range(nT), 4)); vol = np.array([abs(np.linalg.det(Y[list(q[1:])] - Y[q[0]])) for q in subs])
    good = [subs[i] for i in np.nonzero(vol >= 0.02 * vol.max())[0]]; nsub = int(os.environ.get('C3_NSUB', 24))
    # a false triple (three corners of different solid corners that happen to satisfy the views' relation) spoils any tetrahedron
    # it is in, so tetrahedra are drawn at random (fixed seed) among those not too flat, plus the largest one
    chosen = [subs[int(vol.argmax())]] + [good[i] for i in np.random.default_rng(0).permutation(len(good))[:nsub - 1] if good[i] != subs[int(vol.argmax())]]
    SPs = SP[:int(os.environ.get('C3_NSCREEN', 8))]
    tup = np.array([t for t in itertools.permutations(range(n0), 4)]); top = []
    for q in chosen:
        Yq = Y[list(q)]
        sing = [[((u, v), C[cc]) for u in range(len(nodes)) if u not in q for w, cc in nodes[u][1].items() if w == v] for v in range(3)]
        for si, P in enumerate(SPs):
            Ph = np.c_[P, np.ones(n0)]
            for b0 in range(0, len(tup), 20000):
                tb = tup[b0:b0 + 20000]; Mh = Ph[tb]; dt = np.linalg.det(Mh); ok = np.abs(dt) > 1e-6
                tb, Mh = tb[ok], Mh[ok]
                At = np.linalg.solve(Mh, np.broadcast_to(Yq, Mh.shape[:1] + Yq.shape))         # (N, 4, 3) = A^T
                A3 = At[:, :3, :]; sv = np.linalg.svd(A3, compute_uv=False)
                ok = (np.linalg.det(A3) > 0) & (sv[:, 0] < aniso * sv[:, 2])
                tb, At = tb[ok], At[ok]
                if not len(tb): continue
                X = Ph[None] @ At                                                                # (N, n0, 3) predicted frame coords
                sc = np.zeros(len(tb)); dsum = np.zeros(len(tb))
                for v in range(3):
                    if not sing[v]: continue
                    Mv, ov = VW[v]; Z = X @ Mv.T + ov; S2 = np.array([c for u, c in sing[v]])
                    d = np.sqrt(((Z[:, None, :, :] - S2[None, :, None, :]) ** 2).sum(-1)).min(-1)
                    sc += (d < tol).sum(1); dsum += np.minimum(d, tol).sum(1)
                key = sc - 0.5 * dsum / (tol * sum(len(z) for z in sing) + 1e-9)
                for k in np.argsort(-key)[:ntop]: top.append((key[k], q, tuple(tb[k]), si, At[k], sing))
    top.sort(key=lambda z: -z[0]); maps = []; seen = set()
    for key, q, tb, si, At, sing in top[:ntop]:
        X = np.c_[SPs[si], np.ones(n0)] @ At; m = {(u, v): tb[i] for i, u in enumerate(q) for v in range(3)}
        cand = []
        for v in range(3):
            Mv, ov = VW[v]; Z = X @ Mv.T + ov
            for uv, cc in sing[v]:
                d = np.linalg.norm(Z - cc, axis=1); cand.append((d.min(), uv, int(d.argmin())))
        used = [set(tb) for _ in range(3)]
        for d, uv, vtx in sorted(cand):
            if d > tol or uv in m or vtx in used[uv[1]]: continue
            m[uv] = vtx; used[uv[1]].add(vtx)
        kk = tuple(sorted(m.items()))
        if kk not in seen: seen.add(kk); maps.append((key, m))
    return maps

def _obs(nodes, m, C):
    """Observations of a map {(node, view): model corner}: rows (model corner, view, drawn x, drawn y)."""
    return [(mv, v, C[nodes[u][1][v]][0], C[nodes[u][1][v]][1]) for (u, v), mv in m.items()]

def c3_affine(ob, P, e, psi):
    """Linear least squares with the shape relaxed to an affine image of P: frame coords = A [P; 1] (A 3 x 4), the views' relation
    exact; front y offset kf and side x offset ks free (the depth offset of A is fixed at 0: it only adds to kf and ks). Returns (rms px, A, kf, ks) or None."""
    if len(ob) < 8: return None
    rows = []; rhs = []
    ce, se, cp, sp = np.cos(e), np.sin(e), np.cos(psi), np.sin(psi)
    c0, c1, c2 = np.eye(3)
    F1 = se * c1 + ce * c2; S0 = cp * c0 + sp * (-ce * c1 + se * c2)
    for mv, v, xd, yd in ob:
        Mt = np.r_[P[mv], 1.0]
        for coef, val, extra in ((c0, xd, (0, 0)) if v != 2 else (S0, xd, (0, 1)), (c1, yd, (0, 0)) if v == 0 else (F1, yd, (1, 0))):
            rows.append(np.r_[np.kron(coef, Mt)[:11], extra]); rhs.append(val)     # depth offset A[2, 3] = 0 (it only adds to kf, ks)
    Mx = np.array(rows); b = np.array(rhs)
    if np.linalg.matrix_rank(Mx) < 13: return None
    z, *_ = np.linalg.lstsq(Mx, b, rcond=None); r = Mx @ z - b
    return np.sqrt((r ** 2).mean()), np.r_[z[:11], 0.0].reshape(3, 4), z[11], z[12]

def c3_exact(mk, ob, pstarts, pb, e, psi, n0):
    """The model itself (shape p, rotation, scale, offsets, e, psi) by least squares on the mapped corners in their views (px).
    Starts: each shape start with its rotation and scale from the polar part of its own affine fit. Returns (rms, p, x)."""
    lo = np.array([l for l, h in pb]); hi = np.array([h for l, h in pb]); npar = len(pb)
    mv = np.array([o[0] for o in ob]); vw = np.array([o[1] for o in ob]); D = np.array([[o[2], o[3]] for o in ob])
    def res(z):
        p = z[:npar]
        try: P = mk(tuple(p))
        except Exception: return np.full(2 * len(ob), 1e3)
        if len(P) != n0: return np.full(2 * len(ob), 1e3)
        R = Rot.from_rotvec(z[npar:npar + 3]).as_matrix(); s = np.exp(z[npar + 3]); tx, ty, fy, sx, e_, psi_ = z[npar + 4:]
        F, S = views(R, e_, psi_); Q = P[mv]
        X = np.where(vw == 2, s * Q @ S[0] + sx, s * Q @ R[0] + tx)
        Yv = np.where(vw == 0, s * Q @ R[1] + ty, s * Q @ F[1] + fy)
        return np.r_[X - D[:, 0], Yv - D[:, 1]]
    starts = []
    for p0 in pstarts:
        p0 = np.clip(np.array(p0, float), lo + 1e-6, hi - 1e-6)
        try: P = mk(tuple(p0))
        except Exception: continue
        if len(P) != n0: continue
        af = c3_affine(ob, P, e, psi)
        if af is None: continue
        rms0, A, kf, ks = af; U, Sg, Vt = np.linalg.svd(A[:, :3])
        if np.linalg.det(U @ Vt) < 0: continue                 # an affine fit that needs a reflection: no proper pose from this start
        R = U @ Vt; s = Sg.mean(); t = A[:, 3]
        ce, se, cp, sp = np.cos(e), np.sin(e), np.cos(psi), np.sin(psi)       # front y and side x rows in the top-view frame
        fy = kf + t @ np.array([0, se, ce]); sx = ks + t @ np.array([cp, -sp * ce, sp * se])
        starts.append((rms0, np.r_[p0, Rot.from_matrix(R).as_rotvec(), np.log(s), t[0], t[1], fy, sx, e, psi]))
    starts.sort(key=lambda z: z[0]); best = None
    zlo = np.r_[lo, [-np.inf] * 10]; zhi = np.r_[hi, [np.inf] * 10]
    for rms0, z0 in starts[:int(os.environ.get('C3_NEXACT', 3))]:
        try: o = least_squares(res, z0, bounds=(zlo, zhi), loss='soft_l1', f_scale=2.0, max_nfev=100 * len(z0))
        except Exception: continue
        r = res(o.x); rms = np.sqrt((r ** 2).mean())
        if best is None or rms < best[0]: best = (rms, o.x)
    if best is None: return None
    z = best[1]; R = Rot.from_rotvec(z[npar:npar + 3]).as_matrix(); tx, ty, fy, sx, e_, psi_ = z[npar + 4:]
    return best[0], tuple(z[:npar]), tox(R, e_, psi_, np.exp(z[npar + 3]), tx, ty, fy, sx)

def c3_starts(pan, mk, ps, pb, log=None):
    """(half-size chamfer, p, x) starts from the 3D corner reconstruction, best first."""
    C, L = extract_corners(pan.D); T = c3_triples(C)
    P0 = mk(ps[0]); n0 = len(P0)
    nsh = int(os.environ.get('C3_NSHAPE', 14)); shapes = [tuple(p) for p in ps]
    if nsh:
        from scipy.stats import qmc
        lo = np.array([l for l, h in pb]); hi = np.array([h for l, h in pb])
        shapes += [tuple(lo + (0.05 + 0.9 * u) * (hi - lo)) for u in qmc.Halton(len(pb), scramble=False).random(nsh + 1)[1:]]
    SP = []
    for q in shapes:
        try:
            P_ = mk(q)
            if len(P_) == n0: SP.append(P_)
        except Exception: pass
    hy = c3_views(C, T); out = []
    if log: log(f'  c3d: corners {len(C)}, candidate triples {len(T)}, view hypotheses ' + ', '.join(f'{h[0]} (e {h[1]:.2f}, psi {h[2]:.2f})' for h in hy))
    for cnt, e, psi, K, acc in hy:
        Y = c3_points(C, T, acc, e, psi); nodes, E = c3_nodes(C, L, T, acc)
        maps = c3_corr(nodes, Y, C, SP, e, psi); ranked = []
        for sc, m in maps:                     # prefilter: affine relaxation, best over the shape starts, proper (det > 0) only
            ob = _obs(nodes, m, C); r0 = None
            for P_ in SP:
                af = c3_affine(ob, P_, e, psi)
                if af is not None and np.linalg.det(af[1][:, :3]) > 0 and (r0 is None or af[0] < r0): r0 = af[0]
            if r0 is not None: ranked.append((r0 - 0.05 * len(ob), len(ob), m, ob))
        ranked.sort(key=lambda z: z[0]); fits = []
        for r0, nob, m, ob in ranked[:int(os.environ.get('C3_NFIT', 6))]:
            r = c3_exact(mk, ob, shapes, pb, e, psi, n0)
            if r is None: continue
            fits.append((r[0], nob, r[1], r[2]))
        fits.sort(key=lambda z: z[0])
        for rms, nob, p, x in fits[:3]:
            try: out.append((pan.score(mk(p), x, half=True), p, x))
            except Exception: continue
            if log: log(f'  c3d e {e:.3f} psi {psi:.3f}: {cnt} triples, {len(nodes)} nodes, {len(E)} links, {len(maps)} maps; '
                        f'exact fit {rms:.2f} px over {nob} drawn corners, half score {out[-1][0]:.2f}, shape {np.round(p, 3)}')
    out.sort(key=lambda z: z[0]); return out

def c3_fit(pan, mk, ps, pb, keep=4, log=None):
    st = c3_starts(pan, mk, ps, pb, log=log); best = None; npar = len(ps[0])
    if log and st: log(f'  c3d best start {st[0][0]:.2f} px at half size, shape {np.round(st[0][1], 3)}')
    for sc, p, x in st[:keep]:
        b, npar = fit(pan, mk, [p], [tuple(x)], pb, keep=1, log=log or (lambda m: None))
        if best is None or b.fun < best.fun: best = b
    if best is None:                                               # nothing reconstructed: no start, recorded as a miss (no fallback)
        if log: log('  c3d: no 3D start')
        from types import SimpleNamespace
        best = SimpleNamespace(fun=1e3, x=np.r_[ps[0], np.zeros(11)])
    return best, npar
