# DICTO · dictospheres.com — exact arithmetic in Q(sqrt5) for the golden zonohedra classification (DICTO 9 Dec 2026). With Claude (Anthropic).
# A number is a + b sqrt5 with a, b Fractions; comparisons exact (sign of a + b sqrt5 from a, b and a^2 - 5 b^2).
from fractions import Fraction as Fr


class Q5:
    __slots__ = ('a', 'b')

    def __init__(self, a=0, b=0):
        self.a = Fr(a); self.b = Fr(b)

    def __add__(s, o): o = q(o); return Q5(s.a + o.a, s.b + o.b)
    __radd__ = __add__
    def __sub__(s, o): o = q(o); return Q5(s.a - o.a, s.b - o.b)
    def __rsub__(s, o): return q(o) - s
    def __neg__(s): return Q5(-s.a, -s.b)
    def __mul__(s, o): o = q(o); return Q5(s.a * o.a + 5 * s.b * o.b, s.a * o.b + s.b * o.a)
    __rmul__ = __mul__
    def inv(s):
        n = s.a * s.a - 5 * s.b * s.b; assert n != 0; return Q5(s.a / n, -s.b / n)
    def __truediv__(s, o): return s * q(o).inv()
    def __rtruediv__(s, o): return q(o) * s.inv()
    def __eq__(s, o): o = q(o); return s.a == o.a and s.b == o.b
    def __hash__(s): return hash((s.a, s.b))
    def sign(s):
        a, b = s.a, s.b
        if b == 0: return (a > 0) - (a < 0)
        if a == 0: return (b > 0) - (b < 0)
        if (a > 0) == (b > 0): return 1 if a > 0 else -1
        # opposite signs: compare a^2 with 5 b^2
        d = a * a - 5 * b * b
        return (1 if a > 0 else -1) if d > 0 else (1 if b > 0 else -1)
    def __lt__(s, o): return (s - o).sign() < 0
    def __gt__(s, o): return (s - o).sign() > 0
    def __float__(s): return float(s.a) + float(s.b) * 5 ** .5
    def key(s): return (s.a, s.b)
    def __repr__(s):
        if s.b == 0: return str(s.a)
        return f'({s.a}{"+" if s.b >= 0 else "-"}{abs(s.b)}√5)'


def q(x): return x if isinstance(x, Q5) else Q5(x)


PHI = Q5(Fr(1, 2), Fr(1, 2))
def vadd(u, v): return tuple(a + b for a, b in zip(u, v))
def vsub(u, v): return tuple(a - b for a, b in zip(u, v))
def vmul(s, u): return tuple(s * a for a in u)
def dot(u, v): return sum((a * b for a, b in zip(u, v)), Q5())
def cross(u, v): return (u[1] * v[2] - u[2] * v[1], u[2] * v[0] - u[0] * v[2], u[0] * v[1] - u[1] * v[0])
def det3(a, b, c): return dot(a, cross(b, c))
def matmul(A, B): return tuple(tuple(sum((A[i][k] * B[k][j] for k in range(3)), Q5()) for j in range(3)) for i in range(3))
def matvec(A, v): return tuple(sum((A[i][k] * v[k] for k in range(3)), Q5()) for i in range(3))
def vkey(v): return tuple(x.key() for x in v)
