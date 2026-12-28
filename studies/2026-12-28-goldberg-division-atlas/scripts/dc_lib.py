"""Division completeness (Fable area 1, 29 Dec 2026): exact tools. Convex polytopes as lists of face loops, clipped by central
planes over any ordered field (Fractions, or numbers a + b sqrt(d) of class QF); Goldberg face-vertex formulas as the Part IV/V
engine prints them; the 48 signed permutation matrices, their subgroups; an exact test that the images of a rational polyhedral cone
under a group fill space with disjoint interiors. No floats in any step. With Claude (Anthropic)."""
from fractions import Fraction as Fr
import itertools, math
from collections import Counter
from functools import cmp_to_key

class QF:
    """a + b sqrt(d), a, b rational, d a fixed positive non-square integer"""
    __slots__ = ('a', 'b', 'd')
    def __init__(s, a, b=0, d=2): s.a, s.b, s.d = Fr(a), Fr(b), d
    def _c(s, o):
        if isinstance(o, QF):
            if o.d != s.d and o.b != 0 and s.b != 0: raise ValueError('mixed fields')
            return o
        return QF(o, 0, s.d)
    def __add__(s, o): o = s._c(o); return QF(s.a + o.a, s.b + o.b, s.d if s.b != 0 else o.d)
    __radd__ = __add__
    def __neg__(s): return QF(-s.a, -s.b, s.d)
    def __sub__(s, o): return s + (-s._c(o))
    def __rsub__(s, o): return (-s) + o
    def __mul__(s, o):
        o = s._c(o); d = s.d if s.b != 0 else o.d
        return QF(s.a * o.a + s.b * o.b * d, s.a * o.b + s.b * o.a, d)
    __rmul__ = __mul__
    def inv(s): n = s.a * s.a - s.b * s.b * s.d; return QF(s.a / n, -s.b / n, s.d)
    def __truediv__(s, o): return s * s._c(o).inv()
    def __rtruediv__(s, o): return s._c(o) * s.inv()
    def sign(s):
        sa, sb = (s.a > 0) - (s.a < 0), (s.b > 0) - (s.b < 0)
        if sb == 0: return sa
        if sa == 0: return sb
        if sa == sb: return sa
        t = s.a * s.a - s.b * s.b * s.d
        return sa * ((t > 0) - (t < 0))
    def __eq__(s, o): o = s._c(o); return (s - o).sign() == 0 if True else False
    def __hash__(s): return hash(s.a) if s.b == 0 else hash((s.a, s.b, s.d))
    def __lt__(s, o): return (s - o).sign() < 0
    def __gt__(s, o): return (s - o).sign() > 0
    def __le__(s, o): return (s - o).sign() <= 0
    def __ge__(s, o): return (s - o).sign() >= 0
    def __repr__(s): return f'({s.a}{"+" if s.b >= 0 else "-"}{abs(s.b)}*sqrt({s.d}))' if s.b != 0 else f'{s.a}'
def sgn(x): return x.sign() if isinstance(x, QF) else (x > 0) - (x < 0)
def dot(a, b): return a[0] * b[0] + a[1] * b[1] + a[2] * b[2]
def cross(a, b): return (a[1] * b[2] - a[2] * b[1], a[2] * b[0] - a[0] * b[2], a[0] * b[1] - a[1] * b[0])
def det3(a, b, c): return dot(a, cross(b, c))
def sub(a, b): return (a[0] - b[0], a[1] - b[1], a[2] - b[2])
def prim(v):
    """primitive integer vector on the ray of a rational vector"""
    v = [Fr(x) for x in v]; L = 1
    for x in v: L = L * x.denominator // math.gcd(L, x.denominator)
    w = [int(x * L) for x in v]; g = math.gcd(math.gcd(abs(w[0]), abs(w[1])), abs(w[2]))
    return tuple(x // g for x in w)
def pline(v):
    """primitive vector up to sign (a central plane or a line through 0)"""
    w = prim(v); return w if w > (0, 0, 0) else tuple(-x for x in w)

# ---------------- polytopes ----------------
def wrap(pts, n):
    """cyclic order of points in convex position in a plane with normal n"""
    pts = list(pts); out = [pts[0]]; rest = set(pts[1:])
    while rest:
        cur = out[-1]; nxt = None
        for q in rest:
            if all(sgn(dot(n, cross(sub(q, cur), sub(x, cur)))) > 0 for x in pts if x != cur and x != q): nxt = q; break
        if nxt is None: raise ValueError('wrap: points not in convex position')
        out.append(nxt); rest.discard(nxt)
    return out
def hull_faces(pts):
    """faces (loops) of the hull of rational points with 0 inside; returns list of (loop, n) with n.x = d > 0 on the face"""
    pts = [tuple(Fr(x) for x in p) for p in pts]; seen = {}; 
    for a, b, c in itertools.combinations(pts, 3):
        n = cross(sub(b, a), sub(c, a))
        if not any(n): continue
        d = dot(n, a); s = [dot(n, p) - d for p in pts]
        if all(x <= 0 for x in s): pass
        elif all(x >= 0 for x in s): n = tuple(-x for x in n); d = -d
        else: continue
        key = prim(n)
        if key not in seen: seen[key] = [p for p in pts if dot(n, p) == d]
    return [tuple(wrap(f, n)) for n, f in seen.items()]
def clip(faces, n):
    """faces of {x in polytope: n.x >= 0}; None if nothing of positive volume remains; faces unchanged if nothing is cut off"""
    val = {}
    for f in faces:
        for v in f:
            if v not in val: val[v] = sgn(dot(n, v))
    if all(s >= 0 for s in val.values()): return faces
    if all(s <= 0 for s in val.values()): return None
    out = []; on = []
    for f in faces:
        loop = []; m = len(f)
        for i in range(m):
            a, b = f[i], f[(i + 1) % m]; sa, sb = val[a], val[b]
            if sa >= 0: loop.append(a)
            if sa == 0: on.append(a)
            if sa * sb < 0:
                da, db = dot(n, a), dot(n, b); t = da / (da - db)
                x = tuple(a[k] + t * (b[k] - a[k]) for k in range(3)); loop.append(x); on.append(x)
        if len(loop) >= 3: out.append(tuple(loop))
    onu = list(dict.fromkeys(on))
    if len(onu) >= 3: out.append(tuple(wrap(onu, n)))
    return out
def part(faces, normals):
    for n in normals:
        faces = clip(faces, n)
        if faces is None: return None
    return faces
def signature(faces):
    E = set()
    for f in faces:
        for i in range(len(f)): E.add(frozenset((f[i], f[(i + 1) % len(f)])))
    deg = Counter(x for e in E for x in e); fs = Counter(len(f) for f in faces); dg = Counter(deg.values())
    V = len(deg)
    assert V - len(E) + len(faces) == 2 and all(c == 2 for c in Counter(e for f in faces for e in [frozenset((f[i], f[(i + 1) % len(f)])) for i in range(len(f))]).values()), 'not a closed polytope surface'
    fmt = lambda C: ''.join(str(C[k]) if C[k] < 10 else f'({C[k]})' for k in range(max(C), 2, -1))
    return f'F{len(faces)} E{len(E)} {fmt(fs)}-{fmt(dg)}'
def volume6(faces):
    """six times the volume of a polytope that contains the origin (fans from the origin over each face)"""
    tot = 0
    for f in faces:
        t = sum(det3(f[0], f[i], f[i + 1]) for i in range(1, len(f) - 1)); tot = tot + (t if sgn(t) >= 0 else -t)
    return tot
def cone_normals(corners):
    """inward facet normals of the convex cone over corner rays given in cyclic order; straight corners dropped"""
    q = list(corners); ch = True
    while ch and len(q) > 3:
        ch = False
        for i in range(len(q)):
            if sgn(det3(q[i - 1], q[i], q[(i + 1) % len(q)])) == 0: del q[i]; ch = True; break
    c = tuple(sum(v[k] for v in q) for k in range(3)); N = []
    for i in range(len(q)):
        n = cross(q[i], q[(i + 1) % len(q)]); s = sgn(dot(n, c))
        if s == 0: raise ValueError('degenerate cone')
        N.append(n if s > 0 else tuple(-x for x in n))
    for n in N:
        if any(sgn(dot(n, v)) < 0 for v in q): raise ValueError('corners not convex')
    return N, q

# ---------------- parents ----------------
def TO_points(): return [p for b in ((0, 1, 2),) for perm in set(itertools.permutations(b)) for sg in itertools.product((1, -1), repeat=3) for p in [tuple(s * x for s, x in zip(sg, perm))]]
def P16_points():
    C = [(3, 3, 3), (3, -3, -3), (-3, 3, -3), (-3, -3, 3)]; pts = []
    for i, a in enumerate(C):
        for j, b in enumerate(C):
            if i != j: pts.append(tuple(Fr(a[k]) + Fr(b[k] - a[k], 3) for k in range(3)))
        pts.append(tuple(Fr(2 * a[k], 3) for k in range(3)))
    return pts
def parent(name):
    pts = sorted(set(TO_points() if name == 'TO' else P16_points())); F = hull_faces(pts)
    V = sorted({v for f in F for v in f}); E = sorted({tuple(sorted((f[i], f[(i + 1) % len(f)]))) for f in F for i in range(len(f))})
    return F, V, E

# ---------------- groups ----------------
OH = [(p, s) for p in itertools.permutations(range(3)) for s in itertools.product((1, -1), repeat=3)]
def act(g, v): p, s = g; return (s[0] * v[p[0]], s[1] * v[p[1]], s[2] * v[p[2]])
def mul(g, h): return (tuple(h[0][g[0][i]] for i in range(3)), tuple(g[1][i] * h[1][g[0][i]] for i in range(3)))
ID = ((0, 1, 2), (1, 1, 1))
def gdet(g): p, s = g; par = 1 if p in ((0, 1, 2), (1, 2, 0), (2, 0, 1)) else -1; return par * s[0] * s[1] * s[2]
def ginv(g): return next(h for h in OH if mul(g, h) == ID)
def closure(gens):
    S = {ID} | set(gens); ch = True
    while ch:
        ch = False
        for a in list(S):
            for b in list(S):
                c = mul(a, b)
                if c not in S: S.add(c); ch = True
    return frozenset(S)
TET = {(1, 1, 1), (1, -1, -1), (-1, 1, -1), (-1, -1, 1)}
TD = frozenset(g for g in OH if {act(g, v) for v in TET} == TET)
def subgroups(G):
    S = {closure([g]) for g in G}; ch = True
    while ch:
        ch = False
        for H in list(S):
            for g in G:
                if g not in H:
                    K = closure(list(H) + [g])
                    if K not in S: S.add(K); ch = True
    return S
def classes(subs, G):
    out = []; seen = set()
    for H in sorted(subs, key=lambda H: (len(H), sorted(H))):
        if H in seen: continue
        cl = {frozenset(mul(mul(g, h), ginv(g)) for h in H) for g in G}; seen |= cl; out.append((H, len(cl)))
    return out
def gname(H):
    """Schoenflies-type label from element statistics (order, det, fixed axes)"""
    def order(g):
        k, x = 1, g
        while x != ID: x = mul(x, g); k += 1
        return k
    st = Counter((order(g), gdet(g)) for g in H)
    return f'|{len(H)}|' + ','.join(f'{o}{"+" if d > 0 else "-"}x{c}' for (o, d), c in sorted(st.items()) if o > 1)
def stab_pts(K, pts): return [g for g in K if all(act(g, p) == p for p in pts)]

# ---------------- exact tiling test ----------------
def cone_key(N): return frozenset(prim(n) for n in N)
def tiling(N, K):
    """do the images of the rational cone {n.x >= 0, n in N} under the group K fill space with disjoint interiors?
    returns (ok, number of distinct images). Exact: one test point in every sector at every vertex of the arrangement of all walls."""
    tiles = list({cone_key([act(g, n) for n in N]) for g in K})
    planes = sorted({pline(n) for t in tiles for n in t})
    if len(planes) == 1: return (len(tiles) == 2), len(tiles)
    verts = set()
    for a, b in itertools.combinations(planes, 2):
        v = cross(a, b)
        if any(v): v = prim(v); verts.add(v); verts.add(tuple(-x for x in v))
    tl = [list(t) for t in tiles]
    for v in verts:
        thr = [n for n in planes if dot(n, v) == 0]; rays = []
        for n in thr: t = cross(v, n); rays.append(t); rays.append(tuple(-x for x in t))
        def half(r): # 0 or 1: side of the reference ray rays[0]
            c = dot(v, cross(rays[0], r)); d = dot(rays[0], r)
            return 0 if (c > 0 or (c == 0 and d > 0)) else 1
        def cmp(r1, r2):
            h1, h2 = half(r1), half(r2)
            if h1 != h2: return h1 - h2
            c = dot(v, cross(r1, r2)); return -1 if c > 0 else (1 if c < 0 else 0)
        rays = sorted(set(prim(r) for r in rays), key=cmp_to_key(cmp))
        for i in range(len(rays)):
            r1, r2 = rays[i], rays[(i + 1) % len(rays)]
            # direction strictly between r1 and r2: scale to comparable length (exact: use squared lengths via rational approx-free sum of unit-ish vectors)
            u = tuple(r1[k] * 1 + r2[k] * 1 for k in range(3))
            if not any(u) or dot(v, cross(r1, u)) <= 0 or dot(v, cross(u, r2)) <= 0:
                # angle >= pi can only happen with a single plane through v, excluded since v lies on two planes
                raise ValueError('sector')
            cnt = 0
            for t in tl:
                inside = True
                for n in t:
                    s = dot(n, v)
                    if s == 0: s = dot(n, u)
                    if s <= 0: inside = False; break
                cnt += inside
            if cnt != 1: return False, len(tiles)
    return True, len(tiles)
