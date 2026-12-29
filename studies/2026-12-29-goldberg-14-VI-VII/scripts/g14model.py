"""Float models for the drawing comparison, taken from the exact cells of g14lib.py (29 Dec 2026).
Corners of the cell are solutions of three plane equations whose right sides are linear in G and D, so inside one combinatorial
type every corner is linear in (D, G): the model is built exactly at three rational members and interpolated; the interpolation is
checked exactly at a fourth member. Only the drawing comparison uses floats; no claim about the solids does."""
import numpy as np
from fractions import Fraction as Fr
from g14lib import cell, row
ROW6 = ((0, 0, 8, 0, 6, 0), (0, 0, 0, 24), 36); ROW7 = ((0, 0, 6, 0, 6, 2), (0, 0, 3, 18), 33)
ROW13 = ((3, 0, 1, 0, 3, 6), (1, 0, 0, 18), 30)
def _corners_by_planes(D, G):
    Vs, F, H, tight = cell(D, G, R=4)
    key = {frozenset(H[m][2] for m in ms): v for v, ms in tight.items()}
    fac = {H[m][2]: [frozenset(H[k][2] for k in tight[v]) for v in cyc] for m, cyc in F.items()}
    return key, fac, row(Vs, F)
class Family:
    """corners = c0 + D cD + G cG on a region of one type; members given by rational (D, G) base points"""
    def __init__(self, base, check, want):
        ks = [_corners_by_planes(*b) for b in base]
        assert all(k[2] == want for k in ks), [k[2] for k in ks]
        assert all(set(k[0]) == set(ks[0][0]) for k in ks), 'different corner sets'
        self.keys = sorted(ks[0][0], key=lambda s: sorted(s)); self.fac = ks[0][1]; self.want = want
        self.coef = []
        from itertools import product
        # exact solve of the 3 x 3 system per coordinate (Fractions)
        import fractions
        nb = len(base)                      # 3 base points: linear in (D, G); 2 base points with one D: linear in G (coefficient of D set to 0)
        M = [[Fr(1), b[0], b[1]] for b in base] if nb == 3 else [[Fr(1), b[1]] for b in base]
        def solve(rhs):
            a = [r[:] + [x] for r, x in zip(M, rhs)]
            for i in range(nb):
                p = next(r for r in range(i, nb) if a[r][i] != 0); a[i], a[p] = a[p], a[i]
                a[i] = [x / a[i][i] for x in a[i]]
                for r in range(nb):
                    if r != i: a[r] = [x - a[r][i] * y for x, y in zip(a[r], a[i])]
            o = [a[i][nb] for i in range(nb)]
            return o if nb == 3 else [o[0], Fr(0), o[1]]
        self.exact = {k: [solve([kk[0][k][t] for kk in ks]) for t in range(3)] for k in self.keys}
        kc = _corners_by_planes(*check); assert kc[2] == want
        for k in self.keys:
            assert all(self.exact[k][t][0] + check[0] * self.exact[k][t][1] + check[1] * self.exact[k][t][2] == kc[0][k][t] for t in range(3)), 'not linear'
        self.C = np.array([[[float(c) for c in self.exact[k][t]] for t in range(3)] for k in self.keys])     # corner, coord, (1, D, G)
        idx = {k: i for i, k in enumerate(self.keys)}
        self.faces = [[idx[k] for k in cyc] for cyc in self.fac.values()]; self.sites = list(self.fac.keys())
    def frame(self, D, G): return self.C @ np.array([1.0, D, G])
    def true(self, D, G, nu=1.0, flip=1):
        """true coordinates (x, y, z nu): y = Y / d; z = nu Z (nu = 1 / H is the Dirichlet region itself); flip = -1 turns the cell over (half-turn about the y axis)"""
        P = self.frame(D, G); return np.c_[flip * P[:, 0], P[:, 1] / np.sqrt(D), flip * nu * P[:, 2]]
def normals(P, faces):
    c = P.mean(0); out = []
    for f in faces:
        Q = P[f]; n = np.zeros(3)
        for i in range(len(f)): n += np.cross(Q[i], Q[(i + 1) % len(f)])
        if n @ (Q.mean(0) - c) < 0: n = -n
        out.append(n / np.linalg.norm(n))
    return np.array(out)
def edges(faces):
    E = {}
    for fi, f in enumerate(faces):
        for i in range(len(f)): E.setdefault(frozenset((f[i], f[(i + 1) % len(f)])), []).append(fi)
    return {tuple(sorted(e)): fs for e, fs in E.items()}
F6 = lambda: Family([(Fr(3, 4), Fr(1, 2)), (Fr(1), Fr(1, 2)), (Fr(3, 4), Fr(1, 4))], (Fr(7, 8), Fr(3, 8)), ROW6)
F13 = lambda: Family([(Fr(3, 4), Fr(2)), (Fr(3, 4), Fr(3))], (Fr(3, 4), Fr(5, 2)), ROW13)        # regular honeycomb only: the six-edged apex needs D = 3/4
F7 = lambda: Family([(Fr(1, 2), Fr(1, 2)), (Fr(5, 8), Fr(3, 4))], (Fr(7, 16), Fr(3, 8)), ROW7)   # on the line D = (1 + 2G)/4: linear in G there (D follows G)
if __name__ == '__main__':
    f6 = F6(); print('14-VI family: linear in (D, G), checked exactly at (7/8, 3/8);', len(f6.keys), 'corners', len(f6.faces), 'faces')
    f13 = F13(); print('13-III family: ok', len(f13.keys), 'corners')
    f7 = F7(); print('14-VII family: ok', len(f7.keys), 'corners')
    P = f6.true(0.75, 0.5); N = normals(P, f6.faces)
    for f, n, s in zip(f6.faces, N, f6.sites): print(len(f), 'site', [str(v) for v in s], 'normal', np.round(n, 3), 'centre', np.round(P[f].mean(0), 3))
    good = (len(f6.keys), len(f6.faces), len(f13.keys), len(f7.keys)) == (24, 14, 19, 21)     # the families' own asserts (rows, linearity) have passed if this line is reached
    print('FINAL ok' if good else 'FINAL FAIL: corner or face counts')
