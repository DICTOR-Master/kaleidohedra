# Place DICTO's early golden zonohedra on the map of Fedorov's parallelohedra (DICTO 7 Dec 2026: "long RDs, skewed RDs, skewed hexagonal
# prisms"; "there were rhombi pairs as well"). With Claude (Anthropic). Float.
# Zones: DICTO_DIRECTIONS (4 blue lines, angles 60,60,60,72,72,72; ported from the app's dicto-fcc.js), the skewed EDs #16 and #18
# (fifth direction from the app), sub-triples (the rhombus blocks / flattened rhombohedra). For each zonotope: face count (Fedorov type);
# translation lattice (t_F = 2 x facet centre); the metric Q (if any) in which the solid is EXACTLY the Voronoi cell of its lattice
# (Q t_F parallel to the facet normal for every facet); the lattice's reduced Selling parameters in that metric (number of zeros:
# 0 truncated octahedron, 1 elongated dodecahedron, 2 RD or hexagonal prism, 3 box). Controls: RD (fcc), TO (bcc), regular hexagonal prism.
import itertools, numpy as np
from scipy.spatial import ConvexHull
PHI = (1 + 5 ** .5) / 2; unit = lambda v: np.array(v, float) / np.linalg.norm(v)
def blue_lines():
    out = []
    for k in range(3):
        e = np.zeros(3); e[k] = 1; out.append(e)
        for s1 in (1, -1):
            for s2 in (1, -1):
                q = np.zeros(3); q[k] = .5; q[(k + 1) % 3] = s1 * PHI / 2; q[(k + 2) % 3] = s2 / (2 * PHI); out.append(unit(q))
    return out
ang = lambda a, b: round(np.degrees(np.arccos(min(1, abs(a @ b)))))
L = blue_lines()
G = next([L[a], L[b], L[c], L[d]] for a, b, c, d in itertools.combinations(range(15), 4)
         if all(abs(np.linalg.det(np.array([L[i], L[j], L[k]]))) > 1e-9 for i, j, k in itertools.combinations((a, b, c, d), 3))
         and sorted(ang(L[i], L[j]) for i, j in itertools.combinations((a, b, c, d), 2)) == [60, 60, 60, 72, 72, 72])
# the app's final frame (RD diagonals) only rotates; the zonotope depends on lines only. ED fifth vectors are given in the app frame:
RDD = [unit(v) for v in ([1, 1, 1], [1, -1, -1], [-1, 1, -1], [-1, -1, 1])]
def align(p0, p1, q0, q1):
    fr = lambda x, y: (lambda e1: (lambda e2: np.array([e1, e2, np.cross(e1, e2)]))(unit(y - (y @ e1) * e1)))(unit(x))
    P, Q = fr(p0, p1), fr(q0, q1); return lambda v: Q.T @ (P @ v)
best = None
for p in itertools.permutations(range(4)):
    for sg in range(16):
        g = [G[p[k]] * (-1 if (sg >> k) & 1 else 1) for k in range(4)]; rot = align(g[0], g[1], RDD[0], RDD[1]); r = [rot(v) for v in g]
        mis = sum(np.linalg.norm(r[k] - RDD[k]) for k in range(4))
        if best is None or mis < best[0] - 1e-12: best = (mis, r)
D4 = best[1]
E16 = np.array([0.9957819157121088, -0.06487825599394878, -0.06487825599394875]); E18 = np.array([-0.08571191093022315, -0.4054619947563372, -0.9100846326592276])
def zonotope(Z):
    V = np.array([sum(s * z for s, z in zip(sg, Z)) for sg in itertools.product((1, -1), repeat=len(Z))]); H = ConvexHull(V); fs = {}
    for eq, s in zip(np.round(H.equations, 8), H.simplices): fs.setdefault(tuple(eq), set()).update(s)
    return V, [(np.array(k[:3]), V[list(f)].mean(0), len(f)) for k, f in fs.items()]
def lattice_basis(T):
    T = sorted(T, key=np.linalg.norm); B = [T[0]]
    for t in T[1:]:
        if np.linalg.matrix_rank(np.array(B + [t]), tol=1e-7) > len(B): B.append(t)
        if len(B) == 3: break
    return np.array(B).T
def voronoi_metric(F):
    # all (Q, lam) with Q t_F = lam_F n_F; search the whole solution space for the most positive-definite Q (max smallest eigenvalue)
    from scipy.optimize import minimize
    rows = []; nf = len(F); idx = {(0, 0): 0, (1, 1): 1, (2, 2): 2, (0, 1): 3, (0, 2): 4, (1, 2): 5}
    for k, (n, c, _) in enumerate(F):
        t = 2 * c
        for i in range(3):
            r = np.zeros(6 + nf)
            for j in range(3): r[idx[tuple(sorted((i, j)))]] += t[j]
            r[6 + k] = -n[i]; rows.append(r)
    _, sv, vt = np.linalg.svd(np.array(rows)); null = vt[np.concatenate([sv, np.zeros(vt.shape[0] - len(sv))]) < 1e-8 * sv[0]]
    if len(null) == 0: return None
    def Qof(c):
        q = c @ null[:, :6]; return np.array([[q[0], q[3], q[4]], [q[3], q[1], q[5]], [q[4], q[5], q[2]]])
    best = None; rng = np.random.default_rng(1)
    for _ in range(40):
        c0 = rng.normal(size=len(null))
        f = lambda c: -np.linalg.eigvalsh(Qof(c) / max(1e-12, np.linalg.norm(c)))[0]
        r = minimize(f, c0, method='Nelder-Mead', options={'maxiter': 4000, 'xatol': 1e-10, 'fatol': 1e-12})
        if best is None or r.fun < best.fun: best = r
    Q = Qof(best.x / np.linalg.norm(best.x))
    return Q / np.trace(Q) if np.linalg.eigvalsh(Q)[0] > 1e-7 else None
def selling(B, Q):
    b = [B[:, 0], B[:, 1], B[:, 2]]; b = b + [-(b[0] + b[1] + b[2])]
    for _ in range(200):
        P = {(i, j): b[i] @ Q @ b[j] for i, j in itertools.combinations(range(4), 2)}; (i, j), v = max(P.items(), key=lambda kv: kv[1])
        if v <= 1e-9: break
        k, l = [m for m in range(4) if m not in (i, j)]; b = [b[i] if m == i else (-b[i] if m == j else b[m] + b[i]) for m in range(4)] if False else b
        b = [(-b[i]) if m == i else (b[m] + b[i] if m in (k, l) else b[m]) for m in range(4)]
    P = [b[i] @ Q @ b[j] for i, j in itertools.combinations(range(4), 2)]; s = -np.array(P); s = s / s.max()
    return np.round(s, 4)
TYPE = {6: 'parallelepiped (box)', 8: 'hexagonal prism', 12: 'RD or elongated dodecahedron', 14: 'truncated octahedron'}
cases = {'CONTROL RD (fcc)': [unit(v) for v in ([1, 1, 1], [1, -1, -1], [-1, 1, -1], [-1, -1, 1])],
         'CONTROL truncated octahedron (bcc)': [unit(v) for v in ([1, 1, 0], [1, -1, 0], [1, 0, 1], [1, 0, -1], [0, 1, 1], [0, 1, -1])],
         'CONTROL regular hexagonal prism': [np.array([1, 0, 0]), np.array([.5, 3 ** .5 / 2, 0]), np.array([-.5, 3 ** .5 / 2, 0]), np.array([0, 0, 1.])],
         'DICTO skewed RD (DICTO FCC)': D4, 'DICTO skewed ED #16': D4 + [E16], 'DICTO skewed ED #18': D4 + [E18]}
for tri in itertools.combinations(range(4), 3): cases[f'rhombus block: directions {tri}'] = [D4[i] for i in tri]
ok = True
for name, Z in cases.items():
    V, F = zonotope(Z); B = lattice_basis([2 * c for _, c, _ in F]); Q = voronoi_metric(F)
    s = selling(B, Q) if Q is not None else None; zeros = int(np.sum(np.abs(s) < 1e-6)) if s is not None else None
    print(f'{name}: {len(F)} faces = {TYPE.get(len(F), "?")}; Voronoi cell of its lattice in some metric: {Q is not None}' +
          (f'; Selling parameters {s.tolist()} ({zeros} zeros)' if s is not None else ''), flush=True)
    if name.startswith('CONTROL'): ok &= Q is not None
print('FINAL ok' if ok else 'FINAL FAIL (a control failed)')
