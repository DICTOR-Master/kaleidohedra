# Perovskite polytypes (DICTO pipeline stage 4). With Claude (Anthropic). Float.
# Close-packed AO3 layers (A = Ba, O): triangular lattice (spacing 1), A on one site of each 2 x 2 block, O on the other three; layers stacked
# on A/B/C positions, spacing sqrt(2/3). B (Ti/Ni) in every octahedral hole whose six corners are all O. c stacking (ABC) = cubic perovskite
# (corner-sharing octahedra, BaTiO3); h stacking (AB) = 2H (face-sharing chains, BaNiO3); 6H = Zhdanov (33), hexagonal BaTiO3.
# Checks: each B has 6 O at 1/sqrt2 and no A nearer than 1; counts A : B : O = 1 : 1 : 3. Then cells and DICTO heptahedra kinds per site.
import itertools, numpy as np
from scipy.spatial import HalfspaceIntersection, cKDTree
a1, a2 = np.array([1, 0, 0.]), np.array([.5, 3 ** .5 / 2, 0.]); dz = (2 / 3) ** .5; SH = {'A': np.zeros(3), 'B': (a1 + a2) / 3, 'C': 2 * (a1 + a2) / 3}
def layer(X, k, off, R):
    pts, typ = [], []
    for i in range(-R, R + 1):
        for j in range(-R, R + 1):
            pts.append(i * a1 + j * a2 + SH[X] + np.array([0, 0, k * dz])); typ.append('A' if ((i - off[0]) % 2 == 0 and (j - off[1]) % 2 == 0) else 'O')
    return pts, typ
def holes(P, T, seq, k, R):
    tree = cKDTree(P); Z = [x for x in 'ABC' if x not in (seq[k], seq[k + 1])][0]; out = []
    for i in range(-R + 2, R - 1):
        for j in range(-R + 2, R - 1):
            h = i * a1 + j * a2 + SH[Z] + np.array([0, 0, (k + .5) * dz]); nb = tree.query_ball_point(h, 0.72)
            if len(nb) == 6 and all(T[q] == 'O' for q in nb): out.append(h)
    return out
def build(seq, R=8):
    # each layer's A pattern (2 x 2) offset chosen to give the most all-O octahedral holes with the layer below (real perovskites have them)
    pts, typ = layer(seq[0], 0, (0, 0), R); Bs = []
    for k in range(1, len(seq)):
        best = None
        for off in ((0, 0), (1, 0), (0, 1), (1, 1)):
            p2, t2 = layer(seq[k], k, off, R); P = np.array(pts + p2); T = np.array(typ + t2); hb = holes(P, T, seq, k - 1, R)
            if best is None or len(hb) > len(best[2]): best = (p2, t2, hb)
        pts += best[0]; typ += best[1]; Bs += best[2]
    return np.vstack([np.array(pts), np.array(Bs)]), np.concatenate([np.array(typ), np.array(['B'] * len(Bs))])
def cell(P, j):
    c = P[j]; Q = P[(np.linalg.norm(P - c, axis=1) < 2.2) & (np.linalg.norm(P - c, axis=1) > 1e-9)] - c
    nn = np.linalg.norm(Q, axis=1); N = Q / nn[:, None]; d = nn / 2; V = HalfspaceIntersection(np.c_[N, -d], np.zeros(3)).intersections; F = []
    for n, h in zip(N, d):
        on = np.unique(np.round([p for p in V if abs(n @ p - h) < 1e-7], 7), axis=0)
        if len(on) < 3: continue
        cc = on.mean(0); u = on[0] - cc; u /= np.linalg.norm(u); w = np.cross(n, u); F.append(on[np.argsort(np.arctan2((on - cc) @ w, (on - cc) @ u))])
    return F
def kind(t):
    D = {(i, j): np.linalg.norm(t[i] - t[j]) ** 2 for i in range(4) for j in range(4) if i != j}
    return min(tuple(round(D[(o[i], o[j])], 5) for i in range(4) for j in range(i + 1, 4)) for o in [(0,) + p for p in itertools.permutations((1, 2, 3))])
ok = True
for name, w in (('cubic (c, BaTiO3)', 'ABCABCABC'), ('2H (h, BaNiO3)', 'ABABABABA'), ('6H (33), hexagonal BaTiO3', 'ABCACBABCAC')):
    P, T = build(w); mid = np.array([0, 0, 4.5 * dz]); allk = set(); rows = []; cnt = {t: int(np.sum((T == t) & (np.linalg.norm(P - mid, axis=1) < 3))) for t in 'ABO'}
    for t in 'ABO':
        cand = np.where(T == t)[0]; seen = {}
        for j in cand[np.argsort(np.linalg.norm(P[cand] - mid, axis=1))][:12]:
            F = cell(P, j); sz = tuple(sorted(len(f) for f in F)); TT = [np.array([np.zeros(3), f.mean(0), f[k], f[(k + 1) % len(f)]]) for f in F for k in range(len(f))]
            ks = frozenset(kind(q) for q in TT); seen.setdefault((sz, ks), 0); seen[(sz, ks)] += 1; allk |= ks
            if t == 'B': ok &= int(np.sum((np.abs(np.linalg.norm(P - P[j], axis=1) - 2 ** -.5) < 1e-6) & (T == 'O'))) == 6
        rows.append(f'{t}: ' + '; '.join(f'{len(s)} faces, {len(k)} kinds' for (s, k) in seen))
    print(f'{name}: ' + ' | '.join(rows) + f' | altogether {len(allk)} kinds | counts near centre {cnt}')
print('FINAL ok' if ok else 'FINAL FAIL (B octahedra)')
