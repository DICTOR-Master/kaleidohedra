# Build the two EKP fair dice (catalogue values, study 2026-11-18-fair-32-die Part 6) as vertex/face data, count their #126
# heptahedra and the kinds (congruence by sorted distance lists, mirror images counted together). With Claude (Anthropic).
import json, itertools, numpy as np
from scipy.spatial import HalfspaceIntersection
phi = (1 + 5 ** .5) / 2
def cyc(v): return [v, v[1:] + v[:1], v[2:] + v[:2]]
D = [np.array(w) / np.linalg.norm(w) for s1 in (1, -1) for s2 in (1, -1) for w in cyc([0, s1, s2 * phi])]
C = [s * np.eye(3)[k] for k in range(3) for s in (1, -1)]
O = [np.array(s) / 3 ** .5 for s in itertools.product((1, -1), repeat=3)]
DICE = {'d18_dodecahedron_cube': (C, 1.0384442830087246), 'd20_dodecahedron_octahedron': (O, 1.0265315223283562)}
def solid(B, mu):
    N = np.array([n for n in D] + [n for n in B]); dd = np.array([1.0] * 12 + [mu] * len(B))
    V = HalfspaceIntersection(np.c_[N, -dd], np.zeros(3)).intersections
    U = []
    for p in V:
        if not any(np.linalg.norm(p - q) < 1e-9 for q in U): U.append(p)
    U = np.array(U); F = []
    for n, d in zip(N, dd):
        on = [i for i, p in enumerate(U) if abs(n @ p - d) < 1e-9]
        c = U[on].mean(0); u = U[on[0]] - c; u /= np.linalg.norm(u); w = np.cross(n, u)
        F.append(sorted(on, key=lambda i: np.arctan2((U[i] - c) @ w, (U[i] - c) @ u)))
    return U, F
out = {}; ok = True
for name, (B, mu) in DICE.items():
    V, F = solid(B, mu)
    T = [np.array([np.zeros(3), V[f].mean(0), V[f[k]], V[f[(k + 1) % len(f)]]]) for f in F for k in range(len(f))]
    sig = lambda t: tuple(np.round(sorted(np.linalg.norm(t[i] - t[j]) for i in range(4) for j in range(i + 1, 4)), 7))
    kinds = {}
    for t in T: kinds[sig(t)] = kinds.get(sig(t), 0) + 1
    E = sum(len(f) for f in F) // 2
    print(f'{name}: {len(V)} corners, {E} edges, {len(F)} faces (sizes {sorted(set(len(f) for f in F))}), Euler {len(V) - E + len(F)}; '
          f'{len(T)} heptahedra in {len(kinds)} kinds {sorted(kinds.values())}')
    ok = ok and len(V) - E + len(F) == 2 and len(T) == sum(len(f) for f in F) and len(F) == 12 + len(B)
    out[name] = {'die': {'vertices': V.tolist(), 'faces': F}}
    json.dump(out[name], open(f'../data/{name}.json', 'w'))
print('FINAL ok' if ok else 'FINAL FAIL (Euler, piece or face count)')
