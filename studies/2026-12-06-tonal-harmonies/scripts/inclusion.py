# Heptahedral Tonal Harmonies, step 1: is every Neumann eigenvalue of a DICTO heptahedron H an eigenvalue of its parallelepiped
# P = H + (point reflection of H through P's centre)? (DICTO 6 Dec 2026, candidate theorem.) With Claude (Anthropic).
# H = half cell alpha + beta + gamma <= 3/2 of the cell X = O + alpha a1 + beta a2 + gamma a3, 0 <= alpha, beta, gamma <= 1,
# ai = (2/3)(Xi - O) for a tetrahedron O X1 X2 X3 (the tetrahedron with its three outer corners cut at a third, O kept).
# Mesher as studies/2026-12-06-penta-die-music/scripts/tones.py: Kuhn triangulation in u = alpha, v = alpha + beta,
# w = alpha + beta + gamma, exactly conforming for H and P, and symmetric under the point reflection c (so the mesh of P is the
# mesh of H plus its reflection, and H's dofs are a subset of P's). Neumann Laplacian, scikit-fem P2 (Rayleigh-Ritz: every computed
# value is an upper bound of the true one, up to rounding); levels n = 8, 12, 16, 20, 24 (job tonal-incl); Richardson extrapolation with fitted rate.
# Also at n = 24: the parity of every P mode under c, its Rayleigh quotient on H (exact identity R_H(U|H) = lambda_P for a mode of
# one parity: CONTROL), and its overlap with H's eigenmodes.
# Usage: inclusion.py LEVELS(comma) OUT.json [shape names comma]
import sys, json, itertools, numpy as np
from scipy.sparse.linalg import eigsh
from scipy.optimize import brentq
import skfem
from skfem.helpers import dot, grad
LEVELS = [int(x) for x in sys.argv[1].split(',')]; OUT = sys.argv[2]
ONLY = sys.argv[3].split(',') if len(sys.argv) > 3 else None
KH, KP, NOV = 13, 26, 24                                  # eigenvalues of H (incl. 0), of P; level for the mode analysis

def fam(theta):                                           # three unit edges at O, pairwise angle theta (degrees)
    c = np.cos(np.radians(theta)); G = np.full((3, 3), c); np.fill_diagonal(G, 1); return np.linalg.cholesky(G)
R_OFab = [[0.0, 0.0, 0.0], [4.4408920985006264e-17, 0.85065080835204, 0.5257311121191336],
          [-0.1627418299575556, 0.7328897139164816, 0.7162725654682528], [0.16274182995755573, 0.7328897139164816, 0.7162725654682529]]
SHAPES = {'cube-control': None,
          'regular (60)': fam(60.0), 'I (63.435)': fam(np.degrees(np.arccos(1 / np.sqrt(5)))), 'O (90; P = cube)': fam(90.0),
          'T (109.471)': fam(np.degrees(np.arccos(-1 / 3))),
          'Penta-die R': np.array(R_OFab[1:]) - np.array(R_OFab[0]),
          'asymmetric': np.array([[1.0, 0.0, 0.0], [0.31, 1.07, 0.0], [0.23, 0.41, 0.93]])}

def cell_mesh(A, n, half):
    E = np.array([[1, -1, 0], [0, 1, -1], [0, 0, 1]])
    c = np.stack(np.meshgrid(*[np.arange(-1, n + 2)] * 3, indexing='ij'), -1).reshape(-1, 3)
    T = np.concatenate([np.stack([c, c + E[s[0]], c + E[s[0]] + E[s[1]], c + E[s[0]] + E[s[1]] + E[s[2]]], 1)
                        for s in itertools.permutations(range(3))])
    inside = np.all((T >= 0) & (T <= n), axis=(1, 2))
    if half: inside &= np.all(T.sum(2) * 2 <= 3 * n, axis=1)
    T = T[inside]; nodes, inv = np.unique(T.reshape(-1, 3), axis=0, return_inverse=True)
    X = (nodes / n) @ A; t = inv.reshape(-1, 4)
    v = np.einsum('ij,ij->i', X[t[:, 1]] - X[t[:, 0]], np.cross(X[t[:, 2]] - X[t[:, 0]], X[t[:, 3]] - X[t[:, 0]]))
    t[v < 0] = t[v < 0][:, [0, 2, 1, 3]]
    return skfem.MeshTet(X.T.copy(), t.T.copy()), np.abs(v).sum() / 6
@skfem.BilinearForm
def lap(u, v, w): return dot(grad(u), grad(v))
@skfem.BilinearForm
def mass(u, v, w): return u * v
def solve(A, n, half, k, vecs=False):
    m, vol = cell_mesh(A, n, half); b = skfem.Basis(m, skfem.ElementTetP2(), intorder=4)
    K, M = lap.assemble(b), mass.assemble(b)
    r = eigsh(K, k=k, M=M, sigma=-0.5, which='LM', return_eigenvectors=vecs)
    if vecs: o = np.argsort(r[0]); return r[0][o], r[1][:, o], b, K, M, vol
    return np.sort(r), b.N, vol
def richardson(ns, vals):                                  # last three levels, lambda(n) = L + C n^-p; also from the previous three
    def one(n3, l3):
        d1, d2 = l3[0] - l3[1], l3[1] - l3[2]
        if abs(d2) < 1e-15 or d1 / d2 <= 0: return l3[2], np.nan
        f = lambda p: (n3[0] ** -p - n3[1] ** -p) / (n3[1] ** -p - n3[2] ** -p) - d1 / d2
        try: p = brentq(f, 0.3, 12)
        except ValueError: return l3[2], np.nan
        return l3[2] - d2 * n3[2] ** -p / (n3[1] ** -p - n3[2] ** -p), p
    L, p = one(ns[-3:], vals[-3:]); Lp, _ = one(ns[-4:-1], vals[-4:-1]) if len(ns) >= 4 else (np.nan, 0)
    err = max(abs(L - vals[-1]) * 0.1, abs(L - Lp) if np.isfinite(Lp) else abs(L - vals[-1]))   # conservative
    return L, p, err
def keys(b, A, n):                                         # integer cell coordinates (step 1/(2n)) of every P2 dof
    return np.rint(np.linalg.solve(A.T, b.doflocs).T * 2 * n).astype(np.int64)

ok = True; res = {}
for name, A in SHAPES.items():
    if ONLY and name not in ONLY: continue
    if A is None:                                           # cube control: P only, exact pi^2 (l^2 + m^2 + n^2)
        ex = np.sort([l * l + m * m + q * q for l in range(5) for m in range(5) for q in range(5)])[:KP] * np.pi ** 2
        series = [solve(np.eye(3), n, False, KP)[0] for n in LEVELS]
        Lx = [richardson(LEVELS, [s[j] for s in series]) for j in range(KP)]
        e_raw = np.max(np.abs(series[-1][1:] - ex[1:]) / ex[1:]); e_ext = np.max([abs(Lx[j][0] - ex[j]) / ex[j] for j in range(1, KP)])
        est = np.max([Lx[j][2] / ex[j] for j in range(1, KP)])
        print(f'CONTROL cube (P2, n = {LEVELS[-1]}): largest relative error {e_raw:.2e}; after extrapolation {e_ext:.2e} '
              f'(stated uncertainty up to {est:.2e})', flush=True)
        ok &= e_ext < 1e-5 and e_ext <= 3 * est + 1e-9
        res[name] = {'exact': ex.tolist(), 'extrapolated': [x[0] for x in Lx], 'raw_finest': series[-1].tolist()}; continue
    out = {'A': A.tolist(), 'levels': LEVELS, 'H': [], 'P': []}
    for n in LEVELS:
        h, Nh, vh = solve(A, n, True, KH); p, Np, vp = solve(A, n, False, KP)
        ok &= abs(vp - 2 * vh) < 1e-12 * vp and abs(vp - abs(np.linalg.det(A))) < 1e-12 * vp
        out['H'].append(h.tolist()); out['P'].append(p.tolist())
        print(f'{name}: n = {n}: H {Nh} unknowns, P {Np}; H lambda1..4 {np.round(h[1:5], 7).tolist()}; P lambda1..5 {np.round(p[1:6], 7).tolist()}', flush=True)
    H = [richardson(LEVELS, [s[j] for s in out['H']]) for j in range(KH)]
    P = [richardson(LEVELS, [s[j] for s in out['P']]) for j in range(KP)]
    out['H_ext'] = [list(x) for x in H]; out['P_ext'] = [list(x) for x in P]
    print(f'{name}: extrapolated (value, fitted rate p, uncertainty); nearest P eigenvalue to each H eigenvalue:', flush=True)
    rows = []
    for j in range(1, KH):
        mu, pr, er = H[j]; i = int(np.argmin([abs(P[q][0] - mu) for q in range(KP)])); lam, _, erp = P[i]
        gap = (mu - lam) / lam; cents = 600 * np.log2(mu / lam); unc = (er + erp) / lam
        rows.append({'k': j, 'mu_H': mu, 'unc_H': er, 'rate_H': pr, 'P_index': i, 'lambda_P': lam, 'unc_P': erp, 'rel_gap': gap,
                     'cents': cents, 'rel_unc': unc, 'gap_over_unc': abs(gap) / unc if unc > 0 else np.inf})
        print(f'   H{j:2d} {mu:.8f} (+-{er:.1e}, p {pr:.2f})  P{i:2d} {lam:.8f} (+-{erp:.1e})  gap {gap:+.3e} = {cents:+8.3f} c  '
              f'gap/uncertainty {abs(gap) / unc:9.1f}', flush=True)
    out['rows'] = rows
    if NOV in LEVELS:                                       # mode analysis at n = NOV
        hv, hV, hb, hK, hM, _ = solve(A, NOV, True, KH, True); pv, pV, pb, pK, pM, _ = solve(A, NOV, False, KP, True)
        kh, kp = keys(hb, A, NOV), keys(pb, A, NOV)
        idx = {tuple(k): i for i, k in enumerate(kp)}
        sub = np.array([idx[tuple(k)] for k in kh]); refl = np.array([idx[tuple(2 * NOV - k)] for k in kp])
        ana = []; worst_id = 0
        for j in range(1, KP):
            U = pV[:, j]; s = (U @ (pM @ U[refl])) / (U @ (pM @ U))
            u = U[sub]; Rq = (u @ (hK @ u)) / (u @ (hM @ u))
            co = (hV.T @ (hM @ u)) / np.sqrt(u @ (hM @ u)) / np.sqrt(np.einsum('ij,ij->j', hV, hM @ hV))
            near = np.abs(hv - pv[j]) < 2e-3 * pv[j]          # H modes within 0.2% (degenerate cluster)
            ov = np.sqrt(np.sum(co[near] ** 2)) if near.any() else 0.0; best = int(np.argmax(np.abs(co)))
            if abs(abs(s) - 1) < 1e-6: worst_id = max(worst_id, abs(Rq - pv[j]) / pv[j])
            ana.append({'P_mode': j, 'lambda_P': pv[j], 'parity': s, 'R_H': Rq, 'overlap_cluster': ov, 'best_H': best,
                        'best_overlap': abs(co[best]), 'mean_on_H': float(np.sum(hM @ u) / np.sqrt(u @ (hM @ u)))})
            print(f'   P{j:2d} {pv[j]:.6f} parity {s:+.6f}  R_H(U|H) {Rq:.6f}  overlap with H modes within 0.2%: {ov:.6f}  '
                  f'(best H{best} {abs(co[best]):.6f})', flush=True)
        print(f'   CONTROL identity R_H(U|H) = lambda_P for modes of one parity: largest relative difference {worst_id:.1e}', flush=True)
        ok &= worst_id < 1e-8; out['modes'] = ana
    res[name] = out
    print(f'PROGRESS {len(res) / (len(SHAPES) if not ONLY else len(ONLY)):.3f} shapes', flush=True)
json.dump(res, open(OUT, 'w'), indent=1, default=float)
print('FINAL ok' if ok else 'FINAL FAIL')
