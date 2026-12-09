# DICTO · dictospheres.com — Pacioli-style solids from hexagons (DICTO 9 Dec 2026: "in the same way that more of Pacioli's rectangles
# form an icosahedron through repetition and rotation"). Shared machinery: exact groups T, O, I and their full groups Td, Th, Oh, Ih
# (Q(√5), cube edge 2, the dodecahedron of Euclid's roofs); copies of a centred polygon turned in its plane by θ and repeated by a
# group; exact hull certification (coplanarity exact, strict inequalities by interval arithmetic). With Claude (Anthropic).
import itertools, math, os, sys
from fractions import Fraction as Fr
import numpy as np
from scipy.spatial import ConvexHull
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, HERE)
from field import K, PHI, IPHI, SQ2, vec, sub, add, scl, dot, cross, matvec, matmul, det3, fl


def mat_eq(A, B): return all(A[i][j] == B[i][j] for i in range(3) for j in range(3))
def mkey(A): return tuple(A[i][j].v for i in range(3) for j in range(3))
def det(A): return det3(A[0], A[1], A[2])
I3 = [[K(int(i == j)) for j in range(3)] for i in range(3)]
NEG = [[K(-int(i == j)) for j in range(3)] for i in range(3)]


def signed_perms():
    out = []
    for p in itertools.permutations(range(3)):
        for s in itertools.product((1, -1), repeat=3):
            M = [[K(s[i] if p[i] == j else 0) for j in range(3)] for i in range(3)]
            out.append(M)
    return out


def closure(gens):
    G = {mkey(I3): I3}; frontier = [I3]
    while frontier:
        nf = []
        for A in frontier:
            for g in gens:
                B = matmul(g, A); k = mkey(B)
                if k not in G: G[k] = B; nf.append(B)
        frontier = nf
    return list(G.values())


SP = signed_perms()
O = [M for M in SP if det(M) == 1]
T = [M for M in O if sum(1 for i in range(3) for j in range(3) if M[i][j] == -1) % 2 == 0]
# a 5-fold rotation of the dodecahedron: about the face axis (φ, 0, 1)... built as the rotation taking corner triples to corner triples
def _icosa():
    from dodeca import V, EDGES
    def inv3(A):
        d = det(A); C = [[None] * 3 for _ in range(3)]
        for i in range(3):
            for j in range(3):
                m = [[A[r][c] for c in range(3) if c != j] for r in range(3) if r != i]
                C[j][i] = (m[0][0] * m[1][1] - m[0][1] * m[1][0]) * ((-1) ** (i + j)) / d
        return C
    nb = {i: [j for a, b in EDGES for j in ((b,) if a == i else (a,) if b == i else ())] for i in range(20)}
    i0 = 0; j0, k0 = nb[0][0], nb[0][1]
    Mv = [[V[c][r] for c in (i0, j0, k0)] for r in range(3)]; Mi = inv3(Mv)
    Vs = {tuple(x.v for x in v) for v in V}; G = {}
    for i in range(20):
        for j in nb[i]:
            for k in nb[i]:
                if k == j: continue
                W = [[V[c][r] for c in (i, j, k)] for r in range(3)]
                R = matmul(W, Mi)
                if det(R) != 1: continue
                if all(tuple(x.v for x in matvec(R, v)) in Vs for v in V): G[mkey(R)] = R
    return list(G.values())
I = _icosa()
assert len(T) == 12 and len(O) == 24 and len(I) == 60
assert all(any(mat_eq(t, g) for g in I) for t in T)            # T of the cube lies in the dodecahedron's I
neg = lambda A: [[-x for x in r] for r in A]
Th = T + [neg(g) for g in T]; Oh = O + [neg(g) for g in O]; Ih = I + [neg(g) for g in I]
Td = T + [neg(g) for g in O if not any(mat_eq(g, t) for t in T)]
GROUPS = {'T': T, 'Td': Td, 'Th': Th, 'O': O, 'Oh': Oh, 'I': I, 'Ih': Ih}
FAMILY = {'T': 'T', 'Td': 'T', 'Th': 'T', 'I': 'T', 'Ih': 'T', 'O': 'O', 'Oh': 'O'}   # which axis placement (2-fold axes x or (1,-1,0))
for nm, G in GROUPS.items(): assert len(set(mkey(g) for g in G)) == len(G), nm
GF = {nm: np.array([[[float(x) for x in r] for r in g] for g in G]) for nm, G in GROUPS.items()}


# ---------- copies --------------------------------------------------------------------------------------------------------------
def orbit_data(A, m, G):
    """A: exact centred polygon corners (in the plane ⊥ integer axis m); returns float arrays (Af, Bf) of shape (|G|·k, 3) with
    corner(θ) = cosθ·Af + (sinθ/|m|)·Bf, and labels (g index, corner index). B = m × A (turning by θ about m)."""
    Bv = [cross(m, a) for a in A]
    Gf = np.array([[[float(x) for x in r] for r in g] for g in G])
    Af = np.einsum('gij,kj->gki', Gf, np.array([fl(a) for a in A])).reshape(-1, 3)
    Bf = np.einsum('gij,kj->gki', Gf, np.array([fl(b) for b in Bv])).reshape(-1, 3)
    lab = [(gi, k) for gi in range(len(G)) for k in range(len(A))]
    return Af, Bf, lab


def merged_faces(P, tol=1e-9):
    """Faces of the hull of P (float) with coplanar facets merged; returns list of sorted vertex-index tuples and the extreme indices."""
    h = ConvexHull(P)
    eq = h.equations; n = len(h.simplices); par = list(range(n))
    def f(x):
        while par[x] != x: par[x] = par[par[x]]; x = par[x]
        return x
    for i in range(n):
        for j in h.neighbors[i]:
            if np.abs(eq[i] - eq[j]).max() < tol: par[f(i)] = f(j)
    groups = {}
    for i in range(n): groups.setdefault(f(i), set()).update(h.simplices[i].tolist())
    # include every point lying on a merged face plane (coplanar but dropped by qhull is not extreme, but record on-plane points)
    faces = [tuple(sorted(s)) for s in groups.values()]
    return faces, sorted(set(h.vertices.tolist()))


# ---------- exact hull certification ------------------------------------------------------------------------------------------
def certify_hull(P, faces_idx):
    """P: exact points (lists of an exact number type with iszero(), sign()); faces_idx: candidate faces (index tuples, from a float
    hull). Certifies exactly: each face's points coplanar; every other point strictly on the inner side; returns (ok, info)."""
    n = len(P); info = []
    for F in faces_idx:
        a = P[F[0]]
        # three non-collinear corners of the face
        nrm = None
        for b, c in itertools.combinations(F[1:], 2):
            w = cross(sub(P[b], a), sub(P[c], a))
            if not all(x.iszero() for x in w): nrm = w; break
        if nrm is None: return False, ('degenerate face', F)
        for j in F:
            if not dot(nrm, sub(P[j], a)).iszero(): return False, ('not coplanar', F, j)
        sg = None
        for j in range(n):
            if j in F: continue
            s = dot(nrm, sub(P[j], a)).sign()
            if s == 0: return False, ('extra coplanar point', F, j)
            if sg is None: sg = s
            elif s != sg: return False, ('not a supporting plane', F, j)
    return True, None


def polygon_order(P, F):
    """Cyclic order of face F (indices) using floats."""
    X = np.array([[float(x) for x in P[i]] for i in F]); c = X.mean(0)
    nrm = np.cross(X[1] - X[0], X[2] - X[0])
    for t in range(len(F)):
        for u in range(t + 1, len(F)):
            w = np.cross(X[t] - c, X[u] - c)
            if np.linalg.norm(w) > np.linalg.norm(nrm): nrm = w
    nrm /= np.linalg.norm(nrm)
    if nrm @ c < 0: nrm = -nrm
    u = X[0] - c; u /= np.linalg.norm(u); v = np.cross(nrm, u)
    ang = [math.atan2((x - c) @ v, (x - c) @ u) for x in X]
    return [F[i] for i in np.argsort(ang)]


# ---------- Pacioli controls --------------------------------------------------------------------------------------------------
def pacioli_points(tau):
    """Golden rectangle (0, ±1, ±φ) in the plane x = 0, turned by tanθ = tau (exact) about x, repeated by T. Points up to the common
    factor cosθ. Distinct points returned."""
    R = [vec(0, s1, s2 * PHI) for s1 in (1, -1) for s2 in (1, -1)]
    m = vec(1, 0, 0); pts = {}
    for g in T:
        for a in R:
            p = matvec(g, add(a, scl(K.of(tau), cross(m, a))))
            pts[tuple(x.v for x in p)] = p
    return list(pts.values())


def hull_exact(P, tol=1e-9):
    Pf = np.array([[float(x) for x in p] for p in P]); faces, ext = merged_faces(Pf, tol)
    ok, why = certify_hull(P, faces)
    return ok, faces, ext, why


def controls(verbose=True):
    ok = True
    P = pacioli_points(0); good, faces, ext, why = hull_exact(P)
    sizes = sorted(len(f) for f in faces)
    E = {tuple(sorted((f[i], f[j]))) for f in faces for i, j in itertools.combinations(range(len(f)), 2)}
    L = {dot(sub(P[a], P[b]), sub(P[a], P[b])) for a, b in E}
    pos = good and len(P) == 12 and len(ext) == 12 and sizes == [3] * 20 and L == {K(4)}
    if verbose: print('Pacioli positive control (golden rectangles, T, θ = 0): corners', len(P), 'faces', len(faces), 'edge² set', L, '->', 'ok' if pos else 'FAIL')
    P = pacioli_points(Fr(1, 3)); good, faces, ext, why = hull_exact(P)
    negc = good and len(P) == 24 and all(len(f) == 3 for f in faces)
    if verbose: print('Pacioli negative control (tanθ = 1/3): corners', len(P), 'faces', len(faces), 'all triangles, certified:', negc)
    return pos and negc


if __name__ == '__main__':
    print('groups:', {k: len(v) for k, v in GROUPS.items()})
    print('FINAL ok' if controls() else 'FINAL FAIL')
