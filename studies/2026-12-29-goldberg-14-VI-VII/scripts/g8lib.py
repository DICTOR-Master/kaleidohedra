"""Goldberg 1979 14-VIII (Fig. 5, Plate 2) against the region-3 cells of the 13-I family (30 Dec 2026 study, 29 Dec session).
Library: exact cells (Fractions), plan views of a two-layer cluster, the fixed-combinatorics fast evaluation for fits.
Own model: cell13 a h = Dirichlet cell of (a, 1/2 - a, 0) in the orbit of gen_reg13.py (26 near points, enough for a <= 1/4,
Gaps36C13Near.lean near13); coordinates (x, y, zeta), true z = h zeta, D = h^2. Plan = (x, y), exact for rational a, D.
Controls: region-5 cell (same family, D > 1/4 + t^2); region-3 cell at a far member; the earlier rebuild (Part V attempt13.py:
full p4g orbit in every layer, odd layers moved by (t, -t)). With Claude (Anthropic)."""
import itertools, numpy as np
from fractions import Fraction as Fr
from scipy.spatial import HalfspaceIntersection
H = Fr(1, 2)
NEAR = [(0, 1, 0, 0), (0, -1, 0, 0), (0, 0, 1, 0), (0, 0, -1, 0), (0, 0, 0, 1), (0, 0, 0, -1),
        (2, 0, 0, 0), (2, 0, 1, 0), (2, 1, 0, 0), (2, 1, 1, 0)] + \
       [(1, l, m, n) for l in (0, 1) for m in (0, 1) for n in (0, -1)] + \
       [(3, l, m, n) for l in (-1, 0) for m in (0, 1) for n in (0, -1)]
PAR = [0, 1, 0, 1]


def site13(k, a):
    return [(a, H - a), (a - H, a), (-a, a - H), (H - a, -a)][k]


def pts13(a, R=2):
    """the orbit of the own model: class k at layer PAR[k] + 2n"""
    out = []
    for k in range(4):
        sx, sy = site13(k, a)
        for l in range(-R, R + 1):
            for m in range(-R, R + 1):
                for n in (-1, 0, 1):
                    out.append((sx + l, sy + m, Fr(PAR[k] + 2 * n)))
    return out


def pts_att(a, t, R=2):
    """the earlier rebuild: layer k (k = -2..2) holds the full p4g orbit of (a, 1/2 - a), odd layers moved by (t, -t)"""
    b = H - a; base = [(a, b), (-b, a), (-a, -b), (b, -a)]; out = []
    for k in range(-2, 3):
        dx, dy = (t, -t) if k % 2 else (Fr(0), Fr(0))
        for i in range(-R, R + 1):
            for j in range(-R, R + 1):
                for x, y in base:
                    out.append((x + i + dx, y + j + dy, Fr(k)))
    return out


def det3(m):
    return (m[0][0] * (m[1][1] * m[2][2] - m[1][2] * m[2][1]) - m[0][1] * (m[1][0] * m[2][2] - m[1][2] * m[2][0]) +
            m[0][2] * (m[1][0] * m[2][1] - m[1][1] * m[2][0]))


def solve3(rows, rhs):
    d = det3(rows)
    if d == 0: return None
    out = []
    for c in range(3):
        m = [list(r) for r in rows]
        for r in range(3): m[r][c] = rhs[r]
        out.append(det3(m) / d)
    return tuple(out)


def cell_exact(site, pts, D):
    """exact Dirichlet cell of site among pts, metric diag(1, 1, D) on (x, y, zeta). Float halfspace intersection finds the corners,
    each corner is then solved exactly from three of its planes and every slack is checked exactly (>= 0).
    Returns verts (Fraction triples), faces: list of (plane index, ordered vertex indices), planes."""
    P = []
    for q in pts:
        if q == site: continue
        n = (q[0] - site[0], q[1] - site[1], D * (q[2] - site[2]))
        c = (q[0] ** 2 + q[1] ** 2 + D * q[2] ** 2 - site[0] ** 2 - site[1] ** 2 - D * site[2] ** 2) / 2
        P.append((n, c))
    A = np.array([[float(x) for x in n] + [-float(c)] for n, c in P])
    hs = HalfspaceIntersection(A, np.array([float(x) for x in site]))
    V = {}
    for v in hs.intersections:
        sl = A[:, 3] * -1 - A[:, :3] @ v
        act = [i for i in np.argsort(np.abs(sl)) if abs(sl[i]) < 1e-7]
        ex = None
        for tr in itertools.combinations(act, 3):
            ex = solve3([P[i][0] for i in tr], [P[i][1] for i in tr])
            if ex is not None: break
        assert ex is not None
        V[ex] = None
    verts = sorted(V)
    inc = []
    for v in verts:
        s = [c - sum(x * y for x, y in zip(n, v)) for n, c in P]
        assert all(x >= 0 for x in s), 'corner outside a plane'
        inc.append(frozenset(i for i, x in enumerate(s) if x == 0))
    faces = []
    for j in range(len(P)):
        on = [i for i in range(len(verts)) if j in inc[i]]
        if len(on) < 3: continue
        faces.append((j, order_face(verts, on, P[j][0])))
    return verts, faces, P


def order_face(verts, on, n):
    c = [sum(float(verts[i][k]) for i in on) / len(on) for k in range(3)]
    nn = np.array([float(x) for x in n]); u = np.cross(nn, [1.0, 0.3, 0.1]); u /= np.linalg.norm(u); w = np.cross(nn, u)
    ang = [np.arctan2(np.dot(np.array([float(x) for x in verts[i]]) - c, w), np.dot(np.array([float(x) for x in verts[i]]) - c, u)) for i in on]
    return [on[k] for k in np.argsort(ang)]


def row(verts, faces):
    fs = {}; deg = {}
    E = set()
    for j, cyc in faces:
        fs[len(cyc)] = fs.get(len(cyc), 0) + 1
        for k in range(len(cyc)): E.add(frozenset((cyc[k], cyc[k - 1])))
    for e in E:
        for i in e: deg[i] = deg.get(i, 0) + 1
    dg = {}
    for i, d in deg.items(): dg[d] = dg.get(d, 0) + 1
    return f'F{len(faces)} V{len(verts)} E{len(E)} faces {dict(sorted(fs.items()))} degrees {dict(sorted(dg.items()))}'


def plan_edges(verts, faces, P):
    """edges seen from above: an edge with at least one face whose normal has z >= 0 (vertical faces project onto their top edges)"""
    E = {}
    for j, cyc in faces:
        up = P[j][0][2] >= 0
        for k in range(len(cyc)):
            e = tuple(sorted((cyc[k], cyc[k - 1])))
            E[e] = E.get(e, False) or up
    return [e for e, up in E.items() if up]


def own_cell(a, D, k=0):
    """class-k cell of the own model, k in 0..3 (site at layer PAR[k])"""
    s = site13(k, a)
    return cell_exact((s[0], s[1], Fr(PAR[k])), pts13(a), D)


def att_cell(a, D, t, which=0):
    b = H - a; s = [(a, b), (-a, -b)][which]
    return cell_exact((s[0], s[1], Fr(0)), pts_att(a, t), D)


class Fast:
    """fixed combinatorics: corners as solutions of the same three planes as at a sample member (valid on the whole open region of
    the sample by c13_region<n> of Gaps36C13Regions.lean). plane(j) of the own model as functions of (a, D), numpy."""
    def __init__(self, a0, D0, k=0):
        verts, faces, P = own_cell(Fr(a0), Fr(D0), k)
        self.k = k; self.faces = faces; self.edges = plan_edges(verts, faces, P)
        self.sitepts = None
        pts = pts13(Fr(a0)); s = site13(k, Fr(a0)); site = (s[0], s[1], Fr(PAR[k]))
        self.idx = [i for i, q in enumerate(pts) if q != site]          # plane j <-> pts[idx[j]]
        self.tri = []
        for v in verts:
            act = [j for j, (n, c) in enumerate(P) if c == sum(x * y for x, y in zip(n, v))]
            for tr in itertools.combinations(act, 3):
                if solve3([P[i][0] for i in tr], [P[i][1] for i in tr]) is not None: self.tri.append(tr); break
        self.nv = len(verts); self.up = [P[j][0][2] >= 0 for j, _ in faces]

    def verts(self, a, D):
        pts = pts13_float(a, self.k)
        s = pts['site']; Q = pts['pts'][self.idx]
        n = np.c_[Q[:, 0] - s[0], Q[:, 1] - s[1], D * (Q[:, 2] - s[2])]
        c = (Q[:, 0] ** 2 + Q[:, 1] ** 2 + D * Q[:, 2] ** 2 - s[0] ** 2 - s[1] ** 2 - D * s[2] ** 2) / 2
        T = np.array(self.tri)
        return np.linalg.solve(n[T], c[T][:, :, None])[:, :, 0]


_cache = {}
def pts13_float(a, k):
    out = []; R = 2
    for kk in range(4):
        sx, sy = [(a, .5 - a), (a - .5, a), (-a, a - .5), (.5 - a, -a)][kk]
        for l in range(-R, R + 1):
            for m in range(-R, R + 1):
                for n in (-1, 0, 1):
                    out.append((sx + l, sy + m, PAR[kk] + 2 * n))
    s = [(a, .5 - a), (a - .5, a), (-a, a - .5), (.5 - a, -a)][k]
    return {'pts': np.array(out, float), 'site': (s[0], s[1], PAR[k])}


def tvals(a):
    t = abs(Fr(1, 2) - 2 * a); return t, Fr(1, 4) + t * t
