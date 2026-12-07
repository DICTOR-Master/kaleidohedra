# Close-packed metal polytypes (DICTO pipeline stage 2): each atom's cell is the RD (c layer) or the TRD (h layer); DICTO heptahedra kinds
# per cell (centroid split; kept corner fixed; mirror images together) and per polytype. With Claude (Anthropic). Float.
# Polytypes: Cu/Al/Ni fcc (c), Mg/Zn/Ti hcp (h), La/Pr/Nd dhcp (Zhdanov (22): hc), Sm-type 9R ((21)3: hhc), Co-type mixed (random).
import itertools, numpy as np
exec(open('cp_faces.py').read().split('obs, cat, cells')[0])
def cellpolys(seq, i):
    P2 = np.array([POS[X] + m * a1 + n * a2 + np.array([0, 0, k * dz]) for k, X in enumerate(seq) for m, n in itertools.product(range(-3, 4), repeat=2)])
    c = POS[seq[i]] + np.array([0, 0, i * dz]); Q = P2[(np.linalg.norm(P2 - c, axis=1) < 1.9) & (np.linalg.norm(P2 - c, axis=1) > 1e-9)] - c
    nn = np.linalg.norm(Q, axis=1); N = Q / nn[:, None]; d = nn / 2; V = HalfspaceIntersection(np.c_[N, -d], np.zeros(3)).intersections; F = []
    for n, h in zip(N, d):
        on = np.unique(np.round([p for p in V if abs(n @ p - h) < 1e-8], 9), axis=0)
        if len(on) < 3: continue
        cc = on.mean(0); u = on[0] - cc; u /= np.linalg.norm(u); w = np.cross(n, u); F.append(on[np.argsort(np.arctan2((on - cc) @ w, (on - cc) @ u))])
    return F
def kind(t):
    D = {(i, j): np.linalg.norm(t[i] - t[j]) ** 2 for i in range(4) for j in range(4) if i != j}
    return min(tuple(round(D[(o[i], o[j])], 7) for i in range(4) for j in range(i + 1, 4)) for o in [(0,) + p for p in itertools.permutations((1, 2, 3))])
K = {}
for name, seq in (('c (RD)', list('ABCABCABC')), ('h (TRD)', list('ABABABABA'))):
    F = cellpolys(seq, 4); T = [np.array([np.zeros(3), f.mean(0), f[k], f[(k + 1) % len(f)]]) for f in F for k in range(len(f))]
    K[name[0]] = {kind(t) for t in T}; print(f'{name}: {len(F)} faces, {len(T)} heptahedra in {len(K[name[0]])} kinds')
for p, L in (('fcc (Cu, Al, Ni)', 'c'), ('hcp (Mg, Zn, Ti)', 'h'), ('dhcp (La, Pr, Nd), Zhdanov (22)', 'hc'), ('9R (Sm), (21)3', 'hhc'), ('Co mixed', 'hc')):
    U = set().union(*[K[x] for x in set(L)]); print(f'{p}: cells {sorted(set(L))}, {len(U)} heptahedron kinds')
print('FINAL ok' if len(K['c']) == 1 else 'FINAL FAIL (RD should give 1 kind)')
