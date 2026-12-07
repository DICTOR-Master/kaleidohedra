# Exact oxygen cells of cubic/hexagonal ice stackings in RATIONAL coordinates (DICTO 8 Dec 2026, referee fixes). With Claude (Anthropic).
# Ideal geometry a = 1, c = sqrt(8/3). Real point x = S u with S = diag(1, sqrt3, sqrt(2/3)); in u-coordinates every atom is rational:
# positions A (0,0), B (1/2,1/6), C (1,1/3); lattice a1 = (1,0), a2 = (1/2,1/2); layer i at u_z = i, its upper atom at i + 3/4.
# Real dot products are u-dot products with the metric G = diag(1, 3, 2/3), so every bisector plane v.G.u = v.G.v/2 is rational and
# every Voronoi corner is solved EXACTLY (Fractions). Real volume = sqrt2 x (u-volume), since det S = sqrt2.
# Imported by exact_census.py and exact_key.py; not run alone.
# exact_cell: cell of atom k of layer i from the atoms of layers i-3..i+3 within squared distance d2, with the certificate 4 R2 < d2.
import itertools
from fractions import Fraction as Fr
import numpy as np
from scipy.spatial import HalfspaceIntersection
G = (Fr(1), Fr(3), Fr(2, 3)); SF = np.array([1.0, 3 ** .5, (2 / 3) ** .5])
POS = {'A': (Fr(0), Fr(0)), 'B': (Fr(1, 2), Fr(1, 6)), 'C': (Fr(1), Fr(1, 3))}
A1, A2 = (Fr(1), Fr(0)), (Fr(1, 2), Fr(1, 2))
def dot(p, q): return sum(G[t] * p[t] * q[t] for t in range(3))
def sub(p, q): return tuple(p[t] - q[t] for t in range(3))
def add(p, q): return tuple(p[t] + q[t] for t in range(3))
def atom(word, i, k, m=0, n=0, i0=0):
    """atom k (0 lower, 1 upper) of layer i (word index i - i0), column shifted by m a1 + n a2."""
    x, y = POS[word[i - i0]]
    return (x + m * A1[0] + n * A2[0], y + m * A1[1] + n * A2[1], Fr(i) + (Fr(3, 4) if k else 0))
def solve3(M, r):
    d = (M[0][0] * (M[1][1] * M[2][2] - M[1][2] * M[2][1]) - M[0][1] * (M[1][0] * M[2][2] - M[1][2] * M[2][0])
         + M[0][2] * (M[1][0] * M[2][1] - M[1][1] * M[2][0]))
    if d == 0: return None
    out = []
    for c in range(3):
        Mc = [[r[a] if b == c else M[a][b] for b in range(3)] for a in range(3)]
        out.append((Mc[0][0] * (Mc[1][1] * Mc[2][2] - Mc[1][2] * Mc[2][1]) - Mc[0][1] * (Mc[1][0] * Mc[2][2] - Mc[1][2] * Mc[2][0])
                    + Mc[0][2] * (Mc[1][0] * Mc[2][1] - Mc[1][1] * Mc[2][0])) / d)
    return tuple(out)
def cell(X, nbrs):
    """Exact Voronoi cell of atom X among nbrs (list of rational points). Returns dict with corners (relative to X), faces
    (neighbour index -> corner indices in cyclic order), exact checks, u-volume, squared circumradius."""
    V = [sub(q, X) for q in nbrs if q != X]
    rows = [tuple(G[t] * v[t] for t in range(3)) for v in V]; rhs = [dot(v, v) / 2 for v in V]
    Nf = np.array([[float(r[t]) / SF[t] for t in range(3)] for r in rows]); df = np.array([float(h) for h in rhs])
    HP = HalfspaceIntersection(np.c_[Nf, -df], np.zeros(3)).intersections
    C = []
    for p in HP:
        on = [q for q in range(len(V)) if abs(Nf[q] @ p - df[q]) < 1e-7]
        for tri in itertools.combinations(on, 3):
            x = solve3([rows[q] for q in tri], [rhs[q] for q in tri])
            if x is not None: break
        if x not in C: C.append(x)
    inside = all(sum(rows[q][t] * x[t] for t in range(3)) <= rhs[q] for x in C for q in range(len(V)))
    faces = {}
    for q in range(len(V)):
        on = [a for a, x in enumerate(C) if sum(rows[q][t] * x[t] for t in range(3)) == rhs[q]]
        if len(on) >= 3:
            P3 = np.array([[float(C[a][t]) * SF[t] for t in range(3)] for a in on]); ctr = P3.mean(0)
            n = Nf[q] / np.linalg.norm(Nf[q]); u = P3[0] - ctr; u /= np.linalg.norm(u); w = np.cross(n, u)
            faces[q] = [on[s] for s in np.argsort(np.arctan2((P3 - ctr) @ w, (P3 - ctr) @ u))]
    E = sum(len(f) for f in faces.values()) // 2
    deg_ok = all(sum(1 for f in faces.values() if a in f) >= 3 for a in range(len(C)))
    euler = len(C) - E + len(faces) == 2
    vol = Fr(0)                                       # cone from the atom (inside), fan on each face; u-volume
    for f in faces.values():
        for s in range(1, len(f) - 1):
            p, q, r = C[f[0]], C[f[s]], C[f[s + 1]]
            vol += abs(p[0] * (q[1] * r[2] - q[2] * r[1]) - p[1] * (q[0] * r[2] - q[2] * r[0]) + p[2] * (q[0] * r[1] - q[1] * r[0])) / 6
    R2 = max(dot(x, x) for x in C)
    return dict(corners=C, faces=faces, nbr=V, inside=inside, euler=euler, deg_ok=deg_ok, vol=vol, R2=R2,
                sizes=tuple(sorted(len(f) for f in faces.values())))

D2 = Fr(169, 24)
def window_atoms(word, i, w, i0=0):
    return [atom(word, j, k, m, n, i0) for j in range(i - w, i + w + 1) for k in (0, 1) for m in range(-5, 6) for n in range(-5, 6)]
def exact_cell(word, i, k, w=3, i0=0, d2=D2):
    X = atom(word, i, k, 0, 0, i0)
    nb = [q for q in window_atoms(word, i, w, i0) if q != X and dot(sub(q, X), sub(q, X)) < d2]
    Cl = cell(X, nb); Cl['cert'] = 4 * Cl['R2'] < d2; Cl['X'] = X
    return Cl
hl = lambda w, j: 'h' if w[j - 1] == w[j + 1] else 'c'
