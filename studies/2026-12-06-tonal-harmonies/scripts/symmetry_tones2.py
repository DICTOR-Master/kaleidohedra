# Neumann tones of the Penta-die's SYMMETRY heptahedron against R (music study scale, R tone 1 = 220 Hz). DICTO 6 Dec 2026.
# With Claude (Anthropic). Second mesher (the centroid fan of symmetry_tones.py did not settle for these thin shapes: R levels 3 -> 4
# changed 12% in tone 7, as the music study found for its fan mesh): a Delaunay tetrahedralisation (scipy Qhull) of a point set
# whose convex hull is the shape: the corners, points along every edge, a triangular lattice inside every face, and a jittered
# interior lattice; flat simplices (zero volume, only possible from coplanar boundary points) are removed. Checks: mesh volume =
# hull volume, every boundary triangle lies in a face plane of the shape, all tets positive. Spacing h = D / s for s = S1, S2, S3
# (D = the shape's width across its thinnest direction), scikit-fem P2, 13 eigenvalues; Richardson in h on the three levels.
# R by the same mesher is checked against the music study's accurate cell-mesh tones (data/music_tones_n24.json).
# Usage: symmetry_tones2.py OUT.json s1,s2,s3
import sys, json, numpy as np
from scipy.sparse.linalg import eigsh
from scipy.spatial import ConvexHull, Delaunay
from scipy.optimize import brentq
import skfem
from skfem.helpers import dot, grad
HERE = __file__.rsplit('/', 2)[0]; LV = [float(s) for s in sys.argv[2].split(',')]
rng = np.random.default_rng(6122026)
@skfem.BilinearForm
def lap(u, v, w): return dot(grad(u), grad(v))
@skfem.BilinearForm
def mass(u, v, w): return u * v
def planes(V):
    h = ConvexHull(V); P = []
    for eq in h.equations:
        if not any(np.allclose(eq, q, atol=1e-9) for q in P): P.append(eq)
    return np.array(P)
def pointset(V, h):
    P = planes(V); pts = [V]
    width = min(np.ptp(V @ eq[:3]) for eq in P)
    faces = []
    for eq in P:
        on = V[np.abs(V @ eq[:3] + eq[3]) < 1e-9]; c = on.mean(0); n = eq[:3]
        e1 = on[0] - c; e1 /= np.linalg.norm(e1); e2 = np.cross(n, e1)
        ang = np.arctan2((on - c) @ e2, (on - c) @ e1); poly = on[np.argsort(ang)]; faces.append((eq, poly))
        for a, b in zip(poly, np.roll(poly, -1, 0)):          # edge points
            m = max(1, int(np.ceil(np.linalg.norm(b - a) / h))); pts.append(a + np.outer(np.arange(1, m) / m, b - a))
        uv = (poly - c) @ np.array([e1, e2]).T; lo, hi = uv.min(0), uv.max(0)
        g = np.array([[i * h + (j % 2) * h / 2, j * h * np.sqrt(3) / 2] for j in range(int((hi[1] - lo[1]) / (h * 0.866)) + 3)
                      for i in range(int((hi[0] - lo[0]) / h) + 3)]) + lo - h
        q = c + g @ np.array([e1, e2]); ok = np.ones(len(q), bool)
        for a, b in zip(poly, np.roll(poly, -1, 0)):           # keep points inside the polygon, 0.45 h from its edges
            t = np.cross(n, b - a); t /= np.linalg.norm(t); s = (q - a) @ t; s0 = (c - a) @ t
            ok &= np.sign(s0) * s > 0.45 * h
        pts.append(q[ok])
    lo, hi = V.min(0), V.max(0); ax = [np.arange(lo[i] - h, hi[i] + h, h) for i in range(3)]
    G = np.stack(np.meshgrid(*ax, indexing='ij'), -1).reshape(-1, 3); G = G + rng.uniform(-0.2, 0.2, G.shape) * h
    d = G @ P[:, :3].T + P[:, 3]; pts.append(G[np.all(d < -0.5 * h, axis=1)])
    return np.vstack(pts), P, width
def mesh(V, s):
    V = np.array(V, float); _, P, width = pointset(V, 1.0); h = width / s
    X, P, _ = pointset(V, h); X = X[np.unique(np.round(X / h * 1e6).astype(np.int64), axis=0, return_index=True)[1]]   # shared edges give each point twice
    t = Delaunay(X).simplices.copy(); a = X[t]
    vol = np.einsum('ij,ij->i', a[:, 1] - a[:, 0], np.cross(a[:, 2] - a[:, 0], a[:, 3] - a[:, 0])) / 6
    keep = np.abs(vol) > 1e-12 * h ** 3; t = t[keep]; vol = vol[keep]; t[vol < 0] = t[vol < 0][:, [0, 2, 1, 3]]
    used = np.unique(t); remap = -np.ones(len(X), int); remap[used] = np.arange(len(used)); X, t = X[used], remap[t]   # no stray points
    m = skfem.MeshTet(X.T.copy(), t.T.copy())
    bf = m.facets[:, m.boundary_facets()]; Bp = m.p[:, bf]            # (3, 3, nb)
    dist = np.min(np.max(np.abs(np.einsum('pk,kij->pij', P[:, :3], Bp) + P[:, 3][:, None, None]), axis=1), axis=0)
    good = abs(np.abs(vol).sum() - ConvexHull(V).volume) < 1e-12 and dist.max() < 1e-9
    return m, good, h, len(X)
def tones(V, s, k=13):
    m, good, h, npts = mesh(V, s); b = skfem.Basis(m, skfem.ElementTetP2())
    lam = np.sort(eigsh(lap.assemble(b), k=k, M=mass.assemble(b), sigma=-0.5, which='LM', return_eigenvectors=False))
    return lam, b.N, good, h
def rich(hs, v):
    d1, d2 = v[0] - v[1], v[1] - v[2]
    if d1 * d2 <= 0: return v[2], np.nan
    f = lambda p: (hs[0] ** p - hs[1] ** p) / (hs[1] ** p - hs[2] ** p) - d1 / d2
    try: p = brentq(f, 0.3, 12)
    except ValueError: return v[2], np.nan
    return v[2] - d2 * hs[2] ** p / (hs[1] ** p - hs[2] ** p), p
ok = True; res = {}
if sys.argv[1] == 'meshtest':
    S = json.load(open(f'{HERE}/data/symmetry_heptahedron.json')); R = json.load(open(f'{HERE}/data/R_heptahedron.json'))['R_heptahedron_vertices']
    for nm, V in (('cube', [[i, j, l] for i in (0, 1) for j in (0, 1) for l in (0, 1)]), ('R', R), ('symmetry', S['vertices'])):
        for s in LV: m, good, h, npts = mesh(V, s); print(nm, s, 'checks', good, 'points', npts, 'tets', m.t.shape[1], flush=True)
    sys.exit()
cube = np.array([[i, j, l] for i in (0, 1) for j in (0, 1) for l in (0, 1)], float)
lam, N, good, _ = tones(cube, LV[1]); ex = np.array([1, 1, 1, 2, 2, 2, 3, 4, 4, 4, 5, 5]) * np.pi ** 2
e = np.max(np.abs(lam[1:] - ex) / ex); print(f'CONTROL cube by this mesher (s = {LV[1]}, {N} unknowns, mesh checks {good}): largest relative error {e:.1e}', flush=True)
ok &= e < 2e-3 and good
S = json.load(open(f'{HERE}/data/symmetry_heptahedron.json')); VS = np.array(S['vertices'])
R = np.array(json.load(open(f'{HERE}/data/R_heptahedron.json'))['R_heptahedron_vertices'])
ok &= abs(ConvexHull(VS).volume - S['volume']) < 1e-12 and len(ConvexHull(VS).vertices) == 9
ref = np.array(json.load(open(f'{HERE}/data/music_tones_n24.json'))['shapes']['R']['lambda_true'])
for name, V in (('R', R), ('symmetry', VS)):
    vals, hs = [], []
    for s in LV:
        lam, N, good, h = tones(V, s); vals.append(lam); hs.append(h); ok &= good
        print(f'{name}, s = {s} (h = {h:.4f}, {N} unknowns, mesh checks {good}): lambda (true size) {np.round(lam[1:9], 4).tolist()}', flush=True)
    ext = np.array([rich(hs, [v[j] for v in vals]) for j in range(13)])
    res[name] = {'levels': LV, 'h': hs, 'lambda': [v.tolist() for v in vals], 'extrapolated': ext[:, 0].tolist(), 'rate': ext[:, 1].tolist()}
    ch = np.abs(vals[-1][1:9] - vals[-2][1:9]) / vals[-1][1:9]; ce = np.abs(ext[1:9, 0] - vals[-1][1:9]) / vals[-1][1:9]
    print(f'   {name}: last level change, tones 1-8: {np.array2string(ch, precision=1)}; extrapolated {np.round(ext[1:9, 0], 4).tolist()} (rates {np.round(ext[1:9, 1], 2).tolist()})', flush=True)
dR = np.abs(np.array(res['R']['extrapolated'][1:9]) - ref[1:9]) / ref[1:9]; dRf = np.abs(np.array(res['R']['lambda'][-1][1:9]) - ref[1:9]) / ref[1:9]
print(f'CONTROL R by this mesher against the music study (cell mesh n = 24), tones 1-8: finest {np.array2string(dRf, precision=1)}; extrapolated {np.array2string(dR, precision=1)}', flush=True)
ok &= dRf.max() < 5e-3
l1R = ref[1]; Sx = np.array(res['symmetry']['extrapolated']); Sf = np.array(res['symmetry']['lambda'][-1])
hz = 220 * np.sqrt(Sx[1:9] / l1R); hzf = 220 * np.sqrt(Sf[1:9] / l1R)
print('symmetry heptahedron tones, Hz on the score scale (R tone 1 = 220 Hz): extrapolated (finest level), cents above R tone 1:')
for i in range(8): print(f'   tone {i + 1}: {hz[i]:9.3f} Hz ({hzf[i]:9.3f})   {1200 * np.log2(hz[i] / 220):+8.1f} c')
print('R tones (music study n = 24), Hz:', np.round(220 * np.sqrt(ref[1:9] / l1R), 3).tolist())
print(f'volumes at the same scale: symmetry {ConvexHull(VS).volume:.6f}, R {ConvexHull(R).volume:.6f}')
res['symmetry_hz'] = hz.tolist(); res['R_hz'] = (220 * np.sqrt(ref[1:9] / l1R)).tolist()
res['symmetry']['4'] = Sx.tolist()    # extrapolated values (cross-check only; bell_sample.py uses the finest level)
json.dump(res, open(sys.argv[1], 'w'), indent=1, default=float)
print('FINAL ok' if ok else 'FINAL FAIL')
