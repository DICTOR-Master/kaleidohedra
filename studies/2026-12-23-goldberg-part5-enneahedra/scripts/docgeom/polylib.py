"""Exact convex polytope tools over the rationals (Fractions): hull from points, intersection with half-spaces,
face/vertex counts, Goldberg symbol, exact volume, 2-fold axes and mirrors."""
from fractions import Fraction as F
import itertools, math

def fr(x): return x if isinstance(x, F) else F(x)
def V(*a): return tuple(fr(x) for x in a)
def sub(a, b): return tuple(x - y for x, y in zip(a, b))
def add(a, b): return tuple(x + y for x, y in zip(a, b))
def mul(s, a): return tuple(s * x for x in a)
def dot(a, b): return sum(x * y for x, y in zip(a, b))
def cross(a, b): return (a[1]*b[2]-a[2]*b[1], a[2]*b[0]-a[0]*b[2], a[0]*b[1]-a[1]*b[0])
def det3(a, b, c): return dot(a, cross(b, c))

def canon(n, d):
    for x in n:
        if x != 0:
            s = abs(x); break
    return (tuple(x / s for x in n), d / s)

def hull_planes(pts):
    pts = list(set(pts)); planes = set()
    for a, b, c in itertools.combinations(pts, 3):
        n = cross(sub(b, a), sub(c, a))
        if n == (0, 0, 0): continue
        d = dot(n, a); s = [dot(n, p) - d for p in pts]
        if all(x <= 0 for x in s): planes.add(canon(n, d))
        elif all(x >= 0 for x in s): planes.add(canon(tuple(-x for x in n), -d))
    return list(planes)

def solve3(p1, p2, p3):
    (n1, d1), (n2, d2), (n3, d3) = p1, p2, p3
    D = det3(n1, n2, n3)
    if D == 0: return None
    c23, c31, c12 = cross(n2, n3), cross(n3, n1), cross(n1, n2)
    return tuple((d1 * c23[i] + d2 * c31[i] + d3 * c12[i]) / D for i in range(3))

class Poly:
    def __init__(self, planes):
        planes = list(set(canon(n, d) for n, d in planes))
        verts = set()
        for p1, p2, p3 in itertools.combinations(planes, 3):
            x = solve3(p1, p2, p3)
            if x is not None and all(dot(n, x) <= d for n, d in planes): verts.add(x)
        self.verts = sorted(verts)
        self.faces = {}
        for n, d in planes:
            on = [v for v in self.verts if dot(n, v) == d]
            if len(on) >= 3 and any(cross(sub(on[1], on[0]), sub(w, on[0])) != (0, 0, 0) for w in on[2:]):
                self.faces[(n, d)] = on
        self.planes = list(self.faces)
    def symbol(self):
        fs = [len(v) for v in self.faces.values()]
        deg = [sum(1 for on in self.faces.values() if v in on) for v in self.verts]
        def code(c):
            m = max(c); return ''.join((str(c.count(k)) if c.count(k) < 10 else '(%d)' % c.count(k)) for k in range(m, 2, -1))
        E = sum(fs) // 2
        return dict(F=len(fs), E=E, V=len(self.verts), sym=code(fs) + '-' + code(deg),
                    faces=[fs.count(k) for k in range(3, max(fs) + 1)], degs=[deg.count(k) for k in range(3, max(deg) + 1)])
    def volume(self):
        c = mul(F(1, len(self.verts)), tuple(map(sum, zip(*self.verts))))
        vol = F(0)
        for (n, d), on in self.faces.items():
            g = mul(F(1, len(on)), tuple(map(sum, zip(*on))))
            e1 = sub(on[0], g); e2 = cross(n, e1)
            f = lambda v: (float(dot(sub(v, g), e1)), float(dot(sub(v, g), e2)))
            on = sorted(on, key=lambda v: math.atan2(f(v)[1], f(v)[0]))
            for i in range(1, len(on) - 1):
                vol += abs(det3(sub(on[0], c), sub(on[i], c), sub(on[i + 1], c))) / 6
        return vol
    def centroid_v(self):
        return mul(F(1, len(self.verts)), tuple(map(sum, zip(*self.verts))))

def hull(pts): return Poly(hull_planes([tuple(map(fr, p)) for p in pts]))
def cut(P, *hs):  # hs: (n, d) meaning n.x <= d
    return Poly(P.planes + [(tuple(map(fr, n)), fr(d)) for n, d in hs])
def same(P, Q): return sorted(P.verts) == sorted(Q.verts)
def mapP(M, P, t=(0, 0, 0)):
    return hull([add(tuple(dot(r, v) for r in M), tuple(map(fr, t))) for v in P.verts])

def dcanon(d):
    for x in d:
        if x != 0: return tuple(y / x for y in d)

def rot2(c, d):
    return lambda v: add(c, sub(mul(2 * dot(d, sub(v, c)) / dot(d, d), d), sub(v, c)))
def refl(c, n):
    return lambda v: sub(v, mul(2 * dot(n, sub(v, c)) / dot(n, n), n))
def keeps(P, f):
    s = set(P.verts); return all(f(v) in s for v in P.verts)
def twofold_axes(P):
    c = P.centroid_v(); v0 = P.verts[0]; out = []
    cands = [sub(mul(F(1, 2), add(v0, w)), c) for w in P.verts]
    for v in P.verts: cands.append(sub(v, c))
    for d in cands:
        if d == (0, 0, 0): continue
        d = dcanon(d)
        if d in out: continue
        if keeps(P, rot2(c, d)): out.append(d)
    return c, out
def mirrors(P):
    c = P.centroid_v(); v0 = P.verts[0]; out = []
    for w in P.verts:
        if w == v0: continue
        n = dcanon(sub(w, v0))
        if n not in out and keeps(P, refl(c, n)): out.append(n)
    # mirrors through v0
    for a, b in itertools.combinations(P.verts, 2):
        n = dcanon(sub(b, a))
        if n not in out and keeps(P, refl(c, n)): out.append(n)
    return c, out
