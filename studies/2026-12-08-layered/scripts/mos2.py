# MoS2 polytypes (DICTO pipeline stage 3, layered). With Claude (Anthropic). Float. a = 3.16 A; each S-Mo-S sandwich has Mo at one position and
# both S at another (trigonal prism), S at +-1.59 A; sandwiches 6.15 A apart. 2H: AbA BaB (two sandwiches); 3R: AbA BcB CaC. (Capital = S,
# lower case = Mo.) Checks: each Mo has 6 S at the bond length. Cells and DICTO heptahedra kinds per site.
import itertools, numpy as np
from scipy.spatial import HalfspaceIntersection
a = 3.16; A1 = np.array([a, 0, 0]); A2 = np.array([a / 2, a * 3 ** .5 / 2, 0]); SH = {'A': np.zeros(3), 'B': (A1 + A2) / 3, 'C': 2 * (A1 + A2) / 3}
zS, D = 1.59, 6.15; bond = (a * a / 3 + zS * zS) ** .5
def build(seq, nrep=4, R=6):
    pts, lab = [], []
    for r in range(nrep):
        for q, (S, M) in enumerate(seq):
            z0 = (r * len(seq) + q) * D
            for i in range(-R, R + 1):
                for j in range(-R, R + 1):
                    base = i * A1 + j * A2
                    pts += [base + SH[M] + [0, 0, z0], base + SH[S] + [0, 0, z0 - zS], base + SH[S] + [0, 0, z0 + zS]]; lab += [('Mo', r, q, i, j), ('S-', r, q, i, j), ('S+', r, q, i, j)]
    return np.array(pts), lab
def cell(P, j):
    c = P[j]; Q = P[(np.linalg.norm(P - c, axis=1) < 9) & (np.linalg.norm(P - c, axis=1) > 1e-9)] - c
    nn = np.linalg.norm(Q, axis=1); N = Q / nn[:, None]; d = nn / 2; V = HalfspaceIntersection(np.c_[N, -d], np.zeros(3)).intersections; F = []
    for n, h in zip(N, d):
        on = np.unique(np.round([p for p in V if abs(n @ p - h) < 1e-7], 7), axis=0)
        if len(on) < 3: continue
        cc = on.mean(0); u = on[0] - cc; u /= np.linalg.norm(u); w = np.cross(n, u); F.append(on[np.argsort(np.arctan2((on - cc) @ w, (on - cc) @ u))])
    return F
def kind(t):
    Dd = {(i, j): np.linalg.norm(t[i] - t[j]) ** 2 for i in range(4) for j in range(4) if i != j}
    return min(tuple(round(Dd[(o[i], o[j])], 4) for i in range(4) for j in range(i + 1, 4)) for o in [(0,) + p for p in itertools.permutations((1, 2, 3))])
ok = True
for name, seq in (('2H-MoS2', [('A', 'B'), ('B', 'A')]), ('3R-MoS2', [('A', 'B'), ('B', 'C'), ('C', 'A')])):
    P, lab = build(seq); idx = {l: q for q, l in enumerate(lab)}; allk = set(); rows = []
    for t in ('Mo', 'S+', 'S-'):
        j = idx[(t, 1, 0, 0, 0)]
        if t == 'Mo': ok &= int(np.sum(np.abs(np.linalg.norm(P - P[j], axis=1) - bond) < 1e-6)) == 6
        F = cell(P, j); T = [np.array([np.zeros(3), f.mean(0), f[k], f[(k + 1) % len(f)]]) for f in F for k in range(len(f))]
        ks = {kind(x) for x in T}; allk |= ks; sz = sorted(len(f) for f in F); rows.append(f'{t}: {len(F)} faces {dict((s, sz.count(s)) for s in sorted(set(sz)))}, {len(ks)} kinds')
    print(f'{name}: ' + ' | '.join(rows) + f' | altogether {len(allk)} kinds')
print('FINAL ok' if ok else 'FINAL FAIL (Mo-S prism)')
