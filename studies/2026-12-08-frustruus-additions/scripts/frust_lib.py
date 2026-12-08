# Exact tools for the Frustruus additions (DICTO 8 Dec 2026). With Claude (Anthropic).
# Numbers in Q(sqrt5) (q5.py of study 2026-11-25-stellation-cycle). Convex hulls: facets proposed by scipy in floats, then every facet
# plane recomputed exactly through three exact corners and checked exactly against every point (all on one side); coplanar facets merged.
import os, sys, itertools, json, math
from fractions import Fraction as Fr
import numpy as np
from scipy.spatial import ConvexHull
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, '..', '..', '2026-11-25-stellation-cycle', 'scripts'))
from q5 import Q, PHI, dot, cross, vsub, vadd, vsc, det3, vkey, pkey  # noqa: E402

ZERO = Q(0)


def dec(V):
    return [tuple(Q(Fr(a), Fr(b)) for a, b in v) for v in V]


def fl(v):
    return np.array([x.f() for x in v])


def dedup(V):
    seen = {}
    for v in V:
        seen[vkey(v)] = tuple(v)
    return list(seen.values())


def hull(V):
    """Exact convex hull of points V (tuples of Q). Returns dict: corners (true vertices), planes [(n, d)], facets [corner index lists]."""
    V = dedup(V)
    F = np.array([fl(v) for v in V]); H = ConvexHull(F)
    planes, facets = [], []
    pk = {}
    for s in H.simplices:
        a, b, c = V[s[0]], V[s[1]], V[s[2]]
        n = cross(vsub(b, a), vsub(c, a)); d = dot(n, a)
        cen = fl(a) + fl(b) + fl(c)
        # orient outward: interior point = float centroid of all points
        g = F.mean(0)
        if np.dot(fl(n), g) - d.f() > 0: n = tuple(-x for x in n); d = -d
        k = pkey(tuple(list(n) + [d]))
        if k in pk: continue
        vals = [dot(n, p) - d for p in V]
        assert all(x.sign() <= 0 for x in vals), 'facet not supporting'
        on = [i for i, x in enumerate(vals) if x.sign() == 0]
        assert len(on) >= 3
        pk[k] = len(planes); planes.append((n, d)); facets.append(on)
    # true corners: points on >= 3 facets with independent normals
    corners = []
    for i in range(len(V)):
        ns = [planes[j][0] for j, f in enumerate(facets) if i in f]
        if np.linalg.matrix_rank(np.array([fl(n) for n in ns]), tol=1e-9) == 3: corners.append(i)
    remap = {old: new for new, old in enumerate(corners)}
    C = [V[i] for i in corners]
    facets = [[remap[i] for i in f if i in remap] for f in facets]
    return {'corners': C, 'planes': planes, 'facets': facets}


def order_facet(C, f, n):
    """order facet corners cyclically (float angle sort; coordinates stay exact)"""
    P = [fl(C[i]) for i in f]; c = np.mean(P, 0); u = P[0] - c; w = np.cross(fl(n), u)
    return [i for _, i in sorted(((math.atan2((p - c) @ w, (p - c) @ u), i) for p, i in zip(P, f)))]


def volume(Hd):
    C, vol = Hd['corners'], ZERO
    o = C[0]
    for (n, d), f in zip(Hd['planes'], Hd['facets']):
        if 0 in f: continue
        f = order_facet(C, f, n)
        for k in range(1, len(f) - 1):
            x = det3(vsub(C[f[0]], o), vsub(C[f[k]], o), vsub(C[f[k + 1]], o))
            vol = vol + (x if x.sign() > 0 else -x) / 6
    return vol


def edges(Hd):
    inc = [set() for _ in Hd['corners']]
    for j, f in enumerate(Hd['facets']):
        for i in f: inc[i].add(j)
    E = []
    for a, b in itertools.combinations(range(len(Hd['corners'])), 2):
        if len(inc[a] & inc[b]) >= 2: E.append((a, b))
    return E


def inside(Hq, v):
    return all((dot(n, v) - d).sign() <= 0 for n, d in Hq['planes'])


def contact(Hp, Hq):
    """P inside Q? contact corners, edges, faces of P on the boundary of Q; parts of the open Frustruus by the sphere count."""
    Cp = Hp['corners']
    ins = all(inside(Hq, v) for v in Cp)
    onf = [set(j for j, (n, d) in enumerate(Hq['planes']) if dot(n, v) == d) for v in Cp]
    Vc = [i for i in range(len(Cp)) if onf[i]]
    Ec = [(a, b) for a, b in edges(Hp) if onf[a] & onf[b]]
    Fc = [j for j, f in enumerate(Hp['facets']) if set.intersection(*[onf[i] for i in f])]
    # parts of S^2 minus the contact complex: graph faces f = E - V + 1 + c, minus the contact faces
    par = {i: i for i in Vc}
    def find(x):
        while par[x] != x: par[x] = par[par[x]]; x = par[x]
        return x
    for a, b in Ec: par[find(a)] = find(b)
    c = len({find(i) for i in Vc})
    parts = 1 if not Vc else (len(Ec) - len(Vc) + 1 + c) - len(Fc)
    # thinnest point (float): least normalised slack of a P corner
    thin = min(min((d - dot(n, v)).f() / np.linalg.norm(fl(n)) for n, d in Hq['planes']) for v in Cp)
    qf = sorted({j for i in Vc for j in onf[i]})
    return {'inside': ins, 'contact_corners': len(Vc), 'contact_edges': len(Ec), 'contact_faces': len(Fc), 'graph_components': c,
            'parts': parts, 'thinnest': thin, 'Q_faces_touched': len(qf), 'Vc': Vc, 'Ec': Ec}


# the 15 mirror planes of the icosahedral frame I0 = cyclic (0, ±φ, ±1): normals = the 15 two-fold axes (I0 edge midpoints)
def ih_mirrors():
    I0 = [tuple(Q(0) if c == 0 else c for c in p) for p in []]
    pts = []
    for s1 in (1, -1):
        for s2 in (1, -1):
            for k in range(3):
                v = [Q(0), PHI * s1, Q(s2)]; pts.append(tuple(v[(i - k) % 3] for i in range(3)))
    e2 = min(dot(vsub(a, b), vsub(a, b)).f() for a, b in itertools.combinations(pts, 2))
    ns = {}
    for a, b in itertools.combinations(pts, 2):
        if abs(dot(vsub(a, b), vsub(a, b)).f() - e2) < 1e-9:
            m = vadd(a, b); ns[pkey(m)] = m
    return list(ns.values())


def reflect(n, v):
    k = dot(n, v) * 2 / dot(n, n)
    return tuple(v[i] - k * n[i] for i in range(3))


def keeps(mirrors, V):
    S = {vkey(v) for v in V}
    return [all(vkey(reflect(n, v)) in S for v in V) for n in mirrors]


def sstr(q):
    return repr(q)


# ---- unions of convex pieces: adjacency through faces of positive area ----
def _drop(n):
    a = [abs(x.f()) for x in n]; k = a.index(max(a)); return [i for i in range(3) if i != k]


def _clip(poly, a, b):
    """keep the part of 2D polygon poly on the left of the directed line a->b (exact)"""
    out = []
    side = lambda p: (b[0] - a[0]) * (p[1] - a[1]) - (b[1] - a[1]) * (p[0] - a[0])
    for i in range(len(poly)):
        p, q = poly[i], poly[(i + 1) % len(poly)]; sp_, sq_ = side(p), side(q)
        if sp_.sign() >= 0: out.append(p)
        if sp_.sign() * sq_.sign() < 0:
            t = sp_ / (sp_ - sq_); out.append((p[0] + t * (q[0] - p[0]), p[1] + t * (q[1] - p[1])))
    return out


def _area2(poly):
    s = ZERO
    for i in range(len(poly)):
        p, q = poly[i], poly[(i + 1) % len(poly)]; s = s + p[0] * q[1] - q[0] * p[1]
    return s


def overlap_positive(P1, P2, n):
    """two convex polygons (3D exact corners, cyclically ordered) in one plane with normal n: common area > 0?"""
    ij = _drop(n)
    A = [(p[ij[0]], p[ij[1]]) for p in P1]; B = [(p[ij[0]], p[ij[1]]) for p in P2]
    if _area2(A).sign() < 0: A = A[::-1]
    if _area2(B).sign() < 0: B = B[::-1]
    R = A
    for i in range(len(B)):
        R = _clip(R, B[i], B[(i + 1) % len(B)])
        if len(R) < 3: return False
    return _area2(R).sign() > 0


def piece_parts(pieces):
    """pieces: list of hull dicts. Returns number of connected parts (adjacency = common face of positive area) and the adjacency list."""
    faces = []
    for k, Hd in enumerate(pieces):
        for (n, d), f in zip(Hd['planes'], Hd['facets']):
            faces.append((k, n, d, [Hd['corners'][i] for i in order_facet(Hd['corners'], f, n)]))
    par = list(range(len(pieces)))
    def find(x):
        while par[x] != x: par[x] = par[par[x]]; x = par[x]
        return x
    adj = set()
    for (k1, n1, d1, P1), (k2, n2, d2, P2) in itertools.combinations(faces, 2):
        if k1 == k2: continue
        # same plane, opposite outward normals
        if pkey(tuple(list(n1) + [d1])) != pkey(tuple(list(n2) + [d2])): continue
        if dot(n1, n2).sign() >= 0: continue
        if overlap_positive(P1, P2, n1):
            adj.add((min(k1, k2), max(k1, k2))); par[find(k1)] = find(k2)
    return len({find(i) for i in range(len(pieces))}), sorted(adj)


# ---- exact plane-arrangement cells inside a convex body (double description by successive splitting) ----
class Arr:
    """Cells of the arrangement of `planes` (list of (n, d)) inside the convex body Hb (a hull dict). Exact in Q(sqrt5)."""
    def __init__(self, Hb, planes):
        self.P, self.idx = [], {}
        def add(n, d):
            k = pkey(tuple(list(n) + [d]))
            if k not in self.idx: self.idx[k] = len(self.P); self.P.append((tuple(n), d))
            return self.idx[k]
        bid = [add(n, d) for n, d in Hb['planes']]
        T = [frozenset(bid[j] for j, f in enumerate(Hb['facets']) if i in f) for i in range(len(Hb['corners']))]
        self.cells = [[(v, t) for v, t in zip(Hb['corners'], T)]]
        for n, d in planes:
            pid = add(n, d); self.split(pid)

    def split(self, pid):
        n, d = self.P[pid]; new = []
        for cell in self.cells:
            s = [(dot(n, v) - d).sign() for v, t in cell]
            cell = [(v, t | {pid}) if si == 0 else (v, t) for (v, t), si in zip(cell, s)]
            if all(x <= 0 for x in s) or all(x >= 0 for x in s):
                new.append(cell); continue
            cuts = []
            for i, j in itertools.combinations(range(len(cell)), 2):
                if s[i] * s[j] >= 0: continue
                (u, tu), (w, tw) = cell[i], cell[j]
                if len(tu & tw) < 2: continue
                fu, fw = dot(n, u) - d, dot(n, w) - d; lam = fu / (fu - fw)
                cuts.append((tuple(u[k] + lam * (w[k] - u[k]) for k in range(3)), (tu & tw) | {pid}))
            neg = [c for c, si in zip(cell, s) if si <= 0] + cuts
            pos = [c for c, si in zip(cell, s) if si >= 0] + cuts
            new += [neg, pos]
        self.cells = new

    def interior(self, cell):
        m = len(cell); return tuple(sum((v[k] for v, t in cell), ZERO) / m for k in range(3))

    def as_hull(self, cell):
        """hull dict (corners, outward planes, facets) of one cell"""
        C = [v for v, t in cell]; g = self.interior(cell); planes, facets = [], []
        ids = set().union(*[t for v, t in cell])
        for pid in ids:
            on = [i for i, (v, t) in enumerate(cell) if pid in t]
            if len(on) < 3: continue
            if np.linalg.matrix_rank(np.array([fl(C[i]) - fl(C[on[0]]) for i in on]), tol=1e-9) < 2: continue
            n, d = self.P[pid]
            if (dot(n, g) - d).sign() > 0: n, d = tuple(-x for x in n), -d
            planes.append((n, d)); facets.append(on)
        return {'corners': C, 'planes': planes, 'facets': facets}


def cell_parts(hulls):
    """connected parts of a union of cells of ONE arrangement (cells meet face to face): adjacency = facets on one plane, opposite
    sides, positive common area. Hash by plane to stay fast."""
    byp = {}
    for k, Hd in enumerate(hulls):
        for (n, d), f in zip(Hd['planes'], Hd['facets']):
            key = pkey(tuple(list(n) + [d]))
            byp.setdefault(key, []).append((k, n, [Hd['corners'][i] for i in order_facet(Hd['corners'], f, n)]))
    par = list(range(len(hulls)))
    def find(x):
        while par[x] != x: par[x] = par[par[x]]; x = par[x]
        return x
    nadj = 0
    for key, L in byp.items():
        for (k1, n1, P1), (k2, n2, P2) in itertools.combinations(L, 2):
            if k1 == k2 or dot(n1, n2).sign() >= 0 or find(k1) == find(k2) and False: continue
            if overlap_positive(P1, P2, n1): par[find(k1)] = find(k2); nadj += 1
    comps = {}
    for i in range(len(hulls)): comps.setdefault(find(i), []).append(i)
    return list(comps.values()), nadj


def adjacency(hulls):
    """all pairs of cells (indices) with a common facet of positive area"""
    byp = {}
    for k, Hd in enumerate(hulls):
        for (n, d), f in zip(Hd['planes'], Hd['facets']):
            key = pkey(tuple(list(n) + [d]))
            byp.setdefault(key, []).append((k, n, [Hd['corners'][i] for i in order_facet(Hd['corners'], f, n)]))
    A = set()
    for key, L in byp.items():
        for (k1, n1, P1), (k2, n2, P2) in itertools.combinations(L, 2):
            if k1 == k2 or dot(n1, n2).sign() >= 0: continue
            if overlap_positive(P1, P2, n1): A.add((min(k1, k2), max(k1, k2)))
    return A


def components(sub, A):
    sub = set(sub); par = {i: i for i in sub}
    def find(x):
        while par[x] != x: par[x] = par[par[x]]; x = par[x]
        return x
    for a, b in A:
        if a in sub and b in sub: par[find(a)] = find(b)
    comps = {}
    for i in sub: comps.setdefault(find(i), []).append(i)
    return sorted(comps.values(), key=len)
