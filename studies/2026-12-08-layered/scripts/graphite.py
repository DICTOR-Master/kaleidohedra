# Layered stackings (DICTO pipeline stage 3): graphite Bernal (AB), rhombohedral (ABC) and AA (as in AA-stacked layers). With Claude
# (Anthropic). Float. Honeycomb layers, C-C bond 1.42 A, interlayer 3.35 A. Each distinct atom's Voronoi cell (faces), and DICTO heptahedra
# (centroid split; kinds with the kept corner fixed, mirror images together). Checks: 3 in-plane neighbours at 1.42 for every atom.
import itertools, numpy as np
from scipy.spatial import HalfspaceIntersection
b = 1.42; d = 3.35; a = b * 3 ** .5; A1 = np.array([a, 0, 0]); A2 = np.array([a / 2, a * 3 ** .5 / 2, 0])
base = [np.zeros(3), (A1 + A2) / 3]; SH = {'A': np.zeros(3), 'B': (A1 + A2) / 3, 'C': 2 * (A1 + A2) / 3}
def build(seq, R=5):
    P = []; lab = []
    for k, X in enumerate(seq):
        for i in range(-R, R + 1):
            for j in range(-R, R + 1):
                for s, bb in enumerate(base): P.append(i * A1 + j * A2 + bb + SH[X] + np.array([0, 0, k * d])); lab.append((k, s, i, j))
    return np.array(P), lab
def cell(P, j):
    c = P[j]; Q = P[(np.linalg.norm(P - c, axis=1) < 7.5) & (np.linalg.norm(P - c, axis=1) > 1e-9)] - c
    nn = np.linalg.norm(Q, axis=1); N = Q / nn[:, None]; dd = nn / 2; V = HalfspaceIntersection(np.c_[N, -dd], np.zeros(3)).intersections; F = []
    for n, h in zip(N, dd):
        on = np.unique(np.round([p for p in V if abs(n @ p - h) < 1e-7], 7), axis=0)
        if len(on) < 3: continue
        cc = on.mean(0); u = on[0] - cc; u /= np.linalg.norm(u); w = np.cross(n, u); F.append(on[np.argsort(np.arctan2((on - cc) @ w, (on - cc) @ u))])
    return F
def kind(t):
    D = {(i, j): np.linalg.norm(t[i] - t[j]) ** 2 for i in range(4) for j in range(4) if i != j}
    return min(tuple(round(D[(o[i], o[j])], 5) for i in range(4) for j in range(i + 1, 4)) for o in [(0,) + p for p in itertools.permutations((1, 2, 3))])
ok = True
for name, seq in (('Bernal AB', 'ABABABA'), ('rhombohedral ABC', 'ABCABCA'), ('AA', 'AAAAAAA')):
    P, lab = build(seq); idx = {l: q for q, l in enumerate(lab)}; allk = set(); rows = []
    for s in (0, 1):
        j = idx[(3, s, 0, 0)]; ok &= int(np.sum(np.abs(np.linalg.norm(P - P[j], axis=1) - b) < 1e-6)) == 3
        F = cell(P, j); T = [np.array([np.zeros(3), f.mean(0), f[k], f[(k + 1) % len(f)]]) for f in F for k in range(len(f))]
        ks = {kind(t) for t in T}; allk |= ks; sz = sorted(len(f) for f in F); rows.append(f'site {s}: {len(F)} faces {dict((q, sz.count(q)) for q in sorted(set(sz)))}, {len(T)} pieces, {len(ks)} kinds')
    print(f'{name}: ' + ' | '.join(rows) + f' | altogether {len(allk)} kinds')
print('FINAL ok' if ok else 'FINAL FAIL (in-plane bonds)')
