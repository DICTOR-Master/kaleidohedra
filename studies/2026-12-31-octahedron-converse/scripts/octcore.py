"""Exact core for affine octahedra Oct(u,v,w) = conv{+-u, +-v, +-w} (centre 0).

Notation.  Q = matrix with rows u, v, w; (a, b, c) = dual basis (columns of Q^-1), so a.u = 1, a.v = a.w = 0, etc.
The face through s1 u, s2 v, s3 w has outer normal s1 a + s2 b + s3 c.  Put
    n0 = a+b+c,  n1 = -a+b+c,  n2 = a-b+c,  n3 = a+b-c,   so  n0 = n1 + n2 + n3,
and m1 = n1, m2 = n2, m3 = n3, m4 = -n0 (m1+m2+m3+m4 = 0).  The m_i are the area vectors of a tetrahedron T(u,v,w)
(Minkowski); this module checks that every interior dihedral angle of the octahedron is pi minus the dihedral angle of T
at the corresponding edge.  All functions are exact (sympy)."""
import itertools
from sympy import Matrix, sqrt, simplify, Rational as R, nsimplify, acos, pi, cos, eye

def dual(u, v, w):
    Q = Matrix.vstack(u.T, v.T, w.T)
    Qi = Q.inv()
    return Qi[:, 0], Qi[:, 1], Qi[:, 2]

def normals(u, v, w):
    a, b, c = dual(u, v, w)
    return {(s1, s2, s3): s1 * a + s2 * b + s3 * c for s1 in (1, -1) for s2 in (1, -1) for s3 in (1, -1)}

def corners(u, v, w):
    return {('u', 1): u, ('u', -1): -u, ('v', 1): v, ('v', -1): -v, ('w', 1): w, ('w', -1): -w}

def edges(u, v, w):
    """the 12 edges: (corner X, corner Y, faces sign triples f, g, interior dihedral cosine, squared length)"""
    N = normals(u, v, w); C = corners(u, v, w); out = []
    names = ['u', 'v', 'w']
    for i, j in itertools.combinations(range(3), 2):
        k = 3 - i - j
        for si in (1, -1):
            for sj in (1, -1):
                f = [0, 0, 0]; f[i] = si; f[j] = sj; g = list(f); f[k] = 1; g[k] = -1
                n, m = N[tuple(f)], N[tuple(g)]
                cs = simplify(-(n.dot(m)) / sqrt(n.dot(n) * m.dot(m)))      # interior angle = pi - angle(outer normals)
                X, Y = C[(names[i], si)], C[(names[j], sj)]
                out.append(((names[i], si), (names[j], sj), tuple(f), tuple(g), cs, simplify((X - Y).dot(X - Y))))
    return out

def tetra_area_vectors(u, v, w):
    a, b, c = dual(u, v, w)
    n0, n1, n2, n3 = a + b + c, -a + b + c, a - b + c, a + b - c
    return [n1, n2, n3, -n0]

def tetra_dihedral_cos(m):
    """tetrahedron with area vectors m[0..3]: interior dihedral cos at edge between faces i, j = -cos angle(m_i, m_j).
    Returned keyed by the face pair {i,j} (faces numbered 1..4); the T-edge joining vertices k,l is opposite to faces k,l,
    i.e. it lies on faces {1..4} - {k,l}."""
    out = {}
    for i, j in itertools.combinations(range(4), 2):
        out[(i + 1, j + 1)] = simplify(-(m[i].dot(m[j])) / sqrt(m[i].dot(m[i]) * m[j].dot(m[j])))
    return out

def gram_det_ok(cosines6):
    """cosines in the order (12,13,14,23,24,34) of a face-pair labelling: Gram matrix [[1, -cos]] determinant"""
    c12, c13, c14, c23, c24, c34 = cosines6
    G = Matrix([[1, -c12, -c13, -c14], [-c12, 1, -c23, -c24], [-c13, -c23, 1, -c34], [-c14, -c24, -c34, 1]])
    return simplify(G.det())
