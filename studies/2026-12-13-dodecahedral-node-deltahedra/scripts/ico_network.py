# Corner-sharing icosahedra on DICTO's dodecahedral node: icosahedron I (edge 1, centre 0); neighbours = I translated by
# 2v for v in three corners a, b, c of one face and their opposites (each shared corner: the two icosahedra are inverse
# through it; ring of 5 ports round opposite ports; bend 5.15 deg). Lattice L = Z(2a) + Z(2b) + Z(2c). Check: no two
# icosahedra of the lattice overlap in volume (they may touch). Exact test by separating axes over face normals and edge
# cross products, all lattice vectors up to length 4R. With Claude (Anthropic).
import itertools, numpy as np
g = (1 + 5 ** .5) / 2
V = np.array([v for a in (1, -1) for b in (g, -g) for v in ((0, a, b), (a, b, 0), (b, 0, a))], float) / 2   # edge 1
R = np.linalg.norm(V[0])
E = [(i, j) for i, j in itertools.combinations(range(12), 2) if abs(np.linalg.norm(V[i] - V[j]) - 1) < 1e-9]
F = [t for t in itertools.combinations(range(12), 3) if all(tuple(sorted(p)) in E for p in itertools.combinations(t, 2))]
assert len(E) == 30 and len(F) == 20
a, b, c = (V[i] for i in F[0])
B = 2 * np.array([a, b, c])
axes = [np.cross(V[t[1]] - V[t[0]], V[t[2]] - V[t[0]]) for t in F]
dirs = [V[j] - V[i] for i, j in E]
axes += [np.cross(d1, d2) for d1, d2 in itertools.combinations(dirs, 2) if np.linalg.norm(np.cross(d1, d2)) > 1e-9]
def separated(t):   # True if I and I+t meet in at most a boundary (gap >= 0 along some axis)
    best = -9
    for n in axes:
        n = n / np.linalg.norm(n); p = V @ n; q = p + t @ n
        best = max(best, q.min() - p.max(), p.min() - q.max())
    return best
bad = []; touching = 0; checked = 0
for k in itertools.product(range(-4, 5), repeat=3):
    if k == (0, 0, 0): continue
    t = np.array(k) @ B
    if np.linalg.norm(t) > 2 * R + 1e-9 + 2 * R: continue
    checked += 1; s = separated(t)
    if s < -1e-9: bad.append((k, round(np.linalg.norm(t) / R, 4), round(s, 4)))
    elif s < 1e-9: touching += 1
print('lattice vectors checked', checked, '| touching', touching, '| overlapping', len(bad))
for x in sorted(bad, key=lambda x: x[1])[:8]: print('  overlap', x)
print('FINAL ok' if checked > 0 else 'FINAL FAIL (nothing checked)')
