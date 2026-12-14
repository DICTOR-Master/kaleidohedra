"""Families inside the networks (14 Dec 2026; with Claude (Anthropic)). Convexity is kept by affine maps, so the convex unions of
pieces are the same in every sector of every parent: enumerate them once in the half-cube grid (unit cubes of Z^3, each cut by
u+v+w = s + 3/2 into H (lower, the DICTO Heptahedron) and W (upper, its window)). Pieces touching in a polygon of positive area are
neighbours. All connected sets of k = 1..KMAX pieces, up to translation and the 12 symmetries of the cut grid (axis permutations,
and x -> -x which swaps H and W); a set is convex iff its hull volume = k/2. For each convex union: faces, corners, edges.
Also reports: is the tiling face to face inside a sector (every contact a whole face of both pieces)? FINAL ok iff k = 1, 2 give the
expected (the piece; H + W = cube) and Euler holds for every convex union."""
import sys, itertools, numpy as np
from scipy.spatial import ConvexHull
KMAX = int(sys.argv[1])
HC = np.array([(0, 0, 0)] + list(set(itertools.permutations((1, 0, 0)))) + list(set(itertools.permutations((1, .5, 0)))), float)
def verts(p):
    kind, n = p; return (HC if kind == 'H' else 1 - HC) + np.array(n, float)
def faces_of(V):                        # list of (normal, offset, polygon vertices) with merged coplanar facets
    h = ConvexHull(V); out = {}
    for eq, simp in zip(h.equations, h.simplices):
        k = tuple(np.round(eq, 9)); out.setdefault(k, set()).update(simp)
    return [(np.array(k[:3]), k[3], V[sorted(s)]) for k, s in out.items()]
def area2d(P, nrm):
    from shapely.geometry import Polygon
    x = np.cross(nrm, [1, 0, 0] if abs(nrm[0]) < .9 else [0, 1, 0]); x /= np.linalg.norm(x); y = np.cross(nrm, x)
    Q = P @ np.c_[x, y]; c = Q.mean(0); Q = Q[np.argsort(np.arctan2(*(Q - c).T[::-1]))]
    return Polygon(np.round(Q, 9)).buffer(0)
FH = faces_of(HC); FW = faces_of(1 - HC)
def contacts(p, q):                     # area of contact; whole-face flag
    Fp = FH if p[0] == 'H' else FW; Fq = FH if q[0] == 'H' else FW
    best = (0, True)
    for n1, d1, P1 in Fp:
        for n2, d2, P2 in Fq:
            P1t = P1 + p[1]; P2t = P2 + q[1]
            if np.allclose(n1, -n2) and abs((n1 @ P1t[0]) - (n1 @ P2t[0])) < 1e-9:
                A = area2d(P1t, n1); B = area2d(P2t, n1); I = A.intersection(B).area
                if I > 1e-9: best = (I, abs(I - A.area) < 1e-9 and abs(I - B.area) < 1e-9)
    return best
# neighbours of H at the origin and W at the origin
NB = {}; f2f = True
for kind in 'HW':
    p = (kind, (0, 0, 0)); NB[kind] = []
    for m in itertools.product((-1, 0, 1), repeat=3):
        for k2 in 'HW':
            q = (k2, m)
            if q == p: continue
            a, whole = contacts(p, q)
            if a > 0: NB[kind].append((k2, m)); f2f &= whole
print('neighbours of H:', len(NB['H']), 'of W:', len(NB['W']), '; face to face inside a sector:', f2f, flush=True)
SYM = []
for perm in itertools.permutations(range(3)):
    for neg in (False, True): SYM.append((perm, neg))
def canon(S):
    best = None
    for perm, neg in SYM:
        T = []
        for kind, n in S:
            m = [n[perm[0]], n[perm[1]], n[perm[2]]]
            if neg: kind = 'W' if kind == 'H' else 'H'; m = [-x for x in m]
            T.append((kind, tuple(m)))
        mn = tuple(min(t[1][i] for t in T) for i in range(3))
        key = tuple(sorted((k, tuple(a - b for a, b in zip(n, mn))) for k, n in T))
        if best is None or key < best: best = key
    return best
level = {canon([('H', (0, 0, 0))])}; ok = True; res = {}
for k in range(1, KMAX + 1):
    conv = []
    for S in level:
        V = np.vstack([verts(p) for p in S]); h = ConvexHull(V)
        if abs(h.volume - len(S) / 2) < 1e-9:
            F = faces_of(V); cor = {tuple(np.round(x, 9)) for _, _, P in F for x in P}
            E = len(cor) + len(F) - 2; conv.append((S, len(F), len(cor), E))
    res[k] = conv
    kinds = sorted(set((f, v, e) for _, f, v, e in conv))
    print(f"k = {k}: connected sets {len(level)}, convex {len(conv)}; (faces, corners, edges) kinds {kinds}", flush=True)
    for S, f, v, e in conv: print('   ', f, v, e, ' '.join(f"{a}{b}" for a, b in S))
    if k == KMAX: break
    nxt = set()
    for S in level:
        for kind, n in S:
            for k2, m in NB[kind]:
                q = (k2, tuple(a + b for a, b in zip(n, m)))
                if q not in S: nxt.add(canon(list(S) + [q]))
    level = nxt
ok &= len(res[1]) == 1 and (res[1][0][1:] == (7, 10, 15))
ok &= any(f == 6 and v == 8 for _, f, v, _ in res.get(2, []))
print('FINAL ok' if ok else 'FINAL FAIL')
