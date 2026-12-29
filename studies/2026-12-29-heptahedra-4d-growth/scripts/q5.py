# q5.py: exact arithmetic in Q(sqrt 5) (Fractions) and the regular 4-polytopes used by this study.
from fractions import Fraction as Fr
import itertools

class Q5:
    __slots__ = ('a', 'b')
    def __init__(s, a=0, b=0):
        s.a = a if isinstance(a, Fr) else Fr(a); s.b = b if isinstance(b, Fr) else Fr(b)
    @staticmethod
    def c(x): return x if isinstance(x, Q5) else Q5(x)
    def __add__(s, o): o = Q5.c(o); return Q5(s.a + o.a, s.b + o.b)
    __radd__ = __add__
    def __sub__(s, o): o = Q5.c(o); return Q5(s.a - o.a, s.b - o.b)
    def __rsub__(s, o): return Q5.c(o) - s
    def __neg__(s): return Q5(-s.a, -s.b)
    def __mul__(s, o): o = Q5.c(o); return Q5(s.a * o.a + 5 * s.b * o.b, s.a * o.b + s.b * o.a)
    __rmul__ = __mul__
    def inv(s):
        n = s.a * s.a - 5 * s.b * s.b
        return Q5(s.a / n, -s.b / n)
    def __truediv__(s, o): return s * Q5.c(o).inv()
    def __rtruediv__(s, o): return Q5.c(o) * s.inv()
    def __eq__(s, o): o = Q5.c(o); return s.a == o.a and s.b == o.b
    def __hash__(s): return hash((s.a, s.b))
    def sign(s):
        a, b = s.a, s.b
        if a >= 0 and b >= 0: return 0 if (a == 0 and b == 0) else 1
        if a <= 0 and b <= 0: return -1
        d = a * a - 5 * b * b
        if a > 0: return 1 if d > 0 else -1     # b < 0
        return 1 if d < 0 else -1               # a < 0 < b
    def __lt__(s, o): return (s - o).sign() < 0
    def __le__(s, o): return (s - o).sign() <= 0
    def __gt__(s, o): return (s - o).sign() > 0
    def __ge__(s, o): return (s - o).sign() >= 0
    def __float__(s): return float(s.a) + float(s.b) * 5 ** .5
    def __repr__(s):
        if s.b == 0: return str(s.a)
        if s.a == 0: return f"{s.b}*r5"
        return f"({s.a}{'+' if s.b > 0 else '-'}{abs(s.b)}*r5)"
    def key(s): return (s.a, s.b)

ZERO, ONE = Q5(0), Q5(1)
R5 = Q5(0, 1)
PHI = Q5(Fr(1, 2), Fr(1, 2))

def dot(u, v):
    t = ZERO
    for x, y in zip(u, v): t = t + x * y
    return t
def vadd(u, v): return tuple(x + y for x, y in zip(u, v))
def vsub(u, v): return tuple(x - y for x, y in zip(u, v))
def vscale(c, u): return tuple(c * x for x in u)
def vkey(u): return tuple(x.key() for x in u)
def qv(*xs): return tuple(Q5.c(x) for x in xs)

def solve(M, B):
    """Gauss-Jordan over Q(sqrt5): M n x n, B n x m (lists of rows). Returns X with M X = B."""
    n = len(M); A = [list(M[i]) + list(B[i]) for i in range(n)]
    for c in range(n):
        p = next(r for r in range(c, n) if A[r][c].sign() != 0)
        A[c], A[p] = A[p], A[c]
        iv = A[c][c].inv(); A[c] = [x * iv for x in A[c]]
        for r in range(n):
            if r != c and A[r][c].sign() != 0:
                f = A[r][c]; A[r] = [x - f * y for x, y in zip(A[r], A[c])]
    return [row[n:] for row in A]
def inverse(M):
    n = len(M); I = [[ONE if i == j else ZERO for j in range(n)] for i in range(n)]
    return solve(M, I)
def det(M):
    n = len(M); A = [list(r) for r in M]; d = ONE
    for c in range(n):
        p = next((r for r in range(c, n) if A[r][c].sign() != 0), None)
        if p is None: return ZERO
        if p != c: A[c], A[p] = A[p], A[c]; d = -d
        d = d * A[c][c]; iv = A[c][c].inv()
        for r in range(c + 1, n):
            f = A[r][c] * iv
            if f.sign() != 0: A[r] = [x - f * y for x, y in zip(A[r], A[c])]
    return d

def even_perms(v):
    out = []
    for p in itertools.permutations(range(4)):
        inv = sum(1 for a in range(4) for b in range(a + 1, 4) if p[a] > p[b])
        if inv % 2 == 0: out.append(tuple(v[p[q]] for q in range(4)))
    return out

def v600():
    """The 120 vertices of the 600-cell (White Queen), radius 1; adjacent pairs have inner product phi/2."""
    V = set()
    for i in range(4):
        for sg in (1, -1):
            e = [0] * 4; e[i] = sg; V.add(vkey(qv(*e)))
    for s in itertools.product([Fr(1, 2), Fr(-1, 2)], repeat=4): V.add(vkey(qv(*s)))
    h = [PHI * Fr(1, 2), Q5(Fr(1, 2)), (PHI - 1) * Fr(1, 2), ZERO]
    for sg in itertools.product([1, -1], repeat=3):
        for p in even_perms((h[0] * sg[0], h[1] * sg[1], h[2] * sg[2], h[3])): V.add(vkey(p))
    V = sorted(V); assert len(V) == 120
    return [tuple(Q5(a, b) for a, b in v) for v in V]

def cells600(V):
    half_phi = PHI * Fr(1, 2); n = len(V)
    adj = [set() for _ in range(n)]
    for i in range(n):
        for j in range(i + 1, n):
            if dot(V[i], V[j]) == half_phi: adj[i].add(j); adj[j].add(i)
    assert all(len(a) == 12 for a in adj)
    cells = []
    for i in range(n):
        for j in adj[i]:
            if j < i: continue
            for k in adj[i] & adj[j]:
                if k < j: continue
                for l in adj[i] & adj[j] & adj[k]:
                    if l > k: cells.append((i, j, k, l))
    assert len(cells) == 600
    return adj, cells

def v5():
    """5-cell, centre 0, edge^2 = 8 (coordinates in Q(sqrt5))."""
    m = -R5 * Fr(1, 5)
    return [qv(1, 1, 1, m), qv(1, -1, -1, m), qv(-1, 1, -1, m), qv(-1, -1, 1, m), qv(0, 0, 0, R5 * Fr(4, 5))]
def v16():
    out = []
    for i in range(4):
        for sg in (1, -1):
            e = [0] * 4; e[i] = sg; out.append(qv(*e))
    return out
def polytope(name):
    """Vertices and tetrahedral cells (index 4-tuples) of the three regular 4-polytopes with tetrahedral cells."""
    if name == '5-cell':
        V = v5(); return V, [c for c in itertools.combinations(range(5), 4)]
    if name == '16-cell':
        V = v16(); return V, [tuple(2 * i + s[i] for i in range(4)) for s in itertools.product([0, 1], repeat=4)]
    if name == '600-cell':
        V = v600(); return V, cells600(V)[1]
    raise ValueError(name)

RATIONAL_COS = [Q5(0), Q5(1), Q5(-1), Q5(Fr(1, 2)), Q5(Fr(-1, 2)), Q5(Fr(1, 4), Fr(1, 4)), Q5(Fr(1, 4), Fr(-1, 4)),
                Q5(Fr(-1, 4), Fr(1, 4)), Q5(Fr(-1, 4), Fr(-1, 4))]
def cos_is_rational_angle(c):
    """For c = cos(t) in Q(sqrt5): t is a rational multiple of pi iff 2c is an algebraic integer of a real cyclotomic field of
    degree <= 2 inside Q(sqrt5): denominators 1,2,3,4,5,6,10 only (8 and 12 give sqrt2, sqrt3), i.e. c in this list (Niven; Lehmer)."""
    return any(c == r for r in RATIONAL_COS)
