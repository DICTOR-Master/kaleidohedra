"""Float evaluation of the g23lib cells (and the controls) over their parameters, with the combinatorics of an exact reference
member (corners re-solved from the same three sites; a member whose corners leave any near halfspace is refused).
Models:
  14II   Dirichlet (c, s) of g23lib '14II' in the true metric (z scaled by sqrt c): Goldberg's asymmetry s and axial stretch c
  14Ibct control: the same with s = 0 (no asymmetry; c free): body-centred tetragonal Voronoi cell
  14Iaff control: the regular truncated octahedron (bcc, c = 1, s = 0) stretched along its axis by nu (an affine 14-I)
  14III  Dirichlet of g23lib '14III' (hcp, c < 1/3), true metric
  14IIIg control: the rhombohedral (ABC) arrangement (i + n/3, j + n/3, n), same metric (the 'gyro' trigonal cell; lattice Voronoi)
With Claude (Anthropic)."""
import numpy as np
from fractions import Fraction as Fr
import g14lib as L, g23lib as M

def lab_sites(kind, R=3):
    out = []
    for m in range(-R, R + 1):
        for i in range(-2 * R, 2 * R + 1):
            for j in range(-2 * R, 2 * R + 1):
                if kind == '14II': out += [(2 * i, 2 * j, 2 * m, 0), (2 * i + 1, 2 * j + 1, 2 * m + 1, 1)]
                elif kind == '14III': out += [(i, j, 2 * m, 0), (i, j, 2 * m + 1, 1)]
                else:
                    for n in (3 * m, 3 * m + 1, 3 * m + 2): out.append((i, j, n, n % 3))
    return [l for l in out if l != (0, 0, 0, 0)]

def pos(kind, l, s):
    x, y, n, k = l
    if kind == '14II': return (x, y, n - s if k else n)
    if kind == '14III': return (x + k / 3, y + k / 3, n)
    return (x + k / 3, y + k / 3, n)

def gram(kind, c):
    return np.array([[1, 0, 0], [0, 1, 0], [0, 0, c]], float) if kind == '14II' else np.array([[1, .5, 0], [.5, 1, 0], [0, 0, c]], float)

def true(kind, P, c):
    P = np.asarray(P, float)
    if kind == '14II': return np.c_[P[:, 0], P[:, 1], P[:, 2] * np.sqrt(c)]
    return np.c_[P[:, 0] + P[:, 1] / 2, P[:, 1] * np.sqrt(3) / 2, P[:, 2] * np.sqrt(c)]

class Model:
    def __init__(self, kind, c_ref, s_ref=Fr(0), R=2):
        self.kind = kind; self.labs = lab_sites(kind, R)
        G = [[Fr(1), Fr(0), Fr(0)], [Fr(0), Fr(1), Fr(0)], [Fr(0), Fr(0), c_ref]] if kind == '14II' else [[Fr(1), Fr(1, 2), Fr(0)], [Fr(1, 2), Fr(1), Fr(0)], [Fr(0), Fr(0), c_ref]]
        def epos(l):
            x, y, n, k = l
            if kind == '14II': return (Fr(x), Fr(y), Fr(n) - s_ref if k else Fr(n))
            return (Fr(x) + Fr(k, 3), Fr(y) + Fr(k, 3), Fr(n))
        H = []
        for l in self.labs:
            p = epos(l); nv = tuple(sum(p[i] * G[i][t] for i in range(3)) for t in range(3)); H.append((nv, M.q(G, p, p) / 2, l))
        H.sort(key=lambda h: h[1]); self.H = H
        Vs, tight = L.polytope(H); F = L.faces(Vs, tight)
        self.fr, self.F = L.row(Vs, F), F
        used = sorted({m for ms in tight.values() for m in ms}); self.used = [H[m][2] for m in used]
        idx = {v: i for i, v in enumerate(Vs)}
        self.tri = []
        for v in Vs:
            ms = tight[v]; ok = None
            for a in range(len(ms)):
                for b in range(a + 1, len(ms)):
                    for d in range(b + 1, len(ms)):
                        if L.det3(H[ms[a]][0], H[ms[b]][0], H[ms[d]][0]) != 0 and ok is None: ok = (H[ms[a]][2], H[ms[b]][2], H[ms[d]][2])
            self.tri.append(ok)
        self.faces = [[idx[v] for v in cyc] for cyc in F.values()]
        r2 = max(M.q(G, v, v) for v in Vs); self.near = [h[2] for h in H if h[1] <= 2 * r2 * 4]
    def corners(self, c, s=0.0, tol=1e-9):
        G = gram(self.kind, c)
        def pl(l):
            p = np.array(pos(self.kind, l, s), float); return G @ p, p @ G @ p / 2
        P = []
        for t in self.tri:
            A = np.array([pl(l)[0] for l in t]); b = np.array([pl(l)[1] for l in t]); P.append(np.linalg.solve(A, b))
        P = np.array(P)
        for l in self.near:
            nv, d = pl(l)
            if (P @ nv - d > tol * max(1, abs(d))).any(): return None
        return P

def normals(P, faces):
    c = P.mean(0); N = []
    for f in faces:
        n = np.cross(P[f[1]] - P[f[0]], P[f[2]] - P[f[0]])
        if n @ (P[f[0]] - c) < 0: n = -n
        N.append(n / np.linalg.norm(n))
    return np.array(N)

def edges(faces):
    E = {}
    for k, f in enumerate(faces):
        for i in range(len(f)):
            e = tuple(sorted((f[i], f[(i + 1) % len(f)]))); E.setdefault(e, []).append(k)
    return E
