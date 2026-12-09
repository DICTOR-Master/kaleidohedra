# DICTO · dictospheres.com — exact arithmetic in Q(√5) and exact convex cells, for the Frustruus (cube, dodecahedron) study
# (DICTO 9 Dec 2026: "I also wondered if there were Frustruus in the construction between all different symmetries in dodecahedron,
# perhaps cancelling each other out"). With Claude (Anthropic).
# Frame of Euclid's roofs (studies 2026-12-09-roof-paths): cube corners (±1, ±1, ±1), roof points the cyclic permutations of
# (0, ±φ, ±1/φ) (roof height h = 1/φ); cube edge 2, dodecahedron edge 2/φ, volume 10 + 2√5.
# Numbers a + b√5 with a, b Fractions; a sign is decided exactly (a float is used only to skip the exact test when far from zero).
# Cells: convex polytopes as lists of faces (plane id, ordered corner list), cut by planes n·x = d; every cell is cut by every plane,
# so the result is the full arrangement and two neighbouring cells share their common face corner for corner.
import itertools, functools
from fractions import Fraction as Fr

R5F = 5 ** 0.5


class QS:
    __slots__ = ('a', 'b')

    def __init__(self, a=0, b=0):
        self.a = a if isinstance(a, Fr) else Fr(a); self.b = b if isinstance(b, Fr) else Fr(b)

    def __add__(s, o):
        o = o if isinstance(o, QS) else QS(o); return QS(s.a + o.a, s.b + o.b)
    __radd__ = __add__

    def __sub__(s, o):
        o = o if isinstance(o, QS) else QS(o); return QS(s.a - o.a, s.b - o.b)

    def __rsub__(s, o): return QS(o) - s

    def __neg__(s): return QS(-s.a, -s.b)

    def __mul__(s, o):
        if not isinstance(o, QS):
            o = Fr(o); return QS(s.a * o, s.b * o)
        return QS(s.a * o.a + 5 * s.b * o.b, s.a * o.b + s.b * o.a)
    __rmul__ = __mul__

    def inv(s):
        n = s.a * s.a - 5 * s.b * s.b
        if n == 0: raise ZeroDivisionError
        return QS(s.a / n, -s.b / n)

    def __truediv__(s, o):
        if not isinstance(o, QS): o = Fr(o); return QS(s.a / o, s.b / o)
        return s * o.inv()

    def __rtruediv__(s, o): return QS(o) * s.inv()

    def f(s): return float(s.a) + float(s.b) * R5F

    def sign(s):
        x = s.f()
        if x > 1e-9: return 1
        if x < -1e-9: return -1
        a, b = s.a, s.b
        if a >= 0 and b >= 0: return 0 if (a == 0 and b == 0) else 1
        if a <= 0 and b <= 0: return -1
        d = a * a - 5 * b * b                     # a, b of opposite signs
        if d == 0: return 0
        return (1 if a > 0 else -1) if d > 0 else (1 if b > 0 else -1)

    def __eq__(s, o):
        o = o if isinstance(o, QS) else QS(o); return s.a == o.a and s.b == o.b

    def __hash__(s): return hash((s.a, s.b))

    def __lt__(s, o): return (s - o).sign() < 0

    def __abs__(s): return -s if s.sign() < 0 else s

    def __repr__(s):
        if s.b == 0: return str(s.a)
        if s.a == 0: return f'{s.b}√5'
        return f'{s.a} {"+" if s.b > 0 else "−"} {abs(s.b)}√5'


R5 = QS(0, 1); PHI = QS(Fr(1, 2), Fr(1, 2)); IPHI = PHI - 1          # φ and 1/φ
ZERO, ONE = QS(0), QS(1)


def V3(*a): return tuple(x if isinstance(x, QS) else QS(x) for x in a)
def add(p, q): return tuple(x + y for x, y in zip(p, q))
def sub(p, q): return tuple(x - y for x, y in zip(p, q))
def mul(p, s): return tuple(x * s for x in p)
def dot(p, q): return p[0] * q[0] + p[1] * q[1] + p[2] * q[2]
def cross(p, q): return (p[1] * q[2] - p[2] * q[1], p[2] * q[0] - p[0] * q[2], p[0] * q[1] - p[1] * q[0])
def det3(a, b, c): return dot(a, cross(b, c))
def key(p): return tuple((x.a, x.b) for x in p)
def fl(p): return [x.f() for x in p]


def mat_apply(M, p): return tuple(M[i][0] * p[0] + M[i][1] * p[1] + M[i][2] * p[2] for i in range(3))
def mat_mul(A, B): return tuple(tuple(sum((A[i][k] * B[k][j] for k in range(3)), ZERO) for j in range(3)) for i in range(3))
def mat_key(M): return tuple(key(r) for r in M)


def mat_inv(M):
    a, b, c = M
    C = [cross(b, c), cross(c, a), cross(a, b)]        # rows of M; inverse = (columns of these) / det
    d = dot(a, C[0])
    return tuple(tuple(C[j][i] / d for j in range(3)) for i in range(3))


def mat_det(M): return det3(*M)
def mat_tr(M): return M[0][0] + M[1][1] + M[2][2]


# ---------------------------------------------------------------- the solids
CUBE0 = [V3(x, y, z) for x in (1, -1) for y in (1, -1) for z in (1, -1)]
ROOF = []
for s1, s2 in itertools.product((1, -1), repeat=2):
    for c in range(3):
        w = [ZERO, PHI * s1, IPHI * s2]; ROOF.append(tuple(w[-c:] + w[:-c]))
DODECA_V = CUBE0 + ROOF                                  # 20 corners; Euclid's cube = the first 8
EDGE2 = 6 - 2 * R5                                       # dodecahedron edge squared, (2/φ)²
DODECA_VOL = 10 + 2 * R5


def dodeca_faces():
    """12 face planes (n, d) with n·x ≤ d, n = the centre of the face (so d = |n|²)."""
    E = [(i, j) for i, j in itertools.combinations(range(20), 2) if dot(sub(DODECA_V[i], DODECA_V[j]), sub(DODECA_V[i], DODECA_V[j])) == EDGE2]
    assert len(E) == 30
    faces = set()
    for a, b, c in itertools.combinations(range(20), 3):
        n = cross(sub(DODECA_V[b], DODECA_V[a]), sub(DODECA_V[c], DODECA_V[a]))
        if all(x == 0 for x in n): continue
        d = dot(n, DODECA_V[a]); sg = [dot(n, v).__sub__(d).sign() for v in DODECA_V]
        if all(s <= 0 for s in sg) or all(s >= 0 for s in sg):
            on = frozenset(i for i in range(20) if sg[i] == 0)
            if len(on) == 5: faces.add(on)
    out = []
    for on in faces:
        c = mul(functools.reduce(add, [DODECA_V[i] for i in on]), Fr(1, 5)); out.append((c, dot(c, c), sorted(on)))
    assert len(out) == 12
    return out


def group_Ih():
    """All 120 orthogonal maps keeping the dodecahedron: frame (v0, v1, v2), v1, v2 neighbours of v0, sent to every corner and ordered
    pair of its neighbours; each candidate checked to map the 20 corners onto themselves."""
    V = DODECA_V; nb = {i: [j for j in range(20) if j != i and dot(sub(V[i], V[j]), sub(V[i], V[j])) == EDGE2] for i in range(20)}
    A = (V[0], V[nb[0][0]], V[nb[0][1]])                 # rows
    Ainv = mat_inv(A)                                    # A·Ainv = I with A rows → M = W^T-form below
    Vk = {key(v) for v in V}; G = []
    for w0 in range(20):
        for w1, w2 in itertools.permutations(nb[w0], 2):
            W = (V[w0], V[w1], V[w2])
            # want M with M·a_i = w_i: M = [w columns]·[a columns]^-1 ; with rows: M^T = Ainv·W
            Mt = mat_mul(Ainv, W); M = tuple(tuple(Mt[j][i] for j in range(3)) for i in range(3))
            if all(key(mat_apply(M, v)) in Vk for v in V): G.append(M)
    assert len(G) == 120
    return G


def in_cube0(M):
    """M keeps Euclid's cube (a signed permutation matrix)."""
    ck = {key(v) for v in CUBE0}; return all(key(mat_apply(M, v)) in ck for v in CUBE0)


# ---------------------------------------------------------------- exact cells
class Cell:
    __slots__ = ('faces', 'hs')

    def __init__(self, faces, hs):
        self.faces = faces            # list of (pid, [points])
        self.hs = hs                  # list of (pid, side): side −1 n·x ≤ d, +1 n·x ≥ d

    def points(self):
        d = {}
        for _, P in self.faces:
            for p in P: d[key(p)] = p
        return list(d.values())

    def centroid_pt(self):
        P = self.points(); return mul(functools.reduce(add, P), Fr(1, len(P)))

    def volume(self):
        c = self.centroid_pt(); v = ZERO
        for _, P in self.faces:
            for i in range(1, len(P) - 1):
                v = v + abs(det3(sub(P[0], c), sub(P[i], c), sub(P[i + 1], c)))
        return v / 6


def order_polygon(P, n):
    c = mul(functools.reduce(add, P), Fr(1, len(P))); u = sub(P[0], c); w = cross(n, u)
    xy = [(dot(sub(p, c), u), dot(sub(p, c), w), p) for p in P]

    def half(t):
        x, y, _ = t; sy = y.sign(); return 0 if (sy > 0 or (sy == 0 and x.sign() > 0)) else 1

    def cmp(s, t):
        hs, ht = half(s), half(t)
        if hs != ht: return hs - ht
        return -(s[0] * t[1] - s[1] * t[0]).sign()
    return [t[2] for t in sorted(xy, key=functools.cmp_to_key(cmp))]


def split(cell, pid, n, d):
    """(neg, pos): the parts with n·x ≤ d and n·x ≥ d (None if empty of interior)."""
    vals = {}
    for p in cell.points(): vals[key(p)] = (dot(n, p) - d)
    sg = {k: v.sign() for k, v in vals.items()}
    if all(s >= 0 for s in sg.values()): return None, cell
    if all(s <= 0 for s in sg.values()): return cell, None
    negF, posF, cap = [], [], {}
    for fid, P in cell.faces:
        neg, pos = [], []; m = len(P)
        for i in range(m):
            a, b = P[i], P[(i + 1) % m]; sa, sb = sg[key(a)], sg[key(b)]
            if sa <= 0: neg.append(a)
            if sa >= 0: pos.append(a)
            if sa == 0: cap[key(a)] = a
            if sa * sb < 0:
                va, vb = vals[key(a)], vals[key(b)]; t = va / (va - vb); x = add(a, mul(sub(b, a), t))
                neg.append(x); pos.append(x); cap[key(x)] = x
        if len(neg) >= 3 and any(sg[key(q)] < 0 for q in P): negF.append((fid, neg))
        if len(pos) >= 3 and any(sg[key(q)] > 0 for q in P): posF.append((fid, pos))
    C = list(cap.values())
    if len(C) < 3: raise RuntimeError('degenerate cap')
    C = order_polygon(C, n)
    return Cell(negF + [(pid, C)], cell.hs + [(pid, -1)]), Cell(posF + [(pid, C[::-1])], cell.hs + [(pid, 1)])


def dodeca_cell():
    F = dodeca_faces(); faces = []
    for k, (n, d, on) in enumerate(F):
        P = order_polygon([DODECA_V[i] for i in on], n); faces.append((('D', k), P))
    return Cell(faces, [(('D', k), -1) for k in range(12)]), F


def arrangement(cells, planes):
    """Cut every cell by every plane (pid, n, d)."""
    for pid, n, d in planes:
        out = []
        for c in cells:
            a, b = split(c, pid, n, d)
            if a is not None: out.append(a)
            if b is not None: out.append(b)
        cells = out
    return cells


def components(cells, joinable):
    """Union-find over cells through common faces (same corner set) on planes with joinable(pid) true; cells pre-grouped by label."""
    par = list(range(len(cells)))

    def find(i):
        while par[i] != i: par[i] = par[par[i]]; i = par[i]
        return i
    seen = {}
    for i, c in enumerate(cells):
        for pid, P in c.faces:
            if not joinable(pid): continue
            k = (pid, frozenset(key(p) for p in P))
            if k in seen:
                j = seen[k]; par[find(i)] = find(j)
            else: seen[k] = i
    return [find(i) for i in range(len(cells))]
