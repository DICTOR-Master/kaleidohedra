# Shared pieces for the truncated-icosahedron heptahedra study (6 Dec 2026). With Claude (Anthropic). Double precision.
# The truncated icosahedron with edge 1 (corners: the even permutations of (0, +-1, +-3 phi), (+-1, +-(2 + phi), +-2 phi),
# (+-phi, +-2, +-(2 phi + 1)), halved); the regular dodecahedron (control, as in the Penta-die study); the tetrahedra from the centre
# (O, F, a, b), F the mean of a face's corners and ab one of its edges; the #126 cut (outer corners by a third, O kept); the LP overlap
# depth of two convex pieces (as penta_shells.py of studies/2026-12-05-penta-die-heptahedra).
import itertools, numpy as np
from scipy.spatial import ConvexHull
from scipy.optimize import linprog

phi = (1 + 5 ** .5) / 2
EVEN = [(0, 1, 2), (1, 2, 0), (2, 0, 1)]

def even_perms(base):
    out = set()
    for signs in itertools.product((1, -1), repeat=3):
        p = tuple(s * b for s, b in zip(signs, base))
        for e in EVEN: out.add(tuple(round(p[i], 12) for i in e))
    return sorted(out)

def faces_of(V):
    """Faces of a convex polytope as corner cycles (wound counter-clockwise seen from outside)."""
    h = ConvexHull(V); pl = {}
    for eq, s in zip(h.equations, h.simplices): pl.setdefault(tuple(np.round(eq, 6)), set()).update(s)
    F = []
    for k, idx in pl.items():
        idx = list(idx); n = np.array(k[:3]); c = V[idx].mean(0); e1 = V[idx[0]] - c; e1 /= np.linalg.norm(e1); e2 = np.cross(n, e1)
        idx.sort(key=lambda i: np.arctan2((V[i] - c) @ e2, (V[i] - c) @ e1)); F.append(idx)
    return F

def truncated_icosahedron():
    V = np.array(even_perms((0, 1, 3 * phi)) + even_perms((1, 2 + phi, 2 * phi)) + even_perms((phi, 2, 2 * phi + 1)), float) / 2
    return V, faces_of(V)

def dodecahedron():
    V = np.array(list(itertools.product((1, -1), repeat=3)) + [p for s1 in (1, -1) for s2 in (1, -1) for p in ((0, s1 / phi, s2 * phi), (s1 / phi, s2 * phi, 0), (s2 * phi, 0, s1 / phi))], float)
    return V, faces_of(V)

def tets(V, F):
    out = []
    for f in F:
        c = V[f].mean(0)
        for k in range(len(f)): out.append(np.array([np.zeros(3), c, V[f[k]], V[f[(k + 1) % len(f)]]]))
    return out

def cut(T, r=1 / 3):
    return np.array([T[0]] + [(1 - r) * T[x] + r * T[y] for x in (1, 2, 3) for y in range(4) if y != x])

def flip(T):
    """The piece's point reflection through the centre of its parallelepiped (edges (2/3)(X - O)): turned over onto its hexagon."""
    a = [(2 / 3) * (T[i] - T[0]) for i in (1, 2, 3)]; c = T[0] + sum(a) / 2; return 2 * c - cut(T)

def shell_copies(core, seen=None):
    """DICTO's shell rule: each piece's copies moved by (2/3)(X - centre corner) for its three cut corners X; duplicates removed."""
    seen = seen if seen is not None else {tuple(np.round(T.ravel(), 7)) for T in core}; new = []
    for T in core:
        for x in (1, 2, 3):
            U = T + (2 / 3) * (T[x] - T[0]); k = tuple(np.round(U.ravel(), 7))
            if k not in seen: seen.add(k); new.append(U)
    return new

def depth(A, B):
    """Largest ball radius inside both convex hulls (0 when they do not overlap): the LP overlap depth."""
    Eq = np.vstack([ConvexHull(A).equations, ConvexHull(B).equations]); n = np.linalg.norm(Eq[:, :3], axis=1)
    r = linprog([0, 0, 0, -1], A_ub=np.c_[Eq[:, :3], n], b_ub=-Eq[:, 3], bounds=[(None, None)] * 3 + [(0, None)])
    return r.x[3] if r.success else 0.0
