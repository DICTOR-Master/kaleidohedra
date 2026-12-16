import json, math
from collections import Counter
b = 1.0; a = b * math.sqrt(8 / 3); a1 = (a, 0.0); a2 = (a / 2, a * math.sqrt(3) / 2)
def ball(stack, k0, u0, N):
    p = len(stack); L = ['ABC'.index(c) for c in stack]; D = [(1, 1), (-2, 1), (1, -2)]
    eps = lambda k: 1 if (L[(k + 1) % p] - L[k % p]) % 3 == 1 else -1
    def nbrs(v):
        k, x, y, u = v
        if u: e = eps(k); return [(k, x, y, 0)] + [(k + 1, x + e * a_, y + e * b_, 0) for a_, b_ in D]
        e = eps(k - 1); return [(k, x, y, 1)] + [(k - 1, x - e * a_, y - e * b_, 1) for a_, b_ in D]
    v0 = (k0, L[k0], L[k0], u0); dist = {v0: 0}; front = [v0]
    for n in range(1, N + 1):
        nf = []
        for v in front:
            for w in nbrs(v):
                if w not in dist: dist[w] = n; nf.append(w)
        front = nf
    def pos(v):
        k, x, y, u = v; X = (x * a1[0] + y * a2[0]) / 3; Y = (x * a1[1] + y * a2[1]) / 3
        Z = (k - k0) * 4 * b / 3 + u * b
        return [round(X, 4), round(Z, 4), round(Y, 4)]
    p0 = pos(v0); atoms = [[*[c - d for c, d in zip(pos(v), p0)], n, 2 * (v[0] - k0) + v[3] - u0] for v, n in dist.items()]
    idx = {v: i for i, v in enumerate(dist)}
    bonds = sorted({tuple(sorted((idx[v], idx[w]))) for v in dist for w in nbrs(v) if w in dist})
    tab = Counter((at[4], at[3]) for at in atoms)
    hc = ''.join('h' if stack[(i - 1) % p] == stack[(i + 1) % p] else 'c' for i in range(p))
    labels = {j: hc[(k0 + (j + u0) // 2) % p] for j in range(-2 * N, 2 * N + 1)}
    return dict(atoms=atoms, bonds=bonds, tab={f'{j},{n}': c for (j, n), c in tab.items()}, labels=labels)
N = 6
D = {'A': ball('ABAC', 1, 0, N), 'B': ball('ABACBABC', 3, 0, N), 'N': N}
open('data.js', 'w').write('window.SH=' + json.dumps(D) + ';')
print({k: len(v['atoms']) for k, v in D.items() if k != 'N'})
