# DICTO · dictospheres.com — exact close-packed cells, shared by the metal-additions scripts (DICTO 8 Dec 2026: "metal needs much
# more substance and research"). With Claude (Anthropic).
# Coordinates (u, v, k): the point u·a1 + v·a2 + k·h·z, a1 = (1, 0, 0), a2 = (1/2, √3/2, 0), h = √(2/3)·s the layer spacing (s = 1 ideal,
# s ≠ 1 the stacking stretched along its axis). Every site is rational in these coordinates; the metric is
#   G(t) = [[1, 1/2, 0], [1/2, 1, 0], [0, 0, 2t/3]],  t = s²,
# so every inner product is rational for rational t, and stretching the stacking changes only G, never the coordinates. Positions A, B, C
# are (0, 0), (1/3, 1/3), (2/3, 2/3). A layer is c when its two neighbouring layers lie over different positions, h when over the same.
from fractions import Fraction as Fr
import itertools

POS = {'A': (Fr(0), Fr(0)), 'B': (Fr(1, 3), Fr(1, 3)), 'C': (Fr(2, 3), Fr(2, 3))}
EZ = (Fr(0), Fr(0), Fr(1))


def G(t=Fr(1)):
    return ((Fr(1), Fr(1, 2), Fr(0)), (Fr(1, 2), Fr(1), Fr(0)), (Fr(0), Fr(0), Fr(2, 3) * Fr(t)))


def add(p, q): return tuple(a + b for a, b in zip(p, q))
def sub(p, q): return tuple(a - b for a, b in zip(p, q))
def mul(c, p): return tuple(c * a for a in p)
def dot(p, q, g): return sum(p[i] * g[i][j] * q[j] for i in range(3) for j in range(3))
def cross(p, q): return (p[1] * q[2] - p[2] * q[1], p[2] * q[0] - p[0] * q[2], p[0] * q[1] - p[1] * q[0])
def det3(a, b, c): return dot(a, cross(b, c), ((1, 0, 0), (0, 1, 0), (0, 0, 1)))
def mat_vec(M, p): return tuple(sum(M[i][j] * p[j] for j in range(3)) for i in range(3))
def mat_mul(A, B): return tuple(tuple(sum(A[i][k] * B[k][j] for k in range(3)) for j in range(3)) for i in range(3))
def transpose(A): return tuple(tuple(A[j][i] for j in range(3)) for i in range(3))


def inv3(M):
    a, b, c = (tuple(r) for r in M); d = det3(a, b, c)
    assert d != 0
    cols = (cross(b, c), cross(c, a), cross(a, b))       # rows of the inverse transposed
    return tuple(tuple(cols[j][i] / d for j in range(3)) for i in range(3))


def from_cols(c1, c2, c3): return tuple(tuple((c1, c2, c3)[j][i] for j in range(3)) for i in range(3))


def solve3(rows, rhs):
    """Exact solution of the 3x3 system rows·x = rhs (None if singular)."""
    a, b, c = rows; d = det3(a, b, c)
    if d == 0: return None
    cols = list(zip(*rows)); out = []
    for i in range(3):
        cc = [list(col) for col in cols]; cc[i] = list(rhs); out.append(det3(*zip(*cc)) / d)
    return tuple(out)


def neighbours(prev, own, nxt, extra=False):
    """The 12 nearest neighbours (as vectors) of a site of a layer over `own`, the layers below/above over `prev`/`nxt`; with extra=True
    also every site of layers -2..2 within squared distance 3 at the ideal ratio (for the Voronoi window check)."""
    def layer(posname, k, rng=3):
        o = sub(POS[posname] + (Fr(0),), POS[own] + (Fr(0),))
        return [(o[0] + m, o[1] + n, Fr(k)) for m in range(-rng, rng + 1) for n in range(-rng, rng + 1)]
    g = G(); nb = []
    for k, P in ((-1, prev), (0, own), (1, nxt)):
        pts = [p for p in layer(P, k) if dot(p, p, g) > 0]
        dmin = min(dot(p, p, g) for p in pts); nb += [p for p in pts if dot(p, p, g) == dmin]
    assert len(nb) == 12 and all(dot(p, p, g) == 1 for p in nb), len(nb)
    return nb


def cell(nb, g=None):
    """Exact Voronoi cell of the origin against neighbour vectors nb under metric g: corners (each solved from three bisector planes and
    checked inside every bisector), faces as (neighbour vector, corners in cyclic order)."""
    g = g or G(); planes = [(tuple(sum(w[i] * g[i][j] for i in range(3)) for j in range(3)), dot(w, w, g) / 2) for w in nb]
    corners = []
    for a, b, c in itertools.combinations(range(len(planes)), 3):
        x = solve3([planes[a][0], planes[b][0], planes[c][0]], [planes[a][1], planes[b][1], planes[c][1]])
        if x is None or x in corners: continue
        if all(sum(n[i] * x[i] for i in range(3)) <= d for n, d in planes): corners.append(x)
    faces = []
    for w, (n, d) in zip(nb, planes):
        on = [x for x in corners if sum(n[i] * x[i] for i in range(3)) == d]
        if len(on) < 3: continue
        faces.append((w, order_face(on, planes, n, d)))
    return corners, faces


def order_face(on, planes, n, d):
    """Cyclic order by edges: two corners of a face are joined when they share a second bisector plane (exact)."""
    def planes_of(x): return {q for q, (m, e) in enumerate(planes) if sum(m[i] * x[i] for i in range(3)) == e}
    P = [planes_of(x) for x in on]; me = {q for q, (m, e) in enumerate(planes) if m == n and e == d}
    adj = {i: [j for j in range(len(on)) if j != i and len((P[i] & P[j]) - me) >= 1] for i in range(len(on))}
    assert all(len(v) == 2 for v in adj.values()), adj
    cyc = [0, adj[0][0]]
    while len(cyc) < len(on): cyc.append(next(j for j in adj[cyc[-1]] if j != cyc[-2]))
    return [on[i] for i in cyc]


def letter(prev, nxt): return 'h' if prev == nxt else 'c'


# prototypes at the origin, own position A: the RD (c: below C, above B) and the TRD (h: below B, above B)
def prototype(kind):
    prev, nxt = {'RD': ('C', 'B'), 'TRD': ('B', 'B')}[kind]
    nb = neighbours(prev, 'A', nxt); C, F = cell(nb); return {'kind': kind, 'prev': prev, 'nxt': nxt, 'nb': nb, 'corners': C, 'faces': F}


def is_inplane(w): return w[2] == 0


def norm_cov(e1, e2, g):
    """A vector G-orthogonal to e1 and e2 (exact): G^-1 (e1 x e2)."""
    return mat_vec(inv3(g), cross(e1, e2))
