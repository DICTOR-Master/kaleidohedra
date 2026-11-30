# The DICTO Heptahedra network of a close-packed stacking (30 Nov 2026, DICTO "where do the heptahedra fit in with Dictonic bonds,
# hexagonality, network walks ... further research on the compute machine"; with Claude (Anthropic)).
# Every close-packed stacking splits into tetrahedra and octahedra; each cell into its face pyramids (= T and O DICTO Heptahedra
# before their corners are cut). Pyramids are joined when they share a face: the 3 siblings in the cell (faces sharing an edge)
# and the 1 across the base (the same face in the neighbouring cell): a 4-regular network. Question (cf. the Loop Equality, #102):
# are the closed-walk and non-backtracking closed-walk counts at each kind of pyramid the same for every stacking?
# Model: periodic N x N triangular layers, stacking word repeated to a period P; atom = (layer, a, b); cells found from the
# layer offsets exactly (integer coordinates in thirds of the lattice spacing).
import sys, itertools, collections, numpy as np
from scipy.sparse import csr_matrix
N = int(sys.argv[1]) if len(sys.argv) > 1 else 12; KMAX = int(sys.argv[2]) if len(sys.argv) > 2 else 12
OFF = {'A': 0, 'B': 1, 'C': 2}
def build(word, reps):
    W = (word * reps); P = len(W)
    pos = lambda l, a, b: ((3 * a + OFF[W[l % P]]) % (3 * N), (3 * b + OFF[W[l % P]]) % (3 * N))
    atoms = {}; PL = {}
    for l in range(P):
        for a in range(N):
            for b in range(N): atoms[(l, pos(l, a, b))] = (l, a, b); PL[(l, a, b)] = pos(l, a, b)
    cells = []
    for l in range(P):
        m = (l + 1) % P
        tris = {}
        for L in (l, m):
            for a in range(N):
                for b in range(N):
                    up = [(L, a, b), (L, (a + 1) % N, b), (L, a, (b + 1) % N)]
                    dn = [(L, (a + 1) % N, b), (L, a, (b + 1) % N), (L, (a + 1) % N, (b + 1) % N)]
                    s = OFF[W[L % P]]
                    tris[(L, ((3 * a + 1 + s) % (3 * N), (3 * b + 1 + s) % (3 * N)))] = up
                    tris[(L, ((3 * a + 2 + s) % (3 * N), (3 * b + 2 + s) % (3 * N)))] = dn
        used = set()
        for (L, c), T in tris.items():
            other = m if L == l else l
            if (other, c) in atoms:
                V = T + [atoms[(other, c)]]; cells.append(('T', [frozenset(f) for f in itertools.combinations(V, 3)])); used.add((L, c))
        for (L, c), T in tris.items():
            if L != l or (L, c) in used: continue
            if (m, c) in tris and (m, c) not in used:
                Tb, Tt = T, tris[(m, c)]
                def d2(p, q):
                    dx = (p[0] - q[0]) % (3 * N); dy = (p[1] - q[1]) % (3 * N); dx = min(dx, 3 * N - dx); dy = min(dy, 3 * N - dy)
                    return dx * dx + dy * dy + dx * dy * (1 if (p[0] - q[0]) * (p[1] - q[1]) >= 0 else -1) * 0
                def near(pair, cand):
                    mid = None; best = None
                    for z in cand:
                        sc = d2(PL[pair[0]], PL[z]) + d2(PL[pair[1]], PL[z])
                        if best is None or sc < best[0]: best = (sc, z)
                    return best[1]
                F = [frozenset(Tb), frozenset(Tt)]
                for e in itertools.combinations(Tb, 2): F.append(frozenset(list(e) + [near(e, Tt)]))
                for e in itertools.combinations(Tt, 2): F.append(frozenset(list(e) + [near(e, Tb)]))
                cells.append(('O', F))
    return cells, P
def network(cells):
    faces_of = lambda kind, V: ([frozenset(f) for f in itertools.combinations(V, 3)] if kind == 'T' else
                                [f for f in map(frozenset, itertools.combinations(V, 3)) if all(_adj(x, y) for x, y in itertools.combinations(f, 2))])
    nodes = []; idx = {}; byface = collections.defaultdict(list)
    for ci, (kind, FS) in enumerate(cells):
        for f in FS:
            idx[(ci, f)] = len(nodes); nodes.append((ci, kind, f)); byface[f].append(len(nodes) - 1)
    E = set()
    for ci, (kind, V) in enumerate(cells):
        fs = [f for (c, f) in idx if c == ci] if False else None
    percell = collections.defaultdict(list)
    for (ci, f), i in idx.items(): percell[ci].append((f, i))
    for ci, lst in percell.items():
        for (f, i), (g, j) in itertools.combinations(lst, 2):
            if len(f & g) == 2: E.add((min(i, j), max(i, j)))
    for f, lst in byface.items():
        if len(lst) == 2: E.add(tuple(sorted(lst)))
    n = len(nodes); r = [e[0] for e in E] + [e[1] for e in E]; c = [e[1] for e in E] + [e[0] for e in E]
    A = csr_matrix((np.ones(len(r), dtype=np.int64), (r, c)), shape=(n, n))
    return nodes, A
POS = {}
def _adj(x, y): return True
def run(word):
    cells, P = build(word, max(1, 12 // len(word)) if len(word) <= 12 else 1)
    # octahedron faces: the 8 triangles whose 3 atoms are pairwise neighbours; neighbours = distance-1 atoms (in-layer or adjacent layer)
    global _adj
    def _adj(x, y):
        (l1, a1, b1), (l2, a2, b2) = x, y
        if l1 == l2:
            da, db = (a1 - a2) % N, (b1 - b2) % N
            return (da, db) in {(1, 0), (0, 1), (N - 1, 0), (0, N - 1), (1, N - 1), (N - 1, 1)}
        return True                                   # within one octahedron, atoms of different layers: an edge unless opposite
    nodes, A = network(cells)
    deg = np.asarray(A.sum(1)).ravel()
    kinds = [(k, 'base' if len({v[0] for v in f}) == 1 else 'side') for (_, k, f) in nodes]
    # closed walks and non-backtracking closed walks at each node, k = 1..KMAX
    n = A.shape[0]; I = np.eye(n, dtype=object) if False else None
    Ad = A.toarray().astype(np.float64)   # counts stay far below 2^53: exact in floating point, and fast (BLAS)
    Dm = np.diag(deg).astype(np.float64)
    Pw = np.eye(n); prev, cur = np.eye(n), Ad.copy(); nb = [None, cur.copy()]
    cw = {}; nbw = {}
    for k in range(1, KMAX + 1):
        Pw = Pw @ Ad; cw[k] = np.diag(Pw)
        if k == 1: nbw[k] = np.diag(cur)
        else:
            if k == 2: nxt = Ad @ Ad - Dm
            else: nxt = cur @ Ad - prev @ (Dm - np.eye(n))
            prev, cur = cur, nxt; nbw[k] = np.diag(cur)
    res = {}
    for kd in sorted(set(kinds)):
        sel = [i for i, x in enumerate(kinds) if x == kd]
        res[kd] = ([sorted(set(int(round(cw[k][i])) for i in sel)) for k in range(2, KMAX + 1, 2)], [sorted(set(int(round(nbw[k][i])) for i in sel)) for k in range(3, KMAX + 1)])
    return len(cells), n, sorted(set(deg.tolist())), res
out = {}; DEGOK = True
def from_ch(ch):
    seq = [0, 1]
    for x in ch[1:]:
        seq.append(seq[-2] if x == 'h' else 3 - seq[-1] - seq[-2])
    return ''.join('ABC'[i] for i in seq[:len(ch)])
fib = 'c'
a, b = 'c', 'ch'
while len(b) < 13: a, b = b, b + a
while len(b) < 40: a, b = b, b + a
FIB = next(from_ch(b[:L]) for L in range(13, 40) if from_ch(b[:L])[0] != from_ch(b[:L])[-1])
for word in ('ABC', 'AB', 'ABCB', FIB):
    nc, n, dg, res = run(word)
    out[word] = res; DEGOK &= dg == [4]
    print(f"{word}: cells {nc}, pyramids {n}, degrees {dg}", flush=True)
    for kd, (c, b) in res.items(): print(f"   {kd}: closed walks (even k) {c[:5]} ...; non-backtracking closed walks k=3.. {b[:6]} ...")
same_cw = same_nb = True
for kd in out['ABC']:
    for w in out:
        if w == 'ABC' or kd not in out[w]: continue
        cw0, nb0 = out['ABC'][kd]; cw1, nb1 = out[w][kd]
        fc = next((2 * (i + 1) for i in range(len(cw0)) if cw0[i] != cw1[i]), None); fn = next((i + 3 for i in range(len(nb0)) if nb0[i] != nb1[i]), None)
        same_cw &= fc is None; same_nb &= fn is None
        print(f"  {kd} {w} vs ABC: closed walks first differ at length {fc}; non-backtracking first differ at length {fn}")
print(f"closed-walk counts the same for every stacking: {same_cw}; non-backtracking counts the same: {same_nb}")
print(f'Fibonacci stretch used: {FIB}')
print('FINAL ok' if DEGOK else 'FINAL FAIL (network not 4-regular: model error)')
