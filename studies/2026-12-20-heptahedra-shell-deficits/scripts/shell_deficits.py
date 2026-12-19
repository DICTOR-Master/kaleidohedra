# Shell deficits of the DICTO Heptahedra clusters (3D pilot, 20 Dec 2026; DICTO "yes do the 3d trial too"; with Claude (Anthropic)).
# PURPOSE: the 3D reading of DICTO's angle-sequence idea: for body + shells 1..n, the outer boundary surface of the union of pieces,
# and at every corner of it the face angles and the deficit 360 - sum (Descartes' theorem: total = 360 * Euler characteristic).
# Clusters exactly as in studies/2026-11-30-heptahedron-spacefiller (layer2.py / shells_deep.py): a piece = tetrahedron T (centre
# corner T0 = O) cut at a third of each edge at its three other corners X, plus a translation; each shell = for every piece of the
# previous shell and each cut corner X, a copy moved by (2/3)(X - T0), duplicates removed. Uniform scale (irrelevant to angles):
# vertices of the solids taken with exact coordinates in Q(sqrt5).
# METHOD (exact, no mesh booleans): every piece face, with outward normal, is grouped by its exact plane; faces of opposite
# orientation in one plane cancel (identical polygons at once, others by exact convex clipping); what remains is the boundary.
# T-junctions are inserted, half-edges paired, and at every vertex the cycle of face corners is followed; coplanar neighbours merge,
# so a "corner" is a point that is neither inside a flat region nor inside a straight edge.
# Usage: python3 shell_deficits.py NMAX solid [solid ...]   -> results/deficits_<solid>.json, figure data results/mesh_<solid>_<n>.json
import sys, json, itertools, math, time
from fractions import Fraction as Fr
from collections import defaultdict
import numpy as np
from scipy.spatial import cKDTree
import mpmath
mpmath.mp.dps = 40

# ---------- Q(sqrt5) ----------
class Q5:
    __slots__ = ('a', 'b')
    def __init__(s, a=0, b=0):
        s.a = a if isinstance(a, Fr) else Fr(a); s.b = b if isinstance(b, Fr) else Fr(b)
    def __add__(s, o): o = q(o); return Q5(s.a + o.a, s.b + o.b)
    __radd__ = __add__
    def __sub__(s, o): o = q(o); return Q5(s.a - o.a, s.b - o.b)
    def __rsub__(s, o): return q(o) - s
    def __neg__(s): return Q5(-s.a, -s.b)
    def __mul__(s, o): o = q(o); return Q5(s.a * o.a + 5 * s.b * o.b, s.a * o.b + s.b * o.a)
    __rmul__ = __mul__
    def inv(s):
        n = s.a * s.a - 5 * s.b * s.b
        return Q5(s.a / n, -s.b / n)
    def __truediv__(s, o): return s * q(o).inv()
    def sign(s):
        if s.b == 0: return (s.a > 0) - (s.a < 0)
        if s.a == 0: return (s.b > 0) - (s.b < 0)
        sa, sb = (s.a > 0) - (s.a < 0), (s.b > 0) - (s.b < 0)
        if sa == sb: return sa
        d = s.a * s.a - 5 * s.b * s.b       # sign of |a| - |b|sqrt5
        return sa if d > 0 else (sb if d < 0 else 0)
    def iszero(s): return s.a == 0 and s.b == 0
    def __eq__(s, o): o = q(o); return s.a == o.a and s.b == o.b
    def __hash__(s): return hash((s.a, s.b))
    def f(s): return float(s.a) + float(s.b) * 5 ** 0.5
    def mp(s): return mpmath.mpf(s.a.numerator) / s.a.denominator + mpmath.mpf(s.b.numerator) / s.b.denominator * mpmath.sqrt(5)
    def key(s): return (s.a, s.b)
    def __repr__(s):
        if s.b == 0: return str(s.a)
        if s.a == 0: return f"{s.b}√5"
        return f"({s.a}{'+' if s.b > 0 else '-'}{abs(s.b)}√5)"
def q(x): return x if isinstance(x, Q5) else Q5(x)
def vadd(u, v): return tuple(a + b for a, b in zip(u, v))
def vsub(u, v): return tuple(a - b for a, b in zip(u, v))
def vmul(c, u): return tuple(c * a for a in u)
def dot(u, v): return u[0] * v[0] + u[1] * v[1] + u[2] * v[2]
def cross(u, v): return (u[1] * v[2] - u[2] * v[1], u[2] * v[0] - u[0] * v[2], u[0] * v[1] - u[1] * v[0])
def vkey(u): return tuple(c.key() for c in u)
def vf(u): return np.array([c.f() for c in u])

PHI = Q5(Fr(1, 2), Fr(1, 2)); IPHI = PHI - 1
ZERO = (Q5(), Q5(), Q5())

# ---------- the five solids, exact (same tetrahedra as layer2.solids(), up to scale) ----------
def solids():
    out = {}
    def edges_of(V, e2):
        return [(i, j) for i, j in itertools.combinations(range(len(V)), 2) if dot(vsub(V[i], V[j]), vsub(V[i], V[j])) == e2]
    I = []
    for s1 in (1, -1):
        for s2 in (1, -1): I += [(Q5(0), Q5(s1), s2 * PHI), (Q5(s1), s2 * PHI, Q5(0)), (s2 * PHI, Q5(0), Q5(s1))]
    E = set(edges_of(I, Q5(4)))
    out['icosahedron'] = [[ZERO] + [I[k] for k in t] for t in itertools.combinations(range(12), 3) if all(p in E for p in itertools.combinations(t, 2))]
    V = [tuple(Q5(s) if k == ax else Q5(0) for k in range(3)) for ax in range(3) for s in (1, -1)]
    E = set(edges_of(V, Q5(2)))
    out['octahedron'] = [[ZERO] + [V[k] for k in t] for t in itertools.combinations(range(6), 3) if all(p in E for p in itertools.combinations(t, 2))]
    Tv = [tuple(Q5(c) for c in v) for v in [(1, 1, 1), (1, -1, -1), (-1, 1, -1), (-1, -1, 1)]]
    out['tetrahedron'] = [[ZERO] + [Tv[k] for k in t] for t in itertools.combinations(range(4), 3)]
    Cv = [tuple(Q5(c) for c in v) for v in itertools.product((1, -1), repeat=3)]; tc = []
    for ax in range(3):
        for sg in (1, -1):
            f = [v for v in Cv if v[ax] == Q5(sg)]; C = tuple(Q5(sg) if k == ax else Q5(0) for k in range(3))
            tc += [[ZERO, C, p, r] for p, r in itertools.combinations(f, 2) if dot(vsub(p, r), vsub(p, r)) == Q5(4)]
    out['cube'] = tc
    D = [tuple(Q5(c) for c in s) for s in itertools.product((1, -1), repeat=3)]
    for x, y in itertools.product((1, -1), repeat=2):
        D += [(Q5(0), x * IPHI, y * PHI), (x * IPHI, y * PHI, Q5(0)), (y * PHI, Q5(0), x * IPHI)]
    e2 = min((dot(vsub(D[i], D[j]), vsub(D[i], D[j])) for i, j in itertools.combinations(range(20), 2)), key=lambda z: z.f())
    ed = edges_of(D, e2)
    # faces: 5-sets of vertices on a plane n.x = max with n along icosahedron vertices
    td = []
    for nv in I + [(v[1], v[0], v[2]) for v in I]:
        dd = [dot(nv, v) for v in D]; m = max(dd, key=lambda z: z.f()); f = [i for i in range(20) if dd[i] == m]
        if len(f) != 5: continue
        C = vmul(Q5(Fr(1, 5)), tuple(sum((D[i][k] for i in f), Q5()) for k in range(3)))
        td += [[ZERO, C, D[i], D[j]] for i, j in ed if i in f and j in f]
    assert len({tuple(vkey(v) for v in T) for T in td}) == len(td)
    out['dodecahedron'] = td
    return out

# ---------- piece faces ----------
def cutpt(T, x, y): return vadd(vmul(Q5(Fr(2, 3)), T[x]), vmul(Q5(Fr(1, 3)), T[y]))
def piece_faces(T):
    """7 faces of the cut tetrahedron, each a list of exact points (unordered)."""
    F = []
    for x in (1, 2, 3): F.append([cutpt(T, x, y) for y in range(4) if y != x])            # cut triangles
    F.append([cutpt(T, x, y) for x in (1, 2, 3) for y in (1, 2, 3) if y != x])           # hexagon opposite T0
    for k in (1, 2, 3):
        j, l = [m for m in (1, 2, 3) if m != k]
        F.append([T[0], cutpt(T, j, 0), cutpt(T, j, l), cutpt(T, l, j), cutpt(T, l, 0)])  # pentagons through T0
    return F

def plane_of(pts, inside):
    """normalised plane (n, d) with n's first nonzero coordinate 1, and orientation +1/-1 of the outward normal."""
    n = cross(vsub(pts[1], pts[0]), vsub(pts[2], pts[0]))
    k = next(i for i in range(3) if not n[i].iszero()); n = tuple(c / n[k] for c in n)
    d = dot(n, pts[0]); s = (d - dot(n, inside)).sign()
    assert s != 0
    return n, d, s

def order_ccw(pts, nout):
    """order convex polygon points counter-clockwise seen from the outward normal (float for ordering only)."""
    P = np.array([vf(p) for p in pts]); c = P.mean(0); nf = vf(nout); nf /= np.linalg.norm(nf)
    u = P[0] - c; u /= np.linalg.norm(u); w = np.cross(nf, u)
    ang = [math.atan2(np.dot(p - c, w), np.dot(p - c, u)) for p in P]
    return [pts[i] for i in np.argsort(ang)]

# ---------- clusters ----------
def build_layers(tets, nmax):
    L0 = [(tuple(T), ZERO) for T in tets]; layers = [L0]
    have = {(tuple(vkey(v) for v in T), vkey(t)) for T, t in L0}
    for d in range(1, nmax + 1):
        nxt = {}
        for T, t in layers[-1]:
            for m in (1, 2, 3):
                t2 = vadd(t, vmul(Q5(Fr(2, 3)), vsub(T[m], T[0])))
                k = (tuple(vkey(v) for v in T), vkey(t2))
                if k not in have and k not in nxt: nxt[k] = (T, t2)
        have |= set(nxt); layers.append(list(nxt.values()))
    return layers

# ---------- 2D exact clipping ----------
def cr2(a, b, c): return (b[0] - a[0]) * (c[1] - a[1]) - (b[1] - a[1]) * (c[0] - a[0])
def split_line(R, a, b):
    """split convex polygon R (CCW) by the line a->b: (left part, right part)."""
    s = [cr2(a, b, p) for p in R]; sg = [x.sign() for x in s]
    if all(g >= 0 for g in sg): return R, None
    if all(g <= 0 for g in sg): return None, R
    L, Rt = [], []
    n = len(R)
    for i in range(n):
        p, p2, g, g2 = R[i], R[(i + 1) % n], sg[i], sg[(i + 1) % n]
        if g >= 0: L.append(p)
        if g <= 0: Rt.append(p)
        if g * g2 < 0:
            t = s[i] / (s[i] - s[(i + 1) % n])
            x = (p[0] + t * (p2[0] - p[0]), p[1] + t * (p2[1] - p[1])); L.append(x); Rt.append(x)
    return (L if len(L) >= 3 else None), (Rt if len(Rt) >= 3 else None)
def area2(P): return sum((cr2(P[0], P[i], P[i + 1]) for i in range(1, len(P) - 1)), Q5())
def minus(R, Qp):
    """convex R minus convex Q (both CCW): list of convex pieces."""
    out, cur = [], R
    for i in range(len(Qp)):
        if cur is None: break
        left, right = split_line(cur, Qp[i], Qp[(i + 1) % len(Qp)])
        if right is not None and area2(right).sign() > 0: out.append(right)
        cur = left
    return out

# ---------- angle labels ----------
NICE = {}
for deg in (18, 30, 36, 45, 54, 60, 72, 90):
    c2 = {18: Q5(Fr(5, 8), Fr(1, 8)), 30: Q5(Fr(3, 4)), 36: Q5(Fr(3, 8), Fr(1, 8)), 45: Q5(Fr(1, 2)), 54: Q5(Fr(5, 8), Fr(-1, 8)),
          60: Q5(Fr(1, 4)), 72: Q5(Fr(3, 8), Fr(-1, 8)), 90: Q5(0)}[deg]
    NICE[c2.key()] = deg
def angle_form(d1, d2, deg_numeric):
    """exact form of the angle between directions d1, d2 (angle in (0, 360) known numerically): (rational degrees, atom c2 key or None, coefficient)."""
    g = dot(d1, d2); c2 = g * g / (dot(d1, d1) * dot(d2, d2)); sg = g.sign()
    base = NICE.get(c2.key())                      # acute angle with cos^2 = c2
    reflex = deg_numeric > 180
    th = deg_numeric if not reflex else 360 - deg_numeric
    # th = base_acute if cos>0, 180 - base_acute if cos<0
    if base is not None:
        r = base if sg > 0 else 180 - base
        assert abs(r - th) < 1e-9, (r, th)
        return (Fr(360 - r) if reflex else Fr(r)), None, 0
    k = 1 if sg > 0 else -1; r = Fr(0) if sg > 0 else Fr(180)
    if reflex: r, k = 360 - r, -k
    return r, c2.key(), k
def atom_val(key):
    c2 = Q5(*key); return mpmath.degrees(mpmath.acos(mpmath.sqrt(c2.mp())))
def atom_label(key):
    c2 = Q5(*key); return f"arccos √{c2}"

# ---------- boundary of a union ----------
def boundary(pieces, base_faces):
    """pieces: list of (shape index, translation). base_faces[s] = list of (ordered pts, n, d, orient). returns boundary polygons."""
    groups = defaultdict(list)
    for s, t in pieces:
        for fi, (pts, n, d, o) in enumerate(base_faces[s]):
            dd = d + dot(n, t)
            groups[(vkey(n), dd.key())].append((o, s, fi, t))
    polys = []   # (list of exact 3D pts CCW from outside, n, orient, plane key)
    nclip = 0
    for pk, lst in groups.items():
        os_ = {o for o, *_ in lst}
        def pts3(e):
            o, s, fi, t = e; return [vadd(p, t) for p in base_faces[s][fi][0]]
        if len(os_) == 1:
            for e in lst: polys.append((pts3(e), base_faces[e[1]][e[2]][1], e[0], pk))
            continue
        P = [pts3(e) for e in lst if e[0] > 0]; M = [pts3(e) for e in lst if e[0] < 0]
        fs = lambda x: frozenset(vkey(p) for p in x)
        common = {fs(x) for x in P} & {fs(x) for x in M}
        P = [x for x in P if fs(x) not in common]; M = [x for x in M if fs(x) not in common]
        if not P and not M: continue
        n = base_faces[lst[0][1]][lst[0][2]][1]
        ax = int(np.argmax(np.abs(vf(n)))); keep = [i for i in range(3) if i != ax]
        dval = Q5(*pk[1])
        def to2(poly):
            p2 = [(p[keep[0]], p[keep[1]]) for p in poly]
            return p2 if area2(p2).sign() > 0 else p2[::-1]
        def to3(p2):
            p = [None] * 3; p[keep[0]], p[keep[1]] = p2
            p[ax] = (dval - n[keep[0]] * p2[0] - n[keep[1]] * p2[1]) / n[ax]; return tuple(p)
        for side, A, B in ((1, P, M), (-1, M, P)):
            B2 = [to2(b) for b in B]; Bb = [(min(x[0].f() for x in b), max(x[0].f() for x in b), min(x[1].f() for x in b), max(x[1].f() for x in b)) for b in B2]
            for a in A:
                a2 = to2(a); bb = (min(x[0].f() for x in a2), max(x[0].f() for x in a2), min(x[1].f() for x in a2), max(x[1].f() for x in a2))
                parts = [a2]
                for b, q_ in zip(B2, Bb):
                    if q_[0] > bb[1] - 1e-12 or q_[1] < bb[0] + 1e-12 or q_[2] > bb[3] - 1e-12 or q_[3] < bb[2] + 1e-12: continue
                    nclip += 1; parts = [r for pp in parts for r in minus(pp, b)]
                    if not parts: break
                for pp in parts:
                    p3 = [to3(x) for x in pp]
                    p3 = order_ccw(p3, vmul(Q5(side), n))
                    polys.append((p3, n, side, pk))
    return polys, nclip

def analyse(polys, mode='solid'):
    # vertices
    vid = {}; VX = []
    def gid(p):
        k = vkey(p)
        if k not in vid: vid[k] = len(VX); VX.append(p)
        return vid[k]
    F = [[gid(p) for p in P] for P, *_ in polys]
    # drop repeated consecutive ids
    F = [[f[i] for i in range(len(f)) if f[i] != f[i - 1]] for f in F]
    XF = np.array([vf(p) for p in VX]); tree = cKDTree(XF)
    # T-junctions: insert vertices lying strictly inside an edge
    nins = 0; F2 = []
    for f in F:
        g = []
        for i in range(len(f)):
            a, b = f[i], f[(i + 1) % len(f)]; g.append(a)
            pa, pb = XF[a], XF[b]; L = np.linalg.norm(pb - pa)
            cand = tree.query_ball_point((pa + pb) / 2, L / 2 + 1e-9)
            ins = []
            for c in cand:
                if c in (a, b): continue
                pc = XF[c]
                if np.linalg.norm(np.cross(pc - pa, pb - pa)) > 1e-9 * max(L, 1): continue
                tt = np.dot(pc - pa, pb - pa) / L / L
                if not (1e-12 < tt < 1 - 1e-12): continue
                e, w = vsub(VX[b], VX[a]), vsub(VX[c], VX[a])
                if all(x.iszero() for x in cross(e, w)): ins.append((tt, c))
            for tt, c in sorted(ins): g.append(c); nins += 1
        F2.append(g)
    F = F2
    # half-edges
    he = defaultdict(list)
    for fi, f in enumerate(F):
        for i in range(len(f)): he[(f[i], f[(i + 1) % len(f)])].append(fi)
    bad = sum(1 for (a, b), l in he.items() if len(he.get((b, a), [])) != len(l))
    nonman = sum(1 for (a, b), l in he.items() if len(l) > 1)
    # twin pairing (manifold edges: unique; non-manifold: around the edge, pair across the empty wedge)
    twin = {}
    for (a, b), l in he.items():
        if a > b: continue
        m = he.get((b, a), [])
        if len(l) == 1 and len(m) == 1: twin[(a, b, l[0])] = m[0]; twin[(b, a, m[0])] = l[0]; continue
        if len(l) != len(m): continue
        ax = XF[b] - XF[a]; ax /= np.linalg.norm(ax)
        ref = None; items = []
        for fi, dirn in [(x, 1) for x in l] + [(x, -1) for x in m]:
            f = F[fi]; c = XF[f].mean(0) - XF[a]; c -= np.dot(c, ax) * ax
            if ref is None: ref = c / np.linalg.norm(c); ref2 = np.cross(ax, ref)
            items.append((math.atan2(np.dot(c, ref2), np.dot(c, ref)), fi, dirn))
        items.sort()
        # face polygon with a->b (CCW from outside, normal n): the solid lies on the side -n. Pair each a->b face with the
        # neighbouring b->a face across the empty wedge (outside of both).
        k = len(items)
        for i in range(k):
            ang, fi, dirn = items[i]
            if dirn != 1: continue
            fi_n = polys[fi][1]; o = polys[fi][2]; nvec = vf(polys[fi][1]) * o
            # which neighbour is across air: the one on the side of the outward normal
            nxt, prv = items[(i + 1) % k], items[(i - 1) % k]
            cn = XF[F[nxt[1]]].mean(0) - XF[a]; side = np.dot(cn - np.dot(cn, ax) * ax, nvec)
            across_air = side > 0 and nxt[2] == -1
            other = (nxt if across_air else prv) if mode == 'solid' else (prv if across_air else nxt)
            twin[(a, b, fi)] = other[1]; twin[(b, a, other[1])] = fi
    # corner arcs at each vertex
    arcs = defaultdict(dict)   # v -> {(prev, next, face): ...}
    for fi, f in enumerate(F):
        k = len(f)
        for i in range(k): arcs[f[i]][(f[i - 1], f[(i + 1) % k], fi)] = True
    corners = []; nV = 0; vert_of = {}; open_cycles = 0
    angle_num = lambda v, a, b: math.degrees(math.acos(max(-1, min(1, np.dot(XF[a] - XF[v], XF[b] - XF[v]) / np.linalg.norm(XF[a] - XF[v]) / np.linalg.norm(XF[b] - XF[v])))))
    for v, A in arcs.items():
        left = dict(A); by_face = defaultdict(list)
        for (p, nx, fi) in A: by_face[fi].append((p, nx))
        while left:
            start = next(iter(left)); cyc = []; cur = start; ok = True
            while True:
                del left[cur]; cyc.append(cur)
                p, nx, fi = cur
                g = twin.get((v, nx, fi))
                if g is None: ok = False; break
                cand = [(pp, nn, g) for pp, nn in by_face[g] if pp == nx]
                if not cand: ok = False; break
                cur = cand[0]
                if cur == start: break
                if cur not in left: ok = False; break
            if not ok: open_cycles += 1
            nV += 1; vid_copy = nV - 1
            for c in cyc: vert_of[(v, c[2])] = vid_copy
            # merge consecutive coplanar arcs
            seq = [(polys[fi][3], polys[fi][2], p, nx, angle_num(v, p, nx), fi) for p, nx, fi in cyc]
            # rotate so that seq[0] starts a new plane
            if len({(s[0], s[1]) for s in seq}) > 1:
                while (seq[0][0], seq[0][1]) == (seq[-1][0], seq[-1][1]): seq = seq[1:] + seq[:1]
            merged = []
            for s in seq:
                if merged and (merged[-1]['pk'], merged[-1]['o']) == (s[0], s[1]):
                    merged[-1]['nx'] = s[3]; merged[-1]['deg'] += s[4]; merged[-1]['last'] = s[5]
                else: merged.append({'pk': s[0], 'o': s[1], 'p': s[2], 'nx': s[3], 'deg': s[4], 'first': s[5], 'last': s[5]})
            total = sum(m['deg'] for m in merged)
            if len(merged) == 1 and abs(total - 360) < 1e-7: continue
            if len(merged) == 2 and all(abs(m['deg'] - 180) < 1e-7 for m in merged): continue
            # corner
            forms = []
            for m in merged:
                d1, d2 = vsub(VX[m['p']], VX[v]), vsub(VX[m['nx']], VX[v])
                if abs(m['deg'] - 180) < 1e-7: forms.append((Fr(180), None, 0)); continue
                forms.append(angle_form(d1, d2, m['deg']))
            # convexity of each fold between consecutive merged faces: next face's interior vs this face's plane
            kinds = []
            for i, m in enumerate(merged):
                m2 = merged[(i + 1) % len(merged)]
                nA = vmul(Q5(m['o']), polys[m['last']][1])
                fB = F[m2['first']]; j = fB.index(v); dB = vsub(VX[fB[(j + 1) % len(fB)]], VX[v]); dB2 = vsub(VX[fB[j - 1]], VX[v])
                sgn = dot(nA, vadd(dB, dB2)).sign()
                kinds.append('convex' if sgn < 0 else ('reflex' if sgn > 0 else 'flat'))
            corners.append({'v': v, 'xyz': XF[v].tolist(), 'deg': [m['deg'] for m in merged], 'forms': forms, 'folds': kinds,
                            'deficit_num': 360 - total, 'copy': vid_copy})
    # components (faces joined by twins)
    par = list(range(len(F)))
    def find(x):
        while par[x] != x: par[x] = par[par[x]]; x = par[x]
        return x
    for (a, b, fi), g in twin.items(): par[find(fi)] = find(g)
    comp = defaultdict(lambda: {'F': 0, 'E2': 0, 'V': set(), 'vol': 0.0, 'area': 0.0})
    for fi, f in enumerate(F):
        c = comp[find(fi)]; c['F'] += 1; c['E2'] += len(f)
        P = XF[f]; nrm = sum(np.cross(P[i], P[(i + 1) % len(P)]) for i in range(len(P))) / 2
        c['vol'] += np.dot(P[0], nrm) / 3; c['area'] += np.linalg.norm(nrm)
    for (v, fi), vc in vert_of.items(): comp[find(fi)]['V'].add(vc)
    comps = []
    for r, c in comp.items():
        chi = len(c['V']) - c['E2'] // 2 + c['F']
        comps.append({'chi': chi, 'g': (2 - chi) / 2, 'V': len(c['V']), 'E': c['E2'] // 2, 'F': c['F'], 'volume': c['vol'], 'area': c['area'],
                      'kind': 'outer' if c['vol'] > 0 else 'cavity', 'root': r})
    copy_face = {}
    for (v, fi), vc in vert_of.items(): copy_face.setdefault(vc, fi)
    for cc in corners: cc['comp'] = find(copy_face[cc['copy']])
    return {'nV': nV, 'F': F, 'XF': XF, 'corners': corners, 'comps': comps, 'nins': nins, 'bad': bad, 'nonman': nonman, 'open_cycles': open_cycles}

def summarise(A, keep_corners):
    cs = A['corners']; exact = []
    for c in cs:
        r = Fr(360); at = defaultdict(int)
        for rr, key, k in c['forms']:
            r -= rr
            if key is not None: at[key] -= k
        at = {k: v for k, v in at.items() if v}
        val = mpmath.mpf(r.numerator) / r.denominator + sum(v * atom_val(k) for k, v in at.items())
        assert abs(float(val) - c['deficit_num']) < 1e-7, (val, c['deficit_num'])
        c['deficit_exact'] = (str(r), tuple(sorted((f'{k[0]}|{k[1]}', v) for k, v in at.items())))
        c['deficit_mp'] = val; exact.append(val)
        c['sign'] = 'spike' if val > mpmath.mpf(10) ** -25 else ('pit' if val < -mpmath.mpf(10) ** -25 else 'flat')
        c['shape'] = 'convex' if all(k == 'convex' for k in c['folds']) else ('concave' if all(k == 'reflex' for k in c['folds']) else 'saddle')
    tot = sum(exact) if exact else mpmath.mpf(0)
    chi = sum(cp['chi'] for cp in A['comps'])
    rtot = sum((Fr(c['deficit_exact'][0]) for c in cs), Fr(0)); atot = defaultdict(int)
    for c in cs:
        for k, v in c['deficit_exact'][1]: atot[k] += v
    atot = {k: v for k, v in atot.items() if v}
    dist = {}
    for c in cs:
        key = mpmath.nstr(c['deficit_mp'], 25)
        d = dist.setdefault(key, {'deg': float(c['deficit_mp']), 'mp': key, 'count': 0, 'exact_forms': set(), 'sign': c['sign'], 'shapes': defaultdict(int)})
        d['count'] += 1; d['exact_forms'].add(c['deficit_exact']); d['shapes'][c['shape']] += 1
    for d in dist.values(): d['exact_forms'] = sorted(d['exact_forms']); d['shapes'] = dict(d['shapes'])
    out = {'vertices': A['nV'], 'corners': len(cs), 'spikes': sum(c['sign'] == 'spike' for c in cs), 'pits': sum(c['sign'] == 'pit' for c in cs),
           'flat': sum(c['sign'] == 'flat' for c in cs), 'convex': sum(c['shape'] == 'convex' for c in cs), 'concave': sum(c['shape'] == 'concave' for c in cs),
           'saddle': sum(c['shape'] == 'saddle' for c in cs), 'tjunctions': A['nins'], 'unpaired_halfedges': A['bad'],
           'nonmanifold_halfedges': A['nonman'], 'open_cycles': A['open_cycles'],
           'components': [{k: v for k, v in cp.items() if k != 'root'} for cp in A['comps']], 'chi': chi,
           'total_deficit_num': float(tot), 'total_deficit_exact': (str(rtot), sorted(atot.items())), 'descartes_err': float(abs(tot - 360 * chi)),
           'distinct': sorted(dist.values(), key=lambda d: d['deg']),
           'min_abs': min((abs(float(v)) for v in exact if abs(v) > mpmath.mpf(10) ** -25), default=0.0)}
    if keep_corners:
        out['corner_list'] = [{'xyz': [round(x, 6) for x in c['xyz']], 'deficit': float(c['deficit_mp']), 'sign': c['sign'], 'shape': c['shape']} for c in cs]
    return out

def main():
    nmax = int(sys.argv[1]); S = solids(); t0 = time.time()
    expect = {'dodecahedron': 60, 'icosahedron': 20, 'cube': 24, 'tetrahedron': 4, 'octahedron': 8}
    for nm in sys.argv[2:]:
        tets = S[nm]; assert len(tets) == expect[nm], (nm, len(tets))
        base = []
        for T in tets:
            inside = vmul(Q5(Fr(1, 4)), tuple(sum((T[i][k] for i in range(4)), Q5()) for k in range(3)))
            bf = []
            for pts in piece_faces(T):
                n, d, o = plane_of(pts, inside); bf.append((order_ccw(pts, vmul(Q5(o), n)), n, d, o))
            base.append(bf)
        sidx = {tuple(vkey(v) for v in T): i for i, T in enumerate(tets)}
        layers = build_layers(tets, nmax)
        # core: solid angle of each piece at the centre (Van Oosterom-Strackee), in steradians and in the 720-degree measure
        core = []
        for T in tets:
            a, b, c = [vf(T[i]) for i in (1, 2, 3)]
            na, nb, nc = map(np.linalg.norm, (a, b, c))
            om = 2 * math.atan2(abs(np.dot(a, np.cross(b, c))), na * nb * nc + np.dot(a, b) * nc + np.dot(a, c) * nb + np.dot(b, c) * na)
            core.append(om)
        res = {'solid': nm, 'pieces_per_layer': [len(L) for L in layers], 'core_solid_angles_sr': sorted(set(round(x, 12) for x in core)),
               'core_sum_sr': sum(core), 'rings': []}
        print(f"{nm}: layers {res['pieces_per_layer']}; core solid angles {res['core_solid_angles_sr']} sr, sum {sum(core):.12f} (4pi = {4 * math.pi:.12f})", flush=True)
        pieces = []
        for n in range(nmax + 1):
            pieces += [(sidx[tuple(vkey(v) for v in T)], t) for T, t in layers[n]]
            polys, nclip = boundary(pieces, base)
            ring = {'n': n, 'pieces': len(pieces), 'boundary_polys': len(polys), 'clips': nclip}
            for mode in ('closed', 'open'):
                A = analyse(polys, 'solid' if mode == 'closed' else 'air')
                ring[mode] = summarise(A, keep_corners=n <= 4)
                if mode == 'closed': Aclosed = A
                sm = ring[mode]
                print(f"PROGRESS {n / nmax:.2f} {nm} n={n} {mode}: pieces {len(pieces)}, polys {len(polys)}, clips {nclip}, corners {sm['corners']} "
                      f"(spike {sm['spikes']} pit {sm['pits']} flat {sm['flat']}; convex {sm['convex']} concave {sm['concave']} saddle {sm['saddle']}), "
                      f"comps {[(cp['kind'], cp['chi']) for cp in sm['components']]}, total {sm['total_deficit_num']:.9f} = 360*chi {360 * sm['chi']} (err {sm['descartes_err']:.1e}); "
                      f"distinct {len(sm['distinct'])}; min|def| {sm['min_abs']:.6f}; unpaired {sm['unpaired_halfedges']} nonmanifold {sm['nonmanifold_halfedges']} open {sm['open_cycles']} [{time.time() - t0:.0f}s]", flush=True)
            res['rings'].append(ring); A = Aclosed
            if n <= 4:
                pid = {}; json.dump({'XF': A['XF'].tolist(), 'F': A['F'], 'plane': [pid.setdefault((p[3], p[2]), len(pid)) for p in polys]}, open(f'../results/mesh_{nm}_{n}.json', 'w'))
        json.dump(res, open(f'../results/deficits_{nm}.json', 'w'), default=str)
main()
