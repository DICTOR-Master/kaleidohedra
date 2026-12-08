# DICTO · dictospheres.com — shared exact geometry for the scaling test (DICTO 9 Dec 2026: "is the heptahedra potentially a useful tool
# as a scaling medium for non uniform shapes" -> "yes queue it after the sphere"). With Claude (Anthropic).
# Everything here is exact rational arithmetic (fractions.Fraction; integer coordinates after one common scale for the overlap tests).
# Shapes: an irregular "rock" (hull of random integer points, fixed seed), the regular tetrahedron and the cube (controls, #126).
# Cut (#126, #130 Prop. 3): cone the solid from its volume centroid O; split every face at the mean of its corners (as #130); cut each cone
# tetrahedron T = (O, A, B, C) at a third of its outer corners (O kept). In the basis a_k = (2/3)(X_k - O) the piece H(T) is the unit box cut
# by t1 + t2 + t3 <= 3/2, its flip H'(T) (window piece, point reflection in the box centre) the other half; the shell rule (#126 Thm 7)
# places H(T) at every n in N^3 (shell d: n1 + n2 + n3 = d) and the window pieces H'(T) at n1 + n2 + n3 <= d - 1.
import itertools, os
from fractions import Fraction as Fr
from math import lcm
import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__)); STUDY = os.path.join(HERE, '..'); STUDIES = os.path.join(STUDY, '..')
LCF = os.path.join(STUDIES, '2026-12-08-lattice-cell-figures', 'scripts')
SEED = 20261209


def sub(u, v): return tuple(a - b for a, b in zip(u, v))
def add(u, v): return tuple(a + b for a, b in zip(u, v))
def mul(s, u): return tuple(s * a for a in u)
def dot(u, v): return sum(a * b for a, b in zip(u, v))
def cross(u, v): return (u[1] * v[2] - u[2] * v[1], u[2] * v[0] - u[0] * v[2], u[0] * v[1] - u[1] * v[0])
def det3(a, b, c): return dot(a, cross(b, c))
def mean(P): return tuple(sum(p[k] for p in P) / Fr(len(P)) for k in range(3))
def apply(L, p): return tuple(sum(Fr(L[i][j]) * p[j] for j in range(3)) for i in range(3))


def rock_points(seed=SEED, n=18, axes=(11, 8, 6)):
    """n distinct integer points inside the ellipsoid with the given semi-axes (uniform in the box, rejected outside), fixed seed."""
    rng = np.random.default_rng(seed); P = []
    while len(P) < n:
        q = tuple(int(x) for x in rng.integers(-np.array(axes), np.array(axes) + 1))
        if sum((q[k] / axes[k]) ** 2 for k in range(3)) <= 1 and q not in P: P.append(q)
    return [tuple(Fr(x) for x in q) for q in P]


def exact_hull(P):
    """Convex hull of rational points, exactly, by brute force over triples (fine for < 40 points).
    Returns (corners, faces) with faces as lists of corner indices, counterclockwise seen from outside (coplanar triangles merged)."""
    planes = {}
    for i, j, k in itertools.combinations(range(len(P)), 3):
        n = cross(sub(P[j], P[i]), sub(P[k], P[i]))
        if n == (0, 0, 0): continue
        h = dot(n, P[i]); s = [dot(n, p) - h for p in P]
        if all(x <= 0 for x in s): pass
        elif all(x >= 0 for x in s): n = mul(-1, n); h = -h
        else: continue
        g = max(abs(x) for x in n); key = tuple(x / g for x in n) + (h / g,)
        planes[key] = [m for m in range(len(P)) if dot(n, P[m]) == h]
    faces = []
    for key, on in planes.items():                                   # the face polygon = exact 2D hull of the points on the plane
        n = key[:3]; drop = max(range(3), key=lambda k: abs(n[k])); ax = [k for k in range(3) if k != drop]
        pts = sorted(set(on), key=lambda m: (P[m][ax[0]], P[m][ax[1]]))
        cr = lambda o, a, b: (P[a][ax[0]] - P[o][ax[0]]) * (P[b][ax[1]] - P[o][ax[1]]) - (P[a][ax[1]] - P[o][ax[1]]) * (P[b][ax[0]] - P[o][ax[0]])
        lo, hi = [], []
        for m in pts:
            while len(lo) >= 2 and cr(lo[-2], lo[-1], m) <= 0: lo.pop()
            lo.append(m)
        for m in reversed(pts):
            while len(hi) >= 2 and cr(hi[-2], hi[-1], m) <= 0: hi.pop()
            hi.append(m)
        poly = lo[:-1] + hi[:-1]
        if dot(cross(sub(P[poly[1]], P[poly[0]]), sub(P[poly[2]], P[poly[1]])), n) < 0: poly = poly[::-1]   # counterclockwise from outside
        faces.append(poly)
    used = sorted({m for f in faces for m in f}); idx = {m: q for q, m in enumerate(used)}; V = [P[m] for m in used]
    F = [[idx[m] for m in f] for f in faces]
    # every corner is a vertex (no corner in the middle of an edge of a face): checked exactly
    for f in F:
        for q in range(len(f)):
            a, b, c = V[f[q - 1]], V[f[q]], V[f[(q + 1) % len(f)]]
            assert cross(sub(b, a), sub(c, b)) != (0, 0, 0), 'collinear corners on a face'
    from collections import Counter                                   # closed surface: every edge in two faces, opposite ways
    c = Counter((f[i], f[(i + 1) % len(f)]) for f in F for i in range(len(f)))
    assert all(k == 1 and c[(b, a)] == 1 for (a, b), k in c.items()) and len(V) - len(c) // 2 + len(F) == 2
    return V, F


def volume_centroid(V, F):
    """Exact volume and volume centroid of a convex polyhedron (faces outward)."""
    r = mean(V); vol = Fr(0); m = (Fr(0),) * 3
    for f in F:
        for q in range(1, len(f) - 1):
            a, b, c = V[f[0]], V[f[q]], V[f[q + 1]]
            v = det3(sub(a, r), sub(b, r), sub(c, r)) / 6; vol += v; m = add(m, mul(v / 4, add(add(add(r, a), b), c)))
    assert vol > 0
    return vol, mul(1 / vol, m)


def cones(V, F, O, split_triangles=True):
    """Cone tetrahedra (O, A, B, C), A = mean of the face's corners, B, C consecutive corners (outward orientation), face index."""
    T = []
    for fi, f in enumerate(F):
        if len(f) == 3 and not split_triangles:
            T.append((O, V[f[0]], V[f[1]], V[f[2]], fi)); continue
        A = mean([V[m] for m in f])
        for q in range(len(f)):
            T.append((O, A, V[f[q]], V[f[(q + 1) % len(f)]], fi))
    for t in T: assert det3(sub(t[1], O), sub(t[2], O), sub(t[3], O)) > 0
    return T


HF = [[0, 1, 4, 5, 2], [0, 2, 6, 7, 3], [0, 3, 8, 9, 1], [4, 5, 6, 7, 8, 9], [1, 9, 4], [2, 5, 6], [3, 7, 8]]


def hepta(O, A, B, C):
    """The #126 heptahedron of (O, A, B, C): 10 corners (= lattice-cell common.hepta, exact)."""
    t = lambda P, Q: add(P, mul(Fr(1, 3), sub(Q, P)))
    return [O, t(A, O), t(B, O), t(C, O), t(A, B), t(B, A), t(B, C), t(C, B), t(C, A), t(A, C)]


def steps(T):
    O = T[0]; return [mul(Fr(2, 3), sub(X, O)) for X in T[1:4]]


def flip(T):
    """H'(T): the point reflection of H(T) in the centre of its box (corners 2c - v, 2c = 2O + a1 + a2 + a3)."""
    O = T[0]; a = steps(T); c2 = add(mul(2, O), add(add(a[0], a[1]), a[2]))
    return [sub(c2, v) for v in hepta(*T[:4])]


def shift(T, n):
    a = steps(T); return add(add(mul(n[0], a[0]), mul(n[1], a[1])), mul(n[2], a[2]))


def levels(d):
    return [n for n in itertools.product(range(d + 1), repeat=3) if sum(n) == d]


def build(T, d, windows=True, step=Fr(2, 3)):
    """Pieces of the build of depth d over the cone T: [(kind 'H' or 'W', n, corners)]. step != 2/3 only for the negative control."""
    O = T[0]; a = [mul(step, sub(X, O)) for X in T[1:4]]; H = hepta(*T[:4]); Wp = flip(T) if step == Fr(2, 3) else None
    out = []
    for e in range(d + 1):
        for n in levels(e):
            v = add(add(mul(n[0], a[0]), mul(n[1], a[1])), mul(n[2], a[2]))
            out.append(('H', n, [add(p, v) for p in H]))
            if windows and e <= d - 1: out.append(('W', n, [add(p, v) for p in Wp]))
    return out


def faces_of(kind):
    """Outward faces of H (HF) and of the flip (HF reversed: a point reflection reverses orientation)."""
    return HF if kind == 'H' else [f[::-1] for f in HF]


def gauge_planes(V, F, O):
    """The solid as {x : n_f . (x - O) <= h_f}; gauge g(x) = max_f n_f.(x - O) / h_f (1 on the boundary)."""
    out = []
    for f in F:
        a, b, c = V[f[0]], V[f[1]], V[f[2]]; n = cross(sub(b, a), sub(c, a)); h = dot(n, sub(a, O)); assert h > 0
        out.append((n, h))
    return out


def gauge(G, O, x):
    return max(dot(n, sub(x, O)) / h for n, h in G)


# ---- kinds (#126 / rt_hepta_kinds.py test, exact over Q) ----
def gram_key(P):
    """P = the 10 corners of a placed piece (H or flip); the kept corner is P[0], the three edges from it P[1..3] - P[0].
    Gram matrix up to simultaneous permutation (the canonical min), and the hand (sign of det in the canonical order)."""
    e = [sub(P[k], P[0]) for k in (1, 2, 3)]; M = [[dot(e[p], e[q]) for q in range(3)] for p in range(3)]
    best = None
    for o in itertools.permutations(range(3)):
        k = tuple(M[o[p]][o[q]] for p in range(3) for q in range(p, 3))
        if best is None or k < best[0]: best = (k, o)
    k, o = best; s = det3(*[e[i] for i in o])
    ach = any(all(M[s_[p]][s_[q]] == M[p][q] for p in range(3) for q in range(3)) for s_ in ([1, 0, 2], [2, 1, 0], [0, 2, 1]))
    return k, (0 if ach else (1 if s > 0 else -1))


def dist_key(P):
    """Second, independent invariant: the sorted multiset of squared distances among the 10 corners."""
    return tuple(sorted(dot(sub(p, q), sub(p, q)) for p, q in itertools.combinations(P, 2)))


# ---- exact convex tests on integer coordinates ----
def scale_of(points):
    return lcm(*[x.denominator for p in points for x in p])


def to_int(P, s):
    out = []
    for p in P:
        q = tuple(x * s for x in p); assert all(x.denominator == 1 for x in q); out.append(tuple(int(x) for x in q))
    return out


def planes_int(P, F):
    """Outward planes (n, h) with n.x <= h for the convex piece P (integer corners)."""
    c3 = tuple(sum(p[k] for p in P) for k in range(3)); m = len(P); out = []
    for f in F:
        a, b, c = P[f[0]], P[f[1]], P[f[2]]; n = cross(sub(b, a), sub(c, a)); h = dot(n, a)
        if dot(n, c3) > h * m: n = mul(-1, n); h = -h                 # outward
        assert dot(n, c3) < h * m                                    # centroid strictly inside (face not degenerate)
        for q in f: assert dot(n, P[q]) == h                         # face planar, exactly
        out.append((n, h))
    return out


def edges_of(F): return sorted({tuple(sorted((f[i], f[(i + 1) % len(f)]))) for f in F for i in range(len(f))})


def disjoint_interiors(P, FP, Q, FQ):
    """Separating-axis test, exact: two convex polytopes have disjoint interiors iff some axis among the face normals of either and the
    cross products of their edge directions separates them (projections overlap at most in a point)."""
    ax = [n for n, _ in planes_int(P, FP)] + [n for n, _ in planes_int(Q, FQ)]
    eP = {sub(P[j], P[i]) for i, j in edges_of(FP)}; eQ = {sub(Q[j], Q[i]) for i, j in edges_of(FQ)}
    for u in eP:
        for v in eQ:
            w = cross(u, v)
            if w != (0, 0, 0): ax.append(w)
    for w in ax:
        pp = [dot(w, p) for p in P]; qq = [dot(w, q) for q in Q]
        if max(pp) <= min(qq) or max(qq) <= min(pp): return True
    return False
