"""Andreini step 4 (DICTO 14 Dec 2026 "make it so!"): honeycombs of tetrahedra and octahedra from close-packed layers, exact.
Layer coordinates (i, j, k): k counts layers; layer k holds the points (i, j) + o_k with whole i, j and offset o_k in {0, s, 2s},
s = (1/3, 1/3). The metric is the Gram matrix GRAM = [[1, 1/2, 0], [1/2, 1, 0], [0, 0, 2/3]] (unit edges; layer spacing sqrt(2/3)),
so every position, centre and dot product is rational. Between layers k and k+1 (offset step +s or -s) each triangle of the lower
layer whose centroid lies under an upper point is a tetrahedron pointing up, each upper triangle over a lower point a tetrahedron
pointing down, and each remaining lower triangle with the upper triangle over it (same centroid) an octahedron. Stackings:
  octet  (control, ABC: steps +s, +s, +s; must give Grünbaum's alternated cubic, G1);
  G2     (gyrated alternated cubic, AB: steps +s, -s).
Certified as in build_cache.py: census (T, O only), every face of an inner cell shared by exactly two cells, one translation repeat
filled exactly (sum of cell volumes = |det B|, volumes in layer coordinates, ratios kept by the linear map). Saves cache/<name>.pkl
with the GRAM for split2.py. With Claude (Anthropic)."""
import sys, pickle, itertools, os
from fractions import Fraction as F
from collections import Counter, defaultdict
GRAM = ((F(1), F(1, 2), F(0)), (F(1, 2), F(1), F(0)), (F(0), F(0), F(2, 3)))
def gdot(a, b): return sum(a[i] * GRAM[i][j] * b[j] for i in range(3) for j in range(3))
def sub(a, b): return tuple(x - y for x, y in zip(a, b))
def det3(a, b, c): return a[0]*(b[1]*c[2]-b[2]*c[1]) - a[1]*(b[0]*c[2]-b[2]*c[0]) + a[2]*(b[0]*c[1]-b[1]*c[0])
S = (F(1, 3), F(1, 3))
STACK = {'octet': [1, 1, 1], 'G2': [1, -1]}
def offsets(steps, K):
    o = [(F(0), F(0))]
    for k in range(1, K):
        st = steps[(k - 1) % len(steps)]; p = o[-1]
        o.append(tuple((p[t] + st * S[t]) % 1 for t in range(2)))
    return o
def tris(R):
    for i in range(-R, R):
        for j in range(-R, R):
            yield ((i, j), (i + 1, j), (i, j + 1)); yield ((i + 1, j), (i, j + 1), (i + 1, j + 1))
def centroid(ps): return tuple(sum(p[t] for p in ps) / len(ps) for t in range(3))
def build(name, R=7, K=None):
    steps = STACK[name]; per = len(steps) if sum(steps) % 3 == 0 else 3 * len(steps)
    K = K or 4 * per + 4; o = offsets(steps, K + 1); cells = []; Z = K // 2     # layers centred on z = 0 (split2 needs the doubled repeat)
    for k in range(K):
        lo, up = o[k], o[k + 1]
        def P(t, off, kk): return (t[0] + off[0], t[1] + off[1], F(kk - Z))
        upper = {}
        for t in tris(R + 1):                       # upper triangles by centroid
            ps = [P(v, up, k + 1) for v in t]; upper[centroid(ps)[:2]] = ps
        uppts = {(P((i, j), up, k + 1))[:2] for i in range(-R - 1, R + 2) for j in range(-R - 1, R + 2)}
        lowpts = {(P((i, j), lo, k))[:2] for i in range(-R - 1, R + 2) for j in range(-R - 1, R + 2)}
        for t in tris(R):
            ps = [P(v, lo, k) for v in t]; c2 = centroid(ps)[:2]
            if c2 in uppts: cells.append(('Tu', ps + [(c2[0], c2[1], F(k + 1 - Z))]))
            elif c2 in upper: cells.append(('O', ps + upper[c2]))
        for t in tris(R):
            ps = [P(v, up, k + 1) for v in t]; c2 = centroid(ps)[:2]
            if c2 in lowpts: cells.append(('Td', ps + [(c2[0], c2[1], F(k - Z))]))
    return cells, per
def faces_of(kd, ps):
    if kd != 'O': return [frozenset(c) for c in itertools.combinations(ps, 3)]
    L, U = ps[:3], ps[3:]; fs = [frozenset(L), frozenset(U)]
    for A, Bv in ((L, U), (U, L)):
        for p, q in itertools.combinations(A, 2):
            u = [w for w in Bv if gdot(sub(w, p), sub(w, p)) == 1 and gdot(sub(w, q), sub(w, q)) == 1]
            assert len(u) == 1; fs.append(frozenset((p, q, u[0])))
    assert len(set(fs)) == 8; return fs
def volume(fs, P):
    return sum(abs(det3(*[sub(v, P) for v in f])) for f in fs) / 6
def run(name):
    cells, per = build(name); info = []
    for kd, ps in cells:
        P = centroid(ps); fs = faces_of(kd, ps)
        info.append({'k': kd, 'P': P, 'faces': [(None, None, f) for f in fs], 'kind': 'T' if kd != 'O' else 'O', 'vol': volume(fs, P)})
    census = Counter(c['kind'] for c in info); fm = Counter(f for c in info for _, _, f in c['faces'])
    K = max(c['P'][2] for c in info)
    inner = [c for c in info if max(abs(c['P'][0]), abs(c['P'][1])) <= 5 and abs(c['P'][2]) <= K - 1]
    pair = all(fm[f] == 2 for c in inner for _, _, f in c['faces'])
    B = ((1, 0, 0), (0, 1, 0), (0, 0, per)); det = per
    reps = {}
    for c in info:
        key = (c['k'], c['P'][0] % 1, c['P'][1] % 1, c['P'][2] % per); reps.setdefault(key, c)
    vol = sum(c['vol'] for c in reps.values())
    tv = next(c['vol'] for c in info if c['kind'] == 'T'); ov = next(c['vol'] for c in info if c['kind'] == 'O')
    ok = set(census) == {'T', 'O'} and pair and vol == det and ov == 4 * tv
    pickle.dump({'name': name, 'info': info, 'B': B, 'det': det, 'gram': GRAM}, open(f'cache/{name}.pkl', 'wb'))
    print(f'{name}: cells {dict(census)} faces paired {pair} repeat volume {vol} = det {det}: {vol == det}; O = 4 T: {ov == 4 * tv}; {"OK" if ok else "FAIL"}', flush=True)
    return ok
if __name__ == '__main__':
    os.makedirs('cache', exist_ok=True)
    ok = all([run(n) for n in (sys.argv[1:] or list(STACK))])
    print('FINAL ok' if ok else 'FINAL FAIL')
