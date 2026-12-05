"""Shared pieces for the Penta-die / Goldberg GP(2,1) study (6 Dec 2026). With Claude (Anthropic).

- the groups I (60 rotations) and Ih (120) in the dice frame (five-fold axes along (0, phi, 1)), as in the study
  2026-12-05-penta-die-heptahedra (scripts/penta_hepta.py);
- the face normals of the Penta-die and of its I-symmetric neighbours: 12 on the five-fold axes and the I-orbit of
  u(theta, eps) = cos(eps) * (cos(theta) D + sin(theta) Dperp) + sin(eps) * m, where D = un(0, phi, 1), Dperp is the unit
  vector toward I = un(1, phi^2, 0) in the plane of D and I (the mirror plane holding the arc D-I), and m is the unit normal
  of that mirror. eps = 0 is the Penta-die's slice (normals on the mirror, symmetry Ih); eps != 0 breaks the mirror (I).
- oriented maps (faces as counter-clockwise vertex lists seen from outside), their darts, and orientation-preserving
  isomorphism / automorphism search (a map isomorphism of a connected map is fixed by the image of one dart).
"""
import numpy as np

phi = (1 + 5 ** .5) / 2
un = lambda v: np.asarray(v, float) / np.linalg.norm(v)


def rotm(axis, ang):
    a = un(axis); K = np.array([[0, -a[2], a[1]], [a[2], 0, -a[0]], [-a[1], a[0], 0]])
    return np.eye(3) + np.sin(ang) * K + (1 - np.cos(ang)) * K @ K


def closure(gens):
    G = [np.eye(3)]; k = 0
    while k < len(G):
        for g in gens:
            h = g @ G[k]
            if not any(np.abs(h - x).max() < 1e-9 for x in G): G.append(h)
        k += 1
    return G


P3 = np.array([[0, 0, 1], [1, 0, 0], [0, 1, 0.]])
IH = closure([P3, rotm((0, 0, 1), np.pi), -np.eye(3), rotm((0, phi, 1), 2 * np.pi / 5)])
ROT = [g for g in IH if np.linalg.det(g) > 0]
assert len(IH) == 120 and len(ROT) == 60
Dax, Iax = un((0, phi, 1)), un((1, phi ** 2, 0))
Dperp = un(Iax - (Iax @ Dax) * Dax)
MIR = un(np.cross(Dax, Iax))                       # normal of the mirror plane holding the arc D-I
SIGMA = np.eye(3) - 2 * np.outer(MIR, MIR)          # that reflection
assert any(np.abs(SIGMA - g).max() < 1e-9 for g in IH)
TWOFOLD = []                                        # the 15 two-fold axes (one of each +- pair)
for g in ROT:
    if abs(np.trace(g) + 1) < 1e-9:
        w, X = np.linalg.eigh((g + g.T) / 2); a = X[:, np.argmax(w)]
        if not any(abs(abs(a @ b) - 1) < 1e-9 for b in TWOFOLD): TWOFOLD.append(a)
assert len(TWOFOLD) == 15

# the 12 pentagon normals (unique images of D under I) and a fixed order for the 60-orbit (face 12 + k = ROT[k] u)
PENT = []
for g in ROT:
    w = g @ Dax
    if not any(np.abs(w - x).max() < 1e-9 for x in PENT): PENT.append(w)
PENT = np.array(PENT); assert len(PENT) == 12


def u_of(theta, eps):
    return np.cos(eps) * (np.cos(theta) * Dax + np.sin(theta) * Dperp) + np.sin(eps) * MIR


def normals(theta, eps):
    u = u_of(theta, eps)
    return np.vstack([PENT, np.array([g @ u for g in ROT])])


# the Penta-die: representative member of the closing family (study 2026-12-04-gap-R14-L4, render_closing_die.py)
S_DIE = (411 / 625 + 3289 / 5000) / 2
DEP = 1.001814023056679
U_DIE = un((1 - S_DIE) * Dax + S_DIE * Iax)
THETA_DIE = float(np.arctan2(U_DIE @ Dperp, U_DIE @ Dax))
assert abs(U_DIE @ MIR) < 1e-15 and np.allclose(u_of(THETA_DIE, 0), U_DIE)


def vertex(N, H, tri):
    """the point on the three planes N[i].x = H[i], i in tri"""
    i, j, k = tri
    return np.linalg.solve(N[[i, j, k]], H[[i, j, k]])


# ---------------- oriented maps ----------------
def darts(F):
    """next-around-vertex (counter-clockwise from outside) of every dart (v, s): the face left of p->v->s gives nxt[(v, s)] = p"""
    nxt = {}
    for f in F:
        n = len(f)
        for k in range(n):
            p, v, s = f[k - 1], f[k], f[(k + 1) % n]
            assert (v, s) not in nxt
            nxt[(v, s)] = p
    return nxt


def map_isos(F1, F2, first_only=False):
    """orientation-preserving isomorphisms of the oriented maps F1 -> F2 (as vertex maps); a map iso is fixed by one dart"""
    n1, n2 = darts(F1), darts(F2)
    if len(n1) != len(n2): return []
    d0 = next(iter(n1)); out = []
    for e0 in n2:
        phi_ = {d0: e0}; stack = [d0]; ok = True
        while stack and ok:
            d = stack.pop(); e = phi_[d]
            for dd, ee in (((d[0], n1[d]), (e[0], n2[e])), ((d[1], d[0]), (e[1], e[0]))):
                if dd in phi_:
                    if phi_[dd] != ee: ok = False; break
                else:
                    if ee not in n2: ok = False; break
                    phi_[dd] = ee; stack.append(dd)
        if ok and len(phi_) == len(n1) and len(set(phi_.values())) == len(n2):
            vm = {}
            for d, e in phi_.items():
                if vm.setdefault(d[0], e[0]) != e[0]: ok = False; break
            if ok:
                out.append(vm)
                if first_only: return out
    return out


def mirror(F):
    return [list(reversed(f)) for f in F]


def dual_rotation(F):
    """dual map: for each face, the faces across its edges in counter-clockwise order"""
    across = {}
    for i, f in enumerate(F):
        for k in range(len(f)): across[(f[k], f[(k + 1) % len(f)])] = i
    return [[across[(f[(k + 1) % len(f)], f[k])] for k in range(len(f))] for f in F]


def gp_path_hand(F, m, n):
    """Goldberg-Coxeter step test on the dual triangulation: from every pentagon and each of its five neighbours walk m steps
    straight across hexagons, turn 60 degrees LEFT (counter-clockwise seen from outside), walk n steps; returns
    (number of the 60 walks ending on a pentagon with a left turn, same with a right turn)"""
    nb = dual_rotation(F); deg = [len(f) for f in F]
    res = []
    for turn in (+1, -1):
        hits = 0
        for P in range(len(F)):
            if deg[P] != 5: continue
            for Q in nb[P]:
                prev, cur, ok = P, Q, True
                path = [(prev, cur)]
                for _ in range(m - 1):
                    if deg[cur] != 6: ok = False; break
                    i = nb[cur].index(prev); prev, cur = cur, nb[cur][(i + 3) % 6]
                if not ok or deg[cur] != 6: continue
                i = nb[cur].index(prev); prev, cur = cur, nb[cur][(i + 3 + turn) % 6]
                for _ in range(n - 1):
                    if deg[cur] != 6: ok = False; break
                    i = nb[cur].index(prev); prev, cur = cur, nb[cur][(i + 3) % 6]
                if ok and deg[cur] == 5: hits += 1
        res.append(hits)
    return tuple(res)
