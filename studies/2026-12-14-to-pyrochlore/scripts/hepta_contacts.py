"""DICTO 14 Dec 2026, reading 2 of "pyrochlore heptahedra could form icosahedral networks": first fact. Inside one cone of the DICTO
Heptahedra networks the heptahedron of cube n is H_n = {n_i <= x_i <= n_i + 1, x0 + x1 + x2 <= |n| + 3/2} (cone coordinates; the
cone's affine frame does not change which pieces touch or how). Exact rationals: for every offset m - n with entries in {-2..2},
the dimension of H_n meet H_m (2 face patch, 1 edge, 0 corner, -1 none), from the vertices of the intersection (all triples of
bounding planes solved exactly, kept if inside both). Checked at several n deep inside the cone (same answer = offset rule).
With Claude (Anthropic)."""
import itertools
from fractions import Fraction as Fr
def planes(n):          # a.x <= b
    P = []
    for i in range(3):
        e = [0, 0, 0]; e[i] = 1; P.append((tuple(e), n[i] + 1)); P.append((tuple(-x for x in e), -n[i]))
    P.append(((1, 1, 1), sum(n) + Fr(3, 2))); return P
def solve(A, b):
    import copy
    M = [list(map(Fr, A[i])) + [Fr(b[i])] for i in range(3)]
    for c in range(3):
        piv = next((r for r in range(c, 3) if M[r][c] != 0), None)
        if piv is None: return None
        M[c], M[piv] = M[piv], M[c]
        for r in range(3):
            if r != c and M[r][c] != 0:
                f = M[r][c] / M[c][c]; M[r] = [x - f * y for x, y in zip(M[r], M[c])]
    return tuple(M[i][3] / M[i][i] for i in range(3))
def meet_dim(n, m):
    P = planes(n) + planes(m); V = set()
    for tri in itertools.combinations(P, 3):
        x = solve([t[0] for t in tri], [t[1] for t in tri])
        if x is not None and all(sum(a * xi for a, xi in zip(p[0], x)) <= p[1] for p in P): V.add(x)
    if not V: return -1
    V = list(V); o = V[0]; D = [tuple(a - b for a, b in zip(v, o)) for v in V[1:]]
    r = 0; rows = [list(d) for d in D]
    for c in range(3):                                   # rank by elimination
        piv = next((i for i in range(r, len(rows)) if rows[i][c] != 0), None)
        if piv is None: continue
        rows[r], rows[piv] = rows[piv], rows[r]
        for i in range(len(rows)):
            if i != r and rows[i][c] != 0:
                f = rows[i][c] / rows[r][c]; rows[i] = [x - f * y for x, y in zip(rows[i], rows[r])]
        r += 1
    return r
res = {}
for n in ((3, 3, 3), (4, 3, 5), (5, 6, 4)):
    for d in itertools.product(range(-2, 3), repeat=3):
        if d == (0, 0, 0): continue
        k = meet_dim(n, tuple(a + b for a, b in zip(n, d)))
        res.setdefault(d, set()).add(k)
same = all(len(v) == 1 for v in res.values())
by = {}
for d, v in res.items():
    k = next(iter(v))
    if k >= 0: by.setdefault(k, []).append(d)
for k in sorted(by, reverse=True): print({2: 'face patch', 1: 'edge', 0: 'corner'}[k], len(by[k]), sorted(by[k]))
fcc = sorted([d for k in (2, 1) for d in by.get(k, [])])
expect = sorted({tuple(s * x for x in e) for s in (1, -1) for e in [(1, 0, 0), (0, 1, 0), (0, 0, 1), (1, -1, 0), (1, 0, -1), (0, 1, -1)]})
print('offset rule the same at every n:', same, '| face + edge offsets = the 12 fcc neighbours (+-e_i, +-(e_i - e_j)):', fcc == expect)
print('FINAL ok' if same and fcc == expect else 'FINAL FAIL')
