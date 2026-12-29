"""Three caps and four caps on the Platonic and Archimedean solids (Concordance gap #49, open question 1; 29 Dec 2026).

Definition used (#49, section 5 and its Corollary): put a copy of the solid P (edge e) at each corner of an equilateral
triangle (three caps) or of a regular tetrahedron (four caps) of side e and wrap them together:
    S = hull( union of P + k_i ) = P (+) K   (Minkowski sum; K the triangle or tetrahedron with corners k_i).
The position of K relative to P is free in #49 (the cube directions for the dodecahedron, "turned the other way" for the
tetrahedron).  Here every SYMMETRIC position is taken: a position of K is listed when the symmetries of P that also keep
K (up to a shift) fix that position among finitely many, i.e. when they contain two elements with different axes
(rotation axis, or mirror normal).  Such a group contains D3, C3v or C2v (triangle; subgroups of D3h) or D2, C3v or C2v
(tetrahedron; subgroups of Td), so the positions are built from those three constructions each, over every axis and
mirror of P, and classes are taken under the full symmetry group of P.  #49's own position (K a face of, or the whole of,
the tetrahedron inscribed in the cube whose face centres are the three perpendicular 2-fold axes) is added for every
solid; for the icosahedral solids and the snubs its triangle is NOT fixed by symmetry and is marked so.

Exactness.
 * K has exact corners in the field of P or in a quadratic extension (nfext.py); each K is checked exactly to be regular.
 * Face structure: exact for P (+) qK with q > 0 rational near e/side(K).  As for the stretches, the face structure of
   P (+) lambda K is the same for every lambda > 0 (normal fan = common refinement of the two fans), so it is that of the
   true caps (lambda = e/side).  A float hull at the true lambda is compared as a cross-check only.
 * Every face is read exactly as F_P(n) + F_K(n) (the faces of P and K with outward normal n): a face of P, a face of K
   (a cap triangle), a parallelogram edge + edge (a rhombus at the true size, cos^2 exact, a square iff perpendicular), or
   a face of one widened by an edge or a face of the other.
 * Every edge is classified exactly: an edge of P (length e), an edge of K (e), or the two merged (parallel, 2e).
 * Regular faces, exact at the true size without leaving the field: a face is regular iff none of its sides is merged and
   all its turning cosines agree; a cosine between an edge of P and an edge of K is compared through its exact square
   (d.k)^2 / (e^2 s^2) and its sign.
 * Symmetry: the subgroup of Sym(P) keeping K, exact; the full symmetry of the true solid is counted numerically.
 * Known solids: regular-faced results are matched against the app's reference corners (92 Johnson, Platonic,
   Archimedean, prisms, antiprisms: face counts, then sorted distances; the reference corners are floats).
usage: python caps.py OUTDIR ABBR [ABBR ...]   (one json + log per solid in OUTDIR/caps/;  ABBR = CTRL runs the
       controls that need their own computation)
"""
import sys, os, json, math, itertools, time
from fractions import Fraction as Fr
import numpy as np
import mpmath as mp
from scipy.spatial import ConvexHull
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from nf import *
import geom
from nfext import extend, split_sqrt

HERE = os.path.dirname(os.path.abspath(__file__))
NGON = {3: 'triangle', 4: 'square', 5: 'pentagon', 6: 'hexagon', 7: 'heptagon', 8: 'octagon', 9: 'enneagon', 10: 'decagon',
        11: '11-gon', 12: 'dodecagon', 13: '13-gon'}
ORDER = ['tetrahedron', 'cube', 'octahedron', 'dodecahedron', 'icosahedron', 'truncated tetrahedron', 'cuboctahedron',
         'truncated cube', 'truncated octahedron', 'rhombicuboctahedron', 'truncated cuboctahedron', 'snub cube',
         'icosidodecahedron', 'truncated dodecahedron', 'truncated icosahedron', 'rhombicosidodecahedron',
         'truncated icosidodecahedron', 'snub dodecahedron']


# ---- small helpers (same definitions as stretch.py; not imported from it because stretch.py opens its log on import) ----
def ident(M):
    return all((M[i][j] - (1 if i == j else 0)).is_zero() for i in range(3) for j in range(3))


def rot_axis(g):
    F = g[0][0].F
    tr = g[0][0] + g[1][1] + g[2][2]
    S = [[g[i][j] + g[j][i] - ((tr - 1) if i == j else F.zero) for j in range(3)] for i in range(3)]
    for j in range(3):
        col = (S[0][j], S[1][j], S[2][j])
        if not vzero(col):
            return col
    raise AssertionError


def order(g):
    M, k = g, 1
    while not ident(M):
        M = matmul(M, g)
        k += 1
        assert k <= 10
    return k


def parallel(a, b):
    return vzero(cross(a, b))


def mirror_normal(g):
    """g an exact reflection: its normal (a nonzero column of I - g)."""
    F = g[0][0].F
    for j in range(3):
        col = tuple((F.one if i == j else F.zero) - g[i][j] for i in range(3))
        if not vzero(col):
            return col
    raise AssertionError


def is_neg_ident(g):
    return all((g[i][j] + (1 if i == j else 0)).is_zero() for i in range(3) for j in range(3))


def group_parts(G, F):
    """rotation axes [(axis, max order)], 3-fold rotations, 2-fold axes, mirror normals (exact)."""
    rots = [g for g in G if det3(g) == F.one and not ident(g)]
    lines = []
    for g in rots:
        ax, o = rot_axis(g), order(g)
        for L in lines:
            if parallel(L[0], ax):
                L[1] = max(L[1], o)
                break
        else:
            lines.append([ax, o])
    r3 = [g for g in rots if order(g) == 3]
    c2 = []
    for g in rots:
        if order(g) == 2:
            c2.append(rot_axis(g))
    mirrors = [mirror_normal(g) for g in G if det3(g) != F.one and ident(matmul(g, g)) and not is_neg_ident(g)]
    return lines, r3, c2, mirrors


def schoenflies(Gs, F):
    N = len(Gs)
    rots = [g for g in Gs if det3(g) == F.one]
    imp = [g for g in Gs if det3(g) != F.one]
    lines, r3, c2, mirrors = group_parts(Gs, F)
    inv = any(is_neg_ident(g) for g in Gs)
    n3 = sum(1 for L in lines if L[1] == 3)
    if n3 >= 4:
        R = len(rots)
        if R == 12:
            return 'T' if N == 12 else ('Th' if inv else 'Td')
        if R == 24:
            return 'O' if N == 24 else 'Oh'
        return 'I' if N == 60 else 'Ih'
    if not lines:
        return 'C1' if N == 1 else ('Ci' if inv else 'Cs')
    n = max(L[1] for L in lines)
    a = next(L[0] for L in lines if L[1] == n)
    has_sh = any(parallel(m, a) for m in mirrors) if n > 2 or len(lines) == 1 else any(parallel(m, L[0]) for m in mirrors for L in lines)
    if len(lines) > 1:
        return f'D{n}' if not mirrors else (f'D{n}h' if has_sh else f'D{n}d')
    if not imp:
        return f'C{n}'
    if not mirrors:
        return f'S{2 * n}'
    return f'C{n}h' if has_sh else f'C{n}v'


REF = json.load(open(os.path.join(HERE, '..', 'results', 'app_solids.json')))


def ref_sig(entry):
    cnt = {}
    for f in entry['faces']:
        cnt[len(f)] = cnt.get(len(f), 0) + 1
    return len(entry['vertices']), tuple(sorted(cnt.items()))


def dist_sig(X):
    X = np.asarray(X, float)
    D = np.sqrt(((X[:, None, :] - X[None, :, :]) ** 2).sum(-1))[np.triu_indices(len(X), 1)]
    D = np.sort(D)
    return D / D[0]


def match_known(Xe, V, facecnt):
    sig = (V, tuple(sorted(facecnt.items())))
    ds = dist_sig(Xe)
    out = []
    for name, ent in REF.items():
        if ref_sig(ent) == sig:
            dr = dist_sig(ent['vertices'])
            if len(dr) == len(ds) and np.max(np.abs(dr - ds)) < 1e-6:
                out.append(name)
            else:
                out.append(name + ' (counts only, NOT congruent)')
    return out


def sym_count(X):
    X = np.asarray(X, float)
    c = X.mean(axis=0)
    Y = X - c
    r = np.linalg.norm(Y, axis=1)
    n = len(Y)
    b = [int(np.argmax(r))]
    for i in range(n):
        if len(b) == 1 and np.linalg.norm(np.cross(Y[b[0]], Y[i])) > 1e-6:
            b.append(i)
        elif len(b) == 2 and abs(np.linalg.det(Y[[b[0], b[1], i]])) > 1e-6:
            b.append(i)
            break
    B = Y[b].T
    Binv = np.linalg.inv(B)
    D = np.sqrt(((Y[:, None] - Y[None]) ** 2).sum(-1))
    S = set(map(tuple, np.round(Y, 6) + 0.0))
    cnt = 0
    c0 = [i for i in range(n) if abs(r[i] - r[b[0]]) < 1e-7]
    for i0 in c0:
        c1 = [i for i in range(n) if abs(r[i] - r[b[1]]) < 1e-7 and abs(D[i0, i] - D[b[0], b[1]]) < 1e-7]
        for i1 in c1:
            c2 = [i for i in range(n) if abs(r[i] - r[b[2]]) < 1e-7 and abs(D[i0, i] - D[b[0], b[2]]) < 1e-7
                  and abs(D[i1, i] - D[b[1], b[2]]) < 1e-7]
            for i2 in c2:
                Qm = Y[[i0, i1, i2]].T @ Binv
                if np.max(np.abs(Qm.T @ Qm - np.eye(3))) > 1e-7:
                    continue
                Z = np.round(Y @ Qm.T, 6) + 0.0
                if all(tuple(z) in S for z in Z):
                    cnt += 1
    return cnt


# ---- a solid in an extension field ---------------------------------------------------------------------------------
_CTX = {}


def context(name, sol, k):
    key = (name, k)
    if key not in _CTX:
        X = extend(sol['field'], k)
        emb = X.emb
        ev = lambda v: tuple(emb(x) for x in v)
        H = sol['hull']
        _CTX[key] = dict(F=X.E, X=X, k=k, verts=[ev(v) for v in sol['verts']], G=[tuple(ev(r) for r in g) for g in sol['G']],
                         faces=H['faces'], normals=[ev(n) for n in H['normals']], edges=H['edges'], e2=emb(sol['e2']))
    return _CTX[key]


def is_regular_simplex(K):
    d2 = None
    for a, b in itertools.combinations(K, 2):
        w = vsub(a, b)
        x = dot(w, w)
        if d2 is None:
            d2 = x
        if not (x - d2).is_zero():
            return False
    c = tuple(sum((p[i] for p in K), K[0][0].F.zero) for i in range(3))
    return vzero(c) and not d2.is_zero()


def vscale(v, c):
    return tuple(x * c for x in v)


# ---- candidate positions --------------------------------------------------------------------------------------------
def candidates(name, sol):
    """list of dict(kind, how, k, K) with K exact corners (centred) in the field of context(name, sol, k)."""
    F = sol['field']
    G = sol['G']
    lines, r3, c2, mirrors = group_parts(G, F)

    def reps(vecs):  # one per class of lines under G
        out = []
        for v in vecs:
            if not any(parallel(matvec(g, v), w) for w in out for g in G):
                out.append(v)
        return out
    c2u = []
    for d in c2:
        if not any(parallel(d, w) for w in c2u):
            c2u.append(d)
    out = []

    def add(kind, how, k, coefs_vecs):
        """coefs_vecs: list of corners, each a list of (coef, vec) with coef = (y, kk): y in F, the coefficient is y*sqrt(kk)."""
        C = context(name, sol, k)
        emb, sq = C['X'].emb, C['X'].sq
        K = []
        for corner in coefs_vecs:
            acc = (C['F'].zero,) * 3
            for (y, kk), v in corner:
                assert kk in (1, k)
                co = emb(y) * (sq if kk != 1 else C['F'].one)
                acc = vadd(acc, vscale(tuple(emb(x) for x in v), co))
            K.append(acc)
        assert is_regular_simplex(K), (name, kind, how, 'not regular')
        out.append(dict(kind=kind, how=how, k=k, K=K))
    one = (F.one, 1)
    neg = lambda c: (-c[0], c[1])
    mul = lambda c, q: (c[0] * q, c[1])
    # ---- triangle, 3-fold axis of K on a 3-fold axis of P
    a_reps = reps([rot_axis(g) for g in r3])
    for a in a_reps:
        g = next(h for h in r3 if parallel(rot_axis(h), a))
        g2 = matmul(g, g)
        ms = [('D3: corners on 2-fold axes', d) for d in c2u if dot(d, a).is_zero()]
        ms += [('C3v: corners in mirror planes', cross(a, n)) for n in mirrors if dot(n, a).is_zero()]
        for how, m in ms:
            for s in (1, -1):
                c = (F.c(s), 1)
                add('triangle', how, 1, [[(c, m)], [(c, matvec(g, m))], [(c, matvec(g2, m))]])
    # ---- triangle in a mirror plane with a corner on a 2-fold axis of that plane (C2v)
    for n in reps(mirrors):
        for d in c2u:
            if not dot(d, n).is_zero():
                continue
            w = cross(n, d)
            k, y = split_sqrt(F, dot(w, w) / (dot(d, d) * 3))
            rho = (y, k)
            for s in (1, -1):
                add('triangle', 'C2v: in a mirror plane, one corner on a 2-fold axis', k,
                    [[(mul(rho, 2 * s), d)], [(mul(rho, -s), d), (one, w)], [(mul(rho, -s), d), (neg(one), w)]])
    # ---- #49's position: the inscribed tetrahedron of the coordinate cube, and one of its faces
    q = F.c
    T49 = [(1, 1, 1), (1, -1, -1), (-1, 1, -1), (-1, -1, 1)]
    for s in (1, -1):
        add('tetrahedron', "#49: tetrahedron inscribed in the coordinate cube", 1, [[((q(s), 1), tuple(q(x) for x in v))] for v in T49])
        add('triangle', "#49: a face of the tetrahedron inscribed in the coordinate cube", 1,
            [[((q(s), 1), tuple(q(x) for x in v))] for v in [(-2, -1, -1), (1, 2, -1), (1, -1, 2)]])
    # ---- tetrahedron: three 2-fold axes of K on three perpendicular 2-fold axes of P (D2)
    for p, qq, r in itertools.combinations(c2u, 3):
        if not (dot(p, qq).is_zero() and dot(p, r).is_zero() and dot(qq, r).is_zero()):
            continue
        kq, yq = split_sqrt(F, dot(p, p) / dot(qq, qq))
        kr, yr = split_sqrt(F, dot(p, p) / dot(r, r))
        ks = {kq, kr} - {1}
        assert len(ks) <= 1, 'two different square roots'
        k = ks.pop() if ks else 1
        for s in (1, -1):
            corners = []
            for sg in [(1, 1, 1), (1, -1, -1), (-1, 1, -1), (-1, -1, 1)]:
                corners.append([((F.c(s * sg[0]), 1), p), ((yq * (s * sg[1]), kq), qq), ((yr * (s * sg[2]), kr), r)])
            add('tetrahedron', 'D2: 2-fold axes of K on three perpendicular 2-fold axes', k, corners)
    # ---- tetrahedron: 3-fold axis on a 3-fold axis, mirrors shared (C3v)
    for a in a_reps:
        g = next(h for h in r3 if parallel(rot_axis(h), a))
        g2 = matmul(g, g)
        for n in mirrors:
            if not dot(n, a).is_zero():
                continue
            m = cross(a, n)
            k, y = split_sqrt(F, dot(a, a) * 2 / dot(m, m))
            for sa in (1, -1):
                for sm in (1, -1):
                    tau = (y * (2 * sm), k)
                    add('tetrahedron', 'C3v: 3-fold axis on a 3-fold axis, mirror planes shared', k,
                        [[((F.c(3 * sa), 1), a)]] + [[((F.c(-sa), 1), a), (tau, h)] for h in (m, matvec(g, m), matvec(g2, m))])
    # ---- tetrahedron: 2-fold axis on a 2-fold axis, its two mirror planes shared (C2v)
    for d in reps(c2u):
        for n1 in mirrors:
            if not dot(n1, d).is_zero():
                continue
            n2 = cross(d, n1)
            k1, y1 = split_sqrt(F, dot(d, d) * 2 / dot(n1, n1))
            k2, y2 = split_sqrt(F, dot(d, d) * 2 / dot(n2, n2))
            ks = {k1, k2} - {1}
            assert len(ks) <= 1, 'two different square roots'
            k = ks.pop() if ks else 1
            add('tetrahedron', 'C2v: 2-fold axis on a 2-fold axis, two mirror planes shared', k,
                [[(one, d), ((y2, k2), n2)], [(one, d), ((-y2, k2), n2)], [(neg(one), d), ((y1, k1), n1)], [(neg(one), d), ((-y1, k1), n1)]])
    return out


def kfloat(K):
    X = np.array([vfloat(p) for p in K])
    return X / np.linalg.norm(X[0])


def classes(name, sol, cands):
    """classes of positions under Sym(P).  Same class: g K1 = c K2, c > 0 (exact when the fields agree)."""
    Gf = [np.array([[float(x) for x in r] for r in g]) for g in sol['G']]
    reps_ = []
    for c in cands:
        Xc = kfloat(c['K'])
        dup = False
        for r in reps_:
            if r['kind'] != c['kind']:
                continue
            Xr = kfloat(r['K'])
            hit = None
            for gi, g in enumerate(Gf):
                Y = Xc @ g.T
                if all(np.min(np.linalg.norm(Xr - y, axis=1)) < 1e-9 for y in Y):
                    hit = gi
                    break
            if hit is None:
                continue
            assert r['k'] == c['k'], 'same position met in two different fields'
            C = context(name, sol, c['k'])
            g = C['G'][hit]
            img = [matvec(g, p) for p in c['K']]
            j = next(j for j, p in enumerate(r['K']) if parallel(img[0], p) and dot(img[0], p).sign() > 0)
            cc = dot(img[0], r['K'][j]) / dot(r['K'][j], r['K'][j])
            assert set(vkey(p) for p in img) == set(vkey(vscale(p, cc)) for p in r['K']), 'numeric class match not exact'
            dup = True
            r['hows'].add(c['how'])
            break
        if not dup:
            c['hows'] = {c['how']}
            reps_.append(c)
    return reps_


# ---- one cap solid ---------------------------------------------------------------------------------------------------
def cap(name, sol, cl, scale=None, counts_only=False):
    """cl: dict(kind, k, K).  scale: optional Fraction multiplying the true size (controls only).
    counts_only (30 Dec, families.py hullmode=counts): stop after the exact hull and the exact edge classification and return
    only V, E, F and the edges by kind (what the family hull check compares); face types, dihedrals and symmetry are skipped."""
    C = context(name, sol, cl['k'])
    F, P, K = C['F'], C['verts'], cl['K']
    nK = len(K)
    e2 = C['e2']
    s2 = dot(vsub(K[0], K[1]), vsub(K[0], K[1]))
    e, s = math.sqrt(float(e2)), math.sqrt(float(s2))
    q = Fr(round(e / s * 64), 64)
    if q <= 0:
        q = Fr(1, 64)
    while True:
        Kq = [vscale(p, q) for p in K]
        pts = [vadd(v, kk) for v in P for kk in Kq]
        if len(set(vkey(p) for p in pts)) == len(pts):
            break
        q += Fr(1, 64)
    lab = lambda i: (i // nK, i % nK)
    SH = geom.exact_hull(pts)
    V, E, Fc = len(SH['verts']), len(SH['edges']), len(SH['faces'])
    Pedges = [vsub(P[j], P[i]) for i, j, _, _ in C['edges']]
    Pedge_keys = set()
    for d in Pedges:
        Pedge_keys.add(vkey(d))
        Pedge_keys.add(vkey(vneg(d)))
    Pface_sets = {frozenset(f): k for k, f in enumerate(C['faces'])}

    def split(i, j):
        (a, b), (c, d) = lab(i), lab(j)
        return vsub(P[c], P[a]), vsub(K[d], K[b])  # P part, K part (K unscaled)
    # edges
    ekind = {'P': 0, 'cap': 0, 'merged': 0}
    for i, j, _, _ in SH['edges']:
        u, w = split(i, j)
        if vzero(w):
            assert vkey(u) in Pedge_keys, 'edge of S not an edge of P'
            ekind['P'] += 1
        elif vzero(u):
            ekind['cap'] += 1
        else:
            assert parallel(u, w) and dot(u, w).sign() > 0 and vkey(u) in Pedge_keys, 'merged edge not explained'
            ekind['merged'] += 1
    if counts_only:
        return dict(V=V, E=E, F=Fc, edges_by_kind=ekind)

    def support(pts_, N):
        vals = [dot(N, p) for p in pts_]
        im = max(range(len(pts_)), key=lambda i: float(vals[i]))
        for i in range(len(pts_)):
            assert (vals[i] - vals[im]).sign() <= 0
        return [i for i in range(len(pts_)) if (vals[i] - vals[im]).is_zero()]

    def turn(e1, e2_):
        """(sign, cos^2) of the angle between two unmerged sides at the true size; None if a side is merged."""
        out = []
        for (u, w) in (e1, e2_):
            if not vzero(u) and not vzero(w):
                return None
            out.append((u, e2) if vzero(w) else (w, s2))
        (x, nx), (y, ny) = out
        d = dot(x, y)
        return (d.sign(), (d * d / (nx * ny)).key())
    faces = []
    rh = {}
    cap_tri = 0
    for f, N in zip(SH['faces'], SH['normals']):
        FP, FK = support(P, N), support(K, N)
        dP, dK = min(len(FP), 3) - 1, min(len(FK), 3) - 1
        n = len(f)
        sides = [split(f[j], f[(j + 1) % n]) for j in range(n)]
        nlong = sum(1 for (u, w) in sides if not vzero(u) and not vzero(w))
        turns = [turn(sides[j], sides[(j + 1) % n]) for j in range(n)]
        regular = nlong == 0 and all(t == turns[0] for t in turns)
        longtxt = f' ({nlong} side{"s" if nlong > 1 else ""} 2e)' if nlong else ''
        art = lambda m: ('an ' if NGON[m][0] in 'aeo' or NGON[m].startswith('11') else 'a ') + NGON[m]
        if (dP, dK) == (2, 0):
            assert frozenset(FP) in Pface_sets and n == len(FP) and regular
            faces.append(dict(kind='P', n=n, type=NGON[n], regular=True))
        elif (dP, dK) == (0, 2):
            assert n == 3 and regular
            cap_tri += 1
            faces.append(dict(kind='cap', n=3, type='triangle', regular=True))
        elif (dP, dK) == (1, 1):
            assert n == 4
            d = vsub(P[FP[1]], P[FP[0]])
            kk = vsub(K[FK[1]], K[FK[0]])
            dk = dot(d, kk)
            if dk.is_zero():
                assert regular
                faces.append(dict(kind='belt', n=4, type='square', regular=True))
            else:
                assert not regular
                c2_ = dk * dk / (dot(d, d) * dot(kk, kk))
                ang = math.degrees(math.acos(math.sqrt(float(c2_))))
                rh[repr(c2_)] = ang
                faces.append(dict(kind='belt', n=4, type=f'rhombus {ang:.2f}/{180 - ang:.2f}', regular=False, cos2=repr(c2_)))
        elif (dP, dK) == (2, 1):
            assert not regular
            faces.append(dict(kind='P+edge', n=n, type=f'{n}-gon from {art(len(FP))}{longtxt}', regular=False))
        elif (dP, dK) == (1, 2):
            assert not regular
            faces.append(dict(kind='cap+edge', n=n, type=f'{n}-gon from a cap triangle{longtxt}', regular=False))
        elif (dP, dK) == (2, 2):
            if regular:
                faces.append(dict(kind='P+cap regular', n=n, type=NGON[n], regular=True, from_n=len(FP)))
            else:
                faces.append(dict(kind='P+cap', n=n, type=f'{n}-gon from {art(len(FP))} and a cap triangle{longtxt}', regular=False))
        else:
            raise AssertionError(('face with normal cone of dimension', dP, dK))
    by_type = {}
    for fc in faces:
        by_type[fc['type']] = by_type.get(fc['type'], 0) + 1
    # dihedral angles: the face normals do not depend on the size of K, so these are the angles of the true cap solid
    dih = {}
    for i, j, f1, f2 in SH['edges']:
        n1, n2 = SH['normals'][f1], SH['normals'][f2]
        d = dot(n1, n2)
        c2_ = d * d / (dot(n1, n1) * dot(n2, n2))
        key = (-d.sign(), c2_.key())
        if key not in dih:
            dih[key] = [mp.acos(-d.sign() * mp.sqrt(c2_.val())), 0, repr(c2_)]
        dih[key][1] += 1
    dihedrals = [dict(theta=mp.nstr(v[0], 50), deg=float(mp.degrees(v[0])), edges=v[1], cos2=v[2], sign=k_[0])
                 for k_, v in sorted(dih.items(), key=lambda kv: kv[1][0])]
    regular_faced = all(fc['regular'] for fc in faces)
    equal_edged = ekind['merged'] == 0
    assert not (regular_faced and not equal_edged)
    # symmetry kept (exact): g in Sym(P) with g K = K; each is then checked to map the corner set of S onto itself
    Kkeys = set(vkey(p) for p in K)
    Gs = [g for g in C['G'] if set(vkey(matvec(g, p)) for p in K) == Kkeys]
    Skeys = set(vkey(pts[i]) for i in SH['verts'])
    for g in Gs:
        assert all(vkey(matvec(g, pts[i])) in Skeys for i in SH['verts'])
    sch = schoenflies(Gs, F)
    # float solid at the true size (cross-check, symmetry count, identity)
    lam = mp.sqrt(e2.val()) / mp.sqrt(s2.val()) * (mp.mpf(scale.numerator) / scale.denominator if scale else 1)
    Xe = np.array([[float(P[i // nK][c].val() + lam * K[i % nK][c].val()) for c in range(3)] for i in range(len(pts))])
    hh = ConvexHull(Xe)
    nfe = len(set(tuple(np.round(eq / np.linalg.norm(eq[:3]), 7) + 0.0) for eq in hh.equations))
    cross_ok = (nfe == Fc and len(hh.vertices) == V)
    Xs = Xe[SH['verts']]
    edl = sorted(set(round(float(np.linalg.norm(Xe[i] - Xe[j]) / e), 9) for i, j, _, _ in SH['edges']))
    full_sym = sym_count(Xs)
    known = []
    if regular_faced:
        cnt = {}
        for fc in faces:
            cnt[fc['n']] = cnt.get(fc['n'], 0) + 1
        known = match_known(Xs, V, cnt)
    # where K sits (description, exact)
    lines = sol['_lines']
    emb = C['X'].emb
    ax = [(tuple(emb(x) for x in L[0]), L[1]) for L in lines]
    on_axis = lambda v: max([o for a, o in ax if parallel(a, v)] or [0])
    if nK == 3:
        Nk = cross(vsub(K[1], K[0]), vsub(K[2], K[0]))
        desc = dict(plane_normal_axis=on_axis(Nk), corners_axis=sorted(on_axis(p) for p in K),
                    sides_axis=sorted(on_axis(vsub(a, b)) for a, b in itertools.combinations(K, 2)))
    else:
        desc = dict(corners_axis=sorted(on_axis(p) for p in K),
                    twofold_axis=sorted(on_axis(vadd(a, b)) for a, b in [(K[0], K[1]), (K[0], K[2]), (K[0], K[3])]),
                    sides_axis=sorted(on_axis(vsub(a, b)) for a, b in itertools.combinations(K, 2)))
    def feature(v):
        for pv in P:
            if parallel(pv, v) and dot(pv, v).sign() > 0:
                return 'corner'
        for k_, Nn in enumerate(C['normals']):
            if parallel(Nn, v) and dot(Nn, v).sign() > 0:
                return NGON[len(C['faces'][k_])] + ' centre'
        for i, j, _, _ in C['edges']:
            m_ = vadd(P[i], P[j])
            if parallel(m_, v) and dot(m_, v).sign() > 0:
                return 'edge midpoint'
        return 'no special point'
    desc['corners_point_at'] = sorted(feature(p) for p in K)
    if nK == 3:
        desc['normal_points_at'] = sorted([feature(Nk), feature(vneg(Nk))])
    desc['sides_parallel_to_edges_of_P'] = sum(1 for a, b in itertools.combinations(K, 2) if any(parallel(vsub(a, b), d) for d in Pedges))
    return dict(solid=name, abbr=sol['abbr'], kind=sol['kind'], caps=nK, hows=sorted(cl.get('hows', [cl.get('how', '')])),
                field=F.name, ext_sqrt=cl['k'], position=desc, K=[[repr(x) for x in p] for p in K],
                K_float=[[float(x.val() * lam) for x in p] for p in K],
                V=V, E=E, F=Fc, euler=V - E + Fc, faces_by_type=by_type, cap_triangles=cap_tri, edges_by_kind=ekind,
                equal_edged=equal_edged, regular_faced=regular_faced, symmetry=sch, symmetry_order=len(Gs),
                fixed_by_symmetry=len(set_axes(Gs, F)) >= 2,
                full_symmetry_order_numeric=full_sym, known=known, float_crosscheck=cross_ok, edge_lengths_float=edl,
                rhombus_cos2=rh, dihedrals=dihedrals, scale_q=str(q), corners_float=Xs.round(12).tolist(),
                faces=[[SH['verts'].index(i) for i in f] for f in SH['faces']], face_kinds=[fc['kind'] for fc in faces])


def set_axes(Gs, F):
    """the distinct axes (rotation axes and mirror normals) of the elements of Gs, as a list of lines."""
    out = []
    for g in Gs:
        if ident(g) or is_neg_ident(g):
            continue
        if det3(g) == F.one:
            a = rot_axis(g)
        else:
            mg = tuple(tuple(-x for x in r) for r in g)  # -g is a rotation; its axis is the axis of the rotoreflection g
            a = rot_axis(mg) if not ident(mg) else None
        if a is not None and not any(parallel(a, b) for b in out):
            out.append(a)
    return out


def prepare(S, name):
    sol = S[name]
    geom.check_solid(name, sol)
    sol['G'] = geom.sym_group(sol)
    sol['_lines'] = group_parts(sol['G'], sol['field'])[0]
    return sol


def run_solid(S, name, OUT):
    t0 = time.time()
    sol = prepare(S, name)
    log = open(os.path.join(OUT, sol['abbr'] + '.log'), 'w')

    def say(*a):
        s_ = ' '.join(str(x) for x in a)
        print(s_, flush=True)
        log.write(s_ + '\n')
        log.flush()
    cands = candidates(name, sol)
    cls = classes(name, sol, cands)
    say(f'{name}: |Sym| = {len(sol["G"])}; {len(cands)} positions built, {len(cls)} classes '
        f'({sum(1 for c in cls if c["kind"] == "triangle")} triangle, {sum(1 for c in cls if c["kind"] == "tetrahedron")} tetrahedron)')
    res = []
    for c in cls:
        r = cap(name, sol, c)
        # edge lengths at the true size (floats) must agree with the exact classes: all e, or e and 2e (2e alone when every edge is merged)
        want = [1.0] if r['equal_edged'] else ([1.0, 2.0] if r['edges_by_kind']['P'] + r['edges_by_kind']['cap'] else [2.0])
        ok = (r['euler'] == 2 and r['float_crosscheck'] and r['edge_lengths_float'] == want
              and r['full_symmetry_order_numeric'] % r['symmetry_order'] == 0)
        r['checks_ok'] = bool(ok)
        res.append(r)
        say(f'{"PASS" if ok else "FAIL"} {name:28s} {r["caps"]} caps {r["symmetry"]:4s}({r["symmetry_order"]:2d}; full {r["full_symmetry_order_numeric"]:3d}) '
            f'V={r["V"]:3d} E={r["E"]:3d} F={r["F"]:3d} eq={r["equal_edged"]} reg={r["regular_faced"]} {r["faces_by_type"]} '
            f'known={r["known"]} sqrt{r["ext_sqrt"]} {r["hows"]}')
    json.dump(res, open(os.path.join(OUT, sol['abbr'] + '.json'), 'w'), indent=1)
    say(f'{name}: {len(res)} cap solids, {sum(1 for r in res if r["checks_ok"])} pass; {time.time() - t0:.0f} s')
    say('FINAL ok' if all(r['checks_ok'] for r in res) else 'FINAL FAIL')


def run_controls(S, OUT):
    """controls that need their own computation; each line says what must happen."""
    log = open(os.path.join(OUT, 'CTRL.log'), 'w')
    out = []

    def check(label, ok):
        s_ = ('PASS ' if ok else 'FAIL ') + label
        print(s_, flush=True)
        log.write(s_ + '\n')
        out.append((label, bool(ok)))
    sol = prepare(S, 'tetrahedron')
    F = sol['field']
    q = F.c
    # (1) a cap of the wrong size is rejected: the tetrahedron with three caps on the J3 triangle, side 3e/2
    cls = classes('tetrahedron', sol, candidates('tetrahedron', sol))
    j3 = None
    for c in cls:
        r = cap('tetrahedron', sol, c)
        if any('J3_' in k and 'NOT' not in k for k in r['known']):
            j3 = c
    check('MUST PASS: the tetrahedron with three caps on a triangle turned against its base is J3 (triangular cupola), #49', j3 is not None)
    r = cap('tetrahedron', sol, j3, scale=Fr(3, 2))
    check(f'MUST FAIL as a cap: the same triangle at side 3e/2 has edge lengths {r["edge_lengths_float"]} (not all e)',
          r['edge_lengths_float'] != [1.0])
    # (2) a position that is not symmetric is rejected: the J3 triangle turned by the rational rotation (3,4,5) about z
    R = ((q(Fr(3, 5)), q(Fr(-4, 5)), q(0)), (q(Fr(4, 5)), q(Fr(3, 5)), q(0)), (q(0), q(0), q(1)))
    Kt = [matvec(R, p) for p in j3['K']]
    r = cap('tetrahedron', sol, dict(kind='triangle', k=1, K=Kt, how='control: turned by a (3,4,5) rotation'))
    check(f'MUST FAIL as a symmetric position: turned triangle keeps {r["symmetry"]} (order {r["symmetry_order"]}), fixed by symmetry = {r["fixed_by_symmetry"]}; '
          f'the solid is still equal-edged ({r["equal_edged"]}) but not J3 ({r["known"]}, regular-faced {r["regular_faced"]})',
          (not r['fixed_by_symmetry']) and not r['regular_faced'])
    # (3) a triangle that is not equilateral is refused by the regular check
    bad = [tuple(q(x) for x in v) for v in [(2, -1, -1), (-1, 2, -1), (-1, -1, 3)]]
    check('MUST FAIL: a triangle that is not equilateral is refused (is_regular_simplex)', not is_regular_simplex(bad))
    json.dump(out, open(os.path.join(OUT, 'CTRL.json'), 'w'), indent=1)
    msg = 'FINAL ok' if all(o for _, o in out) else 'FINAL FAIL'
    print(msg)
    log.write(msg + '\n')


def main():
    OUT = os.path.join(sys.argv[1], 'caps')
    os.makedirs(OUT, exist_ok=True)
    S = geom.solids()
    by_abbr = {S[n]['abbr']: n for n in S}
    for ab in sys.argv[2:]:
        if ab == 'CTRL':
            run_controls(S, OUT)
        else:
            run_solid(S, by_abbr[ab], OUT)


if __name__ == '__main__':
    main()
