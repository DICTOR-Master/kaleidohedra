# DICTO · dictospheres.com — exact octet geometry for the skins pilot (DICTO 9 Dec 2026: "build short span skins that build larger
# structures perhaps using octet or similar"; "the skin structure is one layer around a large empty core space"). With Claude (Anthropic).
#
# Octet (tetrahedral-octahedral honeycomb, Buckminster Fuller's octet truss): nodes = integer points with even coordinate sum (fcc; strut
# = nearest-neighbour edge, length sqrt2 in these units). Octahedron centres = integer points with odd sum; tetrahedron centres = points
# with all three coordinates half-odd. Every cell is cut from its centre into centre pyramids (#126): a tetrahedron into 4 (T-pyramids),
# an octahedron into 8 (O-pyramids). Each unit cube [i,i+1]x[j,j+1]x[k,k+1] holds exactly 8 pyramids: the 4 T-pyramids of its
# tetrahedron (its 4 even corners) and the 4 O-pyramids at its 4 odd corners (odd corner + its 3 cube neighbours). Vessel = convex
# polytope P(c, p, q) = { |(x-c)_i| <= p, |+-(x-c)_1 +-(x-c)_2 +-(x-c)_3| <= q } (q = None: a cube box); skin = P(c,p,q) minus the
# open inner P(c, p-1, q-2): one octet course (one node layer of (100) spacing 1, of (111) spacing 2/sqrt3).
# All coordinates are stored as integers at scale 6 (so the #126 one-third points are integers). Everything here is exact integer or
# rational arithmetic; numpy is used only for integer arrays.
import itertools
from fractions import Fraction as Fr
import numpy as np

S = 6
SIGNED_PERMS = [(p, s) for p in itertools.permutations(range(3)) for s in itertools.product((1, -1), repeat=3)]  # O_h, 48 maps


def gmap(g, x):
    p, s = g; return (s[0] * x[p[0]], s[1] * x[p[1]], s[2] * x[p[2]])


def gdet(g):
    p, s = g; sg = 1
    for i in range(3):
        for j in range(i + 1, 3):
            if p[i] > p[j]: sg = -sg
    return sg * s[0] * s[1] * s[2]


def add(a, b): return (a[0] + b[0], a[1] + b[1], a[2] + b[2])
def sub(a, b): return (a[0] - b[0], a[1] - b[1], a[2] - b[2])
def dot(a, b): return a[0] * b[0] + a[1] * b[1] + a[2] * b[2]
def cross(a, b): return (a[1] * b[2] - a[2] * b[1], a[2] * b[0] - a[0] * b[2], a[0] * b[1] - a[1] * b[0])
def det3(a, b, c): return dot(a, cross(b, c))


def planes(c, p, q):
    """[(normal, rhs)] with n.x <= rhs (unscaled), outer polytope P(c,p,q)."""
    out = []
    for i in range(3):
        for sg in (1, -1):
            n = [0, 0, 0]; n[i] = sg; n = tuple(n); out.append((n, dot(n, c) + p))
    if q is not None:
        for n in itertools.product((1, -1), repeat=3): out.append((n, dot(n, c) + q))
    return out


def vessel(c, p, q):
    """Outer and inner plane lists of the one-course skin."""
    return planes(c, p, q), planes(c, p - 1, None if q is None else q - 2)


def pyramids(c, R):
    """All centre pyramids in the unit cubes meeting the box |x - c|_inf <= R: list of (type, centre, outer vertices) at scale 6."""
    out = []; R = -(-R // 1)
    for i in range(c[0] - R - 1, c[0] + R + 1):
        for j in range(c[1] - R - 1, c[1] + R + 1):
            for k in range(c[2] - R - 1, c[2] + R + 1):
                cor = [(i + a, j + b, k + d) for a in (0, 1) for b in (0, 1) for d in (0, 1)]
                ev = [x for x in cor if sum(x) % 2 == 0]; od = [x for x in cor if sum(x) % 2]
                m = (6 * i + 3, 6 * j + 3, 6 * k + 3)
                E = [tuple(S * t for t in x) for x in ev]
                for drop in range(4):
                    out.append(('T', m, tuple(sorted(E[:drop] + E[drop + 1:]))))
                for o in od:
                    nb = [x for x in ev if sum(abs(x[t] - o[t]) for t in range(3)) == 1]
                    assert len(nb) == 3
                    out.append(('O', tuple(S * t for t in o), tuple(sorted(tuple(S * t for t in x) for x in nb))))
    return out


def pyr_vol(t): return Fr(1, 12) if t == 'T' else Fr(1, 6)


def classify(pyrs, outer, inner):
    """Exact closure test: (a) no plane of the outer or inner polytope cuts any pyramid (vertices strictly on both sides);
    (b) skin pyramids = centroid strictly inside outer and not inside the closed inner. Returns (skin list, number of cut pyramids)."""
    allp = outer + inner
    N = np.array([n for n, _ in allp], dtype=np.int64); B = np.array([int(S * b) for _, b in allp], dtype=np.int64); assert all(S * b == int(S * b) for _, b in allp)
    skin, ncut = [], 0
    for ch in range(0, len(pyrs), 20000):
        part = pyrs[ch:ch + 20000]
        V = np.array([[c] + list(o) for _, c, o in part], dtype=np.int64)        # (n,4,3)
        val = np.einsum('nvk,mk->nvm', V, N) - B[None, None, :]
        cut = ((val > 0).any(1) & (val < 0).any(1)).any(1)
        ncut += int(cut.sum())
        G = V.sum(1)                                                              # 4 x centroid
        gv = G @ N.T - 4 * B[None, :]
        no = len(outer)
        ino = (gv[:, :no] < 0).all(1); inin = (gv[:, no:] <= 0).all(1)
        for t, keep in enumerate(ino & ~inin):
            if keep: skin.append(part[t])
    return skin, ncut


def third(X, Y):
    d = sub(Y, X); assert all(t % 3 == 0 for t in d); return add(X, tuple(t // 3 for t in d))


def heptahedron(pyr):
    """#126 cut: the three outer corners cut at one third (parallel to the opposite faces), centre corner kept. 10 vertices."""
    _, c, o = pyr; V = [c]
    for X in o:
        for Y in [c] + [y for y in o if y != X]: V.append(third(X, Y))
    return V


def corner(pyr, X):
    """The small corner tetrahedron of pyramid pyr at its outer vertex X (X and the one-third points of its three edges)."""
    _, c, o = pyr
    return tuple(sorted([X] + [third(X, Y) for Y in [c] + [y for y in o if y != X]]))


# ---------- exact congruence ----------
def centred(P):
    n = len(P); s = (sum(x[0] for x in P), sum(x[1] for x in P), sum(x[2] for x in P))
    return [(n * x[0] - s[0], n * x[1] - s[1], n * x[2] - s[2]) for x in P], n, s


def oh_key(P, tets=None):
    """Canonical form under translations and O_h (the octet's point group at a node or an octahedron centre)."""
    if tets is None:
        C, _, _ = centred(sorted(set(P))); return min(tuple(sorted(gmap(g, x) for x in C)) for g in SIGNED_PERMS)
    P = sorted({v for t in tets for v in t}); n = len(P); s = tuple(sum(x[i] for x in P) for i in range(3))
    f = lambda x: (n * x[0] - s[0], n * x[1] - s[1], n * x[2] - s[2])
    return min(tuple(sorted(tuple(sorted(gmap(g, f(v)) for v in t)) for t in tets)) for g in SIGNED_PERMS)


def _solve_maps(A, B, want_det=None, check=None):
    """Exact search for an orthogonal map M with M(A) = B as sets (A, B lists of integer vectors, about a common fixed origin).
    Yields det sign of each map found (optionally only maps with the wanted det); check(Mfun) may add a further condition."""
    if len(A) != len(B): return
    Bset = set(B)
    basis = None
    for a1, a2, a3 in itertools.combinations(A, 3):
        if det3(a1, a2, a3) != 0: basis = (a1, a2, a3); break
    if basis is None: return
    a1, a2, a3 = basis; dA = det3(a1, a2, a3)
    G = [[dot(x, y) for y in basis] for x in basis]
    # adjugate rows: solve coefficients of x in basis a: x = sum c_i a_i, c_i = det with column replaced / dA
    for b1 in B:
        if dot(b1, b1) != G[0][0]: continue
        for b2 in B:
            if dot(b2, b2) != G[1][1] or dot(b1, b2) != G[0][1]: continue
            for b3 in B:
                if dot(b3, b3) != G[2][2] or dot(b1, b3) != G[0][2] or dot(b2, b3) != G[1][2]: continue
                dB = det3(b1, b2, b3)
                if dB == 0: continue
                sign = 1 if (dB > 0) == (dA > 0) else -1
                if want_det is not None and sign != want_det: continue
                def M(x, b1=b1, b2=b2, b3=b3):
                    c1 = det3(x, a2, a3); c2 = det3(a1, x, a3); c3 = det3(a1, a2, x)
                    y = tuple(c1 * b1[i] + c2 * b2[i] + c3 * b3[i] for i in range(3))
                    if any(t % dA for t in y): return None
                    return tuple(t // dA for t in y)
                ok = True
                for x in A:
                    y = M(x)
                    if y is None or y not in Bset: ok = False; break
                if ok and (check is None or check(M)): yield sign


def congruent(P, Q, tetsP=None, tetsQ=None, origin_fixed=False):
    """Exact congruence of two finite point sets (optionally of two sets of tetrahedra, i.e. a subdivided piece). Mirror images
    count as congruent. origin_fixed: the common origin is kept (vertex stars)."""
    if origin_fixed: A, B = list(P), list(Q); sa = sb = None
    else:
        A, na, sa = centred(sorted(set(P))); B, nb, sb = centred(sorted(set(Q)))
        if na != nb: return False
    if sorted(dot(x, x) for x in A) != sorted(dot(x, x) for x in B): return False
    chk = None
    if tetsP is not None:
        n = len(set(P)); fP = lambda x: (n * x[0] - sa[0], n * x[1] - sa[1], n * x[2] - sa[2])
        TQ = {tuple(sorted((n * v[0] - sb[0], n * v[1] - sb[1], n * v[2] - sb[2]) for v in t)) for t in tetsQ}
        chk = lambda M: {tuple(sorted(M(fP(v)) for v in t)) for t in tetsP} == TQ
    for _ in _solve_maps(A, B, check=chk): return True
    return False


def achiral(P, tets=None, origin_fixed=False):
    """True iff the piece has an improper self-isometry (so it equals its mirror image by a rotation)."""
    if origin_fixed: A = list(P); s = None
    else: A, n, s = centred(sorted(set(P)))
    chk = None
    if tets is not None:
        n = len(set(P)); f = lambda x: (n * x[0] - s[0], n * x[1] - s[1], n * x[2] - s[2])
        T = {tuple(sorted(f(v) for v in t)) for t in tets}
        chk = lambda M: {tuple(sorted(M(v) for v in t)) for t in T} == T
    for _ in _solve_maps(A, A, want_det=-1, check=chk): return True
    return False


def kinds(items, key, cong):
    """Group items (dicts) into exact congruence kinds: first by an O_h canonical key (sufficient for congruence), then merge key
    classes by the general exact test cong(rep_a, rep_b). Returns list of kind ids, one per item, and the representatives."""
    classes = {}
    for i, it in enumerate(items): classes.setdefault(key(it), []).append(i)
    reps, label_of_class = [], {}
    for k, idx in classes.items():
        r = items[idx[0]]
        for j, rr in enumerate(reps):
            if cong(r, rr): label_of_class[k] = j; break
        else:
            label_of_class[k] = len(reps); reps.append(r)
    lab = [None] * len(items)
    for k, idx in classes.items():
        for i in idx: lab[i] = label_of_class[k]
    return lab, reps


# ---------- exact convex polytope volume from halfspaces (independent check of the skin volume) ----------
def hvolume(H):
    """H = [(n, b)] with n.x <= b (rationals). Exact volume of the bounded polytope."""
    V = set()
    for (n1, b1), (n2, b2), (n3, b3) in itertools.combinations(H, 3):
        d = det3(n1, n2, n3)
        if d == 0: continue
        x = tuple(Fr(det3(*[[(b1, b2, b3)[r] if col == i else (n1, n2, n3)[r][col] for col in range(3)] for r in range(3)]), d) for i in range(3))
        if all(dot(n, x) <= b for n, b in H): V.add(x)
    V = list(V); cen = tuple(sum(v[i] for v in V) / len(V) for i in range(3)); vol = Fr(0)
    for n, b in H:
        F = [v for v in V if dot(n, v) == b]
        if len(F) < 3: continue
        fc = tuple(sum(v[i] for v in F) / len(F) for i in range(3))
        u = sub(F[0], fc); w = cross(n, u)
        def ang(v):  # exact angular order key in the face plane: half-plane then cross ratio via sorting with comparator
            x, y = dot(sub(v, fc), u), dot(sub(v, fc), w); return (0 if (y > 0 or (y == 0 and x > 0)) else 1, x, y)
        import functools
        def cmp(p, q):
            hp, hq = ang(p)[0], ang(q)[0]
            if hp != hq: return hp - hq
            xp, yp = ang(p)[1:]; xq, yq = ang(q)[1:]; c = xp * yq - yp * xq
            return -1 if c > 0 else (1 if c < 0 else 0)
        F.sort(key=functools.cmp_to_key(cmp))
        for a, b2 in zip(F, F[1:] + F[:1]):
            vol += abs(det3(sub(fc, cen), sub(a, cen), sub(b2, cen))) / 6
    return vol
