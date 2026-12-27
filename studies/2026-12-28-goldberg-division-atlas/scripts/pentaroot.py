"""Roots of the pentagon prisms (DICTO 28 Dec: every Goldberg parent is a perfect space-filler). A right prism over a
tiling pentagon is a part of a Fedorov hexagonal (or quadrilateral) prism exactly when some union of copies of the pentagon,
one from each translation class of its tiling, is a CONVEX centrally symmetric hexagon or parallelogram. Search (float, a
LEAD only): for random generic members of Reinhardt's types 1-5 (Part III normal forms), all connected unions of one tile
per class in a patch of the isohedral tiling; report convex centrally symmetric unions. With Claude (Anthropic)."""
import numpy as np, itertools, random, sys
from shapely.geometry import Polygon
from shapely.ops import unary_union
S3 = np.sqrt(3)
def rot(t): c, s = np.cos(t), np.sin(t); return np.array([[c, -s], [s, c]])
def aff(M, v=(0, 0)): return (np.array(M, float), np.array(v, float))
def comp(g, h): return (g[0] @ h[0], g[0] @ h[1] + g[1])
def act(g, P): return [g[0] @ p + g[1] for p in P]
def cr2(a, b): return a[0]*b[1] - a[1]*b[0]
def convex(P):
    n = len(P); s = [cr2(P[(i+1)%n]-P[i], P[(i+2)%n]-P[(i+1)%n]) for i in range(n)]
    return all(x > 1e-6 for x in s) or all(x < -1e-6 for x in s)
def half_turn(c): return aff(-np.eye(2), 2*np.asarray(c))
def type1():   # A+B+C = 2pi: pair by the half-turn about the midpoint of DE; lattice from the hexagon
    while True:
        A, B, C = np.array([0., 0]), np.array([random.uniform(.5, 2), random.uniform(-1, -.1)]), np.array([random.uniform(1, 3), random.uniform(-.5, .5)])
        u = np.array([random.uniform(-1, 1), 1.]); D = C + random.uniform(.5, 2)*u; E = A + random.uniform(.5, 2)*u
        P = [A, B, C, D, E]
        if convex(P): break
    s = half_turn((D+E)/2); Q = act(s, P)          # hexagon A B C | C' B' A' ; translations C->A' etc.
    L1 = Q[0] - C; L2 = Q[2] - A                   # A' - C, C' - A
    return P, [aff(np.eye(2)), s], (L1, L2)
def type2():
    while True:
        a2, b1, b2, lam = random.uniform(.2, 1.5), random.uniform(-1, 1.5), random.uniform(.2, 1.5), random.uniform(.1, .9)
        g = aff([[1, 0], [0, -1]], (1, 0)); A = np.array([0, a2]); B = np.array([b1, b2]); D = np.array([-1, -a2]); Dp = np.array([-2, a2])
        C = B + lam*(Dp - B); E = g[0] @ C + g[1]; P = [A, B, C, D, E]
        if convex(P): break
    sg = half_turn((A+B)/2)
    return P, [aff(np.eye(2)), g, sg, comp(sg, g)], (np.array([2., 0]), np.array([0, 2*(a2+b2)]))
def type3():
    while True:
        e = random.uniform(.05, .95); eu = lambda p: np.array([p[0]+p[1]/2, S3*p[1]/2])
        B, C, D, E = eu((-(1-e), 1-e)), eu((0, 0)), eu((1, 0)), eu((1, e)); m, w = (B+E)/2, (E-B)/2
        A = m + np.array([-w[1], w[0]])/S3; P = [p - A for p in (A, B, C, D, E)]
        if convex(P): break
    R = rot(2*np.pi/3); G = [aff(np.eye(2)), aff(R), aff(R@R)]
    return P, G, ((np.eye(2)-R) @ P[2], (np.eye(2)-R) @ P[3])
def type4():
    while True:
        b1, b2 = random.uniform(0, 1), random.uniform(-.6, 0)
        if b1+b2 > .02 and b1-b2 < .98 and b2 < -.02: break
    P = [np.array(p, float) for p in [(0, 0), (b1, b2), (1, 0), (1+b2, 1-b1), (-b2, b1)]]
    R = rot(np.pi/2); return P, [aff(np.linalg.matrix_power(R, k)) for k in range(4)], (np.array([1., -1]), np.array([1., 1]))
def type5():
    while True:
        c1, c2 = random.uniform(0, 2), random.uniform(-2, 0)
        if S3*c1+c2 > 0 and S3*c1+3*c2 < 0 and S3*(c1*c1-c1+c2*c2)+c2 > 0: break
    E = np.array([1., 0]); B = rot(-np.pi/3) @ E; C = np.array([c1, c2]); D = C + rot(-2*np.pi/3) @ (B - C)
    P = [np.array([0., 0]), B, C, D, E]
    R = rot(np.pi/3); t = (np.eye(2) - rot(2*np.pi/3)) @ C
    return P, [aff(np.linalg.matrix_power(R, k)) for k in range(6)], (t, R @ t)
def search(P, G, L, N=3, m=1):
    tiles = []
    for ci, g in enumerate(G):
        for n1 in range(-N, N+1):
            for n2 in range(-N, N+1):
                Q = Polygon(act(g, P)); Q = Polygon(np.array(Q.exterior.coords) + n1*L[0] + n2*L[1])
                tiles.append((ci, Q))
    k = len(G); start = [i for i, (c, Q) in enumerate(tiles) if c == 0 and Q.centroid.distance(Polygon(P).centroid) < 1e-6][0]
    adj = {i: [j for j in range(len(tiles)) if j != i and tiles[i][1].distance(tiles[j][1]) < 1e-9 and tiles[i][1].intersection(tiles[j][1]).length > 1e-6] for i in range(len(tiles)) if tiles[i][1].centroid.distance(tiles[start][1].centroid) < 12}
    found, seen = [], set()
    def grow(S, cls):
        key = frozenset(S)
        if key in seen: return
        seen.add(key)
        if len(S) == m*k:
            U = unary_union([tiles[i][1] for i in S])
            if U.geom_type != 'Polygon' or len(U.interiors): return
            U = U.simplify(1e-9)
            if abs(U.convex_hull.area - U.area) > 1e-7: return
            V = np.array(U.exterior.coords)[:-1]; c = V.mean(0)
            if len(V) in (4, 6) and all(min(np.linalg.norm(2*c - v - w) for w in V) < 1e-6 for v in V): found.append((len(V), sorted(S)))
            return
        for i in S:
            for j in adj.get(i, []):
                if j not in S and cls.count(tiles[j][0]) < m: grow(S | {j}, tuple(sorted(cls + (tiles[j][0],))))
    grow(frozenset([start]), (0,))
    return found
random.seed(int(sys.argv[1]) if len(sys.argv) > 1 else 1)
M = int(sys.argv[2]) if len(sys.argv) > 2 else 1
TY = sys.argv[3].split(',') if len(sys.argv) > 3 else ['1', '2', '3', '4', '5']
for name, f in [('type 1', type1), ('type 2', type2), ('type 3', type3), ('type 4', type4), ('type 5', type5)]:
    if name[-1] not in TY: continue
    res = []
    for trial in range(int(sys.argv[4]) if len(sys.argv) > 4 else 6):
        P, G, L = f(); fd = search(P, G, L, m=M); res.append(len(fd))
        if trial == 0 and fd: ex = fd[0]
    print(f'{name}: m = {M} cells, copies per cell {len(G)}; members with a convex centrally symmetric union: {sum(1 for r in res if r)} of {len(res)} (counts {res})', flush=True)
