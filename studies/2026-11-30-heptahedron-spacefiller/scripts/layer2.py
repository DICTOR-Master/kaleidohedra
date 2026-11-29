# One more shell (30 Nov 2026, DICTO "one more level of shell render of platonic solids"; with Claude (Anthropic)).
# Rule as layer 1, applied to every piece: a piece = (tetrahedron T with centre corner T0, translation t); for each of its three cut
# corners X (relative to T0), a copy of the cut piece moved by (2/3)(X - T0). Layer 1 from the body reproduces the checked pit
# fills; layer 2 = the same rule on the layer-1 pieces, duplicates removed. Checks: overlaps of layer 2 with everything (LP).
import sys, itertools, numpy as np
from scipy.spatial import ConvexHull
from scipy.optimize import linprog
O = np.zeros(3)
def cut(T): return np.array([T[0]] + [2 / 3 * T[x] + 1 / 3 * T[y] for x in (1, 2, 3) for y in range(4) if y != x])
def ov(A, B):
    if np.linalg.norm(A.mean(0) - B.mean(0)) > 6: return 0.0
    Eq = np.vstack([ConvexHull(A).equations, ConvexHull(B).equations]); n = np.linalg.norm(Eq[:, :3], axis=1)
    r = linprog([0, 0, 0, -1], A_ub=np.c_[Eq[:, :3], n], b_ub=-Eq[:, 3], bounds=[(None, None)] * 3 + [(0, None)])
    return r.x[3] if r.success else 0.0
def solids():
    P = (1 + 5 ** 0.5) / 2; out = {}
    I = []
    for s1 in (1, -1):
        for s2 in (1, -1): I += [(0, s1, s2 * P), (s1, s2 * P, 0), (s2 * P, 0, s1)]
    I = np.array(I, float) * 1.5
    out['icosahedron'] = [[O] + [I[k] for k in t] for t in itertools.combinations(range(12), 3) if all(abs(np.linalg.norm(I[a] - I[b]) - 3) < 1e-9 for a, b in itertools.combinations(t, 2))]
    a = 3 / 2 ** 0.5; V = np.array([(a, 0, 0), (-a, 0, 0), (0, a, 0), (0, -a, 0), (0, 0, a), (0, 0, -a)])
    out['octahedron'] = [[O] + [V[k] for k in t] for t in itertools.combinations(range(6), 3) if all(abs(np.linalg.norm(V[i] - V[j]) - 3) < 1e-9 for i, j in itertools.combinations(t, 2))]
    Tv = np.array([(1, 1, 1), (1, -1, -1), (-1, 1, -1), (-1, -1, 1)], float) * (3 / (2 * 2 ** 0.5))
    out['tetrahedron'] = [[O] + [Tv[k] for k in t] for t in itertools.combinations(range(4), 3)]
    Cv = np.array(list(itertools.product((1.5, -1.5), repeat=3))); tc = []
    for ax in range(3):
        for sg in (1.5, -1.5):
            f = [v for v in Cv if abs(v[ax] - sg) < 1e-9]; C = np.mean(f, 0)
            tc += [[O, C, p, q] for p, q in itertools.combinations(f, 2) if abs(np.linalg.norm(p - q) - 3) < 1e-9]
    out['cube'] = tc
    D = [s for s in itertools.product((1, -1), repeat=3)]
    for x, y in itertools.product((1, -1), repeat=2): D += [(0, x / P, y * P), (x / P, y * P, 0), (y * P, 0, x / P)]
    D = np.array(D, float) * 1.5; e = min(np.linalg.norm(D[i] - D[j]) for i in range(20) for j in range(i + 1, 20))
    ed = [(i, j) for i in range(20) for j in range(i + 1, 20) if abs(np.linalg.norm(D[i] - D[j]) - e) < 1e-9]
    dirs = [(0, s1, s2 * P) for s1 in (1, -1) for s2 in (1, -1)] + [(s1, s2 * P, 0) for s1 in (1, -1) for s2 in (1, -1)] + [(s2 * P, 0, s1) for s1 in (1, -1) for s2 in (1, -1)]
    for perm in ((0, 1, 2), (1, 0, 2)):
        F = []
        for dv in dirs:
            u = np.array([dv[k] for k in perm]); u = u / np.linalg.norm(u); dd = D @ u; idx = list(np.argsort(-dd)[:5])
            if abs(dd[idx[0]] - dd[idx[4]]) < 1e-9 and dd[idx[4]] - np.sort(dd)[-6] > 0.1: F.append(idx)
        if len(F) == 12: break
    td = []
    for f in F:
        C = D[f].mean(0); td += [[O, C, D[i], D[j]] for i, j in ed if i in f and j in f]
    out['dodecahedron'] = td
    return out
def spawn(pieces):
    new = []
    for T, t in pieces:
        for m in (1, 2, 3):
            new.append((T, t + 2 / 3 * (T[m] - T[0])))
    return new
def key(T, t): return tuple(np.round(np.concatenate([np.array(T).ravel(), t]), 6))
DEPTH = int(sys.argv[1]); names = sys.argv[2:] or ['icosahedron']
S = solids(); res = {}
for nm in names:
    tets = S[nm]
    if nm == 'dodecahedron': assert len(tets) == 60, len(tets)
    L0 = [(T, O) for T in tets]; layers = [L0]; have = {key(*p) for p in L0}
    for _ in range(DEPTH):
        nxt = [p for p in {key(*p): p for p in spawn(layers[-1])}.values() if key(*p) not in have]
        have |= {key(*p) for p in nxt}; layers.append(nxt)
    geo = lambda p: cut(p[0]) + p[1]
    prev = [geo(p) for Lr in layers[:-1] for p in Lr]; new = [geo(p) for p in layers[-1]]
    o1 = max(ov(a, b) for a in new for b in prev)
    o2 = max(ov(a, b) for a, b in itertools.combinations(new, 2))
    L1, L2 = layers[1], layers[-1]
    res[nm] = ([len(Lr) for Lr in layers], o1, o2)
    print(f"{nm}: layers {[len(Lr) for Lr in layers]}; overlap of the outer shell with inner layers {o1:.3f}, within it {o2:.3f}", flush=True)
print("FINAL ok" if all(v[1] < 1e-7 and v[2] < 1e-7 for v in res.values()) else "FINAL FAIL (outer shell overlaps)")
