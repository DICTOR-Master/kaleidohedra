"""Part 2(b): closed walks at a node of the DICTO Heptahedra networks, exact integers.

THE GRAPH (our choice; the papers define pieces, not a graph): the corner graph of a
network = all corners of all pieces (heptahedra and windows) as vertices; all edges of
all pieces as segments, each split at every corner lying inside it; two vertices are
joined when they are the ends of one such minimal segment. (So a corner of one piece
lying on an edge of a neighbour is joined along that edge.)

NETWORKS
  #126/#136 networks round a parent (cones from the centre O over the faces, a face that
  is not a triangle split at its centre): in each cone (O, X, Y, Z) with frame
  a_i = (2/3)(X_i - O), the pieces H_n = C_n cap {sigma <= |n| + 3/2} and their windows
  W_n = C_n cap {sigma >= |n| + 3/2} (#136, Proposition 1), |n| <= S.
  Parents: tetrahedron, octahedron, cube (#126/#136), truncated octahedron and rhombic
  dodecahedron (the bcc and fcc Voronoi cells of #130). All rational.
  Periodic: the truncated-octahedron tiling by half-cubes (ladder draft, Proposition 1,
  Theorem 1): every unit cube of Z^3 cut by the hexagonal plane between its two corners
  in B = 2Z^3 u (2Z^3 + (1,1,1)).

COUNT: W_L(v) = (A^L)_{vv}, L = 0..LMAX, by propagation from v (W_{2k} = <x_k, x_k>,
W_{2k+1} = <x_k, x_{k+1}>, x_k = A^k e_v). Completeness check: every vertex at graph
distance <= LMAX//2 + 1 from v must be interior to the built region (all pieces
touching it built); otherwise the script refuses (FAIL).
Usage: network_walks.py OUT.json [LMAX]
"""
import json, sys, time
from fractions import Fraction
from math import gcd
from itertools import product, permutations
from collections import deque

LMAX = int(sys.argv[2]) if len(sys.argv) > 2 else 25
T0 = time.time()

# ---- half-cube Q edges, in units of 1/2 (Q = [0,2]^3 cap {x+y+z <= 3}) ----
def q_edges():
    E = []
    e = [(2, 0, 0), (0, 2, 0), (0, 0, 2)]
    def add(a, b):
        return tuple(x + y for x, y in zip(a, b))
    def mid(i, j):  # e_i + e_j/2 (in half units): 2 at i, 1 at j
        p = [0, 0, 0]; p[i] = 2; p[j] = 1; return tuple(p)
    O = (0, 0, 0)
    for i in range(3):
        E.append((O, e[i]))
        for j in range(3):
            if j != i:
                E.append((e[i], mid(i, j)))
    for i in range(3):
        for j in range(i + 1, 3):
            E.append((mid(i, j), mid(j, i)))          # pentagon diagonal / hexagon side
    for k in range(3):
        o = [x for x in range(3) if x != k]
        E.append((mid(k, o[0]), mid(k, o[1])))         # triangle side / hexagon side
    assert len(E) == 15
    return E

QE = q_edges()


def faces_to_cones(corners, faces):
    """corners: integer vectors; faces: lists of corner indices (cyclic order).
    Returns cones as (X, Y, Z) integer vectors scaled so face centres are integral."""
    sizes = sorted(set(len(f) for f in faces))
    m = 1
    for s in sizes:
        if s > 3:
            m = m * s // gcd(m, s)
    cones = []
    for f in faces:
        P = [tuple(m * c for c in corners[i]) for i in f]
        if len(f) == 3:
            cones.append(tuple(P))
        else:
            C = tuple(sum(p[k] for p in P) // len(P) for k in range(3))
            assert all(sum(p[k] for p in P) % len(P) == 0 for k in range(3))
            for a in range(len(P)):
                cones.append((C, P[a], P[(a + 1) % len(P)]))
    return cones


def convex_faces(corners):
    """Faces of the convex hull of integer points (brute force, exact)."""
    n = len(corners)
    V = corners
    def sub(a, b): return tuple(x - y for x, y in zip(a, b))
    def cross(a, b): return (a[1]*b[2]-a[2]*b[1], a[2]*b[0]-a[0]*b[2], a[0]*b[1]-a[1]*b[0])
    def dot(a, b): return sum(x * y for x, y in zip(a, b))
    planes = {}
    for i in range(n):
        for j in range(i + 1, n):
            for k in range(j + 1, n):
                nv = cross(sub(V[j], V[i]), sub(V[k], V[i]))
                if nv == (0, 0, 0):
                    continue
                g = gcd(gcd(abs(nv[0]), abs(nv[1])), abs(nv[2]))
                nv = tuple(x // g for x in nv)
                d = dot(nv, V[i])
                s = [dot(nv, v) - d for v in V]
                if all(x <= 0 for x in s):
                    pass
                elif all(x >= 0 for x in s):
                    nv = tuple(-x for x in nv); d = -d
                else:
                    continue
                planes[(nv, d)] = 1
    faces = []
    for (nv, d) in planes:
        on = [i for i in range(n) if dot(nv, V[i]) == d]
        # order cyclically around centroid
        c = [Fraction(sum(V[i][k] for i in on), len(on)) for k in range(3)]
        u = [Fraction(V[on[0]][k]) - c[k] for k in range(3)]
        w = cross(nv, u)
        import math
        def ang(i):
            p = [V[i][k] - c[k] for k in range(3)]
            return math.atan2(float(dot(p, w)), float(dot(p, u)))   # float only orders
        on.sort(key=ang)
        faces.append(on)
    return faces


def parent(name):
    if name == "tetrahedron":
        P = [(1, 1, 1), (1, -1, -1), (-1, 1, -1), (-1, -1, 1)]
    elif name == "octahedron":
        P = [(1, 0, 0), (-1, 0, 0), (0, 1, 0), (0, -1, 0), (0, 0, 1), (0, 0, -1)]
    elif name == "cube":
        P = list(product((-1, 1), repeat=3))
    elif name == "truncated_octahedron":
        P = sorted(set(q for p in permutations((2, 1, 0)) for s in product((-1, 1), repeat=3)
                       for q in [tuple(a * b for a, b in zip(p, s))]))
    elif name == "rhombic_dodecahedron":
        P = [p for p in product((-1, 1), repeat=3)] + \
            [tuple(2 * s if k == i else 0 for k in range(3)) for i in range(3) for s in (-1, 1)]
    return faces_to_cones(P, convex_faces(P))


def build_cone_network(cones, S):
    """Segments (in integer coordinates scaled by 6) and vertex sigma-levels (x2)."""
    segs = []
    sig = {}   # vertex -> min sigma*2 over cones where it appears
    for (X, Y, Z) in cones:
        A = (X, Y, Z)
        def to_space(h):   # h in half units of the frame; point = sum (h_i/2)(2/3)A_i
            return tuple(2 * (h[0] * X[k] + h[1] * Y[k] + h[2] * Z[k]) for k in range(3))
        # scale: (h/2)*(2/3)*A = h*A/3 ; times 6 -> 2*h*A
        for n in product(range(S + 1), repeat=3):
            s = sum(n)
            if s > S:
                continue
            base = tuple(2 * x for x in n)
            for piece in (0, 1):
                for (p, q) in QE:
                    if piece == 0:
                        hp = tuple(b + x for b, x in zip(base, p)); hq = tuple(b + x for b, x in zip(base, q))
                    else:
                        hp = tuple(b + 2 - x for b, x in zip(base, p)); hq = tuple(b + 2 - x for b, x in zip(base, q))
                    P_, Q_ = to_space(hp), to_space(hq)
                    segs.append((P_, Q_))
                    for v, h in ((P_, hp), (Q_, hq)):
                        sg = sum(h)
                        if v not in sig or sg < sig[v]:
                            sig[v] = sg
    return segs, sig


def build_TO_tiling(R):
    """Half-cube tiling of Z^3 (cut toward the two B corners), cubes with corner in [-R, R)^3.
    Coordinates scaled by 2."""
    segs = []
    sig = {}
    for n in product(range(-R, R), repeat=3):
        cube = [tuple(n[k] + b[k] for k in range(3)) for b in product((0, 1), repeat=3)]
        even = [c for c in cube if all(x % 2 == 0 for x in c)][0]
        odd = [c for c in cube if all(x % 2 == 1 for x in c)][0]
        for kp in (even, odd):
            sgn = tuple(1 if (n[k] == kp[k]) else -1 for k in range(3))
            for (p, q) in QE:
                P_ = tuple(2 * kp[k] + sgn[k] * p[k] for k in range(3))
                Q_ = tuple(2 * kp[k] + sgn[k] * q[k] for k in range(3))
                segs.append((P_, Q_))
                for v in (P_, Q_):
                    d = max(abs(x) for x in v)
                    sig[v] = d
    return segs, sig


def graph_from_segments(segs):
    V = set()
    for p, q in segs:
        V.add(p); V.add(q)
    adj = {}
    for p, q in segs:
        d = tuple(b - a for a, b in zip(p, q))
        g = 0
        for x in d:
            g = gcd(g, abs(x))
        pts = [p]
        for k in range(1, g):
            r = tuple(a + k * x // g for a, x in zip(p, d))
            if r in V:
                pts.append(r)
        pts.append(q)
        for a, b in zip(pts, pts[1:]):
            adj.setdefault(a, set()).add(b)
            adj.setdefault(b, set()).add(a)
    return adj


def closed_walks(adj, v0, LMAX):
    x = {v0: 1}
    xs = [x]
    for k in range(1, LMAX // 2 + 2):
        y = {}
        for v, c in x.items():
            for w in adj[v]:
                y[w] = y.get(w, 0) + c
        x = y
        xs.append(x)
    W = []
    for L in range(LMAX + 1):
        k = L // 2
        a, b = xs[k], xs[L - k]
        W.append(sum(c * b.get(v, 0) for v, c in a.items()))
    return W


def bfs(adj, v0, R):
    dist = {v0: 0}
    dq = deque([v0])
    while dq:
        v = dq.popleft()
        if dist[v] >= R:
            continue
        for w in adj[v]:
            if w not in dist:
                dist[w] = dist[v] + 1
                dq.append(w)
    return dist


def main():
    out = {"LMAX": LMAX, "graph": "corner graph: piece edges split at corners; heptahedra and windows", "networks": {}}
    R = LMAX // 2 + 1
    plan = [("tetrahedron", 14), ("octahedron", 14), ("cube", 14),
            ("truncated_octahedron", 17), ("rhombic_dodecahedron", 17)]
    if len(sys.argv) > 3:
        want = sys.argv[3].split(",")
        plan = [p for p in plan if p[0] in want]
    for name, S in plan:
        cones = parent(name)
        segs, sig = build_cone_network(cones, S)
        adj = graph_from_segments(segs)
        O = (0, 0, 0)
        dist = bfs(adj, O, R)
        maxsig2 = max(sig[v] for v in dist)
        complete = maxsig2 <= 2 * S - 2   # sigma <= S - 1 for every vertex in the ball
        W = closed_walks(adj, O, LMAX)
        out["networks"][name] = {"cones": len(cones), "S": S, "vertices": len(adj),
                                 "degree_at_centre": len(adj[O]),
                                 "max_sigma_in_ball": maxsig2 / 2, "complete": complete,
                                 "closed_walks_at_centre": W}
        print(name, len(cones), "cones", len(adj), "vertices", "deg", len(adj[O]),
              "complete", complete, round(time.time() - T0, 1), "s", flush=True)
        print("  ", W, flush=True)
    # periodic half-cube tiling
    Rb = 16
    if len(sys.argv) > 3 and "tiling" not in sys.argv[3].split(","):
        Rb = 0
    res = {}
    if Rb:
        segs, sig = build_TO_tiling(Rb)
        adj = graph_from_segments(segs)
    for label, v in ([] if not Rb else (("B_point_(0,0,0)", (0, 0, 0)), ("Z3_not_B_(1,0,0)", (2, 0, 0)),
                     ("edge_midpoint_(1,1/2,0)", (2, 1, 0)))):
        dist = bfs(adj, v, R)
        maxd = max(sig[w] for w in dist)
        W = closed_walks(adj, v, LMAX)
        res[label] = {"degree": len(adj[v]), "max_coord_in_ball_x2": maxd,
                      "complete": maxd <= 2 * Rb - 4, "closed_walks": W}
        print("TO tiling", label, "deg", len(adj[v]), "complete", maxd <= 2 * Rb - 4, W, flush=True)
    out["networks"]["half_cube_TO_tiling"] = res
    out["seconds"] = round(time.time() - T0, 1)
    ok = all(v.get("complete", True) for k, v in out["networks"].items() if k != "half_cube_TO_tiling") and \
        all(r["complete"] for r in res.values())
    out["FINAL"] = "ok" if ok else "FAIL (incomplete ball)"
    json.dump(out, open(sys.argv[1], "w"), indent=1)
    print("FINAL", out["FINAL"])


if __name__ == "__main__":
    main()
