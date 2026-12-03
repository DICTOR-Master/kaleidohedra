# DICTO 3 Dec: "yes ... then the chiral sets" and "it seems a kind of permutahedron connection again".
# With Claude (Anthropic). (1) Chiral Goldberg cages GP(h,k): take the geodesic triangulation of class (h,k) on the icosahedron
# (triangular lattice laid on each face so that a face edge is h e1 + k e2), project to the unit sphere, take the convex hull;
# check its counts (10T + 2 corners, 20T triangles, 12 corners of degree 5, the rest 6); cut from the centre into
# tetrahedra and heptahedra; the body's bond network (pentagon contacts, model of skin_cages.py, checked geometrically in
# geom_check.py) is then the dual: GP(h,k). Skins: GP((d+1)h, (d+1)k). Piece shapes: classes up to rotation and up to mirror.
# (2) Cube build (centre, face centre, edge): body network vs the truncated octahedron (permutahedron of order 4).
import sys, itertools, math, collections
import os
sys.argv = ["x"]; src = open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "skin_cages.py")).read().split("ok = True")[0]; exec(src)
import numpy as np
from scipy.spatial import ConvexHull
def graph_from_tets(T, d):
    global tetrahedra
    old = tetrahedra; tetrahedra = lambda name: T
    try: return skin_graph("X", d)
    finally: tetrahedra = old
def icosa_faces():
    V = [np.array(v, float) for v in icosa()]; F = faces(icosa(), 2.0); return V, F
def geodesic(h, k):
    V, F = icosa_faces(); pts = []
    for f in F:
        A, B, C = (V[i] for i in f)
        # orient so that A,B,C is counterclockwise seen from outside
        if np.dot(np.cross(B - A, C - A), A) < 0: B, C = C, B
        # lattice: B - A = h e1 + k e2, C - A = -k e1 + (h + k) e2 (the 60 degree turn of the same lattice vector)
        M = np.array([[h, k], [-k, h + k]], float); e = np.linalg.solve(M, np.array([B - A, C - A]))
        e1, e2 = e[0], e[1]
        N = h + k + 1
        for i in range(-N, 2 * N):
            for j in range(-N, 2 * N):
                p = A + i * e1 + j * e2
                # barycentric in ABC
                Mb = np.array([B - A, C - A, np.cross(B - A, C - A)]).T; c = np.linalg.solve(Mb, p - A)
                if c[0] >= -1e-9 and c[1] >= -1e-9 and c[0] + c[1] <= 1 + 1e-9 and abs(c[2]) < 1e-9: pts.append(p / np.linalg.norm(p))
    U = []
    for p in pts:
        if not any(np.linalg.norm(p - q) < 1e-7 for q in U): U.append(p)
    return np.array(U)
def tets_from_hull(P):
    H = ConvexHull(P); T = []
    deg = collections.Counter()
    for s in H.simplices:
        A, B, C = P[s[0]], P[s[1]], P[s[2]]
        if np.dot(np.cross(B - A, C - A), A) < 0: s = (s[0], s[2], s[1])   # every triangle counterclockwise seen from outside
        T.append(tuple(tuple(P[i]) for i in s))
        for i in s: deg[i] += 1
    return T, H, deg
def shape_classes(T):
    def inv(tri, mirror):
        A, B, C = (np.array(x) for x in tri)
        perms = [(A, B, C), (B, C, A), (C, A, B)]
        if mirror: perms += [(A, C, B), (C, B, A), (B, A, C)]
        out = []
        for X, Y, Z in perms:
            s = np.sign(np.dot(np.cross(Y - X, Z - X), X)) if not mirror else 0
            out.append(tuple(round(v, 6) for v in (np.linalg.norm(X), np.linalg.norm(Y), np.linalg.norm(Z),
                                                    np.linalg.norm(Y - X), np.linalg.norm(Z - Y), np.linalg.norm(X - Z), s)))
        return min(out)
    return len({inv(t, False) for t in T}), len({inv(t, True) for t in T})
def handedness(T):
    """Mirror-plane and mirror-image test per shape class. Every triangle is counterclockwise seen from outside (tets_from_hull), so
    the cyclic signature (corner radii, side lengths) up to rotation of the labels is a class up to rotation; the same read clockwise
    is the class of the mirror image. A class has a mirror plane exactly when the two signatures agree (Corollary 2: an improper
    symmetry of the piece is a mirror); otherwise it is handed, and we test whether its mirror image occurs in the set.
    The triangle (equilateral, isosceles, scalene) is printed beside it: with all corners on the unit sphere, isosceles or
    equilateral gives the mirror plane through O, a scalene triangle none. Returns classes sorted by perimeter, longest first."""
    def sig(tri, rev):
        A, B, C = (np.array(x) for x in tri)
        if rev: B, C = C, B
        return min(tuple(round(v, 6) + 0.0 for v in (np.linalg.norm(X), np.linalg.norm(Y), np.linalg.norm(Z),
                   np.linalg.norm(Y - X), np.linalg.norm(Z - Y), np.linalg.norm(X - Z))) for X, Y, Z in ((A, B, C), (B, C, A), (C, A, B)))
    cnt = collections.Counter(sig(t, False) for t in T); rep = {}
    for t in T: rep.setdefault(sig(t, False), t)
    out = []
    for c, n in cnt.items():
        m = sig(rep[c], True); sides = sorted(c[3:6]); ns = len(set(sides))
        tri = {1: "equilateral", 2: "isosceles", 3: "scalene"}[ns]
        mirror = m == c
        assert mirror == (ns < 3)                                         # the two tests agree
        out.append(dict(key=c, count=n, triangle=tri, mirror_plane=mirror, mirror_image_in_set=(not mirror) and m in cnt))
    return sorted(out, key=lambda q: -sum(q["key"][3:6]))
def signature_margin(T):
    """Margin of the shape classification (floating point): signatures (corner radii, side lengths) of every triangle read
    counterclockwise and, for the mirror images, clockwise. Spread = largest distance (max norm, up to cyclic relabelling) of a
    triangle from the first triangle of its rounded class; gap = smallest distance between two different rounded signatures
    (classes and mirror images together). The classification is sound when the spread is far below the gap."""
    def rots(tri, rev):
        A, B, C = (np.array(x) for x in tri)
        if rev: B, C = C, B
        return [np.array([np.linalg.norm(X), np.linalg.norm(Y), np.linalg.norm(Z), np.linalg.norm(Y - X), np.linalg.norm(Z - Y), np.linalg.norm(X - Z)])
                for X, Y, Z in ((A, B, C), (B, C, A), (C, A, B))]
    key = lambda R: min(tuple(round(v, 6) + 0.0 for v in r) for r in R)
    dist = lambda R1, R2: min(np.abs(r - R2[0]).max() for r in R1)
    reps, spread = {}, 0.0
    for t in T:
        for rev in (False, True):
            R = rots(t, rev); k = key(R)
            if k in reps: spread = max(spread, dist(R, reps[k]))
            else: reps[k] = R
    ks = list(reps); gap = min(dist(reps[a], reps[b]) for a, b in itertools.combinations(ks, 2)) if len(ks) > 1 else float("inf")
    return spread, gap
ok = True
for (h, k) in ((1, 1), (2, 0), (2, 1), (3, 1), (3, 2)):
    Tn = h * h + h * k + k * k
    P = geodesic(h, k); T, H, deg = tets_from_hull(P)
    tri_ok = len(P) == 10 * Tn + 2 and len(T) == 20 * Tn and sorted(collections.Counter(deg.values()).items()) == [(5, 12), (6, 10 * Tn - 10)]
    rot, mir = shape_classes(T); hd = handedness(T); assert len(hd) == rot
    nm = sum(q["mirror_plane"] for q in hd); nh = len(hd) - nm; occ = sum(q["mirror_image_in_set"] for q in hd)
    print(f"GP({h},{k}) set: {rot} shapes up to rotation: " + ", ".join(f'{q["count"]} {q["triangle"]} ({"mirror plane" if q["mirror_plane"] else "handed"})' for q in hd)
          + f"; {nm} with a mirror plane, {nh} handed; mirror images of handed shapes in the set: {occ}")
    spread, gap = signature_margin(T)
    print(f"   shape signatures: largest spread within a class {spread:.1e}, smallest gap between different signatures {gap:.4f}")
    ok = ok and spread < 1e-9 and gap > 1e-3
    for d in (0, 1):
        G, nt, small = graph_from_tets(T, d)
        fs = faces_of(G); cnt = {s: fs.count(s) for s in sorted(set(fs))} if fs else None
        aut = automorphisms(G) if G.number_of_nodes() <= 300 else None
        hh, kk = (d + 1) * h, (d + 1) * k; T2 = hh * hh + hh * kk + kk * kk
        sols = [(a, b) for a in range(0, 30) for b in range(0, a + 1) if a * a + a * b + b * b == T2]
        good = tri_ok and sorted(set(dict(G.degree()).values())) == [3] and cnt and cnt.get(5) == 12 and set(cnt) <= {5, 6} and G.number_of_nodes() == 20 * T2 and len(sols) == 1
        if aut is not None: good = good and aut == (60 if h != k and k != 0 else 120)
        print(f"GP({h},{k}) set: hull has 10T + 2 corners, 20T triangles, 12 of degree 5, the rest 6: {tri_ok}; {len(T)} heptahedra of {mir} shapes up to mirror ({rot} up to rotation); "
              f"skin {d}: {G.number_of_nodes()} pieces, faces {cnt}, automorphisms {aut if aut is not None else 'not counted'} -> cage GP({hh},{kk}) (unique class with T={T2}: {sols}) : {good}")
        ok = ok and bool(good)
# (2) permutahedron: cube build
Vc = [p for p in itertools.product((-1, 1), repeat=3)]; Tc = []
for f in faces(Vc, 2.0):
    Fc = tuple(sum(Vc[t][q] for t in f) / 4 for q in range(3))
    for a, b in itertools.combinations(f, 2):
        if abs(math.dist(Vc[a], Vc[b]) - 2) < 1e-9: Tc.append((Fc, Vc[a], Vc[b]))
P4 = sorted(set(key(p) for p in itertools.permutations((1, 2, 3, 4))))
TO = nx.Graph(); TO.add_nodes_from(P4)
for a, b in itertools.combinations(P4, 2):
    if abs(math.dist(a, b) - math.sqrt(2)) < 1e-9: TO.add_edge(a, b)
for d in (0, 1, 2):
    G, nt, _ = graph_from_tets(Tc, d); fs = faces_of(G); cnt = {s: fs.count(s) for s in sorted(set(fs))}
    line = f"cube build skin {d}: {G.number_of_nodes()} pieces, degrees {sorted(set(dict(G.degree()).values()))}, faces {cnt}"
    if d == 0:
        iso = nx.is_isomorphic(G, TO); line += f"; isomorphic to the permutahedron of order 4 (truncated octahedron, from (1,2,3,4) permutations): {iso}"; ok = ok and iso
    print(line)
print("FINAL ok" if ok else "FINAL FAIL")
