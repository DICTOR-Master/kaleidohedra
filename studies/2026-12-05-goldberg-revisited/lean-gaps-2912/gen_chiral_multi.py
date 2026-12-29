#!/usr/bin/env python3
"""Chirality certificates of the pentahedron families with two or three parameters (paper #129, Proposition 4).

usage:
  gen_chiral_multi.py lean > GoldbergRevisited/ChiralMultiCerts.lean     (needs scipy for the multiplier search)
  gen_chiral_multi.py lean2 > GoldbergRevisited/ChiralMultiCerts2.lean   (the end k = h of 5-XIII-1)
  gen_chiral_multi.py <family> <max depth>                                (exploration: prints the failing boxes)

For each family (FAM): the corners as polynomials in at most three parameters x, y, z (in the frame of the family,
Gram form G), a box of parameters, and a cover of the box by a tree of cuts.  On each leaf the search of the Lean
module ChiralMulti is run here in exact rational arithmetic: no injective map of the corners keeps all squared
distances and reverses the orientation.  A branch is closed by a polynomial with no zero on the box, certified by
the coefficient test (substitute t = (lo + hi s)/(1 + s), t = lo + s or t = c in each variable; all coefficients
nonnegative, one positive).  At a full map, a combination sum q_m (d(pi i, pi j) - d(i, j)) with polynomial
multipliers q_m may be used; the multipliers are found by a linear programme (float, then exact rationals) and the
combination is then tested exactly.  Lean checks every leaf again in the kernel; nothing here is trusted.
"""
import sys, itertools, json, time
from fractions import Fraction as Fr
from functools import lru_cache

# ---------------------------------------------------------------- sparse polynomials in three variables
def padd(p, q):
    r = dict(p)
    for k, v in q.items():
        r[k] = r.get(k, 0) + v
        if r[k] == 0: del r[k]
    return r
def pscale(c, p): return {k: c * v for k, v in p.items()} if c != 0 else {}
def psub(p, q): return padd(p, pscale(-1, q))
def pmul(p, q):
    r = {}
    for (a, b, c), v in p.items():
        for (d, e, f), w in q.items():
            k = (a + d, b + e, c + f)
            r[k] = r.get(k, 0) + v * w
    return {k: v for k, v in r.items() if v != 0}
def const(c): return {(0, 0, 0): Fr(c)} if c != 0 else {}
X = {(1, 0, 0): Fr(1)}; Y = {(0, 1, 0): Fr(1)}; Z = {(0, 0, 1): Fr(1)}
def lin(c0=0, x=0, y=0, z=0):
    r = {}
    for k, v in (((0,0,0), c0), ((1,0,0), x), ((0,1,0), y), ((0,0,1), z)):
        if v != 0: r[k] = Fr(v)
    return r
def pev(p, pt): return sum(v * pt[0]**k[0] * pt[1]**k[1] * pt[2]**k[2] for k, v in p.items())
def key(p): return tuple(sorted(p.items()))

# ---------------------------------------------------------------- the sign test on a box
# box: three intervals (lo, hi) with hi None for lo < x
@lru_cache(maxsize=None)
def upoly(i, d, lo, hi):
    """coefficients in s of (lo + hi s)^i (1 + s)^(d - i)   (hi None: (lo + s)^i)"""
    def mul(a, b):
        r = [Fr(0)] * (len(a) + len(b) - 1)
        for x, u in enumerate(a):
            for y, v in enumerate(b): r[x + y] += u * v
        return r
    r = [Fr(1)]
    if hi is not None and hi == lo:
        return (lo ** i,)
    if hi is None:
        for _ in range(i): r = mul(r, [lo, Fr(1)])
        return tuple(r)
    for _ in range(i): r = mul(r, [lo, hi])
    for _ in range(d - i): r = mul(r, [Fr(1), Fr(1)])
    return tuple(r)

def transform(p, box):
    if not p: return {}
    d = [max(k[v] for k in p) for v in range(3)]
    r = {}
    for k, c in p.items():
        us = [upoly(k[v], d[v], box[v][0], box[v][1]) for v in range(3)]
        for a, ua in enumerate(us[0]):
            if ua == 0: continue
            for b, ub in enumerate(us[1]):
                if ub == 0: continue
                for e, ue in enumerate(us[2]):
                    if ue == 0: continue
                    r[(a, b, e)] = r.get((a, b, e), 0) + c * ua * ub * ue
    return r

def transformD(p, box, D):
    """as transform, with the given degrees D (at least the degrees of p)"""
    r = {}
    for k, c in p.items():
        us = [upoly(k[v], D[v], box[v][0], box[v][1]) for v in range(3)]
        for a, ua in enumerate(us[0]):
            if ua == 0: continue
            for b, ub in enumerate(us[1]):
                if ub == 0: continue
                for e, ue in enumerate(us[2]):
                    if ue == 0: continue
                    r[(a, b, e)] = r.get((a, b, e), 0) + c * ua * ub * ue
    return r

def lp_combo(gs, box, nv):
    """multipliers q_m of degree at most 1 with sum q_m g_m certified nonzero on the box (float LP for the
    support, then exact rationals, then the exact sign test); None if not found"""
    try:
        import numpy as np
        from scipy.optimize import linprog
    except ImportError:
        return None
    monos = [(0, 0, 0)] + [tuple(1 if i == v else 0 for i in range(3)) for v in range(nv) if box[v][1] is None or box[v][0] != box[v][1]]
    D = [max(max(k[v] for k in g) for _, _, g in gs) + 1 for v in range(3)]
    cols = []; polys = []
    for (i, j, g) in gs:
        for mu in monos:
            p = pmul({mu: Fr(1)}, g)
            polys.append((i, j, mu)); cols.append(transformD(p, box, D))
    keys = sorted(set(k for c in cols for k in c))
    if not keys: return None
    M = np.array([[float(c.get(k, 0)) for c in cols] for k in keys])
    scale = np.abs(M).max(axis=0); scale[scale == 0] = 1.0
    Ms = M / scale
    N = len(cols); K = len(keys)
    # variables [lam (free), u >= |lam|]; minimise sum u; M lam >= 0; sum of M lam = 1
    c = np.concatenate([np.zeros(N), np.ones(N)])
    A_ub = np.block([[np.eye(N), -np.eye(N)], [-np.eye(N), -np.eye(N)], [-Ms, np.zeros((K, N))]])
    b_ub = np.zeros(2 * N + K)
    A_eq = np.concatenate([Ms.sum(axis=0), np.zeros(N)]).reshape(1, -1)
    try:
        res = linprog(c, A_ub=A_ub, b_ub=b_ub, A_eq=A_eq, b_eq=[1.0], bounds=[(None, None)] * N + [(0, None)] * N, method="highs")
    except Exception:
        return None
    if not res.success: return None
    lam = res.x[:N] / scale
    big = max(abs(x) for x in lam)
    if big == 0: return None
    lam = [x / big for x in lam]
    for den in (1, 2, 4, 12, 60, 1000, 10 ** 5, 10 ** 8):
        rl = [Fr(x).limit_denominator(den) if abs(x) > 1e-9 else Fr(0) for x in lam]
        if all(x == 0 for x in rl): continue
        qs = {}
        for (i, j, mu), x in zip(polys, rl):
            if x != 0: qs.setdefault((i, j), {})[mu] = x
        tot = {}
        gd = {(i, j): g for i, j, g in gs}
        for (i, j), qp in qs.items(): tot = padd(tot, pmul(qp, gd[(i, j)]))
        if tot and nz(tot, box):
            return [(qp, i, j) for (i, j), qp in sorted(qs.items())]
    return None

NZ = {}
def pos(p, box):
    t = transform(p, box)
    return all(v >= 0 for v in t.values()) and any(v > 0 for v in t.values())
def nz(p, box):
    k = (key(p), box)
    if k not in NZ:
        NZ[k] = pos(p, box) or pos(pscale(-1, p), box)
    return NZ[k]

# ---------------------------------------------------------------- families
def V(*c): return tuple(c if isinstance(c, dict) else const(c) for c in c)
half = Fr(1, 2)
gE = [[1, 0, 0], [0, 1, 0], [0, 0, 1]]
gH = [[1, half, 0], [half, 1, 0], [0, 0, 1]]
INF = None
FAM = {}
WALLS = {'5XI': [[1, '1/2'], [1, '1/4']]}
SETTINGS = []
WALLS = {k: [(v, Fr(c)) for v, c in w] for k, w in WALLS.items()}
# 5-VIII-1 / h:  x = c, y = u (W/h = 3 c + u)
FAM['5VIII1'] = dict(G=gE, nv=2, dom=((Fr(0), INF), (Fr(0), INF), (Fr(0), Fr(0))), sample=(Fr(1, 2), Fr(5, 2), Fr(0)),
    corners=[V(0, 0, 0), V(0, 1, 0), V(X, 0, 1), V(lin(0, 1, half), 0, 0), V(lin(0, 2, half), 1, 0), V(lin(0, 1, half), 0, 1)])
# 5-XI in the hex frame: x = a, y = l
a, l = X, Y
oml = lin(1, 0, -1)
FAM['5XI'] = dict(walls=WALLS.get('5XI', []), G=gH, nv=2, dom=((Fr(0), INF), (Fr(0), Fr(1)), (Fr(0), Fr(0))), sample=(half, Fr(1, 3), Fr(0)),
    corners=[V(0, 0, 0), V(0, oml, pmul(pscale(2, a), oml)), V(0, 0, pscale(Fr(3, 2), a)), V(1, 0, a),
             V(half, half, pscale(Fr(3, 2), a)), V(oml, 0, padd(a, pscale(2, pmul(a, l))))])
# 5-XII: x = a, y = h
FAM['5XII'] = dict(G=gH, nv=2, dom=((Fr(0), INF), (Fr(0), INF), (Fr(0), Fr(0))), sample=(half, Fr(1), Fr(0)),
    corners=[V(0, 0, 0), V(1, 0, X), V(0, 1, lin(0, 2)), V(0, 0, lin(0, 3, 1)), V(1, 0, lin(0, 1, 1)), V(0, 1, lin(0, 2, 1))])
# 5-XIII-1: x = a, y = k, z = m  (h = k + m)
FAM['5XIII1'] = dict(walls=WALLS.get('5XIII1', []), G=gH, nv=3, dom=((Fr(0), INF), (Fr(0), INF), (Fr(0), INF)), sample=(half, Fr(1, 3), Fr(2, 3)),
    corners=[V(0, 0, 0), V(1, 0, X), V(0, 1, lin(0, 2)), V(0, 0, lin(0, Fr(3, 2), half, half)), V(1, 0, lin(0, 1, 0, 1)),
             V(0, 1, lin(0, 2, 1))])
# 5-XIV-1: x = p, y = q, z = f
FAM['5XIV1'] = dict(walls=WALLS.get('5XIV1', []), G=gH, nv=3, dom=((Fr(0), INF), (Fr(0), INF), (Fr(0), INF)), sample=(half, Fr(1), Fr(1, 3)),
    corners=[V(0, 0, 0), V(1, 0, X), V(0, 1, lin(0, 1, 1)), V(0, 0, lin(0, 2, 1, 1)), V(1, 0, lin(0, 2, 2, 1)),
             V(0, 1, lin(0, 1, 1, 1))])

# 5-XIII-0, off the plane h = 3 a:  x = a, y = u, h = 3 a + u;  and  x = h, y = u, a = h / 3 + u
P0 = (Fr(0), INF); Z0 = (Fr(0), Fr(0)); third = Fr(1, 3)
FAM["5XIII0p"] = dict(G=gH, nv=2, dom=(P0, P0, Z0), sample=(half, Fr(1), Fr(0)),
    corners=[V(0, 0, 0), V(1, 0, X), V(0, 1, lin(0, 2)), V(0, 0, lin(0, 3, half)), V(1, 0, lin(0, 4, 1))])
FAM["5XIII0m"] = dict(G=gH, nv=2, dom=(P0, P0, Z0), sample=(half, Fr(1), Fr(0)),
    corners=[V(0, 0, 0), V(1, 0, lin(0, third, 1)), V(0, 1, lin(0, 2 * third, 2)), V(0, 0, lin(0, 1, Fr(3, 2))),
             V(1, 0, lin(0, 4 * third, 1))])
# 5-XIII-0 on the plane h = 3 a, heights in units of sqrt2/4:  x = tau, a = (sqrt2/4) tau
gL = [[1, half, 0], [half, 1, 0], [0, 0, Fr(1, 8)]]
FAM["5XIII0L"] = dict(G=gL, nv=1, dom=((Fr(0), Fr(1)), Z0, Z0), sample=(half, Fr(0), Fr(0)),
    corners=[V(0, 0, 0), V(1, 0, X), V(0, 1, lin(0, 2)), V(0, 0, lin(0, 3)), V(1, 0, lin(0, 4))])
# 5-XIV-0 off the line p = q:  x = p, y = u, q = p + u;  and  x = q, y = u, p = q + u
FAM["5XIV0p"] = dict(G=gH, nv=2, dom=(P0, P0, Z0), sample=(half, Fr(1), Fr(0)),
    corners=[V(0, 0, 0), V(1, 0, X), V(0, 1, lin(0, 2, 1)), V(0, 0, lin(0, 3, 1)), V(1, 0, lin(0, 4, 2))])
FAM["5XIV0m"] = dict(G=gH, nv=2, dom=(P0, P0, Z0), sample=(half, Fr(1), Fr(0)),
    corners=[V(0, 0, 0), V(1, 0, lin(0, 1, 1)), V(0, 1, lin(0, 2, 1)), V(0, 0, lin(0, 3, 2)), V(1, 0, lin(0, 4, 2))])

# 5-XIII-1 on the face a = 0, off the line k = h / 2:  x = k, y = u, h = 2 k + u;  and  x = h - k, y = u, h = 2 x + u
FAM["5XIII1a0p"] = dict(G=gH, nv=2, dom=(P0, P0, Z0), sample=(half, Fr(1), Fr(0)),
    corners=[V(0, 0, 0), V(1, 0, 0), V(0, 1, 0), V(0, 0, lin(0, 1, half)), V(1, 0, lin(0, 1, 1)), V(0, 1, X)])
FAM["5XIII1a0m"] = dict(G=gH, nv=2, dom=(P0, P0, Z0), sample=(half, Fr(1), Fr(0)),
    corners=[V(0, 0, 0), V(1, 0, 0), V(0, 1, 0), V(0, 0, lin(0, 1, half)), V(1, 0, X), V(0, 1, lin(0, 1, 1))])

# 5-XIII-1 at the end k = h (five corners), in the three charts of 5-XIII-0
FAM["5XIII1khp"] = dict(G=gH, nv=2, dom=(P0, P0, Z0), sample=(half, Fr(1), Fr(0)),
    corners=[V(0, 0, 0), V(1, 0, X), V(0, 1, lin(0, 2)), V(0, 0, lin(0, 3, half)), V(0, 1, lin(0, 5, 1))])
FAM["5XIII1khm"] = dict(G=gH, nv=2, dom=(P0, P0, Z0), sample=(half, Fr(1), Fr(0)),
    corners=[V(0, 0, 0), V(1, 0, lin(0, third, 1)), V(0, 1, lin(0, 2 * third, 2)), V(0, 0, lin(0, 1, Fr(3, 2))),
             V(0, 1, lin(0, 5 * third, 2))])
FAM["5XIII1khL"] = dict(G=gL, nv=1, dom=((Fr(0), Fr(1)), Z0, Z0), sample=(half, Fr(0), Fr(0)),
    corners=[V(0, 0, 0), V(1, 0, X), V(0, 1, lin(0, 2)), V(0, 0, lin(0, 3)), V(0, 1, lin(0, 5))])
ONE = (Fr(1), INF)
SETTINGS2 = [("5XIII1khp", 2, None, ""), ("5XIII1khp", 2, (Z0, P0, Z0), "a0"), ("5XIII1khm", 2, None, ""),
             ("5XIII1khL", 2, (P0, Z0, Z0), "")]
SETTINGS = [("5VIII1", 2, None, ""), ("5XII", 2, None, ""), ("5XI", 10, None, ""), ("5XIII1", 2, None, ""), ("5XIII1a0p", 2, None, ""), ("5XIII1a0m", 2, None, ""),
            ("5XIV1", 2, None, ""), ("5XIV1", 2, (Z0, P0, P0), "p0"), ("5XIV1", 2, (P0, Z0, P0), "q0"),
            ("5XIII0p", 2, None, ""), ("5XIII0p", 2, (Z0, P0, Z0), "a0"), ("5XIII0m", 2, None, ""),
            ("5XIII0L", 2, None, ""), ("5XIII0L", 2, (ONE, Z0, Z0), "hi"),
            ("5XIV0p", 2, None, ""), ("5XIV0p", 2, (Z0, P0, Z0), "p0"), ("5XIV0m", 2, None, ""),
            ("5XIV0m", 2, (Z0, P0, Z0), "q0")]

def vsub(u, v): return tuple(psub(x, y) for x, y in zip(u, v))
def qG(G, v):
    r = {}
    for i in range(3):
        for j in range(3):
            if G[i][j] != 0: r = padd(r, pscale(Fr(G[i][j]), pmul(v[i], v[j])))
    return r
def cross(u, v):
    return (psub(pmul(u[1], v[2]), pmul(u[2], v[1])), psub(pmul(u[2], v[0]), pmul(u[0], v[2])), psub(pmul(u[0], v[1]), pmul(u[1], v[0])))
def dotp(u, v):
    r = {}
    for x, y in zip(u, v): r = padd(r, pmul(x, y))
    return r

class Fam:
    def __init__(s, name, perm=None):
        f = FAM[name]; s.name = name; s.walls = f.get('walls', []); s.G = f['G']; s.nv = f['nv']; s.dom = f['dom']; s.sample = f['sample']
        C = f['corners']; n = len(C); s.n = n
        num = [tuple(pev(x, s.sample) for x in c) for c in C]
        def det(u, v, w): return u[0]*(v[1]*w[2]-v[2]*w[1]) - u[1]*(v[0]*w[2]-v[2]*w[0]) + u[2]*(v[0]*w[1]-v[1]*w[0])
        def sb(u, v): return tuple(x - y for x, y in zip(u, v))
        if perm is None:
            quad = next(q for q in itertools.combinations(range(n), 4) if det(sb(num[q[1]], num[q[0]]), sb(num[q[2]], num[q[0]]), sb(num[q[3]], num[q[0]])) != 0)
            perm = list(quad) + [i for i in range(n) if i not in quad]
        s.perm = perm
        s.C = [C[i] for i in perm]; num = [num[i] for i in perm]
        s.d = [[qG(s.G, vsub(s.C[i], s.C[j])) for j in range(n)] for i in range(n)]
        s.ocache = {}; s.ccache = {}; s.lcache = {}; s.lpcache = {}
        # facets at the sample (coordinate geometry of the frame), witnesses = sum of outward normals at each corner
        facets = []
        for i, j, k in itertools.combinations(range(n), 3):
            nm = (lambda u, v: (u[1]*v[2]-u[2]*v[1], u[2]*v[0]-u[0]*v[2], u[0]*v[1]-u[1]*v[0]))(sb(num[j], num[i]), sb(num[k], num[i]))
            if nm == (0, 0, 0): continue
            vals = [sum(x * y for x, y in zip(nm, sb(num[t], num[i]))) for t in range(n)]
            if all(v <= 0 for v in vals) or all(v >= 0 for v in vals):
                S = frozenset(t for t in range(n) if vals[t] == 0)
                if S not in [f[0] for f in facets]:
                    sign = -1 if all(v >= 0 for v in vals) else 1
                    facets.append((S, tuple(pscale(sign, x) for x in cross(vsub(s.C[j], s.C[i]), vsub(s.C[k], s.C[i])))))
        s.facets = facets
        s.w = []
        for i in range(n):
            w = ({}, {}, {})
            for S, nm in facets:
                if i in S: w = tuple(padd(x, y) for x, y in zip(w, nm))
            s.w.append(w)
        s.extp = [[psub(dotp(s.w[i], s.C[i]), dotp(s.w[i], s.C[j])) for j in range(n)] for i in range(n)]
    def o(s, a, b, c, e):
        k = (a, b, c, e)
        if k not in s.ocache:
            u, v, w = vsub(s.C[b], s.C[a]), vsub(s.C[c], s.C[a]), vsub(s.C[e], s.C[a])
            s.ocache[k] = dotp(u, cross(v, w))
        return s.ocache[k]
    def ext(s, box):
        return all(i == j or pos(s.extp[i][j], box) for i in range(s.n) for j in range(s.n))
    def combos(s, pi):
        """candidate combination kills for a full map: (i1, j1, i2, j2, lam) meaning g(i1,j1) + lam g(i2,j2)"""
        k = tuple(pi)
        if k not in s.ccache:
            n = s.n; gs = []
            seen = set()
            for i in range(n):
                for j in range(i + 1, n):
                    g = psub(s.d[pi[i]][pi[j]], s.d[i][j])
                    if g and key(g) not in seen and key(pscale(-1, g)) not in seen:
                        seen.add(key(g)); gs.append((i, j, g))
            out = []
            for (i1, j1, g1), (i2, j2, g2) in itertools.combinations(gs, 2):
                for lam in (Fr(-1), Fr(1)):
                    out.append((i1, j1, i2, j2, lam, padd(g1, pscale(lam, g2))))
            s.ccache[k] = out
        return s.ccache[k]
    def chk(s, box, why=None, used=None):
        n = s.n; d = s.d; R = range(n)
        def ne(i, j, x, y): return nz(psub(d[x][y], d[i][j]), box)
        o0 = s.o(0, 1, 2, 3)
        if not nz(o0, box):
            if why is not None: why.append('o0')
            return False
        def last(pi):
            for (i1, j1, i2, j2, lam, p) in s.combos(pi):
                if nz(p, box):
                    cm = [(const(1), i1, j1), (const(lam), i2, j2)]
                    if used is not None and cm not in used: used.append(cm)
                    return True
            if (pi, box) not in s.lpcache:
                seen = set(); gs = []
                for i in range(s.n):
                    for j in range(i + 1, s.n):
                        g = psub(s.d[pi[i]][pi[j]], s.d[i][j])
                        if g and key(g) not in seen and key(pscale(-1, g)) not in seen:
                            seen.add(key(g)); gs.append((i, j, g))
                s.lpcache[(pi, box)] = lp_combo(gs, box, s.nv) if gs else None
            cm = s.lpcache[(pi, box)]
            if cm is not None:
                if used is not None and cm not in used: used.append(cm)
                return True
            if why is not None: why.append(pi)
            return False
        for a in R:
            for b in R:
                if b == a or ne(0, 1, a, b): continue
                for c in R:
                    if c in (a, b) or ne(0, 2, a, c) or ne(1, 2, b, c): continue
                    for e in R:
                        if e in (a, b, c) or ne(0, 3, a, e) or ne(1, 3, b, e) or ne(2, 3, c, e): continue
                        if nz(padd(s.o(a, b, c, e), o0), box): continue
                        for g in R:
                            if g in (a, b, c, e) or ne(0, 4, a, g) or ne(1, 4, b, g) or ne(2, 4, c, g) or ne(3, 4, e, g): continue
                            if n == 5:
                                if not last((a, b, c, e, g)): return False
                                continue
                            for k in R:
                                if k in (a, b, c, e, g) or ne(0, 5, a, k) or ne(1, 5, b, k) or ne(2, 5, c, k) or ne(3, 5, e, k) or ne(4, 5, g, k): continue
                                if not last((a, b, c, e, g, k)): return False
        return True
    def leaf(s, box):
        k = box
        if k not in s.lcache:
            used = []
            s.lcache[k] = used if (s.ext(box) and s.chk(box, used=used)) else None
        return s.lcache[k] is not None

def split(box, v):
    lo, hi = box[v]
    if hi is None:
        c = Fr(1) if lo == 0 else (2 * lo if lo > 0 else Fr(0))
        c2 = c + (c - lo) / 8
    else:
        c = (lo + hi) / 2
        c2 = c + (hi - lo) / 16
    L = tuple((lo, c2) if i == v else b for i, b in enumerate(box))
    R = tuple((c, hi) if i == v else b for i, b in enumerate(box))
    return c, c2, L, R

def wall_in(F, box):
    for v, c in F.walls:
        lo, hi = box[v]
        if lo < c and (hi is None or c < hi): return v, c
    return None

def build(F, box, depth, maxdepth, stats, fails):
    if F.leaf(box):
        stats['leaves'] += 1
        return ('L', F.lcache[box])
    if depth >= maxdepth:
        fails.append(box); return None
    wl = wall_in(F, box)
    if wl is not None:
        v, c = wl
        subs = [tuple(iv if i == v else b for i, b in enumerate(box)) for iv in ((box[v][0], c), (c, c), (c, box[v][1]))]
        ts = [build(F, sb, depth, maxdepth, stats, fails) for sb in subs]
        if any(t is None for t in ts): return None
        return ('E', v, c) + tuple(ts)
    cand = [v for v in range(3) if box[v][1] is None or box[v][0] != box[v][1]]
    cand = [v for v in cand if v < F.nv]
    best = None
    for off in range(len(cand)):
        v = cand[(depth + off) % len(cand)]
        c, c2, L, R = split(box, v)
        sc = int(F.leaf(L)) + int(F.leaf(R))
        if best is None or sc > best[0]: best = (sc, v)
    v = best[1]
    c, c2, L, R = split(box, v)
    tl = build(F, L, depth + 1, maxdepth, stats, fails)
    tr = build(F, R, depth + 1, maxdepth, stats, fails)
    if tl is None or tr is None: return None
    return ('S', v, c, c2, tl, tr)

def show(box): return ' x '.join('(%s,%s)' % (lo, 'inf' if hi is None else hi) for lo, hi in box)

# ---------------------------------------------------------------- Lean output
def q(x):
    x = Fr(x)
    return str(x.numerator) if x.denominator == 1 else '%d/%d' % (x.numerator, x.denominator)
def dense(p):
    if not p: return '[]'
    dx = max(k[0] for k in p)
    rows = []
    for i in range(dx + 1):
        pi = {k: v for k, v in p.items() if k[0] == i}
        if not pi: rows.append('[]'); continue
        dy = max(k[1] for k in pi)
        cols = []
        for j in range(dy + 1):
            pj = {k: v for k, v in pi.items() if k[1] == j}
            if not pj: cols.append('[]'); continue
            dz = max(k[2] for k in pj)
            cols.append('[' + ', '.join(q(pj.get((i, j, k), 0)) for k in range(dz + 1)) + ']')
        rows.append('[' + ', '.join(cols) + ']')
    return '[' + ', '.join(rows) + ']'
def lean_vec(v): return '![' + ', '.join(dense(x) for x in v) + ']'
def lean_iv(iv):
    lo, hi = iv
    if hi is None: return '.gt %s' % ('(%s)' % q(lo))
    if hi == lo: return '.pt (%s)' % q(lo)
    return '.bnd (%s) (%s)' % (q(lo), q(hi))
def lean_tree(t, ind='  '):
    if t[0] == 'L':
        cms = ['[' + ', '.join('(%s, %d, %d)' % (dense(qp), i, j) for qp, i, j in cm) + ']' for cm in t[1]]
        return ind + '(.leaf [' + ', '.join(cms) + '])'
    if t[0] == 'S':
        _, v, c, c2, L, R = t
        return ind + '(.splitO %d (%s) (%s)\n%s\n%s)' % (v, q(c), q(c2), lean_tree(L, ind + '  '), lean_tree(R, ind + '  '))
    _, v, c, L, M, R = t
    return ind + '(.splitE %d (%s)\n%s\n%s\n%s)' % (v, q(c), lean_tree(L, ind + '  '), lean_tree(M, ind + '  '), lean_tree(R, ind + '  '))
def wrapleaf(s):
    return s if not s.strip().startswith('.leaf') else s.replace('.leaf', '(.leaf', 1) + ')'

DONE = set()
def emit(name, maxdepth, dom, suffix, out):
    F = Fam(name)
    dom = dom or F.dom
    stats = dict(leaves=0); fails = []
    tree = build(F, dom, 0, maxdepth, stats, fails)
    assert tree is not None, (name, [show(b) for b in fails[:5]])
    n = F.n
    print("-- %s%s: %d corners, %d leaves, box %s" % (name, suffix, n, stats["leaves"], show(dom)), file=sys.stderr)
    G = "gE" if F.G == gE else ("gH" if F.G == gH else "gL")
    if name not in DONE:
        DONE.add(name)
        out.append("/-! ## %s -/\n" % name)
        out.append("/-- the corners of %s, polynomials in the parameters -/\ndef cpM%s : Fin %d → PV3 :=\n  ![%s]\n" % (name, name, n, ",\n    ".join(lean_vec(c) for c in F.C)))
        out.append("/-- extremality witnesses of %s: at each corner the sum of the outward normals of its faces -/\ndef wM%s : Fin %d → PV3 :=\n  ![%s]\n" % (name, name, n, ",\n    ".join(lean_vec(w) for w in F.w)))
    nm = name + suffix
    out.append("/-- a box of parameters of %s: %s -/\ndef bxM%s : Fin 3 → Ivl := ![%s]\n" % (name, show(dom), nm, ", ".join(lean_iv(iv) for iv in dom)))
    out.append("/-- the cover of the box of %s (%d searches) -/\ndef trM%s : Tr (Cmb %d) :=\n%s\n" % (nm, stats["leaves"], nm, n, lean_tree(tree)))
    out.append("theorem trM%s_check : chkT%s %s cpM%s wM%s bxM%s trM%s = true := by decide +kernel\n" % (nm, "" if n == 6 else "5", G, name, name, nm, nm))
    return F, tree

if __name__ == '__main__':
    if sys.argv[1] == 'lean':
        out = ["""module

public import GoldbergRevisited.ChiralMulti

@[expose] public section

/-!
# Chirality certificates of the pentahedron families with two or three parameters

Generated by `scripts/gen_chiral_multi.py`: for each family the corners as polynomials in the parameters (in the
frame of the family), the extremality witnesses, the box of parameters, a cover of the box, and the kernel check of
the search on every leaf (`chkT`, `decide +kernel`).
-/

namespace GoldbergRevisited

namespace Multi
"""]
        out.append("/-- the Gram form of the hexagonal frame with heights in units of sqrt2/4 -/\ndef gL : Fin 3 → Fin 3 → ℚ := ![![1, 1 / 2, 0], ![1 / 2, 1, 0], ![0, 0, 1 / 8]]\n")
        for name, depth, dom, suffix in SETTINGS:
            emit(name, depth, dom, suffix, out)
        out.append('end Multi\n\nend GoldbergRevisited')
        print('\n'.join(out))
        sys.exit(0)
    if sys.argv[1] == 'lean2':
        out = ["""module

public import GoldbergRevisited.ChiralMultiCerts

@[expose] public section

/-!
# Chirality certificates, second set: the end `k = h` of 5-XIII-1

Generated by `scripts/gen_chiral_multi.py lean2`, as `ChiralMultiCerts`.
-/

namespace GoldbergRevisited

namespace Multi
"""]
        for name, depth, dom, suffix in SETTINGS2:
            emit(name, depth, dom, suffix, out)
        out.append('end Multi\n\nend GoldbergRevisited')
        print('\n'.join(out))
        sys.exit(0)
    name = sys.argv[1]; maxdepth = int(sys.argv[2])
    F = Fam(name)
    print(name, 'perm', F.perm, 'facets', [sorted(S) for S, _ in F.facets])
    t0 = time.time(); stats = dict(leaves=0); fails = []
    tree = build(F, F.dom, 0, maxdepth, stats, fails)
    print('tree', 'OK' if tree else 'FAIL', 'leaves', stats['leaves'], 'failing boxes', len(fails), 'time %.1f' % (time.time() - t0))
    for b in fails[:40]:
        why = []; e = F.ext(b); F.chk(b, why)
        print('  fail', show(b), 'ext', e, 'why', why)
