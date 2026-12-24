"""Exact geometry for the tetrapak study (integers and Fractions only).

Engine A: the edge-cycle test.  For a convex polyhedron P (integer corners) it
lists facets, edges, exact dihedral angles and all facet congruences, then asks
for every edge whether copies of P can close up around it face to face.  A copy
at the edge is a flag (v, w, F): the directed edge v->w of P on the spatial
edge and the facet F it enters by; it leaves by the other facet at that edge.
Two consecutive copies share a whole facet, so the leaving facet must be
congruent to the next entering facet by a congruence carrying the marked
directed edge to the marked directed edge.  The angles must add up to 360.
If some edge has no closed cycle, P has no face-to-face tiling (mirror images
allowed, no assumption of periodicity).  This is Seamons' argument, automated.
"""
from fractions import Fraction as Fr
from itertools import combinations
from functools import lru_cache
import sys
sys.setrecursionlimit(10000)

def sub(p, q): return (p[0]-q[0], p[1]-q[1], p[2]-q[2])
def add(p, q): return (p[0]+q[0], p[1]+q[1], p[2]+q[2])
def dot(p, q): return p[0]*q[0]+p[1]*q[1]+p[2]*q[2]
def cross(p, q): return (p[1]*q[2]-p[2]*q[1], p[2]*q[0]-p[0]*q[2], p[0]*q[1]-p[1]*q[0])
def det3(a, b, c): return dot(a, cross(b, c))
def d2(p, q): v = sub(p, q); return dot(v, v)
def vol6(a, b, c, d): return abs(det3(sub(b, a), sub(c, a), sub(d, a)))

def primitive(n):
    from math import gcd
    g = 0
    for x in n: g = gcd(g, abs(x))
    return tuple(x//g for x in n)

class Poly:
    """Convex hull of integer points: corners, facets (outward), edges, angles."""
    irrational = False
    def __init__(self, pts):
        pts = sorted(set(tuple(p) for p in pts))
        planes = {}
        for a, b, c in combinations(pts, 3):
            n = cross(sub(b, a), sub(c, a))
            if not any(n): continue
            n = primitive(n)
            for m in (n, tuple(-x for x in n)):
                h = dot(m, a)
                if all(dot(m, p) <= h for p in pts):
                    planes[(m, h)] = frozenset(p for p in pts if dot(m, p) == h)
        assert len(planes) >= 4, "degenerate"
        ext = sorted(set().union(*planes.values()))
        # corners = points lying on at least three facets with independent normals
        corners = []
        for p in ext:
            ns = [m for (m, h), f in planes.items() if p in f]
            if any(det3(a, b, c) != 0 for a, b, c in combinations(ns, 3)):
                corners.append(p)
        self.V = corners
        cs = set(corners)
        self.planes = sorted(planes)                    # (normal, h)
        self.F = [tuple(sorted(planes[k] & cs)) for k in self.planes]
        self.E = []                                     # (i, j, f, g) corner and facet indices
        idx = {p: i for i, p in enumerate(corners)}
        self.Fi = [tuple(idx[p] for p in f) for f in self.F]
        for f, g in combinations(range(len(self.F)), 2):
            com = sorted(set(self.Fi[f]) & set(self.Fi[g]))
            if len(com) == 2:
                self.E.append((com[0], com[1], f, g))
            assert len(com) <= 2
        assert len(self.V) - len(self.E) + len(self.F) == 2, "Euler"
        # cyclic order of each facet
        self.cyc = []
        for f in range(len(self.F)):
            nb = {}
            for i, j, a, b in self.E:
                if f in (a, b):
                    nb.setdefault(i, []).append(j); nb.setdefault(j, []).append(i)
            start = self.Fi[f][0]; order = [start]; prev = None; cur = start
            while True:
                nxt = [x for x in nb[cur] if x != prev][0]
                if nxt == start: break
                order.append(nxt); prev, cur = cur, nxt
            assert len(order) == len(self.Fi[f])
            self.cyc.append(order)

    def volume6(self):
        c = self.V[0]; tot = 0
        for f, order in enumerate(self.cyc):
            a = self.V[order[0]]
            for k in range(1, len(order)-1):
                tot += vol6(c, a, self.V[order[k]], self.V[order[k+1]])
        return tot

    def angle(self, f, g):
        """Interior dihedral angle in degrees between facets f, g (exact)."""
        a, b = self.planes[f][0], self.planes[g][0]
        c = -dot(a, b)
        c2 = Fr(c*c, dot(a, a)*dot(b, b))
        table = {Fr(0): 90, Fr(1, 4): 60, Fr(1, 2): 45, Fr(3, 4): 30}
        if c2 not in table:
            # cos^2 rational but not 0, 1/4, 1/2, 3/4: by Niven's theorem the angle
            # is NOT a rational multiple of pi.  It is carried as a float; a cycle
            # is then accepted when the sum is within 1e-7 of 360 (so a refusal is
            # safe: float error is below 1e-11), and exact angles stay integers.
            import math
            self.irrational = True
            t = math.degrees(math.acos(math.sqrt(c2)))
            return round(t if c >= 0 else 180 - t, 9)
        t = table[c2]
        return t if c >= 0 else 180 - t

    def congruences(self):
        """All distance-preserving corner bijections between facets: dict
        (f, g) -> list of dicts corner->corner.  Reflections are included."""
        res = {}
        for f in range(len(self.F)):
            for g in range(len(self.F)):
                A, B = self.cyc[f], self.cyc[g]
                m = len(A)
                if len(B) != m: continue
                out = []
                for r in range(m):
                    for s in (1, -1):
                        img = [B[(r + s*k) % m] for k in range(m)]
                        if all(d2(self.V[A[i]], self.V[A[j]]) == d2(self.V[img[i]], self.V[img[j]])
                               for i in range(m) for j in range(i+1, m)):
                            out.append(dict(zip(A, img)))
                if out: res[(f, g)] = out
        return res

    def edge_cycles(self, want_cycle=False):
        """For each edge: does a closed cycle of copies exist around it?
        Returns list of (edge, angle, ok, cycle-or-None)."""
        cong = self.congruences()
        ang = {}; other = {}
        for i, j, f, g in self.E:
            a = self.angle(f, g)
            for (v, w) in ((i, j), (j, i)):
                ang[(v, w)] = a
                other[(v, w, f)] = g; other[(v, w, g)] = f
        nxt = {}
        for (v, w, fin), fout in other.items():
            lst = set()
            for (a, g), maps in cong.items():
                if a != fout: continue
                for mp in maps:
                    lst.add((mp[v], mp[w], g))
            nxt[(v, w, fin)] = sorted(lst)
        out = []
        for i, j, f, g in self.E:
            s1 = (i, j, f)
            @lru_cache(maxsize=None)
            def can(s, rem):
                if abs(rem) < 1e-7:
                    return (s,) if s1 in nxt[s] else None
                for t in nxt[s]:
                    a = ang[(t[0], t[1])]
                    if a <= rem + 1e-7:
                        r = can(t, round(rem - a, 7))
                        if r is not None: return (s,) + r
                return None
            r = can(s1, 360 - ang[(i, j)])
            out.append(((i, j), ang[(i, j)], r is not None, r if want_cycle else None))
        return out

    def describe(self):
        sizes = sorted(len(f) for f in self.F)
        return "V=%d E=%d F=%d facets %s" % (len(self.V), len(self.E), len(self.F), sizes)

def corner_cut(T, k, depth):
    """Corners of k*T with a corner of depth[i]/k cut at corner i (homothetic copy)."""
    pts = []
    for i, v in enumerate(T):
        kv = tuple(k*x for x in v)
        if depth[i] == 0:
            pts.append(kv)
        else:
            for j, w in enumerate(T):
                if j != i:
                    assert depth[i] + depth[j] <= k
                    pts.append(add(kv, tuple(depth[i]*x for x in sub(w, v))))
    return pts

# Sommerville's four and Baumgartner's T2, corners as in DICTO's Lean entry
# (Goldberg Revisited: the tetrahedra); No. 4 and T2 doubled to make them integral.
S1 = [(0, 0, 0), (0, 0, 2), (1, 1, 1), (1, -1, 1)]          # the tetrapak
S2 = [(0, 0, 0), (0, 0, 1), (1, 1, 1), (1, -1, 1)]
S3 = [(0, 0, 0), (1, 1, 1), (1, -1, 1), (-1, -1, 1)]
S4x2 = [(1, 0, 2), (0, 0, 0), (2, 2, 2), (2, -2, 2)]
T2x2 = [(0, 0, 0), (2, 2, 2), (1, -1, 3), (0, 0, 4)]
TETS = {"S1": S1, "S2": S2, "S3": S3, "S4": S4x2, "T2": T2x2}
