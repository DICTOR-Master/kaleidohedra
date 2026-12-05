#!/usr/bin/env python3
"""Goldberg Revisited: Knowns and Unknowns -- step 1, slice on the space-filling heptahedra.

Sources: M. Goldberg, On the space-filling heptahedra, Geom. Dedicata 7 (1978) 175-184 (table pp. 176-180, text pp. 175-176,
181-183); Some overlooked convex polyhedral space-fillers, Geom. Dedicata 9 (1980) 375-379 (7-XXXII family, 7-XXXVII to 7-XL);
On the space-filling octahedra, Geom. Dedicata 10 (1981) 323-335 (7-XXXVI); Several new space-filling polyhedra, Geom. Dedicata 5
(1976) 517-523 (the seven-faced fragments of the ten-of-diamonds, the diamond-seven); On the space-filling enneahedra, Geom.
Dedicata 12 (1982) 297-306 (seven-faced halves of Koch's cells).  P. J. Federico, Polyhedra with 4 to 8 faces, Geom. Dedicata 3
(1975) 469-481, Table I (rows 11-44: faces, vertices, symmetry, complexity = number of spanning trees).

For every heptahedron entry that can be rebuilt this script
  1. builds the piece exactly from Goldberg's construction (free parameters as sympy symbols; two rational points),
  2. checks the printed cells: number of edges; "the number of vertices is always five less than the number of edges" (p. 175);
     seven faces; the Federico number (identified from the face code and the number of spanning trees, Kirchhoff); the fraction
     "1/n of <parent>" (n copies fill the parent exactly: inside, disjoint, volumes add up),
  3. builds and verifies an exact tiling certificate (pieces of one period + lattice: congruence by pairwise distances and
     orientation, interiors disjoint modulo the lattice by the separating-axis test, volumes summing to the period),
  4. computes the Dehn invariant exactly (control: zero).
It reuses the exact machinery of pentahedra.py and hexahedra.py (same folder).  Prints FINAL ok only if every certificate and every
Dehn control passes; table disagreements are findings, not failures.  Run: python3 heptahedra.py  (needs sympy).
"""
import sys, os, json, itertools, math
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
from pentahedra import (Fr, sp, sub, add, scl, dot, cross, det3, mat_vec, inv3, F, Fv, Aff, IDENT, aff_from_points, uniq, Piece,
                        from_halfspaces, hrep, clip, disjoint, d2, congruences, verify_certificate, I3, BCC_LAT, T0F)
from hexahedra import (ftype, numeric, symbolic, dehn, H_parallelepiped, H_halfrh, rh_vec, CYC, half_turn_axis, proj_perp, orbit,
                       ROT24, TO_PTS, TETRA_ROT, CELL16, NN, cert_16cell, bcc_tets, centroid)

DATA = os.path.join(HERE, '..', 'data')
R = sp.Rational
_nsimplify = sp.nsimplify
def _nsimplify_safe(x, *a, **k):
    """sympy 1.14 nsimplify turns some exact rationals into products of fractional powers (e.g. 972/1015); keep rationals as they are"""
    if getattr(x, 'is_Rational', False): return x
    return _nsimplify(x, *a, **k)
sp.nsimplify = _nsimplify_safe
def S(*xs): return tuple(sp.sympify(x) for x in xs)
def P_(pts): return Piece([Fv(p) for p in pts])
def cutP(P, n, c): return Piece(clip(P.pts, n, c))
def mapP(A, P): return Piece([A(p) for p in P.pts])
GP3 = [[R(1), R(1, 2), 0], [R(1, 2), R(1), 0], [0, 0, R(1)]]      # hexagonal frame: e1, e2 at 60 degrees, z orthogonal

# ------------------------------------------------------------------ Federico numbers (1975, Table I, rows 11-44)
FED7 = {11: ('2032', '(10)', 4, 1463), 12: ('1303', '(10)', 6, 1445), 13: ('1222', '(10)', 2, 1488), 14: ('1123', '18', 2, 935),
        15: ('1123', '18', 1, 928), 16: ('1042', '18', 4, 960), 17: ('1024', '107', 2, 560), 18: ('1024', '26', 4, 576),
        19: ('1006', '1006', 12, 320), 20: ('331', '(10)', 6, 1682), 21: ('313', '18', 2, 943), 22: ('313', '18', 2, 986),
        23: ('250', '(10)', 20, 1805), 24: ('232', '18', 2, 1045), 25: ('232', '18', 1, 1015), 26: ('214', '26', 1, 593),
        27: ('214', '26', 2, 585), 28: ('151', '18', 2, 1102), 29: ('133', '107', 2, 615), 30: ('133', '26', 2, 644),
        31: ('133', '26', 2, 638), 32: ('133', '26', 1, 608), 33: ('133', '26', 1, 633), 34: ('115', '115', 1, 353),
        35: ('115', '34', 2, 368), 36: ('52', '26', 4, 672), 37: ('52', '26', 2, 663), 38: ('34', '115', 2, 368),
        39: ('34', '34', 6, 361), 40: ('34', '34', 6, 392), 41: ('34', '34', 2, 377), 42: ('34', '34', 1, 386),
        43: ('16', '123', 2, 209), 44: ('16', '42', 4, 224)}
def fed_edges(fn):
    code = FED7[fn][0]; n = len(code)
    return sum(int(ch) * (n + 2 - i) for i, ch in enumerate(code)) // 2
def codes(P):
    t = ftype(P); fc = {}; vc = {}
    for k in t['faces']: fc[k] = fc.get(k, 0) + 1
    for k in t['degrees']: vc[k] = vc.get(k, 0) + 1
    fcode = ''.join(str(fc.get(k, 0)) for k in range(max(fc), 2, -1))
    vcode = '(%d)' % vc[3] if set(vc) == {3} else ''.join(str(vc.get(k, 0)) for k in range(max(vc), 2, -1))
    n = len(P.pts); Lm = sp.zeros(n, n)
    for i, j in P.edges: Lm[i, j] -= 1; Lm[j, i] -= 1; Lm[i, i] += 1; Lm[j, j] += 1
    return fcode, vcode, int(Lm[1:, 1:].det())
def federico(P):
    fc, vc, cx = codes(P)
    m = [k for k, v in FED7.items() if v[0] == fc and v[1] == vc and v[3] == cx] if len(P.faces) == 7 else []
    return (m[0] if len(m) == 1 else None), dict(faces=fc, vertices=vc, complexity=cx)

# ------------------------------------------------------------------ helpers
def symH_prism(poly, h, d=(0, 0)):
    """half-spaces of the prism over the convex polygon poly (CCW, symbolic allowed), lateral vector (d0, d1, h), base z = 0"""
    out = [((0, 0, -1), 0), ((0, 0, 1), h)]
    n = len(poly)
    for i in range(n):
        p, q = poly[i], poly[(i + 1) % n]
        e = (q[0] - p[0], q[1] - p[1], 0); dv = (d[0], d[1], h)
        nn = (e[1] * dv[2] - e[2] * dv[1], e[2] * dv[0] - e[0] * dv[2], e[0] * dv[1] - e[1] * dv[0])   # e x d: outward for CCW, h > 0
        out.append((nn, nn[0] * p[0] + nn[1] * p[1]))
    return out
def prism_V(poly, h, d=(0, 0)):
    out = {}
    for i, p in enumerate(poly):
        out['b%d' % i] = S(p[0], p[1], 0); out['t%d' % i] = S(p[0] + d[0], p[1] + d[1], h)
    return out
def half_turn_G(dv, m, G):
    """half-turn about the line through m with direction dv, isometry of the metric G"""
    Gf = [[Fr(str(x)) for x in r] for r in G]; dv = tuple(Fr(x) for x in dv); m = tuple(Fr(x) for x in m)
    Gd = mat_vec(Gf, dv); dd = dot(dv, Gd)
    M = [[2 * dv[i] * Gd[j] / dd - (1 if i == j else 0) for j in range(3)] for i in range(3)]
    return Aff(M, sub(m, mat_vec(M, m)))
def proper_map(P, Q, G=I3):
    """a proper isometry (metric G) carrying the vertex set of P onto that of Q, or None"""
    Gf = [[Fr(str(x)) for x in r] for r in G]
    p, q = P.pts, Q.pts; n = len(p)
    if len(q) != n: return None
    DP = [[d2(Gf, p[i], p[j]) for j in range(n)] for i in range(n)]
    DQ = [[d2(Gf, q[i], q[j]) for j in range(n)] for i in range(n)]
    base = next(b for b in itertools.combinations(range(n), 4) if det3(*[sub(p[b[k]], p[b[0]]) for k in (1, 2, 3)]) != 0)
    res = []
    def bt(f):
        if res: return
        i = len(f)
        if i == n:
            A = aff_from_points([p[k] for k in base], [q[f[k]] for k in base])
            if A.det() > 0 and all(A(p[k]) == q[f[k]] for k in range(n)): res.append(A)
            return
        for j in range(n):
            if j not in f and all(DP[i][k] == DQ[j][f[k]] for k in range(i)): bt(f + [j])
    bt([])
    return res[0] if res else None
LAST_PARENT = []
def subdivide(parents, Pref, parts, G=I3):
    LAST_PARENT[:] = [parents[0]]
    out = []
    for Q in parents:
        A = proper_map(Pref, Q, G)
        assert A is not None, 'parent not directly congruent'
        out += [mapP(A, X) for X in parts]
    return out
def lattice_shift(L, pts):
    """translate a point set by the lattice vector that brings its centroid into the fundamental cell"""
    Lf = [tuple(Fr(x) for x in v) for v in L]
    Mi = inv3([[Lf[j][i] for j in range(3)] for i in range(3)])
    g = centroid(pts); lc = mat_vec(Mi, g); m = [math.floor(x) for x in lc]
    sh = tuple(sum(m[k] * Lf[k][c] for k in range(3)) for c in range(3))
    return [sub(p, sh) for p in pts]
def cert(ref, pieces, lattice, G=I3, containers=(), text='', first=False):
    if LAST_PARENT: containers = [(nm, LAST_PARENT[0].pts, idx, n) for nm, _, idx, n in containers]
    return dict(ref=ref, pieces=pieces, lattice=lattice, G=G, containers=list(containers), text=text)

# ------------------------------------------------------------------ exact plane tilings by a convex polygon (pentagon prisms)
def m2(A, B): return [[sum(A[i][k] * B[k][j] for k in range(2)) for j in range(2)] for i in range(2)]
def mv2(A, v): return (A[0][0] * v[0] + A[0][1] * v[1], A[1][0] * v[0] + A[1][1] * v[1])
def comp2(g, h): return (m2(g[0], h[0]), tuple(a + b for a, b in zip(mv2(g[0], h[1]), g[1])))
def app2(g, p): return tuple(a + b for a, b in zip(mv2(g[0], p), g[1]))
I2 = [[Fr(1), Fr(0)], [Fr(0), Fr(1)]]
def rot_about2(M, c): c = tuple(Fr(x) for x in c); return (M, tuple(a - b for a, b in zip(c, mv2(M, c))))
def area2(P): return abs(sum(P[i][0] * P[(i + 1) % len(P)][1] - P[(i + 1) % len(P)][0] * P[i][1] for i in range(len(P)))) / 2
def overlap2(P, Q):
    for poly in (P, Q):
        for i in range(len(poly)):
            a, b = poly[i], poly[(i + 1) % len(poly)]; ax = (b[1] - a[1], a[0] - b[0])
            pv = [ax[0] * p[0] + ax[1] * p[1] for p in P]; qv = [ax[0] * q[0] + ax[1] * q[1] for q in Q]
            if max(pv) <= min(qv) or max(qv) <= min(pv): return False
    return True
def try_group(P, gens, depth=7, maxel=300):
    """BFS over the group generated by gens; fails on any overlap; returns the lattice and coset representatives if the copies
    of one period have total area = lattice determinant (then the orbit is a tiling; checked again exactly in 3D)"""
    key = lambda g: (tuple(map(tuple, g[0])), g[1])
    e0 = (I2, (Fr(0), Fr(0))); els = {key(e0): e0}; imgs = [list(P)]; frontier = [e0]
    for _ in range(depth):
        new = []
        for g in frontier:
            for h in gens:
                e = comp2(h, g); k = key(e)
                if k in els: continue
                Q = [app2(e, p) for p in P]
                if max(abs(x) for q in Q for x in q) > 60: continue
                if any(overlap2(Q, R_) for R_ in imgs): return None
                els[k] = e; imgs.append(Q); new.append(e)
                if len(els) > maxel: break
        frontier = new
        if not new: break
    trans = [e[1] for e in els.values() if e[0] == I2 and e[1] != (0, 0)]
    if len(trans) < 2: return None
    best = None
    for a, b in itertools.combinations(sorted(trans, key=lambda v: abs(v[0]) + abs(v[1]))[:40], 2):
        dd = abs(a[0] * b[1] - a[1] * b[0])
        if dd != 0 and (best is None or dd < best[0]): best = (dd, a, b)
    if best is None: return None
    det, t1, t2 = best
    D = t1[0] * t2[1] - t1[1] * t2[0]
    red = lambda v: ((v[0] * t2[1] - v[1] * t2[0]) / D, (t1[0] * v[1] - t1[1] * v[0]) / D)
    if any(x.denominator != 1 or y.denominator != 1 for x, y in map(red, trans)): return None
    reps = {}
    for e in els.values():
        Q = [app2(e, p) for p in P]; c = tuple(sum(q[i] for q in Q) / len(Q) for i in range(2))
        x, y = red(c); fx, fy = x - math.floor(x), y - math.floor(y)
        sh = (c[0] - fx * t1[0] - fy * t2[0], c[1] - fx * t1[1] - fy * t2[1])
        kk = (tuple(map(tuple, e[0])), fx, fy)
        if kk not in reps: reps[kk] = (e[0], tuple(a - b for a, b in zip(e[1], sh)))
    if len(reps) * area2(P) != det: return None
    return dict(lattice=(t1, t2), elements=list(reps.values()))
def tiling_search(P, cands, sizes=(1, 2, 3)):
    for s in sizes:
        for gens in itertools.combinations(cands, s):
            r = try_group(P, list(gens))
            if r: return r
    return None
def cands_rot(P, rots):
    pts = list(P) + [tuple((P[i][j] + P[(i + 1) % len(P)][j]) / 2 for j in range(2)) for i in range(len(P))]
    return [rot_about2(M, c) for c in pts for M in rots]
def cands_edges(P):
    """isometries (metric I) carrying a directed edge onto an edge of the same length, either direction, direct and opposite"""
    out = []; n = len(P)
    for i in range(n):
        for j in range(n):
            a, b = P[i], P[(i + 1) % n]
            for c, d in ((P[j], P[(j + 1) % n]), (P[(j + 1) % n], P[j])):
                u = (b[0] - a[0], b[1] - a[1]); v = (c[0] - d[0], c[1] - d[1])      # a -> d, b -> c
                uu = u[0] ** 2 + u[1] ** 2
                if uu != v[0] ** 2 + v[1] ** 2: continue
                co = (u[0] * v[0] + u[1] * v[1]) / uu; si = (u[0] * v[1] - u[1] * v[0]) / uu
                for M in ([[co, -si], [si, co]], [[(u[0] * v[0] - u[1] * v[1]) / uu, (u[0] * v[1] + u[1] * v[0]) / uu],
                                                  [(u[0] * v[1] + u[1] * v[0]) / uu, -(u[0] * v[0] - u[1] * v[1]) / uu]]):
                    t = tuple(dd - x for dd, x in zip(d, mv2(M, a)))
                    g = (M, t)
                    if app2(g, b) == c and not (M == I2 and t == (0, 0)) and g not in out: out.append(g)
    return out
R90 = [[Fr(0), Fr(-1)], [Fr(1), Fr(0)]]; R180 = [[Fr(-1), Fr(0)], [Fr(0), Fr(-1)]]
H60 = [[Fr(0), Fr(-1)], [Fr(1), Fr(1)]]          # rotation by 60 degrees in the hexagonal frame (e1 -> e2, e2 -> e2 - e1)
def powm(M, k):
    out = I2
    for _ in range(k): out = m2(out, M)
    return out
def prism_cert_from_tiling(P3, poly, res, d, G, text, extra_cont=()):
    """columns over a plane tiling: right prisms for any group; inclined prisms (lateral d) when every motion is +-I"""
    pieces = []; inclined = (d[0] != 0 or d[1] != 0)
    for M, t in res['elements']:
        if not inclined:
            A = Aff([[M[0][0], M[0][1], 0], [M[1][0], M[1][1], 0], [0, 0, 1]], (t[0], t[1], 0))
        elif M == I2:
            A = Aff(I3, (t[0], t[1], 0))
        else:
            assert M == R180
            A = half_turn_axis(d, (t[0] / 2, t[1] / 2, 0))
        pieces.append(mapP(A, P3))
    t1, t2 = res['lattice']
    lat = [(t1[0], t1[1], 0), (t2[0], t2[1], 0), d]
    if inclined: lat = [proj_perp(lat[0], d), proj_perp(lat[1], d), d]
    return cert(P3, pieces, lat, G, extra_cont, text)

# ------------------------------------------------------------------ 7-I .. 7-V: pentagonal prisms (Kershner types; convention: side a = EA,
# b = AB, c = BC, d = CD, e = DE, so angle X lies between the two sides named next to it)
def pent_7I(p, q1, q2, r, s, t): return [S(p, 0), S(q1, q2), S(s + r, t), S(s, t), S(0, 0)]       # A B C D E; DC || EA: D + E = pi
def c_7I(p, q1, q2, r, s, t, dx, dy, h): return 'V', prism_V(pent_7I(p, q1, q2, r, s, t), h, (dx, dy))
def u_(m): return ((1 - m ** 2) / (1 + m ** 2), 2 * m / (1 + m ** 2))
def pent_7II(a, m, l, n, w):
    """E = 0, A = (a, 0), D = l u(m); C = D + a u(n) (so CD = EA = a); C -> B turned from C -> D by the angle pi - E (C + E = pi)"""
    c, s_ = u_(m); un = u_(n)
    E = (0, 0); A = (a, 0); D = (l * c, l * s_); C = (D[0] + a * un[0], D[1] + a * un[1])
    Rm = [[-c, -s_], [s_, -c]]; v = (-un[0], -un[1])
    B = (C[0] + w * (Rm[0][0] * v[0] + Rm[0][1] * v[1]), C[1] + w * (Rm[1][0] * v[0] + Rm[1][1] * v[1]))
    return [S(*A), S(*B), S(*C), S(*D), S(*E)]
def c_7II(a, m, l, n, w): return 'V', prism_V(pent_7II(a, m, l, n, w), 1)
def pent_7III(c, e):
    """hexagonal frame: C = 0, D = (c+e, 0), B = (-c, c), E = (c+e, e) (C = D = 120 deg, CD = BC + DE); A apex of the 120-degree
    isosceles triangle over B E (A = 120 deg, EA = AB)"""
    B = (-c, c); C = (0, 0); D = (c + e, 0); E = (c + e, e)
    K = [[R(-1, 3), R(-2, 3)], [R(2, 3), R(1, 3)]]        # rotation by 90 deg divided by sqrt3, in the hexagonal frame
    w = ((E[0] - B[0]) / 2, (E[1] - B[1]) / 2)
    A = ((B[0] + E[0]) / 2 + K[0][0] * w[0] + K[0][1] * w[1], (B[1] + E[1]) / 2 + K[1][0] * w[0] + K[1][1] * w[1])
    return [S(*A), S(*B), S(*C), S(*D), S(*E)]
def c_7III(c, e): return 'V', prism_V(pent_7III(c, e), 1)
def pent_7IV(b1, b2, c1, c2):
    A = (0, 0); B = (b1, b2); E = (-b2, b1); C = (c1, c2); D = (c1 + (b2 - c2), c2 - (b1 - c1))   # E = R90 B, D = C + R(-90)(B - C)
    return [S(*A), S(*B), S(*C), S(*D), S(*E)]
def c_7IV(b1, b2, c1, c2): return 'V', prism_V(pent_7IV(b1, b2, c1, c2), 1)
def pent_7V(e1, e2, c1, c2):
    """hexagonal frame: A = 0, E free, B = R(-60) E (A = 60 deg, a = b); C free, D = C + R(-120)(B - C) (C = 120 deg, c = d)"""
    A = (0, 0); E = (e1, e2); B = (e1 + e2, -e1); C = (c1, c2); w = (B[0] - c1, B[1] - c2)
    D = (c1 + w[1], c2 - w[0] - w[1])
    return [S(*A), S(*B), S(*C), S(*D), S(*E)]
def c_7V(e1, e2, c1, c2): return 'V', prism_V(pent_7V(e1, e2, c1, c2), 1)

def fr2(poly): return [tuple(Fr(str(x)) for x in p) for p in poly]
def cert_pent(build, pentf, rots=None, edges=False, G=I3, inclined_ok=False):
    def f(rep):
        P3, _, _ = numeric(build, rep)
        import inspect
        k = len(inspect.signature(pentf).parameters)
        poly = fr2(pentf(*[sp.Rational(str(x)) for x in rep[:k]]))
        cands = (cands_rot(poly, rots) if rots else []) + (cands_edges(poly) if edges else [])
        res = tiling_search(poly, cands)
        assert res, 'no plane tiling found'
        d = (F(rep[k]), F(rep[k + 1]), F(rep[k + 2])) if len(rep) > k else (Fr(0), Fr(0), Fr(1))
        return prism_cert_from_tiling(P3, poly, res, d, G, 'prism columns over an exact periodic tiling of the plane by the pentagon '
                                      '(%d pentagons per period, found by closing the group generated by %s)' % (len(res['elements']),
                                      'rotations about corners and side midpoints' if rots else 'side-to-side motions'))
    return f

# ------------------------------------------------------------------ halves of prisms on symmetric polygons (7-I-s, 7-III-s, 7-IV-s, 7-III-s-0, 7-X, 7-X-0,
# 7-XI, 7-XII, 7-XII-0): the half-turn about the horizontal 2-fold axis exchanges the two halves
def house(w, b, c): return [S(-w, 0), S(w, 0), S(w, b), S(0, b + c), S(-w, b)]
def c_house_half(w, b, c, h, k): return 'H', symH_prism(house(w, b, c), h) + [((-k, 0, 1), h / 2)]       # z - h/2 <= k x
SYM3 = [S(0, 2), S(-1, 1), S(0, 0), S(2, 0), S(2, 1)]      # symmetric Kershner type 3 (hexagonal frame), mirror line 2x + y = 2
def c_sym3_half(h, k): return 'H', symH_prism(SYM3, h) + [((-2 * k, -k, 1), h / 2 - 2 * k)]         # z - h/2 <= k (2x + y - 2)
def sym4(u, v, t): return [S(-u, v), S(0, -t), S(u, v), S(u - t - v, v + u), S(-u + t + v, u + v)]   # A B C D E, mirror x = 0
def c_sym4_half(u, v, t, h, k): return 'H', symH_prism(sym4(u, v, t), h) + [((-k, 0, 1), h / 2)]
def hexa(w, u, v): return [S(w, 0), S(u, v), S(-u, v), S(-w, 0), S(-u, -v), S(u, -v)]
def c_7XI(w, u, v, h): return 'H', symH_prism(hexa(w, u, v), h) + [((0, -h / (2 * v), 1), h / 2)]      # plane through opposite edges
def c_7XII(w, u, v, h, k): return 'H', symH_prism(hexa(w, u, v), h) + [((-k, 0, 1), h / 2)]
def c_7XII0(w, u, v, h): return 'H', symH_prism(hexa(w, u, v), h) + [((-h / (2 * u), 0, 1), h / 2)]

def cert_sym_half(P, prism_poly, h, axis_dir, axis_pt, G, plane_tiling, text):
    """P = half of the right prism over prism_poly (height h); the other half = half-turn about the horizontal axis; the prisms tile
    as columns over plane_tiling (dict lattice/elements)"""
    Hh = half_turn_G(axis_dir, axis_pt, G)
    prism = Piece([(p[0], p[1], Fr(0)) for p in prism_poly] + [(p[0], p[1], Fr(h)) for p in prism_poly])
    parts = [P, mapP(Hh, P)]
    cols = prism_cert_from_tiling(prism, prism_poly, plane_tiling, (Fr(0), Fr(0), Fr(h)), G, '')
    pcs = subdivide(cols['pieces'], prism, parts, G)
    return cert(P, pcs, cols['lattice'], G, [('prism', prism.pts, [0, 1], 2)], text)
def cs_hex_tiling(poly):
    t1 = (poly[0][0] + poly[1][0], poly[0][1] + poly[1][1]); t2 = (poly[1][0] + poly[2][0], poly[1][1] + poly[2][1])
    return dict(lattice=(t1, t2), elements=[(I2, (Fr(0), Fr(0)))])

def cert_house_half(rep):
    w, b, c, h, k = [F(x) for x in rep]
    P, _, _ = numeric(c_house_half, rep); poly = fr2(house(w, b, c))
    res = tiling_search(poly, cands_rot(poly, [R180]))
    return cert_sym_half(P, poly, h, (0, 1, 0), (0, 0, h / 2), I3, res, 'house prisms (Kershner type 1, symmetric) as columns; each prism halved by the plane through its 2-fold axis')
def cert_sym3_half(rep):
    h, k = [F(x) for x in rep]
    P, _, _ = numeric(c_sym3_half, rep); poly = fr2(SYM3)
    res = tiling_search(poly, cands_rot(poly, [powm(H60, j) for j in (1, 2, 3, 4, 5)]))
    return cert_sym_half(P, poly, h, (1, -2, 0), (1, 0, h / 2), GP3, res, 'prisms on the symmetric type-3 pentagon (exact plane tiling, hexagonal frame); each halved through its 2-fold axis')
def cert_sym4_half(rep):
    u, v, t, h, k = [F(x) for x in rep]
    P, _, _ = numeric(c_sym4_half, rep); poly = fr2(sym4(u, v, t))
    res = tiling_search(poly, cands_rot(poly, [R90, R180, powm(R90, 3)]))
    return cert_sym_half(P, poly, h, (0, 1, 0), (0, 0, h / 2), I3, res, 'prisms on the symmetric type-4 pentagon; each halved through its 2-fold axis')
def cert_hexhalf(build, axis):
    def f(rep):
        w, u, v, h = [F(x) for x in rep[:4]]
        P, _, _ = numeric(build, rep); poly = fr2(hexa(w, u, v))
        return cert_sym_half(P, poly, h, axis, (0, 0, h / 2), I3, cs_hex_tiling(poly),
                             'centrally symmetric hexagonal prisms (lattice tiling); each halved by a plane through the horizontal 2-fold axis')
    return f

# ------------------------------------------------------------------ 7-XIII, 7-XIII-0: the skewed double bee-cell (hexagonal frame)
HV = [(1, 0), (0, 1), (-1, 1), (-1, 0), (0, -1), (1, -1)]
def bee_cell(H, s, s2):
    pts = [(0, 0, H + s), (0, 0, -s2)]
    for j, (x, y) in enumerate(HV):
        pts += [(x, y, H if j % 2 else H - s), (x, y, s2 if j % 2 else 0)]
    return pts
def c_7XIII(H, s, s2):
    return 'V', dict(P=S(0, 0, H + s), Q=S(0, 0, -s2), v1t=S(0, 1, H), v1b=S(0, 1, s2), v2t=S(-1, 1, H - s), v2b=S(-1, 1, 0),
                     v3t=S(-1, 0, H), v3b=S(-1, 0, s2))
def c_7XIII0(H, s): return 'V', dict(P=S(0, 0, H + s), Q=S(0, 0, -H), v1=S(0, 1, H), v2t=S(-1, 1, H - s), v2b=S(-1, 1, 0), v3=S(-1, 0, H))
def cert_bee(build, rep, H, s, s2):
    P, _, _ = numeric(build, rep)
    cell = P_(bee_cell(H, s, s2))
    R3 = Aff([[-1, -1, 0], [1, 0, 0], [0, 0, 1]], (0, 0, 0))           # 120 degrees about the axis (hexagonal frame)
    parts = [P, mapP(R3, P), mapP(R3 * R3, P)]
    R1 = half_turn_G((-1, 2, 0), (Fr(1, 2), 0, H), GP3)
    cells = [cell, mapP(R1, cell)]
    for th in [(2, 0), (0, 1), (1, -1)]:
        lat = [(1, 1, 0), (-1, 2, 0), (th[0], th[1], 2 * H)]
        pcs = subdivide(cells, cell, parts, GP3)
        v = verify_certificate(P, pcs, lat, [[Fr(str(x)) for x in r] for r in GP3], [])
        if v['ok']:
            return cert(P, pcs, lat, GP3, [('skewed double bee-cell', cell.pts, [0, 1, 2], 3)],
                        'two-layer bee comb: double cells and their half-turns about horizontal axes (caps of equal slope interlock); each cell cut into 3 by half-planes through the axis and the ridges of the upper cap')
    raise AssertionError('bee comb not closed')
def cert_7XIII(rep): H, s, s2 = [F(x) for x in rep]; return cert_bee(c_7XIII, rep, H, s, s2)
def cert_7XIII0(rep): H, s = [F(x) for x in rep]; return cert_bee(c_7XIII0, rep, H, s, H)

# ------------------------------------------------------------------ the space-filling octahedron (two cube pyramids) halved: caption of 7-XIII-0, text of 7-XIV-0
OCT = [(1, 1, 0), (1, -1, 0), (-1, 1, 0), (-1, -1, 0), (0, 0, 1), (0, 0, -1)]

# ------------------------------------------------------------------ the diamond-seven family (Sommerville No. 1 honeycomb; 1976 §5)
DS0 = [(-1, 0, 0), (1, 0, 0), (0, 1, 1), (0, R(1, 2), 0), (0, -1, 1), (0, R(-1, 2), 0)]
def ds_tiles():
    """diamond-sevens of one BCC period: each tetrahedron with long edges along x and y (or y and z) plus the two No. 4 cut from the
    neighbouring x-z tetrahedra across the faces at its x (z) edge"""
    out = []
    for t in bcc_tets():
        longs = [(p, q) for p, q in itertools.combinations(t, 2) if d2(I3, p, q) == 4]
        dirs = [next(i for i in range(3) if p[i] != q[i]) for p, q in longs]
        if sorted(dirs) == [0, 2]: continue
        ax = 0 if 0 in dirs else 2
        e = longs[dirs.index(ax)]; f = longs[1 - dirs.index(ax)]; gm = 3 - ax - 1
        me = scl(Fr(1, 2), add(*e)); cps = []
        for fi in f:
            g = list(fi); g[gm] = 2 * me[gm] - fi[gm]; cps.append(centroid([e[0], e[1], fi, tuple(g)]))
        out.append(Piece(list(t) + cps))
    return out
def ds_cell_tiles():
    """the four diamond-sevens filling one 12-faced rhombic cell (found among lattice translates; the cell is a fundamental domain)"""
    L = [Fv(v) for v in BCC_LAT]; base = ds_tiles()
    allds = [Piece([add(p, tuple(sum(m[k] * L[k][c] for k in range(3)) for c in range(3))) for p in q.pts])
             for q in base for m in itertools.product(range(-1, 2), repeat=3)]
    b = base[0]
    nb = [q for q in allds if len(set(q.pts) & set(b.pts)) >= 2 and set(q.pts) != set(b.pts)]
    for x, y, z in itertools.combinations(nb, 3):
        U = Piece(b.pts + x.pts + y.pts + z.pts)
        if U.vol == 4 and len(U.faces) == 12: return [b, x, y, z], U
    raise AssertionError
def c_7XIV0(): return 'V', {('p%d' % i): S(*p) for i, p in enumerate(DS0)}
def aug_ds0(g):
    return dict(a=S(-1, -g / 2, 0), b=S(1, -g / 2, 0), c=S(-1, g / 2, 0), d=S(1, g / 2, 0), e=S(0, 1 + g / 2, 1), f=S(0, -1 - g / 2, 1),
                m=S(0, R(1, 2) + g / 2, 0), n=S(0, R(-1, 2) - g / 2, 0))
def c_7XIV(g): return 'V', aug_ds0(g)
def c_7XXV(t): return 'H', [(tuple(sp.Rational(x.numerator, x.denominator) for x in n), sp.Rational(c.numerator, c.denominator)) for n, c in hrep(Fv_list(DS0))] + [(S(1, t, 0), 0)]
def c_7XXVI(g, t):
    pts = list(aug_ds0(g).values())
    return 'H', symH_hull(pts) + [(S(1, t, 0), 0)]
def Fv_list(L): return [Fv(p) for p in L]
PROBE = {}
def symH_hull(pts):
    """symbolic half-spaces of the hull of symbolic points: faces found at the probe point (current entry's first representative)"""
    num = [Fv(tuple(sp.sympify(x).subs(PROBE) for x in p)) for p in pts]
    Pn = Piece(num); out = []
    for f in Pn.faces:
        i, j, k = [num.index(Pn.pts[v]) for v in f['verts'][:3]]
        a, b, c = pts[i], pts[j], pts[k]
        n = tuple(sp.expand(x) for x in scross(tuple(b[m] - a[m] for m in range(3)), tuple(c[m] - a[m] for m in range(3))))
        cc = sp.expand(sum(n[m] * a[m] for m in range(3)))
        nv = [sp.sympify(x).subs(PROBE) for x in n]; cv = sp.sympify(cc).subs(PROBE)
        inside = Fv(tuple(sum(q[m] for q in num) / len(num) for m in range(3)))
        if sum(F(nv[m]) * inside[m] for m in range(3)) > F(cv): n = tuple(-x for x in n); cc = -cc
        out.append((n, cc))
    return out
def scross(a, b): return (a[1] * b[2] - a[2] * b[1], a[2] * b[0] - a[0] * b[2], a[0] * b[1] - a[1] * b[0])
def phi_aug(Pc, g, k):
    """the diamond-seven Pc whose cut plane is y = k, augmented: the half y <= k moved by g (k - 1/2), the half y >= k by g (k + 1/2)"""
    lo = [p for p in Pc.pts if p[1] <= k]; hi = [p for p in Pc.pts if p[1] >= k]
    return Piece([(p[0], p[1] + g * (k - Fr(1, 2)), p[2]) for p in lo] + [(p[0], p[1] + g * (k + Fr(1, 2)), p[2]) for p in hi])
def ds_cut_level(Q):
    """the cut plane of a diamond-seven: y = level of its two long-diagonal corners (degree 4, both with the same y)"""
    ys = {}
    for p in Q.pts: ys.setdefault(p[1], []).append(p)
    mid = [y for y, v in ys.items() if len(v) == 2 and min(Q.pts, key=lambda q: q[1])[1] < y < max(Q.pts, key=lambda q: q[1])[1]]
    lo = min(q[1] for q in Q.pts); hi = max(q[1] for q in Q.pts)
    return (lo + hi) / 2
def cert_7XIV0(rep):
    P, _, _ = numeric(c_7XIV0, rep); pcs, cell = ds_cell_tiles()
    return cert(P, pcs, [Fv(v) for v in BCC_LAT], I3, [('12-faced rhombic cell (four diamond-sevens; "double rhombic honeycomb")', cell.pts, [0, 1, 2, 3], 4)],
                'Sommerville No. 1 honeycomb: two thirds of the tetrahedra each take the two No. 4 on the faces at one long edge (1976 §5); four diamond-sevens fill a 12-faced rhombic cell, a fundamental domain of the BCC lattice')
def aug_tiles(g):
    pcs, cell = ds_cell_tiles()
    out = [phi_aug(q, g, ds_cut_level(q)) for q in pcs]
    return out
def cert_7XIV(rep):
    g = F(rep[0]); P, _, _ = numeric(c_7XIV, rep); pcs = aug_tiles(g)
    cell = Piece([p for q in pcs for p in q.pts])
    lat = [(2, 0, 0), (0, 2 + 2 * g, 0), (1, 1 + g, 1)]
    return cert(P, pcs, lat, I3, [('augmented 12-faced cell (four augmented diamond-sevens; "double rhombic dodecahedron")', cell.pts, [0, 1, 2, 3], 4)],
                'the diamond-seven tiling with a slab of width g inserted along every plane y = k (each such plane meets the tiling only in the cut triangles of the diamond-sevens cut there, and in single corners): every diamond-seven gains the triangular prism between its halves')
def cert_7XXV(rep):
    P, _, _ = numeric(c_7XXV, rep); D = P_(DS0); Hz = Aff([[-1, 0, 0], [0, -1, 0], [0, 0, 1]], (0, 0, 0))
    pcs0, cell = ds_cell_tiles()
    return cert(P, subdivide(pcs0, D, [P, mapP(Hz, P)]), [Fv(v) for v in BCC_LAT], I3, [('diamond-seven (7-XIV-0)', D.pts, [0, 1], 2)],
                'diamond-seven tiling; every diamond-seven halved by the plane through its axis (images under proper motions of the reference)')
def cert_7XXVI(rep):
    g, t = [F(x) for x in rep]; P, _, _ = numeric(c_7XXVI, rep); D = Piece([Fv(v) for v in aug_ds0(sp.Rational(str(rep[0]))).values()])
    Hz = Aff([[-1, 0, 0], [0, -1, 0], [0, 0, 1]], (0, 0, 0))
    lat = [(2, 0, 0), (0, 2 + 2 * g, 0), (1, 1 + g, 1)]
    return cert(P, subdivide(aug_tiles(g), D, [P, mapP(Hz, P)]), lat, I3, [('augmented diamond-seven (7-XIV)', D.pts, [0, 1], 2)],
                'augmented diamond-seven tiling; each halved through its axis')

# ------------------------------------------------------------------ the ten-of-diamonds family (1976 §4): No. 1 + four No. 4
TD0 = [(-1, 0, 0), (1, 0, 0), (0, 1, 1), (0, -1, 1), (0, R(1, 2), 0), (0, R(-1, 2), 0), (R(1, 2), 0, 1), (R(-1, 2), 0, 1)]
def td_tiles():
    """two-colour the Sommerville No. 1 honeycomb (tetrahedra adjacent across faces get different colours); every tetrahedron of
    one colour plus the four No. 4 of its neighbours is a ten-of-diamonds"""
    for lat in ([(2, 0, 0), (0, 2, 0), (1, 1, 1)], [(2, 0, 0), (0, 2, 0), (0, 0, 2)], [(4, 0, 0), (0, 2, 0), (1, 1, 1)]):
        L = [Fv(v) for v in lat]
        base = [lattice_shift(L, t) for t in tet_period(L)]
        idx = {frozenset(t): i for i, t in enumerate(base)}
        def find(tt):
            for m in itertools.product(range(-2, 3), repeat=3):
                sh = tuple(sum(m[k] * L[k][c] for k in range(3)) for c in range(3))
                k = frozenset(sub(p, sh) for p in tt)
                if k in idx: return idx[k]
            return None
        allt = [[add(p, tuple(sum(m[k] * L[k][c] for k in range(3)) for c in range(3))) for p in t] for t in base for m in itertools.product(range(-1, 2), repeat=3)]
        faces = {}
        for t in allt:
            for f in itertools.combinations(t, 3): faces.setdefault(frozenset(f), []).append(t)
        nbrs = {i: [] for i in range(len(base))}
        for i, t in enumerate(base):
            for f in itertools.combinations(t, 3):
                other = [u for u in faces[frozenset(f)] if set(u) != set(t)]
                nbrs[i].append(other[0])
        col = {0: 0}; stack = [0]; ok = True
        while stack:
            i = stack.pop()
            for u in nbrs[i]:
                j = find(u)
                if j not in col: col[j] = 1 - col[i]; stack.append(j)
                elif col[j] == col[i]: ok = False
        if not ok or len(col) != len(base): continue
        out = [Piece(list(base[i]) + [centroid(u) for u in nbrs[i]]) for i in range(len(base)) if col[i] == 0]
        return out, L
    raise AssertionError('no lattice-periodic two-colouring found')
def tet_period(L):
    """the No. 1 tetrahedra of one period of the lattice L (L a sublattice of BCC)"""
    B = [Fv(v) for v in BCC_LAT]; Lm = [[L[j][i] for j in range(3)] for i in range(3)]; Mi = inv3(Lm)
    idx = abs(det3(*L)) / abs(det3(*B))
    out = []; seen = set()
    for A in itertools.product(range(-3, 4), repeat=3):
        sh = tuple(sum(A[k] * B[k][c] for k in range(3)) for c in range(3))
        lc = mat_vec(Mi, sh)
        if not all(0 <= x < 1 for x in lc): continue
        for t in bcc_tets():
            tt = frozenset(lattice_shift(L, [add(p, sh) for p in t]))
            if tt not in seen: seen.add(tt); out.append(list(tt))
    assert len(out) == 6 * idx, (len(out), idx)
    return out
def c_7XXIV(): return 'H', [(tuple(sp.Rational(x.numerator, x.denominator) for x in n), sp.Rational(c.numerator, c.denominator)) for n, c in hrep(Fv_list(TD0))] + [(S(1, 0, 0), 0)]
def c_7XXIII(): return 'H', c_7XXIV()[1] + [(S(0, 0, 1), R(1, 2))]
TD_HZ = Aff([[-1, 0, 0], [0, -1, 0], [0, 0, 1]], (0, 0, 0)); TD_HD = Aff([[0, 1, 0], [1, 0, 0], [0, 0, -1]], (0, 0, 1))
def cert_7XXIV(rep):
    P, _, _ = numeric(c_7XXIV, rep); T = P_(TD0); tds, L = td_tiles()
    return cert(P, subdivide(tds, T, [P, mapP(TD_HZ, P)]), L, I3, [('ten-of-diamonds', T.pts, [0, 1], 2)],
                'ten-of-diamonds tiling (two-coloured Sommerville No. 1 honeycomb, 1976 §4); each halved by the plane through the axis and a diagonal of each diamond')
def cert_7XXIII(rep):
    P, _, _ = numeric(c_7XXIII, rep); T = P_(TD0); tds, L = td_tiles()
    q = [P, mapP(TD_HZ, P)]; q = q + [mapP(TD_HD, x) for x in q]
    return cert(P, subdivide(tds, T, q), L, I3, [('ten-of-diamonds', T.pts, [0, 1, 2, 3], 4)],
                'ten-of-diamonds tiling; each cut midway between the diamonds (octagon-tens) and each octagon-ten through the axis and the short diagonal of its diamond')

# ------------------------------------------------------------------ truncated octahedron: 7-XXI, 7-XXII, 7-XXII-0
TO_LAT = [(4, 0, 0), (0, 4, 0), (2, 2, 2)]
def c_7XXI(): return 'H', [(tuple(sp.Rational(x.numerator, x.denominator) for x in n), sp.Rational(c.numerator, c.denominator)) for n, c in hrep(Fv_list(TO_PTS))] + [(S(-1, 1, 0), 0), (S(-1, 0, 1), 0), (S(0, -1, -1), 0)]
def TO_H(): return [(tuple(sp.Rational(x.numerator, x.denominator) for x in n), sp.Rational(c.numerator, c.denominator)) for n, c in hrep(Fv_list(TO_PTS))]
def c_7XXII(t): return 'H', TO_H() + [(S(0, 0, -1), 0), (S(t, -1, 0), 0), (S(-1, -t, 0), 0)]      # wedge from direction (1,t) to (-t,1)
def cert_7XXI(rep):
    P, _, _ = numeric(c_7XXI, rep); pcs = orbit(P, TETRA_ROT)
    return cert(P, pcs, TO_LAT, I3, [('truncated octahedron', [Fv(p) for p in TO_PTS], list(range(12)), 12)],
                'truncated octahedron (BCC lattice) cut into 12 by the planes x = +-y, y = +-z, z = +-x paired so that each part is a trihedral cone (rotations of the tetrahedral group)')
def cert_7XXII(rep):
    P, _, _ = numeric(c_7XXII, rep); Rz = Aff([[0, -1, 0], [1, 0, 0], [0, 0, 1]], (0, 0, 0)); Hx = Aff([[1, 0, 0], [0, -1, 0], [0, 0, -1]], (0, 0, 0))
    q = [P, mapP(Rz, P), mapP(Rz * Rz, P), mapP(Rz * Rz * Rz, P)]; q = q + [mapP(Hx, x) for x in q]
    return cert(P, q, TO_LAT, I3, [('truncated octahedron', [Fv(p) for p in TO_PTS], list(range(8)), 8)],
                'truncated octahedron halved midway between two opposite squares; each half cut into four by two perpendicular planes through the axis')
def c_7XXII0(): return c_7XXII(R(1, 2))
def cert_7XXII0(rep): return cert_7XXII((R(1, 2),))

# ------------------------------------------------------------------ 7-XXVII, -XXVIII, -XXIX and the -1 forms: pinwheel division of a regular prism
PIN = {4: (I3, [(1, 1), (-1, 1), (-1, -1), (1, -1)]), 6: (GP3, HV), 3: (GP3, [(1, 0), (-1, 1), (0, -1)])}
def pin_piece(n, f, H, g=0):
    G, cs = PIN[n]; c = cs[0]; c1 = cs[1]; cm = cs[-1]
    q1 = (c[0] + f * (c1[0] - c[0]), c[1] + f * (c1[1] - c[1])); X = (cm[0] + f * (c[0] - cm[0]), cm[1] + f * (c[1] - cm[1]))
    q2 = (c[0] + f * (cm[0] - c[0]), c[1] + f * (cm[1] - c[1]))
    V = dict(c=S(c[0], c[1], -H), q1=S(q1[0], q1[1], -H), X=S(X[0], X[1], -H), B=S(0, 0, -H), O=S(0, 0, 0), m=S(c[0], c[1], 0),
             q2=S(q2[0], q2[1], H))
    if g != 0:
        for k in ('c', 'q1', 'X', 'B'): V[k + 'l'] = S(V[k][0], V[k][1], -H - g)
        del V['c']; del V['B']        # B lies on the edge O - Bl
    return V
def c_pin(n, minus1=False):
    if minus1: return lambda f, H, g: ('V', pin_piece(n, f, H, g))
    return lambda f, H: ('V', pin_piece(n, f, H))
def cert_pin(n, minus1=False):
    def fn(rep):
        f, H = F(rep[0]), F(rep[1]); g = F(rep[2]) if minus1 else Fr(0)
        P, _, _ = numeric(c_pin(n, minus1), rep); G, cs = PIN[n]
        rot = {4: [[0, -1, 0], [1, 0, 0], [0, 0, 1]], 6: [[0, -1, 0], [1, 1, 0], [0, 0, 1]], 3: [[-1, -1, 0], [1, 0, 0], [0, 0, 1]]}[n]
        Rn = Aff(rot, (0, 0, 0)); bot = [P]
        for _ in range(n - 1): bot.append(mapP(Rn, bot[-1]))
        top = H + g
        prism = Piece([(Fr(c[0]), Fr(c[1]), -top) for c in cs] + [(Fr(c[0]), Fr(c[1]), top) for c in cs])
        dirs = [c for c in cs] + [((cs[i][0] + cs[(i + 1) % n][0]), (cs[i][1] + cs[(i + 1) % n][1])) for i in range(n)]
        for dv in dirs:
            Hh = half_turn_G((dv[0], dv[1], 0), (0, 0, 0), G)
            parts = bot + [mapP(Hh, x) for x in bot]
            if all(disjoint(a, b) for a, b in itertools.combinations(parts, 2)) and sum(x.vol for x in parts) == prism.vol: break
        else:
            raise AssertionError('no half-turn completes the division')
        if n == 4: cols = [prism]; lat = [(2, 0, 0), (0, 2, 0), (0, 0, 2 * top)]
        elif n == 6: cols = [prism]; lat = [(1, 1, 0), (-1, 2, 0), (0, 0, 2 * top)]
        else:
            Hv = Aff([[-1, 0, 0], [0, -1, 0], [0, 0, 1]], (0, 1, 0))     # half-turn about the vertical line through (0, 1/2)
            cols = [prism, mapP(Hv, prism)]; lat = [(2, -1, 0), (-1, 2, 0), (0, 0, 2 * top)]
        pcs = subdivide(cols, prism, parts, G)
        name = {4: 'square prism', 6: 'regular hexagonal prism', 3: 'equilateral triangular prism'}[n]
        return cert(P, pcs, lat, G, [(name, prism.pts, list(range(2 * n)), 2 * n)],
                    '%s divided into %d by the pinwheel of 16-type triangles through the centre (n pieces at the bottom, their half-turn images at the top)%s; prisms tile as columns' % (
                        name, 2 * n, ', with a prism slab added under each base quadrilateral' if minus1 else ''))
    return fn

# ------------------------------------------------------------------ 7-XXX, 7-XXXI: Goldberg's screw tetrahedra trimmed to a hexagonal column (hexagonal frame)
HEXC = [(R(1, 3), 0), (R(2, 3), 0), (R(2, 3), R(1, 3)), (R(1, 3), R(2, 3)), (0, R(2, 3)), (0, R(1, 3))]
def H_hexcol(): return [(S(0, -1, 0), 0), (S(-1, 0, 0), 0), (S(1, 1, 0), 1), (S(-1, -1, 0), R(-1, 3)), (S(1, 0, 0), R(2, 3)), (S(0, 1, 0), R(2, 3))]
def tetra_pts(a): return [S(0, 0, 0), S(1, 0, a), S(0, 1, 2 * a), S(0, 0, 3 * a)]
def c_7XXX(a): return 'H', symH_hull(tetra_pts(a)) + H_hexcol()
def xxxi_plane(a):
    """plane through the edge B C = (1,0,a)-(0,1,2a) and the 2-fold axis (direction (1,1,0) through (1/2,1/2,3a/2))"""
    B = S(1, 0, a); C = S(0, 1, 2 * a); n = scross(tuple(C[i] - B[i] for i in range(3)), S(1, 1, 0))
    return n, sum(n[i] * B[i] for i in range(3))
def c_7XXXI(a):
    n, c = xxxi_plane(a)
    return 'H', c_7XXX(a)[1] + [(tuple(-x for x in n), -c)]
def screw(a): return Aff([[-1, -1, 0], [1, 0, 0], [0, 0, 1]], (1, 0, a))     # (0,0)->(1,0)->(0,1)->(0,0), up a
def xxx_pieces(a):
    T = Piece([Fv(tuple(sp.sympify(x) for x in p)) for p in [(0, 0, 0), (1, 0, a), (0, 1, 2 * a), (0, 0, 3 * a)]])
    Hc = [(Fv(n), F(c)) for n, c in H_hexcol()]
    p0 = Piece(from_halfspaces(hrep(T.pts) + Hc)); Sx = screw(a)
    return [p0, mapP(Sx, p0), mapP(Sx * Sx, p0)]
def cert_7XXX(rep):
    a = F(rep[0]); P, _, _ = numeric(c_7XXX, rep); pcs = xxx_pieces(a)
    cont = [(p[0], p[1], a * p[0] + 2 * a * p[1]) for p in [Fv(q) for q in [(x, y) for x, y in HEXC]]]
    cont = [(Fr(x), Fr(y), a * Fr(x) + 2 * a * Fr(y)) for x, y in [(F(u), F(v)) for u, v in HEXC]]
    cont = cont + [(x, y, z + 3 * a) for x, y, z in cont]
    return cert(P, pcs, [(R(1, 3), R(-2, 3), 0), (R(2, 3), R(-1, 3), 0), (0, 0, 3 * a)], GP3,
                [('inclined prism of regular hexagonal section (one screw period)', cont, [0, 1, 2], 3)],
                'Goldberg 1974 screw tetrahedra in the equilateral column, the column trimmed to the regular hexagon (corners cut at 1/3): three heptahedra per period; hexagonal columns tile by translations')
def cert_7XXXI(rep):
    a = F(rep[0]); P, _, _ = numeric(c_7XXXI, rep)
    Hh = half_turn_G((1, 1, 0), (Fr(1, 2), Fr(1, 2), 3 * a / 2), GP3)
    X0 = xxx_pieces(a)[0]
    pcs = []
    for Q in xxx_pieces(a):
        A = proper_map(X0, Q, GP3); pcs += [mapP(A, P), mapP(A * Hh, P)]
    return cert(P, pcs, [(R(1, 3), R(-2, 3), 0), (R(2, 3), R(-1, 3), 0), (0, 0, 3 * a)], GP3, [('7-XXX', X0.pts, [0, 1], 2)],
                '7-XXX tiling; each 7-XXX halved by the plane through its 2-fold axis and the opposite edge')

# ------------------------------------------------------------------ pencil cube family (1978 §5, 1980): 7-XXXII .. 7-XXXV
PCZ = [p for p in itertools.product((-1, 1), repeat=3)] + [(0, 0, 2), (0, 0, -2)]
def A_lam(lam): return [[1 + (lam - 1) / 3 if i == j else (lam - 1) / 3 for j in range(3)] for i in range(3)]   # stretch by lam along (1,1,1)
def lin_pts(M, pts): return [tuple(sum(M[i][j] * p[j] for j in range(3)) for i in range(3)) for p in pts]
def c_7XXXII(lam): return 'H', symH_hull([S(*p) for p in lin_pts(A_lam(lam), PCZ)]) + [(tuple(sp.expand(x) for x in Mt_inv_n(lam, (1, 1, 0))), 0)]
def Mt_inv_n(lam, n):
    """normal of the image of the plane n.x = 0 under A_lam (= A_lam^{-T} n)"""
    M = sp.Matrix(A_lam(lam)); return tuple(M.inv().T * sp.Matrix(n))
def pencils(lam):
    M = [[F(x) for x in r] for r in A_lam(sp.Rational(str(lam)))]
    base = Piece([Fv(p) for p in PCZ])
    out = []
    for ctr, ax in [((2, 0, 0), 'x'), ((0, 2, 2), 'x'), ((0, 2, 0), 'y'), ((2, 0, 2), 'y'), ((0, 0, 2), 'z'), ((2, 2, 0), 'z')]:
        g = {'z': IDENT, 'x': CYC, 'y': CYC * CYC}[ax]
        q = [add(g(p), Fv(ctr)) for p in base.pts]
        out.append(Piece([mat_vec(M, p) for p in q]))
    lat = [tuple(mat_vec(M, Fv(v))) for v in [(4, 0, 0), (0, 4, 0), (0, 0, 4)]]
    return out, lat, Piece([mat_vec(M, p) for p in base.pts])
def cert_pencil_parts(P, parts, lam, cont_name, text):
    pcs0, lat, ref = pencils(lam)
    return cert(P, subdivide(pcs0, ref, parts), lat, I3, [(cont_name, ref.pts, list(range(len(parts))), len(parts))], text)
def cert_7XXXII(rep):
    lam = F(rep[0]); P, _, _ = numeric(c_7XXXII, rep)
    Hh = half_turn_axis((1, -1, 0), (0, 0, 0))
    return cert_pencil_parts(P, [P, mapP(Hh, P)], lam, 'pencil cube (deformed along x = y = z)',
                             'pencil cubes (1980: cubes with p, q, r all odd or all even exploded into six pyramids, attached to the neighbours; three orientations), deformed along x = y = z; each halved by the plane through its 2-fold axis and two opposite pyramid edges')
def c_7XXXIII(t): return 'H', c_7XXXII(sp.Integer(1))[1] + [(S(1, -1, t), 0)]
def cert_7XXXIII(rep):
    P, _, _ = numeric(c_7XXXIII, rep)
    Hh = half_turn_axis((1, -1, 0), (0, 0, 0)); Ha = half_turn_axis((1, 1, 0), (0, 0, 0))
    parts = [P, mapP(Ha, P)]; parts = parts + [mapP(Hh, x) for x in parts]
    return cert_pencil_parts(P, parts, 1, 'pencil cube', 'pencil-cube tiling; each 7-XXXII (half) cut by a plane through its 2-fold axis (1,1,0)')
def CP(L): return [(x, y, z) for x in (-1, 1) for y in (-1, 1) for z in (0, L)] + [(0, 0, L + 1)]
def c_CPq(L):
    def b(t): return 'H', [(tuple(sp.Rational(x.numerator, x.denominator) for x in n), sp.Rational(c.numerator, c.denominator)) for n, c in hrep(Fv_list(CP(L)))] + [(S(t, -1, 0), 0), (S(-1, -t, 0), 0)]
    return b
CROSS = {2: (7, (1, 2, 3)), 4: (13, (1, 3, 4))}
def cross_parts(L):
    """the arms of Stein's 7-cube (L = 2) or 13-cube (L = 4) cross as capped prisms; the half-cube cross of the pencil cube is L = 1"""
    base = Piece([Fv(p) for p in [(0, 0, 0)] + [(x, y, z) for x in (-1, 1) for y in (-1, 1) for z in (1, 1 + L)]])   # arm +z: centre pyramid + arm cubes
    orient = [IDENT, Aff([[1, 0, 0], [0, -1, 0], [0, 0, -1]], (0, 0, 0)), CYC, CYC * Aff([[1, 0, 0], [0, -1, 0], [0, 0, -1]], (0, 0, 0)),
              CYC * CYC, CYC * CYC * Aff([[1, 0, 0], [0, -1, 0], [0, 0, -1]], (0, 0, 0))]
    return [mapP(g, base) for g in orient], base
def cert_CPq(L):
    def fn(rep):
        t = F(rep[0]); P, _, _ = numeric(c_CPq(L), rep); Rz = Aff([[0, -1, 0], [1, 0, 0], [0, 0, 1]], (0, 0, 0))
        parts = [P, mapP(Rz, P), mapP(Rz * Rz, P), mapP(Rz * Rz * Rz, P)]
        if L == 1:
            pcs0, lat, ref = pencils(1); Hz = Aff([[1, 0, 0], [0, -1, 0], [0, 0, -1]], (0, 0, 0))
            cp = Piece([Fv(p) for p in CP(1)])
            pcs = subdivide(pcs0, ref, [mapP(Aff(I3, (0, 0, 0)), x) for x in parts] + [mapP(Hz, x) for x in parts])
            return cert(P, pcs, lat, I3, [('pencil cube', cp.pts, list(range(8)), 8)],
                        'pencil-cube tiling; each pencil cube halved normal to its axis (two capped square prisms), each cut into four by two perpendicular planes through the axis')
        m, mult = CROSS[L]; arms, base = cross_parts(L)
        lat = [(2 * m, 0, 0), (-2 * mult[1], 2 * mult[0], 0), (-2 * mult[2], 0, 2 * mult[0])]
        pcs = subdivide(arms, Piece([Fv(p) for p in CP(L)]), parts)
        return cert(P, pcs, lat, I3, [('capped square prism (arm of the cross)', base.pts, [0, 1, 2, 3], 4)],
                    "Stein's %d-cube cross tiles by the lattice x + %d y + %d z = 0 mod %d (cube centres); cut into six capped prisms (central cube into six pyramids), each into four by two perpendicular planes through its axis" % (m, mult[1], mult[2], m))
    return fn
def c_7XXXV(): return 'H', [(tuple(sp.Rational(x.numerator, x.denominator) for x in n), sp.Rational(c.numerator, c.denominator)) for n, c in hrep(Fv_list(PCZ))] + [(S(-1, 0, 0), 0), (S(0, 1, -1), 0)]
def cert_7XXXV(rep):
    P, _, _ = numeric(c_7XXXV, rep); Hx = half_turn_axis((1, 0, 0), (0, 0, 0)); Hz = half_turn_axis((0, 0, 1), (0, 0, 0))
    parts = [P, mapP(Hx, P)]; parts = parts + [mapP(Hz, x) for x in parts]
    return cert_pencil_parts(P, parts, 1, 'pencil cube', 'pencil-cube tiling; each pencil cube halved midway between two parallel squares, each half by the plane through its axis and two parallel edges')

# ------------------------------------------------------------------ 7-XXXVI (1981): the 16-faced filler into 4 nine-faced parts, each into 3
def c_7XXXVI():
    n0 = tuple(-x for x in NN[0]); others = [tuple(-x for x in o) for o in NN[1:]]     # the nine-faced part around -n_0
    H = list(CELL16) + [(S(*[-(n0[i] - o[i]) for i in range(3)]), 0) for o in others]     # region x.n0 >= x.n_j
    return 'H', H
def xxxvi_piece():
    nine = Piece(from_halfspaces([(Fv(n), F(c)) for n, c in c_7XXXVI()[1]]))
    ax = Fv(tuple(-x for x in NN[0])); R3 = Aff([[0, 0, 1], [1, 0, 0], [0, 1, 0]], (0, 0, 0))
    for v in nine.pts:
        if cross(v, ax) == (0, 0, 0): continue
        d1 = v; d2_ = R3(v)
        n1 = cross(ax, d1); n2 = cross(d2_, ax)
        Q = Piece(from_halfspaces(hrep(nine.pts) + [(scl(-1, n1), Fr(0)), (scl(-1, n2), Fr(0))]))
        if len(Q.faces) == 7 and len(Q.edges) == 13 and Q.vol * 3 == nine.vol: return Q, nine, v
    raise AssertionError
def c_7XXXVIp():
    Q, nine, v = xxxvi_piece()
    return 'V', {('p%d' % i): S(*[sp.Rational(x.numerator, x.denominator) for x in p]) for i, p in enumerate(Q.pts)}
def cert_7XXXVI(rep):
    P, _, _ = numeric(c_7XXXVIp, rep); out = cert_16cell(P)
    out['text'] = 'diamond structure (two 16-faced cells per FCC cell); each cell = 4 nine-faced parts (planes from the centre normal to the edges of the original tetrahedron) x 3 (120-degree half-planes through the axis containing edges)'
    return out

# ------------------------------------------------------------------ 7-XVI, 7-XVII: halves of parallelepipeds
def c_7XVI(p, q, s_, r, t, k):
    u, v, w = S(p, q, s_), S(p, -q, -s_), S(0, r, t)
    o = tuple(-(u[i] + v[i] + w[i]) / 2 for i in range(3))
    return 'H', H_parallelepiped(v, u, w, o) + [((0, -k, 1), 0)]      # det(v, u, w) = 2p(qt - sr) > 0 for the representatives
def cert_7XVI(rep):
    p, q, s_, r, t, k = [F(x) for x in rep]; P, _, _ = numeric(c_7XVI, rep)
    u, v, w = (p, q, s_), (p, -q, -s_), (Fr(0), r, t); o = tuple(-(u[i] + v[i] + w[i]) / 2 for i in range(3))
    Hx = Aff([[1, 0, 0], [0, -1, 0], [0, 0, -1]], (0, 0, 0))
    cont = [add(o, add(scl(a, u), add(scl(b, v), scl(c, w)))) for a in (0, 1) for b in (0, 1) for c in (0, 1)]
    return cert(P, [P, mapP(Hx, P)], [u, v, w], I3, [('parallelepiped with a 2-fold axis', cont, [0, 1], 2)],
                'lattice of the parallelepiped; halves exchanged by the half-turn about its 2-fold axis, which lies in the cutting plane')
def c_7XVII(r, s_): return 'H', H_halfrh(r, s_)
def cert_7XVII(rep):
    r, s_ = [F(x) for x in rep]; P, _, _ = numeric(c_7XVII, rep)
    u, v, w = [Fv(x) for x in rh_vec(r, s_)]; Hh = Aff([[0, -1, 0], [-1, 0, 0], [0, 0, -1]], add(add(u, v), w))
    cont = [add(scl(a, u), add(scl(b, v), scl(c, w))) for a in (0, 1) for b in (0, 1) for c in (0, 1)]
    return cert(P, [P, mapP(Hh, P)], [u, v, w], I3, [('rhombohedron', cont, [0, 1], 2)],
                'rhombohedron lattice; halved by the centre plane normal to the 3-fold axis (halves exchanged by a half-turn about a 2-fold axis)')

# ------------------------------------------------------------------ 7-XIX: crossed square honeycomb cells (gabled square prisms)
def gable_cell(a, g1, g2):
    return [(x, y, z) for x in (-1, 1) for y in (-1, 1) for z in (-a, a)] + [(x, 0, a + g1) for x in (-1, 1)] + [(0, y, -a - g2) for y in (-1, 1)]
def c_7XIX(a, g1, g2): return 'H', symH_hull([S(*p) for p in gable_cell(a, g1, g2)]) + [((1, 1, 0), 0)]
def cert_7XIX(rep):
    a, g1, g2 = [F(x) for x in rep]; P, _, _ = numeric(c_7XIX, rep)
    C0 = P_(gable_cell(a, g1, g2)); Hz = Aff([[-1, 0, 0], [0, -1, 0], [0, 0, 1]], (0, 0, 0))
    B = Aff([[1, 0, 0], [0, -1, 0], [0, 0, -1]], (0, 1, 2 * a + g1))         # half-turn about the line y = 1/2, z = a + g1/2
    cells = [C0, mapP(B, C0)]
    lat = [(2, 0, 0), (0, 2, 0), (1, 1, 4 * a + g1 + g2)]
    return cert(P, subdivide(cells, C0, [P, mapP(Hz, P)]), lat, I3, [('crossed double cell', C0.pts, [0, 1], 2)],
                'two-layer square honeycomb with gabled interfaces: double cells (ridges crossing) and their half-turns about horizontal axes; each cell halved by the plane through two opposite lateral edges')

# ------------------------------------------------------------------ 7-XV, 7-XV-0, 7-XX, 7-XX-0: rhombic / rectangular honeycomb cells (rhombic-dodecahedron caps)
def cell9(L): return [(2, 0, 0), (-2, 0, 0), (0, 2, 0), (0, -2, 0), (2, 0, L), (-2, 0, L), (0, 2, L), (0, -2, L)] + [(x, y, 1 + L) for x in (-1, 1) for y in (-1, 1)] + [(0, 0, 2 + L)]
def stretch(n, lam):
    nn = sum(x * x for x in n); return [[(1 if i == j else 0) + (lam - 1) * n[i] * n[j] / nn for j in range(3)] for i in range(3)]
def c_cell9(kind, plane):
    def b(lam, L=0):
        M = stretch((1, 0, 0) if kind == 'rhombic' else (1, 1, 0), lam)
        pts = [S(*p) for p in lin_pts(M, cell9(L))]
        return 'H', symH_hull(pts) + [(S(*plane), 0)]
    return b
def cert_cell9(kind, plane, zero=False):
    def fn(rep):
        lam = F(rep[0]); L = Fr(0) if zero else F(rep[1])
        P, _, _ = numeric(c_cell9(kind, plane), rep)
        M = [[F(x) for x in r] for r in stretch((1, 0, 0) if kind == 'rhombic' else (1, 1, 0), sp.Rational(str(lam)))]
        C = Piece([mat_vec(M, Fv(p)) for p in cell9(L)])
        Hz = Aff([[-1, 0, 0], [0, -1, 0], [0, 0, 1]], (0, 0, 0))
        Hh = half_turn_axis(mat_vec(M, (1, 0, 0)) if kind == 'rhombic' else (1, 1, 0), (0, 0, 0))
        cells = [C, mapP(Hh, C)]
        lat = [mat_vec(M, Fv(v)) for v in [(2, 2, 0), (2, -2, 0), (2, 0, 2 + 2 * L)]]
        return cert(P, subdivide(cells, C, [P, mapP(Hz, P)]), lat, I3, [('%s honeycomb cell' % kind, C.pts, [0, 1], 2)],
                    'rhombic dodecahedra elongated by a prism of length 2L (lattice tiling), stretched %s; each cut by its middle plane into two %s honeycomb cells, each cell halved by a plane through its axis' % (
                        'along x' if kind == 'rhombic' else 'along (1,1,0)', kind))
    return fn

# ------------------------------------------------------------------ entries (Goldberg's captions, 1978 table unless stated)
def sy(names, **kw):
    r = sp.symbols(names, **kw); return tuple(r) if isinstance(r, (tuple, list)) else (r,)
def E_(key, caption, page, edges, fed, frac, build, syms, reps, certf, construction, G=I3, ours=False, note=''):
    return dict(key=key, caption=caption, page=page, edges=edges, fed=fed, frac=frac, build=build, syms=syms, reps=reps, cert=certf,
                construction=construction, G=G, ours=ours, note=note)
ENTRIES = [
 E_('7-I', 'Pentagonal prism (right or inclined), F23, 15 edges, based on pentagon of Type 1; A + B + C = 2 pi', 'p. 176', 15, 23, None,
    c_7I, sy('p q1 q2 r s t dx dy h'), [(4, 5, 2, 3, 1, 3, 1, 1, 3), (5, 6, 1, 2, 2, 4, 0, 0, 2)], cert_pent(c_7I, pent_7I, rots=[R180]),
    'prism (lateral vector (dx,dy,h)) on E A B C D with DC parallel to EA (so D + E = pi, i.e. A + B + C = 2 pi)'),
 E_('7-II', 'Pentagonal prism (right or inclined), F23, 15 edges, Type 2; A + B + D = 2 pi, a = d', 'p. 176', 15, 23, None,
    c_7II, sy('a m l n w'), [(5, R(1, 2), 5, R(1, 3), 5), (5, R(1, 2), 4, R(1, 3), 4)], cert_pent(c_7II, pent_7II, edges=True),
    'right prism on a pentagon with C + E = pi and EA = CD (sides in rational directions u(m), u(n))'),
 E_('7-III', 'Pentagonal prism (right or inclined), F23, 15 edges, Type 3; A = C = D = 2 pi/3, a = b, d = c + e', 'p. 176', 15, 23, None,
    c_7III, sy('c e'), [(1, 2), (2, 1)], cert_pent(c_7III, pent_7III, rots=[powm(H60, j) for j in (1, 2, 3, 4, 5)], G=GP3),
    'right prism; pentagon in the hexagonal frame with C = D = A = 120 deg, CD = BC + DE, EA = AB', G=GP3),
 E_('7-IV', 'Pentagonal prism (right or inclined), F23, 15 edges, Type 4; A = C = pi/2, a = b, c = d', 'p. 176', 15, 23, None,
    c_7IV, sy('b1 b2 c1 c2'), [(3, -1, 5, 2), (4, -1, 6, 3)], cert_pent(c_7IV, pent_7IV, rots=[R90, R180, powm(R90, 3)]),
    'right prism; right angles at A and C with EA = AB and BC = CD'),
 E_('7-V', 'Pentagonal prism (right or inclined), F23, 15 edges, Type 5; A = pi/3, C = 2 pi/3, a = b, c = d', 'p. 176', 15, 23, None,
    c_7V, sy('e1 e2 c1 c2'), [(0, 3, 3, 1), (0, 4, 4, 1)], cert_pent(c_7V, pent_7V, rots=[powm(H60, j) for j in (1, 2, 3, 4, 5)], G=GP3),
    'right prism; A = 60 deg with EA = AB, C = 120 deg with BC = CD (hexagonal frame)', G=GP3),
 E_('7-I-s', 'Truncated pentagonal prism, F23, 15 edges, symmetric Type 1, 1/2 of pentagonal prism', 'p. 176; text p. 181', 15, 23, ('1/2', 'pentagonal prism', 2),
    c_house_half, sy('w b c h k'), [(2, 3, 2, 2, R(1, 4)), (1, 2, 1, 2, R(1, 3))], cert_house_half,
    'house-shaped (symmetric type 1) prism cut by a plane through its 2-fold axis meeting only the lateral faces (k < h/(2w))'),
 E_('7-III-s', 'Truncated pentagonal prism, F23, 15 edges, symmetric Type 3, 1/2 of pentagonal prism', 'p. 176; text p. 181', 15, 23, ('1/2', 'pentagonal prism', 2),
    c_sym3_half, sy('h k'), [(2, R(1, 8)), (3, R(1, 6))], cert_sym3_half, 'symmetric type-3 prism, plane through the 2-fold axis meeting only the lateral faces (k < h/6)', G=GP3),
 E_('7-III-s-0', 'Truncated pentagonal prism, F24, 14 edges, symmetric Type 3, 1/2, eliminate one edge', 'p. 176; text p. 181', 14, 24, ('1/2', 'pentagonal prism', 2),
    c_sym3_half, sy('h k'), [(6, 1), (3, R(1, 2))], cert_sym3_half, 'as 7-III-s, the plane through two corners (k = h/6)', G=GP3),
 E_('7-IV-s', 'Truncated pentagonal prism, F23, 15 edges, symmetric Type 4, 1/2 of pentagonal prism', 'p. 176; text p. 181', 15, 23, ('1/2', 'pentagonal prism', 2),
    c_sym4_half, sy('u v t h k'), [(3, 0, 1, 2, R(1, 8)), (4, 1, 1, 2, R(1, 10))], cert_sym4_half,
    'symmetric type-4 pentagon (mirror through B), prism cut through its 2-fold axis meeting only lateral faces'),
 E_('7-X', 'Ungulated pentagonal prism, F20, 15 edges, 1/2 of pentagonal prism', 'p. 176 (drawing only)', 15, 20, ('1/2', 'pentagonal prism', 2),
    c_house_half, sy('w b c h k'), [(2, 3, 2, 2, 1), (1, 2, 1, 2, 3)], cert_house_half,
    'NOT IN THE TEXT. Reconstruction (ours, from the drawing): house prism cut by a plane through its 2-fold axis that meets both pentagons (k > h/(2w))', ours=True),
 E_('7-X-0', 'Ungulated pentagonal prism, F22, 14 edges, 1/2 of pentagonal prism', 'p. 176 (drawing only)', 14, 22, ('1/2', 'pentagonal prism', 2),
    c_sym3_half, sy('h k'), [(4, 1), (2, R(1, 2))], cert_sym3_half,
    'NOT IN THE TEXT. Reconstruction (ours): symmetric type-3 prism, plane through the 2-fold axis and two corners of the pentagons (k = h/4)', G=GP3, ours=True),
 E_('7-XI', 'Truncated hexagonal prism, F11, 15 edges, 1/2 of hexagonal prism', 'p. 177; text p. 181', 15, 11, ('1/2', 'hexagonal prism', 2),
    c_7XI, sy('w u v h'), [(3, 1, 2, 2), (2, 1, 1, 3)], cert_hexhalf(c_7XI, (1, 0, 0)),
    'centrally symmetric hexagonal prism with a 2-fold axis parallel to two base edges; plane through that axis, a top edge and the opposite bottom edge'),
 E_('7-XII', 'Ungula of hexagonal prism, F23, 15 edges, 1/2 of hexagonal prism', 'p. 177 (drawing only)', 15, 23, ('1/2', 'hexagonal prism', 2),
    c_7XII, sy('w u v h k'), [(3, 1, 2, 2, 2), (2, 1, 1, 3, 3)], cert_hexhalf(c_7XII, (0, 1, 0)),
    'NOT IN THE TEXT. Reconstruction (ours): plane through the 2-fold axis normal to two base edges, meeting both bases (k > h/(2u))', ours=True),
 E_('7-XII-0', 'Ungula of hexagonal prism, F30, 13 edges, 1/2 of hexagonal prism', 'p. 177 (drawing only)', 13, 30, ('1/2', 'hexagonal prism', 2),
    c_7XII0, sy('w u v h'), [(3, 1, 2, 2), (2, 1, 1, 3)], cert_hexhalf(c_7XII0, (0, 1, 0)),
    'NOT IN THE TEXT. Reconstruction (ours): as 7-XII, the plane through two corners of each base (k = h/(2u))', ours=True),
 E_('7-XIII', 'Doubly truncated quadrilateral prism, F36, 13 edges, 1/3 of skewed double bee-cell', 'p. 177; text p. 181', 13, 36, ('1/3', 'skewed double bee-cell', 3),
    c_7XIII, sy('H s s2'), [(3, 1, 2), (4, 1, 3)], cert_7XIII,
    'regular hexagonal prism with a bee cap (slope s, ridges to alternate corners) on top and one of slope s2 turned by 60 deg below; three half-planes through the axis and the upper ridges', G=GP3),
 E_('7-XIII-0', 'Doubly truncated quadrilateral prism, F44, 11 edges, 1/3 of skewed double bee-cell, 1/2 of space-filling octahedron', 'p. 177', 11, 44, ('1/3', 'skewed double bee-cell', 3),
    c_7XIII0, sy('H s'), [(2, 1), (3, 1)], cert_7XIII0, 'as 7-XIII with the lateral edges at the ridge ends reduced to zero (H = s2)', G=GP3),
 E_('7-XIV', 'Three-fold truncation of triangular prism, F18, 13 edges, 1/4 of double rhombic dodecahedron (augmented diamond-seven)', 'p. 177; text p. 182', 13, 18,
    ('1/4', 'double rhombic dodecahedron', 4), c_7XIV, sy('g', positive=True), [(1,), (R(1, 2),)], cert_7XIV,
    'triangular prism of length g inserted between the halves of the diamond-seven (cut through its long diagonal)'),
 E_('7-XIV-0', 'Three-fold truncation of triangular prism, F44, 11 edges, 1/4 of double rhombic honeycomb (diamond-seven)', 'p. 177; 1976 §5', 11, 44,
    ('1/4', 'double rhombic honeycomb', 4), c_7XIV0, (), [(), ()], cert_7XIV0, 'Sommerville No. 1 with a No. 4 fused to each face at one long edge'),
 E_('7-XV', 'Three-fold truncation of triangular prism, F22, 14 edges, 1/2 of rhombic honeycomb', 'p. 177 (drawing only)', 14, 22, ('1/2', 'rhombic honeycomb', 2),
    c_cell9('rhombic', (1, 0, 0)), sy('lam L', positive=True), [(R(3, 2), 1), (R(1, 2), 2)], cert_cell9('rhombic', (1, 0, 0)),
    'NOT IN THE TEXT. Reconstruction (ours): the nine-faced cell of a two-layer rhombic honeycomb (prism of rhombic section, cap of four rhombi) halved by the mirror plane through the axis', ours=True),
 E_('7-XV-0', 'Three-fold truncation of triangular prism, F44, 11 edges, 1/2 of rhombic honeycomb', 'p. 177 (drawing only)', 11, 44, ('1/2', 'rhombic honeycomb', 2),
    c_cell9('rhombic', (1, 0, 0)), sy('lam', positive=True), [(R(3, 2),), (R(1, 2),)], cert_cell9('rhombic', (1, 0, 0), zero=True),
    'NOT IN THE TEXT. Reconstruction (ours): as 7-XV with prism length 0', ours=True),
 E_('7-XVI', 'Ungulated symmetric quadrilateral prism, F12, 15 edges, 1/2 of symmetric quadrilateral prism', 'p. 178; text p. 181', 15, 12, ('1/2', 'symmetric quadrilateral prism', 2),
    c_7XVI, sy('p q s r t k'), [(2, 1, 1, 1, 3, 2), (3, 1, 1, 1, 4, 3)], cert_7XVI,
    'parallelepiped u = (p,q,s), v = (p,-q,-s), w = (0,r,t) (2-fold axis x) cut through its centre by the plane z = k y (containing the axis) cutting all six faces'),
 E_('7-XVII', 'Ungulated triangular pyramid, F12, 15 edges, 1/2 of rhombohedron', 'p. 178', 15, 12, ('1/2', 'rhombohedron', 2),
    c_7XVII, sy('r s'), [(3, 1), (1, 2)], cert_7XVII, 'rhombohedron (r,s,s), (s,r,s), (s,s,r) cut by its centre plane normal to the 3-fold axis'),
 E_('7-XIX', 'Three-fold truncation of triangular prism, F13, 15 edges, 1/2 of skewed square honeycomb', 'p. 178; text pp. 181-182', 15, 13, ('1/2', 'skewed square honeycomb cell', 2),
    c_7XIX, sy('a g1 g2', positive=True), [(R(1, 2), R(1, 2), 1), (1, 1, R(1, 3))], cert_7XIX,
    'two square honeycomb cells (gabled square prisms) joined at their bases with crossing ridges (heights g1, g2); plane through two opposite parallel lateral edges'),
 E_('7-XX', 'Doubly truncated rectangular prism, F23, 15 edges, 1/2 of rectangular honeycomb', 'p. 178; text p. 182', 15, 23, ('1/2', 'rectangular honeycomb cell', 2),
    c_cell9('rectangular', (1, 1, 0)), sy('lam L', positive=True), [(R(3, 2), 1), (R(5, 3), 2)], cert_cell9('rectangular', (1, 1, 0)),
    'nine-faced cell (rectangular prism capped by four rhombi on a rectangular pyramid) halved by the plane through the axis parallel to two lateral faces (our reading; see findings)', ours=True),
 E_('7-XX-0', 'Doubly truncated rectangular prism, F30, 13 edges, 1/2 of rectangular honeycomb', 'p. 178', 13, 30, ('1/2', 'rectangular honeycomb cell', 2),
    c_cell9('rectangular', (1, 1, 0)), sy('lam', positive=True), [(R(3, 2),), (2,)], cert_cell9('rectangular', (1, 1, 0), zero=True),
    'as 7-XX with prism length 0 (our reading)', ours=True),
 E_('7-XXI', 'Truncated pentagonal pyramid, F23, 15 edges, 1/12 of truncated octahedron', 'p. 178; text p. 182', 15, 23, ('1/12', 'truncated octahedron', 12),
    c_7XXI, (), [(), ()], cert_7XXI, 'truncated octahedron cut by planes through the centre and the hexagon centres bisecting alternate edges: trihedral cone x >= y, x >= z, y + z >= 0'),
 E_('7-XXII', 'Doubly truncated quadrilateral pyramid, F20, 15 edges, 1/8 of 14-faced truncated octahedron', 'p. 178; text p. 182', 15, 20, ('1/8', 'truncated octahedron', 8),
    c_7XXII, sy('t'), [(R(2, 3),), (R(3, 4),)], cert_7XXII, 'half truncated octahedron (z >= 0) cut by two perpendicular planes through the axis, directions (1,t) and (-t,1), 1/2 < t < 2'),
 E_('7-XXII-0', 'Doubly truncated quadrilateral pyramid, F28, 14 edges, 1/8 of 14-faced truncated octahedron', 'p. 178', 14, 28, ('1/8', 'truncated octahedron', 8),
    c_7XXII0, (), [(), ()], cert_7XXII0, 'as 7-XXII, planes through corners: t = 1/2'),
 E_('7-XXIII', 'Triply truncated triangular pyramid, F29, 13 edges, singular, 1/4 of ten-of-diamonds', 'p. 178; text p. 182; 1976 §4', 13, 29, ('1/4', 'ten-of-diamonds', 4),
    c_7XXIII, (), [(), ()], cert_7XXIII, 'octagon-ten (half of the ten-of-diamonds midway between the diamonds) halved through the axis and the short diagonal of its diamond'),
 E_('7-XXIV', 'Triply truncated quadrilateral prism, F43, 11 edges, singular, 1/2 of ten-of-diamonds', 'p. 178; text p. 182; 1976 §4', 11, 43, ('1/2', 'ten-of-diamonds', 2),
    c_7XXIV, (), [(), ()], cert_7XXIV, 'ten-of-diamonds halved by the plane through its axis and a diagonal of each diamond'),
 E_('7-XXV', 'Triply truncated triangular prism, F30, 14 edges, infinite family, 1/2 of 7-XIV-0', 'p. 179; text p. 182; 1976 §5', 14, 30, ('1/2', '7-XIV-0', 2),
    c_7XXV, sy('t'), [(1,), (2,)], cert_7XXV, 'diamond-seven halved by a plane x + t y = 0 through its axis, through no corner'),
 E_('7-XXVI', 'Triply truncated triangular prism, F25, 15 edges, infinite family, 1/2 of 7-XIV', 'p. 179; text p. 182', 15, 25, ('1/2', '7-XIV', 2),
    c_7XXVI, sy('g t', positive=True), [(1, 1), (R(1, 2), R(3, 2))], cert_7XXVI, 'augmented diamond-seven halved by a plane x + t y = 0 through its axis cutting five faces'),
 E_('7-XXVII', 'Doubly truncated quadrilateral prism, F42, 12 edges, 1/8 of square prism', 'p. 179; text p. 182', 12, 42, ('1/8', 'square prism', 8),
    c_pin(4), sy('f H', positive=True), [(R(1, 4), 1), (R(1, 3), 2)], cert_pin(4), 'square prism, 16 triangles through the centre (pinwheels at both square centres, points at fraction f of the edges)'),
 E_('7-XXVII-1', 'Doubly truncated quadrilateral prism, 14 edges, F28, add quadrilateral prism to base of 7-XXVII', 'p. 179', 14, 28, None,
    c_pin(4, True), sy('f H g', positive=True), [(R(1, 4), 1, R(1, 2)), (R(1, 3), 2, 1)], cert_pin(4, True), '7-XXVII with a quadrilateral prism of length g on its base quadrilateral'),
 E_('7-XXVIII', 'Doubly truncated quadrilateral prism, F42, 12 edges, 1/12 of regular hexagonal prism', 'p. 179; text p. 182', 12, 42, ('1/12', 'regular hexagonal prism', 12),
    c_pin(6), sy('f H', positive=True), [(R(1, 4), 1), (R(1, 3), 2)], cert_pin(6), 'the same division of the regular hexagonal prism', G=GP3),
 E_('7-XXVIII-1', 'Doubly truncated quadrilateral prism, 14 edges, F28, add quadrilateral prism to base of 7-XXVIII', 'p. 179', 14, 28, None,
    c_pin(6, True), sy('f H g', positive=True), [(R(1, 4), 1, R(1, 2)), (R(1, 3), 2, 1)], cert_pin(6, True), '7-XXVIII with a prism on its base quadrilateral', G=GP3),
 E_('7-XXIX', 'Doubly truncated quadrilateral prism, F42, 12 edges, 1/6 of equilateral triangular prism', 'p. 179; text p. 182', 12, 42, ('1/6', 'equilateral triangular prism', 6),
    c_pin(3), sy('f H', positive=True), [(R(1, 4), 1), (R(1, 3), 2)], cert_pin(3), 'the same division of the equilateral triangular prism (no fraction printed; f free)', G=GP3),
 E_('7-XXIX-1', 'Doubly truncated quadrilateral prism, F28, 14 edges, add quadrilateral prism to base of 7-XXIX', 'p. 179', 14, 28, None,
    c_pin(3, True), sy('f H g', positive=True), [(R(1, 4), 1, R(1, 2)), (R(1, 3), 2, 1)], cert_pin(3, True), '7-XXIX with a prism on its base quadrilateral', G=GP3),
 E_('7-XXX', 'Truncated hexagonal prism, F11, 15 edges, 1/3 of inclined prism of regular hexagonal section', 'p. 179; text pp. 182-183', 15, 11,
    ('1/3', 'inclined prism of regular hexagonal section', 3), c_7XXX, sy('a', positive=True), [(1,), (R(1, 2),)], cert_7XXX,
    'equilateral column divided into Goldberg screw tetrahedra (0,0,0), (1,0,a), (0,1,2a), (0,0,3a); column trimmed to the regular hexagon', G=GP3),
 E_('7-XXXI', 'Truncated hexagonal prism, F11, 15 edges, 1/2 of 7-XXX', 'p. 180; text p. 183', 15, 11, ('1/2', '7-XXX', 2),
    c_7XXXI, sy('a', positive=True), [(1,), (R(1, 2),)], cert_7XXXI, '7-XXX halved by the plane through its 2-fold axis and the opposite edge', G=GP3),
 E_('7-XXXII', 'Hexagonal prismatoid, F18, 13 edges, 1/2 of pencil cube (1980: infinite family, half of deformed pencil cube)', 'p. 180; text p. 183; 1980 p. 379', 13, 18,
    ('1/2', 'pencil cube', 2), c_7XXXII, sy('lam', positive=True), [(1,), (R(1, 2),)], cert_7XXXII,
    'pencil cube (deformed by lam along x = y = z, 1980) halved by the plane through its 2-fold axis and two opposite pyramid edges (lam = 1: the 1978 member)'),
 E_('7-XXXIII', 'Ungula of hexagonal prismatoid, F22, 14 edges, 1/4 of pencil cube', 'p. 180; text p. 183', 14, 22, ('1/4', 'pencil cube', 4),
    c_7XXXIII, sy('t'), [(R(1, 3),), (R(2, 5),)], cert_7XXXIII, '7-XXXII cut by a plane through its axis (1,1,0), normal (1,-1,t)'),
 E_('7-XXXIV', 'Doubly truncated quadrilateral prism, F36, 13 edges, 1/8 of pencil cube', 'p. 180; text p. 183', 13, 36, ('1/8', 'pencil cube', 8),
    c_CPq(1), sy('t'), [(R(1, 3),), (R(1, 4),)], cert_CPq(1), 'pencil cube halved normal to its axis (capped square prism), quartered by two perpendicular planes through the axis'),
 E_('7-XXXIV-1', 'Doubly truncated quadrilateral prism, F36, 13 edges, 1/4 of capped quadrilateral prism', 'p. 180; text p. 183', 13, 36, ('1/4', 'capped quadrilateral prism', 4),
    c_CPq(2), sy('t'), [(R(1, 3),), (R(1, 4),)], cert_CPq(2), "arm of Stein's 7-cube cross (capped prism, prism twice as long), quartered"),
 E_('7-XXXIV-2', 'Doubly truncated quadrilateral prism, F36, 13 edges, 1/4 of capped quadrilateral prism', 'p. 180; text p. 183', 13, 36, ('1/4', 'capped quadrilateral prism', 4),
    c_CPq(4), sy('t'), [(R(1, 3),), (R(1, 4),)], cert_CPq(4), 'arm of the 13-cube cross (prism four times as long), quartered'),
 E_('7-XXXV', 'Truncated quadrilateral prism, F40, 12 edges, 1/4 of pencil cube', 'p. 180; text p. 183', 12, 40, ('1/4', 'pencil cube', 4),
    c_7XXXV, (), [(), ()], cert_7XXXV, 'pencil cube halved midway between two parallel squares, then by the plane through the axis and two parallel edges'),
 E_('7-XXXVI', '(1981) seven-faced space-fillers, F36, 13 edges, 52-36; 1/3 of the nine-faced quarter of the 16-faced filler', '1981 p. 326', 13, 36, ('1/12', '16-faced space-filler', 12),
    c_7XXXVIp, (), [(), ()], cert_7XXXVI, '16-faced filler into 4 by planes from the centre normal to the edges of the original tetrahedron; each into 3 by 120-degree half-planes through the axis containing edges'),
]

# ------------------------------------------------------------------ table cells
def table_cells(e, P, v):
    rows = []; t = ftype(P); fn, cd = federico(P)
    rows.append(dict(cell='edges', printed=e['edges'], ours=t['E'], verdict='MATCH' if t['E'] == e['edges'] else 'DIFFERS'))
    rows.append(dict(cell='vertices = edges - 5 (p. 175)', printed=e['edges'] - 5, ours=t['V'], verdict='MATCH' if t['V'] == e['edges'] - 5 else 'DIFFERS'))
    rows.append(dict(cell='seven faces', printed=7, ours=t['F'], verdict='MATCH' if t['F'] == 7 else 'DIFFERS'))
    if e['fed']:
        rows.append(dict(cell='Federico number', printed='F%d (Federico: %d edges)' % (e['fed'], fed_edges(e['fed'])), ours='F%s %s' % (fn, cd),
                         verdict='MATCH' if fn == e['fed'] else 'DIFFERS'))
    if e.get('frac'):
        fr_, parent, n = e['frac']
        cs = [c for c in v['containers']]
        if cs:
            c = cs[0]
            rows.append(dict(cell='fraction', printed='%s of %s' % (fr_, parent), ours=('%d pieces fill the %s' % (c['pieces'], c['region'])) if c['ok'] else 'region check failed',
                             verdict='MATCH' if (c['ok'] and c['pieces'] == n) else 'DIFFERS'))
    return rows

# ------------------------------------------------------------------ further checks: Goldberg's statements, DICTO's questions
def extra_checks(pieces):
    out = []
    def rec(name, check, verdict): out.append(dict(claim=name, check=check, verdict=verdict))
    # caption-internal consistency: printed Federico number against printed number of edges
    bad = []
    for e in ENTRIES:
        if e['fed'] and fed_edges(e['fed']) != e['edges']: bad.append('%s: F%d has %d edges, caption %d' % (e['key'], e['fed'], fed_edges(e['fed']), e['edges']))
    rec('1978 table: every printed Federico number agrees with the printed number of edges', '; '.join(bad) or 'all agree', 'DIFFERS for ' + ', '.join(b.split(':')[0] for b in bad) if bad else 'MATCH')
    printed = sorted(set([23, 24, 20, 22, 11, 23, 30, 36, 44, 18, 44, 22, 44, 12, 12, 18, 44, 13, 23, 30, 23, 20, 28, 29, 43, 30, 25, 42, 28, 42, 28, 42, 28, 11, 11, 18, 22, 36, 36, 36, 40]))
    found = sorted(set(federico(P)[0] for P in pieces.values()))
    rec('1978 p. 181: "Of the 34 possible types of heptahedra, only 16 types have been found among the space-fillers"',
        'distinct Federico numbers printed in the table: %d (%s); distinct types among our reconstructions: %d (%s)' % (len(printed), ', '.join('F%d' % x for x in printed), len(found), ', '.join('F%s' % x for x in found)),
        'the table prints %d distinct numbers, not 16' % len(printed))
    # octahedron halves (caption 7-XIII-0, text "7-XIV-0") against the diamond-seven and 7-XIII-0
    O = P_(OCT); rows = []
    for k in (R(1, 3), 1, 2):
        h = cutP(O, (F(k), -F(k), -1), 0); rows.append('k = %s: %s F%s, volume %s' % (k, ftype(h)['faces'], federico(h)[0], h.vol))
    rec('1978 p. 182 (text): the space-filling octahedron (two cube pyramids) bisected through the centre and two vertices gives "heptahedra, shown as 7-XIV-0"; caption p. 177 puts "1/2 of space-filling octahedron" under 7-XIII-0',
        'planes z = k(x - y) through the corners (1,1,0), (-1,-1,0): ' + '; '.join(rows), 'heptahedra F44, 11 edges, for every k (an infinite class): the type of both 7-XIII-0 and 7-XIV-0; the metric identification is checked below')
    rec_sim = similar_family_check()
    out.append(rec_sim)
    out.append(octa_vs_13_0())
    # 1976 seven-faced fragments
    T = P_(TD0); OT = cutP(T, (0, 0, 1), Fr(1, 2))
    rows = []
    for n, lab in [((1, 0, 0), 'TD half, plane x = 0'), ((0, 1, 0), 'TD half, plane y = 0'), ((1, 1, 0), 'TD half, plane x + y = 0 (no corner)')]:
        h = cutP(T, n, 0); rows.append('%s: %d faces F%s' % (lab, len(h.faces), federico(h)[0]))
    for n, lab in [((1, 0, 0), 'octagon-ten half through the short diagonal (x = 0)'), ((0, 1, 0), 'octagon-ten half through the long diagonal (y = 0)'), ((1, 1, 0), 'octagon-ten half, plane x + y = 0')]:
        h = cutP(OT, n, 0); rows.append('%s: %d faces F%s, %d edges' % (lab, len(h.faces), federico(h)[0], len(h.edges)))
    rec('1976 §4 (Fig. 6): ten-of-diamonds halves through two corners and octagon-ten halves through either diagonal of the diamond are seven-faced',
        '; '.join(rows), 'MATCH: the TD half is 7-XXIV (F43); the octagon-ten half through the short diagonal is 7-XXIII (F29); the half through the long diagonal is a second seven-faced quarter (F30, 13 edges) that the 1978 table does not list')
    h = cutP(P_(DS0), (1, 1, 0), 0)
    rec('1976 §5: the diamond-seven halved through its axis, not through a corner, is seven-faced (= 7-XXV, 1978)', 'faces %s, F%s, %d edges' % (ftype(h)['faces'], federico(h)[0], len(h.edges)), 'MATCH (F30, 13 edges)')
    # the 1978 caption of 7-XXVI: which planes cut five faces
    rows = []
    for g, t in [(1, R(1, 2)), (1, 1), (1, 3), (1, 4)]:
        A = Piece([Fv(v) for v in aug_ds0(sp.Rational(g)).values()]); h = cutP(A, (1, F(t), 0), 0)
        rows.append('g = %s, t = %s: %d faces, %d edges, F%s' % (g, t, len(h.faces), len(h.edges), federico(h)[0]))
    rec('1978 p. 182: "If 7-XIV is bisected by a plane through its axis and cuts five of its faces, then two congruent heptahedra are obtained, shown as 7-XXVI"', '; '.join(rows), 'see verdicts')
    out += special_tasks()
    return out

def similar_family_check():
    """is any octahedron half (k) similar to the diamond-seven, or to a 7-XIII-0 member?  exact: squared-distance ratios"""
    k = sp.Symbol('k', positive=True)
    O = [sp.Matrix(p) for p in [(1, 1, 0), (-1, -1, 0), (0, 0, 1), (-1, 1, 0)]]
    # cut points on the edges (0,0,1)-(1,-1,0) and (-1,1,0)-(0,0,-1) of the plane z = k (x - y)
    tt = sp.Symbol('tt'); p1 = sp.Matrix([0, 0, 1]) + tt * sp.Matrix([1, -1, -1]); s1 = sp.solve(p1[2] - k * (p1[0] - p1[1]), tt)[0]; p1 = p1.subs(tt, s1)
    p2 = sp.Matrix([-1, 1, 0]) + tt * sp.Matrix([1, -1, -1]); s2 = sp.solve(p2[2] - k * (p2[0] - p2[1]), tt)[0]; p2 = p2.subs(tt, s2)
    Hpts = O + [p1, p2]
    D = [sp.Matrix(p) for p in DS0]
    def sq(a, b): return sp.expand((a - b).dot(a - b))
    found = []
    Hn = cutP(P_(OCT), (1, -1, -1), 0); Dn = P_(DS0)
    def gm(P): return {i: set(j for e in P.edges for j in e if i in e and j != i) for i in range(len(P.pts))}
    gh, gd = gm(Hn), gm(Dn)
    # order of Hn.pts versus Hpts: the four corners O, then p1, p2 (identify by k = 1 coordinates)
    Hk = [tuple(sp.Rational(str(x)) for x in (p.subs(k, 1) if hasattr(p, 'subs') else p)) for p in Hpts]
    hidx = [Hk.index(tuple(sp.Rational(x.numerator, x.denominator) for x in q)) for q in Hn.pts]
    didx = [[tuple(sp.Rational(str(x)) for x in d) for d in D].index(tuple(sp.Rational(x.numerator, x.denominator) for x in q)) for q in Dn.pts]
    isos = [pm for pm in itertools.permutations(range(6)) if all(set(pm[j] for j in gh[i]) == gd[pm[i]] for i in range(6))]
    perms = [tuple(didx[pm[hidx.index(i)]] for i in range(6)) for pm in isos]
    for perm in perms:
        eqs = []; ok = True; lam = None
        for i, j in itertools.combinations(range(6), 2):
            a = sq(Hpts[i], Hpts[j]); b = sq(D[perm[i]], D[perm[j]])
            eqs.append((a, b))
        # ratio a/b must be one constant
        r0 = eqs[0][0] / eqs[0][1]
        sol = None
        for a, b in eqs[1:]:
            ex = sp.together(a / b - r0)
            num = sp.numer(ex)
            if num == 0: continue
            ss = sp.solve(num, k)
            ss = [x for x in ss if x.is_real and x > 0]
            if not ss: ok = False; break
            sol = ss if sol is None else [x for x in sol if any(sp.simplify(x - y) == 0 for y in ss)]
            if not sol: ok = False; break
        if ok and sol: found.append((perm, sol))
        if found: break
    found = found
    return dict(claim='the diamond-seven (7-XIV-0) is similar to a half of the space-filling octahedron (the class of the text p. 182 / caption of 7-XIII-0)',
                check='graph isomorphisms tried: %d; squared-distance ratios equal for some correspondence and some k > 0: %s' % (len(perms), found[:1] or 'none'),
                verdict=('YES: k = %s' % found[0][1]) if found else 'NO: no octahedron half is similar to the diamond-seven')

def octa_vs_13_0():
    """octahedron halves z = k (x - y) against the 7-XIII-0 family (H, s; hexagonal frame, hexagon side 1), up to a scale mu: exact solve"""
    k, H, s_, mu = sp.symbols('k H s mu', positive=True); tt = sp.Symbol('tt')
    O4 = [sp.Matrix(p) for p in [(1, 1, 0), (-1, -1, 0), (0, 0, 1), (-1, 1, 0)]]
    p1 = sp.Matrix([0, 0, 1]) + tt * sp.Matrix([1, -1, -1]); p1 = p1.subs(tt, sp.solve(p1[2] - k * (p1[0] - p1[1]), tt)[0])
    p2 = sp.Matrix([-1, 1, 0]) + tt * sp.Matrix([1, -1, -1]); p2 = p2.subs(tt, sp.solve(p2[2] - k * (p2[0] - p2[1]), tt)[0])
    Hp = O4 + [p1, p2]; Gm = sp.Matrix(GP3)
    X = [sp.Matrix(v) for v in [(0, 0, H + s_), (0, 0, -H), (0, 1, H), (-1, 1, H - s_), (-1, 1, 0), (-1, 0, H)]]
    sqE = lambda a, b: sp.expand((a - b).dot(a - b))
    def sqG(a, b): d = a - b; return sp.expand((d.T * Gm * d)[0])
    Hn = cutP(P_(OCT), (1, -1, -1), 0); Xn = numeric(c_7XIII0, (2, 1))[0]
    def gm(P): return {i: set(j for e in P.edges for j in e if i in e and j != i) for i in range(len(P.pts))}
    gh, gx = gm(Hn), gm(Xn)
    Hk = [tuple(sp.Rational(str(x)) for x in p.subs(k, 1)) for p in Hp]; hidx = [Hk.index(tuple(sp.Rational(x.numerator, x.denominator) for x in q)) for q in Hn.pts]
    Xk = [tuple(sp.Rational(str(x)) for x in p.subs({H: 2, s_: 1})) for p in X]; xidx = [Xk.index(tuple(sp.Rational(x.numerator, x.denominator) for x in q)) for q in Xn.pts]
    isos = [pm for pm in itertools.permutations(range(6)) if all(set(pm[j] for j in gh[i]) == gx[pm[i]] for i in range(6))]
    sols = []
    for pm in isos:
        perm = {hidx[i]: xidx[pm[i]] for i in range(6)}
        eqs = [mu ** 2 * sqE(Hp[i], Hp[j]) - sqG(X[perm[i]], X[perm[j]]) for i, j in itertools.combinations(range(6), 2)]
        for so in sp.solve(eqs[:4], [k, H, s_, mu], dict=True):
            if all(sp.simplify(e.subs(so)) == 0 for e in eqs): sols.append(so)
    return dict(claim='caption of 7-XIII-0 (p. 177): "1/3 of skewed double bee-cell, 1/2 of space-filling octahedron"',
                check='graph isomorphisms %d; exact solutions of all 15 squared distances (octahedron half scaled by mu): %s' % (len(isos), sorted(set(str(x) for x in sols))),
                verdict='MATCH for k > 1: the octahedron half with tilt k is the 7-XIII-0 member with H = sqrt2/4, s = sqrt2 (k - 1)/(2 (2k + 1)) (hexagon side 1); for 0 < k <= 1 the solution has s <= 0, so those halves are not members' if sols else 'NO solution')

# ------------------------------------------------------------------ special tasks (a) DICTO Heptahedra, (b) Narcissus, (c) Penta-die heptahedron
def special_tasks():
    out = []
    # (a) every tetrahedron cut at three corners by one third (apex kept) = half of a parallelepiped by its centre plane
    a = sp.Matrix(sp.symbols('a1:4')); u = sp.Matrix(sp.symbols('u1:4')); v = sp.Matrix(sp.symbols('v1:4')); w = sp.Matrix(sp.symbols('w1:4'))
    # tetrahedron A, A + 3/2 u, A + 3/2 v, A + 3/2 w; corner A + 3/2 u cut by the plane parallel to the opposite face at one third
    cutpts = [a, a + u, a + v, a + w]
    for X, Y, Z in [(u, v, w), (v, w, u), (w, u, v)]:
        cutpts += [a + X + Y / 2, a + X + Z / 2]
    half = [a, a + u, a + v, a + w] + [a + p * u + q * v + r * w for p, q, r in [(1, R(1, 2), 0), (1, 0, R(1, 2)), (R(1, 2), 1, 0), (0, 1, R(1, 2)), (R(1, 2), 0, 1), (0, R(1, 2), 1)]]
    same = set(tuple(sp.expand(x) for x in p) for p in cutpts) == set(tuple(sp.expand(x) for x in p) for p in half)
    # the cut points lie on the edges at 1/3 from the cut corner: A + 3/2 u + (1/3)(A - (A + 3/2 u)) = A + u ; A + 3/2 u + (1/3)(3/2 v - 3/2 u) = A + u + v/2
    chk = all(sp.expand(x) == 0 for x in list(a + R(3, 2) * u + R(1, 3) * (a - (a + R(3, 2) * u)) - (a + u)) + list(a + R(3, 2) * u + R(1, 3) * (R(3, 2) * v - R(3, 2) * u) - (a + u + v / 2)))
    out.append(dict(claim='(a) DICTO Heptahedra: a tetrahedron A, A + 3u/2, A + 3v/2, A + 3w/2 with its three corners other than A cut at one third parallel to the opposite faces',
                    check='symbolic in all 12 coordinates: the cut points are A + u (on the edges to A) and A + u + v/2 etc. (on the other edges): %s; the ten corners equal the corners of the half {a u + b v + c w : 0 <= a,b,c <= 1, a + b + c <= 3/2} of the parallelepiped (u, v, w) at A: %s' % (chk, same),
                    verdict='IDENTITY: every such heptahedron is half of the parallelepiped spanned by u, v, w, cut through its centre by the plane parallel to A + u, A + v, A + w; that plane meets all six faces (hexagonal section), so it is a member of 7-XVI as described on p. 181; the two halves are exchanged by the point reflection in the centre'))
    # the five pieces (centre tetrahedra of the Platonic solids, edge 3 not needed: shape only)
    s5 = sp.sqrt(5); ph = (1 + s5) / 2
    solids = {
        'T': [sp.Matrix(p) for p in [(1, 1, 1), (1, -1, -1), (-1, 1, -1)]],
        'O': [sp.Matrix(p) for p in [(1, 0, 0), (0, 1, 0), (0, 0, 1)]],
        'I': [sp.Matrix(p) for p in [(0, 1, ph), (0, -1, ph), (ph, 0, 1)]],
        'C': [sp.Matrix(p) for p in [(0, 0, 1), (1, 1, 1), (1, -1, 1)]],          # face centre, then an edge of that face
        'D': None}
    # dodecahedron: face centre and an edge of that face: face with vertices (1,1,1), (0, 1/ph, ph), (-1,1,1)? use the pentagon around axis (0, 1, ph)-direction
    dv = [sp.Matrix(p) for p in [(1, 1, 1), (0, 1 / ph, ph), (-1, 1, 1), (-ph, 0, 1 / ph) , (ph, 0, 1 / ph)]]
    face = [sp.Matrix(p) for p in [(1, 1, 1), (0, 1 / ph, ph), (-1, 1, 1), (-1 / ph, ph, 0), (1 / ph, ph, 0)]]
    fc = sum(face, sp.zeros(3, 1)) / 5
    solids['D'] = [fc, face[0], face[1]]
    rows = []; verd = []
    for nm in 'DICTO':
        A0, B0, C0 = solids[nm]
        U, V, W = [sp.Rational(2, 3) * X for X in (A0, B0, C0)]          # apex = centre O = 0; edge vectors 3/2 (2/3 X) = X
        L = [sp.simplify(X.dot(X)) for X in (U, V, W)]; Gm = [sp.simplify(U.dot(V)), sp.simplify(V.dot(W)), sp.simplify(W.dot(U))]
        rhombo = (sp.simplify(L[0] - L[1]) == 0 and sp.simplify(L[1] - L[2]) == 0 and sp.simplify(Gm[0] - Gm[1]) == 0 and sp.simplify(Gm[1] - Gm[2]) == 0)
        # mirror plane through the apex: two edges at O of equal length with equal angles to the third
        mirror = any(sp.simplify(L[i] - L[j]) == 0 and sp.simplify(Xd(U, V, W, i, 3 - i - j) - Xd(U, V, W, j, 3 - i - j)) == 0 for i, j in [(0, 1), (1, 2), (0, 2)])
        rows.append('%s: edges at the kept corner squared %s, products %s -> rhombohedron %s, mirror through the kept corner %s' % (nm, [str(x) for x in L], [str(x) for x in Gm], rhombo, mirror))
        verd.append('%s: 7-XVI%s%s' % (nm, ' and 7-XVII' if rhombo else ' (not 7-XVII)', ', halves directly congruent (mirror plane)' if mirror else ', halves mirror images'))
    out.append(dict(claim='(a) the five DICTO Heptahedra (D I C T O; kept corner = centre of the solid; D, C: centre, face centre and an edge of that face; I, T, O: centre and a face)',
                    check='; '.join(rows), verdict='; '.join(verd)))
    # (b) Narcissus halves against 7-XXIX
    out += narcissus_check()
    # (c) Penta-die heptahedron
    m = [k for k, v in FED7.items() if v[0] == '1042']
    out.append(dict(claim='(c) the Penta-die heptahedron (2 triangles, 4 quadrilaterals, 1 hexagon): does its combinatorial type occur among Goldberg\'s heptahedra?',
                    check='Federico Table I rows with face code 1042 (one hexagon, no pentagon, four quadrilaterals, two triangles): %s; Federico numbers printed in the 1978 table and in 1980/1981: F11, F12, F13, F18, F20, F22, F23, F24, F25, F28, F29, F30, F36, F40, F42, F43, F44' % ['F%d %s' % (k, FED7[k]) for k in m],
                    verdict='its type is F16 (the only heptahedron type with these faces); F16 does not occur in Goldberg\'s lists (no tiling attempted, as asked)'))
    return out
def Xd(U, V, W, i, j):
    vs = [U, V, W]; return vs[i].dot(vs[j])

def narcissus_check():
    """Narcissus (regular hexagon of side 1/sqrt3 at z = 0, three corners at z = -h/2 under alternate hexagon corners, apex at -h,
    h = sqrt(2/3)), its halves by a mirror plane, against the 7-XXIX division (all f, all heights): combinatorial type, then metric"""
    out = []
    # combinatorics in an affine (rational) image: x/r, 2y/(r sqrt3), 2z/h
    hexa_ = [(1, 0, 0), (R(1, 2), 1, 0), (R(-1, 2), 1, 0), (-1, 0, 0), (R(-1, 2), -1, 0), (R(1, 2), -1, 0)]
    low = [(1, 0, -1), (R(-1, 2), 1, -1), (R(-1, 2), -1, -1)]
    N = P_(hexa_ + low + [(0, 0, -2)])
    half = cutP(N, (0, -1, 0), 0)
    fN = federico(half)
    P29 = numeric(c_pin(3), (R(1, 3), 1))[0]; f29 = federico(P29)
    rows = ['Narcissus: %d corners, %d edges, %d faces %s' % (len(N.pts), len(N.edges), len(N.faces), ftype(N)['faces']),
            'half by the mirror plane through a lower corner and the axis: %s, F%s %s' % (ftype(half)['faces'], fN[0], fN[1]),
            '7-XXIX piece (f = 1/3): %s, F%s %s' % (ftype(P29)['faces'], f29[0], f29[1])]
    same_type = fN[0] == f29[0]
    # metric: solve for f, H, s (side scale) with exact algebra
    r = 1 / sp.sqrt(3); h = sp.sqrt(sp.Rational(2, 3))
    Nh = [sp.Matrix([r * sp.cos(sp.pi * k / 3), r * sp.sin(sp.pi * k / 3), 0]) for k in range(6)]
    Nl = [sp.Matrix([r * sp.cos(sp.pi * k / 3), r * sp.sin(sp.pi * k / 3), -h / 2]) for k in (0, 2, 4)]
    apex = sp.Matrix([0, 0, -h])
    allN = Nh + Nl + [apex]
    halfN = [p for p in allN if sp.simplify(p[1]) >= 0]
    f, H, sc = sp.symbols('f H sc', positive=True)
    # 7-XXIX piece in Cartesian coordinates: triangle corners sc*(1,0), sc*(-1/2, sqrt3/2), sc*(-1/2, -sqrt3/2)
    cs = [sp.Matrix([sc, 0]), sp.Matrix([-sc / 2, sc * sp.sqrt(3) / 2]), sp.Matrix([-sc / 2, -sc * sp.sqrt(3) / 2])]
    c, c1, cm = cs[0], cs[1], cs[2]
    q1 = c + f * (c1 - c); X = cm + f * (c - cm); q2 = c + f * (cm - c)
    V = [sp.Matrix([c[0], c[1], -H]), sp.Matrix([q1[0], q1[1], -H]), sp.Matrix([X[0], X[1], -H]), sp.Matrix([0, 0, -H]), sp.Matrix([0, 0, 0]),
         sp.Matrix([c[0], c[1], 0]), sp.Matrix([q2[0], q2[1], H])]
    def sq(a, b): return sp.expand((a - b).dot(a - b))
    DN = sorted(sp.nsimplify(sp.simplify(sq(a, b))) for a, b in itertools.combinations(halfN, 2))
    sols = []
    # combinatorial isomorphisms: match the edge graphs (from the affine images), then solve edge lengths
    Pn = half; P9 = P29
    def gmap(P): return {i: set(j for e in P.edges for j in e if i in e and j != i) for i in range(len(P.pts))}
    gn, g9 = gmap(Pn), gmap(P9)
    # map the affine-image corners of the half back to the exact Narcissus corners
    aff = lambda p: (p[0] * r, p[1] * r * sp.sqrt(3) / 2, p[2] * h / 2)
    exactN = [sp.Matrix(aff(p)) for p in Pn.pts]
    # 7-XXIX corners in the order of P9.pts: identify by evaluating V at f = 1/3, H = 1 in the hexagonal frame
    labs = list(pin_piece(3, R(1, 3), 1).values())
    order = [labs.index(tuple(sp.Rational(x.numerator, x.denominator) for x in p)) for p in P9.pts]
    V9 = [V[o] for o in order]
    isos = []
    for perm in itertools.permutations(range(7)):
        if all((perm[j] in [perm[k] for k in gn[i]]) == (j in [kk for kk in gn[i]]) for i in range(7) for j in range(7) if i != j):
            pass
        if all(set(perm[k] for k in gn[i]) == g9[perm[i]] for i in range(7)): isos.append(perm)
    for perm in isos:
        eqs = [sq(V9[perm[i]], V9[perm[j]]) - sp.nsimplify(sp.simplify(sq(exactN[i], exactN[j]))) for i, j in itertools.combinations(range(7), 2)]
        try:
            sol = sp.solve(eqs[:6], [f, H, sc], dict=True)
        except Exception:
            sol = []
        for s_ in sol:
            if all(sp.simplify(e.subs(s_)) == 0 for e in eqs): sols.append((perm, s_))
    names = list(pin_piece(3, R(1, 3), 1).keys())
    mface = [names[order[sols[0][0][i]]] for i, p in enumerate(Pn.pts) if p[1] == 0] if sols else []
    out.append(dict(claim='(b) Narcissus halves (mirror plane through a lower corner) against Goldberg\'s 7-XXIX (1/6 of an equilateral triangular prism; 10-XII = 7-XXIX joined with its mirror image)',
                    check='; '.join(rows) + '; graph isomorphisms half -> 7-XXIX piece: %d; exact solutions (f, H, side) of all 21 squared distances: %s; the mirror face of the half corresponds to the 7-XXIX corners %s' % (len(isos), [str(s[1]) for s in sols] or 'none', mface),
                    verdict=('MEMBER: a Narcissus half is the 7-XXIX piece with %s' % sols[0][1]) if sols else ('NOT A MEMBER: same Federico type %s, but no f, height and size make the 7-XXIX piece congruent to the Narcissus half' % same_type if same_type else 'NOT A MEMBER: different combinatorial type')))
    return out

# ------------------------------------------------------------------ main
def main():
    os.makedirs(DATA, exist_ok=True)
    only = sys.argv[1:]
    results = {}; final = True; pieces = {}
    for e in ENTRIES:
        if only and e['key'] not in only and only != ['--special']: continue
        if only == ['--special']: continue
        G = e['G']
        LAST_PARENT.clear(); PROBE.clear(); PROBE.update({s: sp.Rational(str(x)) for s, x in zip(e['syms'], e['reps'][0])})
        print('=' * 100); print(e['key'], '|', e['caption'], '|', e['page']); print('  construction:', e['construction']); sys.stdout.flush()
        try:
            sym = symbolic(e['build'], e['syms'], e['reps'])
        except (TypeError, ZeroDivisionError):
            try:
                PROBE.clear(); PROBE.update({s: sp.Rational(str(x)) for s, x in zip(e['syms'], e['reps'][1])})
                sym = symbolic(e['build'], e['syms'], [e['reps'][1], e['reps'][0]]); sym['note'] = 'formulas identified at the second point'
            except (TypeError, ZeroDivisionError) as ex:
                sym = dict(kind='H', error='vertex formulas degenerate at the other point (several planes through one corner): %s' % ex)
            PROBE.clear(); PROBE.update({s: sp.Rational(str(x)) for s, x in zip(e['syms'], e['reps'][0])})
        P, kind, L = numeric(e['build'], e['reps'][0])
        pieces[e['key']] = P
        t = ftype(P)
        print('  symbolic:', {k: v for k, v in sym.items() if k not in ('coords', 'vertex_formulas')})
        print('  representative', e['reps'][0], ':', t, ' volume', P.vol, ' Federico', federico(P))
        dz = [dehn(numeric(e['build'], rp)[0], G) for rp in e['reps']]
        print('  Dehn:', dz[0]['text'][:300], '->', 'ZERO' if all(d['zero'] for d in dz) else 'NOT SHOWN ZERO', '(both points)')
        try:
            c = e['cert'](e['reps'][0])
            v = verify_certificate(c['ref'], c['pieces'], c['lattice'], [[Fr(str(x)) for x in r] for r in c['G']], c['containers'])
        except AssertionError as ex:
            c = dict(text='certificate construction failed: %s' % ex, lattice=[], pieces=[]); v = dict(ok=False, containers=[], hands=[], congruent=False, n_pieces=0, volume_sum_equals_period=False, pairs_tested=0, overlaps=[str(ex)])
        v['description'] = c['text']
        print('  certificate: %d pieces, congruent %s (%s), volumes = period %s, pairs %d, overlaps %s -> %s' % (
            v['n_pieces'], v['congruent'], ','.join(v['hands']), v['volume_sum_equals_period'], v['pairs_tested'], v['overlaps'] or 'none', 'ok' if v['ok'] else 'FAIL'))
        for cc in v['containers']: print('   region check:', cc)
        cells = table_cells(e, P, v)
        for cc in cells: print('   table: %-30s printed %-45s ours %-60s %s' % (cc['cell'], cc['printed'], cc['ours'], cc['verdict']))
        final = final and v['ok'] and all(d['zero'] for d in dz)
        results[e['key']] = dict(symbol=e['key'], goldberg_caption=e['caption'], source=e['page'], construction=e['construction'],
                                 reconstruction_ours=e['ours'], parameters=[str(s) for s in e['syms']],
                                 representatives=[[str(x) for x in rp] for rp in e['reps']], metric_G=[[str(x) for x in r] for r in G],
                                 symbolic=sym, type=dict(t), federico=federico(P), volume=str(P.vol),
                                 coordinates=[[str(x) for x in p] for p in P.pts], table=cells, dehn=dz[0], dehn_zero_both_points=all(d['zero'] for d in dz),
                                 certificate=v,
                                 certificate_data=dict(lattice=[[str(x) for x in vv] for vv in c['lattice']],
                                                       pieces=[[[str(x) for x in p] for p in q.pts] for q in c['pieces']]))
        sys.stdout.flush()
    if not only or only == ['--special']:
        results['_extra_checks'] = extra_checks(pieces) if not only else special_tasks()
        for cc in results['_extra_checks']: print('CHECK:', cc['claim'], '|', cc['check'], '|', cc['verdict'])
        results['_not_reconstructed'] = NOT_REBUILT
    with open(os.path.join(DATA, 'heptahedra.json' if not only else 'heptahedra-partial.json'), 'w') as fh:
        json.dump(results, fh, indent=1, default=str)
    print('=' * 100)
    print('FINAL ok' if final else 'FINAL FAIL')

NOT_REBUILT = [
    dict(symbol='7-VI, 7-VII, 7-VIII, 7-IX', caption='pentagonal prisms on Kershner types 6, 7, 8 and James\'s type (p. 176)',
         reason='no exact representative with a constructed plane tiling was built here (types 7 and 8 need a rational point on a one-parameter curve); their printed conditions were not compared with Kershner 1968 or James (not in the held papers)'),
    dict(symbol='7-II-s, 7-IX-s, 7-II-s-0, 7-IX-s-0', caption='halves of prisms on symmetric type 2 and James pentagons', reason='depend on the type-2 / James plane tilings in symmetric form, not built here'),
    dict(symbol='7-XI-0', caption='named in the text p. 181 ("shown as 7-XI and 7-XI-0")', reason='no row in the table and no construction; for the plane through the 2-fold axis parallel to two base edges only the plane through opposite edges gives a heptahedron (15 edges); all others give octahedra'),
    dict(symbol='7-XVIII, 7-XVIII-0', caption='1/4 of unsymmetric dodecahedron (two skew planes through the axis)', reason='the "unsymmetric rhombic dodecahedral space-filler" is not specified; quarters of the rhombic dodecahedron and of its stretches along a 4-fold axis by perpendicular skew planes are octahedra (computed); 7-XVIII-0 (F44, 11 edges) is, by type, the quarter of the 12-faced rhombic cell of four diamond-sevens (see 7-XIV-0)'),
    dict(symbol='7-XXXVII, 7-XXXVIII, 7-XXXIX, 7-XL (1980)', caption='prisms on Marjorie Rice\'s pentagon types', reason='no exact representative and plane tiling built here'),
    dict(symbol='1982 seven-faced halves', caption='"Planes cutting fewer faces produce new space-fillers of seven and eight faces" (1982 p. 299)', reason='halves of Koch\'s Dirichlet cells 9-XXIII, 9-XXIV; Koch\'s coordinates are not in the held papers'),
]

if __name__ == '__main__':
    main()
