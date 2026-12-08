# DICTO · dictospheres.com — shared geometry for the heptahedral sphere (DICTO 9 Dec 2026: "would be a useful neutral piece", "generic
# base piece perhaps"). With Claude (Anthropic).
# The class-I geodesic icosahedron of frequency f (Buckminster Fuller's geodesic polyhedra; the triangulation behind the cages of Goldberg
# and of Caspar and Klug): each face of the icosahedron cut into f^2 triangles, the points (iA + jB + kC)/f (i + j + k = f) pushed out to
# the circumsphere. Coordinates in mpmath at 50 digits (exact data in Q(sqrt5) before the push); the icosahedral group I_h (120 matrices,
# float, used only to say which point or face goes where); the #126 cut; Gram kind keys; meshes for render3d.py.
import itertools, os, sys
import numpy as np
import mpmath as mp
mp.mp.dps = 50

HERE = os.path.dirname(os.path.abspath(__file__)); STUDY = os.path.join(HERE, '..'); STUDIES = os.path.join(STUDY, '..')
LCF = os.path.join(STUDIES, '2026-12-08-lattice-cell-figures', 'scripts')
PHI = (1 + mp.sqrt(5)) / 2


def icosa():
    """The 12 vertices (0, +-1, +-phi) and cyclic shifts (mp), and the 20 faces as index triples (unoriented)."""
    base = [(0, s, t * PHI) for s in (1, -1) for t in (1, -1)]
    V = [tuple(mp.mpf(0) + w[(k - c) % 3] for k in range(3)) for c in range(3) for w in base]
    F = [t for t in itertools.combinations(range(12), 3) if all(abs(d2(V[a], V[b]) - 4) < 1e-30 for a, b in itertools.combinations(t, 2))]
    assert len(F) == 20
    return V, F


def dot(u, v): return sum(a * b for a, b in zip(u, v))
def sub(u, v): return tuple(a - b for a, b in zip(u, v))
def add(u, v): return tuple(a + b for a, b in zip(u, v))
def mul(s, u): return tuple(s * a for a in u)
def d2(u, v): w = sub(u, v); return dot(w, w)
def cross(u, v): return (u[1] * v[2] - u[2] * v[1], u[2] * v[0] - u[0] * v[2], u[0] * v[1] - u[1] * v[0])
def det3(a, b, c): return dot(a, cross(b, c))
def fl(u): return np.array([float(x) for x in u])


def geodesic(f):
    """Class-I geodesic icosahedron of frequency f on the sphere of radius R = |(0, 1, phi)|.
    Returns P (list of mp points), T (triangles as index triples, oriented outward), bary (for each point: one (face, i, j, k))."""
    V, F = icosa(); R = mp.sqrt(1 + PHI ** 2)
    P, key, bary, T = [], {}, [], []
    def pt(fa, i, j, k):
        A, B, C = (V[x] for x in F[fa]); v = mul(mp.mpf(1) / f, add(add(mul(i, A), mul(j, B)), mul(k, C)))
        v = mul(R / mp.sqrt(dot(v, v)), v); q = tuple(round(float(x), 9) + 0.0 for x in v)
        if q not in key: key[q] = len(P); P.append(v); bary.append((fa, i, j, k))
        return key[q]
    for fa in range(20):
        g = {(i, j): pt(fa, i, j, f - i - j) for i in range(f + 1) for j in range(f + 1 - i)}
        for i in range(f):
            for j in range(f - i):
                T.append([g[i, j], g[i + 1, j], g[i, j + 1]])
                if i + j < f - 1: T.append([g[i + 1, j], g[i + 1, j + 1], g[i, j + 1]])
    for t in T:                                     # orient outward
        if det3(P[t[0]], P[t[1]], P[t[2]]) < 0: t[1], t[2] = t[2], t[1]
    assert len(P) == 10 * f * f + 2 and len(T) == 20 * f * f
    return P, [tuple(t) for t in T], bary, R


def group():
    """I_h as 120 float matrices: the cyclic shift, the sign changes and the turn by 72 degrees about the vertex (0, 1, phi)."""
    ph = float(PHI); ax = np.array([0, 1, ph]); ax /= np.linalg.norm(ax); c, s = np.cos(2 * np.pi / 5), np.sin(2 * np.pi / 5)
    K = np.array([[0, -ax[2], ax[1]], [ax[2], 0, -ax[0]], [-ax[1], ax[0], 0]]); R5 = np.eye(3) + s * K + (1 - c) * K @ K
    gens = [np.roll(np.eye(3), 1, axis=0), R5] + [np.diag(d) for d in ((-1, 1, 1), (1, -1, 1), (1, 1, -1))]
    G = [np.eye(3)]; seen = {tuple(np.round(np.eye(3), 6).ravel())}; i = 0
    while i < len(G):
        for g in gens:
            h = g @ G[i]; k = tuple(np.round(h, 6).ravel())
            if k not in seen: seen.add(k); G.append(h)
        i += 1
    assert len(G) == 120, len(G)
    return G


def orbits(G, pts, items):
    """Orbit labels of items (tuples of point indices, compared as sets) under G acting on the float points pts."""
    look = {tuple(np.round(p, 6) + 0.0): i for i, p in enumerate(pts)}
    perms = []
    for g in G:
        Q = pts @ g.T; perms.append([look[tuple(np.round(q, 6) + 0.0)] for q in Q])
    idx = {frozenset(t): n for n, t in enumerate(items)}; lab = [-1] * len(items); reps = []
    for n, t in enumerate(items):
        if lab[n] >= 0: continue
        reps.append(n)
        for p in perms: lab[idx[frozenset(p[x] for x in t)]] = len(reps) - 1
    stab = [[g for g, p in zip(G, perms) if frozenset(p[x] for x in items[r]) == frozenset(items[r])] for r in reps]
    return lab, reps, stab


def gram(vs):
    return [[dot(vs[p], vs[q]) for q in range(len(vs))] for p in range(len(vs))]


def hepta_key(A, B, C, nd=30):
    """Kind key of the heptahedron of (0, A, B, C): Gram matrix of A, B, C up to simultaneous permutation, rounded to nd digits."""
    M = gram([A, B, C]); sc = mp.mpf(10) ** nd
    return min(tuple(int(mp.nint(M[o[p]][o[q]] * sc)) for p in range(3) for q in range(p, 3)) for o in itertools.permutations(range(3)))


def hepta_hand(A, B, C):
    """Achiral iff a transposition of A, B, C keeps the Gram matrix (#126 test, rt_hepta_chirality.py). Returns (min transposition
    defect, hand = sign of det of the vectors in the order giving the smallest key)."""
    vs = [A, B, C]; M = gram(vs)
    defect = min(max(abs(M[s[p]][s[q]] - M[p][q]) for p in range(3) for q in range(3))
                 for s in ([1, 0, 2], [2, 1, 0], [0, 2, 1]))
    sc = mp.mpf(10) ** 30
    o = min(itertools.permutations(range(3)), key=lambda o: tuple(int(mp.nint(M[o[p]][o[q]] * sc)) for p in range(3) for q in range(p, 3)))
    return defect, (1 if det3(*[vs[i] for i in o]) > 0 else -1)


def hepta(O, A, B, C):
    """The #126 heptahedron of (O, A, B, C), corners A, B, C cut at a third: 10 corners, 7 faces (outward). (= lattice-cell common.hepta)"""
    O, A, B, C = (np.asarray(x, float) for x in (O, A, B, C))
    t = lambda P, Q: P + (Q - P) / 3
    V = np.array([O, t(A, O), t(B, O), t(C, O), t(A, B), t(B, A), t(B, C), t(C, B), t(C, A), t(A, C)])
    F = [[0, 1, 4, 5, 2], [0, 2, 6, 7, 3], [0, 3, 8, 9, 1], [4, 5, 6, 7, 8, 9], [1, 9, 4], [2, 5, 6], [3, 7, 8]]
    c = V.mean(0); out = []
    for f in F:
        n = np.cross(V[f[1]] - V[f[0]], V[f[2]] - V[f[0]])
        out.append(f if n @ (V[f[0]] - c) > 0 else f[::-1])
    return V, out


def merged_faces(V, tol=1e-9):
    """Faces of the convex hull of V (float) with coplanar triangles merged: [(normal, offset, ordered corner indices)]."""
    from scipy.spatial import ConvexHull
    H = ConvexHull(V); out = []
    for eq in H.equations:
        n, h = eq[:3], -eq[3]
        if any(np.allclose(n, m, atol=tol) and abs(h - g) < tol for m, g, _ in out): continue
        on = [i for i in range(len(V)) if abs(V[i] @ n - h) < 1e-7]
        c = V[on].mean(0); u = V[on[0]] - c; u /= np.linalg.norm(u); w = np.cross(n, u)
        on.sort(key=lambda i: np.arctan2((V[i] - c) @ w, (V[i] - c) @ u)); out.append((n, h, on))
    return out, H.volume
