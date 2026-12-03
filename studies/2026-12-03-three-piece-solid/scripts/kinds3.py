# Kinds for the three-piece solid (DICTO 3 Dec 2026, with Claude (Anthropic)), for the exact torus SAT search of
# studies/2026-11-21-rt-pyramids-sat (tsat.py, geom.py, copied unchanged). Coordinates are integers: the regular tetrahedron
# 9*(1,1,1), 9*(1,-1,-1), 9*(-1,1,-1), 9*(-1,-1,1); the bipyramid centre O = 3*(-1,-1,-1) (centroid of the base face).
#   THREE: the solid (three heptahedra round the apex N, in place) in every orientation given by the 48 signed permutation
#          matrices (the cube group; the solid's own symmetry leaves 8 distinct), translations in the lattice spanned by
#          the vertex differences of all these orientations (module basis E computed by HNF).
#   HEPTA: one of its heptahedra the same way (positive control: #126 Corollary 2 proves it tiles).
import itertools, numpy as np, sympy as sp
from fractions import Fraction as Fr
import geom
T4 = [np.array(v) * 9 for v in ((1, 1, 1), (1, -1, -1), (-1, 1, -1), (-1, -1, 1))]
Nn, A = T4[0], T4[1:]; O = np.array((-3, -3, -3))
def piece(Ok, F):
    pts = [Ok]
    for i, X in enumerate(F):
        for Y in [Ok] + [F[j] for j in range(3) if j != i]:
            d = Y - X; assert (d % 3 == 0).all(); pts.append(X + d // 3)
    return pts
PIECES = [piece(O, [A[i], A[(i + 1) % 3], Nn]) for i in range(3)]
def mirror(p):                                   # reflection in the base plane x + y + z = -9 (the nine-gon's plane)
    s = int(p.sum()) + 9; assert s % 3 == 0; return p - (2 * s // 3) * np.array((1, 1, 1))
BOTTOM = [[mirror(q) for q in P] for P in PIECES]   # the other half of the bipyramid's six pieces
#   BODY: the two copies glued on the nine-gon = the bipyramid's six heptahedra (its body)
def hull_vertices(P):
    P = [tuple(int(c) for c in p) for p in P]; P = sorted(set(P)); M = np.array(P)
    keep = []
    for i, p in enumerate(M):                    # a vertex is not in the convex hull of the others: exact LP-free test via
        others = np.delete(M, i, 0)              # supporting planes through triples of points
        ok = False
        for a, b, c in itertools.combinations(range(len(M)), 3):
            if i not in (a, b, c): continue
            n = np.cross(M[b] - M[a], M[c] - M[a])
            if not n.any(): continue
            s = (M - M[a]) @ n
            if (s <= 0).all() or (s >= 0).all():
                on = [j for j in range(len(M)) if s[j] == 0]
                # p is a vertex of this face polygon if it is extreme in the face
                Q = M[on]; idx = on.index(i)
                if all(np.cross(Q[k] - Q[idx], Q[l] - Q[idx]) @ n != 0 or ((Q[k] - Q[idx]) @ (Q[l] - Q[idx]) <= 0) is False for k in range(len(Q)) for l in range(len(Q)) if False): pass
                # extreme in the face: some direction in the face plane has p as the unique maximiser
                for d in itertools.product(range(-3, 4), repeat=3):
                    d = np.array(d); d = d - n * (d @ n) / (n @ n)
                    vals = Q @ d
                    if vals[idx] > max(np.delete(vals, idx), default=-1e18) + 1e-9: ok = True; break
                if ok: break
        if ok: keep.append(p)
    return np.array(keep)
def orientations(V):
    out, seen = [], set()
    for perm in itertools.permutations(range(3)):
        for sg in itertools.product((1, -1), repeat=3):
            M = np.zeros((3, 3), int)
            for r in range(3): M[r, perm[r]] = sg[r]
            W = V @ M.T; key = tuple(sorted(map(tuple, W)))
            if key not in seen: seen.add(key); out.append(W)
    return out
def module_basis(orients):
    vecs = sp.Matrix([list(w - W[0]) for W in orients for w in W])
    from sympy.matrices.normalforms import hermite_normal_form
    H = hermite_normal_form(vecs.T).T       # rows span the same lattice
    B = [list(H.row(i)) for i in range(H.rows) if any(H.row(i))]
    assert len(B) == 3, B
    return np.array(B, dtype=np.int64)
def kind_data_new(kind):
    if kind not in ('THREE', 'HEPTA', 'BODY'): return OLD(kind)
    V = hull_vertices({'THREE': sum(PIECES, []), 'HEPTA': PIECES[0], 'BODY': sum(PIECES + BOTTOM, [])}[kind])
    Os = orientations(V); B = module_basis(Os)
    Binv = np.linalg.inv(B.T.astype(float))
    E = np.array([[[int(B[i][c]), 0] for c in range(3)] for i in range(3)], dtype=np.int64)
    T = []
    for W in Os:
        W = W - W[0]                                     # row 0 = a vertex, placed at the class point
        n = np.rint(W @ Binv.T).astype(np.int64); assert (n @ B == W).all()
        T.append(n)
    return E, T
OLD = geom.kind_data
geom.kind_data = kind_data_new
