"""Families inside the networks, exact (14 Dec 2026; with Claude (Anthropic)); replaces the floating-point families.py. The half-cube
grid: unit cubes of Z^3, each cut by u+v+w = s + 3/2 into H (lower, the DICTO Heptahedron) and W (upper, its window); all corners
rational. Neighbours: pieces whose faces meet in a polygon of positive area (exact rational polygon clipping and areas). All
connected sets of k = 1..KMAX pieces up to translation and the 12 symmetries of the cut grid. A set is convex iff its hull volume
is k/2: the hull is proposed by Qhull and CERTIFIED exactly (every triangle's plane has every point on one side, in rationals; the
triangles close up, each edge in two), and its volume summed exactly. For each convex union: faces (merged exact planes), corners
(points on three or more faces), edges (face pairs sharing two corners), Euler V - E + F = 2 checked. FINAL ok iff every hull is
certified, k = 1, 2 give the expected (the piece 7 faces 10 corners 15 edges; H + W = cube) and Euler holds for every convex union."""
import sys, itertools, numpy as np
from fractions import Fraction as Fr
from scipy.spatial import ConvexHull
KMAX = int(sys.argv[1]); h = Fr(1, 2)
HC = sorted({(Fr(0),) * 3} | {tuple(Fr(c) for c in p) for p in set(itertools.permutations((1, 0, 0))) | set(itertools.permutations((1, h, 0)))})
WC = sorted(tuple(1 - c for c in p) for p in HC)
sub = lambda a, b: tuple(x - y for x, y in zip(a, b)); dot = lambda a, b: sum(x * y for x, y in zip(a, b))
cross = lambda a, b: (a[1] * b[2] - a[2] * b[1], a[2] * b[0] - a[0] * b[2], a[0] * b[1] - a[1] * b[0])
def verts(p):
    kind, n = p; return [tuple(c + m for c, m in zip(q, n)) for q in (HC if kind == 'H' else WC)]
def normplane(nv, d):
    g = next(x for x in list(nv) + [d] if x != 0); return tuple(x / abs(g) for x in nv) + (d / abs(g),)
def hull(V):
    """exact certified hull of rational points V: (ok, volume, merged faces {plane: set of point indices})"""
    V = sorted(set(V)); A = np.array(V, float); H = ConvexHull(A)
    c = tuple(sum(v[i] for v in V) / len(V) for i in range(3)); vol = Fr(0); edges = {}; faces = {}; ok = True
    for simp in H.simplices:
        a, b, cc = (V[i] for i in simp); nv = cross(sub(b, a), sub(cc, a))
        if dot(nv, sub(c, a)) > 0: nv = tuple(-x for x in nv); b, cc = cc, b
        d = dot(nv, a); sg = [dot(nv, v) - d for v in V]
        ok &= all(x <= 0 for x in sg) and any(x != 0 for x in nv)
        vol += dot(sub(a, c), cross(sub(b, c), sub(cc, c))) / 6
        for e in ((a, b), (b, cc), (cc, a)): edges[frozenset(e)] = edges.get(frozenset(e), 0) + 1
        faces.setdefault(normplane(nv, d), set()).update(i for i, x in enumerate(sg) if x == 0)
    ok &= all(v == 2 for v in edges.values())
    return ok, vol, faces, V
def poly_faces(C):
    _, _, F, V = hull(C); return [(pl, [V[i] for i in idx]) for pl, idx in F.items()]
def order2d(P, nv):
    k = max(range(3), key=lambda i: abs(nv[i])); Q = [tuple(p[i] for i in range(3) if i != k) for p in P]
    cx, cy = sum(q[0] for q in Q) / len(Q), sum(q[1] for q in Q) / len(Q)
    import math
    Q.sort(key=lambda q: math.atan2(float(q[1] - cy), float(q[0] - cx)))     # order only; areas below are exact
    if sum(Q[i][0] * Q[(i + 1) % len(Q)][1] - Q[(i + 1) % len(Q)][0] * Q[i][1] for i in range(len(Q))) < 0: Q.reverse()
    return Q
def area(Q): return abs(sum(Q[i][0] * Q[(i + 1) % len(Q)][1] - Q[(i + 1) % len(Q)][0] * Q[i][1] for i in range(len(Q)))) / 2
def clip(S, Cl):
    for i in range(len(Cl)):
        a, b = Cl[i], Cl[(i + 1) % len(Cl)]; out = []
        side = lambda p: (b[0] - a[0]) * (p[1] - a[1]) - (b[1] - a[1]) * (p[0] - a[0])
        for j in range(len(S)):
            p, q = S[j], S[(j + 1) % len(S)]; sp_, sq = side(p), side(q)
            if sp_ >= 0: out.append(p)
            if (sp_ > 0 and sq < 0) or (sp_ < 0 and sq > 0):
                t = sp_ / (sp_ - sq); out.append((p[0] + t * (q[0] - p[0]), p[1] + t * (q[1] - p[1])))
        S = out
        if not S: return []
    return S
FP = {'H': poly_faces(HC), 'W': poly_faces(WC)}
def contact(p, q):
    best = (Fr(0), True)
    for pl1, P1 in FP[p[0]]:
        for pl2, P2 in FP[q[0]]:
            n1 = pl1[:3]; n2 = pl2[:3]
            if any(x + y != 0 for x, y in zip(n1, n2)): continue
            P1t = [tuple(c + m for c, m in zip(x, p[1])) for x in P1]; P2t = [tuple(c + m for c, m in zip(x, q[1])) for x in P2]
            if dot(n1, P1t[0]) != dot(n1, P2t[0]): continue
            A, B = order2d(P1t, n1), order2d(P2t, n1); I = clip(A, B); a = area(I) if len(I) >= 3 else Fr(0)
            if a > 0: best = (a, a == area(A) and a == area(B))
    return best
NB = {}; f2f = True
for kind in 'HW':
    p = (kind, (0, 0, 0)); NB[kind] = []
    for m in itertools.product((-1, 0, 1), repeat=3):
        for k2 in 'HW':
            q = (k2, m)
            if q == p: continue
            a, whole = contact(p, q)
            if a > 0: NB[kind].append(q); f2f &= whole
print('neighbours of H:', len(NB['H']), 'of W:', len(NB['W']), '; face to face inside a sector:', f2f, flush=True)
SYM = [(perm, neg) for perm in itertools.permutations(range(3)) for neg in (False, True)]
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
level = {canon([('H', (0, 0, 0))])}; ok = True; res = {}; allcert = True
for k in range(1, KMAX + 1):
    conv = []
    for S in level:
        cert, vol, F, V = hull([v for p in S for v in verts(p)]); allcert &= cert
        if vol == Fr(len(S), 2):
            on = {i: sum(1 for idx in F.values() if i in idx) for i in range(len(V))}
            cor = {i for i, c in on.items() if c >= 3}; Fl = list(F.values())
            E = sum(1 for a, b in itertools.combinations(Fl, 2) if len(a & b & cor) >= 2)
            ok &= len(cor) - E + len(Fl) == 2; conv.append((S, len(Fl), len(cor), E))
    res[k] = conv
    kinds = sorted(set((f, v, e) for _, f, v, e in conv))
    print(f"k = {k}: connected sets {len(level)}, convex {len(conv)}; (faces, corners, edges) kinds {kinds}; hulls certified {allcert}", flush=True)
    if k == KMAX: break
    nxt = set()
    for S in level:
        for kind, n in S:
            for k2, m in NB[kind]:
                q = (k2, tuple(a + b for a, b in zip(n, m)))
                if q not in S: nxt.add(canon(list(S) + [q]))
    level = nxt
ok &= allcert and len(res[1]) == 1 and res[1][0][1:] == (7, 10, 15)
ok &= any(f == 6 and v == 8 for _, f, v, _ in res.get(2, []))
print('FINAL ok' if ok else 'FINAL FAIL')
