"""Part IV (18 Dec 2026): catalogue of the octahedra of Goldberg's 1981 table that this study rebuilt exactly, one function per
symbol returning the exact corners (Fractions, or numbers a + b sqrt3 of class Q3 from exact_slice25_26.py) of one member that
the exact script checking that symbol also checks. Each construction is taken from that script (named in the function), as an
intersection of half-spaces or the hull of given corners: no new geometry, except the right prisms 8-I, 8-II, 8-III, built here
over one hexagon of each of the three plane-filling families (Reinhardt; Kershner [9]); their family conditions are checked
exactly by hexagon_types() (side lengths squared and angle sums, under every labelling).
Not here: 8-XXX (rebuilt and proved in Lean, P4XXX.lean; drawn in its own script) and 8-XXXVI (not found), 8-II-s, 8-III-s and their -0 forms (not rebuilt), 8-I-2-0 (a heptahedron,
exact_i_slices.py). The checks (8 faces, Goldberg's printed formula) are made by fig_p4_gallery.py. With Claude (Anthropic)."""
import os, itertools
from fractions import Fraction as Fr
HERE = os.path.dirname(os.path.abspath(__file__))
def _load(name, stop):
    src = open(os.path.join(HERE, name)).read(); g = {'__file__': os.path.join(HERE, name), '__name__': 'cat_' + name}
    exec(src[:src.index(stop)], g); return g
XP = _load('exact_parts.py', 'h = Fr(1, 2)')          # Fractions: polytope, faces, volume, signature, dot
Q = _load('exact_slice25_26.py', 'res = []')          # Q3: Q3, polytope, hull_H, corners (Part III's 7-XXVIII, 7-XXIX)
Q3, Z, R3 = Q['Q3'], Q['Z'], Q['R']                   # R3 = sqrt3 / 2
F = lambda *xs: tuple(Fr(x) for x in xs)
def Hs(L): return [(tuple(Fr(x) for x in n), Fr(d)) for n, d in L]
def cross(a, b): return (a[1]*b[2]-a[2]*b[1], a[2]*b[0]-a[0]*b[2], a[0]*b[1]-a[1]*b[0])
def hullH(pts):
    """face planes n.x <= d of the hull of rational points, one per plane (as exact_16i.py)"""
    out = []
    for a, b, c in itertools.combinations(pts, 3):
        n = cross([b[i] - a[i] for i in range(3)], [c[i] - a[i] for i in range(3)])
        if not any(n): continue
        d = XP['dot'](n, a); s = [XP['dot'](n, p) - d for p in pts]
        if all(x <= 0 for x in s): pass
        elif all(x >= 0 for x in s): n, d = tuple(-x for x in n), -d
        else: continue
        g = max(abs(x) for x in n); key = (tuple(Fr(x) / g for x in n), Fr(d) / g)
        if key not in out: out.append(key)
    return out
polyF = lambda H: XP['polytope'](H)
polyQ = lambda H: Q['polytope'](H)
def hull_corners(pts): return polyF(hullH(pts))
def first_part(cellH, planes):
    """exact_parts.check: the first non-empty sign region (order of itertools.product((1, -1)))"""
    for sg in itertools.product((1, -1), repeat=len(planes)):
        H = cellH + [(tuple(-s * x for x in n), Fr(0)) for s, n in zip(sg, planes)]
        V = polyF(H)
        if len(V) >= 4 and XP['volume'](V, XP['faces'](V, H)) > 0: return V

# ---- hexagons of the three plane-filling families (8-I, 8-II, 8-III; built here) ----
HEX1 = [F(0, 0), F(3, 0), F(4, 1), F(4, 3), F(1, 3), F(-1, 2)]          # AB parallel and equal to DE (type 1)
HEX2 = [F(0, 0), F(1, 0), F(2, 1), F(3, 3), F(3, 4), F(1, 3)]           # type 2 (found by search, small integers)
def _rot_m120(v):   # rotation by -120 degrees, in Q3
    c, s = Q3(Fr(-1, 2)), Q3(0, Fr(-1, 2))        # cos, sin of -120 degrees
    return (c * v[0] - s * v[1], s * v[0] + c * v[1])
def hex3(A, B, D):
    """type 3: B, D, F corners of 120 degrees with AB = BC, CD = DE, EF = FA: C = B + rot(A - B, -120), E = D + rot(C - D, -120), F the
    centre of the rotation by -120 degrees taking E to A"""
    A, B, D = [tuple(Q3(x) for x in p) for p in (A, B, D)]
    r = _rot_m120((A[0] - B[0], A[1] - B[1])); C = (B[0] + r[0], B[1] + r[1])
    r = _rot_m120((C[0] - D[0], C[1] - D[1])); E = (D[0] + r[0], D[1] + r[1])
    # A - Fp = Rm (E - Fp)  ->  (I - Rm) Fp = A - Rm E
    c, s = Q3(Fr(-1, 2)), Q3(0, Fr(-1, 2)); RE = _rot_m120(E)
    a11, a12, a21, a22 = 1 - c, s, -s, 1 - c; b1, b2 = A[0] - RE[0], A[1] - RE[1]; det = a11 * a22 - a12 * a21
    Fp = ((b1 * a22 - a12 * b2) / det, (a11 * b2 - a21 * b1) / det)
    return [A, B, C, D, E, Fp]
HEX3 = hex3((Fr(0), Fr(0)), (Fr(2), Fr(-1)), (Fr(4), Fr(2)))
def _sgn(x): return x.sign() if isinstance(x, Q3) else (x > 0) - (x < 0)
def hexagon_types(P):
    """the families (1, 2, 3) whose conditions P meets under some labelling (rotations and reflections), and convexity;
    labels: a = AB, b = BC, ..., f = FA; type 1: B + C + D = 360, a = d; type 2: B + C + E = 360, a = d, c = e;
    type 3: B = D = F = 120, a = b, c = d, e = f. Angle sums exactly: the product of the numbers (u.w) + i (u x w) has argument
    the sum of the interior angles, which lies in (0, 3 pi), so the sum is 360 iff that product is real and positive."""
    sb = lambda a, b: (a[0] - b[0], a[1] - b[1]); cr = lambda u, v: u[0] * v[1] - u[1] * v[0]; dt = lambda u, v: u[0] * v[0] + u[1] * v[1]
    convex = all(_sgn(cr(sb(P[(i + 1) % 6], P[i]), sb(P[(i + 2) % 6], P[(i + 1) % 6]))) > 0 for i in range(6))
    labs = [P[r:] + P[:r] for r in range(6)]
    M = [(-x, y) for x, y in P][::-1]; labs += [M[r:] + M[:r] for r in range(6)]
    def z(L, i): V = L[i]; u = sb(L[(i + 1) % 6], V); w = sb(L[i - 1], V); return (dt(u, w), cr(u, w))
    def s360(L, idx):
        p = (1, 0)
        for i in idx: a = z(L, i); p = (p[0] * a[0] - p[1] * a[1], p[0] * a[1] + p[1] * a[0])
        return _sgn(p[1]) == 0 and _sgn(p[0]) > 0
    def a120(L, i):   # interior angle 120: u.w < 0 and 4 (u.w)^2 = |u|^2 |w|^2 ... with u x w > 0
        V = L[i]; u = sb(L[(i + 1) % 6], V); w = sb(L[i - 1], V); d = dt(u, w)
        return _sgn(d) < 0 and _sgn(cr(u, w)) > 0 and _sgn(4 * d * d - dt(u, u) * dt(w, w)) == 0
    side = lambda L, i: dt(sb(L[(i + 1) % 6], L[i]), sb(L[(i + 1) % 6], L[i]))
    eq = lambda x, y: _sgn(x - y) == 0
    t = set()
    for L in labs:
        if s360(L, [1, 2, 3]) and eq(side(L, 0), side(L, 3)): t.add(1)
        if s360(L, [1, 2, 4]) and eq(side(L, 0), side(L, 3)) and eq(side(L, 2), side(L, 4)): t.add(2)
        if all(a120(L, i) for i in (1, 3, 5)) and eq(side(L, 0), side(L, 1)) and eq(side(L, 2), side(L, 3)) and eq(side(L, 4), side(L, 5)): t.add(3)
    return convex, t
def right_prism(P, h): return [(x, y, z) for x, y in P for z in ((Fr(0) if not isinstance(x, Q3) else Z), h)]
def g8_I(): return right_prism(HEX1, Fr(2))
def g8_II(): return right_prism(HEX2, Fr(2))
def g8_III(): return right_prism(HEX3, Q3(2))

# ---- the sliced column (exact_i_slices.py: t = 1, j segments, d = d*(j) + 1/4 or d*(j)) ----
_c60 = [(Q3(1), Z), (Q3(Fr(1, 2)), R3), (Q3(Fr(-1, 2)), R3), (Q3(-1), Z), (Q3(Fr(-1, 2)), -R3), (Q3(Fr(1, 2)), -R3)]
_lat = [((_c60[i][0] + _c60[(i + 1) % 6][0], _c60[i][1] + _c60[(i + 1) % 6][1], Z), Q3(Fr(3, 2))) for i in range(6)]
def _seg(j, critical, t=Q3(1)):
    dstar = max((t * ((_c60[0][0] - _c60[j][0]) * v[0] + (_c60[0][1] - _c60[j][1]) * v[1]) / j for v in _c60), key=float)
    d = dstar if critical else dstar + Q3(Fr(1, 4))
    u0, uj = _c60[0], _c60[j % 6]
    H = _lat + [((t * u0[0], t * u0[1], Q3(-1)), Z), ((-t * uj[0], -t * uj[1], Q3(1)), Q3(j) * d)]
    return polyQ(H)
def g8_I_s(): return _seg(3, False)
def g8_I_s_0(): return _seg(3, True)
def g8_I_1(): return _seg(1, False)
def g8_I_2(): return _seg(2, False)
def g8_I_1_0(): return _seg(1, True)

# ---- 8-IV (exact_iv.py: affine-regular hexagon, h = 1/2, plane (1, 0, 1), the half n.x >= 0) ----
def _prismH_iv(hexv, h):
    H = []
    for i in range(6):
        p, q = hexv[i], hexv[(i + 1) % 6]; n = (q[1] - p[1], p[0] - q[0], Fr(0)); H.append((n, n[0] * p[0] + n[1] * p[1]))
    return H + [((0, 0, 1), h), ((0, 0, -1), h)]
def g8_IV():
    hv = [F(1, 0), F(1, 1), F(0, 1), F(-1, 0), F(-1, -1), F(0, -1)]
    n = F(1, 0, 1); return polyF(_prismH_iv(hv, Fr(1, 2)) + [(tuple(-x for x in n), Fr(0))])

# ---- 8-V, 8-XXIX (exact_v_xxix.py: stretch k = 1/2) ----
_Bv = [F(Fr(1, 2), 0, 0), F(Fr(-1, 2), 0, 0), F(0, Fr(1, 2), Fr(1, 2)), F(0, Fr(1, 2), Fr(-1, 2)), F(0, Fr(-1, 2), Fr(1, 2)), F(0, Fr(-1, 2), Fr(-1, 2))]
def _stretch(p, k): s = k * sum(p); return tuple(x + s for x in p)
def g8_V(k=Fr(1, 2)): return hull_corners([_stretch(v, k) for v in _Bv])
def g8_XXIX(k=Fr(1, 2)):
    HB = hullH([_stretch(v, k) for v in _Bv]); n = F(1, 2, 0)
    nq = tuple(x - k / (1 + 3 * k) * sum(n) for x in n)
    return polyF(HB + [(tuple(-x for x in nq), Fr(0))])

# ---- 8-VI (exact_vi.py: rhombohedron a = (2,1,1), b = (1,2,1), c = (1,1,2), e1 = e2 = 1/3; lattice coords mapped to space) ----
def g8_VI(k=Fr(2), e1=Fr(1, 3), e2=Fr(1, 3)):
    one, zero = Fr(1), Fr(0)
    H = [((-one, zero, zero), zero), ((one, zero, zero), one), ((zero, -one, zero), zero), ((zero, one, zero), one),
         ((-2 * e1, zero, one), one), ((2 * e1, zero, one), 1 + 2 * e1), ((zero, -2 * e2, -one), zero), ((zero, 2 * e2, -one), 2 * e2)]
    a, b, c = (k, one, one), (one, k, one), (one, one, k)
    return [tuple(x[0] * a[i] + x[1] * b[i] + x[2] * c[i] for i in range(3)) for x in polyF(H)]

# ---- 8-VI-0 (exact_vi0_fusion.py, first parameter set: a 2, b 1, apexes 1/3 / 1/2 and 1/2 / 3/4) ----
def g8_VI_0():
    a, b, p1, h1, p2, h2 = Fr(2), Fr(1), Fr(1, 3), Fr(1, 2), Fr(1, 2), Fr(3, 4)
    base = [(x, y, Fr(0)) for x in (Fr(0), a) for y in (Fr(0), b)]
    T1 = base + [(x, p1 * b, -h1) for x in (Fr(0), a)]; T2 = base + [(p2 * a, y, h2) for y in (Fr(0), b)]
    return hull_corners(T1 + T2)

# ---- 8-VII-1, -2, -3 (exact_vii.py: capped cube with box length 1, 2, 1/2; plane y + z/3 = 0) ----
def _vii(ext, s=Fr(1, 3)):
    h = Fr(1, 2)
    H = Hs([((1, 0, 0), h + ext), ((0, 1, 0), h), ((0, -1, 0), h), ((0, 0, 1), h), ((0, 0, -1), h),
            ((-1, 1, 0), 0), ((-1, -1, 0), 0), ((-1, 0, 1), 0), ((-1, 0, -1), 0)])
    return polyF(H + [((Fr(0), Fr(-1), -s), Fr(0))])
def g8_VII_1(): return _vii(Fr(1))
def g8_VII_2(): return _vii(Fr(2))
def g8_VII_3(): return _vii(Fr(1, 2))

# ---- 8-VIII (exact_viii.py: TRD n.x <= 1, |n|^2 = 2; plane (0, -1/2, 1/2).x <= 0) ----
def g8_VIII():
    N = [p for p in set(itertools.permutations((1, -1, 0)))] + [p for p in set(itertools.permutations((-1, -1, 0)))]
    N += [tuple(Fr(x) - Fr(2 * sum(p), 3) for x in p) for p in set(itertools.permutations((-1, -1, 0)))]
    H = [(tuple(Fr(x) for x in n), Fr(1)) for n in N]
    return polyF(H + [(F(0, Fr(-1, 2), Fr(1, 2)), Fr(0))])

# ---- 8-IX (exact_ix.py: symmetric set a 1, b 3/2, T = B = 2, p = p' = 1/3, q = q' = 1/5; half x <= 0) ----
def _cell12(a, b, T, B, p, q, pp, qq):
    H = [((1, 0, 0), a), ((-1, 0, 0), a), ((0, 1, 0), b), ((0, -1, 0), b)]
    H += [((sx * p, sy * q, 1), T) for sx in (1, -1) for sy in (1, -1)]
    H += [((sx * pp, sy * qq, -1), B) for sx in (1, -1) for sy in (1, -1)]
    return Hs(H)
def g8_IX(): return polyF(_cell12(1, Fr(3, 2), 2, 2, Fr(1, 3), Fr(1, 5), Fr(1, 3), Fr(1, 5)) + Hs([((1, 0, 0), 0)]))

# ---- 8-X, 8-XI (exact_tod.py: the octagon-ten z <= 1/2 halved by x - y/2 <= 0, resp. x - y <= 0) ----
def _octten():
    h = Fr(1, 2)
    P = [F(1, 0, 0), F(-1, 0, 0), F(0, h, 0), F(0, -h, 0), F(0, 1, 1), F(0, -1, 1), F(h, 0, 1), F(-h, 0, 1)]
    return hullH(P) + [(F(0, 0, 1), h)]
def g8_X(): return polyF(_octten() + [(F(1, Fr(-1, 2), 0), Fr(0))])
def g8_XI(): return polyF(_octten() + [(F(1, -1, 0), Fr(0))])

# ---- 8-XII, 8-XXXV (exact_pencil.py: pencil cube; quarter x <= 0, y <= 0; half (0, 1, -1).x <= 0) ----
def _pencil():
    H = [((1, 0, 0), 1), ((-1, 0, 0), 1), ((0, 1, 0), 1), ((0, -1, 0), 1)]
    H += [((sx, 0, 1), 2) for sx in (1, -1)] + [((0, sy, 1), 2) for sy in (1, -1)] + [((sx, 0, -1), 2) for sx in (1, -1)] + [((0, sy, -1), 2) for sy in (1, -1)]
    return Hs(H)
def g8_XII(): return polyF(_pencil() + Hs([((1, 0, 0), 0), ((0, 1, 0), 0)]))
def g8_XXXV(): return polyF(_pencil() + Hs([((0, 1, -1), 0)]))

# ---- exact_parts.py: RD, truncated octahedron, square honeycomb cell (H = t = 1/2); the first part of each check ----
_h = Fr(1, 2); _t = Fr(1, 2)
_RD = [((sx, sy, 0), 2) for sx in (1, -1) for sy in (1, -1)] + [((sx, 0, sz), 2) for sx in (1, -1) for sz in (1, -1)] + [((0, sy, sz), 2) for sy in (1, -1) for sz in (1, -1)]
_TO = [((s * (i == 0), s * (i == 1), s * (i == 2)), 2) for i in range(3) for s in (1, -1)] + [((a, b, c), 3) for a in (1, -1) for b in (1, -1) for c in (1, -1)]
_SQ = [((1, 0, 0), 1), ((-1, 0, 0), 1), ((0, 1, 0), 1), ((0, -1, 0), 1)] + [((sx * _t, sy * _t, sz), _h + 2 * _t) for sx in (1, -1) for sy in (1, -1) for sz in (1, -1)]
def g8_XIII(): return first_part(_RD, [(0, 0, 1), (3, 1, 0)])
def g8_XV(): return first_part(_SQ, [(1, -1, 0), (-1, -1, 2)])
def g8_XVI(): return first_part(_SQ, [(1, -1, 0), (1, 1, 1)])
def g8_XVII(): return first_part(_SQ, [(0, 1, 0), (3, 0, -4)])
def g8_XVIII(): return first_part(_TO, [(1, 2, -1), (-1, 1, -2), (-2, -1, -1)])
def g8_XIX(): return first_part(_TO, [(0, 1, -1), (-1, 0, -1), (-1, -1, 0)])
def g8_XXVII(): return first_part(_TO, [(-3, -1, -2), (-2, -3, 1), (1, -2, 3)])

# ---- 8-XXXI (exact_wedges.py: half-planes from (1, -1, 0) about (1, 1, 1), first wedge, x + y + z >= 0) ----
def g8_XXXI():
    ax = (1, 1, 1); start = (1, -1, 0)
    dirs = [start, (start[2], start[0], start[1]), (start[1], start[2], start[0])]
    u, v = dirs[0], dirs[1]; na, nb = cross(ax, u), cross(v, ax)
    if XP['dot'](na, v) < 0: na, nb = cross(u, ax), cross(ax, v)
    H = _TO + [(tuple(-x for x in na), 0), (tuple(-x for x in nb), 0), (tuple(-x for x in ax), 0)]
    return polyF(H)

# ---- 8-XIV (exact_xiv.py: up piece of 13-III at h = 2, k = 1; half-planes at 90 degrees + 120, + 240) ----
_XIV = None
def g8_XIV():
    global _XIV
    if _XIV is None:
        p = os.path.join(HERE, 'exact_xiv.py'); src = open(p).read(); _XIV = {'__file__': p, '__name__': 'cat_xiv'}
        exec(src[:src.index('allok = True; area')], _XIV)
    g = _XIV; q = g['q']; Z = g['Z']          # exact_xiv.py has its own copy of the class Q3
    Vu, Fu, Hu = g['piece']((Z, Z), g['C'] + g['A'], g['B'] + g['C'], q(1), q(2), True)
    H3 = g['H3']; rot = lambda p: (-p[0] / 2 - H3 * p[1], H3 * p[0] - p[1] / 2)     # exact_xiv.py's 120-degree turn
    w0 = (Z, q(1)); w1 = rot(w0)
    return g['polytope'](Hu + [((w0[1], -w0[0], Z), Z), ((-w1[1], w1[0], Z), Z)])

# ---- 8-XX (exact_xx.py: equal caps, c 3/2, g 1/2, T = B = 2, k = k' = 1/3; half x <= 0) ----
def g8_XX(c=Fr(3, 2), g=Fr(1, 2), T=Fr(2), B=Fr(2), k=Fr(1, 3), kk=Fr(1, 3)):
    A = (0, (c * c - g * g) / 4); K = [(-c, Fr(1)), (c, Fr(1)), (g, Fr(-1)), (-g, Fr(-1))]
    H = [((0, 1, 0), Fr(1)), ((0, -1, 0), Fr(1))]
    for P, Qp in [(K[0], K[3]), (K[1], K[2])]:
        n = (Qp[1] - P[1], -(Qp[0] - P[0]), 0); d = n[0] * P[0] + n[1] * P[1]
        if 0 > d: n, d = tuple(-x for x in n), -d
        H.append((n, d))
    for Kp in K:
        w = (A[0] - Kp[0], A[1] - Kp[1]); kd = w[0] * Kp[0] + w[1] * Kp[1]
        H.append(((-k * w[0], -k * w[1], 1), T - k * kd)); H.append(((-kk * w[0], -kk * w[1], -1), B - kk * kd))
    return polyF(Hs(H) + Hs([((1, 0, 0), 0)]))

# ---- the pinwheels (Part III): 7-XXVII (exact_slice24.py / exact_join21.py), 7-XXVIII, 7-XXIX (exact_slice25_26.py) ----
def _p27(f): return [F(1 - f, f, -1), F(f, f - 1, -1), F(0, 0, 0), F(1, 0, 0), F(1 - f, -f, 1), F(1, 0, -1), F(0, 0, -1)]
def _pin(n, f): return _p27(f) if n == 4 else Q['corners'](Q3(f), n)
def _join(n, f=Fr(1, 4), H1=Fr(1, 2), H2=Fr(1), t=None):
    """exact_join21.py / exact_join22_23.py: L = ordinary piece turned (quad on top), U = mirrored piece above; with a prism of height
    t over the quad inserted (U moved up by t) for the -1 forms; corners of the hull"""
    P = _pin(n, f)
    L = [(x, -y, -z * H1 - H1) for x, y, z in P]; U = [(x, -y, z * H2 + H2) for x, y, z in P]
    if t is not None: U = [(x, y, z + t) for x, y, z in U]
    if n == 4: return hull_corners(L + U)
    return polyQ(Q['hull_H'](L + U))
def g8_XXI(): return _join(4)
def g8_XXII(): return _join(6)
def g8_XXIII(): return _join(3)
def g8_XXI_1(): return _join(4, t=Fr(1, 3))
def g8_XXII_1(): return _join(6, t=Fr(1, 3))
def g8_XXIII_1(): return _join(3, t=Fr(1, 3))
def _slice(n, f=Fr(1, 4), h=Fr(1, 2)):
    P = _pin(n, f)
    if n == 4: return polyF(hullH(P) + [(F(0, 0, 1), h), (F(0, 0, -1), h)])
    return polyQ(Q['hull_H'](P) + [((Z, Z, Q3(1)), Q3(h)), ((Z, Z, Q3(-1)), Q3(h))])
def g8_XXIV(): return _slice(4)
def g8_XXV(): return _slice(6)
def g8_XXVI(): return _slice(3)

# ---- 8-XXVII-0 (exact_xxvii0.py: 7-XXIX, f = 1/4, cut by the regular hexagon of inradius 1/2, bottom prism removed) ----
def g8_XXVII_0(f=Fr(1, 4)):
    hexH = [((Q3(1), Z, Z), Q3(Fr(1, 2))), ((Q3(Fr(-1, 2)), R3, Z), Q3(Fr(1, 2))), ((Q3(Fr(-1, 2)), -R3, Z), Q3(Fr(1, 2)))]
    H27 = Q['hull_H'](Q['corners'](Q3(f), 3)) + hexH; V = polyQ(H27)
    zs = sorted({v[2] for v in V}, key=float)
    return polyQ(H27 + [((Z, Z, Q3(-1)), -zs[1])])

# ---- 8-XXVIII (exact_xxviii.py: Part III's symmetric pentagonal prism type 2, height 8; half z - 4 <= 5/2 x) ----
def g8_XXVIII():
    P, h = [(1, -7), (-1, -7), (-4, -3), (0, 0), (4, -3)], 8
    H = [(F(0, 0, 1), Fr(h)), (F(0, 0, -1), Fr(0))]
    cx = sum(p[0] for p in P) / Fr(5); cy = sum(p[1] for p in P) / Fr(5)
    for i in range(5):
        (x1, y1), (x2, y2) = P[i], P[(i + 1) % 5]
        nn = (Fr(y2 - y1), Fr(x1 - x2), Fr(0)); d = nn[0] * x1 + nn[1] * y1
        if nn[0] * cx + nn[1] * cy > d: nn, d = tuple(-x for x in nn), -d
        H.append((nn, d))
    k = Fr(5, 2); return polyF(H + [((-k, Fr(0), Fr(1)), Fr(h, 2))])

# ---- 16-I divisions (exact_16i.py): 8-XXXII (third of the nine-faced part, t = 0), 8-XXXIII, 8-XXXIV (halves of the 11-faced half) ----
def _H16():
    C = [(3, 3, 3), (3, -3, -3), (-3, 3, -3), (-3, -3, 3)]; pts = []
    for i, a in enumerate(C):
        for j, b in enumerate(C):
            if i != j: pts.append(tuple(Fr(a[k]) + Fr(b[k] - a[k], 3) for k in range(3)))
        pts.append(tuple(Fr(2 * a[k], 3) for k in range(3)))
    return hullH(pts)
def g8_XXXII(t=Fr(0)):
    c = F(1, 1, 1); others = [F(1, -1, -1), F(-1, 1, -1), F(-1, -1, 1)]
    H9 = _H16() + [(tuple(o[k] - c[k] for k in range(3)), Fr(0)) for o in others]
    u, w = F(1, -1, 0), F(1, 1, -2); rot3 = lambda v: (v[1], v[2], v[0])
    d = tuple(u[k] + t * w[k] for k in range(3)); d2 = rot3(d)
    n1 = cross(c, d); n2 = cross(d2, c)
    if XP['dot'](n1, d2) < 0: n1, n2 = tuple(-x for x in n1), tuple(-x for x in n2)
    return polyF(H9 + [(tuple(-x for x in n1), Fr(0)), (tuple(-x for x in n2), Fr(0))])
def _H11(): return _H16() + [(F(-1, 0, 0), Fr(0))]
def g8_XXXIII(): return polyF(_H11() + [(F(0, 1, 1), Fr(0))])
def g8_XXXIV(): return polyF(_H11() + [(F(0, 1, 0), Fr(0))])

# gallery order (Goldberg's table), with the function of each symbol
CAT = [('8-I', g8_I), ('8-II', g8_II), ('8-III', g8_III), ('8-I-s', g8_I_s), ('8-I-s-0', g8_I_s_0), ('8-I-1', g8_I_1), ('8-I-2', g8_I_2),
       ('8-I-1-0', g8_I_1_0), ('8-IV', g8_IV), ('8-V', g8_V), ('8-VI', g8_VI), ('8-VI-0', g8_VI_0), ('8-VII-1', g8_VII_1),
       ('8-VII-2', g8_VII_2), ('8-VII-3', g8_VII_3), ('8-VIII', g8_VIII), ('8-IX', g8_IX), ('8-X', g8_X), ('8-XI', g8_XI),
       ('8-XII', g8_XII), ('8-XIII', g8_XIII), ('8-XIV', g8_XIV), ('8-XV', g8_XV), ('8-XVI', g8_XVI), ('8-XVII', g8_XVII),
       ('8-XVIII', g8_XVIII), ('8-XIX', g8_XIX), ('8-XXXI', g8_XXXI), ('8-XX', g8_XX), ('8-XXI', g8_XXI), ('8-XXII', g8_XXII),
       ('8-XXIII', g8_XXIII), ('8-XXI-1', g8_XXI_1), ('8-XXII-1', g8_XXII_1), ('8-XXIII-1', g8_XXIII_1), ('8-XXIV', g8_XXIV),
       ('8-XXV', g8_XXV), ('8-XXVI', g8_XXVI), ('8-XXVII', g8_XXVII), ('8-XXVII-0', g8_XXVII_0), ('8-XXVIII', g8_XXVIII),
       ('8-XXIX', g8_XXIX), ('8-XXXII', g8_XXXII), ('8-XXXIII', g8_XXXIII), ('8-XXXIV', g8_XXXIV), ('8-XXXV', g8_XXXV)]
# the member of each (for the report and the card note)
MEMBER = {'8-I': 'type-1 hexagon (0,0),(3,0),(4,1),(4,3),(1,3),(-1,2), height 2', '8-II': 'type-2 hexagon (0,0),(1,0),(2,1),(3,3),(3,4),(1,3), height 2',
          '8-III': 'type-3 hexagon from A (0,0), B (2,-1), D (4,2), height 2', '8-I-s': 'j = 3, t = 1, d = d* + 1/4', '8-I-s-0': 'j = 3, t = 1, d = d*',
          '8-I-1': 'j = 1, t = 1, d = d* + 1/4', '8-I-2': 'j = 2, t = 1, d = d* + 1/4', '8-I-1-0': 'j = 1, t = 1, d = d*',
          '8-IV': 'affine-regular hexagon, h 1/2, plane x + z = 0', '8-V': 'stretch k = 1/2', '8-VI': 'k = 2, e1 = e2 = 1/3',
          '8-VI-0': 'a 2, b 1, apexes 1/3, 1/2 and 1/2, 3/4', '8-VII-1': 'box 1, plane y + z/3 = 0', '8-VII-2': 'box 2, plane y + z/3 = 0',
          '8-VII-3': 'box 1/2, plane y + z/3 = 0', '8-VIII': 'plane y = z', '8-IX': 'a 1, b 3/2, T = B = 2, p 1/3, q 1/5; x = 0',
          '8-X': 'octagon-ten, plane x = y/2', '8-XI': 'octagon-ten, plane x = y', '8-XII': 'planes x = 0, y = 0', '8-XIII': 'planes z = 0, 3x + y = 0',
          '8-XIV': 'h 2, k 1, half-planes at 90 deg', '8-XV': 'H = t = 1/2', '8-XVI': 'H = t = 1/2', '8-XVII': 'H = t = 1/2',
          '8-XVIII': 'TO sixth', '8-XIX': 'TO sixth', '8-XXXI': 'TO wedge from (1,-1,0), halved', '8-XX': 'c 3/2, g 1/2, T = B = 2, k = k\' = 1/3; x = 0',
          '8-XXI': 'f 1/4, H1 1/2, H2 1', '8-XXII': 'f 1/4, H1 1/2, H2 1', '8-XXIII': 'f 1/4, H1 1/2, H2 1',
          '8-XXI-1': 'f 1/4, H1 1/2, H2 1, t 1/3', '8-XXII-1': 'f 1/4, H1 1/2, H2 1, t 1/3', '8-XXIII-1': 'f 1/4, H1 1/2, H2 1, t 1/3',
          '8-XXIV': 'f 1/4, h 1/2', '8-XXV': 'f 1/4, h 1/2', '8-XXVI': 'f 1/4, h 1/2', '8-XXVII': 'TO sixth', '8-XXVII-0': 'f 1/4 (p = 1/5)',
          '8-XXVIII': 'type-2 pentagonal prism, k 5/2', '8-XXIX': 'stretch k = 1/2, plane x + 2y = 0 (stretched)', '8-XXXII': 't = 0',
          '8-XXXIII': 'plane y = -z', '8-XXXIV': 'plane y = 0', '8-XXXV': 'plane y = z'}
