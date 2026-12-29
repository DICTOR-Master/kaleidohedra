"""Exact solids, symmetry groups and convex hulls for the stretch study.

Solids: the 5 Platonic and 13 Archimedean solids from standard coordinates in Q, Q(sqrt2), Q(phi), Q(t) (snub cube);
the snub dodecahedron from an exact point of Q(xi) (found by sd_find.py, verified exactly here like every other solid).
Every solid is checked exactly after construction: all hull edges of one squared length, every face a regular polygon
(equal sides and equal skip-one diagonals), expected vertex and face counts.

exact_hull(points): float hull (scipy) only PROPOSES faces (one exact plane per float hull triangle, 30 Dec); each face is then
verified exactly: its corners are the points with exact value zero on the exact plane, every other point lies strictly inside
(certified sign), collinear points dropped exactly, every edge in exactly two faces with opposite orientation, Euler V - E + F = 2.
"""
import itertools, json, os
from fractions import Fraction as Fr
import numpy as np
from scipy.spatial import ConvexHull
from nf import *

HERE = os.path.dirname(os.path.abspath(__file__))
FIELDS = make_fields()


def perms_even(v):
    return [(v[0], v[1], v[2]), (v[1], v[2], v[0]), (v[2], v[0], v[1])]


def perms_odd(v):
    return [(v[1], v[0], v[2]), (v[0], v[2], v[1]), (v[2], v[1], v[0])]


def all_signs(v):
    out = []
    for sg in itertools.product([1, -1], repeat=3):
        out.append(tuple(x * s for x, s in zip(v, sg)))
    return out


def dedupe(pts):
    seen, out = set(), []
    for p in pts:
        k = vkey(p)
        if k not in seen:
            seen.add(k)
            out.append(p)
    return out


def solids():
    """name -> dict(field, verts, expected (V, {n: count}), kind)"""
    Q, S2, PH, TR = FIELDS['Q'], FIELDS['Q(sqrt2)'], FIELDS['Q(phi)'], FIELDS['Q(t)']
    q = Q.c
    s = S2.g
    p = PH.g
    out = {}

    def add(name, F, pts, V, faces, kind, abbr):
        out[name] = dict(field=F, verts=dedupe(pts), expV=V, expF=faces, kind=kind, abbr=abbr)

    one = lambda F: F.one
    # Platonic
    add('tetrahedron', Q, [tuple(q(x) for x in v) for v in [(1, 1, 1), (1, -1, -1), (-1, 1, -1), (-1, -1, 1)]], 4, {3: 4}, 'Platonic', 'T')
    add('cube', Q, [tuple(q(x) for x in v) for v in itertools.product([1, -1], repeat=3)], 8, {4: 6}, 'Platonic', 'C')
    add('octahedron', Q, [tuple(q(x) for x in v) for v in [(1, 0, 0), (-1, 0, 0), (0, 1, 0), (0, -1, 0), (0, 0, 1), (0, 0, -1)]], 6, {3: 8}, 'Platonic', 'O')
    z, o = PH.zero, PH.one
    ico = []
    for v in all_signs((z, o, p)):
        ico += perms_even(v)
    add('icosahedron', PH, ico, 12, {3: 20}, 'Platonic', 'I')
    ip = p - 1  # 1/phi
    dod = [tuple(PH.c(x) for x in v) for v in itertools.product([1, -1], repeat=3)]
    for v in all_signs((z, ip, p)):
        dod += perms_even(v)
    add('dodecahedron', PH, dod, 20, {5: 12}, 'Platonic', 'D')
    # Archimedean, tetrahedral / octahedral
    tt = []
    for v in itertools.permutations((3, 1, 1)):
        for sg in itertools.product([1, -1], repeat=3):
            if sg.count(-1) % 2 == 0:
                tt.append(tuple(q(a * b) for a, b in zip(v, sg)))
    add('truncated tetrahedron', Q, tt, 12, {3: 4, 6: 4}, 'Archimedean', 'TT')
    co = []
    for v in set(itertools.permutations((1, 1, 0))):
        co += [tuple(q(x) for x in w) for w in all_signs(v)]
    add('cuboctahedron', Q, co, 12, {3: 8, 4: 6}, 'Archimedean', 'CO')
    xi_ = s - 1
    tc = []
    for v in itertools.permutations((xi_, S2.one, S2.one)):
        tc += all_signs(v)
    add('truncated cube', S2, tc, 24, {3: 8, 8: 6}, 'Archimedean', 'TC')
    to = []
    for v in itertools.permutations((0, 1, 2)):
        to += [tuple(q(x) for x in w) for w in all_signs(v)]
    add('truncated octahedron', Q, to, 24, {4: 6, 6: 8}, 'Archimedean', 'TO')
    rco = []
    for v in itertools.permutations((S2.one, S2.one, 1 + s)):
        rco += all_signs(v)
    add('rhombicuboctahedron', S2, rco, 24, {3: 8, 4: 18}, 'Archimedean', 'RCO')
    tco = []
    for v in itertools.permutations((S2.one, 1 + s, 1 + 2 * s)):
        tco += all_signs(v)
    add('truncated cuboctahedron', S2, tco, 48, {4: 12, 6: 8, 8: 6}, 'Archimedean', 'TCO')
    t = TR.g
    it = t * t - t - 1  # 1/t
    sc = []
    base = (TR.one, it, t)
    for w in perms_even(base):
        for sg in itertools.product([1, -1], repeat=3):
            if sg.count(1) % 2 == 0:
                sc.append(tuple(x * c for x, c in zip(w, sg)))
    for w in perms_odd(base):
        for sg in itertools.product([1, -1], repeat=3):
            if sg.count(1) % 2 == 1:
                sc.append(tuple(x * c for x, c in zip(w, sg)))
    add('snub cube', TR, sc, 24, {3: 32, 4: 6}, 'Archimedean', 'SC')
    # icosahedral
    h = Fr(1, 2)
    idd = []
    for v in all_signs((z, z, p)):
        idd += perms_even(v)
    for v in all_signs((PH.c(h), p * h, (p + 1) * h)):
        idd += perms_even(v)
    add('icosidodecahedron', PH, idd, 30, {3: 20, 5: 12}, 'Archimedean', 'ID')
    ti = []
    for b in [(z, o, 3 * p), (o, 2 + p, 2 * p), (p, PH.c(2), 2 * p + 1)]:  # phi^3 = 2 phi + 1
        for v in all_signs(b):
            ti += perms_even(v)
    add('truncated icosahedron', PH, ti, 60, {5: 12, 6: 20}, 'Archimedean', 'TI')
    td = []
    for b in [(z, ip, 2 + p), (ip, p, 2 * p), (p, PH.c(2), p + 1)]:
        for v in all_signs(b):
            td += perms_even(v)
    add('truncated dodecahedron', PH, td, 60, {3: 20, 10: 12}, 'Archimedean', 'TD')
    rid = []
    for b in [(o, o, 2 * p + 1), (p + 1, p, 2 * p), (2 + p, z, p + 1)]:
        for v in all_signs(b):
            rid += perms_even(v)
    add('rhombicosidodecahedron', PH, rid, 60, {3: 20, 4: 30, 5: 12}, 'Archimedean', 'RID')
    tid = []
    for b in [(ip, ip, 3 + p), (2 * ip, p, 1 + 2 * p), (ip, p + 1, 3 * p - 1), (2 * p - 1, PH.c(2), 2 + p), (p, PH.c(3), 2 * p)]:
        for v in all_signs(b):
            tid += perms_even(v)
    add('truncated icosidodecahedron', PH, tid, 120, {4: 30, 6: 20, 10: 12}, 'Archimedean', 'TID')
    # snub dodecahedron: orbit of an exact point under the rotation group (sd_find.py)
    XI = FIELDS['Q(xi)']
    fn = os.path.join(HERE, '..', 'results', 'sd_point.json')
    if os.path.exists(fn):
        pt = json.load(open(fn))['point']
        P0 = tuple(XI.from_poly([Fr(c) for c in co_]) for co_ in pt)
        rots = [g for g in ico_group(XI) if det3(g) == XI.one]
        sd = dedupe([matvec(g, P0) for g in rots])
        add('snub dodecahedron', XI, sd, 60, {3: 80, 5: 12}, 'Archimedean', 'SD')
    # standard coordinate lists come in two icosahedral frames (y <-> z swapped); put every Q(phi) solid in the frame of
    # ico_group (5-fold axes along (0, +-1, +-phi)); the full group of order 120 is then required
    for name, sol in out.items():
        if sol['field'].name == 'Q(phi)' and len(sym_group(sol)) != 120:
            sol['verts'] = [(v[0], v[2], v[1]) for v in sol['verts']]
            assert len(sym_group(sol)) == 120, name
    return out


# ---- groups ----------------------------------------------------------------------------------------------------
def signed_perms(F):
    out = []
    for pm in itertools.permutations(range(3)):
        for sg in itertools.product([1, -1], repeat=3):
            M = [[F.zero] * 3 for _ in range(3)]
            for i in range(3):
                M[i][pm[i]] = F.c(sg[i])
            out.append(tuple(tuple(r) for r in M))
    return out


def ico_group(F):
    """I_h (120 matrices) in the frame where the 2-fold axes are the coordinate axes. F = Q(phi) or Q(xi)."""
    if F.name == 'Q(phi)':
        p = F.g
    else:  # Q(xi): phi = xi^3 - 2 xi
        x = F.g
        p = x * x * x - 2 * x
    h = Fr(1, 2)
    ip = p - 1
    R5 = ((F.c(h), -p * h, ip * h), (p * h, ip * h, F.c(-h)), (ip * h, F.c(h), p * h))
    # conjugate by the y<->z swap: puts the 5-fold axes along (0, +-1, +-phi) and cyclic images (the icosahedron frame used here)
    R5 = tuple(tuple(R5[[0, 2, 1][i]][[0, 2, 1][j]] for j in range(3)) for i in range(3))
    if det3(R5) != F.one:
        R5 = tuple(tuple(-x for x in r) for r in R5)
    z, o = F.zero, F.one
    gens = [R5, ((z, z, o), (o, z, z), (z, o, z)), ((-o, z, z), (z, -o, z), (z, z, o)), ((-o, z, z), (z, -o, z), (z, z, -o))]
    I3 = ((o, z, z), (z, o, z), (z, z, o))
    G = {mkey(I3): I3}
    frontier = [I3]
    while frontier:
        nxt = []
        for A in frontier:
            for B in gens:
                C = matmul(A, B)
                k = mkey(C)
                if k not in G:
                    G[k] = C
                    nxt.append(C)
                    assert len(G) <= 120, 'icosahedral group too large: generator not a symmetry'
        frontier = nxt
    assert len(G) == 120
    return list(G.values())


def sym_group(sol):
    F = sol['field']
    cand = ico_group(F) if F.name in ('Q(phi)', 'Q(xi)') else signed_perms(F)
    keys = set(vkey(v) for v in sol['verts'])
    G = [g for g in cand if all(vkey(matvec(g, v)) in keys for v in sol['verts'])]
    return G


# ---- exact convex hull -----------------------------------------------------------------------------------------
# 30 Dec 2026 (fault: SD family 10, arc class 15): the earlier version grouped the float hull's facets by their float normal
# rounded to 6 digits and took as a face's corners every point within 1e-6 of the float plane.  Two distinct faces meeting at a
# dihedral angle within ~1e-6 of 180 degrees (a sample point 0.06 degrees from a wall) were merged into one proposed face, and the
# exact test then refused it ("face corner off its exact plane").  Now no tolerance decides anything: each face plane is the
# exact plane through the three corners of one float hull triangle, and its corners are the points with an exact zero value.
# Signs: a value is first evaluated from the points' numerical values with an explicit error bound (the bound nf.El.sign uses,
# 10^-85 per term, accepted only above 10^6 times the bound); a value not certified that way is computed exactly in the field
# (exact zero test, else nf's certified sign).  This only avoids exact multiplications for values that are clearly nonzero.
_MARGIN = mp.mpf(10) ** 6
_TERM = mp.mpf(10) ** -85


def _ap(x):
    """(value, error bound) of a field element, the bound of nf.El.sign: sum |c_k| |g^k| * 10^-85."""
    if x.is_zero():
        return (mp.mpf(0), mp.mpf(0))
    return (x.val(), sum(abs(mp.mpf(a.numerator) / a.denominator) * abs(p) for a, p in zip(x.c, x.F.pw)) * _TERM)


def _apv(v):
    return [_ap(x) for x in v]


def _csign(NA, DA, exact):
    """sign of sum_j N_j D_j: certified from (value, bound) pairs if possible, else exact() (field arithmetic)."""
    v = e = mp.mpf(0)
    for (nv, ne), (dv, de) in zip(NA, DA):
        v += nv * dv
        e += abs(nv) * de + abs(dv) * ne + ne * de
    if abs(v) > e * _MARGIN:
        return 1 if v > 0 else -1
    return exact().sign()


def _dsub(A1, A2):
    return [(x[0] - y[0], x[1] + y[1]) for x, y in zip(A1, A2)]


def exact_hull(pts):
    """pts: list of exact 3-vectors (distinct). Returns dict(faces=[ordered index lists, outward], normals, edges, verts)."""
    F = pts[0][0].F
    n = len(pts)
    X = np.array([vfloat(p) for p in pts])
    h = ConvexHull(X)
    A = [_apv(p) for p in pts]
    cen = tuple(sum((p[k] for p in pts), F.zero) / n for k in range(3))
    cenA = _apv(cen)
    faces, normals, onsets = [], [], []
    for simplex in h.simplices:     # each float hull triangle PROPOSES a face plane: the exact plane through its corners
        tri = [int(t) for t in simplex]
        if any(set(tri) <= s for s in onsets):   # three corners of a face already found: same plane
            continue
        ia = tri[0]
        a = pts[ia]
        N = cross(vsub(pts[tri[1]], a), vsub(pts[tri[2]], a))
        assert not vzero(N), 'degenerate hull triangle'
        NA = _apv(N)
        sgn = _csign(NA, _dsub(cenA, A[ia]), lambda: dot(N, vsub(cen, a)))
        assert sgn != 0
        if sgn > 0:  # want outward: centroid on the negative side
            N = vneg(N)
            NA = _apv(N)
        # exact verification against every point: on the plane (exact zero) or strictly inside
        sv = [0 if i in tri else _csign(NA, _dsub(A[i], A[ia]), lambda i=i: dot(N, vsub(pts[i], a))) for i in range(n)]
        assert all(s <= 0 for s in sv), 'point not strictly inside a face plane'
        on = [i for i in range(n) if sv[i] == 0]
        # extreme points of the face, ordered by a float 2D hull (proposal: drops interior and collinear points), then checked exactly
        nn = np.array(vfloat(N))
        nn /= np.linalg.norm(nn)
        c = X[on].mean(axis=0)
        e1 = X[on[0]] - c
        e1 /= np.linalg.norm(e1)
        e2 = np.cross(nn, e1)
        Y2 = np.array([[(X[i] - c) @ e1, (X[i] - c) @ e2] for i in on])
        h2 = ConvexHull(Y2)
        cyc = [on[k] for k in h2.vertices]  # counter-clockwise about the outward normal
        k = len(cyc)

        def turn(i0, i1, i2):
            u, w = vsub(pts[i1], pts[i0]), vsub(pts[i2], pts[i1])
            UA, WA = _dsub(A[i1], A[i0]), _dsub(A[i2], A[i1])
            CA = [(UA[1][0] * WA[2][0] - UA[2][0] * WA[1][0], abs(UA[1][0]) * WA[2][1] + abs(WA[2][0]) * UA[1][1] + UA[1][1] * WA[2][1]
                   + abs(UA[2][0]) * WA[1][1] + abs(WA[1][0]) * UA[2][1] + UA[2][1] * WA[1][1]),
                  (UA[2][0] * WA[0][0] - UA[0][0] * WA[2][0], abs(UA[2][0]) * WA[0][1] + abs(WA[0][0]) * UA[2][1] + UA[2][1] * WA[0][1]
                   + abs(UA[0][0]) * WA[2][1] + abs(WA[2][0]) * UA[0][1] + UA[0][1] * WA[2][1]),
                  (UA[0][0] * WA[1][0] - UA[1][0] * WA[0][0], abs(UA[0][0]) * WA[1][1] + abs(WA[1][0]) * UA[0][1] + UA[0][1] * WA[1][1]
                   + abs(UA[1][0]) * WA[0][1] + abs(WA[0][0]) * UA[1][1] + UA[1][1] * WA[0][1])]
            return _csign(NA, CA, lambda: dot(N, cross(u, w)))
        for j in range(k):  # strictly convex, counter-clockwise about the outward normal
            assert turn(cyc[j], cyc[(j + 1) % k], cyc[(j + 2) % k]) > 0
        for i in on:  # every other point of the plane inside the polygon or on its boundary
            if i not in cyc:
                for j in range(k):
                    assert turn(cyc[j], cyc[(j + 1) % k], i) >= 0
        onsets.append(set(on))
        faces.append(cyc)
        normals.append(N)
    # edges: each directed edge once, reversed once
    de = {}
    for fi, f in enumerate(faces):
        for j in range(len(f)):
            e = (f[j], f[(j + 1) % len(f)])
            assert e not in de, 'directed edge twice'
            de[e] = fi
    edges = []
    for (i, j), fi in de.items():
        assert (j, i) in de, 'edge in one face only'
        if i < j:
            edges.append((i, j, fi, de[(j, i)]))
    verts = sorted(set(i for f in faces for i in f))
    assert len(verts) - len(edges) + len(faces) == 2, 'Euler fails'
    return dict(faces=faces, normals=normals, edges=edges, verts=verts)


def check_solid(name, sol):
    """exact: one edge length, all faces regular, expected counts."""
    pts = sol['verts']
    H = exact_hull(pts)
    assert len(H['verts']) == len(pts) == sol['expV'], (name, len(H['verts']), len(pts))
    L = None
    for i, j, _, _ in H['edges']:
        d = vsub(pts[i], pts[j])
        l2 = dot(d, d)
        if L is None:
            L = l2
        assert l2 == L, (name, 'unequal edges')
    cnt = {}
    for f in H['faces']:
        k = len(f)
        cnt[k] = cnt.get(k, 0) + 1
        D = None
        for j in range(k):  # skip-one diagonals equal -> equilateral convex polygon is regular
            d = vsub(pts[f[j]], pts[f[(j + 2) % k]])
            dd = dot(d, d)
            if D is None:
                D = dd
            assert dd == D, (name, 'face not regular')
    assert cnt == sol['expF'], (name, cnt)
    sol['hull'] = H
    sol['e2'] = L
    return H
