"""Goldberg 1979, 14-VI and 14-VII (29 Dec 2026). Exact library (Fractions only).
Purpose: one two-parameter family of cells that holds Goldberg's 13-III, 13-III-0 (Part IV, exact_xiv.py), 14-VI and 14-VII.
SITES. Integer triples (a, j, n) with class a + n = 0 or 2 (mod 3); the point of the triple is
    x = a + 3j/2 (along a side of the triangles), row j (across), layer n (height).
For row distance d and layer distance H the true point is (x, j d, n H). Layer n is a honeycomb net (two of the three cosets
A, B, C of the triangular lattice refined by its centres); layers follow in the order AB, BC, CA: Part IV's arrangement for 13-III.
CELL. The Dirichlet region of the site 0, written in the coordinates (x, Y, Z) = (x, d y, H z), D = d^2, G = H^2:
    q.x x + j Y + n Z <= (q.x^2 + j^2 D + n^2 G) / 2      for every other site q = (q.x, j, n).
All coefficients are rational when D and G are. The regular triangular honeycomb (triangles of circumradius 1) is D = 3/4.
Space-filling for every D, G > 0: Dirichlet regions of a point set with a transitive group (lattice (3/2,1,0), (0,2,0), (-1,0,1)
in (x, j, n), and the half-turn (x, j, n) -> (-1 - x, j, -n) exchanging the two classes), then the linear map (x, y, z) -> (x, d y, H z)
and any further stretch of Y or Z. With Claude (Anthropic)."""
from fractions import Fraction as Fr
from itertools import combinations
from collections import Counter

def sites(R=4):
    out = []
    for n in range(-R, R + 1):
        for j in range(-2 * R, 2 * R + 1):
            for a in range(-3 * R, 3 * R + 1):
                if (a + n) % 3 == 1 or (a, j, n) == (0, 0, 0): continue
                out.append((Fr(a) + Fr(3 * j, 2), j, n))
    return out

def halfspaces(D, G, R=4, cut=None):
    """planes (normal, rhs, site); cut = keep sites with true squared distance <= cut"""
    H = []
    for (x, j, n) in sites(R):
        d2 = x * x + j * j * D + n * n * G
        if cut is not None and d2 > cut: continue
        H.append(((x, Fr(j), Fr(n)), d2 / 2, (x, j, n)))
    return H

def det3(a, b, c):
    return (a[0] * (b[1] * c[2] - b[2] * c[1]) - a[1] * (b[0] * c[2] - b[2] * c[0]) + a[2] * (b[0] * c[1] - b[1] * c[0]))

def solve3(p, q, r):
    (a, da), (b, db), (c, dc) = p, q, r
    dt = det3(a, b, c)
    if dt == 0: return None
    cr = lambda u, v: (u[1] * v[2] - u[2] * v[1], u[2] * v[0] - u[0] * v[2], u[0] * v[1] - u[1] * v[0])
    bc, ca, ab = cr(b, c), cr(c, a), cr(a, b)
    return tuple((da * bc[i] + db * ca[i] + dc * ab[i]) / dt for i in range(3))

def dot(a, b): return a[0] * b[0] + a[1] * b[1] + a[2] * b[2]

def prune(H):
    """cheap exact pruning: keep planes that can touch the region cut out by the 20 nearest planes"""
    return H

def polytope(H):
    """corners of {n.x <= d}: brute force over triples, exact. Returns corners and, per corner, the tight planes."""
    P = [(h[0], h[1]) for h in H]; V = {}
    BOX = [((Fr(s) if i == 0 else 0, Fr(s) if i == 1 else 0, Fr(s) if i == 2 else 0), Fr(1000)) for i in range(3) for s in (1, -1)]
    nP = len(P); P = P + BOX                                  # a large box, so that the first steps are bounded; must end unused
    # incremental: start from the nearest planes to keep the triple count low
    order = sorted(range(nP), key=lambda i: P[i][1])
    act = list(range(nP, nP + 6)) + order[:14]
    def corners(idx):
        Vs = {}
        for i, j, k in combinations(idx, 3):
            v = solve3(P[i], P[j], P[k])
            if v is None or v in Vs: continue
            if all(dot(P[m][0], v) <= P[m][1] for m in idx): Vs[v] = None
        return list(Vs)
    Vs = corners(act)
    while True:
        bad = [m for m in order if m not in act and any(dot(P[m][0], v) > P[m][1] for v in Vs)]
        if not bad: break
        act += bad[:6]; Vs = corners(act)
    tight = {v: [m for m in range(len(P)) if dot(P[m][0], v) == P[m][1]] for v in Vs}
    assert all(m < nP for ms in tight.values() for m in ms), "the box is touched: region not bounded by the sites"
    return Vs, tight

def faces(Vs, tight):
    """faces as ordered corner cycles, keyed by plane index"""
    byp = {}
    for v, ms in tight.items():
        for m in ms: byp.setdefault(m, []).append(v)
    F = {}
    for m, vs in byp.items():
        if len(vs) < 3: continue
        # order around the face: neighbours share two tight planes
        nb = {v: [w for w in vs if w != v and len(set(tight[v]) & set(tight[w])) >= 2 and edge_ok(v, w, tight)] for v in vs}
        if any(len(nb[v]) != 2 for v in vs): raise ValueError(('face not a cycle', m, {str(v): len(nb[v]) for v in vs}))
        cyc = [vs[0]]; prev = None
        while True:
            nx = [w for w in nb[cyc[-1]] if w != prev][0]
            if nx == cyc[0]: break
            prev = cyc[-1]; cyc.append(nx)
        assert len(cyc) == len(vs)
        F[m] = cyc
    return F

def edge_ok(v, w, tight):
    """v, w span an edge: the planes tight at both have rank 2 and no other corner lies strictly between... (rank test suffices
    for a convex polytope: two corners on two independent common planes lie on one edge line; they are neighbours on it if no
    third corner of the same line lies between them)"""
    common = set(tight[v]) & set(tight[w])
    for u in tight:
        if u == v or u == w: continue
        if common <= set(tight[u]):
            # u on the same line: between v and w?
            for i in range(3):
                if v[i] != w[i]:
                    t = (u[i] - v[i]) / (w[i] - v[i])
                    if 0 < t < 1: return False
                    break
    return True

def counts(Vs, F):
    fs = Counter(len(f) for f in F.values()); deg = Counter()
    E = set()
    for f in F.values():
        for i in range(len(f)): E.add(frozenset((f[i], f[(i + 1) % len(f)])))
    for e in E:
        for v in e: deg[v] += 1
    return dict(sorted(fs.items(), reverse=True)), dict(sorted(Counter(deg.values()).items(), reverse=True)), len(E)

def row(Vs, F):
    """Goldberg's table row: faces 8,7,6,5,4,3; vertices 6,5,4,3; edges"""
    fs, vd, E = counts(Vs, F)
    assert all(3 <= k <= 8 for k in fs) and all(3 <= k <= 6 for k in vd), (fs, vd)
    return tuple(fs.get(k, 0) for k in (8, 7, 6, 5, 4, 3)), tuple(vd.get(k, 0) for k in (6, 5, 4, 3)), E

def volume(Vs, F):
    """6 x volume from fans (frame coordinates), exact"""
    c = tuple(sum(v[i] for v in Vs) / len(Vs) for i in range(3)); tot = Fr(0)
    for f in F.values():
        for i in range(1, len(f) - 1):
            a, b, d = (tuple(f[k][t] - c[t] for t in range(3)) for k in (0, i, i + 1))
            tot += abs(det3(a, b, d))
    return tot / 6

def cell(D, G, R=3):
    """the cell with the completeness check: every corner is at most as far from 0 as from every site within range R"""
    H = halfspaces(D, G, R)
    Vs, tight = polytope(H)
    r2 = max(v[0] ** 2 + v[1] ** 2 / D + v[2] ** 2 / G for v in Vs)     # true squared distance of the farthest corner
    # sites outside the window are farther than 2 r from 0?  window: |n| <= R, |j| <= 2R, |a| <= 3R
    assert 4 * r2 < min((R + 1) ** 2 * G, (2 * R + 1) ** 2 * D, Fr((3 * R + 1 - 3 * (2 * R)) ** 2) if False else (R + 1) ** 2 * G), ('window too small', float(r2))
    assert 4 * r2 < (2 * R + 1) ** 2 * D
    F = faces(Vs, tight)
    return Vs, F, H, tight
