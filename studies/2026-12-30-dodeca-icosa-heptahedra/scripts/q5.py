# Exact arithmetic in Q(sqrt5) and small exact polytope tools (30 Dec 2026; with Claude (Anthropic)).
# A number is a + b*sqrt5 with a, b Fractions. No floating point is used in any decision.
import itertools
from fractions import Fraction as Fr


class Q5:
    __slots__ = ("a", "b")

    def __init__(self, a=0, b=0):
        self.a = Fr(a); self.b = Fr(b)

    @staticmethod
    def c(x):
        return x if isinstance(x, Q5) else Q5(x)

    def __add__(s, o): o = Q5.c(o); return Q5(s.a + o.a, s.b + o.b)
    __radd__ = __add__
    def __sub__(s, o): o = Q5.c(o); return Q5(s.a - o.a, s.b - o.b)
    def __rsub__(s, o): return Q5.c(o) - s
    def __neg__(s): return Q5(-s.a, -s.b)
    def __mul__(s, o): o = Q5.c(o); return Q5(s.a * o.a + 5 * s.b * o.b, s.a * o.b + s.b * o.a)
    __rmul__ = __mul__
    def __pow__(s, n):
        assert isinstance(n, int) and n >= 0
        r = Q5(1)
        for _ in range(n): r = r * s
        return r
    def __abs__(s): return -s if s.sign() < 0 else s
    def conj(s): return Q5(s.a, -s.b)
    def norm(s): return s.a * s.a - 5 * s.b * s.b
    def __truediv__(s, o):
        o = Q5.c(o); n = o.norm()
        if n == 0: raise ZeroDivisionError
        p = s * o.conj(); return Q5(p.a / n, p.b / n)
    def __rtruediv__(s, o): return Q5.c(o) / s
    def sign(s):
        a, b = s.a, s.b
        if a >= 0 and b >= 0: return 0 if (a == 0 and b == 0) else 1
        if a <= 0 and b <= 0: return -1
        if a > 0: return (a * a > 5 * b * b) - (a * a < 5 * b * b)
        return (5 * b * b > a * a) - (5 * b * b < a * a)
    def __eq__(s, o): o = Q5.c(o); return s.a == o.a and s.b == o.b
    def __hash__(s): return hash((s.a, s.b))
    def __lt__(s, o): return (s - o).sign() < 0
    def __le__(s, o): return (s - o).sign() <= 0
    def __gt__(s, o): return (s - o).sign() > 0
    def __ge__(s, o): return (s - o).sign() >= 0
    def __float__(s): return float(s.a) + float(s.b) * 5 ** 0.5
    def __repr__(s):
        if s.b == 0: return str(s.a)
        if s.a == 0: return f"{s.b}*sqrt5"
        return f"({s.a} + {s.b}*sqrt5)" if s.b > 0 else f"({s.a} - {-s.b}*sqrt5)"


S5 = Q5(0, 1)
PHI = Q5(Fr(1, 2), Fr(1, 2))
IPHI = PHI - 1          # 1/phi
ZERO = Q5(0)


def V(*xs): return tuple(Q5.c(x) for x in xs)
def add(u, v): return tuple(x + y for x, y in zip(u, v))
def sub(u, v): return tuple(x - y for x, y in zip(u, v))
def mul(k, u): return tuple(Q5.c(k) * x for x in u)
def dot(u, v): return sum((x * y for x, y in zip(u, v)), ZERO)
def cross(u, v): return (u[1] * v[2] - u[2] * v[1], u[2] * v[0] - u[0] * v[2], u[0] * v[1] - u[1] * v[0])
def det3(a, b, c): return dot(a, cross(b, c))
def is_zero(u): return all(x == 0 for x in u)
def parallel(u, v): return is_zero(cross(u, v))
def ratio(u, v):
    """k with u = k v (u parallel to v)"""
    for x, y in zip(u, v):
        if y != 0: k = x / y; break
    assert all(x == k * y for x, y in zip(u, v)); return k
def mean(pts):
    n = len(pts); s = pts[0]
    for p in pts[1:]: s = add(s, p)
    return mul(Fr(1, n), s)
def vf(u): return tuple(round(float(x), 6) for x in u)


def solve3(rows, rhs):
    d = det3(*rows)
    if d == 0: return None
    cols = list(zip(*rows)); out = []
    for k in range(3):
        cc = list(cols); cc[k] = tuple(rhs)
        m = list(zip(*cc)); out.append(det3(*m) / d)
    return tuple(out)


def hrep_vertices(H):
    """vertices of {x : n.x <= h for (n, h) in H}"""
    Vs = set()
    for (n1, h1), (n2, h2), (n3, h3) in itertools.combinations(H, 3):
        x = solve3([n1, n2, n3], [h1, h2, h3])
        if x is None: continue
        if all(dot(n, x) <= h for n, h in H): Vs.add(x)
    return Vs


def rank_rows(rows):
    """rank over Q of rows of Fractions"""
    M = [list(map(Fr, r)) for r in rows]; r = 0; ncol = len(M[0]) if M else 0
    for c in range(ncol):
        p = next((i for i in range(r, len(M)) if M[i][c] != 0), None)
        if p is None: continue
        M[r], M[p] = M[p], M[r]
        for i in range(len(M)):
            if i != r and M[i][c] != 0:
                f = M[i][c] / M[r][c]; M[i] = [x - f * y for x, y in zip(M[i], M[r])]
        r += 1
    return r


def affdim(S):
    S = list(S)
    # rank over Q(sqrt5) of 3-vectors: use the exact 3x3 minors
    vecs = [sub(s, S[0]) for s in S[1:]]
    if not vecs or all(is_zero(v) for v in vecs): return 0
    for a, b in itertools.combinations(vecs, 2):
        if not is_zero(cross(a, b)):
            for c in vecs:
                if det3(a, b, c) != 0: return 3
            return 2
    return 1


def facets(H, Vs):
    """list of (plane, vertices on it) for planes carrying a 2-face"""
    out = []
    for n, h in H:
        S = [v for v in Vs if dot(n, v) == h]
        if len(S) >= 3 and affdim(S) == 2: out.append(((n, h), S))
    # dedupe identical vertex sets
    seen = set(); res = []
    for pl, S in out:
        k = frozenset(S)
        if k not in seen: seen.add(k); res.append((pl, S))
    return res


def edges_of(H, Vs):
    """polytope edges: vertex pairs on >= 2 common facet planes whose common set is a segment"""
    F = facets(H, Vs)
    inc = {v: set() for v in Vs}
    for i, (pl, S) in enumerate(F):
        for v in S: inc[v].add(i)
    E = []
    for u, w in itertools.combinations(Vs, 2):
        common = inc[u] & inc[w]
        if len(common) >= 2:
            # the two vertices span an edge iff no other vertex lies on all the common facets
            others = [x for x in Vs if x != u and x != w and common <= inc[x]]
            if not others: E.append((u, w))
    return F, E


def tet_vol(a, b, c, d):
    x = det3(sub(b, a), sub(c, a), sub(d, a)); return (x if x.sign() >= 0 else -x) / 6


def plane_through(p, q, r, inside):
    n = cross(sub(q, p), sub(r, p)); h = dot(n, p)
    if dot(n, inside) > h: n = mul(-1, n); h = -h
    return (n, h)


def three_cut_piece(Ocorner, outers, frac=Fr(1, 3)):
    """H-rep and vertices of the tetrahedron (O, A, B, C) with the three outer corners cut at frac,
    each cut parallel to the opposite face (the DICTO Heptahedron rule)"""
    T = [Ocorner] + list(outers)
    cen = mean(T); H = []
    for i in range(4):
        f = [T[j] for j in range(4) if j != i]
        H.append(plane_through(*f, cen))
    for i in range(1, 4):
        X = T[i]; opp = [T[j] for j in range(4) if j != i]
        n = cross(sub(opp[1], opp[0]), sub(opp[2], opp[0]))
        p = add(mul(1 - frac, X), mul(frac, opp[0]))
        H.append((n, dot(n, p)))
    # orientation check: the kept centre corner O must satisfy all
    H2 = []
    for n, h in H:
        if dot(n, Ocorner) > h: n = mul(-1, n); h = -h
        H2.append((n, h))
    Vt = [Ocorner]
    for i in range(1, 4):
        X = T[i]
        for j in range(4):
            if j != i: Vt.append(add(mul(1 - frac, X), mul(frac, T[j])))
    return H2, Vt
